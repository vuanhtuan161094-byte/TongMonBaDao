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

## M06 — MONSTER AI & SKILLS — OPEN
Source audit at 673c107710e61307a3cdb0290c4ac06c0b35bf2a: COMBAT_SKILLS_V2_SPEC.md; monster_catalogue_v2.gd (behavior_id metadata, behavior_ready=false on actor creation); map_battle_v2.gd (nearest-target, patrol, aggro, basic action, generic elite/boss telegraphed AoE, V63 custom boss hooks); design/TMB_COMBAT_R8_CINEMATIC_PACING_20261202.md. Latest R8.1 document says fixed realtime PvE action pace factor 1.5, no x2/x3 speed control, no canonical skill table changes; legacy adapters require verification, not a claim of universal implementation. Use shared cast/status/projectile/damage primitives, no second combat engine. Existing 200 candidate skills not automatically activated.
| ID | Options | Proposed recommendation (OPEN) |
|---|---|---|
| 24 | A fixed skill count / B count by tier and role | B; basic plus meaningful authored active/passive skills, not compulsory disciple loadout; exact counts below proposed. |
| 25 | A nearest target only / B role and behavior policy / C complex adaptive AI | B; deterministic priority and valid targets, action lock, cooldown/range, threat and retreat; no hidden player-stat scaling. |
| 26 | A no coordination / B coordination for pack/appropriate organized species | B; bounded nearby allies, leader cues and support, no cross-map aggro. |
| 27 | A no retreat/call / B species/situation-dependent / C universal | B; retreat/leash and reinforcements distinct; no reward without authoritative death, no duplicate loot or unlimited summoning. |
Proposed only: normal basic +0–2 active; elite basic +2–3 active; boss basic +3–5 active with optional phase mechanics; passive counts as needed, numerical cooldown/cast/damage values OPEN. Twelve role profiles use shared primitives. Suggested supplemental principles AI01 deterministic state machine and target priority; AI02 cast/commit/impact/recovery and telegraphs; AI03 valid geometry, range and target caps; AI04 bounded pack coordination and reinforcement/summon budget; AI05 no loot for retreat/despawn or summoned proxies unless explicitly authorized; AI06 save continuity of cast/cooldown/state, no camera-dependent AI; AI07 fixed current R8.1 combat pace, no automatic speed by realm; AI08 genuine counterplay, no forced universal immunity. Boss specifics M08, elite M07, reward M09–M10, hunter autonomy M11 and assets M12. No gameplay code authorized.
