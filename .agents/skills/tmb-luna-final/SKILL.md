---
name: tmb-luna-final
description: Finish authorized Tông Môn Bá Đạo Godot game batches with real gameplay, coherent fullscreen UI, sprite/VFX quality, bounded context, targeted QA and exact-SHA Web delivery.
---
# TMB Luna FINAL — single entry point
Use this router instead of loading every skill. AGENTS.md, owner scope and locked mechanics remain authoritative. This does not authorize new gameplay or release changes.

## CONTINUOUS MULTI-BATCH EXECUTION UNTIL PRODUCT COMPLETION
This is the governing execution rule for a multi-system production mission. A checkpoint, passing batch, successful CI run, Web update, or handoff is a progress save, never a reason to stop. Continue within the expressly authorized scope only; at its boundary present the next permitted option, not a new implementation mission. CURRENT_CHECKPOINT Q01–Q07 is the sole product queue.

After every coherent batch:
1. Verify only the affected gameplay, save-integrity, runtime, visual, or export behavior; preserve existing tests and gates.
2. Record an accurate short checkpoint, including candidate/QA-pending status where applicable.
3. Commit the owned files and push the commit to the current authorized PR branch after confirming its remote head can be advanced without overwriting another writer. Never force-push, reset, merge, or stage unrelated user/agent changes.
4. Select the next unfinished item from the active owner mission and continue in this session. Do not wait for per-skill, per-school, or per-batch approval when the scope and approved decisions already cover the work.

Do not voluntarily conclude after one batch or after a milestone passes. Continue until the stated product-completion conditions are met. If a hard execution/environment limit prevents further work, leave an exact-SHA checkpoint with owned paths, verified results, remaining priorities, blocker, and the next command; describe the product as incomplete. Never claim completion from CI, a checkpoint, a prototype, or a report alone.

## LEAN CI
Keep exactly one lightweight automatic smoke workflow on the deployment branch, scoped to game source, scenes, runtime assets and workflow changes. Its push path runs the topology guard, seeds the exact source-validated Godot 4.7.2 global-class registry, and runs the canonical Save/Warehouse smoke; it does not run the minutes-long full project/global-class scan. After source class declarations change, refresh the tracked registry only from a successful pinned strict scan. A manual `workflow_dispatch` always runs that unchanged strict scan; it remains required at integrated final acceptance and has no skip input. Keep `.godot` import caching version-scoped and manual-only. Focused tests, cumulative regression, VFX Lab, screenshots, videos, native capture and release gates stay available through `workflow_dispatch` or `workflow_call`; do not delete tests or relax Save-integrity assertions. Never cancel an active CI run, including superseded push smoke; each manual acceptance run is isolated from later runs and pushes. Key visual/evidence runs by exact SHA so later work cannot erase their artifacts. Publish the single canonical Web build manually after a coherent production batch, not on each code push. When changing topology, inventory every event trigger and verify only the smoke workflow remains automatic.

Keep the push smoke light: validate and seed the small tracked Godot global-class registry, run the workflow-topology guard, then run the canonical Save/Warehouse check. The pinned full strict project/script scan stays in the manually dispatched acceptance path (default on) with a Godot-version-scoped `godot/.godot` import cache. A cache may optimize imports during that manual scan, but it never substitutes for the strict scan or Save/Warehouse check and never stores release evidence.

1. Safely check git status, branch and remote HEAD; reconcile without overwriting dirty files or other writers. Read current owner task and applicable latest checkpoint entries. Continue existing work, never restart the game.
2. Load docs/operations/luna/final/PLAYBOOK.md. Open only the relevant specialist/reference below; do not ingest the whole kit, history or art folder.
3. Choose the next substantial authorized player-facing batch in the active mission; inspect the existing live scene and screenshot before change. Trace UI command -> real runtime authority -> state/receipt/save -> refreshed UI. Avoid fake controls, new authorities, new broad inheritance layers and checklist-only implementation. Continue to the next batch after checkpointing.
4. Use bounded search tools: V2 tmb_inspect.py for symbols/API/assets/CI; tmb_final.py for knowledge, literal resource dependencies, coarse image similarity and before/after diff. Read actual source and relevant owner decisions after search. Tool output is evidence lead, not authority or aesthetic approval.
5. Implement real gameplay and visual improvements with reusable existing code/assets. Missing art is a localized gap: preserve approved sources, use honest temporary presentation only where permitted, record gap and finish independent work. No rig, no unauthorized VFX unlock, no merge, no Cloud launch. Do not weaken mandatory gates.
6. Run the smallest meaningful checks while editing, then affected cumulative gates plus an integrated real journey at closure; reuse existing Godot/CI scripts. For visual work review actual before/after frames at 1x and same state; do not use hash as aesthetic score. Fix substantive failures, not test expectations. Preserve physical/owner acceptance distinctions.
7. For each batch, deliver its commit, authorized canonical Web update if applicable, exact-SHA evidence, known gaps, and a concise checkpoint, then continue implementation. At genuine session/environment exhaustion, save a resumable handoff. Only declare the overall mission complete when its product criteria are met. No claims of usage savings without benchmark.
## Route references only as needed
- Gameplay, economy, progression: existing tmb-gameplay-closure / tmb-balance-lab / tmb-autoplay-ai; canonical source specs and V2 JOURNEYS.csv.
- UI/world: existing tmb-ui-playtest, V2 UI_ENGINEERING.md, final VISUAL_REVIEW.md.
- VFX/animation: existing tmb-vfx-art-director, tmb-asset-gate and locked Art-First V4; final visual review supplements, not replaces them.
- QA/Web/performance: existing tmb-godot-evidence, V2 QA_AND_WEB.md, final RECOVERY_AND_EVAL.md.
- Dependency and knowledge: V2 ARCHITECTURE_AND_API.md; final PLAYBOOK.md and tools.
