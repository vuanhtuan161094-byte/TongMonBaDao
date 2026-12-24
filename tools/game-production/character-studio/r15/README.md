# JX3-04 R15 · owner review open · 24/12/2026

Parent [R14](../r14/README.md) at db570695. The private review plays sixteen ranges on one actor. Keep the first twelve source ranges unchanged. Order of playback and lengths at 30 fps

- Stag 232 frames. The padded saddle and rider follow the same sampled back patch. The rider vaults from the side for 56 frames, rides for 120 and dismounts for 56. The deer blends from rest to the reused run and back.
- Sword flight 204 frames. Takeoff and landing use 42 frames each around 120 flight frames.
- Meditation 192 frames. Lower and rise for 36 frames each around 120 seated frames.
- Remote blade 105 frames. Both this action and flight use a second mesh. HeldSword stays on the right hand. BladeTip follows vertex 110 for future effects.
- Idle, guard, walk, run, three cuts, spin, downward strike, dodge, hit and fall retain 732 frames.

## Private recovery

Library JX3-R15-Godot.zip · libfile_965806ec98b48191aa50f50ca82d4da8
SHA256 c2645417cb434aaa9edf56fb7143a66257cc81e8a41e8528b2e80dce25720dc7

Extract in a private directory outside the game. Run Godot 4.8 with --path pointing to the extracted folder. Use --headless --fixed-fps 30 --quit-after 1466 -- --record for the vertex and camera export. For a full rebuild use bash replay.sh in a private R15 copy beside the completed R14 workspace with its ancestor inputs, raster library, fonts and baked out directory. Keep proprietary inputs and generated files outside git.

## Evidence and limits

Godot 4.8 headless ran all ranges. The scene updates ArrayMesh surfaces and exports posed geometry and orthographic camera values. The CPU renderer uses those values with R14 materials and backdrop at 2x sampling. Native viewport capture was unavailable. In the project the background is flat. No live PvE, web performance, cloth collision or production rig acceptance. The transitions use baked deformations and reversed exits. This cache is too heavy for crowd deployment. Check leg clearance at the saddle and cloth folds on sitting during visual review. The maximum nearest vertex distance between sword and right arm region was 0.00261 scene units rounded across 1465 poses. This is a proximity check only.

Preserve all LOCKs, gameplay, Save v5, masters and VFX HOLD. No mount roster activation or merge. No gameplay changes.

Library Kiem-Tu-R15.mp4 · libfile_5358c36ccdf8819184a701f5d1b35080
SHA256 60563be27b49237650ab8fcd6430721c6d7813dafb50ce7c02261bc4b0fec128

H.264 1280×720, 30 fps, 48.833 s. Full decode and timestamp checks passed. A second run from the extracted private archive reproduced all 16 geometry and camera files byte for byte.
