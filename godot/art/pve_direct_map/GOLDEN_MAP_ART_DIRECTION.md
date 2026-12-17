# Golden map art direction — R02/R03/R05/R09

Status: Huyền Mặc Tiên Hiệp V2 — Natural Terrain production method OWNER AUTHORIZED; source AT07 candidate produced; runtime visual acceptance remains OPEN.

Source: CI554, 126 atlas regions, original atlas files unchanged. R01 remains the accepted baseline. No new art studio, gameplay, navigation, combat, economy or Save schema.

## Production rule
- 70/25/5 is a hierarchy of visual attention, not a hard area or prop quota. Quiet ground dominates; secondary grouped masses frame play; unique landmarks carry the strongest contrast.
- SUPERSEDED by CI556 visual review: global low-pass resampling and strong contrast/saturation reduction made the ground gray and soft. Preserve sharp brushwork; author fewer internal strokes and broad natural matte color masses at source. No whole-tile blur as a readability solution. Keep hazard accents local; preserve UV rects and original source pages.
- Author distinct mass centres, radii, density, palettes and landmark sites per map. No universal mirrored scatter on the four samples. Preserve existing camp and trail buffers and a central combat-camera clearance.
- R02: earth/moss, asymmetric pine ridges, mountain pass. R03: connected edge lake, sparse willows, water pavilion. R05: ash plain, one lava ravine, broken rock silhouettes. R09: open court and one damaged gate precinct, directional walls; do not claim verified modular sockets.
- CI556 established a remaining source limitation. Owner authorized AT07 Natural Ground first; AT08 transition and AT09 structural cliffs remain pending until the tile review. Do not generate more scenic concept paintings or bulk re-render the existing 126 regions.

## Acceptance
Review native overview and gameplay zoom next to CI554, including R01 regression. Real isolated R24 session footage must preserve authority at attach and show actual combat motion, not synthetic VFX. Finite encounters are not continuous open worlds. Record event count, outcome and clip; assess readability of actors, telegraphs, contrast, visual hierarchy, contact shadows, seams and architecture. Do not propagate to other maps until visual approval.

## Owner-approved method — Huyền Mặc Tiên Hiệp V2 / Natural Terrain (2026-12-17)

The reference is the readability of Võ Lâm / Kiếm Thế and the coherent hand-painted color hierarchy of League of Legends; no copied game textures. Scenic AI concept art is not a production atlas. AI often overdraws leaves, fractures, stone ornament and grass; reduce stroke count and local contrast during authoring, not by blurring the result. Retain sharp silhouettes and larger, calmer masses. Use diffuse even lighting, consistent game scale, neutral terrain with warm/cool variation, no baked object shadows in base materials, no high-contrast repeating ornaments. Character silhouettes and impact VFX must read above terrain. No change to the protected R01, existing 126 asset originals, Combat, economy, Save, or other realm layouts.

Production sequence: AT07 natural ground (nine independent square periodic materials, flat orthographic source, no labels/objects); cut tiles and correct boundary continuity, inspect real 3x3 repetitions at native and game scale; AT08 transition only after the ground is accepted; AT09 continuous cliff/ridge structures only if needed. Author terrain shape and continuous landscape masses before scatter props. Do not use atlas utilization percentage as a quality target. Native Godot 4.7.2 Web 1280x720 visual acceptance with authentic sprites, quái and VFX is a separate gate. No new Studio, Codex or main merge.

### AT07 production receipt (first pass)
- ImageGen master gen_id 76378c00-5323-4c69-a800-591279a8fc37, 1254x1254 PNG, nine 418px cells. Crop 5 px on each side to avoid adjacent tile bleed; resulting 408x408 RGB tiles. Periodic-plus-smooth Poisson boundary correction; no global blur or texture downsampling. Four-pixel wrap gutters; packed 1248x1248 PNG.
- Row-major NG01 mountain soil, NG02 olive grass, NG03 moss earth; NG04 compacted path, NG05 cool slate, NG06 fine gravel; NG07 dry ochre, NG08 volcanic ash, NG09 ancient flagstone.
- Source SHA256 `82825ca138376245f1715a6b2759554d774e9356d9160e03f0142ee5af0d6fd1`; packed page SHA256 `b99e3e19be7366a49454c1e70dd1967052765b69f9bd21a25fd40772e5f7454a`.
- Across nine materials, mean absolute RGB seam jump ranges approximately 3.82–6.94 before and 0.81–1.60 after (8-bit units, separate x/y); internal adjacent-pixel differences essentially preserved. All nine actual 3x3 tiled rasters created. This is a pixel-repeat check, not a Godot capture. Visible diagonal/broad repeating strokes remain in NG01/03/04/05/07/08 and the flagstone pattern in NG09; do not declare all textures visually seamless or accepted. Use NG02/06 as comparison candidates; owner visual review precedes runtime adoption.
- Exact source archive, manifest with before/after metrics and UV rects, reproducible Python script, raw master, processed page, nine single tiles and nine actual repeat images are preserved in the private Library folder [PVE_TERRAIN_AT07](https://chatgpt.com/library/d/6b2353066f248191b070c46aa183c406), package `AT07_Natural_Ground_Source.zip`. Binary page is not yet in the game repo and not used by the renderer; no new runtime or CI claim.
- Distinguish PvE AT07 Natural Ground from historical MAP01 AT07 (unrelated domain). Keep stable original IDs; no bulk replacement.
