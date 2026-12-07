# Vạn Kiếm Quy Tông — source-first Spirit 2D review
Part of Studio V2 and existing Art-First V4. Offline authoring; no registry edits, no gameplay, no art acceptance. See [2D visual audit and art bible](../../../../../docs/art/TOTAL_2D_ART_DIRECTION.md). Retain original source. Run from repository root:
```sh
python -m pip install numpy Pillow
python -W error::RuntimeWarning tools/vfx/studio_v2/imperial/spirit_2d/render_spirit_2d.py --source godot/labs/combat_lab/sword_batch6_20261124/source/sword_05_24f.png --out /tmp/van-kiem-spirit-2d
```
FFmpeg required. Use a fresh output directory. Exports source cells, separate materials, 63 RGBA frames at 1280x720 24FPS, selected phase layers, dark/light videos, GIF, contact sheets and hash manifest. Source is SHA-verified. Source-only preview positions are not native anchors or real events. Original atlas is retained, no new hand-painted master is claimed. The Godot shader is an unexecuted candidate; CPU preview material is separate. CI264 remains archived as failed experimental 3D preview; no new Blender sculpt or runtime activation. Existing G3, G3.5–G3.7, owner review, G8/PvE HOLD remain.
