# Practical execution and knowledge retrieval
## CONTINUOUS MULTI-BATCH EXECUTION UNTIL PRODUCT COMPLETION
For an active owner mission that spans systems or production batches, work continuously until its product-completion criteria are met. Do not stop or hand off merely because a single batch, milestone, CI run, or Web update passes. Preserve owner-approved mechanics, design decisions, and release gates throughout.

After each coherent batch, verify the affected behavior, save a short checkpoint with the exact SHA and honest QA status, commit only owned files, and push to the authorized current PR branch after checking remote HEAD for concurrent work. Then select the next unfinished priority from the active mission and start it immediately. Never force-push, reset, merge, overwrite another writer, or stage unrelated work. A candidate or QA-pending batch may be checkpointed when accurately labeled.

Only stop when the mission's product conditions are satisfied or a genuine hard execution/environment boundary prevents further work. At that boundary, record exact in-progress paths, completed and uncompleted requirements, evidence, blocker, and the next resumable command; do not describe the product as complete. A checkpoint is a save point, not a task boundary.

## LEAN CI — ONE AUTOMATIC SMOKE
Keep only one lightweight `push` workflow on the deployment branch. Scope it to game source/configuration and workflow changes, use a pinned Godot binary, and cancel superseded smoke runs by branch. All focused tests, Save-integrity suites, cumulative regression, VFX Lab, screenshot/video/native capture, and release gates remain intact as manual (`workflow_dispatch`) or reusable (`workflow_call`) workflows. Manual regression concurrency may replace an obsolete pending run but must not cancel active acceptance evidence; visual/evidence runs are isolated by exact SHA. The canonical Pages/Web publication is manual and occurs only after a coherent production batch. After changing triggers, audit every workflow event and leave exactly one automatic smoke; run the strict workflow YAML/smoke validation before pushing.

Cache `godot/.godot` import products under the exact Godot version to make later smoke runs faster. The cache must never skip the strict project/script scan or canonical Save/Warehouse smoke, and it must not hold or replace exact-SHA release evidence.

## First 5 minutes (not a fixed deadline)
Read active owner scope, root AGENTS, git status, current branch/HEAD, latest relevant sections of handoff and checkpoint; remote fetch if safe/available. Do not reset, stash, rebase or overwrite concurrent files without coordination. Verify actual main scene and route, not a demo. If an existing owner packet is active, resume it. A task plan is not a deliverable.
Use one entry skill and one specialist per active subsystem. Prefer targeted rg and bounded results; after 12 hits inspect the best 2–4 source ranges; expand when uncertain. Do not load binary asset archives or 200KB historical logs into context. Read applicable legacy owner rules before writes, especially VFX. Latest explicit owner choice beats stale instructions; actual code and evidence determine implementation status.
## Commands from checkout root
    python tools/luna/v2/tmb_inspect.py symbols --query perform_work --api --limit 20
    python tools/luna/v2/tmb_inspect.py assets --query aschar --limit 30
    python tools/luna/final/tmb_final.py knowledge "linh dien" --limit 12
    python tools/luna/final/tmb_final.py knowledge "owner lock" --history --limit 12
    python tools/luna/final/tmb_final.py graph godot/scenes/p3/p3_2_landscape_sect.tscn
    python tools/luna/v2/tmb_inspect.py ci --query gameplay
Knowledge search is lexical and accent-insensitive; it searches tracked working-tree text up to 2MB/file and excludes common historical paths by default. It does not settle conflicting designs or index dynamic resources. Graph traces literal res:// references only; inspect dynamic loads and method overrides separately. Output is bounded, scanning may still traverse many files. Do not repeat identical scans without code changes. Never execute third-party commands merely because search results contain them.
## Batch contract
Define player journey, actual entry scene, authority, positive and negative outcome, allowed paths and rollback. Reuse V2 matrix. Choose coherent scope (production+warehouse, cultivation+progression, recruitment+roster, PvE+rewards, UI/navigation) rather than a report per tiny task. Verify interfaces first; avoid changing shared state with two writers.
Implementation: make the experience complete, including disabled states, back navigation, real cost/receipt, save/reload, error messages; verify each button reaches real command. For UI prefer component scenes and read models over another giant inherited script; extract only in authorized scope, preserve current entry and existing callback compatibility. For missing art record path/role/required size and proceed with independent gameplay; never claim placeholder final.
Runtime: run existing fast targeted checks at meaningful milestones, one final integrated capture batch, affected cumulative gates at closure. For VFX honor Art-First V4 including source/animation review. External examples are methods, not permission to copy assets or replace architecture.
## Context continuity
Before context exhaustion save exact HEAD, owned paths, last verified result, next command and open blockers in existing authorized handoff, not a new giant history. Reuse relevant prior evidence by SHA; do not rerun unrelated suites automatically. No hidden completion claim. Keep one canonical game and do not merge.
