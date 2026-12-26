# Harborlight — Aptos Move test scaffold (fictional)

Skeleton Aptos Move `#[test]` for a suspected missing signer/authority
check on a withdraw that pays out `Coin<AptosCoin>` from a resource stored
under another account.

> Harborlight is fictional. This scaffold has **not** been compiled or run.
> The included `sources/harbor.move` shows the *correct* signer assert for
> contrast — the exploit test is a probe that should abort against correct
> code and only pass against a variant missing the check. Test-coin funding
> (`mint_for_test` capability etc.) varies by framework version; wire it to
> the audited package's setup. Mirror the audited source exactly; never
> edit the target module to make the test pass.

## Fidelity level

- **Level: unit test, synthetic resources.** Real Move VM semantics via
  `aptos move test`, but accounts/resources are created in-test.
- Proves (once adapted and passing): a non-authority signer extracts a
  `Coin<AptosCoin>` of the asserted amount from the authority's resource.
- Does **not** prove: live resource existence/balances, module publication
  or upgrade status on mainnet, or entry-function reachability as deployed.

## Reproduce 2x

Both runs must give the same result (same abort code / same Coin amount):

```bash
aptos move test --filter unauthorized_withdraw_takes_coin
aptos move test --filter unauthorized_withdraw_takes_coin
```

## Control case (precondition removed must fail)

`control_empty_vault_withdraw_fails` (`#[expected_failure]`) removes the
precondition — Harbor funded with 0 octas — and repeats the withdraw. It
must abort and produce no Coin:

```bash
aptos move test --filter control_empty_vault_withdraw_fails
```

If the control does not abort, the exploit test is meaningless.

## Impact assertion

Coin-denominated, asserted in-test: attacker receives `Coin<AptosCoin>`
worth exactly `WITHDRAW_AMOUNT` (50,000,000 octas placeholder) and the
Harbor balance drops by the same amount. Report octa amounts, not just
"no abort".
