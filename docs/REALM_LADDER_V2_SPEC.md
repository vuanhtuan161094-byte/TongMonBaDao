# REALM LADDER V2 — TÔNG MÔN BÁ ĐẠO

Date: 2026-10-07
Status: **DESIGN LOCKED — NOT IMPLEMENTED**

Purpose:
- define one canonical long-form realm ladder for Tu Vi and Luyện Thể;
- keep both progressions equal in length while preserving independent growth;
- provide one shared level coordinate for future map/reward/content scaling.

This document locks realm names/order and 10-floor structure.
It does not implement cultivation/breakthrough/runtime migration.

---

# 1. Shared structure

Both Tu Vi and Luyện Thể use:

- **30 đại cảnh**;
- **10 tầng per đại cảnh**;
- therefore **300 progression floors per track**.

The 30 realms are organized into three macro stages:

1. **Nhân Giới** — realm 1..10;
2. **Tiên Giới** — realm 11..20;
3. **Thần Giới** — realm 21..30.

These are progression bands, not hard travel locks by themselves.

Global floor coordinate:

`global_floor = (realm_index - 1) × 10 + floor`

where:
- `realm_index = 1..30`;
- `floor = 1..10`;
- `global_floor = 1..300`.

Tu Vi global floor and Luyện Thể global floor are separate values.

A disciple may have very different progress on the two tracks.

---

# 2. Tu Vi — 30 đại cảnh

## Nhân Giới — 1..10

| # | Tu Vi |
|---:|---|
| 1 | Phàm Nhân |
| 2 | Luyện Khí |
| 3 | Trúc Cơ |
| 4 | Tử Phủ |
| 5 | Kim Đan |
| 6 | Nguyên Anh |
| 7 | Hóa Thần |
| 8 | Luyện Hư |
| 9 | Hợp Thể |
| 10 | Đại Thừa |

Transition direction:
- after Đại Thừa tầng 10, the ascension transition may use an explicit **Độ Kiếp** event/system;
- Độ Kiếp is not a 31st realm in this ladder.

## Tiên Giới — 11..20

| # | Tu Vi |
|---:|---|
| 11 | Nhân Tiên |
| 12 | Địa Tiên |
| 13 | Thiên Tiên |
| 14 | Chân Tiên |
| 15 | Huyền Tiên |
| 16 | Kim Tiên |
| 17 | Thái Ất Kim Tiên |
| 18 | Đại La Kim Tiên |
| 19 | Tiên Vương |
| 20 | Tiên Đế |

Transition direction:
- Tiên Đế tầng 10 -> Thần Giới may later use an explicit Thần Kiếp/ascension event;
- the event is not another realm.

## Thần Giới — 21..30

| # | Tu Vi |
|---:|---|
| 21 | Thần Nhân |
| 22 | Chân Thần |
| 23 | Thiên Thần |
| 24 | Thần Quân |
| 25 | Thần Vương |
| 26 | Thần Hoàng |
| 27 | Thần Đế |
| 28 | Thần Tôn |
| 29 | Hỗn Độn Thần |
| 30 | Sáng Thế Chủ |

Sáng Thế Chủ tầng 10 is the current V2 ladder endpoint, not a promise that future content can never append beyond it.

---

# 3. Luyện Thể — 30 đại cảnh

Luyện Thể is a separate progression track.
Realm rows are aligned by broad content/power band with Tu Vi but do not require equality.

## Nhân Giới — 1..10

| # | Luyện Thể |
|---:|---|
| 1 | Phàm Thân |
| 2 | Luyện Bì |
| 3 | Luyện Nhục |
| 4 | Dịch Cân |
| 5 | Đoán Cốt |
| 6 | Thông Mạch |
| 7 | Tôi Tạng |
| 8 | Luyện Huyết |
| 9 | Khai Khiếu |
| 10 | Linh Thân |

Note:
- `Luyện Huyết` is intentionally used instead of `Hoán Huyết` to avoid collision with the Huyết Mạch V2 replacement mechanic named Hoán Huyết.

## Tiên Giới — 11..20

| # | Luyện Thể |
|---:|---|
| 11 | Kim Thân |
| 12 | Pháp Thân |
| 13 | Huyền Thân |
| 14 | Thánh Khu |
| 15 | Tiên Khu |
| 16 | Chân Thân |
| 17 | Bất Hoại |
| 18 | Thái Ất Kim Thân |
| 19 | Đại La Kim Thân |
| 20 | Đế Thân |

## Thần Giới — 21..30

| # | Luyện Thể |
|---:|---|
| 21 | Thần Khu |
| 22 | Thần Cốt |
| 23 | Thần Mạch |
| 24 | Thần Tạng |
| 25 | Thần Tủy |
| 26 | Thần Khiếu |
| 27 | Thần Thể |
| 28 | Bất Diệt Thần Thể |
| 29 | Hỗn Độn Thần Thể |
| 30 | Sáng Thế Thần Thể |

Sáng Thế Thần Thể tầng 10 is the current V2 body-training endpoint.

---

# 4. Alignment rule

Same row means:
- similar broad content band;
- useful for map recommendations and content planning.

It does NOT mean:
- Tu Vi must equal Luyện Thể;
- one track hard-locks the other;
- a character below the recommended body realm cannot enter a map.

Examples:
- Kim Đan 7 + Đoán Cốt 3 is valid;
- Trúc Cơ 2 + Đoán Cốt 10 is valid;
- Sáng Thế Chủ 5 + Hỗn Độn Thần Thể 8 is valid.

Map access/viability is governed by actual combat and expedition rules, not a hidden equality requirement.

---

# 5. What this lock does not decide

Still separate/future:
- exact Tu Vi EXP curve;
- exact Luyện Thể EXP curve;
- ~~exact Realm/Body Core ATK/DEF/HP tables~~ — **subsequently locked on 2026-10-09** by `docs/DV2_REALM_BODY_COMBAT_CURVES_V1_PROPOSAL.md`: `G(r,f)=1.65^(r-1)*1.03^(f-1)` and Realm/Body base rows. Actual V2 gameplay migration still pending;
- exact Tu Vi breakthrough chances beyond already approved breakthrough laws;
- exact Luyện Thể major-breakthrough material recipes;
- ascension encounter content;
- map-by-map recommended floor values.

Those systems must consume this 30×10 ladder rather than create another realm ordering.

## D15 — TOTAL GAME PROGRESSION — OWNER LOCKED 2026-12-03

TOTAL GAMEPLAY DEPTH DESIGN / G05–G07 / PR72 / ONE GAME / WEB ONLY. Design only.

| ID | Owner decision |
|---|---|
| 266B | Bắt đầu với một đệ tử duy nhất. |
| 267C | Mở theo cấp công trình, thành tựu, nhân lực và điều kiện riêng của hệ thống. |
| 268C | Giữ bảng EXP đã khóa; cân bằng lại các nguồn thu EXP, chỉ sửa bảng khi có đánh giá và phê duyệt riêng. |
| 269C | Tăng năng lực tích lũy thông qua công pháp, sản xuất, đan dược, PvE và cơ duyên hợp lệ. |
| 270C | Xây dựng các kịch bản phát triển phổ thông, tối ưu và đầu tư nhân tài; đánh giá thời gian theo từng mốc. |
| 271C | Giữ bảng xác suất, bù thất bại, Đột Phá Đan và quyền thao tác trực tiếp của Tông chủ. |
| 272C | Giữ tiến trình độc lập, có điều kiện vật liệu và thử thách riêng, không sao chép RNG Tu Vi. |
| 273C | Có Độ Kiếp hoặc sự kiện phi thăng riêng cho đệ tử đủ điều kiện; không thêm đại cảnh thứ 31. |
| 274C | Có Thần Kiếp, điều kiện và thử thách đặc trưng; bảo toàn đầu tư và lịch sử hợp lệ. |
| 275C | Mở tuyến và nội dung mới theo điều kiện; vẫn giữ bản đồ cũ và giá trị hệ sinh thái. |
| 276C | Đánh giá năng lực tổ chức, kinh tế, nhân tài, truyền thừa, cơ sở vật chất và lãnh địa. |
| 277C | Giữ luật tuyển dụng V2, cho phép bồi dưỡng bằng cơ sở sản xuất, truyền thừa và tài nguyên đã tích lũy. |
| 278C | Cho phép khác biệt rất lớn về tốc độ, chuyên môn và hướng phát triển; giữ khả năng cải tạo dài hạn. |
| 279C | Có mốc tu luyện, luyện thể, nghề nghiệp, công trình, truyền thừa và thành tựu Tông Môn. |
| 280C | Có nhiều đường hợp lệ cho tiến trình cơ bản; bảo lưu thử thách và nguồn riêng cho nội dung hiếm. |
| 281C | Tiếp tục các hoạt động đủ điều kiện theo thời gian thực và giới hạn offline được thiết kế; không cấp chiến thắng PvE giả. |
| 282C | Liên kết thọ nguyên với tốc độ trưởng thành, cảnh báo, kéo dài tuổi thọ và cơ chế truyền thừa D03. |
| 283C | Tiếp tục tối ưu nhân tài, công pháp, nghề nghiệp, bảo vật, lãnh địa và thử thách cao cấp trong thang cảnh giới hiện hành. |
| 284C | Có mục tiêu phát triển Tông Môn, nhân vật, bộ sưu tập truyền thừa, sản xuất và chinh phục nội dung. |
| 285C | Đánh giá chu trình thực tế, thời gian, nguồn cung, tiêu thụ, nhân lực và các nút thắt ở từng giai đoạn. |

Cross-system reconciliation:
- NewGame starts with exactly one disciple (266B supersedes conflicting multi-disciple initial templates). Existing saves and dev/test fixtures are not reset. Initial identity/generation follows production V2 Phàm Nhân tầng 1 and zero Tu Vi; initial resources, building availability, recruitment funding, tutorial and rescue sequence require a closed one-disciple start scenario. Do not assume free starter buildings or new starting capital; audit existing NewGame first.
- Preserve both independent 30x10 ladders, exact DiscipleProgressionBalanceV2 integer tables, minor-floor auto advancement, 29 Tu Vi gate chances, same-gate pity, failure and max-three eligible pills, D03 direct owner major Tu Vi action. Body gates retain distinct deterministic eligibility/commit authority unless explicitly revised; no copied Tu Vi RNG. D13 234C direct kill and Tinh Nguyen budgets independent of natural gain; preserve 1000 base/minute and Chuyen Tu x2. No unauthorized numerical change. Exact source rates and milestone pacing remain open; 268C requires separate approval for altering requirements.
- Ascension and Thần Kiếp at transitions 10->11 and 20->21 are explicit content conditions, not new realms, roster-wide forced moves, lost skills or reset identity. Existing base gate chance and deterministic receipt remain authoritative; exact relationship/order between trials and chance, costs, failure and retries need content design. Ordinary map access remains soft; route and specific-event requirements remain valid. No invented mandatory Boss kill for basic progression.
- D01–D14 apply to unlocks, economy, infrastructure, training, physical logistics, unique rewards and independent professions. Sect size/level is not global combat bonus. Preserve V2 recruitment, no permanent birth-quality ceiling, old regions/materials remain useful. NewGame viability must include one-main-job constraint and a funded route to recruit second disciple; no circular dependence on a second worker to unlock first income.
- 281C authorizes design direction for bounded eligible offline progression, not unrestricted elapsed-time rewards. Define eligible activity, cap, clock/rollback handling, pending owner decisions, actual consumption and exact-once continuation before implementation. Offscreen and closed-client offline are distinct; no automatic fake PvE wins or boss rewards. D03 lifespan and rebirth remain content-gated; no forced loss or free resurrection.
- Endgame remains 30 realms in both tracks. No prestige reset, extra realm or generic unlimited currency/XP. Benchmark ordinary, optimized and invested-specialist progression with explicit measured or assumed rates and source/sink/capacity constraints. Time-to-milestone forecasts must distinguish simulated and wall-clock time, and include gate waiting, supply, rest and interruptions.
- No gameplay, Save migration, balance, asset or release change authorized. D16 TOTAL DESIGN & DATA CLOSURE uses existing docs/design/TMB_DESIGN_COMPLETION_MASTER_20261118.md as sole consolidated index; record all D01–D15 locks, remaining detail/data blockers, cross-system dependency and exact evidence scope. Do not claim full design closure merely from 285 approved direction decisions.


## D16.1 — ONE DISCIPLE START — source-backed design contract

Date 2026-12-03. Source audit HEAD 6c6de9bb67f12d8348ce90fcc244dea0c3fe44be. D15 266B is authoritative: production NewGame exactly one disciple. No gameplay code in this contract. Preserve existing assets/capital as the conservative migration design, not new free grants. Factory path not recovered in this audit; historical test and current source observations below must be reconciled at implementation.

### Existing evidence and start contract
- Historical real NewGame test `godot/tests/presentation/tri_facility_recruited_hs09_flow_test.gd` explicitly asserts 6 owned / 8 capacity, Hall Lv1 and one existing Residence, a positive starter Chiêu Mộ Lệnh count, and genuine recruit 6->7. It is a regression of the old start, not acceptance of D15. The second house is optional for the first recruit, even more so with one starter. Preserve existing valid Residence and physical capacity; do not charge second-house construction for roster 1->2. Starter exact inventory/token count and actual factory flags require source retrieval. GP-ECO-R12 records 500 LT starting treasury; retain that existing configuration unless verified otherwise. Do not mint extra money or seed inventory. 
- `BuildingSystem.initialize` initializes existing mine, forest, alchemy hall, spirit field and guidance platform Lv1 when workforce enabled and missing; body training is separate live initialization. Keep actual existing initialized assets, do not grant new D08 buildings simply because designed. 
- `RecruitmentSystem.accept_candidate` checks existing candidate, current capacity, unique ID and V2 birth profile; initializes V2 progression (1,1,1,1), assigns a bed, records existing prestige and removes candidate exactly once. No LT debit in that acceptance function. Do not invent flat 1500 LT recruitment charge. Token generation path debits one existing token, not money at acceptance; preserve separately authorized token acquisition.
- `guidance_base_daily_arrivals_for_level(1)=5`, `_begin_guidance_day` generates free bounded candidate arrivals, queue cap 30, no enhanced charisma if no eligible main guide. Thus primary no-token start can use normal free candidate if Guidance enabled; no need for a second guide to generate baseline arrivals. Exact NewGame flag and day snapshot startup order must be verified; do not prepopulate synthetic candidate. Paid token route is optional, consume only on actual accepted order-generation transaction and avoid wasting when queue full. No guaranteed rare recruit, no reroll.
- `Eco01OriginVein` at actual Hall: JOB_TICKS=60, COOLDOWN_TICKS=1440, GROSS_STONES=1000. Worker must be present, uninjured, free of other jobs; current code checks sect region, not physical arrival. Future D01/D05 consumer must add real arrival before 60 active minutes. Next start earliest last_paid_tick+1440; next finish adds another 60 plus travel, so do not assume fixed 1000/day guaranteed. Base wage 2 from existing policy if payable; reserve/unpaid liability preserved. Each completed valid job creates one gross receipt and actual wage receipt; cancellation pre-completion yields zero. Cash source is independent of NPC and tax. First cycle from 500 gives 1498 treasury and +2 personal if wage paid, no other activity; from 0 gives 998 and +2. Total currency increases exactly 1000. No parallel producer job or guiding job.
- NewGame founder uses actual production V2 birth generation, Phàm Nhân1 + Phàm Thân1 zero EXP, one unique ID, valid bed. No exceptional pre-trained founder, extra free equipment or automatic major gate. Old saves and explicit multi-worker QA fixtures are preserved.

### Sequence (no invented travel durations or new monetary rates)
| Stage | Actor/transaction | Condition and outcome |
|---|---|---|
| S0 | Create sect and one real founder | Existing start assets validated; free bed, actual Hall/Guidance access; record existing balances and tokens. |
| S1 | Inspect ordinary Guidance arrivals | Existing day-scoped baseline, no guide needed for ordinary quota; if queue available choose a valid candidate. No mandatory currency spend. |
| S2 | Recruit second disciple | Accept existing valid candidate and allocate real bed, count 1->2; unique birth ID and candidate removed. If queue empty, await genuine arrival or use existing token; not fabricate candidate. Can occur before first vein payout; capital is optional preparation, not a prerequisite invented here. |
| S1A (capital route, before or after S2) | Founder travels to Hall, works 60 active minutes, settles vein | From 500 to 1498 if wage paid and no other flows. At zero LT, same route 0->998. During job no mining, planting, study, teaching or PvE. Natural Tu Vi is still one elapsed-time source. |
| S3 | Two disciples, distinct jobs | One performs real ore/wood production with existing carry path, other plants or works elsewhere; actual wage, seed, job and local stock checks. D08 autonomous crop growth releases planter in future. No forced second Residence. |
| S4 | Expand within beds | Accept only eligible existing arrivals or authorized tokens, reassess food, work slots, budgets and real idle/free workers; no guaranteed number per day. At 8/8, additional house requires genuine existing quote, parcel, inputs/time and Hall limit before recruitment. |
| S5 | First safe PvE/gear/medicine | Only after real readiness and viable return route; not mandatory for second recruit. Do not gate first income on combat or new forge. |

### Reference economic arithmetic and starter safety
Historical default cash quote for a new Residence is 40 wood +30 ore +500 LT in prior real test; use actual live quote at the transaction, not old test fixture or future 649000 LT pilot. Given 1498 after one vein, 500 LT residence debit leaves 998 before other costs, conditional on actual wood/ore and permissions. Keep reserves for seeds, wages and needs; no automatic second house at two disciples. Existing ordinary mine/forest labor starts without seed fee; current default two-item base batches and default 2 LT wage are source facts not future D08 output balance. Historical seed charges 3/4/14 LT and D07 seed stock migration require reconciliation. If NPC present, existing market cap 20/day baseline for roster <30 (subject to buyer and policy), 8 LT/Thanh Thiết, 2 LT/Linh Mộc; cannot treat quote or quota as earned income. No forced sale, no negative treasury. R1/R2 pilot LT2/W2/T2 remains gated.

### Implementation acceptance and unresolved inputs
- NewGame count exactly 1, valid production birth, housing, Hall and genuine Guidance; no old save mutation or duplicate initializer grant. Audit actual factory paths, flags, starting stock/token count, initial locations, and any per-roster starter allocation. Existing free-arrival path is code-backed, not verified on one-founder runtime.
- Prove candidate arrival and acceptance 1->2 without money, injected candidate or capacity override. Include a zero-token and zero-treasury path, valid day boundary, queue full handling, cancel/reload and no second house. Do not require the founder to be simultaneously guiding and working. If D02 needs or Injury make founder unavailable, preserve valid recovery route; exact early food/rest/recovery cost not yet known, so cannot guarantee universal no-softlock.
- Prove actual first vein 60 active ticks after arrival, preserved 1440-tick post-settlement cooldown, one gross and wage receipt, zero-LT case, no duplicate on reload; record paid vs due. Verify gate flags, paths and starting configuration rather than assume historical QA applies.
- D16.1 design sequence and conditional funding arithmetic established. Factory verification, precise D02 early maintenance, exact travel durations, starter inventory and one-save runtime gate remain OPEN. Do not call D16.1 fully closed, alter balance or code in this turn.
