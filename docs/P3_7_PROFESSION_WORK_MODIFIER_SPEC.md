# P3.7 — SHARED PROFESSION / WORK MODIFIER SPEC

Status: CANONICAL DESIGN AUTHORITY  
Updated: 2026-10-06

Parents:
- `docs/GAME_SYSTEM_ARCHITECTURE.md`
- `docs/DISCIPLE_MASTER_SCHEMA.md`

This file owns the small shared formula set used by all professions.

---

# 1. Core rule

**Lục duy describes the person. Profession level describes how good that person is at a profession.**

Do not force every foundation stat into every profession.

Normal percentage effects from:
- Đặc Chất;
- Huyết Mạch;
- Thể Chất;
- equipment;
- buffs;
- future content

must use generic modifier channels whenever they are only numeric modifiers.

Current generic channels:
- `work_speed`;
- `profession_xp`;
- `cultivation_gain`;
- `body_training_gain`;
- `rare_chance`;
- `social_effect`.

A new content name must not require a new gameplay branch merely to add or subtract a percentage.

Special code is reserved for effects that genuinely change a rule.

---

# 2. P3.7C1 open-point lục-duy authority

The old P3.7 normalized common curve `0.75 + 0.50 × value` is retired for P3.7 runtime.

Canonical open-point roles now come from:
`docs/P3_7C1_FOUNDATION_DAN_TIEN_SPEC.md`

Starting balance:
- Tư Chất -> cultivation gain: +0.25% per point;
- Căn Cốt -> body-training gain: +0.20% per point;
- Thông Tuệ -> profession/learning XP: +0.15% per point;
- Cơ Duyên -> Luck Score check, not an uncapped percentage;
- Mị Lực -> Social Score / Dẫn Tiên authority, not an uncapped percentage;
- Tiềm Lực -> future Realm + Body growth: +0.05% per point.

P0–P2 factories keep the old normalized model behind their existing feature boundary for regression compatibility.

During migration of old P3.7 rare/social consumers:
- bounded compatibility bridges are allowed;
- new systems must use the canonical Cơ Duyên/Mị Lực checks;
- do not make 2,500 Cơ Duyên or Mị Lực become a raw +2,500% chance.

Fixed-value books/pills/items grant their stated amount and are not multiplied by a foundation unless the content explicitly says so.

---

# 3. Profession level

P3.7 long-term profession level is derived from accumulated profession XP:

**Level = floor(sqrt(XP / 24))**

Profession throughput:

**Profession Speed Factor = 1 + 0.01 × Level**

Examples:
- Lv0 -> ×1.00;
- Lv10 -> ×1.10;
- Lv50 -> ×1.50;
- Lv100 -> ×2.00;
- Lv500 -> ×6.00;
- Lv1000 -> ×11.00.

Profession level improves throughput by reducing work/cycle time.

Do not multiply routine output by the same full profession factor again.

Locked P2 factories retain their legacy Lv0–6 behavior for compatibility.

---

# 4. Grade boundary — profession talent versus Trait V2

**User-locked V2 resolution (2026-10-09):** The Grade 1–5 magnitude table below is **valid for Profession Talent / legacy P3.7 compatibility**, **not** a universal `Trait V2 Grade` rule.

| Profession talent grade | Profession XP magnitude |
|---|---:|
| 1 | +5% |
| 2 | +10% |
| 3 | +15% |
| 4 | +20% |
| 5 | +25% |

In the older P3.7 work/trait compatibility model, entries like `Cần Mẫn` and `Cẩu Thả` may have been assigned a per-grade `work_speed` modifier. **That grading is not Trait V2 authority** and must be retired/converted when V2 consumers replace the legacy code. In V2, each ordinary Trait declares its own fixed/conditional numeric effect, typed channel and effect readiness, with **no Trait Grade 1–5**.

This is a clear separation:
- **Profession talent:** identity and Grade 1–5, primarily modifies profession XP.
- **Trait V2:** ungraded positive/negative/mixed identity with its own real work/learning/behavioral effect.
- Both may contribute to a work result where their definitions permit it, but one cannot silently convert into the other.

The work formula remains generic: a new approved Trait's `work_speed +12%`, for example, plugs into an existing channel without modifying the Linh Điền or Workforce source code.

---

# 5. Profession talent

Profession-specific talent primarily accelerates learning.

Examples:
- Khai Khoáng Thiên Phú;
- Linh Thực Thiên Phú;
- Luyện Khí Thiên Phú;
- Luyện Đan Thiên Phú.

Grade 1–5:
- +5%;
- +10%;
- +15%;
- +20%;
- +25%

to profession XP.

Profession XP formula remains conceptually:

**XP Gain = Base XP × valid learning/work modifiers**

For P3.7 open-point characters, Thông Tuệ contributes its canonical +0.15% learning XP per point. Existing modifier composition may be migrated incrementally, but no second Thông Tuệ curve may be introduced.

Talent is not also a direct routine-yield multiplier.

---

# 6. Work speed

Canonical formula:

**Work Speed = Profession Speed × generic work_speed modifiers × optional content affinity × Facility Factor**

No generic Tư Chất/Căn Cốt/Cơ Duyên/Mị Lực/Tiềm Lực multiplier belongs in work speed.

---

# 7. Rare events

Canonical new-content rule:

**Luck Score = RNG(0..9999) + Cơ Duyên - Difficulty**

Then map the score to the canonical luck tier.

Existing locked content may temporarily use the bounded compatibility bridge until migrated to one meaningful check per outcome. Cơ Duyên affects lucky/rare outcomes, not routine production.

---

# 8. V2 Tu Vi during work — SUPERSEDED 2026-10-09

The old P3.7 formula `Raw Work Tu Vi/hour = Current Stage Requirement × ...` remains legacy/P2 compatibility only.

For an authentic V2 disciple:
- ordinary work does **not** create a separate Tu Vi reward;
- the disciple receives the same continuous natural Tu Vi source that every eligible V2 disciple receives each simulation minute;
- Tư Chất and valid cultivation modifiers are applied once by the V2 cultivation authority;
- work speed/profession level must not silently multiply that passive Tu Vi source;
- `_grant_p3_7_work_cultivation()` returns 0 for authentic V2 to prevent double credit.

This rule applies equally to mining, forging, herbalism and other ordinary jobs unless a future authored effect explicitly grants a separate fixed/reward source.

# 9. Optional content affinity

No profession gets a universal Spiritual Root bonus.

If a specific crop/recipe/resource declares compatible elements and the disciple has a matching Spiritual Root element:

**Work Speed ×1.05**

No mismatch penalty by default.

---

# 10. Profession-talent generation

Starting generation targets:

Chance to receive one profession-specific talent:
- ordinary recruitment: 30%;
- gacha/high-quality recruitment: 40%;
- fate/special recruitment: 50%.

Conditional grade distribution:

| Grade | Probability |
|---|---:|
| 1 | 50% |
| 2 | 30% |
| 3 | 13% |
| 4 | 6% |
| 5 | 1% |

---

# 11. Compatibility rule

Legacy P2 profession fields and behavior remain available only where required for locked P2 compatibility.

P3.7 uses:
- the long-term profession curve;
- common lục-duy factors;
- generic modifier channels.

Do not create another parallel profession formula.

## D06 — PROFESSION SYSTEM — OWNER LOCKED 2026-12-03

TOTAL GAMEPLAY DEPTH DESIGN / G05–G07 / PR72 / ONE GAME / WEB ONLY. Design only.

| ID | Owner decision |
|---|---|
| 86C | Phát triển theo nhóm nghề có công dụng thực tế, mở khóa dần theo tiến trình. |
| 87C | Không giới hạn số nghề đã học; chỉ thực hiện một công việc chính tại một thời điểm. |
| 88C | Giữ nguyên kinh nghiệm các nghề đã học, nghề mới phát triển độc lập. |
| 89C | Giữ công thức tăng trưởng dài hạn, không hard cap cấp nghề chung. |
| 90C | Các mốc chuyên môn có lợi ích và năng lực riêng phù hợp từng nghề. |
| 91C | Có hướng chuyên môn riêng, mở bằng kinh nghiệm, đào tạo và điều kiện phù hợp. |
| 92C | Có thể cải thiện bằng cơ duyên, đào tạo đặc biệt hoặc vật phẩm hợp lệ; không tăng tự động chỉ vì làm nghề lâu. |
| 93C | Không khóa cấp nghề theo cảnh giới; công việc đặc biệt có thể yêu cầu năng lực, công trình hoặc điều kiện an toàn riêng. |
| 94C | Nhận từ công việc thực tế và hoạt động đào tạo hợp lệ, không cộng EXP chỉ vì di chuyển hoặc đứng chờ. |
| 95C | Kết hợp thực hành, tài liệu, sư phụ và công trình đào tạo. |
| 96C | Sư phụ cải thiện hiệu quả học, cần thời gian truyền dạy và thực hành. |
| 97C | Có công cụ theo nghề, hỗ trợ những kênh như tốc độ, chất lượng, an toàn hoặc vận chuyển. |
| 98C | Theo công thức, nguyên liệu, chuyên môn, công trình và điều kiện sản xuất hợp lệ. |
| 99C | Sản xuất phổ thông ổn định; công thức phức tạp hoặc phẩm chất cao có rủi ro riêng. |
| 100C | Chỉ có khi chuyên môn, công cụ hoặc công thức cho phép; không tạo nguyên liệu miễn phí. |
| 101C | Có lợi ích nhỏ, hữu hạn từ thành tựu nghề nghiệp thực tế; không thay thế Tu Vi và Luyện Thể. |
| 102C | Kết hợp nghiên cứu, truyền thừa, thực hành và cơ duyên có điều kiện. |
| 103C | Cân nhắc chuyên môn, thiên phú, vị trí, mệt mỏi, công suất và ưu tiên đào tạo. |
| 104C | Mốc thành tựu có ý nghĩa, ghi nhận một lần và mở năng lực hoặc cơ hội hợp lệ. |
| 105C | Hiển thị cấp, EXP, chuyên môn, sản lượng thực tế, thời gian làm việc, logistics và nguyên nhân giảm hiệu suất. |

Cross-system reconciliation:
- Preserve Level=floor(sqrt(XP/24)), profession speed=1+0.01*Level, talent Grades 1–5 with +5/10/15/20/25% profession XP, Thong Tue +0.15% per point to eligible learning XP, and existing explicit matching-element affinity. No new global cap or duplicate formula; legacy bounded profession factories remain compatibility only. Talent is not Trait V2 and does not automatically multiply yield. Speed modifies active work duration once, not route duration, crop passive growth or output quantity again. Any content-specific exception requires its owning spec.
- One main job and real arrival/work duration under D01–D05. Mentor and learner each occupy their own legitimate task time; no copying levels, free XP or reward for waiting/travel. No duplicate Tu Vi for V2 work; existing natural progression owner remains. Existing body XP sources follow their independent approved contract. Work fatigue under D02 is distinct from expedition stamina; historical mining stamina discounts must not spend or restore expedition stamina during ordinary work.
- Profession experience persists across reassignment. Specialization, milestones, training costs, tool effects, recipe-specific quality/failure/refund rules and finite Bach Nghe benefits require explicit source-to-consumer data. Preserve D03 manual permanent foundation-improvement allocations and manual Tu Vi breakthrough. No blanket disciple-realm lock, but respect explicit safety/facility/content requirements.
- Professional discovery grants only authorized known recipes/knowledge, with stable achievement IDs and exact-once settlement. Work inputs/outputs, reserved stock and physical cargo remain governed by the single Warehouse and D05 logistics. No free materials or generic yield multiplier. Sect-owned equipment remains Sect-owned.
- The proposed profession families are a crosswalk to existing registries, not approval of arbitrary new job IDs. Audit exact existing roles, missing consumer links, and legacy definitions before extending. Exact specialization counts, levels, formulas, skill/tool catalogue, mentor capacity, fatigue curves, resource costs, minimum durations and balancing remain OPEN. No new gameplay code, Save schema, branch or activation authorized.

Next: D07 RESOURCE SYSTEM, using P3_7_RESOURCE_STORAGE_GROWTH_DATA_MODEL_SPEC.md, existing ResourceRegistry, M09–M13 and D05–D06. Keep distinct resource IDs and no continuous Pham Luc pool; reconcile all old rank labels with canonical 30-realm ladder before activation.
