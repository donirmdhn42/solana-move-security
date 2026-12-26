# Solana / Anchor auditing

Solana programs do not hold state the way EVM contracts do. State
lives in accounts passed into every instruction, and the program's job
is to check that the accounts it was handed are the accounts it meant.
Most Solana bugs are missing checks on that handoff, not broken math.

## First: what is actually deployed

- Confirm the program ID in scope, its upgrade authority, and whether
  it is upgradeable at all. An upgradeable program's code today is not
  a promise about tomorrow; note the authority in the audit notes.
- Compare the public repository against the deployed program. An IDL
  in the repo describes the repo. Where they differ, audit the
  deployed semantics and record the divergence as a coverage note.
- Map audits per component, not per brand. A program-level audit list
  can hide that one instruction set was last reviewed long ago, or
  that a component in scope has no public source at all. Unpublished
  components are a coverage gap, not clean.

## Account validation checklist

For every instruction, list the accounts and what constrains each:

- **Signer.** Who must sign, and is that enforced (`Signer` type or an
  explicit `is_signer` check in native code)? Permissionless helpers
  that act on another user's account are authorization surface: check
  signer constraints and rent funding together.
- **Owner.** Is each account owned by the expected program? An account
  with the right layout owned by the wrong program is a substitution.
- **Discriminator / type.** Anchor checks the 8-byte discriminator on
  typed accounts; `AccountInfo` and unchecked accounts check nothing.
  Every unchecked account needs a written reason.
- **Relationships.** `has_one`, seed constraints, and stored pubkeys
  tie accounts together. An account that is valid in isolation but not
  bound to the vault, market, or position it claims to belong to is
  the classic substitution bug.
- **PDA seeds and bump.** Seeds must include every dimension that
  separates instances (user, market, mint). A missing seed dimension
  means one instance can be passed where another was expected. Use
  the stored canonical bump; accepting a caller-supplied bump invites
  non-canonical derivations.
- **Token accounts.** Mint, authority, and token program must all be
  checked. Token-2022 extensions (transfer fees, hooks, frozen
  accounts) change transfer semantics; a program that assumes classic
  SPL behavior against a Token-2022 mint is a finding candidate.
- **Sysvars and programs passed as accounts.** Clock, rent, system
  program, and token program accounts must be the real ones, checked
  by address, not by position.

## Instruction-level bug classes

- **Initialization.** `init_if_needed` without a guard lets an attacker
  pre-initialize state. Check who can initialize, with what values,
  and whether re-initialization resets anything that matters.
- **Realloc and rent.** Growing an account without topping up rent,
  shrinking below rent-exemption, and closing accounts that still hold
  lamports or references elsewhere. Runtime rent rules decide what is
  actually exploitable; verify against current runtime behavior
  instead of assuming a drain.
- **Close and revival.** A closed account can be revived in the same
  transaction if lamports flow back. Check close paths for
  discriminator zeroing and for state other instructions still trust.
- **CPI.** Cross-program invocation with attacker-chosen program IDs,
  or signer seeds that authorize more than the instruction intends.
  The callee's accounts are part of this instruction's surface.
- **Remaining accounts.** Variable account lists are where binding
  checks get skipped. Every entry needs the same validation as a
  named account.
- **Arithmetic.** Rust release builds wrap silently unless checked
  math or overflow checks are on. Confirm the profile, then audit
  scaling, rounding direction, and who keeps the remainder.
- **Timing and oracle reads.** Slot, clock, and price-feed staleness;
  permissionless stage/claim paths that force another user's
  conversion at a transient rate. Forcing a victim's irreversible
  conversion is griefing even when the difference goes to a treasury,
  not the caller.
- **Wrapper instructions.** A convenience wrapper that ignores a
  user-supplied amount or minimum needs spend-cap analysis per leg; a
  bound on one leg does not bound another.

## Local testing

In rough order of fidelity:

1. **Unit / simulation.** Mirror the exact integer formulas in a
   script to check math claims. Fast, and honest about its limits:
   it proves arithmetic, not account validation.
2. **LiteSVM / Mollusk.** In-process runtime for instruction-level
   tests without a validator. Good for account-check and CPI claims.
3. **`anchor test` / `solana-test-validator`.** Full local validator.
   Needed when sysvars, rent, or multi-program interaction matter.
4. **Cloned state.** Dump the relevant mainnet accounts and load them
   into the local validator to test against real deployed state
   shapes without sending a live transaction.

A proof of concept states which level it ran at, reproduces at least
twice, and includes a control case where the same call fails or does
nothing when the precondition is removed. If the toolchain for a
level is missing, the claim stays at the level actually tested and
the label says so.

## Notes to capture

Program ID and upgrade authority, repo commit versus deployed state,
per-instruction account constraint table, audit coverage per
component, toolchain levels actually run, and every coverage gap.
Template: [../templates/audit-notes.md](../templates/audit-notes.md).

## Version currency

As of 2026-12-26 this checklist targets Anchor 0.30 and later,
Token-2022 with extensions, and current Agave runtime behavior.
Verify the target's pinned Anchor and Solana versions and the
runtime feature set before applying any item: discriminator, close,
realloc, and rent behavior have all changed across releases, and a
checklist written against one version can misjudge another. Record
the versions reviewed in the notes.

## Native programs and other frameworks

Anchor is not the only shape. Native `solana-program` code does its
own account parsing: check instruction discriminator dispatch,
account count and order assumptions, manual owner/signer/writable
checks, and deserialization that trusts length fields. Pinocchio and
Steel programs trade Anchor's generated checks for smaller binaries;
the audit question is the same — which checks exist, in code, for
every account — but there is no constraint attribute to grep, so
read the entrypoint and each instruction handler directly. Zero-copy
layouts (`AccountLoader`, bytemuck-style casts) add alignment,
padding, and versioning risk: a struct change that reinterprets old
bytes, or a cast that skips the discriminator, is a candidate.

## Arbitrary CPI and privilege escalation

`invoke_signed` lends the program's PDA authority to whatever
program is invoked. If the callee program ID comes from an account
the caller supplies, the caller chooses who receives that authority:
that is arbitrary CPI, and with signer seeds it is privilege
escalation. Check that every CPI target is a fixed, expected program
ID, that signer seeds authorize the narrowest PDA possible, and that
accounts forwarded as signers are only the ones the callee needs.
Signer status propagates through CPI, so a user who signed the outer
transaction can be made to sign inner instructions they never saw;
forwarding the user's signer into an untrusted or upgradeable callee
is a confused-deputy candidate. After a CPI, Anchor does not reload
deserialized accounts automatically; balances or supply read after a
CPI without `reload()` are stale-state candidates.

## Oracles: Pyth and Switchboard

Price accounts are accounts: check owner, feed identity, and that
the feed is the one the market intends, not a caller-chosen
substitute. Then check the numbers: publish time against a staleness
bound the protocol states, confidence interval against the price
(a wide confidence band is not a price), exponent scaling, and
whether the code uses the spot price where an EMA or TWAP is
assumed. Switchboard aggregator results carry their own round and
timestamp fields; the same staleness and identity checks apply.
A lending or AMM path that accepts a stale or wide-confidence price
without bound is where oracle bugs become fund loss.

## DeFi patterns worth the time

- **AMM invariant.** Does every swap, join, and exit preserve or
  grow the invariant after fees, including empty-pool and
  single-sided cases? Rounding must favor the pool. Concentrated
  liquidity adds tick-crossing and fee-growth accounting; check
  position ranges at boundaries.
- **Lending health and liquidation.** Health factor math, oracle
  inputs, interest accrual order, and whether liquidation can be
  triggered or blocked by dust positions, stale prices, or
  permissionless refresh paths that reset a victim's state.
- **Staking and reward accounting.** Reward-per-share accumulators,
  who can update them and when, and whether depositing just before a
  distribution (or withdrawing just after) captures rewards the
  design assigns elsewhere. Permissionless harvest or stage paths
  that force another user's conversion timing belong here too.
- **Vault share pricing.** First-depositor inflation and donation
  attacks are covered generically in exploit-researcher; the Solana
  delta is that vault balance lives in a token account anyone can
  transfer into, so balance-priced shares must be checked against
  direct transfers, not only deposits.

## Severity and demonstrated impact

Program tables decide, but the usual shape: unauthorized mint,
fund drain, or permanent freeze is Critical territory; temporary
freeze, griefing with bounded loss, or oracle misuse needing
favorable conditions is High or Medium; rounding without loss and
minor griefing is Low or informational. Demonstrated impact on
Solana means lamport or token movement in the local proof: balances
before and after, for attacker, victim, and program accounts, with
the control case showing no movement when the precondition is
removed. A claim without balance deltas is a mechanism, not impact.

## Scaffolds

Runnable starting points, each with a control case and a stated
fidelity level: [LiteSVM](../scaffolds/solana-litesvm/README.md),
[Anchor test](../scaffolds/solana-anchor/README.md),
[cloned state](../scaffolds/clone-state/README.md). Toolchain
installation and version pinning:
[toolchain-setup.md](toolchain-setup.md).

## Further reading

Checked live 2026-12-26.

- [Sealevel Attacks](https://github.com/coral-xyz/sealevel-attacks) —
  minimal Anchor programs for the classic account-model bug classes.
- [Anchor documentation](https://www.anchor-lang.com/docs) and the
  [Solana developer docs on Anchor](https://solana.com/developers/docs/programs/anchor) —
  what constraints check and what they leave to you.
- [Neodyme Solana Security Workshop](https://workshop.neodyme.io) —
  attacker-perspective exercises.
- [OtterSec blog](https://osec.io/blog) — Solana research and
  incident analysis.
- [Zellic, The Vulnerabilities You'll Write With Anchor](https://www.zellic.io/blog/the-vulnerabilities-youll-write-with-anchor/) —
  seed collisions, remaining accounts, CPI confused deputy, account
  reloading.

## Lane architecture for program audits

Split lanes by invariant flow (deposit, withdraw, liquidate,
settle) with one shared account/object context map built first:
every account type, its owner program, PDA seeds, authority, and
which instructions write it. Lanes that each rebuild this map
privately miss cross-instruction account substitution, which is
where the platform-specific bugs live. Keep one lane blind to the
others' candidates, refute leads against deployed state before
building LiteSVM or test-scenario proofs, and carry the economic
loss calculation with the mechanism proof from the start.
