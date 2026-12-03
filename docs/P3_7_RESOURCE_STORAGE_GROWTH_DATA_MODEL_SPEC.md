# P3.7 — RESOURCE, STORAGE & BASE GROWTH DATA MODEL SPEC

Status: CANONICAL DESIGN AUTHORITY  
Updated: 2026-10-06

Parents:
- `docs/P3_7_LONG_TERM_SECT_ECONOMY_HUNTING_SPEC.md`
- `docs/P3_7_BUILDING_TREE_SPEC.md`
- `docs/P3_7_DISCIPLE_LOADOUT_HUNTING_PROGRESSION_SPEC.md`
- `docs/P3_7_PROFESSION_WORK_MODIFIER_SPEC.md`
- `docs/DISCIPLE_MASTER_SCHEMA.md`

This spec owns:
- distinct resource identity;
- realm/tier progression;
- one large Sect Warehouse;
- reserve/lock rules;
- shared passive cultivation direction;
- six-foundation integration.

There is no Phẩm Lực system.

---

# 1. Resource items stay distinct

Do not merge different item identities into one generic material-power pool.

Examples:
- Phàm Thiết;
- Thanh Thiết;
- Huyền Thiết;
- Hàn Tủy Thiết;
- Thanh Linh Thảo;
- Tử Vân Thảo;
- Huyết Linh Sâm;
- Yêu Đan;
- Giao Long Cốt.

Each resource definition has:
- `resource_id`;
- display name;
- family/tags;
- realm/tier;
- stackability;
- source tags;
- usage tags;
- market value;
- optional special properties.

Different resources remain visibly different.

---

# 2. Realm/tier progression

Resources use a cultivation-flavored progression ladder.

Example:
1. Phàm;
2. Luyện Khí;
3. Trúc Cơ;
4. Kim Đan;
5. Nguyên Anh;
6. later realms appended as content expands.

Higher progression reveals higher-tier resource IDs.

Example mineral family:
- Phàm Thiết;
- Thanh Thiết — Luyện Khí;
- Huyền Thiết — Trúc Cơ;
- higher metals later.

The tier is readable category data.
It is not a continuous power number.

---

# 3. No Phẩm Lực

Remove continuous Phẩm Lực from P3.7 resource gameplay.

Do not use:
- base_pham_luc;
- total_pham_luc;
- construction PL;
- processing PL;
- crop PL;
- output PL.

Progression uses:
- explicit resource IDs;
- realm/tier;
- quantities;
- building level;
- profession level;
- recipe/crop requirements.

If a stronger material is materially different, create a different resource ID.

Example:
- Thanh Thiết;
- Huyền Thiết;
- Tinh Luyện Huyền Thiết.

This is easier for the player to read and balance.

---

# 4. No Sect Warehouse capacity limit

Sect resource storage is logically unbounded for normal stackable resources.

Stacks may reach millions or more.

Do not:
- stop production because storage is full;
- require warehouse upgrades merely for numeric capacity;
- split identical resources into many small stacks.

Use a safe integer range.

---

# 5. Warehouse building purpose

Kho Tông Môn remains useful for automation rather than storage-space gating.

Possible functions:
- reserve rules;
- protected/locked resources;
- routing to production;
- routing to market;
- supply restock;
- priority rules;
- reporting/search/filter;
- unique-item handling;
- later multi-location logistics.

Do not add a hidden capacity ceiling without explicit user approval.

---

# 6. Stack model

Canonical commodity stack key:

**resource_id**

A stack stores:
- quantity;
- shared metadata only when needed.

Different realm/tier/material identities use different resource IDs.

---

# 7. Unique items remain individual

Normally individual:
- equipment;
- Pháp Bảo;
- Chí Bảo;
- manuals/unique techniques;
- story/quest objects;
- boss artifacts;
- rolled crafted items.

They may store:
- unique id;
- ownership;
- affixes;
- durability;
- history;
- creator.

They do not use commodity-stack semantics.

---

# 8. Construction material consumption

Normal construction consumes explicit quantities from allowed material families.

Examples:
- Linh Mộc-family quantity;
- Khoáng-family quantity;
- Spirit Stones;
- exact milestone specialty item when needed.

Requirements are quantity-based.

Example:
- 120 Linh Mộc;
- 80 Thanh Thiết;
- 500 Linh Thạch.

Higher-level construction may require higher-tier resource IDs explicitly.

Do not convert mixed materials into one hidden power total.

Warehouse reserve/lock rules must be respected.

---

# 9. Higher progression unlocks higher-grade resources

Examples:
- higher Mining + deeper Mine -> higher-tier ores;
- higher Linh Thực + stronger fields -> higher-tier crops;
- higher hunting regions -> stronger monster materials;
- higher crafting -> recipes using those materials.

Use explicit content unlocks, not continuous PL thresholds.

---

# 10. Universal passive cultivation

Every living disciple passively gains cultivation during ordinary work.

Shared work-cultivation formula is owned by:
`docs/P3_7_PROFESSION_WORK_MODIFIER_SPEC.md`

Profession-specific systems must not invent separate work-Tu-Vi formulas.

Focused cultivation, Secret Chamber and hunting remain different activity categories with stronger progression.

---

# 11. Six-foundation roles

Use the canonical six foundation fields:

- Tư Chất;
- Căn Cốt;
- Cơ Duyên;
- Thông Tuệ;
- Mị Lực;
- Tiềm Lực.

Shared work formulas are owned by:
`docs/P3_7_PROFESSION_WORK_MODIFIER_SPEC.md`

Canonical P3.7C1 meaning:

- Tư Chất -> base cultivation/Tu Vi progression;
- Căn Cốt -> body-training progression, not generic work stamina;
- Cơ Duyên -> meaningful luck/outcome checks;
- Thông Tuệ -> learning/profession/mastery progression;
- Mị Lực -> social power and Dẫn Tiên recruitment;
- Tiềm Lực -> long-term Realm + Body stat-growth quality.

The open-point formulas and Dẫn Tiên rules are owned by:
`docs/P3_7C1_FOUNDATION_DAN_TIEN_SPEC.md`.

Do not multiply all six into every profession.

---

# 12. Base cultivation UI

The player should be able to see a derived value such as:

**Tu Vi nền: +120/giờ**

Advanced detail may explain existing cultivation modifiers.

Work adds only the shared profession-level work-cultivation modifier.

---

# 13. At-home autonomous self-investment

A disciple at the sect may autonomously spend personal Spirit Stones on:
- Secret Chamber;
- pills;
- equipment;
- talismans;
- Pháp Bảo;
- market goods;
- later auctions/services.

AI choice depends on:
- personality;
- wealth;
- realm progress;
- injury;
- role;
- policy;
- expected utility.

---

# 14. Pill logic

Pills may support:
- direct cultivation gain;
- cultivation-rate buff;
- breakthrough;
- healing;
- stamina;
- combat preparation.

Lower-tier pills may remain usable at higher realm but become economically inefficient instead of being hard-blocked unless content explicitly requires a restriction.

---

# 15. Locked decisions

1. Resource IDs remain distinct and visible.
2. Realm/tier replaces continuous Phẩm Lực.
3. Resource use is quantity-based.
4. Commodity stacks may become extremely large.
5. No normal warehouse capacity cap.
6. Warehouse progression is automation/logistics, not numeric storage.
7. Higher progression unlocks higher-tier resource IDs.
8. Unique gear/artifacts remain individual.
9. All living disciples have passive cultivation growth.
10. Shared work/foundation formulas come from the profession modifier authority.

## D07 — RESOURCE SYSTEM — OWNER LOCKED 2026-12-03

TOTAL GAMEPLAY DEPTH DESIGN / G05–G07 / PR72 / ONE GAME / WEB ONLY. Design only.

| ID | Owner decision |
|---|---|
| 106C | Kết hợp nguyên liệu phổ thông, nguyên liệu đặc trưng và tài nguyên quý hiếm theo công dụng. |
| 107C | Phân theo cảnh giới, họ tài nguyên và công dụng; chỉ tạo biến thể khi có nhu cầu thực tế. |
| 108C | Nguyên liệu phổ thông dùng ID và số lượng; nguyên liệu đặc biệt có phẩm chất riêng khi cần, không khôi phục Phẩm Lực. |
| 109C | Phân nguồn rõ giữa khai thác, trồng trọt, chăn nuôi, PvE, chế tạo, giao dịch và cơ duyên. |
| 110C | Giữ công dụng trong công thức, công trình, tân đệ tử, tinh luyện và giao dịch. |
| 111C | Một số nguồn đặc thù có tài nguyên riêng; tiến trình cơ bản vẫn có nguồn thay thế hợp lệ. |
| 112C | Có trữ lượng, chu kỳ tái tạo và đặc tính riêng theo loại tài nguyên. |
| 113C | Theo thăm dò, chuyên môn, môi trường và kiểm tra Cơ Duyên có ý nghĩa. |
| 114C | Có công thức tinh luyện cụ thể, tiêu hao nguyên liệu, thời gian và công suất. |
| 115C | Chỉ thay thế trong nhóm tương thích mà công thức cho phép, có thể ảnh hưởng kết quả. |
| 116C | Tái chế theo loại vật phẩm, thu hồi một phần vật liệu và thành phần phù hợp. |
| 117C | Mỗi vùng có nguồn phổ thông và đặc sản sinh thái, có thể trùng lặp hợp lý. |
| 118C | Có nguồn giống, giữ giống, nhân giống và cải tạo giống theo cơ chế từng loại cây. |
| 119C | Một số nguồn thay đổi theo môi trường, chu kỳ và sự kiện có thể dự báo. |
| 120C | Theo dõi trong cùng hệ thống sở hữu nhưng chưa được sử dụng cho đến khi giao nhận hợp lệ. |
| 121C | Chỉ áp dụng hao hụt hoặc hạn bảo quản cho nhóm có đặc tính phù hợp, có biện pháp bảo quản. |
| 122C | Nguồn đặc thù theo hệ thống cải tạo; bảo vệ và cấp phát trực tiếp bởi Tông chủ. |
| 123C | Hiển thị kiến thức đã biết, nguồn có thể tìm kiếm và điều kiện khám phá. |
| 124C | Phải có ID hợp lệ, nguồn cung, công dụng, điều kiện mở khóa và liên kết gameplay được xác định. |
| 125C | Theo nhu cầu tiêu thụ, thời gian sản xuất, nhân lực, logistics, độ hiếm và vai trò tiến trình. |

Cross-system reconciliation:
- Preserve ResourceRegistry, stable resource IDs, quantity-based recipes, one canonical Warehouse, unique-item identity, and no continuous Pham Luc. Realm labels/ranks must be mapped explicitly to the locked 30-realm ladder; legacy rank numbers are not automatic new realm indices. The 630 historical design slots and 200-monster candidate catalogue are not activation quotas. Reuse existing IDs where identity matches; do not rename or activate unsupported candidates.
- D07 118C supersedes the no-seed-item direction in Spirit Field spec for future production design. Real seed sources, reserves, reproduction and crop-specific improvement are required; exact costs, counts, whether seeds are separate stack IDs or explicitly tracked seed stocks, lifecycle and migration are OPEN for D08. Existing crop timers/saves remain unchanged until a compatible migration is authorized.
- D05/D07 120C: material in transit is tracked within one ownership authority and is not spendable before valid receipt. Distinguish available, reserved, worksite, carried and consumed states without double counting. Physical local buffers are not a global Warehouse capacity ceiling. Keep M09 temporary loot bag, one kill settlement, D03 manual allocation of permanent-improvement materials, and Sect-owned equipment. Earlier autonomous equipment purchases and separate work Tu Vi multipliers in this file are historical conflicts, not new V2 permissions.
- Renewable resource nodes require persistent depletion/regrowth clocks, bounded harvest and shared state across visible/background simulation. No per-frame rare-roll farming, free replenishment from reload or view switching. Cơ Duyên uses meaningful authorized outcome checks; exact trữ lượng, regeneration, season, weather, discovery and source conditions remain OPEN.
- Refinement/substitution/salvage/spoilage require explicit per-content inputs, outputs, time, quality eligibility, loss/residue rules, conservation and valid consumers. Prevent positive material loops and duplication. Do not apply global spoilage, universal quality or universal upward conversion. Preserve existing matching special-root source rules and baseline nonboss alternatives; exact tradeability and market prices deferred to D09.
- Activation requires a valid registered identity, approved accessible producer, concrete consumer, unlock, delivery and settlement path; distinguish DESIGN/CANDIDATE/CODED/VERIFIED. Counts and economic rates remain OPEN until content crosswalk and actual production/consumption validation. D07 does not authorize gameplay, Save, prices, source activation or automatic migrations.

Next D08 — BUILDING & PRODUCTION SYSTEM, reconcile P3_7_BUILDING_TREE_SPEC.md and P3_7_SPIRIT_FIELD_SPEC.md with D01–D07. Preserve building Lv1–100 and existing mechanisms unless explicitly revised by owner. 

## D16 — TOTAL RESOURCE ACQUISITION (2026-12-03)

Canonical resource authority remains here. Quantitative candidate data and per-ID consumer references are stored once in [existing 119-recipe design catalogue](design/PVE_BAL01_119_RECIPES_CANDIDATE_20261110.json), d16_acquisition. This section is a controlling crosswalk, not a new registry. Source snapshot f51fc396812a9317c5b90a7d6610c8707661b274. Acquisition data commits e3b472cc, efbe803b, a8312639, 4e9c67c7.

- 65/65 requested profiles: six crops, five extraction/gathering, 54 normal-monster materials, including 51 previously proposed unregistered IDs. Ten supplemental profiles cover otherwise missing Body/gear materials, including three gate seals and existing Thanh Thiết/Yêu Đan. All 29 exact Body gate rows and 19 material/seal IDs preserved. No new IDs or runtime registration.
- Six crop profiles replace legacy continuous worker reservation only at future implementation: one reserved seed (logical stock keyed by existing crop ID), active planting, autonomous growth, active harvest, physical delivery. Initial seeds are proposed actual merchant stock and funded orders, not current registered seed goods; successful harvest candidate returns one seed plus specified crop yield, additional propagation consumes actual produce. Old three crop total base times 10/12/24 ticks retained as reference; higher crop timing, price, yields and seed restock are candidates. No double fee, no seed grant on reload. Preserve existing Linh Tuyền Chi Tâm milestones and real upgrade requirements; their throughput remains a separate bottleneck. Do not unlock high crops by ignoring those gates.
- Extraction/gathering: shared node reservoir, finite batch and active work, independent time-based regeneration, actual travel/haul, no positive stock creation on reload. Proposed Huyết Linh Sâm/Kim Cốt Thảo/Tiên Tủy Liên cultivation, Thần Mạch Tinh mine, Bất Hoại Tủy Dịch/Hỗn Độn Tủy Hoa gathering use existing Body material identity; reserve whole authorized next Body gate before optional alchemy/forge consumption. No new sellability or automatic NPC buyback; prices and net economy must be benchmarked, especially expensive Body market materials.
- 54 normal profiles use existing selected species, 30 explicit candidate species camp addresses (including supplemental routes), and 10/15/35% candidate rates as sized by Q1 demand; 24 rates increased relative to old candidate rows, not live pilot. Existing 7-species live loot untouched. Per-species shared slot/generation, actual kill and delivery receipt; no guaranteed expected payout, no summon reward, no fake R30 Boss-required baseline. Ordinary R30 uses R29 material routes. Camp address, 2 normal slots/species and historical candidate cooldown are capacity design, not proof of world spawn readiness. Preserve active world cap and actual camp limits.
- Body seals remain protected: proposed nonboss eligible gate trials at 10/20/29, one actual allocated seal, no repeat grant while owned/reserved/used, existing conditional funded market route remains. Trial mechanics and Linh Tủy hunt/market throughput not yet modeled. No change to exact gate manifest.
- Reference sizing is one batch per core family/day (break only for pending gate), one baseline 10-slot kit and one exact gate per 7 days, alternative Q1/Q4, one 480-minute reference worker day, 4 minutes/kill sensitivity. This is a workload scenario, not an owner progression target. 28 realm cases x2; all input references resolved. Q1 workload >480 minutes at 27–29; Q4 at 24/28 realms, one Q4 hunt demand >120 kills at realm10. Q4 Hỗn Độn Tủy Hoa demand exceeds one-node reference supply at realms26–29. These are intentional measured constraints, not grants. Use multiple real eligible workers/sites, staged batches or lower-grade orders; don't multiply drop or production on UI. Full route time, rest, needs, seed replenishment, forge work, failures, costs, multi-disciple concurrent demand and variance remain open.
- Preserve current progression and medicine potency. Example r30 36 Q1 Tu Vi pills =232,668 XP (0.002272% of current 10,240,200,000 XP realm total). This sizing does NOT close high-realm pacing. D16.6 must evaluate actual advancement target, natural rate, direct/essence source budgets, pill supply and shared satiety. No balance claim based only on BOM coverage. No gameplay, Save, assets, runtime activation or release change.
