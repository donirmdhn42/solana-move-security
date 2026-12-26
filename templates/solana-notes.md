# Solana audit notes — <program> (<date>)

Scope source: <policy URL or document, date read>
Framework: Anchor <version> / native

Copy this file per target. Delete sections that do not apply rather
than leaving them blank — a blank section reads as checked.

## Deployed identity

- Program ID (from scope, not from the repo):
- Upgradeable: yes / no. Upgrade authority:
- Version or slot observed (read-only):
- Repository and commit reviewed:
- IDL source: repo / on-chain. Differences found:
- Repo versus deployed divergence, and which semantics were audited:

## Coverage map

| Component | Public source | Last audit known | What that audit covered |
| --- | --- | --- | --- |
|  | yes / no |  |  |

Coverage gaps — unpublished, unreviewed, or deployed-only components.
These are untested, not clean:

-

## Account constraint table

One row per instruction that moves value or changes state that
matters. For each account, note what actually constrains it, not what
the name suggests.

| Instruction | Signer required | Accounts | Owner / discriminator check | Relationship check (`has_one`, seeds, stored key) | Token mint + authority check |
| --- | --- | --- | --- | --- | --- |
|  |  |  |  |  |  |

Accounts that need a second look, each with the reason it is safe or
the candidate it creates:

- Unchecked / `AccountInfo` accounts:
- PDAs where a seed dimension might be missing (user, market, mint),
  or where the bump is caller-supplied instead of stored:
- Token accounts where mint, authority, or token program is assumed
  rather than checked. Note Token-2022 mints separately — transfer
  fees and hooks change what a transfer actually delivers:
- Sysvars and program accounts passed in (clock, rent, system,
  token): checked by address, or trusted by position?
- `remaining_accounts`: is every entry validated like a named
  account, or only counted?
- CPI targets: can the caller choose the program being invoked, and
  do the signer seeds authorize more than this instruction intends?

## Instruction notes

Things worth writing down while reading, before they become
candidates:

- Initialization: who can initialize what, with which values.
  `init_if_needed` without a guard, and whether re-initialization
  resets anything that matters.
- Close paths: discriminator zeroed, lamports drained, references
  elsewhere. Can a closed account be revived in the same transaction
  and still be trusted?
- Realloc: rent topped up on growth, account kept rent-exempt on
  shrink.
- Arithmetic: checked math or wrapping release build, scaling,
  rounding direction, who keeps the remainder.
- Timing: slot/clock reads, oracle staleness checks, and any
  permissionless path that forces another user's conversion,
  settlement, or claim at a transient rate.
- Wrappers: a convenience instruction that ignores a user-supplied
  amount or minimum. Bound each leg separately; a cap on one leg
  does not bound the other.

## Candidates

Work each candidate through the same arc. A checklist hit starts as
a hypothesis; it only moves when a test moves it.

### <candidate name> — HYPOTHESIS / CONFIRMED / FALSE POSITIVE

- Hypothesis: <the mechanism in one or two sentences, naming the
  missing check or wrong assumption>
- Preconditions: <state, balances, timing, and who must act>
- Code reference: <file and instruction, repo commit>
- Known-issue / audit overlap checked: <what the audits and known
  issues actually say about this path, quoted closely enough to
  judge overlap>
- Test level run: formula simulation / LiteSVM or Mollusk /
  `anchor test` or local validator / cloned state. Say which, and
  what that level cannot prove.
- Result: <what happened, with the numbers>
- Reproductions: <n, in clean state each time>
- Control case: <the same call with the precondition removed, the
  correct account substituted, or the check added locally — and how
  it failed or behaved normally>
- Impact proof: <before/after balances or state for attacker and
  victim, in the program's own units. "Funds could be drained" is
  not impact proof; "vault A lost X, attacker gained X, victim
  position unchanged" is.>
- Verdict and confidence: CONFIRMED / FALSE POSITIVE / still
  SUSPECTED, and what evidence decided it
- Still unproven: <deployed behavior, economic preconditions,
  severity classification — whatever remains open>

Repeat per candidate, including the ones that died. A false positive
with the test that killed it is worth keeping; it stops the same
hypothesis being re-raised next session.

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
- Suggested fix direction: <the missing check, not a rewrite>

## Coverage gaps and next steps

-
