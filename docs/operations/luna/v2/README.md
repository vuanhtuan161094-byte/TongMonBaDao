# TMB LUNA PERFORMANCE V2 — read-only engineering support
Scope: independent tools/docs/skill, PR #72; not authorization for runtime changes or a second game. Baseline investigation 6925e5358b427d7f712b53e5aff3062152592521. Read current HEAD before applying any finding. Existing AGENTS, owner locks and Art-First V4 remain binding.
## Run from repository root (Python 3.9+, standard library)
- python tools/luna/v2/tmb_inspect.py symbols --query facility --limit 40
- python tools/luna/v2/tmb_inspect.py symbols --query perform_work --api
- python tools/luna/v2/tmb_inspect.py assets --query map01 --limit 50
- python tools/luna/v2/tmb_inspect.py assets --query aschar --limit 50
- python tools/luna/v2/tmb_inspect.py ci --limit 50
- python tools/luna/v2/tmb_inspect.py web /path/to/export
- python tools/luna/v2/tmb_inspect.py evidence /path/to/captures
- python tools/luna/v2/tmb_inspect.py benchmark baseline.json candidate.json
- python tools/luna/v2/tmb_inspect.py selftest
Output is JSON to stdout; redirect OUTSIDE tracked game tree if desired. Index uses checked-out tracked paths, no external network, no asset decode except PNG dimensions in evidence, no writes to game, no Godot launches. Asset categories and references are discovery hints, NOT approval or complete dependency graph. Symbols are lexical, not a GDScript compiler. Evidence hashing is not visual acceptance.
## Deliverables
01 source map: ARCHITECTURE_AND_API.md + symbols; 02 API lookup: --api and authority map; 03 asset discovery: assets command; 04 scene decomposition and migration: UI_ENGINEERING.md; 05 design tokens & layout: UI_ENGINEERING.md + ui_tokens.json; 06 JOURNEYS.csv; 07 evidence command + QA_AND_WEB.md; 08 CI inventory + consolidation proposal; 09 Web artifact sizing and plan; 10 benchmark command + BENCHMARK.json. Reference research: RESEARCH.md. All runtime migrations, CI rewiring and usage A/B are deferred to explicitly authorized writers; no claim of speedup yet.
Use skill tmb-luna-v2-engineering when doing a new authorized packet. Do not interrupt active Luna; use next fresh session or an explicit handoff after saving progress.
