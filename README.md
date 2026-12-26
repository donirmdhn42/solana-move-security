# solana-move-security

Platform-specific auditing depth for Solana programs (Anchor, native,
Pinocchio, Steel) and Move packages on Sui and Aptos: account-model
and object-model bug classes, oracle and DeFi patterns, Move Prover,
and runnable local proof scaffolds at stated fidelity levels.

Usable standalone. Where installed, it companions
[bounty-pipeline](https://github.com/donirmdhn42/bounty-pipeline)
(program selection and operations) and exploit-researcher (per-target
methodology); neither is required.

## Contents

- [SKILL.md](SKILL.md) — entry point, boundary, module routing
- [references/solana-anchor.md](references/solana-anchor.md) —
  account validation, native programs, arbitrary CPI, oracles, DeFi
  patterns, severity and impact
- [references/move-audit.md](references/move-audit.md) — Sui object
  model, Aptos resources, DeFi patterns, Move Prover
- [references/toolchain-setup.md](references/toolchain-setup.md) —
  installing and pinning solana, anchor, sui, and aptos toolchains
- `scaffolds/` — proof skeletons with control cases:
  [solana-litesvm](scaffolds/solana-litesvm/README.md),
  [solana-anchor](scaffolds/solana-anchor/README.md),
  [sui-test-scenario](scaffolds/sui-test-scenario/README.md),
  [aptos-move-test](scaffolds/aptos-move-test/README.md),
  [clone-state](scaffolds/clone-state/README.md)
- `templates/` — [audit notes](templates/audit-notes.md),
  [Solana notes](templates/solana-notes.md),
  [Move notes](templates/move-notes.md),
  [proof of concept](templates/poc.md)
- `examples/` — fictional worked arcs for
  [Solana](examples/solana-worked-example.md) and
  [Move](examples/move-worked-example.md), plus a filled
  [audit-notes example](examples/audit-notes-example.md)
- `scripts/check_tools.py` — reports installed toolchains and scans
  a project for test dev-dependencies
- `scripts/validate_skill.py` — structural validation for this skill

## Use

Load the module matching the target platform, work locally first,
reproduce twice with a control case, and state the fidelity level
and balance deltas behind every claim. A checklist hit is a
hypothesis, not a finding.

## License

MIT. See [LICENSE](LICENSE).
