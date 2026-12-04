# P3 — MAP / TERRAIN / ENVIRONMENT VISUAL AUTHORITY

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
