# R24 — Enhancement cap +25

> **Active scope / precedence — 2026-12-07.** The owner decision MAX_ENHANCEMENT=25 for ordinary equipment remains locked. Initial grade/quote/stat numeric examples below are historical where superseded by [EQ02](../equipment/R24_TOTAL_EQUIPMENT_REFOUNDATION_EQ01_EQ07_20261204.md#eq02--item-growth-promotion-ascension-enhancement-transfer) and its inherited V4.1 service basis. Preserve original paid job terms and exact source/receipt authority. No numeric retune or runtime change.

Owner decision 2026-12-04. Ordinary equipment only; artifact refinement, disciple Core, EXP and existing affixes unchanged.

- One cap constant MAX_ENHANCEMENT=25. Existing +0–10 items and all 3000 existing quotes unchanged.
- 300 canonical base templates share quotes with 510 gear templates and set items. 4500 new quotes, total 7500. All use existing recipe materials. Success: +11–15 55%, +16–20 45%, +21–24 35%, +25 30%. Existing deterministic settlement and failure retains previous level.
- For each new target n, reference the same base +10 quote: active seconds=ceil(ref.active * p/ref.p * (1+.03*(n-10))), minimum 1; passive seconds=max(0,ceil((ref.active+ref.passive)*(1+.04*(n-10)))-active); wage per band=ceil(ref.wage * active/ref.active), minimum 1. Inherit reference BOM; +15/20/25 add one unit of first existing base recipe material. No new resource IDs. Proposed costs not yet economically simulated.
- Flat equipment stats remain grade factor times (1+.02*n); +25=+50% vs same-grade +0. No multiplication of Core. Save fields unchanged. UI shows actual level and disables upgrade at cap.
- Tests cover all 7500 quotes, +25 and +26 boundaries and preserve prior +10 checks. Native CI pending.
