# G01–G20 numerical refoundation R1 — measured source arithmetic and runtime repairs
Date 2026-12-04; source snapshot 27a0b45755bab2945d9f5af834c6f2a77583752d; predecessor 17f3c781. ONE GAME, Web only, +25, EXP LOCK, no merge main, no Codex Cloud. EQ01–EQ08 remain authoritative design; not activated by this report. Status PARTIAL, not final acceptance.
## Actual changes and evidence
- 5a5c2477 corrects 55 human-passive study routes that incorrectly required direct damage from guard (25), summon (15), mobility (5), heal (5), formation_zone (5). 1408 routes: 793 damage, 615 effect. Cross-checked against 2196 unique catalogue skill IDs; no unknown route/source/parent IDs or source-link cycles, positive study ticks/practice and nonnegative costs. CI150 PASS. Runtime semantic validation added; no change to study cost, duration, realm, mastery XP.
- 27a0b457 preserves legacy receipt keys and adds exact per-encounter interval overflow to skill and technique receipts. Out-of-order IDs and gaps preserved; duplicate award prevented. CI151 smoke/paid lifecycle/overflow replay/catalogue XP PASS, video skipped. New test uses canonical settlement, 4096 legacy receipts, sequence 3/1/2/2/5, reconstruction, gap fill and invalid ID rejection. No real Web save or long-run storage benchmark yet. Interval storage is compact for contiguous IDs but may still grow for sparse casts; not a claim of bounded global storage or secure offline anti-cheat.
- G09 correction: nine common R24 techniques are eligibility-only with zero mastery effects, three legacy common techniques also have zero/no new combat effect. Do not add buffs merely because predicate differs; keep actual branch-effect verification open.
## Profession progression: source arithmetic, not runtime simulation
workforce_system.gd BASE_WORK_XP=10, XP threshold=24*level^2. profession_modifier_system.gd speed=1+0.01*level. r24_earned_gear.gd uses same base XP across craft distribution; actual finish ticks ceil(seconds/speed/60) min1. Clock=60 wall seconds per simulation minute. From catalogue: R1 bracers 306s, sword 960s, longest R1 1200s. Assume continuous one worker, no learning modifiers, unlimited materials/funding, no research/setup/idle. Arithmetic sums per-level tick rounding; not predictions.
|Level|XP|Jobs|Bracers days|Sword days|1200s days|
|---:|---:|---:|---:|---:|---:|
|25|15000|1500|5.22|14.96|18.55|
|100|240000|24000|59.48|173.01|213.77|
|250|1500000|150000|258.37|715.40|883.74|
|500|6000000|600000|748.24|1908.49|2342.08|
Cheap bracers train 2.91x faster to Lv100 than sword, before materials or wages. At base wage 61.20 LT per bracer vs 192 LT sword, 24000 jobs imply 1.4688m vs 4.608m LT of gross wage turnover (internal transfers, not net money burn); raw materials 48000 ore + 24000 hides vs 72000 ore + 24000 wood. This reveals a per-completion incentive and unrealistic unlock risk; never treat idealized continuous output as funded/reachable.
Candidate G17 calibration (not active): retain profession level curve; reward eligible paid active work time rather than item count. Start sensitivity at 12 profession XP/productive minute before existing learning multipliers and authored complexity/challenge factor (0.8–1.2 initial test band, no penalty for legitimate essential supply merely because worker high-level). No credit for idle/passive waiting/duplicate or aborted uncompleted work; define earned proportional work on legitimate partial settlement only if transaction supports it. Neutral continuous benchmarks Lv25 0.87d, Lv100 13.89d, Lv250 86.81d, Lv500 347.22d; real roster utilization stretches duration. Compare all eight professions, avoid making cheap tasks better XP/time solely due to rounding, keep paid mentor and worker ownership. Test against actual daily funded budget before selecting final coefficient. No changes to Tu Vi/Luyen The XP.
## Forge unlock chain
R24 forge catalogue upgrade keys are current levels (not target); sum keys 1..target-1. Start Lv1, excluding build and hall upgrades, material production, wages, queues.
|Target|Hall min|LT fee|Wood|Ore|Minutes|
|---:|---:|---:|---:|---:|---:|
|20|6|2493|671|837|627|
|30|11|6138|1646|2055|1268|
|75|34|59795|15968|19954|6598|
|100|46|130916|34941|43668|11354|
R3 gear has recipe min levels 7..30, some runtime require forge >=30 due to monster inputs. Compare unlock time relative to actual R3 arrival, not just fee alone. G18 cannot be declared closed: common building upgrade rejects Body training upgrades, no separate upgrade in dedicated facility source; Guidance target >20 rejects pending sect gate. Rèn Thân existing 2 slots/1 LT per minute/1500 base EXP locked: proposed future upgrades may change physical slot count and facility access, not XP/rate/cost absent owner decision. Audit actual hall source graph and author explicit cost rows rather than enable unpriced upgrades.
## Structural source reachability
510 ordinary recipes scanned: 51 distinct tmb.monster.material.* BOM IDs, all have R24 map drop rows at same or lower realm; zero missing/late by that structural criterion. 2800 set pieces: zero missing base template, 26 distinct monster material IDs, zero missing/late by same criterion. This does NOT prove full sources: legacy materials, mine/forest, recipe admission, encounter access, actual rates and rare boss entitlements need actual runtime. 30 rare routes defined but boss reachability not proven. R24 maps 29, 25 single-normal-species, Elite count zero in spawner; R2 drop table empty. For R3 bone L1 1.05 vs L5 2.45 expected per clear (2.10 with one boss replacing normal). Ignoring other rewards and costs, L5 needs clear time <2x L1 to beat L1 bone/time when boss enabled. Commission 950 LT/day flat difficulty. Measure actual combat duration/consumption/failure separately; no automatic multiplier that inflates supply.
EQ08 candidate loot: normal .5% gives mean 200 eligible kills per item, Q2 (.5%*.15) mean 1333; elite 5% gives mean 20 kills/item, Q4 conditional 5% means 400 kills/Q4; Yêu Vương 100% gear and 5% Q6 mean 20 kills/Q6, 60% set chance implies 3% Q6 set per kill before slot matching. Uniform 10 slots avoids 8-family weapon overrepresentation. These are proposed probabilities, not live results. Compare usable items, loot/time caps, research/rare rights and funded promotion costs before approval. No arbitrary additional drop system.
## Skill learning cost
|Required realm|Routes|LT min-max|Study ticks min-max|Distinct practice min-max|
|---:|---:|---:|---:|---:|
|1|270|14–32|21–48|8–16|
|11|540|28–64|42–96|24|
|21|598|42–192|63–288|24–40|
Max previous mastery 2500, map receipt limit 64 > required max40; no structural map-history count blocker. Actual effect practice, casting uptime, source access, contribution cost and school-specific acquisition not yet proven. Compare same budget support vs DPS, ensure no forced direct damage from support-only skill, no rewards for useless casts.
## G01–G20 next measurable acceptance
G01 recruit: compare ordinary/token/fate expected viable recruits/day and cost, verify fate caller; G02 foundation: marginal power/time per invested point, keep existing locked coefficients and no Tam Tinh consumer invention; G03 roots: trace live opt-in path, never bypass V6.3 OFF policy; G04 innate: birth->actual consumer per profile, no duplicated legacy bonus; G05 Tu Vi: gate waste and paid potion guard, XP locked; G06 Body: all 29 source gates, competing time budget, XP locked; G07 equipment: implement EQ01–08, check expected cost including failed attempts and recoverable value; G08 affix/set: compare matched cost event outputs, no arbitrary cap on owner-locked lifesteal; G09 technique: common effect correction above, compare main/aux utility and transfer; G10 skill: two repaired issues, remaining active source and all event consumer verification; G11 artifacts/talismans: charge per real receipt and output/time, preserve 57 EXP-locked variants; G12 combat: measure clear time, net damage/healing/control/summon contribution at same earned budget; G13 map: actual per-minute loot by difficulty plus diversity; G14 boss: distinct real phase, expected source/time, cooldown; G15 economy: net external inflow/outflow, internal wage conservation, worst cash reserve recovery; G16 production: capacity and cost/unit, bottleneck/worker-min, no fake input; G17 profession: candidate time-based XP, compare real 8 professions; G18 upgrade: explicit Hall, building and source reachability; G19 AI: occupation utilization, injury downtime, conflicting queues; G20 Save/Web: interrupted settlement/reload, receipt size, exact-head Web output.
Priority: continue G03/G13/G18/G20 verified blockers alongside EQ01–08, then calibrated implementation. No blanket claim of deep numerical balance, no real Web evidence at this snapshot. Numbers are arithmetic and candidate benchmarks, not user-approved new runtime parameters. No gameplay edits in this report itself.


## R3 — B exclusive economy; commission sensitivity, wage and source risks (2026-12-04)
Source baseline 373c5067c30f1e38fbcbaf056a92b4cbbff82e27; D16 locked conditional tier envelopes, not observed throughput. R2 CI156 was canceled by concurrent A push. 373c5067 fixes debt reservation when funded jobs disabled, no-wage sentinel fee bypass, ECO01 frozen new-job wage, and adds partial recorded cashflow categories; no new revenue, no Core or character EXP modifications.

### 30-tier conditional stress matrix
Use sustained ECO01 960 LT/day, no NPC sale or bonus hunt income, floor(n*regional cap/3) realized (n=0..3), ceil(15% realized gross) planning reserve, unchanged ordinary payroll/seed reference. Amounts are residual LT BEFORE capex, learning, actual essential variance; negative means defer indivisible unstarted work, not cut earned wage. This is not a prediction and cannot imply every tier is unlocked.
|Realm|Regional cap|Payroll+seed|0 tranches|1 tranche|2 tranches|3 tranches|
|---:|---:|---:|---:|---:|---:|---:|
|1|0|850.83|-34.83|-34.83|-34.83|-34.83|
|2|520|981.59|-165.59|-18.59|128.41|276.41|
|3|950|1262.45|-446.45|-178.45|91.55|360.55|
|4|1040|1320.16|-504.16|-210.16|84.84|379.84|
|5|1150|1392.12|-576.12|-251.12|74.88|400.88|
|6|1270|1473.00|-657.00|-298.00|62.00|422.00|
|7|1300|1489.98|-673.98|-305.98|62.02|431.02|
|8|1790|1808.79|-992.79|-486.79|21.21|528.21|
|9|1970|1928.10|-1112.10|-555.10|3.90|561.90|
|10|2720|2416.07|-1600.07|-830.07|-59.07|711.93|
|11|2930|2548.53|-1732.53|-903.53|-72.53|757.47|
|12|3850|2884.35|-2068.35|-978.35|112.65|1203.65|
|13|5230|2987.84|-2171.84|-690.84|791.16|2273.16|
|14|7010|3245.84|-2429.84|-444.84|1542.16|3528.16|
|15|9250|3712.29|-2896.29|-276.29|2344.71|4965.71|
|16|12230|4761.14|-3945.14|-481.14|2984.86|6449.86|
|17|15990|5256.75|-4440.75|89.25|4620.25|9150.25|
|18|20800|7871.33|-7055.33|-1162.33|4730.67|10624.67|
|19|26960|8675.00|-7859.00|-221.00|7418.00|15057.00|
|20|34830|19252.71|-18436.71|-8568.71|1300.29|11168.29|
|21|47420|23274.70|-22458.70|-9023.70|4412.30|17848.30|
|22|60480|25028.93|-24212.93|-7076.93|10059.07|27195.07|
|23|77140|28345.14|-27529.14|-5673.14|16182.86|38039.86|
|24|98370|30729.57|-29913.57|-2042.57|25829.43|53700.43|
|25|125420|33764.78|-32948.78|2586.22|38122.22|73658.22|
|26|159840|41474.99|-40658.99|4629.01|49917.01|95205.01|
|27|203690|55251.51|-54435.51|3275.49|60988.49|118700.49|
|28|259500|64263.86|-63447.86|10077.14|83602.14|157127.14|
|29|370520|241483.52|-240667.52|-135687.52|-30706.52|74274.48|
|30|420790|68398.03|-67582.03|51640.97|170864.97|290088.97|
Deficit: 30/30 with zero tranches, 24/30 with one, 4/30 with two (R1,10,11,29), 1/30 with three (R1). At R29 ordinary reference needs ~76% of commission ceiling; R30 only ~19%. The 241483.52->68398.03 payroll drop comes from different R23 requested ordinary envelopes; not established real cost discontinuity for same roster. R29 optimized/invested requests 405854.36/640908.06, R30 79019.93/132885.96. Normalize the same owned roster, output demand and available gates before retuning prices. Do not replace locked commission with guaranteed daily cash.

### Source and market constraints
- ECO01 one sect job, 60 minute active, 1440 minute post-completion cooldown, 1000 LT gross. Real wage transfer, no instantaneous source. 960/day sustained upper, not a daily entitlement. Wages are internal transfers; sector aggregate external inflow differs from treasury liquidity.
- Default NPC quantity cap 20 for <30 roster, 240 for 30, 480 for 60 (provided default policy remains and same-day prior settlement does not set a higher floor). At 20 units: all wood 40 LT; all ore 160 LT; all rice 80 LT; all huyen_thiet 680 LT only when real stock/producer available. Do not add all alternative maxima together. R24 monster material sales require actual same-day purchase escrow: funded sale is not an independent money faucet.
- R24 wage quote max(legacy floor, authored cap*band). Default legacy 2 LT gives wood quote 2 LT vs D16 cap 1 LT, ore 2 LT vs apprentice share 1.60 LT. This is an actual rule conflict, not an authorization to cut already earned rights. Keep frozen quotes, resolve legacy floor/cap policy explicitly before adjusting. Do not use unconstrained salary floor as new money. Resource timer duration policy 1..1440 ticks changes throughput independently of output and wage; D16 standard active seconds are not actual timer seconds. Need bounded source-specific canonical clock/transport and tests before retuning.
- R24 logistics is an existing 30-tick interval conversion, based on organization combat role, consumes actual unreserved Hoi Xuan Dan/Linh Coc 1:1; not a paid transportation job or profession XP consumer. Formation skill combat exists but no dedicated economic facility job found from source tree. Do not count these two as finished professions or award time-only XP.
- Current eight-profession talent map contains five IDs; birth profile sync includes three. Do not mutate A-owned immutable birth identity. Coordinate exact existing talent IDs, paid job eligibility and profession bonuses rather than inventing random traits.
- 6/30/60 worker allocation must distinguish PvE, cultivation, production, rest, mentor, physical plot and active job occupancy. 30 producer capacity audit currently demands 10 mine/10 forest/10 field slots; at Lv1 5 mine+5 forest instances require Hall Lv8; not a free workforce or proof of wages. Facility ROI remains actual marginal net benefit, not shadow inventory.
- Source dependencies: 51 distinct monster BOM IDs in ordinary and 26 in sets have authored same/lower realm rows, but actual kill rates and commissions need A runtime evidence. Highest VERIFIED unlocked eligible tier versus first-won pinned region mismatch passed to A via ownership document. Keep loot odds and character EXP unchanged.
- R2 nominal work XP calibration is 1 XP/standard minute, not 12 XP/min. Compare future paid output/time and effective funding before changing baseline. Herbalism authored crop XP unchanged because growth is not labor. Talisman craft lacks frozen worker pay; no arbitrary fee reuse. R3 does not implement missing logistics/formation, full capital cost accounting, new tax hierarchy or Web proof.
