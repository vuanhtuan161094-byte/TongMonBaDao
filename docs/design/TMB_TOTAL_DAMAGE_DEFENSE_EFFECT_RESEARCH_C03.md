# TCR-C03 — TOTAL DAMAGE, DEFENSE & EFFECT RESEARCH
2026-12-11 ICT · Tông Môn Bá Đạo · PR72 · RESEARCH ONLY

## Resume / authority
Owner explicit C: combine damage/defense/survival with status/control/immunity/counter. Exact parent 5d51922be5062d626a7e249ec87c1058e72334bb, Draft PR72 integration/pve-p0-playable-ui-20261103. C02 scoped complete, R19 master390 unchanged. C01 G04/G05/G10/G12 and selected G06/G07/G08. Read live AGENTS, checkpoint, decision register, C02, canonical contracts and selected main/consumer paths; not complete handler or call-graph audit. 21 source/document pins, 11 comparative cards/six game families, 14 findings, six clusters, 12 school routes, source-derived arithmetic. No new skill references or approved design values.
ONE GAME, Save v5, EXP/Core/Boss/Body/+25, M17 damage envelope selected only, exact R24/P24/F29 no lifetime extension, Root OFF, native cap3, R8.1 .25/1.5, auto-pill HP<=80%/5s, ECONOMY FREEZE (separate approved work unaffected), VFX HOLD, every LOCK/HOLD. V4-D01–08=B,D10=B,D15=C research-only; D09/D11–14 and six KGC candidates OPEN. PVE01–10 PARK, Q03 ordering unchanged. No V5/SAS50/runtime/Save/CI/VFX/gear/economy/school/IDs/tooling/main changes or gate activation. Source observed does not prove active player mode; historical NOT IMPLEMENTED document labels not authority to change code.

## 1. Source pins and comparative register
|Path (exact parent)|Blob|Scope|
|---|---|---|
|[docs/design/TMB_TOTAL_ACTION_SPATIAL_COMBAT_RESEARCH_C02.md](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/docs/design/TMB_TOTAL_ACTION_SPATIAL_COMBAT_RESEARCH_C02.md)|219c29ef920f56eb000a232a91c9017918eaf201|C02 F01–F12|
|[docs/COMBAT_STATS_V2_SPEC.md](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/docs/COMBAT_STATS_V2_SPEC.md)|75c00fb3c535bf8a85ec179eaaa3c2d151ffb96e|§§2,5–12|
|[docs/DV2_REALM_BODY_COMBAT_CURVES_V1_PROPOSAL.md](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/docs/DV2_REALM_BODY_COMBAT_CURVES_V1_PROPOSAL.md)|5e821a885695bfa02492de47ff4248b57b096c95|Numeric V1 LOCK|
|[docs/COMBAT_SKILLS_V2_SPEC.md](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/docs/COMBAT_SKILLS_V2_SPEC.md)|1975205ef4ce8387ec3a471a5c11f14f22e4dfb8|§§17–24,38|
|[docs/design/TMB_MONSTER_BOSS_V2_DESIGN_LOG.md](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/docs/design/TMB_MONSTER_BOSS_V2_DESIGN_LOG.md)|c25f5b43e66cdf78cb86c175f92625e159fabcb0|Boss LOCK|
|[docs/design/TMB_PVE_FARMING_RESEARCH.md](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/docs/design/TMB_PVE_FARMING_RESEARCH.md)|8a1e1895cb262f6dfa30a0a38bcbe48223e39622|PVE04/05 decisions|
|[docs/design/skill_studio/research/SWORD_POWER_MECHANICS_OVERHAUL_V4.md](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/docs/design/skill_studio/research/SWORD_POWER_MECHANICS_OVERHAUL_V4.md)|c775652da75f94dad955918ffd7fe441a759469e|D09,D11–14 OPEN|
|[godot/src/simulation/combat/combat_stats_v2.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/godot/src/simulation/combat/combat_stats_v2.gd)|ad35254b800372ab96a1fa328dec694a23b3841d|L97–144,151–248|
|[godot/src/simulation/combat/map_battle_v2.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/godot/src/simulation/combat/map_battle_v2.gd)|9076223b7309a71d89981c64c36fb46d8bf3ab27|L1209–1233,1411–1727|
|[godot/src/simulation/combat/v63_human_skill_combat_system.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/godot/src/simulation/combat/v63_human_skill_combat_system.gd)|1db5ec7931d50aed8cbe8a47e156a3b77008b8e0|L1549–1770,1944–2075,2108–2232|
|[godot/src/simulation/combat/v63_sword_skill_combat_system.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/godot/src/simulation/combat/v63_sword_skill_combat_system.gd)|75d856b40029fac545352ec401555eeb9fe9e2e7|L214–258|
|[godot/src/simulation/combat/v63_blade_skill_combat_system.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/godot/src/simulation/combat/v63_blade_skill_combat_system.gd)|ea3bbdbf791422f92727cc11292f17a4996a9270|L199–242|
|[godot/src/simulation/combat/v63_divine_skill_combat_system.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/godot/src/simulation/combat/v63_divine_skill_combat_system.gd)|8bc9f0d916293f5dabe8bc88be2e132b25f6d740|L349–398|
|[godot/src/simulation/combat/v63_immortal_skill_combat_system.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/godot/src/simulation/combat/v63_immortal_skill_combat_system.gd)|7a46d65547085d099cd715a16155ab9b2c3330aa|L182–201|
|[godot/src/simulation/combat/v63_poison_evolution_v1.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/godot/src/simulation/combat/v63_poison_evolution_v1.gd)|27b04325933a00c35f0635d2c9252c4dab4475e5|L67,85–120,174ff|
|[godot/src/simulation/combat/v63_curse_skill_combat_system.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/godot/src/simulation/combat/v63_curse_skill_combat_system.gd)|176781d8c5b844824f31365803e4e0a73512c9a8|L234 base delegation only|
|[godot/src/simulation/combat/v63_formation_skill_combat_system.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/godot/src/simulation/combat/v63_formation_skill_combat_system.gd)|f4997aaebaa66811345527387d81bdb4124f240d|L276ff|
|[godot/src/simulation/equipment/r24_earned_gear.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/godot/src/simulation/equipment/r24_earned_gear.gd)|16dab6178b57cdb1e6d93685dcebcf41f26991d2|L2099–2155,3007ff,5797ff|
|[godot/src/simulation/combat/v63_feature_gates.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/godot/src/simulation/combat/v63_feature_gates.gd)|293fa60377825485149cefdfd856d9bf47894f39|L5–35 default OFF|
|[godot/src/simulation/combat/pve_per_kill_reward_v1.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/godot/src/simulation/combat/pve_per_kill_reward_v1.gd)|f70f8d8d25a8e3486a0284a122e865a6d5528a0c|L137–175|
|[docs/design/skill_studio/research/SKILL_KNOWLEDGE_MASTER_INDEX_R19.md](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d51922be5062d626a7e249ec87c1058e72334bb/docs/design/skill_studio/research/SKILL_KNOWLEDGE_MASTER_INDEX_R19.md)|71e961c0af55b70e26423e558780c315dcf90eb5|390 K inherited|
External retrieved 11/12/2026 ICT, official historical/version-bound or community as marked; no direct source game play or footage, no source values adopted. Reuse prior K evidence for foundation questions, no quota. Six families GW2/Dota2/Warframe/Wo Long/Yi Nian/FFXIV.
|ID|Source|Evidence boundary|
|---|---|---|
|S01|[GW2 Damage](https://wiki.guildwars2.com/wiki/Damage)|Community: zero damage can still be hit, unlike block/evade; strike/condition distinction.|
|S02|[GW2 Barrier](https://wiki.guildwars2.com/wiki/Barrier)|Community: separate expiry of additive barriers, mode caps; compare native max-based slot.|
|S03|[GW2 Stability](https://wiki.guildwars2.com/wiki/Stability)|Community: selected control prevention with charges, not stun break; removal differs. Unverified trait exceptions excluded.|
|S04|[GW2 Defiance bar](https://wiki.guildwars2.com/wiki/Defiance_bar)|Community: locked/open/recharging and alternate CC payoff; outdated detail warnings.|
|S05|[GW2 Effect stacking](https://wiki.guildwars2.com/wiki/Stacking)|Community: duration/intensity, independent expiry.|
|S06|[Dota 2 New Frontiers 7.33](https://www.dota2.com/newfrontiers)|Official historical 2023: debuff admission, suppression during immunity, damage and residual duration distinct.|
|S07|[Warframe Update 31.5](https://www.warframe.com/en/patch-notes/pc/31-5-0)|Official historical 2022: enemy Overguard couples protective capacity to CC immunity, removal exposes control.|
|S08|[Warframe Update 36](https://www.warframe.com/en/patch-notes/psn/36-0-0)|Official historical 2024: enemy armor rework intended partial strip to matter; not current values or TMB formula.|
|S09|[Wo Long manual](https://www.koeitecmoamerica.com/manual/wolong/en/3000.html)|Official Five Phases selected spell and state cancellation; prior R08/R18 reused.|
|S10|[一念逍遥 update 28/03/2025](https://game.leiting.com/list/xian/news/17176)|Official historical: per-hit 忘川无渡 dispel, recovery only success, 仙佑 anti-dispel fix; prior R17/R18.|
|S11|[FFXIV Scholar job guide](https://na.finalfantasyxiv.com/jobguide/scholar/)|Official level100 patch7.5: ward incompatibility, spread remaining time, next shield to heal; PvP Guard counter separate.|

## 2. Canonical damage foundation
Combat Stats V2 already has core HP/ATK/DEF, separate timing rates, crit chance/damage/resistance, pen, effect hit/resistance, DR, lifesteal/reduction, keyed element resistance and contextual channels. No generic accuracy/dodge, physical/magical split, block, reflect, threat, universal Mana or combat power damage input. Distinct special mechanics require authored source. Numeric V1 growth 1.65^(r−1)*1.03^(f−1), Realm HP/ATK/DEF100/20/12, Body90/3/7, potential/D7/gear and all locks retained.
Ordinary direct packet: crit chance=clamp(chance−resistance,0,1), baseline5%, crit multiplier1.5 starting; only eligible. DEF_eff=max(remaining DEF,0)*(1−pen). Raw=ATK*ratio*crit; K=2ATK and mitigation K/(K+DEF_eff) when ATK>0. Actual ATK raises both raw and K; ratio/crit do not. Then matchup source gate, resistance, DR. Independent ordinary resistances/reductions multiply remaining, same-family or named overrides distinct. No generic negative DEF, ordinary random miss, or default crit on DoT/reflect/fixed/heal/shield.
R24 armor_break_source L5804: real positive HP damage, living monster, named family, earned owned root, not summon, ordinary effect check, applies16% for3s AFTER triggering hit. armor_down_value uses max of named player and leader reduction. D09 (shared all vs shared+private vs personal) OPEN, no new selected value. Team benefit depends actual allied actions, expiry, target life, personal pen and other sources. Not automatic sixfold value.
Sensitivity x=DEF/ATK, fraction=2/(2+x*(1−shred)*(1−pen)). 16% existing scoped source, 20pp illustrative personal:
|DEF/ATK|Baseline|Shred16%|Plus20% pen|Relative gain|
|---:|---:|---:|---:|---:|
|0.5|80.00%|82.64%|85.62%|7.02%|
|1|66.67%|70.42%|74.85%|12.28%|
|2|50.00%|54.35%|59.81%|19.62%|
|5|28.57%|32.26%|37.31%|30.60%|
|10|16.67%|19.23%|22.94%|37.61%|
Remaining DEF .84*.8=.672, not .64. S08 historical Warframe enemy armor change addressed mandatory full strip, aimed to make partial strip useful. Transferable question is multiple viable offensive paths against high DEF, not imported cap, scaling or formula. No rebalance.

## 3. Exact common direct packet order
MapBattleV2._deal_direct L1411–1727; C02 caller handles geometry/target/commit. Selected path not universal all-special effects.
|Phase|Observed|Distinction|
|---|---|---|
|Admission|L1412–16 life and named evasion excludes dot/v63_poison|Miss vs zero HP on shield.|
|Effective stats|L1418–29 effective attack/defense, sustained talisman, finite leader mark/buff, armor down, leader DR|Source/mode.|
|Ratio and guard|L1433–69 context, marks, stronger guard, weaken, gated Root, owned root|Ratio vs stat, guard group.|
|Crit/source|L1470–1515 R24/technique modifiers, actual crit roll|Root, child, eligible crit.|
|Resolve|L1516–26 incoming context and ordinary math|Eligible predicted damage.|
|Capacity|L1527–44 leader shield (finite), capacity shield|Absorption receipt and remaining.|
|Reflect sample|L1545–61 unguarded vs post-capacity, capped by target preHP|Not final HP or pure guard necessarily.|
|Later wards|L1562–88 chanvan/artifact/enhancement/talisman|Specific source and consume.|
|Settle|L1589–1634 actual=min(eligible,HP); net lifesteal; absorption/source receipts|No overkill heal.|
|Survival|L1635–71 selected lethal-save HP1, recovery and lifesteal|Pre-interception vs final net HP.|
|Child/effects|L1672–1704 imprint, Boss observer, sync, hit, mark consume, reflect|Origin/source/index/right.|
|Terminal|L1705–26 final HP0/downed/kill and admitted special/basic follow-up|No invented payout.|
Leader reduction named special adds capped .95; independent ordinary DR composes remaining. Ordinary and learned guard choose stronger factor then reduce remaining. Some effects commit at probability attempt or actual protection, others on HP damage. No blanket single trigger.
### 3.1 Worked ordinary packet
Toy ATK100, DEF100, ratio1, crit1.5, shred16%, pen20%, resistances30% and20%, DR20% and10%, live capacity20, targetHP25, lifesteal20% anti5%, attacker missing>=3.75; no other modifiers/defense/rescue.
|Stage|Amount|
|---|---:|
|Raw critical|150.0000|
|After DEF|112.2754|
|After resistances|62.8743|
|After reductions|45.2695|
|Absorbed|20.0000|
|Eligible HP damage|25.2695|
|Actual damage|25.0000|
|Excess|0.2695|
|Actual lifesteal|3.7500|
Independent DR20+10 gives28%, resistance30+20 gives44%. Arithmetic not runtime test. hit event L1685 uses actual_damage rather than raw; display power, offered, absorbed, committed HP and net HP after rescue differ. No overkill UI change, other project choices not transferable.

## 4. Defense, reflection and survival
Ordinary mitigation, finite capacity, hit avoidance, typed immunity, predeath interception, actual support are different. S01 GW2 zero damage vs blocked matters for on-hit effect; S02 independent barrier expiry and S11 family incompatibility/retained duration give alternative shield policies, not native changes.
### 4.1 Capacity provenance
Common guard release L1694–1725 independently stores max(old,new capacity), max(old,new expiry), overwrites origin skill/cast/caster, resets absorption sequence on changed cast. A newer weaker cast can claim metadata without increasing capacity; stronger old magnitude and newer longer time may coexist. Mitigation guard min factor/max expiry. Source-observed seam, not verified defect: need actual eligible family, intended refresh/replacement and attribution. Distinguish real new protection, duration refresh and old capacity retained. No imported stack/expiry policy.
### 4.2 Absorbed reflection vs received-damage reflection
Sword/Blade guard profile strongest eligible passive, R24 counter factor; child packet absorbed_damage*ratio/defender_ATK, not default crit/lifesteal, resolves through common mitigation. L1550 excludes dot/poison/basic_followup/sword/blade absorbed-reflect/special packet. Divine reflect_committed instead actual_damage, both alive, excludes own reflection. Do not assume all cross-source recursion validated. 
Observed reflection sample AFTER capacity shield BEFORE later wards: toy unguarded100, guarded65, shield absorbs40, target preHP200, basis=max(0,min(200,100)−min(200,25))=75, although guard prevented35 and shield absorbed40. Thus may include capacity, not exclusively guard. HP cap also affects basis. Need exact source intent/co-admission before proposing fix. No reflect or school changes.
### 4.3 Lethal intercept and actual HP0
Settlement records actual damage and poison history, then divine fatal-save may restore1HP, other recovery before downed. Toy target pre25, eligible50, committed actual25; with valid save final1, net loss24. Lifesteal based on settlement, not net after rescue. Actual hit, HP0 candidate, rescue and final death different. Per-kill validates exact pending journal and slot/generation, returns earlier receipt on replay, no award for temporary lethal candidate or UI. Existing CI279/301/336 historical only.
### 4.4 Lifesteal/heal/cost
Generic net=max(0,L−AntiL), actual damage, missing HP cap, no generic100% growth cap. L1500–01 local technique_direct eligible branch min(.5,current+learning bonus), except blood modes; local observed cap not general law. Actual admitted source/values needed to assess mismatch. Blood Ma/Covenant restrictions differ Tiên/Thần and healer source, HP threshold. Blood sacrifice explicit non-damage cost with floor, Song Đao positive-hit bounded trade separate; HP cost is not a new received hit.
_heal_target L1944–86 caster/receiver modifiers, target maxHP and missingHP clamp then generation restrictions, Poison budget, named extras. Clamp before reduction can yield different result from reduction then clamp; intended rule needs scope, no confirmed bug. Poison heal_allowed consumes actual recent damage receipts net previous heals, bounded by existing authorized factors; missing HP alone insufficient. FullHP ally may still need shield. Healing done/received not automatically lifesteal or shield strength.

## 5. State application, consequence and counter
Ordinary helper clamp(base+hit−resist,0,1), immunity before guaranteed; toy60+25−15=70%, guarantee with immunity=>0. Only where legal definition uses check. §21 selected nondamage Nhân/Tiên/Thần tiers, exact cross-tier degradation future, damage not hard-disabled by tier. Large Effect Hit does not imply permanent lock.
R24 status_check_plan L2099ff: named slow/mark/poison, valid tier, live opposite nonsummon, owned earned root or eligible Boss to earned disciple. Prior unconditional base1 within hook; context and tier resources change probability, no spend if capped same before/after. commit before roll is attempt modifier, not success reward. _r24_status_allowed bypasses ordinary hook when definition guaranteed_status OR status_immune; flag alone not proof actual immunity or erroneous apply, trace consuming skill. No universal application change.
|State stage|Review distinction|
|---|---|
|Target/actual contact|Range/shape/life vs dodge/miss/block.|
|Trigger|Actual HP damage vs absorption vs separate spell.|
|Admission|Type/tier/owner/immunity/recipient.|
|Probability|Only if authored.|
|Consequence|Stored state vs actual disabled/slow, strength/duration/alternative.|
|Lifetime|Owner, magnitude, time, charges, stack.|
|Removal|Expire, consume, cleanse, dispel, transfer, blocked.|
|Reward/child|Actual admitted trigger or explicit attempt, no visual receipt.|
S06 Dota7.33 historical immunity can suppress consequence while state admitted, remaining duration may become effective; damage protection separate. S03 Stability prevents selected control, not active stun removal or every soft CC; finite protection vs strip. S10 Yi Nian per-hit dispel, recovery only successful removal, anti-dispel bugfix. Five distinct questions: prevent application, suppress consequence, cleanse, dispel, protect against dispel. No adoption.
Native slow L1988ff named palm/curse/formation only; positive HP damage/live caller, independent strength/duration, Boss multipliers, stronger wins/equal longer. Named seal L1743–48 extends next_skill for one Boss source and earned target, not global hard control. Marks per owner replacement L2065ff; source scope. Other base mark/poison routes differ in damage requirement. Root default OFF. 
S04 GW2 defiance converts some CC to break pressure while open; S07 Warframe Overguard ties temporary control immunity to capacity. Useful contrast to permanent immunity or permanent stun-lock, but B04/B06/A06 only supported real counter/telegraph/adds; Boss LOCK, no break meter or new phase. S09 Wo Long typed spell/state cancellation distinct from resistance or gated elemental matchup. R18 traditional generation/counter no new TMB law. Non-elemental counter and direct great arts remain valuable.

## 6. Stack, poison, field
Spec §19 explicit Unique/Strongest/Refresh/Stack N/Independent. Magnitude, expiry, charge, source and actual recipient separate. Poison L2108–2232 independent owner/source/ordinal/attack snapshot, ratio, tick/expiry; owner5 target30. Duration imprint only real new owned root, not capped/refresh/spread. Named oldest-owned refresh, consume own stacks, remaining authorized ticks inform payoff. Live source/opposite/unexpired required per tick, proxy snapshot no default crit/lifesteal; no new actor. Explicit evasion bypass for dot/v63_poison, other defense still common resolver. Current total equivalent=min(n,12)+.5*clamp(n−12,0,12)+.25*max(n−24,0), each stack factor equivalent/n.
|Valid stacks|Equivalent full stacks|Factor|
|---:|---:|---:|
|1|1|100.00%|
|5|5|100.00%|
|12|12|100.00%|
|18|15|83.33%|
|24|18|75.00%|
|30|19.5|65.00%|
Equal-ratio illustrative equivalence not measured DPS; owner/ratios/resistance/HP differ. No cap/ratio/duration changes. Cleanse L2019ff pops oldest poison, burn/weaken/slow; Poison school shared count, other named paths separate base remaining count per comment; scoped R24 extra budget. Actual removed count, Poison counter based on actual successful removal. No all-mark/guard removal rule. 
Formation L276ff live owner enabled, source eligible, center legal, expiry, live opposing targets nearest cap3; periodic v63_skill calls can_crit=true, lifesteal=false. Periodic time does not imply same damage category as poison; named first positive zone practice only under real earned authority. S05 stack models and S02 expiry comparative, no imports. Multi-hit blade/dual ratio split and separate indexes; actual root vs hit, special child and normal nonrecursive followup conditions must stay distinct. Full cross-source recursion not audited.

## 7. C04 AI inputs — research only
Actual legal candidates, current HP/overkill, capacity/family, stronger status and owner/expiry, lawful root/child/CD, real effect chance, position and action commitment, actual telegraph and threatened ally, removable state and permitted counter, actual heal amount. No hidden future RNG. Heal vs shield choice, actual consumption, shared armor opportunity depends actual ally actions. Preserve selectors PVE05 A05=B,A06=B,A04=C; no global utility rewrite. Receipt dimensions: source actor/payer, cast/target/hit index, damage/absorption/heal/apply/expiry, child/origin, final terminal. Not new event or Save schema.
## 8. Twelve-school routes
|School|Research question|K references|
|---|---|---|
|Kiếm|Shared fracture vs personal precision; actual protection/reflect.|K14 K17 K75 K163 K178 K358|
|Đao|Heavy pressure, low-HP payoff, guard counter.|K29 K127 K135 K317 K355|
|Song Đao|Subhit allocation, contact, bounded HP cost.|K03 K194 K347 K367 K388|
|Thương|Line pressure, capacity, actual recipient.|K15 K16 K166 K223 K275|
|Quyền|Bodily force, reaction, finite guard, blood state.|K14 K81 K127 K355 K367|
|Chưởng|Projected force, slow and opponent state.|K63 K94 K166 K375 K387|
|Cung|Actual projectile/payload and precise direct force.|K13 K91 K165 K300 K342|
|Độc|Owned snapshot, time, consume, anti-cleanse and injury budget.|K76 K157 K265 K340 K343 K346 K377|
|Phù|Typed ward, actual cleanse, shield/heal conversion.|K15 K223 K224 K376 K380 K381 K385|
|Trận|Real field source and periodic receipt.|K61 K144 K235 K292 K365 K389|
|Triệu Hoán|Payer/emitter and independent lawful effect.|K49 K169 K206 K356 K366 K370|
|Chú|Owner marks, typed counter, transfer/cleanse.|K20 K45 K63 K128 K319 K346 K377 K378 K386|
No uniform stat/element/guard/crit requirement; direct great art and high realm special power both valid. No school design or approval.
## 9. Six retrieval clusters
|ID|Scope|Refs|Distinction|
|---|---|---|---|
|X01|Damage/crit|K29 K63 K75 K94 K163 K194 K256 K312 K316|Source class and eligibility, crit/ratio separate.|
|X02|Mitigation/capacity|K15 K16 K49 K82 K83 K100 K124 K223 K234 K235 K285 K344 K376 K380|Reduce, absorb, share, prevent.|
|X03|Counter|K14 K17 K81 K127 K128 K182 K212 K317 K319 K352 K386|Trigger, basis, returned packet.|
|X04|HP/receipt|K23 K30 K42 K95 K96 K103 K142 K169 K225 K259 K265 K292 K293 K324 K326 K356 K367 K381 K382|Actual loss, heal, cost and terminal.|
|X05|State|K10 K20 K36 K45 K63 K76 K80 K102 K153 K157 K167 K203 K270 K340 K343 K346 K371 K372 K377 K378 K385 K387 K389|Admission, suppress, stack, consume, transfer.|
|X06|Team/divine|K195 K215 K275 K355 K368 K390|Group/private, tier, protection law.|
## 10. Findings
|ID|Scope|Classification|Observed|Next question|
|---|---|---|---|---|
|F01|Numeric core|LOCKED/observed|K=2ATK, remaining DEF before pen, crit/ratio not K.|No formula change; later actual outcome sensitivity.|
|F02|Shared/private armor|D09 OPEN|R24 named actual root then effect check,16%/3s; max with leader.|No D09 selection or new stacking.|
|F03|Composition|Observed|Independent remaining DR/resistance; stronger ordinary/learned guard; special leader additive capped branch.|Named scope before interpretation; no normalization.|
|F04|Shield provenance|Observed/question|Max capacity, max expiry and newest skill/cast/caster independently updated.|Compare stronger old vs weaker new attribution and intended policy.|
|F05|Reflection basis|Observed/question|Sword/blade unguarded minus post-shield hit, HP-capped; before later wards. Divine uses actual_damage.|Not purely guard prevention; intended overlap and active mode need evidence.|
|F06|Lifesteal|Observed/question|Global net pp/HP caps; local technique min(.5,current+bonus) except blood modes.|Reconcile only if actual eligible source/value supports issue.|
|F07|Survival|Observed/question|Settlement actual_damage then lethal save/recovery before downed.|Pre-interception receipt distinct from net HP and final HP0.|
|F08|Status|Observed/partial|Generic immune precedes guarantee; scoped R24 plan; flags guaranteed/status_immune bypass hook.|Trace owning flags/handler, not proof of immunity bug.|
|F09|Hit vs effect|Observed|Named slow, poison-school poison and blade/poison marks need HP damage; other routes differ.|No blanket on-shield rule.|
|F10|Stacking|Observed|Slow stronger/equal longer, owner marks, independent poison5/30, different cleanse budgets.|Keep magnitude/expiry/owner/count/consume distinct.|
|F11|Periodic|Observed|Poison snapshot/live owner no crit/lifesteal; formation periodic v63_skill can_crit=true no lifesteal.|Periodic clock not automatic DoT category.|
|F12|Tier/counter|LOCK/HOLD|§21 selected nondamage tiers, Boss slow scale, named seal, Root OFF.|No new tier immunity, break meter or hard-control law.|
|F13|Heal order|Observed/question|Missing-HP clamp before blood restriction; Poison actual-damage budget.|Need offered/granted/received distinction, not verified bug.|
|F14|Child/reward|Observed/partial|Owned root, split hit ratio, named proc/reflect; actual HP0 journal.|No new root or reward; full recursion graph not verified.|
F04/F05/F06/F07/F08/F13 are questions, not verified live defects. Source may be intended specialized policy. Exact gate and source context required. No changes. D09 OPEN.
## 11. Later evidence (not run)
High DEF partial break/private pen: actual source/ally/time; full shield/overkill: offered/absorbed/HP/status; two shield sources: origin/time/actual capacity; guard+shield+ward: sampled reflect basis and child; blood/learning: actual eligible cap/cost/heal; lethal save: pre-intercept vs final HP0; status: actual admission/consequence/removal; poison: owner/snapshot/expiry/consume; periodic field vs DoT: source kind/crit/lifesteal; multihit/reflect: root/hit/child/terminal; high realm/Boss: exact existing counter windows. No native run, CI, Save, visual/frame/actual DPS evidence. Executed JS arithmetic assertions for packet, reflect, ordinary chance, poison equivalent; not game QA or proof actual source engine. Historical/community sources as marked, no fresh revalidation of all 390. 
## 12. Closure
C03 scoped research COMPLETE, no verified new live bug, not production acceptance. Proposed three remaining large rounds: C04 autonomous combat intelligence (individual and team/Boss), C05 sovereign/immortal combat quality and encounter, C06 synthesis. No automatic activation or arbitrary quota. A individual tactics, B team/Boss coordination, C integrated intelligence recommended; owner choice required. Keep all locks, no V5 before approved foundation, no Q03 reopening.
