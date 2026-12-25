# P3 — UI/UX Reference Audit: Ta Làm Tông Sư Trong Tiên Môn

Date: 2026-10-01
Status: RESEARCH NOTE / STRUCTURAL REFERENCE ONLY

Mục tiêu: ghi lại **pattern UX quan sát được** để P3 không dựa vào trí nhớ rời rạc.

Không copy asset, logo, text, icon, map art hoặc character art. Chỉ học cách phân tầng thông tin và thao tác.

## Nguồn tham khảo công khai đã xem

- Google Play / App Store listing của `Ta Làm Tông Sư Trong Tiên Môn` (Vision Game, package `com.vnzqzs.and`).
- AFKMobile review với ảnh màn Đệ Tử.
- Quantrimang screenshot màn Tông Môn.
- Phụ Nữ Thủ Đô promotional screenshot màn Ủy Thác/Sổ nhiệm vụ.
- LDPlayer promotional screenshot màn Phá Cảnh.
- BlueStacks beginner guide về loop công trình, nhân sự và nhiệm vụ chính.

Các nguồn này chỉ dùng để audit hierarchy; implementation phải dùng art gốc.

---

# 1. Màn Tông Môn

Quan sát chính:

- Landscape.
- Map chiếm gần như toàn bộ nền.
- HUD nằm sát viền thay vì dựng một dashboard lớn.
- Top bar rất mỏng: thông tin tông môn/cấp ở giữa hoặc gần giữa; tài nguyên ở góc/phía phải.
- Left rail chứa chapter/task theo dạng các nhãn ngắn.
- Nút xây dựng nằm sát góc dưới/phải.
- Công trình nằm trực tiếp trên map và có tên/bubble gắn lên công trình.
- Các resource/action bubble nổi ngay trong không gian map.
- Palette map khá nhạt/giấy, để icon hành động và công trình nổi hơn.

### Áp dụng cho Tông Môn Bá Đạo

Giữ:

- map-first;
- HUD edge-based;
- task rail;
- trực tiếp bấm công trình;
- bubble actionable;
- xây dựng là nút nổi cạnh map.

Thay đổi:

- art bớt chibi;
- công trình cũ/khí chất hơn;
- palette xanh xám + vàng đồng + giấy ngà;
- nhân vật map nhỏ nhưng tỷ lệ người rõ hơn.

---

# 2. Màn Đệ Tử

Quan sát chính từ screenshot công khai:

- roster portrait **dọc bên trái**;
- character art lớn ở trung tâm;
- tên + trạng thái/cảnh giới gần phía trên character;
- detail/progression panel nằm bên phải;
- hàng icon/tab hình tròn nằm dọc khu vực dưới character;
- panel toàn màn dùng nền giấy/parchment, không phải card UI hiện đại;
- rarity/quality được biểu đạt mạnh bằng khung và biểu tượng hơn là bảng số.

### Áp dụng

P3.1/P3.2 disciple screen dùng:

- left roster;
- center character showcase;
- right compact detail;
- lower tabs;
- quick orders gần detail nhưng không phủ character art.

Riêng game mình cần thêm vì simulation sâu hơn:

- Huyết Mạch;
- Thể Chất;
- 6 foundation;
- current action;
- direct command;
- nghề/nhóm;
- relation/memory tab.

Không được đưa tất cả thành text một lần. Default detail chỉ tóm tắt; tab mở sâu.

---

# 3. Popup Ủy Thác / Sổ nhiệm vụ

Quan sát:

- popup dạng cuộn giấy lớn ở trung tâm;
- map/gameplay tối phía sau;
- mỗi row có hình nhỏ bên trái;
- tên/cấp/progress ở giữa;
- action button màu cam/son ở phải;
- notification dot gắn trực tiếp row;
- có action hàng loạt như nhận nhanh/tăng tốc;
- mascot/speech bubble dùng để giải thích ngắn, không biến thành tutorial chữ dài.

### Áp dụng

Popup production/building list của mình nên dùng row pattern:

`icon -> tên/cấp -> progress/input/output -> action`

Mass action khi có nhiều row:

- Thu tất cả;
- Phân công nhanh;
- Nâng cấp nhanh nếu hợp lệ;
- không buộc người chơi bấm từng row khi tông môn lớn.

---

# 4. Màn Phá Cảnh

Quan sát:

- character/VFX chiếm thị giác chính;
- lựa chọn nâng thuộc tính/skill đặt quanh vùng trung tâm;
- một nút hành động chính rất nổi (`Bắt đầu...`);
- stat bonus hiển thị bằng icon + % lớn;
- không trình bày như bảng xác suất khô.

### Áp dụng

Khi làm Breakthrough UI sau này:

- giữ simulation xác suất thật;
- visual hóa nguồn bonus bằng icon/tag;
- nút `Đột phá` là primary action rõ;
- rủi ro, HP/stamina, failure consequence phải nhìn thấy trước khi bấm;
- không che giấu xác suất nếu game mình có thể tính được.

---

# 5. Interaction density

Reference có nhiều chức năng nhưng không mở tất cả trên mặt map.

Pattern:

1. map;
2. compact HUD;
3. notification/bubble;
4. popup;
5. tabs/secondary details.

Đây là hierarchy canonical cho game mình.

Không dùng:

- sidebar desktop cố định rộng;
- nhiều panel ngang nhau cùng mở;
- một màn có 30 số liệu text nhỏ;
- button lồng 3–4 cấp menu cho action thường xuyên.

---

# 6. Management loop quan sát được

Nguồn công khai mô tả loop:

- xây/khai thác;
- phân đệ tử vào hoạt động hậu cần;
- luyện đan/công trình tạo tài nguyên;
- nâng cấp tông môn;
- thu nhận/nuôi đệ tử;
- thám hiểm/chiến đấu.

Điểm đáng học cho UX:

- người chơi điều hành qua **map + người**, không qua spreadsheet;
- production state hiện tại phải nhìn thấy tại nơi nó xảy ra;
- nhiệm vụ đầu game dẫn player tới đúng công trình/chức năng.

Tông Môn Bá Đạo khác ở chỗ AI đệ tử sâu hơn; UI phải thể hiện `đang làm gì và vì sao`, không chỉ `đã được phân vào đâu`.

---

# 7. Canon decision cho P3

- UX structural reference: gần reference.
- Art: original.
- Mobile: landscape.
- Base: 1280×720.
- Map is the home screen.
- Direct manipulation first: tap building/tap disciple.
- Parchment overlay instead of navigation-away for routine management.
- Roster vertical left on disciple screen.
- Detail tabs instead of one giant character sheet.
- Quick actions use real simulation authority.
- Red dots only for actionable/new content; không spam chấm đỏ mọi nơi.
- When scale grows, mass actions/templates are mandatory.

## 8. G1 creative direction — sect-first reference, 25/12/2026 ICT (candidate only)

Scope: compare one actual IR04 alchemy screen, same canonical state, commands, scene and 1280x720; no new artwork or system. Preserve historical IR01/FG10/P1a and Imperial UI02 master. Latest owner asks to prioritize xianxia/sect management rather than merely character-centric ARPG. Exact title “Tiên Môn Ẩn Thế” not identified by public search or project context; do not silently rename it to 最强祖师.

| Reference | Observed/relevant design | Independent adaptation |
|---|---|---|
| [最强祖师 official listing](https://apps.apple.com/cn/app/%E6%9C%80%E5%BC%BA%E7%A5%96%E5%B8%88/id6468993345), [actual alchemy screenshots](https://shouyou.3dmgame.com/gl/526630.html) | Furnace, assigned disciple, order queue, recipe + material icons and amounts | Core UX: worker, current batch and recipe separated, no generic dashboard |
| [山门与幻境](https://store.steampowered.com/app/1963040/The_Lost_Village/), [developer building screenshot](https://steamcommunity.com/games/1963040/announcements/detail/4151826831546878939?l=schinese) | Contextual building panel over world | Map-first, defer final HUD until new world master |
| [了不起的修仙模拟器](https://store.steampowered.com/app/955900/Amazing_Cultivation_Simulator/) | Sect simulation and rich cultivation data | Progressive detail; no wall of numbers |
| [觅长生 alchemy screenshot](https://steamdb.info/app/1189490/screenshots/) | Central furnace, ingredients surrounding focal subject | Use own large art, semantic material slots |
| [一念逍遥 alchemy screenshot](https://www.taptap.cn/moment/311797041674061874) | Ink painting, restrained controls, distinct ingredient icons | Ivory/ink variation, avoid mobile vertical layout |
| [鬼谷八荒 alchemy](https://www.gamersky.com/handbook/202103/1369386.shtml) | Recipe and alchemy identity | Learn icon semantics, not minigame mechanics |
| [鸣潮 synthesis screenshot](https://www.sportskeeda.com/esports/wuthering-waves-synthesizer-guide-how-synthesize-materials-potions-items) | Strong selected item and concise materials | Restrained modern hierarchy; no sci-fi visual language |
| [逆水寒 medicine UI](https://www.9game.cn/nishuihan1/8669848.html) | Recipe list, ingredients, profession information | Contextual recipe chooser, not a new command |

Read the existing private ZQZS-Source-Knowledge README, SYSTEM_INDEX, SOURCE_TO_GODOT_MAP and SOURCE_EVIDENCE_POLICY. Client metadata/preview is not server authority. Existing P3 structural reference stays; no third-party graphics copied into runtime.

Three native review candidates in the existing ART05 controller, with the same real state/registry and callbacks. **A Imperial** = exact current IR04 baseline dark jade, recipe left/activity right. **B Celestial Ink** = existing painted parchment product header above two columns, serif title, ink text, same real recipe button. **C Modern Xianxia** = quieter borderless jade hero, larger actual pill art and title, expanded recipe rail, subdued live job header. Provisional preference C using sect-first UX; not visual acceptance. Explicit debug-only environment TMB_ALCHEMY_UI_DIRECTION=imperial|ink|modern; unset/invalid/release retains existing IR04; no player setting, new scene, pipeline or Save field. No new art creation or master replacement. Existing current visual_sync remains blocked; isolated candidate source only. Exact native Starter/MAX capture and recipe click comparison required before selecting a master. No invented scores, no new CI while archive authorization blocker persists. Do not use legacy map to accept HUD.

## 9. Neo Celestial / content-proportionate UI and PK reference — 25/12/2026 (candidate)

Owner correction: modern xianxia rather than gold-framed mobile-era panels; avoid oversize windows when little information; study Võ Lâm II and Kiếm Thế PK presentation. Sources: [VLTK II interface](https://volam2.vnggames.com/tin-tuc/tinh-nang/hinh-anh-giao-dien-moi-cua-vltk-ii.html), [combat](https://volam2.vnggames.com/cam-nang/co-ban/giao-dau.html), [Kiếm Thế interface](https://kiemthe.zing.vn/cam-nang-2/tan-thu/giao-dien-co-ban.html), [hotkeys](https://kiemthe.vnggames.com/cam-nang-2/tan-thu/phim-tat-thuong-dung.html), [VLTK II PK screenshots](https://thanhnien.vn/game-thu-vo-lam-truyen-ky-ii-thoi-tuoi-tre-day-tam-huyet-voi-game-1851140968.htm), [Kiếm Thế PK screenshots](https://thanhnien.vn/game-thu-kiem-the-song-lai-thoi-thanh-xuan-cung-may-chu-2009-song-long-tinh-kiem-1851481942.htm), [Nghịch Thủy Hàn HUD review](https://www.taptap.cn/moment/427080159917509798). Learn edge HUD, compact hotkeys/status, buffs/tooltips and readable actor selection; reject dense names, damage text and effects obscuring actors. No asset copied.

Proposed 1280x720 ranges (not fixed dimensions): tooltip width180–300, short confirmation 300–420x140–230, contextual card width260–320 with measured height, selector 360–560x260–420 with scroll, deep roster/inventory/crafting only when necessary 800–1180 width or dedicated fullscreen per current contract. No text scaling, nested modal for simple actions or blank padding. Keep world visible for quick actions. Source audit: ART05 deep facility 1280x720; dock 264x362 initial, link rows already adapt but fixed label spaces remain; quick assignment 660x546, party picker1120x630, disciple summary308x570, hunt1152x644. Inspect content before resizing each. No global shrink or replacing locked deep screens.

PK target (design only): compact six-member roster showing real HP/injury and cast/cooldown where authoritative; target/boss health and actual status on selection/encounter; existing E/F/passives and effect details on inspection; auto/minimap on edge; no modal interruption for inspection. No new PK mode, HOLD activation, timing, damage, combat resolver or map change. Final HUD fit waits for new map and character assets. Debug ART05 candidate values cinematic/ethereal/neo reuse IR04 actual state/art/commands, replace selected material planes; Neo also measures label minimum heights and visible links in current quick-info dock. Default/release unchanged. Source-only, not new finished artwork; capture short/long states, verify wrap/overflow/click and compare before selecting. No new workflow, no archive bypass.

## 10. Compact UI reconstruction — bounded native candidate (25/12/2026)

Existing current product contract keeps dedicated deep facility pages; do not uniformly scale them or remove data. Audit: quick assignment already fits height but has 420px minimum and adds 40px ART05 icon after base row width; summary has fixed 242px body scroll and five fixed command rows; party picker normal mode includes real regional/Boss/readiness/history data, so keep full mode, but existing join-one flow has disabled inapplicable new-world/Boss controls. Confirmations use native ConfirmationDialog, recipe selection uses original OptionButton and command controls; keep native fit/semantics, no invented generic popup. Warehouse full inventory and deep profile require density-specific visual review. For Neo debug candidate only, actual ART05 quick assign fits content height after icon insertion and deferred container layout, summary compacts visible original button rows around bounded scroll, join-one picker fits two-column list and removes only inapplicable controls while restoring regular layout on next normal populate. All command signals/eligibility/state remain untouched. Do not declare runtime visual closure without actual short/long and normal/join captures. Keep real text and scroll, no font scaling, no new art/master. Existing map/Save restore gate remains.

## 11. Neo Celestial beauty production — Luyện Đan focused candidate (25/12/2026)

Historical actual runtime reopened: CI50439396376 artifact17290696805 Starter/MAX source bd11b09a, not IR04. Strong furnace artwork, old metric tiles similar salience, repeated material/job cards, underfilled Starter. Reuse earlier VLTK II/Kiếm Thế contextual UI and Nghịch Thủy Hàn/Wuthering Waves/Where Winds Meet art reference audit. Keep approved original furnace/item artwork and Vietnamese-capable existing Noto Sans. Neo review only: full-width product hero with real recipe CTA, unboxed item-art rows with exact amounts in tooltip and actual shortage, separated live jobs, restrained metrics, button normal/hover/pressed/focus/disabled and compact empty crew. No new artwork or formula, command, workflow, scene or event motion; existing reduced-motion authority stays. Preserve current default/release/master. Need exact native Starter/MAX 1280x720, recipe unavailable/available, actual click and keyboard/overflow/disabled checks before selection. No claim of current render or replacing old artwork frame.

## 12. Professional UI technology selection — CJ07 research transfer (25/12/2026)
Scope: Celestial Jade owner concept 1 unchanged; retain ART05/IR04, CJ02/CJ06 and all existing commands. No external middleware installed or external source copied. Sources consulted (public docs and source paths; not pinned vendored dependencies):
- FairyGUI: https://github.com/fairygui/FairyGUI-unity and https://raw.githubusercontent.com/fairygui/FairyGUI-unity/master/Assets/Scripts/UI/GButton.cs ; controller https://en.fairygui.com/en/docs/editor/controller/ ; atlas https://en.fairygui.com/en/docs/unity/atlas/ . Adopt explicit visual state matrix, independent text/icon and native semantics; consider atlas only after Web measurement.
- NoesisGUI: https://www.noesisengine.com/docs/Gui.Core.Architecture.html and https://www.noesisengine.com/docs/Gui.Core.DataBindingTutorial.html . Adopt read-only presentation data and real commands, control templates/state variants; no XAML middleware.
- RmlUi: https://github.com/mikke89/RmlUi and https://raw.githubusercontent.com/mikke89/RmlUi/master/Source/Core/DataModel.cpp ; https://mikke89.github.io/RmlUiDoc/pages/rcss/sprite_sheets.html . Adopt explicit binding and fixed-edge versus repeating-center assets; no HTML/C++ renderer.
- UMG: https://dev.epicgames.com/documentation/en-us/unreal-engine/optimization-guidelines-for-umg-in-unreal-engine . Adopt event-driven updates, avoid recreating stable controls on each simulation tick, measure actual invalidation before restructuring ART05. Do not claim Unreal cache mechanism exists in Godot.
- Unity UI Toolkit: https://docs.unity3d.com/cn/current/Manual/best-practice-guides/ui-toolkit-for-advanced-unity-developers/optimizing-performance.html . Adopt selective loading, static UI atlas only when measured, no Unity code.
- Godot: https://docs.godotengine.org/en/stable/classes/class_button.html ; https://docs.godotengine.org/en/stable/classes/class_control.html ; https://docs.godotengine.org/en/stable/classes/class_styleboxtexture.html ; https://docs.godotengine.org/en/stable/tutorials/ui/gui_theme_type_variations.html ; https://docs.godotengine.org/en/stable/tutorials/ui/gui_using_theme_editor.html ; https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html . Retain native Control/Theme and Web Compatibility, local override ownership, independent ornament, no global screen blur.
- Figma https://help.figma.com/hc/en-us/articles/360040451373-Guide-to-auto-layout-in-Figma and Penpot https://help.penpot.dev/user-guide/design-systems/variants/ : art/size/state variants, hug/fill/fixed content, editor-side reference only. Krita https://docs.krita.org/en/user_manual/layers_and_masks.html : nondestructive mask/paint masters. Blender https://docs.blender.org/manual/en/3.6/render/cycles/render_settings/film.html : transparent render for real CG item source. Prefer existing Song48/Drive masters; no new asset produced in this transfer.
- Art/UX references: NetEase https://csr.neteasegames.com/news/20240411/38489_1148735.html documents commissioned Justice Online calligraphy; use own Vietnamese lettering + dynamic Unicode (not Chinese font substitution). Wuthering Waves crafting/terminal quality/readability reference, https://www.taptap.cn/moment/623651588774300992 ; Where Winds Meet award overview https://www.red-dot.org/project/where-winds-meet-an-immersive-wuxia-world-for-all-84900 (not proof of internal UI implementation). JX2 https://games.sina.com.cn/o/z/jx2/2005-06-16/0154234430.shtml and JXSJ https://jxsj.xoyo.com/show-3420-8303-1.html : contextual compact windows, icon action bars, HP/MP, mouse/keyboard. ACS https://wiki.biligame.com/acs/内门修炼 : deep sect roles and progression need dedicated management views; not all screens are quick popups. No claim of access to proprietary source or actual implementation. Prior reference audit and owner mockup remain art evidence.
Production application: use three view families quick contextual, dedicated production/management, combat HUD; content-driven sizes not universal fullscreen. Layered master with independent alpha background/corners/repeatable edge/ornament, actual-size 1x and 2x export, real Vietnamese text and fixed labels separated; input semantics remain native. 9-slice metadata must leave positive center; do not select TILE_FIT for arbitrary painted center without seamless source. Only atlas compatible small textures with gutter after profiling; preserve independent CG and alpha. State roles include normal/hover/pressed/hover_pressed/disabled/focus, selected variant separate from actual command state; reduce motion to static; scope all theme overrides and restore when leaving. Data and commands belong to host; no duplicated state engine. Render and compare source/visual/Web evidence separately. Next art priority custom Vietnamese lettering and independent premium raster frame, not more mockup. Next performance priority profile actual refresh/overdraw and stable list reuse; not implemented here.
Actual source transfer: missing hover_pressed state added; disabled tab retains tab raster geometry; missing-positive-center nine-patch rejects invalid metadata; shared nav snapshots and restores local theme overrides instead of just Theme resource, preventing residual disabled/hover_pressed/font/size leakage. Reuse existing CJ02 helper, only existing debug review nav path. No new assets, framework, Studio, harness, release style, gameplay, Save or map changes. Source candidate pending ordinary smoke. Native CI51804072515 failed at MAP01 restore with safe code oauth_token HTTP_401_invalid_client; existing auth owner must correct credentials through approved process; no retry/tag or gate bypass until repaired.
