# External free asset intake R1 — 2026-12-23
Owner supplied six archives; prioritize source reuse over authoring geometry. All six ZIP CRC verified locally. Private candidate archive TMB-Free-Asset-Intake-R1.zip, bytes 41771577, SHA256 655e13b794d3bc73fce8d4a1a0addf6bd680a772d3e673257db74df1261da863. Library upload failed with library_storage_limit_exceeded; no claim of durable binary persistence. Original inputs still in conversation. No binary redistribution or runtime activation.
| ID | Original ZIP | SHA256 | Family | Decision |
|---|---|---|---|---|
| U01 | rembrandt_water_lily_uc2kajgia_low.zip | e1322f203b737a5119ae669888a42ce03593af51aa8316a98af2771bce6e54d1 | W07/X03 | priority atlas; 7 FBX variants x 3 LOD; 1K billboard RGB/opacity; water lily not lotus |
| U02 | lucky_bamboo_ub5hfijia_low.zip | a21f951addcd12d80eba8f1a99cb3fe293de4e4acc270c8caa802f1f991329a9 | F07 ornamental | priority atlas; 8 FBX variants x 4 LOD; Dracaena not forest bamboo |
| U03 | huge_icelandic_lava_cliff_sieoz_low.zip | 4f414d30cfe7e8693b80f774dd31ef89435a2e80e504a3818d8761fce343a87e | M01/M05/X01 | priority mesh review; source UV atlas not tileable terrain; FBX not rendered |
| U04 | grass_pack_lowpoly_game_ready.zip | 0bf1410176e2287bd4c2e56c52a1eadbb3b8fe56638f1e240a248f109afdcb42 | F07/W08 | priority atlas; 12 cropped short grass RGBA sprites at source resolution; keep tall atlas intact |
| U05 | fantasy_plants.zip | 2c7446558950f7833d75fb64173035e722f870439b870cf02adafbee82237752 | F07/X03 | HOLD; green leaf atlas looks artificial; no FBX review |
| U06 | waterfall_fountain_glb.zip | c90f5a6620020097e5e2663f152a29b0c20c4dc736b953b7e32394b33385b3d3 | W04/W05/S08 | HOLD art; 17 actual GLB assemblies reviewed using VTK static approximation; simple colored tubes and curtains unsuitable as final natural water; FX05 and spillway shapes useful as effect references; no animation proven |
16 candidate PNGs: 2 merged billboard atlases + original short/tall grass atlases + 12 short grass crops. No FBX import/render evidence; no owner acceptance or runtime claim. Preserve FL02/NE01/EM02 and all prior LOCKs.
## Public sources screened
- https://polyhaven.com/a/mountainside (CC0 cliff scan), https://polyhaven.com/a/grass_medium_01, https://polyhaven.com/a/shrub_04 — source-first, only genuine gaps.
- https://ambientcg.com/ — CC0 PBR ground, rock, ice/snow, paving; direct texture reuse.
- https://www.fab.com/sellers/Quixel%20Megascans — filter free; verify entitlement per asset. Exact source listings: https://www.fab.com/listings/96391dd8-2556-47cf-a3ff-de5634adf19d ; https://www.fab.com/listings/6b43bd37-cb84-4225-af43-624e9356ea70 ; https://www.fab.com/listings/e16b2143-5512-4460-bd0c-9270c4c6df51 ; waterfall https://www.fab.com/listings/39ad6fb8-fc5f-4429-acc4-04ed27ecdef3 .
- https://maxtree.org/3d-plant-models/plant-models-vol-60/ — free high detail plants, candidate for offline sprites; avoid native runtime heavy foliage.
- https://github.com/flareteam/flare-game-art-src — 2D isometric art production method, Blender sources. https://github.com/flareteam/flare-game — reference tile sheets. Check per asset usage.
- https://mint.gg/free-3d-models/collection/nature-and-environment/realistic — inspect individual PNG/GLB; do not assume quality from catalog.
No new online model binaries downloaded this turn. Next visual batch: render U03 exterior cliff and U01/U02 at existing game camera; compose U04 sprites into broad groups, no microdetail; only replace weaker unaccepted candidates after review. No map or merge main.
