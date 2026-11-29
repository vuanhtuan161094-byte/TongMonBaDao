# FINAL handoff — TMB Luna Max
One entry: .agents/skills/tmb-luna-final/SKILL.md. V1/V2 remain reusable; do not read them all at startup. The root AGENTS routes new tasks here without expanding permissions.
- PLAYBOOK.md: context budget, repo routing, command recipes and substantial batch execution.
- VISUAL_REVIEW.md: before/after, UI and map, actor/VFX and review rubric.
- RECOVERY_AND_EVAL.md: failure isolation, continuation and controlled benchmark.
- HANDOFF_PROMPT.md: single Vietnamese prompt.
- tools/luna/final/tmb_final.py: Python 3.9+ knowledge retrieval and literal res:// dependency graph; optional Pillow for raster comparison/similarity. No installation or external service automatically.
- V2 tools/luna/v2/tmb_inspect.py: existing symbol/API/assets/CI/Web/evidence/benchmark helpers.
## Verified versus pending
The final Python script was syntax-checked and unit-smoke-tested locally on synthetic inputs: Vietnamese accent search, history exclusion, incoming/outgoing links, image similarity, unchanged/changed pixel comparison, review sheet and overwrite rejection. Git blob d44136198ca047a18e71155104d6222cd92920ca matches the tested bytes. This is not a full TMB checkout test or Godot/gameplay acceptance. No measured Codex usage improvement yet. No image model or aesthetic classifier embedded. PNG/JPEG/WebP search is coarse dHash, filtered and capped, not complete semantic retrieval.
Runtime changes and workflow rewiring are NOT included in this kit; defer to authorized owner task. Use same integration branch PR #72; do not merge. Research: OpenAI progressive disclosure and skill evals (https://developers.openai.com/blog/rethinking-skills-and-prompts-for-gpt-6-astra and https://developers.openai.com/blog/eval-skills); Godot viewport capture (https://docs.godotengine.org/en/stable/tutorials/rendering/viewports.html); GitHub reusable workflows (https://docs.github.com/en/actions/concepts/workflows-and-actions/reusing-workflow-configurations). Prior reference research remains in V2 RESEARCH.md.
