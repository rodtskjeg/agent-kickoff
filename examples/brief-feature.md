# Example: brief for a feature

*Illustrative transcript, shortened.*

```text
› /brief add rate limiting to the public API

  Task type: feature. A few questions first.

? Which endpoints should be limited?
  1. Public API only (recommended)   2. All endpoints
? What limit and what response?
  1. 100 requests/min per API key, 429 with Retry-After (recommended)   2. Other…
? Anti-goals: what should this NOT do?
  1. No new infrastructure (in-memory is fine for now)   2. Other…
? How do we know it's done?
  1. Tests: 101st request in a minute gets 429; pnpm test green (recommended)

  GOAL:        Limit public API to 100 req/min per key, answer 429 + Retry-After
  WHY:         Abuse reports (ticket #412); no infra changes this quarter
  WHERE:       src/api/public/*, follow src/api/middleware/auth.ts pattern
  CONSTRAINTS: in-memory store, no Redis; don't touch internal routes
  SCOPE:       minimal
  DONE WHEN:   pnpm test green incl. new test: request 101 → 429 with Retry-After
  Model: mid tier, medium effort (well specified)

  Save as SPEC.md and implement in a fresh session? (recommended)
› yes
✓ SPEC.md written. Next: /clear, then "implement @SPEC.md".
```
