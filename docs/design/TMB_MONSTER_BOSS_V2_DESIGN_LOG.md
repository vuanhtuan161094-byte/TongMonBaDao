# TMB — MONSTER & BOSS V2 DESIGN LOG
Date: 2026-12-02 (Asia/Bangkok). Scope: DESIGN ONLY; no gameplay, data registry, assets, save, or runtime changes.
Baseline reviewed: c171ea13eb22d8efb3de881aa5543368c97a386a.
Authority: explicit owner decisions below supersede conflicting map topology proposals; other canonical combat, equipment, economy, cultivation and save rules remain unchanged.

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

## M08 — BOSS SYSTEM — OPEN
Source audit at 901344195621b7aed2df8a2608c6a2a15fca866b: V63 human/immortal/divine combat catalogues each contain 3 boss definitions (9 total); immortal/divine examples candidate_only; human phases 70/35%, immortal 72/36%, divine 70/35%. V63HumanSkillCombatSystem has install_boss_spawn, custom AI, observe_boss_damage and break/counter state; V63BossReadModel is preview-only, not spawn/reward authority. MonsterCatalogueV2 pilot has one base boss Hac Lang Vuong; 200-record candidate catalogue includes 27 boss entries; these counts overlap by origin/identity and must not be summed as playable bosses. Existing V63 mappings can reuse unrelated species as origins; audit migration and art identity, do not treat placeholder mapping as lore. Persistent distributed-world dormant validator remains normal-only. No Godot runtime verification here. References: WEAPON_EQUIPMENT_V2_REALM_MAP_SET_MATRIX.md, DV2_02_PVE_FIVE_LEVEL_RESOURCE_LOADOUT_CONTRACT.md, COMBAT_STATS_V2_SPEC.md, M01–M07.
| ID | Options | Proposed recommendation (OPEN) |
|---|---|---|
| 32 | A single class / B two classes / C Thu Linh–Dai Yeu–Yeu Vuong | C; encounter design subtypes under exclusive combat tier boss; titles race-appropriate, not extra realms or stacked tiers. |
| 33 | A schedule / B random / C summon / D per-boss combination | D; authored independent eligibility, schedule or bounded chance, optional legitimate summons with real requirements; no reroll via reload/difficulty switch, no compulsory spawn on every normal kill. |
| 34 | A solo only / B one party only / C solo, single or multiple parties by boss | C; soft recommended strength and participant counts, party max 6, current active world max 30 hunters and 40 monsters; no mandatory fixed 5 parties, no cross-party buff leakage. |
| 35 | A single phase / B two phases / C authored 1–3 phases | C; health/time/mechanic-based where authored, trigger once per life, no reset via disengage. |
| 36 | A raw damage only / B mechanics with counterplay (AoE, summons, shield, rage, weak windows) | B; selective mechanics, real shared consumers, bounded summons, no ubiquitous immunities. |
| 37 | A no notice / B map only / C map, sect event log and boss record | C; nonmodal alerts, discovered information, avoid notification spam or invented exact countdown for random bosses. |
| 38 | A instant full heal / B retain HP forever / C gradual out-of-combat regeneration | C; author delay/rate/cap; persist state and do not regenerate during combat or reset on camera/reload. Legitimate recast/phase heal separate. |
| 39 | A never flee / B specific bosses may flee / C all bosses flee | B; readable condition, optional pursuit within authored territory, no kill reward for escape/despawn; no permanent mandatory resource loss. |
| 40 | A fixed reward / B entirely random / C guaranteed eligible baseline plus rare roll | C; baseline of valid authored rewards, rare table separate, exact-once warehouse settlement per life, no arbitrary guaranteed rare item or unapproved XP, M09–M10 final economy. |
Proposed supplements B01 single persistent boss life per slot/identity; B02 schedule and HP/phase/cooldown continuity; B03 no ordinary farm hard gate and keep nonboss baseline material route; B04 shared target/party semantics and current budgets; B05 readable telegraphs, role-aware AI, fair mechanics and bounded summons; B06 no repeated phase or reward exploit; B07 actual loot item IDs and source-consumer audit; B08 migrate existing V63 and candidate data, reuse real shared consumers without parallel boss engine. Exact names, class counts, timings, thresholds, respawn rates, healing rates, loot odds, summoning requirements, encounter balance, and multi-party XP allocation OPEN. No gameplay code authorized.
