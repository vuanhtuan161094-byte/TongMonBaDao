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
| ECONOMY:D16 R23–R24 | Policy LOCK; prospective numeric gates | Existing source/receipt authority overrides forecasts; R2 extra 35%/5% withdrawn; no new rates without explicit permission and measured need. | [R24 decisions](../design/D16_R24_ECONOMY_FINAL_LOCK_20261203.json), [CI279 correction](../qa/pve_closure_20261207/README.md) | economy/resources/professions/equipment/pve |
| PVE:M01–M13 / D13 | OWNER_LOCKED design, numeric candidates OPEN | 30 maps/300 zones/600 camps target, soft access, five difficulties. Latest M09–13 supersedes M09 OPEN. No generic Body XP; no auto catalogue activation. Boss LOCK. | [Original PvE log](../design/TMB_MONSTER_BOSS_V2_DESIGN_LOG.md), M01–08/latest M09–13/D13/D16.5 | pve/combat/economy/resources/progression/save |
| SKILL:M01–M14 | OWNER_LOCKED directions only | All C options; exact research direction, no runtime activation or coefficients by implication. | [Original register](../design/TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json) | skills/disciples/progression/combat/equipment/economy/vfx |
| SKILL:M15–M22 | M17 damage envelope OWNER_SELECTED; final review PENDING | Grandmaster selected; W01 183-node final review in existing records, 8-choice ballot and explicit candidate deltas/guard/AI/ownership. Other utility, pacing, migration, rare/mentor and advanced mechanics not approved. No runtime authorization. | [Original register](../design/TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json), [Final review](../design/TMB_GRANDMASTER_SWORD_DESIGN_20261207.md#10-final-review-candidate--owner-gate) | skills/combat/progression/disciples/economy |
| COMBAT / EXP / Core / Boss | LOCKED | Fixed real-time factor 1.5 correction, no x2/x3 player controls, no unapproved stat/EXP/Boss change. | [AGENTS real-time correction](../../AGENTS.md), [Combat stats](../COMBAT_STATS_V2_SPEC.md) | combat/progression/pve/skills/equipment |
| EQ01–08 / R24 +25 | Scoped owner LOCK | Ordinary +25 cap; preserve artifact/Core/EXP distinction and existing receipts. | [+25](../design/R24_ENHANCEMENT_CAP25_20261204.md), [cross-system contract](../operations/luna/ONE_GAME_CROSS_SYSTEM_TRANSACTION_CONTRACT_R4.md) | equipment/economy/resources/combat/save |
| MAP01:LS-Lxx / AT07 | LOCKED direction; runtime gate separate | Freeform master, latest scoped owner footprints and R1 exterior freeze; CLOSED/OPEN deferred; no Save geometry inference. | [Map master](../P3_ASSET_MAP_ENVIRONMENT.md#map01--master-design-lock-2026-12-04), [art](../art/IMPERIAL_TOTAL_ART_DIRECTION.md) | sect_map/buildings/uiux/art/save |
| ART:AS-CHAR | Owner A+C+B ART DIRECTION LOCK; original bindings protected | High-res painted Premium Mischievous Dark Chibi, extremely large head/eyes, wide grumpy mouth, vivid colors; no pixel character conversion or gloomy/semi-chibi target. Rigid weapon baked, VFX separate/HOLD, 28 cels/direction planning. AS48 Front V2 static candidate only, owner review OPEN. No activation. | [Canonical Art Bible](../P3_ART_BIBLE.md#final-character-master-pipeline-owner-acb-2026-12-07), [candidate evidence](../art/IMPERIAL_CHARACTER_ART_REDESIGN.md#as48-front-master-v2-static-evidence) | art/combat/uiux/vfx |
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
