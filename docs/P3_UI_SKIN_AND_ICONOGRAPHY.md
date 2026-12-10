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
