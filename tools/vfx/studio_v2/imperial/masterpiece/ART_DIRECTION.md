# VẠN KIẾM QUY TÔNG — Imperial Masterpiece, art direction & production gate
Owner feedback 2026-12-07: reject blocky swords and disorganized flight. This is a single-skill art candidate within Studio V2; NOT a new studio, art approval or gameplay binding. Keep original Art-First V4/SOP and G3–G8; VFX HOLD.

## Source restoration and truth
- Baseline c229e4ff10abea99de5b95d7c43396571030a6d9, Draft PR72. Registry ID tmb.skill.sword.ngu_kiem.ultimate.human. Damage/circle/target cap 3, cast 1.1 s; existing review fixture release 1.1 s, contact 2.0 s, fade 2.24 s, loop 2.58 s. Receipt controls actual gameplay. No new damage, hits, statuses or target IDs.
- Original owner-approved source pixels: godot/labs/combat_lab/sword_batch6_20261124/source/sword_05_24f.png (Git blob dc2d24afe23b14cc3df4289a42d526b5ebaa3f68). 4x6, 512x512/cel. Actual image visually inspected: blue-white flowing charge, eight thin swords orbiting, diamond convergence, directional white-blue impact and dissipation. Preserve byte-for-byte. Registry owner/runtime status remains PENDING/native_ready=false; earlier native technical capture is not visual approval.
- Existing held Jian candidate (not approved): godot/assets/p3/baked_candidates/aschar48/AS48_KIEMTU_JIAN_CANDIDATE.png, SHA256 8c9869ba06e39799c5eb3b6b2e3060284c04197abc034993b1831f1572c60285. Do not overwrite it. New editable original hero mesh is only a review candidate.
- Earlier Imperial six clips were projected 2D motion/material tests, not Blender. Reject as art standard; retain history. Do not reuse sword.obj as final.
- The source atlas is used as animated charge and impact layers, not replaced by generated polygons. The original complete 24 cels are independently reviewable. Preserve authored blue-cyan source identity; jade/white steel and restrained old-gold detail are proposed supporting accents, not a palette migration.

## Film direction (receipt-aligned review timeline)
Logline: One will gives birth to many blades; one command unifies them.
| Time | Beat | Composition and motion |
|---|---|---|
| 0–0.45 | Kiếm ý sơ sinh | A single upright elegant Jian, blue charge from source rises around its base; negative space, no flash. |
| 0.45–1.05 | Bát phương kiếm trận | Four opposite pairs unfurl around a central sword. Even 45° angular spacing. Slow clockwise motion on one common tilted ring; silhouette remains readable. |
| 1.05–1.10 | Nhiếp kiếm | One brief anticipation; tips turn toward the destination, ring resolves rather than spinning forever. |
| 1.10–1.73 | Kiếm lưu | Eight blades follow eight coordinated, nonrandom cubic lanes with coherent tangents. Lead sword first; group pairs slightly offset. All move in the same overall direction; tapered trails follow the actual paths. |
| 1.73–2.00 | Quy tông | Lanes bend to a target-centered formation; collapse toward one focal center. No collisions interpreted as extra hits. |
| 2.00–2.24 | Kiếm quang phá trận | Source impact sprite plus small symmetrical glints; one peak, preserve target silhouette. |
| 2.24–2.58 | Dư vận | Original source decay, no further damage cue. Alpha returns to zero. |
Only the review timeline is authored here. Real receipt/target positions must remain authoritative at later G3.5; not authorized in this packet.

## Hero blade art gate
- One refined double-edged Jian: continuous tapered diamond-section blade, sharp tip, longitudinal fuller/ridge, engraved thin inlay, curved guard, textured wrapped grip, sculpted pommel; surface highlights and distinct material response. Avoid toy geometry, oversize gold, blocks, repeated gem piles, huge opaque silhouettes.
- Model review at actual 1x and large close-up. If blade is not compelling with emission disabled, STOP. No texture/particle camouflage.
- Motion review without spark/atlas/halo first. Every sword has a formation slot, common clock and directed lane. No random heading or noisy per-frame jitter; no rotation discontinuity. G3 semantic review of 5 stills and full movie before any runtime. Compare original atlas and candidate; owner determines KEEP/REWORK/REJECT.
- Independent layers: blade/steel, thin emissive trail, original transparent animated source cels, sparse Geometry Nodes glints. Blender shader nodes for metallic finish and emission; the earlier offline GLSL study is kept separate until a bespoke flow texture is art-directed and verified. Do not claim GLSL integration or Blender execution from source alone.
- Verify final RGBA with dark and light background; inspect tip, guard, flow, peak and fade at 1x. Reject clipping, broad white-out, ugly intersections, excessive visual noise, alpha rectangles, visible sprite seams and unreadable targets. Native G3.5–G3.7 and owner approval remain pending.
- GIF/MP4 are only owner review exports, not runtime source. PNG RGBA and .blend remain editable authoring evidence.

## Storyboard rule for every subsequent cast-family master (204)
Before producing *any* new skill, fill in: exact skill ID and receipt contract; one-sentence fantasy and mechanism; hero silhouette; source→path→target→result; beat timing; formation/spacing or gesture; camera and 1x scale; material hierarchy; accent palette and existing source references; negative-space/occlusion plan; three rejection criteria. Never turn a passive/event-only family (216) into a cast. For the 36 branches, preserve canonical profiles. A branch profile is not an individual skill storyboard. No mass rendering until the single masterpiece passes owner visual review. Use existing Studio V2 and existing gates, not an independent Factory.

## Reproduction
Run from repo root:
```sh
blender -b -t 4 --python-exit-code 1 --python tools/vfx/studio_v2/imperial/masterpiece/render_masterpiece.py -- /tmp/imperial-vfx
python3 tools/vfx/studio_v2/imperial/masterpiece/package_review.py /tmp/imperial-vfx
```
The existing ci-smoke workflow has one opt-in job, only for [imperial-vfx-masterpiece]. It does not change any gameplay, Save, registry, approved assets, existing CI cancellation or merge settings. Evidence status is PENDING until actual successful execution and visual inspection.

## Art director correction after CI262 (2026-12-07)
CI262 job146356692589 installed Blender 5.0.1, failed BEFORE scene creation: nearest-parent search selected tools/godot rather than repository root. No rendered image or artifact; smoke PASS only. Correct with Git top-level discovery, verify project.godot and exact original atlas blob. The preserved illustrated Jian was visually inspected: pale steel sculpted guard, blue silk grip, cyan gem and tassel, very fine engraving; it is a substantially richer visual benchmark than primitive geometry. Do not substitute a generic model solely because it is 3D. New render adds true portrait close-up, side-by-side with verified existing candidate, six actual phase images before full animation; no subjective pass by automation. If existing art wins, preserve it and consider a source-textured 2.5D authoring route in the same Studio instead of lowering the art bar.
Static source critique: old piecewise cubic had mismatched tangents at u=.70 and could reverse direction approaching the target. One continuous cubic per sword, monotonic overall travel X, common acceleration clock, face-camera broad blade orientation with tangent pointing, fixed camera side view. Preserve launch/contact timing, four opposing pairs and a single focus. No arbitrary randomness. Geometry still needs visual review; no GLSL integration claim.


## R3 — Director visual correction after actual CI263
CI263 (47736473223, exact SHA 7444c9ea3fbdc74de9831cfdb04c3da4ec32baf1) artifact 16024606019, ZIP SHA256 c3ba74c53c5f1c1f13c664a8b404363318677a13145bcfaaf0b07984c6516a49, ZIP CRC clean. Blender 5.0.1 rendered 63 RGBA frames, both MP4s and GIF; dark MP4 decoded 63 frames. Six actual phase stills and sampled sequence inspected. Hero portrait alpha all zero; packaging assertion failed; no final manifest. R2 ART_REWORK_REQUIRED: generic pale/gold blade weaker than original detailed illustrated Jian; flight organized but narrow wire trails, compressed swords stack before hit; charge/impact source beautiful but mismatch with procedural metal. Preserve evidence; never call it approved.

R3 art decision: use original immutable illustrated Jian (existing candidate, not owner-approved final runtime) as source-textured 2.5D cards moved in real Blender 3D. Keep procedural mesh as separate comparison, NOT the default animation. Source SHA verified and packed; original atlas remains unchanged. Replace wire trails with soft UV-controlled transparent emissive shape-key mesh ribbons following same lane; dissolve solid blades at 1.72–1.96 and use original diamond source cels 12–17 before contact; preserve existing 2.0s review contact and 2.58s end, canonical 1.1s cast and cap 3. Camera tighter (9.65 orthographic); increase charge/impact scale moderately. Two independently unanimated portrait copies avoid prior pose/visibility problem. Three-panel comparison required. Source review remains isolated; no runtime, no receipt changes, no registry writes. GLSL remains separate from Blender, not falsely claimed integrated. Art status PENDING until actual R3 renders inspected.


## Owner correction — 2026-12-07 ICT: TMB is a 2D game, not a 3D game
The existing project art authority in AGENTS.md is controlling: retain the 24 original AS-CHAR 2D frame-by-frame sets, Guofeng/Shuimo monster direction, illustrated equipment, and Spirit Pixel Fantasy source-first VFX. MAP01 V4 uses World T4 / Total Living Blender-derived 2D architectural sprites; that does NOT authorize a 3D character, 3D weapon or 3D combat art direction. Keep Godot 2D and the existing isometric projection, 1280×720 native game scale. Do not turn the whole game into pixel art or recolor/re-render approved assets automatically.

The Imperial R2/R3 Blender work is an isolated offline authoring experiment, NOT the visual target or approved replacement. CI #264 may finish without cancellation; preserve its evidence, but do not promote based on cinematic closeups or standalone 3D renders. No new Blender sculpting or new 3D production track for skills. Use Blender only when its offline rendered output genuinely improves compatible 2D sprites; use authored transparent RGBA poses and animated textures, layered 2D shader/energy ribbons and disciplined choreography first. Preserve the reviewed original sword_05_24f atlas and the existing illustrated Jian candidate; do not confuse held physical Jian art with summoned luminous swords. New spectral blades should read as painted/pixel-fantasy light silhouettes with restrained hot core, colored body and soft halo, not shiny metallic props or geometric blocks.

For Vạn Kiếm Quy Tông: compare the original source atlas and the actual sword Factory native contact sheet at game scale. Retain charge, eight symmetric spiritual sword directions, inward diamond convergence, one clear hit and clean fade; establish 2D anchor, layer, screen footprint, actor readability and exact receipt timing before more effects. Do not add a damage event for each sword. Canonical cast 1.1 s, cap 3, existing world timing and real receipt contract unchanged. Authoring candidates only; preserve approved original frames and exact bytes. Review 2D source at 1x before native G3.5/3.6/3.7, compare bright/dark and actor occlusion using the existing Factory runner, not a standalone cinema camera. Existing VFX HOLD and owner art gate remain.

Evidence reviewed: existing sword Factory native contact sheet godot/labs/combat_lab/sword_factory_batch1_20261125/review/native/sword_batch1_contact_sheet_1280x720.png (blob 4375cb43ee368b5620322a18978abde3ed08affb); illustrated Jian candidate godot/assets/p3/baked_candidates/aschar48/AS48_KIEMTU_JIAN_CANDIDATE.png (blob 134101c95d4cd9a4b8261400d9f64889ed2d7942); AGENTS art direction 01–02 Dec; CURRENT_CHECKPOINT MAP01 World T4 / Total Living authority. Native sheet is lab evidence, not whole-game visual acceptance. No art PASS claimed. No runtime, registry, gameplay, Save, EXP/Core/Boss, branch, workflow or main changes.
