# Audit notes — Harborlight vault (fictional example)

Platform: Solana
Scope source: fictional program policy page, read 2026-01-15

This example is invented to show the notes format. Harborlight is not
a real program, and nothing here describes a real target.

## Deployed identity

- Program ID / package ID / publishing account: fictional program ID
  recorded from the policy page
- Version or slot observed: slot noted at read time, read-only
- Upgrade authority and policy: upgradeable, authority is a multisig
- Repository and commit reviewed: fictional repository, commit noted
- Repo versus deployed divergence: one instruction in the repo is not
  present in the deployed IDL; audited deployed semantics, divergence
  recorded as a coverage note

## Audit coverage map

| Component | Public source | Last audit known | Notes |
| --- | --- | --- | --- |
| Vault program | yes | 2025-09 | Covers deposit and withdraw |
| Keeper service | no | none | Coverage gap, not reviewed |

Unpublished or unreviewed components are coverage gaps, listed here,
not treated as clean:

- Keeper service source is not public. Its behavior is untested.

## Authority table

| Instruction / entry point | Who can call | Signer / cap required | Accounts or objects touched | Binding checks present |
| --- | --- | --- | --- | --- |
| deposit | anyone | user signer | vault, user token account | owner and mint checks |
| withdraw | owner | owner signer | vault, position | has_one owner |
| settle_for | anyone | payer signer | vault, another user's position | no owner check |

Unchecked accounts, each with the reason it is safe or the candidate
it creates:

- settle_for takes another user's position with no owner constraint.
  Candidate below.

## Candidates

### Permissionless settle at a transient rate — SUSPECTED

- Mechanism: anyone can settle another user's position; settlement
  locks the position index at the current rate, and a later rate fall
  leaves the user below their earlier claim with no recovery path.
- Preconditions: position unsettled, rate above the locked rate at
  settle time, rate falls afterward.
- Impact if real, in the program's own severity terms: Low, griefing
  class; the caller does not profit directly.
- Known-issue / audit overlap checked: the fictional audit mentions
  settlement scaling for a user's own late settle. The third-party
  caller case is not described. Overlap must be disclosed up front in
  any report.
- Test level run: formula simulation of the settlement math
- Reproductions: 2, control case result: settling at the locked rate
  loses nothing; a user who settled earlier is unaffected.
- Still unproven: deployed behavior, whether the rate can move the
  way the mechanism needs, and whether the program accepts the
  third-party case as new.

## Toolchain

Output of `scripts/check_tools.py` recorded at audit time. In this
example the Anchor toolchain was absent, so no local validator test
ran and the candidate stays SUSPECTED rather than CONFIRMED.

## Coverage gaps and next steps

- Keeper service unreviewed.
- Deployed settlement behavior untested.
- Next step: local validator test with cloned account state before
  any severity claim is raised.
