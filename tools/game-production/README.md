# Shared game production toolkit v1
Install on Ubuntu runner or supported Linux workspace; no desktop installation for owner. Active engine target: Godot 4.8 stable; existing approved source artifacts stay unchanged. Runner installation is ephemeral.
```bash
bash tools/game-production/install.sh core  # Python/Pillow/OpenCV/rectpack, Playwright Chromium, FFmpeg, image tools
bash tools/game-production/install.sh art   # adds Tiled, Blender, Inkscape, Xvfb
bash tools/game-production/install.sh all   # adds isolated Phaser/PixiJS research packages
PY="${GAME_TOOLCHAIN_HOME:-$HOME/.cache/game-production-v2}/venv/bin/python"
"$PY" tools/game-production/assets.py inventory assets /tmp/inventory.json
"$PY" tools/game-production/assets.py contact assets /tmp/contact.png
"$PY" tools/game-production/assets.py crop input.png /tmp/cropped.png
"$PY" tools/game-production/assets.py split sheet.png /tmp/frames --cols 4 --rows 6
"$PY" tools/game-production/assets.py atlas /tmp/frames /tmp/atlas --size 2048 --padding 2
"$PY" tools/game-production/assets.py gif /tmp/frames /tmp/preview.gif --fps 12
"$PY" tools/game-production/assets.py webp input.png /tmp/lossless.webp
QT_QPA_PLATFORM=offscreen tiled --export-map json map.tmx /tmp/map.json
blender -b scene.blend -P render_sprites.py
```
Additional installed utilities: ImageMagick, libvips, cwebp, pngquant, optipng, jq, ripgrep, Inkscape. Use the current Godot 4.8 pin and canonical Web build; no engine replacement. Python atlas packing substitutes for paid TexturePacker. LibreSprite (https://github.com/LibreSprite/LibreSprite) is optional future evaluation, not installed. ImageGen is external to CI. No unreviewed external scripts or unlicensed distribution.
Use layers for ground, detail, objects, collision, spawn, occlusion when relevant. Atlas retains original size and rect, no rotation; crop saves offset. Never guess pivot or timing. Tool smoke uses synthetic images, verifies installation only, and is not gameplay evidence. Apt versions are recorded, not pinned; Python and research npm packages pinned. Dedicated workflow runs only when its own toolkit changes or manual dispatch is available; never install full suite per normal commit.

## Bounded symbol retrieval and real-source natural terrain
Use the existing context router, not an additional agent:
```bash
python tools/luna/tmb_context.py --symbol-file godot/src/presentation/p3/sect_isometric_world_v1.gd --symbol _pve_golden_ground_weights --symbol _pve_material_uvs --references --max-chars 12000
```
Exact committed HEAD, 1–8 names; lexical GDScript definitions and possible references, not semantic LSP resolution. Omitted body or limited candidate scan is explicit. Inspect exact source before writes. Aider RepoMap, Serena and Repomix inform the method; no external agent, model API or code dependency is installed.
```bash
# Offline source prep; Python with numpy, Pillow, scipy (FFT/DCT); measured scipy 1.17.0.
python tools/art/pxt08_terrain_r3/tools/natural_terrain.py --at07 /path/to/extracted/AT07 --at08 /path/to/AT08_MASTER.png --out /tmp/natural-terrain
python tools/art/pxt08_terrain_r3/tools/chunk_bake.py --source /tmp/natural-terrain/NG02_quilt.png --variance-cap --preserve-direction --out /tmp/natural-terrain-chunks
```
Use the actual source archive linked in the existing art direction, not screenshots or scenic AI concepts. Preserve directional transition axes. Existing PXT08 defaults stay unchanged. This is source preparation, not live activation or a new studio. No batch of new CI workflows.

## 2026-12-24 — stable production environment upgrade
- Godot 4.8 stable, pinned official editor and Web templates; canonical Compatibility Web remains authoritative.
- New isolated toolkit v2: Python 3.15.3 (CI), Node 26.15.1 LTS, Pillow 13.0.0, NumPy 2.5.5, OpenCV 5.1.0.95, Playwright 1.66.1, official Blender 5.3.0 with upstream checksum. Installation and compatibility validation are pending actual CI execution; no old cache reuse.
- Effekseer editor target 1.80.8; installed Godot extension must be validated against 4.8 and Web before replacement. Keep existing accepted assets and renderer versions for exact historical reproduction.
- Research-only Phaser/PixiJS and historical workflow tool pins remain unchanged until scoped validation; do not treat a new package version as visual acceptance.

## 2026-12-25 — Blender 5.3.1 candidate
See [Blender skill transfer](BLENDER_SKILL_TRANSFER.md) for the eight pinned source packs and per-Factory routes. Shared art/all installer now targets 5.3.1 via blender-install.sh; set TMB_BLENDER_VERSION to an exact earlier release for reproducibility in an isolated toolchain root. The executable link changes only after official SHA-256, exact version and background bpy pass. One explicitly tagged existing toolchain workflow performs candidate render and archive recovery. Native result remains OPEN until run evidence is inspected; no new runtime, asset conversion or gameplay authorization.

Blender 5.3.1 local activation verified: see [shared transfer receipt](BLENDER_SKILL_TRANSFER.md#2026-12-25--blender-531-local-activation-01). Four actual upstream scripts in blender-reviewed/ are available for scoped derivative production; other packs remain candidates.
