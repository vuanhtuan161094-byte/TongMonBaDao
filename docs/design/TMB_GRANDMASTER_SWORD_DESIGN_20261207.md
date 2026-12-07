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
