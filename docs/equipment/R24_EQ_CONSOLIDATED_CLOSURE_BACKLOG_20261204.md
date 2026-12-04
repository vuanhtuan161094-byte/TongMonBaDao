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
Batch order: transaction/save (C01–08,C17); build (C09–15); earned sources (C16,C18–21); trade/AI (C22–26); hardening (C27–29); exact Web (C30).
R1 candidate: durable forge completion receipts, replay guard, R24 save boundary, frozen enhancement service, migration remainder, provenance shape/family checks, storage/slot validation, paid salvage basis and dismantle evidence, copy-before-mutation. Partial: cancellation/reassignment and wage treatment require B's remaining labor/refund policy; strict historical provenance, all old prepaid schemas, frozen artifact/talisman outputs, complete queue snapshot and sequence checks, zero-refund recovery confirmation, full validation/QA remain open. No claim of PASS until exact HEAD CI and Web evidence.

R1 continuation: C05 limited native cancel/reassign commands and receipts; same-tick material return, no fee refund, no accrued-wage cancellation; started paid jobs remain blocked pending B. C04 raw equipment shape, queue input/sequence and receipt checks; C17 confirmed zero-refund recovery; full UI confirmation and legacy provenance reconciliation remain open.

R2 continuation: C01/C17 paid salvage uses capital/settlement authority; C04/C06 frozen item snapshots and work clock checks; frozen artifact refinement chance and talisman craft charges; C05 prospective wholly-active partial cancellation through canonical wage settlement (pro-rata frozen contract, requires B review); elapsed zero-wage research/upgrade reassignment. C08 six-grade fee delta only, remaining coefficient and service provenance pending. Historical/passive/absent-payee cancellation and paid reassignment not closed. Exact CI/Web pending.

R2 second batch: authenticated service receipt, no metadata credit waiver, trusted frozen salvage retained; confirmed paid same-band whole-active material/craft handoff with wage segment and preserved job/RNG, no invented wage rate. Broader handoffs/legacy or passive labor/absent-payee liabilities still require B, exact Web pending.

R3 integration: transplant all R2B hunks on R10 HEAD 7177e0d1 without replacing shared symbols. Strict service kind and receipt binding, paid handoff chain/contract conservation checks and terminal history, regression fixture for forged credit and malformed handoff. No historical credit invented; legacy credit reconciliation, broader specialized/passive handoff, UI and exact HEAD Web still open. CI pending.

R4: shared contract at docs/operations/luna/ONE_GAME_CROSS_SYSTEM_TRANSACTION_CONTRACT_R4.md. C04/C06 special-item snapshots and terminal handoff validation; C08 reject missing receipt even for empty credit; C03 canonical wage receipt delivery metadata; C05 cancellation retains handoff lineage. B R12 preserved. Specialized/passive/multi-band handoff, historic service/provenance reconciliation and exact CI/Web remain open; not final closure.
