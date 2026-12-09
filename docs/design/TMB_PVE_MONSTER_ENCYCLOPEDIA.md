# PVE09 — BÁCH KHOA QUÁI VẬT: 60 LOÀI VÀ BẢN ĐỒ

09/12/2026 · evidence pin `cbd91716cf7d96044dfd4cd981c144895407da00` · **TRA CỨU THIẾT KẾ / IMPLEMENTATION_NOT_GRANTED**.

Owner verbatim: “Chọn B — PVE09 MONSTER ENCYCLOPEDIA. Hoàn thiện hồ sơ tra cứu 60 quái chủ lực, 25 Thủ Lĩnh và 9 Boss theo exact ID, chỉ số, sinh thái, bản đồ, nguồn rơi và công dụng vật phẩm. Giữ E03=A, mọi LOCK, không đối chiếu Skill Studio và chưa sửa runtime.”

[Hồ sơ PvE chính](TMB_PVE_FARMING_RESEARCH.md) · [25 Thủ Lĩnh và 9 Boss](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md) · [Tra ngược nguồn rơi và công dụng vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md) · [M01–13/D13](TMB_MONSTER_BOSS_V2_DESIGN_LOG.md) · [EQ08](../equipment/R24_EQ08_LOOT_AND_CROSS_SYSTEM_INTEGRATION_20261204.md).

**94 hồ sơ = 60 loài (36 thường,23 tinh anh,1 Boss legacy) +25 encounter Thủ Lĩnh +9 Boss định danh**, không phải 94 loài mới. E03=A giới hạn ecology mới vào 60 anchor; 62/62 lựa chọn owner giữ nguyên. Không sửa catalogue, runtime, Save, CI, VFX, EXP/Core/Boss/+25, ECONOMY FREEZE, TOOLING FREEZE, Q02/Q04/Q05. Không đọc hồ sơ Skill Studio. Đây là view có nguồn, không là nguồn tính toán game; số hiển thị tối đa 9 chữ số có nghĩa, exact raw tại source. **CANDIDATE** không phải active; **SOURCE** là route/consumer khai báo, không phải earned/visual/Web PASS; **HOLD** chưa xác nhận route/consumer. Không dùng tỷ lệ candidate cũ để ghi đè EQ08 hoặc EXP, không dùng timer 15/90 cũ thay runtime 30 combat-sim seconds. Chỉ có HP0 xác thực hoặc finite win được quyết toán đúng một lần. R30 ordinary fallback R29 giữ realm của actor.

## Nguồn

| Path tại pin | Blob |
|---|---|
| [docs/design/D16_MONSTER_ANCHOR_COMBAT_CANDIDATE.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/docs/design/D16_MONSTER_ANCHOR_COMBAT_CANDIDATE.json) | `917114e1b31a162b157feb249e3e5c1c4465fbe2` |
| [docs/design/D16_MONSTER_WORLD_CAMPS_CANDIDATE.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/docs/design/D16_MONSTER_WORLD_CAMPS_CANDIDATE.json) | `22b66b1f577d9424eaf0271404a2f859810b7e11` |
| [docs/design/D16_PVE_LOOT_XP_CANDIDATE.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/docs/design/D16_PVE_LOOT_XP_CANDIDATE.json) | `c153789568e62d4bfde0752421e82eb4e52442ff` |
| [godot/src/simulation/combat/hunting_map_v2.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/src/simulation/combat/hunting_map_v2.gd) | `8207e7a970f815c322415cc6e08e50bb54439e8d` |
| [godot/src/simulation/combat/monster_catalogue_v2.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/src/simulation/combat/monster_catalogue_v2.gd) | `63ae94b258b8f152a96a60c6d276121d7574a2b9` |
| [godot/src/simulation/combat/pve_per_kill_reward_v1.gd](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/src/simulation/combat/pve_per_kill_reward_v1.gd) | `f70f8d8d25a8e3486a0284a122e865a6d5528a0c` |
| [godot/data/combat/r24_local_leaders.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/godot/data/combat/r24_local_leaders.json) | `95a2752ef71e4da4f1ff03d4bc1a587e525cafec` |
| [docs/design/D16_BOSS_LIFECYCLE_COMBAT_CANDIDATE.json](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/cbd91716cf7d96044dfd4cd981c144895407da00/docs/design/D16_BOSS_LIFECYCLE_COMBAT_CANDIDATE.json) | `95b6baccd5aa6955624596aabd8022872d472b61` |
| [EQ08](../equipment/R24_EQ08_LOOT_AND_CROSS_SYSTEM_INTEGRATION_20261204.md) | `5890b3ce059754bbc1dd99c55d9f233264085d03` |

## Atlas 30 bản đồ

Bản đồ/zone/camp logic D16, chưa xác nhận physical geometry/600 bãi chạy. Chỉ hiển thị loài thuộc E03=A; không mở lại các ID ngoài 60. 3 vùng legacy R1 khác nhau; hunt_r01 là map logic.

| Map exact | Tên | Normal candidate / finite SOURCE | Elite candidate | Thủ Lĩnh/Boss |
|---|---|---|---|---|
| `hunt_r01` | Thanh Trúc Lâm | [Trúc Thử](#sp-truc_thu), [Thanh Lang](#sp-thanh_lang), [Hắc Lang](#sp-hac_lang), [U Hồn](#sp-u_hon) / **SOURCE** [Trúc Thử](#sp-truc_thu), [Thanh Lang](#sp-thanh_lang), [Hắc Lang](#sp-hac_lang) | [Nham Giáp Thú](#sp-nham_giap_thu), [Huyết Lang Đầu Đàn](#sp-huyet_lang_dau_dan) | [Thiết Giáp Sơn Viên](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-thiet_giap_son_vien); [Xích Viêm Lang Vương](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-xich_viem_lang_vuong); [Bách Độc Chu Hậu](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-bach_doc_chu_hau); [Hắc Lang Vương](#sp-hac_lang_vuong) |
| `hunt_r02` | Linh Vụ Sơn | [Thiết Bối Hùng](#sp-thiet_boi_hung), [Bích Thủy Xà](#sp-bich_thuy_xa) / **SOURCE** [Thiết Bối Hùng](#sp-thiet_boi_hung), [Bích Thủy Xà](#sp-bich_thuy_xa) | [Nham Giáp Thú](#sp-nham_giap_thu), [Huyết Lang Đầu Đàn](#sp-huyet_lang_dau_dan) | [Thiết Bối Hùng · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r02-c10-leader-thiet_boi_hung) |
| `hunt_r03` | Bích Thủy Đàm | [Xích Diễm Báo](#sp-xich_diem_bao) / **SOURCE** [Xích Diễm Báo](#sp-xich_diem_bao) | [Hàn Sương Hồ](#sp-han_suong_ho) | [Xích Diễm Báo · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r03-c10-leader-xich_diem_bao) |
| `hunt_r04` | Hắc Thạch Cổ Động | [Bích Nhãn Toan Nghê](#sp-bich_nhan_toan_nghe) / **SOURCE** [Bích Nhãn Toan Nghê](#sp-bich_nhan_toan_nghe) | [Hàn Sương Hồ](#sp-han_suong_ho) | [Hàn Sương Hồ · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r04-c10-leader-han_suong_ho) |
| `hunt_r05` | Xích Diễm Cốc | [Bạch Hổ Trấn Vực](#sp-bach_ho_tran_vuc) / **SOURCE** [Bạch Hổ Trấn Vực](#sp-bach_ho_tran_vuc) | [Hồ Yêu Mị Sư](#sp-ho_yeu_mi_su), [Đăng Hồn Quỷ](#sp-dang_hon_quy) | [Hồ Yêu Mị Sư · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r05-c10-leader-ho_yeu_mi_su) |
| `hunt_r06` | U Minh Hoang Nguyên | [Cốt Giáp Ma Tướng](#sp-cot_giap_ma_tuong) / **SOURCE** [Cốt Giáp Ma Tướng](#sp-cot_giap_ma_tuong) | [Phù Văn Thạch Linh](#sp-phu_van_thach_linh) | [Phù Văn Thạch Linh · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r06-c10-leader-phu_van_thach_linh) |
| `hunt_r07` | Huyết Linh Uyên | [Ảnh Dực Ma Sát](#sp-anh_duc_ma_sat), [Vô Đầu Quỷ Tướng](#sp-vo_dau_quy_tuong) / **SOURCE** [Ảnh Dực Ma Sát](#sp-anh_duc_ma_sat), [Vô Đầu Quỷ Tướng](#sp-vo_dau_quy_tuong) | [Phù Văn Thạch Linh](#sp-phu_van_thach_linh) | [Ảnh Dực Ma Sát · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r07-c10-leader-anh_duc_ma_sat) |
| `hunt_r08` | Hư Phong Vực | [Hắc Lân Ngư Yêu](#sp-hac_lan_ngu_yeu) / **SOURCE** [Hắc Lân Ngư Yêu](#sp-hac_lan_ngu_yeu) | [Hàn Dực Yêu Nga](#sp-han_duc_yeu_nga) | [Hàn Dực Yêu Nga · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r08-c10-leader-han_duc_yeu_nga) |
| `hunt_r09` | Vạn Yêu Thành | [Kim Vũ Ưng](#sp-kim_vu_ung) / **SOURCE** [Kim Vũ Ưng](#sp-kim_vu_ung) | [Hàn Dực Yêu Nga](#sp-han_duc_yeu_nga) | [Kim Vũ Ưng · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r09-c10-leader-kim_vu_ung) |
| `hunt_r10` | Thiên Kiếp Hoang Địa | [Bạch Cốt Cửu Anh](#sp-bach_cot_cuu_anh) / **SOURCE** [Bạch Cốt Cửu Anh](#sp-bach_cot_cuu_anh) | [Hắc Liên Ma Nữ](#sp-hac_lien_ma_nu), [Dạ Du Quỷ](#sp-da_du_quy) | [Hắc Liên Ma Nữ · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r10-c10-leader-hac_lien_ma_nu) |
| `hunt_r11` | Tiên Linh Sơn | [U Minh Miêu](#sp-u_minh_mieu) / **SOURCE** [U Minh Miêu](#sp-u_minh_mieu) | [Huyền Vũ Trấn Hải](#sp-huyen_vu_tran_hai) | [Lôi Ngục Tiên Tướng](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-loi_nguc_tien_tuong) |
| `hunt_r12` | Địa Tiên Cổ Điện | [Liệt Hỏa Sư](#sp-liet_hoa_su) / **SOURCE** [Liệt Hỏa Sư](#sp-liet_hoa_su) | [Băng Phách Lộc](#sp-bang_phach_loc) | [Băng Phách Lộc · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r12-c10-leader-bang_phach_loc) |
| `hunt_r13` | Thiên Vũ Đài | [Hắc Vũ Yêu Tướng](#sp-hac_vu_yeu_tuong) / **SOURCE** [Hắc Vũ Yêu Tướng](#sp-hac_vu_yeu_tuong) | [Băng Phách Lộc](#sp-bang_phach_loc) | [Hắc Vũ Yêu Tướng · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r13-c10-leader-hac_vu_yeu_tuong) |
| `hunt_r14` | Huyền Băng Thiên Hồ | [Bạch Cốt Yêu Nhân](#sp-bach_cot_yeu_nhan) / **SOURCE** [Bạch Cốt Yêu Nhân](#sp-bach_cot_yeu_nhan) | — | [Bạch Cốt Yêu Nhân · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r14-c10-leader-bach_cot_yeu_nhan) |
| `hunt_r15` | Tiên Tủy Hải | [Hắc Giác Yêu Viên](#sp-hac_giac_yeu_vien), [Quỷ Hỏa Pháp Sư](#sp-quy_hoa_phap_su) / **SOURCE** [Hắc Giác Yêu Viên](#sp-hac_giac_yeu_vien), [Quỷ Hỏa Pháp Sư](#sp-quy_hoa_phap_su) | [Hắc Phong Cùng Kỳ](#sp-hac_phong_cung_ky) | [Hàn Nguyệt Ảo Hậu](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-han_nguyet_ao_hau) |
| `hunt_r16` | Kim Tiên Cấm Địa | [Địa Ngục Ma Soái](#sp-dia_nguc_ma_soai) / **SOURCE** [Địa Ngục Ma Soái](#sp-dia_nguc_ma_soai) | [Hắc Phong Cùng Kỳ](#sp-hac_phong_cung_ky) | [Hắc Phong Cùng Kỳ · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r16-c10-leader-hac_phong_cung_ky) |
| `hunt_r17` | Thái Ất Lôi Trì | [Băng Phách Giao](#sp-bang_phach_giao) / **SOURCE** [Băng Phách Giao](#sp-bang_phach_giao) | [Bích Lân Yêu Cơ](#sp-bich_lan_yeu_co), [Âm Hà Quỷ Tướng](#sp-am_ha_quy_tuong) | [Bích Lân Yêu Cơ · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r17-c10-leader-bich_lan_yeu_co) |
| `hunt_r18` | Đại La Cốt Hải | [Huyền Uyên Ma Quân](#sp-huyen_uyen_ma_quan) / **SOURCE** [Huyền Uyên Ma Quân](#sp-huyen_uyen_ma_quan) | [Bích Lân Yêu Cơ](#sp-bich_lan_yeu_co), [Âm Hà Quỷ Tướng](#sp-am_ha_quy_tuong) | [Huyền Uyên Ma Quân · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r18-c10-leader-huyen_uyen_ma_quan) |
| `hunt_r19` | Vạn Tiên Chiến Trường | [Bất Tử Huyết Ma](#sp-bat_tu_huyet_ma) / **SOURCE** [Bất Tử Huyết Ma](#sp-bat_tu_huyet_ma) | — | [Bất Tử Huyết Ma · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r19-c10-leader-bat_tu_huyet_ma) |
| `hunt_r20` | Tiên Đế Di Cung | [Cửu Thiên Phượng Hoàng](#sp-cuu_thien_phuong_hoang) / **SOURCE** [Cửu Thiên Phượng Hoàng](#sp-cuu_thien_phuong_hoang) | [Vạn Kiếm Cơ Vệ](#sp-van_kiem_co_ve) | [U Minh Cổ Tiên](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-u_minh_co_tien) |
| `hunt_r21` | Thần Mạch Sơn | [Huyết Nguyệt Quỷ Vương](#sp-huyet_nguyet_quy_vuong) / **SOURCE** [Huyết Nguyệt Quỷ Vương](#sp-huyet_nguyet_quy_vuong) | [Vạn Kiếm Cơ Vệ](#sp-van_kiem_co_ve) | [Vạn Kiếm Cơ Vệ · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r21-c10-leader-van_kiem_co_ve) |
| `hunt_r22` | Chân Thần Cổ Thành | [Hư Không Thiên Chu](#sp-hu_khong_thien_chu) / **SOURCE** [Hư Không Thiên Chu](#sp-hu_khong_thien_chu) | [Hắc Nhật Ma Vương](#sp-hac_nhat_ma_vuong), [Cửu U Thi Hoàng](#sp-cuu_u_thi_hoang) | [Hắc Nhật Ma Vương · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r22-c10-leader-hac_nhat_ma_vuong) |
| `hunt_r23` | Tinh Hà Thần Vực | [Hư Không Linh Miêu](#sp-hu_khong_linh_mieu) / **SOURCE** [Hư Không Linh Miêu](#sp-hu_khong_linh_mieu) | [Thái Dương Kim Ô](#sp-thai_duong_kim_o) | [Thái Dương Kim Ô · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r23-c10-leader-thai_duong_kim_o) |
| `hunt_r24` | Thiên Quân Cấm Uyên | [Hỗn Độn Hung Thú](#sp-hon_don_hung_thu) / **SOURCE** [Hỗn Độn Hung Thú](#sp-hon_don_hung_thu) | [Thái Dương Kim Ô](#sp-thai_duong_kim_o) | [Hỗn Độn Hung Thú · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r24-c10-leader-hon_don_hung_thu) |
| `hunt_r25` | Thần Vương Chiến Địa | [Cửu U Yêu Tôn](#sp-cuu_u_yeu_ton) / **SOURCE** [Cửu U Yêu Tôn](#sp-cuu_u_yeu_ton) | [Vạn Cốt Huyết Hổ](#sp-van_cot_huyet_ho) | [Vạn Cốt Huyết Hổ · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r25-c10-leader-van_cot_huyet_ho) |
| `hunt_r26` | Hỗn Nguyên Thần Hải | [Hư Không Yêu Liên](#sp-hu_khong_yeu_lien), [Cửu U Huyết Hạt](#sp-cuu_u_huyet_hat) / **SOURCE** [Hư Không Yêu Liên](#sp-hu_khong_yeu_lien), [Cửu U Huyết Hạt](#sp-cuu_u_huyet_hat) | [Vạn Cốt Huyết Hổ](#sp-van_cot_huyet_ho) | [Hư Không Yêu Liên · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r26-c10-leader-hu_khong_yeu_lien) |
| `hunt_r27` | Thần Đế Cổ Mộ | [Diệt Giới Ma Sư](#sp-diet_gioi_ma_su) / **SOURCE** [Diệt Giới Ma Sư](#sp-diet_gioi_ma_su) | [Thái Cổ Cơ Hoàng](#sp-thai_co_co_hoang) | [Thái Cổ Cơ Hoàng · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r27-c10-leader-thai_co_co_hoang) |
| `hunt_r28` | Vô Tướng Thần Vực | [Hỗn Nguyên Lân Thú](#sp-hon_nguyen_lan_thu) / **SOURCE** [Hỗn Nguyên Lân Thú](#sp-hon_nguyen_lan_thu) | [Hỗn Độn Cổ Thụ](#sp-hon_don_co_thu) | [Hỗn Độn Cổ Thụ · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r28-c10-leader-hon_don_co_thu) |
| `hunt_r29` | Hỗn Độn Biên Hoang | [Vô Tướng Yêu Long](#sp-vo_tuong_yeu_long) / **SOURCE** [Vô Tướng Yêu Long](#sp-vo_tuong_yeu_long) | [Hỗn Độn Yêu Thánh](#sp-hon_don_yeu_thanh), [Hỗn Nguyên Ma Thần](#sp-hon_nguyen_ma_than) | [Hỗn Độn Yêu Thánh · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r29-c10-leader-hon_don_yeu_thanh) |
| `hunt_r30` | Sáng Thế Thiên Khuyết | [Vô Tướng Yêu Long](#sp-vo_tuong_yeu_long) / **SOURCE** [Vô Tướng Yêu Long](#sp-vo_tuong_yeu_long) | [Hỗn Độn Yêu Thánh](#sp-hon_don_yeu_thanh), [Hỗn Nguyên Ma Thần](#sp-hon_nguyen_ma_than) | [Cửu Tiêu Kiếp Long](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-cuu_tieu_kiep_long); [Bất Diệt Huyết Ma Tôn](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-bat_diet_huyet_ma_ton); [Thái Sơ Pháp Tắc Đế](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-thai_so_phap_tac_de) |

## Hồ sơ từng loài — tìm exact ID hoặc tên

<a id="sp-truc_thu"></a>
### R01.1 · Trúc Thử — `truc_thu`

**Thường · yeu_thu/yeu_thu · wood · assassin.** Sinh thái: rừng núi, hang động. AI candidate: flank, chọn lowest_hp, aggro/leash 5/12, retreat HP 20%; đối sách Bảo vệ mục tiêu máu thấp, giữ khoảng cách.. **Map/camp candidate:** `hunt_r01` Thanh Trúc Lâm; 5 bãi: `hunt_r01/c01/1`, `hunt_r01/c04/2`, `hunt_r01/c05/1`, `hunt_r01/c08/2`, `hunt_r01/c09/1`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 133 / 15.64 / 10.45 | 148.96 / 16.5784 / 10.9725 | 167.58 / 17.5168 / 11.495 | 188.86 / 18.4552 / 12.122 | 212.8 / 19.55 / 12.749 |

**13 chỉ số phụ (raw):** `move_speed`=1; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** wood 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE legacy (tính từ create_actor/LEVELS, không đo trận):** Core neutral move1, crit chance .05, crit damage1.5, còn lại 0, kháng 0; không dùng stat phụ candidate.

| Vùng/floor (HP / ATK / DEF) | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| Thanh Trúc Lâm R1.1 | 99.75 / 12.8248 / 9.196 | 133 / 15.64 / 10.45 | 186.2 / 18.4552 / 11.704 | 259.35 / 21.896 / 13.2715 | 359.1 / 25.806 / 15.1525 |
| Bạch Thạch Khê R1.3 | 105.824775 / 13.6058303 / 9.7560364 | 141.0997 / 16.592476 / 11.086405 | 197.53958 / 19.5791217 / 12.4167736 | 275.144415 / 23.2294664 / 14.0797344 | 380.96919 / 27.3775854 / 16.0752873 |
| Hắc Phong Cốc R1.6 | 115.637589 / 14.8674581 / 10.6606844 | 154.183452 / 18.1310465 / 12.1144141 | 215.856833 / 21.3946349 / 13.5681438 | 300.657731 / 25.3834651 / 15.3853059 | 416.29532 / 29.9162268 / 17.5659004 |

**Thường kích candidate:** `tmb.monster.skill.truc_thu.basic`, ratio 1, tầm 1.8, interval 1.7s. **Chiêu quái candidate:** `tmb.monster.skill.truc_thu.signature` Trúc Thử · Mộc Ảnh Tập, assassin/dash_single, ratio 1.65, tầm 6, cap 1, cast/CD 0.65/8s, {"id":"mark","duration_seconds":3,"magnitude":0.12}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `thanh_truc_lam` Thanh Trúc Lâm (legacy finite); `bach_thach_khe` Bạch Thạch Khê (legacy finite); `hac_phong_coc` Hắc Phong Cốc (legacy finite). HP0 liên tục tại Thanh Trúc Lâm L1.  

**Rơi SOURCE:** HP0 `linh_moc` ×1 (25%); `thanh_linh_thao` ×1 (5%).  Legacy trả theo vùng, không riêng loài: Thanh Trúc Lâm `linh_moc` ×3, `thanh_thiet` ×1, `thanh_linh_thao` ×1; rare `linh_tuy`; Bạch Thạch Khê `thanh_thiet` ×2, `tinh_lang_bi` ×2, `tu_van_thao` ×2; rare `huyen_thiet`; Hắc Phong Cốc `tinh_lang_bi` ×2, `yeu_dan` ×2; rare `huyen_thiet`. Linh Tủy thêm mỗi 4 thắng hợp lệ Thanh Trúc Lâm.

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R01, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `linh_moc` ×1 (25%); `thanh_linh_thao` ×1 (5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-thanh_lang"></a>
### R01.1 · Thanh Lang — `thanh_lang`

**Thường · yeu_thu/yeu_thu · wood · fighter.** Sinh thái: rừng núi, hang động. AI candidate: pack, chọn allies, aggro/leash 6/12, retreat HP 0%; đối sách Ưu tiên hạ thủ lĩnh trước khi đàn được cường hóa.. **Map/camp candidate:** `hunt_r01` Thanh Trúc Lâm; 6 bãi: `hunt_r01/c01/2`, `hunt_r01/c02/1`, `hunt_r01/c05/2`, `hunt_r01/c06/1`, `hunt_r01/c09/2`, `hunt_r01/c10/1`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 171 / 20.24 / 13.68 | 191.52 / 21.4544 / 14.364 | 215.46 / 22.6688 / 15.048 | 242.82 / 23.8832 / 15.8688 | 273.6 / 25.3 / 16.6896 |

**13 chỉ số phụ (raw):** `move_speed`=1; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** wood 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE legacy (tính từ create_actor/LEVELS, không đo trận):** Core neutral move1, crit chance .05, crit damage1.5, còn lại 0, kháng 0; không dùng stat phụ candidate.

| Vùng/floor (HP / ATK / DEF) | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| Thanh Trúc Lâm R1.1 | 128.25 / 16.5968 / 12.0384 | 171 / 20.24 / 13.68 | 239.4 / 23.8832 / 15.3216 | 333.45 / 28.336 / 17.3736 | 461.7 / 33.396 / 19.836 |
| Bạch Thạch Khê R1.3 | 136.060425 / 17.6075451 / 12.7715386 | 181.4139 / 21.472616 / 14.513112 | 253.97946 / 25.3376869 / 16.2546854 | 353.757105 / 30.0616624 / 18.4316522 | 489.81753 / 35.4298164 / 21.0440124 |
| Hắc Phong Cốc R1.6 | 148.6769 / 19.24024 / 13.955805 | 198.235867 / 23.4637073 / 15.8588693 | 277.530213 / 27.6871746 / 17.7619337 | 386.55994 / 32.8491902 / 20.1407641 | 535.23684 / 38.715117 / 22.9953605 |

**Thường kích candidate:** `tmb.monster.skill.thanh_lang.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.thanh_lang.signature` Thanh Lang · Mộc Hiệu Lệnh, pack/ally_buff, ratio 0, tầm 5, cap 4, cast/CD 0.8/13s, {"id":"attack_buff","duration_seconds":4,"magnitude":0.18}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `thanh_truc_lam` Thanh Trúc Lâm (legacy finite); `bach_thach_khe` Bạch Thạch Khê (legacy finite); `hac_phong_coc` Hắc Phong Cốc (legacy finite). HP0 liên tục tại Thanh Trúc Lâm L1.  

**Rơi SOURCE:** HP0 `tinh_lang_bi` ×1 (35%); `yeu_dan` ×1 (3%).  Legacy trả theo vùng, không riêng loài: Thanh Trúc Lâm `linh_moc` ×3, `thanh_thiet` ×1, `thanh_linh_thao` ×1; rare `linh_tuy`; Bạch Thạch Khê `thanh_thiet` ×2, `tinh_lang_bi` ×2, `tu_van_thao` ×2; rare `huyen_thiet`; Hắc Phong Cốc `tinh_lang_bi` ×2, `yeu_dan` ×2; rare `huyen_thiet`. Linh Tủy thêm mỗi 4 thắng hợp lệ Thanh Trúc Lâm.

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R01, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tinh_lang_bi` ×1 (35%); `yeu_dan` ×1 (3%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hac_lang"></a>
### R01.1 · Hắc Lang — `hac_lang`

**Thường · yeu_thu/yeu_thu · nether · berserker.** Sinh thái: rừng núi, hang động. AI candidate: rush, chọn nearest, aggro/leash 7/12, retreat HP 0%; đối sách Đọc hướng lao, tránh khỏi đường xung kích.. **Map/camp candidate:** `hunt_r01` Thanh Trúc Lâm; 5 bãi: `hunt_r01/c02/2`, `hunt_r01/c03/1`, `hunt_r01/c06/2`, `hunt_r01/c07/1`, `hunt_r01/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 190 / 23 / 16.15 | 212.8 / 24.38 / 16.9575 | 239.4 / 25.76 / 17.765 | 269.8 / 27.14 / 18.734 | 304 / 28.75 / 19.703 |

**13 chỉ số phụ (raw):** `move_speed`=1; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE legacy (tính từ create_actor/LEVELS, không đo trận):** Core neutral move1, crit chance .05, crit damage1.5, còn lại 0, kháng 0; không dùng stat phụ candidate.

| Vùng/floor (HP / ATK / DEF) | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| Thanh Trúc Lâm R1.1 | 142.5 / 18.86 / 14.212 | 190 / 23 / 16.15 | 266 / 27.14 / 18.088 | 370.5 / 32.2 / 20.5105 | 513 / 37.95 / 23.4175 |
| Bạch Thạch Khê R1.3 | 151.17825 / 20.008574 / 15.0775108 | 201.571 / 24.4007 / 17.133535 | 282.1994 / 28.792826 / 19.1895592 | 393.06345 / 34.16098 / 21.7595894 | 544.2417 / 40.261155 / 24.8436257 |
| Hắc Phong Cốc R1.6 | 165.196556 / 21.863909 / 16.4756031 | 220.262074 / 26.6633037 / 18.7222763 | 308.366904 / 31.4626984 / 20.9689495 | 429.511045 / 37.3286252 / 23.7772909 | 594.7076 / 43.9944511 / 27.1473006 |

**Thường kích candidate:** `tmb.monster.skill.hac_lang.basic`, ratio 1, tầm 1.8, interval 2.1s. **Chiêu quái candidate:** `tmb.monster.skill.hac_lang.signature` Hắc Lang · Âm Xung Kích, charge/charge_line, ratio 1.736, tầm 5, cap 1, cast/CD 0.8/9s, {"id":"stagger","duration_seconds":0.6,"magnitude":0.15}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `thanh_truc_lam` Thanh Trúc Lâm (legacy finite); `bach_thach_khe` Bạch Thạch Khê (legacy finite); `hac_phong_coc` Hắc Phong Cốc (legacy finite). HP0 liên tục tại Thanh Trúc Lâm L1.  

**Rơi SOURCE:** HP0 `tinh_lang_bi` ×1 (30%); `yeu_dan` ×1 (8%).  Legacy trả theo vùng, không riêng loài: Thanh Trúc Lâm `linh_moc` ×3, `thanh_thiet` ×1, `thanh_linh_thao` ×1; rare `linh_tuy`; Bạch Thạch Khê `thanh_thiet` ×2, `tinh_lang_bi` ×2, `tu_van_thao` ×2; rare `huyen_thiet`; Hắc Phong Cốc `tinh_lang_bi` ×2, `yeu_dan` ×2; rare `huyen_thiet`. Linh Tủy thêm mỗi 4 thắng hợp lệ Thanh Trúc Lâm.

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R01, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tinh_lang_bi` ×1 (30%); `yeu_dan` ×1 (8%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-nham_giap_thu"></a>
### R01.1 · Nham Giáp Thú — `nham_giap_thu`

**Tinh anh · yeu_thu/yeu_thu · earth · guardian.** Sinh thái: rừng núi, hang động. AI candidate: hold, chọn nearest, aggro/leash 5/12, retreat HP 0%; đối sách Ngừng dồn sát thương khi có giáp; phá thế sau khi hết hiệu lực.. **Map/camp candidate:** `hunt_r01` Thanh Trúc Lâm; `hunt_r02` Linh Vụ Sơn; 6 bãi: `hunt_r01/c08/2`, `hunt_r01/c09/1`, `hunt_r01/c10/2`, `hunt_r02/c08/2`, `hunt_r02/c09/1`, `hunt_r02/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 333.45 / 22.77 / 31.35 | 373.464 / 24.1362 / 32.9175 | 420.147 / 25.5024 / 34.485 | 473.499 / 26.8686 / 36.366 | 533.52 / 28.4625 / 38.247 |

**13 chỉ số phụ (raw):** `move_speed`=1; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0; `damage_reduction`=0.04; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** earth 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE legacy (tính từ create_actor/LEVELS, không đo trận):** Core neutral move1, crit chance .05, crit damage1.5, còn lại 0, kháng 0; không dùng stat phụ candidate.

| Vùng/floor (HP / ATK / DEF) | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| Thanh Trúc Lâm R1.1 | 250.0875 / 18.6714 / 27.588 | 333.45 / 22.77 / 31.35 | 466.83 / 26.8686 / 35.112 | 650.2275 / 31.878 / 39.8145 | 900.315 / 37.5705 / 45.4575 |

**Thường kích candidate:** `tmb.monster.skill.nham_giap_thu.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.nham_giap_thu.signature` Nham Giáp Thú · Thổ Hộ Giáp, guard/self_guard, ratio 0, tầm 0, cap 1, cast/CD 0.6/10s, {"id":"shield","duration_seconds":3,"magnitude":0.24}, interrupt=false. Elite trait candidate: {"trigger_hp_ratio":0.6,"once_per_life":true,"modifier":{"channel":"damage_reduction","value":0.12,"duration":5},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** `thanh_truc_lam` Thanh Trúc Lâm (legacy finite).   Origin kỹ thuật: [Thiết Giáp Sơn Viên](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-thiet_giap_son_vien); không là nguồn rơi của loài.

**Rơi SOURCE:**  Legacy trả theo vùng, không riêng loài: Thanh Trúc Lâm `linh_moc` ×3, `thanh_thiet` ×1, `thanh_linh_thao` ×1; rare `linh_tuy`. Linh Tủy thêm mỗi 4 thắng hợp lệ Thanh Trúc Lâm.

**Trang bị:** 5%; Q1 35/Q2 40/Q3 20/Q4 5; bộ 5%; pool realm actor R01, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `thanh_thiet` ×1 (60%); `tinh_lang_bi` ×1 (25%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-u_hon"></a>
### R01.3 · U Hồn — `u_hon`

**Thường · quy_toc/quy_toc · nether · caster.** Sinh thái: nghĩa địa, âm giới. AI candidate: ranged, chọn highest_hp, aggro/leash 5/12, retreat HP 0%; đối sách Ngắt thi triển hoặc rời tầm đánh.. **Map/camp candidate:** `hunt_r01` Thanh Trúc Lâm; 4 bãi: `hunt_r01/c03/2`, `hunt_r01/c04/1`, `hunt_r01/c07/2`, `hunt_r01/c08/1`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 110.057766 / 28.622021 / 8.707867 | 123.264698 / 30.339342 / 9.143261 | 138.672785 / 32.056664 / 9.578654 | 156.282028 / 33.773985 / 10.101126 | 176.092426 / 35.777526 / 10.623598 |

**13 chỉ số phụ (raw):** `move_speed`=1; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.u_hon.basic`, ratio 1, tầm 1.8, interval 1.7s. **Chiêu quái candidate:** `tmb.monster.skill.u_hon.signature` U Hồn · Âm Nhiếp Hồn, drain/single, ratio 1.15, tầm 4, cap 1, cast/CD 1/11s, {"id":"lifesteal","duration_seconds":0,"magnitude":0.25}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.   Origin kỹ thuật: [Bách Độc Chu Hậu](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-bach_doc_chu_hau); [Hàn Nguyệt Ảo Hậu](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-han_nguyet_ao_hau); [Thái Sơ Pháp Tắc Đế](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-thai_so_phap_tac_de); không là nguồn rơi của loài.

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `linh_tuy` ×1 (10%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-huyet_lang_dau_dan"></a>
### R01.3 · Huyết Lang Đầu Đàn — `huyet_lang_dau_dan`

**Tinh anh · yeu_thu/yeu_thu · fire · pack_leader.** Sinh thái: rừng núi, hang động. AI candidate: pack, chọn allies, aggro/leash 6/12, retreat HP 0%; đối sách Ưu tiên hạ thủ lĩnh trước khi đàn được cường hóa.. **Map/camp candidate:** `hunt_r01` Thanh Trúc Lâm; `hunt_r02` Linh Vụ Sơn; 6 bãi: `hunt_r01/c08/1`, `hunt_r01/c09/2`, `hunt_r01/c10/1`, `hunt_r02/c08/1`, `hunt_r02/c09/2`, `hunt_r02/c10/1`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 299.332935 / 30.866886 / 18.846889 | 335.252887 / 32.718899 / 19.789233 | 377.159498 / 34.570912 / 20.731577 | 425.052768 / 36.422925 / 21.862391 | 478.932696 / 38.583607 / 22.993204 |

**13 chỉ số phụ (raw):** `move_speed`=1; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** fire 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE legacy (tính từ create_actor/LEVELS, không đo trận):** Core neutral move1, crit chance .05, crit damage1.5, còn lại 0, kháng 0; không dùng stat phụ candidate.

| Vùng/floor (HP / ATK / DEF) | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| Bạch Thạch Khê R1.3 | 224.499701 / 25.3108461 / 16.5852619 | 299.332935 / 30.8668855 / 18.8468885 | 419.066109 / 36.4229249 / 21.1085151 | 583.699223 / 43.2136397 / 23.9355484 | 808.198925 / 50.9303611 / 27.3279883 |
| Hắc Phong Cốc R1.6 | 245.316885 / 27.6578449 / 18.1231635 | 327.08918 / 33.7290792 / 20.5945039 | 457.924852 / 39.8003134 / 23.0658444 | 637.823901 / 47.2207109 / 26.15502 | 883.140786 / 55.6529807 / 29.8620307 |

**Thường kích candidate:** `tmb.monster.skill.huyet_lang_dau_dan.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.huyet_lang_dau_dan.signature` Huyết Lang Đầu Đàn · Hỏa Hiệu Lệnh, pack/ally_buff, ratio 0, tầm 5, cap 4, cast/CD 0.8/14s, {"id":"attack_buff","duration_seconds":4,"magnitude":0.18}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.55,"once_per_life":true,"modifier":{"channel":"attack","value":0.1,"duration":5,"existing_allies_max":2},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** `bach_thach_khe` Bạch Thạch Khê (legacy finite); `hac_phong_coc` Hắc Phong Cốc (legacy finite).   Origin kỹ thuật: [Lôi Ngục Tiên Tướng](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-loi_nguc_tien_tuong); [Cửu Tiêu Kiếp Long](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-cuu_tieu_kiep_long); không là nguồn rơi của loài.

**Rơi SOURCE:**  Legacy trả theo vùng, không riêng loài: Bạch Thạch Khê `thanh_thiet` ×2, `tinh_lang_bi` ×2, `tu_van_thao` ×2; rare `huyen_thiet`; Hắc Phong Cốc `tinh_lang_bi` ×2, `yeu_dan` ×2; rare `huyen_thiet`. 

**Trang bị:** 5%; Q1 35/Q2 40/Q3 20/Q4 5; bộ 5%; pool realm actor R01, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tinh_lang_bi` ×1 (65%); `yeu_dan` ×1 (20%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hac_lang_vuong"></a>
### R01.6 · Hắc Lang Vương — `hac_lang_vuong`

**Boss legacy · yeu_thu/yeu_thu · nether · fighter.** Sinh thái: rừng núi, hang động. AI candidate: hold, chọn nearest, aggro/leash 7/12, retreat HP 0%; đối sách Tản ra sau lưng hoặc ra khỏi hình quạt.. **Map/camp candidate:** —; 0 bãi: —.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 633.253463 / 39.861639 / 25.990925 | 709.243879 / 42.253337 / 27.290471 | 797.899363 / 44.645036 / 28.590017 | 899.219918 / 47.036734 / 30.149473 | 1013.20554 / 49.827049 / 31.708928 |

**13 chỉ số phụ (raw):** `move_speed`=1; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.05; `crit_damage`=1.5; `crit_resistance`=0; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE legacy (tính từ create_actor/LEVELS, không đo trận):** Core neutral move1, crit chance .05, crit damage1.5, còn lại 0, kháng 0; không dùng stat phụ candidate.

| Vùng/floor (HP / ATK / DEF) | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| Thanh Trúc Lâm R1.1 | 409.6875 / 28.1957 / 19.7296 | 546.25 / 34.385 / 22.42 | 764.75 / 40.5743 / 25.1104 | 1065.1875 / 48.139 / 28.4734 | 1474.875 / 56.73525 / 32.509 |
| Bạch Thạch Khê R1.3 | 434.637469 / 29.9128181 / 20.9311326 | 579.516625 / 36.4790465 / 23.785378 | 811.323275 / 43.0452749 / 26.6396234 | 1130.05742 / 51.0706651 / 30.2074301 | 1564.69489 / 60.1904267 / 34.4887981 |
| Hắc Phong Cốc R1.6 | 474.940097 / 32.686544 / 22.8720138 | 633.253463 / 39.861639 / 25.9909247 | 886.554848 / 47.0367341 / 29.1098357 | 1234.84425 / 55.8062947 / 33.0084744 | 1709.78435 / 65.7717044 / 37.6868409 |

**Thường kích candidate:** `tmb.monster.skill.hac_lang_vuong.basic`, ratio 1, tầm 1.8, interval 2.1s. **Chiêu quái candidate:** `tmb.monster.skill.hac_lang_vuong.signature` Hắc Lang Vương · Âm Hoành Tảo, sweep/cone, ratio 1.568, tầm 3.5, cap 4, cast/CD 0.9/8s, {"id":"knockback","duration_seconds":0.5,"magnitude":0.8}, interrupt=true; `tmb.monster.skill.hac_lang_vuong.domain` Hắc Lang Vương · Âm Vực, ground_aoe/circle, ratio 2, tầm 7, cap 4, cast/CD 1.8/18s, {"id":"slow","duration_seconds":2,"magnitude":0.25}, interrupt=false. Không có elite trait.

**Tuyến SOURCE:** `thanh_truc_lam` Thanh Trúc Lâm (legacy finite); `bach_thach_khe` Bạch Thạch Khê (legacy finite); `hac_phong_coc` Hắc Phong Cốc (legacy finite).   Origin kỹ thuật: [Xích Viêm Lang Vương](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-xich_viem_lang_vuong); [U Minh Cổ Tiên](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-u_minh_co_tien); [Bất Diệt Huyết Ma Tôn](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#boss-tmb-boss-bat_diet_huyet_ma_ton); không là nguồn rơi của loài.

**Rơi SOURCE:**  Legacy trả theo vùng, không riêng loài: Thanh Trúc Lâm `linh_moc` ×3, `thanh_thiet` ×1, `thanh_linh_thao` ×1; rare `linh_tuy`; Bạch Thạch Khê `thanh_thiet` ×2, `tinh_lang_bi` ×2, `tu_van_thao` ×2; rare `huyen_thiet`; Hắc Phong Cốc `tinh_lang_bi` ×2, `yeu_dan` ×2; rare `huyen_thiet`. Linh Tủy thêm mỗi 4 thắng hợp lệ Thanh Trúc Lâm.

**Trang bị:** 25%; Q2 45/Q3 40/Q4 13/Q5 2; bộ 15%; pool realm actor R01, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `yeu_dan` ×1 (100%); `tinh_lang_bi` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-thiet_boi_hung"></a>
### R02.1 · Thiết Bối Hùng — `thiet_boi_hung`

**Thường · yeu_thu/yeu_thu · metal · guardian.** Sinh thái: rừng núi, hang động. AI candidate: hold, chọn nearest, aggro/leash 5/12, retreat HP 0%; đối sách Ngừng dồn sát thương khi có giáp; phá thế sau khi hết hiệu lực.. **Map/camp candidate:** `hunt_r02` Linh Vụ Sơn; 10 bãi: `hunt_r02/c01/1`, `hunt_r02/c02/2`, `hunt_r02/c03/1`, `hunt_r02/c04/2`, `hunt_r02/c05/1`, `hunt_r02/c06/2`, `hunt_r02/c07/1`, `hunt_r02/c08/2`, `hunt_r02/c09/1`, `hunt_r02/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 450.65625 / 23.6808 / 56.821875 | 504.735 / 25.101648 / 59.662969 | 567.826875 / 26.522496 / 62.504063 | 639.931875 / 27.943344 / 65.913375 | 721.05 / 29.601 / 69.322687 |

**13 chỉ số phụ (raw):** `move_speed`=0.92; `attack_speed`=-0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.045; `crit_damage`=1.6; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0.04; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** metal 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.thiet_boi_hung.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.thiet_boi_hung.signature` Thiết Bối Hùng · Kim Hộ Giáp, guard/self_guard, ratio 0, tầm 0, cap 1, cast/CD 0.6/11s, {"id":"shield","duration_seconds":3,"magnitude":0.24}, interrupt=false. Không có elite trait.

**Tuyến SOURCE:** `hunt_r02` Linh Vụ Sơn (finite).  Thủ Lĩnh: [Thiết Bối Hùng · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r02-c10-leader-thiet_boi_hung) 

**Rơi SOURCE:** Linh Vụ Sơn: không có roll vật liệu (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R02, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `thanh_thiet` ×1 (30%); `tinh_lang_bi` ×1 (20%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-bich_thuy_xa"></a>
### R02.9 · Bích Thủy Xà — `bich_thuy_xa`

**Thường · yeu_thu/thuy_yeu · water · berserker.** Sinh thái: thủy vực, hàn đàm. AI candidate: rush, chọn nearest, aggro/leash 5/12, retreat HP 0%; đối sách Đọc hướng lao, tránh khỏi đường xung kích.. **Map/camp candidate:** `hunt_r02` Linh Vụ Sơn; 10 bãi: `hunt_r02/c01/2`, `hunt_r02/c02/1`, `hunt_r02/c03/2`, `hunt_r02/c04/1`, `hunt_r02/c05/2`, `hunt_r02/c06/1`, `hunt_r02/c07/2`, `hunt_r02/c08/1`, `hunt_r02/c09/2`, `hunt_r02/c10/1`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 357.419178 / 48.458516 / 27.005005 | 400.30948 / 51.366027 / 28.355255 | 450.348165 / 54.273538 / 29.705505 | 507.535233 / 57.181049 / 31.325805 | 571.870686 / 60.573145 / 32.946106 |

**13 chỉ số phụ (raw):** `move_speed`=0.8; `attack_speed`=-0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.03; `crit_damage`=1.5; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** water 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.bich_thuy_xa.basic`, ratio 1, tầm 1.8, interval 1.7s. **Chiêu quái candidate:** `tmb.monster.skill.bich_thuy_xa.signature` Bích Thủy Xà · Thủy Xung Kích, charge/charge_line, ratio 1.55, tầm 5, cap 1, cast/CD 0.8/7s, {"id":"stagger","duration_seconds":0.6,"magnitude":0.15}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r02` Linh Vụ Sơn (finite).   

**Rơi SOURCE:** Linh Vụ Sơn: không có roll vật liệu (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R02, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tinh_lang_bi` ×1 (25%); `yeu_dan` ×1 (8%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-xich_diem_bao"></a>
### R03.4 · Xích Diễm Báo — `xich_diem_bao`

**Thường · yeu_thu/yeu_thu · fire · assassin.** Sinh thái: rừng núi, hang động. AI candidate: flank, chọn lowest_hp, aggro/leash 7/12, retreat HP 0%; đối sách Bảo vệ mục tiêu máu thấp, giữ khoảng cách.. **Map/camp candidate:** `hunt_r03` Bích Thủy Đàm; 20 bãi: `hunt_r03/c01/1`, `hunt_r03/c01/2`, `hunt_r03/c02/1`, `hunt_r03/c02/2`, `hunt_r03/c03/1`, `hunt_r03/c03/2`, `hunt_r03/c04/1`, `hunt_r03/c04/2`, `hunt_r03/c05/1`, `hunt_r03/c05/2`, `hunt_r03/c06/1`, `hunt_r03/c06/2`, `hunt_r03/c07/1`, `hunt_r03/c07/2`, `hunt_r03/c08/1`, `hunt_r03/c08/2`, `hunt_r03/c09/1`, `hunt_r03/c09/2`, `hunt_r03/c10/1`, `hunt_r03/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 309.299524 / 83.969728 / 30.522979 | 346.415467 / 89.007911 / 32.049128 | 389.717401 / 94.046095 / 33.575277 | 439.205325 / 99.084279 / 35.406656 | 494.879239 / 104.96216 / 37.238035 |

**13 chỉ số phụ (raw):** `move_speed`=1.04; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** fire 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.xich_diem_bao.basic`, ratio 1, tầm 1.8, interval 2.1s. **Chiêu quái candidate:** `tmb.monster.skill.xich_diem_bao.signature` Xích Diễm Báo · Hỏa Ảnh Tập, assassin/dash_single, ratio 1.848, tầm 6, cap 1, cast/CD 0.65/10s, {"id":"mark","duration_seconds":3,"magnitude":0.12}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r03` Bích Thủy Đàm (finite).  Thủ Lĩnh: [Xích Diễm Báo · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r03-c10-leader-xich_diem_bao) 

**Rơi SOURCE:** Bích Thủy Đàm: `tmb.monster.material.r03.essence` ×1 (10%); `tmb.monster.material.r03.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R03, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r03.essence` ×1 (10%); `tmb.monster.material.r03.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-han_suong_ho"></a>
### R04.7 · Hàn Sương Hồ — `han_suong_ho`

**Tinh anh · yeu_thu/yeu_thu · ice · pack_leader.** Sinh thái: rừng núi, hang động. AI candidate: pack, chọn allies, aggro/leash 8/12, retreat HP 0%; đối sách Ưu tiên hạ thủ lĩnh trước khi đàn được cường hóa.. **Map/camp candidate:** `hunt_r03` Bích Thủy Đàm; `hunt_r04` Hắc Thạch Cổ Động; 12 bãi: `hunt_r03/c08/1`, `hunt_r03/c08/2`, `hunt_r03/c09/1`, `hunt_r03/c09/2`, `hunt_r03/c10/1`, `hunt_r03/c10/2`, `hunt_r04/c08/1`, `hunt_r04/c08/2`, `hunt_r04/c09/1`, `hunt_r04/c09/2`, `hunt_r04/c10/1`, `hunt_r04/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 1307.03181 / 134.836442 / 113.000925 | 1463.87562 / 142.926629 / 118.650971 | 1646.86007 / 151.016815 / 124.301018 | 1855.98516 / 159.107002 / 131.081073 | 2091.25089 / 168.545553 / 137.861129 |

**13 chỉ số phụ (raw):** `move_speed`=1.16; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.5; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** ice 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.han_suong_ho.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.han_suong_ho.signature` Hàn Sương Hồ · Băng Hiệu Lệnh, pack/ally_buff, ratio 0, tầm 5, cap 4, cast/CD 0.8/12s, {"id":"attack_buff","duration_seconds":4,"magnitude":0.18}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.55,"once_per_life":true,"modifier":{"channel":"attack","value":0.1,"duration":5,"existing_allies_max":2},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Hàn Sương Hồ · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r04-c10-leader-han_suong_ho) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r04.essence` ×1 (15%); `tmb.monster.material.r04.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-bich_nhan_toan_nghe"></a>
### R04.10 · Bích Nhãn Toan Nghê — `bich_nhan_toan_nghe`

**Thường · yeu_thu/di_thu · yang · fighter.** Sinh thái: hoang vực, cổ chiến trường. AI candidate: hold, chọn nearest, aggro/leash 6/12, retreat HP 0%; đối sách Tản ra sau lưng hoặc ra khỏi hình quạt.. **Map/camp candidate:** `hunt_r04` Hắc Thạch Cổ Động; 20 bãi: `hunt_r04/c01/1`, `hunt_r04/c01/2`, `hunt_r04/c02/1`, `hunt_r04/c02/2`, `hunt_r04/c03/1`, `hunt_r04/c03/2`, `hunt_r04/c04/1`, `hunt_r04/c04/2`, `hunt_r04/c05/1`, `hunt_r04/c05/2`, `hunt_r04/c06/1`, `hunt_r04/c06/2`, `hunt_r04/c07/1`, `hunt_r04/c07/2`, `hunt_r04/c08/1`, `hunt_r04/c08/2`, `hunt_r04/c09/1`, `hunt_r04/c09/2`, `hunt_r04/c10/1`, `hunt_r04/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 1314.08199 / 141.548082 / 122.499169 | 1471.77183 / 150.040967 / 128.624127 | 1655.74331 / 158.533852 / 134.749085 | 1865.99643 / 167.026737 / 142.099036 | 2102.53118 / 176.935103 / 149.448986 |

**13 chỉ số phụ (raw):** `move_speed`=0.92; `attack_speed`=-0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.045; `crit_damage`=1.6; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** yang 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.bich_nhan_toan_nghe.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.bich_nhan_toan_nghe.signature` Bích Nhãn Toan Nghê · Dương Hoành Tảo, sweep/cone, ratio 1.484, tầm 3.5, cap 4, cast/CD 0.9/9s, {"id":"knockback","duration_seconds":0.5,"magnitude":0.8}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r04` Hắc Thạch Cổ Động (finite).   

**Rơi SOURCE:** Hắc Thạch Cổ Động: `tmb.monster.material.r04.essence` ×1 (10%); `tmb.monster.material.r04.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R04, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r04.essence` ×1 (10%); `tmb.monster.material.r04.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-ho_yeu_mi_su"></a>
### R05.8 · Hồ Yêu Mị Sư — `ho_yeu_mi_su`

**Tinh anh · yeu_thu/yeu_nhan · metal · fighter.** Sinh thái: sơn trại, yêu thành. AI candidate: hold, chọn nearest, aggro/leash 8/12, retreat HP 0%; đối sách Tản ra sau lưng hoặc ra khỏi hình quạt.. **Map/camp candidate:** `hunt_r05` Xích Diễm Cốc; 3 bãi: `hunt_r05/c08/2`, `hunt_r05/c09/1`, `hunt_r05/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 2759.08911 / 242.162098 / 209.572996 | 3090.1798 / 256.691824 / 220.051645 | 3476.45227 / 271.221549 / 230.530295 | 3917.90653 / 285.751275 / 243.104675 | 4414.54257 / 302.702622 / 255.679055 |

**13 chỉ số phụ (raw):** `move_speed`=1.16; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.5; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** metal 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.ho_yeu_mi_su.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.ho_yeu_mi_su.signature` Hồ Yêu Mị Sư · Kim Hoành Tảo, sweep/cone, ratio 1.652, tầm 3.5, cap 4, cast/CD 0.9/8s, {"id":"knockback","duration_seconds":0.5,"magnitude":0.8}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"attack_speed","value":0.12,"duration":5},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Hồ Yêu Mị Sư · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r05-c10-leader-ho_yeu_mi_su) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r05.essence` ×1 (15%); `tmb.monster.material.r05.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-dang_hon_quy"></a>
### R05.7 · Đăng Hồn Quỷ — `dang_hon_quy`

**Tinh anh · quy_toc/quy_toc · nether · assassin.** Sinh thái: nghĩa địa, âm giới. AI candidate: flank, chọn lowest_hp, aggro/leash 8/12, retreat HP 0%; đối sách Bảo vệ mục tiêu máu thấp, giữ khoảng cách.. **Map/camp candidate:** `hunt_r05` Xích Diễm Cốc; 3 bãi: `hunt_r05/c08/1`, `hunt_r05/c09/2`, `hunt_r05/c10/1`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 1242.20303 / 274.786247 / 99.884746 | 1391.26739 / 291.273422 / 104.878984 | 1565.17581 / 307.760597 / 109.873221 | 1763.9283 / 324.247772 / 115.866306 | 1987.52484 / 343.482809 / 121.859391 |

**13 chỉ số phụ (raw):** `move_speed`=1.16; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.5; `crit_resistance`=0.08; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.dang_hon_quy.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.dang_hon_quy.signature` Đăng Hồn Quỷ · Âm Ảnh Tập, assassin/dash_single, ratio 1.947, tầm 6, cap 1, cast/CD 0.65/8s, {"id":"mark","duration_seconds":3,"magnitude":0.12}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"move_speed","value":0.15,"duration":4},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.   

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r05.essence` ×1 (15%); `tmb.monster.material.r05.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-bach_ho_tran_vuc"></a>
### R05.2 · Bạch Hổ Trấn Vực — `bach_ho_tran_vuc`

**Thường · linh_thu/than_thu · yang · guardian.** Sinh thái: thiên vực, thần điện. AI candidate: hold, chọn nearest, aggro/leash 5/12, retreat HP 0%; đối sách Ngừng dồn sát thương khi có giáp; phá thế sau khi hết hiệu lực.. **Map/camp candidate:** `hunt_r05` Xích Diễm Cốc; 20 bãi: `hunt_r05/c01/1`, `hunt_r05/c01/2`, `hunt_r05/c02/1`, `hunt_r05/c02/2`, `hunt_r05/c03/1`, `hunt_r05/c03/2`, `hunt_r05/c04/1`, `hunt_r05/c04/2`, `hunt_r05/c05/1`, `hunt_r05/c05/2`, `hunt_r05/c06/1`, `hunt_r05/c06/2`, `hunt_r05/c07/1`, `hunt_r05/c07/2`, `hunt_r05/c08/1`, `hunt_r05/c08/2`, `hunt_r05/c09/1`, `hunt_r05/c09/2`, `hunt_r05/c10/1`, `hunt_r05/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 2085.13633 / 109.568427 / 262.908494 | 2335.35269 / 116.142533 / 276.053919 | 2627.27178 / 122.716638 / 289.199344 | 2960.89359 / 129.290744 / 304.973853 | 3336.21813 / 136.960534 / 320.748363 |

**13 chỉ số phụ (raw):** `move_speed`=0.92; `attack_speed`=-0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.045; `crit_damage`=1.6; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0.04; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** yang 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.bach_ho_tran_vuc.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.bach_ho_tran_vuc.signature` Bạch Hổ Trấn Vực · Dương Hộ Giáp, guard/self_guard, ratio 0, tầm 0, cap 1, cast/CD 0.6/11s, {"id":"shield","duration_seconds":3,"magnitude":0.24}, interrupt=false. Không có elite trait.

**Tuyến SOURCE:** `hunt_r05` Xích Diễm Cốc (finite).   

**Rơi SOURCE:** Xích Diễm Cốc: `tmb.monster.material.r05.essence` ×1 (10%); `tmb.monster.material.r05.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R05, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r05.essence` ×1 (10%); `tmb.monster.material.r05.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-cot_giap_ma_tuong"></a>
### R06.9 · Cốt Giáp Ma Tướng — `cot_giap_ma_tuong`

**Thường · ma_toc/ma_toc · earth · fighter.** Sinh thái: ma vực, khe nứt. AI candidate: hold, chọn nearest, aggro/leash 5/12, retreat HP 0%; đối sách Tản ra sau lưng hoặc ra khỏi hình quạt.. **Map/camp candidate:** `hunt_r06` U Minh Hoang Nguyên; 20 bãi: `hunt_r06/c01/1`, `hunt_r06/c01/2`, `hunt_r06/c02/1`, `hunt_r06/c02/2`, `hunt_r06/c03/1`, `hunt_r06/c03/2`, `hunt_r06/c04/1`, `hunt_r06/c04/2`, `hunt_r06/c05/1`, `hunt_r06/c05/2`, `hunt_r06/c06/1`, `hunt_r06/c06/2`, `hunt_r06/c07/1`, `hunt_r06/c07/2`, `hunt_r06/c08/1`, `hunt_r06/c08/2`, `hunt_r06/c09/1`, `hunt_r06/c09/2`, `hunt_r06/c10/1`, `hunt_r06/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 3473.38662 / 374.140441 / 323.790278 | 3890.19301 / 396.588867 / 339.979792 | 4376.46714 / 419.037294 / 356.169306 | 4932.209 / 441.48572 / 375.596723 | 5557.41859 / 467.675551 / 395.024139 |

**13 chỉ số phụ (raw):** `move_speed`=1.28; `attack_speed`=0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.09; `crit_damage`=1.6; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** earth 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.cot_giap_ma_tuong.basic`, ratio 1, tầm 1.8, interval 1.7s. **Chiêu quái candidate:** `tmb.monster.skill.cot_giap_ma_tuong.signature` Cốt Giáp Ma Tướng · Thổ Hoành Tảo, sweep/cone, ratio 1.4, tầm 3.5, cap 4, cast/CD 0.9/9s, {"id":"knockback","duration_seconds":0.5,"magnitude":0.8}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r06` U Minh Hoang Nguyên (finite).   

**Rơi SOURCE:** U Minh Hoang Nguyên: `tmb.monster.material.r06.essence` ×1 (10%); `tmb.monster.material.r06.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R06, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r06.essence` ×1 (10%); `tmb.monster.material.r06.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-phu_van_thach_linh"></a>
### R06.8 · Phù Văn Thạch Linh — `phu_van_thach_linh`

**Tinh anh · linh_thu/khoi_loi · earth · fighter.** Sinh thái: di tích, cơ quan điện. AI candidate: hold, chọn nearest, aggro/leash 8/12, retreat HP 0%; đối sách Tản ra sau lưng hoặc ra khỏi hình quạt.. **Map/camp candidate:** `hunt_r06` U Minh Hoang Nguyên; `hunt_r07` Huyết Linh Uyên; 12 bãi: `hunt_r06/c08/1`, `hunt_r06/c08/2`, `hunt_r06/c09/1`, `hunt_r06/c09/2`, `hunt_r06/c10/1`, `hunt_r06/c10/2`, `hunt_r07/c08/1`, `hunt_r07/c08/2`, `hunt_r07/c09/1`, `hunt_r07/c09/2`, `hunt_r07/c10/1`, `hunt_r07/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 4552.49703 / 399.567461 / 345.795443 | 5098.79667 / 423.541509 / 363.085215 | 5736.14625 / 447.515557 / 380.374987 | 6464.54578 / 471.489604 / 401.122713 | 7283.99524 / 499.459327 / 421.87044 |

**13 chỉ số phụ (raw):** `move_speed`=1.16; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.5; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** earth 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.phu_van_thach_linh.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.phu_van_thach_linh.signature` Phù Văn Thạch Linh · Thổ Hoành Tảo, sweep/cone, ratio 1.652, tầm 3.5, cap 4, cast/CD 0.9/8s, {"id":"knockback","duration_seconds":0.5,"magnitude":0.8}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"attack_speed","value":0.12,"duration":5},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Phù Văn Thạch Linh · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r06-c10-leader-phu_van_thach_linh) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r06.essence` ×1 (15%); `tmb.monster.material.r06.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-anh_duc_ma_sat"></a>
### R07.2 · Ảnh Dực Ma Sát — `anh_duc_ma_sat`

**Thường · ma_toc/ma_toc · wind · poison_dot.** Sinh thái: ma vực, khe nứt. AI candidate: kite, chọn nearest, aggro/leash 6/12, retreat HP 0%; đối sách Rời vùng phun độc; giải độc nếu có.. **Map/camp candidate:** `hunt_r07` Huyết Linh Uyên; 10 bãi: `hunt_r07/c01/1`, `hunt_r07/c02/2`, `hunt_r07/c03/1`, `hunt_r07/c04/2`, `hunt_r07/c05/2`, `hunt_r07/c06/2`, `hunt_r07/c07/1`, `hunt_r07/c08/2`, `hunt_r07/c09/1`, `hunt_r07/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 3893.77996 / 374.309188 / 308.106199 | 4361.03356 / 396.76774 / 323.511509 | 4906.16275 / 419.226291 / 338.916819 | 5529.16755 / 441.684842 / 357.403191 | 6230.04794 / 467.886485 / 375.889563 |

**13 chỉ số phụ (raw):** `move_speed`=1.4; `attack_speed`=-0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.03; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0.04. **10 kháng:** wind 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.anh_duc_ma_sat.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.anh_duc_ma_sat.signature` Ảnh Dực Ma Sát · Phong Phệ Độc, poison/cone, ratio 0.954, tầm 3, cap 3, cast/CD 1/11s, {"id":"poison","duration_seconds":4,"magnitude":0.1}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r07` Huyết Linh Uyên (finite).  Thủ Lĩnh: [Ảnh Dực Ma Sát · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r07-c10-leader-anh_duc_ma_sat) 

**Rơi SOURCE:** Huyết Linh Uyên: `tmb.monster.material.r07.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R07, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r07.bone` ×1 (35%); `huyet_thu_tinh_huyet` ×1 (5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-vo_dau_quy_tuong"></a>
### R07.3 · Vô Đầu Quỷ Tướng — `vo_dau_quy_tuong`

**Thường · quy_toc/quy_toc · nether · caster.** Sinh thái: nghĩa địa, âm giới. AI candidate: ranged, chọn cluster, aggro/leash 6/12, retreat HP 0%; đối sách Tản đội hình khỏi vòng báo trước.. **Map/camp candidate:** `hunt_r07` Huyết Linh Uyên; 10 bãi: `hunt_r07/c01/2`, `hunt_r07/c02/1`, `hunt_r07/c03/2`, `hunt_r07/c04/1`, `hunt_r07/c05/1`, `hunt_r07/c06/1`, `hunt_r07/c07/2`, `hunt_r07/c08/1`, `hunt_r07/c09/2`, `hunt_r07/c10/1`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 2538.14428 / 627.792518 / 219.647101 | 2842.72159 / 665.460069 / 230.629456 | 3198.06179 / 703.12762 / 241.611811 | 3604.16487 / 740.795171 / 254.790637 | 4061.03084 / 784.740647 / 267.969463 |

**13 chỉ số phụ (raw):** `move_speed`=1.4; `attack_speed`=-0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.03; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.vo_dau_quy_tuong.basic`, ratio 1, tầm 5, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.vo_dau_quy_tuong.signature` Vô Đầu Quỷ Tướng · Âm Linh Bạo, caster/circle, ratio 1.431, tầm 6, cap 4, cast/CD 1.2/11s, {"id":"slow","duration_seconds":2,"magnitude":0.25}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r07` Huyết Linh Uyên (finite).   

**Rơi SOURCE:** Huyết Linh Uyên: `tmb.monster.material.r07.essence` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R07, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r07.essence` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-han_duc_yeu_nga"></a>
### R08.9 · Hàn Dực Yêu Nga — `han_duc_yeu_nga`

**Tinh anh · yeu_thu/trung_yeu · ice · ranged_attacker.** Sinh thái: địa huyệt, trùng tổ. AI candidate: ranged, chọn highest_defense, aggro/leash 9/12, retreat HP 0%; đối sách Đổi mục tiêu chịu đòn, tránh đường đạn.. **Map/camp candidate:** `hunt_r08` Hư Phong Vực; `hunt_r09` Vạn Yêu Thành; 12 bãi: `hunt_r08/c08/1`, `hunt_r08/c08/2`, `hunt_r08/c09/1`, `hunt_r08/c09/2`, `hunt_r08/c10/1`, `hunt_r08/c10/2`, `hunt_r09/c08/1`, `hunt_r09/c08/2`, `hunt_r09/c09/1`, `hunt_r09/c09/2`, `hunt_r09/c10/1`, `hunt_r09/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 8438.54128 / 1210.09365 / 789.841053 | 9451.16624 / 1282.69927 / 829.333105 | 10632.562 / 1355.30489 / 868.825158 | 11982.7286 / 1427.91051 / 916.215621 | 13501.666 / 1512.61707 / 963.606084 |

**13 chỉ số phụ (raw):** `move_speed`=1.16; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.5; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** ice 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.han_duc_yeu_nga.basic`, ratio 1, tầm 5, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.han_duc_yeu_nga.signature` Hàn Dực Yêu Nga · Băng Phá Giáp, artillery/projectile, ratio 1.77, tầm 7, cap 1, cast/CD 0.9/8s, {"id":"defense_down","duration_seconds":3,"magnitude":0.16}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"attack_speed","value":0.12,"duration":5},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Hàn Dực Yêu Nga · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r08-c10-leader-han_duc_yeu_nga) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r08.essence` ×1 (15%); `tmb.monster.material.r08.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hac_lan_ngu_yeu"></a>
### R08.5 · Hắc Lân Ngư Yêu — `hac_lan_ngu_yeu`

**Thường · yeu_thu/thuy_yeu · nether · fighter.** Sinh thái: thủy vực, hàn đàm. AI candidate: hold, chọn nearest, aggro/leash 7/12, retreat HP 0%; đối sách Tản ra sau lưng hoặc ra khỏi hình quạt.. **Map/camp candidate:** `hunt_r08` Hư Phong Vực; 20 bãi: `hunt_r08/c01/1`, `hunt_r08/c01/2`, `hunt_r08/c02/1`, `hunt_r08/c02/2`, `hunt_r08/c03/1`, `hunt_r08/c03/2`, `hunt_r08/c04/1`, `hunt_r08/c04/2`, `hunt_r08/c05/1`, `hunt_r08/c05/2`, `hunt_r08/c06/1`, `hunt_r08/c06/2`, `hunt_r08/c07/1`, `hunt_r08/c07/2`, `hunt_r08/c08/1`, `hunt_r08/c08/2`, `hunt_r08/c09/1`, `hunt_r08/c09/2`, `hunt_r08/c10/1`, `hunt_r08/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 8401.79569 / 905.010553 / 783.218243 | 9410.01118 / 959.311186 / 822.379155 | 10586.2626 / 1013.61182 / 861.540067 | 11930.5499 / 1067.91245 / 908.533161 | 13442.8731 / 1131.26319 / 955.526256 |

**13 chỉ số phụ (raw):** `move_speed`=1.04; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.hac_lan_ngu_yeu.basic`, ratio 1, tầm 1.8, interval 2.1s. **Chiêu quái candidate:** `tmb.monster.skill.hac_lan_ngu_yeu.signature` Hắc Lân Ngư Yêu · Âm Hoành Tảo, sweep/cone, ratio 1.568, tầm 3.5, cap 4, cast/CD 0.9/10s, {"id":"knockback","duration_seconds":0.5,"magnitude":0.8}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r08` Hư Phong Vực (finite).   

**Rơi SOURCE:** Hư Phong Vực: `tmb.monster.material.r08.essence` ×1 (10%); `tmb.monster.material.r08.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R08, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r08.essence` ×1 (10%); `tmb.monster.material.r08.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-kim_vu_ung"></a>
### R09.5 · Kim Vũ Ưng — `kim_vu_ung`

**Thường · yeu_thu/yeu_thu · metal · fighter.** Sinh thái: rừng núi, hang động. AI candidate: hold, chọn nearest, aggro/leash 6/12, retreat HP 0%; đối sách Tản ra sau lưng hoặc ra khỏi hình quạt.. **Map/camp candidate:** `hunt_r09` Vạn Yêu Thành; 20 bãi: `hunt_r09/c01/1`, `hunt_r09/c01/2`, `hunt_r09/c02/1`, `hunt_r09/c02/2`, `hunt_r09/c03/1`, `hunt_r09/c03/2`, `hunt_r09/c04/1`, `hunt_r09/c04/2`, `hunt_r09/c05/1`, `hunt_r09/c05/2`, `hunt_r09/c06/1`, `hunt_r09/c06/2`, `hunt_r09/c07/1`, `hunt_r09/c07/2`, `hunt_r09/c08/1`, `hunt_r09/c08/2`, `hunt_r09/c09/1`, `hunt_r09/c09/2`, `hunt_r09/c10/1`, `hunt_r09/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 13862.9629 / 1493.26741 / 1292.3101 | 15526.5184 / 1582.86346 / 1356.9256 | 17467.3332 / 1672.4595 / 1421.54111 | 19685.4073 / 1762.05555 / 1499.07972 | 22180.7406 / 1866.58427 / 1576.61832 |

**13 chỉ số phụ (raw):** `move_speed`=1.16; `attack_speed`=0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.09; `crit_damage`=1.5; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** metal 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.kim_vu_ung.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.kim_vu_ung.signature` Kim Vũ Ưng · Kim Hoành Tảo, sweep/cone, ratio 1.484, tầm 3.5, cap 4, cast/CD 0.9/8s, {"id":"knockback","duration_seconds":0.5,"magnitude":0.8}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r09` Vạn Yêu Thành (finite).  Thủ Lĩnh: [Kim Vũ Ưng · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r09-c10-leader-kim_vu_ung) 

**Rơi SOURCE:** Vạn Yêu Thành: `tmb.monster.material.r09.essence` ×1 (10%); `tmb.monster.material.r09.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R09, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r09.essence` ×1 (10%); `tmb.monster.material.r09.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hac_lien_ma_nu"></a>
### R10.8 · Hắc Liên Ma Nữ — `hac_lien_ma_nu`

**Tinh anh · ma_toc/ma_toc · nether · assassin.** Sinh thái: ma vực, khe nứt. AI candidate: flank, chọn lowest_hp, aggro/leash 8/12, retreat HP 0%; đối sách Bảo vệ mục tiêu máu thấp, giữ khoảng cách.. **Map/camp candidate:** `hunt_r10` Thiên Kiếp Hoang Địa; 3 bãi: `hunt_r10/c08/2`, `hunt_r10/c09/1`, `hunt_r10/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 15647.6646 / 3461.40119 / 1258.21865 | 17525.3844 / 3669.08526 / 1321.12958 | 19716.0574 / 3876.76933 / 1384.04051 | 22219.6838 / 4084.4534 / 1459.53363 | 25036.2634 / 4326.75149 / 1535.02675 |

**13 chỉ số phụ (raw):** `move_speed`=0.92; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.hac_lien_ma_nu.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.hac_lien_ma_nu.signature` Hắc Liên Ma Nữ · Âm Ảnh Tập, assassin/dash_single, ratio 1.947, tầm 6, cap 1, cast/CD 0.65/9s, {"id":"mark","duration_seconds":3,"magnitude":0.12}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"move_speed","value":0.15,"duration":4},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Hắc Liên Ma Nữ · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r10-c10-leader-hac_lien_ma_nu) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r10.essence` ×1 (15%); `tmb.monster.material.r10.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-da_du_quy"></a>
### R10.9 · Dạ Du Quỷ — `da_du_quy`

**Tinh anh · quy_toc/quy_toc · nether · controller.** Sinh thái: nghĩa địa, âm giới. AI candidate: zone, chọn cluster, aggro/leash 8/12, retreat HP 0%; đối sách Không đứng tụm; rời vùng pháp trận.. **Map/camp candidate:** `hunt_r10` Thiên Kiếp Hoang Địa; 3 bãi: `hunt_r10/c08/1`, `hunt_r10/c09/2`, `hunt_r10/c10/1`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 27038.5468 / 2548.42842 / 2284.73866 | 30283.1724 / 2701.33413 / 2398.97559 | 34068.5689 / 2854.23983 / 2513.21252 | 38394.7364 / 3007.14554 / 2650.29684 | 43261.6748 / 3185.53553 / 2787.38116 |

**13 chỉ số phụ (raw):** `move_speed`=0.92; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0.06; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.da_du_quy.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.da_du_quy.signature` Dạ Du Quỷ · Âm Trói Linh, control/circle, ratio 0.944, tầm 5, cap 3, cast/CD 1.1/12s, {"id":"root","duration_seconds":1.5,"magnitude":0.18}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"effect_resistance","value":0.12,"duration":4},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.   

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r10.essence` ×1 (15%); `tmb.monster.material.r10.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-bach_cot_cuu_anh"></a>
### R10.9 · Bạch Cốt Cửu Anh — `bach_cot_cuu_anh`

**Thường · yeu_thu/di_thu · earth · guardian.** Sinh thái: hoang vực, cổ chiến trường. AI candidate: hold, chọn nearest, aggro/leash 5/12, retreat HP 0%; đối sách Ngừng dồn sát thương khi có giáp; phá thế sau khi hết hiệu lực.. **Map/camp candidate:** `hunt_r10` Thiên Kiếp Hoang Địa; 20 bãi: `hunt_r10/c01/1`, `hunt_r10/c01/2`, `hunt_r10/c02/1`, `hunt_r10/c02/2`, `hunt_r10/c03/1`, `hunt_r10/c03/2`, `hunt_r10/c04/1`, `hunt_r10/c04/2`, `hunt_r10/c05/1`, `hunt_r10/c05/2`, `hunt_r10/c06/1`, `hunt_r10/c06/2`, `hunt_r10/c07/1`, `hunt_r10/c07/2`, `hunt_r10/c08/1`, `hunt_r10/c08/2`, `hunt_r10/c09/1`, `hunt_r10/c09/2`, `hunt_r10/c10/1`, `hunt_r10/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 31362.7943 / 1648.03231 / 3954.43928 | 35126.3296 / 1746.91425 / 4152.16125 | 39517.1208 / 1845.79618 / 4349.88321 | 44535.1679 / 1944.67812 / 4587.14957 | 50180.4709 / 2060.04038 / 4824.41593 |

**13 chỉ số phụ (raw):** `move_speed`=1.28; `attack_speed`=0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.09; `crit_damage`=1.6; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0.04; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** earth 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.bach_cot_cuu_anh.basic`, ratio 1, tầm 1.8, interval 1.7s. **Chiêu quái candidate:** `tmb.monster.skill.bach_cot_cuu_anh.signature` Bạch Cốt Cửu Anh · Thổ Hộ Giáp, guard/self_guard, ratio 0, tầm 0, cap 1, cast/CD 0.6/11s, {"id":"shield","duration_seconds":3,"magnitude":0.24}, interrupt=false. Không có elite trait.

**Tuyến SOURCE:** `hunt_r10` Thiên Kiếp Hoang Địa (finite).   

**Rơi SOURCE:** Thiên Kiếp Hoang Địa: `tmb.monster.material.r10.essence` ×1 (10%); `tmb.monster.material.r10.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R10, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r10.essence` ×1 (10%); `tmb.monster.material.r10.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-u_minh_mieu"></a>
### R11.1 · U Minh Miêu — `u_minh_mieu`

**Thường · yeu_thu/yeu_thu · nether · guardian.** Sinh thái: rừng núi, hang động. AI candidate: hold, chọn nearest, aggro/leash 5/12, retreat HP 0%; đối sách Ngừng dồn sát thương khi có giáp; phá thế sau khi hết hiệu lực.. **Map/camp candidate:** `hunt_r11` Tiên Linh Sơn; 20 bãi: `hunt_r11/c01/1`, `hunt_r11/c01/2`, `hunt_r11/c02/1`, `hunt_r11/c02/2`, `hunt_r11/c03/1`, `hunt_r11/c03/2`, `hunt_r11/c04/1`, `hunt_r11/c04/2`, `hunt_r11/c05/1`, `hunt_r11/c05/2`, `hunt_r11/c06/1`, `hunt_r11/c06/2`, `hunt_r11/c07/1`, `hunt_r11/c07/2`, `hunt_r11/c08/1`, `hunt_r11/c08/2`, `hunt_r11/c09/1`, `hunt_r11/c09/2`, `hunt_r11/c10/1`, `hunt_r11/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 40850.8311 / 2146.60367 / 5150.75696 | 45752.9308 / 2275.39989 / 5408.29481 | 51472.0472 / 2404.19611 / 5665.83266 | 58008.1801 / 2532.99233 / 5974.87808 | 65361.3297 / 2683.25459 / 6283.9235 |

**13 chỉ số phụ (raw):** `move_speed`=1.4; `attack_speed`=-0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.045; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0.04; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.u_minh_mieu.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.u_minh_mieu.signature` U Minh Miêu · Âm Hộ Giáp, guard/self_guard, ratio 0, tầm 0, cap 1, cast/CD 0.6/12s, {"id":"shield","duration_seconds":3,"magnitude":0.24}, interrupt=false. Không có elite trait.

**Tuyến SOURCE:** `hunt_r11` Tiên Linh Sơn (finite).   

**Rơi SOURCE:** Tiên Linh Sơn: `linh_thu_cot_ngoc` ×1 (15%); `tmb.monster.material.r11.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R11, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `linh_thu_cot_ngoc` ×1 (15%); `tmb.monster.material.r11.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-huyen_vu_tran_hai"></a>
### R11.8 · Huyền Vũ Trấn Hải — `huyen_vu_tran_hai`

**Tinh anh · linh_thu/than_thu · water · fighter.** Sinh thái: thiên vực, thần điện. AI candidate: hold, chọn nearest, aggro/leash 8/12, retreat HP 0%; đối sách Tản ra sau lưng hoặc ra khỏi hình quạt.. **Map/camp candidate:** `hunt_r11` Tiên Linh Sơn; 6 bãi: `hunt_r11/c08/1`, `hunt_r11/c08/2`, `hunt_r11/c09/1`, `hunt_r11/c09/2`, `hunt_r11/c10/1`, `hunt_r11/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 55676.1751 / 4886.63426 / 4229.01267 | 62357.3161 / 5179.83231 / 4440.4633 | 70151.9806 / 5473.03037 / 4651.91394 | 79060.1686 / 5766.22843 / 4905.6547 | 89081.8801 / 6108.29282 / 5159.39546 |

**13 chỉ số phụ (raw):** `move_speed`=1.16; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.5; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** water 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.huyen_vu_tran_hai.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.huyen_vu_tran_hai.signature` Huyền Vũ Trấn Hải · Thủy Hoành Tảo, sweep/cone, ratio 1.652, tầm 3.5, cap 4, cast/CD 0.9/8s, {"id":"knockback","duration_seconds":0.5,"magnitude":0.8}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"attack_speed","value":0.12,"duration":5},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.   

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `linh_thu_cot_ngoc` ×1 (22.5%); `tmb.monster.material.r11.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-liet_hoa_su"></a>
### R12.4 · Liệt Hỏa Sư — `liet_hoa_su`

**Thường · yeu_thu/yeu_thu · fire · assassin.** Sinh thái: rừng núi, hang động. AI candidate: flank, chọn lowest_hp, aggro/leash 5/12, retreat HP 0%; đối sách Bảo vệ mục tiêu máu thấp, giữ khoảng cách.. **Map/camp candidate:** `hunt_r12` Địa Tiên Cổ Điện; 20 bãi: `hunt_r12/c01/1`, `hunt_r12/c01/2`, `hunt_r12/c02/1`, `hunt_r12/c02/2`, `hunt_r12/c03/1`, `hunt_r12/c03/2`, `hunt_r12/c04/1`, `hunt_r12/c04/2`, `hunt_r12/c05/1`, `hunt_r12/c05/2`, `hunt_r12/c06/1`, `hunt_r12/c06/2`, `hunt_r12/c07/1`, `hunt_r12/c07/2`, `hunt_r12/c08/1`, `hunt_r12/c08/2`, `hunt_r12/c09/1`, `hunt_r12/c09/2`, `hunt_r12/c10/1`, `hunt_r12/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 28037.2071 / 7611.64006 / 2766.82965 | 31401.672 / 8068.33846 / 2905.17113 | 35326.881 / 8525.03687 / 3043.51262 | 39812.8341 / 8981.73527 / 3209.5224 | 44859.5314 / 9514.55007 / 3375.53217 |

**13 chỉ số phụ (raw):** `move_speed`=0.8; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.5; `crit_resistance`=0.02; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** fire 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.liet_hoa_su.basic`, ratio 1, tầm 1.8, interval 1.7s. **Chiêu quái candidate:** `tmb.monster.skill.liet_hoa_su.signature` Liệt Hỏa Sư · Hỏa Ảnh Tập, assassin/dash_single, ratio 1.65, tầm 6, cap 1, cast/CD 0.65/8s, {"id":"mark","duration_seconds":3,"magnitude":0.12}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r12` Địa Tiên Cổ Điện (finite).   

**Rơi SOURCE:** Địa Tiên Cổ Điện: `tmb.monster.material.r12.essence` ×1 (10%); `tmb.monster.material.r12.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R12, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r12.essence` ×1 (10%); `tmb.monster.material.r12.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-bang_phach_loc"></a>
### R12.7 · Băng Phách Lộc — `bang_phach_loc`

**Tinh anh · yeu_thu/yeu_thu · ice · pack_leader.** Sinh thái: rừng núi, hang động. AI candidate: pack, chọn allies, aggro/leash 6/12, retreat HP 0%; đối sách Ưu tiên hạ thủ lĩnh trước khi đàn được cường hóa.. **Map/camp candidate:** `hunt_r12` Địa Tiên Cổ Điện; `hunt_r13` Thiên Vũ Đài; 12 bãi: `hunt_r12/c08/1`, `hunt_r12/c08/2`, `hunt_r12/c09/1`, `hunt_r12/c09/2`, `hunt_r12/c10/1`, `hunt_r12/c10/2`, `hunt_r13/c08/1`, `hunt_r13/c08/2`, `hunt_r13/c09/1`, `hunt_r13/c09/2`, `hunt_r13/c10/1`, `hunt_r13/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 77549.9398 / 7407.62244 / 5210.30784 | 86855.9325 / 7852.07979 / 5470.82324 | 97712.9241 / 8296.53713 / 5731.33863 | 110120.914 / 8740.99448 / 6043.9571 | 124079.904 / 9259.52805 / 6356.57557 |

**13 chỉ số phụ (raw):** `move_speed`=0.92; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** ice 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.bang_phach_loc.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.bang_phach_loc.signature` Băng Phách Lộc · Băng Hiệu Lệnh, pack/ally_buff, ratio 0, tầm 5, cap 4, cast/CD 0.8/13s, {"id":"attack_buff","duration_seconds":4,"magnitude":0.18}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.55,"once_per_life":true,"modifier":{"channel":"attack","value":0.1,"duration":5,"existing_allies_max":2},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Băng Phách Lộc · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r12-c10-leader-bang_phach_loc) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r12.essence` ×1 (15%); `tmb.monster.material.r12.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hac_vu_yeu_tuong"></a>
### R13.9 · Hắc Vũ Yêu Tướng — `hac_vu_yeu_tuong`

**Thường · yeu_thu/yeu_nhan · nether · berserker.** Sinh thái: sơn trại, yêu thành. AI candidate: rush, chọn nearest, aggro/leash 7/12, retreat HP 0%; đối sách Đọc hướng lao, tránh khỏi đường xung kích.. **Map/camp candidate:** `hunt_r13` Thiên Vũ Đài; 20 bãi: `hunt_r13/c01/1`, `hunt_r13/c01/2`, `hunt_r13/c02/1`, `hunt_r13/c02/2`, `hunt_r13/c03/1`, `hunt_r13/c03/2`, `hunt_r13/c04/1`, `hunt_r13/c04/2`, `hunt_r13/c05/1`, `hunt_r13/c05/2`, `hunt_r13/c06/1`, `hunt_r13/c06/2`, `hunt_r13/c07/1`, `hunt_r13/c07/2`, `hunt_r13/c08/1`, `hunt_r13/c08/2`, `hunt_r13/c09/1`, `hunt_r13/c09/2`, `hunt_r13/c10/1`, `hunt_r13/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 95263.1623 / 11958.9623 / 8075.80718 | 106694.742 / 12676.5 / 8479.59754 | 120031.585 / 13394.0378 / 8883.38789 | 135273.69 / 14111.5755 / 9367.93632 | 152421.06 / 14948.7029 / 9852.48475 |

**13 chỉ số phụ (raw):** `move_speed`=1.28; `attack_speed`=-0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.03; `crit_damage`=1.6; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.hac_vu_yeu_tuong.basic`, ratio 1, tầm 1.8, interval 2.1s. **Chiêu quái candidate:** `tmb.monster.skill.hac_vu_yeu_tuong.signature` Hắc Vũ Yêu Tướng · Âm Xung Kích, charge/charge_line, ratio 1.736, tầm 5, cap 1, cast/CD 0.8/8s, {"id":"stagger","duration_seconds":0.6,"magnitude":0.15}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r13` Thiên Vũ Đài (finite).  Thủ Lĩnh: [Hắc Vũ Yêu Tướng · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r13-c10-leader-hac_vu_yeu_tuong) 

**Rơi SOURCE:** Thiên Vũ Đài: `tmb.monster.material.r13.essence` ×1 (15%); `tmb.monster.material.r13.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R13, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r13.essence` ×1 (15%); `tmb.monster.material.r13.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-bach_cot_yeu_nhan"></a>
### R14.2 · Bạch Cốt Yêu Nhân — `bach_cot_yeu_nhan`

**Thường · yeu_thu/yeu_nhan · earth · assassin.** Sinh thái: sơn trại, yêu thành. AI candidate: flank, chọn lowest_hp, aggro/leash 8/12, retreat HP 0%; đối sách Bảo vệ mục tiêu máu thấp, giữ khoảng cách.. **Map/camp candidate:** `hunt_r14` Huyền Băng Thiên Hồ; 20 bãi: `hunt_r14/c01/1`, `hunt_r14/c01/2`, `hunt_r14/c02/1`, `hunt_r14/c02/2`, `hunt_r14/c03/1`, `hunt_r14/c03/2`, `hunt_r14/c04/1`, `hunt_r14/c04/2`, `hunt_r14/c05/1`, `hunt_r14/c05/2`, `hunt_r14/c06/1`, `hunt_r14/c06/2`, `hunt_r14/c07/1`, `hunt_r14/c07/2`, `hunt_r14/c08/1`, `hunt_r14/c08/2`, `hunt_r14/c09/1`, `hunt_r14/c09/2`, `hunt_r14/c10/1`, `hunt_r14/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 71949.5677 / 19533.1229 / 7100.28629 | 80583.5159 / 20705.1103 / 7455.30061 | 90656.4554 / 21877.0976 / 7810.31492 | 102168.386 / 23049.085 / 8236.3321 | 115119.308 / 24416.4036 / 8662.34928 |

**13 chỉ số phụ (raw):** `move_speed`=1.4; `attack_speed`=-0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.045; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** earth 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.bach_cot_yeu_nhan.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.bach_cot_yeu_nhan.signature` Bạch Cốt Yêu Nhân · Thổ Ảnh Tập, assassin/dash_single, ratio 1.947, tầm 6, cap 1, cast/CD 0.65/10s, {"id":"mark","duration_seconds":3,"magnitude":0.12}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r14` Huyền Băng Thiên Hồ (finite).  Thủ Lĩnh: [Bạch Cốt Yêu Nhân · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r14-c10-leader-bach_cot_yeu_nhan) 

**Rơi SOURCE:** Huyền Băng Thiên Hồ: `tmb.monster.material.r14.essence` ×1 (15%); `tmb.monster.material.r14.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R14, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r14.essence` ×1 (15%); `tmb.monster.material.r14.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hac_giac_yeu_vien"></a>
### R15.6 · Hắc Giác Yêu Viên — `hac_giac_yeu_vien`

**Thường · yeu_thu/yeu_thu · nether · guardian.** Sinh thái: rừng núi, hang động. AI candidate: hold, chọn nearest, aggro/leash 5/12, retreat HP 0%; đối sách Ngừng dồn sát thương khi có giáp; phá thế sau khi hết hiệu lực.. **Map/camp candidate:** `hunt_r15` Tiên Tủy Hải; 10 bãi: `hunt_r15/c01/1`, `hunt_r15/c02/2`, `hunt_r15/c03/1`, `hunt_r15/c04/1`, `hunt_r15/c04/2`, `hunt_r15/c06/2`, `hunt_r15/c07/1`, `hunt_r15/c08/2`, `hunt_r15/c09/1`, `hunt_r15/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 351012.673 / 18444.7923 / 44258.1197 | 393134.194 / 19551.4798 / 46471.0257 | 442275.968 / 20658.1673 / 48683.9316 | 498437.996 / 21764.8549 / 51339.4188 | 561620.277 / 23055.9903 / 53994.906 |

**13 chỉ số phụ (raw):** `move_speed`=1.28; `attack_speed`=-0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.045; `crit_damage`=1.6; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0.04; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.hac_giac_yeu_vien.basic`, ratio 1, tầm 1.8, interval 1.7s. **Chiêu quái candidate:** `tmb.monster.skill.hac_giac_yeu_vien.signature` Hắc Giác Yêu Viên · Âm Hộ Giáp, guard/self_guard, ratio 0, tầm 0, cap 1, cast/CD 0.6/11s, {"id":"shield","duration_seconds":3,"magnitude":0.24}, interrupt=false. Không có elite trait.

**Tuyến SOURCE:** `hunt_r15` Tiên Tủy Hải (finite).   

**Rơi SOURCE:** Tiên Tủy Hải: `tmb.monster.material.r15.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R15, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r15.bone` ×1 (35%); `tien_thu_chan_cot` ×1 (5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-quy_hoa_phap_su"></a>
### R15.1 · Quỷ Hỏa Pháp Sư — `quy_hoa_phap_su`

**Thường · quy_toc/quy_toc · fire · caster.** Sinh thái: nghĩa địa, âm giới. AI candidate: ranged, chọn highest_hp, aggro/leash 8/12, retreat HP 0%; đối sách Ngắt thi triển hoặc rời tầm đánh.. **Map/camp candidate:** `hunt_r15` Tiên Tủy Hải; 10 bãi: `hunt_r15/c01/2`, `hunt_r15/c02/1`, `hunt_r15/c03/2`, `hunt_r15/c05/1`, `hunt_r15/c05/2`, `hunt_r15/c06/1`, `hunt_r15/c07/2`, `hunt_r15/c08/1`, `hunt_r15/c09/2`, `hunt_r15/c10/1`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 131435.72 / 32509.7208 / 11374.245 | 147208.007 / 34460.3041 / 11942.9573 | 165609.008 / 36410.8873 / 12511.6695 | 186638.723 / 38361.4706 / 13194.1242 | 210297.153 / 40637.151 / 13876.5789 |

**13 chỉ số phụ (raw):** `move_speed`=1.4; `attack_speed`=-0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.045; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** fire 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.quy_hoa_phap_su.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.quy_hoa_phap_su.signature` Quỷ Hỏa Pháp Sư · Hỏa Nhiếp Hồn, drain/single, ratio 1.357, tầm 4, cap 1, cast/CD 1/12s, {"id":"lifesteal","duration_seconds":0,"magnitude":0.25}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r15` Tiên Tủy Hải (finite).   

**Rơi SOURCE:** Tiên Tủy Hải: `tmb.monster.material.r15.essence` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R15, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r15.essence` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-dia_nguc_ma_soai"></a>
### R16.3 · Địa Ngục Ma Soái — `dia_nguc_ma_soai`

**Thường · ma_toc/ma_toc · nether · assassin.** Sinh thái: ma vực, khe nứt. AI candidate: flank, chọn lowest_hp, aggro/leash 5/12, retreat HP 0%; đối sách Bảo vệ mục tiêu máu thấp, giữ khoảng cách.. **Map/camp candidate:** `hunt_r16` Kim Tiên Cấm Địa; 20 bãi: `hunt_r16/c01/1`, `hunt_r16/c01/2`, `hunt_r16/c02/1`, `hunt_r16/c02/2`, `hunt_r16/c03/1`, `hunt_r16/c03/2`, `hunt_r16/c04/1`, `hunt_r16/c04/2`, `hunt_r16/c05/1`, `hunt_r16/c05/2`, `hunt_r16/c06/1`, `hunt_r16/c06/2`, `hunt_r16/c07/1`, `hunt_r16/c07/2`, `hunt_r16/c08/1`, `hunt_r16/c08/2`, `hunt_r16/c09/1`, `hunt_r16/c09/2`, `hunt_r16/c10/1`, `hunt_r16/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 201759.179 / 54774.2948 / 19910.4453 | 225970.281 / 58060.7525 / 20905.9676 | 254216.566 / 61347.2102 / 21901.4898 | 286498.034 / 64633.6679 / 23096.1166 | 322814.687 / 68467.8686 / 24290.7433 |

**13 chỉ số phụ (raw):** `move_speed`=0.8; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.5; `crit_resistance`=0.02; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.dia_nguc_ma_soai.basic`, ratio 1, tầm 1.8, interval 1.7s. **Chiêu quái candidate:** `tmb.monster.skill.dia_nguc_ma_soai.signature` Địa Ngục Ma Soái · Âm Ảnh Tập, assassin/dash_single, ratio 1.65, tầm 6, cap 1, cast/CD 0.65/8s, {"id":"mark","duration_seconds":3,"magnitude":0.12}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r16` Kim Tiên Cấm Địa (finite).   

**Rơi SOURCE:** Kim Tiên Cấm Địa: `tmb.monster.material.r16.essence` ×1 (15%); `tmb.monster.material.r16.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R16, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r16.essence` ×1 (15%); `tmb.monster.material.r16.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hac_phong_cung_ky"></a>
### R16.8 · Hắc Phong Cùng Kỳ — `hac_phong_cung_ky`

**Tinh anh · yeu_thu/di_thu · wind · berserker.** Sinh thái: hoang vực, cổ chiến trường. AI candidate: rush, chọn nearest, aggro/leash 8/12, retreat HP 0%; đối sách Đọc hướng lao, tránh khỏi đường xung kích.. **Map/camp candidate:** `hunt_r15` Tiên Tủy Hải; `hunt_r16` Kim Tiên Cấm Địa; 12 bãi: `hunt_r15/c08/1`, `hunt_r15/c08/2`, `hunt_r15/c09/1`, `hunt_r15/c09/2`, `hunt_r15/c10/1`, `hunt_r15/c10/2`, `hunt_r16/c08/1`, `hunt_r16/c08/2`, `hunt_r16/c09/1`, `hunt_r16/c09/2`, `hunt_r16/c10/1`, `hunt_r16/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 560884.412 / 65021.7197 / 42128.3095 | 628190.542 / 68923.0229 / 44234.7249 | 706714.359 / 72824.3261 / 46341.1404 | 796455.865 / 76725.6293 / 48868.839 | 897415.06 / 81277.1497 / 51396.5375 |

**13 chỉ số phụ (raw):** `move_speed`=0.92; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** wind 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.hac_phong_cung_ky.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.hac_phong_cung_ky.signature` Hắc Phong Cùng Kỳ · Phong Xung Kích, charge/charge_line, ratio 1.829, tầm 5, cap 1, cast/CD 0.8/8s, {"id":"stagger","duration_seconds":0.6,"magnitude":0.15}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"attack_speed","value":0.12,"duration":5},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Hắc Phong Cùng Kỳ · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r16-c10-leader-hac_phong_cung_ky) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r16.essence` ×1 (22.5%); `tmb.monster.material.r16.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-bich_lan_yeu_co"></a>
### R17.8 · Bích Lân Yêu Cơ — `bich_lan_yeu_co`

**Tinh anh · yeu_thu/yeu_nhan · metal · fighter.** Sinh thái: sơn trại, yêu thành. AI candidate: hold, chọn nearest, aggro/leash 6/12, retreat HP 0%; đối sách Tản ra sau lưng hoặc ra khỏi hình quạt.. **Map/camp candidate:** `hunt_r17` Thái Ất Lôi Trì; `hunt_r18` Đại La Cốt Hải; 6 bãi: `hunt_r17/c08/2`, `hunt_r17/c09/1`, `hunt_r17/c10/2`, `hunt_r18/c08/2`, `hunt_r18/c09/1`, `hunt_r18/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 1123499.95 / 98608.3066 / 85338.0376 | 1258319.94 / 104524.805 / 89604.9395 | 1415609.94 / 110441.303 / 93871.8413 | 1595369.93 / 116357.802 / 98992.1236 | 1797599.92 / 123260.383 / 104112.406 |

**13 chỉ số phụ (raw):** `move_speed`=0.92; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** metal 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.bich_lan_yeu_co.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.bich_lan_yeu_co.signature` Bích Lân Yêu Cơ · Kim Hoành Tảo, sweep/cone, ratio 1.484, tầm 3.5, cap 4, cast/CD 0.9/9s, {"id":"knockback","duration_seconds":0.5,"magnitude":0.8}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"attack_speed","value":0.12,"duration":5},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Bích Lân Yêu Cơ · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r17-c10-leader-bich_lan_yeu_co) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r17.essence` ×1 (22.5%); `tmb.monster.material.r17.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-am_ha_quy_tuong"></a>
### R17.7 · Âm Hà Quỷ Tướng — `am_ha_quy_tuong`

**Tinh anh · quy_toc/quy_toc · water · assassin.** Sinh thái: nghĩa địa, âm giới. AI candidate: flank, chọn lowest_hp, aggro/leash 6/12, retreat HP 0%; đối sách Bảo vệ mục tiêu máu thấp, giữ khoảng cách.. **Map/camp candidate:** `hunt_r17` Thái Ất Lôi Trì; `hunt_r18` Đại La Cốt Hải; 6 bãi: `hunt_r17/c08/1`, `hunt_r17/c09/2`, `hunt_r17/c10/1`, `hunt_r18/c08/1`, `hunt_r18/c09/2`, `hunt_r18/c10/1`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 505824.562 / 111892.847 / 40673.0276 | 566523.509 / 118606.418 / 42706.679 | 637338.948 / 125319.988 / 44740.3304 | 718270.878 / 132033.559 / 47180.712 | 809319.299 / 139866.059 / 49621.0937 |

**13 chỉ số phụ (raw):** `move_speed`=0.92; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** water 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.am_ha_quy_tuong.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.am_ha_quy_tuong.signature` Âm Hà Quỷ Tướng · Thủy Ảnh Tập, assassin/dash_single, ratio 1.749, tầm 6, cap 1, cast/CD 0.65/9s, {"id":"mark","duration_seconds":3,"magnitude":0.12}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"move_speed","value":0.15,"duration":4},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.   

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r17.essence` ×1 (22.5%); `tmb.monster.material.r17.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-bang_phach_giao"></a>
### R17.4 · Băng Phách Giao — `bang_phach_giao`

**Thường · yeu_thu/thuy_yeu · ice · berserker.** Sinh thái: thủy vực, hàn đàm. AI candidate: rush, chọn nearest, aggro/leash 6/12, retreat HP 0%; đối sách Đọc hướng lao, tránh khỏi đường xung kích.. **Map/camp candidate:** `hunt_r17` Thái Ất Lôi Trì; 20 bãi: `hunt_r17/c01/1`, `hunt_r17/c01/2`, `hunt_r17/c02/1`, `hunt_r17/c02/2`, `hunt_r17/c03/1`, `hunt_r17/c03/2`, `hunt_r17/c04/1`, `hunt_r17/c04/2`, `hunt_r17/c05/1`, `hunt_r17/c05/2`, `hunt_r17/c06/1`, `hunt_r17/c06/2`, `hunt_r17/c07/1`, `hunt_r17/c07/2`, `hunt_r17/c08/1`, `hunt_r17/c08/2`, `hunt_r17/c09/1`, `hunt_r17/c09/2`, `hunt_r17/c10/1`, `hunt_r17/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 654197.502 / 76461.5592 / 47122.2721 | 732701.202 / 81049.2527 / 49478.3857 | 824288.852 / 85636.9463 / 51834.4994 | 928960.452 / 90224.6398 / 54661.8357 | 1046716 / 95576.949 / 57489.172 |

**13 chỉ số phụ (raw):** `move_speed`=1.4; `attack_speed`=-0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.03; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** ice 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.bang_phach_giao.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.bang_phach_giao.signature` Băng Phách Giao · Băng Xung Kích, charge/charge_line, ratio 1.643, tầm 5, cap 1, cast/CD 0.8/9s, {"id":"stagger","duration_seconds":0.6,"magnitude":0.15}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r17` Thái Ất Lôi Trì (finite).   

**Rơi SOURCE:** Thái Ất Lôi Trì: `tmb.monster.material.r17.essence` ×1 (15%); `tmb.monster.material.r17.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R17, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r17.essence` ×1 (15%); `tmb.monster.material.r17.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-huyen_uyen_ma_quan"></a>
### R18.9 · Huyền Uyên Ma Quân — `huyen_uyen_ma_quan`

**Thường · ma_toc/ma_toc · nether · fighter.** Sinh thái: ma vực, khe nứt. AI candidate: hold, chọn nearest, aggro/leash 7/12, retreat HP 0%; đối sách Tản ra sau lưng hoặc ra khỏi hình quạt.. **Map/camp candidate:** `hunt_r18` Đại La Cốt Hải; 20 bãi: `hunt_r18/c01/1`, `hunt_r18/c01/2`, `hunt_r18/c02/1`, `hunt_r18/c02/2`, `hunt_r18/c03/1`, `hunt_r18/c03/2`, `hunt_r18/c04/1`, `hunt_r18/c04/2`, `hunt_r18/c05/1`, `hunt_r18/c05/2`, `hunt_r18/c06/1`, `hunt_r18/c06/2`, `hunt_r18/c07/1`, `hunt_r18/c07/2`, `hunt_r18/c08/1`, `hunt_r18/c08/2`, `hunt_r18/c09/1`, `hunt_r18/c09/2`, `hunt_r18/c10/1`, `hunt_r18/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 1414361.6 / 152349.834 / 131847.268 | 1584085 / 161490.824 / 138439.631 | 1782095.62 / 170631.814 / 145031.995 | 2008393.48 / 179772.804 / 152942.831 | 2262978.56 / 190437.292 / 160853.667 |

**13 chỉ số phụ (raw):** `move_speed`=1.04; `attack_speed`=0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.09; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.huyen_uyen_ma_quan.basic`, ratio 1, tầm 1.8, interval 2.1s. **Chiêu quái candidate:** `tmb.monster.skill.huyen_uyen_ma_quan.signature` Huyền Uyên Ma Quân · Âm Hoành Tảo, sweep/cone, ratio 1.568, tầm 3.5, cap 4, cast/CD 0.9/10s, {"id":"knockback","duration_seconds":0.5,"magnitude":0.8}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r18` Đại La Cốt Hải (finite).  Thủ Lĩnh: [Huyền Uyên Ma Quân · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r18-c10-leader-huyen_uyen_ma_quan) 

**Rơi SOURCE:** Đại La Cốt Hải: `dai_la_kim_cot` ×1 (15%); `tmb.monster.material.r18.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R18, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `dai_la_kim_cot` ×1 (15%); `tmb.monster.material.r18.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-bat_tu_huyet_ma"></a>
### R19.2 · Bất Tử Huyết Ma — `bat_tu_huyet_ma`

**Thường · ma_toc/ma_toc · nether · poison_dot.** Sinh thái: ma vực, khe nứt. AI candidate: kite, chọn nearest, aggro/leash 8/12, retreat HP 0%; đối sách Rời vùng phun độc; giải độc nếu có.. **Map/camp candidate:** `hunt_r19` Vạn Tiên Chiến Trường; 20 bãi: `hunt_r19/c01/1`, `hunt_r19/c01/2`, `hunt_r19/c02/1`, `hunt_r19/c02/2`, `hunt_r19/c03/1`, `hunt_r19/c03/2`, `hunt_r19/c04/1`, `hunt_r19/c04/2`, `hunt_r19/c05/1`, `hunt_r19/c05/2`, `hunt_r19/c06/1`, `hunt_r19/c06/2`, `hunt_r19/c07/1`, `hunt_r19/c07/2`, `hunt_r19/c08/1`, `hunt_r19/c08/2`, `hunt_r19/c09/1`, `hunt_r19/c09/2`, `hunt_r19/c10/1`, `hunt_r19/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 1366849.65 / 152418.548 / 149485.11 | 1530871.61 / 161563.66 / 156959.366 | 1722230.56 / 170708.773 / 164433.621 | 1940926.51 / 179853.886 / 173402.728 | 2186959.45 / 190523.184 / 182371.835 |

**13 chỉ số phụ (raw):** `move_speed`=1.16; `attack_speed`=-0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.03; `crit_damage`=1.5; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0.04. **10 kháng:** nether 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.bat_tu_huyet_ma.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.bat_tu_huyet_ma.signature` Bất Tử Huyết Ma · Âm Phệ Độc, poison/cone, ratio 1.062, tầm 3, cap 3, cast/CD 1/9s, {"id":"poison","duration_seconds":4,"magnitude":0.1}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r19` Vạn Tiên Chiến Trường (finite).  Thủ Lĩnh: [Bất Tử Huyết Ma · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r19-c10-leader-bat_tu_huyet_ma) 

**Rơi SOURCE:** Vạn Tiên Chiến Trường: `tmb.monster.material.r19.essence` ×1 (15%); `tmb.monster.material.r19.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R19, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r19.essence` ×1 (15%); `tmb.monster.material.r19.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-cuu_thien_phuong_hoang"></a>
### R20.7 · Cửu Thiên Phượng Hoàng — `cuu_thien_phuong_hoang`

**Thường · linh_thu/than_thu · yang · guardian.** Sinh thái: thiên vực, thần điện. AI candidate: hold, chọn nearest, aggro/leash 5/12, retreat HP 0%; đối sách Ngừng dồn sát thương khi có giáp; phá thế sau khi hết hiệu lực.. **Map/camp candidate:** `hunt_r20` Tiên Đế Di Cung; 20 bãi: `hunt_r20/c01/1`, `hunt_r20/c01/2`, `hunt_r20/c02/1`, `hunt_r20/c02/2`, `hunt_r20/c03/1`, `hunt_r20/c03/2`, `hunt_r20/c04/1`, `hunt_r20/c04/2`, `hunt_r20/c05/1`, `hunt_r20/c05/2`, `hunt_r20/c06/1`, `hunt_r20/c06/2`, `hunt_r20/c07/1`, `hunt_r20/c07/2`, `hunt_r20/c08/1`, `hunt_r20/c08/2`, `hunt_r20/c09/1`, `hunt_r20/c09/2`, `hunt_r20/c10/1`, `hunt_r20/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 4421602.96 / 232343.6 / 557506.461 | 4952195.32 / 246284.216 / 585381.784 | 5571219.73 / 260224.832 / 613257.107 | 6278676.21 / 274165.448 / 646707.494 | 7074564.74 / 290429.5 / 680157.882 |

**13 chỉ số phụ (raw):** `move_speed`=0.8; `attack_speed`=-0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.045; `crit_damage`=1.5; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0.04; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** yang 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.cuu_thien_phuong_hoang.basic`, ratio 1, tầm 1.8, interval 2.1s. **Chiêu quái candidate:** `tmb.monster.skill.cuu_thien_phuong_hoang.signature` Cửu Thiên Phượng Hoàng · Dương Hộ Giáp, guard/self_guard, ratio 0, tầm 0, cap 1, cast/CD 0.6/10s, {"id":"shield","duration_seconds":3,"magnitude":0.24}, interrupt=false. Không có elite trait.

**Tuyến SOURCE:** `hunt_r20` Tiên Đế Di Cung (finite).   

**Rơi SOURCE:** Tiên Đế Di Cung: `tmb.monster.material.r20.essence` ×1 (15%); `tmb.monster.material.r20.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R20, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r20.essence` ×1 (15%); `tmb.monster.material.r20.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-huyet_nguyet_quy_vuong"></a>
### R21.6 · Huyết Nguyệt Quỷ Vương — `huyet_nguyet_quy_vuong`

**Thường · quy_toc/quy_toc · nether · caster.** Sinh thái: nghĩa địa, âm giới. AI candidate: ranged, chọn highest_hp, aggro/leash 5/12, retreat HP 0%; đối sách Ngắt thi triển hoặc rời tầm đánh.. **Map/camp candidate:** `hunt_r21` Thần Mạch Sơn; 20 bãi: `hunt_r21/c01/1`, `hunt_r21/c01/2`, `hunt_r21/c02/1`, `hunt_r21/c02/2`, `hunt_r21/c03/1`, `hunt_r21/c03/2`, `hunt_r21/c04/1`, `hunt_r21/c04/2`, `hunt_r21/c05/1`, `hunt_r21/c05/2`, `hunt_r21/c06/1`, `hunt_r21/c06/2`, `hunt_r21/c07/1`, `hunt_r21/c07/2`, `hunt_r21/c08/1`, `hunt_r21/c08/2`, `hunt_r21/c09/1`, `hunt_r21/c09/2`, `hunt_r21/c10/1`, `hunt_r21/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 3074703.19 / 760506.672 / 266080.084 | 3443667.57 / 806137.072 / 279384.088 | 3874126.02 / 851767.473 / 292688.092 | 4366078.53 / 897397.873 / 308652.897 | 4919525.1 / 950633.34 / 324617.702 |

**13 chỉ số phụ (raw):** `move_speed`=1.28; `attack_speed`=-0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.045; `crit_damage`=1.6; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.huyet_nguyet_quy_vuong.basic`, ratio 1, tầm 1.8, interval 1.7s. **Chiêu quái candidate:** `tmb.monster.skill.huyet_nguyet_quy_vuong.signature` Huyết Nguyệt Quỷ Vương · Âm Nhiếp Hồn, drain/single, ratio 1.15, tầm 4, cap 1, cast/CD 1/11s, {"id":"lifesteal","duration_seconds":0,"magnitude":0.25}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r21` Thần Mạch Sơn (finite).   

**Rơi SOURCE:** Thần Mạch Sơn: `tmb.monster.material.r21.essence` ×1 (35%); `than_thu_cot` ×1 (15%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R21, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r21.essence` ×1 (35%); `than_thu_cot` ×1 (15%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-van_kiem_co_ve"></a>
### R21.8 · Vạn Kiếm Cơ Vệ — `van_kiem_co_ve`

**Tinh anh · linh_thu/khoi_loi · metal · fighter.** Sinh thái: di tích, cơ quan điện. AI candidate: hold, chọn nearest, aggro/leash 6/12, retreat HP 0%; đối sách Tản ra sau lưng hoặc ra khỏi hình quạt.. **Map/camp candidate:** `hunt_r20` Tiên Đế Di Cung; `hunt_r21` Thần Mạch Sơn; 12 bãi: `hunt_r20/c08/1`, `hunt_r20/c08/2`, `hunt_r20/c09/1`, `hunt_r20/c09/2`, `hunt_r20/c10/1`, `hunt_r20/c10/2`, `hunt_r21/c08/1`, `hunt_r21/c08/2`, `hunt_r21/c09/1`, `hunt_r21/c09/2`, `hunt_r21/c10/1`, `hunt_r21/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 8327388.65 / 730885.385 / 632526.068 | 9326675.28 / 774738.508 / 664152.371 | 10492509.7 / 818591.631 / 695778.675 | 11824891.9 / 862444.754 / 733730.239 | 13323821.8 / 913606.731 / 771681.803 |

**13 chỉ số phụ (raw):** `move_speed`=0.92; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** metal 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.van_kiem_co_ve.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.van_kiem_co_ve.signature` Vạn Kiếm Cơ Vệ · Kim Hoành Tảo, sweep/cone, ratio 1.484, tầm 3.5, cap 4, cast/CD 0.9/9s, {"id":"knockback","duration_seconds":0.5,"magnitude":0.8}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"attack_speed","value":0.12,"duration":5},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Vạn Kiếm Cơ Vệ · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r21-c10-leader-van_kiem_co_ve) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r21.essence` ×1 (52.5%); `than_thu_cot` ×1 (22.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hac_nhat_ma_vuong"></a>
### R22.8 · Hắc Nhật Ma Vương — `hac_nhat_ma_vuong`

**Tinh anh · ma_toc/ma_toc · fire · assassin.** Sinh thái: ma vực, khe nứt. AI candidate: flank, chọn lowest_hp, aggro/leash 6/12, retreat HP 0%; đối sách Bảo vệ mục tiêu máu thấp, giữ khoảng cách.. **Map/camp candidate:** `hunt_r22` Chân Thần Cổ Thành; 3 bãi: `hunt_r22/c08/2`, `hunt_r22/c09/1`, `hunt_r22/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 6371722.59 / 1409481.14 / 512346.115 | 7136329.3 / 1494050.01 / 537963.421 | 8028370.47 / 1578618.88 / 563580.726 | 9047846.08 / 1663187.75 / 594321.493 | 10194756.1 / 1761851.43 / 625062.26 |

**13 chỉ số phụ (raw):** `move_speed`=1.4; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.7; `crit_resistance`=0.08; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** fire 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.hac_nhat_ma_vuong.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.hac_nhat_ma_vuong.signature` Hắc Nhật Ma Vương · Hỏa Ảnh Tập, assassin/dash_single, ratio 1.749, tầm 6, cap 1, cast/CD 0.65/10s, {"id":"mark","duration_seconds":3,"magnitude":0.12}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"move_speed","value":0.15,"duration":4},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Hắc Nhật Ma Vương · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r22-c10-leader-hac_nhat_ma_vuong) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r22.essence` ×1 (22.5%); `tmb.monster.material.r22.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-cuu_u_thi_hoang"></a>
### R22.9 · Cửu U Thi Hoàng — `cuu_u_thi_hoang`

**Tinh anh · quy_toc/quy_toc · nether · controller.** Sinh thái: nghĩa địa, âm giới. AI candidate: zone, chọn cluster, aggro/leash 6/12, retreat HP 0%; đối sách Không đứng tụm; rời vùng pháp trận.. **Map/camp candidate:** `hunt_r22` Chân Thần Cổ Thành; 3 bãi: `hunt_r22/c08/1`, `hunt_r22/c09/2`, `hunt_r22/c10/1`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 11825647 / 1037719 / 780824.967 | 13244724.6 / 1099982.14 / 819866.215 | 14900315.2 / 1162245.28 / 858907.464 | 16792418.7 / 1224508.43 / 905756.962 | 18921035.2 / 1297148.76 / 952606.46 |

**13 chỉ số phụ (raw):** `move_speed`=1.4; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.7; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0.06; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.cuu_u_thi_hoang.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.cuu_u_thi_hoang.signature` Cửu U Thi Hoàng · Âm Trói Linh, control/circle, ratio 0.848, tầm 5, cap 3, cast/CD 1.1/13s, {"id":"root","duration_seconds":1.5,"magnitude":0.18}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"effect_resistance","value":0.12,"duration":4},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.   

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r22.essence` ×1 (22.5%); `tmb.monster.material.r22.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hu_khong_thien_chu"></a>
### R22.10 · Hư Không Thiên Chu — `hu_khong_thien_chu`

**Thường · yeu_thu/trung_yeu · earth · poison_dot.** Sinh thái: địa huyệt, trùng tổ. AI candidate: kite, chọn nearest, aggro/leash 7/12, retreat HP 0%; đối sách Rời vùng phun độc; giải độc nếu có.. **Map/camp candidate:** `hunt_r22` Chân Thần Cổ Thành; 20 bãi: `hunt_r22/c01/1`, `hunt_r22/c01/2`, `hunt_r22/c02/1`, `hunt_r22/c02/2`, `hunt_r22/c03/1`, `hunt_r22/c03/2`, `hunt_r22/c04/1`, `hunt_r22/c04/2`, `hunt_r22/c05/1`, `hunt_r22/c05/2`, `hunt_r22/c06/1`, `hunt_r22/c06/2`, `hunt_r22/c07/1`, `hunt_r22/c07/2`, `hunt_r22/c08/1`, `hunt_r22/c08/2`, `hunt_r22/c09/1`, `hunt_r22/c09/2`, `hunt_r22/c10/1`, `hunt_r22/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 8400287.17 / 867336.152 / 782288.181 | 9408321.63 / 919376.321 / 821402.59 | 10584361.8 / 971416.49 / 860516.999 | 11928407.8 / 1023456.66 / 907454.29 | 13440459.5 / 1084170.19 / 954391.581 |

**13 chỉ số phụ (raw):** `move_speed`=1.28; `attack_speed`=-0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.03; `crit_damage`=1.6; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0.04. **10 kháng:** earth 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.hu_khong_thien_chu.basic`, ratio 1, tầm 1.8, interval 2.1s. **Chiêu quái candidate:** `tmb.monster.skill.hu_khong_thien_chu.signature` Hư Không Thiên Chu · Thổ Phệ Độc, poison/cone, ratio 1.008, tầm 3, cap 3, cast/CD 1/10s, {"id":"poison","duration_seconds":4,"magnitude":0.1}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r22` Chân Thần Cổ Thành (finite).   

**Rơi SOURCE:** Chân Thần Cổ Thành: `tmb.monster.material.r22.essence` ×1 (15%); `tmb.monster.material.r22.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R22, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r22.essence` ×1 (15%); `tmb.monster.material.r22.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hu_khong_linh_mieu"></a>
### R23.3 · Hư Không Linh Miêu — `hu_khong_linh_mieu`

**Thường · yeu_thu/yeu_thu · wood · berserker.** Sinh thái: rừng núi, hang động. AI candidate: rush, chọn nearest, aggro/leash 6/12, retreat HP 0%; đối sách Đọc hướng lao, tránh khỏi đường xung kích.. **Map/camp candidate:** `hunt_r23` Tinh Hà Thần Vực; 20 bãi: `hunt_r23/c01/1`, `hunt_r23/c01/2`, `hunt_r23/c02/1`, `hunt_r23/c02/2`, `hunt_r23/c03/1`, `hunt_r23/c03/2`, `hunt_r23/c04/1`, `hunt_r23/c04/2`, `hunt_r23/c05/1`, `hunt_r23/c05/2`, `hunt_r23/c06/1`, `hunt_r23/c06/2`, `hunt_r23/c07/1`, `hunt_r23/c07/2`, `hunt_r23/c08/1`, `hunt_r23/c08/2`, `hunt_r23/c09/1`, `hunt_r23/c09/2`, `hunt_r23/c10/1`, `hunt_r23/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 11932765 / 1497992.33 / 923193.342 | 13364696.8 / 1587871.87 / 969353.009 | 15035283.9 / 1677751.41 / 1015512.68 | 16944526.3 / 1767630.95 / 1070904.28 | 19092424 / 1872490.41 / 1126295.88 |

**13 chỉ số phụ (raw):** `move_speed`=0.92; `attack_speed`=-0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.03; `crit_damage`=1.6; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** wood 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.hu_khong_linh_mieu.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.hu_khong_linh_mieu.signature` Hư Không Linh Miêu · Mộc Xung Kích, charge/charge_line, ratio 1.643, tầm 5, cap 1, cast/CD 0.8/8s, {"id":"stagger","duration_seconds":0.6,"magnitude":0.15}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r23` Tinh Hà Thần Vực (finite).   

**Rơi SOURCE:** Tinh Hà Thần Vực: `tmb.monster.material.r23.essence` ×1 (15%); `tmb.monster.material.r23.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R23, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r23.essence` ×1 (15%); `tmb.monster.material.r23.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-thai_duong_kim_o"></a>
### R23.10 · Thái Dương Kim Ô — `thai_duong_kim_o`

**Tinh anh · linh_thu/than_thu · metal · ranged_attacker.** Sinh thái: thiên vực, thần điện. AI candidate: ranged, chọn highest_defense, aggro/leash 9/12, retreat HP 0%; đối sách Đổi mục tiêu chịu đòn, tránh đường đạn.. **Map/camp candidate:** `hunt_r23` Tinh Hà Thần Vực; `hunt_r24` Thiên Quân Cấm Uyên; 12 bãi: `hunt_r23/c08/1`, `hunt_r23/c08/2`, `hunt_r23/c09/1`, `hunt_r23/c09/2`, `hunt_r23/c10/1`, `hunt_r23/c10/2`, `hunt_r24/c08/1`, `hunt_r24/c08/2`, `hunt_r24/c09/1`, `hunt_r24/c09/2`, `hunt_r24/c10/1`, `hunt_r24/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 17170681.1 / 2153236.77 / 1488113.62 | 19231162.8 / 2282430.97 / 1562519.3 | 21635058.2 / 2411625.18 / 1636924.98 | 24382367.2 / 2540819.39 / 1726211.8 | 27473089.8 / 2691545.96 / 1815498.61 |

**13 chỉ số phụ (raw):** `move_speed`=0.92; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** metal 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.thai_duong_kim_o.basic`, ratio 1, tầm 5, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.thai_duong_kim_o.signature` Thái Dương Kim Ô · Kim Phá Giáp, artillery/projectile, ratio 1.77, tầm 7, cap 1, cast/CD 0.9/9s, {"id":"defense_down","duration_seconds":3,"magnitude":0.16}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"attack_speed","value":0.12,"duration":5},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Thái Dương Kim Ô · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r23-c10-leader-thai_duong_kim_o) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r23.essence` ×1 (22.5%); `tmb.monster.material.r23.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hon_don_hung_thu"></a>
### R24.10 · Hỗn Độn Hung Thú — `hon_don_hung_thu`

**Thường · yeu_thu/di_thu · yang · fighter.** Sinh thái: hoang vực, cổ chiến trường. AI candidate: hold, chọn nearest, aggro/leash 8/12, retreat HP 0%; đối sách Tản ra sau lưng hoặc ra khỏi hình quạt.. **Map/camp candidate:** `hunt_r24` Thiên Quân Cấm Uyên; 20 bãi: `hunt_r24/c01/1`, `hunt_r24/c01/2`, `hunt_r24/c02/1`, `hunt_r24/c02/2`, `hunt_r24/c03/1`, `hunt_r24/c03/2`, `hunt_r24/c04/1`, `hunt_r24/c04/2`, `hunt_r24/c05/1`, `hunt_r24/c05/2`, `hunt_r24/c06/1`, `hunt_r24/c06/2`, `hunt_r24/c07/1`, `hunt_r24/c07/2`, `hunt_r24/c08/1`, `hunt_r24/c08/2`, `hunt_r24/c09/1`, `hunt_r24/c09/2`, `hunt_r24/c10/1`, `hunt_r24/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 29396887.3 / 3166524.66 / 2740387.8 | 32924513.8 / 3356516.14 / 2877407.19 | 37040078 / 3546507.62 / 3014426.58 | 41743580 / 3736499.1 / 3178849.85 | 47035019.7 / 3958155.82 / 3343273.12 |

**13 chỉ số phụ (raw):** `move_speed`=1.4; `attack_speed`=-0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.045; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** yang 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.hon_don_hung_thu.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.hon_don_hung_thu.signature` Hỗn Độn Hung Thú · Dương Hoành Tảo, sweep/cone, ratio 1.652, tầm 3.5, cap 4, cast/CD 0.9/10s, {"id":"knockback","duration_seconds":0.5,"magnitude":0.8}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r24` Thiên Quân Cấm Uyên (finite).  Thủ Lĩnh: [Hỗn Độn Hung Thú · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r24-c10-leader-hon_don_hung_thu) 

**Rơi SOURCE:** Thiên Quân Cấm Uyên: `tmb.monster.material.r24.essence` ×1 (15%); `tmb.monster.material.r24.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R24, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r24.essence` ×1 (15%); `tmb.monster.material.r24.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-van_cot_huyet_ho"></a>
### R25.9 · Vạn Cốt Huyết Hổ — `van_cot_huyet_ho`

**Tinh anh · yeu_thu/yeu_thu · earth · assassin.** Sinh thái: rừng núi, hang động. AI candidate: flank, chọn lowest_hp, aggro/leash 8/12, retreat HP 0%; đối sách Bảo vệ mục tiêu máu thấp, giữ khoảng cách.. **Map/camp candidate:** `hunt_r25` Thần Vương Chiến Địa; `hunt_r26` Hỗn Nguyên Thần Hải; 12 bãi: `hunt_r25/c08/1`, `hunt_r25/c08/2`, `hunt_r25/c09/1`, `hunt_r25/c09/2`, `hunt_r25/c10/1`, `hunt_r25/c10/2`, `hunt_r26/c08/1`, `hunt_r26/c08/2`, `hunt_r26/c09/1`, `hunt_r26/c09/2`, `hunt_r26/c10/1`, `hunt_r26/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 29481251.6 / 6521512.43 / 2370568.48 | 33019001.8 / 6912803.18 / 2489096.9 | 37146377 / 7304093.92 / 2607625.32 | 41863377.3 / 7695384.67 / 2749859.43 | 47170002.5 / 8151890.54 / 2892093.54 |

**13 chỉ số phụ (raw):** `move_speed`=1.16; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.5; `crit_resistance`=0.08; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** earth 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.van_cot_huyet_ho.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.van_cot_huyet_ho.signature` Vạn Cốt Huyết Hổ · Thổ Ảnh Tập, assassin/dash_single, ratio 1.947, tầm 6, cap 1, cast/CD 0.65/8s, {"id":"mark","duration_seconds":3,"magnitude":0.12}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"move_speed","value":0.15,"duration":4},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Vạn Cốt Huyết Hổ · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r25-c10-leader-van_cot_huyet_ho) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r25.essence` ×1 (22.5%); `tmb.monster.material.r25.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-cuu_u_yeu_ton"></a>
### R25.9 · Cửu U Yêu Tôn — `cuu_u_yeu_ton`

**Thường · yeu_thu/yeu_nhan · metal · berserker.** Sinh thái: sơn trại, yêu thành. AI candidate: rush, chọn nearest, aggro/leash 5/12, retreat HP 0%; đối sách Đọc hướng lao, tránh khỏi đường xung kích.. **Map/camp candidate:** `hunt_r25` Thần Vương Chiến Địa; 20 bãi: `hunt_r25/c01/1`, `hunt_r25/c01/2`, `hunt_r25/c02/1`, `hunt_r25/c02/2`, `hunt_r25/c03/1`, `hunt_r25/c03/2`, `hunt_r25/c04/1`, `hunt_r25/c04/2`, `hunt_r25/c05/1`, `hunt_r25/c05/2`, `hunt_r25/c06/1`, `hunt_r25/c06/2`, `hunt_r25/c07/1`, `hunt_r25/c07/2`, `hunt_r25/c08/1`, `hunt_r25/c08/2`, `hunt_r25/c09/1`, `hunt_r25/c09/2`, `hunt_r25/c10/1`, `hunt_r25/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 41664536.8 / 4869684.52 / 2713782.09 | 46664281.3 / 5161865.6 / 2849471.2 | 52497316.4 / 5454046.67 / 2985160.3 | 59163642.3 / 5746227.74 / 3147987.23 | 66663258.9 / 6087105.65 / 3310814.15 |

**13 chỉ số phụ (raw):** `move_speed`=1.04; `attack_speed`=-0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.03; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** metal 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.cuu_u_yeu_ton.basic`, ratio 1, tầm 1.8, interval 1.7s. **Chiêu quái candidate:** `tmb.monster.skill.cuu_u_yeu_ton.signature` Cửu U Yêu Tôn · Kim Xung Kích, charge/charge_line, ratio 1.55, tầm 5, cap 1, cast/CD 0.8/9s, {"id":"stagger","duration_seconds":0.6,"magnitude":0.15}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r25` Thần Vương Chiến Địa (finite).   

**Rơi SOURCE:** Thần Vương Chiến Địa: `tmb.monster.material.r25.essence` ×1 (15%); `tmb.monster.material.r25.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R25, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r25.essence` ×1 (15%); `tmb.monster.material.r25.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hu_khong_yeu_lien"></a>
### R26.4 · Hư Không Yêu Liên — `hu_khong_yeu_lien`

**Thường · yeu_thuc/moc_yeu · wood · caster.** Sinh thái: linh lâm, độc đầm. AI candidate: ranged, chọn cluster, aggro/leash 5/12, retreat HP 0%; đối sách Tản đội hình khỏi vòng báo trước.. **Map/camp candidate:** `hunt_r26` Hỗn Nguyên Thần Hải; 10 bãi: `hunt_r26/c01/1`, `hunt_r26/c02/2`, `hunt_r26/c03/1`, `hunt_r26/c04/2`, `hunt_r26/c05/1`, `hunt_r26/c06/2`, `hunt_r26/c07/1`, `hunt_r26/c08/2`, `hunt_r26/c09/1`, `hunt_r26/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 35444468.6 / 8766945.37 / 3067309.79 | 39697804.9 / 9292962.09 / 3220675.28 | 44660030.5 / 9818978.81 / 3374040.76 | 50331145.5 / 10344995.5 / 3558079.35 | 56711149.8 / 10958681.7 / 3742117.94 |

**13 chỉ số phụ (raw):** `move_speed`=0.8; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.5; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** wood 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.hu_khong_yeu_lien.basic`, ratio 1, tầm 5, interval 1.7s. **Chiêu quái candidate:** `tmb.monster.skill.hu_khong_yeu_lien.signature` Hư Không Yêu Liên · Mộc Linh Bạo, caster/circle, ratio 1.35, tầm 6, cap 4, cast/CD 1.2/9s, {"id":"slow","duration_seconds":2,"magnitude":0.25}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r26` Hỗn Nguyên Thần Hải (finite).  Thủ Lĩnh: [Hư Không Yêu Liên · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r26-c10-leader-hu_khong_yeu_lien) 

**Rơi SOURCE:** Hỗn Nguyên Thần Hải: `tmb.monster.material.r26.essence` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R26, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r26.essence` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-cuu_u_huyet_hat"></a>
### R26.6 · Cửu U Huyết Hạt — `cuu_u_huyet_hat`

**Thường · yeu_thu/trung_yeu · earth · pack_leader.** Sinh thái: địa huyệt, trùng tổ. AI candidate: pack, chọn allies, aggro/leash 5/12, retreat HP 0%; đối sách Ưu tiên hạ thủ lĩnh trước khi đàn được cường hóa.. **Map/camp candidate:** `hunt_r26` Hỗn Nguyên Thần Hải; 10 bãi: `hunt_r26/c01/2`, `hunt_r26/c02/1`, `hunt_r26/c03/2`, `hunt_r26/c04/1`, `hunt_r26/c05/2`, `hunt_r26/c06/1`, `hunt_r26/c07/2`, `hunt_r26/c08/1`, `hunt_r26/c09/2`, `hunt_r26/c10/1`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 57248213 / 6845427.32 / 4609987.68 | 64117998.6 / 7256152.96 / 4840487.07 | 72132748.4 / 7666878.6 / 5070986.45 | 81292462.5 / 8077604.24 / 5347585.71 | 91597140.9 / 8556784.15 / 5624184.97 |

**13 chỉ số phụ (raw):** `move_speed`=0.8; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.5; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** earth 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.cuu_u_huyet_hat.basic`, ratio 1, tầm 1.8, interval 1.7s. **Chiêu quái candidate:** `tmb.monster.skill.cuu_u_huyet_hat.signature` Cửu U Huyết Hạt · Thổ Hiệu Lệnh, pack/ally_buff, ratio 0, tầm 5, cap 4, cast/CD 0.8/12s, {"id":"attack_buff","duration_seconds":4,"magnitude":0.18}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r26` Hỗn Nguyên Thần Hải (finite).   

**Rơi SOURCE:** Hỗn Nguyên Thần Hải: `tmb.monster.material.r26.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R26, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r26.bone` ×1 (35%); `bat_diet_than_cot` ×1 (5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-diet_gioi_ma_su"></a>
### R27.8 · Diệt Giới Ma Sư — `diet_gioi_ma_su`

**Thường · yeu_thu/yeu_thu · nether · berserker.** Sinh thái: rừng núi, hang động. AI candidate: rush, chọn nearest, aggro/leash 7/12, retreat HP 0%; đối sách Đọc hướng lao, tránh khỏi đường xung kích.. **Map/camp candidate:** `hunt_r27` Thần Đế Cổ Mộ; 20 bãi: `hunt_r27/c01/1`, `hunt_r27/c01/2`, `hunt_r27/c02/1`, `hunt_r27/c02/2`, `hunt_r27/c03/1`, `hunt_r27/c03/2`, `hunt_r27/c04/1`, `hunt_r27/c04/2`, `hunt_r27/c05/1`, `hunt_r27/c05/2`, `hunt_r27/c06/1`, `hunt_r27/c06/2`, `hunt_r27/c07/1`, `hunt_r27/c07/2`, `hunt_r27/c08/1`, `hunt_r27/c08/2`, `hunt_r27/c09/1`, `hunt_r27/c09/2`, `hunt_r27/c10/1`, `hunt_r27/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 94937815.2 / 12871569 / 8692084.41 | 106330353 / 13643863.2 / 9126688.63 | 119621647 / 14416157.3 / 9561292.85 | 134811698 / 15188451.5 / 10082817.9 | 151900504 / 16089461.3 / 10604343 |

**13 chỉ số phụ (raw):** `move_speed`=0.8; `attack_speed`=-0.14; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.03; `crit_damage`=1.5; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.diet_gioi_ma_su.basic`, ratio 1, tầm 1.8, interval 2.1s. **Chiêu quái candidate:** `tmb.monster.skill.diet_gioi_ma_su.signature` Diệt Giới Ma Sư · Âm Xung Kích, charge/charge_line, ratio 1.736, tầm 5, cap 1, cast/CD 0.8/7s, {"id":"stagger","duration_seconds":0.6,"magnitude":0.15}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r27` Thần Đế Cổ Mộ (finite).   

**Rơi SOURCE:** Thần Đế Cổ Mộ: `tmb.monster.material.r27.essence` ×1 (15%); `tmb.monster.material.r27.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R27, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r27.essence` ×1 (15%); `tmb.monster.material.r27.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-thai_co_co_hoang"></a>
### R27.10 · Thái Cổ Cơ Hoàng — `thai_co_co_hoang`

**Tinh anh · linh_thu/khoi_loi · earth · berserker.** Sinh thái: di tích, cơ quan điện. AI candidate: rush, chọn nearest, aggro/leash 6/12, retreat HP 0%; đối sách Đọc hướng lao, tránh khỏi đường xung kích.. **Map/camp candidate:** `hunt_r27` Thần Đế Cổ Mộ; 6 bãi: `hunt_r27/c08/1`, `hunt_r27/c08/2`, `hunt_r27/c09/1`, `hunt_r27/c09/2`, `hunt_r27/c10/1`, `hunt_r27/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 157726781 / 17023791.3 / 9257243.74 | 176653995 / 18045218.8 / 9720105.92 | 198735744 / 19066646.3 / 10182968.1 | 223972029 / 20088073.8 / 10738402.7 | 252362850 / 21279739.2 / 11293837.4 |

**13 chỉ số phụ (raw):** `move_speed`=1.4; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.7; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** earth 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.thai_co_co_hoang.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.thai_co_co_hoang.signature` Thái Cổ Cơ Hoàng · Thổ Xung Kích, charge/charge_line, ratio 1.643, tầm 5, cap 1, cast/CD 0.8/9s, {"id":"stagger","duration_seconds":0.6,"magnitude":0.15}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"attack_speed","value":0.12,"duration":5},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Thái Cổ Cơ Hoàng · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r27-c10-leader-thai_co_co_hoang) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r27.essence` ×1 (22.5%); `tmb.monster.material.r27.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hon_nguyen_lan_thu"></a>
### R28.1 · Hỗn Nguyên Lân Thú — `hon_nguyen_lan_thu`

**Thường · yeu_thu/yeu_thu · wood · guardian.** Sinh thái: rừng núi, hang động. AI candidate: hold, chọn nearest, aggro/leash 5/12, retreat HP 0%; đối sách Ngừng dồn sát thương khi có giáp; phá thế sau khi hết hiệu lực.. **Map/camp candidate:** `hunt_r28` Vô Tướng Thần Vực; 20 bãi: `hunt_r28/c01/1`, `hunt_r28/c01/2`, `hunt_r28/c02/1`, `hunt_r28/c02/2`, `hunt_r28/c03/1`, `hunt_r28/c03/2`, `hunt_r28/c04/1`, `hunt_r28/c04/2`, `hunt_r28/c05/1`, `hunt_r28/c05/2`, `hunt_r28/c06/1`, `hunt_r28/c06/2`, `hunt_r28/c07/1`, `hunt_r28/c07/2`, `hunt_r28/c08/1`, `hunt_r28/c08/2`, `hunt_r28/c09/1`, `hunt_r28/c09/2`, `hunt_r28/c10/1`, `hunt_r28/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 203436066 / 10690029.9 / 25650634.4 | 227848393 / 11331431.7 / 26933166.1 | 256329443 / 11972833.5 / 28215697.8 | 288879213 / 12614235.3 / 29754735.9 | 325497705 / 13362537.4 / 31293773.9 |

**13 chỉ số phụ (raw):** `move_speed`=0.92; `attack_speed`=-0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.045; `crit_damage`=1.6; `crit_resistance`=0.02; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0.04; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** wood 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.hon_nguyen_lan_thu.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.hon_nguyen_lan_thu.signature` Hỗn Nguyên Lân Thú · Mộc Hộ Giáp, guard/self_guard, ratio 0, tầm 0, cap 1, cast/CD 0.6/11s, {"id":"shield","duration_seconds":3,"magnitude":0.24}, interrupt=false. Không có elite trait.

**Tuyến SOURCE:** `hunt_r28` Vô Tướng Thần Vực (finite).   

**Rơi SOURCE:** Vô Tướng Thần Vực: `tmb.monster.material.r28.essence` ×1 (15%); `tmb.monster.material.r28.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R28, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r28.essence` ×1 (15%); `tmb.monster.material.r28.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hon_don_co_thu"></a>
### R28.7 · Hỗn Độn Cổ Thụ — `hon_don_co_thu`

**Tinh anh · yeu_thuc/moc_yeu · wood · caster.** Sinh thái: linh lâm, độc đầm. AI candidate: ranged, chọn highest_hp, aggro/leash 6/12, retreat HP 0%; đối sách Ngắt thi triển hoặc rời tầm đánh.. **Map/camp candidate:** `hunt_r28` Vô Tướng Thần Vực; 6 bãi: `hunt_r28/c08/1`, `hunt_r28/c08/2`, `hunt_r28/c09/1`, `hunt_r28/c09/2`, `hunt_r28/c10/1`, `hunt_r28/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 142351419 / 28689339.4 / 10037600.1 | 159433589 / 30410699.7 / 10539480.1 | 179362788 / 32132060.1 / 11041360.1 | 202139015 / 33853420.5 / 11643616.1 | 227762271 / 35861674.2 / 12245872.1 |

**13 chỉ số phụ (raw):** `move_speed`=0.92; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.6; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** wood 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.hon_don_co_thu.basic`, ratio 1, tầm 1.8, interval 1.9s. **Chiêu quái candidate:** `tmb.monster.skill.hon_don_co_thu.signature` Hỗn Độn Cổ Thụ · Mộc Nhiếp Hồn, drain/single, ratio 1.219, tầm 4, cap 1, cast/CD 1/11s, {"id":"lifesteal","duration_seconds":0,"magnitude":0.25}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"attack_speed","value":0.12,"duration":5},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Hỗn Độn Cổ Thụ · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r28-c10-leader-hon_don_co_thu) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r28.essence` ×1 (22.5%); `tmb.monster.material.r28.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-vo_tuong_yeu_long"></a>
### R29.4 · Vô Tướng Yêu Long — `vo_tuong_yeu_long`

**Thường · yeu_thu/yeu_thu · wood · assassin.** Sinh thái: rừng núi, hang động. AI candidate: flank, chọn lowest_hp, aggro/leash 5/12, retreat HP 0%; đối sách Bảo vệ mục tiêu máu thấp, giữ khoảng cách.. **Map/camp candidate:** `hunt_r29` Hỗn Độn Biên Hoang; `hunt_r30` Sáng Thế Thiên Khuyết; 40 bãi: `hunt_r29/c01/1`, `hunt_r29/c01/2`, `hunt_r29/c02/1`, `hunt_r29/c02/2`, `hunt_r29/c03/1`, `hunt_r29/c03/2`, `hunt_r29/c04/1`, `hunt_r29/c04/2`, `hunt_r29/c05/1`, `hunt_r29/c05/2`, `hunt_r29/c06/1`, `hunt_r29/c06/2`, `hunt_r29/c07/1`, `hunt_r29/c07/2`, `hunt_r29/c08/1`, `hunt_r29/c08/2`, `hunt_r29/c09/1`, `hunt_r29/c09/2`, `hunt_r29/c10/1`, `hunt_r29/c10/2`, `hunt_r30/c01/1`, `hunt_r30/c01/2`, `hunt_r30/c02/1`, `hunt_r30/c02/2`, `hunt_r30/c03/1`, `hunt_r30/c03/2`, `hunt_r30/c04/1`, `hunt_r30/c04/2`, `hunt_r30/c05/1`, `hunt_r30/c05/2`, `hunt_r30/c06/1`, `hunt_r30/c06/2`, `hunt_r30/c07/1`, `hunt_r30/c07/2`, `hunt_r30/c08/1`, `hunt_r30/c08/2`, `hunt_r30/c09/1`, `hunt_r30/c09/2`, `hunt_r30/c10/1`, `hunt_r30/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 139624555 / 37905767.5 / 13778739 | 156379502 / 40180113.6 / 14467675.9 | 175926939 / 42454459.6 / 15156612.9 | 198266868 / 44728805.7 / 15983337.2 | 223399288 / 47382209.4 / 16810061.5 |

**13 chỉ số phụ (raw):** `move_speed`=1.04; `attack_speed`=0; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.06; `crit_damage`=1.7; `crit_resistance`=0.02; `defense_penetration`=0.04; `effect_hit`=0; `effect_resistance`=0.03; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** wood 15%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**SOURCE R24:** 5 hàng HP/ATK/DEF khớp candidate trên. create_r24_actor dùng stats/resistance khai báo, behavior_ready=false/loot_ready=false, không suy ra toàn bộ AI/chiêu đã chạy. Stat phụ khớp..

**Thường kích candidate:** `tmb.monster.skill.vo_tuong_yeu_long.basic`, ratio 1, tầm 1.8, interval 1.7s. **Chiêu quái candidate:** `tmb.monster.skill.vo_tuong_yeu_long.signature` Vô Tướng Yêu Long · Mộc Ảnh Tập, assassin/dash_single, ratio 1.65, tầm 6, cap 1, cast/CD 0.65/10s, {"id":"mark","duration_seconds":3,"magnitude":0.12}, interrupt=true. Không có elite trait.

**Tuyến SOURCE:** `hunt_r29` Hỗn Độn Biên Hoang (finite); `hunt_r30` Sáng Thế Thiên Khuyết (finite).   

**Rơi SOURCE:** Hỗn Độn Biên Hoang: `tmb.monster.material.r29.essence` ×1 (15%); `tmb.monster.material.r29.bone` ×1 (35%) (finite win); Sáng Thế Thiên Khuyết: `tmb.monster.material.r29.essence` ×1 (15%); `tmb.monster.material.r29.bone` ×1 (35%) (finite win) 

**Trang bị:** 0,5%; Q1 85/Q2 15; bộ 0%; pool realm actor R29, receipt/gate EQ08. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r29.essence` ×1 (15%); `tmb.monster.material.r29.bone` ×1 (35%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hon_don_yeu_thanh"></a>
### R29.8 · Hỗn Độn Yêu Thánh — `hon_don_yeu_thanh`

**Tinh anh · yeu_thu/yeu_nhan · metal · fighter.** Sinh thái: sơn trại, yêu thành. AI candidate: hold, chọn nearest, aggro/leash 8/12, retreat HP 0%; đối sách Tản ra sau lưng hoặc ra khỏi hình quạt.. **Map/camp candidate:** `hunt_r29` Hỗn Độn Biên Hoang; `hunt_r30` Sáng Thế Thiên Khuyết; 6 bãi: `hunt_r29/c08/2`, `hunt_r29/c09/1`, `hunt_r29/c10/2`, `hunt_r30/c08/2`, `hunt_r30/c09/1`, `hunt_r30/c10/2`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 457488717 / 40153261.9 / 34749613.8 | 512387363 / 42562457.6 / 36487094.5 | 576435784 / 44971653.3 / 38224575.2 | 649633978 / 47380849 / 40309552 | 731981947 / 50191577.3 / 42394528.8 |

**13 chỉ số phụ (raw):** `move_speed`=1.4; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.7; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** metal 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.hon_don_yeu_thanh.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.hon_don_yeu_thanh.signature` Hỗn Độn Yêu Thánh · Kim Hoành Tảo, sweep/cone, ratio 1.652, tầm 3.5, cap 4, cast/CD 0.9/10s, {"id":"knockback","duration_seconds":0.5,"magnitude":0.8}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"attack_speed","value":0.12,"duration":5},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.  Thủ Lĩnh: [Hỗn Độn Yêu Thánh · Thủ Lĩnh](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md#leader-hunt_r29-c10-leader-hon_don_yeu_thanh) 

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r29.essence` ×1 (22.5%); `tmb.monster.material.r29.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

<a id="sp-hon_nguyen_ma_than"></a>
### R29.6 · Hỗn Nguyên Ma Thần — `hon_nguyen_ma_than`

**Tinh anh · ma_toc/ma_toc · nether · caster.** Sinh thái: ma vực, khe nứt. AI candidate: ranged, chọn highest_hp, aggro/leash 8/12, retreat HP 0%; đối sách Ngắt thi triển hoặc rời tầm đánh.. **Map/camp candidate:** `hunt_r29` Hỗn Độn Biên Hoang; `hunt_r30` Sáng Thế Thiên Khuyết; 6 bãi: `hunt_r29/c08/1`, `hunt_r29/c09/2`, `hunt_r29/c10/1`, `hunt_r30/c08/1`, `hunt_r30/c09/2`, `hunt_r30/c10/1`.

| HP / ATK / DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| D16 candidate | 228038681 / 45958650.5 / 16079650.6 | 255403323 / 48716169.5 / 16883633.1 | 287328738 / 51473688.5 / 17687615.7 | 323814927 / 54231207.5 / 18652394.7 | 364861890 / 57448313.1 / 19617173.7 |

**13 chỉ số phụ (raw):** `move_speed`=1.4; `attack_speed`=0.07; `cast_speed`=0; `cooldown_recovery`=0; `crit_chance`=0.075; `crit_damage`=1.7; `crit_resistance`=0.08; `defense_penetration`=0; `effect_hit`=0; `effect_resistance`=0.12; `damage_reduction`=0; `lifesteal`=0; `lifesteal_reduction`=0. **10 kháng:** nether 22%; kênh còn lại =0. move_speed/crit_damage là hệ số, các tỷ lệ còn lại là raw decimal, không cộng tier lần nữa.

**Thường kích candidate:** `tmb.monster.skill.hon_nguyen_ma_than.basic`, ratio 1, tầm 1.8, interval 2.3s. **Chiêu quái candidate:** `tmb.monster.skill.hon_nguyen_ma_than.signature` Hỗn Nguyên Ma Thần · Âm Nhiếp Hồn, drain/single, ratio 1.357, tầm 4, cap 1, cast/CD 1/12s, {"id":"lifesteal","duration_seconds":0,"magnitude":0.25}, interrupt=true. Elite trait candidate: {"trigger_hp_ratio":0.35,"once_per_life":true,"modifier":{"channel":"attack_speed","value":0.12,"duration":5},"telegraph_seconds":1.2,"counterplay":"interrupt telegraphed action or withdraw until short buff ends; no immunity or extra life"}

**Tuyến SOURCE:** HOLD — không có route trực tiếp khai báo.   

**Rơi SOURCE:**  Chưa xác nhận rơi trực tiếp. 

**Trang bị:** HOLD, tier chỉ tham chiếu. Không có set/template độc quyền theo loài. **Vật liệu D16 candidate cũ:** `tmb.monster.material.r29.essence` ×1 (22.5%); `tmb.monster.material.r29.bone` ×1 (52.5%); không là rate hiện hành. Tra exact ID và BOM tại [mục vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).

## Kết quả độ phủ

60/60 ID, 300 hàng HP/ATK/DEF candidate, 16 chỉ số và 10 kháng mỗi loài; 32 normal R24 có bảng stat SOURCE (khác 5 hàng: 0), 6 loài legacy có bảng source theo vùng; 22 loài không có route trực tiếp hiện hành (leader/origin không tự thành nguồn thường). 30 map logic, camp keys lọc theo 60 ID. Không có activation/balance/earned/QA mới. Tiếp tục [34 encounter/Boss](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md) và [vật phẩm](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md).