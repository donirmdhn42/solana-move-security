# Harborlight — Sui test-scenario scaffold (fictional)

Skeleton `sui::test_scenario` test for a suspected missing authority /
capability check on a shared-object withdraw that pays out `Coin<SUI>`.

> Harborlight is fictional. This scaffold has **not** been compiled or run.
> Note the included `sources/harbor.move` shows the *correct* authority
> assert for contrast — the exploit test is a probe that should abort
> against correct code and only pass against a variant missing the check.
> Mirror the audited source exactly when adapting; never edit the target
> module to make the test pass.

## Fidelity level

- **Level: unit / scenario, synthetic objects.** Real Move VM semantics via
  `sui move test`, but objects are minted in-test (`mint_for_testing`),
  not live shared objects.
- Proves (once adapted and passing): call sequence + sender combination
  extracts a `Coin<SUI>` of the asserted amount.
- Does **not** prove: live object versions/ownership, package upgrade
  status, or that a real funded Harbor exists on-chain with that authority.

## Reproduce 2x

Both runs must give the same result (same abort code / same Coin amount):

```bash
sui move test unauthorized_withdraw_takes_coin
sui move test unauthorized_withdraw_takes_coin
```

## Control case (precondition removed must fail)

`control_empty_vault_withdraw_fails` (`#[expected_failure]`) removes the
precondition — Harbor funded with 0 MIST — and repeats the withdraw. It
must abort and produce no Coin:

```bash
sui move test control_empty_vault_withdraw_fails
```

If the control does not abort, the exploit test is meaningless.

## Impact assertion

Coin-denominated, asserted in-test: attacker receives `Coin<SUI>` worth
exactly `WITHDRAW_AMOUNT` (500,000,000 MIST placeholder) and the Harbor
balance drops by the same amount. Report MIST amounts, not just "no abort".
