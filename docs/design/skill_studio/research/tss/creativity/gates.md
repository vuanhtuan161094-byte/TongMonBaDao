# SSC01 — Quy tắc sáng tạo, quyền sự kiện và nghiệm thu

## Chống đồng dạng
- F03 = thân pháp thoát/áp sát; F27 = nhịp liên trảm tuyệt học, không đồng chức năng; F10 = chỉ huy kiếm trận trên cao; F21 = nút thật và biên; F15 = mưa dọc + kiếm cắm đất; F19 = pháp khí phóng ngẫu nhiên; F29 = phản ứng theo địch nhả chiêu; F13 = kiếm xoay nhận lực. F11 = thiên kiếm từ trên giáng; F20 = bạt kiếm đường cắt ngang.
- P16 = quyền đổi hình thái trước cast (nếu chọn B), P24 = linh thể có action, P26 = tái dụng vật thể hỏng, P30 = phối hợp hai quyền đã tồn tại. Không biến cả bốn thành copy toàn kỹ năng hoặc proc thêm damage.
- P12 direction-only không tự cấp P02/P04/P09/F07 rights. P14 phụ thuộc full P12. P16 B và P26 B mất chức năng break/dispel cũ, đánh giá lại PvP/Boss nếu chọn.

## Hợp đồng source event (thiết kế, không code)
- Event identity: encounter/source/target generation/root/phase/object/right, settle chronological; actual legal action and positive receipt where required, no generation reuse, no global cap3. Combat foundation CF02 and selected cards prevail. All child/echo/summon packets default no producer rights for new P16/P26/P30, no P02/P04/gear/reward double. Selected P cards retain exact producer definitions.
- A mode = old OPEN card; B mode = proposed replacement, exclusive. New per-root RNG samples only when gate/target/right eligible; no reroll for miss/immune/death, no retrospective transformation, no paid root reset. Probabilities explicitly conditional, record opportunity/eligible/outcome/payout separately. Keep critical hit and typed status admission separate.
- F15/F20/P30 single-spend object right; F13 rare and P26 share destruction token; P24/P28/P30 consume action once; P16 consuming root cannot generate new insight. For P30, atomic reserve of two eligible rights; if fail no spend; no forced abort accepted F10/F08 or other selected cards. Any proposed alteration of selected rights needs separate owner approval. Unpaid rights lost on invalidation; already paid emission follows CF02.
- B variants with unset budget do NOT use existing full coefficient per visual strike. Set exact per-family budget after creative approval. F27 body movement actual and interruption legal, no invulnerability. P28 survival conditional deterministic not luck lottery. No new global element engine, no new items or acquisition odds, no auto learn or new tree.

## Visual gate
1. Silhouette test: hide text/damage numbers; differentiate F03/F27 and F10/F11/F15/F21/F29.
2. Choreography: anticipation, body action, release, travel, impact, aftermath; visual tail does not prolong body occupation. Each real hit/deflect/consume has distinct visual receipt; no fake hits, no misleading invulnerability or screen overlay that hides threats.
3. Show Common/Rare/Jackpot forced sample only for art; separately natural RNG clip. Render native Godot only when owner grants implementation; Web desktop 1280x720, actual raster RGBA/flipbook layers, no procedural line art as final. No ImageGen, runtime, new assets, CI or QA this scope. Existing BC01 selected art and timings unchanged.
4. Accessibility: reduced flash and shake option; rarity shape + glyph not color alone; limit persistent trails when 6v6 and crowded PvE; cap visual particle counts not actual eligible targets.
5. After owner approval: exact 12-field cards, source/consumer, odds levels, effect budget and AI; deterministic fixtures then natural fights with 1v1/6v6/9 bosses, no premature balance or final approval. No implementation until separate authorization.

## Decision sequence
B01 F27 Vô Cực Liên Trảm; B02 F13 Kiếm Luân; B03 F15 Kiếm Mộ+F20 interaction; B04 F21 preserve/destructible formation + transformation; B05 F19 keep original or add fusion; B06 F11 celestial descent; B07 F29; B08 P12+P14; B09 P24; B10 P16; B11 P22; B12 P26 (tradeoff dispel); B13 P18; B14 P28; B15 P30. All OPEN. Owner may select A, B or C revise per decision. Recommend preserve F19 as is until fusion proposal reviewed; no global reaction expansion.
