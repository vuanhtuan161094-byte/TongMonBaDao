# TMB — Decision Register / ADR index
07/12/2026 | source pin `cb0a850f90427a13db265ad943e086d66fce331d`. This is an index of existing authority, not a new design or runtime database. [Master](../GAME_SYSTEM_ARCHITECTURE.md) · [Dependencies](../operations/luna/GAMEPLAY_INDEX.json) · [Current implementation](../../CURRENT_CHECKPOINT.md#tmb-current-status).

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
| PVE:M01–M13 / D13 | OWNER_LOCKED design, numeric candidates OPEN | 30 maps/300 zones/600 camps target, soft access, five difficulties. Latest M09–13 supersedes M09 OPEN. No generic Body XP; no auto catalogue activation. Boss LOCK. | [Original PvE log](../design/TMB_MONSTER_BOSS_V2_DESIGN_LOG.md), M01–08/latest M09–13/D13/D16.5 | pve/combat/economy/resources/progression/save |
| SKILL:M01–M14 | OWNER_LOCKED directions only | All C options; exact research direction, no runtime activation or coefficients by implication. | [Original register](../design/TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json) | skills/disciples/progression/combat/equipment/economy/vfx |
| SKILL:M15–M22 | M17 damage envelope OWNER_SELECTED; final review PENDING | [Total Skill Atlas](../design/TMB_TOTAL_SKILL_ATLAS.html) covers 2196 exact nodes, 420 families and 30 realms, AT01–05 cap/geometry/element redesign candidates HOLD; earlier W01 RD01–09/M15–22 and utility/base deltas pending. No new skill or runtime permission. | [Original register](../design/TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json), [Realm depth](../design/TMB_GRANDMASTER_SWORD_DESIGN_20261207.md#11-total-realm-cultivation-deep-design--realm-first-research) | skills/combat/progression/disciples/economy |
| COMBAT / EXP / Core / Boss | LOCKED | Fixed real-time factor 1.5 correction, no x2/x3 player controls, no unapproved stat/EXP/Boss change. | [R8.1 correction](../design/TMB_COMBAT_R8_CINEMATIC_PACING_20261202.md), [Combat stats](../COMBAT_STATS_V2_SPEC.md), [Numeric V1](../DV2_REALM_BODY_COMBAT_CURVES_V1_PROPOSAL.md) | combat/progression/pve/skills/equipment |
| SKILL:AS01-R2-C | OWNER_SELECTED future design target; IMPLEMENTATION HOLD | Revised C selected 2026-12-12 08:26 ICT: ordinary net AS bonus ceiling +1000%, fastest ordinary interval .25 real seconds, faster finite combo phases. Earlier AS01 C .75/+200 not selected. Current native limits, fixed world factor1.5/outer .25 tick and all unrelated LOCKs remain until whole Kiếm Tu design and implementation scope approval. Exact lower bound, per-source clamp, chronology/occupancy/performance and full-kit balance OPEN. | [AS01-R2-C / P04](../design/skill_studio/research/SWORD_P04_TEMPO_REVIEW_SK04_R1.md#8-sk04-r3--kiếm-tâm-thông-minh--cực-tốc) | combat/skills/progression/pve/equipment |
| EQ01–08 / R24 +25 | Scoped owner LOCK; proposed defaults frozen | EQ01–07 six-grade and item growth baseline, EQ08 earned loot supersedes earlier no-general-drop, +25 ordinary cap; preserve legacy paid terms, artifact/Core/EXP distinction, ECONOMY FREEZE. No numeric retune or implied acceptance. | [EQ01–07](../equipment/R24_TOTAL_EQUIPMENT_REFOUNDATION_EQ01_EQ07_20261204.md), [EQ08](../equipment/R24_EQ08_LOOT_AND_CROSS_SYSTEM_INTEGRATION_20261204.md), [+25](../design/R24_ENHANCEMENT_CAP25_20261204.md), [cross-system contract](../operations/luna/ONE_GAME_CROSS_SYSTEM_TRANSACTION_CONTRACT_R4.md) | equipment/economy/resources/combat/save |
| R24 Phù & Trận Pháp — life demand (08 Dec 2026) | OWNER direction; bounded implementation pilot, numeric defaults provisional | Life Phù personal, formation collective service, actual paid setup/attune and natural/paid-job consumers. Existing .07 +5% R2 plus nine provisional R1 life rows; two bounded training arrays, one queue, no double stacking. Existing price/EXP/Core/Boss/skill locks; later workplace arrays and higher tiers HOLD until evidence. | [Life demand contract](../design/R24_TALISMAN_LIFE_DEMAND_CANDIDATE_20261208.md) | equipment/professions/progression/economy |
| MAP01:LS-Lxx / AT07 | LOCKED direction; runtime gate separate | Freeform master and R1 exterior freeze; latest TRUE WORLD scope supersedes rejected V4 miniature art. Existing runtime layout/Save remains authority; CLOSED/OPEN deferred; no inferred footprint change. | [Map master](../P3_ASSET_MAP_ENVIRONMENT.md#map01--master-design-lock-2026-12-04), [art](../art/IMPERIAL_TOTAL_ART_DIRECTION.md) | sect_map/buildings/uiux/art/save |
| ART:AS-CHAR | Owner AS48 V3 sprite method/reference SELECTED; original Front VISUAL APPROVED; runtime HOLD | Four directions, six actions x six cels = 144, 280px working cells; AS48 V3 Master Reference; frame-by-frame only, no rig. Exact original Front SHA256 528a63414a9560a738fc700c3a533c705481b5e73fd59151e0f292b004f7dfb7, 24 originals/bindings and historical profiles protected. New actor-specific source/measurements, visual/Studio/native acceptance separate. No activation. | [Current Art Bible](../P3_ART_BIBLE.md#as48-sprite-production-standard-2026-12-08), [replay evidence](../art/IMPERIAL_CHARACTER_ART_REDESIGN.md#as48-sprite-production-replay-2026-12-08) | art/combat/uiux/vfx |
| VFX | Runtime HOLD | 2D source-first authoring, explicit owner/native/runtime gates; no rig, pipeline duplication or gameplay effect invention. | [2D direction](../art/TOTAL_2D_ART_DIRECTION.md), [Art-First SOP](../operations/TMB_VFX_ART_FIRST_SINGLE_SKILL_SOP_V3_20261114.md) | vfx/combat/skills/art/uiux |
| ADR-0001/0002/0003 | Original statuses retained | Presentation workflow accepted; LFS proposed; FE00 design only. Later Web/ONE GAME/MAP01 locks override conflicting historical platform/phase references. | [ADR-0001](0001-use-p3-presentation-authority-workflow.md), [ADR-0002](0002-adopt-git-lfs-for-production-art.md), [ADR-0003](0003-fe00-godot-native-data-driven-frontend.md) | uiux/art/ci/save |

This is a bounded cross-system authority reconciliation, not exhaustive approval of all historical decisions. Unlisted original decisions remain applicable within their approved scope; read relevant child specs. Original ADR template and records retained below.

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
