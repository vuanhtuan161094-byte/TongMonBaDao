# PVE-X TOTAL PVE REFOUNDATION — MB01–MB08 R1
2026-12-14 ICT. **OWNER_AUTHORIZED_RESEARCH / CANDIDATE_OPEN / IMPLEMENTATION_NOT_GRANTED.**
Owner: “Chọn C — TOTAL PVE REFOUNDATION. Mở lại phạm vi nghiên cứu PvE chuyên sâu. Kế thừa HEAD mới nhất PR72, 94 hồ sơ nguồn và CF02. Thực hiện MB01–MB08 theo lô lớn, thiết kế định lượng, nghiên cứu các game tham chiếu, không tự thay đổi LOCK, chưa sửa runtime, không merge main, không Codex Cloud.”

**Continuation ECO01–02 (14/12/2026):** [Detailed 25 local and9 named encounters](TMB_PVE_ENCOUNTER_DEEP_DESIGN_ECO01.md), [whole-roster balance and progression](TMB_PVE_ECOSYSTEM_BALANCE_AND_PROGRESSION.md). 94/94 first-pass detailed candidates; previous evidence remains historical. New numeric/AI/skill/phase/balance proposals OPEN, no runtime approval.


Exact source pin `6b390fa34b8d195698105a4098f711e04f5684d5`. [Combat reset](../decisions/README.md#combat-decision-reset--owner-2026-12-12), [CF02 §12](TMB_COMBAT_FOUNDATION_DESIGN_CF02.md#12-owner-acceptance--2026-12-12-0957-ict): FD01–08=B design directions, not numeric approval. Pre-reset Combat choices historical, non-combat contracts and E03=A preserved. Existing [94-profile encyclopedia](TMB_PVE_MONSTER_ENCYCLOPEDIA.md), [Boss](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md), [PVE10](TMB_PVE10_MONSTER_EQUIPMENT_POWER_BALANCE.md), [scoped research](TMB_PVE_FARMING_RESEARCH.md). Source blobs:
- docs/design/D16_MONSTER_ANCHOR_COMBAT_CANDIDATE.json 917114e1b31a162b157feb249e3e5c1c4465fbe2
- godot/data/combat/r24_local_leaders.json 95a2752ef71e4da4f1ff03d4bc1a587e525cafec
- docs/design/D16_BOSS_LIFECYCLE_COMBAT_CANDIDATE.json 95b6baccd5aa6955624596aabd8022872d472b61
- docs/design/TMB_PVE10_POWER_BALANCE_EVIDENCE.json b5f690fad725e2eafe3413fdd299b69e223862c4
Native catalogue R24 behavior_ready=false, loot_ready=false (blob 63ae94b258b8f152a96a60c6d276121d7574a2b9); map_battle_v2.gd e317c5177856585055cf3eecfa09ac82805a2622 _area_targets(...limit), legacy pack/skittish and existing settlement; 24/25 local leaders attack_speed phase at45%, 12 no signature field. 25/30 candidate maps have only one ordinary species; source presence != live acceptance. No new population, map, drop, IDs, stats, economy, gear, Save or CI. Proposed names mapped to existing refs only; new behavior/latches require later review, not covert runtime/data change.

## Reference lessons
- [FFXII developer interview](https://blog.playstation.com/2017/07/07/extended-play-how-final-fantasy-xiis-gambit-created-one-of-the-most-distinct-rpgs-ever/): conditional AI priorities; apply bounded legal-action utility rather than manual button reaction.
- [GW2 Defiance bar](https://wiki.guildwars2.com/wiki/Defiance_bar): short windows to convert control into break pressure; avoid universal immunity or permanent stunlock.
- [FFXIV Duty Support](https://na.finalfantasyxiv.com/game_manual/dutysupport/): NPC teams can participate in authored dungeons; in TMB each mandatory boss mechanic needs a legal AI answer, no requirement for manual precision.
- [Monster Hunter Wilds interview](https://blog.playstation.com/2024/06/13/monster-hunter-wilds-interview-how-capcom-is-evolving-its-apex-franchise/): environment-linked herd behavior; use actual camp residents and local cooperation, not global ecology physics.

## MB01 — taxonomy
60 anchor species: 36 ordinary/23 elite/1 independent legacy Boss +25 encounter variants (local leader) +9 named =94 profiles, not 94 species. Ordinary: signature+basic; elite: signature+unique once/life trait; leader: species identity+unique transition; named: distinct kit/phase. Rank Thủ Lĩnh/Đại Yêu/Yêu Vương as source, no universal new stat scalar. Optional boss, no mandatory ordinary material progression. Keep E03=A, 22 no direct route HOLDs, existing source gear/loot, 30 hunters/40 active ordinary monsters/20 current camps/200 slots (R6 300 exception), existing admission ranked1–30 eligible groups≤6 vs legacy exact6, spawn timers, source maps, exact-once lifecycle/HP0 or finite win receipts. No arbitrary AoE victim cap; true single-target or chain is authored mechanic, not global cap.

## MB02 — ecology and AI
Dormant→patrol→alert→pursue→windup→commit→recover→return; HP0→settle→dead_wait→next generation. Candidate patrol3/aggro5/leash12 cells as starting test envelope, exact prior per-species values in MB03 comparator; preserve existing route topology and authorized spawn. No teleport or reload reset. Pack assist only live same-camp eligible ally within R5; up to 2 recruits/call, CD20s, no recursion or extra spawn. This is social assist, not AoE hit cap. Proposal ordinary decisions .5s, elite/boss .25s, stagger work; urgent visible threats event-driven. 30×40×2=2400 naive opposing pairs/full scan, 4 scans/s upper arithmetic9600 checks before local spatial buckets; not FPS. Use shared queries, cached navigation until invalidated, no each-frame global scans. Leash retreat path or guard/wait, no invented damage/reward. Movement and telegraph source geometry truth, no phantom VFX hit.

## MB03 — 60 exact species cards
All values proposed, source basic interval/range/ratio and aggro/leash historical comparator. Units cells, R radius, dải length×full width, quạt angle/R; circles target fixed center or around body stated; tầm targeting range. Damage ×actual ATK. Windup/CD seconds on combat clock; after commit recovery candidate .35 ordinary/.5 elite/.7 named; no ordinary hit reset. Interruption: no unreleased packets; .5s recovery; proposed next-ready no earlier than original start+CD, confirm action rights before activation. Target snapshot geometry at windup; contact actual positions, valid target generation/LOS at commit. Area all geometrically eligible. For unspecified center target range, use existing signature range as comparison until explicit review. All effects on positive contact unless self buff or zero-damage authored pulse; p=clamp(base+hit−typed resist,0,1), immunity first; root movement only, silence new spells only. Mark applies only source actor to target; shred shared; pen private; shield capacity vs DR separate; DoT total ATK budget snapshot split into 1s ticks, final fractional tick, same root/gen no duplicate, refresh higher remaining budget, no child crit/lifesteal/recursive proc. Buffs same category not stacked without authored rule. Successful legal cast self-effects deterministic. Basic physical comparator not a new universal element. All distinct skill labels proposed over existing IDs (no new registry).

| Species exact ID / name / realm / tier / element | Existing basic range/period/ratio; aggro/leash | New signature | Geometry | ATK | Windup/CD | Effect | AI | Counter |
|---|---|---|---|---:|---|---|---|---|
| truc_thu · Trúc Thử · R1.1 normal wood | 1.8/1.7/1; 5/12 | Mộc Ảnh Tập | đơn tầm4, lướt3 ô | 1.35 | .75/9 | mark riêng +10%/3s 70% | phục kích kẻ cô lập; rút về hang HP≤20% một lần/life | bảo vệ kẻ cô lập |
| thanh_lang · Thanh Lang · R1.1 normal wood | 1.8/1.9/1; 6/12 | Lang Quần Khiếu | vòng R4 đồng loại hiện hữu | 0 | .9/14 | ATK+15%/4s không cộng dồn | đi theo bầy, hú khi có ally | ngắt hú, tách bầy |
| hac_lang · Hắc Lang · R1.1 normal nether | 1.8/2.1/1; 7/12 | Hắc Nha Đột | dải5×1.2 | 1.6 | .85/9 | choáng .35s 75% | lao về kẻ gần, khóa hướng | né dải |
| nham_giap_thu · Nham Giáp Thú · R1.1 elite earth | 1.8/2.3/1; 5/12 | Nham Giáp Hộ Thân | bản thân | 0 | .8/12 | khiên20% HP/3s | guard nếu dự báo mất ≥15% HP | chờ hoặc phá khiên |
| u_hon · U Hồn · R1.3 normal nether | 1.8/1.7/1; 5/12 | U Mạch Hấp Linh | đơn tầm5 | 1.2 | 1.05/12 | hồi25% loss thực | kite 3–4 ô, ưu tiên HP hiện tại cao | áp sát/ngắt; route HOLD |
| huyet_lang_dau_dan · Huyết Lang Đầu Đàn · R1.3 elite fire | 1.8/1.9/1; 6/12 | Huyết Khiếu | vòng R5 đồng loại hiện hữu | 0 | 1.1/15 | ATK+18%/5s, chung khóa buff Thanh Lang | bảo vệ bầy, focus kẻ bị thương | ngắt/hạ đầu đàn |
| hac_lang_vuong · Hắc Lang Vương · R1.6 boss nether | 1.8/2.1/1; 7/12 | Hắc Nguyệt Trảo | quạt100° R4 | 1.65 | 1/9 | đẩy1 ô 75%; domain ref riêng: vòng R3 tầm7, 1.6 ATK, 1.8/20s, slow25%/2s 80% | lãnh địa riêng, mặt hướng kẻ gần | đánh sườn, rời vòng |
| thiet_boi_hung · Thiết Bối Hùng · R2.1 normal metal | 1.8/1.9/1; 5/12 | Kim Bối Phản Thế | bản thân | 0 | .9/12 | khiên24% HP/3s | phòng khi thấy cast nặng | đợi hết khiên |
| bich_thuy_xa · Bích Thủy Xà · R2.9 normal water | 1.8/1.7/1; 5/12 | Bích Xà Thủy Tiễn | đơn tầm5 | 1.25 | .85/9 | slow25%/2s 80% | tấn công rồi lùi1.5 ô nếu an toàn | khống chế lúc tiếp cận |
| xich_diem_bao · Xích Diễm Báo · R3.4 normal fire | 1.8/2.1/1; 7/12 | Xích Diễm Phốc | đơn tầm5, lướt3 ô | 1.65 | .85/10 | bỏng tổng .45 ATK/3s 75% | nhắm HP% thấp nhất nhìn thấy | bảo vệ hậu tuyến |
| han_suong_ho · Hàn Sương Hồ · R4.7 elite ice | 1.8/2.3/1; 8/12 | Sương Hồ Kết Giới | vòng R2.4 tầm5 | 1.1 | 1.2/12 | slow35%/3s 85% | chọn cụm địch, giữ4 ô | phân tán |
| bich_nhan_toan_nghe · Bích Nhãn Toan Nghê · R4.10 normal yang | 1.8/1.9/1; 6/12 | Toan Nghê Hống | quạt120° R3.8 | 1.45 | 1/10 | giảm ATK10%/3s 75% | hướng đông địch nhất | đứng sườn |
| ho_yeu_mi_su · Hồ Yêu Mị Sư · R5.8 elite metal | 1.8/2.3/1; 8/12 | Mị Nhãn Đoạt Tâm | đơn tầm6 | .9 | 1.3/13 | silence1s 75% | ưu tiên kẻ đang chuẩn bị cast | ngắt phép |
| dang_hon_quy · Đăng Hồn Quỷ · R5.7 elite nether | 1.8/2.3/1; 8/12 | Đăng Hồn Truy Ảnh | đơn tầm5 | 1.55 | .9/10 | mark riêng+15%/4s 80% | đi vòng theo navmesh, chọn mục tiêu cô lập | giữ đồng đội gần |
| bach_ho_tran_vuc · Bạch Hổ Trấn Vực · R5.2 normal yang | 1.8/1.9/1; 5/12 | Bạch Hổ Trấn Uy | bản thân | 0 | .85/11 | DR22%/3s | guard trước burst | đổi nhịp burst |
| cot_giap_ma_tuong · Cốt Giáp Ma Tướng · R6.9 normal earth | 1.8/1.7/1; 5/12 | Cốt Kích Hoành Tảo | quạt110° R4 | 1.55 | 1.1/10 | đẩy1 ô 70% | khóa hướng trước quét | đánh sườn |
| phu_van_thach_linh · Phù Văn Thạch Linh · R6.8 elite earth | 1.8/2.3/1; 8/12 | Thạch Phù Chấn | vòng R2.8 tầm5 | 1.45 | 1.4/12 | root .8s 80% | chọn cụm đứng sát | tách cụm |
| anh_duc_ma_sat · Ảnh Dực Ma Sát · R7.2 normal wind | 1.8/1.9/1; 6/12 | Ma Dực Độc Phong | quạt80° R4 | .95 | 1/11 | độc .6 ATK/4s 80% | giữ3–4 ô | tản đội |
| vo_dau_quy_tuong · Vô Đầu Quỷ Tướng · R7.3 normal nether | 5/1.9/1; 6/12 | Quỷ Tướng Tỏa Vực | vòng R2.5 tầm6 | 1.3 | 1.3/11 | slow30%/2.5s 80% | khóa tâm đông địch | rời vòng |
| han_duc_yeu_nga · Hàn Dực Yêu Nga · R8.9 elite ice | 5/2.3/1; 9/12 | Hàn Dực Xuyên Giáp | đơn projectile tầm7 | 1.6 | 1.05/9 | shred18% DEF/3s 80% | ưu tiên DEF cao | che chắn mục tiêu |
| hac_lan_ngu_yeu · Hắc Lân Ngư Yêu · R8.5 normal nether | 1.8/2.1/1; 7/12 | Hắc Lân Thủy Tảo | quạt110° R3.5 | 1.5 | 1.05/10 | slow20%/2s 75% | giữ lãnh địa ven nước hợp lệ | đánh sườn |
| kim_vu_ung · Kim Vũ Ưng · R9.5 normal metal | 1.8/1.9/1; 6/12 | Kim Vũ Lao Vân | dải5×1.4 | 1.5 | 1.15/10 | pen20% riêng packet | lao trên đường hợp lệ, không miễn dmg | rời dải |
| hac_lien_ma_nu · Hắc Liên Ma Nữ · R10.8 elite nether | 1.8/2.3/1; 8/12 | Hắc Liên Ấn | vòng R2 tầm6 | 1.35 | 1.2/11 | mark riêng+15%/4s 80% | chọn kẻ tách đội, không clone actor | đổi vị trí |
| da_du_quy · Dạ Du Quỷ · R10.9 elite nether | 1.8/2.3/1; 8/12 | Dạ Vực Tỏa Hồn | vòng R2.6 tầm6 | 1 | 1.3/13 | root1.1s 80% | chọn cụm đông | tản/ngắt |
| bach_cot_cuu_anh · Bạch Cốt Cửu Anh · R10.9 normal earth | 1.8/1.7/1; 5/12 | Cửu Cốt Kiên Thân | bản thân | 0 | .9/12 | khiên26% HP/3.5s | quay mặt về nguy cơ; không chín đầu chín packet | phá khiên |
| u_minh_mieu · U Minh Miêu · R11.1 normal nether | 1.8/2.3/1; 5/12 | U Miêu Hoán Ảnh | đơn tầm4.5 | 1.4 | .85/10 | mark riêng+10%/3s 75% | lách bên2 ô, không iframe | chặn đường chạy |
| huyen_vu_tran_hai · Huyền Vũ Trấn Hải · R11.8 elite water | 1.8/2.3/1; 8/12 | Huyền Vũ Trấn Triều | quạt150° R4 | 1.55 | 1.4/11 | đẩy1.2 ô 85% | giữ mặt trước | đánh sườn/xa |
| liet_hoa_su · Liệt Hỏa Sư · R12.4 normal fire | 1.8/1.7/1; 5/12 | Liệt Hỏa Sư Hống | quạt90° R4.5 | 1.55 | 1.1/10 | bỏng .5 ATK/4s 80% | chọn cụm trước mặt | né quạt |
| bang_phach_loc · Băng Phách Lộc · R12.7 elite ice | 1.8/1.9/1; 6/12 | Băng Phách Linh Quang | vòng R4 đồng loại | 0 | 1.1/14 | hồi6% HP tối đa mỗi ally hiện hữu, trừ bản thân | chọn đồng loại thiếu HP | ngắt hồi |
| hac_vu_yeu_tuong · Hắc Vũ Yêu Tướng · R13.9 normal nether | 1.8/2.1/1; 7/12 | Hắc Vũ Trùng Kích | dải6×1.3 | 1.65 | 1.1/10 | choáng .4s 80% | chọn dải đông địch | né dải |
| bach_cot_yeu_nhan · Bạch Cốt Yêu Nhân · R14.2 normal earth | 1.8/2.3/1; 8/12 | Bạch Cốt Tập Sát | đơn tầm5 | 1.55 | .9/11 | shred10%/3s 75% | chọn người vừa cast công khai | bảo vệ caster |
| hac_giac_yeu_vien · Hắc Giác Yêu Viên · R15.6 normal nether | 1.8/1.7/1; 5/12 | Hắc Giác Bất Động | bản thân | 0 | 1/12 | DR25%/3s | guard sau đòn nặng thực | dồn sau guard |
| quy_hoa_phap_su · Quỷ Hỏa Pháp Sư · R15.1 normal fire | 1.8/2.3/1; 8/12 | Quỷ Hỏa Thực Mạch | đơn tầm6 | 1.35 | 1.1/12 | hồi25% loss thực, không từ DoT | kite, chọn HP cao | áp sát/ngắt |
| dia_nguc_ma_soai · Địa Ngục Ma Soái · R16.3 normal nether | 1.8/1.7/1; 5/12 | Ma Soái Phá Trận | dải5×1.6 | 1.7 | 1.15/11 | shred12%/3s 80% | đánh kẻ chắn đường, không xuyên vật cản | dời vị trí |
| hac_phong_cung_ky · Hắc Phong Cùng Kỳ · R16.8 elite wind | 1.8/2.3/1; 8/12 | Hắc Phong Cuồng Tập | dải6×1.8 | 1.75 | 1.2/10 | đẩy1.2 ô 80% | lao khóa điểm | né dải |
| bich_lan_yeu_co · Bích Lân Yêu Cơ · R17.8 elite metal | 1.8/1.9/1; 6/12 | Bích Lân Kim Tỏa | đơn projectile tầm7 | 1.4 | 1.2/12 | silence1.1s 80% | chọn kẻ hỗ trợ tầm xa | ngắt/chắn |
| am_ha_quy_tuong · Âm Hà Quỷ Tướng · R17.7 elite water | 1.8/1.9/1; 6/12 | Âm Hà Đoạt Ảnh | đơn tầm6 lướt3.5 | 1.65 | 1.05/11 | slow30%/3s 80% | chọn kẻ cô lập | giữ đội |
| bang_phach_giao · Băng Phách Giao · R17.4 normal ice | 1.8/1.9/1; 6/12 | Băng Giao Thổ Tức | quạt75° R6 | 1.55 | 1.3/12 | slow40%/2.5s 85% | chốt hướng | né quạt |
| huyen_uyen_ma_quan · Huyền Uyên Ma Quân · R18.9 normal nether | 1.8/2.1/1; 7/12 | Huyền Uyên Trọng Kích | vòng R2.7 tầm5 | 1.55 | 1.25/12 | đẩy .8 ô 75% | chọn cụm cận chiến | rời vòng |
| bat_tu_huyet_ma · Bất Tử Huyết Ma · R19.2 normal nether | 1.8/2.3/1; 8/12 | Huyết Ma Thực Huyết | đơn tầm4 | 1.15 | 1/10 | hồi30% loss thực, không revive | bám mục tiêu HP cao | khống chế/giảm hồi |
| cuu_thien_phuong_hoang · Cửu Thiên Phượng Hoàng · R20.7 normal yang | 1.8/2.1/1; 5/12 | Phượng Hoàng Dương Viêm | quạt110° R5 | 1.6 | 1.3/12 | bỏng .55 ATK/4s 80% | chọn cụm, không hồi sinh mặc định | né quạt |
| huyet_nguyet_quy_vuong · Huyết Nguyệt Quỷ Vương · R21.6 normal nether | 1.8/1.7/1; 5/12 | Huyết Nguyệt Thôn Linh | vòng R2.5 tầm6 | 1.2 | 1.25/12 | hồi18% tổng loss thực ≤8% HP/lần | chọn cụm áp lực | tản/ngắt |
| van_kiem_co_ve · Vạn Kiếm Cơ Vệ · R21.8 elite metal | 1.8/1.9/1; 6/12 | Vạn Kiếm Phi Trận | dải7×1.4 | 1.8 | 1.35/12 | pen25% riêng packet | giữ5–6 ô | né dải/áp sát |
| hac_nhat_ma_vuong · Hắc Nhật Ma Vương · R22.8 elite fire | 1.8/1.9/1; 6/12 | Hắc Nhật Thiêu Ấn | vòng R3 tầm7 | 1.55 | 1.4/12 | bỏng .6 ATK/4s 85% | chốt tâm cụm | rời vòng |
| cuu_u_thi_hoang · Cửu U Thi Hoàng · R22.9 elite nether | 1.8/1.9/1; 6/12 | Cửu U Cấm Vực | vòng R3 tầm6 | 1.15 | 1.4/14 | root1.2s 80% | chốt tâm | ngắt/thoát |
| hu_khong_thien_chu · Hư Không Thiên Chu · R22.10 normal earth | 1.8/2.1/1; 7/12 | Thiên Chu Kết Võng | vòng R2.5 tầm6 | 1.15 | 1.2/11 | root .8s 75%; độc .4 ATK/4s 75% độc lập | ưu tiên ranh lãnh địa | rời vòng |
| hu_khong_linh_mieu · Hư Không Linh Miêu · R23.3 normal wood | 1.8/1.9/1; 6/12 | Linh Miêu Ảnh Phốc | đơn tầm6 | 1.65 | .95/10 | mark riêng+12%/3s 80% | chọn kẻ cô lập | bảo vệ sườn |
| thai_duong_kim_o · Thái Dương Kim Ô · R23.10 elite metal | 5/2.3/1; 9/12 | Kim Ô Nhật Mang | dải7×1.6 | 1.7 | 1.3/11 | shred18%/3s 80% | giữ tầm, chọn DEF cao | né dải |
| hon_don_hung_thu · Hỗn Độn Hung Thú · R24.10 normal yang | 1.8/2.3/1; 8/12 | Hỗn Độn Nộ Chấn | quạt150° R4.5 | 1.75 | 1.3/12 | đẩy1.2 ô 80% | quét trước mặt | đánh sườn |
| van_cot_huyet_ho · Vạn Cốt Huyết Hổ · R25.9 elite earth | 1.8/2.3/1; 8/12 | Huyết Hổ Liệp Sát | đơn tầm6 | 1.8 | 1.1/11 | hồi20% loss thực; mark riêng+12%/3s 75% | chọn người vừa nhận dmg | guard mục tiêu |
| cuu_u_yeu_ton · Cửu U Yêu Tôn · R25.9 normal metal | 1.8/1.7/1; 5/12 | Cửu U Kim Trảm | dải6×1.6 | 1.7 | 1.15/11 | pen20% riêng packet | chọn dải trước mặt | né dải |
| hu_khong_yeu_lien · Hư Không Yêu Liên · R26.4 normal wood | 5/1.7/1; 5/12 | Yêu Liên Tỏa Mạch | vòng R3 tầm7 | 1.35 | 1.4/12 | root1s 80% | giữ tầm, chọn cụm | rời vòng |
| cuu_u_huyet_hat · Cửu U Huyết Hạt · R26.6 normal earth | 1.8/1.7/1; 5/12 | Huyết Hạt Độc Vĩ | quạt100° R4 | 1.35 | 1/10 | độc .65 ATK/4s 80% | quét đuôi, không spawn bầy | đánh sườn |
| diet_gioi_ma_su · Diệt Giới Ma Sư · R27.8 normal nether | 1.8/2.1/1; 7/12 | Diệt Giới Ma Hống | quạt120° R5 | 1.7 | 1.25/11 | giảm ATK12%/3s 80% | chọn hướng cụm | phân tán |
| thai_co_co_hoang · Thái Cổ Cơ Hoàng · R27.10 elite earth | 1.8/1.9/1; 6/12 | Cơ Hoàng Trọng Pháo | dải8×1.6 | 1.9 | 1.5/13 | shred20%/3s 80% | giữ5–6 ô | né dải/áp sát |
| hon_nguyen_lan_thu · Hỗn Nguyên Lân Thú · R28.1 normal wood | 1.8/2.3/1; 5/12 | Hỗn Nguyên Mộc Giáp | bản thân | 0 | 1/12 | khiên28% HP/3.5s | guard nếu dự báo mất ≥15% HP | phá/chờ |
| hon_don_co_thu · Hỗn Độn Cổ Thụ · R28.7 elite wood | 1.8/1.9/1; 6/12 | Cổ Thụ Sinh Mạch | vòng R3 tầm6 | 1.2 | 1.5/13 | hồi20% tổng loss thực ≤8% HP/lần | giữ rễ, chọn cụm | tản/ngắt |
| vo_tuong_yeu_long · Vô Tướng Yêu Long · R29.4 normal wood | 1.8/1.7/1; 5/12 | Vô Tướng Long Tức | dải7×1.8 | 1.75 | 1.3/12 | slow25%/3s 80% | khóa hướng, không tàng hình thật | né dải |
| hon_don_yeu_thanh · Hỗn Độn Yêu Thánh · R29.8 elite metal | 1.8/2.3/1; 8/12 | Yêu Thánh Kim Luân | vòng R3.5 quanh thân | 1.7 | 1.4/12 | pen25% riêng packet | quét cụm gần | giữ ngoài vòng |
| hon_nguyen_ma_than · Hỗn Nguyên Ma Thần · R29.6 elite nether | 1.8/2.3/1; 8/12 | Hỗn Nguyên Ma Vực | vòng R3.2 tầm7 | 1.4 | 1.5/14 | hồi18% tổng loss thực ≤8% HP/lần | khóa tâm cụm, không summon | tản/ngắt |

### Elite: 23 unique once/life phase traits
Threshold crossed if alive queues once; death cancels; heal never rearms. Trait replaces generic enrage, not cumulative leader+elite phase. No new IDs. Existing trait slot only. Geometry centered on self unless target stated; ranged trait uses species signature target range unless explicit. Stated warning is windup; no repeating cooldown. Exact phase state persistence HOLD if not supported.

| Species | Trait |
|---|---|
| nham_giap_thu | 60%: khiên15% HP/4s, báo1s |
| huyet_lang_dau_dan | 55%: ally hiện hữu R5 ATK+20%/5s, báo1.2s |
| han_suong_ho | 55%: vòng R2.5, 1 ATK, slow40%/3s 85%, báo1.3s |
| ho_yeu_mi_su | 45%: đơn .8 ATK tầm6, silence1.2s 80%, báo1.2s |
| dang_hon_quy | 45%: lướt bên2 ô hợp lệ không iframe, mark riêng12%/4s 80% khi hit kế |
| phu_van_thach_linh | 60%: vòng R2.8 1.1 ATK, root1s 80%, báo1.5s |
| han_duc_yeu_nga | 50%: projectile1.3 ATK tầm7 shred20%/3s 80%, báo1.2s |
| hac_lien_ma_nu | 45%: vòng R2 1 ATK, mark riêng15%/4s 80%, báo1.3s |
| da_du_quy | 55%: vòng R2.5 .9 ATK root1.1s 80%, báo1.4s |
| huyen_vu_tran_hai | 60%: DR25%/4s, báo1.1s |
| bang_phach_loc | 55%: hồi5% HP ally R4, bản thân khiên10%/3s, báo1.2s |
| hac_phong_cung_ky | 45%: dải6×1.8 1.45 ATK, đẩy1 ô 80%, báo1.3s |
| bich_lan_yeu_co | 50%: đơn tầm7 1 ATK silence1s 80%, báo1.2s |
| am_ha_quy_tuong | 45%: dải5×1.3 1.35 ATK, slow30%/3s 80%, báo1.3s |
| van_kiem_co_ve | 55%: 2 dải6×1.2, .7 ATK/lượt cách .8s, báo1.2s riêng |
| hac_nhat_ma_vuong | 45%: vòng R3 1.3 ATK, bỏng .45 ATK/3s 80%, báo1.4s |
| cuu_u_thi_hoang | 55%: vòng R3 1 ATK root1.2s 80%, báo1.4s |
| thai_duong_kim_o | 50%: dải7×1.5 1.45 ATK pen20%, báo1.4s |
| van_cot_huyet_ho | 45%: đơn tầm6 1.45 ATK, hồi25% loss thực, báo1.2s |
| thai_co_co_hoang | 55%: dải8×1.6 1.5 ATK shred15%/3s 80%, báo1.5s |
| hon_don_co_thu | 45%: channel2s hồi8% HP nếu không ngắt |
| hon_don_yeu_thanh | 40%: vòng R3.5 1.65 ATK, báo1.5s |
| hon_nguyen_ma_than | 45%: vòng R3 1.25 ATK hồi15% loss ≤6% HP, báo1.5s |

## MB04 — 25 exact local leader encounters
Preserve stats, tier, existing composite encounter key, reward, admission, cooldown and route. Candidate reuse MB03 signature and replace old phase once/life, no additional elite trait. Default phase windup1.5s unless specified; CD N/A. A multi-hit phase triggers once and schedules distinct releases. No new actor/source/skill IDs. Missing signature source field = integration HOLD not live proof.

| Exact encounter key | Existing phase | Proposed HP threshold | Transition | Quantified effect | Counter |
|---|---|---:|---|---|---|
| hunt_r02/c10/leader/thiet_boi_hung | damage_reduction@45% | 60% | Kim Bối Thiết Thành | khiên22% HP/4s | phá/chờ |
| hunt_r03/c10/leader/xich_diem_bao | attack_speed@45% | 55% | Xích Ảnh Truy Sát | đánh dấu người HP% thấp5s; 2 lao đơn tầm5, mỗi1.35 ATK, cách ≥2s, báo1.2s mỗi lượt | bảo vệ người bị dấu |
| hunt_r04/c10/leader/han_suong_ho | attack_speed@45% | 65% | Băng Vực Hồ Ảnh | vòng R3 tầm6, 1.6 ATK slow35%/4s 85% | né vòng |
| hunt_r05/c10/leader/ho_yeu_mi_su | attack_speed@45%; no signature | 50% | Mị Tâm Cấm Chú | đơn tầm6, 1 ATK silence1.5s 80% | ngắt |
| hunt_r06/c10/leader/phu_van_thach_linh | attack_speed@45%; no signature | 65% | Phù Thạch Trấn Địa | vòng R3 tầm5, 1.6 ATK root1s 80% | tản |
| hunt_r07/c10/leader/anh_duc_ma_sat | attack_speed@45% | 55% | Độc Phong Phệ Mạch | quạt120° R5, 1.1 ATK + độc .8 ATK/5s 85% | rời quạt |
| hunt_r08/c10/leader/han_duc_yeu_nga | attack_speed@45% | 50% | Băng Vũ Phá Giáp | dải7×1.4, 1.7 ATK shred22%/4s 80% | né dải |
| hunt_r09/c10/leader/kim_vu_ung | attack_speed@45%; no signature | 55% | Kim Vũ Thiên Trụ | 2 dải6×1.2 vuông góc cách .8s, .9 ATK/lượt, báo1.4s riêng | đổi vị trí |
| hunt_r10/c10/leader/hac_lien_ma_nu | attack_speed@45% | 45% | Hắc Liên Bạo Ấn | mark một người3s, vòng R2 ở điểm chốt lúc báo 1.65 ATK | tách đội |
| hunt_r12/c10/leader/bang_phach_loc | attack_speed@45% | 60% | Băng Linh Hộ Quần | ally R4 hồi8% HP tối đa; bản thân khiên15%/4s | ngắt hồi |
| hunt_r13/c10/leader/hac_vu_yeu_tuong | attack_speed@45%; no signature | 55% | Hắc Vũ Phá Trận | dải7×1.8 1.85 ATK choáng .5s 80% | né |
| hunt_r14/c10/leader/bach_cot_yeu_nhan | attack_speed@45% | 45% | Bạch Cốt Phá Mạch | đơn tầm6 1.65 ATK shred25%/4s 80% | guard mục tiêu |
| hunt_r16/c10/leader/hac_phong_cung_ky | attack_speed@45%; no signature | 55% | Cuồng Phong Liên Tập | 2 dải6×1.6 mỗi1 ATK, cách1.1s báo1.3s riêng | né từng dải |
| hunt_r17/c10/leader/bich_lan_yeu_co | attack_speed@45%; no signature | 60% | Kim Lân Cấm Thuật | vòng R2.8 tầm6 1.1 ATK silence1.2s 80% | ngắt/tản |
| hunt_r18/c10/leader/huyen_uyen_ma_quan | attack_speed@45%; no signature | 50% | Huyền Uyên Hám Địa | vòng R3.2 tầm5 1.9 ATK đẩy1.2 ô 85%, báo1.7s | rời vòng |
| hunt_r19/c10/leader/bat_tu_huyet_ma | attack_speed@45% | 40% | Huyết Mạch Hồi Sinh | channel2s, hồi12% HP tối đa một lần nếu không ngắt; không revive | ngắt |
| hunt_r21/c10/leader/van_kiem_co_ve | attack_speed@45%; no signature | 65% | Thất Tinh Kiếm Trận | 3 dải7×1.1 .7 ATK/lượt, cách .7s, báo1.2s riêng, không spawn kiếm actor | né từng dải |
| hunt_r22/c10/leader/hac_nhat_ma_vuong | attack_speed@45% | 50% | Hắc Nhật Thiêu Thiên | vòng R3.4 tầm7, 1.5 ATK + bỏng .7 ATK/5s 80%, báo1.7s | rời vòng |
| hunt_r23/c10/leader/thai_duong_kim_o | attack_speed@45% | 55% | Nhật Mang Phân Không | dải8×2 1.9 ATK pen25% báo1.6s | né |
| hunt_r24/c10/leader/hon_don_hung_thu | attack_speed@45%; no signature | 45% | Hỗn Độn Phá Sơn | quạt150° R5 2 ATK đẩy1.5 ô 80%, báo1.7s | đánh sườn |
| hunt_r25/c10/leader/van_cot_huyet_ho | attack_speed@45% | 55% | Huyết Hổ Bách Liệp | mark 1 người4s; đơn tầm6 1.8 ATK hồi25% loss thực | bảo hộ |
| hunt_r26/c10/leader/hu_khong_yeu_lien | attack_speed@45%; no signature | 60% | Liên Đài Cấm Mạch | vòng R3.5 tầm7 1.3 ATK root1.4s 80%, báo1.7s | rời vòng |
| hunt_r27/c10/leader/thai_co_co_hoang | attack_speed@45%; no signature | 50% | Cơ Hoàng Quang Pháo | dải8×2 2 ATK shred20%/4s 80%, báo1.8s | né dải |
| hunt_r28/c10/leader/hon_don_co_thu | attack_speed@45% | 45% | Cổ Thụ Sinh Mệnh | channel2.2s hồi10% HP một lần; vòng R3 slow25%/3s khi contact 80% | ngắt/rời |
| hunt_r29/c10/leader/hon_don_yeu_thanh | attack_speed@45%; no signature | 40% | Kim Luân Phá Giới | vòng R4 quanh thân 2.1 ATK pen25%, báo1.8s | giữ cự ly |

## MB05 — 9 named Boss, 38 exact source skill refs
Same boss IDs/territory/rank/source/cooldown/loot/admission. Existing phase thresholds retained as proposal comparator not mechanical LOCK. Windup and cooldown as listed. Named basic may coexist only via legal clock; no reset. When multi-phase schedules overlap warning times, separate display and exact later release (e.g. a phase warning may begin before previous release); cancel unreleased phases on successful interruption. Targets all legal geometry, one contact/phase/gen. Rank not stat scalar. Default element source unless specified; areas do not spawn actors. Counterplay: leave shape before hit, guard, interrupt or break when legal; avoid forced manual puzzles. Each phase opens later actions; no mandatory immediate combo. All 38 exact refs remain mapped, names/effects candidate.

### Thiết Giáp Sơn Viên · tmb.boss.thiet_giap_son_vien
R1.5, thu_linh, thanh_truc_lam. 70% mở khiên; 35% địa chấn. Phá thế trên active_02 và ultimate, 100 điểm/3s, stagger2s.

| Existing skill suffix | Proposed name | Geometry | ATK budget | Windup/CD | Effect | Minimum phase |
|---|---|---|---:|---|---|---:|
| rock_slam | Nham Chấn | vòng R2.6 quanh boss | 1.25 | 1.2/8 | đẩy .6 ô 80% | 1 |
| stone_breaker | Phá Sơn Kích | đơn tầm3.6 | 1.8 | 1.25/12 | pen20% | 2 |
| active_01 | Hoành Sơn Chưởng | quạt100° R4.8 | 1.6 | 1.4/11 | khóa hướng | 1 |
| active_02 | Liệt Địa Chấn | bản thân | 0 | 3/17 | khiên22% HP/4s; phá thế | 2 |
| active_03 | Phi Thạch Truy Sát | đơn projectile tầm8 | 1.3 | 1.5/13 | mark riêng+12%/4s 80% | 1 |
| ultimate | Sơn Băng Liệt Địa | 2 vòng R3.2, tâm khóa riêng | 2×.85 | 3/38 | lượt2 sau1.2s báo riêng1.2s; phá thế | 3 |

### Xích Viêm Lang Vương · tmb.boss.xich_viem_lang_vuong
R1.7, dai_yeu, bach_thach_khe. 70% ưu tiên kẻ có dấu và bầy hiện hữu; 35% ba dải hỏa. Không thêm quái.

| Existing skill suffix | Proposed name | Geometry | ATK budget | Windup/CD | Effect | Minimum phase |
|---|---|---|---:|---|---|---:|
| active_01 | Hỏa Lang Đột | dải7×1.4 | 1.65 | 1.3/12 | bỏng .4 ATK/3s 80% | 1 |
| active_02 | Lang Nha Xé | đơn tầm3.8 | 1.2 | 1/11 | mark riêng+15%/4s 85% | 1 |
| active_03 | Lang Vương Khiếu | vòng R5 đồng loại hiện hữu | 0 | 1.4/20 | ATK+20%/5s; không ally bỏ cast | 2 |
| ultimate | Liệt Hỏa Lang Nguyên | 3 dải6×1.2 khác hướng | 3×.65 | 2/36 | cách .8s, báo từng dải ≥1.2s, không khóa CC | 3 |

### Bách Độc Chu Hậu · tmb.boss.bach_doc_chu_hau
R1.9, yeu_vuong, hac_phong_coc. 70% vùng độc; 35% độc triều. Phá thế ultimate100/3s; không triệu hồi mới.

| Existing skill suffix | Proposed name | Geometry | ATK budget | Windup/CD | Effect | Minimum phase |
|---|---|---|---:|---|---|---:|
| active_01 | Độc Châm Phún | quạt85° R7 | 1.05 | 1.2/9 | độc .6 ATK/5s 80% | 1 |
| active_02 | Thiên Võng Phược Thân | vòng R2 tầm6 | .55 | 1.4/16 | root1.1s 80% | 1 |
| active_03 | Độc Vụ Tràn Hang | vòng R3.2 tầm7.5, 4 nhịp cách1s | 4×.3 | 1.7/20 | vùng4s, độc .35 ATK/4s 75% mỗi root/gen một lần | 2 |
| ultimate | Vạn Độc Phun Triều | quạt150° R8 | 1.9 | 3/39 | độc .9 ATK/6s 85%, phá thế | 3 |

### Lôi Ngục Tiên Tướng · tmb.boss.loi_nguc_tien_tuong
R11.6, thu_linh, hunt_r11. 72% dấu; 36% thiên kiếp. Phá thế immortal_3 125/3.5s.

| Existing skill suffix | Proposed name | Geometry | ATK budget | Windup/CD | Effect | Minimum phase |
|---|---|---|---:|---|---|---:|
| immortal_1 | Thiên Lôi Khai Ngục | dải8×1.5 | 1.55 | 1.35/9 | Lôi, choáng .35s 80% | 1 |
| immortal_2 | Trấn Hồn Áp Mạch | vòng R3.2 tầm7 | .85 | 1.6/15 | Lôi, mark riêng+15%/4s 85% | 2 |
| immortal_3 | Lôi Ngục Thiên Kiếp | 3 vòng R2.5 tại 3 tâm | 3×.65 | 3.5/28 | cách1s, báo riêng1.2s, phá thế | 3 |

### Hàn Nguyệt Ảo Hậu · tmb.boss.han_nguyet_ao_hau
R15.7, dai_yeu, hunt_r15. 72% ảo ảnh có dấu phân biệt; 36% băng vực. Phá thế immortal_3 125/3.5s; ảo chỉ là visual hazard decoy.

| Existing skill suffix | Proposed name | Geometry | ATK budget | Windup/CD | Effect | Minimum phase |
|---|---|---|---:|---|---|---:|
| immortal_1 | Hàn Nguyệt Xuyên Ảnh | dải7×1.4 | 1.4 | 1.4/9 | Băng, slow35%/3s 85% | 1 |
| immortal_2 | Hàn Nguyệt Kính Ảnh | 2 vòng R2 tầm6, 1 thật/1 ảo | 1.35 thật | 1.8/15 | ảo không hit/loot/actor; thật root1s 80% | 2 |
| immortal_3 | Nguyệt Lạc Băng Vực | vòng R4 tầm8 | 1.9 | 3.5/28 | Băng slow45%/3s 85%, phá thế | 3 |

### U Minh Cổ Tiên · tmb.boss.u_minh_co_tien
R20.10, yeu_vuong, hunt_r20. 72% độc vực; 36% hút máu. Phá thế immortal_3 125/3.5s; không spawn linh hồn có reward.

| Existing skill suffix | Proposed name | Geometry | ATK budget | Windup/CD | Effect | Minimum phase |
|---|---|---|---:|---|---|---:|
| immortal_1 | U Minh Phệ Linh | đơn tầm7 | 1.45 | 1.4/9 | hồi30% loss thực ≤8% HP/lần | 1 |
| immortal_2 | Cổ Tiên Thực Mạch | vòng R3.2 tầm7 | .85 | 1.7/15 | độc .7 ATK/5s 80% | 2 |
| immortal_3 | Vạn Hồn Thôn Thiên | vòng R4 tầm8 | 1.8 | 3.5/28 | hồi25% tổng loss ≤10% HP/lần, phá thế | 3 |

### Cửu Tiêu Kiếp Long · tmb.boss.cuu_tieu_kiep_long
R30.10, thu_linh, hunt_r30. 70% nhiều tâm; 35% long tức. Phá thế divine_5 150/4s; không rank scalar.

| Existing skill suffix | Proposed name | Geometry | ATK budget | Windup/CD | Effect | Minimum phase |
|---|---|---|---:|---|---|---:|
| divine_1 | Thiên Tôn Trảo Kích | đơn tầm2.8 | 1.65 | .6/3 | Lôi; không reset thường kích | 1 |
| divine_2 | Thần Lôi Phân Dã | dải9×2 | 1.75 | 1.6/10 | Lôi, khóa hướng | 1 |
| divine_3 | Thiên Địa Áp Cảnh | vòng R4 tầm8 | 1.05 | 1.8/17 | Lôi mark riêng+15%/4s 85% | 2 |
| divine_4 | Kiếp Lôi Đoạn Mạch | 3 vòng R2.5 tại tâm khác nhau tầm8 | 3×.55 | 2/22 | cách .9s báo riêng1.2s; slow30%/3s 80% mỗi root/gen 1 lần | 2 |
| divine_5 | Cửu Tiêu Diệt Thế | 2 quạt150° R9 khác hướng | 2×1.25 | 4/42 | cách1.3s báo riêng1.5s, phá thế | 3 |

### Bất Diệt Huyết Ma Tôn · tmb.boss.bat_diet_huyet_ma_ton
R30.10, dai_yeu, hunt_r30. 70% huyết ngục; 35% huyết hải. Phá thế divine_4 150/4s; heal một lần/life, không revive.

| Existing skill suffix | Proposed name | Geometry | ATK budget | Windup/CD | Effect | Minimum phase |
|---|---|---|---:|---|---|---:|
| divine_1 | Huyết Trảo | đơn tầm3 | 1.65 | .65/3 | Hỏa, hồi20% loss thực | 1 |
| divine_2 | Huyết Hà Trảm | dải8×1.8 | 1.7 | 1.5/10 | Hỏa mark riêng+12%/4s 80% | 1 |
| divine_3 | Huyết Ngục | vòng R3.6 tầm8 | 1.05 | 1.9/17 | Hỏa bỏng .8 ATK/5s 80% | 2 |
| divine_4 | Bất Diệt Huyết Mạch | bản thân | 0 | 4/22 | hồi12% HP tối đa thành công tối đa1/life; phá thế | 2 |
| divine_5 | Huyết Hải Diệt Thế | vòng R5 quanh thân | 2.5 | 2.8/42 | Hỏa hồi20% loss thực ≤10% HP/lần | 3 |

### Thái Sơ Pháp Tắc Đế · tmb.boss.thai_so_phap_tac_de
R30.10, yeu_vuong, hunt_r30. 70% tịnh hóa; 35% Kim/Thủy luân phiên. Phá thế divine_4 150/4s; không đổi hệ ngầm.

| Existing skill suffix | Proposed name | Geometry | ATK budget | Windup/CD | Effect | Minimum phase |
|---|---|---|---:|---|---|---:|
| divine_1 | Thái Sơ Kim Ấn | đơn tầm3 | 1.7 | .65/3 | Kim, pen20% | 1 |
| divine_2 | Hàn Thủy Phân Dã | dải9×1.8 | 1.65 | 1.6/10 | Thủy slow30%/3s 80% | 1 |
| divine_3 | Thiên Địa Luật Ấn | vòng R3.8 tầm8 | 1.1 | 1.9/17 | Âm mark riêng+15%/4s 85% | 2 |
| divine_4 | Pháp Tắc Tịnh Hóa | bản thân | 0 | 4/22 | Kim, gỡ tối đa2 debuff hợp lệ; không xóa life/phase/proc; phá thế | 2 |
| divine_5 | Thái Sơ Luật Lệnh | 2 vòng R4 tầm8, Kim/Thủy luân phiên | 2×1.35 | 2.8/42 | cách1.3s, báo riêng1.5s, từng packet 1 hành | 3 |

### Named break proposal
Only windows explicitly authored above: 100/125/150 points human/immortal/divine, warning and actual windup3/3.5/4s respectively, no fake extra time. Each distinct accepted hard CC root25, explicit legal spell interrupt35, slow/root pressure10; root counted once at maximum applicable value, no child/multi-target/DoT/pet repeated point; same root cannot both cancel and consume separate break points. During break-enabled protected cast, qualifying interrupt converts to pressure rather than unconditional immediate cancellation; otherwise interrupt per actual susceptibility. On zero cancel only unreleased phases, stagger2s, no automatic damage bonus, close same cast window. Outside window named hard duration×.35/soft×.65, leader ×.6/×.85 proposed, no duplicate probability reduction, explicit immunity precedence. Taunt separate (redirect only eligible uncommitted action, no forced movement). Example 4×25=100, 3×35=105; same root25+35=max35; 5×35≥150. If no control build, actual safe evade/guard alternative must exist; never require a specific school or forced manual. Test cast availability, reach and break feasibility before acceptance. Phase heal/trait latches must survive retreat/reload, no reroll; if new Save fields needed HOLD. Hàn Nguyệt decoy presentation only, visible real-vs-false cue and structured hazard event; no fake target, clone or loot. Xích Viêm uses actual ally only. No new summons until FD07 ownership/population and sources explicitly accepted.

## MB06 — Ngũ Hành & event rights
FD06 basic counter cycle Kim>Mộc>Thổ>Thủy>Hỏa>Kim, factor1.25/.8/1; Lôi/Phong/Băng/Dương/Âm neutral unless separately authored. Actual element of packet, never implicit root activation or global reaction chain. Mixed weights sum1, aggregate once, actual source resistance. FD03 neutral comparison k2; damage=ATK×ratio×crit×authorized outgoing×2ATK/(2ATK+DEF_eff)×match×(1−resist)×authorized DR then FD05 shield/order; DEF_eff=DEF×(1−shared shred)×(1−private pen). Example raw1000 strong vs20% resist=1000, weak=640; effect base80%+hit10pp−resist25pp=65%. Status chance and duration distinct. No universal blanket immunity or new global root/passive effects. DoT bounded per actual root/gen; heal <= missing HP and actual loss, shield distinct; no reflection recursion, clone/root duplicate, fake receipts. Preserve stable attack owner/source/stat owner, root/phase/packet IDs and target gen; one earned terminal settlement. 
   
## MB07 — AI party coordination and counterplay
CF02 bounded utility horizon3s or action committed duration if longer; legal basic/skill/move/guard/interrupt/retreat/support only, useful damage clipped to HP / target Hmax + actual ally saved/Hmax + actual heal/Hmax + .25 expected kill − forecast self loss/Hmax − authored cost/opportunity, no double count. Known visible telegraph and current legal capabilities only; no future RNG/clairvoyance. Reject lethal voluntary action if survivable alternative unless explicitly owner per-disciple risk. Candidate danger planner 8 directions + stay, time=path distance / actual speed + remaining lock, require exit before hit−.10s. R3 danger, actor distance2, clearance .25, speed2: .625+.10=.725s; within1.2s if free, with .6s lock impossible1.325s; choose guard/interrupt/retreat. No teleport, immunity or fake actions. .5s target hold, >15% gain except urgent invalid/taunt. Reserve actual eligible interrupt by earliest ETA in admitted group≤6; share committed points/ETA, second only if needed. Heal only actual paid skill/items, no automatic revival. Existing atomic return until separately proved. Solo can self-guard; no mandatory tank; support only actual capabilities. Build counters: burst after guard, sustained E for pressure, AoE for packs, mobility for area, guard/taunt for protection, interrupt/CC for break, ranged keep distance, healer/cleanse if learned, summon if FD07 authority. Kiếm Tu F01 stun on actual legal root, F06 interrupt, F03 mobility, F05 self guard/local taunt, F08 independent path no double credit. Other schools separate ongoing owner reviews, no fabricated abilities, all-school counterplay not yet empirically proved. .25s minimum ordinary interval CF02, no +200% cap, not economy clock. One scheduler.

## MB08 — quantitative comparator (no battle simulation)
Recalculate neutral k2 FD03 using **rounded** monster and actor HP/ATK/DEF snapshots from PVE10 evidence (no fresh gear extraction). 590 rows: 470 primary (94×5), 75 legacy regional and 45 named alternative; 12 actor snapshots (matched/lag1/R1.1 Body × naked/Q1+0/Q3+10/Q6+25), 7080 executed finite arithmetic profiles, 0 invalid. Formula out=A×2A/(2A+D_enemy), in=A_enemy×2A_enemy/(2A_enemy+D_actor), kill/die=ceil(HP/out or in), continuous race ratio=(HP_enemy/out)/(HP_actor/in). Neutral no elements, crit, DR, pen, skills, costs, movement, heal, party, time. Positive ratio<1 means raw neutral equal-hit race only, not win probability/TTK seconds. 470 row scopes: {"CANDIDATE legacy separate":30,"HOLD candidate":110,"SOURCE-R24":160,"SOURCE-leader":125,"SOURCE-ranked formula":45}. Q1+0 reference, Q3+10 specialization, Q6+25 optional, no new admission/stat/reward rates. Compare actual loot/usable gear per member-hour, paid supplies, injury/retreat, survival and counterplay; no universal TTK. R30 inversion static observation, not demonstrated defect. 

| Scope / kind | Difficulty | Kit matched Body | N | median hits kill | median hits die | median ratio | ratio<1 |
|---|---:|---|---:|---:|---:|---:|---:|
| CANDIDATE legacy separate/species | 1 | Q1+0 | 6 | 11 | 16.5 | 0.81009 | 3 |
| CANDIDATE legacy separate/species | 1 | Q3+10 | 6 | 9 | 22 | 0.48946 | 5 |
| CANDIDATE legacy separate/species | 1 | Q6+25 | 6 | 6 | 41.5 | 0.15449 | 6 |
| CANDIDATE legacy separate/species | 5 | Q1+0 | 6 | 18.5 | 12.5 | 1.8389 | 2 |
| CANDIDATE legacy separate/species | 5 | Q3+10 | 6 | 15.5 | 16.5 | 1.1287 | 3 |
| CANDIDATE legacy separate/species | 5 | Q6+25 | 6 | 10 | 30 | 0.35893 | 5 |
| HOLD candidate/species | 1 | Q1+0 | 22 | 12 | 13 | 0.86476 | 14 |
| HOLD candidate/species | 1 | Q3+10 | 22 | 10.5 | 16.5 | 0.56779 | 22 |
| HOLD candidate/species | 1 | Q6+25 | 22 | 7 | 28 | 0.20651 | 22 |
| HOLD candidate/species | 5 | Q1+0 | 22 | 20 | 10 | 1.9379 | 1 |
| HOLD candidate/species | 5 | Q3+10 | 22 | 17 | 12.5 | 1.2847 | 7 |
| HOLD candidate/species | 5 | Q6+25 | 22 | 11 | 20.5 | 0.4705 | 22 |
| SOURCE-R24/species | 1 | Q1+0 | 32 | 9 | 15 | 0.49132 | 32 |
| SOURCE-R24/species | 1 | Q3+10 | 32 | 8 | 20 | 0.29976 | 32 |
| SOURCE-R24/species | 1 | Q6+25 | 32 | 5 | 34.5 | 0.10495 | 32 |
| SOURCE-R24/species | 5 | Q1+0 | 32 | 14.5 | 12 | 1.159 | 12 |
| SOURCE-R24/species | 5 | Q3+10 | 32 | 12.5 | 15 | 0.69736 | 26 |
| SOURCE-R24/species | 5 | Q6+25 | 32 | 8 | 25.5 | 0.24346 | 32 |
| SOURCE-leader/leader | 1 | Q1+0 | 25 | 32 | 12 | 2.4884 | 0 |
| SOURCE-leader/leader | 1 | Q3+10 | 25 | 27 | 16 | 1.6257 | 2 |
| SOURCE-leader/leader | 1 | Q6+25 | 25 | 17 | 27 | 0.59366 | 25 |
| SOURCE-leader/leader | 5 | Q1+0 | 25 | 54 | 9 | 5.6385 | 0 |
| SOURCE-leader/leader | 5 | Q3+10 | 25 | 46 | 12 | 3.672 | 0 |
| SOURCE-leader/leader | 5 | Q6+25 | 25 | 29 | 20 | 1.3535 | 9 |
| SOURCE-ranked formula/boss | 1 | Q1+0 | 9 | 20 | 12 | 1.6951 | 1 |
| SOURCE-ranked formula/boss | 1 | Q3+10 | 9 | 17 | 15 | 1.0997 | 4 |
| SOURCE-ranked formula/boss | 1 | Q6+25 | 9 | 11 | 26 | 0.39602 | 9 |
| SOURCE-ranked formula/boss | 5 | Q1+0 | 9 | 84 | 5 | 16.469 | 0 |
| SOURCE-ranked formula/boss | 5 | Q3+10 | 9 | 70 | 6 | 11.069 | 0 |
| SOURCE-ranked formula/boss | 5 | Q6+25 | 9 | 43 | 10 | 4.0775 | 0 |
| SOURCE-legacy formula/legacy-route | 1 | Q1+0 | 15 | 7 | 21 | 0.30178 | 12 |
| SOURCE-legacy formula/legacy-route | 1 | Q3+10 | 15 | 6 | 29 | 0.18659 | 13 |
| SOURCE-legacy formula/legacy-route | 1 | Q6+25 | 15 | 4 | 56 | 0.06187 | 15 |
| SOURCE-legacy formula/legacy-route | 5 | Q1+0 | 15 | 26 | 9 | 3.0576 | 0 |
| SOURCE-legacy formula/legacy-route | 5 | Q3+10 | 15 | 21 | 12 | 1.9374 | 3 |
| SOURCE-legacy formula/legacy-route | 5 | Q6+25 | 15 | 13 | 20 | 0.66802 | 9 |
| CANDIDATE/boss-candidate | 1 | Q1+0 | 9 | 71 | 11 | 6.3078 | 0 |
| CANDIDATE/boss-candidate | 1 | Q3+10 | 9 | 60 | 15 | 4.0931 | 0 |
| CANDIDATE/boss-candidate | 1 | Q6+25 | 9 | 38 | 25 | 1.4734 | 2 |
| CANDIDATE/boss-candidate | 5 | Q1+0 | 9 | 120 | 9 | 14.17 | 0 |
| CANDIDATE/boss-candidate | 5 | Q3+10 | 9 | 101 | 11 | 9.2417 | 0 |
| CANDIDATE/boss-candidate | 5 | Q6+25 | 9 | 63 | 18 | 3.3485 | 0 |

### Adversarial review & remaining gates
After separate approval: actual source-compatible R1 pilot normal/elite/leader/named; expand R11/R21/R30 where eligible; 1/3/6/30 by correct route; 30/40 max workload, Web1280x720 p95 decision/frame against pinned baseline (not FPS estimate). Test actual geometry >3, moving, blocked LOS, out of range, dead/respawn gen, counter windows, party reservation, shield/DoT/regen, heal cap, phase skip, cancellation before/after commit, retreat/reload/one reward, no additional population, skill ID compatibility. 22 species without direct route, 12 missing signature fields, existing AoE cap, actual movement/phase/Save consumers, typed resistance and all-school kits/learned state still HOLD; no broad QA or engine run this design turn. No change to existing spawn, reward, EXP, economy, equipment +25, ID, Save or runtime. Actual art/VFX remains separate.

### MB-D01–08 decision ballot OPEN
D01 B preserve exact94 roster & per-ID R1 design (A old kit/C expand roster outside E03 scope); D02 B local ecology (A passive/C global simulation); D03 B 23 finite unique elite traits (A speed buff/C random affix); D04 B 25/9 differentiated mechanics (A scalar/C manual mandatory); D05 B typed CC and finite break (A blanket immunity/C unrestricted stun); D06 B bounded utility + party coordination (A fixed basic/C deep planner); D07 B preserve source stat reference, balance after actual skills (A arbitrary rebalance/C mandatory max gear); D08 B review individual cards then R1 compatible design pilot (A implement now/C reopen all LOCKs). All recommendations, not votes. Owner needs separate scope for implementation; no MB09/10 permission.

## Appendix — all 94 profile source/HOLD stat rows
HP/ATK/DEF in D1–D5 from rounded PVE10 reference; compare D1 Q1+0 and D5 Q3+10 matched Body (hits kill/die/continuous ratio). Source calculation not live battle. Candidate/HOLD is not active. 

| Exact ID | Scope | D1 | D2 | D3 | D4 | D5 | D1 Q1+0 | D5 Q3+10 |
|---|---|---|---|---|---|---|---|---|
| truc_thu | CANDIDATE legacy separate | 133/15.64/10.45 | 148.96/16.578/10.973 | 167.58/17.517/11.495 | 188.86/18.455/12.122 | 212.8/19.55/12.749 | 6/28/0.19879 | 8/28/0.2744 |
| thanh_lang | CANDIDATE legacy separate | 171/20.24/13.68 | 191.52/21.454/14.364 | 215.46/22.669/15.048 | 242.82/23.883/15.869 | 273.6/25.3/16.69 | 8/19/0.38404 | 11/19/0.53193 |
| hac_lang | CANDIDATE legacy separate | 190/23/16.15 | 212.8/24.38/16.957 | 239.4/25.76/17.765 | 269.8/27.14/18.734 | 304/28.75/19.703 | 9/16/0.52491 | 12/16/0.7285 |
| nham_giap_thu | CANDIDATE legacy separate | 333.45/22.77/31.35 | 373.46/24.136/32.917 | 420.15/25.502/34.485 | 473.5/26.869/36.366 | 533.52/28.462/38.247 | 18/17/1.0953 | 25/17/1.529 |
| u_hon | HOLD candidate | 110.06/28.622/8.7079 | 123.26/30.339/9.1433 | 138.67/32.057/9.5787 | 156.28/33.774/10.101 | 176.09/35.778/10.624 | 5/13/0.32544 | 6/13/0.45772 |
| huyet_lang_dau_dan | CANDIDATE legacy separate | 299.33/30.867/18.847 | 335.25/32.719/19.789 | 377.16/34.571/20.732 | 425.05/36.423/21.862 | 478.93/38.584/22.993 | 13/12/1.1185 | 19/12/1.5827 |
| hac_lang_vuong | CANDIDATE legacy separate | 633.25/39.862/25.991 | 709.24/42.253/27.29 | 797.9/44.645/28.59 | 899.22/47.037/30.149 | 1013.2/49.827/31.709 | 28/10/2.9698 | 39/9/4.3212 |
| thiet_boi_hung | SOURCE-R24 | 450.66/23.681/56.822 | 504.74/25.102/59.663 | 567.83/26.522/62.504 | 639.93/27.943/65.913 | 721.05/29.601/69.323 | 16/31/0.48709 | 21/31/0.67854 |
| bich_thuy_xa | SOURCE-R24 | 357.42/48.459/27.005 | 400.31/51.366/28.355 | 450.35/54.274/29.706 | 507.54/57.181/31.326 | 571.87/60.573/32.946 | 8/15/0.51158 | 11/15/0.75689 |
| xich_diem_bao | SOURCE-R24 | 309.3/83.97/30.523 | 346.42/89.008/32.049 | 389.72/94.046/33.575 | 439.21/99.084/35.407 | 494.88/104.96/37.238 | 5/12/0.36183 | 7/12/0.51384 |
| han_suong_ho | HOLD candidate | 1307/134.84/113 | 1463.9/142.93/118.65 | 1646.9/151.02/124.3 | 1856/159.11/131.08 | 2091.3/168.55/137.86 | 12/14/0.88362 | 18/14/1.2944 |
| bich_nhan_toan_nghe | SOURCE-R24 | 1314.1/141.55/122.5 | 1471.8/150.04/128.62 | 1655.7/158.53/134.75 | 1866/167.03/142.1 | 2102.5/176.94/149.45 | 12/14/0.80106 | 17/14/1.2017 |
| ho_yeu_mi_su | HOLD candidate | 2759.1/242.16/209.57 | 3090.2/256.69/220.05 | 3476.5/271.22/230.53 | 3917.9/285.75/243.1 | 4414.5/302.7/255.68 | 16/13/1.2259 | 22/13/1.8126 |
| dang_hon_quy | HOLD candidate | 1242.2/274.79/99.885 | 1391.3/291.27/104.88 | 1565.2/307.76/109.87 | 1763.9/324.25/115.87 | 1987.5/343.48/121.86 | 7/11/0.58371 | 9/11/0.84961 |
| bach_ho_tran_vuc | SOURCE-R24 | 2085.1/109.57/262.91 | 2335.4/116.14/276.05 | 2627.3/122.72/289.2 | 2960.9/129.29/304.97 | 3336.2/136.96/320.75 | 16/31/0.49555 | 22/31/0.69704 |
| cot_giap_ma_tuong | SOURCE-R24 | 3473.4/374.14/323.79 | 3890.2/396.59/339.98 | 4376.5/419.04/356.17 | 4932.2/441.49/375.6 | 5557.4/467.68/395.02 | 12/15/0.79065 | 16/14/1.1768 |
| phu_van_thach_linh | HOLD candidate | 4552.5/399.57/345.8 | 5098.8/423.54/363.09 | 5736.1/447.52/380.37 | 6464.5/471.49/401.12 | 7284/499.46/421.87 | 16/13/1.2259 | 22/13/1.8126 |
| anh_duc_ma_sat | SOURCE-R24 | 3893.8/374.31/308.11 | 4361/396.77/323.51 | 4906.2/419.23/338.92 | 5529.2/441.68/357.4 | 6230/467.89/375.89 | 9/23/0.3695 | 12/22/0.51626 |
| vo_dau_quy_tuong | SOURCE-R24 | 2538.1/627.79/219.65 | 2842.7/665.46/230.63 | 3198.1/703.13/241.61 | 3604.2/740.8/254.79 | 4061/784.74/267.97 | 5/12/0.42731 | 7/12/0.60202 |
| han_duc_yeu_nga | HOLD candidate | 8438.5/1210.1/789.84 | 9451.2/1282.7/829.33 | 10633/1355.3/868.83 | 11983/1427.9/916.22 | 13502/1512.6/963.61 | 10/12/0.8578 | 14/11/1.275 |
| hac_lan_ngu_yeu | SOURCE-R24 | 8401.8/905.01/783.22 | 9410/959.31/822.38 | 10586/1013.6/861.54 | 11931/1067.9/908.53 | 13443/1131.3/955.53 | 11/15/0.74786 | 16/15/1.0773 |
| kim_vu_ung | SOURCE-R24 | 13863/1493.3/1292.3 | 15527/1582.9/1356.9 | 17467/1672.5/1421.5 | 19685/1762.1/1499.1 | 22181/1866.6/1576.6 | 11/15/0.74786 | 16/15/1.0773 |
| hac_lien_ma_nu | HOLD candidate | 15648/3461.4/1258.2 | 17525/3669.1/1321.1 | 19716/3876.8/1384 | 22220/4084.5/1459.5 | 25036/4326.8/1535 | 7/11/0.59131 | 9/10/0.86724 |
| da_du_quy | HOLD candidate | 27039/2548.4/2284.7 | 30283/2701.3/2399 | 34069/2854.2/2513.2 | 38395/3007.1/2650.3 | 43262/3185.5/2787.4 | 12/16/0.73239 | 17/16/1.0893 |
| bach_cot_cuu_anh | SOURCE-R24 | 31363/1648/3954.4 | 35126/1746.9/4152.2 | 39517/1845.8/4349.9 | 44535/1944.7/4587.1 | 50180/2060/4824.4 | 16/29/0.55302 | 24/28/0.82919 |
| u_minh_mieu | SOURCE-R24 | 40851/2146.6/5150.8 | 45753/2275.4/5408.3 | 51472/2404.2/5665.8 | 58008/2533/5974.9 | 65361/2683.3/6283.9 | 16/31/0.48709 | 21/31/0.67854 |
| huyen_vu_tran_hai | HOLD candidate | 55676/4886.6/4229 | 62357/5179.8/4440.5 | 70152/5473/4651.9 | 79060/5766.2/4905.7 | 89082/6108.3/5159.4 | 16/13/1.2259 | 22/13/1.8126 |
| liet_hoa_su | SOURCE-R24 | 28037/7611.6/2766.8 | 31402/8068.3/2905.2 | 35327/8525/3043.5 | 39813/8981.7/3209.5 | 44860/9514.6/3375.5 | 5/12/0.36183 | 7/12/0.51384 |
| bang_phach_loc | HOLD candidate | 77550/7407.6/5210.3 | 86856/7852.1/5470.8 | 97713/8296.5/5731.3 | 110120/8741/6044 | 124080/9259.5/6356.6 | 13/14/0.9124 | 18/14/1.3337 |
| hac_vu_yeu_tuong | SOURCE-R24 | 95263/11959/8075.8 | 106690/12677/8479.6 | 120030/13394/8883.4 | 135270/14112/9367.9 | 152420/14949/9852.5 | 9/15/0.57462 | 13/15/0.85203 |
| bach_cot_yeu_nhan | SOURCE-R24 | 71950/19533/7100.3 | 80584/20705/7455.3 | 90656/21877/7810.3 | 102170/23049/8236.3 | 115120/24416/8662.3 | 5/13/0.35152 | 6/12/0.4911 |
| hac_giac_yeu_vien | SOURCE-R24 | 351010/18445/44258 | 393130/19551/46471 | 442280/20658/48684 | 498440/21765/51339 | 561620/23056/53995 | 16/30/0.52881 | 23/29/0.77212 |
| quy_hoa_phap_su | SOURCE-R24 | 131440/32510/11374 | 147210/34460/11943 | 165610/36411/12512 | 186640/38361/13194 | 210300/40637/13877 | 5/12/0.41489 | 7/12/0.57493 |
| dia_nguc_ma_soai | SOURCE-R24 | 201760/54774/19910 | 225970/58061/20906 | 254220/61347/21901 | 286500/64634/23096 | 322810/68468/24291 | 5/13/0.3567 | 6/12/0.50246 |
| hac_phong_cung_ky | HOLD candidate | 560880/65022/42128 | 628190/68923/44235 | 706710/72824/46341 | 796460/76726/48869 | 897420/81277/51397 | 12/12/1.0651 | 18/11/1.5707 |
| bich_lan_yeu_co | HOLD candidate | 1123500/98608/85338 | 1258300/104520/89605 | 1415600/110440/93872 | 1595400/116360/98992 | 1797600/123260/104110 | 16/13/1.2259 | 22/13/1.8126 |
| am_ha_quy_tuong | HOLD candidate | 505820/111890/40673 | 566520/118610/42707 | 637340/125320/44740 | 718270/132030/47181 | 809320/139870/49621 | 7/11/0.58371 | 9/11/0.84961 |
| bang_phach_giao | SOURCE-R24 | 654200/76462/47122 | 732700/81049/49478 | 824290/85637/51834 | 928960/90225/54662 | 1046700/95577/57489 | 9/16/0.56506 | 13/16/0.80394 |
| huyen_uyen_ma_quan | SOURCE-R24 | 1414400/152350/131850 | 1584100/161490/138440 | 1782100/170630/145030 | 2008400/179770/152940 | 2263000/190440/160850 | 12/15/0.79065 | 16/14/1.1768 |
| bat_tu_huyet_ma | SOURCE-R24 | 1366800/152420/149490 | 1530900/161560/156960 | 1722200/170710/164430 | 1940900/179850/173400 | 2187000/190520/182370 | 8/23/0.33101 | 11/22/0.46316 |
| cuu_thien_phuong_hoang | SOURCE-R24 | 4421600/232340/557510 | 4952200/246280/585380 | 5571200/260220/613260 | 6278700/274170/646710 | 7074600/290430/680160 | 16/30/0.53695 | 23/29/0.79109 |
| huyet_nguyet_quy_vuong | SOURCE-R24 | 3074700/760510/266080 | 3443700/806140/279380 | 3874100/851770/292690 | 4366100/897400/308650 | 4919500/950630/324620 | 5/12/0.4455 | 7/11/0.64284 |
| van_kiem_co_ve | HOLD candidate | 8327400/730890/632530 | 9326700/774740/664150 | 10493000/818590/695780 | 11825000/862440/733730 | 13324000/913610/771680 | 16/13/1.2259 | 22/13/1.8126 |
| hac_nhat_ma_vuong | HOLD candidate | 6371700/1409500/512350 | 7136300/1494100/537960 | 8028400/1578600/563580 | 9047800/1663200/594320 | 10195000/1761900/625060 | 7/11/0.59131 | 9/10/0.86724 |
| cuu_u_thi_hoang | HOLD candidate | 11826000/1037700/780820 | 13245000/1100000/819870 | 14900000/1162200/858910 | 16792000/1224500/905760 | 18921000/1297100/952610 | 12/16/0.75326 | 17/16/1.1178 |
| hu_khong_thien_chu | SOURCE-R24 | 8400300/867340/782290 | 9408300/919380/821400 | 10584000/971420/860520 | 11928000/1023500/907450 | 13440000/1084200/954390 | 9/21/0.39346 | 12/20/0.58822 |
| hu_khong_linh_mieu | SOURCE-R24 | 11933000/1498000/923190 | 13365000/1587900/969350 | 15035000/1677800/1015500 | 16945000/1767600/1070900 | 19092000/1872500/1126300 | 9/16/0.51837 | 12/16/0.73132 |
| thai_duong_kim_o | HOLD candidate | 17171000/2153200/1488100 | 19231000/2282400/1562500 | 21635000/2411600/1636900 | 24382000/2540800/1726200 | 27473000/2691500/1815500 | 11/13/0.87172 | 16/12/1.3057 |
| hon_don_hung_thu | SOURCE-R24 | 29397000/3166500/2740400 | 32925000/3356500/2877400 | 37040000/3546500/3014400 | 41744000/3736500/3178800 | 47035000/3958200/3343300 | 12/14/0.80106 | 17/14/1.2017 |
| van_cot_huyet_ho | HOLD candidate | 29481000/6521500/2370600 | 33019000/6912800/2489100 | 37146000/7304100/2607600 | 41863000/7695400/2749900 | 47170000/8151900/2892100 | 7/11/0.59882 | 9/10/0.88486 |
| cuu_u_yeu_ton | SOURCE-R24 | 41665000/4869700/2713800 | 46664000/5161900/2849500 | 52497000/5454000/2985200 | 59164000/5746200/3148000 | 66663000/6087100/3310800 | 9/15/0.59343 | 13/15/0.878 |
| hu_khong_yeu_lien | SOURCE-R24 | 35444000/8766900/3067300 | 39698000/9293000/3220700 | 44660000/9819000/3374000 | 50331000/10345000/3558100 | 56711000/10959000/3742100 | 5/12/0.43344 | 7/12/0.61561 |
| cuu_u_huyet_hat | SOURCE-R24 | 57248000/6845400/4610000 | 64118000/7256200/4840500 | 72133000/7666900/5071000 | 81292000/8077600/5347600 | 91597000/8556800/5624200 | 9/17/0.48236 | 12/17/0.69767 |
| diet_gioi_ma_su | SOURCE-R24 | 94938000/12872000/8692100 | 106330000/13644000/9126700 | 119620000/14416000/9561300 | 134810000/15188000/10083000 | 151900000/16089000/10604000 | 8/15/0.52509 | 12/15/0.77251 |
| thai_co_co_hoang | HOLD candidate | 157730000/17024000/9257200 | 176650000/18045000/9720100 | 198740000/19067000/10183000 | 223970000/20088000/10738000 | 252360000/21280000/11294000 | 13/12/1.1262 | 18/11/1.6829 |
| hon_nguyen_lan_thu | SOURCE-R24 | 203440000/10690000/25651000 | 227850000/11331000/26933000 | 256330000/11973000/28216000 | 288880000/12614000/29755000 | 325500000/13363000/31294000 | 16/31/0.48709 | 21/31/0.67854 |
| hon_don_co_thu | HOLD candidate | 142350000/28689000/10038000 | 159430000/30411000/10539000 | 179360000/32132000/11041000 | 202140000/33853000/11644000 | 227760000/35862000/12246000 | 7/10/0.69864 | 10/10/1.0169 |
| vo_tuong_yeu_long | SOURCE-R24 | 139620000/37906000/13779000 | 156380000/40180000/14468000 | 175930000/42454000/15157000 | 198270000/44729000/15983000 | 223400000/47382000/16810000 | 5/12/0.36183 | 7/12/0.51384 |
| hon_don_yeu_thanh | HOLD candidate | 457490000/40153000/34750000 | 512390000/42562000/36487000 | 576440000/44972000/38225000 | 649630000/47381000/40310000 | 731980000/50192000/42395000 | 16/13/1.2259 | 22/13/1.8126 |
| hon_nguyen_ma_than | HOLD candidate | 228040000/45959000/16080000 | 255400000/48716000/16884000 | 287330000/51474000/17688000 | 323810000/54231000/18652000 | 364860000/57448000/19617000 | 7/10/0.68947 | 10/10/0.99589 |
| hunt_r02/c10/leader/thiet_boi_hung | SOURCE-leader | 1577.3/27.233/68.186 | 1766.6/28.867/71.596 | 1987.4/30.501/75.005 | 2239.8/32.135/79.096 | 2523.7/34.041/83.187 | 57/26/2.2389 | 79/26/3.1278 |
| hunt_r03/c10/leader/xich_diem_bao | SOURCE-leader | 1082.5/96.565/36.628 | 1212.5/102.36/38.459 | 1364/108.15/40.29 | 1537.2/113.95/42.488 | 1732.1/120.71/44.686 | 16/10/1.5604 | 22/10/2.2201 |
| hunt_r04/c10/leader/han_suong_ho | SOURCE-leader | 3388.6/140.97/123.27 | 3795.2/149.42/129.44 | 4269.6/157.88/135.6 | 4811.8/166.34/143 | 5421.8/176.21/150.39 | 32/13/2.4884 | 46/13/3.6497 |
| hunt_r05/c10/leader/ho_yeu_mi_su | SOURCE-leader | 7153.2/253.17/228.63 | 8011.6/268.36/240.06 | 9013/283.55/251.49 | 10158/298.74/265.21 | 11445/316.46/278.92 | 41/12/3.4561 | 59/12/5.1169 |
| hunt_r06/c10/leader/phu_van_thach_linh | SOURCE-leader | 11803/417.73/377.23 | 13219/442.79/396.09 | 14871/467.86/414.95 | 16760/492.92/437.59 | 18884/522.16/460.22 | 41/12/3.4561 | 59/12/5.1169 |
| hunt_r07/c10/leader/anh_duc_ma_sat | SOURCE-leader | 13628/430.46/369.73 | 15264/456.28/388.21 | 17172/482.11/406.7 | 19352/507.94/428.88 | 21805/538.07/451.07 | 30/19/1.6324 | 42/19/2.286 |
| hunt_r08/c10/leader/han_duc_yeu_nga | SOURCE-leader | 21878/1265.1/861.64 | 24503/1341/904.73 | 27566/1416.9/947.81 | 31066/1492.8/999.51 | 35004/1581.4/1051.2 | 26/11/2.4081 | 37/11/3.5835 |
| hunt_r09/c10/leader/kim_vu_ung | SOURCE-leader | 48520/1717.3/1550.8 | 54343/1820.3/1628.3 | 61136/1923.3/1705.8 | 68899/2026.4/1798.9 | 77633/2146.6/1891.9 | 40/13/3.3127 | 57/12/4.7842 |
| hunt_r10/c10/leader/hac_lien_ma_nu | SOURCE-leader | 40568/3618.7/1372.6 | 45436/3835.9/1441.2 | 51116/4053/1509.9 | 57607/4270.1/1592.2 | 64909/4523.4/1674.6 | 16/10/1.6465 | 23/10/2.417 |
| hunt_r12/c10/leader/bang_phach_loc | SOURCE-leader | 201060/7744.3/5684 | 225180/8209/5968.2 | 253330/8673.7/6252.4 | 285500/9138.3/6593.4 | 321690/9680.4/6934.4 | 33/13/2.5619 | 47/13/3.749 |
| hunt_r13/c10/leader/hac_vu_yeu_tuong | SOURCE-leader | 333420/13753/9691 | 373430/14578/10176 | 420110/15403/10660 | 473460/16228/11242 | 533470/17191/11823 | 32/13/2.523 | 45/12/3.75 |
| hunt_r14/c10/leader/bach_cot_yeu_nhan | SOURCE-leader | 251820/22463/8520.3 | 282040/23811/8946.4 | 317300/25159/9372.4 | 357590/26506/9883.6 | 402920/28079/10395 | 16/11/1.516 | 22/11/2.1219 |
| hunt_r16/c10/leader/hac_phong_cung_ky | SOURCE-leader | 1454100/67977/45958 | 1628600/72056/48256 | 1832200/76135/50554 | 2064900/80213/53311 | 2326600/84972/56069 | 32/11/2.9896 | 46/11/4.4142 |
| hunt_r17/c10/leader/bich_lan_yeu_co | SOURCE-leader | 2912800/103090/93096 | 3262300/109280/97751 | 3670100/115460/102410 | 4136100/121650/107990 | 4660400/128860/113580 | 41/12/3.4561 | 59/12/5.1169 |
| hunt_r18/c10/leader/huyen_uyen_ma_quan | SOURCE-leader | 4950300/175200/158220 | 5544300/185710/166130 | 6237300/196230/174040 | 7029400/206740/183530 | 7920400/219000/193020 | 42/12/3.5029 | 60/12/5.228 |
| hunt_r19/c10/leader/bat_tu_huyet_ma | SOURCE-leader | 4784000/175280/179380 | 5358100/185800/188350 | 6027800/196320/197320 | 6793200/206830/208080 | 7654400/219100/218850 | 27/19/1.4708 | 38/19/2.063 |
| hunt_r21/c10/leader/van_kiem_co_ve | SOURCE-leader | 21590000/764110/690030 | 24180000/809950/724530 | 27203000/855800/759030 | 30657000/901650/800430 | 34543000/955130/841830 | 41/12/3.4561 | 59/12/5.1169 |
| hunt_r22/c10/leader/hac_nhat_ma_vuong | SOURCE-leader | 16519000/1473500/558920 | 18502000/1562000/586870 | 20814000/1650400/614820 | 23457000/1738800/648350 | 26431000/1841900/681890 | 16/10/1.6465 | 23/10/2.417 |
| hunt_r23/c10/leader/thai_duong_kim_o | SOURCE-leader | 44517000/2251100/1623400 | 49859000/2386200/1704600 | 56091000/2521200/1785700 | 63214000/2656300/1883100 | 71227000/2813900/1980500 | 28/12/2.4486 | 41/11/3.672 |
| hunt_r24/c10/leader/hon_don_hung_thu | SOURCE-leader | 102890000/3641500/3288500 | 115240000/3860000/3452900 | 129640000/4078500/3617300 | 146100000/4297000/3814600 | 164620000/4551900/4011900 | 42/12/3.5492 | 60/12/5.3391 |
| hunt_r25/c10/leader/van_cot_huyet_ho | SOURCE-leader | 76433000/6817900/2586100 | 85605000/7227000/2715400 | 96305000/7636100/2844700 | 108530000/8045200/2999800 | 122290000/8522400/3155000 | 17/10/1.6675 | 23/10/2.4662 |
| hunt_r26/c10/leader/hu_khong_yeu_lien | SOURCE-leader | 124060000/10082000/3680800 | 138940000/10687000/3864800 | 156310000/11292000/4048800 | 176160000/11897000/4269700 | 198490000/12602000/4490500 | 18/10/1.8672 | 25/10/2.6569 |
| hunt_r27/c10/leader/thai_co_co_hoang | SOURCE-leader | 408920000/17798000/10099000 | 457990000/18865000/10604000 | 515240000/19933000/11109000 | 580670000/21001000/11715000 | 654270000/22247000/12321000 | 33/11/3.1525 | 48/11/4.7162 |
| hunt_r28/c10/leader/hon_don_co_thu | SOURCE-leader | 369060000/29993000/10950000 | 413350000/31793000/11498000 | 465010000/33593000/12045000 | 524060000/35392000/12702000 | 590490000/37492000/13359000 | 19/10/1.9447 | 26/10/2.8332 |
| hunt_r29/c10/leader/hon_don_yeu_thanh | SOURCE-leader | 1186100000/41978000/37909000 | 1328400000/44497000/39804000 | 1494500000/47016000/41700000 | 1684200000/49535000/43974000 | 1897700000/52473000/46249000 | 41/12/3.4561 | 59/12/5.1169 |
| tmb.boss.thiet_giap_son_vien | SOURCE-ranked formula | 521.25/24.836/33.309 | 695/30.287/37.851 | 973/35.739/42.393 | 1355.3/42.402/48.071 | 1876.5/49.974/54.884 | 25/17/1.5232 | 90/9/10.337 |
| tmb.boss.xich_viem_lang_vuong | SOURCE-ranked formula | 489.19/33.667/23.558 | 652.25/41.057/26.771 | 913.15/48.448/29.983 | 1271.9/57.48/33.999 | 1761.1/67.745/38.817 | 20/12/1.6951 | 70/7/11.069 |
| tmb.boss.bach_doc_chu_hau | SOURCE-ranked formula | 315.9/35.717/14.996 | 421.2/43.558/17.041 | 589.68/51.398/19.085 | 821.34/60.981/21.642 | 1137.2/71.871/24.709 | 11/12/0.94845 | 38/7/6.0723 |
| tmb.boss.loi_nguc_tien_tuong | SOURCE-ranked formula | 67947/4888.9/2907.8 | 90597/5962/3304.3 | 126840/7035.2/3700.8 | 176660/8346.9/4196.5 | 244610/9837.4/4791.2 | 19/12/1.5369 | 63/7/9.8399 |
| tmb.boss.han_nguyet_ao_hau | SOURCE-ranked formula | 356510/38816/15670 | 475350/47337/17807 | 665490/55858/19944 | 926930/66272/22615 | 1283400/78106/25820 | 12/12/1.0498 | 40/6/6.6013 |
| tmb.boss.u_minh_co_tien | SOURCE-ranked formula | 8407000/538690/349020 | 11209000/656940/396610 | 15693000/775180/444210 | 21858000/919710/503700 | 30265000/1083900/575090 | 24/11/2.2572 | 84/6/14.985 |
| tmb.boss.cuu_tieu_kiep_long | SOURCE-ranked formula | 1244200000/85793000/48809000 | 1659000000/104630000/55465000 | 2322500000/123460000/62120000 | 3235000000/146480000/70440000 | 4479200000/172630000/80424000 | 23/10/2.3768 | 81/6/15.616 |
| tmb.boss.bat_diet_huyet_ma_ton | SOURCE-ranked formula | 1409200000/89523000/60032000 | 1878900000/109170000/68219000 | 2630500000/128830000/76405000 | 3663900000/152840000/86638000 | 5073000000/180140000/98917000 | 28/10/3.0031 | 98/5/19.991 |
| tmb.boss.thai_so_phap_tac_de | SOURCE-ranked formula | 923740000/89523000/37585000 | 1231700000/109170000/42711000 | 1724300000/128830000/47836000 | 2401700000/152840000/54243000 | 3325500000/180140000/61931000 | 16/10/1.7541 | 56/5/11.273 |

**First comprehensive draft complete, mechanics OPEN**: 60 species +23 elite trait records +25 leaders +9 named/38 skill refs; 7080 neutral arithmetic comparisons, no live, skill balance, performance or earned acceptance. No code or Save changes.
