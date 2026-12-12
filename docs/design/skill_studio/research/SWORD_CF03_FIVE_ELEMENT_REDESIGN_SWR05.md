# SWR05 — Kiếm Đạo Ngũ Hành / CF03 school review
2026-12-12 ICT | CANDIDATE, NOT FINAL SCHOOL APPROVAL | source f199abbf878aa5115872eb40726209bcd38d1c8c, base a8e8772efd6a0dcf5f0a8a380258b283c57e2eb1 (parallel checkpoint update preserved).
2026-12-12 09:57 ICT — owner explicitly selected FD01=B, FD02=B, FD03=B, FD04=B, FD05=B, FD06=B, FD07=B, FD08=B against CF02 at f8c992ac. Owner feedback: “thấy các skill kiếm đang làm có vẻ k thỏa mãn nhỉ. ví dụ như ngũ hành.” Eight B directions are OWNER_SELECTED as post-reset design foundation; illustrative numbers, family coefficients, specific milestones, feature activation, earned-source gates, implementation and runtime acceptance remain separate. FD03 k=2 central design comparator accepted, not all old stat curves. FD02 .25s ordinary minimum accepted, not a +1000% AS cap. FD06 1.25/.8 base matchup independent of root activation; authored extensions/reactions pending. FD08 prior-age mastery100 and non-regression accepted, exact family gates and rates pending. No pre-reset choice revived; no gameplay coding authorized.
Unified E +15 active/13 passive review inventory only; do not restore old branch topology or ballots. No new native IDs, code, Save, CI, VFX, economy, other school changes or main merge.

## 1. Source findings and conflicts
[Native sword catalogue](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/f199abbf878aa5115872eb40726209bcd38d1c8c/godot/data/combat/v63_sword_combat_catalog.json): 183/183 metal, 3 basic+3 mobility+60 active+21 ultimate+81 passive+15 innate. These are legacy records, not 28 new families or proof all enabled. [Validator](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/f199abbf878aa5115872eb40726209bcd38d1c8c/godot/src/simulation/combat/v63_sword_skill_combat_system.gd#L57-L86) requires branch and skill metal; changing data alone would fail. [MapBattleV2](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/f199abbf878aa5115872eb40726209bcd38d1c8c/godot/src/simulation/combat/map_battle_v2.gd#L1460-L1465) gates elemental matchup on attacker's spiritual_root_enabled. [Root evaluator](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/f199abbf878aa5115872eb40726209bcd38d1c8c/godot/src/simulation/combat/v63_spiritual_root_evaluator.gd#L188-L304) evaluates compatibility, purity/mastery bonus, existing reverse .85; new FD06 .8 and separation from root gate. Do not grant roots or activate gated talents. [Immortal](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/f199abbf878aa5115872eb40726209bcd38d1c8c/godot/src/simulation/combat/v63_immortal_skill_combat_system.gd) and [Divine](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/f199abbf878aa5115872eb40726209bcd38d1c8c/godot/src/simulation/combat/v63_divine_skill_combat_system.gd) each contain candidate unordered reactions fire/water steam .24, lightning/water storm .28, fire/wood burn .22, nether/wood corruption .20, 2.5s trace/.8s source-target cooldown; Human consumer L1806–1807 calls both. Presence of source does not establish live feature enablement; reconcile duplicate rights and trace ownership before future implementation.
[V4 cards](SWORD_POWER_MECHANICS_OVERHAUL_V4.md) §§2–4/14, [F01/P02](SWORD_INDIVIDUAL_SKILL_REVIEW_SWR03.md), [F03](SWORD_F03_PATH_SWORD_REDESIGN_SK03_R2.md), [P04](SWORD_P04_TEMPO_REVIEW_SK04_R1.md), [F05](SWORD_F05_GUARD_REVIEW_SK05_R1.md) inspected. Main useful candidate mechanics: F01 real 1/3/5 plus paid extra phases; P02 apertures; F03 real motion; P04 source-local tempo; F05 attack/guard/taunt. Architecture does not yet establish coherent elemental interactions. Conflicts: cap3, factor1.5, old AS caps, .25 scheduler-only timing, compulsory old mastery40/80/100, 30% reflect, old clone exclusions are retired. F05 R3 age transition regression and prevention provenance need correction. Do not revive M17 numeric envelopes or previous individual skill votes.

## 2. SW-E01 architecture OPEN
A pure Metal school, other elements only externally: coherent but weak internal diversity.
B recommended: one school, distinct authored elemental arts and meaningful producer/consumer links. Some internal states neutral. Not every skill gets five recolors. Each actual damage phase/component carries element; actual learned source and element compatibility verified, no free on-demand conversion or new fixed branches. Commit element at release, defender affinity at actual contact, no retroactive switch. Single-element and mixed builds viable, mixed has tactical breadth rather than automatic higher coefficient. Base sword can be metal or explicitly imbued by lawful art; exact root gates and permanent talents remain separate. Advanced Phong/Lôi/Băng/Dương/U Minh only when authored, not forced into base cycle. Sword identity blade path, edge, sword qi, intent and sword control; do not replace specialist poison/heal/formation/summon schools.
C five interchangeable forms of every skill, freely switch by AI: expensive, risks always-perfect counter and homogeneous skill identity. Not recommended.
Five identities: Kim edge/fracture/penetration (counter Hỏa and protection); Thủy flow/recall/motion/erosion (can miss or be displaced); Mộc living sword anchors/growth/finite persistence/support (anchors vulnerable, no infinite heal); Hỏa sword intent/tempo/eruption (commitment, Thủy counter/disengage); Thổ heavy sword/stance/guard/terrain (limited positioning, mobility and status counters).
Approved FD06 khắc Kim→Mộc→Thổ→Thủy→Hỏa→Kim, ×1.25 or reciprocal .8. Sinh Kim→Thủy→Mộc→Hỏa→Thổ→Kim as authored tactical effects, not unlimited global multipliers. 1000 raw 60% Kim/40% Thủy: vs Mộc1150, Thổ920, Hỏa980 (before mitigation); pure Kim1250 vs Mộc and800 vs Hỏa, pure Thủy1250 vs Hỏa and800 vs Thổ. Weight sum1, one root, no double crit/proc from split. Base matchup independent of root gate when later authorized. Root/learning activation not approved.

## 3. SW-E02 actual synergy candidates OPEN
A only matchups; B authored finite tactical links (recommended); C universal on-hit pair reactions (risk mandatory builds/proc storms). B examples, durations and weights pending:
- Kim→Thủy: F01 successful actual fracture creates separate source-bound 4s sword-edge receipt, not shared DEF shred; F08 lawful return can reserve/consume it at launch using same live marked generation to increase that paid path width20%, no extra damage root; spend even if miss, cannot remove team fracture.
- Thủy→Mộc: F15 real water pulse places one wet-sword anchor per field root for4s. F19 valid deployment consumes anchor to relocate one already-budgeted emitter within reach; no additional blade or duration.
- Mộc→Hỏa: F19 real blade contact deposits one seed per source/field/target gen, expires4s; F07 paid Fire secondary may consume to convert30% of its own coefficient into equal-total burn over3s, no extra total or free proc.
- Hỏa→Thổ: F07 genuine positive Fire secondary creates one actor-local 4s heat reserve per activation. F05 lawful defense may spend it to replace20% of its opening ATK-coefficient with guard capacity in HP units; no extra damage, no healing, guard rate unchanged.
- Thổ→Kim: F05 may choose convert already earned own-layer guard return budget into one prepared F01 opening valid3s, instead of returning sword qi. F01 real contact spends reserve at no more than original raw return budget, miss/expiry loses it; never both returns. Exact arbitration and skill rights OPEN.
Each skill standalone useful; no compulsory five-step combo. Explicit source/target generation/phase, cost, expiry, consume-once, no child reaction/refund/reproduction. Shared ally/clone rights only explicitly authored. Distinct from P02 aperture ledger; no generic on-hit trace unless separately designed. Test wrong target, source death, missed hit, expiry, two claimants, mixed split, elemental resistance, repeated AoE, independent clone. No cross-school universal reaction activation from this design.

## 4. E + 28 family architecture screen (all assignments proposals)
| Family | Element candidate | Actual distinction and required redesign |
|---|---|---|
| E ordinary | blade/Kim or explicitly imbued | real physical/projected contact, FD02 timing and age continuity |
| F01 Liên Kiếm Phá Giới | Kim | fracture, paid1/3/5 phases; shared shred vs private pen, replace generic CC lottery with earned edge; review Kiếm Thế |
| F03 Yến Hồi | Thủy/Phong | real flow, route/cross/return, safe landing; no forced manual aim or immunity |
| F05 Trấn Phong | Thổ/Kim alternative | real taunt, guard provenance, return; R5 below |
| F06 Đoạt Phong | Kim/Lôi | cut actual pending spell; useful punish fallback, not generic stun |
| F07 Kiếm Ý Nhập Thân | Hỏa | actual transformation and sustained pressure/finite heat, not just larger stats |
| F08 Phi Kiếm | Thủy | physical out/return paths, fracture synergy, no guaranteed homing |
| F10 Bách Kiếm Quy Tông | Kim / authored convergence | prepaid independent trajectories, arrival threshold, focused/wide, no five-fold damage |
| F11 Cự Kiếm Trấn Sơn | Thổ | heavy center vs displacement and real break posture |
| F13 Thiên Cương | Thổ/Mộc | proactive finite ward and actual interception, distinct F05 |
| F15 Thiên Hà Kiếm Vũ | Thủy | rain pulse and exit counterplay, wet anchor, no unlimited tracking |
| F19 Vạn Kiếm Thiên La | Mộc | vulnerable anchors, finite emitter/orbit/assist, real blade growth |
| F20 Nhất Kiếm Đoạn Thiên | Kim | sovereign concentrated cut, true stance opening and decisive contact |
| F21 Vạn Kiếm Ngục | Thổ | bounded prison/escape and boundary pressure, not infinite CC |
| F27 Hư Không Vạn Kiếm | Phong/Lôi | divine actual rapid path and finisher, not F03 reskin or invulnerability |
| F29 Vạn Cổ Kiếm Vực | authored Ngũ Hành | one elemental domain viable; true prepared convergence consumes distinct rights, no five-fold burst |
| P02 Kiếm Huyệt | Kim | source-target aperture, not duplicate F01 armor |
| P04 Kiếm Tâm | neutral internal | source-local stacks across target switches, re-evaluate old 14s rest and timing; no old AS cap |
| P07 Ngũ Kiếm Bạo Kình | Hỏa | earned wave, rate under .25s, actual pack vs boss distinction |
| P09 Kiếm Bộ | Phong | actual evade/reposition, not invulnerability/P22 duplicate |
| P12 Tiên Kiếm Phân Quang | Thủy | real fork OR converge, one paid dispatch |
| P14 Kiếm Phong Truy Mệnh | Kim/Phong | actual kill chain, bounded hops not cap3 |
| P16 Kiếm Tâm Đoạt Pháp | Lôi | reactive actual spell interruption, distinct F06 |
| P18 Hộ Chủ Tiên Kiếm | Mộc/Thổ | emergency shield on genuine HP risk, lawful break/transfer |
| P22 Kiếm Tâm Phản Kiếp | Thổ/Kim | own prevention/evade response, no duplicate F05 payout |
| P24 Vô Tướng Kiếm Linh | inherited or authored | independent actor/HP/state/authorized passive/active; no old global2/8s/45% or blanket exclusion |
| P26 Thần Kiếm Đoạt Phúc | Thủy/neutral | actual steal/dispel/conversion of eligible temporary buff |
| P28 Kiếm Tôn Thế Mệnh | Thổ/Mộc | finite living reserve, survive then return, no resurrection |
| P30 Vạn Kiếm Tuyệt Mệnh | Kim/optional convergence | earned judgment distinct F20; no duplicate paid secondary |
Review architecture only, not finished family cards. F03 vs F27; F05 vs F13 vs P18 vs P22; F15 vs F19 vs F21 vs F29; F01 vs P02 vs F20 differentiated. Preserve useful work but no old approvals binding.

## 5. SW-F05 R5 candidate — Công Thủ Nhất Kiếm
A fixed guard only; B two auto applications with meaningful taunt/return (recommend); C split into separate skills (slot/identity cost). One family shared cooldown; no fixed tanker. Candidate gate R5/R15/R25, lawful prior100 and actual skill source. New endpoints (not approved):
| parameter | Nhân L1→100 | Tiên L1→100 | Thần L1→100 |
|---|---|---|---|
| opening %ATK |100→180|180→260|260→360|
| guard rate |35→45%|45→55%|55→65%|
| own prevention budget Hmax |20→30%|30→40%|40→50%|
| return raw own prevented |60→80%|80→100%|100→120%|
| guard duration s |1.5→2|2→2.5|2.5→3|
| taunt radius |2.5→3|3→3.5|3.5→4.5|
| base CD s |10→9|9→8.5|8.5→8|
All inherited endpoints non-regress, no free old-form cast. Opening actual Earth sweep, all legal contacts, then typed taunt on susceptible living target. Candidate .25 prep/.25 terminal recovery, 50% movement during stance, no competing ordinary/active root unless authored. Taunt applies to new legal decisions, not committed projectiles or forced teleport; ends at stance/budget/source invalidation or cleanse/resist/status expiry. AI estimates current HP, pressure, ally benefit, chooses defense only when valuable and survivable; no arbitrary target cap. Guard applies to eligible actual incoming direct packets even from outside taunted group. Debit min(remaining own guard budget,incoming_at_guard×rate) after ordinary DEF/element/resist/general DR; separate other shields/wards. Store own prevented amount per actual hostile gen; at stance end/exhaustion, if owner survives, emit actual sword qi to each legal surviving stored source within candidate6 cells, own stored share×return rate before ordinary mitigation, no reassignment from invalid target, no recursive reflect/mark/XP. If choosing prepared F01 Thổ→Kim consumer, replace entire return once. 
Offense Phá Phong: Kim directed slash without guard/taunt, 150→270/270→390/390→540%ATK, .25 prep/.25 recovery, same CD; one-packet relative20% eligible active guard reduction candidate, no shield deletion. Useful solo and immune Boss. Tiên new candidate interception of one lawful allied direct attack into own finite guard (physical reach, survival and source explicit); Thần ground sword protection radius sharing same finite guard budget, no free additional budget or invulnerability. Exact geometry, status and priority/coefficients/milestones/cost pending; 25/50/75/100 examples not compulsory. F05 still requires complete card and actual source/consumer before final acceptance.
Exact-data arithmetic: Bạch Hổ Trấn Vực D1 ATK109.568427/D5 136.960534; R5F2 disciple with body B2/B5/B8 F2, potential0/gear0, six hypothetical equal noncrit direct hits; K2, no other mitigation. Human100 candidate .45 rate/.30Hmax capacity/.8 return.
|body|difficulty|HP|incoming|own prevention|HP loss|raw return|survives HP150?|
|---|---|---|---|---|---|---|---|
|2|1|916.39|446.50|200.93|245.58|160.74|no|
|2|5|916.39|596.40|268.38|328.02|214.70|no|
|5|1|1450.53|395.57|178.01|217.56|142.41|no|
|5|5|1450.53|537.26|241.77|295.49|193.41|no|
|8|1|3849.94|261.55|117.70|143.85|94.16|yes|
|8|5|3849.94|371.70|167.26|204.43|133.81|no|
Not six actual admitted enemies or runtime fight. Higher DEF can lower raw return under identical threat but improves survival. Need sustained actual gear, HP, solo/team/Boss, range, all40, immune taunt, overlapping ward and clone cases; no final numeric approval.

## 6. Evidence and next decision
10 isolated JS design assertions: reciprocal five counters, weight sum, split conservation, root-phase-gen dedup, distinct phases, single reserve use, core F05 endpoint continuity, guard-layer attribution, no truncation of 40-entry candidate list, exact expiry. Six F05 source-data arithmetic rows and five matchup cases, no Godot/Save/Web/CI tests. Old F01 random20% secondary offers across3/5/8 hits =>48.8/67.23/83.22% at least one; 5% mini-stun=>14.26/22.62/33.66% before resistance. Prefer authored distinct effect and rights to generic lottery. Full kit balance, earned learning, gear, actual gate and event chronology remain incomplete. 
SW-E01/E02/F05 A/B/C remain OPEN, recommend B/B/B; after approval reconcile E/F01/P02/F03/P04 and F05, then remaining families in coherent batches, no general research loop or gameplay coding. Always clickable options. No final school approval.
