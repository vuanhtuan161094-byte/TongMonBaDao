# PVE10A — MONSTER & EQUIPMENT POWER BALANCE

09/12/2026 · source pin `6f271db8778bd5f44396043e1a94ff4021ab59a5` · **CALCULATION COMPLETE / P01–P05 OWNER_SELECTED B/B/B/B/B / RESEARCH PARKED / IMPLEMENTATION_NOT_GRANTED**.

Owner verbatim: “Chọn A — PVE10 MONSTER & EQUIPMENT POWER BALANCE. Kế thừa c974cfd8 và HEAD mới nhất PR72. Nghiên cứu định lượng 60 quái, 25 Thủ Lĩnh, 9 Boss, 5 độ khó so với Core đệ tử và trang bị Q1–Q6, +0 đến +25 theo 30 cảnh giới. Đánh giá HP, ATK, DEF, TTK, khả năng sống sót và giá trị nguồn rơi. Không đối chiếu Skill Studio đang nghiên cứu. Lưu số liệu, đề xuất và lựa chọn owner, giữ E03=A, 62 quyết định và mọi LOCK, chưa sửa runtime.”

[Hồ sơ PvE chính](TMB_PVE_FARMING_RESEARCH.md) · [60 loài](TMB_PVE_MONSTER_ENCYCLOPEDIA.md) · [25 Thủ Lĩnh +9 Boss](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md) · [Nguồn rơi và công dụng](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md) · [Dữ liệu tính toán định lượng](TMB_PVE10_POWER_BALANCE_EVIDENCE.json) (blob `b5f690fad725e2eafe3413fdd299b69e223862c4`).

E03=A; 62/62 lựa chọn PVE01–07 giữ nguyên. EXP/Core/Boss/+25 LOCK, ONE GAME, ECONOMY FREEZE, VFX HOLD, TOOLING FREEZE, canonical Save, Q02 PARKED, Q03 sequence, Q04 active separate owner, Q05 PARKED. Không đối chiếu hồ sơ Skill Studio. Chỉ đọc Core, basic physical packet, chỉ số quái, stat/BOM/loot equipment hiện hữu; không repin R24 skill effects. Không sửa số, rates, loot, geometry, skill, item, Save, CI, runtime. Không chạy Godot hoặc QA; đây là nghiên cứu số học, không acceptance.

## 1. Phạm vi, độ phủ và mô hình

- 94 hồ sơ ×5 độ khó =470 dòng chính. 60 anchor gồm 32 R24 SOURCE, 6 legacy CANDIDATE (source per-map riêng), 22 HOLD candidate; 25 SOURCE local leaders và 9 SOURCE ranked Boss tính từ install_boss_spawn. Thêm 15 species×map legacy route ×5 =75 dòng và 9 Boss candidate ×5=45 dòng. Tổng 590 dòng. 405 dòng SOURCE (32×5 +25×5 +9×5 +15×5); không phải 405 trận hoặc 405 loài.
- Q1–Q6 ×26 mức +0–25 ×3 kịch bản Body ×590 dòng = **276.120 tổ hợp** (219.960 tổ hợp thuộc 470 dòng chính), ngoài 12 mốc hiển thị mỗi dòng. Duyệt từng mức, không chỉ 6 milestone. 0 số không hữu hạn, 0 TTK tăng khi tăng +level trong cùng Q (chỉ kiểm tra tính toán, không CI).
- Tiềm Lực=0 để cô lập Core; Tu Vi cùng realm/floor của target. Body matched (cùng realm/floor), lag1 (realm trước floor10; R1 dùng floor trước min1), Body R1.1. Đủ 10 slot trang bị thường cùng realm, đại diện weapon sword; 8 weapon-family raw HP/ATK/DEF giống nhau ở cả 30 realm. Không suy ra kỹ năng/giá/nhịp chiến đấu bằng nhau. Q=0 là naked, Q1+0/Q3+10/Q6+25 là **mốc phân tích** không phải giả định mọi đệ tử đã sở hữu. Không lấy grade/level làm quyền trang bị; actual ownership/paid job/forge/profession/blueprint, loot, equip gate giữ nguyên.
- Tính flat stat và **tất cả bonus tĩnh từng item + cả 10 slot** ở +5/10/15/20/25 từ EnhancementV2. Base set templates lấy raw stat của ordinary base; không tính bonus lineage, affix ngẫu nhiên (có thể dương/âm, không coi model là lower bound tuyệt đối), Chân Văn, proc cường hóa, Pháp bảo/Phù, skill, root, potential thực, heal/pill, status/AI/geometry, first-hit/grid. Không tuyên bố Q2+ item không affix là item hợp lệ. Mọi hiệu ứng điều kiện giữ owner/HOLD.
- TTK = HP quái / DPS liên tục kỳ vọng; TTD = HP đệ tử / DPS quái; L=TTK/TTD là **tỷ lệ HP giả định cần chịu** nếu cả hai giữ contact; L≥1 nghĩa mô hình không có lợi thế sống sót, không phải xác suất chết. L>1 có thể >100%, không phải HP thực bị âm. L≤0.5 chỉ là ngưỡng báo cáo minh họa (không thay HP≤80% pill, F04/A03 policy hay retreat). TTK≤90s là một mục tiêu, không đồng nghĩa thắng finite 90s toàn roster. Không lấy trị số làm hard gate tự động.

### Công thức nguồn

G(r,f)=1.65^(r−1)×1.03^(f−1). Core HP/ATK/DEF = (100,20,12)×G(Tu Vi) + (90,3,7)×G(Body) ở potential=0; cộng flat từ gear rồi nhân (1+ tổng percent_add). SIX_BASE [1,1.08,1.17,1.27,1.38,1.495]. EnhancementV2 MULTIPLIERS [1,1.04,1.08,1.12,1.16,1.25,1.30,1.35,1.40,1.45,1.55,1.60,1.65,1.70,1.75,1.90,1.95,2.00,2.05,2.10,2.25,2.32,2.39,2.46,2.53,2.75]. Flat Q6+25 =4.11125× base; không phải nhân 4.11125 toàn Core. +25 full kit HP percent_add .15, ATK .08, DEF .215; crit, pen, rate, remaining_reduction theo item/full-set channel rule; không cộng DR thẳng, không kích hoạt proc.

Physical neutral ratio1, no elemental matchup: A×(2A/(2A+D×(1−pen)))×(1+clamp(crit−crit_res,0,1)×(crit_damage−1))×(1−DR). Base interval disciple1.6/mob1.65 divided by (1+attack_speed); use expected crit, not random sequence. Source CombatStatsV2.resolve_direct_hit and effective_interval; MapBattleV2 finite 90s, basic defaults only. World action tempo 1.5 scales both intervals in same neutral contact example (world minimum/tick/windup/skill ignored); not elapsed real game, no combat speed change. Candidate stat profiles are not runtime; named source uses legacy origin factor and actual LEVELS; source per-map R1 formula separate.

| Model authority | Exact source/blob |
|---|---|
| Core / hit | [CombatStatsV2](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/6f271db8778bd5f44396043e1a94ff4021ab59a5/godot/src/simulation/combat/combat_stats_v2.gd) `ad35254b800372ab96a1fa328dec694a23b3841d` L94–130, L146–209 |
| Time/finite/basics | [MapBattleV2](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/6f271db8778bd5f44396043e1a94ff4021ab59a5/godot/src/simulation/combat/map_battle_v2.gd) `9076223b7309a71d89981c64c36fb46d8bf3ab27`, L9/690–721/903–913/1411+ |
| 510 base templates | [gear](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/6f271db8778bd5f44396043e1a94ff4021ab59a5/godot/data/equipment/r24_earned_gear.json) `56148d608a228c5f84cfeea75d07a7a691d9872e` |
| Grade/loot/flat/set | [R24EarnedGear](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/6f271db8778bd5f44396043e1a94ff4021ab59a5/godot/src/simulation/equipment/r24_earned_gear.gd) `5ec839846ed1c2bf327dde69eb2e92636cea6abe` L2314–17, L2424–2519, L2756–2870, L3193–3201 |
| +25/XP/static lines | [EnhancementV2](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/6f271db8778bd5f44396043e1a94ff4021ab59a5/godot/src/simulation/equipment/r24_enhancement_v2.gd) `97f440f83fef1e6dd33525d275b5e28a2d2f5c3f` L14–75, L306–339 |
| Encounter | [HuntingMapV2](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/6f271db8778bd5f44396043e1a94ff4021ab59a5/godot/src/simulation/combat/hunting_map_v2.gd) `8207e7a970f815c322415cc6e08e50bb54439e8d`, [MonsterCatalogueV2](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/6f271db8778bd5f44396043e1a94ff4021ab59a5/godot/src/simulation/combat/monster_catalogue_v2.gd) `63ae94b258b8f152a96a60c6d276121d7574a2b9`, [local leader](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/6f271db8778bd5f44396043e1a94ff4021ab59a5/godot/data/combat/r24_local_leaders.json) `95a2752ef71e4da4f1ff03d4bc1a587e525cafec` |
| Named Boss | [install_boss_spawn](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/6f271db8778bd5f44396043e1a94ff4021ab59a5/godot/src/simulation/combat/v63_human_skill_combat_system.gd#L2403) `1db5ec7931d50aed8cbe8a47e156a3b77008b8e0`; human/immortal/divine Boss rows only, exact refs in evidence |
| Loot/precedence | [EQ08](../equipment/R24_EQ08_LOOT_AND_CROSS_SYSTEM_INTEGRATION_20261204.md), [R24 economy](D16_R24_ECONOMY_FINAL_LOCK_20261203.json), [PVE09B](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md) |

Evidence JSON is a read-only calculation snapshot under docs, NOT a new runtime catalogue, tool, QA or data consumer. Columns documented in JSON. Each row contains target HP/ATK/DEF, twelve profiles [hunter HP/ATK/DEF, TTK, TTD, L], three Body-specific sweeps with counts over 156 combinations and minimum +level per Q for positive race and ≤50% loss (null no qualifying level). Raw inputs exact via refs, output max9 significant digits. All 30 realm rows, 145 finite normal-only workload rows, grouped summaries and loot included. Full combination values can be reconstructed from formula and source, not stored as 276k item instances.

## 2. Trang bị và Core xuyên 30 cảnh giới

Mỗi hàng Tu Vi/Body cùng R.1, potential=0; HP/ATK/DEF; all-ten ordinary kits; 0 affix/proc/skill/lineage. Full Q6+25 XP retained threshold and crystal-unit equivalents (minimum retained XP / crystal weight rounded per item), **not costs or attempt count**. Actual failure/ward/downgrade/fees/stock/profession/ownership/service unchanged. Source xấp xỉ giữ cùng tỷ trọng raw flat across realms; 8 weapon families same raw stats all 30. R1 naked 190/23/19, full Q1+0 242.25/28.98/23.75, Q3+10 298.993/33.845/30.514, Q6+25 465.535/51.392/46.812. Full Q6+25 ≈2.45× HP, 2.23× ATK, 2.46× DEF vs naked, not 4.11× Core. Q6+25 is investment chase, not baseline.

| Realm | Naked HP/ATK/DEF | Q1+0 | Q3+10 | Q6+25 | Retained XP full Q6+25 | Crystal-equivalent units |
|---|---|---|---|---|---:|---:|
| R01 | 190 / 23 / 19 | 242.25 / 28.98 / 23.75 | 292.574 / 33.1451 / 29.8995 | 465.535 / 51.3921 / 46.8121 | 116250 | 1170 |
| R02 | 313.5 / 37.95 / 31.35 | 399.712 / 47.8171 / 39.1876 | 482.747 / 54.6895 / 49.3344 | 768.132 / 84.7974 / 77.2404 | 123750 | 1240 |
| R03 | 517.275 / 62.6175 / 51.7275 | 659.526 / 78.898 / 64.6594 | 796.533 / 90.2374 / 81.4014 | 1267.42 / 139.915 / 127.446 | 131250 | 1320 |
| R04 | 853.504 / 103.319 / 85.3504 | 1088.22 / 130.182 / 106.688 | 1314.28 / 148.892 / 134.312 | 2091.24 / 230.86 / 210.286 | 138750 | 1390 |
| R05 | 1408.28 / 170.476 / 140.828 | 1795.56 / 214.8 / 176.035 | 2168.56 / 245.671 / 221.615 | 3450.55 / 380.919 / 346.971 | 146250 | 1470 |
| R06 | 2323.66 / 281.286 / 232.366 | 2962.67 / 354.42 / 290.458 | 3578.13 / 405.358 / 365.665 | 5693.4 / 628.515 / 572.503 | 153750 | 1540 |
| R07 | 3834.05 / 464.121 / 383.405 | 4888.41 / 584.793 / 479.256 | 5903.91 / 668.841 / 603.348 | 9394.11 / 1037.05 / 944.629 | 232500 | 1170 |
| R08 | 6326.18 / 765.8 / 632.618 | 8065.87 / 964.908 / 790.772 | 9741.45 / 1103.59 / 995.524 | 15500.3 / 1711.13 / 1558.64 | 247500 | 1240 |
| R09 | 10438.2 / 1263.57 / 1043.82 | 13308.7 / 1592.1 / 1304.77 | 16073.4 / 1820.92 / 1642.61 | 25575.5 / 2823.37 / 2571.75 | 262500 | 1320 |
| R10 | 17223 / 2084.89 / 1722.3 | 21959.3 / 2626.96 / 2152.88 | 26521.1 / 3004.52 / 2710.31 | 42199.5 / 4658.56 / 4243.39 | 277500 | 1390 |
| R11 | 28418 / 3440.07 / 2841.8 | 36232.9 / 4334.49 / 3552.25 | 43759.8 / 4957.45 / 4472.02 | 69629.2 / 7686.63 / 7001.6 | 292500 | 1470 |
| R12 | 46889.6 / 5676.12 / 4688.96 | 59784.3 / 7151.91 / 5861.21 | 72203.7 / 8179.79 / 7378.83 | 114888 / 12682.9 / 11552.6 | 307500 | 1540 |
| R13 | 77367.9 / 9365.59 / 7736.79 | 98644.1 / 11800.6 / 9670.99 | 119136 / 13496.7 / 12175.1 | 189566 / 20926.8 / 19061.8 | 697500 | 1170 |
| R14 | 127657 / 15453.2 / 12765.7 | 162763 / 19471.1 / 15957.1 | 196575 / 22269.5 / 20088.9 | 312783 / 34529.3 / 31452 | 742500 | 1240 |
| R15 | 210634 / 25497.8 / 21063.4 | 268559 / 32127.3 / 26329.3 | 324348 / 36744.7 / 33146.6 | 516092 / 56973.3 / 51895.9 | 787500 | 1320 |
| R16 | 347546 / 42071.4 / 34754.6 | 443122 / 53010 / 43443.3 | 535174 / 60628.7 / 54691.9 | 851552 / 94006 / 85628.2 | 832500 | 1390 |
| R17 | 573452 / 69417.8 / 57345.2 | 731151 / 87466.4 / 71681.4 | 883038 / 100037 / 90241.7 | 1405060 / 155110 / 141287 | 877500 | 1470 |
| R18 | 946195 / 114539 / 94619.5 | 1206400 / 144320 / 118274 | 1457010 / 165062 / 148899 | 2318350 / 255931 / 233123 | 922500 | 1540 |
| R19 | 1561220 / 188990 / 156122 | 1990560 / 238127 / 195153 | 2404070 / 272352 / 245683 | 3825280 / 422287 / 384653 | 2441250 | 1170 |
| R20 | 2576020 / 311834 / 257602 | 3284420 / 392910 / 322002 | 3966720 / 449380 / 405377 | 6311710 / 696773 / 634677 | 2598750 | 1240 |
| R21 | 4250430 / 514525 / 425043 | 5419290 / 648302 / 531303 | 6545080 / 741477 / 668872 | 10414300 / 1149680 / 1047220 | 2756250 | 1320 |
| R22 | 7013200 / 848967 / 701320 | 8941830 / 1069700 / 876650 | 10799400 / 1223440 / 1103640 | 17183600 / 1896960 / 1727910 | 2913750 | 1390 |
| R23 | 11571800 / 1400800 / 1157180 | 14754000 / 1765000 / 1446470 | 17819000 / 2018670 / 1821000 | 28353000 / 3129990 / 2851050 | 3071250 | 1470 |
| R24 | 19093400 / 2311310 / 1909340 | 24344100 / 2912250 / 2386680 | 29401300 / 3330810 / 3004660 | 46782400 / 5164490 / 4704230 | 3228750 | 1540 |
| R25 | 31504200 / 3813660 / 3150420 | 40167800 / 4805220 / 3938020 | 48512200 / 5495830 / 4957680 | 77191000 / 8521400 / 7761980 | 11043750 | 1170 |
| R26 | 51981900 / 6292550 / 5198190 | 66276900 / 7928610 / 6497740 | 80045100 / 9068130 / 8180170 | 127365000 / 14060300 / 12807300 | 11756250 | 1240 |
| R27 | 85770100 / 10382700 / 8577010 | 109357000 / 13082200 / 10721300 | 132074000 / 14962400 / 13497300 | 210153000 / 23199500 / 21132000 | 12468750 | 1320 |
| R28 | 141521000 / 17131500 / 14152100 | 180439000 / 21585600 / 17690100 | 217923000 / 24688000 / 22270500 | 346752000 / 38279200 / 34867800 | 13181250 | 1390 |
| R29 | 233509000 / 28266900 / 23350900 | 297724000 / 35616300 / 29188700 | 359573000 / 40735200 / 36746400 | 572140000 / 63160700 / 57531800 | 13893750 | 1470 |
| R30 | 385290000 / 46640400 / 38529000 | 491245000 / 58766900 / 48161300 | 593295000 / 67213000 / 60631500 | 944031000 / 104215000 / 94927500 | 14606250 | 1540 |

R30 Q1+0 Body R1.1: HP308.739M vs matched491.245M (~62.85%), ATK52.683M vs58.767M (~89.65%), DEF33.966M vs48.161M (~70.53%). Body lag mostly hurts survival, not a permission to change EXP/Core or add gear substitute. Full Q6+25 R1 116,250 XP/1,170 crystal units; R30 14,606,250 XP/1,540 crystal units at higher band weight. Not achievable from hypothetical free gear or conversion of loot into paid XP. Preserve +25 LOCK and transfer/service receipts.

## 3. Quái thường, Thủ Lĩnh, Boss: kết quả 405 dòng SOURCE

| Body | Kit | L<1 | L≤0.5 | TTK>90s (one target) |
|---|---|---:|---:|---:|
| matched | naked | 77/405 | 9 | 75 |
| matched | Q1+0 | 160/405 | 56 | 35 |
| matched | Q3+10 | 214/405 | 140 | 19 |
| matched | Q6+25 | 353/405 | 276 | 0 |
| lag1 | naked | 48/405 | 9 | 82 |
| lag1 | Q1+0 | 137/405 | 33 | 40 |
| lag1 | Q3+10 | 201/405 | 115 | 21 |
| lag1 | Q6+25 | 341/405 | 262 | 0 |
| Body R1.1 | naked | 20/405 | 9 | 98 |
| Body R1.1 | Q1+0 | 72/405 | 18 | 54 |
| Body R1.1 | Q3+10 | 166/405 | 65 | 29 |
| Body R1.1 | Q6+25 | 309/405 | 242 | 0 |

Counts are source-row conditions, not win rates, not distribution of natural hunters, not equally likely difficulty/encounter. Include 75 legacy per-map rows separately, repeated identities intentionally. Even model max kit leaves 52 source rows with L≥1 at matched Body. 0 rows with TTK>90 doesn't imply survival or finite roster victory. No blanket buff/nerf based on this.

**D5 / Q3+10 / same target Tu Vi:**

| Profile | SOURCE/candidate | L<1 matched Body | L<1 Body R1.1 | Median TTK matched | Max TTK matched |
|---|---|---:|---:|---:|---:|
| 32 R24 ordinary | SOURCE | 27/32 | 14/32 | 17.68 s | 36.20 s |
| 25 local leaders | SOURCE | 0/25 | 0/25 | 70.73 s | 123.77 s |
| 9 ranked Boss | SOURCE formula | 0/9 | 0/9 | 103.13 s | 145.60 s |
| 22 no direct route | HOLD candidate | 6/22 | 1/22 | 25.84 s | 34.29 s |
| 6 legacy identities | CANDIDATE separate | 3/6 | 3/6 | 17.27 s | 57.22 s |

Median uses lower middle for even N, as in evidence. Not actual game DPS. D5 normal matched Q3+10 10/32 at L≤.5 vs BodyR1.1 0/32; 25 leaders/9 bosses zero positive in solo neutral model, not proof of impossible real parties. Boss/elite signature, phase, summon, shield, learned skill, counter, healing, coordinated targeting and actual equipment effects may shift outcomes. 22 HOLD not activation targets.

**Exact example — thiet_boi_hung R2.1, D1, matched:**

| Gear | Hunter HP / ATK / DEF | TTK | TTD | L |
|---|---|---:|---:|---:|
| naked | 313.5 / 37.95 / 31.35 | 34.10s | 38.01s | 89.71% |
| Q1+0 | 399.7125 / 47.8171 / 39.1876 | 24.67s | 53.29s | 46.30% |
| Q3+10 | 493.3387 / 55.8440 / 50.3477 | 19.11s | 77.41s | 24.69% |
| Q6+25 | 768.1323 / 84.7974 / 77.2404 | 10.09s | 179.01s | 5.64% |

Quái source HP450.65625 / ATK23.6808 / DEF56.821875. Q1+0 → Q6+25 TTK ≈2.44× faster, L decreases substantially. No free gear recommendation. For actual single-target farm need compare own actual gear/Body/pills/AI and legal route; avoid interpreting theoretical L as live risk indicator.

**Named Boss D5 / same realm-floor / matched Q6+25** (source formula, no skill):
| Boss exact ID | TTK | L (hypothetical HP loss) |
|---|---:|---:|
| tmb.boss.bat_diet_huyet_ma_ton | 80.42s | 528.11% |
| tmb.boss.cuu_tieu_kiep_long | 67.27s | 419.14% |
| tmb.boss.u_minh_co_tien | 69.13s | 398.27% |
| tmb.boss.thai_so_phap_tac_de | 47.18s | 309.81% |
| tmb.boss.xich_viem_lang_vuong | 56.62s | 280.81% |
| tmb.boss.loi_nguc_tien_tuong | 51.28s | 249.69% |
| tmb.boss.thiet_giap_son_vien | 69.23s | 240.27% |

Selected highest-threat named examples; full nine×5 rows in evidence, not a ranking by actual encounter difficulty. Same R30.10, Bất Diệt D5 higher modeled contact threat than Thái Sơ D5; Cửu Tiêu also higher. Code uses origin factors and named multipliers, rank maps reward/cooldown, not an extra universal stat factor. This is a confirmed static non-monotonicity in R30 relative threat, NOT a confirmed balance defect. Do not alter Boss LOCK, rank, phase, multiplier or force Yêu Vương to have highest basic stat. Need evaluate mechanic-inclusive party and actual earned gear after coordinated approval. A six-focus idealization divides single-target TTK by6 only if all six have same output simultaneously; if enemy focus remains on one, loss on tank still L/6 (e.g. 5.2811/6≈.8802 for Bất Diệt ignoring other mechanics). If six also evenly share incoming, hypothetical L per person ≈L/36; actual AI/aoe/heal/escorts can invalidate both. Not use to change admitted party count.

## 4. Difficulty vs loot: clear source differences

D16 R24 ordinary/local stat D1→D5 factors HP1.6, ATK1.25, DEF1.22. Legacy/named LEVELS D1=.75/.82/.88, D5=2.70/1.65/1.45, D5:D1=3.6/2.0122/1.6477. Both are existing separate contracts, not an accidental double multiplier. R24 source normal count per finite D1–5=3/4/5/6/7; normal material and gear chance per defeated actor independent of D. Legacy finite region yield1/1.35/1.8/2.5/3.5 and rare0/3/8/16/26%; separate reward authority. Local leader gated appearance 1/3/8/16/100% on valid route (replace actor0), not additive actor; named Boss rank fixed. Do not conflate D5=Yêu Vương or apply legacy yield to R24 rolls.

145 ordinary-only finite workload rows (29 map ×5). Model R map.1, Body previous realm floor10, same realm full Q3+10, no leader/named, six equal DPS perfectly focused, no movement/aggro/skills/HP loss concurrency. Exact first roster cycles then uniform remainder; expected summed TTK/6 contact time, not win time or forecast income. D5 ordinary-only is a conditional reference; if leader gate active/ready, D5 substitutes leader; not all actual D5 encounters are ordinary. R30 actor remains R29 and its gear/material source. Commission daily cap unrelated to computed contact time; no guarantee paid income.

| Map | D1 six-contact (s) | D5 six-contact (s) | Material E[qty] D1 → D5 | Expected gear D1 → D5 before cap | D5/D1 ordinary reward per contact |
|---|---:|---:|---|---|---:|
| R2 | 7.96 | 31.59 | none → none (intentional) | .015 → .035 | ~0.588× gear |
| R10 | 13.54 | 54.97 | essence .3→.7; bone1.05→2.45 | .015 → .035 | ~0.575× |
| R20 | 12.48 | 50.49 | essence .45→1.05; bone1.05→2.45 | .015 → .035 | ~0.577× |
| R30 | 1.72 | 6.56 | R29 essence .45→1.05; bone1.05→2.45 | .015 → .035 | ~0.613× |

Finding: higher D does not automatically increase ordinary loot efficiency; here 7/3 count growth is less than contact-time growth. R2 no ordinary material roll is intentional, do not reopen 35%/5%. R30 ordinary lower threat follows deliberate R29 fallback, not proof of weak late Boss or shortage. Can offer lower D for ordinary material goal, high D for verified boss/rare objective and challenge, using existing choices PVE01/PVE03/PVE07. Need actual settled per member-hour, supply/expense, injury, return, eligibility before tuning any rates. No new reward multiplier, cap, material, price, commission, source activation.

### Gear acquisition value, normalized by legitimate actor/receipt (not guaranteed drop)

| Tier | E gear per 100 eligible | Expected actors for 1 gear (uncapped independent roll) | E Q6 per 100 | E actual set pieces per 100 (6 eligible slots/10, fallback ordinary) |
|---|---:|---:|---:|---:|
| normal | .5 | 200 | 0 | 0 |
| elite | 5 | 20 | 0 | .15 |
| thu_linh | 25 | 4 | 0 | 2.25 |
| dai_yeu | 60 | 1.667 | 1.2 | 12.6 |
| yeu_vuong | 100 | 1 | 5 | 36 |

Set roll probabilities conditional on gear 0/5/15/35/60%; actual selection factor six eligible slots from existing set templates (verify realm-specific pool in evidence), not per-target guaranteed set or per-specific piece. Q6 expected one per ~83.33 Dai Yêu or 20 Yêu Vương qualifying actors before gate/cap/availability. One piece per qualifying receipt, no duplicate member or independent rare pool. Normal+elite cap6 per region and24 per sect per sim hour; cannot infer kill cadence, income, gear value in cash or equip need. Candidate set effect not modeled, but raw base stat identical. Upgrade +0, no free enhancement XP. Rare blueprint local6%, named10% under route/forge gate, not free finished gear or rare ingredient. Boss crystal/ward and own recipe rights/market/crafting remain separately valuable; existing source exact once. D13 EXP/essence gates preserved. PVE09B four Luyện Thể material source unknowns remain separate, not opened here.

## 5. Kết luận định lượng và đề xuất owner (historical options; selected in §7)

Five new qualified decision references below are **options only**, not part of the 62 selected PVE01–07. PVE10A owner scope chosen (recorded above) but no approval to change numbers. Recommended package P01–P05=B; no automatic selection. A/C are alternatives not adopted; none grants runtime.

| Ref | A | B — recommended | C | Reason |
|---|---|---|---|---|
| PVE10.P01 — ordinary difficulty & progression | Force equal TTK all species/levels | Keep authored role diversity, use actual hunter gear/Body/source and objective to choose lawful D; review only proven outlier | Defer even qualitative difficulty guidance | 27/32 R24 D5 positive with matched Q3+10, 14/32 with Body R1.1; no generic stat multiplier or new gate. |
| PVE10.P02 — leader/Boss balance | Make rank automatically imply stronger stats and solo viability | Keep Boss LOCK and distinct roles; treat local leaders/named as optional coordinated content; flag R30 static threat inversion for eventual mechanics-inclusive review | Stop all Boss power review until new skill integration | D5 leaders and Boss 0/34 positive in neutral Q3+10 solo; R30 rank is loot/cooldown not scalar. No nerf/buff or change to party count. |
| PVE10.P03 — gear/Body investment baseline | Require Q6+25 as normal progression threshold | Reference ordinary paid/earned gear Q1+0, compare Q3+10 specialization, actual Body and incomplete kits; Q6+25 optional chase | Ignore Body gap and evaluate naked only | Q6+25 ≈2.45× HP vs naked but 52/405 modeled rows still lack positive race; huge retained investment. No free gear/EXP. |
| PVE10.P04 — loot value vs D | Multiply all drop rates by difficulty | Retain per-mob and per-receipt rules/caps; choose D by actual purpose, assess verified net material/usable gear per member-hour and cost; no rate tuning absent evidence | Freeze all recommendations for loot objective | Conditional D5 normal efficiency lower than D1; boss/rare/receipt mix distinct. R2 empty and R30 fallback protected. |
| PVE10.P05 — integration evidence | Rebalance runtime now or bulk QA | Close quantitative baseline; after coordinated owner scope, one focused earned progression/party journey with real HP, kill/loot/expense, Body/gear provenance; only proven narrow defect changes | Park without later balance acceptance | Static no skill/no healing/no roster combat cannot validate overall game; no new CI now. |

PVE10B material-source closure not authorized. No amendment to 62 decisions. Preserve no additional species or source expansion, no new numeric combat targets imposed; only PVE10A calculation and proposals delivered. Future calibration of exact HP/ATK/DEF or rates would require explicit approval and actual evidence with integrated skills; do not preempt ongoing specialist work.

## 6. Limits and continuation

Model assumes neutral physical ratio1 with matched contact, excludes all school/skill dossiers, skill-derived attributes, proc/affix/conditionals, phase changes and pathing; not a guaranteed lower/upper bound or real win chance. No actual runtime save, build, CI, visual/earned/Web acceptance. Evidence includes candidate versus source labels and all-source rows only for summaries; 22 species HOLD remain. No proof yet that specific stat data are defective; only source differences and quantified baseline pressure. Source numerical decisions remain frozen until owner. P01–P05=B subsequently selected by owner; binding closure and PARK conditions in §7.


## 7. OWNER SELECTION — PVE10 FINAL BALANCE CONTRACT / PARK (2026-12-09 13:49 ICT)

Owner verbatim: “Chốt PVE10: P01=B, P02=B, P03=B, P04=B, P05=B. Kế thừa 1ed4e898 và HEAD mới nhất PR72. Lưu đầy đủ lựa chọn owner, hoàn thiện hợp đồng cân bằng PvE và PARK nghiên cứu PvE để chờ tích hợp toàn bộ trường phái. Giữ E03=A, 62 quyết định trước đó và mọi LOCK. Không sửa runtime, không đối chiếu Skill Studio đang nghiên cứu.”

Inherited research commit `1ed4e898f3d230dc1ca9077958c6e1413de04eb9`; latest pre-write Draft PR72 parent `18b59231895584774683e9c26c67f0d4b7302e15`, existing branch only. The quantitative evidence remains pinned at 6f271db8778bd5f44396043e1a94ff4021ab59a5, immutable blob b5f690fad725e2eafe3413fdd299b69e223862c4. Current HEAD is publication ancestry, not a new recalculation, runtime validation, or automatic source repin. Section 5 records the historical alternatives presented before this owner selection; the following qualified decisions supersede their OPEN/recommended status. No extra choices inferred.

| Qualified owner decision | Exact selection | Binding design interpretation | Rejected A/C |
|---|---|---|---|
| PVE10.P01 | B | Preserve authored ordinary-monster diversity. Select lawful difficulty by actual disciple gear, Body, accessible source, goal and individual risk settings already approved in PVE01–07. Review only evidenced outliers. No universal TTK target, stat multiplier, automatic admission threshold or new spawn activation. | No forced equal TTK; no indefinite deferral of qualitative guidance. |
| PVE10.P02 | B | Preserve Boss LOCK and distinct ranks/roles; local leaders and named Boss content are optional coordinated challenges, not mandatory ordinary progression. Record R30 same-realm static threat/rank inversion as an observation for future mechanic-inclusive review, not a proven defect. Preserve actual ranked admission (1–30 eligible, groups ≤6) and legacy exact-six; no new team limit or solo requirement. | No forced rank-to-stat scalar/solo viability; no abandonment of later focused review. |
| PVE10.P03 | B | Q1+0 ordinary earned/paid equipment is a reference baseline; compare Q3+10 specialization and actual Body/incomplete equipment. Q6+25 optional chase, never mandatory progression. Respect legal ownership, paid acquisition, actual gear and realm gates, retained XP, enhancement and transfer contracts. Model full ten-slot kits are comparison fixtures only, not required loadouts, fake grants or new gates. | No Q6+25 mandatory baseline; no ignoring Body/equipment. |
| PVE10.P04 | B | Preserve EQ08 per-actor and per-receipt loot rules, grade/set weights, cap6 per region/24 per sect per simulation hour for normal+elite, separate eligible Boss claims, R2 empty ordinary material rows and R30→R29 ordinary fallback. Select difficulty by goal and actual settled usable gear/material per member-hour, including paid supplies, injuries, return, eligibility and realized expenses. No automatic D multiplier or rate/currency tuning. | No all-drop difficulty multiplier; no freeze of qualitative loot-goal guidance. |
| PVE10.P05 | B | Close numerical baseline and PARK research now. After explicit coordinated owner scope covering integrated schools, conduct one focused earned progression/party journey using real HP, kills, loot, expenses, Body/gear provenance and actual receipt/return/Save continuation. Only investigate demonstrated narrow defects, under applicable later authorization and existing LOCKs. No new QA/CI or runtime activity now; no automatic reopening when an individual school finishes. | No immediate rebalance or bulk QA; no abandonment of later evidence acceptance. |

All five exact choices are **OWNER_SELECTED** (B/B/B/B/B). 62 earlier PVE01–07 choices remain intact; five additional qualified PVE10 choices, 67 selections across these two groups, not a rewrite of the original 62 or an approval of extra proposals. E03=A stays within the 60 original anchor species; existing 25 local leader routes and nine named Boss routes remain distinct. All PVE08/PVE08-X dependencies and HOLDs retained.

### Frozen balance handoff

- Baseline evidence: 94 profiles, five difficulties, 590 analysis rows (470 primary +75 legacy +45 named candidate), 276120 calculated grade/enhancement/Body combinations and 145 conditional ordinary-only finite workloads. Do not reinterpret 405 SOURCE rows as live battles, 52 nonpositive maximum-kit rows as proved defects, or the theoretical TTK/TTD and L as a probability, AI risk cutoff, guaranteed win, or economy income. No new numeric targets approved.
- Keep actual 30 hunters/40 active mobs, 20 current camps, 200 spawn slots (existing R6 exception 300), max6 per group, actual Boss admission, 30s continuous respawn, fixed combat clock and existing injury/pill rules. No 600 camp/200 species activation. One Save, one Warehouse, one reward/transaction authority; exact-once HP0 continuous versus verified finite victory claims.
- Preserve EXP/Core/Boss/+25 LOCK, ECONOMY FREEZE, TOOLING FREEZE, VFX HOLD, character/art locks, Q02 PARKED, Q03 ordering, Q04 existing owner priority, Q05 PARKED; no new queue. R24-PIN effect-level STOP/HOLD, mobility, UI admission, D13 cargo/return dependencies, 22 unconfirmed species routes, 12 leader signature fields, four unconfirmed material-drop IDs and remaining earned/native/Web/visual gates stay unresolved as recorded. No material-source closure or ongoing Skill Studio comparison.
- Reopening condition: explicit owner direction for synchronized integration of the schools and applicable PvE/equipment/production/UI/Save dependencies; recheck live HEAD and actual eligible consumers then, coordinate affected owners, apply existing PVE08 conditional implementation order, and accept only verified earned evidence. Completion of a design file or numerical calculation is not that direction. No prospective scheduling or automatic activation.
- Disposition: **TOTAL PVE DESIGN OWNER_SELECTED / RESEARCH PARKED / IMPLEMENTATION_NOT_GRANTED.** Quantitative reference COMPLETE; runtime balance acceptance NOT_DONE. No new research, source read for skill effects, numerical tuning, runtime/data/Save/CI/VFX/tooling changes, branch, force, cancellation, public deployment or main merge in this closure.

