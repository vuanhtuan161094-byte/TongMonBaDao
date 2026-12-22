# TMB VFX Studio V2 — first production slice (S1/S2/S3)
Authoring only; reuse existing Factory and MapBattle receipt capture, never enable PvE.
- Open editor.html locally; load pilot.json and the existing RGBA atlas from materials.json. Edit cel order, phase FPS, screen width, anchors and draw layer. Export a project JSON.
- Install Pillow, run `python tools/vfx/studio_v2/studio.py --project path/to/project.json --out /tmp/studio-proof` from repo root. The compiler verifies source SHA and canonical effect/shape/target cap, copies actual cels without resampling, exports Factory candidate, atlas, provenance and dark/light source review.
- The first material library contains one actual source family. The 24 source samples are **12 existing authored poses + 12 derived transition samples**, not 24 newly illustrated frames. Candidate phase mapping is a proposed revision; owner/runtime art remains pending. The original registry currently maps only cells 0–11; the pilot maps 0–23, subject to actual receipt windows.
- Existing capture scene is reused in CI. Staging modifies only the disposable checkout's registry to contain the candidate; never use --stage-disposable-ci on a real working copy. The source registry and art remain unchanged in Git. No new game, viewer route, combat rules, saves, rig or merge.
- Source preview and compile are not native evidence or art acceptance. Exact SHA native capture, G3.5/3.6/3.7 and owner review are separate. The editor currently handles sequential phase tracks, not arbitrary overlapping material tracks, motion curves or ADD-layer composition. Material library expansion and new illustrated masters remain separate art work.
- Rollback: revert this isolated authoring commit; no migration or game asset replacement needed.

## R2 material and motion
Run studio.py without staging, then compose.py --out <same directory> --motion motion.json. It retains atlas_base.png and exports derived halo/trail/hero layers, composed atlas, comparison and hashes. The bright core is baked, not native additive. Factory opt-in studio_motion interpolates transform/opacity keys and fits source frames to actual phase windows; release remains receipt-gated and area contact draws once at a real accepted target. Existing 91 registry entries and gameplay remain unchanged. New illustrated master, independent native ADD/MIX tracks and final PvE acceptance are not delivered. R2 requires exact-SHA CI and visual review. Rollback reverts this commit.

## Pixel Fantasy production entry (2026-12-02)
Run `python tools/vfx/studio_v2/pixel_fantasy.py --school sword --out /tmp/pixel-sword` or `--skill <id>` for a canonical design brief. `--source <RGBA.png> --grid C R` inspects actual new source; no art approval. Read the atlas and new AGENTS owner update. R2 legacy compositor is not a new pixel-art generator. New native pixel renderer/atlas integration follows G3 review.

## Owner transfer 2026-12-02 — Spirit Pixel VFX (Tu Tiên Nhàn Rỗi D-R6)
Source-first master intake, ported from the successful TND D-R6 lab route, is now available in this directory. Use it **before** registering new source art:
```bash
python tools/vfx/studio_v2/pixel_fantasy.py --skill <canonical-id> --out /tmp/tmb-vfx-brief
python tools/vfx/studio_v2/import_master.py --source /path/master.png --out /tmp/tmb-master --name hero --size 192 128 --anchor <source-x> <source-y> --origin imagegen --provenance "<generation reference>"
# Optional --emissive /path/aligned-core.png; use actual source dimensions and reviewed anchor.
```
The helper imports actual source pixels, records SHA/anchor, outputs transparent normalized PNG and dark/light review. Pixel default is NEAREST. It does not generate poses, register a new material, or bake arbitrary new skills into the existing fixed pilot automatically. For authored pose atlases use pixel_fantasy.py --source --grid and existing G3 review. Existing studio.py/compose.py and pinned receipt CI remain unchanged. See [transfer contract](../../../docs/operations/TMB_VFX_SPIRIT_PIXEL_TRANSFER_20261202.md); no new pipeline or release permission.

## Imperial motion/material review (owner request 2026-12-07)
See [Imperial review module](imperial/README.md) and [exact Git inventory](imperial/AUDIT_20261207.json). Six procedural motion/material studies, offline EGL GLSL and editable OBJ source; no Blender/Godot proof, no new Studio, no registration or activation, G3 and owner gates remain pending. Preserve all original source and G8/PvE HOLD.


## Owner correction — 2026-12-07 ICT: TMB is a 2D game, not a 3D game
The existing project art authority in AGENTS.md is controlling: retain the 24 original AS-CHAR 2D frame-by-frame sets, Guofeng/Shuimo monster direction, illustrated equipment, and Spirit Pixel Fantasy source-first VFX. MAP01 V4 uses World T4 / Total Living Blender-derived 2D architectural sprites; that does NOT authorize a 3D character, 3D weapon or 3D combat art direction. Keep Godot 2D and the existing isometric projection, 1280×720 native game scale. Do not turn the whole game into pixel art or recolor/re-render approved assets automatically.

The Imperial R2/R3 Blender work is an isolated offline authoring experiment, NOT the visual target or approved replacement. CI #264 may finish without cancellation; preserve its evidence, but do not promote based on cinematic closeups or standalone 3D renders. No new Blender sculpting or new 3D production track for skills. Use Blender only when its offline rendered output genuinely improves compatible 2D sprites; use authored transparent RGBA poses and animated textures, layered 2D shader/energy ribbons and disciplined choreography first. Preserve the reviewed original sword_05_24f atlas and the existing illustrated Jian candidate; do not confuse held physical Jian art with summoned luminous swords. New spectral blades should read as painted/pixel-fantasy light silhouettes with restrained hot core, colored body and soft halo, not shiny metallic props or geometric blocks.

For Vạn Kiếm Quy Tông: compare the original source atlas and the actual sword Factory native contact sheet at game scale. Retain charge, eight symmetric spiritual sword directions, inward diamond convergence, one clear hit and clean fade; establish 2D anchor, layer, screen footprint, actor readability and exact receipt timing before more effects. Do not add a damage event for each sword. Canonical cast 1.1 s, cap 3, existing world timing and real receipt contract unchanged. Authoring candidates only; preserve approved original frames and exact bytes. Review 2D source at 1x before native G3.5/3.6/3.7, compare bright/dark and actor occlusion using the existing Factory runner, not a standalone cinema camera. Existing VFX HOLD and owner art gate remain.

Evidence reviewed: existing sword Factory native contact sheet godot/labs/combat_lab/sword_factory_batch1_20261125/review/native/sword_batch1_contact_sheet_1280x720.png (blob 4375cb43ee368b5620322a18978abde3ed08affb); illustrated Jian candidate godot/assets/p3/baked_candidates/aschar48/AS48_KIEMTU_JIAN_CANDIDATE.png (blob 134101c95d4cd9a4b8261400d9f64889ed2d7942); AGENTS art direction 01–02 Dec; CURRENT_CHECKPOINT MAP01 World T4 / Total Living authority. Native sheet is lab evidence, not whole-game visual acceptance. No art PASS claimed. No runtime, registry, gameplay, Save, EXP/Core/Boss, branch, workflow or main changes.

## TOTAL 2D ART DIRECTION — source-first continuation
[2D visual audit and art bible](../../../docs/art/TOTAL_2D_ART_DIRECTION.md) · [Vạn Kiếm Quy Tông source-derived 2D review](imperial/spirit_2d/README.md). Isolated authoring only; keep old original source and all gates. Blender R3 experimental output is not production visual standard.

## Owner-endorsed projectile material / camera contract (07 Dec)
[2D material and projection standard](MATERIAL_AND_PROJECTION_STANDARD.md). Preserve the exact offline review ZIPs; no runtime acceptance or skill binding. Ground-plane 25:13 projection and real receipt path are authoritative; distinguish path from internal energy motion.


## Owner-authorized Creature VFX source-to-2D pilot (2026-12-21)

The 2026-12-07 2D-game restriction remains in force for the game runtime and all ordinary character/weapon production. The owner has separately authorized one isolated **Three.js offline Creature VFX** experiment in this existing Studio. It uses the pinned Eastern Dragon GLB as an animation/material source and transfers only 2D RGBA frames plus separate emission masks to Godot. This is not a 3D game runtime or a general reopening of 3D production.

- Implementation and reproducible capture: [creature_dragon/README.md](creature_dragon/README.md).
- Three.js 0.170.0, fixed isometric camera, source AnimationMixer, bone-driven spine/neck/tail ribbons, particle wake, separate emission pass and eight fixed-camera world headings.
- Exact source hash and CC BY 4.0 attribution are mandatory. The previous Blender/NumPy failure is not the renderer for this experiment; do not replace Three.js with another Blender audition.
- Native Godot/Web and owner art gates remain separate. No gameplay, Save, VFX/PvE HOLD or engine changes.


## F10 craft transfer — 2026-12-22 (isolated source candidate)

Owner authorizes A — VFX STUDIO TECHNICAL OVERHAUL from 3e1a05d7, live PR72. Existing Harness routed coordinator + VFX Art Director and executed existing pure routing selfTest (59 checks); active P0–P6 / JX craft contract read. No new Studio or new QA. The executable source extension [apply_f10_craft.py](craft/apply_f10_craft.py) and [craft_material.hpp](craft/craft_material.hpp) adapts the original user-supplied F10 C++ rain renderer (F10-LinhKiem.zip SHA256 2e994cc41b497d225ae9d88fd0cf1506bb1a4ad2b5baa3ea15d0e34ee82fa8aa), not the rejected F19 cylinder. Exact ZIP checksum, CRC and patch anchors verified; original source retained, derived source in fresh output directory. This is an opt-in craft path within existing Studio V2, not a rewrite of legacy compose.py or default renderer. Source master assets remain separate in Library. See [actual render receipt](craft/manifest.json).

```sh
python tools/vfx/studio_v2/craft/apply_f10_craft.py --archive /path/F10-LinhKiem.zip --out /tmp/f10-craft
cd /tmp/f10-craft
g++ -O3 -ffast-math -march=native -std=c++17 rain.cpp -o rain_craft
./rain_craft $(seq 0 2 442) | ffmpeg -y -v error -f rawvideo -pix_fmt rgb24 -r 30 -s 1280x720 -i - -c:v libx264 -crf 17 -pix_fmt yuv420p silent.mp4
python rain.py
ffmpeg -y -v error -i silent.mp4 -i flower.wav -c:v copy -c:a aac -b:a 192k -movflags +faststart F10_After.mp4
```

Actual result: both original and modified C++ rendered 222 frames at 1280x720/30fps (7.4s; source clock 60Hz, alternate samples), identical original camera, paths, timing and soundtrack. Original plus revised energy body/independent emission computation, history-based tapered textured ribbon with longitudinal flow and coverage/edge/core masks, phase-dependent sigil/node lighting, ground-bound expanding pressure/fracture/local illumination, selective FX-only bloom. Source and mask sampled from actual original asset pack. Before/after visual inspection at 1.60, 2.40, 4.43, 5.05s: new impact less blown out and clearer formation, but blue flight is dimmer/thinner in places and pressure ring still subtle. This is a bounded technical proof, NOT approved art, whole-studio completion, independent alpha/emission atlas export, 3D ribbon mesh, actual Golden Map/actor or native Web. Current original perspective source camera deliberately unchanged for A/B; do not claim current game projection. No performance improvement claimed. No game assets, gameplay, VFX HOLD, CI or main changes. Reuse this module for future authorized source work; next extend actual F19 hero and authored motion and then true RGBA/emission export in existing path, not another methodology review.


## F19 Dưỡng Kiếm Hạp R2 — source candidate (2026-12-22 ICT)

Owner selected F19 PREMIUM RECONSTRUCTION from c35238f6 after authorizing module work; active Harness / VFX Art Director P0–P6 route checked (59 existing routing checks, not art acceptance). [Source/reproduction](craft/f19/README.md), [render receipt](craft/f19/manifest.json). The old rejected lathed cylinder was not reused. Four independent original hand-authored 2D SVG/512×768 RGBA master parts (spine, two hinged doors, central clasp) are stored under source_art/vfx/sword_bc01_art_production/f19_r2/master. Master is a relief-styled elongated dark jade/gold case, not a 3D sculpt or acquired source. Pinned F10-LinhKiem artwork is reused without republishing the original pack. The existing c35238f6 craft header remains byte-identical: the F19 adapter derives its actual blade material and history ribbon with separate linear body coverage and emission. Uses actual source seal/atlas masks, five element paths from slots, finite group contacts, source-textured pressure/impact, fracture, independent particles and harmless return; no new hit rights. Actual H264/AAC render 270 frames, 1280×720/30fps, 9s, decoded successfully. Six actual straight RGBA + linear RGB16 emission pairs exported, last frame both zero; all-frame option added after render and not executed. Fixed Godot 50:26 cell basis at 1.15 preview zoom on previously captured Golden R01 image, not fresh Godot/actor execution. Timing is the selected visual storyboard only, not tuning approval. Bright-background trail and part of seal remain relatively faint; terminal impulse/asset quality pending owner review. No generic module completion or native claim. No gameplay, Save, VFX/PvE HOLD, registry, CI, main, new Studio or checklist changes. Preserve other parallel work and all locked masters.


## F19 R3 — Ethereal Celestial Sword Hap (2026-12-22 ICT, art candidate)

Owner selects R3 using three supplied sword/case reference images, long ornate silver-glass swords and gradual fan opening. Existing Harness route and P0–P6 retained (59 pure routing checks, not art acceptance). R2 and c35238f6 preserved. [Reproduction](craft/f19/r3/README.md) and [actual render manifest](craft/f19/r3/manifest.json). New original ten authored SVG/straight RGBA long-sword profiles, four articulated translucent shell/hinge masters; 20 visible instances (two per profile), five visual groups of four. Reference images not copied into masters. Gradual fan deployment, directional acceleration, history ribbons, stronger bright-ground contrast; five group contacts and one terminal preserved as visual storyboard, no additional attack rights. Actual 636-frame 1280x720 60fps H264/AAC render 10.6s, decoded frame count verified; six independent RGBA/RGB16 emission sample pairs, last pair zero. Reused exact pinned source atlases and previous Golden R01 background (50:26 basis, preview zoom 1.15). No full sequence layer export, actual actor, live Godot or final art acceptance. Not 20 unique masters or 3D asset acquisition. All visual timings provisional, not gameplay coefficients. No changes to gameplay/Save, native imports, VFX/PvE HOLD, existing renderer, main, CI or registry. R3 only candidate; retain R2 history and approved assets.
