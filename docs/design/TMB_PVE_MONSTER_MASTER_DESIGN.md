# MONSTER MASTER DESIGN — MMD01 R1–R3
14/12/2026 ICT · **OWNER_AUTHORIZED_RESEARCH / 10/60 DEEP CANDIDATES OPEN / IMPLEMENTATION_NOT_GRANTED**

**Continuation (MMD02, 14/12/2026):** [R4–R10 detailed dossier](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) adds 15 OPEN profiles; cumulative 25/60. The MMD01 scope/results below remain historical and unchanged; no gameplay approval.

**Continuation (MMD03 + MIV01, 14/12/2026):** [16 R11–R20 dossiers](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md), cumulative41/60; [individual variation & integer presentation review](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV01.md). All numeric designs OPEN, previous raw data preserved, no runtime activation.

**Continuation (MMD04 + MIV02, 14/12/2026 ICT):** [19 Thần giới dossiers](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) completes 60/60 first-pass species profiles. [MIV02 unified 60-species variation, curated affinity, source/location atlas and balance](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md). All proposed numeric mechanics OPEN; preserve raw historical evidence, fixed source/LOCKs and no runtime approval. 25 local leader and9 named deep reviews separate.

Owner: “làm sâu từng quái. đưa ra các thông số quái cần có. nhìn chung là toàn diện. tham khảo các thông tin quái tu tiên khắp nơi. sơn hải kinh hay j j. các thuộc tính, chỉ số ,... kháng ,.... cấp quái mỗi địa điểm ,....”
Read pin `2605401f509ffa89a78a7d1e54d3cbc9961f095e`. [PVE-X R1](TMB_PVE_X_MONSTER_BOSS_REFOUNDATION.md), [CF02](TMB_COMBAT_FOUNDATION_DESIGN_CF02.md), [reset authority](../decisions/README.md#combat-decision-reset--owner-2026-12-12). Preserve E03=A, exact 60 species/25 local leader/9 named IDs, all effective non-combat LOCKs, Save v5, one world/scheduler/Warehouse/receipt, current Q order, source/drop/economy/EXP/Core/+25/admission/population/art/VFX. No new numeric approval, runtime/data/Save/CI/asset/source activation or main merge. 50 species not deeply reviewed yet. 30 maps/600 historical logical camps indexed, not new approved physical topology. All proposed cards OPEN; prior combat votes historical.
Source blobs:
- docs/design/D16_MONSTER_ANCHOR_COMBAT_CANDIDATE.json 917114e1b31a162b157feb249e3e5c1c4465fbe2
- docs/design/D16_MONSTER_WORLD_CAMPS_CANDIDATE.json 22b66b1f577d9424eaf0271404a2f859810b7e11
- godot/src/simulation/combat/hunting_map_v2.gd 8207e7a970f815c322415cc6e08e50bb54439e8d
- godot/src/simulation/combat/monster_catalogue_v2.gd 63ae94b258b8f152a96a60c6d276121d7574a2b9
- godot/src/simulation/combat/pve_per_kill_reward_v1.gd f70f8d8d25a8e3486a0284a122e865a6d5528a0c
- docs/design/TMB_PVE10_POWER_BALANCE_EVIDENCE.json b5f690fad725e2eafe3413fdd299b69e223862c4
- godot/data/combat/r24_local_leaders.json 95a2752ef71e4da4f1ff03d4bc1a587e525cafec
- docs/design/TMB_PVE_X_MONSTER_BOSS_REFOUNDATION.md ce246d1cc6e0b925082e20325a8ba7ae1fb91c99

## 1. Mythology, ecology and provenance
[Shan Hai Jing Nam Sơn Kinh](https://www.chinese-classics.org/read/mythology/ancient/shan-hai-jing/shan-hai-jing-001) and [original text](https://zh.wikisource.org/zh-hant/%E5%B1%B1%E6%B5%B7%E7%B6%93/%E5%8D%97%E5%B1%B1%E7%B6%93): Cửu Vĩ Hồ Thanh Khâu, Bạch Viên Đường Đình, Toàn Quy bird head/snake tail, Hổ Giao water, Phượng Hoàng Đan Huyệt auspicious. [Tây Sơn Kinh](https://zh.wikisource.org/zh-hant/%E8%A5%BF%E5%B1%B1%E7%B6%93) and [Hải Nội Bắc Kinh](https://www.shidianguji.com/book/LSDZ1011/chapter/1m6e2kw51j77a): Cùng Kỳ has ox/hedgehog-hair vs winged tiger variants; distinguish versions. Not every sacred beast hostile. Later fox species can borrow motif without automatic nine tails, Hắc Phong Cùng Kỳ version choice open, Cửu Thiên Phượng Hoàng lore must respect auspicious motif. [Bamboo rats](https://animaldiversity.org/accounts/Rhizomyinae/), [wolves](https://www.nps.gov/articles/life-of-a-wolf.htm), [bear](https://animaldiversity.org/accounts/Ursus_thibetanus/), [leopard](https://www.animaldiversity.org/accounts/Panthera_pardus/): animal motion/ecology. Tây Du Ký/chí quái/cultivation traditions research further exact passages, not invented text attribution. Labels EXACT text / motif / zoology / original. Levels/elements/skills/stats are game design, not ancient text facts.

## 2. Mandatory comprehensive card schema
1. Exact ID/name/Chinese gloss, lineage/race/subrace, rank, realm/floor, source/provenance; huyết mạch lore only, no new power system. 2. Morphology/size/collision/movement/animation/VFX/warnings. 3. Actual spawn location map/zone/camp/slot, realm/floor, population/difficulty/admission/route provenance; proposed display Lv=10×(R−1)+floor, never a new gate or scaling. 4. Ecology, food, social group, habitat, territory, aggression, targeting, patrol/aggro/leash/assist/CD/retreat/respawn; no new weather/day-night simulation. 5. Canonical 16 stats (HP, ATK, DEF +13 below). 6. Ten elemental resists, matchup and separate DR/shield. 7. Typed status susceptibility (12 named below) plus explicit immunity (all false for these ten proposed). 8. Basic and signature exact refs, timing/geometry, hit/miss, ratio, status p/duration, CD, recovery, once/life trait/phase, no global AoE3. 9. Exact loot/reward route, qty/chance, EXP/gear/economy receipt/consumer; no invented rewards. 10. Source status, actual counterplay, consumer and QA gates. SOURCE declared not earned/runtime acceptance. CANDIDATE and HOLD not active. No independent dodge/accuracy/mana/stamina/second cultivation system invented.
Proposed typed resistance: effective admission clamp(p0+attacker effect_hit−generic effect_resistance−typed bonus,0,1), explicit immunity first; no repeated generic reduction or extra duration penalty. Elemental resistance is not CC resistance. CF02 k2 neutral, five-element cycle Kim>Mộc>Thổ>Thủy>Hỏa>Kim factors1.25/.8/1; Lôi/Phong/Băng/Dương/Âm neutral absent approved special rules. Use actual skill element. Mark source-specific, shred shared, pen private, shield capacity distinct from DR, DoT no child recursion, HP loss actual, no revive, life/phase latch review before runtime. New typed fields require consumer proof; not activated. Distances in design cells, not measured Blender/world meters.

## 3. Current source atlas and level policy
Legacy finite uses map realm/floor for every spawned mob, applies species×tier×G then LEVELS exactly once. R24 finite uses each anchor's realm/floor and authored D rows, NOT map level or legacy difficulty factor. R30 intentional R29 normal fallback. Local leader and named Boss own source realm/floor. Continuous HP0 Thanh Trúc Lâm separate: slot-level floor not re-extracted, do not conflate with finite source. Current 20 camps/30 hunters/40 mobs/200 slots (R6 300 exception), respawn30 combat-sim seconds after receipt unchanged. No new camp spawn activation.

| Legacy finite map | All mobs level | Normal weights before replacement | Elite | Boss |
|---|---|---|---|---|
| Thanh Trúc Lâm thanh_truc_lam | R1.1 (Lv1) | Trúc Thử 65%, Thanh Lang 30%, Hắc Lang 5% | Nham Giáp Thú | Hắc Lang Vương |
| Bạch Thạch Khê bach_thach_khe | R1.3 (Lv3) | Trúc Thử 25%, Thanh Lang 60%, Hắc Lang 15% | Huyết Lang Đầu Đàn | Hắc Lang Vương |
| Hắc Phong Cốc hac_phong_coc | R1.6 (Lv6) | Trúc Thử 10%, Thanh Lang 45%, Hắc Lang 45% | Huyết Lang Đầu Đàn | Hắc Lang Vương |

| D | Legacy HP/ATK/DEF factors | Count | Elite roll/min | Boss roll |
|---|---|---:|---|---|
| D1 Ngoại Vi | 0.75/0.82/0.88 | 3 | 6%/0 | 1% |
| D2 Thâm Nhập | 1/1/1 | 4 | 14%/0 | 3% |
| D3 Hung Địa | 1.4/1.18/1.12 | 5 | 30%/1 | 8% |
| D4 Hiểm Địa | 1.95/1.4/1.27 | 6 | 65%/1 | 16% |
| D5 Tuyệt Địa | 2.7/1.65/1.45 | 7 | 0%/2 | 100% |

D1/D2 legacy boss displaces elites; R24 optional leader replaces actor0 when eligible, no ordinary elite roll. D5 boss100% only eligible source route. G=1.65^(R−1)×1.03^(floor−1), HP/ATK/DEF base190/23/19, species/tier factors. 75 legacy triple recalculations against PVE10 snapshots, 0 mismatches. Source arithmetic not actual combat. 

| Map ID/name | Direct ordinary source levels | Local leader source | E03=A candidate elite anchor levels |
|---|---|---|---|
| hunt_r01 Thanh Trúc Lâm | 3 legacy finite maps above; continuous separate | — | Nham Giáp Thú R1.1 (Lv1); Huyết Lang Đầu Đàn R1.3 (Lv3) |
| hunt_r02 Linh Vụ Sơn | Thiết Bối Hùng R2.1 (Lv11); Bích Thủy Xà R2.9 (Lv19) | Thiết Bối Hùng · Thủ Lĩnh R2.1 (Lv11) | Nham Giáp Thú R1.1 (Lv1); Huyết Lang Đầu Đàn R1.3 (Lv3) |
| hunt_r03 Bích Thủy Đàm | Xích Diễm Báo R3.4 (Lv24) | Xích Diễm Báo · Thủ Lĩnh R3.4 (Lv24) | Hàn Sương Hồ R4.7 (Lv37) |
| hunt_r04 Hắc Thạch Cổ Động | Bích Nhãn Toan Nghê R4.10 (Lv40) | Hàn Sương Hồ · Thủ Lĩnh R4.7 (Lv37) | Hàn Sương Hồ R4.7 (Lv37) |
| hunt_r05 Xích Diễm Cốc | Bạch Hổ Trấn Vực R5.2 (Lv42) | Hồ Yêu Mị Sư · Thủ Lĩnh R5.8 (Lv48) | Hồ Yêu Mị Sư R5.8 (Lv48); Đăng Hồn Quỷ R5.7 (Lv47) |
| hunt_r06 U Minh Hoang Nguyên | Cốt Giáp Ma Tướng R6.9 (Lv59) | Phù Văn Thạch Linh · Thủ Lĩnh R6.8 (Lv58) | Phù Văn Thạch Linh R6.8 (Lv58) |
| hunt_r07 Huyết Linh Uyên | Ảnh Dực Ma Sát R7.2 (Lv62); Vô Đầu Quỷ Tướng R7.3 (Lv63) | Ảnh Dực Ma Sát · Thủ Lĩnh R7.2 (Lv62) | Phù Văn Thạch Linh R6.8 (Lv58) |
| hunt_r08 Hư Phong Vực | Hắc Lân Ngư Yêu R8.5 (Lv75) | Hàn Dực Yêu Nga · Thủ Lĩnh R8.9 (Lv79) | Hàn Dực Yêu Nga R8.9 (Lv79) |
| hunt_r09 Vạn Yêu Thành | Kim Vũ Ưng R9.5 (Lv85) | Kim Vũ Ưng · Thủ Lĩnh R9.5 (Lv85) | Hàn Dực Yêu Nga R8.9 (Lv79) |
| hunt_r10 Thiên Kiếp Hoang Địa | Bạch Cốt Cửu Anh R10.9 (Lv99) | Hắc Liên Ma Nữ · Thủ Lĩnh R10.8 (Lv98) | Hắc Liên Ma Nữ R10.8 (Lv98); Dạ Du Quỷ R10.9 (Lv99) |
| hunt_r11 Tiên Linh Sơn | U Minh Miêu R11.1 (Lv101) | — | Huyền Vũ Trấn Hải R11.8 (Lv108) |
| hunt_r12 Địa Tiên Cổ Điện | Liệt Hỏa Sư R12.4 (Lv114) | Băng Phách Lộc · Thủ Lĩnh R12.7 (Lv117) | Băng Phách Lộc R12.7 (Lv117) |
| hunt_r13 Thiên Vũ Đài | Hắc Vũ Yêu Tướng R13.9 (Lv129) | Hắc Vũ Yêu Tướng · Thủ Lĩnh R13.9 (Lv129) | Băng Phách Lộc R12.7 (Lv117) |
| hunt_r14 Huyền Băng Thiên Hồ | Bạch Cốt Yêu Nhân R14.2 (Lv132) | Bạch Cốt Yêu Nhân · Thủ Lĩnh R14.2 (Lv132) | — |
| hunt_r15 Tiên Tủy Hải | Hắc Giác Yêu Viên R15.6 (Lv146); Quỷ Hỏa Pháp Sư R15.1 (Lv141) | — | Hắc Phong Cùng Kỳ R16.8 (Lv158) |
| hunt_r16 Kim Tiên Cấm Địa | Địa Ngục Ma Soái R16.3 (Lv153) | Hắc Phong Cùng Kỳ · Thủ Lĩnh R16.8 (Lv158) | Hắc Phong Cùng Kỳ R16.8 (Lv158) |
| hunt_r17 Thái Ất Lôi Trì | Băng Phách Giao R17.4 (Lv164) | Bích Lân Yêu Cơ · Thủ Lĩnh R17.8 (Lv168) | Bích Lân Yêu Cơ R17.8 (Lv168); Âm Hà Quỷ Tướng R17.7 (Lv167) |
| hunt_r18 Đại La Cốt Hải | Huyền Uyên Ma Quân R18.9 (Lv179) | Huyền Uyên Ma Quân · Thủ Lĩnh R18.9 (Lv179) | Bích Lân Yêu Cơ R17.8 (Lv168); Âm Hà Quỷ Tướng R17.7 (Lv167) |
| hunt_r19 Vạn Tiên Chiến Trường | Bất Tử Huyết Ma R19.2 (Lv182) | Bất Tử Huyết Ma · Thủ Lĩnh R19.2 (Lv182) | — |
| hunt_r20 Tiên Đế Di Cung | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | Vạn Kiếm Cơ Vệ R21.8 (Lv208) |
| hunt_r21 Thần Mạch Sơn | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | Vạn Kiếm Cơ Vệ · Thủ Lĩnh R21.8 (Lv208) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) |
| hunt_r22 Chân Thần Cổ Thành | Hư Không Thiên Chu R22.10 (Lv220) | Hắc Nhật Ma Vương · Thủ Lĩnh R22.8 (Lv218) | Hắc Nhật Ma Vương R22.8 (Lv218); Cửu U Thi Hoàng R22.9 (Lv219) |
| hunt_r23 Tinh Hà Thần Vực | Hư Không Linh Miêu R23.3 (Lv223) | Thái Dương Kim Ô · Thủ Lĩnh R23.10 (Lv230) | Thái Dương Kim Ô R23.10 (Lv230) |
| hunt_r24 Thiên Quân Cấm Uyên | Hỗn Độn Hung Thú R24.10 (Lv240) | Hỗn Độn Hung Thú · Thủ Lĩnh R24.10 (Lv240) | Thái Dương Kim Ô R23.10 (Lv230) |
| hunt_r25 Thần Vương Chiến Địa | Cửu U Yêu Tôn R25.9 (Lv249) | Vạn Cốt Huyết Hổ · Thủ Lĩnh R25.9 (Lv249) | Vạn Cốt Huyết Hổ R25.9 (Lv249) |
| hunt_r26 Hỗn Nguyên Thần Hải | Hư Không Yêu Liên R26.4 (Lv254); Cửu U Huyết Hạt R26.6 (Lv256) | Hư Không Yêu Liên · Thủ Lĩnh R26.4 (Lv254) | Vạn Cốt Huyết Hổ R25.9 (Lv249) |
| hunt_r27 Thần Đế Cổ Mộ | Diệt Giới Ma Sư R27.8 (Lv268) | Thái Cổ Cơ Hoàng · Thủ Lĩnh R27.10 (Lv270) | Thái Cổ Cơ Hoàng R27.10 (Lv270) |
| hunt_r28 Vô Tướng Thần Vực | Hỗn Nguyên Lân Thú R28.1 (Lv271) | Hỗn Độn Cổ Thụ · Thủ Lĩnh R28.7 (Lv277) | Hỗn Độn Cổ Thụ R28.7 (Lv277) |
| hunt_r29 Hỗn Độn Biên Hoang | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Độn Yêu Thánh · Thủ Lĩnh R29.8 (Lv288) | Hỗn Độn Yêu Thánh R29.8 (Lv288); Hỗn Nguyên Ma Thần R29.6 (Lv286) |
| hunt_r30 Sáng Thế Thiên Khuyết | Vô Tướng Yêu Long R29.4 (Lv284) | — | Hỗn Độn Yêu Thánh R29.8 (Lv288); Hỗn Nguyên Ma Thần R29.6 (Lv286) |

Named [Boss levels](TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md) separate. Proposed later spatial progression: local habitat subzones by realm/floor instead of random level on view; preserve current source until explicit approval. R2 gấu R2.1 vs xà R2.9 same map, R3 only one ordinary. Review whether to split actual physical subzones, not silently rescale. 

## 4. All 60 exact species reference index
| Species | Anchor level | Tier/race/element | Declared direct routes | Logical candidate camp count |
|---|---|---|---|---:|
| truc_thu Trúc Thử | R1.1 (Lv1) | normal/yeu_thu/wood | thanh_truc_lam R1.1 (Lv1) finite legacy; bach_thach_khe R1.3 (Lv3) finite legacy; hac_phong_coc R1.6 (Lv6) finite legacy | 5 |
| thanh_lang Thanh Lang | R1.1 (Lv1) | normal/yeu_thu/wood | thanh_truc_lam R1.1 (Lv1) finite legacy; bach_thach_khe R1.3 (Lv3) finite legacy; hac_phong_coc R1.6 (Lv6) finite legacy | 6 |
| hac_lang Hắc Lang | R1.1 (Lv1) | normal/yeu_thu/nether | thanh_truc_lam R1.1 (Lv1) finite legacy; bach_thach_khe R1.3 (Lv3) finite legacy; hac_phong_coc R1.6 (Lv6) finite legacy | 5 |
| nham_giap_thu Nham Giáp Thú | R1.1 (Lv1) | elite/yeu_thu/earth | thanh_truc_lam R1.1 (Lv1) finite legacy | 6 |
| u_hon U Hồn | R1.3 (Lv3) | normal/quy_toc/nether | HOLD direct | 4 |
| huyet_lang_dau_dan Huyết Lang Đầu Đàn | R1.3 (Lv3) | elite/yeu_thu/fire | bach_thach_khe R1.3 (Lv3) finite legacy; hac_phong_coc R1.6 (Lv6) finite legacy | 6 |
| hac_lang_vuong Hắc Lang Vương | R1.6 (Lv6) | boss/yeu_thu/nether | thanh_truc_lam R1.1 (Lv1) finite legacy; bach_thach_khe R1.3 (Lv3) finite legacy; hac_phong_coc R1.6 (Lv6) finite legacy | 0 |
| thiet_boi_hung Thiết Bối Hùng | R2.1 (Lv11) | normal/yeu_thu/metal | hunt_r02 R2.1 (Lv11) finite R24 | 10 |
| bich_thuy_xa Bích Thủy Xà | R2.9 (Lv19) | normal/yeu_thu/water | hunt_r02 R2.9 (Lv19) finite R24 | 10 |
| xich_diem_bao Xích Diễm Báo | R3.4 (Lv24) | normal/yeu_thu/fire | hunt_r03 R3.4 (Lv24) finite R24 | 20 |
| han_suong_ho Hàn Sương Hồ | R4.7 (Lv37) | elite/yeu_thu/ice | HOLD direct | 12 |
| bich_nhan_toan_nghe Bích Nhãn Toan Nghê | R4.10 (Lv40) | normal/yeu_thu/yang | hunt_r04 R4.10 (Lv40) finite R24 | 20 |
| ho_yeu_mi_su Hồ Yêu Mị Sư | R5.8 (Lv48) | elite/yeu_thu/metal | HOLD direct | 3 |
| dang_hon_quy Đăng Hồn Quỷ | R5.7 (Lv47) | elite/quy_toc/nether | HOLD direct | 3 |
| bach_ho_tran_vuc Bạch Hổ Trấn Vực | R5.2 (Lv42) | normal/linh_thu/yang | hunt_r05 R5.2 (Lv42) finite R24 | 20 |
| cot_giap_ma_tuong Cốt Giáp Ma Tướng | R6.9 (Lv59) | normal/ma_toc/earth | hunt_r06 R6.9 (Lv59) finite R24 | 20 |
| phu_van_thach_linh Phù Văn Thạch Linh | R6.8 (Lv58) | elite/linh_thu/earth | HOLD direct | 12 |
| anh_duc_ma_sat Ảnh Dực Ma Sát | R7.2 (Lv62) | normal/ma_toc/wind | hunt_r07 R7.2 (Lv62) finite R24 | 10 |
| vo_dau_quy_tuong Vô Đầu Quỷ Tướng | R7.3 (Lv63) | normal/quy_toc/nether | hunt_r07 R7.3 (Lv63) finite R24 | 10 |
| han_duc_yeu_nga Hàn Dực Yêu Nga | R8.9 (Lv79) | elite/yeu_thu/ice | HOLD direct | 12 |
| hac_lan_ngu_yeu Hắc Lân Ngư Yêu | R8.5 (Lv75) | normal/yeu_thu/nether | hunt_r08 R8.5 (Lv75) finite R24 | 20 |
| kim_vu_ung Kim Vũ Ưng | R9.5 (Lv85) | normal/yeu_thu/metal | hunt_r09 R9.5 (Lv85) finite R24 | 20 |
| hac_lien_ma_nu Hắc Liên Ma Nữ | R10.8 (Lv98) | elite/ma_toc/nether | HOLD direct | 3 |
| da_du_quy Dạ Du Quỷ | R10.9 (Lv99) | elite/quy_toc/nether | HOLD direct | 3 |
| bach_cot_cuu_anh Bạch Cốt Cửu Anh | R10.9 (Lv99) | normal/yeu_thu/earth | hunt_r10 R10.9 (Lv99) finite R24 | 20 |
| u_minh_mieu U Minh Miêu | R11.1 (Lv101) | normal/yeu_thu/nether | hunt_r11 R11.1 (Lv101) finite R24 | 20 |
| huyen_vu_tran_hai Huyền Vũ Trấn Hải | R11.8 (Lv108) | elite/linh_thu/water | HOLD direct | 6 |
| liet_hoa_su Liệt Hỏa Sư | R12.4 (Lv114) | normal/yeu_thu/fire | hunt_r12 R12.4 (Lv114) finite R24 | 20 |
| bang_phach_loc Băng Phách Lộc | R12.7 (Lv117) | elite/yeu_thu/ice | HOLD direct | 12 |
| hac_vu_yeu_tuong Hắc Vũ Yêu Tướng | R13.9 (Lv129) | normal/yeu_thu/nether | hunt_r13 R13.9 (Lv129) finite R24 | 20 |
| bach_cot_yeu_nhan Bạch Cốt Yêu Nhân | R14.2 (Lv132) | normal/yeu_thu/earth | hunt_r14 R14.2 (Lv132) finite R24 | 20 |
| hac_giac_yeu_vien Hắc Giác Yêu Viên | R15.6 (Lv146) | normal/yeu_thu/nether | hunt_r15 R15.6 (Lv146) finite R24 | 10 |
| quy_hoa_phap_su Quỷ Hỏa Pháp Sư | R15.1 (Lv141) | normal/quy_toc/fire | hunt_r15 R15.1 (Lv141) finite R24 | 10 |
| dia_nguc_ma_soai Địa Ngục Ma Soái | R16.3 (Lv153) | normal/ma_toc/nether | hunt_r16 R16.3 (Lv153) finite R24 | 20 |
| hac_phong_cung_ky Hắc Phong Cùng Kỳ | R16.8 (Lv158) | elite/yeu_thu/wind | HOLD direct | 12 |
| bich_lan_yeu_co Bích Lân Yêu Cơ | R17.8 (Lv168) | elite/yeu_thu/metal | HOLD direct | 6 |
| am_ha_quy_tuong Âm Hà Quỷ Tướng | R17.7 (Lv167) | elite/quy_toc/water | HOLD direct | 6 |
| bang_phach_giao Băng Phách Giao | R17.4 (Lv164) | normal/yeu_thu/ice | hunt_r17 R17.4 (Lv164) finite R24 | 20 |
| huyen_uyen_ma_quan Huyền Uyên Ma Quân | R18.9 (Lv179) | normal/ma_toc/nether | hunt_r18 R18.9 (Lv179) finite R24 | 20 |
| bat_tu_huyet_ma Bất Tử Huyết Ma | R19.2 (Lv182) | normal/ma_toc/nether | hunt_r19 R19.2 (Lv182) finite R24 | 20 |
| cuu_thien_phuong_hoang Cửu Thiên Phượng Hoàng | R20.7 (Lv197) | normal/linh_thu/yang | hunt_r20 R20.7 (Lv197) finite R24 | 20 |
| huyet_nguyet_quy_vuong Huyết Nguyệt Quỷ Vương | R21.6 (Lv206) | normal/quy_toc/nether | hunt_r21 R21.6 (Lv206) finite R24 | 20 |
| van_kiem_co_ve Vạn Kiếm Cơ Vệ | R21.8 (Lv208) | elite/linh_thu/metal | HOLD direct | 12 |
| hac_nhat_ma_vuong Hắc Nhật Ma Vương | R22.8 (Lv218) | elite/ma_toc/fire | HOLD direct | 3 |
| cuu_u_thi_hoang Cửu U Thi Hoàng | R22.9 (Lv219) | elite/quy_toc/nether | HOLD direct | 3 |
| hu_khong_thien_chu Hư Không Thiên Chu | R22.10 (Lv220) | normal/yeu_thu/earth | hunt_r22 R22.10 (Lv220) finite R24 | 20 |
| hu_khong_linh_mieu Hư Không Linh Miêu | R23.3 (Lv223) | normal/yeu_thu/wood | hunt_r23 R23.3 (Lv223) finite R24 | 20 |
| thai_duong_kim_o Thái Dương Kim Ô | R23.10 (Lv230) | elite/linh_thu/metal | HOLD direct | 12 |
| hon_don_hung_thu Hỗn Độn Hung Thú | R24.10 (Lv240) | normal/yeu_thu/yang | hunt_r24 R24.10 (Lv240) finite R24 | 20 |
| van_cot_huyet_ho Vạn Cốt Huyết Hổ | R25.9 (Lv249) | elite/yeu_thu/earth | HOLD direct | 12 |
| cuu_u_yeu_ton Cửu U Yêu Tôn | R25.9 (Lv249) | normal/yeu_thu/metal | hunt_r25 R25.9 (Lv249) finite R24 | 20 |
| hu_khong_yeu_lien Hư Không Yêu Liên | R26.4 (Lv254) | normal/yeu_thuc/wood | hunt_r26 R26.4 (Lv254) finite R24 | 10 |
| cuu_u_huyet_hat Cửu U Huyết Hạt | R26.6 (Lv256) | normal/yeu_thu/earth | hunt_r26 R26.6 (Lv256) finite R24 | 10 |
| diet_gioi_ma_su Diệt Giới Ma Sư | R27.8 (Lv268) | normal/yeu_thu/nether | hunt_r27 R27.8 (Lv268) finite R24 | 20 |
| thai_co_co_hoang Thái Cổ Cơ Hoàng | R27.10 (Lv270) | elite/linh_thu/earth | HOLD direct | 6 |
| hon_nguyen_lan_thu Hỗn Nguyên Lân Thú | R28.1 (Lv271) | normal/yeu_thu/wood | hunt_r28 R28.1 (Lv271) finite R24 | 20 |
| hon_don_co_thu Hỗn Độn Cổ Thụ | R28.7 (Lv277) | elite/yeu_thuc/wood | HOLD direct | 6 |
| vo_tuong_yeu_long Vô Tướng Yêu Long | R29.4 (Lv284) | normal/yeu_thu/wood | hunt_r29 R29.4 (Lv284) finite R24; hunt_r30 R29.4 (Lv284) finite R24 | 40 |
| hon_don_yeu_thanh Hỗn Độn Yêu Thánh | R29.8 (Lv288) | elite/yeu_thu/metal | HOLD direct | 6 |
| hon_nguyen_ma_than Hỗn Nguyên Ma Thần | R29.6 (Lv286) | elite/ma_toc/nether | HOLD direct | 6 |

## 5. MMD01 deep review — 10 species
HP/ATK/DEF preserved source reference; candidate D16 separate, no stat retuning. All NEW secondaries and resists/typed bonuses/timing/geometry OPEN. Legacy create_actor stat extras Core neutral move1, crit .05, crit damage1.5, other channels/element resists0; this is not continuous slot inspection. R24 exact source anchors. Generic resist + typed bonus pp, all immunity false. For basics use interval=max(.25,T0/(1+AS)), nonoverlap windup/recovery; skill cast uses authored PVE-X event rights, no cap3, status only positive contact unless explicit buff/control pulse. Buff same bucket max strongest remaining; DoT total snapshot coefficient split 1s ticks, no recursive proc; true heal ≤missingHP. Same life one trait, no rearm via heal/return/reload. No new respawn timers. 

### Trúc Thử — `truc_thu`
竹鼠 · normal/yeu_thu/yeu_thu · wood · anchor R1.1 (Lv1).
**Provenance:** ADW bamboo rat: thực vật, đào hang, đơn độc; game original, không có căn cứ là dị thú Sơn Hải Kinh.
**Morphology:** Thân tròn răng cửa dài, vuốt đào, vệt Mộc trên lưng; dài .75, cao .48, bán kính .28 ô.
**Ecology:** Rễ/măng, hang bụi trúc; trung lập, tự vệ khi bị đe dọa; không săn bầy.
**Source locations:** thanh_truc_lam R1.1 (Lv1) finite legacy; bach_thach_khe R1.3 (Lv3) finite legacy; hac_phong_coc R1.6 (Lv6) finite legacy.
**Candidate camps:** hunt_r01/c01/1@R1.1 (Lv1); hunt_r01/c04/2@R1.1 (Lv1); hunt_r01/c05/1@R1.1 (Lv1); hunt_r01/c08/2@R1.1 (Lv1); hunt_r01/c09/1@R1.1 (Lv1) (logical only).

| Location/status | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| Thanh Trúc Lâm SOURCE formula | R1.1 (Lv1) | 99.75/12.8248/9.196 | 133/15.64/10.45 | 186.2/18.4552/11.704 | 259.35/21.896/13.2715 | 359.1/25.806/15.1525 |
| Bạch Thạch Khê SOURCE formula | R1.3 (Lv3) | 105.8248/13.60583/9.756036 | 141.0997/16.59248/11.08641 | 197.5396/19.57912/12.41677 | 275.1444/23.22947/14.07973 | 380.9692/27.37759/16.07529 |
| Hắc Phong Cốc SOURCE formula | R1.6 (Lv6) | 115.6376/14.86746/10.66068 | 154.1835/18.13105/12.11441 | 215.8568/21.39463/13.56814 | 300.6577/25.38347/15.38531 | 416.2953/29.91623/17.5659 |
| D16 historical candidate | R1.1 (Lv1) | 133/15.64/10.45 | 148.96/16.5784/10.9725 | 167.58/17.5168/11.495 | 188.86/18.4552/12.122 | 212.8/19.55/12.749 |

| Secondary stat raw | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| move_speed | 1 | 1 | 0.92 |
| attack_speed | 0 | 0 | -0.05 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.05 | 0.05 | 0.03 |
| crit_damage | 1.5 | 1.5 | 1.5 |
| crit_resistance | 0 | 0 | 0 |
| defense_penetration | 0 | 0.04 | 0.02 |
| effect_hit | 0 | 0 | 0 |
| effect_resistance | 0 | 0 | 0 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Elemental resistance | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| metal | 0% | 0% | 0% |
| wood | 0% | 15% | 15% |
| water | 0% | 0% | 5% |
| fire | 0% | 0% | 0% |
| earth | 0% | 0% | 5% |
| lightning | 0% | 0% | 0% |
| wind | 0% | 0% | 0% |
| ice | 0% | 0% | 0% |
| yang | 0% | 0% | 0% |
| nether | 0% | 0% | 0% |

**12 typed resistance bonuses (pp, NEW, all immunity false):** stun 0pp; root 0pp; slow 5pp; freeze 0pp; silence 0pp; poison 10pp; burn 0pp; knockback 0pp; taunt 0pp; mark 0pp; defense_down 0pp; attack_down 0pp.
**AI:** aggro/leash/patrol (cells), max existing assist, assist radius (cells), assist ICD(s) = 3.5/8/2.5/0/0/0; HP≤20% và có đường: rút tối đa3 ô/1.5s một lần/life; bị chặn thì tự vệ, không iframe/heal/reset. No spawn/teleport/reward on retreat. 
**Basic exact ref** `tmb.monster.skill.truc_thu.basic`: reach/base interval/windup/recovery/ATK ratio/element = 1.25/1.75/0.3/0.3/1/physical. Source basic not assumed equal.
**Signature refs:** `tmb.monster.skill.truc_thu.signature`. Mộc Ảnh Tập: khi bị ép cận hoặc mục tiêu cô lập, báo .75s, lướt tối đa2.5 ô có đường, tầm4, đơn1.20 ATK Mộc, mark riêng +10% 3s p70% khi loss dương; CD9s recovery .35s. Không đường thì hụt, không teleport.
**Trait and counterplay:** Không trait. Rút không cấp thưởng. Kim khắc Mộc; root hợp lệ cản đường chạy.
**Art/telegraph:** Bụi đất/lá, cúi đầu trước cắn, vệt lá lúc lướt. (design only).
**Reward source:** Continuous HP0 linh_moc ×1 25%; thanh_linh_thao ×1 5%; pilot 75 Tu Vi/25 Body raw common, current actual caps/team/policy unchanged. Thanh Trúc Lâm: linh_moc ×3, thanh_thiet ×1, thanh_linh_thao ×1, rare linh_tuy; Bạch Thạch Khê: thanh_thiet ×2, tinh_lang_bi ×2, tu_van_thao ×2, rare huyen_thiet; Hắc Phong Cốc: tinh_lang_bi ×2, yeu_dan ×2, rare huyen_thiet (finite regional base, NOT per-monster drop; existing claim/difficulty source). [Reverse loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Actual geometry/route/typed CC/AI, reward/replay/phase latches not yet verified in Godot.

### Thanh Lang — `thanh_lang`
青狼 · normal/yeu_thu/yeu_thu · wood · anchor R1.1 (Lv1).
**Provenance:** NPS wolf: lãnh địa, tiếng hú liên lạc, bầy gia đình; sói Mộc là sáng tạo.
**Morphology:** Lông xám xanh, dài1.2 cao.78 bán kính.38 ô.
**Ecology:** Bầy 2–3 cá thể hiện hữu, tuần tra lối mòn; có con đi lẻ.
**Source locations:** thanh_truc_lam R1.1 (Lv1) finite legacy; bach_thach_khe R1.3 (Lv3) finite legacy; hac_phong_coc R1.6 (Lv6) finite legacy.
**Candidate camps:** hunt_r01/c01/2@R1.1 (Lv1); hunt_r01/c02/1@R1.1 (Lv1); hunt_r01/c05/2@R1.1 (Lv1); hunt_r01/c06/1@R1.1 (Lv1); hunt_r01/c09/2@R1.1 (Lv1); hunt_r01/c10/1@R1.1 (Lv1) (logical only).

| Location/status | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| Thanh Trúc Lâm SOURCE formula | R1.1 (Lv1) | 128.25/16.5968/12.0384 | 171/20.24/13.68 | 239.4/23.8832/15.3216 | 333.45/28.336/17.3736 | 461.7/33.396/19.836 |
| Bạch Thạch Khê SOURCE formula | R1.3 (Lv3) | 136.0604/17.60755/12.77154 | 181.4139/21.47262/14.51311 | 253.9795/25.33769/16.25469 | 353.7571/30.06166/18.43165 | 489.8175/35.42982/21.04401 |
| Hắc Phong Cốc SOURCE formula | R1.6 (Lv6) | 148.6769/19.24024/13.95581 | 198.2359/23.46371/15.85887 | 277.5302/27.68717/17.76193 | 386.5599/32.84919/20.14076 | 535.2368/38.71512/22.99536 |
| D16 historical candidate | R1.1 (Lv1) | 171/20.24/13.68 | 191.52/21.4544/14.364 | 215.46/22.6688/15.048 | 242.82/23.8832/15.8688 | 273.6/25.3/16.6896 |

| Secondary stat raw | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| move_speed | 1 | 1 | 1.08 |
| attack_speed | 0 | 0 | 0.05 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.05 | 0.05 | 0.05 |
| crit_damage | 1.5 | 1.5 | 1.5 |
| crit_resistance | 0 | 0 | 0 |
| defense_penetration | 0 | 0 | 0 |
| effect_hit | 0 | 0 | 0 |
| effect_resistance | 0 | 0 | 0.03 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Elemental resistance | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| metal | 0% | 0% | 0% |
| wood | 0% | 15% | 18% |
| water | 0% | 0% | 5% |
| fire | 0% | 0% | 0% |
| earth | 0% | 0% | 5% |
| lightning | 0% | 0% | 0% |
| wind | 0% | 0% | 10% |
| ice | 0% | 0% | 0% |
| yang | 0% | 0% | 0% |
| nether | 0% | 0% | 0% |

**12 typed resistance bonuses (pp, NEW, all immunity false):** stun 5pp; root 10pp; slow 10pp; freeze 0pp; silence 0pp; poison 5pp; burn 0pp; knockback 5pp; taunt 0pp; mark 0pp; defense_down 0pp; attack_down 0pp.
**AI:** aggro/leash/patrol (cells), max existing assist, assist radius (cells), assist ICD(s) = 5.5/11/3/2/5/20; HP≤12% chỉ rút khi có đường về bầy, một lần/life. No spawn/teleport/reward on retreat. 
**Basic exact ref** `tmb.monster.skill.thanh_lang.basic`: reach/base interval/windup/recovery/ATK ratio/element = 1.6/1.85/0.32/0.35/1/physical. Source basic not assumed equal.
**Signature refs:** `tmb.monster.skill.thanh_lang.signature`. Lang Quần Khiếu: có ≥1 đồng loại Thanh/Huyết Lang hợp lệ đang giao chiến R4, báo .9s, ATK+15%/4s, CD14s, recovery .35s; không tự buff, không có ally thì bỏ cast. Cùng bucket Huyết Khiếu, giữ mạnh hơn; p100% ally hợp lệ.
**Trait and counterplay:** Tối đa2 ally hỗ trợ/gọi xã hội, ICD20s, không truyền gọi/spawn; đây không phải cap AoE. Kim khắc Mộc, hạ con hú/tách bầy.
**Art/telegraph:** Ngửa cổ hú, vòng âm xanh đọc được, ally có viền ngắn. (design only).
**Reward source:** Continuous HP0 tinh_lang_bi ×1 35%; yeu_dan ×1 3%; pilot 75 Tu Vi/25 Body raw common, current actual caps/team/policy unchanged. Thanh Trúc Lâm: linh_moc ×3, thanh_thiet ×1, thanh_linh_thao ×1, rare linh_tuy; Bạch Thạch Khê: thanh_thiet ×2, tinh_lang_bi ×2, tu_van_thao ×2, rare huyen_thiet; Hắc Phong Cốc: tinh_lang_bi ×2, yeu_dan ×2, rare huyen_thiet (finite regional base, NOT per-monster drop; existing claim/difficulty source). [Reverse loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Actual geometry/route/typed CC/AI, reward/replay/phase latches not yet verified in Godot.

### Hắc Lang — `hac_lang`
黑狼 · normal/yeu_thu/yeu_thu · nether · anchor R1.1 (Lv1).
**Provenance:** NPS wolf: di chuyển nhanh đoạn ngắn, lãnh địa; U Minh là game original.
**Morphology:** Sói đen vai lớn, mắt tím; dài1.38 cao.88 bán kính.43.
**Ecology:** Hiếu chiến hang tối, đơn/cặp; không mặc định nhận buff Mộc.
**Source locations:** thanh_truc_lam R1.1 (Lv1) finite legacy; bach_thach_khe R1.3 (Lv3) finite legacy; hac_phong_coc R1.6 (Lv6) finite legacy.
**Candidate camps:** hunt_r01/c02/2@R1.1 (Lv1); hunt_r01/c03/1@R1.1 (Lv1); hunt_r01/c06/2@R1.1 (Lv1); hunt_r01/c07/1@R1.1 (Lv1); hunt_r01/c10/2@R1.1 (Lv1) (logical only).

| Location/status | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| Thanh Trúc Lâm SOURCE formula | R1.1 (Lv1) | 142.5/18.86/14.212 | 190/23/16.15 | 266/27.14/18.088 | 370.5/32.2/20.5105 | 513/37.95/23.4175 |
| Bạch Thạch Khê SOURCE formula | R1.3 (Lv3) | 151.1782/20.00857/15.07751 | 201.571/24.4007/17.13353 | 282.1994/28.79283/19.18956 | 393.0634/34.16098/21.75959 | 544.2417/40.26115/24.84363 |
| Hắc Phong Cốc SOURCE formula | R1.6 (Lv6) | 165.1966/21.86391/16.4756 | 220.2621/26.6633/18.72228 | 308.3669/31.4627/20.96895 | 429.511/37.32863/23.77729 | 594.7076/43.99445/27.1473 |
| D16 historical candidate | R1.1 (Lv1) | 190/23/16.15 | 212.8/24.38/16.9575 | 239.4/25.76/17.765 | 269.8/27.14/18.734 | 304/28.75/19.703 |

| Secondary stat raw | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| move_speed | 1 | 1 | 1.16 |
| attack_speed | 0 | 0 | 0.08 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.05 | 0.05 | 0.07 |
| crit_damage | 1.5 | 1.5 | 1.65 |
| crit_resistance | 0 | 0 | 0 |
| defense_penetration | 0 | 0 | 0.03 |
| effect_hit | 0 | 0 | 0.03 |
| effect_resistance | 0 | 0 | 0.03 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Elemental resistance | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| metal | 0% | 0% | 0% |
| wood | 0% | 0% | 0% |
| water | 0% | 0% | 0% |
| fire | 0% | 0% | 0% |
| earth | 0% | 0% | 5% |
| lightning | 0% | 0% | 0% |
| wind | 0% | 0% | 10% |
| ice | 0% | 0% | 0% |
| yang | 0% | 0% | 0% |
| nether | 0% | 15% | 20% |

**12 typed resistance bonuses (pp, NEW, all immunity false):** stun 8pp; root 5pp; slow 15pp; freeze 0pp; silence 0pp; poison 5pp; burn 0pp; knockback 10pp; taunt 5pp; mark 0pp; defense_down 0pp; attack_down 0pp.
**AI:** aggro/leash/patrol (cells), max existing assist, assist radius (cells), assist ICD(s) = 6.5/12/3.5/1/4/20; Không rút theo HP; vượt leash quay về theo đường, giữ life. No spawn/teleport/reward on retreat. 
**Basic exact ref** `tmb.monster.skill.hac_lang.basic`: reach/base interval/windup/recovery/ATK ratio/element = 1.75/2.05/0.35/0.4/1.05/physical. Source basic not assumed equal.
**Signature refs:** `tmb.monster.skill.hac_lang.signature`. Hắc Nha Đột: gần nhất tầm5, báo .85s khóa hướng, lao dải5×1.2, 1.60 ATK Âm mỗi gen contact, choáng .35s p75%; CD9s recovery .45s, dừng vật cản, không retarget.
**Trait and counterplay:** Không phase. Âm trung tính 5 hành; né dải, guard.
**Art/telegraph:** Hạ vai, dải cảnh báo tím đen, bụi chân, hồi thế rõ. (design only).
**Reward source:** Continuous HP0 tinh_lang_bi ×1 30%; yeu_dan ×1 8%; pilot 75 Tu Vi/25 Body raw common, current actual caps/team/policy unchanged. Thanh Trúc Lâm: linh_moc ×3, thanh_thiet ×1, thanh_linh_thao ×1, rare linh_tuy; Bạch Thạch Khê: thanh_thiet ×2, tinh_lang_bi ×2, tu_van_thao ×2, rare huyen_thiet; Hắc Phong Cốc: tinh_lang_bi ×2, yeu_dan ×2, rare huyen_thiet (finite regional base, NOT per-monster drop; existing claim/difficulty source). [Reverse loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Actual geometry/route/typed CC/AI, reward/replay/phase latches not yet verified in Godot.

### Nham Giáp Thú — `nham_giap_thu`
岩甲獸 · elite/yeu_thu/yeu_thu · earth · anchor R1.1 (Lv1).
**Provenance:** Nam Sơn Kinh Toàn Quy: chỉ mượn motif giáp bảo hộ/sinh cảnh khoáng, không đồng nhất loài có đầu chim đuôi rắn.
**Morphology:** Tứ túc nặng, mảng đá nâu/đen, lõi Thổ; dài1.65 cao1.05 bán kính.55.
**Ecology:** Tinh anh đơn độc gần đá/lối hẹp; ăn linh khoáng là lore, không mở quyền khai thác.
**Source locations:** thanh_truc_lam R1.1 (Lv1) finite legacy.
**Candidate camps:** hunt_r01/c08/2@R1.1 (Lv1); hunt_r01/c09/1@R1.1 (Lv1); hunt_r01/c10/2@R1.1 (Lv1); hunt_r02/c08/2@R1.1 (Lv1); hunt_r02/c09/1@R1.1 (Lv1); hunt_r02/c10/2@R1.1 (Lv1) (logical only).

| Location/status | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| Thanh Trúc Lâm SOURCE formula | R1.1 (Lv1) | 250.0875/18.6714/27.588 | 333.45/22.77/31.35 | 466.83/26.8686/35.112 | 650.2275/31.878/39.8145 | 900.315/37.5705/45.4575 |
| D16 historical candidate | R1.1 (Lv1) | 333.45/22.77/31.35 | 373.464/24.1362/32.9175 | 420.147/25.5024/34.485 | 473.499/26.8686/36.366 | 533.52/28.4625/38.247 |

| Secondary stat raw | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| move_speed | 1 | 1 | 0.72 |
| attack_speed | 0 | 0 | -0.12 |
| cast_speed | 0 | 0 | -0.05 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.05 | 0.05 | 0.04 |
| crit_damage | 1.5 | 1.5 | 1.5 |
| crit_resistance | 0 | 0 | 0.1 |
| defense_penetration | 0 | 0 | 0 |
| effect_hit | 0 | 0 | 0 |
| effect_resistance | 0 | 0 | 0.08 |
| damage_reduction | 0 | 0.04 | 0.06 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0.04 |

| Elemental resistance | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| metal | 0% | 0% | 8% |
| wood | 0% | 0% | 0% |
| water | 0% | 0% | 5% |
| fire | 0% | 0% | 8% |
| earth | 0% | 22% | 25% |
| lightning | 0% | 0% | 0% |
| wind | 0% | 0% | 0% |
| ice | 0% | 0% | 10% |
| yang | 0% | 0% | 0% |
| nether | 0% | 0% | 0% |

**12 typed resistance bonuses (pp, NEW, all immunity false):** stun 20pp; root 15pp; slow 15pp; freeze 10pp; silence 5pp; poison 10pp; burn 10pp; knockback 35pp; taunt 10pp; mark 5pp; defense_down 0pp; attack_down 5pp.
**AI:** aggro/leash/patrol (cells), max existing assist, assist radius (cells), assist ICD(s) = 4.5/10/2/0/0/0; Không rút theo HP; guard/return leash. No spawn/teleport/reward on retreat. 
**Basic exact ref** `tmb.monster.skill.nham_giap_thu.basic`: reach/base interval/windup/recovery/ATK ratio/element = 1.85/2.45/0.55/0.5/1/physical. Source basic not assumed equal.
**Signature refs:** `tmb.monster.skill.nham_giap_thu.signature`. Nham Giáp Hộ Thân: forecast loss≥15% Hmax/3s hoặc loss≥12% Hmax/1s; báo .8s, khiên20% Hmax/3s, CD12s recovery .5s, p100% legal; không DR thêm.
**Trait and counterplay:** Elite 60% HP một lần/life báo1s khiên15% Hmax/4s; chung bucket lấy capacity còn lại lớn hơn, không cộng. Mộc khắc Thổ, chờ/phá khiên.
**Art/telegraph:** Mảnh đá khép, lõi vàng tắt theo khiên; rung nền ngắn. (design only).
**Reward source:** Thanh Trúc Lâm: linh_moc ×3, thanh_thiet ×1, thanh_linh_thao ×1, rare linh_tuy (finite regional base, NOT per-monster drop; existing claim/difficulty source). [Reverse loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Actual geometry/route/typed CC/AI, reward/replay/phase latches not yet verified in Godot.

### U Hồn — `u_hon`
幽魂 · normal/quy_toc/quy_toc · nether · anchor R1.3 (Lv3).
**Provenance:** Motif quỷ hồn dân gian, chưa xác minh cổ thư mô tả đúng tên; game original.
**Morphology:** Bóng người, lõi lam/tím; cao1.05 bán kính.35, lơ lửng biểu diễn không xuyên vật cản.
**Ecology:** Hang tối/bãi mộ; direct route HOLD.
**Source locations:** HOLD direct; no activation.
**Candidate camps:** hunt_r01/c03/2@R1.3 (Lv3); hunt_r01/c04/1@R1.3 (Lv3); hunt_r01/c07/2@R1.3 (Lv3); hunt_r01/c08/1@R1.3 (Lv3) (logical only).

| Location/status | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 historical candidate | R1.3 (Lv3) | 110.0578/28.62202/8.707867 | 123.2647/30.33934/9.143261 | 138.6728/32.05666/9.578654 | 156.282/33.77399/10.10113 | 176.0924/35.77753/10.6236 |

| Secondary stat raw | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| move_speed | HOLD | 1 | 1.05 |
| attack_speed | HOLD | 0 | 0 |
| cast_speed | HOLD | 0 | 0.08 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.05 | 0.04 |
| crit_damage | HOLD | 1.5 | 1.5 |
| crit_resistance | HOLD | 0 | 0 |
| defense_penetration | HOLD | 0 | 0 |
| effect_hit | HOLD | 0 | 0.08 |
| effect_resistance | HOLD | 0 | 0.06 |
| damage_reduction | HOLD | 0 | 0 |
| lifesteal | HOLD | 0 | 0.05 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Elemental resistance | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| metal | HOLD | 0% | 0% |
| wood | HOLD | 0% | 0% |
| water | HOLD | 0% | 0% |
| fire | HOLD | 0% | 0% |
| earth | HOLD | 0% | 0% |
| lightning | HOLD | 0% | 0% |
| wind | HOLD | 0% | 0% |
| ice | HOLD | 0% | 10% |
| yang | HOLD | 0% | 0% |
| nether | HOLD | 15% | 25% |

**12 typed resistance bonuses (pp, NEW, all immunity false):** stun 0pp; root 15pp; slow 5pp; freeze 10pp; silence 0pp; poison 20pp; burn 0pp; knockback 15pp; taunt 0pp; mark 0pp; defense_down 0pp; attack_down 0pp.
**AI:** aggro/leash/patrol (cells), max existing assist, assist radius (cells), assist ICD(s) = 5/10/2.5/0/0/0; Kẻ địch <2 ô thì lùi hợp lệ về3–4 ô, không teleport. No spawn/teleport/reward on retreat. 
**Basic exact ref** `tmb.monster.skill.u_hon.basic`: reach/base interval/windup/recovery/ATK ratio/element = 3.5/1.9/0.45/0.35/0.85/nether. Source basic not assumed equal.
**Signature refs:** `tmb.monster.skill.u_hon.signature`. U Mạch Hấp Linh: đơn tầm5, báo1.05s, 1.20 ATK Âm, heal25% HP loss thực của chiêu ≤missingHP, CD12s recovery .35s; không heal từ shield/overkill/DoT/miss.
**Trait and counterplay:** Không phase/miễn nhiễm; chưa có direct loot. Áp sát/ngắt hợp lệ, không tự gán Dương khắc Âm.
**Art/telegraph:** Lõi sáng, sợi hút linh có điểm đầu/cuối, hit/miss khác nhau. (design only).
**Reward source:** HOLD direct; no activation or invented loot. [Reverse loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Actual geometry/route/typed CC/AI, reward/replay/phase latches not yet verified in Godot.

### Huyết Lang Đầu Đàn — `huyet_lang_dau_dan`
血狼頭領 · elite/yeu_thu/yeu_thu · fire · anchor R1.3 (Lv3).
**Provenance:** NPS wolf: tiếng hú, bầy; huyết mạch Hỏa sáng tạo.
**Morphology:** Sói đỏ sẫm, bờm ember; dài1.6 cao1 bán kính.48.
**Ecology:** Tinh anh bầy ở khe đá/cốc, bảo vệ đồng loại hiện hữu.
**Source locations:** bach_thach_khe R1.3 (Lv3) finite legacy; hac_phong_coc R1.6 (Lv6) finite legacy.
**Candidate camps:** hunt_r01/c08/1@R1.3 (Lv3); hunt_r01/c09/2@R1.3 (Lv3); hunt_r01/c10/1@R1.3 (Lv3); hunt_r02/c08/1@R1.3 (Lv3); hunt_r02/c09/2@R1.3 (Lv3); hunt_r02/c10/1@R1.3 (Lv3) (logical only).

| Location/status | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| Bạch Thạch Khê SOURCE formula | R1.3 (Lv3) | 224.4997/25.31085/16.58526 | 299.3329/30.86689/18.84689 | 419.0661/36.42292/21.10852 | 583.6992/43.21364/23.93555 | 808.1989/50.93036/27.32799 |
| Hắc Phong Cốc SOURCE formula | R1.6 (Lv6) | 245.3169/27.65784/18.12316 | 327.0892/33.72908/20.5945 | 457.9249/39.80031/23.06584 | 637.8239/47.22071/26.15502 | 883.1408/55.65298/29.86203 |
| D16 historical candidate | R1.3 (Lv3) | 299.3329/30.86689/18.84689 | 335.2529/32.7189/19.78923 | 377.1595/34.57091/20.73158 | 425.0528/36.42292/21.86239 | 478.9327/38.58361/22.9932 |

| Secondary stat raw | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| move_speed | 1 | 1 | 1.12 |
| attack_speed | 0 | 0 | 0.06 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.05 | 0.05 | 0.07 |
| crit_damage | 1.5 | 1.5 | 1.65 |
| crit_resistance | 0 | 0 | 0.04 |
| defense_penetration | 0 | 0 | 0.02 |
| effect_hit | 0 | 0 | 0.04 |
| effect_resistance | 0 | 0 | 0.06 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Elemental resistance | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| metal | 0% | 0% | 0% |
| wood | 0% | 0% | 5% |
| water | 0% | 0% | 0% |
| fire | 0% | 22% | 25% |
| earth | 0% | 0% | 5% |
| lightning | 0% | 0% | 0% |
| wind | 0% | 0% | 5% |
| ice | 0% | 0% | 0% |
| yang | 0% | 0% | 0% |
| nether | 0% | 0% | 5% |

**12 typed resistance bonuses (pp, NEW, all immunity false):** stun 12pp; root 10pp; slow 10pp; freeze 0pp; silence 5pp; poison 5pp; burn 15pp; knockback 10pp; taunt 10pp; mark 5pp; defense_down 0pp; attack_down 0pp.
**AI:** aggro/leash/patrol (cells), max existing assist, assist radius (cells), assist ICD(s) = 6/13/3.5/2/5/20; Không rút theo HP; mất ally tự đánh. No spawn/teleport/reward on retreat. 
**Basic exact ref** `tmb.monster.skill.huyet_lang_dau_dan.basic`: reach/base interval/windup/recovery/ATK ratio/element = 1.9/1.85/0.38/0.4/1.05/physical. Source basic not assumed equal.
**Signature refs:** `tmb.monster.skill.huyet_lang_dau_dan.signature`. Huyết Khiếu: ≥1 Thanh/Huyết Lang hợp lệ R5, báo1.1s, ATK+18%/5s, CD15s recovery .5s; cùng bucket Lang Quần Khiếu, không tự buff, p100% ally hợp lệ.
**Trait and counterplay:** 55% HP một lần/life báo1.2s, ATK+20%/5s ally R5; nếu không ally bỏ hiệu ứng. Thủy khắc Hỏa, ngắt hú/hạ đầu đàn.
**Art/telegraph:** Hú, ember đỏ, biểu tượng buff riêng, không spawn. (design only).
**Reward source:** Bạch Thạch Khê: thanh_thiet ×2, tinh_lang_bi ×2, tu_van_thao ×2, rare huyen_thiet; Hắc Phong Cốc: tinh_lang_bi ×2, yeu_dan ×2, rare huyen_thiet (finite regional base, NOT per-monster drop; existing claim/difficulty source). [Reverse loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Actual geometry/route/typed CC/AI, reward/replay/phase latches not yet verified in Godot.

### Hắc Lang Vương — `hac_lang_vuong`
黑狼王 · boss/yeu_thu/yeu_thu · nether · anchor R1.6 (Lv6).
**Provenance:** NPS wolf + motif Yêu Vương tu tiên, identity legacy riêng, không phải Xích Viêm Lang Vương.
**Morphology:** Sói lớn đen, bờm âm khí, dài2.15 cao1.35 bán kính.68.
**Ecology:** Lãnh địa encounter legacy, không trùng named origin hoặc reward.
**Source locations:** thanh_truc_lam R1.1 (Lv1) finite legacy; bach_thach_khe R1.3 (Lv3) finite legacy; hac_phong_coc R1.6 (Lv6) finite legacy.
**Candidate camps:** none (logical only).

| Location/status | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| Thanh Trúc Lâm SOURCE formula | R1.1 (Lv1) | 409.6875/28.1957/19.7296 | 546.25/34.385/22.42 | 764.75/40.5743/25.1104 | 1065.187/48.139/28.4734 | 1474.875/56.73525/32.509 |
| Bạch Thạch Khê SOURCE formula | R1.3 (Lv3) | 434.6375/29.91282/20.93113 | 579.5166/36.47905/23.78538 | 811.3233/43.04527/26.63962 | 1130.057/51.07067/30.20743 | 1564.695/60.19043/34.4888 |
| Hắc Phong Cốc SOURCE formula | R1.6 (Lv6) | 474.9401/32.68654/22.87201 | 633.2535/39.86164/25.99092 | 886.5548/47.03673/29.10984 | 1234.844/55.80629/33.00847 | 1709.784/65.7717/37.68684 |
| D16 historical candidate | R1.6 (Lv6) | 633.2535/39.86164/25.99093 | 709.2439/42.25334/27.29047 | 797.8994/44.64504/28.59002 | 899.2199/47.03673/30.14947 | 1013.206/49.82705/31.70893 |

| Secondary stat raw | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| move_speed | 1 | 1 | 1.02 |
| attack_speed | 0 | 0 | 0 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.05 | 0.05 | 0.08 |
| crit_damage | 1.5 | 1.5 | 1.65 |
| crit_resistance | 0 | 0 | 0.1 |
| defense_penetration | 0 | 0 | 0.04 |
| effect_hit | 0 | 0 | 0.05 |
| effect_resistance | 0 | 0 | 0.12 |
| damage_reduction | 0 | 0 | 0.02 |
| lifesteal | 0 | 0 | 0.03 |
| lifesteal_reduction | 0 | 0 | 0 |

| Elemental resistance | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| metal | 0% | 0% | 5% |
| wood | 0% | 0% | 0% |
| water | 0% | 0% | 0% |
| fire | 0% | 0% | 0% |
| earth | 0% | 0% | 8% |
| lightning | 0% | 0% | 0% |
| wind | 0% | 0% | 10% |
| ice | 0% | 0% | 0% |
| yang | 0% | 0% | 0% |
| nether | 0% | 15% | 28% |

**12 typed resistance bonuses (pp, NEW, all immunity false):** stun 20pp; root 15pp; slow 20pp; freeze 10pp; silence 15pp; poison 10pp; burn 0pp; knockback 25pp; taunt 15pp; mark 10pp; defense_down 5pp; attack_down 5pp.
**AI:** aggro/leash/patrol (cells), max existing assist, assist radius (cells), assist ICD(s) = 7/15/4/1/5/20; Giữ lãnh địa; retreat không reset life/phase. No spawn/teleport/reward on retreat. 
**Basic exact ref** `tmb.monster.skill.hac_lang_vuong.basic`: reach/base interval/windup/recovery/ATK ratio/element = 2.25/2/0.5/0.6/1.1/physical. Source basic not assumed equal.
**Signature refs:** `tmb.monster.skill.hac_lang_vuong.signature`, `tmb.monster.skill.hac_lang_vuong.domain`. Hắc Nguyệt Trảo: quạt100° R4 khóa hướng, báo1s, 1.65 ATK Âm, đẩy1 ô p75%, CD9s recovery .65s. Domain ref U Vực Tỏa Lang: tâm tầm7 R3, báo1.8s, 1.60 ATK Âm, slow25%/2s p80%, CD20s recovery .7s.
**Trait and counterplay:** 55% HP mở ưu tiên domain một lần/life; không buff chung/summon. Âm trung tính; đánh sườn, rời vòng.
**Art/telegraph:** Trảo cong tím đen, vòng domain biên cố định, phase rõ. (design only).
**Reward source:** Thanh Trúc Lâm: linh_moc ×3, thanh_thiet ×1, thanh_linh_thao ×1, rare linh_tuy; Bạch Thạch Khê: thanh_thiet ×2, tinh_lang_bi ×2, tu_van_thao ×2, rare huyen_thiet; Hắc Phong Cốc: tinh_lang_bi ×2, yeu_dan ×2, rare huyen_thiet (finite regional base, NOT per-monster drop; existing claim/difficulty source). [Reverse loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Actual geometry/route/typed CC/AI, reward/replay/phase latches not yet verified in Godot.

### Thiết Bối Hùng — `thiet_boi_hung`
鐵背熊 · normal/yeu_thu/yeu_thu · metal · anchor R2.1 (Lv11).
**Provenance:** ADW Ursus thibetanus: gấu núi, thường đơn độc, có thể đánh bằng chân trước; giáp Kim hư cấu.
**Morphology:** Gấu đen bản giáp sắt lưng; dài1.75 cao1.25 bán kính.58.
**Ecology:** Vách đá Linh Vụ Sơn; route finite R2, ordinary material rỗng.
**Source locations:** hunt_r02 R2.1 (Lv11) finite R24.
**Candidate camps:** hunt_r02/c01/1@R2.1 (Lv11); hunt_r02/c02/2@R2.1 (Lv11); hunt_r02/c03/1@R2.1 (Lv11); hunt_r02/c04/2@R2.1 (Lv11); hunt_r02/c05/1@R2.1 (Lv11); hunt_r02/c06/2@R2.1 (Lv11); hunt_r02/c07/1@R2.1 (Lv11); hunt_r02/c08/2@R2.1 (Lv11); hunt_r02/c09/1@R2.1 (Lv11); hunt_r02/c10/2@R2.1 (Lv11) (logical only).

| Location/status | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| Linh Vụ Sơn SOURCE R24 | R2.1 (Lv11) | 450.6563/23.6808/56.82187 | 504.735/25.10165/59.66297 | 567.8269/26.5225/62.50406 | 639.9319/27.94334/65.91338 | 721.05/29.601/69.32269 |

| Secondary stat raw | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| move_speed | 0.92 | 0.92 | 0.92 |
| attack_speed | -0.07 | -0.07 | -0.07 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.045 | 0.045 | 0.045 |
| crit_damage | 1.6 | 1.6 | 1.6 |
| crit_resistance | 0.02 | 0.02 | 0.02 |
| defense_penetration | 0 | 0 | 0 |
| effect_hit | 0 | 0 | 0 |
| effect_resistance | 0.03 | 0.03 | 0.03 |
| damage_reduction | 0.04 | 0.04 | 0.04 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Elemental resistance | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| metal | 15% | 15% | 24% |
| wood | 0% | 0% | 5% |
| water | 0% | 0% | 0% |
| fire | 0% | 0% | 0% |
| earth | 0% | 0% | 12% |
| lightning | 0% | 0% | 5% |
| wind | 0% | 0% | 0% |
| ice | 0% | 0% | 5% |
| yang | 0% | 0% | 0% |
| nether | 0% | 0% | 0% |

**12 typed resistance bonuses (pp, NEW, all immunity false):** stun 15pp; root 10pp; slow 10pp; freeze 5pp; silence 5pp; poison 10pp; burn 0pp; knockback 30pp; taunt 5pp; mark 0pp; defense_down 0pp; attack_down 5pp.
**AI:** aggro/leash/patrol (cells), max existing assist, assist radius (cells), assist ICD(s) = 4.8/11/2.5/0/0/0; Guard trước burst, không rút trừ leash. No spawn/teleport/reward on retreat. 
**Basic exact ref** `tmb.monster.skill.thiet_boi_hung.basic`: reach/base interval/windup/recovery/ATK ratio/element = 1.95/1.9/0.48/0.5/1/physical. Source basic not assumed equal.
**Signature refs:** `tmb.monster.skill.thiet_boi_hung.signature`. Kim Bối Phản Thế: thấy cast nặng hoặc forecast loss≥15% Hmax/3s, báo .9s, shield24% Hmax/3s, CD12s recovery .35s; p100% legal. Không phản damage tự động.
**Trait and counterplay:** Leader R2 key riêng, không nhân tier/trait hai lần. Hỏa khắc Kim, phá/chờ khiên, shred khác shield.
**Art/telegraph:** Đứng hai chân, giáp khép, kim văn hổ phách. (design only).
**Reward source:** Linh Vụ Sơn: no ordinary material rows; gear/commission existing receipt separate. [Reverse loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Actual geometry/route/typed CC/AI, reward/replay/phase latches not yet verified in Godot.

### Bích Thủy Xà — `bich_thuy_xa`
碧水蛇 · normal/yeu_thu/thuy_yeu · water · anchor R2.9 (Lv19).
**Provenance:** Nam Sơn Kinh Hổ Giao thủy vực: motif sinh cảnh, không đồng nhất loài cá đuôi rắn; Bích Thủy Xà original.
**Morphology:** Rắn ngọc thân1.9 ô, cao đầu .58, bán kính .43.
**Ecology:** Bờ nước/đá ẩm Linh Vụ Sơn, source R2.9 cùng gấu R2.1; không water-nav mới.
**Source locations:** hunt_r02 R2.9 (Lv19) finite R24.
**Candidate camps:** hunt_r02/c01/2@R2.9 (Lv19); hunt_r02/c02/1@R2.9 (Lv19); hunt_r02/c03/2@R2.9 (Lv19); hunt_r02/c04/1@R2.9 (Lv19); hunt_r02/c05/2@R2.9 (Lv19); hunt_r02/c06/1@R2.9 (Lv19); hunt_r02/c07/2@R2.9 (Lv19); hunt_r02/c08/1@R2.9 (Lv19); hunt_r02/c09/2@R2.9 (Lv19); hunt_r02/c10/1@R2.9 (Lv19) (logical only).

| Location/status | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| Linh Vụ Sơn SOURCE R24 | R2.9 (Lv19) | 357.4192/48.45852/27.00501 | 400.3095/51.36603/28.35525 | 450.3482/54.27354/29.7055 | 507.5352/57.18105/31.3258 | 571.8707/60.57314/32.94611 |

| Secondary stat raw | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| move_speed | 0.8 | 0.8 | 0.95 |
| attack_speed | -0.14 | -0.14 | -0.08 |
| cast_speed | 0 | 0 | 0.02 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.03 | 0.03 | 0.04 |
| crit_damage | 1.5 | 1.5 | 1.55 |
| crit_resistance | 0.02 | 0.02 | 0 |
| defense_penetration | 0 | 0 | 0.03 |
| effect_hit | 0 | 0 | 0.04 |
| effect_resistance | 0.03 | 0.03 | 0.03 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Elemental resistance | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| metal | 0% | 0% | 0% |
| wood | 0% | 0% | 5% |
| water | 15% | 15% | 25% |
| fire | 0% | 0% | 8% |
| earth | 0% | 0% | 0% |
| lightning | 0% | 0% | 0% |
| wind | 0% | 0% | 0% |
| ice | 0% | 0% | 12% |
| yang | 0% | 0% | 0% |
| nether | 0% | 0% | 0% |

**12 typed resistance bonuses (pp, NEW, all immunity false):** stun 5pp; root 5pp; slow 15pp; freeze 10pp; silence 0pp; poison 18pp; burn 8pp; knockback 5pp; taunt 0pp; mark 0pp; defense_down 0pp; attack_down 0pp.
**AI:** aggro/leash/patrol (cells), max existing assist, assist radius (cells), assist ICD(s) = 4.8/10/2.5/0/0/0; Sau bắn lùi1.5 ô nếu an toàn; HP≤15% rút một lần/life có đường. No spawn/teleport/reward on retreat. 
**Basic exact ref** `tmb.monster.skill.bich_thuy_xa.basic`: reach/base interval/windup/recovery/ATK ratio/element = 1.65/1.85/0.35/0.35/1/physical. Source basic not assumed equal.
**Signature refs:** `tmb.monster.skill.bich_thuy_xa.signature`. Bích Xà Thủy Tiễn: đơn projectile tầm5, báo .85s, tốc8 ô/s, 1.25 ATK Thủy, slow25%/2s p80%, CD9s recovery .35s. Lùi sau release, không tạo hit khi lùi.
**Trait and counterplay:** Không mặc định độc vì Thủy. Thổ khắc Thủy, áp sát sau bắn/root hợp lệ.
**Art/telegraph:** Cuộn thân, vảy xanh, đầu đạn nước, chạm/trượt đọc rõ. (design only).
**Reward source:** Linh Vụ Sơn: no ordinary material rows; gear/commission existing receipt separate. [Reverse loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Actual geometry/route/typed CC/AI, reward/replay/phase latches not yet verified in Godot.

### Xích Diễm Báo — `xich_diem_bao`
赤焰豹 · normal/yeu_thu/yeu_thu · fire · anchor R3.4 (Lv24).
**Provenance:** ADW Panthera pardus: đơn độc, phục kích/vồ, lãnh địa; Hỏa là sáng tạo.
**Morphology:** Báo cam đỏ đốm than, dài1.5 cao.9 bán kính.44.
**Ecology:** Rìa cây đá khô Bích Thủy Đàm, không sống dưới nước; map hiện một loài thường.
**Source locations:** hunt_r03 R3.4 (Lv24) finite R24.
**Candidate camps:** hunt_r03/c01/1@R3.4 (Lv24); hunt_r03/c01/2@R3.4 (Lv24); hunt_r03/c02/1@R3.4 (Lv24); hunt_r03/c02/2@R3.4 (Lv24); hunt_r03/c03/1@R3.4 (Lv24); hunt_r03/c03/2@R3.4 (Lv24); hunt_r03/c04/1@R3.4 (Lv24); hunt_r03/c04/2@R3.4 (Lv24); hunt_r03/c05/1@R3.4 (Lv24); hunt_r03/c05/2@R3.4 (Lv24); hunt_r03/c06/1@R3.4 (Lv24); hunt_r03/c06/2@R3.4 (Lv24); hunt_r03/c07/1@R3.4 (Lv24); hunt_r03/c07/2@R3.4 (Lv24); hunt_r03/c08/1@R3.4 (Lv24); hunt_r03/c08/2@R3.4 (Lv24); hunt_r03/c09/1@R3.4 (Lv24); hunt_r03/c09/2@R3.4 (Lv24); hunt_r03/c10/1@R3.4 (Lv24); hunt_r03/c10/2@R3.4 (Lv24) (logical only).

| Location/status | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| Bích Thủy Đàm SOURCE R24 | R3.4 (Lv24) | 309.2995/83.96973/30.52298 | 346.4155/89.00791/32.04913 | 389.7174/94.04609/33.57528 | 439.2053/99.08428/35.40666 | 494.8792/104.9622/37.23804 |

| Secondary stat raw | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| move_speed | 1.04 | 1.04 | 1.18 |
| attack_speed | 0 | 0 | 0.06 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.06 | 0.06 | 0.08 |
| crit_damage | 1.7 | 1.7 | 1.7 |
| crit_resistance | 0.02 | 0.02 | 0.02 |
| defense_penetration | 0.04 | 0.04 | 0.05 |
| effect_hit | 0 | 0 | 0.03 |
| effect_resistance | 0.03 | 0.03 | 0.03 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Elemental resistance | SOURCE | historical D16 | NEW OPEN |
|---|---:|---:|---:|
| metal | 0% | 0% | 0% |
| wood | 0% | 0% | 5% |
| water | 0% | 0% | 0% |
| fire | 15% | 15% | 26% |
| earth | 0% | 0% | 5% |
| lightning | 0% | 0% | 0% |
| wind | 0% | 0% | 8% |
| ice | 0% | 0% | 0% |
| yang | 0% | 0% | 0% |
| nether | 0% | 0% | 0% |

**12 typed resistance bonuses (pp, NEW, all immunity false):** stun 8pp; root 5pp; slow 18pp; freeze 0pp; silence 0pp; poison 5pp; burn 15pp; knockback 5pp; taunt 0pp; mark 0pp; defense_down 0pp; attack_down 0pp.
**AI:** aggro/leash/patrol (cells), max existing assist, assist radius (cells), assist ICD(s) = 6.5/13/3.5/0/0/0; HP≤15% rút một lần/life nếu có đường, không reset. No spawn/teleport/reward on retreat. 
**Basic exact ref** `tmb.monster.skill.xich_diem_bao.basic`: reach/base interval/windup/recovery/ATK ratio/element = 1.75/2.05/0.32/0.4/1.05/physical. Source basic not assumed equal.
**Signature refs:** `tmb.monster.skill.xich_diem_bao.signature`. Xích Diễm Phốc: HP% thấp nhất hợp lệ tầm5, báo .85s, lướt tối đa3 ô có đường, 1.65 ATK Hỏa, burn tổng .45 ATK/3s p75% (3×.15, không crit/proc), CD10s recovery .4s; out-of-range miss.
**Trait and counterplay:** Leader R3 composite riêng. Thủy khắc Hỏa, bảo hộ hậu tuyến/ngắt trước lao.
**Art/telegraph:** Ép thân trước vồ, đốm đỏ, ember theo đường thật. (design only).
**Reward source:** Bích Thủy Đàm: tmb.monster.material.r03.essence ×1 10%; tmb.monster.material.r03.bone ×1 35%; gear/commission existing receipt separate. [Reverse loot/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Actual geometry/route/typed CC/AI, reward/replay/phase latches not yet verified in Godot.

## 6. Numeric and adversarial review
360 checks executed: finite secondary fields, resistance bounds and basic occupancy per card; 75 source legacy triples matched. Example Trúc Thử proposed Kim resist0%, Kim hits Mộc raw100×1.25=125; Mộc raw100×.85=85; Thổ against Mộc weak factor.8 and Thổ resist5% →76. Nham Giáp Thú Mộc strong with Mộc resist0→125; Thổ same with resist25%→75. Hắc Lang stun base75% + attacker hit3pp − Nham generic8pp − stun20pp=50%. Arithmetic only, not stochastic/combat/gear/earnings proof. 
Risk: 22 no-direct routes; cross-realm candidate elite must not be activated; 12 local leader signature missing; cap3 native; current R2 floor gap; R3 lack of roster; current continuous slot levels not independently extracted; typed consumer, collision/nav, spell occupancy, phase persistence/Save and actual counterplay pending. No global weather simulation/new source/loot/gear/economy/EXP/population. No R1–R3 gameplay approval.

## 7. All 600 historical logical camp rows, filtered E03=A
768 in-scope references, 0 excluded; these are not physical topology, spawn authorization or approved level distribution. Actual finite floor by §3, no historical timer adopted. 

| Camp exact key | Zone | Normal candidate anchor level | Elite candidate anchor level | Boss possibility historical only |
|---|---|---|---|---|
| hunt_r01/c01/1 | Rìa an toàn | Trúc Thử R1.1 (Lv1) | — | no |
| hunt_r01/c01/2 | Rìa an toàn | Thanh Lang R1.1 (Lv1) | — | no |
| hunt_r01/c02/1 | Lối tuần tra | Thanh Lang R1.1 (Lv1) | — | no |
| hunt_r01/c02/2 | Lối tuần tra | Hắc Lang R1.1 (Lv1) | — | no |
| hunt_r01/c03/1 | Vùng kiếm ăn | Hắc Lang R1.1 (Lv1) | — | no |
| hunt_r01/c03/2 | Vùng kiếm ăn | U Hồn R1.3 (Lv3) | — | no |
| hunt_r01/c04/1 | Bãi nguyên liệu | U Hồn R1.3 (Lv3) | — | no |
| hunt_r01/c04/2 | Bãi nguyên liệu | Trúc Thử R1.1 (Lv1) | — | no |
| hunt_r01/c05/1 | Hốc xương / tinh chất | Trúc Thử R1.1 (Lv1) | — | no |
| hunt_r01/c05/2 | Hốc xương / tinh chất | Thanh Lang R1.1 (Lv1) | — | no |
| hunt_r01/c06/1 | Điểm thu thập | Thanh Lang R1.1 (Lv1) | — | no |
| hunt_r01/c06/2 | Điểm thu thập | Hắc Lang R1.1 (Lv1) | — | no |
| hunt_r01/c07/1 | Vùng phục kích | Hắc Lang R1.1 (Lv1) | — | no |
| hunt_r01/c07/2 | Vùng phục kích | U Hồn R1.3 (Lv3) | — | no |
| hunt_r01/c08/1 | Lãnh địa tinh anh | U Hồn R1.3 (Lv3) | Huyết Lang Đầu Đàn R1.3 (Lv3) | no |
| hunt_r01/c08/2 | Lãnh địa tinh anh | Trúc Thử R1.1 (Lv1) | Nham Giáp Thú R1.1 (Lv1) | no |
| hunt_r01/c09/1 | Di tích biến dị | Trúc Thử R1.1 (Lv1) | Nham Giáp Thú R1.1 (Lv1) | no |
| hunt_r01/c09/2 | Di tích biến dị | Thanh Lang R1.1 (Lv1) | Huyết Lang Đầu Đàn R1.3 (Lv3) | no |
| hunt_r01/c10/1 | Biên giới Boss | Thanh Lang R1.1 (Lv1) | Huyết Lang Đầu Đàn R1.3 (Lv3) | candidate |
| hunt_r01/c10/2 | Biên giới Boss | Hắc Lang R1.1 (Lv1) | Nham Giáp Thú R1.1 (Lv1) | candidate |
| hunt_r02/c01/1 | Rìa an toàn | Thiết Bối Hùng R2.1 (Lv11) | — | no |
| hunt_r02/c01/2 | Rìa an toàn | Bích Thủy Xà R2.9 (Lv19) | — | no |
| hunt_r02/c02/1 | Lối tuần tra | Bích Thủy Xà R2.9 (Lv19) | — | no |
| hunt_r02/c02/2 | Lối tuần tra | Thiết Bối Hùng R2.1 (Lv11) | — | no |
| hunt_r02/c03/1 | Vùng kiếm ăn | Thiết Bối Hùng R2.1 (Lv11) | — | no |
| hunt_r02/c03/2 | Vùng kiếm ăn | Bích Thủy Xà R2.9 (Lv19) | — | no |
| hunt_r02/c04/1 | Bãi nguyên liệu | Bích Thủy Xà R2.9 (Lv19) | — | no |
| hunt_r02/c04/2 | Bãi nguyên liệu | Thiết Bối Hùng R2.1 (Lv11) | — | no |
| hunt_r02/c05/1 | Hốc xương / tinh chất | Thiết Bối Hùng R2.1 (Lv11) | — | no |
| hunt_r02/c05/2 | Hốc xương / tinh chất | Bích Thủy Xà R2.9 (Lv19) | — | no |
| hunt_r02/c06/1 | Điểm thu thập | Bích Thủy Xà R2.9 (Lv19) | — | no |
| hunt_r02/c06/2 | Điểm thu thập | Thiết Bối Hùng R2.1 (Lv11) | — | no |
| hunt_r02/c07/1 | Vùng phục kích | Thiết Bối Hùng R2.1 (Lv11) | — | no |
| hunt_r02/c07/2 | Vùng phục kích | Bích Thủy Xà R2.9 (Lv19) | — | no |
| hunt_r02/c08/1 | Lãnh địa tinh anh | Bích Thủy Xà R2.9 (Lv19) | Huyết Lang Đầu Đàn R1.3 (Lv3) | no |
| hunt_r02/c08/2 | Lãnh địa tinh anh | Thiết Bối Hùng R2.1 (Lv11) | Nham Giáp Thú R1.1 (Lv1) | no |
| hunt_r02/c09/1 | Di tích biến dị | Thiết Bối Hùng R2.1 (Lv11) | Nham Giáp Thú R1.1 (Lv1) | no |
| hunt_r02/c09/2 | Di tích biến dị | Bích Thủy Xà R2.9 (Lv19) | Huyết Lang Đầu Đàn R1.3 (Lv3) | no |
| hunt_r02/c10/1 | Biên giới Boss | Bích Thủy Xà R2.9 (Lv19) | Huyết Lang Đầu Đàn R1.3 (Lv3) | candidate |
| hunt_r02/c10/2 | Biên giới Boss | Thiết Bối Hùng R2.1 (Lv11) | Nham Giáp Thú R1.1 (Lv1) | candidate |
| hunt_r03/c01/1 | Rìa an toàn | Xích Diễm Báo R3.4 (Lv24) | — | no |
| hunt_r03/c01/2 | Rìa an toàn | Xích Diễm Báo R3.4 (Lv24) | — | no |
| hunt_r03/c02/1 | Lối tuần tra | Xích Diễm Báo R3.4 (Lv24) | — | no |
| hunt_r03/c02/2 | Lối tuần tra | Xích Diễm Báo R3.4 (Lv24) | — | no |
| hunt_r03/c03/1 | Vùng kiếm ăn | Xích Diễm Báo R3.4 (Lv24) | — | no |
| hunt_r03/c03/2 | Vùng kiếm ăn | Xích Diễm Báo R3.4 (Lv24) | — | no |
| hunt_r03/c04/1 | Bãi nguyên liệu | Xích Diễm Báo R3.4 (Lv24) | — | no |
| hunt_r03/c04/2 | Bãi nguyên liệu | Xích Diễm Báo R3.4 (Lv24) | — | no |
| hunt_r03/c05/1 | Hốc xương / tinh chất | Xích Diễm Báo R3.4 (Lv24) | — | no |
| hunt_r03/c05/2 | Hốc xương / tinh chất | Xích Diễm Báo R3.4 (Lv24) | — | no |
| hunt_r03/c06/1 | Điểm thu thập | Xích Diễm Báo R3.4 (Lv24) | — | no |
| hunt_r03/c06/2 | Điểm thu thập | Xích Diễm Báo R3.4 (Lv24) | — | no |
| hunt_r03/c07/1 | Vùng phục kích | Xích Diễm Báo R3.4 (Lv24) | — | no |
| hunt_r03/c07/2 | Vùng phục kích | Xích Diễm Báo R3.4 (Lv24) | — | no |
| hunt_r03/c08/1 | Lãnh địa tinh anh | Xích Diễm Báo R3.4 (Lv24) | Hàn Sương Hồ R4.7 (Lv37) | no |
| hunt_r03/c08/2 | Lãnh địa tinh anh | Xích Diễm Báo R3.4 (Lv24) | Hàn Sương Hồ R4.7 (Lv37) | no |
| hunt_r03/c09/1 | Di tích biến dị | Xích Diễm Báo R3.4 (Lv24) | Hàn Sương Hồ R4.7 (Lv37) | no |
| hunt_r03/c09/2 | Di tích biến dị | Xích Diễm Báo R3.4 (Lv24) | Hàn Sương Hồ R4.7 (Lv37) | no |
| hunt_r03/c10/1 | Biên giới Boss | Xích Diễm Báo R3.4 (Lv24) | Hàn Sương Hồ R4.7 (Lv37) | candidate |
| hunt_r03/c10/2 | Biên giới Boss | Xích Diễm Báo R3.4 (Lv24) | Hàn Sương Hồ R4.7 (Lv37) | candidate |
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
| hunt_r04/c10/1 | Biên giới Boss | Bích Nhãn Toan Nghê R4.10 (Lv40) | Hàn Sương Hồ R4.7 (Lv37) | candidate |
| hunt_r04/c10/2 | Biên giới Boss | Bích Nhãn Toan Nghê R4.10 (Lv40) | Hàn Sương Hồ R4.7 (Lv37) | candidate |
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
| hunt_r05/c10/1 | Biên giới Boss | Bạch Hổ Trấn Vực R5.2 (Lv42) | Đăng Hồn Quỷ R5.7 (Lv47) | candidate |
| hunt_r05/c10/2 | Biên giới Boss | Bạch Hổ Trấn Vực R5.2 (Lv42) | Hồ Yêu Mị Sư R5.8 (Lv48) | candidate |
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
| hunt_r06/c10/1 | Biên giới Boss | Cốt Giáp Ma Tướng R6.9 (Lv59) | Phù Văn Thạch Linh R6.8 (Lv58) | candidate |
| hunt_r06/c10/2 | Biên giới Boss | Cốt Giáp Ma Tướng R6.9 (Lv59) | Phù Văn Thạch Linh R6.8 (Lv58) | candidate |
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
| hunt_r07/c10/1 | Biên giới Boss | Vô Đầu Quỷ Tướng R7.3 (Lv63) | Phù Văn Thạch Linh R6.8 (Lv58) | candidate |
| hunt_r07/c10/2 | Biên giới Boss | Ảnh Dực Ma Sát R7.2 (Lv62) | Phù Văn Thạch Linh R6.8 (Lv58) | candidate |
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
| hunt_r08/c10/1 | Biên giới Boss | Hắc Lân Ngư Yêu R8.5 (Lv75) | Hàn Dực Yêu Nga R8.9 (Lv79) | candidate |
| hunt_r08/c10/2 | Biên giới Boss | Hắc Lân Ngư Yêu R8.5 (Lv75) | Hàn Dực Yêu Nga R8.9 (Lv79) | candidate |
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
| hunt_r09/c10/1 | Biên giới Boss | Kim Vũ Ưng R9.5 (Lv85) | Hàn Dực Yêu Nga R8.9 (Lv79) | candidate |
| hunt_r09/c10/2 | Biên giới Boss | Kim Vũ Ưng R9.5 (Lv85) | Hàn Dực Yêu Nga R8.9 (Lv79) | candidate |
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
| hunt_r10/c10/1 | Biên giới Boss | Bạch Cốt Cửu Anh R10.9 (Lv99) | Dạ Du Quỷ R10.9 (Lv99) | candidate |
| hunt_r10/c10/2 | Biên giới Boss | Bạch Cốt Cửu Anh R10.9 (Lv99) | Hắc Liên Ma Nữ R10.8 (Lv98) | candidate |
| hunt_r11/c01/1 | Rìa an toàn | U Minh Miêu R11.1 (Lv101) | — | no |
| hunt_r11/c01/2 | Rìa an toàn | U Minh Miêu R11.1 (Lv101) | — | no |
| hunt_r11/c02/1 | Lối tuần tra | U Minh Miêu R11.1 (Lv101) | — | no |
| hunt_r11/c02/2 | Lối tuần tra | U Minh Miêu R11.1 (Lv101) | — | no |
| hunt_r11/c03/1 | Vùng kiếm ăn | U Minh Miêu R11.1 (Lv101) | — | no |
| hunt_r11/c03/2 | Vùng kiếm ăn | U Minh Miêu R11.1 (Lv101) | — | no |
| hunt_r11/c04/1 | Bãi nguyên liệu | U Minh Miêu R11.1 (Lv101) | — | no |
| hunt_r11/c04/2 | Bãi nguyên liệu | U Minh Miêu R11.1 (Lv101) | — | no |
| hunt_r11/c05/1 | Hốc xương / tinh chất | U Minh Miêu R11.1 (Lv101) | — | no |
| hunt_r11/c05/2 | Hốc xương / tinh chất | U Minh Miêu R11.1 (Lv101) | — | no |
| hunt_r11/c06/1 | Điểm thu thập | U Minh Miêu R11.1 (Lv101) | — | no |
| hunt_r11/c06/2 | Điểm thu thập | U Minh Miêu R11.1 (Lv101) | — | no |
| hunt_r11/c07/1 | Vùng phục kích | U Minh Miêu R11.1 (Lv101) | — | no |
| hunt_r11/c07/2 | Vùng phục kích | U Minh Miêu R11.1 (Lv101) | — | no |
| hunt_r11/c08/1 | Lãnh địa tinh anh | U Minh Miêu R11.1 (Lv101) | Huyền Vũ Trấn Hải R11.8 (Lv108) | no |
| hunt_r11/c08/2 | Lãnh địa tinh anh | U Minh Miêu R11.1 (Lv101) | Huyền Vũ Trấn Hải R11.8 (Lv108) | no |
| hunt_r11/c09/1 | Di tích biến dị | U Minh Miêu R11.1 (Lv101) | Huyền Vũ Trấn Hải R11.8 (Lv108) | no |
| hunt_r11/c09/2 | Di tích biến dị | U Minh Miêu R11.1 (Lv101) | Huyền Vũ Trấn Hải R11.8 (Lv108) | no |
| hunt_r11/c10/1 | Biên giới Boss | U Minh Miêu R11.1 (Lv101) | Huyền Vũ Trấn Hải R11.8 (Lv108) | candidate |
| hunt_r11/c10/2 | Biên giới Boss | U Minh Miêu R11.1 (Lv101) | Huyền Vũ Trấn Hải R11.8 (Lv108) | candidate |
| hunt_r12/c01/1 | Rìa an toàn | Liệt Hỏa Sư R12.4 (Lv114) | — | no |
| hunt_r12/c01/2 | Rìa an toàn | Liệt Hỏa Sư R12.4 (Lv114) | — | no |
| hunt_r12/c02/1 | Lối tuần tra | Liệt Hỏa Sư R12.4 (Lv114) | — | no |
| hunt_r12/c02/2 | Lối tuần tra | Liệt Hỏa Sư R12.4 (Lv114) | — | no |
| hunt_r12/c03/1 | Vùng kiếm ăn | Liệt Hỏa Sư R12.4 (Lv114) | — | no |
| hunt_r12/c03/2 | Vùng kiếm ăn | Liệt Hỏa Sư R12.4 (Lv114) | — | no |
| hunt_r12/c04/1 | Bãi nguyên liệu | Liệt Hỏa Sư R12.4 (Lv114) | — | no |
| hunt_r12/c04/2 | Bãi nguyên liệu | Liệt Hỏa Sư R12.4 (Lv114) | — | no |
| hunt_r12/c05/1 | Hốc xương / tinh chất | Liệt Hỏa Sư R12.4 (Lv114) | — | no |
| hunt_r12/c05/2 | Hốc xương / tinh chất | Liệt Hỏa Sư R12.4 (Lv114) | — | no |
| hunt_r12/c06/1 | Điểm thu thập | Liệt Hỏa Sư R12.4 (Lv114) | — | no |
| hunt_r12/c06/2 | Điểm thu thập | Liệt Hỏa Sư R12.4 (Lv114) | — | no |
| hunt_r12/c07/1 | Vùng phục kích | Liệt Hỏa Sư R12.4 (Lv114) | — | no |
| hunt_r12/c07/2 | Vùng phục kích | Liệt Hỏa Sư R12.4 (Lv114) | — | no |
| hunt_r12/c08/1 | Lãnh địa tinh anh | Liệt Hỏa Sư R12.4 (Lv114) | Băng Phách Lộc R12.7 (Lv117) | no |
| hunt_r12/c08/2 | Lãnh địa tinh anh | Liệt Hỏa Sư R12.4 (Lv114) | Băng Phách Lộc R12.7 (Lv117) | no |
| hunt_r12/c09/1 | Di tích biến dị | Liệt Hỏa Sư R12.4 (Lv114) | Băng Phách Lộc R12.7 (Lv117) | no |
| hunt_r12/c09/2 | Di tích biến dị | Liệt Hỏa Sư R12.4 (Lv114) | Băng Phách Lộc R12.7 (Lv117) | no |
| hunt_r12/c10/1 | Biên giới Boss | Liệt Hỏa Sư R12.4 (Lv114) | Băng Phách Lộc R12.7 (Lv117) | candidate |
| hunt_r12/c10/2 | Biên giới Boss | Liệt Hỏa Sư R12.4 (Lv114) | Băng Phách Lộc R12.7 (Lv117) | candidate |
| hunt_r13/c01/1 | Rìa an toàn | Hắc Vũ Yêu Tướng R13.9 (Lv129) | — | no |
| hunt_r13/c01/2 | Rìa an toàn | Hắc Vũ Yêu Tướng R13.9 (Lv129) | — | no |
| hunt_r13/c02/1 | Lối tuần tra | Hắc Vũ Yêu Tướng R13.9 (Lv129) | — | no |
| hunt_r13/c02/2 | Lối tuần tra | Hắc Vũ Yêu Tướng R13.9 (Lv129) | — | no |
| hunt_r13/c03/1 | Vùng kiếm ăn | Hắc Vũ Yêu Tướng R13.9 (Lv129) | — | no |
| hunt_r13/c03/2 | Vùng kiếm ăn | Hắc Vũ Yêu Tướng R13.9 (Lv129) | — | no |
| hunt_r13/c04/1 | Bãi nguyên liệu | Hắc Vũ Yêu Tướng R13.9 (Lv129) | — | no |
| hunt_r13/c04/2 | Bãi nguyên liệu | Hắc Vũ Yêu Tướng R13.9 (Lv129) | — | no |
| hunt_r13/c05/1 | Hốc xương / tinh chất | Hắc Vũ Yêu Tướng R13.9 (Lv129) | — | no |
| hunt_r13/c05/2 | Hốc xương / tinh chất | Hắc Vũ Yêu Tướng R13.9 (Lv129) | — | no |
| hunt_r13/c06/1 | Điểm thu thập | Hắc Vũ Yêu Tướng R13.9 (Lv129) | — | no |
| hunt_r13/c06/2 | Điểm thu thập | Hắc Vũ Yêu Tướng R13.9 (Lv129) | — | no |
| hunt_r13/c07/1 | Vùng phục kích | Hắc Vũ Yêu Tướng R13.9 (Lv129) | — | no |
| hunt_r13/c07/2 | Vùng phục kích | Hắc Vũ Yêu Tướng R13.9 (Lv129) | — | no |
| hunt_r13/c08/1 | Lãnh địa tinh anh | Hắc Vũ Yêu Tướng R13.9 (Lv129) | Băng Phách Lộc R12.7 (Lv117) | no |
| hunt_r13/c08/2 | Lãnh địa tinh anh | Hắc Vũ Yêu Tướng R13.9 (Lv129) | Băng Phách Lộc R12.7 (Lv117) | no |
| hunt_r13/c09/1 | Di tích biến dị | Hắc Vũ Yêu Tướng R13.9 (Lv129) | Băng Phách Lộc R12.7 (Lv117) | no |
| hunt_r13/c09/2 | Di tích biến dị | Hắc Vũ Yêu Tướng R13.9 (Lv129) | Băng Phách Lộc R12.7 (Lv117) | no |
| hunt_r13/c10/1 | Biên giới Boss | Hắc Vũ Yêu Tướng R13.9 (Lv129) | Băng Phách Lộc R12.7 (Lv117) | candidate |
| hunt_r13/c10/2 | Biên giới Boss | Hắc Vũ Yêu Tướng R13.9 (Lv129) | Băng Phách Lộc R12.7 (Lv117) | candidate |
| hunt_r14/c01/1 | Rìa an toàn | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c01/2 | Rìa an toàn | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c02/1 | Lối tuần tra | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c02/2 | Lối tuần tra | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c03/1 | Vùng kiếm ăn | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c03/2 | Vùng kiếm ăn | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c04/1 | Bãi nguyên liệu | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c04/2 | Bãi nguyên liệu | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c05/1 | Hốc xương / tinh chất | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c05/2 | Hốc xương / tinh chất | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c06/1 | Điểm thu thập | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c06/2 | Điểm thu thập | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c07/1 | Vùng phục kích | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c07/2 | Vùng phục kích | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c08/1 | Lãnh địa tinh anh | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c08/2 | Lãnh địa tinh anh | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c09/1 | Di tích biến dị | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c09/2 | Di tích biến dị | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | no |
| hunt_r14/c10/1 | Biên giới Boss | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | candidate |
| hunt_r14/c10/2 | Biên giới Boss | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | candidate |
| hunt_r15/c01/1 | Rìa an toàn | Hắc Giác Yêu Viên R15.6 (Lv146) | — | no |
| hunt_r15/c01/2 | Rìa an toàn | Quỷ Hỏa Pháp Sư R15.1 (Lv141) | — | no |
| hunt_r15/c02/1 | Lối tuần tra | Quỷ Hỏa Pháp Sư R15.1 (Lv141) | — | no |
| hunt_r15/c02/2 | Lối tuần tra | Hắc Giác Yêu Viên R15.6 (Lv146) | — | no |
| hunt_r15/c03/1 | Vùng kiếm ăn | Hắc Giác Yêu Viên R15.6 (Lv146) | — | no |
| hunt_r15/c03/2 | Vùng kiếm ăn | Quỷ Hỏa Pháp Sư R15.1 (Lv141) | — | no |
| hunt_r15/c04/1 | Bãi nguyên liệu | Hắc Giác Yêu Viên R15.6 (Lv146) | — | no |
| hunt_r15/c04/2 | Bãi nguyên liệu | Hắc Giác Yêu Viên R15.6 (Lv146) | — | no |
| hunt_r15/c05/1 | Hốc xương / tinh chất | Quỷ Hỏa Pháp Sư R15.1 (Lv141) | — | no |
| hunt_r15/c05/2 | Hốc xương / tinh chất | Quỷ Hỏa Pháp Sư R15.1 (Lv141) | — | no |
| hunt_r15/c06/1 | Điểm thu thập | Quỷ Hỏa Pháp Sư R15.1 (Lv141) | — | no |
| hunt_r15/c06/2 | Điểm thu thập | Hắc Giác Yêu Viên R15.6 (Lv146) | — | no |
| hunt_r15/c07/1 | Vùng phục kích | Hắc Giác Yêu Viên R15.6 (Lv146) | — | no |
| hunt_r15/c07/2 | Vùng phục kích | Quỷ Hỏa Pháp Sư R15.1 (Lv141) | — | no |
| hunt_r15/c08/1 | Lãnh địa tinh anh | Quỷ Hỏa Pháp Sư R15.1 (Lv141) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | no |
| hunt_r15/c08/2 | Lãnh địa tinh anh | Hắc Giác Yêu Viên R15.6 (Lv146) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | no |
| hunt_r15/c09/1 | Di tích biến dị | Hắc Giác Yêu Viên R15.6 (Lv146) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | no |
| hunt_r15/c09/2 | Di tích biến dị | Quỷ Hỏa Pháp Sư R15.1 (Lv141) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | no |
| hunt_r15/c10/1 | Biên giới Boss | Quỷ Hỏa Pháp Sư R15.1 (Lv141) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | candidate |
| hunt_r15/c10/2 | Biên giới Boss | Hắc Giác Yêu Viên R15.6 (Lv146) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | candidate |
| hunt_r16/c01/1 | Rìa an toàn | Địa Ngục Ma Soái R16.3 (Lv153) | — | no |
| hunt_r16/c01/2 | Rìa an toàn | Địa Ngục Ma Soái R16.3 (Lv153) | — | no |
| hunt_r16/c02/1 | Lối tuần tra | Địa Ngục Ma Soái R16.3 (Lv153) | — | no |
| hunt_r16/c02/2 | Lối tuần tra | Địa Ngục Ma Soái R16.3 (Lv153) | — | no |
| hunt_r16/c03/1 | Vùng kiếm ăn | Địa Ngục Ma Soái R16.3 (Lv153) | — | no |
| hunt_r16/c03/2 | Vùng kiếm ăn | Địa Ngục Ma Soái R16.3 (Lv153) | — | no |
| hunt_r16/c04/1 | Bãi nguyên liệu | Địa Ngục Ma Soái R16.3 (Lv153) | — | no |
| hunt_r16/c04/2 | Bãi nguyên liệu | Địa Ngục Ma Soái R16.3 (Lv153) | — | no |
| hunt_r16/c05/1 | Hốc xương / tinh chất | Địa Ngục Ma Soái R16.3 (Lv153) | — | no |
| hunt_r16/c05/2 | Hốc xương / tinh chất | Địa Ngục Ma Soái R16.3 (Lv153) | — | no |
| hunt_r16/c06/1 | Điểm thu thập | Địa Ngục Ma Soái R16.3 (Lv153) | — | no |
| hunt_r16/c06/2 | Điểm thu thập | Địa Ngục Ma Soái R16.3 (Lv153) | — | no |
| hunt_r16/c07/1 | Vùng phục kích | Địa Ngục Ma Soái R16.3 (Lv153) | — | no |
| hunt_r16/c07/2 | Vùng phục kích | Địa Ngục Ma Soái R16.3 (Lv153) | — | no |
| hunt_r16/c08/1 | Lãnh địa tinh anh | Địa Ngục Ma Soái R16.3 (Lv153) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | no |
| hunt_r16/c08/2 | Lãnh địa tinh anh | Địa Ngục Ma Soái R16.3 (Lv153) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | no |
| hunt_r16/c09/1 | Di tích biến dị | Địa Ngục Ma Soái R16.3 (Lv153) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | no |
| hunt_r16/c09/2 | Di tích biến dị | Địa Ngục Ma Soái R16.3 (Lv153) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | no |
| hunt_r16/c10/1 | Biên giới Boss | Địa Ngục Ma Soái R16.3 (Lv153) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | candidate |
| hunt_r16/c10/2 | Biên giới Boss | Địa Ngục Ma Soái R16.3 (Lv153) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | candidate |
| hunt_r17/c01/1 | Rìa an toàn | Băng Phách Giao R17.4 (Lv164) | — | no |
| hunt_r17/c01/2 | Rìa an toàn | Băng Phách Giao R17.4 (Lv164) | — | no |
| hunt_r17/c02/1 | Lối tuần tra | Băng Phách Giao R17.4 (Lv164) | — | no |
| hunt_r17/c02/2 | Lối tuần tra | Băng Phách Giao R17.4 (Lv164) | — | no |
| hunt_r17/c03/1 | Vùng kiếm ăn | Băng Phách Giao R17.4 (Lv164) | — | no |
| hunt_r17/c03/2 | Vùng kiếm ăn | Băng Phách Giao R17.4 (Lv164) | — | no |
| hunt_r17/c04/1 | Bãi nguyên liệu | Băng Phách Giao R17.4 (Lv164) | — | no |
| hunt_r17/c04/2 | Bãi nguyên liệu | Băng Phách Giao R17.4 (Lv164) | — | no |
| hunt_r17/c05/1 | Hốc xương / tinh chất | Băng Phách Giao R17.4 (Lv164) | — | no |
| hunt_r17/c05/2 | Hốc xương / tinh chất | Băng Phách Giao R17.4 (Lv164) | — | no |
| hunt_r17/c06/1 | Điểm thu thập | Băng Phách Giao R17.4 (Lv164) | — | no |
| hunt_r17/c06/2 | Điểm thu thập | Băng Phách Giao R17.4 (Lv164) | — | no |
| hunt_r17/c07/1 | Vùng phục kích | Băng Phách Giao R17.4 (Lv164) | — | no |
| hunt_r17/c07/2 | Vùng phục kích | Băng Phách Giao R17.4 (Lv164) | — | no |
| hunt_r17/c08/1 | Lãnh địa tinh anh | Băng Phách Giao R17.4 (Lv164) | Âm Hà Quỷ Tướng R17.7 (Lv167) | no |
| hunt_r17/c08/2 | Lãnh địa tinh anh | Băng Phách Giao R17.4 (Lv164) | Bích Lân Yêu Cơ R17.8 (Lv168) | no |
| hunt_r17/c09/1 | Di tích biến dị | Băng Phách Giao R17.4 (Lv164) | Bích Lân Yêu Cơ R17.8 (Lv168) | no |
| hunt_r17/c09/2 | Di tích biến dị | Băng Phách Giao R17.4 (Lv164) | Âm Hà Quỷ Tướng R17.7 (Lv167) | no |
| hunt_r17/c10/1 | Biên giới Boss | Băng Phách Giao R17.4 (Lv164) | Âm Hà Quỷ Tướng R17.7 (Lv167) | candidate |
| hunt_r17/c10/2 | Biên giới Boss | Băng Phách Giao R17.4 (Lv164) | Bích Lân Yêu Cơ R17.8 (Lv168) | candidate |
| hunt_r18/c01/1 | Rìa an toàn | Huyền Uyên Ma Quân R18.9 (Lv179) | — | no |
| hunt_r18/c01/2 | Rìa an toàn | Huyền Uyên Ma Quân R18.9 (Lv179) | — | no |
| hunt_r18/c02/1 | Lối tuần tra | Huyền Uyên Ma Quân R18.9 (Lv179) | — | no |
| hunt_r18/c02/2 | Lối tuần tra | Huyền Uyên Ma Quân R18.9 (Lv179) | — | no |
| hunt_r18/c03/1 | Vùng kiếm ăn | Huyền Uyên Ma Quân R18.9 (Lv179) | — | no |
| hunt_r18/c03/2 | Vùng kiếm ăn | Huyền Uyên Ma Quân R18.9 (Lv179) | — | no |
| hunt_r18/c04/1 | Bãi nguyên liệu | Huyền Uyên Ma Quân R18.9 (Lv179) | — | no |
| hunt_r18/c04/2 | Bãi nguyên liệu | Huyền Uyên Ma Quân R18.9 (Lv179) | — | no |
| hunt_r18/c05/1 | Hốc xương / tinh chất | Huyền Uyên Ma Quân R18.9 (Lv179) | — | no |
| hunt_r18/c05/2 | Hốc xương / tinh chất | Huyền Uyên Ma Quân R18.9 (Lv179) | — | no |
| hunt_r18/c06/1 | Điểm thu thập | Huyền Uyên Ma Quân R18.9 (Lv179) | — | no |
| hunt_r18/c06/2 | Điểm thu thập | Huyền Uyên Ma Quân R18.9 (Lv179) | — | no |
| hunt_r18/c07/1 | Vùng phục kích | Huyền Uyên Ma Quân R18.9 (Lv179) | — | no |
| hunt_r18/c07/2 | Vùng phục kích | Huyền Uyên Ma Quân R18.9 (Lv179) | — | no |
| hunt_r18/c08/1 | Lãnh địa tinh anh | Huyền Uyên Ma Quân R18.9 (Lv179) | Âm Hà Quỷ Tướng R17.7 (Lv167) | no |
| hunt_r18/c08/2 | Lãnh địa tinh anh | Huyền Uyên Ma Quân R18.9 (Lv179) | Bích Lân Yêu Cơ R17.8 (Lv168) | no |
| hunt_r18/c09/1 | Di tích biến dị | Huyền Uyên Ma Quân R18.9 (Lv179) | Bích Lân Yêu Cơ R17.8 (Lv168) | no |
| hunt_r18/c09/2 | Di tích biến dị | Huyền Uyên Ma Quân R18.9 (Lv179) | Âm Hà Quỷ Tướng R17.7 (Lv167) | no |
| hunt_r18/c10/1 | Biên giới Boss | Huyền Uyên Ma Quân R18.9 (Lv179) | Âm Hà Quỷ Tướng R17.7 (Lv167) | candidate |
| hunt_r18/c10/2 | Biên giới Boss | Huyền Uyên Ma Quân R18.9 (Lv179) | Bích Lân Yêu Cơ R17.8 (Lv168) | candidate |
| hunt_r19/c01/1 | Rìa an toàn | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c01/2 | Rìa an toàn | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c02/1 | Lối tuần tra | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c02/2 | Lối tuần tra | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c03/1 | Vùng kiếm ăn | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c03/2 | Vùng kiếm ăn | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c04/1 | Bãi nguyên liệu | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c04/2 | Bãi nguyên liệu | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c05/1 | Hốc xương / tinh chất | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c05/2 | Hốc xương / tinh chất | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c06/1 | Điểm thu thập | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c06/2 | Điểm thu thập | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c07/1 | Vùng phục kích | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c07/2 | Vùng phục kích | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c08/1 | Lãnh địa tinh anh | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c08/2 | Lãnh địa tinh anh | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c09/1 | Di tích biến dị | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c09/2 | Di tích biến dị | Bất Tử Huyết Ma R19.2 (Lv182) | — | no |
| hunt_r19/c10/1 | Biên giới Boss | Bất Tử Huyết Ma R19.2 (Lv182) | — | candidate |
| hunt_r19/c10/2 | Biên giới Boss | Bất Tử Huyết Ma R19.2 (Lv182) | — | candidate |
| hunt_r20/c01/1 | Rìa an toàn | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | no |
| hunt_r20/c01/2 | Rìa an toàn | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | no |
| hunt_r20/c02/1 | Lối tuần tra | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | no |
| hunt_r20/c02/2 | Lối tuần tra | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | no |
| hunt_r20/c03/1 | Vùng kiếm ăn | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | no |
| hunt_r20/c03/2 | Vùng kiếm ăn | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | no |
| hunt_r20/c04/1 | Bãi nguyên liệu | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | no |
| hunt_r20/c04/2 | Bãi nguyên liệu | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | no |
| hunt_r20/c05/1 | Hốc xương / tinh chất | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | no |
| hunt_r20/c05/2 | Hốc xương / tinh chất | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | no |
| hunt_r20/c06/1 | Điểm thu thập | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | no |
| hunt_r20/c06/2 | Điểm thu thập | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | no |
| hunt_r20/c07/1 | Vùng phục kích | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | no |
| hunt_r20/c07/2 | Vùng phục kích | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | — | no |
| hunt_r20/c08/1 | Lãnh địa tinh anh | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) | no |
| hunt_r20/c08/2 | Lãnh địa tinh anh | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) | no |
| hunt_r20/c09/1 | Di tích biến dị | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) | no |
| hunt_r20/c09/2 | Di tích biến dị | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) | no |
| hunt_r20/c10/1 | Biên giới Boss | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) | candidate |
| hunt_r20/c10/2 | Biên giới Boss | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) | candidate |
| hunt_r21/c01/1 | Rìa an toàn | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | — | no |
| hunt_r21/c01/2 | Rìa an toàn | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | — | no |
| hunt_r21/c02/1 | Lối tuần tra | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | — | no |
| hunt_r21/c02/2 | Lối tuần tra | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | — | no |
| hunt_r21/c03/1 | Vùng kiếm ăn | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | — | no |
| hunt_r21/c03/2 | Vùng kiếm ăn | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | — | no |
| hunt_r21/c04/1 | Bãi nguyên liệu | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | — | no |
| hunt_r21/c04/2 | Bãi nguyên liệu | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | — | no |
| hunt_r21/c05/1 | Hốc xương / tinh chất | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | — | no |
| hunt_r21/c05/2 | Hốc xương / tinh chất | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | — | no |
| hunt_r21/c06/1 | Điểm thu thập | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | — | no |
| hunt_r21/c06/2 | Điểm thu thập | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | — | no |
| hunt_r21/c07/1 | Vùng phục kích | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | — | no |
| hunt_r21/c07/2 | Vùng phục kích | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | — | no |
| hunt_r21/c08/1 | Lãnh địa tinh anh | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) | no |
| hunt_r21/c08/2 | Lãnh địa tinh anh | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) | no |
| hunt_r21/c09/1 | Di tích biến dị | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) | no |
| hunt_r21/c09/2 | Di tích biến dị | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) | no |
| hunt_r21/c10/1 | Biên giới Boss | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) | candidate |
| hunt_r21/c10/2 | Biên giới Boss | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) | candidate |
| hunt_r22/c01/1 | Rìa an toàn | Hư Không Thiên Chu R22.10 (Lv220) | — | no |
| hunt_r22/c01/2 | Rìa an toàn | Hư Không Thiên Chu R22.10 (Lv220) | — | no |
| hunt_r22/c02/1 | Lối tuần tra | Hư Không Thiên Chu R22.10 (Lv220) | — | no |
| hunt_r22/c02/2 | Lối tuần tra | Hư Không Thiên Chu R22.10 (Lv220) | — | no |
| hunt_r22/c03/1 | Vùng kiếm ăn | Hư Không Thiên Chu R22.10 (Lv220) | — | no |
| hunt_r22/c03/2 | Vùng kiếm ăn | Hư Không Thiên Chu R22.10 (Lv220) | — | no |
| hunt_r22/c04/1 | Bãi nguyên liệu | Hư Không Thiên Chu R22.10 (Lv220) | — | no |
| hunt_r22/c04/2 | Bãi nguyên liệu | Hư Không Thiên Chu R22.10 (Lv220) | — | no |
| hunt_r22/c05/1 | Hốc xương / tinh chất | Hư Không Thiên Chu R22.10 (Lv220) | — | no |
| hunt_r22/c05/2 | Hốc xương / tinh chất | Hư Không Thiên Chu R22.10 (Lv220) | — | no |
| hunt_r22/c06/1 | Điểm thu thập | Hư Không Thiên Chu R22.10 (Lv220) | — | no |
| hunt_r22/c06/2 | Điểm thu thập | Hư Không Thiên Chu R22.10 (Lv220) | — | no |
| hunt_r22/c07/1 | Vùng phục kích | Hư Không Thiên Chu R22.10 (Lv220) | — | no |
| hunt_r22/c07/2 | Vùng phục kích | Hư Không Thiên Chu R22.10 (Lv220) | — | no |
| hunt_r22/c08/1 | Lãnh địa tinh anh | Hư Không Thiên Chu R22.10 (Lv220) | Cửu U Thi Hoàng R22.9 (Lv219) | no |
| hunt_r22/c08/2 | Lãnh địa tinh anh | Hư Không Thiên Chu R22.10 (Lv220) | Hắc Nhật Ma Vương R22.8 (Lv218) | no |
| hunt_r22/c09/1 | Di tích biến dị | Hư Không Thiên Chu R22.10 (Lv220) | Hắc Nhật Ma Vương R22.8 (Lv218) | no |
| hunt_r22/c09/2 | Di tích biến dị | Hư Không Thiên Chu R22.10 (Lv220) | Cửu U Thi Hoàng R22.9 (Lv219) | no |
| hunt_r22/c10/1 | Biên giới Boss | Hư Không Thiên Chu R22.10 (Lv220) | Cửu U Thi Hoàng R22.9 (Lv219) | candidate |
| hunt_r22/c10/2 | Biên giới Boss | Hư Không Thiên Chu R22.10 (Lv220) | Hắc Nhật Ma Vương R22.8 (Lv218) | candidate |
| hunt_r23/c01/1 | Rìa an toàn | Hư Không Linh Miêu R23.3 (Lv223) | — | no |
| hunt_r23/c01/2 | Rìa an toàn | Hư Không Linh Miêu R23.3 (Lv223) | — | no |
| hunt_r23/c02/1 | Lối tuần tra | Hư Không Linh Miêu R23.3 (Lv223) | — | no |
| hunt_r23/c02/2 | Lối tuần tra | Hư Không Linh Miêu R23.3 (Lv223) | — | no |
| hunt_r23/c03/1 | Vùng kiếm ăn | Hư Không Linh Miêu R23.3 (Lv223) | — | no |
| hunt_r23/c03/2 | Vùng kiếm ăn | Hư Không Linh Miêu R23.3 (Lv223) | — | no |
| hunt_r23/c04/1 | Bãi nguyên liệu | Hư Không Linh Miêu R23.3 (Lv223) | — | no |
| hunt_r23/c04/2 | Bãi nguyên liệu | Hư Không Linh Miêu R23.3 (Lv223) | — | no |
| hunt_r23/c05/1 | Hốc xương / tinh chất | Hư Không Linh Miêu R23.3 (Lv223) | — | no |
| hunt_r23/c05/2 | Hốc xương / tinh chất | Hư Không Linh Miêu R23.3 (Lv223) | — | no |
| hunt_r23/c06/1 | Điểm thu thập | Hư Không Linh Miêu R23.3 (Lv223) | — | no |
| hunt_r23/c06/2 | Điểm thu thập | Hư Không Linh Miêu R23.3 (Lv223) | — | no |
| hunt_r23/c07/1 | Vùng phục kích | Hư Không Linh Miêu R23.3 (Lv223) | — | no |
| hunt_r23/c07/2 | Vùng phục kích | Hư Không Linh Miêu R23.3 (Lv223) | — | no |
| hunt_r23/c08/1 | Lãnh địa tinh anh | Hư Không Linh Miêu R23.3 (Lv223) | Thái Dương Kim Ô R23.10 (Lv230) | no |
| hunt_r23/c08/2 | Lãnh địa tinh anh | Hư Không Linh Miêu R23.3 (Lv223) | Thái Dương Kim Ô R23.10 (Lv230) | no |
| hunt_r23/c09/1 | Di tích biến dị | Hư Không Linh Miêu R23.3 (Lv223) | Thái Dương Kim Ô R23.10 (Lv230) | no |
| hunt_r23/c09/2 | Di tích biến dị | Hư Không Linh Miêu R23.3 (Lv223) | Thái Dương Kim Ô R23.10 (Lv230) | no |
| hunt_r23/c10/1 | Biên giới Boss | Hư Không Linh Miêu R23.3 (Lv223) | Thái Dương Kim Ô R23.10 (Lv230) | candidate |
| hunt_r23/c10/2 | Biên giới Boss | Hư Không Linh Miêu R23.3 (Lv223) | Thái Dương Kim Ô R23.10 (Lv230) | candidate |
| hunt_r24/c01/1 | Rìa an toàn | Hỗn Độn Hung Thú R24.10 (Lv240) | — | no |
| hunt_r24/c01/2 | Rìa an toàn | Hỗn Độn Hung Thú R24.10 (Lv240) | — | no |
| hunt_r24/c02/1 | Lối tuần tra | Hỗn Độn Hung Thú R24.10 (Lv240) | — | no |
| hunt_r24/c02/2 | Lối tuần tra | Hỗn Độn Hung Thú R24.10 (Lv240) | — | no |
| hunt_r24/c03/1 | Vùng kiếm ăn | Hỗn Độn Hung Thú R24.10 (Lv240) | — | no |
| hunt_r24/c03/2 | Vùng kiếm ăn | Hỗn Độn Hung Thú R24.10 (Lv240) | — | no |
| hunt_r24/c04/1 | Bãi nguyên liệu | Hỗn Độn Hung Thú R24.10 (Lv240) | — | no |
| hunt_r24/c04/2 | Bãi nguyên liệu | Hỗn Độn Hung Thú R24.10 (Lv240) | — | no |
| hunt_r24/c05/1 | Hốc xương / tinh chất | Hỗn Độn Hung Thú R24.10 (Lv240) | — | no |
| hunt_r24/c05/2 | Hốc xương / tinh chất | Hỗn Độn Hung Thú R24.10 (Lv240) | — | no |
| hunt_r24/c06/1 | Điểm thu thập | Hỗn Độn Hung Thú R24.10 (Lv240) | — | no |
| hunt_r24/c06/2 | Điểm thu thập | Hỗn Độn Hung Thú R24.10 (Lv240) | — | no |
| hunt_r24/c07/1 | Vùng phục kích | Hỗn Độn Hung Thú R24.10 (Lv240) | — | no |
| hunt_r24/c07/2 | Vùng phục kích | Hỗn Độn Hung Thú R24.10 (Lv240) | — | no |
| hunt_r24/c08/1 | Lãnh địa tinh anh | Hỗn Độn Hung Thú R24.10 (Lv240) | Thái Dương Kim Ô R23.10 (Lv230) | no |
| hunt_r24/c08/2 | Lãnh địa tinh anh | Hỗn Độn Hung Thú R24.10 (Lv240) | Thái Dương Kim Ô R23.10 (Lv230) | no |
| hunt_r24/c09/1 | Di tích biến dị | Hỗn Độn Hung Thú R24.10 (Lv240) | Thái Dương Kim Ô R23.10 (Lv230) | no |
| hunt_r24/c09/2 | Di tích biến dị | Hỗn Độn Hung Thú R24.10 (Lv240) | Thái Dương Kim Ô R23.10 (Lv230) | no |
| hunt_r24/c10/1 | Biên giới Boss | Hỗn Độn Hung Thú R24.10 (Lv240) | Thái Dương Kim Ô R23.10 (Lv230) | candidate |
| hunt_r24/c10/2 | Biên giới Boss | Hỗn Độn Hung Thú R24.10 (Lv240) | Thái Dương Kim Ô R23.10 (Lv230) | candidate |
| hunt_r25/c01/1 | Rìa an toàn | Cửu U Yêu Tôn R25.9 (Lv249) | — | no |
| hunt_r25/c01/2 | Rìa an toàn | Cửu U Yêu Tôn R25.9 (Lv249) | — | no |
| hunt_r25/c02/1 | Lối tuần tra | Cửu U Yêu Tôn R25.9 (Lv249) | — | no |
| hunt_r25/c02/2 | Lối tuần tra | Cửu U Yêu Tôn R25.9 (Lv249) | — | no |
| hunt_r25/c03/1 | Vùng kiếm ăn | Cửu U Yêu Tôn R25.9 (Lv249) | — | no |
| hunt_r25/c03/2 | Vùng kiếm ăn | Cửu U Yêu Tôn R25.9 (Lv249) | — | no |
| hunt_r25/c04/1 | Bãi nguyên liệu | Cửu U Yêu Tôn R25.9 (Lv249) | — | no |
| hunt_r25/c04/2 | Bãi nguyên liệu | Cửu U Yêu Tôn R25.9 (Lv249) | — | no |
| hunt_r25/c05/1 | Hốc xương / tinh chất | Cửu U Yêu Tôn R25.9 (Lv249) | — | no |
| hunt_r25/c05/2 | Hốc xương / tinh chất | Cửu U Yêu Tôn R25.9 (Lv249) | — | no |
| hunt_r25/c06/1 | Điểm thu thập | Cửu U Yêu Tôn R25.9 (Lv249) | — | no |
| hunt_r25/c06/2 | Điểm thu thập | Cửu U Yêu Tôn R25.9 (Lv249) | — | no |
| hunt_r25/c07/1 | Vùng phục kích | Cửu U Yêu Tôn R25.9 (Lv249) | — | no |
| hunt_r25/c07/2 | Vùng phục kích | Cửu U Yêu Tôn R25.9 (Lv249) | — | no |
| hunt_r25/c08/1 | Lãnh địa tinh anh | Cửu U Yêu Tôn R25.9 (Lv249) | Vạn Cốt Huyết Hổ R25.9 (Lv249) | no |
| hunt_r25/c08/2 | Lãnh địa tinh anh | Cửu U Yêu Tôn R25.9 (Lv249) | Vạn Cốt Huyết Hổ R25.9 (Lv249) | no |
| hunt_r25/c09/1 | Di tích biến dị | Cửu U Yêu Tôn R25.9 (Lv249) | Vạn Cốt Huyết Hổ R25.9 (Lv249) | no |
| hunt_r25/c09/2 | Di tích biến dị | Cửu U Yêu Tôn R25.9 (Lv249) | Vạn Cốt Huyết Hổ R25.9 (Lv249) | no |
| hunt_r25/c10/1 | Biên giới Boss | Cửu U Yêu Tôn R25.9 (Lv249) | Vạn Cốt Huyết Hổ R25.9 (Lv249) | candidate |
| hunt_r25/c10/2 | Biên giới Boss | Cửu U Yêu Tôn R25.9 (Lv249) | Vạn Cốt Huyết Hổ R25.9 (Lv249) | candidate |
| hunt_r26/c01/1 | Rìa an toàn | Hư Không Yêu Liên R26.4 (Lv254) | — | no |
| hunt_r26/c01/2 | Rìa an toàn | Cửu U Huyết Hạt R26.6 (Lv256) | — | no |
| hunt_r26/c02/1 | Lối tuần tra | Cửu U Huyết Hạt R26.6 (Lv256) | — | no |
| hunt_r26/c02/2 | Lối tuần tra | Hư Không Yêu Liên R26.4 (Lv254) | — | no |
| hunt_r26/c03/1 | Vùng kiếm ăn | Hư Không Yêu Liên R26.4 (Lv254) | — | no |
| hunt_r26/c03/2 | Vùng kiếm ăn | Cửu U Huyết Hạt R26.6 (Lv256) | — | no |
| hunt_r26/c04/1 | Bãi nguyên liệu | Cửu U Huyết Hạt R26.6 (Lv256) | — | no |
| hunt_r26/c04/2 | Bãi nguyên liệu | Hư Không Yêu Liên R26.4 (Lv254) | — | no |
| hunt_r26/c05/1 | Hốc xương / tinh chất | Hư Không Yêu Liên R26.4 (Lv254) | — | no |
| hunt_r26/c05/2 | Hốc xương / tinh chất | Cửu U Huyết Hạt R26.6 (Lv256) | — | no |
| hunt_r26/c06/1 | Điểm thu thập | Cửu U Huyết Hạt R26.6 (Lv256) | — | no |
| hunt_r26/c06/2 | Điểm thu thập | Hư Không Yêu Liên R26.4 (Lv254) | — | no |
| hunt_r26/c07/1 | Vùng phục kích | Hư Không Yêu Liên R26.4 (Lv254) | — | no |
| hunt_r26/c07/2 | Vùng phục kích | Cửu U Huyết Hạt R26.6 (Lv256) | — | no |
| hunt_r26/c08/1 | Lãnh địa tinh anh | Cửu U Huyết Hạt R26.6 (Lv256) | Vạn Cốt Huyết Hổ R25.9 (Lv249) | no |
| hunt_r26/c08/2 | Lãnh địa tinh anh | Hư Không Yêu Liên R26.4 (Lv254) | Vạn Cốt Huyết Hổ R25.9 (Lv249) | no |
| hunt_r26/c09/1 | Di tích biến dị | Hư Không Yêu Liên R26.4 (Lv254) | Vạn Cốt Huyết Hổ R25.9 (Lv249) | no |
| hunt_r26/c09/2 | Di tích biến dị | Cửu U Huyết Hạt R26.6 (Lv256) | Vạn Cốt Huyết Hổ R25.9 (Lv249) | no |
| hunt_r26/c10/1 | Biên giới Boss | Cửu U Huyết Hạt R26.6 (Lv256) | Vạn Cốt Huyết Hổ R25.9 (Lv249) | candidate |
| hunt_r26/c10/2 | Biên giới Boss | Hư Không Yêu Liên R26.4 (Lv254) | Vạn Cốt Huyết Hổ R25.9 (Lv249) | candidate |
| hunt_r27/c01/1 | Rìa an toàn | Diệt Giới Ma Sư R27.8 (Lv268) | — | no |
| hunt_r27/c01/2 | Rìa an toàn | Diệt Giới Ma Sư R27.8 (Lv268) | — | no |
| hunt_r27/c02/1 | Lối tuần tra | Diệt Giới Ma Sư R27.8 (Lv268) | — | no |
| hunt_r27/c02/2 | Lối tuần tra | Diệt Giới Ma Sư R27.8 (Lv268) | — | no |
| hunt_r27/c03/1 | Vùng kiếm ăn | Diệt Giới Ma Sư R27.8 (Lv268) | — | no |
| hunt_r27/c03/2 | Vùng kiếm ăn | Diệt Giới Ma Sư R27.8 (Lv268) | — | no |
| hunt_r27/c04/1 | Bãi nguyên liệu | Diệt Giới Ma Sư R27.8 (Lv268) | — | no |
| hunt_r27/c04/2 | Bãi nguyên liệu | Diệt Giới Ma Sư R27.8 (Lv268) | — | no |
| hunt_r27/c05/1 | Hốc xương / tinh chất | Diệt Giới Ma Sư R27.8 (Lv268) | — | no |
| hunt_r27/c05/2 | Hốc xương / tinh chất | Diệt Giới Ma Sư R27.8 (Lv268) | — | no |
| hunt_r27/c06/1 | Điểm thu thập | Diệt Giới Ma Sư R27.8 (Lv268) | — | no |
| hunt_r27/c06/2 | Điểm thu thập | Diệt Giới Ma Sư R27.8 (Lv268) | — | no |
| hunt_r27/c07/1 | Vùng phục kích | Diệt Giới Ma Sư R27.8 (Lv268) | — | no |
| hunt_r27/c07/2 | Vùng phục kích | Diệt Giới Ma Sư R27.8 (Lv268) | — | no |
| hunt_r27/c08/1 | Lãnh địa tinh anh | Diệt Giới Ma Sư R27.8 (Lv268) | Thái Cổ Cơ Hoàng R27.10 (Lv270) | no |
| hunt_r27/c08/2 | Lãnh địa tinh anh | Diệt Giới Ma Sư R27.8 (Lv268) | Thái Cổ Cơ Hoàng R27.10 (Lv270) | no |
| hunt_r27/c09/1 | Di tích biến dị | Diệt Giới Ma Sư R27.8 (Lv268) | Thái Cổ Cơ Hoàng R27.10 (Lv270) | no |
| hunt_r27/c09/2 | Di tích biến dị | Diệt Giới Ma Sư R27.8 (Lv268) | Thái Cổ Cơ Hoàng R27.10 (Lv270) | no |
| hunt_r27/c10/1 | Biên giới Boss | Diệt Giới Ma Sư R27.8 (Lv268) | Thái Cổ Cơ Hoàng R27.10 (Lv270) | candidate |
| hunt_r27/c10/2 | Biên giới Boss | Diệt Giới Ma Sư R27.8 (Lv268) | Thái Cổ Cơ Hoàng R27.10 (Lv270) | candidate |
| hunt_r28/c01/1 | Rìa an toàn | Hỗn Nguyên Lân Thú R28.1 (Lv271) | — | no |
| hunt_r28/c01/2 | Rìa an toàn | Hỗn Nguyên Lân Thú R28.1 (Lv271) | — | no |
| hunt_r28/c02/1 | Lối tuần tra | Hỗn Nguyên Lân Thú R28.1 (Lv271) | — | no |
| hunt_r28/c02/2 | Lối tuần tra | Hỗn Nguyên Lân Thú R28.1 (Lv271) | — | no |
| hunt_r28/c03/1 | Vùng kiếm ăn | Hỗn Nguyên Lân Thú R28.1 (Lv271) | — | no |
| hunt_r28/c03/2 | Vùng kiếm ăn | Hỗn Nguyên Lân Thú R28.1 (Lv271) | — | no |
| hunt_r28/c04/1 | Bãi nguyên liệu | Hỗn Nguyên Lân Thú R28.1 (Lv271) | — | no |
| hunt_r28/c04/2 | Bãi nguyên liệu | Hỗn Nguyên Lân Thú R28.1 (Lv271) | — | no |
| hunt_r28/c05/1 | Hốc xương / tinh chất | Hỗn Nguyên Lân Thú R28.1 (Lv271) | — | no |
| hunt_r28/c05/2 | Hốc xương / tinh chất | Hỗn Nguyên Lân Thú R28.1 (Lv271) | — | no |
| hunt_r28/c06/1 | Điểm thu thập | Hỗn Nguyên Lân Thú R28.1 (Lv271) | — | no |
| hunt_r28/c06/2 | Điểm thu thập | Hỗn Nguyên Lân Thú R28.1 (Lv271) | — | no |
| hunt_r28/c07/1 | Vùng phục kích | Hỗn Nguyên Lân Thú R28.1 (Lv271) | — | no |
| hunt_r28/c07/2 | Vùng phục kích | Hỗn Nguyên Lân Thú R28.1 (Lv271) | — | no |
| hunt_r28/c08/1 | Lãnh địa tinh anh | Hỗn Nguyên Lân Thú R28.1 (Lv271) | Hỗn Độn Cổ Thụ R28.7 (Lv277) | no |
| hunt_r28/c08/2 | Lãnh địa tinh anh | Hỗn Nguyên Lân Thú R28.1 (Lv271) | Hỗn Độn Cổ Thụ R28.7 (Lv277) | no |
| hunt_r28/c09/1 | Di tích biến dị | Hỗn Nguyên Lân Thú R28.1 (Lv271) | Hỗn Độn Cổ Thụ R28.7 (Lv277) | no |
| hunt_r28/c09/2 | Di tích biến dị | Hỗn Nguyên Lân Thú R28.1 (Lv271) | Hỗn Độn Cổ Thụ R28.7 (Lv277) | no |
| hunt_r28/c10/1 | Biên giới Boss | Hỗn Nguyên Lân Thú R28.1 (Lv271) | Hỗn Độn Cổ Thụ R28.7 (Lv277) | candidate |
| hunt_r28/c10/2 | Biên giới Boss | Hỗn Nguyên Lân Thú R28.1 (Lv271) | Hỗn Độn Cổ Thụ R28.7 (Lv277) | candidate |
| hunt_r29/c01/1 | Rìa an toàn | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r29/c01/2 | Rìa an toàn | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r29/c02/1 | Lối tuần tra | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r29/c02/2 | Lối tuần tra | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r29/c03/1 | Vùng kiếm ăn | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r29/c03/2 | Vùng kiếm ăn | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r29/c04/1 | Bãi nguyên liệu | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r29/c04/2 | Bãi nguyên liệu | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r29/c05/1 | Hốc xương / tinh chất | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r29/c05/2 | Hốc xương / tinh chất | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r29/c06/1 | Điểm thu thập | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r29/c06/2 | Điểm thu thập | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r29/c07/1 | Vùng phục kích | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r29/c07/2 | Vùng phục kích | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r29/c08/1 | Lãnh địa tinh anh | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Nguyên Ma Thần R29.6 (Lv286) | no |
| hunt_r29/c08/2 | Lãnh địa tinh anh | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Độn Yêu Thánh R29.8 (Lv288) | no |
| hunt_r29/c09/1 | Di tích biến dị | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Độn Yêu Thánh R29.8 (Lv288) | no |
| hunt_r29/c09/2 | Di tích biến dị | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Nguyên Ma Thần R29.6 (Lv286) | no |
| hunt_r29/c10/1 | Biên giới Boss | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Nguyên Ma Thần R29.6 (Lv286) | candidate |
| hunt_r29/c10/2 | Biên giới Boss | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Độn Yêu Thánh R29.8 (Lv288) | candidate |
| hunt_r30/c01/1 | Rìa an toàn | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r30/c01/2 | Rìa an toàn | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r30/c02/1 | Lối tuần tra | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r30/c02/2 | Lối tuần tra | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r30/c03/1 | Vùng kiếm ăn | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r30/c03/2 | Vùng kiếm ăn | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r30/c04/1 | Bãi nguyên liệu | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r30/c04/2 | Bãi nguyên liệu | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r30/c05/1 | Hốc xương / tinh chất | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r30/c05/2 | Hốc xương / tinh chất | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r30/c06/1 | Điểm thu thập | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r30/c06/2 | Điểm thu thập | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r30/c07/1 | Vùng phục kích | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r30/c07/2 | Vùng phục kích | Vô Tướng Yêu Long R29.4 (Lv284) | — | no |
| hunt_r30/c08/1 | Lãnh địa tinh anh | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Nguyên Ma Thần R29.6 (Lv286) | no |
| hunt_r30/c08/2 | Lãnh địa tinh anh | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Độn Yêu Thánh R29.8 (Lv288) | no |
| hunt_r30/c09/1 | Di tích biến dị | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Độn Yêu Thánh R29.8 (Lv288) | no |
| hunt_r30/c09/2 | Di tích biến dị | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Nguyên Ma Thần R29.6 (Lv286) | no |
| hunt_r30/c10/1 | Biên giới Boss | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Nguyên Ma Thần R29.6 (Lv286) | candidate |
| hunt_r30/c10/2 | Biên giới Boss | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Độn Yêu Thánh R29.8 (Lv288) | candidate |

## 8. Remaining scope and decisions OPEN
10/60 deep review; next R4–R10, then Tiên/Thần, 25 leaders/9 named separate. MMD-D01 B canonical16+10+12 typed/ecology (A minimal source stats, C add independent new power system separate approval); D02 B preserve actual sources and later review habitat subzone levels (A fixed source only, C random spawn level requires approval); D03 B mythology text/motif/zoology/original (A no myth, C rename roster requires separate authority). Recommendations not owner votes. No runtime/Save/CI/main merge.
