# Kiếm Tu — BALANCED CINEMATIC COMBAT & SWORD VFX MASTER DESIGN (BC01)
2026-12-14 16:12 ICT | source review 85e079ad5a70b324f583d496e15472cf2cb6e8ee | write base 9798c303671f31179eae573c742aa23bbb40918d | OWNER_SELECTED BC01–BC04=B, DESIGN ONLY.

## 1. Owner decision
Owner: “Chốt thiết kế BALANCED CINEMATIC COMBAT: BC01=B, BC02=B, BC03=B, BC04=B. Đồng bộ SWORD VFX MASTER DESIGN, ghi quyết định vào repository, chưa sửa runtime, giữ mọi LOCK.”
- BC01=B: F01 body action moderately increases to .65/1.25/1.80s; F10 retains .75/1/1.25s; other selected cards retain existing timings.
- BC02=B: F10 independent choreography nominally ends 1.90/2.50/3.50s including cosmetic tail; no extra action slot, target, hit or damage.
- BC03=B: only lawful explicitly eligible preparation can be shortened by cast speed; attack speed and cooldown recovery remain independent. Flight, fixed phase intervals, state lifetime and visual tail are not scaled. No universal cast speed floor selected; .35s F10 example was illustrative. Actual source mapping and skill minimums OPEN.
- BC04=B: settle skill timeline and art brief first, then scoped reusable asset batch. CHG01 HOLD, not a prerequisite to other work. No general production approval.

Authority: [decision register](../../../decisions/README.md#combat-decision-reset--owner-2026-12-12), [CF02](../../TMB_COMBAT_FOUNDATION_DESIGN_CF02.md#12-owner-acceptance--2026-12-12-0957-ict), [Sword dossier and exact card links](sword/README.md). Only selected F01/F10 timing overrides the existing selected mechanics. Preserve coefficients, RNG, elements, reach, geometry, paid phases, cooldown, learning/source, retained earlier whole forms, target eligibility, typed statuses, loot/XP/Save and transaction rights. No cap-three AoE restoration. Keep ONE GAME, ONE STUDIO, Save v5, economy/progression/+25, PR72 draft, VFX/native/PvE HOLD. No runtime, code, data, asset, workflow, Save, merge or Codex Cloud permission.
Exactly 12 selected E,F01,P02,F03,P04,F05,F06,F07,P07,F08,P09,F10. F11 OPEN, P12 direction only, 15 others SWR06 candidates. Earlier anonymous slot lists, mistaken 13 selected/P12 Nhân, old P07 charge-count, P09 movement/extra attack, F10 non-Kim damage, and fixed legacy branch topology are not current authority.

## 2. Clock and event separation
Simulation seconds, not GIF/frame/wall duration. N/T/S = Nhân/Tiên/Thần. A body occupation; R release timestamps from actual commitment (or exact event); E elapsed from first actual release to last lawful paid settlement; V cosmetic tail after corresponding impact/expiry, CD from authorized event. Persistent state duration recorded separately from body/root lifetime. V cannot delay the next body action or emit damage. Released lawful effects settle independently; invalid unreleased phases cancel per exact card. No phantom impacts, extra roots, rerolls, backlog attacks or waiting for decorative VFX.
E: I=max(.25,T0/(1+AS)), T0 1.8/1.6667/1.5517, primary .4I; authorized projection .64I; recovery at I. Vô Ảnh uses its own entire selected profile. P04 only legal next-root timing/children. CDR: base CD/(1+valid cooldownRecovery), once if authorized; not all passive gates. Cast speed: p'=p/(1+valid castSpeed) for approved eligible prep only, subject to skill-specific minimum pending; shift dependent release timeline by prep delta, preserve authored recovery, interphase and flight offsets. Never turn current example into a new cap. Fixed reaction/self-state/mobility/F08 timing unchanged absent explicit source/card approval. Playback x1/x2/x3 does not rewrite authored simulation times.
AI: use expected useful damage, real coverage, survival/interrupt needs, not cast-on-ready or cast-for-art. Prior learned whole forms legal where selected. Detached effects keep root/source/gen and paid budgets. Scheduler precision audit required (.25 existing world tick versus fractional releases); no rounding into extra hits or economy clock change. Exact event ordering and Save replay remain separate runtime gates.

## 3. Twelve selected records
A/R/E/CD unchanged except BC01/02. V values design budgets, not gameplay. Actual contacts may be earlier/later than nominal target. At Lv100 unless noted.

|ID|A N/T/S|R N/T/S or event|E/state|V N/T/S|CD/gate|
|---|---|---|---|---|---|
|E Thường thức Kiếm Tu|I|primary .4I; lawful projection .64I|actual contacts/flight|.12/.16/.20|I|
|F01 Liên Kiếm Phá Giới|.65/1.25/1.80|.30 / .30,.65,1.00 / .35,.65,.95,1.25,1.55|actual swept base and lawful child contacts|.45/.40/.65|6 first release|
|P02 Kiếm Huyệt|0|actual mark/grant/spend|partial inactivity5; full8 at100; same-sequence payout|.20/.25/.30|exact event|
|F03 Yến Hồi Kiếm Bộ|.60/.80/1.00|.10; actual path .10–.50 / .10–.40–.70 / .10–.35–.60–.85|movement .40/.60/.75; reserve 1.5/2/2.5 after recovery; separate lawful reserve action|.20/.25/.30|9/8/7 first release|
|P04 Kiếm Tâm Thông Minh|0|actual E primary; qualifying children +.05 or +.05/.10 or +.03/.06/.09/.12/.15|FULL4/5/6; real child flight speed20; no new root|.12/.15/.18|state gate, no rest CD|
|F05 Hoành Kiếm Hộ Thể|.50 all|.25 arm; return at valid guard end+.10|guard2/3/4 max; return reach3/5/7 speed20; conditional nominal release-to-return max2.25/3.35/4.45|.25/.35/.45|14/13/12 at100 arm|
|F06 Trảm Pháp Kiếm|.50 all|.12|flight centerline max .15/.20/.25; actual conditional backlash/status separate|.20/.25/.30|10/9/8 launch|
|F07 Hỏa Kiếm Nhập Thân|.50 all|.25 arm, lawful transformed E thereafter|stance4/5/6; committed E per exact F07|.35/.45/.55|24/22/20 arm|
|P07 Hỏa Tâm Tàng Kiếm|0|actual wound, tick/ignition/rare ember|wound3/4/5, ticks1s; early genuine ignition; rare finite transfer|.25/.30/.35|ICD4 actual offer|
|F08 Phi Kiếm Hồi Quang|.50 all|.15 launch; exact R2 recall|nominal lifetime incl rare1.65/2.933334/4.066667 from commit at relevant gates; E1.50/2.783334/3.916667 after release|.25/.35/.45 suggested, not separately approved|14/13/12 launch|
|P09 Lưu Ảnh Kiếm Bộ|0|actual evade/grant, later E primary|opening4/5/6 if granted; no extra attack/movement|.15/.20/.25|grant6/5/4, dodge no CD|
|F10 Bách Kiếm Quy Tông / Vạn Kiếm Ngự Lệnh|.75/1/1.25|.40/.50/.65 launch; 1.10/1.65/2.00 command; 1.45/2.05/2.75 closure|1.05/1.55/2.10 from launch to closure|.45/.45/.75|32/28/25 launch|

F01 old A=.50/1/1.50, release .20 / .20,.45,.70 / .20,.45,.70,.95,1.20. New recovery after last base release .35/.25/.25. Preserve 1/3/5 paid phases, shares, R8 and STUN100 conditional rules. Representative art target .9/1.7/2.6 total, not exact root timeout; actual travel/children can differ. Fifth Thần strike is distinct crescendo. No range frame. Earlier whole mastered form remains legal. 
F10 old launch .35/.45/.55; old command offsets .50/.75/.75; closure offsets .70/1.05/1.15 from launch. New launch .40/.50/.65; command offsets .70/1.15/1.35; closure offsets1.05/1.55/2.10. New visual ends1.90/2.50/3.50 at nominal base. Body free at .75/1/1.25. Command remains existing prepaid root decision, no body occupation. Keep R2 Kim damage, 9/18/36 visible swords,3/6/12 paid tri-sword formations, actual W/C/C' geometry, original aim, shift and target rights, speed16/18/20, phase budgets, falloff and exclusive rare outcomes. Extra time used for stage/hold only, no extra path length/reach. Preserve old path limits including nominal time-distance ceilings leg1 8/13.5/15 cells, leg2 3.2/5.4/8 (and stricter exact R2 constraints); validate actual arrival/hold scheduling before implementation. Harmless staging, no duplicate damage on arrival. Revalidate moving targets at closure. Preserve R2 dead/hard-blocked command fallback and lawful already-paid closure. No new after-death decision.
F03 reserve motion not free overlap. P02/P04/P07/P09 no cast. F05 self-only protection, F06 rapid real interruption, F07 stance vs P07 target wound distinct. F08 actual equipped weapon stays visible, normal actions after .50 independent of recall.

## 4. Seventeen other review IDs — OPEN planning only
No Nhân form for T/S-only candidates. CD and proposed E/state values are research values, not approval. P12 direction only; no independent cast. Variable E follows actual lawful travel/settlement, not a made-up time.

|ID|A N/T/S|R or event|E/state|V|CD/gate candidate|
|---|---|---|---|---|---|
|F11 Cự Kiếm Trấn Sơn|—/1.10/1.25|—/.55/.65|impact + push max .25/.30|.45/.55|16/14|
|P12 Ngự Kiếm Thức|—/0/0 extra|separate lawful ordinary profile|Thủy flight|.16/.20|ordinary I|
|F13 Thiên Cương Kiếm Luân|—/.65/.80|—/.40/.50|ward5/6|.30/.40|18/16|
|P14 Lưu Quang Chuyển Kiếm|—/0/0|eligible redirect|remaining paid flight|.12/.16|4/3|
|F15 Thiên Hà Kiếm Vũ|—/.75/1.00|—/.50/.65|rain4/5, paid pulses|.50/.60|24/22|
|P16 Lôi Ấn Dự Kiếm|—/0/0|grant/spend|seal3|.20/.25|6/5|
|P18 Hộ Chủ Tiên Kiếm|—/0/0|eligible endangered target|flight + ward3/4|.25/.35|10/8|
|F19 Vạn Kiếm Thiên La|—/.75/.95|—/.45/.60|emitter life6/8|.50/.60|28/25|
|F20 Nhất Kiếm Đoạn Thiên / Khai Thiên|—/1.25/1.45|—/.80/1.00|decisive path/contact|.55/.70|32/28|
|F21 Vạn Kiếm Lao|—/—/.90|—/—/.60|boundary life5|.50|26|
|P22 Kiếm Tâm Phản Kiếp|—/—/0|eligible defense|paid response|.35|5|
|P24 Vô Tướng Kiếm Linh|—/—/0|eligible manifestation|actor8–12|.40|18|
|P26 Trảm Phúc Kiếm Ấn|—/—/0|buff offer/spend|reserve4|.20|8|
|F27 Hư Không Vạn Kiếm|—/—/1.80|first .25, exact phase windows OPEN|six cuts + terminal|.50|30|
|P28 Kiếm Tôn Thế Mệnh|—/—/0|prelethal event|immediate prevention, reserve8|.45|30 successful save|
|F29 Vạn Cổ Kiếm Vực|—/—/1.10|—/—/.70|field6, five paid law swords|.70|40|
|P30 Vạn Kiếm Tuyệt Mệnh|—/—/0|grant/consumption|reserve5|.45|18|

## 5. SWORD VFX MASTER DESIGN — proposed art binding (not final asset approval)
Use existing Korean Art Bible and original xianxia forms: clear focal shape, semitransparent body with local bright core, darker inner contrast, internal flow and erosion, alpha mass plus restrained ADD, actual weapon anchoring/geometry, no range frame. Jeong Sung Won source reel directly inspected; 뚜꾸리 2021 written report, 2022 metadata only. No third-party footage or asset imported.
Palette proposals (shadow/body/bright/accent): Kim #485768/#AFC3D5/#F9F9F2/#D8B67C; Mộc #174A3A/#329B71/#83D9A5/#E3FFEB; Thủy #163D72/#307FC5/#71DAF2/#EFFCFF; Hỏa #711D26/#E43D25/#FFA348/#FFF0CF; Thổ #493A2D/#996B37/#D1A35E/#F9E2B1; Lôi #38216E/#7255CC/#BDB1FF/#F6F0FF (conditional, no new elemental cycle). Different materials/motion, not tint only: Kim sharp/metal; Mộc jade/life flow; Thủy liquid; Hỏa flame; Thổ grounded force; Lôi sharp local branches. Separate neutral alpha/body/core/accent. 
Art-library IDs (proposed, not runtime): K01 Bạch Kim Linh Kiếm, K02 Huyền Thủy, K03 Xích Viêm, K04 Huyền Thổ Trọng Kiếm, K05 Thiên Đạo summoned sword, K06 Vô Ảnh afterimage material not new weapon. Preserve original K05 celestial mapping, resolves previous chat K05/K06 inversion for review; no inferred art approval. Held sword identity retained: K03/K04 overlay or summoned visual, not inventory swap. Future Mộc/Lôi variants separately reviewed.
PT keys separate from RIT module ID: PT01 Thái Cực Tứ Kiếm (RIT01 R2 local candidate); PT02 Huyền Thủy Ngự Kiếm; PT03 Liệt Diễm Phần Thiên; PT04 Huyền Hoàng Trấn Sơn; PT05 Vạn Kiếm Thiên Đồ; PT06 Ngũ Hành Thiên Luân (true multi-element only). Ground planar top-down source may be projected once to map 25:13 (y=.52 in isolated RIT trial); upright/flight/3D source uses local anchor, actual facing and suitable projected shape, no flatten everything. Front/back layering; no ritual mandated for each skill.
Module registry CHG01 HOLD (no dependency), RIT01 ritual family, ATK01 actual blade/qi, PRJ paid projectile, IMP01 R4 Bạch Kim owner-accepted isolated contact, TER actual appropriate ground only, AFT cosmetic residual, COM01 composite after review. RIT01 R2 local candidate not imported/locked. N/A allowed. Existing Studio V2 only; G3 source-first actual illustrated RGBA and G3.5 native proof; minimal 100%/240% representative captures and visual review. Preserve approved character and sword. 

|Selected ID|Actual element / art key|PT|Nhân|Tiên|Thần|
|---|---|---|---|---|---|
|E|Kim; T/S paid Thủy projection, held blade/K02 qi|none|clear contact|distinct projection|lawful long projection; compact Vô Ảnh|
|F01|Kim K01, IMP01 R4|PT01 optional|one directional cut|three crossing cuts|four strokes + fifth closure; actual Thiên child distinct|
|P02|Kim localized aperture|none|local mark|partial/full|truthful count and richer aperture|
|F03|Thủy K02|none|one real trace|two paths|three paths, conditional return/anchor, no extra actor|
|P04|actual permitted E/child material|none|Song if admitted|FULL/Song/Tam|Quy five child paths only if actual outcome|
|F05|Thổ guard/Kim return K04/K01 overlays|PT04 optional|guard surface|guard + lawful return|strong silhouette/conditional return, no ally ward|
|F06|Kim; conditional Lôi|none|fast severance|actual channel cut|aligned casters, rare backlash only|
|F07|mixed E/Hỏa, K03 coat|PT03 optional|flame blade|wider lawful arc|high-energy maintained blade state, no extra root|
|P07|Hỏa target wound|none|localized burn|actual ignition|rare ember from actual death, no charge stack|
|F08|Thủy K02 detached blade, held sword preserved|PT02 optional|out/return|adaptive recall|one planned bend, rare third path|
|P09|inherited E element, K06 material|none|stationary dodge flash|earned opening indicator|same enhanced E primary, no counter root|
|F10|Kim K05 with optional lam-tím accents|PT05|9/3 groups|18/6 and lawful shift|36/12; distinct exclusive ellipse/giant if actual outcome|

Other 17 preliminary art bindings: F11 Thổ K04 PT04; P12 Thủy K02 no PT; F13 Thổ/Mộc K04 ward PT04; P14 Kim/Phong path no PT; F15 Thủy K02 PT02 rain variant; P16 conditional Lôi seal no PT; P18 Mộc jade protective qi no PT; F19 Mộc lattice ritual variant, not PT06 unless true multi-element; F20 Kim K05 decisive path optional PT; F21 Thổ K04 boundary PT04 variant; P22 Thổ/Kim return no PT; P24 actual clone identity pending element; P26 Kim/Thủy severance no PT; F27 Phong/Lôi real paths no PT; P28 Thổ/Mộc emergency ward no cast; F29 actual lawful Ngũ Hành PT06; P30 Kim earned accent no cast. Phong theme is not newly approved damage element. Pending family card revalidation before authoring.
N readable strong silhouette, T actual new art/behavior and depth, S distinctive crescendo; no simple multiplied particle swarm. Skill brief fields ID/age/exact event/geometry/element, weapon, palette/material, charge, ritual, body action, release/flight, impact, conditional terrain, residual, conditional variants. N/A allowed. BC04 first settle this brief, then reusable source batches with approval; no endless generic charge research.

## 6. Arithmetic and remaining gates
29 unique IDs (E1/F15/P13),12 selected,17 OPEN. F01 ordered R<A; extra occupation .15/.25/.30s. Base continuous ideal raw E opportunity cost 140/1.8*.15=11.667,210/1.6667*.25=31.499,280/1.5517*.30=54.134 %ATK. Vô Ảnh 75/.25*.30=90%ATK extra ideal cost, not actual lost integer hits; need full-kit AS/crit/P02/P04 and survival/armor/target-density comparison before coding. F10 R<A<command<closure verified; no body cost increase, later moving target contact and increased active root lifetime need testing. No runtime/Save replay/scheduler precision/source binding or FPS evidence. Design approval only; exact new art source and runtime implementation require separately scoped authorization.

## 7. Owner-selected 12-family art directions — 2026-12-16 ICT
Owner explicitly: “Chốt toàn bộ mỹ thuật Kiếm Tu: D01–D10=C; E=B; F01=B; P02=B; F03=B; P04=B; F05=B; F06=B; F07=B; P07=B; F08=B; P09=B; F10=B. Tổng hợp master design và danh mục asset cho cả 12 kỹ năng, loại bỏ trùng lặp, đối chiếu kho asset hiện có, ghi quyết định vào PR72. Chưa ImageGen, chưa sửa runtime, giữ mọi LOCK.”
Source review HEAD `66638cb6a068bb7371ab63d49861950789e09c9f`. OWNER_SELECTED art direction only; not actual binary/G3 art approval or permission to produce/import/activate. This adds art choices, not replacing earlier BC01–BC04=B timing or mechanical authority.

| Decision | Owner-selected C |
|---|---|
|D01|Original xianxia + Korean light-first VFX|
|D02|Energy-only sword qi (no hilt); summoned straight jian with compact horizontal guard (no V guard); giant sword has substantial volume/weight. Preserve exact held weapon.|
|D03|Multiple layers, sharp core, deep translucent body and internal light flow|
|D04|Five-element material identities plus skill accents; Lôi conditional, no new element/reaction; F10 Kim with optional lam-tím accent|
|D05|Real age-specific silhouette, material and choreography; not scale/glow-only|
|D06|Penetrating core + secondary directed fluid wake, coherent with actual velocity|
|D07|Quick ordinary attacks, signature arts with readable crescendo within BC01 timing|
|D08|Multilayer ritual with meaningful staged motion and depth where appropriate; no mandatory ritual, range frame or fake hit|
|D09|Impact hierarchy ordinary/active/signature; actual contact only|
|D10|Approve skill art direction first, deduplicate common assets before a scoped production batch|

| ID | Owner-selected B art direction | Non-negotiable event/identity |
|---|---|---|
|E|Linh lực đa tầng: real held Kim cut, T/S distinct energy-only Thủy qi, Vô Ảnh compact|Actual E primary/projection; no ritual or extra root|
|F01|Bạch Kim Phá Giới: keep sword, sharper multilayer body, 1/3/5 distinct strokes, fifth S crescendo|Actual strip/circle, long shape chops/circle thrusts; Liệt child, Phá Thế, Thiên child separate; STUN100 conditional, no added hit|
|P02|Kiếm ấn Kim 1–4 marks, distinct Tam/Tuyệt expenditure|4 only lawful overflow; target-local count and spend, no passive cast|
|F03|Thủy ảnh translucent directional wake, visible real trace anchor|Actual paths and legal conditional return; no new actor/teleport|
|P04|Kiếm Tâm gathered around real blade, Song/Tam/Quy trajectories|Actual four-stack FULL; Song 1 extra, Tam 2, Quy 5; focus/split only actual selected mode, no fake swords/hits|
|F05|Thổ self-guard like translucent layered spiritual armor, original engravings; Kim return|Self only, actual absorption/taunt/capacity and earned return; ordinary actions continue after .50s|
|F06|Narrow sharp Kim qi; actual severed link; localized violet Lôi only on lawful conditional event|No false cancel, no fake damage or telegraph|
|F07|Xích Viêm flame coat on held sword, hot core, translucent orange-red fire wake through ages|Real arm and expiry, transformed E only; no new sword/extra root|
|P07|Hỏa ấn within wound, actual ignition flare, finite residual ember|Target-local actual wound/tick/ignition/transfer; no hit counter, E conversion or global reaction|
|F08|Huyền Thủy straight detached jian with compact horizontal hilt, deep fluid body, coherent outgoing/recall wake|Original equipped sword visible; body free after .50s; actual return/third path and slow only if admitted|
|P09|Stationary translucent afterimage, small Thừa Hư opening and enhanced existing E flash|No movement, additional actor or counter root; original-attacker opening only|
|F10|Thiên Đạo layered sword formation, staged ritual, grouping and cinematic convergence; rare giant distinct|Kim; 9/18/36 visible in 3/6/12 paid groups, W/C/C′ and original path ceilings, exclusive ellipse OR giant, no extra hit|

The 36 treatments in the [12-family briefs and deduplicated asset registry](../../../../source_art/vfx/sword_bc01_art_production/SKILL_ART_BRIEFS.md#owner-selected-art-consolidation--2026-12-16) are the operational art crosswalk; their original candidate evidence remains historical. 35 shared/unique production modules, 92 skill-to-module references, not 35 atlas files; 1 KEEP isolated, 1 BLOCK exact source, 29 REWORK, 4 NEW. Counts are a planning taxonomy chosen to consolidate these art directions, not new gameplay or actual asset acceptance. No deletion/rename of any binaries. F11 and 16 other unselected designs stay OPEN (P12 direction only); CHG01 HOLD, PT06 out of scope. Preserve F01 freeze until explicit production scope, source-first G3 and all native/runtime/PvE HOLDs, ONE GAME/STUDIO, Save v5, non-combat/economy/+25 locks, PR72 draft, no merge/Cloud. No ImageGen or asset/runtime changes in this turn.
