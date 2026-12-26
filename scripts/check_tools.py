#!/usr/bin/env python3
"""Detect Solana and Move toolchains available on PATH.

Reports which tools are installed and, where it is safe to ask, their
version. This script never installs, downloads, or modifies anything.
A missing toolchain is not an error: it limits which test levels in
the references can actually be run, and the audit notes should say
so instead of claiming a test that never happened.

Usage:
    python3 check_tools.py

Exit code is always 0 unless the script itself fails.
"""

import shutil
import subprocess
import sys

# (group, [(display name, executable, version arguments), ...])
# Version flags differ per tool; each entry uses the flag that tool
# actually accepts. None means presence on PATH is all that can be
# reported without side effects.
GROUPS = [
    ("Solana / Anchor", [
        ("solana (Agave CLI)", "solana", ["--version"]),
        ("solana-test-validator", "solana-test-validator", ["--version"]),
        ("anchor", "anchor", ["--version"]),
        ("cargo", "cargo", ["--version"]),
        ("rustc", "rustc", ["--version"]),
        ("node", "node", ["--version"]),
    ]),
    ("Move", [
        ("sui", "sui", ["--version"]),
        ("aptos", "aptos", ["--version"]),
        ("move (standalone CLI)", "move", ["--version"]),
    ]),
]

# Test harnesses that are libraries or project dependencies rather
# than global binaries. Reported as notes rather than probed.
NOTES = [
    "LiteSVM / Mollusk: Rust crates, added per project; check the "
    "target's Cargo.toml dev-dependencies",
    "anchor test: runs through the anchor CLI with a local validator; "
    "needs node and the project's JS dependencies installed",
    "sui move test / aptos move test: subcommands of the sui and "
    "aptos CLIs above, no separate binary",
    "cloned-state testing: solana account dump plus a local validator; "
    "no extra tool, but the dump is read-only mainnet access and must "
    "fit the program's rules",
]

VERSION_TIMEOUT_SECONDS = 5


def probe(executable, version_args):
    """Return (path, version_line_or_None) or (None, None) if absent."""
    path = shutil.which(executable)
    if path is None:
        return None, None
    if version_args is None:
        return path, None
    try:
        proc = subprocess.run(
            [path, *version_args],
            capture_output=True,
            text=True,
            timeout=VERSION_TIMEOUT_SECONDS,
        )
    except (OSError, subprocess.TimeoutExpired):
        return path, None
    output = (proc.stdout or proc.stderr or "").strip().splitlines()
    return path, output[0].strip() if output else None


def main():
    missing = []
    for group, tools in GROUPS:
        print(f"{group}:")
        for name, executable, version_args in tools:
            path, version = probe(executable, version_args)
            if path is None:
                print(f"  [MISS] {name}")
                missing.append(name)
            elif version:
                print(f"  [OK]   {name} — {version}")
            else:
                print(f"  [OK]   {name} — present, version not reported")
    print("\nNotes:")
    for note in NOTES:
        print(f"  - {note}")
    if missing:
        print(
            "\nMissing tools limit which test levels can run. Record "
            "the gap in the audit notes; do not claim the level."
        )
    return 0


if __name__ == "__main__":
    sys.exit(main())
