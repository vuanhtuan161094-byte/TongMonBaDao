# JX reference registry — 2026-12-24 ICT
Owner request: research JX ecosystem thoroughly and retain references across chats. Reference-only; not a gameplay queue, art approval, asset import, license clearance or permission to merge. Preserve existing Asset Factory, Character Studio, VFX harness and World Factory.

## Pinned primary sources
- S01 https://github.com/huynq55-v3/jxonline-rust/tree/54c655d49d54796ba74f475a97c8f89cfc5b0d6c — public; README states MIT (license metadata not returned); 81 forks observed. Rust/Bevy remake, SHXT 2006 and Bạch Kim 6.0 references. Read README, DATA, SPR decoder, NPC resources, missile and export code. Do not treat reverse-engineered original files as MIT.
- S02 https://github.com/huynq55-v3/jxonline-data/tree/df82d71e5ce0a507725b8798f3d4f9fd56ff08b7 — public, no license verified, GitHub size 1,031,054 KB; recursive tree truncated, at least 56,234 blobs. Root client/server and .github/workflows/zip-data.yml verified. Client includes spr/npcres, spr/skill (29 folders), settings/npcres (62 entries), maps, music, sound, UI, tiles. Data is proprietary-origin reference; no wholesale import/distribution.
- S03 https://github.com/tranviethaidn/jx3d — README verified: fan-made noncommercial Ba Lăng Huyện, Three.js/TS procedural geometry/materials/NPC, WebGPU/WebGL2, 35 NPC with routines, weather, quality modes. Live https://tranviethaidn.github.io/jx3d/. This is NOT official JX3 or an original 3D game asset library. Existing project research: [architecture](../../tools/art/original_world_factory/JX3D_ARCHITECTURAL_ASSET_RESEARCH.md), [environment](../../tools/art/original_world_factory/JX3D_ENVIRONMENT_LIBRARY.md), [spatial](../../tools/art/original_world_factory/JX3D_SPATIAL_COMPOSITION.md).

## Related repositories (metadata verified unless marked otherwise)
Priority S = immediate technical study; A = supporting; B = secondary. License shown is repo metadata, not asset rights. Unspecified means not verified, not public domain.
| ID | Repository | Priority | Reference purpose | License |
|---|---|---|---|---|
| S04 | https://github.com/mapic91/MpcAsfTool | S | MPC/ASF/SPR frame decode/export, offsets, interval, direction, shadow; header source inspected | Unspecified |
| S05 | https://github.com/TrdHuy/ArtWiz | S | SPR/PAK editor, .NET implementation, SPRNetToolTest; dev branch tree inspected | Unspecified |
| S06 | https://github.com/mapic91/MapTool | A | Map editor, MPC/ASF decoders, NPC/object and TMX tooling; root verified | Unspecified |
| S07 | https://github.com/Upwinded/JXQY-all-in-one | S | Single-player JX2/Yueying/New JX C++ runtime and content editor (not JX Online 2); README verified | GPL-3.0 |
| S08 | https://github.com/Upwinded/jxqy2-assets | A | Related single-player data; GitHub size 1,087,869 KB, actual files not audited | Unspecified |
| S09 | https://github.com/mapic91/JxqyHD | A | Moonlight Legend HD reference | Unspecified |
| S10 | https://github.com/jxoffline/jxtools | S | JX development/maintenance tools | MIT |
| S11 | https://github.com/jxoffline/wiki-beta | A | JX documentation | MIT |
| S12 | https://github.com/2CongLC/Jx1 | A | PAK tooling upstream | GPL-3.0 |
| S13 | https://github.com/trananh1992/Jx1-unpack-pak | A | PAK tooling fork of S12; avoid duplicate implementations | GPL-3.0 |
| S14 | https://github.com/tuanminhnc/jx1m | A | Unity mobile JX1 reference | MIT |
| S15 | https://github.com/vunhutha/jx1linux | A | JX1 Linux Lua/config reference | GPL-3.0 |
| S16 | https://github.com/phucnb/JXLinux-8.1.11 | A | Fork of S15, scripts/settings | GPL-3.0 |
| S17 | https://github.com/congdantoancau14/Jx2-2014-Mod-TQDC | A | JX Online 2 mod, skill/config reference candidate | Unspecified |
| S18 | https://github.com/jx3pak/PakV4-Extract | A | JX3 V4 container version research (classic/remaster per README); no protection bypass or use without authorization | Unspecified |
| S19 | https://github.com/jx3pak/PakV5-Extract | A | JX3 V5 container format candidate; metadata only; same rights constraints | Unspecified |
| S20 | https://github.com/moeheart/jx3bla | A | JX3 battle log analysis, timeline/buff/boss design | Unspecified |
| S21 | https://github.com/j3pz/Acacia | B | JX3 combat rotation simulation | MIT |
| S22 | https://github.com/JX3BOX/jx3box-facedat | B | Face/body parameter parsing/display/export, not rig/animation | Unspecified |

## Web references
- W01 https://admin.jxdocs.com/projects/resource-monitor — VLTK/Kiem The skill preview, cast/missile layering, frame/direction/path study.
- W02 https://admin.jxdocs.com/resource-monitor — live monitor; https://admin.jxdocs.com/resource-monitor/jx2 — JX2 route.
- W03 https://jxdocs.com/ — Lua/skill/NPC/settings/tools documentation; some tools paid, not assumed free.
- W04 https://jx3.xoyo.com/show-4999-1-1.html — official JX3 animation editor changelog (FBX, NPC preview, HD/SD, materials).
- W05 https://jx3.xoyo.com/show-4976-3323-1.html — official editor resource/actor/bone/attachment interface.
- W06 https://jx3.xoyo.com/show-4976-3330-1.html — official editor image sequence/GIF output.
- W07 https://jx3.xoyo.com/show-4976-3337-1.html — official actor properties, bone keyframes, camera.
- W08 https://sceneeditor.jx3.xoyo.com/partials/readme.html — official scene editor documentation; inspect terms and permitted UGC workflow before downloading/exporting. This is not a blanket commercial asset license.
- W09 https://jxdocs.com/v/201/kiem-the-china-tai-nguyen-game-vo-tan-cho-jx — Kiếm Thế research links.
- W10 https://jxdocs.com/v/54/huong-dan-su-dung-jxsprviewer — SPR viewer guide.

## Transfer plan (research only)
1. Character: S01 crates/jx-spr/src/lib.rs has 32-byte header, RGB palette, alpha runs, tight RGBA, signed frame offsets, directions/interval, ref_spot and foot. bins/client/src/npcres.rs maps male/female, part/equip/action, left/right weapon, shadow, weapon action and 8-direction back-to-front layer order. S02 settings/npcres contains corresponding table filenames, including player action/shadow, body, hands, weapon and render-order tables. Compare against existing per-frame socket contract; do not add runtime rig or reintroduce retired 2D masters. Foot heuristic is not a skeletal socket.
2. VFX: S01 bins/client/src/server_missile.rs has event-driven missile lifecycle, fly/collision/vanish, straight/rollback/follow/parabolic motion and one-shot frame scheduling. DATA documents Skills.txt 715 rows and Missles.txt 272 rows, 194 skill Lua files; S02 skill folder includes school names. Use W01/W02 and existing tools/jx_vfx_godot_library for visual analysis, not direct commercial art copying. Research task notes on Đường Môn, Ngũ Độc, Võ Đang, Thiên Nhẫn, Nga My, etc.
3. Map: S03 for procedural spatial composition, NPC routines/weather; S01 world.rs, jx-data obstacle/tab/ini and map references; S06 for editor structure, S07 for content pipeline. Existing World Factory and FL02 remain authority.
4. 3D: W04–W08 are highest-value verified official editor references for rig/animation, actor resources, attachment and frame rendering. S18/S19 are format research, not a verified model/rig library. S03 is unrelated to official JX3 skeletal asset extraction. Compare against Blender/Character Studio existing rig and animation sources; no new Studio.
5. Governance: pin exact upstream commit and license before code reuse; test against authorized fixtures, preserve notices, review GPL obligations before combining with project. Treat all third-party artwork, models, scripts, audio, original data and decompiled files as separately rights-restricted until clearance. No bulk asset acquisition or unauthorized redistribution. Prefer original or commercially licensed art and movement reconstruction.

Evidence level: GitHub metadata and selected source/static reads only; no upstream builds/tests, no binary downloads, no visual/runtime PASS. Fork list endpoint unavailable; count 81 verified but individual forks not audited. Earlier five repo references recovered from historical blueprint and verified above; no exhaustive claim.
