# P3 — MAP / TERRAIN / ENVIRONMENT VISUAL AUTHORITY

> **Active read route (2026-12-07):** [MAP01 MASTER DESIGN LOCK](#map01--master-design-lock-2026-12-04) + latest [IMPERIAL TRUE WORLD INTEGRATION](art/IMPERIAL_TOTAL_ART_DIRECTION.md#imperial-true-world-integration--native-source-transfer-owner-07-december-2026). CI272 R1 is preserved; rejected CI281 V4 miniature substitution is not final art. Existing live layout/Save remains runtime authority until separately authorized mapping or migration.

> **AT07 historical design:** [fixed 11×7 proposal](#at07--simple-2d-fixed-footprint-lock-owner-selection-a-2026-12-05) superseded the earlier [growing hall proposal](#at07--grand-sect-footprint-lock-owner-selection-b-2026-12-05) within that historical design scope. Neither changes live 7×5 nor authorizes a new R1 occupancy geometry.

> **Progress only:** [CURRENT_CHECKPOINT](../CURRENT_CHECKPOINT.md#tmb-current-status). Old AT07 art/production sequence below is reference, not a competing queue.
## MAP01 — MASTER DESIGN LOCK (2026-12-04)

**Status: OWNER DIRECTION LOCKED / ENGINEERING BASELINE / ART AND IMPLEMENTATION PENDING.** This section is the single current decision index for the freeform Living Sect City Builder. Read it before any MAP01 work. Older sections below remain evidence/detail only where compatible; conflicting fixed-position, mandatory district, small-estate, mobile, mandatory old-art reuse and LS01 mockup instructions are superseded for MAP01. This does not alter non-MAP01 authorities. No new versioned design documents or parallel map engines.

| ID | Locked product direction |
|---|---|
| LS-L01 | One freeform sect city builder inside ONE GAME. Player chooses layout, places, rotates where supported, moves eligible buildings, creates roads and decorates. No compulsory districts, fixed grid of lots, or preset city plan. Nine categories are organizational aids only. |
| LS-L02 | Sect world target 512×512 logical cells; separate from existing PvE world. Isometric 2.5D, continuous pan/zoom, Web Desktop 1280×720. Do not change shared GRID or PvE coordinates as a shortcut. |
| LS-L03 | Huyền Mặc Tiên Hiệp: colored hand-painted ink-wash, natural scenic terrain, restrained effects, readable architecture and workers. Rebuild MAP01 environment/building art from scratch where needed; no sunk-cost mandate. Old art remains in history and live fallback until replacement acceptance. LS01 geometric layout is rejected as final art. |
| LS-L04 | True modular assets: separate terrain/material transitions, roads, scenery, buildings, ground anchors, shadows, actors and effects; no fixed painted city background or independent chunk paintings. One projection, scale, palette/material family and light direction. Seamless world-coordinate edges, cross-chunk object ownership and depth sorting. |
| LS-L05 | Construction must respect unlocked land, real costs, existing prerequisites, occupancy, footprints, reachable doors and transaction/worker ownership. Preserve building IDs, levels, invested capital, assignments and real inventory when moving. No duplicate resource grants or destructive relocation/reset. |
| LS-L06 | Eight existing professions determine work presentation: mining, forestry, herbalism, alchemy, forging, talisman, formation, logistics. Actual actions and job phases drive travel/work/carry/rest/return; no decorative NPC pretending to produce. Existing scheduler, Warehouse, receipts, clocks and economics remain authority. |
| LS-L07 | MAP01 Mini Chibi crowd separate from combat art, same real disciple IDs. Shared standardized outfit per actual occupation/activity, no per-disciple bespoke sprite demand. Far view can be a dot; near view shows shared sprite. Progression aura begins white and culminates in gold/divine gold, visually separate from outfit, no new stats or currency. |
| LS-L08 | Large population target 1,000–3,000; use culling, chunk streaming, shared atlas/batching, LOD and cached routes, bounded updates; no per-actor AStar every frame or per-actor particle emitter. Simulation continues offscreen; render budget must be measured on Web. |
| LS-L09 | Quality gate: first approve one coherent concept and modular calibration; then same real module family must compose organic, production-oriented and grand layouts without seams or scale errors. Reject poor source/animation before bulk production. No prototype inflation, no new Studio, no geometric placeholders as finished art. |
| LS-L10 | Preservation and scope: gameplay/EXP LOCK/+25/Core/Save, 24 AS-CHAR combat sets, PvE topology, monster art, combat VFX HOLD, existing UI/UX/equipment design and shared ownership remain unchanged. MAP01 art replacement is the only exception to approved-art preservation. No merge main, no new branch, no rig, no Codex Cloud, no external paid services. |

> **Current production SOP:** [LS02 Hybrid Asset Factory](#ls02--hybrid-asset-factory-owner-selected-b-2026-12-04). The older single-asset render sequence is superseded; all design locks remain.


### Owner direction — architecture exterior / interior visibility (07/12/2026)
The owner wants to be able to see real disciples working inside selected covered buildings. Preserve the CI261 exterior master and native footprint; develop two view states from one source model, not duplicate independent gameplay buildings. This is a design/asset standard for subsequent visual proof, NOT permission to activate unfinished art or alter scheduler/Save.

- **CLOSED:** full roof, front walls and architectural occluders, with the accepted exterior composition unchanged. **OPEN:** retain foundations, floor, rear walls, pillars, interior furnishings and equipment; hide roof, upper occluders and only camera-facing wall sections necessary for visibility. Do not simply erase a roof from a flattened exterior PNG. Author interior where missing, without changing the closed silhouette or rescaling the compound. Multiple storeys: show the selected valid activity floor; no invented activities or capacity on inaccessible floors.
- Blender is offline source authoring for the existing 2D/2.5D game. Use separate named collections (BASE, INTERIOR, REAR, FRONT_OCCLUDER, ROOF, SHADOW), render aligned transparent layers with the same camera, 25:13 projection, canvas, ground anchor, scale and rotation. Export correct occlusion/shadow masks; an open view must not retain the closed roof shadow. Respect the existing true-orientation and asset performance gates; no change to 3D runtime. Keep the exterior original .blend and PNG immutable as reference.
- User interaction proposal: selecting a building offers an explicit exterior/interior toggle; optional local fade is presentation only. Default closed; only the chosen building changes, no whole-map roof removal by default. Restore closed view when deselected if auto-open is enabled. Controls, transitions and persistence of a local UI preference are design details to review; no new field in canonical gameplay Save required.
- Candidate priority: Luyện Khí (forge), Luyện Đan (alchemy), Phù Lục, Trận Pháp, Kho, Dược Phòng, Đệ Tử Xá, Tu Luyện Đường, Rèn Thân Đường and Đại Điện where there is actual supported interior activity. Outdoor field/forest/mining/guidance/gate do not need roof toggles for already visible activities. Do not invent job actions or imply every named activity is implemented. Occupancy and visible workers must be derived from real existing IDs, job phase and valid work/rest/transport anchors. No decorative NPCs pretending to work, no economic/time/EXP/production changes.
- First proof: one existing workshop, closed/open at identical scale/anchor plus interior activity slots and occlusion, reviewed as source art before runtime work. Then only after explicit scoped art acceptance, extend the standard to eligible structures and validate in actual Godot/Web at near and far zoom; verify no Save, worker assignment, production, collision or navigation mutation. A technical PASS is not aesthetic acceptance.

### Imperial technical plan — design review gate (2026-12-07)
Owner approved 184x160 concept and step02 technical plan at 4ff4a4da, then authorized step03 one-workshop source-art pilot only. Coordinate technical candidate and validation in [imperial_technical_plan.json](../tools/art/original_world_factory/imperial_technical_plan.json) and [imperial_technical_validation.json](../tools/art/original_world_factory/imperial_technical_validation.json); deterministic generator alongside. Nine source compounds remain 1:1, ten plot reservations including Guidance, 16 semantic approach paths, three flat levels, four bridge reservations, 254 scenery locations. Geometry and sampled terrain checks passed; no actual interior access, runtime navigation, worker capacity, construction or world/Save changes implied. The 184x160 plan is an optional concept composition, not compulsory layout. Owner subsequently prioritized actual full masterplan top view before CLOSED/OPEN; retain CI266 pilot evidence (F04 occlusion failed) but defer all further interior work. Approved plan remains unchanged; verify native-scale actual Blender top view first. No perspective or runtime activation yet. See current checkpoint §14. Previous ImageGen illustration is non-authoritative.

### Engineering baselines — retain unless measured incompatibility requires review
- Current projection 50×26 px diamond at zoom 1 (25:13 axes); proposed 16×16 chunks (1,024 world chunks), initial unlocked area 96×96 subject to existing land authority, not a free land grant. Preserve existing coordinate/Save mapping and layout version; no implicit migration.
- LOD starting targets: 4–8 px far, 16–32 px mid, 48–64 px near; approximately ten role/outfit families; reuse compatible art only. Exact frame counts, animation directions, atlas layout, zoom thresholds, batch implementation, route caching budget and visible population cap are tunable, not owner-locked values.
- Nine category labels K01–K09: administration, cultivation, residence/health, agriculture/forestry, logistics/commerce, crafting, recruitment, mining, departure. No requirement for nine physical districts or extra buildings.
- Aura tier count, intermediate colors, mapping to existing realm/achievement, timing/intensity, palette hex, asset count, building visual upgrade tiers, exact road width, terrain seeds and scenic layout remain open until concept/calibration. No new economic travel penalty, road/decor/relocation charge, construction timer, land unlock or balancing formula inferred from art direction.

### Delivery order and stop conditions
| Gate | Required evidence before proceeding |
|---|---|
| LS02 — ART REBUILD | New coherent MAP01 art-direction concept, common style/camera/material references, modular calibration with no visible hard seams; owner visual approval before mass authoring or runtime code. |
| LS03 — MAP FOUNDATION | Sect-only 512 bounds, seamless chunks, free camera, legacy coordinate compatibility and focused technical proof; coordinate shared paths before writes. |
| LS04 — FREEFORM CONSTRUCTION | Real placement/move/road commands and valid door access, paid transaction integrity, existing building IDs/levels/ownership preserved through reload. |
| LS05 — LIVING PRODUCTION | Real eight-role job-to-view mapping, shared outfits/white-to-gold aura, path/LOD/batching without changing economy or timing. |
| LS06 — WORLD ART INTEGRATION | Complete terrain/roads/architecture/decor modules, same kit across three distinct user layouts; only approved replacement assets enter live routes. |
| LS07 — WEB ACCEPTANCE | Exact-HEAD native 1280×720 screenshots near/far, boundary crossing, placement and save/reload, real production activity, measured 100/500/1,000/3,000 population cases. Existing focused CI/capture pipeline only. |

LS02 is the next permitted scope: concept and module visual calibration only; no mass production or runtime edits before its visual gate. LS03–LS07 are sequencing labels, not independent implementations or authorization to edit shared gameplay. Existing LS01 detailed engineering notes remain compatible only under this index. Do not reopen locked decisions without a new explicit owner instruction.



Date: 2026-10-03
Status: CANONICAL MAP-ENVIRONMENT CONTRACT
Source availability: MIXED — HISTORICAL PATH PACK UNRECOVERED / OTHER SETS PRODUCTION PENDING

## 0. Phạm vi

Authority cho terrain, đường, nước, cây, đá, bridge, deco, khoảng sân và cách ghép map quanh building.

Đọc theo thứ tự:

1. `P3_PRESENTATION_MASTER.md`;
2. `P3_ART_BIBLE.md`;
3. `P3_ASSET_REGISTRY.json`;
4. `P3_SOURCE_RECOVERY_MANIFEST.md`;
5. file này.

---

# 1. Mục tiêu cảm giác

Map phải cho cảm giác **một tông môn nhỏ đang sống**, không phải một đại tiên cung để ngắm cảnh.

Bắt buộc:

- compact;
- có đường đi thật giữa building;
- đủ khoảng sân để NPC di chuyển;
- cây/đá/nước tạo cảnh nhưng không chặn gameplay readability;
- nhìn thấy khu vực làm việc, nghỉ, luyện, ra/vào;
- có độ cũ, tự nhiên, hơi hỗn độn có kiểm soát.

---

# 2. Style lock

- 2D hand-painted;
- isometric/top-down nhẹ cùng camera building family;
- pastel/thủy mặc;
- muted jade / blue-gray / stone gray;
- wood + bronze accent;
- không glossy 3D;
- không quá fantasy/cinematic;
- không biến map thành vườn cảnh trống người;
- không dùng foliage cực chi tiết gây noise mobile.

User đã chấp nhận hướng có đệ tử nhỏ đi lại giữa Dược Phòng, Kho, Chợ/khu giao dịch và Cổng Tông; cảm giác thế giới vận hành quan trọng hơn độ nguy nga.

---

# 3. Layer production canonical

Thứ tự ghép map lâu dài:

1. base terrain;
2. dirt/stone path overlay;
3. water/stream;
4. bridge/walls/gates;
5. building assets;
6. trees/rocks/vegetation;
7. props/deco;
8. actor + action bubble;
9. VFX/fog/ambient overlay rất nhẹ.

Không bake toàn bộ thành một background duy nhất nếu điều đó cản camera focus, building selection hoặc future map expansion.

---

# 4. Source inventory hiện tại

Registry hiện tách bốn nhóm:

| Asset ID | Trạng thái source | Evidence class | Nghĩa |
|---|---|---|---|
| `environment.terrain_base` | missing | S4 | design đã khóa nhưng chưa xác nhận exact approved source |
| `environment.path_grid128` | missing | S3 | từng có historical pack/atlas grid 128 nhưng exact bytes chưa phục hồi |
| `environment.water_stream` | missing | S4 | production source chưa tồn tại/canonical |
| `environment.deco_vegetation` | missing | S4 | production set chưa tồn tại/canonical |

Quy tắc:

- `path_grid128` phải ưu tiên **phục hồi trước khi regenerate**;
- terrain/water/deco là S4 nên có thể sản xuất mới sau plan + user approval;
- không được gọi S4 là “asset thất lạc”; nó đơn giản là production chưa hoàn tất.

---

# 5. Path/readability rules

- đường chính phải nối được Đại Môn -> sân trung tâm -> Đại Điện;
- đường phụ phải dẫn rõ tới khu nghỉ, Dược Phòng, Kho, Luyện Khí, Tu Luyện, Khai Khoáng;
- NPC không nên xuyên cây/nhà trong mockup presentation;
- path width phải đủ cho 1–2 actor nhỏ đọc được;
- tránh mọi building nằm sát nhau đến mức silhouette dính khối;
- vẫn giữ compactness, không tạo quảng trường quá rộng.

---

# 6. Water / cliff / mountain framing

Mountains/water dùng để tạo identity tiên hiệp nhưng không chiếm gameplay core:

- cliff/mountain ở rìa map;
- stream/water làm divider tự nhiên;
- bridge dùng nơi có giá trị điều hướng;
- waterfall/fog là accent, không phải focal point chính;
- main interactive area phải phẳng/đọc được.

---

# 7. NPC/world-life requirement

Mockup map production phải thể hiện tông môn đang vận hành:

- NPC đi giữa building;
- một số người mang kiếm/túi/thảo dược/vật tư;
- có người làm việc, nghỉ, luyện;
- bubble chỉ xuất hiện ở target/action đáng chú ý;
- không cần mọi NPC đều có label.

---

# 8. Không được tự thay đổi

- camera family;
- palette tổng;
- building footprint đã duyệt;
- đường chính chỉ để làm ảnh đẹp;
- map thành đại cung điện trên mây;
- foliage/đá che mất building click targets.

---

# 9. Status / next

Current:

- environment design contract: locked;
- historical path pack: source recovery required (S3);
- terrain/water/deco: production pending (S4);
- exact runtime environment pack: chưa có.

Next:

1. tìm lại historical grid-128 path pack nếu còn trong local/history;
2. nếu phục hồi được, user xác nhận + ghi checksum/locator;
3. với terrain/water/deco, trình plan rồi mới production;
4. ingest approved masters vào `source_art/p3/environment/...` sau khi LFS workflow được Windows xác minh;
5. runtime exports nằm dưới `godot/assets/p3/...`.

## Owner world art completion — 2026-12-04

Scope: Huyền Mặc Tiên Hiệp, reuse-first, world art only. Source audit baseline `8c826a08fca76a2e4b3b3d2fd76c5e7b1bc60a6c` (PR #72). Earlier 2026-10-03 missing-source statuses above are historical, not an instruction to regenerate existing files. The following is a targeted current-tree and consumer audit, not a full visual or Web acceptance.

| Runtime area | Existing source / consumer | Decision |
|---|---|---|
| MAP01 ground/path/landscaping | `godot/art/onegame_world_r2/`: map01_meadow, map01_paving, map01_sect_flagstone, producer_apron, stone_bridge, jade_court, pine_rock_grove, terraced_garden, producer_stockyard, compact producers; referenced by `sect_isometric_world_v1.gd` | Reuse; review integrated screen only, no bulk redraw. |
| Six building pairs | `godot/art/tmb_buildings_ab_v7/`: hall, mine, residence, warehouse, forge, guidance × A/B (12 PNG); `tmb_building_art_ab_v7.gd` | Preserve existing source and footprint. |
| Three production facilities | `sect_building_art_variant_v3.gd` maps linh_forest, spirit_field, alchemy_hall to authored A/B idle/active art in `reimagined_source_a_v3` | Reuse current routes; confirm files and working-state visibility before art closure. |
| Original buildings | `tmb_original_buildings_v5/` contains five PNG; `tmb_handpaint_v6/` contains two PNG | Preserve all source versions and approved choices; do not replace globally. |
| Tu Luyện | MAP01_LANDMARKS.cultivation references hall_original_1x.png | Verified provisional visual alias, not a unique authored cultivation landmark. Review existing map01_final_cultivation.svg before producing new art. |
| Y Quán | MAP01_LANDMARKS.medicine references residence_original_1x.png | Verified provisional visual alias, not a unique authored medicine landmark. Review existing map01_final_medicine.svg before producing new art. |
| Cổng Tông Môn | MAP01_LANDMARKS.gate references guidance_original_1x.png (Dẫn Tiên portal image) | Verified provisional visual alias, not a unique gate. Review existing map01_final_gate.svg before producing new art. |
| Rèn Thân Đường | MAP01_LANDMARKS.ren_than_duong references actual stone_runes.png pavement; renderer draws a 3×3 open court | Keep functional outdoor court unless integrated visual review fails. |
| PvE ground | `pve_stone_clearing.webp` and `pve_weathered_stone_details.svg` for open field; forest ground and stream candidates for applicable other topology | Owner-selected stone reference, native visual approval pending in manifest. Preserve; no river/bridge barrier on open-field path and no Source A replacement vegetation. |
| Environment motion | `sect_isometric_world_v1.gd` pve_weather_at (240s weather / 1200s day-night), rain/mist/dust/breeze render paths; `sect_world_atmosphere_v1.gd` existing job-driven ambience | Reuse visual clocks/effects, no second scheduler or combat/weather modifier. |

### 30-map art coverage and dependency

Use the existing 30-row `hunt_r01..hunt_r30` design crosswalk in [WEAPON_EQUIPMENT_V2_REALM_MAP_SET_MATRIX.md](WEAPON_EQUIPMENT_V2_REALM_MAP_SET_MATRIX.md) and M01–M13 [canonical design](design/TMB_MONSTER_BOSS_V2_DESIGN_LOG.md); do not create another realm registry. `P0Content.REGIONS` still lists thanh_truc_lam, bach_thach_khe, hac_phong_coc at this audit baseline. This observation is not proof that these map to R01–R03, nor proof that other consumers lack regions. No 30/30 distinct runtime environments verified. Treat R01–R10 as Nhân, R11–R20 as Tiên, R21–R30 as Thần per canonical matrix. Author terrain/decor families with distinct ecology and material cues from each row; avoid 30 palette-only copies or a uniform dark grade. Keep open combat area unobstructed; reserve silhouette/detail to the margins. Map IDs, ecology, 10 zones/20 camps, collisions, spawns and saves stay under existing gameplay authority. Art may be assigned only against verified real map/renderer IDs in coordination with their owner.

### Work queue and stopping rule

1. Inspect already tracked landmark variants and actual MAP01 capture before deciding which of the three provisional aliases need independent RGBA art. Never overwrite approved source. New landmark art should match existing footprint/pivot and show function (cultivation court, herb/medicine clinic, physical gate). No geometric generated building as final art. Existing assets retained until approved replacements exist.
2. Inspect actual region consumers and existing art per canonical realm index; record source, path, actual map ID, approval and native evidence. Only author gaps. Do not equate design rows or source presence with integration. Preserve the approved stone clearing and reuse existing atmospheric effects.
3. Reuse the existing capture pipeline. Inspect real Web/runtime MAP01, representative PvE regions, weather and selected buildings at native resolution; then close only maps with verified coverage and visual acceptance. No new Studio or QA fan-out. Stop failed art before integration.

Evidence at baseline: [PR72 smoke #184](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/47305003976) succeeded, PvE video job skipped and zero artifacts listed; no exact-HEAD visual screenshot/acceptance. Four actual source files inspected (V5 hall, residence, guidance and stone clearing). No asset binary or runtime code modified in this audit; full visual inventory and new art production remain pending. No claim of 30-map completion.

## LS01 — TOTAL LIVING SECT CITY BUILDER — owner-approved direction 2026-12-04

Status: DESIGN / STATIC LAYOUT CANDIDATE; no gameplay, renderer, save, UI, or asset activation changes. Owner authorizes a 512×512 isometric modular sect, governed construction and expansion, nine production districts, mini-chibi shared occupational outfits and graded aura. Design and mockup before code. World only; no redo of approved art, no rig, no paid services, no new Studio, no main merge or Codex Cloud. The thresholds and implementation details below are proposed engineering starting points pending runtime measurements and owner acceptance; they do not overwrite economic values.

### LS01.1 Grid and continuity contract
- One MAP01 sect world target 512×512 logical cells, 16×16 chunks (32×32 = 1,024 chunks), proposed 96×96 initial buildable estate inside it. Keep actual current estate and layout-version ownership. Expanded map boundary and unlocked land are distinct. Do not grant new land/capacity, buildings or resources automatically.
- Preserve current projection HALF_W=25, HALF_H=13, i.e. cell diamond 50×26 at zoom 1. Use project(x,y)=(25*(x-y),13*(x+y)) with existing view offsets. Orthographic, not per-object perspective. Preserve current world-unit and door registration. No global GRID replacement: current shared renderer also serves PvE 192×192; sect dimensions/configuration must be separate, with unchanged PvE topology, spawn and coordinate contracts.
- Legacy saved logical coordinates, building IDs, instance ownership, orientations and footprints stay stable. First implement a versioned bounds adapter, not coordinate rewriting; any translation is explicit render/index conversion and invertible. Bounds for old layout may remain active until migration authorized. No silent new defaults or implicit save migration. Actual expansion/placement must use coordinated canonical commands and preserve existing paid investment.
- Camera: pan/zoom existing controls, cursor-anchored zoom, map only; min overview zoom may extend below current limit after Web testing. At zoom 0.4, a 60×60 diamond spans 1,200×624 pixels; at zoom 1 the 512×512 world would span 25,600×13,312 pixels. No single full-world texture. The mockup is a representative 60×60 parcel, not the whole 512 map or a legal placement fixture.
- World-coordinate deterministic terrain, variation and edge masks. Generate/sample with absolute coordinates and stable world seed, never chunk-local random edges. Shared vertices/UVs on adjacent chunks; 1-cell neighbor halo for terrain/road adjacency and border props; no duplicate ownership for objects crossing edges. Choose owning chunk from footprint anchor. Adjacent chunks must agree on terrain class, road ports, material blends and height. Visible chunks + bounded prefetch ring, LRU eviction; unloaded chunks do not pause canonical simulation.
- Keep buildable parcels at a common elevation; use cliffs/height only as scenic or canonical blocked boundaries, not fake slopes. Real collision/nav from canonical occupancy; no decoration-based hidden obstruction. Chunk streaming is presentation only, not a new simulation authority.

### LS01.2 One art family, no independent image guesses
- Reference existing approved V7 A/B architecture, V3 production variants and current World R2 terrain and decor. Preserve exact source SHA and licenses. Reuse existing path/ground/stone/props before commissioning gaps. Art Bible's colored hand-painted Huyền Mặc direction, muted jade and stone, dark tile, aged wood and restrained bronze. Halls and production identity must remain recognizable. Never blanket tint approved buildings or actors.
- Register every reusable module by stable asset ID, source path/hash, actual world size, footprint, ground pivot, door/access point, A/B view, visual bounds/occlusion, render layer, material family, source/approval state and applicable working state. Existing art with unknown anchor is calibrated using current target rectangles and actual screenshots, not rescaled independently by alpha bounds. Source bytes unchanged.
- Ground under buildings and roads never baked into building sprite. Roof overhang may exceed footprint; occlusion/depth based on ground position and stable tie-breaker, not image center. One projected axis convention, one measured light direction and shadow softness sampled from approved assets; new assets conform to those measurements. Any existing discrepancies reviewed as a combined image before replacement. No assumption that V7 and V3 are visually identical.
- Ground/road production: seamless base materials with low-frequency variation; edges/corners/transition masks for grass–dirt–stone; shared road segments, ends, bends, T-junctions and crosses from connection masks. Straight segments occupy whole cells or registered half-width masks, with exact endpoint UV/geometry. Junction overlay clips overlap; no seams or double outlines. Render a 3×3 chunk junction and compare 1× camera before bulk authoring. Reuse road family; only missing variants become art candidates. Do not assemble 1,024 independently painted chunk backgrounds.
- Layers: terrain, terrain transitions, road/paving, parcel/base, structure & props & actors depth-sorted together, local job-state effects, subdued weather, existing UI. Shadows separate from occupancy. Background scenic terrain and greenery at margins, central routes unobstructed. Leave irregular natural edges/negative space around rectilinear production lots; final composition must not look like a checkerboard. No procedural geometric art as final replacement.
- Production workflow: inspect existing source/consumer and approval → fit calibration cluster with real assets → review native-scale material/pivot/road seams → author only missing modules using same reference → alpha/crop and edge test → integrate on existing renderer → one Web capture batch. Stop failed art, no blind batch regeneration or new Studio.

### LS01.3 Nine production districts and expansion
Illustrative zoning, not forced hard zoning or new gameplay classes. Respect canonical building counts, land unlocks, worker slots and economic requirements; unopened functions get reserved plots, not functional buildings.

| District | Anchor/facilities | Real flows / layout |
|---|---|---|
| K01 Administration | Đại Điện | Main civic axis; unique landmark, clear public forecourt |
| K02 Cultivation | Tu Luyện Đài, Rèn Thân, later Mật Thất/Kinh Các as authorized | Quiet courts and walking routes, not a supply choke point |
| K03 Residence/health | Đệ Tử Xá, Y Quán | Clustered housing near work routes; recovery access |
| K04 Agriculture/forestry | Linh Điền, Linh Lâm | Contiguous grow/harvest plots, access to central warehouse |
| K05 Logistics/commerce | Kho, Hậu Cần and authorized services | Short junctions to resource/craft and gate; one canonical Warehouse authority |
| K06 Crafting | Luyện Đan, Luyện Khí, Chế Phù, Trận Pháp | Distinct workyards, shared logistics access, reserve absent facilities |
| K07 Recruitment | Dẫn Tiên Đài | Reception/safe access to residences and Hall |
| K08 Mining | Mỏ Linh Khoáng | Natural rock-edge sites and material collection yard |
| K09 Departure | Cổng, team muster, approved supply facilities | Connect warehouse and external travel; no fake PvE state |

Keep trunk access from every occupied parcel to relevant service nodes; branch roads attach to trunk. Reserve corridors and expansion land between districts, not forced equal blocks in final art. Expand into surrounding chunks under existing Hall/land authority. Avoid building count caps inferred from visual slots.

### LS01.4 Construction, path and transactions
- Reuse paid building/annex and residence placement authorities, no new parallel builder or fake resource inventory. UI preview is read-only until canonical confirmation. Validate bounds, unlocked land, footprint, protected corridors, terrain, door access, existing reachable doors and actor safety. Placement preview orientation only when genuine registered A/B asset and compatible footprint/door rotation exist. Reject inaccessible proposals before charging. Commit construction cost/instance/site exactly once through existing transaction authority; idempotent request IDs and rollback on failure. Coordinate with Gameplay A/B and UI/UX before touching shared source.
- Moving active or reserved buildings, relocation fees, road cost/speed and construction duration are not newly authorized mechanics; preserve existing rules, require explicit owner/consumer reconciliation if changed. Never fabricate construction timers or upgrade progress. Visual scaffolding only for real pending work. Legacy save no auto rebuild, relocate or grant. Roads may initially be visual/planning links; do not impose a new transport-time/economic penalty.
- Navigation uses hierarchical district/junction graph + local cached grid route (existing AStarGrid2D where suitable). Cache key includes map/layout revision, source door, target door, and route policy; invalidate affected edges/chunks on actual placement, not every frame. Validate alternate routes; queue bounded recalculation. Actor follows route with local visual separation, not independent rigid-body physics. Unreachable target is a real issue, not teleport or free production. Existing canonical work timers and receipts govern actual job completion; visual interpolation must never change eligibility, rates or output. If current activity has no haul phase, do not invent one or delay/mint receipt.

### LS01.5 Mini Chibi Crowd
- Separate MAP01 renderer from combat 24 AS-CHAR and portraits; same real disciple ID/profile. Shared outfits by actual role: mining, forestry, herbalism, alchemy, forging, talisman, formation, logistics, cultivation and departure. Dược-related outfit only when actual active role maps to it. Rest/return may retain job outfit; don't invent professions. Existing art reuse first; 10 style families an initial target, not ten new mandatory master sets.
- Far view: 4–8 px marker with occupancy/color; intermediate: 16–32 px shared sprite; close: 48–64 px mini-chibi if source and measured zoom support it. Suggested initial actions idle/walk/carry/work/rest; no mandatory 64-frame set and no combat animation redo. Only display work props/action when actual job phase exists. A projected far dot is a representation of a real disciple, not a spawned fake NPC. Dense overlap handled by LOD/cluster visual counts, selection resolves actual IDs; keep selected actor identifiable.
- Aura: lowest white, progression towards gold/divine gold. Use existing authoritative realm/achievement values once mapping is agreed; no new rarity, stat bonus or currency. 12-color proposal and thresholds not locked; at far view use small color cue, mid use cached atlas/outline, near a bounded aura. Never 3,000 particle systems; no aura for inactive/hidden actors or blanket bloom. Job outfit and aura encoding are separate.
- Shared texture atlas and batched draw/MultiMeshInstance2D candidate grouped by atlas/depth bands (ensure building occlusion and picking; avoid ordering artifacts). Culling by visible chunks, bounded route/animation update budget, cached phase samples, no per-disciple Node/AI/path query each frame. LOD changes only presentation; scheduler, work ownership, travel timing, economic receipts and Save remain canonical. Use existing simulation snapshots and authoritative tick; no new scheduler. Measure 100/500/1,000/3,000 population cases with actual visible density; no guaranteed FPS before benchmark.

### LS01.6 Static calibration mockup and acceptance
[LS01 static layout candidate](art_reference/LS01_living_sect_layout_candidate.png) is 1280×720, at projection scale 0.4, a 60×60 representative parcel with 21 illustrative building placements using 9 real PNG source sprites (V7 hall/mine/residence/warehouse/forge/guidance A; V3 field/forest/alchemy A idle). Empty paved plots are cultivation and departure reservations, not completed buildings. The 110 decorative dots illustrate crowd density only, not live disciples. Underlying ground/roads are schematic color polygons; not final ink-wash art. No source changed. Visual review: shared axis reads consistently; repetitive block pattern, flat terrain and empty plots are intentionally unresolved, so ART ACCEPTANCE PENDING. Do not treat the mockup as approved production art, legal placement fixture, runtime screenshot or finished game. Need an exact existing World R2 terrain/road composition, natural edges, real doorway/footprint registration and source-state capture before final appearance.
- LS02: coordinate and implement sect-only bounds/chunk seam proof + actual old-save preservation checks, without touching PvE dimensions. LS03: canonical placement/road access integration with shared writers. LS04/05: actual eight-role state-to-view mappings, existing work clocks, crowd renderer & aura. LS06/07: reuse and fill verified art gaps (three MAP01 provisional landmarks remain candidates), one coherent composition. LS08: actual Web evidence, representative near/far and 3×3 chunk junction, construction and save/reload, visible real work phase, performance at population cases. Use existing CI/capture tooling, not full QA per art change. No runtime claims in LS01.

Baseline inspected: `f20de517beaac70bc2c3ff4af8f18c643fe00dc8`. No runtime files, binaries under Godot, gameplay or Save changed by LS01. Final art and implementation gates remain open.

## LS01 owner correction — 2026-12-04: FREEFORM SECT REBUILD

Owner instruction: players freely arrange their own sect; if current art is too ugly, rebuild from scratch, without sunk-cost preservation. This supersedes the mandatory reuse-first/approved-asset preservation restriction **for MAP01 sect world art and architecture only** and rejects LS01's first static layout as final art. Existing assets and saves remain intact until replacements pass acceptance; do not delete source history. No blanket authority to redo combat AS-CHAR, PvE maps, combat VFX, UI/UX, economic rules or Core. No rig, Web only, ONE GAME, no main merge, no Codex Cloud, no paid services.

### Freeform city builder
- 512×512 target world, 16×16 chunks, proposed 96×96 starting unlocked area; retain 50×26 diamond projection as engineering baseline unless separate validated migration is approved. No mandatory zoning, district slots, preset civic axis or symmetrical parcels. K01–K09 remain facility categories and optional organizational suggestions only. Players may mix buildings and place them wherever terrain, unlocked bounds, footprints, entrances and canonical prerequisites permit. Natural mining/farming site constraints, if any, must come from existing authorized gameplay; do not create new economic gates through scenery.
- Player commands: choose unlocked building, preview footprint/door and legitimate A/B orientation, place, confirm cost, lay/change connected road paths, move eligible existing buildings, and place decorative modules. Do not automatically charge relocation/road/decor costs or grant materials, invent timers or bypass actual worker/job reservations. Preserve building IDs, upgrade level, invested resources, ownership, assignments and inventories. Validate all existing essential door access; no sealed houses or unconnected routes. New authoritative commands require coordination with Gameplay A/B and UI/UX. The initial map may have a minimal canonical starter group, not a prebuilt city or free extra buildings. New saves and legacy saves must follow existing economic authority; never reset or forcibly rearrange saves.
- Terrain, roads and buildings are independently registered layers. Natural landforms and scenic margins frame buildable land; roads follow player placements, with connected transitions, bends, T and cross junctions. Prefer broad coherent terrain material fields, irregular edge blending and low-contrast ground. Keep terrain visually continuous across chunks with world-space sampling, shared vertices and neighbor halos. No independent painted chunk posters, no building baked into terrain, no arbitrary grid block visual boundaries. Decorative collision is explicit, not inferred from alpha.

### New art production standard
- Full MAP01 art direction reset authorized. Start with one coherent Huyền Mặc Tiên Hiệp environment look-development reference: natural mountain valley, layered ink-wash scenery, subdued jade/stone palette, restrained gold, clear building silhouettes, readable Mini Chibi crowd. Rebuild terrain, paving, vegetation, cliffs/water edges, architectural modules, shadows or props if combined quality demands; reuse only if visually compatible, not because prior investment exists. Preserve old bytes in history, no destructive overwrite before acceptance.
- Concept art is for visual authority only; production uses separate transparent registered asset masters. Sample common palette, exact projected axes, ground pivot, roof overhang, scale, lighting and material texture from the new approved family. Validate straight/turn/junction terrain and road seams at full resolution. Test composition in at least three distinct layouts using the SAME assets: organic village, compact industrial/production layout, and expanded grand sect. If freedom of arrangement reveals seams, mismatched perspective or scale, reject module family before production. Do not produce 1,024 chunk images or render a fixed city background.
- Mini Chibi occupation outfits and graded white-to-gold aura remain separate from combat sprite sets. Far markers and shared atlases represent real disciples, not fake NPCs; use actual existing job state, path caches, culling and batching. No duplicate economic authority.
- First deliver new art-direction mockup and module calibration sample, not another geometric placeholder or full runtime rebuild. Existing LS01_living_sect_layout_candidate.png remains historical geometry evidence only; art rejected. After visual approval, implement freeform placement and sect-only expansion with exact-save preservation, then native Web evidence. No production art or runtime acceptance claimed by this policy update.

## LS02 research review — 2026-12-04

Status: RESEARCH / ENGINEERING RECOMMENDATIONS, not visual approval or implementation. LS-L01–L10 remain locked; no new mechanic or runtime permission. Source inspection baseline: 26b45f4b7bfa2e09040cbe53febf5e65d6022e45.

### External references and transferable principles
- [Widelands economy source](https://github.com/widelands/widelands/blob/master/src/economy/economy.cc): road-network supply and requests. Learn connectivity and job routing, not its physical inventory settlement.
- [Unknown Horizons](https://github.com/unknown-horizons/unknown-horizons), [Julius](https://github.com/bvschaik/julius), [Augustus](https://github.com/Keriew/augustus), [OpenTTD](https://github.com/OpenTTD/OpenTTD), [Cytopia](https://github.com/CytopiaTeam/Cytopia), [IsoCity](https://github.com/amilich/isometric-city): city-builder references, placement, map and save boundaries. No external source or art imported; original Caesar III assets are not freely granted by engine repositories. Verify licenses separately before any future reuse.
- [Tiled terrain guide](https://docs.mapeditor.org/en/stable/manual/terrain/): corner/edge connection masks and transition families. Do not assume 47 variants cover every mixed terrain combination. [Godot TileSets](https://docs.godotengine.org/en/stable/tutorials/2d/using_tilesets.html): texture padding/filter bleed.
- [Godot navigation optimization](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_optimizing_performance.html), [MultiMesh](https://docs.godotengine.org/en/stable/tutorials/performance/using_multimesh.html), [Web export](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html): stagger path requests; whole-batch culling; web constraints. [Red Blob flow fields](https://www.redblobgames.com/pathfinding/tower-defense/): shared destination paths where demand is actually shared, not per arbitrary destination.
- [Game Programming Patterns](https://github.com/munificent/game-programming-patterns): Flyweight, Dirty Flag, Data Locality, Spatial Partition. [Game AI Pro](https://www.gameaipro.com/): movement/pathfinding chapters including Elijah Emerson flow-field tiles. [Factorio FFF 148](https://www.factorio.com/blog/post/fff-148): inactive work and shared transport updates, not adoption of Factorio timing/economy.
- Video references identified (descriptions only, not watched end to end): [City Builder overview](https://www.youtube.com/watch?v=DSycRC48r5c), [Godot isometric terrain/auto-tiling](https://www.youtube.com/watch?v=B3bS9AGTSAw). No purchased resources.

### Actual source findings and proposed correction
1. sect_isometric_world_v1.gd already implements active chunk selection, cached ArrayMesh ground and redraw thresholds. Retain and specialize these instead of replacing terrain engine with TileMapLayer wholesale. _update_chunks clamps chunk indices to 0..11; replacing GRID alone would leave expanded chunks invisible. Inspect every sect-specific bound, coordinate, pick/minimap and cache consumer, preserve PvE. Current ground UV branch uses chunk-centered coordinates; inspect seam continuity and switch MAP01 material sampling to world coordinates where needed. Chunk visibility and cached mesh residency are separate budgets.
2. sect_iso_map_model_v1.gd is a presentation lab model, not authoritative construction. _navigation creates a fresh AStarGrid2D for validate; current validate checks one new doorway from one start. Do not call this across 262,144 cells per cursor frame. Use local preview footprint/occupancy checks, dirty-region reachability and transactional final verification of all affected required entrances; shared canonical commands preserve paid investment and jobs. A 512² logical map is not a 512² Node tree.
3. Prefer layered navigation: local walkable-cell grid, connected road/junction graph and cached door routes; shared destination fields only for high-demand hubs after profiling. Road-free valid access must remain possible where existing rules allow. Do not force transport as a new economic dependency. Recompute on changed endpoints/topology, throttle queries and avoid hard collision/deadlock among visual crowds. Preserve all job timing/receipts; a visual arrival cannot settle inventory.
4. Godot project uses gl_compatibility; export preset variant/thread_support=false. Baseline must work on the single-threaded Web export without new hosting headers/threads. Separate simulation ticks, presentation interpolation and chunk cache work. Use dirty flags and event-driven views; do not modify authoritative clocks or introduce offline progression rules.
5. MultiMesh culling is all-or-none per batch. Use visible spatial batches and depth bands, or existing sorted CanvasItem drawing when more correct/efficient. Do not batch all occupations or entire map into one unordered draw layer. Group actor feet/roof occlusion correctly; selected/near actors may use separate draw path. LOD hysteresis and deterministic phase offsets avoid flicker. White-to-gold aura via shared atlas/cheap shader only; no thousands of emitters.
6. Art workflow: one attractive concept is not a tile source. Create a small production-ready calibration family first: coherent ground materials, transition masks, four-direction road connection topology (16 masks including isolated; shape/style variants separate), one architecture scale set and scenery; alpha edge dilation/padding and mipmap/filter checks. Natural decoration controlled by global seed and exclusion footprints; not gameplay-changing collision. Test exact same assets in three freely arranged layouts and a 3×3 chunk boundary sample. Do not generate 1,024 independent backgrounds, arbitrary individual AI buildings, or bulk assets before quality gate.
7. Freeform building art must register ground pivot, logical footprint, door/socket, shadow, overhang and orientation-specific bounds. A/B is baseline only where supported; no fake mirror of asymmetric buildings. Proposed art levels and aura thresholds remain open. Building visuals follow existing job/upgrade receipts; do not invent progress.
8. Acceptance targets (proposed, not measured): 60 FPS desired, 30 FPS minimum on named representative desktop browser/hardware, p95 frame time and spikes measured separately; record simulation tick cost, visible actors, draw calls, active/cache chunks and memory. Benchmark 100/500/1,000/3,000 real records and dense view, pan/zoom, place/move and reload. Do not infer performance from sprite count or empty scene. Separate PNG conceptual acceptance from actual Web capture. Existing pipeline only.

### Recommended next scope
Keep LS02 art gate, but split its evidence into (a) coherent look-development reference and (b) same-kit modular calibration at native scale. Before bulk art, require both; then LS03 uses existing renderer as foundation. Technical implementation remains after owner visual approval and coordinated shared-writer scope. No change to LS-L01–L10, no code/asset changes, no tests executed in this research review.

## LS02 production inventory and QA — 2026-12-04

Status: DETAILED PRODUCTION PLAN, no new gameplay authority, no art/runtime PASS. Read under LS-L01–L10. User requests individual asset production rather than a whole-scene prompt. Earlier LS02 presentation boards are rejected as production sources; the single scenic concept is architecture mood reference only, not a placement fixture or module source. No need to generate another full-city poster. Start T01. All quantities below are proposed scope/budget, not owner-approved asset counts or evidence of completion.

### Asset work breakdown (planning IDs, not gameplay IDs)
| ID | Source family | Initial full-kit budget / method |
|---|---|---|
| T01 | grass ground | 3 tileable material masters: meadow, short jade grass, worn grass |
| T02 | earth | 3: dry earth, compact soil, dark damp soil |
| T03 | stone | 3: weathered stone, gravel, rocky ground |
| T04 | special ground | 3: cultivation/planting soil, moss, sand/grit; base-material count 12 |
| T05 | terrain transition | 6 initial compatible pairs: grass-earth, grass-stone, earth-stone, grass-moss, earth-planting soil, earth-sand; generate edge/corner masks or continuous blending by code; add pairs only for real adjacency |
| T06 | elevation and landform | 12 independent modules: small/medium/large rock ridge; 4 cliff sides; 4 cliff corners; ramp/scenic slope. Cosmetic elevation unless canonical navigation says otherwise |
| T07 | water | 2 seamless water masters; 16 shore connection states derived/validated from common edge material, not 16 unrelated generated images; 2 waterfall sizes and foam overlay; optional where map permits |
| R01 | road | 3 material styles (earth, stone, premium stone); 16 N/E/S/W connectivity masks per style, 48 logical variants assembled by code from shared material and registered widths; no per-mask independent generation |
| R02 | plaza/paving | 6 masters: plain slab, worn slab, decorative center, edge band, inner corner, outer corner |
| R03 | bridge/access | 4 masters: wood and stone bridges A/B; optional validated access over real water/blocked topology, no forced bridge on flat land |
| D01 | trees | 12: pine 3, bamboo 3, broadleaf 3, flowering 3 |
| D02 | low scenery | 12: rock clusters 4, shrubs 4, grasses 4 |
| D03 | decorative flowers/garden | 8: flower clusters 4, garden planters 2, lotus 2 |
| D04 | built decoration | 12: fence/wall component masters (straight/end/corner for each), lamps 2, banners 2, stone ornaments 2; connectivity generated as needed |
| D05 | production props | 16: ore/gem piles 3, log stacks 3, crates/sacks 4, cultivation/harvest tools 3, workshop props 3 |
| D06 | construction props | 6: scaffolding 2, unfinished base 2, material pile 2; only show actual construction lifecycle |
| B01–B27 | architecture families | 27 planning families tied to D16 facility/function crosswalk; one source master per supported orientation per family, A/B where actually needed; 27–54 base views before conditional variants, not all runtime-enabled |
| B-ST | building states | shared scaffolding, active overlays and upgrade embellishments; no blanket full image per level or per state. State cues based on actual jobs/receipts |
| C01–C10 | Mini Chibi | 8 profession outfits + cultivation/general and departure; 10 planning families; test one shared outfit first, 4 directional idle(2)/walk(4) candidate = 24 cels, add carry/work only as needed; no 168-frame combat requirement |
| V01 | aura | white→gold progression; 6 sample grades (white/green/blue/purple/amber/gold) to calibrate, NOT locked tier count or progression mapping; shared outline/ring/glow assets, no per-worker emitter |
| V02 | work effect | 8 role families, one local loop/receipt cue each: dust, leaves, crop activity, alchemy vapor, forge sparks, talisman ink, formation rune, logistics delivery cue. Existing VFX reused where compatible |
| V03 | environment | cloud, ground mist, rain, ripple, leaf drift, ambient light: 6 effect families, reuse current clocks, no new weather mechanics |

### Architecture crosswalk — D16 has 28 infrastructure/functional records, 27 potential physical families
Chí Bảo is a functional collection, not mandatory building B28. D16 in [P3_7_BUILDING_TREE_SPEC.md](P3_7_BUILDING_TREE_SPEC.md#d16-content--28-infrastructurefunctional-records-and-candidate-unlock-crosswalk) remains the facility and economic authority. Candidate art may be designed without enabling facility gameplay; verify current source ID and actual consumer before assigning/activating. Do not make new IDs from these art IDs. A visual landmark and implemented service are not the same thing.

| ID | Facility | Distinct silhouette / outdoor work cues |
|---|---|---|
| B01 | Đại Điện | civic hall, broad steps, banners, distinct roof mass |
| B02 | Kho | loading porch, storage doors, stacked goods; one canonical inventory |
| B03 | Đệ Tử Xá | compact dwelling modules, courtyard/entry |
| B04 | Linh Điền | planting beds, irrigation edge, harvest states from actual crop |
| B05 | Mỏ Linh Khoáng | shaft/rock face, ore staging, extraction activity |
| B06 | Linh Lâm | managed grove, tree/cut/log site; real source state |
| B07 | Tu Luyện Đài | open meditation platform, unobstructed seats |
| B08 | Mật Thất | quiet enclosed chambers, discreet entrances |
| B09 | Y Quán | clinic, herb drying, clear recovery access |
| B10 | Luyện Đan Điện | alchemy furnace, herbal staging, exhaust |
| B11 | Luyện Khí Điện | forge, chimney, anvil/workyard |
| B12 | Săn Yêu Điện | expedition hall, muster yard |
| B13 | Hậu Cần Điện | loading/cargo distribution yard |
| B14 | Cổng Tông Môn | physical passable gate, no guidance portal alias |
| B15 | Phường Thị | market stalls and trading hall |
| B16 | Phù Lục Điện | paper/ink workshop and drying racks |
| B17 | Trận Pháp Điện | inscription workbench, formation disc |
| B18 | Ngự Thú Viện | enclosure and shelter, candidate facility |
| B19 | Diễn Võ Trường | open weapon practice area, not body training duplicate |
| B20 | Tàng Kinh Các | tall archive pavilion, scroll motifs |
| B21 | Tửu Phường | jars and brewing yard |
| B22 | Linh Trù Phòng | kitchen stove, food preparation porch |
| B23 | Hoa Phường | flower/craft workshop |
| B24 | Hồng Trần Phường | optional service courtyard, candidate |
| B25 | Đấu Giá Các | prestigious trade hall |
| B26 | Dẫn Tiên Đài | recruitment altar/portal, distinct from gate |
| B27 | Rèn Thân Đường | strength-training courtyard and implements |

Production priority: calibration B01/B03/B04/B11 as 4 representative families only AFTER T01–R01 basic material calibration; then actual existing/visible facilities, then candidate-only expansion families if authorized. D16 state and live source supersede any older building counts, art aliases or unlock assumptions. No fixed zoning or preset lots.

### Source SOP and module registration
1. One image call = one material, one independent object or one clearly bounded same-family cel strip only after a sample passes. Prompt only what should be drawn, style, view, composition, alpha/edge requirements and exclusions. No project title, asset plan table, status badges, atlas labels or whole-city instructions. For T01: top-down flat hand-painted muted jade grass seamless square texture, even diffuse light, no objects/roads/borders/text/cast shadows, no isometric diamond; engine projects it. For building: isolated full silhouette, same orthographic 25:13 reference axes, consistent roof scale, one calibrated light direction, transparent background, no terrain slab, labels or other buildings. Prompt cannot guarantee alpha or seamless edges; verify actual pixels.
2. Source master target material 1024² where available, object master about 1024² or source-native, RGBA PNG for isolated objects, RGB PNG for opaque materials, no JPEG alpha. Actual resolution is measured, never fake upscaled detail. Retain original image, revision, prompt, reference, license/provenance and SHA256. Production exports sized to measured gameplay footprint/zoom; no blanket 256² or crop-based scaling. Building alpha trim retains original pivot/door offsets. Separate optional shadows and effects. Atlas gutter/extrusion initial 2–4 pixels, verify chosen filtering/mips, not universal guarantee. Lossless PNG/WebP after validation.
3. Register source ID/path/hash, real dimensions/color space, world footprint, pivot/door/work sockets, orientation, render bounds, overhang, shadow/depth convention, collision/terrain authority reference, material family, connection mask, variant group, actual gameplay consumer, approval/status and dependencies. Use existing canonical registry and paths; extend only with coordinated writer; no competing registry, runtime IDs or parallel Studio.
4. Code derives masks/rotations only if geometric and lighting correctness preserved, tile sampling, repeat-safe materials, path intersections, culling and actual composition. Do not use code to hide bad art, invent animation or indiscriminately mirror asymmetrical objects. Color/material standards and light direction must be measured against approved calibration; do not lock arbitrary hex before it.
5. Static asset compositor is a check, not a second game. Show actual PNG composition at same world units and zoom; compare identical assets in three arrangements. Only after owner approval and source QA begin coordinated runtime implementation.

### Lean QA gates (batch once, rework failed item only)
| Gate | Evidence / fail rule |
|---|---|
| Q0 brief | correct ID, scope, source role, reference, format; no generated poster/infographic; wrong format => reject |
| Q1 visual | hand-painted consistency, silhouette, material, scale/light; no clipping, wrong perspective, baked landscape/shadow mismatch, or unwanted objects; fail => do not extract/import |
| Q2 technical | actual dimensions/format, alpha bbox and fringe on dark/light backgrounds, no opaque background, complete image, source hash and unique asset ID; metadata and safe paths present |
| Q3 seam | offset wrap preview at half-width/height, 3×3 repeated material, edge mismatch diagnostic plus human visual review; compare actual world-coordinate 3×3 chunks, check all required transition masks and road masks 0–15, no holes/double borders/bleed at native and overview zoom. Edge metric is a diagnostic, not sufficient art PASS. |
| Q4 fit | place on 50×26 projection grid, check real footprint/anchor/door/overhang against canonical site, neighboring assets, occlusion & allowed orientations; no per-object arbitrary warp or hidden obstruction |
| Q5 same-kit | 3 genuinely recomposed layouts using identical registered sources, not generated screenshots; organic, dense production, grand; inspect near/far and empty buildable land |
| Q6 runtime | only after art gate and LS03–06 authorization: native Web capture, actual placement/move/road continuity, existing save/receipts unaffected, real disciple job states, populated performance cases. 60 FPS desired/30 provisional floor on named device, record p95 and spikes; no guarantee. |
Status vocabulary: PLANNED / SOURCE_CANDIDATE / REJECTED / TECH_PASS / ART_REVIEWED / OWNER_APPROVED / INTEGRATED / WEB_ACCEPTED. Technical pass is not artistic approval; source presence is not runtime completion. Stop on wrong format or quality, at most two failed attempts of same method before redesign. No repeated full-project QA per texture. Batch visual contact plus final representative native images.

References: [Godot TileSets](https://docs.godotengine.org/en/stable/tutorials/2d/using_tilesets.html) (padding/terrain modes), [Tiled terrain](https://docs.mapeditor.org/en/stable/manual/terrain/) (edge/corner matching), [Godot TileSet](https://docs.godotengine.org/en/stable/classes/class_tileset.html). No external assets copied. No image produced or test executed in this planning update. LS02 next action strictly T01 one grass master, verify repeat and actual projected composition before T02; no bulk art before calibration gate. No new runtime or Save change.

## LS02 — Hybrid Asset Factory (owner selected B, 2026-12-04)

**Current production method.** Supersedes the one-image-per-asset rule and T01-only sequence in the earlier SOP; LS-L01–L10, design gates and gameplay ownership remain unchanged. No fixed-city concept boards, no labels in source images, no crop of concept posters. Use bounded same-family source sheets, independent components, programmatic extraction, registration and composition. Target quantities are batch budgets, not generated counts or PASS.

| Lot | Asset family | Method |
|---|---|---|
| AT01 | Grass, earth, stone, water | One 2×2 square source sheet of four flat orthographic material swatches; split independently, verify seams and actual game-scale sampling. T01 prior grass retained as candidate comparator, not forced replacement. |
| AT02 | Landforms | Native isometric rock/cliff modules, 4–9 per pilot; increase only when separation and scale are reliable. |
| AT03 | Roads, plazas, shoreline | Shared materials and connection masks by code; no independently painted inconsistent junctions. |
| AT04–06 | Vegetation, rocks, garden and decor | Native isometric isolated sprites, 9–16 per sheet initially; increase to 25 only if native source resolution supports it. |
| AT07–11 | Architecture | 4–6 independent same-family structures per sheet; large or complex landmarks separately. Match reference axes, ground pivot, doors, footprint, lighting. |
| AT12 | Production props | 9–16 per pilot, up to 25 if separation/resolution pass. |
| AT13 | Mini Chibi | One outfit/action family per sheet; real distinct poses, no rig or fake frame interpolation. |
| AT14 | Environment and aura | Shared textures and restrained effects; reuse approved clocks and job states. |

Flat materials are sampled in logical world coordinates using the existing 25:13 projection; do not rotate a square image by 45 degrees and call it a projected sprite. Buildings/trees/cliffs have vertical geometry and must be drawn natively in the correct view; never skew or squash a finished building to fake isometric perspective. Texture repeat domain is independent of logical tile and chunk size. Initial test 8/16-cell repeat domains; use world-space variation only after actual seam/scale review.

Use code for deterministic masks, cropping, alpha checks, edge padding, packing, shared material blending, connectivity, composition and metadata; never use code to conceal malformed art. Split source sheets by measured boundaries, reject mixed swatches/clipped cells. Do not upscale low-resolution cells and claim new native detail. Keep original master, SHA256, crop rectangles, actual dimensions and processing provenance. Rework failed cells only; if whole format fails twice, stop that method. Batch QA Q0–Q4 on actual outputs, then Q5 same-kit composition after needed modules exist. Owner visual approval still required before live routes or bulk rollout; Q6 only after authorized runtime implementation. No new studio, no paid services, no main merge, no Codex Cloud.

AT01 is the first permitted pilot lot. Source image and material candidates do not constitute integrated terrain or an approved kit. No new gameplay or runtime authority. Prior T01 is an unapproved candidate.

## AT07 — EVOLUTION ATLAS LOCK (owner selection A/C/C/B/A, 2026-12-05)

**Owner-approved replacement of the failed AT07 architecture candidate.** The prior plain, overly detailed near-identical timber/ivory houses and single-building render approach are rejected as the new MAP01 visual family. Keep previous source assets/history and live fallback untouched. This section supersedes incompatible AT07/Hybrid architecture sheet instructions only; LS-L01–L10 and all non-MAP01 locks remain.

- Art: vibrant stylized Chinese guofeng cultivation city builder, inspired by the legibility, exaggerated curved roofs, lively color and occupational silhouettes of Ta Làm Tông Sư Trong Tiên Môn / 最强祖师. Original art, no copying commercial sprites. Colored ink-wash brush character, more saturated architecture against calm Thanh Ngọc ground, readable silhouette at native game zoom; not realistic ordinary houses, dense micro-detail, blanket black-gold or photorealism. Colors distinguish each profession within one shared light/material/camera family. Exact hue choices remain calibration candidates.
- Evolution: seven appearance milestones exactly Lv1, 10, 20, 30, 50, 75, 100, in agreement with P3.7 existing level range. Visible architectural change plus material quality and restrained spirit-energy decoration; use separately composited reusable VFX for movement/glow, only within authorized environment scope. Use greatest milestone <= committed current level; never use pending upgrade target or grant gameplay at an art milestone. Level 100 art does not enable an unimplemented upgrade, including r24_forge upgrade_enabled=false. No new costs, unlock, stats, jobs, capacity, receipt, timer, or Save field. Footprint and registered doorway remain stable across grades; roof/height may grow only within calibrated visual bounds.
- Atlas production: 4–6 independent grades of ONE building family per sheet, split seven grades into first four (1/10/20/30) and remaining three (50/75/100); the last 3-cell sheet is the remainder exception, not a return to single-object generation. All sprites in one sheet share exact family identity, orientation, dimetric ground axes 25:13, ground scale and lighting. Distinct evolution silhouettes, not palette swaps. True alpha, generous gutters, full unclipped objects, no text/UI/scene, no baked paths or scenic terrain. Separate optional shadows/VFX. No per-building/per-grade render calls. Do not skew source art to force fit; reject geometry/alpha failures and retain candidate history.
- Pilot: Đại Điện first, then Đệ Tử Xá, Linh Điền, Luyện Khí Điện. Keep measured legacy footprints (7×5, 3×3, 2×2, 3×3 respectively, subject to exact live authority verification); art does not replace collision or access authority. Four families are the acceptance pilot, not permission to mass-produce all potential 27 families. Full planning budget 27×7=189 primary grade sprites, plus only genuinely supported B orientations. Test a same-family sheet before extending it; no whole-map generation. Source alpha/crop/identity/grade/geometry/pivot/door QA, actual same-kit composition at native projection on recovered R5 modules when available. If only R5 flattened images or R3 reproducible modules are available, label them as static screenshot overlay or R3 fallback; neither establishes R5 modular acceptance. Owner visual gate precedes runtime import. No new Studio, no gameplay/Core/Save changes, no main merge, no Codex Cloud, no external paid services.

Status: DESIGN LOCK / PILOT PENDING. No architecture accepted by this document. Production evidence must be reported separately in CURRENT_CHECKPOINT; prior AT07 attempts are rejected, not completed.


## AT07 — GRAND SECT FOOTPRINT LOCK (owner selection B, 2026-12-05)

**Owner-approved design-only exception for Đại Điện (main_hall).** Owner rejects the recent four-sprite hall atlas for art and geometry. Keep A/C/C/B/A evolution, all seven level milestones, Guofeng identity, same-family atlas production and MAP01 projection unchanged. This section overrides the fixed-footprint clause in the earlier AT07 evolution lock for Đại Điện ONLY. Current live canonical hall remains 7×5 until a separately authorized gameplay/Save implementation; other building families retain their existing footprint rules.

| Completed level band | Appearance milestone | Logical footprint (x × y) | Cells | Projected ground bounding width × height at zoom 1 |
|---|---:|---:|---:|---:|
| 1–9 | 1 | 7×5 | 35 | 300×156 |
| 10–19 | 10 | 9×5 | 45 | 350×182 |
| 20–29 | 20 | 9×7 | 63 | 400×208 |
| 30–49 | 30 | 11×7 | 77 | 450×234 |
| 50–74 | 50 | 11×9 | 99 | 500×260 |
| 75–99 | 75 | 13×11 | 143 | 600×312 |
| 100 | 100 | 15×13 | 195 | 700×364 |

- Preserve MAP01 512×512 target, logical square cells, projected diamonds 50×26, P(x,y)=(25(x−y),13(x+y)), ground edge slopes ±13/25, equal 27.47-degree screen axes, upright verticals. No change to shared renderer, projection, PvE or existing Save coordinates. Earlier atlas had visibly asymmetric ground edges; do not stretch it into the grid. Use a common ground-unit reference for all tiers. Ground dimensions above exclude roof overhang and vertical height.
- Architecture grows in width and depth, adding side halls, courtyards, terraces and covered passages as part of a coherent hall complex, not merely adding roof tiers or gold. Main entrance readable; high levels are prestigious but retain the same family identity. No baked external roads, scenery, large glow, or label. Independent native-angle RGBA source sprites in two same-family atlases (1/10/20/30 and 50/75/100); if a shared Lv30 reference is necessary it is not an additional milestone. No single-building generation. Record footprint corners, entrance, ground anchor, actual art bounds and measured angle errors for every extracted candidate. No per-axis raster warp or arbitrary perspective correction. If geometry or aesthetics fail, reject; no claim of acceptance from source images alone.
- Future transactional design constraint, NOT implementation authorization: preview next required plot and entrance/access before committing a milestone upgrade; verify unlocked terrain, occupancy, reservations, protected corridors, reachable entrances and worker ownership. User can rearrange eligible obstacles via existing authorities; never auto-demolish, auto-move or grant land. A blocked expansion must not debit cost or complete a milestone. The exact anchor/expansion direction, door socket mapping, reservation timing, command/migration strategy and behavior for legacy high-level halls require coordinated design and implementation with gameplay/Save owners later. No implicit migration, no new fee, no new timer. Art tests may propose anchor positions, but do not modify live definitions or saved sites.
- R5 reference remains static/uncommitted. Test real extracted PNGs at common projection/scale on recovered exact R5 modules if available. If only a flattened R5 image is recovered, explicitly label a static overlay diagnostic, not modular acceptance. Check clashes with roads/objects and display bounding ground polygons; no generated scene as QA. Review all seven scales before extending to other architecture families.

Status: FOOTPRINT DESIGN LOCKED / NEW ATLAS PRODUCTION PENDING. No change to runtime code, Save, economics, upgrade availability, existing occupancy, or prior accepted assets. No merge main, no Codex Cloud, no paid external service.

## AT07 — SIMPLE 2D FIXED FOOTPRINT LOCK (owner selection A, 2026-12-05)

Owner cancels progressive hall plot growth and chooses direct 2D sprite production, not a 3D-to-2D pipeline. This section supersedes the prior growing Grand Sect footprint lock for future Đại Điện art/design ONLY. Seven appearance milestones remain 1/10/20/30/50/75/100. Every grade uses the same proposed-design 11×7 logical plot (77 cells; projected ground bounds 450×234 at zoom 1), same coordinate projection (25(x−y),13(x+y)), stable entrance side and calibrated ground anchor. Distinguish styles by roof silhouette, architecture, material, color and ornament rather than required growth or simple recolor. Height and roof overhang may vary within tested clearance. Art may occupy a subset of the plot. Do not resize the footprint at an upgrade. The existing live hall footprint remains 7×5 until separately authorized implementation; no code or Save changes. Do not silently convert existing plots, move assets or grant land.

Use direct 2D art: source atlas of complete independent hall sprites (first four levels 1/10/20/30, then remaining three 50/75/100); crop alpha, measure ground contact and orientation, use uniform scale and register pivot/entrance, composite actual PNGs at map scale and reject mismatches. No single-building generation, no 3D tools, no new studio, no hand-assembled procedural placeholder as finished art, no baked scenery or exterior roads, no generated map/report as evidence. Colorful original Guofeng; exact palette and names remain art choices. Effects separate. The earlier guide and modular kit are historical experiments, not accepted art or fixed-plot production sources. Keep R5 actual screenshot overlay explicitly static if source compositor remains unavailable. No gameplay, Core, Save, main merge, Codex Cloud or paid external service. Owner visual approval and actual runtime evidence remain separate gates.

Status: FIXED FOOTPRINT DESIGN LOCKED / ART PILOT PENDING.
