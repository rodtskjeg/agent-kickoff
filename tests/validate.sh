#!/usr/bin/env bash
# Static checks: SKILL.md frontmatter (Agent Skills format), JSON manifests, version sync.
# Run: bash tests/validate.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
err() { echo "FAIL $*"; fail=1; }

for f in "$ROOT"/skills/*/SKILL.md; do
  dir=$(basename "$(dirname "$f")")
  [[ $(head -1 "$f") == "---" ]] || err "$f: must start with a --- frontmatter block"
  fm=$(awk 'NR==1{next} /^---$/{exit} {print}' "$f")
  name=$(printf '%s\n' "$fm" | sed -n 's/^name: *//p')
  desc=$(printf '%s\n' "$fm" | sed -n 's/^description: *//p')
  [[ "$name" == "$dir" ]] || err "$f: name '$name' must equal folder '$dir'"
  [[ "$name" =~ ^[a-z0-9]([a-z0-9-]{0,62}[a-z0-9])?$ ]] || err "$f: name must be lowercase letters, digits, hyphens (max 64)"
  [[ -n "$desc" && ${#desc} -le 1024 ]] || err "$f: description must be 1-1024 characters (is ${#desc})"
  [[ $fail == 0 ]] && echo "PASS skill $dir (description ${#desc} chars)"
done

for j in "$ROOT"/.claude-plugin/*.json "$ROOT"/hooks/hooks.json; do
  if jq empty "$j" 2>/dev/null; then echo "PASS valid JSON ${j#"$ROOT"/}"; else err "invalid JSON: $j"; fi
done

v1=$(jq -r .version "$ROOT/.claude-plugin/plugin.json")
v2=$(jq -r '.plugins[0].version' "$ROOT/.claude-plugin/marketplace.json")
if [[ "$v1" == "$v2" ]]; then echo "PASS versions match ($v1)"; else err "plugin.json version $v1 != marketplace.json $v2"; fi
if grep -q "## \[$v1\]" "$ROOT/CHANGELOG.md" 2>/dev/null; then echo "PASS CHANGELOG has $v1"; else err "CHANGELOG.md has no entry for $v1"; fi

exit $fail
