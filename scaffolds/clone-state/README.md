# Harborlight — clone-state scaffold (fictional)

Skeleton script to clone a Solana program + its state accounts into
`solana-test-validator`, so a PoC (Anchor test, LiteSVM with dumped
accounts, or a script) runs against real deployed bytecode and real
account layouts/balances instead of hand-built fixtures.

> Harborlight is fictional and every pubkey in `clone_accounts.sh` is a
> placeholder. This script has **not** been run. Cloning is read-only
> against the source cluster; exploitation happens only on the local
> validator. Confirm testing authorization/scope for the real program
> before adapting.

## Fidelity level

- **Level: cloned state, local validator (highest local fidelity).** Real
  deployed bytecode (`--clone-upgradeable-program` incl. programdata) and
  real account data/lamports at clone time.
- Proves (once adapted and passing): the exploit works against the actual
  deployed program and actual on-chain state snapshot.
- Does **not** prove: state at a later slot, mainnet ordering/MEV,
  oracle prices after the snapshot, or that cloned dependency accounts
  were complete. Always record the clone slot; a missing dependency
  account is the most common false negative.

## Reproduce 2x

Each run: fresh ledger, fresh clone, same PoC, same lamport deltas.

```bash
rm -rf ./test-ledger && ./clone_accounts.sh   # terminal 1: validator
# terminal 2: run the PoC against http://127.0.0.1:8899, record deltas + slot
# stop validator, then repeat the exact same sequence for run 2:
rm -rf ./test-ledger && ./clone_accounts.sh
# terminal 2: run the PoC again; deltas must match run 1
```

## Control case (precondition removed must fail)

Remove the precondition and the same PoC must fail / move 0 lamports.
Options, pick the one matching the bug: clone *without* the funded vault
account (omit its `--clone` line), use the legitimate authority as
signer, or point the PoC at a vault with 0 lamports. If the control also
"succeeds", the exploit result proves nothing — fix the setup first.

## Impact assertion

Lamport/token-denominated, asserted in the PoC run against the clone:
vault lamports (and token balance, if applicable) decrease by exactly the
withdrawn amount and the attacker account increases by that amount net of
fees. Report measured deltas plus the clone slot, not just "tx succeeded".
