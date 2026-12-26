---
name: solana-move-security
description: Platform-specific auditing depth for Solana/Anchor programs and Move packages (Sui and Aptos) — account-model and object-model bug classes, native and Pinocchio/Steel notes, oracle and DeFi patterns, Move Prover, local PoC scaffolds, and testing ladders from formula simulation to cloned-state validators. Use when a target is a Solana program or a Move package. Usable standalone; companion to bounty-pipeline (operations) and exploit-researcher (per-target methodology) when those are present.
license: MIT
---

# Solana Move Security

Platform depth for two ecosystems where generic smart-contract
methodology is not enough, because the state model itself is
different.

This skill is fully usable on its own. Where the companion skills
are installed, the division of labor is:
[bounty-pipeline](https://github.com/donirmdhn42/bounty-pipeline)
decides which program to work and when to stop, and
exploit-researcher owns per-target methodology — Fase 0, validation
discipline, honest labeling, report writing. Neither is required to
use the checklists, scaffolds, or templates here.

What this skill adds: how Solana accounts and Move objects actually
break, platform-specific DeFi and oracle patterns, and runnable
local proof scaffolds at stated fidelity levels. What it does not
repeat: generic bug classes and methodology. First-depositor
inflation, share math, permissionless helpers, wrapper analysis,
deployed-beats-repository, local-first testing, and honest labels
live in exploit-researcher (`references/blockchain-security.md`,
`references/smart-contract-security.md`); this skill keeps only the
platform delta.

## Modules

| Module | Load when | Reference |
| --- | --- | --- |
| Solana / Anchor | Target is a Solana program, Anchor, native, Pinocchio, or Steel | [references/solana-anchor.md](references/solana-anchor.md) |
| Move | Target is a Sui or Aptos Move package | [references/move-audit.md](references/move-audit.md) |
| Toolchain | Installing or pinning solana, anchor, sui, aptos | [references/toolchain-setup.md](references/toolchain-setup.md) |

## Scaffolds

Minimal runnable proof skeletons with control cases. Each states its
fidelity level; a claim never borrows fidelity it did not earn.

- [scaffolds/solana-litesvm](scaffolds/solana-litesvm/README.md) —
  in-process runtime, account-check and CPI tests
- [scaffolds/solana-anchor](scaffolds/solana-anchor/README.md) —
  TypeScript anchor test against a local validator
- [scaffolds/sui-test-scenario](scaffolds/sui-test-scenario/README.md) —
  multi-transaction owned and shared object flows
- [scaffolds/aptos-move-test](scaffolds/aptos-move-test/README.md) —
  resource, signer, and capability unit tests
- [scaffolds/clone-state](scaffolds/clone-state/README.md) — dump
  mainnet accounts read-only, load into a local validator

## Templates and examples

- [templates/audit-notes.md](templates/audit-notes.md) — general
  notes; [templates/solana-notes.md](templates/solana-notes.md) and
  [templates/move-notes.md](templates/move-notes.md) add the
  per-platform constraint tables
- [templates/poc.md](templates/poc.md) — hypothesis, fidelity level,
  control case, impact deltas, label
- Worked fictional arcs:
  [examples/solana-worked-example.md](examples/solana-worked-example.md),
  [examples/move-worked-example.md](examples/move-worked-example.md),
  [examples/audit-notes-example.md](examples/audit-notes-example.md)

## Working rules

1. Local first. Proofs run locally or against cloned state; nothing
   here authorizes touching a live program beyond read-only
   inspection the program's own rules allow.
2. State the test level and reproduce at least twice, with a control
   case where removing the precondition makes the proof fail.
3. Demonstrated impact means balance movement in the proof —
   lamports or tokens on Solana, `Coin`/`Balance` in Move — not a
   theoretical mechanism.
4. Verify versions. Record the Anchor, framework, and compiler
   versions reviewed; check current releases before asserting
   behavior from memory.
5. Coverage gaps are recorded, not smoothed over: unpublished
   components, untested deployed state, missing toolchains.

## Tooling

Run `scripts/check_tools.py` to see which platform toolchains are
present; pass a project directory to also scan `Cargo.toml` and
`Move.toml` for test dev-dependencies. Missing tools are
information, not failure. Installation and version pinning:
[references/toolchain-setup.md](references/toolchain-setup.md).
Never claim a test ran when the toolchain to run it was absent.
