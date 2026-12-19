# TOTAL PROFESSION SKILL TREE DESIGN — Bách nghệ V3
19 Dec 2026 ICT. DESIGN ONLY / owner review. Inherits 1d406ae6 and f9e7a1b3. Read source 74325ce2b2b97f256c24ec0c836b9e910302dc55, write base a9e888729938c3bcc25737dbfcf3ed2fe055b8d5; intervening commits only VFX handbook/checkpoint and PvE checkpoint/art/capture. PR72. Existing Intelligent Harness connector route GAMEPLAY_INDEX professions/resources/buildings/equipment/economy, gameplay-closure, D06, CURRENT_CHECKPOINT, PM report. No local CLI/Godot. Preserve D06 86C–105C, D16/ECONOMY FREEZE, EC-CON/GPR design, EQ/+25, Save v5, Q02 parked, P1a LOCK/P1b HOLD, R4+ HOLD, Combat RESET, one Warehouse/scheduler/active job/receipt authority. No gameplay/data/workflow edits, no economy recalibration, no extra QA/CI request, no Codex Cloud, no main merge.

## 1. Architecture
64 design capability nodes, eight per profession, 24 directions (3 each), not 64 learned runtime skills. S=existing conditional source; W=proposed read-only guidance/policy using current authority; P=new service proposal; H=HOLD/unproven route. Mixed status retains existing functionality only where valid. IDs here are documentation labels, not runtime skill IDs. Reuse recipe/action/technique registries and one owner; no combat skill tree clone, no skill point/currency/XP system. Three branches are selectable job priorities/learning direction, not lifetime exclusive class. Learned knowledge and EXP retained, active priority applies to future unadmitted jobs; no extra switch fee or cooldown. D06 one main job, passive growth releases worker. First emphasis may be chosen after one actual useful operation at Lv0; existing ordinary actions never gated by tree. Existing explicit gate has priority; proposed new merchant levels require owner approval. Current S links guide discovery, never impose new gate (Phong Thu need not first use Thuc Sinh, independent alchemy family need not learn another, R1 tool need not first refine). W/P are not current features. No newly persisted queue/counter/tool inventory.
## 2. Learning, levels and actual evidence
L=floor(sqrt(XP/24)), eligible base XP=standard seconds/60; talent grade1–5 +5/10/15/20/25% profession XP; Thong Tue +.15%/point V2 additive; valid trait channels once. Generic speed=1+.01L, route clamps below. XP thresholds: Lv0=0,1=24,2=96,3=216,5=600,10=2400,15=5400,20=9600,25=15000,100=240000,250=1500000,500=6000000. R23 titles not universal gates. R7 12s=.2 XP base; 120 jobs to Lv1 before modifiers, so no Lv25 entry requirement or free XP. Existing research→learn where required; current technique selection where native; lawful practice and paid supported mentoring only. V3 resource/forge/alchemy mentor paths explicitly blocked; no new teacher action. Discovery uses actual completed operation/receipt; no reward for idle, travel or opening screen. A node learned is not necessarily executable: require actual site/worker/prep realm/recipe/stock/funds/buyer/slot/HOLD; show exact blocker. Read-only profile: foundation→three directions→selected detail with actual vs required level, tool/BOM, actual ETA and consumer; no 64-card dashboard. One completion can satisfy several guidance nodes but XP/wage/output/effect settled once. No unapproved passive bonus.
## 3. Canonical formula and recipe references
Prior [PM research](TMB_TOTAL_PROFESSION_MECHANICS_RESEARCH.md) appendix A all 11 V3 materials, B all 48 medicine rows, C all 1962 variants aggregated, D R1 talisman recipes; no duplicate runtime registry. Source targeted re-read building_system.gd L34–65,1893–1923; economy_v3_r1_r3.gd L598–615; workforce_system.gd L275–308; economy_system.gd L1430–1476; r24_earned_gear.gd L527–561,3990–4047; full source refs in PM.
R1/R2 raw V3: Thanh Thiet300/2min/refill4, Xich Dong250/3/6, Huyen Thiet250/3/6, Truc Cot Sa200/4/8; Linh Moc400/2/4, Thanh Truc350/3/6, Thanh Truc Moc400/3/6, Luc Van Sam300/4/8. R1 facility1/prof0/prep1; R2 raw4/2/1, selector10 conflict. f=(clamp(site,1,100)-1)/99; node capacity=batch*(6+floor(6f)); refill interval=max(1,ceil(raw/(1+.5f))). No refill by changing selector. Refinement200 raw→100 refined, work30s/2min; actual site/prof/prep matching material, Forge owns.
Field grade score s=.6*clamp(L,0,100)/100+.15*f+.1*soil+.1*tool+.05*tech; Q1 .8-.42s,Q2 .17+.23s,Q3 .027+.173s,Q4 .003+.017s; one grade per lot. 3 soil tiers, one intake8 Qi/min buffer32, two paid branches +4 each. Six special plants (Ngoc Linh Thao, Ngoc Tuy Linh Coc, Tu Kim Linh Thao, Thanh Linh Qua, Tu Van Linh Diep, Huyen Can) and six alternate medicine routes. Tool exact BOM r1 linh_moc100+thanh_thiet200; r2 forest_r02_wood100+huyen_thiet200; r3 forest_r02_wood200+huyen_thiet300+refined:huyen_thiet100; work120/150/180s,4/5/6min; Forge1/4/7, forging0/2/5, prep1/1/2. One discrete tool; existing equip only. No new tool for herbalism.
Alchemy R1 raw facility1–4/prof0,5,10,15/prep1; R2 facility4–7/prof2,7,12,17/prep1; R3 facility7–10/prof5,10,15,20/prep2; max registry/raw. Primary/aux .7/.3, catalyst excluded; expected N*(1+B), hit target 1-(.2/A)*(1-.85U), Q1 always, miss target-1. No potency/odds/cooldown changes. Gear327×6=1962, Q1–4 1308 candidates, Q5–6 654 H rare-source. R1 sword Q1 300ore+100wood; Q2 375+125+50refined; Q3 450+150+100refined+100hide; Q4 575+200+250refined+100hide+essence1 or 450refined no essence. Forge1/2/3/4, prof0/3/6/9. Exact units. Talisman340 rows, 314 enabled flag not earned; 8 profession life items with8 charges/+5% XP; valid formation precedence. Formation 10 tracks with actual site/beneficiary/paid event. Preserve all exact costs/gates and +25.
## 4. Khai khoáng — mining
Chuyên môn: Khai mạch / Thăm mạch / Tinh tuyển. Tiền đề là đường học/gợi ý, không thêm gate cho source đã có.
|ID|Nhánh|Kỹ thuật|Trạng thái|Tiền đề|Điều kiện/cấp|Công thức/hiệu ứng|Owner/công cụ|Consumer|
|---|---|---|---|---|---|---|---|---|
|KM-01|Nền|Khai Mạch|S|—|Mỏ1, nghề0, prep1|Thanh Thiết300 hoặc Xích Đồng250/mẻ; node thật|Mỏ, selector|Kho→Forge/xây dựng|
|KM-02|Nền|Định Mạch|W|01|Một mẻ giao thực|Đọc tồn node, hồi phục và BOM thiếu|Node snapshot|Chọn nguồn|
|KM-03|I|Khai Khoáng Chuyên Mạch|W|01,02|Chọn sau một giao hàng, Lv0 được|Ưu tiên loại quặng thiếu; không tăng yield|Selector|Đơn nguyên liệu|
|KM-04|I|Điều Mạch|W|03|Có mạch hồi phục và công việc khác hợp lệ|Chọn thời điểm đủ mẻ; không tăng regen|Node snapshot|Giảm chờ|
|KM-05|II|Thám Mạch|W|02|Nghề2 tham chiếu, địa điểm thật|Đọc điều kiện địa điểm; không spawn mạch|Thông tin bản đồ/site|Nguồn hợp lệ|
|KM-06|II|Khai Mạch Cao Tầng|S/H|05|R2 raw Mỏ4 nghề2 prep1, selector hiện10; mạch sâu70 HOLD|Huyền Thiết250, Trúc Cốt Sa200; không kích hoạt R4+|Mỏ hữu hạn|BOM R2|
|KM-07|III|Tuyển Khoáng|W|02|Đã giao loại quặng có refine route|Chọn exact ID, không roll phẩm|Kho|Forge|
|KM-08|III|Phối Liệu Tinh Tuyển|W|07|Đơn refine hợp lệ|Đề nghị Forge 200 raw→100 refined; không sản xuất tại Mỏ|Forge|Gear Q2–4/đất/tool|

## 5. Khai lâm — forestry
Chuyên môn: Lâm phu / Tuyển mộc / Dưỡng lâm. Tiền đề là đường học/gợi ý, không thêm gate cho source đã có.
|ID|Nhánh|Kỹ thuật|Trạng thái|Tiền đề|Điều kiện/cấp|Công thức/hiệu ứng|Owner/công cụ|Consumer|
|---|---|---|---|---|---|---|---|---|
|KL-01|Nền|Phạt Mộc|S|—|Rừng1 nghề0 prep1|Linh Mộc400 hoặc Thanh Trúc350/mẻ|Rừng, selector|Xây dựng/Forge/đan|
|KL-02|Nền|Định Lâm|W|01|Một mẻ giao thật|Đọc stock, hồi phục, loại cây, BOM|Node snapshot|Chọn nguồn|
|KL-03|I|Khai Lâm Đại Trà|W|01,02|Một giao hàng, Lv0|Ưu tiên gỗ phổ thông thiếu|Selector|Xây dựng/đan/phù|
|KL-04|I|Điều Phối Thu Hoạch|W|03|Có công việc thật|Chuyển nguồn/việc khi thiếu node, không nhân yield|Workforce|Giảm chờ|
|KL-05|II|Tuyển Mộc|W|02|Đã giao loại gỗ, có BOM|Chọn exact ID, không áp crop grade lên gỗ|Kho|Khí cụ/đất/gear|
|KL-06|II|Linh Mộc Cao Tầng|S/H|05|R2 raw Rừng4 nghề2 prep1, selector hiện10|Thanh Trúc Mộc400, Lục Văn Sam300|Rừng hữu hạn|BOM R2|
|KL-07|III|Dưỡng Lâm|W|02|Có nguồn hồi phục|Lịch dựa vào regen thật; không sinh tài nguyên|Node snapshot|Cung ứng ổn định|
|KL-08|III|Phối Mộc Tinh Luyện|W|05,07|Đơn refine hợp lệ|Forge 200 raw→100 refined, không trùng ở Rừng|Forge|Công cụ/BOM|

## 6. Linh thực — herbalism
Chuyên môn: Dược nông / Linh chủng sư / Dưỡng dược sư. Tiền đề là đường học/gợi ý, không thêm gate cho source đã có.
|ID|Nhánh|Kỹ thuật|Trạng thái|Tiền đề|Điều kiện/cấp|Công thức/hiệu ứng|Owner/công cụ|Consumer|
|---|---|---|---|---|---|---|---|---|
|LT-01|Nền|Thường Canh|S|—|Điền1 nghề0 prep1, giống/care/Qi|8 plot, sow→grow→harvest|Plot|Đan phương|
|LT-02|Nền|Ươm Chủng|S|01|Plot/seed plan,100 nguyên liệu đủ điều kiện|100→1 seed;60s/6min; reserve/transfer|Seed authority|Vòng trồng kế tiếp|
|LT-03|I|Thúc Sinh|S|01|Setter mở, gate cây giữ nguyên|growth×.9, Qi×1.25; ceil thật|Plot technique|Đan cần sớm|
|LT-04|I|Phong Thu|S|03|Đủ Qi/care, không khóa kỹ thuật hiện có|yield×1.1, Qi/care×1.25|Plot|Sản lượng hữu dụng|
|LT-05|II|Dị Biến|S|02|Setter mở; mutation admission riêng|growth×1.25, yield×.8; nghiên cứu biến dị|Plot|Mẫu quý|
|LT-06|II|Linh Chủng Truyền Thừa|S|05|Base gate+4, nghề base+10, prep base; sample/seed thật|3 biến dị, một lot chuyển đổi; không free output|Plot/seed|6 BOM thay thế|
|LT-07|III|Dưỡng Linh|S|01|Setter mở, soil/tool gate riêng|growth×1.1, .05 grade score; soil/tool score hiện hữu|Tool r1–3/đất1–3|Q2–4|
|LT-08|III|Dưỡng Căn Lâu Năm|S|02,07|Thanh Linh Quả site≥4 nghề5 prep1; Tử Vân Linh Diệp ≥10/10/1; Huyền Căn ≥10/15/2, max base gate|Perennial v2, cap harvest/rejuvenation đúng source|Plot/seed/Qi|BOM đặc biệt|

## 7. Luyện đan — alchemy
Chuyên môn: Dược sư / Tu luyện đan sư / Đột phá đan sư. Tiền đề là đường học/gợi ý, không thêm gate cho source đã có.
|ID|Nhánh|Kỹ thuật|Trạng thái|Tiền đề|Điều kiện/cấp|Công thức/hiệu ứng|Owner/công cụ|Consumer|
|---|---|---|---|---|---|---|---|---|
|LD-01|Nền|Nhận Đan Phương|S|—|Registry/recipe/worker/facility hợp lệ|Chọn recipe exact BOM, Q1 conserve|Đan phòng|Nhu cầu thực|
|LD-02|Nền|Phối Dược|S|01|Gate công thức, premium do người chơi chọn|Primary/aux70/30, catalyst riêng; không cấp grade|Kho/grade_profile|Q1–4|
|LD-03|I|Hồi Xuân|S|01|R1 Q1 raw phòng1 nghề0 prep1; max registry|Herb300+wood50→30|Đan phòng|HP|
|LD-04|I|Dược Phẩm Chuyên Tinh|S/W|02,03|Q2–4 gate thực; không khóa Q1|Premium grade mix, ưu tiên heal need|Đan phòng|Hồi phục|
|LD-05|II|Tụ Khí Luyện Đan|S|01|R1 Q1 raw1/0/1; max registry|Herb400+grain200+wood50→20|Đan phòng|Tu Vi|
|LD-06|II|Luyện Thể Đan Pháp|S|02,05|R1 Q1 raw1/0/1; consumer thật|Grain400+herb100+ore100+wood50→20|Đan phòng|Luyện Thể|
|LD-07|III|Đột Phá Đan Pháp|S|01|R1 Q1 raw1/0/1; manual breakthrough|Herb500+grain200+wood100→3|Đan phòng|Chuẩn bị đột phá|
|LD-08|III|Cải Phương|S|02,07|Một trong 6 alternate routes thật, recipe gốc đủ gate|Chỉ BOM thay thế đã khai báo, không đổi potency|Đan phòng/Linh thực|Đan đặc biệt|

## 8. Luyện khí — forging
Chuyên môn: Binh khí sư / Hộ giáp sư / Khí cụ sư. Tiền đề là đường học/gợi ý, không thêm gate cho source đã có.
|ID|Nhánh|Kỹ thuật|Trạng thái|Tiền đề|Điều kiện/cấp|Công thức/hiệu ứng|Owner/công cụ|Consumer|
|---|---|---|---|---|---|---|---|---|
|LK-01|Nền|Nghiên Cứu Khí Phổ|S|—|Forge/blueprint/worker; V3 prep max(1,R-1)|Research→learn cá nhân, không copy|Forge queue|Công thức|
|LK-02|Nền|Chế Khí Cơ Sở|S|01|Q1 exact gate/learned|Craft actual item ID; no auto weapon equip|Forge|Gear|
|LK-03|I|Chú Binh|S/W|02|Weapon template, grade gate, consumer|Family phù hợp; Q1–4, Q5–6 H|Forge|Manual lawful issue|
|LK-04|I|Luyện Binh Chuyên Sâu|S|03|Enhance/reroll/refine/promote đủ gate|Giữ +25, không reroll free|Forge|Vũ khí thật|
|LK-05|II|Chú Giáp|S/W|02|Slot/grade/recipe đúng|Hộ giáp/phòng cụ/set hợp lệ|Forge|Defense|
|LK-06|II|Dưỡng Khí Truyền Công|S/H|05|Transfer/storage guard; chân văn Forge100 nghề100 max-grade H nếu chưa earned|Transfer/recovery/rare inscription có điều kiện|Forge|Bảo toàn đầu tư|
|LK-07|III|Tinh Luyện Vật Liệu|S|01|Matching material gate; không thêm learn gate|200 raw→100 refined,30s/2min|Forge material route|Q2–4/đất/tool|
|LK-08|III|Chế Khí Cụ|S|07|Tool r1/2/3 Forge1/4/7 nghề0/2/5 prep1/1/2|3 recipe exact, mỗi mẻ 1 discrete tool|Forge→tool slot|Linh thực|

## 9. Giao thương — logistics
Chuyên môn: Thương nhân / Giám định sư / Hành thương. Tiền đề là đường học/gợi ý, không thêm gate cho source đã có.
|ID|Nhánh|Kỹ thuật|Trạng thái|Tiền đề|Điều kiện/cấp|Công thức/hiệu ứng|Owner/công cụ|Consumer|
|---|---|---|---|---|---|---|---|---|
|GT-01|Nền|Thương Nghiệp|P|—|Lv0, personal eligibility; fallback giữ nguyên|Đọc 2 kênh, giá/net/minimum; không đổi giá|Hall/EconomySystem|Người bán|
|GT-02|Nền|Ký Thác|P|01|Lv0, consent, đúng owner/id/qty|Tiếp nhận nhu cầu và bảo vệ hàng; reserve chưa có|Không kho thứ hai|Bán hộ|
|GT-03|I|Quản Thương|P|01,02|Một giao dịch thật; Lv0|Ưu tiên nhu cầu, group read-plan không gộp owner|Ledger view|Yêu cầu bán/mua|
|GT-04|I|Nghị Giá|P/H|03|Lv5 đề xuất + giao dịch thực; có offer thật|So sánh net/ETA; buyer-backed premium H|Quote owner|Chọn nội/ngoại|
|GT-05|II|Giám Bảo|P|01|Lv1 đề xuất + giao dịch thật|Đọc true grade/owner/lock/eligibility; không reroll|Registry/quote|Giữ hay bán|
|GT-06|II|Tầm Thương|P|05|Lv2 đề xuất, nguồn mua thực|Tìm stock thật, shortage/need, không tạo stock|NPC/Warehouse|Thu mua|
|GT-07|III|Thương Vận|S/W|01|R7 native role/slot/worker/cargo/quota|12s workload,1 tick, .2 base XP; no speed claim|Hall dispatch|Bán dư kho|
|GT-08|III|Thương Ước|P/H|06,07|Lv10 đề xuất + giao hàng thật + funded source|Hợp đồng thực; rare/regional H nếu thiếu route|Dispatch/buyer|Giao hàng|

## 10. Phù lục — talisman
Chuyên môn: Hộ phù / Chiến phù / Sinh hoạt phù. Tiền đề là đường học/gợi ý, không thêm gate cho source đã có.
|ID|Nhánh|Kỹ thuật|Trạng thái|Tiền đề|Điều kiện/cấp|Công thức/hiệu ứng|Owner/công cụ|Consumer|
|---|---|---|---|---|---|---|---|---|
|PL-01|Nền|Nghiên Phù Phổ|S|—|Enabled recipe/facility/paid research/learn|Nghiên cứu/học recipe thật|Shared Forge|Kiến thức|
|PL-02|Nền|Chế Phù Khai Quang|S|01|Craft/attune tách riêng; owner slot|Chế/attune, không cấp charge trước khi hoàn tất|Shared Forge|Phù đúng chủ|
|PL-03|I|Hộ Thân Phù Pháp|S|02|R1 facility1, linh_moc1+thanh_thiet1,10/32min|1 charge, HP≤40% + valid hit; damage×.8|Actual item|PvE ward|
|PL-04|I|Hồi Xuân Phù Pháp|S/H|02|R1 facility20 + exact trigger|Hồi phục theo consumer, không giả earned|Actual item|Recovery|
|PL-05|II|Hỏa Vân Phù Pháp|S/H|02|R1 facility20 recipe/consumer|6 charge, ICD20 theo row; Combat RESET|Actual item|Trigger thật|
|PL-06|II|Chuyên Phù Chiến Đấu|S/H|05|Exact recipe/slot/trigger, R4+ H|12 dòng catalogue; chỉ effect đã nối|Shared Forge|Combat existing|
|PL-07|III|Tụ Linh Phù Pháp|S|02|Tụ Linh R1 facility1; Luyện Thể Phù theo recipe|Sustained training channel|Attuned item|Tu Vi/Body|
|PL-08|III|Bách Nghệ Phù Pháp|S|02,07|8 life recipes R1 facility1 + actual paid event|8 charge/+5% XP; formation first|Phù đúng nghề|XP, không yield|

## 11. Trận pháp — formation
Chuyên môn: Tụ linh / Sản xuất / Hộ trận. Tiền đề là đường học/gợi ý, không thêm gate cho source đã có.
|ID|Nhánh|Kỹ thuật|Trạng thái|Tiền đề|Điều kiện/cấp|Công thức/hiệu ứng|Owner/công cụ|Consumer|
|---|---|---|---|---|---|---|---|---|
|TP-01|Nền|Trận Đồ|S/W|—|Learned tmb.skill.formation.tu_linh_tran.active_01.human|Đọc site/beneficiary/chi phí thật|Skill/Forge|Setup gate|
|TP-02|Nền|Bố Trận|S|01|Provider free, funded, valid site|3 linh_moc+3 yeu_dan legacy, fee24 LT,12min,term7d|Shared Forge|Installation receipt|
|TP-03|I|Tụ Linh Trận|S|02|Hall active + beneficiary|Local +5% cultivation XP|Actual site|Tu Vi|
|TP-04|I|Luyện Thể Trận|S|02|Body site active + beneficiary|Local +5% body XP|Actual site|Luyện Thể|
|TP-05|II|Sản Xuất Trận|S|02|Mine/Forest/Field/Alchemy + valid beneficiary|+5% eligible profession XP, no yield/Qi|Actual site|Paid jobs|
|TP-06|II|Bách Nghệ Trận|S|02,05|Hall logistics/Forge forging,talisman,formation + event|+5% eligible XP; no stacking|Actual site|Dispatch/Forge|
|TP-07|III|Hộ Trận Điều Phối|W/H|02|Actual regional escort skill/consumer|Existing conditional escort; no global buff|Existing authority|Expedition|
|TP-08|III|Duy Trì Trận Cơ|W|02|Actual term/use/beneficiary/reserve|Review renew when funded useful; no new job|Installation record|Avoid idle array|

## 12. Tools and recipe scope
|Role|Actual support|Candidate tool (H unless stated)|Owner / consumer|
|---|---|---|---|
|Mining|Existing paid profession gear channels, Khai Sơn Phù, node selector|Cuốc/compass; read-only survey first|Forge; actual speed/info only, no source buff|
|Forestry|Paid gear channels, Phạt Mộc Phù|Rìu/wood selection tool|Forge; actual wood BOM, no crop grade|
|Herbalism|3 physical tools and exact recipes above; Linh Nông Phù|None new|Forge→existing field tool slot|
|Alchemy|Recipe/facility/grade channels, Đan Hỏa Phù|Furnace accessory/balance|Actual authored effect only, no second quality roll|
|Forging|Existing gear effects/refinery/tool orders, Luyện Khí Phù|Inspection tool H, no second refinery|Forge queue/actual user|
|Commerce|R7 dispatch, Vận Chuyển Phù logistics binding|Ledger/quote display first, physical appraisal/cargo H|Economy/actual capacity|
|Talisman|Research/learn/attune and Minh Văn Phù|Brush/ink H|Shared Forge; no new paper/ink BOM|
|Formation|Learned skill/site/receipt and Trận Học Phù|Array diagram display; compass item H|Shared Forge/site|
No invented tool prices, grades, materials or numerical recipes for proposed tools; require exact BOM/effect/owner/consumer and separate approval. Actual physical recipes and all 48 medicine rows remain source/PM authority.

## 13. Giao thương service and skill contract
Retain logistics/logistics_talent IDs, native combat support role, dispatch IDs, Vận Chuyển Phù; display alias as later approved. Disciple is owner, merchant service provider, sect or actual NPC counterparty. Existing auto_personal_trade directly sells eligible owned goods on return; internal budget r24_available_cash/4, buyback at max(1,floor(.7*p)), external tax/quota/per-sale caps. Existing R7 only sect cargo, one Hall slot, 12s workload one tick, XP on delivery; cannot use sect cargo as personal reserve. Existing 25% eligible common revenue distribution != merchant commission.
P optional service prefers available assigned merchant, fallback essential/manual lawful sale preserved. User choices: sell immediately, wait for eligible quote, keep; min net, quantity, urgency and allowed channel. Actual buyback for real funded internal need vs external buyer; choose lawful channel maximizing net within deadline, then user preference/actual internal BOM then stable ID; urgent owner-approved liquidity can favor earlier completion. No valid buyer/stock/quote => no sale. Buy request from actual shortage/budget/stock, no virtual inventory; do not force purchase of sect gear. Personal goods eligibility and protected stock/locked/invested equipment/gate cores respected.
Conceptual request (NOT Save schema): owner, exact id/grade/qty, min net, urgency/deadline, allowed channel, consent, request ID. Preflight existing quote/owner/available/funds/quota; eligible free worker one job/actual site; reserve exact goods and authorized funds/slot only through approved future owning transaction; freeze work/quote; revalidate; settle existing receipt once, owner proceeds and lawful worker XP/wage, release. Personal reservation/service API, atomic interplay with auto_personal_trade and compensation consumer not yet implemented, separate approval before code. No new durable queue, warehouse, wallet, price, fee or wage basis. Same owner/item group within actual caps only; no merge owners or quota. Stale quote/cancel/return, replay and wage-only inconsistent recovery by owning transaction; no duplicated auto path. Preserve in-flight terms. Mị Lực bounded social only if buyer-backed negotiation separately approved, Cơ Duyên authored rare offer only, talent XP only. Lv0 ordinary/first operation; Lv1 proposed appraisal, Lv2 procurement, Lv5 compare multiple actual offers, Lv10 funded contract coordination only if actual route. Existing quote/stock/basic fallback not gated. Fixed 1tick dispatch not faster by level; future active service time only after design approval. No % price bonus or reward per click. Example 5 units quote10: internal35 if funded; outside gross50 tax30%=15 net35. Min36 rejects both; quota2 not sell5; owner-approved partial internal shortage3 then reevaluate. Illustrative existing quote math, not tuning. Future acceptance cases owner mismatch, protected item, no buyer/quota, low wallet, no merchant, busy, cancel/reload/concurrent auto, exact receipt, no duplicate XP. No tests now.

## 14. PM-G01–08 disposition
|Gap|Recommended design treatment|Remaining condition|
|---|---|---|
|G01 selector10 vs raw4|Show effective max10 now. Recommend narrow V3 selector alignment to4 only after explicit owner confirmation of authority; legacy10 remains.|No patch, final 4/10 owner choice, R2 not accepted.|
|G02 speed|Generic speed unchanged; resource/forge min1 ceil(base/clamp(S,.25,2.1)); field active speed min(2.1,(1+.8*clamp(L,0,100)/100)*(1+tool bonus [0,.10,.18,.25])), passive unchanged. Show actual ETA.|No unification or tuning; document route difference.|
|G03 mentor|Use currently legal research/learn/practice; V3 blocked paths HOLD.|Future two workers, real occupied slots/funded quote, no XP copy; separate approval.|
|G04 catalogue|Distinguish registered/eligible/earned; Q5/6 H; exact source gate plus actual receipt.|No rollout or new QA, Q02 parked.|
|G05 merchant bypass|Optional assigned service + legal fallback; source direct sale unchanged.|Reserve/receipt/XP/wage design prerequisite; no premium/fee.|
|G06 shared Forge|One station queue and current authority; show impact of weapon/tool/phu/array competing slots, protect BOM, actual priority.|No parallel writer or change admitted jobs.|
|G07 consumer|Actual paid site event, formation first, otherwise attuned Phu one charge; no stack. No field Qi reduction or new commerce consumer by rename.|New service XP consumer must be separately approved; Combat RESET.|
|G08 rounding|Show actual whole ticks and authored factors; if 1 growth tick×.9→ceil1 no saved minute. No compensation via yield/free XP.|No subminute scheduler, later separate clock authority.|
Eight design dispositions, not eight implemented fixes. Final G01 choice, future harmonization G02, mentor/commerce implementation open.
## 15. Owner decision and sequence
ST-01 B 64 capability nodes/24 selectable directions, not new combat-like skill system; ST-02 B effective gate10 now, conditional scoped V3 alignment4 after owner choice (A keep10, C blanket change rejected); ST-03 B preserve route curves/tick rounding; ST-04 B reuse actual recipes/tools, new physical tools H; ST-05 B optional merchant service/fallback, no economy changes (A rename only, C mandatory gate rejected); ST-06 B preserve shared Forge and nonstacked valid Phu/formation; ST-07 B mentor/HOLD/earned boundaries. All proposals pending owner decision, no LOCK change. Later separately authorized sequence: read-only capability/profile blockers; G01 exact authority choice; commerce reservation/receipt/service specification before code; other role guidance only after meaningful consumer; Q02 earned acceptance only if separately reopened. No new implementation queue. Limitations: design nodes only; exact recipes from existing registry not every item copied; proposed physical tools without BOM stay H, no human/runtime validation or local Harness CLI, merchant new service persistence and funding unspecified by design boundary. Decisions made by consultant include node names/grouping/early merchant milestone proposals and conditional gate resolution. No code/game data/Save/CI/main change.
