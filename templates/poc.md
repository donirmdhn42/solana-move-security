# PoC — <candidate name> (<date>)

Target: <program or package, fictional names stay fictional>
Platform: Solana / Sui Move / Aptos Move
Status: HYPOTHESIS / CONFIRMED / FALSE POSITIVE
Linked notes: <path to the audit notes this came from>

A proof of concept exists to move a hypothesis to a verdict. If it
cannot also produce the control case and the impact numbers, it is a
demo, not a proof.

## Hypothesis

One or two sentences: the missing check or wrong invariant, and what
it lets a caller do.

- Code reference: <file, instruction or function, commit>
- Preconditions: <state, balances, ownership, timing — everything
  that must already be true, and how an attacker gets there without
  privileged access>
- Predicted result if the hypothesis is right: <exact state change,
  written before running the test>
- Predicted result if it is wrong: <the abort, error, or no-op that
  would kill it>

Writing both predictions first is what keeps a surprising result
honest. If neither prediction matches what happens, that is a new
hypothesis, not a confirmation.

## Test level

Pick the lowest level that can actually decide the claim, and say
what it cannot prove.

| Level | Solana | Move | Proves | Does not prove |
| --- | --- | --- | --- | --- |
| Formula simulation | script mirroring the integer math | same | arithmetic, rounding | account/object validation, access control |
| In-process / unit | LiteSVM, Mollusk | `sui move test`, `aptos move test` | instruction or function logic, single-module checks | sysvars, rent, multi-sender object flows |
| Scenario / local validator | `anchor test`, `solana-test-validator` | `test_scenario`, local network | multi-transaction flows, signer/cap checks, shared objects | deployed state shape |
| Cloned state | mainnet accounts dumped into a local validator | deployed package published locally | behavior against real state shapes | live execution — and nothing here authorizes a live transaction |

- Level run:
- Why this level is enough for this claim:
- What remains unproven at this level:
- Toolchain available (`scripts/check_tools.py`, date): <if the
  level above could not run, say so here and downgrade the status>

## Setup

Everything needed to reproduce from a clean state. No step should
depend on state left over from an earlier run.

- Fixtures: <accounts, objects, balances, positions created, and by
  whom>
- Attacker starting position: <what they hold, what they spent to
  get there>
- Victim starting position:
- Code or scripts: <path in the workspace; keep them runnable, not
  pasted fragments>

## Steps

Numbered, in order, each with the caller named. On Solana, list the
accounts passed where the substitution matters. On Move, name the
sender and the objects or caps passed.

1.
2.
3.

## Observed result

- What actually happened, against the two predictions above:
- Error or abort code, if any, exactly as returned:
- Reproductions: <n runs from clean state, same result each time>

## Control case

The same call with one thing changed so it should fail or behave
normally. This is what separates "the check is missing" from "the
test harness lets anything through."

- Change made: <precondition removed / correct account or object
  substituted / wrong sender or cap / phase gate not yet open /
  missing check added in a local patched build>
- Result: <abort or normal behavior, with the error>
- What this rules out:

If the control case also "succeeds," the PoC is measuring the
harness, not the bug. Fix the test before claiming anything.

## Impact proof

Numbers, before and after, for every party. In the protocol's own
units, with the attacker's cost included.

| Party | Before | After | Net |
| --- | --- | --- | --- |
| Attacker |  |  |  |
| Victim |  |  |  |
| Vault / pool / treasury |  |  |  |

- Attacker cost to set up (capital, fees, positions opened):
- Repeatable: can it run again, and does the second run extract the
  same amount or less?
- Bounded by: <vault balance, position size, rate limit — what caps
  the total loss>
- Who else is affected: <one victim, all depositors, only users in
  a specific state>

Impact that cannot be put in this table is not proven yet. Downgrade
the claim to what the numbers support.

## False-positive checks

Run through these before the verdict, not after a rejection:

- Is the path actually reachable in the deployed build, or only in
  repo code that never shipped?
- Does another check downstream catch it — a later constraint, a
  token program rule, an abort in a callee?
- Is the precondition achievable by an unprivileged caller, at a
  cost below the gain?
- Is this already documented — known issues, audit findings, design
  docs that accept the behavior? Quote what they say.
- Would the program reasonably call this intended behavior
  (permissionless by design, admin-trusted, griefing with no loss)?

## Verdict

- Status: CONFIRMED / FALSE POSITIVE / still SUSPECTED
- Confidence, and the evidence that decided it:
- If FALSE POSITIVE: what killed it, in one sentence a future reader
  can trust without rerunning everything.
- Still unproven: <deployed behavior, economics, severity>

## Report summary

Only if CONFIRMED. Short enough to paste into a submission:

- Title:
- Severity claimed, in the program's terms:
- Mechanism (one paragraph):
- Impact (the proven numbers, attacker cost included):
- Proof: test level, reproductions, control case
- Overlap disclosure, stated up front:
- Suggested fix direction:
