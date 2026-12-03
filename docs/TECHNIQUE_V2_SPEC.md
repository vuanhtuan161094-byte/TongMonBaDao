# CÔNG PHÁP V2 — TÔNG MÔN BÁ ĐẠO

Date: 2026-10-08  
Status: **DESIGN LOCKED — NOT IMPLEMENTED**

Read with:
- `docs/CULTIVATION_PATH_V2_SPEC.md`
- `docs/COMBAT_SKILLS_V2_SPEC.md`
- `docs/SPIRITUAL_ROOT_V2_SPEC.md`
- `docs/DISCIPLE_CHARACTERISTICS_STAT_FRAMEWORK_V2.md`
- `docs/P3_7_DISCIPLE_LOADOUT_HUNTING_PROGRESSION_SPEC.md`

Legacy P2.3 remains compatibility-only for old runtime and tests.

---

# 1. Identity boundary

**Công Pháp** is cultivation/build foundation.

It may own:
- cultivation modifiers;
- passive combat modifiers;
- authored conditional/passive rules;
- compatibility/prerequisite relationships;
- Chủ Đạo guidance;
- Diễn Hóa successor relationships.

**Kỹ Năng** is a combat action or combat passive.

A Công Pháp does **not** automatically grant a full combat-skill kit.

Công Pháp and Kỹ Năng may be related through:
- independence;
- tag synergy;
- explicit prerequisite.

---

# 2. Three ownership layers

Keep separate:

1. **Sect transmission / ownership**
2. **Individual learned mastery**
3. **Current active operation**

A disciple may know many Công Pháp over a long life.

Inactive learned Công Pháp:
- retain knowledge;
- retain personal mastery;
- retain history;
- may satisfy explicit prerequisites;
- do **not** contribute their ordinary combat/stat passives while inactive.

---

# 3. Active loadout

V2 active Công Pháp loadout:

- **1 Chủ Tu**
- **2 Phụ Tu**

Chủ Tu:
- primary cultivation/build foundation;
- default guidance for Định Đạo;
- receives the strongest authored "main technique" relationships where content defines them.

Phụ Tu:
- support the build;
- may provide utilities/modifiers allowed by their definitions.

This supersedes legacy P2.3:
- max 3 learned techniques;
- exactly one active technique.

V2 may store a larger learned library.

---

# 4. Learning

To learn from the Sect:
- Tàng Kinh Các has the transmission;
- disciple satisfies authored requirements;
- disciple pays Contribution;
- disciple pays personal Spirit Stones when required;
- learning consumes time;
- result is deterministic.

No generic learning-failure RNG.

Requirements may include:
- realm;
- Luyện Thể;
- Root/element compatibility;
- Chủ Đạo/branch;
- prerequisite Công Pháp;
- prerequisite skill/mastery;
- explicit content/event.

Root mismatch does not generically forbid learning unless the Công Pháp explicitly requires it.

---

# 5. Tàng Kinh Các transmission

First complete manual archived:
- unlocks permanent Sect transmission for that definition.

Teaching a disciple:
- does not consume another full manual.

Duplicate complete manuals, fragments and commentaries may feed:
- completion;
- Nghiên Tu Tông Môn;
- authored unlocks;
- successor/evolution research.

The exact resource recipe belongs to content definitions.

---

# 6. Individual mastery

Personal mastery stages:

- Sơ Học
- Nhập Môn
- Tiểu Thành
- Đại Thành
- Viên Mãn

Progress is continuous beneath milestone labels.

Mastery may come from:
- actual cultivation while the Công Pháp is meaningfully used;
- valid combat/trigger usage;
- specialized study;
- Diễn Võ/Ngộ Đạo;
- future teaching/master-disciple hooks.

Anti-trivial-farm rules are required.

Thông Tuệ:
- increases valid learning/mastery XP speed;
- does not create a permanent final mastery ceiling.

Matching Spiritual Root:
- adds matching-element mastery bonus where the Công Pháp actually uses that element.

---

# 7. Mastery effects

Mastery effects are authored per Công Pháp.

Do not use a universal rule such as:
- every mastery milestone = +5% damage.

Possible authored changes:
- stronger passive magnitude;
- unlock conditional rule;
- expand allowed synergy;
- reduce an explicit drawback;
- enable successor prerequisite;
- alter cultivation behavior.

---

# 8. Grade / rarity

Candidate grade ladder:

- Phàm
- Huyền
- Địa
- Thiên
- Tiên
- Thần

Grade means:
- rarity;
- depth;
- complexity;
- transmission value.

Grade is **not** a universal scalar multiplier.

Do not hard-map:
- Phàm = Luyện Khí;
- Huyền = Trúc Cơ;
- etc.

Low-grade Công Pháp may remain useful through:
- utility;
- low requirements;
- low costs;
- niche rules;
- Diễn Hóa.

---

# 9. Nghiên Tu Tông Môn

Sect research is separate from personal mastery.

Possible inputs:
- duplicate manuals;
- fragments;
- commentaries;
- special research materials.

Possible outputs:
- authored Sect-side improvement;
- completion of missing sections;
- successor/evolution eligibility;
- new teaching utilities.

Do not create a universal "research level = +X all stats" ladder.

---

# 10. Diễn Hóa / successor

Diễn Hóa creates an authored **successor Công Pháp** with its own identity/name.

It is not:
- Công Pháp +17;
- a color/star feed system.

A predecessor may have:
- one successor;
- multiple authored branches.

When a successor replaces a predecessor as active source:
- predecessor effect does not stack with successor;
- mastery/history is preserved;
- some mastery may carry according to branch rules.

V1 uses authored successors only.
No procedural random naming/effect generation.

---

# 11. Personal discovery

A disciple may personally discover/evolve a new authored Công Pháp when eligibility is satisfied.

Initially:
- only that disciple owns the personal discovery.

To make it Sect-teachable:
- **Khắc Lục** the transmission into Tàng Kinh Các.

This preserves the fantasy that an individual can create a legacy.

---

# 12. Passive taxonomy

A Công Pháp may define:

- main passive;
- auxiliary passive;
- conditional modifier;
- trigger;
- tag modifier;
- party aura;
- unique rule.

Static self-only modifiers may remain always-on while that Công Pháp is active.

Triggered or party-wide effects must follow shared combat event/stacking rules.

---

# 13. Conflict and uniqueness

Content may define:
- conflict groups;
- unique effect families;
- strongest-only rules.

The same unique passive may not duplicate through:
- Chủ Tu + Phụ Tu;
- multiple generations of one family;
- duplicate sources that declare the same unique key.

Trigger attribution must prevent recursion.

---

# 14. Relationship to Chủ Đạo

Learning a Công Pháp does not permanently lock a class.

An eligible main Công Pháp may guide:
- Định Đạo;
- branch evolution;
- Diễn Đạo prerequisites.

Switching active Chủ Đạo does not erase:
- learned Công Pháp;
- mastery;
- history.

Only active compatible sources contribute their current ordinary effects.

---

# 15. Relationship to Kỹ Năng

Allowed relationships:

1. **Independent**
   - skill can be learned without this Công Pháp.

2. **Tag synergy**
   - this Công Pháp improves explicit skill tags/elements/roles.

3. **Prerequisite**
   - the skill requires this Công Pháp/mastery.

A Công Pháp never silently creates a combat skill unless explicit content says it grants a named transmission as a special exception.

Generic breakthrough modifiers are not owned by Công Pháp.
Rare authored effects may explicitly alter breakthrough under `CULTIVATION_BREAKTHROUGH_V2_SPEC.md`.

---

# 16. Persistence

Persist:
- learned Công Pháp IDs;
- personal mastery XP/milestones;
- active Chủ Tu/Phụ Tu selection;
- discovery/provenance/history;
- successor/branch knowledge;
- personal Khắc Lục state where relevant.

Do not persist derived final stats as Công-Pháp-owned save truth.

---

# 17. Scale contract

Target roster is 1,000–3,000 disciples.

Therefore:
- inactive learned techniques must not run combat triggers;
- active loadout is bounded 1+2;
- mastery progresses only on meaningful events;
- no per-frame scan of every learned Công Pháp.

---

# 18. Legacy migration direction

P2.3 legacy rules are not V2 authority for:
- max three learned Công Pháp;
- one-active-only final model;
- level 1–5 upgrade as final mastery;
- old generic breakthrough bonuses;
- old storage/material authorities already superseded by P3.7.

When migration is authorized:
- preserve learned identities and history where possible;
- map legacy active technique to initial Chủ Tu;
- convert old mastery/level deterministically;
- do not create duplicate transmissions.

---

# 19. Locked summary

1. Công Pháp and Kỹ Năng are separate.
2. 1 Chủ Tu + 2 Phụ Tu active.
3. Learned inactive techniques retain mastery/history but ordinary effects are inactive.
4. First archived manual unlocks Sect transmission.
5. Teaching is deterministic and does not consume a book per disciple.
6. Personal mastery uses five milestones.
7. Sect Nghiên Tu is separate.
8. Grade is rarity/depth, not a universal multiplier.
9. Diễn Hóa creates named authored successors.
10. Successor effects do not stack with predecessor.
11. Personal discovery is possible and can be Khắc Lục.
12. Conflict/unique-passive rules are explicit.
13. Switching Chủ Đạo preserves knowledge/mastery/history.
14. Technique-skill relation is independent/synergy/prerequisite.

## D10 — CULTIVATION TECHNIQUES & INHERITANCE — OWNER LOCKED 2026-12-03

TOTAL GAMEPLAY DEPTH DESIGN / G05–G07 / PR72 / ONE GAME / WEB ONLY. Design only.

| ID | Owner decision |
|---|---|
| 166C | Kết hợp công pháp tu luyện, chiến đấu, thân pháp, sinh tồn, nghề nghiệp và công pháp đặc thù. |
| 167C | Phàm – Huyền – Địa – Thiên – Tiên – Thần; phẩm cấp thể hiện độ sâu và độ hiếm, điều kiện học quy định riêng. |
| 168C | Vẫn hữu ích nhờ chi phí, hiệu ứng riêng, phối hợp hoặc khả năng Diễn Hóa. |
| 169C | Có cộng hưởng theo hệ phù hợp; chỉ công pháp đặc thù mới có điều kiện linh căn bắt buộc. |
| 170C | Cho phép học khác phái theo điều kiện; hiệu quả phụ thuộc khả năng tương thích và hướng phát triển. |
| 171C | Tông chủ đặt định hướng và giới hạn; AI đề xuất bộ công pháp, ưu tiên quyền khóa và chỉ định trực tiếp. |
| 172C | Chỉ đổi ngoài giao chiến, có thời gian thích nghi hoặc điều kiện riêng nếu công pháp yêu cầu. |
| 173C | Sử dụng thời gian học, cống hiến, linh thạch và tài nguyên đặc thù theo từng truyền thừa. |
| 174C | Tàng Kinh Các, công trình đào tạo, sư phụ hoặc địa điểm truyền thừa hợp lệ. |
| 175C | Qua thực hành phù hợp, tu luyện, nghiên cứu, truyền dạy và đóng góp thực tế. |
| 176C | Mỗi công pháp có mốc hiệu ứng riêng, có thể mở cơ chế, giảm nhược điểm hoặc tăng hiệu suất. |
| 177C | Có mảnh bí tịch, tàn thiên và điều kiện phục nguyên cụ thể; chưa hoàn chỉnh không cấp toàn bộ hiệu ứng. |
| 178C | Nghiên cứu nhằm phục nguyên, cải tiến, hỗ trợ truyền dạy và mở công pháp kế thừa đã thiết kế. |
| 179C | Có các nhánh kế thừa được thiết kế riêng, yêu cầu độ thuần thục, tài nguyên và điều kiện phù hợp. |
| 180C | Ban đầu thuộc tri thức cá nhân; có thể Khắc Lục để trở thành truyền thừa Tông Môn. |
| 181C | Xung đột theo hiệu ứng, nhóm duy nhất và quy tắc tương thích cụ thể. |
| 182C | Một số công pháp có đánh đổi đặc trưng, hiển thị rõ lợi ích, rủi ro và điều kiện sử dụng. |
| 183C | Kết hợp Tàng Kinh Các, thương mại, PvE, bí cảnh, nghiên cứu, sư đồ và cơ duyên. |
| 184C | Theo thân phận, quyền cấp phép, điều kiện học và chính sách bồi dưỡng; Tông chủ có quyền cấp ngoại lệ hợp lệ. |
| 185C | Hiện hiệu ứng, yêu cầu, độ thuần thục, nguồn truyền thừa, khả năng phối hợp và so sánh bộ công pháp. |

Cross-system reconciliation:
- Retain Công Pháp V2 identity, 1 Chủ Tu + 2 Phụ Tu, learned library, five personal mastery milestones, separate Sect research and deterministic learning. 167C explicitly locks previously candidate six-grade ladder; grade is not realm or universal scalar. No additional active slots or automatic skill kit. Preserve Combat V2 and existing school/branch/family/node IDs and all V6.3 archive data. Legacy three-path versus current twelve-school mapping requires explicit source audit; no removal or remapping authorized. A cross-school learned technique does not itself change active path or bypass authored skill eligibility.
- Learning, research, mentoring and Khắc Lục use actual authorized locations, available capacity, elapsed time and one main job (D01–D06). Sect archive ownership, individual knowledge/mastery and active effects are separate. Personal discovery is not automatically a Sect transmission; mentoring cannot bypass transmission rights or authored requirements. First complete archival unlock remains permanent and does not consume one full manual per learner. Incomplete transmissions cannot grant full effects; exact partial functionality, restoration requirements, cost and duplicate handling are content-owned and OPEN.
- Retain existing same-channel modifier composition, explicit matching-root rules and Thong Tue learning effects; active eligible sources only. No universal profession multiplier, mana bar, breakthrough chance, or extra natural Tu Vi payout. D03 manual major Tu Vi breakthrough and permanent foundation allocation remain; ordinary minor-floor advancement is automatic per existing progression authority. Explicit content-specific breakthrough effect must use existing breakthrough consumer, not automatically trigger an attempt.
- Owner lock/allocation and eligibility govern AI suggestions; no switching during combat; exact adaptation times and costs only where authored. Successor replaces predecessor effect, never stacks duplicate unique passives; learned history persists. Research/discovery/evolution use authored identities and exact-once events, no random generated power ladder.
- M09/D07/D09 sources, tradeability, protected stock, contribution, physical delivery and costs remain authoritative. Archive audit on prior HEAD found 159 codex records, 154 warehouse item records and zero drop_profiles; these are not counts of implemented Công Pháp or proof of available sources. No activation of candidate fragments, market prices, boss drop tables or skill effects. Build explicit identity-to-source-to-consumer graph and reconcile existing catalogues before expanding. Exact catalogue, grade distribution, mastery thresholds, research and teaching rates, learning requirements, cross-school compatibility and migration remain OPEN.
- No gameplay, Save, economy or asset changes authorized. Next D11 ALCHEMY SYSTEM; preserve shared satiety, fixed pill effects, manual major breakthrough and existing medicine catalogue.

## D16 content — V6.3 transmission source matrix

2026-12-03. Design candidate only; existing archive JSON has 159 codices, 150 manual items + 4 fragment items, 9 innate nonarchivable codices, zero runtime drop_profiles. This crosswalk gives every existing codex an explicit transmission direction, not a new catalogue or active rewards. Actual source generation distinguishes 105 human, 18 immortal, 36 divine codices. This archive slice covers bow/fist/poison, NOT all 12 schools. Preserve original IDs and node lineage. No fake manual for innate. 

Baseline school access candidate: introductory basic/mobility may be learned through archive/mentor after actual school eligibility, without mandatory Boss farming. Other archivable codices use earned school-specific trial, research or exploration outcome; restored using the existing fragment ID and existing candidate requirement (not approved prices). Candidate named Boss optional extra source is associated by school for testing, not a replacement of authored Boss skills or a guaranteed exact manual. Preserve D10 six technique grades, one main/two secondary and V6.3 generation/lineage independently. No random roll merely for visiting or rereading. Each successful source event must issue one actual receipt; manual owned once, archive knowledge once, personal learned node and mastery separately, physical delivery before spendable stock. Fragment costs shown are original candidates; direct manual odds, event definitions, exact level conditions, restoration consumption and unlock prerequisites remain OPEN. Realm column for proposed location uses max(generation band first realm, existing item realm rank), not an automatic hard entry gate or conversion of old metadata. Divine Boss locations remain r30. No actual drop_profiles populated or activation.

| Existing codex ID | Source skill node | Generation | Existing manual item | Existing fragment candidate cost | Nonboss source candidate | Optional named Boss candidate |
|---|---|---|---|---|---|---|
| tmb.codex.bow.common.ch0_basic.human.base | tmb.skill.bow.basic.human | human | tmb.item.codex.manual.bow.common.ch0_basic.human.base | tmb.item.codex.fragment.human ×24 | Tàng Kinh Các introductory teaching; authorized school learning (candidate) | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.common.ch0_mobility.human.base | tmb.skill.bow.mobility.human | human | tmb.item.codex.manual.bow.common.ch0_mobility.human.base | tmb.item.codex.fragment.human ×24 | Tàng Kinh Các introductory teaching; authorized school learning (candidate) | tmb.boss.thiet_giap_son_vien |
| tmb.codex.fist.common.ch0_basic.human.base | tmb.skill.fist.basic.human | human | tmb.item.codex.manual.fist.common.ch0_basic.human.base | tmb.item.codex.fragment.human ×24 | Tàng Kinh Các introductory teaching; authorized school learning (candidate) | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.common.ch0_mobility.human.base | tmb.skill.fist.mobility.human | human | tmb.item.codex.manual.fist.common.ch0_mobility.human.base | tmb.item.codex.fragment.human ×24 | Tàng Kinh Các introductory teaching; authorized school learning (candidate) | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.poison.common.ch0_basic.human.base | tmb.skill.poison.basic.human | human | tmb.item.codex.manual.poison.common.ch0_basic.human.base | tmb.item.codex.fragment.human ×24 | Tàng Kinh Các introductory teaching; authorized school learning (candidate) | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.common.ch0_mobility.human.base | tmb.skill.poison.mobility.human | human | tmb.item.codex.manual.poison.common.ch0_mobility.human.base | tmb.item.codex.fragment.human ×24 | Tàng Kinh Các introductory teaching; authorized school learning (candidate) | tmb.boss.bach_doc_chu_hau |
| tmb.codex.bow.liep_anh.ch1_active_01.human.base | tmb.skill.bow.liep_anh.active_01.human | human | tmb.item.codex.manual.bow.liep_anh.ch1_active_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.liep_anh.ch1_active_02.human.base | tmb.skill.bow.liep_anh.active_02.human | human | tmb.item.codex.manual.bow.liep_anh.ch1_active_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.liep_anh.ch2_active_03.human.base | tmb.skill.bow.liep_anh.active_03.human | human | tmb.item.codex.manual.bow.liep_anh.ch2_active_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.liep_anh.ch2_active_04.human.base | tmb.skill.bow.liep_anh.active_04.human | human | tmb.item.codex.manual.bow.liep_anh.ch2_active_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.liep_anh.ch3_ultimate.human.base | tmb.skill.bow.liep_anh.ultimate.human | human | tmb.item.codex.manual.bow.liep_anh.ch3_ultimate.human.base | tmb.item.codex.fragment.human ×36 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.liep_anh.ch1_passive_01.human.base | tmb.skill.bow.liep_anh.passive_01.human | human | tmb.item.codex.manual.bow.liep_anh.ch1_passive_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.liep_anh.ch1_passive_02.human.base | tmb.skill.bow.liep_anh.passive_02.human | human | tmb.item.codex.manual.bow.liep_anh.ch1_passive_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.liep_anh.ch2_passive_03.human.base | tmb.skill.bow.liep_anh.passive_03.human | human | tmb.item.codex.manual.bow.liep_anh.ch2_passive_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.liep_anh.ch2_passive_04.human.base | tmb.skill.bow.liep_anh.passive_04.human | human | tmb.item.codex.manual.bow.liep_anh.ch2_passive_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.liep_anh.ch2_passive_05.human.base | tmb.skill.bow.liep_anh.passive_05.human | human | tmb.item.codex.manual.bow.liep_anh.ch2_passive_05.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.liep_anh.innate.human.base | tmb.skill.bow.liep_anh.innate.human | innate | — | — | existing innate eligibility only; no manual or fragment roll | — |
| tmb.codex.bow.linh_tien.ch1_active_01.human.base | tmb.skill.bow.linh_tien.active_01.human | human | tmb.item.codex.manual.bow.linh_tien.ch1_active_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.linh_tien.ch1_active_02.human.base | tmb.skill.bow.linh_tien.active_02.human | human | tmb.item.codex.manual.bow.linh_tien.ch1_active_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.linh_tien.ch2_active_03.human.base | tmb.skill.bow.linh_tien.active_03.human | human | tmb.item.codex.manual.bow.linh_tien.ch2_active_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.linh_tien.ch2_active_04.human.base | tmb.skill.bow.linh_tien.active_04.human | human | tmb.item.codex.manual.bow.linh_tien.ch2_active_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.linh_tien.ch3_ultimate.human.base | tmb.skill.bow.linh_tien.ultimate.human | human | tmb.item.codex.manual.bow.linh_tien.ch3_ultimate.human.base | tmb.item.codex.fragment.human ×36 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.linh_tien.ch1_passive_01.human.base | tmb.skill.bow.linh_tien.passive_01.human | human | tmb.item.codex.manual.bow.linh_tien.ch1_passive_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.linh_tien.ch1_passive_02.human.base | tmb.skill.bow.linh_tien.passive_02.human | human | tmb.item.codex.manual.bow.linh_tien.ch1_passive_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.linh_tien.ch2_passive_03.human.base | tmb.skill.bow.linh_tien.passive_03.human | human | tmb.item.codex.manual.bow.linh_tien.ch2_passive_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.linh_tien.ch2_passive_04.human.base | tmb.skill.bow.linh_tien.passive_04.human | human | tmb.item.codex.manual.bow.linh_tien.ch2_passive_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.linh_tien.ch2_passive_05.human.base | tmb.skill.bow.linh_tien.passive_05.human | human | tmb.item.codex.manual.bow.linh_tien.ch2_passive_05.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.linh_tien.innate.human.base | tmb.skill.bow.linh_tien.innate.human | innate | — | — | existing innate eligibility only; no manual or fragment roll | — |
| tmb.codex.bow.thien_vu.ch1_active_01.human.base | tmb.skill.bow.thien_vu.active_01.human | human | tmb.item.codex.manual.bow.thien_vu.ch1_active_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.thien_vu.ch1_active_02.human.base | tmb.skill.bow.thien_vu.active_02.human | human | tmb.item.codex.manual.bow.thien_vu.ch1_active_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.thien_vu.ch2_active_03.human.base | tmb.skill.bow.thien_vu.active_03.human | human | tmb.item.codex.manual.bow.thien_vu.ch2_active_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.thien_vu.ch2_active_04.human.base | tmb.skill.bow.thien_vu.active_04.human | human | tmb.item.codex.manual.bow.thien_vu.ch2_active_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.thien_vu.ch3_ultimate.human.base | tmb.skill.bow.thien_vu.ultimate.human | human | tmb.item.codex.manual.bow.thien_vu.ch3_ultimate.human.base | tmb.item.codex.fragment.human ×36 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.thien_vu.ch1_passive_01.human.base | tmb.skill.bow.thien_vu.passive_01.human | human | tmb.item.codex.manual.bow.thien_vu.ch1_passive_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.thien_vu.ch1_passive_02.human.base | tmb.skill.bow.thien_vu.passive_02.human | human | tmb.item.codex.manual.bow.thien_vu.ch1_passive_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.thien_vu.ch2_passive_03.human.base | tmb.skill.bow.thien_vu.passive_03.human | human | tmb.item.codex.manual.bow.thien_vu.ch2_passive_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.thien_vu.ch2_passive_04.human.base | tmb.skill.bow.thien_vu.passive_04.human | human | tmb.item.codex.manual.bow.thien_vu.ch2_passive_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.thien_vu.ch2_passive_05.human.base | tmb.skill.bow.thien_vu.passive_05.human | human | tmb.item.codex.manual.bow.thien_vu.ch2_passive_05.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.thiet_giap_son_vien |
| tmb.codex.bow.thien_vu.innate.human.base | tmb.skill.bow.thien_vu.innate.human | innate | — | — | existing innate eligibility only; no manual or fragment roll | — |
| tmb.codex.fist.ba_quyen.ch1_active_01.human.base | tmb.skill.fist.ba_quyen.active_01.human | human | tmb.item.codex.manual.fist.ba_quyen.ch1_active_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.ba_quyen.ch1_active_02.human.base | tmb.skill.fist.ba_quyen.active_02.human | human | tmb.item.codex.manual.fist.ba_quyen.ch1_active_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.ba_quyen.ch2_active_03.human.base | tmb.skill.fist.ba_quyen.active_03.human | human | tmb.item.codex.manual.fist.ba_quyen.ch2_active_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.ba_quyen.ch2_active_04.human.base | tmb.skill.fist.ba_quyen.active_04.human | human | tmb.item.codex.manual.fist.ba_quyen.ch2_active_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.ba_quyen.ch3_ultimate.human.base | tmb.skill.fist.ba_quyen.ultimate.human | human | tmb.item.codex.manual.fist.ba_quyen.ch3_ultimate.human.base | tmb.item.codex.fragment.human ×36 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.ba_quyen.ch1_passive_01.human.base | tmb.skill.fist.ba_quyen.passive_01.human | human | tmb.item.codex.manual.fist.ba_quyen.ch1_passive_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.ba_quyen.ch1_passive_02.human.base | tmb.skill.fist.ba_quyen.passive_02.human | human | tmb.item.codex.manual.fist.ba_quyen.ch1_passive_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.ba_quyen.ch2_passive_03.human.base | tmb.skill.fist.ba_quyen.passive_03.human | human | tmb.item.codex.manual.fist.ba_quyen.ch2_passive_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.ba_quyen.ch2_passive_04.human.base | tmb.skill.fist.ba_quyen.passive_04.human | human | tmb.item.codex.manual.fist.ba_quyen.ch2_passive_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.ba_quyen.ch2_passive_05.human.base | tmb.skill.fist.ba_quyen.passive_05.human | human | tmb.item.codex.manual.fist.ba_quyen.ch2_passive_05.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.ba_quyen.innate.human.base | tmb.skill.fist.ba_quyen.innate.human | innate | — | — | existing innate eligibility only; no manual or fragment roll | — |
| tmb.codex.fist.kim_cang.ch1_active_01.human.base | tmb.skill.fist.kim_cang.active_01.human | human | tmb.item.codex.manual.fist.kim_cang.ch1_active_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.kim_cang.ch1_active_02.human.base | tmb.skill.fist.kim_cang.active_02.human | human | tmb.item.codex.manual.fist.kim_cang.ch1_active_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.kim_cang.ch2_active_03.human.base | tmb.skill.fist.kim_cang.active_03.human | human | tmb.item.codex.manual.fist.kim_cang.ch2_active_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.kim_cang.ch2_active_04.human.base | tmb.skill.fist.kim_cang.active_04.human | human | tmb.item.codex.manual.fist.kim_cang.ch2_active_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.kim_cang.ch3_ultimate.human.base | tmb.skill.fist.kim_cang.ultimate.human | human | tmb.item.codex.manual.fist.kim_cang.ch3_ultimate.human.base | tmb.item.codex.fragment.human ×36 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.kim_cang.ch1_passive_01.human.base | tmb.skill.fist.kim_cang.passive_01.human | human | tmb.item.codex.manual.fist.kim_cang.ch1_passive_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.kim_cang.ch1_passive_02.human.base | tmb.skill.fist.kim_cang.passive_02.human | human | tmb.item.codex.manual.fist.kim_cang.ch1_passive_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.kim_cang.ch2_passive_03.human.base | tmb.skill.fist.kim_cang.passive_03.human | human | tmb.item.codex.manual.fist.kim_cang.ch2_passive_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.kim_cang.ch2_passive_04.human.base | tmb.skill.fist.kim_cang.passive_04.human | human | tmb.item.codex.manual.fist.kim_cang.ch2_passive_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.kim_cang.ch2_passive_05.human.base | tmb.skill.fist.kim_cang.passive_05.human | human | tmb.item.codex.manual.fist.kim_cang.ch2_passive_05.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.kim_cang.innate.human.base | tmb.skill.fist.kim_cang.innate.human | innate | — | — | existing innate eligibility only; no manual or fragment roll | — |
| tmb.codex.fist.huyet_quyen.ch1_active_01.human.base | tmb.skill.fist.huyet_quyen.active_01.human | human | tmb.item.codex.manual.fist.huyet_quyen.ch1_active_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.huyet_quyen.ch1_active_02.human.base | tmb.skill.fist.huyet_quyen.active_02.human | human | tmb.item.codex.manual.fist.huyet_quyen.ch1_active_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.huyet_quyen.ch2_active_03.human.base | tmb.skill.fist.huyet_quyen.active_03.human | human | tmb.item.codex.manual.fist.huyet_quyen.ch2_active_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.huyet_quyen.ch2_active_04.human.base | tmb.skill.fist.huyet_quyen.active_04.human | human | tmb.item.codex.manual.fist.huyet_quyen.ch2_active_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.huyet_quyen.ch3_ultimate.human.base | tmb.skill.fist.huyet_quyen.ultimate.human | human | tmb.item.codex.manual.fist.huyet_quyen.ch3_ultimate.human.base | tmb.item.codex.fragment.human ×36 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.huyet_quyen.ch1_passive_01.human.base | tmb.skill.fist.huyet_quyen.passive_01.human | human | tmb.item.codex.manual.fist.huyet_quyen.ch1_passive_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.huyet_quyen.ch1_passive_02.human.base | tmb.skill.fist.huyet_quyen.passive_02.human | human | tmb.item.codex.manual.fist.huyet_quyen.ch1_passive_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.huyet_quyen.ch2_passive_03.human.base | tmb.skill.fist.huyet_quyen.passive_03.human | human | tmb.item.codex.manual.fist.huyet_quyen.ch2_passive_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.huyet_quyen.ch2_passive_04.human.base | tmb.skill.fist.huyet_quyen.passive_04.human | human | tmb.item.codex.manual.fist.huyet_quyen.ch2_passive_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.huyet_quyen.ch2_passive_05.human.base | tmb.skill.fist.huyet_quyen.passive_05.human | human | tmb.item.codex.manual.fist.huyet_quyen.ch2_passive_05.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.xich_viem_lang_vuong |
| tmb.codex.fist.huyet_quyen.innate.human.base | tmb.skill.fist.huyet_quyen.innate.human | innate | — | — | existing innate eligibility only; no manual or fragment roll | — |
| tmb.codex.poison.doc_cham.ch1_active_01.human.base | tmb.skill.poison.doc_cham.active_01.human | human | tmb.item.codex.manual.poison.doc_cham.ch1_active_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.doc_cham.ch1_active_02.human.base | tmb.skill.poison.doc_cham.active_02.human | human | tmb.item.codex.manual.poison.doc_cham.ch1_active_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.doc_cham.ch2_active_03.human.base | tmb.skill.poison.doc_cham.active_03.human | human | tmb.item.codex.manual.poison.doc_cham.ch2_active_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.doc_cham.ch2_active_04.human.base | tmb.skill.poison.doc_cham.active_04.human | human | tmb.item.codex.manual.poison.doc_cham.ch2_active_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.doc_cham.ch3_ultimate.human.base | tmb.skill.poison.doc_cham.ultimate.human | human | tmb.item.codex.manual.poison.doc_cham.ch3_ultimate.human.base | tmb.item.codex.fragment.human ×36 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.doc_cham.ch1_passive_01.human.base | tmb.skill.poison.doc_cham.passive_01.human | human | tmb.item.codex.manual.poison.doc_cham.ch1_passive_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.doc_cham.ch1_passive_02.human.base | tmb.skill.poison.doc_cham.passive_02.human | human | tmb.item.codex.manual.poison.doc_cham.ch1_passive_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.doc_cham.ch2_passive_03.human.base | tmb.skill.poison.doc_cham.passive_03.human | human | tmb.item.codex.manual.poison.doc_cham.ch2_passive_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.doc_cham.ch2_passive_04.human.base | tmb.skill.poison.doc_cham.passive_04.human | human | tmb.item.codex.manual.poison.doc_cham.ch2_passive_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.doc_cham.ch2_passive_05.human.base | tmb.skill.poison.doc_cham.passive_05.human | human | tmb.item.codex.manual.poison.doc_cham.ch2_passive_05.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.doc_cham.innate.human.base | tmb.skill.poison.doc_cham.innate.human | innate | — | — | existing innate eligibility only; no manual or fragment roll | — |
| tmb.codex.poison.co_doc.ch1_active_01.human.base | tmb.skill.poison.co_doc.active_01.human | human | tmb.item.codex.manual.poison.co_doc.ch1_active_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.co_doc.ch1_active_02.human.base | tmb.skill.poison.co_doc.active_02.human | human | tmb.item.codex.manual.poison.co_doc.ch1_active_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.co_doc.ch2_active_03.human.base | tmb.skill.poison.co_doc.active_03.human | human | tmb.item.codex.manual.poison.co_doc.ch2_active_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.co_doc.ch2_active_04.human.base | tmb.skill.poison.co_doc.active_04.human | human | tmb.item.codex.manual.poison.co_doc.ch2_active_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.co_doc.ch3_ultimate.human.base | tmb.skill.poison.co_doc.ultimate.human | human | tmb.item.codex.manual.poison.co_doc.ch3_ultimate.human.base | tmb.item.codex.fragment.human ×36 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.co_doc.ch1_passive_01.human.base | tmb.skill.poison.co_doc.passive_01.human | human | tmb.item.codex.manual.poison.co_doc.ch1_passive_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.co_doc.ch1_passive_02.human.base | tmb.skill.poison.co_doc.passive_02.human | human | tmb.item.codex.manual.poison.co_doc.ch1_passive_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.co_doc.ch2_passive_03.human.base | tmb.skill.poison.co_doc.passive_03.human | human | tmb.item.codex.manual.poison.co_doc.ch2_passive_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.co_doc.ch2_passive_04.human.base | tmb.skill.poison.co_doc.passive_04.human | human | tmb.item.codex.manual.poison.co_doc.ch2_passive_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.co_doc.ch2_passive_05.human.base | tmb.skill.poison.co_doc.passive_05.human | human | tmb.item.codex.manual.poison.co_doc.ch2_passive_05.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.co_doc.innate.human.base | tmb.skill.poison.co_doc.innate.human | innate | — | — | existing innate eligibility only; no manual or fragment roll | — |
| tmb.codex.poison.duoc_doc.ch1_active_01.human.base | tmb.skill.poison.duoc_doc.active_01.human | human | tmb.item.codex.manual.poison.duoc_doc.ch1_active_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.duoc_doc.ch1_active_02.human.base | tmb.skill.poison.duoc_doc.active_02.human | human | tmb.item.codex.manual.poison.duoc_doc.ch1_active_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.duoc_doc.ch2_active_03.human.base | tmb.skill.poison.duoc_doc.active_03.human | human | tmb.item.codex.manual.poison.duoc_doc.ch2_active_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.duoc_doc.ch2_active_04.human.base | tmb.skill.poison.duoc_doc.active_04.human | human | tmb.item.codex.manual.poison.duoc_doc.ch2_active_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.duoc_doc.ch3_ultimate.human.base | tmb.skill.poison.duoc_doc.ultimate.human | human | tmb.item.codex.manual.poison.duoc_doc.ch3_ultimate.human.base | tmb.item.codex.fragment.human ×36 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.duoc_doc.ch1_passive_01.human.base | tmb.skill.poison.duoc_doc.passive_01.human | human | tmb.item.codex.manual.poison.duoc_doc.ch1_passive_01.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.duoc_doc.ch1_passive_02.human.base | tmb.skill.poison.duoc_doc.passive_02.human | human | tmb.item.codex.manual.poison.duoc_doc.ch1_passive_02.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.duoc_doc.ch2_passive_03.human.base | tmb.skill.poison.duoc_doc.passive_03.human | human | tmb.item.codex.manual.poison.duoc_doc.ch2_passive_03.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.duoc_doc.ch2_passive_04.human.base | tmb.skill.poison.duoc_doc.passive_04.human | human | tmb.item.codex.manual.poison.duoc_doc.ch2_passive_04.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.duoc_doc.ch2_passive_05.human.base | tmb.skill.poison.duoc_doc.passive_05.human | human | tmb.item.codex.manual.poison.duoc_doc.ch2_passive_05.human.base | tmb.item.codex.fragment.human ×24 | hunt_r01 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.bach_doc_chu_hau |
| tmb.codex.poison.duoc_doc.innate.human.base | tmb.skill.poison.duoc_doc.innate.human | innate | — | — | existing innate eligibility only; no manual or fragment roll | — |
| tmb.codex.bow.liep_anh.lineage_a.immortal | tmb.skill.bow.liep_anh.active_01.immortal.a | immortal | tmb.item.codex.manual.bow.liep_anh.lineage_a.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.loi_nguc_tien_tuong |
| tmb.codex.bow.liep_anh.lineage_b.immortal | tmb.skill.bow.liep_anh.active_01.immortal.b | immortal | tmb.item.codex.manual.bow.liep_anh.lineage_b.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.loi_nguc_tien_tuong |
| tmb.codex.bow.linh_tien.lineage_a.immortal | tmb.skill.bow.linh_tien.active_01.immortal.a | immortal | tmb.item.codex.manual.bow.linh_tien.lineage_a.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.loi_nguc_tien_tuong |
| tmb.codex.bow.linh_tien.lineage_b.immortal | tmb.skill.bow.linh_tien.active_01.immortal.b | immortal | tmb.item.codex.manual.bow.linh_tien.lineage_b.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.loi_nguc_tien_tuong |
| tmb.codex.bow.thien_vu.lineage_a.immortal | tmb.skill.bow.thien_vu.active_01.immortal.a | immortal | tmb.item.codex.manual.bow.thien_vu.lineage_a.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.loi_nguc_tien_tuong |
| tmb.codex.bow.thien_vu.lineage_b.immortal | tmb.skill.bow.thien_vu.active_01.immortal.b | immortal | tmb.item.codex.manual.bow.thien_vu.lineage_b.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.loi_nguc_tien_tuong |
| tmb.codex.fist.ba_quyen.lineage_a.immortal | tmb.skill.fist.ba_quyen.active_01.immortal.a | immortal | tmb.item.codex.manual.fist.ba_quyen.lineage_a.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.han_nguyet_ao_hau |
| tmb.codex.fist.ba_quyen.lineage_b.immortal | tmb.skill.fist.ba_quyen.active_01.immortal.b | immortal | tmb.item.codex.manual.fist.ba_quyen.lineage_b.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.han_nguyet_ao_hau |
| tmb.codex.fist.kim_cang.lineage_a.immortal | tmb.skill.fist.kim_cang.active_01.immortal.a | immortal | tmb.item.codex.manual.fist.kim_cang.lineage_a.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.han_nguyet_ao_hau |
| tmb.codex.fist.kim_cang.lineage_b.immortal | tmb.skill.fist.kim_cang.active_01.immortal.b | immortal | tmb.item.codex.manual.fist.kim_cang.lineage_b.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.han_nguyet_ao_hau |
| tmb.codex.fist.huyet_quyen.lineage_a.immortal | tmb.skill.fist.huyet_quyen.active_01.immortal.a | immortal | tmb.item.codex.manual.fist.huyet_quyen.lineage_a.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.han_nguyet_ao_hau |
| tmb.codex.fist.huyet_quyen.lineage_b.immortal | tmb.skill.fist.huyet_quyen.active_01.immortal.b | immortal | tmb.item.codex.manual.fist.huyet_quyen.lineage_b.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.han_nguyet_ao_hau |
| tmb.codex.poison.doc_cham.lineage_a.immortal | tmb.skill.poison.doc_cham.active_01.immortal.a | immortal | tmb.item.codex.manual.poison.doc_cham.lineage_a.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.u_minh_co_tien |
| tmb.codex.poison.doc_cham.lineage_b.immortal | tmb.skill.poison.doc_cham.active_01.immortal.b | immortal | tmb.item.codex.manual.poison.doc_cham.lineage_b.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.u_minh_co_tien |
| tmb.codex.poison.co_doc.lineage_a.immortal | tmb.skill.poison.co_doc.active_01.immortal.a | immortal | tmb.item.codex.manual.poison.co_doc.lineage_a.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.u_minh_co_tien |
| tmb.codex.poison.co_doc.lineage_b.immortal | tmb.skill.poison.co_doc.active_01.immortal.b | immortal | tmb.item.codex.manual.poison.co_doc.lineage_b.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.u_minh_co_tien |
| tmb.codex.poison.duoc_doc.lineage_a.immortal | tmb.skill.poison.duoc_doc.active_01.immortal.a | immortal | tmb.item.codex.manual.poison.duoc_doc.lineage_a.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.u_minh_co_tien |
| tmb.codex.poison.duoc_doc.lineage_b.immortal | tmb.skill.poison.duoc_doc.active_01.immortal.b | immortal | tmb.item.codex.manual.poison.duoc_doc.lineage_b.immortal | tmb.item.codex.fragment.immortal ×60 | hunt_r11 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.u_minh_co_tien |
| tmb.codex.bow.liep_anh.lineage_a.divine | tmb.skill.bow.liep_anh.active_01.divine.a | divine | tmb.item.codex.manual.bow.liep_anh.lineage_a.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.cuu_tieu_kiep_long |
| tmb.codex.bow.liep_anh.lineage_b.divine | tmb.skill.bow.liep_anh.active_01.divine.b | divine | tmb.item.codex.manual.bow.liep_anh.lineage_b.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.cuu_tieu_kiep_long |
| tmb.codex.bow.linh_tien.lineage_a.divine | tmb.skill.bow.linh_tien.active_01.divine.a | divine | tmb.item.codex.manual.bow.linh_tien.lineage_a.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.cuu_tieu_kiep_long |
| tmb.codex.bow.linh_tien.lineage_b.divine | tmb.skill.bow.linh_tien.active_01.divine.b | divine | tmb.item.codex.manual.bow.linh_tien.lineage_b.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.cuu_tieu_kiep_long |
| tmb.codex.bow.thien_vu.lineage_a.divine | tmb.skill.bow.thien_vu.active_01.divine.a | divine | tmb.item.codex.manual.bow.thien_vu.lineage_a.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.cuu_tieu_kiep_long |
| tmb.codex.bow.thien_vu.lineage_b.divine | tmb.skill.bow.thien_vu.active_01.divine.b | divine | tmb.item.codex.manual.bow.thien_vu.lineage_b.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.cuu_tieu_kiep_long |
| tmb.codex.fist.ba_quyen.lineage_a.divine | tmb.skill.fist.ba_quyen.active_01.divine.a | divine | tmb.item.codex.manual.fist.ba_quyen.lineage_a.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.bat_diet_huyet_ma_ton |
| tmb.codex.fist.ba_quyen.lineage_b.divine | tmb.skill.fist.ba_quyen.active_01.divine.b | divine | tmb.item.codex.manual.fist.ba_quyen.lineage_b.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.bat_diet_huyet_ma_ton |
| tmb.codex.fist.kim_cang.lineage_a.divine | tmb.skill.fist.kim_cang.active_01.divine.a | divine | tmb.item.codex.manual.fist.kim_cang.lineage_a.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.bat_diet_huyet_ma_ton |
| tmb.codex.fist.kim_cang.lineage_b.divine | tmb.skill.fist.kim_cang.active_01.divine.b | divine | tmb.item.codex.manual.fist.kim_cang.lineage_b.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.bat_diet_huyet_ma_ton |
| tmb.codex.fist.huyet_quyen.lineage_a.divine | tmb.skill.fist.huyet_quyen.active_01.divine.a | divine | tmb.item.codex.manual.fist.huyet_quyen.lineage_a.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.bat_diet_huyet_ma_ton |
| tmb.codex.fist.huyet_quyen.lineage_b.divine | tmb.skill.fist.huyet_quyen.active_01.divine.b | divine | tmb.item.codex.manual.fist.huyet_quyen.lineage_b.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.bat_diet_huyet_ma_ton |
| tmb.codex.poison.doc_cham.lineage_a.divine | tmb.skill.poison.doc_cham.active_01.divine.a | divine | tmb.item.codex.manual.poison.doc_cham.lineage_a.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.thai_so_phap_tac_de |
| tmb.codex.poison.doc_cham.lineage_b.divine | tmb.skill.poison.doc_cham.active_01.divine.b | divine | tmb.item.codex.manual.poison.doc_cham.lineage_b.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.thai_so_phap_tac_de |
| tmb.codex.poison.co_doc.lineage_a.divine | tmb.skill.poison.co_doc.active_01.divine.a | divine | tmb.item.codex.manual.poison.co_doc.lineage_a.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.thai_so_phap_tac_de |
| tmb.codex.poison.co_doc.lineage_b.divine | tmb.skill.poison.co_doc.active_01.divine.b | divine | tmb.item.codex.manual.poison.co_doc.lineage_b.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.thai_so_phap_tac_de |
| tmb.codex.poison.duoc_doc.lineage_a.divine | tmb.skill.poison.duoc_doc.active_01.divine.a | divine | tmb.item.codex.manual.poison.duoc_doc.lineage_a.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.thai_so_phap_tac_de |
| tmb.codex.poison.duoc_doc.lineage_b.divine | tmb.skill.poison.duoc_doc.active_01.divine.b | divine | tmb.item.codex.manual.poison.duoc_doc.lineage_b.divine | tmb.item.codex.fragment.divine ×90 | hunt_r21 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.thai_so_phap_tac_de |
| tmb.codex.bow.liep_anh.rare_lineage_a.divine | tmb.skill.bow.liep_anh.ultimate.rare.a | divine | tmb.item.codex.manual.bow.liep_anh.rare_lineage_a.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.cuu_tieu_kiep_long |
| tmb.codex.bow.liep_anh.rare_lineage_b.divine | tmb.skill.bow.liep_anh.ultimate.rare.b | divine | tmb.item.codex.manual.bow.liep_anh.rare_lineage_b.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.cuu_tieu_kiep_long |
| tmb.codex.bow.linh_tien.rare_lineage_a.divine | tmb.skill.bow.linh_tien.ultimate.rare.a | divine | tmb.item.codex.manual.bow.linh_tien.rare_lineage_a.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.cuu_tieu_kiep_long |
| tmb.codex.bow.linh_tien.rare_lineage_b.divine | tmb.skill.bow.linh_tien.ultimate.rare.b | divine | tmb.item.codex.manual.bow.linh_tien.rare_lineage_b.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.cuu_tieu_kiep_long |
| tmb.codex.bow.thien_vu.rare_lineage_a.divine | tmb.skill.bow.thien_vu.ultimate.rare.a | divine | tmb.item.codex.manual.bow.thien_vu.rare_lineage_a.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.cuu_tieu_kiep_long |
| tmb.codex.bow.thien_vu.rare_lineage_b.divine | tmb.skill.bow.thien_vu.ultimate.rare.b | divine | tmb.item.codex.manual.bow.thien_vu.rare_lineage_b.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / ordinary exploration / ranged combat training trial / earned fragment or school-specific transmission | tmb.boss.cuu_tieu_kiep_long |
| tmb.codex.fist.ba_quyen.rare_lineage_a.divine | tmb.skill.fist.ba_quyen.ultimate.rare.a | divine | tmb.item.codex.manual.fist.ba_quyen.rare_lineage_a.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.bat_diet_huyet_ma_ton |
| tmb.codex.fist.ba_quyen.rare_lineage_b.divine | tmb.skill.fist.ba_quyen.ultimate.rare.b | divine | tmb.item.codex.manual.fist.ba_quyen.rare_lineage_b.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.bat_diet_huyet_ma_ton |
| tmb.codex.fist.kim_cang.rare_lineage_a.divine | tmb.skill.fist.kim_cang.ultimate.rare.a | divine | tmb.item.codex.manual.fist.kim_cang.rare_lineage_a.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.bat_diet_huyet_ma_ton |
| tmb.codex.fist.kim_cang.rare_lineage_b.divine | tmb.skill.fist.kim_cang.ultimate.rare.b | divine | tmb.item.codex.manual.fist.kim_cang.rare_lineage_b.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.bat_diet_huyet_ma_ton |
| tmb.codex.fist.huyet_quyen.rare_lineage_a.divine | tmb.skill.fist.huyet_quyen.ultimate.rare.a | divine | tmb.item.codex.manual.fist.huyet_quyen.rare_lineage_a.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.bat_diet_huyet_ma_ton |
| tmb.codex.fist.huyet_quyen.rare_lineage_b.divine | tmb.skill.fist.huyet_quyen.ultimate.rare.b | divine | tmb.item.codex.manual.fist.huyet_quyen.rare_lineage_b.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / ordinary martial training / physical trial / earned fragment or school-specific transmission | tmb.boss.bat_diet_huyet_ma_ton |
| tmb.codex.poison.doc_cham.rare_lineage_a.divine | tmb.skill.poison.doc_cham.ultimate.rare.a | divine | tmb.item.codex.manual.poison.doc_cham.rare_lineage_a.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.thai_so_phap_tac_de |
| tmb.codex.poison.doc_cham.rare_lineage_b.divine | tmb.skill.poison.doc_cham.ultimate.rare.b | divine | tmb.item.codex.manual.poison.doc_cham.rare_lineage_b.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.thai_so_phap_tac_de |
| tmb.codex.poison.co_doc.rare_lineage_a.divine | tmb.skill.poison.co_doc.ultimate.rare.a | divine | tmb.item.codex.manual.poison.co_doc.rare_lineage_a.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.thai_so_phap_tac_de |
| tmb.codex.poison.co_doc.rare_lineage_b.divine | tmb.skill.poison.co_doc.ultimate.rare.b | divine | tmb.item.codex.manual.poison.co_doc.rare_lineage_b.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.thai_so_phap_tac_de |
| tmb.codex.poison.duoc_doc.rare_lineage_a.divine | tmb.skill.poison.duoc_doc.ultimate.rare.a | divine | tmb.item.codex.manual.poison.duoc_doc.rare_lineage_a.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.thai_so_phap_tac_de |
| tmb.codex.poison.duoc_doc.rare_lineage_b.divine | tmb.skill.poison.duoc_doc.ultimate.rare.b | divine | tmb.item.codex.manual.poison.duoc_doc.rare_lineage_b.divine | tmb.item.codex.fragment.rare_divine ×120 | hunt_r21 / herb research / poison counterplay trial / earned fragment or school-specific transmission | tmb.boss.thai_so_phap_tac_de |

For remaining nine schools, do not infer archive manual IDs from SK01 lore or generate duplicate fake entries; source roster and actual V6.3 node crosswalk required. Current manual routes are a concrete design matrix, not verified source availability or 150 completed game drops.
