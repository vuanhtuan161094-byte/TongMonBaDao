# R24 — Enhancement V2 gameplay (VFX HOLD)
Baseline: 86e5a21ded43ee10d66e9d9addae52111b842ec3. No merge, no new branch, no change to EXP or VFX.
- Max +25. Flat stat multiplier at +0/5/10/15/20/25: 1/1.25/1.60/2.05/2.65/3.50. Five cumulative per-slot registered combat sources; full set requires all ten R24 slots, uses weakest enhancement.
- All new attempts debit Linh Thạch fee and real recipe BOM materials, plus existing reserved worker wage. Grade and target scale cost. 1–4 packs increase probability, extra protection BOM and fee prevent downgrade. No new phantom inventory resources.
- Target +15–19: 25% conditional downgrade on failure, -1. +20–24: 40%, -1. +25: 50%, -2. +14 -> +15 with one pack: 40% success, 15% downgrade, 45% hold. No destruction.
- Forge admission snapshots quote, settlement uses existing deterministic job roll. Existing prepaid jobs retain previous probability and no retroactive fees or risk. Last receipt stored on item. Exact old stat caches migrate on save read without altering ownership, grade or level.
- API: enhancement_quote(template_id, grade, current, packs, protected); optional enhancement_packs and enhancement_protected at end of start_order, preserving existing mentor argument.
- Remaining: player-facing quote UI and selection, dedicated earned Huyền Tinh/protection recipes and registry, transfer/refund, full save and live forge QA, Web build. Numerical design is provisional, not calibrated against income yet. Raw 7500 plans remain legacy lookup for prepaid jobs. Do not claim CI/runtime PASS.
