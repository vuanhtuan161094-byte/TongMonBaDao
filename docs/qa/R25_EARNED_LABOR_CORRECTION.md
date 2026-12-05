# Earned labor correction

Status: candidate implementation; exact-head runtime acceptance pending.

CI #209: genuine New Game, tick 300, 531000 EXP, treasury 500→0, 7 disciples, ore 40→10, wood 40→1, zero production batches. CI #210 PASS: root lineage unchanged, tick 960, 1483260 cumulative XP, floor 3, treasury 880, ore 158, wood 1, herb 0, 74 completed production batches, no cultivation pills; ECO01 gross 1000. The next push restores exact CI #210 artifact 15917408201, not CI #209. Focused zero-capital mining QA must pass before continuing the actual checkpoint.

## Prospective policy
- One active productive game-second = 1 LT external gross. Completed legitimate work owns the receipt; no pay from login, wall time alone, idle, crop growth, node regrowth, unavailable pauses, or canceled work without a separate accepted partial-work contract.
- Current Mine/Forest and alchemy timers reserve active minutes: freeze original admitted duration * 60, after existing speed modifiers. Explicit short phased field/local logistics operations retain their authored active-second envelopes; no pay for rounding or passive growth. Existing time/XP rules unchanged. Reconcile the mixed timebase as part of measured balance.
- Provisional tax 30%; worker receives gross less tax; fractional tax carried per worker. Actual delivered alchemy quality or lucky harvest q1/q2/q3/q4 yields 0/10/25/50% premium; integer floor. No speculative bonus.
- New live V2 production contracts reserve zero treasury salary. Real material, seed, capacity, trade/escrow and mentor costs remain. Old in-flight jobs and wage debts preserve frozen amounts, V55 is not enabled.
- Existing wage receipt is the only settlement barrier; external labor gross and tax are accounted separately from internal payroll. Preflight overflow before output and sale.
- Activated for genuine New Game and existing live funded-mode saves prospectively only.

## Implemented
Mining, forestry, alchemy, phased herbalism (plant/harvest/nursery) and local logistics. Save normalization preserves new contract. Focused actual New Game mine delivery + no-pay-before-delivery + duplicate + cold Save QA.

## Open
Forge, talisman, formation, regional expeditions, teaching/services and handoff/partial-work contracts must be integrated without breaking their existing reservations. No full eight-profession, 30-realm, Web or economic balance acceptance yet. Review actual labor income and product quality premiums, market prices/fees, upgrade/seed costs, and reinvestment by tier using genuine checkpoint telemetry. Do not disguise zero-capital failure with grants. ECO01 remains fallback. Tax and premium are provisional owner-review defaults.

No Core, EXP, Boss or main changes.

## Continuation after CI #211

CI #211 failed at cold_receipt_or_balance_changed, after zero-capital production and replay checks. Compare nested persisted numeric values with canonical persisted_values_match and retain exact cash/wallet/no-catch-up checks. This is a hypothesis until CI confirms it.

New prospective contracts also cover ordinary gear and enhancement-material craft, artifact production/refinement, talisman craft and qualified formation instruction. Existing enhancement, service, study, teaching, legacy wage and old receipts remain unrepriced. For six-grade gear use provisional premiums 0/5/10/25/35/50%, derived only from the immutable actual grade. Tax is 0–100 through existing configure_v1; new orders freeze the rate. Completed handoff segments earn base only; final segment may earn grade premium, no double pay. Canceled work keeps the previous no-income policy, except previously accepted completed handoff segments. Auto allocation fills vacant active Mine/Forest/Field/Alchemy sites only under Production, without overriding active jobs, explicit preferences, hunter/logistics roles or focused cultivation. These are code changes pending exact-head QA. Remaining: regional logistics, additional paid services, actual eight-profession runtime, UI tax visibility, measured 30-realm balance and actual late-game continuation. No blanket price changes until actual earned receipts and throughput can justify them.

## Value and reinvestment follow-through (candidate)

All 30 reference tiers are calculated in R25_30_REALM_REINVESTMENT_AUDIT.json. The old authored medicine duration remains 180s at all tiers while maximum recipe quote rises from 45 LT to 19120.64 LT; a constant percent of seconds alone cannot represent premium product value. Preserve 1 LT/s base and frozen rates. New quality premiums use max(active seconds, frozen existing prospective wage quote in LT) as the basis, only for accepted alchemy/gear quality. Old snapshots remain time-only. Regional gather/haul earnings require actual delivered cargo; old recalled wages retained; no new recall reward. Daily report now separates gross/tax/bonus/worker net by career and pinned worker realm. Discretionary investments retain existing daily mode limits and additionally protect recent actual operating cost, bounded at 50% of current free cash. No forecast treated as money, no price inflation from theoretical references. This candidate is staged independently while exact-head CI212 remains active, and must be integrated and tested on the newest successful real checkpoint before acceptance.

## Integration after CI #212
CI212 PASS, exact zero-capital mine settlement and cold save. Journey tick960→1500, XP 1483260→2247900, treasury 880→19597, gross62400 tax18720, mining66 forestry38, no new ECO01, no herbs or pills, realm1 floor3. Resume artifact 15917614138, digest 5d798d20efa91f3030f2234fc8f5dd6d2811e88e531fd4143b7ac58f164347ea.

New labor uses authored standard productive seconds before speed/rounding (8s iron/4s wood, NOT the existing 10-minute occupation), preserving historical receipts, pending entitlements, scheduler duration and all XP rates. Alchemy/talisman/formation also use original authored workload. New gross is intentionally lower for extraction; no clawback. Fix old salary check in funded demand planner; material planning may see transiently busy assigned alchemists. Production AI sees graded medicine deficits and may fill vacant essential medicine positions from a stocked redundant unassigned-site crew; protected roles, explicit preferences/commands and focused training remain. Record executable NPC input/output quotes separately from realized cash; candidate 2445ecac premium, regional delivery and working-capital guard integrated. QA checks all 30 quote tiers and eight common base lanes arithmetically, real 8-second mining and exact cold reload, then resumes actual CI212 checkpoint. No mass price changes: high-tier real earnings/costs, all eight live professions, final late-game and Web acceptance remain pending. Standard seconds and tax/premium defaults are prospective decisions; no Core/EXP/Boss/main edits.

## Owner direction after CI213 — game-first business
CI213 failed parser: cannot infer metric from Variant field. Corrected explicit String. No new checkpoint; CI212 tick1500 remains exact source.

Owner wants simple game economy, not real-world accounting. Keep base 1 LT per authored productive second and real grade reward. New live actual NPC sales split 25% of gross among living owned V2 disciples (equal shares, smallest wallets receive integer remainder) and retain remaining 75% in treasury; any unallocated share stays treasury. This is a provisional balance decision. No phantom sales or additional minted share, no retroactive redistribution, no separate accounting subsystem. Existing purchase/fee/escrow/stock rules and old dispatch obligations remain. Production policy can automatically sell ordinary ore/wood surplus above max(40,4*roster) when unconfigured, respect explicit rules; existing qualified logistics dispatch preferred; Hall fallback for common surplus only. Existing quotas remain. Verify real earned ore sale, conservation, idempotency, cold Save and telemetry; no claim of eight-profession/30-realm final balance. Actual gameplay remains bottlenecked on medicine supply and late-game evidence; no Core/EXP/Boss/main changes.
