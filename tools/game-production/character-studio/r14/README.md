# JX3-04 R14 | Kiếm Tu

24 December 2026. Offline owner review. Inherits [R13](../r13/README.md) at 18c338ad64cd369a88aac9473bdf6d2f2019f5f0. Owner prioritizes large, readable motion over individual finger work and requested riding, sword flight and seated meditation. The rider study reuses an existing stag. No change to the creature master, parked mount roster, protected R4, Q06 permissions, VFX HOLD, gameplay, Save or main. No native integration or visual approval.

## Private recovery

- Kiem-Tu-R14.mp4 | Library libfile_b54b110c6ba88191a40a66d9bc9c1765 | SHA256 92b520f4c518b8a20e1450d276c071baeeadc517ada5b02bbd40549be69a86cd
- JX3-R14-Source.zip | Library libfile_bd5b261377f481919ccb629ce54436e2 | SHA256 189512b8d758ee58f35854bfb1aa62fd8c002ac678a9702ea8d9bd86e9c5f51d

Keep JX3-R14.blend beside R14.mdd. Material Preview shows the dressed mesh. Enable overlays to edit R14.Rig. Blender contains the 18-bone hero FK action and synchronized pre-armature corrections, plus a separate quadruped rig with the run strip. Retiming requires rebuilding surface samples. Scene markers and video order differ.

| Review start | Blender frames | Action |
|---|---|---|
| 0 s | 853–972 | Ngự kiếm. Broadened duplicate of the held sword, banked with the stance, bent knees, balancing arms and trailing garment panels. |
| 4 s | 973–1092 | Cưỡi linh lộc. Seat follows a filtered dorsal patch. Native stag run loops ten times. |
| 8 s | 733–852 | Tọa thiền. Folded legs, gathered hem, breathing and hands moving toward the chest. |
| 12 s | 1093–1197 | Phi kiếm. Shoulder-led command, blade launch and return along an authored curve. |
| 15.5 s | 1–732 | Twelve legacy ranges. Retimed five attack and skill segments with anticipation, forward travel and altered jump and spin arcs. Other ranges reuse R13 controls. |

## Scope of evidence

- Silent H.264 review, 1280×720 at 30 fps, 39.9 seconds. Paired 60 Hz source samples are taken every other frame. Procedural mountain backdrop for offline review only. Verified 1,197 timestamps and full decode. Codex performed the technical and visual passes sequentially.
- Blender 4.3.2 reload matched the 12,697 hero vertices across 1,197 frames within 0.0081 mm. The restored stag matched all 120 rendered run samples within 0.0001 m and was hidden outside its range. These are replay checks. Neither seat contact, foot loading nor cloth collisions are certified by them.
- One marked timeline. No independent engine clips or transitions for mounting and dismounting. The stag has no saddle or reins. During the ride and meditation the hand blade is collapsed inside the torso in the editable cache and omitted in the render. The ridden and remotely controlled swords use surface animation. Keep the motion and approved source reviews separate. Inspect high knee and robe overlap, foot contact during attacks, hand placement on the stag, sword clearance and the return path. G1–G4 and owner review stay open.

## Reproduce privately

Use fresh adjacent private r12, r13 and r14 folders. Follow the [R12 input recovery](../r12/README.md) including the R8 blend, body landmarks, component masks and captured arrays. Copy the existing [Drive stag](https://drive.google.com/file/d/1yLnJWx8vb08xY4adzDeHt0Rb8U3zGc0n/view) as deer.glb. The replay script verifies the SHA256 before import. Use Blender 4.3.2, Python with NumPy and SciPy, GNU C++ with OpenMP and FFmpeg with drawtext, Lora and Inter. Run bash replay.sh from the isolated r14 folder. Renders stay private. Remove only this derivative to roll back.
