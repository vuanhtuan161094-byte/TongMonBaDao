# W01 Ngự Kiếm — Grandmaster candidate

Source b945bc04d0d9f18859239f46f8aa03f275468cf9 | 2026-12-07 ICT | Draft PR72 | owner A selected M17 damage envelope only. M01–M14 locked. M15/16/18–22, utility and node behavior remain candidates. No gameplay, game data, Save, EXP/Core/Boss/+25, economy, VFX, CI change, no merge.

[Coordinator](TMB_GRANDMASTER_SWORD_DESIGN_20261207.md) · [exact 59 node manifest](TMB_SKILL_RESEARCH_W01_NGU_KIEM_NODES.json). 11 families and six shared read-only refs.

## R0 — source and learning

54 direct route declarations; 5 derived forms; 0 missing rare routes. All original raw values and route rows retained, no learned grant. Actor/sect gate, actual map and receipt, raw mastery, predecessor, funding, study availability and completion remain required.

| Technique | Realm | Channel | Source effects flag |
|---|---:|---|---|
| Ngự Kiếm Tâm Pháp | 1 | direct_damage | false |
| Ngự Kiếm · Vân Du · Tiên Giai | 11 | direct_damage | false |
| Ngự Kiếm · Vân Du · Thần Giai I | 21 | direct_damage | false |
| Ngự Kiếm · Vân Du · Thần Giai II | 25 | direct_damage | false |
| Ngự Kiếm · Vân Du · Thần Giai III | 29 | direct_damage | false |
| Ngự Kiếm · Kiếm Trận · Tiên Giai | 11 | direct_damage | false |
| Ngự Kiếm · Kiếm Trận · Thần Giai I | 21 | direct_damage | false |
| Ngự Kiếm · Kiếm Trận · Thần Giai II | 25 | direct_damage | false |
| Ngự Kiếm · Kiếm Trận · Thần Giai III | 29 | direct_damage | false |

## R1 — identity and six-lineage contrast

Giữ tầm → đòn đơn/cụm/tuyến → chọn tâm hoặc địch nguy hiểm → burst. Địch tản cụm/áp sát làm giảm lợi thế; không miễn kiểm tra đường bay.

A Vân Du / B Kiếm Trận. Exact catalogue labels; no rename. Damage existing combined ATK; Body independent.

## R2 — realms

Incorporate 30 paired rows of [prior lab](TMB_MASTER_GAME_DESIGN_LAB_20261207.md) §3–4 and coordinator §4. R1–10 Human; R11 earned Tiên; Body12 separate; R15 visual Tướng; R18 Vực HOLD; R21 Thần/rare; R25/29 technique; R30 Chứng Đạo. No added realm/level gate, no automatic grant.

## R3 — each family, every node

| Human family | Base role | A proposal | B proposal | Counterplay |
|---|---|---|---|---|
| Phi Kiếm Truy Ảnh | Phi Kiếm: áp lực đơn đích tầm xa. | Ưu tiên địch đang đe dọa đồng đội nếu hợp lệ. | Ưu tiên đích trung tâm cụm cho lần AoE sau. | Đích chết/ra tầm lúc release: miss; không đổi đích miễn phí. |
| Kiếm Vũ Hồi Phong | Kiếm Vũ: circle, ưu tiên cụm ≥2 nếu còn lựa chọn, fallback một đích. | Tâm vùng chứa địch nguy hiểm. | Tâm tối đa số đích trong radius. | Rời bán kính, giữ cap nguồn. |
| Tứ Phương Phi Nhận | Tứ Phương: xuyên tuyến đã commit. | Tuyến chứa địch áp sát/đe dọa đồng đội. | Tối đa đích thật trong hành lang. | Bước ngang khỏi tuyến; không tự xoay heading. |
| Kiếm Quang Hồi Chủ | Kiếm Quang: đòn theo sau chiêu Ngự, fallback đơn đích. | Ưu tiên địch đuổi gần trước khi đổi thế. | Ưu tiên đích còn sống của tâm lệnh trước. | Không hồi HP hoặc thêm hit khi kiếm quay lại. |
| Vạn Kiếm Quy Tông | Vạn Kiếm: burst circle ở tâm đã chọn. | Vùng có địch nguy hiểm/đáng dồn lực. | Cụm đông nhất, tâm cố định; hold tối đa 8s. | Địch ra vùng lúc impact hoặc cast hủy hợp lệ; kiếm vẽ không thêm hit. |
| Kiếm Ý Dẫn Đường | Outgoing delta cá nhân. | Đề xuất scope gói đơn đích. | Scope circle/line. | Không nhân ATK/Core hoặc cộng hai channel. |
| Tâm Kiếm Đồng Minh | Crit delta cá nhân. | Scope active01/04. | Scope active02/03. | Không guarantee crit hoặc aura đồng đội. |
| Tụ Phong Ngự Nhận | Cast-speed delta. | Scope đơn đích. | Scope circle/line. | Giữ windup/recovery. |
| Ngự Kiếm Truy Cơ | Cooldown recovery delta. | Scope active01/04. | Scope active02/03. | Không reset CD hoặc cộng theo target. |
| Vạn Nhận Quy Nhất | Outgoing delta đại chiêu, đề xuất tách scope passive01. | Đại chiêu đánh đích đáng dồn lực. | Đại chiêu cụm, rare cùng nhóm. | Không stack parent + rare. |
| Ngự Kiếm Chân Ý | Chân Ý dẫn xuất. | Vân Du. | Kiếm Trận. | Không grant hoặc stack nhiều thế hệ. |

12-slot build: 1+1 common,4 active,1 ultimate,5 passive; innate derived, 1 main+2 aux. One active form per family, branch A/B exclusive. All 59 original source nodes have exact timing, geometry, acquisition, effect channel, role, variant, level values, event/XP contract, VFX semantics and unresolved gate in manifest.

| Node | Effect | Source magnitude | Lv100 candidate | Disposition |
|---|---|---|---|---|
| Phi Kiếm Truy Ảnh | damage | 1.35 | {"damage_ratio":8.1} | REFINE_PROPOSED |
| Phi Kiếm Truy Ảnh · Vân Du | damage | 1.458 | {"damage_ratio":8.748} | REFINE_PROPOSED |
| Phi Kiếm Truy Ảnh · Kiếm Trận | damage | 1.5163 | {"damage_ratio":9.0978} | REFINE_PROPOSED |
| Phi Kiếm Truy Ảnh · Vân Du Thiên Ấn | damage | 1.566 | {"damage_ratio":9.396} | REFINE_PROPOSED |
| Phi Kiếm Truy Ảnh · Kiếm Trận Thiên Ấn | damage | 1.6286 | {"damage_ratio":9.7716} | REFINE_PROPOSED |
| Kiếm Vũ Hồi Phong | damage | 0.82 | {"damage_ratio":4.92} | REFINE_PROPOSED |
| Kiếm Vũ Hồi Phong · Vân Du | damage | 0.8856 | {"damage_ratio":5.3136} | REFINE_PROPOSED |
| Kiếm Vũ Hồi Phong · Kiếm Trận | damage | 0.921 | {"damage_ratio":5.526} | REFINE_PROPOSED |
| Kiếm Vũ Hồi Phong · Vân Du Thiên Ấn | damage | 0.9512 | {"damage_ratio":5.7072} | REFINE_PROPOSED |
| Kiếm Vũ Hồi Phong · Kiếm Trận Thiên Ấn | damage | 0.9892 | {"damage_ratio":5.9352} | REFINE_PROPOSED |
| Tứ Phương Phi Nhận | damage | 1 | {"damage_ratio":6} | REFINE_PROPOSED |
| Tứ Phương Phi Nhận · Vân Du | damage | 1.08 | {"damage_ratio":6.48} | REFINE_PROPOSED |
| Tứ Phương Phi Nhận · Kiếm Trận | damage | 1.1232 | {"damage_ratio":6.7392} | REFINE_PROPOSED |
| Tứ Phương Phi Nhận · Vân Du Thiên Ấn | damage | 1.16 | {"damage_ratio":6.96} | REFINE_PROPOSED |
| Tứ Phương Phi Nhận · Kiếm Trận Thiên Ấn | damage | 1.2064 | {"damage_ratio":7.2384} | REFINE_PROPOSED |
| Kiếm Quang Hồi Chủ | damage | 1.45 | {"damage_ratio":8.7} | REFINE_PROPOSED |
| Kiếm Quang Hồi Chủ · Vân Du | damage | 1.566 | {"damage_ratio":9.396} | REFINE_PROPOSED |
| Kiếm Quang Hồi Chủ · Kiếm Trận | damage | 1.6286 | {"damage_ratio":9.7716} | REFINE_PROPOSED |
| Kiếm Quang Hồi Chủ · Vân Du Thiên Ấn | damage | 1.682 | {"damage_ratio":10.092} | REFINE_PROPOSED |
| Kiếm Quang Hồi Chủ · Kiếm Trận Thiên Ấn | damage | 1.7493 | {"damage_ratio":10.4958} | REFINE_PROPOSED |
| Vạn Kiếm Quy Tông | damage | 3 | {"damage_ratio":24} | REFINE_PROPOSED |
| Vạn Kiếm Quy Tông · Vân Du | damage | 3.24 | {"damage_ratio":25.92} | REFINE_PROPOSED |
| Vạn Kiếm Quy Tông · Kiếm Trận | damage | 3.3696 | {"damage_ratio":26.9568} | REFINE_PROPOSED |
| Vạn Kiếm Quy Tông · Vân Du Thiên Ấn | damage | 3.48 | {"damage_ratio":27.84} | REFINE_PROPOSED |
| Vạn Kiếm Quy Tông · Kiếm Trận Thiên Ấn | damage | 3.6192 | {"damage_ratio":28.9536} | REFINE_PROPOSED |
| Vạn Kiếm Quy Tông · Vạn Lý Kiếm Tâm | damage | 3.72 | {"damage_ratio":29.76} | REFINE_PROPOSED |
| Vạn Kiếm Quy Tông · Kiếm Trận Quy Nhất | damage | 3.8688 | {"damage_ratio":30.9504} | REFINE_PROPOSED |
| Kiếm Ý Dẫn Đường | passive | {"outgoing_factor":0.02} | {"passive_modifier_candidate":{"outgoing_factor":0.04}} | REFINE_PROPOSED |
| Kiếm Ý Dẫn Đường · Vân Du | passive | {"outgoing_factor":0.0216} | {"passive_modifier_candidate":{"outgoing_factor":0.0432}} | REFINE_PROPOSED |
| Kiếm Ý Dẫn Đường · Kiếm Trận | passive | {"outgoing_factor":0.0225} | {"passive_modifier_candidate":{"outgoing_factor":0.045}} | REFINE_PROPOSED |
| Kiếm Ý Dẫn Đường · Vân Du Thiên Ấn | passive | {"outgoing_factor":0.0232} | {"passive_modifier_candidate":{"outgoing_factor":0.0464}} | REFINE_PROPOSED |
| Kiếm Ý Dẫn Đường · Kiếm Trận Thiên Ấn | passive | {"outgoing_factor":0.0241} | {"passive_modifier_candidate":{"outgoing_factor":0.0482}} | REFINE_PROPOSED |
| Tâm Kiếm Đồng Minh | passive | {"crit_bonus":0.02} | {"passive_modifier_candidate":{"crit_bonus":0.04}} | REFINE_PROPOSED |
| Tâm Kiếm Đồng Minh · Vân Du | passive | {"crit_bonus":0.0216} | {"passive_modifier_candidate":{"crit_bonus":0.0432}} | REFINE_PROPOSED |
| Tâm Kiếm Đồng Minh · Kiếm Trận | passive | {"crit_bonus":0.0225} | {"passive_modifier_candidate":{"crit_bonus":0.045}} | REFINE_PROPOSED |
| Tâm Kiếm Đồng Minh · Vân Du Thiên Ấn | passive | {"crit_bonus":0.0232} | {"passive_modifier_candidate":{"crit_bonus":0.0464}} | REFINE_PROPOSED |
| Tâm Kiếm Đồng Minh · Kiếm Trận Thiên Ấn | passive | {"crit_bonus":0.0241} | {"passive_modifier_candidate":{"crit_bonus":0.0482}} | REFINE_PROPOSED |
| Tụ Phong Ngự Nhận | passive | {"cast_speed_factor":0.025} | {"passive_modifier_candidate":{"cast_speed_factor":0.0375}} | REFINE_PROPOSED |
| Tụ Phong Ngự Nhận · Vân Du | passive | {"cast_speed_factor":0.027} | {"passive_modifier_candidate":{"cast_speed_factor":0.0405}} | REFINE_PROPOSED |
| Tụ Phong Ngự Nhận · Kiếm Trận | passive | {"cast_speed_factor":0.0281} | {"passive_modifier_candidate":{"cast_speed_factor":0.04215}} | REFINE_PROPOSED |
| Tụ Phong Ngự Nhận · Vân Du Thiên Ấn | passive | {"cast_speed_factor":0.029} | {"passive_modifier_candidate":{"cast_speed_factor":0.0435}} | REFINE_PROPOSED |
| Tụ Phong Ngự Nhận · Kiếm Trận Thiên Ấn | passive | {"cast_speed_factor":0.0302} | {"passive_modifier_candidate":{"cast_speed_factor":0.0453}} | REFINE_PROPOSED |
| Ngự Kiếm Truy Cơ | passive | {"cooldown_recovery_factor":0.025} | {"passive_modifier_candidate":{"cooldown_recovery_factor":0.0375}} | REFINE_PROPOSED |
| Ngự Kiếm Truy Cơ · Vân Du | passive | {"cooldown_recovery_factor":0.027} | {"passive_modifier_candidate":{"cooldown_recovery_factor":0.0405}} | REFINE_PROPOSED |
| Ngự Kiếm Truy Cơ · Kiếm Trận | passive | {"cooldown_recovery_factor":0.0281} | {"passive_modifier_candidate":{"cooldown_recovery_factor":0.04215}} | REFINE_PROPOSED |
| Ngự Kiếm Truy Cơ · Vân Du Thiên Ấn | passive | {"cooldown_recovery_factor":0.029} | {"passive_modifier_candidate":{"cooldown_recovery_factor":0.0435}} | REFINE_PROPOSED |
| Ngự Kiếm Truy Cơ · Kiếm Trận Thiên Ấn | passive | {"cooldown_recovery_factor":0.0302} | {"passive_modifier_candidate":{"cooldown_recovery_factor":0.0453}} | REFINE_PROPOSED |
| Vạn Nhận Quy Nhất | passive | {"outgoing_factor":0.03} | {"passive_modifier_candidate":{"outgoing_factor":0.06}} | REFINE_PROPOSED |
| Vạn Nhận Quy Nhất · Vân Du | passive | {"outgoing_factor":0.0324} | {"passive_modifier_candidate":{"outgoing_factor":0.0648}} | REFINE_PROPOSED |
| Vạn Nhận Quy Nhất · Kiếm Trận | passive | {"outgoing_factor":0.0337} | {"passive_modifier_candidate":{"outgoing_factor":0.0674}} | REFINE_PROPOSED |
| Vạn Nhận Quy Nhất · Vân Du Thiên Ấn | passive | {"outgoing_factor":0.0348} | {"passive_modifier_candidate":{"outgoing_factor":0.0696}} | REFINE_PROPOSED |
| Vạn Nhận Quy Nhất · Kiếm Trận Thiên Ấn | passive | {"outgoing_factor":0.0362} | {"passive_modifier_candidate":{"outgoing_factor":0.0724}} | REFINE_PROPOSED |
| Vạn Nhận Quy Nhất · Vạn Lý Kiếm Tâm | passive | {"outgoing_factor":0.0348} | {"passive_modifier_candidate":{"outgoing_factor":0.0696}} | REFINE_PROPOSED |
| Vạn Nhận Quy Nhất · Kiếm Trận Quy Nhất | passive | {"outgoing_factor":0.0362} | {"passive_modifier_candidate":{"outgoing_factor":0.0724}} | REFINE_PROPOSED |
| Ngự Kiếm Chân Ý | innate | {"outgoing_factor":0.02} | derived unchanged | KEEP |
| Ngự Kiếm Chân Ý · Vân Du | innate | {"outgoing_factor":0.0216} | derived unchanged | KEEP |
| Ngự Kiếm Chân Ý · Kiếm Trận | innate | {"outgoing_factor":0.0225} | derived unchanged | KEEP |
| Ngự Kiếm Chân Ý · Vân Du Thiên Ấn | innate | {"outgoing_factor":0.0232} | derived unchanged | KEEP |
| Ngự Kiếm Chân Ý · Kiếm Trận Thiên Ấn | innate | {"outgoing_factor":0.0241} | derived unchanged | KEEP |

## R4 — AI/advanced/counterplay

Use actual observable threat, target geometry, legal action and stable fallback. Solo normal/elite: real eligible target. Six-party: same party/cap and actual contribution, no artificial reward. Mobile target outside committed geometry misses; cancel only authorized, no CD reset. Death/expiry no new cast, stale protection or proc. Boss unchanged. Real Vực/Tắc/Pháp Thân effects HOLD; semantic identity only. See shared source issues and executed pure contract fixtures in coordinator; not native tests.

## R5 — VFX / handoff

Source keys unchanged, actual caster/target/path anchor, projection25:13, real cast/release/hit/status/expiry only. Visual copies not hit count. VFX HOLD. 20/20 combined static/paper checks. Owner review remaining shared decisions, names, rare, burst and consumer before wave2. RESEARCH_CANDIDATE.


## Final-review reconciliation (2026-12-07)
Read [coordinator §10](TMB_GRANDMASTER_SWORD_DESIGN_20261207.md#10-final-review-candidate--owner-gate) and `final_review` in the existing node manifest for the current proposal. Original `source`, `source_route` and earlier `design` values are retained as historical baseline; explicit final-review candidate parameters supersede only earlier candidate suggestions, not gameplay. Shared Grandmaster caps selected, other M15–M22 and node deltas pending approval. The 6048 paired fixtures and 22 new assertions are offline contract checks, not Godot/Save/AI acceptance. Common higher basic/mobility forms are derived; innate has no personal mastery. No actual route, game data, runtime or VFX changes.
Vân Du prioritizes actual threatened targets and retains the source range advantage; Kiếm Trận prioritizes cluster geometry. Offensive ultimate minimum world warning Human/A 3.5s, B 4s, fixed source circle center and unchanged hit budget. Context scopes distinguish ordinary damage vs ultimate, crit/tempo on authored families. No source ratio, radius or target-cap changes proposed for Ngự Kiếm. Persistent Vực/Tắc remains HOLD.
