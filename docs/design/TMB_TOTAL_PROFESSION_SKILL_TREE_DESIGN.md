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


## 16. TOTAL PROFESSION CONTENT & GAMEPLAY CLOSURE — Bách nghệ V4 (19 Dec 2026 ICT)
Owner selects A to complete content depth and inspect actual source, not blanket activation. Extends §§1–15 and PM; retains every existing ID, recipe, learning gate and receipt. Design closure candidate, NOT owner acceptance of each new rule. Read pin 1ad3c93821198510a8890d14c69e6acad36d13e7; write base 2a463c283d25c2a5d990cfef78a54757cd3c7afe, compare one VFX-only commit. Existing Harness connector route AGENTS, START, index professions, Q02, decisions, master, Product Contract, project director, gameplay closure, Godot evidence. No new skill registry or queue. No native play/CI. 
### 16.1 Design principle: occupations are different games
Player sets a goal and delegates priorities; workers perform actual eligible jobs. Each occupation has a distinct scarce constraint, decision, output, and next consumer; no identical eight XP bars plus generic speed upgrades. Capabilities are discovery/choice, not 64 buttons or new skill points. Preserve one active job, physical occupation, protected stock, paid time, released passive field growth, and frozen admitted terms. 
|Occupation|Distinct loop and scarce constraint|Three playable decisions (proposed policy unless source already supports)|Failure and useful outcome|
|---|---|---|---|
|Khai khoáng|Survey existing vein → select → extract → deliver → refinery demand; finite node/time|Common ore for construction vs alloy/BOM; defer depleted source vs another lawful job; sell only free surplus vs reserve for refined input|Insufficient node/realm/selector/stock blocks; useful exact ore delivered to actual order|
|Khai lâm|Select existing wood → schedule cut around regeneration → deliver → construction/tool demand; finite stand|Lâm phu meets bulk order; Tuyển mộc matches recipe ID rather than rolling grade; Dưỡng lâm schedules genuine recovery and switches idle labor|No magical regrowth; fewer empty cycles, actual wood used|
|Linh thực|Seed → care/Qi → passive growth → harvest → seed/medicine; eight plots/shared Qi|Thúc Sinh when medicine is urgent; Phong Thu when stock/plot constraint dominates; Dưỡng Linh or Dị Biến when actual quality or alternate recipe needed|No seed/Qi/worker blocks; realized ticks, 100-unit grade lot, usable batch; perennial occupies plot|
|Luyện đan|Demand → select formula and paid target grade → allocate herb/catalyst → brew → actual consumption; scarce premium herbs|Healer maintains recovery cover; cultivation specialist balances Tu Vi/Body; breakthrough specialist prepares only actual upcoming lawful attempt|No free batch when input missing; low grade or unused output visible; no autonomous major breakthrough|
|Luyện khí|Research→learn→reserve exact BOM→forge/refine→issue/use; competing Forge slot and rare input|Weapon vs armor vs tool/refine; craft new vs improve existing under +25; Q4 alternate without essence vs retain refined materials|Unknown recipe/grade/owner/slot blocks; item ID linked to actual equipped beneficiary or tool|
|Giao thương|Real shortage/owner goods→quote→choose lawful channel→settle; stock/funds/quota and occupied worker|Quick funded sale vs wait for real offer; internal shortage vs NPC; appraisal by exact ID/grade and retention policy|No buyer/funds/quota/consent = no sale; owner net and real inventory receipt, not fictitious margin|
|Phù lục|Research→learn→craft→attune→valid trigger→replace if needed; limited charges/Forge|Ward against actual eligible hit vs medicine; life charm only if paid useful work/training; hold scarce Forge for more valuable demand|No trigger = no charge benefit; report actual use, no combat RESET additions|
|Trận pháp|Learn provider skill→funded install→valid site/beneficiary→actual use→renew or expire; scarce setup resources and provider|Tụ linh vs Body; prioritize busiest legitimate production site; renew only if useful, escort only existing authorized route|Site/term/beneficiary invalid = no effect; no global aura, no duplicate Phù bonus|

### 16.2 Learning and transmission content
Three learning layers for each of the eight professions: (1) ordinary practice uses current native gates, no new prerequisite; (2) specialized knowledge references actual operation and recipe/technique/site, retaining native research/learn for forge and talisman; (3) transmission is a future policy for a paid qualified teacher and eligible learner at a valid site, not an item/skill grant. Manual/collection cards are read-only references, not newly dropped items or duplicated knowledge storage. Teacher qualification must prove the exact recipe/technique and lawful capacity, not merely high XP. If existing route is blocked, show it rather than substituting a legacy method.
|Role|Practice evidence|Specialist curriculum|Transmission target / boundary|
|---|---|---|---|
|KM|First actual ore delivery|Compare two eligible veins; choose refined BOM need|Survey and stock selection; V3 mentor HOLD|
|KL|First actual wood delivery|Two eligible wood IDs; scheduling around actual refill|Wood selection and recovery planning; V3 mentor HOLD|
|LT|First actual crop harvest|Seed nursery, technique choice, soil/tool, mutant/perennial pathway|Teach correct crop procedure using existing eligible learning only; exact V3 mentor not proven|
|LD|First paid medicine batch|Four recipe families, premium/catalyst allocation and six exact substitutes|Learned recipe and qualified teacher; V3 mentor HOLD|
|LK|Actual learned blueprint and paid craft|Refine, weapon/armor/tool, enhancement/transfer rules|Exact blueprint learned by learner; V3 mentor HOLD|
|GT|Actual eligible return sale or dispatch|Quote, appraisal, legal buyer and cargo; no grade reroll|Existing dispatch practice only; merchant service teaching HOLD|
|PL|Actual learned recipe and attuned item|Charge trigger, life benefit, selected supported combat use|Existing paid research/learn; mentor exact route unproven|
|TP|Actual learned provider skill and valid installation|Site mapping, beneficiary, term, nonstacking|Existing learned skill plus funded placement; mentor exact route unproven|
Learning does not grant XP for viewing a card, discovery, travel, copying or clicking. Real learning/profession XP comes from the existing authorized event, never both teaching and practice twice. No new master ranks, currencies, books, roll odds or skill gate until separately approved.

### 16.3 Tool content and recipes: no duplicated catalogue
|Role|Tool action or information that matters|Current executable authority / next design|
|---|---|---|
|KM|Pick for active extraction, survey for stock/refill; no extra yield|Existing equipment channels and Khai Sơn Phù; proposed pick/survey item H; no BOM until distinct benefit verified|
|KL|Axe for work, wood selection guide; no new regrowth|Existing equipment channels and Phạt Mộc Phù; physical candidates H|
|LT|Three real Linh Nông tools, soil and Qi branches|§3 exact three BOMs; forge craft then equip real item, no free unlock or second grade roll|
|LD|Furnace/recipe ledger displays exact catalyst and paid grade|48 native rows PM appendix B; accessories H, preserve quality/purity formula|
|LK|Forge/refinery plus blueprint and item inspection|327 templates ×6 grades; refine and tools as above, no separate artisan inventory; Q5/6 H|
|GT|Trade ledger shows owner, quote, net, quota, ETA|Current dispatch and direct sales; proposed merchant queue/service H until explicit reservation and compensation approval|
|PL|Recipe/charge viewer before choosing craft or attune|340 rows, 314 enabled flags not earned; brushes/ink H, no arbitrary extra ingredient|
|TP|Array diagram maps actual site, coverage and duration|10 tracks, actual paid installation, compass item H|
Recipe view derives exact ID, required/available/reserved quantity, source and consumer from existing authorities. Unknown ingredient remains red blocked; no automatic substituting names. All 48 medicine rows, 1962 gear variants, 11 raw materials and talisman catalogue already referenced in PM, no repeated authored table. Examples: R1 Q1 heal 300 herb+50 wood→30; R1 Q1 sword 300 ore+100 wood; refinery 200→100; R1 field tool 100 wood+200 ore; R1 ward 1 legacy wood+1 legacy ore, actual attune separate; formation 3 legacy wood+3 legacy essence plus 24 LT and setup. Units are intentionally distinguished: legacy bulk unit is 100 V3 units via WarehouseSystem, while discrete essence remains discrete, so do not multiply twice. No invented physical tool recipe.

### 16.4 Collection and PvE linkage — source-to-consumer map
A collection journal is proposed read-only evidence projection of discovered recipe, actual obtained material, paid craft and actual use. Stages: UNKNOWN → KNOWN (registry/learn evidence labeled separately) → EARNED (actual owner/receipt) → USED (actual downstream consumption); no fake grant/reward, no forced collect-all, no save schema or new index in this packet. Different grade/ID never collapsed into one stock. If source receipt no longer retained, show UNVERIFIED, not claim never obtained. Display separate unavailable/HOLD; no mandatory PvE for ordinary farming/crafting.
|PvE source|Native code at read pin|Downstream goal|Disposition|
|---|---|---|---|
|Trúc Thử|P0 DROP_TABLES linh_moc chance .25, thanh_linh_thao .05, amount1 legacy|Wood to forge/field tool; herb to alchemy|Conditional CODE, actual HP0 required, owner may be personal|
|Thanh Lang|tinh_lang_bi .35, yeu_dan .03, amount1 legacy|R1 Q3/Q4 gear hide; array/essence|Conditional CODE, no guaranteed drop|
|Hắc Lang|tinh_lang_bi .30, yeu_dan .08, amount1 legacy|Same legitimate consumer; hunt vs purchase|Conditional CODE|
|Thiết Bối Hùng / Bích Thủy Xà|V3 loot rows r02_hung_bi/r02_xa_lan and r02_tinh_hoa marked proposed_new_ID|R2 gear choice BOM exists in adapter|DATA/HOLD; no earned source proved by reviewed P0 code|
|Xích Diễm Báo|V3 r03.bone and r03.essence rows candidate/existing discrete description|R3 gear ingredient|DATA/conditional legacy evidence not established here; HOLD for earned claim|
|Elite/Boss rare material|654 Q5/Q6 variants contain explicit HOLD missing approved specific rare source|High-grade collection and gear|HOLD; no boss loot or stats changed|
PvE reward source pve_per_kill_reward_v1.gd L40–94,145–234,297–337: authenticated HP0, generation journal, actual drop table, registry and capacity checks, exact-once reward. Eligible P0 ordinary personal goods are credited to killer's merchant_goods in qualifying mode, otherwise actual Warehouse. No second copy. Ward/pill/gear effects only native authorized routes. Warehouse L6–21,196–269 uses bulk scale100 and remainder; verify actual consumer units instead of crediting 100 legacy units. No claim all 54 routes active; Q03 14/54 and 40 HOLD remains separate. R4+ remains HOLD; no spawn/drop change.

### 16.5 Three complete player journeys (design walkthrough; not a played Save)
J1 Self-sufficient starter: allocate mining/forestry/field to shortage; gather ordinary R1 inputs, reserve heal 300 herb/50 wood, paid batch→actual recovery; choose forge Q1 sword 300 ore/100 wood vs field tool 200 ore/100 wood; research/learn and pay real recipe, equip actual eligible beneficiary; send healthy hunters, receive authentic kill, return, retain goods or sell legally; replenish exact need. Tradeoff health cover versus tool/weapon, no mandatory hunt for Q1 sword.
J2 Hunter-artisan: obtain an actual hide through accepted loot or lawful purchase; separate personal owner from sect stock; after funded internal buyback, use exact hide for Q3 gear with refined material (gate/learn/worker/site apply). Q4 choose existing essence BOM or more refined material, not free rarity. Q5/Q6 remain blocked. If no hide, continue ordinary craft/trade, do not generate fallback drops.
J3 Specialist supply sect: prioritize field tool and nursery; choose grade-oriented crop or fast bulk based on real medicine demand and Qi; Forge time competes with equipment, life Phù and site array. Use paid eligible event to evaluate actual Phù or array benefit once, no stack; reserve production BOM before surplus export, assess real net. Tradeoff internal utility versus treasury liquidity. Merchant-assisted personal sale remains future service; current direct sale is playable conditional baseline, not a completed merchant job.
Progression: R1 first useful operation plus first meaningful specialty choice; R2 exact earned prerequisite and real material/consumer route, not mere realm label; R3 distinct demand/quality/tool decision only when lawful; R4–30 design inspiration only, no activation. No new economic thresholds or levelling coefficients.

### 16.6 Static source reconciliation and historical evidence
CODE = native conditional path found, not full playability; E = historical scoped evidence referenced in canonical Q02/checkpoint, not new runtime verification. D = design/data; H = explicit HOLD or unresolved earned route. Source blobs at read pin matched previous PM for the core workforce/building/economy/equipment. 
|Role|CODE actual functions / location|E / limitation|D/H missing|
|---|---|---|---|
|KM|building_system.gd L603,659–690,2348–2374,3307–3615; actual selector and timer|CI336 mining9 segment; CI309 bonus work; R2 earned not accepted|Survey guidance, specialization selection, tool item, 4/10 conflict, mentor|
|KL|building L719–755,2369–2374,3307–3495|CI336 forestry6 segment|Recovery planning/priority, special physical tools, R2 earned|
|LT|building L2509–2532,2596–3054,3842–3962; nursery, tool, mutation and plots|CI365 nursery, CI366 600 split 500Q1+100Q2 and Q2 sale; special crops CODE not full earned|Collection journal, learning priorities, complete special crop→actual alternate medicine journey|
|LD|building L1766–1923,2049–2338; alchemy plan and processing|CI336 alchemy2, CI309 bonus2; 48 registry rows not 48 played recipes|Specialty policy, premium actual consumption chain, mentor|
|LK|r24_earned_gear.gd L3946–4526; refinery, start_order at4272|CI364 paid refine200→100 and Q1 sword; CI336 forging0 segment not no lifetime use|Full specialty/collection, earned higher grades; Q5/6 H|
|GT|economy_system.gd L1246–1333,1430–1475,2354–2441,2675–2830|CI336 logistics8 and gross552→648; direct sale and dispatch distinct|Owner intent/reserve, merchant assignment, service wage/XP and settlement, contract H|
|PL|r24 L1232–1785,2010–2046,2187; actual craft/attune/use|CI336 talisman2; existing ward/charge evidence scoped|All variants and specialty progress not earned; no new combat effect|
|TP|r24 L746–1019; installation and actual site consumer|CI336 historical cumulative role evidence, segment formation0; three paid arrays in Q02; CI309 mine/alchemy bonus|Full site matrix, escort/new effect H, transmission|
Core blobs: building c27504cdbc510d967220eb9aa0316b1dc2bdd965; workforce 2e3f2bfde1fc372932b327f3c08d1d1c9bf0d2ee; economy 24c10b53356e80c8d62a1d4bad9965939026cedb; r24 ac2dff9f70f17bae733c0df2844df9ae4dfe1cf2; V3 adapter f5d591f67037efefc996c440cda40cff51ffab31; profession modifiers 80298327cdf84baf30b6d1c3236acbf2b6624186; Warehouse b39acb39f0dbc8c5fc85e2b8c986c8c2ea074e87; P0 reward f70f8d8d25a8e3486a0284a122e865a6d5528a0c; monster catalogue 63ae94b258b8f152a96a60c6d276121d7574a2b9; V3 loot d36daed07edaccf7c734485c482b457d4aa6d790; gear 0294af675a4f8b89b666b8a1dc18e2c5f7271204. Historical runs are cited from canonical documents; not downloaded/rerun here.

### 16.7 Design disposition / owner decisions before implementation
PC01 retain source-aware profession identity, eight careers/24 directions/64 capability nodes; PC02 read-only discovery and teaching cards before any paid mentor code; PC03 use current tool recipes, other physical tools H; PC04 keep exact BOM and native gates; PC05 journal read-only evidence, no rewards; PC06 preserve current PvE and ownership, block unproven R2/R3/rare sources; PC07 Giao thương optional funded service/fallback, not mandatory/commission; PC08 use actual player decisions and existing site/worker/receipt authority. These are recommended dispositions, not additional canonical LOCK decisions. 
Priority implementation proposal after owner selects separately: read-only profile/actual blocker/consumer preview across eight roles using current UI (no 64-card wall); resolve G01 4/10 explicitly; design merchant transaction reservation before code; review exact missing source and mentor route only when Q02/Q03 separately authorized; evaluate actual single-save gameplay, without creating a QA queue or reopening economy now. Existing PM-G01–08 remain tracked in §14. 
Status: CONTENT DESIGN EXPANDED + STATIC SOURCE AUDIT, eight occupations PARTIAL; not a gameplay closure PASS. No additional source, recipe registry, Save, economy, combat, asset, CI, main or checkpoint/queue change. Consultant chose curriculum and collection states, three walkthroughs and recommendation sequence; owner has not approved each mechanic. Limitations: targeted source/consumer reads and registry samples, not all code helpers or 1962/340 row-by-row semantic review; no proof of entire UI/live runtime, no local router execution. 


## 17. TOTAL PROFESSION SIGNATURE MECHANICS — Bách Nghệ V5 (19 Dec 2026 ICT)
Owner selects signature design A, inherit 516a0b39 and current HEAD 9cebc21695076cb22c3e10fc1dd0dc477345ad42. Read source at 516a0b39; compared intervening commits (.github/workflows/pve-pxt06-r1-art.yml, docs/operations/luna/checkpoint/pve.md, tools/art/original_world_factory/pve_pxt06_bwf03.py), no profession source/data/design conflict. Existing Intelligent Harness connector route AGENTS, START, GAMEPLAY_INDEX professions, CURRENT_CHECKPOINT/Q02, NEXT_CHAT_HANDOFF, Product Contract, decisions EC-CON/GPR, project-director/gameplay-closure, PM/V4. No local CLI/Godot. Source blobs building c27504cdbc510d967220eb9aa0316b1dc2bdd965, economy 24c10b53356e80c8d62a1d4bad9965939026cedb, r24 ac2dff9f70f17bae733c0df2844df9ae4dfe1cf2, V3 adapter f5d591f67037efefc996c440cda40cff51ffab31. DESIGN ONLY. Preserve D06/D08/D16, +25, ECONOMY FREEZE, Save v5, Q02 earned pause, P1a LOCK/P1b HOLD, R4+ HOLD, Combat RESET, native behavior. No new registry, queue or runtime node.

### 17.1 Signature quality and deduplication
A useful technique changes the action, input, scheduling decision, eligible target or downstream use with opportunity cost. Read-only cards are not skills with XP; passive policy is not an extra multiplier; a trigger requires existing authorized consumer. Shared engines are allowed; do not invent artificial differences between mining/forestry. 64 retained IDs and 24 directions are references, NOT 64 new runtime skills. Type A=active action/order selection, P=passive decision policy, T=existing conditional trigger, I=information. Status S=conditional code, W=guidance proposal, P=new policy/service proposal, H=held/unproven. A/W is navigation/decision, not a second job. Primary type counts: {"A":35,"I":12,"P":8,"T":9}. Titles below refine §§4–11 for owner review, not native data renaming or new LOCK.
Deduplicate at mechanism level: KM02/KM05/KL02 one snapshot viewer; KM03/KL03 one shortage planner; KM04/KL04/KL07 one scheduling policy with presets; KM07/KL05 exact-ID BOM viewer; KM08/KL08 navigate LK07 refine; LK02/03/05 same craft handler; LD02/04 same quality/stock authority; GT01/04/05 quote/eligibility viewer; PL01/06 recipe filter; TP03–06 same installation/benefit engine with different target tracks. No duplicate XP, job, bonus or newly persisted preference. Ordinary actions never acquire new prerequisite from a design card. Native numerical effects retained where real; no copied speed/yield modifiers.
### 17.2 All 64 node dispositions
|ID|Revised display label|Type/status|Decision/trigger|Authority/cost/guard|Observable outcome|
|---|---|---|---|---|---|
|KM-01|Khai Mạch|A/S|Chọn mạch đủ mẻ, nhận extraction thật|Thanh Thiết300/2m hoặc Xích Đồng250/3m; finite node|Receipt quặng đúng ID|
|KM-02|Định Mạch|I/W|Đọc tồn và tick refill, số mẻ còn đủ|Chung viewer KM05/KL02; không job|Biết khi nào nguồn đủ|
|KM-03|Khai Mạch Theo Đơn|P/W|Ưu tiên loại quặng thiếu trong đơn Forge/xây dựng thực|Không tạo queue; chỉ việc chưa nhận|Đáp ứng BOM thay vì tích kho|
|KM-04|Luân Mạch|P/P|Nguồn cạn: chọn việc khác hợp lệ hoặc chờ refill thật|Không đổi job đã nhận hay regen; auto cần duyệt|Đánh đổi thời gian chờ và tiến độ đơn chính|
|KM-05|Thám Mạch|I/W|Xem nguồn thực và gate tiếp cận|Chung KM02; không spawn/roll vein|Biết nguồn chưa mở, không nhận loot|
|KM-06|Khai Mạch Cao Tầng|A/S/H|Chọn Huyền Thiết/Trúc Cốt Sa|250/200 units; effective selector10; mạch sâu70/R4+ H|Quặng R2 chỉ khi đủ gate|
|KM-07|Tinh Tuyển Theo Mẻ|I/W|Xem nhu cầu raw/refined, exact ID cần giữ|Không roll grade quặng; chung BOM viewer KL05|Bảo toàn input|
|KM-08|Giao Quặng Tinh Luyện|A/W|Mở đúng đơn Forge khi thiếu refined|200→100; LK07 sở hữu job/XP|Receipt refined thật, không khai thác hai lần|
|KL-01|Phạt Mộc|A/S|Chọn cây hợp lệ và khai thác|Linh Mộc400/2m hoặc Thanh Trúc350/3m; finite node|Gỗ vào kho|
|KL-02|Định Lâm|I/W|Đọc trữ lượng và refill thật|Chung KM02, không tuổi cây giả|Biết mẻ khả dụng|
|KL-03|Lâm Phu Cung Ứng|P/W|Ưu tiên gỗ cho công trình, đan, phù theo BOM|Chung shortage planner KM03; reserve hiện hữu|Phân bổ gỗ cho nhu cầu cạnh tranh|
|KL-04|Điều Phối Thu Hoạch|P/W|Chọn nguồn/việc khác nếu thiếu mẻ|Chung KM04/KL07; không tăng regen|Giảm idle|
|KL-05|Tuyển Mộc Theo Công Dụng|I/W|Đối chiếu gỗ đúng ID cho công cụ, phù, gear|Chung KM07; không grade gỗ hoặc thay tùy ý|Không tích sai loại|
|KL-06|Linh Mộc Cao Tầng|A/S/H|Chọn Thanh Trúc Mộc/Lục Văn Sam|400/300 units, effective selector10; R2 chưa accepted|Đúng vật liệu R2 khi hợp lệ|
|KL-07|Dưỡng Lâm Luân Phiên|P/P|Giữ nguồn cho nhu cầu sắp tới vs khai thác ngay|Preset KL04, không cộng regen/yield, không khóa ordinary action|Lịch cung ứng phù hợp refill thật|
|KL-08|Giao Mộc Tinh Luyện|A/W|Mở đơn refine gỗ thật từ BOM thiếu|200→100; LK07 cùng handler|Refined wood có receipt Forge|
|LT-01|Thường Canh|A/S|Gieo→chăm→thu hoạch, chọn cây theo nhu cầu|8 plot, seed/care/Qi, passive release|Grade lot thực vào kho|
|LT-02|Ươm Chủng|A/S|Đổi nguyên liệu hôm nay lấy giống cho vụ sau|100→1 seed,60s/6m, reserve/transfer|Vòng sản xuất có giống|
|LT-03|Thúc Sinh|A/S|Chọn nhanh khi cần đan sớm|Growth×.9, Qi×1.25; ceil thật|Đổi Qi lấy thời gian nếu tick giảm|
|LT-04|Phong Thu|A/S|Chọn tăng thu khi plot thiếu|Yield×1.1, Qi/care×1.25, lot rounding|Đổi input lấy mẻ hữu dụng|
|LT-05|Dị Biến|A/S|Thử biến dị có consumer|Growth×1.25, yield×.8; admission riêng|Một lot chuyển đổi, không thêm lot|
|LT-06|Linh Chủng Truyền Thừa|A/S|Nghiên cứu/nhân giống mẫu thật, trồng lại|Base gate+4/prof+10, seed/sample|Nguồn đặc biệt phục vụ đan|
|LT-07|Dưỡng Linh|A/S|Ưu tiên phẩm chất, soil/tool đúng|Growth×1.1, .05 grade score|Đổi thời gian lấy phân bố grade, không bảo đảm Q4|
|LT-08|Dưỡng Căn Lâu Năm|A/S|Dành plot cho cây dài ngày có nhu cầu|3 species, plan v2, cap/rejuvenation thật|Đánh đổi plot occupancy|
|LD-01|Nhận Đan Phương|I/S|Xem formula/gate/consumer trước khi chọn|Max registry/raw gate; no new learning gate|Tránh chế sai|
|LD-02|Phối Dược|A/S|Q1 conserve vs premium allocation|70/30, catalyst tách, native grade roll|Đổi herb quý lấy grade/yield hữu ích|
|LD-03|Hồi Xuân|A/S|Chế heal theo nhu cầu recovery|R1Q1 herb300+wood50→30|HP consumer, không sửa 80%/5s|
|LD-04|Dược Phẩm Chuyên Tinh|P/W|Chỉ đề nghị Q cao khi có mục đích heal|Cùng LD02/03; no odds bonus|Tránh dùng phí premium|
|LD-05|Tụ Khí Luyện Đan|A/S|Chọn Tu Vi recipe theo người đủ điều kiện|R1Q1 herb400+grain200+wood50→20|Giữ satiety/consumer|
|LD-06|Luyện Thể Đan Pháp|A/S|Body recipe cạnh tranh ore với Forge|R1Q1 grain400+herb100+ore100+wood50→20|Nhu cầu Body thật|
|LD-07|Đột Phá Đan Pháp|A/S|Chuẩn bị manual gate thực|R1Q1 herb500+grain200+wood100→3|Không auto attempt/đổi odds|
|LD-08|Cải Phương|A/S|Chọn một trong sáu alternate BOM thật|Thay100 base bằng100 special, catalyst theo row|Đổi công trồng quý lấy vật liệu khác|
|LK-01|Nghiên Cứu Khí Phổ|A/S|Research rồi học đúng template cá nhân|Paid native order; no copy|Kiến thức không phải item|
|LK-02|Chế Khí Cơ Sở|A/S|Chọn exact template/grade, craft|Q1 native gates/BOM|Actual item ID, issue riêng|
|LK-03|Chú Binh|A/S|Chọn weapon family cho beneficiary thật|Cùng LK02 handler; Q5/6 H|Không auto equip|
|LK-04|Luyện Binh Chuyên Sâu|A/S|So craft mới với enhance/reroll/refine/promote|Native fees/input, +25|Đầu tư item đang dùng|
|LK-05|Chú Giáp|A/S|Chọn armor slot/set theo role|Cùng LK02, không new set effect|Đánh đổi weapon vs armor|
|LK-06|Dưỡng Khí Truyền Công|A/S/H|Transfer/recovery hợp lệ khi đổi đồ|Owner/lock; chân văn max-grade Forge100/prof100 H nếu chưa earned|Không copy enhancement|
|LK-07|Tinh Luyện Vật Liệu|A/S|Nhận nhu cầu refined thật|200→100,30s/2m, shared Forge|Một receipt và XP|
|LK-08|Chế Khí Cụ|A/S|Chọn tool cho field worker cụ thể|3 native BOM/output1/equip riêng|Đầu tư sản xuất vs combat|
|GT-01|Thương Nghiệp|I/W|Xem kênh, quote, net, quota|Direct sale native; không gate thương nhân|Thông tin không XP|
|GT-02|Ký Thác|A/P|Chủ tự nguyện gửi exact item/qty/min_net|Owner/funds reservation H tới khi duyệt atomic service|Không kho ký gửi thứ hai|
|GT-03|Quản Thương|P/P|Chọn yêu cầu theo urgency và nhu cầu thật|Same owner/item, cap; không queue Save mới|Không tăng quota|
|GT-04|Nghị Giá|I/W/H|So offer có thật; premium/đàm phán H|Lv5 đề xuất service mới, basic quote không gate|Chọn net/ETA, không price buff|
|GT-05|Giám Bảo|I/W|Đọc grade, owner, lock, eligibility|Không reroll/identify fee; Lv1 đề xuất|Giữ, dùng hoặc bán|
|GT-06|Tầm Thương|A/P|Tìm hàng có thật cho đơn mua funded|Native buy route; new service H|Không virtual stock/ép mua gear|
|GT-07|Thương Vận|A/S|Dispatch sect surplus thật|R7 one slot,12s=.2XP,one tick, cancel returns|Actual cargo/receipt, không personal reserve|
|GT-08|Thương Ước|A/H|Hợp đồng phải có buyer/funds/route|H nếu thiếu route; Lv10 đề xuất|Không hợp đồng giả|
|PL-01|Nghiên Phù Phổ|A/S|Research/learn exact recipe|Shared Forge, enabled≠earned|Không free charge|
|PL-02|Chế Phù Khai Quang|A/S|Craft rồi attune tách job|Native fee/input/owner/slot|Actual usable item|
|PL-03|Hộ Thân Phù Pháp|T/S|Ward tự trigger valid hit HP≤40%|1 charge,damage×.8 native|Chỉ trừ khi effect thật|
|PL-04|Hồi Xuân Phù Pháp|T/S/H|Chọn recovery charm có consumer|Facility20 và exact trigger|Không tự đổi HP rule|
|PL-05|Hỏa Vân Phù Pháp|T/S/H|Chọn phù theo native trigger|Facility20,6 charges,ICD20; Combat RESET|Không thêm combat effect|
|PL-06|Chuyên Phù Chiến Đấu|I/W/H|Xem family/slot/trigger 12 dòng|Chung PL01/02 filter; no new skill|Không coi catalogue là playable|
|PL-07|Tụ Linh Phù Pháp|T/S|Attune sustained phù training đúng|R1 Tụ Linh facility1, Body theo recipe|Native eligible consumer|
|PL-08|Bách Nghệ Phù Pháp|T/S|Chọn phù nghề đúng worker/job|8 charge/+5%XP; formation first|Không stack, không yield|
|TP-01|Trận Đồ|I/S|Xem provider learned skill và site/beneficiary|Không grant skill|Chọn nơi có người dùng|
|TP-02|Bố Trận|A/S|Chọn site/provider, funded setup|3 legacy wood+3 essence,24LT,12m,7d|Paid terminal installation|
|TP-03|Tụ Linh Trận|T/S|Hall valid training|Local +5% cultivation XP|Không global aura|
|TP-04|Luyện Thể Trận|T/S|Body site valid training|Local +5% body XP; chung TP03 engine|Chọn beneficiary thật|
|TP-05|Sản Xuất Trận|T/S|Mine/Forest/Field/Alchemy eligible paid work|+5% profession XP, started after install|Không giảm Qi/yield|
|TP-06|Bách Nghệ Trận|T/S|Hall logistics/Forge three roles|Chung TP05; GT new service H|Không stack phù|
|TP-07|Hộ Trận Điều Phối|I/H|Xem existing escort đúng đối tượng/site|H nếu chưa verified consumer; Combat RESET|Không global shield|
|TP-08|Duy Trì Trận Cơ|P/W|Xem expiry và actual benefit trước renew|Existing funded installation, no auto-renew mới|Không phí cho site idle|

### 17.3 Eight detailed signature modules
**KM — Mạch Khoáng & Đơn Tinh Luyện.** Choose actual material need, calculate missing=max(0,required-available) using existing reserve-aware stock and exact ID. For each eligible source show floor(node_available/batch), next sufficient refill from real snapshot. Compare extract now, wait or another lawful job. A request for100 refined consumes200 raw at Forge; if mine batch300, remaining100 is actual stock subject to reserve. No partial new extraction job. Cuốc Khai Mạch candidate native work channel only if bound; La Bàn Thăm Mạch is a viewer, no hidden vein RNG. Teacher demonstrates actual material and refinery plan, V3 mentor H. PvE wolf hide is separate input, not mine output. Blockers gate/node/capacity/worker; no new map vein.
**KL — Lâm Phu Cung Ứng & Luân Phiên.** Distinct demand profiles: bulk construction, exact tool/forge wood and repeated small alchemy/phù consumption. Read existing requests; compare harvest now with keep resource for upcoming valid need. Example R1 batch400, tool100 + sword100 + heal50 =250 actual demand, remainder150 available for other lawful use. Same finite-node engine, no tree age/reforestation fiction, no new hard reserve. Candidate rìu existing channel only; selection notebook a view. Practice actual wood to downstream consumer, teacher demonstrates material matching/refill; V3 mentor H. Trúc Thử alternative wood only from real kill/owner receipt; no forestry XP from loot. 
**LT — Experimental Cultivation.** Compare four mutually competing plot uses: ordinary crop, nursery, mutation/quality and long occupancy. 8 plots, one plot one crop, shared Qi; display actual rounded ticks, seed/care and grade distribution. Existing technique setter at building L2596; do not alter frozen admitted plan. Nursery100→1 seed, actual three tool grades, soil/Qi existing. Mutant research/sample and seed required, not collection reward. Thanh Linh Quả maturity30m/interval10m/max5×600; Tử Vân Linh Diệp60/20/max5×800; Huyền Căn120m/single3000. v2 paid costs/rejuvenation unchanged. Teacher demonstrates native seed reserve, soil, tools, technique and perennial actions only if lawful. PvE herb may supply base material but does not grant seed/mutation. If Thúc Sinh ceil produces no saving, show zero actual time benefit, no compensation.
**LD — Đan Phương & Phối Dược.** Before admission compare exact original vs one valid alternate BOM, conserve vs premium allocation, target grade and actual user. Preserve 70/30 weighting and catalyst exclusion, native grade/quantity outcome. Do not stack two special substitutions or invent upgrade. Six actual routes §17.4; 48 baseline rows and actual gate retained. Dược Sư chooses heal demand; Tu Luyện chooses Tu Vi/Body; Đột Phá prepares real manual gate. No potency/cooldown/satiety/odds change. Proposed furnace/balance is purity/BOM view, not second grade roll. Teach actual recipe and practice; exact V3 mentor H. PvE creates recovery demand, not extra profession XP.
**LK — Khí Phổ & Shared Forge.** Compare weapon/armor, refinery, field tool and Phù/Trận occupying same station. Show actual beneficiary (compatible weapon family, armor slot, field worker), exact available BOM, occupied slot and existing cancellation/refund. Q4 R1 sword alternative 250 refined+essence1 vs450 refined no essence, same ore575/wood200/hide100. No Q5/6 activation. Transfer/recovery only native; no clone enhancement. Three field tool actual BOM §17.4, separate equip. Inspection view no new gear roll. Apprentice learns exact blueprint through existing authority, V3 mentor H. Personal PvE hide/essence needs lawful transfer/buyback before sect use. 
**GT — Ký Thác & Chọn Kênh.** Major unimplemented candidate. Modes: immediate legal sale, wait for eligible funded quote to owner deadline, keep. Request concept exact owner/item/grade/qty/min_net/channel/consent. Preflight owner/lock/eligibility, actual free merchant, funds and quota. Compare internal buyback vs external net after tax; if below min no sale. If owner allows partial, sell only legal qty and re-evaluate residual. No arbitrary markup. Reservation, concurrency with auto_personal_trade, work and settlement require a single future atomic service; no additional Save queue/wallet/warehouse now. Native lawful fallback preserved. R7 dispatch is sect cargo only, one tick/12s, not a personal service. Giám Bảo reads existing attributes; no fee/reroll. Contract requires actual buyer/funds/route, H otherwise. Teacher demonstrates actual dispatch; cannot grant new service XP. Existing prices, tax, quota and wage basis untouched. New personal service compensation/XP consumer still needs approval.
**PL — Phù Phổ, Khai Quang & Trigger.** Before activity choose actual item/owner/slot/charges and legal trigger. Craft then attune as separate paid jobs. Hộ Thân native valid positive hit HP≤40%,1 charge,damage×.8. Hồi Xuân/Hỏa Vân facility20 gated; Combat RESET, no new damage or trigger. Eight profession life charms each8 charge/+5%XP, valid formation first, no stacking. Compare actual used charges vs heal/other Forge demand, not theoretical DPS. Brush/ink items H until distinct authored BOM/effect; use recipe/charge viewer first. Teach exact research/learn and attune, no duplication. PvE benefit must be actual use receipt.
**TP — Trận Đồ & Site Coverage.** Choose authorized track based on actual eligible workers/training at specific site. Learned provider, funds, Forge slot and receipt before installation. 3 legacy wood+3 legacy essence,24LT,12m,7d; 10 native tracks, +5% only authorized site consumer. Work begun before install does not qualify (r24 L843); no global aura. Renewal recommendation reads term and actual benefit, no new auto-renew; inactive site not recommended. Compass is coverage viewer, no portable array. Teach existing provider skill and funded placement, not free install. PvE Yêu Đan needs actual owner transfer; escort H if consumer unproven.

### 17.4 Exact special recipe and tool decision cards
V3 adapter L598–615,625–655,665–715. Six alternate alchemy routes replace100 base with100 special in same primary/aux group; require enough base and any catalyst to reduce. One special selected; potency/grade rules unchanged; recipe realm does not bypass crop gate.
|Species|Eligible formula|Additional catalyst reduction|Decision|
|---|---|---|---|
|Ngọc Linh Thảo|Heal R1–3 Q3/4|50 refined:thanh_thiet R1 or refined:huyen_thiet R2/3|Mutant vs refined ore|
|Ngọc Tủy Linh Cốc|Tu Vi R1–3 Q3/4|Same50 refined ore|Mutant grain vs refinery|
|Tử Kim Linh Thảo|Tu Vi R2–3 Q2/3/4|100 tu_van_thao|Mutant herb vs catalyst, reject if absent|
|Thanh Linh Quả|Heal R1|None|Long plot vs ordinary herbs|
|Tử Vân Linh Diệp|Heal/Tu Vi R2–3|None|Long plot vs two consumer families|
|Huyền Căn|Body R3|None|120m single harvest vs routine crops|
327 Q4 alternate gear rows: exact row-specific BOM, not all identical to sword. 654 Q5/6 remain HOLD. Tool R1 100 linh_moc+200 thanh_thiet; R2 100 forest_r02_wood+200 huyen_thiet; R3 200 forest_r02_wood+300 huyen_thiet+100 refined:huyen_thiet; Forge1/4/7, forging0/2/5,prep1/1/2,120/150/180s,4/5/6m, output one. Preserve actual equip and active speed/grade channels, no durability invented. Non-field physical tools H until exact BOM, distinct effect, actual ownership/consumer, cancellation and separate approval.

### 17.5 Transmission, collection and PvE
Knowledge, observed operation, earned output and used output remain distinct V4 evidence categories, not new skill/achievement counters or collection rewards. If receipt absent show UNVERIFIED. Teacher concept: knows exact recipe/technique, qualified learner, both available and legal site/funding → native supported learning order → existing receipt → known knowledge. No copying item, free XP or second job. Resource/forge/alchemy V3 mentor H; others not proven; retain legal native research/learn and practice. No blanket Lv25/100. Eight example mastery objectives derived from receipts: KM extract→refine consumer; KL wood→tool; LT seed→crop→alternate recipe; LD premium/conserve actual batch; LK craft→equip; GT direct sale vs actual dispatch distinct; PL attune→valid use; TP install→eligible work. Not new mandatory unlocks.
Three gameplay walkthroughs (not played saves): starter gather→heal→PvE→authentic HP0/owner loot→lawful sale→choose tool200ore/100wood or sword300ore/100wood. Hunter-artisan obtain wolf hide1 legacy bulk=100 V3 units through lawful owner transfer; Q3 sword450ore+150wood+100refined+100hide; Q4 choose essence vs extra refined; no guaranteed drop. Supply specialist choose Thúc Sinh/Phong Thu/Dưỡng Linh/Dị Biến, grow valid mutant/perennial, choose alternate recipe, compete for Forge with ward/site array, assess actual use before export. No duplicate warehouse, no Phù/Trận stack. R2 proposed loot IDs, R3 earned sources and Q5/6 H; preserve Q03 14/54 and40 HOLD, no new drop or spawn. P1a/P1b unaffected.
### 17.6 Review decisions and next scope
SM01 B retain64 references, share handlers and demote views; reject 64 independent skills. SM02 B finite source/refinery mining and demand/renewal forestry without fake RNG/economy. SM03 B native field/seed/perennial and alchemy substitution tradeoffs, no extra passive modifiers. SM04 B Forge exact BOM/use/upgrade/slot choices; physical tool candidates H. SM05 B optional merchant with consent and lawful fallback, atomic service H. SM06 B Phù trigger and Trận site coverage, existing effects only. SM07 B transmission/collection evidence first, paid mentor separately approved. SM08 B no activation of unproven PvE/rare source. These are proposals, not new LOCK. G01 effective selector10 vs raw4, exact mentor, merchant reservation/XP/wage, R2/R3 earned source and real UI remain open. After owner review, narrow existing read-only profile/blocker/consumer UI could be separately authorized; no new queue or automatic implementation. 
Disposition: 64 IDs validated for unique coverage, all eight professions detailed; no runtime node deletion, no numerical tuning, no new CI/QA, no code/data/Save/workflow/checkpoint/main change. Targeted source read, not all UI/row-by-row catalogue, no Godot or local Harness execution. Consultant selected titles, classification, common handler consolidation, signature examples and SM review packet. Proposed policies and service not implemented.
