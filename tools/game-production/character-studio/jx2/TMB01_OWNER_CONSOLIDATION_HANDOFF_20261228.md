# TMB01 — Owner consolidation handoff (2026-12-28)

**Status: PAUSED_FOR_OWNER_CONSOLIDATION. Information handoff only.** Aligned with Chat02's PAUSED_BY_OWNER handoff at `3e011a04c9d407dce95efa23c3f3cc3acf2fc602`. No new character production, no Codex Cloud job, no master promotion, no main merge. Owner decides next direction after reviewing all tracks.

## Pinned checkpoints
- PR72 open/draft; live integration HEAD observed `b30417bda81515fcf0e06f0bc6a9b0a335eeb40a`.
- Chat01 pre-handoff HEAD `a3b901801b9a42e684e9bebe196f3ba44757b34a`; preserve history. Chat02 branch `jx2/02-costume-equipment` HEAD `3e011a04c9d407dce95efa23c3f3cc3acf2fc602`; six-outfit pilot preceding handoff `590aaff9bf5e82f6586628af8e8017b26264fd11`. No automatic branch merges.
- Native CF03 master Drive `11k7bmseZ_ENlKuIX-CNPLcPa_hgMa2eb` (read-only baseline); R9 index `1ADCRNbVgT6ENMIn3gcp6Pva5Cy8PM3xn`; Practical R8.4 master `1_ocT4IbifcSjgkRXqGN_F387TwJmvtH2`; WP03 `1EXV5cRee_l-m47AFTKTUfX9hqLa8U0M-` (weapon candidate, not implied lock).
- Chat02 handoff: `tools/game-production/character-studio/jx2_02_costume/TMB02_OWNER_CONSOLIDATION_HANDOFF_20261228.md`. Native recovery `1yI3CpGvmZafNeZmqH147KTfxj5eecxYD`; five-outfit studio `1rzBR4ad5wtLtJdpPcHlkmv8cTMmqCFoS`; six-outfit pilot `1Njoq8U7D532vBE4KHszc7KPP2EkHdNQR` SHA256 `3ca2d66e645d8738f7c184804f86ecab011913f77f44226ef0e9995931ee1079`.

## Character work and actual evidence
| Stage | Result | Disposition |
|---|---|---|
| CF03/04 | Four native families MA_STD, MA_SUP, FM_SEX, FM_EFF; 10 male + 10 female shortlist, not 20 production-certified characters | Preserve |
| R1/R2 | Source-matrix native motion; R2 Blender 5.3.1 restored, four packed BLENDs; selected head atlases 512px from 128px source. R2 Drive 1ihyQQJAy_LmLyc5YhX0qyby9wVkVAg28; commit ecd02835260217fdc4b33a55821da7fe5d4d6799 | Reusable candidate, modest art benefit |
| R3 | HD UV vector repaint, 2048px head atlas, four BLENDs; unchanged geometry/weight/UV/rest bones. Drive 11cWbvJxxagKX7CVSqxxTih9b6yH-Gb6w; commit 446ffcd4f5de4ac88faf5aafdfd458b52fd61eac | Not owner-approved; eyes/brows stiff, face flat; do not repeat upscale/repaint without visible improvement |
| R4 | Six auditions, four selected BLENDs; MA_STD/MA_SUP/FM_EFF native subdivision; FM_SEX JX3 donor head and hair. 1024 portraits, 217 native sword source frames, 1394 encoded video frames at 1280x720 60fps, existing CPU source-matrix renderer. Drive 1Wnn0VpKP7iFY34gK9nI6HGclKK9RC9IH SHA256 e636ea4877871a54da09e9438fc362cb476418722cbeb74fddf6a3a05998c02a | Research candidate only, not master |

R4 donor Drive `1vxqLUGFQlY-BNrYLf_KAGfIOvW-nEKhl`, JX3 R4-08 static source. DrawCall_1054/1025/1024 attached rigidly to Bip01 Head; no donor hair animation, no native JX3 rig/animation recovered by this trial. R4 matched sampled poses, rest bones and action ranges but did not certify all headgear, neck, shoulder and hair clearance. Face-only transfer has been discussed but NOT executed. No suitable high-quality male donor verified. R4 Cycles high-resolution run limited by resources; evidence is CPU rasterized 3D, not Godot. Do not conflate encoded 60fps with 60 unique source poses per second.

## Cross-track equipment contract
- Preserve native family-specific HEAD/UPPER/LOWER/WEAPON, bone mapping, per-mesh inverse bind, weights, UVs, source ANI timing and weapon sockets. No forced cross-family matching or automatic replacement of head/hair. Treat a head mesh as a composite asset unless proven separable; donor face/hair may conflict with hats, hair ornaments, masks and shoulder armor.
- Chat02 reports 180 complete source outfits, 58 four-action PASS, 40 parent-follow candidates, 82 HOLD. Six-outfit Canvas pilot: 24 deterministic swap tests pass, HEAD vertices/animation clock/frame preserved, zero JS errors; continuous live swaps and Godot Web not certified. This does not certify R4 donor compatibility.
- R4 FM_SEX donor remains isolated; use original native HEAD for equipment tests unless owner specifically authorizes a new compatibility pilot. No claim that all headgear fits. Retain CF03 and Chat02 native candidate unchanged.
- Chat02 R11A found no verified native HD donor; 58 PASS outfits have <=256px costume atlases; HTTP 403/DNS blockers. Both tracks have limited visual return from recolor, upscale, procedural detail and subdivision. Do not repeat these in bulk.

## Directions pending owner selection (recommendations, not authorization)
1. Recommended: review six native characters with current costume/weapon/VFX candidates at matched gameplay scale 1280x720; establish actual visible deficiencies, then prioritize practical character production.
2. If owner requests HD beauty: one legally accessible verified HD native/donor pilot, compare source appearance and actual compatibility before investing. Face-only transfer is optional, not necessary for current game scale; do not batch until tested.
3. If existing native visuals meet gameplay needs, stop face remaster and select 10+10 native characters, prioritize silhouette, costume, movement and materials. No new rig or invented source, no ImageGen, no duplicate PAK or redundant QA. Keep large representative portraits for review, but acceptance hinges on meaningful game-scale improvement and real motion.
4. Any Codex Cloud assignment, external compute, master promotion or production restart requires separate owner selection. Preserve provenance; commercial rights and Godot native runtime remain unverified.

Chat00 can consolidate this handoff alongside Chat02 without changing assets or merging branches. This is a status freeze and coordination record, not new asset/runtime evidence.
