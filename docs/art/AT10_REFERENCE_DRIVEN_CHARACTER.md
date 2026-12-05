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
