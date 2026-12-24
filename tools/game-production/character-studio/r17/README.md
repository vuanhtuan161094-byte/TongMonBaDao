# R17 · directed motion review

R16 motion contract retained. Owner review open. R17 is a desktop PvE visual candidate, with no change to the production roster, combat events, Save v5, VFX holds, player zoom limits or approval status. Never merge this review automatically.

## Restore

Use the owner's private Library file R17-Motion-Pack.zip (libfile_0476b95fdaa48191b0f75f4f47348894). SHA256 676e05862cc2ce56b1f6ec4a1f3456d0f1f940f9914204d4978524d679f92f84. The public repo contains the adapter, camera runner, rebuild code, validation and page hashes. Keep the 254 MiB derivative pack and original models outside the public repo. Prior permission to publish R16 sheets was scoped to R16.

Extract the pack outside the checkout. From that directory run bash replay.sh /absolute/path/to/checkout on a machine with a display, Godot, ffmpeg and sha256sum. For one existing desktop actor set TMB_R17_PACK to the absolute extracted pack folder containing 00_0.bin and TMB_R17_ACTOR to the exact battle ID. Leave these unset for the ordinary game. Missing pages fall through to R16 and existing art. The review scene creates its own controlled MapBattleV2 snapshot. It uses existing open-field terrain, camera, depth sorting, bars and the live actor drawing path. Only the recorder sets the camera above normal gameplay limits. The default R01 terrain fallback was active, with four atlas pages and 43 regions.

Use Python and Pillow to run verify.py /absolute/path/to/godot/src/presentation/p3/r16_motion.gd beside pack/. For regeneration copy the scripts into a clean private r17 folder beside the completed R14–R16 workspaces and run bash build_all.sh with the same argument. R16 must already contain the intermediate meshes, source arrays, alpha renderer and linked rest pose. Use a new folder for a new body.

## Reuse contract

- 16 R16 action IDs, 30 Hz. Each of eight independent orthographic projections uses 16° elevation. Index order is S, SE, E, NE, N, NW, W, SW in projected screen space. Use the actual screen heading before direction lookup. Never flip hand and weapon across the body.
- Source sampling increased from 74 to 176 px per model unit with 2× supersampling. The former 0.52 draw multiplier gave 38.48 display pixels per unit. The new 67 px per unit gives approximately 104–111 px of standing silhouette at 100% before crowd reduction. At 240% each source pixel spans 0.914 display pixels.
- Use hip lead and shoulder recovery for cuts. Preserve planted feet, independent blade and board, seal hand, seated breathing, saddle reference and the delayed hem, hair and shoulder panels. The additional fabric motion is procedural, without a physical collision solver. Maintain the original combat clock. Retarget joint lengths and accessory weights before changing body type.
- Each little-endian page begins with uint16 density and count, then signed int16 X/Y offsets relative to the ground anchor, uint32 payload length and a cropped transparent WebP per frame. No padding-sized textures, mirrored directions or giant monolithic sheets. Keep up to twelve open page indexes and three recent decoded frames per page. File reads and decoding are synchronous. Verify Web memory, latency and crowded battles separately before enabling at scale.
- Structural check passed on all 11,720 frames. Every cell decodes with transparent border and has a sha256-verified parent page. The camera runner independently checks the action, direction and frame drawn for each reviewed actor.

## Limits

The focused captures are visual playback. Riding, sword flight and meditation are explicit presentation cues in the recording, with no new gameplay abilities. Grid actors demonstrate actions in place. The solo camera follows scripted movement. Eight camera projections share a pose timeline. No new AI combat, eight distinct choreography sets, Web performance claim or system-wide activation.

## Receipt

Adapter and capture source c133065d. Native desktop Godot 4.8 stable, OpenGL Compatibility llvmpipe, controlled playback on the focused R16 PvE export with the R17 world adapter. Both native recordings completed at 30 Hz fixed time and passed full decode. This does not measure real-time FPS.

- R17-Kiem-Tu.mp4 · 1280×720 · 1465 frames · libfile_f7bd6f484b488191bb187a8e8557e3f9 · SHA256 2d88f087351b3133765dcf04ce8a1e859eb0d8a678d46f3a2113d2682d7f3392
- R17-8-Huong.mp4 · 1920×1080 · 1465 frames × 8 actors · libfile_ce517d33f2048191a274a967e65bc2ea · SHA256 2f7f265e4a8a340588e056a8be176e4c6cf707af97133bed6b3c64bf1fdf0450

[PR72 smoke 51541334007](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/51541334007) stopped before Godot at check_lean_workflow_triggers.py with the same nine unrelated missing manual-trigger findings as R16. No validation rule or unrelated workflow was changed.
