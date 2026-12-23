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

CAT="$ROOT/skills/stack/catalog.json"
if [[ -f "$CAT" ]]; then
  bad=$(jq -r '
    (.tools[] | select((.id and .name and .repo and .license and .what and .install and .adds and .detect
                        and (.use_when | type == "array")) | not) | "tool missing fields: \(.id // .name // "?")"),
    (.tools | group_by(.id)[] | select(length > 1) | "duplicate tool id: \(.[0].id)"),
    (.tools[] | select(.repo | test("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$") | not) | "bad repo: \(.repo)"),
    ([.tools[].use_when[], .plugin_relevance[].relevant_when[]][]
       | select(test("^(any|code|web_ui|files>=[0-9]+|docs>=[0-9]+|(lang|framework|file):[A-Za-z0-9._-]+)$") | not)
       | "unknown condition: \(.)"),
    (if (.verified | test("^[0-9]{4}-[0-9]{2}-[0-9]{2}$")) then empty else "verified must be YYYY-MM-DD" end)
  ' "$CAT" 2>&1)
  if [[ -z "$bad" ]]; then echo "PASS catalog ($(jq '.tools | length' "$CAT") tools)"; else err "catalog: $bad"; fi
fi

v1=$(jq -r .version "$ROOT/.claude-plugin/plugin.json")
v2=$(jq -r '.plugins[0].version' "$ROOT/.claude-plugin/marketplace.json")
if [[ "$v1" == "$v2" ]]; then echo "PASS versions match ($v1)"; else err "plugin.json version $v1 != marketplace.json $v2"; fi
if grep -q "## \[$v1\]" "$ROOT/CHANGELOG.md" 2>/dev/null; then echo "PASS CHANGELOG has $v1"; else err "CHANGELOG.md has no entry for $v1"; fi

exit $fail
