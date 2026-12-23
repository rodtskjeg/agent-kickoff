#!/usr/bin/env bash
# agent-kickoff stack audit: collects facts, prints one JSON object. Changes nothing.
#   audit.sh            run inside (or above) the project to audit
# Output: signals of the project, installed plugins with their always-on token cost,
# catalog tools that match this project, and enabled plugins that don't seem to fit it.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
CATALOG="${AGENT_KICKOFF_CATALOG:-$HERE/../catalog.json}"
command -v jq >/dev/null 2>&1 || { echo '{"error":"jq is required"}'; exit 1; }

root=$(git rev-parse --show-toplevel 2>/dev/null) || root="$PWD"
cd "$root" || exit 1

# --- project signals --------------------------------------------------------------------
if git rev-parse --git-dir >/dev/null 2>&1; then
  list_files() { git ls-files 2>/dev/null; }
else
  list_files() { find . -type f -not -path '*/.git/*' -not -path '*/node_modules/*' 2>/dev/null | sed 's|^\./||'; }
fi
files_list=$(list_files)
files=$(printf '%s\n' "$files_list" | grep -c . )
docs=$(printf '%s\n' "$files_list" | grep -ciE '\.(md|mdx|rst|pdf|txt|adoc)$')

langs=$(printf '%s\n' "$files_list" | sed -n 's/.*\.\([A-Za-z0-9]*\)$/\1/p' | awk '
  { m["ts"]="typescript"; m["tsx"]="typescript"; m["js"]="javascript"; m["jsx"]="javascript"; m["mjs"]="javascript";
    m["py"]="python"; m["dart"]="dart"; m["go"]="go"; m["rs"]="rust"; m["java"]="java"; m["kt"]="kotlin";
    m["swift"]="swift"; m["rb"]="ruby"; m["php"]="php"; m["cs"]="csharp"; m["cpp"]="cpp"; m["cc"]="cpp";
    m["c"]="c"; m["h"]="c"; m["sh"]="shell"; m["bash"]="shell"; m["scala"]="scala"; m["ex"]="elixir"; m["vue"]="vue"; m["svelte"]="svelte";
    if ($1 in m) c[m[$1]]++ }
  END { for (l in c) if (c[l] >= 3) print l }' | sort | jq -R . | jq -cs .)

fw=()
has_dep() { [[ -f package.json ]] && jq -e --arg d "$1" '((.dependencies // {}) + (.devDependencies // {})) | has($d)' package.json >/dev/null 2>&1; }
for pair in next:next react:react vue:vue svelte:svelte @angular/core:angular express:express @nestjs/core:nestjs \
            vercel:vercel @supabase/supabase-js:supabase react-native:react-native nuxt:nuxt astro:astro; do
  has_dep "${pair%%:*}" && fw+=("${pair##*:}")
done
[[ -f pubspec.yaml ]] && grep -qE '^[[:space:]]*flutter:' pubspec.yaml && fw+=(flutter)
[[ -f vercel.json ]] && fw+=(vercel)
pyreq=$(cat pyproject.toml requirements*.txt Pipfile 2>/dev/null | tr '[:upper:]' '[:lower:]')
for p in django fastapi flask; do [[ "$pyreq" == *"$p"* ]] && fw+=("$p"); done
[[ -f Gemfile ]] && grep -q "rails" Gemfile && fw+=(rails)
grep -qs "spring-boot" pom.xml build.gradle build.gradle.kts && fw+=(spring)
frameworks=$(printf '%s\n' "${fw[@]:-}" | grep . | sort -u | jq -R . | jq -cs .)

root_files=$(find . -mindepth 1 -maxdepth 1 -exec basename {} \; 2>/dev/null | jq -R . | jq -cs .)
html=$(printf '%s\n' "$files_list" | grep -ciE '\.(html|css|scss)$')

signals=$(jq -n --argjson files "$files" --argjson docs "$docs" --argjson langs "$langs" \
  --argjson frameworks "$frameworks" --argjson root_files "$root_files" --argjson html "$html" '
  {files:$files, docs:$docs, langs:$langs, frameworks:$frameworks, root_files:$root_files,
   web_ui: ((($frameworks - ($frameworks - ["next","react","vue","svelte","angular","nuxt","astro"])) | length > 0) or $html >= 5),
   code: ($langs | length > 0)}')

# --- installed tools ---------------------------------------------------------------------
has_claude=false; installed='[]'
if command -v claude >/dev/null 2>&1; then
  has_claude=true
  raw=$(claude plugin list --json 2>/dev/null || echo '[]')
  jq -e 'type=="array"' >/dev/null 2>&1 <<<"$raw" || raw='[]'
  installed=$(jq -c 'unique_by(.id) | map({id, enabled, scope})' <<<"$raw")
  while IFS= read -r id; do
    [[ -z "$id" ]] && continue
    tok=$(claude plugin details "${id%@*}" 2>/dev/null | sed -n 's/.*Always-on:[^0-9]*\([0-9,]*\).*/\1/p' | head -1 | tr -d ,)
    installed=$(jq -c --arg id "$id" --argjson t "${tok:-null}" 'map(if .id==$id then .always_on_tokens=$t else . end)' <<<"$installed")
  done < <(jq -r '.[] | select(.enabled) | .id' <<<"$installed")
fi

has_codex=false; codex_plugins='[]'
if command -v codex >/dev/null 2>&1; then
  has_codex=true
  codex_plugins=$(codex plugin list 2>/dev/null | awk '/@/ && /installed/ {print $1}' | jq -R . | jq -cs .)
fi

# commands and skill folders that indicate a catalog tool is already there
present='[]'
while IFS= read -r c; do
  [[ -n "$c" ]] && command -v "$c" >/dev/null 2>&1 && present=$(jq -c --arg c "cmd:$c" '. + [$c]' <<<"$present")
done < <(jq -r '.tools[].detect.commands[]' "$CATALOG")
for d in "$HOME/.claude/skills" "$HOME/.agents/skills"; do
  [[ -d "$d" ]] || continue
  for s in "$d"/*/; do [[ -d "$s" ]] && present=$(jq -c --arg c "skill:$(basename "$s")" '. + [$c]' <<<"$present"); done
done

# --- match ------------------------------------------------------------------------------
jq -n --slurpfile cat "$CATALOG" --argjson s "$signals" --argjson inst "$installed" \
  --argjson present "$present" --argjson codex "$codex_plugins" --arg root "$root" \
  --argjson hc "$has_claude" --argjson hx "$has_codex" '
  def cond($c):
    if $c == "any" then true
    elif $c == "code" then $s.code
    elif $c == "web_ui" then $s.web_ui
    elif ($c | startswith("files>=")) then $s.files >= ($c | ltrimstr("files>=") | tonumber)
    elif ($c | startswith("docs>=")) then $s.docs >= ($c | ltrimstr("docs>=") | tonumber)
    elif ($c | startswith("lang:")) then ($s.langs | index($c | ltrimstr("lang:"))) != null
    elif ($c | startswith("framework:")) then ($s.frameworks | index($c | ltrimstr("framework:"))) != null
    elif ($c | startswith("file:")) then ($s.root_files | index($c | ltrimstr("file:"))) != null
    else false end;
  def first_match($conds): [ $conds[] | select(cond(.)) ] | first;
  ($cat[0]) as $c
  | ($inst | map(.id)) as $ids
  | ($inst | map(select(.enabled)) ) as $on
  | {
      repo_root: $root,
      tools: {claude: $hc, codex: $hx},
      signals: $s,
      installed: ($inst | map(. as $p | . + (($c.plugin_relevance[] | select(.plugin_id == $p.id)
                  | {relevant: (first_match(.relevant_when) != null), why}) // {relevant: null}))),
      always_on_total: ($on | map(.always_on_tokens // 0) | add // 0),
      suggest: [ $c.tools[]
                 | select((.use_when | length) > 0)
                 | select(([.detect.plugin_ids[] | select(($ids | index(.)) or ($codex | index(.)))] | length) == 0)
                 | select(([.detect.commands[] | "cmd:" + .] + [.detect.skills[] | "skill:" + .]
                          | map(select(($present | index(.)) != null)) | length) == 0)
                 | first_match(.use_when) as $m | select($m != null)
                 | {id, name, matched: $m, what, adds, install, warning, docs} ],
      on_request: [ $c.tools[] | select((.use_when | length) == 0) | {id, name, fit} ],
      consider_disable: [ $on[] as $p | $c.plugin_relevance[] | select(.plugin_id == $p.id)
                          | select(first_match(.relevant_when) == null)
                          | {id: $p.id, always_on_tokens: $p.always_on_tokens, why: ("not used here: " + .why)} ],
      unrated: [ $on[] | select((.always_on_tokens // 0) > 0 and (.id | endswith("@builtin") | not))
                 | select(.id as $i | ($c.plugin_relevance | map(.plugin_id) | index($i)) == null)
                 | {id, always_on_tokens} ],
      codex_plugins: $codex,
      catalog_verified: $c.verified
    }'
