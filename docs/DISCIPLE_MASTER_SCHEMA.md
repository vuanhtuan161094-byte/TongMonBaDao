# Tông Môn Bá Đạo — MASTER SCHEMA NHÂN VẬT

Date: 2026-10-07
Status: CANONICAL MASTER CONTRACT

Tài liệu này là nguồn duy nhất để trả lời: một đệ tử có những lớp nào, lớp nào được random, random khi nào, giá trị nào là cố định, giá trị nào phát triển được, và hệ nào được phép biến đổi bằng vật phẩm/cơ duyên.

Mọi phase nhân vật sau P2.8 phải đọc tài liệu này trước. Spec phase chỉ được chi tiết hóa một dòng trong master schema, không được tự tạo một mô hình nhân vật khác.

Companion authorities:
- `docs/DISCIPLE_V2_DESIGN_LEDGER.md` — locked decisions, provisional constants, future-but-not-implemented rules, reference lessons;
- `docs/DISCIPLE_V2_ROADMAP.md` — complete disciple-system map and historical design order;
- `docs/DISCIPLE_V2_CHARACTER_IMPLEMENTATION_PLAN.md` — **2026-10-09 next priority: working Disciple V2, source-to-consumer tracking, stepwise tests**;
- `docs/P3_7C1_FOUNDATION_DAN_TIEN_SPEC.md` — implemented lục-duy + Dẫn Tiên authority.
- `docs/DISCIPLE_CHARACTERISTICS_STAT_FRAMEWORK_V2.md` — locked canonical character/stat-channel ownership before Trait/Bloodline/Physique.
- `docs/COMBAT_STATS_V2_SPEC.md` — locked derived combat-stat registry and composition rules.
- `docs/TRAITS_V2_SPEC.md` — locked Trait/Đặc Chất V2 design authority.
- `docs/DESTINY_V2_SPEC.md` — locked Mệnh Cách V2 authority; multiple compatible owned fates, 0.50% congenital rate, high-impact rules and Mệnh Cục combinations.
- `docs/BLOODLINE_V2_SPEC.md` — locked Huyết Mạch V2 authority; 2% congenital rate, purity 1–100, Chân Huyết/Phản Tổ, deterministic refinement and post-birth Bloodline transformation.
- `docs/REALM_LADDER_V2_SPEC.md` — locked 30×10 Tu Vi + 30×10 Luyện Thể ladder across Nhân/Tiên/Thần Giới.
- `docs/BODY_CULTIVATION_V2_SPEC.md` — locked Luyện Thể core + expedition-only Thể Lực authority.

## Long-term nurture law

The player must be able to keep and develop one disciple for the entire game.

Canonical consequences:
- weak birth increases required time/resources but does not impose a universal final ceiling;
- every major growth/power layer should eventually have an explicit improvement/transformation route;
- immutable birth history is preserved separately from current permanent growth;
- no system may silently erase months of investment by rerolling hidden identity;
- rare birth remains valuable because it saves enormous time/resources and can create special combinations.

---

# 1. Luật sinh một con người

Chiêu Hiền/Tuyển thường/Nhân Duyên đều tạo **một con người hoàn chỉnh**. Không quay riêng một rarity rồi mới ráp nhân vật về sau.

Cùng `world seed + recruitment source + generation index` phải tạo lại đúng cùng hồ sơ.

Thứ tự canonical:

1. identity seed + recruitment source;
2. tên/chủng tộc/giới tính/xuất thân;
3. sáu thuộc tính nền;
4. Phẩm chất Đệ tử được SUY RA từ sáu thuộc tính nền;
5. personality core + behavioral biases;
6. Linh Căn: nguyên tố + số hệ + độ tinh thuần;
7. thiên phú nghề/bẩm sinh liên quan nghề;
8. Đặc Chất: visible + latent;
9. Huyết Mạch: có/không -> loại -> độ thuần -> trạng thái phát hiện;
10. Thể Chất: cấp cơ thể -> loại dị thể đặc biệt có/không -> latent transformation nếu có;
11. Thiên Mệnh latent nếu có;
12. tuổi + thọ mệnh nền;
13. V2 production progression start: Phàm Nhân tầng 1 + Phàm Thân tầng 1, both 0 EXP;
14. derive HP/combat power/current capability từ các lớp trên.

**Combat power không được roll như identity độc lập.** Nó là kết quả của con người hiện tại.

Reveal/awakening không được reroll identity ẩn.

---

# 2. Bảng tổng — random, cố định, cập nhật

| Lớp | Sinh ban đầu | Cố định? | Có thể phát triển/đổi? | Cách thay đổi canonical |
|---|---|---|---|---|
| ID/profile seed | deterministic | Gần tuyệt đối | Không | Không reroll |
| Nguồn tuyển | do cách gặp nhân vật | Có | Không | lịch sử gốc |
| Tên hiển thị | random | Không hoàn toàn | Có | player đổi tên; identity không đổi |
| Chủng tộc | random/theo nguồn về sau; hiện Human | Gốc cố định | Chỉ đại biến đổi nếu game có | không đổi bằng training thường |
| Giới tính | random | Gốc cố định | Không bằng progression thường | identity |
| Xuất thân | random | Có | Không | lịch sử gốc |
| Tư Chất | random theo source | Birth snapshot cố định | Có, không hard cap | đan/vật phẩm cải căn, thiên tài địa bảo, cơ duyên, permanent growth hợp lệ |
| Căn Cốt | random theo source | Birth snapshot cố định | Có, không hard cap | đan/vật phẩm luyện thể, cải tạo cơ thể, bảo vật, permanent growth hợp lệ |
| Cơ Duyên | random theo source | Birth snapshot cố định | Có, không hard cap | khí vận, bảo vật, đại sự kiện, permanent growth hợp lệ |
| Thông Tuệ | random theo source | Birth snapshot cố định | Có, không hard cap | ngộ đạo, vật phẩm, cải tạo thần thức, permanent growth hợp lệ |
| Mị Lực | random theo source | Birth snapshot cố định | Có, không hard cap | vật phẩm, danh vọng/cơ duyên cải tạo permanent; trạng thái/title có thể buff hiệu dụng riêng |
| Tiềm Lực | random theo source | Birth snapshot cố định | Có, không hard cap | cải căn, đề thăng, đại cơ duyên, permanent growth hợp lệ |
| Phẩm chất Đệ tử | derived, không roll riêng | Không | Có thể tăng | tự recompute khi permanent foundation vượt ngưỡng |
| Personality core | random | Khá ổn định | Có thể biến chuyển lớn | biến cố đời người; không tăng XP thường |
| Risk/Spend/Survival bias | random quanh personality | mềm | Có thể dịch chuyển có giới hạn | kinh nghiệm sống/sự kiện/chính sách sau này |
| Active Goal | không phải innate rarity | Không | Thay đổi thường xuyên | hoàn cảnh, ký ức, mục tiêu cá nhân |
| Linh căn — số hệ/nguyên tố | random 1–5 | birth snapshot cố định | Có thể thêm căn mới cực đắt | đại cải tạo bằng Linh Tủy + Ngũ Hành Bản Nguyên; refine thường KHÔNG đổi hệ |
| Linh căn — purity từng hệ | random riêng từng căn, 1–100 | birth snapshot cố định | Có | Linh Tủy +1 deterministic; 99->100 cần thêm Ngũ Hành Bản Nguyên; không diminishing gain |
| Cộng Hưởng Linh Căn | derived từ số căn current đạt 100 | Không | Có | tự recompute; R=1.10/1.25/1.45/1.70/2.00 ở 1/2/3/4/5 căn viên mãn |
| Dị Linh Căn | 0,20% congenital default: 0,19% latent + 0,01% awakened; max 1 congenital ordinary | latent identity cố định từ lúc sinh | Có thể reveal/awaken; người không latent vẫn có thể hậu thiên tạo | Lôi/Phong/Băng/Dương/U Minh V1; trạng thái Tiềm Ẩn/Hiển Lộ, sau đó cảnh giới Thức Tỉnh → Thuế Biến → Viên Mãn; không purity riêng; không reroll; chi tiết `docs/SPIRITUAL_ROOT_V2_SPEC.md` |
| Profession talent bẩm sinh | random | khá ổn định | có thể thêm trait hiếm sau này | cơ duyên/đào tạo đặc biệt, không thay profession XP |
| Profession XP | 0/thấp khi sinh | Không | Có | thật sự làm nghề |
| Work preference | personality/life derived | Không | Có | trải nghiệm/chính sách/assignment |
| Đặc Chất visible | random | thường ổn định | có thể thêm/mất nếu event hợp lý | event lớn, tu luyện, thương tích, thành tựu |
| Đặc Chất latent | random từ seed | cố định trước reveal | reveal | lived-history threshold; không reroll |
| Huyết Mạch — bẩm sinh | ordinary: 98% none / 1.60% latent / 0.40% revealed; max 1 congenital special Bloodline | birth identity/purity snapshot cố định | Có thể reveal/awaken; hậu thiên có thể thêm nhiều Bloodline | `docs/BLOODLINE_V2_SPEC.md`; không reroll |
| Huyết Mạch — loại | deterministic nếu có | gốc/provenance cố định | Có thể Ban Huyết / Hoán Huyết / Dung Huyết cực đắt | multiple compatible Bloodlines, no universal lifetime hard cap |
| Huyết Mạch — độ thuần | integer 1–100 riêng từng Bloodline | birth purity snapshot cố định nếu congenital | Có | Huyết Tinh +1 deterministic; 99->100 cần Tổ Huyết; không diminishing gain |
| Huyết Mạch — phát hiện | latent/revealed từ birth seed | hidden identity cố định | Có | significant-history reveal; retroactive; không reroll |
| Huyết Mạch — thức tỉnh | inactive trước awakening | Không | Có | 8 Huyết Tinh + 1 Yêu Đan starting recipe; purity >=50 = Chân Huyết, purity 100 = Phản Tổ |
| Thể Chất — Core Physique | ordinary: 97% none / 2.70% revealed / 0.30% latent special | congenital identity/reveal snapshot cố định | Có thể Cải/Tái Tạo/Tiến Hóa/Dung Thể | một active Core; không grade/purity/temper; `docs/PHYSIQUE_V2_SPEC.md` |
| Thể Chất — trạng thái phát hiện | latent/revealed nếu congenital special | hidden identity cố định | reveal | significant-history reveal; không reroll; effectless content không được enable |
| Thể Chất — history/provenance | tạo từ birth + mọi body transformation | append-only | Có | Cải/Tái Tạo/Tiến Hóa/Dung Thể; history không tự cho stat |
| Thiên Mệnh | latent random cực hiếm | identity ẩn | thức tỉnh/phân nhánh | đại sự kiện/cơ duyên; không XP thường |
| Tuổi | random theo source | Không | Tăng theo thời gian | simulation time |
| Thọ mệnh cơ sở | derived từ race/foundation | base ổn định | Không trực tiếp | gốc sinh học |
| Thọ mệnh tối đa hiện tại | derived | Không | Có | đại cảnh giới, thọ đan, bảo vật, huyết mạch/thể chất/thiên mệnh phù hợp |
| Cảnh giới | **V2 production fixed: Phàm Nhân tầng 1** | Không | Có | passive natural Tu Vi + Chuyên Tu + fixed sources + đột phá |
| Tu vi progress | **V2 production = 0 EXP** | Không | Có | continuous natural Tu Vi per simulation minute; Chuyên Tu accelerates same source; fixed pills/Tinh Nguyên/content |
| Luyện thể | **V2 production fixed: Phàm Thân tầng 1, 0 EXP** | Không | Có | explicit body training/content only; Căn Cốt controls natural body-XP speed; see `docs/BODY_CULTIVATION_V2_SPEC.md` |
| Chủ Đạo / Đạo Lịch | Chưa Định Đạo / acquired history | Không | Có | Kiếm/Thể/Pháp soft active path + branches + lived history; see `docs/CULTIVATION_PATH_V2_SPEC.md` |\n| Weapon mastery (future, if designed) | none by current authority | — | future | not canonical; do not invent unless Weapon V2 explicitly approves it |
| Công pháp đã học | acquired | Không | Có | library + mastery; active loadout 1 Chủ Tu + 2 Phụ Tu; see `docs/TECHNIQUE_V2_SPEC.md` |
| Combat skills | acquired | Không | Có | mastery + family/evolution; mature loadout 1 Thường + 4 Active + 6 Combat Passive; see `docs/COMBAT_SKILLS_V2_SPEC.md` |
| Trang bị | acquired | Không | Có | loot/rèn/mua/equip/lock |
| Pháp bảo | acquired | Không | Có | tìm/nhận/truyền thừa; mastery riêng sau này |
| Inventory | runtime | Không | Có | loot/consume/trade |
| HP | runtime | Không | Có | combat/heal/rest |
| Thể Lực Viễn Chinh | daily runtime budget | Không | reset daily / map-consumed | ONLY external-map expedition duration; never ordinary sect production; base 100/day |
| Injury | runtime future | Không | Có | combat/medical; khác HP |
| Mood | runtime future | Không | Có | sự kiện/quan hệ/life |
| Loyalty | runtime future | Không | Có | bổng lộc, trọng thương, thưởng phạt, quan hệ |
| Relationships | runtime | Không | Có | interaction/events/memory |
| Memories | runtime | Không | Có, lịch sử chỉ append/decay theo luật | sự kiện sống |
| Sect rank | organization | Không | Có | bổ nhiệm/thăng giáng |
| Work group | organization | Không | Có | player/AI assignment |
| Combat team/role | organization | Không | Có | player/AI assignment |
| Direct Sect Master order | runtime | Không | Có | player intervention |
| Wallet/contribution | runtime | Không | Có | economy/work/reward/spending |
| Current action/location | runtime | Không | Có liên tục | AI/command/schedule |

---

# 3. Sáu thuộc tính nền và Phẩm chất Đệ tử

Sáu trục canonical:

- Tư Chất;
- Căn Cốt;
- Cơ Duyên;
- Thông Tuệ;
- Mị Lực;
- Tiềm Lực.

## 3.1. Luật chung P3.7C1

P3.7 dùng **điểm lục duy mở, không hard cap**.

Khi sinh:
- roll Tổng Lục Duy Bẩm Sinh;
- chia tổng đó vào sáu trục;
- một stat ordinary nằm khoảng `floor(total/12)` đến `floor(total/2)`, tức khoảng 0,5x–3x trung bình sáu stat;
- Mệnh Cách/content hiếm về sau được phép phá envelope này.

Sau khi sinh:
- sáu stat tăng độc lập;
- không còn giới hạn phân bố;
- current value có thể lên hàng nghìn/hàng chục nghìn;
- birth snapshot được lưu vĩnh viễn để giữ lịch sử nhân vật;
- tăng hậu thiên không được rewrite birth snapshot.

Legacy P0–P2 factories vẫn có thể dùng normalized values để bảo toàn regression; không tạo một block lục duy song song.

## 3.2. Vai trò

- **Tư Chất** -> tốc độ Tu Vi nền; balance khởi đầu +0,25%/điểm.
- **Căn Cốt** -> tốc độ Luyện Thể; balance khởi đầu +0,20%/điểm.
- **Cơ Duyên** -> `RNG 0..9999 + Cơ Duyên - difficulty`; tier 6000/8500/9500/9900.
- **Thông Tuệ** -> EXP học/nghề/mastery; balance khởi đầu +0,15%/điểm.
- **Mị Lực** -> social power; Dẫn Tiên có recruitment curve/cap riêng.
- **Tiềm Lực** -> chất lượng stat growth từ Realm + Luyện Thể; balance khởi đầu +0,05%/điểm khi authority đó được triển khai.

Fixed-value consumable rewards remain fixed:
- đan +10.000 Tu Vi -> đúng +10.000;
- sách +X mastery/XP -> đúng +X;
- lục duy không tự nhân con số cố định đó trừ khi item/content nói rõ.

Các bonus phần trăm cùng tác động lên một progression channel dùng **cộng bonus trên base**, không nhân dây chuyền:
`final = base × (1 + bonus_A + bonus_B + ...)`.
Ví dụ Tư Chất, Linh Căn, trait, Công pháp cùng tăng tốc Tu Vi thì các phần bonus được cộng vào một channel trước khi áp lên base. Quy tắc này tránh nổ số khi đệ tử được nuôi rất lâu.

Các hệ số trên là balance constants có thể benchmark; vai trò và open-point architecture là canonical.

## 3.3. Phẩm chất Đệ tử

Phẩm chất hiện tại:

`Phàm Thường -> Xuất Chúng -> Thiên Kiêu -> Tuyệt Luân -> Nghịch Thiên`

Working total thresholds:
- <360;
- 360–599;
- 600–999;
- 1.000–1.799;
- >=1.800.

Phẩm chất:
- được SUY RA từ tổng current permanent six foundations;
- có thể đề thăng khi lục duy tăng;
- không cộng trực tiếp trang bị/cảnh giới/nghề/chức vụ;
- không thay thế Linh Căn/Huyết Mạch/Thể Chất/Thiên Mệnh.

Nghịch Thiên vẫn có long tail về Tổng Lục Duy; hai người cùng Nghịch Thiên có thể chênh tổng cực lớn.

Chi tiết Dẫn Tiên/quality distribution:
`docs/P3_7C1_FOUNDATION_DAN_TIEN_SPEC.md`

---

# 4. Linh Căn V2 — full authority locked

Detailed authority:
`docs/SPIRITUAL_ROOT_V2_SPEC.md`

Canonical Linh Căn V2 rules now locked:
- five base elements Kim/Mộc/Thủy/Hỏa/Thổ;
- ordinary birth root count 1–5 at 7% / 18% / 30% / 28% / 17%;
- root count/element identity is independent from Disciple Quality;
- each owned root has its own current purity 1–100 plus immutable birth purity;
- ordinary refinement is deterministic +1 on one existing root;
- no ordinary refinement failure and no diminishing-gain curve;
- every root can reach 100;
- missing roots can eventually be created through expensive major transformation;
- root buffs affect matching cultivation, matching mastery, matching skill effect and matching resistance;
- each base root also gives a permanent combat passive;
- every root at exactly 100 contributes to the perfected-root count;
- 1/2/3/4/5 perfected roots increase Spiritual Root Resonance, with five perfected roots intentionally extremely strong;
- elemental counter relationship is combat-core data;
- concrete Burn/Freeze/Guard/Weaken/etc. mechanics remain owned by skill definitions.

Canonical V2 data is per-element root values. The old one-global-purity and legacy root-quality fields become migration/compatibility data after implementation.

Mutation/Dị Linh Căn V2 is now locked in the same authority. V1 uses Lôi/Phong/Băng/Dương/U Minh, rare congenital identity plus deterministic post-birth acquisition/progression, and explicit combat-mechanic dependencies. No Spiritual Root V2 runtime is implemented yet.

---

# 5. Huyết Mạch — nhiều roll, nhưng vẫn thuộc một con người

Huyết Mạch không phải một character banner riêng.

Khi sinh character:

1. roll **có Huyết Mạch đặc biệt hay không**;
2. nếu có, roll **loại**;
3. roll **độ thuần ban đầu**;
4. roll/derive **đã được phát hiện hay còn ẩn**;
5. trạng thái **thức tỉnh** thường bắt đầu false.

Recruitment source thay phân bố nhưng không thay schema.

Sau sinh:

- reveal không reroll;
- awaken kích hoạt full mechanic;
- refinement tăng độ thuần;
- vật phẩm Huyết Tinh/Truyền Thừa có thể BAN Huyết Mạch cho người chưa có;
- cùng huyết mạch có thể tăng purity/awakening progress;
- huyết mạch khác không được silent overwrite; cần Hoán Huyết/Dung Huyết mechanic lớn.

---

# 6. Thể Chất V2 — one active Core Physique

Canonical authority:
`docs/PHYSIQUE_V2_SPEC.md`

Locked:
- no V2 Phàm/Linh/Huyền/Thánh/Thần physique grade;
- no Physique purity;
- no `temper_level 0..5`;
- ordinary congenital baseline = 97.00% none / 2.70% revealed special / 0.30% latent special;
- one active Core Physique at a time;
- 15 base identities with weighted special pool;
- latent identity exists at birth and reveal never rerolls;
- no lore-only enabled Physique;
- Cải Thể / Tái Tạo / Tiến Hóa / Dung Thể are deterministic authored transformations;
- predecessor/fusion ingredients stop being active effect sources after replacement;
- body history/provenance is preserved but does not itself grant passive stats.

Kiếm Cốt identity is reserved but its effect is intentionally BLOCKED until Weapon/Skill V2 defines real sword attribution.
It must not be enabled effectless.

Luyện Thể remains the universal body-progression ladder.
Thể Chất is a special body structure/mechanic, not a second body-level progression.

---

# 7. Đặc Chất

Đặc Chất tách khỏi personality, nghề, huyết mạch và thể chất.

Có:

- visible positive;
- visible negative;
- latent;
- acquired/event traits về sau.

Latent trait được roll từ lúc sinh và chỉ reveal theo lịch sử sống; trước reveal không được tác động gameplay.

Acquired trait là ngoại lệ hợp lệ: ví dụ thương tích lớn, đột phá đặc biệt, thành tựu nghề có thể thêm trait mới nếu mechanic rõ ràng. Đây là **thêm do sự kiện**, không phải reroll trait latent cũ.

---

# 8. Mệnh Cách V2

Canonical authority:
`docs/DESTINY_V2_SPEC.md`

Locked:
- old generic Thiên Mệnh terminology is merged into one Mệnh Cách system;
- ordinary congenital total = **0.50%**: 0.45% latent + 0.05% already revealed;
- ordinary birth has at most one congenital Mệnh Cách;
- multiple compatible Mệnh Cách may coexist after birth;
- no Chủ-Mệnh slot and no lifetime hard cap;
- no universal Khai/Hóa/Chứng ladder;
- each Mệnh must be high-impact and build-defining, not merely a stronger Trait;
- hậu thiên acquisition uses explicit feat/event prerequisites + Mệnh Nguyên;
- significant-history retroactivity preserves favorite-disciple investment;
- Mệnh Cục is derived from explicit combinations;
- Mệnh Cách does not directly determine Disciple Quality.

**Update 2026-10-09:** Mệnh Cách V2 **congenital identity selection and persistence** are implemented behind default-off V2 birth flag using user-approved `birth_weight` content; its actual Fate effects, hidden reveal/feat logic, Mệnh Cục and post-birth acquisition are **NOT yet implemented**.

---

# 9. Cái gì RANDOM, và random như thế nào

## Random một lần khi sinh

Random bằng deterministic seeded stream:

- tên;
- giới tính;
- xuất thân;
- six foundation;
- personality/biases;
- root elements/count/purity;
- profession talents;
- traits visible/latent;
- bloodline presence/type/purity/detected state;
- physique presence/type/reveal state;
- latent Destiny;
- age.

**Production V2 exception:** starting Tu Vi/Luyện Thể is not random: Phàm Nhân tầng 1 / Phàm Thân tầng 1, both 0 EXP. Legacy/dev-save migration may preserve older coordinates explicitly.

Những giá trị ẩn vẫn được sinh **ngay lúc tạo character**.

## Không random lại sau load

Không dùng `field rỗng => reroll`.

Mọi subsystem phải có initialized marker hoặc canonical default để phân biệt:

- chưa tạo;
- đã tạo và kết quả hợp lệ là `none/empty`.

## Recruitment source chỉ bias distribution

- **Tuyển thường**: broad/common distribution;
- **Chiêu Hiền**: tốt hơn về một số guarantee/distribution nhưng vẫn tạo whole person;
- **Nhân Duyên**: bias unusual/rare combinations, fortune và identity kỳ lạ.

Nguồn tuyển không tạo schema khác nhau.

Exact % là balance data và có thể chỉnh bằng test distribution; nguyên tắc không đổi.

---

# 10. Hai gacha tách biệt

## A. Gacha Đệ tử / Chiêu Hiền

Roll **whole person** theo schema ở trên.

Không roll riêng `Thánh Thể character` hay `Chân Long character`.

Ví dụ kết quả là:

`Trần Mặc | Thiên Kiêu | Hỏa-Kim root 78% | Bạch Hổ Huyết 31% | Hàn Âm Thể | trait ...`

## B. Gacha Kỳ Vật / Truyền Thừa

Roll **vật phẩm cải tạo**, không roll người.

Nhóm item:

- Huyết Tinh / Chân Huyết / Bản Nguyên -> ban/nâng Huyết Mạch;
- Đạo Thai / Linh Thai / Cốt Nguyên -> ban/nâng/cải Thể Chất;
- Linh Căn vật phẩm -> refinement/mutation/cải căn nếu item cho phép;
- Thiên tài địa bảo -> permanent foundation hoặc thọ mệnh nếu mechanic rõ;
- truyền thừa/công pháp/pháp bảo hiếm.

Item gacha không được silently reroll innate identity. Nó tạo một **biến đổi có chủ đích** và phải được ghi lịch sử.

---

# 11. Cái gì FIXED, cái gì UPDATE — quy tắc ngắn

### Fixed identity

ID, source, origin history, seed, race/sex gốc, latent rolls đã sinh, event history.

### Mostly innate but improvable rarely

Six foundation, root composition, bloodline identity, congenital/current Core Physique identity and provenance, Destiny.

### Normal progression

Realm, cultivation, body training, path XP, techniques/mastery, combat skills, profession XP, equipment mastery, contribution, money, relationships.

### Living state

HP, stamina, injury, mood, loyalty, location, action, schedule, command, inventory.

### Derived, không roll trực tiếp

Disciple quality, root quality tier, combat power, many UI ratings/suitability scores.

---

# 12. Quy tắc không được phá

1. Một nhân vật = nhiều trục độc lập, không một rarity quyết định hết.
2. Same seed/source/index = same person.
3. Hidden identity sinh trước reveal.
4. Reveal không reroll.
5. `none`/empty có thể là kết quả hợp lệ, không phải lỗi.
6. Combat power là derived, không phải identity roll đầu tiên.
7. Phẩm chất Đệ tử khác Linh Căn, Core Physique, Huyết Mạch và quality trang bị.
8. Huyết Mạch và Thể Chất được phép cùng cộng Công/Thủ/Tu/etc.
9. Ordinary training không được tự biến innate rare identity thành thứ khác; mutation/transformation cần mechanic/resource/event rõ. Physique uses authored Cải/Tái Tạo/Tiến Hóa/Dung Thể.
10. Item gacha thay đổi character bằng action explicit, không ghi đè lặng lẽ.
11. Profession, sect rank, work group và combat role là bốn khái niệm khác nhau.
12. Không permanent fixed class. V2 uses one active soft Chủ Đạo (Kiếm/Thể/Pháp) plus branch and Đạo Lịch; switching preserves knowledge/mastery/history. Weapon mastery is still not canonical and must not be invented unless Weapon V2 explicitly approves it.
13. Mỗi layer phải có gameplay consequence thật khi active.
14. Exact probabilities là balance data có test phân bố; không dùng lore thay cho xác suất.
15. Trước khi triển khai thêm subsystem nhân vật, cập nhật master schema nếu design thay đổi.

---

## D03 — DISCIPLE GROWTH — OWNER LOCKED 2026-12-03

TOTAL GAMEPLAY DEPTH DESIGN / G05–G07 / PR72 / ONE GAME / WEB ONLY. Owner decisions supersede conflicting earlier design wording; no gameplay code authorized in this turn.

| ID | Owner decision |
|---|---|
| 31B | Tính lại theo cả bảy thuộc tính nền. |
| 32B | Tăng 0,10 điểm phần trăm mỗi điểm Tâm Tính, tối đa 50 điểm phần trăm. |
| 33B | Tăng 0,05% mỗi điểm, tối đa 25%. |
| 34A | Tông chủ thao tác từng lần đột phá Tu Vi. |
| 35C | Có điều kiện, tài nguyên và cơ chế thử thách riêng của Luyện Thể. |
| 36B | Tông chủ trực tiếp cấp phát toàn bộ tài nguyên cải tạo thuộc tính. |
| 37C | Cho phép định hướng chiến đấu, sản xuất, tu luyện, quản lý và phát triển đa năng. |
| 38C | Được thay đổi, giữ năng lực đã học nhưng cần thời gian và tài nguyên cho hướng mới. |
| 39C | Kết hợp tự học, công trình đào tạo và truyền dạy từ đệ tử đủ năng lực. |
| 40C | Đánh giá riêng tiềm năng chiến đấu, nghề nghiệp, tu luyện và khả năng phát triển; có giải thích nguồn. |
| 41C | Cho phép đặt mục tiêu, thứ tự ưu tiên và ngân sách theo từng đệ tử hoặc nhóm. |
| 42C | Thọ nguyên có ý nghĩa, tăng theo cảnh giới và có nhiều đường gia tăng; không ép mất đệ tử đã đầu tư khi còn phương án cứu. |
| 43C | Cảnh báo sớm, có cơ hội kéo dài thọ nguyên, chuyển sinh hoặc bảo toàn một phần truyền thừa theo điều kiện. |
| 44C | Lưu thành tựu, đột phá, sư đồ, cải tạo, cơ duyên và biến cố quan trọng; có provenance chống nhận thưởng trùng. |
| 45C | Giá trị đến từ kinh nghiệm, kỹ năng, nghề, quan hệ và thành tựu thực tế; không buff tuổi đời vô điều kiện. |

Reconciliation:
- Seven permanent foundation values including mind_nature are the inputs for derived Disciple Quality; earlier six-only statements are superseded. Preserve immutable birth snapshots, IDs, no-reroll identity, open-point growth and rare-birth value. Revised quality thresholds/distribution and migration of old saves remain OPEN; do not silently apply six-axis thresholds to seven-axis totals.
- D03 32B/33B explicitly approve D1 R2 numerical slopes, not implementation. See docs/design/D1_MIND_NATURE_V2_EFFECT_CONTRACT_20261118.md. Mood under D02 is separate from mind_nature.
- D02 autonomous preparation and purchases remain valid, but no autonomous Tu Vi breakthrough or expenditure/allocation of permanent foundation-transformation resources. Each Tu Vi attempt requires explicit owner action; readiness notifications/AI preparation do not count as authorization. Existing failure, pill and eligibility rules remain unless separately changed.
- Luyen The remains separate 30x10 track. Exact major-realm gate recipes, trials, risk, timing and authority require design; do not copy Tu Vi probability or add expedition stamina costs to ordinary work.
- Training preferences and mentoring use one main job and actual arrival/time (D01); they are not new power stats, extra free learning XP or automatic skill grants. Preserve existing learning and profession authority; mentor eligibility, slots and costs remain open for D06/D10.
- Lifetime/age design direction is locked by 42C/43C; exact lifespan curves, warning windows, rescue and reincarnation/inheritance rules remain open. No forced loss, free resurrection, invented inheritance or new rebirth runtime authorized here. Major life-history receipts must be stable and non-repeatable.
- Preserve existing V2 Root/Bloodline/Physique/Trait/Destiny contracts, natural XP, item ownership, one clock, one Warehouse, ONE GAME and save compatibility. Next D04 Sect & Organization, then D05 Map/Logistics.

