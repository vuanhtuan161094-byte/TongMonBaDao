# Golden map art direction — R02/R03/R05/R09

Status: runtime review candidate, not a visual lock.

Source: CI554, 126 atlas regions, original atlas files unchanged. R01 remains the accepted baseline. No new art studio, gameplay, navigation, combat, economy or Save schema.

## Production rule
- 70/25/5 is a hierarchy of visual attention, not a hard area or prop quota. Quiet ground dominates; secondary grouped masses frame play; unique landmarks carry the strongest contrast.
- Derive quiet ground from existing 400px atlas tile regions with native Image resampling and contrast/saturation adjustment. Do not blur character, monster or VFX textures. Keep hazard accents local; preserve UV rects and original source pages.
- Author distinct mass centres, radii, density, palettes and landmark sites per map. No universal mirrored scatter on the four samples. Preserve existing camp and trail buffers and a central combat-camera clearance.
- R02: earth/moss, asymmetric pine ridges, mountain pass. R03: connected edge lake, sparse willows, water pavilion. R05: ash plain, one lava ravine, broken rock silhouettes. R09: open court and one damaged gate precinct, directional walls; do not claim verified modular sockets.
- No new Quiet Ground or Terrain Transition atlas until actual Godot comparison shows a remaining source limitation.

## Acceptance
Review native overview and gameplay zoom next to CI554, including R01 regression. Real isolated R24 session footage must preserve authority at attach and show actual combat motion, not synthetic VFX. Finite encounters are not continuous open worlds. Record event count, outcome and clip; assess readability of actors, telegraphs, contrast, visual hierarchy, contact shadows, seams and architecture. Do not propagate to other maps until visual approval.
