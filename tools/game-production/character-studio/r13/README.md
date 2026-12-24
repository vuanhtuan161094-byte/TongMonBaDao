# JX3-04 R13 | Shoulder, grip and foot support

24 December 2026. Owner requested one offline comparison after [R12](../r12/README.md) at 9b2262e9 and the a789667f handoff. R13 remains open for owner review. Preserve the static R4 master, R7 rejection, R11B study and all protected sources. Keep Q06, Visual Sync, gameplay, Save v5, VFX HOLD and main unchanged. No native approval, game integration, batch production or CI.

## Private handoff

- JX3-R12-R13.mp4 | Library libfile_6cbf86c44b488191a884da670d1224d2 | SHA256 7c84f2914d9026943e328c3d94e6d90ed747d70b661a0aa4884652bd83cc61ca
- JX3-R13-Source.zip | Library libfile_0a0b4b77c6a48191809a8bdd89baccd8 | SHA256 5f316b13380cfa031e8e3e4b85df06a533f3b591633808ff52e07dd6d9ccfaed
- Extract both Blender and MDD files together. The scene resolves //R13.mdd. Blender 4.3.2, 60 fps, frames 1–1464, one action with twelve markers. Turn on overlays to edit R13.Rig in Pose Mode. Mesh Cache supplies pre-armature surface correctives. Keep its frame mapping synchronized. The timeline alone cannot recreate garment motion after retiming. Regenerate the cache for changes to gait, timing and joint fitting.
- The 1440×810 silent H.264 reel has 2,068 frames. R12 left and R13 right use the same pose indices, camera, stage and lighting. The first 24.4 s show all twelve ranges at speed. Detail playback at 0.5× starts at 24.4 s (grip), 27.6 s (shoulder), 29.3 s (running across the wrap) and 32.37 s (landing). The left view is a fresh rasterization of saved R12 geometry. Both use the R12 software rasterizer. The clip is offline evidence only.

## Changes and checks

Codex performed the technical and visual passes sequentially. Used the live PR72 character_motion registry, Studio, CA01–12 guidance and scoped records through the connector. Local Skill Router HEAD lookup failed on the scratch copy without Git metadata. No integrated Visual Sync pass claimed. Source hashes for R12 actor, motion, panels, renderer and rasterizer matched Git. Used existing R8 geometry, R11B asymmetric marks and the four private TC takes from R12. No new source survey or changes to other assets.

- Derived 18-bone FK rig on the dressed copy. Added medial clavicle anchors, elevation and protraction with arm swing, a shoulder cap transition, shaped sleeve bridges, distributed wrist twist, grouped finger flexion in the hilt frame and clearance for the pendant. Changed arm settling and sleeve attachment in the fall. Anatomical shoulder centers are inherited estimates. Independent phalanges, hidden anatomy and native bind remain unverified.
- Solve both ankles before limiting hip height. Preserve thigh and shin lengths in the analytical two-link solve, adjust asymmetric foot yaw and separate stance from swing. Correct the right anklet. The landing uses additional surface corrections. The knee model does not represent a medical or source-native skeleton.
- R12 noncyclic history at the seam was replaced with wrapped samples, periodic phase and overlap on the idle donor. Apply periodic smoothing to selected floating hem vertices. One walk cycle takes 72 frames and one run takes 44. The two walks and three runs repeat exactly within the stored arrays. Cloth follows leg envelopes. No cloth simulation or guarantee of collision-free seams.
- Blender reload checked 12,697 vertices on every one of 1,464 frames. Peak deviation from the rendered arrays 0.00747 mm. Up to four influences, largest weight sum error 3.73e-8. Fourteen isolated 15° bend tests moved the target groups. No measured opposite fully weighted hand motion. Reset restored the initial pose. The right-hand bend moved the sword. Three sword references and 139 grip samples stayed within 0.00018 mm variation in the offline arrays. This measures relative rigidity only.
- [Measurements](qa.json) use zero-based clip IDs. Stance samples are defined by support.py, with assumed floor speeds 0.9 and 2.4 m/s. On those windows the monitored sole minimum is 3 mm and the compensated horizontal centroid displacement is below 0.001 mm. These values verify the imposed constraints. They are not gameplay slide measurements. Do not apply the R13 velocities to judge R12 travel.

| Last to first sample distance, mm | R12 | R13 |
|---|---:|---:|
| Idle maximum | 32.63 | 2.10 |
| Ready maximum | 31.15 | 3.46 |
| Walk maximum | 43.39 | 47.81 |
| Run maximum | 83.87 | 65.40 |
| Run drape vertex 1125 | 83.87 | 19.83 |

Walk endpoint distance increased at the swinging toe trim. Adjacent R13 steps there were 49.30 and 44.68 mm. The new run maximum is on the moving weapon. Neither endpoint metric alone establishes visual quality. Reviewed sampled front, back and side views, the comparison shots and close details. Inspect the angular hem on high knees, hand closure, shoulder contour and fall weight with the owner. No independent signoff. Keep visual approval, G1–G4, garment collision and any export into separate engine clips open.

## Replay

Use private sibling copies r12 and r13 outside Git. Restore the exact R12 inputs and run its replay only if its arrays, takes or raster.so are missing. From r13 run bash replay.sh with the R12 dependencies and Blender 4.3.2. The source archive permits direct editing without replay. Git stores code and numerical checks only. Discard this isolated candidate to revert. Preserve the private originals.
