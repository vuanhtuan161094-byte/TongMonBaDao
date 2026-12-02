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

## M03 — REALM & DIFFICULTY — OPEN
Reference: REALM_LADDER_V2_SPEC.md, DV2_02_PVE_FIVE_LEVEL_RESOURCE_LOADOUT_CONTRACT.md, design/TMB_NUMERIC_SYSTEMS_MASTER_V1_20261105.md, P3_7_LONG_TERM_SECT_ECONOMY_HUNTING_SPEC.md.
Locked: 30 realms x 10 floors; separate Tu Vi and Luyen The; 30 primary map bands / 10 ecological zones / 20 camps each; ordinary hunting soft access; five selectable difficulties per map, all allow ordinary/elite/boss; no player-stat-based monster scaling. Preserve Combat V2; character core curve G(r,f)=1.65^(r-1)*1.03^(f-1) is not itself approval of monster base stats. Historical group-spawn odds and guaranteed difficulty-5 encounter boss must not be copied into independent respawn without a new rule.
| ID | Options | Proposed recommendation (OPEN) |
|---|---|---|
| 11 | A character-scaled realm / B authored species and local realm/floor bands / C dynamically scaled realm | B: fixed authored realm/floor at spawn, camp recommendation distinct from actual monster realm; allow frontier overlap and exceptional bosses. |
| 12 | A stats only / B density only / C stats, density/composition and reward opportunities | C: preserve five per-map difficulties; no multiplying all reward channels indiscriminately; active cap unchanged. |
| 13 | A prohibit overlevel / B allow with actual combat risk / C hard gap cap | B: reaffirm M01 03C, not a new gate; threat prediction, safe AI policy and optional explicit orders; cross-world routes separate. |
| 14 | A no weak-target reward reduction / B reduce eligible kill XP, preserve characteristic materials / C no reward | B: only XP actually authorized under M10; never reduce passive cultivation or silently authorize direct Tu Vi/Luyen The kill XP. Material IDs/loot remain subject to M09. |
Additional open decisions: difficulty selection scope and switch policy; boss availability in persistent worlds, danger bands and warning/retreat; actual XP attenuation metric, factors, and party settlement. Numerical coefficients and actual content authoring deferred; no runtime writes.
