# JX3 R11B | Body review before costume work

24 December 2026. Owner authorized two parallel lanes following R9.2 and R10. Offline body rig and skin candidate ready for visual review. Native source still open. Preserve R4 static approval, R7.2 rejection, all Q06 gates, Save, gameplay, VFX HOLD and main. No new runtime, cloth pass, combat retarget or CI. Codex performed sequential technical and visual reviews using Blender 4.3.2 and FFmpeg. No independent signoff.

This is R11B. Private filenames and Blender objects retain the original R11 study prefix. Separate from the Rigify/MPFB R11 diagnostics added at 2eb9a8cc. The new watertight shell is generated from profiles, not the donor armor or the 417-point proxy. Neither previous rejection is reversed. G1 remains REWORK.

## A | Native source

Direct Drive folder inspection of 01_CHARACTERS and the IFCF01 and LXH candidates, Library filename checks, SHA256 checks of both R9.2 archives and targeted original-listing searches did not establish a matching native actor. [R9.2](../r9_2/README.md) remains the binary evidence. The [official editor](https://jx3.xoyo.com/movieeditor/) requires an installed client. [Export notes](https://jx3.xoyo.com/show-4999-1-1.html) describe FBX skin export and physical bones. No client or matching native FBX with bind, weights and physical bones was available here. Do not treat third-party previews, LXH or Motus as JX3 native evidence.

## B | Candidate

- Private inputs from the [R8 archive](../r8/README.md) pinned in extract.py and landmarks.py. Original R4 and all R8 files remain immutable. The embedded Motus skeleton provides hierarchy and hand reference. An asymmetric T bind fits the R4-04 image-space review and body-space measurements. Frame 190 aligns reference segments. Elbows, wrists, knees and ankles use three horizontal sections each, at center and ±8 mm. Shoulders, hips and toe hinges are hypotheses. R arm pivot changed from (−180, −41, 1242) to (−186, −39, 1286) mm. L changed from (79, −55, 1241) to (75, −58, 1292) mm. Clavicles now have separate medial anchors. Alignment error below .001 mm measures agreement with chosen targets only.
- New continuous matte anatomical proxy from implicit profiles and digit geometry. 26,001 vertices and 51,998 triangles. 74 bones include 60 deformers, 10 finger tips, 3 attachment points and one root. Bilateral five-finger chains, eight roll bones and dual quaternion skin. Analytic regional weights, sparse neighbor smoothing and normalization. No frame-specific cloth keys. The four separate R4 arm and leg extracts use independent reduced chains, including unified hands. Their round-trip error at frame 190 is below .001 mm. Their edges are intentionally open. No transfer of individual finger weights to R4 or proof of weapon grip. R4 is shown as a static projection only. No garment, face or hair edit.
- All 60 deforming heads inside the T shell. No open or non-manifold edges detected. Zero unweighted points. Maximum weight sum error 4.48e−8 rounded up. 222 isolated +12° axis trials on 74 bones. No dead deformers or movement over .1 mm across the opposite lateral sample beyond 45 mm. Additional 45° isolated shoulder test from the aligned pose moved 196/197 R and 187/188 L proxy cap points by over 1 mm. These samples are different from the frozen R8 costume points. No claim of sleeve correction.
- Reloaded frame 1 matched the saved evaluation. 173 frames at 24 fps and separate frame 190 tested with Blender BVH on nonadjacent proxy triangles. No self-intersection pairs detected on these integer frames. No subframe, fabric, hand contact or complete R4 collision claim. Frame 119 is the worst strain case. One inner-thigh edge reaches 3.0684× rest length. The 99.9th percentile is 2.0694× at that frame. Inspect the hip crease before any production motion. Joint isolation has a fixed pelvis and is not a balanced performance. No visual approval inferred.
- Decoded the 173-frame two-angle movie and the 266-frame half-speed replay of source frames 1–133. Checked start, peak raises, elbow flexion, both knees and end. The four views are body-only. [Vietnamese review instructions](HUONG-DAN.md).

## Surface agreement at frame 190

Unsigned distance in mm from each R4 limb sample to the closest triangle on the R11B body, including hand or shoe. The table uses the entire proxy surface, so nearby opposite or torso surfaces can underestimate distance. Pose and sample masks differ from the other R11 tests. Do not rank by these numbers alone. This is independent of the exact fit to chosen bone targets.

| R4 region | Samples | Median mm | P95 mm | Maximum mm |
|---|---:|---:|---:|---:|
| Right arm | 233 | 10.325 | 26.661 | 32.516 |
| Left arm | 205 | 3.999 | 14.829 | 23.517 |
| Right leg | 125 | 10.404 | 25.487 | 32.723 |
| Left leg | 125 | 9.784 | 45.504 | 57.683 |

The right-hand portion below 884 mm has median 15.368 mm, compared to 3.554 mm above the split. The left leg above 115 mm has P95 49.834 mm. Inspect the left thigh line and hand orientation against reference before any collider or garment use. No hidden-body recovery claim. Reproduce the distance report with distance.py. The private archive predates this extra check.

## Private replay

Copy only this directory to fresh private scratch. Put JX3-R8.blend, R8-Fit.blend and regions.json in its parent. Use Blender 4.3.2 CPU, Python with NumPy, SciPy, VTK 9.3.1, FFmpeg with drawtext and DejaVu Sans, zip and unzip. Run `bash replay.sh`. Individual build and render stages, verification, movie decode, ZIP integrity and shell syntax were checked. The combined wrapper is for replay. Rendering and decimation can vary by environment. Keep generated binaries out of Git. Packaged BLEND SHA256 bdf73bcc4059e4316142b0dab992d4900846677d79160141ff48356d03859a46.

| Private file | Library ID | SHA256 |
|---|---|---|
| JX3-R11-Vai.png | libfile_95661714618c81918cc97da44d702255 | 860a9460213fa1a538d6c23dccd32a3e0f0fa8a7f597a6e95da89b8d38488136 |
| JX3-R11-4Goc.png | libfile_c85c2f2d40cc81919db53f04ce125665 | e50981c6f0d606f15e9989a178c75bcd6730c169487b4759f85dc008c791de1c |
| JX3-R11-DoiChieu.png | libfile_cf2a85df5db4819196d19896e1e58fec | 85c353f65c0460f17c8fab983b4320684c97dc8592743889ac10667c3145c27f |
| JX3-R11-74Xuong.csv | libfile_e94493fc7bd8819186f5b7a78e7e30d6 | f4e745e05f3876e17f396f2d440af1477755f78039d90d7cdfc956e079810003 |
| JX3-R11-ChuyenDong.mp4 | libfile_6bf4210cb8c48191a8c20ebf6d93698f | 69c1a66fabab7ae7c23a000aa38662c623501a2ae56f79318d3e1415c9cdf2c6 |
| JX3-R11-CanCanh.mp4 | libfile_9a3dacca82248191afb5cb8d42b879f5 | c66c92fff4542eee07cba379a2cd524d76e95b7c884adc4009894a7c55f7320f |
| JX3-R11-Source.zip | libfile_c86749374a2c8191879309f1b29251f8 | 40f42004e4249438f1cc2f9a81fa5cd742cac1e9f22ff6eef30c4a2959697cca |
