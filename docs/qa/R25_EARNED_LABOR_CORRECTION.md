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
