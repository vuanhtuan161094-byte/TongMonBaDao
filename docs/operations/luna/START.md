# Start ONE GAME — TMB


- MAP01 art/map/construction/crowd: read [MASTER DESIGN LOCK](../../P3_ASSET_MAP_ENVIRONMENT.md#map01--master-design-lock-2026-12-04) before historical map documents. Next scope LS02 visual concept/calibration only; other ownership locks remain.

Current owner scope: Web only, no merge main, no new branch, no rig, no Codex Cloud.
Use integration/pve-p0-playable-ui-20261103 (Draft PR #72). Fetch live HEAD each session; never treat a historical SHA or this index as the latest gameplay state. Preserve saves/local work. Do not scan the other branches unless explicitly requested.

## Read sequence
1. AGENTS.md, PRODUCT_CONTRACT.md and the currently authorized owner packet.
2. GAMEPLAY_INDEX.json — choose only the relevant domain; inspect actual current code/data. Read required legacy policy sections by topic when applicable.
3. Relevant latest entries of CURRENT_CHECKPOINT.md and NEXT_CHAT_HANDOFF.md only, if needed. Keep both histories intact.
4. Existing focused CI evidence at exact SHA; no new QA suites by default.

## Scope and commands
- Gameplay agent: simulation, gameplay data, progression, economy, PvE, equipment and learning. No UI/UX edits.
- UI/UX agent: presentation, scenes and UI assets. Shared RuntimeOwner, Save, Warehouse, resource contracts, CI and asset activation need one writer per path and coordination. Art approvals remain separate.
- Context: `python tools/luna/tmb_context.py --domain pve boss` or `--domain economy`. Use `--history` only to find an explicitly needed historical file on the current checkout. Use `--asset-summary` for committed asset SHA duplicates and Web exclusion candidates (read-only).
- Existing large-batch skill: .agents/skills/tmb-luna-final/SKILL.md. No duplicate tooling or broad repository scans.
- Web export: godot/export_presets.cfg. Preserve dynamic asset references and existing source art; use existing tools/ui/check_aschar_web_assets.py and tools/ui/optimize_premium_web_imports.py only in the authorized Web pipeline. No changes to UI asset imports in the gameplay agent's scope.

## Handoff
Record only actual changed paths, exact baseline and tested SHA, CI/evidence links, real blockers and next authorized work. Update existing logs rather than making another versioned report. Preserve canonical data, stable IDs, earned receipts and owner gates. No claim of runtime or visual PASS from static inspection.
