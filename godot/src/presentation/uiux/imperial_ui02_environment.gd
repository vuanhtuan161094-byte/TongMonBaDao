extends Node2D
## Native R1 only: retained child layers using verified source geometry, not
## speculative placement or any weather/gameplay authority.
const SPACE = preload("res://src/presentation/p3/map01_imperial_space.gd")
const FX = preload("res://src/presentation/uiux/imperial_ui02_fx.gd")
const QUALITY = preload("res://src/presentation/uiux/sect_quality_visual_v1.gd")
const FLOW = preload("res://src/presentation/uiux/shaders/imperial_ui02_flow.gdshader")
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
            mat.shader = FLOW
            mat.set_shader_parameter("motion_mode",2)
            mat.set_shader_parameter("opacity",0.22)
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
    var active: bool = permitted and QUALITY.effects_enabled and camera != null and is_instance_valid(_space) and camera.zoom.x >= DETAIL_FX_MIN_ZOOM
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
        var mat: ShaderMaterial = row["material"]
        var visible_now: bool = view.intersects(rect)
        dirty = dirty or node.visible != visible_now
        node.visible = visible_now
        if visible_now:
            mat.set_shader_parameter("phase",0.0 if QUALITY.reduced_motion else _clock)
            mat.set_shader_parameter("amplitude",0.0 if QUALITY.reduced_motion else 0.009)
        any = any or visible_now
    # Camera movement has its own viewport invalidation. Static reduced-mode
    # overlays need a redraw only when their actual visibility/anchor changes.
    return dirty or (any and not QUALITY.reduced_motion)
