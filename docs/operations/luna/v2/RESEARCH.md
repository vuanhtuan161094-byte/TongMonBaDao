# Reference research — decisions for TMB
Reviewed public source structure and documentation, no external source copied into runtime.
- GDQuest https://github.com/gdquest-demos/godot-design-patterns : godot/finite_state_machine contains node_version/simple_version/without_states. Compare small explicit state transitions; use for presentation state, not replace existing scheduler or Combat V2. Inspect source/license before importing.
- Godot official https://github.com/godotengine/godot-demo-projects/tree/master/gui/theming_override : inspected test.tscn uses StyleBoxFlat plus PanelContainer/MarginContainer/VBoxContainer. Central theme and nested containers, not palette overrides on each screen.
- Godot official https://github.com/godotengine/godot-demo-projects/tree/master/gui/control_gallery : inspected control_gallery.tscn uses HSplitContainer/PanelContainer/VBoxContainer. Useful for control states/layout, not aesthetic target. Master demos may target later engine; adapt to 4.7.2, do not import blindly.
- https://docs.godotengine.org/en/stable/tutorials/best_practices/scene_organization.html : dependency injection and self-contained scenes -> shell + facility view + explicit read model, no new global.
- https://docs.godotengine.org/en/latest/tutorials/export/exporting_for_web.html : preserve renderer/export compatibility, choose texture format by target and measure payload.
- https://docs.github.com/en/actions/how-tos/reuse-automations/reuse-workflows : extract common setup later with exact SHA/cache keys; no workflow changes in kit.
- https://developers.openai.com/blog/eval-skills and https://developers.openai.com/cookbook/examples/codex/iterating-development-workflows-with-codex : progressive disclosure, reusable scripts, eval on same task. Skill is procedural and bounded; benchmark before claiming savings.
No proprietary game assets or external dependency installation. Refer to owner-approved images and existing repo asset registry for visual quality.
