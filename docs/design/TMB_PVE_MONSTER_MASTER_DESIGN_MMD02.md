# MMD02 — TOTAL NHÂN GIỚI / R4–R10
14/12/2026 ICT · **OWNER_AUTHORIZED_RESEARCH / OPEN CANDIDATES / IMPLEMENTATION_NOT_GRANTED**
Owner: “Chọn B — MMD02 TOTAL NHÂN GIỚI. Kế thừa 1b345e90, nghiên cứu sâu toàn bộ quái R4–R10 theo chuẩn MMD01, tham khảo Sơn Hải Kinh và các nguồn cổ thư, định lượng đầy đủ thuộc tính, chỉ số, kháng, kỹ năng, tập tính và cấp quái tại từng địa điểm. Giữ mọi LOCK, chưa sửa runtime.”
Read pin `c4cdf73d19a5c6f41b97d5e6f75b137875d55de5`; [MMD01](TMB_PVE_MONSTER_MASTER_DESIGN.md) at 1b345e90; [PVE-X](TMB_PVE_X_MONSTER_BOSS_REFOUNDATION.md); [CF02](TMB_COMBAT_FOUNDATION_DESIGN_CF02.md#12-owner-acceptance--2026-12-12-0957-ict), [reset](../decisions/README.md#combat-decision-reset--owner-2026-12-12). Exact 15 R4–R10 (8 normal/7 elite) +10 MMD01=25/60 anchor species with first comprehensive OPEN review. No new ID, realm/floor, source, drop, gear, reward, Save, CI, art, population, economy/EXP/Core/+25 or gameplay edits. 7 local leader source variants listed but not fully redesigned; named bosses separate. 35 remaining species deep profiles pending. Preserve E03=A, ONE GAME, existing actual eligibility and all effective non-combat LOCKs; all earlier Combat mechanics historical, CF02 owner-selected directions not activation. No numeric approval. No merge/Codex Cloud.
- docs/design/D16_MONSTER_ANCHOR_COMBAT_CANDIDATE.json 917114e1b31a162b157feb249e3e5c1c4465fbe2
- docs/design/D16_MONSTER_WORLD_CAMPS_CANDIDATE.json 22b66b1f577d9424eaf0271404a2f859810b7e11
- godot/src/simulation/combat/hunting_map_v2.gd 8207e7a970f815c322415cc6e08e50bb54439e8d
- godot/src/simulation/combat/monster_catalogue_v2.gd 63ae94b258b8f152a96a60c6d276121d7574a2b9
- godot/data/combat/r24_local_leaders.json 95a2752ef71e4da4f1ff03d4bc1a587e525cafec
- docs/design/TMB_PVE10_POWER_BALANCE_EVIDENCE.json b5f690fad725e2eafe3413fdd299b69e223862c4
- docs/design/TMB_PVE_MONSTER_MASTER_DESIGN.md 6840fc3b595ad481facda72696c65c1e79c339e8
- docs/design/TMB_PVE_X_MONSTER_BOSS_REFOUNDATION.md ce246d1cc6e0b925082e20325a8ba7ae1fb91c99
- docs/design/TMB_COMBAT_FOUNDATION_DESIGN_CF02.md e010eaacfb289d51102816b963df67d983bef23e

## 1. Source research and lore discipline
S1 [Sơn Hải Kinh — Nam Sơn Kinh](https://zh.wikisource.org/zh-hans/%E5%B1%B1%E6%B5%B7%E7%B6%93/%E5%8D%97%E5%B1%B1%E7%B6%93): Thanh Khâu nine-tailed fox, Anh Thủy human-faced fish. Mượn motif, không đồng nhất biến thể game; Băng/Kim stats are authored.
S2 [Nhĩ Nhã — Thích Thú](https://ctext.org/er-ya/shi-shou/ens): Toan Nghê (狻麑) described as a cat-like beast eating tigers/leopards. Later lion identification; no claim source says Dương or dragon parentage.
S3 [Lễ Ký chú sớ — Khúc Lễ Thượng](https://zh.wikisource.org/zh-hans/%E7%A6%AE%E8%A8%98%E8%A8%BB%E7%96%8F/%E6%9B%B2%E7%A6%AE%E4%B8%8A), [Palace Museum research](https://www.dpm.org.cn/impress/talk/203220.html): Bạch Hổ western directional emblem; do not make a minor hunting target the original sacred guardian or override its authored Dương element.
S4 [Sơn Hải Kinh — Hải Ngoại Tây Kinh](https://ctext.org/shan-hai-jing/hai-wai-xi-jing/zhs): Hình Thiên fights after loss of head; inspiration only, not actual Hình Thiên.
S5 [Liêu Trai Chí Dị — Thanh Phượng](https://www.shidianguji.com/book/XYXLZZY/chapter/1l6393j2mijag): transformed foxes, domestic lives and relationships; fox race not inherently evil. No charm mind control inferred.
S6 [Tây Du Ký — hồi27](https://www.shidianguji.com/book/NA11023/chapter/1k2ght724lfza): thi ma/di cốt as narrative motifs; no identity as Bạch Cốt Phu Nhân.
S7 [Tây Sơn Kinh quotation in Cổ Kim Đồ Thư Tập Thành](https://www.shidianguji.com/book/GJTS19/chapter/1lp9si93t8tgk): Văn Diêu Ngư fish with bird wings, auspicious agricultural motif; not automatically hostile. Ngư Yêu only inspired by diversity.
S8 [Hoài Nam Tử — Bản Kinh Huấn](https://ctext.org/huainanzi/ben-jing-xun/zhs): Hậu Nghệ killed Cửu Anh at Hung Thủy. No claim this passage specifies nine heads, exact game elements or power. Nine-head di cốt adaptation is game art proposal, not nine actors or packets.
Other species ORIGINAL, not falsely sourced exact names: Đăng Hồn Quỷ, Phù Văn Thạch Linh, Ảnh Dực Ma Sát, Hàn Dực Yêu Nga, Kim Vũ Ưng, Hắc Liên Ma Nữ, Dạ Du Quỷ. Source grade MOTIF / ORIGINAL; no invented classical passage. All Chinese glosses proposed. Ecology/weather/day/night lore only; no new simulation or recruitment/taming.

## 2. Common units and contract (MMD01/CF02)
16 channels HP/ATK/DEF plus 13 secondary; ten elements Kim/Mộc/Thủy/Hỏa/Thổ/Lôi/Phong/Băng/Dương/Âm, twelve typed status bonuses (pp), all explicit immunity false for this batch. Generic effect resistance plus typed bonus **once**, p=clamp(p0+effect_hit−generic−typed,0,1); immunity precedence first, no automatic duration penalty; status-specific duration/magnitude stated. Proposed typed consumer unimplemented, not proof of runtime. Primary HP/ATK/DEF reference remains SOURCE if exact R24 row exists, otherwise D16 candidate HOLD. No HP tuning or stat multiplier authorized. Use actual species rank/element, never change source to match myth. No independent dodge/accuracy, mana, stamina, extra power stat or elemental reaction engine.
CF02 FD03 k=2 comparator; effective DEF uses shared shred then private penetration, independent mitigation remaining composition; shield capacity separate; D1–D5 source authoring no second tier or legacy multiplier. FD06 Kim>Mộc>Thổ>Thủy>Hỏa>Kim 1.25/.8; extension elements neutral absent authorized explicit rule. No blanket Dương>Âm or Hỏa>Băng. Basic interval max(.25,T0/(1+AS)), windup/recovery occupancy, ordinary no reset; skill CD/commit and phase rights follow PVE-X candidate. On positive loss apply contact status unless declared pulse/buff. On interrupt before commit no hit; cancel unreleased packets, next-ready no earlier than original start+CD; .5s recovery; all new parameters review required. Shapes in design cells, range check & LOS/path at commit, no universal target cap3; projectile single by defined collision; movement no iframe/wall bypass. Fixed geometry declared at windup; no retarget within cast. One action/root/phase/target gen, no duplicated receipt. DoT snapshot total coefficient split 1s ticks, no child crit/lifesteal/recursion; same family/source refresh higher remaining budget, no implicit cross-source stacking policy beyond CF02 review. Same-category marks/shreds/slows/guards proposed strongest same source; across sources not auto stacked, explicit owner review; independent chance and duration, no chain lock. All successful legal self buff deterministic. Once/life traits latch across heal/return/reload (HOLD if Save needs field). No extra reward, body/EXP changes. Actual continuous R1 slot levels still not re-extracted, not part of MMD02.
AI distances aggro/leash/patrol/max assist/radius/ICD; zero disables. Role decisions limited local candidates & actual paths; no per-frame global planner. Phase trait not combined with local leader replacement; no spawn/call chain, no new physical camp activation. Counterplay readable structured telegraph, not vision AI, art requirements not produced.

## 3. Actual R4–R10 finite source locations and candidate overlays
| Map / ID | Ordinary SOURCE actual level | Local leader exact source ID / level | E03=A logical elite candidate (anchor level, not source) |
|---|---|---|---|
| Hắc Thạch Cổ Động hunt_r04 | Bích Nhãn Toan Nghê R4.10 (Lv40) | hunt_r04/c10/leader/han_suong_ho R4.7 (Lv37) | Hàn Sương Hồ R4.7 (Lv37) |
| Xích Diễm Cốc hunt_r05 | Bạch Hổ Trấn Vực R5.2 (Lv42) | hunt_r05/c10/leader/ho_yeu_mi_su R5.8 (Lv48) | Hồ Yêu Mị Sư R5.8 (Lv48); Đăng Hồn Quỷ R5.7 (Lv47) |
| U Minh Hoang Nguyên hunt_r06 | Cốt Giáp Ma Tướng R6.9 (Lv59) | hunt_r06/c10/leader/phu_van_thach_linh R6.8 (Lv58) | Phù Văn Thạch Linh R6.8 (Lv58) |
| Huyết Linh Uyên hunt_r07 | Ảnh Dực Ma Sát R7.2 (Lv62); Vô Đầu Quỷ Tướng R7.3 (Lv63) | hunt_r07/c10/leader/anh_duc_ma_sat R7.2 (Lv62) | Phù Văn Thạch Linh R6.8 (Lv58) |
| Hư Phong Vực hunt_r08 | Hắc Lân Ngư Yêu R8.5 (Lv75) | hunt_r08/c10/leader/han_duc_yeu_nga R8.9 (Lv79) | Hàn Dực Yêu Nga R8.9 (Lv79) |
| Vạn Yêu Thành hunt_r09 | Kim Vũ Ưng R9.5 (Lv85) | hunt_r09/c10/leader/kim_vu_ung R9.5 (Lv85) | Hàn Dực Yêu Nga R8.9 (Lv79) |
| Thiên Kiếp Hoang Địa hunt_r10 | Bạch Cốt Cửu Anh R10.9 (Lv99) | hunt_r10/c10/leader/hac_lien_ma_nu R10.8 (Lv98) | Hắc Liên Ma Nữ R10.8 (Lv98); Dạ Du Quỷ R10.9 (Lv99) |

D1–5 separate difficulty, source R24 finite counts3/4/5/6/7, optional local leader replaces first actor if eligible (not extra actor); no direct elite spawn from candidate camp list. Source leader own stats/blueprint, distinct from ordinary or elite anchor. R4 ordinary R4.10 > R5 ordinary R5.2 in displayed level, R7 two distinct floors, R6 & R8 elite candidates borrowed into R7/R9: do not force monotonic per-map level or activate cross-realm. Keep original exact levels; research habitat level placement later. 8 normals have direct ordinary source; seven elites no direct ordinary route, of which five have local leader source variants. Đăng Hồn Quỷ, Dạ Du Quỷ no direct/leader route. Actual earned wins not checked.

## 4. Fifteen individual profiles (all NEW design OPEN)

### Hàn Sương Hồ — `han_suong_ho`
**Identity:** 寒霜狐 · elite/yeu_thu/yeu_thu · ice · R4.7 (Lv37). Source role pack_leader; proposed behavior below (no role/element runtime change).
**Lore/source:** MOTIF S1: hồ Thanh Khâu có chín đuôi, tiếng như trẻ nhỏ. Không đồng nhất; Hàn Sương Hồ là hồ tu Băng, một đuôi chính, 2 dải sương chỉ visual.
**Morphology:** Hồ lông trắng xanh, tai nhọn, đuôi dày; dài1.3, cao .78, collision .39 ô. Lông phủ băng không phải giáp đá.
**Ecology:** Hốc lạnh trong Hắc Thạch Cổ Động, nằm kín ban ngày (lore), ăn linh thảo/lưu khí; đơn/cặp nếu đã có ally, không tạo bầy. Sương vùng đá lạnh là lore, không global weather.
**Actual source:** HOLD direct ordinary/elite.
**Separate leader variant:** hunt_r04/c10/leader/han_suong_ho R4.7 (Lv37).
**Logical candidate locations:** hunt_r03/c08/1@R4.7 (Lv37); hunt_r03/c08/2@R4.7 (Lv37); hunt_r03/c09/1@R4.7 (Lv37); hunt_r03/c09/2@R4.7 (Lv37); hunt_r03/c10/1@R4.7 (Lv37); hunt_r03/c10/2@R4.7 (Lv37); hunt_r04/c08/1@R4.7 (Lv37); hunt_r04/c08/2@R4.7 (Lv37); hunt_r04/c09/1@R4.7 (Lv37); hunt_r04/c09/2@R4.7 (Lv37); hunt_r04/c10/1@R4.7 (Lv37); hunt_r04/c10/2@R4.7 (Lv37). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R4.7 (Lv37) | 1307.032/134.8364/113.0009 | 1463.876/142.9266/118.651 | 1646.86/151.0168/124.301 | 1855.985/159.107/131.0811 | 2091.251/168.5456/137.8611 |
| Separate SOURCE leader hunt_r04/c10/leader/han_suong_ho | R4.7 (Lv37) | 3388.601/140.9654/123.2737 | 3795.233/149.4233/129.4374 | 4269.637/157.8812/135.6011 | 4811.813/166.3391/142.9975 | 5421.762/176.2067/150.394 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | HOLD | 1.16 | 1.15 |
| attack_speed | HOLD | 0.07 | 0.05 |
| cast_speed | HOLD | 0 | 0.08 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.075 | 0.07 |
| crit_damage | HOLD | 1.5 | 1.55 |
| crit_resistance | HOLD | 0.08 | 0.06 |
| defense_penetration | HOLD | 0 | 0 |
| effect_hit | HOLD | 0 | 0.08 |
| effect_resistance | HOLD | 0.12 | 0.1 |
| damage_reduction | HOLD | 0 | 0 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | HOLD | 0% | 0% |
| wood | HOLD | 0% | 5% |
| water | HOLD | 0% | 12% |
| fire | HOLD | 0% | 0% |
| earth | HOLD | 0% | 0% |
| lightning | HOLD | 0% | 0% |
| wind | HOLD | 0% | 5% |
| ice | HOLD | 22% | 32% |
| yang | HOLD | 0% | 0% |
| nether | HOLD | 0% | 5% |

**Typed status resistance NEW pp, no immune:** stun 8; root 10; slow 30; freeze 35; silence 5; poison 8; burn 0; knockback 5; taunt 5; mark 0; defense_down 0; attack_down 0. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 6/12/3/1/4/20; Kite 4–5 ô; HP≤18% rút một lần/life tối đa3 ô/1.5s nếu lối hợp lệ; không teleport. Ưu tiên cụm có ≥2 địch, nếu solo vẫn dùng chiêu trên 1 mục tiêu. 
**Basic exact ref** `tmb.monster.skill.han_suong_ho.basic`: reach 1.55 ô, base interval 2.1s, effective candidate 2s, windup 0.35s, recovery 0.35s, ratio 1, physical; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.han_suong_ho.signature`: Sương Hồ Kết Giới; geometry vòng R2.4 tâm tầm5; khóa tâm lúc báo; ratio 1.1 ATK; windup 1.2s, CD 12s, recovery 0.5s; Băng, slow35%/3s p85%; mọi nạn nhân hợp lệ trong vòng, once/gen, không freeze tự động. Counterplay and interruption per contract.
**Trait/phase:** 55% HP một lần/life: vòng R2.5 tâm tầm5, báo1.3s, 1 ATK Băng, slow40%/3s p85%; cùng khóa slow giữ mạnh hơn, không cộng; leader variant riêng, không chạy trait này cùng leader.
**Counterplay/art:** Tách cụm, dùng tầm xa/ngắt trước cast. Băng trung tính Ngũ Hành; Hỏa không tự khắc Băng. Cảnh báo vòng lam nhạt, mảnh băng sát mặt đất, hơi thở lạnh. (art requirement only).
**Loot current source:** No direct ordinary/elite drop authority; do not grant candidate material. Separate leader hunt_r04/c10/leader/han_suong_ho: source blueprint_probability 6%, existing conditional source/consumer/claim only; no copied ordinary rate. Current phase 45% attack_speed 12%/6s, source signature present authored_not_runtime; PVE-X local-leader candidate separate, NOT adopted on ordinary/elite profile. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

### Bích Nhãn Toan Nghê — `bich_nhan_toan_nghe`
**Identity:** 碧眼狻猊 · normal/yeu_thu/di_thu · yang · R4.10 (Lv40). Source role fighter; proposed behavior below (no role/element runtime change).
**Lore/source:** MOTIF S2: Nhĩ Nhã Thích Thú mô tả Toan Nghê giống mèo lớn, có thể ăn hổ báo; game biến thể sư thú mắt ngọc, không khẳng định chính con của rồng.
**Morphology:** Thân sư tử, bờm cuộn đá, mắt xanh ngọc, dài1.8 cao1.15 collision .55 ô.
**Ecology:** Lãnh địa đá cổ, nằm gần cửa động, ăn thú nhỏ (lore); hiếu chiến khi bị xâm nhập, không tự săn thực thể nghề nghiệp.
**Actual source:** Hắc Thạch Cổ Động hunt_r04 R4.10 (Lv40).
**Separate leader variant:** none.
**Logical candidate locations:** hunt_r04/c01/1@R4.10 (Lv40); hunt_r04/c01/2@R4.10 (Lv40); hunt_r04/c02/1@R4.10 (Lv40); hunt_r04/c02/2@R4.10 (Lv40); hunt_r04/c03/1@R4.10 (Lv40); hunt_r04/c03/2@R4.10 (Lv40); hunt_r04/c04/1@R4.10 (Lv40); hunt_r04/c04/2@R4.10 (Lv40); hunt_r04/c05/1@R4.10 (Lv40); hunt_r04/c05/2@R4.10 (Lv40); hunt_r04/c06/1@R4.10 (Lv40); hunt_r04/c06/2@R4.10 (Lv40); hunt_r04/c07/1@R4.10 (Lv40); hunt_r04/c07/2@R4.10 (Lv40); hunt_r04/c08/1@R4.10 (Lv40); hunt_r04/c08/2@R4.10 (Lv40); hunt_r04/c09/1@R4.10 (Lv40); hunt_r04/c09/2@R4.10 (Lv40); hunt_r04/c10/1@R4.10 (Lv40); hunt_r04/c10/2@R4.10 (Lv40). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Hắc Thạch Cổ Động | R4.10 (Lv40) | 1314.082/141.5481/122.4992 | 1471.772/150.041/128.6241 | 1655.743/158.5339/134.7491 | 1865.996/167.0267/142.099 | 2102.531/176.9351/149.449 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | 0.92 | 0.92 | 0.96 |
| attack_speed | -0.07 | -0.07 | -0.04 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.045 | 0.045 | 0.055 |
| crit_damage | 1.6 | 1.6 | 1.6 |
| crit_resistance | 0.02 | 0.02 | 0.04 |
| defense_penetration | 0 | 0 | 0 |
| effect_hit | 0 | 0 | 0.04 |
| effect_resistance | 0.03 | 0.03 | 0.045 |
| damage_reduction | 0 | 0 | 0.02 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | 0% | 0% | 5% |
| wood | 0% | 0% | 0% |
| water | 0% | 0% | 0% |
| fire | 0% | 0% | 8% |
| earth | 0% | 0% | 10% |
| lightning | 0% | 0% | 0% |
| wind | 0% | 0% | 5% |
| ice | 0% | 0% | 0% |
| yang | 15% | 15% | 25% |
| nether | 0% | 0% | 0% |

**Typed status resistance NEW pp, no immune:** stun 12; root 8; slow 8; freeze 5; silence 10; poison 5; burn 5; knockback 18; taunt 12; mark 0; defense_down 0; attack_down 10. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 5.5/12/3/0/0/0; Đối diện kẻ địch gần, chọn hướng quạt chứa nhiều địch, giữ HP và leash; không rút theo HP. 
**Basic exact ref** `tmb.monster.skill.bich_nhan_toan_nghe.basic`: reach 2 ô, base interval 1.95s, effective candidate 2.03125s, windup 0.45s, recovery 0.42s, ratio 1.05, physical; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.bich_nhan_toan_nghe.signature`: Toan Nghê Hống; geometry quạt120° R3.8, hướng khóa; ratio 1.45 ATK; windup 1s, CD 10s, recovery 0.4s; Dương, giảm ATK10%/3s p75%; cùng category giữ mức mạnh hơn, không fear/knockback tự phát. Counterplay and interruption per contract.
**Trait/phase:** Thường, không phase. Lãnh địa không phải aura gây dmg liên tục.
**Counterplay/art:** Đánh sườn, né quạt, dồn burst khi hồi thế. Dương trung tính theo CF02; không gán hắc/âm yếu hơn. Bờm sáng và gợn âm vàng, không che quạt. (art requirement only).
**Loot current source:** Hắc Thạch Cổ Động: tmb.monster.material.r04.essence ×1 (10%); tmb.monster.material.r04.bone ×1 (35%); finite settlement only, existing earned gear/commission/progression source separate. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

### Hồ Yêu Mị Sư — `ho_yeu_mi_su`
**Identity:** 狐妖魅師 · elite/yeu_thu/yeu_nhan · metal · R5.8 (Lv48). Source role fighter; proposed behavior below (no role/element runtime change).
**Lore/source:** MOTIF S1+S5: hồ Thanh Khâu và Liêu Trai Thanh Phượng (hồ hóa nhân, có đời sống gia đình). Chọn hồ tu hóa hình, không coi mọi hồ yêu là ác/ma nữ hay Cửu Vĩ.
**Morphology:** Hồ nữ hóa hình, tai/đuôi còn rõ, pháp phiến kim văn; cao1.35 collision .38 ô; một thân, không clone actor.
**Ecology:** Lãnh địa di tích Xích Diễm Cốc, tránh đám đông; hút linh khí (lore), không thao túng đệ tử ngoài kỹ năng.
**Actual source:** HOLD direct ordinary/elite.
**Separate leader variant:** hunt_r05/c10/leader/ho_yeu_mi_su R5.8 (Lv48).
**Logical candidate locations:** hunt_r05/c08/2@R5.8 (Lv48); hunt_r05/c09/1@R5.8 (Lv48); hunt_r05/c10/2@R5.8 (Lv48). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R5.8 (Lv48) | 2759.089/242.1621/209.573 | 3090.18/256.6918/220.0516 | 3476.452/271.2215/230.5303 | 3917.907/285.7513/243.1047 | 4414.543/302.7026/255.6791 |
| Separate SOURCE leader hunt_r05/c10/leader/ho_yeu_mi_su | R5.8 (Lv48) | 7153.194/253.1695/228.6251 | 8011.577/268.3596/240.0563 | 9013.024/283.5498/251.4876 | 10157.54/298.74/265.2051 | 11445.11/316.4618/278.9226 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | HOLD | 1.16 | 1.02 |
| attack_speed | HOLD | 0.07 | 0 |
| cast_speed | HOLD | 0 | 0.1 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.075 | 0.06 |
| crit_damage | HOLD | 1.5 | 1.55 |
| crit_resistance | HOLD | 0.08 | 0.06 |
| defense_penetration | HOLD | 0 | 0.02 |
| effect_hit | HOLD | 0 | 0.12 |
| effect_resistance | HOLD | 0.12 | 0.12 |
| damage_reduction | HOLD | 0 | 0 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | HOLD | 22% | 28% |
| wood | HOLD | 0% | 5% |
| water | HOLD | 0% | 0% |
| fire | HOLD | 0% | 0% |
| earth | HOLD | 0% | 0% |
| lightning | HOLD | 0% | 0% |
| wind | HOLD | 0% | 5% |
| ice | HOLD | 0% | 0% |
| yang | HOLD | 0% | 0% |
| nether | HOLD | 0% | 8% |

**Typed status resistance NEW pp, no immune:** stun 8; root 8; slow 10; freeze 5; silence 20; poison 10; burn 0; knockback 5; taunt 18; mark 15; defense_down 0; attack_down 0. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 6/12/3/0/0/0; Ưu tiên caster địch đang chuẩn bị hoặc vừa cast từ sự kiện công khai; nếu không có thì địch hợp lệ tầm6 gần nhất; kite4 ô. 
**Basic exact ref** `tmb.monster.skill.ho_yeu_mi_su.basic`: reach 4 ô, base interval 2.15s, effective candidate 2.15s, windup 0.45s, recovery 0.35s, ratio 0.85, metal; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.ho_yeu_mi_su.signature`: Mị Nhãn Đoạt Tâm; geometry đơn tầm6, projectile hình ấn tốc9 ô/s; ratio 0.9 ATK; windup 1.3s, CD 13s, recovery 0.5s; Kim, silence1s p75% khi loss dương, chỉ ngăn cast mới; không đổi phe/mất điều khiển/khóa ordinary attack. Ngắt cast đang chạy cần quyền riêng, không ngầm cấp. Counterplay and interruption per contract.
**Trait/phase:** 45% HP một lần/life: đơn tầm6 .8 ATK Kim, silence1.2s p80%, báo1.2s recovery .5s; không rearm. Nếu target còn silence thì ưu tiên kẻ khác hợp lệ.
**Counterplay/art:** Hỏa khắc Kim, đứng ngoài tầm hoặc ngắt thi pháp; AI không đọc cooldown bí mật. Mắt vàng, vòng kim văn và dấu cấm phép rõ, không flash toàn màn. (art requirement only).
**Loot current source:** No direct ordinary/elite drop authority; do not grant candidate material. Separate leader hunt_r05/c10/leader/ho_yeu_mi_su: source blueprint_probability 6%, existing conditional source/consumer/claim only; no copied ordinary rate. Current phase 45% attack_speed 12%/6s, source signature control_signature field only, not general signature; PVE-X local-leader candidate separate, NOT adopted on ordinary/elite profile. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

### Đăng Hồn Quỷ — `dang_hon_quy`
**Identity:** 燈魂鬼 · elite/quy_toc/quy_toc · nether · R5.7 (Lv47). Source role assassin; proposed behavior below (no role/element runtime change).
**Lore/source:** ORIGINAL: motif quỷ hồn/đèn trong chí quái; chưa xác minh tên Đăng Hồn Quỷ trong cổ thư. Không gán nhầm Thanh Phượng hay quỷ thần cụ thể.
**Morphology:** Bóng người mang lồng đèn, lõi tím; cao1.2 collision .35, lơ lửng biểu diễn; vẫn va chạm và path mặt đất.
**Ecology:** Tàn điện/hốc tối, cô lập; ngọn đèn hút âm khí (lore); direct HOLD, không tạo nguồn mới.
**Actual source:** HOLD direct ordinary/elite.
**Separate leader variant:** none.
**Logical candidate locations:** hunt_r05/c08/1@R5.7 (Lv47); hunt_r05/c09/2@R5.7 (Lv47); hunt_r05/c10/1@R5.7 (Lv47). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R5.7 (Lv47) | 1242.203/274.7862/99.88475 | 1391.267/291.2734/104.879 | 1565.176/307.7606/109.8732 | 1763.928/324.2478/115.8663 | 1987.525/343.4828/121.8594 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | HOLD | 1.16 | 1.18 |
| attack_speed | HOLD | 0.07 | 0.04 |
| cast_speed | HOLD | 0 | 0.06 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.075 | 0.08 |
| crit_damage | HOLD | 1.5 | 1.7 |
| crit_resistance | HOLD | 0.08 | 0.04 |
| defense_penetration | HOLD | 0.04 | 0.05 |
| effect_hit | HOLD | 0 | 0.08 |
| effect_resistance | HOLD | 0.12 | 0.1 |
| damage_reduction | HOLD | 0 | 0 |
| lifesteal | HOLD | 0 | 0.03 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | HOLD | 0% | 0% |
| wood | HOLD | 0% | 0% |
| water | HOLD | 0% | 0% |
| fire | HOLD | 0% | 0% |
| earth | HOLD | 0% | 0% |
| lightning | HOLD | 0% | 0% |
| wind | HOLD | 0% | 8% |
| ice | HOLD | 0% | 12% |
| yang | HOLD | 0% | 0% |
| nether | HOLD | 22% | 30% |

**Typed status resistance NEW pp, no immune:** stun 5; root 12; slow 10; freeze 15; silence 8; poison 25; burn 0; knockback 18; taunt 0; mark 10; defense_down 0; attack_down 0. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 6/11/2.8/0/0/0; Đánh mục tiêu cô lập (không ally trong R2.5), fallback gần nhất; đi vòng hợp lệ tối đa3 ô; HP≤15% rút một lần/life có đường. 
**Basic exact ref** `tmb.monster.skill.dang_hon_quy.basic`: reach 1.6 ô, base interval 2.05s, effective candidate 1.971154s, windup 0.33s, recovery 0.38s, ratio 1.05, physical; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.dang_hon_quy.signature`: Đăng Hồn Truy Ảnh; geometry đơn tầm5, lướt tối đa3 ô đường hợp lệ; ratio 1.55 ATK; windup 0.9s, CD 10s, recovery 0.5s; Âm, mark của chính quái +15%/4s p80%; một contact, không xuyên vật cản. Counterplay and interruption per contract.
**Trait/phase:** 45% HP: lướt bên tối đa2 ô sau báo .8s, không iframe; hit hợp lệ kế tiếp trong4s thêm mark riêng12%/4s p80%, cùng khóa mark mạnh hơn; không có hit thì hết hạn, một lần/life.
**Counterplay/art:** Giữ đồng đội gần, root nếu hợp lệ; Âm không tự yếu Dương. Lồng đèn kéo sợi tàn ảnh, không tắt model thành bất tử. (art requirement only).
**Loot current source:** No direct ordinary/elite drop authority; do not grant candidate material. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

### Bạch Hổ Trấn Vực — `bach_ho_tran_vuc`
**Identity:** 白虎鎮域 · normal/linh_thu/than_thu · yang · R5.2 (Lv42). Source role guardian; proposed behavior below (no role/element runtime change).
**Lore/source:** MOTIF S3: Lễ Ký Khúc Lễ và Tứ Tượng Bạch Hổ phương Tây; biến thể linh thú bản địa, không phải toàn bộ thần thú. Giữ element Dương, không tự đổi Kim vì truyền thống.
**Morphology:** Hổ trắng vằn đen, vệt linh văn vàng, dáng hộ vệ; dài1.85 cao1.12 collision .58.
**Ecology:** Vách đá và cửa di tích Xích Diễm Cốc, trung lập tự vệ theo lãnh địa; không thêm nhiệm vụ thuần hóa hay biến mọi linh thú thành kẻ ác.
**Actual source:** Xích Diễm Cốc hunt_r05 R5.2 (Lv42).
**Separate leader variant:** none.
**Logical candidate locations:** hunt_r05/c01/1@R5.2 (Lv42); hunt_r05/c01/2@R5.2 (Lv42); hunt_r05/c02/1@R5.2 (Lv42); hunt_r05/c02/2@R5.2 (Lv42); hunt_r05/c03/1@R5.2 (Lv42); hunt_r05/c03/2@R5.2 (Lv42); hunt_r05/c04/1@R5.2 (Lv42); hunt_r05/c04/2@R5.2 (Lv42); hunt_r05/c05/1@R5.2 (Lv42); hunt_r05/c05/2@R5.2 (Lv42); hunt_r05/c06/1@R5.2 (Lv42); hunt_r05/c06/2@R5.2 (Lv42); hunt_r05/c07/1@R5.2 (Lv42); hunt_r05/c07/2@R5.2 (Lv42); hunt_r05/c08/1@R5.2 (Lv42); hunt_r05/c08/2@R5.2 (Lv42); hunt_r05/c09/1@R5.2 (Lv42); hunt_r05/c09/2@R5.2 (Lv42); hunt_r05/c10/1@R5.2 (Lv42); hunt_r05/c10/2@R5.2 (Lv42). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Xích Diễm Cốc | R5.2 (Lv42) | 2085.136/109.5684/262.9085 | 2335.353/116.1425/276.0539 | 2627.272/122.7166/289.1993 | 2960.894/129.2907/304.9739 | 3336.218/136.9605/320.7484 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | 0.92 | 0.92 | 0.92 |
| attack_speed | -0.07 | -0.07 | -0.08 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.045 | 0.045 | 0.045 |
| crit_damage | 1.6 | 1.6 | 1.6 |
| crit_resistance | 0.02 | 0.02 | 0.05 |
| defense_penetration | 0 | 0 | 0 |
| effect_hit | 0 | 0 | 0.025 |
| effect_resistance | 0.03 | 0.03 | 0.06 |
| damage_reduction | 0.04 | 0.04 | 0.06 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0.02 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | 0% | 0% | 12% |
| wood | 0% | 0% | 0% |
| water | 0% | 0% | 0% |
| fire | 0% | 0% | 8% |
| earth | 0% | 0% | 5% |
| lightning | 0% | 0% | 0% |
| wind | 0% | 0% | 5% |
| ice | 0% | 0% | 0% |
| yang | 15% | 15% | 28% |
| nether | 0% | 0% | 0% |

**Typed status resistance NEW pp, no immune:** stun 18; root 12; slow 12; freeze 8; silence 10; poison 10; burn 5; knockback 25; taunt 12; mark 5; defense_down 0; attack_down 10. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 4.8/10/2.5/0/0/0; Giữ vị trí, hướng kẻ gây áp lực; guard khi dự báo loss≥15% Hmax/3s, hoặc vừa nhận≥12%/1s; không rút theo HP. 
**Basic exact ref** `tmb.monster.skill.bach_ho_tran_vuc.basic`: reach 2.1 ô, base interval 2.1s, effective candidate 2.282609s, windup 0.48s, recovery 0.5s, ratio 1, physical; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.bach_ho_tran_vuc.signature`: Bạch Hổ Trấn Uy; geometry bản thân; ratio 0 ATK; windup 0.85s, CD 11s, recovery 0.4s; DR22%/3s, p100% cast hợp lệ; cùng bucket guard lấy mạnh nhất; không miễn dmg, không shield, không phản đòn tự động. Counterplay and interruption per contract.
**Trait/phase:** Thường không phase, không aura vô địch. DR cơ bản 6% + guard22% kết hợp remaining 1−.94×.78=26.68%, không cộng thành28%.
**Counterplay/art:** Trì hoãn burst, shred/pen chỉ giảm DEF không xóa DR. Dương trung tính. Hổ gầm, thế trụ chân, vòng uy áp nhỏ không gây hit. (art requirement only).
**Loot current source:** Xích Diễm Cốc: tmb.monster.material.r05.essence ×1 (10%); tmb.monster.material.r05.bone ×1 (35%); finite settlement only, existing earned gear/commission/progression source separate. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

### Cốt Giáp Ma Tướng — `cot_giap_ma_tuong`
**Identity:** 骨甲魔將 · normal/ma_toc/ma_toc · earth · R6.9 (Lv59). Source role fighter; proposed behavior below (no role/element runtime change).
**Lore/source:** MOTIF S6: Tây Du Ký hồi27 dùng hình tượng thi ma/di cốt thành yêu; Cốt Giáp Ma Tướng là ma tộc giáp xương original, không phải Bạch Cốt phu nhân.
**Morphology:** Ma tướng hình người giáp cốt và trường kích, cao1.6 collision .46.
**Ecology:** Tàn chiến địa U Minh Hoang Nguyên; tuần tra lối chiến trường, không triệu hồi binh lính/cốt khôi.
**Actual source:** U Minh Hoang Nguyên hunt_r06 R6.9 (Lv59).
**Separate leader variant:** none.
**Logical candidate locations:** hunt_r06/c01/1@R6.9 (Lv59); hunt_r06/c01/2@R6.9 (Lv59); hunt_r06/c02/1@R6.9 (Lv59); hunt_r06/c02/2@R6.9 (Lv59); hunt_r06/c03/1@R6.9 (Lv59); hunt_r06/c03/2@R6.9 (Lv59); hunt_r06/c04/1@R6.9 (Lv59); hunt_r06/c04/2@R6.9 (Lv59); hunt_r06/c05/1@R6.9 (Lv59); hunt_r06/c05/2@R6.9 (Lv59); hunt_r06/c06/1@R6.9 (Lv59); hunt_r06/c06/2@R6.9 (Lv59); hunt_r06/c07/1@R6.9 (Lv59); hunt_r06/c07/2@R6.9 (Lv59); hunt_r06/c08/1@R6.9 (Lv59); hunt_r06/c08/2@R6.9 (Lv59); hunt_r06/c09/1@R6.9 (Lv59); hunt_r06/c09/2@R6.9 (Lv59); hunt_r06/c10/1@R6.9 (Lv59); hunt_r06/c10/2@R6.9 (Lv59). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 U Minh Hoang Nguyên | R6.9 (Lv59) | 3473.387/374.1404/323.7903 | 3890.193/396.5889/339.9798 | 4376.467/419.0373/356.1693 | 4932.209/441.4857/375.5967 | 5557.419/467.6756/395.0241 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | 1.28 | 1.28 | 1.05 |
| attack_speed | 0.14 | 0.14 | 0.1 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.09 | 0.09 | 0.08 |
| crit_damage | 1.6 | 1.6 | 1.6 |
| crit_resistance | 0.02 | 0.02 | 0.04 |
| defense_penetration | 0 | 0 | 0.03 |
| effect_hit | 0 | 0 | 0.04 |
| effect_resistance | 0.03 | 0.03 | 0.05 |
| damage_reduction | 0 | 0 | 0.02 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | 0% | 0% | 8% |
| wood | 0% | 0% | 0% |
| water | 0% | 0% | 0% |
| fire | 0% | 0% | 0% |
| earth | 15% | 15% | 22% |
| lightning | 0% | 0% | 0% |
| wind | 0% | 0% | 0% |
| ice | 0% | 0% | 5% |
| yang | 0% | 0% | 0% |
| nether | 0% | 0% | 12% |

**Typed status resistance NEW pp, no immune:** stun 15; root 10; slow 12; freeze 8; silence 5; poison 22; burn 0; knockback 25; taunt 8; mark 0; defense_down 0; attack_down 10. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 5.5/12/3/0/0/0; Hướng tới cụm cận chiến, giữ hướng khi cast; không rút, không xuyên địa hình. 
**Basic exact ref** `tmb.monster.skill.cot_giap_ma_tuong.basic`: reach 2.25 ô, base interval 1.8s, effective candidate 1.636364s, windup 0.4s, recovery 0.38s, ratio 1.05, physical; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.cot_giap_ma_tuong.signature`: Cốt Kích Hoành Tảo; geometry quạt110° R4 trước mặt; ratio 1.55 ATK; windup 1.1s, CD 10s, recovery 0.45s; Thổ, đẩy1 ô p70%; phải có vị trí hợp lệ, không đẩy xuyên vật cản, không thêm damage do va tường. Counterplay and interruption per contract.
**Trait/phase:** Thường không phase. Không đổi race, không immunity vì giáp xương.
**Counterplay/art:** Mộc khắc Thổ, đánh sau sườn hoặc dùng tầm xa; chân trụ rõ, cung kích màu xương/Thổ. (art requirement only).
**Loot current source:** U Minh Hoang Nguyên: tmb.monster.material.r06.essence ×1 (10%); tmb.monster.material.r06.bone ×1 (35%); finite settlement only, existing earned gear/commission/progression source separate. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

### Phù Văn Thạch Linh — `phu_van_thach_linh`
**Identity:** 符文石靈 · elite/linh_thu/khoi_loi · earth · R6.8 (Lv58). Source role fighter; proposed behavior below (no role/element runtime change).
**Lore/source:** ORIGINAL: motif vật vô tri thành tinh/phù văn trong tu tiên; không tuyên bố tên trong cổ thư. Duy trì linh_thu dù hình thể đá, không thêm race.
**Morphology:** Hình thú đá nặng, khắc phù văn theo từng phiến, lõi giữa ngực; dài1.65 cao1.45 collision .58.
**Ecology:** Di tích thạch trận U Minh Hoang Nguyên, hấp thụ linh khí trận cũ; đứng gần cột (lore), không phát sinh công trình.
**Actual source:** HOLD direct ordinary/elite.
**Separate leader variant:** hunt_r06/c10/leader/phu_van_thach_linh R6.8 (Lv58).
**Logical candidate locations:** hunt_r06/c08/1@R6.8 (Lv58); hunt_r06/c08/2@R6.8 (Lv58); hunt_r06/c09/1@R6.8 (Lv58); hunt_r06/c09/2@R6.8 (Lv58); hunt_r06/c10/1@R6.8 (Lv58); hunt_r06/c10/2@R6.8 (Lv58); hunt_r07/c08/1@R6.8 (Lv58); hunt_r07/c08/2@R6.8 (Lv58); hunt_r07/c09/1@R6.8 (Lv58); hunt_r07/c09/2@R6.8 (Lv58); hunt_r07/c10/1@R6.8 (Lv58); hunt_r07/c10/2@R6.8 (Lv58). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R6.8 (Lv58) | 4552.497/399.5675/345.7954 | 5098.797/423.5415/363.0852 | 5736.146/447.5156/380.375 | 6464.546/471.4896/401.1227 | 7283.995/499.4593/421.8704 |
| Separate SOURCE leader hunt_r06/c10/leader/phu_van_thach_linh | R6.8 (Lv58) | 11802.77/417.7296/377.2314 | 13219.1/442.7934/396.093 | 14871.49/467.8572/414.9545 | 16759.93/492.9209/437.5884 | 18884.43/522.162/460.2223 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | HOLD | 1.16 | 0.78 |
| attack_speed | HOLD | 0.07 | -0.1 |
| cast_speed | HOLD | 0 | -0.03 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.075 | 0.045 |
| crit_damage | HOLD | 1.5 | 1.5 |
| crit_resistance | HOLD | 0.08 | 0.1 |
| defense_penetration | HOLD | 0 | 0 |
| effect_hit | HOLD | 0 | 0.1 |
| effect_resistance | HOLD | 0.12 | 0.13 |
| damage_reduction | HOLD | 0 | 0.05 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0.04 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | HOLD | 0% | 10% |
| wood | HOLD | 0% | 0% |
| water | HOLD | 0% | 6% |
| fire | HOLD | 0% | 8% |
| earth | HOLD | 22% | 32% |
| lightning | HOLD | 0% | 5% |
| wind | HOLD | 0% | 0% |
| ice | HOLD | 0% | 10% |
| yang | HOLD | 0% | 0% |
| nether | HOLD | 0% | 0% |

**Typed status resistance NEW pp, no immune:** stun 22; root 20; slow 18; freeze 15; silence 8; poison 18; burn 10; knockback 38; taunt 12; mark 8; defense_down 0; attack_down 8. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 5/11/2/0/0/0; Cố thủ lối hẹp; chọn tâm đông địch tầm5, ít di chuyển; không bỏ chạy. 
**Basic exact ref** `tmb.monster.skill.phu_van_thach_linh.basic`: reach 1.95 ô, base interval 2.5s, effective candidate 2.777778s, windup 0.52s, recovery 0.55s, ratio 1, physical; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.phu_van_thach_linh.signature`: Thạch Phù Chấn; geometry vòng R2.8 tâm tầm5; ratio 1.45 ATK; windup 1.4s, CD 12s, recovery 0.5s; Thổ, root .8s p80%; chỉ cấm di chuyển, không silence/stun. Tâm khóa, all eligible. Counterplay and interruption per contract.
**Trait/phase:** 60% HP: vòng R2.8 tâm tầm5, 1.1 ATK Thổ, root1s p80%, báo1.5s recovery .5s; once/life, cùng category root không nối thời hạn vô hạn; leader riêng.
**Counterplay/art:** Mộc khắc Thổ, đứng tản, ngắt trước giải phóng; phù văn trên thân sáng rồi vệt nứt vòng, không tạo trap actor. (art requirement only).
**Loot current source:** No direct ordinary/elite drop authority; do not grant candidate material. Separate leader hunt_r06/c10/leader/phu_van_thach_linh: source blueprint_probability 6%, existing conditional source/consumer/claim only; no copied ordinary rate. Current phase 45% attack_speed 12%/6s, source signature control_signature field only, not general signature; PVE-X local-leader candidate separate, NOT adopted on ordinary/elite profile. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

### Ảnh Dực Ma Sát — `anh_duc_ma_sat`
**Identity:** 影翼魔煞 · normal/ma_toc/ma_toc · wind · R7.2 (Lv62). Source role poison_dot; proposed behavior below (no role/element runtime change).
**Lore/source:** ORIGINAL: motif ma có cánh và độc phong, không đồng nhất dị thú cổ thư; lấy sinh thái phục kích cánh của động vật làm ý tưởng, không gán lịch sử.
**Morphology:** Ma hình cánh màng đen lục, cao1.25 sải2.15 collision .40; bay thấp chỉ visual, nav mặt đất.
**Ecology:** Huyết Linh Uyên, rìa vực và hốc đá; tập kích bằng bụi độc; không đưa hiệu ứng ra ngoài bãi.
**Actual source:** Huyết Linh Uyên hunt_r07 R7.2 (Lv62).
**Separate leader variant:** hunt_r07/c10/leader/anh_duc_ma_sat R7.2 (Lv62).
**Logical candidate locations:** hunt_r07/c01/1@R7.2 (Lv62); hunt_r07/c02/2@R7.2 (Lv62); hunt_r07/c03/1@R7.2 (Lv62); hunt_r07/c04/2@R7.2 (Lv62); hunt_r07/c05/2@R7.2 (Lv62); hunt_r07/c06/2@R7.2 (Lv62); hunt_r07/c07/1@R7.2 (Lv62); hunt_r07/c08/2@R7.2 (Lv62); hunt_r07/c09/1@R7.2 (Lv62); hunt_r07/c10/2@R7.2 (Lv62). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Huyết Linh Uyên | R7.2 (Lv62) | 3893.78/374.3092/308.1062 | 4361.034/396.7677/323.5115 | 4906.163/419.2263/338.9168 | 5529.168/441.6848/357.4032 | 6230.048/467.8865/375.8896 |
| Separate SOURCE leader hunt_r07/c10/leader/anh_duc_ma_sat | R7.2 (Lv62) | 13628.23/430.4556/369.7274 | 15263.62/456.2829/388.2138 | 17171.57/482.1102/406.7002 | 19352.09/507.9376/428.8838 | 21805.17/538.0695/451.0675 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | 1.4 | 1.4 | 1.32 |
| attack_speed | -0.14 | -0.14 | -0.08 |
| cast_speed | 0 | 0 | 0.04 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.03 | 0.03 | 0.045 |
| crit_damage | 1.7 | 1.7 | 1.65 |
| crit_resistance | 0.02 | 0.02 | 0.02 |
| defense_penetration | 0 | 0 | 0.02 |
| effect_hit | 0 | 0 | 0.09 |
| effect_resistance | 0.03 | 0.03 | 0.045 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0.04 | 0.04 | 0.04 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | 0% | 0% | 0% |
| wood | 0% | 0% | 5% |
| water | 0% | 0% | 0% |
| fire | 0% | 0% | 0% |
| earth | 0% | 0% | 0% |
| lightning | 0% | 0% | 0% |
| wind | 15% | 15% | 28% |
| ice | 0% | 0% | 0% |
| yang | 0% | 0% | 0% |
| nether | 0% | 0% | 10% |

**Typed status resistance NEW pp, no immune:** stun 5; root 5; slow 18; freeze 0; silence 5; poison 32; burn 0; knockback 5; taunt 0; mark 0; defense_down 0; attack_down 0. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 6.2/12/3.2/0/0/0; Kite3–4 ô; chọn hướng có nhiều địch; HP≤12% rút một lần/life có đường; không flight bypass. 
**Basic exact ref** `tmb.monster.skill.anh_duc_ma_sat.basic`: reach 1.9 ô, base interval 2s, effective candidate 2.173913s, windup 0.34s, recovery 0.4s, ratio 0.95, physical; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.anh_duc_ma_sat.signature`: Ma Dực Độc Phong; geometry quạt80° R4, khóa hướng; ratio 0.95 ATK; windup 1s, CD 11s, recovery 0.4s; Phong, độc tổng .60 ATK/4s p80% (4×.15); snapshot, không crit/child proc, không stacking same family/source. Counterplay and interruption per contract.
**Trait/phase:** Thường không phase; leader R7 riêng. Poison không tự cấp độc elemental channel thứ11.
**Counterplay/art:** Phong trung tính; né quạt, giải độc nếu đã có kỹ năng; áp sát sau cast. Bụi độc có đường biên, cánh giật một nhịp; không phủ mù toàn bản đồ. (art requirement only).
**Loot current source:** Huyết Linh Uyên: tmb.monster.material.r07.bone ×1 (35%); finite settlement only, existing earned gear/commission/progression source separate. Separate leader hunt_r07/c10/leader/anh_duc_ma_sat: source blueprint_probability 6%, existing conditional source/consumer/claim only; no copied ordinary rate. Current phase 45% attack_speed 12%/6s, source signature present authored_not_runtime; PVE-X local-leader candidate separate, NOT adopted on ordinary/elite profile. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

### Vô Đầu Quỷ Tướng — `vo_dau_quy_tuong`
**Identity:** 無頭鬼將 · normal/quy_toc/quy_toc · nether · R7.3 (Lv63). Source role caster; proposed behavior below (no role/element runtime change).
**Lore/source:** MOTIF S4: Hình Thiên trong Hải Ngoại Tây Kinh mất đầu mà vẫn múa khiên/rìu; chỉ mượn motif quỷ tướng không đầu, không dùng danh hiệu hoặc sức mạnh Hình Thiên.
**Morphology:** Giáp rỗng không đầu, hỏa linh ở cổ/ngực, pháp khí chiến kỳ; cao1.55 collision .45, thân còn thật.
**Ecology:** Huyết Linh Uyên, tàn chiến kỳ; canh lối chiến địa, không triệu hồi người chết.
**Actual source:** Huyết Linh Uyên hunt_r07 R7.3 (Lv63).
**Separate leader variant:** none.
**Logical candidate locations:** hunt_r07/c01/2@R7.3 (Lv63); hunt_r07/c02/1@R7.3 (Lv63); hunt_r07/c03/2@R7.3 (Lv63); hunt_r07/c04/1@R7.3 (Lv63); hunt_r07/c05/1@R7.3 (Lv63); hunt_r07/c06/1@R7.3 (Lv63); hunt_r07/c07/2@R7.3 (Lv63); hunt_r07/c08/1@R7.3 (Lv63); hunt_r07/c09/2@R7.3 (Lv63); hunt_r07/c10/1@R7.3 (Lv63). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Huyết Linh Uyên | R7.3 (Lv63) | 2538.144/627.7925/219.6471 | 2842.722/665.4601/230.6295 | 3198.062/703.1276/241.6118 | 3604.165/740.7952/254.7906 | 4061.031/784.7406/267.9695 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | 1.4 | 1.4 | 1.1 |
| attack_speed | -0.14 | -0.14 | -0.12 |
| cast_speed | 0 | 0 | 0.08 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.03 | 0.03 | 0.035 |
| crit_damage | 1.7 | 1.7 | 1.65 |
| crit_resistance | 0.02 | 0.02 | 0.03 |
| defense_penetration | 0 | 0 | 0.02 |
| effect_hit | 0 | 0 | 0.1 |
| effect_resistance | 0.03 | 0.03 | 0.06 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | 0% | 0% | 0% |
| wood | 0% | 0% | 0% |
| water | 0% | 0% | 0% |
| fire | 0% | 0% | 0% |
| earth | 0% | 0% | 5% |
| lightning | 0% | 0% | 0% |
| wind | 0% | 0% | 5% |
| ice | 0% | 0% | 8% |
| yang | 0% | 0% | 0% |
| nether | 15% | 15% | 28% |

**Typed status resistance NEW pp, no immune:** stun 8; root 15; slow 10; freeze 10; silence 10; poison 25; burn 0; knockback 20; taunt 5; mark 8; defense_down 0; attack_down 0. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 6/12/3/0/0/0; Giữ 4–5 ô, chọn cụm đông; target fallback gần nhất. Không vì mất đầu mà miễn choáng, không rút trừ leash. 
**Basic exact ref** `tmb.monster.skill.vo_dau_quy_tuong.basic`: reach 4.5 ô, base interval 2.1s, effective candidate 2.386364s, windup 0.48s, recovery 0.4s, ratio 0.9, nether; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.vo_dau_quy_tuong.signature`: Quỷ Tướng Tỏa Vực; geometry vòng R2.5 tâm tầm6; ratio 1.3 ATK; windup 1.3s, CD 11s, recovery 0.4s; Âm, slow30%/2.5s p80%; tâm cố định, all eligible, không auto fear. Counterplay and interruption per contract.
**Trait/phase:** Thường không phase, không fake head actor, không revive.
**Counterplay/art:** Rời vòng, áp sát theo đường, ngắt khi hợp lệ. Âm trung tính; chiến kỳ giơ lên, vòng phù âm đen lam. (art requirement only).
**Loot current source:** Huyết Linh Uyên: tmb.monster.material.r07.essence ×1 (35%); finite settlement only, existing earned gear/commission/progression source separate. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

### Hàn Dực Yêu Nga — `han_duc_yeu_nga`
**Identity:** 寒翼妖蛾 · elite/yeu_thu/trung_yeu · ice · R8.9 (Lv79). Source role ranged_attacker; proposed behavior below (no role/element runtime change).
**Lore/source:** ORIGINAL: motif yêu trùng; mượn hình thể bướm đêm/cánh phấn, không gán tên cổ thư. Băng là huyết mạch giả tưởng.
**Morphology:** Côn trùng lớn cánh băng trong mờ, thân dài .95 sải2.25 collision .42, bay thấp visual.
**Ecology:** Hư Phong Vực hốc gió lạnh, ứng viên Vạn Yêu Thành; phấn cánh tạo lạnh (lore), không weather effect.
**Actual source:** HOLD direct ordinary/elite.
**Separate leader variant:** hunt_r08/c10/leader/han_duc_yeu_nga R8.9 (Lv79).
**Logical candidate locations:** hunt_r08/c08/1@R8.9 (Lv79); hunt_r08/c08/2@R8.9 (Lv79); hunt_r08/c09/1@R8.9 (Lv79); hunt_r08/c09/2@R8.9 (Lv79); hunt_r08/c10/1@R8.9 (Lv79); hunt_r08/c10/2@R8.9 (Lv79); hunt_r09/c08/1@R8.9 (Lv79); hunt_r09/c08/2@R8.9 (Lv79); hunt_r09/c09/1@R8.9 (Lv79); hunt_r09/c09/2@R8.9 (Lv79); hunt_r09/c10/1@R8.9 (Lv79); hunt_r09/c10/2@R8.9 (Lv79). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R8.9 (Lv79) | 8438.541/1210.094/789.8411 | 9451.166/1282.699/829.3331 | 10632.56/1355.305/868.8252 | 11982.73/1427.911/916.2156 | 13501.67/1512.617/963.6061 |
| Separate SOURCE leader hunt_r08/c10/leader/han_duc_yeu_nga | R8.9 (Lv79) | 21877.7/1265.098/861.6448 | 24503.02/1341.004/904.727 | 27565.9/1416.91/947.8093 | 31066.33/1492.816/999.508 | 35004.32/1581.372/1051.207 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | HOLD | 1.16 | 1.15 |
| attack_speed | HOLD | 0.07 | 0.03 |
| cast_speed | HOLD | 0 | 0.08 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.075 | 0.065 |
| crit_damage | HOLD | 1.5 | 1.6 |
| crit_resistance | HOLD | 0.08 | 0.05 |
| defense_penetration | HOLD | 0 | 0.04 |
| effect_hit | HOLD | 0 | 0.1 |
| effect_resistance | HOLD | 0.12 | 0.1 |
| damage_reduction | HOLD | 0 | 0 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | HOLD | 0% | 0% |
| wood | HOLD | 0% | 0% |
| water | HOLD | 0% | 12% |
| fire | HOLD | 0% | 0% |
| earth | HOLD | 0% | 0% |
| lightning | HOLD | 0% | 0% |
| wind | HOLD | 0% | 12% |
| ice | HOLD | 22% | 34% |
| yang | HOLD | 0% | 0% |
| nether | HOLD | 0% | 0% |

**Typed status resistance NEW pp, no immune:** stun 5; root 5; slow 28; freeze 35; silence 8; poison 10; burn 0; knockback 3; taunt 0; mark 0; defense_down 0; attack_down 0. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 7/13/3.5/0/0/0; Giữ 5–6 ô, ưu tiên mục tiêu DEF cao đã thấy; nếu kẻ địch áp sát <2.5 ô thì lùi tối đa1.5 ô hợp lệ; không teleport. 
**Basic exact ref** `tmb.monster.skill.han_duc_yeu_nga.basic`: reach 4.8 ô, base interval 2.2s, effective candidate 2.135922s, windup 0.43s, recovery 0.42s, ratio 0.9, ice; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.han_duc_yeu_nga.signature`: Hàn Dực Xuyên Giáp; geometry đơn projectile tầm7, speed9 ô/s; ratio 1.6 ATK; windup 1.05s, CD 9s, recovery 0.5s; Băng, shared shred18% DEF/3s p80%; projectile không tự xuyên nhiều mục tiêu, one contact. Counterplay and interruption per contract.
**Trait/phase:** 50% HP: projectile tầm7, 1.3 ATK Băng, shred20%/3s p80%, báo1.2s; giữ mức mạnh hơn cùng nguồn. One/life, leader riêng.
**Counterplay/art:** Băng neutral; tiếp cận sau phóng đạn, che mục tiêu, ngắt hợp lệ. Cánh mở, tia băng đầu mũi rõ. (art requirement only).
**Loot current source:** No direct ordinary/elite drop authority; do not grant candidate material. Separate leader hunt_r08/c10/leader/han_duc_yeu_nga: source blueprint_probability 6%, existing conditional source/consumer/claim only; no copied ordinary rate. Current phase 45% attack_speed 12%/6s, source signature present authored_not_runtime; PVE-X local-leader candidate separate, NOT adopted on ordinary/elite profile. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

### Hắc Lân Ngư Yêu — `hac_lan_ngu_yeu`
**Identity:** 黑鱗魚妖 · normal/yeu_thu/thuy_yeu · nether · R8.5 (Lv75). Source role fighter; proposed behavior below (no role/element runtime change).
**Lore/source:** MOTIF S1/S7: Xích Nhu cá mặt người tại Anh Thủy, Văn Diêu Ngư thân cá cánh chim trong Tây Sơn Kinh; lấy đa dạng thủy quái, không nói Ngư Yêu là các dị thú đó. Văn Diêu Ngư là điềm mùa màng, không mặc định tà ác.
**Morphology:** Ngư yêu bán nhân, vảy đen, vây lưng, đuôi khỏe; dài1.7 cao1.05 collision .48; locomotion đất/ven nước có thật.
**Ecology:** Hư Phong Vực bờ hồ/khe nước; chỉ chọn nav sẵn, không water physics; săn cự ly gần.
**Actual source:** Hư Phong Vực hunt_r08 R8.5 (Lv75).
**Separate leader variant:** none.
**Logical candidate locations:** hunt_r08/c01/1@R8.5 (Lv75); hunt_r08/c01/2@R8.5 (Lv75); hunt_r08/c02/1@R8.5 (Lv75); hunt_r08/c02/2@R8.5 (Lv75); hunt_r08/c03/1@R8.5 (Lv75); hunt_r08/c03/2@R8.5 (Lv75); hunt_r08/c04/1@R8.5 (Lv75); hunt_r08/c04/2@R8.5 (Lv75); hunt_r08/c05/1@R8.5 (Lv75); hunt_r08/c05/2@R8.5 (Lv75); hunt_r08/c06/1@R8.5 (Lv75); hunt_r08/c06/2@R8.5 (Lv75); hunt_r08/c07/1@R8.5 (Lv75); hunt_r08/c07/2@R8.5 (Lv75); hunt_r08/c08/1@R8.5 (Lv75); hunt_r08/c08/2@R8.5 (Lv75); hunt_r08/c09/1@R8.5 (Lv75); hunt_r08/c09/2@R8.5 (Lv75); hunt_r08/c10/1@R8.5 (Lv75); hunt_r08/c10/2@R8.5 (Lv75). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Hư Phong Vực | R8.5 (Lv75) | 8401.796/905.0106/783.2182 | 9410.011/959.3112/822.3792 | 10586.26/1013.612/861.5401 | 11930.55/1067.912/908.5332 | 13442.87/1131.263/955.5263 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | 1.04 | 1.04 | 0.98 |
| attack_speed | 0 | 0 | -0.02 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.06 | 0.06 | 0.06 |
| crit_damage | 1.7 | 1.7 | 1.65 |
| crit_resistance | 0.02 | 0.02 | 0.03 |
| defense_penetration | 0 | 0 | 0.02 |
| effect_hit | 0 | 0 | 0.04 |
| effect_resistance | 0.03 | 0.03 | 0.05 |
| damage_reduction | 0 | 0 | 0.025 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | 0% | 0% | 5% |
| wood | 0% | 0% | 0% |
| water | 0% | 0% | 18% |
| fire | 0% | 0% | 0% |
| earth | 0% | 0% | 5% |
| lightning | 0% | 0% | 0% |
| wind | 0% | 0% | 0% |
| ice | 0% | 0% | 8% |
| yang | 0% | 0% | 0% |
| nether | 15% | 15% | 24% |

**Typed status resistance NEW pp, no immune:** stun 10; root 12; slow 15; freeze 8; silence 5; poison 18; burn 5; knockback 16; taunt 8; mark 0; defense_down 0; attack_down 5. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 5.8/11/3/0/0/0; Bảo vệ lãnh địa ven nước hợp lệ, quét đuôi kẻ áp sát; không rút nếu còn trong leash. 
**Basic exact ref** `tmb.monster.skill.hac_lan_ngu_yeu.basic`: reach 1.95 ô, base interval 2.1s, effective candidate 2.142857s, windup 0.42s, recovery 0.42s, ratio 1.05, physical; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.hac_lan_ngu_yeu.signature`: Hắc Lân Thủy Tảo; geometry quạt110° R3.5 hướng khóa; ratio 1.5 ATK; windup 1.05s, CD 10s, recovery 0.42s; Âm, slow20%/2s p75%; nước chỉ visual, giữ hệ Âm nguồn, không thêm packet Thủy miễn phí. Counterplay and interruption per contract.
**Trait/phase:** Thường không phase. Không có khả năng lặn miễn dmg, không triệu hồi cá.
**Counterplay/art:** Âm trung tính; đứng sườn, dùng tầm xa; vệt quét đen lam, nước bắn ở mặt đất. (art requirement only).
**Loot current source:** Hư Phong Vực: tmb.monster.material.r08.essence ×1 (10%); tmb.monster.material.r08.bone ×1 (35%); finite settlement only, existing earned gear/commission/progression source separate. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

### Kim Vũ Ưng — `kim_vu_ung`
**Identity:** 金羽鷹 · normal/yeu_thu/yeu_thu · metal · R9.5 (Lv85). Source role fighter; proposed behavior below (no role/element runtime change).
**Lore/source:** ORIGINAL: chim ưng hóa linh, tham chiếu hình thái chim săn mồi; không đồng nhất Đại Bằng/Kim Ô hay cổ thú cụ thể.
**Morphology:** Ưng lông ánh kim, mỏ cong, sải2.4 thân1.15 collision .42; lượn/thấp visual không vượt collision.
**Ecology:** Vạn Yêu Thành vùng cao/lối đá, dùng đường hợp lệ, không tự bay khỏi map; đơn độc.
**Actual source:** Vạn Yêu Thành hunt_r09 R9.5 (Lv85).
**Separate leader variant:** hunt_r09/c10/leader/kim_vu_ung R9.5 (Lv85).
**Logical candidate locations:** hunt_r09/c01/1@R9.5 (Lv85); hunt_r09/c01/2@R9.5 (Lv85); hunt_r09/c02/1@R9.5 (Lv85); hunt_r09/c02/2@R9.5 (Lv85); hunt_r09/c03/1@R9.5 (Lv85); hunt_r09/c03/2@R9.5 (Lv85); hunt_r09/c04/1@R9.5 (Lv85); hunt_r09/c04/2@R9.5 (Lv85); hunt_r09/c05/1@R9.5 (Lv85); hunt_r09/c05/2@R9.5 (Lv85); hunt_r09/c06/1@R9.5 (Lv85); hunt_r09/c06/2@R9.5 (Lv85); hunt_r09/c07/1@R9.5 (Lv85); hunt_r09/c07/2@R9.5 (Lv85); hunt_r09/c08/1@R9.5 (Lv85); hunt_r09/c08/2@R9.5 (Lv85); hunt_r09/c09/1@R9.5 (Lv85); hunt_r09/c09/2@R9.5 (Lv85); hunt_r09/c10/1@R9.5 (Lv85); hunt_r09/c10/2@R9.5 (Lv85). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Vạn Yêu Thành | R9.5 (Lv85) | 13862.96/1493.267/1292.31 | 15526.52/1582.863/1356.926 | 17467.33/1672.46/1421.541 | 19685.41/1762.056/1499.08 | 22180.74/1866.584/1576.618 |
| Separate SOURCE leader hunt_r09/c10/leader/kim_vu_ung | R9.5 (Lv85) | 48520.37/1717.258/1550.772 | 54342.81/1820.293/1628.311 | 61135.67/1923.328/1705.849 | 68898.93/2026.364/1798.896 | 77632.59/2146.572/1891.942 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | 1.16 | 1.16 | 1.24 |
| attack_speed | 0.14 | 0.14 | 0.1 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.09 | 0.09 | 0.09 |
| crit_damage | 1.5 | 1.5 | 1.6 |
| crit_resistance | 0.02 | 0.02 | 0.02 |
| defense_penetration | 0 | 0 | 0.06 |
| effect_hit | 0 | 0 | 0.035 |
| effect_resistance | 0.03 | 0.03 | 0.04 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | 15% | 15% | 26% |
| wood | 0% | 0% | 0% |
| water | 0% | 0% | 0% |
| fire | 0% | 0% | 0% |
| earth | 0% | 0% | 0% |
| lightning | 0% | 0% | 5% |
| wind | 0% | 0% | 18% |
| ice | 0% | 0% | 0% |
| yang | 0% | 0% | 0% |
| nether | 0% | 0% | 0% |

**Typed status resistance NEW pp, no immune:** stun 5; root 5; slow 16; freeze 0; silence 0; poison 5; burn 0; knockback 4; taunt 0; mark 0; defense_down 0; attack_down 0. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 6.5/13/3.5/0/0/0; Chọn dải đông địch có lối hạ cánh, khóa hướng; HP≤15% rút một lần/life trên đường hợp lệ. 
**Basic exact ref** `tmb.monster.skill.kim_vu_ung.basic`: reach 1.85 ô, base interval 1.85s, effective candidate 1.681818s, windup 0.32s, recovery 0.4s, ratio 1.05, physical; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.kim_vu_ung.signature`: Kim Vũ Lao Vân; geometry dải dài5 rộng1.4, dive theo đường hợp lệ; ratio 1.5 ATK; windup 1.15s, CD 10s, recovery 0.4s; Kim, private pen20% riêng packet; cùng category với native pen lấy max20% trong chiêu, không cộng lại 6%; one hit/gen. Counterplay and interruption per contract.
**Trait/phase:** Thường không phase, leader R9 riêng; không iframe khi bay, không fake clone lông vũ.
**Counterplay/art:** Hỏa khắc Kim; tránh hành lang lao, đứng sau khi ưng hồi thế. Lông vũ kim loại và đường lao rõ. (art requirement only).
**Loot current source:** Vạn Yêu Thành: tmb.monster.material.r09.essence ×1 (10%); tmb.monster.material.r09.bone ×1 (35%); finite settlement only, existing earned gear/commission/progression source separate. Separate leader hunt_r09/c10/leader/kim_vu_ung: source blueprint_probability 6%, existing conditional source/consumer/claim only; no copied ordinary rate. Current phase 45% attack_speed 12%/6s, source signature control_signature field only, not general signature; PVE-X local-leader candidate separate, NOT adopted on ordinary/elite profile. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

### Hắc Liên Ma Nữ — `hac_lien_ma_nu`
**Identity:** 黑蓮魔女 · elite/ma_toc/ma_toc · nether · R10.8 (Lv98). Source role assassin; proposed behavior below (no role/element runtime change).
**Lore/source:** ORIGINAL: motif hắc liên/ma đạo tu tiên, không đồng nhất thần nữ/tôn giáo hoặc loài cổ thư. Huyết mạch không tự cấp skill ngoài hồ sơ.
**Morphology:** Ma nữ pháp bào và sen đen dạng pháp khí, cao1.4 collision .38; ảo ảnh chỉ visual.
**Ecology:** Thiên Kiếp Hoang Địa gần di tích âm khí; giữ cự ly và đánh dấu kẻ tách nhóm; không triệu hồi sen actor.
**Actual source:** HOLD direct ordinary/elite.
**Separate leader variant:** hunt_r10/c10/leader/hac_lien_ma_nu R10.8 (Lv98).
**Logical candidate locations:** hunt_r10/c08/2@R10.8 (Lv98); hunt_r10/c09/1@R10.8 (Lv98); hunt_r10/c10/2@R10.8 (Lv98). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R10.8 (Lv98) | 15647.66/3461.401/1258.219 | 17525.38/3669.085/1321.13 | 19716.06/3876.769/1384.041 | 22219.68/4084.453/1459.534 | 25036.26/4326.751/1535.027 |
| Separate SOURCE leader hunt_r10/c10/leader/hac_lien_ma_nu | R10.8 (Lv98) | 40568.02/3618.738/1372.602 | 45436.18/3835.862/1441.232 | 51115.7/4052.986/1509.862 | 57606.59/4270.11/1592.219 | 64908.83/4523.422/1674.575 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | HOLD | 0.92 | 1.05 |
| attack_speed | HOLD | 0 | 0.02 |
| cast_speed | HOLD | 0 | 0.12 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.06 | 0.075 |
| crit_damage | HOLD | 1.6 | 1.65 |
| crit_resistance | HOLD | 0.08 | 0.06 |
| defense_penetration | HOLD | 0.04 | 0.05 |
| effect_hit | HOLD | 0 | 0.12 |
| effect_resistance | HOLD | 0.12 | 0.12 |
| damage_reduction | HOLD | 0 | 0 |
| lifesteal | HOLD | 0 | 0.025 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | HOLD | 0% | 0% |
| wood | HOLD | 0% | 5% |
| water | HOLD | 0% | 0% |
| fire | HOLD | 0% | 0% |
| earth | HOLD | 0% | 5% |
| lightning | HOLD | 0% | 0% |
| wind | HOLD | 0% | 5% |
| ice | HOLD | 0% | 8% |
| yang | HOLD | 0% | 0% |
| nether | HOLD | 22% | 32% |

**Typed status resistance NEW pp, no immune:** stun 8; root 12; slow 12; freeze 12; silence 16; poison 22; burn 0; knockback 10; taunt 10; mark 18; defense_down 0; attack_down 0. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 6.5/12/3/0/0/0; Chọn địch không đồng đội R2.5, fallback cụm đông; kite4 ô; HP≤15% rút theo đường một lần/life nếu hợp lệ. 
**Basic exact ref** `tmb.monster.skill.hac_lien_ma_nu.basic`: reach 4.2 ô, base interval 2.2s, effective candidate 2.156863s, windup 0.46s, recovery 0.4s, ratio 0.9, nether; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.hac_lien_ma_nu.signature`: Hắc Liên Ấn; geometry vòng R2 tâm tầm6; ratio 1.35 ATK; windup 1.2s, CD 11s, recovery 0.5s; Âm, mark riêng+15%/4s p80%; fixed center, one hit/gen, không clone/mind control. Counterplay and interruption per contract.
**Trait/phase:** 45% HP một lần/life: vòng R2 tầm6, 1 ATK Âm, mark riêng+15%/4s p80%, báo1.3s; cùng khóa mark, leader riêng.
**Counterplay/art:** Tản đội, ngắt cast, giải mark nếu sở hữu; Âm neutral. Nụ sen đen mở theo tâm chốt, không sinh đối tượng nhận reward. (art requirement only).
**Loot current source:** No direct ordinary/elite drop authority; do not grant candidate material. Separate leader hunt_r10/c10/leader/hac_lien_ma_nu: source blueprint_probability 6%, existing conditional source/consumer/claim only; no copied ordinary rate. Current phase 45% attack_speed 12%/6s, source signature present authored_not_runtime; PVE-X local-leader candidate separate, NOT adopted on ordinary/elite profile. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

### Dạ Du Quỷ — `da_du_quy`
**Identity:** 夜遊鬼 · elite/quy_toc/quy_toc · nether · R10.9 (Lv99). Source role controller; proposed behavior below (no role/element runtime change).
**Lore/source:** ORIGINAL: motif dạ hành/quỷ hồn, không đồng nhất Dạ Du Thần là thần tuần tra. Chưa xác minh cổ thư dùng exact name Dạ Du Quỷ.
**Morphology:** Bóng quỷ áo dài, linh xích, cao1.3 collision .36; không vô hình thật, không wall-pass.
**Ecology:** Bãi mộ/di tích Thiên Kiếp Hoang Địa; direct HOLD; hoạt động đêm chỉ lore.
**Actual source:** HOLD direct ordinary/elite.
**Separate leader variant:** none.
**Logical candidate locations:** hunt_r10/c08/1@R10.9 (Lv99); hunt_r10/c09/2@R10.9 (Lv99); hunt_r10/c10/1@R10.9 (Lv99). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R10.9 (Lv99) | 27038.55/2548.428/2284.739 | 30283.17/2701.334/2398.976 | 34068.57/2854.24/2513.213 | 38394.74/3007.146/2650.297 | 43261.67/3185.536/2787.381 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | HOLD | 0.92 | 1.08 |
| attack_speed | HOLD | 0 | -0.04 |
| cast_speed | HOLD | 0 | 0.1 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.06 | 0.045 |
| crit_damage | HOLD | 1.6 | 1.55 |
| crit_resistance | HOLD | 0.08 | 0.06 |
| defense_penetration | HOLD | 0 | 0 |
| effect_hit | HOLD | 0.06 | 0.14 |
| effect_resistance | HOLD | 0.12 | 0.13 |
| damage_reduction | HOLD | 0 | 0 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | HOLD | 0% | 0% |
| wood | HOLD | 0% | 0% |
| water | HOLD | 0% | 0% |
| fire | HOLD | 0% | 0% |
| earth | HOLD | 0% | 0% |
| lightning | HOLD | 0% | 0% |
| wind | HOLD | 0% | 6% |
| ice | HOLD | 0% | 15% |
| yang | HOLD | 0% | 0% |
| nether | HOLD | 22% | 30% |

**Typed status resistance NEW pp, no immune:** stun 8; root 20; slow 18; freeze 15; silence 12; poison 28; burn 0; knockback 20; taunt 8; mark 12; defense_down 0; attack_down 0. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 6/11/2.8/0/0/0; Giữ tầm4–5, chọn cụm đông; nếu sát <2 ô thì lùi đường hợp lệ, không teleport; HP thấp vẫn không tự reset. 
**Basic exact ref** `tmb.monster.skill.da_du_quy.basic`: reach 4 ô, base interval 2.3s, effective candidate 2.395833s, windup 0.48s, recovery 0.42s, ratio 0.85, nether; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.da_du_quy.signature`: Dạ Vực Tỏa Hồn; geometry vòng R2.6 tâm tầm6; ratio 1 ATK; windup 1.3s, CD 13s, recovery 0.5s; Âm, root1.1s p80%; chỉ movement, không stun/silence; all eligible. Counterplay and interruption per contract.
**Trait/phase:** 55% HP một lần/life: vòng R2.5 tầm6, .9 ATK Âm, root1.1s p80%, báo1.4s; không cộng thời hạn cùng nguồn, không rearm.
**Counterplay/art:** Phân tán, ngắt, giữ tầm; Âm neutral. Linh xích bám mặt đất, dấu root hiện rõ; không mở route/loot. (art requirement only).
**Loot current source:** No direct ordinary/elite drop authority; do not grant candidate material. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

### Bạch Cốt Cửu Anh — `bach_cot_cuu_anh`
**Identity:** 白骨九嬰 · normal/yeu_thu/di_thu · earth · R10.9 (Lv99). Source role guardian; proposed behavior below (no role/element runtime change).
**Lore/source:** MOTIF S8: Hoài Nam Tử Bản Kinh Huấn kể Hậu Nghệ giết Cửu Anh tại Hung Thủy. Bạch Cốt là biến thể di cốt game; thiết kế chín đầu là lựa chọn mỹ thuật, không gán bản văn này cung cấp số đầu, hệ Thổ hoặc thông số. Không phải chính Cửu Anh bất tử.
**Morphology:** Di cốt thân serpentine/cửu đầu cùng một thân, 3 đầu lớn dễ đọc và 6 đầu phụ trên silhouette; dài2.25 cao1.45 collision .70. Một actor, một HP/DEF, đầu không phải hitbox reward riêng.
**Ecology:** Thiên Kiếp Hoang Địa gần cổ cốt; giữ trấn vực hẹp, không tái sinh bằng cốt rơi, không tạo đầu mới.
**Actual source:** Thiên Kiếp Hoang Địa hunt_r10 R10.9 (Lv99).
**Separate leader variant:** none.
**Logical candidate locations:** hunt_r10/c01/1@R10.9 (Lv99); hunt_r10/c01/2@R10.9 (Lv99); hunt_r10/c02/1@R10.9 (Lv99); hunt_r10/c02/2@R10.9 (Lv99); hunt_r10/c03/1@R10.9 (Lv99); hunt_r10/c03/2@R10.9 (Lv99); hunt_r10/c04/1@R10.9 (Lv99); hunt_r10/c04/2@R10.9 (Lv99); hunt_r10/c05/1@R10.9 (Lv99); hunt_r10/c05/2@R10.9 (Lv99); hunt_r10/c06/1@R10.9 (Lv99); hunt_r10/c06/2@R10.9 (Lv99); hunt_r10/c07/1@R10.9 (Lv99); hunt_r10/c07/2@R10.9 (Lv99); hunt_r10/c08/1@R10.9 (Lv99); hunt_r10/c08/2@R10.9 (Lv99); hunt_r10/c09/1@R10.9 (Lv99); hunt_r10/c09/2@R10.9 (Lv99); hunt_r10/c10/1@R10.9 (Lv99); hunt_r10/c10/2@R10.9 (Lv99). These are not physical coordinates or granted spawn. Cross-realm location retains anchor level; no automatic adjustment.

| Primary stat reference | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Thiên Kiếp Hoang Địa | R10.9 (Lv99) | 31362.79/1648.032/3954.439 | 35126.33/1746.914/4152.161 | 39517.12/1845.796/4349.883 | 44535.17/1944.678/4587.15 | 50180.47/2060.04/4824.416 |

| Secondary raw | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| move_speed | 1.28 | 1.28 | 0.8 |
| attack_speed | 0.14 | 0.14 | -0.1 |
| cast_speed | 0 | 0 | -0.04 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.09 | 0.09 | 0.045 |
| crit_damage | 1.6 | 1.6 | 1.6 |
| crit_resistance | 0.02 | 0.02 | 0.08 |
| defense_penetration | 0 | 0 | 0 |
| effect_hit | 0 | 0 | 0.025 |
| effect_resistance | 0.03 | 0.03 | 0.08 |
| damage_reduction | 0.04 | 0.04 | 0.05 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0.04 |

| Element resist | SOURCE ordinary | D16 old | NEW proposed |
|---|---:|---:|---:|
| metal | 0% | 0% | 8% |
| wood | 0% | 0% | 0% |
| water | 0% | 0% | 8% |
| fire | 0% | 0% | 8% |
| earth | 15% | 15% | 30% |
| lightning | 0% | 0% | 0% |
| wind | 0% | 0% | 0% |
| ice | 0% | 0% | 10% |
| yang | 0% | 0% | 0% |
| nether | 0% | 0% | 12% |

**Typed status resistance NEW pp, no immune:** stun 22; root 18; slow 18; freeze 12; silence 10; poison 28; burn 8; knockback 35; taunt 15; mark 8; defense_down 0; attack_down 10. Add generic from secondary table once.
**AI NEW:** aggro/leash/patrol/max assist/assist radius/ICD = 5.5/12/2.5/0/0/0; Cố thủ; dùng shield khi forecast loss≥15% Hmax/3s, không rút theo HP. Basic chọn một đầu đại diện theo animation, một hit. 
**Basic exact ref** `tmb.monster.skill.bach_cot_cuu_anh.basic`: reach 2.35 ô, base interval 2.4s, effective candidate 2.666667s, windup 0.55s, recovery 0.55s, ratio 1.1, physical; one contact. No source attack speed double application; this is authored interval comparator, not measured actual.
**Signature exact ref** `tmb.monster.skill.bach_cot_cuu_anh.signature`: Cửu Cốt Kiên Thân; geometry bản thân; ratio 0 ATK; windup 0.9s, CD 12s, recovery 0.45s; Khiên26% Hmax/3.5s p100% legal; cùng bucket shield max capacity còn lại, không thêm 9 khiên, không 9 damage packets. Counterplay and interruption per contract.
**Trait/phase:** Thường không phase, không revive/cắt đầu có thưởng; bản sắc 9 đầu phải thông qua hoạt ảnh/đường đánh, không cấp AoE tự động. Nghiên cứu thủy/hỏa riêng cần ballot element, giữ Thổ hiện tại.
**Counterplay/art:** Mộc khắc Thổ, chờ/phá shield, không xuyên khiên mặc định; cốt văn vàng đất kết lại, chín đầu chuyển động phối hợp, một silhouette và thanh HP. (art requirement only).
**Loot current source:** Thiên Kiếp Hoang Địa: tmb.monster.material.r10.essence ×1 (10%); tmb.monster.material.r10.bone ×1 (35%); finite settlement only, existing earned gear/commission/progression source separate. [Loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). All source drops are declaration, no live reward verified here.
**Gate:** actual nav/collision/telegraph, target gen/LOS, typed CC, damage ledger, interruption, phase/retreat and source settlement/replay require later focused Godot evidence; no implementation in this scope.

## 5. Location appendix — 140 local logical camps + 6 cross-band rows referencing this batch
Existing historical D16 logical keys only; no physical geometry or spawn authorization. Use exact source levels §3 for finite ordinary/leader. Candidate entries retain anchor floor, no view-based level reroll. Candidate density/respawn not adopted. 

| Camp key | Zone | Ordinary candidate | Elite candidate | Boss possibility historical |
|---|---|---|---|---|
| hunt_r04/c01/1 | Rìa an toàn | Bích Nhãn Toan Nghê R4.10 (Lv40) | — | no |
| hunt_r04/c01/2 | Rìa an toàn | Bích Nhãn Toan Nghê R4.10 (Lv40) | — | no |
| hunt_r04/c02/1 | Lối tuần tra | Bích Nhãn Toan Nghê R4.10 (Lv40) | — | no |
| hunt_r04/c02/2 | Lối tuần tra | Bích Nhãn Toan Nghê R4.10 (Lv40) | — | no |
| hunt_r04/c03/1 | Vùng kiếm ăn | Bích Nhãn Toan Nghê R4.10 (Lv40) | — | no |
| hunt_r04/c03/2 | Vùng kiếm ăn | Bích Nhãn Toan Nghê R4.10 (Lv40) | — | no |
| hunt_r04/c04/1 | Bãi nguyên liệu | Bích Nhãn Toan Nghê R4.10 (Lv40) | — | no |
| hunt_r04/c04/2 | Bãi nguyên liệu | Bích Nhãn Toan Nghê R4.10 (Lv40) | — | no |
| hunt_r04/c05/1 | Hốc xương / tinh chất | Bích Nhãn Toan Nghê R4.10 (Lv40) | — | no |
| hunt_r04/c05/2 | Hốc xương / tinh chất | Bích Nhãn Toan Nghê R4.10 (Lv40) | — | no |
| hunt_r04/c06/1 | Điểm thu thập | Bích Nhãn Toan Nghê R4.10 (Lv40) | — | no |
| hunt_r04/c06/2 | Điểm thu thập | Bích Nhãn Toan Nghê R4.10 (Lv40) | — | no |
| hunt_r04/c07/1 | Vùng phục kích | Bích Nhãn Toan Nghê R4.10 (Lv40) | — | no |
| hunt_r04/c07/2 | Vùng phục kích | Bích Nhãn Toan Nghê R4.10 (Lv40) | — | no |
| hunt_r04/c08/1 | Lãnh địa tinh anh | Bích Nhãn Toan Nghê R4.10 (Lv40) | Hàn Sương Hồ R4.7 (Lv37) | no |
| hunt_r04/c08/2 | Lãnh địa tinh anh | Bích Nhãn Toan Nghê R4.10 (Lv40) | Hàn Sương Hồ R4.7 (Lv37) | no |
| hunt_r04/c09/1 | Di tích biến dị | Bích Nhãn Toan Nghê R4.10 (Lv40) | Hàn Sương Hồ R4.7 (Lv37) | no |
| hunt_r04/c09/2 | Di tích biến dị | Bích Nhãn Toan Nghê R4.10 (Lv40) | Hàn Sương Hồ R4.7 (Lv37) | no |
| hunt_r04/c10/1 | Biên giới Boss | Bích Nhãn Toan Nghê R4.10 (Lv40) | Hàn Sương Hồ R4.7 (Lv37) | candidate only |
| hunt_r04/c10/2 | Biên giới Boss | Bích Nhãn Toan Nghê R4.10 (Lv40) | Hàn Sương Hồ R4.7 (Lv37) | candidate only |
| hunt_r05/c01/1 | Rìa an toàn | Bạch Hổ Trấn Vực R5.2 (Lv42) | — | no |
| hunt_r05/c01/2 | Rìa an toàn | Bạch Hổ Trấn Vực R5.2 (Lv42) | — | no |
| hunt_r05/c02/1 | Lối tuần tra | Bạch Hổ Trấn Vực R5.2 (Lv42) | — | no |
| hunt_r05/c02/2 | Lối tuần tra | Bạch Hổ Trấn Vực R5.2 (Lv42) | — | no |
| hunt_r05/c03/1 | Vùng kiếm ăn | Bạch Hổ Trấn Vực R5.2 (Lv42) | — | no |
| hunt_r05/c03/2 | Vùng kiếm ăn | Bạch Hổ Trấn Vực R5.2 (Lv42) | — | no |
| hunt_r05/c04/1 | Bãi nguyên liệu | Bạch Hổ Trấn Vực R5.2 (Lv42) | — | no |
| hunt_r05/c04/2 | Bãi nguyên liệu | Bạch Hổ Trấn Vực R5.2 (Lv42) | — | no |
| hunt_r05/c05/1 | Hốc xương / tinh chất | Bạch Hổ Trấn Vực R5.2 (Lv42) | — | no |
| hunt_r05/c05/2 | Hốc xương / tinh chất | Bạch Hổ Trấn Vực R5.2 (Lv42) | — | no |
| hunt_r05/c06/1 | Điểm thu thập | Bạch Hổ Trấn Vực R5.2 (Lv42) | — | no |
| hunt_r05/c06/2 | Điểm thu thập | Bạch Hổ Trấn Vực R5.2 (Lv42) | — | no |
| hunt_r05/c07/1 | Vùng phục kích | Bạch Hổ Trấn Vực R5.2 (Lv42) | — | no |
| hunt_r05/c07/2 | Vùng phục kích | Bạch Hổ Trấn Vực R5.2 (Lv42) | — | no |
| hunt_r05/c08/1 | Lãnh địa tinh anh | Bạch Hổ Trấn Vực R5.2 (Lv42) | Đăng Hồn Quỷ R5.7 (Lv47) | no |
| hunt_r05/c08/2 | Lãnh địa tinh anh | Bạch Hổ Trấn Vực R5.2 (Lv42) | Hồ Yêu Mị Sư R5.8 (Lv48) | no |
| hunt_r05/c09/1 | Di tích biến dị | Bạch Hổ Trấn Vực R5.2 (Lv42) | Hồ Yêu Mị Sư R5.8 (Lv48) | no |
| hunt_r05/c09/2 | Di tích biến dị | Bạch Hổ Trấn Vực R5.2 (Lv42) | Đăng Hồn Quỷ R5.7 (Lv47) | no |
| hunt_r05/c10/1 | Biên giới Boss | Bạch Hổ Trấn Vực R5.2 (Lv42) | Đăng Hồn Quỷ R5.7 (Lv47) | candidate only |
| hunt_r05/c10/2 | Biên giới Boss | Bạch Hổ Trấn Vực R5.2 (Lv42) | Hồ Yêu Mị Sư R5.8 (Lv48) | candidate only |
| hunt_r06/c01/1 | Rìa an toàn | Cốt Giáp Ma Tướng R6.9 (Lv59) | — | no |
| hunt_r06/c01/2 | Rìa an toàn | Cốt Giáp Ma Tướng R6.9 (Lv59) | — | no |
| hunt_r06/c02/1 | Lối tuần tra | Cốt Giáp Ma Tướng R6.9 (Lv59) | — | no |
| hunt_r06/c02/2 | Lối tuần tra | Cốt Giáp Ma Tướng R6.9 (Lv59) | — | no |
| hunt_r06/c03/1 | Vùng kiếm ăn | Cốt Giáp Ma Tướng R6.9 (Lv59) | — | no |
| hunt_r06/c03/2 | Vùng kiếm ăn | Cốt Giáp Ma Tướng R6.9 (Lv59) | — | no |
| hunt_r06/c04/1 | Bãi nguyên liệu | Cốt Giáp Ma Tướng R6.9 (Lv59) | — | no |
| hunt_r06/c04/2 | Bãi nguyên liệu | Cốt Giáp Ma Tướng R6.9 (Lv59) | — | no |
| hunt_r06/c05/1 | Hốc xương / tinh chất | Cốt Giáp Ma Tướng R6.9 (Lv59) | — | no |
| hunt_r06/c05/2 | Hốc xương / tinh chất | Cốt Giáp Ma Tướng R6.9 (Lv59) | — | no |
| hunt_r06/c06/1 | Điểm thu thập | Cốt Giáp Ma Tướng R6.9 (Lv59) | — | no |
| hunt_r06/c06/2 | Điểm thu thập | Cốt Giáp Ma Tướng R6.9 (Lv59) | — | no |
| hunt_r06/c07/1 | Vùng phục kích | Cốt Giáp Ma Tướng R6.9 (Lv59) | — | no |
| hunt_r06/c07/2 | Vùng phục kích | Cốt Giáp Ma Tướng R6.9 (Lv59) | — | no |
| hunt_r06/c08/1 | Lãnh địa tinh anh | Cốt Giáp Ma Tướng R6.9 (Lv59) | Phù Văn Thạch Linh R6.8 (Lv58) | no |
| hunt_r06/c08/2 | Lãnh địa tinh anh | Cốt Giáp Ma Tướng R6.9 (Lv59) | Phù Văn Thạch Linh R6.8 (Lv58) | no |
| hunt_r06/c09/1 | Di tích biến dị | Cốt Giáp Ma Tướng R6.9 (Lv59) | Phù Văn Thạch Linh R6.8 (Lv58) | no |
| hunt_r06/c09/2 | Di tích biến dị | Cốt Giáp Ma Tướng R6.9 (Lv59) | Phù Văn Thạch Linh R6.8 (Lv58) | no |
| hunt_r06/c10/1 | Biên giới Boss | Cốt Giáp Ma Tướng R6.9 (Lv59) | Phù Văn Thạch Linh R6.8 (Lv58) | candidate only |
| hunt_r06/c10/2 | Biên giới Boss | Cốt Giáp Ma Tướng R6.9 (Lv59) | Phù Văn Thạch Linh R6.8 (Lv58) | candidate only |
| hunt_r07/c01/1 | Rìa an toàn | Ảnh Dực Ma Sát R7.2 (Lv62) | — | no |
| hunt_r07/c01/2 | Rìa an toàn | Vô Đầu Quỷ Tướng R7.3 (Lv63) | — | no |
| hunt_r07/c02/1 | Lối tuần tra | Vô Đầu Quỷ Tướng R7.3 (Lv63) | — | no |
| hunt_r07/c02/2 | Lối tuần tra | Ảnh Dực Ma Sát R7.2 (Lv62) | — | no |
| hunt_r07/c03/1 | Vùng kiếm ăn | Ảnh Dực Ma Sát R7.2 (Lv62) | — | no |
| hunt_r07/c03/2 | Vùng kiếm ăn | Vô Đầu Quỷ Tướng R7.3 (Lv63) | — | no |
| hunt_r07/c04/1 | Bãi nguyên liệu | Vô Đầu Quỷ Tướng R7.3 (Lv63) | — | no |
| hunt_r07/c04/2 | Bãi nguyên liệu | Ảnh Dực Ma Sát R7.2 (Lv62) | — | no |
| hunt_r07/c05/1 | Hốc xương / tinh chất | Vô Đầu Quỷ Tướng R7.3 (Lv63) | — | no |
| hunt_r07/c05/2 | Hốc xương / tinh chất | Ảnh Dực Ma Sát R7.2 (Lv62) | — | no |
| hunt_r07/c06/1 | Điểm thu thập | Vô Đầu Quỷ Tướng R7.3 (Lv63) | — | no |
| hunt_r07/c06/2 | Điểm thu thập | Ảnh Dực Ma Sát R7.2 (Lv62) | — | no |
| hunt_r07/c07/1 | Vùng phục kích | Ảnh Dực Ma Sát R7.2 (Lv62) | — | no |
| hunt_r07/c07/2 | Vùng phục kích | Vô Đầu Quỷ Tướng R7.3 (Lv63) | — | no |
| hunt_r07/c08/1 | Lãnh địa tinh anh | Vô Đầu Quỷ Tướng R7.3 (Lv63) | Phù Văn Thạch Linh R6.8 (Lv58) | no |
| hunt_r07/c08/2 | Lãnh địa tinh anh | Ảnh Dực Ma Sát R7.2 (Lv62) | Phù Văn Thạch Linh R6.8 (Lv58) | no |
| hunt_r07/c09/1 | Di tích biến dị | Ảnh Dực Ma Sát R7.2 (Lv62) | Phù Văn Thạch Linh R6.8 (Lv58) | no |
| hunt_r07/c09/2 | Di tích biến dị | Vô Đầu Quỷ Tướng R7.3 (Lv63) | Phù Văn Thạch Linh R6.8 (Lv58) | no |
| hunt_r07/c10/1 | Biên giới Boss | Vô Đầu Quỷ Tướng R7.3 (Lv63) | Phù Văn Thạch Linh R6.8 (Lv58) | candidate only |
| hunt_r07/c10/2 | Biên giới Boss | Ảnh Dực Ma Sát R7.2 (Lv62) | Phù Văn Thạch Linh R6.8 (Lv58) | candidate only |
| hunt_r08/c01/1 | Rìa an toàn | Hắc Lân Ngư Yêu R8.5 (Lv75) | — | no |
| hunt_r08/c01/2 | Rìa an toàn | Hắc Lân Ngư Yêu R8.5 (Lv75) | — | no |
| hunt_r08/c02/1 | Lối tuần tra | Hắc Lân Ngư Yêu R8.5 (Lv75) | — | no |
| hunt_r08/c02/2 | Lối tuần tra | Hắc Lân Ngư Yêu R8.5 (Lv75) | — | no |
| hunt_r08/c03/1 | Vùng kiếm ăn | Hắc Lân Ngư Yêu R8.5 (Lv75) | — | no |
| hunt_r08/c03/2 | Vùng kiếm ăn | Hắc Lân Ngư Yêu R8.5 (Lv75) | — | no |
| hunt_r08/c04/1 | Bãi nguyên liệu | Hắc Lân Ngư Yêu R8.5 (Lv75) | — | no |
| hunt_r08/c04/2 | Bãi nguyên liệu | Hắc Lân Ngư Yêu R8.5 (Lv75) | — | no |
| hunt_r08/c05/1 | Hốc xương / tinh chất | Hắc Lân Ngư Yêu R8.5 (Lv75) | — | no |
| hunt_r08/c05/2 | Hốc xương / tinh chất | Hắc Lân Ngư Yêu R8.5 (Lv75) | — | no |
| hunt_r08/c06/1 | Điểm thu thập | Hắc Lân Ngư Yêu R8.5 (Lv75) | — | no |
| hunt_r08/c06/2 | Điểm thu thập | Hắc Lân Ngư Yêu R8.5 (Lv75) | — | no |
| hunt_r08/c07/1 | Vùng phục kích | Hắc Lân Ngư Yêu R8.5 (Lv75) | — | no |
| hunt_r08/c07/2 | Vùng phục kích | Hắc Lân Ngư Yêu R8.5 (Lv75) | — | no |
| hunt_r08/c08/1 | Lãnh địa tinh anh | Hắc Lân Ngư Yêu R8.5 (Lv75) | Hàn Dực Yêu Nga R8.9 (Lv79) | no |
| hunt_r08/c08/2 | Lãnh địa tinh anh | Hắc Lân Ngư Yêu R8.5 (Lv75) | Hàn Dực Yêu Nga R8.9 (Lv79) | no |
| hunt_r08/c09/1 | Di tích biến dị | Hắc Lân Ngư Yêu R8.5 (Lv75) | Hàn Dực Yêu Nga R8.9 (Lv79) | no |
| hunt_r08/c09/2 | Di tích biến dị | Hắc Lân Ngư Yêu R8.5 (Lv75) | Hàn Dực Yêu Nga R8.9 (Lv79) | no |
| hunt_r08/c10/1 | Biên giới Boss | Hắc Lân Ngư Yêu R8.5 (Lv75) | Hàn Dực Yêu Nga R8.9 (Lv79) | candidate only |
| hunt_r08/c10/2 | Biên giới Boss | Hắc Lân Ngư Yêu R8.5 (Lv75) | Hàn Dực Yêu Nga R8.9 (Lv79) | candidate only |
| hunt_r09/c01/1 | Rìa an toàn | Kim Vũ Ưng R9.5 (Lv85) | — | no |
| hunt_r09/c01/2 | Rìa an toàn | Kim Vũ Ưng R9.5 (Lv85) | — | no |
| hunt_r09/c02/1 | Lối tuần tra | Kim Vũ Ưng R9.5 (Lv85) | — | no |
| hunt_r09/c02/2 | Lối tuần tra | Kim Vũ Ưng R9.5 (Lv85) | — | no |
| hunt_r09/c03/1 | Vùng kiếm ăn | Kim Vũ Ưng R9.5 (Lv85) | — | no |
| hunt_r09/c03/2 | Vùng kiếm ăn | Kim Vũ Ưng R9.5 (Lv85) | — | no |
| hunt_r09/c04/1 | Bãi nguyên liệu | Kim Vũ Ưng R9.5 (Lv85) | — | no |
| hunt_r09/c04/2 | Bãi nguyên liệu | Kim Vũ Ưng R9.5 (Lv85) | — | no |
| hunt_r09/c05/1 | Hốc xương / tinh chất | Kim Vũ Ưng R9.5 (Lv85) | — | no |
| hunt_r09/c05/2 | Hốc xương / tinh chất | Kim Vũ Ưng R9.5 (Lv85) | — | no |
| hunt_r09/c06/1 | Điểm thu thập | Kim Vũ Ưng R9.5 (Lv85) | — | no |
| hunt_r09/c06/2 | Điểm thu thập | Kim Vũ Ưng R9.5 (Lv85) | — | no |
| hunt_r09/c07/1 | Vùng phục kích | Kim Vũ Ưng R9.5 (Lv85) | — | no |
| hunt_r09/c07/2 | Vùng phục kích | Kim Vũ Ưng R9.5 (Lv85) | — | no |
| hunt_r09/c08/1 | Lãnh địa tinh anh | Kim Vũ Ưng R9.5 (Lv85) | Hàn Dực Yêu Nga R8.9 (Lv79) | no |
| hunt_r09/c08/2 | Lãnh địa tinh anh | Kim Vũ Ưng R9.5 (Lv85) | Hàn Dực Yêu Nga R8.9 (Lv79) | no |
| hunt_r09/c09/1 | Di tích biến dị | Kim Vũ Ưng R9.5 (Lv85) | Hàn Dực Yêu Nga R8.9 (Lv79) | no |
| hunt_r09/c09/2 | Di tích biến dị | Kim Vũ Ưng R9.5 (Lv85) | Hàn Dực Yêu Nga R8.9 (Lv79) | no |
| hunt_r09/c10/1 | Biên giới Boss | Kim Vũ Ưng R9.5 (Lv85) | Hàn Dực Yêu Nga R8.9 (Lv79) | candidate only |
| hunt_r09/c10/2 | Biên giới Boss | Kim Vũ Ưng R9.5 (Lv85) | Hàn Dực Yêu Nga R8.9 (Lv79) | candidate only |
| hunt_r10/c01/1 | Rìa an toàn | Bạch Cốt Cửu Anh R10.9 (Lv99) | — | no |
| hunt_r10/c01/2 | Rìa an toàn | Bạch Cốt Cửu Anh R10.9 (Lv99) | — | no |
| hunt_r10/c02/1 | Lối tuần tra | Bạch Cốt Cửu Anh R10.9 (Lv99) | — | no |
| hunt_r10/c02/2 | Lối tuần tra | Bạch Cốt Cửu Anh R10.9 (Lv99) | — | no |
| hunt_r10/c03/1 | Vùng kiếm ăn | Bạch Cốt Cửu Anh R10.9 (Lv99) | — | no |
| hunt_r10/c03/2 | Vùng kiếm ăn | Bạch Cốt Cửu Anh R10.9 (Lv99) | — | no |
| hunt_r10/c04/1 | Bãi nguyên liệu | Bạch Cốt Cửu Anh R10.9 (Lv99) | — | no |
| hunt_r10/c04/2 | Bãi nguyên liệu | Bạch Cốt Cửu Anh R10.9 (Lv99) | — | no |
| hunt_r10/c05/1 | Hốc xương / tinh chất | Bạch Cốt Cửu Anh R10.9 (Lv99) | — | no |
| hunt_r10/c05/2 | Hốc xương / tinh chất | Bạch Cốt Cửu Anh R10.9 (Lv99) | — | no |
| hunt_r10/c06/1 | Điểm thu thập | Bạch Cốt Cửu Anh R10.9 (Lv99) | — | no |
| hunt_r10/c06/2 | Điểm thu thập | Bạch Cốt Cửu Anh R10.9 (Lv99) | — | no |
| hunt_r10/c07/1 | Vùng phục kích | Bạch Cốt Cửu Anh R10.9 (Lv99) | — | no |
| hunt_r10/c07/2 | Vùng phục kích | Bạch Cốt Cửu Anh R10.9 (Lv99) | — | no |
| hunt_r10/c08/1 | Lãnh địa tinh anh | Bạch Cốt Cửu Anh R10.9 (Lv99) | Dạ Du Quỷ R10.9 (Lv99) | no |
| hunt_r10/c08/2 | Lãnh địa tinh anh | Bạch Cốt Cửu Anh R10.9 (Lv99) | Hắc Liên Ma Nữ R10.8 (Lv98) | no |
| hunt_r10/c09/1 | Di tích biến dị | Bạch Cốt Cửu Anh R10.9 (Lv99) | Hắc Liên Ma Nữ R10.8 (Lv98) | no |
| hunt_r10/c09/2 | Di tích biến dị | Bạch Cốt Cửu Anh R10.9 (Lv99) | Dạ Du Quỷ R10.9 (Lv99) | no |
| hunt_r10/c10/1 | Biên giới Boss | Bạch Cốt Cửu Anh R10.9 (Lv99) | Dạ Du Quỷ R10.9 (Lv99) | candidate only |
| hunt_r10/c10/2 | Biên giới Boss | Bạch Cốt Cửu Anh R10.9 (Lv99) | Hắc Liên Ma Nữ R10.8 (Lv98) | candidate only |
| hunt_r03/c08/1 | Lãnh địa tinh anh | Xích Diễm Báo R3.4 (Lv24) [other batch] | Hàn Sương Hồ R4.7 (Lv37) | no |
| hunt_r03/c08/2 | Lãnh địa tinh anh | Xích Diễm Báo R3.4 (Lv24) [other batch] | Hàn Sương Hồ R4.7 (Lv37) | no |
| hunt_r03/c09/1 | Di tích biến dị | Xích Diễm Báo R3.4 (Lv24) [other batch] | Hàn Sương Hồ R4.7 (Lv37) | no |
| hunt_r03/c09/2 | Di tích biến dị | Xích Diễm Báo R3.4 (Lv24) [other batch] | Hàn Sương Hồ R4.7 (Lv37) | no |
| hunt_r03/c10/1 | Biên giới Boss | Xích Diễm Báo R3.4 (Lv24) [other batch] | Hàn Sương Hồ R4.7 (Lv37) | candidate only |
| hunt_r03/c10/2 | Biên giới Boss | Xích Diễm Báo R3.4 (Lv24) [other batch] | Hàn Sương Hồ R4.7 (Lv37) | candidate only |

## 6. Numerical evidence (not runtime)
555 assertions executed for finite secondary values/units, resistance bounds, basic interval occupation and skill timing. 40 SOURCE R24 difficulty triples across 8 normal matched D16, 0 mismatches. 150 neutral CF02 k2 arithmetic cases from rounded PVE10 snapshot (15 species ×5 D×2 kits Q1+0,Q3+10 matched Body), 0 invalid. Not a re-extraction of equipped gear, no skill/crit/element/DR/CC/party/movement/time simulation. Formula out=A×2A/(2A+DEF), kill=ceil(targetHP/out), die=ceil(actorHP/in), ratio continuous kill hits/die hits before rounding; ratio<1 equal-hit race advantage ONLY. HOLD candidate separated. No new primary curve or guarantee. 

| Species | Primary scope | D1 Q1+0 kill/die/ratio | D5 Q3+10 kill/die/ratio |
|---|---|---|---|
| han_suong_ho | HOLD | 12/14/0.8836234 | 18/14/1.294395 |
| bich_nhan_toan_nghe | SOURCE | 12/14/0.8010622 | 17/14/1.201727 |
| ho_yeu_mi_su | HOLD | 16/13/1.225882 | 22/13/1.812641 |
| dang_hon_quy | HOLD | 7/11/0.5837138 | 9/11/0.8496068 |
| bach_ho_tran_vuc | SOURCE | 16/31/0.4955494 | 22/31/0.6970428 |
| cot_giap_ma_tuong | SOURCE | 12/15/0.7906508 | 16/14/1.176817 |
| phu_van_thach_linh | HOLD | 16/13/1.225882 | 22/13/1.812641 |
| anh_duc_ma_sat | SOURCE | 9/23/0.3694972 | 12/22/0.5162626 |
| vo_dau_quy_tuong | SOURCE | 5/12/0.4273126 | 7/12/0.6020234 |
| han_duc_yeu_nga | HOLD | 10/12/0.8577994 | 14/11/1.274972 |
| hac_lan_ngu_yeu | SOURCE | 11/15/0.7478639 | 16/15/1.077263 |
| kim_vu_ung | SOURCE | 11/15/0.7478638 | 16/15/1.077263 |
| hac_lien_ma_nu | HOLD | 7/11/0.5913097 | 9/10/0.8672434 |
| da_du_quy | HOLD | 12/16/0.7323942 | 17/16/1.089316 |
| bach_cot_cuu_anh | SOURCE | 16/29/0.5530245 | 24/28/0.8291934 |

Example typed arithmetic: Hàn Sương Hồ root/slow not immunity; with hypothetical incoming slow p80%, hit5pp, generic10pp and typed30pp =>45%. Against Phù Văn Thạch Linh knockback p70%, hit5pp, generic13pp, typed38pp=>24%; no second duration penalty. Hỏa neutral vs Băng, raw100 with target fire resist0=>100; Hỏa strong vs Kim raw100×1.25×(1−0)=125; Mộc strong vs Thổ raw100×1.25 with Mộc resist0=>125. Dương/Âm neutral. Bạch Hổ DR example in card. These are arithmetic examples, not observed rates. 
Remaining blockers: 7 elite no direct ordinary/elite source, two no leader, cross-band candidate rows, current source leader signatures incomplete, AoE cap old, typed resistance consumer, cast speed application/scheduler and pathing, phase/retreat latch persistence, asset/VFX not accepted; no runtime, no new slots/loot/economy/EXP/Save/CI. No forced 9-headed damage multiplier or fixed species weakness outside CF02. 

## 7. Research state
MMD01 10 + MMD02 15 =25/60 exact anchor profiles first detailed candidate pass; R11–R20 and R21–R29 remaining35, all 25 local leaders and 9 named deep variants remain separate. All new stats, typed resist, spell mechanics, lore and ecology OPEN pending owner review. Source tables preserved, no implicit activation or code change. MMD-D01–03 OPEN. 
