# R2 monster art generation log

These are concise summaries of the four ImageGen requests from the recovered execution. The original request payloads were not retained in this workspace; these entries are **not verbatim prompts**. Provider model version and cost were not reported.

All four owner-provided references in `source_art/monsters/references/` were supplied as visual references. Hắc Giác Yêu Viên and Huyền Lân Xà were the primary art direction. The request was for premium Guofeng ink-wash, semi-chibi painted monster art with clear silhouettes, controlled brush texture, believable anatomy, and transparent RGBA output. No pixel art, vector art, rigging, or gameplay mechanics were requested.

## Calls

1. **Four-master concept sheet.** Create distinct masters for Nham Giáp Thú (earth-plated quadruped), U Hồn (nether spirit), Huyết Lang Đầu Đàn (fire wolf leader), and Hắc Lang Vương (nether wolf boss). Preserve the different species silhouettes; avoid copying a reference creature. The first result had an opaque checkerboard background and was rejected after alpha inspection (`da12d76f…`).
2. **Alpha correction.** Edit the four-master sheet to remove the opaque checkerboard and preserve only transparent RGBA around the painted creatures. Retained as `monster_masters_r2.png`.
3. **Boss edge correction.** Create Hắc Lang Vương as a standalone transparent master because the first sheet crop touched the right edge. Retained as `masters/hac_lang_vuong_master.png`; alpha cleanup was applied after inspection.
4. **Animation sheet.** Using the four masters as style and identity references, create a two-direction SE/NE, five-action frame sheet for idle, run, attack, hit, and die. Keep species identity and proportions consistent, with attack anticipation/contact/recovery poses and grounded death poses. Retained as `animation_sheet_r2.png`.

## Processing

`build_animation_grid.py` extracts the configured 16×10 layout, thresholds low-alpha haze, removes isolated transparent-color fringe, fits all cels for one species with a shared uniform scale into 90×90 pixels, and bottom-anchors them to the shared pivot. The cache key includes the source sheet hash, config hash, and pipeline version. Exact duplicate cels are omitted from the authored count. `finalize_batch.py` packs the cels and records the lossless runtime atlas and contact sheet.

All four species remain candidates. No spawn, behavior, loot, status, combat, or save data was changed.
