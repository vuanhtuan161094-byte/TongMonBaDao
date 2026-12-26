# P3 — UI SKIN + ICONOGRAPHY AUTHORITY

Date: 2026-10-03
Status: CANONICAL VISUAL UI CONTRACT
Source availability: V3 MOOD APPROVED / EXACT V3 IMAGE NOT INGESTED / PRODUCTION UI SET PENDING

## 0. Phạm vi

Authority cho panel, frame, button, tab, resource chip, notification dot, icon family, typography mood và các lớp UI bám mép màn hình.

Đọc theo thứ tự:

1. `P3_PRESENTATION_MASTER.md`;
2. `P3_ART_BIBLE.md`;
3. `P3_ASSET_REGISTRY.json`;
4. `P3_SOURCE_RECOVERY_MANIFEST.md`;
5. file này.

---

# 1. Style lock

Canonical UI visual language:

- giấy ngà / parchment sáng;
- line mực nâu đen/xám xanh;
- gỗ nâu đỏ dùng cho frame phụ;
- jade xanh trầm cho neutral/nav;
- vàng đồng cho selected/high-value;
- son đỏ/cam ấm cho primary action/cảnh báo nhẹ;
- đỏ dùng tiết chế cho danger;
- không neon;
- không glassmorphism;
- không glossy RPG fantasy;
- không SaaS card trắng hiện đại.

User ngày 2026-10-03 thích asset/UI mood của mockup V3 hơn V1/V2: sáng, hand-painted, parchment, dễ đọc, có cảm giác game mobile tiên hiệp sống động hơn.

---

# 2. Source status hiện tại

## `ui.main_map.v3_mood`

- visual mood: **approved**;
- exact generated image source: chưa được ingest vào repo/source_art và chưa có persistent locator xác minh;
- registry: `source_status=missing`, `source_evidence_class=S3`;
- vai trò: mood/layout reference, **không phải runtime UI pack**.

Nếu exact V3 image được phục hồi, ghi locator/checksum trước khi ingest. Không generate một lookalike mới rồi gọi đó là “V3 cũ”.

## `ui.skin.production_set`

- design/style: approved;
- exact production source: chưa sản xuất;
- registry: `source_status=missing`, `source_evidence_class=S4`, `visual=pending`;
- được phép sản xuất mới sau plan + user approval.

---

# 3. Panel hierarchy

Các panel cần family thống nhất:

- parchment large overlay;
- parchment medium popup;
- compact quick card;
- tooltip;
- roster/list row;
- task rail;
- dark/jade top resource strip nếu cần contrast.

Không dùng 5 style border khác nhau trên cùng màn.

---

# 4. Buttons

Tối thiểu:

- primary;
- secondary;
- disabled;
- icon-only round/square;
- close;
- plus/resource add;
- collect/claim;
- small contextual action.

Primary action dùng cinnabar/amber warm accent; selected/navigation không được nhìn giống danger button.

---

# 5. Tabs

- normal: parchment/jade muted;
- selected: gold/ivory/highlight rõ;
- disabled/locked: desaturated;
- text ngắn;
- icon chỉ dùng khi giúp scan nhanh.

Không nhồi 10 tab cùng hàng nếu width không đủ; cho scroll/paging.

---

# 6. Resource chips

Top HUD resource chip:

- icon lớn hơn text một chút;
- amount ngắn `12.4K`, không số dài chiếm chỗ;
- `+` nhỏ nếu có flow add/buy;
- chỉ 4–5 resource quan trọng visible;
- phần còn lại vào Kho/resource detail.

---

# 7. Notification language

Red dot chỉ cho:

- new/actionable;
- reward ready;
- urgent unresolved state.

Không red-dot mọi menu.

World bubble dùng icon/action cue tách khỏi UI notification dot.

---

# 8. Icon family

Icon phải:

- cùng stroke/paint treatment;
- đọc được ở 24–40 px;
- silhouette đơn giản;
- không mix flat modern icon với painterly ancient UI;
- ưu tiên motif: jade, scroll, seal, coin, herb, ore, furnace, gate, sword, cauldron.

Không copy icon từ reference game.

---

# 9. Text / typography behavior

- tiêu đề ngắn, trọng lượng rõ;
- body text không quá nhỏ;
- số liệu align dễ scan;
- label quan trọng dùng Việt ngữ rõ ràng;
- avoid decorative calligraphy cho text dài;
- nếu dùng font cổ phong thì chỉ cho title/plate, body dùng font dễ đọc.

---

# 10. Mockup generation rule

Trước mỗi mockup mới:

- plan phải nói dùng panel family nào;
- vị trí HUD/task/nav;
- số resource visible;
- quick card hay deep overlay;
- asset/reference nào là source thật, asset nào chỉ là S3 historical authority, asset nào là S4 production pending;
- không để image model tự phát minh theme UI mới.

Nếu mockup chỉ test layout, không cần redesign icon/panel đã có canon.

---

# 11. Production checklist

Cần production assets cuối:

- parchment 9-slice large/medium/small;
- compact quick card frame;
- top bar/resource chip;
- task rail row + collapse control;
- tab normal/selected/disabled;
- primary/secondary/disabled button;
- close/plus;
- portrait frame quality variants;
- notification dot;
- title plate;
- tooltip;
- scroll/rail;
- bottom nav selected/unselected.

Mỗi asset sau khi user duyệt phải được cập nhật vào registry và recovery/source manifest trước khi coi là canonical production source.
## Owner update — 2026-12-09: Imperial UI02 Hand-painted (MAP01)

Owner-selected direction: Premium Hand-painted 2D Xianxia, colored Guofeng ink wash, Huyền Ngọc Kim Văn. This scoped UI direction supersedes conflicting old parchment-only HUD instructions; preserve the existing map, 24 character sets, equipment design, Combat VFX HOLD and gameplay LOCKs. Palette: #0B2728 / #235B4D / #D8B468 / #F4E6C6 / #A33D32 / #63CFEF. Use painted illustration and restrained antique-gold detail, not glossy 3D, fake currency, baked gameplay values or full-screen mockup textures.

Exact approved UI02 source/derivative inventory: [manifest](../source_art/uiux/imperial_ui02/manifest.json), archived in 1499484c: five source WebPs, 65 individual PNGs, ten derived layers. Reuse these rather than duplicating an alternate atlas export. Runtime skin: `godot/src/presentation/uiux/imperial_ui02_skin.gd`; keep existing scene, theme, commands and authoritative fields. KEEP: canonical map/geometry, font, five dock destinations, live ranges/values, Save and economy. UPGRADE: sect emblem + logo, two ledger readouts (treasury and Linh Thạch, no new currency), actual warehouse icon and item distinctions, worksite cards at all valid native zooms. Painted bars use the separate empty track and actual fill, not a baked percentage. World/UI FX stay separate from combat and read real jobs/receipts. CI349 screenshots are exact prior runtime evidence, not new candidate approval. New source changes require one existing internal Web product capture; no new workflow, repeated economy QA, bake or public deployment.

## Owner B — PREMIUM ART V2 (2026-12-10 ICT)

**Design candidate, not approved production art.** Owner selected new painted facility interiors, item cards and portrait frames after CI355. Baseline UI04 8ac0b016 / correction 1e63ec68; CI356 run 48362619839 Smoke/import/export PASS, browser and isolated FULL MAX capture FAIL. No runtime acceptance. Preserve the approved 24 character identities, actual facility/map geometry, canonical icons/item IDs, Save, economy, one scene, existing active-job/receipt authority and Combat VFX HOLD.

Five independently authored scenes (no combined-screen master): Mine — luminous mineral veins, timber gantry and mining workshop; Forest — ancient spirit grove with timber yard, open canopy and workshop; Field — terraces and irrigation, actual plot overlay rendered separately; Alchemy — elegant jade-bronze furnace, herb benches, warm light and mountain windows; Forge — anvil, tools, blueprint desks, forge materials and hearth. One focal room, room-scale depth, painted Guofeng textures, warm gold and muted jade, not glossy mock-3D. UI art uses separate original static layer, no baked labels/counts/resources/worker jobs/controls. Inactive room must not depict fake work or paid receipts. Active smoke/glow, sparks and completion effects remain separately bound to existing real job state. Composition targets 1280x720 actual game and existing panel crop; verify native placement before approval. Never imply 92/92 when admission is 82/92.

**Pilot created in this chat:** alchemy standalone illustration, 1536x1024 RGB PNG, 2,773,106 bytes, SHA256 642ea5fccba8d77eb97c8e151a090eb597a7c9eba48bd005923a23cce9da645a (original chat attachment a_highly_detailed_fantasy_chinese_alchemy_hall_in.png). Candidate only: baked furnace flame/spirit smoke and non-16:9 source need revision/neutral layer before binding. Actual game actors and occupancy must remain dynamic. Two concept-only generated UI images (1672x941 RGBA) are explicitly NOT runtime/source master art: SHA256 7ca48721545c1042fef67b0a4b2a9fcd8d900c9b29ade4c5d2cc8e797ff29d98 and d20e1b05cb5edb7a5ee7ecfce06d559c109249a3eca171de1597f0eb1c5a4581; contain illustrative values, mixed/invented labels, baked art and a multi-facility montage; rejected for integration. Source files are chat attachments only, no GitHub binary archive asserted.

**Card/portrait deliverable pending:** independent RGBA trim sheet, transparent centers, flat geometry, safe margins for 9-slice, normal/selected/disabled states; square item frames and vertical portrait frames. Use existing quality palette/grade mapping and approved character portrait textures, no new face identity. Keep text, exact stock/required counts, status, progress and quality labels in controls. Review at actual 1x card dimensions; no UI screenshot as background or fake values. Need owner visual approval of pilot, clean separate frames, remaining 4 independent scenes, source hash/alpha registration and exact native capture before changing any live asset. No new art runtime integration or CI requests in this design packet.

### Owner B — PA01 GODOT PILOT FIRST

PA01 mine standalone neutral room candidate selected for actual pilot (ImageGen generation 7c3b2400-6582-4905-a750-d655f6d920e0). Original 1672×941 RGB; derived 1280×720 WebP Q91; exact source/derivative sizes and SHA256 in [PA01 manifest](../source_art/uiux/premium_art_v2/PA01_manifest.json). Both bytes verified locally, packaged under their actual repository paths in the chat ZIP. **Binary transfer resolved:** exact PNG/WebP Git blobs created using an internal temporary text transfer, verified against locally computed Git blob SHA1 and the PA01 manifest SHA256, then added under their real paths on PR72. No external sharing/permission changes. CI357 exact 86e5fff9 Smoke PASS, strict import/export and native capture FAIL: premium_mine_pilot_v2.gd:154 cannot infer type of foot from untyped FLOOR_POINTS array. Explicit Vector2 local fixed; earlier CI357 has no PA01 binary; CI358 at 1888cd73 includes binaries but predates this strict parse fix. No visual/runtime acceptance asserted. Runtime uses ResourceLoader.exists and the approved previous hero if the exact resource is missing. Once the bytes arrive, existing room uses PA01; no extra scene/Studio/game. Existing AT13 eight-frame mining work atlas bound via AT13JobBinding.live_job; at most five illustrative work positions (not actual world coordinates or actor-specific face) and exact live count caption. Every job remains in the original status grid; actual frozen item, quantity, worker, ETA and progress from canonical rows. No rest/injured/settled/blocked work animation. Reuse current room FX and quality setting; no new combat effects. Scoped native Theme for compact cards, existing painted item slot and 9-slice jade room trim. Native portrait identity untouched. Candidate binary plus source integration now tracked; official engine/CI and owner visual evidence still pending. Existing FULL MAX capture now additionally records 10 real 1280×720 framebuffers, elapsed milliseconds, actual AT13 frame index, tick, actual 22 job rows/22 assigned/22 live workers, Lv100/480 roster and loaded art/atlas in pa01_runtime_manifest.json. No forced frames or simulation advancement; GIF is a derivative only from these actual images. Existing all-facility full_jobs gate (Linh Lâm quote blocker) remains unchanged. No economics, Save, map, combat, class registry or workflow changes. Do not expand PA02–PA08 until this real pilot can be reviewed.

**Owner C — PA01 TOTAL CLOSURE (2026-12-10).** CI359 exact `75eb0f61` [run 48462647579](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/48462647579): Smoke, import/export and browser PASS; strict full-data FAIL. [Browser artifact 16362479238](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/48462647579/artifacts/16362479238), SHA256 `63f1d4328c0fd2a216a2fa3a0a403844a51b489c4a801a5cfc5d3ba36c5db4d0`; ZIP CRC verified and real images reviewed. PA01 Lv100/480 roster/22 assigned/22 actual/22 live, actual 10 viewport frames with 7 atlas states at tick174; GIF derived only from those frames. Ordinary funded duration profile remains 82/92, Forest 12/22; only quoted timber is linh_moc (24 stock/2 batch, +2 per 8 ticks); secondary selector lacks authored R24 quote. Owner C source candidate: mine-only wider three-column real job tiles, separate worker/status/percent, larger 3-member overview and 4-per-page crew cards with wrapped names, exact two-line construction amounts in two-column tiles, richer existing jade/ivory card theme, actual production queue in management. No asset/identity/control/transaction substitution. **Fixture-only density strategy:** forest seeded first through existing paid admission with legal temporary 120-tick duration, natural finite-source snapshot regrowth and guarded isolated calendar steps; restore original duration before other sites. No stock injection, forced job/finish tick, wage/source/production authority change, or Save export. This is a different synthetic visual stress condition, not default-duration throughput or earned gameplay; CI359 default result retained; strict 92/92 and PA01 22/22/10-frame gates unchanged. If any admission/deadline fails, capture still fails. Exact Godot visual/runtime evidence pending; no owner Premium closure yet. Do not expand PA02–PA08. Preserve every LOCK.

## Commercial UI production method — FG10 research (2026-12-18 ICT)

**Method reference, owner-authorized research B; not a new visual LOCK or permission to redesign.** Retain Imperial UI02 Huyền Ngọc Kim Văn, P3 Presentation Master, approved UX flow, original character identities, one Web 1280×720 runtime, canonical commands, economy and Save. The design below is a proposed production brief for the next owner-authorized pilot. Do not promote references, layouts or source assets to accepted runtime art automatically.

### 1. Reference findings and transfer limits

| Reference / verified source | What to learn | What not to copy |
|---|---|---|
| [Nhất Niệm Tiêu Dao art team's retrospective](https://www.gameres.com/904773.html), [publisher art upgrade](https://game.leiting.com/list/xian/news/14517), [team concept/consistency interview](https://www.tuoluo.cn/article/detail-10092943.html) | Cohesive ink-wash world, refinement of character detail and UI scene/icon interaction; preserve identity while iterating. | Portrait-format navigation, source illustrations, proprietary art, gameplay. |
| [Nhất Niệm Tiêu Dao actual equipment/attributes crop](https://www.gc.com.cn/game/ynxyxswmkjgl.htm), [official detailed-stat image](https://game.leiting.com/list/xian/news/9328) | Reference crop shows distinct equipment icons, prominent live vitality bars, ink character and compact stat group; official detail view uses quiet paper regions under text. | Full mobile composition is not directly portable to 16:9. Never bake their labels/values. |
| [Jianwang 3: Finger Jianghu equipment screenshot](https://shouyou.3dmgame.com/gl/132333.html) | Character focal silhouette, scenic depth, meaningful individual item imagery, gear distributed around the character, selected role and grade read at a glance. | 3D actor pipeline, exact slot placement/counts, frame artwork and weapon designs. |
| [Amazing Cultivation Simulator character selection screenshot](https://www.taptap.cn/moment/492393837809894472), [equipment screenshot](https://www.3h3.com/gl/180468.html), [developer mobile UX preview](https://www.taptap.cn/moment/480840205700435198) | Chibi figure framed by a scenic/ornamental stage, patterned backdrop and distinct grouped stat/trait areas; equipment with recognizable object silhouettes, quiet parchment. Developer advocates removing lesser primary controls and enlarging essential targets. | Do not inherit their mechanics, density or layout literally. Selection screen is not the same flow as TMB live profile. |
| [Nishuihan MMO UI team's production article](https://www.gameres.com/885985.html) (2021-06-29) | Reduce shallow stacked popups, split interaction design, art production and implementation, use thematic component libraries with replaceable art. | Do not assume their internal tools, exact layout or proprietary code are available. |
| [Made with Unity team interview](https://www.d-arts.cn/article/article_info/key/MTIwMTQxMDY0ODKDuZdjsXascw.html) (2022) | Consistent UI/effect layer ordering and data binding avoid visual overlap and stale values. | No Unity/Lua migration; adapt principle to current Godot Control tree and state projection. |
| [Celestial Empire UX/UI designer portfolio](https://www.artstation.com/artwork/yJEZ09) | Chinese-themed UI as a coherent design discipline. Secondary inspiration only; no asserted internal implementation. | No portfolio asset use. |
| [Wuxia Tactics RPG UI kit, vendor specification](https://hoantdz.itch.io/ember-court-tactical-wuxia-ui-kit) | Commercial-kit deliverable example: separately authored materials, common dimensions across interaction states, editable master files, multi-resolution raster, atlas/slice metadata and engine themes. | Vendor claims, not audited files; no download/purchase/import, no rights inferred; preview art explicitly not licensed. |

Visual findings above are observations of available screenshot crops, not a hands-on playthrough or reverse-engineering claim. No external images, art, code or fonts copied into the repository. Source links are reference-only; capture actual version, author and license before any asset adoption. Prefer original TMB art.

### 2. Diagnosis: CI537 -> CI573, FG10

CI537 source 66638cb6 and CI573 source 8c04d85f each provided 8 Starter + 8 isolated MAX profile screenshots; all 1280x720, verified artifact hashes and CRC per checkpoint. Different subjects (Tran Mac vs Lam Thanh Vu), so compare layout, not numeric values or figure identity. CI573 solved crystal/text intersection and preserved bounds; owner rejected remaining dashboard appearance. The issue is weak composition and missing bespoke components, not simply a palette defect: equal-weight rounded cards, small actor in empty stage, small generic gear glyphs, boxed radar, repetitive outline and quiet tabs with no distinct motifs. CI574 existing painted-material candidate is separate and not evaluated here.

**Hard stops:** no more color-only/outline-only iterations presented as premium; no full screenshot/AI mockup as a background; no decorative frame stretched through its corner motif; no random generated glyphs, pseudo-Chinese text, fake numbers, new quality tiers or invisible click targets; no neon/glass/SaaS card proliferation. A new asset must improve a named visible defect at actual display scale.

### 3. Composition brief — one Golden Sample before mass rollout

Start with **Trang Bị** (highest stress and character prominence); follow with Tổng Quan as contrasting information-dense view. Reuse existing approved eight-tab routing, roster/search/sort, equipment 11 slots, one selected real command row, actual tooltip/comparison, back/close/assignment/school and canonical state. Do not relocate or drop required controls without review. Preserve current shared HUD/dock and locked interaction structure unless owner separately approves.

Use 1280×720 design canvas. Initial pilot bounds are the existing approximately x48–1232/y82–630 profile shell; x66–282 roster; x300–600 identity/stage; x618–1212 information panel; x300–1208 bottom tabs. These are CI573 observed geometry, not a new locked layout. Work with those bounds first. Art focal point = character; second = selected item/realm or primary decision; tertiary = filters/history. Inspect composition at 100% and thumbnail size. Use a quiet scenic stage with a ground/contact motif, low-frequency painted mist/clouds, layered silhouette contrast and intentional empty area, not a busy illustration. Keep the full original actor visible and independently positioned; no baked actor, weapon, rank text or glow in stage background. Aim for visible body ~200–240px high if true source resolution and identity safe area permit; do not inflate low-res raster or crop head/feet to meet a number. Frame and grade effects restricted to stage, not name/status. Preserve grade mapping and Full/Reduced/Off.

Use one antique-gold accent family and reserved cinnabar/amber for actionable priority, restrained cyan only for existing quality mapping, neutral jade/ivory text plates. Existing approved palette (#0B2728, #235B4D, #D8B468, #F4E6C6, #A33D32, #63CFEF) remains authority. Material vocabulary: matte ink-painted jade, aged gold relief, paper grain and restrained carved-cloud motifs. No uniform bright outlines on all cards. Title can use existing licensed display/strong font, body uses readable Vietnamese font; verify diacritics, ascenders/descenders and fallback. Candidate 1x sizes: name 24–28px, section 20–22, numeric focus 16–20, body 13–16, secondary 11–13, tab 13–14; adapt to actual fit and never hide crucial status. Aim for text contrast 4.5:1 on final composited region (3:1 for genuinely large text), as a readability reference not a claim of WCAG compliance ([W3C](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum)). Existing clickable bounds 36–44px target when feasible, no visual or input overlap. Use shape/text in addition to grade color; keep tooltip exact for compressed values. Prefer semantic headers, dividers and whitespace over a separate outlined container for every line.

Tab treatment (semantic not new gameplay): Overview: real HP/stamina and key job/status with radar, actual progress; Attributes: six actual dimensions and roots, no invented axes, exact report access; Techniques: actual manual/learned/active slots, research status; Gear: 11 real slots, unique slot silhouettes, actual item art only when mapped and licensed, clear equipped/empty/locked/selected, actual comparison and command row; Inventory: three actual currencies/held items, separate pending loot and personal trade, truthful empty state; Bloodline: actual crest/identity and recorded effects/awakening only; Physique: actual body traits and availability, no fabricated effects; Relations: real identities and recorded ties, not fictional affinity progress. No decorative progress, free rewards or skill availability.

### 4. Asset bill of materials and source workflow

Before generating, follow P3 Presentation Master (read relevant Art Bible/registry/recovery records and obtain owner approval of source plan). Review existing Imperial UI02 manifest and approved PNGs; preserve exact old assets. Reuse proven icons where appropriate, author only missing components. A Golden Sample requires separable source art (not a flat mockup):
- UI01 stage background (neutral landscape/ink, no character/lettering/values), proposed 600x480 master for ~300x240 target; crop intentionally, never stretch.
- UI02 main shell and subpanel frame: separate corners/edges/center as adjustable nine-slice; proposed 256–512 master each, exact margins after art review.
- UI03 stage border and title/nameplate: transparent center, no baked text, separate quality overlays and small decorative motif; source 2x intended rect.
- UI04 roster selected/normal background and portrait frame; use original actual avatar art; same interaction-state canvas.
- UI05 tab + button families (normal/hover/pressed/selected/focus/disabled where applicable), same outer size and anchor, readable untextured center, independent glyph.
- UI06 gear slot normal/occupied/empty/selected/locked treatment; separate grade and lock marker; 11 recognizable canonical slot glyphs; actual item icons when mapped, otherwise honest slot symbol. 128–192px square source for ~48–64px display; don't pretend an icon represents a specific item.
- UI07 radar background/material and progress track/fill/cap, independent of actual data-driven chart/pct; no baked polygons/percent.
- UI08 dividers/corners/quiet background texture; no ornamental overlay over text; limited accent density.

Numbers above are candidate production dimensions, not source acceptance criteria. Record per component: ID, role, intended target dimensions, source path/id, rights/license, editable master (layered PSD/KRA/SVG or reproducible authoring inputs), original/source SHA256, export path and SHA256, RGBA dimensions, alpha bounding box, trim/padding, atlas region, texture margins L/T/R/B, independent content margins, stretch/tile mode, safe text rectangle, state family, grade mapping, import profile, original runtime consumer and status. If ImageGen used after owner plan approval, retain the actual original image; alpha cleaning/crop/export scripts and parameters are separate editable derivation, not a fabricated layered master. No baked numbers, text, portrait, inventory counts, filled progress or UI screenshot.

Produce one material family at a time: neutral stage -> shell/nameplate -> stateful tab/button -> gear -> detail motifs. Inspect isolated crops on black/ivory/jade/checkerboard for halos, edge continuity and 1x readability. Preserve meaningful partial alpha; use existing manifest alpha policy for reused sources; no global chroma-key or destructive blanket threshold. For atlas use padded cells (start at 4px as existing source convention; verify filtering/extrusion for actual import). Store stable IDs, exact SHA256 and source/derivative provenance in existing registry and recovery manifest upon actual production, not this research. Export only needed runtime derivatives; no repeated full-size texture copies per actor/state. Any new material/theme name is only a sub-family of Imperial UI02, never an independent global Design System.

### 5. Godot 4.7.2 integration and review gates

Technical sources: [NinePatchRect 4.7](https://docs.godotengine.org/en/4.7/classes/class_ninepatchrect.html), [StyleBoxTexture 4.7](https://docs.godotengine.org/en/4.7/classes/class_styleboxtexture.html), [Theme editor 4.7](https://docs.godotengine.org/en/4.7/tutorials/ui/gui_using_theme_editor.html), [image import 4.7](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_images.html), [size/anchors 4.7](https://docs.godotengine.org/en/4.7/tutorials/ui/size_and_anchors.html).

Use original Imperial UI02 skin/Theme and affected ART05/Control nodes. StyleBoxTexture for resizable control skins, NinePatchRect for decorative frame with optional center disabled, TextureRect KEEP_ASPECT_CENTERED for actual art, Godot labels/progress bars and Containers for dynamic content. Texture margins protect painted edge/corner pixels; content margins keep text/click area independent. If using 2x masters, derive correct 1x slices or deliberately scale; don't apply source-pixel margins as display geometry blindly. Test minimum, intended and larger target sizes for stretched ornaments/seams. Use separate decorative nodes MOUSE_FILTER_IGNORE; preserve button focus, disabled reason, pressed signal, tab identity and actual SaveService/equipment authority. Inspect actual hierarchy and shared layers before changes; background -> portrait -> frame/quality overlay -> independent name/status -> live controls/tooltip. Reuse caches, use compatible texture imports (test alpha/filter choices against source); no per-frame texture creation or unrelated effects. Measure actual Web PCK and frame time for changed screen if significant, not inferred from source bytes.

Gate order: (1) reference/brief and owner approval; (2) actual authored component PNG/source inspection at 1x, clean alpha and safe slices; (3) compose **one** runtime Golden Sample with actual Starter and MAX state and original commands; (4) review screenshots at 1280x720 side-by-side with exact CI573 and current CI574 if available, prioritize visual focal point/material consistency/legibility and defects; (5) owner visual approval of pilot before extending the remaining tabs; (6) only then reuse accepted components and existing focused eight-tab Starter/MAX + Web interaction gate. Reuse existing CI evidence when source unchanged. No new workflow or broad QA campaign. Distinguish source candidate, actual asset bytes uploaded, source integration, native fixture evidence, browser evidence and owner acceptance. Reject if text clips, corners distort, portrait shrinks/becomes obscured, controls lose state/behavior, assets look flat/repetitive or game imagery is unlicensed. A clean CI alone never establishes commercial beauty; no self-awarded aesthetic score/FINAL LOCK.

Superseded as the active pilot by Owner A's 2026-12-21 selection: Luyện Đan Golden Pilot under TOTAL UI/UX ART DIRECTION RESET below. The historical FG10/Trang Bị candidate and IR01 profile lock remain preserved; no redesign of locked profile content is implied.

## TOTAL PREMIUM UI/UX/HUD REFOUNDATION — 2026-12-19 ICT
Owner A, design and native presentation scope, inherits approved [31 original design decisions](design/TMB_TOTAL_DESIGN_DECISION_CONSOLIDATION.md#8-owner-design-selection--2026-12-19-ict), exact approval bec5353d; first intake 90202d20; source pilot 5531e3cd. No new Studio or second design system: Imperial UI02 Huyền Ngọc Kim Văn remains sole visual family. Do not equate the following **eight workspace domains** with the pre-existing UI01–08 *asset BOM groups* (stage/shell/identity/roster/buttons/slots/progress/ornament); those asset IDs and paths remain unchanged. Domain prefix REF-UI only for this mapping, no new runtime IDs or queue. Existing Q04 and FG10 owner visual OPEN. Read-only actual source/command and owned state; no economic/Combat/Save v5/EXP/Boss/+25 or HOLD changes. DC-02 gate4/10 and DC-08 paid service not approved.
### Actual baseline
Downloaded CI581 (exact a5db1e20, artifact 17234839761) from GitHub: 25 MiB ZIP, SHA256 4038c95c7bec02bed962d7d1ad4fb0346be6179bdb36f0508a125a99ed85c901 matches prior checkpoint, CRC clean. Viewed original 1280x720 native 03_equipped_sword and actual browser 00-main/03-warehouse. CI581 is historical, not new source proof. Observed: strong portrait/stage source art, overly repeated beveled corner frames on all eleven slots and top/bottom actions, tiny slot art, competing text/outline hierarchy, legacy Ví/Ngân khố ambiguity and cramped selected command row at scroll bottom. Main map dock has comparatively large dead ornamental endcaps and right guide; Warehouse has disconnected beige report surface vs jade HUD, duplicate facility illustrations, extensive empty report space. No gameplay or map change; preserve existing approved route/placement/control interactions. P1a legacy quote display explicitly distinguished from current LT advisory (current advisory corrected in b897c724 after CI581; no inference new capture).
### Domain audit and interaction architecture
|Domain (owner UI01–08)|Actual source/evidence route|Future composition / action|Scope|
|---|---|---|---|
|REF-UI01 global design system|Imperial UI02 skin, FG10 golden profile skin; source_art/uiux/imperial_ui02/fg10_golden/manifest.json, 20 runtime files, existing glyph atlas; CI581|One jade/antique gold/ivory/cinnabar palette, painted material and limited ornament; focus/hover/press/disabled separate|First pilot reuses material; not new Studio|
|REF-UI02 Global HUD|ART05 _art05_style_global_hud, existing PlayerBottomBar and canonical map HUD; 00-main actual|Map first, source-labeled legacy/LT resources, current task, queue/notification by actual command, dock and camera|Design only outside pilot, keep physical bounds and locks|
|REF-UI03 disciple|ART05 _open_disciple_deep_screen/_fg09_equipment_grid/_fg09_select_gear_slot; base DiscipleEquipmentManager; CI581 three actual P1a states|Character dominant, selected decision second, history on demand. Exact roster, eight tab labels and11 slots; selected item stats, actual commands and disabled reason|Native source pilot Trang Bị only|
|REF-UI04 Bách nghệ|base _build_work_management, _v2_profession_summary_text; current station managers and worker/recipe/stock projections|8 role cards, current activity, XP, tool and exact gate, actual facility/job route. 64/24/32/24 are approved design guidance, not 64 implemented buttons|Read-only design, new abilities H|
|REF-UI05 Thương hội|base _build_economy_a_hall_controls/_build_economy_a_market_controls/_economy_a_buy_from_ui/_economy_a_sell_from_ui|Six proposed tabs: Yêu cầu/Ký gửi/Thu mua/Thương vận/Thương nhân/Sổ giao dịch. Use actual legacy/R24 trade rights, quota, amount, stock. Disabled label for H05/H06, no simulated checkout or payment|Design only, current direct/fallback unchanged|
|REF-UI06 PvE/HUD|base _build_pve_party_picker/_refresh_pve_party_readiness_rows/_on_v63_combat_hud_actor_selection_requested/_open_latest_pve_result, native world renderer|Map and threat first, party portraits with exact HP/injury, actual AUTO/cast when present, goal/source, exit/settlement. Ranked vs legacy admission distinct|Design only, Combat RESET/VFX HOLD|
|REF-UI07 Vạn Vật Chí|base _open_v63_archive; existing encyclopedia and registry references, PC approved|Five groups quái/địa vực/nguyên liệu/bí kíp–bản vẽ/trang bị–linh vật; registered vs reached/encounter/earned/used. Real source and consumer, show unknown, not fake completion or item grant|Read-only design; history/new POI H|
|REF-UI08 management|current P3 deep building, Hall, _warehouse_operation_text/_warehouse_inventory_amount/_warehouse_production_lines; CI581 03-warehouse|Facility portrait, occupied capacity/real order, stock available/reserved, actionable controls. Quiet content surface, one primary action; preserve locked builder/route geometry|Design only, no FG01–03 functional reopening|
### Shared component grammar (design target 1280x720, not new registry)
- Hero focal plane: approved original sprite/art, no baked values; preserve quality modes Full/Reduced/Off. Main shell/selected state use existing ornamental raster; secondary rows/buttons/empty slots use quiet center material, not framed card per datum. Material crop from approved jade_panel (blob 504704cfc61c2bf0dd90850b582c169974258cb3) via reusable AtlasTexture with safe central normalized region (.36,.37,.28,.26), no external art or new asset bytes. Gold used for focus/selected/actual decisive action, never all controls.
- Keep 1x target label 13–16, secondary11–13, heading20–24, actual diacritics; existing geometry wins. Minimum targets 36–44 when feasible; tooltip retains exact values and disabled reason. Role, state and text not color-only; grade and lock are actual state. No automatic tooltips on hover that block controls. Do not use new shader or HUD VFX before actual owner approved visual/native effects; existing quality FX unchanged, no Combat VFX activation.
- Interaction grammar: select → actual details → existing command → actual result/feedback. Preserve back/focus, role assignment, supply ownership and scroll. Focus/hover/pressed/disabled styles distinguish genuine states; no new click callback, no mock state. Feedback only from existing canonical command and actual receipts; no fake badges/timers. Profile pilot uses existing texture nodes, cached styleboxes, no per-frame allocations.
### Golden Sample source candidate
Native existing FG10 skin 5531e3cd, source blob 3ba624969c15b546c35b888018bde452532e889e, prior aae441db. Actual source modifies painted material surfaces for nonselected buttons and roster, identity plate, and gear slots; selected frame retains original ornamental art. Existing actual 11 atlas glyphs gain icon_max_width29→38 and min-height62→68, grid h/v 6/4, manager separation5→3 to reduce crowding; grade marker 4×15 from5×5; legacy quote labels explicit. Exact lock/empty/grade/item text, advisory, actual equip/picker/lock/remove callbacks, tab routing, scroll and quality source stay. No portrait/asset replacement or new source image. This is a bounded composition/hierarchy/material reuse candidate, not a claimed final commercial illustration or new art pack. Potential layout fit and AtlasTexture rendering must be inspected at actual scale; no runtime or parser claim before existing evidence. No code outside presentation skin. No expansion to other seven domains/tabs until owner sees candidate. 
### Production gate
Use existing canonical non-publishing [web-playtest] with [ux-audit] and [imperial-rich-ui] once for already established starter/MAX profile capture. Existing workflow only, no new test or changed threshold. Compare actual 1280×720 captures to CI581 and prior FG10 starter/MAX (different fixture actors, compare composition only). Reject if slot icon/text overlap, commands clip or focus/hover fails, no exact currency labels, fake values, or still flat repeated framing. Owner visual review distinct from technical PASS. P1a corrected labels recheck only in relevant existing native evidence; preserve functional LOCK. No new economy/playtest research, broad QA, Codex Cloud or merge.
Limitations: connector-routed tmb-ui-playtest and existing game-production toolchain policy read, not local Skill Router CLI. Taste/Unslop/Game Feel principles applied to actual evidence; no independently installed/executed external skills claimed. Full repo tree, all Studio executable tools and all UI runtime screens not audited; scoped source/manifest+actual historical evidence only. Godot binary and direct GitHub checkout unavailable locally; exact new candidate capture depends on existing GitHub CI. No owner art acceptance.

## GAME VISUAL EXPERIENCE MASTER v1.0 — GS01 source production, 19 Dec 2026 ICT
Owner explicitly selected total visual experience production, master prompt 156 lines; 100 effects are a reference inventory, 12 GS are mapping targets, not rollout. Inherits bec5353d 31 design approvals, intake 8cb6e667, current GS01 source 3875b6e0. Existing UI authority, Intelligent Harness routes tmb-ui-playtest and mandatory tmb-vfx-art-director; existing game-production-toolchain, asset gate, Imperial UI02, VIS_QUALITY, no new Studio/Harness. Connector read-only routing; local CLI not available. External discovery candidates game-ui-ux, game-feel, godot-animation, godot-ui-control at https://github.com/gamedev-skills/awesome-gamedev-agent-skills (public catalogue read, not installed; newer engine guidance must be reconciled to 4.7.2); Taste/Unslop applied as visual principles, not falsely claimed installed/executed. Godot4.7.2 GL Compatibility Web1280×720, same Save v5, existing VFX/Combat/EXP/Boss/EQ/economy/earned HOLDs; latest explicit GS01 presentation only.
### Baseline and reference ledger
* Actual before: c71f9ee2128d9b7810b77d751b34c30b80508be0, run50438619167 artifact17289706280 94,060,899 bytes SHA256 71398f24e203983ba57f744184b75756b1b6081b35074017f9db0aa71daa700b ZIP CRC PASS. Native onegame_pve.mp4 1280×720 24 fps 802 frames 33.416667s; source-sha and pve_capture_report matched, six real starter members, 30 simulated wall ticks, 163 unique hit receipts, no forced damage/feature gates. Frame samples 6,10,14,18,22,29s inspected; entry/last original frame shows damage/HP, count hạ12 and generic receipt status, not actual per-item feed. Does not establish all kills paid or particular drop count. Right x1097–1268 y111–558 minimap/zoom/order controls; left compact HUD bottom around466; bottom command y660. Actual lower-left safe-region candidate x16–304 y470–656 (not universal overlap proof). No commercial timing inferred from this video.
* VNG Võ Lâm PC 08-08-2011 https://volam.vnggames.com/tin-tuc/tin-tinh-nang/tinh-nang-boss-hoang-kim.html: official post confirms Boss drops and rarity-value context. No video frames in source. Reference only.
* VNG Kiếm Thế Khắc Di Môn 2013 https://kiemthe.zing.vn/tin-tuc/tinh-nang/chien-truong-khac-di-mon-giang-ho-day-song.html and exact published screenshot https://img.zing.vn/wjx/images/data/SU-KIEN-THANG-04-2013/Khac-Di-Mon-20.jpg: actually inspected static screenshot, stacked lines of real item names/count, yellow on scene, red announcement priority. Learn compact repeated receipt reporting, separate high-value announcement; avoid long text-only spam, unreadable contrast. No animation timing or game shader inference.
* https://www.youtube.com/watch?v=ZQ3csr2uui0 JX1 mobile boss-drop gameplay candidate located, not decoded. Container DNS blocked for raw.githubusercontent.com; no external commercial footage downloaded/played frame-by-frame; no timestamps fabricated.
* Stefan Jevremovic/Nordeus visual effects interview https://80.lv/articles/vfx-staples-shape-color-and-motion — actual article read: shape/color/motion hierarchy, impact then dissipation, UI reward anticipation, limit noise/overdraw. Apply authored material, short accent and hold. No asset copied.
* Existing FG10 UI material audit, CI581, Imperial UI02 native original art, skill/handbook original art references. Actual source textures viewed: jade_panel, lotus_divider, gold_wisp, gold_spark, fire_core, cargo, original FG10 ornament. No external asset use, no ImageGen; new foil is independent hand-authored SVG accent, not primary graphic, rasterized by engine. Offline CairoSVG exact source raster320x96 alpha bbox(4,5,317,79), PNG SHA256 965f8a844189d5bebb6bab8ce932115410895dda1729432b28cecbcb1a2917c4; isolated GIF preview does not prove native game or final visual acceptance.
### Visual gap matrix — 100 reference IDs
Scoped source/evidence mapping, not exhaustive call graph or universal negative proof. EXISTING = identified actual code/consumer or native evidence (not art accepted); IMPROVE = actual event/path identified, visual gap/candidate open; HOLD = no activation permitted in this pilot or prior HOLD; BLOCKED = source/consumer not verified, no absence claim. MISSING only for a proven specific gap; R04 baseline missing per-item visual feedback now IMPROVE source candidate. No new mechanic. Sources: ART05 blob094d1efb, base p3_2_landscape_sect.gd at3875b6e0 blob7be3d38d, Imperial UI02 skin ebb4f245, FX12eca536, FG10 bd11b09a, P0 f70f8d8d, EQ deliver ac2dff9f, existing scoped checkpoints. Prior evidence qualified.
|ID|Event|Status|Source / actual context|Gap / target acceptance|Golden Sample|
|---|---|---|---|---|---|
|I01|Hover|EXISTING|FG10 skin button/slot hover|Differentiate actual state|GS03|
|I02|Press|IMPROVE|bd11b09a selected-state feedback; exact capture running|Tactile response, preserve selected|GS03|
|I03|Release|BLOCKED|No separately traced release animation|Read native button release before proposing|GS03|
|I04|Focus|EXISTING|FG10 focus StyleBox, Imperial UI02 nav|Keep keyboard visibility|GS03|
|I05|Selected|EXISTING|FG10 apply_gear_slot, roster|Keep canonical selection|GS03|
|I06|Deselected|EXISTING|FG10 _fg09_select_gear_slot updates all buttons|No false selected|GS03|
|I07|Disabled|EXISTING|FG10 disabled style and native disabled flags|Reason tooltip remains|GS03|
|I08|Tab switch|IMPROVE|ART05 _open_disciple_deep_screen and _art05_reveal_popup|Keep focus, short transition|GS11|
|I09|Slot hover|IMPROVE|FG10 selected slot hover source, native review open|No icon/text overlap|GS03|
|I10|Drag start|BLOCKED|No drag source established in scoped profile audit|Do not invent drag|—|
|I11|Valid drop|BLOCKED|No drag transaction traced|Do not invent|—|
|I12|Invalid drop|BLOCKED|No drag rejection traced|Do not invent|—|
|I13|Toggle|EXISTING|VIS_QUALITY.cycle_mode, native AUTO control|Use actual on/off|GS03|
|I14|Tooltip reveal|EXISTING|FG10 exact item/command tooltip|Keep readable; no decorative delay|GS03|
|I15|Confirmation|EXISTING|_eco02_prepare_sell_from_ui / _request_b3_hunt_return|Existing confirmation first|GS11|
|R01|World drop spawn|HOLD|P0 reward direct stock/personal commit, no world object in pilot|No fake pickup entity|GS01|
|R02|Ground rarity marker|HOLD|No world-drop authority in P0 route|No item beam on ground|GS01|
|R03|Pickup|HOLD|Same direct settlement|No pickup command|GS01|
|R04|Common loot feed|IMPROVE|P0 receipt + GS01 native candidate; baseline only aggregate kills|Receipt read, name/qty/destination, .32s accent|GS01|
|R05|Rare loot feed|IMPROVE|R24 real gear IDs + exact grade; GS01 rank>=3 lotus accent candidate|Exact quality; no fabricated roll|GS01|
|R06|Legendary loot feed|HOLD|Native Q6 possible conditional EQ08, not separate approved GS02|No extra reveal tier or forced grant|GS02|
|R07|Batch loot queue|IMPROVE|GS01 queued rows cap12, visible3, .12s stagger candidate|Bound visual queue; actual receipts unchanged|GS01|
|R08|Duplicate quantity merge|IMPROVE|GS01 aggregate same material+owner in one observation|Never merge owner or fabricate chronological order|GS01|
|R09|Chest open|BLOCKED|No active chest command traced|Verify event before art|GS02|
|R10|Reward claim|EXISTING|_claim_v63_boss_rewards, save barrier then actual feedback|Separate finite claim from HP0; do not activate now|GS02|
|R11|Quest reward|BLOCKED|GP1 guide source, no reward receipt traced|No reward by guide completion|GS12|
|R12|Item discovery|HOLD|PC-08 read projection, history H04|No invented discovery award|GS12|
|C01|Character selection|EXISTING|_open_disciple_deep_screen, VIS_QUALITY, map focus marker|Use actual actor|GS06|
|C02|Portrait reveal|EXISTING|ART05 actual portrait stage / popup reveal|Existing quality material, no duplicate frame|GS06|
|C03|Recruitment|IMPROVE|_guidance_recruit_with_order / feedback; real CI c71f9ee2 recruitment|Actual accepted candidate only|GS06|
|C04|Rare recruit|IMPROVE|VIS_QUALITY quality colors/crystal/motes; native recruitment review not traced|Exact candidate ID/quality|GS06|
|C05|Rank promotion|BLOCKED|No independent rank-promotion transaction traced|Do not conflate realm and job rank|GS05|
|C06|Equipment equip|IMPROVE|CI581 native equip callback + FG10 selected row|Actual gear swap/receipt|GS04|
|C07|Talent discovery|HOLD|Approved Bách nghệ talent XP rules, future discovery effects not authorized|No fake talent grant|GS06|
|C08|Roster change|EXISTING|DeepDiscipleRoster; actual six hunters in c71f9ee2|Actual roster only|GS06|
|P01|EXP gain|IMPROVE|P0 actor_xp receipt; actual XP bars _add_disciple_progress_row|No XP floating text without exact event|GS05|
|P02|Progress bar fill|EXISTING|_add_disciple_progress_row / Imperial UI02 skin_progress|Real fraction only|GS05|
|P03|Level-up|IMPROVE|D06 profession level formula/native XP, current profile bars|No additional rewards|GS05|
|P04|Breakthrough charge|BLOCKED|ART05 actual gate action, no charge consumer traced|No gameplay delay|GS05|
|P05|Breakthrough success|IMPROVE|_v2_training_ui_feedback; actual manual breakthrough|Truthful result only|GS05|
|P06|Breakthrough fail|IMPROVE|Same canonical result feedback; independent outcome|Different treatment, not success glow|GS05|
|P07|Skill learned|EXISTING|_aschar_skill_action; c71f9ee2 Hỏa Cầu learned capture|Learned only after real result|GS10|
|P08|Skill upgraded|BLOCKED|No exact upgrade visual receipt checked|No activation from TSS catalogue|GS10|
|P09|Talent unlock|HOLD|DC-05 meaningful benefits and persistence pending|No invented grant|GS12|
|P10|Ascension|HOLD|No permitted new activation; R4+ guards|No fictional progress|GS05|
|P11|Rebirth|BLOCKED|No exact rebirth consumer in audited files|No mechanic added|GS05|
|P12|Milestone unlock|HOLD|24 title candidates, H04 remains|Actual once-only history only|GS12|
|E01|Material insertion|IMPROVE|_facility_actions_cost_grid / actual BOM and _r24_forge_action|Real available inputs, no deduction visual before commit|GS09|
|E02|Crafting charge|IMPROVE|_facility04_job_fraction/ProgressBar, Forge job|Actual elapsed job not fake animation delay|GS09|
|E03|Crafting success|IMPROVE|_production_forge_terminals/_production_forge_event, actual CI364 scoped Q1|Use exact output, not new RNG|GS09|
|E04|Crafting fail|BLOCKED|No exact failure VFX consumer inspected|Do not fake failure path|GS09|
|E05|Equipment enhancement|IMPROVE|_r24_enhancement_exchange/_r24_forge_action; +25 LOCK|Exact receipt outcome|GS04|
|E06|Enhancement fail|BLOCKED|Failure consumer not traced here|Do not create roll|GS04|
|E07|Socketing|HOLD|Chân Văn candidate gates, no authorization|Keep exact existing eligible paths only|GS04|
|E08|Refining|IMPROVE|_r24_forge_action / CI364 scoped refine|Exact inputs/output|GS09|
|E09|Quality upgrade|BLOCKED|Grade conversion/upgrade visual event not traced|No new grade|GS04|
|E10|Blueprint learned|IMPROVE|_build_r24_forge_controls/_r24_forge_action; researched vs learned|Actual known right, not item grant|GS10|
|B01|Harvest|IMPROVE|CI366 actual crop deliveries / _warehouse_pending_field_harvest|Receipt only; existing harvest preset not proven bound|GS07|
|B02|Resource fly-to-counter|BLOCKED|No exact actual source-to-counter path traced|No fake animation of free goods|GS07|
|B03|Counter increment|EXISTING|Imperial UI02 sync_hud_values|Use actual balance; tween not verified|GS07|
|B04|Construction start|EXISTING|_confirm_build_mode_action / _begin_residence_construction|Real admission feedback|GS08|
|B05|Construction complete|IMPROVE|building operation metrics and historical CI scoped completion|Actual completion, not elapsed UI alone|GS08|
|B06|Upgrade complete|IMPROVE|_start_building_upgrade_from_ui / _building_upgrade_reason|Receipt outcome only|GS08|
|B07|Production complete|IMPROVE|_production_forge_event / facility04 actual progress|Shared Forge queue, no free output|GS08|
|B08|Trade success|EXISTING|_economy_a_buy_from_ui/_economy_a_sell_from_ui|Existing transaction only; merchant service H|GS08|
|B09|Tax collection|IMPROVE|P0 r24 tax actual receipt; _r24_cycle_hunt_tax_from_ui|Exact existing tax, no independent reward|GS08|
|B10|Shortage feedback|EXISTING|_resource_have_need_label, forge hint actual blocker|Explain missing BOM/eligibility|GS08|
|H01|HP damage|EXISTING|c71f9ee2 actual red damage numbers and HP bars, 163 hit receipts|Preserve actual target|—|
|H02|HP heal|EXISTING|_use_healing_pill_from_ui; actual HP state|No bonus heal|—|
|H03|Mana change|BLOCKED|Exact mana display/authority not traced in current scene|Do not invent mana|—|
|H04|Cooldown ready|EXISTING|Actual left compact skill HUD and cooldown text|Do not alter cooldown|—|
|H05|Buff applied|BLOCKED|No exact current buff HUD receipt audit|Combat HOLD|—|
|H06|Debuff warning|BLOCKED|No exact current typed warning binding checked|No invented status|—|
|H07|Target indicator|EXISTING|_set_focus_target/_pulse_focus_marker, selected actor in native video|Actual focus only|—|
|H08|Quest progress|EXISTING|GP1 first minutes guide|Actual progress; not quest award|—|
|H09|Achievement banner|HOLD|Imperial FX preset exists; DC-05 H04 history|No title reward auto activation|GS12|
|H10|Priority warning|EXISTING|_open_notice; actual injury/HP and disabled feedback|Priority not spam|—|
|A01|Mist|BLOCKED|imperial_ui02_fx LOOPS mountain_mist, source asset; live environment caller not traced|Preset != actual render|—|
|A02|Dust motes|BLOCKED|Existing spark/motes materials, exact ambient consumer unknown|No default loop|—|
|A03|Fireflies|BLOCKED|No source event traced|Do not add yet|—|
|A04|Falling leaves/petals|BLOCKED|Imperial FX petals loop, actual live caller unknown|No default autoplay|—|
|A05|Water ripples|BLOCKED|water_reflection shader/preset, caller not traced|No fake water mechanic|—|
|A06|Smoke|EXISTING|Imperial UI02 sync_facility alchemy active→alchemy_smoke|Only actual activity|—|
|A07|Wind|BLOCKED|Native minimap weather label, no exact visual wind consumer traced|No fabricated weather animation|—|
|A08|Light shafts|BLOCKED|No source consumer established|Art candidate only|—|
|A09|Spiritual aura|EXISTING|VIS_QUALITY actual portrait aura, facility jade_flow for active field/forest|Honor reduced/off|—|
|A10|Weather ambience|BLOCKED|Weather text in actual c71f9ee2, no effect binding proof|No new weather system|—|
|T01|Panel open|EXISTING|ART05 _art05_reveal_popup .18s/.10 reduced|No layout jump|GS11|
|T02|Panel close|BLOCKED|_clear_popup and native close, separate motion not inspected|Do not delay close|GS11|
|T03|Modal open|EXISTING|_art05_skin_quick_assignment + reveal_popup|Native focus preserved|GS11|
|T04|Modal close|BLOCKED|Native close source, animation not traced|Immediate input|GS11|
|T05|Scene transition|BLOCKED|OneGame scene; no independent transition authored proof|No new scene authority|GS11|
|T06|Map reveal|EXISTING|_set_hunt_presentation_layout, native camera/actual entry|Do not change map unlock|GS11|
|T07|Battle entry|EXISTING|c71f9ee2 actual entry and six-member team|No forced start|GS11|
|T08|Result screen reveal|EXISTING|_open_saved_pve_result / _refresh_v63_boss_panel|Exact result, no false win|GS11|
|F01|Hit confirm|EXISTING|actual native c71f9ee2 163 unique hit receipts|Combat VFX HOLD|—|
|F02|Critical hit|BLOCKED|Damage number visual observed, exact crit-specific consumer not verified|Do not infer from size or color|—|
|F03|Block/parry|BLOCKED|No exact post-reset visual consumer traced|No new mechanics|—|
|F04|Death feedback|EXISTING|actual end frame dead actor and Gục, HP0|No reward until paid receipt|—|
|F05|Boss defeat|EXISTING|_refresh_v63_boss_panel actual outcome and claim authority|No extra Boss effect rollout|GS02|
Totals {"EXISTING":34,"IMPROVE":25,"BLOCKED":30,"HOLD":11}; 100 distinct reference IDs, not 100 fully inspected runtime effects. P0/GS01 priority; only selected pilot implemented.
### Twelve Golden Samples mapping
|GS|Native target|Status|
|---|---|---|
|01 Loot Drop / HUD Reveal|Continuous P0 paid receipt ledger, material and earned equipment; direct deposit, no world pickup|SOURCE CANDIDATE, native visual pending|
|02 Rare/Legendary Reward|Exact eligible finite claim/high-grade gear, no new reward|HOLD standalone; current GS01 accent conditional|
|03 Button/Slot|FG10 selected hover/press, actual action state|Existing bd11b09a candidate, independent run50439396376, not opened|
|04 Upgrade|_r24_forge_action + actual enhancement receipt|HOLD rollout|
|05 Breakthrough/level|Existing manual gate and actual XP progression|HOLD rollout|
|06 Recruitment|Canonical accepted candidate and actual quality|HOLD rollout|
|07 Resource Collection|Actual warehouse delivery and HUD balance|HOLD rollout|
|08 Building/production complete|Existing job terminal, paid receipt|HOLD rollout|
|09 Crafting|Actual Forge/Alchemy output, exact grade and count|HOLD rollout|
|10 Skill/blueprint learned|Existing learned right/receipt|HOLD rollout|
|11 Panel transition|Existing ART05 popup and focus|HOLD rollout|
|12 Milestone|Actual existing milestones only, H04|HOLD new effects/history|
### GS01 actual production and native integration
Original editable independent gold foil 320x96 SVG in godot/art/uiux/imperial_ui02/vfx/gs01_loot_foil.svg blob08d10bb1; original artwork from this batch, no external source. Alpha master (no text/item baked); runtime import raster. Actual base jade_panel.png blob504704cf (center region .36,.37,.28,.26; not stretch decorative edge), lotus_divider.png6091d5cb (trim stem plus whole small rare lotus), gold_wisp.png2966895b, gold_spark.pngee6b796d, exact mapped Imperial UI02 item textures (Yêu Đan/fire_core, wood/herb etc), unmapped hide/gear uses honest category cargo/sword icon, not falsely precise item art. Reuse existing source, no mass atlas, no runtime third-party dependency or new shader; color/tint and independent real texture layers. New editable composition gs01_loot_feed.gd blob38ff62c5, actual base UI hook 3875b6e0 (only _refresh_multicamp_hunt_panel and hide on nonlive layout). Read state.sect.v2_pve_active_runs / actual session.camp_population p0_kill_rewards, generation+slot_id+kill_id. Authentic settlement P0 after stock/XP success, personal_items split, gear deliver to storage, no duplicate transaction. Baseline on new encounter/reopen, same slot monotonic generation (latest ledger cannot recover intermediate overwritten lives; no chronology inference). No world pickup, no finite/Boss claim changes. Queue max12, visible3, .12s spacing, 2.8s normal hold, >=1.2s burst hold, overflow title indicates omitted visual rows only, underlying inventory unchanged, merge within refresh only by resource and same owner, exact IDs stored per row. No reward for NO_DROP, no new Save state, no audio hook. Existing QUALITY full/reduced/off; text stays, animation disabled. Actual candidate row motion: cubic slide 12px/.22s, pulse original wisp .34/.65s, moving independent gold foil/glint .06–.32/.60s, real grade text + lotus rare silhouette only known grade6 schema rank>=3, no generic resource rarity invented; smooth settle when predecessor expires. Readability focus: name/icon/count/ownership at 288px, mouse ignored, lower-left margin (x16 y470 at target); verify actual font, clipping and rare/unknown icon with native footage. No performance claim: 3 visible,12 queue bounds code only; actual draw calls/Web/FPS and input scene transitions unmeasured.
### Exact evidence and scope
31e83908 editable foil; c7510689 native composition; 8c24b937 existing capture; e18020cd initial integration/run50440208522, smoke SUCCESS, native pending when inspected; actual baseline discovered original right-anchor collision before acceptance. Corrected lower-left and smooth burst + exact row provenance f5a3caed/ca69c74e/8f0fdfec/3875b6e0, exact existing run50440631151 in progress. Both runs retained, second justified by actual baseline minimap collision and capture receipt defect, no extra workflow, no unrelated QA. Existing onegame_pve_movie_capture.gd optional observed real paid reveal frames and report IDs; no synthetic rewards or forced drop. Existing pve-video writes actual MP4, no new test pass criterion, zero loot valid and not acceptance. Do not claim same-scene before/after until exact new native capture. No local Godot or complete commercial frame decode; no technical/native/beauty score, no >=85 gate claim. Previous FG10 run50439396376 independent in progress; not GS01. No other GS rollout, gameplay/Save/economy/Combat/LOCK changes, no Codex Cloud/main merge.

## TOTAL GAMEPLAY & COMMERCIAL EXPERIENCE OVERHAUL — Golden Mockup V1 (owner A, 2026-12-20 ICT)

**DESIGN CANDIDATE / OFFLINE MOCKUP RENDERED / NOT NATIVE / OWNER VISUAL REVIEW OPEN.** Owner authorizes overall journey, gameplay/UX/HUD/UI art/Motion/VFX review and unified Golden Mockup 1280×720, not changes to LOCK/HOLD. Inherit existing Intelligent Harness, REF-UI01–08, UI02, ART05, FG10 and GS01–GS12; no additional Studio, Design System, gameplay registry, queue or workflow. Exact read pin bc7558adb16252159bb2b08e63a74f5a892663a3, write base 7b70769aa06eea9f743dbebcd9f3f05352ed8131. Keep one existing gameplay authority, Save v5, ECONOMY FREEZE/LOCK, D16/EQ/+25, P1a LOCK/P1b–P5 HOLD, Q02 earned PARK, Q03 dependencies, Combat RESET and R4+ HOLD. IR01 scope locked in Decision Register (f734c282; CI50518554654); preserve, no replacement. GPR01–07, EC-CON01–09, DC01–12, SM01–08 and their explicit design-only/HOLD conditions retained. No code/runtime changes in this packet. Not an alternative current-state ledger.

### Reuse and evidence
- Read actual `godot/src/presentation/p3_2_landscape_sect.gd` blob c6fbfb676e49658fdb9b4f6907d1a36d409c1af2 and ART05 blob 3267282d5887ed94afc9b01379bb71341fb40734: actual facility, profile, archive, trade, party picker, result/history, field/alchemy/forge, source card/consumer HUD and existing receipt route; source contracts and GPR inventory, not a fresh exhaustive function-by-function runtime audit.
- Reuse [Red Team §14.3–14.7](design/TMB_GAME_DESIGN_RED_TEAM_GOLDEN_GAMEPLAY_R1_R3.md#143-exact-per-realm-inventory), [Bách Nghệ V5 §18](design/TMB_TOTAL_PROFESSION_SKILL_TREE_DESIGN.md#183-implementation-packets-ir01ir10-dependency-dag-not-active-queue), [DC owner selection](design/TMB_TOTAL_DESIGN_DECISION_CONSOLIDATION.md#8-owner-design-selection--2026-12-19-ict). Live R01–R30 landscape profile list verified, including isolated R07–R30 production layouts; art data not a gameplay unlock. Exact prior GPR inventory 30 realms per track, 600 floor coordinates, 510 ordinary gear, 252 techniques, 340 talisman rows (314 enabled,26 HOLD), 275 artifacts, 200 broad species definitions. These are metadata counts, not acquired content or proof of final game.
- Prior GPR risks retained: first R2 earned breakthrough unclosed; repeated gate/XP template and 25/29 R24 region rows one normal ID; no established meaningful R30 ending; R30 anchor references R29 species/loot, static discrepancy routed to PvE owner separately, no fix or activation here. R1 partial earned, R2–3 scoped source/earned open, R4–10/11–20/21–30 design themes HOLD. Scope review New Game/R1: meaningful first worker→actual production→receipt→consumer; R1→R2 prepare actual gate; R2→R3 legitimate new source/consumer; R4–10 specialism, R11–20 coordination/continuity, R21–30 legacy/self-chosen objective only as approved macroband direction. No new rewards, curve or rate tuning.
- Actual historical runtime baseline [CI50522545189](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/50522545189), 6a59ab85, artifact 17324615551, original SHA256 5d18c4e3e979f1d7c7b8c292491095b2505d24cdcb956c903bbcfe34349aa545. Prior review 6 screenshots +24 frames; no active extraction jobs, no actual completion in fixture. Source/stock/refill/BOM correct on observed starter overview, legacy rate/units remain misleading, refinement below fold, crew duplication/empty report space, mine/forest inconsistent art. Ten identical frame pairs after first change per route. Free hunt 1–30, region team max6 (actual picker); no change to these caps or Boss gates. No inferred smoothness/earned receipt from CI PASS.

### Journey decisions and source mapping (not new mechanics)
|Screen(s) in offline packet|Decision and presentation target|Existing owner/source / guard|
|---|---|---|
|01–02 Tông Môn/Đại Điện|Contextual goal, eligible worker and useful project, role vs capacity/upgrade and native blocker|GPR01/05, existing Hall six routes; no tutorial manager or reward|
|03–04 Hồ sơ/Bách Nghệ|Identity, two progression tracks, contextual specialization and current task; 04 is retained IR01 reference|WF/Disciple, IR01 locked; eight roles and 64 references, no personal capability inference|
|05–06 Mỏ/Linh Lâm|Harvest/wait/change source; one source selector, exact units, available stock, next refill, job and refinement consumer together|IR02 native source and Warehouse only; actual admission, one scheduler|
|07 Linh Điền|Eight plots, seed/Qi/care, time vs output vs quality, beneficiary demand|IR03 conditional design layout; do not change plant/seed/tool logic|
|08 Đan Đường|Exact recipe/BOM, grade/substitution tradeoff and actual beneficiary|IR04; 6 authorized substitution routes; no new medicine/odds/cap|
|09/15 Luyện Khí/trang bị|One shared queue, refine/craft/upgrade, selected owner/slot, keep native commands and +25|IR05/EQ/P1a lock; existing 11 slots, Q5/6/tools HOLD; screen15 candidate only|
|10 Kho/Giao thương|Retain vs sell vs lawful dispatch; available/reserved, owner/price/quota/net; pending escrow visible without command|IR08 read scope, IR09 merchant service HOLD, no new store/price/fee|
|11 Tu luyện/Đột phá|Two tracks, real EXP, condition, actual attempt/result/pill; avoid wait-only UI|GPR02/03, Q02 PARK; no XP or gate changes|
|12/16/17 Kỹ năng/Phù Lục/Trận Pháp|Distinct learned/known/design status, charge/trigger/site/term/beneficiary, actual active/passive and outcome|TSS/CF02 design, IR06 conditional; nonstacking, Combat RESET, no new effects|
|13/19 Thế giới/Vạn Vật Chí/chiến báo|30-realm catalogue, source/encounter/earned/used separate; choose lawful goal from actual result|IR07 read-only, Q03 and R4+ HOLD; no new loot/achievement|
|14/18 Đội săn/HUD|Different free/region admission, real HP/Injury/targets/casts/retreat/receipt. 18 geometry blockout intentionally no fake battle|Native picker/results, PvE specialist, no cap changes or simulated combat|
R1–R30 review derives from existing GPR realm table; not a new per-realm specification or 30 authored new quests. All eight roles reviewed against SM and IR dependencies. First vertical slice IR02 only after owner reviews design: actual worker admission→source depletion→job progress→settlement→Warehouse→consumer. Preserve R4+ and existing Q order, no economy earned rerun just for mockup.

### Art direction, HUD and Motion/VFX
Transfer existing reference findings rather than re-search or copy external games: from Justice/Chinese xianxia UI take character/material emphasis; from Genshin/Wuthering Waves take semantic hierarchy, restrained focused state and outcome timing; from management sims take exact dependency, input/output and opportunity cost. Keep Imperial Huyền Ngọc Kim Văn sole design family. One focal illustration, quiet secondary jade, gold selected/one primary action, status text (not color alone), consistent typography, no repeated large ornaments. Native 1280×720 bounds, preserve existing five map dock actions and control contracts; no new navigation runtime authority.
Existing GS event mappings, ART05 Full/Reduced/Off and VFX Handbook P0–P6: prototype timing 0.12–0.24s focus after native selection; 0.45–0.9s receipt accent only after actual settlement, aggregate cargo generic, no fake numeric increment; upgrade/attempt/result distinct; no full-screen bloom obscuring HUD; combat VFX only after separately authorized native event mapping. These durations are proposed visual envelopes, not simulation timing. Separate asset art, layout and motion acceptance. User wants moving evidence, not further cosmetic-only CI rounds. One actual vertical slice then reuse proven modules. 
### Exact editable design packet
Library archive [TMB_Golden_Experience_V1.zip](https://chatgpt.com/library/d/6b1fa897384881918b5fdcdfc4fb905c), `/TONG_MON_BA_DAO/TMB_Golden_Experience_V1.zip`, libfile_f0bbe96564f081919a640af42e21b173, 10,661,435 bytes, SHA256 `f74706202974d9b6496a80c75187f8b0a372c21b3e759f9f88624ff8bbbb47f5`, CRC PASS, 30 files. Self-contained HTML SHA256 `cb55850eff911a81a0c60277ba733c279e1d823d224a8a3ee6fbd1c75b8dc0e9`, 19 actual Chromium 1280×720 PNG mockup views (18 candidate layouts + retained IR01 reference), three contact sheets, exact crop provenance, editable Python generator, render script and 2.4s 30fps motion blockout MP4 + editable generator. HTML arrows navigate; primary actions are design-only. No external image generation; no original game asset replacement. Existing screenshot crops are reference art, not isolated master layers, with possible embedded old UI or scale limitations. HUD18 is a labeled geometry blockout; no actual battle video, full gameplay/Save interaction, settled production or final commercial quality claimed. Primary actions and runtime binding still design-only; no source write outside this design authority, no CI, no main merge. Owner visual selection and focused native implementation remain open.

## Golden Profession V3 — IR03–IR05 expansion (2026-12-20 ICT)

Owner A, reuse Golden Slice V2 and existing production skill, not a new studio. IR02 and basic refinement functional evidence locked as scoped in Decision register, exact CI50647887413 at 2e20eda8; no repeat of those mẻ. Source packets, in order: IR03 937b5d0c (eight retained plot controls, Qi HUD, distinguish frozen environment/current job from future preference, seed and available tool reader); IR04 f353d9ab (native exact requirements_v3, base/catalyst distinction, stock shortfall, grade/alternate catalyst comparison and original recipe control route); IR05 af6bda6f (read-only Q1–Q4 native gear admission quote and personal learned state, precise existing refine/tool selectors, no new orders or eligibility claim). Shared art/HUD fix 5aedc53f (matching parent material raster for refined products, field crop art, localized build row, team vs slots, shortened receipt and burst at actual Forge completion KPI). No new Studio, gameplay owner, Save or activation. Full-data, live admissions, motion and commercial quality not yet re-proven. IR01 exact section parity verified; all LOCK/HOLD preserved.

Golden Profession V3 design-only extension: three offline Chromium 1280×720 layouts (Linh Điền, Luyện Đan, Luyện Khí), editable HTML/Python and source-crop provenance. ZIP Golden_Profession_V3.zip, 1,459,933 bytes, SHA256 1c9cff366faeba4afb72f3aa2b0d30606b51f87fce4c2871218924df2d42eae8, CRC verified. Reuse artifact 17375108937 existing actual screenshot crops and artifact 17373856167 existing held MAP01 master reference only. Native site integration HOLD unchanged. Design BOM examples are reference values, not settled jobs. Art still uses prior painted panels and parent material images; unique refined masters, full mockup parity, and field/alchemy delivery motion acceptance remain open. No CI audit triggered solely to repeat previously accepted extraction or refinement. Next evidence should target the three newly adapted screens and newly admitted jobs, not replay the old golden proof.


## OWNER A — TOTAL UI/UX ART DIRECTION RESET (2026-12-21 ICT)

Owner explicitly selects **TOTAL UI/UX ART DIRECTION RESET** for the existing Tông Môn Bá Đạo Godot 4.7.2 Web game. This supersedes the 2026-12-18/19 proposed Trang Bị Golden Sample as the active pilot for this refoundation only; it does not revoke, reopen or redesign the existing IR01 profile presentation lock or any functional LOCK.

**Authorization / status:** OWNER_AUTHORIZED_IMPLEMENTATION_SCOPE / SOURCE_CANDIDATE / RUNTIME_VISUAL_ACCEPTANCE_OPEN. This is direct production in the existing native ART05 + Imperial UI02 path, not a mockup exercise.

### One visual language

Imperial UI02 Huyền Ngọc Kim Văn remains the sole design family. Standardize dark jade, warm ivory/parchment, antique gold and restrained cinnabar; use the existing painted raster materials, iconography, typography and native controls. Reduce repeated ornamental frames and competing outlines. Use one clear focal decision, readable information hierarchy, stable navigation rails, meaningful selected/hover/pressed/focus/disabled states, exact values and progressive disclosure. Preserve 1280×720 landscape, existing scene geometry and actual command/data ownership. No second global Design System or new Studio.

### Authorized production order

1. Audit existing UI/UX source and runtime evidence across the game.
2. Unify the existing shared material, surface, typography, button and navigation grammar.
3. Rebuild Global HUD and Navigation within existing bounds.
4. Use **Luyện Đan / Alchemy Hall** as the Golden Pilot: recipe, ingredients, actual production jobs, worker state, output and primary action in one coherent workspace.
5. Transfer the same system to **Linh Thực / Spirit Field** and **Luyện Khí / Forge**.
6. Apply the shared grammar to disciple, cultivation, warehouse, facility and management screens while preserving already accepted and locked content.
7. Verify actual 1280×720 Godot Web rendering and real existing interactions; distinguish source candidate, parser/import, browser behavior, visual evidence and owner art acceptance.

### Exact source candidate

Owner-authorized source commit `9f55fe8a60f8b8c77feef4993129170764d4e7e5` changes only:
- `godot/src/presentation/uiux/imperial_ui02_skin.gd`: shared palette/material tokens, reusable surface styles, navigation and action-button states, HUD resource semantics.
- `godot/src/presentation/uiux/sect_ui_theme_v1.gd`: align shared panel/button material and text palette to Imperial UI02.
- `godot/src/presentation/art05_onegame_cinematic_ui.gd`: Global HUD/navigation polish, Alchemy Golden Pilot split workspace and truthful empty states, Forge work/stock split, shared facility card/crew treatment.

Field, disciple, cultivation, warehouse and other management views inherit the common theme/navigation changes; this source batch does **not** claim every one of those screens has received a bespoke layout rebuild. Preserve FG10 profile art, IR01 presentation lock, P1a functional lock and all original command bindings.

### Exact evidence and current blocker

Existing non-publishing workflow run [50738383338](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/50738383338) is tied to the exact source commit. The canonical smoke job passed, including the shared-foundation parser preflight and Save/Warehouse smoke. The push route did not run the full Godot project import. The reusable Web build stopped before export at the exact CI252 Save restore: pinned artifact ID `15999731282` is unavailable and GitHub Actions `TMB_ARCHIVE_DRIVE_AUTH` is empty. Consequently `_site/play/index.pck` was never produced and both UI capture steps failed their build precondition; **there are no new Web runtime screenshots or interaction PASS from this run**.

The exact private Drive archive was recovered locally and independently verified: ZIP SHA256 `9dbe64f37cc3dd2e8ea1c69c7d86cc4e417cff71d461eff794eee75539d3c8c7`; contained `qa_r24_earned_late_game_one_save.json` SHA256 `fa7c84a3b98217ae968ccbdc9163ee2542c85f69958c9294bd76cc2edf713ef2`. A same-named but different artifact with inner SHA256 `7084602cf021b6b38ab14259bf10c07545844d7f7a03d89df8b406809d069e06` was rejected. Local checksum verification is not a GitHub Actions restore or runtime acceptance.

### Next permitted gate

Configure the existing GitHub Actions repository secret `TMB_ARCHIVE_DRIVE_AUTH` with valid, least-privilege Google Drive OAuth refresh credentials and the private `TMB_DURABLE_SOURCE_MAP_R3.private.json` map reference; do not paste credentials into chat or expose the Save publicly. Then rerun the existing non-publishing `[web-playtest] [ux-audit] [imperial-rich-ui]` route on the exact source SHA. Do not change the expected checksum, substitute another Save, bypass the restore gate, add a workflow/Studio, create mockup V5, alter gameplay/Save/Economy/VFX HOLDs, or merge main. Owner visual acceptance remains OPEN until actual runtime images and interactions are reviewed.

## Owner-selected Celestial Jade — Thiên Ngọc Tiên Cảnh CJ01 (25/12/2026)
Owner explicitly prefers concept 1 (image(20261225-082445).webp); authorizes art production, not acceptance of AI data or replacement of Imperial LOCK. Light teal jade, ivory, soft cloud gold, magnolia, graceful title, gold functional glyphs, luminous item CG, compact windows. Master [Drive ZIP](https://drive.google.com/file/d/1I-1OYsZoc7GG255fKbgv96kKjcPgHGdR/view?usp=drivesdk), SHA256 ca26b509a78fb9f9d199bd6d25a3728c8fb496ea1fc2007866e05a21b511bba8, 3,561,931 bytes exact verified. 16 RGBA crops; 11 candidate textures transported with matching Git blob SHA1; five withheld for alpha cleanup (header, magnolia, portrait frame, hover glow, selected tab). See source_art/uiux/celestial_jade_r1/manifest.json; full extraction/crop/hash manifest and script in ZIP. No baked text or state. Existing item art and portraits remain. CJ01 uses existing ART05 review flag celestial -> Neo layout, separate 9-slice textures and native controls, local tooltip theme, normal/pressed/disabled art and derived hover/selected; Noto Serif title, not custom calligraphy. Deep facility stays dedicated; quick compact candidate retained. No scene/gameplay/Save/map changes or approved art replacement. Native 1280x720/Web visual approval OPEN; archive gate unchanged. No expansion before owner review.

## CJ02 Living UI Master — 25/12/2026, source candidate
Owner authorized broad presentation creativity, retaining Celestial Jade and compact content proportional UX. Exact prior CJ01 CI51756542276 smoke SUCCESS. R2 private Drive ZIP id 19UypY8v6ujOS7IJURTlPY7pkn_rlNCKB SHA256 1381d4b89a8cfac5cfc14d3193a4ae4f0a5314f7836f715fbcd81e33a8581ff1 (3,805,668 bytes, verified). Five source-alpha reworked PNGs, 9-slice preview at four sizes, local Vietnamese cmap audition for Noto Serif Italic/Bold, Noto Sans, Inter (checked Vietnamese characters all present); Noto upstream OFL-1.1 https://github.com/notofonts/latin-greek-cyrillic. Keep actual bundled Noto roles until exact repo font audit and lettering decision; no font binaries added. R2 includes original synthesized jade_select.wav as audition only; not bound to native audio settings. Exact asset data/receipt in source_art/uiux/celestial_jade_r2/manifest.json. CJ02 extends existing ART05 celestial debug path: true hover/selected rasters, fixed-size magnolia, real portrait ring, reusable native Theme for inputs/scroll/slider/progress/popup/dropdown, local tooltip theme; four narrow shader strips track actual panel dimensions with mouse ignore, visibility and current effects/reduced-motion settings, no full-window shader. Native hover state and existing motion reused. Header asset staged but not bound; no new user-facing game features. Rarity mapping, complete custom icons, unique CG items, lettering, cursor/drag-drop/notifications/loading, sound binding and deeper motion remain open. No fake runtime approval. Existing fullscreen deep layout retained per product contract, existing compact routes kept. No gameplay/Save/map/LOCK change or archive bypass. Native capture/owner acceptance outstanding.


## CJ03 PREMIUM VISUAL FACTORY — Celestial Jade R3 (25/12/2026)

Owner-selected concept 1, Nghịch Thủy Hàn thanh thoát / Celestial Jade, is the creative authority. Golden Pilot is Luyện Đan only; no rollout to other facilities, global HUD, or other screens before owner visual acceptance.

**Editable master:** [TMB_Celestial_Jade_R3_Master.zip](https://drive.google.com/file/d/1SLSyKFuacNWmS2lI7W4cG4Mf89y_K7RC/view?usp=drivesdk), 5,543,136 bytes, SHA-256 `5c2f4337caa2ad1fbd62ff20085f1f8f4c7c9831674ff60609106eb36d5e57c0`. [Drive folder](https://drive.google.com/drive/folders/15LNQGs5ZZsMzHRBwKGKJWYdFejgVgEOr). The archive contains the immutable CJ02 R2 parent ZIP plus 29 CJ03 files; its internal manifest records per-file hashes.

**Previews:** [Owner reference + editable asset board](https://drive.google.com/file/d/11bJ5djX4V9ydAAiMpwyshkYYPJaLnMZ-/view?usp=drivesdk), [Luyện Đan composition study](https://drive.google.com/file/d/1DObjZ4bzF-RtbwVSAU-g6Tu119bwNLMd/view?usp=drivesdk), [adaptive 9-slice preview](https://drive.google.com/file/d/1hPwN7PwPJwboHvm3-flXEKJWXZCQLI5O/view?usp=drivesdk). These are design/asset previews, not Godot runtime captures.

**Production contents:** adaptive title plate with empty center for live Vietnamese text; 9-slice frame overlay with fixed corners; eight-piece ornament library; Q1–Q4 alchemy quality frame candidates; eight missing-resource vector fallbacks; two local shaders (`Linh Vân`, `Ngọc Quang`); original procedural sound source and three WAV auditions; material tokens; component matrix; motion and XS/S/M/L/XL browser-window specification. Existing CJ02 Lưu Quang shader/theme remains the shared base. No new Studio/Harness/controller.

**CG provenance:** no new CG image was generated in this turn because the image-generation service returned an error; it was not retried. Existing owner-attached Imperial UI02 CG resource crops remain the preferred CG library, with exact path/SHA mapping in `cj03_item_art_registry.json`. New frame/ornament/fallback assets are editable SVG vector, explicitly not CG. Do not label these vector assets as new CG.

**Registry semantics:** `medicine.json` contains 48 candidate recipe records with quality values Q1–Q4; the visual frames do not imply active recipes or change output. The 11 `materials.json` rows are registered source records, not proof of current inventory. Equipment quality `pham/tinh/thuong` remains separate from 12 gear grade/level names; disciple quality remains the existing `SectQualityVisual` five-value mapping. No gameplay or economy change.

**Typography:** local cmap audit passed the tested Vietnamese extended Latin and digits for Noto Serif Italic/Bold and Noto Sans Regular/Bold. Noto Project SIL OFL 1.1; font binaries are not bundled or runtime-loaded, and bespoke Vietnamese brush lettering remains open. Inter is not selected.

**Sound:** `jade_select`, `jade_confirm`, `jade_invalid` are original synthesized 44.1 kHz mono 16-bit WAV candidates with GDScript generator and provenance; not bound to the game until the existing SFX bus/settings are inspected.

**Gate:** source pack only. The existing private CI252 restore still requires `TMB_ARCHIVE_DRIVE_AUTH`; no bypass, alternate Save, new workflow, or new CI run. No Godot runtime/Web build was available in this turn. No native video, shader performance claim, or owner visual acceptance is claimed. No gameplay, Save, economy, map, command, master LOCK, or main-branch changes.

## CJ06 Native Component-First — owner approved production method (25/12/2026)
Preserve Celestial Jade concept 1 and current locked presentation. Stop fixed full-screen Python composition as production evidence. Use actual raster pieces, Godot Theme variations, independent ornaments and existing controllers. CJ06 asset board at 1x and source are component candidates only. Existing CJ02 script supplies pixel-density button/tab/tooltip, large/compact panel roles, exact material raster mapping, native Unicode title and Q labels, corner-clearance edge motion. No new engine or studio. Native existing scene review must verify fit, typography, actual state and input at 1280x720 and resized controls, plus real motion when permitted. Owner approval separately required before assembling or replacing a master. Keep 5 pill source candidates outside runtime, Q styling presentation-only, don't map medicine Q to disciple quality. See source_art/uiux/celestial_jade_native/manifest.json and [master](https://drive.google.com/file/d/1IT-eC3e6aqC1raIQQvIZu5jDkcvMa-Z8/view). Existing canonical restoration and Visual Sync gate unchanged.

## CJ08 Professional UI Art Pipeline — 25/12/2026
Reuse real painted raster from owner selected Celestial Jade and Song48, not full-screen mockup. 24 PNG source candidates: split jade pigment and painted cloud/gold trim from exact CJ06 raster, 112px transparent painted quality rim, independent higher-resolution magnolia, two static Vietnamese title outline artworks, 18 exact-ID pill artwork derivatives (2 legacy ResourceRegistry and 16 MedicineCatalogueV2 R01 Q1–Q4). The two editable OpenRaster frame layers preserve original painted edges and separate interior alpha; fixed 9-slice margins unchanged. Static lettering is Noto Serif Display SemiBold Italic glyph outline composition, exact NFC and cmap, not a new commissioned brush font. Great Vibes/Dancing Script metadata confirms Vietnamese support but source download unavailable; no font binaries added. ImageGen failed, no new CG generated; no Blender/Krita executable, OpenRaster and SVG editable source compatible with Krita/Inkscape. Existing CJ06 button/tab assets retained rather than gratuitous recolor. Art inspection board is 1x component/86px pill audition, not runtime. Exact registry sources MedicineCatalogueV2 blob44a93e0f85d124fecbfa289c26dc51e96aaeceb5 and ResourceRegistry blobf52241dedf04bb8638df416e273c8867a2667f0b; rendering only existing output IDs, no recipe or grade activation. Native isolated Celestial path uses split 9-slice body/trim, fixed title only when actual text matches, fallback native label otherwise, exact output parse supplies quality rim. All shared review art hidden/reset on exit. No new default layout, Studio or framework. Master [Drive](https://drive.google.com/file/d/1SAUfJkoGobp1orhrooqY2tQ-KJXHbvQq/view) SHA256 ebfea539d9f1a7dcb430786756ccceedc6bd406c179735a3cc4e8f5f4b90e995; source_art/uiux/celestial_jade_cj08/manifest.json. Actual Godot compile and visual acceptance pending; previous OAuth HTTP_401_invalid_client unchanged. No release/gameplay/Save/map/LOCK changes.

**CJ09.0 Unified Typography correction (26/12/2026):** owner identified inconsistent per-title lettering images. Stop generating PNGs per heading. CJ08 exact CI51813448307 smoke PASS. Intake 77b925c484ba383b822abdc6273a1a9cb0a10b71. Disable both CJ08 static title artwork selectors in native Celestial debug; preserve existing PNG masters as review-only. Restore native Unicode Label and existing SECT_UI_THEME title role, retain shared body/strong roles. Candidate shared display font audition: Charm (https://github.com/google/fonts/blob/main/ofl/charm/METADATA.pb), Great Vibes (https://github.com/google/fonts/blob/main/ofl/greatvibes/METADATA.pb), Dancing Script (https://github.com/google/fonts/blob/main/ofl/dancingscript/METADATA.pb); metadata includes Vietnamese; verify actual font file coverage, mark shaping, consistent same-size heading rendering, license/provenance and deterministic bundled offline Web before selection. No font binary acquired or shared, no font master locked, current Noto Serif title temporary. Do not apply script face to body/tooltip/numeric UI. Test Luyện Đan, Luyện Khí, Đệ tử, Tàng Kinh Các, Công pháp, Nhiệm vụ, Bất Chu Sơn, all Vietnamese tone combinations and Đ/đ; use one shared heading face at each semantic level, no title-dependent imagery or arbitrary stretching. No new framework, assets, gameplay/Save/map/master LOCK, release rollout or main merge. Ordinary smoke pending; actual native visual acceptance remains blocked by prior archive OAuth invalid_client until verified recovery.

**CJ09 Unified Font System (26/12/2026):** intake 3771db467a580f314a75b58cde5b735d148af2e9; exact CJ09.0 CI51860489825 smoke PASS, CJ08 master unchanged and SHA verified. Audited actual upstream TTF cmap bytes and OFL notices for eight fonts (Charm Bold, Srisakdi Bold, Great Vibes, Dancing Script, Italianno, Allura, Pattaya, Pacifico) at exact google/fonts revision ba5b6e57f9ba58c967fbe54dafb5eaa12fcc77c9; all 196 NFC sample chars and eight combining marks present, all GPOS kern/mark, seven mkmk. Features alone do not establish visual shaping. Local DNS unavailable for upstream file download; local Noto Serif Bold RAQM baseline rendered 20 representative game labels at 24/32/44px (60 samples, 0 overflow, NFC/NFD advance delta 0); not one of eight candidate renders. Manifest and reproducible audition script in tools/ui; exact pinned binary and license verification, 480 candidate samples, RAQM and metric report; explicit one-off font art step in existing smoke workflow [cj09-font-audition], no new workflow or game harness, no map or Save used by font review. Provisional Charm Bold display role in SECT_UI_THEME, only existing Celestial debug header requests it; Noto Serif fallback, dynamic Unicode labels, body/strong and release unchanged. Optional stage flag TMB_CJ09_FONT_CANDIDATE=charm uses exact Git blob verification at build time, not runtime network; existing native capture explicit [cj09-display] + [cj06-native] selection, canonical archive gates unchanged. No font binaries committed or delivered. [Source and baseline archive](https://drive.google.com/file/d/1_zydXXYvAOgzOTDXpkRi779lMHUNKjJ9/view) 267814 bytes SHA256 2023b190730ab764556588d20d59996b7ac43a04a86d620c2850560d1b50d368 verified. Eight actual boards and Godot visual review pending; no font LOCK, no asset/master overwrite, gameplay/Save/map/release change, no merge.

**CJ09.1 FONT VISUAL COMPETITION (26/12/2026):** intake cf565665cafe19e5218d49bae0d75ba5c20f98f2; exact CI51861551984 job160337477724 PASS font audition, strict Godot import, foundation parser and canonical warehouse/save smoke. Recovered artifact17877947663 at e2ec76a6d5e3dd6086228e777250512a2fa3a938, ZIP SHA256 cfd83d9bf10f7f3ef1b03df9128f3fb6126f1ac066fe1ac73555c40f8b8d796a, CRC and all internal SHA256SUMS verified. Actual RAQM/FreeType/HarfBuzz eight faces × 20 titles × 3 sizes = 480 samples; no missing checked NFC chars or combining marks, zero overflow in audition columns (365x75 px), zero NFC/NFD advance delta. Kerning toggles change 60 Charm, 0 Srisakdi, 33 Great Vibes, 45 Dancing Script, 0 Italianno, 9 Allura, 0 Pattaya, 36 Pacifico samples; zero difference is not proof of absent kerning. Inspected eight 44px contact crops and full three finalist boards. Shortlist A Charm Bold (clear strong marks, compact, closest to art direction among candidates), B Srisakdi Bold (decorated capitals reduce small-size readability), C Dancing Script weight600 (soft cursive, lighter). Charm provisional shared display role and existing Celestial-only binding verified unchanged; added exact SHA256 from audition to opt-in build staging, no runtime font network. Font choice awaits owner, no LOCK; native fit/shaping/Web packaging not verified by raster audition. Full evidence [Drive](https://drive.google.com/file/d/1ZunMRQZphvVDZhJb3GYWmkRAhvuE_5yf/view) 2,901,763 bytes SHA256 7744c2983a477d72f9f2974c96069dfffc084c17206f1d2fd089e6eab1cfa9a3, includes eight original boards, metrics/licenses, 2 exact-pixel comparison boards and manifest, no font binaries. Parent CJ09 master preserved. No duplicate CI initiated (manifest, staging checksum and docs only; new staging checksum not executed in native capture yet). OAuth gate unchanged. No gameplay/Save/map/master LOCK, no rollout, no merge.

**CJ10 Charm Typography & Premium Ornament (26/12/2026):** intake 2f33fb9641f268e75eca43c15474905972e980a5; owner explicitly selected Charm Bold display identity, exact CJ09.1 audition CI51861551984 artifact17877947663 and review Drive SHA verified. Keep Noto secondary/body/strong; semantic display 32px window/44px hall, only existing Celestial debug window calls shared display (44px reserved, not yet bound). Existing exact build-time Charm staging unchanged apart from approval comment, no font binary committed and no runtime network. Recovered CJ02 painted header from exact R2 master, three independent raster pieces 80×76 flower cap (original flower integrated into fixed left cap), 45×76 jade center, 55×76 cloud cap. Five actual raster width inspections 240/320/440/620/900 ×76 preserve cap pixels, no lettering baked; source OpenRaster three layers, optional standalone magnolia and cloud corner editable, inherited CJ08 two-layer frame unchanged. Header reuses existing CJ02/ART05 debug path; native label measured at 32px, header width fits text, nonintercepting ornaments, caption moves beside if fits, fallback retains previous layout when insufficient room, restores positions on exit. Compact frame now guards minimum large-frame size before selecting 9-slice; no new global layout or controller. 3 Git blobs verified; [editable master](https://drive.google.com/file/d/1aeL3UlyTr3ktFq3YPYJrfv4LHufWAyG2/view) SHA256 7f9c5f134d8786824721075e975f8c4352bd8d10b717a6850c962a442ee0e854, 15 files CRC clean; [1x component board](https://drive.google.com/file/d/1quTkbOk2xrRIsL_kZ3gF-b6jQTgnaO56/view) not native screenshot. Artwork is source-derived (not newly painted CG), independent cloud/magnolia editable-only. Native fit/shaping/input, offline Web packaging and owner visual acceptance OPEN, no duplicate tagged render, OAuth gate unchanged. Ordinary push smoke only. No gameplay/Save/map/master LOCK change, no rollout, no new Studio/framework, no merge. Manifest source_art/uiux/celestial_jade_cj10/manifest.json.

**CJ11 Universal Multi-Style UI Architecture (26/12/2026):** intake 370bd5cd3c893382b98d696bbfb8147259b7814d; CJ10 CI51877678599 smoke PASS, parent master exact checksum verified. Existing CJ02 helper remains the single component implementation. New native Godot Resource script ui_art_profile.gd and two .tres data packs celestial_jade/imperial_reference contain 12 module contracts. Actual consumers: shared font paths/sizes, palettes, texture/slice/content margins, large/compact shell, header cap geometry and layout, button/tab states and focus, icon paths, exact item-ID mappings and Q display, edge shader profile and reduced-motion host setting. Cache isolation per profile/path/font; no global mutable style selection. Celestial uses original CJ06/CJ08/CJ10 raster assets and Charm Bold; Imperial uses existing painted jade/parchment panels, gold button, flat navigation, gold corner, Noto Serif display and no celestial edge shader; not a recolor. Debug-only existing alchemy host selection TMB_ALCHEMY_UI_DIRECTION=imperial_profile (same Neo layout); celestial selector unchanged. Ordinary/default/release route unchanged. HUD/audio remain host-owned with explicit deferred status; motion edge-only; general layout outside header and scoped geometry remains host-owned. Not a finished universal all-screen switch. Profile source contract checked offline (12 modules, distinct sources/geometry); existing asset directories verified. Actual Godot compile and profile switch visual/behavior remain OPEN; no new harness/workflow, no tagged archive-dependent CI until auth restored. [Profile source master](https://drive.google.com/file/d/13ysJTNx9mVik7Rp1P6O28bKFLIFod-fK/view) 9721 bytes, SHA256 4398fbd285318c057486e5427582ab5e5b5dacdcfe6efbdd89acad85dceb83c5 verified; references original immutable artwork, no duplicate asset or font files. No gameplay/Save/map/master LOCK edits, no rollout, no merge. source_art/uiux/cj11_multi_style/manifest.json.

**CJ12 Universal UI Component Factory (26/12/2026):** intake f05cc105a9e9ca1d536eb84514f62c1a26234261; parent CJ11 CI51879250583 job160395964333 strict import FAIL: ART05 could not preload CJ02, dependent painted_header/native inference errors; original inner parser cause not exposed in log. Recovery: lazy typed ResourceLoader for profile files, explicit typed variables and cache key scope; add direct CJ02 compile to existing parser preflight for precise diagnostic, no new workflow/harness. Fix is a source candidate, not verified until new CI. Extended both 12-module profiles with component roles, HUD metric appearance, item slot and portrait geometry, progress/scroll/dropdown/toggle style states, motion, size families XS/S/M/L/XL and audio policy. Connected real existing alchemy debug host to metric HUD, item slot, portrait, progress, content cards, reversible scrollbars, roster search/toggle, popup motion, content-fit assignment. Dropdown Theme and other layout families ready as source contracts only, not migrated into warehouse/combat/global HUD. Original CJ02 0.36s selection WAV (verified parent archive and Git blob) is opt-in debug only TMB_UI_AUDIO=1, no default playback; Imperial silent unless separately authored/approved. Keep actual inputs/signals/values, Charm Bold and original raster; no fake artwork or font binary. [Profile/source-data master](https://drive.google.com/file/d/1tXCXTvkHnSJG98vN9P1uSLNfwf28jJY8/view) 34304 bytes SHA256 e317485b546fae31bf92fd30083e40e22bbe9f437af2669f9f064f2707525f67, original audio, profiles, manifest/rebuild script. Existing helper/host source is on PR72, not duplicated in the profile ZIP. No native screenshot or Web acceptance; archive OAuth gate unchanged. No gameplay/Save/map/master LOCK change, no rollout, no merge.
