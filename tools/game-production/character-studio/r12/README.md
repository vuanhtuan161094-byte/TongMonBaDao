# JX3-04 R12 | Dressed sword motion review

24 December 2026. Owner requested a single complete video covering all 12 moves with costume, hair, ornaments and sword. This expands the previous body-only review to a private dressed render. Owner review is **open**. Keep R4 static, R7.2 rejected, G1 open, VFX HOLD, gameplay, One Game, Save v5 and all existing locks unchanged. No Godot integration, merge, release or visual signoff. No third-party binary in Git.

## Private video

JX3-R12.mp4 in owner Library, ID libfile_7b130d0c737881918d9c16256f9aaade. SHA256 f0e292b3402655bd6654c30f3627aab97c020c42b8a39847aa102551b7534239. Silent H.264 1280×720 at 60 fps. 108 frames of opening detail then 1,464 full-character frames. Verified decode, 1,572 presentation timestamps, 26.2 seconds. Frame numbers below are zero-based and inclusive.

| Frames | Shot | Motion |
|---|---|---|
| 0–107 | Kiếm Tu | Close orbit on ready pose |
| 108–263 | 01 Tĩnh tâm | Lowered blade and relaxed hand |
| 264–443 | 02 Thủ kiếm | TC ready |
| 444–587 | 03 Đi bộ | Two in-place walk cycles |
| 588–719 | 04 Chạy | Three in-place run cycles |
| 720–795 | 05 Chém chéo | Combo phase I |
| 796–875 | 06 Hoành kiếm | Combo phase II |
| 876–959 | 07 Phản kiếm | Combo phase III |
| 960–1103 | 08 Hồi phong | Re-timed combo, leap and turn |
| 1104–1247 | 09 Trảm địa | Later combo section with low cut and recovery |
| 1248–1337 | 10 Né ngang | Lateral displacement and foot offsets |
| 1338–1419 | 11 Trúng đòn | Recoil and recovery |
| 1420–1571 | 12 Gục ngã | Staged fall with grip and landing correction |

## Transfer and limitations

Blender extracts the six source meshes, UVs, textures, a hand pose and a local sword transform from a copy of the R8 archive. The R4 master is unchanged. Use R11B landmarks and the TC skeleton for segment directions, the TC weapon tip for orientation and the R8 grasp for the fingers. Rebuild the posed copy for each sample. Add two short sleeve bridges, a pleated lining, thigh clearance, leg-driven panels, hair and ornament lag. Suppress crossing seam faces and concealed proximal leg faces on the copy only. Render actual posed triangles with depth buffering and 2× linear supersampling. Codex performed implementation and review without independent signoff.

Four TC FBX inputs drive twelve performances. Strikes share a combo, skills reuse sections and reactions are procedural. There is no recovered native JX3 bind or cloth simulation. This is an offline vertex performance, with no independent finger controls, action library export or engine validation. Check shoulder shape, high steps, foot slide, skirt and back attachment overlap and landing weight before reuse. No claim of contact-free clothing, native anatomy, seamless looping or third-party redistribution clearance.

An earlier landing deformed the grip. The final landing moves the blade and hand together with a separate fabric mask. Across all full-body frames the maximum change in distances from 139 hand vertices to three blade vertices was below 0.0002 mm. This measures rigidity only. Projected vertex margins were at least 47 px. Checked the opening, stationary grip from six angles, representative frames of all 12 shots and fall progression. Independent owner approval and runtime work remain pending.

## Reproduce privately

Use a clean private copy of this directory outside the checkout. Use Blender 4.3.2, Python with NumPy and SciPy, GNU C++ with OpenMP, unzip, FFmpeg 7.1.6 with drawtext and libx264, ffprobe, Inter Bold and Lora Regular. Set FONT_DIR for a different font root using the subpaths in finish.py. Rendered bytes can vary across toolchains.

- From [R8](../r8/README.md) extract JX3-R8.blend and regions.json to the parent directory.
- From the [R6 archive identified in R7](../r7/README.md) place components.json in ../r6/.
- From [R11B](../r11b/README.md) place marks.json in ../r11/.
- Restore [MCO_TC_Sword_Free_Pack_01.zip](https://drive.google.com/file/d/1aQjzS0gxgMbP0PNl7EhlOVaBrwmhQ_OX/view) from the owner's Drive as tc.zip in this directory. The Wuxia archive was inspected separately and is unused.
- Run bash replay.sh from this directory. Input hashes are checked before extraction. If memory is limited, reduce parallelism in runfilm.sh. Each shot produces a private mesh cache, a CSV and a take. Use python3 film.py with shot index 0–11 to rerender one, then rerun intro.py, finish.py and verify.py. Keep derivatives private. Roll back by dropping the isolated directory and its three index entries, leaving earlier work intact.
