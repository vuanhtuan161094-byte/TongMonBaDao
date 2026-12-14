# PVE09 — BÁCH KHOA: 25 THỦ LĨNH VÀ 9 BOSS ĐỊNH DANH

**Continuation ECO01–02 (14/12/2026):** [Detailed 25 local and9 named encounters](TMB_PVE_ENCOUNTER_DEEP_DESIGN_ECO01.md), [whole-roster balance and progression](TMB_PVE_ECOSYSTEM_BALANCE_AND_PROGRESSION.md). 94/94 first-pass detailed candidates; previous evidence remains historical. New numeric/AI/skill/phase/balance proposals OPEN, no runtime approval.


09/12/2026 · evidence pin `cbd91716cf7d96044dfd4cd981c144895407da00` · **READ-ONLY / IMPLEMENTATION_NOT_GRANTED**

[60 loài và Atlas bản đồ](TMB_PVE_MONSTER_ENCYCLOPEDIA.md) · [Nguồn rơi và công dụng](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md) · [Hồ sơ PvE chính](TMB_PVE_FARMING_RESEARCH.md).

E03=A, 25 encounter biến thể của loài gốc và 9 Boss exact IDs đã có; không thêm 34 loài. Giữ 62 lựa chọn, Boss/EXP/Core/+25 LOCK, ECONOMY FREEZE, ONE GAME, TOOLING FREEZE. Không đối chiếu hồ sơ Skill Studio; chỉ đọc boss rows, route, stats, loot. SOURCE = khai báo/consumer, không phải earned/visual/Web acceptance; CANDIDATE không kích hoạt. HP/ATK/DEF hiển thị tối đa 9 chữ số có nghĩa; raw ở nguồn. Không sửa bất cứ số liệu hoặc runtime nào.

| Nguồn exact | Blob |
|---|---|
| [docs/design/D16_MONSTER_ANCHOR_COMBAT_CANDIDATE.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/docs/design/D16_MONSTER_ANCHOR_COMBAT_CANDIDATE.json) | `917114e1b31a162b157feb249e3e5c1c4465fbe2` |
| [docs/design/D16_LOCAL_LEADER_ENCOUNTERS_CANDIDATE.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/docs/design/D16_LOCAL_LEADER_ENCOUNTERS_CANDIDATE.json) | `88e9aeb7cbf876f34b8d855d219d97b2138f7ed5` |
| [docs/design/D16_BOSS_LIFECYCLE_COMBAT_CANDIDATE.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/docs/design/D16_BOSS_LIFECYCLE_COMBAT_CANDIDATE.json) | `95b6baccd5aa6955624596aabd8022872d472b61` |
| [docs/design/D16_PVE_LOOT_XP_CANDIDATE.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/docs/design/D16_PVE_LOOT_XP_CANDIDATE.json) | `c153789568e62d4bfde0752421e82eb4e52442ff` |
| [godot/data/combat/r24_local_leaders.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/data/combat/r24_local_leaders.json) | `95a2752ef71e4da4f1ff03d4bc1a587e525cafec` |
| [godot/data/equipment/r24_rare_routes.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/data/equipment/r24_rare_routes.json) | `ba3e050b4cb95be70b250aa086aef74fbeb3f1d4` |
| [godot/src/simulation/combat/hunting_map_v2.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/src/simulation/combat/hunting_map_v2.gd) | `8207e7a970f815c322415cc6e08e50bb54439e8d` |
| [godot/src/simulation/combat/monster_catalogue_v2.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/src/simulation/combat/monster_catalogue_v2.gd) | `63ae94b258b8f152a96a60c6d276121d7574a2b9` |
| [godot/src/simulation/combat/v63_human_skill_combat_system.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/src/simulation/combat/v63_human_skill_combat_system.gd) | `1db5ec7931d50aed8cbe8a47e156a3b77008b8e0` |
| [godot/data/combat/v63_human_combat_catalog.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/data/combat/v63_human_combat_catalog.json) | `dd0d74b7ec82ccaad03756eef6d6bdb3359484df` |
| [godot/data/combat/v63_immortal_combat_catalog.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/data/combat/v63_immortal_combat_catalog.json) | `96a9339ba4d211d1dfc4abde6206462f854f21c0` |
| [godot/data/combat/v63_divine_combat_catalog.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/data/combat/v63_divine_combat_catalog.json) | `ced59e0dc9957259882c939546694a5766b95021` |
| [R24EarnedGear loot/blueprint](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/src/simulation/equipment/r24_earned_gear.gd#L2240) | `5ec839846ed1c2bf327dde69eb2e92636cea6abe` |
| [R24EnhancementV2 boss_supply](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/src/simulation/equipment/r24_enhancement_v2.gd) | `97f440f83fef1e6dd33525d275b5e28a2d2f5c3f` |

## 1. Danh bạ 25 Thủ Lĩnh địa phương

Thủ Lĩnh tier boss generic, **không đổi rank theo D5/tên**. Source r24_local_leaders.json 25 dòng, local_leaders admission hợp lệ; boss roll theo D1–5 1%/3%/8%/16%/100% thay actor 0, không tăng số quái. Cooldown theo band 30/45/60 simulation ticks (divisor4); c10 là khóa vùng logic, không phải tọa độ vật lý. Không dùng candidate 120/180/240 phút hoặc roll 25% cũ thay code. Một finite win và roster verified, không loot trên retreat; gear theo actor, enhancement supply theo map và một lần thắng, blueprint gate riêng. Đặc tính/chiêu là metadata khai báo, không khẳng định mọi consumer/visual đã hoạt động.

| Cảnh giới | Tên/encounter | Map | Gear | Blueprint |
|---|---|---|---|---|
| R02.1 | [Thiết Bối Hùng · Thủ Lĩnh](#leader-hunt_r02-c10-leader-thiet_boi_hung) | Linh Vụ Sơn | 25% | 6% |
| R03.4 | [Xích Diễm Báo · Thủ Lĩnh](#leader-hunt_r03-c10-leader-xich_diem_bao) | Bích Thủy Đàm | 25% | 6% |
| R04.7 | [Hàn Sương Hồ · Thủ Lĩnh](#leader-hunt_r04-c10-leader-han_suong_ho) | Hắc Thạch Cổ Động | 25% | 6% |
| R05.8 | [Hồ Yêu Mị Sư · Thủ Lĩnh](#leader-hunt_r05-c10-leader-ho_yeu_mi_su) | Xích Diễm Cốc | 25% | 6% |
| R06.8 | [Phù Văn Thạch Linh · Thủ Lĩnh](#leader-hunt_r06-c10-leader-phu_van_thach_linh) | U Minh Hoang Nguyên | 25% | 6% |
| R07.2 | [Ảnh Dực Ma Sát · Thủ Lĩnh](#leader-hunt_r07-c10-leader-anh_duc_ma_sat) | Huyết Linh Uyên | 25% | 6% |
| R08.9 | [Hàn Dực Yêu Nga · Thủ Lĩnh](#leader-hunt_r08-c10-leader-han_duc_yeu_nga) | Hư Phong Vực | 25% | 6% |
| R09.5 | [Kim Vũ Ưng · Thủ Lĩnh](#leader-hunt_r09-c10-leader-kim_vu_ung) | Vạn Yêu Thành | 25% | 6% |
| R10.8 | [Hắc Liên Ma Nữ · Thủ Lĩnh](#leader-hunt_r10-c10-leader-hac_lien_ma_nu) | Thiên Kiếp Hoang Địa | 25% | 6% |
| R12.7 | [Băng Phách Lộc · Thủ Lĩnh](#leader-hunt_r12-c10-leader-bang_phach_loc) | Địa Tiên Cổ Điện | 25% | 6% |
| R13.9 | [Hắc Vũ Yêu Tướng · Thủ Lĩnh](#leader-hunt_r13-c10-leader-hac_vu_yeu_tuong) | Thiên Vũ Đài | 25% | 6% |
| R14.2 | [Bạch Cốt Yêu Nhân · Thủ Lĩnh](#leader-hunt_r14-c10-leader-bach_cot_yeu_nhan) | Huyền Băng Thiên Hồ | 25% | 6% |
| R16.8 | [Hắc Phong Cùng Kỳ · Thủ Lĩnh](#leader-hunt_r16-c10-leader-hac_phong_cung_ky) | Kim Tiên Cấm Địa | 25% | 6% |
| R17.8 | [Bích Lân Yêu Cơ · Thủ Lĩnh](#leader-hunt_r17-c10-leader-bich_lan_yeu_co) | Thái Ất Lôi Trì | 25% | 6% |
| R18.9 | [Huyền Uyên Ma Quân · Thủ Lĩnh](#leader-hunt_r18-c10-leader-huyen_uyen_ma_quan) | Đại La Cốt Hải | 25% | 6% |
| R19.2 | [Bất Tử Huyết Ma · Thủ Lĩnh](#leader-hunt_r19-c10-leader-bat_tu_huyet_ma) | Vạn Tiên Chiến Trường | 25% | 6% |
| R21.8 | [Vạn Kiếm Cơ Vệ · Thủ Lĩnh](#leader-hunt_r21-c10-leader-van_kiem_co_ve) | Thần Mạch Sơn | 25% | 6% |
| R22.8 | [Hắc Nhật Ma Vương · Thủ Lĩnh](#leader-hunt_r22-c10-leader-hac_nhat_ma_vuong) | Chân Thần Cổ Thành | 25% | 6% |
| R23.10 | [Thái Dương Kim Ô · Thủ Lĩnh](#leader-hunt_r23-c10-leader-thai_duong_kim_o) | Tinh Hà Thần Vực | 25% | 6% |
| R24.10 | [Hỗn Độn Hung Thú · Thủ Lĩnh](#leader-hunt_r24-c10-leader-hon_don_hung_thu) | Thiên Quân Cấm Uyên | 25% | 6% |
| R25.9 | [Vạn Cốt Huyết Hổ · Thủ Lĩnh](#leader-hunt_r25-c10-leader-van_cot_huyet_ho) | Thần Vương Chiến Địa | 25% | 6% |
| R26.4 | [Hư Không Yêu Liên · Thủ Lĩnh](#leader-hunt_r26-c10-leader-hu_khong_yeu_lien) | Hỗn Nguyên Thần Hải | 25% | 6% |
| R27.10 | [Thái Cổ Cơ Hoàng · Thủ Lĩnh](#leader-hunt_r27-c10-leader-thai_co_co_hoang) | Thần Đế Cổ Mộ | 25% | 6% |
| R28.7 | [Hỗn Độn Cổ Thụ · Thủ Lĩnh](#leader-hunt_r28-c10-leader-hon_don_co_thu) | Vô Tướng Thần Vực | 25% | 6% |
| R29.8 | [Hỗn Độn Yêu Thánh · Thủ Lĩnh](#leader-hunt_r29-c10-leader-hon_don_yeu_thanh) | Hỗn Độn Biên Hoang | 25% | 6% |

<a id="leader-hunt_r02-c10-leader-thiet_boi_hung"></a>
### Thiết Bối Hùng · Thủ Lĩnh — `hunt_r02/c10/leader/thiet_boi_hung`

**R02.1 · Thủ Lĩnh · metal · yeu_thu.** Bản đồ Linh Vụ Sơn, `hunt_r02`/c10. Gốc [Thiết Bối Hùng](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-thiet_boi_hung), sinh thái rừng núi, hang động, vai trò guardian / movement hold (candidate). Cooldown 30 sim ticks. Phase HP 45%, modifier khai báo {"channel":"damage_reduction","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature `tmb.monster.skill.thiet_boi_hung.signature` Thiết Bối Hùng · Kim Hộ Giáp — guard/self_guard, ratio 0, range 0, cap 1, cast/CD 0.6/11s, element metal, effect {"id":"shield","duration_seconds":3,"magnitude":0.24}, phase —, interrupt false. 

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 1577.29688 / 27.23292 / 68.18625 | 1766.5725 / 28.8668952 / 71.5955625 | 1987.39406 / 30.5008704 / 75.004875 | 2239.76156 / 32.1348456 / 79.09605 | 2523.675 / 34.04115 / 83.187225 |

**13 chỉ số phụ raw:** `move_speed`=0.92; `attack_speed`=-0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.045; `crit_damage`=1.6; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0.04; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** metal 15%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.1` D1–5: 2/3/4/6/8; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R02; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `yeu_dan` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `thanh_thiet` ×1 (100%); `tinh_lang_bi` ×1 (20%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r03-c10-leader-xich_diem_bao"></a>
### Xích Diễm Báo · Thủ Lĩnh — `hunt_r03/c10/leader/xich_diem_bao`

**R03.4 · Thủ Lĩnh · fire · yeu_thu.** Bản đồ Bích Thủy Đàm, `hunt_r03`/c10. Gốc [Xích Diễm Báo](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-xich_diem_bao), sinh thái rừng núi, hang động, vai trò assassin / movement flank (candidate). Cooldown 30 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature `tmb.monster.skill.xich_diem_bao.signature` Xích Diễm Báo · Hỏa Ảnh Tập — assassin/dash_single, ratio 1.848, range 6, cap 1, cast/CD 0.65/10s, element fire, effect {"id":"mark","duration_seconds":3,"magnitude":0.12}, phase —, interrupt true. 

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 1082.54833 / 96.5651872 / 36.6275748 | 1212.45413 / 102.359098 / 38.4589535 | 1364.0109 / 108.15301 / 40.2903323 | 1537.21863 / 113.946921 / 42.4879868 | 1732.07733 / 120.706484 / 44.6856413 |

**13 chỉ số phụ raw:** `move_speed`=1.04; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** fire 15%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Actor species khớp bảng vùng: `tmb.monster.material.r03.essence` ×1 (10%); `tmb.monster.material.r03.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.1` D1–5: 2/3/4/6/8; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R03; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r03.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r03.bone` ×1 (100%); `tmb.monster.material.r03.essence` ×1 (10%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r04-c10-leader-han_suong_ho"></a>
### Hàn Sương Hồ · Thủ Lĩnh — `hunt_r04/c10/leader/han_suong_ho`

**R04.7 · Thủ Lĩnh · ice · yeu_thu.** Bản đồ Hắc Thạch Cổ Động, `hunt_r04`/c10. Gốc [Hàn Sương Hồ](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-han_suong_ho), sinh thái rừng núi, hang động, vai trò pack_leader / movement pack (candidate). Cooldown 30 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature `tmb.monster.skill.han_suong_ho.signature` Hàn Sương Hồ · Băng Hiệu Lệnh — pack/ally_buff, ratio 0, range 5, cap 4, cast/CD 0.8/12s, element ice, effect {"id":"attack_buff","duration_seconds":4,"magnitude":0.18}, phase —, interrupt true. 

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 3388.60098 / 140.965371 / 123.273736 | 3795.23309 / 149.423293 / 129.437423 | 4269.63723 / 157.881216 / 135.60111 | 4811.81339 / 166.339138 / 142.997534 | 5421.76156 / 176.206714 / 150.393958 |

**13 chỉ số phụ raw:** `move_speed`=1.16; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.5; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** ice 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.1` D1–5: 3/4/5/7/9; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R04; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r04.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r04.bone` ×1 (100%); `tmb.monster.material.r04.essence` ×1 (15%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r05-c10-leader-ho_yeu_mi_su"></a>
### Hồ Yêu Mị Sư · Thủ Lĩnh — `hunt_r05/c10/leader/ho_yeu_mi_su`

**R05.8 · Thủ Lĩnh · metal · yeu_thu.** Bản đồ Xích Diễm Cốc, `hunt_r05`/c10. Gốc [Hồ Yêu Mị Sư](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-ho_yeu_mi_su), sinh thái sơn trại, yêu thành, vai trò fighter / movement hold (candidate). Cooldown 30 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature UNKNOWN/HOLD — không có signature field trong row hiện hành. Trường candidate ref: {"basic_ref":"tmb.monster.skill.ho_yeu_mi_su.basic","signature_refs":["tmb.monster.skill.ho_yeu_mi_su.signature"],"phase_modifier":{"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}}; không thay consumer.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 7153.19398 / 253.169466 / 228.625087 | 8011.57726 / 268.359634 / 240.056341 | 9013.02442 / 283.549802 / 251.487595 | 10157.5355 / 298.73997 / 265.2051 | 11445.1104 / 316.461833 / 278.922606 |

**13 chỉ số phụ raw:** `move_speed`=1.16; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.5; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** metal 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.1` D1–5: 3/4/5/7/9; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R05; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r05.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r05.bone` ×1 (100%); `tmb.monster.material.r05.essence` ×1 (15%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r06-c10-leader-phu_van_thach_linh"></a>
### Phù Văn Thạch Linh · Thủ Lĩnh — `hunt_r06/c10/leader/phu_van_thach_linh`

**R06.8 · Thủ Lĩnh · earth · linh_thu.** Bản đồ U Minh Hoang Nguyên, `hunt_r06`/c10. Gốc [Phù Văn Thạch Linh](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-phu_van_thach_linh), sinh thái di tích, cơ quan điện, vai trò fighter / movement hold (candidate). Cooldown 30 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature UNKNOWN/HOLD — không có signature field trong row hiện hành. Trường candidate ref: {"basic_ref":"tmb.monster.skill.phu_van_thach_linh.basic","signature_refs":["tmb.monster.skill.phu_van_thach_linh.signature"],"phase_modifier":{"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}}; không thay consumer.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 11802.7701 / 417.729618 / 377.231392 | 13219.1025 / 442.793395 / 396.092962 | 14871.4903 / 467.857173 / 414.954532 | 16759.9335 / 492.92095 / 437.588415 | 18884.4321 / 522.162023 / 460.222299 |

**13 chỉ số phụ raw:** `move_speed`=1.16; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.5; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** earth 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.1` D1–5: 3/4/5/7/9; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R06; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r06.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r06.bone` ×1 (100%); `tmb.monster.material.r06.essence` ×1 (15%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r07-c10-leader-anh_duc_ma_sat"></a>
### Ảnh Dực Ma Sát · Thủ Lĩnh — `hunt_r07/c10/leader/anh_duc_ma_sat`

**R07.2 · Thủ Lĩnh · wind · ma_toc.** Bản đồ Huyết Linh Uyên, `hunt_r07`/c10. Gốc [Ảnh Dực Ma Sát](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-anh_duc_ma_sat), sinh thái ma vực, khe nứt, vai trò poison_dot / movement kite (candidate). Cooldown 30 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature `tmb.monster.skill.anh_duc_ma_sat.signature` Ảnh Dực Ma Sát · Phong Phệ Độc — poison/cone, ratio 0.954, range 3, cap 3, cast/CD 1/11s, element wind, effect {"id":"poison","duration_seconds":4,"magnitude":0.1}, phase —, interrupt true. 

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 13628.2299 / 430.455566 / 369.727439 | 15263.6175 / 456.2829 / 388.213811 | 17171.5696 / 482.110234 / 406.700183 | 19352.0864 / 507.937568 / 428.883829 | 21805.1678 / 538.069458 / 451.067475 |

**13 chỉ số phụ raw:** `move_speed`=1.4; `attack_speed`=-0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.03; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0.04; **kháng 10 kênh:** wind 15%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Actor species khớp bảng vùng: `tmb.monster.material.r07.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.2` D1–5: 3/4/5/7/9; `r24.enhance.ward.2`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R07; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r07.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r07.bone` ×1 (100%); `huyet_thu_tinh_huyet` ×1 (5%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r08-c10-leader-han_duc_yeu_nga"></a>
### Hàn Dực Yêu Nga · Thủ Lĩnh — `hunt_r08/c10/leader/han_duc_yeu_nga`

**R08.9 · Thủ Lĩnh · ice · yeu_thu.** Bản đồ Hư Phong Vực, `hunt_r08`/c10. Gốc [Hàn Dực Yêu Nga](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-han_duc_yeu_nga), sinh thái địa huyệt, trùng tổ, vai trò ranged_attacker / movement ranged (candidate). Cooldown 30 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature `tmb.monster.skill.han_duc_yeu_nga.signature` Hàn Dực Yêu Nga · Băng Phá Giáp — artillery/projectile, ratio 1.77, range 7, cap 1, cast/CD 0.9/8s, element ice, effect {"id":"defense_down","duration_seconds":3,"magnitude":0.16}, phase —, interrupt true. 

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 21877.6996 / 1265.09791 / 861.644785 | 24503.0236 / 1341.00378 / 904.727024 | 27565.9015 / 1416.90966 / 947.809264 | 31066.3335 / 1492.81553 / 999.507951 | 35004.3194 / 1581.37239 / 1051.20664 |

**13 chỉ số phụ raw:** `move_speed`=1.16; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.5; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** ice 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.2` D1–5: 3/4/5/7/9; `r24.enhance.ward.2`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R08; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r08.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r08.bone` ×1 (100%); `tmb.monster.material.r08.essence` ×1 (15%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r09-c10-leader-kim_vu_ung"></a>
### Kim Vũ Ưng · Thủ Lĩnh — `hunt_r09/c10/leader/kim_vu_ung`

**R09.5 · Thủ Lĩnh · metal · yeu_thu.** Bản đồ Vạn Yêu Thành, `hunt_r09`/c10. Gốc [Kim Vũ Ưng](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-kim_vu_ung), sinh thái rừng núi, hang động, vai trò fighter / movement hold (candidate). Cooldown 30 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature UNKNOWN/HOLD — không có signature field trong row hiện hành. Trường candidate ref: {"basic_ref":"tmb.monster.skill.kim_vu_ung.basic","signature_refs":["tmb.monster.skill.kim_vu_ung.signature"],"phase_modifier":{"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}}; không thay consumer.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 48520.3701 / 1717.25752 / 1550.77212 | 54342.8145 / 1820.29298 / 1628.31073 | 61135.6664 / 1923.32843 / 1705.84933 | 68898.9256 / 2026.36388 / 1798.89566 | 77632.5922 / 2146.57191 / 1891.94199 |

**13 chỉ số phụ raw:** `move_speed`=1.16; `attack_speed`=0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.09; `crit_damage`=1.5; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** metal 15%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Actor species khớp bảng vùng: `tmb.monster.material.r09.essence` ×1 (10%); `tmb.monster.material.r09.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.2` D1–5: 3/4/5/7/9; `r24.enhance.ward.2`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R09; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r09.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r09.bone` ×1 (100%); `tmb.monster.material.r09.essence` ×1 (10%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r10-c10-leader-hac_lien_ma_nu"></a>
### Hắc Liên Ma Nữ · Thủ Lĩnh — `hunt_r10/c10/leader/hac_lien_ma_nu`

**R10.8 · Thủ Lĩnh · nether · ma_toc.** Bản đồ Thiên Kiếp Hoang Địa, `hunt_r10`/c10. Gốc [Hắc Liên Ma Nữ](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lien_ma_nu), sinh thái ma vực, khe nứt, vai trò assassin / movement flank (candidate). Cooldown 30 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature `tmb.monster.skill.hac_lien_ma_nu.signature` Hắc Liên Ma Nữ · Âm Ảnh Tập — assassin/dash_single, ratio 1.947, range 6, cap 1, cast/CD 0.65/9s, element nether, effect {"id":"mark","duration_seconds":3,"magnitude":0.12}, phase —, interrupt true. 

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 40568.0194 / 3618.73761 / 1372.60216 | 45436.1817 / 3835.86186 / 1441.23227 | 51115.7044 / 4052.98612 / 1509.86238 | 57606.5875 / 4270.11038 / 1592.2185 | 64908.831 / 4523.42201 / 1674.57463 |

**13 chỉ số phụ raw:** `move_speed`=0.92; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** nether 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.2` D1–5: 4/5/6/8/10; `r24.enhance.ward.2`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R10; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r10.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r10.bone` ×1 (100%); `tmb.monster.material.r10.essence` ×1 (15%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r12-c10-leader-bang_phach_loc"></a>
### Băng Phách Lộc · Thủ Lĩnh — `hunt_r12/c10/leader/bang_phach_loc`

**R12.7 · Thủ Lĩnh · ice · yeu_thu.** Bản đồ Địa Tiên Cổ Điện, `hunt_r12`/c10. Gốc [Băng Phách Lộc](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bang_phach_loc), sinh thái rừng núi, hang động, vai trò pack_leader / movement pack (candidate). Cooldown 45 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature `tmb.monster.skill.bang_phach_loc.signature` Băng Phách Lộc · Băng Hiệu Lệnh — pack/ally_buff, ratio 0, range 5, cap 4, cast/CD 0.8/13s, element ice, effect {"id":"attack_buff","duration_seconds":4,"magnitude":0.18}, phase —, interrupt true. 

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 201055.399 / 7744.33255 / 5683.97219 | 225182.047 / 8208.9925 / 5968.1708 | 253329.803 / 8673.65246 / 6252.36941 | 285498.667 / 9138.31241 / 6593.40774 | 321688.639 / 9680.41569 / 6934.44608 |

**13 chỉ số phụ raw:** `move_speed`=0.92; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** ice 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.2` D1–5: 4/5/6/8/10; `r24.enhance.ward.2`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R12; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r12.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r12.bone` ×1 (100%); `tmb.monster.material.r12.essence` ×1 (15%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r13-c10-leader-hac_vu_yeu_tuong"></a>
### Hắc Vũ Yêu Tướng · Thủ Lĩnh — `hunt_r13/c10/leader/hac_vu_yeu_tuong`

**R13.9 · Thủ Lĩnh · nether · yeu_thu.** Bản đồ Thiên Vũ Đài, `hunt_r13`/c10. Gốc [Hắc Vũ Yêu Tướng](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_vu_yeu_tuong), sinh thái sơn trại, yêu thành, vai trò berserker / movement rush (candidate). Cooldown 45 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature UNKNOWN/HOLD — không có signature field trong row hiện hành. Trường candidate ref: {"basic_ref":"tmb.monster.skill.hac_vu_yeu_tuong.basic","signature_refs":["tmb.monster.skill.hac_vu_yeu_tuong.signature"],"phase_modifier":{"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}}; không thay consumer.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 333421.068 / 13752.8066 / 9690.96861 | 373431.596 / 14577.975 / 10175.517 | 420110.546 / 15403.1434 / 10660.0655 | 473457.917 / 16228.3118 / 11241.5236 | 533473.709 / 17191.0083 / 11822.9817 |

**13 chỉ số phụ raw:** `move_speed`=1.28; `attack_speed`=-0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.03; `crit_damage`=1.6; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** nether 15%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Actor species khớp bảng vùng: `tmb.monster.material.r13.essence` ×1 (15%); `tmb.monster.material.r13.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.3` D1–5: 4/5/6/8/10; `r24.enhance.ward.3`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R13; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r13.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r13.bone` ×1 (100%); `tmb.monster.material.r13.essence` ×1 (15%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r14-c10-leader-bach_cot_yeu_nhan"></a>
### Bạch Cốt Yêu Nhân · Thủ Lĩnh — `hunt_r14/c10/leader/bach_cot_yeu_nhan`

**R14.2 · Thủ Lĩnh · earth · yeu_thu.** Bản đồ Huyền Băng Thiên Hồ, `hunt_r14`/c10. Gốc [Bạch Cốt Yêu Nhân](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bach_cot_yeu_nhan), sinh thái sơn trại, yêu thành, vai trò assassin / movement flank (candidate). Cooldown 45 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature `tmb.monster.skill.bach_cot_yeu_nhan.signature` Bạch Cốt Yêu Nhân · Thổ Ảnh Tập — assassin/dash_single, ratio 1.947, range 6, cap 1, cast/CD 0.65/10s, element earth, effect {"id":"mark","duration_seconds":3,"magnitude":0.12}, phase —, interrupt true. 

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 251823.487 / 22463.0913 / 8520.34355 | 282042.306 / 23810.8768 / 8946.36073 | 317297.594 / 25158.6623 / 9372.3779 | 357589.352 / 26506.4477 / 9883.59852 | 402917.579 / 28078.8641 / 10394.8191 |

**13 chỉ số phụ raw:** `move_speed`=1.4; `attack_speed`=-0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.045; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** earth 15%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Actor species khớp bảng vùng: `tmb.monster.material.r14.essence` ×1 (15%); `tmb.monster.material.r14.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.3` D1–5: 4/5/6/8/10; `r24.enhance.ward.3`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R14; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r14.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r14.bone` ×1 (100%); `tmb.monster.material.r14.essence` ×1 (15%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r16-c10-leader-hac_phong_cung_ky"></a>
### Hắc Phong Cùng Kỳ · Thủ Lĩnh — `hunt_r16/c10/leader/hac_phong_cung_ky`

**R16.8 · Thủ Lĩnh · wind · yeu_thu.** Bản đồ Kim Tiên Cấm Địa, `hunt_r16`/c10. Gốc [Hắc Phong Cùng Kỳ](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_phong_cung_ky), sinh thái hoang vực, cổ chiến trường, vai trò berserker / movement rush (candidate). Cooldown 45 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature UNKNOWN/HOLD — không có signature field trong row hiện hành. Trường candidate ref: {"basic_ref":"tmb.monster.skill.hac_phong_cung_ky.basic","signature_refs":["tmb.monster.skill.hac_phong_cung_ky.signature"],"phase_modifier":{"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}}; không thay consumer.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 1454144.77 / 67977.2524 / 45958.1558 | 1628642.15 / 72055.8876 / 48256.0636 | 1832222.41 / 76134.5227 / 50553.9713 | 2064885.58 / 80213.1579 / 53311.4607 | 2326631.64 / 84971.5656 / 56068.95 |

**13 chỉ số phụ raw:** `move_speed`=0.92; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** wind 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.3` D1–5: 5/6/7/9/11; `r24.enhance.ward.3`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R16; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r16.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r16.bone` ×1 (100%); `tmb.monster.material.r16.essence` ×1 (22.5%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r17-c10-leader-bich_lan_yeu_co"></a>
### Bích Lân Yêu Cơ · Thủ Lĩnh — `hunt_r17/c10/leader/bich_lan_yeu_co`

**R17.8 · Thủ Lĩnh · metal · yeu_thu.** Bản đồ Thái Ất Lôi Trì, `hunt_r17`/c10. Gốc [Bích Lân Yêu Cơ](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bich_lan_yeu_co), sinh thái sơn trại, yêu thành, vai trò fighter / movement hold (candidate). Cooldown 45 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature UNKNOWN/HOLD — không có signature field trong row hiện hành. Trường candidate ref: {"basic_ref":"tmb.monster.skill.bich_lan_yeu_co.basic","signature_refs":["tmb.monster.skill.bich_lan_yeu_co.signature"],"phase_modifier":{"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}}; không thay consumer.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 2912777.65 / 103090.502 / 93096.041 | 3262310.96 / 109275.932 / 97750.843 | 3670099.83 / 115461.363 / 102405.645 | 4136144.26 / 121646.793 / 107991.408 | 4660444.23 / 128863.128 / 113577.17 |

**13 chỉ số phụ raw:** `move_speed`=0.92; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** metal 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.3` D1–5: 5/6/7/9/11; `r24.enhance.ward.3`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R17; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r17.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r17.bone` ×1 (100%); `tmb.monster.material.r17.essence` ×1 (22.5%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r18-c10-leader-huyen_uyen_ma_quan"></a>
### Huyền Uyên Ma Quân · Thủ Lĩnh — `hunt_r18/c10/leader/huyen_uyen_ma_quan`

**R18.9 · Thủ Lĩnh · nether · ma_toc.** Bản đồ Đại La Cốt Hải, `hunt_r18`/c10. Gốc [Huyền Uyên Ma Quân](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyen_uyen_ma_quan), sinh thái ma vực, khe nứt, vai trò fighter / movement hold (candidate). Cooldown 45 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature UNKNOWN/HOLD — không có signature field trong row hiện hành. Trường candidate ref: {"basic_ref":"tmb.monster.skill.huyen_uyen_ma_quan.basic","signature_refs":["tmb.monster.skill.huyen_uyen_ma_quan.signature"],"phase_modifier":{"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}}; không thay consumer.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 4950265.61 / 175202.309 / 158216.722 | 5544297.48 / 185714.447 / 166127.558 | 6237334.67 / 196226.586 / 174038.394 | 7029377.17 / 206738.724 / 183531.397 | 7920424.98 / 219002.886 / 193024.4 |

**13 chỉ số phụ raw:** `move_speed`=1.04; `attack_speed`=0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.09; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** nether 15%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Actor species khớp bảng vùng: `dai_la_kim_cot` ×1 (15%); `tmb.monster.material.r18.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.3` D1–5: 5/6/7/9/11; `r24.enhance.ward.3`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R18; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `dai_la_kim_cot` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r18.bone` ×1 (100%); `dai_la_kim_cot` ×1 (15%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r19-c10-leader-bat_tu_huyet_ma"></a>
### Bất Tử Huyết Ma · Thủ Lĩnh — `hunt_r19/c10/leader/bat_tu_huyet_ma`

**R19.2 · Thủ Lĩnh · nether · ma_toc.** Bản đồ Vạn Tiên Chiến Trường, `hunt_r19`/c10. Gốc [Bất Tử Huyết Ma](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bat_tu_huyet_ma), sinh thái ma vực, khe nứt, vai trò poison_dot / movement kite (candidate). Cooldown 45 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature `tmb.monster.skill.bat_tu_huyet_ma.signature` Bất Tử Huyết Ma · Âm Phệ Độc — poison/cone, ratio 1.062, range 3, cap 3, cast/CD 1/9s, element nether, effect {"id":"poison","duration_seconds":4,"magnitude":0.1}, phase —, interrupt true. 

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 4783973.79 / 175281.33 / 179382.132 | 5358050.64 / 185798.209 / 188351.239 | 6027806.97 / 196315.089 / 197320.346 | 6793242.78 / 206831.969 / 208083.274 | 7654358.06 / 219101.662 / 218846.202 |

**13 chỉ số phụ raw:** `move_speed`=1.16; `attack_speed`=-0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.03; `crit_damage`=1.5; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0.04; **kháng 10 kênh:** nether 15%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Actor species khớp bảng vùng: `tmb.monster.material.r19.essence` ×1 (15%); `tmb.monster.material.r19.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.4` D1–5: 5/6/7/9/11; `r24.enhance.ward.4`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R19; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r19.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r19.bone` ×1 (100%); `tmb.monster.material.r19.essence` ×1 (15%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r21-c10-leader-van_kiem_co_ve"></a>
### Vạn Kiếm Cơ Vệ · Thủ Lĩnh — `hunt_r21/c10/leader/van_kiem_co_ve`

**R21.8 · Thủ Lĩnh · metal · linh_thu.** Bản đồ Thần Mạch Sơn, `hunt_r21`/c10. Gốc [Vạn Kiếm Cơ Vệ](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-van_kiem_co_ve), sinh thái di tích, cơ quan điện, vai trò fighter / movement hold (candidate). Cooldown 60 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature UNKNOWN/HOLD — không có signature field trong row hiện hành. Trường candidate ref: {"basic_ref":"tmb.monster.skill.van_kiem_co_ve.basic","signature_refs":["tmb.monster.skill.van_kiem_co_ve.signature"],"phase_modifier":{"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}}; không thay consumer.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 21589526.1 / 764107.448 / 690028.438 | 24180269.3 / 809953.894 / 724529.86 | 27202802.9 / 855800.341 / 759031.281 | 30657127.1 / 901646.788 / 800432.988 | 34543241.8 / 955134.309 / 841834.694 |

**13 chỉ số phụ raw:** `move_speed`=0.92; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** metal 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.4` D1–5: 5/6/7/9/11; `r24.enhance.ward.4`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R21; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r21.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r21.essence` ×1 (100%); `than_thu_cot` ×1 (22.5%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r22-c10-leader-hac_nhat_ma_vuong"></a>
### Hắc Nhật Ma Vương · Thủ Lĩnh — `hunt_r22/c10/leader/hac_nhat_ma_vuong`

**R22.8 · Thủ Lĩnh · fire · ma_toc.** Bản đồ Chân Thần Cổ Thành, `hunt_r22`/c10. Gốc [Hắc Nhật Ma Vương](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_nhat_ma_vuong), sinh thái ma vực, khe nứt, vai trò assassin / movement flank (candidate). Cooldown 60 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature `tmb.monster.skill.hac_nhat_ma_vuong.signature` Hắc Nhật Ma Vương · Hỏa Ảnh Tập — assassin/dash_single, ratio 1.749, range 6, cap 1, cast/CD 0.65/10s, element fire, effect {"id":"mark","duration_seconds":3,"magnitude":0.12}, phase —, interrupt true. 

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 16519280.8 / 1473548.47 / 558923.034 | 18501594.5 / 1561961.37 / 586869.186 | 20814293.8 / 1650374.28 / 614815.338 | 23457378.7 / 1738787.19 / 648350.72 | 26430849.3 / 1841935.58 / 681886.102 |

**13 chỉ số phụ raw:** `move_speed`=1.4; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.7; `crit_resistance`=0.08; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** fire 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.4` D1–5: 6/7/8/10/12; `r24.enhance.ward.4`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R22; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r22.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r22.bone` ×1 (100%); `tmb.monster.material.r22.essence` ×1 (22.5%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r23-c10-leader-thai_duong_kim_o"></a>
### Thái Dương Kim Ô · Thủ Lĩnh — `hunt_r23/c10/leader/thai_duong_kim_o`

**R23.10 · Thủ Lĩnh · metal · linh_thu.** Bản đồ Tinh Hà Thần Vực, `hunt_r23`/c10. Gốc [Thái Dương Kim Ô](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-thai_duong_kim_o), sinh thái thiên vực, thần điện, vai trò ranged_attacker / movement ranged (candidate). Cooldown 60 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature `tmb.monster.skill.thai_duong_kim_o.signature` Thái Dương Kim Ô · Kim Phá Giáp — artillery/projectile, ratio 1.77, range 7, cap 1, cast/CD 0.9/9s, element metal, effect {"id":"defense_down","duration_seconds":3,"magnitude":0.16}, phase —, interrupt true. 

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 44516580.7 / 2251111.17 / 1623396.67 | 49858570.3 / 2386177.84 / 1704566.51 | 56090891.6 / 2521244.51 / 1785736.34 | 63213544.5 / 2656311.18 / 1883140.14 | 71226529 / 2813888.96 / 1980543.94 |

**13 chỉ số phụ raw:** `move_speed`=0.92; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** metal 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.4` D1–5: 6/7/8/10/12; `r24.enhance.ward.4`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R23; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r23.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r23.bone` ×1 (100%); `tmb.monster.material.r23.essence` ×1 (22.5%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r24-c10-leader-hon_don_hung_thu"></a>
### Hỗn Độn Hung Thú · Thủ Lĩnh — `hunt_r24/c10/leader/hon_don_hung_thu`

**R24.10 · Thủ Lĩnh · yang · yeu_thu.** Bản đồ Thiên Quân Cấm Uyên, `hunt_r24`/c10. Gốc [Hỗn Độn Hung Thú](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_don_hung_thu), sinh thái hoang vực, cổ chiến trường, vai trò fighter / movement hold (candidate). Cooldown 60 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature UNKNOWN/HOLD — không có signature field trong row hiện hành. Trường candidate ref: {"basic_ref":"tmb.monster.skill.hon_don_hung_thu.basic","signature_refs":["tmb.monster.skill.hon_don_hung_thu.signature"],"phase_modifier":{"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}}; không thay consumer.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 102889106 / 3641503.36 / 3288465.36 | 115235798 / 3859993.56 / 3452888.63 | 129640273 / 4078483.76 / 3617311.9 | 146102530 / 4296973.96 / 3814619.82 | 164622569 / 4551879.2 / 4011927.74 |

**13 chỉ số phụ raw:** `move_speed`=1.4; `attack_speed`=-0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.045; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** yang 15%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Actor species khớp bảng vùng: `tmb.monster.material.r24.essence` ×1 (15%); `tmb.monster.material.r24.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.4` D1–5: 6/7/8/10/12; `r24.enhance.ward.4`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R24; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r24.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r24.bone` ×1 (100%); `tmb.monster.material.r24.essence` ×1 (15%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r25-c10-leader-van_cot_huyet_ho"></a>
### Vạn Cốt Huyết Hổ · Thủ Lĩnh — `hunt_r25/c10/leader/van_cot_huyet_ho`

**R25.9 · Thủ Lĩnh · earth · yeu_thu.** Bản đồ Thần Vương Chiến Địa, `hunt_r25`/c10. Gốc [Vạn Cốt Huyết Hổ](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-van_cot_huyet_ho), sinh thái rừng núi, hang động, vai trò assassin / movement flank (candidate). Cooldown 60 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature `tmb.monster.skill.van_cot_huyet_ho.signature` Vạn Cốt Huyết Hổ · Thổ Ảnh Tập — assassin/dash_single, ratio 1.947, range 6, cap 1, cast/CD 0.65/8s, element earth, effect {"id":"mark","duration_seconds":3,"magnitude":0.12}, phase —, interrupt true. 

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 76432874.5 / 6817944.82 / 2586074.7 | 85604819.4 / 7227021.5 / 2715378.44 | 96305421.8 / 7636098.19 / 2844682.17 | 108534682 / 8045174.88 / 2999846.65 | 122292599 / 8522431.02 / 3155011.13 |

**13 chỉ số phụ raw:** `move_speed`=1.16; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.5; `crit_resistance`=0.08; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** earth 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.5` D1–5: 6/7/8/10/12; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R25; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r25.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r25.bone` ×1 (100%); `tmb.monster.material.r25.essence` ×1 (22.5%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r26-c10-leader-hu_khong_yeu_lien"></a>
### Hư Không Yêu Liên · Thủ Lĩnh — `hunt_r26/c10/leader/hu_khong_yeu_lien`

**R26.4 · Thủ Lĩnh · wood · yeu_thuc.** Bản đồ Hỗn Nguyên Thần Hải, `hunt_r26`/c10. Gốc [Hư Không Yêu Liên](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hu_khong_yeu_lien), sinh thái linh lâm, độc đầm, vai trò caster / movement ranged (candidate). Cooldown 60 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature UNKNOWN/HOLD — không có signature field trong row hiện hành. Trường candidate ref: {"basic_ref":"tmb.monster.skill.hu_khong_yeu_lien.basic","signature_refs":["tmb.monster.skill.hu_khong_yeu_lien.signature"],"phase_modifier":{"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}}; không thay consumer.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 124055640 / 10081987.2 / 3680771.74 | 138942317 / 10686906.4 / 3864810.33 | 156310107 / 11291825.6 / 4048848.92 | 176159009 / 11896744.9 / 4269695.22 | 198489024 / 12602484 / 4490541.53 |

**13 chỉ số phụ raw:** `move_speed`=0.8; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.5; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** wood 15%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Actor species khớp bảng vùng: `tmb.monster.material.r26.essence` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.5` D1–5: 6/7/8/10/12; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R26; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r26.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r26.essence` ×1 (100%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r27-c10-leader-thai_co_co_hoang"></a>
### Thái Cổ Cơ Hoàng · Thủ Lĩnh — `hunt_r27/c10/leader/thai_co_co_hoang`

**R27.10 · Thủ Lĩnh · earth · linh_thu.** Bản đồ Thần Đế Cổ Mộ, `hunt_r27`/c10. Gốc [Thái Cổ Cơ Hoàng](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-thai_co_co_hoang), sinh thái di tích, cơ quan điện, vai trò berserker / movement rush (candidate). Cooldown 60 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature UNKNOWN/HOLD — không có signature field trong row hiện hành. Trường candidate ref: {"basic_ref":"tmb.monster.skill.thai_co_co_hoang.basic","signature_refs":["tmb.monster.skill.thai_co_co_hoang.signature"],"phase_modifier":{"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}}; không thay consumer.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 408921284 / 17797600 / 10098811.4 | 457991838 / 18865456 / 10603751.9 | 515240818 / 19933312 / 11108692.5 | 580668223 / 21001168 / 11714621.2 | 654274055 / 22247000 / 12320549.8 |

**13 chỉ số phụ raw:** `move_speed`=1.4; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.7; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** earth 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.5` D1–5: 6/7/8/10/12; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R27; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r27.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r27.bone` ×1 (100%); `tmb.monster.material.r27.essence` ×1 (22.5%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r28-c10-leader-hon_don_co_thu"></a>
### Hỗn Độn Cổ Thụ · Thủ Lĩnh — `hunt_r28/c10/leader/hon_don_co_thu`

**R28.7 · Thủ Lĩnh · wood · yeu_thuc.** Bản đồ Vô Tướng Thần Vực, `hunt_r28`/c10. Gốc [Hỗn Độn Cổ Thụ](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_don_co_thu), sinh thái linh lâm, độc đầm, vai trò caster / movement ranged (candidate). Cooldown 60 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature `tmb.monster.skill.hon_don_co_thu.signature` Hỗn Độn Cổ Thụ · Mộc Nhiếp Hồn — drain/single, ratio 1.219, range 4, cap 1, cast/CD 1/11s, element wood, effect {"id":"lifesteal","duration_seconds":0,"magnitude":0.25}, phase —, interrupt true. 

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 369059235 / 29993400.3 / 10950109.2 | 413346343 / 31793004.3 / 11497614.6 | 465014636 / 33592608.3 / 12045120.1 | 524064113 / 35392212.3 / 12702126.6 | 590494776 / 37491750.3 / 13359133.2 |

**13 chỉ số phụ raw:** `move_speed`=0.92; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** wood 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.5` D1–5: 7/8/9/11/13; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R28; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r28.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r28.bone` ×1 (100%); `tmb.monster.material.r28.essence` ×1 (22.5%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="leader-hunt_r29-c10-leader-hon_don_yeu_thanh"></a>
### Hỗn Độn Yêu Thánh · Thủ Lĩnh — `hunt_r29/c10/leader/hon_don_yeu_thanh`

**R29.8 · Thủ Lĩnh · metal · yeu_thu.** Bản đồ Hỗn Độn Biên Hoang, `hunt_r29`/c10. Gốc [Hỗn Độn Yêu Thánh](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_don_yeu_thanh), sinh thái sơn trại, yêu thành, vai trò fighter / movement hold (candidate). Cooldown 60 sim ticks. Phase HP 45%, modifier khai báo {"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}. Signature UNKNOWN/HOLD — không có signature field trong row hiện hành. Trường candidate ref: {"basic_ref":"tmb.monster.skill.hon_don_yeu_thanh.basic","signature_refs":["tmb.monster.skill.hon_don_yeu_thanh.signature"],"phase_modifier":{"channel":"attack_speed","value":0.12,"duration_seconds":6,"telegraph_seconds":1.5,"once_per_life":true,"counterplay":"interrupt or disengage during short modifier"}}; không thay consumer.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE | 1186081860 / 41978410.1 / 37908669.6 | 1328411680 / 44497114.7 / 39804103.1 | 1494463140 / 47015819.4 / 41699536.6 | 1684236240 / 49534524 / 43974056.7 | 1897730970 / 52473012.7 / 46248576.9 |

**13 chỉ số phụ raw:** `move_speed`=1.4; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.7; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; **kháng 10 kênh:** metal 22%, còn lại 0. 5 hàng chỉ số khớp candidate.

**Rơi SOURCE:** Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.5` D1–5: 7/8/9/11/13; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R29; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r29.essence` là yêu cầu rare route, không bảo đảm rơi. **D16 candidate cũ (không áp dụng):** `tmb.monster.material.r29.bone` ×1 (100%); `tmb.monster.material.r29.essence` ×1 (22.5%). [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

## 2. Danh bạ 9 Boss định danh

Ranked R24 route giữ đúng realm/floor và origin kỹ thuật; không tạo loot của một loài gốc thứ hai. Legacy exact6; ranked 1–30 eligible trong nhóm ≤6, không sửa Boss LOCK. **Nguồn stats khác candidate:** install_boss_spawn lấy create_actor(origin, realm,floor), thay tier gốc bằng boss tier2.50/1.30/1.18, nhân LEVELS D1–5 và boss_hp/attack/defense_factor đúng một lần. G=1.65^(realm−1)×1.03^(floor−1), base HP190/ATK23/DEF19; không thêm multiplier rank theo tên. Bảng SOURCE là tính toán từ code, không phải trận thực. Stat phụ ở legacy create_actor là Core neutral (move1, crit chance .05, crit damage1.5; các rate/kháng khác 0 trước modifiers); không lấy stat phụ candidate để tuyên bố runtime. Mỗi Boss có 5 hàng candidate và 5 hàng source tính.

| Boss | Rank | Realm | Vùng | Cooldown (sim ticks) |
|---|---|---|---|---:|
| [Thiết Giáp Sơn Viên](#boss-tmb-boss-thiet_giap_son_vien) | Thủ Lĩnh | R01.5 | Thanh Trúc Lâm | 30 |
| [Xích Viêm Lang Vương](#boss-tmb-boss-xich_viem_lang_vuong) | Đại Yêu | R01.7 | Bạch Thạch Khê | 60 |
| [Bách Độc Chu Hậu](#boss-tmb-boss-bach_doc_chu_hau) | Yêu Vương | R01.9 | Hắc Phong Cốc | 120 |
| [Lôi Ngục Tiên Tướng](#boss-tmb-boss-loi_nguc_tien_tuong) | Thủ Lĩnh | R11.6 | Tiên Linh Sơn | 60 |
| [Hàn Nguyệt Ảo Hậu](#boss-tmb-boss-han_nguyet_ao_hau) | Đại Yêu | R15.7 | Tiên Tủy Hải | 120 |
| [U Minh Cổ Tiên](#boss-tmb-boss-u_minh_co_tien) | Yêu Vương | R20.10 | Tiên Đế Di Cung | 240 |
| [Cửu Tiêu Kiếp Long](#boss-tmb-boss-cuu_tieu_kiep_long) | Thủ Lĩnh | R30.10 | Sáng Thế Thiên Khuyết | 90 |
| [Bất Diệt Huyết Ma Tôn](#boss-tmb-boss-bat_diet_huyet_ma_ton) | Đại Yêu | R30.10 | Sáng Thế Thiên Khuyết | 180 |
| [Thái Sơ Pháp Tắc Đế](#boss-tmb-boss-thai_so_phap_tac_de) | Yêu Vương | R30.10 | Sáng Thế Thiên Khuyết | 360 |

<a id="boss-tmb-boss-thiet_giap_son_vien"></a>
### Thiết Giáp Sơn Viên — `tmb.boss.thiet_giap_son_vien`

**Thủ Lĩnh · R01.5 · Thanh Trúc Lâm / `thanh_truc_lam`.** Lãnh địa candidate thanh_truc_lam/c10; origin kỹ thuật [Nham Giáp Thú](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-nham_giap_thu), không suy diễn danh tính/habitat thật từ origin. Phase 70%, 35%, theme không khai báo; counter element —, counter window —, break gauge —, max summons —; metadata source, gate nguyên trạng. Cooldown 30 sim ticks, hồi giữa lần thử 0.2%/tick theo source, giữ life/phase.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked (tính) | 521.251268 / 24.8357025 / 33.3087579 | 695.00169 / 30.2874421 / 37.8508613 | 973.002366 / 35.7391817 / 42.3929646 | 1355.2533 / 42.4024189 / 48.0705938 | 1876.50456 / 49.9742794 / 54.8837489 |

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 CANDIDATE | 855.386696 / 29.769708 / 26.7308342 | 958.033099 / 31.5558905 / 28.0673759 | 1077.78724 / 33.342073 / 29.4039177 | 1214.64911 / 35.1282555 / 31.0077677 | 1368.61871 / 37.212135 / 32.6116178 |

**13 stat phụ và kháng CANDIDATE:** `move_speed`=0.9; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0.12; `effect_hit`=0.05; `effect_resistance`=0.18; `defense_penetration`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; earth 20%, kháng còn lại 0. Không lấy làm số runtime. **Chiêu Boss source:** `tmb.bossskill.thiet_giap_son_vien.rock_slam` Nham Chấn — damage/circle, ratio 1.25, range 4.8, cap 3, cast/CD 0.8/7s, element earth, effect damage power 0 duration 6, phase 1, interrupt —; `tmb.bossskill.thiet_giap_son_vien.stone_breaker` Phá Sơn Kích — damage/single_target, ratio 1.8, range 3.6, cap 3, cast/CD 1.1/12s, element earth, effect damage power 0 duration 6, phase 2, interrupt —; `tmb.bossskill.thiet_giap_son_vien.active_01` Hoành Sơn Chưởng — damage/single_target, ratio 1.85, range 4.8, cap 3, cast/CD 1.8/11s, element earth, effect damage power 0 duration 6, phase 1, interrupt —; `tmb.bossskill.thiet_giap_son_vien.active_02` Liệt Địa Chấn — guard/circle, ratio 0.05, range 4.8, cap 3, cast/CD 2/16s, element earth, effect guard power 0.35 duration 4, phase 2, interrupt —; `tmb.bossskill.thiet_giap_son_vien.active_03` Phi Thạch Truy Sát — mark/single_target, ratio 1.45, range 8, cap 3, cast/CD 1.7/13s, element earth, effect mark power 1.15 duration 6, phase 1, interrupt —; `tmb.bossskill.thiet_giap_son_vien.ultimate` Sơn Băng Liệt Địa — damage/circle, ratio 1.25, range 5, cap 3, cast/CD 3/38s, element earth, effect damage power 0 duration 6, phase 3, interrupt —.

**Rơi SOURCE:** Thắng vùng legacy: `linh_moc` ×3 cơ sở, `thanh_thiet` ×1 cơ sở, `thanh_linh_thao` ×1 cơ sở; rare `linh_tuy`; Linh Tủy thêm mỗi 4 thắng hợp lệ. `r24.enhance.crystal.1` D1–5: 2/3/4/6/8; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R01. Blueprint 10% tại R01 (forge active, scale version, actual claim); chase material `yeu_dan` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `thanh_thiet` ×1 (100%); `tinh_lang_bi` ×1 (25%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="boss-tmb-boss-xich_viem_lang_vuong"></a>
### Xích Viêm Lang Vương — `tmb.boss.xich_viem_lang_vuong`

**Đại Yêu · R01.7 · Bạch Thạch Khê / `bach_thach_khe`.** Lãnh địa candidate bach_thach_khe/c10; origin kỹ thuật [Hắc Lang Vương](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lang_vuong), không suy diễn danh tính/habitat thật từ origin. Phase 70%, 35%, theme không khai báo; counter element —, counter window —, break gauge —, max summons —; metadata source, gate nguyên trạng. Cooldown 60 sim ticks, hồi giữa lần thử 0.15%/tick theo source, giữ life/phase.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked (tính) | 489.1883 / 33.6671403 / 23.5581742 | 652.251067 / 41.0574882 / 26.7706525 | 913.151494 / 48.4478361 / 29.9831308 | 1271.88958 / 57.4804835 / 33.9987287 | 1761.07788 / 67.7448556 / 38.8174461 |

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 CANDIDATE | 1588.08955 / 33.5051074 / 24.955693 | 1778.6603 / 35.5154139 / 26.2034776 | 2000.99284 / 37.5257203 / 27.4512623 | 2255.08717 / 39.5360268 / 28.9486039 | 2540.94329 / 41.8813843 / 30.4459455 |

**13 stat phụ và kháng CANDIDATE:** `move_speed`=0.9; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0.12; `effect_hit`=0.05; `effect_resistance`=0.18; `defense_penetration`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; fire 20%, kháng còn lại 0. Không lấy làm số runtime. **Chiêu Boss source:** `tmb.bossskill.xich_viem_lang_vuong.active_01` Hỏa Lang Đột — damage/single_target, ratio 1.75, range 9, cap 3, cast/CD 1.9/12s, element fire, effect damage power 0 duration 6, phase 1, interrupt —; `tmb.bossskill.xich_viem_lang_vuong.active_02` Lang Nha Xé — mark/single_target, ratio 0.85, range 3.8, cap 3, cast/CD 1/11s, element fire, effect mark power 1.15 duration 6, phase 1, interrupt —; `tmb.bossskill.xich_viem_lang_vuong.active_03` Lang Vương Khiếu — guard/circle, ratio 0.05, range 4, cap 3, cast/CD 1.5/20s, element fire, effect guard power 0.35 duration 4, phase 2, interrupt —; `tmb.bossskill.xich_viem_lang_vuong.ultimate` Liệt Hỏa Lang Nguyên — damage/circle, ratio 0.7, range 7, cap 3, cast/CD 2.7/36s, element fire, effect damage power 0 duration 6, phase 3, interrupt —.

**Rơi SOURCE:** Thắng vùng legacy: `thanh_thiet` ×2 cơ sở, `tinh_lang_bi` ×2 cơ sở, `tu_van_thao` ×2 cơ sở; rare `huyen_thiet`. `r24.enhance.crystal.1` D1–5: 2/3/4/6/8; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 60%; Q3 55/Q4 30/Q5 13/Q6 2; set 35%, pool R01. Blueprint 10% tại R01 (forge active, scale version, actual claim); chase material `yeu_dan` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `tinh_lang_bi` ×2 (100%); `yeu_dan` ×1 (35%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="boss-tmb-boss-bach_doc_chu_hau"></a>
### Bách Độc Chu Hậu — `tmb.boss.bach_doc_chu_hau`

**Yêu Vương · R01.9 · Hắc Phong Cốc / `hac_phong_coc`.** Lãnh địa candidate hac_phong_coc/c10; origin kỹ thuật [U Hồn](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-u_hon), không suy diễn danh tính/habitat thật từ origin. Phase 70%, 35%, theme không khai báo; counter element —, counter window —, break gauge —, max summons —; metadata source, gate nguyên trạng. Cooldown 120 sim ticks, hồi giữa lần thử 0.1%/tick theo source, giữ life/phase.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked (tính) | 315.900789 / 35.7174692 / 14.9957202 | 421.201052 / 43.5578892 / 17.0405911 | 589.681473 / 51.3983093 / 19.0854621 | 821.342052 / 60.9810449 / 21.6415507 | 1137.24284 / 71.8705173 / 24.7088571 |

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 CANDIDATE | 2406.86315 / 37.2937112 / 28.8823579 | 2695.68673 / 39.5313339 / 30.3264757 | 3032.64757 / 41.7689565 / 31.7705936 | 3417.74568 / 44.0065792 / 33.5035351 | 3850.98105 / 46.617139 / 35.2364766 |

**13 stat phụ và kháng CANDIDATE:** `move_speed`=0.9; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0.12; `effect_hit`=0.05; `effect_resistance`=0.18; `defense_penetration`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; nether 20%, kháng còn lại 0. Không lấy làm số runtime. **Chiêu Boss source:** `tmb.bossskill.bach_doc_chu_hau.active_01` Độc Châm Phún — poison/circle, ratio 1.1, range 7.5, cap 3, cast/CD 0.9/9s, element nether, effect poison power 0.06 duration 10, phase 1, interrupt —; `tmb.bossskill.bach_doc_chu_hau.active_02` Thiên Võng Phược Thân — mark/single_target, ratio 0.05, range 6, cap 3, cast/CD 1.8/16s, element nether, effect mark power 1.15 duration 6, phase 1, interrupt —; `tmb.bossskill.bach_doc_chu_hau.active_03` Độc Vụ Tràn Hang — poison/circle, ratio 0.55, range 7.5, cap 3, cast/CD 2/20s, element nether, effect poison power 0.06 duration 10, phase 2, interrupt —; `tmb.bossskill.bach_doc_chu_hau.ultimate` Vạn Độc Phun Triều — poison/circle, ratio 2.05, range 8, cap 3, cast/CD 2.8/39s, element nether, effect poison power 0.06 duration 10, phase 3, interrupt —.

**Rơi SOURCE:** Thắng vùng legacy: `tinh_lang_bi` ×2 cơ sở, `yeu_dan` ×2 cơ sở; rare `huyen_thiet`. `r24.enhance.crystal.1` D1–5: 2/3/4/6/8; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 100%; Q4 65/Q5 30/Q6 5; set 60%, pool R01. Blueprint 10% tại R01 (forge active, scale version, actual claim); chase material `yeu_dan` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `yeu_dan` ×3 (100%); `linh_tuy` ×1 (45%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="boss-tmb-boss-loi_nguc_tien_tuong"></a>
### Lôi Ngục Tiên Tướng — `tmb.boss.loi_nguc_tien_tuong`

**Thủ Lĩnh · R11.6 · Tiên Linh Sơn / `hunt_r11`.** Lãnh địa candidate hunt_r11/c10; origin kỹ thuật [Huyết Lang Đầu Đàn](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyet_lang_dau_dan), không suy diễn danh tính/habitat thật từ origin. Phase 72%, 36%, theme storm_lane; counter element water, counter window 1.55, break gauge 3, max summons —; metadata source, gate nguyên trạng. Cooldown 60 sim ticks, hồi giữa lần thử 0.2%/tick theo source, giữ life/phase.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked (tính) | 67947.4439 / 4888.86952 / 2907.78821 | 90596.5919 / 5962.036 / 3304.30479 | 126835.229 / 7035.20248 / 3700.82136 | 176663.354 / 8346.85041 / 4196.46708 | 244610.798 / 9837.35941 / 4791.24194 |

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 CANDIDATE | 131776.861 / 4586.18154 / 4118.0269 | 147590.084 / 4861.35243 / 4323.92825 | 166038.845 / 5136.52333 / 4529.82959 | 187123.143 / 5411.69422 / 4776.91121 | 210842.977 / 5732.72693 / 5023.99282 |

**13 stat phụ và kháng CANDIDATE:** `move_speed`=0.9; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0.12; `effect_hit`=0.05; `effect_resistance`=0.18; `defense_penetration`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; lightning 20%, kháng còn lại 0. Không lấy làm số runtime. **Chiêu Boss source:** `tmb.bossskill.loi_nguc_tien_tuong.immortal_1` Thiên Lôi Khai Ngục — damage/line, ratio 1.35, range 9, cap 3, cast/CD 1.4/9s, element lightning, effect damage power 0 duration 0, phase 1, interrupt —; `tmb.bossskill.loi_nguc_tien_tuong.immortal_2` Trấn Hồn Áp Mạch — mark/circle, ratio 0.42, range 7, cap 3, cast/CD 1.9/15s, element lightning, effect mark power 1.12 duration 2.5, phase 2, interrupt —; `tmb.bossskill.loi_nguc_tien_tuong.immortal_3` Tiên Đạo Tuyệt Thức — damage/circle, ratio 1.75, range 8, cap 3, cast/CD 2.5/28s, element lightning, effect damage power 0 duration 0, phase 3, interrupt —.

**Rơi SOURCE:** Actor origin không khớp material row của vùng; escort có roll theo species thực. `r24.enhance.crystal.2` D1–5: 4/5/6/8/10; `r24.enhance.ward.2`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R11. Blueprint 10% tại R11 (forge active, scale version, actual claim); chase material `linh_thu_cot_ngoc` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `linh_thu_cot_ngoc` ×1 (100%); `tmb.monster.material.r11.bone` ×1 (25%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="boss-tmb-boss-han_nguyet_ao_hau"></a>
### Hàn Nguyệt Ảo Hậu — `tmb.boss.han_nguyet_ao_hau`

**Đại Yêu · R15.7 · Tiên Tủy Hải / `hunt_r15`.** Lãnh địa candidate hunt_r15/c10; origin kỹ thuật [U Hồn](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-u_hon), không suy diễn danh tính/habitat thật từ origin. Phase 72%, 36%, theme mirage_moon; counter element fire, counter window 1.55, break gauge 3, max summons —; metadata source, gate nguyên trạng. Cooldown 120 sim ticks, hồi giữa lần thử 0.15%/tick theo source, giữ life/phase.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked (tính) | 356512.889 / 38816.3583 / 15669.9676 | 475350.519 / 47337.0223 / 17806.7813 | 665490.726 / 55857.6863 / 19943.5951 | 926933.512 / 66271.8312 / 22614.6123 | 1283446.4 / 78106.0867 / 25819.8329 |

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 CANDIDATE | 1901402.08 / 38629.5433 / 27665.9032 | 2129570.32 / 40947.3159 / 29049.1984 | 2395766.62 / 43265.0884 / 30432.4935 | 2699990.95 / 45582.861 / 32092.4477 | 3042243.32 / 48286.9291 / 33752.4019 |

**13 stat phụ và kháng CANDIDATE:** `move_speed`=0.9; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0.12; `effect_hit`=0.05; `effect_resistance`=0.18; `defense_penetration`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; ice 20%, kháng còn lại 0. Không lấy làm số runtime. **Chiêu Boss source:** `tmb.bossskill.han_nguyet_ao_hau.immortal_1` Thiên Lôi Khai Ngục — damage/line, ratio 1.35, range 9, cap 3, cast/CD 1.4/9s, element ice, effect damage power 0 duration 0, phase 1, interrupt —; `tmb.bossskill.han_nguyet_ao_hau.immortal_2` Hàn Nguyệt Kính Ảnh — mark/single_target, ratio 0.55, range 8, cap 3, cast/CD 1.9/15s, element ice, effect mark power 1.2 duration 2.5, phase 2, interrupt —; `tmb.bossskill.han_nguyet_ao_hau.immortal_3` Tiên Đạo Tuyệt Thức — damage/circle, ratio 1.75, range 8, cap 3, cast/CD 2.5/28s, element ice, effect damage power 0 duration 0, phase 3, interrupt —.

**Rơi SOURCE:** Actor origin không khớp material row của vùng; escort có roll theo species thực. `r24.enhance.crystal.3` D1–5: 4/5/6/8/10; `r24.enhance.ward.3`: 0/0/1/1/2. Gear 60%; Q3 55/Q4 30/Q5 13/Q6 2; set 35%, pool R15. Blueprint 10% tại R15 (forge active, scale version, actual claim); chase material `tmb.monster.material.r15.essence` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `tien_thu_chan_cot` ×2 (100%); `tmb.monster.material.r15.bone` ×1 (35%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="boss-tmb-boss-u_minh_co_tien"></a>
### U Minh Cổ Tiên — `tmb.boss.u_minh_co_tien`

**Yêu Vương · R20.10 · Tiên Đế Di Cung / `hunt_r20`.** Lãnh địa candidate hunt_r20/c10; origin kỹ thuật [Hắc Lang Vương](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lang_vuong), không suy diễn danh tính/habitat thật từ origin. Phase 72%, 36%, theme soul_link_poison; counter element lightning, counter window 1.55, break gauge 4, max summons —; metadata source, gate nguyên trạng. Cooldown 240 sim ticks, hồi giữa lần thử 0.1%/tick theo source, giữ life/phase.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked (tính) | 8406992.6 / 538687.129 / 349018.335 | 11209323.5 / 656935.523 / 396611.745 | 15693052.8 / 775183.917 / 444205.154 | 21858180.8 / 919709.732 / 503696.916 | 30265173.4 / 1083943.61 / 575087.03 |

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 CANDIDATE | 38988951.2 / 562459.846 / 403333.978 | 43667625.3 / 596207.437 / 423500.677 | 49126078.5 / 629955.027 / 443667.375 | 55364310.7 / 663702.618 / 467867.414 | 62382321.9 / 703074.807 / 492067.453 |

**13 stat phụ và kháng CANDIDATE:** `move_speed`=0.9; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0.12; `effect_hit`=0.05; `effect_resistance`=0.18; `defense_penetration`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; nether 20%, kháng còn lại 0. Không lấy làm số runtime. **Chiêu Boss source:** `tmb.bossskill.u_minh_co_tien.immortal_1` Thiên Lôi Khai Ngục — damage/line, ratio 1.35, range 9, cap 3, cast/CD 1.4/9s, element nether, effect damage power 0 duration 0, phase 1, interrupt —; `tmb.bossskill.u_minh_co_tien.immortal_2` Cổ Tiên Thực Mạch — poison/circle, ratio 0.7, range 7, cap 3, cast/CD 1.9/15s, element nether, effect poison power 0.025 duration 5, phase 2, interrupt —; `tmb.bossskill.u_minh_co_tien.immortal_3` Tiên Đạo Tuyệt Thức — damage/circle, ratio 1.75, range 8, cap 3, cast/CD 2.5/28s, element nether, effect damage power 0 duration 0, phase 3, interrupt —.

**Rơi SOURCE:** Actor origin không khớp material row của vùng; escort có roll theo species thực. `r24.enhance.crystal.4` D1–5: 5/6/7/9/11; `r24.enhance.ward.4`: 0/0/1/1/2. Gear 100%; Q4 65/Q5 30/Q6 5; set 60%, pool R20. Blueprint 10% tại R20 (forge active, scale version, actual claim); chase material `tmb.monster.material.r20.essence` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `dai_la_kim_cot` ×3 (100%); `tmb.monster.material.r20.essence` ×1 (45%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="boss-tmb-boss-cuu_tieu_kiep_long"></a>
### Cửu Tiêu Kiếp Long — `tmb.boss.cuu_tieu_kiep_long`

**Thủ Lĩnh · R30.10 · Sáng Thế Thiên Khuyết / `hunt_r30`.** Lãnh địa candidate hunt_r30/c10; origin kỹ thuật [Huyết Lang Đầu Đàn](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyet_lang_dau_dan), không suy diễn danh tính/habitat thật từ origin. Phase 70%, 35%, theme storm_law; counter element water, counter window 1.8, break gauge 4, max summons 4; metadata source, gate nguyên trạng. Cooldown 90 sim ticks, hồi giữa lần thử 0.2%/tick theo source, giữ life/phase.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked (tính) | 1244222950 / 85792658.5 / 48808931 | 1658963940 / 104625193 / 55464694.3 | 2322549510 / 123457728 / 62120457.6 | 3234979680 / 146475271 / 70440161.8 | 4479202630 / 172631569 / 80423806.7 |

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 CANDIDATE | 2413038450 / 80480918 / 69123497.4 | 2702603070 / 85309773 / 72579672.3 | 3040428450 / 90138628.1 / 76035847.1 | 3426514600 / 94967483.2 / 80183257 | 3860861530 / 100601147 / 84330666.8 |

**13 stat phụ và kháng CANDIDATE:** `move_speed`=0.9; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0.12; `effect_hit`=0.05; `effect_resistance`=0.18; `defense_penetration`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; lightning 20%, kháng còn lại 0. Không lấy làm số runtime. **Chiêu Boss source:** `tmb.bossskill.cuu_tieu_kiep_long.divine_1` Thiên Tôn Trảo Kích — damage/single_target, ratio 1.9, range 2.2, cap 1, cast/CD 0.3/2.4s, element lightning, effect damage power 0 duration 0, phase 1, interrupt false; `tmb.bossskill.cuu_tieu_kiep_long.divine_2` Thần Lôi Phân Dã — damage/line, ratio 1.5, range 9.5, cap 3, cast/CD 1.7/10s, element lightning, effect damage power 0 duration 0, phase 1, interrupt true; `tmb.bossskill.cuu_tieu_kiep_long.divine_3` Thiên Địa Áp Cảnh — mark/circle, ratio 0.75, range 8, cap 3, cast/CD 2/17s, element lightning, effect mark power 1.15 duration 3, phase 2, interrupt true; `tmb.bossskill.cuu_tieu_kiep_long.divine_4` Pháp Tắc Đoạn Mạch — poison/circle, ratio 0.65, range 8, cap 3, cast/CD 2.2/22s, element lightning, effect poison power 0.2 duration 6, phase 2, interrupt true; `tmb.bossskill.cuu_tieu_kiep_long.divine_5` Cửu Tiêu Diệt Thế — damage/circle, ratio 3.3, range 10, cap 3, cast/CD 3.5/42s, element lightning, effect damage power 0 duration 0, phase 3, interrupt true.

**Rơi SOURCE:** Actor origin không khớp material row của vùng; escort có roll theo species thực. `r24.enhance.crystal.5` D1–5: 7/8/9/11/13; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R30. Blueprint 10% tại R30 (forge active, scale version, actual claim); chase material `tmb.monster.material.r29.essence` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `tmb.monster.material.r29.bone` ×1 (100%); `tmb.monster.material.r29.essence` ×1 (25%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="boss-tmb-boss-bat_diet_huyet_ma_ton"></a>
### Bất Diệt Huyết Ma Tôn — `tmb.boss.bat_diet_huyet_ma_ton`

**Đại Yêu · R30.10 · Sáng Thế Thiên Khuyết / `hunt_r30`.** Lãnh địa candidate hunt_r30/c10; origin kỹ thuật [Hắc Lang Vương](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lang_vuong), không suy diễn danh tính/habitat thật từ origin. Phase 70%, 35%, theme blood_seal; counter element water, counter window 1.8, break gauge 4, max summons 4; metadata source, gate nguyên trạng. Cooldown 180 sim ticks, hồi giữa lần thử 0.15%/tick theo source, giữ life/phase.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked (tính) | 1409176750 / 89522774.1 / 60032375 | 1878902340 / 109174115 / 68218608 | 2630463270 / 128825455 / 76404840.9 | 3663859560 / 152843761 / 86637632.1 | 5073036310 / 180137289 / 98916981.5 |

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 CANDIDATE | 4574718740 / 89091919.8 / 63593617.6 | 5123684980 / 94437435 / 66773298.5 | 5764145610 / 99782950.1 / 69952979.4 | 6496100610 / 105128465 / 73768596.4 | 7319549980 / 111364900 / 77584213.5 |

**13 stat phụ và kháng CANDIDATE:** `move_speed`=0.9; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0.12; `effect_hit`=0.05; `effect_resistance`=0.18; `defense_penetration`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; fire 20%, kháng còn lại 0. Không lấy làm số runtime. **Chiêu Boss source:** `tmb.bossskill.bat_diet_huyet_ma_ton.divine_1` Thiên Tôn Trảo Kích — damage/single_target, ratio 1.9, range 2.2, cap 1, cast/CD 0.3/2.4s, element fire, effect damage power 0 duration 0, phase 1, interrupt false; `tmb.bossskill.bat_diet_huyet_ma_ton.divine_2` Thần Lôi Phân Dã — damage/line, ratio 1.5, range 9.5, cap 3, cast/CD 1.7/10s, element fire, effect damage power 0 duration 0, phase 1, interrupt true; `tmb.bossskill.bat_diet_huyet_ma_ton.divine_3` Thiên Địa Áp Cảnh — mark/circle, ratio 0.75, range 8, cap 3, cast/CD 2/17s, element fire, effect mark power 1.15 duration 3, phase 2, interrupt true; `tmb.bossskill.bat_diet_huyet_ma_ton.divine_4` Pháp Tắc Đoạn Mạch — heal/circle, ratio 0.65, range 8, cap 3, cast/CD 2.2/22s, element fire, effect heal power 0.18 duration 0, phase 2, interrupt true; `tmb.bossskill.bat_diet_huyet_ma_ton.divine_5` Cửu Tiêu Diệt Thế — damage/circle, ratio 3, range 10, cap 3, cast/CD 3.5/42s, element fire, effect damage power 0 duration 0, phase 3, interrupt true.

**Rơi SOURCE:** Actor origin không khớp material row của vùng; escort có roll theo species thực. `r24.enhance.crystal.5` D1–5: 7/8/9/11/13; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 60%; Q3 55/Q4 30/Q5 13/Q6 2; set 35%, pool R30. Blueprint 10% tại R30 (forge active, scale version, actual claim); chase material `tmb.monster.material.r29.essence` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `bat_diet_than_cot` ×2 (100%); `tmb.monster.material.r29.bone` ×1 (35%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="boss-tmb-boss-thai_so_phap_tac_de"></a>
### Thái Sơ Pháp Tắc Đế — `tmb.boss.thai_so_phap_tac_de`

**Yêu Vương · R30.10 · Sáng Thế Thiên Khuyết / `hunt_r30`.** Lãnh địa candidate hunt_r30/c10; origin kỹ thuật [U Hồn](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-u_hon), không suy diễn danh tính/habitat thật từ origin. Phase 70%, 35%, theme phap_tac; counter element metal, counter window 1.8, break gauge 4, max summons 4; metadata source, gate nguyên trạng. Cooldown 360 sim ticks, hồi giữa lần thử 0.1%/tick theo source, giữ life/phase.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked (tính) | 923741283 / 89522774.1 / 37585487 | 1231655040 / 109174115 / 42710780.6 | 1724317060 / 128825455 / 47836074.3 | 2401727340 / 152843761 / 54242691.4 | 3325468620 / 180137289 / 61930631.9 |

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 CANDIDATE | 7038028820 / 93473489.6 / 72391153.6 | 7882592280 / 99081899 / 76010711.3 | 8867916320 / 104690308 / 79630269 | 9994000930 / 110298718 / 83973738.2 | 11260846100 / 116841862 / 88317207.4 |

**13 stat phụ và kháng CANDIDATE:** `move_speed`=0.9; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0.12; `effect_hit`=0.05; `effect_resistance`=0.18; `defense_penetration`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0; metal 20%, kháng còn lại 0. Không lấy làm số runtime. **Chiêu Boss source:** `tmb.bossskill.thai_so_phap_tac_de.divine_1` Thiên Tôn Trảo Kích — damage/single_target, ratio 1.9, range 2.2, cap 1, cast/CD 0.3/2.4s, element metal, effect damage power 0 duration 0, phase 1, interrupt false; `tmb.bossskill.thai_so_phap_tac_de.divine_2` Thần Lôi Phân Dã — damage/line, ratio 1.5, range 9.5, cap 3, cast/CD 1.7/10s, element water, effect damage power 0 duration 0, phase 1, interrupt true; `tmb.bossskill.thai_so_phap_tac_de.divine_3` Thiên Địa Áp Cảnh — mark/circle, ratio 0.75, range 8, cap 3, cast/CD 2/17s, element nether, effect mark power 1.15 duration 3, phase 2, interrupt true; `tmb.bossskill.thai_so_phap_tac_de.divine_4` Pháp Tắc Đoạn Mạch — cleanse/circle, ratio 0.65, range 8, cap 3, cast/CD 2.2/22s, element metal, effect cleanse power 0.2 duration 6, phase 2, interrupt true; `tmb.bossskill.thai_so_phap_tac_de.divine_5` Thái Sơ Luật Lệnh — damage/circle, ratio 3.3, range 10, cap 3, cast/CD 3.5/42s, element water, effect damage power 0 duration 0, phase 3, interrupt true.

**Rơi SOURCE:** Actor origin không khớp material row của vùng; escort có roll theo species thực. `r24.enhance.crystal.5` D1–5: 7/8/9/11/13; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 100%; Q4 65/Q5 30/Q6 5; set 60%, pool R30. Blueprint 10% tại R30 (forge active, scale version, actual claim); chase material `tmb.monster.material.r29.essence` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `hon_don_tuy_hoa` ×3 (100%); `tmb.monster.material.r29.essence` ×1 (45%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

## Kết quả độ phủ

25/25 encounter leader, 25/25 bảng 5 hàng trùng candidate; 9/9 Boss exact ID, 45 hàng candidate và 45 hàng tính từ source ranked. 12 leader không có trường signature trong row hiện hành: `hunt_r05/c10/leader/ho_yeu_mi_su`, `hunt_r06/c10/leader/phu_van_thach_linh`, `hunt_r09/c10/leader/kim_vu_ung`, `hunt_r13/c10/leader/hac_vu_yeu_tuong`, `hunt_r16/c10/leader/hac_phong_cung_ky`, `hunt_r17/c10/leader/bich_lan_yeu_co`, `hunt_r18/c10/leader/huyen_uyen_ma_quan`, `hunt_r21/c10/leader/van_kiem_co_ve`, `hunt_r24/c10/leader/hon_don_hung_thu`, `hunt_r26/c10/leader/hu_khong_yeu_lien`, `hunt_r27/c10/leader/thai_co_co_hoang`, `hunt_r29/c10/leader/hon_don_yeu_thanh`; giữ HOLD, dùng exact candidate ref để tra cứu, không kết luận quái không có chiêu. Tất cả origin nằm trong 60 anchor (mapping kỹ thuật). Không cân bằng lại, không chạy game/QA, không sửa runtime hoặc source, không đổi Boss/EXP/ECONOMY/Save. Không tự hợp thức hóa các proposal material/gear/AI/asset.