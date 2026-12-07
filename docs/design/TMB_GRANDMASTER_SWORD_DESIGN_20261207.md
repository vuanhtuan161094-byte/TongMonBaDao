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
