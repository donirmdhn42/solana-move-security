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
