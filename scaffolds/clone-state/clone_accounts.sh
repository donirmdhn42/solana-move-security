#!/usr/bin/env bash
# Fictional Harborlight scaffold: clone on-chain Solana accounts into a
# local test validator so a PoC runs against real account state instead
# of hand-built fixtures.
#
# Status: SKELETON ONLY. Not run against any real Harborlight deployment
# (Harborlight is fictional). Replace every placeholder pubkey below with
# accounts from the audited program, and confirm you are authorized to
# test against that program's state before use. Cloning is read-only
# (getAccountInfo via RPC / validator --clone); it sends no transaction
# to the source cluster and moves no real funds.
set -euo pipefail

# --- Configuration (placeholders — replace before use) -------------------
RPC_URL="${RPC_URL:-https://api.mainnet-beta.solana.com}" # source cluster (read-only)
LEDGER_DIR="${LEDGER_DIR:-./test-ledger}"

# TODO: real pubkeys from the audited deployment.
PROGRAM_ID="11111111111111111111111111111111"   # Harborlight program (fictional)
VAULT_PDA="11111111111111111111111111111111"    # vault / state PDA holding lamports
TOKEN_ACCOUNT="11111111111111111111111111111111" # optional: vault token account
# Programs the cloned state depends on (add as needed):
#   Token program, Associated Token program, etc. are usually preloaded
#   by the test validator; clone custom dependency programs explicitly.

if [[ "$PROGRAM_ID" == "11111111111111111111111111111111" ]]; then
  echo "ERROR: placeholder pubkeys — set PROGRAM_ID / VAULT_PDA to real audited accounts first." >&2
  exit 1
fi

command -v solana-test-validator >/dev/null || {
  echo "ERROR: solana-test-validator not found in PATH." >&2
  exit 1
}

# --- Clone + start local validator ---------------------------------------
# --clone copies account state at startup; --clone-upgradeable-program
# also copies the programdata account so the real deployed bytecode runs.
# Remove the ledger dir between reproductions for a clean 2nd run:
#   rm -rf "$LEDGER_DIR"
echo "Cloning Harborlight accounts from $RPC_URL into $LEDGER_DIR ..."
echo "Program: $PROGRAM_ID  Vault: $VAULT_PDA"

exec solana-test-validator \
  --url "$RPC_URL" \
  --ledger "$LEDGER_DIR" \
  --clone-upgradeable-program "$PROGRAM_ID" \
  --clone "$VAULT_PDA" \
  --clone "$TOKEN_ACCOUNT" \
  --reset
# Notes:
# - Add `--clone <pubkey>` per additional state/config/oracle account the
#   instruction reads; a missing account is the most common false negative.
# - Record the slot the clone was taken at (validator logs / RPC
#   getSlot) in the report — cloned state is a snapshot, not "mainnet now".
# - Then point the Anchor/LiteSVM PoC at http://127.0.0.1:8899 and assert
#   lamport / token deltas exactly as in the other scaffolds.
