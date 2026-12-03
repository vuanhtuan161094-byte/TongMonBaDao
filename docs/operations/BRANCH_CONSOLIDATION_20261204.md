# ONE GAME — Branch consolidation R1 (2026-12-04)

Owner request: consolidate gradually, commit to the existing integration branch. No merge to main, no force-push, no new branch. Snapshot: 215 remote branches (100 + 100 + 15 + empty page), compared against integration HEAD `25521fdd3bd612ceda29e716d57777a64b735673`. Only 23 refs compared so far (including main), not full content audit.

## Completed: historical evidence recovery
- Source branch `docs/full-branch-audit-nextsteps-20261025`, source HEAD `07ad2dac1893e904a9ed9bc24575469306cfb6c8`: both changed files recovered, target blob hashes verified equal to source.
- `docs/handoffs/2026-10-25/TMB_ALL_BRANCH_PROGRAM_AUDIT_NEXT_STEPS_2026-10-25.md`: commit `7c4da0ecb36d385ac41281b1caabb508786191b1`.
- `docs/handoffs/2026-10-25/TMB_ALL_GITHUB_BRANCHES_INVENTORY_2026-10-25.csv`: commit `0e571710c009d29b841186fc17abb77bccdbeead`.
- These files are historical records only (131-branch October snapshot); their older design and authority statements do NOT supersede current AGENTS.md, locked designs, or PR #72. Selective content import, not an ancestry merge.

## Ancestor-only candidates (ahead 0 at snapshot)
| Branch | Behind |
|---|---:|
| integration/one-game-v65-20261030 | 3553 |
| rc/one-game-playable-20261101 | 3478 |
| integration/tri-facility-a-b-playable-20261102 | 3381 |
| feature/pve-p0-respawn-receipt-20261103 | 3326 |
| feature/pve-p0-free-hunt-30-20261103 | 3333 |
| integration/master-v3-combat-d7-uiux-20261024 | 3704 |
| integration/pve-unified-rc-20261027 | 3579 |
| feature/dan-tien-c2-ui-p0-20261101 | 3534 |
| feature/sx01-pill-policy-20261031 | 3540 |
| feature/sx02-realm-grade-medicine-20261031 | 3515 |

No branch deletion performed. Recheck live refs and PR dependencies before any cleanup.

## Divergent branches requiring selective review
| Branch | Ahead | Behind | Decision |
|---|---:|---:|---|
| main | 1 | 3734 | Protected; do not edit |
| feature/dev-character-studio-mvp | 1 | 3736 | Compare against current studio before porting |
| tooling/jx-vfx-godot-library-v1-20261030 | 4 | 3734 | Inspect provenance, current pixel VFX compatibility |
| feature/pve-opt01-preserve-assets-viewrow-20261103 | 6 | 3381 | Compare current performance path |
| feature/pve01b-v63-multicamp-gate-20261103 | 29 | 3387 | Compare current PvE and scheduler; V6.3 off |
| qa/g0-natural-newgame-six-v2-pve-20261103 | 6 | 3381 | Review against current test contracts |
| feature/an04-2d-cutout-rig-pilot-20261103 | 22 | 3478 | Historical only; no rig |
| docs/full-branch-audit-nextsteps-20261025 | 2 | 3681 | Both changed blobs recovered |
| docs/project-status-cleanup-20261025 | 1 | 3734 | Do not overwrite current governance |
| feature/v63-d1-content-registry-20261029 | 2 | 3583 | Compare against locked registry |
| feature/codex-b-uiux-b1-20261102 | 1 | 3478 | Review against current design system |
| feature/v63-v64-full-combat-20261029 | 100 | 3583 | No bulk merge; V6.3 off |
| feature/dai-dien-v2-live-p0-20261101 | 125 | 3479 | Compare current building/UI contracts |

## Next implementation rule
192 remaining refs unclassified at snapshot. Compare in batches, inspect exact missing deltas and current implementation before importing. Use the current integration branch and commits by coherent scope; coordinate overlapping writers. Preserve source refs until verified; no deletion, no bulk legacy merge, no Core/EXP changes, no rig, no Codex Cloud. Web only. R1 is documentation recovery only; no runtime or CI acceptance claimed.