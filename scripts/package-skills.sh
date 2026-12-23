#!/usr/bin/env bash
# Build one zip per skill for uploading to the claude.ai app (Settings → Capabilities → Skills).
# Usage: bash scripts/package-skills.sh [out-dir]   (default: dist/)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$ROOT/dist}"
mkdir -p "$OUT"
for d in "$ROOT"/skills/*/; do
  n=$(basename "$d")
  rm -f "$OUT/$n.zip"
  (cd "$ROOT/skills" && zip -qr -X "$OUT/$n.zip" "$n" -x '*/.agent-kickoff' '*.DS_Store')
  echo "built $OUT/$n.zip"
done
