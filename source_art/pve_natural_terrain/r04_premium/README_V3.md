# R04 V3 — Premium Cave Art Direction

Status: OFFLINE CANDIDATE; no native visual lock. GitHub PR72 inspected at HEAD 7391428df91e75d59a18bf64712db0d126dbeb69; renderer/profile/capture blobs match original patch. Git direct DNS failed; no Godot executable.

All 6 source masters and 4 packed prop pages match original SHA256. 82 existing source assets, zero new source art. V3 has 222 distinct placements (59 mirrors), 71 local silhouette socket refinements (selected pair mean 138.33 to 46.00 projected world pixels, not exact mechanical connection), 5 hanging modules, 7 additional local wall placements and 20 ground-only decals. Four focal areas and existing central combat clearing illuminated by world-space ambient, contact shadows and crystal tint; 9 material V2 ground preserved as source. Existing camp/trail/arena anchor predicates pass. No collision/pathfinding/spawn/Save/Combat changes. Preview uses actual packed textures and 50:26 projection, approximate draw order/grade; not Godot. Remaining visual limits: open cutaway space, uneven wall joints and sparse shrine approaches.

Apply only this patch on clean current branch integration/pve-p0-playable-ui-20261103; do not apply V1/V2 first. Run python apply_r04_v3.py /path/to/TongMonBaDao (dry run) then --apply after scope review. Existing source hashes must match. No automatic commit/push. compose_r04_v3.py regenerates V3 from included V2 atlas, sprites and layout; no new art. Run existing scoped Godot capture [pve-video] [pve-atlas] [pve-map-batch] [pve-natural-r04] once after successful upload and parse. Compare R01-R03 baseline PNG hashes and three R04 actual views, only lock after visual acceptance. Source V2 ground stays outside runtime export.


## Native integration handoff — 2026-12-18

Exact V3 package: [Library TMB_R04_V3](https://chatgpt.com/library/d/6b24f6ead9688191ac3317fbe668a0f8), `R04_V3_NATIVE_INTEGRATION_PATCH.zip`, SHA256 `fffe2bfab49949b4c57be153e0d9b5624180a9b874f6921330cee7fc90866a2a`. Five exact runtime WebP binaries in Git; full PNG masters, sprites, tiles and V2 ground retained in Library rather than duplicating them in Git. Restore archive for standalone recipe execution. `apply_r04_v3.py` is historical; do not reapply on integrated branch. Native capture and visual acceptance pending.
