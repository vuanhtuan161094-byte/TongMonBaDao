# TOTAL PvE & COLLECTION GAMEPLAY DEPTH — Vạn Vật Chí / profession integration
19 Dec 2026 ICT. READ-ONLY DESIGN, IMPLEMENTATION_NOT_GRANTED. Source pin 22df50abef745543cdd6f54714005ddcc337a6b6; write base 8ff2d34510142dfc64897e61f9b18520f5e56673 (parallel scoped docs/presentation only). Inherits 0332f3d0 Giao thương, bde76b6b Bách nghệ V4, 46eed780 and 1d406ae6. PR72 branch only. Compare 0332f3d0→source pin: parallel TSS rebuild 5 schools, router/index documentation only, preserve. This is a scoped cross-system acquisition→consumer and collection extension, NOT redo PVE01–10, ECO01–02, MB01–08, monster stats, combat or economy. Existing Intelligent Harness via connector GAMEPLAY_INDEX pve/equipment/resources/professions/skills/economy/save, gameplay-closure, CURRENT_CHECKPOINT and PvE checkpoint. No local router CLI/native play. Preserve E03=A original 60 anchors (not 200 species/600 candidate camps); 67 prior owner selections subject to Combat RESET (noncombat decisions retained), PVE-X/ECO new numbers OPEN, GPR01–07=B and EC-CON01–09=B, M09–13/D13, D16, EQ08, Boss/EXP/Core/+25, Q02 earned PARK, Q03 dependency order, P1a LOCK/P1b HOLD, R4+ HOLD, Save v5, ONE GAME/Web, one Warehouse/scheduler/receipt. No code/data/art/CI/QA/economic rerun/new balance/merge/Codex Cloud.
Status SOURCE = actual conditional source row/code, not earned; CANDIDATE = proposal; H = unavailable/unconfirmed/activation HOLD. Historical CI279 12 finite fixture wins/14 normal species/11 material routes/one R2 gear, 2659 checks; 14/54 R1–10 ordinary direct routes,40 HOLD; CI336 historical R1 earned partial; R2/R3 fixtures not full journey. Existing encyclopedia 94 profiles (60 species incl36 ordinary/23 elite/1 legacy Boss,25 local leader variants,9 named), 38 direct identities incl legacy Boss,22 no direct route per ECO02; counts across different scopes not additive. Existing loot index 76 material IDs /72 historical source /4 candidate or rare route not established; not all earned or every consumer covered.
Source pins:
- godot/src/simulation/combat/hunting_map_v2.gd 0af9e3d148bd0328ec29155207a018579b331efc
- docs/design/TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md fd91af6e4b1bb4f8fc927fa55fac65d3acb434c7
- docs/design/TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md 4aef42c3658b049250fecf2df6ef6ab5b60a7f5b
- godot/data/economy/v3_r1_r3/loot.json d36daed07edaccf7c734485c482b457d4aa6d790
- godot/data/economy/v3_r1_r3/gear.json 0294af675a4f8b89b666b8a1dc18e2c5f7271204
- godot/data/equipment/r24_rare_routes.json ba3e050b4cb95be70b250aa086aef74fbeb3f1d4
- docs/design/TMB_PVE_MONSTER_ENCYCLOPEDIA.md a265d85d41a7307ead497d11767954bd9fa1857f
Additional latest targeted reads: pve_per_kill_reward_v1.gd f70f8d8d25a8e3486a0284a122e865a6d5528a0c L40–53,137–336; hunting_map_v2.gd L312–321,425–482,511–643 (latest blob differs from encyclopedia old pin, re-extracted actual map rows and claim; do not assume old roster ownership unchanged); r24_earned_gear.gd ac2dff9f70f17bae733c0df2844df9ae4dfe1cf2 L2240,2464; v63_learning_system.gd ce6ba3740de83567a3168d2faf3910212dcd1769. Archive exact path not retrieved in current connector read; use prior source-backed Red Team §15 findings and current hunting claim call-sites, not claim fresh entire archive audit. Existing PVE_FARMING_RESEARCH, PVE_X_MONSTER_BOSS_REFOUNDATION, PVE_ECOSYSTEM_BALANCE_AND_PROGRESSION, MONSTER_BOSS_V2_DESIGN_LOG and EQ08 retained, no copy of all stat tables.
## 1. Core gameplay: hunt for a purpose, not highest realm
Three optional coexisting objectives: (A) Growth and safe recovery (existing EXP, cash, medicine); (B) Targeted supply/crafting (actual shortage, known recipe/eligible consumer, desired gear slot or blueprint); (C) Discovery and mastery (actual species, victories, learned rights, item collection, optional challenge). Prior PVE07.G03=B: do not force all maps or bestiary completion to unlock progression. No new quests, currencies, guaranteed loot or XP. Player picks purpose, party/individual risk policy F04=C and available route; automation respects current lawful AI/party/withdrawal; return resolves actual loot; consumer priority shows next useful action. No extra active job or second tactical controller.
A collection entry is a projection of actual known source, observation/kill, obtained item, owned/learned/used state. Catalogue seen vs encountered vs defeated vs obtained vs consumed separate. A registered item does not mean owned; a known source does not mean currently admissible; a defeated Boss does not mean every possible blueprint obtained. A no-drop victory is still progress only for kill record, not item acquisition.
## 2. All 30 realm bands — exact finite resource source atlas
R1 has 3 legacy routes plus distinct continuous HP0 path. Finite R1 resources per successful win scale by existing D1–5 1/1.35/1.8/2.5/3.5 and existing rare rule (not continuous). Do not add continuous table to finite payouts. Actual finite routes:
|Region|Map|Ordinary species|Material source|Purpose|
|---|---|---|---|---|
|thanh_truc_lam|Thanh Trúc Lâm|truc_thu, thanh_lang, hac_lang|linh_moc3, thanh_thiet1, thanh_linh_thao1 base, rare linh_tuy; existing4-win guarantee|Basic supply and Body gate where authorized|
|bach_thach_khe|Bạch Thạch Khê|truc_thu, thanh_lang, hac_lang|thanh_thiet2,tinh_lang_bi2,tu_van_thao2 base; rare huyen_thiet|BOM/material alternative|
|hac_phong_coc|Hắc Phong Cốc|truc_thu, thanh_lang, hac_lang|tinh_lang_bi2,yeu_dan2 base; rare huyen_thiet|Forge/Phu/formation supply, conditional finite gate|
|hunt_r02|Linh Vụ Sơn|thiet_boi_hung, bich_thuy_xa|NO_AUTHORED_ROWS|Gear/commission; ore/linh tuy non-drop alternative|
|hunt_r03|Bích Thủy Đàm|xich_diem_bao|xich_diem_bao → tmb.monster.material.r03.essence 10% ×1; xich_diem_bao → tmb.monster.material.r03.bone 35% ×1|Bone/essence → actual approved recipe if gate met|
|hunt_r04|Hắc Thạch Cổ Động|bich_nhan_toan_nghe|bich_nhan_toan_nghe → tmb.monster.material.r04.essence 10% ×1; bich_nhan_toan_nghe → tmb.monster.material.r04.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r05|Xích Diễm Cốc|bach_ho_tran_vuc|bach_ho_tran_vuc → tmb.monster.material.r05.essence 10% ×1; bach_ho_tran_vuc → tmb.monster.material.r05.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r06|U Minh Hoang Nguyên|cot_giap_ma_tuong|cot_giap_ma_tuong → tmb.monster.material.r06.essence 10% ×1; cot_giap_ma_tuong → tmb.monster.material.r06.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r07|Huyết Linh Uyên|anh_duc_ma_sat, vo_dau_quy_tuong|vo_dau_quy_tuong → tmb.monster.material.r07.essence 35% ×1; anh_duc_ma_sat → tmb.monster.material.r07.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r08|Hư Phong Vực|hac_lan_ngu_yeu|hac_lan_ngu_yeu → tmb.monster.material.r08.essence 10% ×1; hac_lan_ngu_yeu → tmb.monster.material.r08.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r09|Vạn Yêu Thành|kim_vu_ung|kim_vu_ung → tmb.monster.material.r09.essence 10% ×1; kim_vu_ung → tmb.monster.material.r09.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r10|Thiên Kiếp Hoang Địa|bach_cot_cuu_anh|bach_cot_cuu_anh → tmb.monster.material.r10.essence 10% ×1; bach_cot_cuu_anh → tmb.monster.material.r10.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r11|Tiên Linh Sơn|u_minh_mieu|u_minh_mieu → linh_thu_cot_ngoc 15% ×1; u_minh_mieu → tmb.monster.material.r11.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r12|Địa Tiên Cổ Điện|liet_hoa_su|liet_hoa_su → tmb.monster.material.r12.essence 10% ×1; liet_hoa_su → tmb.monster.material.r12.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r13|Thiên Vũ Đài|hac_vu_yeu_tuong|hac_vu_yeu_tuong → tmb.monster.material.r13.essence 15% ×1; hac_vu_yeu_tuong → tmb.monster.material.r13.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r14|Huyền Băng Thiên Hồ|bach_cot_yeu_nhan|bach_cot_yeu_nhan → tmb.monster.material.r14.essence 15% ×1; bach_cot_yeu_nhan → tmb.monster.material.r14.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r15|Tiên Tủy Hải|hac_giac_yeu_vien, quy_hoa_phap_su|quy_hoa_phap_su → tmb.monster.material.r15.essence 35% ×1; hac_giac_yeu_vien → tmb.monster.material.r15.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r16|Kim Tiên Cấm Địa|dia_nguc_ma_soai|dia_nguc_ma_soai → tmb.monster.material.r16.essence 15% ×1; dia_nguc_ma_soai → tmb.monster.material.r16.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r17|Thái Ất Lôi Trì|bang_phach_giao|bang_phach_giao → tmb.monster.material.r17.essence 15% ×1; bang_phach_giao → tmb.monster.material.r17.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r18|Đại La Cốt Hải|huyen_uyen_ma_quan|huyen_uyen_ma_quan → dai_la_kim_cot 15% ×1; huyen_uyen_ma_quan → tmb.monster.material.r18.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r19|Vạn Tiên Chiến Trường|bat_tu_huyet_ma|bat_tu_huyet_ma → tmb.monster.material.r19.essence 15% ×1; bat_tu_huyet_ma → tmb.monster.material.r19.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r20|Tiên Đế Di Cung|cuu_thien_phuong_hoang|cuu_thien_phuong_hoang → tmb.monster.material.r20.essence 15% ×1; cuu_thien_phuong_hoang → tmb.monster.material.r20.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r21|Thần Mạch Sơn|huyet_nguyet_quy_vuong|huyet_nguyet_quy_vuong → tmb.monster.material.r21.essence 35% ×1; huyet_nguyet_quy_vuong → than_thu_cot 15% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r22|Chân Thần Cổ Thành|hu_khong_thien_chu|hu_khong_thien_chu → tmb.monster.material.r22.essence 15% ×1; hu_khong_thien_chu → tmb.monster.material.r22.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r23|Tinh Hà Thần Vực|hu_khong_linh_mieu|hu_khong_linh_mieu → tmb.monster.material.r23.essence 15% ×1; hu_khong_linh_mieu → tmb.monster.material.r23.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r24|Thiên Quân Cấm Uyên|hon_don_hung_thu|hon_don_hung_thu → tmb.monster.material.r24.essence 15% ×1; hon_don_hung_thu → tmb.monster.material.r24.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r25|Thần Vương Chiến Địa|cuu_u_yeu_ton|cuu_u_yeu_ton → tmb.monster.material.r25.essence 15% ×1; cuu_u_yeu_ton → tmb.monster.material.r25.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r26|Hỗn Nguyên Thần Hải|hu_khong_yeu_lien, cuu_u_huyet_hat|hu_khong_yeu_lien → tmb.monster.material.r26.essence 35% ×1; cuu_u_huyet_hat → tmb.monster.material.r26.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r27|Thần Đế Cổ Mộ|diet_gioi_ma_su|diet_gioi_ma_su → tmb.monster.material.r27.essence 15% ×1; diet_gioi_ma_su → tmb.monster.material.r27.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r28|Vô Tướng Thần Vực|hon_nguyen_lan_thu|hon_nguyen_lan_thu → tmb.monster.material.r28.essence 15% ×1; hon_nguyen_lan_thu → tmb.monster.material.r28.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r29|Hỗn Độn Biên Hoang|vo_tuong_yeu_long|vo_tuong_yeu_long → tmb.monster.material.r29.essence 15% ×1; vo_tuong_yeu_long → tmb.monster.material.r29.bone 35% ×1|Historical source → matching recipe/gate; R4+ H|
|hunt_r30|Sáng Thế Thiên Khuyết|vo_tuong_yeu_long|vo_tuong_yeu_long → tmb.monster.material.r29.essence 15% ×1; vo_tuong_yeu_long → tmb.monster.material.r29.bone 35% ×1|R29 source gear/material fallback, no R30 new drop; H|
Exactly 29 R24 region rows, 32 unique normal IDs in those rows; R30 reuses R29 vo_tuong_yeu_long intentionally; actor realm used for loot. R2 two ordinary species have NO_AUTHORED_ROWS; no proven input deficit. Preserve Huyen Thiet from Mỏ/NPC/R1, Linh Tuy lawful R1; do not restore withdrawn 35%/5% or activate R2 proposed IDs. Source data v3 loot12 rows are candidate quantity conversion or proposed IDs, not automatic runtime:
|Realm|Species|ID|Probability / candidate qty|Status|
|---|---|---|---|---|
|1|truc_thu|linh_moc|25% / 100|candidate_quantity_rebase_existing_probability|
|1|truc_thu|thanh_linh_thao|5% / 100|candidate_quantity_rebase_existing_probability|
|1|thanh_lang|tinh_lang_bi|35% / 100|candidate_quantity_rebase_existing_probability|
|1|thanh_lang|yeu_dan|3% / 1|candidate_quantity_rebase_existing_probability|
|1|hac_lang|tinh_lang_bi|30% / 100|candidate_quantity_rebase_existing_probability|
|1|hac_lang|yeu_dan|8% / 1|candidate_quantity_rebase_existing_probability|
|2|thiet_boi_hung|r02_hung_bi|35% / 100|proposed_new_ID|
|2|thiet_boi_hung|r02_tinh_hoa|10% / 1|proposed_new_ID|
|2|bich_thuy_xa|r02_xa_lan|35% / 100|proposed_new_ID|
|2|bich_thuy_xa|r02_tinh_hoa|10% / 1|proposed_new_ID|
|3|xich_diem_bao|tmb.monster.material.r03.bone|35% / 100|candidate_quantity_rebase_existing_probability|
|3|xich_diem_bao|tmb.monster.material.r03.essence|10% / 1|existing_discrete_essence|
R3 actual finite bone .35 qty1, essence .1 qty1; V3 candidate bone qty100 must not be presumed active. R4+ source rows are historical declared paths, not approval to activate or earned. Actual named and local leaders separate; do not infer actual elite from candidate atlas. 60 original profiles exact IDs are available in original [encyclopedia](TMB_PVE_MONSTER_ENCYCLOPEDIA.md); parsed 60 headings. No new camp, POI, monster, respawn or difficulty.
## 3. R1 exact HP0 sources and actual use
|Quái|Native HP0 material (legacy count)|Use / why hunt|Alternative|
|---|---|---|---|
|Trúc Thử truc_thu|linh_moc25%×1; thanh_linh_thao5%×1|Early wood and herb for actual construction, forge and medicine; supplementary, not primary production|Forest and Field|
|Thanh Lang thanh_lang|tinh_lang_bi35%×1; yeu_dan3%×1|Hide for eligible Forge Q3/Q4 and legacy BOM, essence for Phu/formation and eligible rare recipes|Hac Lang, authorized finite R1; alternative Q4 BOM where available|
|Hắc Lang hac_lang|tinh_lang_bi30%×1; yeu_dan8%×1|Tradeoff hide vs essence; choose by actual safe success and goal, not universal best|Thanh Lang, authorized finite route|
Native HP0 kill receipt validates canonical world, slot-generation/life, real HP0 and authoritative pending Combat journal. Zero drop valid; no loot for despawn, summons, unverified kill, double award after ACK. Existing per-kill commit deposits eligible personal merchandise only when actual pilot gates/owner satisfied; remaining goods in Warehouse. Do not imply every material in table personal. Continuous R1 and finite claim mutually exclusive. Finite ordinary regional personal allocation requires real win terminal, only normal roster without leader/Boss/summons, progression-ready members, and R24_SALE_PRICES allowlist. Allocation sorted, whole-count share/remainder, stack capacity; unallocated common stock stays Warehouse. Named/local/special/codex/gate supplies remain canonical common path. Latest claim reconstructs saved seed roster and HP0 exact identity before roll, preflight items, records claim, then existing commission/rare right. No change to any receipt path, ownership, EXP, cash or tax. D13 physical cargo vs current direct receipt/atomic120s return remains earlier HOLD; do not invent bag or partial return.
## 4. Boss / elite objective mapping — reuse exact dossiers
Existing source probabilities EQ08 (not new balance):
|Rank|Gear roll|Q1/Q2/Q3/Q4/Q5/Q6 conditional|Set attempt conditional gear|
|---|---:|---|---:|
|Ordinary|0.5%|85/15/0/0/0/0|0%|
|Elite|5%|35/40/20/5/0/0|5%|
|Leader / generic Boss|25%|0/45/40/13/2/0|15%|
|Đại Yêu|60%|0/0/55/30/13/2|35%|
|Yêu Vương|100%|0/0/0/65/30/5|60%|
Set attempt only 6 of10 slots, not guaranteed set. One gear +0 maximum per eligible actor; ordinary+elite cap6/region/hour24/sect/hour, Boss separate, keep. No direct Q3+ normal gear. No assumption each species has exclusive weapon. Actual named rank/eligible roster and active forge gate. Local rare blueprint6%, named10% according PVE03/09 source-backed audit, not table10 for local; actual encounter win and not-owned right, exact life identity, matching route. Blueprint is right to learn/craft, not completed item. No pity system added. Current 25 local encounters and9 named IDs:
- Thiết Bối Hùng · Thủ Lĩnh — `hunt_r02/c10/leader/thiet_boi_hung`
- Xích Diễm Báo · Thủ Lĩnh — `hunt_r03/c10/leader/xich_diem_bao`
- Hàn Sương Hồ · Thủ Lĩnh — `hunt_r04/c10/leader/han_suong_ho`
- Hồ Yêu Mị Sư · Thủ Lĩnh — `hunt_r05/c10/leader/ho_yeu_mi_su`
- Phù Văn Thạch Linh · Thủ Lĩnh — `hunt_r06/c10/leader/phu_van_thach_linh`
- Ảnh Dực Ma Sát · Thủ Lĩnh — `hunt_r07/c10/leader/anh_duc_ma_sat`
- Hàn Dực Yêu Nga · Thủ Lĩnh — `hunt_r08/c10/leader/han_duc_yeu_nga`
- Kim Vũ Ưng · Thủ Lĩnh — `hunt_r09/c10/leader/kim_vu_ung`
- Hắc Liên Ma Nữ · Thủ Lĩnh — `hunt_r10/c10/leader/hac_lien_ma_nu`
- Băng Phách Lộc · Thủ Lĩnh — `hunt_r12/c10/leader/bang_phach_loc`
- Hắc Vũ Yêu Tướng · Thủ Lĩnh — `hunt_r13/c10/leader/hac_vu_yeu_tuong`
- Bạch Cốt Yêu Nhân · Thủ Lĩnh — `hunt_r14/c10/leader/bach_cot_yeu_nhan`
- Hắc Phong Cùng Kỳ · Thủ Lĩnh — `hunt_r16/c10/leader/hac_phong_cung_ky`
- Bích Lân Yêu Cơ · Thủ Lĩnh — `hunt_r17/c10/leader/bich_lan_yeu_co`
- Huyền Uyên Ma Quân · Thủ Lĩnh — `hunt_r18/c10/leader/huyen_uyen_ma_quan`
- Bất Tử Huyết Ma · Thủ Lĩnh — `hunt_r19/c10/leader/bat_tu_huyet_ma`
- Vạn Kiếm Cơ Vệ · Thủ Lĩnh — `hunt_r21/c10/leader/van_kiem_co_ve`
- Hắc Nhật Ma Vương · Thủ Lĩnh — `hunt_r22/c10/leader/hac_nhat_ma_vuong`
- Thái Dương Kim Ô · Thủ Lĩnh — `hunt_r23/c10/leader/thai_duong_kim_o`
- Hỗn Độn Hung Thú · Thủ Lĩnh — `hunt_r24/c10/leader/hon_don_hung_thu`
- Vạn Cốt Huyết Hổ · Thủ Lĩnh — `hunt_r25/c10/leader/van_cot_huyet_ho`
- Hư Không Yêu Liên · Thủ Lĩnh — `hunt_r26/c10/leader/hu_khong_yeu_lien`
- Thái Cổ Cơ Hoàng · Thủ Lĩnh — `hunt_r27/c10/leader/thai_co_co_hoang`
- Hỗn Độn Cổ Thụ · Thủ Lĩnh — `hunt_r28/c10/leader/hon_don_co_thu`
- Hỗn Độn Yêu Thánh · Thủ Lĩnh — `hunt_r29/c10/leader/hon_don_yeu_thanh`
- Thiết Giáp Sơn Viên — `tmb.boss.thiet_giap_son_vien`
- Xích Viêm Lang Vương — `tmb.boss.xich_viem_lang_vuong`
- Bách Độc Chu Hậu — `tmb.boss.bach_doc_chu_hau`
- Lôi Ngục Tiên Tướng — `tmb.boss.loi_nguc_tien_tuong`
- Hàn Nguyệt Ảo Hậu — `tmb.boss.han_nguyet_ao_hau`
- U Minh Cổ Tiên — `tmb.boss.u_minh_co_tien`
- Cửu Tiêu Kiếp Long — `tmb.boss.cuu_tieu_kiep_long`
- Bất Diệt Huyết Ma Tôn — `tmb.boss.bat_diet_huyet_ma_ton`
- Thái Sơ Pháp Tắc Đế — `tmb.boss.thai_so_phap_tac_de`
Named rank reference from existing encyclopedia:
| [Thiết Giáp Sơn Viên](#boss-tmb-boss-thiet_giap_son_vien) | Thủ Lĩnh | R01.5 | Thanh Trúc Lâm | 30 |
| [Xích Viêm Lang Vương](#boss-tmb-boss-xich_viem_lang_vuong) | Đại Yêu | R01.7 | Bạch Thạch Khê | 60 |
| [Bách Độc Chu Hậu](#boss-tmb-boss-bach_doc_chu_hau) | Yêu Vương | R01.9 | Hắc Phong Cốc | 120 |
| [Lôi Ngục Tiên Tướng](#boss-tmb-boss-loi_nguc_tien_tuong) | Thủ Lĩnh | R11.6 | Tiên Linh Sơn | 60 |
| [Hàn Nguyệt Ảo Hậu](#boss-tmb-boss-han_nguyet_ao_hau) | Đại Yêu | R15.7 | Tiên Tủy Hải | 120 |
| [U Minh Cổ Tiên](#boss-tmb-boss-u_minh_co_tien) | Yêu Vương | R20.10 | Tiên Đế Di Cung | 240 |
| [Cửu Tiêu Kiếp Long](#boss-tmb-boss-cuu_tieu_kiep_long) | Thủ Lĩnh | R30.10 | Sáng Thế Thiên Khuyết | 90 |
| [Bất Diệt Huyết Ma Tôn](#boss-tmb-boss-bat_diet_huyet_ma_ton) | Đại Yêu | R30.10 | Sáng Thế Thiên Khuyết | 180 |
| [Thái Sơ Pháp Tắc Đế](#boss-tmb-boss-thai_so_phap_tac_de) | Yêu Vương | R30.10 | Sáng Thế Thiên Khuyết | 360 |
Player goal for ordinary: basic loot, progression, material demand, safe retreat. Elite: optional better gear profile if real encounter and authorized build. Leader: targeted blueprint/upgrade supplies with actual roster and readiness. Named Boss: optional high-grade gear, rare-right, crystal/ward and gated manual routes, not mandatory ordinary resource progression. Actual five difficulty choice, boss life/recovery/cooldown and current admission unchanged (ranked1–30 eligible grouped≤6; legacy exact6). High rank not "all Q6"; no loot if retreat/failed finite win. Enhancement supply crystal band1–5 and ward per existing source; use actual map/recipe/receipt and cap +25. No balance re-evaluation.
## 5. Material reverse index — all 76 previous entries, new usage view
Historical source status and consumer group reproduced read-only from PVE09 loot index at current doc pin, not new catalogue or proof every source/consumer is currently earned. Source/consumer details (exact material keys, BOM sample and drop route) remain in original [index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md); source rows above refreshed. For each item, UI should show which legal recipe currently lacks it, held/available/reserved, and where actual source exists. Protected Body gate/material must not auto-sell. H for source absence, candidate, missing recipe or absent actual admission.
|ID|Name|Historical source status|Consumer classes|
|---|---|---|---|
|bat_diet_than_cot|Bất Diệt Thần Cốt|CANDIDATE/RARE ROUTE, chưa có rơi trực tiếp trong phạm vi|Manifest cửa Luyện Thể|
|dai_la_kim_cot|Đại La Kim Cốt|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Manifest cửa Luyện Thể; Rare-right / rèn hiếm|
|hon_don_tuy_hoa|Hỗn Độn Tủy Hoa|CANDIDATE/RARE ROUTE, chưa có rơi trực tiếp trong phạm vi|Manifest cửa Luyện Thể|
|huyen_thiet|Huyền Thiết|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|huyet_thu_tinh_huyet|Huyết Thú Tinh Huyết|CANDIDATE/RARE ROUTE, chưa có rơi trực tiếp trong phạm vi|Manifest cửa Luyện Thể|
|linh_moc|Linh Mộc|SOURCE|Rèn thường; Rèn bộ; Nâng Lò Rèn; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn|
|linh_thu_cot_ngoc|Linh Thú Cốt Ngọc|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Manifest cửa Luyện Thể; Rare-right / rèn hiếm|
|linh_tuy|Linh Tủy|SOURCE|Manifest cửa Luyện Thể|
|r24.enhance.crystal.1|Phàm Giai Huyền Tinh|SOURCE|Cường hóa +25|
|r24.enhance.crystal.2|Linh Giai Huyền Tinh|SOURCE|Cường hóa +25|
|r24.enhance.crystal.3|Huyền Giai Huyền Tinh|SOURCE|Cường hóa +25|
|r24.enhance.crystal.4|Thiên Giai Huyền Tinh|SOURCE|Cường hóa +25|
|r24.enhance.crystal.5|Thần Giai Huyền Tinh|SOURCE|Cường hóa +25|
|r24.enhance.ward.1|Phàm Giai Hộ Luyện Phù|SOURCE|Bảo hộ cường hóa +25|
|r24.enhance.ward.2|Linh Giai Hộ Luyện Phù|SOURCE|Bảo hộ cường hóa +25|
|r24.enhance.ward.3|Huyền Giai Hộ Luyện Phù|SOURCE|Bảo hộ cường hóa +25|
|r24.enhance.ward.4|Thiên Giai Hộ Luyện Phù|SOURCE|Bảo hộ cường hóa +25|
|r24.enhance.ward.5|Thần Giai Hộ Luyện Phù|SOURCE|Bảo hộ cường hóa +25|
|than_thu_cot|Thần Thú Cốt|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn; Manifest cửa Luyện Thể|
|thanh_linh_thao|Thanh Linh Thảo|SOURCE|Luyện đan gốc; Manifest cửa Luyện Thể|
|thanh_thiet|Thanh Thiết|SOURCE|Rèn thường; Rèn bộ; Nâng Lò Rèn; Chế Phù; Nghiên cứu Phù|
|tien_thu_chan_cot|Tiên Thú Chân Cốt|CANDIDATE/RARE ROUTE, chưa có rơi trực tiếp trong phạm vi|Manifest cửa Luyện Thể|
|tinh_lang_bi|Tinh Lang Bì|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Manifest cửa Luyện Thể|
|tmb.monster.material.r03.bone|Yêu Cốt · Bích Thủy Đàm|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r03.essence|Tinh Hoa · Bích Thủy Đàm|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r04.bone|Yêu Cốt · Hắc Thạch Cổ Động|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r04.essence|Tinh Hoa · Hắc Thạch Cổ Động|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r05.bone|Yêu Cốt · Xích Diễm Cốc|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r05.essence|Tinh Hoa · Xích Diễm Cốc|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r06.bone|Yêu Cốt · U Minh Hoang Nguyên|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r06.essence|Tinh Hoa · U Minh Hoang Nguyên|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r07.bone|Yêu Cốt · Huyết Linh Uyên|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r07.essence|Tinh Hoa · Huyết Linh Uyên|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r08.bone|Yêu Cốt · Hư Phong Vực|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r08.essence|Tinh Hoa · Hư Phong Vực|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r09.bone|Yêu Cốt · Vạn Yêu Thành|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r09.essence|Tinh Hoa · Vạn Yêu Thành|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r10.bone|Yêu Cốt · Thiên Kiếp Hoang Địa|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r10.essence|Tinh Hoa · Thiên Kiếp Hoang Địa|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r11.bone|Yêu Cốt · Tiên Linh Sơn|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r12.bone|Yêu Cốt · Địa Tiên Cổ Điện|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r12.essence|Tinh Hoa · Địa Tiên Cổ Điện|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r13.bone|Yêu Cốt · Thiên Vũ Đài|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r13.essence|Tinh Hoa · Thiên Vũ Đài|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r14.bone|Yêu Cốt · Huyền Băng Thiên Hồ|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r14.essence|Tinh Hoa · Huyền Băng Thiên Hồ|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r15.bone|Yêu Cốt · Tiên Tủy Hải|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r15.essence|Tinh Hoa · Tiên Tủy Hải|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r16.bone|Yêu Cốt · Kim Tiên Cấm Địa|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r16.essence|Tinh Hoa · Kim Tiên Cấm Địa|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r17.bone|Yêu Cốt · Thái Ất Lôi Trì|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r17.essence|Tinh Hoa · Thái Ất Lôi Trì|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r18.bone|Yêu Cốt · Đại La Cốt Hải|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r19.bone|Yêu Cốt · Vạn Tiên Chiến Trường|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r19.essence|Tinh Hoa · Vạn Tiên Chiến Trường|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r20.bone|Yêu Cốt · Tiên Đế Di Cung|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r20.essence|Tinh Hoa · Tiên Đế Di Cung|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r21.essence|Tinh Hoa · Thần Mạch Sơn|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r22.bone|Yêu Cốt · Chân Thần Cổ Thành|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r22.essence|Tinh Hoa · Chân Thần Cổ Thành|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r23.bone|Yêu Cốt · Tinh Hà Thần Vực|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r23.essence|Tinh Hoa · Tinh Hà Thần Vực|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r24.bone|Yêu Cốt · Thiên Quân Cấm Uyên|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r24.essence|Tinh Hoa · Thiên Quân Cấm Uyên|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r25.bone|Yêu Cốt · Thần Vương Chiến Địa|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r25.essence|Tinh Hoa · Thần Vương Chiến Địa|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r26.bone|Yêu Cốt · Hỗn Nguyên Thần Hải|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r26.essence|Tinh Hoa · Hỗn Nguyên Thần Hải|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r27.bone|Yêu Cốt · Thần Đế Cổ Mộ|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r27.essence|Tinh Hoa · Thần Đế Cổ Mộ|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r28.bone|Yêu Cốt · Vô Tướng Thần Vực|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r28.essence|Tinh Hoa · Vô Tướng Thần Vực|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tmb.monster.material.r29.bone|Yêu Cốt · Hỗn Độn Biên Hoang|SOURCE|Rèn thường; Rèn bộ; Chế Pháp bảo; Nghiên cứu Pháp bảo; Tinh luyện Pháp bảo; Khắc Chân Văn|
|tmb.monster.material.r29.essence|Tinh Hoa · Hỗn Độn Biên Hoang|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Khắc Chân Văn; Rare-right / rèn hiếm|
|tu_van_thao|Tử Vân Thảo|SOURCE|Manifest cửa Luyện Thể|
|yeu_dan|Yêu Đan|SOURCE|Rèn thường; Nghiên cứu Pháp bảo; Chế Pháp bảo; Tinh luyện Pháp bảo; Chế Phù; Nghiên cứu Phù; Rare-right / rèn hiếm|
Parsed 76 entries. Do not infer absence in entire game from missing index; e.g. regional gathering separate. Four candidate/rare-only IDs bat_diet_than_cot, hon_don_tuy_hoa, huyet_thu_tinh_huyet, tien_thu_chan_cot no direct drop established in index; actual alternate source if any must be checked under owner contract, not grant. Preserve R10 regional gathering actual authored gate and R4+ HOLD. All 76 consumer matches previously scoped, not full game all BOMs. 
## 6. Eight professions — producer→consumer→PvE loop (design)
|Profession (canonical ID)|Direct PvE source/use|Action for player / meaningful specialization|Boundary|
|---|---|---|---|
|Khai khoáng mining|R1 finite thanh_thiet/huyen_thiet supplement; actual ore node primary|Read actual shortage by gear/tool/soil/array recipe, choose mine vs eligible route; Tinh tuyển forwards Forge refine|No ore from every stone monster; R2 no material rows; site4/10 unresolved|
|Khai lâm forestry|Trúc Thử and finite R1 linh_moc supplement|Supply weapon, medicine, Phu and array BOM; choose exact wood and regeneration plan|No added logging drops or forest grade; primary Forest|
|Linh thực herbalism|Trúc Thử thanh_linh_thao and R1 finite herb supply|Use existing seeds/soil/tools/5 techniques, actual herb quality or mutation → medicine|Special seeds only existing nursery/research/actual sample, no monster seed drop invented|
|Luyện đan alchemy|Actual herbs/ore/wood and lawful essence as defined by recipe; output survival/cultivation|Craft need-targeted Q1–4, choose recovery vs progress, use actual alternative six special herb BOM|No universal beast essence substitution or combat pill change; protect recovery|
|Luyện khí forging|tinh_lang_bi,yeu_dan,region bone/essence, actual rare right/crystal/ward|Q3/Q4/rare matching BOM, choose craft vs existing loot/slot, refine and tool, enhance+25|Q5/6 craft H rare-source scope; no weapon auto-equip, Sect ownership; no new rates|
|Giao thương logistics|Actual personal eligible ordinary loot and Sect surplus|Seller liquidity/internal BOM vs NPC quote, owner consent, use existing legal route; Thương hội future assigned service|No personal sale of every priced item; no new wage/claim until approval; no merchant XP from fallback|
|Phù lục talisman|wood/ore/yeu_dan and exact regional essence recipe|Hộ Thân Phù from real recipe, craft/learn/attune, life Phu paid XP and combat trigger only authorized|No free charges or universal monster drops of finished Phu; shared Forge|
|Trận pháp formation|Existing setup 3 wood+3 yeu_dan legacy, fee24LT,12min,7d; actual site consumer|Use real beneficiary and site for training or paid work, existing escort conditional; choose useful installation vs competing Forge|No extra Qi/yield, no global buffs, no stack with life Phu, new formations H|
Bách nghệ V4 64 nodes,24 directions,32 readable manuals and24 achievement candidates unchanged; materials read projection can link to relevant technique IDs e.g. KM-07/08, KL-05/08, LT-06/07, LD-03/08, LK-03/07/08, GT-01/07, PL-03/08, TP-02/05. Do not turn professions into drop multiplier or require Boss for every tool. One Warehouse and exact unit schemas. Actual producer attribution after pooled stock unavailable => no claim individual consumer achievement without proof.
Concrete vertical slices:
A early safe kit: forest/mine/field (or actual R1 supplemental drops)→known Q1 heal batch and Q1 sword→actual consumption/equip→next safe hunt. Do not gate first PvE on new merchant.
B targeted gear: ordinary wolf hide→lawful personal settlement or common Warehouse→actual Q3/Q4 Forge recipe with learned blueprint/gate/raw/refined; Q4 authorized no-essence alternate if exact row supports. Actual equipped item or preserved inventory, no manufactured source.
C supply from named/leader: valid finite win→actual rare-right/crystal/ward→learned recipe/eligible +25 upgrade→actual use. If blueprint fails or forge closed, continue legal ordinary craft, no new guarantee.
D mutation: field paid research/seed→special herb→exact alternate medicine→consumer; unrelated quái need not drop sample. Existing 30 paid research guarantee converts one100-unit lot only.
E support: wood and essence→Hộ Phù or site array at shared Forge→actual charged or paid XP effect→new legal job/hunt. No idle effect or extra source.
F liquidity: actual ordinary personal loot→existing internal funded need or external NPC→owner wallet→native medicine/gear use or free issue policy. Giao thương optional assigned service remains H. 
## 7. Bí kíp, bản vẽ and discovery routes
Five distinct knowledge sources: (1) archived codex/manual/fragments, (2) actual direct skill practice route, (3) Forge researched/learned ordinary blueprint, (4) actual rare-right Boss blueprint, (5) profession read-only manuals (V4 candidate, no item or XP). Do not confuse codex items with rare crafting rights or physical gear.
Red Team §15 source audit: 159 codices/150 archivable; candidate catalogue enabled=false, drop_profiles empty (not proof every skill impossible; opt-in feature and separate Boss victory route). p2_3_techniques view shows unavailable normal drops. Current hunting_map_v2 L596–624 calls V63SectArchiveSystem.boss_victory_manual and record_victory_codex_receipt on actual win; receipt failure rolls back warehouse mutation. Prior inspected archive source: gated Boss generation/actual win, unowned/unarchived score4, matching school2, branch1 and deterministic tie; actual availability depends gates. Current learning system direct_skill_source_reason checks actual practice/realm/predecessor/mastery/school etc; no assumption every TSS candidate runtime. D16 skill transmission design candidates not activation; no duplicate 1458 manual IDs, no new general manual drop. First archive uses actual manual stock, duplicate consumed for +1 research progress per prior source audit, restore consumes real fragments. Research-progress effect consumer OPEN (prior inspected paths no benefit found), so show warning and keep duplicate donation optional; no invented point shop or universal completion reward. Archive file path not resolved current turn, limitations explicit; reference existing audit rather than claim fresh verification.
|Collection class|Source|Ownership/knowledge state|Actual benefit / blocker|
|---|---|---|---|
|Bí kíp|Eligible actual Boss manual, other authored routes only|Held stock→archived→qualified personal learn|Learn real skill if gate; general drop empty, many HOLD|
|Mảnh bí kíp|Existing actual fragments only|Held→restore exact cost|Actual restored manual; no source invention|
|Bản vẽ phổ thông|Existing paid Forge research|Sect known→disciple learned|Actual recipe and materials|
|Bản vẽ hiếm|Eligible actual leader/named win6/10%|Rare-right known→personal learn→funded craft|Not instant equipment, actual gate/H|
|Bách nghệ điển tịch|V4 read-only knowledge view|Readable, not physical owned item|Guidance only; no fee/XP|
|Bộ trang bị|Actual earned instance from EQ08 or lawful craft|Owned by Sect, storage/equipped/retained|Matching set pieces/actual effect; no all-piece grant|
|Pháp bảo/Phù/Chân văn|Existing research/craft/attune/inscribe|Actual instance/knowledge|Only active valid consumer; rare H|
|Hạt giống/linh dược|Existing nursery/harvest/mutation/perennial|Actual seed/lot, grade/used|Real alternative BOM; no seed NPC market|
|Nguyên liệu|Actual loot/production/market|Held available/reserved/consumed|Exact recipe/Body gate; source H if unknown|
Catalogue counts historical:510 ordinary gear,2800 set pieces/24 lineages,275 artifacts,340 talismans,303 inscriptions,123 affix lines. V3 gear327/1962 variants not additive new gear. No percentage completion uses inaccessible registry as denominator for earned content.
## 8. Discovery and collection UX proposal — Vạn Vật Chí
Optional read-only workspace inside existing PvE/Atlas, not new building, ledger, item stash or quest system. Tabs Quái vật / Địa vực / Nguyên liệu / Bí kíp & Bản vẽ / Trang bị & Linh vật. 1280×720, dark jade/gold, item icons/actual portraits, map-first, short action labels, tooltip and exact state. Source-only profile may show silhouette or neutral icon until actual approved art; no fabricated runtime image.
Bestiary states: Registered (catalogue), Reachable (current valid source/admission), Encountered (actual event if retained), Defeated (actual eligible receipt), Material found (actual item receipt), Used (actual consumer). If receipt lacks identity mark unknown, do not infer historical defeat from item possession or vice versa. Each profile shows habitat/source ID, rank, real conditional drop and probability unit (per HP0/per finite actor/per victory), source type, effective admission/blocked, target consumer and actual available inventory. Candidate disabled info separate (not clickable route). Discovery doesn't grant stats, EXP, money or reward. No mandatory fog unlock or scan/probe, no physical collection specimens.
Atlas: existing 30 realm source cards, legacy R1 split, actual active route vs planned, R4+ H. Select target by desired resource/recipe and actual availability, not forced sequential map visit. Candidate ecological secrets/treasures/hidden caves H until authored actual source. Do not place new interactive map POI or create world inventory. Existing collection view can filter actual missing gear slots, actual known/learned blueprint, missing BOM, actual set effect. "Tìm nguồn" links exact lawful source; "Chế tạo" invokes existing permitted recipe only if learned; "Đang HOLD" explains why. "Đã thấy" not "Đã sở hữu"; sold/consumed not currently owned. Lifetime earned only if real retained receipt, otherwise unknown. No retroactive grant.
Hunting goal panel: select objective (basic loot, actual missing material, build slot, blueprint, challenge), choose source/actual difficulty, valid party, show medicine/current risk/estimated availability from existing state, stop when actual eligible goal reached or original safe limit; no auto Boss join or new scheduler. After return one receipt summary separates raw/gear/knowledge/material, personal vs Sect, no-drop, actual tax/commission and next lawful consumer. No guessed ETA for locked content. For collection achievement, use existing receipt as read-only milestone, no new reward. Data model proposed view fields (not Save schema): exact source_id, life/encounter/receipt_id where available, realm/region, item_id+unit_schema, status, held/available, actual acquired count if retained, current knowledge, blocked reason, consumer_ref. Aggregate using existing receipts/registries; no unbounded tick scan or per-frame whole catalogue. Future persistent history only if separate Save authorization, not here.
## 9. Real gaps and proposed decisions
|ID|Gap|Recommendation B (proposal only)|
|---|---|---|
|PC-01|Candidate vs current route confusing|Use explicit status/source atlas; no new ecology or drops|
|PC-02|R2 no ordinary material rows|Keep existing alternative supply and gear/commission; verify real deficit only when existing Q authorized, no rate or ID change|
|PC-03|Target farming vs same repeated grind|Read actual shortage/owner goal and legal source; no highest-only/mandatory all maps|
|PC-04|Ownership and return|Use current exact HP0/finite/merchant receipt, no new bag; D13 partial return HOLD|
|PC-05|Manual/fragment normal drop empty, duplicate points benefit uncertain|Show actual existing gated source and archive/learn status; no new drop/point reward, research consumer H|
|PC-06|Rare blueprint and set long-tail|Real right/gates/slot and current +25, no guarantee or rate changes, high-tier H|
|PC-07|Professions need consumers not every quái new material|Use 8 crosswalks and actual BOM; no duplicate refine/source/merchant|
|PC-08|Collection breadth but no proven complete bestiary|Vạn Vật Chí read-only projection, evidence states, no mandatory collection or new Save|
|PC-09|Goal/collection user interface|Existing PvE/Atlas first, no new scene authority/asset/runtime until separately approved|
All proposals pending owner votes, do not override existing PVE choices or ST/CD/GT pending votes. Recommended next: consolidated decision review of PC and earlier Bách nghệ/Giao thương, then exact source-to-consumer read-only UI specification if separately authorized; no more general PvE research or balance study. Q02/Q03 sequence, R4+ H unchanged. 
## 10. Limitations
This report reuses 94 profile dossiers and 76-item historical index; it refreshes exact current finite region rows, R1 HP0 and finite settlement, ownership and source crosswalk, not re-audits all 94 stat profiles, all 76 individual current source paths, every BOM, all skill studio or full archive call graph. Archive path retrieval failed; prior audit cited. Current source R24 regions 29, unique normal IDs 32; actual named/local conditional route statuses from prior pinned dossier not freshly run. No human playtest/runtime/Godot/CLI/CI, no claim earned acceptance. UI, collection states, objectives and PC votes are consultant proposals, not authorized implementation. No new source IDs, recipes, probabilities, wages, Save fields or economy calibration.
