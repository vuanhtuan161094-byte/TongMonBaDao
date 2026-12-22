# TMB Creature VFX — Eastern Dragon / Three.js → Godot 2D

Owner-authorized isolated creature VFX experiment inside the existing VFX Studio V2. This is an offline authoring and directional-render route; it does **not** change the 2D game runtime, gameplay, Save, or engine.

## Source master and provenance

- Model: **Eastern Dragon** by **vinish.dev**.
- Publisher source: https://vinish.dev/free-3d-models/dragons
- Direct source: https://vinish-models.pages.dev/dragons/eastern-dragon.glb
- License: **CC BY 4.0** — https://creativecommons.org/licenses/by/4.0/
- Exact GLB SHA-256: `53eac75ba764ec6d8e61db9f98cb6d7220f7f580de69973ebc2b9f684584ea5b`.
- Original embedded PBR texture and normal-map set is preserved. The spectral treatment is a derived material layer, not a destructive texture replacement.
- Verified source structure: 8 material slots, 9 embedded images, 37 skin joints, five animation clips (Idle, Walk, Fly, Roar, Attack).

The CI workflow downloads this exact public source and fails closed if the SHA-256 differs. It does not reuse the failed Blender importer or substitute another model.

## Authoring method

- Three.js 0.170.0, WebGLRenderer, GLTFLoader and AnimationMixer.
- Fixed orthographic isometric camera (45° azimuth, 31.3° elevation); refined candidate uses 1.22 actor scale and 7.8/13.0 landscape/directional frustum heights. Camera does not rotate between directions.
- The dragon's local +Z axis follows a compact five-point world-space Catmull–Rom S-curve. Eight headings cover the full 360° without moving the camera; start/mid/end silhouette bounds are checked for every heading.
- Original GLB and PBR maps remain immutable. R4 uses derived transparent material coverage, selected base alpha 0.14, narrow gold/pearl flow, Fresnel rims and timed dissolution. The body stays transparent; localized highlights carry the form.
- Independent body/core ribbons follow Spine1–5, Neck1–4 and Tail1–7 using a transported actor-local dorsal frame, not a camera-facing offset. The 64-segment Catmull–Rom ribbons sit on the dorsal surface with phase-lagged travelling waves; 176 particles trail the same animated chains.
- A separate emissive render pass feeds a restrained multi-radius bloom composite. The emission sequence is exported separately from RGBA.
- No camera-orbit trick, baked video cutout, procedural replacement of the source model, or in-game 3D runtime.

## Reproduce

From this directory, with the exact model copied to `public/source/eastern-dragon.glb`:

```bash
npm install --no-package-lock
npx playwright install chromium
npm run capture -- --out /tmp/tmb-creature-dragon
python3 contact_sheet.py --root /tmp/tmb-creature-dragon
```

The capture runner creates:
- one 1280×720 H.264 side-profile cinematic review video at 30 FPS (135° world heading);
- eight 768×512 world-space direction sequences, 72 RGBA frames per direction at 12 FPS;
- a matching emission-mask sequence (the contact-sheet preview alone applies a display exposure lift; raw emission frames are unchanged);
- two direction/time contact sheets and a machine-readable manifest;
- an editable source ZIP with the exact GLB and attribution.

## Status semantics

- CI routing: use the commit-message phrase `creature vfx production` to run this Three.js job; the unrelated BPCF01 Blender matrix is opt-in via `bpcf01 master source audition` or manual dispatch.
This is a **native Three.js offline render candidate**. It is not Godot-native acceptance, Web game integration, final production sprite approval, or permission to activate VFX/PvE. Godot transfer still requires checking alpha, emission interpretation, native 1× readability, actor/terrain occlusion, directional mapping, memory, and performance under the existing Art-First V4 gates.

## Ethereal material audition (owner correction)
Run `npm run capture -- --alpha-audition --out /tmp/dragon-alpha` to compare 0.08, 0.14 and 0.20 base coverage. Same 135-degree cast, 1280x720 stage, original GLB and animation; 8 fps diagnostic clips, raw transparent stills, no full directional render. These are candidate optical parameters, not owner-approved or gameplay values.

## R4 material selection
CI 50751244782 / artifact 17415878540: actual three-level audition, same 135-degree camera and 2.5s pose. Selected 0.14 for recognizable form and transmission; the 0.08 sample is too faint and 0.20 has heavier coverage. R4 raises localized rim/filament radiance and pearl ribbon contrast, not the body opacity. Render all eight headings via the existing full capture command. Candidate only, pending review of new output.

## R5 review
R4 CI 50752359742: video rendered, directional gate stopped at intended dissolution. R5 uses base alpha 0.14, narrow longitudinal flow, additional paired bone ribbons and stronger local emission. Active silhouettes remain mandatory; near-empty ending is intentional. Paired outputs share the exact scene render targets (no second geometry render). Pending exact R5 evidence.

R5 directional-only repair: exact CI 50753570297 at 216b09a9 produced 180 cinematic frames but failed at heading 180°, active 4.5s, base margin 1px. Increase only the common directional vertical frustum 11.2→13.0 (fixed camera, shared pivot, unchanged 768×512 dimensions). Retain the active/transition/dissolution gates. Reuse the verified original MP4 SHA-256 37c26645d58b74f635b24f9fb92e9cd9991bd1e161e9ba8d2ebc95a8d3836b0c via the existing job; no redundant cinematic render. Pending new directional evidence.


### R5 FINAL VISUAL LOCK — offline creature master (2026-12-21 ICT)
- Owner authorized conditional visual lock; assistant reviewed actual eight-heading RGBA and emission composites from successful CI [50763802117](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/50763802117) at exact source commit `cd872902915f95dacd25d77dd53bb0d02c084bc1`, artifact 17421681782 (76,816,072 bytes, downloaded ZIP CRC PASS, SHA-256 `aad18d773aa31bdc9baca16764743d6c3bbeea488b2b2aa64a62d1d9def5f85c`). GitHub artifact is subject to retention; delivered original ZIP to owner, no separate permanent binary backup claimed.
- Eight directions, 72 frames per direction at 12 FPS, 576 RGBA + 576 emission 768×512. Forty sampled heading/time checks, including 24 active poses, succeeded; minimum active base/emission margin 14 px. Immutable GLB SHA-256 `53eac75ba764ec6d8e61db9f98cb6d7220f7f580de69973ebc2b9f684584ea5b`. Reused 1280×720 30 FPS 6s cinematic from run 50753570297; exact video SHA-256 `37c26645d58b74f635b24f9fb92e9cd9991bd1e161e9ba8d2ebc95a8d3836b0c` verified.
- **FINAL VISUAL LOCK R5 — offline master only.** Preserve base alpha 0.14, approved model, gold/pearl spectral material, longitudinal filaments, animation, ribbons, fixed 45°/31.3° camera and shared 13.0 directional frustum. Do not rerender or change material/model unless owner reopens this lock. Head-on views naturally foreshorten; translucent body and sharp golden head are intentional. No assertion that original reference choreography is reproduced exactly.
- No new render/QA, Blender, gameplay, Save, engine, native activation or main merge. Godot-native scale/alpha/emission/occlusion, direction mapping, actual skill choreography, dense combat, memory and graphical Web acceptance remain pending separate authorized scope. This authoring lock is not G8 live integration approval.

## Giáng Long — cast motion (R5 master preserved)
Owner rejected the old horizontal Fly and video overlays. `?skillcast=1` selects an independent offline cast, driven by exact-length head-to-tail arc solving of 19 central bones with preserved source limb/jaw secondary motion. Summon/coil, ascending arch, fast downward release, filament wake, sparks, and ground charge/impact are actual Three.js scene elements. `npm run capture -- --skill-cast --out /tmp/giang-long` exports a single 135° transparent 24fps RGBA sequence, 12fps emission, actual 1280x720 review MP4, and joint diagnostics. No 8-way rollout until motion visual review. The locked R5 model/material path is untouched. No game skill ID, damage, native approval or engine change is implied.

## Cast R2 energy composition
Exact first cast CI 50781403127 shows genuine curled / ascending / descending bone motion; owner reference still has much richer gold energy and larger visual footprint. R2 keeps the immutable R5 shader and model, improves ONLY the separate cast scene: fixed 12.5 frustum, 20 world-stream filaments, 1700 particles, independent alpha coverage, soft caster/head/body/impact halo layers and faster release. No extra directions. Pending visual comparison.

## R3 Hàng Long Thập Bát Chưởng — contact craft
`?multicast=1` / `npm run capture -- --multi-cast --out /tmp/hl18` authors 18 real independent skeleton instances with shared immutable GLB geometry, three staggered waves of six; different headings, curvature, heights and size. Each dragon's head reaches its own contact point at local 2.20; flash, expanding pressure ring, temporary decorative fracture, dust, ballistic gold streaks and chips are timed to that contact, not game damage. Preserve R5 material and original single-cast branch. Reduced secondary geometry per dragon avoids redundant 18× R2 particles and spring-like ribbons. One full 1280×720 candidate batch with RGBA/emission and source; no eight-direction repeat or native approval.

## R4 — QUẦN LONG HỘI ĐIỂM (owner A)
Exact owner-uploaded R1 archive `giang-long-96052267(1).zip` SHA256 f91e9226abc95b1af50198dd2f955357b245b4c19e7ea01f21d212f1b562b211. R3 actual CI 50830493322 artifact 17450374438 viewed: independent 3D dragons but clustered coil and separate contacts. Reject prior local MP4 overlay entirely. Keep R1 head-led coil/arch and R5 model/material; vary 18 spatial lanes, height, depth and launch timing, converge all head-contact points exactly on one target. Four narrow secondary filaments rather than eight; lower halo/impact accumulation. Retain event-local sparks, flash, pressure, cracks, dust and debris at the shared contact. Existing capture route, one 204-frame RGBA / 102 emission candidate at 1280x720, exact 18-path shared-target guard plus existing segment and browser checks. No integrated acceptance without actual render and owner review; no Blender/gameplay/main.

## R5 — QUẦN LONG READABILITY / SIX APPROACH FAMILIES
Exact R4 CI 50838336985 artifact 17454277045 reviewed against original supplied clip 8.8–15.0s and R1 archive SHA256 f91e9226abc95b1af50198dd2f955357b245b4c19e7ea01f21d212f1b562b211. R4 had 18 unique paths and exactly one contact, but up to 10 visible actors / 7 with life >0.5; visually most paths formed the same projected arch, white-gold threads overlapped. R5 retains R1 coil and exact segment solver, immutable R5 master GLB/shader, single cast and all impact layers. Multi only: six authored spatial approach families (high outer left/right, low outer right, low reverse sweep, vertical crown, central flowing S), rotated order and small individual offsets for 18 unique trajectories, delayed convergence until final knot, varied gather/release, earlier post-contact body dissolution, warm gold selective composite with restrained bloom. Cache stable per-actor curves instead of rebuilding each frame; same existing capture route and 204/102 outputs; retain segment/browser/exact shared-target guard, verify six trajectory families. No claim of exact original engine implementation, visual equivalence, native/gameplay acceptance or FINAL LOCK before reviewing actual new video. No Blender, video overlay, new Studio, gameplay or main merge.


## R6 — QUẦN LONG GOLD ENERGY / COMPOSITION
Exact R5 CI 50847821760 artifact 17459156014 reviewed: 18 paths/six profiles, common contact error 0, maximum head error 2.4e-15, maximum segment error 2.16e-6, no browser errors. Actual 204 RGBA alpha union (alpha >8) x338..1181 y4..606; visually separated but dim, narrow golden threads, repeated cadence and weak impact relative to owner clip. Retain immutable GLB/R5 material and R1 head-led solver, all six profiles and 18 independent paths/one contact. Multi-only view-plane recenter (+2.85,+1.31 local units, fixed azimuth/elevation) and modest frustum 17.2→16.5, warm gold midtones/pearl highlights with bounded shoulder, six wake filaments with soft low-coverage broad strands, slightly denser sparks, localized head halo, irregular releases and a stronger last contact at the same target. Retain existing impact layers. Reuse same pinned source and scoped workflow; 198 RGBA / 99 emission frames at 1280×720, sample existing bounds diagnostics, no extra passes or master rerender. No final art acceptance before actual new render; neutral plate is not game lighting/native acceptance. No Blender, gameplay, main merge or video stacking.


## R7 — QUẦN LONG ENERGY BODY / TARGETED FINISH
Exact R6 CI 50849776100, eaa2a06d, artifact 17458754082 (115949302 bytes) downloaded and decoded. 198 RGBA / 99 emission at 1280x720, 18 unique paths / six profiles, common target delta 0, solved head delta 2.39e-15, nine concurrent / six life >.5, no browser errors. Actual sampled base bounds union x209..1058 y48..668; no further camera zoom because top/bottom margin is already limited. Visually separate arcs and warm finish improved but body is threadlike and impact small compared with original clip. R7 changes only multi-derived optical layer: broad advected energy veil on original skinned surface, limited extra local coverage, warm midtones and bounded emission shoulder; reduce narrow wake dominance, strengthen final contact. Preserve master R5 GLB/shader branch and single cast, exact six approach families/18 paths, timing, camera, existing impact stack. No new master render, no extra QA workflow, no video overlays or Blender, gameplay/main untouched. Render candidate through existing multi-cast route; visual acceptance pending actual R7 frames. Do not label R5 or local FFmpeg composite as R6/R7 evidence.


## R8 — 360° simultaneous spatial composition (owner A)
R7 CI 50945718049 / artifact 17500351070 is SUCCESS but its actual skill-cast manifest reports R2 single actor (wrong workflow routing). It is NOT multi-R7 visual evidence. R8 inherits the R7 multi shader source, exact R5 GLB and single-cast path unchanged. Replace three serial waves with 18 independently skinned actors distributed across 360° (20° azimuth slots, three elevation tiers, interleaved releases within 0.60s). Real camera-relative front/rear/side/three-quarter angles from head tangents; fixed isometric camera and common exact contact. One compact 4.50s 108 RGBA/54 emission capture, same existing workflow; retain impact layers, group expensive flash/shock/crack/dust into three shared-contact accents and attenuate individual sparks to avoid white-out. Capture validates 18 unique curves, common target, arrival azimuth gap <=45°, 4 arrival view classes, three tiers, peak >=16 strong actors; record projected joint bounds and head spacing as overlap proxies, inspect actual frames for silhouettes. No visual equivalence or lock from numbers alone. No Blender, new Studio, video stacking, gameplay or main merge. Correct commit route must contain 'eighteen dragon contact'; reject a single-cast manifest as evidence.


## R8.1 — targeted spatial arrival repair
Exact R8 CI 50970322129 / fc2cef8d / artifact 17509603201: actual 1280x720 preflight WebGL image reviewed; 18 unique approaches and shared contact checks passed before spatial failure. Azimuth gap 20.0166°, three height tiers, spawn window .474s; camera-relative front max dot .6398 below existing .65 threshold because final descending tangent is too steep. Preflight shows real multi-angle bodies but crowded circular coils; no full video was produced. R8.1 changes actual incoming geometry for camera-facing lanes to shallow final arcs while preserving steep descent elsewhere, shared endpoint, camera, model, R7 optical layers and impact stack; small independent coil radial/height modulation breaks perfect ring repetition. No threshold relaxation. Existing scoped 108/54-frame multi route, no master rerender or new QA. Visual readability/impact/full video remain pending. No Blender, video stacking, gameplay or main merge.


## R8.2 — organic open-coil composition
Exact R8.1 CI 50971066863 / 68f96526 / artifact 17509754068 reviewed at 12 actual video samples: 108 RGBA/54 emission, 18 strong concurrent, 4 view classes, 20.0168° max approach gap, .474s spawn window, 46.027px minimum peak head separation, 0 head contact error, 2.98e-6 maximum segment error, no browser/page errors. Technical spatial contract PASS, visual LOCK withheld: bodies form three concentric rings before release and remain crowded after contact. R8.2 replaces only prehistory knots 0–7 with six actor-local open S/hook/vertical shapes and varied tilt; preserves the accepted incoming knots 8–15, all 18 azimuths, three tiers, timing, exact shared contact and four arrival views, R5 source GLB and R7 optics. Introduce three uniform actor scales for depth hierarchy (1.04/.78/.88), slightly wider fixed frustum to fit open trailing bodies, earlier body/wake dissolve after contact, unchanged independent impact stack. Existing capture records actual scales and active bounds; retain all prior gates, no extra QA or master render. One 108/54-frame candidate batch. Visual acceptance pending actual frames; no gameplay, Blender, video stacking or main merge.


## R8.3 — AAA dragon lighting reconstruction (owner A)
Exact R8.2 CI 50973048150 / 5f50b4e7 / artifact 17512415590 is available; prior visual comparison identifies thin high-frequency light threads and narrow bloom, not a motion blocker to reopen. Preserve the R5 GLB, single-cast shader path and all R8.2 curve/actor/timing/contact geometry. Multi-only optical reconstruction: low-frequency energy body and advected flame, reduced thread and fine ribbon dominance, real half-float emission buffer, four-scale filtered bloom pyramid, resolved byte emission for existing PNG diagnostics, bounded gold shoulder; expand independent drifting dust and soft head/body haze; stronger contact flash/pool/shock/dust with existing cracks/debris. Separate actual 3D stone lookdev scene uses moving point lights and a shared contact light, stage rendered from same cached cast targets in WebGL and encoded from stage frames; no old MP4, no reference pixels, no stage in RGBA exports, no native terrain or occlusion approval. Keep existing 108/54 sequence and spatial gates, no extra creature render or new Studio. New optical coefficients are visual candidates, not gameplay stats or owner-approved art. Actual video/visual comparison and alpha readability pending. No Blender, gameplay, main merge.


## R8.4 — optical master refinement (owner B)
Exact R8.3 CI 50977637871 / 28dc9dc5 / artifact 17513192220 (44744716 bytes) decoded and reviewed at eight actual video frames: 108 RGBA/54 emission, 18 strong simultaneous, four views, 53.986px peak minimum head separation, no browser/page errors. Genuine half-float optics and lit stage improved warm color, but bright overlapping bodies and weak head-versus-body hierarchy remain. R8.4 changes only multi optical shader and halo weights: source skin-weight Head/Neck mask (nonempty gate, per-geometry shared attribute, no source GLB write), localized crown detail, reduced body coverage and hairline, preserve amber flame and broad energy veil, attenuate mid/wide glow in high coverage overlap, unchanged HDR pipeline and stage. Keep all 18 actor paths/scales/timing, skeleton, impact geometry, particles and game locks; single master unchanged. Same 108/54 scoped capture, no master rerender, no new Harness. New optical coefficients are candidate art, not approval. Require actual visual review before LOCK.


## R9 — smooth motion & breakthrough lighting (owner request)
Exact R8.4 CI 50995598625 / 2eeda0b4 / artifact 17520559381: actual 108 RGBA/54 emission and six video samples inspected; 18 actors, 4.5s, zero browser/page errors. Owner accepts broad look direction but reports jerky flight and uneven rhythm. Source diagnosis: independent smoothsteps stop head arc speed at every gather/release/contact boundary; fixed-side bone projection can flip near parallel; wide chord search can select wrong branch in a coil; source secondary clip modulo and particle respawn/impact light can introduce pops. R9 keeps R8.2 18 paths, exact contact and timing, R5 GLB and all locks. Multi-only monotone Hermite clock (continuous interior velocity, no arc overshoot), cached parallel transported side frames, nearest backward chord crossing, continuous clamped secondary clip time, transported ribbon frame, softened particle birth/light onset and slower energy flow. Preserve anatomy-weighted R8.4 transparency and optical layers; slightly rebalance body veil versus crowded HDR. Real 48fps 216-frame stage video, no interpolated frames; export original 108 RGBA/54 emission at 24/12fps from the same render loop. Existing spatial gates retained, per-frame motion diagnostics for arc reversal/segment error and head speed/acceleration and bone rotation step; actual visual acceptance separate. No master rerender, new Studio, Blender, gameplay or main merge. Candidate coefficients and timings, not approved art.

## R9.1 — owner R8.5 AAA motion & lighting / 60 FPS
Inherit R9 at e8e76279 (CI 50998093003 observed in progress; no acceptance asserted). Do not revert its transported side frames, nearest chord solver, particle envelopes or R8.4 anatomical HDR. Refine the cached arc clock to monotone quintic Bezier segments with matched velocity and zero acceleration at adjoining knots (C2 in arc distance; spatial curvature acceleration not claimed C2). Preserve exact contact time/position and paths; small deterministic gather/release and optical flow offsets per actor. Slightly reduce high-coverage mid/wide bloom and body hairline, retain amber veil and head crown. Render actual 270 distinct 60 FPS stage poses over 4.5s; preserve exact 108 RGBA/54 emission at 24/12 FPS using the union of 60/24 Hz sample times (120 Hz grid, 324 distinct poses total; common samples reused). No video interpolation. ffprobe asserts encoded size, rate and decoded frame count. Existing multi-cast workflow and spatial/segment/browser gates, exact R5 hash, no master rerender or unrelated QA. Candidate only until actual motion and beauty review; Three.js offline output, not Godot/native/gameplay. No Blender, new Studio, gameplay, Save or main merge.
