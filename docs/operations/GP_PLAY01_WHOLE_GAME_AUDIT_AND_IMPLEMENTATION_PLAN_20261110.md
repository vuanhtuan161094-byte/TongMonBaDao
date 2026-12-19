# GP-PLAY01 — KIỂM TOÁN TOÀN GAME VÀ LỘ TRÌNH KHÉP KÍN GAMEPLAY

**Dự án:** Tông Môn Bá Đạo (Godot 4.7.2) · **một PR:** [#72](https://github.com/vuanhtuan161094-byte/TongMonBaDao/pull/72) · **nhánh duy nhất:** `integration/pve-p0-playable-ui-20261103`.  
**Mốc đọc mã đầu tiên:** `235f5d23b336ba17879da935f7d2acca6856c65c`, 10/11/2026. Mọi lần CODE tiếp theo **phải fetch HEAD mới nhất**, không mặc định mốc này là HEAD.  
**Người quyết định:** Chủ dự án; **scope chat GP-PLAY01:** quản lý Tông Môn, sản xuất, Kho, Luyện Đan, kinh tế, trang bị theo nguồn, dẫn nhập, giao diện chơi, Save/QA. **Chat khác** sở hữu kỹ năng, công thức combat, AI/quái/Boss, VFX/hitbox/movement chiến đấu.  
**Trạng thái tài liệu:** AUDIT + EXECUTION CONTRACT; không phải tuyên bố đã hoàn thành các giai đoạn. R0/R1 và Issue #56 vẫn là release train chính; GP-PLAY01 là **gói khép kín gameplay**, không tạo game/roadmap/Save độc lập.

## 1. Định nghĩa gameplay thành công

Làm cho Tông Chủ có **quyết định → đánh đổi → hệ quả thấy được → mục tiêu kế tiếp**, không chỉ nút hoạt động hoặc thêm số vào Kho.

### Vòng chơi xuyên suốt 1 Save (người chơi tự bấm, không QA fixtures)

**Tạo Tông Môn → tuyển đệ tử thật → xây/chọn cơ sở → phân 2 Mỏ / 2 Linh Lâm / 2 Linh Điền (hoặc cấu hình tối thiểu khả dụng) → công việc thật → mẻ vật tư ghi đúng vào Kho → tiêu đúng nguyên liệu vào Luyện Đan → mang thuốc thật đi săn PvE → nhận kill/loot/XP từ combat authority → tự uống thuốc trong bãi → trả về/điều trị Injury → chế tạo/đeo ít nhất một trang bị thật → có cải thiện thống kê/hiệu quả so với trước → Save/Exit/cold Reload → tiếp tục.**

`1.000 Tu Vi XP/phút` của V2 vẫn cộng khi PvE, nghề, chờ điều trị; EXP kill là cộng thêm. HP dùng Đan/kỹ năng, tử trận full HP + Injury=1; chữa Injury tại sect 30 ticks phí r1=1.500 LT/r2=3.000 LT, hoặc tự hồi 120 ticks miễn phí. One Active Job; thưởng kill không trùng, không có Kho loot thứ hai, tiền nội bộ chuyển ví≠tạo tiền.

### Chuẩn nghiệm thu

- **G0 technical:** focused và cumulative theo **đúng SHA**; không ngụy tạo PASS nếu còn FAIL liên quan; có log + exit code + file sửa cụ thể.
- **G1 real loop:** hoàn thành xuyên suốt trên một Save, không admin console/fixture/script seed ở game phát hành; cả 12 liên kết trên có biên nhận, UI thể hiện *trước/sau*; tương tác tự nhiên 10–15 phút khi dùng thời gian mô phỏng hợp lệ (không đồng nhất với 10–15 phút thời gian sản xuất bình thường).
- **G2 safety:** tồn Kho, LT, số Đan, XP, Injury, trang bị và tiến độ nghề có biến thiên đúng theo receipt, duplicate count=0, số dư âm=0, lost-job/softlock=0 trong những kịch bản đã kiểm.
- **G3 economy:** mô phỏng 1/7/30 ngày đúng source với các nhóm 6/30/90/480 đệ tử; có lương, thuế, chi phí mua vật tư, Đan tiêu, downtime và tiền mặt; không cần tự bịa nguồn r3+ để đạt dương.
- **G4 playable:** Windows 10 1280×720 chuột thật từ launcher chính thức, 3 cold launches và Save/Load; Android landscape/touch/FPS/RAM trên thiết bị truy cập được, nếu không thì **PENDING USER** chứ không báo PASS.
- **G5 product:** Tông Chủ có ít nhất 3 quyết định chiến lược có tác động (đội săn vs sản xuất; dự trữ thảo vs luyện thuốc; trả phí điều trị vs chờ), trạng thái thiếu nguyên liệu/tiền/nghề có đường khắc phục và phản hồi trên map/UI. Không biến game thành thao tác nhận thưởng mỗi phút.

## 2. Kiểm kê mã nguồn và trạng thái KHÔNG ĐÁNH ĐỒNG

Tree GitHub tại SHA đầu kiểm kê có 2.136 entries, trong đó 121 tệp dưới `godot/src/simulation/`, 81 dưới `godot/src/presentation/`, 145 `godot/tests/simulation/`, 93 entry `godot/tests/presentation/` (gồm metadata). Số tệp KHÔNG phải bằng chứng chất lượng.

| # | Miền kiểm toán | Source authority / nguồn đối chiếu | Thực tế xác minh được | Hở gameplay / kiểm tra tiếp | Trạng thái |
|---|---|---|---|---|---|
| 01 | ONE GAME, Tông Môn, màn hình 1280×720 | `p3_2_landscape_sect.gd`, `docs/P3_6A_PLAYABLE_VERTICAL_SLICE_SPEC.md` | Một scene UI thống nhất, nhiều panel/chức năng | Nút khó thấy/đè, phản hồi chưa phải một user journey thực | CODE, PHYSICAL QA PENDING |
| 02 | New Game, Nhà ở, tuyển đệ tử | `LiveGameRuntimeV2`, Recruitment, G0/G1/G2 tests | Có pipeline khởi tạo, tuyển thật và chỗ ở | Người mới có hiểu trình tự, nguồn tiền, giới hạn slot, cảnh báo softlock? | CODE, ONE-SAVE QA PENDING |
| 03 | Nhân sự, phân công, 1 Active Job | `WorkforceSystem`, `BuildingSystem`, GP02B1 | Có lệnh phân công, thời gian khóa trị thương | Nghề đang bận/đi săn/điều trị có thể bị chiếm slot hoặc kẹt lệnh; test O9/GP02 | CUMULATIVE FAIL trên SHA cũ |
| 04 | Mỏ | `BuildingSystem`, Mine producer, `WarehouseSystem` | Có nguồn Thanh Thiết và các output r1–r2 đã chứng minh theo selector | Sản lượng basic và SX V5.5 bulk chưa thống nhất, upgrade/cost cần cashflow thật | CODE/PILOT, BALANCE HOLD |
| 05 | Linh Lâm | `BuildingSystem`, Forest producer | Có Linh Mộc và chọn nguồn riêng | Nguồn khai thác mới cần GUI selector và đầu ra thật; chưa đủ cơ sở 30 cảnh | CODE/PILOT, BALANCE HOLD |
| 06 | Linh Điền | `SpiritCropRegistry` + `BuildingSystem` | Chỉ 3 cây có thật: Linh Cốc, Thanh Linh Thảo (Lv1), Tử Vân Thảo (Lv10) | Thu hoạch–Kho–Luyện Đan O9 FAIL; hạt giống giá cũ 3/4/14 LT khác đơn vị pilot ×1000; stock target và tiêu hao tranh chấp | CODE, P0 INTEGRATION FAIL |
| 07 | Kho/Vật tư | `WarehouseSystem`, `ResourceRegistry`, `_warehouse_operation_text` | Một Kho P3.7, có lượng/khóa/dự trữ, chống âm | `_warehouse_operation_text` **bỏ dòng có tồn=0, dự trữ=0, không khóa**; O9 yêu cầu luôn thấy “Thanh Linh Thảo” sau auto Alchemy. Phải log tồn thật rồi phân biệt UI đúng-hide-zero hay mất vật tư; **chưa đủ chứng cứ kết luận nguyên nhân** | P0 INVESTIGATE |
| 08 | Luyện Đan và thuốc | `MedicineCatalogueV2`, `AlchemyRecipeRegistry`, `SX01PillPolicy` | 119 recipe IDs/476 pill IDs nhưng **8 công thức r1–r2 authored**, 111 chỉ có thiết kế; 36 viên/3 phút áp dụng cho mẻ tương ứng, không phải tất cả mẻ | Nguồn thảo, người luyện, kho dự trữ, số thuốc/hunter/ngày, Q2–Q4 catalyst; công thức r3+ không có nguồn | P1 R1–R2 LOOP; R3+ HOLD |
| 09 | HP, Đan tự uống, Injury | `PveCombatAutoPillV1`, `PveInjuryTreatmentV1` | 80% HP, cooldown 5 giây, tiêu Kho 1 viên có receipt; Injury1, Sect 30/120 ticks | One Save/loop tự nhiên, 0 thuốc, 0 tiền, cooldown Save cạnh ranh giới ngày và UI phản hồi | CODE+FOCUSED GODOT PASS, user visual PENDING |
| 10 | PvE rewards/economy (không sửa combat) | `PvePerKillRewardV1`, `PveR12BalanceV1` | Base P0 75 Tu Vi +25 Luyện Thể per normal kill, teammate 40% trong 12 units; r1–r2 LT/bonus XP candidate vẫn `pve_r12_reward_pilot=false` | Người chơi hiện chưa có động lực kinh tế cân đối; cần loot → source-backed craft/market & đo kill/h, pill/h, injury/h; không bật fiat pilot mù | P0 LOOP GAP |
| 11 | Monster/map/wave/AI | `PveMultiCampPopulationV1`, `PveDistributedWorldV1` | Thanh Trúc Lâm 20 bãi/200 slot, **tối đa 40 active**/30 hunters; 2 cụm 10+10 chỉ metadata | Địa hình Bạch Thạch/Hắc Phong chưa thành Open World, FPS Android chưa đo; **combat writer phụ trách quái**, GP chỉ theo dõi tài nguyên/điểm vào/UI | HANDOFF OTHER CHAT |
| 12 | Trang bị/chế tạo | `EquipmentSystem.RECIPES` và `VALID_SLOTS` | **5 công thức** legacy, **3 slot** weapon/armor/talisman, 3 phẩm | Thiết kế mới 10+ slot, 12 phẩm, 24 set chưa chứng minh full runtime; thiếu source rơi → rèn → trang bị → sức mạnh với đúng quyền sở hữu | P2 GAMEPLAY GAP; COMBAT STATS OTHER CHAT |
| 13 | Công pháp/bản vẽ & kho sách | `TechniqueSystem`, `V63FeatureGates` | Legacy 6 công pháp, V63 catalogue data rộng, feature gates default OFF | Nguồn rơi học thật, tích hợp unlock/loadout/Save; **logic kỹ năng chat khác**; GP chỉ UI, sách, kho/chi phí theo interface | CROSS-CHAT HOLD |
| 14 | Shop/LT2/W2/T2 | `EconomySystem`, `docs/qa/SX_V55_R12_CASH_MATERIAL_BALANCE_20261110.md` | Shop NPC có quota/ngày, giá; LT2/W2/T2 r1–r2 là pilot source-backed nhưng OFF | 500 LT đầu không thể tự đảm bảo vòng 649.000 LT upgrade, bán NPC quota nhỏ; không tách phân bổ thuế khỏi tiêu hủy tiền; chế độ 0% thuế có thể softlock | P0 ECONOMY DESIGN/TEST |
| 15 | Vật liệu 30 cảnh | `ResourceRegistry`, `SX07B_PRESERVED_MATERIALS_SOURCE_GATE` | Báo cáo nguồn 11/630 ID đã đăng ký, 619 chưa đăng ký, 270 profile thiết kế không đồng nghĩa map thật | R3+ không có chuỗi source; tuyệt đối không chế tiền, item, drop, công thức giả | R3+ HOLD |
| 16 | Save/clock/offline | `SimulationState`, `SaveService`, `SimulationRuntimeClockV2`, One Save tests | P0 và PvE-CARE03 có official Godot headless/cold Save PASS ở SHA đã kiểm | 60/90/180 phút offline và full loop thao tác vật lý + crash recovery chưa có nghiệm thu chủ máy | TECH PASS PARTIAL, PHYSICAL PENDING |
| 17 | Mục tiêu, hướng dẫn, quyết định Tông Chủ | `docs/P3_6_SECT_MASTER_GAMEPLAY_LOOP_SPEC.md`, scene player UI | Spec có loop 5–10 phút quản lý và chú ý 0–3 ngoại lệ lớn/session | Chưa chứng minh có hướng dẫn thấy được, cảnh báo đường xử lý thiếu hàng, quyết định làm đổi gameplay thay vì chỉ nhấn nút | P1 GAMEPLAY GAP |
| 18 | VFX, kỹ năng, Boss và độ khó | `v63-quyen-doc-matrix.yml`, skill/MapBattle | 183 Độc Tu candidate đang được code/test ở cùng PR | Một số V63 CI FAIL, chưa có QA chiến đấu thực và FPS thiết bị | EXCLUDED — OTHER CHAT |
| 19 | Launcher/Windows/Android & release | `docs/operations/TMB_ONE_GAME_RELEASE_TRAIN_CANONICAL_20261104.md`, Issue #56 | Godot CI Linux; Windows launcher từng có Intel crash; main chưa merge | 3 cold starts, mouse, same-Save, FPS/RAM Android, SHA post-merge | R2/R3/R4/R5 OPEN |

**Lưu ý trạng thái:** cột CODE/TESTED/PLAYER-AVAILABLE/VISUAL-ACCEPTED/RELEASED tách riêng; việc có 119 recipe IDs không chứng minh 119 công thức có nguyên liệu và nút dùng.

## 3. Bằng chứng hiện hành và 3 lỗi ưu tiên

### Cổng QA trên mốc đọc `235f5d23b`

- PVE-P0 official 4.7.2 **whole SUCCESS** [run #42853619295](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42853619295) trên **đúng** SHA đó. Không thay thế GP/O9/SX/Windows QA.
- P3 O9 M2 [#42851571699](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42851571699) **FAIL** tại `O9 Warehouse projection is missing Thanh Linh Thảo`. Cùng fail ở Economy-A [#42851571522](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42851571522), GP02C1 [#42851571376](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42851571376) và GP02B1 [#42851571763](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42851571763). Các workflow trùng fail cùng test không phải 4 lỗi độc lập.
- GP02C1 run #42851571376 cũng ghi `legacy_participant_occupation_conflict` trong log. Phải xác minh nguyên nhân, không xóa guard khi chưa chứng minh có lỗi nghiệp vụ.
- V63 matrix latest source SHA đang do **chat combat** thực thi; không sửa source/log của combat trong gói này. Đây là blocker release liên ngành, không phải quyền sửa skill.
- Tính toán LT2/W2/T2, 1/7/30 ngày ở `SX_V55_R12_CASH_MATERIAL_BALANCE` là scenario, **chưa phải** 30 ngày runtime chơi thật. Không bật pilot từ mô phỏng giấy.

### Điều tra O9 cần làm, không đoán trước root cause

1. Dùng một fixed-seed NewGame/Save, log Kho `thanh_linh_thao` `before_crop, after_crop, before_alchemy, after_alchemy, after_autoplay`; log `warehouse_rule reserve_min/locked`, plot/job pending, số mẻ `sx01`.
2. So `WarehouseSystem.quantity/available_quantity` với UI `_warehouse_operation_text`. UI hiện bỏ hiển thị vật liệu 0 tồn/0 dự trữ/không khóa; nếu Kho thật về 0 sau auto luyện Đan thì lỗi có thể nằm ở **kỳ vọng test/UI không mô tả nguồn đã tiêu**, không phải mất hàng.
3. Không sửa test chỉ để xanh. Nếu zero thực là bình thường, thay bằng projection rõ: **Thanh Linh Thảo 0 tồn / đã tiêu vào job nào / cần tiếp theo bao nhiêu / ETA từ Linh Điền** dựa trên dữ liệu thật. Nếu biến mất do settlement/duplicate, sửa canonical source và test biên nhận.
4. Chạy `p3_o9_m2_production_rehearsal_test.gd` strict + O4/O5/O7/O8, GP02C1, GP02B1, Economy-A + 3-process cold Save. PASS chỉ khi UI và số dư Kho đồng nhất trong cả mẻ đã tiêu hết.

## 4. Backlog thực thi theo các cổng, KHÔNG song song shared files

| Gate | Mục tiêu người chơi | Công việc kỹ thuật cụ thể (sẽ phân rã ở packet đầu) | Điều kiện mở cổng sau |
|---|---|---|---|
| **GP0 — TRIAGE** | Game không mất vật tư/đơ hoặc sai trạng thái | Reproduce O9 Thanh Linh Thảo, GP02C1 occupation, affected Economy-A; khóa nhánh V63 về writer combat; đối chiếu versions/UI tests; sửa lỗi non-combat có log | O9 + GP02 + Economy-A focused PASS trên cùng SHA, nếu unrelated đỏ phải ghi rõ |
| **GP1 — FIRST 5 MINUTES** | Người mới biết phải làm gì | Audit NewGame/Residence/Recruit/Workforce, một hướng dẫn theo hành động thật (không quà miễn phí), tooltips điều kiện, 3 trạng thái công việc `ready/busy/blocked` | 6 bước dẫn nhập bấm được trong One Game, không phải mock; UI 1280x720 không chồng |
| **GP2 — TRI-FACILITY** | Có vật tư đầu vào dùng được | 2 Mỏ +2 Lâm +2 Điền hoặc nhóm nhỏ khả dụng; source selector thật r1–r2, ETA, số lượng mỗi mẻ, freeze current jobs, ưu tiên từ Kho; giải quyết lệch basic/bulk, không bật 30-rank | Nguồn→Kho đúng 1 lần/mẻ, auto-repeat không mất tiền và không tạo tài nguyên giả; cold reload giữa job |
| **GP3 — MEDICINE** | Tạo được Đan để đi săn | Authored r1–r2 BOM; giống/giá trồng, Hall/worker/profession, Q1–Q4 đủ catalyst thật; stock target theo số hunter và reserve; Đan ở Kho → tiêu PVE-CARE03 | 1 mẻ có input/worker/timer real → item thật, 1 viên tiêu trận/hồi HP trên snapshot, thiếu thuốc có phản hồi/không softlock |
| **GP4 — PvE ECONOMIC HANDOFF** | Đi săn có lý do và không phá kinh tế | Nhận receipt HP0/loot/XP từ chat combat, **không sửa damage/skill/monster**; hiển thị EXP bonus vs 1.000 Tu Vi/min nền, loot→Kho, phí thuốc và Injury, ledger personal/sect; 6/12/18 kills/h chỉ sensitivity | 0 double credit; gross/net/medicine cost rõ; không unlock r3+ hoặc cộng tiền từ UI |
| **GP5 — EQUIPMENT/REWARD USE** | Phần thưởng tạo sức mạnh thật | Ưu tiên 5 recipe legacy có nguyên liệu thật; đúng owner Sect Warehouse → forge → item instance → equip/trade/lock → Save. Mở rộng 10 slots/V2 sau khi có migration và interface combat owner | Có 1 trang bị rèn từ vật tư kiếm được, được đeo, combat writer xác nhận thống kê thay đổi; Save giữ item ID, ownership, slot |
| **GP6 — TÔNG CHỦ DECISIONS** | Game có chiến lược/tiến triển | Chính sách dự trữ Kho, ưu tiên thuốc, phân 2/2/2, phân đội săn/hậu cần, mục tiêu/ngưỡng mở công trình thật, task-rail tối đa 0–3 cảnh báo cần làm/session; không spam reward | 3 lựa chọn tạo 3 hậu quả thực, hiển thị trước/sau; AI tự chạy khi không can thiệp |
| **GP7 — ECONOMY STRESS** | Không giàu vô hạn/thiếu vốn kẹt game | 1/7/30 ngày cùng Save: 6/30/90/480 roster; tính LT2 source, W2 topup đúng, T2 transfer, mua NPC, giống, thuốc, mẻ rèn, hỏng trận, Injury wait/cost; Monte Carlo loot có seed | Không xuất hiện giao dịch âm, không double claim, không default tiền fake, player không buộc NPC mua tài nguyên chưa có source; báo percentile có n, seed |
| **GP8 — ONE GAME QA** | Mở được game để chơi | Official Godot exact SHA, launcher Windows 3 lần, chuột 1280×720, complete playable path + cold Save, Android ngang, LOD và FPS/RAM; R2/R3/R4 | Evidence screenshot/recording và logs thật; chưa có máy thì PHYSICAL PENDING |
| **GP9 — MAP EXPANSION GATE** | Mở vùng mới khi sẵn sàng | Giữ Thanh Trúc Lâm 20 bãi, 40 quái active; UI 2 nhóm 10; chỉ mở Bạch Thạch Khê/Hắc Phong Cốc khi combat writer bàn giao terrain/nav/real monster source và FPS | Scene/map ID/Save, entrance/exit, loot/accounting hợp lệ; không nhân 40 quái mỗi map |
| **R5 — RELEASE** | Một bản duy nhất hoạt động | Hòa giải `main` riêng, retarget PR #72, official post-merge SHA, release+launcher khi user duyệt | Không merge trước R2–R4 + gameplay GP1–GP8 đủ evidence |

**Thứ tự mặc định GP0→GP1→GP2→GP3→GP4→GP5→GP6→GP7→GP8. GP9 là cổng mở rộng sau, không cản vertical slice r1–r2.** Một cổng có thể có 2–3 subpacket nhưng không được mở rộng chung `MapBattleV2`/V63.

## 5. Ma trận giao diện giữa hai chat — hợp đồng khóa xung đột

**GP-PLAY01 (chat này) READ ONLY đối với:** `godot/src/simulation/combat/map_battle_v2.gd`, `map_battle_snapshot_v2.gd`, `combat_stats_v2.gd`, `monster_catalogue_v2.gd`, `hunting_pve_run_v2.gd`, `pve_per_kill_reward_v1.gd`, `pve_combat_auto_pill_v1.gd`, toàn bộ `v63_*combat*`, `v63_*skill*`, shader/VFX/atlas. Không sửa hành vi chiến đấu, DoT, skill, Boss, auto-target, spawn hoặc đạo cụ VFX. Cần combat fix → ghi issue rõ, giao chat chuyên trách.

**GP writer được phép đề xuất packet cụ thể trên:** `BuildingSystem`, `SpiritCropRegistry`, `AlchemyRecipeRegistry`, `MedicineCatalogueV2`, `WarehouseSystem`, `EconomySystem`, `WorkforceSystem`, `EquipmentSystem` (chỉ kinh tế/ownership/forge không đụng combat stats), một scene `p3_2_landscape_sect.gd` có integration owner, tests O4/O5/O7/O8/O9, docs/agent. Trước CODE từng packet phải đọc diff HEAD mới nhất và kiểm tra writer khác; `State/SaveService/Clock` mặc định read-only.

**Interface bên combat cần bàn giao cho GP:** (1) encounter ID/real HP0 kill ID/loot receipt exact-once; (2) species/grade/realm/difficulty dữ liệu hợp lệ; (3) delta Tu Vi, Luyện Thể, personal LT (nếu enabled) và vật phẩm vào Kho; (4) tiêu Đan và Injury transition; (5) item equipment effective stats before/after (chỉ quan sát); (6) thời gian thực chiến/kills/h/damage taken/deaths/h/FPS on source SHA. GP không tự cấp loot hoặc sửa hệ số chỉ vì UI cần số.

**Bàn giao SHA:** mỗi chat gửi `branch + HEAD + diff files + interface changes + tests + result + compatibility`. Nếu cùng chạm `p3_2_landscape_sect.gd`/RuntimeOwner thì chỉ một writer tích hợp commit tại một thời điểm; yêu cầu patch/handoff thay vì overwrite.

## 6. Kiểm thử nghiệm thu cụ thể, chống "có code nhưng không có game"

| Test/cảnh chơi | Input thật | Output/receipt phải có | Fail cứng |
|---|---|---|---|
| Onboarding | NewGame → dựng Nhà → tuyển thật | Nhà có chi phí, candidate nhận đúng, roster+1, Save | Item/tiền free không nguồn, UI bấm mà không đổi |
| Mine/Forest | chọn worker/mỏ/lâm + chạy đủ timer | đúng ID/qty vào một Kho; nghề EXP một lần | Lặp receipt, công việc x2, mất worker |
| Field | chọn Linh Cốc/Thanh Linh Thảo, trả giống | plot đúng ETA, thu vào Warehouse và can replant | Kho hiển thị sai nguồn, âm tiền |
| Alchemy | chọn recipe authored, worker/hall hợp lệ | nguyên liệu trừ 1 lần, đan đúng số sau timer, cold Save không mint | Job hoàn thành nhưng thuốc mất/nhân đôi |
| Combat interface | đội thật vào bản đồ có source | loot+XP receipt, Đan đã trừ, Injury riêng HP, Save | duplicate, HP=1 sau hồi sinh V2, 1000 passive XP bị thay |
| Gear | forge 1 recipe có nguồn, cấp cho đệ tử | item instance/owner+slot, saved, combat side read-only reports delta | bán và đeo cùng item, cấp vật phẩm giả |
| Economy | no-tax/100%-tax, 0 viên thuốc, 0 tiền, 30 đệ tử | bù trừ lương/thuế minh bạch, đường hồi miễn phí, không softlock | thiếu vốn vĩnh viễn không thể tiến |
| UI/launcher | mouse/touch từ launcher chính | 1280x720 legible, scene không đóng khi đổi tác vụ, đúng Save sau restart | auto-close panel, crash, nút che nút |

### Yêu cầu hồ sơ bằng chứng tối thiểu

Ghi vào CURRENT_CHECKPOINT sau mỗi gate: `gate / source SHA / files / test command / workflow run ID / step exit / focused & cumulative / ledger deltas / screenshot state / known fail / owner-physical PENDING / next gate`. Không gắn 'DONE' từ source-only hoặc simulated 30 ngày. Không ghi lại thiết kế bị hủy (chữa HP bằng 3 LT/10HP).

## 7. Cổng đầu tiên có thể thực hiện ngay — GP0 O9 + GP02/Economy (không combat)

1. Fetch HEAD mới nhất, xem `git diff` đối với `p3_2_landscape_sect.gd` và writer ownership; đọc trực tiếp O9 lỗi `Kho không thấy Thanh Linh Thảo`.
2. Reproduce O9 với đúng seed/timer; **đầu tiên chạy read-only diagnostics**: tồn Kho trước/trong/sau luyện, plot ETA, nhu cầu đứng chờ, UI projection; xác định bug source vs UI vs test contract.
3. Chỉ sửa đường không-combat có bằng chứng. Không tăng số cây/tiền/Đan để ngụy trang test. Không đổi active producer job hoặc Save cũ.
4. Focused official Godot 4.7.2 O9 + O4/O5/O7/O8; GP02C1/GP02B1/Economy-A; cold reload, One Active Job; trước khi nâng GP1 báo SHA+log, no fake PASS.
5. Chuẩn hóa guide first-time theo source thật, nếu O9 đã đủ xanh. Sau đó GP1→GP3 để sớm có gameplay r1–r2 hoàn chỉnh trước khi đẩy mở rộng r3+.

## 8. Tổ chức Agent và quy tắc báo cáo

Agent contract độc lập: `/.agents/skills/tmb-gameplay-closure/SKILL.md`. Mỗi lượt agent: đọc `AGENTS.md` → source live/HEAD → `CURRENT_CHECKPOINT.md` → tài liệu này → đúng skill specialist cần dùng. **Một writer/subsystem**, không tự spawn nhiều agent hay Codex để đụng file khác, không tạo nhánh/merge. Khi bàn giao chat mới vẫn dùng **cùng** master MD, update status ở checkpoint/handoff chứ không tạo 7 roadmap mới.

### 3 lựa chọn tiếp công việc (luôn đưa cho user)

- **A — Đề xuất:** GP0: sửa O9 Thanh Linh Thảo/kho/đan + GP02/Economy theo log, focused/cumulative Godot đúng SHA, giao diện không giả, không combat.
- **B:** GP1–GP3: hoàn thiện nguyên liệu → Kho → Luyện Đan → thuốc ở r1–r2, chỉ sau khi G0 đã đủ green/baseline noted.
- **C:** GP8: chuẩn bị và chạy nghiệm thu launcher/one-save Windows 1280×720, Android nếu có môi trường, giữ physical PENDING khi không truy cập.

**Câu lệnh tiếp tục mặc định cho agent:** “Tiếp tục GP-PLAY01 trên PR #72 từ HEAD mới nhất; đọc AGENTS.md, CURRENT_CHECKPOINT.md, GP_PLAY01_WHOLE_GAME_AUDIT_AND_IMPLEMENTATION_PLAN_20261110.md và skill tmb-gameplay-closure; triển khai GP0 điều tra/sửa O9 production Warehouse Thanh Linh Thảo và related GP02/Economy có bằng chứng, không chỉnh combat/skill/VFX/monster, không tạo nhánh/merge/SaveService; chạy official Godot 4.7.2 focused+cumulative và ghi exact SHA/log cùng 2–3 options tiếp.” 


## 9. GP0 — Kết luận lỗi O9 từ real Godot trace và sửa hiển thị (10/11/2026)

### 9.1 Evidence xác minh, KHÔNG phỏng đoán mất nguyên liệu

[O9 diagnostic #42860947645](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42860947645) trên SHA `3c300fbd01b21bd7d5618bfef276e790b6ce6d3e` đã **FAIL** với trace `GP_PLAY01_G0_O9_SOURCE_DIAG`:
- `state.tick=132`, `Warehouse.thanh_linh_thao.quantity=0`, `available=0`, `reserve_min=0`, `locked=false`.
- Field plot `crop_id=thanh_linh_thao`, `status=growing`, `routine_yield=3`, `finish_tick=139` => **7 phút mô phỏng còn lại**, chưa thu hoạch vào Kho.
- `alchemy_jobs=[]` ở tick quan sát; `hoi_xuan_dan` có **2** viên thật trong Kho; nguồn gỗ/ore vẫn tồn và giữ dự trữ theo hợp đồng.
- Hàm UI `_warehouse_operation_text()` bỏ qua mọi dòng có **tồn=0, reserve=0, không locked**. Đó là **root cause trực tiếp của dòng Thanh Linh Thảo bị ẩn** ở O9. Trace không chứng minh mất/nhân bản vật tư. Bài O9 trước đó đã kiểm tra đúng 3 cây tiêu vào mẻ thuốc và thuốc chỉ sinh sau timer.

### 9.2 Source correction (không đụng combat/gameplay ledger)

- Commit `e9f03ab4b7ab1196681d88e96d5e7116c0268167`: chỉ sửa `godot/src/presentation/p3_2_landscape_sect.gd`, thêm read-only `_warehouse_pending_field_harvest()`. Chỉ đọc **actual** `BuildingState.production_state.plots` với `status=growing` và crop có thật trong `SpiritCropRegistry`. Không gọi sản xuất, không ghi `WarehouseSystem`, không đổi giờ gieo/hái hoặc cấp nguyên liệu.
- Hiển thị tách bạch **tồn / dùng được / đang trồng (~routine_yield cơ bản) / ETA mẻ gần nhất**. Chẳng hạn tick132: `Thanh Linh Thảo ×0 · dùng được 0 · đang trồng ~3 (còn 7 phút mô phỏng)`. Dấu `~` là sản lượng cơ bản dự kiến, lucky bonus chưa biết. Đếm `stocked_types` vẫn chỉ những item thật có số lượng >0. Không sửa SaveService hay loot.
- Commit `f64fe4c6e1caf0b64f7eef20423324593aed1887`: chỉ tăng độ chặt cho O9, khẳng định zero stock/plot ETA chính xác và **gọi UI không làm thay đổi Kho**. Giữ điều kiện FAIL nếu thiếu hiển thị, không xóa test.
- Giới hạn UX cần theo dõi khi GP2 mở nhiều luống: `quantity` đang cộng tất cả plot chờ, `finish_tick` là lần gần nhất; người chơi cần hiểu là ETA mẻ gần nhất, không phải toàn bộ lượng chờ cùng về. Chỉ mở rộng hiển thị từng luống nếu QA chứng minh gây hiểu lầm/tắc UI.

### 9.3 CI evidence (không đồng nhất SHA code và SHA test)

- [O4 Field #42863008934](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42863008934) — **SUCCESS** trên runtime SHA `e9f03ab4`.
- [O7 Forest #42863009197](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42863009197), [O8 Alchemy #42863008887](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42863008887), [O9 full #42863009229](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42863009229) — **SUCCESS** trên runtime SHA `e9f03ab4`. O9 log có `P3 O9 M2 MULTI-PRODUCER REHEARSAL PASS`, O8 `P3 O8 ALCHEMY FIELD-PILL-CONSUMER TEST PASS`, O7 `P3 O7 LINH FOREST GENERIC BUILDING JOB TEST PASS`.
- [O9 enhanced QA #42863105599](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42863105599) — **WHOLE WORKFLOW SUCCESS** ở SHA `f64fe4c6e1caf0b64f7eef20423324593aed1887`: O9 M2, O8 Alchemy, O7 Linh Lâm và P3.6A slice đều PASS, strict exit 0. This is official Godot 4.7.2 headless/harness acceptance, not physical player acceptance.
- Economy-A [#42863008727](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42863008727), GP02B1 [#42863009222](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42863009222), GP02C1 [#42863009220](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42863009220) chạy trên code SHA `e9f03ab4`: kết luận WHOLE sẽ cập nhật vào CURRENT_CHECKPOINT + NEXT_CHAT_HANDOFF sau khi các run hoàn tất. Các focused GP02C1 T01–T23 và GP02B1 trước đây PASS; lỗi được chứng minh hiện tại là O9 chained, không tự xóa guard để “chữa” lỗi không tồn tại.
- Windows E:/PC chuột thật và Android vật lý **PENDING USER**. Không merge, không tạo nhánh, không chạm SaveService/combat.

### 9.4 GP0 tiêu chuẩn hoàn thành

1. O9 HEAD code + enhanced test: toàn bộ strict Godot 4.7.2 workflow SUCCESS.
2. O4/O5/O7/O8/GP02B1/GP02C1/Economy-A affected cumulative SUCCESS trên đúng code SHA, hoặc ghi tường minh một unrelated failure có log, không gọi FULL PASS.
3. One Active Job, thực vật tư 0/pending và UI read-only, anti-repeat/cold Save giữ nguyên.
4. Cập nhật checkpoint/handoff theo logs. Sau khi GP0 PASS → bắt đầu GP1 NewGame/Residence/Recruit/player onboarding.

## 10. GP0 follow-up / GP1 first-five-minutes gate (2026-11-11)

**Cumulative evidence on exact Economy/GP02 code SHA `e9f03ab4b7ab1196681d88e96d5e7116c0268167`:** GP02C1 [#42863009220](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42863009220) and GP02B1 [#42863009222](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42863009222) each completed SUCCESS with full P3.7/O9/SAFE regressions. Economy-A [#42863008727](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42863008727) attempt 1 was CANCELLED during the last standalone O6 Mine/Forge test (Godot started 17:43:05Z, workflow cancelled 17:45:25Z); all previous focused and cumulative steps succeeded. Exact O6 PASS/FAIL **not yet observed**. GitHub accepted rerun of job 129993843260; attempt 2 job 130253700592 IN_PROGRESS at last query. This is not license to call GP0 fully closed, and the rerun SHA is older than the concurrently advancing PR #72 HEAD. Windows/Android physical pending.

**GP1 READ-ONLY audit anchor:** PR #72 SHA `1625ecb38e731a8b49ea5f75dc4f04e89224166f`. The old proof `_build_task_rail` is intentionally disabled in `p3_1_landscape_sect.gd`; `p3_6a_playable_slice_test.gd` asserts it stays absent. `tri_facility_recruited_hs09_flow_test.gd` source exercises real NewGame 6/8 + starter house; paid Residence construction cost check (wood 40, ore 30, spirit stones 500); Dẫn Tiên recruitment-token debit; one genuine recruit to roster 7; profile → workforce assignment → cold Save/Reload. These are **code/test inspection**, not a current-SHA Godot run or physical QA.

### GP1 proposed user journey (not implemented in this audit)

1. **NewGame / Đại Điện:** show only a concise active next action derived from canonical starter state; no free rewards or duplicate tutorial-save state.
2. **Nhà ở:** explain existing starter house and 6/8 capacity; show actual construction cost/available balance, with an optional paid expansion. Do **not** mislead user that a second House is mandatory before first recruit.
3. **Dẫn Tiên Đài:** open the real platform and show recruitment-token balance and actual blocking reason; no fake recruit candidates or bypass.
4. **Tuyển:** spend exactly one real Chiêu Mộ Lệnh for the actual candidate queue, accept only when housing capacity permits, roster +1 and real deep profile.
5. **Phân công:** open canonical quick assignment and explain `ready / busy / blocked` via actual `WorkforceSystem`/GP02B1 guard, active plots, timed recipes, Injury and treatment locks. A denied assignment must leave state unchanged and show an actionable reason.
6. **Bắt đầu công việc:** choose an eligible Mine/Forest/Field instance with real worker authority; indicate progress/status; preserve assignment and material flow through cold Save/Reload. Never close the panel merely for assigning a worker.

**GP1 CODE gate after GP0:** single integration owner for `p3_2_landscape_sect.gd` and scene changes, avoid the other chat's combat scripts. Implement a small, contextual **action guide**, not an obsolete static task checklist; derive steps from real state. Keep one-save G1 → GP01 → P3 O2 → GP02B1 → P3.6A and O9, official Godot 4.7.2 focused + cumulative on exact new source SHA; inspect 1280×720 overlap/readability and physical Windows/Android as PENDING USER until actual interaction evidence. Do not change `SaveService`, combat/skills/VFX/monsters or release branch.

## 11. GP1 CODE — tương tác NewGame và bằng chứng chính xác (11/11/2026)

- **O2 EXACT-SHA WHOLE SUCCESS now verified:** [#42941093322](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941093322) official Godot 4.7.2 on `69bae3983803574c6e7cb1bb9e3e32942584f7a9`: 25/25 job steps SUCCESS; logs `P3 O2 RECRUITMENT MAP TEST PASS`, `P3.7C1 FOUNDATION + DAN TIEN RECRUITMENT TEST PASS`, child-process `TRI03_OWNER_TEST` gp01/gp02a/o5/o6 all `exit=0`, `P3.6A PLAYABLE SLICE TEST PASS`, 1280×720 screenshots/artifacts. This certifies the integrated guided recruitment-to-workflow code path under headless/virtual-display QA; not owner-operated mouse or Android PHYSICAL_PASS. Economy-A/GP02B1/C1 cumulative jobs still need final conclusion and GP0 overall remains open.


- **GP1 O6 end-to-end exact gameplay code SHA PASS:** [P3 O6 #42941014393](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941014393) completed WHOLE SUCCESS on `a451cebba8ec24e1beb9396ec23e38c9b9d2e6e1`. Official Godot 4.7.2 logs: `P3 O6 M1 END-TO-END RELEASE REHEARSAL PASS`, `P3 O5 REAL PRODUCE-SPEND LOOP TEST PASS`, `P3.6A PLAYABLE SLICE TEST PASS`. No physical GUI implication.

- Source implementation `a451cebba8ec24e1beb9396ec23e38c9b9d2e6e1` in `godot/src/presentation/p3_2_landscape_sect.gd`: a lightweight 352×149 contextual guide below "XÂY DỰNG", local dismiss, hidden during genuine fullscreen/popup/construction/PvE UI. Stage/call graph: `hall → _open_building(DEST_MAIN_HALL)`; `housing → DEST_RESIDENCE`; `recruit → DEST_GUIDANCE`; `assignment → _open_disciple_quick_assignment` with actual eligible actor; `production → _open_building` on genuine assigned worksite. If no eligible worker, show busy/blocked explanation instead of pretending assignment succeeded. Real 6/8 starter capacity means no forced extra House. Local viewed markers are UI hints only and never change Save.
- Focused assertions `69bae3983803574c6e7cb1bb9e3e32942584f7a9` in `godot/tests/presentation/p3_6a_playable_slice_test.gd`: visible actual guide, Hall/residence action truth, available space, tokens/stock/roster all unchanged by merely viewing guide. Existing canonical `tri_facility_recruited_hs09_flow_test.gd` covers real order debit, real recruit, profile/workforce assignment and cold Save; `p3_o2_recruitment_map_test.gd` covers capacity/queue. These are complementary tests, not proof of owner hand-play.
- [P3.6A #42941014476](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941014476) **WHOLE SUCCESS**, official Godot 4.7.2 on `a451cebb` **before** test extension. [P3.6A #42941093339](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941093339) **WHOLE SUCCESS** on exact `69bae398`, log `P3.6A PLAYABLE SLICE TEST PASS` and strict teardown. [O9 #42941014416](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941014416) **WHOLE SUCCESS** on GP1 code `a451cebb`, with O9/O8/O7/P3.6A PASS. GP02B1/C1, O2/O6/O9 and Economy-A push regressions on GP1 source SHA `a451cebb` likewise **PENDING FINAL**.
- CI O6 evidence from [#42863009314](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42863009314) is SUCCESS on earlier `e9f03ab4`, while Economy-A [#42863008727](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42863008727) attempt 1 was CANCELLED at the global 30-min job deadline just as O6 was running. [c9acc041](https://github.com/vuanhtuan161094-byte/TongMonBaDao/commit/c9acc041b2d422fa3078bc1919b694713f177296) safely adjusts Economy global timeout to 45 minutes, test behavior/assertions unchanged. Economy-A #42863008727 attempt 2 also ended **CANCELLED at O6** after full P3.7 and prior steps SUCCESS; its 30-minute time budget is unchanged for the historical attempt. New 45-minute workflow #42940294516 and GP1 cumulative workflows require final conclusions before GP0 total closure.
- Do not mark GP1 physically accepted from preview screenshot or headless. Windows 1280×720 real mouse and Android touch/FPS/RAM PENDING USER. New source may overlap a separate V63 writer's future changes: fetch live HEAD and diff before every additional GP integration write.

## 12. GP0 TECHNICAL CLOSURE / GP1 outstanding Economy-A — 2026-11-11

- **GP0 TECHNICAL CLOSED (official Linux Godot 4.7.2, not physical release):** [Economy-A #42940294516](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42940294516) **WHOLE SUCCESS** on exact code+CI SHA `c9acc041b2d422fa3078bc1919b694713f177296`, job `130260213820`, **34/34 steps SUCCESS**. Log confirms `ECONOMY-A PLAYABLE V2 TIMERS + WAGES + MARKET + PERSONAL + SAVE + OFFLINE: PASS`, `GP-02C1 T01-T23 FOCUSED TERMINAL/RECOVERY/COMPATIBILITY PASS`, `GP-02B1 V2 BACKEND OCCUPATION + OFFLINE + LEGACY ISOLATION: PASS`, `P3 O9 M2 MULTI-PRODUCER REHEARSAL PASS`, `P3.7C1 FOUNDATION + DAN TIEN FULL GATE: PASS`, and **unmodified** `P3 O6 M1 END-TO-END RELEASE REHEARSAL PASS`. No job error. Historical [#42863008727](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42863008727) two CANCELLED attempts remain accurate historical CI status; solely 30→45 minute timeout edit `c9acc041`, no assertion/code masking.
- **GP1 focused + GP02 cumulative source evidence:** [O2 #42941093322](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941093322) **WHOLE SUCCESS** on `69bae3983803574c6e7cb1bb9e3e32942584f7a9`; [P3.6A #42941093339](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941093339) WHOLE SUCCESS on same test SHA. [O6 #42941014393](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941014393), [O9 #42941014416](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941014416), **GP02B1 [#42941014412](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941014412) and GP02C1 [#42941014564](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941014564) ALL WHOLE SUCCESS** on exact GP1 gameplay SHA `a451cebba8ec24e1beb9396ec23e38c9b9d2e6e1` (GP02 latest logs `P3.7C1 FOUNDATION + DAN TIEN FULL GATE: PASS`, no critical errors). [Economy-A on GP1 #42941014533](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941014533) has P3.7 step SUCCESS and independent O6 IN_PROGRESS at this checkpoint; **do not mark GP1 total technical acceptance until whole run succeeds**.
- **Source provenance:** comparing tested GP1 SHA `69bae398` against branch HEAD at audit found only non-runtime documentation updates; a separate V63 writer added design records. No code/test assertion edits in this GP0 closure. PR #72 still Draft/open, one branch, not merged; SaveService and combat/skill/monster/VFX untouched. Windows real mouse 1280×720 and Android landscape FPS/RAM/Save remain **PENDING USER**; technical GP0 is not release/physical PASS.

## 13. GP1 TECHNICAL ACCEPTANCE — 2026-11-11

**GP0 TECHNICAL CLOSED / GP1 TECHNICAL ACCEPTED, OFFICIAL GODOT 4.7.2 EXACT TESTED SHAs.** No game release/Windows/Android physical claim.

- **GP0 Economy-A:** [run #42940294516](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42940294516) exact `c9acc041b2d422fa3078bc1919b694713f177296`, official 4.7.2, **WHOLE SUCCESS 34/34**; Economy-A, GP02B1/C1, O9, SAFE, full P3.7C1 `PASS`, independent unchanged O6 `P3 O6 M1 END-TO-END RELEASE REHEARSAL PASS` at 2026-11-11 02:10:24Z. Changes to workflow only global 30→45 minute timeout; assertions intact, no gameplay edit.
- **GP1 focused and NewGame→House→Recruit→Work→Save gate:** [P3.6A #42941093339](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941093339) and [O2 #42941093322](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941093322) **WHOLE SUCCESS** on `69bae3983803574c6e7cb1bb9e3e32942584f7a9`, including TRI03 child-process GP01, GP02A, O5 and O6 exit 0 and visual capture 1280×720. GP1 scene code authored at `a451cebba8ec24e1beb9396ec23e38c9b9d2e6e1`, with read-only contextual guide; no SaveService change, no fake paid construction or resource grants.
- **GP1 exact gameplay SHA cumulative:** [GP02B1 #42941014412](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941014412) **WHOLE SUCCESS** with `P3.7C1 FOUNDATION + DAN TIEN FULL GATE: PASS`; [GP02C1 #42941014564](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941014564) **WHOLE SUCCESS** with T01–T23 and P3.7C1 PASS; [O6 #42941014393](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941014393) **WHOLE SUCCESS**; [O9 #42941014416](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941014416) **WHOLE SUCCESS** with O7/O8/O9; and **Economy-A #42941014533** [full run](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42941014533) official Godot 4.7.2 **WHOLE SUCCESS 34/34**, job `130262562543`, exact `a451cebba8ec24e1beb9396ec23e38c9b9d2e6e1`, `P3.7C1 ... FULL GATE: PASS` (2026-11-11 02:11:17Z) and **`P3 O6 M1 END-TO-END RELEASE REHEARSAL PASS` (2026-11-11 02:17:32Z)**. Checked logs contain no `##[error]`, SCRIPT ERROR, or FATAL ERROR. Unmodified focused+full tests; no business defect found.
- **Exact-SHA scope:** latest PR HEAD at pre-acceptance recheck `cc9b03fba6f810203825f4fe724e5420297650ad` also includes **other chat's V63-only combat addition** `godot/src/simulation/combat/v63_spiritual_root_evaluator.gd` and V63 design/QA records **after** tested GP1 SHA. **Do not call current HEAD whole-game FULL PASS** from GP1 test logs. Non-combat GP1 scene and its test match the tested SHA; combat writer must QA any new V63 code separately. No merge or branch creation.
- **Open external gates:** Windows 10 owner E: workstation launcher/real 1280×720 mouse (historical Intel OpenGL `ig11icd64.dll` crash) and Android real landscape touchscreen/FPS/RAM, Save/Load **PENDING USER**. GP2 tri-facility sourcing/economy is the next separate packet; GP3+ and R5 release are not implied by GP0/GP1 technical acceptance.

## 14. GP2 — tri-facility real source, paid labor, ETA, Warehouse pilot (2026-11-11)

**Authorization:** PR #72 only; stagewise real Mine–Forest–Field→Warehouse; noncombat. No r3+, fabricated sources, SaveService/shared state, V63 combat/skill/VFX/monster, branch or merge. One writer on p3_2 scene.

### 14.1 Source register (actual authored routes, not a promise of 30-realm content)

| Producer | Real registered output | Gate | True production/paid contract |
| --- | --- | --- | --- |
| Mỏ | `thanh_thiet`, `ore_r01_c2` | Lv1 | BuildingSystem selection, actual worker, timer/carry, Warehouse deposit; baseline ×2 for common ore; preserved r1 ID is source-backed in SX07B test |
| Mỏ | `huyen_thiet`, `ore_r02_c2` | Lv10 | Level-gated selection; existing jobs preserve chosen material; test-only level elevation is NOT evidence of player-paid Lv10 |
| Linh Lâm | `linh_moc`, `forest_r01_wood2` | Lv1 | Real forestry worker and timed/carry deposit; baseline ×2 on common wood; preserved ID provenance verified in SX07B |
| Linh Lâm | `forest_r02_wood`, `forest_r02_wood2` | Lv10 | Level-gated selection; no new source grant and no arbitrary NPC trade |
| Linh Điền | `linh_coc` | Lv1 | Actual paid 3 Linh Thạch, base 5 units / 10 sim ticks, harvested only after scheduler settlement |
| Linh Điền | `thanh_linh_thao` | Lv1 | Actual paid 4 Linh Thạch, base 3 units / 12 sim ticks |
| Linh Điền | `tu_van_thao` | Lv10 | Paid 14 Linh Thạch, base 3 units / 24 sim ticks; access requires Lv10 milestone |

**Opt-in is not default:** `BuildingSystem.SX_V55_BULK_PLANS` defines additional source-backed plans Thanh Thiết 10,000/60, Linh Mộc 8,000/60, Linh Cốc 2,500/60, Thanh Linh Thảo 2,000/90, Tử Vân Thảo 1,000/180. `sx_v55_bulk_enabled` requires existing active Economy-A and an explicit saved policy. Do NOT report these as default NewGame yield, or scale the preserved r1/r2 variant IDs. Paid input/benefit/consumer values must be checked in the same Save/policy, not lifted from a spreadsheet.

**Transaction:** player UI → WorkforceSystem canonical assignment/active worker → paid planting or job/wage claim → existing BuildingSystem plot/timer/carry snapshot (`resource_id`, `routine_yield`, `start/finish_tick`) → scheduler settlement → `_deposit_resource` calls exactly one `WarehouseSystem.add` before increasing building counters → Save/Reload preserves receipts. Available quantity excludes reserves and locks; expected growing yield is **not** spendable stock. Some legacy carry and authored upgrade tests use direct backend/QA fixtures, not physical player interaction.

### 14.2 GP2-A RED→FIX→GREEN: real Linh Cốc map cue

- RED: [`558532b1`](https://github.com/vuanhtuan161094-byte/TongMonBaDao/commit/558532b1f263388ddb4b7dd9d387b422a629b04f) introduces a test after actual UI crop selection, paying and planting real `linh_coc`; [O4 #42946360123](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946360123) FAILS the new, valid assertion with log `GP2 live map Field ETA mislabeled real crop Linh Cốc; detail=Linh thảo ×5 · còn 10 phút mô phỏng`. Godot parse already PASS. The underlying Warehouse was not alleged to lose stock.
- FIX: [`a1f686a`](https://github.com/vuanhtuan161094-byte/TongMonBaDao/commit/a1f686a0400b969e2318095bdc1cb648e4785e1c) changes only read-only `_map_worksite_snapshot` title to `spirit_crop_registry.display_name(nearest.crop_id)`. No crop/quantity/ETA/worker/cost/SaveService/combat changes; no test relaxation.
- GREEN: [O4 #42946569446](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569446) **WHOLE SUCCESS 13/13** exact `a1f686a`, original O4 real plot/payment/harvest/cold Save + second paid Field + P3.7A2 + P3.6A. New assertion also guards that growing yield is not counted as `received` before Warehouse settlement.
- [O3 Mine #42946569235](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569235) **WHOLE SUCCESS 12/12** and [O7 Forest #42946569448](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569448) **WHOLE SUCCESS 12/12**, both exact `a1f686a`.

### 14.3 Remaining GP2 gates

- **GP2-B:** full O9 real simultaneous Mine+Forest+Field→canonical Warehouse→Forge/Alchemy, actual resource reserve/ETA and cold Save; verify original SX07B preserved producer job/source QA and no fictitious r3+ cash. Do not call O9 PASS until whole job concludes.
- **GP2-C:** Economy-A/W2, real upgrade cost/time, stock reserve and field policy; if `sx_v55_bulk` mode changes consumption, test paid new orders and Save separately rather than automatically enabling it. No fake recipe/r3 sources.
- **GP2-D:** official Godot 4.7.2 focused+cumulative on exact source SHA, log job conclusions, preserve older Save; physical Windows 1280×720 and Android are PENDING USER. Scope exclude combat and release.

### 14.4 GP2-A/B focused integrated conclusions (2026-11-11)

- **Independent P3.7 backend full gate now PASS:** [#42946569566](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569566) **WHOLE SUCCESS 9/9** on exact `a1f686a0400b969e2318095bdc1cb648e4785e1c`, logs P3.7A1, A2R, B1 and `P3.7C1 FOUNDATION + DAN TIEN FULL GATE: PASS` at 02:46:18Z. Additional O6 [#42946569166](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569166), O8 [#42946569339](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569339), O1 [#42946569459](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569459), O2 [#42946569506](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569506), P3.6A [#42946569196](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569196) also WHOLE SUCCESS (GP2 exact SHA); Economy-A/GP02 and SX-V55 cumulative remain separate jobs with their own conclusions.


- **Exact code SHA** [`a1f686a0400b969e2318095bdc1cb648e4785e1c`](https://github.com/vuanhtuan161094-byte/TongMonBaDao/commit/a1f686a0400b969e2318095bdc1cb648e4785e1c); touched only read-only map cue crop identity after red O4. Test SHA `558532b1f263388ddb4b7dd9d387b422a629b04f` is included in tested code SHA.
- **O3 Mine** [#42946569235](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569235) **WHOLE SUCCESS 12/12**, log `P3 O3 REAL MINE LOOP TEST PASS` and P3.6A PASS.
- **O4 Field** [#42946569446](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569446) **WHOLE SUCCESS 13/13**, log `P3 O4 REAL SPIRIT FIELD LOOP TEST PASS` and P3.6A PASS; live Linh Cốc crop/ETA label corrected; paid crop/real harvest/cold Save unchanged.
- **O7 Forest** [#42946569448](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569448) **WHOLE SUCCESS 12/12**, O7+O3+P3.6A PASS.
- **O5 produce/spend** [#42946569525](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569525) **WHOLE SUCCESS 12/12**, `P3 O5 REAL PRODUCE-SPEND LOOP TEST PASS` and P3.6A PASS.
- **O9 Mine+Forest+Field → Warehouse → consumers / Cold Save** [#42946569128](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569128) **WHOLE SUCCESS 23/23**, logs `SX07B PRESERVED SOURCE JOB/SAVE 117 checks, 0 failures`, `SX07 SOURCE CONTRACT 409 checks; failures=0`, `V57 WORKSITE INDEX 480 + REASSIGN + MULTI-SITE + SAVE/LOAD PASS`, `V57 PAID PRODUCERS + BODY MARKET + COLD RELOAD PASS`, `P3 O9 M2 MULTI-PRODUCER REHEARSAL PASS`, O8/O7/P3.6A PASS. All tests official Godot 4.7.2 at exact GP2 source SHA.
- **Boundary:** these focused/full O9 workflows establish GP2-A/B for registered source routes and actual paid/settled loops, not every 30-realm crop/material or fresh-game activation of SX-V55 bulk. Economy-A #42946569463, GP02B1 #42946569513, GP02C1 #42946569277, SX V55 #42946569358 and P3.7 Backend #42946569566 are still **IN_PROGRESS** at this log snapshot. GP2 cumulative closure OPEN; inspect final run+steps before claiming CUMULATIVE_PASS. Windows/Android physical PENDING USER.

### 14.5 GP2-C funding / no-softlock HOLD (not a production blocker for focused GP2-A/B)

- Reconciled source: `docs/qa/SX_V55_R12_CASH_MATERIAL_BALANCE_20261110.md` cites existing V5.5D design LT2 r1=1,000 valid work-minute, W2 floor r1=2,000/job; r2 LT2=2,000, W2 floor=4,000. W2 is only a TOPUP shortfall from real funded Sect balance, NOT extra money minted per full 60/90/180 minute job. T2 site rates are internal r1/r2 pilot and do not make tax configurable in the player release.
- The workbook scenario assumes ~240,000 LT/day seed expenditure under a different grow cadence/source denomination; actual current `SpiritCropRegistry` charges 3/4/14 LT per planted plot and a scenario with 6 grain + 4 herb plots costs 34 LT, **not an equivalent schedule**. Cannot fix by inventing seed costs or multiplying them arbitrarily.
- Source-backed first Hall+Field+Mine+Forest upgrade wave in that report is 649,000 LT +42,000 ore +46,000 wood **in an internal r1/r2 piloted denomination**, versus 500 LT opening save. The zero-tax/no-NPC case can softlock before paid planting/upgrades; one-day source-backed optimistic model is not 30 days gameplay. **Therefore leave LT2/W2/T2 activation HOLD and player default unchanged** until executed economy stress resolves income, starter buffer, ongoing wages, recipe inputs, and a guaranteed legal way to recover without phantom NPC sales.
- GP2-A/B focused/canonical producer/warehouse QA PASS independently from this economic balancing HOLD. On player-exposed Economy-A, optional `SXV55_EnableBulk` control exists in Main Hall but `sx_v55_enable_bulk` only enables plans for new batches; by itself does NOT activate LT2 money. Do not claim pilot incomes from bulk opt-in.
- GP2-C next executable test should cover same-Save state (fresh 500 LT, manual ON/OFF production, 0% T2 where legal, no NPC buyer, 1/7/30 days, 6/30 workers, wage arrears, seed purchases, Forge+Alchemy, second upgrade) and flag loss of any genuinely reachable capital path; no artificial Stone top-up except separately labeled QA fixture, no r3+ sources.

### 14.6 GP2-C real-source SX-V55 full test — technical PASS / finance HOLD

- **GP2 GP02B1 full PASS:** [#42946569513](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569513) official Godot 4.7.2 **WHOLE SUCCESS 24/24** on exact code SHA `a1f686a0400b969e2318095bdc1cb648e4785e1c`, job `130280697913`: One Active Job guard, O9 and `P3.7C1 FOUNDATION + DAN TIEN FULL GATE: PASS` (2026-11-11 02:52:22Z). [Economy-A #42946569463](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569463) remains IN_PROGRESS at P3.7 cumulative in the latest checked snapshot. Full GP2 source technical closure must not count Economy-A until the job concludes; financial LT2/W2/T2 activation stays HOLD independently of tests.


- [SX-V55 ECO #42946569358](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569358) official Godot 4.7.2 **WHOLE SUCCESS 20/20** exact `a1f686a0400b969e2318095bdc1cb648e4785e1c`, job `130280697186`. Markers `SX-V55 BULK 5 REAL SOURCES -> WAREHOUSE -> ALCHEMY -> TUVI CONSUMER; LEGACY FREEZE & COLD SAVE: PASS`, `SX V55 LIVE CLOCK OFFLINE 60/90/180, FROZEN BULK PLOT, COLD SAVE/RELOAD AND REPLAY: PASS`, `SX-V55 R1 1D/7D/30D ACTUAL-SOURCE CONSERVATION: PASS`, and `P3.7C1 FOUNDATION + DAN TIEN FULL GATE: PASS` (2026-11-11T02:49:16Z). No fictitious source / Save edits; r3+ public hold.
- From source-backed stress test logs, **not actual 30-day player run**:

| Scenario | Real ore produced | NPC Stone sale ceiling | Fundable Sect treasury upper | Unfunded W2 r1 topup gap |
| --- | ---: | ---: | ---: | ---: |
| Day 1 | 120,000 | 160 | 558 | 67,874 |
| Day 7 | 840,000 | 1,120 | 906 | 475,118 |
| Day 30 | 3,600,000 | 4,800 | 2,240 | 2,036,220 |

- Additional cost trace: Day1 `wages_pilot=68`, `field_seed_cost=34`, grain remainder 14,999, herb remainder 0, only HXD potential 2 and TQD potential 1; Day30 `wages_pilot=2040`, `field_seed_cost=1020`, herb remainder 0. Store these as bounded scenario observations; they **do not** activate LT2 gross, 30-realm money or seed prices in normal play.
- **Gate decision:** GP2 registered source/timer/warehouse technical integration PASS, but financial no-softlock contract **HOLD**. Reconcile starter 500 LT, 0%-tax/no-NPC and legit market receipts versus W2, repeated building upgrade, ongoing Field seeds and alchemy inputs. Until a legal source-balanced recovery path exists, do not enable LT2/W2/T2 pilot for user saves or inject starter cash. Producer-only opt-in is not an LT2 faucet.

## 15. GP2-A/B TECHNICAL CLOSED / GP2-C ZERO-TAX NO-NPC PILOT — 2026-11-11

- **GP2-A/B TECHNICAL CLOSED for source→Warehouse→consumer→Save on exact code SHA `a1f686a0400b969e2318095bdc1cb648e4785e1c`.** Official Godot 4.7.2 [Economy-A #42946569463](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569463), job `130280696707`, **WHOLE SUCCESS 34/34**, full P3.7C1 at 02:53:39 UTC, unmodified O6 `P3 O6 M1 END-TO-END RELEASE REHEARSAL PASS` at 02:58:30 UTC; no SCRIPT/FATAL/job errors. O3 [#42946569235](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569235), O4 [#42946569446](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569446), O5 [#42946569525](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569525), O7 [#42946569448](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569448), O9 [#42946569128](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569128), P3.7 [#42946569566](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569566), GP02B1 [#42946569513](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569513), GP02C1 [#42946569277](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569277), SX-V55 [#42946569358](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569358) all **WHOLE SUCCESS** at exact GP2 code SHA. Previous Economy-A in-progress status in older checkpoint lines is *historical, superseded here*.
- **GP2 code fix**: only read-only Field map Linh Cốc/Thanh Linh Thảo identity from committed `crop_id` in `p3_2_landscape_sect.gd`, SHA `a1f686a`; test previously RED on real crop. No amount/ETA/worker/job/save mutation.
- **GP2-C economic authority:** `EconomySystem.configure_v1` denies player activation of `SX_V55_R12_POLICY`; real stage r1/r2 T2 70/30/40 (Mine/Forest/Field) and W2 *floor* only QA pilot. Manual `SXV55_EnableBulk` is a separate existing production-only opt-in and does not mint money. `SX_V55_R12_RATES` 1,000/2,000 LT per valid minute and W2 2,000/4,000 per job are DESIGN/QA-locked. 0%-tax/no NPC are **hypothetical stress inputs, NOT a current player-selectable tax policy**.
- **Conservation and no-softlock risk:** source-backed r1/r2 1/7/30 day simulation [#42946569358](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42946569358) shows upper treasury 558/906/2,240 LT versus W2 source-funding gap 67,874/475,118/2,036,220 LT (no actual 30d live play). Starter 500 LT and actual current Field seed costs 3/4/14 LT differ materially from V5.5-D workbook ~240k LT/day illustrative seed budget. No evidence authorizes a new money faucet, forced market sale, or tax policy opening. **Public LT2/W2/T2 HOLD to avoid economic softlock**.
- **GP2-C new executable guard**: test-only commit [`781a7f86a6d5cbec85cb4d38fde57a3586f44dcb`](https://github.com/vuanhtuan161094-byte/TongMonBaDao/commit/781a7f86a6d5cbec85cb4d38fde57a3586f44dcb) extends `sx_v55_r12_funding_pressure_30d_test.gd`: confirms pilot cannot be enabled by player, pins real baseline cash/crop/job wages, computes zero-T2/no-NPC day 1/7/30 financing gaps as read-only **adverse scenario** without minting money, and preserves only internal QA override for existing test. [SX-V55 focused+cumulative #42950673275](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42950673275) is **IN_PROGRESS** when recorded; do not claim GP2-C test PASS until actual step/log/exit. No source or SaveService change.
- **Hardware/release:** real Windows 1280×720 owner launcher/mouse/Save and Android landscape touch/FPS/RAM are **PENDING USER**. PR #72 remains Draft/open, one branch, no merge. Full current HEAD is not retrospectively covered by older exact-SHA tests if other chat commits new V63 source.

### 15.1 Real faucet/sink authority and no-softlock decision (QA-LOCKED)

| Money flow | True authority and legal source | Can fund Sect with no NPC and 0% tax? | State |
| --- | --- | --- | --- |
| Sale of actual produced stock to NPC | `EconomySystem.sell_to_npc_v1`: Warehouse debit, nonreplay receipt, daily sell quantity cap; `market_sell_price` reads **sellable allowlist**, e.g. Thanh Thiết=8 LT/ore, Linh Mộc=2 LT/wood | **NO** if the scenario excludes the NPC buyer; cannot assume sales | Live Economy-A, real source/receipt |
| SX07B preserved r1/r2 variant price labels | `ResourceRegistry` has reference `market_value` but `V2_MARKET_SELLABLE` does not include `ore_r01_c2`, `forest_r01_wood2`, `ore_r02_c2`, `forest_r02_wood`, `forest_r02_wood2` | **NO**; cannot convert reference prices to actual market proceeds | Registered real source, not approved NPC sale |
| LT2 gross from valid completed Mine/Forest/Field job | `sx_v55_r12_settle` verifies frozen plan/site/duration and Warehouse settlement, issues income only once | It would be a source **for the worker**, not Sect at tax=0 | r1/r2 **QA-only**, player `configure_v1` rejects |
| T2 allocation from LT2 | T2 = 70% Mỏ, 30% Linh Lâm, 40% Linh Điền, audited in r1/r2 pilot; not a second gross source | **NO** if explicitly 0%; no 0% player policy exists | Fixed QA, player control HOLD |
| W2 paid shortfall | `max(0, W2_floor - earned LT2 gross)` from real **Sect cash**, later taxable only if paid | **NO**; internal transfer, not a faucet | Real receipt / replay guard; new r1/r2 pilot HOLD |
| Existing Economy-A wages | 2 LT/job default when treasury can pay, otherwise unpaid receipt; transfer Sect→worker | **NO**; transfers out of Sect, wages do not mint money | Existing Economy-A |
| Field seed purchase | SpiritCropRegistry cost: Linh Cốc 3, Thanh Linh Thảo 4, Tử Vân Thảo 14 LT/plot; real planting debit | Cost grows while no inflow | Real, older in-flight crop cost frozen |
| New pilot upgrade wave | Four source-authored r1/r2 quoted costs 649,000 LT +42,000 ore +46,000 wood (internal denomination ×1000); **NOT** normal Economy-A quote | Cannot cover from starting 500 without genuine income | Pilot HOLD, no simulated money grant |

**Market cap:** with a 6-person roster and base 20 units/day, selling 20 real Thanh Thiết could yield at most 160 LT/day if NPC accepts and all stock is available. With 30 persons, `effective_market_daily_units` may raise sale throughput to 240/day (illustrative 1,920 LT/day at 8/unit), still constrained by authentic earned stock, reserves, daily limits and actual user sale. **Zero NPC means zero of both amounts**; no pre-credit on a hypothetical buyer.

**Exact GP2-C zero-tax/no-NPC stress under 34 jobs/day model:** 6 people working 2+2+2 at source schedule 12 Mine +12 Forest +6 Linh Cốc +4 Thanh Linh Thảo jobs/day; 34 LT/day in genuine Field seed costs; existing Economy-A default wage 2 LT/job → 68 LT/day internal payout request, total 102 LT/day Sect liquidity demand. From a 500 LT starter treasury, the day-5 request becomes unfunded. If r1/r2 QA pilot were configured with **hypothetical T2=0** and long-job W2 topup=0, seed alone would exceed the original 500 LT on day 15. Day 7 funding request gaps: 214 LT Economy-A vs 0 LT hypothetical pilot; day 30: 2,560 vs 520 LT. These are fixed-schedule **unfunded cash-demand calculations**, not executed negative balances or 30-day gameplay. r1 and r2 LT2 earned to personal accounts cannot be used as Sect liquidity at a hypothetical zero tax without an authorized transfer.

**Safe technical decision:** Keep `SX_V55_R12_POLICY` locked for player, retain already-live legitimate producer/warehouse/market prices and original planting safeguards; do not force a sale, add a generic free coin, change W2 to a bonus, or make r3+ catalogue tradeable. In the extreme joint assumptions *zero tax + no NPC + no other external funding*, a permanent positive-cost Sect economy is mathematically unsustainable. Therefore a full sustainable `NO_SOFTLOCK` claim is **HOLD**, not a bug to mask with fake stock. Before opening T2 tax 0–100%, require an owner-approved legitimate contingency revenue path, cost/reserve policy, and proof through repeated paid jobs, stock reservation, 0%-tax, no-NPC, 6/30 workers, 1/7/30-day actual Save/Reload; test-only scenario guard is not economic activation.

**New regression** is commit [`781a7f86a`](https://github.com/vuanhtuan161094-byte/TongMonBaDao/commit/781a7f86a6d5cbec85cb4d38fde57a3586f44dcb) in the existing SX-V55 funding-pressure simulation test. It tests denied player activation, pinned actual 500 LT/seed/wages/QA tax defaults, 0%-tax/no-NPC 1/7/30 day funding deficits and nonmutation of wallet/receipts. [Official SX-V55 #42950673275](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42950673275) has focused step **SUCCESS** on this exact SHA; cumulative full P3.7 remained IN_PROGRESS at source review. Original O6 etc covered by GP2-A/B exact SHA `a1f686a` before test-only change.

### 15.2 GP2-C 6-versus-30 roster cash pressure and source-backed options — 2026-11-11

**Historical exact test validation:** [SX-V55 #42950673275](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42950673275) official Godot 4.7.2 WHOLE SUCCESS **20/20** at test SHA `781a7f86a6d5cbec85cb4d38fde57a3586f44dcb`, job `130293950174`; log shows `GP2C_ZERO_TAX_NO_NPC_HOLD` 1/7/30 with 500 LT and `P3.7C1 FOUNDATION + DAN TIEN FULL GATE: PASS` at 03:20:06 UTC. This is the cumulative acceptance for the **6-active-worker base scenario**, not the newly extended 30-roster test.

**6/30 expanded test:** [`69b6de26`](https://github.com/vuanhtuan161094-byte/TongMonBaDao/commit/69b6de26f8ce41b35fedcfa036e91e73aa4f3d8f) added read-only sensitivity to existing `sx_v55_r12_funding_pressure_30d_test.gd`. [Run #42952556014](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42952556014) legitimately FAILED a Godot parse check at `no_sale_treasury_delta` (cannot infer type), **not a runtime economy FAIL**; retain this failure evidence. Corrected solely test variable annotation in [`efea6ba0`](https://github.com/vuanhtuan161094-byte/TongMonBaDao/commit/efea6ba0c6fb2a6b854abaa3ae597023ddbc0c25); [rerun #42952728803](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42952728803) was IN_PROGRESS at documentation time; no green claim until exact log/whole conclusion.

**Scenario semantics:** 360 effective work minutes/worker/day, 6 active workers = 2 Mine +2 Forest +1 Grain +1 Herb; theoretical 30 *active* workers = 10+10+5+5 with proportional source-authored jobs. The **30-person test roster** uses `RecruitmentSystem.generate_candidate` and `accept_candidate` for actual candidate mechanics, but a **QA-only capacity override** bypasses the paid Residence/Hall cap solely to inspect `EconomySystem.effective_market_daily_units`. This does *not* show players can afford or operate 30 paid-worksite slots. A 30-person owned roster with only six active producers retains the 6-active cost path. A no-NPC stress excludes actual sales even when max market capacity is nonzero.

| Conditional active producers (not paid-worksite proof) | 6 | 30 |
| --- | ---: | ---: |
| Mine+Forest+Grain+Herb jobs/day | 34 | 170 |
| Actual-source Field seed LT/day | 34 | 170 |
| Existing Economy-A requested 2 LT/job/day | 68 | 340 |
| Requested total daily Sect cash demand if no NPC | 102 | 510 |
| 0%-tax / no-NPC Economy-A funding gap day 1, 7, 30 from initial 500 LT | 0 / 214 / 2,560 | 10 / 3,070 / 14,800 |
| 0%-tax / no-NPC QA pilot r1–r2 W2 long-job topup=0, seed-only shortfall day 1, 7, 30 | 0 / 0 / 520 | 0 / 690 / 4,600 |
| Real source market max *if NPC exists and paid stock is available* (6 vs QA roster 30) | 20 ore/day ×8 =160 LT/day | 240 ore/day ×8 =1,920 LT/day |

**Feasible real-source capital strategy, without invented credit:** Preserve free-to-start Mine/Linh Lâm labor and existing canonical Warehouse materials; sell only *earned, spendable* `thanh_thiet`, `linh_moc`, `linh_coc` or `thanh_linh_thao` through **existing** NPC with real daily limit/receipt when a buyer is available, allocate sale proceeds first to seed/W2 reserve, delay optional high-cost upgrades and display affordability. In a strict scenario banning NPC and assuming 0% T2, no new external Sect income is guaranteed; the initial 500 LT plus positive recurring Field costs cannot fund indefinite operations. Prevent **invalid money/negative balance/duplicate payments** by fail-closed cost checks and unpaid wage receipts already implemented, but cannot honestly guarantee **continued paid Field operations**. Do not auto-grant Stone, treat preserved SX07B values as trade prices, or claim PvE personal rewards fund Sect: PVE-BAL01 money pilot is OFF and owned by the combat chat.

**Owner decision required before player activation:** Either preserve NPC trading as an explicitly real optional source and stress-test 6/30 player-affordable worksite deployment, or authorize a **new genuine independently evidenced Sect revenue channel** and its real sink/source accounting for 0%-tax/no-NPC (for example externally earned PvE objectives paid to Sect, once combat writer verifies runtime receipt and owner approves). Unfunded infinite income is not an acceptable no-softlock fix. r1/r2 LT2/W2/T2 and 0–100% T2 control remain HOLD, as do r3+ nonproven producers. Windows/Android physical PENDING USER.

### 15.3 Source-authorized r1/r2 capital contingency (design decision, not code release)

**Normal mode with authorized real NPC Market active:** Existing `EconomySystem.sell_to_npc_v1` pays 8 LT per *actually available* `thanh_thiet`, debits canonical Warehouse and records an idempotent `market:` receipt. There is no daily guaranteed sale: request limits 5 units/order and each market day has a capped total. The 6-person roster has 20 unit/day limit; an actual 30-person roster has up to 240 unit/day, NOT 30 free jobs.

- For the **6-active 34-batch/day conditional scheduler**, current Economy-A requires 34 LT Field seed plus requested 68 LT salaries =102 LT/day, before Forge/Alchemy/upgrades. With *real NPC present* and at least 13 unreserved Thanh Thiết to sell each day, 13×8=104 LT/day could cover those base operations (at least 3 sale commands due to max 5 per order). This does NOT prove that the game auto-sells, that workers hit 360 effective minutes, or that player has no other costs. For a 30-owned roster still running only six funded producer slots, the same conditional 13 ore/day break-even applies, while the larger market ceiling requires legitimately earned 30 roster.
- For a **30-active 170-batch/day conditional scheduler** (10 miners+10 foresters+5 grain+5 herb planters, contingent on PAID worksite capacity), costs are 170 LT seeds +340 LT wages =510 LT/day. At 8 LT per ore, at least 64 available ore/day (512 LT/day, at least 13 sale commands) is required; the 240 units/day roster market ceiling would allow it only when NPC and source-backed stock exist. The cost of building enough 30-worker sites remains outside this operating break-even and must be funded separately. With a 6-person market quota (20 ore/day), 64 ore/day sales are impossible.
- If **NPC absent and T2 truly 0%**, neither of the above sales exists. LT2 gross from pilot work is paid to *personal* Disciple wallets; `PveR12BalanceV1` possible kill money is also QA-locked and **personal**, not Sect income. `EconomySystem.buy_personal_hp_service` **rejects actual V2 disciples**, so no reliable personal-wallet→Sect transfer can be counted either. Tax=0 cannot magically finance positive fixed seed costs. Therefore an always-playable paid Field under zero NPC/no other external source is **mathematically impossible** with finite 500 LT starter; mark real `NO_SOFTLOCK` contract HOLD.

**Implementation order proposed, NOT authorized to release:** (1) preserve fail-closed negative balance / Warehouse reserve and arrears receipts; (2) show an accurate projected cost/available cash and a 1/7/30 day warning before optional seed and upgrades; (3) keep free Mine/Forest material collection and suspend unaffordable paid Field when conditions are adverse rather than invent an income; (4) before permitting public T2=0 or LT2 activation, owner must explicitly approve a sourced independent revenue path for strict no-NPC cases, or accept limited paid operations and communicate the risk. No synthetic NPC purchases, no sale of source reference IDs, no forced tax override, no SaveService alteration.

## 16. GP-ECO-R12 staged economic closure plan (DESIGN)

Design follow-up to owner 2026-11-11 request: [GP_ECONOMY_R12_CLOSURE_PLAN_20261111.md](GP_ECONOMY_R12_CLOSURE_PLAN_20261111.md). Free-to-start source-backed starter `Linh Mạch Khởi Nguyên` (60 simulation ticks, 1,000 LT gross once per Sect/1440 ticks, normal existing job wage from earned proceeds) to remove a permanent 0-LT no-NPC/no-T2 dead-end, while keeping the need for real workers, source jobs, cash receipts and cold Save. Proposed ECO-00→ECO-07 gates separately validate survival faucet, honest market, paid production, W2/T2 cash conservation, 649,000-LT pilot capital progression, UI, exact SHA QA. **This is a plan only**, NOT a runtime feature or license to activate QA-only LT2/W2/T2 or r3+. [Official SX-V55 #42952728803](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/42952728803) WHOLE SUCCESS 20/20 on exact test SHA `efea6ba0c6fb2a6b854abaa3ae597023ddbc0c25`. Other-chat V63 changes after this SHA require their own QA. Windows/Android physical PENDING USER.

## 2026-12-18 — Owner A Game Design Red Team research annex
See [Golden Gameplay Sample R1–R3](../design/TMB_GAME_DESIGN_RED_TEAM_GOLDEN_GAMEPLAY_R1_R3.md) for cross-system source findings, external research and player-experience evaluation. This supplements existing GP-PLAY01/Q02–Q03; no new queue or design approval. Current D16/Combat RESET/Web-only/Save authority remains. Research completion is not gameplay closure; no actual earned or user playtest in this session.

## 2026-12-19 — Total gameplay progression audit (research only)
[Red Team §14](../design/TMB_GAME_DESIGN_RED_TEAM_GOLDEN_GAMEPLAY_R1_R3.md#14-total-gameplay-progression-audit--owner-a-19-dec-2026-ict) and [30-realm source matrix](../design/research/tmb_r1_r30_progression_audit.json), source pin 4548fc0e. R1 historical earned partial; R2–3 scoped components, earned OPEN; R4+ HOLD. 30 realms, two tracks, 32 region definitions, 25/29 R24 single normal ID; R30 anchor mismatch and R2 empty explicit material rows, not proven runtime failure. GPR-01–07=B recommended pending review only. EC-CON research closed, P1a locked/P1b HOLD, Q02 unchanged. No game/Save/LOCK or QA/CI change, no separate queue.

## 2026-12-19 — Owner progression design approval
[Approved GPR-01–07=B, §14.7](../design/TMB_GAME_DESIGN_RED_TEAM_GOLDEN_GAMEPLAY_R1_R3.md#147-owner-approval--progression-design-19-dec-2026-ict). GPR-01–07=B approved against 6a7a62b6; OWNER_APPROVED_DESIGN_ONLY / IMPLEMENTATION HOLD. Earlier proposal status superseded only. Existing LOCKs, Save v5, Q02 earned PARK, P1a FUNCTIONAL LOCK, P1b–P5 HOLD and R4+ HOLD unchanged. No gameplay, tuning, activation, new queue, QA/CI or runtime acceptance. EC-CON research remains closed. No separate Golden Gameplay Experience packet authorized by this approval.

## 2026-12-19 — Deep gameplay system audit
[Red Team §15](../design/TMB_GAME_DESIGN_RED_TEAM_GOLDEN_GAMEPLAY_R1_R3.md#15-deep-gameplay-systems-audit--19-dec-2026-ict), pin a996cec3. Eight occupations, PvE reward paths and conditional loot odds, Q1–4 deterministic craft and growth/collection, weapon fit seam, active Forge rare blueprint condition, V3 mentor/office and duplicate codex points open. LOOP-01..06 review labels only, no queue/implementation. LOCK/Save/Q02/P1a/P1b/R4+ unchanged; no new runtime or CI.
