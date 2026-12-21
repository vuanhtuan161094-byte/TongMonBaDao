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
