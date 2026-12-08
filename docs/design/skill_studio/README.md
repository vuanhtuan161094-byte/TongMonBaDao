# SKILL STUDIO — S03 / ONE GAME / PR72
**W01–W04 DESIGN FREEZE · Q05 PARKED.** S03 extends the existing S02 master design workspace with local-only draft authoring. Derived canonical design views remain read-only, NOT a second Atlas, another game, an owner approval or runtime authority.

## Open
From the repository root run `python -m http.server 8765 --bind 127.0.0.1 --directory docs/design/skill_studio`, then open [local Studio](http://127.0.0.1:8765/Studio.html). [Studio.html](Studio.html) · [INDEX](INDEX.json) · [BRANCHES.jsonl](BRANCHES.jsonl) · [DESIGN_CONTRACT](DESIGN_CONTRACT.json) · [SHARED](SHARED.json).
Tree shows exact family nodes and source parent edges; raw numeric A/B comparison is **SOURCE**, not selected overlay. Inspect frozen direction loop and tradeoffs, 48 build templates and exact references; source values/older proposals never overwrite later decisions. Compare two branches only when explicitly selected; documented cross-school interactions are separate from unknown pair interactions. Scope packet is read-only; live HEAD must be fetched before any new task. No canonical design writes while frozen; S03 local draft editing is not research or approval.

## S03 — Skill Design Workbench
Open the Workbench S03 tab in the same Studio. Pick one exact branch, family, ID, direction or build. Existing exact ID/build selection prefills the scope. Frozen source and register pointers are displayed separately from two **draft alternatives A/B** (not Immortal lineages). Edit structured design fields, source and consumer locators (path + full commit + pointer/symbol), compare nonempty fields against each other and available frozen references, and record local PENDING/PREFER_A/PREFER_B/HOLD/REJECT_BOTH plus rationale. Preference is not owner approval.
Local storage is per exact scope; autosave and explicit save, JSON export/import, and explicit confirmed reset. Do not use this as canonical storage; export important drafts before changing browser/origin. Imported scope/schema must match and stale pins block packet export; no automatic rebase. Unknown baseline fields remain UNKNOWN. Structural conflicts include missing fields/locators, local rationale, identical alternatives, stale pin, existing alias/rare/label HOLD and heuristic LOCK text. Locator supplied is not verified. No semantic conflict/consumer validation claimed. Browser packet includes fixed authority, local alternatives, delta keys and blockers; live_head=null, approval NOT_GRANTED, 12,000 characters max, reject oversize rather than truncate. No network writes, no canonical edit, no actual W01–W04 research. Fetch live HEAD and obtain separate owner authorization before applying any delta.
[Workbench.js](Workbench.js) is tooling only; S01/S02 derived files and generation unchanged.

## Bounded retrieval
Fetch live Draft PR72 HEAD. Read only [CURRENT_CHECKPOINT](../../../CURRENT_CHECKPOINT.md) skills/Q05 and exact [W04 frozen selection](../TMB_SKILL_STUDIO_HANDOFF.json) when relevant. Use one branch / exact ID / family / direction / build; only one explicit comparison branch. Never put full Atlas/register in model context. CLI:
```sh
node tools/luna/skill_studio.mjs context spear/pha_tran_thuong - spear/pha_tran_thuong/b
node tools/luna/skill_studio.mjs family tmb.skill.spear.pha_tran_thuong.ultimate
node tools/luna/skill_studio.mjs source tmb.skill.spear.pha_tran_thuong.ultimate.divine.b
node tools/luna/skill_studio.mjs build blade/cuong_dao/a W02W03-B01
node tools/luna/skill_studio.mjs compare sword/ngu_kiem spear/pha_tran_thuong "geometry versus armor opening"
node tools/luna/skill_studio.mjs packet spear/pha_tran_thuong - spear/pha_tran_thuong/b
node tools/luna/skill_studio.mjs verify
```
S01 index/branch/id/direction/decision/reg/refs remain; page default 16/max64, 16,000-character hard cap; S02 scoped commands cap 12,000 characters, reject oversize rather than silently truncate. Browser reads one selected shard plus shared authority only when needed, optional second shard only for explicit comparison. Machine parse exact JSON pointer/source record with connector; no raw full-register output. Size limits are character budgets, not measured tokens. Original raw register is a single long line.

## Canonical source and statuses
- [Register](../TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json), [Atlas](../TMB_TOTAL_SKILL_ATLAS.html), [W04 handoff](../TMB_SKILL_STUDIO_HANDOFF.json), combat source/presentation unmodified. Exact previous evidence remains in Git. Current derived data pin d476f4b3b19b936d2ea5522547217fb332b19e88. 2,196 exact IDs, 420 families, 36 branches +12 common groups; 12 W01–W04 detailed branches, 24 earlier-reference branches; 24 directions, 48 alternative builds, 528 normal-stage bindings, 3 W04 design-selected signatures implementation HOLD.
- 183 Chưởng Tu source aliases remain HOLD; branch label conflicts remain visible using original source/master/Atlas labels (do not auto-resolve). Rare nodes, Root OFF, all LOCK/HOLD, W04 four/22 + A04/P01 research, all other Q gates unchanged.
- DESIGN_CONTRACT separates source, prior branch proposal, consolidated direction, owner selection, runtime, and evidence. Schema is a workflow requirement, not approval of additional mechanics. Future delta only after explicit owner reopening; exact producer/consumer, causal loop, cost/cap/expiry, fallback, counterplay, foundation/talent/gear, lineage and role interaction; unknown stays unknown. Update original canonical files and one affected checkpoint row, never duplicate status. `refresh <exact-current-HEAD>` regenerates derived navigation from approved committed canonical sources; `verify` checks derived data and pins, not gameplay QA. Existing S01 source counts remain fixed. No runtime/Save/CI/VFX/main changes.
