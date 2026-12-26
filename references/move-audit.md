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
