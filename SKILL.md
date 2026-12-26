---
name: solana-move-security
description: Platform-specific auditing depth for Solana/Anchor programs and Move packages (Sui and Aptos) — account-model and object-model bug classes, constraint checklists, deployed-versus-repository verification, and local testing ladders from formula simulation to cloned-state validators. Use when a target is a Solana program or a Move package. Companion to bounty-pipeline (operations) and exploit-researcher (per-target methodology); this skill adds the platform specifics neither of those covers.
license: MIT
---

# Solana Move Security

Platform depth for two ecosystems where generic smart-contract
methodology is not enough, because the state model itself is
different. This skill is a companion, not a replacement:

- **bounty-pipeline** decides which program to work, whether it may be
  worked, and when to stop. Its gates still apply.
- **exploit-researcher** owns per-target methodology: Fase 0, recon,
  auditing discipline, proof of concept, independent validation,
  honest labeling, report writing.
- **solana-move-security** (this skill) supplies what those two deliberately
  leave generic: how Solana accounts and Move objects actually break,
  and how to test each locally at a stated level of fidelity.

## Modules

| Module | Load when | Reference |
| --- | --- | --- |
| Solana / Anchor | Target is a Solana program, Anchor or native | [references/solana-anchor.md](references/solana-anchor.md) |
| Move | Target is a Sui or Aptos Move package | [references/move-audit.md](references/move-audit.md) |

Notes template: [templates/audit-notes.md](templates/audit-notes.md).
A fictional filled-in example is in
[examples/audit-notes-example.md](examples/audit-notes-example.md).

## Principles that apply to both

1. **Local first.** Proofs run against a local validator, a local
   Move test environment, or cloned account/object state. Nothing
   here authorizes touching a live program beyond read-only
   inspection the program's own rules allow.
2. **Deployed beats repository.** Public source can lag, lead, or
   diverge from what is deployed. Verify program or package identity
   read-only before auditing repo code as if it were live.
3. **Labels stay honest.** Confirmed, suspected, untested, and false
   positive mean the same as in exploit-researcher. A checklist hit
   is a hypothesis, not a finding.
4. **Checklists are starting points.** The bug classes listed per
   module are the ones that recur; the interesting finding is usually
   where a protocol's own invariants meet one of them. Read the
   protocol's design before pattern-matching it.
5. **Coverage gaps are recorded, not smoothed over.** Unpublished
   components, untested deployed state, and unread audit reports are
   stated as gaps in the notes.
6. **State the test level.** A formula simulation, an in-process
   runtime test, and a cloned-state validator run prove different
   things. Every proof says which level it ran at; a claim never
   borrows fidelity it did not earn.

## Tooling

Run `scripts/check_tools.py` to see which platform toolchains are
present. Missing tools are information, not failure: note what could
not be run and adjust the evidence labels accordingly. Never claim a
test ran when the toolchain to run it was absent.
