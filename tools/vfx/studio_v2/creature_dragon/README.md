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
- Fixed orthographic isometric camera (45° azimuth, 31.3° elevation); camera does not rotate between directions.
- The dragon's local +Z axis follows an actual world-space Catmull–Rom cast spline. Eight headings cover the full 360°.
- Spectral MeshStandardMaterial clones retain source base-color and normal maps, roughness/metalness and alpha behavior. A small shader extension adds animated gold flow and view-dependent rim emission.
- Independent body/core ribbons follow the Spine1–5, Neck1–4 and Tail1–7 bone chains. Particle wake anchors to the same animated chains.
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
- one 1280×720 H.264 review video at 30 FPS;
- eight 512×512 world-space direction sequences, 72 RGBA frames per direction at 12 FPS;
- a matching emission-mask sequence;
- two direction/time contact sheets and a machine-readable manifest;
- an editable source ZIP with the exact GLB and attribution.

## Status semantics

This is a **native Three.js offline render candidate**. It is not Godot-native acceptance, Web game integration, final production sprite approval, or permission to activate VFX/PvE. Godot transfer still requires checking alpha, emission interpretation, native 1× readability, actor/terrain occlusion, directional mapping, memory, and performance under the existing Art-First V4 gates.
