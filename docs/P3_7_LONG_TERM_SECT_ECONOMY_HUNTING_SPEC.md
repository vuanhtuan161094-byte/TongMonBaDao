# P3.7 — LONG-TERM SECT ECONOMY, PROFESSIONS & HUNTING SPEC

Status: CANONICAL DESIGN AUTHORITY  
Date: 2026-10-05

This document is the canonical authority for the long-term management direction agreed with the user after reviewing the current playable slice and reference gameplay.

Do not simplify this back into a short "mine -> iron -> upgrade" loop. The target is a long-running sect simulation with 1,000–3,000 disciples, a hunting-centric economy, autonomous disciple growth and a deep but low-micro management layer.

---

## 1. Core identity

Tông Môn Bá Đạo is primarily:

**a hunting/cultivation sect simulation with a living economic rear base.**

Long-term target population:
- 1,000–3,000 disciples;
- only a limited visible subset is rendered on the live Godot map;
- most disciples are managed through teams, halls, assignments, policies and AI;
- the player may directly intervene in important individuals.

Target labor split:
- roughly 70% hunting / expeditions / outside activity;
- roughly 30% rear-base production, healing, logistics, cultivation services and commerce;
- this ratio is a policy target, not a hard invariant.

The player is the Sect Master, not a worker-clicking RTS controller.

---

## 2. Player control hierarchy

1. Sect-wide policy.
2. Hall/team/group assignment.
3. Long-term disciple role/profession assignment.
4. Direct order for exceptions or important disciples.
5. Survival AI always overrides suicidal commands.

Disciples may have preferences and propose choices, but the Sect Master retains final authority.

---

## 3. Hunting is the main outward gameplay

Default hunting is autonomous.

The player chooses:
- team;
- region;
- target type;
- risk posture;
- retreat threshold;
- supply policy.

Standard team size:
- 5 disciples.

Some traits may support solo play:
- Cô Tinh;
- Độc Hành;
- Sát Tinh;
- future equivalent traits.

Soloing may grant specific advantages but carries higher risk.

No permanent disciple death in the current design.

Failure generates **Thương Thế** instead.

### Thương Thế

Range: 0–100.

Conceptual bands:
- 0–20: light injury;
- 21–50: meaningful combat penalty;
- 51–75: cannot normally depart;
- 76–100: severe injury, requires substantial recovery.

Exact thresholds are balancing data, not immutable constants.

Recovery:
- rest;
- medical hall;
- pills/medicine;
- sect buffs;
- later specialist healing systems.

---

## 4. Hunting costs

Hunting does not require an arbitrary entry fee.

Natural costs:
- time;
- stamina;
- medicines/pills consumed;
- equipment durability;
- injury risk;
- team travel time;
- later logistics/supply capacity.

---

## 5. Hunting rewards

Hunting may directly drop:
- cultivation EXP / Tu Vi reward;
- Spirit Stones;
- monster materials;
- Monster Cores / Yêu Đan;
- equipment;
- pills;
- techniques;
- talismans;
- rare items;
- treasure fragments;
- sect-treasure fragments;
- encounter/opportunity rewards.

Do not over-rationalize why monsters drop Spirit Stones. Gameplay clarity is more important.

Weak monsters may still drop loot, but cultivation reward should diminish sharply when the power gap is extreme.

---

## 6. Hunting inventory model — no giant personal inventories

With 1,000–3,000 disciples, every disciple must NOT have a full RPG inventory.

A disciple maintains a small personal/use state, including:
- currently assigned **Sect-owned** equipped gear;
- personal Spirit Stones;
- Contribution Points;
- a very small consumable/loadout allowance;
- personal state and progression.

Hunting does **not** use a secondary loot warehouse or persistent reward bag.

When an encounter resolves:
- item/material loot -> main Sect Warehouse immediately;
- sect Spirit Stone share -> sect economy immediately;
- personal Spirit Stone share -> participating disciples immediately;
- Tu Vi / Contribution / combat or hunting progression -> participating disciples immediately.

The team's carried inventory is only an outward **supply loadout** (medicine, pills, talismans, food, emergency items). It is not used to store hunting rewards.

---

## 7. Loot settlement and ownership

Default concept:
- most raw material loot is sect property;
- a configurable share of Spirit Stones becomes personal team income;
- rare equipment enters the main Sect Warehouse as sect-owned property;
- hunters receive Contribution Points for bringing valuables home.

Sect policies may later define the split.

Example policy:
- 60% Spirit Stones to sect;
- 40% divided among participants.

High sect cut:
- enriches sect;
- slows personal disciple growth;
- may reduce satisfaction.

High personal share:
- disciples buy eligible personal services/pills and progress autonomously; equipment is allocated from Sect-owned stock;
- sect treasury grows more slowly.

This is intended management gameplay.

---

## 8. Equipment distribution

**All equipment is Sect-owned**, per the newer user decision recorded in `docs/WEAPON_EQUIPMENT_V2_REALM_MAP_SET_MATRIX.md`. No disciple-owned equipment and no payment/Contribution compensation to move a piece from one disciple to another.

Allocation is policy-driven (hunters, roles, team need, rarity/protection, reserve/lock and favorite disciples) with direct Sect Master override. A disciple may request or auto-equip from authorized Sect inventory, not purchase personal gear. Do not require manual equipment management for thousands of disciples.

---

## 9. Disciple growth has several independent axes

A disciple can grow through:

1. Cultivation realm.
2. Profession levels.
3. Combat skills / techniques / mastery.
4. Equipment and treasures.
5. Personal wealth.
6. Contribution Points.
7. Relationships / traits / future life history.

Realm and profession are not the same thing.

A low-realm legendary farmer/miner/crafter must be possible.

A high-realm cultivator may still perform low-tier work if desired.

Prefer soft economic inefficiency over hard content locks.

---

## 10. Profession system

Target:
- profession levels may exceed 100 and can reach 1,000+;
- profession levels never decay;
- each profession level grants +1% base profession efficiency;
- EXP requirement increases every level;
- very high profession levels become progressively harder.

Basic efficiency:
**Profession multiplier = 100% + profession level × 1%.**

Examples:
- Lv.1 -> 101%;
- Lv.100 -> 200%;
- Lv.500 -> 600%;
- Lv.1000 -> 1100%.

Final production still also depends on building, condition, tools, buffs and material/process constraints.

---

## 11. Profession talents

Profession talent should primarily accelerate **profession EXP gain**, not simply hand out huge instant output.

Example:
**Khoáng Mạch Thân Hòa**
- Mining EXP +80%;
- possibly a small rare-resource bonus.

This produces long-term specialists naturally.

Two disciples may start at the same Mining level but diverge greatly after years of work.

---

## 12. Profession specialization milestones

High profession level must not be only +1% repeated forever.

Professions also have **specialization milestones**.

Example Mining milestones:
- Lv.10: small rare-ore discovery bonus;
- Lv.50: lower stamina cost;
- Lv.100: improved material quality;
- Lv.250: detect hidden veins;
- Lv.500: access special mining phenomena;
- Lv.1000: legendary grandmaster effect.

Exact milestones differ by profession.

Principle:
- breadth across many professions -> broad life/physical bonuses;
- deep specialization -> powerful profession-specific advantages.

---

## 13. Broad profession experience can strengthen the disciple

Working should not create permanently weak disciples.

A disciple may gain small general bonuses from accumulated profession milestones, for example:
- HP;
- DEF;
- ATK;
- stamina;
- other modest universal bonuses.

This is **Bách Nghệ Lịch Luyện**.

It must remain secondary to cultivation/combat progression, but enough that a disciple with a long working life feels seasoned rather than wasted.

---

## 14. Unified cultivation rate model

Every disciple has a **Base Cultivation Rate** expressed directly as Tu Vi per time unit.

Example:
- Base Cultivation Rate = 100 Tu Vi/hour.

This rate comes from:
- spiritual root;
- realm;
- technique;
- physique;
- bloodline;
- sect-wide cultivation buffs;
- other authority systems.

Activities apply clear modifiers.

Conceptual examples:
- focused cultivation: around 100% of base;
- working: significant passive portion, roughly 30–40% starting design;
- resting: lower passive portion plus recovery;
- secret chamber: strong multiplier in exchange for personal Spirit Stones;
- hunting/travel: passive cultivation plus kill/encounter cultivation rewards.

UI should preferably show the resulting value directly:
**+43 Tu Vi/hour**
rather than forcing players to calculate hidden percentages.

Exact rates require balancing and are not locked constants yet.

---

## 15. Workers must not become obsolete cultivators

Working gives:
- profession EXP;
- passive Tu Vi;
- wage / Contribution Points / personal economic value;
- chance of profession insight;
- broad life/profession milestone progress.

A worker can later spend personal Spirit Stones on:
- Secret Chamber;
- pills;
- equipment;
- market goods;
- future auctions/services.

Thus:
**work -> wealth/profession -> self-investment -> combat/cultivation growth.**

Focused cultivators gain realm faster but produce less economic value.

Hunters gain loot and combat/cultivation progression but pay risk and consumption costs.

These are different viable life paths.

---

## 16. Secret Chamber / Mật Thất

Secret Chambers are paid cultivation services.

They are not automatically free just because a disciple belongs to the sect.

A disciple may pay personal Spirit Stones for a stronger cultivation multiplier.

The Sect Master controls:
- price;
- discounts;
- priority;
- free access for selected statuses;
- later capacity policies.

Possible policy examples:
- ordinary disciple: full price;
- Inner Disciple: 20% discount;
- Direct Disciple: 80% discount;
- Elder: free.

Disciple AI chooses whether to spend based on personality, habits, wealth and goals.

The player may override important individuals.

---

## 17. Personal Spirit Stone AI

Disciple AI may use personal wealth differently according to personality/habits.

Examples:
- ascetic -> Secret Chamber, pills, techniques;
- battle-mad -> equipment, medicines, hunting supplies;
- hedonistic -> tavern/services/luxury;
- frugal -> saves;
- treasure-seeker -> auctions/items.

The Sect Master may impose restrictions or priorities.

---

## 18. Rear-base profession families

The rear economy must expand well beyond six jobs.

Planned profession families include:

### Resource
- Mining;
- Spirit Farming;
- Forestry;
- Gathering.

### Crafting
- Artifact Refining;
- Alchemy;
- Talisman Crafting;
- Formation Inscription.

### Spirit beasts
- Taming;
- Rearing;
- Beast Medicine.

### Logistics
- Warehousing;
- Supply;
- Construction.

### Lifestyle/support
- Cooking;
- Brewing;
- Medicine.

### Commerce
- Trading;
- Appraisal.

### Cultivation support
- Teaching;
- Guardian duty.

### Exploration
- Monster Hunting;
- Exploration.

Not all professions are available at game start.

---

## 19. Resource model — explicit identity + realm/tier

Resources remain distinct item identities.

Examples:
- Thanh Linh Thảo;
- Huyền Thiết;
- Yêu Đan.

Each resource has:
- explicit ID/name;
- family/tags;
- realm/tier;
- quantity;
- source/usage/market data.

There is no continuous Phẩm Lực value.

Higher progression unlocks higher-tier resource IDs rather than converting all materials into one hidden power number.

---

## 20. No hard disciple-realm work lock

A high-realm disciple may perform low-tier work.
A low-realm disciple with strong profession mastery may perform difficult work when the facility/content permits it.

Do not hard-block normal work simply because the disciple realm is below the resource realm unless lore/physics explicitly requires it.

Prefer explicit:
- required profession level;
- building level;
- recipe/crop unlock;
- more time/cost/risk where appropriate.

---

## 21. Material upgrading/refinement

Low-tier materials may be processed into higher-tier named resources only through explicit recipes.

Example:
- many Thanh Thiết + cost -> fewer Huyền Thiết;

if such a recipe exists.

Do not use a generic PL conversion pool.

---

# 22. BUILDING CONSTRUCTION RESOURCE AUTHORITY

This section is the current proposed common rule for all normal buildings.

The goal is to avoid each building level requiring a unique shopping list.

## 22.1 Three universal construction inputs

Normal building construction/upgrades primarily consume:

### A. Linh Mộc
Structural wood / organic construction resource.

Sources:
- forestry;
- gathering;
- later monster/rare plant sources.

### B. Khoáng Liệu
Structural mineral/stone/metal resource.

Sources:
- mines;
- hunting;
- exploration.

### C. Linh Thạch
Money + construction energy + formation activation cost.

This is both an economy sink and a cultivation-world construction resource.

These three are the universal base.

---

## 22.2 Construction uses explicit quantities

Building requirements use:
- explicit resource families/IDs;
- explicit quantities;
- Spirit Stones.

Example:
- 120 Linh Mộc;
- 80 Thanh Thiết;
- 500 Spirit Stones.

Higher construction tiers may require higher-tier named resources.

Warehouse reserve/lock rules protect valuable materials.

Do not convert unlike materials into one hidden construction-power value.

---

## 22.3 Building-specific specialty material only at milestone upgrades

Ordinary levels use:
- Linh Mộc;
- Khoáng Liệu;
- Linh Thạch.

Major milestones may require one thematic specialist component.

Examples:

### Spirit Field
Milestones may require:
- Linh Tuyền;
- Spirit Soil;
- formation component.

### Mine
Milestones may require:
- exploration formation core;
- reinforcement component;
- special drilling/refining part.

### Alchemy Hall
Milestones may require:
- furnace core;
- Fire Essence;
- medicinal formation component.

### Artifact Hall
Milestones may require:
- furnace core;
- special metal;
- Fire Essence.

### Secret Chamber
Milestones may require:
- Formation Core;
- spirit-jade / energy-conducting material.

### Beast Hall
Milestones may require:
- Beast Core;
- taming formation component.

The specialty item exists to make milestone upgrades memorable, not to create dozens of routine currencies.

---

## 22.4 Construction progression

Normal building level range:
**Lv.1–100.**

Routine levels increase a combination of:
- efficiency;
- local storage;
- process capacity;
- quality/success chance;
- automation;
- facility power;
- minor operational parameters.

Milestone levels unlock meaningful mechanics.

Conceptual milestone cadence:
- Lv.10;
- Lv.20;
- Lv.30;
- Lv.50;
- Lv.75;
- Lv.100.

This cadence is design data and may vary by building.

---

## 22.5 Scale comes from more buildings, not Lv.8,000 mines

Building level does not need to be infinite.

Default cap:
**Lv.100 per instance.**

Scale long-term by increasing the number of facilities.

Example:
- initial cap: 10 Spirit Fields;
- when all 10 reach the required mature/max condition plus sect requirements, unlock Spirit Field #11;
- later #12, etc.

This supports thousands of disciples without absurd single-building levels.

Individual facilities may specialize:
- herb field;
- grain field;
- spirit-flower field;
- rare medicine field.

---

## 23. Building categories planned

Core:
- Main Hall;
- Warehouse;
- Disciple Residence;
- Spirit Field;
- Mine;
- Spirit Forest;
- Cultivation Platform;
- Secret Chamber;
- Medical Hall.

Production:
- Alchemy Hall;
- Artifact Hall;
- Talisman Hall;
- Formation Hall;
- Kitchen;
- Brewery.

Beast/logistics:
- Spirit Beast Hall;
- Beast Pens;
- Supply Hall;
- Transport/warehouse extensions.

Economy/life:
- Market;
- Tavern;
- Flower House;
- luxury/leisure services;
- auction functions later.

World/combat:
- Sect Gate;
- Hunter Hall;
- Expedition Hall;
- future mission/intelligence facilities.

The canonical detailed building tree is defined in `docs/P3_7_BUILDING_TREE_SPEC.md`.

---

## 24. Sect Treasures / Chí Bảo

All owned sect treasures may contribute their effects.

Do NOT force the player to activate only 3–5 and leave the rest useless.

UI should aggregate the total effects.

Possible effects:
- all-disciple damage;
- HP;
- DEF;
- cultivation rate;
- profession EXP;
- production;
- market income;
- hunting loot;
- rare discovery;
- healing;
- travel.

Duplicate treasures/fragments may improve **Cộng Minh** or equivalent growth rather than becoming trash.

---

## 25. Sect Level

Sect Level represents organizational scale, not direct raw combat power.

It can govern:
- disciple capacity;
- hunting team capacity;
- land;
- building count limits;
- accessible world regions;
- market scale;
- policy sophistication;
- reputation;
- branch-sect capability;
- visitor/merchant quality.

Do not make Sect Level simply "+X% ATK".

---

## 26. Building scale and 70/30 economy

Rear base roughly supports the hunting majority through:
- pills;
- medicine;
- equipment;
- talismans;
- formations;
- food;
- spirit beasts;
- carrying capacity;
- healing;
- Secret Chambers;
- commerce;
- storage/logistics.

Hunters return:
- Spirit Stones;
- monster cores;
- monster materials;
- rare items;
- treasure fragments;
- techniques;
- opportunities.

The two halves feed each other.

---

## 27. Locked design principles

1. 1,000–3,000 disciples are allowed.
2. The player never manually manages thousands of full inventories.
3. Team/group/policy automation is mandatory.
4. Standard hunting team is 5; solo traits can override.
5. Combat defeat does not permanently delete a disciple; injury is the normal combat loss state. Lifespan expiry follows the separate Ma/Hồn persistence rule.
6. Hunting consumes natural resources/time/durability/medicine.
7. Hunting is a primary progression/reward source.
8. Work also develops the disciple.
9. Professions can reach 1,000+ and do not decay.
10. Every profession level grants +1% profession efficiency.
11. Profession EXP requirement rises with level.
12. High profession milestones add specialization effects.
13. Sect members gain passive cultivation even while working; exact balance comes later.
14. Secret Chambers consume personal Spirit Stones and strongly accelerate cultivation.
15. Personal AI spends money according to personality/habits; Sect Master may intervene.
16. Equipment distribution is policy-driven with manual override.
17. Resources use explicit IDs, realm/tier and quantity; there is no continuous Phẩm Lực.
18. Higher progression unlocks higher-tier named resources.
19. High-realm disciples may do low-value work; low-realm profession masters may perform difficult work if capable.
20. Buildings use a common construction language and cap around Lv.100 per instance.
21. Long-term scale comes from more facilities, teams, land and disciples.
22. All Sect Treasures may contribute; no tiny active-slot limit.
23. Hunting/outside activity is the main long-term direction; rear economy exists to support and profit from it.

---

# 28. CHILD AUTHORITY MAP

This parent spec owns only the high-level long-term sect-economy direction.

Use the child specs for concrete subsystem rules:

### Buildings
`docs/P3_7_BUILDING_TREE_SPEC.md`

Owns:
- building families;
- Lv.1–100 behavior;
- worker/capacity rules;
- milestone mechanics;
- building dependencies.

### Resources / warehouse / base growth
`docs/P3_7_RESOURCE_STORAGE_GROWTH_DATA_MODEL_SPEC.md`

Owns:
- resource identity;
- realm-grade metadata;
- realm/tier + quantity;
- one canonical Sect Warehouse;
- stack/reserve/lock semantics;
- passive cultivation;
- six-foundation integration;
- home self-investment.

### Time / movement / work cycle
`docs/P3_7_TIME_SPEED_COOLDOWN_SPEC.md`

Owns:
- movement speed;
- attack speed;
- work speed;
- cast time;
- cooldown;
- construction duration;
- recovery/downtime;
- physical work cycles.

### Disciple loadout / hunting progression
`docs/P3_7_DISCIPLE_LOADOUT_HUNTING_PROGRESSION_SPEC.md`

Owns:
- scalable personal loadout;
- item ownership;
- autonomous equipment choice;
- Contribution;
- monster realm/reward scaling;
- hunting cultivation targets.

### Disciple lifespan
`docs/DISCIPLE_LIFESPAN_CANON.md`

Owns:
- lifespan expiry;
- Ma/Hồn persistence;
- longevity/revival effects;
- roster-removal semantics.

Implementation progress does **not** belong in this design spec.
Read `CURRENT_CHECKPOINT.md` for current runtime status.

---

# 29. LOCKED CROSS-SYSTEM CORRECTIONS

## Hunting reward routing
- no Loot Warehouse;
- no persistent Team Loot Bag for rewards;
- ordinary item/material rewards go directly to the main Sect Warehouse when generated;
- personal Tu Vi, Contribution, mastery/progression and personal Spirit Stone share are granted directly to the participating disciple;
- carried team inventory outside the sect is for supplies/logistics only.

## Lifespan persistence
- lifespan expiry does not delete the disciple record;
- the disciple transitions to Ma/Hồn state;
- roster/history/relationships remain;
- valid longevity/revival effects may restore life;
- only expulsion removes the disciple from the sect roster.

## Warehouse
- no gameplay storage-capacity ceiling;
- resource IDs remain distinct;
- there is no continuous Phẩm Lực system;
- P3.7 uses one canonical Sect Warehouse for stackable resources.

## Phase discipline
- design specs define mechanics;
- implementation status lives only in `CURRENT_CHECKPOINT.md`;
- only one gameplay implementation phase may be active at a time.


# 30. PROVISIONAL HYBRID RESOURCE AUTHORITY — USER ACKNOWLEDGED 2026-10-11

**Decision status: APPROVED IN PRINCIPLE / PROVISIONAL, NOT NUMERICALLY LOCKED AND NOT CODED.** User accepts the hybrid direction for **early playable sect management**, pending final authorization rules and budget/cost balancing. These principles complement, not supersede, locked Sect-owned equipment, canonical Warehouse, personal Spirit Stones and Contribution rules. Do not infer gameplay implementation permission from this record.

**Ownership and authority:**

1. **Sect Warehouse / Sect capital** — one canonical Sect-owned material/item inventory; disciples may **consume common production inputs automatically only for an authorized actual task** under the Sect Master policy and limits. The Sect Master sets production goal, team/hall priority, material `reserve_min`, locked IDs/unique items, permitted recipe/content tier and spending/batch ceilings. Completing work commits actual input/output via canonical transaction **exactly once**; UI is a read-only projection. No private bulk-material/loot warehouses.
2. **Personal money and service purchases** — personal Spirit Stones/Contribution remain owned by the disciple. An eligible disciple may autonomously pay for permitted personal services/pills under current real wallet and authorization rules (future exact budgets pending); Sect policy can restrict class/price/priority. Never allow personal spending to debit Sect money or Sect inventory without a separately authorized Sect transaction.
3. **Equipment** — **every gear instance remains Sect-owned**; autonomous equip/use means *authorization to receive/reallocate*, **not** personal purchase/title. Sect Master may lock, reserve or manually equip. Legacy P2.6 `try_auto_upgrade / purchase_and_equip` shop+wallet behavior is **compatibility**, not authority for new V2 property or automatic Sect-stock depletion. When implementing migration, preserve old-save compatibility and test item ownership/slots/transaction.
4. **Strategic expenditures** — major building construction/upgrades, rare/locked materials, milestone components, precious elixirs, high-grade production and irreversible conversions need a Sect Master decision **unless** the user explicitly delegates that category in policy. AI may recommend, preview and queue eligible routine requests, but cannot bypass reservations/locks/budgets.
5. **Mode direction** — `Balanced` default: ordinary assigned work self-runs within valid conditions; `Conserve`: protect higher reserves/less optional spending; `Growth`: favor authorized investments under caps. These are **policy concepts**, not currently implemented mode flags or approved percentages. A mode never overrides survival policy, permissions or inventory locks.
6. **Scale / UX** — policy → team/hall/worksite → individual exception, rather than confirming every repetitive transaction for 1,000–3,000 disciples. Allow Tông Chủ to inspect who/why/what was consumed; make refusals understandable. Every automatic spend requires one actor/task/source, available stock and bounded permission, deterministic save/restore and anti-double-spend.

**Explicitly deferred until later economic balancing:** numeric budget limits, starting capital and repeatable personal/Sect Spirit Stone supply, pricing, drop rates, investment ROI, profession yields, long-term inflation/scale, individual behavioral bias weights and three-mode percentages. **Not deferrable for the first runnable slice:** inability to run a core production action, negative stock, double spending, ambiguous ownership, zero affordable starting actions or a UI that shows a different amount than canonical storage. If a needed starting resource is absent, first verify existing true sources/initial state, then present a small consistent starter-economy remedy for separate approval; never silently mint free resources.

**Delivery order:** The single controlling first-playable integration plan is `docs/OPENING_SLICE_EXECUTION_AND_ACCEPTANCE_PLAN.md`; operational policy integration follows only after real producer/recruitment/UI/warehouse flows are visible. No new gameplay phase opened here; DV2-03 remains ACTIVE, EXP and 29 Body-gate recipes unaffected.

## D04 — SECT & ORGANIZATION — OWNER LOCKED 2026-12-03

TOTAL GAMEPLAY DEPTH DESIGN / existing G05–G07 / ONE GAME / WEB ONLY / PR72. Owner decisions, design only.

| ID | Owner decision |
|---|---|
| 46C | Ngoại Môn, Nội Môn, Chân Truyền và các thân phận đặc biệt theo điều kiện. |
| 47B | Tách chức vụ khỏi thân phận, bổ nhiệm theo năng lực. |
| 48C | Kết hợp cảnh giới, cống hiến, thành tựu và năng lực chuyên môn. |
| 49C | AI đề xuất danh sách, Tông chủ duyệt từng người hoặc theo lô. |
| 50C | Có các loại tổ chức chuẩn, mở khóa theo quy mô và cho phép tùy chỉnh trong giới hạn. |
| 51C | Dựa trên năng lực phù hợp chức vụ, kinh nghiệm và điều kiện bổ nhiệm. |
| 52C | Chức vụ chịu trách nhiệm quản lý nhân lực, nhiệm vụ, ngân sách và hiệu suất của bộ phận. |
| 53C | Có nhiệm vụ quản lý thực tế; thời gian còn lại được thực hiện công việc khác theo luật một công việc chính. |
| 54C | Phụ thuộc năng lực quản trị, nơi ở, lãnh địa và khả năng duy trì Tông Môn. |
| 55C | Tông chủ đặt nhu cầu nhân lực và danh sách ưu tiên; AI đề xuất hoặc tự phân công theo quyền được cấp. |
| 56C | Tông chủ điều chỉnh theo chiến lược, nhu cầu và tình trạng Tông Môn. |
| 57C | Nhận từ hoàn thành nhiệm vụ, sản xuất, chiến đấu và đóng góp thực tế có xác nhận. |
| 58C | Khác biệt về bổng lộc, quyền tiếp cận tài nguyên, công pháp và dịch vụ. |
| 59C | Chuyển sang nghề hoặc nhiệm vụ phù hợp, có đường bồi dưỡng dài hạn. |
| 60C | Cho phép đội cố định, đội linh hoạt và săn đơn; tuân thủ giới hạn Combat V2. |
| 61C | Có hạn mức và ưu tiên sử dụng nhưng vẫn dùng một Kho và hệ kinh tế thống nhất. |
| 62C | Dựa trên thành tích, vi phạm thực tế, chính sách và có cảnh báo trước hậu quả lớn. |
| 63C | Kết hợp Chiêu Hiền, tuyển thường, danh tiếng và cơ duyên theo cơ chế đã có. |
| 64C | Mở phân tông hoặc khu quản lý khi đủ điều kiện, vẫn thuộc cùng Tông Môn và Save. |
| 65C | Có tổng quan nhân lực, sơ đồ tổ chức, bộ lọc và thao tác hàng loạt; chọn từng đệ tử khi cần. |

Cross-system reconciliation:
- Identity/status, appointed office, profession, current job and party membership are distinct. Promotion approval is not automatic appointment; exact eligibility and office powers remain open. Preserve existing Great Hall milestone direction (building tree); no additional office tiers or direct global combat buffs implied.
- The historical 70/30 labor ratio is illustrative only; owner policy governs allocation. Capacity depends on administration, accommodation, territory and sustainability; no new numeric cap approved. Preserve long-term scalable roster target and existing active PvE cap (30 hunters/world, up to six per party per M01); historical five-person standard is not a new cap. Branch sects are organizational subdivisions, not separate saves or duplicate actors.
- Managers perform actual administrative tasks under D01 one-main-job, arrival and elapsed-time rules. An office is not permission to execute parallel work actions or generate free efficiency. D02 safety, authorized autonomy and interruption rules remain. D03 explicit Sect Master authorization for each Tu Vi breakthrough and manual allocation of foundation-improvement resources cannot be delegated through an office or bulk workforce policy.
- Budgets, reserves and departmental allocation are claims/limits within the existing economy, not independent currency/warehouse authorities. Preserve Sect-owned equipment. Contribution requires actual completed eligible events and non-duplicating attribution; no points for walking or merely receiving orders. Exact points, wage tiers, promotion conditions, approval scopes, punishment/consequence thresholds, organizational capacity and delegation rules remain open for D06–D09/D16.
- Earlier immediate item deposit/no loot bag descriptions in sections 6–7 are historical where conflicting with M09 53C and D01; temporary cargo is unavailable for spending until authorized delivery. Existing Injury=1 exclusion and expedition-only stamina supersede obsolete draft injury/stamina descriptions. D03 lifespan direction supersedes blanket no permanent death wording only for future lifespan design; no new death mechanic authorized.
- Preserve stable identities, one clock, one Warehouse, one Save, existing combat and art gates. No gameplay code, numeric balance, Save migration or new release activation in this design update.

Next D05 — MAP & LOGISTICS; consult P3_7_TIME_SPEED_COOLDOWN_SPEC.md D01, building tree, and M01–M13 canonical PvE design log before proposing spatial rules.

## D09 — ECONOMY SYSTEM — OWNER LOCKED 2026-12-03

TOTAL GAMEPLAY DEPTH DESIGN / G05–G07 / PR72 / ONE GAME / WEB ONLY. Design only.

| ID | Owner decision |
|---|---|
| 146C | Một hệ Linh Thạch thống nhất, vật phẩm quý và điểm cống hiến có công dụng riêng. |
| 147C | Tách tiền cá nhân và ngân khố; trang bị, chiến lợi phẩm vật chất thuộc Tông Môn theo luật hiện hành. |
| 148C | Thuế suất theo nhóm hoạt động, bộ phận và chính sách chung; cho phép ngoại lệ. |
| 149C | Chỉ đánh thuế khoản thu nhập thuộc diện chịu thuế, không đánh trùng khi chuyển tiền nội bộ. |
| 150C | Kết hợp tiền công theo nhiệm vụ hoặc thời gian làm việc thực tế với bổng lộc và thưởng thành tích. |
| 151C | Ghi nhận nợ lương hợp lệ, cảnh báo, điều chỉnh công việc và thanh toán khi có ngân sách. |
| 152C | Theo thân phận, chức vụ, công việc và chính sách Tông Môn. |
| 153C | Đệ tử tự sử dụng tiền cho đan dược, dịch vụ và nhu cầu hợp lệ theo ngân sách, mục tiêu và chính sách. |
| 154C | Trang bị thuộc Tông Môn, cấp phát và điều chuyển không thu tiền sở hữu từ đệ tử. |
| 155C | Tông chủ quy định giá, trợ cấp, chiết khấu hoặc miễn phí theo dịch vụ và đối tượng. |
| 156C | Có giá tham chiếu, biến động giới hạn theo cung cầu, vùng và sự kiện. |
| 157C | Có ngân sách, nhu cầu, tồn kho và chu kỳ giao dịch thực tế. |
| 158C | Tự động giao dịch theo tồn kho mục tiêu, giá giới hạn, danh sách bảo vệ và ngân sách. |
| 159C | Có thương nhân, đơn hàng và tuyến giao dịch với thời gian, chi phí vận chuyển thực tế. |
| 160C | Dành cho bảo vật, vật phẩm hiếm và nội dung phù hợp; có điều kiện giao dịch và thanh toán. |
| 161C | Ưu tiên hàng thiết yếu, đặt mua trong ngân sách hoặc điều chỉnh sản xuất; bảo toàn nguồn dự trữ. |
| 162C | Giữ Linh Mạch Khởi Nguyên và các công việc có nguồn thu thực, miễn vốn khởi động; giới hạn thu nhập rõ ràng. |
| 163C | Chỉ mở tín dụng ở giai đoạn phù hợp, có nguồn vốn đối ứng, nghĩa vụ trả và giới hạn rủi ro. |
| 164C | Dùng cho quyền tiếp cận, thăng cấp thân phận, đổi thưởng hoặc dịch vụ được cấp phép; không trở thành nguồn tiền vô hạn. |
| 165C | Có tổng quan thu chi, dự báo thiếu hụt, dòng tiền, công nợ và phân tích theo bộ phận; xem chi tiết khi cần. |

Cross-system reconciliation:
- Preserve EconomySystem and one Linh Thach denomination, one canonical Warehouse, one Save. Separate Sect treasury, personal balances, physical stock, earmarked budgets, Contribution and liabilities. Internal transfers (wages, taxes, service payments, subsidies) conserve aggregate currency; external source/sink requires an actual authorized event and exactly-once receipt. No negative available balance, phantom revenue, repeated payment or conversion of Contribution into unlimited currency.
- Preserve owner tax range 0–100%. D09 defines grouped policies and exceptions but does not approve default rates or precedence/rounding, taxable-income eligibility, or public activation of QA-only LT2/W2/T2. Pin applicable tax rule to eligible earned income and avoid duplicate taxation of transfers; arrears and delayed settlement retain receipt/provenance. Existing W2 floor shortfall must not be added again as separate wage for the same entitlement. Exact compensation schedule, salary overlaps, tax bases and policy precedence remain open.
- D02 autonomous purchases remain within budget/permission, actual stock and service capacity; D03 owner-only permanent foundation allocation and explicit Tu Vi breakthrough remain nondelegable. All equipment stays Sect-owned; no personal purchase/title transfer or allocation fee. M09 physical loot remains Sect property in temporary cargo until valid delivery. Preserve protected materials and reserve locks; no unauthorized trade of candidate/zero-price archive items.
- D05–D08 physical logistics, order reserves, stage consumption, actual receipt and time-based production apply to purchases and sales. NPC offers must have real counterparty budget/stock/demand and limits; no fake sales or guaranteed buyers. Bounded reference-price changes, auction eligibility/fees, contract delivery and cancellation rules require content-specific design. Existing permitted market prices/caps are unchanged until balanced and approved.
- Preserve existing ECO-01 Linh Mach Khoi Nguyen source-backed rescue route (historical 60 scheduler ticks, 1000 LT gross, one paying completion per Sect/1440 ticks, wage paid from proceeds), not a login gift, per-worker multiplier, or full long-term financing guarantee. D01 arrival and actual work apply to future integration; no duplicate offline claim. Additional zero-capital work must be independently sourced and bounded, not unfunded money. GP-ECO-R12 previous QA is historical, not current HEAD acceptance; public LT2/W2/T2 and unauthored content remain gated.
- Credit requires actual funded lender, distinct debt liability, limits, eligibility, maturity and repayment/default policy; not an unconditional currency faucet. No credit activation approved. Cống hiến rewards require real authorized events and available goods/service capacity; no points merely for travel/waiting or repeat claim.
- Exact wages/prices, market demand curves, cashflow stress, taxable categories, lending limits, contribution exchange terms and 30-realm economy balance remain OPEN. Reports must distinguish partial from full ledger and forecasts from posted receipts. No gameplay, Save, balance or asset changes authorized.

Next D10 CULTIVATION TECHNIQUES & INHERITANCE. Preserve existing TECHNIQUE_V2_SPEC.md, Combat V2, school/branch/skill IDs, archive and personal mastery authorities; no duplicate system.

## D16.6 — Quantitative reference scenarios and financing constraints (2026-12-03)

Design-only arithmetic using existing sources, not final owner balance. Preserve 285 decisions and 30x10 requirement curve. No rates are activated or changed.

### Reference starter/Phàm Nhân scenarios
- Natural baseline 1000/min, 1440 min/day: 10M /1.44M = 6.9444 simulation days to fill first realm total, excluding waiting, breakthrough, all additional modifiers. Natural plus continuous Chuyên Tu x2 = 3.4722 days. At Tư Chất 100 (example, not a typical recruit), Chuyên Tu x2 gives 2500/min and 2.7778 days, ignoring Tâm Tính/other bonuses. These are source-specific mathematical scenarios, not guaranteed play times. Worker cannot simultaneously Chuyên Tu and produce; passive base remains once.
- Rèn Thân Lv1 1500 base Body EXP per paid active minute, 1 LT/min. At Căn Cốt=0 and no other source, first 10M Body XP needs ceil(10000000/1500)=6667 paid minutes =6667 LT (before gates; last minute overflow policy retained), 4.63 simulation days if continuous. At Căn Cốt 100 (example) rate=1800/min, ceil=5556 paid minutes/LT. One founder treasury 500 cannot finance even the first realm continuously. ECO01 60-tick work +1440 post-settlement cooldown has a 1500-tick completion spacing before travel, not infinite 1000/day. From 500, seven 998-net receipts give 7486 if no other expenses; single-founder must allocate sequential time and actual eligibility, not train while earning vein. Gate costs separate.
- Current MedicineCatalogueV2 version4 Tu Vi/Body Q1 r1 fixed potency 1166, Q1 r2 1234, quality factors 1/1.25/1.55/2; current satiety cost 50 for Tu Vi/Body, 0 heal/break (future new medicine effect costs must be explicit under D11). At shared 1M/day, theoretical max 20,000 such pills total across both families/day, NOT a supply guarantee. No Căn Cốt/Tư Chất multiplication on fixed XP. Historical potency versions unchanged.
- Explicit grade Q1 r1 Tu Vi batch at profession level 0: 36 pills in base 3 minutes; BOM 2 Thanh Linh Thảo +1 Linh Cốc +2 Thanh Thiết +1 Linh Mộc, before optional bulk-mode scaling. To fill 10M by these pills alone (ignoring ambient gain) ceil(10M/1166)=8577 pills, ceil(8577/36)=239 batches, 8604 produced, 717 base active alchemy minutes. Total inputs 478 herbs, 239 grain, 478 ore, 239 wood. Existing raw standard crop base 3 herbs/12 ticks cost4 and 5 grain/10 ticks cost3 implies ceil(478/3)=160 herb plots and ceil(239/5)=48 grain plots, base planting fees 784 LT. This excludes wage, transport, reserve, downtime, crop/worker modifiers, learned recipe and future seed stock. Old SXV55 bulk mode cannot be mixed into this normal-input scenario; future D08 growth phase splits require new timing budget. This demonstrates source pressure and why one-step alchemy-only time is not actual game pace.
- Whole Body 29-gate materials at existing market BASE price = 29603010 LT for one disciple, computed from 562 main/143 aux and three seals (see Body spec D16.3). Actual quote, quota, money source and travel differ; not total play cost. A/B alternate PvE earns materials; C-H market availability is conditional and not an authored natural source. No extra universal market price or credit.

### Model to close each band
For a given disciple and simulated day, budget one main job across active work, study, travel, rest, cultivation and expeditions. Natural Tu Vi = sum eligible minutes * canonical natural modifier with Chuyên Tu only in that state. Add actual direct kill allocation, actual essence absorbed, fixed pills used under shared saturation, and authored fixed events separately. Body = sum one verified active natural Body source per minute + fixed eligible injections, no ordinary passive or generic kill award. Gate loss and waiting explicit. Each consumed unit must come from opening available stock + actual delivered production/bought goods minus other uses and protected reserves; no spendable cargo. Calculate treasury opening + external income - external spending + internal transfers, with combined Sect/personal balance conserving internal transfers. Use actual opportunity cost of workers and capacities, not 24h per every job.

D16.6 first source-backed arithmetic completed; optimized/invested actual 30-realm playthrough inputs, source rates for direct/essence, full life-state costs, all recipe yields, stage prices and offline eligibility/cap remain OPEN. Preserve all frozen requirements; no invented progression speed target. Actual player-facing balance requires authored content, measured throughput and approval. No gameplay/Save/activation.



## D16 — TOTAL PROGRESSION & XP BALANCE — financing and capacity scenarios (2026-12-03)

See [existing design data](design/PVE_BAL01_119_RECIPES_CANDIDATE_20261110.json), d16_progression_balance.supply_finance. 90 source budgets tied to actual eight grade-mode BOMs and 111 candidate BOMs, one daily heal/Tu Vi/Body batch, expected gate pill reserve rather than automatic daily breakthrough, one kit/7 days reference, whole exact Body reserve amortized over estimated days. 72 growth pills/day use 3600 of shared 1M satiety. One 480-min reference supporting worker suffices for known aggregate work in all ordinary and optimized rows, 15 invested rows need two; actual per-role staffing/availability, field, travel, learning, retries, gate trials, and workshop throughput not proven. No credit for target hunter loot in support workload; only subtract actual delivered units. R27–29 invested cases need second Hỗn Độn Tủy Hoa node or adjusted order. Existing known base prices are replacement value sensitivity, not all goods buyable or real expenditure; 51 IDs lack approved prices, Linh Tủy source throughput unmodeled. Example r29 ordinary: known material equivalent 2,156,860 LT/day excluding unknown IDs, +60 LT/day base training service; gate inputs alone 15,450,000 LT at base prices. Training catalyst included in material value (125,000/day at base); don't double count. Existing ECO01 and 0–100% tax don't finance arbitrary high-tier expenses. Preserve one funded ledger, no speculative trading revenue, no automatic upgrade currency. Need actual income/price/worksite authority before claiming economy closed. All new rates candidate. No gameplay.
