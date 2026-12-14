# PVE-ECO02 — Ecosystem balance, composition and conquest
14/12/2026 ICT · OWNER_AUTHORIZED_RESEARCH / ALL NEW NUMBERS OPEN / IMPLEMENTATION_NOT_GRANTED.
Owner C TOTAL PVE ECOSYSTEM CLOSURE, e8041599. [ECO01 deep encounters](TMB_PVE_ENCOUNTER_DEEP_DESIGN_ECO01.md) blob 50f1afb61f9d3c35bd4847c42c7ec10524559872, [MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), [CF02](TMB_COMBAT_FOUNDATION_DESIGN_CF02.md), [reset](../decisions/README.md#combat-decision-reset--owner-2026-12-12). 60 species+25 local variants+9 named=94 first-pass dossiers. Preserve E03=A, ONE GAME, Save v5, actual source/admission/receipts, economy/EXP/Body/progression/+25, population, Q order, art/VFX. No runtime/data/CI/assets/Save/source changes, main merge or Codex Cloud. No numeric vote.
- docs/design/D16_MONSTER_ANCHOR_COMBAT_CANDIDATE.json 917114e1b31a162b157feb249e3e5c1c4465fbe2
- docs/design/D16_MONSTER_WORLD_CAMPS_CANDIDATE.json 22b66b1f577d9424eaf0271404a2f859810b7e11
- godot/src/simulation/combat/hunting_map_v2.gd 8207e7a970f815c322415cc6e08e50bb54439e8d
- godot/data/combat/r24_local_leaders.json 95a2752ef71e4da4f1ff03d4bc1a587e525cafec
- docs/design/TMB_PVE10_POWER_BALANCE_EVIDENCE.json b5f690fad725e2eafe3413fdd299b69e223862c4
- docs/design/TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md a010930b672dca8f50b8afc78f895c7bd4b96070
- docs/design/TMB_PVE_MONSTER_MASTER_DESIGN.md 38d33fcefc05fd2141f0d4509c99a12798f304f8
- docs/design/TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md 006e0bb1fbaf28d437acdf4cf6c2d5b52541d6b2
- docs/design/TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md 3393796ba449243b60ded36e778dffc59f914a2c
- docs/design/TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md d38992b8fd7605387de09795e4360452d24f6a07
- godot/src/simulation/combat/v63_human_skill_combat_system.gd 3b15fcd31799789682b752626db07427367b182e
- godot/src/simulation/combat/map_battle_v2.gd e317c5177856585055cf3eecfa09ac82805a2622
- docs/design/skill_studio/research/sword/README.md cb7e8f51fe9a314ab3bf855080474ee93c937b10
- docs/design/TMB_COMBAT_FOUNDATION_DESIGN_CF02.md e010eaacfb289d51102816b963df67d983bef23e

## 1. Exact source and scope
38 direct identities incl legacy Boss, 22 HOLD direct; 32 R24 ordinary source; 25 conditional local leaders,9 ranked named. Historical atlas30 realm bands/600 logical camps is not actual physical world. Actual finite source 32 routes (3 legacy R1 +29 R24), R30 ordinary fallback R29.4. D1–5 count3/4/5/6/7; R24 first normal species cycle then uniform fill, local leader eligible roll1/3/8/16/100%, replace actor0; named install replaces actor0 after base spawn, remaining escorts preserved. Legacy weighted normals, boss slot0 and elite slots1/3, D1/D2 boss suppresses elites. No extra actor or newly activated route. R1 legacy nonranked exact6; regional ≤6, named ranked1–30 eligible. Source finite90s, continuous hunt session≤120s separately, world respawn30 combat-sim seconds after settlement. Source cooldown/recovery in ECO01, seconds vs ticks corrected. Prior interactive generator difficulty factors were illustrative, NOT source; actual D exact table. No old generic phase/affinity or new roll accepted by implication.
## 2. Balance method and actual limitations
Read MMD01–04 and ECO01 proposed vectors (60 basic+signature, extra Hắc Lang domain,25 leader phase,38 named refs); 13 secondary and10 resist per profile. MMD01 ten basic/skills transcribed, later parsed; source HP/ATK/DEF and prior PVE10 rounded 12 player references (Body matched/lag1/R1.1 × naked/Q1+0/Q3+10/Q6+25), not fresh inventory. Actual school kits/ownership incomplete: [Sword post-reset](skill_studio/research/sword/README.md) selected F01 stun100% base, actual admission still resistance/chance; not proof any build has it. No claim simulated learned player skill, real AI, nav, receipt, FPS or battle.
FD03 hit=A×2A/(2A+D). Outgoing rate=hit(playerATK,enemyDEF)×(1−enemy candidate DR)×contact×(basic budget+skill budget×element factor)×N×focus efficiency. B1/B2 skill sensitivity uses illustrative 8s rotation, skill2 ATK takes1.2s, remaining6.8s basic interval1.6: .53125 basic and .25 skill coefficient/s. Physical basic neutral; skill element chooses best/worst of10 permitted elements as sensitivity, NOT entitlement. CF02 cycle1.25/.8, extensions neutral, actual enemy candidate resist. Player crit/pen/resists not in rounded triples and not assumed.
Enemy expected basic rate with proposed attack_speed and basic ratio/crit/pen; effective interval max(.25,T0/(1+AS)). Skill frequency approx1/(windup+CD), occupancy incl delayed packets/recovery; total occupancy capped at65% **model assumption only**, scale rates together, basic remainder. Protected windup uses fixed real3/3.5/4s, no cast-speed shrink; other cast/(1+CS), CD/(1+CDR). Incoming candidate expected crit with hypothetical player zero crit resistance, base pen only; six ordinary DoT budgets and six named plus two leader phase DoT budgets use base p expectation (not typed chance), no child/crit; no actual tick engine. No explicit skill pen, shared shred, marks, guard/shield/actual heal, control time, buffs, movement, misses, phase latency, pills or deaths integrated. B2 extra25% effective HP is stress proxy, NOT bound/actual heal. Enemy target pressure summed vs pooled HP and concentrated on one target as focus risk. AoE expected victims1+(N−1)×crowd, not cap, actual geometry not simulated. Named phase rates weighted by source HP thresholds; leader once phase stress counted, no actual interrupt probability. 
| Scenario | Out contact | Basic / spell coefficients/s | Incoming basic/skill | Crowd fraction | Extra HP |
|---|---:|---|---|---:|---:|
| B0 baseline outgoing | 100% | .625 /0 | 100/100% |0%|0%|
| B1 tactical |90%|.53125/.25 best E|80/55%|25%|0%|
| B2 adverse |75%|.53125/.25 worst E|95/95%|65%|25%|
Group contact efficiency assumption N≤6=1,12=.8,18=.72,24=.65,30=.60, no new cap. Time proxy HPbudget/outgoing; pool loss=sum incoming/(N×HP); focus loss=concentrated incoming/one HP. Screen time≤90s AND pool<100%; focus>100% flags need guard/target distribution not actual death. Not win probability, measured time or actual survival; B1/B2 are chosen sensitivities, not strict bounds. No random stat roll in this layer; MIV02 already analyzed variation separately.
**Executed:** 545 profile/difficulty/location rows, 124200 individual pressure terms (12 references,1–6,3 scenarios and named extra12/18/24/30), 0 invalid. 240 phase monotonic cases. 

| Scope | D/kit matched | N | Screen count | Median seconds | Median pool loss | Median focus loss |
|---|---|---:|---:|---:|---:|---:|
| R24 normal | D1 Q1+0 | 1 | 32/32 | 11.624 | 25.56% | 25.56% |
| R24 normal | D1 Q1+0 | 3 | 32/32 | 3.8747 | 3.0898% | 8.52% |
| R24 normal | D1 Q1+0 | 6 | 32/32 | 1.9374 | 0.79964% | 4.26% |
| R24 normal | D5 Q3+10 | 1 | 32/32 | 16.387 | 36.155% | 36.155% |
| R24 normal | D5 Q3+10 | 3 | 32/32 | 5.4624 | 4.3537% | 12.052% |
| R24 normal | D5 Q3+10 | 6 | 32/32 | 2.7312 | 1.1491% | 6.0259% |
| R24 normal | D5 Q6+25 | 1 | 32/32 | 10.503 | 12.763% | 12.763% |
| R24 normal | D5 Q6+25 | 3 | 32/32 | 3.5011 | 1.4878% | 4.2544% |
| R24 normal | D5 Q6+25 | 6 | 32/32 | 1.7506 | 0.41709% | 2.1272% |
| leader | D1 Q1+0 | 1 | 6/25 | 45.09 | 150.96% | 150.96% |
| leader | D1 Q1+0 | 3 | 25/25 | 15.03 | 19.633% | 54.282% |
| leader | D1 Q1+0 | 6 | 25/25 | 7.515 | 7.2177% | 31.759% |
| leader | D5 Q3+10 | 1 | 0/25 | 64.334 | 221.36% | 221.36% |
| leader | D5 Q3+10 | 3 | 25/25 | 21.445 | 27.142% | 78.212% |
| leader | D5 Q3+10 | 6 | 25/25 | 10.722 | 9.0732% | 43.033% |
| leader | D5 Q6+25 | 1 | 19/25 | 40.183 | 81.283% | 81.283% |
| leader | D5 Q6+25 | 3 | 25/25 | 13.394 | 11.104% | 29.699% |
| leader | D5 Q6+25 | 6 | 25/25 | 6.6971 | 4.0275% | 17.972% |
| boss | D1 Q1+0 | 1 | 5/9 | 26.345 | 98.636% | 98.636% |
| boss | D1 Q1+0 | 3 | 9/9 | 8.7818 | 12.15% | 32.879% |
| boss | D1 Q1+0 | 6 | 9/9 | 4.3909 | 3.4839% | 16.439% |
| boss | D1 Q1+0 | 12 | 9/9 | 2.7443 | 1.3678% | 10.275% |
| boss | D1 Q1+0 | 18 | 9/9 | 2.0328 | 0.81322% | 7.6108% |
| boss | D1 Q1+0 | 24 | 9/9 | 1.6888 | 0.6136% | 6.3228% |
| boss | D1 Q1+0 | 30 | 9/9 | 1.4636 | 0.50146% | 5.4798% |
| boss | D5 Q3+10 | 1 | 0/9 | 91.211 | 641.85% | 641.85% |
| boss | D5 Q3+10 | 3 | 7/9 | 30.404 | 79.064% | 213.95% |
| boss | D5 Q3+10 | 6 | 9/9 | 15.202 | 22.671% | 106.98% |
| boss | D5 Q3+10 | 12 | 9/9 | 9.5011 | 8.8812% | 66.86% |
| boss | D5 Q3+10 | 18 | 9/9 | 7.0379 | 5.4774% | 49.526% |
| boss | D5 Q3+10 | 24 | 9/9 | 5.8468 | 4.113% | 41.144% |
| boss | D5 Q3+10 | 30 | 9/9 | 5.0673 | 3.3372% | 35.659% |
| boss | D5 Q6+25 | 1 | 0/9 | 55.574 | 237.13% | 237.13% |
| boss | D5 Q6+25 | 3 | 9/9 | 18.525 | 29.21% | 79.043% |
| boss | D5 Q6+25 | 6 | 9/9 | 9.2624 | 8.3757% | 39.522% |
| boss | D5 Q6+25 | 12 | 9/9 | 5.789 | 3.2882% | 24.701% |
| boss | D5 Q6+25 | 18 | 9/9 | 4.2882 | 1.955% | 18.297% |
| boss | D5 Q6+25 | 24 | 9/9 | 3.5625 | 1.4245% | 15.201% |
| boss | D5 Q6+25 | 30 | 9/9 | 3.0875 | 1.1533% | 13.174% |

## 3. Whole encounter — exact source composition, approximate pressure
Enumerated source roster count multisets with weighted branch probabilities sum1 and exact count. 1185 distinct multisets across route/difficulty/conditional encounter variants, 7020 scenario summaries, 28242 weighted roster terms, 0 invalid. Ordinary R24 conditioned no leader; conditional leader separately, no averaging of eligibility. Ranked named base source + actor0 replacement. Legacy exact slot rolls including named replacement. Same party stats throughout one wave: legacy exact map floor, R24 map R.1 matched Body per PVE10 realmRows, named exact Boss floor refs. R30 R30.1 player vs R29 source. 
Sequential focus order by pressure/time descending (constant pressure schedule heuristic, not native AI). Time=sum individual time; each enemy pressure integrated until its estimated elimination. Aggregate losses/time are weighted means across source rosters; no death simulation. Minimum screened N among tested sizes based on means, not guarantee or gate. Full wave screen share also computed from individual rosters (not victory). 

### All finite ordinary routes D5 Q3+10
| Map | B1 minimum N | B2 minimum N | B1 6 time/pool/focus | B2 6 time/pool/focus |
|---|---:|---:|---|---|
| thanh_truc_lam | 6 | — | 49.39s/95.168%/505.78% | 84.976s/249.01%/1211.9% |
| bach_thach_khe | — | — | 45.349s/143.99%/756.02% | 77.496s/369.63%/1868.9% |
| hac_phong_coc | — | — | 48.796s/169.4%/883.4% | 82.537s/442.79%/2083.8% |
| hunt_r02 | 6 | 6 | 26.932s/29.749%/178.49% | 47.409s/64.833%/389% |
| hunt_r03 | 6 | 6 | 9.9188s/31.682%/190.09% | 17.527s/72.711%/436.26% |
| hunt_r04 | — | — | 34.923s/119.67%/593.85% | 56.939s/357.74%/1237.2% |
| hunt_r05 | 6 | 6 | 38.483s/27.963%/167.78% | 63.406s/54.71%/328.26% |
| hunt_r06 | — | — | 31.093s/123.09%/623.13% | 54.185s/379.9%/1376.4% |
| hunt_r07 | 3 | 6 | 15.552s/24.534%/120.54% | 25.623s/75.357%/254.81% |
| hunt_r08 | 6 | — | 28.908s/80.243%/392.98% | 46.97s/244.32%/820.3% |
| hunt_r09 | 6 | — | 26.098s/87.409%/443.14% | 46.115s/272.86%/991.89% |
| hunt_r10 | 6 | 6 | 47.25s/43.343%/260.06% | 84.673s/92.236%/553.41% |
| hunt_r11 | 6 | 6 | 36.169s/30.749%/184.49% | 59.384s/65.064%/390.38% |
| hunt_r12 | 6 | — | 9.9188s/39.703%/191.59% | 17.902s/137.48%/446.96% |
| hunt_r13 | 6 | — | 25.162s/78.565%/377.59% | 41.169s/248.18%/799.89% |
| hunt_r14 | 6 | 6 | 9.2592s/25.474%/152.84% | 16.136s/56.521%/339.13% |
| hunt_r15 | 3 | 6 | 27.579s/20.268%/121.61% | 45.919s/42.149%/252.89% |
| hunt_r16 | 6 | — | 10.349s/37.949%/190.14% | 17.052s/112.77%/398.74% |
| hunt_r17 | 6 | — | 22.231s/51.57%/256.37% | 37.553s/159.23%/552.96% |
| hunt_r18 | — | — | 33.752s/125.23%/644.78% | 55.611s/354.37%/1337.4% |
| hunt_r19 | 3 | 6 | 17.327s/21.132%/126.79% | 28.649s/44.381%/266.29% |
| hunt_r20 | 6 | — | 46.64s/65.346%/307.34% | 78.5s/219.39%/675.88% |
| hunt_r21 | 6 | — | 13.092s/36.441%/182.62% | 21.801s/109.4%/387.02% |
| hunt_r22 | 6 | — | 23.749s/48.934%/241.87% | 41.477s/157.73%/540.65% |
| hunt_r23 | 6 | — | 18.118s/45.234%/271.4% | 32.468s/103.39%/620.36% |
| hunt_r24 | — | — | 35.65s/116.62%/572.12% | 59.154s/361.57%/1218.7% |
| hunt_r25 | 6 | — | 23.634s/83.654%/417.85% | 42.055s/269.89%/947.56% |
| hunt_r26 | 6 | — | 15.764s/36.269%/172.04% | 28.195s/128.12%/401.73% |
| hunt_r27 | 6 | — | 22.675s/74.193%/368.48% | 37.492s/224.6%/778.24% |
| hunt_r28 | 3 | 6 | 34.021s/20.893%/125.36% | 62.065s/45.262%/271.57% |
| hunt_r29 | 6 | — | 9.9188s/34.408%/170.85% | 17.838s/113.34%/392.51% |
| hunt_r30 | 3 | 3 | 5.6133s/10.016%/49.733% | 10.095s/32.992%/114.26% |

### All 25 local leader conditional encounters D5 Q3+10
| Exact leader ID | B1 min N | B2 min N | B1 6 time/pool/focus | B2 6 time/pool/focus |
|---|---:|---:|---|---|
| hunt_r02/c10/leader/thiet_boi_hung | 6 | 6 | 40.175s/34.109%/204.65% | 71.205s/74.085%/444.51% |
| hunt_r03/c10/leader/xich_diem_bao | 6 | 6 | 13.628s/44.504%/267.02% | 24.242s/97.781%/586.69% |
| hunt_r04/c10/leader/han_suong_ho | — | — | 42.568s/132.3%/640.24% | 70.301s/389.66%/1318.9% |
| hunt_r05/c10/leader/ho_yeu_mi_su | 6 | 6 | 48.566s/47.854%/287.12% | 82.569s/99.396%/596.38% |
| hunt_r06/c10/leader/phu_van_thach_linh | — | — | 43.051s/130.95%/633.77% | 76.581s/414.32%/1399.2% |
| hunt_r07/c10/leader/anh_duc_ma_sat | 6 | — | 22.861s/33.871%/155.59% | 37.964s/104.97%/324.46% |
| hunt_r08/c10/leader/han_duc_yeu_nga | — | — | 35.576s/102.85%/502.14% | 58.765s/290.05%/1045.8% |
| hunt_r09/c10/leader/kim_vu_ung | — | — | 36.196s/111.61%/542.28% | 64.392s/350.2%/1202.8% |
| hunt_r10/c10/leader/hac_lien_ma_nu | 6 | — | 46.884s/52.094%/290.52% | 83.439s/121.54%/609.26% |
| hunt_r12/c10/leader/bang_phach_loc | 6 | — | 21.421s/42.022%/217.16% | 37.405s/128.5%/487.56% |
| hunt_r13/c10/leader/hac_vu_yeu_tuong | — | — | 34.811s/102.3%/468.32% | 57.341s/324.61%/982.38% |
| hunt_r14/c10/leader/bach_cot_yeu_nhan | 6 | 6 | 12.714s/33.947%/203.68% | 22.303s/73.231%/439.39% |
| hunt_r16/c10/leader/hac_phong_cung_ky | 6 | — | 21.813s/64.762%/301.93% | 36.879s/198.86%/633.18% |
| hunt_r17/c10/leader/bich_lan_yeu_co | 6 | — | 34.636s/66.885%/342.95% | 60.818s/187.55%/743.76% |
| hunt_r18/c10/leader/huyen_uyen_ma_quan | — | — | 46.897s/157.74%/782.58% | 77.799s/452.11%/1615.4% |
| hunt_r19/c10/leader/bat_tu_huyet_ma | 3 | 6 | 23.943s/24.697%/148.18% | 39.857s/51.994%/311.96% |
| hunt_r21/c10/leader/van_kiem_co_ve | 6 | — | 27.284s/58.92%/270.49% | 48.637s/188.85%/584.65% |
| hunt_r22/c10/leader/hac_nhat_ma_vuong | 6 | — | 26.267s/66.658%/316.29% | 46.533s/220.27%/716.45% |
| hunt_r23/c10/leader/thai_duong_kim_o | 6 | — | 27.464s/72.3%/364.31% | 48.612s/207.44%/817.69% |
| hunt_r24/c10/leader/hon_don_hung_thu | — | — | 49.558s/148.5%/700.1% | 82.798s/463.05%/1480.6% |
| hunt_r25/c10/leader/van_cot_huyet_ho | — | — | 26.385s/102.75%/553.43% | 47.225s/288.05%/1224.4% |
| hunt_r26/c10/leader/hu_khong_yeu_lien | 6 | — | 19.994s/54.682%/238.28% | 36.021s/187.87%/536.48% |
| hunt_r27/c10/leader/thai_co_co_hoang | 6 | — | 33.319s/98.666%/451.32% | 58.023s/313.25%/959.58% |
| hunt_r28/c10/leader/hon_don_co_thu | 6 | 6 | 35.935s/26.665%/154.84% | 65.924s/64.488%/343.53% |
| hunt_r29/c10/leader/hon_don_yeu_thanh | 6 | — | 24.647s/56.127%/261.06% | 45.395s/186.77%/594.8% |

### All 9 named Boss with actual source escort composition
D1 Q1+0 B1 minimum; D5 Q3+10 B1/B2 minimum among1/3/6/12/18/24/30, no admission change. At6 and30 D5 B1.
| Boss ID | D1 min | D5 min | D5 adverse min | 6 time/pool/focus | 30 time/pool/focus |
|---|---:|---:|---:|---|---|
| tmb.boss.thiet_giap_son_vien | 3 | 6 | 18 | 50.741s/76.842%/399.17% | 16.914s/8.4228%/133.06% |
| tmb.boss.xich_viem_lang_vuong | 3 | 12 | 18 | 41.667s/119.95%/636.87% | 13.889s/10.965%/256.68% |
| tmb.boss.bach_doc_chu_hau | 3 | 12 | 18 | 38.75s/124.34%/677.26% | 12.917s/11.629%/237.06% |
| tmb.boss.loi_nguc_tien_tuong | 3 | 6 | 12 | 42.055s/54.778%/292.26% | 14.018s/5.5937%/97.418% |
| tmb.boss.han_nguyet_ao_hau | 3 | 6 | 12 | 27.26s/33.57%/165.8% | 9.0866s/4.0545%/74.909% |
| tmb.boss.u_minh_co_tien | 3 | 6 | 18 | 50.879s/85.375%/411.78% | 16.96s/10.816%/149.33% |
| tmb.boss.cuu_tieu_kiep_long | 3 | 6 | 18 | 23.638s/56.446%/263.2% | 7.8793s/7.7883%/87.735% |
| tmb.boss.bat_diet_huyet_ma_ton | 3 | 6 | 18 | 26.038s/62.397%/295.24% | 8.6793s/8.3807%/98.413% |
| tmb.boss.thai_so_phap_tac_de | 3 | 6 | 12 | 16.453s/39.728%/191.4% | 5.4843s/5.1536%/63.799% |

### All 94 profiles +15 legacy source locations (time/pool/focus)
| ID | Source status | D1 solo Q1 B1 | D5 solo Q3 B1 | D5 six Q3 B1 | D5 six Q3 B2 |
|---|---|---|---|---|---|
| truc_thu | CANDIDATE legacy separate | 7.1333s/12.141%/12.141% | 9.8394s/16.761%/16.761% | 1.6399s/0.46559%/2.7935% | 2.8776s/1.0361%/6.2165% |
| thanh_lang | CANDIDATE legacy separate | 9.6044s/21.562%/21.562% | 13.27s/29.866%/29.866% | 2.2117s/0.82961%/4.9777% | 3.8811s/1.7287%/10.372% |
| hac_lang | CANDIDATE legacy separate | 11.923s/37.336%/37.336% | 16.493s/51.827%/51.827% | 2.7489s/1.7792%/8.6378% | 4.4052s/5.4185%/17.848% |
| nham_giap_thu | CANDIDATE legacy separate | 24.838s/40.273%/40.273% | 34.562s/56.219%/56.219% | 5.7603s/1.5616%/9.3698% | 10.143s/3.2654%/19.592% |
| u_hon | HOLD candidate | 5.8905s/17.576%/17.576% | 8.1766s/24.72%/24.72% | 1.3628s/0.68667%/4.12% | 2.2219s/1.4121%/8.4724% |
| huyet_lang_dau_dan | CANDIDATE legacy separate | 16.999s/67.14%/67.14% | 23.731s/95.006%/95.006% | 3.9552s/2.6391%/15.834% | 6.9646s/5.5184%/33.11% |
| hac_lang_vuong | CANDIDATE legacy separate | 39.361s/207.3%/207.3% | 55.773s/301.65%/301.65% | 9.2956s/10.993%/50.275% | 15.316s/37.595%/109.52% |
| thiet_boi_hung | SOURCE-R24 | 20.609s/24.266%/24.266% | 28.705s/33.804%/33.804% | 4.7842s/0.93901%/5.634% | 8.3951s/1.9567%/11.74% |
| bich_thuy_xa | SOURCE-R24 | 10.016s/29.197%/29.197% | 14.267s/43.198%/43.198% | 2.3778s/1.2%/7.1997% | 4.2074s/2.7123%/16.274% |
| xich_diem_bao | SOURCE-R24 | 5.675s/24.722%/24.722% | 7.9182s/35.115%/35.115% | 1.3197s/0.97541%/5.8524% | 2.3319s/2.2386%/13.432% |
| han_suong_ho | HOLD candidate | 17.027s/51.811%/51.811% | 24.207s/75.897%/75.897% | 4.0344s/2.4146%/12.649% | 6.7421s/6.7036%/26.429% |
| bich_nhan_toan_nghe | SOURCE-R24 | 16.265s/52.048%/52.048% | 23.396s/78.081%/78.081% | 3.8993s/2.6224%/13.013% | 6.3575s/7.8393%/27.112% |
| ho_yeu_mi_su | HOLD candidate | 20.207s/52.625%/52.625% | 28.877s/77.816%/77.816% | 4.8129s/2.1615%/12.969% | 8.5642s/4.7985%/28.791% |
| dang_hon_quy | HOLD candidate | 8.5631s/40.144%/40.144% | 12.092s/58.435%/58.435% | 2.0153s/1.6232%/9.7392% | 3.3439s/3.4513%/20.708% |
| bach_ho_tran_vuc | SOURCE-R24 | 22.921s/24.14%/24.14% | 32.075s/33.956%/33.956% | 5.3458s/0.94322%/5.6593% | 8.8079s/1.8455%/11.073% |
| cot_giap_ma_tuong | SOURCE-R24 | 14.965s/58.286%/58.286% | 21.442s/86.755%/86.755% | 3.5737s/2.8561%/14.459% | 6.2279s/8.8153%/31.937% |
| phu_van_thach_linh | HOLD candidate | 21.271s/53.115%/53.115% | 30.397s/78.538%/78.538% | 5.0662s/2.7108%/13.09% | 9.1435s/9.3775%/30.529% |
| anh_duc_ma_sat | SOURCE-R24 | 11.629s/20.441%/20.441% | 16.144s/28.564%/28.564% | 2.6906s/0.96571%/4.7606% | 4.4331s/2.9497%/10.05% |
| vo_dau_quy_tuong | SOURCE-R24 | 6.943s/20.045%/20.045% | 9.6506s/28.243%/28.243% | 1.6084s/0.96372%/4.7072% | 2.6501s/2.9883%/9.9748% |
| han_duc_yeu_nga | HOLD candidate | 13.732s/48.153%/48.153% | 19.646s/71.572%/71.572% | 3.2744s/1.9881%/11.929% | 5.5111s/4.3981%/26.388% |
| hac_lan_ngu_yeu | SOURCE-R24 | 15.814s/47.29%/47.29% | 22.297s/68.123%/68.123% | 3.7162s/2.3184%/11.354% | 6.038s/7.0588%/23.7% |
| kim_vu_ung | SOURCE-R24 | 14.277s/53.358%/53.358% | 20.129s/76.874%/76.874% | 3.3549s/2.5273%/12.812% | 5.9281s/7.8893%/28.679% |
| hac_lien_ma_nu | HOLD candidate | 8.6155s/31.457%/31.457% | 12.21s/46.139%/46.139% | 2.035s/1.5617%/7.6899% | 3.4008s/4.8472%/16.473% |
| da_du_quy | HOLD candidate | 16.416s/30.843%/30.843% | 23.506s/45.873%/45.873% | 3.9177s/1.488%/7.6456% | 6.5006s/4.2571%/15.984% |
| bach_cot_cuu_anh | SOURCE-R24 | 22.141s/23.194%/23.194% | 31.968s/34.777%/34.777% | 5.3281s/0.96603%/5.7962% | 9.5481s/2.0557%/12.334% |
| u_minh_mieu | SOURCE-R24 | 22.258s/28.377%/28.377% | 31.002s/39.534%/39.534% | 5.1669s/1.0982%/6.589% | 8.4834s/2.3237%/13.942% |
| huyen_vu_tran_hai | HOLD candidate | 22.584s/58.123%/58.123% | 32.274s/85.943%/85.943% | 5.3791s/3.0403%/14.324% | 9.3744s/10.543%/32.592% |
| liet_hoa_su | SOURCE-R24 | 5.675s/24.915%/24.915% | 7.9182s/35.387%/35.387% | 1.3197s/1.2222%/5.8978% | 2.3818s/4.2322%/13.759% |
| bang_phach_loc | HOLD candidate | 17.582s/47.118%/47.118% | 24.942s/68.875%/68.875% | 4.1569s/1.9132%/11.479% | 6.9716s/3.8102%/22.861% |
| hac_vu_yeu_tuong | SOURCE-R24 | 12.273s/35.756%/35.756% | 17.52s/53.02%/53.02% | 2.92s/1.8386%/8.8367% | 4.7775s/5.8081%/18.72% |
| bach_cot_yeu_nhan | SOURCE-R24 | 5.5994s/22.315%/22.315% | 7.753s/31.184%/31.184% | 1.2922s/0.86622%/5.1973% | 2.2519s/1.9219%/11.532% |
| hac_giac_yeu_vien | SOURCE-R24 | 23.401s/23.527%/23.527% | 33.349s/34.352%/34.352% | 5.5581s/0.95422%/5.7253% | 9.0938s/1.8539%/11.124% |
| quy_hoa_phap_su | SOURCE-R24 | 6.3411s/19.048%/19.048% | 8.7458s/26.399%/26.399% | 1.4576s/0.7333%/4.3998% | 2.6121s/1.6812%/10.087% |
| dia_nguc_ma_soai | SOURCE-R24 | 6.0885s/26.206%/26.206% | 8.4628s/36.924%/36.924% | 1.4105s/1.2282%/6.154% | 2.3239s/3.6499%/12.905% |
| hac_phong_cung_ky | HOLD candidate | 17.003s/80.937%/80.937% | 24.232s/119.37%/119.37% | 4.0387s/4.0323%/19.895% | 6.8222s/12.609%/43.043% |
| bich_lan_yeu_co | HOLD candidate | 20.207s/60.26%/60.26% | 28.877s/89.107%/89.107% | 4.8129s/2.4752%/14.851% | 8.6863s/5.7044%/34.227% |
| am_ha_quy_tuong | HOLD candidate | 7.9288s/37.58%/37.58% | 11.196s/54.702%/54.702% | 1.866s/1.5195%/9.117% | 3.3558s/3.4868%/20.921% |
| bang_phach_giao | SOURCE-R24 | 12.647s/33.086%/33.086% | 17.693s/47.079%/47.079% | 2.9488s/1.5784%/7.8465% | 4.981s/4.8734%/16.924% |
| huyen_uyen_ma_quan | SOURCE-R24 | 16.245s/60.332%/60.332% | 23.277s/89.802%/89.802% | 3.8794s/2.9069%/14.967% | 6.3919s/8.2258%/31.044% |
| bat_tu_huyet_ma | SOURCE-R24 | 10.418s/18.413%/18.413% | 14.483s/25.767%/25.767% | 2.4138s/0.71575%/4.2945% | 3.9911s/1.5032%/9.0192% |
| cuu_thien_phuong_hoang | SOURCE-R24 | 23.451s/31.484%/31.484% | 33.568s/46.385%/46.385% | 5.5946s/1.6437%/7.7308% | 9.4164s/5.5185%/17.001% |
| huyet_nguyet_quy_vuong | SOURCE-R24 | 7.0792s/21.139%/21.139% | 9.9515s/30.505%/30.505% | 1.6586s/1.0145%/5.0842% | 2.7618s/3.0457%/10.775% |
| van_kiem_co_ve | HOLD candidate | 20.832s/64.873%/64.873% | 29.77s/95.934%/95.934% | 4.9617s/3.3467%/15.989% | 9.0845s/11.94%/37.998% |
| hac_nhat_ma_vuong | HOLD candidate | 7.9773s/30.287%/30.287% | 11.306s/44.422%/44.422% | 1.8843s/1.5066%/7.4037% | 3.4375s/5.1217%/17.328% |
| cuu_u_thi_hoang | HOLD candidate | 17.317s/32.27%/32.27% | 24.739s/47.886%/47.886% | 4.1231s/1.5717%/7.9811% | 6.9397s/4.6596%/17.005% |
| hu_khong_thien_chu | SOURCE-R24 | 11.206s/21.233%/21.233% | 16.064s/31.743%/31.743% | 2.6773s/1.0704%/5.2906% | 4.6759s/3.4502%/11.826% |
| hu_khong_linh_mieu | SOURCE-R24 | 10.611s/37.205%/37.205% | 14.785s/52.501%/52.501% | 2.4642s/1.4584%/8.7501% | 4.416s/3.3334%/20.001% |
| thai_duong_kim_o | HOLD candidate | 14.688s/50.29%/50.29% | 21.095s/75.324%/75.324% | 3.5158s/2.6098%/12.554% | 6.0121s/8.6052%/27.786% |
| hon_don_hung_thu | SOURCE-R24 | 16.604s/50.183%/50.183% | 23.883s/75.283%/75.283% | 3.9805s/2.5575%/12.547% | 6.6049s/7.9296%/26.728% |
| van_cot_huyet_ho | HOLD candidate | 8.025s/40.539%/40.539% | 11.414s/59.905%/59.905% | 1.9024s/1.664%/9.9841% | 3.4091s/3.8166%/22.9% |
| cuu_u_yeu_ton | SOURCE-R24 | 11.619s/39.918%/39.918% | 16.549s/59.062%/59.062% | 2.7582s/1.9707%/9.8437% | 4.9081s/6.3581%/22.322% |
| hu_khong_yeu_lien | SOURCE-R24 | 6.4714s/17.67%/17.67% | 9.0295s/25.097%/25.097% | 1.5049s/0.85928%/4.1829% | 2.7161s/2.9346%/9.723% |
| cuu_u_huyet_hat | SOURCE-R24 | 10.837s/28.504%/28.504% | 15.281s/41.23%/41.23% | 2.5469s/1.4603%/6.8716% | 4.532s/5.1797%/15.973% |
| diet_gioi_ma_su | SOURCE-R24 | 11.409s/37.133%/37.133% | 16.225s/54.632%/54.632% | 2.7041s/1.8334%/9.1054% | 4.4711s/5.55%/19.231% |
| thai_co_co_hoang | HOLD candidate | 17.291s/52.292%/52.292% | 24.776s/78.141%/78.141% | 4.1293s/2.7857%/13.023% | 7.5604s/10.263%/31.234% |
| hon_nguyen_lan_thu | SOURCE-R24 | 20.937s/19.283%/19.283% | 29.161s/26.862%/26.862% | 4.8601s/0.74617%/4.477% | 8.8665s/1.6165%/9.699% |
| hon_don_co_thu | HOLD candidate | 9.4184s/25.607%/25.607% | 13.299s/37.274%/37.274% | 2.2165s/1.2632%/6.2124% | 4.0879s/4.3354%/14.694% |
| vo_tuong_yeu_long | SOURCE-R24 | 5.675s/22.219%/22.219% | 7.9182s/31.558%/31.558% | 1.3197s/1.0593%/5.2597% | 2.3733s/3.4892%/12.084% |
| hon_don_yeu_thanh | HOLD candidate | 20.94s/73.161%/73.161% | 29.925s/108.19%/108.19% | 4.9874s/3.6483%/18.032% | 9.1316s/12.33%/42.255% |
| hon_nguyen_ma_than | HOLD candidate | 9.9022s/32.364%/32.364% | 13.931s/46.751%/46.751% | 2.3218s/1.5625%/7.7918% | 3.9362s/4.8162%/16.845% |
| hunt_r02/c10/leader/thiet_boi_hung | SOURCE-leader | 77.51s/111.54%/111.54% | 108.16s/155.83%/155.83% | 18.027s/4.3285%/25.971% | 32.191s/9.1787%/55.072% |
| hunt_r03/c10/leader/xich_diem_bao | SOURCE-leader | 20.469s/122.41%/122.41% | 28.599s/167.75%/167.75% | 4.7665s/6.9163%/41.498% | 8.5721s/14.507%/87.043% |
| hunt_r04/c10/leader/han_suong_ho | SOURCE-leader | 45.241s/153.06%/153.06% | 64.39s/221.36%/221.36% | 10.732s/9.5707%/43.033% | 18.259s/28.258%/88.595% |
| hunt_r05/c10/leader/ho_yeu_mi_su | SOURCE-leader | 53.78s/153.17%/153.17% | 76.949s/224.63%/224.63% | 12.825s/6.9347%/41.608% | 23.229s/15.226%/91.357% |
| hunt_r06/c10/leader/phu_van_thach_linh | SOURCE-leader | 56.61s/157.36%/157.36% | 80.999s/229.58%/229.58% | 13.5s/10.607%/44.83% | 24.807s/36.592%/101.35% |
| hunt_r07/c10/leader/anh_duc_ma_sat | SOURCE-leader | 42.369s/95.749%/95.749% | 58.903s/131.94%/131.94% | 9.8171s/6.3517%/26.608% | 16.464s/20.067%/54.84% |
| hunt_r08/c10/leader/han_duc_yeu_nga | SOURCE-leader | 36.418s/144.37%/144.37% | 52.165s/210.69%/210.69% | 8.6942s/9.1848%/43.113% | 14.901s/24.325%/92.075% |
| hunt_r09/c10/leader/kim_vu_ung | SOURCE-leader | 52.662s/244.72%/244.72% | 74.411s/349.77%/349.77% | 12.402s/14.576%/65.792% | 22.303s/46.6%/144.93% |
| hunt_r10/c10/leader/hac_lien_ma_nu | SOURCE-leader | 22.678s/97.512%/97.512% | 32.168s/138.84%/138.84% | 5.3613s/8.215%/31.728% | 9.1219s/26.357%/64.523% |
| hunt_r12/c10/leader/bang_phach_loc | SOURCE-leader | 46.576s/132.3%/132.3% | 66.142s/193.61%/193.61% | 11.024s/5.378%/32.268% | 18.825s/10.906%/65.434% |
| hunt_r13/c10/leader/hac_vu_yeu_tuong | SOURCE-leader | 44.849s/165.45%/165.45% | 64.169s/242.06%/242.06% | 10.695s/11.451%/47.829% | 17.809s/36.976%/99.268% |
| hunt_r14/c10/leader/bach_cot_yeu_nhan | SOURCE-leader | 20.19s/105.67%/105.67% | 27.989s/144.21%/144.21% | 4.6649s/5.3484%/32.09% | 8.2718s/11.22%/67.321% |
| hunt_r16/c10/leader/hac_phong_cung_ky | SOURCE-leader | 45.09s/238.23%/238.23% | 64.334s/346.84%/346.84% | 10.722s/15.651%/67.417% | 18.444s/50.177%/143.05% |
| hunt_r17/c10/leader/bich_lan_yeu_co | SOURCE-leader | 53.78s/175.21%/175.21% | 76.949s/257.01%/257.01% | 12.825s/9.0732%/47.477% | 23.566s/23.203%/107.95% |
| hunt_r18/c10/leader/huyen_uyen_ma_quan | SOURCE-leader | 59.971s/276.49%/276.49% | 86.156s/408.35%/408.35% | 14.359s/16.604%/76.293% | 24.082s/49.243%/157.28% |
| hunt_r19/c10/leader/bat_tu_huyet_ma | SOURCE-leader | 38.175s/81.763%/81.763% | 53.156s/114.69%/114.69% | 8.8593s/3.1859%/19.116% | 14.911s/6.8112%/40.867% |
| hunt_r21/c10/leader/van_kiem_co_ve | SOURCE-leader | 55.443s/193.19%/193.19% | 79.329s/281.4%/281.4% | 13.221s/13.488%/55.895% | 24.653s/47.506%/127.8% |
| hunt_r22/c10/leader/hac_nhat_ma_vuong | SOURCE-leader | 20.999s/96.634%/96.634% | 29.785s/136.52%/136.52% | 4.9641s/8.9851%/33.393% | 9.2224s/30.152%/71.212% |
| hunt_r23/c10/leader/thai_duong_kim_o | SOURCE-leader | 38.957s/150.96%/150.96% | 56.019s/221.92%/221.92% | 9.3364s/11.16%/45.486% | 16.258s/37.108%/97.145% |
| hunt_r24/c10/leader/hon_don_hung_thu | SOURCE-leader | 61.307s/232.04%/232.04% | 88.429s/344.52%/344.52% | 14.738s/15.2%/65.962% | 24.895s/48.385%/138.52% |
| hunt_r25/c10/leader/van_cot_huyet_ho | SOURCE-leader | 21.125s/123.89%/123.89% | 30.074s/178.37%/178.37% | 5.0123s/6.5508%/39.305% | 9.1441s/14.132%/84.791% |
| hunt_r26/c10/leader/hu_khong_yeu_lien | SOURCE-leader | 23.342s/83.857%/83.857% | 32.613s/116.2%/116.2% | 5.4355s/6.6628%/25.931% | 9.988s/22.534%/56.332% |
| hunt_r27/c10/leader/thai_co_co_hoang | SOURCE-leader | 45.733s/157.34%/157.34% | 65.603s/230.39%/230.39% | 10.934s/12.109%/47.964% | 20.388s/43.326%/108.94% |
| hunt_r28/c10/leader/hon_don_co_thu | SOURCE-leader | 24.79s/71.279%/71.279% | 35.033s/103.85%/103.85% | 5.8389s/3.5191%/17.308% | 10.968s/12.302%/41.696% |
| hunt_r29/c10/leader/hon_don_yeu_thanh | SOURCE-leader | 55.73s/216.6%/216.6% | 79.74s/316.03%/316.03% | 13.29s/14.358%/61.71% | 24.781s/48.692%/140.12% |
| tmb.boss.thiet_giap_son_vien | SOURCE-ranked formula | 34.165s/72.346%/72.346% | 122.43s/490.04%/490.04% | 20.406s/20.05%/81.673% | 36.568s/88.927%/222.71% |
| tmb.boss.xich_viem_lang_vuong | SOURCE-ranked formula | 26.047s/98.636%/98.636% | 91.211s/641.85%/641.85% | 15.202s/22.671%/106.98% | 27.535s/83.822%/266.63% |
| tmb.boss.bach_doc_chu_hau | SOURCE-ranked formula | 15.843s/40.967%/40.967% | 54.037s/261.83%/261.83% | 9.0062s/11.618%/43.638% | 15.05s/50.176%/105.41% |
| tmb.boss.loi_nguc_tien_tuong | SOURCE-ranked formula | 26.345s/83.848%/83.848% | 90.763s/534.99%/534.99% | 15.127s/20.929%/89.165% | 25.553s/80.271%/205.42% |
| tmb.boss.han_nguyet_ao_hau | SOURCE-ranked formula | 16.566s/50.831%/50.831% | 56.047s/319.07%/319.07% | 9.3412s/12.891%/53.179% | 15.836s/51.46%/124.75% |
| tmb.boss.u_minh_co_tien | SOURCE-ranked formula | 34.12s/112.28%/112.28% | 121.08s/744.15%/744.15% | 20.18s/24.193%/124.02% | 34.21s/75.498%/292.08% |
| tmb.boss.cuu_tieu_kiep_long | SOURCE-ranked formula | 33.528s/183.41%/183.41% | 118.36s/1201.2%/1201.2% | 19.727s/43.187%/200.19% | 33.686s/163.63%/529.85% |
| tmb.boss.bat_diet_huyet_ma_ton | SOURCE-ranked formula | 36.995s/209.03%/209.03% | 132.76s/1386.4%/1386.4% | 22.127s/49.033%/231.07% | 40.807s/196.89%/658.49% |
| tmb.boss.thai_so_phap_tac_de | SOURCE-ranked formula | 21.72s/120.1%/120.1% | 75.25s/768.73%/768.73% | 12.542s/26.704%/128.12% | 22.635s/103.11%/358.46% |
| thanh_truc_lam/truc_thu | SOURCE-legacy formula | 5.2519s/6.702%/6.702% | 17.1s/42.965%/42.965% | 2.85s/1.1935%/7.1608% | 5.0011s/2.6559%/15.935% |
| thanh_truc_lam/thanh_lang | SOURCE-legacy formula | 7.0382s/11.984%/11.984% | 23.229s/75.932%/75.932% | 3.8715s/2.1092%/12.655% | 6.7935s/4.3952%/26.371% |
| thanh_truc_lam/hac_lang | SOURCE-legacy formula | 8.7081s/20.835%/20.835% | 29.015s/131.16%/131.16% | 4.8359s/4.5025%/21.859% | 7.7498s/13.712%/45.167% |
| thanh_truc_lam/nham_giap_thu | SOURCE-legacy formula | 17.844s/22.064%/22.064% | 62.293s/146.11%/146.11% | 10.382s/4.0586%/24.352% | 18.282s/8.4868%/50.921% |
| thanh_truc_lam/hac_lang_vuong | SOURCE-legacy formula | 27.5s/108.52%/108.52% | 93.615s/672.25%/672.25% | 15.603s/24.499%/112.04% | 25.707s/83.784%/244.08% |
| bach_thach_khe/truc_thu | SOURCE-legacy formula | 5.3236s/6.9164%/6.9164% | 17.48s/45.071%/45.071% | 2.9134s/1.252%/7.5119% | 5.1123s/2.7861%/16.716% |
| bach_thach_khe/thanh_lang | SOURCE-legacy formula | 7.1373s/12.364%/12.364% | 23.765s/79.643%/79.643% | 3.9608s/2.2123%/13.274% | 6.9502s/4.61%/27.66% |
| bach_thach_khe/hac_lang | SOURCE-legacy formula | 8.8333s/21.493%/21.493% | 29.701s/137.56%/137.56% | 4.9502s/4.7225%/22.927% | 7.933s/14.382%/47.374% |
| bach_thach_khe/huyet_lang_dau_dan | SOURCE-legacy formula | 12.387s/37.769%/37.769% | 41.903s/238.04%/238.04% | 6.9839s/6.6121%/39.673% | 12.298s/13.826%/82.957% |
| bach_thach_khe/hac_lang_vuong | SOURCE-legacy formula | 27.914s/111.91%/111.91% | 95.949s/705.02%/705.02% | 15.992s/25.693%/117.5% | 26.348s/87.868%/255.98% |
| hac_phong_coc/truc_thu | SOURCE-legacy formula | 5.4267s/7.2311%/7.2311% | 18.038s/48.252%/48.252% | 3.0064s/1.3403%/8.042% | 5.2755s/2.9827%/17.896% |
| hac_phong_coc/thanh_lang | SOURCE-legacy formula | 7.2799s/12.922%/12.922% | 24.552s/85.248%/85.248% | 4.092s/2.368%/14.208% | 7.1805s/4.9344%/29.606% |
| hac_phong_coc/hac_lang | SOURCE-legacy formula | 9.0137s/22.459%/22.459% | 30.711s/147.24%/147.24% | 5.1184s/5.0547%/24.54% | 8.2026s/15.394%/50.707% |
| hac_phong_coc/huyet_lang_dau_dan | SOURCE-legacy formula | 12.644s/39.443%/39.443% | 43.349s/254.63%/254.63% | 7.2248s/7.0732%/42.439% | 12.722s/14.79%/88.741% |
| hac_phong_coc/hac_lang_vuong | SOURCE-legacy formula | 28.512s/116.88%/116.88% | 99.389s/754.55%/754.55% | 16.565s/27.498%/125.76% | 27.293s/94.041%/273.96% |

## 4. Ecology and combinations
168 historical normal×elite logical camp pair refs, 40 distinct keys, NO activation. New role combinations use actual eligible allies and existing source roster; no new spawn, blanket buff, reward, or random species. Cross-band/unsupplied direct remains HOLD. Local leader conditional replacements not additive. 
| Pair example | Authority | Behavior/counterplay |
|---|---|---|
| Thanh Lang + Huyết Lang Đầu Đàn | legacy possible | Vây săn: chỉ ally sói thật, buff mạnh hơn cùng bucket; cap2 recruit/ICD20s, không chain call. |
| Thiết Bối Hùng + Bích Thủy Xà | R2 ordinary source | Tường giáp + tầm xa; khiên gấu không bảo hộ tự động toàn bầy, xà giữ tầm. |
| Bích Nhãn Toan Nghê + Hàn Sương Hồ | R4 conditional leader | Uy áp giảm công + vùng slow; không auto freeze hoặc nối trạng thái vô hạn. |
| Cốt Giáp Ma Tướng + Phù Văn Thạch Linh | R6 conditional leader | Hoành tảo + root; root không stun, tản khỏi vòng. |
| Ảnh Dực Ma Sát + Vô Đầu Quỷ Tướng | R7 ordinary source | Độc phong + slow vùng; chọn hướng/tâm độc lập, no guaranteed combo. |
| Liệt Hỏa Sư + Băng Phách Lộc | R12 conditional leader | Hỏa sư tấn công, lộc heal thật trong budget; không sinh thêm quái. |
| Địa Ngục Ma Soái + Hắc Phong Cùng Kỳ | R16 conditional leader | Hai đường lao khóa hướng, tránh cùng đường; không teleport. |
| Hư Không Thiên Chu + Hắc Nhật Ma Vương | R22 conditional leader | Root/poison + hỏa vòng, độc/bỏng độc lập và không cap3. |
| Hư Không Yêu Liên + Cửu U Huyết Hạt | R26 ordinary source | Rễ giữ chân + quét độc, không trap actor. |
| Diệt Giới Ma Sư + Thái Cổ Cơ Hoàng | R27 conditional leader | Giảm công quạt + pháo dải, ưu tiên né/phá giáp. |
| Hỗn Nguyên Lân Thú + Hỗn Độn Cổ Thụ | R28 conditional leader | Giáp bảo hộ + drain; ngắt hồi, không immortal. |
| Vô Tướng Yêu Long + Hỗn Độn Yêu Thánh | R29 conditional leader | Thổ tức dải + luân vòng, AI phân hướng. |
| Vạn Kiếm Cơ Vệ + Cửu Thiên Phượng Hoàng | R20 cross-band HOLD | Không kích hoạt phối hợp; hai loài khác cảnh giới, chỉ atlas candidate. |
| Huyền Vũ Trấn Hải + U Minh Miêu | R11 elite direct HOLD | Không mở source; guardian và phục kích chỉ nghiên cứu. |

| All atlas pair keys | Logical refs | Same-band | Cross HOLD |
|---|---:|---:|---:|
| u_hon + huyet_lang_dau_dan | 1 | 1 | 0 |
| truc_thu + nham_giap_thu | 2 | 2 | 0 |
| thanh_lang + huyet_lang_dau_dan | 2 | 2 | 0 |
| hac_lang + nham_giap_thu | 1 | 1 | 0 |
| bich_thuy_xa + huyet_lang_dau_dan | 3 | 0 | 3 |
| thiet_boi_hung + nham_giap_thu | 3 | 0 | 3 |
| xich_diem_bao + han_suong_ho | 6 | 0 | 6 |
| bich_nhan_toan_nghe + han_suong_ho | 6 | 6 | 0 |
| bach_ho_tran_vuc + dang_hon_quy | 3 | 3 | 0 |
| bach_ho_tran_vuc + ho_yeu_mi_su | 3 | 3 | 0 |
| cot_giap_ma_tuong + phu_van_thach_linh | 6 | 6 | 0 |
| vo_dau_quy_tuong + phu_van_thach_linh | 3 | 0 | 3 |
| anh_duc_ma_sat + phu_van_thach_linh | 3 | 0 | 3 |
| hac_lan_ngu_yeu + han_duc_yeu_nga | 6 | 6 | 0 |
| kim_vu_ung + han_duc_yeu_nga | 6 | 0 | 6 |
| bach_cot_cuu_anh + da_du_quy | 3 | 3 | 0 |
| bach_cot_cuu_anh + hac_lien_ma_nu | 3 | 3 | 0 |
| u_minh_mieu + huyen_vu_tran_hai | 6 | 6 | 0 |
| liet_hoa_su + bang_phach_loc | 6 | 6 | 0 |
| hac_vu_yeu_tuong + bang_phach_loc | 6 | 0 | 6 |
| quy_hoa_phap_su + hac_phong_cung_ky | 3 | 0 | 3 |
| hac_giac_yeu_vien + hac_phong_cung_ky | 3 | 0 | 3 |
| dia_nguc_ma_soai + hac_phong_cung_ky | 6 | 6 | 0 |
| bang_phach_giao + am_ha_quy_tuong | 3 | 3 | 0 |
| bang_phach_giao + bich_lan_yeu_co | 3 | 3 | 0 |
| huyen_uyen_ma_quan + am_ha_quy_tuong | 3 | 0 | 3 |
| huyen_uyen_ma_quan + bich_lan_yeu_co | 3 | 0 | 3 |
| cuu_thien_phuong_hoang + van_kiem_co_ve | 6 | 0 | 6 |
| huyet_nguyet_quy_vuong + van_kiem_co_ve | 6 | 6 | 0 |
| hu_khong_thien_chu + cuu_u_thi_hoang | 3 | 3 | 0 |
| hu_khong_thien_chu + hac_nhat_ma_vuong | 3 | 3 | 0 |
| hu_khong_linh_mieu + thai_duong_kim_o | 6 | 6 | 0 |
| hon_don_hung_thu + thai_duong_kim_o | 6 | 0 | 6 |
| cuu_u_yeu_ton + van_cot_huyet_ho | 6 | 6 | 0 |
| cuu_u_huyet_hat + van_cot_huyet_ho | 3 | 0 | 3 |
| hu_khong_yeu_lien + van_cot_huyet_ho | 3 | 0 | 3 |
| diet_gioi_ma_su + thai_co_co_hoang | 6 | 6 | 0 |
| hon_nguyen_lan_thu + hon_don_co_thu | 6 | 6 | 0 |
| vo_tuong_yeu_long + hon_nguyen_ma_than | 6 | 3 | 3 |
| vo_tuong_yeu_long + hon_don_yeu_thanh | 6 | 3 | 3 |

Map habitat tags (forest, rock, wetland, ruins, abyss, celestial sanctum) from MMD per species, no new weather/food/time-of-day/flight physics. MIV02 floor zones/affinity candidate OPEN, current source fixed, R30 fallback fixed. Only source eligible local residents; patrol/aggro/leash and retreat per MMD; pack call max2 existing eligible allies/ICD20s, no chain/spawn. Eight patterns: vây săn (pack/assassin), tường giáp (guard/fighter), kẹp tầm (ranged/caster), khống độc (controller/DOT), phục kích (assassin/berserker), hộ trì (healer/guard), cơ quan (line cannon/fighter), trấn vực (guardian/caster). Each still must check actual legal ready action, source and LOS. No new population/camp activation.
AI utility CF02 horizon3s: useful inflicted/maxHP + prevented ally loss/maxHP + actual heal/maxHP +.25 kill chance − forecast own loss/maxHP − opportunity cost. Target hold .5s or >15% improvement except urgent; path exit time=distance/speed+remaining lock+.1s vs actual release ETA; evaluate8 directions+stay, no pixel clairvoyance. Choose actual target, avoid wasting heal, reserve legal interrupt by ETA; >6 ranked hunters partition into coordination cells ≤6 (proposal only), one shared boss hazard/receipt, no duplicated root/skill/actor. 
Break pressure counts: legal distinct hard25/interrupt35/soft10, same root max, no multi-hit/DoT duplication. During protected cast, qualifying interrupt pressure not double cancellation, threshold cancels unreleased packets, stagger2s. If not enough legal CC, evade/guard instead; no compulsory school. 
| Tier | Threshold | Actual windup | Minimum hard roots | Minimum interrupt roots | Combinations of ≤6 distinct roots (all landed) reaching threshold |
|---|---:|---:|---:|---:|---:|
| Nhân | 100 | 3s | 4 | 3 | 47/84 |
| Tiên | 125 | 3.5s | 5 | 4 | 31/84 |
| Thần | 150 | 4s | 6 | 5 | 17/84 |

These are mathematical count combinations not probabilities/ready skills. Protected windup fixed despite cast speed; actual route, path and skill reach/availability unknown. Real safe geometry and evade exit must be verified. Source counter/summon fields unchanged. No skill roots from unlearned school, no no-cost heal. Candidate naive 30×40×2=2400 pair comparisons per scan, up to9600/s at4Hz before nav and actions; not measured FPS. Local query, .5s regular/.25s urgent scheduling, stagger scans, reuse hazard events; preserve scheduler/caps 30 hunters/40 live/20 camps/200 slots (R6 300). 
## 5. Conquest progression (no new gates or reward)
D1 scouting, D2 familiarity, D3 role combinations, D4 build pressure, D5 challenge. Not new rank/realm or unlock; current legal source and difficulty remain. Boss rank/source and receipt independent of technical origin. Suggested training milestones, no forced order or new achievement.
| Named milestone | Exact territory / floor | Rank | Counterplay focus |
|---|---|---|---|
| tmb.boss.thiet_giap_son_vien | thanh_truc_lam R1.5 | thu_linh | read shield/cone and break |
| tmb.boss.xich_viem_lang_vuong | bach_thach_khe R1.7 | dai_yeu | protect marked ally/read dash |
| tmb.boss.bach_doc_chu_hau | hac_phong_coc R1.9 | yeu_vuong | spread poison and root |
| tmb.boss.loi_nguc_tien_tuong | hunt_r11 R11.6 | thu_linh | three lightning circles |
| tmb.boss.han_nguyet_ao_hau | hunt_r15 R15.7 | dai_yeu | real vs false visual cue |
| tmb.boss.u_minh_co_tien | hunt_r20 R20.10 | yeu_vuong | drain, poison and interrupt |
| tmb.boss.cuu_tieu_kiep_long | hunt_r30 R30.10 | thu_linh | directional lightning and stagger |
| tmb.boss.bat_diet_huyet_ma_ton | hunt_r30 R30.10 | dai_yeu | finite heal, no revival |
| tmb.boss.thai_so_phap_tac_de | hunt_r30 R30.10 | yeu_vuong | explicit elements and cleanse |

Nhân R1 three named +25/60 bestiary first realm band; Tiên R11.6/R15.7/R20.10; Thần R21–29 local ladder, R30.10 three named independent. Existing eligibility and cooldown/retreat/receipt only. Local gear25%, conditional blueprint6%; named rank gear25/60/100%, conditional blueprint10%, grade/recipe/material/XP source caps as exact source encyclopedia, no new grants or phase loot. 
**Balance triage:** design targets for review only routine single D1 6–20s/D5 10–40s; whole finite D1 15–45s, D5 30–75s; leader/named whole wave 30–75s leaving15s of actual90s for movement/recovery; not minimum times or forced stat scaling. If actual legal build has poor time/survival, diagnostic outgoing factor max(1,Tmodel/Ttarget); desired pressure reduction for .8 pool max(0,1−.8/pool); neither is a stat nerf or auto-apply. Preserve source curves/MIV02; no universal HP retune before real gear/kit, compare actual earned rates. 
| Source ordinary D5 Q3+10 solo B1, highest pressure | Time | Pool loss | Diagnostic reduction for .8 pool |
|---|---:|---:|---:|
| huyen_uyen_ma_quan | 23.277s | 89.802% | 10.915% |
| cot_giap_ma_tuong | 21.442s | 86.755% | 7.7868% |
| bich_nhan_toan_nghe | 23.396s | 78.081% | 0% |
| kim_vu_ung | 20.129s | 76.874% | 0% |
| hon_don_hung_thu | 23.883s | 75.283% | 0% |
| hac_lan_ngu_yeu | 22.297s | 68.123% | 0% |
| cuu_u_yeu_ton | 16.549s | 59.062% | 0% |
| diet_gioi_ma_su | 16.225s | 54.632% | 0% |
| hac_vu_yeu_tuong | 17.52s | 53.02% | 0% |
| hu_khong_linh_mieu | 14.785s | 52.501% | 0% |

No conclusion of actual win/TTK. MIV02 variation model already separate. Real build and AI may significantly change risks. Test matched actual seed/gear/body/skills and legal source before changing stats, payout or rarity. Existing per-kill rates do not guarantee same income/hour. Proposed economic review band ±5% earned resource/XP/gear per sim hour under matched conditions, no negative/duplicate ledger; if exceeded stop for explicit owner review, no automatic reward/cap adjustment. Compare real injured/retreat/recovery/respawn/cooldown, professional time away and source rates. 
### Priority D5 tuning review — full source roster, Q3+10 matched
Six ordinary routes and eight conditional leader encounters fail the B1 six-hunter mean pool/time screen. All finish under90s in this model; pool pressure rather than HP alone is the main diagnostic. Relative pressure gap = 1−.8/pool, from rounded displayed values, NOT an automatic ATK scalar. Test legal target selection, spread, guard/heal and safe exits before changing source coefficients; then propose per-action tuning if real builds still fail.

| Exact route/leader | B1 six time | Aggregate loss | Pressure reduction to .8 pool |
|---|---:|---:|---:|
| bach_thach_khe | 45.349s | 144.0% | 44.4% |
| hac_phong_coc | 48.796s | 169.4% | 52.8% |
| hunt_r04 | 34.923s | 119.7% | 33.1% |
| hunt_r06 | 31.093s | 123.1% | 35.0% |
| hunt_r18 | 33.752s | 125.2% | 36.1% |
| hunt_r24 | 35.65s | 116.6% | 31.4% |
| hunt_r04/c10/leader/han_suong_ho | 42.568s | 132.3% | 39.5% |
| hunt_r06/c10/leader/phu_van_thach_linh | 43.051s | 130.9% | 38.9% |
| hunt_r08/c10/leader/han_duc_yeu_nga | 35.576s | 102.8% | 22.2% |
| hunt_r09/c10/leader/kim_vu_ung | 36.196s | 111.6% | 28.3% |
| hunt_r13/c10/leader/hac_vu_yeu_tuong | 34.811s | 102.3% | 21.8% |
| hunt_r18/c10/leader/huyen_uyen_ma_quan | 46.897s | 157.7% | 49.3% |
| hunt_r24/c10/leader/hon_don_hung_thu | 49.558s | 148.5% | 46.1% |
| hunt_r25/c10/leader/van_cot_huyet_ho | 26.385s | 102.8% | 22.1% |

**Candidate compositions to test:** six = one protection/attention role, one sustain/control role, four damage/hybrid; three = one pressure handler and two damage/hybrid; solo = legal self-survival/evade. No forced school, no free heal, guard or taunt. R4/R6/R18/R24 prioritize area exit and escort isolation; R8/R9/R13/R25 local leaders prioritize lanes/target cover and overlapping-phase avoidance. Legacy Bạch Thạch Khê/Hắc Phong Cốc examine finite boss/elite slot pressure, poison and marks; never delete valid escorts to inflate success.
**Opposite risk:** R30 ordinary fallback is much easier for R30.1 reference (B1 six only5.6s); several R30 named waves at N30 single-digit modeled time. No mandatory new gate, HP-by-headcount or R30 species. Review actual contact, skills, readable phases and meaningful difficulty; any opt-in challenge requires explicit approval. No artificial phase HP floor or invulnerability.
**Prior neutral vs tactical sensitivity:** 32/32 D5 direct ordinary single-profile cases pass B1 screen; MIV02 neutral weighted equal-hit advantage Q3+10=82.27%. Different assumptions and metrics; neither is actual win rate. Whole-wave pressure remains separate.

## 6. Decisions and blockers — all OPEN
ECO-D01 B keep source curve, use per-ID time/pressure diagnostics then actual legal kit test (A fixed/no analysis, C growth curve separate). D02 B replace generic local phase with 25 individualized once/life phase proposals (A retain source, C new rank/density separate). D03 B 9 named 38 actions, explicit defense affinity, optional typed break and safe evade (A old source, C new summons/puzzles separate). D04 B source roster local tactical roles, HOLD stays HOLD (A fixed AI, C source/roster expansion separate). D05 B MIV02 bounded random proposal and economy/receipt gate, fixed bosses. D06 B actual phase/seed/receipt/Save/AI/real build verification before any native integration. All new numbers/skills/zone/role/affinity/rounding/phase/pressure targets OPEN; no runtime permission. 
Blockers: 22 no direct,12 absent general leader signature fields, continuous R1 slot levels and physical 600-camp layout unverified; actual full learned/earned school kits incomplete, native global AoE cap and old summon/counter behavior, typed fields, phase consumed/seed/Save state, actual geometry/TTK/AI/performance/reward/economy untested. 94 detailed first-pass profiles achieved at design level, not 94 active species or game balance accepted.
