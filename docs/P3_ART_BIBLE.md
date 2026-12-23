# P3 — ART BIBLE / VISUAL STYLE GUIDE

> **Character: latest owner art reset (2026-12-23):** [Legacy 2D disciple retirement and production pause](#character-art-reset-owner-2026-12-23). Earlier AS48/chibi art approvals are historical references, not current production direction. Runtime assets are retained pending safe migration; other art domains unchanged.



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

## Final Character Master Pipeline — owner A+C+B (2026-12-07)
<a id="final-character-master-pipeline-owner-acb-2026-12-07"></a>
**LOCK — ART DIRECTION ONLY.** Owner explicitly selects Chibi cao cấp hắc ám tinh nghịch (Premium Mischievous Dark Chibi): extremely large head and eyes, wide mouth, grumpy/bratty/mischievous face, compact body and short legs; vivid high-contrast jewel colors, dark fantasy in character attitude, NOT gloomy lighting. Preserve AS48–71 identity, schools, hair/eye/costume signatures, exact original source and live bindings. No automatic female downsizing. The previous 2.9–3.2-head semi-chibi target, gloomy realism, global character pixel conversion, binary-alpha pixel requirement, forced nearest sampling, older per-clip frame counts and socket-overlay mandate are LEGACY for new character candidates; historical artifacts/evidence remain intact. No new game, Studio, rig, replacement, gameplay/Save/runtime change, CI cancellation or merge. Architectural Blender renders stay 2D. Separate VFX authoring contract remains unchanged and runtime VFX HOLD (including existing Spirit Pixel VFX); this is not permission to convert or delete VFX.

**One pipeline; reuse existing Studio R4 + V3 review extension.**
1. Identity and style gate: exact original source PNG and hash, owner style board/brief; draw one AS48 Front source at high resolution. Use oversized face as deliberate drawing, not nonuniform warp. Reject distorted hands, identity loss, clipping, unapproved lighting/expressions; no VFX, labels, background or ground glow baked into character. Owner visual approval is required; design LOCK is not image approval.
2. Rigid weapon gate BEFORE directional production: preserve existing class weapon identity; use existing licensed/approved source or new rigid geometry with fixed longitudinal axis. Draw body and fingers in a correct gripping pose. Compose rigid weapon blade/guard/handle with correct hand occlusion offline, no AI bending blade or variable scale; bake a single RGBA pose. Foreshortening can shorten projection but must not bend the axis. For AS48 V2, new SVG blade/guard on the original generated grip is a static proof, not whole-weapon 3D validation. Equipment attributes/icons/ownership remain independent; no new runtime sockets or equipment behavior.
3. Static master gate: approve AS48 Front before AS49 Front; then approve pair and one registered neutral scale/root, with separate anatomy, hair, weapons and shadows in measurements. Uniform scale/translation only. Author front/right/back/left from approved reference; no blind mirroring of asymmetrical features. Review clean alpha (antialiased edges allowed), physical grip, ground pivot, light/dark background and 72/96/192px review strips. Candidate high-res canvas can be larger; runtime scale remains unchanged until separate approved integration. Do not infer native acceptance from preview sizes.
4. Animation gate — separate authorization: one action, one direction first. Targets per direction: idle 4, walk 6, attack 6, cast 6, hit 2, downed 4 = 28 authored cels; 112/actor, 2,688 across 24 actors × four directions, planning maximum/target not quota. Use authored anticipation/contact/recovery, variable hold durations, real foot contact; no repeated synthetic poses or per-frame bbox normalization. 60 FPS render independent of sprite cel rate. Reuse existing Studio import/overlay/registration/atlas/manifest checks; no new Studio. Lock image identity and the rigid weapon before baking each approved frame; keep VFX independent.
5. Native visual/runtime gate — separately authorized only after static and motion owner gates: exact PNG/atlas/manifest, current Godot 4.7.2 scene and Web actual captures, scale/pivot and visual readability in MAP01/PvE, receipt-driven combat and untouched Save/gameplay. Keep EXP/Core/Boss/+25 LOCK, ECONOMY FREEZE, VFX HOLD. Only after one accepted pilot pair may remaining 22 IDs be commissioned in school pairs. No automatic bulk generation or inferred PASS.

**Historical scope (superseded by approved master below):** AS48 Idle refinement only; V2 visually rejected. See latest AT13 correction immediately below. No accepted master. No AS49/four views/animation/runtime without separate approval.

### AT13 Idle visual correction — 2026-12-07
<a id="at13-idle-visual-correction-2026-12-07"></a>
**Owner rejects AS48 Front V2 appearance** (constant shouting/grumpy expression and garish costume); preserve it as rejected evidence, not a master. Latest owner clarification governs the existing master pipeline, not a competing art direction. Use actual AT13 occupation sprite art as the benchmark for painted detail, soft material rendering, restrained gold, calm natural expression, silhouette and world readability. Keep large head/eyes and mischievous personality, but a wide-mouth anatomy does not require an open mouth in Idle. Idle = composed face, relaxed closed mouth or subtle asymmetric smirk, natural stance and resting weapon; shouting/strong grimaces are reserved for appropriately authorized action frames. Use deep navy/charcoal fabric and limited teal/jade accents with readable contrast, not gold saturation or indiscriminate glow; dark-fantasy character identity remains, no pixel conversion. Match actual game presentation at profile and map scales; do not optimize only enlarged posters. Use exact screenshot evidence and clearly labeled offline comparisons; never infer new runtime acceptance from compositing. The new AS48 Idle study is a source-only candidate; its scabbard is generated, not a rigid-baked weapon, and alpha fringe/pivot still require review. Owner visual approval OPEN. Preserve 24 originals, AT13 occupation assets, existing 28-cel planning target and all LOCK/HOLDs. No AS49, four-direction production, animation or activation without separate approval. [Evidence](art/IMPERIAL_CHARACTER_ART_REDESIGN.md#at13-idle-visual-correction-2026-12-07).

### AS48 owner-approved visual master — 2026-12-07
<a id="as48-owner-approved-visual-master-2026-12-07"></a>
**Owner visual approval:** exact generated AS48 Front Idle source, gen_id 427cb40b-7149-462c-9ee7-e40db8c6711e, SHA256 `528a63414a9560a738fc700c3a533c705481b5e73fd59151e0f292b004f7dfb7`. Preserve its AT13-inspired painterly identity, silver-lavender hair, violet eyes, quiet smirk, aged dark layered costume, subtle bronze/jade and natural downward sword stance. Do not redesign or regenerate the approved front art as a new style. This is owner acceptance of appearance only, NOT a registered sprite, weapon geometry, directional, animation, Studio or native/runtime PASS. [Exact source receipt and workflow findings](art/IMPERIAL_CHARACTER_ART_REDESIGN.md#as48-owner-approved-visual-master-2026-12-07).
Next permitted packet when owner selects it: recover exact approved PNG, diagnose/clean alpha fringe without changing visible art, verify hilt/blade geometry and hand occlusion, fix only proven Studio compatibility blockers (192px legacy importer, nearest sampling where resizing occurs, obsolete 168-frame ledger and die/downed key mapping), preserve old project and exports. Determine common anatomical scale and foot/root on candidate canvas against existing AS48 and AT13; inspect actual-size offline strips; never resize each pose independently. Then separately approve static AS48 right/back/left from the approved front and a registered AS49 Front/four directions; one-action one-direction motion pilot, then compact 28 cels per direction as quality target, not quota. Distinct authored cels, variable holds, no fake duplicates, VFX separate. Native/Web exact game acceptance only under separate authorization; preserve all 24 existing assets, canonical Save CI252, EXP/Core/Boss/+25 LOCK, ECONOMY FREEZE, VFX HOLD, no new Studio/rig/CI cancellation/main merge. This owner approval/review batch creates no new art, changes no tools or runtime, and does not authorize automatic next-stage production.

Owner-selected SOURCE & STUDIO RECOVERY performed; see [exact receipt](art/IMPERIAL_CHARACTER_ART_REDESIGN.md#as48-source-studio-recovery-2026-12-07). Original PNG byte-identical; 56 alpha=1 boundary pixels removed only in registered static derivative. Candidate-specific R4/V3/preflight source fixes preserve 192/168 legacy, support 1254/112 and exact reference SHA. Full Studio browser gate, independent rigid blade and common anatomical/ground registration OPEN; no animation or runtime acceptance. Preserve all LOCK/HOLDs.

### CHARACTER PRODUCTION FINAL STANDARD — owner A, 2026-12-07
<a id="character-production-final-standard-2026-12-07"></a>
**Canonical production method; technical acceptance remains HOLD.** Applies to the existing 24 AS-CHAR family, beginning with the exact owner-approved AS48 Front only. Preserve the approved identity and all originals/bindings. No new Studio, source regeneration, new pose, animation, gameplay, Save, runtime, CI cancellation or main merge. See [verification receipt](art/IMPERIAL_CHARACTER_ART_REDESIGN.md#as48-production-standard-verification-2026-12-07).

1. **Source of truth and anatomy:** retain byte-exact approved master PNG and separately version the registered RGBA derivative. AS48 source is 1254×1254; this is a property of the source, not a universal canvas or runtime mandate. Annotate anatomical crown (exclude hair/accessories), chin, eye line, shoulder, pelvis, knee, wrist/grip, both sole contacts and weapon axis; distinguish visible silhouette from anatomical height H. Calibrate the family scale from approved AS48/AT13 actual references with one uniform transform per character/master registration and consistent projection across directions and poses. Record measured landmarks and transform; use pose-dependent joint geometry, not per-frame bounding-box rescaling, stretching, mirrored anatomy shortcuts or forced male/female height equality. No fixed new head/body ratio or tolerance is accepted without calibrated evidence. The approved AS48's appearance must not be redrawn to fit a numerical target.
2. **Ground/root:** derive ground contact from soles, not hair, robe, sword tip or overall alpha bounds. Preserve ground root through pose changes; record contact feet, authored root, crop/padding offset and transform. AS48 static candidate [730,1202] is provisional (sole y1201/y1195), 103 source px right of canvas center 627. This is not the existing renderer pivot. Calibrate against actual old AS48 and AT13 at their existing ground planes; align the registered derivative to the consumer without changing existing runtime anchors. Keep ground shadow independent. Intentional aerial poses require explicit separation of ground root and body offset in a later motion gate.
3. **Rigid weapon:** preserve approved sword appearance; separately verify the blade, guard, hilt, grip, tip, fixed weapon geometry and hand/garment occlusion using the approved source and existing jian reference. Projection may foreshorten but must not bend, stretch or arbitrarily resize the rigid sword. Do not treat straight-looking front blade or proxy fit residual as independent geometry proof. Require measured reference registration and manual occlusion review before new poses. Respect existing front held-prop bindings; no double-baked sword, runtime socket substitution or new geometry activation under this packet.
4. **Master versus runtime atlas:** archive full-resolution approved source/registered derivative, source hashes, profile and editable project. Existing R4 source-canvas atlas export is offline review evidence, not automatic runtime output. Later atlas candidate contains only accepted distinct authored cels, transparent trim/padding and bleed-safe cells, explicit source-to-atlas uniform scale/offset, ground anchor, direction/action, per-cel duration, sampling and manifest/checksum. Preserve fractional alpha for painted art. Never normalize each pose to its own bbox. Choose runtime cell/page size only after checking actual consumer rects, camera zoom, ground/crowd presentation, texture limits, decoded memory and frame-time on the real game. 72/96/192 px strips are review samples, not approved runtime dimensions. 1254² ×112 ×4 bytes is about 672 MiB of raw RGBA cel pixels before packing overhead; this is illustrative arithmetic, not a measured Web/Godot memory budget. **Runtime resolution OPEN/HOLD.**
5. **One existing Studio:** AS48 profile 1254/112 and legacy 192/168 are separate, with exact source/reference hashes; preserve legacy archive and 48-frame payload. Normalize run→walk and die→downed, reject populated alias conflicts, preserve painted linear/high-quality sampling; V3 overlay is editor-only, missing directions must not borrow legacy art. Compact future planning target 4/6/6/6/2/4 per direction =28, 112 per actor (2688 across 24), not a production quota. Current AS48 animation ledger remains 0/112, static reference excluded. No artificial duplication or automatic production.
6. **Acceptance order:** exact complete existing R4+V3 secure-context Chromium UI import, export, atlas/CRC/roundtrip, reference/overlay and historical 48-frame playback; independent rigid sword and calibrated neutral anatomy/ground registration; separate owner direction approval; separate AS49 static approval; one-action/one-direction motion pilot; native/Web actual-game evidence. Isolated browser/source checks do not close full Studio acceptance. Preserve EXP/Core/Boss/+25 LOCK, ECONOMY FREEZE, canonical Save CI252 and VFX HOLD; no activation or bulk production before separate gates.

**Consumer evidence:** AS48 old Front source/body canvas 384², baseline y359, side/back 256² atlas cells normalized to authored canvas; existing PvE draw scale 0.155×crowd (0.74–1.0), camera initial 1.15 and range 0.25–1.65; AT13 worker cell 256, display 64, pivot (128,236); sect camera range 0.34–1.80. Directly substituting 1254 for 384 with unchanged AS48 draw scale changes the authored rect by ~3.27×. Preserve existing rect/ground/attachment semantics, not old source resolution as a mandatory new atlas choice. See exact code/manifest evidence in the receipt. No production code or asset modification in this review; no proven new code blocker beyond the already repaired candidate profile and environmental full-browser gate.

### AS48 Front technical registration — owner A, 2026-12-07
<a id="as48-front-technical-registration-2026-12-07"></a>
**Static Front technical baseline verified; cross-direction anatomy, rigid-object geometry, Studio integration and runtime acceptance remain HOLD.** This supplements the canonical production method above; it does not alter approved art, the exact source ZIP, project metadata, existing renderer or scope of owner approval.

- Preserve the exact 1254² RGBA master/registered derivative and current authored root [730,1202]. At alpha≥128, right sole (viewer left) last occupied row1201 has center x570; left sole row1195 center x894. Their equal-contact midpoint x732 is 2 source pixels from the current x730. Use half-open lower contact boundary y1202; do not move the existing root by 2px or infer that the raised sole is a rig fault. These are actual alpha support measurements, not a universal ground-plane tolerance. Direction and later motion keep an explicit authored root and separate body/airborne offset.
- Record visible landmarks and occlusion confidence rather than inventing a skeleton. AS48 Front manual chin y≈570, crown y≈230–275 (hidden under hair), H≈927–972 from root1202; H/head-length≈2.86–3.14, not an enforced ratio. The eyes, visible hand, guard, tip and sole landmarks are distinguished from inferred shoulders/pelvis/knees. Do not alter proportions or normalize each animation pose to its silhouette.
- Static Front offline registration to old AS48 authored coordinates: s=(359−190)/(1202−570)=169/632≈0.2674050633; x′=192+s(x−730), y′=359+s(y−1202). Chin positions are manual visual picks (new ±5px, old ±3px for sensitivity); s≈0.26060–0.27432 under those assumed picking intervals. This preserves the old Front chin-to-root display span 26.195 world px at crowd1, not an independently validated anatomical or gameplay scale for every family member. AT13 forging front span≈29.25 world px at its own existing .25 scale: ≈11.66% larger than old PvE at crowd1, distinct consumer context, not a mandate to stretch either actor. Root mapping is exact arithmetic; shared anatomy, projection, directional root consistency and game-scale visual QA remain open. Existing authored rectangle and socket meanings remain unchanged. No runtime atlas cell dimension selected.
- Preserve all fractional alpha. Under that offline transform the nonzero-alpha half-open bbox maps approximately [-2.671,37.847,323.028,366.487], while alpha≥128 maps [41.986,45.869,290.672,359]. Do not clip to 384²: low-alpha support extends beyond its left edge. Future padding/trim must accommodate full alpha and record crop offset; do not bake or promote a runtime asset here.
- Sword: actual Front blade alpha-run centerline over 231 rows y945–1175 gives perpendicular RMS .453px, max1.548px at alpha≥128; thresholds64/192 confirm a straight projected blade (max1.489/1.279px). Front grip visually wraps the hilt, with thumb/finger overlap and no obvious floating handle; static 2D inspection only. The approved bronze/purple baked sword is not identical to the old silver/blue jian asset. A new authored pose must use fixed approved-identity rigid geometry plus camera-consistent projection/occlusion evidence; cannot certify it from one raster or force the new sword onto the old geometry. Do not produce poses before geometry acceptance.
- Attachment seam: family manifest AS48 declares character_right; per-actor socket manifest declares character_left and old Front frame0 main_hand [268,221] on viewer right (hand_l [268,221], hand_r [165,259]). Current approved Front holds sword in character right (viewer left). Existing PvE renderer consumes attachment slot/grip and draws held props around body. Preserve both manifests/runtime; no auto-remapping or activation. Baked candidate must not receive a second sword; future separately authorized integration must reconcile handedness, grip/contact and duplicate-attachment prevention with real consumer evidence.

[Exact source, measurement protocol and consumer evidence](art/IMPERIAL_CHARACTER_ART_REDESIGN.md#as48-front-technical-registration-receipt-2026-12-07). Retain all LOCK, VFX HOLD, canonical Save CI252 and 0/112 animated frames. No redraw, AS49, new direction, animation, Studio replacement, runtime or CI change.

### AS48 SPRITE PRODUCTION STANDARD — owner A, 2026-12-08
<a id="as48-sprite-production-standard-2026-12-08"></a>

**Current canonical character authoring method: frame-by-frame sprite sheets, using the exact Nam Kiem Tu AS48 V3 Motion Polished pack as the production Master Reference.** This supersedes earlier 28-cel/112-frame *planning targets* for new authoring under this method, and any prior rig/mesh research or prerequisite to rig before authoring. It does not replace the original owner-approved Front image, its static registration evidence, the historical 112/168/48 profiles, existing 24 AS-CHAR/AT13 art or live bindings. The 144 V3 cels are source candidates (144/144 technically present, 0 production-approved in the existing ledger); method/reference approval is distinct from animation quality, native/Web acceptance and runtime activation. No new render, rig, Studio, runtime, gameplay, Save, CI, VFX or main merge in the standardization batch.

**Repeatable production recipe (reuse the existing implementation, do not invent another pipeline):**

1. **Brief and reference.** Assign the canonical actor ID, school, identity, weapon/handedness and visual reference; archive selected reference, actual generation prompt/provenance and raw source hashes. Match AS48 V3's painterly Dark Fantasy Xianxia Chibi silhouette/proportions, projection, visual density and costume motion; preserve individual character identity. No recolor-only substitution, rigging, source stretching or procedural pose fabrication. For each authorized new character author four *separate* high-resolution chroma-key sheets (front/right/back/left). AS48's actual source size is 1254x1254 each, 6x6 grid with 209px nominal pitch, rows Idle/Walk/Attack/Cast/Hit/Downed, columns phase 0–5. Request generous pose separation, single uniform green background and clean sword/garment silhouettes. Check four real independent files, not a composite, before extraction; generation is stochastic and not replayed by the processing scripts.
2. **Extract.** Reuse exact evidence/input_build.py from the locked AS48 ZIP. Segment the *whole* direction sheet before cropping; connected-component mask (green>150, excess green>65, main component area>500), 36 unique primaries, minimum-cost center assignment to 36 nominal cells, tiny fragments within 2.5px, edge-only chroma matte/despill, keep internal green ornaments. These thresholds and pitch are validated on the AS48 source, not a universal magic key for every costume; inspect actual input, stop on touching/ambiguous components, missing pixels, duplicates or insufficient padding. The recovered method preserved 9 crossing components, including long sword poses. Do not blindly grid-cut or force all new sources through mismatched dimensions. Place on RGBA 280x280 working cel by integer source-grid translation, no per-cel rescale. Output 144 PNG and per-cel source bounding box/component/offset/hash/atlas rect.
3. **Motion review and registration.** Reuse polish.py, but measure each new character's lower-body contact ROI, 4x6x6 per-cel support table, intentional aerial/recoil list and directional horizontal registration; AS48's constants are reference values only. Preserve source pixels, silhouette, hand/weapon and genuine anticipation/recovery; register to provisional offline root [140,244] without per-frame size/rotation/warp or chasing swinging feet. Preserve airborne displacement and record all translations. Review at source and game-like preview size. Reject inconsistent weapon/hand, cross-direction identity, clipped art and fake duplicates; regenerate only defective authored cells/direction when separately authorized, never 'fix' missing motion with timing alone.
4. **Timing default (ms per six source cels; author-specific adjustment only with measured visual reason):** Idle 260/240/220/80/220/280 =1300, Walk 120/100/110/120/100/110 =660, Attack 120/110/90/60/100/140 =620, Cast 110/120/130/160/110/140 =770, Hit 70/80/70/90/110/130 =550, Downed 100/100/120/130/160/400 =1010. Loop Idle/Walk; others play once; hold final Downed. These are visual defaults only; no changes to combat speed/cast/CD/receipts. Phase review: ready/settle, contact A/B, windup/strike/recover, prepare/release/recover, impact/recoil/recover, fall/ground/hold. VFX separate and HOLD.
5. **Package and existing Studio.** 4 RGBA atlases 1680x1680 (6x6 cells of 280), 144 source cels, manifest, per-clip GIF and RGBA APNG, direction contact sheets, combined/transition preview, offline AtlasTexture SpriteFrames source (10 fps base, per-frame duration multipliers), raw sheets, extraction/polish source and hashes. Use existing Studio R4/V3 only, retain original source and editor project. Exact AS48 profile as48-v3-144-v1 is hash-locked to AS48; never label another character AS48 or bypass its source checks. Reuse its 280/144 structure and create a separately scoped per-asset source registration/profile only when required and authorized; no second Studio. Keep historical 1254/112, 192/168 and embedded 48 unchanged. Aliases run→walk, die→downed. The working 280/1680 sizes are not runtime dimensions.
6. **Focused acceptance per character.** Require source hashes/CRC, exactly 36 occupied cells per direction and 24x6 unique distinct authored cels, no alpha at canvas boundary, exact RGBA atlas/APNG roundtrip, six-frame duration arrays, proper loops, source and editable project archive. Manual review four directions and action transitions (identity, anatomical scale, contact, weapon/occlusion and motion clarity); owner art approval remains separate. Studio secure-context UI import/edit/export/reopen, engine and Web are separate authorized gates. Do not infer native/runtime approval, choose new renderer pivots, overwrite legacy assets or enable a baked weapon together with a legacy attachment. Record only actual evidence; new characters require their own source measurements, hashes and acceptance.
7. **Batch scope.** Process one approved actor through all four sheets, extract/polish/export once, show actual animation to owner, then reuse the same procedure for the next authorized actor. No research detour, full-game QA, additional rig or automatic 24-actor render/replacement. Maintain one pipeline, one official Studio and all LOCK/HOLDs.

Exact reproducibility receipt: [AS48 V3 replay](art/IMPERIAL_CHARACTER_ART_REDESIGN.md#as48-sprite-production-replay-2026-12-08). Current input scripts are archived and AS48-specific; fully generic unattended extraction for arbitrary sheet layouts/costumes is **not** demonstrated. A new actor's profile/contact config is required, not a new production method.

## Character art reset — owner 2026-12-23
<a id="character-art-reset-owner-2026-12-23"></a>

Owner explicitly pauses current weapon/character production and requests removal of the old 2D disciple character artwork: “thôi tạm dừng nhỉ. làm đc kiếm rồi. cơ mà nhân vật 2d đệ tử m xóa hết đi. game chúng ta nâng cmn tầng r.” **RETIRE legacy 2D/chibi disciple art from future authoring and visual-master selection.** Prior AS48–71 style approval is historical, not the benchmark for future characters. WPF04 six sword masters remain preserved; no additional weapon or character production in this packet.

Execution boundary (safe retirement interpretation, not deletion completion): old 2D disciple source/preview/atlas assets are scheduled for removal from active production after a complete dependency inventory and replacement plan. Do not erase live runtime resources before a compatible replacement, or remove unique historical masters, Save identities, class IDs, frame/state contracts, weapon sockets, reusable Studio/Harness or unrelated map/monster/UI/VFX. Preserve byte-exact historical Git/source archive references; avoid redundant archive copies. At audit pin `ed23a279225de7b7f62c7f032a1de3d4b8150d68`, the AS-CHAR baked-candidate, character-lab and sword-pair reference prefixes contained 3,075 blobs / 1,124,557,222 bytes, including non-art dependencies; this is a preliminary scope count, not a verified deletion list. At that earlier reset no files were removed; superseded by owner follow-up below. No native/runtime acceptance claimed. No further mass rendering, 2D art repair or 24-character batch until separately selected.

Future proposed art foundation: high-quality adult xianxia characters from approved image references and genuine editable 3D sources (image-first where appropriate); require one good static master before offline rig/motion/render expansion. This is a source-art change, **not** approval to migrate the engine to native 3D or runtime rig. Existing four-direction frame-by-frame sprite output and independent weapons/VFX remain the runtime contract until a separate explicit owner architecture decision. Existing gameplay, Save, asset IDs, unrelated LOCK/HOLD and main branch remain unchanged.

**Owner follow-up 2026-12-23 — physical deletion authorized:** “xóa đi.” Removed 2809 legacy 2D disciple artwork/source and matching import-sidecar blobs (1155571724 bytes) from integration HEAD, including scoped AS-CHAR candidate frames/atlases, Character Lab and standalone old Studio art. Historical recoverable source pin: `ff07beac2a453afaa445fb2278f4f6b3d95f1e12`. This overrides the previous requirement to keep these live images until replacements. No history rewrite, no Drive deletion, no new art, no runtime/gameplay/Save changes. Existing scenes/manifests/sockets/code and shared Studio remain; unresolved missing-image dependencies are expected, build/runtime acceptance OPEN. Embedded historical editor fixtures and mixed QA/VFX evidence are not purged. WPF04 3D masters and independent weapon/monster/UI/map/VFX sources remain outside deletion scope.
