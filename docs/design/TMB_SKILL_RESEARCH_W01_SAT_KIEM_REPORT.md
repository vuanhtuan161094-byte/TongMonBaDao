# W01 Sát Kiếm — Grandmaster candidate

Source b945bc04d0d9f18859239f46f8aa03f275468cf9 | 2026-12-07 ICT | Draft PR72 | owner A selected M17 damage envelope only. M01–M14 locked. M15/16/18–22, utility and node behavior remain candidates. No gameplay, game data, Save, EXP/Core/Boss/+25, economy, VFX, CI change, no merge.

[Coordinator](TMB_GRANDMASTER_SWORD_DESIGN_20261207.md) · [exact 59 node manifest](TMB_SKILL_RESEARCH_W01_SAT_KIEM_NODES.json). 11 families and six shared read-only refs.

## R0 — source and learning

54 direct route declarations; 5 derived forms; 0 missing rare routes. All original raw values and route rows retained, no learned grant. Actor/sect gate, actual map and receipt, raw mastery, predecessor, funding, study availability and completion remain required.

| Technique | Realm | Channel | Source effects flag |
|---|---:|---|---|
| Sát Kiếm Tâm Pháp | 1 | crit_chance | false |
| Sát Kiếm · Đoạn Ảnh · Tiên Giai | 11 | crit_chance | false |
| Sát Kiếm · Đoạn Ảnh · Thần Giai I | 21 | crit_chance | false |
| Sát Kiếm · Đoạn Ảnh · Thần Giai II | 25 | crit_chance | false |
| Sát Kiếm · Đoạn Ảnh · Thần Giai III | 29 | crit_chance | false |
| Sát Kiếm · Tĩnh Phong · Tiên Giai | 11 | crit_chance | false |
| Sát Kiếm · Tĩnh Phong · Thần Giai I | 21 | crit_chance | false |
| Sát Kiếm · Tĩnh Phong · Thần Giai II | 25 | crit_chance | false |
| Sát Kiếm · Tĩnh Phong · Thần Giai III | 29 | crit_chance | false |

## R1 — identity and six-lineage contrast

Áp sát hợp lệ → nhát nhanh → cửa sổ → nhát nặng → hồi thế. Tầm ngắn/windup; ra tầm hoặc guard có thể đối phó.

A Đoạn Ảnh / B Tĩnh Phong. Exact catalogue labels; no rename. Damage existing combined ATK; Body independent.

## R2 — realms

Incorporate 30 paired rows of [prior lab](TMB_MASTER_GAME_DESIGN_LAB_20261207.md) §3–4 and coordinator §4. R1–10 Human; R11 earned Tiên; Body12 separate; R15 visual Tướng; R18 Vực HOLD; R21 Thần/rare; R25/29 technique; R30 Chứng Đạo. No added realm/level gate, no automatic grant.

## R3 — each family, every node

| Human family | Base role | A proposal | B proposal | Counterplay |
|---|---|---|---|---|
| Trảm Ảnh Nhất Tuyến | Trảm Ảnh: đòn đơn nhanh trong tầm gần. | Đích chính chưa có nhát mạnh pending. | Đích ở tầm ổn định để nối nhịp. | Mất tầm miss; không teleport. |
| Phá Vân Trực Trảm | Phá Vân: đánh tuyến mở đường. | Tuyến có đích chính, ≥2 đích nếu có thể. | Tối đa đích thật trên tuyến. | Ra khỏi length/width, không xoay heading đã commit. |
| Đoạn Thủy Kiếm Mang | Đoạn Thủy: nhát nặng, cam kết windup. | Chọn địch đã commit động tác trong tầm. | Đích ổn định; fallback nhát nhẹ nếu không có cơ hội. | Địch chạy khỏi tầm; không xuyên DEF. |
| Tàng Phong Đột Thứ | Tàng Phong: thân pháp slot active, không damage. | Áp sát đích chính để chuẩn bị active03. | Tuyến ngắn hợp lệ nối nhịp. | Blocked path, vượt range hoặc đã đủ gần thì skip. |
| Nhất Kiếm Đoạn Thiên | Nhất Kiếm: burst đơn đích, không execute. | Canh địch đang commit và HP đáng dồn lực. | Đích ổn định, hold tối đa 8s rồi fallback hợp lệ. | Mất tầm, guard, interrupt theo authority; point-blank burst OPEN. |
| Tĩnh Tâm Định Nhận | Crit delta nhịp kiếm. | Scope active01/02. | Scope basic/active01. | Không guaranteed crit/bypass kháng. |
| Kiếm Ý Phá Ảnh | Outgoing delta. | Scope active03. | Scope active01/02. | Không nhân cả ATK lẫn ratio. |
| Nhất Niệm Tập Trung | Crit delta nhát chủ lực. | Scope active03/ultimate. | Scope ultimate. | Không tích crit theo thời gian chờ. |
| Thu Phong Tàng Thế | Attack-speed delta basic. | Giữ nhịp sau nhát nặng. | Duy trì cadence basic. | Không thêm lượt active hay đổi skill CD. |
| Một Kiếm Quy Tâm | Outgoing delta đại chiêu. | Nhất Kiếm/rare A sở hữu. | Nhất Kiếm/rare B sở hữu. | Không stack parent + rare hoặc thêm proc. |
| Sát Kiếm Chân Ý | Chân Ý crit dẫn xuất. | Đoạn Ảnh. | Tĩnh Phong. | Không stack thế hệ. |

12-slot build: 1+1 common,4 active,1 ultimate,5 passive; innate derived, 1 main+2 aux. One active form per family, branch A/B exclusive. All 59 original source nodes have exact timing, geometry, acquisition, effect channel, role, variant, level values, event/XP contract, VFX semantics and unresolved gate in manifest.

| Node | Effect | Source magnitude | Lv100 candidate | Disposition |
|---|---|---|---|---|
| Trảm Ảnh Nhất Tuyến | damage | 1.4 | {"damage_ratio":8.4} | REFINE_PROPOSED |
| Trảm Ảnh Nhất Tuyến · Đoạn Ảnh | damage | 1.512 | {"damage_ratio":9.072} | REFINE_PROPOSED |
| Trảm Ảnh Nhất Tuyến · Tĩnh Phong | damage | 1.5725 | {"damage_ratio":9.435} | REFINE_PROPOSED |
| Trảm Ảnh Nhất Tuyến · Đoạn Ảnh Thiên Ấn | damage | 1.624 | {"damage_ratio":9.744} | REFINE_PROPOSED |
| Trảm Ảnh Nhất Tuyến · Tĩnh Phong Thiên Ấn | damage | 1.689 | {"damage_ratio":10.134} | REFINE_PROPOSED |
| Phá Vân Trực Trảm | damage | 0.95 | {"damage_ratio":5.7} | REFINE_PROPOSED |
| Phá Vân Trực Trảm · Đoạn Ảnh | damage | 1.026 | {"damage_ratio":6.156} | REFINE_PROPOSED |
| Phá Vân Trực Trảm · Tĩnh Phong | damage | 1.067 | {"damage_ratio":6.402} | REFINE_PROPOSED |
| Phá Vân Trực Trảm · Đoạn Ảnh Thiên Ấn | damage | 1.102 | {"damage_ratio":6.612} | REFINE_PROPOSED |
| Phá Vân Trực Trảm · Tĩnh Phong Thiên Ấn | damage | 1.1461 | {"damage_ratio":6.8766} | REFINE_PROPOSED |
| Đoạn Thủy Kiếm Mang | damage | 1.75 | {"damage_ratio":10.5} | REFINE_PROPOSED |
| Đoạn Thủy Kiếm Mang · Đoạn Ảnh | damage | 1.89 | {"damage_ratio":11.34} | REFINE_PROPOSED |
| Đoạn Thủy Kiếm Mang · Tĩnh Phong | damage | 1.9656 | {"damage_ratio":11.7936} | REFINE_PROPOSED |
| Đoạn Thủy Kiếm Mang · Đoạn Ảnh Thiên Ấn | damage | 2.03 | {"damage_ratio":12.18} | REFINE_PROPOSED |
| Đoạn Thủy Kiếm Mang · Tĩnh Phong Thiên Ấn | damage | 2.1112 | {"damage_ratio":12.6672} | REFINE_PROPOSED |
| Tàng Phong Đột Thứ | mobility | 0.45 | {"duration_candidate":0.9,"range":5} | REFINE_PROPOSED |
| Tàng Phong Đột Thứ · Đoạn Ảnh | mobility | 0.486 | {"duration_candidate":0.972,"range":5.4} | REFINE_PROPOSED |
| Tàng Phong Đột Thứ · Tĩnh Phong | mobility | 0.486 | {"duration_candidate":0.972,"range":5.4} | REFINE_PROPOSED |
| Tàng Phong Đột Thứ · Đoạn Ảnh Thiên Ấn | mobility | 0.522 | {"duration_candidate":1.044,"range":5.8} | REFINE_PROPOSED |
| Tàng Phong Đột Thứ · Tĩnh Phong Thiên Ấn | mobility | 0.522 | {"duration_candidate":1.044,"range":5.8} | REFINE_PROPOSED |
| Nhất Kiếm Đoạn Thiên | damage | 3.6 | {"damage_ratio":28.8} | REFINE_PROPOSED |
| Nhất Kiếm Đoạn Thiên · Đoạn Ảnh | damage | 3.888 | {"damage_ratio":31.104} | REFINE_PROPOSED |
| Nhất Kiếm Đoạn Thiên · Tĩnh Phong | damage | 4.0435 | {"damage_ratio":32.348} | REFINE_PROPOSED |
| Nhất Kiếm Đoạn Thiên · Đoạn Ảnh Thiên Ấn | damage | 4.176 | {"damage_ratio":33.408} | REFINE_PROPOSED |
| Nhất Kiếm Đoạn Thiên · Tĩnh Phong Thiên Ấn | damage | 4.343 | {"damage_ratio":34.744} | REFINE_PROPOSED |
| Nhất Kiếm Đoạn Thiên · Phá Ảnh Kiếm Tâm | damage | 4.464 | {"damage_ratio":35.712} | REFINE_PROPOSED |
| Nhất Kiếm Đoạn Thiên · Tĩnh Phong Định Mệnh | damage | 4.6426 | {"damage_ratio":37.1408} | REFINE_PROPOSED |
| Tĩnh Tâm Định Nhận | passive | {"crit_bonus":0.025} | {"passive_modifier_candidate":{"crit_bonus":0.05}} | REFINE_PROPOSED |
| Tĩnh Tâm Định Nhận · Đoạn Ảnh | passive | {"crit_bonus":0.027} | {"passive_modifier_candidate":{"crit_bonus":0.054}} | REFINE_PROPOSED |
| Tĩnh Tâm Định Nhận · Tĩnh Phong | passive | {"crit_bonus":0.0281} | {"passive_modifier_candidate":{"crit_bonus":0.0562}} | REFINE_PROPOSED |
| Tĩnh Tâm Định Nhận · Đoạn Ảnh Thiên Ấn | passive | {"crit_bonus":0.029} | {"passive_modifier_candidate":{"crit_bonus":0.058}} | REFINE_PROPOSED |
| Tĩnh Tâm Định Nhận · Tĩnh Phong Thiên Ấn | passive | {"crit_bonus":0.0302} | {"passive_modifier_candidate":{"crit_bonus":0.0604}} | REFINE_PROPOSED |
| Kiếm Ý Phá Ảnh | passive | {"outgoing_factor":0.025} | {"passive_modifier_candidate":{"outgoing_factor":0.05}} | REFINE_PROPOSED |
| Kiếm Ý Phá Ảnh · Đoạn Ảnh | passive | {"outgoing_factor":0.027} | {"passive_modifier_candidate":{"outgoing_factor":0.054}} | REFINE_PROPOSED |
| Kiếm Ý Phá Ảnh · Tĩnh Phong | passive | {"outgoing_factor":0.0281} | {"passive_modifier_candidate":{"outgoing_factor":0.0562}} | REFINE_PROPOSED |
| Kiếm Ý Phá Ảnh · Đoạn Ảnh Thiên Ấn | passive | {"outgoing_factor":0.029} | {"passive_modifier_candidate":{"outgoing_factor":0.058}} | REFINE_PROPOSED |
| Kiếm Ý Phá Ảnh · Tĩnh Phong Thiên Ấn | passive | {"outgoing_factor":0.0302} | {"passive_modifier_candidate":{"outgoing_factor":0.0604}} | REFINE_PROPOSED |
| Nhất Niệm Tập Trung | passive | {"crit_bonus":0.03} | {"passive_modifier_candidate":{"crit_bonus":0.06}} | REFINE_PROPOSED |
| Nhất Niệm Tập Trung · Đoạn Ảnh | passive | {"crit_bonus":0.0324} | {"passive_modifier_candidate":{"crit_bonus":0.0648}} | REFINE_PROPOSED |
| Nhất Niệm Tập Trung · Tĩnh Phong | passive | {"crit_bonus":0.0337} | {"passive_modifier_candidate":{"crit_bonus":0.0674}} | REFINE_PROPOSED |
| Nhất Niệm Tập Trung · Đoạn Ảnh Thiên Ấn | passive | {"crit_bonus":0.0348} | {"passive_modifier_candidate":{"crit_bonus":0.0696}} | REFINE_PROPOSED |
| Nhất Niệm Tập Trung · Tĩnh Phong Thiên Ấn | passive | {"crit_bonus":0.0362} | {"passive_modifier_candidate":{"crit_bonus":0.0724}} | REFINE_PROPOSED |
| Thu Phong Tàng Thế | passive | {"attack_speed_factor":0.02} | {"passive_modifier_candidate":{"attack_speed_factor":0.03}} | REFINE_PROPOSED |
| Thu Phong Tàng Thế · Đoạn Ảnh | passive | {"attack_speed_factor":0.0216} | {"passive_modifier_candidate":{"attack_speed_factor":0.0324}} | REFINE_PROPOSED |
| Thu Phong Tàng Thế · Tĩnh Phong | passive | {"attack_speed_factor":0.0225} | {"passive_modifier_candidate":{"attack_speed_factor":0.03375}} | REFINE_PROPOSED |
| Thu Phong Tàng Thế · Đoạn Ảnh Thiên Ấn | passive | {"attack_speed_factor":0.0232} | {"passive_modifier_candidate":{"attack_speed_factor":0.0348}} | REFINE_PROPOSED |
| Thu Phong Tàng Thế · Tĩnh Phong Thiên Ấn | passive | {"attack_speed_factor":0.0241} | {"passive_modifier_candidate":{"attack_speed_factor":0.03615}} | REFINE_PROPOSED |
| Một Kiếm Quy Tâm | passive | {"outgoing_factor":0.035} | {"passive_modifier_candidate":{"outgoing_factor":0.07}} | REFINE_PROPOSED |
| Một Kiếm Quy Tâm · Đoạn Ảnh | passive | {"outgoing_factor":0.0378} | {"passive_modifier_candidate":{"outgoing_factor":0.0756}} | REFINE_PROPOSED |
| Một Kiếm Quy Tâm · Tĩnh Phong | passive | {"outgoing_factor":0.0393} | {"passive_modifier_candidate":{"outgoing_factor":0.0786}} | REFINE_PROPOSED |
| Một Kiếm Quy Tâm · Đoạn Ảnh Thiên Ấn | passive | {"outgoing_factor":0.0406} | {"passive_modifier_candidate":{"outgoing_factor":0.0812}} | REFINE_PROPOSED |
| Một Kiếm Quy Tâm · Tĩnh Phong Thiên Ấn | passive | {"outgoing_factor":0.0422} | {"passive_modifier_candidate":{"outgoing_factor":0.0844}} | REFINE_PROPOSED |
| Một Kiếm Quy Tâm · Phá Ảnh Kiếm Tâm | passive | {"outgoing_factor":0.0406} | {"passive_modifier_candidate":{"outgoing_factor":0.0812}} | REFINE_PROPOSED |
| Một Kiếm Quy Tâm · Tĩnh Phong Định Mệnh | passive | {"outgoing_factor":0.0422} | {"passive_modifier_candidate":{"outgoing_factor":0.0844}} | REFINE_PROPOSED |
| Sát Kiếm Chân Ý | innate | {"crit_bonus":0.02} | derived unchanged | KEEP |
| Sát Kiếm Chân Ý · Đoạn Ảnh | innate | {"crit_bonus":0.0216} | derived unchanged | KEEP |
| Sát Kiếm Chân Ý · Tĩnh Phong | innate | {"crit_bonus":0.0225} | derived unchanged | KEEP |
| Sát Kiếm Chân Ý · Đoạn Ảnh Thiên Ấn | innate | {"crit_bonus":0.0232} | derived unchanged | KEEP |
| Sát Kiếm Chân Ý · Tĩnh Phong Thiên Ấn | innate | {"crit_bonus":0.0241} | derived unchanged | KEEP |

## R4 — AI/advanced/counterplay

Use actual observable threat, target geometry, legal action and stable fallback. Solo normal/elite: real eligible target. Six-party: same party/cap and actual contribution, no artificial reward. Mobile target outside committed geometry misses; cancel only authorized, no CD reset. Death/expiry no new cast, stale protection or proc. Boss unchanged. Real Vực/Tắc/Pháp Thân effects HOLD; semantic identity only. See shared source issues and executed pure contract fixtures in coordinator; not native tests.

## R5 — VFX / handoff

Source keys unchanged, actual caster/target/path anchor, projection25:13, real cast/release/hit/status/expiry only. Visual copies not hit count. VFX HOLD. 20/20 combined static/paper checks. Owner review remaining shared decisions, names, rare, burst and consumer before wave2. RESEARCH_CANDIDATE.


## Final-review reconciliation (2026-12-07)
Read [coordinator §10](TMB_GRANDMASTER_SWORD_DESIGN_20261207.md#10-final-review-candidate--owner-gate) and `final_review` in the existing node manifest for the current proposal. Original `source`, `source_route` and earlier `design` values are retained as historical baseline; explicit final-review candidate parameters supersede only earlier candidate suggestions, not gameplay. Shared Grandmaster caps selected, other M15–M22 and node deltas pending approval. The 6048 paired fixtures and 22 new assertions are offline contract checks, not Godot/Save/AI acceptance. Common higher basic/mobility forms are derived; innate has no personal mastery. No actual route, game data, runtime or VFX changes.
Đoạn Ảnh/Tĩnh Phong explicit offline pair rebalance: for active03 Tiên/Thần and ultimate Tiên/Thần/rare, A receives 55% of each source damage pair and 56% of cooldown pair, B remainder (10 nodes total). A packet ≈1.222× B, B coefficient/CD ≈1.041× A, not actual DPS. Human unchanged. Offensive ultimates nominate one living target with fixed 1.25-cell A / 1.1-cell B/Human footprint and original range, no retarget or extra hits; min world warning Human 2.75s/A 3.25s/B 2.5s; A heavy active03 1.5s. These explicit changes require approval; blocked/busy targets can still die. Preserve no-execute/no-DEF-bypass; actual AI pending.
