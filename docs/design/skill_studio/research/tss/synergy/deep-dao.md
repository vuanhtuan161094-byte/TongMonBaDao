# TSS12 M1c — Đao Tu deep review (bounded mechanic fixtures)

Base a75ae1b8745ed9e27e0570dbd3e8864486d91597. Read 16 E/F §02–09, 13 updated P, TSS10 overlay and previous pilot. [E/F source](../review/dao.md) · [P source](../mastery/dao.md) · [TSS10](../rebuild/dao.md) · [CF02](../../../../TMB_COMBAT_FOUNDATION_DESIGN_CF02.md).

## Authority and conflicts

- F06 Dứt Đà is own F10/F20 windup cancel for stance, not enemy interrupt. TSS10 summary says interrupt; F19 Phá Niệm is actual hostile cancel producer for P18. Proposed retain original F06 function and correct summary; no owner approval inferred. F07 source rear sweep is not unconditional front gather. F08 creates shield-local notch, not generic shared DEF shred; P14 separately grants private penetration after actual hit.
- P04 and P14 TSS11 supersede old proposed effects for this model; no stacking old aim correction/burn. E and P04 both name Trọng Nhận but are separate candidate specialties; explicitly qualify by family, no auto-link. F10 original nine waves and practical simplified fixed axis need single model selection, not additive.
- F05 actual guard and P09 per-source bonus must be debited once; F29 original pressure ledger and P09 contribution both mention blocked force. Need explicit base vs incremental ledger definition before integrated model, including common 200% vs P09 150% cap and allocation of P30 remainder among victims. Do not allow one shield remainder on each AoE victim without authored rule. P30 expires only on actual natural expiry, not when destroyed/withdrawn.
- P18 actual interrupt grants one stance, reduces cooldown to floor zero; base F19 direct-hit stance vs bonus needs explicit ordering. P16 needs repeat/refresh/recipient arbitration. P28 actual HP loss and missing HP cap; TSS11 sample missing90 is not a universal 90 cap. P07 test window1s is not standing stance expiry.

## Executed fixtures

29 distinct families, 124 assertions. These bounded source-specific tests deliberately do not infer missing values, do not implement full cards, and do not generate natural fights. Same-source ledgers, geometry, costs, expiry, source rights, mastery and specialization are checked only as listed. Prior M1a probabilities retained, not counted here.

|ID|Test|Assertions|Observed|
|---|---|---:|---|
|E|cone / split / specialization|6|Tiên split 70/30; Trọng Nhận wider but longer cadence|
|F01|edge break, one budget|5|Mở Núi replaces haste with reserved 15% X, not extra damage|
|F03|actual movement|3|side step blocked by wall; not automatic evasion|
|F05|directional finite guard|5|front cone, real depletion; no rear protection|
|F06|cancel own windup, not enemy interrupt|4|Dứt Đà is self-cancel of F10/F20, TSS10 interrupt summary conflicts|
|F07|rear arc and room|4|narrow replacement is contextual, not simultaneous second sweep|
|F08|shield-specific notch, no HP spill|3|not a generic shared DEF shred; shield-only bonus tied to original shield|
|F10|nine waves, six alternative|5|9/6 waves; reverse last three replaces route, not extra three|
|F11|core/can penalty and geometry|4|half handle, no hit outside; handle boundary itself needs authored geometry|
|F13|finite marker front projectile|5|mốc can be bypassed laterally or by noneligible packet|
|F15|spend stacks for shield|5|L50 keep one stance by paying for two; cannot spend twice|
|F19|real hostile interrupt|4|Phá Niệm is actual enemy cancel source for P18, unlike F06|
|F20|reserve/consume and shield-only force|4|extra per stance is shield only; reserved fan lost if no break|
|F21|crossing only|4|one crossing, not static standing damage|
|F27|two independent phases|4|second fire contact is checked independently at +.7s|
|F29|per-attacker ledger and no reuse|4|illustrative per-target ledger; base/P09 shared source allocation still OPEN|
|P02|kill-to-E right|4|no reflection kill reward, solo boss may have no kill before end|
|P04|mastery and specialty, no wave duplication|7|Trọng Nhận conversion; reuse prior seeded odds evidence|
|P07|stationary front mitigation|4|no invented 1s expiry from TSS11 fixture|
|P09|25% real prevention, keyed and capped|5|P09 contribution cannot also return through E and F29|
|P12|projectile-only dodge window|4|additional chance only after actual block; global dodge not added|
|P14|same target 4s, residual DEF|4|shield-only contact eligibility still OPEN; prior pilot retained|
|P16|nearest ally only|3|actual marker block + recipient; same-root refresh/ICD unspecified|
|P18|interrupt event + cooldown floor|4|F19 actual cancel; whether extra stance stacks with base F19 needs decision|
|P22|three pre-spend stances and real crit|4|F20 snapshot before spending, no crit chance grant|
|P24|enemy destruction, all spatial victims|2|no cap3; expiry/withdrawal no burst|
|P26|HP missing at commitment|5|actual missing HP, healed before E lowers bonus|
|P28|actual HP loss, not fixture missing90 cap|4|90 in TSS11 sample is missing HP, not universal cap|
|P30|remaining shield only, expire then spend|5|actual shield remainder at expiry; no credit from already absorbed amount|

Reproduce: node deep-dao.mjs. No gameplay/Save/CI/main. Design review only; unresolved semantic choices remain OPEN.
