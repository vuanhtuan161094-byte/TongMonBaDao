# Live-source orientation and API authority
Snapshot 6925e535. Actual main scene godot/scenes/p3/p3_2_landscape_sect.tscn attaches art05_onegame_cinematic_ui.gd -> art02_onegame_visual_layer.gd -> p3_2_landscape_sect.gd -> p3_1_landscape_sect.gd. P3.2 ~11702 lines / 399 funcs; ART05 ~2172 lines / 66 funcs. Do not create a fifth broad inheritance layer.
## Route by task
| Intent | Source directories/files to verify | Trace |
|---|---|---|
| Screen open/close | presentation/art05_onegame_cinematic_ui.gd, p3_2_landscape_sect.gd | _open_player_building, _open_building, _dismiss_facility_screens |
| Facilities | presentation/uiux/tri_facility_live_adapter_v1.gd, sect_ui_theme_v1.gd; simulation/building | _build_building_operation_panel, _refresh_building_operation_content, _facility_fullscreen_reflow |
| Production | simulation/workforce/workforce_system.gd, building, resource; presentation/p3/sect_production_worksite_cue.gd | perform_work, active_worker_ids; One Active Job; actual receipt |
| Warehouse | simulation/resource, equipment; existing p3_o1_canonical_warehouse_ui_test.gd | quantity, available_quantity, set_rule, can_craft; never fake deposits |
| Recruit | simulation/recruitment; presentation/dan_tien_screen_v2.gd, uiux/dan_tien_screen_b1_v1.gd | candidate -> canonical recruit -> state -> save |
| Combat/PvE | simulation/combat/pve_p0_commands_v1.gd, pve_distributed_world_v1.gd, pve_per_kill_reward_v1.gd, combat_system.gd; presentation/p3/pve_live_world_map_v1.gd | target, cast, hit, receipt, respawn; V2 math unchanged |
| Save/time | simulation/save/save_service.gd; simulation/core/simulation_runtime_owner_v2.gd, simulation_runtime_clock_v2.gd, simulation_scheduler.gd, live_game_runtime_v2.gd | existing authority, isolated save in tests |
| Art | presentation/p3/aschar_visual_identity_v1.gd, pve_aschar_frame_renderer_v1.gd, sect_map_presentation.gd, sect_isometric_world_v1.gd, tmb_*building*.gd | runtime path, identity, projection, source approval |
Paths relative to godot/src unless specified. Names listed are search anchors, not guaranteed stable public API. Use symbols --query NAME --api for simulation declarations; inspect complete function and callers before write. Verify effective override by comparing class inheritance and scene attachment. Source map covers tracked GDScript; generated and dynamic calls are not resolved.
## Migration protocol (proposal only)
Freeze behavior via current focused tests and before screenshots. Extract one authorized facility view from ART05/P3.2 into a reusable Control scene with explicit read model and command signals; game shell owns navigation. Pass existing controller explicitly; avoid scene sibling paths and new global state. Keep one save/scheduler/warehouse and public callback compatibility. Remove obsolete UI only once its actual interactions and existing tests pass. Next facility only after current extraction; large batch can contain several independent views under one writer. Do not restructure combat or production state merely to simplify presentation.
