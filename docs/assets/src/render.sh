#!/usr/bin/env bash
# Re-render the PNG assets from their HTML sources with headless Chrome.
# Run from the repo root: bash docs/assets/src/render.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
shot() { # html out width height scale
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --default-background-color=00000000 \
    --force-device-scale-factor="$5" --window-size="$3,$4" --screenshot="$2" "file://$1" 2>/dev/null
}
shot "$ROOT/docs/assets/src/cover.html" "$ROOT/docs/assets/cover.png" 1280 640 2
shot "$ROOT/docs/assets/src/cover.html" "$ROOT/docs/assets/social-preview.png" 1280 640 1
shot "$ROOT/docs/assets/src/icon.html"  "$ROOT/.claude-plugin/icon.png" 512 512 1
ls -la "$ROOT/docs/assets/"*.png "$ROOT/.claude-plugin/icon.png"
