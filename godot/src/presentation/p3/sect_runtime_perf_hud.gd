extends Node
## PERF-WEB-01: optional on-device telemetry, never gameplay or Save authority.
## Press F8 while playing the canonical Web/Windows Godot game to toggle.
## The panel is normally hidden and does not run a frame sampler until enabled.

const SAMPLE_LIMIT := 180
const SAMPLE_REFRESH_SECONDS := 0.5
var _enabled := false
var _hud: Panel
var _readout: Label
var _samples_ms: Array[float] = []
var _refresh_elapsed := 0.0
var _probe_baseline: Dictionary = {}
var _probe_started_msec := 0

func _ready() -> void:
    _hud = Panel.new()
    _hud.name = "RuntimePerfNumbers"
    _hud.position = Vector2(989,86)
    _hud.size = Vector2(273,132)
    _hud.z_index = 180
    _hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var frame := StyleBoxFlat.new()
    frame.bg_color = Color(0.014,0.073,0.085,0.94)
    frame.border_color = Color(0.94,0.77,0.42,0.90)
    frame.set_border_width_all(1)
    frame.set_corner_radius_all(9)
    _hud.add_theme_stylebox_override("panel",frame)
    var label := Label.new()
    label.name = "RuntimePerfReadout"
    label.position = Vector2(12,6)
    label.size = Vector2(252,120)
    label.add_theme_font_size_override("font_size",13)
    label.add_theme_color_override("font_color",Color(0.97,0.94,0.84))
    label.text = "FPS: đo khi có khung hình\nP95/P99: —\nGodot memory/nodes: —\nNhấn F8 để đóng"
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _hud.add_child(label)
    _readout = label
    var host := get_parent() as Control
    if host != null:
        host.add_child(_hud)
    else:
        add_child(_hud)
    _hud.visible = false
    set_process(false)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey:
        var key := event as InputEventKey
        if key.pressed and not key.echo and key.keycode == KEY_F8:
            toggle()
            get_viewport().set_input_as_handled()

func toggle() -> void:
    _enabled = not _enabled
    _hud.visible = _enabled
    _samples_ms.clear()
    _refresh_elapsed = 0.0
    set_process(_enabled)
    var host := get_parent()
    if host != null and host.has_method("_native_map_active"):
        host.set("runtime_perf_probe_enabled",_enabled and bool(host.call("_native_map_active")))
        if _enabled:
            _probe_baseline = (host.get("runtime_perf_probe_totals") as Dictionary).duplicate()
            _probe_started_msec = Time.get_ticks_msec()
    if _enabled:
        _readout.text = "FPS: đang đo...\nP95/P99: —\nGodot memory/nodes: —\nF8: đóng"

func _process(delta: float) -> void:
    if not _enabled:
        return
    var elapsed_ms := maxf(0.01,delta * 1000.0)
    _samples_ms.append(elapsed_ms)
    if _samples_ms.size() > SAMPLE_LIMIT:
        _samples_ms.remove_at(0)
    _refresh_elapsed += delta
    if _refresh_elapsed < SAMPLE_REFRESH_SECONDS or _samples_ms.size() < 8:
        return
    _refresh_elapsed = 0.0
    var sorted := _samples_ms.duplicate()
    sorted.sort()
    var total_ms := 0.0
    for value in _samples_ms:
        total_ms += value
    var mean_ms := total_ms/maxf(1.0,float(_samples_ms.size()))
    var p95_index := clampi(ceili(float(sorted.size()) * 0.95) - 1,0,sorted.size()-1)
    var p99_index := clampi(ceili(float(sorted.size()) * 0.99) - 1,0,sorted.size()-1)
    var slow_count := maxi(1,ceili(float(sorted.size()) * 0.01))
    var slow_total := 0.0
    for index in range(sorted.size()-slow_count,sorted.size()):
        slow_total += sorted[index]
    var low_fps := 1000.0/maxf(0.01,slow_total/float(slow_count))
    var memory_bytes := int(Performance.get_monitor(Performance.MEMORY_STATIC))
    var memory_display := "—" if memory_bytes <= 0 else "%.0f" % (float(memory_bytes)/1048576.0)
    var node_count := get_tree().get_node_count() if get_tree() != null else 0
    var object_count := int(Performance.get_monitor(Performance.OBJECT_COUNT))
    _readout.text = ("FPS %.0f  |  1%% low %.0f\n"
        + "P95 %.1f  |  P99 %.1f ms\n"
        + "Frame %.1f  |  CPU %.1f ms\n"
        + "Godot %s MB  |  Nodes %d\nF8: đóng") % [
            1000.0/maxf(0.01,mean_ms),low_fps,
            sorted[p95_index],sorted[p99_index],
            sorted[sorted.size()-1],Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
            memory_display,node_count]
    # F8-only counters, in the existing sampled record. Monitor zeroes on
    # unsupported render backends are not evidence of zero rendering cost.
    var record := {"samples":_samples_ms.size(),"fps":1000.0/maxf(0.01,mean_ms),"p95_ms":sorted[p95_index],"p99_ms":sorted[p99_index],"one_percent_low_fps":low_fps,"max_ms":sorted[sorted.size()-1],"cpu_ms":Performance.get_monitor(Performance.TIME_PROCESS)*1000.0,
        "physics_ms":Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.0,
        "godot_memory_static_bytes":memory_bytes if memory_bytes > 0 else null,
        "godot_object_count":object_count,
        "godot_node_count":node_count,
        "render_draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
        "render_objects":Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
        "render_primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)}
    var host := get_parent()
    if host != null and host.has_method("_native_map_active") and host.call("_native_map_active"):
        var world = host.get("iso_world")
        var viewport = host.get("iso_viewport")
        var actors: Dictionary = host.get("actor_nodes")
        var far_count := 0
        for value in actors.values():
            var actor := value as ModularDiscipleActor
            if is_instance_valid(actor) and actor.native_far_lod:
                far_count += 1
        record["native_draw_revision"] = world.draw_revision if is_instance_valid(world) else -1
        record["native_viewport_update_mode"] = viewport.render_target_update_mode if is_instance_valid(viewport) else -1
        record["native_actor_count"] = actors.size()
        record["native_far_actor_count"] = far_count
        record["native_tween_count"] = (host.get("actor_position_tweens") as Dictionary).size()
        record["native_zoom"] = float(host.get("map_zoom"))
        if is_instance_valid(world) and world.camera!=null:
            record["native_actual_zoom"]=world.camera.zoom.x
            record["native_texture_lod"]=world.native_texture_lod_receipt()
        var vram:=int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED))
        var texture_mem:=int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))
        record["render_video_memory_bytes"]=vram if vram>0 else null
        record["render_texture_memory_bytes"]=texture_mem if texture_mem>0 else null
        if not _probe_baseline.is_empty():
            var totals: Dictionary = host.get("runtime_perf_probe_totals")
            var probe: Dictionary = {"window_ms":Time.get_ticks_msec()-_probe_started_msec}
            for key in totals:
                probe[key] = int(totals[key])-int(_probe_baseline.get(key,0))
            record["native_runtime_probe"] = probe
    print("SECT_RUNTIME_PERF "+JSON.stringify(record))
