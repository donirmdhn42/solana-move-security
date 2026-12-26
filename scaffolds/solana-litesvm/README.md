# Harborlight — Solana LiteSVM scaffold (fictional)

Skeleton for testing a suspected missing account/authority check before a
lamport-moving instruction or CPI, using LiteSVM in-process.

> Harborlight is fictional. This scaffold has **not** been compiled or run.
> It is a starting shape, not evidence. Replace the placeholder program id,
> instruction encoding, and account layout with the audited program's real
> interface, load the real `.so`, then run it.

## Fidelity level

- **Level: local VM, synthetic state.** Real BPF execution in LiteSVM, but
  accounts are hand-built fixtures — not cloned mainnet/devnet state.
- Proves (once adapted and passing): the instruction logic accepts the
  unauthorized account combination and moves lamports.
- Does **not** prove: deployed program id / upgrade authority, real account
  layouts on-chain, rent-exemption edge cases, or that the vulnerable
  instruction is reachable with real on-chain state. For that, clone real
  state (see `../clone-state/`) or use a fork.

## Reproduce 2x

Run the exploit test twice in clean conditions; both runs must pass with
the same lamport deltas before claiming anything:

```bash
cargo test --test account_check_cpi unauthorized_withdraw_moves_lamports -- --exact --nocapture
cargo test --test account_check_cpi unauthorized_withdraw_moves_lamports -- --exact --nocapture
```

## Control case (precondition removed must fail)

`control_precondition_removed_fails` repeats the same call with the vault
precondition removed (0 lamports; adapt to: legitimate authority, or vault
not owned by the program). It must fail and move 0 lamports:

```bash
cargo test --test account_check_cpi control_precondition_removed_fails -- --exact --nocapture
```

If the control also succeeds, the exploit test is meaningless — fix the
fixture before reporting.

## Impact assertion

Lamport-denominated, asserted in-test: vault decreases by exactly the
withdrawn amount (`500_000_000` lamports in the placeholder) and the
attacker's balance increases net of fees. Report the measured deltas, not
just "transaction succeeded".
