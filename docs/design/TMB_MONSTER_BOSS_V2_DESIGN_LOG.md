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

## M04 — POPULATION & SPAWN — OPEN
Source audit at 3f93d29d8a48c166571c06efa0e62a0469b078c7: PveMultiCampPopulationV1 (20 camps, 10–20 slots/camp registry support; legacy bridge graph not new art authority); PveOpenWorldTopologyV1 (10 slots default, 15 for tmb_open_field_r6 = 300 configured positions if that navigation is used); PveDistributedWorldV1 (30 hunters/40 active monsters, requested camps based on hunter location and destination, equal budget per requested camp, dormant actors preserve HP/generation, current dormant validator accepts only normal species; fixed aggro 2.5); HuntingPveRunV2 (default world respawn 30 simulation seconds); MapBattleV2 (MAX_DISCIPLES=30, MAX_MONSTERS=40, MAX_SUMMON_ACTORS=6 separate); runtime source evidence only, no Godot execution or proof which navigation currently active. Correction to M01 historical 200-position baseline: 200 default vs 300 R6-specific layout; neither equals live actors nor authorizes cap increase.
| ID | Options | Proposed recommendation (OPEN) |
|---|---|---|
| 15 | A uniform density / B habitat, area, role and difficulty-based density / C hunter-count-driven spawning | B; fair allocation of existing ready lives to occupied camps under active cap, do not mint extra lives based on hunters. |
| 16 | A common respawn delay / B per-species/tier timers / C fully random | B; independent timers and deterministic bounded variation; boss schedule separately M08. |
| 17 | A stationary / B local patrol/territory / C roam across entire map | B; authored patrol/leash, exceptional ecological migrations or roaming boss explicit. |
| 18 | A uncoordinated targets / B soft target allocation, role-aware focus / C rigid exclusive reservations | B; avoid dogpile while allowing party focus and legitimate multi-party boss combat. |
| 19 | A all aggressive / B all passive / C species-specific passive/territorial/aggressive/pack reactions | C; telegraph and retreat according to M03/M11, bounded aggro chains. |
Proposed supplemental rules, not locked: allocate active capacity by actual camp occupancy, prioritize engaged lives and pending kill settlement, reserve room for elite/boss under existing cap, no respawn under actors, no camera/activation rerolls, persist cooldown and life identity, no offline kills without M11 authorization, bounded event migrations without free kills or rewards. Actual timers, density/weights and AI thresholds remain OPEN. Do not activate normal/elite/boss catalogue, change saves or implement code.
