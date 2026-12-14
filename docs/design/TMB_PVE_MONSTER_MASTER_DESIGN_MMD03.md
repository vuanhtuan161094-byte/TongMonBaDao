# MMD03 — TOTAL TIÊN GIỚI / R11–R20
14/12/2026 ICT · **OWNER_AUTHORIZED_RESEARCH / OPEN CANDIDATES / IMPLEMENTATION_NOT_GRANTED**.
Owner selected B MMD03 and requested diverse individual stats/affinities and review of old information. Read pin `63d43e723a00f89a0ca371b4eb3eed2c5e114cac`; [MMD01](TMB_PVE_MONSTER_MASTER_DESIGN.md), [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md), [MIV01 individual variation & audit](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV01.md), [CF02](TMB_COMBAT_FOUNDATION_DESIGN_CF02.md), [PVE-X](TMB_PVE_X_MONSTER_BOSS_REFOUNDATION.md). 16 exact species R11–20 (11 normal,5 elite), cumulative41/60 deep first-pass candidates. 19 remaining Thần giới; R30 normal uses R29 fallback. 7 local leader variants source only, 3 named boss source only. No new identity/attribute/level source activation, code/data/Save/CI/asset, rewards/economy/EXP/gear+25/population changes. All effective LOCKs and E03=A, ONE GAME; no merge main/Codex Cloud. 
- docs/design/D16_MONSTER_ANCHOR_COMBAT_CANDIDATE.json 917114e1b31a162b157feb249e3e5c1c4465fbe2
- docs/design/D16_MONSTER_WORLD_CAMPS_CANDIDATE.json 22b66b1f577d9424eaf0271404a2f859810b7e11
- godot/src/simulation/combat/hunting_map_v2.gd 8207e7a970f815c322415cc6e08e50bb54439e8d
- godot/src/simulation/combat/monster_catalogue_v2.gd 63ae94b258b8f152a96a60c6d276121d7574a2b9
- godot/data/combat/r24_local_leaders.json 95a2752ef71e4da4f1ff03d4bc1a587e525cafec
- docs/design/TMB_PVE10_POWER_BALANCE_EVIDENCE.json b5f690fad725e2eafe3413fdd299b69e223862c4
- docs/design/TMB_PVE_MONSTER_MASTER_DESIGN.md 1c20d07225865692b25936486fb3de8bc4fc2a8e
- docs/design/TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md 006e0bb1fbaf28d437acdf4cf6c2d5b52541d6b2
- docs/design/TMB_PVE_X_MONSTER_BOSS_REFOUNDATION.md ce246d1cc6e0b925082e20325a8ba7ae1fb91c99
- docs/design/TMB_COMBAT_FOUNDATION_DESIGN_CF02.md e010eaacfb289d51102816b963df67d983bef23e
- docs/design/TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md 975cf19352f34a6ca21bf5bbc4054b5176072547

## 1. Myth and provenance
S1 [Palace Museum — Huyền Vũ motif brick](https://www.dpm.org.cn/collection/sculpture/233922.html): turtle entwined with snake, northern guardian, associated with water. A local bloodline/manifestation not full divine original. 
S2 [Sơn Hải Kinh Trung Sơn Kinh](https://zh.wikisource.org/zh-hans/%E4%B8%AD%E5%B1%B1%E7%B6%93): Phu Chư white deer with four horns, flood omen. Băng Phách Lộc motif only, no ancient ice stats.
S3 Tây Du Ký hồi27, bone demon motif as MMD02; game original form, exact identity not asserted; no new claim of ancient stat data.
S4 [Sơn Hải Kinh Nam Sơn Kinh](https://www.chinese-classics.org/read/mythology/ancient/shan-hai-jing/shan-hai-jing-001), [text with Phượng Hoàng](https://zh.wikisource.org/zh-hans/%E5%8D%97%E5%B1%B1%E7%B6%93): Bạch Viên at Đường Đình; Phượng Hoàng at Đan Huyệt, multicolored markings and virtue/auspiciousness. Hắc Giác Yêu Viên and Cửu Thiên Phượng Hoàng local adaptations, not literal originals or automatic malicious beasts.
S5 [Hải Nội Bắc Kinh](https://zh.wikisource.org/zh-hans/%E5%B1%B1%E6%B5%B7%E7%B6%93/%E6%B5%B7%E5%85%A7%E5%8C%97%E7%B6%93) winged tiger Cùng Kỳ; [Tây Sơn Kinh](https://zh.wikisource.org/zh-hans/%E5%B1%B1%E6%B5%B7%E7%B6%93/%E8%A5%BF%E5%B1%B1%E7%B6%93) ox with hedgehog-like hair. Choose winged tiger as explicit variant; no conflating versions.
S6 Nam Sơn Kinh aquatic creature motif diversity, not exact Bích Lân Yêu Cơ identity.
S7 [Thuyết Văn Giải Tự annotated, giao entry](https://ctext.org/wiki.pl?chapter=307246&if=gb&remap=gb): dragon kind, commentary serpent-like/four legs; Băng Phách Giao fantasy variation, not true dragon or automatic Lôi.
All other specific names ORIGINAL (not pretending ancient names). Bloodline lore, no new progression power system or mythology = stats. Sources separate motif from fantasy. 

## 2. Revised comprehensive standard
MIV01 supersedes proposed presentation model only, not native or old votes. HP/ATK/DEF table shown rounded integer; raw exact source preserved in pinned JSON, D1–5 no second tier/curve. 13 secondary raw;10 elemental resist,12 specific bonus pp all immunity false, p=clamp(p0+effect_hit−generic−typed,0,1) once, no additional duration penalty. Fixed source realm/floor retained; proposed floor tables same realm per species, native / curated alternate 85/15 only after separate approval, roll once per stable new life, 5 role profiles+micro grade, no boss random. Source of variation, source vs new profile, rank and skill exact ref never change. MIV01 review details, audit, roll/seed/rounding, no implementation.
CF02 k2 DEF and base five-element matchup, extension neutral; source damage element matters; all new skills open. Basic interval max(.25,T0/(1+AS)), occupancy; cast prep authored/(1+cast_speed), CD authored/(1+CDR), starts normally on release; interrupt cancels unreleased packets, no universal new cancel schedule before review. Release actual LOS/path/shape, all eligible in AoE, no global cap3; projectile true single. On positive loss contact status, self/ally valid buff deterministic; DR remaining multiplicative, shield distinct. Same category strongest (no arbitrary stacking); DoT total budget, ticks snapshot, no recursive proc; heal only actual missingHP from real loss, no overkill/shield/child proc. Once/life trait latch, no refresh on retreat/heal/reload; HOLD if new Save data required. No new nav/flight/day/weather/recruit/tame systems. AI local legal targets only, no hidden cooldown clairvoyance, no extra population. 

## 3. Per-location source vs proposed floor bands
| Map | Direct ordinary source level | Separate leader/named boss exact source | Candidate elite roster | Proposed eligible local floor weights |
|---|---|---|---|---|
| Tiên Linh Sơn hunt_r11 | U Minh Miêu R11.1 (Lv101) | Lôi Ngục Tiên Tướng R11.6 (Lv106) | Huyền Vũ Trấn Hải R11.8 (Lv108) | U Minh Miêu 1:60%, 2:30%, 3:10%; Huyền Vũ Trấn Hải 7:25%, 8:50%, 9:25% |
| Địa Tiên Cổ Điện hunt_r12 | Liệt Hỏa Sư R12.4 (Lv114) | hunt_r12/c10/leader/bang_phach_loc R12.7 (Lv117) | Băng Phách Lộc R12.7 (Lv117) | Liệt Hỏa Sư 3:25%, 4:50%, 5:25%; Băng Phách Lộc 6:25%, 7:50%, 8:25% |
| Thiên Vũ Đài hunt_r13 | Hắc Vũ Yêu Tướng R13.9 (Lv129) | hunt_r13/c10/leader/hac_vu_yeu_tuong R13.9 (Lv129) | Băng Phách Lộc R12.7 (Lv117) CROSS-BAND HOLD | Hắc Vũ Yêu Tướng 8:25%, 9:50%, 10:25% |
| Huyền Băng Thiên Hồ hunt_r14 | Bạch Cốt Yêu Nhân R14.2 (Lv132) | hunt_r14/c10/leader/bach_cot_yeu_nhan R14.2 (Lv132) | — | Bạch Cốt Yêu Nhân 1:25%, 2:50%, 3:25% |
| Tiên Tủy Hải hunt_r15 | Hắc Giác Yêu Viên R15.6 (Lv146); Quỷ Hỏa Pháp Sư R15.1 (Lv141) | Hàn Nguyệt Ảo Hậu R15.7 (Lv147) | Hắc Phong Cùng Kỳ R16.8 (Lv158) CROSS-BAND HOLD | Hắc Giác Yêu Viên 5:25%, 6:50%, 7:25%; Quỷ Hỏa Pháp Sư 1:60%, 2:30%, 3:10% |
| Kim Tiên Cấm Địa hunt_r16 | Địa Ngục Ma Soái R16.3 (Lv153) | hunt_r16/c10/leader/hac_phong_cung_ky R16.8 (Lv158) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | Địa Ngục Ma Soái 2:25%, 3:50%, 4:25%; Hắc Phong Cùng Kỳ 7:25%, 8:50%, 9:25% |
| Thái Ất Lôi Trì hunt_r17 | Băng Phách Giao R17.4 (Lv164) | hunt_r17/c10/leader/bich_lan_yeu_co R17.8 (Lv168) | Bích Lân Yêu Cơ R17.8 (Lv168); Âm Hà Quỷ Tướng R17.7 (Lv167) | Băng Phách Giao 3:25%, 4:50%, 5:25%; Bích Lân Yêu Cơ 7:25%, 8:50%, 9:25%; Âm Hà Quỷ Tướng 6:25%, 7:50%, 8:25% |
| Đại La Cốt Hải hunt_r18 | Huyền Uyên Ma Quân R18.9 (Lv179) | hunt_r18/c10/leader/huyen_uyen_ma_quan R18.9 (Lv179) | Bích Lân Yêu Cơ R17.8 (Lv168) CROSS-BAND HOLD; Âm Hà Quỷ Tướng R17.7 (Lv167) CROSS-BAND HOLD | Huyền Uyên Ma Quân 8:25%, 9:50%, 10:25% |
| Vạn Tiên Chiến Trường hunt_r19 | Bất Tử Huyết Ma R19.2 (Lv182) | hunt_r19/c10/leader/bat_tu_huyet_ma R19.2 (Lv182) | — | Bất Tử Huyết Ma 1:25%, 2:50%, 3:25% |
| Tiên Đế Di Cung hunt_r20 | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | U Minh Cổ Tiên R20.10 (Lv200) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) CROSS-BAND HOLD | Cửu Thiên Phượng Hoàng 6:25%, 7:50%, 8:25% |

Current R24 finite direct source 11 normals; five elite anchors HOLD direct. Huyền Vũ and Âm Hà no local leader, other three elite have separate leader. R20 candidate Vạn Kiếm Cơ Vệ R21 cross-band HOLD, no authorization. Each new floor distribution only candidate for corresponding species/habitat within its own realm; explicit source route/floor review later. Named/leader fixed. D1–5 independent. Actual camps not physically verified; no fake approval. 

## 4. 16 individual dossiers (new values OPEN)

### U Minh Miêu — `u_minh_mieu`
**Identity:** 幽冥貓 · normal/yeu_thu/yeu_thu · native Âm · R11.1 (Lv101). Source role guardian; fantasy bloodline only.
**Lore/source:** ORIGINAL: miêu yêu/linh miêu tu luyện Âm, không gán exact tên vào Sơn Hải Kinh. Dáng mèo rình/nhảy được dùng làm motif, không đồng nhất cửu mệnh.
**Morphology:** Mèo xám đen, mắt lam, đuôi linh khí, dài1.25 cao.75 radius.36 ô.
**Ecology:** Khe đá và rừng thưa Tiên Linh Sơn; rình mồi một mình, canh đường về hang, thức đêm chỉ lore.
**Current direct location:** Tiên Linh Sơn hunt_r11 R11.1 (Lv101).
**Separate source leader:** none.
**Logical candidate camp keys:** hunt_r11/c01/1; hunt_r11/c01/2; hunt_r11/c02/1; hunt_r11/c02/2; hunt_r11/c03/1; hunt_r11/c03/2; hunt_r11/c04/1; hunt_r11/c04/2; hunt_r11/c05/1; hunt_r11/c05/2; hunt_r11/c06/1; hunt_r11/c06/2; hunt_r11/c07/1; hunt_r11/c07/2; hunt_r11/c08/1; hunt_r11/c08/2; hunt_r11/c09/1; hunt_r11/c09/2; hunt_r11/c10/1; hunt_r11/c10/2. No physical activation. 
**Proposed local floor weights (own realm only):** 1:60%, 2:30%, 3:10%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** native Âm85%; Phong ảnh (Phong) 15%. Basic physical giữ nguyên; U Miêu Hoán Ảnh đổi packet từ Âm sang Phong, vệt gió đen, mark không đổi. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Tiên Linh Sơn | R11.1 (Lv101) | 40851 / 2147 / 5151 | 45753 / 2275 / 5408 | 51472 / 2404 / 5666 | 58008 / 2533 / 5975 | 65361 / 2683 / 6284 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 1.4 | 1.4 | 1.26 |
| attack_speed | -0.07 | -0.07 | -0.04 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.045 | 0.045 | 0.05 |
| crit_damage | 1.7 | 1.7 | 1.7 |
| crit_resistance | 0.02 | 0.02 | 0.05 |
| defense_penetration | 0 | 0 | 0.01 |
| effect_hit | 0 | 0 | 0.04 |
| effect_resistance | 0.03 | 0.03 | 0.06 |
| damage_reduction | 0.04 | 0.04 | 0.04 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 0% |
| Mộc (wood) | 0% | 0% | 5% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 0% | 0% | 0% |
| Thổ (earth) | 0% | 0% | 7% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 10% |
| Băng (ice) | 0% | 0% | 8% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 15% | 15% | 27% |

**Typed bonuses NEW pp (all immune false):** stun 10; root 8; slow 18; freeze 10; silence 5; poison 12; burn 0; knockback 10; taunt 8; mark 5; defense_down 0; attack_down 0. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 5.5/11/3/0/0/0; Giữ địa bàn, lách bên tối đa2 ô khi đường hợp lệ; HP≤18% rút một lần/life, không iframe. Guardian source có HP/DEF cao, ATK thấp: ưu tiên phòng thủ/rình, không biến thành sát thủ hệ số cao.
**Basic exact ref** `tmb.monster.skill.u_minh_mieu.basic`: reach 1.7 ô, interval base 2.2s → proposed effective 2.291667s, windup 0.32s recovery 0.4s ratio 1 physical; one contact.
**Signature exact ref** `tmb.monster.skill.u_minh_mieu.signature`: U Miêu Hoán Ảnh, đơn tầm4.5, lách bên2 ô trên đường hợp lệ, coefficient 1.4 ATK, windup base 0.85s, CD base 10s, recovery 0.45s. Âm, mark riêng+10%/3s p75%; one contact, không iframe/clone.
**Trait:** Thường không phase. Lách chỉ xảy ra khi chọn đường hợp lệ; không tạo 9 mạng hoặc reset HP.
**Counter/art:** Chặn đường chạy, đón đòn sau lách, Âm neutral; vệt chân/tàn ảnh mỏng, thân thật luôn đọc được. (art requirement only).
**Reward source:** Tiên Linh Sơn: linh_thu_cot_ngoc ×1 15%; tmb.monster.material.r11.bone ×1 35%; finite settlement/commission/earned gear existing only. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Huyền Vũ Trấn Hải — `huyen_vu_tran_hai`
**Identity:** 玄武鎮海 · elite/linh_thu/than_thu · native Thủy · R11.8 (Lv108). Source role fighter; fantasy bloodline only.
**Lore/source:** MOTIF S1: Huyền Vũ trong Tứ Thần là hình tượng rùa-rắn, phương Bắc, Thủy. Đây là linh thú huyết mạch/biến thể chứ không chính thần nguyên bản; không lẫn Toàn Quy cổ thư.
**Morphology:** Rùa mai lớn cùng thân rắn cuộn, dài2.2 cao1.3 radius.68, một actor/HP; rắn không nhận lượt riêng.
**Ecology:** Hồ đá Tiên Linh Sơn, vùng thủy linh sâu; trung lập giữ lãnh địa, không hung ác mặc định. Không tạo water physics.
**Current direct location:** HOLD direct ordinary/elite.
**Separate source leader:** none.
**Logical candidate camp keys:** hunt_r11/c08/1; hunt_r11/c08/2; hunt_r11/c09/1; hunt_r11/c09/2; hunt_r11/c10/1; hunt_r11/c10/2. No physical activation. 
**Proposed local floor weights (own realm only):** 7:25%, 8:50%, 9:25%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** native Thủy85%; Thạch giáp (Thổ) 15%. Trấn Triều đổi packet Thủy→Thổ và VFX sóng đá; shield giữ nguyên; rùa-rắn vẫn là một actor. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R11.8 (Lv108) | 55676 / 4887 / 4229 | 62357 / 5180 / 4440 | 70152 / 5473 / 4652 | 79060 / 5766 / 4906 | 89082 / 6108 / 5159 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | HOLD | 1.16 | 0.76 |
| attack_speed | HOLD | 0.07 | -0.09 |
| cast_speed | HOLD | 0 | -0.04 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.075 | 0.055 |
| crit_damage | HOLD | 1.5 | 1.55 |
| crit_resistance | HOLD | 0.08 | 0.1 |
| defense_penetration | HOLD | 0 | 0 |
| effect_hit | HOLD | 0 | 0.07 |
| effect_resistance | HOLD | 0.12 | 0.13 |
| damage_reduction | HOLD | 0 | 0.06 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0.04 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | HOLD | 0% | 8% |
| Mộc (wood) | HOLD | 0% | 0% |
| Thủy (water) | HOLD | 22% | 36% |
| Hỏa (fire) | HOLD | 0% | 5% |
| Thổ (earth) | HOLD | 0% | 13% |
| Lôi (lightning) | HOLD | 0% | 0% |
| Phong (wind) | HOLD | 0% | 0% |
| Băng (ice) | HOLD | 0% | 12% |
| Dương (yang) | HOLD | 0% | 8% |
| Âm (nether) | HOLD | 0% | 0% |

**Typed bonuses NEW pp (all immune false):** stun 22; root 18; slow 22; freeze 15; silence 10; poison 20; burn 8; knockback 38; taunt 15; mark 8; defense_down 0; attack_down 10. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 5/11/2.4/0/0/0; Giữ chính diện, chọn cụm địch gần bờ, quay hướng trước cast; không rút HP thấp.
**Basic exact ref** `tmb.monster.skill.huyen_vu_tran_hai.basic`: reach 2.25 ô, interval base 2.5s → proposed effective 2.747253s, windup 0.55s recovery 0.55s ratio 1 physical; one contact.
**Signature exact ref** `tmb.monster.skill.huyen_vu_tran_hai.signature`: Huyền Vũ Trấn Triều, quạt150° R4, hướng khóa, coefficient 1.55 ATK, windup base 1.4s, CD base 11s, recovery 0.55s. Thủy, đẩy1.2 ô p85%; dừng trước vật cản, all eligible; thân rắn không nhân packet.
**Trait:** 60% HP một lần/life: quy giáp che chắn bản thân, báo1.2s, shield18% Hmax/4s, cùng bucket khiên max còn lại; không auto regen, không phản damage. Không gắn leader riêng chưa có.
**Counter/art:** Thổ khắc Thủy, Mộc chỉ nếu biến thể Thổ được duyệt; đánh sườn, chờ khiên; nước triều mặt đất, mai khép rõ. (art requirement only).
**Reward source:** No direct loot authority, no activation. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Liệt Hỏa Sư — `liet_hoa_su`
**Identity:** 烈火獅 · normal/yeu_thu/yeu_thu · native Hỏa · R12.4 (Lv114). Source role assassin; fantasy bloodline only.
**Lore/source:** ORIGINAL: sư thú hỏa linh. Không đồng nhất Toan Nghê/Nghê thần; tông lửa là thiết kế.
**Morphology:** Sư tử bờm lửa, thân dài1.9 cao1.12 radius.55; mắt và nanh rõ.
**Ecology:** Tàn điện Địa Tiên Cổ Điện, bãi nắng và đá khô; hoạt động theo lãnh địa, đơn độc.
**Current direct location:** Địa Tiên Cổ Điện hunt_r12 R12.4 (Lv114).
**Separate source leader:** none.
**Logical candidate camp keys:** hunt_r12/c01/1; hunt_r12/c01/2; hunt_r12/c02/1; hunt_r12/c02/2; hunt_r12/c03/1; hunt_r12/c03/2; hunt_r12/c04/1; hunt_r12/c04/2; hunt_r12/c05/1; hunt_r12/c05/2; hunt_r12/c06/1; hunt_r12/c06/2; hunt_r12/c07/1; hunt_r12/c07/2; hunt_r12/c08/1; hunt_r12/c08/2; hunt_r12/c09/1; hunt_r12/c09/2; hunt_r12/c10/1; hunt_r12/c10/2. No physical activation. 
**Proposed local floor weights (own realm only):** 3:25%, 4:50%, 5:25%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** 100% native Hỏa; no alternate.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Địa Tiên Cổ Điện | R12.4 (Lv114) | 28037 / 7612 / 2767 | 31402 / 8068 / 2905 | 35327 / 8525 / 3044 | 39813 / 8982 / 3210 | 44860 / 9515 / 3376 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 0.8 | 0.8 | 1.12 |
| attack_speed | 0 | 0 | 0.04 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.06 | 0.06 | 0.08 |
| crit_damage | 1.5 | 1.5 | 1.65 |
| crit_resistance | 0.02 | 0.02 | 0.02 |
| defense_penetration | 0.04 | 0.04 | 0.04 |
| effect_hit | 0 | 0 | 0.045 |
| effect_resistance | 0.03 | 0.03 | 0.035 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 0% |
| Mộc (wood) | 0% | 0% | 5% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 15% | 15% | 32% |
| Thổ (earth) | 0% | 0% | 5% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 10% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 0% | 0% | 5% |
| Âm (nether) | 0% | 0% | 0% |

**Typed bonuses NEW pp (all immune false):** stun 8; root 5; slow 15; freeze 0; silence 5; poison 5; burn 20; knockback 8; taunt 5; mark 0; defense_down 0; attack_down 0. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 6.2/13/3.5/0/0/0; Chọn hướng quạt đông mục tiêu, áp sát; HP≤15% rút nếu đường hợp lệ. ATK cao/HP thấp trong nguồn, giữ vai trò offensive.
**Basic exact ref** `tmb.monster.skill.liet_hoa_su.basic`: reach 2 ô, interval base 1.9s → proposed effective 1.826923s, windup 0.36s recovery 0.42s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.liet_hoa_su.signature`: Liệt Hỏa Sư Hống, quạt90° R4.5, coefficient 1.55 ATK, windup base 1.1s, CD base 10s, recovery 0.45s. Hỏa, burn tổng .50 ATK/4s p80%, 4×.125, no crit/proc child; one hit/gen.
**Trait:** Thường không phase/triệu hồi. Hỏa giữ cố định do tên và skill.
**Counter/art:** Thủy khắc Hỏa; né quạt, bảo hộ hậu tuyến. Bờm mở trước gầm, ember nằm trong vùng, không che nhân vật. (art requirement only).
**Reward source:** Địa Tiên Cổ Điện: tmb.monster.material.r12.essence ×1 10%; tmb.monster.material.r12.bone ×1 35%; finite settlement/commission/earned gear existing only. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Băng Phách Lộc — `bang_phach_loc`
**Identity:** 冰魄鹿 · elite/yeu_thu/yeu_thu · native Băng · R12.7 (Lv117). Source role pack_leader; fantasy bloodline only.
**Lore/source:** MOTIF S2: Phu Chư trong Trung Sơn Kinh có hình hươu trắng bốn sừng và điềm nước lớn; chỉ mượn linh lộc/sinh cảnh thủy, không khẳng định Băng Phách Lộc là Phu Chư hay có phép băng cổ thư.
**Morphology:** Hươu trắng xanh, hai sừng phân nhánh như tinh thể, dài1.55 cao1.32 radius.42.
**Ecology:** Vách ẩm, thềm đá lạnh Địa Tiên Cổ Điện; sống cặp/nhóm nhỏ nếu có đồng loại thật, ăn linh thảo; candidate R13 cross-band không tự mở.
**Current direct location:** HOLD direct ordinary/elite.
**Separate source leader:** hunt_r12/c10/leader/bang_phach_loc R12.7 (Lv117).
**Logical candidate camp keys:** hunt_r12/c08/1; hunt_r12/c08/2; hunt_r12/c09/1; hunt_r12/c09/2; hunt_r12/c10/1; hunt_r12/c10/2; hunt_r13/c08/1 CROSS HOLD; hunt_r13/c08/2 CROSS HOLD; hunt_r13/c09/1 CROSS HOLD; hunt_r13/c09/2 CROSS HOLD; hunt_r13/c10/1 CROSS HOLD; hunt_r13/c10/2 CROSS HOLD. No physical activation. 
**Proposed local floor weights (own realm only):** 6:25%, 7:50%, 8:25%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** native Băng85%; Thủy linh (Thủy) 15%. Affinity Băng→Thủy, basic physical và kỹ năng hồi không đổi; màu sương→thủy quang, không biến heal thành damage. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R12.7 (Lv117) | 77550 / 7408 / 5210 | 86856 / 7852 / 5471 | 97713 / 8297 / 5731 | 110121 / 8741 / 6044 | 124080 / 9260 / 6357 |
| SOURCE leader hunt_r12/c10/leader/bang_phach_loc | R12.7 (Lv117) | 201055 / 7744 / 5684 | 225182 / 8209 / 5968 | 253330 / 8674 / 6252 | 285499 / 9138 / 6593 | 321689 / 9680 / 6934 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | HOLD | 0.92 | 1.1 |
| attack_speed | HOLD | 0.07 | 0.03 |
| cast_speed | HOLD | 0 | 0.12 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.075 | 0.045 |
| crit_damage | HOLD | 1.6 | 1.6 |
| crit_resistance | HOLD | 0.08 | 0.07 |
| defense_penetration | HOLD | 0 | 0 |
| effect_hit | HOLD | 0 | 0.06 |
| effect_resistance | HOLD | 0.12 | 0.12 |
| damage_reduction | HOLD | 0 | 0 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | HOLD | 0% | 0% |
| Mộc (wood) | HOLD | 0% | 10% |
| Thủy (water) | HOLD | 0% | 15% |
| Hỏa (fire) | HOLD | 0% | 0% |
| Thổ (earth) | HOLD | 0% | 0% |
| Lôi (lightning) | HOLD | 0% | 0% |
| Phong (wind) | HOLD | 0% | 8% |
| Băng (ice) | HOLD | 22% | 33% |
| Dương (yang) | HOLD | 0% | 0% |
| Âm (nether) | HOLD | 0% | 0% |

**Typed bonuses NEW pp (all immune false):** stun 8; root 15; slow 30; freeze 38; silence 12; poison 8; burn 0; knockback 6; taunt 8; mark 0; defense_down 0; attack_down 0. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 5.8/12/3.2/1/5/20; Giữ3–4 ô khỏi địch, ưu tiên đồng minh thực mất HP; nếu không ally có missingHP bỏ cast heal, dùng basic. Không tự heal bằng signature.
**Basic exact ref** `tmb.monster.skill.bang_phach_loc.basic`: reach 1.8 ô, interval base 2.1s → proposed effective 2.038835s, windup 0.37s recovery 0.4s ratio 1 physical; one contact.
**Signature exact ref** `tmb.monster.skill.bang_phach_loc.signature`: Băng Phách Linh Quang, vòng R4 quanh mình, ally có thật, coefficient 0 ATK, windup base 1.1s, CD base 14s, recovery 0.5s. Heal 6% HPmax mỗi đồng loại hợp lệ, trừ bản thân, tổng heal budget 18% HPmax của caster; nếu tổng nhu cầu vượt cap chia tỉ lệ theo missingHP; p100% legal, không revive/overheal. Không cap3 mục tiêu.
**Trait:** 50% HP một lần/life: pulse tương tự heal4% HPmax ally, tổng budget12% Hmax caster, báo1.2s, không ally thì tiêu latch không heal. Leader R12 khác, không stack trait.
**Counter/art:** Ngắt trước heal, tách ally hoặc tập trung hạ lộc. Băng neutral; sừng phát sáng, vệt hồi nối tới ally thật. (art requirement only).
**Reward source:** No direct loot authority, no activation. Separate leader hunt_r12/c10/leader/bang_phach_loc, blueprint source probability 6%, current phase 45% attack_speed 12%/6s, signature authored field. No ordinary trait/leader stacking; not new drop. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Hắc Vũ Yêu Tướng — `hac_vu_yeu_tuong`
**Identity:** 黑羽妖將 · normal/yeu_thu/yeu_nhan · native Âm · R13.9 (Lv129). Source role berserker; fantasy bloodline only.
**Lore/source:** ORIGINAL: yêu nhân hóa hình cánh đen; không đồng nhất Kim Ô/Đại Bằng hay nhân vật thần thoại.
**Morphology:** Yêu tướng hình người, cánh lông đen, cao1.65 sải2.3 radius.46; di chuyển nav đất, cánh chỉ visual.
**Ecology:** Thiên Vũ Đài, trấn lối cao/đài cổ; tuần tra, hiếu chiến khi bị xâm nhập.
**Current direct location:** Thiên Vũ Đài hunt_r13 R13.9 (Lv129).
**Separate source leader:** hunt_r13/c10/leader/hac_vu_yeu_tuong R13.9 (Lv129).
**Logical candidate camp keys:** hunt_r13/c01/1; hunt_r13/c01/2; hunt_r13/c02/1; hunt_r13/c02/2; hunt_r13/c03/1; hunt_r13/c03/2; hunt_r13/c04/1; hunt_r13/c04/2; hunt_r13/c05/1; hunt_r13/c05/2; hunt_r13/c06/1; hunt_r13/c06/2; hunt_r13/c07/1; hunt_r13/c07/2; hunt_r13/c08/1; hunt_r13/c08/2; hunt_r13/c09/1; hunt_r13/c09/2; hunt_r13/c10/1; hunt_r13/c10/2. No physical activation. 
**Proposed local floor weights (own realm only):** 8:25%, 9:50%, 10:25%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** native Âm85%; Phong vũ (Phong) 15%. Trùng Kích đổi packet Âm→Phong, cùng hình học/stun, VFX lông và gió. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Thiên Vũ Đài | R13.9 (Lv129) | 95263 / 11959 / 8076 | 106695 / 12677 / 8480 | 120032 / 13394 / 8883 | 135274 / 14112 / 9368 | 152421 / 14949 / 9852 |
| SOURCE leader hunt_r13/c10/leader/hac_vu_yeu_tuong | R13.9 (Lv129) | 333421 / 13753 / 9691 | 373432 / 14578 / 10176 | 420111 / 15403 / 10660 | 473458 / 16228 / 11242 | 533474 / 17191 / 11823 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 1.28 | 1.28 | 1.22 |
| attack_speed | -0.14 | -0.14 | -0.06 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.03 | 0.03 | 0.06 |
| crit_damage | 1.6 | 1.6 | 1.65 |
| crit_resistance | 0.02 | 0.02 | 0.03 |
| defense_penetration | 0 | 0 | 0.04 |
| effect_hit | 0 | 0 | 0.05 |
| effect_resistance | 0.03 | 0.03 | 0.045 |
| damage_reduction | 0 | 0 | 0.01 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 0% |
| Mộc (wood) | 0% | 0% | 0% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 0% | 0% | 0% |
| Thổ (earth) | 0% | 0% | 0% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 18% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 15% | 15% | 26% |

**Typed bonuses NEW pp (all immune false):** stun 10; root 8; slow 18; freeze 5; silence 5; poison 10; burn 0; knockback 10; taunt 5; mark 0; defense_down 0; attack_down 0. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 6.5/13/3.5/0/0/0; Chọn dải nhiều địch, chỉ lao khi điểm cuối hợp lệ; khóa hướng, không bay xuyên tường, không bỏ chạy theo HP.
**Basic exact ref** `tmb.monster.skill.hac_vu_yeu_tuong.basic`: reach 2.1 ô, interval base 2.05s → proposed effective 2.180851s, windup 0.4s recovery 0.45s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.hac_vu_yeu_tuong.signature`: Hắc Vũ Trùng Kích, dải6×1.3, khóa hướng, coefficient 1.65 ATK, windup base 1.1s, CD base 10s, recovery 0.5s. Âm, stun .4s p80%, one contact/gen, không teleport.
**Trait:** Thường không phase; leader R13 riêng.
**Counter/art:** Né dải/ngắt trước lao; không đuổi theo cánh xuyên vật cản. Lông vũ đen dọc đường lao, chân tiếp đất rõ. (art requirement only).
**Reward source:** Thiên Vũ Đài: tmb.monster.material.r13.essence ×1 15%; tmb.monster.material.r13.bone ×1 35%; finite settlement/commission/earned gear existing only. Separate leader hunt_r13/c10/leader/hac_vu_yeu_tuong, blueprint source probability 6%, current phase 45% attack_speed 12%/6s, signature control field only. No ordinary trait/leader stacking; not new drop. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Bạch Cốt Yêu Nhân — `bach_cot_yeu_nhan`
**Identity:** 白骨妖人 · normal/yeu_thu/yeu_nhan · native Thổ · R14.2 (Lv132). Source role assassin; fantasy bloodline only.
**Lore/source:** MOTIF S3: Tây Du Ký hồi 27 dùng hình tượng thi ma/di cốt hóa yêu. Không đồng nhất Bạch Cốt Phu Nhân; nguồn race yêu nhân giữ nguyên.
**Morphology:** Yêu nhân giáp xương, thân gầy cao1.55 radius.39; bàn tay lưỡi cốt, di chuyển thật.
**Ecology:** Huyền Băng Thiên Hồ, tàn cốt và bãi đá, tránh cụm đông; không có sinh thêm xác chết.
**Current direct location:** Huyền Băng Thiên Hồ hunt_r14 R14.2 (Lv132).
**Separate source leader:** hunt_r14/c10/leader/bach_cot_yeu_nhan R14.2 (Lv132).
**Logical candidate camp keys:** hunt_r14/c01/1; hunt_r14/c01/2; hunt_r14/c02/1; hunt_r14/c02/2; hunt_r14/c03/1; hunt_r14/c03/2; hunt_r14/c04/1; hunt_r14/c04/2; hunt_r14/c05/1; hunt_r14/c05/2; hunt_r14/c06/1; hunt_r14/c06/2; hunt_r14/c07/1; hunt_r14/c07/2; hunt_r14/c08/1; hunt_r14/c08/2; hunt_r14/c09/1; hunt_r14/c09/2; hunt_r14/c10/1; hunt_r14/c10/2. No physical activation. 
**Proposed local floor weights (own realm only):** 1:25%, 2:50%, 3:25%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** native Thổ85%; Âm cốt (Âm) 15%. Tập Sát packet Thổ→Âm, shred giữ nguyên; cốt khí đen lam, basic physical. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Huyền Băng Thiên Hồ | R14.2 (Lv132) | 71950 / 19533 / 7100 | 80584 / 20705 / 7455 | 90656 / 21877 / 7810 | 102168 / 23049 / 8236 | 115119 / 24416 / 8662 |
| SOURCE leader hunt_r14/c10/leader/bach_cot_yeu_nhan | R14.2 (Lv132) | 251823 / 22463 / 8520 | 282042 / 23811 / 8946 | 317298 / 25159 / 9372 | 357589 / 26506 / 9884 | 402918 / 28079 / 10395 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 1.4 | 1.4 | 1.28 |
| attack_speed | -0.07 | -0.07 | 0.05 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.045 | 0.045 | 0.075 |
| crit_damage | 1.7 | 1.7 | 1.7 |
| crit_resistance | 0.02 | 0.02 | 0.03 |
| defense_penetration | 0.04 | 0.04 | 0.05 |
| effect_hit | 0 | 0 | 0.06 |
| effect_resistance | 0.03 | 0.03 | 0.045 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 8% |
| Mộc (wood) | 0% | 0% | 0% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 0% | 0% | 0% |
| Thổ (earth) | 15% | 15% | 22% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 5% |
| Băng (ice) | 0% | 0% | 10% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 0% | 0% | 15% |

**Typed bonuses NEW pp (all immune false):** stun 8; root 10; slow 12; freeze 10; silence 8; poison 22; burn 0; knockback 12; taunt 5; mark 0; defense_down 5; attack_down 0. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 6/11/3/0/0/0; Ưu tiên caster vừa cast công khai trong tầm5; fallback địch cô lập/gần nhất, lách tối đa2.5 ô hợp lệ, HP≤15% rút một lần/life.
**Basic exact ref** `tmb.monster.skill.bach_cot_yeu_nhan.basic`: reach 1.9 ô, interval base 2.05s → proposed effective 1.952381s, windup 0.33s recovery 0.4s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.bach_cot_yeu_nhan.signature`: Bạch Cốt Tập Sát, đơn tầm5, lướt tối đa2.5 ô, coefficient 1.55 ATK, windup base 0.9s, CD base 11s, recovery 0.5s. Thổ, shared shred10%/3s p75%; không nhân damage bằng đòn đánh dấu riêng.
**Trait:** Thường không phase; leader R14 riêng. Không tái sinh.
**Counter/art:** Mộc khắc Thổ; bảo hộ caster, chặn đường lách, quầng cốt trắng vàng trước chém. (art requirement only).
**Reward source:** Huyền Băng Thiên Hồ: tmb.monster.material.r14.essence ×1 15%; tmb.monster.material.r14.bone ×1 35%; finite settlement/commission/earned gear existing only. Separate leader hunt_r14/c10/leader/bach_cot_yeu_nhan, blueprint source probability 6%, current phase 45% attack_speed 12%/6s, signature authored field. No ordinary trait/leader stacking; not new drop. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Hắc Giác Yêu Viên — `hac_giac_yeu_vien`
**Identity:** 黑角妖猿 · normal/yeu_thu/yeu_thu · native Âm · R15.6 (Lv146). Source role guardian; fantasy bloodline only.
**Lore/source:** MOTIF S4: Nam Sơn Kinh kể nhiều Bạch Viên tại Đường Đình Sơn. Hắc Giác Yêu Viên là biến thể vượn đen có sừng do game sáng tạo, không đồng nhất Bạch Viên.
**Morphology:** Vượn vai to, sừng đen ngắn, hai tay dài, cao1.85 radius.61.
**Ecology:** Vách đá Tiên Tủy Hải, bảo vệ điểm nghỉ, tự vệ khi bị xâm nhập, không leo vượt nav.
**Current direct location:** Tiên Tủy Hải hunt_r15 R15.6 (Lv146).
**Separate source leader:** none.
**Logical candidate camp keys:** hunt_r15/c01/1; hunt_r15/c02/2; hunt_r15/c03/1; hunt_r15/c04/1; hunt_r15/c04/2; hunt_r15/c06/2; hunt_r15/c07/1; hunt_r15/c08/2; hunt_r15/c09/1; hunt_r15/c10/2. No physical activation. 
**Proposed local floor weights (own realm only):** 5:25%, 6:50%, 7:25%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** native Âm85%; Nham giác (Thổ) 15%. Affinity Âm→Thổ, basic physical, guard không damage, màu Thổ; không tự thêm skill. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Tiên Tủy Hải | R15.6 (Lv146) | 351013 / 18445 / 44258 | 393134 / 19551 / 46471 | 442276 / 20658 / 48684 | 498438 / 21765 / 51339 | 561620 / 23056 / 53995 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 1.28 | 1.28 | 0.98 |
| attack_speed | -0.07 | -0.07 | -0.08 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.045 | 0.045 | 0.045 |
| crit_damage | 1.6 | 1.6 | 1.6 |
| crit_resistance | 0.02 | 0.02 | 0.07 |
| defense_penetration | 0 | 0 | 0 |
| effect_hit | 0 | 0 | 0.03 |
| effect_resistance | 0.03 | 0.03 | 0.07 |
| damage_reduction | 0.04 | 0.04 | 0.05 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0.02 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 7% |
| Mộc (wood) | 0% | 0% | 0% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 0% | 0% | 0% |
| Thổ (earth) | 0% | 0% | 15% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 0% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 15% | 15% | 26% |

**Typed bonuses NEW pp (all immune false):** stun 18; root 12; slow 12; freeze 8; silence 8; poison 15; burn 0; knockback 30; taunt 10; mark 5; defense_down 0; attack_down 8. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 5.2/11/2.5/0/0/0; Cố thủ trước đòn nặng forecast≥15% Hmax/3s hoặc loss≥12%/1s, giữ chính diện; không rút theo HP.
**Basic exact ref** `tmb.monster.skill.hac_giac_yeu_vien.basic`: reach 2.3 ô, interval base 2.25s → proposed effective 2.445652s, windup 0.52s recovery 0.5s ratio 1 physical; one contact.
**Signature exact ref** `tmb.monster.skill.hac_giac_yeu_vien.signature`: Hắc Giác Bất Động, self, coefficient 0 ATK, windup base 1s, CD base 12s, recovery 0.5s. DR25%/3s p100% legal; không shield/immune/reflect. DR 5%×remaining guard →28.75% combined.
**Trait:** Thường không phase. Không triệu hồi khỉ con.
**Counter/art:** Dồn burst sau guard, shred không bỏ DR; sừng cắm thế, vòng khí đen nặng, không biến thành tượng bất tử. (art requirement only).
**Reward source:** Tiên Tủy Hải: tmb.monster.material.r15.bone ×1 35%; finite settlement/commission/earned gear existing only. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Quỷ Hỏa Pháp Sư — `quy_hoa_phap_su`
**Identity:** 鬼火法師 · normal/quy_toc/quy_toc · native Hỏa · R15.1 (Lv141). Source role caster; fantasy bloodline only.
**Lore/source:** ORIGINAL: quỷ hỏa/thi pháp trong truyện chí quái và tu tiên; không gán một nhân vật hoặc loài cổ thư cụ thể.
**Morphology:** Pháp sư xương/lửa, cao1.45 radius.36, pháp trượng quỷ hỏa; lõi đỏ cam, không biến thành bất tử.
**Ecology:** Tiên Tủy Hải hốc đá tàn trận; hút linh khí qua pháp khí, giữ tầm; không sinh vật triệu hồi.
**Current direct location:** Tiên Tủy Hải hunt_r15 R15.1 (Lv141).
**Separate source leader:** none.
**Logical candidate camp keys:** hunt_r15/c01/2; hunt_r15/c02/1; hunt_r15/c03/2; hunt_r15/c05/1; hunt_r15/c05/2; hunt_r15/c06/1; hunt_r15/c07/2; hunt_r15/c08/1; hunt_r15/c09/2; hunt_r15/c10/1. No physical activation. 
**Proposed local floor weights (own realm only):** 1:60%, 2:30%, 3:10%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** 100% native Hỏa; no alternate.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Tiên Tủy Hải | R15.1 (Lv141) | 131436 / 32510 / 11374 | 147208 / 34460 / 11943 | 165609 / 36411 / 12512 | 186639 / 38361 / 13194 | 210297 / 40637 / 13877 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 1.4 | 1.4 | 1.1 |
| attack_speed | -0.07 | -0.07 | -0.06 |
| cast_speed | 0 | 0 | 0.12 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.045 | 0.045 | 0.045 |
| crit_damage | 1.7 | 1.7 | 1.7 |
| crit_resistance | 0.02 | 0.02 | 0.03 |
| defense_penetration | 0 | 0 | 0.02 |
| effect_hit | 0 | 0 | 0.09 |
| effect_resistance | 0.03 | 0.03 | 0.055 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0.02 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 0% |
| Mộc (wood) | 0% | 0% | 0% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 15% | 15% | 30% |
| Thổ (earth) | 0% | 0% | 0% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 0% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 0% | 0% | 15% |

**Typed bonuses NEW pp (all immune false):** stun 8; root 12; slow 10; freeze 0; silence 14; poison 20; burn 20; knockback 8; taunt 5; mark 0; defense_down 0; attack_down 0. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 6.5/12/3/0/0/0; Kite4–5 ô, ưu tiên mục tiêu HP cao hợp lệ (heal theo loss thật); cận<2 ô lùi1.5 ô nếu an toàn.
**Basic exact ref** `tmb.monster.skill.quy_hoa_phap_su.basic`: reach 4.5 ô, interval base 2.15s → proposed effective 2.287234s, windup 0.46s recovery 0.42s ratio 0.9 fire; one contact.
**Signature exact ref** `tmb.monster.skill.quy_hoa_phap_su.signature`: Quỷ Hỏa Thực Mạch, đơn projectile tầm6 speed8.5 ô/s, coefficient 1.35 ATK, windup base 1.1s, CD base 12s, recovery 0.5s. Hỏa, hồi25% HP loss thực của packet, ≤missingHP, không từ shield/overkill/DoT; không heal miss.
**Trait:** Thường không phase. Hỏa giữ do signature; không đổi thành Âm chỉ vì race quỷ.
**Counter/art:** Thủy khắc Hỏa, ngắt/áp sát; đầu đạn lửa ma rõ, luồng hồi có điểm đầu/cuối. (art requirement only).
**Reward source:** Tiên Tủy Hải: tmb.monster.material.r15.essence ×1 35%; finite settlement/commission/earned gear existing only. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Địa Ngục Ma Soái — `dia_nguc_ma_soai`
**Identity:** 地獄魔帥 · normal/ma_toc/ma_toc · native Âm · R16.3 (Lv153). Source role assassin; fantasy bloodline only.
**Lore/source:** ORIGINAL: ma tướng địa ngục trong fantasy; không khẳng định thần thoại có chức danh hay tên chính xác này.
**Morphology:** Ma tướng giáp đen, đại binh khí, cao1.8 radius.52, dáng đột kích.
**Ecology:** Kim Tiên Cấm Địa tàn quân doanh; tuần tra một mình, không gọi lính hoặc gây sát thương ngoài bãi.
**Current direct location:** Kim Tiên Cấm Địa hunt_r16 R16.3 (Lv153).
**Separate source leader:** none.
**Logical candidate camp keys:** hunt_r16/c01/1; hunt_r16/c01/2; hunt_r16/c02/1; hunt_r16/c02/2; hunt_r16/c03/1; hunt_r16/c03/2; hunt_r16/c04/1; hunt_r16/c04/2; hunt_r16/c05/1; hunt_r16/c05/2; hunt_r16/c06/1; hunt_r16/c06/2; hunt_r16/c07/1; hunt_r16/c07/2; hunt_r16/c08/1; hunt_r16/c08/2; hunt_r16/c09/1; hunt_r16/c09/2; hunt_r16/c10/1; hunt_r16/c10/2. No physical activation. 
**Proposed local floor weights (own realm only):** 2:25%, 3:50%, 4:25%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** native Âm85%; Hỏa ngục (Hỏa) 15%. Phá Trận Âm→Hỏa, cùng shred/geometry; VFX tro lửa, basic physical. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Kim Tiên Cấm Địa | R16.3 (Lv153) | 201759 / 54774 / 19910 | 225970 / 58061 / 20906 | 254217 / 61347 / 21901 | 286498 / 64634 / 23096 | 322815 / 68468 / 24291 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 0.8 | 0.8 | 1.02 |
| attack_speed | 0 | 0 | 0.05 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.06 | 0.06 | 0.07 |
| crit_damage | 1.5 | 1.5 | 1.6 |
| crit_resistance | 0.02 | 0.02 | 0.035 |
| defense_penetration | 0.04 | 0.04 | 0.06 |
| effect_hit | 0 | 0 | 0.07 |
| effect_resistance | 0.03 | 0.03 | 0.045 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 5% |
| Mộc (wood) | 0% | 0% | 0% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 0% | 0% | 8% |
| Thổ (earth) | 0% | 0% | 5% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 0% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 15% | 15% | 28% |

**Typed bonuses NEW pp (all immune false):** stun 12; root 8; slow 12; freeze 5; silence 8; poison 10; burn 5; knockback 14; taunt 8; mark 5; defense_down 0; attack_down 0. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 6/12/3/0/0/0; Ưu tiên kẻ chắn đường, chọn dải đông địch hợp lệ, khóa điểm lao; không rút theo HP. HP thấp/ATK cao nguồn, giữ offensive.
**Basic exact ref** `tmb.monster.skill.dia_nguc_ma_soai.basic`: reach 2.2 ô, interval base 1.85s → proposed effective 1.761905s, windup 0.42s recovery 0.4s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.dia_nguc_ma_soai.signature`: Ma Soái Phá Trận, dải5×1.6, đường hợp lệ, coefficient 1.7 ATK, windup base 1.15s, CD base 11s, recovery 0.55s. Âm, shared shred12%/3s p80%; one/gen, no wall-pass/iframe.
**Trait:** Thường không phase. Không triệu quân hoặc buff đội vô hạn.
**Counter/art:** Dời khỏi dải, giữ đường rút, Âm neutral; vũ khí bốc ma khí, dải rõ. (art requirement only).
**Reward source:** Kim Tiên Cấm Địa: tmb.monster.material.r16.essence ×1 15%; tmb.monster.material.r16.bone ×1 35%; finite settlement/commission/earned gear existing only. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Hắc Phong Cùng Kỳ — `hac_phong_cung_ky`
**Identity:** 黑風窮奇 · elite/yeu_thu/di_thu · native Phong · R16.8 (Lv158). Source role berserker; fantasy bloodline only.
**Lore/source:** MOTIF S5: Hải Nội Bắc Kinh Cùng Kỳ như hổ có cánh; Tây Sơn Kinh bản khác như bò lông nhím. Chọn bản hổ có cánh cho biến thể Hắc Phong, không trộn hai bản làm nguyên văn. Hệ Phong sáng tạo.
**Morphology:** Hổ đen có cánh, sừng trang trí nhỏ không phải bắt buộc cổ thư, dài2.25 cao1.4 radius.65; sải2.9, nav đất.
**Ecology:** Kim Tiên Cấm Địa khe gió; hung thú phục kích lãnh địa, không mặc định cánh vượt đường; candidate R15 cross-band HOLD.
**Current direct location:** HOLD direct ordinary/elite.
**Separate source leader:** hunt_r16/c10/leader/hac_phong_cung_ky R16.8 (Lv158).
**Logical candidate camp keys:** hunt_r15/c08/1 CROSS HOLD; hunt_r15/c08/2 CROSS HOLD; hunt_r15/c09/1 CROSS HOLD; hunt_r15/c09/2 CROSS HOLD; hunt_r15/c10/1 CROSS HOLD; hunt_r15/c10/2 CROSS HOLD; hunt_r16/c08/1; hunt_r16/c08/2; hunt_r16/c09/1; hunt_r16/c09/2; hunt_r16/c10/1; hunt_r16/c10/2. No physical activation. 
**Proposed local floor weights (own realm only):** 7:25%, 8:50%, 9:25%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** native Phong85%; U phong (Âm) 15%. Cuồng Tập/trait đổi packet Phong→Âm, giữ gió đen visual, geometry/p/knockback giữ. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R16.8 (Lv158) | 560884 / 65022 / 42128 | 628191 / 68923 / 44235 | 706714 / 72824 / 46341 | 796456 / 76726 / 48869 | 897415 / 81277 / 51397 |
| SOURCE leader hunt_r16/c10/leader/hac_phong_cung_ky | R16.8 (Lv158) | 1454145 / 67977 / 45958 | 1628642 / 72056 / 48256 | 1832222 / 76135 / 50554 | 2064886 / 80213 / 53311 | 2326632 / 84972 / 56069 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | HOLD | 0.92 | 1.28 |
| attack_speed | HOLD | 0 | 0.08 |
| cast_speed | HOLD | 0 | 0 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.06 | 0.085 |
| crit_damage | HOLD | 1.6 | 1.7 |
| crit_resistance | HOLD | 0.08 | 0.06 |
| defense_penetration | HOLD | 0 | 0.05 |
| effect_hit | HOLD | 0 | 0.07 |
| effect_resistance | HOLD | 0.12 | 0.09 |
| damage_reduction | HOLD | 0 | 0 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | HOLD | 0% | 0% |
| Mộc (wood) | HOLD | 0% | 0% |
| Thủy (water) | HOLD | 0% | 0% |
| Hỏa (fire) | HOLD | 0% | 0% |
| Thổ (earth) | HOLD | 0% | 0% |
| Lôi (lightning) | HOLD | 0% | 0% |
| Phong (wind) | HOLD | 22% | 35% |
| Băng (ice) | HOLD | 0% | 0% |
| Dương (yang) | HOLD | 0% | 0% |
| Âm (nether) | HOLD | 0% | 14% |

**Typed bonuses NEW pp (all immune false):** stun 10; root 8; slow 24; freeze 5; silence 5; poison 12; burn 0; knockback 10; taunt 8; mark 0; defense_down 0; attack_down 0. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 7/14/4/0/0/0; Chọn dải dài có lối thật, khóa điểm hạ cánh. Không rút theo HP; không đọc vị tương lai.
**Basic exact ref** `tmb.monster.skill.hac_phong_cung_ky.basic`: reach 2.1 ô, interval base 1.95s → proposed effective 1.805556s, windup 0.38s recovery 0.45s ratio 1.1 physical; one contact.
**Signature exact ref** `tmb.monster.skill.hac_phong_cung_ky.signature`: Hắc Phong Cuồng Tập, dải6×1.8, dive theo nav, coefficient 1.75 ATK, windup base 1.2s, CD base 10s, recovery 0.55s. Phong, knockback1.2 ô p80%; one contact/gen, no wall collision damage.
**Trait:** 50% HP một lần/life: báo1.35s lao dải6×1.8, 1.4 ATK Phong, đẩy1 ô p80%, recovery .65s, không rearm/không chuỗi 2 lao tức thì; leader R16 riêng.
**Counter/art:** Né hành lang trước hạ cánh; Phong trung tính, đứng ngoài dải. Cánh xòe rồi đen gió xoáy, vị trí thật luôn rõ. (art requirement only).
**Reward source:** No direct loot authority, no activation. Separate leader hunt_r16/c10/leader/hac_phong_cung_ky, blueprint source probability 6%, current phase 45% attack_speed 12%/6s, signature control field only. No ordinary trait/leader stacking; not new drop. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Bích Lân Yêu Cơ — `bich_lan_yeu_co`
**Identity:** 碧鱗妖姬 · elite/yeu_thu/yeu_nhan · native Kim · R17.8 (Lv168). Source role fighter; fantasy bloodline only.
**Lore/source:** MOTIF S6: Sơn Hải Kinh đa dạng thủy quái; game yêu nhân vảy ngọc hóa hình, không định danh thần nữ hay loài cổ thư. Giữ hệ Kim nguồn.
**Morphology:** Yêu cơ vảy xanh, giáp tay kim, cao1.45 radius.38, đuôi ngắn biểu diễn, không sinh phân thân.
**Ecology:** Thái Ất Lôi Trì bờ đá có khoáng kim, giữ khoảng cách, candidate R18 cross-band HOLD.
**Current direct location:** HOLD direct ordinary/elite.
**Separate source leader:** hunt_r17/c10/leader/bich_lan_yeu_co R17.8 (Lv168).
**Logical candidate camp keys:** hunt_r17/c08/2; hunt_r17/c09/1; hunt_r17/c10/2; hunt_r18/c08/2 CROSS HOLD; hunt_r18/c09/1 CROSS HOLD; hunt_r18/c10/2 CROSS HOLD. No physical activation. 
**Proposed local floor weights (own realm only):** 7:25%, 8:50%, 9:25%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** native Kim85%; Thủy lân (Thủy) 15%. Kim Tỏa/trait và basic Kim đổi packet Thủy, đổi tên hiển thị Thủy Tỏa (cùng ref), silence giữ nguyên; tạo visual xích nước. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R17.8 (Lv168) | 1123500 / 98608 / 85338 | 1258320 / 104525 / 89605 | 1415610 / 110441 / 93872 | 1595370 / 116358 / 98992 | 1797600 / 123260 / 104112 |
| SOURCE leader hunt_r17/c10/leader/bich_lan_yeu_co | R17.8 (Lv168) | 2912778 / 103091 / 93096 | 3262311 / 109276 / 97751 | 3670100 / 115461 / 102406 | 4136144 / 121647 / 107991 | 4660444 / 128863 / 113577 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | HOLD | 0.92 | 1.08 |
| attack_speed | HOLD | 0.07 | 0.03 |
| cast_speed | HOLD | 0 | 0.1 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.075 | 0.065 |
| crit_damage | HOLD | 1.6 | 1.6 |
| crit_resistance | HOLD | 0.08 | 0.06 |
| defense_penetration | HOLD | 0 | 0.04 |
| effect_hit | HOLD | 0 | 0.12 |
| effect_resistance | HOLD | 0.12 | 0.11 |
| damage_reduction | HOLD | 0 | 0 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | HOLD | 22% | 32% |
| Mộc (wood) | HOLD | 0% | 0% |
| Thủy (water) | HOLD | 0% | 12% |
| Hỏa (fire) | HOLD | 0% | 0% |
| Thổ (earth) | HOLD | 0% | 0% |
| Lôi (lightning) | HOLD | 0% | 5% |
| Phong (wind) | HOLD | 0% | 5% |
| Băng (ice) | HOLD | 0% | 0% |
| Dương (yang) | HOLD | 0% | 0% |
| Âm (nether) | HOLD | 0% | 0% |

**Typed bonuses NEW pp (all immune false):** stun 10; root 10; slow 15; freeze 8; silence 20; poison 12; burn 0; knockback 8; taunt 12; mark 5; defense_down 0; attack_down 0. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 7/13/3/0/0/0; Chọn hỗ trợ/tầm xa đang lộ hành vi cast; fallback địch xa trong tầm, giữ5 ô; HP≤15% rút một lần/life có đường.
**Basic exact ref** `tmb.monster.skill.bich_lan_yeu_co.basic`: reach 4.5 ô, interval base 2.2s → proposed effective 2.135922s, windup 0.44s recovery 0.42s ratio 0.9 metal; one contact.
**Signature exact ref** `tmb.monster.skill.bich_lan_yeu_co.signature`: Bích Lân Kim Tỏa, đơn projectile tầm7 speed9 ô/s, coefficient 1.4 ATK, windup base 1.2s, CD base 12s, recovery 0.5s. Kim, silence1.1s p80%; chặn cast mới, không tự ngắt cast đã commit, không khóa basic.
**Trait:** 55% HP một lần/life: báo1.3s, đơn tầm7 1.15 ATK Kim, silence1.25s p80%, recovery .5; không nối vô hạn cùng target; leader R17 riêng.
**Counter/art:** Hỏa khắc Kim, dùng cover nếu nav/LOS hỗ trợ, ngắt trước release. Vảy kim ngọc kết thành xích, cấm phép rõ. (art requirement only).
**Reward source:** No direct loot authority, no activation. Separate leader hunt_r17/c10/leader/bich_lan_yeu_co, blueprint source probability 6%, current phase 45% attack_speed 12%/6s, signature control field only. No ordinary trait/leader stacking; not new drop. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Âm Hà Quỷ Tướng — `am_ha_quy_tuong`
**Identity:** 陰河鬼將 · elite/quy_toc/quy_toc · native Thủy · R17.7 (Lv167). Source role assassin; fantasy bloodline only.
**Lore/source:** ORIGINAL: quỷ tướng âm hà trong fantasy, không đồng nhất thần sông hoặc nhân vật cổ thư. Giữ Thủy nguồn dù tên Âm.
**Morphology:** Quỷ tướng nửa thân vệt sông, binh khí lạnh, cao1.55 radius.43; chân/đường thật, không wall-pass.
**Ecology:** Thái Ất Lôi Trì ven dòng âm thủy, candidate R18 giữ level gốc; đi một mình.
**Current direct location:** HOLD direct ordinary/elite.
**Separate source leader:** none.
**Logical candidate camp keys:** hunt_r17/c08/1; hunt_r17/c09/2; hunt_r17/c10/1; hunt_r18/c08/1 CROSS HOLD; hunt_r18/c09/2 CROSS HOLD; hunt_r18/c10/1 CROSS HOLD. No physical activation. 
**Proposed local floor weights (own realm only):** 6:25%, 7:50%, 8:25%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** native Thủy85%; U hà (Âm) 15%. Đoạt Ảnh/trait đổi Thủy→Âm, slow giữ nguyên; nước đen visual, basic physical. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R17.7 (Lv167) | 505825 / 111893 / 40673 | 566524 / 118606 / 42707 | 637339 / 125320 / 44740 | 718271 / 132034 / 47181 | 809319 / 139866 / 49621 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | HOLD | 0.92 | 1.15 |
| attack_speed | HOLD | 0.07 | 0.05 |
| cast_speed | HOLD | 0 | 0.04 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.075 | 0.075 |
| crit_damage | HOLD | 1.6 | 1.65 |
| crit_resistance | HOLD | 0.08 | 0.05 |
| defense_penetration | HOLD | 0.04 | 0.04 |
| effect_hit | HOLD | 0 | 0.08 |
| effect_resistance | HOLD | 0.12 | 0.1 |
| damage_reduction | HOLD | 0 | 0 |
| lifesteal | HOLD | 0 | 0.025 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | HOLD | 0% | 0% |
| Mộc (wood) | HOLD | 0% | 0% |
| Thủy (water) | HOLD | 22% | 31% |
| Hỏa (fire) | HOLD | 0% | 8% |
| Thổ (earth) | HOLD | 0% | 0% |
| Lôi (lightning) | HOLD | 0% | 0% |
| Phong (wind) | HOLD | 0% | 0% |
| Băng (ice) | HOLD | 0% | 12% |
| Dương (yang) | HOLD | 0% | 0% |
| Âm (nether) | HOLD | 0% | 18% |

**Typed bonuses NEW pp (all immune false):** stun 8; root 12; slow 18; freeze 15; silence 8; poison 20; burn 5; knockback 10; taunt 5; mark 5; defense_down 0; attack_down 0. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 6/12/3/0/0/0; Chọn địch cô lập trong R2.5 không ally; fallback gần nhất, lướt đường thật; HP≤15% rút một lần/life.
**Basic exact ref** `tmb.monster.skill.am_ha_quy_tuong.basic`: reach 1.9 ô, interval base 2s → proposed effective 1.904762s, windup 0.35s recovery 0.42s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.am_ha_quy_tuong.signature`: Âm Hà Đoạt Ảnh, đơn tầm6, lướt3.5 ô, coefficient 1.65 ATK, windup base 1.05s, CD base 11s, recovery 0.5s. Thủy, slow30%/3s p80%; khóa đích và contact, no iframe.
**Trait:** 45% HP một lần/life: báo1.15s, lướt tối đa2.5 ô đường hợp lệ, 1.2 ATK Thủy, slow35%/2.5s p80%, recovery .5s, no stack. Không direct/leader nguồn.
**Counter/art:** Thổ khắc Thủy, giữ đội gần, root nếu legal; vệt sông âm khí, thân không biến mất. (art requirement only).
**Reward source:** No direct loot authority, no activation. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Băng Phách Giao — `bang_phach_giao`
**Identity:** 冰魄蛟 · normal/yeu_thu/thuy_yeu · native Băng · R17.4 (Lv164). Source role berserker; fantasy bloodline only.
**Lore/source:** MOTIF S7: Thuyết Văn Giải Tự chú giải Giao thuộc họ rồng; truyền thống có mô tả thân rắn, bốn chân; không đồng nhất long trưởng thành. Thuộc tính Băng và uy lực do game thiết kế.
**Morphology:** Giao thân dài2.8 cao đầu1.3 radius.61; bốn chân, vây băng, không tạo thêm đầu hoặc bay xuyên tường.
**Ecology:** Thái Ất Lôi Trì thủy vực lạnh, giữ bờ hồ/hốc đá; không tạo lôi damage vì map có Lôi.
**Current direct location:** Thái Ất Lôi Trì hunt_r17 R17.4 (Lv164).
**Separate source leader:** none.
**Logical candidate camp keys:** hunt_r17/c01/1; hunt_r17/c01/2; hunt_r17/c02/1; hunt_r17/c02/2; hunt_r17/c03/1; hunt_r17/c03/2; hunt_r17/c04/1; hunt_r17/c04/2; hunt_r17/c05/1; hunt_r17/c05/2; hunt_r17/c06/1; hunt_r17/c06/2; hunt_r17/c07/1; hunt_r17/c07/2; hunt_r17/c08/1; hunt_r17/c08/2; hunt_r17/c09/1; hunt_r17/c09/2; hunt_r17/c10/1; hunt_r17/c10/2. No physical activation. 
**Proposed local floor weights (own realm only):** 3:25%, 4:50%, 5:25%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** native Băng85%; Hàn thủy (Thủy) 15%. Thổ Tức đổi Băng→Thủy, slow giữ, màu hơi lạnh thành dòng nước; không tự đổi thành Lôi. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Thái Ất Lôi Trì | R17.4 (Lv164) | 654198 / 76462 / 47122 | 732701 / 81049 / 49478 | 824289 / 85637 / 51834 | 928960 / 90225 / 54662 | 1046716 / 95577 / 57489 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 1.4 | 1.4 | 1.2 |
| attack_speed | -0.14 | -0.14 | -0.08 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.03 | 0.03 | 0.045 |
| crit_damage | 1.7 | 1.7 | 1.7 |
| crit_resistance | 0.02 | 0.02 | 0.04 |
| defense_penetration | 0 | 0 | 0.03 |
| effect_hit | 0 | 0 | 0.075 |
| effect_resistance | 0.03 | 0.03 | 0.06 |
| damage_reduction | 0 | 0 | 0.02 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 0% |
| Mộc (wood) | 0% | 0% | 0% |
| Thủy (water) | 0% | 0% | 16% |
| Hỏa (fire) | 0% | 0% | 0% |
| Thổ (earth) | 0% | 0% | 5% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 8% |
| Băng (ice) | 15% | 15% | 35% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 0% | 0% | 0% |

**Typed bonuses NEW pp (all immune false):** stun 15; root 12; slow 32; freeze 38; silence 8; poison 10; burn 0; knockback 20; taunt 8; mark 0; defense_down 0; attack_down 5. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 6.2/13/3/0/0/0; Chọn cụm địch trước mặt, giữ hướng thổ tức, không tự rút theo HP. Range rõ, không breath tracking.
**Basic exact ref** `tmb.monster.skill.bang_phach_giao.basic`: reach 2.3 ô, interval base 2.05s → proposed effective 2.228261s, windup 0.45s recovery 0.45s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.bang_phach_giao.signature`: Băng Giao Thổ Tức, quạt75° R6, khóa hướng, coefficient 1.55 ATK, windup base 1.3s, CD base 12s, recovery 0.6s. Băng, slow40%/2.5s p85%; all eligible, không tự freeze.
**Trait:** Thường không phase. Không có lôi kiếp/revive tự động.
**Counter/art:** Băng neutral; tránh hướng thở, áp sát sườn sau recovery. Hơi băng hình quạt, đầu rồng là source visual. (art requirement only).
**Reward source:** Thái Ất Lôi Trì: tmb.monster.material.r17.essence ×1 15%; tmb.monster.material.r17.bone ×1 35%; finite settlement/commission/earned gear existing only. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Huyền Uyên Ma Quân — `huyen_uyen_ma_quan`
**Identity:** 玄淵魔君 · normal/ma_toc/ma_toc · native Âm · R18.9 (Lv179). Source role fighter; fantasy bloodline only.
**Lore/source:** ORIGINAL: ma quân tu tiên, không định danh thần thoại. Danh hiệu Ma Quân không tự biến species normal thành Boss.
**Morphology:** Ma quân pháp giáp, cao1.75 radius.48; pháp ấn quanh tay, một actor.
**Ecology:** Đại La Cốt Hải hố sâu/đài đá, lãnh địa chiến đấu; không gọi ma quân con.
**Current direct location:** Đại La Cốt Hải hunt_r18 R18.9 (Lv179).
**Separate source leader:** hunt_r18/c10/leader/huyen_uyen_ma_quan R18.9 (Lv179).
**Logical candidate camp keys:** hunt_r18/c01/1; hunt_r18/c01/2; hunt_r18/c02/1; hunt_r18/c02/2; hunt_r18/c03/1; hunt_r18/c03/2; hunt_r18/c04/1; hunt_r18/c04/2; hunt_r18/c05/1; hunt_r18/c05/2; hunt_r18/c06/1; hunt_r18/c06/2; hunt_r18/c07/1; hunt_r18/c07/2; hunt_r18/c08/1; hunt_r18/c08/2; hunt_r18/c09/1; hunt_r18/c09/2; hunt_r18/c10/1; hunt_r18/c10/2. No physical activation. 
**Proposed local floor weights (own realm only):** 8:25%, 9:50%, 10:25%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** native Âm85%; Trọng uyên (Thổ) 15%. Trọng Kích Âm→Thổ, knockback giữ, VFX hắc thạch. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Đại La Cốt Hải | R18.9 (Lv179) | 1414362 / 152350 / 131847 | 1584085 / 161491 / 138440 | 1782096 / 170632 / 145032 | 2008393 / 179773 / 152943 | 2262979 / 190437 / 160854 |
| SOURCE leader hunt_r18/c10/leader/huyen_uyen_ma_quan | R18.9 (Lv179) | 4950266 / 175202 / 158217 | 5544297 / 185714 / 166128 | 6237335 / 196227 / 174038 | 7029377 / 206739 / 183531 | 7920425 / 219003 / 193024 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 1.04 | 1.04 | 1.06 |
| attack_speed | 0.14 | 0.14 | 0.1 |
| cast_speed | 0 | 0 | 0.06 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.09 | 0.09 | 0.08 |
| crit_damage | 1.7 | 1.7 | 1.7 |
| crit_resistance | 0.02 | 0.02 | 0.04 |
| defense_penetration | 0 | 0 | 0.04 |
| effect_hit | 0 | 0 | 0.08 |
| effect_resistance | 0.03 | 0.03 | 0.06 |
| damage_reduction | 0 | 0 | 0.025 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 5% |
| Mộc (wood) | 0% | 0% | 0% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 0% | 0% | 0% |
| Thổ (earth) | 0% | 0% | 10% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 0% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 15% | 15% | 28% |

**Typed bonuses NEW pp (all immune false):** stun 15; root 12; slow 15; freeze 8; silence 12; poison 18; burn 0; knockback 20; taunt 10; mark 5; defense_down 0; attack_down 8. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 6/12/3.2/0/0/0; Chọn tâm đông cận chiến trong tầm5; không tự dodge ngoài path, không rút theo HP.
**Basic exact ref** `tmb.monster.skill.huyen_uyen_ma_quan.basic`: reach 2.2 ô, interval base 1.9s → proposed effective 1.727273s, windup 0.43s recovery 0.45s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.huyen_uyen_ma_quan.signature`: Huyền Uyên Trọng Kích, vòng R2.7 tâm tầm5, coefficient 1.55 ATK, windup base 1.25s, CD base 12s, recovery 0.5s. Âm, knockback .8 ô p75%; khóa tâm, all eligible, no wall damage.
**Trait:** Thường không phase; leader R18 riêng.
**Counter/art:** Tản, rời vòng khi tụ lực, Âm neutral. Ấn đen co rồi đập xuống, không che vùng. (art requirement only).
**Reward source:** Đại La Cốt Hải: dai_la_kim_cot ×1 15%; tmb.monster.material.r18.bone ×1 35%; finite settlement/commission/earned gear existing only. Separate leader hunt_r18/c10/leader/huyen_uyen_ma_quan, blueprint source probability 6%, current phase 45% attack_speed 12%/6s, signature control field only. No ordinary trait/leader stacking; not new drop. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Bất Tử Huyết Ma — `bat_tu_huyet_ma`
**Identity:** 不死血魔 · normal/ma_toc/ma_toc · native Âm · R19.2 (Lv182). Source role poison_dot; fantasy bloodline only.
**Lore/source:** ORIGINAL: huyết ma và danh xưng bất tử là lore, không phải quyền hồi sinh vô hạn. Giữ phân biệt Bất Diệt Huyết Ma Tôn named Boss.
**Morphology:** Ma thân huyết văn, lõi đỏ đen, cao1.7 radius.48, không biến mất giữa hit.
**Ecology:** Vạn Tiên Chiến Trường, tàn khí chiến trận, truy tìm sinh lực; không gọi từ thi thể.
**Current direct location:** Vạn Tiên Chiến Trường hunt_r19 R19.2 (Lv182).
**Separate source leader:** hunt_r19/c10/leader/bat_tu_huyet_ma R19.2 (Lv182).
**Logical candidate camp keys:** hunt_r19/c01/1; hunt_r19/c01/2; hunt_r19/c02/1; hunt_r19/c02/2; hunt_r19/c03/1; hunt_r19/c03/2; hunt_r19/c04/1; hunt_r19/c04/2; hunt_r19/c05/1; hunt_r19/c05/2; hunt_r19/c06/1; hunt_r19/c06/2; hunt_r19/c07/1; hunt_r19/c07/2; hunt_r19/c08/1; hunt_r19/c08/2; hunt_r19/c09/1; hunt_r19/c09/2; hunt_r19/c10/1; hunt_r19/c10/2. No physical activation. 
**Proposed local floor weights (own realm only):** 1:25%, 2:50%, 3:25%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** 100% native Âm; no alternate.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Vạn Tiên Chiến Trường | R19.2 (Lv182) | 1366850 / 152419 / 149485 | 1530872 / 161564 / 156959 | 1722231 / 170709 / 164434 | 1940927 / 179854 / 173403 | 2186959 / 190523 / 182372 |
| SOURCE leader hunt_r19/c10/leader/bat_tu_huyet_ma | R19.2 (Lv182) | 4783974 / 175281 / 179382 | 5358051 / 185798 / 188351 | 6027807 / 196315 / 197320 | 6793243 / 206832 / 208083 | 7654358 / 219102 / 218846 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 1.16 | 1.16 | 1.12 |
| attack_speed | -0.14 | -0.14 | -0.08 |
| cast_speed | 0 | 0 | 0.04 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.03 | 0.03 | 0.055 |
| crit_damage | 1.5 | 1.5 | 1.55 |
| crit_resistance | 0.02 | 0.02 | 0.04 |
| defense_penetration | 0 | 0 | 0.02 |
| effect_hit | 0 | 0 | 0.07 |
| effect_resistance | 0.03 | 0.03 | 0.06 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0.06 |
| lifesteal_reduction | 0.04 | 0.04 | 0.04 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 0% |
| Mộc (wood) | 0% | 0% | 0% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 0% | 0% | 12% |
| Thổ (earth) | 0% | 0% | 0% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 0% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 15% | 15% | 29% |

**Typed bonuses NEW pp (all immune false):** stun 12; root 10; slow 12; freeze 5; silence 8; poison 25; burn 12; knockback 12; taunt 5; mark 0; defense_down 0; attack_down 5. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 6/12/3/0/0/0; Bám mục tiêu HP cao hợp lệ, lựa chọn heal chỉ khi thiếu HP thật; không rút theo HP, không rearm sau death.
**Basic exact ref** `tmb.monster.skill.bat_tu_huyet_ma.basic`: reach 2 ô, interval base 2.1s → proposed effective 2.282609s, windup 0.38s recovery 0.45s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.bat_tu_huyet_ma.signature`: Huyết Ma Thực Huyết, đơn tầm4, coefficient 1.15 ATK, windup base 1s, CD base 10s, recovery 0.5s. Âm, heal30% HP loss thực của skill≤missingHP, no shield/overkill/DoT heal. Skill root excludes ordinary lifesteal to avoid duplicate recovery.
**Trait:** Thường không phase/revive; local leader R19 riêng, named Boss khác. Ordinary lifesteal6% proposal only on ordinary valid loss.
**Counter/art:** Khống chế khi legal, giảm hồi nếu đã học, dồn burst; khí huyết đi từ target thật tới ma, death chấm dứt. (art requirement only).
**Reward source:** Vạn Tiên Chiến Trường: tmb.monster.material.r19.essence ×1 15%; tmb.monster.material.r19.bone ×1 35%; finite settlement/commission/earned gear existing only. Separate leader hunt_r19/c10/leader/bat_tu_huyet_ma, blueprint source probability 6%, current phase 45% attack_speed 12%/6s, signature authored field. No ordinary trait/leader stacking; not new drop. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

### Cửu Thiên Phượng Hoàng — `cuu_thien_phuong_hoang`
**Identity:** 九天鳳凰 · normal/linh_thu/than_thu · native Dương · R20.7 (Lv197). Source role guardian; fantasy bloodline only.
**Lore/source:** MOTIF S4: Nam Sơn Kinh Phượng Hoàng ở Đan Huyệt, chim ngũ sắc, biểu tượng đức hạnh và điềm thái bình; không đồng nhất chim nguyên bản với mục tiêu ác. Biến thể linh thú trấn thử luyện, giữ Dương nguồn; không nhập mô típ phương Tây tái sinh từ tro mặc định.
**Morphology:** Phượng hoàng ngũ sắc ánh Dương, cánh dài2.9 thân1.8 cao1.4 radius.55; lượn chỉ visual, one actor.
**Ecology:** Tiên Đế Di Cung vùng linh khí quang minh; trấn thử luyện theo narrative, không ác mặc định. Không auto tấn công nghề hoặc đốt nhà.
**Current direct location:** Tiên Đế Di Cung hunt_r20 R20.7 (Lv197).
**Separate source leader:** none.
**Logical candidate camp keys:** hunt_r20/c01/1; hunt_r20/c01/2; hunt_r20/c02/1; hunt_r20/c02/2; hunt_r20/c03/1; hunt_r20/c03/2; hunt_r20/c04/1; hunt_r20/c04/2; hunt_r20/c05/1; hunt_r20/c05/2; hunt_r20/c06/1; hunt_r20/c06/2; hunt_r20/c07/1; hunt_r20/c07/2; hunt_r20/c08/1; hunt_r20/c08/2; hunt_r20/c09/1; hunt_r20/c09/2; hunt_r20/c10/1; hunt_r20/c10/2. No physical activation. 
**Proposed local floor weights (own realm only):** 6:25%, 7:50%, 8:25%. Current fixed floor remains until explicit approval. 
**Proposed affinity whitelist:** native Dương85%; Xích vũ (Hỏa) 15%. Dương Viêm đổi packet Dương→Hỏa và burn payload cùng hệ theo skill, tên hiển thị Xích Vũ Viêm; basic physical, không thêm revive. Swap affinity resistance channels, keep unrelated channels; require exact packet/visual mapping and legal route before runtime.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Tiên Đế Di Cung | R20.7 (Lv197) | 4421603 / 232344 / 557506 | 4952195 / 246284 / 585382 | 5571220 / 260225 / 613257 | 6278676 / 274165 / 646707 | 7074565 / 290429 / 680158 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 0.8 | 0.8 | 1.02 |
| attack_speed | -0.07 | -0.07 | -0.05 |
| cast_speed | 0 | 0 | 0.04 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.045 | 0.045 | 0.05 |
| crit_damage | 1.5 | 1.5 | 1.65 |
| crit_resistance | 0.02 | 0.02 | 0.07 |
| defense_penetration | 0 | 0 | 0 |
| effect_hit | 0 | 0 | 0.06 |
| effect_resistance | 0.03 | 0.03 | 0.08 |
| damage_reduction | 0.04 | 0.04 | 0.045 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0.025 |

| Element resist | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 5% |
| Mộc (wood) | 0% | 0% | 5% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 0% | 0% | 20% |
| Thổ (earth) | 0% | 0% | 5% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 12% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 15% | 15% | 34% |
| Âm (nether) | 0% | 0% | 0% |

**Typed bonuses NEW pp (all immune false):** stun 16; root 10; slow 20; freeze 0; silence 12; poison 8; burn 18; knockback 15; taunt 10; mark 5; defense_down 0; attack_down 5. Generic added once.
**AI NEW:** aggro/leash/patrol/max assist/radius/ICD = 5.5/12/3/0/0/0; Giữ vùng trấn, chọn quạt nhiều địch, không bay xuyên vật cản; nếu phải về dùng đường thật. HP/DEF rất cao source, ATK thấp tương đối; giữ guardian, không tự nâng rank.
**Basic exact ref** `tmb.monster.skill.cuu_thien_phuong_hoang.basic`: reach 2.2 ô, interval base 2.2s → proposed effective 2.315789s, windup 0.48s recovery 0.5s ratio 1 physical; one contact.
**Signature exact ref** `tmb.monster.skill.cuu_thien_phuong_hoang.signature`: Phượng Hoàng Dương Viêm, quạt110° R5 khóa hướng, coefficient 1.6 ATK, windup base 1.3s, CD base 12s, recovery 0.6s. Dương, burn tổng .55 ATK/4s p80% (4×.1375), no child crit/proc; Dương vs Âm neutral.
**Trait:** Thường không phase/revive, không tạo trứng/clone/reward. Named U Minh Cổ Tiên cùng map không cùng species. Đề xuất biến thể Hỏa không biến thành tên Boss.
**Counter/art:** Né quạt và giãn đội, chờ hồi thế; không mặc định Dương khắc Âm. Lông ngũ sắc, quầng dương viêm trước release, tắt khi hit/death. (art requirement only).
**Reward source:** Tiên Đế Di Cung: tmb.monster.material.r20.essence ×1 15%; tmb.monster.material.r20.bone ×1 35%; finite settlement/commission/earned gear existing only. [Reverse reward/consumer index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual route, geometry/cast/status/AI/receipt/Save and economics unverified. No gameplay.

## 5. Camp appendix (200 local +0 external candidate rows)
| Logical camp exact key | Zone | Ordinary candidate anchor | Elite candidate anchor | Boss possibility historical |
|---|---|---|---|---|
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
| hunt_r11/c10/1 | Biên giới Boss | U Minh Miêu R11.1 (Lv101) | Huyền Vũ Trấn Hải R11.8 (Lv108) | candidate only |
| hunt_r11/c10/2 | Biên giới Boss | U Minh Miêu R11.1 (Lv101) | Huyền Vũ Trấn Hải R11.8 (Lv108) | candidate only |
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
| hunt_r12/c10/1 | Biên giới Boss | Liệt Hỏa Sư R12.4 (Lv114) | Băng Phách Lộc R12.7 (Lv117) | candidate only |
| hunt_r12/c10/2 | Biên giới Boss | Liệt Hỏa Sư R12.4 (Lv114) | Băng Phách Lộc R12.7 (Lv117) | candidate only |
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
| hunt_r13/c08/1 | Lãnh địa tinh anh | Hắc Vũ Yêu Tướng R13.9 (Lv129) | Băng Phách Lộc R12.7 (Lv117) CROSS HOLD | no |
| hunt_r13/c08/2 | Lãnh địa tinh anh | Hắc Vũ Yêu Tướng R13.9 (Lv129) | Băng Phách Lộc R12.7 (Lv117) CROSS HOLD | no |
| hunt_r13/c09/1 | Di tích biến dị | Hắc Vũ Yêu Tướng R13.9 (Lv129) | Băng Phách Lộc R12.7 (Lv117) CROSS HOLD | no |
| hunt_r13/c09/2 | Di tích biến dị | Hắc Vũ Yêu Tướng R13.9 (Lv129) | Băng Phách Lộc R12.7 (Lv117) CROSS HOLD | no |
| hunt_r13/c10/1 | Biên giới Boss | Hắc Vũ Yêu Tướng R13.9 (Lv129) | Băng Phách Lộc R12.7 (Lv117) CROSS HOLD | candidate only |
| hunt_r13/c10/2 | Biên giới Boss | Hắc Vũ Yêu Tướng R13.9 (Lv129) | Băng Phách Lộc R12.7 (Lv117) CROSS HOLD | candidate only |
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
| hunt_r14/c10/1 | Biên giới Boss | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | candidate only |
| hunt_r14/c10/2 | Biên giới Boss | Bạch Cốt Yêu Nhân R14.2 (Lv132) | — | candidate only |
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
| hunt_r15/c08/1 | Lãnh địa tinh anh | Quỷ Hỏa Pháp Sư R15.1 (Lv141) | Hắc Phong Cùng Kỳ R16.8 (Lv158) CROSS HOLD | no |
| hunt_r15/c08/2 | Lãnh địa tinh anh | Hắc Giác Yêu Viên R15.6 (Lv146) | Hắc Phong Cùng Kỳ R16.8 (Lv158) CROSS HOLD | no |
| hunt_r15/c09/1 | Di tích biến dị | Hắc Giác Yêu Viên R15.6 (Lv146) | Hắc Phong Cùng Kỳ R16.8 (Lv158) CROSS HOLD | no |
| hunt_r15/c09/2 | Di tích biến dị | Quỷ Hỏa Pháp Sư R15.1 (Lv141) | Hắc Phong Cùng Kỳ R16.8 (Lv158) CROSS HOLD | no |
| hunt_r15/c10/1 | Biên giới Boss | Quỷ Hỏa Pháp Sư R15.1 (Lv141) | Hắc Phong Cùng Kỳ R16.8 (Lv158) CROSS HOLD | candidate only |
| hunt_r15/c10/2 | Biên giới Boss | Hắc Giác Yêu Viên R15.6 (Lv146) | Hắc Phong Cùng Kỳ R16.8 (Lv158) CROSS HOLD | candidate only |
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
| hunt_r16/c10/1 | Biên giới Boss | Địa Ngục Ma Soái R16.3 (Lv153) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | candidate only |
| hunt_r16/c10/2 | Biên giới Boss | Địa Ngục Ma Soái R16.3 (Lv153) | Hắc Phong Cùng Kỳ R16.8 (Lv158) | candidate only |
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
| hunt_r17/c10/1 | Biên giới Boss | Băng Phách Giao R17.4 (Lv164) | Âm Hà Quỷ Tướng R17.7 (Lv167) | candidate only |
| hunt_r17/c10/2 | Biên giới Boss | Băng Phách Giao R17.4 (Lv164) | Bích Lân Yêu Cơ R17.8 (Lv168) | candidate only |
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
| hunt_r18/c08/1 | Lãnh địa tinh anh | Huyền Uyên Ma Quân R18.9 (Lv179) | Âm Hà Quỷ Tướng R17.7 (Lv167) CROSS HOLD | no |
| hunt_r18/c08/2 | Lãnh địa tinh anh | Huyền Uyên Ma Quân R18.9 (Lv179) | Bích Lân Yêu Cơ R17.8 (Lv168) CROSS HOLD | no |
| hunt_r18/c09/1 | Di tích biến dị | Huyền Uyên Ma Quân R18.9 (Lv179) | Bích Lân Yêu Cơ R17.8 (Lv168) CROSS HOLD | no |
| hunt_r18/c09/2 | Di tích biến dị | Huyền Uyên Ma Quân R18.9 (Lv179) | Âm Hà Quỷ Tướng R17.7 (Lv167) CROSS HOLD | no |
| hunt_r18/c10/1 | Biên giới Boss | Huyền Uyên Ma Quân R18.9 (Lv179) | Âm Hà Quỷ Tướng R17.7 (Lv167) CROSS HOLD | candidate only |
| hunt_r18/c10/2 | Biên giới Boss | Huyền Uyên Ma Quân R18.9 (Lv179) | Bích Lân Yêu Cơ R17.8 (Lv168) CROSS HOLD | candidate only |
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
| hunt_r19/c10/1 | Biên giới Boss | Bất Tử Huyết Ma R19.2 (Lv182) | — | candidate only |
| hunt_r19/c10/2 | Biên giới Boss | Bất Tử Huyết Ma R19.2 (Lv182) | — | candidate only |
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
| hunt_r20/c08/1 | Lãnh địa tinh anh | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) CROSS HOLD | no |
| hunt_r20/c08/2 | Lãnh địa tinh anh | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) CROSS HOLD | no |
| hunt_r20/c09/1 | Di tích biến dị | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) CROSS HOLD | no |
| hunt_r20/c09/2 | Di tích biến dị | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) CROSS HOLD | no |
| hunt_r20/c10/1 | Biên giới Boss | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) CROSS HOLD | candidate only |
| hunt_r20/c10/2 | Biên giới Boss | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) CROSS HOLD | candidate only |

## 6. Actual arithmetic evidence and review
621 checks across authored stats/resist/floor/affinity and basic/skill timing; 55 exact source normal D triples matched D16, 0 mismatches. MIV01 exhaustive weighted primary roll and replay prototype. 12000 weighted neutral comparisons, not battles. Player same reference anchor (not rescaled with proposed target floor), body matched, Q1+0 D1 and Q3+10 D5 below. Ratios <1 repeated noncritical hit advantage only; weights not win %. No exact time/skill/crit/element/DR/CC/heal/party/gear conditional. D16 HOLD separate.

| Species | Scope | D1 Q1+0 base ratio | D1 P10–P90 variation | D1 weighted advantage | D5 Q3+10 base | D5 P10–P90 | D5 weighted advantage | D5 hits P10–P90 |
|---|---|---:|---|---:|---:|---|---:|---|
| U Minh Miêu | SOURCE | 0.4870879 | 0.4680925–0.5449109 | 100% | 0.678541 | 0.6531552–0.7582222 | 100% | 20–24 |
| Huyền Vũ Trấn Hải | HOLD | 1.225882 | 1.13058–1.328557 | 0% | 1.812641 | 1.671224–1.965184 | 0% | 20–25 |
| Liệt Hỏa Sư | SOURCE | 0.3618275 | 0.3346439–0.3910214 | 100% | 0.5138368 | 0.4751407–0.5553778 | 100% | 6–7 |
| Băng Phách Lộc | HOLD | 0.9123969 | 0.8420766–0.9881346 | 93.75% | 1.333693 | 1.230589–1.444688 | 0% | 16–20 |
| Hắc Vũ Yêu Tướng | SOURCE | 0.5746162 | 0.530374–0.6222404 | 100% | 0.8520335 | 0.7861783–0.9228323 | 100% | 11–14 |
| Bạch Cốt Yêu Nhân | SOURCE | 0.3515247 | 0.3251061–0.3798726 | 100% | 0.4911012 | 0.454083–0.530809 | 100% | 6–7 |
| Hắc Giác Yêu Viên | SOURCE | 0.5288062 | 0.4854597–0.5756957 | 100% | 0.77212 | 0.7085546–0.8408664 | 100% | 20–25 |
| Quỷ Hỏa Pháp Sư | SOURCE | 0.414895 | 0.3935755–0.4657199 | 100% | 0.5749297 | 0.5455667–0.645213 | 100% | 7–8 |
| Địa Ngục Ma Soái | SOURCE | 0.3567002 | 0.3298967–0.3854604 | 100% | 0.5024574 | 0.4645941–0.5430916 | 100% | 6–7 |
| Hắc Phong Cùng Kỳ | HOLD | 1.065064 | 0.983308–1.152972 | 20.25% | 1.57072 | 1.449772–1.700805 | 0% | 16–19 |
| Bích Lân Yêu Cơ | HOLD | 1.225882 | 1.13051–1.328562 | 0% | 1.812641 | 1.671122–1.965049 | 0% | 20–25 |
| Âm Hà Quỷ Tướng | HOLD | 0.5837137 | 0.5399314–0.6306854 | 100% | 0.8496066 | 0.7857192–0.9181674 | 100% | 8–10 |
| Băng Phách Giao | SOURCE | 0.5650578 | 0.521676–0.611697 | 100% | 0.8039401 | 0.7420335–0.8705118 | 100% | 11–14 |
| Huyền Uyên Ma Quân | SOURCE | 0.7906507 | 0.7291204–0.85689 | 100% | 1.176817 | 1.084919–1.275771 | 0% | 15–18 |
| Bất Tử Huyết Ma | SOURCE | 0.3310146 | 0.3050316–0.3589998 | 100% | 0.463156 | 0.426682–0.5024533 | 100% | 10–12 |
| Cửu Thiên Phượng Hoàng | SOURCE | 0.5369538 | 0.4929245–0.5845731 | 100% | 0.791093 | 0.7259822–0.8615369 | 100% | 21–25 |

Large HP by exponential shared scaling, not independently reduce. U Minh Miêu, Hắc Giác Yêu Viên and Cửu Thiên Phượng Hoàng source defense-heavy; Liệt Hỏa Sư/Bạch Cốt Yêu Nhân/Địa Ngục Ma Soái source offense-heavy; do not normalize to one same kill time. Weighted variations can change actual hunting income even at same reward rates: economy/gear/EXP LOCK require actual measured proof before activation. 5 elites no direct source, 2 without leader; R15/18/20 cross-band candidates, no activation. Source cap and missing typed status/skill consumer; no Godot verification, no Save, no visual approval. 19 Thần realm deep profiles remain; 25 leader and9 named boss deep variants separate; all new numeric/mechanic choices OPEN.
