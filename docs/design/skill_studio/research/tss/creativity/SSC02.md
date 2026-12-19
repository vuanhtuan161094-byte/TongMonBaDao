# SSC02 — Kiếm Tu công kích, tiến hóa và Passive VFX

2026-12-19 ICT. Kế thừa SSC01 a6d485be, pinned 623f3b37c85df98650fae969e1d3b9470abcf9e4, PR72 draft. Owner: “P18 — Hộ Chủ Tiên Kiếm ko hay ... kiếm mà thủ cho đồng đội ko hay ... học ... genshin ... wuwe ... cân bằng lại chủ động và nội tại ... tiến hóa ... bị động ... thể hiện”. P18 A/B support concept REJECTED for this review; old historical cards retained unchanged. New P18 C OPEN, not owner-approved exact card. No other proposal auto-approved. Keep 12 exact selected + BC01 selected timing/art. No code, assets, CI, tuning, Save, LOCK/main changes.

## 1. Số lượng và tiến hóa

Recommend giữ 1 E + 15 F + 13 P = 29 families for now. First appearance N: E + 7 F + 4 P =12; T: +5F +4P =9; S: +3F +5P =8. Cumulative F/P 7/4, 12/8, 15/13. Potential age forms if every family evolves at every subsequent age: E3, F34, P25 =62 (planning inventory, not grants/approved data). Actual TSS no final active equip count; retain learned passive automatic per CG-D01–05. No passive slots or branch tree; do not restore retired 1+4 rule as authority. Active loadout design remains OPEN; 4–6 active slots may be evaluated separately for desktop auto-battle (not approval). N builds foundation, T controls objects/paths, S changes interactions and signature finishers rather than simply scaling. Existing learned prior-age form retained, mastery1–100 per age, prior100 + lawful source, cultivation cap; no auto grant. L25 reliability/readability, L50 contextual tactic, L75 optional distinct tradeoff, L100 mastery milestone only as relevant; no mandatory uniform new unlock. Preserve exact selected skill milestones and fee PARKED.

## 2. 29-family depth map

|ID|Age|Evolution / role|Constraint|
|---|---|---|---|
|E|N/T/S|Kim melee -> paid Thuy projection -> optional Vo Anh|Exact selected; P12 direction separately|
|F01|N/T/S|1→3→5 nhát, exact STUN/Phá Thế/BC01|Giữ, đòn liên hoàn có nhịp|
|F03|N/T/S|1→2→3 đường thân pháp thật; Thủy Ảnh/Vô Tung|Giữ, P18 chỉ đọc trace đủ điều kiện, không đổi F03|
|F05|N/T/S|Hộ thân→quỹ đỡ lớn→phân nguồn phản|Giữ, tự phòng không hỗ trợ|
|F06|N/T/S|Cắt niệm→duy trì→xuyên tuyến|Giữ, ngắt thật|
|F07|N/T/S|Hỏa stance→quạt rộng→Chân Hỏa|Giữ, biến đổi E|
|F08|N/T/S|đi/về→đổi điểm thu→bẻ đường về|Giữ, phi kiếm độc lập|
|F10|N/T/S|9→18→36 kiếm, 3→6→12 cụm, điều tâm|Giữ, tuyệt học chỉ huy BC01|
|F11|T/S|Giáng cự kiếm→quạt/neo/tách kiếm|OPEN B: thiên kiếm giáng, giữ lựa chọn hình học có báo trước; điều kiện F05 chưa chốt|
|F13|T/S|3→5 kiếm quanh bản thân, tự đỡ hoặc phóng kiếm|OPEN C: bỏ hướng đồng đội; phòng thủ tự thân + cấu hình công kích; không vừa đỡ vừa tiêu cùng kiếm, exact capacity/damage pending|
|F15|T/S|mưa→di vật cắm đất→kiếm mộ|OPEN B: hai/ba di vật, quyền tái sử dụng một lần|
|F19|T/S|hạp Ngũ Hành→quyền tương sinh tùy chọn|OPEN A ưu tiên chuỗi gốc 50%, không bắt thêm dung hợp; B xem riêng|
|F20|T/S|bạt kiếm→tương tác di vật→giao trục|OPEN B: không copy F15; chỉ rạn có đối tượng hợp lệ|
|F21|S|tam giác→thu nút/đổi một nút→hội tụ|OPEN B: giữ bản sắc trận pháp có thể phá|
|F27|S|5 nhát nền→echo→tuyệt kiếm|OPEN B: 5/8/12/18 tối đa theo SSC01, không thêm invulnerability|
|F29|S|5 quyền phản ứng→kiếm từ biên→đôi kiếm|OPEN B: phản chế release, không thêm quỹ vô hạn|

|P|Age|Mechanics/evolution direction|Passive VFX signature|
|---|---|---|---|
|P02|N/T/S|Giữ exact dấu 0/1/2, tiêu Tam/Tuyệt riêng|tín hiệu 1–4 điểm huyệt trên đích; tiêu mới lóe|
|P04|N/T/S|Giữ exact FULL + Song/Tam/Quy; chuyên tinh Tụ/Phân|tầng kiếm ý gọn trên HUD; kiếm ảnh có body riêng khi proc|
|P07|N/T/S|Giữ R2 positive HP E; cháy/nhả/hồi máu/chết|vết hỏa nhỏ bám đích; bùng đúng sự kiện|
|P09|N/T/S|Giữ rare trong total dodge, Thừa Hư đúng nguồn|tàn ảnh né tại chỗ; kiếm văn trên nguồn, không thêm đòn|
|P12|T/S|Direction-only ngự kiếm Thủy 4/6; ưu tiên profile rõ; không bắt random mọi E|kiếm treo ngang vai, phi kiếm có lõi vật liệu; shape hiếm chỉ nếu phê duyệt|
|P14|T/S|Redirect cứu phi kiếm P12; hiếm tách chia quãng/lực còn, no automatic second target|đuôi cong ở điểm đổi, hai đường mảnh nếu phân lưu|
|P16|T/S|Đốn ngộ: quyền biến hình một skill khác, không tự cast; whitelist OPEN, không force jackpot mặc định|một kiếm văn near owner/HUD; khi dùng thì VFX của skill nhận biến thể|
|P18|T/S|C — Kiếm Ngân Lưu Ảnh: trace thân pháp thật, E kế tiếp gọi lại đường kiếm; tự thân, không hỗ trợ|vết kiếm nằm trên địa hình, chém echo từ đúng điểm đã đi; rare giao cắt|
|P22|S|Thần Lai: né/chắn bản thân F13 -> phản từ góc khác, cùng quyền|dấu né/chắn nhỏ rồi phản ảnh, không trùng P18|
|P24|S|Kiếm Đồng/Đấu Kiếm/Thượng Cổ Kiếm Hồn; loại Kiếm Vệ đồng đội; dùng hữu hạn 3 actions|linh thể có silhouette khác, chém/đổi thế/echo được duyệt, không đứng cạnh như một icon|
|P26|S|Mảnh kiếm bị phá -> tái sử dụng; giữ dispel A như đối chứng|mảnh vỡ tại object thật, rare hợp hình; không tái tạo khiên/trận|
|P28|S|Cứu mạng chắc chắn khi có nguồn; ưu tiên P24 hoặc tự thân F13, bỏ phụ thuộc cứu đồng đội; chưa chốt gate|kiếm linh vỡ che chủ, 1 HP; deterministic, không fake immune|
|P30|S|hai nguồn kiếm -> hợp kích tiêu quyền có sẵn; rare hợp nhất|hai vật thể phát sáng đồng nhịp, một hợp kiếm, các quyền cũ biến mất|

## 3. P18 C — Kiếm Ngân Lưu Ảnh

Remove ally ward concept completely from P18 candidate. Not generic stat proc, not another summon, not another P09 dodge. At Tiên (R18 draft) after a meaningful completed offensive F03 BODY trace with actual positive legal contact, leave one temporary trace along actual traveled corridor. At Thần (R28 draft) F27 B may also supply a trace after a completed lawful offensive body segment, not echo. One trace per owner, no arbitrary reposition/duplicate; later trace replacement policy and ICD pending. The next own E primary positive contact within candidate 4s and in lawful relation to the trace may consume it once. No empty movement, no automatic miss/cancel/child eligibility. Echo is a new P18-authored limited budget, NOT a replay of full F03/F27, no recursive P02/P04/P07/P09/P16/P24/P30/gear/reward. If trace expires no damage; no charge refund. Exact reach/width, choice timing, ICD and coefficient pending; for boss eligibility must not depend on kill or forced movement of target.

- Ordinary: Hồi Ngân — one spectral cut along stored trace in reverse direction, legal actual geometry.
- Rare: Giao Ngân — one spectral cut using stored origin and legal line to current victim, not through walls; replaces normal.
- Jackpot: Vô Ngân — two crossing cuts share one passive budget, actual separate paid phases, not double full D. Only unlocked if two lines are legal.
- T100 illustration 85/13/2; S100 75/20/5, one conditional roll at eligible consumption after alternatives validated, ineligible alternative weight falls to normal, no reroll; numbers OPEN. T trace F03 only; S supports F27 only if approved; L50 AI chooses valid trace/ordinary mode before RNG; L75 rare geometry, no requirement every L unlock. No body occupation, no movement or invulnerability.
- Choreography 0–.15s trace wake; .15–.35 spectral blade along actual path; .35–.65 decay, optional second crossing separately. These are suggested VFX durations, not authored damage times. Ground trace thin, not fog or large ring; normal nonwhite material edge, rare cross glyph, jackpot two silhouettes and short impact. No skill name banner every proc.
- Unlike P24 (independent entity), P22 (defense reaction), P16 (changes future cast), P30 (merges two objects), F03/F27 (real movement), P18 is spatial memory of own earlier motion. Exact F03 unchanged; eligibility observer only, approval required for interface.

## 4. Remove unintended team support dependencies

P18 ward A/B rejected. F13 C candidate self orbit with paid self defense or offensive mode (choose one before encounter, exact pool OPEN); F05 accepted self guard remains distinct. P24 Sword Guard variant rework as Duellist (two action slashes vs one different pursuit/cut within 3 actions; no ally shield). P28 old reserve built from ally protection no longer fits: propose deterministic rescue from lawful own P24 or a single self F13 reserve earned from actual own prevention, not passive team healing; exact reserve rule/priority and once-per-encounter unchanged until review. P22 own F13 prevention only; P26 shares destruction token with F13; P30 cannot spend shield rights unless explicit approved offensive mode. Do not leave dangling old P18/P28 producer references. These other changes are candidates, not owner-selected.

## 5. Diversity of randomness

Not every passive has a roll. Keep exact selected P02/04/07/09. P12 baseline profile selection; P14 conditional redirect, rare split optional; P16 opportunity + alternate cast; P18 stored trace + directional variation; P22 defensive counter form; P24 entity archetype; P26 actual destruction; P28 deterministic crisis; P30 atomic object synergy. F19 geometric continuation and random element draw remain separate; F27 discrete sequence variant; F21 conditional topology; F11/F13/F15/F20/F29 physical behavior forms. Normal useful; rare changes how, not just bigger damage. Do not reuse 80/17/3 across families without later opportunity-rate calibration. Measure natural eligible events/min, outcome frequency, HP/effect, UI burden, source/counterplay and Boss/6v6 performance AFTER creative approvals. No new damage coefficients this phase.

## 6. Passive presentation hierarchy — Godot 1280x720 desktop

Tier V0 readiness: HUD icon state, little local material accent; no continuous particles for all 13. V1 frequent receipt: 0.1–0.3s thin material glint, small glyph/trace; no cinematic or global shake. V2 conditional action: 0.3–0.8s own distinct silhouette and launch/contact/decay. V3 persistent entity: stable real world object + readable remaining rights, low idle FX, real destruction. V4 rare synergy: separate anticipation, short impact and residual, optional local camera accent; reserve largest compositions for active signatures and meaningful rare events, no constant fullscreen flashes. Timings provisional visual budgets, not collision windows. Keep accepted BC01 exact. Color is secondary to silhouette, direction and rhythm. Show frequent vs rare with different animation, not rarity recolor. Audio distinct (steel cut, spirit chime, shatter, hilt release), no audio overload for E. Foreground/background sorting, contact shadows for real objects, actual hit position, raster RGBA/flipbook layers, no procedural-only final. 6v6: lower additive glow, combine redundant HUD toasts, degrade particles/afterimages only, preserve all actual combat effects, telegraphs and targets; never impose global 3-target cap. No new camera lock/slow motion in combat by default. Test native only after explicit authorization.

## 7. Reference research

- Genshin — [Xingqiu: normal attack triggers coordinated sword rain, official description](https://genshin.hoyoverse.com/en/news/detail/103729): Không copy khả năng bảo vệ/hồi máu; học timing cùng đòn E, không animation cast riêng.
- Genshin — [Keqing character demo](https://www.youtube.com/watch?v=rPLh5QAedUE): Tham chiếu video cho F27; chưa frame-by-frame hoặc xác nhận art assets.
- Genshin — [Ayaka character demo](https://www.youtube.com/watch?v=5RCsr1Y8UZA): Tham chiếu body motion / silhouette và đuôi hiệu ứng.
- Genshin — [Raiden resolve ring (KQM guide)](https://keqingmains.com/q/raiden-quickguide/): Học state readable quanh nhân vật, không copy team energy.
- Wuthering Waves — [Changli official showcase](https://www.youtube.com/watch?v=jYjxjy1l6Co): Video tham khảo choreography; không tuyên bố đã phân tích frame.
- Wuthering Waves — [Version 1.1 guide Epic: True Sight / Forte charged attack](https://store.epicgames.com/news/wuthering-waves-guide-what-s-new-in-version-1-1): Học sự tiến hóa đổi action, trigger trạng thái dẫn đến đòn đặc biệt; không bê manual combo vào auto combat.
- Nhất Niệm Tiêu Dao — [Official 2024 sword cultivation introduction](https://xian.leiting.com/news/448.html): Điều khiển và cường hóa phi kiếm; phù hợp fantasy.
- Nhất Niệm Tiêu Dao — [Official 2024.02.01 notes](https://xian.leiting.com/news/447.html): Kiếm thức thay đổi phi kiếm đã tồn tại; tiêu kiếm để burst. Học quỹ action thật.
- Nhất Niệm Tiêu Dao — [Official 2024.08.30 notes](https://xian.leiting.com/news/562.html): Chu Thiên Kiếm Trận có xác suất triệu hồi lại phi kiếm bị mất theo điều kiện; học tương tác có giới hạn, không copy trần năm hay hồi kiếm miễn phí.
- Quỷ Cốc Bát Hoang — [Community build guide](https://www.taptap.cn/moment/624338050998076515): Kiếm ảnh tạo khi thân pháp, tiêu kiếm ảnh để mưa kiếm; kiếm hồn làm điều kiện thần thông. Historical third-party, not latest authoritative.
- Kiếm Võng 3 — [Official JX3缘起 update](https://jx3yq.xoyo.com/show-5730-2020-1.html): Khí trường có thể kích nổ thành mưa kiếm; học F21 field lifecycle, không copy hỗ trợ hay cap5.
- Yến Vân Thập Lục Thanh — [Official combat update](https://www.yysls.cn/news/official/20260612/37780_1304101.html): Tối ưu khớp thời điểm damage với động tác/VFX. Không copy cơ chế/manual action.
Research text and video links; no video frame extraction, no screenshots of gameplay evaluated in this turn, no claim of exact source art technique. Original designs and visual budgets are hypotheses. Study sources cited, not clone copyrighted assets. TSS01–12 and 390-index mapping inherited SSC01; no repeat whole index audit.

## 8. Review order

1. P18 C vs alternative (reject ward, not exact approval). 2. F13/P24/P28 role cleanup. 3. F27/F19/F21/F15/P30 distinctive interactions. 4. Detailed 12-field cards by priority; preserve selected 12. 5. Later validate full model, no balance claim yet. No new studio/harness algorithm, no runtime or CI. Keep fee PARKED and all existing LOCK/HOLD. 

Source reads:
- docs/design/skill_studio/research/tss/creativity/README.md @ d95563864f76894be854c158c11c4a36cbfbfbb7
- docs/design/skill_studio/research/tss/creativity/active.md @ 2da0cbd81eb927101f97974c66aea48d528ab2ae
- docs/design/skill_studio/research/tss/creativity/passive.md @ 59ff5bb032d4e8c60432dcd15668f1bebfbbc232
- docs/design/skill_studio/research/tss/creativity/selected.md @ 1beaff835351e8c2017d4b1ba9d4f24e57286ffe
- docs/design/skill_studio/research/tss/creativity/gates.md @ b629b5efee12e8daeecf3fc6d3c945f97a1c1a5e
- docs/operations/luna/checkpoint/skills.md @ 9f92bff393c09a4cc0ece45d297c722bf6f7eb39
- docs/design/skill_studio/research/SWORD_LEARNING_MASTERY_SPECIALIZATION_CONTRACT.md @ 84581ffd66bc2e058cc3a82de2098fff0f64161b
- docs/design/skill_studio/research/SWORD_BALANCED_CINEMATIC_MASTER_BC01.md @ 83faf941f20ffb8fba5bbeea3bf7740c4a72339e
- docs/design/skill_studio/research/tss/review/kiem.md @ a8ff15e752ea0f6d0cbc16242145277c54210cbb
- docs/design/skill_studio/research/tss/mastery/kiem.md @ 69101b236dc512bf6960a170bdfdac416016de90
- docs/operations/luna/GAMEPLAY_INDEX.json @ edacc13f98cb5587af72a82ba88460acd904fd94
