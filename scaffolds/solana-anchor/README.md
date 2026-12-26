# Harborlight — Solana Anchor scaffold (fictional)

Skeleton Anchor/Mocha test for a suspected missing authority constraint
(`has_one` / `constraint`) on a vault withdraw instruction.

> Harborlight is fictional. This scaffold has **not** been compiled or run,
> and there is no `programs/` crate or generated IDL here. It is a test
> shape to drop into the audited Anchor workspace, not evidence.

## Fidelity level

- **Level: local validator, real program build.** Runs the actual compiled
  program on `solana-test-validator` via `anchor test`, with synthetic
  accounts created by the test itself.
- Proves (once wired to the real IDL and passing): the deployed-code logic
  accepts an unauthorized signer and moves lamports.
- Does **not** prove: mainnet account state, real vault balances/PDA seeds
  in production, or upgrade-authority status. Clone real state for that
  (see `../clone-state/`).

## Reproduce 2x

Both runs must pass with the same lamport deltas before claiming anything:

```bash
anchor test --skip-build   # or plain `anchor test` to rebuild first
anchor test --skip-build
```

(If the validator state persists between runs, reset it / use fresh
keypairs so run 2 is a clean reproduction, not leftover state.)

## Control case (precondition removed must fail)

The second test removes the precondition — withdraw against a vault that
was never initialized/funded by that authority. It must throw and move
0 lamports (fee only). If the control succeeds, the exploit test proves
nothing; fix the fixture first.

## Impact assertion

Lamport-denominated, asserted in-test: vault balance decreases by exactly
`WITHDRAW_LAMPORTS` (500,000,000 placeholder) and the attacker's balance
increases net of fees. Report measured deltas, not just "tx succeeded".
