# TMB03 — Owner consolidation handoff (2026-12-28)

**Status: HANDOFF_ONLY / VISUAL ACCEPTANCE OPEN.** Consolidate with Chat02 and other production tracks. No new production or master promotion in this handoff; no main merge. No Codex Cloud job submitted. All private asset packages remain in Drive; this file is a pointer and production record, not a binary asset release.

## Live baseline and scope
- Repository vuanhtuan161094-byte/TongMonBaDao; PR72 open/draft, integration head observed `b30417bda81515fcf0e06f0bc6a9b0a335eeb40a`.
- Chat03 branch head before handoff `c12cdf96b3e38c87b858afc160bb07ff6735b914` (SWF R2 receipt). Later R3–R6 and Living Blade pilots are private Drive candidates, NOT commits or accepted runtime masters.
- Chat02 consolidation commit `3e011a04c9d407dce95efa23c3f3cc3acf2fc602`, branch jx2/02-costume-equipment; see tools/game-production/character-studio/jx2_02_costume/TMB02_OWNER_CONSOLIDATION_HANDOFF_20261228.md. Do not alter that branch or costume assets.
- Godot Web 1280×720, automatic combat, JX2-scale. Chat03 owns weapon mesh/texture/material/attachment and equipped weapon effects; Chat01 owns body/animation, Chat02 costume, Chat06 combat skill VFX. Independent layers; no new studio, rig, gameplay, duplicate PAK/decoder, IK micro-QA or main merge. No ImageGen in production.

## Source registry and verified Drive metadata (2026-12-28)
Private Chat03 folder: `10CC1StfNvz9NgJKJ5MoaWRrhwK6yj10T`. Shared hub: `1ncvKGqlXHVmPxJ7YOr_TUd-Gvg5gL2ug`.
| Source | Drive ID | SHA256 / role |
|---|---|---|
| R9 index | 1ADCRNbVgT6ENMIn3gcp6Pva5Cy8PM3xn | e3540de8a0dbfc8b64842a76a3c2d9293c11b9c10f8963a596e46201be915ccc; 375 weapon configurations, 350 unique mesh hashes (not 350 certified weapons) |
| Chat03 R9 handoff | 1knpkb1unahuD5GMWPzKf7srDdvBKChE9 | 632871025c696f57e728a4f4c13eaffe70df19b4b41194cc20dcd727587ae882 |
| WP02 | 1MWn-4J16MlF2CdoyrIbk2HsX4vlzbYQl | 2f010b4ec2771e077a5c9f5c4c7d0ed7b8b4e1205bb095c399382838cf433aed; native attachment/playback pilot |
| WP03 | 1EXV5cRee_l-m47AFTKTUfX9hqLa8U0M- | 02dccd429856652e38debcac6f493ca6e769eb89bb33282d5b6b5499f125f09e; source-first editable baseline, 12 configs/14 meshes/9 textures; visual approval not established |
| Practical R8.4 index | 1WM4icmnIdECM5n7koOvunSzkQcnnemNH | 4bbd94b9faa30b6fa048a4c9952e52935cc94e007f68211e7b0373db79208aae; inherit recorded 28 combinations/148 clips/2424 frames, don't repeat grip study |
| Practical master | 1_ocT4IbifcSjgkRXqGN_F387TwJmvtH2 | 4927f208a12dc5baf4c0c0c537705efb1c75e94344bcb697232a0e8ad45880f4 |
| Blender restore manifest | 1IaVQL9h96tRSaRqWiYrNJtAEktqumDRG | 5.3.1 build 6dba84d904e6; existing five chunks folder 1SBSMoBlPd7J1WzCjPFsmyiviOOs9JdK3; archive SHA256 32949925325bb85ee4273ea4c05841aa7abad81c5549c1543409f6824bc182fe |
| Bach Long R2 source | 1h4B5rFevhnA8HTTLW4zb14lBVCSbrPEY | 15d8e6f6a42bfa7e2f1bfca20378cadde05c1ebf0e9dc249fe0d4f98bb669d1a; R3 exact shader not located |

## Production record / decisions
| Stage | Private Drive ID and SHA256 | Evidence and disposition |
|---|---|---|
| SWF R2 | 1ZDycnal3703nIVMQyExjkKT7Lz7CHffP / b8606e9ad17795b58bd9e435fb8cda5608cc0849f32c86061338d611da2eda97 | 14 Cycles stills; preserved WP03 sword mesh/UV. Pastel recolor; no visual lock. |
| SWF R3 | 10OL_cOF0Z1S9XBLS2XXfu2Tl-E5FWdIf / 466d4e078a96a28947d6168ecc07a0f78b6376d2c520ac17d84a4ad38eb72faa | CPU surface-emission playback, not Blender or Godot; insufficient depth. |
| SWF R4 | 1OURBEHqN3Ni95vv19rIIIoibHZ3qrvNp / 0b4c4a9a96b4192e18468ecd475c179ff87297e61fc0120309a5eda064de4d0c | 36 Cycles still combinations, 18 presets, 14/14 preserved geometry/UV/transforms; motion CPU approximation at 15 samples/s encoded 60fps. Still pastel, not approved. |
| SWF R5 | 1dSGEQLYULcpZArjjdUEY5PS0PHxo8VgC / 2e96d14368cef0169da5490f41e7143413e696ad6386e9507b9da1eaa5e1e3a3 | Three rebuilt swords and 12 prototype effect collections; 61 source poses on timeline, video from 12 Cycles samples, six CF01 copies. Preserved grip samples, not comprehensive collision proof. Owner rejects rebuild-first; do not repeat. |
| SWF R6 | 1pWQmdteDUgqk2gSEe63SZdmq8dNEWojm / 2048d829149ffb1af3bec0402b1a816beea6cf5c54ded28ed442d54fdbe7f559 | R9 29 sword entries rendered, 22 embedded-texture/7 missing bindings; remastered six existing meshes. 02918/02919/02920 strongest shortlist in this audition, not across every available library. 02919/02920 match WP03 sword 01/02 geometry/UV and inherit corresponding attachment profile; other four not fitted. Three native pose stills encoded 60fps, not continuous motion. JX sprite VFX rectangular borders, blurry textures and weak glow; owner rejects art. |
| Bach Long Sword Pilot01 | 1QHgT7d-ODMiEQyrtf1KGctkzHSHjsLyl / 89a5b3d4acc6f55e692edf36d7c3fc89aa367482f607a774cada3fdd7082ddee | 02920, actual Bach Long R2 afterglow texture; 8-sample Cycles check after 48-sample render exceeded execution limit. Owner rejects flat blue plastic, blurry ornaments, glowing cords. Do not promote. |
| Living Blade Pilot02 | 14lrqlooSywgNOzqGE6zsOT70avssaaQN / 48c4ff8597d86f05f49ce3e497265b3718513a4a6a8308a046a74867b6616f47 | JX2 comparison and existing K1 source from Bach Long package. K1 Cycles 24 samples at 1280x720, better source silhouette and hilt detail; axial white/cyan energy shader, no outer luminous cords. ~315k triangles; not optimized or grip/animation-certified; no motion render. Beauty still open; no owner approval. |

## Findings and next decision
- Stop doing broad low-quality recolor/upscale runs and rebuilding attractive source geometry from scratch. Source-first premium geometry/texture selection, then selective artistic changes; preserve grip/pivot/socket, native animation contract. JX2 128px textures and thin geometry impose real constraints. Upscale alone does not restore artistic detail. K1 shows a potentially better art base, not proof of compatibility or runtime performance.
- Owner wants the weapon itself to appear like the white spirit dragon: luminous white core, saturated cyan body, clear blue rim, soft animated internal density/energy, depth and controlled bloom. Preserve recognizable blade/hilt; avoid pastel plastic, neon cords, flat sprites with visible borders, or arbitrary extra effects. Layered effect design should support the weapon rather than hide it.
- Future options (not executed): A) finish K1 living spirit material, benchmark an attractive turntable and genuine shader animation; only then optimize geometry and establish attachment using existing profiles; B) search existing premium JX3/F19/WPF sources for a lower-cost high-quality sword; compare actual source renders; C) hold weapon beautification and retain WP03/native compatible baseline pending a project-wide decision. Reuse real Hàng Long/Bạch Long/F19/WPF/MU assets only after inspecting actual bytes and suitability; R6 only directly reused JX. No need to repeat rejected methods or create many more candidates.
- Cross-chat: send attachment family, source ID, grip/pivot/socket and animation-contract status to Chat01/02/00; do not change their meshes, bones, clothing slots or live animation. Keep weapon effects separate from outfit material, hair and attack VFX. Use latest approved character/costume master when available or CF03/CF02/Practical baseline; distinguish test with historical CF01 from latest character validation.
- Acceptance remains open: owner-visible matched render (with/without VFX), real 1280x720 motion READY/RUN/ATTACK, six actors in shared scene, attachment readback, actual Godot Web performance, editable source and optimized runtime, source provenance and rights. Blender still, pose-hold video, CPU playback or high triangle count alone are not acceptance. No current WEAPON_MASTER promotion, no automatic deletions, no public deployment.
