---
name: tmb-luna-delivery
description: "Execute authorized TMB large-batch product work efficiently: scoped context, full-screen UI, real player loops, targeted Godot QA, Web delivery and resumable evidence."
---
# TMB Luna delivery
1. Read root AGENTS and docs/operations/luna/PRODUCT_CONTRACT.md. Identify owner packet and allowed paths, active writer, HEAD and dirty files. Read only matching canonical spec, latest checkpoint section and actual source; load one existing specialist per active domain. Do not ingest asset binaries, full history, generated evidence or all skills.
2. Run git status --short, git rev-parse HEAD, git ls-files for relevant folders; use rg -n on exact scene/symbol. Existing entry scene is godot/scenes/p3/p3_2_landscape_sect.tscn (verify project.godot). Trace signal/input -> authority -> receipt/save -> rendering. Reuse existing scene, controls, asset registry and CI instead of creating alternatives.
3. Plan one substantial batch of connected vertical slices; implement real player actions end-to-end. No new design constants without approval, no fake UI or mock gameplay. Each feature has success/failure feedback, save behavior if stateful, and a return path. If missing asset or environment blocks one item, log exact blocker and continue independent allowed work.
4. UI: inspect existing runtime and reference at 1280x720; change actual layout and hierarchy, not just palette. Full-screen facility scene, meaningful focal art, concise HUD, readable labels, touch navigation. Check before/after; never mark beauty based on tests.
5. Run narrow checks during coding, one integrated closure gate per batch per canonical policy; use existing scripts/workflows. Record exact SHA and result; fix actual blockers, not tests. Do not falsely certify physical or owner acceptance. Preserve VFX source gates and production holds.
6. Update existing CURRENT_CHECKPOINT.md and NEXT_CHAT_HANDOFF.md (concise latest section only). Include tested SHA, changed paths, player journey, evidence links, residual defects, next safe action. Push only if authorized; no merge. Avoid duplicating design or history. Stop at genuine permission/runtime blockers, not asset gaps. Report 2–3 next options.
Use tools/luna/tmb_context.py locally from repo root to find tracked relevant files without reading binaries; use --help. No extra dependency.
