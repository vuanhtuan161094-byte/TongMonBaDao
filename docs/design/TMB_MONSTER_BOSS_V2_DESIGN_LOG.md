# TMB — MONSTER & BOSS V2 DESIGN LOG
Date: 2026-12-02 (Asia/Bangkok). Scope: DESIGN ONLY; no gameplay, data registry, assets, save, or runtime changes.
Baseline reviewed: c171ea13eb22d8efb3de881aa5543368c97a386a.
Authority: explicit owner decisions below supersede conflicting map topology proposals; other canonical combat, equipment, economy, cultivation and save rules remain unchanged.

> **Active read route 07/12/2026:** PVE:M01–M08 + latest M09–M13 and D13 are scoped owner choices. M09 OPEN is historical; D16.5 numerical/source candidates are not automatic activation. PVE:M IDs differ from SKILL:M IDs. Before loot proposals read [D16/R24](D16_R24_ECONOMY_FINAL_LOCK_20261203.json) status/precedence/decisions/affected rows and [CI279 economy correction](../qa/pve_closure_20261207/README.md). R2 empty ordinary drops not demonstrated deficit; 35%/5% suggestions withdrawn. Actual state only in [CURRENT_CHECKPOINT](../../CURRENT_CHECKPOINT.md#tmb-current-status).

## M01 — WORLD ARCHITECTURE — OWNER LOCKED 2026-12-02
| ID | Decision |
|---|---|
| 01C | 30 primary hunting maps aligned to 30 realm indices; not 300 maps; optional secret realms and events are separate. |
| 02B | 20 hunting camps per map, grouped into 10 ecological zones (two camps per zone): 300 zones and 600 camps in target content. |
| 03C | Recommended power, no hard realm gate for ordinary hunting; allow higher-realm hunting and returning to lower regions. |
| 04B | Camps have distinct ecological and material/strategic specialties. Species may inhabit multiple appropriate camps. |
| 05C | Both open-field bosses and dedicated boss territories within PvE world. |
Owner addition: "CÓ THỂ BỔ SUNG THÊM THIẾT KẾ SAO CHO LOGIC VÀ THÚ VỊ."
Preserve continuous hunting, individual respawn, per-kill loot, party max 6, current active-world budget 30 hunters / 40 active monsters / 200 spawn slots (not target total). Preserve five difficulties per map and possibility of boss appearances at all five; numeric pilot rates are not locked. Old 10-cluster design reconciled as 10 ecological zones, not ten camps. Do not assume current P0 region IDs map to R01-R03 without validation. No hard gates for ordinary region entry; cross-world access/secret-realm conditions remain open. No river/bridge barriers required by this decision.
Sources: WEAPON_EQUIPMENT_V2_REALM_MAP_SET_MATRIX.md, DISCIPLE_V2_DESIGN_LEDGER.md, DV2_02_PVE_FIVE_LEVEL_RESOURCE_LOADOUT_CONTRACT.md, design/TMB_NUMERIC_SYSTEMS_MASTER_V1_20261105.md.

## M01 extensions — PROPOSED, not owner-locked
- Map ecology has a primary local biome, overlapping frontier species, and distinct supply specialties; not 600 unique species.
- Optional ecological events (pack migration, elite signs, boss territory pressure) must not interrupt ordinary farm or generate free rewards.
- Keep low-tier camps useful via materials required by real recipes, not unrestricted high-tier XP.
- World overview should expose camp target, live risk, supply role and boss warning. Exact travel, spawn, loot and AI rules deferred to M03-M11.

## M02 — MONSTER ECOLOGY — OWNER LOCKED 2026-12-02
Catalogue godot/data/combat/monster_species_catalogue_200_v1.json is AUTHORED_DATABASE_NOT_ACTIVATED: 200 records (134 normal/39 elite/27 boss), 7 legacy; 32 map references (3 existing, 29 proposed), 90 proposed materials/recipes. No automatic activation, ID replacement or art assignment. Actual MonsterCatalogueV2 has 7 entries, Hac Lang is normal, Huyet Lang Dau Dan elite, Hac Lang Vuong boss.
CombatContextEffectsV2 allows exactly six primary race IDs: yeu_thu, linh_thu, yeu_thuc, quy_toc, ma_toc, nhan_toc; one exclusive normal/elite/boss tier. Lore subraces, species families, elements, habitats and tactical roles are separate axes, not new combat race modifiers. Shared combat primitives only.
| ID | Owner decision |
|---|---|
| 06B | 60 base monster families; variants, species, tiers and live instances are distinct concepts. |
| 07C | Six canonical primary combat races, with expanded lore branches. |
| 08B | Meaningful evolution, mutations and tier distinctions in appearance and gameplay, not just recolors; no mandatory 60x30 variants. |
| 09B | Distribution by ecology, realm and camp specialty. |
| 10B | Twelve tactical roles: fighter, guardian, berserker, assassin, ranged attacker, caster, controller, poison/DoT, healer, support, summoner, pack leader. |

Owner-approved ecological event types: beast migration; spiritual-energy convergence and mutation; beast-king emergence; ancient-site awakening; territorial conflict. Exact schedules, odds, effects and numerical balance remain OPEN. Event types do not grant unapproved new reward sources or require a full food-chain simulation.
Provisional only: race family quotas 20/12/6/8/8/6, 65/25/10 composition illustration, exact lineage names, maximum secondary roles and puppet race mapping. Do not conflate approval of the ecology structure with approval of these parameters.
Candidate examples only: Truc Thu (forager), Thanh Lang (pack), Hac Lang (normal legacy), Nham Giap Thu (elite), U Hon (normal), Huyet Lang Dau Dan (elite), Hac Lang Vuong (boss). Reconcile current registry before changing anything.
Future: M03 realm/difficulty, M04 spawn, M05 stats, M06 AI/skills, M07 elite, M08 boss, M09 loot, M10 EXP/economy, M11 management, M12 art/UI. No numeric balance, proposed item/recipe ID, map count implementation or new race effects authorized by this log.

## M03 — REALM & DIFFICULTY — OWNER LOCKED 2026-12-02
Reference: REALM_LADDER_V2_SPEC.md, DV2_02_PVE_FIVE_LEVEL_RESOURCE_LOADOUT_CONTRACT.md, design/TMB_NUMERIC_SYSTEMS_MASTER_V1_20261105.md, P3_7_LONG_TERM_SECT_ECONOMY_HUNTING_SPEC.md.
Locked: 30 realms x 10 floors; separate Tu Vi and Luyen The; 30 primary map bands / 10 ecological zones / 20 camps each; ordinary hunting soft access; five selectable difficulties per map, all allow ordinary/elite/boss; no player-stat-based monster scaling.
| ID | Owner decision |
|---|---|
| 11B | Authored species/habitat realm and floor bands; actual realm fixed per spawned life, independent of hunter level. |
| 12C | Difficulty affects stats, density, roster composition and reward opportunities, not indiscriminate multiplication of all rewards. |
| 13B | Overlevel hunting permitted with actual combat risk, reaffirms M01 03C. |
| 14B | Reduce eligible kill XP against weak monsters, retain characteristic material drop tables. Passive cultivation is unaffected; no new direct Tu Vi/Luyen The XP authorization; M10 decides eligibility and exact curve. |
Owner-approved extensions: difficulty selected separately per map; cannot change mid-combat; switching cannot reset Boss; threat assessment uses actual strength; independent Boss appearance schedule. All five difficulties can spawn bosses. Historical group encounter odds and guaranteed difficulty-5 boss must not be transplanted into independent respawn. Character core G(r,f)=1.65^(r-1)*1.03^(f-1) is not approval of monster base stats. Exact coefficients, switch boundary outside battle, cross-world route conditions, danger thresholds and party XP allocation remain OPEN.

## M04 — POPULATION & SPAWN — OWNER LOCKED 2026-12-02
Source audit at 3f93d29d8a48c166571c06efa0e62a0469b078c7: PveMultiCampPopulationV1 (20 camps, 10–20 slots/camp registry support; legacy bridge graph not new art authority); PveOpenWorldTopologyV1 (10 slots default, 15 for tmb_open_field_r6 = 300 configured positions if that navigation is used); PveDistributedWorldV1 (30 hunters/40 active monsters, requested camps based on hunter location and destination, equal budget per requested camp, dormant actors preserve HP/generation, current dormant validator accepts only normal species; fixed aggro 2.5); HuntingPveRunV2 (default world respawn 30 simulation seconds); MapBattleV2 (MAX_DISCIPLES=30, MAX_MONSTERS=40, MAX_SUMMON_ACTORS=6 separate); runtime source evidence only, no Godot execution or proof which navigation currently active. Correction to M01 historical 200-position baseline: 200 default vs 300 R6-specific layout; neither equals live actors nor authorizes cap increase.
| ID | Owner decision |
|---|---|
| 15B | Density by area, species, body size and behavior; difficulty may affect authored density; allocation of existing ready lives under active budget, no hunter-count minting. |
| 16B | Independent respawn per species/tier; Boss schedule independent (M08); exact timers and bounded variance OPEN. |
| 17B | Local territorial patrol; explicit migration/roaming exceptions under M02, bounded pursuit. |
| 18B | Soft role-aware target allocation; coordinated party focus and legitimate multi-party boss combat, no rigid exclusive reservations. |
| 19C | Species-specific reactions (passive, skittish, territorial, aggressive, pack, ambush); actual AI details M06/M11. |
Owner-approved supplementary principles: S01 safe empty spawn position; S02 preserve engaged lives; S03 persist actor state, life identity and respawn; S04 active budget for elite/boss under existing cap; S05 coordinate overcrowded camps according to assignment rights; S06 bounded ecology events. Camera and visibility never reroll lives or rewards. No unapproved offline kill simulation. Keep existing exactly-once settlement and no cap increase. Illustrative density and timer ranges, aggro thresholds, quota/reservation sizes and allocation formula remain provisional, not owner-locked.

## M05 — MONSTER STATS — OWNER LOCKED 2026-12-02
Source audit at 76ad5e5f2274452862d69fda2920e78ea12b85fa: COMBAT_STATS_V2_SPEC.md; DV2_REALM_BODY_COMBAT_CURVES_V1_PROPOSAL.md; godot/src/simulation/combat/monster_catalogue_v2.gd; combat_stats_v2.gd.
Canonical character growth G(r,f)=1.65^(r-1)*1.03^(f-1); 16 primary stats and 10 resistance keys; ordinary defense multiplier K/(K+DEF_eff), K=2*current attacker ATK; no parallel monster combat engine or generic accuracy/dodge in canonical V2. Existing monster pilot uses bases 190/23/19 (HP/ATK/DEF) times G, per-species factors and exclusive tier factors (normal 1/1/1, elite 1.35/1.10/1.10, boss 2.50/1.30/1.18), then difficulty factors in encounter path. The values are implemented pilot, not owner-locked full-world balance. Current catalogue actor inherits default V2 secondary stats/resistances; species-specific authored secondary stats not demonstrated by this path. 200-record candidate catalogue remains inactive. No change to character growth or damage formula.
| ID | Owner decision |
|---|---|
| 20B | Shared growth formula plus authored base, species, tier and difficulty factors; numerical factors OPEN. |
| 21B | Canonical Combat Stats V2 with 16 primary and 10 resistance channels. |
| 22B | Authored resistances by race, element and species; no automatic race-wide immunity. |
| 23B | Meaningful tactical weaknesses and counterplay using existing combat channels first. |
Owner-approved ST01 shared Combat V2; ST02 no duplicate scaling; ST03 speed not automatically scaled by realm; ST04 meaningful strengths/weaknesses; ST05 balance with actual combat data; ST06 no blanket immunity; ST07 no unauthorized new stats. Pilot factor tables, TTK estimates, resistance ranges, role profiles and exact vulnerabilities remain provisional. No generic accuracy/dodge change authorized.

## M06 — MONSTER AI & SKILLS — OWNER LOCKED 2026-12-02
Source audit at 673c107710e61307a3cdb0290c4ac06c0b35bf2a: COMBAT_SKILLS_V2_SPEC.md; monster_catalogue_v2.gd (behavior_id metadata, behavior_ready=false on actor creation); map_battle_v2.gd (nearest-target, patrol, aggro, basic action, generic elite/boss telegraphed AoE, V63 custom boss hooks); design/TMB_COMBAT_R8_CINEMATIC_PACING_20261202.md. Latest R8.1 document says fixed realtime PvE action pace factor 1.5, no x2/x3 speed control, no canonical skill table changes; legacy adapters require verification, not a claim of universal implementation. Use shared cast/status/projectile/damage primitives, no second combat engine. Existing 200 candidate skills not automatically activated.
| ID | Owner decision |
|---|---|
| 24B | Skill count and kit by tier, role and species; shared primitives, not mandatory disciple loadout. |
| 25B | Role- and behavior-based AI with deterministic valid action/target priorities. |
| 26B | Bounded coordination for pack and suitable organized species. |
| 27B | Retreat and calling allies depend on species and situation; distinguish existing allies from summons. |
Owner-approved AI01 state/priority AI; AI02 synchronized cast/hit/VFX; AI03 correct geometry/targets; AI04 bounded pack and summons; AI05 no fake rewards; AI06 saved state and camera-independent behavior; AI07 current R8.1 fixed action pace; AI08 counterplay to dangerous skills. Proposed skill counts, named kits, numerical timings and individual geometry consumers remain OPEN. No second combat engine.

## M07 — ELITE SYSTEM — OWNER LOCKED 2026-12-02
Source audit at c191be01a5d54114bb42c7e099694183d971548b: MonsterCatalogueV2 has two pilot elite entries (Nham Giap Thu and Huyet Lang Dau Dan), behavior_ready=false, loot_ready=false in this actor creation path. Candidate monster_species_catalogue_200_v1.json has 39 elite records, sampled records repeat enrage at 45% HP, respawn 45s and common reward templates; these are inactive/unapproved, not a final ecology. PveDistributedWorldV1 dormant validator currently accepts normal tier only. DV2_02_PVE_FIVE_LEVEL_RESOURCE_LOADOUT_CONTRACT.md has old group encounter elite percentages (6%,14% levels 1–2; guarantees at higher levels), not persistent spawn rates. DISCIPLE_V2_DESIGN_LEDGER.md locks five matching Di Linh Can Ban Nguyen resources and primary sources from matching elite/boss/secret-realm content. PVE_BAL01_ECONOMY_COMBAT_MASTER_20261110.md states new elite/boss reward balance and source-consumer mappings open. Preserve six races, three exclusive combat tiers and M01–M06. No separate elite tier stacking with boss bonus.
| ID | Owner decision |
|---|---|
| 28C | Both authored endemic elite species and meaningful exceptional variants of ordinary species. |
| 29B | Stats, signature skills and species/role-appropriate traits, with counterplay. |
| 30C | Appropriate ordinary materials plus distinct authored elite reward tables; keep matching Ban Nguyen source rules. |
| 31C | Bounded appearance probability, cooldown and density; stable life identity, all five difficulties possible. |
Owner-approved E01 endemic/variant elites; E02 species-appropriate traits; E03 readable art and warnings; E04 density and persistent timing; E05 real source-consumer loot and exact-once settlement; E06 optional encounters and uninterrupted ordinary farm; E07 no duplicate scaling or universal enrage; E08 shared Combat V2 and M04–M06. Exact trait roster, count, appearance rates, reward odds and examples remain OPEN.

## M08 — BOSS SYSTEM — OWNER LOCKED 2026-12-02
Source audit at 901344195621b7aed2df8a2608c6a2a15fca866b: V63 human/immortal/divine combat catalogues each contain 3 boss definitions (9 total); immortal/divine examples candidate_only; human phases 70/35%, immortal 72/36%, divine 70/35%. V63HumanSkillCombatSystem has install_boss_spawn, custom AI, observe_boss_damage and break/counter state; V63BossReadModel is preview-only, not spawn/reward authority. MonsterCatalogueV2 pilot has one base boss Hac Lang Vuong; 200-record candidate catalogue includes 27 boss entries; these counts overlap by origin/identity and must not be summed as playable bosses. Existing V63 mappings can reuse unrelated species as origins; audit migration and art identity, do not treat placeholder mapping as lore. Persistent distributed-world dormant validator remains normal-only. No Godot runtime verification here. References: WEAPON_EQUIPMENT_V2_REALM_MAP_SET_MATRIX.md, DV2_02_PVE_FIVE_LEVEL_RESOURCE_LOADOUT_CONTRACT.md, COMBAT_STATS_V2_SPEC.md, M01–M07.
| ID | Owner decision |
|---|---|
| 32C | Thu Linh–Dai Yeu–Yeu Vuong encounter subtypes within exclusive boss tier. |
| 33D | Authored per-boss combination of schedule, bounded chance, summon and ecology eligibility. |
| 34C | Solo, one party or multiple parties as appropriate; recommended strength not arbitrary headcount gates, existing caps. |
| 35C | One to three phases by boss, persistent once-per-life trigger semantics. |
| 36B | Distinct mechanics with readable counterplay, shared Combat V2. |
| 37C | Map markers, sect event notifications and boss record. |
| 38C | Gradual out-of-combat regeneration; preserve HP, phases and timers. |
| 39B | Special bosses may retreat under authored readable conditions; no kill rewards for escape. |
| 40C | Guaranteed eligible baseline and separate rare roll; one settlement per life, no duplicate party loot. |
Owner-approved B01 independent boss life; B02 persist schedule/HP/phase/cooldown; B03 no forced boss for baseline progression; B04 coordinated parties within existing Combat V2 caps; B05 readable counterplay; B06 prevent reward multiplication; B07 real loot consumers; B08 reuse V6.3 boss system. Exact schedules, counts, phases, coefficients, summon conditions, heal rates, loot and art remain OPEN.

## M09 — LOOT & ITEM SOURCES — OPEN
Source audit at b9a06c7f6dc316a9c083ab6e77b30c1594f8f7c4: PvePerKillRewardV1 defines 3 normal species loot tables: truc_thu linh_moc 25%, thanh_linh_thao 5%; thanh_lang tinh_lang_bi 35%, yeu_dan 3%; hac_lang tinh_lang_bi 30%, yeu_dan 8%; each amount 1 and independent seeded rolls, NO_DROP valid. Commit validates authoritative HP0 journal, slot/generation and real ResourceRegistry IDs, single Warehouse, exact-once receipt; separate legacy encounter clear payout must not stack. Current direct kill XP conflict with earlier disciple ledger is deferred to M10, not silently changed. Historical design snapshots: TMB_DESIGN_COMPLETION_MASTER_20261118.md reports 630 material design slots, 270 proposed source routes, 11/630 registered in that design crosswalk, 119 recipe IDs / 476 pill IDs / 8 recipe bodies; 111 recipe families and 444 quality variants incomplete at snapshot, not fresh runtime counts. PVE_BAL01_20261110 reports 159 manual IDs / 150 archive entries without approved drop profiles at that snapshot. EQUIPMENT_SETS_V2_SPEC.md and WEAPON_EQUIPMENT_V2_REALM_MAP_SET_MATRIX.md retain 30 realm gear tiers, 12 quality grades, 10 ordinary slots, 24 set lineages (18 combat +6 work, four pieces each, cumulative 2/3/4, no automatic skill), all sect owned; no blanket boss-only baseline source. DISCIPLE_V2_DESIGN_LEDGER.md locks five matching Ban Nguyen resources primarily from matching elite/boss/secret realms; exact item IDs and rates require audit. No new item IDs or loot activated.
| ID | Options | Proposed recommendation (OPEN) |
|---|---|---|
| 41 | A generic common loot / B ecology-linked useful materials | B; monster -> real material -> consumer, map specialty and realm, reuse lower-tier inputs where recipes authorize; not one new item per species. |
| 42 | A materials only / B gear only / C materials + equipment + blueprint/recipe | C; repeatable craft routes for baseline; targeted rare equipment/set/component drops, tier and quality pools separate, all sect owned, profession sources retained. |
| 43 | A boss-only transmissions / B all monsters drop all / C rarity and themed source distribution | C; approved manuals/fragments and learn requirements, ordinary sources for common transmissions, targeted elite/boss/secret realm for rare; no forced redundant re-farm of mastered transmissions. |
| 44 | A any monster drops any Ban Nguyen / B matching elite/boss/secret realm | B; reaffirm prior Linh Can lock, Lôi/Phong/Băng/Dương/U Minh matching, no generic random off-theme source. |
| 45 | A no protection from unlucky rolls / B escalating probability pity / C accumulate real materials/fragments and exchange in authorized recipes/routes | C; bounded selected deterministic alternatives, not new universal currency, no guarantee for all exclusive trophies; exchange consumes actual resources, preserves rare direct drops. |
Proposed supplements L01 single authoritative kill receipt and warehouse; L02 valid source-to-consumer graph, no phantom IDs; L03 preserve ordinary material table for overlevel per M03; L04 boss baseline reward guaranteed, normal/elite NO_DROP possible unless explicitly authored; L05 item tier/quality separate, no arbitrary inflation; L06 baseline nonboss alternate sources, preserve professions; L07 stable rolls and no camera/reload/difficulty reroll; L08 real loot discovery UI, no fabricated item availability; L09 bounded targeted exchange using existing legal resource/crafting paths, not universal pity or currency; L10 separate loot from XP/currency design M10. Exact 600 camp assignments, species tables, recipes, quantity/probability pools, exchange thresholds, item ID coverage, gear affix rules, per-hour yield and migration remain OPEN. No gameplay code authorized.

## M09–M13 — OWNER LOCKED 2026-12-02 (latest numbering)
The preceding M09 OPEN option table is historical and superseded by these explicit decisions; prior independent Linh Can, combat, equipment and save locks remain. M09 41B sect warehouse ownership; 42C direct drops and crafting; 43C common and species-specific materials; 44B normal materials and gear chance; 45C elite exclusive loot and higher rare chance; 46C boss gear/materials/blueprints/inheritance; 47C realm, monster level and source rarity determine quality eligibility; 48C protection only for essential progression items; 49C archive/inheritance/boss/opportunity skill sources; 50C breakthrough pills primarily crafted, special direct sources; 51C automatic recommendation with owner lock/allocation; 52C sell/salvage/store; 53C temporary loot bag, return when full; 54C one shared loot settlement, EXP by eligible contribution.
M10: 55B demand-driven species roster; 56C ecology/realm/material chain; 57C meaningful realm/environment/ability variants; 58C species and camp capacity respawn; 59C environment/event/lifecycle special spawns; 60B weather/day-night affects selected spawn eligibility.
M11: 61C area conditions/progression/actual strength (preserve ordinary soft access); 62B stronger hunting permitted; 63C retain materials, reduce eligible cultivation benefits against weaker prey; 64C old ecology and materials retain value; 65C stats/AI/skills/environment difficulty.
M12: 66C diversified production and trade; 67C craft/enhance/replace/recycle by realm; 68C trade policy per item group; 69C approved medicine/resource/combat costs; 70C lower materials retain recipes/new disciples/trade uses.
M13: 71C objective/distance/strength/efficiency targeting; 72C owner objectives and AI bounded optimization; 73C retreat by HP/risk/medicine/team; 74C return for full bag/shortage/injury/objective; 75C resume under owner automation limits; 76C independent ordinary farming and suitable cooperative targets.
No new direct cultivation XP authority is implied. Resolve legacy XP versus absorption conflict against canonical ledger before activation. No automatic 200-species activation. No runtime or numeric balance change in this commit.

## M09 — nguyên văn quyết định chủ dự án (G01)
| ID | Decision |
|---|---|
|41B|Toàn bộ thuộc Kho Tông Môn|
|42C|Kết hợp rớt trực tiếp và chế tạo|
|43C|Nguyên liệu chung kết hợp nguyên liệu đặc trưng|
|44B|Nguyên liệu và cơ hội trang bị|
|45C|Có cả vật phẩm riêng và tỷ lệ đồ hiếm cao hơn|
|46C|Kết hợp trang bị, nguyên liệu, bản vẽ và truyền thừa|
|47C|Theo cảnh giới, cấp quái và độ hiếm nguồn rớt|
|48C|Chỉ bảo hiểm vật phẩm thiết yếu cho tiến trình|
|49C|Tàng Kinh Các, truyền thừa, Boss và cơ duyên|
|50C|Chủ yếu luyện đan, nguồn đặc biệt có thể nhận trực tiếp|
|51C|Tự động đề xuất, tông chủ có quyền khóa và phân bổ|
|52C|Bán, phân giải hoặc giữ trong kho|
|53C|Túi chiến lợi phẩm tạm, đầy túi thì trở về|
|54C|Một chiến lợi phẩm chung, EXP theo đóng góp và luật hợp lệ|

One authoritative reward receipt per kill; idempotent delivery; temporary loot is not spendable stock; no duplicate reward for multi-team kills. Engineering invariants require runtime verification; exact thresholds, contribution eligibility, EXP authority, item IDs and drop rates remain unresolved. This section preserves the original Vietnamese wording; the M09–M13 owner lock above is authoritative.

## D13 — PvE, BOSS & EXPEDITION — OWNER LOCKED 2026-12-03

TOTAL GAMEPLAY DEPTH DESIGN / G05–G07 / PR72 / ONE GAME / WEB ONLY. Design only. D13 extends M01–M13 without changing their approved topology, identities or combat rules.

| ID | Owner decision |
|---|---|
| 226C | Có mục tiêu săn, khu vực, thời lượng và chính sách quay về do Tông chủ thiết lập. |
| 227C | Di chuyển thực tế giữa các bãi hợp lệ, cân nhắc khoảng cách, mật độ quái và hiệu suất. |
| 228C | Điều phối mềm theo sức chứa, mục tiêu, thực lực và tình trạng quá tải. |
| 229C | Mang vật tư theo nhiệm vụ, rủi ro, thời lượng, tải trọng và chính sách tiếp tế. |
| 230C | Theo thời gian viễn chinh, độ nguy hiểm, Luyện Thể và các thành phần tiêu hao được thiết kế hợp lệ. |
| 231C | AI dự trù hành trình trở về, chủ động rút lui trước khi không còn khả năng tiếp tục an toàn. |
| 232C | Túi chiến lợi phẩm tạm theo tải trọng và lô vật phẩm; giao nhận về Kho, có thể dùng hậu cần hỗ trợ. |
| 233C | Trở về hoặc chuyển giao vật lý cho hậu cần; không tạo kho từ xa. |
| 234C | Kết hợp Tinh Nguyên và một phần Tu Vi trực tiếp, với hai nguồn được cân bằng riêng và không tính trùng. |
| 235C | Theo đóng góp, tư cách tham gia và cơ chế thưởng hợp lệ; hỗ trợ và hồi phục cũng được ghi nhận. |
| 236C | Nhận từ thử thách, hoạt động và vật phẩm đã được định nghĩa; không cấp EXP vô điều kiện cho mọi kill. |
| 237C | Dùng kỹ năng, đan mang theo và điểm nghỉ hợp lệ; không mặc định hồi đầy sau mỗi trận. |
| 238C | Giữ cơ chế Bị Hạ và Injury hiện hành, kết thúc chuyến săn hoặc cứu viện theo luật; không tự tiếp tục PvE khi Injury=1. |
| 239C | Giữ M08: lịch xuất hiện, HP, pha, hồi phục, cooldown và định danh từng vòng đời độc lập. |
| 240C | AI đánh theo mục tiêu, vai trò và chính sách; có chuẩn bị, điều phối đội và phản ứng với cơ chế Boss. |
| 241C | Giữ trạng thái và hồi phục dần ngoài giao chiến theo luật riêng từng Boss. |
| 242C | Một lần quyết toán chiến lợi phẩm mỗi vòng đời Boss; phân bổ lợi ích cá nhân theo đóng góp hợp lệ. |
| 243C | Có điều kiện mở, mục tiêu, giới hạn và phần thưởng riêng; không bắt buộc toàn bộ bí cảnh cho tiến trình cơ bản. |
| 244C | Duy trì mô phỏng hợp lệ, cùng luật chiến đấu và quyết toán với khu vực đang xem; không cấp thưởng giả. |
| 245C | Hiển thị chuyến đi, mục tiêu, chiến đấu, vật tư tiêu hao, thu hoạch, lợi nhuận, thương tích và ETA trở về. |

Cross-system reconciliation:
- 234C resolves the explicitly deferred M09–M13 EXP conflict: natural Tu Vi (1000/base simulation minute, Chuyen Tu x2) remains one independent elapsed-time source; eligible actual kills may award a separately authored direct Tu Vi component; Tinh Nguyen is a separately authored material reward that grants its own fixed Tu Vi only on valid absorption. Direct award and essence potential must be separately budgeted, not the same reward credited twice. Default authored +X is fixed, not multiplied by ordinary cultivation-rate modifiers. Exact direct/essence shares, rates, rank-gap and contribution formulas, essence IDs/absorption eligibility remain OPEN. Do not infer a 50/50 split or adopt pilot rates automatically. D13 does not authorize a generic Body XP per kill; preserve Body V2 authored sources. M03/M11 weak-prey cultivation reduction applies through explicit approved reward rules, ordinary material utility retained.
- One authoritative life/kill settlement, one eligible contribution allocation and one physical loot manifest; contribution records account for meaningful damage/support/healing without duplicate party rewards or trivial healing farming. Distinguish kill receipt (personal authorized direct rewards and owned cargo) from delivery receipt (available stock), and essence-consumption receipt (fixed XP). No reward for escapes, summons tagged no_reward, fake offscreen wins or reloads. Source identities, item availability and gated pilot rates are not activated by design.
- D01–D12 real travel, one job, valid routes/entry, physical loadout/medicine/rest/haul/delivery, budget and ownership govern expedition. Preserve max six per party/30 active hunters per world, 30 maps/300 zones/600 camps as design target, five difficulty levels and ordinary soft access. Existing actor/monster/summon caps and fixed action pace remain; no player acceleration control or economy multiplier. Explicit handoff is a physical transfer, not remote spendable stock; no long-lived private loot inventory. Full bag triggers return or valid handoff, not auto-delete. Exact capacity, transport and return reserve open.
- Preserve Body V2 expedition-only budget 100/day, approximate 18h matched body endurance, 22h body-only and 24h ordinary supported cap. No ordinary work drain, no death from stamina alone; exact return-at-zero recovery, cost allocation and rescue rules remain open. Preserve Injury=1 PvE exclusion and existing defeat/recovery authority; no invented paid HP service, automatic post-fight full heal or new revival rules. D03 owner-only major Tu Vi breakthrough remains.
- Preserve M08 independent persistent named boss life, schedule/HP/phase/cooldown, gradual out-of-combat recovery, authored escape, one settlement, shared combat engine and counterplay. Named Boss world lifecycle is not complete merely from V6.3 actor/cast support; persistent registration, offscreen state, loot, schedules and numeric recovery remain OPEN. Secret realms use explicit eligibility, duration, objective, failure and reward; not universally mandatory.
- Viewed and background resolution must obey the same valid combat and reward rules, with stable actors, RNG/event identity and elapsed time. D13 244C is not permission to invent offline catch-up kill rewards when the closed-client policy is not designed; distinguish offscreen from offline. No gameplay, Save, balance, asset or release activation authorized.

Next D14 OPPORTUNITIES & WORLD EVENTS. Reuse Cơ Duyên luck contract, Trait V2, Destiny V2, ecology events, secret-realm and D01–D13 economic and time authorities.

## D16.5 — Source-backed PvE reward and world-content closure audit

2026-12-03. Source audit HEAD 92921348ae4f42812d0a7e5aca98fa2cbb2386d7. Design only. PvePerKillRewardV1 currently has six explicit independent drop rows across three species: Truc Thu linh_moc 25% and thanh_linh_thao 5%; Thanh Lang tinh_lang_bi 35% and yeu_dan 3%; Hac Lang tinh_lang_bi 30% and yeu_dan 8%, one unit per successful row. NO_DROP valid. These are actual pilot rates, not final M09/D13 balanced drop tables. Four remaining V2 species lack loot_ready: Nham Giap Thu, U Hon, Huyet Lang Dau Dan, Hac Lang Vuong. Preserve seven identities and 3 region definitions; 200-record/27 boss candidate catalogue not activated.

### Actual source conflicts and concrete settlement contract
- Existing continuous kill preview authenticates HP0 journal and slot/generation; pilot cultivation=75, Body=25 with 40% per living nearby same-party member (within 12 units). This multiplies total XP with party size and ignores actual support contribution; it does not implement D13 234C/235C/236C. Do not call legacy rewards final. Keep legacy receipts immutable. No generic Body per kill in final contract.
- Final D13 per-life design uses separately budgeted direct Tu Vi pool and physical essence loot. For one eligible defeated life define D (authored direct fixed XP pool, adjusted once by source rank/eligibility), E (authored potential fixed XP in actually obtained Tinh Nguyen units), and material/currency rewards as separately owned channels. D and E are not duplicate payments. Allocate D once among genuinely eligible contributors, using nonnegative meaningful contribution weights; for eligible set I, sum weights positive, share_i = D*w_i/sum(w), with deterministic integer residual if required. This is a proposed conservation formulation, not numeric balance or an approved exact contribution coefficient. Do not add 40% per extra member. Define eligibility and caps for effective damage, meaningful healing and prevented damage/control under actual combat receipts; no overheal, idle proximity, repetitive self-created damage farming, or summon no_reward. No EXP for escape; source-specific Body EXP only from separately authored eligible activity or fixed materials. Natural Tu Vi unchanged.
- Kill receipt identifies life, source, eligible actors, direct allocations and loot manifest. Physical loot carried by valid actor/party and transferred via actual logistics to canonical Warehouse; one delivery receipt, no extra XP. Absorption then consumes eligible registered essence stock through one authorized receipt; no reward on mere drop, viewing, lossless retry or delivery. Tinh Nguyen ID/value, extraction/consumption policy, rank-gap rules, contribution weights and source-specific D/E budgets OPEN; do not confuse Linh Tuy with Tinh Nguyen or reinterpret existing resource IDs. Keep reserve/manual permanent allocation D03 where applicable.
- Instanced hunting reward is not continuous P0: HuntingMapV2 sources three authored realm1 maps with different floors; Thanh Truc Lam rare Linh Tuy, historical four valid wins guarantee 1, Bach Thach Khe two Tu Van Thao/two Tinh Lang Bi base, Hac Phong Coc two Tinh Lang Bi/two Yeu Dan base. Preserve earned claim identity and actual outcome path; old map clear and continuous HP0 must not pay for the same combat. Linh Tuy also has paid NPC base 14 LT, stock and shared quota conditional. No new parallel reward path.
- Boss life and events: use M08 independent identity, real schedule/phase/HP/cooldown, authored recovery and bounded support. Existing nine V63 Boss definitions and 7-species origins are not nine independent spawnable persistent bosses. Each must resolve unique authored identity, territory, availability, movement, tactical counterplay, real reward budget and delivery; one settlement per life. Do not infer complete world implementation from standalone cast code or lore. Preserve current 30 hunters/6 per party caps, 1.5 action pace and D14 meaningful event checks. D14 NPC/faction/season effects need real consumer; no synthetic global multiplier.
- D16.5 source and reward ownership reconciliation recorded; missing Tinh Nguyen IDs and allocations, 4 species tables, 60-family ecology and named Boss world schedules, event catalogue and higher source routes remain OPEN. No gameplay or Save change.


## D16.5 — Concrete ecology, material and named-Boss candidate routing

2026-12-03. Design candidate only. References existing species IDs in monster_species_catalogue_200_v1.json, existing 119 recipe candidate file d16_content_bom, and V6.3 bosses. No runtime data changes. The 60-family target is a proposed anchor roster, not final biological families or art acceptance. Selection conserves seven legacy species; then covers each r3–29 ordinary material pair by a greedy set-cover over actual candidate drop rows; r2 adds two existing normal candidates; additional anchors preferentially broaden behavior and elite ecology. Distinct families versus variants still need taxonomic approval. A named Boss encounter is a separate identity from its origin species and is not another automatic spawn. 

| Realm | Candidate anchors (existing IDs) | Ordinary production route |
|---:|---|---|
| 1 | truc_thu, thanh_lang, hac_lang, nham_giap_thu, u_hon, huyet_lang_dau_dan, hac_lang_vuong | Existing r1 routes; r2 ordinary candidate source requires authored reward |
| 2 | thiet_boi_hung, bich_thuy_xa | Existing r1 routes; r2 ordinary candidate source requires authored reward |
| 3 | xich_diem_bao | tmb.monster.material.r03.essence / tmb.monster.material.r03.bone via xich_diem_bao |
| 4 | han_suong_ho, bich_nhan_toan_nghe | tmb.monster.material.r04.essence / tmb.monster.material.r04.bone via bich_nhan_toan_nghe |
| 5 | ho_yeu_mi_su, dang_hon_quy, bach_ho_tran_vuc | tmb.monster.material.r05.essence / tmb.monster.material.r05.bone via bach_ho_tran_vuc |
| 6 | cot_giap_ma_tuong, phu_van_thach_linh | tmb.monster.material.r06.essence / tmb.monster.material.r06.bone via cot_giap_ma_tuong |
| 7 | anh_duc_ma_sat, vo_dau_quy_tuong | tmb.monster.material.r07.essence / tmb.monster.material.r07.bone via anh_duc_ma_sat, vo_dau_quy_tuong |
| 8 | han_duc_yeu_nga, hac_lan_ngu_yeu | tmb.monster.material.r08.essence / tmb.monster.material.r08.bone via hac_lan_ngu_yeu |
| 9 | kim_vu_ung | tmb.monster.material.r09.essence / tmb.monster.material.r09.bone via kim_vu_ung |
| 10 | hac_lien_ma_nu, da_du_quy, bach_cot_cuu_anh | tmb.monster.material.r10.essence / tmb.monster.material.r10.bone via bach_cot_cuu_anh |
| 11 | u_minh_mieu, huyen_vu_tran_hai | linh_thu_cot_ngoc / tmb.monster.material.r11.bone via u_minh_mieu |
| 12 | liet_hoa_su, bang_phach_loc | tmb.monster.material.r12.essence / tmb.monster.material.r12.bone via liet_hoa_su |
| 13 | hac_vu_yeu_tuong | tmb.monster.material.r13.essence / tmb.monster.material.r13.bone via hac_vu_yeu_tuong |
| 14 | bach_cot_yeu_nhan | tmb.monster.material.r14.essence / tmb.monster.material.r14.bone via bach_cot_yeu_nhan |
| 15 | hac_giac_yeu_vien, quy_hoa_phap_su | tmb.monster.material.r15.essence / tmb.monster.material.r15.bone via hac_giac_yeu_vien, quy_hoa_phap_su |
| 16 | dia_nguc_ma_soai, hac_phong_cung_ky | tmb.monster.material.r16.essence / tmb.monster.material.r16.bone via dia_nguc_ma_soai |
| 17 | bich_lan_yeu_co, am_ha_quy_tuong, bang_phach_giao | tmb.monster.material.r17.essence / tmb.monster.material.r17.bone via bang_phach_giao |
| 18 | huyen_uyen_ma_quan | dai_la_kim_cot / tmb.monster.material.r18.bone via huyen_uyen_ma_quan |
| 19 | bat_tu_huyet_ma | tmb.monster.material.r19.essence / tmb.monster.material.r19.bone via bat_tu_huyet_ma |
| 20 | cuu_thien_phuong_hoang | tmb.monster.material.r20.essence / tmb.monster.material.r20.bone via cuu_thien_phuong_hoang |
| 21 | huyet_nguyet_quy_vuong, van_kiem_co_ve | tmb.monster.material.r21.essence / than_thu_cot via huyet_nguyet_quy_vuong |
| 22 | hac_nhat_ma_vuong, cuu_u_thi_hoang, hu_khong_thien_chu | tmb.monster.material.r22.essence / tmb.monster.material.r22.bone via hu_khong_thien_chu |
| 23 | hu_khong_linh_mieu, thai_duong_kim_o | tmb.monster.material.r23.essence / tmb.monster.material.r23.bone via hu_khong_linh_mieu |
| 24 | hon_don_hung_thu | tmb.monster.material.r24.essence / tmb.monster.material.r24.bone via hon_don_hung_thu |
| 25 | van_cot_huyet_ho, cuu_u_yeu_ton | tmb.monster.material.r25.essence / tmb.monster.material.r25.bone via cuu_u_yeu_ton |
| 26 | hu_khong_yeu_lien, cuu_u_huyet_hat | tmb.monster.material.r26.essence / tmb.monster.material.r26.bone via cuu_u_huyet_hat, hu_khong_yeu_lien |
| 27 | diet_gioi_ma_su, thai_co_co_hoang | tmb.monster.material.r27.essence / tmb.monster.material.r27.bone via diet_gioi_ma_su |
| 28 | hon_nguyen_lan_thu, hon_don_co_thu | tmb.monster.material.r28.essence / tmb.monster.material.r28.bone via hon_nguyen_lan_thu |
| 29 | vo_tuong_yeu_long, hon_don_yeu_thanh, hon_nguyen_ma_than | tmb.monster.material.r29.essence / tmb.monster.material.r29.bone via vo_tuong_yeu_long |
| 30 | No new family: use r29 lineage for ordinary source; named r30 bosses separately | tmb.monster.material.r29.essence / tmb.monster.material.r29.bone via vo_tuong_yeu_long |
 
Anchor count 60; 36 normal / 23 elite / 1 boss origin. All 200 historical candidates preserved, nonselected records are deferred variants/alternatives, NOT automatic extra families. r30 lacks ordinary species in catalogue; baseline supply deliberately uses r29 instead of forcing boss farming. Map identity hunt_rNN remains design-only; actual r1 regions retain separate IDs. For r2, material candidates r02 have no drop rows, so no claim of actual r2 source. Each selected species retains its candidate role/skill/drop metadata pending M06/M07 review; do not blindly copy pilot stats or XP. No new monster ID.

### Nine named-Boss candidate territories and material consumer routes

| Named Boss ID | Proposed territory | Lifecycle trigger candidate | Guaranteed material candidate | Rare material candidate | Fragment generation |
|---|---|---|---|---|---|
| tmb.boss.thiet_giap_son_vien | thanh_truc_lam | Territory patrol and scout report | thanh_thiet x1 | tinh_lang_bi x1 (chance OPEN) | human |
| tmb.boss.xich_viem_lang_vuong | bach_thach_khe | Ecological convergence / event warning | tinh_lang_bi x1 | yeu_dan x1 (chance OPEN) | human |
| tmb.boss.bach_doc_chu_hau | hac_phong_coc | Secret-realm opening / expedition objective | yeu_dan x1 | linh_tuy x1 (chance OPEN) | human |
| tmb.boss.loi_nguc_tien_tuong | hunt_r11 | Territory patrol and scout report | linh_thu_cot_ngoc x1 | tmb.monster.material.r11.bone x1 (chance OPEN) | immortal |
| tmb.boss.han_nguyet_ao_hau | hunt_r15 | Ecological convergence / event warning | tien_thu_chan_cot x1 | tmb.monster.material.r15.bone x1 (chance OPEN) | immortal |
| tmb.boss.u_minh_co_tien | hunt_r20 | Secret-realm opening / expedition objective | dai_la_kim_cot x1 | tmb.monster.material.r20.essence x1 (chance OPEN) | immortal |
| tmb.boss.cuu_tieu_kiep_long | hunt_r30 | Territory patrol and scout report | tmb.monster.material.r30.bone x1 | tmb.monster.material.r30.essence x1 (chance OPEN) | divine |
| tmb.boss.bat_diet_huyet_ma_ton | hunt_r30 | Ecological convergence / event warning | bat_diet_than_cot x1 | tmb.monster.material.r30.bone x1 (chance OPEN) | divine |
| tmb.boss.thai_so_phap_tac_de | hunt_r30 | Secret-realm opening / expedition objective | hon_don_tuy_hoa x1 | tmb.monster.material.r30.essence x1 (chance OPEN) | divine |

Territory choices are proposed, not runtime routes; all divine definitions retain authored r30 floor10. Boss material quantities x1 are conservative candidates; no claim of balance. No extra mandatory boss source for baseline recipes: normal sources/registered paid sources preserved; r30 boss materials are prestige/high-end future equipment/Chân Văn candidates, not needed for ordinary r30 pills. Bosses grant unique shared life receipt, optional actual fragment/manual award only if source eligibility authored. Preserve original phase thresholds and combat skills, target caps and counterplay. Schedule/cooldown, recovery rate, exact territory geometry, loot chance, named Boss identity versus species compatibility, and meaningful contribution still need implementation-grade design. No new species or Boss IDs.


## D16.5 — TOTAL MONSTER & BOSS DATABASE (2026-12-03)

Design delivery, not activation. Existing M01–M13, D13, fixed Combat V2 character core and XP requirements preserved. The 200 catalogue stays intact; only 60 selected anchor IDs receive detailed candidate profiles. 25 local leader encounters are meaningful proposed boss-tier variants of existing anchors, NOT new species/families; nine V63 named bosses and Hac Lang Vuong legacy life separately identified. Do not double pay origin species and named boss.

| Artifact | Commit |
|---|---|
| [60 combat profiles, 300 difficulty rows](D16_MONSTER_ANCHOR_COMBAT_CANDIDATE.json) | 28cfbfee |
| [30 maps, 300 zones, 600 camps, 3000 difficulty/camp rows](D16_MONSTER_WORLD_CAMPS_CANDIDATE.json) | 6a7ed783 |
| [Nine V63 boss schedules and exact 38 skill references](D16_BOSS_LIFECYCLE_COMBAT_CANDIDATE.json) | f7baecfa |
| [Loot, direct Tu Vi, gated Tinh Nguyen and contribution](D16_PVE_LOOT_XP_CANDIDATE.json) | 67a314ad |
| [25 local leader encounters and 30 map coverage](D16_LOCAL_LEADER_ENCOUNTERS_CANDIDATE.json) | 5da92628 |
| [Static cross-system validation and stochastic supply](D16_PVE_CROSS_SYSTEM_VALIDATION_CANDIDATE.json) | d93f0103 |
| [90 revised expedition pacing sensitivities](D16_PVE_EXPEDITION_PACING_SENSITIVITY_CANDIDATE.json) | 01c5f90d |

Read-back: 60 distinct existing anchor IDs, 30/30 map bands with candidate boss opportunity at all difficulties, 600 camps with valid anchor references, 30/30 prior directed camp assignments preserved, 59/59 monster material source rate mappings match prior D16 profiles (remaining 16/75 are other source categories); no unknown loot material IDs. r30 normal route intentionally uses r29 authored fixed species; r30 boss materials use r29 existing source profiles instead of adding unsupported r30 material IDs. 3280 gear and 936 special research routes retained, optional rare pools single roll and one valid eligible identity; exact registry/consumer eligibility still gated. Ban Nguyen matching five elements preserved without inventing IDs. No direct currency kill faucet; only actual external funded trade, no Body XP generic kills. Direct + separate essence model matches all 90 previous expected scenarios algebraically; actual party share and rank eligibility reduce awards. Tinh Nguyen remains pending authored registered item/absorption schema; no XP on mere drop or delivery.

Important corrected sensitivity: all 90 earlier target kill schedules used entire expedition time at 4 min/kill. Reserve one actual roundtrip (candidate logistics times), 8 min prep/receipt and 15 min recovery. Revised 24–51 kills per reference expedition vs previous 45–60. Example r29 invested 60->39 kills; estimated 13.41 Tu Vi days with approved essence vs 14.30 without, Body 10.49 days conditional on actual eligible source; no claim runtime. At 90% per-species joint stock sensitivity with integer needs, 71/90 require >480 support min, six >960, max1173.01 min/3 reference workers. These are stochastic planning figures, not full-day guarantees. Revised r29 invested partial obligation 14787.57 LT/day before extra food/travel; prior funding proposal must be rechecked. No new merchant money assumption. Actual route geometry, complete skills/AI consumers, visual acceptance, Tinh Nguyen/51 candidate IDs registration, Ban Nguyen exact IDs, real Boss/world schedules, economy and PvE Godot balance still OPEN. Candidate numerical values and variant identities require acceptance. No gameplay, Save, main merge, new branch, or Godot tests.
