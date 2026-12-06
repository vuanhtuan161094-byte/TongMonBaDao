# TOTAL PREMIUM WORLD INTEGRATION — source staging gate

2026-12-06. Inherits recovery receipt 74df38cc and catalogue 06a1f352. Runtime base 576a0173ab48bce5374044cc2868838193b91c21 on integration/pve-p0-playable-ui-20261103. Status: LOCAL SOURCE STAGED / PUBLIC BINARY RIGHTS HOLD / RUNTIME NOT ACTIVATED.

## Recovered archive receipts

| Original filename | Bytes | SHA-256 | Regular files |
|---|---:|---|---:|
| AT09_grand_premium_sect.zip | 18405663 | 0a2e7513e70ca11d4cb2003fe07a60640d5971f8aac9e73a172303326df14939 | 54 |
| AT09_total_living_sect_visual.zip | 24541588 | 20eaba81546b33f5aac185cc61380b1b947b31200744d045ae67155a0fc47906 | 289 |
| MaTon_Premium_2D_Animation_R1.zip | 36695905 | f83aa36b796659f20796dc709fffab696d42785c845898af07f9091999a9600b | 73 |

All uploaded ZIPs passed CRC and matched prior metadata lengths. No historical whole-ZIP SHA-256 existed for comparison. These hashes identify the reattached bytes, not proof of historical bitwise identity. No original files modified. 416 member hashes recorded by the local staging tool. 24 RGBA landmark sprites and 6 editable .blend files matched embedded SHA-256 manifests, and 15 living site RGBA/depth pairs matched report hashes; Pillow decoded all 39 RGBA sprites. Blender binaries were hashed, not opened in Blender. The local candidate stage has 98 unchanged extracted members; no Ma Ton art staged. Stage ZIP SHA-256 69e1d6def3ba678a35196d3100a2beb3a10046ee16d01db310f010a85ec897d7, 30029997 bytes. Local receipt SHA-256 a0c86235d2eb4c10165ac212340b9a95cd7b9948ea02c66a4759ed893ced69b4.

## License gate

Both art archives contain identical inherited third-party credits text listing 13 Vinish models (CC BY 4.0) and one Mint Potted Basil Herb Plant (CC0 1.0). On 2026-12-06 checked original public provider pages: https://vinish.dev/free-3d-models/chinese-buildings ; /blacksmith ; /alchemy-lab ; /ancient-china ; /medieval ; /logs-stumps-and-branches ; https://mint.gg/free-3d-models/potted-basil-herb-plant . These confirm declared license categories. Retain credit, author, source/license URL and modifications. Original upstream GLB binaries not fetched/rehashed; the packages contain inherited project terrain/characters/geometry with incomplete chain of custody. Ma Ton README says source image supplied by user, rights not independently verified. No blanket permission for public redistribution inferred; hold all three complete archive uploads until inherited assets and user source rights are cleared. Container cannot reach github.com (DNS) and available GitHub connector does not accept direct local binary path. Do not upload private identifiers. Only documentation and author-created staging tool committed.

## World T4 source and current runtime

Grand Premium report identifies original bake 89a8acc248f60a8ab455fd19279a520fead3683a / run 47513253954, roof correction 3235d1c1 / run 47513705837 NOT baked into recovered World T4. 15 inherited site families / 60 inherited variants, 6 original landmarks, 24 rotations, 120 decorations. Static Python composition, 50:26 projection, four illustrated tiers, 34/100/180% zoom. The 60 inherited site/depth pairs are NOT contained in the recovered Grand overlay; need original AT09_grand_evolving_sect.zip and AT09_modular_architecture_catalogue.zip (and inherited sources). Total Living contains 15 actual site cache pairs and 84 reachable illustrative work/storage slots, not runtime proof. Rebuild additionally needs original AT10_native_building_navigation_overlay.zip. No new site authority, saved location edits, production, or inventory changes authorized.

Existing runtime ART09 source adapter already loads 6 exact earlier Factory sprites into gate/medicine and 16 existing accent slots. Its current gate and medicine are from the corrected bake and must not be replaced with recovered older variants: gate current b71e7565740966736a24d9bc71ea7d241acd8c3c306a3eae26acfc76f478b6c2 vs recovered b2626d43512fc13ac0d511c65baa596a3ffcd31a200a90050dd2f76a858f7c17; medicine current fd37f6c8c1815fcd4d4948b0266f0394cce6e559d8c9059037c749020cb51b17 vs recovered 009addcba24ee9a25d27fd48e19e1bf423277a4bcc3bfcf1a05a8caa3e111402. Same dimensions do not imply same bytes.

The target T4 uses a different decorative plot/road layout. Keep MAP01 V4 and 45/30/10/8/7 land zoning, existing saved placements, canonical IDs, navigation, picking, LOD, actor work, and Save. No flattening entire site PNG over live geometry without footprint/depth alignment. Candidate source mapping (not activation): forge/warehouse/main_hall/residence/guidance -> corresponding existing HOUSE_TEXTURES; field -> spirit_field; linh_forest, alchemy_hall -> V3 art with A/B idle/working states preserved; mine -> existing mine worksite; cultivation, training -> cultivation, ren_than_duong; gate, medicine -> keep existing ART09; talisman and formation -> resolve actual canonical destination/binding first (do not create sites). Decorative lotus pavilion/scripture library/spirit spring/star observatory -> only existing suitable accent parcels after extent and occlusion proof; no new gameplay landmarks. All 15 cache pairs remain candidates. Ma Ton held archive-only, Nu Doc Tu unchanged, VFX HOLD.

## Reproduce local stage

Run stage_premium_world.py with --grand /path/original.zip --living /path/original.zip --maton /path/original.zip --out /fresh/isolated/stage. Verified locally with actual reattached archives: PASS 3 ZIP / 416 files / 24 rotations / 6 blends / 15 pairs. It stages byte-identical selected art, source scripts and credits without touching a Git checkout or Godot runtime. The output is not a complete art factory nor an executable game.

## Exact runtime gate

CI #248 (run 47667560491) for 576a0173 was in progress during audit. Godot 4.7.2 installed, class registry seed succeeded; MAP01 source/layout acceptance and native production capture pending. No local Godot installation or native run, no evidence for visual equivalence. Do not interrupt CI or modify integration until exact successful captures and current HEAD checked. Next: inspect 1280x720 native evidence, reconcile each site at its actual footprint/orientation/anchor and preserve actual work/storage interactions, acquire missing original dependency archives and verify rights; make presentation-only candidate on separate branch and accept against current successful Save. No new asset, no gameplay/EXP/Core/Boss/VFX/Save edits, no main merge, no CI cancellation. Do not claim World T4 integration complete.
