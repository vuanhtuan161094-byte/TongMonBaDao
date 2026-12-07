# MASTER GAME DESIGN LAB — M15–M22 / KIẾM TU VERTICAL SLICE

2026-12-07 ICT | **PROPOSED — OWNER REVIEW, not implementation** | ONE GAME / Draft PR72
Source pin `c62a4e9a3286a94820ceef545333b1218535472f`; inherits `89fece1e` and M01C–M14C without altering them. Source hashes: catalog=`091a54335feb8ed2b6d328974c0540ef0357c189`; routes=`a6682220cf623698dbb7e5cf3fedbc8a00deae23`; techniques=`cbd6c6162b46eca51ae83b2df265a2e7bf1ba790`; progress=`9a1116eb67423d88c843476250da2e779ad0f372`.
Owner rejected the example cap of +20% at Lv100, not yet approved any replacement coefficient. Keep gameplay, Save, EXP/Core/Boss/+25 LOCK, ECONOMY FREEZE, VFX HOLD. No merge, no CI cancellation or workflow edit.

## 1. Game-design thesis and references

Player is the sect master, not a single action hero. Realm grants the foundation; technique governs cultivation/identity; skill mastery measures competence; equipment, talents and tactics remain distinct. The loop is choose disciple/role → access real source → pay lawful cost and time → practice or train in exactly one main job → observe contribution → invest again. Ambient Tu Vi still runs once per valid minute, Chuyên Tu ×2 is an opportunity cost. No mandatory all-family grind, no separate XP for Đại Đạo. Growth is both vertical (realm, coefficient) and horizontal (lineage, target/role choices, AI, mentorship). Real tactical difference matters more than 2196 names or animation counts.

Research verified this round:
- [Last Epoch official specialization](https://support.lastepoch.com/hc/en-us/articles/46363203944859-Skill-Specialization): level20 specialized skills, minimum skill level and catch-up XP. Transfer investment without copying skill trees.
- [Guild Wars 2 official wiki specialization](https://wiki.guildwars2.com/wiki/Specialization): elite specialization can alter profession mechanics, not just stats; swap outside combat. Preserve existing branch A/B and make gameplay differences observable.
- [RuneScape official skills](https://www.runescape.com/game-guide/skills): relevant actions earn skill XP and higher skills unlock activities. Meaningful events, not idle time.
- [Albion Online patch 29.000.1](https://wiki.albiononline.com/wiki/Version_29.000.1): Quick Learn accelerates Fame while consuming Learning Points. Principle of bounded acceleration, **do not import LP, premium or a currency**.
- Inherit prior master references: MDA, Amazing Cultivation Simulator, Tale of Immortal, The Lost Village, Grim Dawn, FFXII Gambits, RuneScape Dragonwilds. For TMB, use strategic role policies instead of microprogramming 30 hunters, and real sect constraints instead of duplicating ARPG action bars.

## 2. M15–M17 — mastery model and progression

### One family, distinct acquired forms
Family scope is persistent per disciple. A/B and Human/Immortal/Divine/rare share competence, **not ownership or eligibility**. No fresh Lv1 on every evolution, no automatic unlock, no learned record for derived innate. The rare remains a distinct learned node with its own source/parent. One family active, branch-wide A/B exclusivity unchanged. Switching legal outside combat never duplicates receipts, never resets cooldown to gain extra turns. Common two families share across sword paths; Ngự/Sát/Hộ branch families distinct. Current cap12/3 and raw mastery_xp continue until separately authorized migration. A 1000/2500 raw node prerequisite is not the new family XP or a UI level.

### XP curve
Let L=1..100, u=(L−1)/99, cumulative family XP X(L)=round(100000 × u^1.65), one authoritative derived level. The 100000 scale is an arbitrary normalized design unit, not a new currency, not Tu Vi/Body EXP. Comparison same total: linear p=1, recommended p=1.65, steep p=2.4. A steep curve rushes early power and stretches final levels; linear gives slow initial feedback. Recommended has visible early growth and late specialization. Monotonic and exact cap checked. Bands 1–20 Sơ Học, 21–40 Nhập Môn, 41–60 Tiểu Thành, 61–80 Đại Thành, 81–100 Viên Mãn; show completion at 20/40/60/80/100. No automatic additional damage/CC milestone stacked on numerical growth.

| Level | Linear XP | Proposed XP | Late-heavy XP | Basic × | Active damage × | Ultimate damage × | Passive delta × |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 0 | 0 | 0 | 1 | 1 | 1 | 1 |
| 2 | 1010 | 51 | 2 | 1.03 | 1.06 | 1.08 | 1.02 |
| 10 | 9091 | 1913 | 317 | 1.195 | 1.391 | 1.521 | 1.13 |
| 20 | 19192 | 6564 | 1903 | 1.369 | 1.738 | 1.983 | 1.246 |
| 40 | 39394 | 21501 | 10691 | 1.68 | 2.359 | 2.812 | 1.453 |
| 60 | 59596 | 42570 | 28875 | 1.966 | 2.932 | 3.576 | 1.644 |
| 80 | 79798 | 68911 | 58181 | 2.238 | 3.476 | 4.302 | 1.825 |
| 100 | 100000 | 100000 | 100000 | 2.5 | 4 | 5 | 2 |

Magnitude on ONE owned skill channel: M(L)=1+(K−1)u^0.85; K basic2.5, active damage4, ultimate damage5, ordinary passive delta2. These are proposals, not approved coefficients. Example Human Vạn Kiếm 3.0→15.0, one actual damage packet chain through existing DEF/crit/element/Core and target cap, not ATK×5. Multipliers are not applied to all stats, extra hits, radius, range, cooldown, control duration or movement. Apply after selecting actual learned node coefficient, once in the existing skill channel; audit current Root/gear/technique consumers to avoid multiplying the same contribution twice. Same baseline weighted packet mix (40% basic/45% active/15% ultimate) shows:
| Strength case | Basic | Active | Ultimate | Weighted packet × | log ratio in locked Core G |
|---|---:|---:|---:|---:|---:|
| old20 | 1.2 | 1.2 | 1.2 | 1.2 | 0.36 |
| conservative | 2 | 2.5 | 3 | 2.375 | 1.73 |
| recommended | 2.5 | 4 | 5 | 3.55 | 2.53 |
| extreme | 5 | 8 | 10 | 7.1 | 3.91 |
G=1.65 per adjacent major at equal floor, 2.7225 over two and 4.492125 over three, only one Core component. Thus an experienced low-realm disciple may threaten a novice one/two realms ahead in a matching channel; no guarantee of winning given HP, DEF, Body, gear, CC/resist and real AI. Extreme ×5/8/10 risks trivializing realm. The old 20% is rejected by owner; recommended ×2.5/4/5 still needs owner review and native counterplay.

### Guard, passive, support and mobility safety
- Guard effect b (fraction) proposal: max(b,min(0.55,1−(1−b)^(1+2u^0.85))). It never reduces a stronger authored baseline; the 55% is a **mastery-only cap for baselines below it**, not a rewrite of existing guard cap. Nonstacking/max-overlap in this paper model; actual engine order and guard vs capacity shield must be audited. Healing/shield capacity may grow up to ×3 on own authored magnitude if later approved, effective HP/absorbed only; no bonus overheal, permanent immunity or recursion. At most 1 effect budget per family; do not simultaneously scale duration/power/capacity.
- Passive modifiers scale the delta, not the residual/final whole stat. Outgoing +.02→+.04; guard factor .97→.94 (not .97×2); keep innate unchanged. Tempo/crit/reflect use own delta budget; tempo and reflect cap ×1.5, crit ordinary delta ×2 subject to actual stat cap. Mastery-only aggregate guard residual at least 85% of the pre-mastery passive residual; existing passive stack untouched. Test Human Hộ three passives + innate residual 0.898982→0.822447. Reflect actual absorbed only, one root, no recursive reflect, no self-damage income.
- Mobility may refine existing finite defensive window, candidate ≤2× own duration and ≤1s mastery contribution on current eligible small base; do not add distance, invulnerability, animation hit or extra action. If consumer lacks actual utility, HOLD. Control: meaningful reliability/timing choice only, no increase to boss control, resist bypass, permanent stun or automatic extra target. For M17 non-damage authoring, every family must select exactly one channel and prove useful outcome; unresolved families HOLD, not generic ×5.
| Guard base | Lv40 | Lv100 | Damage left from 100 at Lv100 |
|---:|---:|---:|---:|
| 0.13 | 0.233 | 0.341 | 65.85 |
| 0.16 | 0.283 | 0.407 | 59.27 |
| 0.26 | 0.437 | 0.55 | 45 |
| 0.3353 | 0.541 | 0.55 | 45 |

### M16: time calibration; eligible opportunity rather than hit spam
Old equal XP/cast strongly favors basics; source world factor1.5 once, .25s timing, .75 recovery. A skill with base CD32s has 48s reference opportunity vs base basic1.8s→2.75s quantized. No extra casts/targets from higher mastery. Candidate rate per qualified reference second = 100000/(H_class×3600). H basic120, mobility120, active160, ultimate180, passive140 hours. Fast option H/5 (24/24/32/36/28); slow H×4. These are **eligible reference-credit hours**, not time to finish in real Save; duty factor and AI usage dominate. Actual scheduler 60 real sec=1 sim minute. An eligible root event uses credit_s=min(fixed reference cadence, uncredited relevant active seconds in the same qualified engagement window); reference cadence uses base CD/time once, not shortened actual CD; first cast gets no fabricated full period, final partial may settle exactly once. XP=rate×credit_s×quality×authorized catch-up×existing lawful root mastery factor (actual root evaluator must be audited). quality∈[0,1]; no arbitrary ×per hit, ×targets, ×damage or ×skill count. Credit cannot exceed elapsed qualified seconds per family in rolling windows, so faster CDs and repeated 1s fights cannot print progress; no idle bank or offline battle invention. Use actual damage, valid effect impact, heal/absorb, beneficial reposition, meaningful control. Static passive: bounded 30s qualified exposure bucket if owned/equipped and actual applicable combat contribution, or real authorized training; never once per ally hit. Innate derived gets no separate level. Preserve engine receipt identity and compacted ranges; do not use 4096 historical IDs as repeatable budget. Linked/detached settlement exact once, death/withdrawal/interrupt only actual earned contribution. No mastery from a rejected cast. No new money, price, loot, skill learning or Tu Vi rate.

| Class | Eligible reference h to100 | Lv20 h | Lv40 h | Lv80 h | Calendar h at 35% duty ×70% opportunities |
|---|---:|---:|---:|---:|---:|
| basic | 120 | 7.88 | 25.8 | 82.69 | 489.8 |
| mobility | 120 | 7.88 | 25.8 | 82.69 | 489.8 |
| active | 160 | 10.5 | 34.4 | 110.26 | 653.06 |
| ultimate | 180 | 11.82 | 38.7 | 124.04 | 734.69 |
| passive | 140 | 9.19 | 30.1 | 96.48 | 571.43 |
Actual calendar sensitivity at duty10/35/60% (opportunity70%, root factor1):
| basic | 1714.3 | 489.8 | 285.7 |
| mobility | 1714.3 | 489.8 | 285.7 |
| active | 2285.7 | 653.1 | 381 |
| ultimate | 2571.4 | 734.7 | 428.6 |
| passive | 2000 | 571.4 | 333.3 |
(The three right cells are hours, not hours of dedicated manual clicking. Multiple equipped families progress from genuine different actions in the same fight; never sum all 12 wall-clock times or award all for each cast.)
| Exact skill | Raw CD s | Reference s | Old 1000 raw XP @1/cast h | Old 2500 raw XP h | New normalized XP/full opportunity |
|---|---:|---:|---:|---:|---:|
| Tâm Kiếm Nhập Môn | 1.8 | 2.75 | 0.76 | 1.91 | 0.6366 |
| Phi Kiếm Truy Ảnh | 8 | 12 | 3.33 | 8.33 | 2.0833 |
| Vạn Kiếm Quy Tông | 32 | 48 | 13.33 | 33.33 | 7.4074 |
| Nhất Kiếm Đoạn Thiên | 34 | 51 | 14.17 | 35.42 | 7.8704 |
| Thiên Cương Kiếm Giới | 36 | 54 | 15 | 37.5 | 8.3333 |
Old raw gates remain separate evidence; the candidate does not bypass 24/40 distinct encounters, costs, map, compatible technique or previous node mastery. The old rate illustration is not measured root bonuses. Exact meaningful-credit distribution needs real event trace replay before any migration.

## 3. M19: cross-check all 30 realms and actual cultivation time
Locked DiscipleProgressionBalanceV2 sums 48,130,600,000 EXP through R30, natural base1000/min; Chuyên Tu2000/min before lawful factors. Real clock 60s/min. Body table same totals, explicit sources reference 250/750/1500 per minute; dedicated Rèn Thân 1 LT/min existing spec, subject to availability and valid gate, not free. These are ideal no-gate/no-loss reference calculations, not measured endgame duration. Fixed rewards, talent, pills, hall, tech, actual sources, failure/overflow, combat, injury, lifespan and finite offline behavior alter pace; no changes to tables or rates. At hypothetical effective100k/min, R30 end ≈334.24 real days; at10k ≈3342.4 days, at base ≈33424 days. This makes it unsound to promise one mastery band per realm. Mastery can finish earlier for a long-practiced family; the next growth is new learned forms, builds, alternate families and other disciples rather than resetting Lv100. No realm hard cap for mastery. Benchmark time and XP remain diagnostic; pacing mismatch needs owner playtest, not unapproved EXP adjustment.

| R | Tu Vi | Luyện Thể | Cumulative XP | Days @10k/min | @50k | @100k | Active mastery if @100k + duty .35/opportunity .7 from start |
|---:|---|---|---:|---:|---:|---:|---:|
| 1 | Phàm Nhân | Phàm Thân | 10000000 | 0.694 | 0.139 | 0.069 | 3 |
| 2 | Luyện Khí | Luyện Bì | 22700000 | 1.576 | 0.315 | 0.158 | 5 |
| 3 | Trúc Cơ | Luyện Nhục | 38900000 | 2.701 | 0.54 | 0.27 | 7 |
| 4 | Tử Phủ | Dịch Cân | 59400000 | 4.125 | 0.825 | 0.412 | 8 |
| 5 | Kim Đan | Đoán Cốt | 85400000 | 5.931 | 1.186 | 0.593 | 10 |
| 6 | Nguyên Anh | Thông Mạch | 118400000 | 8.222 | 1.644 | 0.822 | 12 |
| 7 | Hóa Thần | Tôi Tạng | 160400000 | 11.139 | 2.228 | 1.114 | 15 |
| 8 | Luyện Hư | Luyện Huyết | 213700000 | 14.84 | 2.968 | 1.484 | 17 |
| 9 | Hợp Thể | Khai Khiếu | 281400000 | 19.542 | 3.908 | 1.954 | 21 |
| 10 | Đại Thừa | Linh Thân | 367400000 | 25.514 | 5.103 | 2.551 | 24 |
| 11 | Nhân Tiên | Kim Thân | 476600000 | 33.097 | 6.619 | 3.31 | 28 |
| 12 | Địa Tiên | Pháp Thân | 615300000 | 42.729 | 8.546 | 4.273 | 33 |
| 13 | Thiên Tiên | Huyền Thân | 791300000 | 54.951 | 10.99 | 5.495 | 38 |
| 14 | Chân Tiên | Thánh Khu | 1015000000 | 70.486 | 14.097 | 7.049 | 44 |
| 15 | Huyền Tiên | Tiên Khu | 1299000000 | 90.208 | 18.042 | 9.021 | 51 |
| 16 | Kim Tiên | Chân Thân | 1659700000 | 115.257 | 23.051 | 11.526 | 59 |
| 17 | Thái Ất Kim Tiên | Bất Hoại | 2117700000 | 147.063 | 29.413 | 14.706 | 69 |
| 18 | Đại La Kim Tiên | Thái Ất Kim Thân | 2699400000 | 187.458 | 37.492 | 18.746 | 79 |
| 19 | Tiên Vương | Đại La Kim Thân | 3438100000 | 238.757 | 47.751 | 23.876 | 92 |
| 20 | Tiên Đế | Đế Thân | 4376300000 | 303.91 | 60.782 | 30.391 | 100 |
| 21 | Thần Nhân | Thần Khu | 5567800000 | 386.653 | 77.331 | 38.665 | 100 |
| 22 | Chân Thần | Thần Cốt | 7081000000 | 491.736 | 98.347 | 49.174 | 100 |
| 23 | Thiên Thần | Thần Mạch | 9002700000 | 625.188 | 125.037 | 62.519 | 100 |
| 24 | Thần Quân | Thần Tạng | 11443200000 | 794.667 | 158.933 | 79.467 | 100 |
| 25 | Thần Vương | Thần Tủy | 14542700000 | 1009.91 | 201.982 | 100.991 | 100 |
| 26 | Thần Hoàng | Thần Khiếu | 18479000000 | 1283.264 | 256.653 | 128.326 | 100 |
| 27 | Thần Đế | Thần Thể | 23478200000 | 1630.431 | 326.086 | 163.043 | 100 |
| 28 | Thần Tôn | Bất Diệt Thần Thể | 29827200000 | 2071.333 | 414.267 | 207.133 | 100 |
| 29 | Hỗn Độn Thần | Hỗn Độn Thần Thể | 37890400000 | 2631.278 | 526.256 | 263.128 | 100 |
| 30 | Sáng Thế Chủ | Sáng Thế Thần Thể | 48130600000 | 3342.403 | 668.481 | 334.24 | 100 |
Last column is an upper illustrative schedule assuming the same family learned at start and available throughout, not an earned prediction. At higher realm growth is not forced to correspond with a mastery level. Early source remains legally usable. A master Phàm Nhân and novice Nhân Tiên differ across both vertical and horizontal axes; same numeric mastery does not imply same node, raw Core, survival or skill access.

## 4. Kiếm Tu vertical slice — 30 paired realms, six paths

IMPORTANT source conflict: M08/M09 require preserve IDs, source lineage and no silent rename. Master §5 earlier labels Sát Kiếm Vô Ảnh/Đoạn Thiên and Hộ Kiếm Hộ Tâm/Thiên Cương conflict with actual catalog labels **Đoạn Ảnh/Tĩnh Phong** and **Thiết Bích/Hồi Kiếm**. The lab uses exact source IDs and labels as evidence; the owner-locked direction and A/B identity stay intact. Display-name reconciliation requires owner approval; do not overwrite catalogue or call conflicting names different lineages. Ngự Vân Du/Kiếm Trận match source.
Each row is a **capability direction**, not auto unlock or separate node. M03 independent basis: weapon/physical strike may use existing Body contributions but explicit skill basis still branch review; never require equal realms. Pháp Thân Body12, Tướng TuVi15, Vực18, Thần law21/25/29, Chứng Đạo30 remain research anchors. Existing Human AoE is not gated behind Tiên realm. Missing exact consumer is PROPOSED/HOLD.

| R | Tu Vi / Body | Ngự Kiếm | Sát Kiếm | Hộ Kiếm | Body direction |
|---:|---|---|---|---|---|
| 1 | Phàm Nhân / Phàm Thân | Nhập môn: dùng kiếm cơ sở; chỉ học active khi nguồn đủ | Nhát chém cơ sở, không grant chiêu | Học bảo vệ bản thân, chưa bắt buộc đồng đội | Thể lực thường, không gate song tu |
| 2 | Luyện Khí / Luyện Bì | Dẫn kiếm khí, chọn tầm | Canh tầm gần | Nhận diện đòn đe dọa | Chịu va chạm |
| 3 | Trúc Cơ / Luyện Nhục | Chọn hướng Ngự Kiếm có nguồn | Chọn hướng Sát Kiếm có nguồn | Chọn hướng Hộ Kiếm có nguồn | Thân pháp không đòi Tu Vi ngang |
| 4 | Tử Phủ / Dịch Cân | Chọn tuyến/cụm | Lựa thời cơ cho nhát nặng | Hộ khi có áp lực thực | Chuyển lực |
| 5 | Kim Đan / Đoán Cốt | Tạo nhịp áp lực/chiêu chính | Cam kết burst | Dành guard cho đòn nặng | Chịu tải |
| 6 | Nguyên Anh / Thông Mạch | Điều kiếm từ xa, giữ đích thật | Đổi đích hợp lệ | Đón đòn có thông tin | Vận lực toàn thân |
| 7 | Hóa Thần / Tôi Tạng | Phối hợp phi kiếm, không thêm hit | Nối nhịp có khoảng nghỉ | Phối hợp đồng đội hữu hạn | Sức bền |
| 8 | Luyện Hư / Luyện Huyết | Đổi quỹ đạo như đề xuất, không xuyên vật cản tùy tiện | Đổi vị trí hợp lệ | Bảo hộ linh hoạt | Huyết khí |
| 9 | Hợp Thể / Khai Khiếu | Cộng hưởng công pháp hợp lệ | Cộng hưởng công pháp chủ lực | Cộng hưởng thủ thế | Phát huy thể chất |
| 10 | Đại Thừa / Linh Thân | Hoàn thiện Nhân thuật, không yêu cầu Lv100 | Hoàn thiện burst Nhân | Hoàn thiện guard Nhân | Chuẩn bị chuyển giới độc lập |
| 11 | Nhân Tiên / Kim Thân | A Vân Du / B Kiếm Trận nếu đã học | A Đoạn Ảnh / B Tĩnh Phong nếu đã học | A Thiết Bích / B Hồi Kiếm nếu đã học | Kim Thân riêng |
| 12 | Địa Tiên / Pháp Thân | Địa mạch: chọn điểm hội tụ hợp lệ | Tối ưu khoảng cách | Giữ đội hình | Ứng viên Pháp Thân chỉ khi có năng lực học |
| 13 | Thiên Tiên / Huyền Thân | Dẫn lực tầm xa | Chọn thời cơ thiên địa | Thủ thế trước đợt áp lực | Tinh tế lực thân |
| 14 | Chân Tiên / Thánh Khu | Ổn định kiếm thuật Tiên | Ổn định nhát quyết định | Ổn định hộ vệ hữu hạn | Chịu tải Tiên thuật |
| 15 | Huyền Tiên / Tiên Khu | Kiếm Tướng: biểu hiện hoặc state theo contract | Kiếm Tướng không auto execute | Hộ Kiếm Tướng không auto bất tử | Không grant state từ tên Tiên Khu |
| 16 | Kim Tiên / Chân Thân | Củng cố công pháp bản mệnh | Củng cố ưu tiên burst | Củng cố phản chuyển có nguồn | Thân và bản mệnh |
| 17 | Thái Ất Kim Tiên / Bất Hoại | Phối hợp nhiều hiệu ứng có budget | Phối hợp cửa sổ sơ hở | Phối hợp hộ/đánh có tradeoff | Duy trì hộ thể |
| 18 | Đại La Kim Tiên / Thái Ất Kim Thân | Kiếm Vực finite nếu branch thiết kế có consumer | Ưu tiên cửa sổ trong vùng, không bắt buộc có vực | Hộ vực finite nếu được duyệt | Chịu tải vùng |
| 19 | Tiên Vương / Đại La Kim Thân | Quy luật sơ khai hữu hạn | Nhận diện đối sách | Giữ đội hình trước vùng địch | Thích ứng áp lực |
| 20 | Tiên Đế / Đế Thân | Cực hạn Tiên, giữ quyền học cũ | Tối ưu nhịp Tiên | Tối ưu phòng thủ Tiên | Đế Thân độc lập |
| 21 | Thần Nhân / Thần Khu | Thần giai A/B và Pháp Tắc sơ khai đủ gate; rare route hiện r21 | Thần nhát chủ lực; không bỏ DEF | Thần hộ/reflect; không vô hạn | Thần Khu độc lập |
| 22 | Chân Thần / Thần Cốt | Ổn định Pháp Tắc, giới hạn ICD | Giữ nhát thực qua phòng thủ | Chặn đúng hiệu ứng hợp lệ | Chịu tải thần lực |
| 23 | Thiên Thần / Thần Mạch | Kết hợp kiếm tướng/pháp tắc | Chọn nhát theo trạng thái thật | Chọn guard theo nguồn đòn | Vận hành thần lực |
| 24 | Thần Quân / Thần Tạng | Phá giải vùng có điều kiện, không bypass | Tương tác phòng thủ theo luật | Thanh giải/hộ vệ nếu có consumer | Duy trì thần lực |
| 25 | Thần Vương / Thần Tủy | Công pháp Thần bước 2 theo source | Cộng hưởng burst chủ tu | Cộng hưởng thủ thế chủ tu | Thần Tủy riêng |
| 26 | Thần Hoàng / Thần Khiếu | Tối ưu lựa chọn mục tiêu | Tối ưu nhịp cam kết | Tối ưu ngân sách hộ | Vận lực chính xác |
| 27 | Thần Đế / Thần Thể | Hoàn thiện Kiếm Tướng/Vực finite | Hoàn thiện nhát chủ lực theo contract | Hoàn thiện phản chuyển finite | Thần Thể riêng |
| 28 | Thần Tôn / Bất Diệt Thần Thể | Pháp Tắc có giới hạn và đối sách | Không one-shot mặc định | Không bất tử, không phản đòn vòng lặp | Bảo mệnh hữu hạn nếu có nguồn |
| 29 | Hỗn Độn Thần / Hỗn Độn Thần Thể | Công pháp Thần bước 3; rare đã học vẫn dùng | Cộng hưởng công pháp cao nhất hợp lệ | Cộng hưởng công pháp cao nhất hợp lệ | Thích ứng Hỗn Độn |
| 30 | Sáng Thế Chủ / Sáng Thế Thần Thể | Chứng Kiếm Đạo qua lịch sử, không cấp XP mới | Chứng Sát Kiếm qua năng lực và quyết định | Chứng Hộ Kiếm qua đóng góp thật | Cực hạn Luyện Thể, không đồng nhất Tu Vi |

### Exact family coverage and identity
35 families, 183 unique node IDs, 177 branch-exclusive and six shared nodes; 59 per branch. 160 direct R24 routes, 23 nodes without such row: see model JSON (common, innate and others are not silently granted). 28 sword technique rows in the R24 catalogue. All parent IDs resolved in static catalogue. The 35 family decisions below apply to their actual node variants as a **family-level vertical slice**, not 183 finalized node mechanics. Branch reports W01 retain per-node consumer review and exact source values, KEEP/REFINE/REWORK/HOLD decision. Current source candidate statuses are preserved, not LIVE.
| Exact family | Human name | Source effect | Proposed identity | Mastery channel |
|---|---|---|---|---|
| tmb.skill.sword.basic | Tâm Kiếm Nhập Môn | damage | Nhịp ổn định; không thay bằng đại chiêu; giữ tầm hợp lệ. | Damage ×2.5 |
| tmb.skill.sword.mobility | Đạp Kiếm Tầm Phong | mobility | Tiếp cận hoặc thoát nguy thực sự; không teleport hay tránh mọi sát thương. | Utility có giới hạn, không nhân range |
| tmb.skill.sword.ngu_kiem.active_01 | Phi Kiếm Truy Ảnh | damage | Áp lực đơn mục tiêu từ xa, giữ đích hợp lệ; Vân Du ưu tiên đích cần cứu viện, Kiếm Trận ưu tiên đích gần tâm lệnh. | Damage ×4 |
| tmb.skill.sword.ngu_kiem.active_02 | Kiếm Vũ Hồi Phong | damage | AoE chỉ khi có cụm thật; Vân Du đổi đích hợp lệ, Kiếm Trận đặt tâm cụm; cap mục tiêu không đổi. | Damage ×4 |
| tmb.skill.sword.ngu_kiem.active_03 | Tứ Phương Phi Nhận | damage | Xuyên tuyến đúng hình học; không cộng hit theo số kiếm vẽ; chọn hướng có nhiều đích. | Damage ×4 |
| tmb.skill.sword.ngu_kiem.active_04 | Kiếm Quang Hồi Chủ | damage | Đòn theo sau/thu kiếm; khác active_01 bằng ưu tiên đích vừa thoát hoặc cửa sổ follow-through; không tự thêm hồi HP. | Damage ×4 |
| tmb.skill.sword.ngu_kiem.ultimate | Vạn Kiếm Quy Tông | damage | Vạn Kiếm Quy Tông: dùng khi cụm đủ đích hoặc cửa sổ cần burst; Vân Du trọng truy đích, Kiếm Trận trọng hội tụ; rare vẫn là node học riêng. | Damage ×5 |
| tmb.skill.sword.ngu_kiem.passive_01 | Kiếm Ý Dẫn Đường | passive | Tăng outgoing riêng; ưu tiên áp lực ổn định. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.ngu_kiem.passive_02 | Tâm Kiếm Đồng Minh | passive | Tăng crit riêng; không nhân tỷ lệ chí mạng toàn thân. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.ngu_kiem.passive_03 | Tụ Phong Ngự Nhận | passive | Tốc độ chuẩn bị riêng; không bỏ windup. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.ngu_kiem.passive_04 | Ngự Kiếm Truy Cơ | passive | Hồi chiêu riêng, mức mastery hạn chế; không tạo vòng lặp. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.ngu_kiem.passive_05 | Vạn Nhận Quy Nhất | passive | Outgoing bổ trợ; kiểm tra cộng với passive_01 trong đúng channel. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.ngu_kiem.innate | Ngự Kiếm Chân Ý | innate | Dẫn xuất Chủ Đạo, không tạo mastery học giả. | Không cấp riêng |
| tmb.skill.sword.sat_kiem.active_01 | Trảm Ảnh Nhất Tuyến | damage | Trảm Ảnh: nhát đơn mục tiêu ngắn; chọn mục tiêu ưu tiên gần. | Damage ×4 |
| tmb.skill.sword.sat_kiem.active_02 | Phá Vân Trực Trảm | damage | Phá Vân: quét tuyến nếu hình học thật có lợi. | Damage ×4 |
| tmb.skill.sword.sat_kiem.active_03 | Đoạn Thủy Kiếm Mang | damage | Đoạn Thủy: nhát nặng cam kết windup; dành cho sơ hở rõ, không xuyên mọi giáp. | Damage ×4 |
| tmb.skill.sword.sat_kiem.active_04 | Tàng Phong Đột Thứ | mobility | Tàng Phong: tiếp cận vị trí hợp lệ, không tặng thêm đòn. | Utility có giới hạn, không nhân range |
| tmb.skill.sword.sat_kiem.ultimate | Nhất Kiếm Đoạn Thiên | damage | Nhất Kiếm Đoạn Thiên: burst đúng cửa sổ; A Đoạn Ảnh nhát nặng, B Tĩnh Phong chuẩn bị nhanh; không execute tuyệt đối. | Damage ×5 |
| tmb.skill.sword.sat_kiem.passive_01 | Tĩnh Tâm Định Nhận | passive | Crit định hướng mục tiêu. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.sat_kiem.passive_02 | Kiếm Ý Phá Ảnh | passive | Outgoing đơn kênh. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.sat_kiem.passive_03 | Nhất Niệm Tập Trung | passive | Crit bổ trợ; không nhân crit vô hạn. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.sat_kiem.passive_04 | Thu Phong Tàng Thế | passive | Tốc độ thường kỹ hữu hạn, không thêm hành động. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.sat_kiem.passive_05 | Một Kiếm Quy Tâm | passive | Outgoing bổ trợ đòn chủ lực. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.sat_kiem.innate | Sát Kiếm Chân Ý | innate | Dẫn xuất Chân Ý; không có cấp học riêng. | Không cấp riêng |
| tmb.skill.sword.ho_kiem.active_01 | Kiếm Bích Hộ Thân | guard | Kiếm Bích: guard đúng đòn sắp tới; Thiết Bích giữ thế, Hồi Kiếm kiểm tra phần sát thương thực đã giảm. | Guard saturation ≤55% nếu nền thấp hơn |
| tmb.skill.sword.ho_kiem.active_02 | Hồi Kiếm Phản Thế | damage | Hồi Kiếm: phản công chủ động khi mục tiêu hợp lệ; không sinh proc từ proc. | Damage ×4 |
| tmb.skill.sword.ho_kiem.active_03 | Liên Tâm Kiếm Thuẫn | guard | Liên Tâm: bảo hộ cụm đủ điều kiện; không spam trên đồng đội an toàn. | Guard saturation ≤55% nếu nền thấp hơn |
| tmb.skill.sword.ho_kiem.active_04 | Thiên Cương Hộ Mệnh | damage | Thiên Cương: đánh tuyến khi không cần giữ guard, không tự biến damage thành heal. | Damage ×4 |
| tmb.skill.sword.ho_kiem.ultimate | Thiên Cương Kiếm Giới | guard | Thiên Cương Kiếm Giới: phòng thủ finite cho đợt áp lực; Thiết Bích bảo hộ, Hồi Kiếm phản chuyển phần giảm thật; không bất tử. | Guard saturation ≤55% nếu nền thấp hơn |
| tmb.skill.sword.ho_kiem.passive_01 | Kiếm Tâm Hộ Chủ | passive | Guard residual gốc; không nhân hệ số theo chiều sai. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.ho_kiem.passive_02 | Cương Khí Giữ Thành | passive | Guard residual, cùng ngân sách chống stacking. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.ho_kiem.passive_03 | Thủ Thế Bất Loạn | passive | Guard residual; không giảm sát thương xuống 0. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.ho_kiem.passive_04 | Hồi Phong Phản Chiếu | passive | Reflect chỉ actual absorbed, 1 root budget, không reflect of reflect. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.ho_kiem.passive_05 | Thiết Bích Lưu Quang | passive | Reflect cùng ngân sách, không tự thêm hit. | Delta gốc ×2; tempo/reflect ×1.5 |
| tmb.skill.sword.ho_kiem.innate | Hộ Kiếm Chân Ý | innate | Dẫn xuất Chủ Đạo; giữ giá trị nguồn. | Không cấp riêng |

### Builds and AI (M18)
Keep 1 basic+1 mobility+4 actives+1 ultimate+5 passives; derived innate; 1 main+2 aux technique. Within one full branch all slots may be filled; choice is focus (signature vs broad), branch/lineage, earned technique and equipment, priorities and teammates. No extra slot or universal resource. Use preset role controls:
- Ngự Vân Du: ranged reliable pressure/retarget valid threat, fall back to normal range if no opportunity; Kiếm Trận: prioritize real aligned/clustered targets; if split, use single-target, never fake extra hits. A/B compatible technique and source node only.
- Sát Đoạn Ảnh: burst on visible opening, commit windup, never guarantee execute. Tĩnh Phong: cadence/position, alternate setup; no free action. Model finite hold8s with known opening, then fallback lawful target. Real source node may differ in CD/ratio; no manual override.
- Hộ Thiết Bích: hold formation, predict announced threat and guard eligible ally; Hồi Kiếm: choose actual mitigation/return opportunity, no recursion. If no useful guard, damage/reposition; no fake support XP. 
AI score is lexicographic safety and eligibility → imminent eligible threat/opening → role value of actual targets → cooldown/recovery → stable ID. Require current observation (telegraph), not omniscience. No extra cast while committed, cancel only via authorized engine event, no CD reset exploit, range and LOS recheck at impact. Explain “CD”, “ngoài tầm”, “chờ thời cơ”, “đồng đội không cần hộ”, “chưa học dạng”, “không đủ nguồn”. 
Build example same realm/gear: Ngự specializing ultimate for AoE vs same Ngự mastering basic for uptime; Sát focused single target can be poor against spread targets; Hộ sacrifices offense to keep team safe. Mixed team not automatically best; formation, target geometry, pressure and source costs determine. Need real PvE test, no boss changes.

### Real learning route and economy (M20)
Source R24 direct examples below are exact listed study entries; not complete access chain. 1 scheduler tick = 1 minute. Ngự active_01 Human→Immortal A→Divine A costs 240 contribution, 96 LT, 144 minutes **direct study only**, requires distinct valid practice, raw previous mastery, actual map, legal source, compatible main where runtime requires. B has own node acquisition. Rare example r21 remains 40 practices, 2500 raw mastery, 480 contribution/192 LT, 288 min. No Lv100 bypass. 
| Node | R | Distinct practice | Raw prev XP | Contribution | LT | Study min |
|---|---:|---:|---:|---:|---:|---:|
| tmb.skill.sword.ngu_kiem.active_01.human | 1 | 10 | 0 | 40 | 16 | 24 |
| tmb.skill.sword.ngu_kiem.active_01.immortal.a | 11 | 24 | 1000 | 80 | 32 | 48 |
| tmb.skill.sword.ngu_kiem.active_01.immortal.b | 11 | 24 | 1000 | 80 | 32 | 48 |
| tmb.skill.sword.ngu_kiem.active_01.divine.a | 21 | 24 | 1000 | 120 | 48 | 72 |
| tmb.skill.sword.ngu_kiem.active_01.divine.b | 21 | 24 | 1000 | 120 | 48 | 72 |
| tmb.skill.sword.ngu_kiem.ultimate.rare.a | 21 | 40 | 2500 | 480 | 192 | 288 |
Exact school/common technique Kiếm Mạch Sơ Thiên 25 contribution/8 LT/30m; Ngự Kiếm Tâm Pháp 50/15/60m, predecessor common and 10 practice. Source technique `combat_effects_enabled=false` on checked candidate, do not claim effect active without consumer check. Existing technique mastery stages 0/100/400/1000/2500 separate, no duplicate family bonus. Study route sums in model are only listed direct costs, not complete affordability. No assumptions about income or dropped loot. Mastery activity costs existing time/eligible sources, no new prices. 60 hours dedicated practice instead of Chuyên Tu foregoes 3.6m base additional Tu Vi before factors; ambient still valid, no duplicate EXP. Also consumes one disciple's work/production capacity; loss of wage/stock depends actual Save, not invented. In combat practice many families can progress concurrently through distinct action/interval credits, but no in-sect training while hunting.
Transmission: archive unlock availability only; mentor cannot transfer own Lv100/rare ownership, dead/expelled mentor no free mastery. Proposed catch-up for new disciple who actually owns a family: 2× qualified practice until min(60, qualified mentor level−20); mentor must know same family/current legal form, be available, funded and authorized. At mentor100 cap60; no XP on inactive timer and no free initial level. Model upper benefit: Lv40 active normally 34.4 qualified h, fully eligible 2× halves that; Lv61+ normal. Actual source `formation_mentor_for` is Formation-only paid study, **not a generic Sword training consumer**. Sword catch-up is design-only HOLD until separate lawful scheduling and economic review, reuse existing archive/learning, no invented new fees or production job. No price/loot/XP changes or paid route grant. New recruit cannot learn a higher form without realm/source; can become proficient in starter forms through real practice. Mentor cannot be both working and training; preserve one main job for both.

### Migration contract (future, not now)
Keep existing node mastery_xp/level, personal study, mastery_cast_receipts and compacted ranges, predecessor truth and cold reload bytes. Proposal one event log with legacy prerequisite evidence and normalized family progression view; **not two independent reward grinds**. Deduplicate exact root receipt by disciple/family/encounter/action, verify copied/transmitted rows not counted twice, preserve already acquired form and old level evidence; no blanket conversion of raw XP to normalized XP if duration/receipt provenance missing. Migration must preserve old gate truth, show audited family starting level no less than confirmed existing display-level evidence if owner approves, record ambiguities as HOLD rather than loss or fabricated grant. Versioned migration and replay tests require separate Save permission; none here. 
Key source debt: current cast mastery level cap12/3, raw gate1000/2500, derived innate no learned record, linked/detached settlement, historical receipt limits/compaction, root mastery factors. Need reader inventory (learning, UI, combat, save, AI, archive) before implementation.

## 5. M21: advanced power semantic contract
- Pháp Thân: Body12 anchor, actual owned state, finite, no free HP from toggle; Kiếm Cốt motif only. Not universal TuVi12, no third EXP.
- Pháp Tướng: TuVi15 anchor. Sword manifestation visual by default, OWNER_STATE/TRUE_SUMMON only after real consumer; decorative blades never extra actor/hit. 
- Pháp Vực: TuVi18 anchor. Ngự B finite zone candidate (center, geometry, owner, radius, ticks, target cap, entry/exit, expiry); Sát uses windows, not forced domain; Hộ finite protective zone candidate. Trận Tu retains placement/team superiority. No permanent zone or XP aura. 
- Pháp Tắc: TuVi21+, existing authorized event only, finite source/trigger/ICD/max/tier/counterplay. Ngự possible bounded retarget, Sát possible bounded opening exploitation, Hộ actual mitigated amount reflection; no armor deletion, boss bypass or infinite triggers. R25/R29 actual technique stages, rare source gate independent. R30 Chứng Đạo records existing history + learned path, not a new bar/slot or free cap.
- Each W01 node must declare cast/start/release/impact/recovery/CD, target geometry, event root, hit total vs per hit, passive applicability, AI fallback and VFX semantics. Maintain 30 hunters/40 monsters/6 summons, default AoE cap3 and party≤6 unless explicit later approval. VFX HOLD, visual count not hit count. 
UI: show family Lv and next progress on node, acquired forms tabs/lineage lock/real gate explanation, role preset, one salient skill magnitude and cooldown, next mastery milestone; avoid 12 parallel mandatory tasks. UI contract only.

## 6. M22: actual paper model execution and test limits

Reproducible model `TMB_MASTER_GAME_DESIGN_LAB_MODEL_20261207.mjs` uses three exact source catalogues and progression table; result JSON stores 360 combinations (3 branches × 5 legal generation/lineage pairs × 4 scenarios × 3 levels × 2 policies), 6 signature/basic focus comparisons, 30 realm rows, costs, curves, and assertion evidence. All numbers are **paper simulation**, not Godot/Web, not damage engine, not source consumer proof. Fixed target distances (single/cluster=2, ranged=6), .25 step/1.5 action factor/.75 recovery, explicit projectile delay, cooldown once; 120s; no HP/death/movement/crit/resist/gear/technique/passive or boss simulation. Damage output is sum of normalized source packet coefficients per eligible target under assumed per-target ratio, not DPS or actual HP. Guard applies max-overlap to one eligible protected target; only a telegraph observable up to 2.5s before hit. No simulated resource payout. Actual engine may use different basic timing, target selectors, line/circle geometry, guard resolution or competing actors; these must be tested before gameplay.
| Lv100 Human, tactical | Single packet sum | Cluster packet sum | Range6 packet sum | Telegraph prevented |
|---|---:|---:|---:|---:|
| ngu_kiem | 267.26 | 448.78 | 184.76 | 0 |
| sat_kiem | 277.5 | 335.8 | 0 | 0 |
| ho_kiem | 184.5 | 224.5 | 0 | 70.04 |
| Human same realm/source | Lv1 single | Lv100 single | Ratio | Only ultimate Lv100 | Only basic Lv100 |
|---|---:|---:|---:|---:|---:|
| ngu_kiem | 76.94 | 267.26 | 3.47 | 112.94 | 126.44 |
| sat_kiem | 79.05 | 277.5 | 3.51 | 122.25 | 128.55 |
| ho_kiem | 61.5 | 184.5 | 3 | 61.5 | 123 |
| Telegraph scenario Lv100 | Policy | Total normalized damage | Damage during openings | Prevented damage | Cast actions |
|---|---|---:|---:|---:|---:|
| ngu_kiem | ready | 273.04 | 31.08 | 0 | 68 |
| ngu_kiem | tactical | 267.26 | 34.74 | 0 | 66 |
| sat_kiem | ready | 280 | 33.3 | 0 | 63 |
| sat_kiem | tactical | 280 | 69.8 | 0 | 63 |
| ho_kiem | ready | 162.8 | 21.7 | 28.153 | 71 |
| ho_kiem | tactical | 172.8 | 16.7 | 70.04 | 66 |
Tradeoffs: range6 is static and intentionally does not simulate movement; Sát/Hộ need real reposition and cannot be declared unviable in field. Guard opportunity cost of using defensive actions is real, but team survival not modeled. Sát finite ultimate hold may improve window damage while reducing total throughput; check both, not force tactical winner. Same-source Lv100 scaling is strong but no new hits/range/CD changes. Paper model does not prove A/B identity sufficiently distinct from coefficients; W01 author behavior and actual consumer evidence still needed.
Actual assertions: 12/12 passed:
- 183 unique node IDs, 35 families, 6 common, 3x59: PASS (paper/static only)
- all parent IDs resolve within school: PASS (paper/static only)
- 160 R24 routes + 23 other nodes: PASS (paper/static only)
- 30 realm rows and frozen total: PASS (paper/static only)
- XP monotonic, level 100 exact: PASS (paper/static only)
- no extra cooldown or hit scaling by mastery: PASS (paper/static only)
- guard never crosses 55% proposed cap on tested base guards: PASS (paper/static only)
- unlearned successor cannot be inferred from family XP: PASS (paper/static only)
- single root id dedup: PASS (paper/static only)
- catch-up no free levels and capped at 60: PASS (paper/static only)
- passive residual no mastery immunity: PASS (paper/static only)
- normalized damage does not multiply target cap: PASS (paper/static only)
Negative scenario contract still open beyond model: six allies competing for guard, moving target during projectile, cast cancel/death, actual effective heal/absorb, passive bucket, linked/detached identical, migration replay, 30-hunter budget, true source learning transaction, economy affordability, boss unchanged byte/behavior, human Web UI. Do not mark these PASS. No runtime work authorized.
## 7. Proposed decision register (not owner lock)
| ID | Choice | Candidate |
|---|---|---|
| M15 | C | 100 cấp mỗi họ, chia sẻ thế hệ, node ownership/lineage riêng. Derived innate không cấp học. |
| M16 | C | XP theo cơ hội hợp lệ có chuẩn cadence; curve 100000 × ((L−1)/99)^1.65; 120/120/160/180/140 qualified giờ ứng viên. |
| M17 | C+ | Từ bỏ 20%; basic ×2.5, active damage ×4, ultimate damage ×5; passive delta ×2, tempo/reflect ×1.5; guard saturation 55% ứng viên, không hạ nền cao hơn; utility riêng. |
| M18 | C | 12 ô M10, 1+2 công pháp; lựa chọn Chủ Đạo/lineage, focus, ưu tiên AI có lý do, finite hold; không thêm slot. |
| M19 | C | 30 cặp cảnh giới, tiến hóa 1/11/21, công pháp 21/25/29, nâng năng lực có nguồn; không hard-gate mastery theo cảnh giới. |
| M20 | C | Archive không phải mastery cá nhân; catch-up 2× chỉ thực hành đủ điều kiện, ≤min(60, mentor−20), giữ một job và kinh tế; mentor Kiếm chưa có consumer, HOLD. |
| M21 | C | Pháp Thân actor-state; Tướng visual/state/actor; Vực finite; Tắc bounded; Chứng Đạo history; không sửa Boss/Core. |
| M22 | C | Một school 183 node/35 family static audit, paper model test, review từng W01 report trước lock; không runtime acceptance. |
Owner next: approve or adjust M15–M22, especially M17 strength and M16 time; reconcile Sát/Hộ source labels explicitly. Then update W01 three branch briefs, finish 183 per-node authored consumers and legal learning chains, review cross-branch before additional schools. No parallel runtime or art queue, no new product. 
