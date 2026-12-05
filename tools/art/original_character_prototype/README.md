# AT10 — Original Character Prototype / Jade Cultivator

## Purpose and continuity
Prototype only. This branch forks the independent original-world art branch at
`fa264640ffc20a1f7ab6e567095d08e657ab747d`. MAP01 projection inherits the
verified architecture generator at `3235d1c15b6c6c55091fd3646b8c2fd41d3b9424`.
No gameplay files, Save format, EXP, Core or Boss are changed; never merge main
as part of this art task.

## Production workflow
1. Define a 3.2-head chibi body with Z up, front -Y, ground pivot (0,0,0).
2. Create original parametric surfaces using lofted head/anatomy rings, sweeping
   elliptical meshes, layered robe panels, procedural hair and faceted sword.
   Keep Anatomy, Face, Hair, Garments, Accessories and Weapon collections
   editable. No imported model, texture, image generator or paid service.
3. Use material palettes: warm skin, black ink hair, jade green cloth, ivory
   silk, bronze and gold details. Retain readable silhouette at game size.
4. Set a single root with height scale 0.55. Reuse MAP01 orthographic camera:
   elevation asin(26/50), azimuth 45 degrees, raw PPU 50*sqrt(2). Verify
   game-pixel basis vectors (25,13) and (-25,13).
5. Save the editable rest-pose BLEND before baking. Render four rotations in
   Cycles CPU with fixed camera, transparent PNG, 576x576 review resolution.
6. Export 192x192 2x and 96x96 native game sprites by fixed-canvas downsampling.
   Never crop individual directions; the pivot must be identical.
7. Technical QA verifies alpha, image sizes, bounding boxes, scale, projection,
   SHA-256 and source file signature; review.jpg is generated from the actual
   render outputs. Technical PASS does NOT mean artistic acceptance.

## Local commands
```sh
blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python tools/art/original_character_prototype/create_character.py
python3 tools/art/original_character_prototype/verify.py
```

## CI output
`character_prototype_output/`: jade_cultivator.blend, four 576 px review PNGs,
four 192 px sprites, four 96 px sprites, review.jpg and manifest.json.
The workflow uploads the generated originals as an Actions artifact; the
repository stores the reproducible model generator and verification code.

## Visual gate (manual, based on actual rendered pixels)
- Face and eyes are readable, hair looks sculpted rather than spherical.
- Robe has a distinct cross collar, folded silhouette and believable cuffs.
- Sword is held by hand, no clipping, no ground penetration.
- All four directions preserve proportions and alignment; check at 96 px
  native and 2x. Review zoom against MAP01 art before integration.
- Reject obvious primitive-like appearance, floating ornaments, intersections,
  excessive noise or unreadable faces. Revise original geometry, not the PNG.

## Explicitly out of scope
No armature, skin weights, animation library, gameplay integration or mass
production in this static prototype. No claim of production-ready character
quality until the visual gate is reviewed. Next stage only after acceptance:
master rig, skinning, animations and a modular reusable character factory.
