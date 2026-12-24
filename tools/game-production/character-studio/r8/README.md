# JX3 R8 | Anatomy review pending, 24 December 2026

Concurrent original-source audit eafe0921 is a distinct R8 workstream. Recover the exact FBX or matching native export first. These diagnostics do not supply a native bind, skin or physical bones and do not override that gate.

PR72 initial pin e4ee6a31. The concurrent [R7.2 rejection](../../../../docs/operations/luna/checkpoint/art.md#jx3-r72-rejection--anatomical-rig-and-garment-segmentation-gate-2026-12-24) in 44ae1ff0 remains authoritative. Two separate Blender files. No source motion transferred to the new anatomical fit, no wider animation batch and no native approval. Preserve static R4, Save, gameplay, VFX HOLD and Q06. Rendered locally with Blender 4.3.2 CPU, FFmpeg. No independent visual signoff.

## Review R8-Fit first

Use the joint board and bend video. The red markers show primary R7 controllers displaced by over 10 mm relative to the proposed pivots. R7 also used auxiliary leg deformers. These distances are differences between two rig definitions, not measured anatomy errors. The most sensitive changes are the left elbow 53.2 mm, wrist 26.6 mm, knee 118.8 mm and ankle 130.9 mm. See [rest audit](rest_audit.json). Yellow torso, shoulder and hip points are provisional. Green limb pivots follow visible surface sections. Profile and front/back views must agree. The board does not show every finger.

R4 body skin mask sampled at UV centroids with a 0.1 threshold gave 1,213 faces and 881 vertices, a different threshold from the earlier R7.2 diagnostic. Only triangles with all vertices selected are displayed. Missing upper-arm and torso coverage does not prove missing anatomy. Do not synthesize hidden geometry. regions.json separates the measured sets and records unresolved vertices. Two left hand/forearm regions (114 + 91 vertices) had primary pelvis/spine/chest influence while adjacent jewelry followed the limb. The fit rebinds these to the arm chain and aligns the actual leg chains rather than relying on the offset left boot helper. No production-ready left finger fit.

Frames 2–9 isolate left and right elbow, knee, wrist and ankle respectively, after rest at 1. Measured opposite limb peak displacement was zero for these eight tests. This cannot certify local volume or all garment attachments. Clothed and isolated views intentionally show the limitation of a static skirt during these tests. Keep REWORK pending owner review. Address unresolved shoulder, hip depth and seams before further motion transfer.

## R8 diagnostic on the existing R7 strike

The three-column comparison uses the existing 80 poses, never R8-Fit. The R7 input BLEND matched the exact [R7 archive](../r7/README.md). Added 14 right digit bones, two arm helpers and secondary controls for the hair loop, hairpin and earrings. Grip calibration uses the authored tapered handle cross sections and a held-pose corrective. Moved the pendant card about the guard and stowed the existing back prop diagonally. Cloth uses separate panel offsets in posed space, temporal smoothing and per-frame inverse deformation on this strike only. These are baked corrections, not reusable cloth physics. The left arm correction in the independent static fit has deliberately not been retargeted into this video.

After reopening the compressed scene, measured all 80 integer frames at 60 Hz. Intersecting frame counts from Blender BVH triangle tests follow. Each row counts frames, not triangle pairs.

| Selection | R7 | R8 diagnostic |
|---|---:|---:|
| Right arm/hand component vs held sword | 80 | 0 |
| 565 selected cloth triangles vs 624 leg/boot triangles | 80 | 0 |
| Back prop vs DrawCall_0979 | 80 | 0 |
| Back prop vs held sword | 2 | 0 |

At one metre per Blender unit, R8 distal sample locations project from −33.1 to +34.0 mm on the shaft whose end rings lie near −69 and +64 mm. Per-digit minimum distance from sampled pad triangles to the weapon was 0.798–0.996 mm across the clip. R7 had intersections even with a zero socket residual. This test does not establish grip pressure, continuous swept collision, self-contact, cloth against every body surface or aesthetic approval. Angular secondary motion is a damped approximation. Five R4 rest mesh coordinate/UV and packed material signature checks matched. Source 4.5 warns when opened in 4.3. Raw inputs and video stay private.

## Reproduction and rollback

Use a fresh private folder with the scripts, unpacked R4 and R6 in r4 and r6, and JX3-R7.blend from the previous receipt. Keep R7 and R7.2 rejected. For review, use the delivered source and audit scripts. The diagnostic deformation scripts document the executed experiment, not authorization to run further retargets. Run each Blender script using blender -b -Y INPUT.blend --python-exit-code 1 -P SCRIPT.py. Order for the archived experiment was bake8.py on R7, attach.py on R8.blend, audit_final.py on R7 and JX3-R8.blend separately, verify8.py for R4. Static experiment uses rest.py on JX3-R8.blend and rigviz.py on R8-Fit.blend. Back up any local results first. Discard derivatives to roll back. Do not overwrite masters.

For shots.py use the following arguments after -- on JX3-R8.blend in Bash.

    angles 7 base $(seq 1 80)
    angles 6 front,back,left,right $(seq 1 2 79)
    close 14 palm,palm2,fist 25 45 52
    close 8 head,leg $(seq 1 4 77)

motion.sh uses old and new PNGs from R7 review plus the new angles/base sequence. package.sh assembles four views at 30 samples/s and close views with three stills and 15 samples/s replay. board.sh packages the rest board and isolated tests. Replay frames repeat for slow motion. No inferred frames.

## Private recovery

| File | Library ID | SHA256 |
|---|---|---|
| JX3-R6-R7-R8.mp4 | libfile_d87b2d8cd1cc8191bd5444671467485a | 32baa6e5fd0bbeab487dbd58561a65dca6a50225fbd473e34ac9545c8e2cb65c |
| JX3-R8-4Goc.mp4 | libfile_baf5cf56b7c08191846c40c0538438cd | 6356cb7723435fcb343215990cdfb80461b75e354b22efd97e7d910c9a5ffd61 |
| JX3-R8-CanCanh.mp4 | libfile_05166509df8c8191bf76d9221c1044d7 | fe6e0319a515932d021f3aeb9ed8ae1fc89b7c1415b21c0297a1ede8993a0f99 |
| JX3-R8-GapKhop.mp4 | libfile_c42492fe158481919123dfc5247c4fab | 761a481854e1831f7a431f6bfddf25ba53f3cfe9a66e531aa1216a9f75e68a0e |
| JX3-R8-Source.zip | libfile_a36b20eb462c81918368821ed58816d6 | 2994e27791fa58467034a3900aa21f485ee2792be04a5ac60198f8f5d8bee131 |
| JX3-R8-Xuong.png | libfile_49535d4c8a308191b61e1f66bf0a43f2 | 4e28f55763a21b1e6c3252e55b154710d1ed7fa58aabee892d8fc38b5ec06e88 |
