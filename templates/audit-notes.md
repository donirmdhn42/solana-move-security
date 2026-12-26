# Audit notes — <program or package> (<date>)

Platform: Solana / Sui Move / Aptos Move
Scope source: <policy URL or document, date read>

## Deployed identity

- Program ID / package ID / publishing account:
- Version or slot observed:
- Upgrade authority and policy:
- Repository and commit reviewed:
- Repo versus deployed divergence: none found / describe

## Audit coverage map

| Component | Public source | Last audit known | Notes |
| --- | --- | --- | --- |
|  | yes / no |  |  |

Unpublished or unreviewed components are coverage gaps, listed here,
not treated as clean:

-

## Authority table

One row per instruction or entry point that moves value or changes
state that matters.

| Instruction / entry point | Who can call | Signer / cap required | Accounts or objects touched | Binding checks present |
| --- | --- | --- | --- | --- |
|  | anyone / owner / admin |  |  |  |

Unchecked accounts (Solana) or caller-chosen addresses and keys
(Move), each with the reason it is safe or the candidate it creates:

-

## Candidates

Label each CONFIRMED, SUSPECTED, UNTESTED, or FALSE POSITIVE, with
confidence and the proof gap that remains.

### <candidate name> — <label>

- Mechanism:
- Preconditions:
- Impact if real, in the program's own severity terms:
- Known-issue / audit overlap checked:
- Test level run: formula simulation / unit / scenario or in-process
  runtime / local validator or localnet / cloned state
- Reproductions: <n>, control case result:
- Still unproven:

## Toolchain

Output of `scripts/check_tools.py` on <date>, and which test levels
were therefore actually available:

-

## Coverage gaps and next steps

-
