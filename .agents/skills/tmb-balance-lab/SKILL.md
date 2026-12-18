---
name: tmb-balance-lab
description: "Cân bằng game Tông Môn Bá Đạo: Tu Vi 300 tầng, Luyện Thể, map farm, Linh Điền, phẩm cấp đan, nguyên liệu, loot, simulated progression / Monte Carlo; use for balance design and audits, not CODE authorization."
---
# TMB Balance Lab — SKILL
## Start with actual source data
Load current DiscipleRealm/Body progression tables, character stats, Tu Vi flow, AlchemyRecipeRegistry, ResourceRegistry, Warehouse/production rates, map rewards and encounter data. Do not invent tier curves to fill missing tables. Label each number SOURCE, OWNER LOCK, PILOT, ASSUMPTION, or PROPOSED.

## Model the full loop
Map difficulty & farming policy -> genuine rewards/materials -> Spirit Field and other production -> real recipes/jobs -> Warehouse debits -> pill use -> HP/XP/state -> unlocked challenge. Preserve correct units: sim ticks, XP per sim minute, real wall-time at 1x, resource counts and HP ratio. Keep no direct kill XP unless a new owner-authorized canonical reward source exists.
The 1000 XP/min base is a baseline, NOT the lifetime progression rate; do not claim 48 billion / base speed is the final full-game time. Distinguish realm-specific pills and materials from today's starter Hoi Xuan +55 and Tu Khi +10000.

## Analysis protocol
1. Create 4-6 snapshots spanning early, mid and late realms, body cultivation and representative equipment. Compare medicine power relative to max HP and next-tier XP need, not only absolute values.
2. Audit faucets/sinks by explicit resource ID: field, mine, forest, map, loot, alchemy, jobs and usage. Check craft arbitrage, bottlenecks, dominant farming map, stock saturation and dead-end progression.
3. Simulate 24-hour/7-day/30-day canonical-time trajectories and a representative 1000-3000 disciple policy. Include auto-heal, cooldown, absence and One Active Job conflicts.
4. For stochastic loot, use deterministic seeded Monte Carlo when authorized and feasible; report n, seed, percentiles, mean, tail outcomes, fail rates, and sensitivity. Random simulation is not proof of a live implementation.
5. Detect exploits: repeated click before receipt, save/load day reset, negative stock, phantom medicine, duplicate XP/loot, free retries, illegal cross-realm breakthroughs.
6. Provide proposed progression tables with formulas and units for owner review. Do NOT rewrite canonical balance from proposed outputs until CODE authorization.

## Hard acceptance constraints
Shared pill satiety = 1000000/day/disciple, canonical day floor(tick/1440); Hoi Xuan 10, Tu Khi 25. A transaction crossing cap fails BEFORE stock debit or HP/XP effects. No surprise diminishing returns or second per-pill count cap. Later tiered pills, higher map rewards and Spirit Field grades must be designed together and approved before code.
Display impact: %max HP healed, %next-layer XP granted, minutes of active cultivation saved, real material cost, ROI and economic side effects.

## Sources
Concepts adapted, not blindly copied, from NVlabs/Skill2Env game-balance-check and setcodes/gamedev-skills game-designer; the original balance configuration of TMB overrides generic free-to-play or monetization templates.

## Owner 2026-12-18 — Red Team and player value
Use [Golden Gameplay research](../../../docs/design/TMB_GAME_DESIGN_RED_TEAM_GOLDEN_GAMEPLAY_R1_R3.md) for candidate vs live source, paired policy comparisons, Pareto dominance, exact cash transfer accounting, stock/active-time bottlenecks and conditional useful-loot/gate tails. Measure opportunity costs and actual outcomes, not number of recipes. Do not treat shadow LT as cash, synthetic test as earned play, or probabilistic model as player retention. Actual EXP and current source/owner overrides supersede historical no-kill-XP text; current 480 population scope/real measured roster supersedes old speculative 1000–3000 example. No tuning or activation from research; assess enjoyment, agency and transparent recovery without coercive mechanics. Reuse evidence, no broad QA.

## Owner 2026-12-18 — Calibrated cash authority
Read [section 7 calibration](../../../docs/design/TMB_GAME_DESIGN_RED_TEAM_GOLDEN_GAMEPLAY_R1_R3.md#7-economy-calibration--18122026-owner-a) before using prior quantitative outputs. Ordinary completed labor issues gross LT with tax; only treasury_funded specialist/legacy transfers are funded debits. Live direct NPC sales also distribute shares. Use original receipt fields, never treat all wage as treasury expense. Keep prior model historical, use calibration extension with explicit grade/pooled-wallet assumptions. No full-ledger or live dominance claim from incomplete opening/consumer data.

## Owner 2026-12-18 — Money supply audit
Read [money supply audit](../../../docs/design/TMB_GAME_DESIGN_RED_TEAM_GOLDEN_GAMEPLAY_R1_R3.md#8-money-supply-and-economic-sink-audit--owner-a-2026-12-18-ict). Separate external issue/burn, internal transfers, reserves and actual escrow; inspect direct building/Hall/fee debits beyond economy receipts. Legacy total_money is not LT. Never double count export/trip summary, wages/redistribution, quotes or study escrow. Keep opening residual explicit. Evaluate individual actual wallet and D16 budgets, actual available goods and opportunity costs; money growth is not price inflation. Reuse existing scenarios; no coercive sinks, tuning or new QA without authorization.

## Owner 2026-12-18 — Personal wallets and demand
Use [personal economy research](../../../docs/design/TMB_GAME_DESIGN_RED_TEAM_GOLDEN_GAMEPLAY_R1_R3.md#9-personal-economy-simulation--owner-a-2026-12-18-ict). Separate observed purchases, conditional affordability, real unowned stock, source eligibility and hypothetical demand. Preserve D16 daily spent/reserved cash, separate study/formation authority, per-person receipt allocation; do not spread unallocated bounty. Do not treat Tu Vi cap or stock target as actual demand, or conditional restock as runtime. Report cash vs stock blockers and actual usefulness separately. No changes without owner CODE authorization.

## Owner 2026-12-18 — Equipment/build utility
Read [equipment and build audit](../../../docs/design/TMB_GAME_DESIGN_RED_TEAM_GOLDEN_GAMEPLAY_R1_R3.md#10-equipment--build-utility--owner-a-2026-12-18-ict). Keep price quote vs craft cost, six-grade vs XP anchor separate; do not silently fix under ECONOMY FREEZE. Compare equal budget with actual source eligibility and channel consumers, direct-hit proxy vs native encounter explicitly separate; conditional affix or set has no value without its real trigger. +25 expected fee component excludes material, wage and recovery costs. Respect Combat RESET and no HOLD activation. No new QA or balance changes from research.

## Owner 2026-12-18 — Supply and demand saturation
Reuse [research §12](../../../docs/design/TMB_GAME_DESIGN_RED_TEAM_GOLDEN_GAMEPLAY_R1_R3.md#12-total-supply--demand-balance--owner-a-18-dec-2026-ict). Separate exact bulk units from whole lots, grade-exclusive stock, shared Qi/forge/dispatch and finite per-node regrowth, purchases vs consumption, stock target vs daily need, conditional site scaling vs actual commissioning. Compare demand-pull with/without raw reserve forecast and capacity push at same actor/time; validate stock conservation and actual funded consumer before a native conclusion. Model is not implementation, runtime, earned progression or proof of dominance. No tuning, new gate, QA or P1b without approval.

## Owner 2026-12-18 — Consolidated economic decision review
Use [§13 consolidated packet](../../../docs/design/TMB_GAME_DESIGN_RED_TEAM_GOLDEN_GAMEPLAY_R1_R3.md#13-total-economy-design-consolidation--owner-a-18-dec-2026-ict) as approved design guidance only; EC-CON-01..09=B approved at review pin 07ad740e, see §13.7. Economy research closed; implementation HOLD. Do not double count accepted/reserved input, earmarked output, protected floors, already debited escrow or internal transfers. Actual posted funds, valid consumer, physical source and existing authority precede model forecasts. No implementation or lock permission from research; preserve P1a functional lock and P1b HOLD. Reuse original evidence rather than rerunning audits.
