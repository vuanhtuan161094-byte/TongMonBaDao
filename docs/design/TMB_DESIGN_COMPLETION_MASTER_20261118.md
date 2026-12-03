# TÔNG MÔN BÁ ĐẠO — CHỐT THIẾT KẾ TRƯỚC KHI VIẾT THÊM GAMEPLAY (D0)

Ngày lập: 18/11/2026. Repo: \`vuanhtuan161094-byte/TongMonBaDao\`, Draft PR #72, nhánh \`integration/pve-p0-playable-ui-20261103\`.

**Chỉ thị mới:** tạm dừng đưa “đóng vòng chơi P0” thành ưu tiên số một. Ưu tiên hiện tại là **hoàn tất bản thiết kế còn khuyết**, bảo toàn các phần đã được duyệt và tạo hợp đồng dữ liệu đủ rõ cho lần lập trình sau. Tài liệu này **không** yêu cầu chạy lại vòng chơi, không tạo gameplay code, không merge và không điều khiển các chat VFX đang làm việc.

**Phạm vi và mức chắc chắn:** D0 là bản chỉ huy thiết kế. “Đã duyệt” phải có nguồn quyết định gốc; “Đề xuất D1/D4” chưa phải người dùng khóa, kể cả khi đã có công thức mẫu. Không dùng chữ PASS/SHIPPED cho tài liệu. Bách khoa là một nơi tra cứu, không mở trang Wiki hay danh mục QA khác.

> **Current authority 03/12/2026:** D01–D15 latest owner locks and D16 detail/closure index in section I supersede contradictory historical directions in A–H. D0 historical work-package names D1–D6 are not the newer D01–D15 decision numbering. The audit counts in A–H are historical unless reverified below. Design only.

## A. Thứ tự hoàn thiện thiết kế — không phải thứ tự lặp QA

| Gói | Hệ | Thiết kế cần đóng | Đầu ra kiểm được | Nguồn | Thứ tự |
|---|---|---|---|---|---|
| D1 | Nhân vật & hiệu ứng | Tâm Tính, 101 đặc tính, 24 Thiên Mệnh, 14 Thể Chất, 5 Huyết Mạch | Gốc chỉ số → điều kiện → kênh tác động → event thật → xung đột → kết quả, không sửa Tam Căn/Tứ Tính | D1_CHARACTER_EFFECT_DESIGN_CANDIDATE_20261118.md | Đầu tiên |
| D2 | Công trình & nâng cấp | 8 loại runtime, 26 loại trong cây (20 chưa đăng ký) | Từng nhà: mục đích, Lv1, slot, 10/20/30/50/75/100, đầu vào, đầu ra, chi phí/mốc, liên kết nghề và nguồn vật liệu | P3_7_BUILDING_TREE_SPEC.md | Thứ hai |
| D3 | Nguyên liệu → vật phẩm → đan | 630 vật liệu thiết kế; 270 tuyến nguồn; 476 mã đan; 119 recipe IDs | Mỗi item có ID, nguồn nhận hợp lệ, yêu cầu nghề/nhà/cấp, công thức, thời gian, số lượng, sử dụng, tiêu hao | P3_7_LONG_TERM_SECT_ECONOMY_HUNTING_SPEC.md | Thứ ba |
| D4 | Trang bị & đồ bộ | 10 ô +3 Phù +2 Pháp Bảo; 12 phẩm; 24 bộ; 9 chu trình rèn/nâng | Đóng transaction 1 đơn rèn, tiếp đến nâng/tẩy/thăng/kế thừa/chân văn; không sửa luật chiến đấu V2 | D4_FORGE_TRANSACTION_DESIGN_CANDIDATE_20261118.md | Thứ tư |
| D5 | Tu luyện & kinh nghiệm | 30×10 Tu Vi +30×10 Luyện Thể, đột phá, nguồn EXP | Xác nhận công thức EXP & tỷ lệ; giao nhiệm vụ mỗi nguồn; không thêm Tâm Cảnh trước khi chốt D1 | REALM_LADDER_V2_SPEC.md | Thứ năm |
| D6 | Chiến đấu, kỹ năng, môn phái | 36 nhánh, 2.196 node V6.3; P1/P2 pending owner | Khóa mô tả hành động/hiệu ứng, nguồn debuff/buff, AI, cooldown, tầm, mục tiêu; phân biệt catalog và live | COMBAT_SKILLS_V2_SPEC.md | Thứ sáu |

**Nguyên tắc:** Hoàn thành về **nội dung thiết kế** nghĩa là từng chức năng có quy tắc đầu vào, điều kiện, output, xung đột, hành vi khi thiếu tài nguyên, cấp, giá trị và trạng thái chưa có consumer. Hoàn thành **mã game** là giai đoạn khác, không gắn PASS lẫn nhau.

## B. Quy ước chuẩn cho mọi chức năng trong Tàng Kinh Các

Mỗi tính năng/bản ghi có ít nhất:

- \`identity\`: ID bất biến và tên tiếng Việt.
- \`design_state\`: \`APPROVED\` (đã duyệt), \`DESIGN_CANDIDATE\` (đề xuất có công thức cụ thể), \`DESIGN_OPEN\` (còn quyết định), \`DESIGN_DEFERRED\` (chủ động hoãn).
- \`implementation_state\`: \`NOT_CODED\`, \`DATA_ONLY\`, \`CODED_GATED\`, \`CODED_QA_PENDING\`, \`VERIFIED_RUNTIME\`. **Không đồng nhất với trạng thái thiết kế.**
- \`consumer\`: hành động nào sử dụng thật, có/không có callback.
- \`trigger/output\`: bắt đầu, hoàn thành, trả kho, nhận EXP, gây sát thương hoặc thay đổi lịch.
- \`dependencies\`, \`source_path\` và \`missing_decisions\`.
- \`evidence\`: spec gốc, mã hiện có và bằng chứng test đúng SHA **nếu thật sự có**.

Không cộng số lượng “ID vật phẩm đã khai báo” thành “vật phẩm đã chơi được”; không phát hành thiết kế chưa duyệt như nguồn sự thật gameplay.

## C. Những vấn đề phải chốt trong D1 — Nhân vật

**Khuyến cáo D1 mới nhất:** bản kháng +8 điểm % từng bị gọi nhầm là đã duyệt. Người dùng đã đề nghị trần 50 điểm % và tăng hiệu quả hoạt động Tu Luyện sẵn có; numeric slope chưa chốt. Tham chiếu `docs/design/D1_MIND_NATURE_V2_EFFECT_CONTRACT_20261118.md`.

**Đã duyệt:** 7 chỉ số nền; Tư Chất +0,25% Tu Vi tự nhiên mỗi điểm; Căn Cốt +0,20% EXP Luyện Thể mỗi điểm; Thông Tuệ +0,15% XP học; Tiềm Lực +0,05% hệ số tiềm năng; các đặc tính V2 **không có cấp chung**; không tự sửa chỉ số nền bẩm sinh qua buff; 101 định danh đã có trọng số sinh, 9 đặc tính hệ cũ là bộ khác.

**Cần đóng:** Tâm Tính hiện chưa có consumer gameplay; không vội tạo thêm hệ 300 tầng. **Đề xuất D1:** Tâm Tính chỉ quản lý ổn định tinh thần/gián đoạn/kháng hiệu ứng tinh thần **khi có sự kiện hợp lệ**. Tâm Cảnh 6 cấp chỉ là **đề xuất riêng**, không tự mặc định là hệ thứ ba hay được cộng EXP/s.

41 đặc tính có kênh thiết kế, 12 còn phụ thuộc, 48 mới chỉ là ý tưởng/hệ số tham khảo; không tự bật lợi ích của đặc tính hai mặt khi cái giá chưa có nguồn sự kiện. Từng đặc tính phải được gắn consumer và điều kiện thật. Trạng thái đang kiểm kê tại \`wiki/data/trait_effect_audit.json\`.

Các quyết định mở gồm cách áp dụng Tâm Tính, biến cố tinh thần (nếu có), mốc tu tâm, điều kiện bộc lộ/khắc phục đặc tính, 48 cơ chế đề xuất và chống chồng kênh buff quá mạnh.

## D. Những vấn đề phải chốt trong D2 — Công trình

**Đã duyệt:** cây **26 loại** dài hạn; mỗi instance tối đa Lv100; milestone thiết kế 10/20/30/50/75/100; Linh Mộc + khoáng liệu + linh thạch là nhóm tài nguyên thường; vật liệu đặc biệt ở mốc; công trình hỗ trợ săn quái/phát triển đệ tử, không phải một cửa sổ bảng tính độc lập.

**Hiện có mã:** 8 loại, trong đó 6 trùng cây 26 và 2 loại riêng (Rèn Thân Đường, Dẫn Tiên Đài). Chưa có loại \`Kho Tông Môn\` trong \`BuildingSystem.DEFINITIONS\` dù WarehouseSystem có mã độc lập; **không được tạo kho dữ liệu thứ hai**.

**Thiếu thiết kế cần đóng theo từng công trình:** (1) cấp/giới hạn sở hữu, (2) chức năng Lv1, (3) tăng tiến mỗi cấp, (4) từng mốc 10/20/30/50/75/100, (5) vật liệu đặc thù có nguồn thật, (6) nhân công, (7) giao diện chọn/chính sách, (8) nơi kết quả về kho/hồ sơ/chiến đấu. Các quy tắc đã có trong spec gốc được kế thừa, **không viết lại khác số**.

| Công trình | Kiểm kê code | Tình trạng nâng cấp | Nguồn thiết kế |
|---|---|---|---|
| ĐẠI ĐIỆN | Đã có mã loại công trình | Có luật nâng cấp có điều kiện | docs/P3_7_BUILDING_TREE_SPEC.md#L282 |
| KHO TÔNG MÔN | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L361 |
| ĐỆ TỬ XÁ | Đã có mã loại công trình | Có luật nâng cấp có điều kiện | docs/P3_7_BUILDING_TREE_SPEC.md#L430 |
| LINH ĐIỀN | Đã có mã loại công trình | Có luật nâng cấp có điều kiện | docs/P3_7_BUILDING_TREE_SPEC.md#L479 |
| MỎ LINH KHOÁNG | Đã có mã loại công trình | Có luật nâng cấp có điều kiện | docs/P3_7_BUILDING_TREE_SPEC.md#L559 |
| LINH LÂM | Đã có mã loại công trình | Có luật nâng cấp có điều kiện | docs/P3_7_BUILDING_TREE_SPEC.md#L621 |
| TU LUYỆN ĐÀI | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L674 |
| MẬT THẤT | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L730 |
| Y QUÁN | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L793 |
| LUYỆN ĐAN ĐIỆN | Đã có mã loại công trình | Có luật nâng cấp có điều kiện | docs/P3_7_BUILDING_TREE_SPEC.md#L853 |
| LUYỆN KHÍ ĐIỆN | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L915 |
| SĂN YÊU ĐIỆN | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L973 |
| HẬU CẦN ĐIỆN | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L1036 |
| CỔNG TÔNG MÔN | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L1096 |
| PHƯỜNG THỊ | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L1147 |
| PHÙ LỤC ĐIỆN | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L1208 |
| TRẬN PHÁP ĐIỆN | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L1253 |
| NGỰ THÚ VIỆN | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L1295 |
| DIỄN VÕ TRƯỜNG | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L1346 |
| TÀNG KINH CÁC | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L1394 |
| TỬU PHƯỜNG | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L1449 |
| LINH TRÙ PHÒNG | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L1474 |
| HOA PHƯỜNG | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L1496 |
| HỒNG TRẦN PHƯỜNG | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L1518 |
| ĐẤU GIÁ CÁC | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L1546 |
| CHÍ BẢO TÔNG MÔN | Chỉ có bản thiết kế | Chưa có luật nâng cấp trong runtime | docs/P3_7_BUILDING_TREE_SPEC.md#L1578 |
| Rèn Thân Đường | Đã có mã loại công trình | Nâng cấp bị chặn | godot/src/simulation/building/building_system.gd |
| Dẫn Tiên Đài | Đã có mã loại công trình | Không nâng quá Lv20 | godot/src/simulation/building/building_system.gd |

**Quyết định ưu tiên đặc biệt:** Rèn Thân Đường đã khóa Lv1 = 2 slot, 1 Linh Thạch + 1 phút mô phỏng → 1.500 EXP Luyện Thể nền; nhưng **chưa khóa chi phí và lợi ích nâng cấp**. Dẫn Tiên Đài bị chặn quá Lv20; muốn mở cần hợp đồng tiến trình tông môn. Không tự bịa công thức để bypass gate.

## E. D3 — Chuỗi nguyên liệu và chế tạo

**Giữ nguyên:** 630 ô vật liệu là thiết kế; hiện chỉ **11/630 đăng ký**, **619 chưa** (112 preserved chưa đăng ký, 507 mới đề xuất/chưa có provenance). 270 tuyến nguồn mới là profile **thiết kế**, không phải 270 site có thể farm. Đã có 34 tài nguyên nền tổng hợp các loại khác; 34 ≠ 630. Không tạo nguồn rơi ảo.

**Đan:** 476 ID theo phẩm/cảnh giới; 119 ID công thức; chỉ **8 họ-cảnh giới** có recipe body tương ứng 32 biến thể phẩm, **444 mã chưa có công thức**. Phân biệt \`item_identity\`, \`recipe_definition\`, \`producer_route\`, \`consumable_effect\` và \`UI_access\`.

Quy tắc thiết kế cho mỗi nguyên liệu mới: nguồn gốc ID / bậc / khu vực/loại quái/cây/mỏ / nghề và công trình / chu kỳ / số lượng / tỷ lệ/giá / nguồn thay thế có thật / người tiêu thụ. Nếu chưa có tài liệu provenance hoặc consumer, gắn \`DESIGN_OPEN\` thay vì tự dựng 270 site.

Luồng chuẩn: producer có thật → Warehouse hiện có → công thức xác định → job One Active Job → trừ nguyên liệu đúng lần → sản phẩm/EXP nghề → vật phẩm dùng được. Đây là **hợp đồng dữ liệu để thiết kế**; không phải yêu cầu quay lại P0 hay cấp phép chỉnh gameplay trong đợt này.

## F. D4 — Trang bị và đồ bộ

**Đã duyệt:** 10 ô thường + 3 Phù + 2 Pháp Bảo; 4 ô vật phẩm tiêu hao; 12 phẩm; tối đa 6 dòng thường + 2 dòng hiếm + 1 ô Chân Văn ở Chí Tôn; 24 bộ (18 chiến đấu, 6 nghề) có 4 mảnh, mốc 2/3/4; không có set Chân Văn Cộng Hưởng, không tự tạo skill khi mặc set. Đạo tu/thân thể quyết định tính hợp lệ trang bị như spec.

**Chưa khóa:** kết quả 1 đơn rèn, tỉ lệ ra phẩm/dòng, cấp cường hóa tối đa, tiêu hao các công đoạn, tẩy/tinh luyện/thăng phẩm/kế thừa, vật phẩm nguồn, tỉ lệ rơi và 80+ dòng phụ. Thực hiện bản D4 ứng viên để người dùng chốt; không âm thầm xem bản ví dụ như người dùng đã duyệt. Phù/Pháp Bảo chuyên biệt **không gộp vào 10 ô thường**.

## G. D5/D6 — Tu luyện, chiến đấu, kỹ năng và VFX

- Tu Vi và Luyện Thể 30×10 đã là trục chính; không dựng hệ tu luyện thứ ba khi chưa duyệt. Tâm Tính/Tâm Cảnh không được tăng trực tiếp tỷ lệ đột phá hoặc nhân hệ số EXP ngoài quyền điều kiện hợp lệ.
- Combat V2 và 36 nhánh / 2.196 node V6.3 phải giữ P1/P2 design/effect identity; V6.3 mặc định OFF. Số kỹ năng trong catalog không đồng nghĩa kỹ năng đánh được.
- VFX là nghệ thuật cần phê duyệt riêng; không sửa VFX hiện tại trong giai đoạn chốt thiết kế hệ thống. Các chat VFX tiếp tục theo quyền sở hữu file riêng.

## H. Quyết định để khép thiết kế, không phải checklist QA

| Gói | Cần sản phẩm thiết kế cuối | Khi nào được đánh dấu DESIGN COMPLETE |
|---|---|---|
| D1 | Ma trận từng chỉ số/đặc tính với trigger, consumer, tác dụng, xung đột | 101/101 có quy tắc cụ thể và các điều kiện phụ thuộc hoặc quyết định hoãn rõ ràng |
| D2 | 26 công trình + 2 ngoại lệ: cấp/mốc/nhân công/đầu vào/đầu ra/giá | Không còn mốc nâng cấp hứa hẹn nhưng thiếu điều kiện hoặc nguồn vật liệu |
| D3 | Provenance của vật liệu, nguồn farm, BOM 30 cảnh giới, 476 đan | Không tạo ID giả; ID thiếu nguồn ghi chặn/hoãn minh bạch, không phát hành thiếu vòng đời |
| D4 | 9 hợp đồng rèn/nâng/sở hữu/phân giải và 24 bộ/12 phẩm | Đủ hành động, ràng buộc, tỉ lệ mẫu và chống duplication, nội dung numeric duyệt riêng |
| D5 | Cảnh giới/đột phá/XP/cơ chế trụ cột | Có bảng định lượng duy nhất, không trùng authority |
| D6 | 36 nhánh kỹ năng, buff/debuff, VFX semantics | Skill effect thật được mô tả, loại khóa được gắn trạng thái, không bịa số hoặc art PASS |

**Điểm chốt:** thiết kế hoàn chỉnh trước khi giao coding. Không thêm một chiến dịch “đóng P0” mới. Tàng Kinh Các chỉ trình bày hai trục tách biệt **Thiết kế** và **Triển khai**.

## I. D16 — TOTAL DESIGN & DATA CLOSURE — 2026-12-03

**Current controlling index:** D01–D15 owner directions are locked; D16 detailed data/design closure is OPEN. At source HEAD `f4a8a8fc6dee1b45af344f1841042326a4cb7a2a`, fetched all 12 canonical documents and parsed the 15 owner-lock sections: 285 rows, 285 distinct decision IDs (1..285), no missing/duplicate ID. This verifies presence and option labels, not implementation or all effects. Non-C choices: 4B, 5B, 9B, 31B, 32B, 33B, 34A, 36B, 47B, 128B, 266B. All others C, including 234C. Keep the original decision tables in their source documents; this is an index, not another copy of authority.

| Group | IDs | Canonical source | Locked direction | Remaining detail blocker |
|---|---|---|---|---|
| D01 | 1–10 | [Source](../P3_7_TIME_SPEED_COOLDOWN_SPEC.md) | Actor movement, real arrival and one job | Route graph, travel durations, physical interaction points |
| D02 | 11–30 | [Source](../DISCIPLE_CHARACTERISTICS_STAT_FRAMEWORK_V2.md) | Life AI, needs, mood, safety and assignment | Need curves, state priorities, interruption/refund rules |
| D03 | 31–45 | [Source](../DISCIPLE_MASTER_SCHEMA.md) | Seven foundations, manual major breakthrough/allocation, lifespan | Quality thresholds/migration, age/lifespan, rescue and rebirth, Body gates |
| D04 | 46–65 | [Source](../P3_7_LONG_TERM_SECT_ECONOMY_HUNTING_SPEC.md) | Organization, offices, eligibility, budgets | Office permissions, capacity, promotion/compensation |
| D05 | 66–85 | [Source](../P3_7_TIME_SPEED_COOLDOWN_SPEC.md) | Parcels, local physical stocks, routes and transit | Location ledger, capacity, road/vehicle tables, old layout migration |
| D06 | 86–105 | [Source](../P3_7_PROFESSION_WORK_MODIFIER_SPEC.md) | Independent profession XP, specialization, mentoring | Role registry crosswalk, tool/specialization consumers |
| D07 | 106–125 | [Source](../P3_7_RESOURCE_STORAGE_GROWTH_DATA_MODEL_SPEC.md) | Real sources, seed, reserves and conservation | Per-ID source/consumer crosswalk, quantities and regrowth |
| D08 | 126–145 | [Source](../P3_7_BUILDING_TREE_SPEC.md) | Lv1–100, uninterrupted upgrades, orders, crop phases | Each building/slot/milestone/recipe and seed lifecycle, initial start |
| D09 | 146–165 | [Source](../P3_7_LONG_TERM_SECT_ECONOMY_HUNTING_SPEC.md) | One currency, funded income, bounded tax, trade | Wages, demand, tax precedence, funded counterparties |
| D10 | 166–185 | [Source](../TECHNIQUE_V2_SPEC.md) | Six grades, 1+2, archive, mastery, authored successors | 12-school/path mapping, complete source/learning/consumer records |
| D11 | 186–205 | [Source](../P3_7_BUILDING_TREE_SPEC.md) | Q1–Q4, shared satiety, knowledge and physical production | 111 unsourced BOMs, additional special families, eligibility and quality rules |
| D12 | 206–225 | [Source](../WEAPON_EQUIPMENT_V2_SPEC.md) | 10 ordinary +3 Phù +2 Pháp Bảo; 24 sets; no destruction on enhancement failure | Nine forge operations, numeric tables, special item content |
| D13 | 226–245 | [Source](TMB_MONSTER_BOSS_V2_DESIGN_LOG.md) | M01–M13, real expedition, direct XP + essence | Source-specific XP budget, contribution, seven monster kits/loot, persistent boss life |
| D14 | 246–265 | [Source](../DISCIPLE_V2_DESIGN_LEDGER.md) | Meaningful event luck, fate, choice and provenance | Event registry, faction/season consumers, outcomes/expiry |
| D15 | 266–285 | [Source](../REALM_LADDER_V2_SPEC.md) | One-disciple start, 30x10 independent tracks, bounded offline direction | Start solvency, milestone scenario rates, ascension/Body gates, offline cap |

### I.1 Conflict resolution register (latest owner choices prevail)
- D03 31B–33B: seven permanent foundations; quality thresholds/migration OPEN; mind_nature +0.10 pp effect resistance per point cap +50 pp, +0.05% CULTIVATE efficiency per point cap +25%; D02 mood separate. Historical D1 candidate labels above are superseded for those slopes, not other unapproved traits or Tâm Cảnh. No third realm progression.
- D03 34A: every **major** Tu Vi attempt explicit owner action, minor floors automatic. D03 36B: owner allocates permanent improvement resources. AI purchases, delegation, event choice and offline work cannot override those locks. Preserve special destiny gates and distinguish lifespan extension/rebirth from ordinary Injury recovery.
- D05/D07/D08/D13: supersede fixed-only layouts, instant transfer and no temporary bag. One ownership authority, location-aware available/reserved/carried/worksite/consumed stocks; one unique actor and one job; no teleport by UI. D08 126C removes all-Lv100 prerequisite; 128B full pre-upgrade functions at every upgrade, new capability only at completion; 131C releases worker in passive crop growth. D07 118C seed conservation. No double work XP, growth or yield.
- D09: internal payments are transfers, external sources/sinks require authorized receipt; maintain 0–100% tax bounds, no private gear title, no unfunded wages or credit. D06 speed modifies active duration once. D11 shared 1,000,000 daily satiety and fixed +X; D12 item enhancement non-destructive with numeric cap OPEN, no ordinary-gear/Phù/Pháp Bảo merger. Older candidate deterministic grade promotion is not D12 approval; use explicit recipe-specific outcome. No PL/Pham Luc.
- D13 234C supersedes old no-direct-kill Tu Vi statement: separate actual direct reward budget and essence absorption budget; no duplicate payout. D13 236C preserves no generic Body EXP per kill. Natural 1000/minute and Chuyên Tu x2 remain. M08 independent Boss life and M09 one loot manifest; no fake viewed/offscreen settlement. D15 281C offline eligibility/cap still OPEN; do not grant closed-client kills by analogy to offscreen.
- D15 266B exactly one starter disciple, existing saves not reset; existing starting assets and recruitment funding require source audit. D15 268C freezes current EXP requirements pending separate approval. Keep 30 tiers, 300 floors per track, ordinary soft map access, no extra ascension realm. 
- Latest AGENTS correction fixed real-time action factor 1.5, no player x2/x3 or time-scale/reward multiplier. WEB ONLY, ONE GAME, no merge, no rig/Codex Cloud, preserve existing visual gates. Historical Windows/Android release commands in checkpoint are not current platform authority.

### I.2 Directly re-read database/code evidence at audit HEAD
| Source | Verified observation | Limitation |
|---|---|---|
| godot/src/simulation/building/building_system.gd | Eight type constants; four profession constants mining/forestry/alchemy/herbalism in this file. Explicit mine options 4, forest options 4; SX_V55 gated bulk plans 5. | Not full profession registry; no proof every building operation valid. Historical 26-type tree/2 extras crosswalk needs dedup. |
| docs/design/PVE_BAL01_119_RECIPES_CANDIDATE_20261110.json | 119 entries; 8 CODED_SOURCE_BACKED_BOM, 111 DESIGN_ONLY_UNSOURCED. | Snapshot design evidence; r3+ disabled, not live verification. |
| godot/src/simulation/combat/monster_catalogue_v2.gd | 7 definitions; 3 loot_ready true, 4 false; actor factory initializes behavior_ready=false. | Separate battle AI can exist; no claim all seven have complete live AI/loot. |
| godot/data/combat/monster_species_catalogue_200_v1.json | 200 species, 32 map refs, 90 proposed materials, 90 proposed recipes, status AUTHORED_DATABASE_NOT_ACTIVATED. | Candidate, not target quota; reconcile against 60 families and 30 main maps, no blanket activation. |
| wiki/data/trait_effect_audit.json | 101 V2 trait rows, 9 legacy rows, sourceAtAudit 2026-11-18. | Historical effect audit, not 101 live effects. |
| godot/data/presentation/tmb_skill_lore_v1.json | 12 schools, 36 branches, 420 families, 2196 nodes. | SK01 narrative index only; not source availability, mechanics or art acceptance. |
| docs/design/D4_FORGE_TRANSACTION_DESIGN_CANDIDATE_20261118.md | Nine-operation candidate, explicit candidate grade odds, +10 cap, salvage values. | Those numbers remain unapproved under D12; no activation. |

Historical 630 material slots/11 registered in old crosswalk/270 routes, 159 manuals, and 26 building tree are prior audits, not fresh total registry measurements. Direct fetch attempts for ResourceRegistry and MedicineCatalogueV2 at guessed paths failed (404); GitHub PR filenames cap at 3000, not full recursive tree, search is default branch. Full current registry, NewGame factory, actual producer/consumer graph and every runtime file remain unaudited. Do not infer missing implementations from unavailable path. No destructive file consolidation authorized without full dependency inventory.

### I.3 Shared data contracts for detailed closure (derived invariants, not new runtime schema)
Use existing identities and canonical files. Each record must specify stable ID, exact source and eligibility, consumer, inputs/outputs, quantities, timing, costs, capacity, condition, result/roll ownership, failure/cancel behavior, delivery, provenance and design/implementation state. Missing detail = OPEN/GATED. No arbitrary new material IDs, generated balance coefficients or dummy functions. For inventory-producing actions:
1. Plan and validate eligibility/location/stock/budget/capacity.
2. Reserve actual inputs and assign one worker/job. Freeze transaction identity and authorized RNG ownership; no roll on UI view.
3. Travel and receive inputs, process valid stages over elapsed time. Consume precisely at authored stage, retain remaining reservation on pause or release on cancel.
4. Resolve one outcome, including defined failure/residue when applicable. Move physical output to cargo/worksite; only valid delivery makes it spendable.
5. Settle once with stable job/output/receipt identity. Save/load, cancel, retry, view and offline continuation cannot duplicate output, money, XP or history.

Separate kill receipt, loot delivery and essence absorption. Separate sect archive, personal knowledge and active effect. Separate item template and unique instance; one item assignment at a time. Source table cannot declare an activated record if producer, delivery or consumer is missing. Protect starting path from circular dependencies.

### I.4 Quantitative progression baseline, exact arithmetic (not new balance)
Current frozen per-realm requirements sum to 10,000,000 through realm 1, 367,400,000 through realm 10, 4,376,300,000 through realm 20, 48,130,600,000 through realm 30. At unmodified 1000/minute continuously, 6.9444 / 255.1389 / 3039.0972 / 33424.0278 simulation days respectively; with Chuyên Tu x2 and no other modifiers, 3.4722 / 127.5694 / 1519.5486 / 16712.0139 days. These are mathematical lower bounds for the stated single-source scenario excluding major gates, time off, resource/fatigue constraints, not predicted playtime. Do not alter requirements. For each progression band, derive ordinary/optimized/invested scenarios from actual allowed sources and constraints: natural rate, activity allocation, direct-kill reward budget, Tinh Nguyen consumption, pill supply and saturation, rare events, gate waiting/failure, supply/price and age. No assumption about offline accrual or target dates.

### I.5 Remaining work order within D16 (no new directory/version or gameplay)
| Work | Deliverable and closure condition |
|---|---|
| D16.1 one-disciple starter | Audit NewGame, initial buildings/assets, Residence/recruit cost, eligibility and ECO-01. Write timed state-by-state path with exactly one starting worker until second recruitment, one main job, actual funded transfers, balances and no dependency cycle. Preserve historical saves. If existing source insufficient, expose specific owner decision rather than invent capital. |
| D16.2 resource/production graph | Source-to-consumer crosswalk of live registry plus candidates; close 8 existing BOMs with crop/haul/supply and extend to useful realm bands only. Each required material and recipe source must be reachable. Audit 26 tree and 2 exceptions, D08 operation schedules and D06 profession roles. |
| D16.3 character and growth | Seven-foundation quality thresholds, all relevant existing trait/destiny/physique/root consumers or explicit defer, Body deterministic gate packages, lifespan and rescue/rebirth rules; no extra permanent free buffs. |
| D16.4 equipment/knowledge | Close one beginner forge order and one upgrade using real inputs; complete nine operation contracts, grade/affix tables, set/Phù/Pháp Bảo consumer crosswalk and learning/transmission routes. Candidate numeric balance must be clearly labeled. |
| D16.5 PvE/expedition/events | Seven existing species + named Boss paths first, 60-family ecology planning, actual material and transmission use, separate XP/essence budgets, contribution/support/heal eligibility, persistent life and event receipts; no automatic 200 activation. |
| D16.6 progression/economy | Funded ordinary, optimized and invested scenarios for early/mid/end game, prices/wages/stock/production/logistics/satiety, no positive material loops; explicit offline cap and clock policy. |
| D16.7 integration closure | Resolve source/consumer and dependencies, consolidate existing docs and data, retain stable IDs and Save migration plan; full current tree/dependency inventory needed for any deletion. Deliver canonical design matrix and list only truly unresolved approvals; gameplay integration only after explicit owner authorization. |

D16.0 decision index and initial source audit COMPLETE at this audit scope. D16.1–D16.7 OPEN; do not mark full D16, M14–M16/P0-A or game as closed. No gameplay, numeric balance, assets, Save, new branch, file deletion, release activation or merge in this commit.

### I.6 D16.1–D16.7 first continuous closure pass — 2026-12-03

Latest owner command: execute D16.1–D16.7 continuously, keep 285 decisions, commit each group in the existing repo, no gameplay. This pass produced source-backed contracts and a design-data supplement, NOT complete 30-realm design. No new files, branches, release flags or code.

| Group | Delivered existing authority / commit | Residual blocking closure |
|---|---|---|
| D16.1 | [Realm ladder](../REALM_LADDER_V2_SPEC.md) — 92921348: one founder, actual free candidate arrival path and funded vein, conditional 1->2 sequence | Actual NewGame factory/flags/inventory, route and early needs; no runtime acceptance. |
| D16.2 | [119-recipe catalogue](PVE_BAL01_119_RECIPES_CANDIDATE_20261110.json) — 529afd65: eight source-backed BOMs, 32 actual grade-mode crosswalks, 8 ingredient routes | 111 unsourced recipe families, complete source graph for 34 static entries/26 building types+2 exceptions, seed/physical production and all milestones. |
| D16.3 | [Body spec](../BODY_CULTIVATION_V2_SPEC.md) — 29819d02: verify 29 manifest rows, all 19 registered IDs, base-price calculation, current market route versus historical C–H blocker, seven-foundation threshold comparison candidate | Natural high-realm sources, affordability, quality migration/distribution, lifespan, all trait/fate effects. |
| D16.4 | [Existing forge candidate](D4_FORGE_TRANSACTION_DESIGN_CANDIDATE_20261118.md) — 6f6afc3c: five legacy source BOMs, first forge transaction and nine-operation constraints, 159 codex/154 warehouse rows/0 drop profiles | V2 recipe/template/affix/base stats/time, enhancement caps and prices, all blueprint/manual sources, special item details. |
| D16.5 | [PvE log](TMB_MONSTER_BOSS_V2_DESIGN_LOG.md) — 811e78a1: actual three loot tables and D13 XP ownership conflict/receipt proposal | Tinh Nguyen IDs and budget, contribution weights, other four species loot, 60-family source roster, named Boss lifecycle/schedules, events. |
| D16.6 | [Economy/progression](../P3_7_LONG_TERM_SECT_ECONOMY_HUNTING_SPEC.md) — 39d1b172: exact source-based arithmetic for first realm, 239 illustrative pill batches, Body 29-gate base cost 29,603,010 LT | Real multi-band source/sink/duty-cycle scenario measurements and final numerical approvals, offline policy. |
| D16.7 | This consolidated index and evidence boundaries | Full recursive tree/dependency graph still unavailable; no destructive move/delete. Remaining details above cannot be called closed. |

Source audit corrections: exact paths now recovered for ResourceRegistry (godot/src/simulation/resource/resource_registry.gd), MedicineCatalogueV2/SpiritCropRegistry/AlchemyRecipeRegistry/MedicineResourceSourceV1 (godot/src/simulation/building/). Verified 34 static definitions, generated 476 medicine IDs and code-loaded qualifying V63 archive records; do not add candidate counts as live registered materials. Verified 8 authored r1/r2 recipes, explicit grade mode adds wood to heal and ore/wood to tuvi; do not conflate legacy one-pill recipes and 36/6-output explicit-grade batch or optional bulk mode. ResourceRegistry has old realm_rank labels inconsistent with V2 indices; reconcile individually, retain stable IDs. Linh Tuy paid NPC base14 LT, restock target40, shared quota; not continuous kill loot. Body gate transaction current readiness supports C-H via EconomySystem market, so earlier blanket unavailable claim is stale, but affordability and natural source coverage still open. Existing P0 kill reward Body25 and party40% are explicit migration conflicts with D13; no gameplay changed. Existing legacy EquipmentSystem 3 slots and 5 recipes not proof of V2. 

Consolidation policy: update canonical sources rather than copying their decision tables. Do not discard historical evidence or move runtime files while full dependency inventory unavailable. The previous D16.0 check verified 285/285 unique IDs; this pass appends source contracts and changes only the existing design JSON supplement and existing documents, no owner-choice row overwritten. D16 remains OPEN. P0-A remains OPEN. No tests run for these design-only edits and no Godot PASS asserted.

Next priority: close the real early-world source/consumer and balance loop (D16.1/2/3/4/5 dependencies), then expand useful realm bands, rather than fabricate 111 recipes or dozens of inaccessible sources. Owner decisions on genuinely unresolved numeric rules should be grouped with source-backed alternatives. 

### I.7 D16 TOTAL CONTENT DATABASE CLOSURE — candidate data delivery

2026-12-03. Owner requested actual content database completion without gameplay, retain 285 decisions and existing identities. This pass delivered concrete candidate data (not final approval or release). Source code, runtime JSON and original recipe entries unchanged; only existing design documents/JSON supplemented.

| Area | Commit | Concrete result | Remaining limitation |
|---|---|---|---|
| Alchemy/resources | b67e067f | 111 additional candidate BOM families, 444 grade BOMs; 8 existing code-backed families/32 grade crosswalks preserved = 119/476 design BOM coverage. 65 distinct ingredient IDs used in new BOMs: 14 registered, 51 existing proposed. Each has a source candidate and consumer link. | 51 unregistered material IDs, candidate production routes, exact probabilities, processing risks, balance, seed/harvest/delivery remain gated. |
| Monster/Boss | 0bfbc90b | 60 candidate anchor species selected from 200, including 7 legacy; 36 normal/23 elite/1 boss origin, 30 realm route rows, 9 named Boss territory/loot directions. Ordinary r30 supply uses r29. | Species taxonomy, variants, camps, behavior, complete spawn and loot, life schedule, regeneration, reward budgets and rates not final. |
| Equipment | 9be86157 | Normalized 30-tier x10-slot matrix of 300 baseline BOM combinations using existing materials, legacy five recipes retained. | Not 300 individually authored item templates; names, base stats, affix values/odds, 24 set piece specifics, Chân Văn, Phù and Pháp Bảo remain open. |
| Building | 6967f1b5 | 28 functional/facility records including existing Guidance and Body Training, explicit proposed Hall gates, input/output and source links; Chí Bảo collection is not necessarily physical building. | 27 facility entries plus collection, not 28 live types. Detailed milestone keys, service outputs, costs, queues, capacities and seed lifecycle require completion. |
| Transmission | d365f41b | 150 actual manual IDs with nonboss source candidate, existing fragments/cost and optional named Boss route; 9 innate codices protected. | Only three schools in current archive (bow/fist/poison); actual event content and remaining nine schools absent from this crosswalk. Runtime drop_profiles unchanged at zero. |

Data validation from parsing source and design JSON after edits: {"families":119,"concreteCandidate":111,"grades":444,"uniqueAllGradeIDs":476,"unknownIngredientIDs":[],"invalidQty":0,"unknownBoss":[],"unchangedRuntimeEnabled":8}. This is static design reference validation only. No Godot tests or source activation. No extra new resource/species/manual IDs, no new document, no branch or merge. Do not conflate 119 BOM-design coverage with 119 craftable recipes. User-approved decisions unchanged, candidate changes not promoted to owner locks. Remaining D16 content and numerical closure OPEN. Priority next: concrete Nhân Giới source and producer schedules (especially seed stocks, high-band raw inputs, Tinh Nguyen vs Linh Tinh, basic equipment and actual skill rewards), then review rates using production/consumption and meaningful play constraints. Do not create candidate content for the sake of counts.

### I.8 TOTAL RESOURCE ACQUISITION — per-ID source sizing

2026-12-03. Existing design catalogue d16_acquisition now contains 65/65 primary source profiles +10 supplemental profiles, 51/51 unregistered candidate IDs mapped, exact 29 Body gates /19 materials, 56 Q1/Q4 demand-and-capacity cases, and 30 candidate camp addresses. Read back validated zero missing requested/demand profiles, zero invalid candidate probabilities, same eight runtime-enabled recipe families. Commits e3b472cc, efbe803b, a8312639, 4e9c67c7; see [resource authority](../P3_7_RESOURCE_STORAGE_GROWTH_DATA_MODEL_SPEC.md). All new rates, source routes, seed/stock/camp mechanics and timings are candidate designs. This is source coverage, not registered or executable production; no new file or ID.

Capacity sensitivity: Q1 one reference worker exceeds 480 minutes at realms27/28/29; Q4 exceeds at 24/28 realms, realm10 exceeds 120 directed kills, and Q4 realm26–29 exceeds one Hỗn Độn Tủy Hoa node. At realm29 Q4 known workload 827.83 minutes excludes trial, forge, upkeep etc. Need multiple real workers/nodes or lower-grade priority; no automatic boost. Linh Tủy throughput and Body seal trials unmodeled. D16.6 late game pace remains open: locked r30 potion potency 6463 Q1 versus 10.2402B required XP per realm; one 36-pill batch 232668 XP. Need production/consumption and XP target scenario, not arbitrary rate inflation. D16 overall OPEN. No runtime or Godot PASS.


### I.9 TOTAL PROGRESSION & XP BALANCE — numerical design delivery

2026-12-03. Source data in existing [119-recipe design catalogue](PVE_BAL01_119_RECIPES_CANDIDATE_20261110.json), d16_progression_balance. Commits cb5ccb52 (30 realm rates/90 cases), 8bbc5092 (90 supply/finance cases), d327b73c (validation and totals), a78a34d0 (90 conditional sensitivities). Re-read validated 30/90/90, frozen XP sum 48,130,600,000 each track, 29 gate chances, zero invalid scenario time budgets/over-satiety cases, eight enabled recipe families unchanged. Aligned accumulation sums for Tu Vi/Body (simulation days, continuous eligible clock, not actual playthrough): ordinary 423.11/589.51, optimized 312.28/304.36, invested 233.23/197.14; synchronized row-max illustrations 589.51/336.46/249.07. Unmodified-source equivalents Tu Vi 21485.15/16776.83/11555.32, Body 100668.57/54076.98/34844.62. These are reference model sums, not real player duration or lower bound for independently paced tracks. R1–2 unchanged; R3+ candidate source-specific effects, e.g. r30 Q1 potency 3,538,563 vs 6,463 and eligible Body context scale ~742.89. Major coefficient increases require explicit acceptance, actual earned technique, tier-matched source/site, training inputs, D13 Tinh Nguyen identity and receipt, balance migration and income/source closure. No mandatory random events; fixed rewards not multiplied. Candidate rank-gap direct reduction and essence roll separately budgeted. Sensitivity checks illustrate missing eligibility, team sharing, half pills and 8h logged clock; no offline grants. Gate failure assumptions default only, no lifespan/year mapping. Early one-founder start, actual high-tier source eligibility, costs/merchant income, 51 unpriced IDs, Linh Tuy throughput, Body trials and production queue remain OPEN. D16 numeric candidate delivered, D16 total closure NOT complete. No gameplay, Save, assets, merge or Godot test. Next: choose acceptance/revision of source-scale candidates or close economy/production/gear under explicit constraints; do not silently replace owner locks.


### I.10 TOTAL EQUIPMENT DATABASE — D16.4 numerical design delivery

2026-12-03. Retain D12 206–225, Combat V2 locked core formula, all 24 lineage identities and position matrix, frozen XP requirements and 90 candidate progression cases. Design-only files in existing docs/design; new identities scoped to design namespace, not registered gameplay IDs.

| Group | Design database | Commit |
|---|---|---|
| Base | [300 realm/slot templates, 12 grade profiles](D16_EQUIPMENT_DATABASE_BASE_CANDIDATE.json) | 446c7f60 |
| Sets | [24 lineages, 96 distinct named pieces, 2800 tier-piece records](D16_EQUIPMENT_DATABASE_SETS_CANDIDATE.json) | 8dfb9d5f |
| Operations | [123 affix records, 300 template cost records, 3000 enhancement steps](D16_EQUIPMENT_DATABASE_OPERATIONS_CANDIDATE.json) | 61403462 |
| Specials | [12 Chân Văn, 12 Phù, 12 Pháp Bảo, 936 tier variants; 180 additional weapon-family variants](D16_EQUIPMENT_DATABASE_SPECIAL_CANDIDATE.json) | f9b64271 |
| Validation | [Cross-reference and 90 scenario supply comparison](D16_EQUIPMENT_DATABASE_VALIDATION_CANDIDATE.json) | 611fdacf |

Static read-back: 3280 ordinary tier-template identities including set pieces and weapon variants, 39360 normalized grade combinations (eligibility gated, not all obtainable), 4399 total distinct design IDs checked across template/lineage/affix/special identity types; no duplicate, no invalid integer BOM quantity, all 60 used material IDs in existing acquisition profiles, no base template link missing. Three roll distributions sum to 100. No new raw material IDs. 90/90 baseline gear kit BOM matches previous progression model: do not count materials twice. Adding forge workload only, 23/90 exceed one 480-minute reference support worker; maximum 730.80 minutes/day at r29 invested, plus unmodeled work. Baseline kit r1 144 min and 52 LT fees; r30 852 min and 696 LT, excluding materials/transport/needs/wages. Candidate grade1 kit adds 26% ATK, 25% DEF, 27.5% HP of matched realm-floor1 core; grade12 +10 flat only adds 46.64%, 44.85%, 49.34% respectively. No claim against actual monsters. Preserve fixed XP, no automatic tier bonus to special effects, no ordinary affix action generation.

OPEN: rarity/blueprint acquisition with actual named source events, candidate registered material and price closure, specialty grade recipe and exact rare costs, operation cost variations for set and weapon variants, actual weapon requirement tags/attack patterns, complete condition/skill consumer map, worker/building availability and full PvE benchmark. Candidate +10 cap, rates, fees, set values, names, special effect mechanics and r1–2 legacy-material exception require numeric/design acceptance. No runtime activation, Godot PASS, merge, new branch, asset or Save change. D16 total remains OPEN; D16.4 quantitative candidate database delivered but not final balance approval. Recommended next close economy/production/gear source eligibility and then integrated combat benchmarks; do not silently turn candidates into locked data.


### I.11 TOTAL PRODUCTION & ECONOMY BALANCE — D16.2/D16.6 design delivery

2026-12-03. Preserve D01–D15 owner locks, existing live quote/price/receipt authority, 30x10 frozen XP tables, 90 existing progression cases, and D16 equipment database. New documents are normalized design candidates only. No raw material IDs added; no runtime registration.

| Group | Artifact | Commit |
|---|---|---|
| Facility | [28 functions, 27 physical/hypothetical families, 2673 upgrade rows](D16_PRODUCTION_FACILITIES_CANDIDATE.json) | 9b1a321c |
| Ledger/prices | [75 resource reference prices, wages, taxes, reserve policy](D16_ECONOMY_LEDGER_PRICES_CANDIDATE.json) | 980e493a |
| Production | [90 role/site/cash scenarios](D16_PRODUCTION_90_CASE_CAPACITY_CANDIDATE.json) | 03e5e549 |
| Knowledge | [3280 ordinary blueprint routes +936 special routes](D16_ECONOMY_BLUEPRINT_TREASURE_ROUTES_CANDIDATE.json) | 0d7c2ef9 |
| Finance/logistics | [42 conditional surplus-funding cases and 30 route profiles](D16_ECONOMY_FINANCING_LOGISTICS_CANDIDATE.json) | 90e38bd1 |
| Capital | [90 facility and recipe prerequisite scenarios](D16_PRODUCTION_CAPITAL_UNLOCK_CANDIDATE.json) | 9b1103b8 |

Static read-back validation: {"facilities":28,"physical":27,"upgrade_rows":2673,"unique_upgrade_keys":2673,"invalid_qty":0,"material_refs":77,"unknown_material_refs":[],"price_refs":75,"missing_price_for_scenario":[],"scenario_keys":90,"financing_keys":90,"capital_keys":90,"scenario_sets_same":true,"route_count":30,"blueprint_rows":3280,"special_rows":936,"invalid_probabilities":0,"unmodeled_material_kind_rows":0,"conditional_cash_gap_cases":42,"conditional_solutions":42,"existing_quota_possible":3}. 24 source-code reference prices plus 51 shadow prices (not live trade quotes). At reference 480 productive minutes, 37/90 cases require two pooled support workers, maximum 803.96 min/day; three cases need extra finite sites (r27–29 invested: review actual node allocation). 42/90 exceed theoretical ECO01-only net ~958.08 LT/day before travel. All 42 have arithmetic surplus-contract alternatives, only three fit existing sellable catalogue and baseline quota reference; even those require real demand/funds. Remaining 39 need funded buyer and explicit contract eligibility. Example r29 invested gap 9207.49 LT/day, candidate sale of one surplus than_mach_tinh at 17250 LT after gate/production reserves, no live sell authorization. Do not treat external escrow as free minted cash. Additional labor, meal reference and packing accounted, actual merchant travel/source geometry not measured. Current no-buyer branch defers discretionary orders and recomputes progression; not guaranteed old pace.

r30 invested primary capital reference from Lv1: Hall40, Mine70, Alchemy46, Forge88, Field10; 43700 wood, 49881 ore, 4 Tầm Mạch Bàn, 1 Field heart, 322587 LT fee, 19536 active construction minutes. Excludes second sites, residence, parcel/learning/maintenance costs and actual quote overrides. Profession 110 requires 290400 XP; no free learning. One founder start retains free valid Guidance and earned ECO01, no invented capital. Exact facility quotes and actual NewGame factory/flags still need verification. No universal closure of new facilities or all-level availability. Meal/needs, active wage rate, tax default, candidate upgrade prices, contract eligibility, rare reward research costs, route reference travel times require acceptance. Unimplemented beverage/flower/beast/formation/etc goods and actual consumers gated; no fabricated production. Ordinary source identities and source-to-consumer static coverage only; actual registered 51 candidate material IDs, funded merchants, territory/site topology, Body seal trials, rare Boss schedules and final combat benchmark remain OPEN. D16 not final PASS. No gameplay, Save, new branch, merge or Godot tests.


### I.12 TOTAL MONSTER & BOSS DATABASE — D16.5 design delivery

2026-12-03. See [canonical M-series/D13 log](TMB_MONSTER_BOSS_V2_DESIGN_LOG.md#d165--total-monster--boss-database-2026-12-03) and the seven candidate data files indexed there. Combat 60 existing anchors (36 normal, 23 elite, one legacy Boss); 300 numeric difficulty rows, 61 retained signature/other skill references and role traits. World 30 maps, 300 zones, 600 camps, 3000 camp/difficulty rows; 30/30 previous material camp assignments preserved. Nine V63 named Boss lifecycle profiles with 38 original skill references and 45 stat rows; legacy Hac Lang Vuong plus 25 local leader encounter variants, no additional species IDs; 30/30 map coverage. Read-back static reference check: 59/59 monster-material routes and rates, remaining 16/75 other source categories, no unknown loot references, 90/90 direct and essence budgets reconcile previous expectations. Gear research 3280 and special research 936 source routes preserved, rare pool activation gated. Tinh Nguyen item/consumption schema and exact matching Ban Nguyen IDs unresolved; no duplicate XP, direct currency or generic Body kill XP. No gameplay, Save, source rate or XP requirement changes.

Expedition sensitivity: prior 90 cases left zero travel time; new candidate route and preparation/recovery allowance yields 24–51 rather than 45–60 kills. Stochastic supply sensitivity 71/90 cases >480 support min, 6/90 >960, peak 1173.01 minutes, three reference support workers. R29 invested partial treasury obligation rises to 14787.57 LT/day before extra food and actual route costs. Preserve old cases as reference, not verified timelines; re-evaluate funding after skill/technique balance. Actual topology, skills/AI consumers, asset acceptance, material registry, Tinh Nguyen, rare sources and merchant funding remain OPEN; D16 not final PASS. No new raw-material/species registry ID, branch, merge or Godot execution. Recommended next total technique/skill balance then economy and final integration.


### I.13 TOTAL TECHNIQUE & SKILL BALANCE — D16.4/D16.5/D16.6 first quantitative closure pass

2026-12-03. Source head 2fafb6441df63638190080b4519f818144b47ae6; inspected all twelve skill catalogue files, legacy TechniqueSystem, D10, Combat V2, Linh Căn, Lục Duy and D16 encounter/gear candidates. Preserve source runtime files and feature gates, all 285 owner locks, frozen EXP requirements and existing 90 progression cases. No gameplay, Save, new branch, merge or Godot execution.

| Group | Design artifact | Commit |
|---|---|---|
| Cung/Quyền/Độc | [549 source node audit rows](D16_SKILL_NODE_AUDIT_A_20261203.csv) | 9ab8038d |
| Kiếm/Đao/Song Đao/Thương | [732 source node audit rows](D16_SKILL_NODE_AUDIT_B_20261203.csv) | c451dda2 |
| Chưởng/Trận/Triệu Hồi/Chú/Phù | [915 source node audit rows](D16_SKILL_NODE_AUDIT_C_20261203.csv) | e635d7bd |
| Anchor proxy | [8640 direct-only branch cases](D16_SKILL_DIRECT_BENCHMARK_ANCHOR_20261203.csv) | 24bd7831 |
| Boss proxy | [5040 direct-only branch cases](D16_SKILL_DIRECT_BENCHMARK_BOSS_20261203.csv) | 72828fb5 |
| Transmission | [420 family /2196 node earned-source candidate matrix](D16_SKILL_FAMILY_TRANSMISSION_CANDIDATE_20261203.json) | d0f3ee1f |
| Techniques | [6 actual legacy definitions +36 candidate branch profiles](D16_TECHNIQUE_BRANCH_PROFILES_CANDIDATE_20261203.json) | c03a9faa |
| Teams/specials | [760 explicit six-member team sensitivity cases, 18 combat sets and 36 special effect crosswalks](D16_SKILL_TEAM6_AND_SPECIAL_CROSSWALK_CANDIDATE_20261203.json) | 3616af22 |

Static source parse: 2196 distinct primary IDs, 420 families, 36 branches, 183 nodes/school; 0 dangling parent or replacement references found; source metadata differs: 183 palm node_id aliases point to other IDs. Design correction maps node_id to existing primary id, no new identity; runtime fix/migration later. 492 nodes reference existing 150 manual-route records; remaining 1704 have no source_codex_id, including 1458 active/ultimate/passive nodes in nine schools and 246 introductory/derived or other unreferenced nodes across catalogue. Do not create duplicate manuals for derived innate/common skills or activate blank archive references. 70 source rows with poison metadata outside poison effect, 5 heal/guard power rows needing consumer review, 58 summon/zone rows needing actor-budget review. These are review flags, not proven bugs. Existing exact P1/P2 behavior and prior tests not overwritten; source coefficients retained in audit rather than arbitrary uniform rescale. Learning quotes, branch mastery gates and 36 profile magnitudes are proposals, not source values. Six legacy identities preserved; new branch profiles not registered Công Pháp, complete six-grade authored successors and real sources still open.

Direct model: 36 branches ×95 encounter profiles (60 anchors plus 35 Boss profiles incl 25 local leaders and legacy life) × difficulties 1/5 × two kit cases = 13680. Synchronized realm/floor Tu Vi/Body, zero Tiềm Lực, locked core/DEF formula; grade1 flat kit only. One basic + up to four direct active/ultimate, tier lower bound, choose A/B lineage, no rare, single packet per skill, occupancy estimate, raw 1.5 pace once, target resistance/DR. No actual eligibility, hit count, criticals, root, passive, AoE, guard, DoT, movement, party AI, summon/zone, special gear or phase behavior. No claim true TTK or win. Boss branch proxy omits local-leader signature because references in object; team proxy resolves from source anchor; use latter for leader incoming sensitivity. Named Boss basic 1.7 interval is unverified proxy; legacy Boss uses selected anchor stats and legacy encounter realm/floor. Mean grade1 solo direct TTK anchors 24.22/41.03 sec (D1/5); 394/1187 of 2160 risk cases when incoming exceeds focus HP before kill. Named Boss grade1 solo 179.08/305.39 sec; all 324 focus-risk in each difficulty. Six identical DPS column is arithmetic only. Team dataset compares balanced (tank, 2 damage, 2 heal, support) versus 6 damage, heal reserves one active slot. Grade1 D1/5 mean TTK for 60 anchors 3.16/5.35 vs 2.39/4.05 sec; named Boss 23.35/39.82 vs 17.67/30.14 sec. Named Boss focus risk even with ideal heal: balanced 5/9 and 8/9; offense 5/9 and 8/9. Not actual team survival, ideal healing ignores range, overheal, PVB1 caps, death sequence; no tank/guard/CC mitigation. Therefore no claim DPS dominance or nerf based on this model. Prior 4-minute expedition kill cycle includes other time; do not replace with 3-sec stationary damage proxy or grant extra XP. Keep 90 progression cases unchanged until full duty-cycle and earned acquisition model.

Cross-system: 18 combat sets and 36 special effects mapped to existing trigger/condition/ICD source records, not applied in direct proxy. 6 profession sets do not enter combat. Root purity matching skill magnitude, learning and resistance only once; no root scale on cast/CD/range/cap/CC unless explicit. Lục Duy potential core only, not gear flat; no quality multiplier. PVB1 owner/cap/DoT/real heal budget unchanged. Special gear use one settled root event, no recursive proc or automatic skill slot. Remaining priority: exact per-node effect consumer, stage/ownership gate and P1/P2 lineage behavior, real source event definitions and full Công Pháp identities, mixed actual gear/root builds, discrete event cast/hit/guard/heal/debuff/summon/Boss phase/AI model including exact stack, cooldown and interruption, D1–5 and 90 progression/time/economy recheck. No coefficient FINAL PASS or design closure; do not activate V6.3. D16 remains OPEN.


### I.14 TOTAL SKILL BALANCE CLOSURE R2 — 2026-12-03

Baseline 5da4c728b1311f86490619d567da757dc9f33a65. Design only; frozen EXP, 285 decisions, skill primary IDs, runtime sources, gates, save and main unchanged.

| Artifact | Commit | Scope |
|---|---|---|
| [Effective coefficients A](D16_SKILL_EFFECTIVE_COEFFICIENTS_A_R2_20261203.json) | f97635fa | 549 |
| [Effective coefficients B](D16_SKILL_EFFECTIVE_COEFFICIENTS_B_R2_20261203.json) | fc25ca8a / 94c8b9b7 | 732 incl 29 guard corrections |
| [Effective coefficients C](D16_SKILL_EFFECTIVE_COEFFICIENTS_C_R2_20261203.json) | 2b568371 | 915 |
| [Earned transmission](D16_SKILL_EARNED_TRANSMISSION_R2_20261203.json) | 5383fda0 | 2196 source routes |
| [Technique source/cost](D16_TECHNIQUE_SOURCE_AND_COST_R2_20261203.json) | 0cc72f01 | 84 V63 +6 legacy; 90 progression sensitivity |
| [Offline event model](D16_SKILL_EVENT_MODEL_R2_20261203.mjs) | 9f52f11d | deterministic reference, NOT gameplay |
| [Solo anchor](D16_SKILL_EVENT_SOLO_ANCHOR_R2_20261203.csv) | 1d3ed756 | 10800 |
| [Solo Boss](D16_SKILL_EVENT_SOLO_BOSS_R2_20261203.csv) | 84c6a24e | 6300 |
| [Team 6](D16_SKILL_EVENT_TEAM6_R2_20261203.csv) | e5116b7b | 1900 |
| [Read-back summary](D16_SKILL_EVENT_MODEL_SUMMARY_R2_20261203.json) | 7055a5d4 | 19000 rows |
| [B lineage and specialist](D16_SKILL_EVENT_LINEAGE_B_AND_SPECIALIST_R2_20261203.csv) / [summary](D16_SKILL_EVENT_LINEAGE_B_SUMMARY_R2_20261203.json) | dbf248d1 / 4598159d | 4636 additional cases |
| [Guard-factor correction](D16_SKILL_GUARD_FACTOR_CORRECTION_R2_20261203.json) | b37ef8b9 | 29 exact IDs |
| [Paired retest](D16_SKILL_GUARD_FACTOR_RETEST_R2_20261203.csv) / [summary](D16_SKILL_GUARD_FACTOR_RETEST_SUMMARY_R2_20261203.json) | 364394b6 / 032790c5 | 1520 before/after pairs |
| [Nine-school technique catalogue](D16_TECHNIQUE_9_SCHOOL_DESIGN_CATALOGUE_R2_20261203.json) | efa05cb5 | 252 composite design records; 84 existing V63 +252 =336, separate 6 legacy |

Per-node effective channel normalization covers 2196/420/36/12; 183 Palm source node_id aliases corrected in design only, preserve primary ID; 70 non-poison-effect nonzero poison metadata suppressed in effective application channel (do not alter raw source), 5 Palm capacity shields read guard_capacity_ratio 0.10/0.12/0.14 rather than power 0, 36 summons +22 zones one owner each; global summons 6, zone duration/cap source limits. Existing source coefficient fields retained except explicit proposed design corrections. Source per-school/tier override rules not fully represented.

Critical unit issue discovered: 29 passive/innate guard_factor values 0.03–0.05 in Dual Blade and Spear fall outside source consumer remaining-damage clamp 0.5–1.0. Original model therefore treats each as 50% remaining, not 3–5% reduction. Propose 1-source =0.95–0.97 for exact IDs, source untouched. Consolidated in B design overlay. Paired retest 1520 cases, difficulties 1/5, both lineages where eligible, includes affected three branches and specialist/offense teams. Example difficulty5 A: Ho Quan Thuong named Boss solo 4/9 ->0/9; local leader 24/25 ->5/25; ordinary anchors 60/60 ->56/60. Specialist named Boss 9/9 ->7/9, mean survivors 6 ->4.33; offense 7/9 remains, survivors 3.78->3.67. Means of winning TTK not directly comparable when wins differ. Base event CSVs preserve original source results, not corrected global benchmarks; only paired retest is corrected. Do not use raw cross-realm DPS mean for balance as high realms dominate.

Event model 19000 +4636 =23636 reference cases, plus 1520 paired before/after cases (=3040 execution evaluations). Read-back 19000 rows zero structure/numeric/cap flags; B/specialist generation zero cap/numeric flags; no Godot tests. Event clock .25s, 180s cap, 1.5 action pace, expected crit, cast and release, cooldown, HP settlement, guard/shield, effective healing, poison, basic static passive factors, finite summons/zones, phase eligibility and candidate target policy. In-range stationary single opponent with clustered team AoE approximation; no actual movement, geometry, projectile, summon targeting, live RNG, rare variants or full dynamic P1/P2 mechanics, root purity 50 and grade1 flat kit only; no special/set/affix combined activation. A/B lower-bound generation selection not real owned loadouts; no complete every-node cast coverage. Source poison owner-death and snapshot handling simplified. Do not claim fully balanced PvE or overwrite 90 expedition cycle assumptions.

Transmission 2196 routes on existing candidate map/camp IDs; 1458 missing formal sources proposed personal discovery + Khac Luc keyed existing skill ID, no fake codex/item IDs. Actual event and eligibility consumers not implemented. Thresholds, study quotes, rank gate and earned receipts are new design candidates, source-specific gates take precedence. 84 V63 technique definitions newly recovered from existing learning catalogue beyond 6 legacy. 252 records for nine other schools follow 28/school source shape; no registered IDs added, 336 V63 design records total. Authored extension source skill/predecessor validation zero invalid. Original high-tier candidate fees 500000/750000/1500000/2250000 LT; alternative 366/2460/5160/12016 at realms 11/21/25/29 using 4 paid h/day, 50% savings, 3/5/6/8 saving days at candidate wage rates. Not guaranteed income, contribution costs still open. 90 scenario no-technique sensitivity maintained; no source rate or XP changes. Need resolve source technique study ticks/time units, contribution throughput, funding and realm OR vs metadata AND; no automatic natural multiplier.

Remaining: numerical guard correction approval, actual codex/knowledge registration and earned event contracts, exact rare and P1/P2 per-node triggers and real eligibility, multi-target spatial/event/phase counterplay, all 18 combat sets/36 special effects and affixes, complete gear/root builds, corrected all-five-difficulty full matrix, integration of learning job time/income into 90 progression cases, remaining technique depth and actual skill mastery acquisition. R2 is substantial quantitative design progress but **NOT TOTAL FINAL PASS**. No gameplay or Godot runtime modified.


### I.15 TOTAL COMBAT & BUILD BALANCE R3 — 2026-12-03

Baseline a395b6e. Design-only extension; keep all 285 decisions, frozen EXP requirements and prior 90 scenarios unchanged. No gameplay, Save, runtime activation, merge or new branch.

| Group | Artifact |
|---|---|
| All node contracts | [2196-node corrected routing](D16_COMBAT_BUILD_NODE_CONTRACT_R3_20261203.json) |
| All-five difficulty rotation | [102600 sensitivity cases, aggregate results](D16_COMBAT_BUILD_ROTATION_SENSITIVITY_R3_20261203.json) |
| Build equipment | [24 sets, 123 affix lines, 36 special effect routing](D16_COMBAT_BUILD_EQUIPMENT_EVENT_ROUTING_R3_20261203.json) |
| Progression | [90 exact realm/scenario matches](D16_COMBAT_BUILD_PROGRESSION_RECONCILIATION_R3_20261203.json) — 878011c2 |
| Offline spatial reference | [R3 model](D16_SKILL_EVENT_MODEL_R3_SPATIAL_REFERENCE_20261203.mjs) — a0081678 |
| Team6 | [3800 conditional spatial cases](D16_COMBAT_BUILD_TEAM6_SPATIAL_SENSITIVITY_R3_20261203.csv) — 354ccd77; [summary](D16_COMBAT_BUILD_TEAM6_SPATIAL_SUMMARY_R3_20261203.json) — 4b14c500 |

Apply 29 corrected guard factors in design overlay, no source runtime edits. Rotation sensitivity across 36 branches, 95 encounters, 5 difficulties, two lineages and three gear assumptions; not actual DPS/TTK or automatic coefficient approval. Do not treat rare ownership as guaranteed or assign a second family slot. Existing base/effective channels retained. Equipment mapping defines routing and gates; combined stat/event execution of all affixes/set/special effects remains open. Existing learned/codex/craft costs and P1/P2 dynamic source effects need exact consumer and acquisition closure.

Spatial reference: 95 targets x 5 difficulties x 4 six-member teams x 2 lineages = 3800 cases; zero checked numeric/cap errors. Conditional rare predecessor replacement at stage3, not confirmed ownership. Grade1 kit and root purity50 only. Open plane and assumed 3-unit/s movement, 1.2 line-width and 45-degree cone fallback where missing. Range checks at cast and release; provisional target selection, movement, finite summons and zones, existing R2 event and phase approximations. No actual terrain, collision, live RNG, full persistent effect geometry, complete dynamic P1/P2, combined equipment event execution, or Godot runtime tests. Named Boss difficulty5 A-lineage: balanced 8/9 wins (winning mean 27.66s), offense 8/9 (19.88s), zone/summon 8/9 (31.47s), guard/control 7/9 (32.29s). This is conditional model output, not final balance or design acceptance. No observed interruptions in these named Boss cases: do not claim interrupt mechanics fully tested. Exact skill-specific interrupt eligibility/counterplay remains open. Four rosters do not exhaust 36-branch combinations.

90/90 scenario keys reconcile to prior gear and expedition reference, no missing gear keys. Preserve 24–51 target kills per reference expedition, 3 maximum reference workers; actual learned loadouts, duties, time and economic funding need reconciliation after event-model closure. Do not convert combat-only TTK to kill budgets. No XP adjustments.

R3 advances structural and quantitative design reference, but TOTAL COMBAT & BUILD BALANCE remains OPEN: complete per-node dynamic P1/P2 and rare gates, authored geometry/mobility/interrupt policy, all equipment condition execution, earned gear/knowledge progression and scenario-specific time/funding. Next recommended integrated event/ownership closure and then cross-system economic integration; do not start gameplay without owner instruction.


### I.16 TOTAL COMBAT & BUILD FINAL CLOSURE R4 — 2026-12-03

Baseline 9cbdba2d. Owner authorized detail balance work, not gameplay coding; preserve frozen EXP, 285 decisions, runtime feature gates, Save, existing source IDs and branch. Design-only. No merge.

| Group | Artifact and commit |
|---|---|
| Learning chain | [2196 predecessor chains and 90 acquisition ceilings](D16_COMBAT_BUILD_EARNED_CHAIN_R4_20261203.json) — 34925022, corrected 7d804096 |
| P1/P2 | [41 + 196 exact paired lineage policy records](D16_COMBAT_BUILD_LINEAGE_POLICY_R4_20261203.json) — f38bc796 |
| Rare correction | [144 rare replacements, including 60 rare_passive](D16_COMBAT_BUILD_RARE_REPLACEMENT_R4_20261203.json) — c7da7c03 |
| Offline event model | [R4 reference](D16_SKILL_EVENT_MODEL_R4_REFERENCE_20261203.mjs) — 75f2b963 |
| Team6 | [7600 event cases](D16_COMBAT_BUILD_TEAM6_R4_EVENT_CASES_20261203.csv) — abe85123; [summary](D16_COMBAT_BUILD_TEAM6_R4_EVENT_SUMMARY_20261203.json) — 44005261 |
| Solo branch | [68400 event cases aggregated](D16_COMBAT_BUILD_SOLO_R4_EVENT_SUMMARY_20261203.json) — 6f981561 |
| Special events | [36-family replay](D16_COMBAT_BUILD_SPECIAL_EVENT_REPLAY_R4_20261203.mjs) — 3c56cf54; [results](D16_COMBAT_BUILD_SPECIAL_EVENT_REPLAY_R4_RESULTS_20261203.json) — 96d3f3c2 |
| Set/affix events | [modifier replay](D16_COMBAT_BUILD_MODIFIER_EVENT_REPLAY_R4_20261203.mjs) — eaa8bad6; [results](D16_COMBAT_BUILD_MODIFIER_EVENT_REPLAY_R4_RESULTS_20261203.json) — f2b1a46b |

R4 corrects R3 rare predicate: 84 .rare. and 60 .rare_passive. =144, all replacement family/lineage links valid. 108 lack explicit source stage, for them propose r29/stage3 while preserving actual eligibility; owner-level numerical design acceptance not inferred. R3 regular build results may have leaked rare passives and are superseded for current reference. 41 historical P1 pairs and 196 P2 pairs all present; P2 exact effective channel comparison remains equal. Recommend intentional shared effect with distinct IDs/lore/learning for P2 instead of fabricated differences; not retroactive approval. P1 historical runtime evidence retained, not a new 41-pair event implementation in R4.

All 2196 learning chains acyclic with no missing predecessor; calculated candidate cumulative study/contribution/stones and receipt floors. 90 scenario joins preserved; r28 ceiling 2052 nodes, r29 ceiling 2196 incl 144 rare, not actual owned loadouts. Even the minimum rare receipt-day lower bound is not a guaranteed completion time. No real funded personal archive, learning/mastery/job schedule, contribution, gear crafting/attunement/charge budget, or earned receipt ledger verified.

R4 offline actual event calculations: 68400 solo (36 branches x 95 targets x 5 difficulties x 2 lineages x 2 profiles) and 7600 team6 (4 rosters x same target/difficulty/lineage/profile factors), 76000 cases. Zero checked numerical/cap errors, rare leaks or duplicate selected family. 1941 of 2196 distinct nodes selected in solo loadouts; 255 not selected and even selected nodes not necessarily cast. No claim every node executed. Baseline grade1/root50/potential0 and no rare; conditional profile grade12+10, root100+second50, potential100, selected four-piece set, three midpoint affixes, conditional rare r29+, and selected specials where eligible. Seeded critical outcomes, source base-root resonance, corrected potential core-only formula, release cooldown, conditional defensive/healing/extra packet effects executed. 10 special IDs activated in Team6; selected technique effect channels only, not all technique or mutation rules. One enemy per reference fight, provisional geometry/movement, incomplete interrupts and dynamic effects, no Godot execution. Do not use conditional profile as a guaranteed owned build or infer causality of individual bonuses from bundled profile.

Separate executable event replays (not integrated into all 76000 battles): all 36 specials tested on positive, unowned/unsettled/repeated-receipt and ICD fixtures; combined root event allows one CV and one triggered artifact, 20 damage becomes 14.96 in the example. Set/affix replay: 24 sets, 80 threshold effect rows, 123 affixes, 114 condition predicates, zero checked fixture errors, insufficient set pieces/incorrect grade/slot/unowned reject, profession effects excluded from combat. Conditional event facts, hypothetical legal items and midpoint rolls are test inputs. Remaining-damage values interpreted as mitigation magnitudes. Natural-job bonus outputs not credited as EXP, frozen EXP untouched. These primitives are separate from R4 battle engine and are not proof of complete combined behavior or source acquisition.

Named Boss D5 A-lineage Team6 conditional vs baseline: balanced 9/9 vs 8/9, offense 9/9 vs 8/9, zone/summon 9/9 vs 8/9, guard/control 9/9 vs 8/9. Conditional stronger profile intentionally bundles multiple candidate upgrades. Do not tune around perfect gear or conclude final class balance. 90 expedition target kills 24–51 retained, no new income or EXP schedule assumptions.

**Closure state: OPEN / substantial R4 design and executable reference progress.** Remaining: unify the separate replays with battle engine (all source-authored event predicates/ownership, all technique and mutated-root effects, actual skill slots and charges); true multi-enemy P1 targeting, complete per-node dynamic mechanics incl 255 unselected nodes, authored AoE/interrupt/mobility/AI and boss counterplay; scenario-specific earned loadouts and time/funding. User need not choose routine numerical values; optional decision whether P2 shared effects and missing rare stage29 are acceptable, both currently candidate. No gameplay code, Save, EXP table, activation or merge changes.


### I.17 TOTAL COMBAT INTEGRATION CLOSURE R5 — 2026-12-03

Baseline acd1d16c; owner explicitly approved the 196 P2 pairs as shared mechanics with distinct identity/transmission, and realm29/stage3 for 108 missing rare source stages. Preserve all existing ID, EXP, Save and runtime feature gates. Design-only, no merge.

| Artifact | Commit |
|---|---|
| [Locked policy and 255 forced-focus node fixtures](D16_COMBAT_INTEGRATION_R5_LOCKED_POLICY_AND_FOCUS_20261203.json) | 6fcee8cc |
| [Spatial and cast gate fixtures](D16_COMBAT_INTEGRATION_R5_SPATIAL_GATE_REFERENCE_20261203.mjs) | 0aeebe10 |
| [Unified direct packet fixture](D16_COMBAT_INTEGRATION_R5_DIRECT_PACKET_REFERENCE_20261203.mjs) | a51acf6c |
| [Team6 predecessor bills and 90 cost floors](D16_COMBAT_INTEGRATION_R5_TEAM6_LEARNING_BOM_90_20261203.json) | 15a5092c |

Cross-read all 2196 normalized nodes; all 196 P2 pairs exactly equal in effective fields, preserve IDs; 144 rare gates including 108 accepted fallbacks. 255 previously omitted IDs =36 mobility+141 ultimate+78 active. All 255 legal gate fixtures selected; 1174 checks, 32 failures (bounded displacement). 35/41 P1 pairs selected different target lists in one multi-target synthetic arrangement; six require discriminating state fixtures. These are gates/targeting, not complete effect executions. Missing or zero mobility power is not a valid displacement specification; 1.2 line width is provisional R4 sizing. Do not equate legacy raw power with physical displacement without source audit.

Unified direct-packet proof of concept invokes existing equipment and special replay kernels in the same settlement, with per-actor state and event dedup. Synthetic four-piece Sát Tinh and two defensive special families: raw 59.01147648, packet 44.14058440704 after 0.85*0.88; naked raw 48. Duplicate, unowned and interrupted cases rejected; zero fixture assertion errors. This is not the unified battle engine: flags, root and critical factors are fixture context, not derived from full battle state; some condition routes remain unmapped, including element-specific matching; no all-special/affix/technique/Dị Linh Căn integrated retest. No replacement of R4 runner.

90 progression keys joined with production; 30 balanced-team loadout bills, exact predecessor closure and per-person cumulative quote floors, one basic and four active slots. No source/slot/family join errors. Realm1 ordinary team floor 1575 study min, 2625 contribution, 1050 stones; realm30 invested floor 7110 min, 11850 contribution, 4740 stones. Not daily costs and not guaranteed owned. 0/90 proven owned: actual personal income, mastery receipts, source eligibility, schedule and equipment ledger missing; no grant of grade1, premium gear or rare based on realm. Reference expedition/XP unchanged.

**OPEN / partial R5 integration.** Next: use real source mobility/interrupt and condition rules; implement full multi-enemy integrated event runner with all channels, complete every node effect and P1 distinguishing fixture, derive mutated root/technique/gear state from earned inputs, rerun 5-difficulty battles and prove 90 acquisition schedules with existing sources. No gameplay code or EXP changes. Do not declare PASS from gate counts or one packet fixture.


### I.18 TOTAL COMBAT INTEGRATION FINALIZATION R6 — 2026-12-03

Baseline 976c810e; owner selected A, design-only. Preserve P2 and rare gates, existing skill IDs, frozen EXP, Save, all gameplay/feature gates; no merge.

| Delivery | Commit |
|---|---|
| [Mobility and six P1 guard gates](D16_COMBAT_INTEGRATION_R6_MOBILITY_P1_REFERENCE_20261203.mjs) | c2491a76 |
| [Unified offline event simulator](D16_COMBAT_INTEGRATION_R6_EVENT_MODEL_20261203.mjs) | 1ec12606, e0a0f8ac, 2aa5d597, c2d8c733 |
| [Benchmark harness](D16_COMBAT_INTEGRATION_R6_BENCHMARK_HARNESS_20261203.mjs) | a589e292 |
| [All-node execution results](D16_COMBAT_INTEGRATION_R6_NODE_EVENT_RESULTS_20261203.json) | 4addb35d, superseded by e5de9a7e |
| [Solo event matrix](D16_COMBAT_INTEGRATION_R6_SOLO_MATRIX_RESULTS_20261203.json) | 0ea06cde |
| [Team6 multi-enemy matrix](D16_COMBAT_INTEGRATION_R6_TEAM6_MATRIX_RESULTS_20261203.json) | 152842f7 |
| [Combined gear/root/technique sensitivity](D16_COMBAT_INTEGRATION_R6_COMBINED_GEAR_ROOT_TECH_RESULTS_20261203.json) | e22d33cc |
| [90 incremental learning/gear order schedules](D16_COMBAT_INTEGRATION_R6_EARNED_BUILD_SCHEDULE_90_20261203.json) | 9c43018e |

R6.1: 114/114 synthetic gate checks; 36 mobility slot nodes, six P1 summon/guard gate pairs. New displacement candidate min(4.5,0.5*source range), not legacy raw power and not actual map collision. R6 initial all-node run found 15 additional active-slot mobility effects; dispatch by effect fixes all 51 mobility-effect nodes. Exact model c2d8c733/harness a589e292: 2196/2196 forced scenarios applied, all 255 omitted IDs exercised, zero checked numeric errors. This means action commit or passive initialization, not every special trigger or full behavior acceptance. One basic, four active incl optional mobility/ultimate, six combat passive/innate. P1 35 target-list differences in R5 plus six guard eligibility differences in R6; retain P2 shared mechanism.

Unified event runner derives cast and target facts from actor state, calls R4 equipment/special kernels, supports multi-target selection, HP settlement, finite zone/summon, marks, DoT, heal/shield, movement and basic interruption; five mutation mechanisms authored against docs/SPIRITUAL_ROOT_V2_SPEC.md. Known limitations: actual geometry/weapon/tag metadata and effect tier/hit/resist/cleanse authoritative consumer absent; enemy special targeting and unsupported shapes approximated; summon HP is snapshotted but independent summon position/targetability/damage reduction and reflection not fully executed; special secondary packet still uses R4 helper; some cast-start effects resolve at commit, not true timing; Dương conversion and chain radius require exact verification. No global claim all source channels integrated. Lục Duy Tiềm Lực applied to core before gear, other foundation effects require source-specific verification. No actual Godot/runtime.

38,000 battle matrix cases at c2d8c733: 34,200 solo (36*95*5*2) and 3,800 Team6 (4*95*5*2), including 1,440 synthetic three-normal-enemy packs; zero checked numeric errors. Solo D1 4727/6840 wins, D5 3189/6840. Named D5 A: balanced 8/9, offense 8/9, zone/summon 5/9, guard/control 8/9. Grade1 flat/purity50 conditional; no earned gear assumed. No final balance nerf/buff authorized from these results; zone/summon weakness confounded by provisional actor lifecycle and placement. No XP/kill pacing rewrite.

648 combined conditional battles (36 branches*3 realm endpoints*6 profiles), zero checked numeric errors. Offered 18 combat sets, 111 combat affixes, 34 combat specials and 324 technique records; observed at least one routed effect for 16 sets, 58 affixes, 26 special families and 186 techniques. This is not full threshold/predicate coverage or ownership; six profession sets, twelve profession affixes and two job specials excluded from combat. Lôi/Phong mechanics observed; source normalized catalogue contains zero ice or yang element tags, so Băng/Dương are not accepted as source-node triggers; U Minh lethal interception not observed in combined sample. Conditional gear instances/charges/attunement must be sourced and matched before full integration. Do not fabricate Ice/Yang IDs or new systems.

90 incremental build schedules (30 realms, 3 profiles) retain prior learned prerequisite only conditionally, exclude separate fifth mobility from equipped slots, provide exact per-member source/practice/learn/cost steps and gear orders. Candidate mastery sizing 25 per valid predecessor-family life receipt, candidate contribution up to 6*(2+floor((realm-1)/5)) pool per genuinely participating party life; not live awards or EXP changes. 56/60 exact gear items in balanced team orders, four weapon requirement bindings unresolved (bow/palm/poison/curse). Sect owns gear, assigns to disciple. With partial daily obligations max(production, expedition), ECO01 theoretical net 958.08 LT/day, 38/90 positive margin, 52/90 nonpositive; no funded buyer assumed. R1 ordinary known liquidity 1844.29 LT, conditional prep floor 6 days; R30 invested known liquidity 132891.29 LT, daily reference gap 10763.35 LT; no finite cash horizon from ECO01 alone. Preparation floor excludes unresolved material, capital, actual source and valid paid-job supply; no double-count progression time. 0/90 proven owned. Known fee/wage/reserve calculations are not a full posted ledger. No fabricated receipt or source grant.

**R6 OPEN / material integration and simulation progress, not TOTAL FINAL PASS.** Remaining: complete source-authored condition facts and channels, exact summon targetability and boss/interrupt/phase counterplay; retest all missing set/affix/special/technique predicates and five mutation mechanics without unregistered nodes; resolve exact weapon bindings, source rights, real mastery and contribution, material and funded economic feasibility for all 90 cases. Do not reopen existing locked owner decisions or EXP. No gameplay coding, Save change, source activation, branch or merge.

### I.19 TOTAL COMBAT & EARNED BUILD FINAL CLOSURE R7 — 2026-12-03

Baseline 69282469. Owner selected A. Design-only; preserve frozen EXP, locked P2 and rare decisions, source IDs, Save, branch, feature gates, no merge.

| Delivery | Commit |
|---|---|
| [90 scenario finance/weapon gate audit](D16_COMBAT_INTEGRATION_R7_ECONOMY_GATE_90_20261203.json) | 8b250930 |
| [R7 offline event model](D16_COMBAT_INTEGRATION_R7_EVENT_MODEL_20261203.mjs) | c9b1ade1 |
| [Executed 2196 node focus regression](D16_COMBAT_INTEGRATION_R7_FOCUS_RESULTS_20261203.json) | 4993f854 |
| [34200 solo matrix](D16_COMBAT_INTEGRATION_R7_SOLO_MATRIX_RESULTS_20261203.json) | 723ee4e3 |
| [3800 team6 matrix](D16_COMBAT_INTEGRATION_R7_TEAM6_MATRIX_RESULTS_20261203.json) | 0f9a5cb7 |

R7 model uses R6 core and R4 kernels. Summon proxy has independent position, HP, owner, expiry, targetability and candidate mitigation; summon attacks measured from proxy position, proxies do not count toward victory. Expiry/owner death remove live proxy; ordinary actors remain sole win authority. Team matrix observed 84 direct target events against summons in zone/summon roster. Fixed spawn position, no autonomous summon path/collision or reflection yet. Shield routes to ally, attack buff self-target, recognized enemy target policies consumed; move technique effect applied; cleanse poison priority candidate based on remaining ratio-time, interrupt trace and stun max corrected. Phong cannot recreate on same consuming cast; ice consumes triggering caster marks and refractory remains global. Remaining source-authority review, true cast timing, full AoE geometry, effect tier/resistance/cleanse, boss counterplay, mutation tags, special secondary packet, all equipment/technique channels and passive effects still OPEN. No new source skills/weapon IDs or numeric coefficient/EXP edits.

Actual offline executed focus: 2196/2196 action commit or passive initialization, zero checked numeric errors. Not all trigger outcomes. 34200 solo cases, 36 branches x95 encounters x5 difficulties x2 lineages, zero numeric errors, 1831 distinct nodes applied in normal matrix. D1 wins 4777/6840, D2 4434/6840, D3 4187/6840, D4 3841/6840, D5 3408/6840. 3800 Team6, 1440 three-enemy cases, zero checked numeric errors. Named boss D5 A: balanced 8/9, offense 8/9, zone/summon 6/9, guard/control 8/9. Team runner uses explicit R7 candidate formation coordinates; not strictly paired R6 comparison. Conditional grade1 flat/root50, not earned builds. No Godot execution or final balance PASS.

Finance: 90/90 keys joined to existing financing plans, 38 positive and 52 nonpositive theoretical ECO01-only daily margins, max daily gap 13829.49 LT; revised gap and lower bound of necessary spending reduction or incremental external net recorded per case. Deferral is not a valid funded schedule without separating mandatory costs. Existing surplus plans are conditional and may no longer cover R6 obligations; actual buyer escrow and receipt unverified, funded external amount proven zero. 0/90 proven ownership. 120 realm/school weapon checks found zero exact family matches for bow/palm/poison/curse in existing variant catalogue; source spec separates style from requirement. Do not substitute a sword, presume weaponless, or invent a new item. Canonical requirement and existing compatible item resolution still required.

**R7 OPEN / partial integration progress.** Next: finish source-backed summon/phase/condition and mutation behavior, complete combined equipment/technique coverage, resolve weapon requirement source and valid existing routes, post fully funded capital/material/source/mastery/paid-job ledger with per-actor duties for all 90; rerun conditional and earned battles. No new system, no grants, no gameplay, Save, source activation, EXP or merge changes.

### I.20 TOTAL REMAINING DESIGN CLOSURE R8 — 2026-12-03

Baseline fc3fafd. Owner selected A; design-only; no gameplay, Save, EXP, source activation or merge changes.

| Delivery | Commit |
|---|---|
| [90 task-wage reference budgets](D16_COMBAT_INTEGRATION_R8_TASK_WAGE_BUDGET_90_20261203.json) | 6136c2f |
| [732 explicit weapon requirements and 30 necessary bow design templates](D16_COMBAT_INTEGRATION_R8_WEAPON_BINDINGS_20261203.json) | 1e80827 |
| [Shared status / summon motion / reflection / phase offline model](D16_COMBAT_INTEGRATION_R8_EVENT_MODEL_20261203.mjs) | 719d073, subsequent weapon and buffs integration 0f1fdbc |
| [Affected node execution](D16_COMBAT_INTEGRATION_R8_AFFECTED_RESULTS_20261203.json) | a90da70 (model 719d073, before weapon-gate integration) |
| [90 learning/gear/capital budgets, 540 personal schedules](D16_COMBAT_INTEGRATION_R8_LEARNING_GEAR_BUDGET_90_20261203.json) | 7c305ad |

R8 new candidate policy supersedes exponential wage reference (15 to 864 LT per hour) for these comparisons: actual task qualification bands 15/20/25/30/35 LT per 60 active minutes, realm proxy only for planning, no automatic cultivation-based salary. Existing earned wage entitlements/arrears, rank stipends, mutually exclusive batch/time pay and reserve before assignment retained. All 90 partial daily reference margins positive vs prior 38; maximum cost 789.57 LT/day, minimum theoretical ECO01 margin 168.51 LT/day. No additional income source or buyer assumed, no actual receipt granted. Up to 3 pooled support slots plus ECO01 worker reservation; exact trained actor availability, meals/needs, team combat duty, new bow materials, construction labor, source delivery and quote completeness remain unproven. One-time capital from assumed Lv1 separate. R30 invested known standalone cash floor incl bow 333952 LT, 876 reference days at conditional margin (not actual playthrough). This is a serious remaining time/affordability limitation, not a viable final pace. 90/90 budgets, 540 personal schedules, no fully proven owned build. Personal mastery sensitivity uses Thong Tue base only; Tu Chat, Can Cot, Co Duyen, Mi Luc and Tiem Luc channels preserved; no fixed reward multiplication or EXP edits.

Four school weapon design: bow basic/active/ultimate requires bow, other bow slots none; palm, poison and curse weapon optional (explicit none, no assumed legacy metadata). 30 new necessary bow design IDs, existing staff BOM and ordinary weapon cost/ATK/blueprint reference, no additional material ID/system. Minimal 57 required ordinary items plus 3 intentional empty weapon slots in balanced team. Design decision authored by assistant under A, not separately owner-confirmed. No registry activation or grant. Offline model optional explicit weapon policy gate tested with exact human bow basic: no weapon and staff rejected, bow allowed, no numeric errors. A candidate matching weapon flag does not imply real instance ownership. Actual gear delivery remains gated.

R8 model: common status hit candidate clamp(1+hit-resistance,0.05,1), hard control lower-tier blocked, two-second refractory after hard control; tier-protected cleanse, damage not disabled; source boss stats hit/resistance now read, phase latch monotonic. Existing special status modifiers and effect hit/resistance equipment channels routed, summon follows nearest eligible enemy at interval using source move-speed ratio, reflection uses nonrecursive HP settlement with no crit/procs. 287/287 affected focus commits or passive initializations, zero checked numeric errors, two observed reflection receipts. Subsequent 0f1fdbc integrates explicit optional weapon requirement, hand/weapon/guard facts and active cast/move buff consumers, three bow legality tests; earlier 287 focus results are not exact latest model evidence. No full balance matrix rerun as instructed, but a future exact-head affected and combined regression is required before acceptance. Geometry/collision, precise Dương remaining damage conversion, Băng/Dương source tag gates, U Minh focused proof, true cast-start timing, summon/status interactions, all remaining equipment/technique predicates and source-backed ownership remain OPEN.

**R8 partial closure, D16 OPEN.** Do not claim 90/90 owned, actual income receipts or completed combat integration. Next priority: actual affordable progression horizon with capital stage increments and verified material/site/training sources; complete exact-head affected/combined conditions and earned build replay. No need to reopen prior P2/rare/EXP locks.

### I.21 TOTAL DESIGN FINAL ACCEPTANCE R9 — 2026-12-03

Baseline 217bd258. Owner selected A. Preserve all locked decisions, EXP, gameplay, Save and feature gates. No merge or source activation.

| Delivery | Commit |
|---|---|
| [Three continuous 30-realm cash and capital tracks](D16_COMBAT_INTEGRATION_R9_CONTINUOUS_PROGRESSION_90_20261203.json) | c7ee310 |
| [1300 paired team6 gear retention comparisons](D16_COMBAT_INTEGRATION_R9_GEAR_REUSE_PAIRED_RESULTS_20261203.json) | 30087b4 |
| [90 revised nonnegative reference budgets](D16_COMBAT_INTEGRATION_R9_REUSE_CONTINUOUS_BUDGET_90_20261203.json) | 0938dcb |
| [Shared special kernel](D16_COMBAT_INTEGRATION_R9_SPECIAL_KERNEL_20261203.mjs) / [typed affix kernel](D16_COMBAT_INTEGRATION_R9_MODIFIER_KERNEL_20261203.mjs) | 69f465f / d00381a |
| [R9 offline model](D16_COMBAT_INTEGRATION_R9_EVENT_MODEL_20261203.mjs) / [affected execution results](D16_COMBAT_INTEGRATION_R9_AFFECTED_COMBAT_RESULTS_20261203.json) | 9194550 / cddf707 |
| [90 exact order and source joins](D16_COMBAT_INTEGRATION_R9_ORDER_SOURCE_RECONCILIATION_90_20261203.json) | da16aab |

Continuous reference: monotone facilities, actual candidate per-level quote rows, 293 construction/upgrade actions per track, retained field51 (no downgrade at realm18), cumulative capital fee 335302 LT. Exact incremental r30 capital 19600 LT; first continuous high-investment funding wait r30 44 days, not 876 standalone days. Full track ordinary/optimized/invested 1021/802/1034 days. Cash and skill predecessor validation zero reported errors; initial calculation end-of-day arithmetic could transiently go negative, superseded by revised reference.

Gear comparison model 0f1fdbc, 475 same-realm cases (472 wins), 420 one-realm-old (415 wins, 2 matched losses), 405 two-realm-old (400 wins, 2 matched losses). Exact candidate grade1 item flat sums, three intentional empty weapon slots, explicit bow requirement, conditional selected skills, fixed formation/seed. Reference retention plan eleven kits at realms 1,4,7,10,13,16,19,22,25,28,30, nineteen retain stages, upgrade at r30 because paired baseline win lost. Do not claim universal safety or actual possession. Keep capital requirements conservatively, remove duplicate amortized gear fees and hold remaining material/role work reserve, no assumed resale. Revised 90 rows zero negative reference cash, zero conservation errors, cumulative gear fees 34410 LT instead of 91710, total elapsed ordinary/optimized/invested 880/660/846 days, funding wait 3/87/382; r30 wait 0/32/52. Higher-investment profile still slower due to spend; need actual capital/material/job/food/market source closure and reduced discretionary workload. These are theoretical ECO01 completions, not posted in-game receipts or real playthrough. No XP edits.

R9 model imports R9 kernels, secondary special damage through same HP/shield/lethal interception settlement without duplicate damage tally, typed affix element/tag conditions fail closed, incoming elemental-resistance channels consumed, outgoing control-duration applied, resistance input cloned, dead attacker cannot heal via lifesteal, Băng uses shared status gate, Dương counts scheduled remaining ticks and changes burst element. Exact model 9194550: 287/287 affected focus commits/passive initializations, zero checked numeric errors. Ten conditional cases observed elemental mitigation, correct wrong-element rejection, special_nonproc, Minh Mệnh, Hàn Ấn/Băng Phong, Dương Bạo, Thiên Lôi, Phong Thế. Wind fixture did not observe consumption; Ice/Yang tags synthetic only, not source IDs. Dương coefficient removed from remaining DoT; dynamic mitigation/fair stacks may change final HP damage. Chain radius, cast timing, source tags, full equipment/technique and combat-condition coverage remain OPEN. Gear paired run predates R9 model, exact-head reuse/combined regression still required.

Source reconciliation 90 rows, 540 person schedules, 270 material order lines, 594 incremental skill steps; no missing skill route IDs, two absent price/source profile IDs linh_tuyen_chi_tam and tam_mach_ban (existing component candidates, do not duplicate). All source/material/worker/learning receipts unverified; paid job time cannot overlap study/practice. 0/90 full ownership proven. No new gameplay system, item grant, XP change or Godot execution.

**R9 partial design progress, D16 OPEN.** Next: source-backed component deliveries and workforce eligibility, reduce actual capital/duty bottlenecks, source-author explicit Băng/Dương tags, complete outstanding condition/technique/gear integration and exact-head focused regressions, then validate a fully funded earned progression path. No repetition of unchanged fixtures for count alone.


### I.21a R9 component source and price reconciliation — 2026-12-03

[Source-backed 90-row component sensitivity](D16_COMBAT_INTEGRATION_R9_COMPONENT_ROUTE_COST_SENSITIVITY_90_20261203.json) at baseline d70cf143a01fee31393e7d228838ec5719edec9d. Both missing component route IDs now have explicit existing-code source profiles: Tầm Mạch Bàn via paid NPC; Linh Tuyền Chi Tâm via 100 actual fragments (paid NPC or real rare harvest), not direct purchase. Four hearts and four boards per track, 18 component order lines in all. At default markup 2, normal all-buy reference cost 2240 LT/track; pilot-active all-buy sensitivity 640000 LT/track. Default 20-unit shared quota and 5-unit max request retained; actual stock, gate, and funding required. Fixed forecast closing cash stress (not rerun time model): ordinary: normal 205619.35 LT, pilot -432140.65 LT; negative stage closes 0/29; optimized: normal 20560.55 LT, pilot -617199.45 LT; negative stage closes 0/29; invested: normal 14825.22 LT, pilot -622934.78 LT; negative stage closes 0/29. No change to pilot, EXP, source code or gameplay. No receipts generated. 0/90 earned ownership; component source identity resolved, settlement, daily funding, labor and combat integration remain OPEN. Do not claim R9 final acceptance.

### I.22 R10 continuous daily cash/component replay — 2026-12-03

Baseline 114bc453e39c854f99b0c1973ffb5c1649aeaf1b. [Offline replay](D16_COMBAT_INTEGRATION_R10_DAILY_CASH_COMPONENT_REPLAY_20261203.mjs) and [180 price-case results](D16_COMBAT_INTEGRATION_R10_DAILY_CASH_COMPONENT_RESULTS_20261203.json) with six daily traces. Normal default retained; pilot sensitivity only. normal/ordinary: 897 days, wait 20, closing 219600.35 LT, 0 ledger errors; normal/optimized: 651 days, wait 78, closing 21081.55 LT, 0 ledger errors; normal/invested: 839 days, wait 375, closing 15059.22 LT, 0 ledger errors; pilot/ordinary: 1523 days, wait 646, closing 55125.35 LT, 0 ledger errors; pilot/optimized: 1537 days, wait 964, closing 21674.55 LT, 0 ledger errors; pilot/invested: 1758 days, wait 1294, closing 15043.22 LT, 0 ledger errors. Daily cash never negative; continuous 1500-tick conditional receipt spacing, component stock conversion and shared purchase quota modeled. No actual earned receipts, construction, skill rights or ownership. All 90 normal and 90 pilot counterfactual rows remain NOT_PROVEN, remaining material/food/workforce/mastery/combat gates OPEN. No EXP/gameplay change.

R10 combat: [offline model](D16_COMBAT_INTEGRATION_R10_EVENT_MODEL_20261203.mjs) and [affected replay](D16_COMBAT_INTEGRATION_R10_AFFECTED_SUMMON_RESULTS_20261203.json). Summon status updates and attack holds corrected; two focused regressions, 287/287 applied focus, numeric errors 0, source wind consumption observed true. No source Băng/Dương tags or full combat closure. D16 OPEN, no runtime, no EXP change.

R10 independent Realm/Body core: [results](D16_COMBAT_INTEGRATION_R10_INDEPENDENT_CORE_RESULTS_20261203.json) / [reproducible test](D16_COMBAT_INTEGRATION_R10_INDEPENDENT_CORE_TEST_20261203.mjs). Apply locked Realm 100/20/12 + Body 90/3/7 independently, Tiềm Lực applies only to core. All 90,000 combinations of 300 cultivation and 300 body levels tested, all 300 equal-level baseline parity checks, 13 source anchors, no errors. Existing synchronized combat model behavior preserved numerically. Actual skill Body gates and remaining Lục Duy domains still OPEN. No gameplay or EXP change.

R10 exact model reuse replay: [1,300 results](D16_COMBAT_INTEGRATION_R10_REUSE_PAIRED_RESULTS_20261203.json) / [reproducible test](D16_COMBAT_INTEGRATION_R10_REUSE_PAIRED_TEST_20261203.mjs) on combat-model SHA c76757b. Same 1300 source case keys; new explicit formation and seed, compare only within this paired run. Same-tier 473/475 wins, one-realm older 416/420 wins with 2 baseline-win losses, two-realm older 400/405 wins with 3 baseline-win losses; all lost baseline wins at realm 30. Keep R9 conservative 11-kit policy including new realm30 kit; zero numeric errors. Conditional fixtures, not earned builds. 0/90 earned ownership proven. R10 D16 OPEN: actual staffing, materials, source rights, learning/food, full set/affix/technique and Băng/Dương source mapping, geometry and cast timing remain. No gameplay, EXP or feature activation.

### I.23 R11 foundations and derived innate closure — 2026-12-03

At 741c252cb5d73ce1821b5c9ad73fa15284753a16, 54 formerly null study quotes are nonarchivable derived innate, not missing prices. [90-case reconciliation](D16_COMBAT_INTEGRATION_R11_ORDER_SOURCE_RECONCILIATION_90_20261203.json) and [foundation results](D16_COMBAT_INTEGRATION_R11_FOUNDATION_RESULTS_20261203.json). 74 checks, no failures; seventh foundation Tâm Tính now enters shared status resistance as approved +0.10 pp per point, cap50 pp, and reference CULTIVATE rate cap25%; no new Luyện Tâm progression. Status chance floor corrected to zero per Combat Stats V2. Other foundation reference channels do not prove actual source settlement. Retain locked independent Core; at equal realm Tu Vi dominates all three channels, compare earned time and specialist combat before changing. D16 OPEN, 0/90 owned proof; no gameplay/EXP changes.

R11 procurement/prep: [90 case workload](D16_COMBAT_INTEGRATION_R11_PROCUREMENT_PREP_90_20261203.json), 270 mapped orders, 66 loot lines with binomial risk reserve, 18 component lines, 70 Thanh Thiet R1-rate fallbacks; 39/90 packed workload rows exceed old prep floor, no time overlaps. Six-target invested Body fees alone exceed ECO01 upper net by 481.92 LT/day. Conditional reference only, no actual earned ownership. D16 OPEN.


### I.24 D16 R12 — earned build gates and explicit mutation routing (2026-12-03)
Baseline 13ffba7a69118574a6c46539bf893c73c0dfa85e. Keep locked Realm/Body Core, EXP, no third progression. Design-only; no gameplay, Save, branch or feature activation.

- [Explicit mutation bindings](D16_COMBAT_INTEGRATION_R12_MUTATION_BINDINGS_20261203.json): 27 Hàn Ngọc Chưởng and 27 Liệt Dương Chưởng existing active/ultimate nodes. Preserve 2196 IDs, coefficients, ordinary Thủy/Hỏa behavior; explicit attunement requires actual learning right, node ownership, branch, tier/lineage, matching mutation rank 1–3 and existing rare gate. New design decision, no granted source codex or skill.
- [Ordered build plans](D16_COMBAT_INTEGRATION_R12_ORDERED_BUILD_90_20261203.json): 90 stages, 270 material lines exactly reconcile incremental capital and gear BOM, 879 capital jobs, 396 gear order lines, 540 person plans, 594 learning steps incl 54 derived innates. Zero material BOM, prior planned predecessor and reference personal-float mismatches. Actual roster, sources, paid job eligibility and receipts remain required. Three initial roster cases and 18 first-basic practice bootstraps are not proven. No actual source or cash credited, 0/90 earned ownership.
- [Offline model](D16_COMBAT_INTEGRATION_R12_EVENT_MODEL_20261203.mjs), [modifier kernel](D16_COMBAT_INTEGRATION_R12_MODIFIER_KERNEL_20261203.mjs), [attunement reference](D16_COMBAT_INTEGRATION_R12_MUTATION_REFERENCE_20261203.mjs), [focused execution](D16_COMBAT_INTEGRATION_R12_FOCUSED_RESULTS_20261203.json): 598/598 attunement gate checks, 108/108 conditional source-node battles, 27/27 attuned Ice observed mutation procs; 27/27 attuned Yang without own DoT no burst; same-owner conditional DoT fixture 2 bursts vs other-owner 0, dual element matching and wrong-element rejection. Five technique effect-hit cases on one exact source design record, main +4pp, aux +2pp, inactive/unowned/wrong branch 0. Tested JS reference modules only, not Godot. Mixed-school fixture tests kernel ownership, does not establish legal cross-school learning. D16 OPEN: actual source/capacity/staffing and legal same-caster DoT build, full technique/set/affix/special condition execution, boss AoE/cast timing and earned Build proof remain unresolved. Do not repeat unchanged R10 Core or paired reuse results.


### I.25 D16 R13 — source learning authority, same-branch Yang and normal source transactions (2026-12-03)
Baseline b7dc6f798c63baa58c2a27f24297e88131e9f09e. Design-only; preserve locked Core/EXP and no Luyen Tam, no gameplay, Save or feature activation.

- [Learning authority 90](D16_COMBAT_INTEGRATION_R13_LEARNING_AUTHORITY_90_20261203.json): 594 steps, 252 E3/E4 sect training, 252 archived, 54 branch innates and 36 derived basic generation moves. 18 first basics use actual source authorization before own-skill practice, 180 no-predecessor practice quotas become post-learn proficiency reference; 72 first-realm steps need actual floor gates. Removed 720 LT / 1800 contribution / 1080 study minutes of non-independent derived basic quotes across the three tracks. No runtime price change/refund, no source receipt. Remaining costs are candidate budget overhead, not current E3/E4 debits.
- [Mutation bindings](D16_COMBAT_INTEGRATION_R13_MUTATION_BINDINGS_20261203.json) and [same-branch Yang results](D16_COMBAT_INTEGRATION_R13_YANG_SAME_BRANCH_RESULTS_20261203.json): eight existing ordinary Huyet Quyen Huyet Sinh B direct nodes, fire base, existing active_01 Fire DoT at immortal/divine, preserves source IDs/coefficients and R12 bindings. 24/24 conditional battles, 8/8 own-DoT Yang positive, untagged and other-owner controls zero bursts. Same-school legality, not earned ownership; source archive, actual mutation, predecessor and mastery still required. R12 event model unchanged.
- [Normal stock replay 90](D16_COMBAT_INTEGRATION_R13_NORMAL_TIMER_STOCK_REPLAY_90_20261203.json): 174 selectable source order lines simulated using default nonbulk timed batches (10 ticks at level1 speed1, 2 units, 2 LT wage due, real level scaling and slots); 96 unresolved source lines incl actual loot/market/conversion and 12 Than Mach Tinh not selectable by present mine source. Per track 37563 batches, 367785 worker ticks, 75126 LT wage liability, zero stock arithmetic errors. Source-compatible conditional production only, no actual roster/cash/stock/receipt. Excludes recipes, needs, travel, combat, construction and forge time, no complete timeline or finance rerun. Wage lower-bound unit corrected.
- [Bootstrap reference](D16_COMBAT_INTEGRATION_R13_BOOTSTRAP_REFERENCE_20261203.mjs) and [results](D16_COMBAT_INTEGRATION_R13_BOOTSTRAP_RESULTS_20261203.json): 70/70 source-rule fixture checks; conditional one founder + five valid supplied candidate inputs, 0/500 starting cash, one ECO01 yields gross 1000, sect net998 and personal 2 with normal policy; duplicate, capacity, early/cooldown/cancel and reserve checks. Candidate inputs are synthetic test evidence, not real generated candidates. Actual NewGame factory, flags, beds, source access and needs still unverified.

D16 remains OPEN. No actual earned ownership for 90/90 scenarios. No new source items or fictional payouts. Remaining: exact source-backed start and study rights, personal wage assignment and resource/recipe/loot/stock transactions, full source-specific capacity and acquired build replay; all Lục Duy consumer integration, entire technique/equipment/special predicates and geometry/cast/Boss cases not closed in R13. Do not repeat unchanged R10 finance/Core/gear tests. No gameplay coding.


### I.26 D16 R14 — production rebalancing proposal (2026-12-03)

Owner requested A source/combat closure and explicitly rejected fixed batch counts. Design candidate only; do not lock numbers, modify runtime, Core, EXP, existing wage entitlements, activate bulk mode, add Luyen Tam or claim final acceptance.

R13 readback: each track 37,563 normal batches, 367,785 worker ticks, 75,126 LT batch wage liability. Ordinary material breakdown: Linh Moc 48,853 units / 24,427 batches (all forest Lv1), Thanh Thiet 52,111 / 12,218 (mine up to Lv70), Huyen Thiet 918 / 918 (mine Lv10). Forest is 65.03% of batches. Source BuildingSystem normal units base + floor(level/10), duration max(base*max(.5,1-(level-1)*.005),1), material-specific batch percentage. SX-V55 optional bulk has separate common scale1000 and cycle plans: ore10000/60 ticks, wood8000/60, rice2500/60, herb2000/90, purple herb1000/180. Do not mix bulk amounts with normal consumer units or silently turn on pilot.

Counterfactual sensitivity only, ordinary R13 demand unchanged, carry surplus to next stage, existing mine orders unchanged, normal forest base2 and duration rounded up to whole ticks. Forest levels by five-realm band 1/10/20/30/40/50: 9,693 forest batches, 88,754 forest ticks; combined 22,829 batches / 212,269 ticks / 45,658 LT at unchanged 2 LT per batch. More aggressive 1/10/30/50/70/90: combined 20,401 / 181,944 / 40,802 LT; NOT recommended without gate/capital proof. These omit forest upgrade inputs and timing; cannot be treated as funded schedule or final savings. Generic facility candidate cumulative Lv1->50 requires 2,795 wood, 4,183 ore, 13,894 LT, 3,129 active minutes, Hall21; actual quote and gates take precedence. Recalculate extra inputs with sequential prior level, never use future productivity to finance its own upgrade. Lv90 candidate requires Hall41, not compatible with assumed Hall40 end plan without further capital.

Proposed selection policy: compare normal and bulk on consistent unit basis; batch count = ceil(max(0, eligible demand + justified reserve - available unreserved stock - funded confirmed arrivals)/actual batch yield); schedule only capacity- and wage-funded work by qualified actors, recompute after real receipts and keep stock/cash conservation. Choose level, number of sites, worker and batch size by net throughput, return on incremental capital, permitted source, upkeep, personal wage sufficiency, and stage critical path. No target fixed count; batch output/timing and pay are independently balanceable candidate parameters, never reward double counting. Separate discrete crafting items, normal resources, crops, loot, and component conversion. Compare 3 tracks, no mandated equal ownership/time or automatic scaling by demand.

96 open lines: 66 loot (22 IDs), 18 paid/converted component lines, 12 Than Mach Tinh (3,672 units across tracks) not selectable in current mine. Exact 90-case ledgers must join valid source/loot stock, payment, recipe/forge, roster, study and combat rights; no fictional receipts. Still OPEN: all D16 R13 outstanding combat predicates, source settlement and earned ownership; this entry is diagnosis and proposal, not R14 closure. No CI/Godot or gameplay executed.


### I.27 D16 R14 — dynamic rebalance execution and qualification correction (2026-12-03)

Owner A, baseline 08862821. [90-stage design replay](D16_COMBAT_INTEGRATION_R14_DYNAMIC_REBALANCE_90_20261203.json): c918c621, corrected ebef758d. [Facility candidate](D16_PRODUCTION_FACILITIES_CANDIDATE.json): b3f4e81b. No gameplay/EXP/Core/Save changes, no source activation, no Luyen Tam.

- SX-V55 units: only wood, common ore and Thanh Linh Thao consumer quantities scale x1000. At Lv1 normal wood/ore 12 units per 60 ticks versus bulk normalized wood8/ore10; not thousands-fold faster. Bulk Linh Coc 2500/60 and Tu Van Thao 1000/180 retain unscaled sinks, creating a serious excess risk. Keep normal reference, no mixing or pilot activation. Separate productive rate, batch granularity, compensation, prices and stock targets. Candidate wage proportional to exclusive productive ticks at 0.2 LT/tick matches 2 LT/10 ticks baseline; test individual solvency, no double compensation or vested wage loss. Not a final wage policy. Do not fund all progression with assumed ECO01 revenue.
- 150 vague capability predicates on 25 facility families replaced with prior settled level, Hall, authorized site, reserved materials/funds, qualified worker and elapsed construction. Feature activation is separately gated; retain all specialized existing gates (Mine/Field/Hall/Residence/Body etc.). Generic condition must never block ordinary productivity without measurable prerequisite. Candidate only.
- Evaluated 81 level-cap/start alternatives per base yield, three base-yield cases and three tracks. Replay uses prior Hall/Mine levels and sequential procurement of each forest upgrade's BOM at old rates before productivity increases. First pass correctly failed closed at unspecified milestone; corrected qualification replay is the relevant sensitivity. Ordinary/optimized base2 min-cash candidate Lv30, 23964 batches, 222452 gathering ticks, 47928 LT batch wages +4095 LT forest upgrade fees =52023 LT, extra 830 wood/1238 ore and 1268 construction minutes. Invested 24014/223026/52123 LT. Base2 faster candidate Lv50 23021/209419/59936 LT ordinary, invested 23070/209984/60034 LT. Base4 sensitivity Lv20 ordinary 16754/161123/35172 LT, invested 16766/161243/35196 LT; includes change to all modeled base ore yields including Huyen Thiet, not approved. No mandatory level or fixed batch target. Construction labor minutes, timing and actual cash funding not integrated; do not add ticks to minutes or claim total cost/savings. Existing mine and gear plans retained, no arbitrary grant.
- 96 source lines mapped to exact transaction plans: 66 eligible-life loot, 12 fragment conversion, 6 board purchase, 12 deep-vein candidate. Each Thần Mạch Tinh order 306 units needs 153 batches (2 each), existing candidate mine70, finite regeneration 2/16 minutes, >=6 reference 480-min days at 60 units/day; real source not selectable yet. Fragment conversion consumes 100 actual fragments, shared 20/day quota, max5 per request; board 160 LT reference, restock1. Loot retains source species/rate/risk plan. No actual receipts. 594 learning steps carried from R13 with source gates; no fabricated mastery. Initial six-person full gear order should be optional phased equipment, test first viable solo/party kit before requiring all 529 reference kills. Existing gear stats unchanged.
- 90 selected source rows and 90 corrected material/upgrade sensitivity rows, separate clearly labelled evidence; no earned ownership, actual personal transaction schedule, complete source/recipe/consumer or combat integration. Need canonical unified simulation including stage-specific mine, forestry, plots, other facilities, construction, prices, sales, training, first legal solo combat, progression, 96 actual source settlements, remaining Lục Duy/technique/set/affix/special/Boss/geometry/cast conditions. No repeat unchanged R10 core or R12/R13 passing fixtures. D16 OPEN; no Godot or CI attestation.


### I.28 D16 R15 — sanity corrections and conditional transaction execution (2026-12-03)

Baseline 69711d762ef6acfa4681e429d541b32258b492d7. Owner A. Preserve D03/D09/D11/D13/D15 locks, Core, EXP, one founder, one job, Injury, actual source rights and existing earned wage entitlements. No runtime gameplay/Save/feature flag changes; no Luyen Tam.

- [Source-only transaction and starter replay](D16_R15_SOURCE_TRANSACTION_AND_STARTER_REPLAY_20261203.json), ce1726d3. Executed 90 stage records and 96/96 model source deliveries, using seeded independent life loot, continuous source-only cash, daily shared market quota, exact fragment conversion and finite deep-vein reservoir/regrowth. Three tracks: 4117/4354/4196 eligible life fixtures, 612 mine batches each, 84 purchase transactions, 3 ECO01 model completions each, 2240 LT purchases, sect754 + person6 = gross3000 minus external spend2240. No conservation errors, blocked access control zero deliveries/gross. These are conditional source transactions, NOT actual battle results, real mine access, complete economy or gear craft settlement. Source-only budget excludes other costs; do not add its ECO01 income to R10. Source function retained verbatim for reproduction; stage node capacity assumption and fixed 4-minute life reference explicitly noted. 0/90 earned ownership.
- Split 72 later-floor first-realm learning steps from entry eligibility (retain actual source, floor, mastery and feature rights); no forced full kit or six synchronized disciples for first solo combat. Existing candidate Thanh Thiet Kiem uses 3 Thanh Thiet +1 Linh Moc, forge1, ordinary fee6 LT and active16 min, plus actual blueprint research, wage, materials and delivery. No monster-drop loop for this weapon; ownership not proven. Basic/compatible weapon/actor/map eligibility must be source-backed; Boss six-person rule remains. Full R12 build target is benchmark, not admission prerequisite. No automatic skill or weapon grants.
- [Economy ledger](D16_ECONOMY_LEDGER_PRICES_CANDIDATE.json), 0a098780: removed active 30-realm exponential wage proxy 15–864 from candidate authority and preserved as historical reference; five task qualification bands 15/20/25/30/35 LT per active hour (R8), no automatic realm salary. Reserve and settle exactly once, carry fractional wage entitlement, no duplicate batch and time pay, no loss of existing arrears. One canonical target unit per ID, normal reference only; isolate existing bulk saves/in-flight receipts, no blanket multiplier or migration. Price catalogue unchanged; full market equilibrium and personal solvency OPEN.
- [R15 offline combat model](D16_COMBAT_INTEGRATION_R15_EVENT_MODEL_20261203.mjs), c111ad68. R12 applied cast_start special effects at commit; R15 captures effects at true active cast initiation, uses castSpeedAdd once, passes snapshot to release without duplicate start, checks weapon and health cost before initiation. Existing source model preserved for prior evidence. Static source verification only; no execution regression of R15 combat yet. Must verify interrupted/missed casts, basic/active/mobility distinction, status and Boss timing, all remaining special/set/affix/technique/Luc Duy channels and geometry. R12/R13 tests do not attest new R15 model.

R15 PARTIAL. Full 90-case continuous roster/cash/recipes/build/skill/mastery/combat integration remains OPEN. No actual ownership, no Godot/CI PASS. Do not promote conditional fixtures to real receipts. Next execute unified earned progression model with real source-gated actors, source/cash/time and independent advancement, then focused R15 cast regressions and remaining effect consumers. No fixed batch or facility level target.
