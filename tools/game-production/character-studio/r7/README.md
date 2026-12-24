# JX3-R4-04 | R7 offline handoff, 2026-12-24 ICT

Status **REWORK / owner review pending**. The owner chose Total Character Animation Mastery. This extends only the existing Studio and offline first TC strike. Source inspection pin 8d9cc32ed6a3c3e66632e1bb7603070c9f15a1ad on PR72. GPT-6 via Codex performed the technical and visual passes in this session. No independent model, paid service, native rig, Godot activation, VFX, gameplay or Save change. R4 static approval is unchanged.

## Private inputs

Retrieve the R4 and R6 archives identified by the [art checkpoint](../../../../docs/operations/luna/checkpoint/art.md). Verify before extraction. The run verified both archive hashes and 26/26 and 25/25 manifest payload hashes respectively.

| Input | SHA256 |
|---|---|
| R4 | 4b29999b9ace36ecebd0b718c0fbcd07401650de85379bbece215a1de0bf9efd |
| R6 | cd0ed059c3d0bef02d23abe38afcdfe4603b1d83e4e408bb0975e9bbaa05c92e |

Use a fresh private directory with the scripts from this folder. Extract to r4/ and r6/. Run Blender 4.3.2 CPU, FFmpeg with drawtext and DejaVu Sans. The 4.5 input warns on opening with 4.3. Use the packed BLEND for appearance. The GLB is an interchange preview. It uses linear skinning and approximate shader conversion. The exporter warned about multi-image samplers and armature parenting. Import back into an empty Blender scene succeeded with 42 joints and both rig and weapon actions. No game import performed.

    blender -b -Y --python-exit-code 1 -P repair.py
    blender -b -Y --python-exit-code 1 -P verify.py
    blender -b -Y JX3-R7.blend --python-exit-code 1 -P export_preview.py
    mkdir old new
    blender -b -Y r6/JX3_R6_full_body_candidate.blend --python-exit-code 1 -P view.py -- old $(seq 1 80)
    blender -b -Y JX3-R7.blend --python-exit-code 1 -P view.py -- new $(seq 1 80)
    bash compare.sh

## What changed

- Same KBS_Sword_ATK_Combo_01_001_IP frames 1–40.5 at 30 fps from R6, first cut only. The original arm swing and blade rotations are retained. 80 target samples at 60 fps. Bound to this exact topology and clip. R7 rest signature from export_preview.py is 62e1c06ab90e9fa03644a524d9256e1f9aa8626c0092f0f903ef11810b957335.
- CP03–07. R6 treated leg geometry as cloth inside DrawCall_0979. Edge connectivity below 0.72 BU separated two 105-vertex leg regions and two 20-vertex outsole regions. Rebound 1,194 vertices including trim, hands and clothing. Added three left bind helpers, four panel controls, one grouped grasp and one hilt socket. 33 to 42 bones. Same rest coordinates, UVs, node values, links and packed texture digests across five R4 meshes checked after reload. No full topology rebuild.
- CP08–11. Baked analytic leg IK, selected plant anchors, asymmetric left bind, damped garment translation and yaw, grouped finger curl and hilt anchor. [Metrics](metrics.json) use maximum planar displacement of each 20-vertex sole centroid from its first sample in a selected window, 1 BU = 1 m. R1–9 means right foot frames 1–9. The other windows are right 43–80 and left 61–80. These target constraints intentionally suppress in-place source motion during support. Small residuals measure the lock, not fidelity to the source or root travel. The 679 selected cloth vertices were checked at z below −1 mm in all 80 frames. Ground clearance does not measure cloth against skin. The hilt residual checks origin against socket only.
- Reloaded and compared the evaluated garment mesh on 80 frames. Cycles CPU 8 samples, equal target camera and light, 432×432 each. Left column uses the source preview from the private R6 movie. The two target columns are new renders. MP4 1296×560, 60 fps, 480 decoded frames including 0.25× replay. No generated in-between poses. FFmpeg filtering for noise. Next review frames 38–55 at thigh opening, heel and grip from side and rear. Check actual panel/leg clearance and thumb contact before expanding to another cut. No per-digit rig, collision simulation, independent hair dynamics or full combo acceptance.

## Private Library recovery

| File | Library ID | SHA256 |
|---|---|---|
| JX3-R6-R7.mp4 | libfile_90cc21d067808191a641a4675e7e6633 | 41620bf29907ca80e3eac6b4ed65c040abed0073650ec33e66c028a2dc940b64 |
| JX3-R7.zip | libfile_cbbea0e2ab808191baa2adba7ff1cf01 | 41277a196aa8cf69799d41ae4db6886b09869f0ceb83d6f2de49dde1517465c8 |
| JX3-R7.glb | libfile_34e8533021ec8191abc2a94bb43082c9 | c8ff66cb53bc64b9cee01f3e3f476a0b89e61410bb1425d7f142a1e5955cceb5 |

Hashes are for delivered bytes. New renders may differ by Blender build and CPU. Keep private inputs and output files outside Git.
