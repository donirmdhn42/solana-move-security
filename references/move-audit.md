# Move auditing (Sui and Aptos)

Move's safety story is real: linear types, abilities, and aborting
arithmetic remove whole bug classes that plague EVM and Solana code.
What remains is logic — who holds which capability, which objects a
transaction may touch, and whether the protocol's own invariants
survive its entry points. Audit the logic; do not waste time hunting
for reentrancy or overflow that the language already prevents, and do
not assume the language prevents the bugs that matter.

Sui and Aptos share the language and diverge on state. Know which one
you are reading before applying any checklist.

## First: what is actually deployed

- **Sui:** confirm the package ID in scope and its version. Packages
  are immutable once published; an upgrade publishes a new package ID
  linked by an `UpgradeCap`. Who holds the cap, and what the upgrade
  policy allows (compatible, additive, dependency-only), decides how
  much today's code can be trusted tomorrow.
- **Aptos:** confirm the account the modules are published under and
  the upgrade policy in `Move.toml` / package metadata. Immutable,
  compatible, and arbitrary policies are very different trust levels.
- Compare repository source with the deployed package. On Sui the
  deployed bytecode can be fetched and compared structurally; on
  Aptos, published module bytecode is on-chain. Divergence between
  repo and chain is a coverage note, and the chain wins.
- Map audits per module, not per brand. A package-level audit list can
  hide that the module holding funds was reviewed before a major
  change, or not at all.

## Sui: object model checks

- **Ownership class.** Owned objects are touched only by their owner;
  shared objects can be touched by anyone in a transaction, which is
  where contention and ordering bugs live; immutable objects are
  read-only for everyone. For every shared object, ask what a
  stranger's transaction can do to it between two of the victim's.
- **UID discipline.** Every object has a `UID`; deleting, wrapping, or
  transferring objects must keep accounting consistent. A wrapped
  object disappears from direct access — check unwrap paths and who
  can trigger them.
- **Capabilities.** `AdminCap`, `TreasuryCap`, and friends are bearer
  authority. Check how each cap is created (once, in `init`?), who
  receives it, whether it can be duplicated, and whether functions
  check the cap type or merely its presence. A cap stored inside a
  shared object is effectively public.
- **Witness and one-time witness.** Type-level proof patterns only
  work if the witness type cannot be constructed elsewhere. Check
  `has drop` witness structs for public constructors.
- **Hot potato.** Receipt structs with no abilities must be consumed
  in the same transaction. Verify the consuming function checks the
  amounts and identities recorded in the receipt, not just its type.
- **Entry versus public.** `public entry` functions are callable from
  transactions; `public` functions are callable from other packages.
  A function that is safe as an entry point may be unsafe as a
  composable building block, and vice versa. Check both surfaces.
- **Coin and balance handling.** `Coin<T>` splits, joins, and zero
  coins; `Balance<T>` inside objects. Check that fees, remainders,
  and dust go where the design says, and that a zero-amount path
  cannot mint shares, rewards, or voting weight.
- **Dynamic fields.** Keys are typed; a wrong key type or a
  caller-chosen key can collide with or shadow protocol entries.
  Check who chooses dynamic field keys and names.
- **Clock and randomness.** The `Clock` object is shared and its
  timestamp is millisecond-granular and validator-influenced within
  bounds. On-chain randomness, where available, has composition
  rules; using transaction digest or object IDs as randomness is a
  finding candidate.

## Aptos: resource model checks

- **Global storage.** Resources live under accounts; `move_to`,
  `move_from`, and `borrow_global` with a caller-chosen address are
  the substitution surface. Every address parameter needs a reason it
  cannot point at the wrong account's resource.
- **Signer checks.** Entry functions receive `&signer`; authority is
  `signer::address_of`. Check that admin functions compare against
  the stored admin, not against a parameter the caller supplies.
- **Resource groups and tables.** Table entries keyed by
  caller-chosen values, smart tables/vectors with iteration limits.
  Check key collision, unbounded growth that bricks iteration, and
  removal paths that strand value.
- **Coin and fungible asset standards.** Legacy `Coin` versus
  `FungibleAsset` / `Object` standards have different hooks and
  freeze/seize semantics. A protocol that assumes one while accepting
  the other is a finding candidate.
- **Objects (Aptos).** Object ownership, transfer refs, and extend
  refs are capability equivalents; audit them like Sui caps.

## Logic bug classes common to both

- **Arithmetic precision, not overflow.** Move aborts on overflow and
  underflow, so the bugs are rounding direction, truncation to zero,
  order of multiply/divide, and scaling mismatches between decimals.
  Who keeps the remainder, every time, in which direction?
- **Share and exchange-rate math.** First-depositor inflation,
  donation into a vault that prices by balance, and empty-pool edge
  cases exist in Move exactly as elsewhere. The language does not
  price shares for you.
- **Access control on state transitions.** Pause flags, epoch or
  phase checks, and maturity gates that one entry point checks and
  its sibling forgets. Diff sibling functions against each other.
- **Permissionless helpers.** Stage, claim, harvest, or settle paths
  callable for another user: forcing a victim's irreversible
  conversion at a transient rate is griefing even when the difference
  goes to a treasury, not the caller. Check timing, not just amounts.
- **Wrapper functions.** A convenience wrapper that ignores a
  user-supplied amount or minimum needs spend-cap analysis per leg; a
  bound on one leg does not bound another.
- **Generics and phantom types.** A `phantom` type parameter that is
  not actually tied to the asset being moved lets one token's
  position be settled in another. Check that generic type arguments
  are constrained by the objects passed, not chosen freely.
- **Events as accounting.** If off-chain systems or later on-chain
  steps trust emitted events, a path that moves value without the
  matching event (or emits it without moving value) is a bug.
- **Upgrade and migration.** Migration functions that run once, flags
  that say they ran, and old state shapes the new code misreads.
  Check who can call migration and whether it can run twice.

## Local testing

1. **Formula simulation.** Mirror exact integer math in a script for
   pricing/rounding claims. Proves arithmetic, not access control.
2. **Unit tests.** `sui move test` / `aptos move test` with
   `#[test]` functions. Fast; good for math and single-module logic.
3. **Scenario tests (Sui).** `test_scenario` drives multi-transaction,
   multi-sender flows against owned and shared objects. This is the
   level that proves capability and shared-object claims.
4. **Local network.** `sui start` / Aptos localnet with the package
   published locally, for entry-point and upgrade-policy behavior
   that unit tests abstract away.

A proof of concept states which level it ran at, reproduces at least
twice, and includes a control case: the same call from the wrong
sender, with the wrong cap, or before the phase gate, failing as
designed. If the toolchain for a level is missing, the claim stays at
the level actually tested and the label says so.

## Notes to capture

Package ID / publishing account and version, upgrade authority and
policy, repo commit versus deployed bytecode, per-entry-point
authority table (who can call, with what cap or signer, touching
which shared objects), audit coverage per module, test levels
actually run, and every coverage gap. Template:
[../templates/audit-notes.md](../templates/audit-notes.md).

## Version currency

As of 2026-12-26 this checklist targets current Sui framework
packages and Aptos Move 2 era code. Verify the target's framework
version, Move edition, and compiler version before applying items:
abilities, coin standards, and framework modules change, and a
checklist written against one version can misjudge another. Record
the versions reviewed in the notes.

## Shared logic classes: use exploit-researcher

First-depositor inflation, share math, access-control state
transitions, permissionless helpers, and wrapper functions are
covered generically in exploit-researcher
(`references/blockchain-security.md` and
`references/smart-contract-security.md`). This module keeps only the
Move delta: how those classes manifest through capabilities, shared
objects, resources, and `Coin`/`Balance` handling, as checked above.

## DeFi patterns worth the time

- **AMM and order book.** Invariant preservation after fees,
  empty-pool and first-liquidity edges, and rounding direction.
  DeepBook-style central limit order books add order matching,
  maker/taker fee accounting, and balance-manager custody: check
  who can withdraw from a balance manager and whether order
  placement can spend another user's deposited balance.
- **Lending.** Health and liquidation math against oracle inputs,
  interest accrual order, and dust positions that block or trigger
  liquidation. Shared-object contention means a liquidator and a
  borrower race in transaction ordering; check what a stranger's
  transaction between the victim's two transactions can change.
- **Empty-pool edges.** Zero supply, zero liquidity, and first
  deposit after a full exit are where share pricing divides by a
  number the design assumed positive. Test the pool at zero, not
  only at size.
- **Fictional pattern.** A vault package holds `Balance<T>` in a
  shared object and mints shares priced by balance over supply. The
  interesting candidate is not the pricing formula alone; it is the
  permissionless `donate` entry that joins coins into the vault
  balance without minting shares, meeting a first depositor with one
  unit. That intersection — protocol invariant meets bug class — is
  where findings live.

## Move Prover and formal verification

Aptos Move Prover checks formal specifications against Move code.
Specs live in `spec` blocks: `aborts_if` states when a function must
abort, `ensures` states postconditions, and global invariants state
properties every function must preserve. In audit work the prover
cuts both ways: a spec the code violates is a candidate with a
counterexample; a spec that proves is evidence about the stated
property only, not about properties nobody wrote down. Check whether
specs exist for the value-moving functions, whether `aborts_if`
covers the authorization failures, and whether invariants mention
the balances that matter. Run it with `aptos move prove` where the
toolchain allows; a prover timeout or missing solver is a coverage
gap, not a pass. Sui has no equivalent first-party prover in the
standard toolchain as of this writing; verify current status before
relying on that, and use scenario tests and invariant assertions
instead.

## Severity and demonstrated impact

Program tables decide, but the usual shape: unauthorized mint, cap
theft, fund drain, or permanent freeze is Critical territory;
temporary freeze or bounded griefing is High or Medium; rounding
without loss is Low or informational. Demonstrated impact in Move
means `Coin`/`Balance` movement in the local proof: balances before
and after for attacker, victim, and protocol objects, with the
control case (wrong sender, wrong cap, phase gate closed) showing
no movement. A claim without balance deltas is a mechanism, not
impact.

## Scaffolds

Runnable starting points, each with a control case and a stated
fidelity level:
[Sui test scenario](../scaffolds/sui-test-scenario/README.md),
[Aptos Move test](../scaffolds/aptos-move-test/README.md).
Toolchain installation and version pinning:
[toolchain-setup.md](toolchain-setup.md).

## Further reading

Checked live 2026-12-26.

- [Sui security best practices](https://docs.sui.io/develop/security/best-practices) —
  capabilities, upgrade governance, randomness composition rules.
- [Aptos Move Prover overview](https://aptos.dev/build/smart-contracts/prover) —
  specification and verification entry point.
