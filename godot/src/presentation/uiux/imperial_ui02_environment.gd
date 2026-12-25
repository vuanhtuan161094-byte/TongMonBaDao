extends Node2D
## Native R1 only: retained child layers using verified source geometry, not
## speculative placement or any weather/gameplay authority.
const SPACE = preload("res://src/presentation/p3/map01_imperial_space.gd")
const FX = preload("res://src/presentation/uiux/imperial_ui02_fx.gd")
const QUALITY = preload("res://src/presentation/uiux/sect_quality_visual_v1.gd")
const LIVING_SKY = preload("res://src/presentation/uiux/shaders/imperial_living_sky_v1.gdshader")
const LIVING_WATER = preload("res://src/presentation/uiux/shaders/imperial_living_water_v1.gdshader")
const WATER_PATH := "res://art/uiux/imperial_ui02/vfx/water_reflection.png"
const PETAL_POOL := 4
# At 12% core overview CI348 repeatedly paid the native terrain redraw
# cost for subpixel atmospheric motion. Keep baked R1 art at overview.
const DETAIL_FX_MIN_ZOOM := 0.18
var _space: SPACE
var _petals: Array[Control] = []
var _ridges: Array[Dictionary] = []
var _water: Array[Dictionary] = []
var _clock := 0.0
var _enabled_last := false
var _reduced_last := false
# Presentation-local cycle only; no Save or canonical economy clock changes.
# Default starts at a bright clear day. Preview is an explicit test seam,
# not a second map or gameplay state machine.
var _weather_clock := 0.0
var _weather_preview := -1.0
var _weather_surface: ColorRect
var _weather_material: ShaderMaterial
var _weather_last: Dictionary = {}

static func living_weather_at(seconds: float) -> Dictionary:
    var elapsed := maxf(0.0,seconds)
    var day := fposmod(elapsed/1200.0+0.42,1.0)
    var daylight := smoothstep(0.16,0.32,day)*(1.0-smoothstep(0.67,0.83,day))
    var warmth := maxf(1.0-smoothstep(0.0,0.14,absf(day-0.25)),1.0-smoothstep(0.0,0.14,absf(day-0.75)))
    var w := fposmod(elapsed,420.0)
    var fog := smoothstep(68.0,82.0,w)*(1.0-smoothstep(112.0,126.0,w))
    var rain := smoothstep(120.0,142.0,w)*(1.0-smoothstep(242.0,265.0,w))
    var storm := smoothstep(176.0,195.0,w)*(1.0-smoothstep(214.0,235.0,w))
    # Snow is a distinct visual preview; normal plains do not snow on
    # every cycle. The caller may select it through the preview seam.
    var snow := 0.0
    var overcast := clampf(rain*0.72+storm*0.26+fog*0.22,0.0,1.0)
    var wind := clampf(0.12+rain*0.28+storm*0.56,0.0,1.0)
    var label := "Giông" if storm>0.45 else ("Mưa" if rain>0.3 else ("Sương" if fog>0.3 else "Trời quang"))
    var period := "Đêm" if daylight<0.22 else ("Bình minh" if day<0.32 else ("Hoàng hôn" if day>0.67 else "Ban ngày"))
    return {"daylight":daylight,"warmth":warmth,"overcast":overcast,"mist":fog+rain*0.15,
        "rain":rain,"snow":snow,"wind":wind,"sun_side":clampf((day-0.18)/0.64,0.0,1.0),
        "label":label+" · "+period}

func set_living_weather_preview(seconds: float = -1.0) -> void:
    _weather_preview = seconds

func living_weather_snapshot() -> Dictionary:
    return _weather_last.duplicate(true)

func _configure_weather_surface() -> void:
    # Screen-local sibling shares the EXISTING clipped map host, not the
    # moving world transform; the HUD/actor overlay stays in its old order.
    var host := get_parent() as Control
    if host == null:
        return
    _weather_surface = ColorRect.new()
    _weather_surface.name = "ImperialLivingWeather"
    _weather_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _weather_surface.color = Color.WHITE
    _weather_material = ShaderMaterial.new()
    _weather_material.shader = LIVING_SKY
    _weather_surface.material = _weather_material
    host.add_child(_weather_surface)
    _weather_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _weather_surface.hide()

func _exit_tree() -> void:
    if is_instance_valid(_weather_surface) and not _weather_surface.is_queued_for_deletion():
        _weather_surface.queue_free()

func _sync_living_weather(delta: float, permitted: bool, viewport_extent: Vector2) -> void:
    if not is_instance_valid(_weather_surface):
        return
    _weather_surface.visible = permitted
    if not permitted:
        return
    if not QUALITY.reduced_motion and _weather_preview < 0.0:
        _weather_clock = fposmod(_weather_clock+maxf(0.0,delta),8400.0)
    var seconds := _weather_preview if _weather_preview>=0.0 else _weather_clock
    var snapshot := living_weather_at(seconds)
    # Explicit snow proof preset, not automatic seasonal simulation.
    if _weather_preview>=8400.0:
        snapshot["snow"]=0.85
        snapshot["rain"]=0.0
        snapshot["overcast"]=0.68
        snapshot["mist"]=0.28
        snapshot["label"]="Tuyết · Xem thử"
    _weather_last = snapshot
    for key: String in ["daylight","warmth","overcast","mist","rain","snow","wind","sun_side"]:
        _weather_material.set_shader_parameter(key,float(snapshot[key]))
    _weather_material.set_shader_parameter("phase",seconds)
    _weather_material.set_shader_parameter("motion",0.0 if QUALITY.reduced_motion else 1.0)
    _weather_material.set_shader_parameter("viewport_extent",viewport_extent)
    for row in _water:
        var mat: ShaderMaterial = row["material"]
        for key: String in ["daylight","warmth","rain","wind","sun_side"]:
            mat.set_shader_parameter(key,float(snapshot[key]))
        mat.set_shader_parameter("phase",seconds)
        mat.set_shader_parameter("motion",0.0 if QUALITY.reduced_motion else 1.0)


func _node_fx(kind: String, opacity: float) -> Control:
    var node: Control = FX.new()
    node.name = "Imperial_"+kind
    node.mouse_filter = Control.MOUSE_FILTER_IGNORE
    node.modulate.a = opacity
    add_child(node,true)
    node.hide()
    return node

func configure(space: SPACE) -> void:
    _space = space
    for i in range(PETAL_POOL):
        _petals.append(_node_fx("petals",0.75))
    # Three peripheral sectors, actual heightfield maxima. No arbitrary
    # screen/sky coordinate or invented mountain polygon.
    var peaks: Array[Dictionary] = [{},{},{}]
    for iy in range(0,space.grid_size.y,4):
        for ix in range(0,space.grid_size.x,4):
            var xy := space.grid_origin+Vector2(ix,iy)*space.grid_step
            var sector := -1
            if xy.y < 0.0:
                sector = 0
            elif xy.x < 0.0:
                sector = 1
            elif xy.x > 184.0:
                sector = 2
            if sector < 0:
                continue
            var height := space.height_at(xy)
            if not is_finite(height) or height < 4.0:
                continue
            if peaks[sector].is_empty() or height > float(peaks[sector]["height"]):
                peaks[sector] = {"xy":xy,"height":height}
    for peak in peaks:
        if peak.is_empty():
            continue
        var center := space.project_native(peak["xy"],float(peak["height"]))
        _ridges.append({"node":_node_fx("mountain_mist",0.38),"mode":"mountain_mist",
            "rect":Rect2(center-Vector2(150,52),Vector2(300,104))})
        _ridges.append({"node":_node_fx("clouds",0.40),"mode":"clouds",
            "rect":Rect2(center-Vector2(180,165),Vector2(360,130))})
    _register_water(space)
    _configure_weather_surface()

func _level(row: Dictionary, y: float) -> float:
    var levels: Array = row.get("levels",[])
    if levels.is_empty():
        return NAN
    if y <= float(levels[0][0]):
        return float(levels[0][1])
    for i in range(1,levels.size()):
        var a: Array = levels[i-1]
        var b: Array = levels[i]
        if y <= float(b[0]):
            return lerpf(float(a[1]),float(b[1]),clampf((y-float(a[0]))/maxf(0.001,float(b[0])-float(a[0])),0.0,1.0))
    return float(levels.back()[1])

func _register_water(space: SPACE) -> void:
    if not ResourceLoader.exists(WATER_PATH,"Texture2D"):
        return
    var texture := load(WATER_PATH) as Texture2D
    if texture == null:
        return
    # True polygon lakes only. Inset source XY protects banks; reject
    # intersection with expanded source bridge rectangles. No stream overlay.
    for row: Dictionary in space.water:
        if not row.has("polygon"):
            continue
        var polygon := PackedVector2Array()
        for raw: Array in row["polygon"]:
            polygon.append(Vector2(float(raw[0]),float(raw[1])))
        if polygon.size() < 3:
            continue
        for inner: PackedVector2Array in Geometry2D.offset_polygon(polygon,-1.0):
            if inner.size() < 3:
                continue
            var safe := true
            for bridge: Dictionary in space.bridges:
                var b: Array = bridge["rect"]
                var rect := Rect2(float(b[0]),float(b[1]),float(b[2]),float(b[3])).grow(1.0)
                var mask := PackedVector2Array([rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)])
                if not Geometry2D.intersect_polygons(inner,mask).is_empty():
                    safe = false
                    break
            if not safe:
                continue
            var points := PackedVector2Array()
            for xy in inner:
                var z := _level(row,xy.y)
                if not is_finite(z):
                    safe = false
                    break
                points.append(space.project_native(xy,z))
            if not safe or Geometry2D.triangulate_polygon(points).is_empty():
                continue
            var bounds := Rect2(points[0],Vector2.ZERO)
            for point in points:
                bounds = bounds.expand(point)
            if bounds.size.x < 2.0 or bounds.size.y < 2.0:
                continue
            var uv := PackedVector2Array()
            for point in points:
                uv.append((point-bounds.position)/bounds.size*texture.get_size())
            var mesh := Polygon2D.new()
            mesh.name = "ImperialWater_"+str(row.get("id","lake"))
            mesh.polygon = points
            mesh.uv = uv
            mesh.texture = texture
            mesh.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
            var mat := ShaderMaterial.new()
            mat.shader = LIVING_WATER
            mesh.material = mat
            add_child(mesh,true)
            move_child(mesh,0)
            mesh.hide()
            _water.append({"node":mesh,"rect":bounds,"material":mat})

func _set_fx(node: Control, mode: String, rect: Rect2, active: bool) -> bool:
    var changed: bool = node.visible != active
    if active:
        changed = changed or not node.position.is_equal_approx(rect.position) or not node.size.is_equal_approx(rect.size)
        node.position = rect.position
        node.size = rect.size
    node.visible = active
    node.call("set_context",mode,active)
    return changed

func sync(camera: Camera2D, viewport_extent: Vector2, delta: float, permitted: bool) -> bool:
    var allowed: bool = permitted and QUALITY.effects_enabled and camera != null and is_instance_valid(_space)
    _sync_living_weather(delta,allowed,viewport_extent)
    var active: bool = allowed and camera.zoom.x >= DETAIL_FX_MIN_ZOOM
    var dirty: bool = _enabled_last != active or _reduced_last != QUALITY.reduced_motion
    _enabled_last = active
    _reduced_last = QUALITY.reduced_motion
    if not active:
        for node in _petals:
            node.call("set_context","petals",false)
            node.hide()
        for row in _ridges:
            var node: Control = row["node"]
            node.call("set_context",str(row["mode"]),false)
            node.hide()
        for row in _water:
            var node: Polygon2D = row["node"]
            node.hide()
        hide()
        return dirty
    show()
    _clock = fmod(_clock+delta,120.0)
    var zoom := maxf(0.025,camera.zoom.x)
    var half := viewport_extent*0.5/zoom
    var view := Rect2(camera.position-half,half*2.0)
    var visible_count := 0
    if zoom >= 0.14:
        for anchor: Dictionary in _space.imperial_fx_blossoms:
            var rect: Rect2 = anchor["rect"]
            if not view.intersects(rect):
                continue
            dirty = _set_fx(_petals[visible_count],"petals",rect,true) or dirty
            visible_count += 1
            if visible_count == _petals.size():
                break
    for i in range(visible_count,_petals.size()):
        dirty = _set_fx(_petals[i],"petals",Rect2(),false) or dirty
    var any := visible_count > 0
    for row in _ridges:
        var rect: Rect2 = row["rect"]
        var visible_now := zoom >= 0.10 and view.intersects(rect)
        dirty = _set_fx(row["node"],str(row["mode"]),rect,visible_now) or dirty
        any = any or visible_now
    for row in _water:
        var node: Polygon2D = row["node"]
        var rect: Rect2 = row["rect"]
        var visible_now: bool = view.intersects(rect)
        dirty = dirty or node.visible != visible_now
        node.visible = visible_now
        any = any or visible_now
    # Camera movement has its own viewport invalidation. Static reduced-mode
    # overlays need a redraw only when their actual visibility/anchor changes.
    return dirty or (any and not QUALITY.reduced_motion)
