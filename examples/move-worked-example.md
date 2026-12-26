# Worked example — Lantern vault (fictional)

Lantern is invented for this example. There is no such package, no
real package ID, and nothing here describes a real target. It shows
one candidate going from hypothesis to confirmed, and one dying as a
false positive, using the shape in
[../templates/move-notes.md](../templates/move-notes.md) and
[../templates/poc.md](../templates/poc.md).

## The setup

Lantern is a Sui Move vault. Depositors put in a coin and receive
shares; shares redeem for a proportional slice of the vault. The
vault is a shared object holding a `Balance<T>` and a total share
count. The deposit function prices new shares off the balance
already in the vault:

```move
shares = deposit_amount * total_shares / balance_before
```

There is also a public `donate` function that joins a coin into the
vault balance without minting shares. It exists so keepers can top
up yield. Nobody checked what it does to the share price when the
vault is nearly empty.

Separately, an `AdminCap` is stored as a field inside the shared
vault object, and admin functions like `set_fee` read it from there
after checking the sender against a stored admin address.

## Candidate 1: first-depositor share inflation — CONFIRMED

### Hypothesis

The first depositor can make the share price so high that the next
depositor's shares truncate to zero. Deposit 1 unit for 1 share,
donate a large amount to inflate the balance behind that single
share, and a victim depositing less than the inflated price receives
`amount * 1 / balance_before`, which integer division truncates to
0 shares. The victim's coin is in the vault; the attacker redeems
the only share and takes everything.

Predicted if right: the victim ends with 0 shares and no claim, and
the attacker redeems more than they put in. Predicted if wrong:
deposit aborts on a zero-share check, or a minimum deposit or
virtual-share offset keeps the victim's shares above zero.

Reading the code first: there is no zero-share check, no minimum
deposit, and no virtual offset. That makes the hypothesis worth
testing, not proven — the truncation still has to survive contact
with the actual functions.

### Test level

Two levels, in order. A formula simulation first, mirroring the
integer math exactly, to pick numbers that truncate: it proves the
arithmetic and nothing about who can call what. Then a
`test_scenario` test, because the claim involves three senders
acting on one shared object in sequence, which is what scenario
tests exist for. A unit test calling deposit directly would not
prove the multi-sender flow.

### Steps (scenario test)

1. Attacker deposits 1 unit. Receives 1 share. Vault balance 1,
   total shares 1.
2. Attacker calls `donate` with 10,000 units. No shares minted.
   Vault balance 10,001, total shares still 1.
3. Victim deposits 5,000 units. Shares computed:
   `5,000 * 1 / 10,001 = 0`. The deposit succeeds, the coin joins
   the vault, the victim receives 0 shares. Vault balance 15,001.
4. Attacker redeems their 1 share — the only share — and receives
   the full 15,001.

Reproduced twice from clean scenario state, same result. The
formula simulation predicted the zero before the scenario ran,
which is the point of writing the prediction down first.

### Control cases

- No donation: attacker deposits 1, victim deposits 5,000, victim
  receives 5,000 shares and can redeem them. The vault works
  normally when the price is not inflated, so the bug is the
  donation-plus-truncation combination, not deposit itself.
- Victim deposits more than the inflated price (20,000 against a
  10,001 balance): receives 1 share. Still a bad rate — they paid
  20,000 for a share redeemable for roughly half the vault — but
  not zero. This bounds the claim honestly: deposits below the
  inflated share price are wiped out entirely; larger ones are
  diluted, not erased.
- Local patched build with a zero-share abort in deposit: step 3
  aborts and the victim keeps their coin. The donation is still
  possible but no longer traps anyone.

### Impact proof

| Party | Before | After | Net |
| --- | --- | --- | --- |
| Attacker | 10,001 put in (1 deposit + 10,000 donation) | 15,001 redeemed | +5,000 |
| Victim | 5,000 deposited | 0 shares, no claim | −5,000 |
| Vault | 0 | 0 after redemption | 0 |

The attacker's donation is not a cost in the end — they recover it
through redemption, plus the victim's deposit. The real constraints
are capital (the donation must exceed the victim's deposit) and
timing (the attacker must be first, or the vault must be emptied
back to a tiny share count). That timing constraint matters for
severity: this is a launch-window and empty-vault bug, not something
that works against a vault with many shares outstanding. The report
says so instead of claiming a general drain.

### False-positive checks

- Reachable unprivileged: yes. `donate` is public, deposit is
  public, no cap involved at any step.
- Caught downstream: no zero-share check exists, which the scenario
  test confirmed by succeeding rather than aborting.
- Documented as intended: in this fictional example, `donate` is
  documented as a keeper yield top-up. Nothing documents using it to
  set the share price before other depositors arrive, and the audit
  covered share math at normal vault sizes, not the empty-vault
  edge. Both points go in the report up front.

### Report summary

- Title: first depositor can inflate share price via `donate` so
  the next deposit mints zero shares
- Severity: High within its window — total loss for the victim
  deposit, but only while total shares are tiny (launch, or after
  the vault empties). Stated that way rather than as an
  always-available drain.
- Mechanism: shares are priced as `amount * total_shares /
  balance_before` with no zero-share check, minimum deposit, or
  virtual offset, and `donate` raises the balance without minting
  shares. One share plus a large donation makes any smaller deposit
  truncate to zero shares while the coin is still taken.
- Impact: victim loses their full 5,000-unit deposit; attacker nets
  +5,000 after recovering their own donation
- Proof: formula simulation for the truncation, then
  `test_scenario` with three senders, two reproductions; control
  cases above (no donation works normally, larger deposit dilutes
  instead of zeroing, patched build aborts the zero-share deposit)
- Overlap disclosure: share math was audited at normal sizes; the
  empty-vault first-depositor case is not described there
- Suggested fix direction: abort on zero shares minted, and add a
  virtual share/asset offset (or burn a minimum first deposit) so
  the price cannot be set by one unit and a donation

## Candidate 2: AdminCap inside a shared object — FALSE POSITIVE

### Hypothesis

The `AdminCap` sits inside the shared vault object, and shared
objects can be touched by anyone's transaction. If a stranger can
get the cap out, or pass it to an admin function, the admin checks
are decoration.

Predicted if right: a non-admin sender calls `set_fee` (or extracts
the cap) and it succeeds. Predicted if wrong: there is no way to
take the cap out of the object, and `set_fee` aborts for non-admin
senders.

### Test level and result

Scenario test, because this is a sender-and-shared-object claim.
Reading the module first: no function returns the cap or a reference
to it, and `set_fee` checks `tx_context::sender` against the stored
admin address before touching the cap field. The scenario test then
has a non-admin sender call `set_fee`; it aborts on the sender
check. There is also no entry point that would let a transaction
name the cap field as an argument — fields of a shared object are
not separately addressable in a transaction.

### Control case

The stored admin calls `set_fee` in the same scenario and it
succeeds, so the abort is the sender check working, not a broken
test.

### Verdict

FALSE POSITIVE. A cap inside a shared object is worth a hard look —
in other designs it really is reachable — but here nothing exposes
it and the sender check gates the functions that use it. The note
worth keeping: if a future upgrade adds a function returning the cap
or drops the sender check, this candidate comes back.

## What this example is showing

Move removed whole bug classes before the audit started — no
overflow, no reentrancy — and both candidates were logic anyway: a
pricing invariant that breaks at the empty-vault edge, and a
capability placement that looked wrong but was gated. The first
earned CONFIRMED through a stated test level, control cases that
bound the claim, and impact numbers with the attacker's capital and
timing constraints included. The second died on a scenario test, and
the notes keep the reason.
