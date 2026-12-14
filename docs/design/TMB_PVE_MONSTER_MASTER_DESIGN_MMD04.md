# MMD04 — TOTAL THẦN GIỚI / R21–R30
14/12/2026 ICT · **OWNER_AUTHORIZED_RESEARCH / 19/19 OPEN DETAILED SPECIES / IMPLEMENTATION_NOT_GRANTED**
Owner: “Chọn C — TOTAL BESTIARY CLOSURE. Kế thừa 5126ec86, thực hiện A+B theo lô lớn, hoàn thiện 60/60 hồ sơ loài và hệ thống sinh cá thể MIV02, biến dị, thuộc tính, chỉ số, huyết mạch, phân bố địa điểm và cân bằng. Thiết kế để duyệt, chưa sửa runtime, giữ mọi LOCK.”
Source pin `5126ec868179cd68e46b1dd80313f7f1438b040d`. [MMD01](TMB_PVE_MONSTER_MASTER_DESIGN.md), [MMD02](TMB_PVE_MONSTER_MASTER_DESIGN_MMD02.md), [MMD03](TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md), [MIV02 closure](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), [CF02](TMB_COMBAT_FOUNDATION_DESIGN_CF02.md), [PVE-X](TMB_PVE_X_MONSTER_BOSS_REFOUNDATION.md). Exact 19 R21–R29 anchor species, 10 normal/9 elite. R30 source fallback R29 normal, 3 named bosses separate. Cumulative 60/60 first comprehensive cards, not implementation. 9 local leader variants are separate source references only; 25 local leader and9 named Boss deep reviews not represented as complete. Preserve E03=A, ONE GAME, Save v5, progression/Body/EXP/economy/+25, source admission, population 30/40/20/200 (+R6 300), HP0/finite exact-once receipt, art/VFX independent. No new runtime/code/data/Save/CI/assets/rewards, merge or Codex Cloud. Numeric choices OPEN. Sources:
- docs/design/D16_MONSTER_ANCHOR_COMBAT_CANDIDATE.json 917114e1b31a162b157feb249e3e5c1c4465fbe2
- docs/design/D16_MONSTER_WORLD_CAMPS_CANDIDATE.json 22b66b1f577d9424eaf0271404a2f859810b7e11
- godot/src/simulation/combat/hunting_map_v2.gd 8207e7a970f815c322415cc6e08e50bb54439e8d
- godot/src/simulation/combat/monster_catalogue_v2.gd 63ae94b258b8f152a96a60c6d276121d7574a2b9
- godot/data/combat/r24_local_leaders.json 95a2752ef71e4da4f1ff03d4bc1a587e525cafec
- docs/design/TMB_PVE_X_MONSTER_BOSS_REFOUNDATION.md ce246d1cc6e0b925082e20325a8ba7ae1fb91c99
- docs/design/TMB_PVE_MONSTER_MASTER_DESIGN_MMD03.md 3393796ba449243b60ded36e778dffc59f914a2c

## 1. Source research and provenance
S1 [Hoài Nam Tử — Tinh Thần Huấn](https://www.shidianguji.com/book/HY1403/chapter/1klrgn9e6wky4), [Sơn Hải Kinh Đại Hoang Đông Kinh](https://www.shidianguji.com/ens/book/HY1364/chapter/1km20wjmxg3s7): solar crow motif, sun borne by crow. Three legs an artistic/traditional iconographic choice, not asserted from these exact passages. Kim/Hỏa design values are fantasy.
S2 [Sơn Hải Kinh Tây Sơn Kinh](https://www.shidianguji.com/book/SBCK099/chapter/SBCK099_4): Đế Giang red/yellow bag-like body, six feet/four wings, no face, song/dance. Distinguish Đế Giang from later Hỗn Độn interpretations and [Trang Tử related narrative](https://www.shidianguji.com/book/HY1431/chapter/1kykt13fb37kz); no literal hostile identity.
S3 [Nhĩ Nhã Thích Thú](https://www.shidianguji.com/book/SBCK013/chapter/1j7473a0gjeh7_36), [Nhĩ Nhã Dực](https://www.shidianguji.com/book/NA01159/chapter/1m51c78szdezy): Lân deer-like, ox tail, one horn; later auspicious interpretations. Local guardian, not actual sacred beast.
S4 [Cổ Kim Đồ Thư Tập Thành quoted Sơn Hải Kinh tree passages](https://www.shidianguji.com/book/GJTS20/chapter/1lpfepgiz45kb), Phù Mộc/Kiến Mộc and other sacred trees: motif only, no ancient monster identity or automatic immortality.
S5 [Đại Hoang Bắc Kinh](https://www.shidianguji.com/book/NLG312001066465/chapter/1lhj5o7ygms62): Chúc Long red serpent body human face, light/dark associations. Long form inspiration only; no literal identity or world-time ability.
All other exact names ORIGINAL; do not invent citations or identify fantasy title with deities. Ancestry/lore does not confer automatic rank/element/skill or power. Size in proposed design cells, not measured art. No new assets.

## 2. Common contract
MIV02 supersedes previous proposed presentation/variation guidance only, not native code/decisions. Integer HP/ATK/DEF display, raw sources retained; exact anchor D1–5 no double tier/curve. 16 stats, 10 elemental resistance, 12 typed bonus pp, explicit all immunity false. P=clamp(p0+effect_hit−generic−typed,0,1); no additional penalty, immunity precedence. CF02 5-element cycle Kim>Mộc>Thổ>Thủy>Hỏa>Kim 1.25/.8, extensions neutral, actual packet element. DR multiplies remaining; shield capacity separate; private penetration strongest own category, shred separate shared. Basic interval max(.25,T0/(1+AS)); cast prep/(1+cast_speed), CD/(1+CDR) normally starts at release; no arbitrary pre-release CD policy. Actual path/LOS/collision, locked shape at windup, all eligible AoE, single target only when defined; no cap3, no wall-pass/iframe, no per-head/limb packet multiplier. Contact positive HP loss before harmful status unless specifically pulse. DoT fixed snapshot total budget, no child crit/proc/heal; no indefinite stacking. Heal from actual loss clipped to missingHP, aggregate multi-target once, explicit caps, no shield/overkill/DoT, no double lifesteal on authored drain root. Same-category strongest; no new cross-source stacking claim. Phase/retreat once/life latches require existing Save authority proof. No free revival, summon, fake HP0/reward, weather/time/flight/nav/power system. Current source fixed level and affinity; proposed curated 85/15 alternate plus floor table only with MIV02 and specific approval. Boss/leader source fixed. All new skills/fields/AI OPEN.

## 3. Source atlas — R21–R30
| Map | Ordinary actual source level | Separate leader/named Boss source | Logical elite candidates (no activation) |
|---|---|---|---|
| Thần Mạch Sơn hunt_r21 | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | hunt_r21/c10/leader/van_kiem_co_ve R21.8 (Lv208) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) |
| Chân Thần Cổ Thành hunt_r22 | Hư Không Thiên Chu R22.10 (Lv220) | hunt_r22/c10/leader/hac_nhat_ma_vuong R22.8 (Lv218) | Hắc Nhật Ma Vương R22.8 (Lv218); Cửu U Thi Hoàng R22.9 (Lv219) |
| Tinh Hà Thần Vực hunt_r23 | Hư Không Linh Miêu R23.3 (Lv223) | hunt_r23/c10/leader/thai_duong_kim_o R23.10 (Lv230) | Thái Dương Kim Ô R23.10 (Lv230) |
| Thiên Quân Cấm Uyên hunt_r24 | Hỗn Độn Hung Thú R24.10 (Lv240) | hunt_r24/c10/leader/hon_don_hung_thu R24.10 (Lv240) | Thái Dương Kim Ô R23.10 (Lv230) CROSS HOLD |
| Thần Vương Chiến Địa hunt_r25 | Cửu U Yêu Tôn R25.9 (Lv249) | hunt_r25/c10/leader/van_cot_huyet_ho R25.9 (Lv249) | Vạn Cốt Huyết Hổ R25.9 (Lv249) |
| Hỗn Nguyên Thần Hải hunt_r26 | Hư Không Yêu Liên R26.4 (Lv254); Cửu U Huyết Hạt R26.6 (Lv256) | hunt_r26/c10/leader/hu_khong_yeu_lien R26.4 (Lv254) | Vạn Cốt Huyết Hổ R25.9 (Lv249) CROSS HOLD |
| Thần Đế Cổ Mộ hunt_r27 | Diệt Giới Ma Sư R27.8 (Lv268) | hunt_r27/c10/leader/thai_co_co_hoang R27.10 (Lv270) | Thái Cổ Cơ Hoàng R27.10 (Lv270) |
| Vô Tướng Thần Vực hunt_r28 | Hỗn Nguyên Lân Thú R28.1 (Lv271) | hunt_r28/c10/leader/hon_don_co_thu R28.7 (Lv277) | Hỗn Độn Cổ Thụ R28.7 (Lv277) |
| Hỗn Độn Biên Hoang hunt_r29 | Vô Tướng Yêu Long R29.4 (Lv284) | hunt_r29/c10/leader/hon_don_yeu_thanh R29.8 (Lv288) | Hỗn Độn Yêu Thánh R29.8 (Lv288); Hỗn Nguyên Ma Thần R29.6 (Lv286) |
| Sáng Thế Thiên Khuyết hunt_r30 | Vô Tướng Yêu Long R29.4 (Lv284) (intentional R29 fallback) | Cửu Tiêu Kiếp Long / Bất Diệt Huyết Ma Tôn / Thái Sơ Pháp Tắc Đế R30.10; separate named | Hỗn Độn Yêu Thánh R29.8 (Lv288) CROSS HOLD; Hỗn Nguyên Ma Thần R29.6 (Lv286) CROSS HOLD |

10 ordinary species with source, nine elite anchors HOLD direct (seven leader variants, two without leader: Cửu U Thi Hoàng and Hỗn Nguyên Ma Thần). Leader variants include two normals (Hỗn Độn Hung Thú/Hư Không Yêu Liên) and seven elites. Source R30 ordinary remains R29.4; no extrapolation or candidate floor/affinity roll in R30 fallback pending separate review. D1–D5 independent. Cross-band candidates and physical placements HOLD. 

## 4. Individual dossiers

### Huyết Nguyệt Quỷ Vương — `huyet_nguyet_quy_vuong`
**Identity:** 血月鬼王 · normal/quy_toc/quy_toc · native Âm · R21.6 (Lv206). Source role caster.
**Lore/source:** ORIGINAL: quỷ hồn và huyết nguyệt tu tiên, không gán nhân vật cổ thư. Danh hiệu Quỷ Vương không đổi rank normal.
**Morphology:** Quỷ nhân áo đỏ đen, mặt nạ nguyệt khuyết, cao1.55 radius.42 ô; lơ lửng chỉ visual.
**Ecology:** Thần Mạch Sơn hốc âm khí, di tích thần mạch; giữ ranh bãi, không săn nghề nghiệp.
**Current direct location:** Thần Mạch Sơn hunt_r21 R21.6 (Lv206).
**Separate leader:** none.
**Logical candidate camp keys:** hunt_r21/c01/1; hunt_r21/c01/2; hunt_r21/c02/1; hunt_r21/c02/2; hunt_r21/c03/1; hunt_r21/c03/2; hunt_r21/c04/1; hunt_r21/c04/2; hunt_r21/c05/1; hunt_r21/c05/2; hunt_r21/c06/1; hunt_r21/c06/2; hunt_r21/c07/1; hunt_r21/c07/2; hunt_r21/c08/1; hunt_r21/c08/2; hunt_r21/c09/1; hunt_r21/c09/2; hunt_r21/c10/1; hunt_r21/c10/2.
**MIV02 floor candidate:** 5:25%, 6:50%, 7:25% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Âm100%, no alternate.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Thần Mạch Sơn | R21.6 (Lv206) | 3074703/760507/266080 | 3443668/806137/279384 | 3874126/851767/292688 | 4366079/897398/308653 | 4919525/950633/324618 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 1.28 | 1.28 | 1.06 |
| attack_speed | -0.07 | -0.07 | -0.06 |
| cast_speed | 0 | 0 | 0.1 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.045 | 0.045 | 0.06 |
| crit_damage | 1.6 | 1.6 | 1.65 |
| crit_resistance | 0.02 | 0.02 | 0.04 |
| defense_penetration | 0 | 0 | 0.03 |
| effect_hit | 0 | 0 | 0.1 |
| effect_resistance | 0.03 | 0.03 | 0.07 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0.02 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 0% |
| Mộc (wood) | 0% | 0% | 0% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 0% | 0% | 8% |
| Thổ (earth) | 0% | 0% | 0% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 0% |
| Băng (ice) | 0% | 0% | 8% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 15% | 15% | 31% |

**Typed bonuses NEW pp (all immunity false):** stun 10; root 12; slow 15; freeze 12; silence 12; poison 24; burn 5; knockback 12; taunt 8; mark 8; defense_down 0; attack_down 0. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 6.5/12/3/0/0/0; Giữ4–5 ô, chọn tâm tầm6 có nhiều địch và missingHP thật; nếu không cụm, chọn mục tiêu hợp lệ. Không revive.
**Basic exact ref** `tmb.monster.skill.huyet_nguyet_quy_vuong.basic`: reach 4.5 ô, base interval 2.2s, proposed effective 2.340426s, windup 0.48s recovery 0.42s ratio 0.9 nether; one contact.
**Signature exact ref** `tmb.monster.skill.huyet_nguyet_quy_vuong.signature`: Huyết Nguyệt Thôn Linh, vòng R2.5 tâm tầm6, coefficient 1.2 ATK, windup base 1.25s, CD base 12s, recovery 0.55s. Âm; heal18% tổng HP loss thực của root, cap8% HPmax caster và missingHP; một lần heal sau settlement các target, không lấy shield/overkill/DoT/child.
**Trait:** Thường không phase/triệu hồi. Signature root không cộng hút máu thường.
**Counter/art:** Tản khỏi tâm, ngắt, giảm hồi nếu build có; Âm trung tính. Nguyệt khuyết đỏ tím khóa vùng, luồng hồi đi từ target thật. (design only).
**Reward source:** Thần Mạch Sơn: tmb.monster.material.r21.essence ×1 (35%); than_thu_cot ×1 (15%); finite settlement/gear/commission sources separate, no new reward. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Vạn Kiếm Cơ Vệ — `van_kiem_co_ve`
**Identity:** 萬劍機衛 · elite/linh_thu/khoi_loi · native Kim · R21.8 (Lv208). Source role fighter.
**Lore/source:** ORIGINAL: khôi lỗi kiếm trận cổ trong tu tiên; không gọi là thần linh/đệ tử thật. Huyết mạch thay bằng lõi vận hành lore.
**Morphology:** Khôi lỗi hình nhân giáp kiếm kim, cao1.8 radius.52; 4–6 kiếm visual quanh thân không actor.
**Ecology:** Thần Mạch Sơn đường thạch trận, canh cổng, không tiêu vật liệu kho; logical R20 cross-band HOLD.
**Current direct location:** HOLD direct ordinary/elite.
**Separate leader:** hunt_r21/c10/leader/van_kiem_co_ve R21.8 (Lv208).
**Logical candidate camp keys:** hunt_r20/c08/1 CROSS HOLD; hunt_r20/c08/2 CROSS HOLD; hunt_r20/c09/1 CROSS HOLD; hunt_r20/c09/2 CROSS HOLD; hunt_r20/c10/1 CROSS HOLD; hunt_r20/c10/2 CROSS HOLD; hunt_r21/c08/1; hunt_r21/c08/2; hunt_r21/c09/1; hunt_r21/c09/2; hunt_r21/c10/1; hunt_r21/c10/2.
**MIV02 floor candidate:** 7:25%, 8:50%, 9:25% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Kim85%, Thạch tâm Thổ15%. Basic và signature/trait Kim→Thổ, kiếm đá, pen giữ; đổi tên hiển thị Thạch Kiếm Phi Trận. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R21.8 (Lv208) | 8327389/730885/632526 | 9326675/774739/664152 | 10492510/818592/695779 | 11824892/862445/733730 | 13323822/913607/771682 |
| SOURCE leader hunt_r21/c10/leader/van_kiem_co_ve | R21.8 (Lv208) | 21589526/764107/690028 | 24180269/809954/724530 | 27202803/855800/759031 | 30657127/901647/800433 | 34543242/955134/841835 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | HOLD | 0.92 | 0.96 |
| attack_speed | HOLD | 0.07 | -0.03 |
| cast_speed | HOLD | 0 | 0.08 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.075 | 0.065 |
| crit_damage | HOLD | 1.6 | 1.65 |
| crit_resistance | HOLD | 0.08 | 0.08 |
| defense_penetration | HOLD | 0 | 0.08 |
| effect_hit | HOLD | 0 | 0.08 |
| effect_resistance | HOLD | 0.12 | 0.12 |
| damage_reduction | HOLD | 0 | 0.03 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0.04 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | HOLD | 22% | 36% |
| Mộc (wood) | HOLD | 0% | 0% |
| Thủy (water) | HOLD | 0% | 0% |
| Hỏa (fire) | HOLD | 0% | 0% |
| Thổ (earth) | HOLD | 0% | 12% |
| Lôi (lightning) | HOLD | 0% | 8% |
| Phong (wind) | HOLD | 0% | 5% |
| Băng (ice) | HOLD | 0% | 0% |
| Dương (yang) | HOLD | 0% | 0% |
| Âm (nether) | HOLD | 0% | 0% |

**Typed bonuses NEW pp (all immunity false):** stun 15; root 12; slow 14; freeze 12; silence 8; poison 22; burn 5; knockback 28; taunt 10; mark 5; defense_down 0; attack_down 8. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 7/13/3/0/0/0; Giữ5–6 ô, chọn dải tầm7 có LOS, không tracking sau windup; cận <2 ô lùi1.5 nếu path.
**Basic exact ref** `tmb.monster.skill.van_kiem_co_ve.basic`: reach 4.8 ô, base interval 2.3s, proposed effective 2.371134s, windup 0.5s recovery 0.45s ratio 1 metal; one contact.
**Signature exact ref** `tmb.monster.skill.van_kiem_co_ve.signature`: Vạn Kiếm Phi Trận, dải7×1.4 hướng khóa, coefficient 1.8 ATK, windup base 1.35s, CD base 12s, recovery 0.6s. Kim; pen riêng25% của packet, max với pen cá thể, không cộng 25+8%; all eligible one hit/gen, kiếm visual không nhân packet.
**Trait:** 55% HP một lần/life: báo1.5s, dải6×1.4, 1.35 ATK Kim, private pen20%, recovery .6s; local leader khác, không chồng trait.
**Counter/art:** Hỏa khắc Kim, né dải/áp sát, ngắt khi legal. Kiếm hội tụ có biên, lõi đèn tắt lúc HP0. (design only).
**Reward source:** HOLD direct, no ordinary/elite drop authorization. Separate leader hunt_r21/c10/leader/van_kiem_co_ve: source blueprint 6%, phase 45% attack_speed 12%/6s, signature control field only. Not ordinary/elite activation; no copied rate. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Hắc Nhật Ma Vương — `hac_nhat_ma_vuong`
**Identity:** 黑日魔王 · elite/ma_toc/ma_toc · native Hỏa · R22.8 (Lv218). Source role assassin.
**Lore/source:** ORIGINAL: mô típ nhật thực/ma hỏa, không gọi là nguyên bản thần mặt trời; title không đổi elite thành boss.
**Morphology:** Ma nhân vương miện nhật thực, áo đen viền đỏ, cao1.65 radius.44.
**Ecology:** Chân Thần Cổ Thành đài cháy; bảo vệ khu vực, không tạo nhật thực toàn thế giới.
**Current direct location:** HOLD direct ordinary/elite.
**Separate leader:** hunt_r22/c10/leader/hac_nhat_ma_vuong R22.8 (Lv218).
**Logical candidate camp keys:** hunt_r22/c08/2; hunt_r22/c09/1; hunt_r22/c10/2.
**MIV02 floor candidate:** 7:25%, 8:50%, 9:25% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Hỏa100%, no alternate.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R22.8 (Lv218) | 6371723/1409481/512346 | 7136329/1494050/537963 | 8028370/1578619/563581 | 9047846/1663188/594321 | 10194756/1761851/625062 |
| SOURCE leader hunt_r22/c10/leader/hac_nhat_ma_vuong | R22.8 (Lv218) | 16519281/1473548/558923 | 18501594/1561961/586869 | 20814294/1650374/614815 | 23457379/1738787/648351 | 26430849/1841936/681886 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | HOLD | 1.4 | 1.1 |
| attack_speed | HOLD | 0 | 0.04 |
| cast_speed | HOLD | 0 | 0.1 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.06 | 0.08 |
| crit_damage | HOLD | 1.7 | 1.7 |
| crit_resistance | HOLD | 0.08 | 0.05 |
| defense_penetration | HOLD | 0.04 | 0.05 |
| effect_hit | HOLD | 0 | 0.1 |
| effect_resistance | HOLD | 0.12 | 0.11 |
| damage_reduction | HOLD | 0 | 0 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | HOLD | 0% | 0% |
| Mộc (wood) | HOLD | 0% | 0% |
| Thủy (water) | HOLD | 0% | 0% |
| Hỏa (fire) | HOLD | 22% | 35% |
| Thổ (earth) | HOLD | 0% | 0% |
| Lôi (lightning) | HOLD | 0% | 0% |
| Phong (wind) | HOLD | 0% | 5% |
| Băng (ice) | HOLD | 0% | 0% |
| Dương (yang) | HOLD | 0% | 5% |
| Âm (nether) | HOLD | 0% | 15% |

**Typed bonuses NEW pp (all immunity false):** stun 8; root 10; slow 12; freeze 0; silence 12; poison 12; burn 25; knockback 8; taunt 8; mark 5; defense_down 0; attack_down 0. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 7/13/3.2/0/0/0; Chọn cụm đông tầm7, khóa tâm. HP≤12% rút một lần/life theo đường hợp lệ, không teleport.
**Basic exact ref** `tmb.monster.skill.hac_nhat_ma_vuong.basic`: reach 4.2 ô, base interval 2.15s, proposed effective 2.067308s, windup 0.46s recovery 0.42s ratio 0.9 fire; one contact.
**Signature exact ref** `tmb.monster.skill.hac_nhat_ma_vuong.signature`: Hắc Nhật Thiêu Ấn, vòng R3 tâm tầm7, coefficient 1.55 ATK, windup base 1.4s, CD base 12s, recovery 0.6s. Hỏa; burn tổng .60 ATK/4s p85%, 4×.15 snapshot, no crit/child; all eligible.
**Trait:** 45% HP một lần/life: báo1.5s, vòng R2.5 tầm6, 1.2 ATK Hỏa, burn .4 ATK/4s p80%, recovery .6; same family refresh higher remaining. Leader riêng.
**Counter/art:** Thủy khắc Hỏa, rời vòng/ngắt; nhật thực co trên điểm chốt, không màn đen che cảnh báo. (design only).
**Reward source:** HOLD direct, no ordinary/elite drop authorization. Separate leader hunt_r22/c10/leader/hac_nhat_ma_vuong: source blueprint 6%, phase 45% attack_speed 12%/6s, signature authored field. Not ordinary/elite activation; no copied rate. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Cửu U Thi Hoàng — `cuu_u_thi_hoang`
**Identity:** 九幽屍皇 · elite/quy_toc/quy_toc · native Âm · R22.9 (Lv219). Source role controller.
**Lore/source:** ORIGINAL: thi quỷ/di cốt motif; title Thi Hoàng không phải thần thoại đã xác minh hay quyền hồi sinh.
**Morphology:** Thi nhân cổ bào, linh xích lạnh, cao1.75 radius.49.
**Ecology:** Chân Thần Cổ Thành lăng cũ; tuần tra gần cửa, không biến xác chết thành actor.
**Current direct location:** HOLD direct ordinary/elite.
**Separate leader:** none.
**Logical candidate camp keys:** hunt_r22/c08/1; hunt_r22/c09/2; hunt_r22/c10/1.
**MIV02 floor candidate:** 8:25%, 9:50%, 10:25% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Âm85%, Cốt địa Thổ15%. Basic/signature/trait Âm→Thổ, xích cốt thạch; root giữ. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R22.9 (Lv219) | 11825647/1037719/780825 | 13244725/1099982/819866 | 14900315/1162245/858907 | 16792419/1224508/905757 | 18921035/1297149/952606 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | HOLD | 1.4 | 0.91 |
| attack_speed | HOLD | 0 | -0.04 |
| cast_speed | HOLD | 0 | 0.1 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.06 | 0.05 |
| crit_damage | HOLD | 1.7 | 1.6 |
| crit_resistance | HOLD | 0.08 | 0.08 |
| defense_penetration | HOLD | 0 | 0 |
| effect_hit | HOLD | 0.06 | 0.14 |
| effect_resistance | HOLD | 0.12 | 0.14 |
| damage_reduction | HOLD | 0 | 0.025 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0.02 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | HOLD | 0% | 0% |
| Mộc (wood) | HOLD | 0% | 0% |
| Thủy (water) | HOLD | 0% | 0% |
| Hỏa (fire) | HOLD | 0% | 0% |
| Thổ (earth) | HOLD | 0% | 8% |
| Lôi (lightning) | HOLD | 0% | 0% |
| Phong (wind) | HOLD | 0% | 0% |
| Băng (ice) | HOLD | 0% | 13% |
| Dương (yang) | HOLD | 0% | 0% |
| Âm (nether) | HOLD | 22% | 34% |

**Typed bonuses NEW pp (all immunity false):** stun 15; root 25; slow 22; freeze 20; silence 12; poison 32; burn 0; knockback 25; taunt 10; mark 10; defense_down 0; attack_down 10. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 6.5/12/2.8/0/0/0; Giữ4–5 ô, chọn cụm địch thật, root chặn đường; không truy đuổi khỏi leash, không reset life.
**Basic exact ref** `tmb.monster.skill.cuu_u_thi_hoang.basic`: reach 4.5 ô, base interval 2.35s, proposed effective 2.447917s, windup 0.5s recovery 0.45s ratio 0.85 nether; one contact.
**Signature exact ref** `tmb.monster.skill.cuu_u_thi_hoang.signature`: Cửu U Cấm Vực, vòng R3 tâm tầm6, coefficient 1.15 ATK, windup base 1.4s, CD base 14s, recovery 0.6s. Âm; root1.2s p80%, chỉ movement; không stun/silence, không tạo tù ngục actor.
**Trait:** 55% HP một lần/life: vòng R2.5 tầm6, báo1.5s, .9 ATK Âm, root1s p80%; recovery .6; cùng root key không nối vô hạn. Không direct/leader nguồn.
**Counter/art:** Ngắt, tản đội, sử dụng pháp thuật tầm xa; linh xích hiện vùng chốt, không vô hình. (design only).
**Reward source:** HOLD direct, no ordinary/elite drop authorization. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Hư Không Thiên Chu — `hu_khong_thien_chu`
**Identity:** 虛空天蛛 · normal/yeu_thu/trung_yeu · native Thổ · R22.10 (Lv220). Source role poison_dot.
**Lore/source:** ORIGINAL: nhện khổng lồ, mượn tập tính tơ/giăng bẫy sinh học; không gán tên cổ thư, không teleport vì tên Hư Không.
**Morphology:** Nhện tám chân, giáp cứng và tuyến tơ vàng đất, thân1.6 sải2.5 radius.62 ô.
**Ecology:** Chân Thần Cổ Thành khe đá, lối hang; ở đơn độc, tơ chỉ vùng skill, không tạo trap actor.
**Current direct location:** Chân Thần Cổ Thành hunt_r22 R22.10 (Lv220).
**Separate leader:** none.
**Logical candidate camp keys:** hunt_r22/c01/1; hunt_r22/c01/2; hunt_r22/c02/1; hunt_r22/c02/2; hunt_r22/c03/1; hunt_r22/c03/2; hunt_r22/c04/1; hunt_r22/c04/2; hunt_r22/c05/1; hunt_r22/c05/2; hunt_r22/c06/1; hunt_r22/c06/2; hunt_r22/c07/1; hunt_r22/c07/2; hunt_r22/c08/1; hunt_r22/c08/2; hunt_r22/c09/1; hunt_r22/c09/2; hunt_r22/c10/1; hunt_r22/c10/2.
**MIV02 floor candidate:** 8:10%, 9:30%, 10:60% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Thổ85%, Mộc tơ Mộc15%. Signature direct Thổ→Mộc, poison snapshot inherits Mộc packet element; root/poison odds giữ, tơ xanh; basic physical. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Chân Thần Cổ Thành | R22.10 (Lv220) | 8400287/867336/782288 | 9408322/919376/821403 | 10584362/971416/860517 | 11928408/1023457/907454 | 13440459/1084170/954392 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 1.28 | 1.28 | 1.02 |
| attack_speed | -0.14 | -0.14 | -0.04 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.03 | 0.03 | 0.05 |
| crit_damage | 1.6 | 1.6 | 1.6 |
| crit_resistance | 0.02 | 0.02 | 0.04 |
| defense_penetration | 0 | 0 | 0.02 |
| effect_hit | 0 | 0 | 0.095 |
| effect_resistance | 0.03 | 0.03 | 0.06 |
| damage_reduction | 0 | 0 | 0.02 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0.04 | 0.04 | 0.02 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 5% |
| Mộc (wood) | 0% | 0% | 5% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 0% | 0% | 0% |
| Thổ (earth) | 15% | 15% | 28% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 0% |
| Băng (ice) | 0% | 0% | 5% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 0% | 0% | 10% |

**Typed bonuses NEW pp (all immunity false):** stun 10; root 25; slow 18; freeze 8; silence 5; poison 28; burn 0; knockback 18; taunt 5; mark 0; defense_down 0; attack_down 5. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 5.8/11/3/0/0/0; Ưu tiên tâm đường địch tiếp cận, không liên tục đặt thêm bẫy ngoài quyền skill; không rút theo HP.
**Basic exact ref** `tmb.monster.skill.hu_khong_thien_chu.basic`: reach 2.05 ô, base interval 2.1s, proposed effective 2.1875s, windup 0.43s recovery 0.43s ratio 1 physical; one contact.
**Signature exact ref** `tmb.monster.skill.hu_khong_thien_chu.signature`: Thiên Chu Kết Võng, vòng R2.5 tâm tầm6, coefficient 1.15 ATK, windup base 1.2s, CD base 11s, recovery 0.5s. Thổ; root .8s p75%, poison tổng .4 ATK/4s p75% độc lập theo từng effect, 4×.1; không tự tạo thêm packet vật lý.
**Trait:** Thường không phase, không triệu nhện con; root và poison roll riêng, không guaranteed chain.
**Counter/art:** Mộc khắc Thổ; rời tâm trước release, xử lý root hợp lệ; tơ có hình vòng rõ và biến mất sau effect. (design only).
**Reward source:** Chân Thần Cổ Thành: tmb.monster.material.r22.essence ×1 (15%); tmb.monster.material.r22.bone ×1 (35%); finite settlement/gear/commission sources separate, no new reward. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Hư Không Linh Miêu — `hu_khong_linh_mieu`
**Identity:** 虛空靈貓 · normal/yeu_thu/yeu_thu · native Mộc · R23.3 (Lv223). Source role berserker.
**Lore/source:** ORIGINAL: linh miêu Mộc tu linh; không đồng nhất U Minh Miêu hay dị thú 讙. Hư Không không cấp dịch chuyển bất tử.
**Morphology:** Mèo dài1.45 cao.85 radius.41, vằn ngọc, đuôi lá; chân luôn chạm nav.
**Ecology:** Tinh Hà Thần Vực vùng gốc cây/đá; đơn độc, rình kẻ tách đội.
**Current direct location:** Tinh Hà Thần Vực hunt_r23 R23.3 (Lv223).
**Separate leader:** none.
**Logical candidate camp keys:** hunt_r23/c01/1; hunt_r23/c01/2; hunt_r23/c02/1; hunt_r23/c02/2; hunt_r23/c03/1; hunt_r23/c03/2; hunt_r23/c04/1; hunt_r23/c04/2; hunt_r23/c05/1; hunt_r23/c05/2; hunt_r23/c06/1; hunt_r23/c06/2; hunt_r23/c07/1; hunt_r23/c07/2; hunt_r23/c08/1; hunt_r23/c08/2; hunt_r23/c09/1; hunt_r23/c09/2; hunt_r23/c10/1; hunt_r23/c10/2.
**MIV02 floor candidate:** 2:25%, 3:50%, 4:25% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Mộc85%, Phong miêu Phong15%. Signature Mộc→Phong, mark giữ, vệt lá thành gió; basic physical. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Tinh Hà Thần Vực | R23.3 (Lv223) | 11932765/1497992/923193 | 13364697/1587872/969353 | 15035284/1677751/1015513 | 16944526/1767631/1070904 | 19092424/1872490/1126296 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 0.92 | 0.92 | 1.32 |
| attack_speed | -0.14 | -0.14 | 0.08 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.03 | 0.03 | 0.08 |
| crit_damage | 1.6 | 1.6 | 1.7 |
| crit_resistance | 0.02 | 0.02 | 0.025 |
| defense_penetration | 0 | 0 | 0.045 |
| effect_hit | 0 | 0 | 0.05 |
| effect_resistance | 0.03 | 0.03 | 0.045 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 0% |
| Mộc (wood) | 15% | 15% | 30% |
| Thủy (water) | 0% | 0% | 5% |
| Hỏa (fire) | 0% | 0% | 0% |
| Thổ (earth) | 0% | 0% | 5% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 15% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 0% | 0% | 0% |

**Typed bonuses NEW pp (all immunity false):** stun 5; root 5; slow 16; freeze 0; silence 0; poison 8; burn 0; knockback 5; taunt 0; mark 0; defense_down 0; attack_down 0. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 6.5/13/3.5/0/0/0; Ưu tiên target không ally R2.5, fallback hợp lệ, lướt tối đa3.5 ô; HP≤15% rút một lần/life có đường.
**Basic exact ref** `tmb.monster.skill.hu_khong_linh_mieu.basic`: reach 1.8 ô, base interval 1.85s, proposed effective 1.712963s, windup 0.32s recovery 0.38s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.hu_khong_linh_mieu.signature`: Linh Miêu Ảnh Phốc, đơn tầm6, lướt3.5 ô hợp lệ, coefficient 1.65 ATK, windup base 0.95s, CD base 10s, recovery 0.5s. Mộc; mark riêng+12%/3s p80%; one contact, không clone/iframe.
**Trait:** Thường không phase, không chín mạng. Không dùng mark cho mọi ally.
**Counter/art:** Kim khắc Mộc, bảo hộ sườn và mục tiêu yếu; lá ảnh kéo theo đường thật. (design only).
**Reward source:** Tinh Hà Thần Vực: tmb.monster.material.r23.essence ×1 (15%); tmb.monster.material.r23.bone ×1 (35%); finite settlement/gear/commission sources separate, no new reward. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Thái Dương Kim Ô — `thai_duong_kim_o`
**Identity:** 太陽金烏 · elite/linh_thu/than_thu · native Kim · R23.10 (Lv230). Source role ranged_attacker.
**Lore/source:** MOTIF S1: Hoài Nam Tử Tinh Thần Huấn mô tả quạ trong mặt trời; Đại Hoang Đông Kinh mô tả mặt trời được quạ chở. Chọn ba chân theo hình tượng truyền thống, không nói bản văn này định hệ Kim hay ba chân. Linh thú biểu trưng, không chính mặt trời.
**Morphology:** Quạ đen ánh vàng, ba chân là silhouette mỹ thuật, sải2.9 thân1.45 radius.46; một actor.
**Ecology:** Tinh Hà Thần Vực đài sáng; tuần tra vùng cao theo nav mặt đất, không đốt công trình; R24 cross-band candidate HOLD.
**Current direct location:** HOLD direct ordinary/elite.
**Separate leader:** hunt_r23/c10/leader/thai_duong_kim_o R23.10 (Lv230).
**Logical candidate camp keys:** hunt_r23/c08/1; hunt_r23/c08/2; hunt_r23/c09/1; hunt_r23/c09/2; hunt_r23/c10/1; hunt_r23/c10/2; hunt_r24/c08/1 CROSS HOLD; hunt_r24/c08/2 CROSS HOLD; hunt_r24/c09/1 CROSS HOLD; hunt_r24/c09/2 CROSS HOLD; hunt_r24/c10/1 CROSS HOLD; hunt_r24/c10/2 CROSS HOLD.
**MIV02 floor candidate:** 8:10%, 9:30%, 10:60% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Kim85%, Nhật diễm Hỏa15%. Basic và Nhật Mang/trait Kim→Hỏa, tên hiển thị Nhật Diễm Mang, shred giữ, lông hỏa vàng; không thêm burn tự động. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R23.10 (Lv230) | 17170681/2153237/1488114 | 19231163/2282431/1562519 | 21635058/2411625/1636925 | 24382367/2540819/1726212 | 27473090/2691546/1815499 |
| SOURCE leader hunt_r23/c10/leader/thai_duong_kim_o | R23.10 (Lv230) | 44516581/2251111/1623397 | 49858570/2386178/1704567 | 56090892/2521245/1785736 | 63213545/2656311/1883140 | 71226529/2813889/1980544 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | HOLD | 0.92 | 1.18 |
| attack_speed | HOLD | 0 | 0.05 |
| cast_speed | HOLD | 0 | 0.08 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.06 | 0.07 |
| crit_damage | HOLD | 1.6 | 1.65 |
| crit_resistance | HOLD | 0.08 | 0.06 |
| defense_penetration | HOLD | 0 | 0.06 |
| effect_hit | HOLD | 0 | 0.1 |
| effect_resistance | HOLD | 0.12 | 0.1 |
| damage_reduction | HOLD | 0 | 0 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | HOLD | 22% | 34% |
| Mộc (wood) | HOLD | 0% | 0% |
| Thủy (water) | HOLD | 0% | 0% |
| Hỏa (fire) | HOLD | 0% | 16% |
| Thổ (earth) | HOLD | 0% | 0% |
| Lôi (lightning) | HOLD | 0% | 0% |
| Phong (wind) | HOLD | 0% | 10% |
| Băng (ice) | HOLD | 0% | 0% |
| Dương (yang) | HOLD | 0% | 12% |
| Âm (nether) | HOLD | 0% | 0% |

**Typed bonuses NEW pp (all immunity false):** stun 6; root 5; slow 22; freeze 0; silence 10; poison 5; burn 18; knockback 5; taunt 0; mark 0; defense_down 0; attack_down 0. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 7.2/13/3.5/0/0/0; Giữ5–6 ô, ưu tiên target DEF cao đã nhận biết qua nguồn công khai/ước lượng từ đòn thực; chốt dải, không flight bypass.
**Basic exact ref** `tmb.monster.skill.thai_duong_kim_o.basic`: reach 4.8 ô, base interval 2.2s, proposed effective 2.095238s, windup 0.46s recovery 0.45s ratio 0.95 metal; one contact.
**Signature exact ref** `tmb.monster.skill.thai_duong_kim_o.signature`: Kim Ô Nhật Mang, dải7×1.6 hướng khóa, coefficient 1.7 ATK, windup base 1.3s, CD base 11s, recovery 0.55s. Kim; shared shred18% DEF/3s p80%; all eligible, không auto xuyên toàn map.
**Trait:** 50% HP một lần/life: báo1.4s, dải6×1.6, 1.4 ATK Kim, shred20%/3s p80%, recovery .6; leader riêng; ba chân không cấp 3 hits.
**Counter/art:** Hỏa khắc Kim (hệ gốc), Thủy khắc biến thể Hỏa nếu duyệt; né dải, áp sát; quạ chụm cánh, nhật mang có đường biên. (design only).
**Reward source:** HOLD direct, no ordinary/elite drop authorization. Separate leader hunt_r23/c10/leader/thai_duong_kim_o: source blueprint 6%, phase 45% attack_speed 12%/6s, signature authored field. Not ordinary/elite activation; no copied rate. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Hỗn Độn Hung Thú — `hon_don_hung_thu`
**Identity:** 混沌凶獸 · normal/yeu_thu/di_thu · native Dương · R24.10 (Lv240). Source role fighter.
**Lore/source:** MOTIF S2: Tây Sơn Kinh Đế Giang như túi vàng, đỏ lửa, sáu chân bốn cánh, không mặt, biết ca múa. Chọn hình thể phỏng theo, không đồng nhất Đế Giang hay Hỗn Độn của Trang Tử và không suy rằng Đế Giang ác.
**Morphology:** Thân tròn nặng, sáu chân bốn cánh nhỏ và lõi quang, dài2.35 cao1.45 radius.69; hướng trước biểu diễn bằng tư thế/cánh.
**Ecology:** Thiên Quân Cấm Uyên ranh vực, bảo vệ vùng linh khí, không tác động pháp tắc toàn thế giới.
**Current direct location:** Thiên Quân Cấm Uyên hunt_r24 R24.10 (Lv240).
**Separate leader:** hunt_r24/c10/leader/hon_don_hung_thu R24.10 (Lv240).
**Logical candidate camp keys:** hunt_r24/c01/1; hunt_r24/c01/2; hunt_r24/c02/1; hunt_r24/c02/2; hunt_r24/c03/1; hunt_r24/c03/2; hunt_r24/c04/1; hunt_r24/c04/2; hunt_r24/c05/1; hunt_r24/c05/2; hunt_r24/c06/1; hunt_r24/c06/2; hunt_r24/c07/1; hunt_r24/c07/2; hunt_r24/c08/1; hunt_r24/c08/2; hunt_r24/c09/1; hunt_r24/c09/2; hunt_r24/c10/1; hunt_r24/c10/2.
**MIV02 floor candidate:** 8:10%, 9:30%, 10:60% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Dương85%, U hỗn Âm15%. Nộ Chấn Dương→Âm, knockback giữ; lõi quang tím tối; basic physical. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Thiên Quân Cấm Uyên | R24.10 (Lv240) | 29396887/3166525/2740388 | 32924514/3356516/2877407 | 37040078/3546508/3014427 | 41743580/3736499/3178850 | 47035020/3958156/3343273 |
| SOURCE leader hunt_r24/c10/leader/hon_don_hung_thu | R24.10 (Lv240) | 102889106/3641503/3288465 | 115235798/3859994/3452889 | 129640273/4078484/3617312 | 146102530/4296974/3814620 | 164622569/4551879/4011928 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 1.4 | 1.4 | 1.05 |
| attack_speed | -0.07 | -0.07 | -0.05 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.045 | 0.045 | 0.055 |
| crit_damage | 1.7 | 1.7 | 1.65 |
| crit_resistance | 0.02 | 0.02 | 0.06 |
| defense_penetration | 0 | 0 | 0.02 |
| effect_hit | 0 | 0 | 0.05 |
| effect_resistance | 0.03 | 0.03 | 0.08 |
| damage_reduction | 0 | 0 | 0.04 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0.02 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 5% |
| Mộc (wood) | 0% | 0% | 0% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 0% | 0% | 10% |
| Thổ (earth) | 0% | 0% | 10% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 0% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 15% | 15% | 30% |
| Âm (nether) | 0% | 0% | 8% |

**Typed bonuses NEW pp (all immunity false):** stun 18; root 12; slow 15; freeze 10; silence 10; poison 18; burn 8; knockback 32; taunt 12; mark 8; defense_down 0; attack_down 8. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 5.8/12/3/0/0/0; Chọn hướng quạt nhiều mục tiêu, khóa hướng từ chân trụ; không rút theo HP, không immunity vì không mặt.
**Basic exact ref** `tmb.monster.skill.hon_don_hung_thu.basic`: reach 2.35 ô, base interval 2.15s, proposed effective 2.263158s, windup 0.52s recovery 0.5s ratio 1.1 physical; one contact.
**Signature exact ref** `tmb.monster.skill.hon_don_hung_thu.signature`: Hỗn Độn Nộ Chấn, quạt150° R4.5 khóa hướng, coefficient 1.75 ATK, windup base 1.3s, CD base 12s, recovery 0.6s. Dương; đẩy1.2 ô p80%, all eligible, không thêm va tường.
**Trait:** Thường không phase; leader R24 riêng. Sáu chân/bốn cánh không cấp hit phụ hay quyền bay.
**Counter/art:** Đứng sườn, giữ đường lùi, Dương neutral; thân co, cánh quạt phát quang biên rõ. (design only).
**Reward source:** Thiên Quân Cấm Uyên: tmb.monster.material.r24.essence ×1 (15%); tmb.monster.material.r24.bone ×1 (35%); finite settlement/gear/commission sources separate, no new reward. Separate leader hunt_r24/c10/leader/hon_don_hung_thu: source blueprint 6%, phase 45% attack_speed 12%/6s, signature control field only. Not ordinary/elite activation; no copied rate. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Vạn Cốt Huyết Hổ — `van_cot_huyet_ho`
**Identity:** 萬骨血虎 · elite/yeu_thu/yeu_thu · native Thổ · R25.9 (Lv249). Source role assassin.
**Lore/source:** ORIGINAL: hổ huyết cốt tu tiên; không đồng nhất Bạch Hổ Tứ Thần hay hổ thần cổ thư.
**Morphology:** Hổ xương đỏ, bờm cốt, dài2.05 cao1.2 radius.57.
**Ecology:** Thần Vương Chiến Địa bãi cốt; phục kích đơn độc; candidate R26 cross-band HOLD.
**Current direct location:** HOLD direct ordinary/elite.
**Separate leader:** hunt_r25/c10/leader/van_cot_huyet_ho R25.9 (Lv249).
**Logical candidate camp keys:** hunt_r25/c08/1; hunt_r25/c08/2; hunt_r25/c09/1; hunt_r25/c09/2; hunt_r25/c10/1; hunt_r25/c10/2; hunt_r26/c08/1 CROSS HOLD; hunt_r26/c08/2 CROSS HOLD; hunt_r26/c09/1 CROSS HOLD; hunt_r26/c09/2 CROSS HOLD; hunt_r26/c10/1 CROSS HOLD; hunt_r26/c10/2 CROSS HOLD.
**MIV02 floor candidate:** 8:25%, 9:50%, 10:25% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Thổ85%, U cốt hổ Âm15%. Liệp Sát/trait Thổ→Âm, heal/mark giữ, cốt khí tím đen; basic physical. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R25.9 (Lv249) | 29481252/6521512/2370568 | 33019002/6912803/2489097 | 37146377/7304094/2607625 | 41863377/7695385/2749859 | 47170003/8151891/2892094 |
| SOURCE leader hunt_r25/c10/leader/van_cot_huyet_ho | R25.9 (Lv249) | 76432874/6817945/2586075 | 85604819/7227022/2715378 | 96305422/7636098/2844682 | 108534682/8045175/2999847 | 122292599/8522431/3155011 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | HOLD | 1.16 | 1.24 |
| attack_speed | HOLD | 0 | 0.06 |
| cast_speed | HOLD | 0 | 0 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.06 | 0.085 |
| crit_damage | HOLD | 1.5 | 1.7 |
| crit_resistance | HOLD | 0.08 | 0.055 |
| defense_penetration | HOLD | 0.04 | 0.055 |
| effect_hit | HOLD | 0 | 0.075 |
| effect_resistance | HOLD | 0.12 | 0.1 |
| damage_reduction | HOLD | 0 | 0 |
| lifesteal | HOLD | 0 | 0.025 |
| lifesteal_reduction | HOLD | 0 | 0.02 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | HOLD | 0% | 8% |
| Mộc (wood) | HOLD | 0% | 0% |
| Thủy (water) | HOLD | 0% | 0% |
| Hỏa (fire) | HOLD | 0% | 6% |
| Thổ (earth) | HOLD | 22% | 30% |
| Lôi (lightning) | HOLD | 0% | 0% |
| Phong (wind) | HOLD | 0% | 0% |
| Băng (ice) | HOLD | 0% | 0% |
| Dương (yang) | HOLD | 0% | 0% |
| Âm (nether) | HOLD | 0% | 14% |

**Typed bonuses NEW pp (all immunity false):** stun 12; root 8; slow 16; freeze 5; silence 5; poison 20; burn 8; knockback 14; taunt 5; mark 5; defense_down 0; attack_down 0. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 7/13/3.5/0/0/0; Chọn địch vừa nhận dmg thực trong tầm6, fallback target gần, lướt tối đa3 ô; không xuyên tường, rút HP≤12% nếu path một lần/life.
**Basic exact ref** `tmb.monster.skill.van_cot_huyet_ho.basic`: reach 2 ô, base interval 1.95s, proposed effective 1.839623s, windup 0.37s recovery 0.43s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.van_cot_huyet_ho.signature`: Huyết Hổ Liệp Sát, đơn tầm6 lướt tối đa3 ô, coefficient 1.8 ATK, windup base 1.1s, CD base 11s, recovery 0.5s. Thổ; heal20% HP loss thực ≤missingHP, mark riêng+12%/3s p75%, độc lập với heal; no double lifesteal root.
**Trait:** 45% HP một lần/life: báo1.2s, đơn tầm5, 1.35 ATK Thổ, heal15% loss thực, recovery .55; leader riêng.
**Counter/art:** Mộc khắc Thổ, bảo vệ target vừa trúng đòn, giảm hồi nếu có; móng xương đỏ, luồng hút máu thật. (design only).
**Reward source:** HOLD direct, no ordinary/elite drop authorization. Separate leader hunt_r25/c10/leader/van_cot_huyet_ho: source blueprint 6%, phase 45% attack_speed 12%/6s, signature authored field. Not ordinary/elite activation; no copied rate. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Cửu U Yêu Tôn — `cuu_u_yeu_ton`
**Identity:** 九幽妖尊 · normal/yeu_thu/yeu_nhan · native Kim · R25.9 (Lv249). Source role berserker.
**Lore/source:** ORIGINAL: yêu nhân Cửu U, danh hiệu Yêu Tôn chỉ lore, normal nguồn.
**Morphology:** Yêu nhân kim giáp, đao dài, cao1.7 radius.46; pháp văn âm chỉ trang trí.
**Ecology:** Thần Vương Chiến Địa lối thạch đạo, tuần tra đơn lẻ, không gọi yêu quân.
**Current direct location:** Thần Vương Chiến Địa hunt_r25 R25.9 (Lv249).
**Separate leader:** none.
**Logical candidate camp keys:** hunt_r25/c01/1; hunt_r25/c01/2; hunt_r25/c02/1; hunt_r25/c02/2; hunt_r25/c03/1; hunt_r25/c03/2; hunt_r25/c04/1; hunt_r25/c04/2; hunt_r25/c05/1; hunt_r25/c05/2; hunt_r25/c06/1; hunt_r25/c06/2; hunt_r25/c07/1; hunt_r25/c07/2; hunt_r25/c08/1; hunt_r25/c08/2; hunt_r25/c09/1; hunt_r25/c09/2; hunt_r25/c10/1; hunt_r25/c10/2.
**MIV02 floor candidate:** 8:25%, 9:50%, 10:25% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Kim85%, U kim Âm15%. Kim Trảm Kim→Âm, tên U Trảm, pen giữ; basic physical. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Thần Vương Chiến Địa | R25.9 (Lv249) | 41664537/4869685/2713782 | 46664281/5161866/2849471 | 52497316/5454047/2985160 | 59163642/5746228/3147987 | 66663259/6087106/3310814 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 1.04 | 1.04 | 1.11 |
| attack_speed | -0.14 | -0.14 | 0.05 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.03 | 0.03 | 0.07 |
| crit_damage | 1.7 | 1.7 | 1.65 |
| crit_resistance | 0.02 | 0.02 | 0.035 |
| defense_penetration | 0 | 0 | 0.065 |
| effect_hit | 0 | 0 | 0.06 |
| effect_resistance | 0.03 | 0.03 | 0.05 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 15% | 15% | 28% |
| Mộc (wood) | 0% | 0% | 0% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 0% | 0% | 0% |
| Thổ (earth) | 0% | 0% | 6% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 0% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 0% | 0% | 12% |

**Typed bonuses NEW pp (all immunity false):** stun 12; root 8; slow 15; freeze 5; silence 8; poison 10; burn 0; knockback 12; taunt 8; mark 0; defense_down 0; attack_down 5. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 6.2/12/3/0/0/0; Chọn dải trước mặt đông địch, giữ khoảng2–3 ô, chốt hướng, không rút theo HP.
**Basic exact ref** `tmb.monster.skill.cuu_u_yeu_ton.basic`: reach 2.1 ô, base interval 1.9s, proposed effective 1.809524s, windup 0.42s recovery 0.43s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.cuu_u_yeu_ton.signature`: Cửu U Kim Trảm, dải6×1.6 hướng khóa, coefficient 1.7 ATK, windup base 1.15s, CD base 11s, recovery 0.5s. Kim; private pen20%, max với base pen, all eligible one contact.
**Trait:** Thường không phase, không tạo clone kiếm.
**Counter/art:** Hỏa khắc Kim; né dải/đánh sườn; đường đao kim sắc rõ. (design only).
**Reward source:** Thần Vương Chiến Địa: tmb.monster.material.r25.essence ×1 (15%); tmb.monster.material.r25.bone ×1 (35%); finite settlement/gear/commission sources separate, no new reward. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Hư Không Yêu Liên — `hu_khong_yeu_lien`
**Identity:** 虛空妖蓮 · normal/yeu_thuc/moc_yeu · native Mộc · R26.4 (Lv254). Source role caster.
**Lore/source:** ORIGINAL: hoa sen hóa yêu trong tu tiên; không đồng nhất biểu tượng tôn giáo/đối tượng thờ. Race yêu thực giữ nguyên.
**Morphology:** Sen lớn có thân rễ di động, cánh tím xanh, cao1.45 radius.53, không đặt thêm cây actor.
**Ecology:** Hỗn Nguyên Thần Hải vùng ẩm đá; rễ bò trên nav, giữ tầm, không sinh hoa theo DoT.
**Current direct location:** Hỗn Nguyên Thần Hải hunt_r26 R26.4 (Lv254).
**Separate leader:** hunt_r26/c10/leader/hu_khong_yeu_lien R26.4 (Lv254).
**Logical candidate camp keys:** hunt_r26/c01/1; hunt_r26/c02/2; hunt_r26/c03/1; hunt_r26/c04/2; hunt_r26/c05/1; hunt_r26/c06/2; hunt_r26/c07/1; hunt_r26/c08/2; hunt_r26/c09/1; hunt_r26/c10/2.
**MIV02 floor candidate:** 3:25%, 4:50%, 5:25% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Mộc85%, Thủy liên Thủy15%. Basic và Tỏa Mạch Mộc→Thủy, root giữ, cánh sen nước. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Hỗn Nguyên Thần Hải | R26.4 (Lv254) | 35444469/8766945/3067310 | 39697805/9292962/3220675 | 44660030/9818979/3374041 | 50331145/10344996/3558079 | 56711150/10958682/3742118 |
| SOURCE leader hunt_r26/c10/leader/hu_khong_yeu_lien | R26.4 (Lv254) | 124055640/10081987/3680772 | 138942317/10686906/3864810 | 156310107/11291826/4048849 | 176159009/11896745/4269695 | 198489024/12602484/4490542 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 0.8 | 0.8 | 0.82 |
| attack_speed | 0 | 0 | -0.07 |
| cast_speed | 0 | 0 | 0.13 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.06 | 0.06 | 0.045 |
| crit_damage | 1.5 | 1.5 | 1.6 |
| crit_resistance | 0.02 | 0.02 | 0.04 |
| defense_penetration | 0 | 0 | 0 |
| effect_hit | 0 | 0 | 0.12 |
| effect_resistance | 0.03 | 0.03 | 0.07 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 0% |
| Mộc (wood) | 15% | 15% | 32% |
| Thủy (water) | 0% | 0% | 13% |
| Hỏa (fire) | 0% | 0% | 0% |
| Thổ (earth) | 0% | 0% | 5% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 0% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 0% | 0% | 8% |

**Typed bonuses NEW pp (all immunity false):** stun 10; root 22; slow 15; freeze 8; silence 10; poison 15; burn 0; knockback 20; taunt 5; mark 5; defense_down 0; attack_down 0. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 6.5/11/2.5/0/0/0; Giữ4–5 ô, chọn cụm tầm7, nếu sát<2.5 ô lùi1 ô theo đường hợp lệ; không teleport.
**Basic exact ref** `tmb.monster.skill.hu_khong_yeu_lien.basic`: reach 4.8 ô, base interval 2.35s, proposed effective 2.526882s, windup 0.5s recovery 0.45s ratio 0.9 wood; one contact.
**Signature exact ref** `tmb.monster.skill.hu_khong_yeu_lien.signature`: Yêu Liên Tỏa Mạch, vòng R3 tâm tầm7, coefficient 1.35 ATK, windup base 1.4s, CD base 12s, recovery 0.6s. Mộc; root1s p80%, chỉ movement, all eligible, không kéo ngược pháp lực hoặc mana.
**Trait:** Thường không phase; leader R26 riêng. Không triệu hồi hoa con.
**Counter/art:** Kim khắc Mộc, rời vòng trước root, áp sát khi hồi; sen mở đúng tâm. (design only).
**Reward source:** Hỗn Nguyên Thần Hải: tmb.monster.material.r26.essence ×1 (35%); finite settlement/gear/commission sources separate, no new reward. Separate leader hunt_r26/c10/leader/hu_khong_yeu_lien: source blueprint 6%, phase 45% attack_speed 12%/6s, signature control field only. Not ordinary/elite activation; no copied rate. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Cửu U Huyết Hạt — `cuu_u_huyet_hat`
**Identity:** 九幽血蠍 · normal/yeu_thu/trung_yeu · native Thổ · R26.6 (Lv256). Source role pack_leader.
**Lore/source:** ORIGINAL: yêu hạt, motif bọ cạp có đuôi độc, không gán tên cổ thư; độc không phải nguyên tố thứ11.
**Morphology:** Bọ cạp giáp cốt, đuôi đỏ dài, thân1.6 radius.55; càng/đuôi không actor.
**Ecology:** Hỗn Nguyên Thần Hải rìa cát đá và hang; săn đơn/cặp nếu sẵn, không gọi bầy.
**Current direct location:** Hỗn Nguyên Thần Hải hunt_r26 R26.6 (Lv256).
**Separate leader:** none.
**Logical candidate camp keys:** hunt_r26/c01/2; hunt_r26/c02/1; hunt_r26/c03/2; hunt_r26/c04/1; hunt_r26/c05/2; hunt_r26/c06/1; hunt_r26/c07/2; hunt_r26/c08/1; hunt_r26/c09/2; hunt_r26/c10/1.
**MIV02 floor candidate:** 5:25%, 6:50%, 7:25% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Thổ85%, U độc Âm15%. Direct/poison packet Thổ→Âm, cùng poison budget; không đổi thành damage độc riêng. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Hỗn Nguyên Thần Hải | R26.6 (Lv256) | 57248213/6845427/4609988 | 64117999/7256153/4840487 | 72132748/7666879/5070986 | 81292463/8077604/5347586 | 91597141/8556784/5624185 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 0.8 | 0.8 | 1.03 |
| attack_speed | 0 | 0 | -0.05 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.06 | 0.06 | 0.06 |
| crit_damage | 1.5 | 1.5 | 1.6 |
| crit_resistance | 0.02 | 0.02 | 0.035 |
| defense_penetration | 0 | 0 | 0.025 |
| effect_hit | 0 | 0 | 0.09 |
| effect_resistance | 0.03 | 0.03 | 0.05 |
| damage_reduction | 0 | 0 | 0.02 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0.02 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 5% |
| Mộc (wood) | 0% | 0% | 0% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 0% | 0% | 0% |
| Thổ (earth) | 15% | 15% | 28% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 0% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 0% | 0% | 12% |

**Typed bonuses NEW pp (all immunity false):** stun 10; root 10; slow 12; freeze 5; silence 5; poison 35; burn 0; knockback 18; taunt 8; mark 0; defense_down 0; attack_down 5. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 5.8/11/2.8/0/0/0; Quét hướng trước mặt, giữ đường rút; HP≤15% rút một lần/life có path; không spawn phụ. Role nguồn pack_leader chỉ tham chiếu, signature không cấp buff bầy.
**Basic exact ref** `tmb.monster.skill.cuu_u_huyet_hat.basic`: reach 1.95 ô, base interval 2.1s, proposed effective 2.210526s, windup 0.42s recovery 0.45s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.cuu_u_huyet_hat.signature`: Huyết Hạt Độc Vĩ, quạt100° R4 hướng khóa, coefficient 1.35 ATK, windup base 1s, CD base 10s, recovery 0.5s. Thổ; poison tổng .65 ATK/4s p80%, 4×.1625, snapshot same-source refresh; one hit/gen.
**Trait:** Thường không phase, không gọi bầy hay tăng độc vô hạn.
**Counter/art:** Mộc khắc Thổ, đánh sườn sau quét, giải độc hợp lệ; đuôi cong báo hướng, vệt độc ngắn. (design only).
**Reward source:** Hỗn Nguyên Thần Hải: tmb.monster.material.r26.bone ×1 (35%); finite settlement/gear/commission sources separate, no new reward. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Diệt Giới Ma Sư — `diet_gioi_ma_su`
**Identity:** 滅界魔獅 · normal/yeu_thu/yeu_thu · native Âm · R27.8 (Lv268). Source role berserker.
**Lore/source:** ORIGINAL: ma sư hung thú tu tiên, không gán sư tử thần thoại. Tên Diệt Giới không cho quyền hủy bản đồ.
**Morphology:** Sư tử đen bờm ma khí, dài2.15 cao1.3 radius.59.
**Ecology:** Thần Đế Cổ Mộ ngoài lăng, trấn lãnh địa, không phá công trình.
**Current direct location:** Thần Đế Cổ Mộ hunt_r27 R27.8 (Lv268).
**Separate leader:** none.
**Logical candidate camp keys:** hunt_r27/c01/1; hunt_r27/c01/2; hunt_r27/c02/1; hunt_r27/c02/2; hunt_r27/c03/1; hunt_r27/c03/2; hunt_r27/c04/1; hunt_r27/c04/2; hunt_r27/c05/1; hunt_r27/c05/2; hunt_r27/c06/1; hunt_r27/c06/2; hunt_r27/c07/1; hunt_r27/c07/2; hunt_r27/c08/1; hunt_r27/c08/2; hunt_r27/c09/1; hunt_r27/c09/2; hunt_r27/c10/1; hunt_r27/c10/2.
**MIV02 floor candidate:** 7:25%, 8:50%, 9:25% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Âm85%, Ma diễm Hỏa15%. Ma Hống Âm→Hỏa, giảm ATK giữ; không tự burn. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Thần Đế Cổ Mộ | R27.8 (Lv268) | 94937815/12871569/8692084 | 106330353/13643863/9126689 | 119621647/14416157/9561293 | 134811698/15188451/10082818 | 151900504/16089461/10604343 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 0.8 | 0.8 | 1.13 |
| attack_speed | -0.14 | -0.14 | 0.04 |
| cast_speed | 0 | 0 | 0 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.03 | 0.03 | 0.075 |
| crit_damage | 1.5 | 1.5 | 1.65 |
| crit_resistance | 0.02 | 0.02 | 0.04 |
| defense_penetration | 0 | 0 | 0.04 |
| effect_hit | 0 | 0 | 0.065 |
| effect_resistance | 0.03 | 0.03 | 0.05 |
| damage_reduction | 0 | 0 | 0.02 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 5% |
| Mộc (wood) | 0% | 0% | 0% |
| Thủy (water) | 0% | 0% | 0% |
| Hỏa (fire) | 0% | 0% | 8% |
| Thổ (earth) | 0% | 0% | 5% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 8% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 0% | 0% | 0% |
| Âm (nether) | 15% | 15% | 29% |

**Typed bonuses NEW pp (all immunity false):** stun 13; root 8; slow 16; freeze 5; silence 8; poison 10; burn 5; knockback 18; taunt 8; mark 5; defense_down 0; attack_down 10. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 6.5/13/3.5/0/0/0; Chọn quạt đông địch, không tracking khi gầm, không rút theo HP.
**Basic exact ref** `tmb.monster.skill.diet_gioi_ma_su.basic`: reach 2.25 ô, base interval 1.95s, proposed effective 1.875s, windup 0.4s recovery 0.45s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.diet_gioi_ma_su.signature`: Diệt Giới Ma Hống, quạt120° R5, coefficient 1.7 ATK, windup base 1.25s, CD base 11s, recovery 0.55s. Âm; giảm ATK12%/3s p80%; cùng category mạnh hơn, không fear tự động.
**Trait:** Thường không phase, không gây sát thương môi trường.
**Counter/art:** Phân tán, đứng sườn/xa, Âm trung tính; bờm dựng, sóng ma hống biên cố định. (design only).
**Reward source:** Thần Đế Cổ Mộ: tmb.monster.material.r27.essence ×1 (15%); tmb.monster.material.r27.bone ×1 (35%); finite settlement/gear/commission sources separate, no new reward. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Thái Cổ Cơ Hoàng — `thai_co_co_hoang`
**Identity:** 太古機皇 · elite/linh_thu/khoi_loi · native Thổ · R27.10 (Lv270). Source role berserker.
**Lore/source:** ORIGINAL: cơ quan khôi lỗi cổ, lõi trận pháp không sinh vật cổ thư. Danh xưng không đổi elite thành Boss.
**Morphology:** Khôi lỗi thạch-kim, nòng pháp khí hợp thân, cao2.05 radius.61; một actor và HP.
**Ecology:** Thần Đế Cổ Mộ sân cơ quan, giữ cổng; không tiêu nguyên liệu nghề, không sinh robot.
**Current direct location:** HOLD direct ordinary/elite.
**Separate leader:** hunt_r27/c10/leader/thai_co_co_hoang R27.10 (Lv270).
**Logical candidate camp keys:** hunt_r27/c08/1; hunt_r27/c08/2; hunt_r27/c09/1; hunt_r27/c09/2; hunt_r27/c10/1; hunt_r27/c10/2.
**MIV02 floor candidate:** 8:10%, 9:30%, 10:60% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Thổ85%, Kim cơ Kim15%. Basic và Trọng Pháo/trait Thổ→Kim, shred giữ, pháp đạn kim; không thêm pen. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R27.10 (Lv270) | 157726781/17023791/9257244 | 176653995/18045219/9720106 | 198735744/19066646/10182968 | 223972029/20088074/10738403 | 252362850/21279739/11293837 |
| SOURCE leader hunt_r27/c10/leader/thai_co_co_hoang | R27.10 (Lv270) | 408921284/17797600/10098811 | 457991838/18865456/10603752 | 515240818/19933312/11108692 | 580668223/21001168/11714621 | 654274055/22247000/12320550 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | HOLD | 1.4 | 0.82 |
| attack_speed | HOLD | 0 | -0.08 |
| cast_speed | HOLD | 0 | 0.06 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.06 | 0.055 |
| crit_damage | HOLD | 1.7 | 1.65 |
| crit_resistance | HOLD | 0.08 | 0.1 |
| defense_penetration | HOLD | 0 | 0.04 |
| effect_hit | HOLD | 0 | 0.1 |
| effect_resistance | HOLD | 0.12 | 0.13 |
| damage_reduction | HOLD | 0 | 0.05 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0.04 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | HOLD | 0% | 15% |
| Mộc (wood) | HOLD | 0% | 0% |
| Thủy (water) | HOLD | 0% | 0% |
| Hỏa (fire) | HOLD | 0% | 6% |
| Thổ (earth) | HOLD | 22% | 36% |
| Lôi (lightning) | HOLD | 0% | 5% |
| Phong (wind) | HOLD | 0% | 0% |
| Băng (ice) | HOLD | 0% | 0% |
| Dương (yang) | HOLD | 0% | 0% |
| Âm (nether) | HOLD | 0% | 0% |

**Typed bonuses NEW pp (all immunity false):** stun 24; root 18; slow 18; freeze 10; silence 10; poison 25; burn 8; knockback 38; taunt 12; mark 8; defense_down 0; attack_down 10. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 7/13/2.6/0/0/0; Giữ5–6 ô, chốt dải tầm8 có LOS; cận<2.5 ô lùi1 ô nếu path. Không bay/vượt tường.
**Basic exact ref** `tmb.monster.skill.thai_co_co_hoang.basic`: reach 5.2 ô, base interval 2.55s, proposed effective 2.771739s, windup 0.55s recovery 0.55s ratio 1 earth; one contact.
**Signature exact ref** `tmb.monster.skill.thai_co_co_hoang.signature`: Cơ Hoàng Trọng Pháo, dải8×1.6 hướng khóa, coefficient 1.9 ATK, windup base 1.5s, CD base 13s, recovery 0.65s. Thổ; shared shred20%/3s p80%, one/gen; không damage nổ ngoài dải.
**Trait:** 50% HP một lần/life: báo1.6s dải7×1.6, 1.45 ATK Thổ, shred22%/3s p80%, recovery .7; leader riêng, không bắn vô hạn.
**Counter/art:** Mộc khắc Thổ, né đường pháo, áp sát khi hồi; nòng tích lực, dải đất sáng rõ. (design only).
**Reward source:** HOLD direct, no ordinary/elite drop authorization. Separate leader hunt_r27/c10/leader/thai_co_co_hoang: source blueprint 6%, phase 45% attack_speed 12%/6s, signature control field only. Not ordinary/elite activation; no copied rate. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Hỗn Nguyên Lân Thú — `hon_nguyen_lan_thu`
**Identity:** 混元麟獸 · normal/yeu_thu/yeu_thu · native Mộc · R28.1 (Lv271). Source role guardian.
**Lore/source:** MOTIF S3: Nhĩ Nhã Lân có hình hươu, đuôi bò, một sừng; Nhĩ Nhã Dực nêu cả điềm lành và truyền thống hình dạng về sau. Game linh thú bảo hộ, không đồng nhất thần thú hoặc mặc định ác.
**Morphology:** Lân thú thân hươu giáp lá, một sừng lớn, đuôi bò, dài2.05 cao1.42 radius.58.
**Ecology:** Vô Tướng Thần Vực rừng linh và đài cổ; trung lập giữ lãnh địa/thử luyện; không mở thuần hóa.
**Current direct location:** Vô Tướng Thần Vực hunt_r28 R28.1 (Lv271).
**Separate leader:** none.
**Logical candidate camp keys:** hunt_r28/c01/1; hunt_r28/c01/2; hunt_r28/c02/1; hunt_r28/c02/2; hunt_r28/c03/1; hunt_r28/c03/2; hunt_r28/c04/1; hunt_r28/c04/2; hunt_r28/c05/1; hunt_r28/c05/2; hunt_r28/c06/1; hunt_r28/c06/2; hunt_r28/c07/1; hunt_r28/c07/2; hunt_r28/c08/1; hunt_r28/c08/2; hunt_r28/c09/1; hunt_r28/c09/2; hunt_r28/c10/1; hunt_r28/c10/2.
**MIV02 floor candidate:** 1:60%, 2:30%, 3:10% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Mộc85%, Địa lân Thổ15%. Affinity Mộc→Thổ, basic physical, shield không damage, giáp đá và tên Địa Giáp. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Vô Tướng Thần Vực | R28.1 (Lv271) | 203436066/10690030/25650634 | 227848393/11331432/26933166 | 256329443/11972833/28215698 | 288879213/12614235/29754736 | 325497705/13362537/31293774 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 0.92 | 0.92 | 0.92 |
| attack_speed | -0.07 | -0.07 | -0.08 |
| cast_speed | 0 | 0 | -0.02 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.045 | 0.045 | 0.045 |
| crit_damage | 1.6 | 1.6 | 1.6 |
| crit_resistance | 0.02 | 0.02 | 0.07 |
| defense_penetration | 0 | 0 | 0 |
| effect_hit | 0 | 0 | 0.04 |
| effect_resistance | 0.03 | 0.03 | 0.075 |
| damage_reduction | 0.04 | 0.04 | 0.055 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0.03 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 0% |
| Mộc (wood) | 15% | 15% | 35% |
| Thủy (water) | 0% | 0% | 10% |
| Hỏa (fire) | 0% | 0% | 0% |
| Thổ (earth) | 0% | 0% | 12% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 0% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 0% | 0% | 8% |
| Âm (nether) | 0% | 0% | 0% |

**Typed bonuses NEW pp (all immunity false):** stun 18; root 12; slow 18; freeze 8; silence 10; poison 12; burn 0; knockback 28; taunt 12; mark 5; defense_down 0; attack_down 8. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 5/11/2.6/0/0/0; Cố thủ, shield nếu forecast mất≥15% Hmax/3s hoặc loss≥12%/1s; không rút theo HP.
**Basic exact ref** `tmb.monster.skill.hon_nguyen_lan_thu.basic`: reach 2.2 ô, base interval 2.35s, proposed effective 2.554348s, windup 0.5s recovery 0.5s ratio 1 physical; one contact.
**Signature exact ref** `tmb.monster.skill.hon_nguyen_lan_thu.signature`: Hỗn Nguyên Mộc Giáp, self, coefficient 0 ATK, windup base 1s, CD base 12s, recovery 0.5s. Shield28% HPmax/3.5s p100% legal, max remaining cùng bucket, không DR thêm hoặc heal.
**Trait:** Thường không phase. Không cấp thần hộ mệnh bất tử.
**Counter/art:** Kim khắc Mộc, phá/chờ shield; lá giáp khép, HP/shield đọc được. (design only).
**Reward source:** Vô Tướng Thần Vực: tmb.monster.material.r28.essence ×1 (15%); tmb.monster.material.r28.bone ×1 (35%); finite settlement/gear/commission sources separate, no new reward. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Hỗn Độn Cổ Thụ — `hon_don_co_thu`
**Identity:** 混沌古樹 · elite/yeu_thuc/moc_yeu · native Mộc · R28.7 (Lv277). Source role caster.
**Lore/source:** MOTIF S4: Sơn Hải Kinh có các thần mộc như Phù Mộc, Kiến Mộc; cổ thụ hóa yêu là original, không phải chính cây trong văn bản và không tự bất tử.
**Morphology:** Cổ thụ rễ di động, tán lá tối, cao2.15 radius.70; rễ không actor/hitbox thưởng.
**Ecology:** Vô Tướng Thần Vực cổ lâm; giữ tầm, không tạo tài nguyên gỗ/kho hoặc cây con.
**Current direct location:** HOLD direct ordinary/elite.
**Separate leader:** hunt_r28/c10/leader/hon_don_co_thu R28.7 (Lv277).
**Logical candidate camp keys:** hunt_r28/c08/1; hunt_r28/c08/2; hunt_r28/c09/1; hunt_r28/c09/2; hunt_r28/c10/1; hunt_r28/c10/2.
**MIV02 floor candidate:** 6:25%, 7:50%, 8:25% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Mộc85%, Thạch mộc Thổ15%. Basic và Sinh Mạch/trait Mộc→Thổ, heal giữ, thân rễ đá; không thêm shield. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R28.7 (Lv277) | 142351419/28689339/10037600 | 159433589/30410700/10539480 | 179362788/32132060/11041360 | 202139015/33853420/11643616 | 227762271/35861674/12245872 |
| SOURCE leader hunt_r28/c10/leader/hon_don_co_thu | R28.7 (Lv277) | 369059235/29993400/10950109 | 413346343/31793004/11497615 | 465014636/33592608/12045120 | 524064113/35392212/12702127 | 590494776/37491750/13359133 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | HOLD | 0.92 | 0.72 |
| attack_speed | HOLD | 0.07 | -0.1 |
| cast_speed | HOLD | 0 | 0.06 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.075 | 0.045 |
| crit_damage | HOLD | 1.6 | 1.6 |
| crit_resistance | HOLD | 0.08 | 0.1 |
| defense_penetration | HOLD | 0 | 0 |
| effect_hit | HOLD | 0 | 0.1 |
| effect_resistance | HOLD | 0.12 | 0.14 |
| damage_reduction | HOLD | 0 | 0.04 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0.04 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | HOLD | 0% | 0% |
| Mộc (wood) | HOLD | 22% | 38% |
| Thủy (water) | HOLD | 0% | 12% |
| Hỏa (fire) | HOLD | 0% | 0% |
| Thổ (earth) | HOLD | 0% | 15% |
| Lôi (lightning) | HOLD | 0% | 0% |
| Phong (wind) | HOLD | 0% | 0% |
| Băng (ice) | HOLD | 0% | 0% |
| Dương (yang) | HOLD | 0% | 0% |
| Âm (nether) | HOLD | 0% | 8% |

**Typed bonuses NEW pp (all immunity false):** stun 22; root 25; slow 20; freeze 12; silence 10; poison 22; burn 0; knockback 40; taunt 12; mark 8; defense_down 0; attack_down 10. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 5.8/11/2/0/0/0; Chọn cụm địch tầm6, ưu tiên khi thiếu HP; giữ rễ trên nav, không root bản thân miễn dịch; không chạy theo HP.
**Basic exact ref** `tmb.monster.skill.hon_don_co_thu.basic`: reach 4.6 ô, base interval 2.6s, proposed effective 2.888889s, windup 0.55s recovery 0.55s ratio 0.9 wood; one contact.
**Signature exact ref** `tmb.monster.skill.hon_don_co_thu.signature`: Cổ Thụ Sinh Mạch, vòng R3 tâm tầm6, coefficient 1.2 ATK, windup base 1.5s, CD base 13s, recovery 0.6s. Mộc; heal20% tổng HP loss thực cap8% Hmax/lần và missingHP; one root aggregate, không double lifesteal/DoT.
**Trait:** 45% HP một lần/life: báo1.6s, vòng R2.6 tầm6, 1 ATK Mộc, heal15% loss cap6% Hmax, recovery .65; leader riêng, không sinh cây.
**Counter/art:** Kim khắc Mộc, tản/ngắt, giảm hồi nếu hợp lệ; rễ sáng theo vòng, luồng hồi từ mục tiêu thật. (design only).
**Reward source:** HOLD direct, no ordinary/elite drop authorization. Separate leader hunt_r28/c10/leader/hon_don_co_thu: source blueprint 6%, phase 45% attack_speed 12%/6s, signature authored field. Not ordinary/elite activation; no copied rate. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Vô Tướng Yêu Long — `vo_tuong_yeu_long`
**Identity:** 無相妖龍 · normal/yeu_thu/yeu_thu · native Mộc · R29.4 (Lv284). Source role assassin.
**Lore/source:** MOTIF S5: Đại Hoang Bắc Kinh Chúc Long thân rắn mặt người, liên hệ sáng/tối; chỉ mượn motif thân dài và biến đổi khí, không đồng nhất Chúc Long, không điều khiển ngày đêm.
**Morphology:** Long thân dài3.2, bốn chân, vảy Mộc linh và sừng, cao đầu1.55 radius.67. Một actor, không vô hình thật.
**Ecology:** Hỗn Độn Biên Hoang vùng đá/rễ; R30 hiện là fallback R29.4, không biến thành R30. Không tự tạo flight physics.
**Current direct location:** Hỗn Độn Biên Hoang hunt_r29 R29.4 (Lv284); Sáng Thế Thiên Khuyết hunt_r30 R29.4 (Lv284) fixed fallback.
**Separate leader:** none.
**Logical candidate camp keys:** hunt_r29/c01/1; hunt_r29/c01/2; hunt_r29/c02/1; hunt_r29/c02/2; hunt_r29/c03/1; hunt_r29/c03/2; hunt_r29/c04/1; hunt_r29/c04/2; hunt_r29/c05/1; hunt_r29/c05/2; hunt_r29/c06/1; hunt_r29/c06/2; hunt_r29/c07/1; hunt_r29/c07/2; hunt_r29/c08/1; hunt_r29/c08/2; hunt_r29/c09/1; hunt_r29/c09/2; hunt_r29/c10/1; hunt_r29/c10/2; hunt_r30/c01/1 CROSS HOLD; hunt_r30/c01/2 CROSS HOLD; hunt_r30/c02/1 CROSS HOLD; hunt_r30/c02/2 CROSS HOLD; hunt_r30/c03/1 CROSS HOLD; hunt_r30/c03/2 CROSS HOLD; hunt_r30/c04/1 CROSS HOLD; hunt_r30/c04/2 CROSS HOLD; hunt_r30/c05/1 CROSS HOLD; hunt_r30/c05/2 CROSS HOLD; hunt_r30/c06/1 CROSS HOLD; hunt_r30/c06/2 CROSS HOLD; hunt_r30/c07/1 CROSS HOLD; hunt_r30/c07/2 CROSS HOLD; hunt_r30/c08/1 CROSS HOLD; hunt_r30/c08/2 CROSS HOLD; hunt_r30/c09/1 CROSS HOLD; hunt_r30/c09/2 CROSS HOLD; hunt_r30/c10/1 CROSS HOLD; hunt_r30/c10/2 CROSS HOLD.
**MIV02 floor candidate:** 3:25%, 4:50%, 5:25% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Mộc85%, Phong long Phong15%. Long Tức Mộc→Phong, slow giữ, hơi gió; basic physical. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| SOURCE R24 Hỗn Độn Biên Hoang, Sáng Thế Thiên Khuyết | R29.4 (Lv284) | 139624555/37905768/13778739 | 156379502/40180114/14467676 | 175926939/42454460/15156613 | 198266868/44728806/15983337 | 223399288/47382209/16810062 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | 1.04 | 1.04 | 1.16 |
| attack_speed | 0 | 0 | 0.03 |
| cast_speed | 0 | 0 | 0.04 |
| cooldown_recovery | 0 | 0 | 0 |
| crit_chance | 0.06 | 0.06 | 0.08 |
| crit_damage | 1.7 | 1.7 | 1.7 |
| crit_resistance | 0.02 | 0.02 | 0.04 |
| defense_penetration | 0.04 | 0.04 | 0.045 |
| effect_hit | 0 | 0 | 0.07 |
| effect_resistance | 0.03 | 0.03 | 0.06 |
| damage_reduction | 0 | 0 | 0 |
| lifesteal | 0 | 0 | 0 |
| lifesteal_reduction | 0 | 0 | 0 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | 0% | 0% | 0% |
| Mộc (wood) | 15% | 15% | 31% |
| Thủy (water) | 0% | 0% | 10% |
| Hỏa (fire) | 0% | 0% | 0% |
| Thổ (earth) | 0% | 0% | 5% |
| Lôi (lightning) | 0% | 0% | 0% |
| Phong (wind) | 0% | 0% | 12% |
| Băng (ice) | 0% | 0% | 0% |
| Dương (yang) | 0% | 0% | 5% |
| Âm (nether) | 0% | 0% | 0% |

**Typed bonuses NEW pp (all immunity false):** stun 12; root 8; slow 20; freeze 5; silence 8; poison 12; burn 0; knockback 15; taunt 8; mark 0; defense_down 0; attack_down 5. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 6.5/13/3.5/0/0/0; Chọn dải tầm7, khóa hướng thổ tức; HP≤12% rút theo path một lần/life, không xuyên map.
**Basic exact ref** `tmb.monster.skill.vo_tuong_yeu_long.basic`: reach 2.35 ô, base interval 2.05s, proposed effective 1.990291s, windup 0.45s recovery 0.5s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.vo_tuong_yeu_long.signature`: Vô Tướng Long Tức, dải7×1.8 hướng khóa, coefficient 1.75 ATK, windup base 1.3s, CD base 12s, recovery 0.6s. Mộc; slow25%/3s p80%, all eligible, no invisible hit.
**Trait:** Thường không phase, R30 same species fallback fixed source, không thêm Boss/life.
**Counter/art:** Kim khắc Mộc, né dải và đánh sườn; thân long luôn thấy, long tức mộc khí. (design only).
**Reward source:** Hỗn Độn Biên Hoang: tmb.monster.material.r29.essence ×1 (15%); tmb.monster.material.r29.bone ×1 (35%); Sáng Thế Thiên Khuyết: tmb.monster.material.r29.essence ×1 (15%); tmb.monster.material.r29.bone ×1 (35%); finite settlement/gear/commission sources separate, no new reward. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Hỗn Độn Yêu Thánh — `hon_don_yeu_thanh`
**Identity:** 混沌妖聖 · elite/yeu_thu/yeu_nhan · native Kim · R29.8 (Lv288). Source role fighter.
**Lore/source:** ORIGINAL: yêu nhân Hỗn Độn, không đồng nhất Đế Giang, title không đổi elite rank.
**Morphology:** Yêu nhân giáp kim, kim luân quay bên thân, cao1.9 radius.54; luân chỉ visual.
**Ecology:** Hỗn Độn Biên Hoang di tích, R30 logical candidate HOLD; giữ vùng trấn, không triệu luân actor.
**Current direct location:** HOLD direct ordinary/elite.
**Separate leader:** hunt_r29/c10/leader/hon_don_yeu_thanh R29.8 (Lv288).
**Logical candidate camp keys:** hunt_r29/c08/2; hunt_r29/c09/1; hunt_r29/c10/2; hunt_r30/c08/2 CROSS HOLD; hunt_r30/c09/1 CROSS HOLD; hunt_r30/c10/2 CROSS HOLD.
**MIV02 floor candidate:** 7:25%, 8:50%, 9:25% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Kim85%, Thạch luân Thổ15%. Kim Luân/trait Kim→Thổ, đổi tên Thạch Luân, pen giữ; basic physical. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R29.8 (Lv288) | 457488717/40153262/34749614 | 512387363/42562458/36487094 | 576435784/44971653/38224575 | 649633978/47380849/40309552 | 731981947/50191577/42394529 |
| SOURCE leader hunt_r29/c10/leader/hon_don_yeu_thanh | R29.8 (Lv288) | 1186081859/41978410/37908670 | 1328411682/44497115/39804103 | 1494463143/47015819/41699537 | 1684236240/49534524/43974057 | 1897730975/52473013/46248577 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | HOLD | 1.4 | 1.05 |
| attack_speed | HOLD | 0.07 | 0.04 |
| cast_speed | HOLD | 0 | 0 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.075 | 0.075 |
| crit_damage | HOLD | 1.7 | 1.65 |
| crit_resistance | HOLD | 0.08 | 0.075 |
| defense_penetration | HOLD | 0 | 0.075 |
| effect_hit | HOLD | 0 | 0.08 |
| effect_resistance | HOLD | 0.12 | 0.12 |
| damage_reduction | HOLD | 0 | 0.035 |
| lifesteal | HOLD | 0 | 0 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | HOLD | 22% | 36% |
| Mộc (wood) | HOLD | 0% | 0% |
| Thủy (water) | HOLD | 0% | 0% |
| Hỏa (fire) | HOLD | 0% | 0% |
| Thổ (earth) | HOLD | 0% | 10% |
| Lôi (lightning) | HOLD | 0% | 5% |
| Phong (wind) | HOLD | 0% | 0% |
| Băng (ice) | HOLD | 0% | 0% |
| Dương (yang) | HOLD | 0% | 0% |
| Âm (nether) | HOLD | 0% | 8% |

**Typed bonuses NEW pp (all immunity false):** stun 17; root 12; slow 16; freeze 8; silence 10; poison 10; burn 5; knockback 25; taunt 12; mark 5; defense_down 0; attack_down 10. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 6.2/12/3/0/0/0; Ưu tiên địch áp sát trong R3.5, nếu không có thì giữ tầm, không lãng phí skill; không rút theo HP.
**Basic exact ref** `tmb.monster.skill.hon_don_yeu_thanh.basic`: reach 2.3 ô, base interval 2.2s, proposed effective 2.115385s, windup 0.45s recovery 0.5s ratio 1.05 physical; one contact.
**Signature exact ref** `tmb.monster.skill.hon_don_yeu_thanh.signature`: Yêu Thánh Kim Luân, vòng R3.5 quanh thân, coefficient 1.7 ATK, windup base 1.4s, CD base 12s, recovery 0.6s. Kim; private pen25%, max base pen, all eligible one hit/gen, không có hit theo số luân.
**Trait:** 50% HP một lần/life: báo1.5s vòng R3, 1.35 ATK Kim, pen20%, recovery .65; leader riêng, không chồng phase.
**Counter/art:** Hỏa khắc Kim, giữ ngoài vòng; luân hội tụ một nhịp rõ. (design only).
**Reward source:** HOLD direct, no ordinary/elite drop authorization. Separate leader hunt_r29/c10/leader/hon_don_yeu_thanh: source blueprint 6%, phase 45% attack_speed 12%/6s, signature control field only. Not ordinary/elite activation; no copied rate. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

### Hỗn Nguyên Ma Thần — `hon_nguyen_ma_than`
**Identity:** 混元魔神 · elite/ma_toc/ma_toc · native Âm · R29.6 (Lv286). Source role caster.
**Lore/source:** ORIGINAL: ma thần Hỗn Nguyên, không khẳng định thần thoại có danh tính exact; elite chứ không named Boss.
**Morphology:** Ma thần một thân áo giáp, pháp ấn tím đen, cao1.9 radius.52; không clone/summon.
**Ecology:** Hỗn Độn Biên Hoang tàn vực âm, R30 logical candidate HOLD; giữ cự ly.
**Current direct location:** HOLD direct ordinary/elite.
**Separate leader:** none.
**Logical candidate camp keys:** hunt_r29/c08/1; hunt_r29/c09/2; hunt_r29/c10/1; hunt_r30/c08/1 CROSS HOLD; hunt_r30/c09/2 CROSS HOLD; hunt_r30/c10/1 CROSS HOLD.
**MIV02 floor candidate:** 5:25%, 6:50%, 7:25% (own realm, existing actual floor remains fixed, R30 fallback excluded).
**MIV02 affinity candidate:** native Âm85%, Hỏa uyên Hỏa15%. Basic và Ma Vực/trait Âm→Hỏa, heal giữ, vòng lửa; không thêm burn. Swap resistance channels, do not add. All affected packet/trait/VFX mapping needed.

| Reference (integer display) | Level | D1 HP/ATK/DEF | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|---|
| D16 HOLD candidate | R29.6 (Lv286) | 228038681/45958650/16079651 | 255403323/48716169/16883633 | 287328738/51473689/17687616 | 323814927/54231208/18652395 | 364861890/57448313/19617174 |

| Secondary | SOURCE ordinary | old D16 | NEW proposed raw |
|---|---:|---:|---:|
| move_speed | HOLD | 1.4 | 1.03 |
| attack_speed | HOLD | 0.07 | -0.03 |
| cast_speed | HOLD | 0 | 0.12 |
| cooldown_recovery | HOLD | 0 | 0 |
| crit_chance | HOLD | 0.075 | 0.06 |
| crit_damage | HOLD | 1.7 | 1.65 |
| crit_resistance | HOLD | 0.08 | 0.07 |
| defense_penetration | HOLD | 0 | 0.03 |
| effect_hit | HOLD | 0 | 0.12 |
| effect_resistance | HOLD | 0.12 | 0.13 |
| damage_reduction | HOLD | 0 | 0.02 |
| lifesteal | HOLD | 0 | 0.02 |
| lifesteal_reduction | HOLD | 0 | 0 |

| Element resistance | SOURCE ordinary | old D16 | NEW proposed |
|---|---:|---:|---:|
| Kim (metal) | HOLD | 0% | 5% |
| Mộc (wood) | HOLD | 0% | 0% |
| Thủy (water) | HOLD | 0% | 0% |
| Hỏa (fire) | HOLD | 0% | 10% |
| Thổ (earth) | HOLD | 0% | 5% |
| Lôi (lightning) | HOLD | 0% | 0% |
| Phong (wind) | HOLD | 0% | 0% |
| Băng (ice) | HOLD | 0% | 8% |
| Dương (yang) | HOLD | 0% | 0% |
| Âm (nether) | HOLD | 22% | 36% |

**Typed bonuses NEW pp (all immunity false):** stun 15; root 15; slow 18; freeze 12; silence 18; poison 25; burn 8; knockback 18; taunt 12; mark 10; defense_down 0; attack_down 5. Generic added once.
**AI:** aggro/leash/patrol/max assist/radius/ICD = 7/13/3/0/0/0; Chọn cụm tầm7, ưu tiên khi thiếu HP thật; giữ4–5 ô, lùi1.5 nếu path khi sát; không teleport.
**Basic exact ref** `tmb.monster.skill.hon_nguyen_ma_than.basic`: reach 4.8 ô, base interval 2.35s, proposed effective 2.42268s, windup 0.5s recovery 0.5s ratio 0.9 nether; one contact.
**Signature exact ref** `tmb.monster.skill.hon_nguyen_ma_than.signature`: Hỗn Nguyên Ma Vực, vòng R3.2 tâm tầm7, coefficient 1.4 ATK, windup base 1.5s, CD base 14s, recovery 0.65s. Âm; heal18% tổng HP loss thực cap8% Hmax và missingHP, one root aggregate, no summon/extra lifesteal.
**Trait:** 45% HP một lần/life: báo1.6s, vòng R2.8 tầm6, 1.15 ATK Âm, heal15% loss cap6% Hmax, recovery .7; không tự hồi sinh. Direct/leader HOLD.
**Counter/art:** Tản/ngắt, giảm hồi nếu build cho phép; ma ấn tụ theo tâm, không mù toàn màn. (design only).
**Reward source:** HOLD direct, no ordinary/elite drop authorization. [Reverse loot index](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). Gate: actual nav/collision, typed consumer, casting, skill/affinity VFX, life/phase/receipt, Save and economy proof pending. No runtime.

## 5. Logical camp appendix (200 local +6 external rows)
| Exact historical camp | Zone | Normal candidate anchor | Elite candidate anchor | Boss possibility historical |
|---|---|---|---|---|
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
| hunt_r21/c10/1 | Biên giới Boss | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) | candidate only |
| hunt_r21/c10/2 | Biên giới Boss | Huyết Nguyệt Quỷ Vương R21.6 (Lv206) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) | candidate only |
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
| hunt_r22/c10/1 | Biên giới Boss | Hư Không Thiên Chu R22.10 (Lv220) | Cửu U Thi Hoàng R22.9 (Lv219) | candidate only |
| hunt_r22/c10/2 | Biên giới Boss | Hư Không Thiên Chu R22.10 (Lv220) | Hắc Nhật Ma Vương R22.8 (Lv218) | candidate only |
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
| hunt_r23/c10/1 | Biên giới Boss | Hư Không Linh Miêu R23.3 (Lv223) | Thái Dương Kim Ô R23.10 (Lv230) | candidate only |
| hunt_r23/c10/2 | Biên giới Boss | Hư Không Linh Miêu R23.3 (Lv223) | Thái Dương Kim Ô R23.10 (Lv230) | candidate only |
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
| hunt_r24/c08/1 | Lãnh địa tinh anh | Hỗn Độn Hung Thú R24.10 (Lv240) | Thái Dương Kim Ô R23.10 (Lv230) CROSS HOLD | no |
| hunt_r24/c08/2 | Lãnh địa tinh anh | Hỗn Độn Hung Thú R24.10 (Lv240) | Thái Dương Kim Ô R23.10 (Lv230) CROSS HOLD | no |
| hunt_r24/c09/1 | Di tích biến dị | Hỗn Độn Hung Thú R24.10 (Lv240) | Thái Dương Kim Ô R23.10 (Lv230) CROSS HOLD | no |
| hunt_r24/c09/2 | Di tích biến dị | Hỗn Độn Hung Thú R24.10 (Lv240) | Thái Dương Kim Ô R23.10 (Lv230) CROSS HOLD | no |
| hunt_r24/c10/1 | Biên giới Boss | Hỗn Độn Hung Thú R24.10 (Lv240) | Thái Dương Kim Ô R23.10 (Lv230) CROSS HOLD | candidate only |
| hunt_r24/c10/2 | Biên giới Boss | Hỗn Độn Hung Thú R24.10 (Lv240) | Thái Dương Kim Ô R23.10 (Lv230) CROSS HOLD | candidate only |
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
| hunt_r25/c10/1 | Biên giới Boss | Cửu U Yêu Tôn R25.9 (Lv249) | Vạn Cốt Huyết Hổ R25.9 (Lv249) | candidate only |
| hunt_r25/c10/2 | Biên giới Boss | Cửu U Yêu Tôn R25.9 (Lv249) | Vạn Cốt Huyết Hổ R25.9 (Lv249) | candidate only |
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
| hunt_r26/c08/1 | Lãnh địa tinh anh | Cửu U Huyết Hạt R26.6 (Lv256) | Vạn Cốt Huyết Hổ R25.9 (Lv249) CROSS HOLD | no |
| hunt_r26/c08/2 | Lãnh địa tinh anh | Hư Không Yêu Liên R26.4 (Lv254) | Vạn Cốt Huyết Hổ R25.9 (Lv249) CROSS HOLD | no |
| hunt_r26/c09/1 | Di tích biến dị | Hư Không Yêu Liên R26.4 (Lv254) | Vạn Cốt Huyết Hổ R25.9 (Lv249) CROSS HOLD | no |
| hunt_r26/c09/2 | Di tích biến dị | Cửu U Huyết Hạt R26.6 (Lv256) | Vạn Cốt Huyết Hổ R25.9 (Lv249) CROSS HOLD | no |
| hunt_r26/c10/1 | Biên giới Boss | Cửu U Huyết Hạt R26.6 (Lv256) | Vạn Cốt Huyết Hổ R25.9 (Lv249) CROSS HOLD | candidate only |
| hunt_r26/c10/2 | Biên giới Boss | Hư Không Yêu Liên R26.4 (Lv254) | Vạn Cốt Huyết Hổ R25.9 (Lv249) CROSS HOLD | candidate only |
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
| hunt_r27/c10/1 | Biên giới Boss | Diệt Giới Ma Sư R27.8 (Lv268) | Thái Cổ Cơ Hoàng R27.10 (Lv270) | candidate only |
| hunt_r27/c10/2 | Biên giới Boss | Diệt Giới Ma Sư R27.8 (Lv268) | Thái Cổ Cơ Hoàng R27.10 (Lv270) | candidate only |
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
| hunt_r28/c10/1 | Biên giới Boss | Hỗn Nguyên Lân Thú R28.1 (Lv271) | Hỗn Độn Cổ Thụ R28.7 (Lv277) | candidate only |
| hunt_r28/c10/2 | Biên giới Boss | Hỗn Nguyên Lân Thú R28.1 (Lv271) | Hỗn Độn Cổ Thụ R28.7 (Lv277) | candidate only |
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
| hunt_r29/c10/1 | Biên giới Boss | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Nguyên Ma Thần R29.6 (Lv286) | candidate only |
| hunt_r29/c10/2 | Biên giới Boss | Vô Tướng Yêu Long R29.4 (Lv284) | Hỗn Độn Yêu Thánh R29.8 (Lv288) | candidate only |
| hunt_r30/c01/1 | Rìa an toàn | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | — | no |
| hunt_r30/c01/2 | Rìa an toàn | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | — | no |
| hunt_r30/c02/1 | Lối tuần tra | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | — | no |
| hunt_r30/c02/2 | Lối tuần tra | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | — | no |
| hunt_r30/c03/1 | Vùng kiếm ăn | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | — | no |
| hunt_r30/c03/2 | Vùng kiếm ăn | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | — | no |
| hunt_r30/c04/1 | Bãi nguyên liệu | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | — | no |
| hunt_r30/c04/2 | Bãi nguyên liệu | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | — | no |
| hunt_r30/c05/1 | Hốc xương / tinh chất | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | — | no |
| hunt_r30/c05/2 | Hốc xương / tinh chất | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | — | no |
| hunt_r30/c06/1 | Điểm thu thập | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | — | no |
| hunt_r30/c06/2 | Điểm thu thập | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | — | no |
| hunt_r30/c07/1 | Vùng phục kích | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | — | no |
| hunt_r30/c07/2 | Vùng phục kích | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | — | no |
| hunt_r30/c08/1 | Lãnh địa tinh anh | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | Hỗn Nguyên Ma Thần R29.6 (Lv286) CROSS HOLD | no |
| hunt_r30/c08/2 | Lãnh địa tinh anh | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | Hỗn Độn Yêu Thánh R29.8 (Lv288) CROSS HOLD | no |
| hunt_r30/c09/1 | Di tích biến dị | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | Hỗn Độn Yêu Thánh R29.8 (Lv288) CROSS HOLD | no |
| hunt_r30/c09/2 | Di tích biến dị | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | Hỗn Nguyên Ma Thần R29.6 (Lv286) CROSS HOLD | no |
| hunt_r30/c10/1 | Biên giới Boss | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | Hỗn Nguyên Ma Thần R29.6 (Lv286) CROSS HOLD | candidate only |
| hunt_r30/c10/2 | Biên giới Boss | Vô Tướng Yêu Long R29.4 (Lv284) CROSS HOLD | Hỗn Độn Yêu Thánh R29.8 (Lv288) CROSS HOLD | candidate only |
| hunt_r20/c08/1 | Lãnh địa tinh anh | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) CROSS HOLD | no |
| hunt_r20/c08/2 | Lãnh địa tinh anh | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) CROSS HOLD | no |
| hunt_r20/c09/1 | Di tích biến dị | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) CROSS HOLD | no |
| hunt_r20/c09/2 | Di tích biến dị | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) CROSS HOLD | no |
| hunt_r20/c10/1 | Biên giới Boss | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) CROSS HOLD | candidate only |
| hunt_r20/c10/2 | Biên giới Boss | Cửu Thiên Phượng Hoàng R20.7 (Lv197) | Vạn Kiếm Cơ Vệ R21.8 (Lv208) CROSS HOLD | candidate only |

## 6. Review results
739 card assertions (13 finite secondary/10+12 resist/2 timing/floor/alternate mapping membership), 50 source R24 D triples matched historical D16, 0 mismatches. All actual balance sweep across 60/60, affinity, weighted floor/role and deterministic replay in [MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md). No actual battle/gear extraction/skill build, Save/native acceptance, or performance proof. Seven existing elite leader refs only, two no leader; source R30 fallback and cross-band candidates not activated; no new monster rank or named Boss, no runtime, art, economic or reward change. 60/60 first comprehensive review candidates; 25 local leader and9 named deep reviews separate. 
