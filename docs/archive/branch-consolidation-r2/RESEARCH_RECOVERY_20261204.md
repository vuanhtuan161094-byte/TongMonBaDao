# Historical research recovery — R2 (2026-12-04)

**ARCHIVE ONLY.** The source documents below are reproduced as historical research, not active specifications, permission, CI evidence, or current gameplay design. Current AGENTS.md, locked design, and PR #72 prevail. No external assets, runtime code, or rig imported. Source branch names and original blob hashes identify the exact source. The enclosing document is a combined reference, not a recreation of the original directory layout.

---

## Source: docs/research/TMB_COMBAT_V3_JX1_JX2_KIEM_THE_SKILL_MECHANICS_ADAPTATION_2026-10-24.md

- Branch: `docs/combat-v3-jx1-jx2-kiemthe-skill-mechanics-reference-20261024`
- Source blob: `caa957421b0e220ae1faccc26cddb28c9a018816`

# TÔNG MÔN BÁ ĐẠO — JX1 / JX2 / KIẾM THẾ: NGHIÊN CỨU VÕ CÔNG VÀ ÁNH XẠ SANG COMBAT V3
## Học cơ chế thật, xây kho skill phong phú, không thay đổi luật V2 đã khóa

**Ngày:** 2026-10-24. **Trạng thái:** DESIGN/RESEARCH ONLY; chưa ủy quyền code, không sửa PR29/Codex, PR27, UI/Source A, không merge.
**Source TMB:** main 29b5fba448b0178cb520a4ada44b375b4b934e31, docs/COMBAT_SKILLS_V2_SPEC.md, docs/TECHNIQUE_V2_SPEC.md, docs/CULTIVATION_PATH_V2_SPEC.md, docs/SPIRITUAL_ROOT_V2_SPEC.md. PR29 S1 9522812e91b7ca5bc0cc108eb92e000e930fe850 still **official Godot QA pending** on last verification.
**User intent:** người chơi thích JX1/JX2/Kiếm Thế vì có số lượng lớn võ công, cách thi triển, liên chiêu, hiệu ứng và tính chuyên biệt. Thiết kế trước đây chỉ tác giả hóa 11 chiêu cho Lâm Thanh quá hẹp nếu bị hiểu là **tổng số skill**. Quy tắc V2 1 Thường +4 Chủ Động +6 Bị động là **số ô EQUIP tối đa**, không giới hạn số chiêu cá nhân biết hoặc toàn catalogue.

## 0. External documentary research — separate observed facts and inference

### JX1/Võ Lâm Truyền Kỳ PC (not automatically same as mobile)
- Early sect skills arranged in **school/weapon and support trees** (Thiếu Lâm quyền/côn/đao/hỗ trợ; Đường Môn phi đao/phi tiêu/tụ tiễn/cạm bẫy) with techniques opening at level/mission gates, not just numerical upgrades. Diagram/reference https://jxdocs.com/s/pages ; historical tree capture from JX docs.
- Official VLTK 150 quest **requires learned skill90 + skill120**, faction-specific quest, content/secret book. This evidences dependency chains, not a TMB proposal to port “player level150” literally. Source VNG https://volammienphi.vnggames.com/tin-tuc/tin-tuc/12-01-chinh-thuc-ra-mat-ky-nang-150.html ; early detailed faction https://gamemoira.org/huong-dan-choi-game/jx-vltk-vo-lam-truyen-ky/mon-phai-vltk/thieu-lam-vltk/
- Lesson: *skill school identity, prerequisites, tier-gated secret arts, support skill as important as main attack*.
- Do not assume every JX1 client version has exactly same level caps/percent; JX1 Mobile is a distinct live variant.

### JX2/Võ Lâm Truyền Kỳ II — verified official guide
- VNG Thiếu Lâm Võ Tông: Vi Đà Quyền and Văn Thù Xuất Vân Thoái can require prior La Hán Quyền/Ca Diệp Thoái; Đại Tu Di Chưởng/Vô Ảnh Cước build on intermediates; Trấn phái Như Lai Thần Chưởng requires an eligible preceding technique. This is **in-battle action/technique sequence** as described in their guide, not a mere "must permanently learn earlier skill" tree.
- **Yếu Quyết + Mật Tịch**: specialized modifier lines in manuals enhance named move effects by percent; not identical to grant-a-skill.
- Source: official https://volam2.vnggames.com/cam-nang/mon-phai/thieu-lam.html
- Lessons: **opener → follow-up → finisher**, conditional combo windows with deterministic timers; individualized technique/manual enhancement to a family, dual-layer moves/passives. Maintain clear target/cast/animation timing; do not assume all JX2 internal formulas accessible without source.

### Kiếm Thế PC — verified official publisher
- Some sect skills are *active attack*, *active support*, *passive support*, *trap*. Levels, limits and advanced skill-specific effects distinct.
- Official Cái Bang catalogue: effects include self dodge/reflect, team buffs, burn chance, attack speed, range, single vs area, and late support skill. Source https://kiemthe.vnggames.com/baiviet/mon-phai/cai-bang.html
- Official Kiếm Thế Trấn Phái examples: Đường Môn Khổng Tước Vũ ranged piercing strike creates an extra child strike on hit; Cổ Mộ Kiếm Cô Thân Chi Ảnh spins twice, gains stack and can trigger a secondary technique; Côn Lôn can call lightning field/secondary AoE; Ngũ Độc can reduce healing and trigger second move. Source https://kiemthe.zing.vn/su-kien/phien-ban-moi-tuyet-ky-tran-phai-495/ky-nang-tran-phai.html
- Official skill cap expansion +5 levels and exception to secret-book skill levels: https://kiemthe.zing.vn/tin-tuc/tin-tuc/huong-dan-mo-rong-ky-nang-chieu-thuc.html
- Lessons: **multi-stage effects/child action, skill chaining, stacking capped mark, named passive synergy and area geometry**, not every skill is just damage.
- Avoid blanket port of Kiếm Thế +20 point skill ladder; TMB five personal mastery milestones are canonical.

**Owned Drive limited evidence:** connected user's Drive contains folder "jx" with skill UI files/PNG (e.g. skill_Page.png, skill_Main.png) and folder "Source VL" with web files, but those visible folders by themselves do NOT establish access to original JX1/JX2/Kiếm Thế executable skill tables, original balance formulas or a runnable server. External publisher documentation is used for claimed mechanics; a future optional source audit must fingerprint real JX tables before importing numeric mechanics or relying on asset content.

## 1. THE CORE DESIGN INSIGHT: 5 dimensions, not a small fixed list

Every skill has:
1. **Ownership/equip slot**: Thường Kỹ (1), Chủ Động (4), combat passive trigger (6), or static self-only derived bonus (not passive slot).
2. **Path/branch**: Kiếm Ngự/Sát/Hộ; Thể Bá/Kim Cương/Huyết; Pháp Ngũ Hành/Y/Huyền. Family/branch is guidance/prerequisite when authored, not an automatic class grant.
3. **Combat roles**: single-hit, multi-hit, pierced projectile, fan/cone/line/circle/chain/ground zone, DoT, guard/shield, heal, cleanse, dispel, cc/control, mobility, traps, attack-support, proc, counter, aura.
4. **Element and stats**: five base, neutral and explicitly authored mutation advanced tags; skill reads real ATK/DEF, TuVi/Body/hybrid, matching roots/resist/matchup through CombatStats V2.
5. **Growth**: grade Phàm/Huyền/Địa/Thiên/Tiên/Thần distinct from five mastery stages Sơ Học→Viên Mãn distinct from Nhân→Tiên→Thần authored successor generations.

**Four slots are EQUIPPED ACTIONS, NOT a restriction to only four animated effects.** One selected skill can own multiple pulses/child effects; a reactive passive can add secondary hit; Tương Sinh triggers can alter legal packet without inventing an unlearned active ability. But one actor one action opportunity, no recursive proc, no parent action spawning free unlimited skills.

## 2. Library size: do not freeze Lâm Thanh at 11 learned skills

Existing LOCKED **content target**, not code fact: EACH base path ~12–15 long-lived active/passive families; ~40–60 active definitions plus20–30 passive definitions **over 30 realms** (including branches/successors). 3 paths × these broad targets yields a large original authored library. **Do not falsely claim hundreds now exist.** To author efficiently:
- Start with ~12–16 diverse base-family concepts for Pháp, ~12–16 for Kiếm, ~12–16 for Thể, then expand selected family successors Nhân→Tiên→Thần and variants; reuse one typed mechanic with authored data per distinct skill.
- Each apprentice might know 1–3 skills, experienced cultivator might know many, but only 4 active+6 trigger passives can be equipped simultaneously; changing loadout occurs out of battle and honors learned/prerequisites.
- Original variant names, lore, effect tuning and atlas are original TMB design; JX teaches function and interplay, not license status or permission to blindly distribute JX art/data.

### 2.1 Pháp Tu: 15 functional families for design library (PROPOSAL, some names in canonical catalogue)

| Family / concept | Branch inclination | Identity (JX-like mechanic) | Example skill |
|---|---|---|---|
| 01 neutral projectile | general | ordinary filler; can later split projectile | Linh Khí Đạn [canonical candidate] |
| 02 Fire burning opener | Ngũ Hành | direct+Burn with real cast/target | Hỏa Cầu [P2 source] |
| 03 Fire payoff | Ngũ Hành | extra bonus if target still burns; later evolved AoE | Liệt Diễm [P2 1 target; V2 advanced AoE content later] |
| 04 chained multi-hit | Ngũ Hành | 2–4 hits with per-hit target validation, child packets | Liên Hỏa Ấn [PROPOSED NEW] |
| 05 fan/line damage | Ngũ Hành | capped fan/line, pierce target order | Linh Bạo Thuật [V2] / Hỏa Phiến [NEW] |
| 06 Water control | Ngũ Hành/Huyền | slow→seal/status control & resist gates | Hàn Sương Ấn [P2 current weaken; V2 successor only if authorized] |
| 07 Kim penetrating spell | Ngũ Hành | armor-penetration tradeoff | Kim Mang Chỉ [V2 candidate] |
| 08 Thổ guard | Ngũ Hành/Y | defensive self/ally shield | Thổ Linh Thuẫn [V2 candidate] |
| 09 Mộc sustain | Y Đạo | effective healing + Sinh Cơ | Hồi Xuân Thuật [V2 candidate] |
| 10 heal-over-time | Y Đạo | applied buff HoT, bounded ticks, not overheal farming | Sinh Cơ Tức [NEW] |
| 11 cleanse/dispel | Y Đạo/Huyền | remove eligible buff/debuff by priority and tier | Thanh Tâm Chú / Tán Linh Chú [V2] |
| 12 defense penetration debuff | Huyền | armor/weaken setup for party | Suy Linh Chú [V2] |
| 13 party aura | Y Đạo/Huyền | contribution-verified buff, strongest-only stacking | Linh Quang Gia Trì [V2] |
| 14 control/formation | Huyền | status-limited root/seal and short-lived zone | Định Thân Ấn / Pháp Trận [V2] |
| 15 emergency save | Y Đạo | bounded anti-lethal/help rather than infinite revive | Hộ Mệnh Thuật [V2] |

The above are **families / catalogue directions**, NOT 15 equip slots, 15 live spells, 15 mandatory skills per Pháp Tu, nor an automatic 15×3 multiplying without gameplay value. Create at most 1–3 representative variants per family initially; author successors later with meaningful new mechanics.

## 3. JX-mechanic → original TMB adapter contract

| Pattern | Verified reference | How TMB might use it | Locked compatibility |
|---|---|---|---|
| School tree | JX1 skill-by-weapon/support + 90/120/150 | skill_family_id, branch tags, authored prereq, Sect manual | no player character level, use TuVi/Body 30×10 & Path instead |
| Opener → follow-up → finisher | JX2 La Hán/Vi Đà/Đại Tu Di | per-actor last meaningful accepted cast state + expiry; follow-up eligibility only if actually produced | 4 active priority, deterministic action, no fake auto-proc |
| Mật tịch/Yếu quyết | JX2 skill-specific % enhancements | Công Pháp active main/support or explicitly learned modifier, one source unique key; manuscripts in Sect archive | 1 Main+2 Support; learning technique != free combat skill |
| On-hit proc extra move | Kiếm Thế Trấn Phái | child_hit/child_effect belongs to existing source cast_id with hit_index and per-cast cap | no extra active slot *if it's authored within parent ability*; no proc recursion |
| Stack up to N | Kiếm Thế Cổ Mộ example 5 layers | typed status state with max stacks, owner, target generation, duration; stack consumption by finisher | not infinite stack, DoT and status source authoritative |
| Active support vs passive support | Kiếm Thế | support skill is an active slot if it requires casting; self stat passive no slot; reactive/party aura consumes combat passive slot | exact V2 passive ownership rules |
| Line/fan/circle/traps | JX1 tree/Kiếm Thế | explicit geometry and max_targets, target cap per skill, tie-break, no free hits | existing generic AoE=3 does not govern every learned skill |
| Rank/skill points | JX1/Kiếm Thế | use content grade + authored progression/mastery milestone gates | DO NOT replace five V2 mastery labels with +20 manual points |
| Weapon/sect restriction | JX1 schools / Kiếm Thế paths | authored style_tag/weapon_requirement and valid learned/Dao/tech conditions | avoid fixed sect-exclusive total skill universe; TMB disciples can have history in multiple Paths |
| Element interaction | JX ecosystem | root purity+R, skill-element vs monster primary element counter, opt-in Tương Sinh | preserve RootV2 locked formulas, no blanket free counter for any spell |

### 3.1 Example: direct skill with two-hit child + on-hit trace (NEW PROPOSAL only)
\`\`\`yaml
id: tmb_spell_fire_chain_01
family_id: fire_chain
generation: nhan
slot: active
element: fire
shape: single
range: 6.0             # PROPOSED illustrative
cast_seconds: 0.6       # PROPOSED illustrative
cooldown_seconds: 6.0   # PROPOSED illustrative
hit_packets:           # no new AI active slot
  - {hit_index: 0, damage_ratio: 0.9, target_count: 1}
  - {hit_index: 1, damage_ratio: 0.7, target_count: 1, delay_seconds: 0.18}
secondary:
  trigger: successful_primary_hit
  condition: target_has_burn
  effect: {type: status, status_id: sear, duration: 2.0}
  max_children_per_cast: 1
source_authority: map_battle_v2
\`\`\`
All sample coefficients are **NOT source-verified JX numbers and NOT TMB locked damage**. Secondary hit is not allowed to self-trigger more secondary hits. No arbitrary dynamic 3D collision/geometry claim.

### 3.2 Example: JX2-like 3-action combo in four slots (NEW PROPOSAL)
- Actor knows **Hỏa Cầu** (opener) → **Linh Hỏa Kích** (follow-up) → **Liệt Diễm** (payoff), 3 equipped slots; the fourth may be heal/shield.
- Hỏa Cầu can apply a genuine Burn on target; follow-up grants a typed short-lived actor **ComboWindow** only after a true hit/cast settlement; Liệt Diễm impact checks target Burn and/or authored combo flag. The existing P2 Liệt Diễm bonus is **1.35 only if actual burn**: do not silently add a second universal 1.35 bonus for combo window.
- Slot AI scans 1→4. **Important scheduling:** if opener is ready and its condition always true it can starve follow-ups. Therefore skill-defined "refresh only if burn absent/near expiry" and "follow-up window present" predicates are needed; do not add a global optimizer contravening canonical priority.
- Combo window should have \`source_actor_id\`, \`target_actor_id\`, \`target_generation\`, \`applied_at\`, \`expire_at\`, source cast_id and state version; save/reload deterministic. On failure/resist/target death, no phantom window.
- Boss resistance, ability and actual party skill contributions must be explicit. No one cast should grant an entire free 4-skill chain because chained effects were described narratively.

### 3.3 JX-like passive synergy without unlimited stacked damage
- Passive A: on effective Burn apply (or valid fire hit), record a capped stack mark once per **source cast** with proper ICD.
- Passive B: at 3 stacks, authorize a single next fire technique to add one child packet / damage modifier; consume stacks atomically at settlement.
- Sect technique: MAIN authored fire-family modifier, SUPPORT Water/wood move/focus/survival; duplicate uniqueness group doesn't stack; no infinite fire proc.
- Root Fire78 matching Fire skill bonus and Fire unconditional all-damage passive belong **different explicit CombatStats channels**, must not be applied twice at skill and child-hit levels.
- No per-frame scans across 1000–3000 disciples; only active MapBattle V2 actors' event transitions.

## 4. Preserve existing P2 skill IDs and V2 canonical design
- P2 9 authored starter skills: 3 sword, 3 body, 3 spell. P2 already has \`Thanh Phong Trảm\`, \`Truy Phong Bộ\`, \`Ngự Kiếm Thuật\`; \`Chấn Sơn Quyền\`, \`Kim Cương Hộ Thể\`, \`Bất Động Thân\`; \`Hỏa Cầu\`, \`Hàn Sương Ấn\`, \`Liệt Diễm\`.
- PR29 S1 changed learned damage/burn/weaken/guard in MapBattle, **not official QA pass yet**; dash/fire combo deferred S2.
- V2 canon: 1 basic+4 active+6 combat passive at maturity; 1 Main+2 Support techniques; five mastery stages; 3-wave descendant families; Path not level class; no universal Mana; enemy/ally geometry and AI slot order. **Do not override any of these from JX input**.
- P2 \`liet_diem\` is single-target damage+Burn bonus, while long-form V2 Pháp catalogue mentions a higher-order AoE/payoff. Keep pilot single-target and design AoE as **an authored evolved skill** unless owner later explicitly approves changing pilot, with geometry and test.
- Liệt Diễm should NOT be silently marked as "guaranteed AoE to 5 targets" merely because Kiếm Thế has area skills.
- Mastery gain from actual effective contribution/Diễn Võ with validated sources, not one free mastery XP per idle attack/no-risk dummy. JX level90/120/150 and +20 skill point caps are references, not TMB progression units.

## 5. Prototype Lâm Thanh with rich learned catalogue vs equip 1/4/6

**Character illustration only**, not code; native roots Fire78 Water46 Wood34 (independent), D7 comprehension120; Pháp Ngũ Hành as active Dao after a learned Main technique.
- **Learned skill LIBRARY eventually**: Hỏa Cầu, Liệt Diễm, Hàn Sương Ấn, Linh Bạo Thuật, Kim Mang Chỉ, Thổ Linh Thuẫn, Hồi Xuân Thuật, Định Thân Ấn, Suy Linh Chú, Linh Quang Gia Trì, Thanh Tâm Chú, Tán Linh Chú, Hộ Mệnh Thuật plus any legal follow-up/advanced manuals. This is neither instant recruitment grant nor current runtime state.
- **Equipped hunt-farm profile example:** Basic Linh Khí Đạn; Active [1 Hỏa Cầu — only when Burn needed, 2 Liệt Diễm — payoff window, 3 Linh Bạo Thuật — ≥2 legal monsters within AoE, 4 Thổ Linh Thuẫn — survival if needed]; Passive [self shield on real low HP, fire-family stack, effective damage mark, Tương Sinh opt-in, meaningful cooldown proc, party support if legal]. Many of these passives are **mechanic proposals** not finalized/owned, do not grant artificially.
- **Equipped Boss-profile example** (out of battle): Basic Linh Khí Đạn; Active [1 Thổ Linh Thuẫn only if threatened, 2 Hỏa Cầu real Burn, 3 Liệt Diễm if real Burn at impact, 4 Suy Linh Chú if debuff helpful]. One character; different legal loadout/auto behavior. No need to make four simultaneously equipped "trấn phái" skills.
- **Equipped healer-profile example** only if legal Y Đạo training: Basic Linh Khí Đạn; Active [Hồi Xuân, Thanh Tâm, Hộ Mệnh, Thổ Linh Thuẫn]. No healer character may auto-teach these with no manuals/requirements.

**Gameplay outcome:** player can farm a specific manual to solve a current challenge: hunting groups need geometry/AoE; elite armor needs Kim penetration/debuff; poison/control Boss needs Cleanse/Shield/Y Đạo; burning Boss may favor Liệt Diễm; heavily Fire-resistant Boss encourages alternative element via learned legal spell. This delivers meaningful build choices beyond a 1.15→1.70 ATK ratio race.

## 6. Technical engine contract to support JX breadth without rewriting renderer

**Single Combat V2 owner.** Extend via typed AUTHORING registries, never one huge hard-coded if/else per skill:

1. \`SkillDefinition\`: id/family/path/element/grade/generation/requirements/slot/weapon/style; basis TuVi/Body/hybrid; cast, CD, range, geometry, AoE max targets, targeting policy.
2. \`SkillEffectPackets\`: direct damage(s), child impact scheduling, buff/debuff/DoT, heal, guard, shield, move/dash, zone, status stack and final proc. Same cast ID with sequential unique hit_index; each source must be legally learned/equipped or authored child (not a new free learned skill).
3. \`SkillPrereq\`: learning/realm/manual plus combat use conditional; separate “learned” vs “can_use_now”, combo window/target status/HP threshold, exact action gate. Never blindly use JX "character level 90".
4. \`SkillModifier\`: JX2 Yếu Quyết-inspired explicit named **technique→skill_family** percentage/conditional effect, SourceKey & unique grouping; matching root bonus, D7 mastery, equipment and status all routed ONCE through canonical stat/effect consumers. Technique doesn't silently grant skill.
5. \`SkillStatus/Proc\`: typed source caster/target generation, duration, stack cap, snapshot, ICD, effect tier, resist, per-cast cap and forbid child triggering itself.
6. \`AutoPolicy\`: V2 4 active fixed priority legality scan + fallback Basic; no global utility AI; supports copied valid build profile outside combat by future UI owner.
7. \`SectAcademy\`: Tàng Kinh Các owned manuals, personal learned/mastery, legal training/Diễn Võ, item/fragment sources. Note no new player permanent save compatibility required for **DEV** according owner reset policy; within-build persistence/exactly-once mandatory.
8. \`VisualEvent\`: semantic cast/secondary_hit/zone/status shown by Source A presentation, no imported JX player sprites or unverified proprietary content. This packet does not change rendering.

**Expected regression hazards before feature permission:** (i) extra-hit duplicating loot after battle save (ii) child proc chain recursion (iii) % modifiers double counted, (iv) 4-slot priority starvation, (v) overpowered all-target AoE when 30 vs40 actors, (vi) status 5 stacks but per-party cap leaks across squads, (vii) elite/boss control lock, (viii) casual dev reset deleting wrong profile.

## 7. Small official Godot acceptance plan, only after owner CODE authorization
- S1 official QA first (PR29), no code overlap.
- **Phase JX-A: skill definition + 4-slot ordered AI** (2 direct + one guard only) parse+focal tests: legal learner vs unknown, range/CD, slot order, no free skill.
- **JX-B: JX2 combo window** on top of accepted S1 Burn and Liệt Diễm; test opener→followup→finish, expiry, target gone, save reload in window; no double multiplier.
- **JX-C: Kiếm Thế-style child packet/multi-hit + status stack**; test hit0/hit1, max target1/3/5 in authored cases, shared Boss, per-cast cap, no recursive child, exact receipt once.
- **JX-D: one JX2-inspired technique modifier** in Main/Support semantics, one true manual->Sect archive->disciple->mastery in CARE, UI read-only.
- **JX-E: represent 3 path starter archetypes** with unique combos, 1 basic+2 active+1 proc passive each; real gameplay screenshot/video via UI writer when source callbacks are available.
- Focused 3–8 fixtures each, real official 4.7.2 and save/replay once, medium seed after complete vertical slice; no full 1240-fixture balance per new skill.

## 8. Open choices for owner, not numerical lock
**A — Recommended:** JX2 chained combo + Kiếm Thế child procs, under canonical 4 active, 6 passives and 5 mastery; content full broad catalogue later. Author one detailed original Pháp build 1/4/6 in next packet after core mechanics.
**B — Broader JX:** also design equipment-triggered hidden effects, traps, formation skills, advanced on-hit chance/stack/chain and counter families for all nine branches; slower to ship. Design only.
**C — JX data audit:** inspect user's actual JX1/JX2/Kiếm Thế client/server skill tables, packet-by-packet, with concrete source paths/fingerprints, and map technical mechanics and animation frames; cannot claim formulas until data extracted. Drive currently contains partial UI/source folders, not confirmed original complete skill table set.

**Recommendation:** use A for practical fun; optionally C to validate authentic mechanics/content before creating 200 new names. Keep JX as functional inspiration; the TMB lore, progression, content and Source A visual style remain canonical and original.

## 9. Research URLs (external, traceable)
- VLTK1 150 requirement, official: https://volammienphi.vnggames.com/tin-tuc/tin-tuc/12-01-chinh-thuc-ra-mat-ky-nang-150.html
- JX1 tree diagram: https://jxdocs.com/s/pages ; https://gamemoira.org/huong-dan-choi-game/jx-vltk-vo-lam-truyen-ky/mon-phai-vltk/thieu-lam-vltk/
- JX2 official Thiếu Lâm, chains, secrets: https://volam2.vnggames.com/cam-nang/mon-phai/thieu-lam.html
- Kiếm Thế class categories/passives: https://kiemthe.vnggames.com/baiviet/mon-phai/cai-bang.html
- Kiếm Thế official signature skill/procs/stacks: https://kiemthe.zing.vn/su-kien/phien-ban-moi-tuyet-ky-tran-phai-495/ky-nang-tran-phai.html
- Kiếm Thế skill point extension official: https://kiemthe.zing.vn/tin-tuc/tin-tuc/huong-dan-mo-rong-ky-nang-chieu-thuc.html


---

## Source: docs/research/TMB_JX_REAL_SOURCE_SKILL_MISSILE_EFFECT_ANIMATION_AUDIT_2026-10-24.md

- Branch: `docs/combat-v3-jx-real-source-forensic-skill-audit-20261024`
- Source blob: `59ee22a266ca34729dfbc832693a6c4e4678cdcd`

# TÔNG MÔN BÁ ĐẠO — KIỂM TOÁN THỰC TẾ JX SKILL / MISSILE / EFFECT / ANIMATION
**Ngày 24/10/2026 · DOCS ONLY · không code, không sửa PR29/Codex/UI/Source A, không merge.**
**Baseline:** TMB main 29b5fba448b0178cb520a4ada44b375b4b934e31; PR29 S1 SHA 9522812e91b7ca5bc0cc108eb92e000e930fe850 (draft, Godot official focused QA PENDING). Luật owner DEV: thay gameplay/code thì tạo world/đệ tử test mới; Save/load đúng **trong cùng bản** và loot exactly-once vẫn bắt buộc.

## 0. Khái niệm chứng cứ
- **E1 ĐÃ ĐỌC FILE**: nội dung cụ thể được mở và đối chiếu.
- **E2 DỮ LIỆU BIÊN TẬP/PHÁI SINH**: có metadata từ nguồn võ công nhưng đã chọn lọc/đổi công thức bởi game web; không được gọi là các hệ số nguyên bản JX.
- **E3 LIÊN KẾT CÓ DẤU VẾT**: đường dẫn/ID tồn tại nhưng chưa kiểm chứng bằng parser, mã thực thi hoặc trace client.
- **E0 CHƯA KIỂM CHỨNG**: không phỏng đoán số damage %, hit count, xác suất proc, cast frame và AI.
- **PHÂN BIỆT GAME**: repo Upwinded/jxqy2-assets là JXQY2 (Jianxia Qingyuan II) assets/INI, KHÔNG tự coi là hệ thống Võ Lâm Truyền Kỳ II Online. Source web Võ Lâm Idle / Giang Hồ Sinh Tồn trên Drive cũng KHÔNG phải client/server JX1 Online nguyên bản.

## 1. Thực tế những gì đã đọc

### 1.1 Google Drive của owner — Source VL
- Root folder: https://drive.google.com/drive/folders/19mdpwyTf2tzYblpfOg0CARi-JHdO70ZR
- Catalog thực: https://drive.google.com/file/d/1fXuZZAa4brAJ5OgTtDq2S6VMXPsLMk1D/view (Source VL/js/vltk-books.js, ~596 KB; sinh ra từ reference SkillId VLTK); E1 nội dung file, E2 với danh nghĩa raw JX1.
- Web rules: https://drive.google.com/file/d/1slFnLRn1F6KI2jW7rpUNuvflvI_Ljt6m/view (Source VL/js/data.js); E1.
- Engine web: https://drive.google.com/file/d/1OblApG13GpgVhGh1pkCvpjdliFVypSk4/view (Source VL/js/engine.js); E1.
- Skill preview: https://drive.google.com/file/d/1KFj_yY4N6kMODDZPQFxG4onRKxN-wxe5/view (Source VL/js/vo-hoc.js); E1.
- Skill visual map: https://drive.google.com/file/d/1TBOCRX4EYlmJWAGb9bKKHGCbvE3GlEsy/view (Source VL/js/skill-visuals.js); E1.
- Native VFX map: https://drive.google.com/file/d/1xAXh6daKUlMxQyGbwPM3eQXSaNwh6pIC/view (Source VL/js/vfx.js); E1.
- Projectile geometry: https://drive.google.com/file/d/1hqDReQ55-sdIOO_1ah8NbLjVEvR4vA7Z/view (Source VL/js/projectile-motion.js); E1, nhưng cách giải nghĩa enum ở đây chưa đối chiếu client JX nguyên bản.
- Báo cáo derivative QA: https://drive.google.com/file/d/1ACIt96SwzijJgSFvi-kmv90-Awtl21NH/view — chỉ là QA bản web, không phải TMB Godot hoặc JX client nguyên bản.
- Các thư mục https://drive.google.com/drive/folders/1bC-FWuEjH1i-vheffWurdeZKwEIjBhQn và https://drive.google.com/drive/folders/1OYhASFXTBNK4ky3ln2p_m7g7qGbyYDPm gồm ảnh UI và dự án Võ Lâm Idle; README xác nhận fan-made unofficial. Bản fan combat là tài liệu học cấu trúc, không dùng để xác nhận công thức chính thức.

### 1.2 GitHub source/asset JXQY2
- Repo: https://github.com/Upwinded/jxqy2-assets
- Có 50 file/entry trong thư mục ini/magic (bao gồm vssver.scc, không phải tất cả là skill), 54 entry trong mpc/magic, 131 entry âm thanh trong sound; mpc/character trả về 1000 entry đầu của GitHub API, chưa phải thống kê toàn bộ.
- Đã đọc trực tiếp các INI: player-magic-天意剑诀.ini, player-magic-烈火情天.ini và file phụ player-magic-烈火情天攻击.ini, player-magic-依风剑法.ini, player-magic-定身法.ini, player-magic-金刚不坏神功.ini, player-magic-漫天花雨手法.ini, player-magic-霹雳烈焰手法.ini, player-magic-寒霜掌.ini, player-magic-大梦心法.ini, magic-孔雀翎.ini.
- Đã đọc nhân vật: https://github.com/Upwinded/jxqy2-assets/blob/main/ini/npcres/npc-a01-南宫飞云.ini
- Repo https://github.com/Upwinded/JXQY-all-in-one có source engine/resource parser (src/Game, src/Resource), nhưng chưa xác định được mã combat authoritative đang tiêu thụ các INI; không khẳng định có skill engine nguyên bản chạy được.

### 1.3 KHÔNG có bằng chứng đầy đủ ở lượt này
- Không mở được original JX1 MMO raw bảng skills/missiles nguyên bản tương ứng 270 bản ghi (catalog JS là kết quả biên tập).
- Chưa tìm thấy original client/server bảng skill JX2 **Online** hay **Kiếm Thế Online** trong các thư mục đã đọc.
- Trước đó một kiểm toán JX web MOD từng đếm 21.511 file client và 315 file server ở máy local; bộ đó KHÔNG được mount/đọc lại ở lượt này. Không được dùng số đếm trước để nhận là đã mở các bảng của nó.
- Không chạy bất kỳ binary/client/server gốc, không giải mã tất cả MPC/ASF/SRP, chưa có chính xác damage, cast frame, hitbox/LOS/proc RNG hoặc snapshot parity.

## 2. Kết quả thống kê thật từ vltk-books.js
Đã phân tích mảng JSON VLTK_CATALOG:
| Thuộc tính catalog | Giá trị đã xác minh |
|---|---:|
| Tổng bản ghi | **270** |
| Mã vltk.skillId duy nhất | **270** |
| Type active | **203** |
| Type noi (nội/hỗ trợ) | **64** |
| Type than (thân pháp) | **3** |
| Có vltk.missileId nguyên | **185** |
| MissileId khác nhau | **153** |
| Có vltk.chain từ 2 SkillId trở lên | **31** |
| Có attrs không rỗng | **268** |
| Đánh dấu enabled / playable trong catalogue lớn | **121** |
| Qua bộ lọc BOOKS chạy sinh tồn | **75** |
| Chuỗi dài nhất trong catalog đã biên tập | **2 SkillId** |

**Cảnh báo:** 270 được catalog hóa ≠ 270 kỹ năng chiến đấu gốc đã xác minh đầy đủ; 121 enabled ≠ 75 chiêu nằm trong bản chơi sinh tồn. "chain" là liên kết ID của bảng do code web chuẩn bị, không tự chứng minh liên chiêu tự động trong bản client nguyên bản.

### Một số ID cụ thể đã đọc
| Catalog ID | Tên | SkillId | MissileId | Chain | Một số attrs ghi trong nguồn dẫn xuất |
|---|---|---:|---:|---|---|
| hoasonkiem | Kiếm Tông Tổng Quyết | 1349 | null | 1349 | addphysicsdamage_p, attackspeed_v, lifemax_yan_p |
| lahan | Thiếu Lâm quyền pháp | 8 | null | 8 | attackratingenhance_p, deadlystrikeenhance_p |
| toanchan | Nhân Kiếm Hợp Nhất | 368 | 175 | 368 | physicsenhance_p, stealmana_p, skill_attackradius, skill_collideevent |
| batquai | Bá Vương Tạm Kim | 1060 | 350 | 1060→1088 | ignoredefense_p, skill_misslenum_v, seriesdamage_p |
| duonggia | Truy Tinh Trục Nguyệt | 323 | 139 | 323→327 | addskilldamage1/2, deadlystrike_p |
| mieugia | Phá Thiên Trảm | 322 | 138 | 322→326 | addskilldamage1/2/3, seriesdamage_p |
| huyetdao | Huyết Đao Độc Sát | 65 | 31 | 65 | poisondamage_v, physicsenhance_p |

Cột SkillId/MissileId là E2 có provenance nguồn VLTK, **chưa cross-check hàng raw table**; không coi số trong bảng là toàn bộ chứng cứ bản gốc JX.

### Cái gì là công thức WEB, không phải nguyên bản JX1?
- data.js ghi rõ "Every number here is a first balancing hypothesis"; skill trường dmg, cast, speed, count, caps là bản web cân bằng/diễn giải, chưa phải bảng damage gốc.
- data.js lọc BOOKS theo tier/reqLevel và **viết lại cooldown** theo min/max và tỉ lệ 0,55; do vậy sourceCooldown và cooldown chơi sinh tồn không thể gộp làm một con số nguyên bản.
- perVictim() tính per-target cap trong bản web, hữu ích để học cách hạn chế multi-hit; không được coi là luật Kiếm Thế hay JX1.
- projectile-motion.js có MisslesForm: 0 ngang, 1 tuần tự, 2 quạt, 3 vòng tròn, 6 điểm mục tiêu, 7 quanh caster; MslsGenerate 0/1 cùng lúc, 2 tuần tự, 3 ngẫu nhiên, 4 jitter, 5 giữa ra ngoài, gap theo 18 ticks/s. Tất cả là **diễn giải được comment là source-inspired**, chưa xác minh frame-perfect với client nguyên bản.
- vo-hoc.js dẫn b.id→skillVisual(id).sourceData.fullLevel.nodes→node.missiles→hiệu ứng/âm thanh/ảnh; vfx.js giữ source cast/precast/impact atlas. Đây là đường data-flow được xác minh **trong web fan game**; manifest ảnh đầy đủ và tất cả sprite frames chưa được giải mã tại đây.

## 3. GitHub JXQY2: đúng trường dữ liệu nguồn, tránh đoán ratio

| INI skill đã đọc | Key init ghi nhận | Ví dụ level1 / level10 | Những gì CHƯA chứng minh |
|---|---|---|---|
| Thiên Ý Kiếm Quyết (天意剑诀) | movekind=8, speed=10, waitframe=4, lifeframe=40, flyingimage=magic-南宫飞云攻击.mpc, vanishimage=explod-大型红色爆炸a.mpc | effect=562 / 3000, mana32 / 302, levelupexp có từng level | effect không được tự coi 562% ATK hoặc một hit |
| Liệt Hỏa Tình Thiên (烈火情天) | attackfile trỏ player-magic-烈火情天攻击.ini; hình .asf, movekind thay đổi qua cấp | effect=270 / 3500, mana10 /500 | subfile không tự chứng minh số hit/mục tiêu |
| Ỷ Phong Kiếm Pháp (依风剑法) | movekind=4, region=3, flyingimage kiếm nhỏ, nổ tím trắng | effect=480 / 5000 | region=3 không xác minh AoE radius |
| Bách Bộ Định Thân (定身法) | specialkind=1, visual/sound riêng | effect=10 / 100, nhưng **level9 effect=190** | không kết luận tỉ lệ khống chế; dữ liệu level9 không đơn điệu |
| Kim Cương Bất Hoại (金刚不坏神功) | specialkind=3, lifeframe=300, flyingimage quả cầu | effect=436 / 10130, mana200 / 50; chuỗi không đều | không thể tự suy ra lượng shield/DR |
| Mạn Thiên Hoa Vũ (漫天花雨手法) | specialkind=2, đạn/vụ nổ riêng | effect=870 /1800 | hình nhiều phi tiêu ≠ nhiều hit xác thực |
| Phích Lịch Liệt Diễm (霹雳烈焰手法) | flyingimage, vanishimage vụ nổ | effect=1070 /1920 | không khẳng định đốt/stun |
| Đại Mộng Tâm Pháp (大梦心法) | movekind=10, lifeframe=400, flyingimage khí tường | effect=700 /1500 | chưa có cap mục tiêu hay điều kiện AoE |
| Hàn Sương Chưởng (寒霜掌) | movekind=2, flyingimage băng, sound riêng | effect=562 /1000 | tên Hàn không tự đồng nghĩa freeze |

**Ví dụ file thực:**
- https://github.com/Upwinded/jxqy2-assets/blob/main/ini/magic/player-magic-天意剑诀.ini
- https://github.com/Upwinded/jxqy2-assets/blob/main/ini/magic/player-magic-烈火情天.ini
- https://github.com/Upwinded/jxqy2-assets/blob/main/ini/magic/player-magic-烈火情天攻击.ini
- https://github.com/Upwinded/jxqy2-assets/blob/main/ini/magic/player-magic-定身法.ini
- https://github.com/Upwinded/jxqy2-assets/blob/main/ini/magic/player-magic-金刚不坏神功.ini
- https://github.com/Upwinded/jxqy2-assets/blob/main/ini/magic/player-magic-依风剑法.ini

### Sơ đồ key trong INI (không phải toàn bộ original engine)
- [init]: name, intro, movekind, specialkind, speed, region, alphablend, image/icon, waitframe/lifeframe, flyingimage/flyingsound, vanishimage/vanishsound, actionfile/attackfile.
- [level1]…[level10]: effect, manacost, optional thewcost, levelupexp, sometimes movekind/speed changes per level.
- Đây **là 10 cấp của INI JXQY2**, TMB đã khóa **5 bậc lĩnh ngộ**; không sao chép XP curve hoặc effect numbers qua TMB.
- Các key effect, speed, movekind, specialkind không có phần giải nghĩa authoritative đủ để map trực tiếp sang damage, chance, trajectory hoặc hitbox. **E0**.

## 4. Nối animation trực tiếp — đã có link nào?
1. Thiên Ý Kiếm Quyết file [init] có image=天意剑诀.mpc và icon=天意剑诀s.mpc. Cả hai basename đó hiện diện trong directory mpc/magic đã liệt kê. Phần flyingimage=magic-南宫飞云攻击.mpc, vanishimage=explod-大型红色爆炸a.mpc và 2 WAV là **ref trong INI**; chưa kiểm toàn bộ byte referenced assets.
2. Nam Cung Phi Vân: ini/npcres/npc-a01-南宫飞云.ini ghi [stand] ...-st.mpc, [walk] ...-wlk.mpc, [attack] ...-at.mpc, [magic] ...-sat.mpc, [run] ...-run.mpc, [hurt] ...-bat.mpc, [death] ...-die.mpc và các *.shd. Có **phân biệt rõ cast animation với ordinary attack** trong file actor config.
3. Liệt Hỏa Tình Thiên có attackfile liên kết tới **subfile tồn tại**, ví dụ skill chính vs định nghĩa đòn con: cấu trúc tách file đã kiểm chứng. Nhưng chưa xác minh trigger/subcast thật với executable, nên không khẳng định "gọi thêm một hit".
4. Directory mpc/magic có 54 entry bao gồm icons và skill art, không đồng nghĩa 54 chiêu; sound có 131 entry nhưng chưa xác minh audio runtime; mpc/character trả 1000 entry đầu, không gọi là toàn kho.

**Kết nối dữ liệu đưa về TMB sau này:** actor_action (idle/walk/attack/magic/hit/die) + skill id + cast_start/release + missile definition/source VFX + impact definition + audio cue + collision receipt. Giữ Source A chibi art là presentation canon, không thay actor JX gốc vào UI. Cần source asset manifest riêng với direction/pivot/frame khi người chủ duyệt asset packet. Hiện **KHÔNG CODE**, không import JX assets.

## 5. Kiểm toán prereq/status/proc: có gì và thiếu gì?

| Trường cần tìm | Đã có bằng chứng | Thiếu để xác nhận bản gốc |
|---|---|---|
| Skill ID & tên | 270 references trong VLTK_CATALOG (E2); JXQY2 tên/file INI (E1) | raw VLTK1 Skills table, JX2 Online/Kiếm Thế skill IDs |
| Missile ID | 185 references, 153 unique trong VLTK_CATALOG | raw missile definition rows, exact source bytes/units/collision |
| Damage | browser dmg + caps (E1 DERIVATIVE); JXQY2 effect theo 10 level (E1) | authoritative ATK% formula, defense/multipliers, crit, resist |
| Learn prerequisites | browser reqLevel/tier/weapon/pending state; JXQY2 levelup EXP | original class/quest/skill prerequisite tables & eligibility algorithm |
| Buff/debuff/status | attrs như poisondamage_v, skill_eventskilllevel, ignoredefense_p; JXQY2 specialkind | status duration, hit rate/resist, stack, ICD, source attribution |
| Proc/skill child | 31 chain links, fullLevel nodes/missiles, one attackfile child | actual event trigger condition, recursion limit, hit count per target |
| Animation/sound | JXQY2 ini/actor filenames; fan visual graph | frame sampling, pivots/dirs, verified missing refs and real timeline |
| Complete JX2 Online/Kiếm Thế | chưa có | cần original source/verified public tables |
| Runtime behavior | không chạy | actual emulator/client trace (chỉ nếu cấp phép sau) |

**E1 anomaly guard:** Bách Bộ Định Thân có level9 effect=190 rồi level10 effect=100. Không tự sửa typo, không đoán tác dụng; phải coi đó là giá trị nguồn trước khi reverse-engineer enum/effect mapping.

## 6. So sánh với Combat V3 — nguồn thật của TMB

**TMB CombatSkillSystem.SKILLS PR29** mới có 9 khai báo: Kiếm [Thanh Phong Trảm 1.35, Truy Phong Bộ 0.75 dash, Ngự Kiếm Thuật 1.70], Thể [Chấn Sơn Quyền 1.45 weaken, Kim Cương Hộ Thể guard, Bất Động Thân guard], Pháp [Hỏa Cầu 1.15+burn, Hàn Sương Ấn .90+weaken, Liệt Diễm 1.45×1.35 khi mục tiêu đang Burn]. Bảy effect consumer ở PR29 (sáu? hai damage gốc+5 effect mới) chưa official QA; Dash/FireCombo còn deferred.

| Thành phần | Source JX đã thấy | TMB runtime / V2 plan | Kiến nghị |
|---|---|---|---|
| Catalog | trăm bản ghi và SkillId/MissileId/reference child | 9 prototype, catalog V2 rộng hơn ở dạng spec | registry data-driven skill/family/content IDs |
| Upgrade | 10 level giá/XP JXQY2 | TMB V2 **5 bậc** Sơ Học→Viên Mãn + Nhân/Tiên/Thần family | giữ 5 bậc và authored milestone effect, không copy JX10 |
| Prereq | browser level/weapon/tier | TMB P2 còn cultivation_stage_index cũ | V2 true TuVi/Body30×10 + Sect manual/Dao/tech requirement |
| Hình học | form quạt/vòng/line, đa đạn/đòn | MapBattleV2 default AoE 3 generic, chưa typed multi projectile | per-skill shape, origin, max_targets, child source IDs |
| Damage/hit | browser per-victim budget; ini effect unknown | CombatStatsV2 direct authorized hit | per hit index, no damage triple-apply, don't blindly copy JX percentages |
| Status | poison/ignore defense/event attrs | S1 Burn/Weaken/Guard, source-owned only initial | typed status stack/ICD/tier/resist and deterministic snapshot |
| Animation | separated cast/magic/attack/flight/impact | Source A assets/UI separate from gameplay | skillVisual manifest routed by resolved event; no renderer rewrite |
| Mật tịch/tech | 10-level per-skill in JXQY2; reference inner skills | TMB 1 Chủ Tu +2 Phụ Tu; 1 basic+4 active+6 combat passives | manuals strengthen explicit skill families, never autogrant all moves |
| Mana | JXQY2 manacost/thewcost | TMB V2 **không có universal Mana** | do not import mana engine |
| Save | derivative browser has own checkpoint | TMB CARE exact once + DEV reset builds | within-build cast/proc/status/reward save exact-once |

## 7. Kết luận thiết kế có căn cứ
- TMB **nên học cấu trúc**: 1) định nghĩa kỹ năng tách data và visuals, 2) skill con và nhiều projectile có nguồn và thứ tự rõ, 3) trạng thái/bị động/khống chế có điều kiện, 4) đường học công pháp/mật tịch và yêu cầu riêng, 5) level skills khác với người/cảnh giới.
- TMB **không nên sao nguyên**: 10 level và mana/thewcost JXQY2, class lvl90/120/150, damage browser fan game, kỹ năng game Kiếm Thế Online không có raw table, hay áp JX actor/renderer lên Source A.
- **Nguồn audit hiện tại:** thành công mức catalogue/metadata/asset linkage một phần, **không phải đã giải mã toàn bộ combat nguyên bản JX1/JX2 Online/Kiếm Thế**.

## 8. Bước có thể làm tiếp (không tự CODE)

### G1 — FULL ORIGINAL JX SOURCE INVENTORY (read-only, nếu owner chọn)
Khi Codex trên PC truy cập được source JX client21.511/server315 thật, cho phép tìm (chỉ là *candidate filenames*) Skills.txt, Skill.txt, Missiles.txt, magic tables, animation INI, client Lua/engine parser, PAK metadata, vũ khí/môn phái prerequisite. Ghi path, SHA-256, encoding, row counts, source IDs; map skill→child→missile→impact→sound→actor; báo missing file và xác nhận resolver enum/effect units từ source thực. Không chạy binary/server, không public nguyên kho source copyrighted, không ghi đè Source A. Nếu bản JX2 Online/Kiếm Thế không có trên máy, đánh UNKNOWN chứ không giả.

### G2 — TMB DEFINITION DESIGN
Chọn 12 representative **mechanisms** thay vì cố định 12 skills: single, multi-hit, projectile fan, piercing line, area circle, short DoT, weaken/armor break, shield, heal/cleanse, dash, actual combo, bounded on-hit proc. Design typed packet+max_targets+cast_id/hit_index+source status/ICD and V2 4-slot AI, then author 3 distinct Path starter builds. Chưa có CODE permission.

### G3 — COMBAT S2 INTEGRATION
Chỉ sau Codex S1 focused QA và owner cấp packet: implement dash/fire_combo + data-driven frame of per-skill action/child hit with MapBattle owner, no new combat engine, no UI/PR29 overlap. Focused tests and save/loot exactly once; no fake runtime pass.

**Kết luận cuối:** E1 = JXQY2 INI/actor assets + web derivative catalog and engine; E2 = source-derived 270 VLTK SkillId refs; E0 = full raw JX1/JX2 Online/Kiếm Thế resolver/formula & original runtime. Không sửa Gameplay hay bất kỳ PR nào.


---

## Source: docs/audits/TMB_FORGING_V2_EXACTLY_ONCE_QA_FIXTURES_AUTHORITY_CONFLICT_GATES_2026-10-24.md

- Branch: `docs/equipment-v2-forge-transaction-rng-inheritance-20261024`
- Source blob: `36eaeb23e71dd1215aa52d89e10df9eb4a6a3e57`

# TÔNG MÔN BÁ ĐẠO — LUYỆN KHÍ V2: TRANSACTION INVARIANTS, FAILURE MATRIX AND FUTURE QA GATES
## Strict design audit. These are FUTURE focused fixtures, NOT executable tests, CI or runtime PASS.

**Date:** 2026-10-24. **STATUS: DOCS ONLY, NO GAMEPLAY CODE, NO CODEX PACKET, NO PR29/UI/SOURCE A CHANGE, NO MERGE.**
**Core research files on same branch:** `docs/design/TMB_FORGING_V2_END_TO_END_TRANSACTION_BLUEPRINT_FACILITY_2026-10-24.md` and `docs/research/TMB_FORGING_V2_GRADE_1_12_COST_TIME_SALVAGE_INHERITANCE_BALANCE_2026-10-24.md`. Main at audit `29b5fba448b0178cb520a4ada44b375b4b934e31`, PR29 S1 OPEN/DRAFT `9522812e91b7ca5bc0cc108eb92e000e930fe850`. **SOURCE:** canonical Warehouse, save, `GameRng`, `ProfessionModifierSystem` and real P2 `EquipmentSystem` only; no V2 full crafting runtime. Future QA requires separate authorized code and official Godot4.7.2 evidence.

## 1. Required invariants, specific ownership
| ID | Invariant | Authoritative owner / why |
|---|---|---|
| F-IN01 | One accepted `client_request_id` produces at most ONE `order_id` | simulation Forge command authority; duplicate UI tap no second order |
| F-IN02 | Same `order_id` has at most ONE active reservation ledger entry per registered material; order hold is within ONE Sect Warehouse, not `forge_materials`/personal bag | canonical Warehouse + order journal |
| F-IN03 | `available(resource)=stored−reserve_min−Σactive_order_holds` while unlocked, never negative; locked resources unavailable | Warehouse rules, held liability; current `WarehouseSystem` does NOT implement order holds |
| F-IN04 | Material debit exactly once at COMMITTED, at most ONE `item_instance_id` and ONE work/profession completion credit | commit receipt/journal |
| F-IN05 | `UNIQUE item ID` cannot coexist as equipped on two disciples or in storage+shop copy simultaneously | Sect unique registry, equip pointers |
| F-IN06 | Repeat save/load or seek time advances NEVER changes previously frozen grade/affixes, output quantity or seed | per-order deterministic RNG and committed receipt |
| F-IN07 | Worker has at most ONE Active Job; Injury0/1/120 PAUSE/reassignment never grants progress while unavailable | Workforce/CARE authority |
| F-IN08 | Total work duration in canonical sim ticks, time-speed/offline have same result given same authoritative eligible tick history | scheduler/work status, not GUI |
| F-IN09 | Profession level boosts work speed (time), not product count; profession talent boosts XP, not generic grade probability | profession modifier canon |
| F-IN10 | Every slot is among ten V2 ordinary slots; `talisman` legacy is not `pendant`; output matches chosen template/slot/weapon form | Equipment V2 |
| F-IN11 | Item realm index1..30, grade index1..12, normal/rare/Chân Văn maxima legal and not duplicated, no new stat/action with missing consumer | Equipment V2 content gate |
| F-IN12 | Exactly four distinct set positions/lineage, thresholds 2/3/4 cumulative, same-generation, weakest realm governs tier, no free skill/Chân Văn | 24-set V2; **Hỗn Độn only Thần** |
| F-IN13 | No output on an item/blueprint/material unregistered, absent worker/facility or fail validation; invalid input never reserves or debits | fail-closed content contract |
| F-IN14 | Source rarity profile HIẾM is per actual monster-kill loot **separate** from Forge quality RNG; no accidental double allocation of old victory rewards | Combat V2/B3 + loot authoring |
| F-IN15 | Cancel queued order releases exactly its own hold; PAUSE preserves funds/progress; ACTIVE cancel policy OPEN and cannot be treated as free rollback | transaction |
| F-IN16 | Grade-upgrade fail, if authorized, preserves exact same item+grade+lines+set/realm; spent fee never refunded by retry | upgrade separate operation |
| F-IN17 | Salvage consumes one unique item and credits only registered returns, exactly once; craft↔salvage loop has no free resource or new blueprint | salvage economics |
| F-IN18 | Inheritance consumes one source unique item and changes one target under legal item/realm/generation/lineage constraints, no clone or equip ghost | transfer |
| F-IN19 | All items belong Tông Môn; autoequip/priority/locks are independent transaction, no item directly belonging to individual hunter | canonical Sect warehouse |
| F-IN20 | The source Spirit Stone, Tu Vi, EXP rewards not duplicated by Forge completion; normal V2 work does NOT grant extra Tu Vi beyond continuous natural source | economy/CARE |
| F-IN21 | No Forge/Salvage/Inheritance UI/animation can mutate underlying material or item identity without a real sim transaction | architecture A/B/C |
| F-IN22 | No forging implementation is considered PASS from design-only docs, static validation, offscreen state or synthetic throughput alone | release evidence |

## 2. Crash, reentry and same-build restart fixture matrix (NOT RUN)
**Preparation after separate implementation authorization:** fresh isolated temp save at exact future commit; register only real test materials/templates, fixed `world_seed`, `order_id`, canonical tick and full legal worker/facility; capture before/after Warehouse and unique item registry, exact material/recipe versions, old/offline snapshots. A test asserts actual inventory/event receipts/XP and **save/replay** stability, not just a return bool.
| Fixture | Disrupt at this exact transition | Expected after reload/retry |
|---|---|---|
| F-Q01 | Double-tap request before admission | one order, one material hold only |
| F-Q02 | Create two orders racing for last legal `thanh_thiet` | one accepted or both only if summed holds fit stock less protected reserve; no negative stock |
| F-Q03 | Disable auto-consume / owner lock after an existing RESERVED order; then new order | existing legitimately reserved order still holds its snapshot (policy to approve); new order blocked; no illegal new debit |
| F-Q04 | Crash right after reserve journal persisted, before ACK to UI | same reserved order and hold restored, no duplicate |
| F-Q05 | Crash when worker goes HUNT during Forge order | One Active Job arbitration, job paused/reassigned once; no extra work ticks |
| F-Q06 | Injury on worker during ACTIVE and recover at tick+120 | no forbidden work progress during Injury; resume correct remaining ticks with valid worker |
| F-Q07 | Save at `remaining_work_ticks=1`; advance offline one eligible tick, load twice | single due/resolve, no two items |
| F-Q08 | Save after RNG outcome frozen but before material debit | frozen same grade/affixes/item ID; one atomic final commit |
| F-Q09 | Save after material debit but before unique item insert (injected crash at journal substage) | journal rolls forward/repairs atomically; neither permanent "paid/no item" nor duplicate |
| F-Q10 | Save after unique item insert but before receipt ACK | one item ID only, one material debit, one XP credit |
| F-Q11 | Pause with original worker changed equipment/work buffs, then resume | job snapshot speed rule (or owner-approved explicit recalculation) applied once; no time exploit |
| F-Q12 | Quickload repeatedly at due tick hoping for grade5/6 | exact same stored RNG/outcome; no free rerolls |
| F-Q13 | Roll grade2 then corrupt affix pool with invalid action tag | fail-closed/PENDING_CONTENT without spawning a forbidden stat proc or silent reroll |
| F-Q14 | Two orders simultaneously resolve with separate deterministic IDs | each legal order one distinct unique item, deterministic order by due tick and order ID |
| F-Q15 | Cancel QUEUED_RESERVED repeatedly | hold released once, no credit of an input that was only held |
| F-Q16 | Press ACTIVE cancel/restart | unresolved until owner decides policy; must not issue a free retry/new seed/refund after output was rolled |
| F-Q17 | Basic `boots` equipped on disciple A, autoequip same ID on B | reject or atomic unassign A and equip B once; no double assignment |
| F-Q18 | Equip higher-grade item that would break valid 4-piece named set | honor owner lock/set scoring; no hidden dismemberment due to isolated item score |
| F-Q19 | 24-set 96-template validation: slot, identity and Hỗn Độn realm1 | reject any Hỗn Độn below realm21 and any invalid seventh set slot |
| F-Q20 | Salvage same item ID in two concurrent transactions | one item consumed/returns once; second request already settled or rejected |
| F-Q21 | Salvage then reload just before Warehouse credit | canonical journal gives one material return and item still deleted |
| F-Q22 | Inherit item S→T while S currently equipped/locked or assigned | reject unless valid explicit unassign state; never consume both items |
| F-Q23 | Crash after old source consumed in inheritance before target updated | journal completes transfer exactly once or rolls back cleanly; not both |
| F-Q24 | Retry failed grade upgrade with SAVE rollback at result | same grade unchanged, same committed cost once, no new chance without NEW paid order |
| F-Q25 | Run Forge orders at speed1× vs offline under same work availability | same tick-due resolved item/grade/receipt and material balance |
| F-Q26 | First archive named blueprint twice from actual monster source | one permanent sect unlock, no recipe proliferation/double future stock |
| F-Q27 | Realm/grade quality vectors 1..12 and missing materials for seven [NEW] monsters | every profile sums100%, no unregistered material or ghost output |
| F-Q28 | Mid-session World Boss 5 teams, one Hắc Lang Vương defeated | exactly one world loot reward; no extra Forge/Blueprint reward per assisting team |
| F-Q29 | Worker profession XP gain at production completion interrupted by save | one XP credit, no repeated Lv-up or inflated bonus |
| F-Q30 | Use item as target of inheritance while it is being salvaged or equipped by another order | same item lock prevents concurrent incompatible transitions |

## 3. Content + economy fixture requirements
**E-Q01 source truth:** old `EquipmentSystem.RECIPES` count5, three old slots; future proposed basic ten and specialist ten registered output templates may not collide with old `talisman` and no shadow legacy item authority.
**E-Q02 Forge basics:** 10 fixed non-set ordinary outputs with distinct legal slot IDs and 3 conditional `weapon_form` variations under ONE weapon slot. Components sum correctly `thanh_thiet×15 + linh_moc×21` per complete kit; every one of its inputs exists now; output definitions currently DO NOT.
**E-Q03 specialty:** 10 named monster-material recipes preserve two corrections (Fire cloak `ttl_xich_viem_xac×1 + ttl_hoa_lang_nanh×1 + linh_moc×2`, Water bracers `ttl_thuy_tinh_giap×1 + ttl_thuy_vu_tinh×2 + tinh_lang_bi×1`); other existing proposed recipes unchanged. No Forge while required [NEW] material registry or consumer missing.
**E-Q04 blueprints:** all 24 canon lineages, 96 named pieces exactly matching `EQUIPMENT_SETS_V2_SPEC.md`, set results only six eligible positions. Compare FIRST vs FOUR blueprint gating alternatives; neither magically produces a complete 4-piece set upon first unlock.
**E-Q05 Grade:** proposed vectors basic Lv1 `100% grade1`; specialty Lv30 `60/26/10/3/1% grades1..5`; advanced Lv75 `20/32/24/14/8/2% grades1..6`, all sum100%; grade7..12 require a separately authored source/profile, no invisible chance. Use seeded repeated trials for distribution bounds only after real code, never fake numerical godot PASS.
**E-Q06 profession time:** Profession Lv0=×1, Lv50=×1.5, Lv100=×2; baseline24-tick order→24/16/12 effective ACTIVE ticks in an otherwise multiplier-free snapshot; no extra item count. XP talent +5..25% only profession XP, once.
**E-Q07 materials:** accepted versus reserved-versus-spent ledger, same registered source ID and `WarehouseSystem.MAX_SAFE_STACK=9000000000000000` with reserve/lock. No arbitrarily "warehouse full"; only legal overflow and locks.
**E-Q08 basic economics:** 30/1000/3000 ×10 positions =300/10000/30000 items, material needs450/15000/45000 Thanh Thiết and630/21000/63000 Linh Mộc if every one newly gets basic kit. Forge lanes and input sectors must be actually profiled rather than assuming 4 concurrent workers.
**E-Q09 named set availability:** 12 [S0] low-rank candidate families, 6 [S1] advanced/camp event candidate and6 [S2] deferred as documented in previous matrix, but these readiness buckets are EDITORIAL not number of currently implemented sets. Hỗn Độn Thần only. The exact-source cells are proposals not loot validation.
**E-Q10 salvage anti-arbitrage:** with fixed input/output tables, ≥1 strictly consumed resource/time/cost per repeatable create→disassemble cycle, no per-order blueprint mint, no random rare output on pure salvage.
**E-Q11 historical recipe cross-check:** older P2 `huyen_thiet_quyen_sao` name does NOT mean material `huyen_thiet` is consumed (its actual inputs `thanh_thiet×3+tinh_lang_bi×1`). New V2 never silently changes that old recipe.
**E-Q12 no Hồi Xuân Đan source change:** old code `thanh_linh_thao×3` differs from newer owner pill contract `thanh_linh_thao×2 + linh_coc×1`, base6 ticks; unrelated known debt must remain out of Forge docs/code scope.
**E-Q13 20 camps:** 30 hunter RTS world 200–400 live monsters is separate from 1,000–3,000 sect members; no rendering 3,000 battle actors or spawn extra Boss per forged set.
**E-Q14 role:** Kiếm/Thể/Pháp and mixed path build based on learned skill and actual weapon_requirement, not static exclusive item class tags; every effect must use real canonical stat/event consumer, no source-less buff.

## 4. Evidence ladders and future implementation sequencing — NOT a Codex packet
1. **DOCS REVIEW:** verify canonical read provenance, choose reserve model, blueprint unlock cardinality, grade1 policy, advanced grade6 profile, upgrade/salvage/transfer scope; owner accepts design **explicitly** before any CODE.
2. **CODE scope required separately:** first isolated CREATE Forge vertical slice that uses actual registered `linh_moc/thanh_thiet`, ten V2 basic slot outputs and one real facility/worker/order/receipt. No simultaneous writer on `WarehouseSystem`, `SimulationState`, `DiscipleState`, `BuildingSystem` or PR29 shared code.
3. **Official Godot4.7.2 evidence:** focused job/Forging/Warehouse/Save tests, cross-cutting Economy-A and GP-02B1/GP-02C1 contracts, negative fixtures and actual 1280×720 GUI and Android hardware (pending); do not claim screenshot/performance gate from this document.
4. **Then** explicit authorization for Lv30 seven-species content+blueprints and direct HIẾM drops; Lv75 advanced Forge; grade upgrades; salvage/inheritance/auto allocation. Do not implement all 96 set recipes blindly at once with unregistered resources.
5. **Continual quality:** record SHA of code, real runner logs, save versions, actual item counts and authoritative receipts; only tests actually executed at exact source SHA can earn PASS, human UX approval separate.

**Final audit status:** 30 future fixtures listed, **0 executed**, **0 implementation authorizations**, **no QA claim**. No merge. The artifact is for owner rule choice and future small-scoped implementation planning, not instructions to start coding.


---

## Source: tools/jx_vfx_godot_library/docs/GODOT_RUNTIME_CONTRACT.md

- Branch: `tooling/jx-vfx-godot-library-v1-20261030`
- Source blob: `3532ed0edd6daba99a3f30dab91e0f9deae20fef`

# Godot runtime contract

`JXVfxPlayer` is a presentation-only view. Callers supply the effect id, parent node, local position, and optional presentation parameters. The library does not resolve combat outcomes.

## API

- `set_catalog(catalog)` installs a parsed `JXVfxCatalog`.
- `preload_effects(ids)` loads runtime frame textures through a `res://` resource-path cache and returns a failure count.
- `play(effect_id, parent, position, options)` creates one `Sprite2D` and returns a handle; zero means it rejected the request and emitted `effect_failed`.
- `stop(handle)` removes a visual instance.
- `release_unused(ids)` drops cached textures outside a caller-supplied keep set.
- Signals `effect_finished` and `effect_failed` describe visual lifecycle only.

Supported metadata: exact `n/d/w/h/ax/ay/ms` grids, in-bounds six-value frame rectangles with explicit `frameMs`, and frame-preserving `paged_rects` created for texture-size limits. Direction rows remain raw zero-based source indices. The source index's `interval` is retained as unverified and is never converted into milliseconds. Incomplete geometry and absent timing are not animated by the player. Optional transparent edge padding must be explicitly requested for a selected record and is recorded as a runtime transform; the source record dimensions and SHA-256 remain provenance fields.

Options are presentation parameters: `direction`, `loop`, `scale`, `rotation`, `alpha`, and `blend` (`MIX`, `ADD`, `SUB`, or `MUL`). The default is a one-shot. The caller owns the event timing, placement, and lifetime decision.

## Authority boundary

No callback or signal applies damage, healing, collision, target selection, range, combo, or status. A production combat system must provide authoritative positions and presentation events. Image regions are never hitboxes.

## Resource loading and packaging

The player loads imported textures with `ResourceLoader.load("res://...")`, not by opening an absolute source path or constructing an `ImageTexture` from a disk file. A selected-pack export generates `godot/scripts/jx_vfx_resource_manifest.gd` with static `preload()` references for every source/runtime resource that the gallery/player addresses dynamically. This lets Godot include those dependencies in an exported PCK. Import and project-copy tests alone do not prove an exported build; export templates, a preset, and a successful launch from the built package are still required for that claim.

## Current evidence

Python static tests can validate the index and exporter. They cannot prove Godot parser compatibility, import results, playback timing, or runtime memory. Record import, focused runtime, GUI playback, and exported-PCK evidence separately; do not infer one gate from another.

## Engine gate evidence, 2026-10-30

Selected-pack results: Godot 4.7.2 import PASS; 14 focused runtime checks PASS; actual OpenGL GUI playback PASS for three effects. A clean extracted project copy passed with all listed package hashes verified. This does not claim full-library re-import, exported PCK validation, owner visual approval, or combat integration. See ENGINE_GATE_V1_1.md and ENGINE_GATE_EVIDENCE_V1_1.json.


---

## Source: tools/jx_vfx_godot_library/README.md

- Branch: `tooling/jx-vfx-godot-library-v1-20261030`
- Source blob: `f6613e2299101271699fb2d15f741c8dc9797732`

# JX VFX Godot Library v1

Standalone, presentation-only tooling for the owner-authorized local WebP inventory. It keeps source textures local, indexes them by SHA-256, and does not author game rules or combat outcomes.

## Contents

- `tools/build_local_library.py` verifies the 889 inventoried WebP paths one at a time, deduplicates identical payloads by SHA-256, and builds the local Godot project, catalog, and offline HTML gallery.
- `tools/export_selected_pack.py` exports explicitly selected records, their source payloads, and (when requested) frame-preserving runtime pages.
- `tools/repack_selected_sheet.gd` is the bounded Godot image utility used by the selected-pack exporter; it does not scan or rewrite the source library.
- `tools/static_qa.py` validates paths, hashes, metadata bounds, and index consistency.
- `godot_project/godot/` contains a shared event-free VFX player API and a catalog browser fixture. Godot runtime validation is separate from Python QA.
- `catalog/library.schema.json` documents the portable catalog contract. Generated source-specific metadata lives in the local output and is intentionally excluded from GitHub.

## Local build

Use Python 3.10+ and the Asset Studio's existing v2 package. Put local source roots in a private JSON config. The config is intentionally outside this repository because it contains machine-specific paths.

```powershell
$repoRoot = "C:\Path\To\TongMonBaDao"
$studioRoot = "C:\Path\To\AssetStudio"
Push-Location (Join-Path $repoRoot "tools\jx_vfx_godot_library")
python tools/build_local_library.py `
  --index "$studioRoot\artifacts\jx_vfx_library_v2\JX_VFX_MASTER_INDEX.json" `
  --source-config "$env:LOCALAPPDATA\TMBD\jx_vfx_source_roots.json" `
  --skill-map "$studioRoot\artifacts\jx_vfx_library_v2\JX_SKILL_VFX_MAP.csv" `
  --pilot-source "$studioRoot\artifacts\jx_vfx_library_v2\selected_godot_ready" `
  --out "$studioRoot\artifacts\jx_vfx_godot_library_v1\local_library" `
  --resume
python tools/static_qa.py "$studioRoot\artifacts\jx_vfx_godot_library_v1\local_library"
python -m unittest discover -s tests -v
Pop-Location
```

After the local build, open the output folder (the path passed to `--out`) as the Godot project. It contains `project.godot`, the generated catalog, and the local texture pool. The five-record sample pack is also a standalone candidate project.

Source config shape:

```json
{"roots":{"vltk_fx":"E:/GFTU/data/vltk/fx","jx_idle_fx":"E:/GFTU/jx-idle-main/fx"}}
```

The complete config must include every `source_id` in the input index. No recursive source scan is performed: each path is derived from the index's exact filename and the configured source root.

## Godot API

`JXVfxPlayer.play(effect_id, parent, position, options)` loads imported `res://` textures through `ResourceLoader`, displays selected frames, and emits presentation lifecycle signals. It supports grid, irregular-rectangle, and page-backed frame regions. It does not select targets, create collisions, apply damage, or change status. Timed playback is refused when frame timing is absent or its unit is unverified. `ANIMATION_DATA_COMPLETE_ENGINE_PENDING` is catalog evidence, not a Godot PASS.

## Selected pack texture limits

Grid sheets larger than a target texture limit can be split on frame boundaries into pages, with frame order, direction index, frame size and anchor retained. This requires an installed Godot executable and is opt-in:

```powershell
python tools/export_selected_pack.py `
  --library "C:\Path\To\local_library" `
  --ids "duong_mon_fx:m38_fly.webp,thuy_yen_fx:m146_fly.webp,vltk_native:01744d1a.webp" `
  --out "C:\Path\To\selected_pack" `
  --godot-exe "C:\Path\To\Godot_v4.7.2-stable_win64_console.exe" `
  --max-texture-size 2048 `
  --repack-oversized `
  --pad-transparent-record "thuy_yen_fx:m146_fly.webp"
```

Transparent edge padding is explicit per record. The exporter refuses to remove source pixels and records the original dimensions plus added transparent pixels in `pack.json`. The generated `jx_vfx_resource_manifest.gd` statically preloads every source/runtime texture referenced by the pack so `ResourceLoader.load("res://...")` has export-PCK references. The pack manifest lists per-file sizes and SHA-256 values, excluding its own self-referential checksum.

## Rights and handoff

The local inventory and conversions are owner-authorized for local experimental research. That authorization is not a general redistribution or shipped-game-art approval. Do not upload local WebP payloads, machine-specific source paths, or local configuration to GitHub. The GitHub package is tools/schema/runtime code only.

## QA states

- `STATIC_PASS`: Python checks and unit tests pass for the catalog/build tools.
- `PENDING_ENGINE`: no real Godot import/runtime test has been run; no engine claim is made.
- `ENGINE_IMPORT_PASS`: the selected project imports in the specified Godot version without script, resource or import failures.
- `GODOT_PLAYBACK_TECHNICAL_PASS`: selected animations have been played and observed in Godot; owner review of artistic suitability remains separate.
- `PENDING_EXPORT_PACK`: the standalone project imported and ran, but no exported executable/PCK was built and exercised.
- `PENDING_VISUAL`: no engine gallery playback has been reviewed.
- `LOCAL_ONLY`: source WebP payloads stay in the owner-designated local library.
## Engine gate v1.1 evidence

A bounded selected pack was validated with Godot 4.7.2 stable official on 2026-10-30. The clean extracted project passed import, 14 focused runtime checks, and actual OpenGL GUI playback for three effects. Python unit tests passed 9/9. The full local texture library and an exported PCK remain separate pending gates; see docs/ENGINE_GATE_V1_1.md. No JX binary assets are part of this repository change.

