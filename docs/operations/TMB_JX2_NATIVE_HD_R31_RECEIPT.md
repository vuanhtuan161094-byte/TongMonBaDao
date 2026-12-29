# JX2 Native HD R3.1 — private staging and candidate binding

Status: PARTIAL — PRIVATE_STAGE_PASS / BINDING_CODE_COMMITTED / GODOT_ENGINE_BLOCKED / NO_CANONICAL_ACTIVATION.
Inherits 8e94078d9dad31cf81eb4d41b7b9e865c13ec771. Existing R1/R2 and original Practical archive restored in authorized local workspace. Actual Python staging ran against the complete pinned ZIPs; SHA256, CRC, all 423 pages and 9780 frame rectangles, pivot, density, dimensions, exact positive timing passed. No new render or duplicate full art QA.

## Actual private pilot
6 HD clips: R1 MA_STD weapon 3 guard/run, MA_STD weapon 1 guard; R2 CF02-05 and CF02-11 unarmed guard, FM_SEX unarmed guard. These are source identities, NOT canonical inventory mappings. The three R1 baseline pairs match pre-HD Practical atlas SHA, source clip, native samples and interval exactly. No R2 pre-HD pairs staged; do not mislabel R2 as an A/B.
HD pages total 2473111 encoded bytes; 2993365 bytes including three baseline pages. Largest selected HD page = 2564352 decoded RGBA bytes. R1 original paired pages = 7864320 RGBA bytes each; paired HD pages = 1790976, 2041088, 1356800 respectively. These are calculated decoded allocation sizes, not measured Web heap/GPU or bundle deltas. Aggregate HD 2196232016 decoded bytes if all pages resident; do not preload.

## Implemented code
- tools/game-production/stage_jx2_hd.py: actual executed SHA/CRC/manifest validation and explicit private selection, hash-named raw PNG .bin pages (no accidental downsample import), optional exact R1 baseline pair verification. New output directory required. Private assets/catalog not committed.
- godot/src/presentation/p3/jx2_hd_candidate_binding.gd: explicit source identity/clip contract, SHA-256 at load, decode only active page, release old page before switch, fallback original visibility on mismatch/invalid frame/rollback. No clock or game-state writes; use external source frame index. Candidate binding must be placed at same logical foot and scale, not add an extra weapon or claim missing directional parity. Per-binding single active page; no global multi-actor cache/budget manager yet. Source hash cannot substitute for a verified canonical actor/outfit/weapon mapping.
- godot/tests/presentation/jx2_hd_binding_contract_test.gd: real private catalog contract source, checks actual page activation, all staged frame indices, wrong weapon rejection and rollback. Test written but NOT executed in Godot.

## Reproduce in existing authorized 4.8 environment
Run staging with the two restored ZIP paths, --baseline original Practical ZIP, --out NEW_PRIVATE_DIR, and --key for each exact source atlas key. Run existing compact test, then:
godot --headless --path godot --script res://tests/presentation/jx2_hd_binding_contract_test.gd -- /private/stage/catalog.json
For Web export use an isolated candidate build, copy only selected catalog.json and raw pages under a private resource path and include the exact .bin/.json files in export filters. Retain baseline renderer until verified successful activation. Canonical actor route still requires exact mapping and clock wiring; no invented mapping. Actual before/after Web images, timing, capture and measurements remain required.

## Engine blocker
Local Godot absent; direct GitHub download DNS failed. Official 4.8 editor release exists (SHA256 df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893), but available transfer rejected binary download. Matching official templates not installed. Downloaded earlier authorized artifact 17375108937; contained evidence only, no engine/WASM/PCK. Existing connector cannot dispatch a private runner; rerun old SHA would not test this code. No Web run, no actual Godot contract execution, no FPS/load measurements, no new image or motion labeled Web. No Codex Cloud, no new workflow, no main merge. Original runtime, Q06, Save, gameplay and locked assets untouched. Rollback by reverting this additive commit or disabling opt-in binding; no live path changed.
