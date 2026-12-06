# AT10 — Reference-driven character modeling
## Checkpoint 2026-12-05
- R1: CI #1 / 47515910140 / artifact 15931081452; source 3d86206c; technical PASS, visual assessment 5.6/10. Main defect: intersecting robe surfaces.
- R2: CI #2 / 47516208085 / artifact 15931346313; source bfdea480; technical PASS, visual assessment 6.8/10. Continuous shell, positive clearance and surface-fitted lapels.
- R3: CI #3 failed on collar sampling; corrected 70dbfea1, CI #4 / 47516526381 / artifact 15931505923 PASS. Actual visual inspection of all four views: 7.2/10 (subjective); clean but stiff, toy-like and compact hair. Never equate CI PASS with art approval.
- R4: source 44936826c184aa54294d907491cd4039349af2a1. Reference-informed long hair masses, smoother directional fringe, unified cloth deformation and orthographic review renders. No art score until actual pixel review.

## Studied projects and source links
- Blender Studio Rain: https://studio.blender.org/training/stylized-character-workflow/chapter/5d3583da84e830f1f7fee8e1/
- Blender Studio Snow: https://studio.blender.org/training/stylized-character-workflow/chapter/snow-character-development/
- QuyTurtle Chibi Mita: https://www.quyturtle.art/projects/chibi-mita
- AZTechnology case study (independent example, not a guaranteed benchmark): https://aztech3d.com/en/guides/3d-character-match-turnaround/
- MIT single-silhouette reconstruction: https://dspace.mit.edu/entities/publication/5ff1c4dd-00a9-4bac-8d9d-f002ff529acb

Visual style references (study only, no copies of their images/models/textures are embedded or distributed):
- https://www.99scw.cn/renwu/11385.html (white robe, layered hair and flowing drape)
- https://www.99scw.cn/renwu/197117.html (rear hair silhouette)
- https://www.99scw.cn/html/renwu/gudai/100340.html (chibi body ratio, layered clothing)
These do not form a registered orthographic sheet of the same character, and some lack a face. Do not claim pixel-accurate reconstruction from them. Use own design; use an approved, legally usable reference sheet for production.

## Production workflow
1. Agree on an original reference sheet (front, side, rear, optionally 3/4; identical rest pose, scale, orthographic projection, unobstructed body, no effects). Save reference provenance and permission.
2. Normalize each view using common crown/ground landmarks and known scale. Mark crown, chin, eye line, shoulders, elbows, waist, wrists, knees, hem and soles. Record front widths and side depths by height. Use actual measured values, not guesses.
3. Build low-resolution editable body and garment volumes against the views. Establish the silhouette before details. Fit separate hair masses; treat the hair/cloth as sculpted flowing volumes. Avoid primitive-like rounded tubes, independent overlapping radii and excess ornament. Keep common deformation fields for inner/outer garment and trim.
4. Render front, side and back orthographically. Overlay each calibrated image with corresponding render; compare silhouette intersection over union (IoU) and landmark error as fractions of character height. Confirm unoccluded regions, consistent scale and matching pose. These are diagnostics, not guarantees of exact geometry. Suggested targets for a consistent reference: silhouette IoU >= 0.85 per view and landmark error <= 0.03 of height; tune thresholds after an approved sample. A blank-face reference cannot verify facial likeness. Do not report a score without the actual masks and landmark measurements.
5. Review clay and shaded turns, manually assess proportions, facial expression, hair shape, believable drape and pose. Fix geometry first. Inspect at native 96px and 192px, not only at 576px. Confirm no inner-cloth bleed, floating pieces or clipping.
6. Keep original Blender model, source generator, manifest, and genuine render evidence; preserve source citations and checkpoint. Only after visual acceptance, create animation-ready topology and rig; no gameplay change.
7. Preserve MAP01 ground pivot, orthographic elevation asin(26/50), basis vectors (25,13) and (-25,13); four game-facing renders are separate from orthographic reference views.

## Scope
R4 uses external visual examples for design study only and generates entirely original geometry. No image generator, downloaded model, texture reuse, gameplay integration, or main merge. Since no agreed multi-view concept has been registered, exact-match validation remains unperformed.


## R4 exact artifact and R5 Concept A (2026-12-05)
R4 CI #5 completed successfully at 44936826 / run 47516817877 / artifact
15931537162. It is visually clean but not approved for mass production.
Actual reference review used all three orthographic render alpha channels.
External source search: nessava, Ancient Chinese Character Pack 1, CC0,
https://opengameart.org/content/ancient-chinese-character-pack-1 (not a verified
registered three-view concept); Bilale Boyce, Hanfu Jiancai Jiegou, CC0,
https://commons.wikimedia.org/wiki/File:Hanfu_Jiancai_Jiegou.png (garment construction
reference, not a chibi character). The appealing commercial 99scw samples did
not have verified redistribution/adaptation permission. No external character
image, texture or model was imported. Do not claim an external exact match.

Concept A is a new original, manually specified vector/contour draft, not an
ImageGen output or a traced Blender render. The editable contour art and QA
are stored in reference_fit.py and measurements in reference_baseline.json.
The front and side are independently authored; the back outline is mirrored
from the front as required by orthographic projection. The design is a
technical concept, not yet user-approved final artwork. It may have
inconsistent hidden details; no guarantee of a unique 3D solution.

Registration: 576x576 canvas, horizontal origin 288, foot ground y=455.584,
212.132032 pixels/world unit; source model scale 0.55. Use alpha >=128. No
automatic translation, cropping, rescaling or target adjustment after the
measurement. Actual R4 IoU: front 0.7230698289861465, side
0.7587445056645824, back 0.7230698289861465. 14 horizontal bands are saved.
Target: IoU >= 0.85 each view. Landmark error remains NOT_MEASURED until
corresponding semantic landmarks are independently annotated. R5 changes
geometry based on measured discrepancies: broader upper skull and rear hair,
lower/recentered hem using common garment deformation, lower sword grip
and more inward sword angle. Run CI; inspect actual overlay and art.
Never mark art acceptance from numeric IoU alone; below-target IoU must remain
explicit and artifacts must still be available.

Recompute both baseline and current fit using extracted original artifacts:
python3 tools/art/original_character_prototype/reference_fit.py review_fit extracted_R4 extracted_R5


## R5 measured acceptance and R6 residual correction
Exact R5: 5441e4fe, CI AT10 #6 run 47517521182 SUCCESS, artifact 15931084494
(sha256:2f1e9500f003f4650555970b5fdda47661c54ad6651c63dece12776b7c65f181).
Downloaded and independently recomputed from alpha >=128, with all three
Concept A PNGs pixel-identical to the originals:
front 0.7978601764129369, side 0.8123748052526152, back 0.7978113068866248;
mean 0.802682096184059, +0.0677207083051005 vs R4. No view >=0.85.
Subjective R5 art assessment 7.4/10; clean, but still toy-like. Not approved.
R6 is a corrective iteration, not a new gameplay feature:
- R5 front y300: left sleeve interval [213,252] vs target [205,244].
  Move distal arm outward by ~8px, preserve shoulder attachment; right +5px.
- Front y350 torso/skirt [238,336] vs target [246,328]. Smooth garment field
  narrows the waist and intermediate skirt and lowers hem ~6px, including
  layers, trim and ornaments. Never individually resize alpha sprites.
- Side y240 hair [337,352] vs target [318,347]. Broaden actual hair masses
  in depth and shift toward the nape; taper at the roots and tips.
- Blade at y390 [381,396] vs target [397,420]; correct actual sword axis and
  width while keeping grip and hand together. Improve the upper hair mass,
  eyes and brows for visual character, not extra ornaments.
- Lock all three original packed alpha mask SHA-256 values in QA; record
  regional missing/excess pixels and current IoU delta versus R5.
R6 results must be measured after rendering; no claimed 85% or 8.5/10 yet.
If R6 fails a view, inspect actual output, do not edit the target or threshold.
