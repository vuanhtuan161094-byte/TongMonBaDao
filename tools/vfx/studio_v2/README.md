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
