# Move audit notes — <package> (<date>)

Chain: Sui / Aptos
Scope source: <policy URL or document, date read>

Copy this file per target. Sui and Aptos share the language and
diverge on state, so keep the section for the chain you are reading
and delete the other.

## Deployed identity

- Package ID (Sui) / publishing account (Aptos), from scope:
- Package version, and upgrade policy:
  - Sui: who holds the `UpgradeCap`, and what upgrades it allows
    (compatible / additive / dependency-only)
  - Aptos: immutable / compatible / arbitrary, per package metadata
- Repository and commit reviewed:
- Repo versus deployed bytecode divergence, and which semantics
  were audited:

## Coverage map

| Module | Public source | Last audit known | What that audit covered |
| --- | --- | --- | --- |
|  | yes / no |  |  |

Coverage gaps — unpublished modules, dependencies taken on trust,
off-chain keepers. These are untested, not clean:

-

## Authority table

One row per entry point that moves value or changes state that
matters.

| Entry point | `entry` or `public` | Who can call | Cap / signer required | Shared objects or resources touched | Checks present |
| --- | --- | --- | --- | --- | --- |
|  |  | anyone / owner / admin |  |  |  |

Note the `public` functions separately from `public entry`: a
function that is safe when called from a transaction may be unsafe
as a composable building block for another package, and the reverse.

## Sui checks

Delete this section for Aptos targets.

- Shared objects: for each one, what can a stranger's transaction do
  to it between two of the victim's transactions? Ordering and
  contention bugs live here.
- Capabilities: how each cap (`AdminCap`, `TreasuryCap`, …) is
  created, who receives it, whether it can be duplicated, and
  whether functions check the cap type or merely its presence. A cap
  stored inside a shared object needs a written reason it cannot be
  reached.
- Witness / one-time witness: can the witness type be constructed
  anywhere else? Public constructors on a `has drop` witness break
  the pattern.
- Hot potato receipts: does the consuming function check the amounts
  and identities recorded in the receipt, or only its type?
- Wrapped objects: what disappears from direct access when wrapped,
  and who can trigger the unwrap path?
- Coin and balance handling: splits, joins, zero coins. Where do
  fees, remainders, and dust go? Can a zero-amount path mint shares,
  rewards, or voting weight?
- Dynamic fields: who chooses the keys, and can a caller-chosen key
  collide with or shadow a protocol entry?
- Clock and randomness: millisecond timestamp granularity, and
  anything using transaction digest or object IDs as randomness.

## Aptos checks

Delete this section for Sui targets.

- Global storage: every `borrow_global` / `move_from` with a
  caller-chosen address needs a reason it cannot point at the wrong
  account's resource.
- Signer checks: admin functions compare `signer::address_of`
  against the stored admin, not against a parameter the caller
  supplies.
- Tables and smart vectors: caller-chosen keys, collision, unbounded
  growth that bricks iteration, removal paths that strand value.
- Coin versus fungible asset: which standard the protocol assumes,
  which it accepts, and whether freeze/seize semantics differ.
- Objects: ownership, transfer refs, and extend refs are capability
  equivalents. Audit them like Sui caps.

## Logic notes (both chains)

Move aborts on overflow and has no reentrancy, so the bugs are
logic. Write these down while reading:

- Rounding: direction, truncation to zero, multiply/divide order,
  decimal scaling between assets. Who keeps the remainder, every
  time?
- Share and exchange-rate math: first-depositor inflation, donation
  into a vault that prices by balance, empty-pool edge cases.
- Sibling functions: pause flags, epoch or phase checks, and
  maturity gates that one entry point checks and its sibling forgets.
  Diff them against each other.
- Permissionless helpers: stage, claim, harvest, or settle paths
  callable for another user. Forcing a victim's irreversible
  conversion at a transient rate is griefing even when the
  difference goes to a treasury, not the caller.
- Generics: a `phantom` type parameter not tied to the asset being
  moved lets one token's position settle in another. Are type
  arguments constrained by the objects passed, or chosen freely?
- Events as accounting: a path that moves value without the matching
  event, or emits it without moving value.
- Migration: who can call it, whether it can run twice, and whether
  old state shapes are misread by new code.

## Candidates

Work each candidate through the same arc. A checklist hit starts as
a hypothesis; it only moves when a test moves it.

### <candidate name> — HYPOTHESIS / CONFIRMED / FALSE POSITIVE

- Hypothesis: <the mechanism in one or two sentences, naming the
  missing check or wrong invariant>
- Preconditions: <state, balances, object ownership, timing, and who
  must act>
- Code reference: <module and function, repo commit>
- Known-issue / audit overlap checked: <what the audits and known
  issues actually say about this path>
- Test level run: formula simulation / unit test (`sui move test`,
  `aptos move test`) / scenario test (`test_scenario`) / local
  network. Say which, and what that level cannot prove. Capability
  and shared-object claims need scenario level or better; a unit
  test does not prove them.
- Result: <what happened, with the numbers>
- Reproductions: <n, in clean state each time>
- Control case: <the same call from the wrong sender, with the wrong
  cap, before the phase gate, or without the precondition — and how
  it aborted or behaved normally>
- Impact proof: <before/after balances, shares, or object state for
  attacker and victim, in the protocol's own units>
- Verdict and confidence: CONFIRMED / FALSE POSITIVE / still
  SUSPECTED, and what evidence decided it
- Still unproven: <deployed behavior, economic preconditions,
  severity classification>

Repeat per candidate, including the ones that died, with the test
that killed them.

## Toolchain

Output of `scripts/check_tools.py` on <date>, and which test levels
were therefore actually available. If a level could not run, the
candidates above stay labeled at the level that did run.

-

## Report summary

Only for candidates that reached CONFIRMED. One short block each,
written the way it would go to the program:

- Title:
- Severity claimed, in the program's terms, and why:
- One-paragraph mechanism:
- Impact, with the proven numbers:
- Proof: test level, reproductions, control case result
- Overlap disclosure: <related known issue or audit finding, stated
  up front>
- Suggested fix direction: <the missing check or invariant, not a
  rewrite>

## Coverage gaps and next steps

-
