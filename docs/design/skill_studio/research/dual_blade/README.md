# Song Đao — W03 whole-school research dossier / ONE GAME

## Resume — current owner decisions and next task
Owner 2026-12-09 **DB01 D01=B, D02=B, D03=B, D04=B — OWNER_RESEARCH_SELECTED / IMPLEMENTATION_NOT_GRANTED**. All 183 IDs/35 families owned by this specialist. Source pin `d476f4b3b19b936d2ea5522547217fb332b19e88`; reviewed evidence HEAD `0d99bb2b4897a41d9ab95d2f1920848989d0533e`, refreshed governing HEAD `9ad98d68cefcc85e7bd4eeab37b594255c8f6f0e`. S01–S06 TOOLING FREEZE; canonical W01–W04 DESIGN FREEZE; broader Q05 PARKED. All LOCK/HOLD, runtime/Save/CI/VFX/Atlas/register/main unchanged. [AGENTS](../../../../../AGENTS.md) · [routing](../README.md).

| Qualified decision | Owner selection |
|---|---|
| W03/dual_blade/anh_nhan/DB01-D01=B | Motion-linked true clone on alternate Divine A04 Phản Chiếu Trảm; actual HP/position/AI, limited action whitelist and budget, mutually exclusive old A04 payoff. No new ID/slot. Hư Ảnh B stays non-actor echo. |
| W03/dual_blade/anh_nhan/DB01-D02=B | Thiên Ảnh Phân Sát single target; A actual displacement/angle (prior 60/25/15 candidate), B anchored echo (15/25/60, lost delayed share if target leaves). Source hit1 and exact schedules HOLD. |
| W03/dual_blade/lien_hoan/DB01-D03=B | Twelve blade motions/three bounded damage groups; A distinct A01/A02 same-target roots max2/4s with named sink; B early close forfeits remaining payoff. No twelve separate mastery/crit/root events. |
| W03/dual_blade/huyet_nguyet/DB01-D04=B | A actual useful HP recovery; B paid burst proposed 30% remaining HP floor, atomic debit before reaction, all miss no debit. Preserve 17 source paid ratios. No resurrection clamp. |

Old DB01 PENDING text below is historical; A/C not selected, rationale preserved. Next [DB02](#db02--ảnh-nhẫn-phản-chiếu-trảm-and-thiên-ảnh-phân-sát) D05–D08 PENDING, recommended B/B/B/B. No owner need repeat DB01. Up to 8 focus IDs/12k per handoff; read exact dependencies. No new journal/backup or browser import claim; Git research record only. Coordinator owns shared checkpoint/routing.

## Baseline source navigation (not copied catalogue)
All four complete shards read sequentially and enumerated: 183 unique IDs / 35 families, 35 Human + 68 Immortal + 68 ordinary Divine + 12 rare Divine. All source rows candidate source pending, cap1, single_target; no alias conflicts within dual_blade. INDEX.source_blobs compared with live tree: zero mismatches. Exact per-ID name, parent, rarity, source catalogue index, source effect/element/ratio/range/cast/CD/hit_count/HP cost and draft pointer stay in linked shards, not duplicated here. Source catalog `godot/data/combat/v63_dual_blade_combat_catalog.json` blob `ee69757422c86e45de513cb0f742c7cdb982516f`.

| Shard | IDs/families | Reviewed blob |
|---|---:|---|
| [Ảnh Nhẫn](../../branches/dual_blade/anh_nhan.json) | 59/11 | `abb28d445e26f362fe36276cdfbdd1108854deb9` |
| [Huyết Nguyệt](../../branches/dual_blade/huyet_nguyet.json) | 59/11 | `6a6a0a944a51d59486e5c27cee89d149d4f8d97b` |
| [Liên Hoàn](../../branches/dual_blade/lien_hoan.json) | 59/11 | `dca2aad7b5affa75aad98eda3adf2ea263bff4ab` |
| [Kỹ năng chung](../../branches/dual_blade/shared.json) | 6/2 | `f540e8142c3343f0e0855f36ac98fc308b3c162a` |

Exact family prefix `tmb.skill.dual_blade.<branch>.<slot>`. For each branch, 11 families: human, immortal.a/b, divine.a/b; only passive_05 has rare_passive.a/b and ultimate has rare.a/b, each same-line divine predecessor, no automatic acquisition or propagation. Shared `tmb.skill.dual_blade.basic` and `.mobility` have human/immortal/divine without A/B. 12 active loadout slots (1 basic, 1 mobility, 4 active, 1 ultimate, 5 passive), innate derived; one primary + two secondary schools M10. Rare and codex lawful source HOLD.

| Slot | Ảnh Nhẫn | Huyết Nguyệt | Liên Hoàn |
|---|---|---|---|
| active_01 | Vô Tung Bộ | Tàn Nguyệt Khai Nhận | Nối Thức Khai Đao |
| active_02 | Song Nhận Đoạt Ảnh | Huyết Khế Đoạt Phong | Tam Liên Hợp Trảm |
| active_03 | Hư Ảnh Giao Phong | Nguyệt Khuyết Hồi Thủ | Thất Bộ Liên Hoàn |
| active_04 | Phản Chiếu Trảm | Viên Nguyệt Phá Tâm | Đoạn Thức Thu Đao |
| ultimate | Thiên Ảnh Phân Sát | Huyết Nguyệt Táng Thiên | Thập Nhị Liên Hoàn Trảm |
| passive_01 | Tĩnh Bộ Vô Tung | Huyết Mạch Tỉnh Thức | Nhất Nhị Nối Thức |
| passive_02 | Song Tâm Định Ý | Tàn Nguyệt Hộ Tâm | Tam Trảm Liên Tâm |
| passive_03 | Ảnh Tức Điều Tức | Giữ HP Dưỡng Đao | Thu Đao Giữ Thế |
| passive_04 | Hoán Vị Như Phong | Hạn Ước Sát Niệm | Mạch Đao Liên Tục |
| passive_05 | Thiên Ảnh Tâm Pháp | Huyết Nguyệt Tâm Pháp | Thập Nhị Chân Ý |
| innate | Ảnh Nhẫn Bản Tâm | Huyết Nguyệt Ước Thệ | Liên Hoàn Chân Truyền |

Shared: Tâm Nhận Song Hành (basic) / Bộ Pháp Lưỡng Bộ (mobility). Exact source tags for three branches metal; Phong/Hỏa/U Minh are concepts, not source retag. Label conflicts HOLD: Hư Ảnh vs Master/Atlas Thiên Ảnh; Viên Nguyệt vs Táng Thiên; Đoạn Thức vs Thập Nhị; presentation suffix Vô Tung/Hư Ảnh reused in Huyết Nguyệt/Liên Hoàn. No rename or remap.

## Frozen six directions and 12 build alternatives

### Ảnh Nhẫn / anh_nhan
Frozen identity: Góc đánh và hư ảnh neo điểm; không tạo bản sao tự hành, khác Ngự Kiếm theo đích gốc. Signature: Thiên Ảnh Phân Sát. Earlier family notes in shard design.profile.family_notes, never latest override.
- Vô Tung — A01 actual completed displacement≥1→A03/ultimate trong 3s; Thần 60/25/15 candidate, timing scope giữ. Tradeoff: Nếu đường/góc không hợp lệ dùng ordinary; không free dash/evade; VFX không phải displacement. Register pointer: `/pending_systems_review/final_shared_contract/total_signature_skill_character_build_depth/directions/12`.
- Hư Ảnh — Giữ 5 exact anchored B forms, A02 Tiên B null. Thần 15/25/60, phần trễ khóa điểm gốc; địch rời điểm→miss. Tradeoff: Chọn khi vị trí hiện biết có lợi; không chase, redistribute, extra root/mastery/Liên Thức. Register pointer: `/pending_systems_review/final_shared_contract/total_signature_skill_character_build_depth/directions/13`.

| Build | Set / root (OFF) | Axis / identity template / exact consumer condition |
|---|---|---|
| W02W03-B13 | Truy Phong design.set.04 / water | Mobility set source .1 riêng candidate ≥1 riêng; Không Linh; Thân Pháp Nhẹ Nhàng; Hấp Tấp cả downside; Owned wind/mobility 3pc; owned skill within actual displacement receipt 3s 4pc; source≥0.1 vs candidate≥1, not echo. Consumer locator: complete_earned_mobility 1240–1250; recent_owned_mobility 2792; direct_modifiers 2939–2940. |
| W02W03-B14 | Sát Tinh design.set.01 / metal | Crit payoff sau di chuyển thật; Không Linh; Thân Pháp Nhẹ Nhàng; Hấp Tấp cả downside; Direct skill critical hit after real crit roll; no guaranteed crit or skill-state producer. Consumer locator: direct_modifiers 2934,2977–2982; MapBattleV2 1488–1515. |
| W02W03-B15 | Truy Phong design.set.04 / water | Điều vị trước khóa điểm; Bạch Hổ once/root; Không Linh; Thiên Sát Cô Tinh chỉ solo; Owned wind/mobility 3pc; owned skill within actual displacement receipt 3s 4pc; source≥0.1 vs candidate≥1, not echo. Consumer locator: complete_earned_mobility 1240–1250; recent_owned_mobility 2792; direct_modifiers 2939–2940. |
| W02W03-B16 | Hộ Sơn design.set.07 / wood | Sống qua recovery, phòng ngự không tạo echo; Bạch Hổ once/root; Không Linh; Thiên Sát Cô Tinh chỉ solo; Incoming direct; 4pc individual premitigation packet≥20% own MaxHP, not summed cast; no shield/cover creation. Consumer locator: direct_modifiers 2932,2955,2974–2975. |

### Huyết Nguyệt / huyet_nguyet
Frozen identity: Dùng actual HP trade, không gắn cho heavy strike trường phái khác. Signature: Huyết Nguyệt Táng Thiên. Earlier family notes in shard design.profile.family_notes, never latest override.
- Tàn Nguyệt — Positive useful enemy direct settlement→bounded actual recovery candidate; Thần giữ cost/bonus giảm và recovery prior exact row. Tradeoff: Không hồi từ shield/overkill/self debit; không heal→shield; consumer HOLD. Register pointer: `/pending_systems_review/final_shared_contract/total_signature_skill_character_build_depth/directions/16`.
- Viên Nguyệt — 17 inherited paid rows, B floor30%; đủ tại commit/release/first useful hit; debit một lần trước reaction, Thần high-risk payoff bounded. Tradeoff: All miss không debit; thiếu HP không paid bonus; không max(1) hồi sinh sau reflect, không floor waiver/intercept. Register pointer: `/pending_systems_review/final_shared_contract/total_signature_skill_character_build_depth/directions/17`.

| Build | Set / root (OFF) | Axis / identity template / exact consumer condition |
|---|---|---|
| W02W03-B21 | Huyết Liệp design.set.11 / wood | Recovery/crit đúng kênh và actual missing HP; Phượng Hoàng; Sinh Cơ; Huyết Chiến giảm heal received; 2pc eligible direct damage + real heal received, 3pc target HP≤35%, 4pc caller owned eligible recovery except lifesteal; candidate heal not native. Consumer locator: direct_modifiers 2930,2950,2977; support_factor 2716–2742. |
| W02W03-B22 | Hộ Sơn design.set.07 / earth | Defense độc lập, DR không heal; Phượng Hoàng; Sinh Cơ; Huyết Chiến giảm heal received; Incoming direct; 4pc individual premitigation packet≥20% own MaxHP, not summed cast; no shield/cover creation. Consumer locator: direct_modifiers 2932,2955,2974–2975. |
| W02W03-B23 | Huyết Chiến design.set.03 / fire | Low-HP set chỉ HP≤35% tại packet và đủ floor; Tu La; Huyền Vũ; Huyết Chiến đủ downside; Actual self HP≤35% per evaluated packet; separate outgoing/remaining; no HP-floor bypass. Consumer locator: direct_modifiers 2918,2935,2974–2978. |
| W02W03-B24 | Hộ Sơn design.set.07 / wood | MaxHP/DEF tăng sinh tồn nhưng absolute cost tăng; Tu La; Huyền Vũ; Huyết Chiến đủ downside; Incoming direct; 4pc individual premitigation packet≥20% own MaxHP, not summed cast; no shield/cover creation. Consumer locator: direct_modifiers 2932,2955,2974–2975. |

### Liên Hoàn / lien_hoan
Frozen identity: Distinct actions liên-cast; khác Tĩnh Phong split một cast và Đao Thế. Signature: Thập Nhị Liên Hoàn Trảm. Earlier family notes in shard design.profile.family_notes, never latest override.
- Nối Thức — A01/A02 distinct legal roots cùng target generation→max2/4s→named sink một lần; Thần giữ sequence đã chọn. Tradeoff: Đích chết/đổi reset; basic/hit lặp không state; không cố chuỗi dài khi đích sắp mất. Register pointer: `/pending_systems_review/final_shared_contract/total_signature_skill_character_build_depth/directions/14`.
- Đoạn Thức — Một state sống→A04/ultimate short close theo prior eligibility; bỏ bonus thế còn lại và delayed share. Thần kết sớm khi có giá trị thực. Tradeoff: Nếu short-close không đủ lợi ích giữ ordinary; broad cap1/early A03 không promote, không auto execute/interrupt/escape. Register pointer: `/pending_systems_review/final_shared_contract/total_signature_skill_character_build_depth/directions/15`.

| Build | Set / root (OFF) | Axis / identity template / exact consumer condition |
|---|---|---|
| W02W03-B17 | Thiên Kích design.set.05 / water | Basic weave không sản xuất state; Đấu Chiến basic-only; Phản Ứng Nhanh; Basic-only damage/crit; no Đao/Liên state. Consumer locator: direct_modifiers 2913–2914,2930–2931,2977–2982. |
| W02W03-B18 | Sát Tinh design.set.01 / metal | Crit skill thật, không mỗi hit một root; Đấu Chiến basic-only; Phản Ứng Nhanh; Direct skill critical hit after real crit roll; no guaranteed crit or skill-state producer. Consumer locator: direct_modifiers 2934,2977–2982; MapBattleV2 1488–1515. |
| W02W03-B19 | Phá Cương design.set.02 / metal | Xuyên phòng từ consumer hợp lệ; Bạch Hổ; Phá Giáp Cảm; Thiên Sát Cô Tinh chỉ solo; 3pc armor_down_value>0, not own mark alone; 4pc actual DEF≥ATK or live capacity shield, not ordinary guard/leader shield alone. Consumer locator: direct_modifiers 2948,2953–2954. |
| W02W03-B20 | Truy Phong design.set.04 / water | Cơ động sau recovery thật; Bạch Hổ; Phá Giáp Cảm; Thiên Sát Cô Tinh chỉ solo; Owned wind/mobility 3pc; owned skill within actual displacement receipt 3s 4pc; source≥0.1 vs candidate≥1, not echo. Consumer locator: complete_earned_mobility 1240–1250; recent_owned_mobility 2792; direct_modifiers 2939–2940. |

All 12 builds are templates only, root default OFF, identity actual profile and ownership/earned equipment HOLD; realm/body 11 and 21 exact five active slots in shard. No simultaneous bloodline alternatives; retain downside. Shared authority [SHARED](../../SHARED.json), [DESIGN_CONTRACT](../../DESIGN_CONTRACT.json). D03 Tư Chất natural cultivation, Căn Cốt Body, Thông Tuệ mastery, Tiềm Lực Core conflict D7 HOLD, Tâm Tính existing D03, Cơ Duyên/Mị Lực no combat grants. Kim/Thủy/Mộc/Hỏa/Thổ actual channels only, no cooldown from water, no retag; Root OFF. Sát Tinh actual crit; Truy Phong actual displacement source ≥0.1 distinct candidate ≥1; Thiên Kích basic-only no state; Phá Cương actual armor_down and eligible target DEF/shield; Hộ Sơn individual incoming packet; Huyết Chiến actual HP≤35% per packet; Huyết Liệp owned eligible recovery except lifesteal. Never let sets create roots, marks, paid HP or echo, nor automatically activate typed identities.

## Actual source versus proposal
Reviewed `godot/src/simulation/combat/v63_dual_blade_skill_combat_system.gd` blob `df135f59279e662929de0f8fcdd8cf9cb2670292` lines 119–130, 194–223: validator caps 1–3 hits, target_limit1 and single_target; can_learn always denies source_pending, can_cast checks enable flag and HP-cost precheck hp−cost≥1, release_cast delegates V63HumanSkillCombatSystem.release_cast_base. This does not prove W03 proposed completed movement, point-lock delayed impact, intercast sequence, atomic debit, healing, or exact gear consumer in live PvE. Those remain HOLD; inspect actual base/MapBattle and R24 symbol before each specific decision. Candidate HP floor30% is not current adapter rule. 17 paid source rows in Huyết Nguyệt: A02 5×2.5% MaxHP, A04 5×3.5%, ultimate 7×4.5%; no other branch paid rows. No source change.

| Signature | Human raw ratio/hits | Divine A raw ratio/hits | Divine B raw ratio/hits |
|---|---:|---:|---:|
| Thiên Ảnh Phân Sát | 1.95 / 1 | 2.4784 / 1 | 2.418 / 1 |
| Huyết Nguyệt Táng Thiên | 1.8 / 2 | 2.2878 / 2 | 2.232 / 2 |
| Thập Nhị Liên Hoàn Trảm | 2.15 / 3 | 2.7326 / 3 | 2.666 / 3 |

Raw ratios not actual damage/DPS and not selected M17 mastery envelope. Source cap1 all; keep 3-hit clamp and Boss/EXP/Core/+25, economics, VFX, Save, no CI cancellation or main merge. No automatic runtime actor, damage packet, crit, mastery, receipt, CD reset, HP or unlock. B1–B7, AT01–05, M15–22 except selected M17 envelope only, RD01–09, typed identity/D7/Root/source/codex/rare remain HOLD.

## Cross-school governing research — exact references
Reviewed [W01/sword/ngu_kiem](../sword/ngu_kiem.md#resume--current-owner-decisions-and-next-task) at blob `16566b0c3a14182b2d7d3b5cc9249b47212fcdd1` / HEAD above. W01/sword/ngu_kiem/K01-D01=C and K01-D04=B permit optional true clone research with school-specific distribution, not a universal unlock. K01-D02=B in-cast Sword manifestation not actor or extra damage; K01-D03=A finite field. K02-D06=A, D07=A, D08=B concern Sword A04 alternate tactical derivative with actor HP/position/AI and bounded separate action budget, no free extra cast; not authorization for Song Đao. K03-D09=B/D10=B specific Kiếm Trận research cap3→4→6 and bounded falloff, no global cap change. Motion-linked Song Đao clone is an explicit research placement hypothesis only. W03 frozen Hư Ảnh is an anchored delayed impact, not a true clone. Other schools compare only; Đao Thế is pressure, not Liên Thức; Tĩnh Phong within-cast split not intercast combo; genuine spear A02 armor-down can enable Phá Cương, private mark cannot; Hộ Kiếm/Trấn Đao may preserve life via actual valid incoming protection, never pay/refund HP debit. Huyết Quyền is incoming damage identity, not paid HP. Triệu Hoán entities different from owner copy. No need to force area cap expansion in single-target school. New cross-school dependencies unresolved HOLD.

## DB01 — first owner choice set (all PENDING, research only)
Exact focus candidates: `anh_nhan.active_04.divine.a`, `anh_nhan.ultimate.divine.a/b`, `lien_hoan.ultimate.divine.a/b`, `huyet_nguyet.ultimate.divine.a/b` (prefix tmb.skill.dual_blade). Individual detailed follow-ups recheck exact related A01/A02/P01 etc, not silently omit dependencies. This is an owner-choice brief, not canonical acceptance.

**W03/dual_blade/anh_nhan/DB01-D01 — true Phân Thân placement.** A retain no independent actor; all shadow effects part of original cast (least complexity, preserves frozen identity). B research one mutually exclusive alternate A04 Divine A (`Phản Chiếu Trảm`) where a motion-linked tactical derivative appears only after actual completed Vô Tung displacement and occupies an independently valid position; independent HP/AI, limited whitelisted follow-up and explicit separate cost/action budget, no full loadout, ownership/reward/expiry/kill/collision/target admission must be designed. No duplicate original hit, free extra dash/evade, echo as movement, clone as new Liên root or HP bypass. Keep B anchored echoes unchanged; do not add another slot or ID. C investigate independent actor as ultimate alternate replacing existing payoff rather than overlay; larger identity and Boss/cap impact. Recommend B as scoped research, not selection. If no legal creation/position, lawful ordinary fallback; exact number, duration, ratio and cost unresolved. Recheck sword K01-D01/D04 and K02-D07/D08 before dependent write.

**W03/dual_blade/anh_nhan/DB01-D02 — Thiên Ảnh Phân Sát identity.** A keep raw one-hit signature for both; easy but weak differentiation. B retain single-priority victim, research A Vô Tung actual movement/good angle payoff (existing 60/25/15 candidate), B Hư Ảnh committed origin + delayed payoff (15/25/60 candidate), enemy leaving origin misses; no chase, new targeting or redistribution, no root/mastery from delayed share. C propose separate specialized multi-target variant; raw cap1 / B2 HOLD and risk overlaps sword. Recommend B; all split timing/budget/collision/consumer remain HOLD and not extra damage.

**W03/dual_blade/lien_hoan/DB01-D03 — Thập Nhị.** A generic three raw hit schedule; low identity. B research 12 authored blade motions represented by existing 3 bounded damage receipt groups, not 12 new casts/crit/mastery checks; A uses distinct A01/A02 same target-generation roots max2/4s and a named sink once; B uses legal one-state early close A04/ultimate and forfeits remaining delayed/sequence payoff. Actual hit budget and timing/source gates still HOLD; interrupted/dead/changed target loses unresolved parts; no retarget/reset. C research 12 independently settled hits, exceeds source clamp and requires B2 and actual consumer validation; not recommended unless gameplay evidence warrants. Recommend B; no VFX production or runtime change.

**W03/dual_blade/huyet_nguyet/DB01-D04 — Táng Thiên HP trade.** A raw min1 HP check and generic bonus, less strategic and unsafe for automated play. B retain distinct A actual positive useful direct enemy HP recovery candidate (no shield/overkill/debit, no overheal-to-shield) and B paid burst only if actual HP remains≥30% MaxHP at eligible commit/release/first useful hit, debit once before reactions, no payment on all miss; if insufficient use ordinary lawful fallback without paid bonus, no max(1) resurrection after reflect. C research deliberately deeper near-death burst with separately approved AI retreat, HP debit/guard and Boss proof; larger risk, not selected. Recommend B; existing 17 paid ratios preserved as source, no coefficients or new lifesteal authority. Example: 10k MaxHP, raw ult 450 HP; proposed floor needs at least 3450 HP before payment under static HP, not actual implementation. Low-HP Huyết Chiến threshold ≤35% does not waive floor; no potion/guard/reflection workaround or false paid receipt.

## History and handoff
2026-12-09 — owner authorizes whole school scoped research; baseline read, cross-school governing references linked, no prior school dossier at reviewed HEAD. DB01-D01–D04 proposed, zero owner selections and zero actual runtime approval. Preserve rejected options with rationale after selections. No shared coordinator files changed in specialist write. No new tooling or routine QA; source inventory checks only. Before next selection/write fetch live PR72 and source pin, verify same school/relevant cross-school blob revision. If altered, reconcile with actual record; don't auto-rebase decisions. Next owner action answer D01–D04; next exact focus A04 Divine A or signature selected by owner. Portable S04/S05 backup only when actual scoped journal/task can be generated with existing tooling, not fabricated.


## DB02 — Ảnh Nhẫn Phản Chiếu Trảm and Thiên Ảnh Phân Sát
Owner DB01 B/B/B/B recorded; DB02 is research only, NOT_GRANTED. Source pin d476f4b3b19b936d2ea5522547217fb332b19e88. Evidence HEAD 0d99bb2b4897a41d9ab95d2f1920848989d0533e; governing Sword blob 2712a382116f2c257655ba3bad83ac56a9a1510a refreshed after concurrent revision. K01–K03 owner selections unchanged; K04 signature decisions pending, not shared clone authority. No canonical changes.

### Eight exact focus IDs
Prefix tmb.skill.dual_blade.anh_nhan. Shard blob abb28d445e26f362fe36276cdfbdd1108854deb9. All raw metal/single_target/cap1/hit1/source pending. Ratios and raw timing are not actual combat results.

| Suffix | Ratio | Range | Cast sec | CD sec | Parent |
|---|---:|---:|---:|---:|---|
| active_04.divine.a | 1.5252 | 2.704 | .485 | 14.88 | active_04.immortal.a |
| active_04.immortal.a | 1.3776 | 2.704 | .485 | 14.88 | active_04.human |
| active_04.human | 1.2 | 2.6 | .5 | 16 | none |
| active_04.divine.b | 1.488 | 2.639 | .515 | 15.68 | active_04.immortal.b |
| active_01.divine.a | 0 | 3.952 | .0776 | 11.16 | active_01.immortal.a |
| active_03.divine.a | 1.7159 | 2.704 | .4365 | 13.02 | active_03.immortal.a |
| ultimate.divine.a | 2.4784 | 3.12 | .776 | 44.64 | ultimate.immortal.a |
| ultimate.divine.b | 2.418 | 3.045 | .824 | 47.04 | ultimate.immortal.b |

A01 range not actual traveled distance. A04 zero HP cost/duration, no summon profile. Human/Tiên A04 keep progression, Divine A alternate not overlay. Five anchored B forms and A02 Tiên B null unchanged. Prior register /pending_systems_review/final_shared_contract/total_signature_skill_character_build_depth/directions/12 and /13; earlier return cut /pending_systems_review/final_shared_contract/quality_identity_reforge/branches/6/actions/3.

### Static producer/consumer evidence
- godot/src/simulation/combat/v63_dual_blade_skill_combat_system.gd blob df135f59279e662929de0f8fcdd8cf9cb2670292 L119–130,194–223: cap1/hit≤3, learning denied source pending, min1 HP precheck, generic release delegation. No clone producer.
- v63_human_skill_combat_system.gd blob 1db5ec7931d50aed8cbe8a47e156a3b77008b8e0 L1240–1287: complete_earned_mobility requires living disciple, owned skill, displacement≥.1; timestamp and eligible gear/mastery. L1288–1322 world path sets pending origin/destination/skill; order event occurs before movement. map_battle_v2.gd blob 9076223b7309a71d89981c64c36fb46d8bf3ab27 L329–338,355–362,810–822: manual move/hunt policy cancels pending; arrival within .45 calls completion. Candidate ≥1 displacement and 3s from actual completion, not cast/VFX. Need exact actor/encounter/skill/origin/destination/completion/target-generation token; existing .1 gear threshold stays unchanged.
- Base L1569–1665 rechecks legal positions/range, evenly divides raw ratio over 1–3 immediate hits for blade/dual_blade, each _deal_direct call crit/lifesteal eligible. MapBattle L1411–1526 checks living attacker/target and per-call root/gear/crit. A04/ultimate raw hit1; no delayed split or true clone. No assuming repeated calls share one crit/root budget. Consumer HOLD.
- DB01-D04 future blocker: base L1603–1665 paid bonus applied then damage before max(1,hp-cost); MapBattle L1589–1638 settlement attacker HP. This differs from selected atomic debit before reaction and 30% floor. Static concern only, no reproduced lethal reflect; no fix in DB02.
- Named Triệu Hoán comparison only: v63_summon_skill_combat_system.gd blob 178dc2f526a7b42a1a10cca05b7baec67c5ac2fe L4–15,244–302,312–427 separate candidate actor with valid spawn, HP/life, owner/encounter/cap, no full loadout or linked disciple. Source max one per owner/six active summons plus map cap. _deal_direct(owner,...,"v63_summon",false,...,false), distinct source_actor_id/origin cast, mastery once. Not authorization to copy summon feature gate, passives, attack channel or caps. Shared actor budget/admission/party/reward unresolved.

### Concept
Working label Lưỡng Ảnh Giáp Công, not canonical rename. Actual owned A01 completion ≥1 → candidate 3s window → alternate A04 on same target generation with legal owner/encounter/range/spawn/actor admission. Token once, no stacking; invalid ordinary lawful A04 fallback before commitment. A03/ultimate movement window is a separate dependency, resolve fan-out vs consumption explicitly; no accidental loss or new producer. Real clone own HP/position/local AI, targetable only under legal selectors, no forced taunt/guard, no guaranteed back-angle, free dodge/teleport, inherited loadout/gear, clone-of-clone, extra disciple/EXP/mastery/reward or shared HP. Death/owner defeat/exit/expiry/target generation change ends contract and forfeits unused payoff. HP ratio/cost/actor cap/clock HOLD.

### DB02 owner choices (all PENDING)
**W03/dual_blade/anh_nhan/DB02-D05 — count/action window.** A one clone, illustrative 3s and one strike. B one clone, illustrative 6s and two strike opportunities (recommended tactical window). C two clones, illustrative 6s, one strike each from same two-action pool; not twice damage, greater actor/collision impact. Numbers candidate only; HP inheritance and total cap HOLD.

**W03/dual_blade/anh_nhan/DB02-D06 — placement/path.** A at valid prior origin, mostly hold; B spawn at valid prior origin then own legal path to useful alternate angle (recommended); C separately validated opposite-side cell requiring legal route/collision/occupancy proof. Invalid origin/admission before commit → ordinary A04; after admission no free replacement or refund. No owner teleport/through-wall spawn.

**W03/dual_blade/anh_nhan/DB02-D07 — damage budget.** A all A04 pool assigned to finite clone action window (risk if killed/miss). B illustrative 60% initial +20% first clone strike +20% second (recommended bounded allocation; exact percentages not selected just by B). D05=A two groups, C shared 40% not per clone. C full initial A04 plus separately priced incremental finite clone allowance, independent cost/balance/admission review; not recommended within freeze. Example raw 1.5252 = .91512+.30504+.30504 premitigation, not actual HP. Crit/guard/rounding can differ. No extra mastery/crit/gear/root or redistribution after miss. Source hit1 remains. A04 cannot siphon A03/ultimate pool.

**W03/dual_blade/anh_nhan/DB02-D08 — AI coordination.** A both strikes autonomous when legal on original target. B first independent legal strike; second reserved for actual useful owner A03/ultimate settlement on same live target-generation within lifetime (recommended). If unavailable/miss/death/expiry share lost. C both require named owner settlement, often idle. D05=A first independent only under B; C one opportunity each. No predictive AI, guaranteed payoff, retarget, CD reset or new skill root. Exact producer/settlement provenance HOLD.

Example A01 real completion → A04 admitted at legal origin → original release → clone moves and lands first legal strike → owner A03 actual hit → second clone strike if still legal. Ultimate can substitute A03, never third action. If target dies or clone killed, no retarget/refund/extra loot. Boss normal lawful targeting, no immunity/aggro/control override. Vô Tung ultimate independent raw 2.4784 and prior 60/25/15; Hư Ảnh 2.418 and prior 15/25/60 delayed point-lock; no extra A04 pool. B13 Truy Phong actual owner .1 vs candidate 1, clone movement not trigger gear/Phù/Chân Văn/Pháp Bảo/mastery; B14 Sát Tinh actual owner crit not clone inherited. B15/B16 unchanged. Root OFF, typed identity/earned gear HOLD.

Governing W01/sword/ngu_kiem/K01-D01=C,D04=B optional school-specific clones, K02-D07=A,D08=B whitelist/independent actor and finite budget; K03-D09=B,D10=B only Sword AoE, no cap override. Reviewed revised Sword blob above; first write stopped because governing revision changed; actual reread confirmed prior choices unchanged and K04 pending. Next after D05–D08 selection resolve HP inheritance, A01 token fan-out, shared actor admission and receipt/timing semantics. No S04/S05 journal/backup produced, no browser import claim. Static research only. No changes runtime, Save, CI, VFX, tooling, main, shared coordinator files.

