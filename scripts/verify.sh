#!/usr/bin/env bash
# verify.sh — validate the n9_build_design repository (run from anywhere).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
bash -n install.sh
for f in .opencode/skills/*/scripts/*.sh; do
  [ -e "$f" ] || continue
  bash -n "$f"
done
python3 scripts/verify.py "$@"
