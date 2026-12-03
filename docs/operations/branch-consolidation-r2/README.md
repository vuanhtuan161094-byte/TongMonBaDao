# ONE GAME — R2 Branch consolidation (2026-12-04)

## Verified scope and result
- Snapshot base: e29fc6e558a4b35bb6e3e56fe849e7462c1794e4. All 215 named refs enumerated and compared against that fixed base in 16 batches. Source refs resolved at time of each comparison, not an atomic frozen snapshot. Concurrent commits on active integration were preserved by using ordinary non-forced file creation commits on the existing branch.
- 31 ancestor-only candidates, 81 docs-added review candidates, 101 selective-review candidates, 1 protected main, 1 active integration. The active integration row in 166-179.json is labeled SELECTIVE_REVIEW by generic classification; the aggregate explicitly reclassifies it ACTIVE. No compare errors reported.
- All 16 JSON inventories in docs/operations/branch-consolidation-r2/ give branch names, ahead/behind counts, statuses, and returned file paths/statuses. GitHub compare results are ancestry-relative, not proof that files are missing from current HEAD or that a candidate is obsolete; file list may be capped by API.
- No branch was created, deleted, merged or force-pushed. No gameplay, Core, EXP, save, art, or runtime code was changed by R2. Main untouched.

## Selected reference recovery
Commit 73f3a1399f7e9c6f34816dbd70f1ce8b8c7a644b:
docs/archive/branch-consolidation-r2/RESEARCH_RECOVERY_20261204.md
Five missing source documents from four branches, containing JX/JX2/Kiem The skill mechanics research, VFX forensic research, forge exactly-once QA invariants, standalone VFX library README and runtime contract. All five original full text sequences verified present in archive after commit; original blob SHA provenance recorded. Combined archive, not standalone runtime/tool implementation or active design. No external assets imported. Old character studio rig plugin excluded because current no-rig constraint.

## Triage rules
- Ancestor-only: no merge needed; recheck live ref and PR dependencies before authorized removal.
- Docs-added: archive only if useful and missing; current locked designs override old instructions, numerical values and authorizations. Do not bulk restore governance or superseded specifications.
- Selective-review: compare actual HEAD content, identify concrete missing behavior or asset, inspect conflicts/dependencies, import only compatible deltas. No legacy bulk merge or ancestry-only integration claim. V6.3 disabled, no rig. One writer per overlapping path.
- Standalone VFX tool requires local source inventory and Godot evidence; README/contract recovered but executable tool not ported or tested. Prior source validation is not current build acceptance.

## Status
Branch metadata coverage COMPLETE; functional consolidation PARTIAL. Remaining 81/101 candidate categories are not all audited at file-content level; selected archival recovery does not close any entire divergent code branch. Runtime/CI acceptance not asserted. No Codex Cloud. Web only.

Next: prioritize actionable studio/asset tools and active runtime missing deltas; avoid spending cycles redoing historical comparison. Recheck CI and exact current HEAD before any gameplay import.