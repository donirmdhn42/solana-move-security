# Changelog

## 0.2.1 — 2026-12-27

- Lane architecture: invariant-flow lanes over one shared
  account/object context map, blind lane, refute-before-PoC.

## 0.2.0 — 2026-12-26

- PoC scaffolds: LiteSVM, Anchor test, Sui test scenario, Aptos Move
  test, and cloned-state validator skeletons, each with a control
  case, reproduction commands, impact assertions, and a stated
  fidelity level.
- Toolchain setup reference: install routes and version pinning for
  Agave/Solana, Anchor via AVM, Sui, and Aptos; LiteSVM/Mollusk as
  per-project dev-dependencies; cloned-state access limits.
  `check_tools.py` now points to it and can scan a project directory
  for test dev-dependencies.
- Solana depth: native programs, Pinocchio/Steel, zero-copy,
  arbitrary CPI and privilege escalation via `invoke_signed`,
  Pyth/Switchboard oracle checks, AMM/lending/staking patterns.
- Move depth: AMM/order-book and lending patterns, empty-pool edges,
  fictional protocol pattern, Move Prover section with Sui formal
  tooling status.
- Version currency discipline, per-platform severity mapping, and
  demonstrated-impact standards (lamport/token and Coin/Balance
  deltas) in both modules.
- Deduplication against exploit-researcher: shared logic classes and
  principles now point there; this skill keeps the platform delta.
  Companion skills are optional; the skill is usable standalone.
- Further reading per module, verified live at release.
- Templates: per-platform Solana and Move notes, proof-of-concept
  template. Examples: fictional worked arcs per platform.
- Validator now checks links across references, templates,
  examples, and scaffolds.

## 0.1.0 — 2026-12-26

- Initial release.
- Solana/Anchor module: account validation checklist, Anchor
  constraint review, rent and CPI checks, deployed-versus-repository
  verification, local testing ladder.
- Move module: Sui object model and Aptos resource model checks,
  capability and witness patterns, share-math review, local testing
  ladder.
- Audit notes template with authority table, candidate labels, and
  coverage-gap recording, plus a fictional filled-in example.
- Toolchain check script and structural validator.
