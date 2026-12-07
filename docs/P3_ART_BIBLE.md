# P3 — ART BIBLE / VISUAL STYLE GUIDE


> **MAP01 current authority (2026-12-04):** [MASTER DESIGN LOCK](P3_ASSET_MAP_ENVIRONMENT.md#map01--master-design-lock-2026-12-04). For MAP01, this supersedes conflicting historic fixed-layout and mandatory old-art preservation rules. Other domains unchanged.


Date: 2026-10-03
Status: CANONICAL CROSS-CUTTING VISUAL GUIDE
Locked since: 2026-10-03

## 0. Vai trò

Đây là **quick-reference visual guide** cho toàn bộ presentation P3. Nó không thay MD riêng của từng hạng mục; nó chỉ khóa những quy tắc phải giống nhau giữa công trình, map, nhân vật, UI và VFX.

Thứ tự đọc:

`P3_PRESENTATION_MASTER.md -> P3_ART_BIBLE.md -> MD hạng mục -> asset/reference đã duyệt`.

---

# 1. Visual pillars

| Pillar | Nghĩa | Loại trừ |
|---|---|---|
| **Tông môn đang sống** | Người chơi nhìn thấy nơi chốn đang vận hành, NPC di chuyển/làm việc, building có chức năng rõ | map chỉ để ngắm; đại cung điện trống người |
| **Tiên hiệp vẽ tay, cổ nhưng dễ đọc** | 2D hand-painted, thủy mặc/pastel, vật liệu gỗ-đá-ngói-giấy | glossy fantasy, photoreal, UI sci-fi/SaaS |
| **Mobile readability trước micro-detail** | silhouette, hierarchy, icon, text và hit target đọc nhanh ở 1280×720 | hoa văn nhỏ dày đặc, clutter, label mọi nơi |
| **Một thế giới, một camera, một family** | building/map/actor/UI phải có cùng scale logic, palette, perspective và độ chi tiết | mỗi asset đẹp riêng nhưng ghép vào nhìn như game khác |

---

# 2. Palette theo chức năng

Chưa khóa mã màu hex cho tới khi approved source art được ingest và sample trực tiếp. Hiện khóa theo **vai trò màu**:

| Context | Palette | Rule |
|---|---|---|
| Nền/map | xanh xám, jade muted, đá xám, đất ngà | nhạt hơn interactive object |
| Kiến trúc | mái xanh xám/ngói tối, gỗ nâu đỏ | cùng material family giữa mọi building |
| Selected/high value | vàng đồng | accent, không phủ toàn object |
| Panel | giấy ngà + mực nâu/xám xanh | deep overlay vẫn sáng, dễ đọc |
| Primary action | son/cam ấm | chỉ action chính |
| Success/heal | xanh lục trầm | không neon |
| Mystic/rare | tím/xanh lam sâu | dùng ít, không rainbow rarity |
| Danger | đỏ | chỉ danger/urgent thật |

**Palette không chỉ là swatch:** mỗi màu phải có vai trò và không được dùng tùy hứng.

---

# 3. Camera / perspective / scale

Main map:

- mobile landscape `1280×720`;
- isometric/top-down nhẹ;
- một family camera cho mọi building;
- cùng hướng shadow;
- cùng logic tỷ lệ cửa, mái, bậc thang, actor;
- map zoom canonical `0.75–1.80`, default `1.00`.

Map actor:

- perceived body target khoảng `60–75 px` ở zoom `1.00`;
- mature chibi, đầu lớn vừa phải, không loli;
- silhouette phải còn đọc ở `0.75x`.

---

# 4. Shape / silhouette rules

## Building

- identity đọc được từ silhouette trước khi đọc label;
- Đại Điện, Kho, Dược Phòng, Luyện Khí, Đệ Tử Xá không được là cùng một nhà đổi biển;
- roof mass, entrance, platform, props chức năng là cue chính;
- building quan trọng lớn hơn nhưng không phá scale thế giới.

## Character

- đầu lớn vừa phải;
- thân compact nhưng trưởng thành;
- tay/chân phải đọc được khi chuyển động;
- hair/outfit không được nhập thành một khối tối hoàn toàn ở zoom xa;
- accessory lớn phải giữ silhouette, accessory nhỏ không được làm noise.

## UI

- panel silhouette đơn giản;
- selected state rõ bằng border/accent/plate, không bằng full-screen glow;
- icon đọc ở kích thước nhỏ trước khi nhìn chi tiết nội bộ.

---

# 5. Detail budget

Thứ tự ưu tiên khi giảm chi tiết:

1. giữ silhouette;
2. giữ material/color block;
3. giữ motif chức năng;
4. giữ một vài accent lớn;
5. bỏ micro-pattern, charm, line cực nhỏ.

Nếu chi tiết không đọc được ở kích thước gameplay, mặc định **không sản xuất** cho runtime asset.

---

# 6. Visual hierarchy main screen

Mắt người chơi nên đọc theo thứ tự:

1. map / current target;
2. actionable world cue;
3. top resource/status;
4. task rail;
5. navigation;
6. secondary decoration.

Không để:

- sidebar lớn thường trực;
- 10 resource chips;
- nameplate trên mọi building;
- red dot khắp màn;
- VFX phủ mất NPC/building.

---

# 7. Environment density

Map đầu game phải:

- compact;
- có đường đi rõ;
- có cây/đá/nước tạo không khí;
- có khoảng âm để actor đọc được;
- không quá sạch/đối xứng như palace showcase;
- không quá dày foliage/props tới mức target khó bấm.

World life quan trọng hơn cảnh nền phô trương.

---

# 8. UI material language

UI family:

- parchment;
- ink line;
- wood/jade frame;
- bronze/gold selection;
- cinnabar primary action.

Không dùng:

- glassmorphism;
- neon;
- gradient digital nặng;
- panel đen glossy fantasy;
- white-card enterprise dashboard.

---

# 9. VFX language

VFX là **feedback**, không phải wallpaper.

- cultivation: khí/linh quang nhẹ;
- forge: fire/spark cục bộ;
- medicine: herb/green-blue cue tiết chế;
- selected: ring/outline/pulse ngắn;
- success: flash ngắn;
- warning: icon/badge trước, screen effect sau.

Không giữ VFX mạnh liên tục trên nhiều object cùng lúc.

---

# 10. Reference priority

Khi có xung đột:

1. approved source asset cùng hạng mục;
2. MD hạng mục;
3. Art Bible này;
4. mockup mood reference;
5. external game reference chỉ cho structure/hierarchy.

Mockup đẹp hơn **không tự động thắng** asset đã duyệt.

---

# 11. Review checklist cho mỗi asset/mockup

Trước khi trình user:

- đúng approved family chưa?
- đúng camera/scale chưa?
- silhouette đọc ở gameplay size chưa?
- palette có đúng vai trò không?
- chi tiết có quá dày không?
- asset có làm map/UI lệch sang game khác không?
- có dùng lại source đã duyệt thay vì reinvent không?
- nếu là mockup: map có còn là focal point không?

Nếu một câu trả lời là `không`, chưa nên generate/finalize tiếp.

## Owner lock — 2026-12-04: Huyền Mặc Tiên Hiệp

Owner-approved overall direction: Huyền Mặc Tiên Hiệp (Dark Fantasy Xianxia 2D). This reconciles, not replaces, the approved art families. World/architecture/environment: colored hand-painted ink-wash, readable low-contrast ground, coherent isometric perspective and lighting. Characters: preserve the 24 original AS-CHAR sets, frames, sockets and scales; no redesign or pixel conversion. Monsters: existing Guofeng Shuimo direction. Combat VFX: preserve approved assets; Spirit Pixel for new authorized candidates only, existing gates/HOLD unchanged. UI/equipment: retain their separately approved Huyền Kim design systems, no recolor/redesign mandate. R1–R4 experimental ink-wash character conversions are rejected and must not enter runtime. Darkness is a regional mood, not a blanket black/purple tint. Preserve all approved art and source bytes; reuse existing art before authoring verified missing/failed assets; a candidate or technical pass is not owner visual approval.

Current delivery: Web only at 1280×720, ONE GAME; no rig, no paid services, no Codex Cloud, no main merge. World art work does not authorize changes to UI/UX, characters, combat VFX, gameplay, map IDs/topology, save, economy or unlocks. See the current [world art audit and gap queue](P3_ASSET_MAP_ENVIRONMENT.md#owner-world-art-completion--2026-12-04) before commissioning art. Existing exact asset approval takes priority over a general mood direction.

### Owner exception — MAP01 freeform rebuild (2026-12-04)
The owner explicitly authorizes rebuilding sect map/architecture art from scratch if the existing combined result is poor. For MAP01 only, quality and freeform modular consistency supersede mandatory preservation of old approved visual families; retain old source bytes and existing live routes until replacement acceptance. Nine districts are optional categories, not mandatory placement zones. Follow [LS01 freeform correction](P3_ASSET_MAP_ENVIRONMENT.md#ls01-owner-correction--2026-12-04-freeform-sect-rebuild). All other art locks (24 AS-CHAR, combat VFX, monster direction, PvE, UI/equipment) and gameplay/Save ownership remain unchanged. No destructive deletion, forced save relocation or new mechanics authorized.

## Owner C — Imperial Character Art Redesign (2026-12-07)

Owner authorizes static character design candidates for all 24 AS-CHAR; historical no-redesign lock superseded ONLY for candidate design. [Scoped design and actual original-image review](art/IMPERIAL_CHARACTER_ART_REDESIGN.md). Preserve source/live sets and IDs; no animation, rig, mass rendering, gameplay, Save, VFX or runtime activation without separate gate. Candidate criteria and illustrations require owner visual review.

## Owner A — IMPERIAL ARMED CHARACTER MASTER (2026-12-07)

**Full-body Armed Sprite is the candidate authoring standard.** Supersedes the separate-held-prop authoring requirement for new basic combat character candidates only. Existing AS48–71 runtime/source, socket manifests and equipment art remain untouched. A fixed representative class weapon is illustrated in the hand as part of the complete body pose, including correct finger overlap, perspective, hand grip and occlusion. No forced live gear appearance sync: equipment stats, inventory, icons and actual weapon data remain independent and unchanged. Alternative equipment skins may be considered later only under a separate owner gate. VFX, skill energy, projectiles, trails, impacts, summons and ground shadows stay independent. No rig and no automatic socket overlay on these future baked candidates.

Static pilot only: AS48 Kiếm Tu nam and AS49 Kiếm Tu nữ, four separate views each front/right/back/left in the same neutral armed stance, consistent projection and anatomy. Keep AS48 silver hair/high ponytail, violet eyes, midnight-blue robe, jade/turquoise trim, antique gold; AS49 silver hair/bun, crimson eyes, black-silver-wine-red robe, original floral hair ornament. Refine head/body toward proposed 2.9–3.2 anatomical head-lengths; do not blindly resize hair or sword bounds. Both have same proposed anatomical height, not same overall alpha bounds. Draw a proportionate straight double-edged jian, right-hand grip in each view, inspired by existing approved-liked jian silhouette; male navy/turquoise, female wine-red/silver accents. No extra swords, baked light, labels across figures, cropped sword, missing limbs, or mirror shortcut. A two-row four-column concept review sheet is NOT eight registered game masters; independent crops/registration and actual scale/alpha/landmark QA remain required after visual approval. Original front source blobs AS48 81aa6713b1769d2d794b7ea11dd6eb59c482b5ba; AS49 bf36e05363b75acc214bcb9d65eac1f8110017dd; source jian 134101c95d4cd9a4b8261400d9f64889ed2d7942. These exact PNGs were fetched and visually inspected.

### Compact animation direction — DESIGN ONLY
| Existing clip key | Target authored cels |
|---|---:|
| idle | 4 |
| walk (walk/run art cadence to review later) | 6 |
| attack | 6 |
| cast | 6 |
| hit | 2 |
| downed | 4 |
| Total per direction | 28 |

112 cels/actor, 2688 for 24 actors × four directions as planning target, not production quota or current completion count. Prefer readable anticipation, contact, recovery and unequal frame durations over artificial intermediate cels; existing runtime timing/60 FPS rendering and actual combat receipts are unchanged. No animation production in this packet. No new Studio, no runtime, gameplay, Save, VFX, CI cancellation, new branch or merge. Owner visual gate precedes independently registered RGBA masters and any separate animation pilot. No generated-image archive hash or production acceptance asserted by this document.

> **Owner rejection 2026-12-07:** the AS48/49 generated contact sheet is rejected; no style master. See [reopened character art gate](art/IMPERIAL_CHARACTER_ART_REDESIGN.md#owner-rejection--2026-12-07-1418-ict). Do not progress to animation; offline rigid-weapon baking remains a proposal, not production evidence.

> **Current character owner B (2026-12-07):** Chibi cao cấp hắc ám, Front pair AS48/49 only. [Actual concept receipt and open visual gate](art/IMPERIAL_CHARACTER_ART_REDESIGN.md#owner-b--dark-premium-chibi-front-pair-2026-12-07). No accepted master, no rigid-weapon bake yet, no animation/runtime activation.
