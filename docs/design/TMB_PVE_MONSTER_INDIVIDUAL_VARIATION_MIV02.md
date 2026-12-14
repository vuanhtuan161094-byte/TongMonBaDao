# MIV02 — TOTAL BESTIARY CLOSURE / 60 exact species
14/12/2026 ICT · **OWNER_AUTHORIZED_RESEARCH / 60/60 PROFILE_CANDIDATES / ALL NEW NUMBERS OPEN / IMPLEMENTATION_NOT_GRANTED**.
Owner selected C — TOTAL BESTIARY CLOSURE at 5126ec86: A+B batch, all 60 species and individual variation MIV02, mutations/affinity/stats/bloodline/location/balance. This dossier is the scoped continuation of [MIV01](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV01.md) and MMD01–04, not a second authority/runtime. Read pin `5126ec868179cd68e46b1dd80313f7f1438b040d`; MMD04 new blob `d38992b8fd7605387de09795e4360452d24f6a07`. [CF02](TMB_COMBAT_FOUNDATION_DESIGN_CF02.md) FD01–08=B foundation directions, [Combat reset](../decisions/README.md#combat-decision-reset--owner-2026-12-12). E03=A exact60, 36 normal/23 elite/1 legacy boss; 25 separate local leader and9 named Boss =94 profiles, not 94 species. Preserve all effective non-combat LOCKs, ONE GAME, Save v5, source/admission/reward/economy/EXP/Body/+25, real HP0/receipt/lifecycle and scheduler, existing 30 hunters/40 live/20 camps/200 slots (R6 exception300), independent art/VFX. No source activation, runtime/code/data/CI/asset/Save/main merge/Codex Cloud. Only design to review.
Source blobs:
- docs/design/D16_MONSTER_ANCHOR_COMBAT_CANDIDATE.json 917114e1b31a162b157feb249e3e5c1c4465fbe2
- docs/design/D16_MONSTER_WORLD_CAMPS_CANDIDATE.json 22b66b1f577d9424eaf0271404a2f859810b7e11
- godot/src/simulation/combat/hunting_map_v2.gd 8207e7a970f815c322415cc6e08e50bb54439e8d
- godot/src/simulation/combat/monster_catalogue_v2.gd 63ae94b258b8f152a96a60c6d276121d7574a2b9
- docs/design/TMB_PVE10_POWER_BALANCE_EVIDENCE.json b5f690fad725e2eafe3413fdd299b69e223862c4
- godot/data/combat/r24_local_leaders.json 95a2752ef71e4da4f1ff03d4bc1a587e525cafec
- docs/design/TMB_PVE_MONSTER_MASTER_DESIGN.md dca73257f44494417580a6c0f35950871822a8f2
- docs/design/TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md 006e0bb1fbaf28d437acdf4cf6c2d5b52541d6b2
- docs/design/TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md 3393796ba449243b60ded36e778dffc59f914a2c
- docs/design/TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV01.md 1804a9a27b81d23edab04409623768f4ed603445
- docs/design/TMB_COMBAT_FOUNDATION_DESIGN_CF02.md e010eaacfb289d51102816b963df67d983bef23e

**Continuation ECO01–02 (14/12/2026):** [Detailed 25 local and9 named encounters](TMB_PVE_ENCOUNTER_DEEP_DESIGN_ECO01.md), [whole-roster balance and progression](TMB_PVE_ECOSYSTEM_BALANCE_AND_PROGRESSION.md). 94/94 first-pass detailed candidates; previous evidence remains historical. New numeric/AI/skill/phase/balance proposals OPEN, no runtime approval.


## 1. Completeness and source reconciliation
- Actual dossier inspection: all 60 unique exact species headings, counts 10+15+16+19, 780 secondary, 600 elemental, 720 typed numeric fields read from NEW columns, exact basic and every signature ref found in respective profile. All 60 have identity/role/lore, morphology, ecology/AI, basic/signature/trait, counterplay/art, source/loot. No runtime proof. [MMD01](TMB_PVE_MONSTER_MASTER_DESIGN.md) R1–3; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) R4–10; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) R11–20; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) R21–29 and R30 fallback. Primary HP/ATK/DEF source vs candidate tables retained raw/rounded display.
- 38 distinct direct ordinary/legacy encounter identities INCLUDING legacy Boss; 32 direct R24 normal, 6 legacy finite incl Boss, 22 no direct ordinary/legacy source; separate leader variant does not grant direct ordinary route. 3 continuous HP0 R1 species distinct from finite. R30 repeats R29.4 Vô Tướng Yêu Long; no new R30 species or conversion to R30.10. Local leader/named bosses own exact level/stat/affinity, never random. No extra source/loot or population/admission. Existing finite random roster weights and leader replacement unchanged.
- Rechecked 375 raw reference triples (300 source/D16 anchor +75 legacy route/difficulty recalculations) versus PVE10 rounded snapshots: 0 mismatch. Data source is not balance acceptance. Continuous slot exact levels remain unextracted; preserve source, no floor roll there without proof. Old MMD01/02 mixed D1/D2 baseline display, use exact source row per route; historical docs not rewritten or deemed approved. MMD03/04 integer display; max raw single-stat rounding error 4.3988% (low values). All old mechanical choices superseded by reset unless separately reselected. 
- Mythological provenance from MMD01–04 preserved: exact classical source, motif adaptation or ORIGINAL. No falsely claim all 60 named in Sơn Hải Kinh. Huyết mạch labels describe lore/shape and allowed affinity, no extra cultivation system or secret multiplier. For constructs use lõi lineage not biological bloodline. Titles Ma Vương/Quỷ Vương/Thần etc do not override tier. Sacred beasts are local guardian manifestations, not literal deities. No new art assets.

## 2. Unified individual schema / generator proposal
Species catalog (exact stable ID, race/subrace, immutable role/rank/native element, base skill refs + lore + explicit phenotype) × actual source region/slot × realm/tầng × D × life_id. Source baseline B_i(R,f,D,route) exact row already includes species/tier/role/D; no second G/tier. Core G=1.65^(R−1)×1.03^(T−1); proposed intra-realm shift F=1.03^(T−T_anchor) applied once, not extrapolation across realms. HP/ATK/DEF proposal integer `max(1,round_half_up(B_i×F×V_i×J_i))` once after product for NEW eligible life; raw audit source preserved, damage/receipt precision unchanged, no retroactive migration. Same existing life retains HP/HPmax/current stats/affinity at save/load/return. UI display integer, optional compact abbreviation with full integer. 13 secondary base channels per dossier unchanged except movement × profile; 10 resist as explicit, 12 typed pp independent, no hidden immunity. 
Variation has 3 bounded components (not stacking random rarity systems): **Thiên phú thể chất** (one profile), **thể chất vi sai** (one correlated micro grade), **huyết mạch dị hệ** (native or curated alternate). Neither is a new rank, loot table, reward/rare gear entitlement, or automatic extra skill. No random +all upgrade, no 10-element lottery, no high-roll stacking with elite tier. Visual variant named by whitelist; no separate combat multiplier beyond declared affinity/resist/packet conversion. Distinct 5 roles preserve mean at fixed floor before rounding, not equal real difficulty. Role weights same for all 59 candidate nonboss species to avoid hidden bias; actual species base and AI differ. Named/local leader/legacy boss fixed, no role, micro, affinity or floor roll. 

| Profile | Weight | HP factor | ATK factor | DEF factor | Move factor | Affinity resist bonus pp |
|---|---:|---:|---:|---:|---:|---:|
| Cân bằng | 50% | 1 | 1 | 1 | 1 | 0 |
| Huyết hậu | 15% | 1.12 | 0.94 | 1 | 1 | 0 |
| Hung công | 15% | 0.88 | 1.06 | 1 | 1 | 0 |
| Giáp hậu | 10% | 1 | 0.94 | 1.15 | 0.9 | 2 |
| Linh hoạt | 10% | 1 | 1.06 | 0.85 | 1.1 | -2 |

Micro grade j uniform{-2,-1,0,1,2}: HP×(1+.02j), ATK/DEF×(1−.01j). No AS/CD/crit jitter or typed-CC randomness. E[V]=E[J]=1; same-floor pre-round min/max HP .8448–1.1648, ATK .9212–1.0812, DEF .833–1.173. Movement changes path speed only; no automatic offensive skill bonus. Affinity resist ±2pp only if own channel >0, clamp0–100; no new immunity or resistance stacking. 
**Life admission:** first resolve actual source roster/admission and tier, then fixed realm/source, candidate floor domain, candidate profile/micro and affinity domain, then stats/geometry/skills/HPmax; do not reroll on failure/hit/tick/view, choice of gear, save/load, camera, scene, retreat, or difficulty re-open. Spawn only existing legal slot/life. Seed namespace version+existing world/encounter seed+exact slot or encounter actor identity+generation+species ID; domain-separated floor/profile/micro/affinity RNG; no consumption or mutation of loot/gear/EXP/roster/leader RNG. Use deterministic engine PRNG only after native proof, prototype hash not implementation. If missing durable generation/seed/version with Save v5, HOLD until migration-free evidence or explicit Save decision. Existing alive/engaged/pending HP0 actors retain state; new generation only after authoritative death+settled receipt+due respawn; finite encounter existing admission/settlement path. No new reward on re-open/reroll, no extra life or revive. 
**Elements:** 52 species allowed a single alternate at 15%, 8 fixed native (including one legacy Boss). For eligible alternate, swap native & alternate resist channels, other eight unchanged; apply role own-channel adjustment once; map specifically named packet elements, dependent DoT snapshot, trait, name, VFX/telegraph; physical basic remains physical if specified. A non-damage heal/guard/buff stays such. Keep actual effect p/duration/geometry/ratio, no auto new reactions, no automatic element-based immunity. If mapping/asset/consumer not ready, native fallback only, not fake element label. Source affinity and source skill stays unchanged until separate implementation. CF02 five-element cycle Kim>Mộc>Thổ>Thủy>Hỏa>Kim1.25/.8, extensions neutral; no blanket Fire>Ice, Yang>Yin, no dual-element double application. Use actual damage packet element, not inferred race. 
**Typed CC:** 12 specific bonuses from dossier + generic once, p=clamp(p0+hit−generic−typed,0,1); all proposed immunity false for 60 except if later explicit separate mechanic review. No automatic extra duration reduction. CF02 ordinary floor .25s, cast/(1+CS), CD/(1+CDR), CD normally on release, actual cancel policy requires review; no cap3. Per-target gen, one root/packet rights, actual HP loss/guard/shield/DoT/heal, no stat or reward from visuals. PVE-X leader/named mechanics separate. 

## 3. Per-zone level policy — not a new spawn authority
Display Lv=10(R−1)+T. Current actual source levels stay fixed. Three historical zone bands map c01–02 edge, c03–06 core, c07–10 deep. Base candidate anchor floor T: symmetric (T−1:25%,T:50%,T+1:25%); floor1 (1:60,2:30,3:10); floor10 (8:10,9:30,10:60); never cross realm or broaden map access. Edge multiply low/mid/high weights by2/1/.5; core unchanged; deep .5/1/2; normalize to exactly 100 integer tickets by largest remainder, ties low first. This changes difficulty by habitat and is a NEW proposal, not current physical zoning. Bounds stay within same three allowed floors; never random realm. 
| Anchor | Edge weights | Core weights | Deep weights |
|---|---|---|---|
| Floor1 | 1:78,2:19,3:3 | 1:60,2:30,3:10 | 1:38,2:37,3:25 |
| Floor5 | 4:45,5:44,6:11 | 4:25,5:50,6:25 | 4:11,5:45,6:44 |
| Floor10 | 8:25,9:38,10:37 | 8:10,9:30,10:60 | 8:3,9:19,10:78 |

Current actual R1 finite uses map floors 1/3/6 and source tier factors once; no floor/affinity roll until separately approved, role/micro fixed-floor comparator only. Continuous R1 exact slot floor/seed not extracted; HOLD rollout. R2–29 direct R24 finite exact anchor, floor proposal only after verifying physical subzone/topology and source eligibility; logical map/camp tables are not current physical camps. R30 fallback R29.4 entirely fixed (no floor/profile/micro/affinity random pending explicit review); source R29 itself may be proposed candidate; actual source stats unchanged. Cross-band elite candidate stays HOLD, no new encounter, even if species same rank. No candidate density/time respawn change; active caps unchanged. Local leader/named Boss level fixed, no accidental ordinary trait or random stacking. D1–5 independent.

## 4. Complete 60-species normalization and whitelist
All proposed (not active). Exact roster ID + dossier links + actual source vs HOLD + floor weights + lineage/alternate + integer reference stats; all 13 secondary/10 elemental/12 typed values from dossiers, not overwritten. Source R24 D1 if present; historical D16 for legacy or HOLD shown explicitly, legacy actual per region appendix. Floor weights are own realm only. 

| ID / name | Tier, race/subrace | Anchor Lv | Current declared direct source | D1 reference integer HP/ATK/DEF | Edge/core/deep floor weights | Native→alternate | Lineage / dossier |
|---|---|---:|---|---|---|---|---|
| truc_thu · Trúc Thử | normal/yeu_thu/yeu_thu | 1 | thanh_truc_lam R1.1; bach_thach_khe R1.3; hac_phong_coc R1.6 | 133/16/10 (HISTORICAL-D16 legacy candidate) | 1:78,2:19,3:3 / 1:60,2:30,3:10 / 1:38,2:37,3:25 | Mộc85%→Thổ15% | Thạch trúc; [MMD01](TMB_PVE_MONSTER_MASTER_DESIGN.md) |
| thanh_lang · Thanh Lang | normal/yeu_thu/yeu_thu | 1 | thanh_truc_lam R1.1; bach_thach_khe R1.3; hac_phong_coc R1.6 | 171/20/14 (HISTORICAL-D16 legacy candidate) | 1:78,2:19,3:3 / 1:60,2:30,3:10 / 1:38,2:37,3:25 | Mộc85%→Phong15% | Phong lang; [MMD01](TMB_PVE_MONSTER_MASTER_DESIGN.md) |
| hac_lang · Hắc Lang | normal/yeu_thu/yeu_thu | 1 | thanh_truc_lam R1.1; bach_thach_khe R1.3; hac_phong_coc R1.6 | 190/23/16 (HISTORICAL-D16 legacy candidate) | 1:78,2:19,3:3 / 1:60,2:30,3:10 / 1:38,2:37,3:25 | Âm85%→Phong15% | Hắc phong; [MMD01](TMB_PVE_MONSTER_MASTER_DESIGN.md) |
| nham_giap_thu · Nham Giáp Thú | elite/yeu_thu/yeu_thu | 1 | thanh_truc_lam R1.1 | 333/23/31 (HISTORICAL-D16 legacy candidate) | 1:78,2:19,3:3 / 1:60,2:30,3:10 / 1:38,2:37,3:25 | Thổ85%→Kim15% | Kim giáp; [MMD01](TMB_PVE_MONSTER_MASTER_DESIGN.md) |
| u_hon · U Hồn | normal/quy_toc/quy_toc | 3 | HOLD direct | 110/29/9 (HOLD) | 2:45,3:44,4:11 / 2:25,3:50,4:25 / 2:11,3:45,4:44 | Âm85%→Băng15% | Hàn hồn; [MMD01](TMB_PVE_MONSTER_MASTER_DESIGN.md) |
| huyet_lang_dau_dan · Huyết Lang Đầu Đàn | elite/yeu_thu/yeu_thu | 3 | bach_thach_khe R1.3; hac_phong_coc R1.6 | 299/31/19 (HISTORICAL-D16 legacy candidate) | 2:45,3:44,4:11 / 2:25,3:50,4:25 / 2:11,3:45,4:44 | Hỏa100% | Huyết hỏa cố định; [MMD01](TMB_PVE_MONSTER_MASTER_DESIGN.md) |
| hac_lang_vuong · Hắc Lang Vương | boss/yeu_thu/yeu_thu | 6 | thanh_truc_lam R1.1; bach_thach_khe R1.3; hac_phong_coc R1.6 | 633/40/26 (HISTORICAL-D16 legacy candidate) | FIXED | Âm100% | Vương huyết cố định; [MMD01](TMB_PVE_MONSTER_MASTER_DESIGN.md) |
| thiet_boi_hung · Thiết Bối Hùng | normal/yeu_thu/yeu_thu | 11 | hunt_r02 R2.1 | 451/24/57 (SOURCE-R24) | 1:78,2:19,3:3 / 1:60,2:30,3:10 / 1:38,2:37,3:25 | Kim85%→Thổ15% | Nham bối; [MMD01](TMB_PVE_MONSTER_MASTER_DESIGN.md) |
| bich_thuy_xa · Bích Thủy Xà | normal/yeu_thu/thuy_yeu | 19 | hunt_r02 R2.9 | 357/48/27 (SOURCE-R24) | 8:45,9:44,10:11 / 8:25,9:50,10:25 / 8:11,9:45,10:44 | Thủy85%→Băng15% | Hàn xà; [MMD01](TMB_PVE_MONSTER_MASTER_DESIGN.md) |
| xich_diem_bao · Xích Diễm Báo | normal/yeu_thu/yeu_thu | 24 | hunt_r03 R3.4 | 309/84/31 (SOURCE-R24) | 3:45,4:44,5:11 / 3:25,4:50,5:25 / 3:11,4:45,5:44 | Hỏa100% | Xích diễm cố định; [MMD01](TMB_PVE_MONSTER_MASTER_DESIGN.md) |
| han_suong_ho · Hàn Sương Hồ | elite/yeu_thu/yeu_thu | 37 | HOLD direct | 1307/135/113 (HOLD) | 6:45,7:44,8:11 / 6:25,7:50,8:25 / 6:11,7:45,8:44 | Băng85%→Thủy15% | Thủy sương; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| bich_nhan_toan_nghe · Bích Nhãn Toan Nghê | normal/yeu_thu/di_thu | 40 | hunt_r04 R4.10 | 1314/142/122 (SOURCE-R24) | 8:25,9:38,10:37 / 8:10,9:30,10:60 / 8:3,9:19,10:78 | Dương85%→Kim15% | Kim nghê; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| ho_yeu_mi_su · Hồ Yêu Mị Sư | elite/yeu_thu/yeu_nhan | 48 | HOLD direct | 2759/242/210 (HOLD) | 7:45,8:44,9:11 / 7:25,8:50,9:25 / 7:11,8:45,9:44 | Kim85%→Âm15% | U mị; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| dang_hon_quy · Đăng Hồn Quỷ | elite/quy_toc/quy_toc | 47 | HOLD direct | 1242/275/100 (HOLD) | 6:45,7:44,8:11 / 6:25,7:50,8:25 / 6:11,7:45,8:44 | Âm85%→Hỏa15% | Xích đăng; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| bach_ho_tran_vuc · Bạch Hổ Trấn Vực | normal/linh_thu/than_thu | 42 | hunt_r05 R5.2 | 2085/110/263 (SOURCE-R24) | 1:45,2:44,3:11 / 1:25,2:50,3:25 / 1:11,2:45,3:44 | Dương85%→Kim15% | Kim hổ; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| cot_giap_ma_tuong · Cốt Giáp Ma Tướng | normal/ma_toc/ma_toc | 59 | hunt_r06 R6.9 | 3473/374/324 (SOURCE-R24) | 8:45,9:44,10:11 / 8:25,9:50,10:25 / 8:11,9:45,10:44 | Thổ85%→Âm15% | U cốt; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| phu_van_thach_linh · Phù Văn Thạch Linh | elite/linh_thu/khoi_loi | 58 | HOLD direct | 4552/400/346 (HOLD) | 7:45,8:44,9:11 / 7:25,8:50,9:25 / 7:11,8:45,9:44 | Thổ85%→Kim15% | Kim phù; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| anh_duc_ma_sat · Ảnh Dực Ma Sát | normal/ma_toc/ma_toc | 62 | hunt_r07 R7.2 | 3894/374/308 (SOURCE-R24) | 1:45,2:44,3:11 / 1:25,2:50,3:25 / 1:11,2:45,3:44 | Phong85%→Âm15% | U dực; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| vo_dau_quy_tuong · Vô Đầu Quỷ Tướng | normal/quy_toc/quy_toc | 63 | hunt_r07 R7.3 | 2538/628/220 (SOURCE-R24) | 2:45,3:44,4:11 / 2:25,3:50,4:25 / 2:11,3:45,4:44 | Âm85%→Thổ15% | Cốt vực; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| han_duc_yeu_nga · Hàn Dực Yêu Nga | elite/yeu_thu/trung_yeu | 79 | HOLD direct | 8439/1210/790 (HOLD) | 8:45,9:44,10:11 / 8:25,9:50,10:25 / 8:11,9:45,10:44 | Băng85%→Phong15% | Phong dực; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| hac_lan_ngu_yeu · Hắc Lân Ngư Yêu | normal/yeu_thu/thuy_yeu | 75 | hunt_r08 R8.5 | 8402/905/783 (SOURCE-R24) | 4:45,5:44,6:11 / 4:25,5:50,6:25 / 4:11,5:45,6:44 | Âm85%→Thủy15% | Thủy lân; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| kim_vu_ung · Kim Vũ Ưng | normal/yeu_thu/yeu_thu | 85 | hunt_r09 R9.5 | 13863/1493/1292 (SOURCE-R24) | 4:45,5:44,6:11 / 4:25,5:50,6:25 / 4:11,5:45,6:44 | Kim85%→Phong15% | Phong vũ; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| hac_lien_ma_nu · Hắc Liên Ma Nữ | elite/ma_toc/ma_toc | 98 | HOLD direct | 15648/3461/1258 (HOLD) | 7:45,8:44,9:11 / 7:25,8:50,9:25 / 7:11,8:45,9:44 | Âm85%→Mộc15% | Mộc liên; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| da_du_quy · Dạ Du Quỷ | elite/quy_toc/quy_toc | 99 | HOLD direct | 27039/2548/2285 (HOLD) | 8:45,9:44,10:11 / 8:25,9:50,10:25 / 8:11,9:45,10:44 | Âm85%→Băng15% | Hàn dạ; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| bach_cot_cuu_anh · Bạch Cốt Cửu Anh | normal/yeu_thu/di_thu | 99 | hunt_r10 R10.9 | 31363/1648/3954 (SOURCE-R24) | 8:45,9:44,10:11 / 8:25,9:50,10:25 / 8:11,9:45,10:44 | Thổ85%→Âm15% | U cốt; [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md) |
| u_minh_mieu · U Minh Miêu | normal/yeu_thu/yeu_thu | 101 | hunt_r11 R11.1 | 40851/2147/5151 (SOURCE-R24) | 1:78,2:19,3:3 / 1:60,2:30,3:10 / 1:38,2:37,3:25 | Âm85%→Phong15% | Phong ảnh; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| huyen_vu_tran_hai · Huyền Vũ Trấn Hải | elite/linh_thu/than_thu | 108 | HOLD direct | 55676/4887/4229 (HOLD) | 7:45,8:44,9:11 / 7:25,8:50,9:25 / 7:11,8:45,9:44 | Thủy85%→Thổ15% | Thạch giáp; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| liet_hoa_su · Liệt Hỏa Sư | normal/yeu_thu/yeu_thu | 114 | hunt_r12 R12.4 | 28037/7612/2767 (SOURCE-R24) | 3:45,4:44,5:11 / 3:25,4:50,5:25 / 3:11,4:45,5:44 | Hỏa100% | Liệt hỏa cố định; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| bang_phach_loc · Băng Phách Lộc | elite/yeu_thu/yeu_thu | 117 | HOLD direct | 77550/7408/5210 (HOLD) | 6:45,7:44,8:11 / 6:25,7:50,8:25 / 6:11,7:45,8:44 | Băng85%→Thủy15% | Thủy linh; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| hac_vu_yeu_tuong · Hắc Vũ Yêu Tướng | normal/yeu_thu/yeu_nhan | 129 | hunt_r13 R13.9 | 95263/11959/8076 (SOURCE-R24) | 8:45,9:44,10:11 / 8:25,9:50,10:25 / 8:11,9:45,10:44 | Âm85%→Phong15% | Phong vũ; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| bach_cot_yeu_nhan · Bạch Cốt Yêu Nhân | normal/yeu_thu/yeu_nhan | 132 | hunt_r14 R14.2 | 71950/19533/7100 (SOURCE-R24) | 1:45,2:44,3:11 / 1:25,2:50,3:25 / 1:11,2:45,3:44 | Thổ85%→Âm15% | Âm cốt; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| hac_giac_yeu_vien · Hắc Giác Yêu Viên | normal/yeu_thu/yeu_thu | 146 | hunt_r15 R15.6 | 351013/18445/44258 (SOURCE-R24) | 5:45,6:44,7:11 / 5:25,6:50,7:25 / 5:11,6:45,7:44 | Âm85%→Thổ15% | Nham giác; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| quy_hoa_phap_su · Quỷ Hỏa Pháp Sư | normal/quy_toc/quy_toc | 141 | hunt_r15 R15.1 | 131436/32510/11374 (SOURCE-R24) | 1:78,2:19,3:3 / 1:60,2:30,3:10 / 1:38,2:37,3:25 | Hỏa100% | Quỷ hỏa cố định; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| dia_nguc_ma_soai · Địa Ngục Ma Soái | normal/ma_toc/ma_toc | 153 | hunt_r16 R16.3 | 201759/54774/19910 (SOURCE-R24) | 2:45,3:44,4:11 / 2:25,3:50,4:25 / 2:11,3:45,4:44 | Âm85%→Hỏa15% | Hỏa ngục; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| hac_phong_cung_ky · Hắc Phong Cùng Kỳ | elite/yeu_thu/di_thu | 158 | HOLD direct | 560884/65022/42128 (HOLD) | 7:45,8:44,9:11 / 7:25,8:50,9:25 / 7:11,8:45,9:44 | Phong85%→Âm15% | U phong; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| bich_lan_yeu_co · Bích Lân Yêu Cơ | elite/yeu_thu/yeu_nhan | 168 | HOLD direct | 1123500/98608/85338 (HOLD) | 7:45,8:44,9:11 / 7:25,8:50,9:25 / 7:11,8:45,9:44 | Kim85%→Thủy15% | Thủy lân; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| am_ha_quy_tuong · Âm Hà Quỷ Tướng | elite/quy_toc/quy_toc | 167 | HOLD direct | 505825/111893/40673 (HOLD) | 6:45,7:44,8:11 / 6:25,7:50,8:25 / 6:11,7:45,8:44 | Thủy85%→Âm15% | U hà; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| bang_phach_giao · Băng Phách Giao | normal/yeu_thu/thuy_yeu | 164 | hunt_r17 R17.4 | 654198/76462/47122 (SOURCE-R24) | 3:45,4:44,5:11 / 3:25,4:50,5:25 / 3:11,4:45,5:44 | Băng85%→Thủy15% | Hàn thủy; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| huyen_uyen_ma_quan · Huyền Uyên Ma Quân | normal/ma_toc/ma_toc | 179 | hunt_r18 R18.9 | 1414362/152350/131847 (SOURCE-R24) | 8:45,9:44,10:11 / 8:25,9:50,10:25 / 8:11,9:45,10:44 | Âm85%→Thổ15% | Trọng uyên; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| bat_tu_huyet_ma · Bất Tử Huyết Ma | normal/ma_toc/ma_toc | 182 | hunt_r19 R19.2 | 1366850/152419/149485 (SOURCE-R24) | 1:45,2:44,3:11 / 1:25,2:50,3:25 / 1:11,2:45,3:44 | Âm100% | Huyết ma cố định; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| cuu_thien_phuong_hoang · Cửu Thiên Phượng Hoàng | normal/linh_thu/than_thu | 197 | hunt_r20 R20.7 | 4421603/232344/557506 (SOURCE-R24) | 6:45,7:44,8:11 / 6:25,7:50,8:25 / 6:11,7:45,8:44 | Dương85%→Hỏa15% | Xích vũ; [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md) |
| huyet_nguyet_quy_vuong · Huyết Nguyệt Quỷ Vương | normal/quy_toc/quy_toc | 206 | hunt_r21 R21.6 | 3074703/760507/266080 (SOURCE-R24) | 5:45,6:44,7:11 / 5:25,6:50,7:25 / 5:11,6:45,7:44 | Âm100% | Huyết nguyệt cố định; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| van_kiem_co_ve · Vạn Kiếm Cơ Vệ | elite/linh_thu/khoi_loi | 208 | HOLD direct | 8327389/730885/632526 (HOLD) | 7:45,8:44,9:11 / 7:25,8:50,9:25 / 7:11,8:45,9:44 | Kim85%→Thổ15% | Thạch tâm; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| hac_nhat_ma_vuong · Hắc Nhật Ma Vương | elite/ma_toc/ma_toc | 218 | HOLD direct | 6371723/1409481/512346 (HOLD) | 7:45,8:44,9:11 / 7:25,8:50,9:25 / 7:11,8:45,9:44 | Hỏa100% | Hắc nhật cố định; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| cuu_u_thi_hoang · Cửu U Thi Hoàng | elite/quy_toc/quy_toc | 219 | HOLD direct | 11825647/1037719/780825 (HOLD) | 8:45,9:44,10:11 / 8:25,9:50,10:25 / 8:11,9:45,10:44 | Âm85%→Thổ15% | Cốt địa; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| hu_khong_thien_chu · Hư Không Thiên Chu | normal/yeu_thu/trung_yeu | 220 | hunt_r22 R22.10 | 8400287/867336/782288 (SOURCE-R24) | 8:25,9:38,10:37 / 8:10,9:30,10:60 / 8:3,9:19,10:78 | Thổ85%→Mộc15% | Mộc tơ; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| hu_khong_linh_mieu · Hư Không Linh Miêu | normal/yeu_thu/yeu_thu | 223 | hunt_r23 R23.3 | 11932765/1497992/923193 (SOURCE-R24) | 2:45,3:44,4:11 / 2:25,3:50,4:25 / 2:11,3:45,4:44 | Mộc85%→Phong15% | Phong miêu; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| thai_duong_kim_o · Thái Dương Kim Ô | elite/linh_thu/than_thu | 230 | HOLD direct | 17170681/2153237/1488114 (HOLD) | 8:25,9:38,10:37 / 8:10,9:30,10:60 / 8:3,9:19,10:78 | Kim85%→Hỏa15% | Nhật diễm; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| hon_don_hung_thu · Hỗn Độn Hung Thú | normal/yeu_thu/di_thu | 240 | hunt_r24 R24.10 | 29396887/3166525/2740388 (SOURCE-R24) | 8:25,9:38,10:37 / 8:10,9:30,10:60 / 8:3,9:19,10:78 | Dương85%→Âm15% | U hỗn; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| van_cot_huyet_ho · Vạn Cốt Huyết Hổ | elite/yeu_thu/yeu_thu | 249 | HOLD direct | 29481252/6521512/2370568 (HOLD) | 8:45,9:44,10:11 / 8:25,9:50,10:25 / 8:11,9:45,10:44 | Thổ85%→Âm15% | U cốt hổ; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| cuu_u_yeu_ton · Cửu U Yêu Tôn | normal/yeu_thu/yeu_nhan | 249 | hunt_r25 R25.9 | 41664537/4869685/2713782 (SOURCE-R24) | 8:45,9:44,10:11 / 8:25,9:50,10:25 / 8:11,9:45,10:44 | Kim85%→Âm15% | U kim; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| hu_khong_yeu_lien · Hư Không Yêu Liên | normal/yeu_thuc/moc_yeu | 254 | hunt_r26 R26.4 | 35444469/8766945/3067310 (SOURCE-R24) | 3:45,4:44,5:11 / 3:25,4:50,5:25 / 3:11,4:45,5:44 | Mộc85%→Thủy15% | Thủy liên; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| cuu_u_huyet_hat · Cửu U Huyết Hạt | normal/yeu_thu/trung_yeu | 256 | hunt_r26 R26.6 | 57248213/6845427/4609988 (SOURCE-R24) | 5:45,6:44,7:11 / 5:25,6:50,7:25 / 5:11,6:45,7:44 | Thổ85%→Âm15% | U độc; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| diet_gioi_ma_su · Diệt Giới Ma Sư | normal/yeu_thu/yeu_thu | 268 | hunt_r27 R27.8 | 94937815/12871569/8692084 (SOURCE-R24) | 7:45,8:44,9:11 / 7:25,8:50,9:25 / 7:11,8:45,9:44 | Âm85%→Hỏa15% | Ma diễm; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| thai_co_co_hoang · Thái Cổ Cơ Hoàng | elite/linh_thu/khoi_loi | 270 | HOLD direct | 157726781/17023791/9257244 (HOLD) | 8:25,9:38,10:37 / 8:10,9:30,10:60 / 8:3,9:19,10:78 | Thổ85%→Kim15% | Kim cơ; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| hon_nguyen_lan_thu · Hỗn Nguyên Lân Thú | normal/yeu_thu/yeu_thu | 271 | hunt_r28 R28.1 | 203436066/10690030/25650634 (SOURCE-R24) | 1:78,2:19,3:3 / 1:60,2:30,3:10 / 1:38,2:37,3:25 | Mộc85%→Thổ15% | Địa lân; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| hon_don_co_thu · Hỗn Độn Cổ Thụ | elite/yeu_thuc/moc_yeu | 277 | HOLD direct | 142351419/28689339/10037600 (HOLD) | 6:45,7:44,8:11 / 6:25,7:50,8:25 / 6:11,7:45,8:44 | Mộc85%→Thổ15% | Thạch mộc; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| vo_tuong_yeu_long · Vô Tướng Yêu Long | normal/yeu_thu/yeu_thu | 284 | hunt_r29 R29.4; hunt_r30 R29.4 fixed fallback | 139624555/37905768/13778739 (SOURCE-R24) | 3:45,4:44,5:11 / 3:25,4:50,5:25 / 3:11,4:45,5:44 | Mộc85%→Phong15% | Phong long; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| hon_don_yeu_thanh · Hỗn Độn Yêu Thánh | elite/yeu_thu/yeu_nhan | 288 | HOLD direct | 457488717/40153262/34749614 (HOLD) | 7:45,8:44,9:11 / 7:25,8:50,9:25 / 7:11,8:45,9:44 | Kim85%→Thổ15% | Thạch luân; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |
| hon_nguyen_ma_than · Hỗn Nguyên Ma Thần | elite/ma_toc/ma_toc | 286 | HOLD direct | 228038681/45958650/16079651 (HOLD) | 5:45,6:44,7:11 / 5:25,6:50,7:25 / 5:11,6:45,7:44 | Âm85%→Hỏa15% | Hỏa uyên; [MMD04](TMB_PVE_MONSTER_MASTER_DESIGN_MMD04.md) |

Dossier links open the corresponding file; search the exact species ID in its heading. Legacy fixed Boss display anchor not substituted for actual region. MMD01–04 retain full skill/trait/counterplay/lore cards. All 60 affinity mappings including fixed decisions below, old25 newly authored, later35 carried from MMD03/04. 

| Species | Allowed lineage | Exact conversion / restrictions |
|---|---|---|
| truc_thu | Thạch trúc | Mộc Ảnh Tập Mộc→Thổ, tên Thạch Ảnh Tập, lá/bụi đá; mark giữ; basic physical. |
| thanh_lang | Phong lang | Affinity Mộc→Phong, Lang Quần Khiếu buff giữ, VFX tiếng hú gió; basic physical. Không đổi race/bầy. |
| hac_lang | Hắc phong | Hắc Nha Đột Âm→Phong, stun giữ, vệt gió đen; basic physical. |
| nham_giap_thu | Kim giáp | Affinity Thổ→Kim, skill/trait shield giữ, mảnh giáp kim, không tăng phản damage; basic physical. |
| u_hon | Hàn hồn | Basic và U Mạch Hấp Linh Âm→Băng, heal giữ, không thêm freeze. |
| huyet_lang_dau_dan | Huyết hỏa cố định | Hỏa là bản sắc huyết khiếu, không biến ngẫu nhiên; skill ally buff không đổi. |
| hac_lang_vuong | Vương huyết cố định | Legacy Boss fixed, không profile/micro/floor/affinity roll; actual finite map floor source. |
| thiet_boi_hung | Nham bối | Affinity Kim→Thổ, Kim Bối Phản Thế shield giữ, tên Nham Bối Hộ Thân; basic physical; leader fixed. |
| bich_thuy_xa | Hàn xà | Thủy Tiễn Thủy→Băng, tên Hàn Tiễn, slow giữ, không auto freeze; basic physical. |
| xich_diem_bao | Xích diễm cố định | Hỏa gắn tên và burn payload; không random. |
| han_suong_ho | Thủy sương | Signature/trait Băng→Thủy, slow giữ, không freeze; basic physical, leader fixed. |
| bich_nhan_toan_nghe | Kim nghê | Toan Nghê Hống Dương→Kim, giảm ATK giữ; basic physical. |
| ho_yeu_mi_su | U mị | Basic/signature/trait Kim→Âm, silence giữ; không thêm mind control. |
| dang_hon_quy | Xích đăng | Truy Ảnh và trait contact Âm→Hỏa nếu có packet; mark giữ, trait lách không damage, basic physical; direct HOLD. |
| bach_ho_tran_vuc | Kim hổ | Affinity Dương→Kim, Trấn Uy DR giữ, không thêm pen; basic physical. |
| cot_giap_ma_tuong | U cốt | Cốt Kích Hoành Tảo Thổ→Âm, knockback giữ, basic physical. |
| phu_van_thach_linh | Kim phù | Thạch Phù Chấn/trait Thổ→Kim, root giữ, phù văn kim; basic physical; leader fixed. |
| anh_duc_ma_sat | U dực | Ma Dực Độc Phong direct và poison snapshot Phong→Âm, poison budget giữ; basic physical. |
| vo_dau_quy_tuong | Cốt vực | Basic và Quỷ Tướng Tỏa Vực Âm→Thổ, slow giữ, pháp kỳ cốt thạch. |
| han_duc_yeu_nga | Phong dực | Basic, Hàn Dực Xuyên Giáp/trait Băng→Phong, shred giữ; không tự thêm pen. |
| hac_lan_ngu_yeu | Thủy lân | Hắc Lân Thủy Tảo Âm→Thủy, slow giữ; basic physical. |
| kim_vu_ung | Phong vũ | Kim Vũ Lao Vân Kim→Phong, tên Phong Vũ Lao Vân, pen giữ, basic physical; leader fixed. |
| hac_lien_ma_nu | Mộc liên | Basic và Hắc Liên Ấn/trait Âm→Mộc, mark giữ, sen xanh; không spawn. |
| da_du_quy | Hàn dạ | Basic và Dạ Vực/trait Âm→Băng, root giữ, không thêm freeze; direct HOLD. |
| bach_cot_cuu_anh | U cốt | Affinity Thổ→Âm, Cửu Cốt Kiên Thân shield giữ, 9 đầu một actor; basic physical. |
| u_minh_mieu | Phong ảnh | **Proposed affinity whitelist:** native Âm85%; Phong ảnh (Phong) 15%. Basic physical giữ nguyên; U Miêu Hoán Ảnh đổi packet từ Âm sang Phong, vệt gió đen, mark không đổi. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime. |
| huyen_vu_tran_hai | Thạch giáp | **Proposed affinity whitelist:** native Thủy85%; Thạch giáp (Thổ) 15%. Trấn Triều đổi packet Thủy→Thổ và VFX sóng đá; shield giữ nguyên; rùa-rắn vẫn là một actor. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime. |
| liet_hoa_su | Liệt hỏa cố định | **Proposed affinity whitelist:** 100% native Hỏa; no alternate. |
| bang_phach_loc | Thủy linh | **Proposed affinity whitelist:** native Băng85%; Thủy linh (Thủy) 15%. Affinity Băng→Thủy, basic physical và kỹ năng hồi không đổi; màu sương→thủy quang, không biến heal thành damage. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime. |
| hac_vu_yeu_tuong | Phong vũ | **Proposed affinity whitelist:** native Âm85%; Phong vũ (Phong) 15%. Trùng Kích đổi packet Âm→Phong, cùng hình học/stun, VFX lông và gió. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime. |
| bach_cot_yeu_nhan | Âm cốt | **Proposed affinity whitelist:** native Thổ85%; Âm cốt (Âm) 15%. Tập Sát packet Thổ→Âm, shred giữ nguyên; cốt khí đen lam, basic physical. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime. |
| hac_giac_yeu_vien | Nham giác | **Proposed affinity whitelist:** native Âm85%; Nham giác (Thổ) 15%. Affinity Âm→Thổ, basic physical, guard không damage, màu Thổ; không tự thêm skill. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime. |
| quy_hoa_phap_su | Quỷ hỏa cố định | **Proposed affinity whitelist:** 100% native Hỏa; no alternate. |
| dia_nguc_ma_soai | Hỏa ngục | **Proposed affinity whitelist:** native Âm85%; Hỏa ngục (Hỏa) 15%. Phá Trận Âm→Hỏa, cùng shred/geometry; VFX tro lửa, basic physical. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime. |
| hac_phong_cung_ky | U phong | **Proposed affinity whitelist:** native Phong85%; U phong (Âm) 15%. Cuồng Tập/trait đổi packet Phong→Âm, giữ gió đen visual, geometry/p/knockback giữ. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime. |
| bich_lan_yeu_co | Thủy lân | **Proposed affinity whitelist:** native Kim85%; Thủy lân (Thủy) 15%. Kim Tỏa/trait và basic Kim đổi packet Thủy, đổi tên hiển thị Thủy Tỏa (cùng ref), silence giữ nguyên; tạo visual xích nước. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime. |
| am_ha_quy_tuong | U hà | **Proposed affinity whitelist:** native Thủy85%; U hà (Âm) 15%. Đoạt Ảnh/trait đổi Thủy→Âm, slow giữ nguyên; nước đen visual, basic physical. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime. |
| bang_phach_giao | Hàn thủy | **Proposed affinity whitelist:** native Băng85%; Hàn thủy (Thủy) 15%. Thổ Tức đổi Băng→Thủy, slow giữ, màu hơi lạnh thành dòng nước; không tự đổi thành Lôi. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime. |
| huyen_uyen_ma_quan | Trọng uyên | **Proposed affinity whitelist:** native Âm85%; Trọng uyên (Thổ) 15%. Trọng Kích Âm→Thổ, knockback giữ, VFX hắc thạch. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime. |
| bat_tu_huyet_ma | Huyết ma cố định | **Proposed affinity whitelist:** 100% native Âm; no alternate. |
| cuu_thien_phuong_hoang | Xích vũ | **Proposed affinity whitelist:** native Dương85%; Xích vũ (Hỏa) 15%. Dương Viêm đổi packet Dương→Hỏa và burn payload cùng hệ theo skill, tên hiển thị Xích Vũ Viêm; basic physical, không thêm revive. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime. |
| huyet_nguyet_quy_vuong | Huyết nguyệt cố định | **MIV02 affinity candidate:** native Âm100%, no alternate. |
| van_kiem_co_ve | Thạch tâm | **MIV02 affinity candidate:** native Kim85%, Thạch tâm Thổ15%. Basic và signature/trait Kim→Thổ, kiếm đá, pen giữ; đổi tên hiển thị Thạch Kiếm Phi Trận. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| hac_nhat_ma_vuong | Hắc nhật cố định | **MIV02 affinity candidate:** native Hỏa100%, no alternate. |
| cuu_u_thi_hoang | Cốt địa | **MIV02 affinity candidate:** native Âm85%, Cốt địa Thổ15%. Basic/signature/trait Âm→Thổ, xích cốt thạch; root giữ. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| hu_khong_thien_chu | Mộc tơ | **MIV02 affinity candidate:** native Thổ85%, Mộc tơ Mộc15%. Signature direct Thổ→Mộc, poison snapshot inherits Mộc packet element; root/poison odds giữ, tơ xanh; basic physical. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| hu_khong_linh_mieu | Phong miêu | **MIV02 affinity candidate:** native Mộc85%, Phong miêu Phong15%. Signature Mộc→Phong, mark giữ, vệt lá thành gió; basic physical. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| thai_duong_kim_o | Nhật diễm | **MIV02 affinity candidate:** native Kim85%, Nhật diễm Hỏa15%. Basic và Nhật Mang/trait Kim→Hỏa, tên hiển thị Nhật Diễm Mang, shred giữ, lông hỏa vàng; không thêm burn tự động. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| hon_don_hung_thu | U hỗn | **MIV02 affinity candidate:** native Dương85%, U hỗn Âm15%. Nộ Chấn Dương→Âm, knockback giữ; lõi quang tím tối; basic physical. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| van_cot_huyet_ho | U cốt hổ | **MIV02 affinity candidate:** native Thổ85%, U cốt hổ Âm15%. Liệp Sát/trait Thổ→Âm, heal/mark giữ, cốt khí tím đen; basic physical. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| cuu_u_yeu_ton | U kim | **MIV02 affinity candidate:** native Kim85%, U kim Âm15%. Kim Trảm Kim→Âm, tên U Trảm, pen giữ; basic physical. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| hu_khong_yeu_lien | Thủy liên | **MIV02 affinity candidate:** native Mộc85%, Thủy liên Thủy15%. Basic và Tỏa Mạch Mộc→Thủy, root giữ, cánh sen nước. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| cuu_u_huyet_hat | U độc | **MIV02 affinity candidate:** native Thổ85%, U độc Âm15%. Direct/poison packet Thổ→Âm, cùng poison budget; không đổi thành damage độc riêng. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| diet_gioi_ma_su | Ma diễm | **MIV02 affinity candidate:** native Âm85%, Ma diễm Hỏa15%. Ma Hống Âm→Hỏa, giảm ATK giữ; không tự burn. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| thai_co_co_hoang | Kim cơ | **MIV02 affinity candidate:** native Thổ85%, Kim cơ Kim15%. Basic và Trọng Pháo/trait Thổ→Kim, shred giữ, pháp đạn kim; không thêm pen. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| hon_nguyen_lan_thu | Địa lân | **MIV02 affinity candidate:** native Mộc85%, Địa lân Thổ15%. Affinity Mộc→Thổ, basic physical, shield không damage, giáp đá và tên Địa Giáp. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| hon_don_co_thu | Thạch mộc | **MIV02 affinity candidate:** native Mộc85%, Thạch mộc Thổ15%. Basic và Sinh Mạch/trait Mộc→Thổ, heal giữ, thân rễ đá; không thêm shield. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| vo_tuong_yeu_long | Phong long | **MIV02 affinity candidate:** native Mộc85%, Phong long Phong15%. Long Tức Mộc→Phong, slow giữ, hơi gió; basic physical. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| hon_don_yeu_thanh | Thạch luân | **MIV02 affinity candidate:** native Kim85%, Thạch luân Thổ15%. Kim Luân/trait Kim→Thổ, đổi tên Thạch Luân, pen giữ; basic physical. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |
| hon_nguyen_ma_than | Hỏa uyên | **MIV02 affinity candidate:** native Âm85%, Hỏa uyên Hỏa15%. Basic và Ma Vực/trait Âm→Hỏa, heal giữ, vòng lửa; không thêm burn. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed. |

### Per-species proposed resistance and stat vector checksum table
Raw base secondary order move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction. Element order metal/wood/water/fire/earth/lightning/wind/ice/yang/nether (%). Typed order stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down (pp). 60×35 channels extracted and checked from four dossiers; actual runtime fields not changed. Use source-vs-proposal per individual dossier.

| ID | 13 secondary | 10 element resists | 12 typed bonuses |
|---|---|---|---|
| truc_thu | 0.92/-0.05/0/0/0.03/1.5/0/0.02/0/0/0/0/0 | 0/15/5/0/5/0/0/0/0/0 | 0/0/5/0/0/10/0/0/0/0/0/0 |
| thanh_lang | 1.08/0.05/0/0/0.05/1.5/0/0/0/0.03/0/0/0 | 0/18/5/0/5/0/10/0/0/0 | 5/10/10/0/0/5/0/5/0/0/0/0 |
| hac_lang | 1.16/0.08/0/0/0.07/1.65/0/0.03/0.03/0.03/0/0/0 | 0/0/0/0/5/0/10/0/0/20 | 8/5/15/0/0/5/0/10/5/0/0/0 |
| nham_giap_thu | 0.72/-0.12/-0.05/0/0.04/1.5/0.1/0/0/0.08/0.06/0/0.04 | 8/0/5/8/25/0/0/10/0/0 | 20/15/15/10/5/10/10/35/10/5/0/5 |
| u_hon | 1.05/0/0.08/0/0.04/1.5/0/0/0.08/0.06/0/0.05/0 | 0/0/0/0/0/0/0/10/0/25 | 0/15/5/10/0/20/0/15/0/0/0/0 |
| huyet_lang_dau_dan | 1.12/0.06/0/0/0.07/1.65/0.04/0.02/0.04/0.06/0/0/0 | 0/5/0/25/5/0/5/0/0/5 | 12/10/10/0/5/5/15/10/10/5/0/0 |
| hac_lang_vuong | 1.02/0/0/0/0.08/1.65/0.1/0.04/0.05/0.12/0.02/0.03/0 | 5/0/0/0/8/0/10/0/0/28 | 20/15/20/10/15/10/0/25/15/10/5/5 |
| thiet_boi_hung | 0.92/-0.07/0/0/0.045/1.6/0.02/0/0/0.03/0.04/0/0 | 24/5/0/0/12/5/0/5/0/0 | 15/10/10/5/5/10/0/30/5/0/0/5 |
| bich_thuy_xa | 0.95/-0.08/0.02/0/0.04/1.55/0/0.03/0.04/0.03/0/0/0 | 0/5/25/8/0/0/0/12/0/0 | 5/5/15/10/0/18/8/5/0/0/0/0 |
| xich_diem_bao | 1.18/0.06/0/0/0.08/1.7/0.02/0.05/0.03/0.03/0/0/0 | 0/5/0/26/5/0/8/0/0/0 | 8/5/18/0/0/5/15/5/0/0/0/0 |
| han_suong_ho | 1.15/0.05/0.08/0/0.07/1.55/0.06/0/0.08/0.1/0/0/0 | 0/5/12/0/0/0/5/32/0/5 | 8/10/30/35/5/8/0/5/5/0/0/0 |
| bich_nhan_toan_nghe | 0.96/-0.04/0/0/0.055/1.6/0.04/0/0.04/0.045/0.02/0/0 | 5/0/0/8/10/0/5/0/25/0 | 12/8/8/5/10/5/5/18/12/0/0/10 |
| ho_yeu_mi_su | 1.02/0/0.1/0/0.06/1.55/0.06/0.02/0.12/0.12/0/0/0 | 28/5/0/0/0/0/5/0/0/8 | 8/8/10/5/20/10/0/5/18/15/0/0 |
| dang_hon_quy | 1.18/0.04/0.06/0/0.08/1.7/0.04/0.05/0.08/0.1/0/0.03/0 | 0/0/0/0/0/0/8/12/0/30 | 5/12/10/15/8/25/0/18/0/10/0/0 |
| bach_ho_tran_vuc | 0.92/-0.08/0/0/0.045/1.6/0.05/0/0.025/0.06/0.06/0/0.02 | 12/0/0/8/5/0/5/0/28/0 | 18/12/12/8/10/10/5/25/12/5/0/10 |
| cot_giap_ma_tuong | 1.05/0.1/0/0/0.08/1.6/0.04/0.03/0.04/0.05/0.02/0/0 | 8/0/0/0/22/0/0/5/0/12 | 15/10/12/8/5/22/0/25/8/0/0/10 |
| phu_van_thach_linh | 0.78/-0.1/-0.03/0/0.045/1.5/0.1/0/0.1/0.13/0.05/0/0.04 | 10/0/6/8/32/5/0/10/0/0 | 22/20/18/15/8/18/10/38/12/8/0/8 |
| anh_duc_ma_sat | 1.32/-0.08/0.04/0/0.045/1.65/0.02/0.02/0.09/0.045/0/0/0.04 | 0/5/0/0/0/0/28/0/0/10 | 5/5/18/0/5/32/0/5/0/0/0/0 |
| vo_dau_quy_tuong | 1.1/-0.12/0.08/0/0.035/1.65/0.03/0.02/0.1/0.06/0/0/0 | 0/0/0/0/5/0/5/8/0/28 | 8/15/10/10/10/25/0/20/5/8/0/0 |
| han_duc_yeu_nga | 1.15/0.03/0.08/0/0.065/1.6/0.05/0.04/0.1/0.1/0/0/0 | 0/0/12/0/0/0/12/34/0/0 | 5/5/28/35/8/10/0/3/0/0/0/0 |
| hac_lan_ngu_yeu | 0.98/-0.02/0/0/0.06/1.65/0.03/0.02/0.04/0.05/0.025/0/0 | 5/0/18/0/5/0/0/8/0/24 | 10/12/15/8/5/18/5/16/8/0/0/5 |
| kim_vu_ung | 1.24/0.1/0/0/0.09/1.6/0.02/0.06/0.035/0.04/0/0/0 | 26/0/0/0/0/5/18/0/0/0 | 5/5/16/0/0/5/0/4/0/0/0/0 |
| hac_lien_ma_nu | 1.05/0.02/0.12/0/0.075/1.65/0.06/0.05/0.12/0.12/0/0.025/0 | 0/5/0/0/5/0/5/8/0/32 | 8/12/12/12/16/22/0/10/10/18/0/0 |
| da_du_quy | 1.08/-0.04/0.1/0/0.045/1.55/0.06/0/0.14/0.13/0/0/0 | 0/0/0/0/0/0/6/15/0/30 | 8/20/18/15/12/28/0/20/8/12/0/0 |
| bach_cot_cuu_anh | 0.8/-0.1/-0.04/0/0.045/1.6/0.08/0/0.025/0.08/0.05/0/0.04 | 8/0/8/8/30/0/0/10/0/12 | 22/18/18/12/10/28/8/35/15/8/0/10 |
| u_minh_mieu | 1.26/-0.04/0/0/0.05/1.7/0.05/0.01/0.04/0.06/0.04/0/0 | 0/5/0/0/7/0/10/8/0/27 | 10/8/18/10/5/12/0/10/8/5/0/0 |
| huyen_vu_tran_hai | 0.76/-0.09/-0.04/0/0.055/1.55/0.1/0/0.07/0.13/0.06/0/0.04 | 8/0/36/5/13/0/0/12/8/0 | 22/18/22/15/10/20/8/38/15/8/0/10 |
| liet_hoa_su | 1.12/0.04/0/0/0.08/1.65/0.02/0.04/0.045/0.035/0/0/0 | 0/5/0/32/5/0/10/0/5/0 | 8/5/15/0/5/5/20/8/5/0/0/0 |
| bang_phach_loc | 1.1/0.03/0.12/0/0.045/1.6/0.07/0/0.06/0.12/0/0/0 | 0/10/15/0/0/0/8/33/0/0 | 8/15/30/38/12/8/0/6/8/0/0/0 |
| hac_vu_yeu_tuong | 1.22/-0.06/0/0/0.06/1.65/0.03/0.04/0.05/0.045/0.01/0/0 | 0/0/0/0/0/0/18/0/0/26 | 10/8/18/5/5/10/0/10/5/0/0/0 |
| bach_cot_yeu_nhan | 1.28/0.05/0/0/0.075/1.7/0.03/0.05/0.06/0.045/0/0/0 | 8/0/0/0/22/0/5/10/0/15 | 8/10/12/10/8/22/0/12/5/0/5/0 |
| hac_giac_yeu_vien | 0.98/-0.08/0/0/0.045/1.6/0.07/0/0.03/0.07/0.05/0/0.02 | 7/0/0/0/15/0/0/0/0/26 | 18/12/12/8/8/15/0/30/10/5/0/8 |
| quy_hoa_phap_su | 1.1/-0.06/0.12/0/0.045/1.7/0.03/0.02/0.09/0.055/0/0.02/0 | 0/0/0/30/0/0/0/0/0/15 | 8/12/10/0/14/20/20/8/5/0/0/0 |
| dia_nguc_ma_soai | 1.02/0.05/0/0/0.07/1.6/0.035/0.06/0.07/0.045/0/0/0 | 5/0/0/8/5/0/0/0/0/28 | 12/8/12/5/8/10/5/14/8/5/0/0 |
| hac_phong_cung_ky | 1.28/0.08/0/0/0.085/1.7/0.06/0.05/0.07/0.09/0/0/0 | 0/0/0/0/0/0/35/0/0/14 | 10/8/24/5/5/12/0/10/8/0/0/0 |
| bich_lan_yeu_co | 1.08/0.03/0.1/0/0.065/1.6/0.06/0.04/0.12/0.11/0/0/0 | 32/0/12/0/0/5/5/0/0/0 | 10/10/15/8/20/12/0/8/12/5/0/0 |
| am_ha_quy_tuong | 1.15/0.05/0.04/0/0.075/1.65/0.05/0.04/0.08/0.1/0/0.025/0 | 0/0/31/8/0/0/0/12/0/18 | 8/12/18/15/8/20/5/10/5/5/0/0 |
| bang_phach_giao | 1.2/-0.08/0/0/0.045/1.7/0.04/0.03/0.075/0.06/0.02/0/0 | 0/0/16/0/5/0/8/35/0/0 | 15/12/32/38/8/10/0/20/8/0/0/5 |
| huyen_uyen_ma_quan | 1.06/0.1/0.06/0/0.08/1.7/0.04/0.04/0.08/0.06/0.025/0/0 | 5/0/0/0/10/0/0/0/0/28 | 15/12/15/8/12/18/0/20/10/5/0/8 |
| bat_tu_huyet_ma | 1.12/-0.08/0.04/0/0.055/1.55/0.04/0.02/0.07/0.06/0/0.06/0.04 | 0/0/0/12/0/0/0/0/0/29 | 12/10/12/5/8/25/12/12/5/0/0/5 |
| cuu_thien_phuong_hoang | 1.02/-0.05/0.04/0/0.05/1.65/0.07/0/0.06/0.08/0.045/0/0.025 | 5/5/0/20/5/0/12/0/34/0 | 16/10/20/0/12/8/18/15/10/5/0/5 |
| huyet_nguyet_quy_vuong | 1.06/-0.06/0.1/0/0.06/1.65/0.04/0.03/0.1/0.07/0/0.02/0 | 0/0/0/8/0/0/0/8/0/31 | 10/12/15/12/12/24/5/12/8/8/0/0 |
| van_kiem_co_ve | 0.96/-0.03/0.08/0/0.065/1.65/0.08/0.08/0.08/0.12/0.03/0/0.04 | 36/0/0/0/12/8/5/0/0/0 | 15/12/14/12/8/22/5/28/10/5/0/8 |
| hac_nhat_ma_vuong | 1.1/0.04/0.1/0/0.08/1.7/0.05/0.05/0.1/0.11/0/0/0 | 0/0/0/35/0/0/5/0/5/15 | 8/10/12/0/12/12/25/8/8/5/0/0 |
| cuu_u_thi_hoang | 0.91/-0.04/0.1/0/0.05/1.6/0.08/0/0.14/0.14/0.025/0/0.02 | 0/0/0/0/8/0/0/13/0/34 | 15/25/22/20/12/32/0/25/10/10/0/10 |
| hu_khong_thien_chu | 1.02/-0.04/0/0/0.05/1.6/0.04/0.02/0.095/0.06/0.02/0/0.02 | 5/5/0/0/28/0/0/5/0/10 | 10/25/18/8/5/28/0/18/5/0/0/5 |
| hu_khong_linh_mieu | 1.32/0.08/0/0/0.08/1.7/0.025/0.045/0.05/0.045/0/0/0 | 0/30/5/0/5/0/15/0/0/0 | 5/5/16/0/0/8/0/5/0/0/0/0 |
| thai_duong_kim_o | 1.18/0.05/0.08/0/0.07/1.65/0.06/0.06/0.1/0.1/0/0/0 | 34/0/0/16/0/0/10/0/12/0 | 6/5/22/0/10/5/18/5/0/0/0/0 |
| hon_don_hung_thu | 1.05/-0.05/0/0/0.055/1.65/0.06/0.02/0.05/0.08/0.04/0/0.02 | 5/0/0/10/10/0/0/0/30/8 | 18/12/15/10/10/18/8/32/12/8/0/8 |
| van_cot_huyet_ho | 1.24/0.06/0/0/0.085/1.7/0.055/0.055/0.075/0.1/0/0.025/0.02 | 8/0/0/6/30/0/0/0/0/14 | 12/8/16/5/5/20/8/14/5/5/0/0 |
| cuu_u_yeu_ton | 1.11/0.05/0/0/0.07/1.65/0.035/0.065/0.06/0.05/0/0/0 | 28/0/0/0/6/0/0/0/0/12 | 12/8/15/5/8/10/0/12/8/0/0/5 |
| hu_khong_yeu_lien | 0.82/-0.07/0.13/0/0.045/1.6/0.04/0/0.12/0.07/0/0/0 | 0/32/13/0/5/0/0/0/0/8 | 10/22/15/8/10/15/0/20/5/5/0/0 |
| cuu_u_huyet_hat | 1.03/-0.05/0/0/0.06/1.6/0.035/0.025/0.09/0.05/0.02/0/0.02 | 5/0/0/0/28/0/0/0/0/12 | 10/10/12/5/5/35/0/18/8/0/0/5 |
| diet_gioi_ma_su | 1.13/0.04/0/0/0.075/1.65/0.04/0.04/0.065/0.05/0.02/0/0 | 5/0/0/8/5/0/8/0/0/29 | 13/8/16/5/8/10/5/18/8/5/0/10 |
| thai_co_co_hoang | 0.82/-0.08/0.06/0/0.055/1.65/0.1/0.04/0.1/0.13/0.05/0/0.04 | 15/0/0/6/36/5/0/0/0/0 | 24/18/18/10/10/25/8/38/12/8/0/10 |
| hon_nguyen_lan_thu | 0.92/-0.08/-0.02/0/0.045/1.6/0.07/0/0.04/0.075/0.055/0/0.03 | 0/35/10/0/12/0/0/0/8/0 | 18/12/18/8/10/12/0/28/12/5/0/8 |
| hon_don_co_thu | 0.72/-0.1/0.06/0/0.045/1.6/0.1/0/0.1/0.14/0.04/0/0.04 | 0/38/12/0/15/0/0/0/0/8 | 22/25/20/12/10/22/0/40/12/8/0/10 |
| vo_tuong_yeu_long | 1.16/0.03/0.04/0/0.08/1.7/0.04/0.045/0.07/0.06/0/0/0 | 0/31/10/0/5/0/12/0/5/0 | 12/8/20/5/8/12/0/15/8/0/0/5 |
| hon_don_yeu_thanh | 1.05/0.04/0/0/0.075/1.65/0.075/0.075/0.08/0.12/0.035/0/0 | 36/0/0/0/10/5/0/0/0/8 | 17/12/16/8/10/10/5/25/12/5/0/10 |
| hon_nguyen_ma_than | 1.03/-0.03/0.12/0/0.06/1.65/0.07/0.03/0.12/0.13/0.02/0.02/0 | 5/0/0/10/5/0/0/8/0/36 | 15/15/18/12/18/25/8/18/12/10/0/5 |

### Actual legacy finite region stats, all D1–5 (source formula, integer display only)
| Region / species | Source floor | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| thanh_truc_lam/truc_thu | R1.1 | 100/13/9 | 133/16/10 | 186/18/12 | 259/22/13 | 359/26/15 |
| thanh_truc_lam/thanh_lang | R1.1 | 128/17/12 | 171/20/14 | 239/24/15 | 333/28/17 | 462/33/20 |
| thanh_truc_lam/hac_lang | R1.1 | 143/19/14 | 190/23/16 | 266/27/18 | 371/32/21 | 513/38/23 |
| thanh_truc_lam/nham_giap_thu | R1.1 | 250/19/28 | 333/23/31 | 467/27/35 | 650/32/40 | 900/38/45 |
| thanh_truc_lam/hac_lang_vuong | R1.1 | 410/28/20 | 546/34/22 | 765/41/25 | 1065/48/28 | 1475/57/33 |
| bach_thach_khe/truc_thu | R1.3 | 106/14/10 | 141/17/11 | 198/20/12 | 275/23/14 | 381/27/16 |
| bach_thach_khe/thanh_lang | R1.3 | 136/18/13 | 181/21/15 | 254/25/16 | 354/30/18 | 490/35/21 |
| bach_thach_khe/hac_lang | R1.3 | 151/20/15 | 202/24/17 | 282/29/19 | 393/34/22 | 544/40/25 |
| bach_thach_khe/huyet_lang_dau_dan | R1.3 | 224/25/17 | 299/31/19 | 419/36/21 | 584/43/24 | 808/51/27 |
| bach_thach_khe/hac_lang_vuong | R1.3 | 435/30/21 | 580/36/24 | 811/43/27 | 1130/51/30 | 1565/60/34 |
| hac_phong_coc/truc_thu | R1.6 | 116/15/11 | 154/18/12 | 216/21/14 | 301/25/15 | 416/30/18 |
| hac_phong_coc/thanh_lang | R1.6 | 149/19/14 | 198/23/16 | 278/28/18 | 387/33/20 | 535/39/23 |
| hac_phong_coc/hac_lang | R1.6 | 165/22/16 | 220/27/19 | 308/31/21 | 430/37/24 | 595/44/27 |
| hac_phong_coc/huyet_lang_dau_dan | R1.6 | 245/28/18 | 327/34/21 | 458/40/23 | 638/47/26 | 883/56/30 |
| hac_phong_coc/hac_lang_vuong | R1.6 | 475/33/23 | 633/40/26 | 887/47/29 | 1235/56/33 | 1710/66/38 |

### 30 source map bands
| Map | Declared direct ordinary source (fixed level) | Separate local leader or named origin | Candidate normal/elite roster |
|---|---|---|---|
| hunt_r01 Thanh Trúc Lâm | legacy 3 finite zones above, continuous separate | Legacy regions; named Thiết Giáp Sơn Viên R1.5 / Xích Viêm Lang Vương R1.7 / Bách Độc Chu Hậu R1.9 | truc_thu, thanh_lang, hac_lang, u_hon / nham_giap_thu, huyet_lang_dau_dan |
| hunt_r02 Linh Vụ Sơn | thiet_boi_hung R2.1; bich_thuy_xa R2.9 | hunt_r02/c10/leader/thiet_boi_hung R2.1 | thiet_boi_hung, bich_thuy_xa / nham_giap_thu, huyet_lang_dau_dan |
| hunt_r03 Bích Thủy Đàm | xich_diem_bao R3.4 | hunt_r03/c10/leader/xich_diem_bao R3.4 | xich_diem_bao / han_suong_ho |
| hunt_r04 Hắc Thạch Cổ Động | bich_nhan_toan_nghe R4.10 | hunt_r04/c10/leader/han_suong_ho R4.7 | bich_nhan_toan_nghe / han_suong_ho |
| hunt_r05 Xích Diễm Cốc | bach_ho_tran_vuc R5.2 | hunt_r05/c10/leader/ho_yeu_mi_su R5.8 | bach_ho_tran_vuc / ho_yeu_mi_su, dang_hon_quy |
| hunt_r06 U Minh Hoang Nguyên | cot_giap_ma_tuong R6.9 | hunt_r06/c10/leader/phu_van_thach_linh R6.8 | cot_giap_ma_tuong / phu_van_thach_linh |
| hunt_r07 Huyết Linh Uyên | anh_duc_ma_sat R7.2; vo_dau_quy_tuong R7.3 | hunt_r07/c10/leader/anh_duc_ma_sat R7.2 | anh_duc_ma_sat, vo_dau_quy_tuong / phu_van_thach_linh |
| hunt_r08 Hư Phong Vực | hac_lan_ngu_yeu R8.5 | hunt_r08/c10/leader/han_duc_yeu_nga R8.9 | hac_lan_ngu_yeu / han_duc_yeu_nga |
| hunt_r09 Vạn Yêu Thành | kim_vu_ung R9.5 | hunt_r09/c10/leader/kim_vu_ung R9.5 | kim_vu_ung / han_duc_yeu_nga |
| hunt_r10 Thiên Kiếp Hoang Địa | bach_cot_cuu_anh R10.9 | hunt_r10/c10/leader/hac_lien_ma_nu R10.8 | bach_cot_cuu_anh / hac_lien_ma_nu, da_du_quy |
| hunt_r11 Tiên Linh Sơn | u_minh_mieu R11.1 | Lôi Ngục Tiên Tướng R11.6 | u_minh_mieu / huyen_vu_tran_hai |
| hunt_r12 Địa Tiên Cổ Điện | liet_hoa_su R12.4 | hunt_r12/c10/leader/bang_phach_loc R12.7 | liet_hoa_su / bang_phach_loc |
| hunt_r13 Thiên Vũ Đài | hac_vu_yeu_tuong R13.9 | hunt_r13/c10/leader/hac_vu_yeu_tuong R13.9 | hac_vu_yeu_tuong / bang_phach_loc |
| hunt_r14 Huyền Băng Thiên Hồ | bach_cot_yeu_nhan R14.2 | hunt_r14/c10/leader/bach_cot_yeu_nhan R14.2 | bach_cot_yeu_nhan / — |
| hunt_r15 Tiên Tủy Hải | hac_giac_yeu_vien R15.6; quy_hoa_phap_su R15.1 | Hàn Nguyệt Ảo Hậu R15.7 | hac_giac_yeu_vien, quy_hoa_phap_su / hac_phong_cung_ky |
| hunt_r16 Kim Tiên Cấm Địa | dia_nguc_ma_soai R16.3 | hunt_r16/c10/leader/hac_phong_cung_ky R16.8 | dia_nguc_ma_soai / hac_phong_cung_ky |
| hunt_r17 Thái Ất Lôi Trì | bang_phach_giao R17.4 | hunt_r17/c10/leader/bich_lan_yeu_co R17.8 | bang_phach_giao / bich_lan_yeu_co, am_ha_quy_tuong |
| hunt_r18 Đại La Cốt Hải | huyen_uyen_ma_quan R18.9 | hunt_r18/c10/leader/huyen_uyen_ma_quan R18.9 | huyen_uyen_ma_quan / bich_lan_yeu_co, am_ha_quy_tuong |
| hunt_r19 Vạn Tiên Chiến Trường | bat_tu_huyet_ma R19.2 | hunt_r19/c10/leader/bat_tu_huyet_ma R19.2 | bat_tu_huyet_ma / — |
| hunt_r20 Tiên Đế Di Cung | cuu_thien_phuong_hoang R20.7 | U Minh Cổ Tiên R20.10 | cuu_thien_phuong_hoang / van_kiem_co_ve |
| hunt_r21 Thần Mạch Sơn | huyet_nguyet_quy_vuong R21.6 | hunt_r21/c10/leader/van_kiem_co_ve R21.8 | huyet_nguyet_quy_vuong / van_kiem_co_ve |
| hunt_r22 Chân Thần Cổ Thành | hu_khong_thien_chu R22.10 | hunt_r22/c10/leader/hac_nhat_ma_vuong R22.8 | hu_khong_thien_chu / hac_nhat_ma_vuong, cuu_u_thi_hoang |
| hunt_r23 Tinh Hà Thần Vực | hu_khong_linh_mieu R23.3 | hunt_r23/c10/leader/thai_duong_kim_o R23.10 | hu_khong_linh_mieu / thai_duong_kim_o |
| hunt_r24 Thiên Quân Cấm Uyên | hon_don_hung_thu R24.10 | hunt_r24/c10/leader/hon_don_hung_thu R24.10 | hon_don_hung_thu / thai_duong_kim_o |
| hunt_r25 Thần Vương Chiến Địa | cuu_u_yeu_ton R25.9 | hunt_r25/c10/leader/van_cot_huyet_ho R25.9 | cuu_u_yeu_ton / van_cot_huyet_ho |
| hunt_r26 Hỗn Nguyên Thần Hải | hu_khong_yeu_lien R26.4; cuu_u_huyet_hat R26.6 | hunt_r26/c10/leader/hu_khong_yeu_lien R26.4 | hu_khong_yeu_lien, cuu_u_huyet_hat / van_cot_huyet_ho |
| hunt_r27 Thần Đế Cổ Mộ | diet_gioi_ma_su R27.8 | hunt_r27/c10/leader/thai_co_co_hoang R27.10 | diet_gioi_ma_su / thai_co_co_hoang |
| hunt_r28 Vô Tướng Thần Vực | hon_nguyen_lan_thu R28.1 | hunt_r28/c10/leader/hon_don_co_thu R28.7 | hon_nguyen_lan_thu / hon_don_co_thu |
| hunt_r29 Hỗn Độn Biên Hoang | vo_tuong_yeu_long R29.4 | hunt_r29/c10/leader/hon_don_yeu_thanh R29.8 | vo_tuong_yeu_long / hon_don_yeu_thanh, hon_nguyen_ma_than |
| hunt_r30 Sáng Thế Thiên Khuyết | vo_tuong_yeu_long R29.4 | Cửu Tiêu Kiếp Long / Bất Diệt Huyết Ma Tôn / Thái Sơ Pháp Tắc Đế R30.10 | vo_tuong_yeu_long / hon_don_yeu_thanh, hon_nguyen_ma_than |

## 5. Actual design arithmetic and balance review
Method: reference stat rows from PVE10 prior rounded hunter snapshots, not fresh equipment extraction. FD03 neutral direct hit comparator `A*2A/(2A+D)`. Repeated continuous equal-hit ratio = (enemy HP/outgoing hit)/(hunter HP/incoming hit); ratio<1 equal-hit advantage ONLY, NOT win probability, DPS, measured TTK or gameplay. Fixed hunter at source anchor floor and actual referenced Body scenario (matched/lag1/R1.1), 4 kits (naked/Q1+0/Q3+10/Q6+25), 12 per row, D1–5. All proposed zone weights/role/micro combinations across 59 nonboss anchor rows, legacy fixed map floor role/micro separately, legacy Boss raw fixed. Explicitly separate D16 historical legacy candidate vs actual source and HOLD. R30 fallback no new calculation with R30 hunter (source row is R29), no implication of R30 balance. No movement/AS/cast/skills/crit/resist/CC/heal/team/earned gear or economy simulation; element and CC sensitivity separate, not integrated damage model. 
- 180 per-species zone distributions verified sum100/legal floor (fixed Boss included), 67875 varied primary-stat triple cases, 20 fixed-Boss row comparisons, 0 invalid integer triples, 0 D monotonic violations (same profile/micro/floor), max proposed nonboss primary 878190949, safe JS integers only; no claim of Godot 32-bit storage or Save safe. Observed ratios incl floor and integerization HP/ATK/DEF min 0.795993/0.86643/0.765591 max 1.23747/1.16526/1.27592. 
- 35400 deterministic prototype replays, 0 mismatches; 0 illegal floors, 0 unauthorized affinity, 0 duplicate prototype keys; alternate 4719/31200 among eligible draws (15.125%, theoretical15%). Not real engine RNG or persistence. 
- 814740 weighted neutral arithmetic comparisons across all 12 kits/Body cases, 0 invalid. 5560 element sensitivity combinations (defending affinity + profile + incoming element); 720 typed susceptibility checks at illustrative p0=.8, attacker effect_hit=.05, no immunity; 0 invalid. No actual game fights. Fixed source leader/named separate arithmetic checked 2040 cases over 34 IDs (source evidence kinds species, leader, boss, legacy-route, boss-candidate; not claimed full boss review). 

### Aggregate current-source ordinary balance, core zone (32 R24 normals)
Weights are shares of mathematical combinations, not player win rate; equal weight per species, not real spawn composition. Positive fixed reference is count of species with ratio<1. 
| D/kit/body | Fixed source advantage | Proposed weighted advantage | Mean ratio |
|---|---:|---:|---:|
| D1 Q1+0 matched | 32/32 | 100% | 0.518582 |
| D1 Q3+10 matched | 32/32 | 100% | 0.328493 |
| D5 Q1+0 matched | 12/32 | 35.3141% | 1.17718 |
| D5 Q3+10 matched | 26/32 | 82.2656% | 0.750109 |
| D5 Q3+10 Body lag1 | 23/32 | 70.6563% | 0.895041 |
| D5 Q3+10 Body R1.1 | 8/32 | 27.3797% | 1.34695 |
| D5 Q6+25 matched | 32/32 | 100% | 0.261935 |

### R24 source — geography sensitivity D5 Q3+10 matched
| Zone | Weighted equal-hit advantage | Mean ratio |
|---|---:|---:|
| edge | 83.1875% | 0.730891 |
| core | 82.2656% | 0.750109 |
| deep | 81.675% | 0.769091 |

### Individual summary all 60 anchors and legacy source locations (core)
Source/HOLD separated, D1 Q1+0 and D5 Q3+10 (Body matched), P10–P90 weighted ratio and integer hit counts, no actual win claims. Fixed legacy Boss rows stay raw source. 
| Species/location | Scope | D1 base ratio | D1 P10–P90 | D1 weighted advantage | D5 base | D5 P10–P90 | D5 weighted advantage | D5 hits P10–P90 |
|---|---|---:|---|---:|---:|---|---:|---|
| truc_thu | HISTORICAL-D16 legacy candidate | 0.198785 | 0.190167–0.224127 | 100% | 0.274405 | 0.263639–0.313402 | 100% | 7–9 |
| thanh_lang | HISTORICAL-D16 legacy candidate | 0.384038 | 0.364939–0.435357 | 100% | 0.53193 | 0.508805–0.595028 | 100% | 10–12 |
| hac_lang | HISTORICAL-D16 legacy candidate | 0.524906 | 0.501787–0.592117 | 100% | 0.728501 | 0.696824–0.819397 | 100% | 11–14 |
| nham_giap_thu | HISTORICAL-D16 legacy candidate | 1.09528 | 1.06343–1.23826 | 0% | 1.52896 | 1.46978–1.71973 | 0% | 23–28 |
| u_hon | HOLD | 0.325445 | 0.300993–0.350392 | 100% | 0.457715 | 0.419751–0.493824 | 100% | 6–7 |
| huyet_lang_dau_dan | HISTORICAL-D16 legacy candidate | 1.11854 | 1.02992–1.20777 | 5.25% | 1.58266 | 1.44517–1.71901 | 0% | 17–20 |
| hac_lang_vuong | HISTORICAL-D16 legacy candidate | 2.96982 | 2.96982–2.96982 | 0% | 4.32118 | 4.32118–4.32118 | 0% | 39–39 |
| thiet_boi_hung | SOURCE-R24 | 0.487086 | 0.473936–0.552581 | 100% | 0.678537 | 0.657796–0.766852 | 100% | 20–24 |
| bich_thuy_xa | SOURCE-R24 | 0.511576 | 0.47349–0.55287 | 100% | 0.756889 | 0.696802–0.8192 | 100% | 10–12 |
| xich_diem_bao | SOURCE-R24 | 0.361828 | 0.332646–0.393031 | 100% | 0.513837 | 0.476721–0.555335 | 100% | 6–7 |
| han_suong_ho | HOLD | 0.883623 | 0.814749–0.953833 | 100% | 1.2944 | 1.19059–1.40553 | 0% | 16–19 |
| bich_nhan_toan_nghe | SOURCE-R24 | 0.801062 | 0.704198–0.825267 | 100% | 1.20173 | 1.0542–1.23535 | 2.5% | 15–18 |
| ho_yeu_mi_su | HOLD | 1.22588 | 1.12837–1.32972 | 0% | 1.81264 | 1.67289–1.9685 | 0% | 20–25 |
| dang_hon_quy | HOLD | 0.583714 | 0.538877–0.630246 | 100% | 0.849607 | 0.785693–0.916955 | 100% | 8–10 |
| bach_ho_tran_vuc | SOURCE-R24 | 0.495549 | 0.453231–0.541426 | 100% | 0.697043 | 0.639817–0.757939 | 100% | 19–24 |
| cot_giap_ma_tuong | SOURCE-R24 | 0.790651 | 0.729803–0.858181 | 100% | 1.17682 | 1.08599–1.27643 | 0% | 15–18 |
| phu_van_thach_linh | HOLD | 1.22588 | 1.13128–1.32718 | 0% | 1.81264 | 1.67248–1.9634 | 0% | 20–25 |
| anh_duc_ma_sat | SOURCE-R24 | 0.369497 | 0.340633–0.400936 | 100% | 0.516263 | 0.476322–0.559442 | 100% | 11–13 |
| vo_dau_quy_tuong | SOURCE-R24 | 0.427313 | 0.395497–0.461633 | 100% | 0.602023 | 0.557307–0.650376 | 100% | 7–8 |
| han_duc_yeu_nga | HOLD | 0.857799 | 0.792417–0.928618 | 100% | 1.27497 | 1.17652–1.3803 | 0% | 13–16 |
| hac_lan_ngu_yeu | SOURCE-R24 | 0.747864 | 0.689208–0.810814 | 100% | 1.07726 | 0.992766–1.16833 | 13.75% | 14–17 |
| kim_vu_ung | SOURCE-R24 | 0.747864 | 0.689455–0.81076 | 100% | 1.07726 | 0.992889–1.16763 | 13.75% | 14–17 |
| hac_lien_ma_nu | HOLD | 0.59131 | 0.546936–0.638968 | 100% | 0.867243 | 0.802082–0.937193 | 100% | 8–10 |
| da_du_quy | HOLD | 0.732394 | 0.675266–0.794072 | 100% | 1.08932 | 1.0042–1.18094 | 8.75% | 15–19 |
| bach_cot_cuu_anh | SOURCE-R24 | 0.553025 | 0.507675–0.601796 | 100% | 0.829193 | 0.76095–0.903236 | 100% | 21–26 |
| u_minh_mieu | SOURCE-R24 | 0.487088 | 0.468093–0.544911 | 100% | 0.678541 | 0.653155–0.758222 | 100% | 20–24 |
| huyen_vu_tran_hai | HOLD | 1.22588 | 1.13058–1.32856 | 0% | 1.81264 | 1.67122–1.96518 | 0% | 20–25 |
| liet_hoa_su | SOURCE-R24 | 0.361828 | 0.334644–0.391021 | 100% | 0.513837 | 0.475141–0.555378 | 100% | 6–7 |
| bang_phach_loc | HOLD | 0.912397 | 0.842077–0.988135 | 93.75% | 1.33369 | 1.23059–1.44469 | 0% | 16–20 |
| hac_vu_yeu_tuong | SOURCE-R24 | 0.574616 | 0.530374–0.62224 | 100% | 0.852033 | 0.786178–0.922832 | 100% | 11–14 |
| bach_cot_yeu_nhan | SOURCE-R24 | 0.351525 | 0.325106–0.379873 | 100% | 0.491101 | 0.454083–0.530809 | 100% | 6–7 |
| hac_giac_yeu_vien | SOURCE-R24 | 0.528806 | 0.48546–0.575696 | 100% | 0.77212 | 0.708555–0.840866 | 100% | 20–25 |
| quy_hoa_phap_su | SOURCE-R24 | 0.414895 | 0.393576–0.46572 | 100% | 0.57493 | 0.545567–0.645213 | 100% | 7–8 |
| dia_nguc_ma_soai | SOURCE-R24 | 0.3567 | 0.329897–0.38546 | 100% | 0.502457 | 0.464594–0.543092 | 100% | 6–7 |
| hac_phong_cung_ky | HOLD | 1.06506 | 0.983308–1.15297 | 20.25% | 1.57072 | 1.44977–1.70081 | 0% | 16–19 |
| bich_lan_yeu_co | HOLD | 1.22588 | 1.13051–1.32856 | 0% | 1.81264 | 1.67112–1.96505 | 0% | 20–25 |
| am_ha_quy_tuong | HOLD | 0.583714 | 0.539931–0.630685 | 100% | 0.849607 | 0.785719–0.918167 | 100% | 8–10 |
| bang_phach_giao | SOURCE-R24 | 0.565058 | 0.521676–0.611697 | 100% | 0.80394 | 0.742033–0.870512 | 100% | 11–14 |
| huyen_uyen_ma_quan | SOURCE-R24 | 0.790651 | 0.72912–0.85689 | 100% | 1.17682 | 1.08492–1.27577 | 0% | 15–18 |
| bat_tu_huyet_ma | SOURCE-R24 | 0.331015 | 0.305032–0.359 | 100% | 0.463156 | 0.426682–0.502453 | 100% | 10–12 |
| cuu_thien_phuong_hoang | SOURCE-R24 | 0.536954 | 0.492924–0.584573 | 100% | 0.791093 | 0.725982–0.861537 | 100% | 21–25 |
| huyet_nguyet_quy_vuong | SOURCE-R24 | 0.4455 | 0.412094–0.481339 | 100% | 0.642845 | 0.59452–0.6947 | 100% | 7–8 |
| van_kiem_co_ve | HOLD | 1.22588 | 1.1305–1.32856 | 0% | 1.81264 | 1.67112–1.96504 | 0% | 20–25 |
| hac_nhat_ma_vuong | HOLD | 0.59131 | 0.546963–0.638891 | 100% | 0.867243 | 0.802036–0.937223 | 100% | 8–10 |
| cuu_u_thi_hoang | HOLD | 0.753257 | 0.694952–0.815983 | 100% | 1.11778 | 1.031–1.21117 | 6.25% | 16–19 |
| hu_khong_thien_chu | SOURCE-R24 | 0.393458 | 0.344687–0.404273 | 100% | 0.588223 | 0.514992–0.604395 | 100% | 11–13 |
| hu_khong_linh_mieu | SOURCE-R24 | 0.518368 | 0.478568–0.561155 | 100% | 0.731321 | 0.675–0.791883 | 100% | 11–13 |
| thai_duong_kim_o | HOLD | 0.871721 | 0.766591–0.899276 | 100% | 1.30567 | 1.14866–1.3442 | 0% | 14–17 |
| hon_don_hung_thu | SOURCE-R24 | 0.801063 | 0.704819–0.825156 | 100% | 1.20173 | 1.05727–1.23521 | 2.5% | 15–18 |
| van_cot_huyet_ho | HOLD | 0.598818 | 0.55391–0.647001 | 100% | 0.884862 | 0.818336–0.956256 | 99% | 8–10 |
| cuu_u_yeu_ton | SOURCE-R24 | 0.59343 | 0.548055–0.64219 | 100% | 0.877995 | 0.810682–0.95035 | 100% | 12–14 |
| hu_khong_yeu_lien | SOURCE-R24 | 0.433436 | 0.400928–0.468311 | 100% | 0.615615 | 0.569325–0.665288 | 100% | 7–8 |
| cuu_u_huyet_hat | SOURCE-R24 | 0.482356 | 0.445164–0.522353 | 100% | 0.69767 | 0.643718–0.755706 | 100% | 11–13 |
| diet_gioi_ma_su | SOURCE-R24 | 0.525086 | 0.48464–0.568581 | 100% | 0.772507 | 0.712825–0.836706 | 100% | 11–13 |
| thai_co_co_hoang | HOLD | 1.12617 | 0.99169–1.16471 | 13.5% | 1.68285 | 1.48135–1.73934 | 0% | 16–20 |
| hon_nguyen_lan_thu | SOURCE-R24 | 0.487088 | 0.468139–0.544856 | 100% | 0.678541 | 0.653045–0.758195 | 100% | 20–24 |
| hon_don_co_thu | HOLD | 0.69864 | 0.646334–0.754752 | 100% | 1.01695 | 0.940616–1.09886 | 37% | 9–11 |
| vo_tuong_yeu_long | SOURCE-R24 | 0.361828 | 0.334639–0.391001 | 100% | 0.513837 | 0.475126–0.555383 | 100% | 6–7 |
| hon_don_yeu_thanh | HOLD | 1.22588 | 1.1305–1.32856 | 0% | 1.81264 | 1.67112–1.96504 | 0% | 20–25 |
| hon_nguyen_ma_than | HOLD | 0.689472 | 0.63785–0.744853 | 100% | 0.99589 | 0.921132–1.07611 | 52.5% | 9–11 |
| thanh_truc_lam/truc_thu | SOURCE legacy | 0.109626 | 0.10174–0.116274 | 100% | 0.704345 | 0.663964–0.738438 | 100% | 12–15 |
| thanh_truc_lam/thanh_lang | SOURCE legacy | 0.213446 | 0.201336–0.22264 | 100% | 1.35239 | 1.27093–1.40643 | 0% | 16–20 |
| thanh_truc_lam/hac_lang | SOURCE legacy | 0.292512 | 0.273714–0.306872 | 100% | 1.84694 | 1.74073–1.91642 | 0% | 19–23 |
| thanh_truc_lam/nham_giap_thu | SOURCE legacy | 0.600074 | 0.568923–0.61928 | 100% | 3.97374 | 3.77419–4.06233 | 0% | 40–50 |
| thanh_truc_lam/hac_lang_vuong | SOURCE legacy | 1.5519 | 1.5519–1.5519 | 0% | 9.64638 | 9.64638–9.64638 | 0% | 65–65 |
| bach_thach_khe/truc_thu | SOURCE legacy | 0.11314 | 0.106301–0.119607 | 100% | 0.73894 | 0.696731–0.763887 | 100% | 12–15 |
| bach_thach_khe/thanh_lang | SOURCE legacy | 0.220218 | 0.207784–0.230275 | 100% | 1.41849 | 1.3451–1.47613 | 0% | 17–20 |
| bach_thach_khe/hac_lang | SOURCE legacy | 0.301775 | 0.283493–0.313631 | 100% | 1.93737 | 1.83791–2.00569 | 0% | 19–23 |
| bach_thach_khe/huyet_lang_dau_dan | SOURCE legacy | 0.628688 | 0.591759–0.653568 | 100% | 3.96964 | 3.78637–4.09632 | 0% | 29–36 |
| bach_thach_khe/hac_lang_vuong | SOURCE legacy | 1.60048 | 1.60048–1.60048 | 0% | 10.1178 | 10.1178–10.1178 | 0% | 67–67 |
| hac_phong_coc/truc_thu | SOURCE legacy | 0.118298 | 0.112134–0.124083 | 100% | 0.791181 | 0.741412–0.824202 | 100% | 13–16 |
| hac_phong_coc/thanh_lang | SOURCE legacy | 0.230156 | 0.217528–0.242333 | 100% | 1.51832 | 1.43025–1.57561 | 0% | 17–21 |
| hac_phong_coc/hac_lang | SOURCE legacy | 0.315371 | 0.295925–0.328877 | 100% | 2.074 | 1.96822–2.15568 | 0% | 20–24 |
| hac_phong_coc/huyet_lang_dau_dan | SOURCE legacy | 0.656609 | 0.615763–0.685171 | 100% | 4.2468 | 4.02367–4.39211 | 0% | 30–37 |
| hac_phong_coc/hac_lang_vuong | SOURCE legacy | 1.67177 | 1.67177–1.67177 | 0% | 10.8304 | 10.8304–10.8304 | 0% | 69–69 |

### Element and control sensitivity by species (NEW proposals)
Incoming multiplier E[match×(1−resist)] for each of ten attack elements, weighted native/alternate and profiles; no DEF/DR/crit/attack ratio, no actual skill hit probability. P0=80%+5pp hypothetical effect_hit, subtract generic+typed once. CC min/max across 12 named statuses (not duration).

| ID | Kim | Mộc | Thủy | Hỏa | Thổ | Lôi | Phong | Băng | Dương | Âm | Incoming min/max | CC admission min/max |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---|
| truc_thu | 1.2125 | 0.900625 | 0.9215 | 1 | 0.7735 | 1 | 1 | 1 | 1 | 1 | 0.76/1.25 | 75%/85% |
| thanh_lang | 1.2125 | 0.832 | 0.95 | 1 | 0.7885 | 1 | 0.888 | 1 | 1 | 1 | 0.76/1.25 | 72%/82% |
| hac_lang | 1 | 1 | 1 | 1 | 0.95 | 1 | 0.885 | 1 | 1 | 0.815 | 0.78/1 | 67%/82% |
| nham_giap_thu | 0.8945 | 1.1825 | 0.7885 | 0.9545 | 0.7755 | 1 | 1 | 0.9 | 1 | 1 | 0.73/1.25 | 42%/77% |
| u_hon | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 0.8775 | 1 | 0.7725 | 0.73/1 | 59%/79% |
| huyet_lang_dau_dan | 0.8 | 0.95 | 1.25 | 0.75 | 0.95 | 1 | 0.95 | 1 | 1 | 0.95 | 0.73/1.25 | 64%/79% |
| hac_lang_vuong | 0.95 | 1 | 1 | 1 | 0.92 | 1 | 0.9 | 1 | 1 | 0.72 | 0.72/1 | 48%/73% |
| thiet_boi_hung | 0.778 | 0.824125 | 0.97 | 1.2125 | 0.862 | 0.95 | 1 | 0.95 | 1 | 1 | 0.74/1.25 | 52%/82% |
| bich_thuy_xa | 1 | 0.95 | 0.7695 | 0.7636 | 1.2125 | 1 | 1 | 0.8605 | 1 | 1 | 0.73/1.25 | 64%/82% |
| xich_diem_bao | 0.8 | 0.95 | 1.25 | 0.74 | 0.95 | 1 | 0.92 | 1 | 1 | 1 | 0.72/1.25 | 64%/82% |
| han_suong_ho | 1 | 0.95 | 0.85 | 0.97 | 1.0375 | 1 | 0.95 | 0.71 | 1 | 0.95 | 0.66/1.25 | 40%/75% |
| bich_nhan_toan_nghe | 0.92 | 0.97 | 1 | 0.9545 | 0.9 | 1 | 0.95 | 1 | 0.78 | 1 | 0.73/1.15 | 62.5%/80.5% |
| ho_yeu_mi_su | 0.75 | 0.7885 | 1 | 1.2125 | 1 | 1 | 0.95 | 1 | 1 | 0.89 | 0.7/1.25 | 53%/73% |
| dang_hon_quy | 0.97 | 1 | 1.0375 | 0.955 | 1 | 1 | 0.92 | 0.88 | 1 | 0.745 | 0.68/1.25 | 50%/75% |
| bach_ho_tran_vuc | 0.856 | 0.97 | 1 | 0.9545 | 0.95 | 1 | 0.95 | 1 | 0.744 | 1 | 0.7/1.15 | 54%/79% |
| cot_giap_ma_tuong | 0.92 | 1.2125 | 0.83 | 1 | 0.795 | 1 | 1 | 0.95 | 1 | 0.865 | 0.76/1.25 | 55%/80% |
| phu_van_thach_linh | 0.867 | 1.1825 | 0.7802 | 0.9545 | 0.713 | 0.95 | 1 | 0.9 | 1 | 1 | 0.66/1.25 | 34%/72% |
| anh_duc_ma_sat | 1 | 0.95 | 1 | 1 | 1 | 1 | 0.747 | 1 | 1 | 0.873 | 0.7/1 | 48.5%/80.5% |
| vo_dau_quy_tuong | 1 | 1.0375 | 0.97 | 1 | 0.9155 | 1 | 0.95 | 0.92 | 1 | 0.7545 | 0.7/1.25 | 54%/79% |
| han_duc_yeu_nga | 1 | 1 | 0.88 | 1 | 1 | 1 | 0.847 | 0.693 | 1 | 1 | 0.64/1 | 40%/75% |
| hac_lan_ngu_yeu | 0.95 | 1 | 0.811 | 0.97 | 0.985625 | 1 | 1 | 0.92 | 1 | 0.769 | 0.74/1.1875 | 62%/80% |
| kim_vu_ung | 0.752 | 0.83 | 1 | 1.2125 | 1 | 0.95 | 0.808 | 1 | 1 | 1 | 0.72/1.25 | 65%/81% |
| hac_lien_ma_nu | 1.0375 | 0.9095 | 1 | 1 | 0.9215 | 1 | 0.95 | 0.92 | 1 | 0.7205 | 0.66/1.25 | 51%/73% |
| da_du_quy | 1 | 1 | 1 | 1 | 1 | 1 | 0.94 | 0.8275 | 1 | 0.7225 | 0.68/1 | 44%/72% |
| bach_cot_cuu_anh | 0.92 | 1.2125 | 0.7636 | 0.92 | 0.727 | 1 | 1 | 0.9 | 1 | 0.853 | 0.68/1.25 | 42%/77% |
| u_minh_mieu | 1 | 0.95 | 1 | 1 | 0.93 | 1 | 0.8745 | 0.92 | 1 | 0.7555 | 0.71/1 | 61%/79% |
| huyen_vu_tran_hai | 0.92 | 1.0375 | 0.6484 | 0.7885 | 1.02038 | 1 | 1 | 0.88 | 0.92 | 1 | 0.62/1.25 | 34%/72% |
| liet_hoa_su | 0.8 | 0.95 | 1.25 | 0.68 | 0.95 | 1 | 0.9 | 1 | 0.95 | 1 | 0.66/1.25 | 61.5%/81.5% |
| bang_phach_loc | 1 | 0.9 | 0.823 | 0.97 | 1.0375 | 1 | 0.92 | 0.697 | 1 | 1 | 0.65/1.25 | 35%/73% |
| hac_vu_yeu_tuong | 1 | 1 | 1 | 1 | 1 | 1 | 0.808 | 1 | 1 | 0.752 | 0.72/1 | 62.5%/80.5% |
| bach_cot_yeu_nhan | 0.92 | 1.2125 | 0.83 | 1 | 0.7905 | 1 | 0.95 | 0.9 | 1 | 0.8395 | 0.76/1.25 | 58.5%/80.5% |
| hac_giac_yeu_vien | 0.93 | 1.0375 | 0.97 | 1 | 0.8335 | 1 | 1 | 1 | 1 | 0.7565 | 0.72/1.25 | 48%/78% |
| quy_hoa_phap_su | 0.8 | 1 | 1.25 | 0.7 | 1 | 1 | 1 | 1 | 1 | 0.85 | 0.68/1.25 | 59.5%/79.5% |
| dia_nguc_ma_soai | 0.9215 | 1 | 1.0375 | 0.89 | 0.95 | 1 | 1 | 1 | 1 | 0.75 | 0.7/1.25 | 66.5%/80.5% |
| hac_phong_cung_ky | 1 | 1 | 1 | 1 | 1 | 1 | 0.6815 | 1 | 1 | 0.8285 | 0.63/1 | 52%/76% |
| bich_lan_yeu_co | 0.71 | 0.83 | 0.85 | 1.1825 | 1.0375 | 0.95 | 0.95 | 1 | 1 | 1 | 0.66/1.25 | 54%/74% |
| am_ha_quy_tuong | 1 | 1 | 0.7095 | 0.7636 | 1.2125 | 1 | 1 | 0.88 | 1 | 0.8005 | 0.67/1.25 | 55%/75% |
| bang_phach_giao | 1 | 1 | 0.8115 | 0.97 | 0.985625 | 1 | 0.92 | 0.6785 | 1 | 1 | 0.63/1.1875 | 41%/79% |
| huyen_uyen_ma_quan | 0.95 | 1.0375 | 0.97 | 1 | 0.873 | 1 | 1 | 1 | 1 | 0.747 | 0.7/1.25 | 59%/79% |
| bat_tu_huyet_ma | 1 | 1 | 1 | 0.88 | 1 | 1 | 1 | 1 | 1 | 0.71 | 0.69/1 | 54%/79% |
| cuu_thien_phuong_hoang | 0.9215 | 0.95 | 1.0375 | 0.779 | 0.95 | 1 | 0.88 | 1 | 0.681 | 1 | 0.64/1.25 | 57%/77% |
| huyet_nguyet_quy_vuong | 1 | 1 | 1 | 0.92 | 1 | 1 | 1 | 0.92 | 1 | 0.69 | 0.67/1 | 54%/78% |
| van_kiem_co_ve | 0.676 | 0.8675 | 0.97 | 1.2125 | 0.844 | 0.92 | 0.95 | 1 | 1 | 1 | 0.62/1.25 | 45%/73% |
| hac_nhat_ma_vuong | 0.8 | 1 | 1.25 | 0.65 | 1 | 1 | 0.95 | 1 | 0.95 | 0.85 | 0.63/1.25 | 49%/74% |
| cuu_u_thi_hoang | 1 | 1.0375 | 0.97 | 1 | 0.881 | 1 | 1 | 0.87 | 1 | 0.699 | 0.64/1.25 | 39%/71% |
| hu_khong_thien_chu | 0.985625 | 1.11738 | 0.83 | 1 | 0.726 | 1 | 1 | 0.95 | 1 | 0.9 | 0.7/1.1875 | 51%/79% |
| hu_khong_linh_mieu | 1.2125 | 0.7225 | 0.95 | 1 | 0.7885 | 1 | 0.8275 | 1 | 1 | 1 | 0.68/1.25 | 64.5%/80.5% |
| thai_duong_kim_o | 0.6618 | 0.83 | 1.0375 | 0.9915 | 1 | 1 | 0.9 | 1 | 0.88 | 1 | 0.64/1.25 | 53%/75% |
| hon_don_hung_thu | 0.95 | 1 | 1 | 0.9 | 0.9 | 1 | 1 | 1 | 0.733 | 0.887 | 0.68/1 | 45%/77% |
| van_cot_huyet_ho | 0.92 | 1.2125 | 0.83 | 0.94 | 0.724 | 1 | 1 | 1 | 1 | 0.836 | 0.68/1.25 | 55%/75% |
| cuu_u_yeu_ton | 0.744 | 0.83 | 1 | 1.2125 | 0.94 | 1 | 1 | 1 | 1 | 0.856 | 0.7/1.25 | 65%/80% |
| hu_khong_yeu_lien | 1.2125 | 0.7085 | 0.8415 | 0.97 | 0.824125 | 1 | 1 | 1 | 1 | 0.92 | 0.66/1.25 | 56%/78% |
| cuu_u_huyet_hat | 0.95 | 1.2125 | 0.83 | 1 | 0.744 | 1 | 1 | 1 | 1 | 0.856 | 0.7/1.25 | 45%/80% |
| diet_gioi_ma_su | 0.9215 | 1 | 1.0375 | 0.8885 | 0.95 | 1 | 0.92 | 1 | 1 | 0.7415 | 0.69/1.25 | 62%/80% |
| thai_co_co_hoang | 0.8185 | 1.1825 | 0.83 | 0.97525 | 0.6715 | 0.95 | 1 | 1 | 1 | 1 | 0.62/1.25 | 34%/72% |
| hon_nguyen_lan_thu | 1.2125 | 0.7175 | 0.873 | 1 | 0.6959 | 1 | 1 | 1 | 0.92 | 1 | 0.63/1.25 | 49.5%/77.5% |
| hon_don_co_thu | 1.2125 | 0.686375 | 0.8536 | 1 | 0.671 | 1 | 1 | 1 | 1 | 0.92 | 0.6/1.25 | 31%/71% |
| vo_tuong_yeu_long | 1.2125 | 0.7185 | 0.9 | 1 | 0.7885 | 1 | 0.8515 | 1 | 0.95 | 1 | 0.67/1.25 | 59%/79% |
| hon_don_yeu_thanh | 0.679 | 0.8675 | 0.97 | 1.2125 | 0.861 | 0.95 | 1 | 1 | 1 | 0.92 | 0.62/1.25 | 48%/73% |
| hon_nguyen_ma_than | 0.9215 | 1 | 1.0375 | 0.861 | 0.95 | 1 | 1 | 0.92 | 1 | 0.679 | 0.62/1.25 | 47%/72% |

### High-risk candidates requiring combat/gear/AI test, not automatic stat nerf
| Species | Source scope | D5 Q3+10 core P90 ratio | Weighted advantage |
|---|---|---:|---:|
| cot_giap_ma_tuong | SOURCE-R24 | 1.27643 | 0% |
| huyen_uyen_ma_quan | SOURCE-R24 | 1.27577 | 0% |
| bich_nhan_toan_nghe | SOURCE-R24 | 1.23535 | 2.5% |
| hon_don_hung_thu | SOURCE-R24 | 1.23521 | 2.5% |
| hac_lan_ngu_yeu | SOURCE-R24 | 1.16833 | 13.75% |
| kim_vu_ung | SOURCE-R24 | 1.16763 | 13.75% |
| cuu_u_yeu_ton | SOURCE-R24 | 0.95035 | 100% |
| hac_vu_yeu_tuong | SOURCE-R24 | 0.922832 | 100% |
| ho_yeu_mi_su | HOLD | 1.9685 | 0% |
| huyen_vu_tran_hai | HOLD | 1.96518 | 0% |
| bich_lan_yeu_co | HOLD | 1.96505 | 0% |
| van_kiem_co_ve | HOLD | 1.96504 | 0% |
| hon_don_yeu_thanh | HOLD | 1.96504 | 0% |
| phu_van_thach_linh | HOLD | 1.9634 | 0% |

Large raw HP is shared exponential scaling, not proof of unbalanced combat. No new curve or reward scalar. Variation mean at fixed floor before rounding equals1 but nonlinear damage, changed floor, movement, skills and selection bias can change kills/time and actual income. If affects locked EXP/economy/gear income, stop and obtain owner decision; no silent payout changes. All new floor/affinity/profile values OPEN. 

### Prototype sample individuals (not actual runtime)
| ID | Zone | Lv | Profile / j | Affinity | HP/ATK/DEF |
|---|---|---:|---|---|---|
| truc_thu | edge | 1 | Cân bằng/1 | Mộc | 136/15/10 |
| truc_thu | core | 1 | Cân bằng/2 | Thổ | 138/15/10 |
| truc_thu | deep | 2 | Cân bằng/0 | Mộc | 137/16/11 |
| truc_thu | edge | 1 | Huyết hậu/-2 | Mộc | 143/15/11 |
| thiet_boi_hung | edge | 11 | Hung công/-1 | Thổ | 389/25/57 |
| thiet_boi_hung | core | 12 | Giáp hậu/1 | Kim | 473/23/67 |
| thiet_boi_hung | deep | 12 | Cân bằng/-2 | Kim | 446/25/60 |
| thiet_boi_hung | edge | 11 | Linh hoạt/0 | Kim | 451/25/48 |
| u_minh_mieu | edge | 101 | Cân bằng/-1 | Âm | 40034/2168/5202 |
| u_minh_mieu | core | 101 | Huyết hậu/-2 | Âm | 43923/2058/5254 |
| u_minh_mieu | deep | 101 | Hung công/2 | Âm | 37387/2230/5048 |
| u_minh_mieu | edge | 103 | Giáp hậu/-2 | Phong | 41605/2184/6410 |
| huyen_vu_tran_hai | edge | 109 | Cân bằng/-1 | Thủy | 56200/5084/4399 |
| huyen_vu_tran_hai | core | 108 | Hung công/-1 | Thủy | 48015/5232/4271 |
| huyen_vu_tran_hai | deep | 109 | Hung công/0 | Thủy | 50465/5335/4356 |
| huyen_vu_tran_hai | edge | 108 | Hung công/2 | Thủy | 50955/5076/4144 |
| thai_duong_kim_o | edge | 229 | Giáp hậu/2 | Kim | 17337387/1925788/1628256 |
| thai_duong_kim_o | core | 229 | Cân bằng/2 | Kim | 17337387/2048711/1415875 |
| thai_duong_kim_o | deep | 230 | Cân bằng/-2 | Kim | 16483854/2196302/1517876 |
| thai_duong_kim_o | edge | 229 | Cân bằng/-1 | Hỏa | 16337153/2111426/1459218 |
| hon_nguyen_lan_thu | edge | 272 | Cân bằng/0 | Thổ | 209539148/11010731/26420153 |
| hon_nguyen_lan_thu | core | 272 | Hung công/0 | Mộc | 184394450/11671375/26420153 |
| hon_nguyen_lan_thu | deep | 271 | Huyết hậu/-1 | Mộc | 223291426/10149114/25907141 |
| hon_nguyen_lan_thu | edge | 272 | Linh hoạt/-2 | Mộc | 201157582/11904802/22906273 |
| vo_tuong_yeu_long | edge | 284 | Giáp hậu/-1 | Mộc | 136832064/35987736/16004005 |
| vo_tuong_yeu_long | core | 284 | Huyết hậu/2 | Mộc | 162634682/34918793/13503164 |
| vo_tuong_yeu_long | deep | 284 | Cân bằng/-1 | Mộc | 136832064/38284825/13916526 |
| vo_tuong_yeu_long | edge | 283 | Huyết hậu/1 | Mộc | 154861254/34247677/13243642 |

## 6. Exact 600 logical camp rows — historical atlas overlay, no physical activation
682 same-band species refs, 66 cross-band HOLD refs, 20 R30 fixed fallback refs, 122 same-band refs without exact R24 map route (R1 legacy region IDs differ, continuous not extracted). SOURCE_MAP_ONLY means source map declares species, not exact physical camp or live admission. LOGICAL_HOLD never opens a route. R1 finite map floor still fixed; R30 fixed. Per-zone weights are floor:ticket %, no density or spawn roll policy changes. 

| Camp key | Zone | Band | Ordinary proposed weights / authority | Elite proposed weights / authority | Boss historic possibility |
|---|---|---|---|---|---|
| hunt_r01/c01/1 | Rìa an toàn | edge | truc_thu R1 [1:78,2:19,3:3] LOGICAL_HOLD | — | no |
| hunt_r01/c01/2 | Rìa an toàn | edge | thanh_lang R1 [1:78,2:19,3:3] LOGICAL_HOLD | — | no |
| hunt_r01/c02/1 | Lối tuần tra | edge | thanh_lang R1 [1:78,2:19,3:3] LOGICAL_HOLD | — | no |
| hunt_r01/c02/2 | Lối tuần tra | edge | hac_lang R1 [1:78,2:19,3:3] LOGICAL_HOLD | — | no |
| hunt_r01/c03/1 | Vùng kiếm ăn | core | hac_lang R1 [1:60,2:30,3:10] LOGICAL_HOLD | — | no |
| hunt_r01/c03/2 | Vùng kiếm ăn | core | u_hon R1 [2:25,3:50,4:25] LOGICAL_HOLD | — | no |
| hunt_r01/c04/1 | Bãi nguyên liệu | core | u_hon R1 [2:25,3:50,4:25] LOGICAL_HOLD | — | no |
| hunt_r01/c04/2 | Bãi nguyên liệu | core | truc_thu R1 [1:60,2:30,3:10] LOGICAL_HOLD | — | no |
| hunt_r01/c05/1 | Hốc xương / tinh chất | core | truc_thu R1 [1:60,2:30,3:10] LOGICAL_HOLD | — | no |
| hunt_r01/c05/2 | Hốc xương / tinh chất | core | thanh_lang R1 [1:60,2:30,3:10] LOGICAL_HOLD | — | no |
| hunt_r01/c06/1 | Điểm thu thập | core | thanh_lang R1 [1:60,2:30,3:10] LOGICAL_HOLD | — | no |
| hunt_r01/c06/2 | Điểm thu thập | core | hac_lang R1 [1:60,2:30,3:10] LOGICAL_HOLD | — | no |
| hunt_r01/c07/1 | Vùng phục kích | deep | hac_lang R1 [1:38,2:37,3:25] LOGICAL_HOLD | — | no |
| hunt_r01/c07/2 | Vùng phục kích | deep | u_hon R1 [2:11,3:45,4:44] LOGICAL_HOLD | — | no |
| hunt_r01/c08/1 | Lãnh địa tinh anh | deep | u_hon R1 [2:11,3:45,4:44] LOGICAL_HOLD | huyet_lang_dau_dan R1 [2:11,3:45,4:44] LOGICAL_HOLD | no |
| hunt_r01/c08/2 | Lãnh địa tinh anh | deep | truc_thu R1 [1:38,2:37,3:25] LOGICAL_HOLD | nham_giap_thu R1 [1:38,2:37,3:25] LOGICAL_HOLD | no |
| hunt_r01/c09/1 | Di tích biến dị | deep | truc_thu R1 [1:38,2:37,3:25] LOGICAL_HOLD | nham_giap_thu R1 [1:38,2:37,3:25] LOGICAL_HOLD | no |
| hunt_r01/c09/2 | Di tích biến dị | deep | thanh_lang R1 [1:38,2:37,3:25] LOGICAL_HOLD | huyet_lang_dau_dan R1 [2:11,3:45,4:44] LOGICAL_HOLD | no |
| hunt_r01/c10/1 | Biên giới Boss | deep | thanh_lang R1 [1:38,2:37,3:25] LOGICAL_HOLD | huyet_lang_dau_dan R1 [2:11,3:45,4:44] LOGICAL_HOLD | historical only |
| hunt_r01/c10/2 | Biên giới Boss | deep | hac_lang R1 [1:38,2:37,3:25] LOGICAL_HOLD | nham_giap_thu R1 [1:38,2:37,3:25] LOGICAL_HOLD | historical only |
| hunt_r02/c01/1 | Rìa an toàn | edge | thiet_boi_hung R2 [1:78,2:19,3:3] SOURCE_MAP_ONLY | — | no |
| hunt_r02/c01/2 | Rìa an toàn | edge | bich_thuy_xa R2 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r02/c02/1 | Lối tuần tra | edge | bich_thuy_xa R2 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r02/c02/2 | Lối tuần tra | edge | thiet_boi_hung R2 [1:78,2:19,3:3] SOURCE_MAP_ONLY | — | no |
| hunt_r02/c03/1 | Vùng kiếm ăn | core | thiet_boi_hung R2 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r02/c03/2 | Vùng kiếm ăn | core | bich_thuy_xa R2 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r02/c04/1 | Bãi nguyên liệu | core | bich_thuy_xa R2 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r02/c04/2 | Bãi nguyên liệu | core | thiet_boi_hung R2 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r02/c05/1 | Hốc xương / tinh chất | core | thiet_boi_hung R2 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r02/c05/2 | Hốc xương / tinh chất | core | bich_thuy_xa R2 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r02/c06/1 | Điểm thu thập | core | bich_thuy_xa R2 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r02/c06/2 | Điểm thu thập | core | thiet_boi_hung R2 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r02/c07/1 | Vùng phục kích | deep | thiet_boi_hung R2 [1:38,2:37,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r02/c07/2 | Vùng phục kích | deep | bich_thuy_xa R2 [8:11,9:45,10:44] SOURCE_MAP_ONLY | — | no |
| hunt_r02/c08/1 | Lãnh địa tinh anh | deep | bich_thuy_xa R2 [8:11,9:45,10:44] SOURCE_MAP_ONLY | huyet_lang_dau_dan R1.3 CROSS_HOLD | no |
| hunt_r02/c08/2 | Lãnh địa tinh anh | deep | thiet_boi_hung R2 [1:38,2:37,3:25] SOURCE_MAP_ONLY | nham_giap_thu R1.1 CROSS_HOLD | no |
| hunt_r02/c09/1 | Di tích biến dị | deep | thiet_boi_hung R2 [1:38,2:37,3:25] SOURCE_MAP_ONLY | nham_giap_thu R1.1 CROSS_HOLD | no |
| hunt_r02/c09/2 | Di tích biến dị | deep | bich_thuy_xa R2 [8:11,9:45,10:44] SOURCE_MAP_ONLY | huyet_lang_dau_dan R1.3 CROSS_HOLD | no |
| hunt_r02/c10/1 | Biên giới Boss | deep | bich_thuy_xa R2 [8:11,9:45,10:44] SOURCE_MAP_ONLY | huyet_lang_dau_dan R1.3 CROSS_HOLD | historical only |
| hunt_r02/c10/2 | Biên giới Boss | deep | thiet_boi_hung R2 [1:38,2:37,3:25] SOURCE_MAP_ONLY | nham_giap_thu R1.1 CROSS_HOLD | historical only |
| hunt_r03/c01/1 | Rìa an toàn | edge | xich_diem_bao R3 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r03/c01/2 | Rìa an toàn | edge | xich_diem_bao R3 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r03/c02/1 | Lối tuần tra | edge | xich_diem_bao R3 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r03/c02/2 | Lối tuần tra | edge | xich_diem_bao R3 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r03/c03/1 | Vùng kiếm ăn | core | xich_diem_bao R3 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r03/c03/2 | Vùng kiếm ăn | core | xich_diem_bao R3 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r03/c04/1 | Bãi nguyên liệu | core | xich_diem_bao R3 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r03/c04/2 | Bãi nguyên liệu | core | xich_diem_bao R3 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r03/c05/1 | Hốc xương / tinh chất | core | xich_diem_bao R3 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r03/c05/2 | Hốc xương / tinh chất | core | xich_diem_bao R3 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r03/c06/1 | Điểm thu thập | core | xich_diem_bao R3 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r03/c06/2 | Điểm thu thập | core | xich_diem_bao R3 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r03/c07/1 | Vùng phục kích | deep | xich_diem_bao R3 [3:11,4:45,5:44] SOURCE_MAP_ONLY | — | no |
| hunt_r03/c07/2 | Vùng phục kích | deep | xich_diem_bao R3 [3:11,4:45,5:44] SOURCE_MAP_ONLY | — | no |
| hunt_r03/c08/1 | Lãnh địa tinh anh | deep | xich_diem_bao R3 [3:11,4:45,5:44] SOURCE_MAP_ONLY | han_suong_ho R4.7 CROSS_HOLD | no |
| hunt_r03/c08/2 | Lãnh địa tinh anh | deep | xich_diem_bao R3 [3:11,4:45,5:44] SOURCE_MAP_ONLY | han_suong_ho R4.7 CROSS_HOLD | no |
| hunt_r03/c09/1 | Di tích biến dị | deep | xich_diem_bao R3 [3:11,4:45,5:44] SOURCE_MAP_ONLY | han_suong_ho R4.7 CROSS_HOLD | no |
| hunt_r03/c09/2 | Di tích biến dị | deep | xich_diem_bao R3 [3:11,4:45,5:44] SOURCE_MAP_ONLY | han_suong_ho R4.7 CROSS_HOLD | no |
| hunt_r03/c10/1 | Biên giới Boss | deep | xich_diem_bao R3 [3:11,4:45,5:44] SOURCE_MAP_ONLY | han_suong_ho R4.7 CROSS_HOLD | historical only |
| hunt_r03/c10/2 | Biên giới Boss | deep | xich_diem_bao R3 [3:11,4:45,5:44] SOURCE_MAP_ONLY | han_suong_ho R4.7 CROSS_HOLD | historical only |
| hunt_r04/c01/1 | Rìa an toàn | edge | bich_nhan_toan_nghe R4 [8:25,9:38,10:37] SOURCE_MAP_ONLY | — | no |
| hunt_r04/c01/2 | Rìa an toàn | edge | bich_nhan_toan_nghe R4 [8:25,9:38,10:37] SOURCE_MAP_ONLY | — | no |
| hunt_r04/c02/1 | Lối tuần tra | edge | bich_nhan_toan_nghe R4 [8:25,9:38,10:37] SOURCE_MAP_ONLY | — | no |
| hunt_r04/c02/2 | Lối tuần tra | edge | bich_nhan_toan_nghe R4 [8:25,9:38,10:37] SOURCE_MAP_ONLY | — | no |
| hunt_r04/c03/1 | Vùng kiếm ăn | core | bich_nhan_toan_nghe R4 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r04/c03/2 | Vùng kiếm ăn | core | bich_nhan_toan_nghe R4 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r04/c04/1 | Bãi nguyên liệu | core | bich_nhan_toan_nghe R4 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r04/c04/2 | Bãi nguyên liệu | core | bich_nhan_toan_nghe R4 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r04/c05/1 | Hốc xương / tinh chất | core | bich_nhan_toan_nghe R4 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r04/c05/2 | Hốc xương / tinh chất | core | bich_nhan_toan_nghe R4 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r04/c06/1 | Điểm thu thập | core | bich_nhan_toan_nghe R4 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r04/c06/2 | Điểm thu thập | core | bich_nhan_toan_nghe R4 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r04/c07/1 | Vùng phục kích | deep | bich_nhan_toan_nghe R4 [8:3,9:19,10:78] SOURCE_MAP_ONLY | — | no |
| hunt_r04/c07/2 | Vùng phục kích | deep | bich_nhan_toan_nghe R4 [8:3,9:19,10:78] SOURCE_MAP_ONLY | — | no |
| hunt_r04/c08/1 | Lãnh địa tinh anh | deep | bich_nhan_toan_nghe R4 [8:3,9:19,10:78] SOURCE_MAP_ONLY | han_suong_ho R4 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r04/c08/2 | Lãnh địa tinh anh | deep | bich_nhan_toan_nghe R4 [8:3,9:19,10:78] SOURCE_MAP_ONLY | han_suong_ho R4 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r04/c09/1 | Di tích biến dị | deep | bich_nhan_toan_nghe R4 [8:3,9:19,10:78] SOURCE_MAP_ONLY | han_suong_ho R4 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r04/c09/2 | Di tích biến dị | deep | bich_nhan_toan_nghe R4 [8:3,9:19,10:78] SOURCE_MAP_ONLY | han_suong_ho R4 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r04/c10/1 | Biên giới Boss | deep | bich_nhan_toan_nghe R4 [8:3,9:19,10:78] SOURCE_MAP_ONLY | han_suong_ho R4 [6:11,7:45,8:44] LOGICAL_HOLD | historical only |
| hunt_r04/c10/2 | Biên giới Boss | deep | bich_nhan_toan_nghe R4 [8:3,9:19,10:78] SOURCE_MAP_ONLY | han_suong_ho R4 [6:11,7:45,8:44] LOGICAL_HOLD | historical only |
| hunt_r05/c01/1 | Rìa an toàn | edge | bach_ho_tran_vuc R5 [1:45,2:44,3:11] SOURCE_MAP_ONLY | — | no |
| hunt_r05/c01/2 | Rìa an toàn | edge | bach_ho_tran_vuc R5 [1:45,2:44,3:11] SOURCE_MAP_ONLY | — | no |
| hunt_r05/c02/1 | Lối tuần tra | edge | bach_ho_tran_vuc R5 [1:45,2:44,3:11] SOURCE_MAP_ONLY | — | no |
| hunt_r05/c02/2 | Lối tuần tra | edge | bach_ho_tran_vuc R5 [1:45,2:44,3:11] SOURCE_MAP_ONLY | — | no |
| hunt_r05/c03/1 | Vùng kiếm ăn | core | bach_ho_tran_vuc R5 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r05/c03/2 | Vùng kiếm ăn | core | bach_ho_tran_vuc R5 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r05/c04/1 | Bãi nguyên liệu | core | bach_ho_tran_vuc R5 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r05/c04/2 | Bãi nguyên liệu | core | bach_ho_tran_vuc R5 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r05/c05/1 | Hốc xương / tinh chất | core | bach_ho_tran_vuc R5 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r05/c05/2 | Hốc xương / tinh chất | core | bach_ho_tran_vuc R5 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r05/c06/1 | Điểm thu thập | core | bach_ho_tran_vuc R5 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r05/c06/2 | Điểm thu thập | core | bach_ho_tran_vuc R5 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r05/c07/1 | Vùng phục kích | deep | bach_ho_tran_vuc R5 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r05/c07/2 | Vùng phục kích | deep | bach_ho_tran_vuc R5 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r05/c08/1 | Lãnh địa tinh anh | deep | bach_ho_tran_vuc R5 [1:11,2:45,3:44] SOURCE_MAP_ONLY | dang_hon_quy R5 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r05/c08/2 | Lãnh địa tinh anh | deep | bach_ho_tran_vuc R5 [1:11,2:45,3:44] SOURCE_MAP_ONLY | ho_yeu_mi_su R5 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r05/c09/1 | Di tích biến dị | deep | bach_ho_tran_vuc R5 [1:11,2:45,3:44] SOURCE_MAP_ONLY | ho_yeu_mi_su R5 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r05/c09/2 | Di tích biến dị | deep | bach_ho_tran_vuc R5 [1:11,2:45,3:44] SOURCE_MAP_ONLY | dang_hon_quy R5 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r05/c10/1 | Biên giới Boss | deep | bach_ho_tran_vuc R5 [1:11,2:45,3:44] SOURCE_MAP_ONLY | dang_hon_quy R5 [6:11,7:45,8:44] LOGICAL_HOLD | historical only |
| hunt_r05/c10/2 | Biên giới Boss | deep | bach_ho_tran_vuc R5 [1:11,2:45,3:44] SOURCE_MAP_ONLY | ho_yeu_mi_su R5 [7:11,8:45,9:44] LOGICAL_HOLD | historical only |
| hunt_r06/c01/1 | Rìa an toàn | edge | cot_giap_ma_tuong R6 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r06/c01/2 | Rìa an toàn | edge | cot_giap_ma_tuong R6 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r06/c02/1 | Lối tuần tra | edge | cot_giap_ma_tuong R6 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r06/c02/2 | Lối tuần tra | edge | cot_giap_ma_tuong R6 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r06/c03/1 | Vùng kiếm ăn | core | cot_giap_ma_tuong R6 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r06/c03/2 | Vùng kiếm ăn | core | cot_giap_ma_tuong R6 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r06/c04/1 | Bãi nguyên liệu | core | cot_giap_ma_tuong R6 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r06/c04/2 | Bãi nguyên liệu | core | cot_giap_ma_tuong R6 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r06/c05/1 | Hốc xương / tinh chất | core | cot_giap_ma_tuong R6 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r06/c05/2 | Hốc xương / tinh chất | core | cot_giap_ma_tuong R6 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r06/c06/1 | Điểm thu thập | core | cot_giap_ma_tuong R6 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r06/c06/2 | Điểm thu thập | core | cot_giap_ma_tuong R6 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r06/c07/1 | Vùng phục kích | deep | cot_giap_ma_tuong R6 [8:11,9:45,10:44] SOURCE_MAP_ONLY | — | no |
| hunt_r06/c07/2 | Vùng phục kích | deep | cot_giap_ma_tuong R6 [8:11,9:45,10:44] SOURCE_MAP_ONLY | — | no |
| hunt_r06/c08/1 | Lãnh địa tinh anh | deep | cot_giap_ma_tuong R6 [8:11,9:45,10:44] SOURCE_MAP_ONLY | phu_van_thach_linh R6 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r06/c08/2 | Lãnh địa tinh anh | deep | cot_giap_ma_tuong R6 [8:11,9:45,10:44] SOURCE_MAP_ONLY | phu_van_thach_linh R6 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r06/c09/1 | Di tích biến dị | deep | cot_giap_ma_tuong R6 [8:11,9:45,10:44] SOURCE_MAP_ONLY | phu_van_thach_linh R6 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r06/c09/2 | Di tích biến dị | deep | cot_giap_ma_tuong R6 [8:11,9:45,10:44] SOURCE_MAP_ONLY | phu_van_thach_linh R6 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r06/c10/1 | Biên giới Boss | deep | cot_giap_ma_tuong R6 [8:11,9:45,10:44] SOURCE_MAP_ONLY | phu_van_thach_linh R6 [7:11,8:45,9:44] LOGICAL_HOLD | historical only |
| hunt_r06/c10/2 | Biên giới Boss | deep | cot_giap_ma_tuong R6 [8:11,9:45,10:44] SOURCE_MAP_ONLY | phu_van_thach_linh R6 [7:11,8:45,9:44] LOGICAL_HOLD | historical only |
| hunt_r07/c01/1 | Rìa an toàn | edge | anh_duc_ma_sat R7 [1:45,2:44,3:11] SOURCE_MAP_ONLY | — | no |
| hunt_r07/c01/2 | Rìa an toàn | edge | vo_dau_quy_tuong R7 [2:45,3:44,4:11] SOURCE_MAP_ONLY | — | no |
| hunt_r07/c02/1 | Lối tuần tra | edge | vo_dau_quy_tuong R7 [2:45,3:44,4:11] SOURCE_MAP_ONLY | — | no |
| hunt_r07/c02/2 | Lối tuần tra | edge | anh_duc_ma_sat R7 [1:45,2:44,3:11] SOURCE_MAP_ONLY | — | no |
| hunt_r07/c03/1 | Vùng kiếm ăn | core | anh_duc_ma_sat R7 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r07/c03/2 | Vùng kiếm ăn | core | vo_dau_quy_tuong R7 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r07/c04/1 | Bãi nguyên liệu | core | vo_dau_quy_tuong R7 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r07/c04/2 | Bãi nguyên liệu | core | anh_duc_ma_sat R7 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r07/c05/1 | Hốc xương / tinh chất | core | vo_dau_quy_tuong R7 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r07/c05/2 | Hốc xương / tinh chất | core | anh_duc_ma_sat R7 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r07/c06/1 | Điểm thu thập | core | vo_dau_quy_tuong R7 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r07/c06/2 | Điểm thu thập | core | anh_duc_ma_sat R7 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r07/c07/1 | Vùng phục kích | deep | anh_duc_ma_sat R7 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r07/c07/2 | Vùng phục kích | deep | vo_dau_quy_tuong R7 [2:11,3:45,4:44] SOURCE_MAP_ONLY | — | no |
| hunt_r07/c08/1 | Lãnh địa tinh anh | deep | vo_dau_quy_tuong R7 [2:11,3:45,4:44] SOURCE_MAP_ONLY | phu_van_thach_linh R6.8 CROSS_HOLD | no |
| hunt_r07/c08/2 | Lãnh địa tinh anh | deep | anh_duc_ma_sat R7 [1:11,2:45,3:44] SOURCE_MAP_ONLY | phu_van_thach_linh R6.8 CROSS_HOLD | no |
| hunt_r07/c09/1 | Di tích biến dị | deep | anh_duc_ma_sat R7 [1:11,2:45,3:44] SOURCE_MAP_ONLY | phu_van_thach_linh R6.8 CROSS_HOLD | no |
| hunt_r07/c09/2 | Di tích biến dị | deep | vo_dau_quy_tuong R7 [2:11,3:45,4:44] SOURCE_MAP_ONLY | phu_van_thach_linh R6.8 CROSS_HOLD | no |
| hunt_r07/c10/1 | Biên giới Boss | deep | vo_dau_quy_tuong R7 [2:11,3:45,4:44] SOURCE_MAP_ONLY | phu_van_thach_linh R6.8 CROSS_HOLD | historical only |
| hunt_r07/c10/2 | Biên giới Boss | deep | anh_duc_ma_sat R7 [1:11,2:45,3:44] SOURCE_MAP_ONLY | phu_van_thach_linh R6.8 CROSS_HOLD | historical only |
| hunt_r08/c01/1 | Rìa an toàn | edge | hac_lan_ngu_yeu R8 [4:45,5:44,6:11] SOURCE_MAP_ONLY | — | no |
| hunt_r08/c01/2 | Rìa an toàn | edge | hac_lan_ngu_yeu R8 [4:45,5:44,6:11] SOURCE_MAP_ONLY | — | no |
| hunt_r08/c02/1 | Lối tuần tra | edge | hac_lan_ngu_yeu R8 [4:45,5:44,6:11] SOURCE_MAP_ONLY | — | no |
| hunt_r08/c02/2 | Lối tuần tra | edge | hac_lan_ngu_yeu R8 [4:45,5:44,6:11] SOURCE_MAP_ONLY | — | no |
| hunt_r08/c03/1 | Vùng kiếm ăn | core | hac_lan_ngu_yeu R8 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r08/c03/2 | Vùng kiếm ăn | core | hac_lan_ngu_yeu R8 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r08/c04/1 | Bãi nguyên liệu | core | hac_lan_ngu_yeu R8 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r08/c04/2 | Bãi nguyên liệu | core | hac_lan_ngu_yeu R8 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r08/c05/1 | Hốc xương / tinh chất | core | hac_lan_ngu_yeu R8 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r08/c05/2 | Hốc xương / tinh chất | core | hac_lan_ngu_yeu R8 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r08/c06/1 | Điểm thu thập | core | hac_lan_ngu_yeu R8 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r08/c06/2 | Điểm thu thập | core | hac_lan_ngu_yeu R8 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r08/c07/1 | Vùng phục kích | deep | hac_lan_ngu_yeu R8 [4:11,5:45,6:44] SOURCE_MAP_ONLY | — | no |
| hunt_r08/c07/2 | Vùng phục kích | deep | hac_lan_ngu_yeu R8 [4:11,5:45,6:44] SOURCE_MAP_ONLY | — | no |
| hunt_r08/c08/1 | Lãnh địa tinh anh | deep | hac_lan_ngu_yeu R8 [4:11,5:45,6:44] SOURCE_MAP_ONLY | han_duc_yeu_nga R8 [8:11,9:45,10:44] LOGICAL_HOLD | no |
| hunt_r08/c08/2 | Lãnh địa tinh anh | deep | hac_lan_ngu_yeu R8 [4:11,5:45,6:44] SOURCE_MAP_ONLY | han_duc_yeu_nga R8 [8:11,9:45,10:44] LOGICAL_HOLD | no |
| hunt_r08/c09/1 | Di tích biến dị | deep | hac_lan_ngu_yeu R8 [4:11,5:45,6:44] SOURCE_MAP_ONLY | han_duc_yeu_nga R8 [8:11,9:45,10:44] LOGICAL_HOLD | no |
| hunt_r08/c09/2 | Di tích biến dị | deep | hac_lan_ngu_yeu R8 [4:11,5:45,6:44] SOURCE_MAP_ONLY | han_duc_yeu_nga R8 [8:11,9:45,10:44] LOGICAL_HOLD | no |
| hunt_r08/c10/1 | Biên giới Boss | deep | hac_lan_ngu_yeu R8 [4:11,5:45,6:44] SOURCE_MAP_ONLY | han_duc_yeu_nga R8 [8:11,9:45,10:44] LOGICAL_HOLD | historical only |
| hunt_r08/c10/2 | Biên giới Boss | deep | hac_lan_ngu_yeu R8 [4:11,5:45,6:44] SOURCE_MAP_ONLY | han_duc_yeu_nga R8 [8:11,9:45,10:44] LOGICAL_HOLD | historical only |
| hunt_r09/c01/1 | Rìa an toàn | edge | kim_vu_ung R9 [4:45,5:44,6:11] SOURCE_MAP_ONLY | — | no |
| hunt_r09/c01/2 | Rìa an toàn | edge | kim_vu_ung R9 [4:45,5:44,6:11] SOURCE_MAP_ONLY | — | no |
| hunt_r09/c02/1 | Lối tuần tra | edge | kim_vu_ung R9 [4:45,5:44,6:11] SOURCE_MAP_ONLY | — | no |
| hunt_r09/c02/2 | Lối tuần tra | edge | kim_vu_ung R9 [4:45,5:44,6:11] SOURCE_MAP_ONLY | — | no |
| hunt_r09/c03/1 | Vùng kiếm ăn | core | kim_vu_ung R9 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r09/c03/2 | Vùng kiếm ăn | core | kim_vu_ung R9 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r09/c04/1 | Bãi nguyên liệu | core | kim_vu_ung R9 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r09/c04/2 | Bãi nguyên liệu | core | kim_vu_ung R9 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r09/c05/1 | Hốc xương / tinh chất | core | kim_vu_ung R9 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r09/c05/2 | Hốc xương / tinh chất | core | kim_vu_ung R9 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r09/c06/1 | Điểm thu thập | core | kim_vu_ung R9 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r09/c06/2 | Điểm thu thập | core | kim_vu_ung R9 [4:25,5:50,6:25] SOURCE_MAP_ONLY | — | no |
| hunt_r09/c07/1 | Vùng phục kích | deep | kim_vu_ung R9 [4:11,5:45,6:44] SOURCE_MAP_ONLY | — | no |
| hunt_r09/c07/2 | Vùng phục kích | deep | kim_vu_ung R9 [4:11,5:45,6:44] SOURCE_MAP_ONLY | — | no |
| hunt_r09/c08/1 | Lãnh địa tinh anh | deep | kim_vu_ung R9 [4:11,5:45,6:44] SOURCE_MAP_ONLY | han_duc_yeu_nga R8.9 CROSS_HOLD | no |
| hunt_r09/c08/2 | Lãnh địa tinh anh | deep | kim_vu_ung R9 [4:11,5:45,6:44] SOURCE_MAP_ONLY | han_duc_yeu_nga R8.9 CROSS_HOLD | no |
| hunt_r09/c09/1 | Di tích biến dị | deep | kim_vu_ung R9 [4:11,5:45,6:44] SOURCE_MAP_ONLY | han_duc_yeu_nga R8.9 CROSS_HOLD | no |
| hunt_r09/c09/2 | Di tích biến dị | deep | kim_vu_ung R9 [4:11,5:45,6:44] SOURCE_MAP_ONLY | han_duc_yeu_nga R8.9 CROSS_HOLD | no |
| hunt_r09/c10/1 | Biên giới Boss | deep | kim_vu_ung R9 [4:11,5:45,6:44] SOURCE_MAP_ONLY | han_duc_yeu_nga R8.9 CROSS_HOLD | historical only |
| hunt_r09/c10/2 | Biên giới Boss | deep | kim_vu_ung R9 [4:11,5:45,6:44] SOURCE_MAP_ONLY | han_duc_yeu_nga R8.9 CROSS_HOLD | historical only |
| hunt_r10/c01/1 | Rìa an toàn | edge | bach_cot_cuu_anh R10 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r10/c01/2 | Rìa an toàn | edge | bach_cot_cuu_anh R10 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r10/c02/1 | Lối tuần tra | edge | bach_cot_cuu_anh R10 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r10/c02/2 | Lối tuần tra | edge | bach_cot_cuu_anh R10 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r10/c03/1 | Vùng kiếm ăn | core | bach_cot_cuu_anh R10 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r10/c03/2 | Vùng kiếm ăn | core | bach_cot_cuu_anh R10 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r10/c04/1 | Bãi nguyên liệu | core | bach_cot_cuu_anh R10 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r10/c04/2 | Bãi nguyên liệu | core | bach_cot_cuu_anh R10 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r10/c05/1 | Hốc xương / tinh chất | core | bach_cot_cuu_anh R10 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r10/c05/2 | Hốc xương / tinh chất | core | bach_cot_cuu_anh R10 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r10/c06/1 | Điểm thu thập | core | bach_cot_cuu_anh R10 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r10/c06/2 | Điểm thu thập | core | bach_cot_cuu_anh R10 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r10/c07/1 | Vùng phục kích | deep | bach_cot_cuu_anh R10 [8:11,9:45,10:44] SOURCE_MAP_ONLY | — | no |
| hunt_r10/c07/2 | Vùng phục kích | deep | bach_cot_cuu_anh R10 [8:11,9:45,10:44] SOURCE_MAP_ONLY | — | no |
| hunt_r10/c08/1 | Lãnh địa tinh anh | deep | bach_cot_cuu_anh R10 [8:11,9:45,10:44] SOURCE_MAP_ONLY | da_du_quy R10 [8:11,9:45,10:44] LOGICAL_HOLD | no |
| hunt_r10/c08/2 | Lãnh địa tinh anh | deep | bach_cot_cuu_anh R10 [8:11,9:45,10:44] SOURCE_MAP_ONLY | hac_lien_ma_nu R10 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r10/c09/1 | Di tích biến dị | deep | bach_cot_cuu_anh R10 [8:11,9:45,10:44] SOURCE_MAP_ONLY | hac_lien_ma_nu R10 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r10/c09/2 | Di tích biến dị | deep | bach_cot_cuu_anh R10 [8:11,9:45,10:44] SOURCE_MAP_ONLY | da_du_quy R10 [8:11,9:45,10:44] LOGICAL_HOLD | no |
| hunt_r10/c10/1 | Biên giới Boss | deep | bach_cot_cuu_anh R10 [8:11,9:45,10:44] SOURCE_MAP_ONLY | da_du_quy R10 [8:11,9:45,10:44] LOGICAL_HOLD | historical only |
| hunt_r10/c10/2 | Biên giới Boss | deep | bach_cot_cuu_anh R10 [8:11,9:45,10:44] SOURCE_MAP_ONLY | hac_lien_ma_nu R10 [7:11,8:45,9:44] LOGICAL_HOLD | historical only |
| hunt_r11/c01/1 | Rìa an toàn | edge | u_minh_mieu R11 [1:78,2:19,3:3] SOURCE_MAP_ONLY | — | no |
| hunt_r11/c01/2 | Rìa an toàn | edge | u_minh_mieu R11 [1:78,2:19,3:3] SOURCE_MAP_ONLY | — | no |
| hunt_r11/c02/1 | Lối tuần tra | edge | u_minh_mieu R11 [1:78,2:19,3:3] SOURCE_MAP_ONLY | — | no |
| hunt_r11/c02/2 | Lối tuần tra | edge | u_minh_mieu R11 [1:78,2:19,3:3] SOURCE_MAP_ONLY | — | no |
| hunt_r11/c03/1 | Vùng kiếm ăn | core | u_minh_mieu R11 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r11/c03/2 | Vùng kiếm ăn | core | u_minh_mieu R11 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r11/c04/1 | Bãi nguyên liệu | core | u_minh_mieu R11 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r11/c04/2 | Bãi nguyên liệu | core | u_minh_mieu R11 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r11/c05/1 | Hốc xương / tinh chất | core | u_minh_mieu R11 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r11/c05/2 | Hốc xương / tinh chất | core | u_minh_mieu R11 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r11/c06/1 | Điểm thu thập | core | u_minh_mieu R11 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r11/c06/2 | Điểm thu thập | core | u_minh_mieu R11 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r11/c07/1 | Vùng phục kích | deep | u_minh_mieu R11 [1:38,2:37,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r11/c07/2 | Vùng phục kích | deep | u_minh_mieu R11 [1:38,2:37,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r11/c08/1 | Lãnh địa tinh anh | deep | u_minh_mieu R11 [1:38,2:37,3:25] SOURCE_MAP_ONLY | huyen_vu_tran_hai R11 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r11/c08/2 | Lãnh địa tinh anh | deep | u_minh_mieu R11 [1:38,2:37,3:25] SOURCE_MAP_ONLY | huyen_vu_tran_hai R11 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r11/c09/1 | Di tích biến dị | deep | u_minh_mieu R11 [1:38,2:37,3:25] SOURCE_MAP_ONLY | huyen_vu_tran_hai R11 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r11/c09/2 | Di tích biến dị | deep | u_minh_mieu R11 [1:38,2:37,3:25] SOURCE_MAP_ONLY | huyen_vu_tran_hai R11 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r11/c10/1 | Biên giới Boss | deep | u_minh_mieu R11 [1:38,2:37,3:25] SOURCE_MAP_ONLY | huyen_vu_tran_hai R11 [7:11,8:45,9:44] LOGICAL_HOLD | historical only |
| hunt_r11/c10/2 | Biên giới Boss | deep | u_minh_mieu R11 [1:38,2:37,3:25] SOURCE_MAP_ONLY | huyen_vu_tran_hai R11 [7:11,8:45,9:44] LOGICAL_HOLD | historical only |
| hunt_r12/c01/1 | Rìa an toàn | edge | liet_hoa_su R12 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r12/c01/2 | Rìa an toàn | edge | liet_hoa_su R12 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r12/c02/1 | Lối tuần tra | edge | liet_hoa_su R12 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r12/c02/2 | Lối tuần tra | edge | liet_hoa_su R12 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r12/c03/1 | Vùng kiếm ăn | core | liet_hoa_su R12 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r12/c03/2 | Vùng kiếm ăn | core | liet_hoa_su R12 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r12/c04/1 | Bãi nguyên liệu | core | liet_hoa_su R12 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r12/c04/2 | Bãi nguyên liệu | core | liet_hoa_su R12 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r12/c05/1 | Hốc xương / tinh chất | core | liet_hoa_su R12 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r12/c05/2 | Hốc xương / tinh chất | core | liet_hoa_su R12 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r12/c06/1 | Điểm thu thập | core | liet_hoa_su R12 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r12/c06/2 | Điểm thu thập | core | liet_hoa_su R12 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r12/c07/1 | Vùng phục kích | deep | liet_hoa_su R12 [3:11,4:45,5:44] SOURCE_MAP_ONLY | — | no |
| hunt_r12/c07/2 | Vùng phục kích | deep | liet_hoa_su R12 [3:11,4:45,5:44] SOURCE_MAP_ONLY | — | no |
| hunt_r12/c08/1 | Lãnh địa tinh anh | deep | liet_hoa_su R12 [3:11,4:45,5:44] SOURCE_MAP_ONLY | bang_phach_loc R12 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r12/c08/2 | Lãnh địa tinh anh | deep | liet_hoa_su R12 [3:11,4:45,5:44] SOURCE_MAP_ONLY | bang_phach_loc R12 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r12/c09/1 | Di tích biến dị | deep | liet_hoa_su R12 [3:11,4:45,5:44] SOURCE_MAP_ONLY | bang_phach_loc R12 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r12/c09/2 | Di tích biến dị | deep | liet_hoa_su R12 [3:11,4:45,5:44] SOURCE_MAP_ONLY | bang_phach_loc R12 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r12/c10/1 | Biên giới Boss | deep | liet_hoa_su R12 [3:11,4:45,5:44] SOURCE_MAP_ONLY | bang_phach_loc R12 [6:11,7:45,8:44] LOGICAL_HOLD | historical only |
| hunt_r12/c10/2 | Biên giới Boss | deep | liet_hoa_su R12 [3:11,4:45,5:44] SOURCE_MAP_ONLY | bang_phach_loc R12 [6:11,7:45,8:44] LOGICAL_HOLD | historical only |
| hunt_r13/c01/1 | Rìa an toàn | edge | hac_vu_yeu_tuong R13 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r13/c01/2 | Rìa an toàn | edge | hac_vu_yeu_tuong R13 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r13/c02/1 | Lối tuần tra | edge | hac_vu_yeu_tuong R13 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r13/c02/2 | Lối tuần tra | edge | hac_vu_yeu_tuong R13 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r13/c03/1 | Vùng kiếm ăn | core | hac_vu_yeu_tuong R13 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r13/c03/2 | Vùng kiếm ăn | core | hac_vu_yeu_tuong R13 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r13/c04/1 | Bãi nguyên liệu | core | hac_vu_yeu_tuong R13 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r13/c04/2 | Bãi nguyên liệu | core | hac_vu_yeu_tuong R13 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r13/c05/1 | Hốc xương / tinh chất | core | hac_vu_yeu_tuong R13 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r13/c05/2 | Hốc xương / tinh chất | core | hac_vu_yeu_tuong R13 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r13/c06/1 | Điểm thu thập | core | hac_vu_yeu_tuong R13 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r13/c06/2 | Điểm thu thập | core | hac_vu_yeu_tuong R13 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r13/c07/1 | Vùng phục kích | deep | hac_vu_yeu_tuong R13 [8:11,9:45,10:44] SOURCE_MAP_ONLY | — | no |
| hunt_r13/c07/2 | Vùng phục kích | deep | hac_vu_yeu_tuong R13 [8:11,9:45,10:44] SOURCE_MAP_ONLY | — | no |
| hunt_r13/c08/1 | Lãnh địa tinh anh | deep | hac_vu_yeu_tuong R13 [8:11,9:45,10:44] SOURCE_MAP_ONLY | bang_phach_loc R12.7 CROSS_HOLD | no |
| hunt_r13/c08/2 | Lãnh địa tinh anh | deep | hac_vu_yeu_tuong R13 [8:11,9:45,10:44] SOURCE_MAP_ONLY | bang_phach_loc R12.7 CROSS_HOLD | no |
| hunt_r13/c09/1 | Di tích biến dị | deep | hac_vu_yeu_tuong R13 [8:11,9:45,10:44] SOURCE_MAP_ONLY | bang_phach_loc R12.7 CROSS_HOLD | no |
| hunt_r13/c09/2 | Di tích biến dị | deep | hac_vu_yeu_tuong R13 [8:11,9:45,10:44] SOURCE_MAP_ONLY | bang_phach_loc R12.7 CROSS_HOLD | no |
| hunt_r13/c10/1 | Biên giới Boss | deep | hac_vu_yeu_tuong R13 [8:11,9:45,10:44] SOURCE_MAP_ONLY | bang_phach_loc R12.7 CROSS_HOLD | historical only |
| hunt_r13/c10/2 | Biên giới Boss | deep | hac_vu_yeu_tuong R13 [8:11,9:45,10:44] SOURCE_MAP_ONLY | bang_phach_loc R12.7 CROSS_HOLD | historical only |
| hunt_r14/c01/1 | Rìa an toàn | edge | bach_cot_yeu_nhan R14 [1:45,2:44,3:11] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c01/2 | Rìa an toàn | edge | bach_cot_yeu_nhan R14 [1:45,2:44,3:11] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c02/1 | Lối tuần tra | edge | bach_cot_yeu_nhan R14 [1:45,2:44,3:11] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c02/2 | Lối tuần tra | edge | bach_cot_yeu_nhan R14 [1:45,2:44,3:11] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c03/1 | Vùng kiếm ăn | core | bach_cot_yeu_nhan R14 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c03/2 | Vùng kiếm ăn | core | bach_cot_yeu_nhan R14 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c04/1 | Bãi nguyên liệu | core | bach_cot_yeu_nhan R14 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c04/2 | Bãi nguyên liệu | core | bach_cot_yeu_nhan R14 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c05/1 | Hốc xương / tinh chất | core | bach_cot_yeu_nhan R14 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c05/2 | Hốc xương / tinh chất | core | bach_cot_yeu_nhan R14 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c06/1 | Điểm thu thập | core | bach_cot_yeu_nhan R14 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c06/2 | Điểm thu thập | core | bach_cot_yeu_nhan R14 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c07/1 | Vùng phục kích | deep | bach_cot_yeu_nhan R14 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c07/2 | Vùng phục kích | deep | bach_cot_yeu_nhan R14 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c08/1 | Lãnh địa tinh anh | deep | bach_cot_yeu_nhan R14 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c08/2 | Lãnh địa tinh anh | deep | bach_cot_yeu_nhan R14 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c09/1 | Di tích biến dị | deep | bach_cot_yeu_nhan R14 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c09/2 | Di tích biến dị | deep | bach_cot_yeu_nhan R14 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r14/c10/1 | Biên giới Boss | deep | bach_cot_yeu_nhan R14 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | historical only |
| hunt_r14/c10/2 | Biên giới Boss | deep | bach_cot_yeu_nhan R14 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | historical only |
| hunt_r15/c01/1 | Rìa an toàn | edge | hac_giac_yeu_vien R15 [5:45,6:44,7:11] SOURCE_MAP_ONLY | — | no |
| hunt_r15/c01/2 | Rìa an toàn | edge | quy_hoa_phap_su R15 [1:78,2:19,3:3] SOURCE_MAP_ONLY | — | no |
| hunt_r15/c02/1 | Lối tuần tra | edge | quy_hoa_phap_su R15 [1:78,2:19,3:3] SOURCE_MAP_ONLY | — | no |
| hunt_r15/c02/2 | Lối tuần tra | edge | hac_giac_yeu_vien R15 [5:45,6:44,7:11] SOURCE_MAP_ONLY | — | no |
| hunt_r15/c03/1 | Vùng kiếm ăn | core | hac_giac_yeu_vien R15 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r15/c03/2 | Vùng kiếm ăn | core | quy_hoa_phap_su R15 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r15/c04/1 | Bãi nguyên liệu | core | hac_giac_yeu_vien R15 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r15/c04/2 | Bãi nguyên liệu | core | hac_giac_yeu_vien R15 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r15/c05/1 | Hốc xương / tinh chất | core | quy_hoa_phap_su R15 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r15/c05/2 | Hốc xương / tinh chất | core | quy_hoa_phap_su R15 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r15/c06/1 | Điểm thu thập | core | quy_hoa_phap_su R15 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r15/c06/2 | Điểm thu thập | core | hac_giac_yeu_vien R15 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r15/c07/1 | Vùng phục kích | deep | hac_giac_yeu_vien R15 [5:11,6:45,7:44] SOURCE_MAP_ONLY | — | no |
| hunt_r15/c07/2 | Vùng phục kích | deep | quy_hoa_phap_su R15 [1:38,2:37,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r15/c08/1 | Lãnh địa tinh anh | deep | quy_hoa_phap_su R15 [1:38,2:37,3:25] SOURCE_MAP_ONLY | hac_phong_cung_ky R16.8 CROSS_HOLD | no |
| hunt_r15/c08/2 | Lãnh địa tinh anh | deep | hac_giac_yeu_vien R15 [5:11,6:45,7:44] SOURCE_MAP_ONLY | hac_phong_cung_ky R16.8 CROSS_HOLD | no |
| hunt_r15/c09/1 | Di tích biến dị | deep | hac_giac_yeu_vien R15 [5:11,6:45,7:44] SOURCE_MAP_ONLY | hac_phong_cung_ky R16.8 CROSS_HOLD | no |
| hunt_r15/c09/2 | Di tích biến dị | deep | quy_hoa_phap_su R15 [1:38,2:37,3:25] SOURCE_MAP_ONLY | hac_phong_cung_ky R16.8 CROSS_HOLD | no |
| hunt_r15/c10/1 | Biên giới Boss | deep | quy_hoa_phap_su R15 [1:38,2:37,3:25] SOURCE_MAP_ONLY | hac_phong_cung_ky R16.8 CROSS_HOLD | historical only |
| hunt_r15/c10/2 | Biên giới Boss | deep | hac_giac_yeu_vien R15 [5:11,6:45,7:44] SOURCE_MAP_ONLY | hac_phong_cung_ky R16.8 CROSS_HOLD | historical only |
| hunt_r16/c01/1 | Rìa an toàn | edge | dia_nguc_ma_soai R16 [2:45,3:44,4:11] SOURCE_MAP_ONLY | — | no |
| hunt_r16/c01/2 | Rìa an toàn | edge | dia_nguc_ma_soai R16 [2:45,3:44,4:11] SOURCE_MAP_ONLY | — | no |
| hunt_r16/c02/1 | Lối tuần tra | edge | dia_nguc_ma_soai R16 [2:45,3:44,4:11] SOURCE_MAP_ONLY | — | no |
| hunt_r16/c02/2 | Lối tuần tra | edge | dia_nguc_ma_soai R16 [2:45,3:44,4:11] SOURCE_MAP_ONLY | — | no |
| hunt_r16/c03/1 | Vùng kiếm ăn | core | dia_nguc_ma_soai R16 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r16/c03/2 | Vùng kiếm ăn | core | dia_nguc_ma_soai R16 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r16/c04/1 | Bãi nguyên liệu | core | dia_nguc_ma_soai R16 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r16/c04/2 | Bãi nguyên liệu | core | dia_nguc_ma_soai R16 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r16/c05/1 | Hốc xương / tinh chất | core | dia_nguc_ma_soai R16 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r16/c05/2 | Hốc xương / tinh chất | core | dia_nguc_ma_soai R16 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r16/c06/1 | Điểm thu thập | core | dia_nguc_ma_soai R16 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r16/c06/2 | Điểm thu thập | core | dia_nguc_ma_soai R16 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r16/c07/1 | Vùng phục kích | deep | dia_nguc_ma_soai R16 [2:11,3:45,4:44] SOURCE_MAP_ONLY | — | no |
| hunt_r16/c07/2 | Vùng phục kích | deep | dia_nguc_ma_soai R16 [2:11,3:45,4:44] SOURCE_MAP_ONLY | — | no |
| hunt_r16/c08/1 | Lãnh địa tinh anh | deep | dia_nguc_ma_soai R16 [2:11,3:45,4:44] SOURCE_MAP_ONLY | hac_phong_cung_ky R16 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r16/c08/2 | Lãnh địa tinh anh | deep | dia_nguc_ma_soai R16 [2:11,3:45,4:44] SOURCE_MAP_ONLY | hac_phong_cung_ky R16 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r16/c09/1 | Di tích biến dị | deep | dia_nguc_ma_soai R16 [2:11,3:45,4:44] SOURCE_MAP_ONLY | hac_phong_cung_ky R16 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r16/c09/2 | Di tích biến dị | deep | dia_nguc_ma_soai R16 [2:11,3:45,4:44] SOURCE_MAP_ONLY | hac_phong_cung_ky R16 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r16/c10/1 | Biên giới Boss | deep | dia_nguc_ma_soai R16 [2:11,3:45,4:44] SOURCE_MAP_ONLY | hac_phong_cung_ky R16 [7:11,8:45,9:44] LOGICAL_HOLD | historical only |
| hunt_r16/c10/2 | Biên giới Boss | deep | dia_nguc_ma_soai R16 [2:11,3:45,4:44] SOURCE_MAP_ONLY | hac_phong_cung_ky R16 [7:11,8:45,9:44] LOGICAL_HOLD | historical only |
| hunt_r17/c01/1 | Rìa an toàn | edge | bang_phach_giao R17 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r17/c01/2 | Rìa an toàn | edge | bang_phach_giao R17 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r17/c02/1 | Lối tuần tra | edge | bang_phach_giao R17 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r17/c02/2 | Lối tuần tra | edge | bang_phach_giao R17 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r17/c03/1 | Vùng kiếm ăn | core | bang_phach_giao R17 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r17/c03/2 | Vùng kiếm ăn | core | bang_phach_giao R17 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r17/c04/1 | Bãi nguyên liệu | core | bang_phach_giao R17 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r17/c04/2 | Bãi nguyên liệu | core | bang_phach_giao R17 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r17/c05/1 | Hốc xương / tinh chất | core | bang_phach_giao R17 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r17/c05/2 | Hốc xương / tinh chất | core | bang_phach_giao R17 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r17/c06/1 | Điểm thu thập | core | bang_phach_giao R17 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r17/c06/2 | Điểm thu thập | core | bang_phach_giao R17 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r17/c07/1 | Vùng phục kích | deep | bang_phach_giao R17 [3:11,4:45,5:44] SOURCE_MAP_ONLY | — | no |
| hunt_r17/c07/2 | Vùng phục kích | deep | bang_phach_giao R17 [3:11,4:45,5:44] SOURCE_MAP_ONLY | — | no |
| hunt_r17/c08/1 | Lãnh địa tinh anh | deep | bang_phach_giao R17 [3:11,4:45,5:44] SOURCE_MAP_ONLY | am_ha_quy_tuong R17 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r17/c08/2 | Lãnh địa tinh anh | deep | bang_phach_giao R17 [3:11,4:45,5:44] SOURCE_MAP_ONLY | bich_lan_yeu_co R17 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r17/c09/1 | Di tích biến dị | deep | bang_phach_giao R17 [3:11,4:45,5:44] SOURCE_MAP_ONLY | bich_lan_yeu_co R17 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r17/c09/2 | Di tích biến dị | deep | bang_phach_giao R17 [3:11,4:45,5:44] SOURCE_MAP_ONLY | am_ha_quy_tuong R17 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r17/c10/1 | Biên giới Boss | deep | bang_phach_giao R17 [3:11,4:45,5:44] SOURCE_MAP_ONLY | am_ha_quy_tuong R17 [6:11,7:45,8:44] LOGICAL_HOLD | historical only |
| hunt_r17/c10/2 | Biên giới Boss | deep | bang_phach_giao R17 [3:11,4:45,5:44] SOURCE_MAP_ONLY | bich_lan_yeu_co R17 [7:11,8:45,9:44] LOGICAL_HOLD | historical only |
| hunt_r18/c01/1 | Rìa an toàn | edge | huyen_uyen_ma_quan R18 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r18/c01/2 | Rìa an toàn | edge | huyen_uyen_ma_quan R18 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r18/c02/1 | Lối tuần tra | edge | huyen_uyen_ma_quan R18 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r18/c02/2 | Lối tuần tra | edge | huyen_uyen_ma_quan R18 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r18/c03/1 | Vùng kiếm ăn | core | huyen_uyen_ma_quan R18 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r18/c03/2 | Vùng kiếm ăn | core | huyen_uyen_ma_quan R18 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r18/c04/1 | Bãi nguyên liệu | core | huyen_uyen_ma_quan R18 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r18/c04/2 | Bãi nguyên liệu | core | huyen_uyen_ma_quan R18 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r18/c05/1 | Hốc xương / tinh chất | core | huyen_uyen_ma_quan R18 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r18/c05/2 | Hốc xương / tinh chất | core | huyen_uyen_ma_quan R18 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r18/c06/1 | Điểm thu thập | core | huyen_uyen_ma_quan R18 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r18/c06/2 | Điểm thu thập | core | huyen_uyen_ma_quan R18 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r18/c07/1 | Vùng phục kích | deep | huyen_uyen_ma_quan R18 [8:11,9:45,10:44] SOURCE_MAP_ONLY | — | no |
| hunt_r18/c07/2 | Vùng phục kích | deep | huyen_uyen_ma_quan R18 [8:11,9:45,10:44] SOURCE_MAP_ONLY | — | no |
| hunt_r18/c08/1 | Lãnh địa tinh anh | deep | huyen_uyen_ma_quan R18 [8:11,9:45,10:44] SOURCE_MAP_ONLY | am_ha_quy_tuong R17.7 CROSS_HOLD | no |
| hunt_r18/c08/2 | Lãnh địa tinh anh | deep | huyen_uyen_ma_quan R18 [8:11,9:45,10:44] SOURCE_MAP_ONLY | bich_lan_yeu_co R17.8 CROSS_HOLD | no |
| hunt_r18/c09/1 | Di tích biến dị | deep | huyen_uyen_ma_quan R18 [8:11,9:45,10:44] SOURCE_MAP_ONLY | bich_lan_yeu_co R17.8 CROSS_HOLD | no |
| hunt_r18/c09/2 | Di tích biến dị | deep | huyen_uyen_ma_quan R18 [8:11,9:45,10:44] SOURCE_MAP_ONLY | am_ha_quy_tuong R17.7 CROSS_HOLD | no |
| hunt_r18/c10/1 | Biên giới Boss | deep | huyen_uyen_ma_quan R18 [8:11,9:45,10:44] SOURCE_MAP_ONLY | am_ha_quy_tuong R17.7 CROSS_HOLD | historical only |
| hunt_r18/c10/2 | Biên giới Boss | deep | huyen_uyen_ma_quan R18 [8:11,9:45,10:44] SOURCE_MAP_ONLY | bich_lan_yeu_co R17.8 CROSS_HOLD | historical only |
| hunt_r19/c01/1 | Rìa an toàn | edge | bat_tu_huyet_ma R19 [1:45,2:44,3:11] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c01/2 | Rìa an toàn | edge | bat_tu_huyet_ma R19 [1:45,2:44,3:11] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c02/1 | Lối tuần tra | edge | bat_tu_huyet_ma R19 [1:45,2:44,3:11] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c02/2 | Lối tuần tra | edge | bat_tu_huyet_ma R19 [1:45,2:44,3:11] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c03/1 | Vùng kiếm ăn | core | bat_tu_huyet_ma R19 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c03/2 | Vùng kiếm ăn | core | bat_tu_huyet_ma R19 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c04/1 | Bãi nguyên liệu | core | bat_tu_huyet_ma R19 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c04/2 | Bãi nguyên liệu | core | bat_tu_huyet_ma R19 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c05/1 | Hốc xương / tinh chất | core | bat_tu_huyet_ma R19 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c05/2 | Hốc xương / tinh chất | core | bat_tu_huyet_ma R19 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c06/1 | Điểm thu thập | core | bat_tu_huyet_ma R19 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c06/2 | Điểm thu thập | core | bat_tu_huyet_ma R19 [1:25,2:50,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c07/1 | Vùng phục kích | deep | bat_tu_huyet_ma R19 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c07/2 | Vùng phục kích | deep | bat_tu_huyet_ma R19 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c08/1 | Lãnh địa tinh anh | deep | bat_tu_huyet_ma R19 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c08/2 | Lãnh địa tinh anh | deep | bat_tu_huyet_ma R19 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c09/1 | Di tích biến dị | deep | bat_tu_huyet_ma R19 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c09/2 | Di tích biến dị | deep | bat_tu_huyet_ma R19 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | no |
| hunt_r19/c10/1 | Biên giới Boss | deep | bat_tu_huyet_ma R19 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | historical only |
| hunt_r19/c10/2 | Biên giới Boss | deep | bat_tu_huyet_ma R19 [1:11,2:45,3:44] SOURCE_MAP_ONLY | — | historical only |
| hunt_r20/c01/1 | Rìa an toàn | edge | cuu_thien_phuong_hoang R20 [6:45,7:44,8:11] SOURCE_MAP_ONLY | — | no |
| hunt_r20/c01/2 | Rìa an toàn | edge | cuu_thien_phuong_hoang R20 [6:45,7:44,8:11] SOURCE_MAP_ONLY | — | no |
| hunt_r20/c02/1 | Lối tuần tra | edge | cuu_thien_phuong_hoang R20 [6:45,7:44,8:11] SOURCE_MAP_ONLY | — | no |
| hunt_r20/c02/2 | Lối tuần tra | edge | cuu_thien_phuong_hoang R20 [6:45,7:44,8:11] SOURCE_MAP_ONLY | — | no |
| hunt_r20/c03/1 | Vùng kiếm ăn | core | cuu_thien_phuong_hoang R20 [6:25,7:50,8:25] SOURCE_MAP_ONLY | — | no |
| hunt_r20/c03/2 | Vùng kiếm ăn | core | cuu_thien_phuong_hoang R20 [6:25,7:50,8:25] SOURCE_MAP_ONLY | — | no |
| hunt_r20/c04/1 | Bãi nguyên liệu | core | cuu_thien_phuong_hoang R20 [6:25,7:50,8:25] SOURCE_MAP_ONLY | — | no |
| hunt_r20/c04/2 | Bãi nguyên liệu | core | cuu_thien_phuong_hoang R20 [6:25,7:50,8:25] SOURCE_MAP_ONLY | — | no |
| hunt_r20/c05/1 | Hốc xương / tinh chất | core | cuu_thien_phuong_hoang R20 [6:25,7:50,8:25] SOURCE_MAP_ONLY | — | no |
| hunt_r20/c05/2 | Hốc xương / tinh chất | core | cuu_thien_phuong_hoang R20 [6:25,7:50,8:25] SOURCE_MAP_ONLY | — | no |
| hunt_r20/c06/1 | Điểm thu thập | core | cuu_thien_phuong_hoang R20 [6:25,7:50,8:25] SOURCE_MAP_ONLY | — | no |
| hunt_r20/c06/2 | Điểm thu thập | core | cuu_thien_phuong_hoang R20 [6:25,7:50,8:25] SOURCE_MAP_ONLY | — | no |
| hunt_r20/c07/1 | Vùng phục kích | deep | cuu_thien_phuong_hoang R20 [6:11,7:45,8:44] SOURCE_MAP_ONLY | — | no |
| hunt_r20/c07/2 | Vùng phục kích | deep | cuu_thien_phuong_hoang R20 [6:11,7:45,8:44] SOURCE_MAP_ONLY | — | no |
| hunt_r20/c08/1 | Lãnh địa tinh anh | deep | cuu_thien_phuong_hoang R20 [6:11,7:45,8:44] SOURCE_MAP_ONLY | van_kiem_co_ve R21.8 CROSS_HOLD | no |
| hunt_r20/c08/2 | Lãnh địa tinh anh | deep | cuu_thien_phuong_hoang R20 [6:11,7:45,8:44] SOURCE_MAP_ONLY | van_kiem_co_ve R21.8 CROSS_HOLD | no |
| hunt_r20/c09/1 | Di tích biến dị | deep | cuu_thien_phuong_hoang R20 [6:11,7:45,8:44] SOURCE_MAP_ONLY | van_kiem_co_ve R21.8 CROSS_HOLD | no |
| hunt_r20/c09/2 | Di tích biến dị | deep | cuu_thien_phuong_hoang R20 [6:11,7:45,8:44] SOURCE_MAP_ONLY | van_kiem_co_ve R21.8 CROSS_HOLD | no |
| hunt_r20/c10/1 | Biên giới Boss | deep | cuu_thien_phuong_hoang R20 [6:11,7:45,8:44] SOURCE_MAP_ONLY | van_kiem_co_ve R21.8 CROSS_HOLD | historical only |
| hunt_r20/c10/2 | Biên giới Boss | deep | cuu_thien_phuong_hoang R20 [6:11,7:45,8:44] SOURCE_MAP_ONLY | van_kiem_co_ve R21.8 CROSS_HOLD | historical only |
| hunt_r21/c01/1 | Rìa an toàn | edge | huyet_nguyet_quy_vuong R21 [5:45,6:44,7:11] SOURCE_MAP_ONLY | — | no |
| hunt_r21/c01/2 | Rìa an toàn | edge | huyet_nguyet_quy_vuong R21 [5:45,6:44,7:11] SOURCE_MAP_ONLY | — | no |
| hunt_r21/c02/1 | Lối tuần tra | edge | huyet_nguyet_quy_vuong R21 [5:45,6:44,7:11] SOURCE_MAP_ONLY | — | no |
| hunt_r21/c02/2 | Lối tuần tra | edge | huyet_nguyet_quy_vuong R21 [5:45,6:44,7:11] SOURCE_MAP_ONLY | — | no |
| hunt_r21/c03/1 | Vùng kiếm ăn | core | huyet_nguyet_quy_vuong R21 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r21/c03/2 | Vùng kiếm ăn | core | huyet_nguyet_quy_vuong R21 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r21/c04/1 | Bãi nguyên liệu | core | huyet_nguyet_quy_vuong R21 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r21/c04/2 | Bãi nguyên liệu | core | huyet_nguyet_quy_vuong R21 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r21/c05/1 | Hốc xương / tinh chất | core | huyet_nguyet_quy_vuong R21 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r21/c05/2 | Hốc xương / tinh chất | core | huyet_nguyet_quy_vuong R21 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r21/c06/1 | Điểm thu thập | core | huyet_nguyet_quy_vuong R21 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r21/c06/2 | Điểm thu thập | core | huyet_nguyet_quy_vuong R21 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r21/c07/1 | Vùng phục kích | deep | huyet_nguyet_quy_vuong R21 [5:11,6:45,7:44] SOURCE_MAP_ONLY | — | no |
| hunt_r21/c07/2 | Vùng phục kích | deep | huyet_nguyet_quy_vuong R21 [5:11,6:45,7:44] SOURCE_MAP_ONLY | — | no |
| hunt_r21/c08/1 | Lãnh địa tinh anh | deep | huyet_nguyet_quy_vuong R21 [5:11,6:45,7:44] SOURCE_MAP_ONLY | van_kiem_co_ve R21 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r21/c08/2 | Lãnh địa tinh anh | deep | huyet_nguyet_quy_vuong R21 [5:11,6:45,7:44] SOURCE_MAP_ONLY | van_kiem_co_ve R21 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r21/c09/1 | Di tích biến dị | deep | huyet_nguyet_quy_vuong R21 [5:11,6:45,7:44] SOURCE_MAP_ONLY | van_kiem_co_ve R21 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r21/c09/2 | Di tích biến dị | deep | huyet_nguyet_quy_vuong R21 [5:11,6:45,7:44] SOURCE_MAP_ONLY | van_kiem_co_ve R21 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r21/c10/1 | Biên giới Boss | deep | huyet_nguyet_quy_vuong R21 [5:11,6:45,7:44] SOURCE_MAP_ONLY | van_kiem_co_ve R21 [7:11,8:45,9:44] LOGICAL_HOLD | historical only |
| hunt_r21/c10/2 | Biên giới Boss | deep | huyet_nguyet_quy_vuong R21 [5:11,6:45,7:44] SOURCE_MAP_ONLY | van_kiem_co_ve R21 [7:11,8:45,9:44] LOGICAL_HOLD | historical only |
| hunt_r22/c01/1 | Rìa an toàn | edge | hu_khong_thien_chu R22 [8:25,9:38,10:37] SOURCE_MAP_ONLY | — | no |
| hunt_r22/c01/2 | Rìa an toàn | edge | hu_khong_thien_chu R22 [8:25,9:38,10:37] SOURCE_MAP_ONLY | — | no |
| hunt_r22/c02/1 | Lối tuần tra | edge | hu_khong_thien_chu R22 [8:25,9:38,10:37] SOURCE_MAP_ONLY | — | no |
| hunt_r22/c02/2 | Lối tuần tra | edge | hu_khong_thien_chu R22 [8:25,9:38,10:37] SOURCE_MAP_ONLY | — | no |
| hunt_r22/c03/1 | Vùng kiếm ăn | core | hu_khong_thien_chu R22 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r22/c03/2 | Vùng kiếm ăn | core | hu_khong_thien_chu R22 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r22/c04/1 | Bãi nguyên liệu | core | hu_khong_thien_chu R22 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r22/c04/2 | Bãi nguyên liệu | core | hu_khong_thien_chu R22 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r22/c05/1 | Hốc xương / tinh chất | core | hu_khong_thien_chu R22 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r22/c05/2 | Hốc xương / tinh chất | core | hu_khong_thien_chu R22 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r22/c06/1 | Điểm thu thập | core | hu_khong_thien_chu R22 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r22/c06/2 | Điểm thu thập | core | hu_khong_thien_chu R22 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r22/c07/1 | Vùng phục kích | deep | hu_khong_thien_chu R22 [8:3,9:19,10:78] SOURCE_MAP_ONLY | — | no |
| hunt_r22/c07/2 | Vùng phục kích | deep | hu_khong_thien_chu R22 [8:3,9:19,10:78] SOURCE_MAP_ONLY | — | no |
| hunt_r22/c08/1 | Lãnh địa tinh anh | deep | hu_khong_thien_chu R22 [8:3,9:19,10:78] SOURCE_MAP_ONLY | cuu_u_thi_hoang R22 [8:11,9:45,10:44] LOGICAL_HOLD | no |
| hunt_r22/c08/2 | Lãnh địa tinh anh | deep | hu_khong_thien_chu R22 [8:3,9:19,10:78] SOURCE_MAP_ONLY | hac_nhat_ma_vuong R22 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r22/c09/1 | Di tích biến dị | deep | hu_khong_thien_chu R22 [8:3,9:19,10:78] SOURCE_MAP_ONLY | hac_nhat_ma_vuong R22 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r22/c09/2 | Di tích biến dị | deep | hu_khong_thien_chu R22 [8:3,9:19,10:78] SOURCE_MAP_ONLY | cuu_u_thi_hoang R22 [8:11,9:45,10:44] LOGICAL_HOLD | no |
| hunt_r22/c10/1 | Biên giới Boss | deep | hu_khong_thien_chu R22 [8:3,9:19,10:78] SOURCE_MAP_ONLY | cuu_u_thi_hoang R22 [8:11,9:45,10:44] LOGICAL_HOLD | historical only |
| hunt_r22/c10/2 | Biên giới Boss | deep | hu_khong_thien_chu R22 [8:3,9:19,10:78] SOURCE_MAP_ONLY | hac_nhat_ma_vuong R22 [7:11,8:45,9:44] LOGICAL_HOLD | historical only |
| hunt_r23/c01/1 | Rìa an toàn | edge | hu_khong_linh_mieu R23 [2:45,3:44,4:11] SOURCE_MAP_ONLY | — | no |
| hunt_r23/c01/2 | Rìa an toàn | edge | hu_khong_linh_mieu R23 [2:45,3:44,4:11] SOURCE_MAP_ONLY | — | no |
| hunt_r23/c02/1 | Lối tuần tra | edge | hu_khong_linh_mieu R23 [2:45,3:44,4:11] SOURCE_MAP_ONLY | — | no |
| hunt_r23/c02/2 | Lối tuần tra | edge | hu_khong_linh_mieu R23 [2:45,3:44,4:11] SOURCE_MAP_ONLY | — | no |
| hunt_r23/c03/1 | Vùng kiếm ăn | core | hu_khong_linh_mieu R23 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r23/c03/2 | Vùng kiếm ăn | core | hu_khong_linh_mieu R23 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r23/c04/1 | Bãi nguyên liệu | core | hu_khong_linh_mieu R23 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r23/c04/2 | Bãi nguyên liệu | core | hu_khong_linh_mieu R23 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r23/c05/1 | Hốc xương / tinh chất | core | hu_khong_linh_mieu R23 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r23/c05/2 | Hốc xương / tinh chất | core | hu_khong_linh_mieu R23 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r23/c06/1 | Điểm thu thập | core | hu_khong_linh_mieu R23 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r23/c06/2 | Điểm thu thập | core | hu_khong_linh_mieu R23 [2:25,3:50,4:25] SOURCE_MAP_ONLY | — | no |
| hunt_r23/c07/1 | Vùng phục kích | deep | hu_khong_linh_mieu R23 [2:11,3:45,4:44] SOURCE_MAP_ONLY | — | no |
| hunt_r23/c07/2 | Vùng phục kích | deep | hu_khong_linh_mieu R23 [2:11,3:45,4:44] SOURCE_MAP_ONLY | — | no |
| hunt_r23/c08/1 | Lãnh địa tinh anh | deep | hu_khong_linh_mieu R23 [2:11,3:45,4:44] SOURCE_MAP_ONLY | thai_duong_kim_o R23 [8:3,9:19,10:78] LOGICAL_HOLD | no |
| hunt_r23/c08/2 | Lãnh địa tinh anh | deep | hu_khong_linh_mieu R23 [2:11,3:45,4:44] SOURCE_MAP_ONLY | thai_duong_kim_o R23 [8:3,9:19,10:78] LOGICAL_HOLD | no |
| hunt_r23/c09/1 | Di tích biến dị | deep | hu_khong_linh_mieu R23 [2:11,3:45,4:44] SOURCE_MAP_ONLY | thai_duong_kim_o R23 [8:3,9:19,10:78] LOGICAL_HOLD | no |
| hunt_r23/c09/2 | Di tích biến dị | deep | hu_khong_linh_mieu R23 [2:11,3:45,4:44] SOURCE_MAP_ONLY | thai_duong_kim_o R23 [8:3,9:19,10:78] LOGICAL_HOLD | no |
| hunt_r23/c10/1 | Biên giới Boss | deep | hu_khong_linh_mieu R23 [2:11,3:45,4:44] SOURCE_MAP_ONLY | thai_duong_kim_o R23 [8:3,9:19,10:78] LOGICAL_HOLD | historical only |
| hunt_r23/c10/2 | Biên giới Boss | deep | hu_khong_linh_mieu R23 [2:11,3:45,4:44] SOURCE_MAP_ONLY | thai_duong_kim_o R23 [8:3,9:19,10:78] LOGICAL_HOLD | historical only |
| hunt_r24/c01/1 | Rìa an toàn | edge | hon_don_hung_thu R24 [8:25,9:38,10:37] SOURCE_MAP_ONLY | — | no |
| hunt_r24/c01/2 | Rìa an toàn | edge | hon_don_hung_thu R24 [8:25,9:38,10:37] SOURCE_MAP_ONLY | — | no |
| hunt_r24/c02/1 | Lối tuần tra | edge | hon_don_hung_thu R24 [8:25,9:38,10:37] SOURCE_MAP_ONLY | — | no |
| hunt_r24/c02/2 | Lối tuần tra | edge | hon_don_hung_thu R24 [8:25,9:38,10:37] SOURCE_MAP_ONLY | — | no |
| hunt_r24/c03/1 | Vùng kiếm ăn | core | hon_don_hung_thu R24 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r24/c03/2 | Vùng kiếm ăn | core | hon_don_hung_thu R24 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r24/c04/1 | Bãi nguyên liệu | core | hon_don_hung_thu R24 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r24/c04/2 | Bãi nguyên liệu | core | hon_don_hung_thu R24 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r24/c05/1 | Hốc xương / tinh chất | core | hon_don_hung_thu R24 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r24/c05/2 | Hốc xương / tinh chất | core | hon_don_hung_thu R24 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r24/c06/1 | Điểm thu thập | core | hon_don_hung_thu R24 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r24/c06/2 | Điểm thu thập | core | hon_don_hung_thu R24 [8:10,9:30,10:60] SOURCE_MAP_ONLY | — | no |
| hunt_r24/c07/1 | Vùng phục kích | deep | hon_don_hung_thu R24 [8:3,9:19,10:78] SOURCE_MAP_ONLY | — | no |
| hunt_r24/c07/2 | Vùng phục kích | deep | hon_don_hung_thu R24 [8:3,9:19,10:78] SOURCE_MAP_ONLY | — | no |
| hunt_r24/c08/1 | Lãnh địa tinh anh | deep | hon_don_hung_thu R24 [8:3,9:19,10:78] SOURCE_MAP_ONLY | thai_duong_kim_o R23.10 CROSS_HOLD | no |
| hunt_r24/c08/2 | Lãnh địa tinh anh | deep | hon_don_hung_thu R24 [8:3,9:19,10:78] SOURCE_MAP_ONLY | thai_duong_kim_o R23.10 CROSS_HOLD | no |
| hunt_r24/c09/1 | Di tích biến dị | deep | hon_don_hung_thu R24 [8:3,9:19,10:78] SOURCE_MAP_ONLY | thai_duong_kim_o R23.10 CROSS_HOLD | no |
| hunt_r24/c09/2 | Di tích biến dị | deep | hon_don_hung_thu R24 [8:3,9:19,10:78] SOURCE_MAP_ONLY | thai_duong_kim_o R23.10 CROSS_HOLD | no |
| hunt_r24/c10/1 | Biên giới Boss | deep | hon_don_hung_thu R24 [8:3,9:19,10:78] SOURCE_MAP_ONLY | thai_duong_kim_o R23.10 CROSS_HOLD | historical only |
| hunt_r24/c10/2 | Biên giới Boss | deep | hon_don_hung_thu R24 [8:3,9:19,10:78] SOURCE_MAP_ONLY | thai_duong_kim_o R23.10 CROSS_HOLD | historical only |
| hunt_r25/c01/1 | Rìa an toàn | edge | cuu_u_yeu_ton R25 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r25/c01/2 | Rìa an toàn | edge | cuu_u_yeu_ton R25 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r25/c02/1 | Lối tuần tra | edge | cuu_u_yeu_ton R25 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r25/c02/2 | Lối tuần tra | edge | cuu_u_yeu_ton R25 [8:45,9:44,10:11] SOURCE_MAP_ONLY | — | no |
| hunt_r25/c03/1 | Vùng kiếm ăn | core | cuu_u_yeu_ton R25 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r25/c03/2 | Vùng kiếm ăn | core | cuu_u_yeu_ton R25 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r25/c04/1 | Bãi nguyên liệu | core | cuu_u_yeu_ton R25 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r25/c04/2 | Bãi nguyên liệu | core | cuu_u_yeu_ton R25 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r25/c05/1 | Hốc xương / tinh chất | core | cuu_u_yeu_ton R25 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r25/c05/2 | Hốc xương / tinh chất | core | cuu_u_yeu_ton R25 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r25/c06/1 | Điểm thu thập | core | cuu_u_yeu_ton R25 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r25/c06/2 | Điểm thu thập | core | cuu_u_yeu_ton R25 [8:25,9:50,10:25] SOURCE_MAP_ONLY | — | no |
| hunt_r25/c07/1 | Vùng phục kích | deep | cuu_u_yeu_ton R25 [8:11,9:45,10:44] SOURCE_MAP_ONLY | — | no |
| hunt_r25/c07/2 | Vùng phục kích | deep | cuu_u_yeu_ton R25 [8:11,9:45,10:44] SOURCE_MAP_ONLY | — | no |
| hunt_r25/c08/1 | Lãnh địa tinh anh | deep | cuu_u_yeu_ton R25 [8:11,9:45,10:44] SOURCE_MAP_ONLY | van_cot_huyet_ho R25 [8:11,9:45,10:44] LOGICAL_HOLD | no |
| hunt_r25/c08/2 | Lãnh địa tinh anh | deep | cuu_u_yeu_ton R25 [8:11,9:45,10:44] SOURCE_MAP_ONLY | van_cot_huyet_ho R25 [8:11,9:45,10:44] LOGICAL_HOLD | no |
| hunt_r25/c09/1 | Di tích biến dị | deep | cuu_u_yeu_ton R25 [8:11,9:45,10:44] SOURCE_MAP_ONLY | van_cot_huyet_ho R25 [8:11,9:45,10:44] LOGICAL_HOLD | no |
| hunt_r25/c09/2 | Di tích biến dị | deep | cuu_u_yeu_ton R25 [8:11,9:45,10:44] SOURCE_MAP_ONLY | van_cot_huyet_ho R25 [8:11,9:45,10:44] LOGICAL_HOLD | no |
| hunt_r25/c10/1 | Biên giới Boss | deep | cuu_u_yeu_ton R25 [8:11,9:45,10:44] SOURCE_MAP_ONLY | van_cot_huyet_ho R25 [8:11,9:45,10:44] LOGICAL_HOLD | historical only |
| hunt_r25/c10/2 | Biên giới Boss | deep | cuu_u_yeu_ton R25 [8:11,9:45,10:44] SOURCE_MAP_ONLY | van_cot_huyet_ho R25 [8:11,9:45,10:44] LOGICAL_HOLD | historical only |
| hunt_r26/c01/1 | Rìa an toàn | edge | hu_khong_yeu_lien R26 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r26/c01/2 | Rìa an toàn | edge | cuu_u_huyet_hat R26 [5:45,6:44,7:11] SOURCE_MAP_ONLY | — | no |
| hunt_r26/c02/1 | Lối tuần tra | edge | cuu_u_huyet_hat R26 [5:45,6:44,7:11] SOURCE_MAP_ONLY | — | no |
| hunt_r26/c02/2 | Lối tuần tra | edge | hu_khong_yeu_lien R26 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r26/c03/1 | Vùng kiếm ăn | core | hu_khong_yeu_lien R26 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r26/c03/2 | Vùng kiếm ăn | core | cuu_u_huyet_hat R26 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r26/c04/1 | Bãi nguyên liệu | core | cuu_u_huyet_hat R26 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r26/c04/2 | Bãi nguyên liệu | core | hu_khong_yeu_lien R26 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r26/c05/1 | Hốc xương / tinh chất | core | hu_khong_yeu_lien R26 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r26/c05/2 | Hốc xương / tinh chất | core | cuu_u_huyet_hat R26 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r26/c06/1 | Điểm thu thập | core | cuu_u_huyet_hat R26 [5:25,6:50,7:25] SOURCE_MAP_ONLY | — | no |
| hunt_r26/c06/2 | Điểm thu thập | core | hu_khong_yeu_lien R26 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r26/c07/1 | Vùng phục kích | deep | hu_khong_yeu_lien R26 [3:11,4:45,5:44] SOURCE_MAP_ONLY | — | no |
| hunt_r26/c07/2 | Vùng phục kích | deep | cuu_u_huyet_hat R26 [5:11,6:45,7:44] SOURCE_MAP_ONLY | — | no |
| hunt_r26/c08/1 | Lãnh địa tinh anh | deep | cuu_u_huyet_hat R26 [5:11,6:45,7:44] SOURCE_MAP_ONLY | van_cot_huyet_ho R25.9 CROSS_HOLD | no |
| hunt_r26/c08/2 | Lãnh địa tinh anh | deep | hu_khong_yeu_lien R26 [3:11,4:45,5:44] SOURCE_MAP_ONLY | van_cot_huyet_ho R25.9 CROSS_HOLD | no |
| hunt_r26/c09/1 | Di tích biến dị | deep | hu_khong_yeu_lien R26 [3:11,4:45,5:44] SOURCE_MAP_ONLY | van_cot_huyet_ho R25.9 CROSS_HOLD | no |
| hunt_r26/c09/2 | Di tích biến dị | deep | cuu_u_huyet_hat R26 [5:11,6:45,7:44] SOURCE_MAP_ONLY | van_cot_huyet_ho R25.9 CROSS_HOLD | no |
| hunt_r26/c10/1 | Biên giới Boss | deep | cuu_u_huyet_hat R26 [5:11,6:45,7:44] SOURCE_MAP_ONLY | van_cot_huyet_ho R25.9 CROSS_HOLD | historical only |
| hunt_r26/c10/2 | Biên giới Boss | deep | hu_khong_yeu_lien R26 [3:11,4:45,5:44] SOURCE_MAP_ONLY | van_cot_huyet_ho R25.9 CROSS_HOLD | historical only |
| hunt_r27/c01/1 | Rìa an toàn | edge | diet_gioi_ma_su R27 [7:45,8:44,9:11] SOURCE_MAP_ONLY | — | no |
| hunt_r27/c01/2 | Rìa an toàn | edge | diet_gioi_ma_su R27 [7:45,8:44,9:11] SOURCE_MAP_ONLY | — | no |
| hunt_r27/c02/1 | Lối tuần tra | edge | diet_gioi_ma_su R27 [7:45,8:44,9:11] SOURCE_MAP_ONLY | — | no |
| hunt_r27/c02/2 | Lối tuần tra | edge | diet_gioi_ma_su R27 [7:45,8:44,9:11] SOURCE_MAP_ONLY | — | no |
| hunt_r27/c03/1 | Vùng kiếm ăn | core | diet_gioi_ma_su R27 [7:25,8:50,9:25] SOURCE_MAP_ONLY | — | no |
| hunt_r27/c03/2 | Vùng kiếm ăn | core | diet_gioi_ma_su R27 [7:25,8:50,9:25] SOURCE_MAP_ONLY | — | no |
| hunt_r27/c04/1 | Bãi nguyên liệu | core | diet_gioi_ma_su R27 [7:25,8:50,9:25] SOURCE_MAP_ONLY | — | no |
| hunt_r27/c04/2 | Bãi nguyên liệu | core | diet_gioi_ma_su R27 [7:25,8:50,9:25] SOURCE_MAP_ONLY | — | no |
| hunt_r27/c05/1 | Hốc xương / tinh chất | core | diet_gioi_ma_su R27 [7:25,8:50,9:25] SOURCE_MAP_ONLY | — | no |
| hunt_r27/c05/2 | Hốc xương / tinh chất | core | diet_gioi_ma_su R27 [7:25,8:50,9:25] SOURCE_MAP_ONLY | — | no |
| hunt_r27/c06/1 | Điểm thu thập | core | diet_gioi_ma_su R27 [7:25,8:50,9:25] SOURCE_MAP_ONLY | — | no |
| hunt_r27/c06/2 | Điểm thu thập | core | diet_gioi_ma_su R27 [7:25,8:50,9:25] SOURCE_MAP_ONLY | — | no |
| hunt_r27/c07/1 | Vùng phục kích | deep | diet_gioi_ma_su R27 [7:11,8:45,9:44] SOURCE_MAP_ONLY | — | no |
| hunt_r27/c07/2 | Vùng phục kích | deep | diet_gioi_ma_su R27 [7:11,8:45,9:44] SOURCE_MAP_ONLY | — | no |
| hunt_r27/c08/1 | Lãnh địa tinh anh | deep | diet_gioi_ma_su R27 [7:11,8:45,9:44] SOURCE_MAP_ONLY | thai_co_co_hoang R27 [8:3,9:19,10:78] LOGICAL_HOLD | no |
| hunt_r27/c08/2 | Lãnh địa tinh anh | deep | diet_gioi_ma_su R27 [7:11,8:45,9:44] SOURCE_MAP_ONLY | thai_co_co_hoang R27 [8:3,9:19,10:78] LOGICAL_HOLD | no |
| hunt_r27/c09/1 | Di tích biến dị | deep | diet_gioi_ma_su R27 [7:11,8:45,9:44] SOURCE_MAP_ONLY | thai_co_co_hoang R27 [8:3,9:19,10:78] LOGICAL_HOLD | no |
| hunt_r27/c09/2 | Di tích biến dị | deep | diet_gioi_ma_su R27 [7:11,8:45,9:44] SOURCE_MAP_ONLY | thai_co_co_hoang R27 [8:3,9:19,10:78] LOGICAL_HOLD | no |
| hunt_r27/c10/1 | Biên giới Boss | deep | diet_gioi_ma_su R27 [7:11,8:45,9:44] SOURCE_MAP_ONLY | thai_co_co_hoang R27 [8:3,9:19,10:78] LOGICAL_HOLD | historical only |
| hunt_r27/c10/2 | Biên giới Boss | deep | diet_gioi_ma_su R27 [7:11,8:45,9:44] SOURCE_MAP_ONLY | thai_co_co_hoang R27 [8:3,9:19,10:78] LOGICAL_HOLD | historical only |
| hunt_r28/c01/1 | Rìa an toàn | edge | hon_nguyen_lan_thu R28 [1:78,2:19,3:3] SOURCE_MAP_ONLY | — | no |
| hunt_r28/c01/2 | Rìa an toàn | edge | hon_nguyen_lan_thu R28 [1:78,2:19,3:3] SOURCE_MAP_ONLY | — | no |
| hunt_r28/c02/1 | Lối tuần tra | edge | hon_nguyen_lan_thu R28 [1:78,2:19,3:3] SOURCE_MAP_ONLY | — | no |
| hunt_r28/c02/2 | Lối tuần tra | edge | hon_nguyen_lan_thu R28 [1:78,2:19,3:3] SOURCE_MAP_ONLY | — | no |
| hunt_r28/c03/1 | Vùng kiếm ăn | core | hon_nguyen_lan_thu R28 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r28/c03/2 | Vùng kiếm ăn | core | hon_nguyen_lan_thu R28 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r28/c04/1 | Bãi nguyên liệu | core | hon_nguyen_lan_thu R28 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r28/c04/2 | Bãi nguyên liệu | core | hon_nguyen_lan_thu R28 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r28/c05/1 | Hốc xương / tinh chất | core | hon_nguyen_lan_thu R28 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r28/c05/2 | Hốc xương / tinh chất | core | hon_nguyen_lan_thu R28 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r28/c06/1 | Điểm thu thập | core | hon_nguyen_lan_thu R28 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r28/c06/2 | Điểm thu thập | core | hon_nguyen_lan_thu R28 [1:60,2:30,3:10] SOURCE_MAP_ONLY | — | no |
| hunt_r28/c07/1 | Vùng phục kích | deep | hon_nguyen_lan_thu R28 [1:38,2:37,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r28/c07/2 | Vùng phục kích | deep | hon_nguyen_lan_thu R28 [1:38,2:37,3:25] SOURCE_MAP_ONLY | — | no |
| hunt_r28/c08/1 | Lãnh địa tinh anh | deep | hon_nguyen_lan_thu R28 [1:38,2:37,3:25] SOURCE_MAP_ONLY | hon_don_co_thu R28 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r28/c08/2 | Lãnh địa tinh anh | deep | hon_nguyen_lan_thu R28 [1:38,2:37,3:25] SOURCE_MAP_ONLY | hon_don_co_thu R28 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r28/c09/1 | Di tích biến dị | deep | hon_nguyen_lan_thu R28 [1:38,2:37,3:25] SOURCE_MAP_ONLY | hon_don_co_thu R28 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r28/c09/2 | Di tích biến dị | deep | hon_nguyen_lan_thu R28 [1:38,2:37,3:25] SOURCE_MAP_ONLY | hon_don_co_thu R28 [6:11,7:45,8:44] LOGICAL_HOLD | no |
| hunt_r28/c10/1 | Biên giới Boss | deep | hon_nguyen_lan_thu R28 [1:38,2:37,3:25] SOURCE_MAP_ONLY | hon_don_co_thu R28 [6:11,7:45,8:44] LOGICAL_HOLD | historical only |
| hunt_r28/c10/2 | Biên giới Boss | deep | hon_nguyen_lan_thu R28 [1:38,2:37,3:25] SOURCE_MAP_ONLY | hon_don_co_thu R28 [6:11,7:45,8:44] LOGICAL_HOLD | historical only |
| hunt_r29/c01/1 | Rìa an toàn | edge | vo_tuong_yeu_long R29 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r29/c01/2 | Rìa an toàn | edge | vo_tuong_yeu_long R29 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r29/c02/1 | Lối tuần tra | edge | vo_tuong_yeu_long R29 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r29/c02/2 | Lối tuần tra | edge | vo_tuong_yeu_long R29 [3:45,4:44,5:11] SOURCE_MAP_ONLY | — | no |
| hunt_r29/c03/1 | Vùng kiếm ăn | core | vo_tuong_yeu_long R29 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r29/c03/2 | Vùng kiếm ăn | core | vo_tuong_yeu_long R29 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r29/c04/1 | Bãi nguyên liệu | core | vo_tuong_yeu_long R29 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r29/c04/2 | Bãi nguyên liệu | core | vo_tuong_yeu_long R29 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r29/c05/1 | Hốc xương / tinh chất | core | vo_tuong_yeu_long R29 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r29/c05/2 | Hốc xương / tinh chất | core | vo_tuong_yeu_long R29 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r29/c06/1 | Điểm thu thập | core | vo_tuong_yeu_long R29 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r29/c06/2 | Điểm thu thập | core | vo_tuong_yeu_long R29 [3:25,4:50,5:25] SOURCE_MAP_ONLY | — | no |
| hunt_r29/c07/1 | Vùng phục kích | deep | vo_tuong_yeu_long R29 [3:11,4:45,5:44] SOURCE_MAP_ONLY | — | no |
| hunt_r29/c07/2 | Vùng phục kích | deep | vo_tuong_yeu_long R29 [3:11,4:45,5:44] SOURCE_MAP_ONLY | — | no |
| hunt_r29/c08/1 | Lãnh địa tinh anh | deep | vo_tuong_yeu_long R29 [3:11,4:45,5:44] SOURCE_MAP_ONLY | hon_nguyen_ma_than R29 [5:11,6:45,7:44] LOGICAL_HOLD | no |
| hunt_r29/c08/2 | Lãnh địa tinh anh | deep | vo_tuong_yeu_long R29 [3:11,4:45,5:44] SOURCE_MAP_ONLY | hon_don_yeu_thanh R29 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r29/c09/1 | Di tích biến dị | deep | vo_tuong_yeu_long R29 [3:11,4:45,5:44] SOURCE_MAP_ONLY | hon_don_yeu_thanh R29 [7:11,8:45,9:44] LOGICAL_HOLD | no |
| hunt_r29/c09/2 | Di tích biến dị | deep | vo_tuong_yeu_long R29 [3:11,4:45,5:44] SOURCE_MAP_ONLY | hon_nguyen_ma_than R29 [5:11,6:45,7:44] LOGICAL_HOLD | no |
| hunt_r29/c10/1 | Biên giới Boss | deep | vo_tuong_yeu_long R29 [3:11,4:45,5:44] SOURCE_MAP_ONLY | hon_nguyen_ma_than R29 [5:11,6:45,7:44] LOGICAL_HOLD | historical only |
| hunt_r29/c10/2 | Biên giới Boss | deep | vo_tuong_yeu_long R29 [3:11,4:45,5:44] SOURCE_MAP_ONLY | hon_don_yeu_thanh R29 [7:11,8:45,9:44] LOGICAL_HOLD | historical only |
| hunt_r30/c01/1 | Rìa an toàn | edge | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | — | no |
| hunt_r30/c01/2 | Rìa an toàn | edge | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | — | no |
| hunt_r30/c02/1 | Lối tuần tra | edge | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | — | no |
| hunt_r30/c02/2 | Lối tuần tra | edge | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | — | no |
| hunt_r30/c03/1 | Vùng kiếm ăn | core | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | — | no |
| hunt_r30/c03/2 | Vùng kiếm ăn | core | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | — | no |
| hunt_r30/c04/1 | Bãi nguyên liệu | core | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | — | no |
| hunt_r30/c04/2 | Bãi nguyên liệu | core | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | — | no |
| hunt_r30/c05/1 | Hốc xương / tinh chất | core | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | — | no |
| hunt_r30/c05/2 | Hốc xương / tinh chất | core | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | — | no |
| hunt_r30/c06/1 | Điểm thu thập | core | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | — | no |
| hunt_r30/c06/2 | Điểm thu thập | core | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | — | no |
| hunt_r30/c07/1 | Vùng phục kích | deep | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | — | no |
| hunt_r30/c07/2 | Vùng phục kích | deep | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | — | no |
| hunt_r30/c08/1 | Lãnh địa tinh anh | deep | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | hon_nguyen_ma_than R29.6 CROSS_HOLD | no |
| hunt_r30/c08/2 | Lãnh địa tinh anh | deep | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | hon_don_yeu_thanh R29.8 CROSS_HOLD | no |
| hunt_r30/c09/1 | Di tích biến dị | deep | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | hon_don_yeu_thanh R29.8 CROSS_HOLD | no |
| hunt_r30/c09/2 | Di tích biến dị | deep | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | hon_nguyen_ma_than R29.6 CROSS_HOLD | no |
| hunt_r30/c10/1 | Biên giới Boss | deep | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | hon_nguyen_ma_than R29.6 CROSS_HOLD | historical only |
| hunt_r30/c10/2 | Biên giới Boss | deep | vo_tuong_yeu_long R29.4 FIXED_FALLBACK | hon_don_yeu_thanh R29.8 CROSS_HOLD | historical only |

## 7. Decision gate and remaining work (all OPEN)
MIV-D01 B integer new-life primary + integer UI, raw audit retained (A UI only, C new curve separate); D02 B five weighted profiles/micro tradeoffs (A fixed, C broad affixes later); D03 B bounded location-weighted floor bands, actual source/Save proof required (A fixed anchor, C cross-realm only explicit future design); D04 B curated 85/15 where mapped, fixed where disallowed (A native only, C unrestricted reject); D05 B deterministic independent per-generation RNG / no reward changes. **MIV02 extends candidate coverage, not owner numeric vote.** New location-zone bias OPEN. Separate identity/role, integer display, actual source route and level, affinity consumer/telegraph, seed/replay, lifecycle and balance gates. 
Blockers: 22 no direct ordinary/legacy routes; cross-band candidates, 600 logical not physical, actual continuous R1 slot/floor unextracted, R30 fallback held, old AoE cap, typed resistance consumers, incomplete local leader signatures and school kits, no full skill/party/time/gear/loot/Save/AI/native evidence. Reconcile real builds under CF02, then 25 local leader &9 named boss deep variant reviews (separate from 60), source availability and actual combat/economic sensitivity. No runtime permission, no asset/CI/Save edits. E03=A roster not expanded; Q order intact. 
