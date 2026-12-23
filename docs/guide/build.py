# Builds docs/guide/guide-*.pdf from the Markdown: python build.py guide-en.md out.html en  (PUBLIC=1 for the community cover),
# then print out.html to PDF (e.g. Chrome: --headless --print-to-pdf). Needs: pip install markdown

import sys, markdown, re

src, out = sys.argv[1], sys.argv[2]
lang = sys.argv[3] if len(sys.argv) > 3 else "en"
md = open(src, encoding="utf-8").read()
body = markdown.markdown(md, extensions=["tables", "fenced_code"])
body = body.replace("\\|", "|")
# Label badges
body = re.sub(r"<strong>\[(Official|Inference|Unverified)\]</strong>",
              lambda m: f'<span class="tag {m.group(1).lower()}">{m.group(1)}</span>', body)

cover = """
<section class="cover">
  <div class="kicker">Learning guide · December 2026</div>
  <h1 class="ctitle">Using Claude properly in your projects</h1>
  <p class="sub">Claude Code, the Claude app, context, ask-first workflows, model and effort choice, and the Claude Certified Architect exam</p>
  <div class="qr">
    <h3>Quick reference</h3>
    <table>
      <tr><th>Habit</th><th>How</th></tr>
      <tr><td>Give Claude what it can't see</td><td>A brief: goal, why, <code>@files</code>, constraints, scope, <b>done when</b> (a runnable command)</td></tr>
      <tr><td>Give it a pass/fail check</td><td>A failing test first for bugs; tests, typecheck and lint before "done"</td></tr>
      <tr><td>Enforce hard rules in code</td><td><code>permissions.deny</code> and hooks, not CLAUDE.md prose</td></tr>
      <tr><td>Reset context</td><td>One task per session, <code>/clear</code> between tasks, <code>/compact &lt;focus&gt;</code></td></tr>
      <tr><td>Plan before building</td><td>Plan mode: <code>Shift+Tab</code> or <code>/plan</code></td></tr>
      <tr><td>Unclear feature</td><td>"Interview me until you could write the spec, then write it to SPEC.md", then build in a fresh session</td></tr>
      <tr><td>Review</td><td>A second session or <code>/code-review</code>, never the session that wrote the code</td></tr>
      <tr><td>Keep CLAUDE.md lean</td><td>Under about 200 lines: commands, gotchas, decisions. Run <code>/init</code>, then prune</td></tr>
      <tr><td>Tune the cost</td><td><code>/effort</code> (low to max), <code>/model</code>, <code>/usage</code></td></tr>
      <tr><td>Automate it</td><td>Session hook + <code>intake</code> (any task) + <code>kickoff</code> (new repo) + <code>brief</code> (coding spec) + <code>stack</code> (save tokens) + deny rules</td></tr>
      <tr><td>Keep learning</td><td><code>/output-style</code> Explanatory or Learning; ask "what could break?"</td></tr>
    </table>
    <p class="legend">Labels used in this guide:
      <span class="tag official">Official</span> Anthropic docs ·
      <span class="tag inference">Inference</span> synthesis ·
      <span class="tag unverified">Unverified</span> secondary or unconfirmed</p>
  </div>
</section>
"""

RU = [
("Learning guide · December 2026","Учебное руководство · декабрь 2026"),
("Using Claude properly in your projects","Как правильно использовать Claude в своих проектах"),
("Claude Code, the Claude app, context, ask-first workflows, model and effort choice, and the Claude Certified Architect exam","Claude Code, приложение Claude, контекст, работа «сначала вопросы», выбор модели и effort, экзамен Claude Certified Architect"),
("Quick reference","Краткая шпаргалка"),("<th>Habit</th><th>How</th>","<th>Привычка</th><th>Как</th>"),
("Give Claude what it can't see","Дайте Claude то, чего он не видит"),
("A brief: goal, why, <code>@files</code>, constraints, scope, <b>done when</b> (a runnable command)","Бриф: цель, зачем, <code>@files</code>, ограничения, объём, <b>готово, когда</b> (команда для запуска)"),
("Give it a pass/fail check","Дайте проверку «прошло/не прошло»"),
("A failing test first for bugs; tests, typecheck and lint before \"done\"","Для багов сначала падающий тест; тесты, типы и линтер до «готово»"),
("Enforce hard rules in code","Жёсткие правила — в коде"),
("<code>permissions.deny</code> and hooks, not CLAUDE.md prose","<code>permissions.deny</code> и хуки, а не текст в CLAUDE.md"),
("Reset context","Сбрасывайте контекст"),
("One task per session, <code>/clear</code> between tasks, <code>/compact &lt;focus&gt;</code>","Одна задача на сессию, <code>/clear</code> между задачами, <code>/compact &lt;focus&gt;</code>"),
("Plan before building","Сначала план"),("Plan mode: <code>Shift+Tab</code> or <code>/plan</code>","Plan mode: <code>Shift+Tab</code> или <code>/plan</code>"),
("Unclear feature","Неясная фича"),
("\"Interview me until you could write the spec, then write it to SPEC.md\", then build in a fresh session","«Interview me until you could write the spec, then write it to SPEC.md», затем реализация в новой сессии"),
("<td>Review</td>","<td>Ревью</td>"),
("A second session or <code>/code-review</code>, never the session that wrote the code","Вторая сессия или <code>/code-review</code>, но не та сессия, что писала код"),
("Keep CLAUDE.md lean","Короткий CLAUDE.md"),
("Under about 200 lines: commands, gotchas, decisions. Run <code>/init</code>, then prune","Меньше ~200 строк: команды, подводные камни, решения. <code>/init</code>, затем сократить"),
("Tune the cost","Управляйте стоимостью"),("(low to max)","(от low до max)"),
("Keep learning","Продолжайте учиться"),
("Automate it","Автоматизируйте"),("Session hook + <code>intake</code> (any task) + <code>kickoff</code> (new repo) + <code>brief</code> (coding spec) + <code>stack</code> (save tokens) + deny rules","Хук сессии + <code>intake</code> (любая задача) + <code>kickoff</code> (новый репозиторий) + <code>brief</code> (спецификация) + <code>stack</code> (экономия токенов) + правила запрета"),
("<code>/output-style</code> Explanatory or Learning; ask \"what could break?\"","<code>/output-style</code> Explanatory или Learning; спрашивайте «что может сломаться?»"),
("Labels used in this guide:","Метки в этом руководстве:"),("Anthropic docs ·","документация Anthropic ·"),
("synthesis ·","вывод автора ·"),("secondary or unconfirmed","вторичный или неподтверждённый источник"),
]
TITLE_EN = "Using Claude properly in your projects"
TITLE_RU = "Как правильно использовать Claude в своих проектах"

css = """
@page { size: A4; margin: 18mm 16mm 18mm 16mm; }
body { font-family: -apple-system, "Helvetica Neue", Arial, sans-serif; font-size: 10pt;
       line-height: 1.5; color: #1d1d1f; }
h1 { font-size: 19pt; line-height: 1.25; margin: 0 0 10pt; color: #111; }
h2 { font-size: 14pt; margin: 20pt 0 6pt; padding-bottom: 3pt; border-bottom: 2px solid #c96442;
     break-after: avoid; }
h3 { font-size: 11.5pt; margin: 14pt 0 4pt; break-after: avoid; }
p { margin: 0 0 8pt; }
a { color: #a0472a; text-decoration: none; }
code { font-family: Menlo, monospace; font-size: 8.6pt; background: #f3f1ec; padding: 0 2px; border-radius: 3px; }
pre { background: #f6f4ef; border: 1px solid #e4dfd5; border-radius: 6px; padding: 8pt 10pt;
      white-space: pre-wrap; break-inside: avoid; }
pre code { background: none; padding: 0; font-size: 8.3pt; }
table { border-collapse: collapse; width: 100%; margin: 6pt 0 12pt; font-size: 8.8pt; }
th, td { border: 1px solid #ddd6ca; padding: 4pt 6pt; vertical-align: top; text-align: left; }
th { background: #f3eee5; }
tr { break-inside: avoid; }
.tag { display: inline-block; font-size: 7.5pt; font-weight: 600; padding: 0 5px; border-radius: 8px; }
.official { background: #dcefe0; color: #1f5c2e; }
.inference { background: #e2e8f6; color: #23407a; }
.unverified { background: #f8e3d6; color: #8a3b12; }
.cover { break-after: page; }
.kicker { color: #c96442; font-weight: 600; text-transform: uppercase; letter-spacing: .08em; font-size: 9pt; margin-top: 20mm; }
.ctitle { font-size: 30pt; margin: 6pt 0 6pt; }
.sub { font-size: 12pt; color: #555; margin-bottom: 18pt; }
.qr { border: 1px solid #e4dfd5; border-radius: 8px; padding: 10pt 14pt; background: #fcfbf8; }
.qr h3 { margin-top: 0; }
.legend { font-size: 8.5pt; color: #555; margin: 4pt 0 0; }
"""

if lang == "ru":
    for a, b in RU: cover = cover.replace(a, b)
    body = body.replace(">Official<", ">Official<")
import os
if os.environ.get("PUBLIC"):
    cover = cover.replace("Learning guide · December 2026", "Community guide · December 2026 · not affiliated with Anthropic")
    cover = cover.replace("Учебное руководство · декабрь 2026", "Руководство сообщества · декабрь 2026 · не связано с Anthropic")
TITLE = TITLE_RU if lang == "ru" else TITLE_EN
html = f"""<!DOCTYPE html><html lang="{lang}"><head><meta charset="utf-8">
<title>{TITLE}</title><style>{css}</style></head>
<body>{cover}{body}</body></html>"""
open(out, "w", encoding="utf-8").write(html)
print("wrote", out)
