# Start ONE GAME — TMB
## Mandatory read route
1. Fetch live PR72 HEAD on `integration/pve-p0-playable-ui-20261103`. [CURRENT_CHECKPOINT](../../../CURRENT_CHECKPOINT.md#tmb-current-status) current markers + [NEXT_CHAT_HANDOFF](../../../NEXT_CHAT_HANDOFF.md) + [AGENTS](../../../AGENTS.md). Historical SHAs are not latest runtime.
2. [Master](../../GAME_SYSTEM_ARCHITECTURE.md#master-game-design--active-integration-map) and [Decision register](../../decisions/README.md): check exact design scope/namespace, supersession and HOLD; design approval is not implementation.
3. [GAMEPLAY_INDEX.json](GAMEPLAY_INDEX.json): choose affected domains; read their actual required docs and direct affected dependency contracts. Inspect canonical code/data, source and consumer; economy proposals require D16/R24 decisions and affected source rows, not wholesale numeric table ingestion.
4. Relevant existing exact-SHA evidence; separate focused fixture, earned, native, owner visual and Web. No fake acceptance, redundant QA, speculative redesign or activation.
5. Implement authorized scope only; coordinate shared writer paths and expected-HEAD update. Update relevant checkpoint row/original source evidence, not a duplicate progress log. Historical exact snapshot only when needed.

## Ownership / tools
- [Product contract](PRODUCT_CONTRACT.md), [Unified gameplay](ONE_GAME_UNIFIED_GAMEPLAY_EXECUTION.md), [Cross-system transaction contract](ONE_GAME_CROSS_SYSTEM_TRANSACTION_CONTRACT_R4.md). UI/UX owns presentation; art owner owns source/visual gate; shared state/CI coordinated.
- `python tools/luna/tmb_context.py --domain pve boss` (or economy/skills/equipment/etc) bounded discovery; `--history` only for trace. Existing keys kept; dependency graph is read guidance, not automatic broad scan. Use `.agents/skills/tmb-luna-final/SKILL.md` and applicable legacy policy for scoped execution/gates.
- ONE GAME, Web only, EXP/Core/Boss/+25 LOCK, ECONOMY FREEZE, VFX HOLD. No new branch, force, cancellation, merge, rig, Codex Cloud, public release inference or personal Save access.
- CURRENT_CHECKPOINT is sole active status; NEXT_CHAT_HANDOFF is pointer. Archive exact original before compaction, keep existing source files/IDs and links.

## Active context boundary
Both context commands share one routing filter and preserve the declared read_first order. Global default discovery uses common core/explicit execution references and Godot runtime source/data/scenes; choose --domain ci for QA scripts/workflows and the relevant art domain for art tools. Knowledge results expose read_first and scoped section_hints separately from lexical excerpts; index metadata and historical pins are not ranked authority. Select `--domain save`, `--domain economy`, etc. to include only that domain's routed documents and source roots. Retired paths and original pins are in GAMEPLAY_INDEX `documentation_lifecycle`. Read exact scoped authority and current status directly; use `--history` only for trace. Superseded evidence is not permission, and no task expands into another Q gate without owner authorization.

Example: `python tools/luna/tmb_context.py --domain save pending_cast`; `python tools/luna/final/tmb_final.py knowledge "pending_cast" --domain save`. Select another domain only when a proven producer/consumer requires it. Use --history without --domain for broad historical lookup.
