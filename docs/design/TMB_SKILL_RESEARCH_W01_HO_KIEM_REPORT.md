# W01 Hộ Kiếm — Grandmaster candidate

Source b945bc04d0d9f18859239f46f8aa03f275468cf9 | 2026-12-07 ICT | Draft PR72 | owner A selected M17 damage envelope only. M01–M14 locked. M15/16/18–22, utility and node behavior remain candidates. No gameplay, game data, Save, EXP/Core/Boss/+25, economy, VFX, CI change, no merge.

[Coordinator](TMB_GRANDMASTER_SWORD_DESIGN_20261207.md) · [exact 59 node manifest](TMB_SKILL_RESEARCH_W01_HO_KIEM_NODES.json). 11 families and six shared read-only refs.

## R0 — source and learning

52 direct route declarations; 5 derived forms; 2 missing rare routes. All original raw values and route rows retained, no learned grant. Actor/sect gate, actual map and receipt, raw mastery, predecessor, funding, study availability and completion remain required.

| Technique | Realm | Channel | Source effects flag |
|---|---:|---|---|
| Hộ Kiếm Tâm Pháp | 1 | damage_reduction | false |
| Hộ Kiếm · Thiết Bích · Tiên Giai | 11 | damage_reduction | false |
| Hộ Kiếm · Thiết Bích · Thần Giai I | 21 | damage_reduction | false |
| Hộ Kiếm · Thiết Bích · Thần Giai II | 25 | damage_reduction | false |
| Hộ Kiếm · Thiết Bích · Thần Giai III | 29 | damage_reduction | false |
| Hộ Kiếm · Hồi Kiếm · Tiên Giai | 11 | damage_reduction | false |
| Hộ Kiếm · Hồi Kiếm · Thần Giai I | 21 | damage_reduction | false |
| Hộ Kiếm · Hồi Kiếm · Thần Giai II | 25 | damage_reduction | false |
| Hộ Kiếm · Hồi Kiếm · Thần Giai III | 29 | damage_reduction | false |

## R1 — identity and six-lineage contrast

Quan sát đòn đến → tự hộ hoặc hộ nhóm đúng cap → chống đỡ → phản công. Đòn ngoài cửa sổ/đội hình giãn giảm hiệu quả; không bất tử.

A Thiết Bích / B Hồi Kiếm. Exact catalogue labels; no rename. Damage existing combined ATK; Body independent.

## R2 — realms

Incorporate 30 paired rows of [prior lab](TMB_MASTER_GAME_DESIGN_LAB_20261207.md) §3–4 and coordinator §4. R1–10 Human; R11 earned Tiên; Body12 separate; R15 visual Tướng; R18 Vực HOLD; R21 Thần/rare; R25/29 technique; R30 Chứng Đạo. No added realm/level gate, no automatic grant.

## R3 — each family, every node

| Human family | Base role | A proposal | B proposal | Counterplay |
|---|---|---|---|---|
| Kiếm Bích Hộ Thân | Kiếm Bích: mitigation guard, mặc định self theo source. | Tự hộ khi gánh đòn; ally bị đe dọa nếu selector được duyệt. | Tự hộ lúc đòn đến để có phản lực thật. | Không threat/redundant guard thì skip; same party/range. |
| Hồi Kiếm Phản Thế | Hồi Kiếm Phản Thế: đòn active damage đơn đích. | Địch đang uy hiếp đồng đội gần. | Kẻ vừa đánh mình nếu còn tầm. | Mất tầm fallback; không hit miễn phí từ reflect. |
| Liên Tâm Kiếm Thuẫn | Liên Tâm: guard circle, tâm self theo source, cap3. | Đề xuất tâm hợp lệ bảo vệ nhiều ally chịu áp lực. | Giữ tâm self, phản lực vẫn thuộc defender có passive. | Giãn đội hình, khác party hoặc guard dư thừa. |
| Thiên Cương Hộ Mệnh | Thiên Cương: damage tuyến ngắn, không heal. | Tuyến địch gây áp lực trước đội hình. | Tuyến có kẻ vừa tấn công. | Ngoài hành lang không trúng; không free guard. |
| Thiên Cương Kiếm Giới | Thiên Cương Kiếm Giới: guard circle, không capacity shield/damage. | Giữ cụm hộ trước đợt nặng. | Cửa sổ cho actor có reflect, không truyền passive. | Hết duration; guard expiry/attribution phải sửa thiết kế. |
| Kiếm Tâm Hộ Chủ | Guard residual delta. | Scope bản thân khi đang guard. | Scope bản thân có đòn đến. | Không nhân residual ngược, không miễn nhiễm. |
| Cương Khí Giữ Thành | Guard residual delta. | Giữ vị trí hộ vệ. | Giữ phòng thủ khi phản công. | Không chuyển modifier caster cho ally. |
| Thủ Thế Bất Loạn | Guard residual delta. | Áp lực thật. | Actual direct incoming. | Không kéo dài guard mạnh bằng refresh yếu. |
| Hồi Phong Phản Chiếu | Reflect source strongest-only. | Counter hữu hạn trên actor đã học. | Trả lực actual mitigation của mình. | Không cộng reflect, không đệ quy; .30 cap trước gear. |
| Thiết Bích Lưu Quang | Reflect source cao hơn, có thể lấn passive04. | Strongest-only; rare A thay parent. | Strongest-only; rare B thay parent. | REWORK nếu passive04 bị vô dụng; không thêm proc ngầm. |
| Hộ Kiếm Chân Ý | Chân Ý guard dẫn xuất. | Thiết Bích. | Hồi Kiếm. | Không grant guard toàn nhóm. |

12-slot build: 1+1 common,4 active,1 ultimate,5 passive; innate derived, 1 main+2 aux. One active form per family, branch A/B exclusive. All 59 original source nodes have exact timing, geometry, acquisition, effect channel, role, variant, level values, event/XP contract, VFX semantics and unresolved gate in manifest.

| Node | Effect | Source magnitude | Lv100 candidate | Disposition |
|---|---|---|---|---|
| Kiếm Bích Hộ Thân | guard | 0.16 | {"guard_reduction":0.407296,"remaining_factor":0.592704} | REFINE_PROPOSED |
| Kiếm Bích Hộ Thân · Thiết Bích | guard | 0.1728 | {"guard_reduction":0.43398,"remaining_factor":0.56602} | REFINE_PROPOSED |
| Kiếm Bích Hộ Thân · Hồi Kiếm | guard | 0.1797 | {"guard_reduction":0.448027,"remaining_factor":0.551973} | REFINE_PROPOSED |
| Kiếm Bích Hộ Thân · Thiết Bích Thiên Ấn | guard | 0.1856 | {"guard_reduction":0.459851,"remaining_factor":0.540149} | REFINE_PROPOSED |
| Kiếm Bích Hộ Thân · Hồi Kiếm Thiên Ấn | guard | 0.193 | {"guard_reduction":0.474442,"remaining_factor":0.525558} | REFINE_PROPOSED |
| Hồi Kiếm Phản Thế | damage | 1.05 | {"damage_ratio":6.3} | REFINE_PROPOSED |
| Hồi Kiếm Phản Thế · Thiết Bích | damage | 1.134 | {"damage_ratio":6.804} | REFINE_PROPOSED |
| Hồi Kiếm Phản Thế · Hồi Kiếm | damage | 1.1794 | {"damage_ratio":7.0764} | REFINE_PROPOSED |
| Hồi Kiếm Phản Thế · Thiết Bích Thiên Ấn | damage | 1.218 | {"damage_ratio":7.308} | REFINE_PROPOSED |
| Hồi Kiếm Phản Thế · Hồi Kiếm Thiên Ấn | damage | 1.2667 | {"damage_ratio":7.6002} | REFINE_PROPOSED |
| Liên Tâm Kiếm Thuẫn | guard | 0.13 | {"guard_reduction":0.341497,"remaining_factor":0.658503} | REFINE_PROPOSED |
| Liên Tâm Kiếm Thuẫn · Thiết Bích | guard | 0.1404 | {"guard_reduction":0.364831,"remaining_factor":0.635169} | REFINE_PROPOSED |
| Liên Tâm Kiếm Thuẫn · Hồi Kiếm | guard | 0.146 | {"guard_reduction":0.377164,"remaining_factor":0.622836} | REFINE_PROPOSED |
| Liên Tâm Kiếm Thuẫn · Thiết Bích Thiên Ấn | guard | 0.1508 | {"guard_reduction":0.387607,"remaining_factor":0.612393} | REFINE_PROPOSED |
| Liên Tâm Kiếm Thuẫn · Hồi Kiếm Thiên Ấn | guard | 0.1568 | {"guard_reduction":0.400496,"remaining_factor":0.599504} | REFINE_PROPOSED |
| Thiên Cương Hộ Mệnh | damage | 1.25 | {"damage_ratio":7.5} | REFINE_PROPOSED |
| Thiên Cương Hộ Mệnh · Thiết Bích | damage | 1.35 | {"damage_ratio":8.1} | REFINE_PROPOSED |
| Thiên Cương Hộ Mệnh · Hồi Kiếm | damage | 1.404 | {"damage_ratio":8.424} | REFINE_PROPOSED |
| Thiên Cương Hộ Mệnh · Thiết Bích Thiên Ấn | damage | 1.45 | {"damage_ratio":8.7} | REFINE_PROPOSED |
| Thiên Cương Hộ Mệnh · Hồi Kiếm Thiên Ấn | damage | 1.508 | {"damage_ratio":9.048} | REFINE_PROPOSED |
| Thiên Cương Kiếm Giới | guard | 0.26 | {"guard_reduction":0.55,"remaining_factor":0.45} | REFINE_PROPOSED |
| Thiên Cương Kiếm Giới · Thiết Bích | guard | 0.2808 | {"guard_reduction":0.55,"remaining_factor":0.45} | REFINE_PROPOSED |
| Thiên Cương Kiếm Giới · Hồi Kiếm | guard | 0.292 | {"guard_reduction":0.55,"remaining_factor":0.45} | REFINE_PROPOSED |
| Thiên Cương Kiếm Giới · Thiết Bích Thiên Ấn | guard | 0.3016 | {"guard_reduction":0.55,"remaining_factor":0.45} | REFINE_PROPOSED |
| Thiên Cương Kiếm Giới · Hồi Kiếm Thiên Ấn | guard | 0.3137 | {"guard_reduction":0.55,"remaining_factor":0.45} | REFINE_PROPOSED |
| Thiên Cương Kiếm Giới · Hồi Thiên Kiếm Tâm | guard | 0.3224 | {"guard_reduction":0.55,"remaining_factor":0.45} | HOLD |
| Thiên Cương Kiếm Giới · Phản Chiếu Thiên Cương | guard | 0.3353 | {"guard_reduction":0.55,"remaining_factor":0.45} | HOLD |
| Kiếm Tâm Hộ Chủ | passive | {"guard_factor":0.97} | {"passive_modifier_candidate":{"guard_factor":0.94}} | REFINE_PROPOSED |
| Kiếm Tâm Hộ Chủ · Thiết Bích | passive | {"guard_factor":0.9676} | {"passive_modifier_candidate":{"guard_factor":0.9352}} | REFINE_PROPOSED |
| Kiếm Tâm Hộ Chủ · Hồi Kiếm | passive | {"guard_factor":0.9663} | {"passive_modifier_candidate":{"guard_factor":0.9326}} | REFINE_PROPOSED |
| Kiếm Tâm Hộ Chủ · Thiết Bích Thiên Ấn | passive | {"guard_factor":0.9652} | {"passive_modifier_candidate":{"guard_factor":0.9304}} | REFINE_PROPOSED |
| Kiếm Tâm Hộ Chủ · Hồi Kiếm Thiên Ấn | passive | {"guard_factor":0.9638} | {"passive_modifier_candidate":{"guard_factor":0.9276}} | REFINE_PROPOSED |
| Cương Khí Giữ Thành | passive | {"guard_factor":0.965} | {"passive_modifier_candidate":{"guard_factor":0.93}} | REFINE_PROPOSED |
| Cương Khí Giữ Thành · Thiết Bích | passive | {"guard_factor":0.9622} | {"passive_modifier_candidate":{"guard_factor":0.9244}} | REFINE_PROPOSED |
| Cương Khí Giữ Thành · Hồi Kiếm | passive | {"guard_factor":0.9607} | {"passive_modifier_candidate":{"guard_factor":0.9214}} | REFINE_PROPOSED |
| Cương Khí Giữ Thành · Thiết Bích Thiên Ấn | passive | {"guard_factor":0.9594} | {"passive_modifier_candidate":{"guard_factor":0.9188}} | REFINE_PROPOSED |
| Cương Khí Giữ Thành · Hồi Kiếm Thiên Ấn | passive | {"guard_factor":0.9578} | {"passive_modifier_candidate":{"guard_factor":0.9156}} | REFINE_PROPOSED |
| Thủ Thế Bất Loạn | passive | {"guard_factor":0.98} | {"passive_modifier_candidate":{"guard_factor":0.96}} | REFINE_PROPOSED |
| Thủ Thế Bất Loạn · Thiết Bích | passive | {"guard_factor":0.9784} | {"passive_modifier_candidate":{"guard_factor":0.9568}} | REFINE_PROPOSED |
| Thủ Thế Bất Loạn · Hồi Kiếm | passive | {"guard_factor":0.9775} | {"passive_modifier_candidate":{"guard_factor":0.955}} | REFINE_PROPOSED |
| Thủ Thế Bất Loạn · Thiết Bích Thiên Ấn | passive | {"guard_factor":0.9768} | {"passive_modifier_candidate":{"guard_factor":0.9536}} | REFINE_PROPOSED |
| Thủ Thế Bất Loạn · Hồi Kiếm Thiên Ấn | passive | {"guard_factor":0.9759} | {"passive_modifier_candidate":{"guard_factor":0.9518}} | REFINE_PROPOSED |
| Hồi Phong Phản Chiếu | passive | {"absorbed_reflect_ratio":0.12} | {"passive_modifier_candidate":{"absorbed_reflect_ratio":0.18}} | REWORK_PROPOSED |
| Hồi Phong Phản Chiếu · Thiết Bích | passive | {"absorbed_reflect_ratio":0.1296} | {"passive_modifier_candidate":{"absorbed_reflect_ratio":0.1944}} | REWORK_PROPOSED |
| Hồi Phong Phản Chiếu · Hồi Kiếm | passive | {"absorbed_reflect_ratio":0.1348} | {"passive_modifier_candidate":{"absorbed_reflect_ratio":0.2022}} | REWORK_PROPOSED |
| Hồi Phong Phản Chiếu · Thiết Bích Thiên Ấn | passive | {"absorbed_reflect_ratio":0.1392} | {"passive_modifier_candidate":{"absorbed_reflect_ratio":0.2088}} | REWORK_PROPOSED |
| Hồi Phong Phản Chiếu · Hồi Kiếm Thiên Ấn | passive | {"absorbed_reflect_ratio":0.1448} | {"passive_modifier_candidate":{"absorbed_reflect_ratio":0.2172}} | REWORK_PROPOSED |
| Thiết Bích Lưu Quang | passive | {"absorbed_reflect_ratio":0.16} | {"passive_modifier_candidate":{"absorbed_reflect_ratio":0.24}} | REWORK_PROPOSED |
| Thiết Bích Lưu Quang · Thiết Bích | passive | {"absorbed_reflect_ratio":0.1728} | {"passive_modifier_candidate":{"absorbed_reflect_ratio":0.2592}} | REWORK_PROPOSED |
| Thiết Bích Lưu Quang · Hồi Kiếm | passive | {"absorbed_reflect_ratio":0.1797} | {"passive_modifier_candidate":{"absorbed_reflect_ratio":0.26955}} | REWORK_PROPOSED |
| Thiết Bích Lưu Quang · Thiết Bích Thiên Ấn | passive | {"absorbed_reflect_ratio":0.1856} | {"passive_modifier_candidate":{"absorbed_reflect_ratio":0.2784}} | REWORK_PROPOSED |
| Thiết Bích Lưu Quang · Hồi Kiếm Thiên Ấn | passive | {"absorbed_reflect_ratio":0.193} | {"passive_modifier_candidate":{"absorbed_reflect_ratio":0.2895}} | REWORK_PROPOSED |
| Thiết Bích Lưu Quang · Hồi Thiên Kiếm Tâm | passive | {"absorbed_reflect_ratio":0.1856} | {"passive_modifier_candidate":{"absorbed_reflect_ratio":0.2784}} | REWORK_PROPOSED |
| Thiết Bích Lưu Quang · Phản Chiếu Thiên Cương | passive | {"absorbed_reflect_ratio":0.193} | {"passive_modifier_candidate":{"absorbed_reflect_ratio":0.2895}} | REWORK_PROPOSED |
| Hộ Kiếm Chân Ý | innate | {"guard_factor":0.98} | derived unchanged | KEEP |
| Hộ Kiếm Chân Ý · Thiết Bích | innate | {"guard_factor":0.9784} | derived unchanged | KEEP |
| Hộ Kiếm Chân Ý · Hồi Kiếm | innate | {"guard_factor":0.9775} | derived unchanged | KEEP |
| Hộ Kiếm Chân Ý · Thiết Bích Thiên Ấn | innate | {"guard_factor":0.9768} | derived unchanged | KEEP |
| Hộ Kiếm Chân Ý · Hồi Kiếm Thiên Ấn | innate | {"guard_factor":0.9759} | derived unchanged | KEEP |

## R4 — AI/advanced/counterplay

Use actual observable threat, target geometry, legal action and stable fallback. Solo normal/elite: real eligible target. Six-party: same party/cap and actual contribution, no artificial reward. Mobile target outside committed geometry misses; cancel only authorized, no CD reset. Death/expiry no new cast, stale protection or proc. Boss unchanged. Real Vực/Tắc/Pháp Thân effects HOLD; semantic identity only. See shared source issues and executed pure contract fixtures in coordinator; not native tests.

## R5 — VFX / handoff

Source keys unchanged, actual caster/target/path anchor, projection25:13, real cast/release/hit/status/expiry only. Visual copies not hit count. VFX HOLD. 20/20 combined static/paper checks. Owner review remaining shared decisions, names, rare, burst and consumer before wave2. RESEARCH_CANDIDATE.


## Final-review reconciliation (2026-12-07)
Read [coordinator §10](TMB_GRANDMASTER_SWORD_DESIGN_20261207.md#10-final-review-candidate--owner-gate) and `final_review` in the existing node manifest for the current proposal. Original `source`, `source_route` and earlier `design` values are retained as historical baseline; explicit final-review candidate parameters supersede only earlier candidate suggestions, not gameplay. Shared Grandmaster caps selected, other M15–M22 and node deltas pending approval. The 6048 paired fixtures and 22 new assertions are offline contract checks, not Godot/Save/AI acceptance. Common higher basic/mobility forms are derived; innate has no personal mastery. No actual route, game data, runtime or VFX changes.
Thiết Bích seven A guard candidates +20% source duration and threatened eligible same-party targeting; Hồi Kiếm self-centered/defender-owned reflect. Guard grants independent per-root expiry, strongest valid only, marginal HP-capped mitigation credit and guard-only reflect accounting; no weak refresh extending a strong guard. Passive01/02/03 distinguish ordinary basic, nonultimate active and ultimate direct. Passive04 reflects ordinary direct; passive05 reflects authored ultimate direct. No overlap/proc recursion or transfer to allies; .30 source cap before existing gear factor. Source guard remains mitigation, not capacity shield. Two missing guard rare rows propose exact parent/effect practice40/raw2500/map21/main≥3, paid completed personal receipt; no approved quote or route, HOLD. New context selectors and passive scopes require owner and actual consumer review.
