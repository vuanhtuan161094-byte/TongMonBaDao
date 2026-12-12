# TMB — Decision Register / ADR index
07/12/2026 | source pin `cb0a850f90427a13db265ad943e086d66fce331d`. This is an index of existing authority, not a new design or runtime database. [Master](../GAME_SYSTEM_ARCHITECTURE.md) · [Dependencies](../operations/luna/GAMEPLAY_INDEX.json) · [Current implementation](../../CURRENT_CHECKPOINT.md#tmb-current-status).

## Combat decision reset — owner 2026-12-12

Owner instruction 2026-12-12 09:21 ICT: “xóa tất cả các quyết định combat, hoặc thông tin cũ gây nhầm lẫn đã”; preceding explicit instruction: “AoE native đang giới hạn ba mục tiêu sao lại có cái giới hạn này. xóa đi.” This section is the sole active cross-school Combat design authority, superseding every pre-reset Combat mechanic decision, whether labelled LOCK, HOLD, OWNER_SELECTED, OWNER_LOCKED, ACCEPTED, default, old proposal or current runtime restriction. It is a design-authority reset, not a gameplay wipe.

- **Active owner direction:** remove the universal maximum-three-target AoE design constraint across disciple, monster and Boss Combat. A spatial area/line/zone affects all eligible targets meeting its authored geometry and timing; separate genuine single-target, bounded chain/hop, hit-count or projectile mechanics from a universal AoE victim cap. No arbitrary cap3 fallback. Exact AoE code/catalogue/AI/validator migration and evidence remain pending; do not claim native removal.
- **All earlier Combat mechanics decisions are historical/candidate only:** attack and cast cadence, speed/clock design restrictions, root/proc limits, target counts, damage and defense envelopes, armor/penetration, guard/reflect, CC/resist/Boss combat behavior, elemental mechanics, AI targeting, clone combat rights, skill slots/stack/geometry, old skill ballots and numeric designs (including R8.1, AS01, M17, AT/RD/B decisions, R01–R19/C01–C06, P24/F29 and Sword V4 family choices). No automatic carry-forward even when an earlier choice was individually accepted. Prior art/research and skill cards remain available as reference work, not discarded; only revalidate in current scoped review, do not automatically restart research or invent replacements.
- **Design first:** continue the current unified Kiếm Tu candidate and individual skill review, no return to retired fixed-branch topology. Finish coherent design and adversarial cross-kit review before skill coding; obtain explicit owner approval of new Combat mechanics and implementation scope. A prior skill choice can be cited as historical context but cannot constrain new design. Keep one school specialist and existing Studio; no new tooling.
- **Do not conflate mechanics with infrastructure:** ONE GAME, existing branch and Save v5, stable runtime IDs/data, one authoritative scheduler/warehouse and exact-once HP0/loot/EXP receipts, actual progression and cultivation/body data, existing economy/professions/equipment ownership/+25, PvE admission/population/source contracts, art/VFX and release controls remain protected. Combat portions of mixed contracts are not design authority; non-combat portions remain binding. No changed rewards, EXP, stats, inventory, Save schema, gameplay, CI or asset in this documentation batch. Actual code behavior remains operative until separately changed; observe/measure it, never elevate it to a new lock.
- **Adversarial review for each proposed mechanic:** actual producer/consumer and current implementation, solo/team/mass/Boss/PvP fit, spatial targeting, AI survival, stat scaling (Tu Vi/Luyện Thể), Ngũ Hành, status/order, gear/pháp bảo/phù, clone, mastery evolution, counters, duplicate events, loop prevention and performance. Separate proposal, explicit approval, implementation and exact-SHA validation.
- Historical records, current catalogue, research references and old chat/Studio exports are non-authoritative for Combat design. Read only specific necessary historical passages with their source pin; no old all-LOCKs instruction, restored branch, saved packet or generic registry rule can reactivate them. New decisions require a dated explicit post-reset owner instruction recorded here or linked here. No inferred approvals.

[Immutable pre-reset register](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/07a7d3a98c350f07715c84aab02752799b692d3b/docs/decisions/README.md) · [pre-reset checkpoint/evidence](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/07a7d3a98c350f07715c84aab02752799b692d3b/CURRENT_CHECKPOINT.md) · [pre-reset AGENTS](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/07a7d3a98c350f07715c84aab02752799b692d3b/AGENTS.md).

## Combat foundation review after reset
Owner 09:25 ICT selected CF01 audit; 09:32 selected [CF02 detailed design](../design/TMB_COMBAT_FOUNDATION_DESIGN_CF02.md). 2026-12-12 09:57 ICT — owner explicitly selected FD01=B, FD02=B, FD03=B, FD04=B, FD05=B, FD06=B, FD07=B, FD08=B against CF02 at f8c992ac. Owner feedback: “thấy các skill kiếm đang làm có vẻ k thỏa mãn nhỉ. ví dụ như ngũ hành.” Eight B directions are OWNER_SELECTED as post-reset design foundation; illustrative numbers, family coefficients, specific milestones, feature activation, earned-source gates, implementation and runtime acceptance remain separate. FD03 k=2 central design comparator accepted, not all old stat curves. FD02 .25s ordinary minimum accepted, not a +1000% AS cap. FD06 1.25/.8 base matchup independent of root activation; authored extensions/reactions pending. FD08 prior-age mastery100 and non-regression accepted, exact family gates and rates pending. No pre-reset choice revived; no gameplay coding authorized. [Accepted directions / §12](../design/TMB_COMBAT_FOUNDATION_DESIGN_CF02.md#12-owner-acceptance--2026-12-12-0957-ict). [Sword SWR05](../design/skill_studio/research/SWORD_CF03_FIVE_ELEMENT_REDESIGN_SWR05.md): SW-E01/E02/F05 OPEN. 480 CF02 source arithmetic comparisons, no runtime validation. Owner 10:05 ICT selected C — TOTAL SWORD SKILL REFOUNDATION, SW-E01/E02=B as research direction only. [SWR06](../design/skill_studio/research/SWORD_TOTAL_REFOUNDATION_SWR06.md) contains E+28 grouped design candidates and new SW06-D01–D06 ballots OPEN; no final skill/implementation approval. Owner 2026-12-12 10:14 ICT explicitly selected SW06-D01=B, SW06-D02=B, SW06-D03=B, SW06-D04=B, SW06-D05=B, SW06-D06=B against 84b081cc, direction acceptance only: E+28 family review inventory with five redesign directions; authored elemental synergy; F10/F20/F29 signatures; independent clone rights; selected actives plus learned passive arbitration; ordinary Lv100 140/210/280% ATK as quantitative comparator. No individual skill/card/gate/rarity/slot/count/economic coefficient or runtime approval. Owner requests deeper signature skills, gacha variability and exceptionally strong synergistic builds; complete Groups I+II design and quantitative/adversarial review. No pre-reset decisions restored. [SWR06 §10](../design/skill_studio/research/SWORD_TOTAL_REFOUNDATION_SWR06.md#10-owner-acceptance--2026-12-12-1014-ict). [SWR07](../design/skill_studio/research/SWORD_LINKED_GROUPS_I_II_GACHA_SWR07.md): E+15 detailed candidate cards, earned rarity architecture, SW07-D01–D05 OPEN. Owner 2026-12-12 10:32 ICT: “hả đi xa thế hả. kể cũng hay. nhưng t thấy skill cơ bản đã làm xong đâu. ý ta làm skill có tính ngẫu nhiên ấy. trời ạ. làm lại đi”. Correct interpretation: random effects during actual skill execution/contact, not randomized skill acquisition. SWR07 rarity/gacha/discovery/pity/variant ballots SW07-D01–D05 are PARKED, not selected, not current scope. Existing rare native content remains untouched; no deletion or new economic/learning system. Continue core Sword family design, first ordinary spine E and early F01/P02/F03/P04; rest incomplete. CF02 FD01–08=B and SW06-D01–06=B directions remain (not final card approval). No automatic old Combat revival, no code or implementation permission. [SWR07-R1 core random-effect review](../design/skill_studio/research/SWORD_CORE_RANDOM_EFFECT_REVIEW_SWR07R1.md): E+4 early family proposals OPEN; remaining family design incomplete. Owner 10:41 ICT selected B focused F01 review only (not family acceptance), no expansion/gacha/gameplay. [F01-R8](../design/skill_studio/research/SWORD_F01_COMBAT_RANDOM_REVIEW_R8.md) is current F01 candidate, all individual values and F01-R8 A/B/C OPEN; P02/P04 interfaces only. Always clickable A/B/C options.

## Rules
- Latest explicit owner instruction for exact scope → latest applicable locked canonical decision → existing authorized runtime contract/evidence. Unresolved conflict is PENDING/UNKNOWN, not a new default. Evidence can establish implementation discrepancy but cannot amend a design lock.
- Preserve original ID and choice, namespace PVE:M01 vs SKILL:M01; D1 work package ≠ D01 owner decision. Record supersession and affected scope; no invented approval.
- Design: OWNER_LOCKED/PROPOSED/PENDING/HOLD/REJECTED/SUPERSEDED/UNKNOWN. Implementation: LIVE/PARTIAL/HOLD/MISSING/UNKNOWN, recorded only in CURRENT_CHECKPOINT; separate source/fixture/earned/native/owner/Web evidence.
- Update original canonical decision source; update this index only for routing/precedence. Do not duplicate numeric tables, make historical files active or mark proposal accepted based on CI.

## Active cross-system authority
| Original namespace/ID | Design status | Scope and guard | Exact source | Affected modules |
|---|---|---|---|---|
| PROJECT / owner scope | LOCKED | ONE GAME / Web; one PR/Save/warehouse/pipeline, no force, merge, cancel or public release. | [AGENTS](../../AGENTS.md), [contract](../operations/luna/PRODUCT_CONTRACT.md) | all |
| D01–D15 | OWNER_LOCKED; unresolved details remain OPEN | D16 §I.1 supersession, D03 major attempts/permanent allocation, D05/07/08/13 physical stock/job, D09 cash receipts, D13 direct/essence separation, D15 EXP lock/starter. | [D16 master §I.1](../design/TMB_DESIGN_COMPLETION_MASTER_20261118.md#i1-conflict-resolution-register-latest-owner-choices-prevail) | disciples/progression/economy/resources/professions/pve |
| D03 31B–33B | OWNER_LOCKED design; implementation and migration separate | Seven permanent foundation inputs; Tâm Tính resistance/cultivation slopes approved; Quality thresholds and old Save migration OPEN. | [Master Schema D03](../DISCIPLE_MASTER_SCHEMA.md#d03--disciple-growth--owner-locked-2026-12-03), [Mind Nature contract](../design/D1_MIND_NATURE_V2_EFFECT_CONTRACT_20261118.md) | disciples/progression/combat |
| ECONOMY:D16 R23–R24 | Policy LOCK; prospective numeric gates | Existing source/receipt authority overrides forecasts; R2 extra 35%/5% withdrawn; no new rates without explicit permission and measured need. | [R24 decisions](../design/D16_R24_ECONOMY_FINAL_LOCK_20261203.json), [CI279 correction](../qa/pve_closure_20261207/README.md) | economy/resources/professions/equipment/pve |
| ECONOMY:ER-D01–D14 | OWNER_LOCKED scoped redesign principles/candidate directions; ER-D15–D46 PENDING | Owner 10/12 B+C research scope: all ER-D01–D14=B; nine strata, physical source growth, phased crops, full linked BOM, preserve 1 LT/s and existing receipts/Save. Owner 10/12 selects ER06.2 multi-game research B and ER06.3 total production research C and ER07 total economy research C only, not mechanical/numerical decisions. No numeric activation; ECONOMY FREEZE runtime and Q02 earned PARK retained. | [ER01–05 master](../design/TMB_DESIGN_COMPLETION_MASTER_20261118.md#i46-economy-refoundation--er05-linked-demand-derived-bom-investment-and-money-2026-12-10-ict) · [ER06.2](../design/TMB_DESIGN_COMPLETION_MASTER_20261118.md#i47-economy-refoundation--er062-game-reference-mechanics-and-ordinary-medicine-pilot-2026-12-10-ict) · [ER06.3](../design/TMB_DESIGN_COMPLETION_MASTER_20261118.md#i48-economy-refoundation--er063-total-production-research-medicine-quality-and-source-management-2026-12-10-ict) · [ER07](../design/TMB_DESIGN_COMPLETION_MASTER_20261118.md#i49-economy-refoundation--er07-linked-material-consumer-income-and-investment-closure-study-2026-12-10-ict) | economy/resources/buildings/professions/equipment/pve/save |
| ECONOMY:V3 R1–R3 (11/12/2026) | OWNER_AUTHORIZED scoped implementation; source VERIFIED; CI366 graded field/medicine/trade PASS; Batch07 environment/special crop runtime CODED; full gameplay NOT ACCEPTED | A + gameplay-first: paid productive time and actual outside sales sufficient for income; no macroeconomics or new economic research prerequisite. Verify purchasing power, occupation profit, surplus, cash and alternative sect strategies in actual play; fix demonstrated issues only. Exact V3 source recovered; eight normalized early-table hashes verified; CI362 exact-unit bridge PASS; Batch03 extraction/crops/Q1-Q2 and real sale integration coded; Batch04 paid refined sources, all 48 alchemy plans and 1308 gear grade admissions coded (new CI pending); CI364 refinery/Q1 forge and source-contract checks PASS; Batch05 eight plots, physical seed receipts, nursery and exact crop demand coded; CI365 seed/nursery fixture PASS; Batch06 graded crop and purity/yield/trade code pending CI; CI366 actual grade harvest/trade PASS; Batch07 paid soil, shared intake, tools, techniques, special crop source/lifecycle and six alternate consumers coded, new CI pending; earned high-level and full gameplay open; retain R4–R30 HOLD, existing receipts/Save and all unrelated locks. ER07 is historical research, not a replacement. | [V3 source manifest](../../godot/data/economy/v3_r1_r3/manifest.json) · [Q02/economy status](../../CURRENT_CHECKPOINT.md#tmb-current-status) | economy/resources/professions/buildings/equipment/pve/save |
| PVE admission / progression / source | Existing non-Combat authority | Preserve admission, actual population, world/source and reward/receipt contracts; historical Boss and combat-mechanic design is subject to the reset above. | [PvE/source reference](../design/TMB_MONSTER_BOSS_V2_DESIGN_LOG.md) (non-combat/source only) | pve/economy/resources/progression/save |
| EQ01–08 / R24 +25 | Scoped owner LOCK; proposed defaults frozen | EQ01–07 six-grade and item growth baseline, EQ08 earned loot supersedes earlier no-general-drop, +25 ordinary cap; preserve legacy paid terms, artifact/Core/EXP distinction, ECONOMY FREEZE. No numeric retune or implied acceptance. | [EQ01–07](../equipment/R24_TOTAL_EQUIPMENT_REFOUNDATION_EQ01_EQ07_20261204.md), [EQ08](../equipment/R24_EQ08_LOOT_AND_CROSS_SYSTEM_INTEGRATION_20261204.md), [+25](../design/R24_ENHANCEMENT_CAP25_20261204.md), [cross-system contract](../operations/luna/ONE_GAME_CROSS_SYSTEM_TRANSACTION_CONTRACT_R4.md) | equipment/economy/resources/combat/save |
| R24 Phù & Trận Pháp — life demand (08 Dec 2026) | OWNER direction; bounded implementation pilot, numeric defaults provisional | Life Phù personal, formation collective service, actual paid setup/attune and natural/paid-job consumers. Existing .07 +5% R2 plus nine provisional R1 life rows; two bounded training arrays, one queue, no double stacking. Existing price/EXP/Core/Boss/skill locks; later workplace arrays and higher tiers HOLD until evidence. | [Life demand contract](../design/R24_TALISMAN_LIFE_DEMAND_CANDIDATE_20261208.md) | equipment/professions/progression/economy |
| MAP01:LS-Lxx / AT07 | LOCKED direction; runtime gate separate | Freeform master and R1 exterior freeze; latest TRUE WORLD scope supersedes rejected V4 miniature art. Existing runtime layout/Save remains authority; CLOSED/OPEN deferred; no inferred footprint change. | [Map master](../P3_ASSET_MAP_ENVIRONMENT.md#map01--master-design-lock-2026-12-04), [art](../art/IMPERIAL_TOTAL_ART_DIRECTION.md) | sect_map/buildings/uiux/art/save |
| ART:AS-CHAR | Owner AS48 V3 sprite method/reference SELECTED; original Front VISUAL APPROVED; runtime HOLD | Four directions, six actions x six cels = 144, 280px working cells; AS48 V3 Master Reference; frame-by-frame only, no rig. Exact original Front SHA256 528a63414a9560a738fc700c3a533c705481b5e73fd59151e0f292b004f7dfb7, 24 originals/bindings and historical profiles protected. New actor-specific source/measurements, visual/Studio/native acceptance separate. No activation. | [Current Art Bible](../P3_ART_BIBLE.md#as48-sprite-production-standard-2026-12-08), [replay evidence](../art/IMPERIAL_CHARACTER_ART_REDESIGN.md#as48-sprite-production-replay-2026-12-08) | art/combat/uiux/vfx |
| VFX | Runtime HOLD | 2D source-first authoring, explicit owner/native/runtime gates; no rig, pipeline duplication or gameplay effect invention. | [2D direction](../art/TOTAL_2D_ART_DIRECTION.md), [Art-First SOP](../operations/TMB_VFX_ART_FIRST_SINGLE_SKILL_SOP_V3_20261114.md) | vfx/combat/skills/art/uiux |
| ADR-0001/0002/0003 | Original statuses retained | Presentation workflow accepted; LFS proposed; FE00 design only. Later Web/ONE GAME/MAP01 locks override conflicting historical platform/phase references. | [ADR-0001](0001-use-p3-presentation-authority-workflow.md), [ADR-0002](0002-adopt-git-lfs-for-production-art.md), [ADR-0003](0003-fe00-godot-native-data-driven-frontend.md) | uiux/art/ci/save |

This is a bounded cross-system authority reconciliation, not exhaustive approval of all historical decisions. Unlisted non-combat original decisions remain applicable within their approved scope. No pre-reset Combat decision is exempt from the reset, whether listed or unlisted. Original ADR template and records retained below.

## ADR history and original template

Dùng cho **quyết định presentation/architecture có ảnh hưởng lâu dài**, không dùng cho mọi thay đổi nhỏ.

Nguyên tắc:

- một quyết định lớn = một file;
- file đã `accepted` không rewrite lịch sử quyết định; nếu đổi hướng, tạo ADR mới và đánh dấu `supersedes`;
- MD canonical hiện tại giữ trạng thái đang áp dụng; ADR giữ **vì sao** quyết định đó được chọn;
- tuning nhỏ, sửa typo, bổ sung asset variant không cần ADR.

## Trạng thái

- `proposed`;
- `accepted`;
- `rejected`;
- `deprecated`;
- `superseded`.

## Template tối giản

```md
# ADR-NNNN — Tiêu đề

Status: proposed
Date: YYYY-MM-DD

## Context
Vấn đề cần giải quyết là gì?

## Options
- A
- B

## Decision
Chọn gì và tại sao?

## Consequences
Điều gì dễ hơn, khó hơn, rủi ro nào còn lại?

## Links
Các spec/code/test bị ảnh hưởng.
```

## Index

- `0001-use-p3-presentation-authority-workflow.md` — accepted;
- `0002-adopt-git-lfs-for-production-art.md` — proposed, chưa bật cho tới khi kiểm trên máy Windows.
- `0003-fe00-godot-native-data-driven-frontend.md` — accepted (DESIGN ONLY; FE-01 not authorized).
