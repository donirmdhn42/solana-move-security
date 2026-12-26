# solana-move-security

Platform-specific auditing depth for Solana/Anchor programs and Move
packages on Sui and Aptos: account-model and object-model bug
classes, constraint checklists, deployed-versus-repository
verification, and local testing ladders from formula simulation to
cloned-state validators.

This is a companion skill. Operations and program selection belong to
bounty-pipeline; per-target methodology, validation, and reporting
belong to exploit-researcher. This skill adds the platform specifics
neither of those covers.

## Contents

- [SKILL.md](SKILL.md) — entry point, principles, module routing
- [references/solana-anchor.md](references/solana-anchor.md) — Solana
  account validation, Anchor constraints, rent and CPI checks
- [references/move-audit.md](references/move-audit.md) — Move object
  and resource model, capability checks, Sui and Aptos specifics
- [templates/audit-notes.md](templates/audit-notes.md) — notes
  template with authority table and candidate labels
- [examples/audit-notes-example.md](examples/audit-notes-example.md) —
  fictional filled-in example
- `scripts/check_tools.py` — reports which platform toolchains are
  present
- `scripts/validate_skill.py` — structural validation for this skill

## Use

Load the module matching the target platform, work locally first, and
state the test level behind every claim. A checklist hit is a
hypothesis, not a finding.

## License

MIT. See [LICENSE](LICENSE).
