# Toolchain setup

As of 2026-12-26. Install commands and versions in these ecosystems
move quickly. Verify each command against the project's current
documentation before running it, pin the version you install, and
record that version in the audit notes. A test level only counts if
the toolchain for it was present and the test actually ran.

## Solana and Anchor

- Rust via rustup, then the Agave (Solana) CLI. The installer and the
  current stable channel are documented by Anza; verify the current
  install command there rather than copying one from memory. Pin with
  the versioned installer for the release you intend to test against,
  and check `solana --version` and `solana-test-validator --version`.
- Anchor through AVM (Anchor Version Manager), which lets several
  Anchor versions coexist; audit work often needs the version the
  target pins, not the newest. Install AVM from the Anchor repository,
  then `avm install <version>` and `avm use <version>`. Check
  `anchor --version` and compare it with the target's `Anchor.toml`
  and `Cargo.lock` before trusting build output.
- LiteSVM and Mollusk are Rust crates, not global binaries. Add them
  as dev-dependencies in the test project (`cargo add --dev litesvm`
  or the Mollusk crate the target already uses), pinned in
  `Cargo.lock`. Their APIs change between releases; read the docs for
  the pinned version. The scaffold in
  [../scaffolds/solana-litesvm/](../scaffolds/solana-litesvm/README.md)
  shows the shape.
- Node and the project's JS dependencies are needed for TypeScript
  `anchor test` suites. Install from the project's lockfile, not
  floating latest.

## Sui

- Install the `sui` CLI from Mysten Labs' documented route for your
  platform (release binaries, package manager, or building from the
  Sui repository). Pin to the network release the target deploys on;
  framework packages change with protocol versions. Check
  `sui --version`, then `sui move test` in the package.
- `test_scenario` ships with the Sui framework test utilities; no
  separate install. The scaffold is in
  [../scaffolds/sui-test-scenario/](../scaffolds/sui-test-scenario/README.md).

## Aptos

- Install the `aptos` CLI from Aptos' documented installer or release
  binaries, pinned to a release, and check `aptos --version`.
  `aptos move test` runs unit tests; `aptos move prove` runs the Move
  Prover and needs its solver dependencies installed per the Aptos
  prover documentation. The scaffold is in
  [../scaffolds/aptos-move-test/](../scaffolds/aptos-move-test/README.md).

## Cloned state

Dumping mainnet accounts (`solana account`, `solana program dump`)
and loading them into a local validator is read-only access to public
chain state, but it is still access. Only do it where the program's
rules allow read-only inspection, keep the request rate conservative,
and never send a transaction to the live program as part of a proof.
Record which accounts were cloned, at what slot, and that the proof
ran locally. See
[../scaffolds/clone-state/](../scaffolds/clone-state/README.md).

## Checking what you have

`scripts/check_tools.py` reports which CLIs are on PATH and, when
given a project directory, scans `Cargo.toml` and `Move.toml` for
test dev-dependencies. Missing tools limit the fidelity ladder: say
which level could not run instead of claiming it.
