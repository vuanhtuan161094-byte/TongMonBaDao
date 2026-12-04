# Start ONE GAME — TMB

## Current progress: one entry point

Read [CURRENT_CHECKPOINT — current status](../../../CURRENT_CHECKPOINT.md#tmb-current-status) FIRST, only the section between `TMB_CURRENT_STATUS_BEGIN` and `TMB_CURRENT_STATUS_END`. It is the canonical project progress table, evidence ledger, debts and ordered completion queue. Then read the current header of [NEXT_CHAT_HANDOFF](../../../NEXT_CHAT_HANDOFF.md). Older ACTIVE/LATEST/NEXT headings are historical records, not competing current instructions.

Current production checkpoint: owner-reported **AT03-R5 Natural Modular Terrain**, static and uncommitted; source/artifacts not yet located in this consolidation, Godot/Web acceptance pending. **NEXT: AT07**, four architecture samples, not started. Read [MAP01 MASTER DESIGN LOCK](../../P3_ASSET_MAP_ENVIRONMENT.md#map01--master-design-lock-2026-12-04) before work in map/building/environment/crowd. The old LS02/AT01-first wording does not reset the reported R5 progress or grant runtime activation.

Current owner scope: Web only, no merge main, no new branch, no rig, no Codex Cloud.
Use integration/pve-p0-playable-ui-20261103 (Draft PR #72). Fetch live HEAD each session; never treat a historical SHA or this index as the latest gameplay state. Preserve saves/local work. Do not scan the other branches unless explicitly requested.

## Read sequence

1. Current checkpoint/header and next handoff above; AGENTS.md, PRODUCT_CONTRACT.md and the currently authorized owner packet. Current status records do not replace domain design authority.
2. GAMEPLAY_INDEX.json — choose only the relevant domain; inspect actual current code/data. Read required legacy policy sections by topic when applicable.
3. [Unified gameplay execution](ONE_GAME_UNIFIED_GAMEPLAY_EXECUTION.md) for gameplay: one delivery stream; former A/B labels retain module/history boundaries, not separate approval queues. UI/UX and art gates remain separate.
4. Existing focused CI evidence at exact SHA; distinguish code, focused tests, static self review, owner approval and Web acceptance. Open checkpoint/handoff history only for a specific trace; preserve it intact.

## Scope and commands

- Gameplay: simulation, gameplay data, progression, economy, PvE, equipment and learning. No UI/UX redesign from gameplay scope.
- UI/UX: presentation, scenes and UI assets. Shared RuntimeOwner, Save, Warehouse, resource contracts, CI and asset activation need one writer per path and coordination. Art approvals remain separate.
- Context: `python tools/luna/tmb_context.py --domain pve boss` or `--domain economy`. Use `--history` only to find an explicitly needed historical file on the current checkout. Use `--asset-summary` for committed asset SHA duplicates and Web exclusion candidates (read-only).
- Existing large-batch skill: .agents/skills/tmb-luna-final/SKILL.md. No duplicate tooling or broad repository scans.
- Web export: godot/export_presets.cfg. Preserve dynamic asset references and existing source art; use existing tools/ui/check_aschar_web_assets.py and tools/ui/optimize_premium_web_imports.py only in the authorized Web pipeline. No changes to UI asset imports in gameplay scope.

## Handoff

Update the current checkpoint section in place with actual changed paths, exact baseline/tested SHA, artifact location/hash, CI/native/owner/Web evidence, real blockers and next work packet. NEXT_CHAT_HANDOFF, PR #72 and Issue #56 point to that table instead of duplicating project state. Preserve canonical data, stable IDs, earned receipts and owner gates. No claim of runtime or visual PASS from static inspection; uncommitted owner work remains visible with its source and evidence limits.

