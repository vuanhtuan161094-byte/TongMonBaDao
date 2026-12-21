# SWORD SPATIAL & COMBAT DESIGN CLOSURE — SDC01

**Owner scope:** TOTAL SPATIAL & COMBAT DESIGN CLOSURE, kế thừa 26ed3f86 và live PR72 HEAD `a4f196ca3c62da5ade18062a6bd68e40a2f859cc` tại thời điểm kiểm tra.

**Status:** 29/29 family được rà soát không gian, vai trò E/F/P, timing, AI fallback và tương tác. Đây là hợp đồng thiết kế/đề xuất, không phải phê duyệt hệ số, code gameplay, native hit-mask, balance, Save hay art P2–P6. Các quyền owner-selected cũ được giữ; trường mới được đánh dấu OPEN/PROPOSAL/HISTORICAL.

**OWNER OVERRIDE — 2026-12-21 ICT:** Legacy fixed six-build role taxonomy from 12/12 (including Hộ Kiếm and party-protection role ownership) is SUPERSEDED and must not be used as current design, loadout, UI label or AI role. The 19/12 SSC02 owner rejection of P18 allied protection is binding; SMD01/SDC01 provide the current 29-family creative/spatial review baseline, with each card's actual selected versus proposed rights distinguished. One unified Sword school; six autonomous disciples are test actors, not six classes or required team roles. Loadouts are temporary mechanism-based review fixtures, not a selected taxonomy or approved learning/slot rules. Keep valid self-protection, evade, counter and lethal reserve mechanics; do not infer a tank/ward/healer or delete approved individual cards. Preserve historical exact owner decisions that are not explicitly superseded; resolve conflicts from precise owner selections, not stale names or status labels. No new gameplay, coefficients, VFX, Save, economy, other school or main permission.

**Authority cleanup — 2026-12-21, TEC01 R2:** SMD01/SDC01 are the current 29-family creative/spatial review baseline, not automatic ratification of all proposals. Exact post-reset owner selections remain in force where not expressly replaced: E/F01/P02/F03/P04/F05/F06/F07/P07/F08/P09/F10; P12 has selected direction, not a final numerical card. The seven later **SSC07 selected concepts** supersede only conflicting earlier concept directions, preserve exact learned rights pending mapping, and are not to be demoted to historical suggestions: E §7 Phân Lưu first-contact split; P04 §10 finite 1/2/5 intents (not guaranteed); F07 §12 fire sweep from real main contact; P12 §15 single physical blade, T harmless recall, S retained endpoint and separately budgeted secondary contact; F01 §§18/20 paid scar union and Dẫn Kiếm/Hồi Thủy; P02 §23 bounded preexisting-mark links; F03 §31 Yến Hồi Tam Thức (one F CD, 1/2/3 finite paid phases, interleavable at free boundaries, offense-first/danger override and shared Hồi Thủy edge). See [SSC07](tss/creativity/SSC07.md). F03 Alpha V2 is a comparison, not a replacement for §31 or retained R9 learned forms. F08 exact R2 approved at 0fbd617b, P09 exact R4 at c0fef514, F10 exact R2 at 0c259f6a; OPEN applies to new SMD01/SDC01 deltas, not revocation of those whole exact cards. New numeric/learning/Save/production gates remain OPEN/HOLD. The 16 remaining families are candidates, not fully owner-approved cards. SDC01 names are review labels keyed by immutable family IDs; SMD01 F13 Thiên Cương Song Luân/F20 Giao Thiên Trảm/P24 Kiếm Linh Pháp Tướng are alternate names, not extra IDs or separate approved renames. Retired six-build taxonomy, allied ward P18/F13, P30 execute, pre-reset branches/cap3 and unselected alternatives must not be retrieved as active authority. Historical provenance remains via Git.

## 1. Kết luận thiết kế quan trọng

1. **E/F/P là ba loại quyền khác nhau.** E là cadence đánh thường; F là hành động AI chủ động, commit/chiếm lượt/CD riêng; P chỉ phát sinh từ sự kiện thực hoặc biến đổi E, không tự tạo một lượt F. P12 là P biến đổi profile E, không phải active thứ hai.
2. **Năm đại lượng không được gộp:** (a) tầm primary E; (b) tầm thi triển/chọn aim/đặt tâm; (c) hit mask thực gồm radius/full width/half width/angle và anchor; (d) đường projectile/quãng đường di chuyển/điểm kết thúc/đường hồi; (e) khoảng cách đứng của AI và fallback khi action CD.
3. **Một ô là design cell**, cùng tỷ lệ cho mọi skill trong mô phỏng. 36 px chỉ là kích thước vẽ canvas, không phải tile/pixel/world unit Godot. Không làm tròn các giá trị continuous đã được chọn. Collider thân mục tiêu và map-to-world conversion vẫn cần hiệu chuẩn native riêng.
4. Hit mask cơ chế khác VFX. Projectile phải kiểm tra đường đi, LOS, vật cản, endpoint, target generation và ngân sách mỗi paid phase. VFX ngoài hit mask không gây damage.
5. Boss đứng yên là ca bắt buộc, không được dựa vào né/chạy/niệm phép/boundary crossing mới tạo payoff. Pack và sáu đệ tử kiểm tra khả năng phân bố, ownership, dedup và cadence; không ép micro.

## 2. F08 và P12 — tách luật chơi

| Thuộc tính | F08 — Thiên Hà Hồi Kiếm | P12 — Ngự Kiếm Thiên Quan |
|---|---|---|
| Loại | F chủ động | P bị động biến đổi E |
| Kích hoạt | AI commit một lần thi triển F | Mỗi E root hợp lệ theo cadence E |
| Số kiếm | Một phi kiếm thật; kiếm lưu là dấu/đuôi có ngân sách, không nhân bản thân kiếm | Một phi kiếm vật lý duy nhất |
| Contact | Hai paid passes: outbound .6D và return .4D | Một primary contact cho mỗi E; hồi hình ảnh không gây hit lần hai |
| Range | Aim/outbound 5/7/8 ô N/T/S là baseline R2, số cuối OPEN | E profile 4/6 ô T/S là proposal trong hướng đã chọn; E Chính vẫn 2/2/3 |
| Timing | Prep .15s, recovery .35s, occupancy .5s, CD14/13/12s là comparator R2, chưa khóa; projectile tiếp tục sau hồi thân | Không F cast, không F CD, không chiếm lượt riêng; E interval hiện hành |
| Quỹ đạo | Outbound + adaptive return; S50 một waypoint; Tam Hồi là quyền pha thứ ba riêng | T đi qua primary rồi hồi vô hại; S giữ endpoint, E sau là một reverse paid pass; một hit/E |
| AI | Chọn line/target lúc F sẵn sàng; sau .5s E/F khác hoạt động; CD thì dùng E hoặc tiến về E range | AI dùng tầm E profile đã chọn; không tìm cách cast P12 |
| Không được làm | Không biến thành 1/3/5 kiếm tự do; không cap3 mục tiêu theo kernel test; không tạo free fourth pass | Không thêm F cast, CD, extra E, return hit, clone kiếm hoặc range stacking |

Exact F08 R2 owner-selected at 0fbd617b; the SMD01/SDC01 new fields remain comparator/OPEN, not an automatic revocation of selected R2 values. Native V4 kernel hiện là adapter arena-only, không phải R2: `RANGE=5`, `SPEED=8`, `WINDUP=.75`, `HOVER=1`, `RECOVERY=.75`, `HALF_WIDTH=.65`, `MAX_DISTINCT_TARGETS=3`; baseline R2 dùng speed12, prep/recovery .15/.35, occupancy.5, N/T/S aim5/7/8 và không có quyền cap3 như kernel. Không sửa code trong task này.

P12 SSC07 §15 selected direction is one actual blade, T harmless recall, S retained endpoint with separately budgeted real secondary contacts. New reverse-pass/leash numbers and detailed side budget remain OPEN; do not revoke selected direction. Chi tiết endpoint/cadence/side-contact/leash vẫn OPEN. Đề xuất rõ luật S: một kiếm duy nhất luân phiên hai hướng trên hành lang owner↔endpoint, mỗi E là một paid pass mới, một primary hit; không cộng tầm quá leash6 tính từ chủ, không bắn xuyên vật cản, không tạo hit từ đường hồi trang trí.

## 3. AI khoảng cách và fallback chuẩn

1. Ở mỗi action boundary, xác định E profile hiện hành (E Chính hoặc P12 Ngự Kiếm đã học/chọn), target thật, LOS/path, F sẵn sàng và utility.
2. Nếu F sẵn sàng và target nằm trong aim + LOS + điều kiện, AI có thể commit F. Nếu F đang CD/occupied, E vẫn được đánh khi target nằm trong tầm E profile.
3. Nếu F CD và target ngoài tầm E, AI tiếp cận an toàn đến tầm E theo navigation/LOS; không giữ khoảng cách bằng max range của F đã trang bị. Giữ vị trí chỉ khi người chơi/encounter thực sự ra lệnh hold, bị root/stun, đường bị chặn hoặc có hành động tầm xa khác đang thực sự sẵn sàng và có utility.
4. F tự thân/orbit không có aim target range. F đặt tâm cần aim/placement riêng. P conditional không khiến AI tự di chuyển để kích hoạt. P12 chỉ đổi E range khi profile hợp lệ đã chọn.
5. Không dùng một `preferred_offensive_range = max(all equipped F ranges)` làm khoảng cách đứng mặc định trong lúc CD. Tầm thi triển và tầm đánh thường là hai quyết định riêng.

### Native source inspection — risk, not gameplay change

- `godot/src/simulation/combat/v63_sword_skill_combat_system.gd:200–212`: nhánh `ngu_kiem` lấy max range từ các active/ultimate đã trang bị.
- `godot/src/simulation/combat/v63_human_skill_combat_system.gd:706–718`: hợp nhất range các school vào preferred range.
- `godot/src/simulation/combat/map_battle_v2.gd:895–910`: có nhánh giữ vị trí khi target nằm trong preferred range nhưng ngoài basic range; trong world mode cũng có kiểm tra tương tự sau route-distance. Comment nêu chủ ý tránh ranged actor tiến vào basic range kể cả khi spell CD. Với Sword E/P12 cần quy tắc profile/fallback tách riêng, nếu không có thể idle ở giữa tầm E và F.
- `godot/src/simulation/combat/sword_v4_f08_flight.gd` và `sword_v4_f08_contact_kernel.gd`: chỉ adapter/kernel candidate arena-only; không phải production admission, không phải quyền R2.
- `combat_contact_geometry_v1.gd`: swept segment kiểm tra khoảng cách tới tâm body; chưa đủ bằng chứng để tuyên bố full terrain/LOS/collider parity cho mọi skill.

## 4. Ma trận không gian 29 skill

Quy ước: N/T/S = Nhân/Tiên/Thần. `—`/N/A nghĩa là không có tầm riêng; không được tự bịa range. Aim và effect là hai cột độc lập. Candidate không thay thế số owner-selected.

### 01. E — Thủy Kiếm Thiên Lưu
- **Phân loại / cảnh giới:** E — đánh thường; mở từ Nhân.
- **Tầm / nguồn:** N/T/S 2 / 2 / 3 ô. **Hit mask/effect:** N/T/S — / 1 / 1.5 ô (loại geometry theo thẻ).
- **Neo:** Neo tại tâm va chạm của mục tiêu chính; dòng Thủy là pha con thuộc cùng lượt E.
- **Hình học thực:** Primary giữ tầm E 2/2/3. Dòng chiếu Tiên 3 ô, Thần 5 ô là quãng đường pha phụ sau contact, không kéo dài tầm chọn mục tiêu.
- **Quỹ đạo / timing:** Một E root: đánh chính trước; Tiên/Thần mới có dòng Thủy. Hướng tụ/tản Thần là lựa chọn hình thái còn mở. Nhịp gốc 1,8 / 1,6667 / 1,5517 giây. I=max(0,25,T0/(1+AS)); primary tại .4I, projection .64I, hồi thân hết I.
- **AI / fallback:** Trong tầm E thì đánh thường nếu không có F sẵn sàng có giá trị hơn. Ngoài tầm thì tiếp cận an toàn. Không lấy quãng đường projection làm tầm E.
- **Tương tác:** P02/P04 chỉ nhận quyền từ primary hợp lệ; pha con không sinh root mới. F07/P07/F01 giữ điều kiện riêng.
- **Boss / pack:** Boss — Boss đứng yên: primary luôn có giá trị; projection chỉ trúng nếu đường thực giao Boss. Pack — Dòng phân lưu chỉ chạm mục tiêu thật nằm trên các đường được trả phí.
- **Tiến hóa:** L25 rõ mép dòng; L50 mở hình thái; L75 chọn profile hợp lệ; L100 hoàn thiện.
- **Authority:** Tầm E primary đã chọn; hình học dòng phụ/fan còn OPEN.

### 02. F01 — Kiếm Ngân Thiên Đồ
- **Phân loại / cảnh giới:** F — chủ động; mở từ Nhân.
- **Tầm / nguồn:** N/T/S 2.6 / 3.5 / 5 ô; candidate 3 / 5 / 7 ô. **Hit mask/effect:** N/T/S 1 / 1.2 / 1.6 ô (loại geometry theo thẻ).
- **Neo:** Neo tại điểm thi triển và các vết kiếm thực đã ghi; vùng hội trảm lấy từ giao tuyến đó.
- **Hình học thực:** N/T/S có 1/3/5 pha trả phí. Dải chém rộng theo card R8: N .8→1, T 1→1.2, S 1.2→1.6; tâm giao cuối S bán kính1.2→1.4.
- **Quỹ đạo / timing:** Tầm chọn mục tiêu đã chọn 2.6/3.5/5 ô. Đây là tầm từ chủ tới điểm aim; độ dài vết kiếm và hợp vùng là trường riêng. Một root F, nhiều pha đã phân bổ. Windup, khoảng cách pha, recovery và CD vẫn theo card F01; không tự suy ra từ số pha.
- **AI / fallback:** Khi sẵn sàng, chọn góc khiến Boss nằm trong giao tuyến hoặc pack nằm trong union thực. Khi CD, quay về E; không đứng chờ ở tầm F.
- **Tương tác:** P02 chỉ nhận một cơ hội nguồn đúng điều kiện; P04 Dẫn Kiếm và Hồi Thủy đúng một quyền; không nhân bản khi nhiều vết giao.
- **Boss / pack:** Boss — Boss: ưu tiên giao tuyến/core thật, không cần Boss di chuyển. Pack — Union các vết chỉ tính từng mục tiêu/pha hợp lệ một lần.
- **Tiến hóa:** L25 tăng độ rõ/độ rộng; L50 mở góc; L75 Dẫn Kiếm/Hồi Thủy theo quyền cũ; L100 tinh thông.
- **Authority:** F01 R8 và tầm liên tục đã chọn; không làm tròn thành ô nguyên.

### 03. P02 — Cửu Huyệt Liên Mạch
- **Phân loại / cảnh giới:** P — bị động; mở từ Nhân.
- **Tầm / nguồn:** Không có cast riêng; theo sự kiện/profile nguồn. **Hit mask/effect:** N/T/S 2 / 3 / 5 ô (loại geometry theo thẻ).
- **Neo:** Neo trên thân từng mục tiêu đã nhận huyệt hợp lệ; đường liên mạch chỉ nối dấu đã có.
- **Hình học thực:** Mạng T/S bán kính 2/3→5 ô là phạm vi giữa các dấu, không phải tầm thi triển từ chủ.
- **Quỹ đạo / timing:** Không có projectile/cast riêng. Tầm kế thừa từ E/F01/F03 đã thực sự tạo dấu; không tự nhảy tới mục tiêu xa. Kích hoạt từ contact được phép; vòng đời dấu và quyền tiêu thụ theo R8. Không chiếm lượt F.
- **AI / fallback:** Không di chuyển để kích hoạt P02. AI tiếp tục E/F; chỉ chọn consumer khi đủ dấu và điều kiện thật.
- **Tương tác:** E/F01 là producer theo quyền cũ; F01/F03 consumer theo whitelist. Tuyệt Huyệt cần đúng hai huyệt có sẵn và +2 hợp lệ; không tự suy thành mạng.
- **Boss / pack:** Boss — Boss đơn vẫn nhận payoff từ dấu trên chính Boss. Pack — Chỉ nối các mục tiêu thật đã có dấu; không teleport và không recursion.
- **Tiến hóa:** N nền cục bộ; T50 một liên kết; S50 hai liên kết; S75+ mạng nhiều nhánh là đề xuất.
- **Authority:** R8 đã chọn; bán kính mạng mở rộng còn là đề xuất.

### 04. F03 — Vô Ảnh Truy Kiếm
- **Phân loại / cảnh giới:** F — chủ động; mở từ Nhân.
- **Tầm / nguồn:** N/T/S 3 / 5 / 7 ô; candidate 3 / 5 / 7 ô. **Hit mask/effect:** OPEN/N/A.
- **Neo:** Bản R9 cũ neo theo vị trí thân sau mỗi bước; Alpha V2 mới neo tại chủ và mục tiêu vừa bị chọn hợp lệ.
- **Hình học thực:** Alpha V2: vùng trúng mỗi nhát chưa chốt; tầm chủ→đích 3/5/7, bước nhảy mục tiêu 2/3/4. Đây là hai kiểm tra riêng.
- **Quỹ đạo / timing:** R9 đã chọn: đường thân tổng3/4.5/6, dự trữ3/4/5, bước né1.5/2/2.5, phản công4/5/6. Alpha đứng yên là phương án thay thế, chưa được phép ghi đè R9. Alpha: một root F, nhịp từng nhát/tổng thời gian/CD OPEN. R9 cũ giữ timing của thẻ đã chọn.
- **AI / fallback:** Alpha: chọn mục tiêu đầu trong tầm chủ; mỗi nhát sau kiểm tra hop và tầm owner. Boss có thể nhận đủ nhát. R9 chỉ di chuyển theo đường thật, không yêu cầu micro.
- **Tương tác:** P02 chỉ tiêu thụ quyền hợp lệ; P18 hiện loại F03; F27 là tuyệt kỹ nặng, không phải chuỗi nhanh. Không tạo iframe/né giả.
- **Boss / pack:** Boss — Boss: các nhát hợp lệ có thể tập trung cùng một Boss. Pack — Ưu tiên địch chưa trúng trong hop; nếu không có, lặp mục tiêu hợp lệ gần nhất. Không teleport.
- **Tiến hóa:** L1 chuỗi thường; L25 rõ đường; L50 ưu tiên tập trung/phân tán; L75 biến cố; L100 tinh thông.
- **Authority:** SSC07 §31 Tam Thức là hướng chọn 20/12; R9 whole form retained, Alpha V2 comparison only. Exact new geometry/scheduler/rare/edge remain OPEN.

### 05. P04 — Kiếm Tâm Hóa Kiếm
- **Phân loại / cảnh giới:** P — bị động; mở từ Nhân.
- **Tầm / nguồn:** Không có cast riêng; theo sự kiện/profile nguồn. **Hit mask/effect:** OPEN/N/A.
- **Neo:** Neo tại contact primary E thật; kiếm phụ xuất phát từ offset được cấp.
- **Hình học thực:** P04 không có tầm cast riêng. E vẫn 2/2/3; offset1–2 ô chỉ là vị trí kiếm phụ mẫu, không phải tầm đánh mới.
- **Quỹ đạo / timing:** Một lượt E hợp lệ mở đúng một cơ hội phân loại. Không sinh kiếm phụ cũng là kết quả hợp lệ; mỗi kiếm là intent trả phí riêng. Một lần xét trên primary E hợp lệ; không có cast time/CD/occupancy riêng.
- **AI / fallback:** Không đổi vị trí hoặc chiếm lượt để kích P04. AI dùng E/F bình thường; không ép biến cố.
- **Tương tác:** F01 Dẫn Kiếm, F07 chuyển hóa thành phần và P12 primary là quyền riêng; không reroll theo số kiếm hiển thị.
- **Boss / pack:** Boss — Boss: kiếm phụ có thể cùng focus nếu quyền cho phép; không bảo đảm mỗi E đều sinh kiếm. Pack — Chia mục tiêu theo các intent thực; không đếm hình ảnh thành hit.
- **Tiến hóa:** Nhân/Tiên/Thần mở quyền 1/2/5 theo điều kiện đã chọn; L75+ Cửu Kiếm chỉ là đề xuất, không bảo đảm.
- **Authority:** Hướng P04 đã chọn; xác suất, ngân sách và vị trí phụ còn OPEN.

### 06. F05 — Vạn Kiếm Phản Thiên
- **Phân loại / cảnh giới:** F — chủ động; mở từ Nhân.
- **Tầm / nguồn:** Tự thân / self-centered. **Hit mask/effect:** N/T/S 2 / 3 / 4 ô (loại geometry theo thẻ).
- **Neo:** Neo tại tâm cơ thể chủ; phản kiếm neo vào đúng nguồn đã tạo lực bị ngăn.
- **Hình học thực:** Vùng hộ thể tự thân bán kính2/3/4. Tầm phản kiếm3/5/7 tính từ chủ tới nguồn gây lực; không cộng hai bán kính.
- **Quỹ đạo / timing:** Không có đường projectile cho hộ thể. Phản kiếm chỉ xuất hiện sau khi thực sự ngăn lực, bay tới đúng nguồn. Active tự thân; tuổi thọ hộ thể2/3/4 giây là comparator. Windup/recovery/CD theo card F05.
- **AI / fallback:** Dùng khi có nguy cơ thực hoặc utility phòng thân; không tự lao vào tank/taunt. Khi CD, đánh E hoặc F khác.
- **Tương tác:** P09 né, P22 phản khi né, P28 cứu chí tử và F13 vòng công kích là bốn quyền riêng.
- **Boss / pack:** Boss — Boss không đánh chủ thì không có lực để phản; không tạo counter giả. Pack — Chỉ phản đúng nguồn gây lực; không tự biến thành ward đồng đội.
- **Tiến hóa:** L25/L50 tinh chỉnh hình hộ; L75 biến cố; L100 mastery.
- **Authority:** Bán kính lịch sử được giữ; tầm phản và góc mới còn OPEN.

### 07. F06 — Trảm Pháp Đoạn Không
- **Phân loại / cảnh giới:** F — chủ động; mở từ Nhân.
- **Tầm / nguồn:** N/T/S 3 / 4 / 5 ô; candidate 4 / 6 / 8 ô. **Hit mask/effect:** N/T/S 0.6 / 1 / 1.5 ô (loại geometry theo thẻ).
- **Neo:** Neo Mạch Xung tại điểm chạm thực trên thân/giáp mục tiêu; phản pháp neo vào hành động phép thật bị hủy.
- **Hình học thực:** Dải kiếm hẹp N/T/S 1/2/3 tuyến. Bề rộng .6–1.5 và vùng Mạch Xung .6–1.5 là đề xuất; quy ước full-width/half-width còn OPEN.
- **Quỹ đạo / timing:** Tầm cũ3/4/5; phương án V2 4/6/8. Đường kiếm là strip thật; Mạch Xung là vùng cục bộ sau contact, không phải AoE toàn tuyến. Một root F; Mạch Xung trễ .2–.5 giây là mẫu OPEN. Phản pháp chỉ khi hủy đúng phép đang chuẩn bị/duy trì.
- **AI / fallback:** Không chờ Boss niệm phép mới dùng F: đánh thường vẫn có Mạch Xung. Chỉ ưu tiên ngắt khi thấy cast hợp lệ và còn kịp. Khi CD dùng E.
- **Tương tác:** F20 là đường chém lớn chậm; F06 nhanh/hẹp. P26 giải trạng thái không hồi sinh cast đã bị hủy. Mạch Xung và phản pháp loại trừ.
- **Boss / pack:** Boss — Boss không niệm phép vẫn bị đường chém/Mạch Xung nếu trúng. Pack — Union tuyến chỉ trúng thân thật trong dải; không silence toàn pack.
- **Tiến hóa:** L25 tinh đường; Tiên50 kênh phép duy trì; Thần50 giao tuyến; L75 biến cố ngắt thật; L100 mastery.
- **Authority:** 3/4/5 là mốc cũ; 4/6/8 là phương án V2 chưa chọn.

### 08. F07 — Hỏa Dực Phượng Kiếm
- **Phân loại / cảnh giới:** F — chủ động; mở từ Nhân.
- **Tầm / nguồn:** Tự thân / self-centered. **Hit mask/effect:** N/T/S 1 / 2 / 3 ô (loại geometry theo thẻ).
- **Neo:** Neo tại thân chủ cho thế Hỏa Dực; mỗi cánh bám vào contact E và mục tiêu bên cạnh.
- **Hình học thực:** Không có tầm chọn mục tiêu riêng. Cánh phụ reach1–3 ô, góc60–150° mẫu; tầm E không tự tăng.
- **Quỹ đạo / timing:** F mở thế một lần; mỗi E hợp lệ trong thế tạo hình cánh theo tiếp xúc thật. Chân Hỏa hội tụ là biến đổi hình thái, không thêm E. Thời lượng thế4/5/6 giây lịch sử; nhịp E vẫn theo E. Windup/recovery/CD chi tiết OPEN.
- **AI / fallback:** Chỉ mở thế khi có engagement và E có mục tiêu hợp lệ; không cast ở khu vực trống. Khi CD tiếp tục E.
- **Tương tác:** P04 overlay đúng một lần; P07 vết thương riêng; F01 Hồi Thủy riêng; P12 chỉ thay E profile nếu đã học.
- **Boss / pack:** Boss — Boss: đòn Hỏa chính có giá trị; cánh phụ chỉ trúng nếu có mục tiêu nằm đúng góc. Pack — Cánh quét mục tiêu bên theo hình học, không sinh E thứ hai.
- **Tiến hóa:** L25 đổi thế cánh; L50 gập/mở; L75 liên kết; L100 tinh thông.
- **Authority:** Thời lượng thế được giữ làm comparator; reach/góc cánh là đề xuất.

### 09. P07 — Hỏa Tâm Liên Kiếm
- **Phân loại / cảnh giới:** P — bị động; mở từ Nhân.
- **Tầm / nguồn:** Không có cast riêng; theo sự kiện/profile nguồn. **Hit mask/effect:** N/T/S 2 / 3 / 4 ô (loại geometry theo thẻ).
- **Neo:** Neo vết Hỏa Liên vào đúng target generation bị đánh trúng.
- **Hình học thực:** Không có tầm riêng. Vòng2/3/4 ô là phạm vi chọn đích khi chuyển tàn hỏa, không phải bán kính đốt lan.
- **Quỹ đạo / timing:** Chỉ tạo từ E contact dương hợp lệ. Khi mục tiêu chết, tàn hỏa chỉ chuyển nếu có mục tiêu khác hợp lệ trong vùng. Giữ incumbent, lifetime và arbitration heal/release/death của R2. Mapping P04 prerequisite còn HOLD.
- **AI / fallback:** Không di chuyển để kích P07. Đánh mục tiêu hợp lệ; không săn quái yếu chỉ để chuyển lửa.
- **Tương tác:** P04 là provenance; F07 stance không tạo wound; P02 là huyệt khác. Không đốt/tick hai lần.
- **Boss / pack:** Boss — Boss sống lâu phải có payoff từ wound/bloom, không phụ thuộc Boss chết. Pack — Chuyển lửa chỉ sau cái chết thật và có đích hợp lệ.
- **Tiến hóa:** L25/50/75 phát triển hình học vết thương; L100 mastery.
- **Authority:** Wound R2 giữ; mapping chuyển lửa cần duyệt riêng.

### 10. F08 — Thiên Hà Hồi Kiếm
- **Phân loại / cảnh giới:** F — chủ động; mở từ Nhân.
- **Tầm / nguồn:** N/T/S 5 / 7 / 8 ô. **Hit mask/effect:** N/T/S 0.8 / 1.1 / 1.4 ô (loại geometry theo thẻ).
- **Neo:** Một phi kiếm thật. Điểm xuất O là chủ; điểm hồi O hoặc điểm neo A hợp lệ; Thần50 có một waypoint W định trước.
- **Hình học thực:** Hai hit mask trả phí tách biệt: outbound .6D, return .4D. Full swept width L50+: Nhân.8, Tiên1.1, Thần1.4. Không tính quầng VFX thành sát thương.
- **Quỹ đạo / timing:** Tầm aim/đường đi5/7/8; tốc độ12 ô/giây. Đường về N5, T7→9 ở T50, S10→12 ở S50; Thần50 tối đa một điểm bẻ. Không homing vô hạn. R2 comparator: chuẩn bị thân.15s, hồi thân.35s, tổng chiếm lượt.5s; dừng đầu cuối.15s; CD14/13/12s. Các số này chưa được khóa theo SMD01.
- **AI / fallback:** Ở ranh giới action trống, chọn mục tiêu/đường hợp lệ trong aim và LOS. Sau .5s thân được đánh E/F khác dù kiếm còn bay. Khi F08 CD, E vẫn đánh; ngoài E thì tiến gần an toàn.
- **Tương tác:** P14 hiện loại đường F08 cố định; P12 là profile E chứ không phải projectile F; P30 loại F08. Hàn Quang là slow typed; Tam Hồi là đường thứ ba có ngân sách, không có đường thứ tư.
- **Boss / pack:** Boss — Boss đứng yên vẫn có thể bị cả đường đi và về nếu thân Boss giao hai hit mask; không cần Boss né/chạy. Pack — Chọn tuyến/nhóm có utility; mọi thân hợp lệ trong hình học và ngân sách phase. Cap3 của kernel thử nghiệm không phải quyền R2.
- **Tiến hóa:** T50 mở adaptive recall; S50 mở một waypoint; L75/100 phát triển trail. Tam Hồi là biến cố riêng.
- **Authority:** Exact F08 R2 owner-selected at 0fbd617b; new range/width/timing deltas are comparator/OPEN, not revocation. Kernel V4 arena-only khác baseline: range5/speed8/windup.75/hover1/recovery.75/half-width.65/cap3.

### 11. P09 — Lưu Ảnh Hư Thực
- **Phân loại / cảnh giới:** P — bị động; mở từ Nhân.
- **Tầm / nguồn:** Không có cast riêng; theo sự kiện/profile nguồn. **Hit mask/effect:** OPEN/N/A.
- **Neo:** Neo tại thân chủ và đòn đánh đến thật sự đủ điều kiện né.
- **Hình học thực:** Không có tầm cast/đánh riêng. Bước né1/1.25/1.5 ô là quãng dời thân, không cộng tầm E hay tạo đòn đánh.
- **Quỹ đạo / timing:** Một dodge typed thật mới mở Thừa Hư (E vào đúng attacker) hoặc Hư Thân (một quyền né tiếp theo); hai nhánh loại trừ. R4 chance/gate lịch sử giữ. Thời hạn Hư Thân2–4 giây là mẫu; expiry/ordering OPEN.
- **AI / fallback:** Không chủ động tìm đòn để kích P. AI xử lý threat bình thường; không bắt buộc đổi vị trí. Hư Thân không tự tái tạo.
- **Tương tác:** P22 phản kích tức thời từ cùng evade receipt; P09 là quyền E/né tiếp theo. F05 guard, P28 cứu chí tử riêng.
- **Boss / pack:** Boss — Boss chỉ kích hoạt nếu có đòn trực tiếp né hợp lệ; DoT/đòn không thể né không kích. Pack — Mỗi nguồn đòn xử lý một lần; không iframe toàn thời gian.
- **Tiến hóa:** L25 cue rõ; L50 chuyên công; L75 mở nhánh thủ đề xuất; L100 mastery.
- **Authority:** R4 giữ; Hư Thân là nhánh đề xuất, chưa khóa xác suất.

### 12. F10 — Vạn Kiếm Ngự Lệnh
- **Phân loại / cảnh giới:** F — chủ động; mở từ Nhân.
- **Tầm / nguồn:** N/T/S 6 / 8 / 10 ô. **Hit mask/effect:** N/T/S 2.5 / 3.2 / 4 ô (loại geometry theo thẻ).
- **Neo:** Neo tại tâm đất/đích được AI chọn; các kiếm đoàn có điểm xuất và đường hội tụ thật.
- **Hình học thực:** Aim6/8/10. Bán kính cũ2.5/3.2/4; bán kính mở rộng4/7/10 và biến thể12 còn đề xuất. 9/18/36 hình ảnh khác 3/6/12 nhóm kiếm thực trả phí.
- **Quỹ đạo / timing:** Các đoàn hội tụ theo hình học từng nhóm; điểm đặt tâm không phải bán kính tác động. Không cho kiếm tự tìm đích ngoài aim. Một lệnh F, nhóm kiếm phóng theo nhịp và có phần kết thúc đã phân bổ. Windup/interval/recovery/CD OPEN.
- **AI / fallback:** Chọn tâm có utility cao nhất cho Boss hoặc pack. Nếu chỉ có Boss thì focus; không đặt tâm ngoài aim. Khi CD dùng E.
- **Tương tác:** F21 là trận duy trì; F10 là một lệnh hội tụ. Không P14/P16/P30 hoặc E child nếu không có quyền.
- **Boss / pack:** Boss — Boss: các nhóm trả phí phải hội tụ vào hit mask thật, không chỉ nhiều kiếm bay. Pack — Chia đoàn chỉ khi hình học chạm nhiều thân; không cap mục tiêu tùy tiện.
- **Tiến hóa:** N/T/S9/18/36 hiển thị; S75+72/108 là biến thể đề xuất; L100 mastery.
- **Authority:** KEEP+; aim6/8/10 là proposal, bán kính mở rộng còn OPEN.

### 13. F11 — Cự Kiếm Trấn Nhạc
- **Phân loại / cảnh giới:** F — chủ động; mở từ Tiên.
- **Tầm / nguồn:** N/T/S — / 4 / 8 ô. **Hit mask/effect:** N/T/S — / 5 / 8 ô (loại geometry theo thẻ).
- **Neo:** Neo tại tâm đặt/đích đã commit; core và outer wave là hai hit mask khác nhau.
- **Hình học thực:** Tiên aim4, radius3–5; Thần aim8, radius5–8 là mẫu. Tiên một cự kiếm; Thần ba trục Tam Sơn. Aim và radius không gộp.
- **Quỹ đạo / timing:** Cự kiếm giáng từ tâm đã chọn; sóng ngoài lan theo hình học thực. Không đẩy Boss để tạo hit. Một root F và các pha impact được phân bổ; windup/flight/recovery/CD OPEN.
- **AI / fallback:** Đặt core lên Boss đứng yên hoặc tâm pack thật. Không dựa vào knockback. Khi CD đánh E.
- **Tương tác:** P16 chỉ đổi hình cùng F11 đã học; không tạo P02 hay P30.
- **Boss / pack:** Boss — Boss: core phải trúng mà không cần Boss di chuyển. Pack — Outer wave chạm mục tiêu thực; vùng core/outer giao nhau không tính hai lần nếu không có ngân sách.
- **Tiến hóa:** Tiên cự kiếm; Thần Tam Sơn ba trục; L25 core, L50 giao trục, L75 biến cố, L100 mastery.
- **Authority:** KEEP+; các tầm/radius là proposal.

### 14. P12 — Ngự Kiếm Thiên Quan
- **Phân loại / cảnh giới:** P — bị động; mở từ Tiên.
- **Tầm / nguồn:** Không có cast riêng; theo sự kiện/profile nguồn. **Hit mask/effect:** N/T/S — / — / 2 ô (loại geometry theo thẻ).
- **Neo:** Một phi kiếm vật lý duy nhất. Tiên xuất phát từ chủ; Thần giữ endpoint hợp lệ trong leash tối đa6 ô tính từ chủ.
- **Hình học thực:** P12 là profile E tầm4/6 Tiên/Thần. Một primary contact mỗi E. Dải phụ Thần .5–2 ô và side contact cần ngân sách riêng, hiện OPEN.
- **Quỹ đạo / timing:** Tiên: kiếm đi xuyên mục tiêu một lần, hồi về chỉ để trình diễn, không hit lần hai. Thần: kiếm lưu tại endpoint; E kế tiếp là một reverse pass mới, một hit, rồi luân phiên. Không nhân bản kiếm, không cộng dồn tầm, không xuyên tường. P không có F cast/CD/occupancy. E interval vẫn theo E; T0 1.8/1.7s và tốc độ12→16 là comparator OPEN. Mỗi E là một root/paid pass.
- **AI / fallback:** Chỉ dùng profile Ngự Kiếm khi đã học và chọn trước trận. E range4/6; nếu không chọn thì E giữ2/2/3. F08 CD không khóa E. Không đuổi địch để kích P12.
- **Tương tác:** P14 chỉ chỉnh hướng primary còn chưa chạm nếu whitelist được duyệt; F08 vẫn là F hai đường trả phí. P04 chỉ nhận primary E, không nhận đường hồi trang trí/side trail.
- **Boss / pack:** Boss — Boss: mỗi E vẫn có một primary. Ở Thần, reverse pass bắt đầu/kết thúc tại endpoint để Boss đứng tại đó vẫn có một contact mỗi E, không hai hit. Pack — Một đường kiếm có thể đi qua nhiều thân; side-contact chỉ khi có budget. Mục tiêu phải nằm trong leash6 ô.
- **Tiến hóa:** Tiên L25/50/75 phát triển hồi kiếm; Thần50 side profile, Thần75 biến thể hiếm đề xuất; L100 mastery.
- **Authority:** Hướng P12 ranged E đã chọn; tầm T/S4/6, cadence, endpoint, leash, side budget và gate mastery đều là proposal/OPEN.

### 15. F13 — Thiên Cương Kiếm Luân
- **Phân loại / cảnh giới:** F — chủ động; mở từ Tiên.
- **Tầm / nguồn:** Tự thân / self-centered. **Hit mask/effect:** N/T/S — / 4 / 5 ô (loại geometry theo thẻ).
- **Neo:** Tâm chủ cho hai vòng quay ngược; mỗi kiếm sống có vị trí thực riêng.
- **Hình học thực:** Vòng trong1.5–3, vòng ngoài3–5 ô. T có6/12 quyền kiếm; S12/24/36. Tầm phóng từ vị trí từng kiếm chưa chốt.
- **Quỹ đạo / timing:** F tự thân, không có tầm aim từ chủ. Đòn phụ chỉ đi từ kiếm đang còn quyền thật; P30 chỉ dùng stock chưa tiêu. Thời lượng, tốc độ góc, chu kỳ tiếp xúc, transfer và CD OPEN.
- **AI / fallback:** Tự mở khi có mục tiêu thật có thể giao vòng hoặc stock có giá trị. Không tiến lại chỉ để xả kiếm; khi CD dùng E.
- **Tương tác:** P30 tiêu thụ nguyên tử stock F13 chưa dùng. F05 guard/P22 evade không liên quan.
- **Boss / pack:** Boss — Boss: chỉ build cận chiến khi Boss nằm trong vòng; build xa không bị ép lao vào. Pack — Mỗi kiếm tiếp xúc đúng vị trí; stock hữu hạn, không bắn tự do.
- **Tiến hóa:** Tiên6/12; Thần12/24/36; L50 mở vòng; L75 biến thể; L100 mastery.
- **Authority:** KEEP+; bán kính và số stock là proposal.

### 16. P14 — Kiếm Lộ Hồi Âm
- **Phân loại / cảnh giới:** P — bị động; mở từ Tiên.
- **Tầm / nguồn:** Không có cast riêng; theo sự kiện/profile nguồn. **Hit mask/effect:** N/T/S — / 0.8 / 1.6 ô (loại geometry theo thẻ).
- **Neo:** Neo vào đường bay thật đã ghi của một projectile được whitelist.
- **Hình học thực:** Không có tầm riêng. Chỉnh1–2 ô trong quãng đường còn lại; hành lang hồi âm half-width .3–.8 là mẫu.
- **Quỹ đạo / timing:** Chỉ ghi đường sau contact hợp lệ. Lượt kế chọn một trong hai: chỉnh hướng trước contact hoặc hồi âm đường cũ sau contact. Không tự sinh seeker và không bẻ xuyên vật cản. P phát sinh sau sự kiện projectile; lifetime/ICD OPEN. Không có cast/action riêng.
- **AI / fallback:** Không di chuyển/thi triển để tạo ký ức. Không có đường thật thì không có Hồi Âm.
- **Tương tác:** P12 là whitelist nguồn ứng viên; F08 fixed return/F10/F19/child echo bị loại. Không đệ quy.
- **Boss / pack:** Boss — Boss: đường bay lặp lại vẫn hữu ích, không cần Boss di chuyển. Pack — Chỉnh hướng trong ngân sách đường còn lại; không retarget sau launch.
- **Tiến hóa:** T1 chỉnh một lần; T50 nhớ một đường; S1 hai đường là ứng viên; S75 Hồi Âm Kép đề xuất.
- **Authority:** P14 V2 đề xuất; whitelist/expiry và hai đường độc lập OPEN.

### 17. F15 — Thiên Hà Kiếm Mộ
- **Phân loại / cảnh giới:** F — chủ động; mở từ Tiên.
- **Tầm / nguồn:** N/T/S — / 5 / 7 ô. **Hit mask/effect:** N/T/S — / 6 / 10 ô (loại geometry theo thẻ).
- **Neo:** Neo tại tâm đặt mưa; kiếm găm có vị trí mound riêng.
- **Hình học thực:** Placement5/7 là đề xuất cũ; bán kính mưa hiện4–6 Tiên/7–10 Thần là đề xuất mới. Không lấy radius làm tầm đặt tâm.
- **Quỹ đạo / timing:** Kiếm găm phóng từ mound thật2–4 ô. Mưa là pulse theo vùng; terminal nhấc phần stock còn lại, không trả phí hai lần. Số pulse, interval, thời lượng, windup/recovery/CD OPEN; stock phải reserve trước terminal.
- **AI / fallback:** Đặt tâm nơi Boss/pack nằm trong field thực. Không đuổi địch theo mưa. Khi CD đánh E.
- **Tương tác:** P30 chỉ lấy stock thật chưa tiêu; P16 đổi hình cùng F15 nhưng không tăng stock vượt tuổi skill.
- **Boss / pack:** Boss — Boss: mưa có contact dù Boss đứng yên; terminal dùng stock còn lại. Pack — Field cố định và mound thật; không trả phí khi trồng rồi lại trả khi phóng.
- **Tiến hóa:** Tiên24/6 planted; Thần48/12; L50 hàng; L75 biến cố72/18; L100 mastery.
- **Authority:** KEEP+; placement/radius còn OPEN.

### 18. P16 — Kiếm Đạo Đốn Ngộ
- **Phân loại / cảnh giới:** P — bị động; mở từ Tiên.
- **Tầm / nguồn:** Không có cast riêng; theo sự kiện/profile nguồn. **Hit mask/effect:** OPEN/N/A.
- **Neo:** Neo tại hình học của chính F11/F15/F20 đã dùng và hoàn tất.
- **Hình học thực:** Không có tầm riêng. Biến thể kế thừa aim, radius, line, stock và tuổi cảnh giới của skill cha; không mượn quyền Thần ở Tiên.
- **Quỹ đạo / timing:** Một F cha hữu ích mở một lần đốn ngộ cho chính họ F đó; lần F kế tiếp mới chọn biến thể nếu hợp hình học. P nhận sự kiện sau khi F cha hoàn tất; tiêu thụ ở F cùng họ kế tiếp. Không có action/CD riêng.
- **AI / fallback:** Không chờ combo giữa nhiều F. Khi F cha sẵn sàng, dùng biến thể nếu mục tiêu hiện tại có lợi; nếu không dùng bản thường.
- **Tương tác:** Chỉ F11/F15/F20. Loại F06/F10/F27. P26 không tạo insight; không đệ quy.
- **Boss / pack:** Boss — Boss: lần lặp F cùng họ có thể dùng hình học đã ngộ mà không cần Boss di chuyển. Pack — AI chọn biến thể theo vị trí quan sát được, không dự đoán hoàn hảo.
- **Tiến hóa:** L1 F11/F15; L50 họ thứ hai; Thần mở F20 nếu đã học; L75 refine cùng tuổi; L100 mastery.
- **Authority:** Cơ chế cùng họ đã đề xuất; gate/expiry/chi phí OPEN.

### 19. P18 — Kiếm Ngân Vạn Ảnh
- **Phân loại / cảnh giới:** P — bị động; mở từ Tiên.
- **Tầm / nguồn:** Không có cast riêng; theo sự kiện/profile nguồn. **Hit mask/effect:** N/T/S — / 3 / 6 ô (loại geometry theo thẻ).
- **Neo:** Neo tại gesture/impact thật của F vừa hoàn thành; kiếm ảnh là echo không có thân riêng.
- **Hình học thực:** Không có cast range. Anchor offset2–5 và tầm echo3–6 ô là proposal; hit mask phụ thuộc đường cha.
- **Quỹ đạo / timing:** Sau F01/F11/F20/F27 hoàn tất, tạo một formation echo; không replay toàn bộ F và không tính mỗi pha như một lần proc. Một event ở thời điểm hoàn tất F; một gate cho cả formation; lifetime/ICD OPEN.
- **AI / fallback:** Không tự cast hoặc di chuyển. Chỉ kích hoạt sau F hợp lệ.
- **Tương tác:** P24 là actor thật; P18 là echo phi vật thể. F03 bị loại; không copy E/P04.
- **Boss / pack:** Boss — Boss: echo có thể chạm Boss đứng yên nếu đường thật giao thân. Pack — Lanes chỉ trúng thân thật; không nhân bản toàn bộ damage của F.
- **Tiến hóa:** Tiên1/3, Thần3/5; Thần75 hiếm7; L100 mastery.
- **Authority:** P18 candidate; anchor và echo reach OPEN.

### 20. F19 — Ngũ Hành Thiên Hạp
- **Phân loại / cảnh giới:** F — chủ động; mở từ Tiên.
- **Tầm / nguồn:** N/T/S — / 4 / 6 ô. **Hit mask/effect:** N/T/S — / 6 / 12 ô (loại geometry theo thẻ).
- **Neo:** Neo tại vị trí đặt hạp Ngũ Hành; mỗi emitter có điểm xuất và ngân sách riêng.
- **Hình học thực:** Đặt hạp4/6 ô Tiên/Thần là proposal; emitter bay4/6 từ hạp; lane rộng2–5; hội tụ bán kính6–12.
- **Quỹ đạo / timing:** Năm hành có năm hình học nhóm khác nhau. Mở đầu Tiên3/Thần5 nhóm; sau đó chuỗi tiếp tục theo điều kiện, không đảm bảo đủ Ngũ Hành. Một root F; group cadence, lifetime emitter, windup/recovery/CD OPEN; terminal chỉ reserve một lần.
- **AI / fallback:** Chọn hạp nơi Boss/pack có giá trị. Sau đặt, emitter chọn mục tiêu hợp lệ; không cần chủ di chuyển hay chờ đủ năm hành.
- **Tương tác:** Không sinh quyền P30/F07/P07/E/P04/P02. F21 timed array; F29 root-awakened.
- **Boss / pack:** Boss — Boss: từng hành phải có payoff đơn mục tiêu; full set chỉ là biến cố. Pack — Mỗi nhóm có mask riêng; một terminal budget, không global reaction.
- **Tiến hóa:** Tiên3/Thần5 nhóm mở đầu; L25 chất lượng nhóm; L50 cặp tương sinh; L75 full set; L100 mastery.
- **Authority:** KEEP+; placement và hit mask từng hành OPEN.

### 21. F20 — Nhất Kiếm Đoạn Thiên
- **Phân loại / cảnh giới:** F — chủ động; mở từ Tiên.
- **Tầm / nguồn:** N/T/S — / 7 / 10 ô. **Hit mask/effect:** N/T/S — / 12 / 16 ô (loại geometry theo thẻ).
- **Neo:** Neo tại điểm aim/hướng chém đã commit; chủ đứng yên.
- **Hình học thực:** Aim7/10 Tiên/Thần; chiều dài tuyến8–12/12–16; rộng1.5–3; giao điểm2–4 ô. Tầm chọn điểm và chiều dài tuyến là hai đại lượng.
- **Quỹ đạo / timing:** Tiên một đại tuyến; Thần hai trục giao. Hiếm ba tuyến chỉ thay hình thái đã trả phí, không tự thêm đòn nứt. F có telegraph/windup dài; interval/recovery/CD và ngân sách từng trục OPEN.
- **AI / fallback:** Chọn hướng xuyên Boss hoặc pack; giao điểm phải trúng Boss đứng yên. Không di chuyển thân để nối tuyến. Khi CD dùng E.
- **Tương tác:** P16 chỉ biến thể cùng F20; F06 là chém nhanh hẹp. Không F15/P30 stock.
- **Boss / pack:** Boss — Boss: hit mask giao trục phải tự trúng, không dựa knockback. Pack — Hai trục chỉ hit những thân thực nằm trong dải.
- **Tiến hóa:** Tiên một trục; Thần hai trục; L25 width; L50 cross; L75 hiếm ba trục; L100 mastery.
- **Authority:** KEEP+; mọi số hình học còn proposal.

### 22. F21 — Cửu Cung Thiên La Trận
- **Phân loại / cảnh giới:** F — chủ động; mở từ Thần.
- **Tầm / nguồn:** N/T/S — / — / 5 ô. **Hit mask/effect:** N/T/S — / — / 8 ô (loại geometry theo thẻ).
- **Neo:** Neo tại tâm đất đã commit; các node nằm ở vị trí cố định quanh tâm.
- **Hình học thực:** Tâm5 ô là proposal cũ. Radius thường3–4/4–6/6–8; hiếm8–12; cực hiếm12–16. Khoảng node≤3 từ tâm là proposal.
- **Quỹ đạo / timing:** Trận có pulse theo mask riêng từng tầng; không yêu cầu quái chạy qua biên. Node bị phá thì phần chưa trả phí của node đó mất. Pulse interval, duration, windup/recovery/CD OPEN; mỗi pulse là phase riêng có budget.
- **AI / fallback:** Đặt tâm để Boss đứng yên nằm trong pulse thật; pack là lợi ích phụ. Không ép chủ di chuyển hay ép địch crossing.
- **Tương tác:** F21 là timed; F29 thức tỉnh theo root. F15 stock và P30 không trộn.
- **Boss / pack:** Boss — Boss: pulse và terminal phải trúng khi Boss đứng yên. Pack — Outer sweep/inner focus có hit mask riêng; node mất thì hủy phần chưa trả.
- **Tiến hóa:** L1 Tam Tài3; L25 Lục Hợp6; L50 Cửu Cung9; L75 18/36 là biến thể.
- **Authority:** KEEP+; tâm, node và radius đều là proposal.

### 23. P22 — Thần Lai Phản Kiếm
- **Phân loại / cảnh giới:** P — bị động; mở từ Thần.
- **Tầm / nguồn:** Không có cast riêng; theo sự kiện/profile nguồn. **Hit mask/effect:** N/T/S — / — / 6 ô (loại geometry theo thẻ).
- **Neo:** Neo tại attacker/source của một lần né typed thành công.
- **Hình học thực:** Không có tầm cast. Phản kiếm reach4–6 ô tính từ chủ đến đúng nguồn; quạt60–100° chỉ là hình thái biến thể.
- **Quỹ đạo / timing:** Một evade receipt tạo một counter. Không đổi mục tiêu nếu nguồn ban đầu đã chết/ra ngoài tầm. Một phản ứng theo evade thật; gate/ICD/pha trả phí OPEN.
- **AI / fallback:** Không đuổi attacker để kích phản. Nếu nguồn ngoài tầm, không đánh; AI tiếp tục hành động bình thường.
- **Tương tác:** P09 là quyền né/E kế tiếp; P22 là phản ngay; F05 guard và P28 lethal reserve không cùng nguồn.
- **Boss / pack:** Boss — Boss: phản khi né được đòn Boss thật và Boss còn trong tầm. Pack — Không đổi sang mục tiêu khác, không counter nhiều lần từ một evade.
- **Tiến hóa:** L1 một kiếm; L50 hiếm3; L75 cực hiếm7; L100 mastery.
- **Authority:** P22 candidate; reach/angle OPEN.

### 24. P24 — Vô Tướng Kiếm Linh
- **Phân loại / cảnh giới:** P — bị động; mở từ Thần.
- **Tầm / nguồn:** Không có cast riêng; theo sự kiện/profile nguồn. **Hit mask/effect:** N/T/S — / — / 6 ô (loại geometry theo thẻ).
- **Neo:** Kiếm linh là actor thật spawn cạnh chủ; có vị trí, HP và action root riêng.
- **Hình học thực:** Spawn trong2 ô là proposal. Tầm đánh linh thể3–6; cổ linh5–8. Leash và range của actor không phải tầm của chủ.
- **Quỹ đạo / timing:** Kiếm linh tự chọn mục tiêu và di chuyển theo AI riêng; quyền đánh hữu hạn. Kiếm vệ/kiếm phụ không phải actor nếu chưa khai báo. Kích từ E source hợp lệ; tuổi thọ, attack interval và expiry OPEN. Không chiếm action của chủ.
- **AI / fallback:** Chủ không tiến vào tầm của linh thể. Linh thể tự đánh mục tiêu trong leash; không copy full kit/loot/XP.
- **Tương tác:** P18 echo không phải actor. P30 không ăn stock kiếm linh; P28 không tự hy sinh linh thể.
- **Boss / pack:** Boss — Boss: một actor có thể duy trì đòn hợp lệ riêng. Pack — Một thực thể có giới hạn action; không nhân thành bảy full kit.
- **Tiến hóa:** Thần L1 Kiếm Đồng; L50 Đấu Kiếm; L75 Thượng Cổ; L100 mastery.
- **Authority:** KEEP+; stats/leash/lifetime OPEN.

### 25. P26 — Phá Phong Phản Ấn
- **Phân loại / cảnh giới:** P — bị động; mở từ Thần.
- **Tầm / nguồn:** Không có cast riêng; theo sự kiện/profile nguồn. **Hit mask/effect:** N/T/S — / — / 2 ô (loại geometry theo thẻ).
- **Neo:** Sự kiện giải trạng thái neo tại chủ; nhánh công neo vào contact thật của F cha.
- **Hình học thực:** Không có tầm riêng cho cleanse. Nhánh công chỉ có vùng cục bộ .6–2 ô quanh contact F thật.
- **Quỹ đạo / timing:** Một trạng thái hợp lệ bị giải tạo một Phản Ấn; sự kiện tiếp theo là giải trạng thái cùng loại hoặc contact F đủ điều kiện, tiêu thụ một lần. Ấn sống3–5 giây là mẫu; ưu tiên sự kiện cùng thời điểm và thứ tự scheduler OPEN.
- **AI / fallback:** Không chủ động tìm trạng thái xấu. Không có status/event hợp lệ thì không proc; tiếp tục E/F.
- **Tương tác:** P16 đổi hình F cha; P26 thêm một seal event độc lập. Không cùng lúc vừa giải vừa đánh; P09/P22/P28 không trùng.
- **Boss / pack:** Boss — Boss sạch trạng thái thì P26 không kích hoạt; không bịa status để tạo hit. Pack — Một seal, một sự kiện tiêu thụ, không stack/refresh/miễn nhiễm.
- **Tiến hóa:** L1 cleanse hẹp; L50 seal; L75 Vô Cấm cross-type là proposal; L100 mastery.
- **Authority:** P26 V2 đề xuất; whitelist trạng thái và ordering OPEN.

### 26. F27 — Vô Cực Cửu Thiên Trảm
- **Phân loại / cảnh giới:** F — chủ động; mở từ Thần.
- **Tầm / nguồn:** N/T/S — / — / 10 ô. **Hit mask/effect:** N/T/S — / — / 8 ô (loại geometry theo thẻ).
- **Neo:** Chủ đứng yên; mỗi thức có điểm aim/đường kiếm hợp lệ riêng từ lệnh đã commit.
- **Hình học thực:** Aim ban đầu6–10; mỗi đoạn tiếp nối3; tuyến cuối10–16; vùng giao3–8. Đường kiếm không phải quãng di chuyển thân.
- **Quỹ đạo / timing:** Ba thức Phá Tuyến → Phân Quang → Hợp Thiên. Mỗi pha chưa phóng mới được chọn đích hợp lệ; không teleport và không thêm E. Một root F nhiều pha; interval, occupancy, recovery/CD OPEN.
- **AI / fallback:** Chọn từng đích khi pha chưa launch. Boss nhận mọi pha hợp lệ; pack dùng giao tuyến. Không cần người chơi micro.
- **Tương tác:** P18 một echo sau hoàn tất; F03 là liên kích ngắn; F27 là tuyệt kỹ ba tầng. Không P30.
- **Boss / pack:** Boss — Boss: từng pha phải có contact trên Boss đứng yên. Pack — Đường giao có thể chạm nhiều mục tiêu thật; dedup theo phase/gen.
- **Tiến hóa:** L1 9; L25 18; L50 27; L75 45/81; L100 mastery.
- **Authority:** KEEP+; aim/footprint còn proposal.

### 27. P28 — Bản Mệnh Phản Sinh
- **Phân loại / cảnh giới:** P — bị động; mở từ Thần.
- **Tầm / nguồn:** Không có cast riêng; theo sự kiện/profile nguồn. **Hit mask/effect:** OPEN/N/A.
- **Neo:** Neo tại HP và sự kiện chí tử của chính chủ.
- **Hình học thực:** Không có tầm, vùng đánh hay target. Một dự trữ cứu sinh, không thêm đòn phản kích.
- **Quỹ đạo / timing:** Kích hoạt trước khi settle lethal hợp lệ và giữ chủ ở1 HP; đòn chí tử kế tiếp vẫn giết được. Một reserve. Boundary reset bền vững/Save còn HOLD; không tự reset theo kill/map/reload.
- **AI / fallback:** Không chủ động nhận đòn chí tử. Không có cast hay di chuyển; sau khi dùng, tiếp tục chiến đấu bình thường.
- **Tương tác:** P09/F05 mitigation trước; P28 là lớp cuối. P22 counter/P26 cleanse/P24 sacrifice độc lập.
- **Boss / pack:** Boss — Boss: cứu đúng một lần khỏi lethal hợp lệ, không miễn nhiễm sau đó. Pack — Một reserve duy nhất; loại các nguồn death không thể ngăn.
- **Tiến hóa:** L1 một lần; L25 cue; L50/75 chỉ refine boundary hợp lệ; L100 mastery.
- **Authority:** Khuyến nghị mainline cứu sinh thuần; reset Save chưa được duyệt.

### 28. F29 — Vạn Cổ Kiếm Đạo Pháp Tắc
- **Phân loại / cảnh giới:** F — chủ động; mở từ Thần.
- **Tầm / nguồn:** Tự thân / self-centered. **Hit mask/effect:** N/T/S — / — / 12 ô (loại geometry theo thẻ).
- **Neo:** Tâm trường pháp tắc tại chủ; từng trận nhãn có tọa độ và luật thức tỉnh riêng.
- **Hình học thực:** Field tự thân; radius6 là comparator, thường7–12, hiếm14–16 là proposal. Tầm từ từng node đến mục tiêu còn OPEN.
- **Quỹ đạo / timing:** Mở đòn đầu và các nhóm luật ngủ; chỉ root E/F hợp lệ khác nhau mới thức tỉnh từng nhóm. Không tự chạy theo mục tiêu. Một F field hữu hạn; duration, response interval, HP node và CD OPEN.
- **AI / fallback:** Mở field khi dự kiến có engagement và root hợp lệ. Không đi tìm quái để ép thức tỉnh; không có event thì tiếp tục E/F.
- **Tương tác:** F21 là trận theo thời gian; F29 theo root. P30 không dùng node; E/P12 không đổi nguồn.
- **Boss / pack:** Boss — Boss: cadence bình thường có thể thức tỉnh luật; không yêu cầu Boss dùng kỹ năng đặc biệt. Pack — Một root hợp lệ mở một nhóm; child không recursion.
- **Tiến hóa:** L1 9; L25 18; L50 27; L75 36/81 biến thể; L100 mastery.
- **Authority:** KEEP+; radius/whitelist response OPEN.

### 29. P30 — Vạn Kiếm Hợp Đạo
- **Phân loại / cảnh giới:** P — bị động; mở từ Thần.
- **Tầm / nguồn:** Không có cast riêng; theo sự kiện/profile nguồn. **Hit mask/effect:** N/T/S — / — / 5 ô (loại geometry theo thẻ).
- **Neo:** Neo tại vị trí stock F13/F15 thật chưa tiêu; công thức hợp nhất chọn theo nguồn.
- **Hình học thực:** Không có tầm chủ→đích riêng. Disk2–5, rain4–8, line6–14 tính từ vị trí stock/anchor.
- **Quỹ đạo / timing:** Chỉ hợp nhất quyền kiếm chưa tiêu; reserve all-or-none trước khi stock phát mặc định. Miss không hoàn lại, không tự đệ quy. P quyết định tại thời điểm stock sắp phát mặc định; không có F cast/CD riêng. Exact scheduler priority OPEN.
- **AI / fallback:** Chỉ dùng khi stock thực có và fusion utility tốt hơn phát mặc định; không ngừng E để chờ đủ. Không có stock thì không proc.
- **Tương tác:** Chỉ F13/F15. Loại F08/F10/F19/F21/F29/P24; không E/P02/P04/gear recursion.
- **Boss / pack:** Boss — Boss: chọn tuyến/disk theo utility đơn mục tiêu; không ép pack. Pack — Tiêu stock all-or-none; không chờ, không double-use.
- **Tiến hóa:** L1 2; L25 3; L50 5; L75 9/12 là biến thể khi đủ stock; L100 mastery.
- **Authority:** KEEP+; recipe/shape và budget OPEN.

## 5. Timing/lifecycle contract áp dụng cho từng thẻ

F phải khai báo: decision boundary → commit → windup/prep → release → projectile/travel → contact/settlement → body recovery → root lifetime → cooldown start/ready. Projectile đã phóng có thể tiếp tục sau body recovery nếu quyền root còn hiệu lực. Cancel trước release, cancel sau release, miss, target chết, terrain invalid và interruption phải có kết quả riêng.

E phải khai báo: interval base, attack-speed scaling, primary release/contact, paid projection/child release, recovery, target selection và E profile. Không để projection mở rộng range primary nếu không có quyền.

P phải khai báo: producer event, owner/source/target generation, typed eligibility, thời điểm snapshot, stack/gate/expiry/consumption, child/root ownership, không proc recursion và N/A range nếu không có cast. P12 là ngoại lệ về range vì nó thay profile E, không phải active cast.

## 6. Spatial/AI checklist bổ sung vào SK04/SK05/SK06

- Tách tầm E, tầm F aim/placement, radius, full width/half width, angle, projectile path, return path, body movement path và AI stand-off.
- Ghi rõ anchor: owner, target body, target generation, ground center, source projectile, summoned actor, node, planted stock hoặc previous endpoint.
- Ghi rõ target body radius/collider, overlap, line segment contact, LOS, terrain, map edge, wall stop, endpoint clamp và nav route. Nếu chưa có native source/evidence thì OPEN, không giả lập PASS.
- Dùng một lưới design-cell duy nhất cho toàn bộ trường phái. Mô hình phải cho thấy hit mask cơ chế và VFX envelope tách nhau; pixel/canvas size không được dùng làm đơn vị gameplay.
- Thử ít nhất: Boss đứng yên; một mục tiêu nhỏ; pack nhiều khoảng cách; 6 đệ tử độc lập; mục tiêu ngoài aim; target sau vật cản; F ready; F CD nhưng E còn trong tầm; E profile P12; passive trigger có/không; miss/death/interrupt.
- Đánh giá 6v6: owner/source/target generation và paid phase riêng; không chia sẻ proc giữa đệ tử nếu không có rule; không để mỗi visual blade thành một hit; không cap3/target cap tùy ý nếu card không có.
- Từng card có timing đủ để xác định E fallback; P không chiếm lượt F; F chiếm lượt theo body recovery, không nhất thiết giữ body đến khi projectile kết thúc.

## 7. Research basis / source evidence

- SMD01 29 cards and Final Creative Acceptance; retired 12/12 role/range register (historical provenance only; not current build authority); SWORD_SKILL_REVIEW_STANDARD_FORM, 12 sections/18 checks; F08 R2 exact card; SSC08 and R19 index.
- Targeted reference concepts inherited from R19: K178 (real flying-sword stock/position), K165 (legal target geometry), K130 (echo/convergence), K135 (paid successive beats), K64 (non-recursive tag/receipt), K117 (weapon/path reference). No claim that all 390 references were re-opened or that new footage was researched in this closure.
- Native source lines above inspected for range selection and F08 candidate; no source code modified.

## 8. Evidence / limitations

- HTML `Kiem_Tu_Spatial_Combat_Closure_29.html` (154,243 bytes; SHA256 `34150b56cc1b1301081b1ded19c48f3cce044b305e50ffffed8589cb2255d497`) embeds 29 skill selector, 29 spatial matrix, common design-cell grid, E/F/P labels, range/anchor/path/timing/AI/interaction/mastery, Boss/pack/6-disciple scenes, wall/LOS toggle, F cooldown fallback, P trigger, E/P12 profile, F08/P12 comparison, prior Motion Atlas and six-skill Event Lab, review notes export.
- Chromium check: 29/29 selector navigation, 29 matrix rows, geometry/mastery fields for all 29, F08 CD→E/approach fallback, P12 Nhân gate and Tiên/Thần E profile, LOS blocked, F08/P12 comparison, both embedded previews and TXT export; zero page errors/console errors. Node syntax check passed.
- This is P1 design simulator, not actual damage engine. No target collider/world-grid calibration, pathfinding, real LOS/terrain, hit-mask parity, 6-AI execution, stochastic odds, HP/DEF/crit/Save, native F08/P12 or P2–P6 art verified. The 6-disciple scene is a schematic, not a six-actor simulation.

## 9. Remaining OPEN/HOLD — no numerical lock

- F08 R2 vs arena-only V4 implementation mismatch: resolve only under a separate gameplay authorization; this task makes no code change.
- P12 endpoint/cadence/side-contact/leash/learning details: owner-selected direction, detailed contract still requires explicit grouped design acceptance.
- E profile selection persistence and actual E cadence mapping; P04/P07 provenance; P14 source whitelist; P16 same-age parent budget; P24 clone leash/AI; P28 durable reset boundary; P30 stock scheduler priority.
- Per-skill target collider, terrain/LOS, aim point rules, full vs half width, area masks, pulse intervals, body recovery, CD and root lifetime wherever the source card says OPEN.
- Native AI fallback must reconcile max-equipped-active range with current E profile; no implementation in this scope.

## 10. Two cross-cutting Red Team questions

**Q1. Khi F hồi chiêu, có nên giữ vị trí tại tầm F xa nhất?** Không mặc định. Nếu E profile hợp lệ đang trong tầm thì đánh E; nếu ngoài tầm E thì tiếp cận an toàn, trừ khi hold/khống chế/đường bị chặn hoặc một action khác thật sự sẵn sàng và có utility.

**Q2. P có được tạo projectile/kiếm trận lớn như F?** Có thể có biểu diễn lớn, nhưng không được tự có F commit/CD/occupancy. Phải phát sinh từ event thật hoặc thay đổi E; mỗi contact/phase phải có budget và source owner rõ.

## 11. Decision

**Spatial design review complete for 29 cards; candidate baseline only.** Preserve owner-selected E/F01/P02/F03/P04 and F08 exact R2 and P12 SSC07 §15 selected direction; new F08/P12 numerical deltas remain OPEN. All unselected spatial proposals remain PROPOSAL/OPEN. No coefficient, probability, cooldown, learning gate, gameplay code, Save, economy, CI, other school, merge main or art gate is approved by this document. Next step is owner review of the HTML and only then targeted corrections to specific families.