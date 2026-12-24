# R9.2 | Shoulder, joint and garment evidence, 24 December 2026

Offline follow-up to R9.1, independent of the R10 donor survey. **Shoulders fail. Native rig, weights, motion and cloth remain unavailable.** Keep the R4 beauty master unchanged, R7.2 rejected and R8 diagnostic only. No change to Q06, runtime, gameplay, Save, VFX HOLD or approvals.

## Source and identity

Checked the [original listing](https://www.cgmszj.com/model/108102.html), Library inventory and prior R8 package, and browsed the private Drive tree directly. Filename search missed the two originals. Direct reads of the [FBX ZIP](https://drive.google.com/file/d/1wZ0rETpxz8kO5uhMgy8dj0xW9tttuir0/view) and [glTF ZIP](https://drive.google.com/file/d/1GMgB1DVpzCdubR4okgKAhN4_UOalVCrx/view) reproduced both R9.1 hashes and passed ZIP CRC. The other JX3D SECT R12 and PVE R02 archives contained environment BLEND/JSON pairs. No matching native actor found in inspected material.

The extracted FBX SHA256 is 856d9e46167aaaba11128bc559587154a4e4e4bb8a05f485c45dc1188b18c878. Binary FBX 7400 has 324 Mesh models, zero Deformer, Pose or NodeAttribute records and 144 curves with exactly one key each at zero. Blender imported 324 mesh objects. glTF has 324 meshes, no skins or joint/weight attributes and 27 sampler time ranges confined to zero. The turntable uses five selected FBX meshes with neutral diagnostic materials and an orbiting camera. No skeletal animation.

After 0.01 scaling and translation, the maximum two-way nearest-vertex distance for DrawCall_0979 (body and clothing) vs R8-Fit is 0.000355 mm rounded up. FBX has 3,861 vertex records vs 3,859 on the fit. Do not copy weights by index. DrawCall_0993 differs by up to 14.582 mm and has different counts, so this check does not establish complete actor identity.

## Reproduced problems

- Rest and flexion are from **R8-Fit**. Both clavicles start at (−58, −65, 1248) mm. Upper-arm pivots sit at (−180, −41, 1242) R and (79, −55, 1241) L. No selected arm edges intersect either pivot plane. The highest labelled arm vertices sit 82.8 and 73.5 mm below the pivots. These gaps describe label coverage only. Moving a pivot by those values is unjustified.
- With the clavicles fixed, isolated 45° abduction moved all 233 right and 205 left arm vertices over 1 mm. All 148 right and 120 left outer shoulder samples stayed within 0.1 mm. The cap sample uses the outer band beyond 105 mm from x = −55 mm and z in [1200,1350) mm and includes costume geometry. Open ends and stretched surfaces appear. At 12° around each independent axis the clavicles move just 28 and 24 cap samples. Revisit joint placement and sleeve/arm coverage together.
- The 50-row table covers every R8-Fit bone including controls and sockets. Each independent 12° test resets the pose, evaluates X/Y/Z rotations separately, and counts vertices moving over 0.1 mm on any axis, including descendants. Opposite labelled limbs stayed isolated. Motion does not validate anatomy. There are 14 right finger bones and no left finger chain. The hand-held sword is absent from this fit, so this does not certify grip.
- Horizontal cuts through labelled edges at each pivot give XY distances to section box centers in mm. R/L elbow 4.36/20.96, wrist 1.91/7.57, knee 4.26/6.75, ankle 11.14/18.83. Check left elbow and ankle first. Boot geometry biases ankle cuts. No hip sections. A horizontal slice through the whole foot cannot locate a toe hinge. The public-facing CSV uses exact edge intersections, distinct from the exploratory ±20 mm band fields of the raw CSV.
- **JX3-R8 strike** is separate. Four panel/edge controls and 80 keyed Hem corrections in the [R8 bake](../r8/bake8.py) move the garment around posed legs. No cloth simulation modifier on this actor. Muting only Hem keys and evaluating all 80 frames yielded per-frame peak displacement of 244.758–364.032 mm. Frame 80 has 251 vertices moving over 1 mm. This measures the correction, not penetration depth. Video samples odd frames 1–79 with identical camera and timing. Never reuse the correction cache on another action.

## Reproduce privately

Use Blender 4.3.2 CPU, Python 3 with NumPy/SciPy, unzip, FFmpeg with drawtext and DejaVu Sans. Copy this directory to fresh private scratch outside the repository. Place orig9.zip, gl9.zip and the three pinned files R8-Fit.blend, JX3-R8.blend and regions.json from [R8 evidence](../r8/README.md) beside the directory. Run `bash run.sh` inside the copy. Do not commit the scratch data or source binaries. Individual analyses, renders, assertions, shell syntax and video decode checked locally. The wrapper is for replay. CPU sampling and codecs may vary. Verification reproduces the defect and cannot grant approval.

The [official change log](https://jx3.xoyo.com/show-4999-1-1.html) documents FBX physical bone export. A matching actor with skeleton, bind, skin weights, physical bones, garment settings if available, and timed motion is still needed to verify native behavior. Check mesh and costume identity before any transfer. Preserve R10 scope.

## Private Library evidence

| File | Library ID | SHA256 |
|---|---|---|
| JX3-R9-4Goc.png | libfile_200658359e8881918913fe19994bb300 | 0ab0fdac6b4cc419c4c4381c6a05be8fdc8b5ab27cbd46587a39e5417a986516 |
| JX3-R9-Vai.png | libfile_93a24c2370508191982bb8d909674136 | 9ee9fea7b16145c1d346b58520c34bda310f3f44c70f12ec03101807488eb545 |
| JX3-R9-50Xuong.csv | libfile_ad50052d5cc48191bbcb1a1dcaf1b116 | 60a84d74795c7c089fd06ff73e8cf57cb708e928567f2dec2bf5905bedc9f250 |
| JX3-R9-FBX.mp4 | libfile_529394dbfe9481919a14ee25a0123a89 | 416afad9c44ea3957fc90895ee2c7d355fcfb9b0095a45411dc08c0419c3639e |
| JX3-R9-TaAo.mp4 | libfile_1747bd2762248191937e5e472a3fa583 | fd9b0605ee60bdf03b4a76cee2442c5be78cf0a3f57e936431aefaf82204a22d |
| JX3-R9-Vai.mp4 | libfile_80b3e58123088191b792ed1cdf43f471 | ac8243b9e2f7fdbf04d415997bdd2763e177f615a508c5de7690cc5a27c49da4 |
