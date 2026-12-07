# GRANDMASTER — W01 Kiếm Tu coordinated design

Source b945bc04d0d9f18859239f46f8aa03f275468cf9 | 2026-12-07 ICT | Draft PR72 | owner A selected M17 damage envelope only. M01–M14 locked. M15/16/18–22, utility and node behavior remain candidates. No gameplay, game data, Save, EXP/Core/Boss/+25, economy, VFX, CI change, no merge.

## 1. Exact node coverage

| Scope | Nodes | Families | Files |
|---|---:|---:|---|
| Common | 6 | 2 | [shared records](TMB_GRANDMASTER_SWORD_COMMON_NODES_20261207.json) |
| Ngự Kiếm | 59 | 11 | [R0–R5](TMB_SKILL_RESEARCH_W01_NGU_KIEM_REPORT.md) / [nodes](TMB_SKILL_RESEARCH_W01_NGU_KIEM_NODES.json) |
| Sát Kiếm | 59 | 11 | [R0–R5](TMB_SKILL_RESEARCH_W01_SAT_KIEM_REPORT.md) / [nodes](TMB_SKILL_RESEARCH_W01_SAT_KIEM_NODES.json) |
| Hộ Kiếm | 59 | 11 | [R0–R5](TMB_SKILL_RESEARCH_W01_HO_KIEM_REPORT.md) / [nodes](TMB_SKILL_RESEARCH_W01_HO_KIEM_NODES.json) |
| Total | 183 | 35 | 160 routes; 28 techniques |

All raw node rows preserved, including 12 rare replacements. Counts: {"damage":62,"guard":17,"mobility":8,"passive":81,"innate":15}. Exact source catalogue and route blob hashes: {"godot/data/combat/v63_sword_combat_catalog.json":"091a54335feb8ed2b6d328974c0540ef0357c189","godot/data/combat/r24_direct_skill_study.json":"a6682220cf623698dbb7e5cf3fedbc8a00deae23","godot/data/combat/r24_earned_techniques.json":"cbd6c6162b46eca51ae83b2df265a2e7bf1ba790"}. Consumer evidence read at d8c729d3; static references in node manifest; no runtime claims.

## 2. Owner-selected Grandmaster damage rule

u=(Lv−1)/99; M=1+(K−1)u^1.35. K=3.5 basic, 6 active damage, 8 ultimate damage. Apply once to owned node damage_ratio, never ATK/DEF/Core, CD/range/target cap/hit count. This supersedes Master and Ultra damage recommendations; not implementation. Proposed normalized family XP p1.65 and training time H120/120/160/180/140 retained for review, not approved. Personal ownership, raw XP gates, rare completed-study receipt, lineage exclusivity and 12-slot rule remain separate.

| Lv | Basic | Active damage | Ultimate damage |
|---:|---:|---:|---:|
| 1 | 1 | 1 | 1 |
| 20 | 1.2692 | 1.5385 | 1.7539 |
| 40 | 1.7108 | 2.4217 | 2.9903 |
| 60 | 2.243 | 3.4861 | 4.4805 |
| 80 | 2.8434 | 4.6869 | 6.1616 |
| 100 | 3.5 | 6 | 8 |

Utility pending from prior lab: guard max(b,min(.55,1−(1−b)^(1+2u^.85))), no capacity shield for source mitigation guard; passive delta ×2 max, tempo/reflect ×1.5 (reflect strongest-only, .30 source cap before gear), mobility duration up to ×2 with no range increase. Existing raw channels untouched. Innate derived, no learned level. Aggregate guard mastery-only residual ≥85% pre-mastery passive residual; combined channels and real gear not verified. No damage multiplier applied to guard/mobility/passive.

## 3. Build and lineage

One common basic + mobility, 4 active, 1 ultimate, 5 passive, derived innate separately. 1 main+2 compatible aux. One family active, whole branch A/B exclusivity, legal switch outside combat, no reset on evolution. Ngự Vân Du prioritizes real threatened targets; Kiếm Trận maximizes geometry. Sát Đoạn Ảnh commits heavy blow; Tĩnh Phong chooses stable cadence; finite hold ≤8s. Hộ Thiết Bích guards actual threatened actor/group; Hồi Kiếm uses own actual mitigation/reflect, not free attack. Hộ group targeting beyond current self policy requires explicit consumer. All contextual passive selectors proposed; raw global channel remains until authorization.

## 4. Realm and Body continuity

Use existing full 30×2 capability matrix in [prior design lab](TMB_MASTER_GAME_DESIGN_LAB_20261207.md), incorporated rather than creating another ladder. R1–10 Human; R11 Tiên A/B ownership; Body12 Pháp Thân independent; R15 Tướng visual; R18 finite Vực if authorized; R21 Thần/rare gates; R25/29 technique stages; R30 Chứng Đạo through history, no automatic stats/new XP. No hard equality between Body and Tu Vi, no mastery cap needed to break through. Source admission remains Tu Vi; damage uses combined ATK. Real Tướng/Vực/Tắc/actor states HOLD until owner-approved finite source/target/expiry/ICD/counterplay. Ngự local geometry, Sát moment of legal strike, Hộ finite protection, not overriding Trận Tu placement identity. No boss changes or extra universal resources.

## 5. Source issues and exact negative cases

| ID | Issue | Proposed resolution / limitation |
|---|---|---|
| S01 | Basic receipt | MapBattleV2._deal_direct uses r24_basic_practice_recorded once per encounter. Legacy gate preserved; actual repeated basic family XP needs authorized new receipt stream. |
| S02 | A/B selector | _is_p1_lineage_skill excludes Sword. Single Sword guard defaults self; circle same-party cap. All distinct A/B selector/context rules are proposals, not existing consumers. |
| S03 | Guard expiry and credit | Shared guard resolver min remaining factor + max expiry can extend strong guard via weaker refresh. Current effect practice credits valid protection application, not necessarily actual mitigation. Future proposal per-source root/target/owner/power/start/end; strongest valid at hit, attribute actual reduction once. Preserve raw R24 gate. |
| S04 | Reflect overlap | guard_reflection_profile strongest-only, defender-owned, .30 cap before gear; passive04 may be dominated by passive05. REWORK_PROPOSED; no additive reflect, group passive transfer, recursion or extra proc. |
| S05 | Rare guard access | Two rare guard ultimates absent R24. Propose matching divine parent/effect practice; parity cost reference only, economy freeze prevents activation. |
| S06 | Burst | Prior Grandmaster 15/15 mirrored equal Lv100 fixtures end ≤3s; human Vạn Kiếm 205.6% and Nhất Kiếm 246.7% of same-tier Core HP per packet. Geometry alone not proof of point-blank counterplay; per-node review before runtime. |
| S07 | Mastery receipt and training | M15/16/18–22, normalized family ledger, migration, passive training/catch-up remain pending. Sword mentor consumer absent; no fake innate levels. |
| S08 | Names | Catalogue Sát A/B Đoạn Ảnh/Tĩnh Phong, Hộ Thiết Bích/Hồi Kiếm differs from earlier prose. Use exact IDs and source labels, no rename; display approval pending. |
| S09 | Implementation scope | Catalogue OFF and enabled false; existing actor/sect opt-in and earned acquisition separate. 160 source declarations not 160 learned; 28 technique source effects flags false. No Godot/Save/native/CI acceptance. |
| S10 | Modifier budget | Prior utility candidate only: ordinary passive delta ×2, tempo/reflect delta ×1.5; aggregate mastery-only guard residual ≥85% pre-mastery residual. Need root/gear/công pháp/lifesteal/reflect/actual throughput review. |

## 6. Hộ Kiếm rare study proposal

Exact two missing ids tmb.skill.sword.ho_kiem.ultimate.rare.a/b. Parent = corresponding divine ultimate, same lineage; proposed R21/hunt_r21, 40 distinct EFFECT practice encounters, raw parent mastery2500, matching school main mastery≥3, genuine paid completed-study receipt. Existing Ngự/Sát damage-rare 288m / 480 contribution / 192 LT is comparison only, no new price or route. Hộ rare passives already have effect-practice source rows and remain unchanged. Separate old R24 receipt truth from new mastery mitigation proof.

## 7. Burst and combat rhythm

| Human ultimate | Effect | Raw | Lv100 candidate | Core-only fraction | World windup s | World CD s |
|---|---|---:|---:|---|---:|---:|
| Vạn Kiếm Quy Tông | damage | 3 | 24 | 205.6% | 1.75 | 48 |
| Nhất Kiếm Đoạn Thiên | damage | 3.6 | 28.8 | 246.7% | 2.25 | 51 |
| Thiên Cương Kiếm Giới | guard | 0.26 | 0.55 | mitigation guard | 1 | 54 |

Core example 23 ATK, 19 DEF, 190 HP, post DEF factor 46/65; no actual monster/gear/crit/element. Prior Grandmaster lab d8c729d3: +1 both tracks 15/15 wins vs novice; +2 0/15; equal Lv100 ≤3s 15/15. These synthetic results not runtime. Aim actual target, commit geometry, no retarget after commit, finite wait and fallback, valid party guard. Cannot guarantee sufficient counterplay at point blank. Before code approval: owner per-node coefficients/counterplay, actual ordinary enemy/elite/gear/root/công pháp traces, six-party protection, 30-hunter event/receipt budget, economy unchanged. No universal damage cap, hidden nerf, Core/HP or reward edits.

## 8. Static and paper QA

[QA receipt](TMB_GRANDMASTER_SWORD_DESIGN_QA_20261207.json) / [reproducible model](TMB_GRANDMASTER_SWORD_DESIGN_QA_20261207.mjs). 20/20 assertions pass: source equality, legal builds, endpoints, geometry, A/B fixture, finite hold, guard expiry, reflection, dedup and hypothetical rare gate. Pure design fixtures, not 183 runtime passes or integrated AI/Save.

- Exact 183 IDs, 35 families, six shared, three×59 branch rows: PASS
- All raw source rows and 160 direct routes preserved: PASS
- Parents same family; 12 rare exact replacements: PASS
- Two missing guard rares; effect practice and no price approval: PASS
- Grandmaster exact Lv1/Lv100 damage endpoints: PASS
- Guard independent cap and mobility unchanged range: PASS
- 15 derived innate forms no personal mastery: PASS
- 15 full legal builds, each 12 distinct families: PASS
- 28 unique technique source rows, effects flags false: PASS
- Original timing/caps, single hit per target: PASS
- Ngự candidate threat vs geometry, valid distinct choices: PASS
- Line excludes lateral and dead targets: PASS
- Single committed target outside range misses: PASS
- Sát hold ≤8s and legal fallback: PASS
- Hộ same-party cap3: PASS
- Proposed weaker refresh cannot extend stronger guard: PASS
- Proposed strongest-only reflect budget: PASS
- Candidate credit dedup and zero rejected credit: PASS
- Rare hypothetical gate rejects insufficient or incomplete study: PASS
- All native tests NOT_RUN and VFX HOLD: PASS

## 9. Owner review

All three W01 branch reports are RESEARCH_CANDIDATE; 0/36 owner-accepted branches. Only Grandmaster damage ceiling selected. Other decisions, utility, display labels, guard/rare and burst closure require review. No wave2 or implementation by implication.


## 10. Final review candidate — owner gate

2026-12-07 ICT | inherits 52b1cd59, exact design source d13f5520f3e7a446dce2aee742983cfe52d3efc0. Source blobs: {"catalog":"091a54335feb8ed2b6d328974c0540ef0357c189","routes":"a6682220cf623698dbb7e5cf3fedbc8a00deae23","techniques":"cbd6c6162b46eca51ae83b2df265a2e7bf1ba790","combat":"9076223b7309a71d89981c64c36fb46d8bf3ab27","resolver":"afa9ffce8f59d142eeb4ac58aa9034e57e46dbfd","sword":"75d856b40029fac545352ec401555eeb9fe9e2e7","learning":"5a24df34a0e69d48f8d933f21a29148c4a1aaf6b","receipts":"d64cd7c3ce9dd8d1b54188201ff8ebbb6ff73249"}. This section supersedes earlier generic candidate behavior where explicit final_review field differs; prior raw source and historical model retained. M01–14 remain locked and selected Grandmaster damage caps unchanged. All other items are **PROPOSED FOR OWNER REVIEW**, not gameplay authorization. No Save, EXP/Core/Boss/+25, ECONOMY, VFX, CI or main changes.

### 10.1 Counterplay: readable commitment without hidden damage nerf

All 14 offensive ultimate forms retain one actual hit per source target. Ngự commits fixed original circle center. Sát commits nominated target plus position footprint (A 1.25 cells, B/Human 1.1); must still satisfy original range and same nominated living target at release. No extra hit, no retarget. Raw source retained; proposal adds minimum world windup only for these authored nodes (Ngự human/A 3.5s, B 4s; Sát human 2.75s, A 3.25s, B 2.5s); Sát heavy active03 A minimum 1.5s. Effective windup=max(source or explicitly proposed authored cast/rate×1.5 with existing .25 minimum, warning floor), projectile distance/speed×1.5 once, then quantize entire deadline to .25. Release before movement on same step. No global tempo/cast speed change. Root and cooldown committed once; no free cancel/refund. Warning is gameplay proposal, VFX HOLD; not an implemented visual.

Open-path synthetic defender uses actual eligible movement only after reaction and existing action/recovery; cannot cancel busy, teleport or evade when blocked. Defensive disciples may choose a legal path or available guard before impact only when existing action authority allows; enemy AI changes NOT authorized; no boss changes. No guaranteed survival for pinned/busy actors. A one-hit victory is legitimate if the target remains exposed.

| Geometry fixture | Source timing/aim | Proposed commitment |
|---|---:|---:|
| Open path (all speeds, busy windows, mastery, distances) | 580/3024 (19.2%) | 2280/3024 (75.4%) |
| Open normal-speed 2.05, busy≤.75s | 236/672 | 672/672 |
| Fully blocked | 0/3024 | 0/3024 |
| Lethal connected packets across all fixtures | 3214 | 2154 |

These are 6048 paired paper fixtures (12096 evaluations), not wins or PvE statistics. 14 forms × 4 levels ×3 ranges ×3 speeds (1.025/2.05/2.35 source reference) ×2 cast rates(1/3.1 sensitivity) ×3 busy intervals ×2 path states. Straight radial escape only, not native nav/AI; no actual moving caster, crit, root, equipment, technique, CC, recovery beyond specified busy, monster/Boss validation. Same hypothetical escape policy for source and candidate; do not claim current monsters evade.

### 10.2 Six lineages with real cost/benefit

Vân Du retains authored range advantage and faster commitment, prioritizes threatened target; Kiếm Trận maximizes actual geometry and takes longer warning. Sát source B dominates A on both packet and cadence in heavy/ultimate pairs; propose explicit pair rebalance ONLY for active03 Tiên/Thần and ultimate Tiên/Thần/rare (10 nodes). Preserve each pair's sum of source base damage and cooldown, A gets 55% of pair damage and 56% of pair CD; B gets remainder. A packet ~1.22× B, B coefficient-per-CD ~1.04× A, plus shorter warning. This is an explicit new candidate base change, not changing M17 caps or silently nerfing B. Human unchanged. Each node manifest gives raw and candidate values.

| Family/form pair | A candidate damage | B candidate damage | A CD s | B CD s |
|---|---:|---:|---:|---:|
| active_03.immortal.a | 2.1206 | 1.735 | 12.2051 | 9.5898 |
| active_03.divine.a | 2.2777 | 1.8635 | 11.3634 | 8.9283 |
| ultimate.immortal.a | 4.3623 | 3.5692 | 34.5812 | 27.171 |
| ultimate.divine.a | 4.6855 | 3.8335 | 32.1962 | 25.2971 |
| ultimate.rare.a | 5.0086 | 4.098 | 30.1192 | 23.665 |

Thiết Bích: single guard targets threatened eligible same-party ally or self; circle centers legal threatened group, cap source. Seven A guard forms receive explicit +20% source duration independent of mastery (not multiplied by Lv100). Hồi Kiếm: self-centered guard, own finite reflection; base power/reflect values retained, no universal party reflect. A duration/target changes need owner approval. Human guard self unchanged. At release actual same-party geometry; leaving former circle after receiving buff does not cancel it. No persistent aura or shield capacity invented.

### 10.3 Guard and reflection resolution

Per recipient, store each committed guard root, owner, power, start and expiry independently (proposed future state, no Save schema edit). At impact choose highest active power, tie by stable root; weaker long guard never extends stronger short guard. Credit marginal actual HP saved compared with next strongest eligible guard, holding other modifiers/shield fixed; clamp both losses by pre-hit HP. Equal-strength overlap gives zero marginal credit to duplicate; no negative damage. A guard that cannot prevent lethal overkill earns no fabricated mitigation. Reflection uses guard-caused HP reduction vs no guard with other mitigation fixed, only actual defender's eligible learned passive, no recursion. Incoming ordinary basic/active direct → Hồi Phong Phản Chiếu passive04; authored ultimate direct → Thiết Bích Lưu Quang passive05; never both, unknown/DoT/reflect/proc excluded. No fallback p05 ordinary. Cap .30 before existing gear factor (do not invent new gear cap); combined actual gear still requires native audit. Passive01–03 distinguish incoming basic/nonultimate active/ultimate direct; innate baseline separate. Ngự and Sát contextual passive scopes per exact manifest, one learned family per channel/context plus innate; apply once at appropriate source consumer, not both attack and ratio. This narrows raw global passive scopes explicitly and needs owner review.

| Fixture | Winning root | HP loss | Marginal prevented |
|---|---|---:|---:|
| strong overlap | strong | 45 | 35 |
| weak after expiry | weak | 80 | 20 |
| all expired | none | 100 | 0 |
| lethal even guarded | g | 100 | 0 |
| with unrelated shield | g | 15 | 55 |
| identical overlap not double credit | a | 45 | 0 |

### 10.4 Mastery and evolution, one family ledger

32 trainable families + 3 innate families, 183 forms. Four common Tiên/Thần basic/mobility rows are DERIVED (attach_disciple_loadout/is_derived_equipped_move), not personally learned forms; Human basic/mobility still source admission. Fifteen innate forms derive and never receive levels. 160 R24 declared rows stay raw and separate; rare ownership requires exact personal completed paid study receipt; no higher form or other lineage grants from mastery. One active form per family, branch A/B exclusive; legal change outside encounter, no CD reset. 100-level competence persists through all legitimate same-family successors; raw node mastery, map and technique gates retained. Migration not authorized: only future auditable non-destructive import from unique historical evidence, no blind raw→time conversion; preserve raw XP/levels/receipts and canonical Save; unprovable normalized credit HOLD until owner migration decision. No auto grants or resets.

Mastery X(L)=round(100000*((L−1)/99)^1.65); 1/20/40/60/80/100 competence feedback, no additional hidden buff. Reference H: basic120, mobility120, active160, ultimate180, passive140 qualified hours; mobility effect uses mobility H even in active slot. Derived common earns family credit only if legal attached form; legacy derived acknowledgement and raw gate unchanged. Actual event root unique; eligible elapsed since last accepted opportunity, credit=min(authored reference cadence, uncredited eligible seconds), no initial free period, no bank idle or rejected action, no per hit/target. Actual damage, marginal guard mitigation, useful legal move completion, contextual passive actual exposure only. Source raw guard status practice remains separate; old raw XP gate/encounter count not overwritten. Detached receipt owner settles atomically at existing barrier; proposed per actor/family/bucket aggregate, compact exact root ranges, ≤12 family buckets/actor/minute, 360 at 30 hunters; not measured memory/perf. Current MAX_PENDING256/actor, 4096 history remain untouched. No new record or migration implementation. Training and catch-up only lawful funded reserved job; Sword mentor consumer absent HOLD. No rates, prices or EXP change.

| Type | Qualified h Lv20 | Lv60 | Lv80 | Lv100 | Example calendar h duty35%/opportunity70% |
|---|---:|---:|---:|---:|---:|
| basic | 7.88 | 51.08 | 82.69 | 120 | 489.8 |
| mobility | 7.88 | 51.08 | 82.69 | 120 | 489.8 |
| active | 10.5 | 68.11 | 110.26 | 160 | 653.06 |
| ultimate | 11.82 | 76.63 | 124.04 | 180 | 734.69 |
| passive | 9.19 | 59.6 | 96.48 | 140 | 571.43 |

### 10.5 Rare gate and advanced realm contract

Two absent Hộ rare ultimate R24 routes: same lineage exact divine ultimate as source/required parent, Tu Vi floor201 and existing R24 realm gate, hunt_r21, 40 distinct effect-practice encounters, raw parent XP2500, compatible main mastery≥3 and personally completed paid study. 480 contribution/192 LT/288 ticks remain existing offensive-rare parity reference only; no approved quote, no activation. Preserve 10 other rare routes and existing two Hộ rare-passive effect routes. Keep one Save, actual work/funding. Family Lv100 is not a source receipt.

Use exact 30×2 progression matrix from prior lab. R1–10 complete Human language, R11 legal A/B evolution, Body12 Pháp Thân same actor/Body basis independent, R15 Pháp Tướng visual semantics, R18 Pháp Vực first slice = committed finite skill area/protection only (no persistent aura claim), R21 bounded Pháp Tắc as authored action rule, R25/29 existing technique stages, R30 Đạo Lịch completion. Any real new persistent Vực/Tắc/actor state remains HOLD until explicit finite mechanics and consumer accepted; no generic buff, new EXP, Boss change or auto award. Distinguish visual/state/actor; preserve Trận Tu domain advantage.

### 10.6 AI arbitration and acceptance gate

Priority: existing pending/recovery lock → actual imminent threat with guard that can apply strictly before impact and improve protection → legal escape if arrival strictly before impact → ordinary lethal action instead of wasted ultimate unless group/urgent value → legal valuable ultimate when observable committed window/geometry → other actions. Hold at most 8 seconds for a better ultimate window; after expiry reevaluate/fallback, never force invalid or wasteful cast. No omniscience, extra action or free cancellation, stable target tie by ID. Candidate selectors/role and event contract in every node; actual current Sword selectors not implemented. Do not change Monster/Boss behavior. Test actual earned gear/root/technique, native combat, strict Save continuity and 30-hunter performance separately after authorization. All 183 final_review entries remain owner-review candidates.

### 10.7 M15–M22 decision ballot

| ID | Recommended decision | Required approval / boundary |
|---|---|---|
| M15C | Family100 shared competence; 32 trainable families, 3 innate derived; 4 Tiên/Thần common forms derive from highest legal equipped branch; ownership independent, no reset/auto-grant. | Approve family rule only; migration HOLD. |
| M16C | X=round(100000u^1.65); H120/120/160/180/140 qualified hours; root receipt credit bounded elapsed, reference cadence, quality; static contextual exposure; raw legacy gates separate. | Approve initial pacing as candidate target; actual trace calibration and storage contract required. |
| M17C-GM | Owner selected ×3.5/6/8 p1.35 unchanged. Utility guard .55 saturation, mobility duration≤2× and +≤1s, passive deltas×2/tempo-reflect×1.5; explicit Sát pair rebalance + Hộ duration and warning windows. | Approve specific node base/timing/scope/utility proposals, not runtime. Grandmaster caps already selected. |
| M18C | Three branches and six A/B real roles; source shape/cap; finite hold8s, guard before impact, legal move response, no waste/retarget/extra action. | Approve explicit AI contract; no monster/Boss activation. |
| M19C | Reuse exact 30×2 realm matrix; separate personal learning, family competence, technique and Body. 1/11/21 forms, 21/25/29 technique milestones. | Approve no new mastery-breakthrough requirement or reset; no new EXP. |
| M20C | Archive preserves knowledge not personal mastery. Catch-up ×2 only until min(60,mentor level−20), paid/exclusive authorized session; Sword mentor absent HOLD; two rare guard effect routes proposed, exact funds/quote unknown. | Approve direction, keep mentor and both rare routes HOLD under economy freeze; no price approval. |
| M21C | Body12 Pháp Thân = same actor/state; Tướng at R15 visual semantics; R18 finite existing committed geometry/protection, no persistent aura by inference; R21 Tắc bounded existing action rule; R30 history, no extra bar. | Approve bounded first vertical slice; any new actual Vực/Tắc/actor mechanics HOLD until specific consumer approval. |
| M22C | W01 183 exact review candidates; owner review all common rules and node deltas before scaling. No automatic next wave, native/earned acceptance separate. | Approve design review gate only; runtime implementation separately authorized. |

### 10.8 Reproducible offline evidence

22/22 new assertions PASS, 6048 paired packet/reaction fixtures and 136 successor continuity checks. Prior 20 assertions retained separately; no native CI PASS. [QA](TMB_GRANDMASTER_SWORD_DESIGN_QA_20261207.json) / [model](TMB_GRANDMASTER_SWORD_DESIGN_QA_20261207.mjs). All exact records updated in place, no second skill catalogue or progress ledger. 0/36 branches accepted; approval ballot required.

- Complete exact 183 IDs and 160 unchanged source routes: PASS (offline)
- 32 trainable families and three derived innate families; four derived common nodes: PASS (offline)
- Every damage node preserves selected Grandmaster endpoint relative to explicit candidate base: PASS (offline)
- All target cap/range/radius/projectile and hit-budget source unchanged: PASS (offline)
- Only explicit ten Sát A/B node base/CD rebalances, no Human change: PASS (offline)
- A/B packet/CD pair sum conserved; A stronger hit, B better coefficient/CD: PASS (offline)
- Only seven Thiết Bích guard forms duration ×1.2, no mastery duration stack: PASS (offline)
- All guard and mobility utility bounded independently: PASS (offline)
- 14 offensive ult forms checked; no impossible escape from blocked path: PASS (offline)
- All candidate default-speed open cases can evade even at max modeled haste with ≤0.75s existing commitment: PASS (offline)
- Candidate improves open-path counterplay; blocked cases retain danger: PASS (offline)
- Guard per-source expiry, marginal attribution, lethal overkill and unrelated shield: PASS (offline)
- Hộ reflect passive04 ordinary, passive05 ultimate, never both, no proc/dot/unknown reflection: PASS (offline)
- Every 15-form build has no overlapping learned passive family on same channel/context: PASS (offline)
- Contextual guard passive residual ≥85% pre-mastery contribution: PASS (offline)
- AI priority fixtures: no double action, no late guard, no overkill, no forced waste after 8s: PASS (offline)
- 183 form eligibility fixtures reject unowned/wrong derived form and cross-owner rare receipt: PASS (offline)
- Two proposed guard rare routes remain HOLD; exact same parent, effect, 40, raw2500, no price approval: PASS (offline)
- Credit first cast not full cadence; repeated root/replay idempotent; late elapsed capped: PASS (offline)
- XP curve monotonic, exact 1–100; raw gate 2500 not family XP: PASS (offline)
- Every non-innate successor shares exact family ledger; no XP reset or duplicate grant: PASS (offline)
- All source and candidate separated; no runtime or VFX approval: PASS (offline)


## 11. TOTAL REALM CULTIVATION DEEP DESIGN — realm-first research

2026-12-07 ICT. Inherits `af3f063f`; source `435f31294bcc36755d8fc9fb0c15d573d6036332`. Owner requested depth, NOT FINAL. [Exact 60-realm crosswalk and QA](TMB_GRANDMASTER_SWORD_REALM_DEPTH_20261207.json) / [reproducible model](TMB_GRANDMASTER_SWORD_REALM_DEPTH_20261207.mjs). Reuse the existing 183 node manifests and prior §10 review. No new skill ID, skill slot, EXP bar, gameplay, Save, Core/EXP/Boss/+25, economy, VFX or CI edits, no main merge. M01–M14 and selected Grandmaster ×3.5/6/8 p1.35 unchanged; remaining M15–22 and explicit §10 deltas still pending.

### 11.1 Ontology and real progression

Realm gives foundation and potential, technique gives actual cultivated path, skill gives action, mastery gives family competence, thần thông is an optional earned application of existing action, Đại Đạo is recognition of actual history. Kỹ→Khí→Ý→Tâm→Tướng→Vực→Tắc→Đạo is vocabulary, NOT eight new stats. Early R1 ranged/circle/ultimate routes remain legal. 30 Tu Vi and 30 Body×10 floors independent. R1–10 future A/B training preferences only; R11 learned Tiên lineages; R21 learned Thần/rare; R25/29 actual techniques II/III; R15/18/21 new bounded applications proposed below. Many realms consolidate rather than generate mechanics. No mandatory mastery100 or Body equality to reach next realm. Exact same family, actual ownership and raw R24 gate preserved. One main job, one Warehouse, 12 slots + derived innate, 1 main+2 aux.

### 11.2 All 30 Tu Vi realms — six paths

| Realm | Qualitative cultivation | Vân Du | Kiếm Trận | Đoạn Ảnh | Tĩnh Phong | Thiết Bích | Hồi Kiếm |
|---|---|---|---|---|---|---|---|
| 1 Phàm Nhân | Kỹ — nhập môn; one founder, learn only actual source; no mandatory full kit. | Đánh đích gần, giữ tầm. | Quan sát cụm, chưa học thì dùng thường kỹ. | Đòn đủ sát thương, không lãng phí. | Nhịp đánh và hồi chiêu. | Tự hộ nếu đã học; nếu không, né nguy. | Phản công chủ động khi còn đích. |
| 2 Luyện Khí | Khí — dẫn linh lực vào packet; R1 already has ranged/AoE routes, no retroactive gate. | Phi Kiếm đúng tầm và độ trễ. | Kiếm Vũ đúng tâm cụm. | Kiếm khí không xuyên DEF. | Nhát nhẹ xen thường kỹ. | Guard đúng lúc có đòn đến. | Phản thế là active riêng. |
| 3 Trúc Cơ | Cơ — ổn định và chọn Chủ Đạo; actual Kiếm Mạch/Tâm Pháp; A/B not equipped before R11. | Ưu tiên địch đe dọa ally. | Chọn cụm ≥2, fallback đơn. | Nhát nặng khi đích ổn định. | Đạp Kiếm đúng path. | Giữ HP khi bị uy hiếp. | Đánh trả kẻ còn trong tầm. |
| 4 Tử Phủ | Phủ — điều phối nhiều luồng; choose geometry and action commitment, no extra resource. | Tuyến qua địch áp sát. | Tối đa đích thật trên tuyến. | Quét tuyến mở đường. | Chọn nhát nhanh nếu nhát nặng lãng phí. | Phủ nhóm cùng party. | Đánh tuyến khi guard dư. |
| 5 Kim Đan | Đan — bản mệnh; existing equipped sword/technique/artifact, no second weapon or automatic bind. | Đầu tư áp lực từ xa, không bắt buộc bảo vật. | Tối ưu cụm và vị trí đội. | Kiếm công phù hợp nhát nặng. | So kiếm/crit/nhịp hợp pháp. | Ưu tiên HP/DEF/hộ tâm. | Phản công cân bằng tự hộ. |
| 6 Nguyên Anh | Anh — thần thức định đích; observe committed geometry and real threat, not omniscient radar. | Đích còn sống sau chiêu trước. | Tâm đã commit không tự đuổi địch. | Địch đã commit, chọn cửa sổ. | Tiếp cận hợp lệ rồi nối nhịp. | Guard tới trước impact. | Kẻ vừa đánh mình nếu còn tầm. |
| 7 Hóa Thần | Thần — kiếm ý; contextual mastery/passives and contribution, not Kiếm Ý bar. | Áp lực đơn đích. | Crit trên cụm phù hợp. | Outgoing nhát nặng đúng scope. | Cadence thường kỹ và recovery. | Phối hợp guard đội thật. | Reflect actual mitigation only. |
| 8 Luyện Hư | Hư — hư thực và không gian; path and counterplay, not wall bypass. | Tiếp cận/thoát theo path. | Hướng tuyến, địch bước ngang thoát. | Chấp nhận hụt dấu chém. | Tàng Phong không sinh hit. | Hộ nếu không thể né. | Không phản cú đã né. |
| 9 Hợp Thể | Hợp — hợp kiếm và tâm pháp; 12 slots, 1 main+2 aux, unique effect channels. | Nhịp cast/CD phi kiếm. | Tách AoE và ultimate. | Crit nhẹ/nặng không guarantee. | Cadence/burst không trùng scope. | Guard theo incoming context. | Tách reflect thường/ult. |
| 10 Đại Thừa | Đại Thừa — viên mãn Nhân; prepare ascension without mandatory Lv100 or invented boss. | Vạn Kiếm cứu viện đúng tâm. | Vạn Kiếm cụm, cap gốc. | Nhất Kiếm cam kết, không execute. | Đánh khi đích ổn định. | Thiên Cương đúng party. | Hộ/reflect hữu hạn. |
| 11 Nhân Tiên | Tiên — actual learned A/B; derived common higher moves only when legal loadout; family mastery retained. | Tầm nguồn A và cứu viện. | Circle/line tối đa đích thật. | Đoạn Ảnh nhát nặng. | Tĩnh Phong nhịp ổn định. | Thiết Bích đề xuất hộ ally. | Hồi Kiếm ưu tiên self/return. |
| 12 Địa Tiên | Địa — dùng địa thế; Body12 Pháp Thân separate. | Vị trí cứu viện hợp lệ. | Tuyến ở lối hẹp. | Đòn mở đường qua tuyến. | Thân pháp qua path thật. | Cụm đồng đội hợp lệ. | Self guard khi bị dồn. |
| 13 Thiên Tiên | Thiên — chính xác khi mục tiêu di động; no heaven-force stat by name. | Đích nguy hiểm không nhất thiết gần nhất. | Vùng còn đích ở impact. | Chờ đòn commit thật. | Tránh overkill có pending hit. | Hộ kịp và cải thiện thật. | Phản công khi actor rảnh. |
| 14 Chân Tiên | Chân — ổn định Tiên thần thông via owned technique/gear/mastery. | Giữ nhịp xa đúng cast. | Điều tiết CD vùng. | Nhát nặng đúng outgoing. | Thường kỹ giữa active. | Hộ đúng incoming lớn. | Reflect ult, không DoT. |
| 15 Huyền Tiên | Tướng — R15 optional alternate manifestations of existing ultimate; no summon. | Neo cứu viện ally, cap1. | Chọn tâm ground cố định. | Chậm nhát theo guard expiry đã quan sát. | Hủy khi đích vô hiệu, mất CD. | Hộ một ally dài hơn. | Tự hộ dài hơn, mất phủ nhóm. |
| 16 Kim Tiên | Kim — củng cố bản mệnh; gear/profession/time decisions, no stat duplication. | Chọn đòn đơn tránh lãng phí cụm. | Tempo vùng đúng nhịp. | Kiếm nặng và commitment. | Cadence qua gear hợp lệ. | So gear phòng thủ và guard. | Reflect đúng owner và gear factor. |
| 17 Thái Ất Kim Tiên | Thái Ất — phối hợp thần thông in party ≤6, no parallel action. | Đích đang uy hiếp Hộ. | Tuyến theo cụm thật. | Nhát nặng đúng cửa sổ đội. | Tuyến trong lúc địch dịch chuyển. | Hộ tối đa cap3 đúng party. | Phản công địch đánh tuyến trước. |
| 18 Đại La Kim Tiên | Vực — R18 only two actual zone alternatives; others retain own identity. | Không buộc sở hữu Vực, cứu viện linh hoạt. | Vực cố định, một pulse sau cảnh báo. | Dấu chém đích, không aura execute. | Đọc/né dấu vùng, giữ nhịp. | Hộ Vực bảo hộ người thật trong vùng. | Self guard linh hoạt không đứng vùng. |
| 19 Tiên Vương | Vương — định thế; counterplay before law. | Đích tách khỏi vùng vẫn uy hiếp ally. | Không mở Vực vào cụm sắp tản. | Ép lựa chọn rời tầm hoặc chịu nhát. | Đọc cảnh báo rồi commit. | Đặt hộ vùng khi đội cần giữ vị trí. | Không phản proc phản. |
| 20 Tiên Đế | Đế — cực hạn Tiên, prepare Thần Kiếp while keeping earned forms. | Tướng cứu viện đúng tầm. | Vực đối diện cụm/tản. | Dấu chém quyết định. | Hủy hợp lệ không refund. | Vực hộ đội có expiry. | Tướng phản công không đòi rare. |
| 21 Thần Nhân | Tắc — R21 bounded optional law and actual divine I; rare only earned, Hộ rare HOLD. | Ngự Tắc tái neo một lần. | Trấn Tắc pulse sớm đủ điều kiện. | Phá Tắc đổi ratio lấy tương tác guard hữu hạn. | Định Tắc dịch dấu đúng đích một lần. | Khế Tắc chuyển lượt hộ chưa dùng. | Hồi Tắc hoãn đúng một reflect. |
| 22 Chân Thần | Chân Thần — stabilize negative conditions, not new multiplier. | Ally ngoài range thì không tái neo. | Địch rời Vực, chấp nhận miss. | Guard đổi root thì không relief. | Đích chết hủy, không retarget. | Lượt hộ đã dùng không chuyển. | Không HP saved thì không reflect. |
| 23 Thiên Thần | Thiên Thần — integrate modes as alternatives, not cumulative buffs. | Tướng hoặc Ngự Tắc. | Vực cố định hoặc Trấn Tắc. | Tướng hoặc Phá Tắc. | Hủy Tướng hoặc Định Tắc. | Hộ Vực hoặc Khế Tắc. | Reflect ngay hoặc hoãn. |
| 24 Thần Quân | Thần Quân — interact with rules without overriding actual source. | Single khi cụm tản. | Line khi không giữ vùng. | Phá chỉ đúng learned guard, không DEF. | Né bằng path thay cho tái neo vô ích. | Guard mạnh giữ expiry riêng. | Hoãn reflect nếu có ích. |
| 25 Thần Vương | Vương — actual technique divine II source at R25, not extra skill generation. | Ưu tiên cứu viện theo threat thật. | Pulse sớm chỉ khi giá trị. | So Phá và nhát gốc trên guard. | Đích đứng yên không cần tái neo. | Chọn giữ vùng hay chuyển hộ. | So trả lực ngay/hoãn. |
| 26 Thần Hoàng | Hoàng — unify specialty and investment focus. | Single vs signature ultimate. | Hiệu quả AoE theo địa hình. | Nhát nặng/burst và overkill. | Nhịp kéo dài, địch yếu. | HP thực bảo toàn. | Ordinary/ultimate reflect. |
| 27 Thần Đế | Đế — master the identity in solo/party/30 hunters, no actor/VFX spam. | Giữ đích cứu viện đúng tầm. | One root/one pulse. | Cap1 dù Tướng lớn. | Tái neo giữ warning. | Per-recipient cap/expiry. | Hoãn bị hủy khi owner/target mất. |
| 28 Thần Tôn | Tôn — vượt giới hạn hữu hạn through tactics; no immunity. | Giữ khoảng cách khi địch mạnh hơn. | Vực chỉ lợi khi địch còn hình học. | Phá không bỏ HP/DEF. | Rút khỏi đòn không sống nổi. | Hộ không cứu mọi overkill. | Reflect actual HP saved only. |
| 29 Hỗn Độn Thần | Hỗn Độn — actual divine III source R29, rare may have been earned since R21. | Rare Vân Du nếu exact receipt. | Rare Kiếm Trận vẫn one pulse. | Rare Đoạn Ảnh source/explicit candidate ratio. | Rare Tĩnh Phong giữ warning. | Missing rare guard: use ordinary divine. | Missing rare guard: no free grant. |
| 30 Sáng Thế Chủ | Đạo — optional Chứng Đạo recognition from actual history, not R30 admission or XP. | Cứu viện hợp lệ. | Hình học/pulse thật. | Nhát quyết định đúng thời cơ. | Nhịp và sống sót. | HP bảo toàn cho đội. | Mitigation/reflect thật. |

| Realm | Candidate acceptance situation (not a gate or reward) |
|---:|---|
| 1 | Actual one-person hunt/return and learned ownership, no free skills. |
| 2 | Check target inside/outside real range; VFX is not extra hit. |
| 3 | Compare three branches at same Core and gear, no forced specialization. |
| 4 | Off-line/dead targets excluded, one action per actor. |
| 5 | Compare legal equipped gear and actual paid acquisition; no new item. |
| 6 | Moving/dead target can miss; never free retarget. |
| 7 | Different context benefit; prior contextual passive proposals not implemented. |
| 8 | Blocked path denies completion; no imaginary practice. |
| 9 | Check actual equipped ownership and source flags; no double stat scaling. |
| 10 | Full EXP and owner action; proposed trial separate from locked chance. |
| 11 | Switch legal owned A/B outside encounter, no CD/mastery reset or auto-grant. |
| 12 | Same map open/blocked geometry; no added range or free terrain bonus. |
| 13 | Measure miss/overkill/guard timing, not passive automatic growth. |
| 14 | Technique effects flag false; verify actual effects separately. |
| 15 | Six T15 candidates below; exact owned form/main/proven earning required; baseline selectable. |
| 16 | Paid BOM, equipped source, removing gear removes its effect; +25 unchanged. |
| 17 | Compare full-offense vs mixed party with real contribution/survival, not loot bonus. |
| 18 | V18 candidates finite, no persistent aura or formation replacement. |
| 19 | Geometry/commitment tests; no new law before R21. |
| 20 | Proposed authentic trial before owner roll, no new required mastery/Body equality. |
| 21 | Six L21 below: one mode/root, ordinary nonboss only, no Core/DEF/Boss override. |
| 22 | Negative cases and dedup root; no forced effect. |
| 23 | Choose one per committed root; no stacked Tướng/Vực/Tắc. |
| 24 | Unknown incoming type/other stronger guard/Boss: do not force law. |
| 25 | Prerequisite/24 practices/actual quote and completed study; no free stage scalar. |
| 26 | Compare Lv40/80/100 at same actual gear, no generic age buff. |
| 27 | Event budget and 6-party/30-world benchmark required, not measured native. |
| 28 | Test 1–3 realm gaps on independent tracks; no guaranteed wins. |
| 29 | Stage III predecessor and paid route, no new Hỗn Độn skill or delayed rare gate. |
| 30 | Optional candidate main III + signature mastery100 + authentic contribution; no generic reward/stat, no R31. |

Crosswalk references exact node IDs and source technique prerequisites, not auto-grants. All 183 existing IDs indexed including 160 exact declared routes, 15 innate derived, four higher common moves derived, two missing Hộ guard rare routes HOLD. Human still legal after ascension, not reset. No separate mastery for innate. No A/B mix or switching reset.

### 11.3 All 30 independent Body realms

Body≠Thể Chất. Locked Core HP/DEF/ATK 90/7/3 part times G, versus Tu Vi 100/12/20. Equal tracks give Body 47.37% HP, 36.84% DEF, 13.04% ATK. Endurance is smooth recommendation: match18h, −3 realms10.42h, +1 realm21.6h, body cap22h and ordinary final24h with eligible support. Body does not supply skill admission, true damage, free speed or lifespan by name. One eligible natural Body source per minute; actual paid Rèn Thân 1500/min, 1LT/min and slot; production250/expedition750 reference anchors only. No double reward, no idle-body gain. F1 `CONTENT_AVAILABLE=false` is metadata; actual F2 gate `_content_ready` uses early-body source or later EconomySystem.body_gate_source_available registry/market/flag predicate. Cannot claim all high gates unavailable from old F1 docs or all live from predicate. All 29 exact recipes below, actual funding/available stock/receipt and one Warehouse required; deterministic no RNG/pity, no equality or fake resource. Source material/seal rows remain unchanged.

| Realm | Development | Ngự | Sát | Hộ | Exact outgoing gate requirement | Proof / boundary |
|---|---|---|---|---|---|---|
| 1 Phàm Thân | Thân phàm | Đánh xa khi yếu | Không cố tanker | Hộ đúng nguồn | thanh_linh_thao ×12; tinh_lang_bi ×4 | Core1.1, no idle Body gain |
| 2 Luyện Bì | Luyện da chịu va chạm | Giữ tầm nhờ HP | Chịu nhát thường | Hộ khi cần | thanh_linh_thao ×18; tinh_lang_bi ×5 | Only Body Core changes, no free physical resist |
| 3 Luyện Nhục | Cơ nhục phát lực | Basic uses Body ATK | Combined ATK once | Phản công khi đủ HP | thanh_linh_thao ×24; tinh_lang_bi ×6 | No extra ATK multiplier |
| 4 Dịch Cân | Gân chuyển lực | Path hợp lệ | Áp sát theo đường | Giữ vị trí hợp lệ | tu_van_thao ×12; linh_tuy ×1 | No speed by realm name or teleport |
| 5 Đoán Cốt | Cốt chịu trọng kích | Chịu địch áp sát | Chịu đòn trả khi commit | Nền HP/DEF cho guard | tu_van_thao ×16; linh_tuy ×2 | Major Body change preserves HP ratio |
| 6 Thông Mạch | Mạch vận lực | Nhịp expedition | Chọn Rèn Thân hoặc học | Giữ hồi phục thực | tu_van_thao ×24; linh_tuy ×3 | One natural Body source/minute |
| 7 Tôi Tạng | Tạng phủ chịu tải | Rút trước HP thấp | Chữa thương sau săn | Phối hợp healer/guard | huyet_linh_sam ×12; huyet_thu_tinh_huyet ×3 | No automatic injury cure |
| 8 Luyện Huyết | Huyết khí và sức bền | Phiên săn hợp lý | Không hiến HP/thọ tự động | Phục hồi qua nguồn thật | huyet_linh_sam ×16; huyet_thu_tinh_huyet ×4 | Luyện Huyết ≠ Hoán Huyết |
| 9 Khai Khiếu | Khiếu phát huy chuyên môn | Talent đúng kênh | Phối hợp Body/Tu Vi | Gear sống sót | huyet_linh_sam ×22; huyet_thu_tinh_huyet ×6 | No new foundation stat |
| 10 Linh Thân | Linh Thân, cực hạn Nhân | Đi map hợp lệ theo viability | Chuẩn bị cổng Kim Thân | Không buộc Đại Thừa | huyet_linh_sam ×32; huyet_thu_tinh_huyet ×8; an_nhan_gioi ×1 | Group C + Nhân seal, real acquisition |
| 11 Kim Thân | Kim Thân, thể Tiên | Low Tu Vi retains Human | High Body not Tiên skill grant | Trụ tuyến không free state | kim_cot_thao ×12; linh_thu_cot_ngoc ×3 | Separate gate group D |
| 12 Pháp Thân | Pháp Thân same actor | Kiếm Thân đổi evasion lấy guard | Chịu đòn khi tiếp cận nhưng mất né | Max-overlap with actual guard | kim_cot_thao ×16; linh_thu_cot_ngoc ×4 | B12 independent candidate, not auto-granted |
| 13 Huyền Thân | Huyền Thân tinh tế | So né ngắn/guard dài | Không bật nếu né được đòn nặng | Giữ guard mạnh đang có | kim_cot_thao ×20; linh_thu_cot_ngoc ×5 | Measure actual HP loss; no duration from name |
| 14 Thánh Khu | Thánh Khu chịu tải thần thông | Không bỏ né vì HP cao | Commit khi đủ survival | Guard hữu hạn | kim_cot_thao ×24; linh_thu_cot_ngoc ×6 | No free skill from Body realm |
| 15 Tiên Khu | Tiên Khu thích ứng Tiên thuật | Kết hợp Tướng nếu Tu Vi/nguồn hợp lệ | Low Tu Vi uses Human | Tướng/Thân distinct state | tien_tuy_lien ×12; tien_thu_chan_cot ×3 | Body15 not TuVi15 requirement |
| 16 Chân Thân | Chân Thân củng cố bản mệnh | Dùng gear cũ legal | Bảo toàn đầu tư kiếm | Giữ tỷ lệ HP | tien_tuy_lien ×16; tien_thu_chan_cot ×4 | No baked Core/flat gear |
| 17 Bất Hoại | Bất Hoại không bất tử | Vẫn rút khỏi đòn mạnh | Windup still vulnerable | Residual positive | tien_tuy_lien ×22; tien_thu_chan_cot ×6 | HP0/injury authority unchanged |
| 18 Thái Ất Kim Thân | Thái Ất chịu tải vùng | Ra/vào vùng thật | Bỏ commitment only authorized | Hộ đội hình hợp lệ | bat_hoai_tuy_dich ×14; dai_la_kim_cot ×4 | Body18 doesn't grant Vực |
| 19 Đại La Kim Thân | Đại La thích ứng vùng | Rút theo path | Sống nhờ HP/DEF | Giữ đội trong vùng | bat_hoai_tuy_dich ×20; dai_la_kim_cot ×6 | No free effect immunity |
| 20 Đế Thân | Đế Thân cực hạn Tiên | Chuẩn bị nhóm F/Ấn Tiên | Không buộc Tu Vi20 | Reserve stock | bat_hoai_tuy_dich ×30; dai_la_kim_cot ×9; an_tien_gioi ×1 | Deterministic gate, missing items no mutation |
| 21 Thần Khu | Thần Khu nền thể Thần | Tu Vi thấp vẫn hợp lệ | Không auto Tắc | Kiếm Thân budget same | than_mach_tinh ×12; than_thu_cot ×3 | No cross-track gate |
| 22 Thần Cốt | Thần Cốt chịu thần lực | HP/DEF trước packet lớn | Đỡ lực trả qua DEF | Guard đúng đòn | than_mach_tinh ×16; than_thu_cot ×4 | No extra damage reduction from name |
| 23 Thần Mạch | Thần Mạch liên tục vận lực | Lịch expedition | Paid Rèn Thân có slot | Quay về làm việc | than_mach_tinh ×20; than_thu_cot ×5 | One source/minute, fixed XP not scaled |
| 24 Thần Tạng | Thần Tạng duy trì thần lực | Hồi HP thực | Không spam nhát nếu thiếu phục hồi | Ưu tiên thuốc/care | than_mach_tinh ×24; than_thu_cot ×6 | No generic regen |
| 25 Thần Tủy | Thần Tủy căn cơ | Không tự học Thần II | No higher skill grant | Survival not lifespan grant | than_mach_tinh ×30; than_thu_cot ×8 | Thể Chất remains separate |
| 26 Thần Khiếu | Thần Khiếu chính xác | Đọc path | Chọn commitment an toàn | Né hoặc Kiếm Thân | hon_don_tuy_hoa ×12; bat_diet_than_cot ×3 | No free crit/speed |
| 27 Thần Thể | Thần Thể hoàn thiện | Endurance/hậu cần | So build lệch trục | Party survival | hon_don_tuy_hoa ×18; bat_diet_than_cot ×5 | 22h body cap, 24h ordinary final |
| 28 Bất Diệt Thần Thể | Bất Diệt Thần Thể hữu hạn | Retreat/life care | Lethal hit still lethal | Không miễn tử | hon_don_tuy_hoa ×24; bat_diet_than_cot ×7 | Ghost/thọ canon; no free revive |
| 29 Hỗn Độn Thần Thể | Hỗn Độn Thần Thể | Nhóm H/Ấn Thần | No Tu Vi29 gate | Allocate actual stock | hon_don_tuy_hoa ×32; bat_diet_than_cot ×10; an_than_gioi ×1 | Exact 32/10/1 final gate, source proof needed |
| 30 Sáng Thế Thần Thể | Sáng Thế Thần Thể endpoint | Body30/low Tu Vi valid | No prestige | HP/guard finite | 30.10 endpoint | 30.10 endpoint, no automatic immortality |

### 11.4 Advanced mechanics proposal — same root, optional, real tradeoff

All 15 proposals HOLD; no registered skill IDs created. Prior ordinary §10 contract remains available, no lower skill removed. Admission requires actual legal form and compatible main for Tu Vi modes, exact track anchor, and future proved mode earning through existing learning/history authority. No approved price or source. Choose before commit; one Tướng/Vực/Tắc mode per action root, not stack. No Boss change, no new enemy AI; alternates nonboss-only pending explicit scope. Same .25 step and world factor1.5 once. Root IDs, actual targets, duration, cancellation and settlement require future native/Save validation. Body12 alternative only shares ordinary max-overlap mitigation, no double evasion. Each proposed mode has exact original node references in JSON.

#### B12 — Kiếm Thân / Pháp Thân
body R12; OWNER_STATE; HOLD.
- Mechanic: Replace this mobility root's evasion with 20% mitigation for 2s from legal path start; no other evasion removed, no extra action or shield.
- Cost / counterplay: Same mobility CD and route; max-overlap guard. Lose complete evasion for this root; useful vs sustained pressure, worse vs early heavy hit.
- Lifecycle: Cancel/death/expiry; no additional reflection eligibility; Body12 and legal common mobility, no Tu Vi equality.
- Admission: Body12, actual legal mobility, future earned understanding and owner approval; independent Tu Vi
- Existing source nodes: tmb.skill.sword.mobility.human, tmb.skill.sword.mobility.immortal.base, tmb.skill.sword.mobility.divine.base.

#### T15-VA — Hộ Kiếm Tướng
tuvi R15; CAST_MANIFESTATION; HOLD.
- Mechanic: Commit fixed center at eligible same-party ally in original range; nominate one enemy within authored circle; same target/range/radius at release, cap1.
- Cost / counterplay: Lose original cap3, no extra damage; normal enemy-centered ult remains available.
- Lifecycle: Original warning/travel/CD; ally invalid or target outside circle miss.
- Admission: actual compatible owned ultimate/main, exact lineage, future earned understanding and owner approval; R18 requires T15 knowledge; R21 appropriate earlier mode knowledge, divine I; lower forms still legal
- Existing source nodes: tmb.skill.sword.ngu_kiem.ultimate.immortal.a, tmb.skill.sword.ngu_kiem.ultimate.divine.a, tmb.skill.sword.ngu_kiem.ultimate.rare.a.

#### T15-KT — Vạn Kiếm Tướng
tuvi R15; CAST_MANIFESTATION; HOLD.
- Mechanic: Choose valid walkable ground center in original range instead of living enemy anchor; one impact, same radius/cap.
- Cost / counterplay: Empty zone can miss; no follow, range or cap increase.
- Lifecycle: Normal warning/travel/CD; death/cancel clear.
- Admission: actual compatible owned ultimate/main, exact lineage, future earned understanding and owner approval; R18 requires T15 knowledge; R21 appropriate earlier mode knowledge, divine I; lower forms still legal
- Existing source nodes: tmb.skill.sword.ngu_kiem.ultimate.immortal.b, tmb.skill.sword.ngu_kiem.ultimate.divine.b, tmb.skill.sword.ngu_kiem.ultimate.rare.b.

#### T15-DA — Trảm Tướng
tuvi R15; OWNER_COMMITTED_STATE; HOLD.
- Mechanic: At commit choose extra .25/.50/.75s delay from observed guard expiry; same nominated target/footprint; no bypass.
- Cost / counterplay: Caster locked longer, enemy more time to leave; no refund.
- Lifecycle: One release or miss, source CD from commit; no unseen future knowledge.
- Admission: actual compatible owned ultimate/main, exact lineage, future earned understanding and owner approval; R18 requires T15 knowledge; R21 appropriate earlier mode knowledge, divine I; lower forms still legal
- Existing source nodes: tmb.skill.sword.sat_kiem.ultimate.immortal.a, tmb.skill.sword.sat_kiem.ultimate.divine.a, tmb.skill.sword.sat_kiem.ultimate.rare.a.

#### T15-TP — Liễm Tướng
tuvi R15; OWNER_COMMITTED_STATE; HOLD.
- Mechanic: Once before impact, cancel only when nominated target invalid/outside committed footprint; no hit, original CD fully spent, .75s recovery.
- Cost / counterplay: Avoid useless lock, lose attack; cannot free-cancel to dodge when target valid.
- Lifecycle: Cancel or one normal release, no same-step extra cast.
- Admission: actual compatible owned ultimate/main, exact lineage, future earned understanding and owner approval; R18 requires T15 knowledge; R21 appropriate earlier mode knowledge, divine I; lower forms still legal
- Existing source nodes: tmb.skill.sword.sat_kiem.ultimate.immortal.b, tmb.skill.sword.sat_kiem.ultimate.divine.b, tmb.skill.sword.sat_kiem.ultimate.rare.b.

#### T15-TB — Hộ Tướng
tuvi R15; OWNER_GUARD_STATE; HOLD.
- Mechanic: Choose one threatened eligible same-party recipient, same guard power; duration 1.25× raw source replacing (not stacking) prior A×1.2 proposal.
- Cost / counterplay: Lose group cap for longer single guard; no shield capacity or heal.
- Lifecycle: Independent expiry; stronger existing guard wins.
- Admission: actual compatible owned ultimate/main, exact lineage, future earned understanding and owner approval; R18 requires T15 knowledge; R21 appropriate earlier mode knowledge, divine I; lower forms still legal
- Existing source nodes: tmb.skill.sword.ho_kiem.ultimate.immortal.a, tmb.skill.sword.ho_kiem.ultimate.divine.a, tmb.skill.sword.ho_kiem.ultimate.rare.a.

#### T15-HK — Phản Tướng
tuvi R15; OWNER_GUARD_STATE; HOLD.
- Mechanic: Self-only guard, same power, duration 1.25× raw source; own learned context reflect only.
- Cost / counterplay: Lose group coverage; opponent can wait or hit another ally.
- Lifecycle: Independent expiry; no reflect without actual prevented HP.
- Admission: actual compatible owned ultimate/main, exact lineage, future earned understanding and owner approval; R18 requires T15 knowledge; R21 appropriate earlier mode knowledge, divine I; lower forms still legal
- Existing source nodes: tmb.skill.sword.ho_kiem.ultimate.immortal.b, tmb.skill.sword.ho_kiem.ultimate.divine.b, tmb.skill.sword.ho_kiem.ultimate.rare.b.

#### V18-KT — Vạn Kiếm Vực
tuvi R18; FINITE_COMMITTED_ZONE; HOLD.
- Mechanic: Fixed source-radius zone announced at commit, exactly one pulse at t=6s only if required warning/travel completed; reject mode if earliest release exceeds6s. Caster locked.
- Cost / counterplay: Control space through threat, longer escape and commitment; no DoT, summon or additional target/ratio.
- Lifecycle: One pulse then clear; death/cancel/encounter end, CD from commit.
- Admission: actual compatible owned ultimate/main, exact lineage, future earned understanding and owner approval; R18 requires T15 knowledge; R21 appropriate earlier mode knowledge, divine I; lower forms still legal
- Existing source nodes: tmb.skill.sword.ngu_kiem.ultimate.immortal.b, tmb.skill.sword.ngu_kiem.ultimate.divine.b, tmb.skill.sword.ngu_kiem.ultimate.rare.b.

#### V18-TB — Thiên Cương Hộ Vực
tuvi R18; FINITE_PROTECTION_ZONE; HOLD.
- Mechanic: Fixed valid circle after normal release, same guard power, prior candidate raw duration×1.2. Max3 distinct same-party recipients, only while inside; exit removes only this root, no reentry refresh.
- Cost / counterplay: Ordinary guard persists on movement and may be better; no capacity shield or periodic XP.
- Lifecycle: End at original expiry or owner death/encounter; no regrant.
- Admission: actual compatible owned ultimate/main, exact lineage, future earned understanding and owner approval; R18 requires T15 knowledge; R21 appropriate earlier mode knowledge, divine I; lower forms still legal
- Existing source nodes: tmb.skill.sword.ho_kiem.ultimate.immortal.a, tmb.skill.sword.ho_kiem.ultimate.divine.a, tmb.skill.sword.ho_kiem.ultimate.rare.a.

#### L21-VA — Ngự Tắc
tuvi R21; BOUNDED_REANCHOR; HOLD.
- Mechanic: Move rescue anchor once ≤1 cell to same ally's valid position, original enemy and cap1; >=1.5s warning after update, deadline extension≤1s; else deny.
- Cost / counterplay: Longer commitment, smaller cap, still miss; no retarget/teleport.
- Lifecycle: Same one root/CD, update before deadline only.
- Admission: actual compatible owned ultimate/main, exact lineage, future earned understanding and owner approval; R18 requires T15 knowledge; R21 appropriate earlier mode knowledge, divine I; lower forms still legal
- Existing source nodes: tmb.skill.sword.ngu_kiem.ultimate.divine.a, tmb.skill.sword.ngu_kiem.ultimate.rare.a.

#### L21-KT — Trấn Tắc
tuvi R21; BOUNDED_ZONE_TRIGGER; HOLD.
- Mechanic: Same fixed Vực, choose one pulse at first step with ≥2 real eligible targets AFTER full normal warning/travel; otherwise original 6s pulse.
- Cost / counterplay: May fire early on two instead of later bigger cluster; same radius/cap/ratio.
- Lifecycle: Clear after one pulse; death/cancel/expiry; no refund.
- Admission: actual compatible owned ultimate/main, exact lineage, future earned understanding and owner approval; R18 requires T15 knowledge; R21 appropriate earlier mode knowledge, divine I; lower forms still legal
- Existing source nodes: tmb.skill.sword.ngu_kiem.ultimate.divine.b, tmb.skill.sword.ngu_kiem.ultimate.rare.b.

#### L21-DA — Phá Tắc
tuvi R21; ONE_PACKET_GUARD_INTERACTION; HOLD.
- Mechanic: Visible exact learned guard root at commit. +1s warning; use 0.90 ordinary Grandmaster packet ratio as explicit mode tradeoff. If same root active at impact, reduce only its reduction by min(.10,.20×power) for this hit, max with other guard; no DEF/scripted/Boss bypass.
- Cost / counterplay: Worse vs weak/unguarded; longer warning. Against .55 learned guard, ordinary .45 residual vs .90×.55=.495 (10% relative), no raw cap change.
- Lifecycle: One direct packet; if root changed no relief, tradeoff remains; no permanent status strip.
- Admission: actual compatible owned ultimate/main, exact lineage, future earned understanding and owner approval; R18 requires T15 knowledge; R21 appropriate earlier mode knowledge, divine I; lower forms still legal
- Existing source nodes: tmb.skill.sword.sat_kiem.ultimate.divine.a, tmb.skill.sword.sat_kiem.ultimate.rare.a.

#### L21-TP — Định Tắc
tuvi R21; BOUNDED_REANCHOR; HOLD.
- Mechanic: Move committed footprint once ≤1 cell to SAME nominated living target, original range/valid position; >=1.5s new warning and extension≤1s; no retarget.
- Cost / counterplay: Longer exposure and still miss; replaces T15 cancel mode.
- Lifecycle: One release, same root/CD.
- Admission: actual compatible owned ultimate/main, exact lineage, future earned understanding and owner approval; R18 requires T15 knowledge; R21 appropriate earlier mode knowledge, divine I; lower forms still legal
- Existing source nodes: tmb.skill.sword.sat_kiem.ultimate.divine.b, tmb.skill.sword.sat_kiem.ultimate.rare.b.

#### L21-TB — Khế Tắc
tuvi R21; BOUNDED_GUARD_ASSIGNMENT; HOLD.
- Mechanic: Choose ordinary circle variant, not T15 or V18. Initially ≤2 recipients; once remove unused guard grant (zero actual mitigation) and assign remaining original expiry to eligible new same-party ally in original range/circle. ≤3 distinct recipients ever served.
- Cost / counterplay: Sacrifice first coverage for spare cap; old recipient loses root; cannot transfer used grant or extend time.
- Lifecycle: Same power/expiry; owner death/encounter clear.
- Admission: actual compatible owned ultimate/main, exact lineage, future earned understanding and owner approval; R18 requires T15 knowledge; R21 appropriate earlier mode knowledge, divine I; lower forms still legal
- Existing source nodes: tmb.skill.sword.ho_kiem.ultimate.divine.a, tmb.skill.sword.ho_kiem.ultimate.rare.a.

#### L21-HK — Hồi Tắc
tuvi R21; ONE_DEFERRED_EXISTING_REFLECT; HOLD.
- Mechanic: Instead of immediate reflect, reserve one actual defender-owned root amount, same eligible ratio≤.30 before gear; deliver once to original attacker at first valid step after observed guard expires, ≤3s and before protection expiry. If still guarded at deadline use normal settlement, invalid cancels.
- Cost / counterplay: Delay risks lost target/death; unrelated roots use ordinary immediate profile when slot occupied, never replay reserved root; no extra proc.
- Lifecycle: Same attacker/root, no recursion/lifesteal; no carry to next encounter.
- Admission: actual compatible owned ultimate/main, exact lineage, future earned understanding and owner approval; R18 requires T15 knowledge; R21 appropriate earlier mode knowledge, divine I; lower forms still legal
- Existing source nodes: tmb.skill.sword.ho_kiem.ultimate.divine.b, tmb.skill.sword.ho_kiem.ultimate.rare.b.

Only Kiếm Trận and Thiết Bích own candidate real finite Vực. Vân Du/Sát/Hồi have no forced domain; Formation retains specialized placement/maintenance/interaction, no autonomous Sword zone DPS. Pháp Tướng visual follows actual committed shape or same actor state; no new actor, hit, heal or damage. Pháp Tắc is explicitly a bounded change of one rule, not generic law multiplier. Phá Tắc ratio tradeoff is an explicit optional candidate, not a hidden change of selected cap. Actual mastery/gear/crit/root/guard interactions still need full trace. R25/29 deepen choice by actual learned stage; do not automatically increase effect; R30 optional Chứng Đạo proposal main III+signature family100+actual meaningful contribution, not a realm gate, stat, reward, reset or EXP.

### 11.5 Economy, source, and disciples' life — integrated causal chain

| System | Realm-first decision and exact boundary |
|---|---|
| Recruitment/one founder | R1 use existing Hall/Guidance, recruit and fund one job; no free starting capital/skill/gear or mandatory full kit. |
| Công pháp | Actual study and prerequisite, 1 main+2 aux, unique groups; 28 source effect flags false. Thông Tuệ/Linh Căn/Tư Chất/Căn Cốt only authorized channel, not generic multiplicative loop. |
| Bản mệnh at R5 | Actual equipped sword and lawful artifact/technique. design.gear.r05.weapon Kim Đan Kiếm +34.0952 ATK source; same realm aligned Core≈170.48. No new weapon/slot; no multiplying flat gear by Tiềm Lực or mastery. Thanh Phong Kiếm Ấn, Huyền Thiết Hộ Tâm Kính source r05 and Hỗn Nguyên Thần Châu r21 are authored candidates requiring real research, BOM, funding, craft and attune, not granted at level. |
| PvE | Soft map recommendation, actual route, guard/geometry and survival; maintain old map value. CI252/279 limited earned evidence, 30 high realm maps not all accepted. No loot/spawn/EXP change; Boss locked. |
| Body/logistics | Existing one Warehouse, 29 exact material gates, real production/delivery/purchase/available reservation. If missing stock, show reason and choose existing job/source, no fictional resource or rate. |
| Time/economy | 60 seconds=1 sim minute; passive Tu Vi 1000/min, Chuyên Tu×2 same source. Body one eligible source/minute. Fixed +X injection not scaled by natural factor. One primary job: hunting, Rèn Thân, study, production or mentoring; no double parallel job. No new fee or price. |
| Life/Thọ nguyên | Forecast actual remaining life against time to gate, use real thọ đan/medical/production resources; exact lifespan curve and game-year clock unresolved, no fabricated years. Major breakthrough resolves before expiry per canon; Ma/Hồn retains identity, no physical activity by assumption, lawful Thọ Đan restores if max>age, only expel removes. No immortality from Body name or mastery. |
| Sư đồ | Archive source knowledge, not personal mastery/rare ownership. Pending 2× catch-up to min(60,mentor−20), Sword mentoring consumer HOLD; no free paid training. Near đại hạn choose apprentice/handoff or Chuyên Tu, not free skill copy. |
| Save/UI/VFX | Show exact current source, eligibility, role, warning/commit, remaining duration and reason; VFX HOLD, actual Save CI252 unmodified, CI275 blocker separate. No new state/receipt schema here. |

Exact reference study chain (common + Vân Du path); these are declared direct study cost/minutes only, not complete acquisition or actual affordability:

| Technique | Required R | Practice | Contribution | LT | Minutes | Source effect |
|---|---:|---:|---:|---:|---:|---|
| Kiếm Mạch Sơ Thiên | 1 | 0 | 25 | 8 | 30 | eligibility_only |
| Ngự Kiếm Tâm Pháp | 1 | 10 | 50 | 15 | 60 | direct_damage |
| Ngự Kiếm · Vân Du · Tiên Giai | 11 | 24 | 6000 | 366 | 240 | direct_damage |
| Ngự Kiếm · Vân Du · Thần Giai I | 21 | 24 | 9000 | 2460 | 360 | direct_damage |
| Ngự Kiếm · Vân Du · Thần Giai II | 25 | 24 | 18000 | 5160 | 720 | direct_damage |
| Ngự Kiếm · Vân Du · Thần Giai III | 29 | 24 | 27000 | 12016 | 1080 | direct_damage |

Total direct listed 60,075 contribution / 20,025 LT / 2,490 minutes. Source stage III R29 requires actual prior II; rare may already be earned R21. Both missing guard rare routes remain HOLD, matching exact divine parent/effect40/raw2500/main≥3 proposal only, parity fee not approved. Existing source node costs separate, no double counting or mandatory gear replacement.

### 11.6 Breakthroughs and pace

Current source `DiscipleBreakthroughBalanceV2.VERSION=2` gives 25% for all 29 Tu Vi gates; historical `CULTIVATION_BREAKTHROUGH_V2_SPEC.md` variable table conflicts. Actual production resolver uses source table. Preserve source; report conflict for owner reconciliation; no change. Default +5pp same-gate pity, lose 10% of floor10 EXP on fail, no generic injury/HP/stamina loss; actual owner action per D03, max3 eligible pills and existing special effects separate. Minor floors auto. Body deterministic exact material+EXP transaction only. D15 ascension 10→11 and Thần Kiếp20→21 directions: propose authentic authored trial precondition before owner roll IF approved, with exact receipt and existing sources, no new mandatory boss, chance/EXP/cost/failure rule, extra realm or mastery barrier. Actual trial design/order and proof still pending. Success preserves old skill/gear/mastery/history and HP ratio, not free higher form.

Both tracks each 48,130,600,000 EXP. Source chance/pity no-pill theoretical expected attempts 3.030 per gate; expected aggregate retry XP 1,077,020,882.22 assuming default losses only. Continuous natural1000/min ≈33,424.03 days; Chuyên Tu2000/min ≈16,712.01 days; assumed effective100k/min ≈334.24 days. Body1500/min dedicated only reference 22,282.69 days and 32,087,067 LT before modifiers. Not actual measured time or economy recommendation; waits, source/duty, lifespan, injury, special effects, fixed injection and actual funds alter outcome. Existing D16 90 cases are candidate history, not reapproved rates.

| R | Enter EXP | Finish EXP | Enter day assumed100k/min | Finish day assumed100k/min | Body this realm reference1500/min days |
|---:|---:|---:|---:|---:|---:|
| 1 | 0 | 10,000,000 | 0 | 0.07 | 4.63 |
| 2 | 10,000,000 | 22,700,000 | 0.07 | 0.16 | 5.88 |
| 3 | 22,700,000 | 38,900,000 | 0.16 | 0.27 | 7.5 |
| 4 | 38,900,000 | 59,400,000 | 0.27 | 0.41 | 9.49 |
| 5 | 59,400,000 | 85,400,000 | 0.41 | 0.59 | 12.04 |
| 6 | 85,400,000 | 118,400,000 | 0.59 | 0.82 | 15.28 |
| 7 | 118,400,000 | 160,400,000 | 0.82 | 1.11 | 19.44 |
| 8 | 160,400,000 | 213,700,000 | 1.11 | 1.48 | 24.68 |
| 9 | 213,700,000 | 281,400,000 | 1.48 | 1.95 | 31.34 |
| 10 | 281,400,000 | 367,400,000 | 1.95 | 2.55 | 39.81 |
| 11 | 367,400,000 | 476,600,000 | 2.55 | 3.31 | 50.56 |
| 12 | 476,600,000 | 615,300,000 | 3.31 | 4.27 | 64.21 |
| 13 | 615,300,000 | 791,300,000 | 4.27 | 5.5 | 81.48 |
| 14 | 791,300,000 | 1,015,000,000 | 5.5 | 7.05 | 103.56 |
| 15 | 1,015,000,000 | 1,299,000,000 | 7.05 | 9.02 | 131.48 |
| 16 | 1,299,000,000 | 1,659,700,000 | 9.02 | 11.53 | 166.99 |
| 17 | 1,659,700,000 | 2,117,700,000 | 11.53 | 14.71 | 212.04 |
| 18 | 2,117,700,000 | 2,699,400,000 | 14.71 | 18.75 | 269.31 |
| 19 | 2,699,400,000 | 3,438,100,000 | 18.75 | 23.88 | 341.99 |
| 20 | 3,438,100,000 | 4,376,300,000 | 23.88 | 30.39 | 434.35 |
| 21 | 4,376,300,000 | 5,567,800,000 | 30.39 | 38.67 | 551.62 |
| 22 | 5,567,800,000 | 7,081,000,000 | 38.67 | 49.17 | 700.56 |
| 23 | 7,081,000,000 | 9,002,700,000 | 49.17 | 62.52 | 889.68 |
| 24 | 9,002,700,000 | 11,443,200,000 | 62.52 | 79.47 | 1129.86 |
| 25 | 11,443,200,000 | 14,542,700,000 | 79.47 | 100.99 | 1434.95 |
| 26 | 14,542,700,000 | 18,479,000,000 | 100.99 | 128.33 | 1822.36 |
| 27 | 18,479,000,000 | 23,478,200,000 | 128.33 | 163.04 | 2314.44 |
| 28 | 23,478,200,000 | 29,827,200,000 | 163.04 | 207.13 | 2939.35 |
| 29 | 29,827,200,000 | 37,890,400,000 | 207.13 | 263.13 | 3732.96 |
| 30 | 37,890,400,000 | 48,130,600,000 | 263.13 | 334.24 | 4740.83 |

Mastery prior H120/120/160/180/140 qualified hours still candidate. Active at .35 duty×.7 opportunity example 653.06 elapsed h/27.21 days; not earned prediction or guarantee by realm. Family100 may occur before Thần; no reset, no required all-family grind, raw gates separate. Actual event credit, no fabricated combat/offline or retroactive mastery; migration HOLD.

### 11.7 Quantified independent tracks and tradeoffs

90,000 300×300 combinations checked finite/positive/independently increasing. R15 floor1 reference without gear/crit/Tiềm Lực/technique, 3-realm gap in one track:

| Profile | Tu Vi | Body | HP / aligned | ATK / aligned | DEF / aligned | Body-only hours |
|---|---:|---:|---:|---:|---:|---:|
| aligned | 15 | 15 | 1 | 1 | 1 | 18 |
| tuvi_focus | 15 | 12 | 0.6318 | 0.8986 | 0.7136 | 10.42 |
| body_focus | 12 | 15 | 0.5908 | 0.324 | 0.509 | 18 |

Body12 candidate .20 mitigation for2s trades old .35s mobility evasion in paper example: early100+late100 damage old loss100 vs candidate160; late-pressure10+70+70+70 old210 vs candidate176. Phá Tắc weak/no guard worse, .55 guard ordinary residual .45 vs .495 alternate, no permanent status strip or bypass stronger other guard, +1s warning. Reanchor once ≤1 cell ≥1.5s warning and ≤1s extension, fixed target. Vực one pulse, Hộ cap3 unique/no reentry, Khế unused only, Hồi exact root one reflect. These are pure contract fixtures, no actual PvE results or measured gear/AI interaction.

### 11.8 Open ballot — not final acceptance

| ID | Candidate decision |
|---|---|
| RD01 | 30+30 depth and six paths, no additional skill gate on existing owned forms. |
| RD02 | Bản mệnh actual owned gear/technique; Thần Thức/Kiếm Ý = role/targeting/history, no bar. |
| RD03 | Body12 independent Kiếm Thân alternate tradeoff. |
| RD04 | Six T15 alternate Tướng manifestations tied to same ultimate. |
| RD05 | Two finite V18 domains only; Formation retains identity. |
| RD06 | Six bounded L21 laws; no stacked modes, no Boss effect. |
| RD07 | Actual source chance discrepancy to owner; trial order candidate and independent Body requirements, no new activation. |
| RD08 | R30 optional Chứng Đạo from actual history; no gate/stat/EXP/reward. |
| RD09 | After realm approval reconcile existing 183 node final_review fields and M15–22; do not redo catalogue or other schools first. |

### 11.9 Evidence and remaining limits

23/23 new offline assertions, 90,000 cross-track combinations, 180 Tu Vi lineage rows, 90 Body role examples, 183 exact node refs, 15 mode candidates. Prior 22/22 +6048 reaction fixture pairs remain separate historical design evidence. No Godot/Save/AI, actual material funding or lifecycle acceptance. 0/36 branch owner accepted. Remaining: advanced understanding source/consumer, exact candidate coefficient/contract approval, actual late-tier body/technique supply and life-year mapping, current source chance conflict, actual Core+gear+root+AI/guard/receipt testing, M15–22 and previous §10 utility/base/AI candidates. Save and all LOCK unchanged.

- 30+30 exact ordered rows and 600 floors: PASS (offline)
- 180 lineage trajectory rows exact source refs; Human prospective only: PASS (offline)
- 90 Body role scenarios, no Tu Vi equality: PASS (offline)
- 183 existing IDs, 35 families, 160 direct declarations, two missing guard rares: PASS (offline)
- 15 derived innate, four derived common forms: PASS (offline)
- 28 exact techniques and flags false; per-realm references not earlier than source: PASS (offline)
- Locked XP total and exact per-realm floor totals: PASS (offline)
- 29 Body recipes exact totals 562/143/3, seals at10/20/29: PASS (offline)
- Actual source 29×25% unchanged: PASS (offline)
- 90,000 independent track combinations positive, finite, monotonic: PASS (offline)
- Endurance 18h aligned, 22h body cap, gap−30≈10.42h: PASS (offline)
- Pity expected default attempts and loss finite: PASS (offline)
- 15 mode proposals, six Tướng, two finite Vực, six Tắc, one independent B12; exact refs: PASS (offline)
- B12 independent of Tu Vi and actual earning; high Tu Vi alone not sufficient: PASS (offline)
- T15/V18/L21 independent of Body and not auto granted: PASS (offline)
- B12 exchanges old evasion for mitigation, real tradeoff: PASS (offline)
- Reanchor once, same target/range, ≤1 cell, ≥1.5s warning: PASS (offline)
- Finite Vực/Trấn single pulse, early after full warning, can miss: PASS (offline)
- Hộ Vực same party, max3 distinct, no reentry refresh: PASS (offline)
- Phá tradeoff: weaker weak/none, limited gain .55, cannot bypass other stronger guard: PASS (offline)
- Khế transfer cap/unused/expiry: PASS (offline)
- Hồi Tắc one same-root reflect budget, no replay/recursive/dead target: PASS (offline)
- All advanced modes HOLD, no new skill or price, no automatic grant: PASS (offline)
