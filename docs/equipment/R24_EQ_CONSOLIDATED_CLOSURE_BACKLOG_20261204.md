# EQ01–EQ08 consolidated closure backlog (2026-12-04)
Baseline audit 15c16d1c; implementation parent 8541d93d8bbbe5deff3560b5a81488adcb8bbeae. 143 raw findings (9/15/16/18/18/24/25/18), including QA and design decisions, not 143 independent bugs. Preserve original locked specs. EQ04 fallback is design-compliant; local blueprint 6%, named 10%. No change to odds, grades, +25, EXP, Core or ownership boundaries.
| ID | Scope | EQ | Owner |
|---|---|---|---|
| C01 | Template, weapon family, provenance | 01,05,06,07 | A |
| C02 | Ownership/slots/reservation/release | 06,07 | A |
| C03 | Exactly-once job settlement | 05,07 | A+B |
| C04 | Save/queue invariants | 01,02,06,07 | A |
| C05 | Cancel/reassign/pause/release | 06,07 | A+B |
| C06 | Frozen BOM, fees, RNG, wages, service | 02,05,07 | A+B |
| C07 | Migration/overflow/legacy | 01,02,04,07 | A |
| C08 | Service-credit validation and formula | 02,06 | A+B |
| C09 | Promotion/fodder/pity/ascend/transfer | 02 | A |
| C10 | Seven unsupported affixes | 03 | A |
| C11 | Reroll vacancies, multi-line locks | 02,03 | A+B |
| C12 | Chan Van dormancy and rollback | 02,03,07 | A |
| C13 | Set effects, generations | 02,04 | A |
| C14 | Profession consumer, Mộc Linh units | 03,04,06 | A+B |
| C15 | Combat stacking, ICD, +25 | 03,04 | A |
| C16 | Supply, mines and production gates | 05,08 | B+A |
| C17 | Salvage, confirmation, zero recovery | 02,05 | A+B |
| C18 | Monster roster, elite, three boss ranks | 05,08 | A |
| C19 | Finite/continuous loot and boss rights | 01,05,08 | A |
| C20 | Loot budget/receipt/pending/replay | 05,07,08 | A |
| C21 | Region eligibility and occupation gates | 05,07,08 | A+B |
| C22 | Valuation and investment | 04,06 | B+A |
| C23 | Market/wallet/reserve | 06 | A+B |
| C24 | Build/profession AI and locks | 06 | A |
| C25 | Preview/quote/adapters | 01–08 | A+UI |
| C26 | 30-realm income/cost/capacity | 04,05,06 | B |
| C27 | Scheduler/receipt scaling | 07 | A+B |
| C28 | Catalogue/migration/job acceptance | 01–07 | A+B |
| C29 | Earned 30-realm PvE E2E | 01–08 | A |
| C30 | Exact HEAD Web | 01–08 | A+B+UI |

> **Historical C01–C30 trace index only (2026-12-07).** A/B are module boundaries, not separate writers/work queues. The original 143 observations, R1–R4 progress and historical batch order remain in the [exact original file](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/5d08025ccfb30ced32fd759a7ec963c9055e6a27/docs/equipment/R24_EQ_CONSOLIDATED_CLOSURE_BACKLOG_20261204.md). Current debt/implementation state exclusively in [CURRENT_CHECKPOINT](../../CURRENT_CHECKPOINT.md#tmb-current-status). Current contracts: [EQ01–07](R24_TOTAL_EQUIPMENT_REFOUNDATION_EQ01_EQ07_20261204.md), [EQ08](R24_EQ08_LOOT_AND_CROSS_SYSTEM_INTEGRATION_20261204.md), [R4](../operations/luna/ONE_GAME_CROSS_SYSTEM_TRANSACTION_CONTRACT_R4.md). Historical C IDs remain usable as evidence labels; no duplicate implementation, old prices or implicit new work.
