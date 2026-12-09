# PVE09 — TRA NGƯỢC NGUỒN RƠI, TRANG BỊ VÀ CÔNG DỤNG VẬT PHẨM

09/12/2026 · evidence pin `cbd91716cf7d96044dfd4cd981c144895407da00` · **READ-ONLY REFERENCE / IMPLEMENTATION_NOT_GRANTED**

[60 loài và Atlas](TMB_PVE_MONSTER_ENCYCLOPEDIA.md) · [25 Thủ Lĩnh và 9 Boss](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md) · [Hồ sơ PvE chính](TMB_PVE_FARMING_RESEARCH.md).

E03=A, 62/62 owner selections, Boss/EXP/Core/+25 LOCK, ECONOMY FREEZE, ONE GAME, TOOLING FREEZE. Không đối chiếu Skill Studio. Đây là chỉ mục tra ngược cấu trúc, không phải catalogue mới. SOURCE = route đã khai báo, chưa chứng minh earned/visual; CANDIDATE = lịch sử thiết kế, không cấp drop; rare-right chỉ là điều kiện bản vẽ/rèn hiếm. Không nhầm essence nguyên liệu với D13 XP Tinh Nguyên. Không dùng giá bán giả định, không tự grant, không thay đổi rate hoặc công thức.

**Cách đọc:** mỗi vật phẩm có nguồn HP0/finite hiện hành (nếu có), liên kết candidate/rare-right tách biệt, và ví dụ BOM exact ID × số lượng. Đếm bản ghi công thức có material key, không đếm bản ghi owned/đủ điều kiện hay sản lượng. Dùng record nguồn để tra toàn bộ công thức và gate. Các loại công dụng được kiểm tra: 510 gear thường, 2800 bộ, 99 nâng lò, 275 Pháp bảo (gồm research/refinement), 340 Phù (disabled riêng), 303 Chân Văn, 29 manifest cửa Luyện Thể, 2 recipe đan gốc. Đây không phải kiểm kê toàn bộ mọi consumer (ví dụ mọi công thức đan V2, công pháp, facility khác); thiếu match ghi UNKNOWN/HOLD, không bịa công dụng. Không chỉnh sửa nguồn.

## Nguồn exact

| Path | Blob |
|---|---|
| [godot/src/simulation/combat/hunting_map_v2.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/src/simulation/combat/hunting_map_v2.gd) | `8207e7a970f815c322415cc6e08e50bb54439e8d` |
| [godot/src/simulation/combat/pve_per_kill_reward_v1.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/src/simulation/combat/pve_per_kill_reward_v1.gd) | `f70f8d8d25a8e3486a0284a122e865a6d5528a0c` |
| [docs/design/D16_PVE_LOOT_XP_CANDIDATE.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/docs/design/D16_PVE_LOOT_XP_CANDIDATE.json) | `c153789568e62d4bfde0752421e82eb4e52442ff` |
| [docs/design/D16_LOCAL_LEADER_ENCOUNTERS_CANDIDATE.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/docs/design/D16_LOCAL_LEADER_ENCOUNTERS_CANDIDATE.json) | `88e9aeb7cbf876f34b8d855d219d97b2138f7ed5` |
| [godot/data/equipment/r24_rare_routes.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/data/equipment/r24_rare_routes.json) | `ba3e050b4cb95be70b250aa086aef74fbeb3f1d4` |
| [godot/data/equipment/r24_earned_gear.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/data/equipment/r24_earned_gear.json) | `56148d608a228c5f84cfeea75d07a7a691d9872e` |
| [godot/data/equipment/r24_earned_sets.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/data/equipment/r24_earned_sets.json) | `ea9a976f2392e4b36c4758ae557963f18ed78eee` |
| [godot/data/equipment/r24_artifacts.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/data/equipment/r24_artifacts.json) | `38cde46caf21534c339dd23f33451f6d0ab29981` |
| [godot/data/equipment/r24_talismans.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/data/equipment/r24_talismans.json) | `d5375f8c7397460cbadcf5fcfa2bcd6ccdb3ffd2` |
| [godot/data/equipment/r24_chanvan.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/data/equipment/r24_chanvan.json) | `9f93c821ed6ba43d46b9435219c1cfef5099016b` |
| [godot/src/simulation/resource/resource_registry.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/src/simulation/resource/resource_registry.gd) | `184190572853b2cff382845503ba6fbdd10b4cd0` |
| [docs/design/D16_R24_ECONOMY_FINAL_LOCK_20261203.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/docs/design/D16_R24_ECONOMY_FINAL_LOCK_20261203.json) | `1d4e2a58a2d4a80022a828fa04cdf97c6b735c5f` |
| [godot/src/simulation/building/alchemy_recipe_registry.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/src/simulation/building/alchemy_recipe_registry.gd) | `aaaa123c79582d5ca44c78f51e648a2a1e7900ef` |
| [EQ08](../equipment/R24_EQ08_LOOT_AND_CROSS_SYSTEM_INTEGRATION_20261204.md) | `5890b3ce059754bbc1dd99c55d9f233264085d03` |
| [R24EarnedGear loot](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/src/simulation/equipment/r24_earned_gear.gd#L2240) | `5ec839846ed1c2bf327dde69eb2e92636cea6abe` |
| [R24EnhancementV2](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/src/simulation/equipment/r24_enhancement_v2.gd) | `97f440f83fef1e6dd33525d275b5e28a2d2f5c3f` |

## Quy tắc rơi trang bị EQ08

| Tier thật của actor | Gear cơ sở | Q1/Q2/Q3/Q4/Q5/Q6 có gear | Thử bộ (có gear) |
|---|---:|---|---:|
| Quái thường | 0.5% | 85/15/0/0/0/0 | 0% |
| Tinh anh | 5% | 35/40/20/5/0/0 | 5% |
| Thủ Lĩnh / Boss generic | 25% | 0/45/40/13/2/0 | 15% |
| Đại Yêu | 60% | 0/0/55/30/13/2 | 35% |
| Yêu Vương | 100% | 0/0/0/65/30/5 | 60% |

10 slot đều có cơ hội như nhau; sau đó chọn template hợp lệ của realm actor, không theo realm hunter. 510 template thường = 30×17 (8 vũ khí,9 slot khác); 2.800 set pieces /24 dòng, chỉ 6 slot có set. Nếu chọn set mà slot không có pool, fallback thường cùng receipt. Không có trang bị độc quyền theo loài nếu source không quy định. Normal+elite chung cap6/region/sim hour,24/sect/sim hour, boss separate. Mỗi mob hợp lệ tối đa một gear +0, không tự tạo XP cường hóa. 100% gear không đồng nghĩa 100% Q6. Không loot triệu hoán/despawn/finite retreat; continuous HP0 đã quyết toán vẫn có quyền. Bản vẽ, Chân Văn, Pháp bảo và Phù là cơ chế sở hữu/chế tạo/khắc/phí/gate riêng, không mặc định rơi thành phẩm. Tất cả LOCK giữ nguyên.

**Vật liệu legacy:** D1–5 yield 1/1.35/1.8/2.5/3.5, rare 0%/3%/8%/16%/26%, round(base×yield), min1 sau win. HP0 R1 là bảng khác; không cộng hai lần. R24 finite per actor row, không thêm multiplier theo D. R2 empty ordinary material rows cố ý; Huyền Thiết/Linh Tủy từ mỏ/NPC/R1 nguồn hợp lệ, 35%/5% đề xuất đã rút. R30 ordinary từ R29, gear R29; không tạo vật liệu R30 mới. Thủ Lĩnh/Boss có vật liệu khớp species trong roster thật nếu bảng vùng có; không tự sử dụng guaranteed material của D16 candidate. Cường hóa supply từ một thắng Boss hợp lệ theo realm map, crystal band 1–6/7–12/13–18/19–24/25–30, base2/3/4/6/8 + (tier−1)+floor((realm−tierStart)/3), ward0/0/1/1/2. Rare-right blueprint local6%, named10% với actual claim/forge active/exact route và quyền chưa có, không phải material chance.

## Chỉ mục theo vật phẩm

| ID (tra exact) | Tên/nhãn | Trạng thái nguồn PvE | Nhóm công dụng |
|---|---|---|---|
| [bat_diet_than_cot](#mat-bat_diet_than_cot) | Bất Diệt Thần Cốt | CANDIDATE/RARE ROUTE, chưa có rơi trực tiếp trong phạm vi | Manifest cửa Luyện Thể |
| [dai_la_kim_cot](#mat-dai_la_kim_cot) | Đại La Kim Cốt | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Manifest cửa Luyện Thể; Rare-right / rèn hiếm |
| [hon_don_tuy_hoa](#mat-hon_don_tuy_hoa) | Hỗn Độn Tủy Hoa | CANDIDATE/RARE ROUTE, chưa có rơi trực tiếp trong phạm vi | Manifest cửa Luyện Thể |
| [huyen_thiet](#mat-huyen_thiet) | Huyền Thiết | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [huyet_thu_tinh_huyet](#mat-huyet_thu_tinh_huyet) | Huyết Thú Tinh Huyết | CANDIDATE/RARE ROUTE, chưa có rơi trực tiếp trong phạm vi | Manifest cửa Luyện Thể |
| [linh_moc](#mat-linh_moc) | Linh Mộc | SOURCE | Rèn thường; Rèn bộ; Nâng Lò Rèn; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn |
| [linh_thu_cot_ngoc](#mat-linh_thu_cot_ngoc) | Linh Thú Cốt Ngọc | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Manifest cửa Luyện Thể; Rare-right / rèn hiếm |
| [linh_tuy](#mat-linh_tuy) | Linh Tủy | SOURCE | Manifest cửa Luyện Thể |
| [r24.enhance.crystal.1](#mat-r24-enhance-crystal-1) | Phàm Giai Huyền Tinh | SOURCE | Cường hóa +25 |
| [r24.enhance.crystal.2](#mat-r24-enhance-crystal-2) | Linh Giai Huyền Tinh | SOURCE | Cường hóa +25 |
| [r24.enhance.crystal.3](#mat-r24-enhance-crystal-3) | Huyền Giai Huyền Tinh | SOURCE | Cường hóa +25 |
| [r24.enhance.crystal.4](#mat-r24-enhance-crystal-4) | Thiên Giai Huyền Tinh | SOURCE | Cường hóa +25 |
| [r24.enhance.crystal.5](#mat-r24-enhance-crystal-5) | Thần Giai Huyền Tinh | SOURCE | Cường hóa +25 |
| [r24.enhance.ward.1](#mat-r24-enhance-ward-1) | Phàm Giai Hộ Luyện Phù | SOURCE | Bảo hộ cường hóa +25 |
| [r24.enhance.ward.2](#mat-r24-enhance-ward-2) | Linh Giai Hộ Luyện Phù | SOURCE | Bảo hộ cường hóa +25 |
| [r24.enhance.ward.3](#mat-r24-enhance-ward-3) | Huyền Giai Hộ Luyện Phù | SOURCE | Bảo hộ cường hóa +25 |
| [r24.enhance.ward.4](#mat-r24-enhance-ward-4) | Thiên Giai Hộ Luyện Phù | SOURCE | Bảo hộ cường hóa +25 |
| [r24.enhance.ward.5](#mat-r24-enhance-ward-5) | Thần Giai Hộ Luyện Phù | SOURCE | Bảo hộ cường hóa +25 |
| [than_thu_cot](#mat-than_thu_cot) | Thần Thú Cốt | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn; Manifest cửa Luyện Thể |
| [thanh_linh_thao](#mat-thanh_linh_thao) | Thanh Linh Thảo | SOURCE | Luyện đan gốc; Manifest cửa Luyện Thể |
| [thanh_thiet](#mat-thanh_thiet) | Thanh Thiết | SOURCE | Rèn thường; Rèn bộ; Nâng Lò Rèn; Chế Phù; Nghiên cứu Phù |
| [tien_thu_chan_cot](#mat-tien_thu_chan_cot) | Tiên Thú Chân Cốt | CANDIDATE/RARE ROUTE, chưa có rơi trực tiếp trong phạm vi | Manifest cửa Luyện Thể |
| [tinh_lang_bi](#mat-tinh_lang_bi) | Tinh Lang Bì | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Manifest cửa Luyện Thể |
| [tmb.monster.material.r03.bone](#mat-tmb-monster-material-r03-bone) | Yêu Cốt · Bích Thủy Đàm | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r03.essence](#mat-tmb-monster-material-r03-essence) | Tinh Hoa · Bích Thủy Đàm | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r04.bone](#mat-tmb-monster-material-r04-bone) | Yêu Cốt · Hắc Thạch Cổ Động | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r04.essence](#mat-tmb-monster-material-r04-essence) | Tinh Hoa · Hắc Thạch Cổ Động | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r05.bone](#mat-tmb-monster-material-r05-bone) | Yêu Cốt · Xích Diễm Cốc | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r05.essence](#mat-tmb-monster-material-r05-essence) | Tinh Hoa · Xích Diễm Cốc | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r06.bone](#mat-tmb-monster-material-r06-bone) | Yêu Cốt · U Minh Hoang Nguyên | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r06.essence](#mat-tmb-monster-material-r06-essence) | Tinh Hoa · U Minh Hoang Nguyên | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r07.bone](#mat-tmb-monster-material-r07-bone) | Yêu Cốt · Huyết Linh Uyên | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r07.essence](#mat-tmb-monster-material-r07-essence) | Tinh Hoa · Huyết Linh Uyên | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r08.bone](#mat-tmb-monster-material-r08-bone) | Yêu Cốt · Hư Phong Vực | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r08.essence](#mat-tmb-monster-material-r08-essence) | Tinh Hoa · Hư Phong Vực | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r09.bone](#mat-tmb-monster-material-r09-bone) | Yêu Cốt · Vạn Yêu Thành | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r09.essence](#mat-tmb-monster-material-r09-essence) | Tinh Hoa · Vạn Yêu Thành | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r10.bone](#mat-tmb-monster-material-r10-bone) | Yêu Cốt · Thiên Kiếp Hoang Địa | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r10.essence](#mat-tmb-monster-material-r10-essence) | Tinh Hoa · Thiên Kiếp Hoang Địa | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r11.bone](#mat-tmb-monster-material-r11-bone) | Yêu Cốt · Tiên Linh Sơn | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r12.bone](#mat-tmb-monster-material-r12-bone) | Yêu Cốt · Địa Tiên Cổ Điện | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r12.essence](#mat-tmb-monster-material-r12-essence) | Tinh Hoa · Địa Tiên Cổ Điện | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r13.bone](#mat-tmb-monster-material-r13-bone) | Yêu Cốt · Thiên Vũ Đài | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r13.essence](#mat-tmb-monster-material-r13-essence) | Tinh Hoa · Thiên Vũ Đài | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r14.bone](#mat-tmb-monster-material-r14-bone) | Yêu Cốt · Huyền Băng Thiên Hồ | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r14.essence](#mat-tmb-monster-material-r14-essence) | Tinh Hoa · Huyền Băng Thiên Hồ | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r15.bone](#mat-tmb-monster-material-r15-bone) | Yêu Cốt · Tiên Tủy Hải | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r15.essence](#mat-tmb-monster-material-r15-essence) | Tinh Hoa · Tiên Tủy Hải | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r16.bone](#mat-tmb-monster-material-r16-bone) | Yêu Cốt · Kim Tiên Cấm Địa | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r16.essence](#mat-tmb-monster-material-r16-essence) | Tinh Hoa · Kim Tiên Cấm Địa | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r17.bone](#mat-tmb-monster-material-r17-bone) | Yêu Cốt · Thái Ất Lôi Trì | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r17.essence](#mat-tmb-monster-material-r17-essence) | Tinh Hoa · Thái Ất Lôi Trì | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r18.bone](#mat-tmb-monster-material-r18-bone) | Yêu Cốt · Đại La Cốt Hải | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r19.bone](#mat-tmb-monster-material-r19-bone) | Yêu Cốt · Vạn Tiên Chiến Trường | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r19.essence](#mat-tmb-monster-material-r19-essence) | Tinh Hoa · Vạn Tiên Chiến Trường | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r20.bone](#mat-tmb-monster-material-r20-bone) | Yêu Cốt · Tiên Đế Di Cung | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r20.essence](#mat-tmb-monster-material-r20-essence) | Tinh Hoa · Tiên Đế Di Cung | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r21.essence](#mat-tmb-monster-material-r21-essence) | Tinh Hoa · Thần Mạch Sơn | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r22.bone](#mat-tmb-monster-material-r22-bone) | Yêu Cốt · Chân Thần Cổ Thành | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r22.essence](#mat-tmb-monster-material-r22-essence) | Tinh Hoa · Chân Thần Cổ Thành | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r23.bone](#mat-tmb-monster-material-r23-bone) | Yêu Cốt · Tinh Hà Thần Vực | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r23.essence](#mat-tmb-monster-material-r23-essence) | Tinh Hoa · Tinh Hà Thần Vực | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r24.bone](#mat-tmb-monster-material-r24-bone) | Yêu Cốt · Thiên Quân Cấm Uyên | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r24.essence](#mat-tmb-monster-material-r24-essence) | Tinh Hoa · Thiên Quân Cấm Uyên | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r25.bone](#mat-tmb-monster-material-r25-bone) | Yêu Cốt · Thần Vương Chiến Địa | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r25.essence](#mat-tmb-monster-material-r25-essence) | Tinh Hoa · Thần Vương Chiến Địa | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r26.bone](#mat-tmb-monster-material-r26-bone) | Yêu Cốt · Hỗn Nguyên Thần Hải | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r26.essence](#mat-tmb-monster-material-r26-essence) | Tinh Hoa · Hỗn Nguyên Thần Hải | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r27.bone](#mat-tmb-monster-material-r27-bone) | Yêu Cốt · Thần Đế Cổ Mộ | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r27.essence](#mat-tmb-monster-material-r27-essence) | Tinh Hoa · Thần Đế Cổ Mộ | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r28.bone](#mat-tmb-monster-material-r28-bone) | Yêu Cốt · Vô Tướng Thần Vực | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r28.essence](#mat-tmb-monster-material-r28-essence) | Tinh Hoa · Vô Tướng Thần Vực | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tmb.monster.material.r29.bone](#mat-tmb-monster-material-r29-bone) | Yêu Cốt · Hỗn Độn Biên Hoang | SOURCE | Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn |
| [tmb.monster.material.r29.essence](#mat-tmb-monster-material-r29-essence) | Tinh Hoa · Hỗn Độn Biên Hoang | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm |
| [tu_van_thao](#mat-tu_van_thao) | Tử Vân Thảo | SOURCE | Manifest cửa Luyện Thể |
| [yeu_dan](#mat-yeu_dan) | Yêu Đan | SOURCE | Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Rare-right / rèn hiếm |

## Hồ sơ công dụng

<a id="mat-bat_diet_than_cot"></a>
### Bất Diệt Thần Cốt — `bat_diet_than_cot`

**Nguồn SOURCE:** Không xác nhận nguồn rơi trong phạm vi; có thể có nguồn mua/sản xuất/khác, không coi là lỗi. **Candidate / điều kiện rare-right (không cấp quyền):** [cuu_u_huyet_hat](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cuu_u_huyet_hat) D16 candidate: 5% ×1; [tmb.boss.bat_diet_huyet_ma_ton](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-bat_diet_huyet_ma_ton) D16 candidate: 100% ×2.

**Công dụng:** Manifest cửa Luyện Thể (4 bản ghi): `R26→R27` Phụ liệu ×3 [kiểm tra gate/consumer]; `R27→R28` Phụ liệu ×5 [kiểm tra gate/consumer]. 

<a id="mat-dai_la_kim_cot"></a>
### Đại La Kim Cốt — `dai_la_kim_cot`

**Nguồn SOURCE:** Đại La Cốt Hải (`hunt_r18`) / [huyen_uyen_ma_quan](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyen_uyen_ma_quan) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R18 [hunt_r18/c10/leader/huyen_uyen_ma_quan](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r18-c10-leader-huyen_uyen_ma_quan) — điều kiện rare route, không phải drop; [huyen_uyen_ma_quan](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyen_uyen_ma_quan) D16 candidate: 15% ×1; [tmb.boss.u_minh_co_tien](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-u_minh_co_tien) D16 candidate: 100% ×3; [hunt_r18/c10/leader/huyen_uyen_ma_quan](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r18-c10-leader-huyen_uyen_ma_quan) D16 candidate: 15% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r18.pendant` Đại La Kim Tiên Ngọc Bội ×2; `design.gear.r18.ring` Đại La Kim Tiên Linh Giới ×2 · Nghiên cứu Pháp bảo (10 bản ghi): `design.phapbao.02.r18` Huyền Thiết Hộ Tâm Kính ×5; `design.phapbao.03.r18` Thanh Mộc Linh Bình ×21 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r18` Thanh Mộc Linh Bình ×8; `design.phapbao.05.r18` Phong Vũ Phiến ×8 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r18/level1` Thanh Mộc Linh Bình ×4; `design.phapbao.03.r18/level2` Thanh Mộc Linh Bình ×6 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r18` Hỏa Vân Ngọc ×2; `design.phu.02.r18` Hộ Thân Phù ×2 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r18` Hỏa Vân Ngọc ×9; `design.phu.02.r18` Hộ Thân Phù ×9 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r18` Thanh Linh ×4; `design.chanvan.11.r18` Thực Cốt ×4 · Manifest cửa Luyện Thể (3 bản ghi): `R18→R19` Phụ liệu ×4 [kiểm tra gate/consumer]; `R19→R20` Phụ liệu ×6 [kiểm tra gate/consumer] · Rare-right / rèn hiếm (1 bản ghi): `R18` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-hon_don_tuy_hoa"></a>
### Hỗn Độn Tủy Hoa — `hon_don_tuy_hoa`

**Nguồn SOURCE:** Không xác nhận nguồn rơi trong phạm vi; có thể có nguồn mua/sản xuất/khác, không coi là lỗi. **Candidate / điều kiện rare-right (không cấp quyền):** [tmb.boss.thai_so_phap_tac_de](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-thai_so_phap_tac_de) D16 candidate: 100% ×3.

**Công dụng:** Manifest cửa Luyện Thể (4 bản ghi): `R26→R27` Chủ liệu ×12 [kiểm tra gate/consumer]; `R27→R28` Chủ liệu ×18 [kiểm tra gate/consumer]. 

<a id="mat-huyen_thiet"></a>
### Huyền Thiết — `huyen_thiet`

**Nguồn SOURCE:** Bạch Thạch Khê (`bach_thach_khe`) finite rare theo D1–5; Hắc Phong Cốc (`hac_phong_coc`) finite rare theo D1–5. 

**Công dụng:** Rèn thường (285 bản ghi): `design.gear.r02.weapon` Luyện Khí Kiếm ×3; `design.gear.r02.head` Luyện Khí Đạo Quan ×1 · Rèn bộ (1444 bản ghi): `design.set.01.r02.head` Sát Tinh Quan ×2; `design.set.01.r02.bracers` Trảm Tinh Uyển ×3 · Chế Pháp bảo (54 bản ghi): `design.phapbao.02.r02` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.02.r03` Huyền Thiết Hộ Tâm Kính ×16 · Nghiên cứu Pháp bảo (54 bản ghi): `design.phapbao.02.r02` Huyền Thiết Hộ Tâm Kính ×32; `design.phapbao.02.r03` Huyền Thiết Hộ Tâm Kính ×32 · Tinh luyện Pháp bảo (270 bản ghi): `design.phapbao.02.r02/level1` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.02.r02/level2` Huyền Thiết Hộ Tâm Kính ×12 · Khắc Chân Văn (149 bản ghi): `design.chanvan.02.r03` Hộ Tâm ×8; `design.chanvan.02.r04` Hộ Tâm ×8. 

<a id="mat-huyet_thu_tinh_huyet"></a>
### Huyết Thú Tinh Huyết — `huyet_thu_tinh_huyet`

**Nguồn SOURCE:** Không xác nhận nguồn rơi trong phạm vi; có thể có nguồn mua/sản xuất/khác, không coi là lỗi. **Candidate / điều kiện rare-right (không cấp quyền):** [anh_duc_ma_sat](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-anh_duc_ma_sat) D16 candidate: 5% ×1; [hunt_r07/c10/leader/anh_duc_ma_sat](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r07-c10-leader-anh_duc_ma_sat) D16 candidate: 5% ×1.

**Công dụng:** Manifest cửa Luyện Thể (4 bản ghi): `R07→R08` Phụ liệu ×3 [kiểm tra gate/consumer]; `R08→R09` Phụ liệu ×4 [kiểm tra gate/consumer]. 

<a id="mat-linh_moc"></a>
### Linh Mộc — `linh_moc`

**Nguồn SOURCE:** [truc_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-truc_thu) HP0 tại Thanh Trúc Lâm L1: 25% ×1; Thanh Trúc Lâm (`thanh_truc_lam`) finite victory: ×3 cơ sở × yield D1–5. **Candidate / điều kiện rare-right (không cấp quyền):** [truc_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-truc_thu) D16 candidate: 25% ×1.

**Công dụng:** Rèn thường (389 bản ghi): `design.gear.r01.weapon` Thanh Thiết Kiếm ×1; `design.gear.r01.head` Phàm Nhân Đạo Quan ×1 · Rèn bộ (1910 bản ghi): `design.set.01.r01.head` Sát Tinh Quan ×1; `design.set.01.r01.cloak` Phi Tinh Phi Phong ×2 · Nâng Lò Rèn (99 bản ghi): `forge_level_1` Lv 1 ×10; `forge_level_2` Lv 2 ×11 · Chế Pháp bảo (210 bản ghi): `design.phapbao.03.r02` Thanh Mộc Linh Bình ×4; `design.phapbao.03.r03` Thanh Mộc Linh Bình ×4 · Nghiên cứu Pháp bảo (210 bản ghi): `design.phapbao.03.r02` Thanh Mộc Linh Bình ×8; `design.phapbao.03.r03` Thanh Mộc Linh Bình ×8 · Tinh luyện Pháp bảo (1050 bản ghi): `design.phapbao.03.r02/level1` Thanh Mộc Linh Bình ×2; `design.phapbao.03.r02/level2` Thanh Mộc Linh Bình ×3 · Chế Phù (340 bản ghi, 26 HOLD): `design.phu.01.r01` Hỏa Vân Ngọc ×1; `design.phu.01.r02` Hỏa Vân Ngọc ×1 · Nghiên cứu Phù (340 bản ghi, 26 HOLD): `design.phu.01.r01` Hỏa Vân Ngọc ×2; `design.phu.01.r02` Hỏa Vân Ngọc ×2 · Khắc Chân Văn (162 bản ghi): `design.chanvan.03.r05` Hồi Sinh Văn ×2; `design.chanvan.03.r06` Hồi Sinh Văn ×2. 

<a id="mat-linh_thu_cot_ngoc"></a>
### Linh Thú Cốt Ngọc — `linh_thu_cot_ngoc`

**Nguồn SOURCE:** Tiên Linh Sơn (`hunt_r11`) / [u_minh_mieu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-u_minh_mieu) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R11 [tmb.boss.loi_nguc_tien_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-loi_nguc_tien_tuong) — điều kiện rare route, không phải drop; [u_minh_mieu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-u_minh_mieu) D16 candidate: 15% ×1; [huyen_vu_tran_hai](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyen_vu_tran_hai) D16 candidate: 22.5% ×1; [tmb.boss.loi_nguc_tien_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-loi_nguc_tien_tuong) D16 candidate: 100% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r11.pendant` Nhân Tiên Ngọc Bội ×2; `design.gear.r11.ring` Nhân Tiên Linh Giới ×2 · Nghiên cứu Pháp bảo (10 bản ghi): `design.phapbao.02.r11` Huyền Thiết Hộ Tâm Kính ×4; `design.phapbao.03.r11` Thanh Mộc Linh Bình ×20 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r11` Thanh Mộc Linh Bình ×8; `design.phapbao.05.r11` Phong Vũ Phiến ×8 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r11/level1` Thanh Mộc Linh Bình ×4; `design.phapbao.03.r11/level2` Thanh Mộc Linh Bình ×6 · Chế Phù (12 bản ghi): `design.phu.01.r11` Hỏa Vân Ngọc ×2; `design.phu.02.r11` Hộ Thân Phù ×2 · Nghiên cứu Phù (12 bản ghi): `design.phu.01.r11` Hỏa Vân Ngọc ×8; `design.phu.02.r11` Hộ Thân Phù ×8 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r11` Thanh Linh ×4; `design.chanvan.11.r11` Thực Cốt ×4 · Manifest cửa Luyện Thể (4 bản ghi): `R11→R12` Phụ liệu ×3 [kiểm tra gate/consumer]; `R12→R13` Phụ liệu ×4 [kiểm tra gate/consumer] · Rare-right / rèn hiếm (1 bản ghi): `R11` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-linh_tuy"></a>
### Linh Tủy — `linh_tuy`

**Nguồn SOURCE:** Thanh Trúc Lâm (`thanh_truc_lam`) finite rare theo D1–5; thêm Linh Tủy mỗi 4 thắng hợp lệ. **Candidate / điều kiện rare-right (không cấp quyền):** [u_hon](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-u_hon) D16 candidate: 10% ×1; [tmb.boss.bach_doc_chu_hau](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-bach_doc_chu_hau) D16 candidate: 45% ×1.

**Công dụng:** Manifest cửa Luyện Thể (3 bản ghi): `R04→R05` Phụ liệu ×1 [kiểm tra gate/consumer]; `R05→R06` Phụ liệu ×2 [kiểm tra gate/consumer]. 

<a id="mat-r24-enhance-crystal-1"></a>
### Phàm Giai Huyền Tinh — `r24.enhance.crystal.1`

**Nguồn SOURCE:** Boss finite thắng ở map R1–6, D1–5. 

**Công dụng:** Cường hóa +25 (1 bản ghi): `R24EnhancementV2` Tầng 1 [paid / XP 100]. 

<a id="mat-r24-enhance-crystal-2"></a>
### Linh Giai Huyền Tinh — `r24.enhance.crystal.2`

**Nguồn SOURCE:** Boss finite thắng ở map R7–12, D1–5. 

**Công dụng:** Cường hóa +25 (1 bản ghi): `R24EnhancementV2` Tầng 2 [paid / XP 200]. 

<a id="mat-r24-enhance-crystal-3"></a>
### Huyền Giai Huyền Tinh — `r24.enhance.crystal.3`

**Nguồn SOURCE:** Boss finite thắng ở map R13–18, D1–5. 

**Công dụng:** Cường hóa +25 (1 bản ghi): `R24EnhancementV2` Tầng 3 [paid / XP 600]. 

<a id="mat-r24-enhance-crystal-4"></a>
### Thiên Giai Huyền Tinh — `r24.enhance.crystal.4`

**Nguồn SOURCE:** Boss finite thắng ở map R19–24, D1–5. 

**Công dụng:** Cường hóa +25 (1 bản ghi): `R24EnhancementV2` Tầng 4 [paid / XP 2100]. 

<a id="mat-r24-enhance-crystal-5"></a>
### Thần Giai Huyền Tinh — `r24.enhance.crystal.5`

**Nguồn SOURCE:** Boss finite thắng ở map R25–30, D1–5. 

**Công dụng:** Cường hóa +25 (1 bản ghi): `R24EnhancementV2` Tầng 5 [paid / XP 9500]. 

<a id="mat-r24-enhance-ward-1"></a>
### Phàm Giai Hộ Luyện Phù — `r24.enhance.ward.1`

**Nguồn SOURCE:** Boss finite thắng ở map R1–6, D3–5. 

**Công dụng:** Bảo hộ cường hóa +25 (1 bản ghi): `R24EnhancementV2` Tầng 1 [paid eligible ward]. 

<a id="mat-r24-enhance-ward-2"></a>
### Linh Giai Hộ Luyện Phù — `r24.enhance.ward.2`

**Nguồn SOURCE:** Boss finite thắng ở map R7–12, D3–5. 

**Công dụng:** Bảo hộ cường hóa +25 (1 bản ghi): `R24EnhancementV2` Tầng 2 [paid eligible ward]. 

<a id="mat-r24-enhance-ward-3"></a>
### Huyền Giai Hộ Luyện Phù — `r24.enhance.ward.3`

**Nguồn SOURCE:** Boss finite thắng ở map R13–18, D3–5. 

**Công dụng:** Bảo hộ cường hóa +25 (1 bản ghi): `R24EnhancementV2` Tầng 3 [paid eligible ward]. 

<a id="mat-r24-enhance-ward-4"></a>
### Thiên Giai Hộ Luyện Phù — `r24.enhance.ward.4`

**Nguồn SOURCE:** Boss finite thắng ở map R19–24, D3–5. 

**Công dụng:** Bảo hộ cường hóa +25 (1 bản ghi): `R24EnhancementV2` Tầng 4 [paid eligible ward]. 

<a id="mat-r24-enhance-ward-5"></a>
### Thần Giai Hộ Luyện Phù — `r24.enhance.ward.5`

**Nguồn SOURCE:** Boss finite thắng ở map R25–30, D3–5. 

**Công dụng:** Bảo hộ cường hóa +25 (1 bản ghi): `R24EnhancementV2` Tầng 5 [paid eligible ward]. 

<a id="mat-than_thu_cot"></a>
### Thần Thú Cốt — `than_thu_cot`

**Nguồn SOURCE:** Thần Mạch Sơn (`hunt_r21`) / [huyet_nguyet_quy_vuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyet_nguyet_quy_vuong) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [huyet_nguyet_quy_vuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyet_nguyet_quy_vuong) D16 candidate: 15% ×1; [van_kiem_co_ve](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-van_kiem_co_ve) D16 candidate: 22.5% ×1; [hunt_r21/c10/leader/van_kiem_co_ve](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r21-c10-leader-van_kiem_co_ve) D16 candidate: 22.5% ×1.

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r21.head` Thần Nhân Đạo Quan ×3; `design.gear.r21.armor` Thần Nhân Hộ Giáp ×6 · Rèn bộ (96 bản ghi): `design.set.01.r21.head` Sát Tinh Quan ×3; `design.set.01.r21.cloak` Phi Tinh Phi Phong ×6 · Chế Pháp bảo (3 bản ghi): `design.phapbao.02.r21` Huyền Thiết Hộ Tâm Kính ×24; `design.phapbao.12.r21` Hỗn Nguyên Thần Châu ×24 · Nghiên cứu Pháp bảo (3 bản ghi): `design.phapbao.02.r21` Huyền Thiết Hộ Tâm Kính ×48; `design.phapbao.12.r21` Hỗn Nguyên Thần Châu ×48 · Tinh luyện Pháp bảo (15 bản ghi): `design.phapbao.02.r21/level1` Huyền Thiết Hộ Tâm Kính ×12; `design.phapbao.02.r21/level2` Huyền Thiết Hộ Tâm Kính ×18 · Khắc Chân Văn (8 bản ghi): `design.chanvan.02.r21` Hộ Tâm ×12; `design.chanvan.03.r21` Hồi Sinh Văn ×6 · Manifest cửa Luyện Thể (5 bản ghi): `R21→R22` Phụ liệu ×3 [kiểm tra gate/consumer]; `R22→R23` Phụ liệu ×4 [kiểm tra gate/consumer]. 

<a id="mat-thanh_linh_thao"></a>
### Thanh Linh Thảo — `thanh_linh_thao`

**Nguồn SOURCE:** [truc_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-truc_thu) HP0 tại Thanh Trúc Lâm L1: 5% ×1; Thanh Trúc Lâm (`thanh_truc_lam`) finite victory: ×1 cơ sở × yield D1–5. **Candidate / điều kiện rare-right (không cấp quyền):** [truc_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-truc_thu) D16 candidate: 5% ×1.

**Công dụng:** Luyện đan gốc (2 bản ghi): `tu_khi_dan` Tụ Khí Đan ×2; `hoi_xuan_dan` Hồi Xuân Đan ×3 · Manifest cửa Luyện Thể (3 bản ghi): `R01→R02` Chủ liệu ×12 [kiểm tra gate/consumer]; `R02→R03` Chủ liệu ×18 [kiểm tra gate/consumer]. 

<a id="mat-thanh_thiet"></a>
### Thanh Thiết — `thanh_thiet`

**Nguồn SOURCE:** Thanh Trúc Lâm (`thanh_truc_lam`) finite victory: ×1 cơ sở × yield D1–5; Bạch Thạch Khê (`bach_thach_khe`) finite victory: ×2 cơ sở × yield D1–5. **Candidate / điều kiện rare-right (không cấp quyền):** [nham_giap_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-nham_giap_thu) D16 candidate: 60% ×1; [thiet_boi_hung](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-thiet_boi_hung) D16 candidate: 30% ×1; [tmb.boss.thiet_giap_son_vien](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-thiet_giap_son_vien) D16 candidate: 100% ×1; [hunt_r02/c10/leader/thiet_boi_hung](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r02-c10-leader-thiet_boi_hung) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (13 bản ghi): `design.gear.r01.weapon` Thanh Thiết Kiếm ×3; `design.gear.r01.head` Phàm Nhân Đạo Quan ×1 · Rèn bộ (76 bản ghi): `design.set.01.r01.head` Sát Tinh Quan ×2; `design.set.01.r01.bracers` Trảm Tinh Uyển ×3 · Nâng Lò Rèn (99 bản ghi): `forge_level_1` Lv 1 ×12; `forge_level_2` Lv 2 ×14 · Chế Phù (11 bản ghi): `design.phu.02.r01` Hộ Thân Phù ×1; `design.phu.07.r01` Tụ Linh Phù ×1 · Nghiên cứu Phù (11 bản ghi): `design.phu.02.r01` Hộ Thân Phù ×4; `design.phu.07.r01` Tụ Linh Phù ×4. 

<a id="mat-tien_thu_chan_cot"></a>
### Tiên Thú Chân Cốt — `tien_thu_chan_cot`

**Nguồn SOURCE:** Không xác nhận nguồn rơi trong phạm vi; có thể có nguồn mua/sản xuất/khác, không coi là lỗi. **Candidate / điều kiện rare-right (không cấp quyền):** [hac_giac_yeu_vien](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_giac_yeu_vien) D16 candidate: 5% ×1; [tmb.boss.han_nguyet_ao_hau](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-han_nguyet_ao_hau) D16 candidate: 100% ×2.

**Công dụng:** Manifest cửa Luyện Thể (3 bản ghi): `R15→R16` Phụ liệu ×3 [kiểm tra gate/consumer]; `R16→R17` Phụ liệu ×4 [kiểm tra gate/consumer]. 

<a id="mat-tinh_lang_bi"></a>
### Tinh Lang Bì — `tinh_lang_bi`

**Nguồn SOURCE:** [thanh_lang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-thanh_lang) HP0 tại Thanh Trúc Lâm L1: 35% ×1; [hac_lang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lang) HP0 tại Thanh Trúc Lâm L1: 30% ×1; Bạch Thạch Khê (`bach_thach_khe`) finite victory: ×2 cơ sở × yield D1–5; Hắc Phong Cốc (`hac_phong_coc`) finite victory: ×2 cơ sở × yield D1–5. **Candidate / điều kiện rare-right (không cấp quyền):** [thanh_lang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-thanh_lang) D16 candidate: 35% ×1; [hac_lang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lang) D16 candidate: 30% ×1; [nham_giap_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-nham_giap_thu) D16 candidate: 25% ×1; [huyet_lang_dau_dan](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyet_lang_dau_dan) D16 candidate: 65% ×1; [hac_lang_vuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lang_vuong) D16 candidate: 35% ×1; [thiet_boi_hung](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-thiet_boi_hung) D16 candidate: 20% ×1; [bich_thuy_xa](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bich_thuy_xa) D16 candidate: 25% ×1; [tmb.boss.thiet_giap_son_vien](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-thiet_giap_son_vien) D16 candidate: 25% ×1; [tmb.boss.xich_viem_lang_vuong](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-xich_viem_lang_vuong) D16 candidate: 100% ×2; [hunt_r02/c10/leader/thiet_boi_hung](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r02-c10-leader-thiet_boi_hung) D16 candidate: 20% ×1.

**Công dụng:** Rèn thường (15 bản ghi): `design.gear.r01.head` Phàm Nhân Đạo Quan ×1; `design.gear.r01.armor` Phàm Nhân Hộ Giáp ×2 · Rèn bộ (184 bản ghi): `design.set.01.r01.head` Sát Tinh Quan ×1; `design.set.01.r01.cloak` Phi Tinh Phi Phong ×2 · Chế Pháp bảo (1 bản ghi): `design.phapbao.02.r02` Huyền Thiết Hộ Tâm Kính ×8 · Nghiên cứu Pháp bảo (1 bản ghi): `design.phapbao.02.r02` Huyền Thiết Hộ Tâm Kính ×16 · Tinh luyện Pháp bảo (5 bản ghi): `design.phapbao.02.r02/level1` Huyền Thiết Hộ Tâm Kính ×4; `design.phapbao.02.r02/level2` Huyền Thiết Hộ Tâm Kính ×6 · Manifest cửa Luyện Thể (3 bản ghi): `R01→R02` Phụ liệu ×4 [kiểm tra gate/consumer]; `R02→R03` Phụ liệu ×5 [kiểm tra gate/consumer]. 

<a id="mat-tmb-monster-material-r03-bone"></a>
### Yêu Cốt · Bích Thủy Đàm — `tmb.monster.material.r03.bone`

**Nguồn SOURCE:** Bích Thủy Đàm (`hunt_r03`) / [xich_diem_bao](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-xich_diem_bao) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [xich_diem_bao](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-xich_diem_bao) D16 candidate: 35% ×1; [hunt_r03/c10/leader/xich_diem_bao](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r03-c10-leader-xich_diem_bao) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r03.head` Trúc Cơ Đạo Quan ×1; `design.gear.r03.armor` Trúc Cơ Hộ Giáp ×2 · Rèn bộ (92 bản ghi): `design.set.01.r03.head` Sát Tinh Quan ×1; `design.set.01.r03.cloak` Phi Tinh Phi Phong ×2 · Chế Pháp bảo (1 bản ghi): `design.phapbao.02.r03` Huyền Thiết Hộ Tâm Kính ×8 · Nghiên cứu Pháp bảo (1 bản ghi): `design.phapbao.02.r03` Huyền Thiết Hộ Tâm Kính ×16 · Tinh luyện Pháp bảo (5 bản ghi): `design.phapbao.02.r03/level1` Huyền Thiết Hộ Tâm Kính ×4; `design.phapbao.02.r03/level2` Huyền Thiết Hộ Tâm Kính ×6 · Khắc Chân Văn (3 bản ghi): `design.chanvan.02.r03` Hộ Tâm ×4; `design.chanvan.09.r03` Liên Kích ×2. 

<a id="mat-tmb-monster-material-r03-essence"></a>
### Tinh Hoa · Bích Thủy Đàm — `tmb.monster.material.r03.essence`

**Nguồn SOURCE:** Bích Thủy Đàm (`hunt_r03`) / [xich_diem_bao](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-xich_diem_bao) finite win: 10% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R03 [hunt_r03/c10/leader/xich_diem_bao](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r03-c10-leader-xich_diem_bao) — điều kiện rare route, không phải drop; [xich_diem_bao](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-xich_diem_bao) D16 candidate: 10% ×1; [hunt_r03/c10/leader/xich_diem_bao](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r03-c10-leader-xich_diem_bao) D16 candidate: 10% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r03.pendant` Trúc Cơ Ngọc Bội ×1; `design.gear.r03.ring` Trúc Cơ Linh Giới ×1 · Nghiên cứu Pháp bảo (4 bản ghi): `design.phapbao.02.r03` Huyền Thiết Hộ Tâm Kính ×2; `design.phapbao.03.r03` Thanh Mộc Linh Bình ×10 · Chế Pháp bảo (2 bản ghi): `design.phapbao.03.r03` Thanh Mộc Linh Bình ×4; `design.phapbao.05.r03` Phong Vũ Phiến ×4 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.03.r03/level1` Thanh Mộc Linh Bình ×2; `design.phapbao.03.r03/level2` Thanh Mộc Linh Bình ×3 · Chế Phù (7 bản ghi, 1 HOLD): `design.phu.01.r03` Hỏa Vân Ngọc ×1; `design.phu.02.r03` Hộ Thân Phù ×1 · Nghiên cứu Phù (7 bản ghi, 1 HOLD): `design.phu.01.r03` Hỏa Vân Ngọc ×4; `design.phu.02.r03` Hộ Thân Phù ×4 · Khắc Chân Văn (1 bản ghi): `design.chanvan.07.r03` Thanh Linh ×2 · Rare-right / rèn hiếm (1 bản ghi): `R03` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r04-bone"></a>
### Yêu Cốt · Hắc Thạch Cổ Động — `tmb.monster.material.r04.bone`

**Nguồn SOURCE:** Hắc Thạch Cổ Động (`hunt_r04`) / [bich_nhan_toan_nghe](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bich_nhan_toan_nghe) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [han_suong_ho](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-han_suong_ho) D16 candidate: 52.5% ×1; [bich_nhan_toan_nghe](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bich_nhan_toan_nghe) D16 candidate: 35% ×1; [hunt_r04/c10/leader/han_suong_ho](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r04-c10-leader-han_suong_ho) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r04.head` Tử Phủ Đạo Quan ×1; `design.gear.r04.armor` Tử Phủ Hộ Giáp ×2 · Rèn bộ (92 bản ghi): `design.set.01.r04.head` Sát Tinh Quan ×1; `design.set.01.r04.cloak` Phi Tinh Phi Phong ×2 · Chế Pháp bảo (1 bản ghi): `design.phapbao.02.r04` Huyền Thiết Hộ Tâm Kính ×8 · Nghiên cứu Pháp bảo (1 bản ghi): `design.phapbao.02.r04` Huyền Thiết Hộ Tâm Kính ×16 · Tinh luyện Pháp bảo (5 bản ghi): `design.phapbao.02.r04/level1` Huyền Thiết Hộ Tâm Kính ×4; `design.phapbao.02.r04/level2` Huyền Thiết Hộ Tâm Kính ×6 · Khắc Chân Văn (3 bản ghi): `design.chanvan.02.r04` Hộ Tâm ×4; `design.chanvan.09.r04` Liên Kích ×2. 

<a id="mat-tmb-monster-material-r04-essence"></a>
### Tinh Hoa · Hắc Thạch Cổ Động — `tmb.monster.material.r04.essence`

**Nguồn SOURCE:** Hắc Thạch Cổ Động (`hunt_r04`) / [bich_nhan_toan_nghe](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bich_nhan_toan_nghe) finite win: 10% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R04 [hunt_r04/c10/leader/han_suong_ho](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r04-c10-leader-han_suong_ho) — điều kiện rare route, không phải drop; [han_suong_ho](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-han_suong_ho) D16 candidate: 15% ×1; [bich_nhan_toan_nghe](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bich_nhan_toan_nghe) D16 candidate: 10% ×1; [hunt_r04/c10/leader/han_suong_ho](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r04-c10-leader-han_suong_ho) D16 candidate: 15% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r04.pendant` Tử Phủ Ngọc Bội ×1; `design.gear.r04.ring` Tử Phủ Linh Giới ×1 · Nghiên cứu Pháp bảo (4 bản ghi): `design.phapbao.02.r04` Huyền Thiết Hộ Tâm Kính ×2; `design.phapbao.03.r04` Thanh Mộc Linh Bình ×10 · Chế Pháp bảo (2 bản ghi): `design.phapbao.03.r04` Thanh Mộc Linh Bình ×4; `design.phapbao.05.r04` Phong Vũ Phiến ×4 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.03.r04/level1` Thanh Mộc Linh Bình ×2; `design.phapbao.03.r04/level2` Thanh Mộc Linh Bình ×3 · Chế Phù (8 bản ghi, 1 HOLD): `design.phu.01.r04` Hỏa Vân Ngọc ×1; `design.phu.02.r04` Hộ Thân Phù ×1 · Nghiên cứu Phù (8 bản ghi, 1 HOLD): `design.phu.01.r04` Hỏa Vân Ngọc ×4; `design.phu.02.r04` Hộ Thân Phù ×4 · Khắc Chân Văn (1 bản ghi): `design.chanvan.07.r04` Thanh Linh ×2 · Rare-right / rèn hiếm (1 bản ghi): `R04` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r05-bone"></a>
### Yêu Cốt · Xích Diễm Cốc — `tmb.monster.material.r05.bone`

**Nguồn SOURCE:** Xích Diễm Cốc (`hunt_r05`) / [bach_ho_tran_vuc](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bach_ho_tran_vuc) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [ho_yeu_mi_su](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-ho_yeu_mi_su) D16 candidate: 52.5% ×1; [dang_hon_quy](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-dang_hon_quy) D16 candidate: 52.5% ×1; [bach_ho_tran_vuc](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bach_ho_tran_vuc) D16 candidate: 35% ×1; [hunt_r05/c10/leader/ho_yeu_mi_su](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r05-c10-leader-ho_yeu_mi_su) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r05.head` Kim Đan Đạo Quan ×1; `design.gear.r05.armor` Kim Đan Hộ Giáp ×2 · Rèn bộ (92 bản ghi): `design.set.01.r05.head` Sát Tinh Quan ×1; `design.set.01.r05.cloak` Phi Tinh Phi Phong ×2 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r05` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.08.r05` Thiên Trận Bàn ×8 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r05` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r05` Thiên Trận Bàn ×16 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r05/level1` Huyền Thiết Hộ Tâm Kính ×4; `design.phapbao.02.r05/level2` Huyền Thiết Hộ Tâm Kính ×6 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r05` Hộ Tâm ×4; `design.chanvan.03.r05` Hồi Sinh Văn ×2. 

<a id="mat-tmb-monster-material-r05-essence"></a>
### Tinh Hoa · Xích Diễm Cốc — `tmb.monster.material.r05.essence`

**Nguồn SOURCE:** Xích Diễm Cốc (`hunt_r05`) / [bach_ho_tran_vuc](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bach_ho_tran_vuc) finite win: 10% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R05 [hunt_r05/c10/leader/ho_yeu_mi_su](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r05-c10-leader-ho_yeu_mi_su) — điều kiện rare route, không phải drop; [ho_yeu_mi_su](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-ho_yeu_mi_su) D16 candidate: 15% ×1; [dang_hon_quy](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-dang_hon_quy) D16 candidate: 15% ×1; [bach_ho_tran_vuc](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bach_ho_tran_vuc) D16 candidate: 10% ×1; [hunt_r05/c10/leader/ho_yeu_mi_su](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r05-c10-leader-ho_yeu_mi_su) D16 candidate: 15% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r05.pendant` Kim Đan Ngọc Bội ×1; `design.gear.r05.ring` Kim Đan Linh Giới ×1 · Nghiên cứu Pháp bảo (7 bản ghi): `design.phapbao.02.r05` Huyền Thiết Hộ Tâm Kính ×2; `design.phapbao.03.r05` Thanh Mộc Linh Bình ×10 · Chế Pháp bảo (4 bản ghi): `design.phapbao.03.r05` Thanh Mộc Linh Bình ×4; `design.phapbao.05.r05` Phong Vũ Phiến ×4 · Tinh luyện Pháp bảo (20 bản ghi): `design.phapbao.03.r05/level1` Thanh Mộc Linh Bình ×2; `design.phapbao.03.r05/level2` Thanh Mộc Linh Bình ×3 · Chế Phù (10 bản ghi, 1 HOLD): `design.phu.01.r05` Hỏa Vân Ngọc ×1; `design.phu.02.r05` Hộ Thân Phù ×1 · Nghiên cứu Phù (10 bản ghi, 1 HOLD): `design.phu.01.r05` Hỏa Vân Ngọc ×4; `design.phu.02.r05` Hộ Thân Phù ×4 · Khắc Chân Văn (1 bản ghi): `design.chanvan.07.r05` Thanh Linh ×2 · Rare-right / rèn hiếm (1 bản ghi): `R05` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r06-bone"></a>
### Yêu Cốt · U Minh Hoang Nguyên — `tmb.monster.material.r06.bone`

**Nguồn SOURCE:** U Minh Hoang Nguyên (`hunt_r06`) / [cot_giap_ma_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cot_giap_ma_tuong) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [cot_giap_ma_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cot_giap_ma_tuong) D16 candidate: 35% ×1; [phu_van_thach_linh](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-phu_van_thach_linh) D16 candidate: 52.5% ×1; [hunt_r06/c10/leader/phu_van_thach_linh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r06-c10-leader-phu_van_thach_linh) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r06.head` Nguyên Anh Đạo Quan ×1; `design.gear.r06.armor` Nguyên Anh Hộ Giáp ×2 · Rèn bộ (92 bản ghi): `design.set.01.r06.head` Sát Tinh Quan ×1; `design.set.01.r06.cloak` Phi Tinh Phi Phong ×2 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r06` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.08.r06` Thiên Trận Bàn ×8 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r06` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r06` Thiên Trận Bàn ×16 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r06/level1` Huyền Thiết Hộ Tâm Kính ×4; `design.phapbao.02.r06/level2` Huyền Thiết Hộ Tâm Kính ×6 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r06` Hộ Tâm ×4; `design.chanvan.03.r06` Hồi Sinh Văn ×2. 

<a id="mat-tmb-monster-material-r06-essence"></a>
### Tinh Hoa · U Minh Hoang Nguyên — `tmb.monster.material.r06.essence`

**Nguồn SOURCE:** U Minh Hoang Nguyên (`hunt_r06`) / [cot_giap_ma_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cot_giap_ma_tuong) finite win: 10% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R06 [hunt_r06/c10/leader/phu_van_thach_linh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r06-c10-leader-phu_van_thach_linh) — điều kiện rare route, không phải drop; [cot_giap_ma_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cot_giap_ma_tuong) D16 candidate: 10% ×1; [phu_van_thach_linh](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-phu_van_thach_linh) D16 candidate: 15% ×1; [hunt_r06/c10/leader/phu_van_thach_linh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r06-c10-leader-phu_van_thach_linh) D16 candidate: 15% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r06.pendant` Nguyên Anh Ngọc Bội ×1; `design.gear.r06.ring` Nguyên Anh Linh Giới ×1 · Nghiên cứu Pháp bảo (8 bản ghi): `design.phapbao.02.r06` Huyền Thiết Hộ Tâm Kính ×3; `design.phapbao.03.r06` Thanh Mộc Linh Bình ×11 · Chế Pháp bảo (5 bản ghi): `design.phapbao.03.r06` Thanh Mộc Linh Bình ×4; `design.phapbao.05.r06` Phong Vũ Phiến ×4 · Tinh luyện Pháp bảo (25 bản ghi): `design.phapbao.03.r06/level1` Thanh Mộc Linh Bình ×2; `design.phapbao.03.r06/level2` Thanh Mộc Linh Bình ×3 · Chế Phù (10 bản ghi, 1 HOLD): `design.phu.01.r06` Hỏa Vân Ngọc ×1; `design.phu.02.r06` Hộ Thân Phù ×1 · Nghiên cứu Phù (10 bản ghi, 1 HOLD): `design.phu.01.r06` Hỏa Vân Ngọc ×5; `design.phu.02.r06` Hộ Thân Phù ×5 · Khắc Chân Văn (2 bản ghi): `design.chanvan.07.r06` Thanh Linh ×2; `design.chanvan.06.r06` Lôi Ấn ×2 · Rare-right / rèn hiếm (1 bản ghi): `R06` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r07-bone"></a>
### Yêu Cốt · Huyết Linh Uyên — `tmb.monster.material.r07.bone`

**Nguồn SOURCE:** Huyết Linh Uyên (`hunt_r07`) / [anh_duc_ma_sat](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-anh_duc_ma_sat) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [anh_duc_ma_sat](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-anh_duc_ma_sat) D16 candidate: 35% ×1; [hunt_r07/c10/leader/anh_duc_ma_sat](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r07-c10-leader-anh_duc_ma_sat) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r07.head` Hóa Thần Đạo Quan ×1; `design.gear.r07.armor` Hóa Thần Hộ Giáp ×2 · Rèn bộ (92 bản ghi): `design.set.01.r07.head` Sát Tinh Quan ×1; `design.set.01.r07.cloak` Phi Tinh Phi Phong ×2 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r07` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.08.r07` Thiên Trận Bàn ×8 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r07` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r07` Thiên Trận Bàn ×16 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r07/level1` Huyền Thiết Hộ Tâm Kính ×4; `design.phapbao.02.r07/level2` Huyền Thiết Hộ Tâm Kính ×6 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r07` Hộ Tâm ×4; `design.chanvan.03.r07` Hồi Sinh Văn ×2. 

<a id="mat-tmb-monster-material-r07-essence"></a>
### Tinh Hoa · Huyết Linh Uyên — `tmb.monster.material.r07.essence`

**Nguồn SOURCE:** Huyết Linh Uyên (`hunt_r07`) / [vo_dau_quy_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-vo_dau_quy_tuong) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R07 [hunt_r07/c10/leader/anh_duc_ma_sat](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r07-c10-leader-anh_duc_ma_sat) — điều kiện rare route, không phải drop; [vo_dau_quy_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-vo_dau_quy_tuong) D16 candidate: 35% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r07.pendant` Hóa Thần Ngọc Bội ×1; `design.gear.r07.ring` Hóa Thần Linh Giới ×1 · Nghiên cứu Pháp bảo (9 bản ghi): `design.phapbao.02.r07` Huyền Thiết Hộ Tâm Kính ×3; `design.phapbao.03.r07` Thanh Mộc Linh Bình ×11 · Chế Pháp bảo (6 bản ghi): `design.phapbao.03.r07` Thanh Mộc Linh Bình ×4; `design.phapbao.05.r07` Phong Vũ Phiến ×4 · Tinh luyện Pháp bảo (30 bản ghi): `design.phapbao.03.r07/level1` Thanh Mộc Linh Bình ×2; `design.phapbao.03.r07/level2` Thanh Mộc Linh Bình ×3 · Chế Phù (11 bản ghi, 1 HOLD): `design.phu.01.r07` Hỏa Vân Ngọc ×1; `design.phu.02.r07` Hộ Thân Phù ×1 · Nghiên cứu Phù (11 bản ghi, 1 HOLD): `design.phu.01.r07` Hỏa Vân Ngọc ×5; `design.phu.02.r07` Hộ Thân Phù ×5 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r07` Thanh Linh ×2; `design.chanvan.11.r07` Thực Cốt ×2 · Rare-right / rèn hiếm (1 bản ghi): `R07` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r08-bone"></a>
### Yêu Cốt · Hư Phong Vực — `tmb.monster.material.r08.bone`

**Nguồn SOURCE:** Hư Phong Vực (`hunt_r08`) / [hac_lan_ngu_yeu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lan_ngu_yeu) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [han_duc_yeu_nga](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-han_duc_yeu_nga) D16 candidate: 52.5% ×1; [hac_lan_ngu_yeu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lan_ngu_yeu) D16 candidate: 35% ×1; [hunt_r08/c10/leader/han_duc_yeu_nga](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r08-c10-leader-han_duc_yeu_nga) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r08.head` Luyện Hư Đạo Quan ×1; `design.gear.r08.armor` Luyện Hư Hộ Giáp ×2 · Rèn bộ (92 bản ghi): `design.set.01.r08.head` Sát Tinh Quan ×1; `design.set.01.r08.cloak` Phi Tinh Phi Phong ×2 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r08` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.08.r08` Thiên Trận Bàn ×8 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r08` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r08` Thiên Trận Bàn ×16 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r08/level1` Huyền Thiết Hộ Tâm Kính ×4; `design.phapbao.02.r08/level2` Huyền Thiết Hộ Tâm Kính ×6 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r08` Hộ Tâm ×4; `design.chanvan.03.r08` Hồi Sinh Văn ×2. 

<a id="mat-tmb-monster-material-r08-essence"></a>
### Tinh Hoa · Hư Phong Vực — `tmb.monster.material.r08.essence`

**Nguồn SOURCE:** Hư Phong Vực (`hunt_r08`) / [hac_lan_ngu_yeu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lan_ngu_yeu) finite win: 10% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R08 [hunt_r08/c10/leader/han_duc_yeu_nga](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r08-c10-leader-han_duc_yeu_nga) — điều kiện rare route, không phải drop; [han_duc_yeu_nga](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-han_duc_yeu_nga) D16 candidate: 15% ×1; [hac_lan_ngu_yeu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lan_ngu_yeu) D16 candidate: 10% ×1; [hunt_r08/c10/leader/han_duc_yeu_nga](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r08-c10-leader-han_duc_yeu_nga) D16 candidate: 15% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r08.pendant` Luyện Hư Ngọc Bội ×1; `design.gear.r08.ring` Luyện Hư Linh Giới ×1 · Nghiên cứu Pháp bảo (10 bản ghi): `design.phapbao.02.r08` Huyền Thiết Hộ Tâm Kính ×3; `design.phapbao.03.r08` Thanh Mộc Linh Bình ×11 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r08` Thanh Mộc Linh Bình ×4; `design.phapbao.05.r08` Phong Vũ Phiến ×4 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r08/level1` Thanh Mộc Linh Bình ×2; `design.phapbao.03.r08/level2` Thanh Mộc Linh Bình ×3 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r08` Hỏa Vân Ngọc ×1; `design.phu.02.r08` Hộ Thân Phù ×1 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r08` Hỏa Vân Ngọc ×5; `design.phu.02.r08` Hộ Thân Phù ×5 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r08` Thanh Linh ×2; `design.chanvan.11.r08` Thực Cốt ×2 · Rare-right / rèn hiếm (1 bản ghi): `R08` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r09-bone"></a>
### Yêu Cốt · Vạn Yêu Thành — `tmb.monster.material.r09.bone`

**Nguồn SOURCE:** Vạn Yêu Thành (`hunt_r09`) / [kim_vu_ung](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-kim_vu_ung) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [kim_vu_ung](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-kim_vu_ung) D16 candidate: 35% ×1; [hunt_r09/c10/leader/kim_vu_ung](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r09-c10-leader-kim_vu_ung) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r09.head` Hợp Thể Đạo Quan ×1; `design.gear.r09.armor` Hợp Thể Hộ Giáp ×2 · Rèn bộ (92 bản ghi): `design.set.01.r09.head` Sát Tinh Quan ×1; `design.set.01.r09.cloak` Phi Tinh Phi Phong ×2 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r09` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.08.r09` Thiên Trận Bàn ×8 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r09` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r09` Thiên Trận Bàn ×16 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r09/level1` Huyền Thiết Hộ Tâm Kính ×4; `design.phapbao.02.r09/level2` Huyền Thiết Hộ Tâm Kính ×6 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r09` Hộ Tâm ×4; `design.chanvan.03.r09` Hồi Sinh Văn ×2. 

<a id="mat-tmb-monster-material-r09-essence"></a>
### Tinh Hoa · Vạn Yêu Thành — `tmb.monster.material.r09.essence`

**Nguồn SOURCE:** Vạn Yêu Thành (`hunt_r09`) / [kim_vu_ung](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-kim_vu_ung) finite win: 10% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R09 [hunt_r09/c10/leader/kim_vu_ung](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r09-c10-leader-kim_vu_ung) — điều kiện rare route, không phải drop; [kim_vu_ung](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-kim_vu_ung) D16 candidate: 10% ×1; [hunt_r09/c10/leader/kim_vu_ung](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r09-c10-leader-kim_vu_ung) D16 candidate: 10% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r09.pendant` Hợp Thể Ngọc Bội ×1; `design.gear.r09.ring` Hợp Thể Linh Giới ×1 · Nghiên cứu Pháp bảo (10 bản ghi): `design.phapbao.02.r09` Huyền Thiết Hộ Tâm Kính ×3; `design.phapbao.03.r09` Thanh Mộc Linh Bình ×11 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r09` Thanh Mộc Linh Bình ×4; `design.phapbao.05.r09` Phong Vũ Phiến ×4 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r09/level1` Thanh Mộc Linh Bình ×2; `design.phapbao.03.r09/level2` Thanh Mộc Linh Bình ×3 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r09` Hỏa Vân Ngọc ×1; `design.phu.02.r09` Hộ Thân Phù ×1 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r09` Hỏa Vân Ngọc ×5; `design.phu.02.r09` Hộ Thân Phù ×5 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r09` Thanh Linh ×2; `design.chanvan.11.r09` Thực Cốt ×2 · Rare-right / rèn hiếm (1 bản ghi): `R09` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r10-bone"></a>
### Yêu Cốt · Thiên Kiếp Hoang Địa — `tmb.monster.material.r10.bone`

**Nguồn SOURCE:** Thiên Kiếp Hoang Địa (`hunt_r10`) / [bach_cot_cuu_anh](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bach_cot_cuu_anh) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [hac_lien_ma_nu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lien_ma_nu) D16 candidate: 52.5% ×1; [da_du_quy](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-da_du_quy) D16 candidate: 52.5% ×1; [bach_cot_cuu_anh](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bach_cot_cuu_anh) D16 candidate: 35% ×1; [hunt_r10/c10/leader/hac_lien_ma_nu](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r10-c10-leader-hac_lien_ma_nu) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r10.head` Đại Thừa Đạo Quan ×1; `design.gear.r10.armor` Đại Thừa Hộ Giáp ×2 · Rèn bộ (92 bản ghi): `design.set.01.r10.head` Sát Tinh Quan ×1; `design.set.01.r10.cloak` Phi Tinh Phi Phong ×2 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r10` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.08.r10` Thiên Trận Bàn ×8 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r10` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r10` Thiên Trận Bàn ×16 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r10/level1` Huyền Thiết Hộ Tâm Kính ×4; `design.phapbao.02.r10/level2` Huyền Thiết Hộ Tâm Kính ×6 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r10` Hộ Tâm ×4; `design.chanvan.03.r10` Hồi Sinh Văn ×2. 

<a id="mat-tmb-monster-material-r10-essence"></a>
### Tinh Hoa · Thiên Kiếp Hoang Địa — `tmb.monster.material.r10.essence`

**Nguồn SOURCE:** Thiên Kiếp Hoang Địa (`hunt_r10`) / [bach_cot_cuu_anh](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bach_cot_cuu_anh) finite win: 10% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R10 [hunt_r10/c10/leader/hac_lien_ma_nu](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r10-c10-leader-hac_lien_ma_nu) — điều kiện rare route, không phải drop; [hac_lien_ma_nu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lien_ma_nu) D16 candidate: 15% ×1; [da_du_quy](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-da_du_quy) D16 candidate: 15% ×1; [bach_cot_cuu_anh](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bach_cot_cuu_anh) D16 candidate: 10% ×1; [hunt_r10/c10/leader/hac_lien_ma_nu](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r10-c10-leader-hac_lien_ma_nu) D16 candidate: 15% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r10.pendant` Đại Thừa Ngọc Bội ×1; `design.gear.r10.ring` Đại Thừa Linh Giới ×1 · Nghiên cứu Pháp bảo (10 bản ghi): `design.phapbao.02.r10` Huyền Thiết Hộ Tâm Kính ×3; `design.phapbao.03.r10` Thanh Mộc Linh Bình ×11 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r10` Thanh Mộc Linh Bình ×4; `design.phapbao.05.r10` Phong Vũ Phiến ×4 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r10/level1` Thanh Mộc Linh Bình ×2; `design.phapbao.03.r10/level2` Thanh Mộc Linh Bình ×3 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r10` Hỏa Vân Ngọc ×1; `design.phu.02.r10` Hộ Thân Phù ×1 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r10` Hỏa Vân Ngọc ×5; `design.phu.02.r10` Hộ Thân Phù ×5 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r10` Thanh Linh ×2; `design.chanvan.11.r10` Thực Cốt ×2 · Rare-right / rèn hiếm (1 bản ghi): `R10` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r11-bone"></a>
### Yêu Cốt · Tiên Linh Sơn — `tmb.monster.material.r11.bone`

**Nguồn SOURCE:** Tiên Linh Sơn (`hunt_r11`) / [u_minh_mieu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-u_minh_mieu) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [u_minh_mieu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-u_minh_mieu) D16 candidate: 35% ×1; [huyen_vu_tran_hai](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyen_vu_tran_hai) D16 candidate: 52.5% ×1; [tmb.boss.loi_nguc_tien_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-loi_nguc_tien_tuong) D16 candidate: 25% ×1.

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r11.head` Nhân Tiên Đạo Quan ×2; `design.gear.r11.armor` Nhân Tiên Hộ Giáp ×4 · Rèn bộ (92 bản ghi): `design.set.01.r11.head` Sát Tinh Quan ×2; `design.set.01.r11.cloak` Phi Tinh Phi Phong ×4 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r11` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r11` Thiên Trận Bàn ×16 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r11` Huyền Thiết Hộ Tâm Kính ×32; `design.phapbao.08.r11` Thiên Trận Bàn ×32 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r11/level1` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.02.r11/level2` Huyền Thiết Hộ Tâm Kính ×12 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r11` Hộ Tâm ×8; `design.chanvan.03.r11` Hồi Sinh Văn ×4. 

<a id="mat-tmb-monster-material-r12-bone"></a>
### Yêu Cốt · Địa Tiên Cổ Điện — `tmb.monster.material.r12.bone`

**Nguồn SOURCE:** Địa Tiên Cổ Điện (`hunt_r12`) / [liet_hoa_su](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-liet_hoa_su) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [liet_hoa_su](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-liet_hoa_su) D16 candidate: 35% ×1; [bang_phach_loc](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bang_phach_loc) D16 candidate: 52.5% ×1; [hunt_r12/c10/leader/bang_phach_loc](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r12-c10-leader-bang_phach_loc) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r12.head` Địa Tiên Đạo Quan ×2; `design.gear.r12.armor` Địa Tiên Hộ Giáp ×4 · Rèn bộ (92 bản ghi): `design.set.01.r12.head` Sát Tinh Quan ×2; `design.set.01.r12.cloak` Phi Tinh Phi Phong ×4 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r12` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r12` Thiên Trận Bàn ×16 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r12` Huyền Thiết Hộ Tâm Kính ×32; `design.phapbao.08.r12` Thiên Trận Bàn ×32 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r12/level1` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.02.r12/level2` Huyền Thiết Hộ Tâm Kính ×12 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r12` Hộ Tâm ×8; `design.chanvan.03.r12` Hồi Sinh Văn ×4. 

<a id="mat-tmb-monster-material-r12-essence"></a>
### Tinh Hoa · Địa Tiên Cổ Điện — `tmb.monster.material.r12.essence`

**Nguồn SOURCE:** Địa Tiên Cổ Điện (`hunt_r12`) / [liet_hoa_su](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-liet_hoa_su) finite win: 10% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R12 [hunt_r12/c10/leader/bang_phach_loc](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r12-c10-leader-bang_phach_loc) — điều kiện rare route, không phải drop; [liet_hoa_su](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-liet_hoa_su) D16 candidate: 10% ×1; [bang_phach_loc](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bang_phach_loc) D16 candidate: 15% ×1; [hunt_r12/c10/leader/bang_phach_loc](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r12-c10-leader-bang_phach_loc) D16 candidate: 15% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r12.pendant` Địa Tiên Ngọc Bội ×2; `design.gear.r12.ring` Địa Tiên Linh Giới ×2 · Nghiên cứu Pháp bảo (10 bản ghi): `design.phapbao.02.r12` Huyền Thiết Hộ Tâm Kính ×4; `design.phapbao.03.r12` Thanh Mộc Linh Bình ×20 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r12` Thanh Mộc Linh Bình ×8; `design.phapbao.05.r12` Phong Vũ Phiến ×8 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r12/level1` Thanh Mộc Linh Bình ×4; `design.phapbao.03.r12/level2` Thanh Mộc Linh Bình ×6 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r12` Hỏa Vân Ngọc ×2; `design.phu.02.r12` Hộ Thân Phù ×2 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r12` Hỏa Vân Ngọc ×8; `design.phu.02.r12` Hộ Thân Phù ×8 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r12` Thanh Linh ×4; `design.chanvan.11.r12` Thực Cốt ×4 · Rare-right / rèn hiếm (1 bản ghi): `R12` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r13-bone"></a>
### Yêu Cốt · Thiên Vũ Đài — `tmb.monster.material.r13.bone`

**Nguồn SOURCE:** Thiên Vũ Đài (`hunt_r13`) / [hac_vu_yeu_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_vu_yeu_tuong) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [hac_vu_yeu_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_vu_yeu_tuong) D16 candidate: 35% ×1; [hunt_r13/c10/leader/hac_vu_yeu_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r13-c10-leader-hac_vu_yeu_tuong) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r13.head` Thiên Tiên Đạo Quan ×2; `design.gear.r13.armor` Thiên Tiên Hộ Giáp ×4 · Rèn bộ (92 bản ghi): `design.set.01.r13.head` Sát Tinh Quan ×2; `design.set.01.r13.cloak` Phi Tinh Phi Phong ×4 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r13` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r13` Thiên Trận Bàn ×16 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r13` Huyền Thiết Hộ Tâm Kính ×32; `design.phapbao.08.r13` Thiên Trận Bàn ×32 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r13/level1` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.02.r13/level2` Huyền Thiết Hộ Tâm Kính ×12 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r13` Hộ Tâm ×8; `design.chanvan.03.r13` Hồi Sinh Văn ×4. 

<a id="mat-tmb-monster-material-r13-essence"></a>
### Tinh Hoa · Thiên Vũ Đài — `tmb.monster.material.r13.essence`

**Nguồn SOURCE:** Thiên Vũ Đài (`hunt_r13`) / [hac_vu_yeu_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_vu_yeu_tuong) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R13 [hunt_r13/c10/leader/hac_vu_yeu_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r13-c10-leader-hac_vu_yeu_tuong) — điều kiện rare route, không phải drop; [hac_vu_yeu_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_vu_yeu_tuong) D16 candidate: 15% ×1; [hunt_r13/c10/leader/hac_vu_yeu_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r13-c10-leader-hac_vu_yeu_tuong) D16 candidate: 15% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r13.pendant` Thiên Tiên Ngọc Bội ×2; `design.gear.r13.ring` Thiên Tiên Linh Giới ×2 · Nghiên cứu Pháp bảo (10 bản ghi): `design.phapbao.02.r13` Huyền Thiết Hộ Tâm Kính ×4; `design.phapbao.03.r13` Thanh Mộc Linh Bình ×20 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r13` Thanh Mộc Linh Bình ×8; `design.phapbao.05.r13` Phong Vũ Phiến ×8 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r13/level1` Thanh Mộc Linh Bình ×4; `design.phapbao.03.r13/level2` Thanh Mộc Linh Bình ×6 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r13` Hỏa Vân Ngọc ×2; `design.phu.02.r13` Hộ Thân Phù ×2 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r13` Hỏa Vân Ngọc ×8; `design.phu.02.r13` Hộ Thân Phù ×8 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r13` Thanh Linh ×4; `design.chanvan.11.r13` Thực Cốt ×4 · Rare-right / rèn hiếm (1 bản ghi): `R13` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r14-bone"></a>
### Yêu Cốt · Huyền Băng Thiên Hồ — `tmb.monster.material.r14.bone`

**Nguồn SOURCE:** Huyền Băng Thiên Hồ (`hunt_r14`) / [bach_cot_yeu_nhan](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bach_cot_yeu_nhan) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [bach_cot_yeu_nhan](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bach_cot_yeu_nhan) D16 candidate: 35% ×1; [hunt_r14/c10/leader/bach_cot_yeu_nhan](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r14-c10-leader-bach_cot_yeu_nhan) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r14.head` Chân Tiên Đạo Quan ×2; `design.gear.r14.armor` Chân Tiên Hộ Giáp ×4 · Rèn bộ (92 bản ghi): `design.set.01.r14.head` Sát Tinh Quan ×2; `design.set.01.r14.cloak` Phi Tinh Phi Phong ×4 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r14` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r14` Thiên Trận Bàn ×16 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r14` Huyền Thiết Hộ Tâm Kính ×32; `design.phapbao.08.r14` Thiên Trận Bàn ×32 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r14/level1` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.02.r14/level2` Huyền Thiết Hộ Tâm Kính ×12 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r14` Hộ Tâm ×8; `design.chanvan.03.r14` Hồi Sinh Văn ×4. 

<a id="mat-tmb-monster-material-r14-essence"></a>
### Tinh Hoa · Huyền Băng Thiên Hồ — `tmb.monster.material.r14.essence`

**Nguồn SOURCE:** Huyền Băng Thiên Hồ (`hunt_r14`) / [bach_cot_yeu_nhan](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bach_cot_yeu_nhan) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R14 [hunt_r14/c10/leader/bach_cot_yeu_nhan](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r14-c10-leader-bach_cot_yeu_nhan) — điều kiện rare route, không phải drop; [bach_cot_yeu_nhan](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bach_cot_yeu_nhan) D16 candidate: 15% ×1; [hunt_r14/c10/leader/bach_cot_yeu_nhan](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r14-c10-leader-bach_cot_yeu_nhan) D16 candidate: 15% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r14.pendant` Chân Tiên Ngọc Bội ×2; `design.gear.r14.ring` Chân Tiên Linh Giới ×2 · Nghiên cứu Pháp bảo (10 bản ghi): `design.phapbao.02.r14` Huyền Thiết Hộ Tâm Kính ×4; `design.phapbao.03.r14` Thanh Mộc Linh Bình ×20 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r14` Thanh Mộc Linh Bình ×8; `design.phapbao.05.r14` Phong Vũ Phiến ×8 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r14/level1` Thanh Mộc Linh Bình ×4; `design.phapbao.03.r14/level2` Thanh Mộc Linh Bình ×6 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r14` Hỏa Vân Ngọc ×2; `design.phu.02.r14` Hộ Thân Phù ×2 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r14` Hỏa Vân Ngọc ×8; `design.phu.02.r14` Hộ Thân Phù ×8 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r14` Thanh Linh ×4; `design.chanvan.11.r14` Thực Cốt ×4 · Rare-right / rèn hiếm (1 bản ghi): `R14` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r15-bone"></a>
### Yêu Cốt · Tiên Tủy Hải — `tmb.monster.material.r15.bone`

**Nguồn SOURCE:** Tiên Tủy Hải (`hunt_r15`) / [hac_giac_yeu_vien](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_giac_yeu_vien) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [hac_giac_yeu_vien](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_giac_yeu_vien) D16 candidate: 35% ×1; [tmb.boss.han_nguyet_ao_hau](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-han_nguyet_ao_hau) D16 candidate: 35% ×1.

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r15.head` Huyền Tiên Đạo Quan ×2; `design.gear.r15.armor` Huyền Tiên Hộ Giáp ×4 · Rèn bộ (92 bản ghi): `design.set.01.r15.head` Sát Tinh Quan ×2; `design.set.01.r15.cloak` Phi Tinh Phi Phong ×4 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r15` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r15` Thiên Trận Bàn ×16 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r15` Huyền Thiết Hộ Tâm Kính ×32; `design.phapbao.08.r15` Thiên Trận Bàn ×32 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r15/level1` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.02.r15/level2` Huyền Thiết Hộ Tâm Kính ×12 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r15` Hộ Tâm ×8; `design.chanvan.03.r15` Hồi Sinh Văn ×4. 

<a id="mat-tmb-monster-material-r15-essence"></a>
### Tinh Hoa · Tiên Tủy Hải — `tmb.monster.material.r15.essence`

**Nguồn SOURCE:** Tiên Tủy Hải (`hunt_r15`) / [quy_hoa_phap_su](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-quy_hoa_phap_su) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R15 [tmb.boss.han_nguyet_ao_hau](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-han_nguyet_ao_hau) — điều kiện rare route, không phải drop; [quy_hoa_phap_su](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-quy_hoa_phap_su) D16 candidate: 35% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r15.pendant` Huyền Tiên Ngọc Bội ×2; `design.gear.r15.ring` Huyền Tiên Linh Giới ×2 · Nghiên cứu Pháp bảo (10 bản ghi): `design.phapbao.02.r15` Huyền Thiết Hộ Tâm Kính ×4; `design.phapbao.03.r15` Thanh Mộc Linh Bình ×20 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r15` Thanh Mộc Linh Bình ×8; `design.phapbao.05.r15` Phong Vũ Phiến ×8 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r15/level1` Thanh Mộc Linh Bình ×4; `design.phapbao.03.r15/level2` Thanh Mộc Linh Bình ×6 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r15` Hỏa Vân Ngọc ×2; `design.phu.02.r15` Hộ Thân Phù ×2 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r15` Hỏa Vân Ngọc ×8; `design.phu.02.r15` Hộ Thân Phù ×8 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r15` Thanh Linh ×4; `design.chanvan.11.r15` Thực Cốt ×4 · Rare-right / rèn hiếm (1 bản ghi): `R15` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r16-bone"></a>
### Yêu Cốt · Kim Tiên Cấm Địa — `tmb.monster.material.r16.bone`

**Nguồn SOURCE:** Kim Tiên Cấm Địa (`hunt_r16`) / [dia_nguc_ma_soai](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-dia_nguc_ma_soai) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [dia_nguc_ma_soai](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-dia_nguc_ma_soai) D16 candidate: 35% ×1; [hac_phong_cung_ky](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_phong_cung_ky) D16 candidate: 52.5% ×1; [hunt_r16/c10/leader/hac_phong_cung_ky](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r16-c10-leader-hac_phong_cung_ky) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r16.head` Kim Tiên Đạo Quan ×2; `design.gear.r16.armor` Kim Tiên Hộ Giáp ×4 · Rèn bộ (92 bản ghi): `design.set.01.r16.head` Sát Tinh Quan ×2; `design.set.01.r16.cloak` Phi Tinh Phi Phong ×4 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r16` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r16` Thiên Trận Bàn ×16 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r16` Huyền Thiết Hộ Tâm Kính ×32; `design.phapbao.08.r16` Thiên Trận Bàn ×32 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r16/level1` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.02.r16/level2` Huyền Thiết Hộ Tâm Kính ×12 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r16` Hộ Tâm ×8; `design.chanvan.03.r16` Hồi Sinh Văn ×4. 

<a id="mat-tmb-monster-material-r16-essence"></a>
### Tinh Hoa · Kim Tiên Cấm Địa — `tmb.monster.material.r16.essence`

**Nguồn SOURCE:** Kim Tiên Cấm Địa (`hunt_r16`) / [dia_nguc_ma_soai](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-dia_nguc_ma_soai) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R16 [hunt_r16/c10/leader/hac_phong_cung_ky](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r16-c10-leader-hac_phong_cung_ky) — điều kiện rare route, không phải drop; [dia_nguc_ma_soai](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-dia_nguc_ma_soai) D16 candidate: 15% ×1; [hac_phong_cung_ky](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_phong_cung_ky) D16 candidate: 22.5% ×1; [hunt_r16/c10/leader/hac_phong_cung_ky](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r16-c10-leader-hac_phong_cung_ky) D16 candidate: 22.5% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r16.pendant` Kim Tiên Ngọc Bội ×2; `design.gear.r16.ring` Kim Tiên Linh Giới ×2 · Nghiên cứu Pháp bảo (10 bản ghi): `design.phapbao.02.r16` Huyền Thiết Hộ Tâm Kính ×5; `design.phapbao.03.r16` Thanh Mộc Linh Bình ×21 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r16` Thanh Mộc Linh Bình ×8; `design.phapbao.05.r16` Phong Vũ Phiến ×8 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r16/level1` Thanh Mộc Linh Bình ×4; `design.phapbao.03.r16/level2` Thanh Mộc Linh Bình ×6 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r16` Hỏa Vân Ngọc ×2; `design.phu.02.r16` Hộ Thân Phù ×2 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r16` Hỏa Vân Ngọc ×9; `design.phu.02.r16` Hộ Thân Phù ×9 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r16` Thanh Linh ×4; `design.chanvan.11.r16` Thực Cốt ×4 · Rare-right / rèn hiếm (1 bản ghi): `R16` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r17-bone"></a>
### Yêu Cốt · Thái Ất Lôi Trì — `tmb.monster.material.r17.bone`

**Nguồn SOURCE:** Thái Ất Lôi Trì (`hunt_r17`) / [bang_phach_giao](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bang_phach_giao) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [bich_lan_yeu_co](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bich_lan_yeu_co) D16 candidate: 52.5% ×1; [am_ha_quy_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-am_ha_quy_tuong) D16 candidate: 52.5% ×1; [bang_phach_giao](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bang_phach_giao) D16 candidate: 35% ×1; [hunt_r17/c10/leader/bich_lan_yeu_co](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r17-c10-leader-bich_lan_yeu_co) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r17.head` Thái Ất Kim Tiên Đạo Quan ×2; `design.gear.r17.armor` Thái Ất Kim Tiên Hộ Giáp ×4 · Rèn bộ (92 bản ghi): `design.set.01.r17.head` Sát Tinh Quan ×2; `design.set.01.r17.cloak` Phi Tinh Phi Phong ×4 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r17` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r17` Thiên Trận Bàn ×16 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r17` Huyền Thiết Hộ Tâm Kính ×32; `design.phapbao.08.r17` Thiên Trận Bàn ×32 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r17/level1` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.02.r17/level2` Huyền Thiết Hộ Tâm Kính ×12 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r17` Hộ Tâm ×8; `design.chanvan.03.r17` Hồi Sinh Văn ×4. 

<a id="mat-tmb-monster-material-r17-essence"></a>
### Tinh Hoa · Thái Ất Lôi Trì — `tmb.monster.material.r17.essence`

**Nguồn SOURCE:** Thái Ất Lôi Trì (`hunt_r17`) / [bang_phach_giao](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bang_phach_giao) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R17 [hunt_r17/c10/leader/bich_lan_yeu_co](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r17-c10-leader-bich_lan_yeu_co) — điều kiện rare route, không phải drop; [bich_lan_yeu_co](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bich_lan_yeu_co) D16 candidate: 22.5% ×1; [am_ha_quy_tuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-am_ha_quy_tuong) D16 candidate: 22.5% ×1; [bang_phach_giao](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bang_phach_giao) D16 candidate: 15% ×1; [hunt_r17/c10/leader/bich_lan_yeu_co](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r17-c10-leader-bich_lan_yeu_co) D16 candidate: 22.5% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r17.pendant` Thái Ất Kim Tiên Ngọc Bội ×2; `design.gear.r17.ring` Thái Ất Kim Tiên Linh Giới ×2 · Nghiên cứu Pháp bảo (10 bản ghi): `design.phapbao.02.r17` Huyền Thiết Hộ Tâm Kính ×5; `design.phapbao.03.r17` Thanh Mộc Linh Bình ×21 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r17` Thanh Mộc Linh Bình ×8; `design.phapbao.05.r17` Phong Vũ Phiến ×8 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r17/level1` Thanh Mộc Linh Bình ×4; `design.phapbao.03.r17/level2` Thanh Mộc Linh Bình ×6 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r17` Hỏa Vân Ngọc ×2; `design.phu.02.r17` Hộ Thân Phù ×2 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r17` Hỏa Vân Ngọc ×9; `design.phu.02.r17` Hộ Thân Phù ×9 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r17` Thanh Linh ×4; `design.chanvan.11.r17` Thực Cốt ×4 · Rare-right / rèn hiếm (1 bản ghi): `R17` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r18-bone"></a>
### Yêu Cốt · Đại La Cốt Hải — `tmb.monster.material.r18.bone`

**Nguồn SOURCE:** Đại La Cốt Hải (`hunt_r18`) / [huyen_uyen_ma_quan](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyen_uyen_ma_quan) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [huyen_uyen_ma_quan](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyen_uyen_ma_quan) D16 candidate: 35% ×1; [hunt_r18/c10/leader/huyen_uyen_ma_quan](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r18-c10-leader-huyen_uyen_ma_quan) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r18.head` Đại La Kim Tiên Đạo Quan ×2; `design.gear.r18.armor` Đại La Kim Tiên Hộ Giáp ×4 · Rèn bộ (92 bản ghi): `design.set.01.r18.head` Sát Tinh Quan ×2; `design.set.01.r18.cloak` Phi Tinh Phi Phong ×4 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r18` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r18` Thiên Trận Bàn ×16 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r18` Huyền Thiết Hộ Tâm Kính ×32; `design.phapbao.08.r18` Thiên Trận Bàn ×32 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r18/level1` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.02.r18/level2` Huyền Thiết Hộ Tâm Kính ×12 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r18` Hộ Tâm ×8; `design.chanvan.03.r18` Hồi Sinh Văn ×4. 

<a id="mat-tmb-monster-material-r19-bone"></a>
### Yêu Cốt · Vạn Tiên Chiến Trường — `tmb.monster.material.r19.bone`

**Nguồn SOURCE:** Vạn Tiên Chiến Trường (`hunt_r19`) / [bat_tu_huyet_ma](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bat_tu_huyet_ma) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [bat_tu_huyet_ma](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bat_tu_huyet_ma) D16 candidate: 35% ×1; [hunt_r19/c10/leader/bat_tu_huyet_ma](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r19-c10-leader-bat_tu_huyet_ma) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r19.head` Tiên Vương Đạo Quan ×2; `design.gear.r19.armor` Tiên Vương Hộ Giáp ×4 · Rèn bộ (92 bản ghi): `design.set.01.r19.head` Sát Tinh Quan ×2; `design.set.01.r19.cloak` Phi Tinh Phi Phong ×4 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r19` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r19` Thiên Trận Bàn ×16 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r19` Huyền Thiết Hộ Tâm Kính ×32; `design.phapbao.08.r19` Thiên Trận Bàn ×32 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r19/level1` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.02.r19/level2` Huyền Thiết Hộ Tâm Kính ×12 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r19` Hộ Tâm ×8; `design.chanvan.03.r19` Hồi Sinh Văn ×4. 

<a id="mat-tmb-monster-material-r19-essence"></a>
### Tinh Hoa · Vạn Tiên Chiến Trường — `tmb.monster.material.r19.essence`

**Nguồn SOURCE:** Vạn Tiên Chiến Trường (`hunt_r19`) / [bat_tu_huyet_ma](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bat_tu_huyet_ma) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R19 [hunt_r19/c10/leader/bat_tu_huyet_ma](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r19-c10-leader-bat_tu_huyet_ma) — điều kiện rare route, không phải drop; [bat_tu_huyet_ma](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bat_tu_huyet_ma) D16 candidate: 15% ×1; [hunt_r19/c10/leader/bat_tu_huyet_ma](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r19-c10-leader-bat_tu_huyet_ma) D16 candidate: 15% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r19.pendant` Tiên Vương Ngọc Bội ×2; `design.gear.r19.ring` Tiên Vương Linh Giới ×2 · Nghiên cứu Pháp bảo (10 bản ghi): `design.phapbao.02.r19` Huyền Thiết Hộ Tâm Kính ×5; `design.phapbao.03.r19` Thanh Mộc Linh Bình ×21 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r19` Thanh Mộc Linh Bình ×8; `design.phapbao.05.r19` Phong Vũ Phiến ×8 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r19/level1` Thanh Mộc Linh Bình ×4; `design.phapbao.03.r19/level2` Thanh Mộc Linh Bình ×6 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r19` Hỏa Vân Ngọc ×2; `design.phu.02.r19` Hộ Thân Phù ×2 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r19` Hỏa Vân Ngọc ×9; `design.phu.02.r19` Hộ Thân Phù ×9 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r19` Thanh Linh ×4; `design.chanvan.11.r19` Thực Cốt ×4 · Rare-right / rèn hiếm (1 bản ghi): `R19` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r20-bone"></a>
### Yêu Cốt · Tiên Đế Di Cung — `tmb.monster.material.r20.bone`

**Nguồn SOURCE:** Tiên Đế Di Cung (`hunt_r20`) / [cuu_thien_phuong_hoang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cuu_thien_phuong_hoang) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [cuu_thien_phuong_hoang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cuu_thien_phuong_hoang) D16 candidate: 35% ×1.

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r20.head` Tiên Đế Đạo Quan ×2; `design.gear.r20.armor` Tiên Đế Hộ Giáp ×4 · Rèn bộ (92 bản ghi): `design.set.01.r20.head` Sát Tinh Quan ×2; `design.set.01.r20.cloak` Phi Tinh Phi Phong ×4 · Chế Pháp bảo (2 bản ghi): `design.phapbao.02.r20` Huyền Thiết Hộ Tâm Kính ×16; `design.phapbao.08.r20` Thiên Trận Bàn ×16 · Nghiên cứu Pháp bảo (2 bản ghi): `design.phapbao.02.r20` Huyền Thiết Hộ Tâm Kính ×32; `design.phapbao.08.r20` Thiên Trận Bàn ×32 · Tinh luyện Pháp bảo (10 bản ghi): `design.phapbao.02.r20/level1` Huyền Thiết Hộ Tâm Kính ×8; `design.phapbao.02.r20/level2` Huyền Thiết Hộ Tâm Kính ×12 · Khắc Chân Văn (7 bản ghi): `design.chanvan.02.r20` Hộ Tâm ×8; `design.chanvan.03.r20` Hồi Sinh Văn ×4. 

<a id="mat-tmb-monster-material-r20-essence"></a>
### Tinh Hoa · Tiên Đế Di Cung — `tmb.monster.material.r20.essence`

**Nguồn SOURCE:** Tiên Đế Di Cung (`hunt_r20`) / [cuu_thien_phuong_hoang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cuu_thien_phuong_hoang) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R20 [tmb.boss.u_minh_co_tien](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-u_minh_co_tien) — điều kiện rare route, không phải drop; [cuu_thien_phuong_hoang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cuu_thien_phuong_hoang) D16 candidate: 15% ×1; [tmb.boss.u_minh_co_tien](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-u_minh_co_tien) D16 candidate: 45% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r20.pendant` Tiên Đế Ngọc Bội ×2; `design.gear.r20.ring` Tiên Đế Linh Giới ×2 · Nghiên cứu Pháp bảo (10 bản ghi): `design.phapbao.02.r20` Huyền Thiết Hộ Tâm Kính ×5; `design.phapbao.03.r20` Thanh Mộc Linh Bình ×21 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r20` Thanh Mộc Linh Bình ×8; `design.phapbao.05.r20` Phong Vũ Phiến ×8 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r20/level1` Thanh Mộc Linh Bình ×4; `design.phapbao.03.r20/level2` Thanh Mộc Linh Bình ×6 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r20` Hỏa Vân Ngọc ×2; `design.phu.02.r20` Hộ Thân Phù ×2 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r20` Hỏa Vân Ngọc ×9; `design.phu.02.r20` Hộ Thân Phù ×9 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r20` Thanh Linh ×4; `design.chanvan.11.r20` Thực Cốt ×4 · Rare-right / rèn hiếm (1 bản ghi): `R20` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r21-essence"></a>
### Tinh Hoa · Thần Mạch Sơn — `tmb.monster.material.r21.essence`

**Nguồn SOURCE:** Thần Mạch Sơn (`hunt_r21`) / [huyet_nguyet_quy_vuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyet_nguyet_quy_vuong) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R21 [hunt_r21/c10/leader/van_kiem_co_ve](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r21-c10-leader-van_kiem_co_ve) — điều kiện rare route, không phải drop; [huyet_nguyet_quy_vuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyet_nguyet_quy_vuong) D16 candidate: 35% ×1; [van_kiem_co_ve](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-van_kiem_co_ve) D16 candidate: 52.5% ×1; [hunt_r21/c10/leader/van_kiem_co_ve](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r21-c10-leader-van_kiem_co_ve) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r21.pendant` Thần Nhân Ngọc Bội ×3; `design.gear.r21.ring` Thần Nhân Linh Giới ×3 · Nghiên cứu Pháp bảo (11 bản ghi): `design.phapbao.02.r21` Huyền Thiết Hộ Tâm Kính ×6; `design.phapbao.03.r21` Thanh Mộc Linh Bình ×30 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r21` Thanh Mộc Linh Bình ×12; `design.phapbao.05.r21` Phong Vũ Phiến ×12 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r21/level1` Thanh Mộc Linh Bình ×6; `design.phapbao.03.r21/level2` Thanh Mộc Linh Bình ×9 · Chế Phù (12 bản ghi): `design.phu.01.r21` Hỏa Vân Ngọc ×3; `design.phu.02.r21` Hộ Thân Phù ×3 · Nghiên cứu Phù (12 bản ghi): `design.phu.01.r21` Hỏa Vân Ngọc ×12; `design.phu.02.r21` Hộ Thân Phù ×12 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r21` Thanh Linh ×6; `design.chanvan.11.r21` Thực Cốt ×6 · Rare-right / rèn hiếm (1 bản ghi): `R21` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r22-bone"></a>
### Yêu Cốt · Chân Thần Cổ Thành — `tmb.monster.material.r22.bone`

**Nguồn SOURCE:** Chân Thần Cổ Thành (`hunt_r22`) / [hu_khong_thien_chu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hu_khong_thien_chu) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [hac_nhat_ma_vuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_nhat_ma_vuong) D16 candidate: 52.5% ×1; [cuu_u_thi_hoang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cuu_u_thi_hoang) D16 candidate: 52.5% ×1; [hu_khong_thien_chu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hu_khong_thien_chu) D16 candidate: 35% ×1; [hunt_r22/c10/leader/hac_nhat_ma_vuong](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r22-c10-leader-hac_nhat_ma_vuong) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r22.head` Chân Thần Đạo Quan ×3; `design.gear.r22.armor` Chân Thần Hộ Giáp ×6 · Rèn bộ (96 bản ghi): `design.set.01.r22.head` Sát Tinh Quan ×3; `design.set.01.r22.cloak` Phi Tinh Phi Phong ×6 · Chế Pháp bảo (3 bản ghi): `design.phapbao.02.r22` Huyền Thiết Hộ Tâm Kính ×24; `design.phapbao.12.r22` Hỗn Nguyên Thần Châu ×24 · Nghiên cứu Pháp bảo (3 bản ghi): `design.phapbao.02.r22` Huyền Thiết Hộ Tâm Kính ×48; `design.phapbao.12.r22` Hỗn Nguyên Thần Châu ×48 · Tinh luyện Pháp bảo (15 bản ghi): `design.phapbao.02.r22/level1` Huyền Thiết Hộ Tâm Kính ×12; `design.phapbao.02.r22/level2` Huyền Thiết Hộ Tâm Kính ×18 · Khắc Chân Văn (8 bản ghi): `design.chanvan.02.r22` Hộ Tâm ×12; `design.chanvan.03.r22` Hồi Sinh Văn ×6. 

<a id="mat-tmb-monster-material-r22-essence"></a>
### Tinh Hoa · Chân Thần Cổ Thành — `tmb.monster.material.r22.essence`

**Nguồn SOURCE:** Chân Thần Cổ Thành (`hunt_r22`) / [hu_khong_thien_chu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hu_khong_thien_chu) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R22 [hunt_r22/c10/leader/hac_nhat_ma_vuong](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r22-c10-leader-hac_nhat_ma_vuong) — điều kiện rare route, không phải drop; [hac_nhat_ma_vuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_nhat_ma_vuong) D16 candidate: 22.5% ×1; [cuu_u_thi_hoang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cuu_u_thi_hoang) D16 candidate: 22.5% ×1; [hu_khong_thien_chu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hu_khong_thien_chu) D16 candidate: 15% ×1; [hunt_r22/c10/leader/hac_nhat_ma_vuong](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r22-c10-leader-hac_nhat_ma_vuong) D16 candidate: 22.5% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r22.pendant` Chân Thần Ngọc Bội ×3; `design.gear.r22.ring` Chân Thần Linh Giới ×3 · Nghiên cứu Pháp bảo (11 bản ghi): `design.phapbao.02.r22` Huyền Thiết Hộ Tâm Kính ×6; `design.phapbao.03.r22` Thanh Mộc Linh Bình ×30 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r22` Thanh Mộc Linh Bình ×12; `design.phapbao.05.r22` Phong Vũ Phiến ×12 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r22/level1` Thanh Mộc Linh Bình ×6; `design.phapbao.03.r22/level2` Thanh Mộc Linh Bình ×9 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r22` Hỏa Vân Ngọc ×3; `design.phu.02.r22` Hộ Thân Phù ×3 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r22` Hỏa Vân Ngọc ×12; `design.phu.02.r22` Hộ Thân Phù ×12 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r22` Thanh Linh ×6; `design.chanvan.11.r22` Thực Cốt ×6 · Rare-right / rèn hiếm (1 bản ghi): `R22` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r23-bone"></a>
### Yêu Cốt · Tinh Hà Thần Vực — `tmb.monster.material.r23.bone`

**Nguồn SOURCE:** Tinh Hà Thần Vực (`hunt_r23`) / [hu_khong_linh_mieu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hu_khong_linh_mieu) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [hu_khong_linh_mieu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hu_khong_linh_mieu) D16 candidate: 35% ×1; [thai_duong_kim_o](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-thai_duong_kim_o) D16 candidate: 52.5% ×1; [hunt_r23/c10/leader/thai_duong_kim_o](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r23-c10-leader-thai_duong_kim_o) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r23.head` Thiên Thần Đạo Quan ×3; `design.gear.r23.armor` Thiên Thần Hộ Giáp ×6 · Rèn bộ (96 bản ghi): `design.set.01.r23.head` Sát Tinh Quan ×3; `design.set.01.r23.cloak` Phi Tinh Phi Phong ×6 · Chế Pháp bảo (3 bản ghi): `design.phapbao.02.r23` Huyền Thiết Hộ Tâm Kính ×24; `design.phapbao.12.r23` Hỗn Nguyên Thần Châu ×24 · Nghiên cứu Pháp bảo (3 bản ghi): `design.phapbao.02.r23` Huyền Thiết Hộ Tâm Kính ×48; `design.phapbao.12.r23` Hỗn Nguyên Thần Châu ×48 · Tinh luyện Pháp bảo (15 bản ghi): `design.phapbao.02.r23/level1` Huyền Thiết Hộ Tâm Kính ×12; `design.phapbao.02.r23/level2` Huyền Thiết Hộ Tâm Kính ×18 · Khắc Chân Văn (8 bản ghi): `design.chanvan.02.r23` Hộ Tâm ×12; `design.chanvan.03.r23` Hồi Sinh Văn ×6. 

<a id="mat-tmb-monster-material-r23-essence"></a>
### Tinh Hoa · Tinh Hà Thần Vực — `tmb.monster.material.r23.essence`

**Nguồn SOURCE:** Tinh Hà Thần Vực (`hunt_r23`) / [hu_khong_linh_mieu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hu_khong_linh_mieu) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R23 [hunt_r23/c10/leader/thai_duong_kim_o](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r23-c10-leader-thai_duong_kim_o) — điều kiện rare route, không phải drop; [hu_khong_linh_mieu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hu_khong_linh_mieu) D16 candidate: 15% ×1; [thai_duong_kim_o](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-thai_duong_kim_o) D16 candidate: 22.5% ×1; [hunt_r23/c10/leader/thai_duong_kim_o](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r23-c10-leader-thai_duong_kim_o) D16 candidate: 22.5% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r23.pendant` Thiên Thần Ngọc Bội ×3; `design.gear.r23.ring` Thiên Thần Linh Giới ×3 · Nghiên cứu Pháp bảo (11 bản ghi): `design.phapbao.02.r23` Huyền Thiết Hộ Tâm Kính ×6; `design.phapbao.03.r23` Thanh Mộc Linh Bình ×30 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r23` Thanh Mộc Linh Bình ×12; `design.phapbao.05.r23` Phong Vũ Phiến ×12 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r23/level1` Thanh Mộc Linh Bình ×6; `design.phapbao.03.r23/level2` Thanh Mộc Linh Bình ×9 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r23` Hỏa Vân Ngọc ×3; `design.phu.02.r23` Hộ Thân Phù ×3 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r23` Hỏa Vân Ngọc ×12; `design.phu.02.r23` Hộ Thân Phù ×12 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r23` Thanh Linh ×6; `design.chanvan.11.r23` Thực Cốt ×6 · Rare-right / rèn hiếm (1 bản ghi): `R23` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r24-bone"></a>
### Yêu Cốt · Thiên Quân Cấm Uyên — `tmb.monster.material.r24.bone`

**Nguồn SOURCE:** Thiên Quân Cấm Uyên (`hunt_r24`) / [hon_don_hung_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_don_hung_thu) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [hon_don_hung_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_don_hung_thu) D16 candidate: 35% ×1; [hunt_r24/c10/leader/hon_don_hung_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r24-c10-leader-hon_don_hung_thu) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r24.head` Thần Quân Đạo Quan ×3; `design.gear.r24.armor` Thần Quân Hộ Giáp ×6 · Rèn bộ (96 bản ghi): `design.set.01.r24.head` Sát Tinh Quan ×3; `design.set.01.r24.cloak` Phi Tinh Phi Phong ×6 · Chế Pháp bảo (3 bản ghi): `design.phapbao.02.r24` Huyền Thiết Hộ Tâm Kính ×24; `design.phapbao.12.r24` Hỗn Nguyên Thần Châu ×24 · Nghiên cứu Pháp bảo (3 bản ghi): `design.phapbao.02.r24` Huyền Thiết Hộ Tâm Kính ×48; `design.phapbao.12.r24` Hỗn Nguyên Thần Châu ×48 · Tinh luyện Pháp bảo (15 bản ghi): `design.phapbao.02.r24/level1` Huyền Thiết Hộ Tâm Kính ×12; `design.phapbao.02.r24/level2` Huyền Thiết Hộ Tâm Kính ×18 · Khắc Chân Văn (8 bản ghi): `design.chanvan.02.r24` Hộ Tâm ×12; `design.chanvan.03.r24` Hồi Sinh Văn ×6. 

<a id="mat-tmb-monster-material-r24-essence"></a>
### Tinh Hoa · Thiên Quân Cấm Uyên — `tmb.monster.material.r24.essence`

**Nguồn SOURCE:** Thiên Quân Cấm Uyên (`hunt_r24`) / [hon_don_hung_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_don_hung_thu) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R24 [hunt_r24/c10/leader/hon_don_hung_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r24-c10-leader-hon_don_hung_thu) — điều kiện rare route, không phải drop; [hon_don_hung_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_don_hung_thu) D16 candidate: 15% ×1; [hunt_r24/c10/leader/hon_don_hung_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r24-c10-leader-hon_don_hung_thu) D16 candidate: 15% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r24.pendant` Thần Quân Ngọc Bội ×3; `design.gear.r24.ring` Thần Quân Linh Giới ×3 · Nghiên cứu Pháp bảo (11 bản ghi): `design.phapbao.02.r24` Huyền Thiết Hộ Tâm Kính ×6; `design.phapbao.03.r24` Thanh Mộc Linh Bình ×30 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r24` Thanh Mộc Linh Bình ×12; `design.phapbao.05.r24` Phong Vũ Phiến ×12 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r24/level1` Thanh Mộc Linh Bình ×6; `design.phapbao.03.r24/level2` Thanh Mộc Linh Bình ×9 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r24` Hỏa Vân Ngọc ×3; `design.phu.02.r24` Hộ Thân Phù ×3 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r24` Hỏa Vân Ngọc ×12; `design.phu.02.r24` Hộ Thân Phù ×12 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r24` Thanh Linh ×6; `design.chanvan.11.r24` Thực Cốt ×6 · Rare-right / rèn hiếm (1 bản ghi): `R24` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r25-bone"></a>
### Yêu Cốt · Thần Vương Chiến Địa — `tmb.monster.material.r25.bone`

**Nguồn SOURCE:** Thần Vương Chiến Địa (`hunt_r25`) / [cuu_u_yeu_ton](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cuu_u_yeu_ton) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [van_cot_huyet_ho](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-van_cot_huyet_ho) D16 candidate: 52.5% ×1; [cuu_u_yeu_ton](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cuu_u_yeu_ton) D16 candidate: 35% ×1; [hunt_r25/c10/leader/van_cot_huyet_ho](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r25-c10-leader-van_cot_huyet_ho) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r25.head` Thần Vương Đạo Quan ×3; `design.gear.r25.armor` Thần Vương Hộ Giáp ×6 · Rèn bộ (96 bản ghi): `design.set.01.r25.head` Sát Tinh Quan ×3; `design.set.01.r25.cloak` Phi Tinh Phi Phong ×6 · Chế Pháp bảo (3 bản ghi): `design.phapbao.02.r25` Huyền Thiết Hộ Tâm Kính ×24; `design.phapbao.12.r25` Hỗn Nguyên Thần Châu ×24 · Nghiên cứu Pháp bảo (3 bản ghi): `design.phapbao.02.r25` Huyền Thiết Hộ Tâm Kính ×48; `design.phapbao.12.r25` Hỗn Nguyên Thần Châu ×48 · Tinh luyện Pháp bảo (15 bản ghi): `design.phapbao.02.r25/level1` Huyền Thiết Hộ Tâm Kính ×12; `design.phapbao.02.r25/level2` Huyền Thiết Hộ Tâm Kính ×18 · Khắc Chân Văn (8 bản ghi): `design.chanvan.02.r25` Hộ Tâm ×12; `design.chanvan.03.r25` Hồi Sinh Văn ×6. 

<a id="mat-tmb-monster-material-r25-essence"></a>
### Tinh Hoa · Thần Vương Chiến Địa — `tmb.monster.material.r25.essence`

**Nguồn SOURCE:** Thần Vương Chiến Địa (`hunt_r25`) / [cuu_u_yeu_ton](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cuu_u_yeu_ton) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R25 [hunt_r25/c10/leader/van_cot_huyet_ho](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r25-c10-leader-van_cot_huyet_ho) — điều kiện rare route, không phải drop; [van_cot_huyet_ho](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-van_cot_huyet_ho) D16 candidate: 22.5% ×1; [cuu_u_yeu_ton](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cuu_u_yeu_ton) D16 candidate: 15% ×1; [hunt_r25/c10/leader/van_cot_huyet_ho](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r25-c10-leader-van_cot_huyet_ho) D16 candidate: 22.5% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r25.pendant` Thần Vương Ngọc Bội ×3; `design.gear.r25.ring` Thần Vương Linh Giới ×3 · Nghiên cứu Pháp bảo (11 bản ghi): `design.phapbao.02.r25` Huyền Thiết Hộ Tâm Kính ×6; `design.phapbao.03.r25` Thanh Mộc Linh Bình ×30 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r25` Thanh Mộc Linh Bình ×12; `design.phapbao.05.r25` Phong Vũ Phiến ×12 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r25/level1` Thanh Mộc Linh Bình ×6; `design.phapbao.03.r25/level2` Thanh Mộc Linh Bình ×9 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r25` Hỏa Vân Ngọc ×3; `design.phu.02.r25` Hộ Thân Phù ×3 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r25` Hỏa Vân Ngọc ×12; `design.phu.02.r25` Hộ Thân Phù ×12 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r25` Thanh Linh ×6; `design.chanvan.11.r25` Thực Cốt ×6 · Rare-right / rèn hiếm (1 bản ghi): `R25` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r26-bone"></a>
### Yêu Cốt · Hỗn Nguyên Thần Hải — `tmb.monster.material.r26.bone`

**Nguồn SOURCE:** Hỗn Nguyên Thần Hải (`hunt_r26`) / [cuu_u_huyet_hat](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cuu_u_huyet_hat) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [cuu_u_huyet_hat](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-cuu_u_huyet_hat) D16 candidate: 35% ×1.

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r26.head` Thần Hoàng Đạo Quan ×3; `design.gear.r26.armor` Thần Hoàng Hộ Giáp ×6 · Rèn bộ (96 bản ghi): `design.set.01.r26.head` Sát Tinh Quan ×3; `design.set.01.r26.cloak` Phi Tinh Phi Phong ×6 · Chế Pháp bảo (3 bản ghi): `design.phapbao.02.r26` Huyền Thiết Hộ Tâm Kính ×24; `design.phapbao.12.r26` Hỗn Nguyên Thần Châu ×24 · Nghiên cứu Pháp bảo (3 bản ghi): `design.phapbao.02.r26` Huyền Thiết Hộ Tâm Kính ×48; `design.phapbao.12.r26` Hỗn Nguyên Thần Châu ×48 · Tinh luyện Pháp bảo (15 bản ghi): `design.phapbao.02.r26/level1` Huyền Thiết Hộ Tâm Kính ×12; `design.phapbao.02.r26/level2` Huyền Thiết Hộ Tâm Kính ×18 · Khắc Chân Văn (8 bản ghi): `design.chanvan.02.r26` Hộ Tâm ×12; `design.chanvan.03.r26` Hồi Sinh Văn ×6. 

<a id="mat-tmb-monster-material-r26-essence"></a>
### Tinh Hoa · Hỗn Nguyên Thần Hải — `tmb.monster.material.r26.essence`

**Nguồn SOURCE:** Hỗn Nguyên Thần Hải (`hunt_r26`) / [hu_khong_yeu_lien](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hu_khong_yeu_lien) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R26 [hunt_r26/c10/leader/hu_khong_yeu_lien](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r26-c10-leader-hu_khong_yeu_lien) — điều kiện rare route, không phải drop; [hu_khong_yeu_lien](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hu_khong_yeu_lien) D16 candidate: 35% ×1; [hunt_r26/c10/leader/hu_khong_yeu_lien](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r26-c10-leader-hu_khong_yeu_lien) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r26.pendant` Thần Hoàng Ngọc Bội ×3; `design.gear.r26.ring` Thần Hoàng Linh Giới ×3 · Nghiên cứu Pháp bảo (11 bản ghi): `design.phapbao.02.r26` Huyền Thiết Hộ Tâm Kính ×7; `design.phapbao.03.r26` Thanh Mộc Linh Bình ×31 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r26` Thanh Mộc Linh Bình ×12; `design.phapbao.05.r26` Phong Vũ Phiến ×12 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r26/level1` Thanh Mộc Linh Bình ×6; `design.phapbao.03.r26/level2` Thanh Mộc Linh Bình ×9 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r26` Hỏa Vân Ngọc ×3; `design.phu.02.r26` Hộ Thân Phù ×3 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r26` Hỏa Vân Ngọc ×13; `design.phu.02.r26` Hộ Thân Phù ×13 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r26` Thanh Linh ×6; `design.chanvan.11.r26` Thực Cốt ×6 · Rare-right / rèn hiếm (1 bản ghi): `R26` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r27-bone"></a>
### Yêu Cốt · Thần Đế Cổ Mộ — `tmb.monster.material.r27.bone`

**Nguồn SOURCE:** Thần Đế Cổ Mộ (`hunt_r27`) / [diet_gioi_ma_su](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-diet_gioi_ma_su) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [diet_gioi_ma_su](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-diet_gioi_ma_su) D16 candidate: 35% ×1; [thai_co_co_hoang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-thai_co_co_hoang) D16 candidate: 52.5% ×1; [hunt_r27/c10/leader/thai_co_co_hoang](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r27-c10-leader-thai_co_co_hoang) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r27.head` Thần Đế Đạo Quan ×3; `design.gear.r27.armor` Thần Đế Hộ Giáp ×6 · Rèn bộ (96 bản ghi): `design.set.01.r27.head` Sát Tinh Quan ×3; `design.set.01.r27.cloak` Phi Tinh Phi Phong ×6 · Chế Pháp bảo (3 bản ghi): `design.phapbao.02.r27` Huyền Thiết Hộ Tâm Kính ×24; `design.phapbao.12.r27` Hỗn Nguyên Thần Châu ×24 · Nghiên cứu Pháp bảo (3 bản ghi): `design.phapbao.02.r27` Huyền Thiết Hộ Tâm Kính ×48; `design.phapbao.12.r27` Hỗn Nguyên Thần Châu ×48 · Tinh luyện Pháp bảo (15 bản ghi): `design.phapbao.02.r27/level1` Huyền Thiết Hộ Tâm Kính ×12; `design.phapbao.02.r27/level2` Huyền Thiết Hộ Tâm Kính ×18 · Khắc Chân Văn (8 bản ghi): `design.chanvan.02.r27` Hộ Tâm ×12; `design.chanvan.03.r27` Hồi Sinh Văn ×6. 

<a id="mat-tmb-monster-material-r27-essence"></a>
### Tinh Hoa · Thần Đế Cổ Mộ — `tmb.monster.material.r27.essence`

**Nguồn SOURCE:** Thần Đế Cổ Mộ (`hunt_r27`) / [diet_gioi_ma_su](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-diet_gioi_ma_su) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R27 [hunt_r27/c10/leader/thai_co_co_hoang](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r27-c10-leader-thai_co_co_hoang) — điều kiện rare route, không phải drop; [diet_gioi_ma_su](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-diet_gioi_ma_su) D16 candidate: 15% ×1; [thai_co_co_hoang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-thai_co_co_hoang) D16 candidate: 22.5% ×1; [hunt_r27/c10/leader/thai_co_co_hoang](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r27-c10-leader-thai_co_co_hoang) D16 candidate: 22.5% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r27.pendant` Thần Đế Ngọc Bội ×3; `design.gear.r27.ring` Thần Đế Linh Giới ×3 · Nghiên cứu Pháp bảo (11 bản ghi): `design.phapbao.02.r27` Huyền Thiết Hộ Tâm Kính ×7; `design.phapbao.03.r27` Thanh Mộc Linh Bình ×31 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r27` Thanh Mộc Linh Bình ×12; `design.phapbao.05.r27` Phong Vũ Phiến ×12 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r27/level1` Thanh Mộc Linh Bình ×6; `design.phapbao.03.r27/level2` Thanh Mộc Linh Bình ×9 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r27` Hỏa Vân Ngọc ×3; `design.phu.02.r27` Hộ Thân Phù ×3 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r27` Hỏa Vân Ngọc ×13; `design.phu.02.r27` Hộ Thân Phù ×13 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r27` Thanh Linh ×6; `design.chanvan.11.r27` Thực Cốt ×6 · Rare-right / rèn hiếm (1 bản ghi): `R27` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r28-bone"></a>
### Yêu Cốt · Vô Tướng Thần Vực — `tmb.monster.material.r28.bone`

**Nguồn SOURCE:** Vô Tướng Thần Vực (`hunt_r28`) / [hon_nguyen_lan_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_nguyen_lan_thu) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [hon_nguyen_lan_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_nguyen_lan_thu) D16 candidate: 35% ×1; [hon_don_co_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_don_co_thu) D16 candidate: 52.5% ×1; [hunt_r28/c10/leader/hon_don_co_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r28-c10-leader-hon_don_co_thu) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (7 bản ghi): `design.gear.r28.head` Thần Tôn Đạo Quan ×3; `design.gear.r28.armor` Thần Tôn Hộ Giáp ×6 · Rèn bộ (96 bản ghi): `design.set.01.r28.head` Sát Tinh Quan ×3; `design.set.01.r28.cloak` Phi Tinh Phi Phong ×6 · Chế Pháp bảo (3 bản ghi): `design.phapbao.02.r28` Huyền Thiết Hộ Tâm Kính ×24; `design.phapbao.12.r28` Hỗn Nguyên Thần Châu ×24 · Nghiên cứu Pháp bảo (3 bản ghi): `design.phapbao.02.r28` Huyền Thiết Hộ Tâm Kính ×48; `design.phapbao.12.r28` Hỗn Nguyên Thần Châu ×48 · Tinh luyện Pháp bảo (15 bản ghi): `design.phapbao.02.r28/level1` Huyền Thiết Hộ Tâm Kính ×12; `design.phapbao.02.r28/level2` Huyền Thiết Hộ Tâm Kính ×18 · Khắc Chân Văn (8 bản ghi): `design.chanvan.02.r28` Hộ Tâm ×12; `design.chanvan.03.r28` Hồi Sinh Văn ×6. 

<a id="mat-tmb-monster-material-r28-essence"></a>
### Tinh Hoa · Vô Tướng Thần Vực — `tmb.monster.material.r28.essence`

**Nguồn SOURCE:** Vô Tướng Thần Vực (`hunt_r28`) / [hon_nguyen_lan_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_nguyen_lan_thu) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R28 [hunt_r28/c10/leader/hon_don_co_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r28-c10-leader-hon_don_co_thu) — điều kiện rare route, không phải drop; [hon_nguyen_lan_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_nguyen_lan_thu) D16 candidate: 15% ×1; [hon_don_co_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_don_co_thu) D16 candidate: 22.5% ×1; [hunt_r28/c10/leader/hon_don_co_thu](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r28-c10-leader-hon_don_co_thu) D16 candidate: 22.5% ×1.

**Công dụng:** Rèn thường (2 bản ghi): `design.gear.r28.pendant` Thần Tôn Ngọc Bội ×3; `design.gear.r28.ring` Thần Tôn Linh Giới ×3 · Nghiên cứu Pháp bảo (11 bản ghi): `design.phapbao.02.r28` Huyền Thiết Hộ Tâm Kính ×7; `design.phapbao.03.r28` Thanh Mộc Linh Bình ×31 · Chế Pháp bảo (7 bản ghi): `design.phapbao.03.r28` Thanh Mộc Linh Bình ×12; `design.phapbao.05.r28` Phong Vũ Phiến ×12 · Tinh luyện Pháp bảo (35 bản ghi): `design.phapbao.03.r28/level1` Thanh Mộc Linh Bình ×6; `design.phapbao.03.r28/level2` Thanh Mộc Linh Bình ×9 · Chế Phù (12 bản ghi, 1 HOLD): `design.phu.01.r28` Hỏa Vân Ngọc ×3; `design.phu.02.r28` Hộ Thân Phù ×3 · Nghiên cứu Phù (12 bản ghi, 1 HOLD): `design.phu.01.r28` Hỏa Vân Ngọc ×13; `design.phu.02.r28` Hộ Thân Phù ×13 · Khắc Chân Văn (3 bản ghi): `design.chanvan.07.r28` Thanh Linh ×6; `design.chanvan.11.r28` Thực Cốt ×6 · Rare-right / rèn hiếm (1 bản ghi): `R28` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tmb-monster-material-r29-bone"></a>
### Yêu Cốt · Hỗn Độn Biên Hoang — `tmb.monster.material.r29.bone`

**Nguồn SOURCE:** Hỗn Độn Biên Hoang (`hunt_r29`) / [vo_tuong_yeu_long](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-vo_tuong_yeu_long) finite win: 35% ×1; Sáng Thế Thiên Khuyết (`hunt_r30`) / [vo_tuong_yeu_long](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-vo_tuong_yeu_long) finite win: 35% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** [vo_tuong_yeu_long](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-vo_tuong_yeu_long) D16 candidate: 35% ×1; [hon_don_yeu_thanh](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_don_yeu_thanh) D16 candidate: 52.5% ×1; [hon_nguyen_ma_than](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_nguyen_ma_than) D16 candidate: 52.5% ×1; [tmb.boss.cuu_tieu_kiep_long](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-cuu_tieu_kiep_long) D16 candidate: 100% ×1; [tmb.boss.bat_diet_huyet_ma_ton](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-bat_diet_huyet_ma_ton) D16 candidate: 35% ×1; [hunt_r29/c10/leader/hon_don_yeu_thanh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r29-c10-leader-hon_don_yeu_thanh) D16 candidate guarantee ×1 (KHÔNG hiện hành).

**Công dụng:** Rèn thường (14 bản ghi): `design.gear.r29.head` Hỗn Độn Thần Đạo Quan ×3; `design.gear.r29.armor` Hỗn Độn Thần Hộ Giáp ×6 · Rèn bộ (192 bản ghi): `design.set.01.r29.head` Sát Tinh Quan ×3; `design.set.01.r29.cloak` Phi Tinh Phi Phong ×6 · Chế Pháp bảo (6 bản ghi): `design.phapbao.02.r29` Huyền Thiết Hộ Tâm Kính ×24; `design.phapbao.02.r30` Huyền Thiết Hộ Tâm Kính ×24 · Nghiên cứu Pháp bảo (6 bản ghi): `design.phapbao.02.r29` Huyền Thiết Hộ Tâm Kính ×48; `design.phapbao.02.r30` Huyền Thiết Hộ Tâm Kính ×48 · Tinh luyện Pháp bảo (30 bản ghi): `design.phapbao.02.r29/level1` Huyền Thiết Hộ Tâm Kính ×12; `design.phapbao.02.r29/level2` Huyền Thiết Hộ Tâm Kính ×18 · Khắc Chân Văn (16 bản ghi): `design.chanvan.02.r29` Hộ Tâm ×12; `design.chanvan.02.r30` Hộ Tâm ×12. 

<a id="mat-tmb-monster-material-r29-essence"></a>
### Tinh Hoa · Hỗn Độn Biên Hoang — `tmb.monster.material.r29.essence`

**Nguồn SOURCE:** Hỗn Độn Biên Hoang (`hunt_r29`) / [vo_tuong_yeu_long](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-vo_tuong_yeu_long) finite win: 15% ×1; Sáng Thế Thiên Khuyết (`hunt_r30`) / [vo_tuong_yeu_long](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-vo_tuong_yeu_long) finite win: 15% ×1. **Candidate / điều kiện rare-right (không cấp quyền):** R29 [hunt_r29/c10/leader/hon_don_yeu_thanh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r29-c10-leader-hon_don_yeu_thanh) — điều kiện rare route, không phải drop; R30 [tmb.boss.cuu_tieu_kiep_long](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-cuu_tieu_kiep_long) — điều kiện rare route, không phải drop; R30 [tmb.boss.bat_diet_huyet_ma_ton](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-bat_diet_huyet_ma_ton) — điều kiện rare route, không phải drop; R30 [tmb.boss.thai_so_phap_tac_de](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-thai_so_phap_tac_de) — điều kiện rare route, không phải drop; [vo_tuong_yeu_long](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-vo_tuong_yeu_long) D16 candidate: 15% ×1; [hon_don_yeu_thanh](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_don_yeu_thanh) D16 candidate: 22.5% ×1; [hon_nguyen_ma_than](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hon_nguyen_ma_than) D16 candidate: 22.5% ×1; [tmb.boss.cuu_tieu_kiep_long](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-cuu_tieu_kiep_long) D16 candidate: 25% ×1; [tmb.boss.thai_so_phap_tac_de](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-thai_so_phap_tac_de) D16 candidate: 45% ×1; [hunt_r29/c10/leader/hon_don_yeu_thanh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r29-c10-leader-hon_don_yeu_thanh) D16 candidate: 22.5% ×1.

**Công dụng:** Rèn thường (4 bản ghi): `design.gear.r29.pendant` Hỗn Độn Thần Ngọc Bội ×3; `design.gear.r29.ring` Hỗn Độn Thần Linh Giới ×3 · Nghiên cứu Pháp bảo (22 bản ghi): `design.phapbao.02.r29` Huyền Thiết Hộ Tâm Kính ×7; `design.phapbao.02.r30` Huyền Thiết Hộ Tâm Kính ×7 · Chế Pháp bảo (14 bản ghi): `design.phapbao.03.r29` Thanh Mộc Linh Bình ×12; `design.phapbao.03.r30` Thanh Mộc Linh Bình ×12 · Tinh luyện Pháp bảo (70 bản ghi): `design.phapbao.03.r29/level1` Thanh Mộc Linh Bình ×6; `design.phapbao.03.r29/level2` Thanh Mộc Linh Bình ×9 · Chế Phù (24 bản ghi, 2 HOLD): `design.phu.01.r29` Hỏa Vân Ngọc ×3; `design.phu.01.r30` Hỏa Vân Ngọc ×3 · Nghiên cứu Phù (24 bản ghi, 2 HOLD): `design.phu.01.r29` Hỏa Vân Ngọc ×13; `design.phu.01.r30` Hỏa Vân Ngọc ×13 · Khắc Chân Văn (6 bản ghi): `design.chanvan.07.r29` Thanh Linh ×6; `design.chanvan.07.r30` Thanh Linh ×6 · Rare-right / rèn hiếm (2 bản ghi): `R29` Chase ingredient [forge/học/bản vẽ/paid gate]; `R30` Chase ingredient [forge/học/bản vẽ/paid gate]. 

<a id="mat-tu_van_thao"></a>
### Tử Vân Thảo — `tu_van_thao`

**Nguồn SOURCE:** Bạch Thạch Khê (`bach_thach_khe`) finite victory: ×2 cơ sở × yield D1–5. 

**Công dụng:** Manifest cửa Luyện Thể (3 bản ghi): `R04→R05` Chủ liệu ×12 [kiểm tra gate/consumer]; `R05→R06` Chủ liệu ×16 [kiểm tra gate/consumer]. 

<a id="mat-yeu_dan"></a>
### Yêu Đan — `yeu_dan`

**Nguồn SOURCE:** [thanh_lang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-thanh_lang) HP0 tại Thanh Trúc Lâm L1: 3% ×1; [hac_lang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lang) HP0 tại Thanh Trúc Lâm L1: 8% ×1; Hắc Phong Cốc (`hac_phong_coc`) finite victory: ×2 cơ sở × yield D1–5. **Candidate / điều kiện rare-right (không cấp quyền):** R01 [tmb.boss.thiet_giap_son_vien](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-thiet_giap_son_vien) — điều kiện rare route, không phải drop; R01 [tmb.boss.xich_viem_lang_vuong](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-xich_viem_lang_vuong) — điều kiện rare route, không phải drop; R01 [tmb.boss.bach_doc_chu_hau](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-bach_doc_chu_hau) — điều kiện rare route, không phải drop; R02 [hunt_r02/c10/leader/thiet_boi_hung](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r02-c10-leader-thiet_boi_hung) — điều kiện rare route, không phải drop; [thanh_lang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-thanh_lang) D16 candidate: 3% ×1; [hac_lang](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lang) D16 candidate: 8% ×1; [huyet_lang_dau_dan](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-huyet_lang_dau_dan) D16 candidate: 20% ×1; [hac_lang_vuong](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-hac_lang_vuong) D16 candidate: 100% ×1; [bich_thuy_xa](TMB_PVE_MONSTER_ENCYCLOPEDIA.md#sp-bich_thuy_xa) D16 candidate: 8% ×1; [tmb.boss.xich_viem_lang_vuong](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-xich_viem_lang_vuong) D16 candidate: 35% ×1; [tmb.boss.bach_doc_chu_hau](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-bach_doc_chu_hau) D16 candidate: 100% ×3.

**Công dụng:** Rèn thường (6 bản ghi): `design.gear.r01.pendant` Phàm Nhân Ngọc Bội ×1; `design.gear.r01.ring` Phàm Nhân Linh Giới ×1 · Nghiên cứu Pháp bảo (3 bản ghi): `design.phapbao.02.r02` Huyền Thiết Hộ Tâm Kính ×2; `design.phapbao.03.r02` Thanh Mộc Linh Bình ×10 · Chế Pháp bảo (1 bản ghi): `design.phapbao.03.r02` Thanh Mộc Linh Bình ×4 · Tinh luyện Pháp bảo (5 bản ghi): `design.phapbao.03.r02/level1` Thanh Mộc Linh Bình ×2; `design.phapbao.03.r02/level2` Thanh Mộc Linh Bình ×3 · Chế Phù (7 bản ghi): `design.phu.01.r01` Hỏa Vân Ngọc ×2; `design.phu.01.r02` Hỏa Vân Ngọc ×1 · Nghiên cứu Phù (7 bản ghi): `design.phu.01.r01` Hỏa Vân Ngọc ×6; `design.phu.01.r02` Hỏa Vân Ngọc ×4 · Rare-right / rèn hiếm (2 bản ghi): `R01` Chase ingredient [forge/học/bản vẽ/paid gate]; `R02` Chase ingredient [forge/học/bản vẽ/paid gate]. 

## Kết quả và giới hạn

76 material IDs tra ngược (gồm 10 crystal/ward, candidate và rare-route ingredient), 72 có nguồn rơi/source khai báo trong tập kiểm tra, 4 chưa có rơi trực tiếp xác nhận, 76 có ít nhất một BOM/manifest/consumer match; 0 chưa có match: không. 0 tên hiển thị chưa xác nhận dùng exact ID thay tên: không.  Không đếm duplicate material key giữa route; không cấp quyền runtime. R24-PIN HOLD giữ nguyên; chỉ đọc BOM/loot acquisition hiện hành, không repin hay xét skill effects. Không QA lan man, không sửa runtime/Save/CI/VFX/giá/rates/EXP/Core/Boss/+25.