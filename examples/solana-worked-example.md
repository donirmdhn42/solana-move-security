# Worked example — Northpier margin (fictional)

Northpier is invented for this example. There is no such program, no
real program ID, and nothing here describes a real target. It shows
one candidate going from hypothesis to confirmed, and one dying as a
false positive, using the shape in
[../templates/solana-notes.md](../templates/solana-notes.md) and
[../templates/poc.md](../templates/poc.md).

## The setup

Northpier runs two margin markets, A and B, in one Anchor program.
Both take the same collateral mint. Each market has its own vault
PDA and its own positions. A position account stores its owner, its
market, and a `withdrawable` amount that the market's risk engine
updates. Market A is the liquid one; its vault holds most of the
collateral. Market B is thin, and its `withdrawable` figures move
easily because its oracle price is easy to push around with small
trades.

`withdraw` takes a signer, a position, a vault, and the signer's
token account. Reading the constraints:

- signer must equal `position.owner` — checked with `has_one`
- vault mint must equal the collateral mint — checked
- token account owner must equal the signer — checked
- `position.market` against `vault.market` — not checked anywhere

## Candidate 1: cross-market withdrawal — CONFIRMED

### Hypothesis

Because `withdraw` never binds the position to the vault's market, a
position opened in market B can withdraw from market A's vault. The
amount is capped by `position.withdrawable`, which market B's thin
oracle lets an attacker inflate cheaply, while the tokens come out
of market A's deep vault.

Predicted if right: the attacker withdraws more from vault A than
they ever deposited anywhere, and vault A is short by that amount.
Predicted if wrong: the call fails with a constraint error, or a
check further down (for example in the token transfer) stops it.

### Test level

Local validator via `anchor test`, with both markets initialized
from the fictional repo. That level is enough here: the claim is
about account constraints, which the validator enforces the same way
the runtime does. It does not prove anything about a deployed
program, because there isn't one — in a real audit this is where
cloned state or a deployed IDL comparison would come in, and the
verdict would stay SUSPECTED until that gap closed.

### Steps

1. Attacker deposits 100 units into market B and opens a position.
2. Attacker pushes market B's oracle price with small trades until
   the risk engine sets `position.withdrawable` to 900. Cost of the
   trades, net of what they recover unwinding: 12 units.
3. Attacker calls `withdraw` with their market B position, market
   A's vault, and their own token account, amount 900.
4. The call succeeds. 900 units move from vault A to the attacker.
   `position.withdrawable` drops to 0; market B's vault is
   untouched.

Reproduced twice from clean validator state, same result.

### Control cases

Two, because one control can leave a loophole in the argument:

- Same call, but with market B's vault instead of A's: succeeds for
  900 only if B's vault holds that much — in the test it holds 100,
  so the transfer fails on insufficient funds. This shows the
  position itself is not magic; the money came from choosing the
  other market's vault.
- Local patched build with `has_one = market` added between position
  and vault: step 3 fails with a constraint error, while a normal
  withdrawal from the attacker's own market still works. This shows
  the missing check is the whole bug, and the fix does not break the
  legitimate path.

### Impact proof

| Party | Before | After | Net |
| --- | --- | --- | --- |
| Attacker | 100 deposited, 12 spent pushing the price | 900 withdrawn | +788 |
| Vault A | 50,000 | 49,100 | −900 |
| Vault B | 100 | 100 | 0 |
| Market A depositors | claims on 50,000 | claims on 49,100 | short 900 |

The loss is bounded by vault A's balance and by how far
`withdrawable` can be pushed in market B, and it repeats: open a new
position, push again, withdraw again. Market A depositors carry the
shortfall even though none of them touched market B.

### False-positive checks

- Reachable unprivileged: yes, every step is a normal user action.
- Caught downstream: no. The token transfer only sees a valid vault
  authority PDA signing for its own vault, which it is.
- Documented as intended: in this fictional example, the design doc
  says positions are market-scoped, and the audit covered market A's
  withdrawal path in isolation. Neither mentions passing a position
  from another market. That overlap — audit touched `withdraw`, but
  not this account combination — gets disclosed in the report
  summary rather than discovered by the triager.

### Report summary

- Title: `withdraw` does not bind position to vault market,
  allowing cross-market drain
- Severity: High, in the program's terms — unprivileged, repeatable,
  direct loss to depositors in the other market
- Mechanism: `withdraw` checks signer against `position.owner` and
  the vault's mint, but never checks `position.market ==
  vault.market`. A position whose `withdrawable` was inflated in a
  thin market can withdraw that amount from a deep market's vault.
- Impact: 900 units taken from a 50,000-unit vault against 100
  deposited and 12 spent, net +788 to the attacker, repeatable
  until the deep vault is empty
- Proof: local validator, two reproductions from clean state;
  control cases above (own-market vault fails on funds, patched
  build rejects the cross-market call and keeps the normal path
  working)
- Overlap disclosure: prior audit reviewed `withdraw` within one
  market; the cross-market account combination is not described
  there
- Suggested fix: add the market binding constraint between position
  and vault (for example `has_one = market` on both accounts, or an
  explicit equality check before the transfer)

## Candidate 2: closed position revival — FALSE POSITIVE

### Hypothesis

`close_position` transfers the position's lamports to the owner and
closes the account. If lamports are sent back to the same address in
the same transaction, the account might survive with its old data
intact, letting the owner withdraw against a position that was
already closed and paid out.

Predicted if right: after close-and-refund in one transaction, a
later `withdraw` against the revived position succeeds.
Predicted if wrong: the revived account fails the discriminator or
owner check and `withdraw` rejects it.

### Test level and result

Same local validator setup. The test closes a position, refunds the
address in the same transaction, then calls `withdraw` against it.
The call fails: Anchor had zeroed the discriminator on close, so the
revived account no longer deserializes as a position, and the
instruction rejects it before any amount logic runs. Run twice,
same failure.

### Control case

A position that was never closed withdraws normally in the same
test, which shows the failure is about the closed account, not the
test setup.

### Verdict

FALSE POSITIVE. The close path zeroes the discriminator, so revival
does not restore a usable position. Recorded here so the hypothesis
is not re-raised from the checklist next session; the one thing
worth rechecking after any program upgrade is whether the close
path still zeroes it.

## What this example is showing

Both candidates started as checklist hits — a missing relationship
check, a close path. Neither was a finding at that point. The first
earned CONFIRMED through a test at a stated level, two control
cases, and impact numbers that include the attacker's cost. The
second earned FALSE POSITIVE the same way, and keeping it in the
notes is part of the work, not wasted effort.
