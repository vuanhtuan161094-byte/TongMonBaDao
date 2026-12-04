# ONE GAME — Unified gameplay execution and acceptance
2026-12-04. User decision: combine former Gameplay A and B into one gameplay delivery stream. Baseline ccb4ccca2222bf67f7594f48afed55214ed74f35 (A R4/B R14). Existing code, module boundaries, locked rules and historical records retained. No branch merge or duplicate system.
## Current gate
G01 compilation and foundation. CI #175 run 47283754487 job 144875448407 cancelled after script compilation failures during canonical warehouse migration smoke. Prior EconomySystem:337 id inference error absent in this log after B R13; R24EarnedGear unresolved class parser error remains, no source-line diagnosis exposed by dependent script. Factory Nil and Save/consumer failures follow. Direct check-only preflight added before simulation using unchanged strict wrapper; no weakening or claimed repair. Do not edit Core to silence cascades. No additional push until current CI evidence read unless an actual blocker is identified.
## Single execution backlog
| Gate | Existing IDs | Acceptance |
|---|---|---|
| G01 | compiler / runtime foundation | direct compile, canonical Save/Warehouse, focused economy/enhancement on same HEAD |
| G02 | C01–C08,C17,X06 | ownership, frozen quotes, terminal receipts, cancellation/handoff, migration, replay; no invented credits |
| G03 | X01–X06,C16,C22,C26 | earned incomes/sources, eight professions, capacity, production, capital, 30 realms |
| G04 | C09–C15 | grade, +25, affixes, Chan Van, sets, combat/profession consumers |
| G05 | C18–C21 | monsters, elites, bosses, loot entitlement and regions |
| G06 | C23–C25 | trade, wallet, reserve, AI, native UI adapter boundary |
| G07 | C27–C30 | scaling, catalogue/legacy, earned PvE and exact Web evidence |
This is an ordering of existing tasks, not a new subsystem. G02/G03 share X06 and other contracts; one implementation and one acceptance matrix, no duplicate ledger.
## Common contract and outstanding decisions
Use ONE_GAME_CROSS_SYSTEM_TRANSACTION_CONTRACT_R4.md including B R13/R14 acknowledgement. Narrow same-band, whole-active terms remain binding. Preserve historical assets, no invented payments, exact receipt precedence. Former A/B labels now identify module/history only, not chat owners or separate approval queues. Multi-band/phase/payee/construction/legacy credit policies remain unresolved; do not enable unsupported operations until actual evidence and tests. One shared owner can resolve these within authorized design, not bypass invariants. Art/UI/VFX ownership remains independent.
## Constraints
ONE GAME, Web only, VFX HOLD, +25, EXP LOCK, no Core modification, no merge main, no Codex Cloud. No fake resources, no tests weakened, no speculative reprice. Final acceptance requires exact HEAD CI plus actual Web runtime evidence. This commit adds diagnosis and governance, not transaction feature closure.

## G01.1 — CI #176 dependency fix candidate
CI #176 job 144883675384 failed at direct preflight, EnhancementV2 lines 94/125/156 cannot resolve R24EarnedGear.xp_grade. The Gear runtime preloads EnhancementV2, creating a circular compile dependency; the pure arithmetic module now owns the unchanged schema 2 and [1,3,5,7,9,12] anchor and Gear delegates its existing public method. No XP formula, save field, grade or enhancement cap changed. Preflight checks Gear first and collects all three script diagnostics even if one fails; still fails the job on any failure. The direct Gear parser line was not exposed in #176; this removes a confirmed dependency edge but does not prove all root errors fixed. Exact CI required before G02/G03.

## G01.2 — CI #177 exact parser correction
CI #177 run 47286812597 job 144885356010: EnhancementV2 direct check PASS; Gear direct check FAIL at line 1284, duplicate local name entry in roll_global_affixes; EconomySystem errors dependent on Gear. Rename only the counting iterator to rolled_entry, retaining RNG seed, roll order, weights, capacity and ordinary A-pool limit. No gameplay formula or tests changed. Exact new HEAD CI required before G02/G03.

## TOTAL GAMEPLAY RECOVERY — exact CI #178
CI #178 all three parser checks and SAFE-02 warehouse migration PASS. Economy workload fails at R9 phase fixture, catalogue fails at loot roundtrip; lifecycle not run. R9 fixture previously selected FIXED below Lv10 gate; use Lv10 isolated fixture and test early rejection. Older funded field cashflow fixture explicitly exercises retained one-stage contract and six authored crops, two available Lv1. Loot fixture counts original inventory plus 30 unique new IDs and checks all identities, earned item contents and budget across JSON reload; exact reason for previous compound failure not yet proven. Independent focused tests execute after successful parser/save even if another focused suite fails; no assertion suppression. Forge craft orphan output without terminal receipt quarantined to prevent repeated XP/payroll; no refund/recovery assumption. G02–G07 not accepted, no full repo audit or Web proof. No Core/EXP/+25 changes.

## TOTAL GAMEPLAY RECOVERY & INTEGRATION — CI #179
Exact 4106fd80: parser 3/3, SAFE-02, economy workload, funded Field cashflow PASS. Paid enhancement after reload and loot exact roundtrip FAIL. Both old fixtures bypassed SaveService's lossless float64 codec; the gear transaction boundary also directly compared JSON-normalized integer/float dictionary representations. Use the real SaveService in both tests, strict recursive persisted value matching at gear/special snapshots, service credit and loot budget CAS (exact numeric values, safe integer cross-type representation only, no tolerance, no missing keys, no string-to-number conversion). Test changed values and actual pending job replay for XP and wages; retain original entitlement, frozen contract, no reprice, no Core or save format change. This is a repair candidate; exact-head CI must confirm. G02/G03 remaining consumers and Web not accepted.
