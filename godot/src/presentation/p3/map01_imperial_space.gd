extends RefCounted
## Native R1 source coordinates, NOT a new gameplay/placement authority.
## No V4 conversion, Save mutation, scene/demo or renderer activation here.
## Source ground samples use bilinear interpolation; bridge top/roof geometry
## and actual actor/door/placement bindings require a separate verified proof.
const ROOT := "res://art/map01/imperial_native"
const SOURCE_SHA := "5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
var ready := false
var status := "source_absent"
var grid_origin := Vector2.ZERO
var grid_size := Vector2i.ZERO
var grid_step := 0.5
var heights := PackedFloat32Array()
var z_min := 0.0
var z_max := 0.0
var plane := Transform2D.IDENTITY
var plane_inverse := Transform2D.IDENTITY
var height_axis := Vector2.ZERO
var image_origin := Vector2.ZERO
var image_to_world := 1.0
var source_root := ""
var layers: Dictionary = {}
var roads: Array = []
var water: Array = []
# Read-only measured canopy envelopes, not placement authority.
var imperial_fx_blossoms: Array[Dictionary] = []
var imperial_fx_lanterns: Array[Dictionary] = []
var bridges: Array = []
var approaches: Array = []
var residence_extent := Vector2.ZERO
var living_source_ready := false
var living_slots: Dictionary = {}
var living_approaches: Dictionary = {}
var living_targets: Dictionary = {}
var living_holds: Dictionary = {}
var living_signature := ""
var native_visual_ready := false
var native_sites: Dictionary = {}
var native_static_rows: Array[Dictionary] = []
var native_feature_rows: Dictionary = {}
var native_route_rows: Dictionary = {}
var native_route_paths: Dictionary = {}
var native_motion_routes: Dictionary = {}
var living_motion_roles: Dictionary = {}
const MINE_CONTACT = preload("res://src/presentation/uiux/mining_contact_art.gd")
var forge_b2 := preload("res://src/presentation/p3/map01_forge_b2.gd").new()
var mining_r61_active := false
var mining_r61_feature: Dictionary = {}
const MINING_R61_MANIFEST := "27fce9af0b7e7b19d377bdc6185902097ca27a02c979aff0b9d1da04ddcca469"
const MINING_R61_RECEIPT := "9c1b0442390018e98e7f9addd4493d119e3b1191601d1613b3427c5b6e01e16f"
const EVALUATED_INPUT_SHA := "56a18ea6d0106b0eb6078bac6d7e6c82a4956e47e3db0a7ead95266af695c062"
const LIVING_RECEIPT_SHA := "08b959060ffe48d1436ac01fbdea9378cd0ce25a78ed4e111556ebb569a5d4f4"
const LIVING_BASE_SHA := "c9f529f7c098330e525315cf4934fb7e1287236445b81716e6f5fdb11fac9552"
const LIVING_COMPLETE_SHA := "84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
# A presentation chart, not a second building ledger or plot authority.
var residence_base_view: Dictionary = {}
var residence_templates: Array[Dictionary] = []
var residence_chart := Transform2D.IDENTITY
var residence_chart_inverse := Transform2D.IDENTITY
var residence_chart_scale := 0.0
var residence_chart_ready := false
var residence_extension_ready := false
var residence_extension_pad := Rect2()
var residence_extension_bounds := Rect2()
var residence_extension_base_bounds := Rect2()
var producer_annex_bindings: Dictionary = {}
var producer_annex_lane_end := 0.0
var living_motion_slots: Dictionary = {}
var residence_extension_z := 0.0
var residence_extension_ramp := 20.0
var residence_extension_meshes: Dictionary = {}
var residence_zone_origin_count := 0
const RESIDENCE_EXTENSION_CHUNK := 16.0
# Exact CI285 nonzero-alpha bounds + one transparent pixel.
# Original texture and hit rectangles are unchanged.
const GROUP_DRAW_REGIONS := {
    "medicine":Rect2(60,151,520,357),
    "talisman":Rect2(57,141,590,439),
    "formation":Rect2(64,205,704,439),
    "common_cultivation":Rect2(63,528,1923,1038),
    "common_hall":Rect2(41,205,942,619),
    "common_body_training":Rect2(43,498,1898,1026),
    "common_residence":Rect2(70,557,1972,1040),
    "common_logistics":Rect2(63,527,1922,1033),
    "common_manufacturing":Rect2(66,581,2172,1175),
    "common_agroforestry":Rect2(41,570,2223,1164),
    "common_gate":Rect2(63,115,577,479),
    "common_mining":Rect2(70,552,1972,1046),
    "scenery_0_0":Rect2(94,730,2004,728),
    "scenery_0_1":Rect2(75,301,1471,1031),
    "scenery_0_2":Rect2(68,180,1275,1063),
    "scenery_0_3":Rect2(64,132,1345,1218),
    "scenery_1_0":Rect2(76,227,1628,1343),
    "scenery_1_1":Rect2(83,243,745,439),
    "scenery_1_2":Rect2(60,323,1157,646),
    "scenery_1_3":Rect2(58,660,2108,930),
    "scenery_2_0":Rect2(72,624,2107,994),
    "scenery_2_1":Rect2(56,93,1290,1242),
    "scenery_2_2":Rect2(79,622,2039,955),
    "scenery_2_3":Rect2(50,439,1946,1187),
    "scenery_3_0":Rect2(68,55,1126,1181),
    "scenery_3_1":Rect2(74,138,417,317),
    "scenery_3_2":Rect2(75,362,1198,621),
    "scenery_3_3":Rect2(45,626,2016,664),
    "scenery_4_0":Rect2(52,248,851,480),
    "scenery_4_1":Rect2(70,434,1475,759),
    "scenery_4_2":Rect2(44,362,1325,703),
    "scenery_4_3":Rect2(551,174,611,334)
}
# Seven isolated existing regions with source roots and reserved radii.
const ANNEX_SCENERY_REGIONS := [
    {"group":"scenery_3_1","id":"art_0148","region":Rect2(365,137,127,180),"pivot":Vector2(58.93,157.15),"radius":2.35},
    {"group":"scenery_4_0","id":"art_0183","region":Rect2(365,296,137,189),"pivot":Vector2(62.18,166.98),"radius":2.5},
    {"group":"scenery_1_1","id":"art_0198","region":Rect2(82,242,108,157),"pivot":Vector2(56.07,133.13),"radius":2.0},
    {"group":"scenery_1_2","id":"art_0267","region":Rect2(503,322,112,162),"pivot":Vector2(51.09,137.96),"radius":2.0},
    {"group":"scenery_2_0","id":"art_0215","region":Rect2(798,1037,120,192),"pivot":Vector2(55.45,168.96),"radius":2.25},
    {"group":"scenery_4_0","id":"art_0166","region":Rect2(848,405,56,64),"pivot":Vector2(27.36,43.64),"radius":1.3},
    {"group":"scenery_3_1","id":"art_0734","region":Rect2(73,422,42,34),"pivot":Vector2(21.26,25.36),"radius":0.85}
]

func _reject(reason: String) -> bool:
    ready = false
    status = reason
    return false

static func _vec(raw: Array) -> Vector2:
    return Vector2(float(raw[0]),float(raw[1]))

static func _rect(raw: Array) -> Rect2:
    return Rect2(Vector2(float(raw[0]),float(raw[1])),Vector2(float(raw[2]),float(raw[3])))

static func _json(path: String) -> Dictionary:
    var file := FileAccess.open(path,FileAccess.READ)
    if file == null:
        return {}
    var decoded: Variant = JSON.parse_string(file.get_as_text())
    return decoded if decoded is Dictionary else {}

static func _verified_file(root: String, record: Dictionary) -> String:
    var name := str(record.get("file",""))
    if name.is_empty() or name != name.get_file() or name in [".",".."]:
        return ""
    var path := root.path_join(name)
    var digest := str(record.get("sha256",""))
    if digest.length() != 64 or not FileAccess.file_exists(path) or FileAccess.get_sha256(path) != digest:
        return ""
    return path

# Public for the focused numerical test; source loading imposes exact R1 grid,
# manifest and camera checks on top of these generic mathematical invariants.
func configure_grid(origin: Vector2, shape: Vector2i, step: float, samples: PackedFloat32Array,
        axis_x: Vector2, axis_y: Vector2, axis_z: Vector2) -> bool:
    if shape.x < 2 or shape.y < 2 or not is_finite(step) or step <= 0.0 or samples.size() != shape.x*shape.y:
        return _reject("invalid_heightfield")
    if not origin.is_finite() or not axis_x.is_finite() or not axis_y.is_finite() or not axis_z.is_finite():
        return _reject("invalid_projection")
    var basis := Transform2D(axis_x,axis_y,Vector2.ZERO)
    if absf(basis.determinant()) < 0.0001 or axis_z.y >= 0.0:
        return _reject("invalid_projection")
    var lo := INF
    var hi := -INF
    for sample: float in samples:
        if not is_finite(sample):
            return _reject("nonfinite_height")
        lo = minf(lo,sample)
        hi = maxf(hi,sample)
    grid_origin = origin
    grid_size = shape
    grid_step = step
    heights = samples
    z_min = lo
    z_max = hi
    plane = basis
    plane_inverse = basis.affine_inverse()
    height_axis = axis_z
    return true

func load_source(root: String = ROOT) -> bool:
    ready = false
    living_source_ready = false
    native_visual_ready = false
    native_sites.clear()
    imperial_fx_blossoms.clear()
    imperial_fx_lanterns.clear()
    residence_chart_ready = false
    residence_extension_ready = false
    residence_extension_meshes.clear()
    residence_base_view.clear()
    residence_templates.clear()
    status = "source_absent"
    var m := _json(root.path_join("manifest.json"))
    if m.is_empty():
        return false
    if m.get("schema") != "tmb.map01.imperial.native_source.v1" or m.get("source_blend_sha256") != SOURCE_SHA:
        return _reject("wrong_source")
    var native: Dictionary = m.get("world",{})
    if native.get("activation") != "HOLD_SPATIAL_BINDING":
        return _reject("unrecognized_binding_gate")
    var core: Array = native.get("core_grid",[])
    if core.size() != 2 or int(core[0]) != 184 or int(core[1]) != 160:
        return _reject("wrong_core")
    var geometry_path := _verified_file(root,native.get("geometry",{}))
    var height_path := _verified_file(root,native.get("heightfield",{}))
    if geometry_path.is_empty() or height_path.is_empty():
        return _reject("source_digest_mismatch")
    var geo := _json(geometry_path)
    if geo.get("schema") != "tmb.imperial.native.geometry.v1" or geo.get("source_blend_sha256") != SOURCE_SHA:
        return _reject("wrong_geometry")
    var arch: Dictionary = geo.get("architecture",{})
    var count := 0
    for key: String in arch:
        var records: Array = arch[key]
        count += records.size()
    var scenery: Array = geo.get("scenery_placements",[])
    var templates: Dictionary = geo.get("scenery_templates",{})
    var next_roads: Array = geo.get("roads",[])
    var next_water: Array = geo.get("water",[])
    var next_bridges: Array = geo.get("bridges",[])
    var next_approaches: Array = geo.get("approaches",[])
    if count != 11956 or scenery.size() != 825 or templates.size() != 33 or next_roads.size() != 20 or next_water.size() != 7 or next_bridges.size() != 4 or next_approaches.size() != 16:
        return _reject("source_inventory_mismatch")
    var hf: Dictionary = native.get("heightfield",{})
    var shape: Array = hf.get("shape",[])
    var origin: Array = hf.get("origin_xy",[])
    if shape.size() != 2 or int(shape[0]) != 381 or int(shape[1]) != 417 or origin.size() != 2 or _vec(origin) != Vector2(-12,-14) or float(hf.get("step",0)) != 0.5 or hf.get("encoding") != "row-major float32 little-endian":
        return _reject("heightfield_metadata")
    var bytes := FileAccess.get_file_as_bytes(height_path)
    if bytes.size() != 381*417*4:
        return _reject("heightfield_byte_count")
    var next_layers: Dictionary = native.get("layers",{})
    if next_layers.size() != 2 or not next_layers.has("ground") or not next_layers.has("bridge_occluders"):
        return _reject("layer_inventory")
    var ground: Dictionary = next_layers["ground"]
    var axes: Array = ground.get("axes_px",[])
    var pivot: Array = ground.get("origin_px",[])
    if axes.size() != 3 or pivot.size() != 2:
        return _reject("camera_metadata")
    for axis: Variant in axes:
        if not axis is Array or axis.size() != 2:
            return _reject("camera_axis")
    var ax := _vec(axes[0])
    var ay := _vec(axes[1])
    var az := _vec(axes[2])
    if not ax.is_finite() or not ay.is_finite() or not az.is_finite() or ax.x <= 0 or absf(ax.x+ay.x) > 0.02 or absf(ax.y-ay.y) > 0.02 or absf(ax.y/ax.x-13.0/25.0) > 0.001 or absf(az.x) > 0.02:
        return _reject("camera_not_r1")
    var factor := 25.0/ax.x
    for name: String in next_layers:
        var layer: Dictionary = next_layers[name]
        if layer.get("axes_px") != axes or layer.get("origin_px") != pivot:
            return _reject("layer_registration")
        var tiles: Array = layer.get("tiles",[])
        var size: Array = layer.get("size",[])
        if size.size() != 2 or int(size[0]) != 4608 or int(size[1]) != 2688 or tiles.size() != 15:
            return _reject("layer_tile_count")
        var seen: Dictionary = {}
        for raw: Dictionary in tiles:
            var rect_data: Array = raw.get("rect",[])
            if rect_data.size() != 4:
                return _reject("tile_rect")
            var rect := _rect(rect_data)
            var x := int(rect.position.x)
            var y := int(rect.position.y)
            if x < 0 or y < 0 or x >= 4608 or y >= 2688 or x%1024 != 0 or y%1024 != 0 or rect.position != Vector2(x,y) or rect.size != Vector2(mini(1024,4608-x),mini(1024,2688-y)) or seen.has(Vector2i(x,y)):
                return _reject("tile_coverage")
            seen[Vector2i(x,y)] = true
            var file := str(raw.get("file",""))
            var path := root.path_join(file)
            if file.is_empty() or file != file.get_file() or file in [".",".."]:
                return _reject("tile_name")
            # Native input has PNG bytes. Future imported Web textures retain
            # the build-time SHA verification, like the existing master loader.
            if FileAccess.file_exists(path):
                if _verified_file(root,raw).is_empty():
                    return _reject("tile_digest")
            elif not ResourceLoader.exists(path,"Texture2D"):
                return _reject("tile_missing")
    var sites: Dictionary = m.get("sites",{})
    var residence: Dictionary = sites.get("residence",{})
    var view: Dictionary = residence.get("A",{})
    var bounds: Array = view.get("source_bounds",[])
    if float(view.get("fit_scale",0)) != 1.0 or bounds.size() != 2 or not bounds[0] is Array or not bounds[1] is Array or bounds[0].size() != 3 or bounds[1].size() != 3:
        return _reject("native_residence_bounds")
    var extent := _vec(bounds[1])-_vec(bounds[0])
    if not extent.is_finite() or extent.x <= 0 or extent.y <= 0:
        return _reject("native_residence_extent")
    if not configure_grid(_vec(origin),Vector2i(417,381),0.5,bytes.to_float32_array(),ax*factor,ay*factor,az*factor):
        return false
    image_origin = _vec(pivot)
    image_to_world = factor
    source_root = root
    layers = next_layers
    roads = next_roads
    water = next_water
    _collect_imperial_fx_blossoms(scenery)
    _collect_imperial_fx_lanterns(scenery)
    bridges = next_bridges
    approaches = next_approaches
    residence_extent = extent
    residence_base_view = view.duplicate(true)
    native_sites = sites
    ready = true
    status = "source_ready_binding_hold"
    return true

# Extract VFX-only read-only anchors after the source grid is verified.
# Keep these locals separate from the authoritative residence footprint.
func _collect_imperial_fx_blossoms(scenery_rows: Array) -> void:
    imperial_fx_blossoms.clear()
    for row: Dictionary in scenery_rows:
        if not str(row.get("template","")).begins_with("IMPERIAL_TEMPLATE_blossom_"):
            continue
        var matrix: Array = row.get("matrix_world",[])
        var source: Dictionary = row.get("source",{})
        if matrix.size() != 4 or source.is_empty() or float(source.get("height",0.0)) <= 0.0 or float(source.get("actual_bound_radius",0.0)) <= 0.0:
            continue
        if not matrix[0] is Array or not matrix[1] is Array or not matrix[2] is Array or matrix[0].size()!=4 or matrix[1].size()!=4 or matrix[2].size()!=4:
            continue
        var xy: Vector2 = Vector2(float(matrix[0][3]),-float(matrix[1][3]))
        var z: float = float(matrix[2][3])
        var canopy_height: float = float(source["height"])
        var radius: float = float(source["actual_bound_radius"])
        if not xy.is_finite() or not is_finite(z) or not is_finite(canopy_height) or not is_finite(radius):
            continue
        var canopy_center: Vector2 = project_native(xy,z+canopy_height*0.65)
        var canopy_extent: Vector2 = Vector2(radius*65.0,maxf(36.0,canopy_height*28.0))
        imperial_fx_blossoms.append({"id":str(row.get("id","")),"rect":Rect2(canopy_center-canopy_extent*0.5,canopy_extent)})

# Original source generator places the lantern glass at local z=1.27;
# source bounds supply scale. Visual-only anchors, not placement authority.
func _collect_imperial_fx_lanterns(scenery_rows: Array) -> void:
    imperial_fx_lanterns.clear()
    for row: Dictionary in scenery_rows:
        if not str(row.get("template","")).begins_with("IMPERIAL_TEMPLATE_lantern_"):
            continue
        var matrix: Array = row.get("matrix_world",[])
        var source: Dictionary = row.get("source",{})
        if matrix.size()!=4 or float(source.get("height",0.0))<=0.0:
            continue
        if not matrix[0] is Array or not matrix[1] is Array or not matrix[2] is Array or matrix[0].size()!=4 or matrix[1].size()!=4 or matrix[2].size()!=4:
            continue
        var xy := Vector2(float(matrix[0][3]),-float(matrix[1][3]))
        var z := float(matrix[2][3])+float(source["height"])*0.65
        if not xy.is_finite() or not is_finite(z):
            continue
        imperial_fx_lanterns.append({"id":str(row.get("id","")),"center":project_native(xy,z)})

func project_native(xy: Vector2, z: float) -> Vector2:
    return plane*xy + height_axis*z

func unproject_at_height(point: Vector2, z: float) -> Vector2:
    return plane_inverse*(point-height_axis*z)

func height_at(xy: Vector2) -> float:
    if heights.is_empty():
        return NAN
    var uv := (xy-grid_origin)/grid_step
    var limit := Vector2(grid_size-Vector2i.ONE)
    if uv.x < -0.0001 or uv.y < -0.0001 or uv.x > limit.x+0.0001 or uv.y > limit.y+0.0001:
        return NAN
    uv = uv.clamp(Vector2.ZERO,limit)
    var x := mini(floori(uv.x),grid_size.x-2)
    var y := mini(floori(uv.y),grid_size.y-2)
    var index := y*grid_size.x+x
    var top := lerpf(heights[index],heights[index+1],uv.x-x)
    var bottom := lerpf(heights[index+grid_size.x],heights[index+grid_size.x+1],uv.x-x)
    return lerpf(top,bottom,uv.y-y)

func _ray_value(base: Vector2, direction: Vector2, z: float) -> float:
    return height_at(base+direction*z)-z

# Intersect the source sample surface along the camera ray. Split at every
# crossed grid line; inside a bilinear cell f(z) is quadratic. Select the
# highest valid root (frontmost along this overhead camera ray).
func pick_ground(point: Vector2) -> Dictionary:
    if heights.is_empty() or not point.is_finite():
        return {}
    var base := plane_inverse*point
    var direction := -(plane_inverse*height_axis)
    var low := z_min
    var high := z_max
    var end := grid_origin+Vector2(grid_size-Vector2i.ONE)*grid_step
    for axis: int in range(2):
        if absf(direction[axis]) < 0.0000001:
            if base[axis] < grid_origin[axis] or base[axis] > end[axis]:
                return {}
        else:
            var first := (grid_origin[axis]-base[axis])/direction[axis]
            var last := (end[axis]-base[axis])/direction[axis]
            low = maxf(low,minf(first,last))
            high = minf(high,maxf(first,last))
    if low > high:
        return {}
    if absf(high-low) < 0.000001:
        if absf(_ray_value(base,direction,high)) < 0.0001:
            return {"xy":base+direction*high,"z":high}
        return {}
    var cuts: Array[float] = [low,high]
    for axis: int in range(2):
        if absf(direction[axis]) < 0.0000001:
            continue
        var p0 := (base[axis]+direction[axis]*low-grid_origin[axis])/grid_step
        var p1 := (base[axis]+direction[axis]*high-grid_origin[axis])/grid_step
        var start := maxi(1,ceili(minf(p0,p1)))
        var finish := mini(grid_size[axis]-2,floori(maxf(p0,p1)))
        for index: int in range(start,finish+1):
            var z := (grid_origin[axis]+index*grid_step-base[axis])/direction[axis]
            if z > low and z < high:
                cuts.append(z)
    cuts.sort()
    for index: int in range(cuts.size()-2,-1,-1):
        var a: float = cuts[index]
        var b: float = cuts[index+1]
        if b-a < 0.00000001:
            continue
        var f0 := _ray_value(base,direction,a)
        var f1 := _ray_value(base,direction,b)
        var fm := _ray_value(base,direction,(a+b)*0.5)
        if not is_finite(f0) or not is_finite(f1) or not is_finite(fm):
            continue
        var qa := 2.0*(f0+f1-2.0*fm)
        var qb := f1-f0-qa
        var roots: Array[float] = []
        if absf(qa) < 0.00000001:
            if absf(qb) > 0.00000001:
                roots.append(-f0/qb)
            elif absf(f0) < 0.000001:
                roots.append(1.0)
        else:
            var disc := qb*qb-4.0*qa*f0
            if disc >= -0.00000001:
                var sq := sqrt(maxf(0.0,disc))
                roots.append((-qb+sq)/(2.0*qa))
                roots.append((-qb-sq)/(2.0*qa))
        if absf(f1) < 0.000001:
            roots.append(1.0)
        if absf(f0) < 0.000001:
            roots.append(0.0)
        roots.sort()
        roots.reverse()
        for t: float in roots:
            if t < -0.000001 or t > 1.000001:
                continue
            var z := lerpf(a,b,clampf(t,0.0,1.0))
            var xy := base+direction*z
            if absf(height_at(xy)-z) < 0.0001:
                return {"xy":xy,"z":z}
    return {}

# Classification is read-only SOURCE design metadata. It must never be used
# to relax the existing canonical plot/road/AStar validation.
func source_surface(xy: Vector2) -> String:
    for row: Dictionary in bridges:
        if _rect(row["rect"]).has_point(xy):
            return "bridge"
    for row: Dictionary in water:
        if row.has("polygon"):
            var polygon := PackedVector2Array()
            for point: Array in row["polygon"]:
                polygon.append(_vec(point))
            if Geometry2D.is_point_in_polygon(xy,polygon):
                return "water"
        elif row.has("line"):
            var line: Array = row["line"]
            var radius := float(row["width"])*0.5
            for i: int in range(line.size()-1):
                if xy.distance_to(Geometry2D.get_closest_point_to_segment(xy,_vec(line[i]),_vec(line[i+1]))) <= radius:
                    return "water"
    for row: Dictionary in roads:
        if _rect(row["rect"]).has_point(xy):
            return "road"
    return "terrain" if is_finite(height_at(xy)) else "outside"

func visible_layer_tiles(name: String, camera_world_rect: Rect2) -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    if not ready or not layers.has(name):
        return result
    var layer: Dictionary = layers[name]
    for raw: Dictionary in layer["tiles"]:
        var source_rect := _rect(raw["rect"])
        var projected := Rect2((source_rect.position-image_origin)*image_to_world,source_rect.size*image_to_world)
        if projected.intersects(camera_world_rect):
            result.append({"path":source_root.path_join(str(raw["file"])),"rect":projected})
    return result

# This proves failure of direct native-size translation, not impossibility
# of a separately validated reversible mapping or future spatial migration.
func audit_translation(houses: Array[Dictionary]) -> Dictionary:
    var collisions: Array = []
    if not ready:
        return {"status":"source_unavailable","collisions":collisions}
    for i: int in range(houses.size()):
        var a := Rect2(houses[i]["origin"],residence_extent)
        for j: int in range(i+1,houses.size()):
            var b := Rect2(houses[j]["origin"],residence_extent)
            if a.intersects(b):
                collisions.append([str(houses[i]["id"]),str(houses[j]["id"])])
    return {"status":"translation_overlap" if not collisions.is_empty() else "binding_unverified",
            "collisions":collisions,"count":houses.size()}

# The existing native-space core owns source coordinates. These are exact
# CI278 source slots, not forty runtime actors or a second scheduler.
func load_living_source(root: String) -> bool:
    forge_b2.reset()
    mining_r61_active = false
    mining_r61_feature.clear()
    living_source_ready = false
    residence_chart_ready = false
    residence_extension_ready = false
    residence_extension_meshes.clear()
    residence_templates.clear()
    living_slots.clear()
    living_approaches.clear()
    living_targets.clear()
    living_holds.clear()
    living_motion_slots.clear()
    living_motion_roles.clear()
    native_motion_routes.clear()
    living_signature = ""
    if not ready:
        return false
    var complete := _json(root.path_join("complete_manifest.json"))
    if complete.get("schema") != "tmb.imperial.living_source.v1" or complete.get("source_blend_sha256") != SOURCE_SHA or complete.get("base_manifest_sha256") != LIVING_BASE_SHA or not bool(complete.get("source_unchanged",false)) or complete.get("activation") != "HOLD_CANONICAL_SPATIAL_BINDING":
        return false
    var slot_path := _verified_file(root,complete.get("worker_slots",{}))
    if slot_path.is_empty():
        return false
    var packet := _json(slot_path)
    if packet.get("schema") != "tmb.imperial.work_slots.v1" or packet.get("source_blend_sha256") != SOURCE_SHA or packet.get("source_receipt_sha256") != LIVING_RECEIPT_SHA:
        return false
    var roles: Dictionary = packet.get("roles",{})
    var expected := ["mining","forestry","herbalism","forging","alchemy","talisman","formation","logistics"]
    if roles.size() != expected.size():
        return false
    for role: String in expected:
        var rows: Array = roles.get(role,[])
        if rows.size() != 5:
            return false
        for row: Dictionary in rows:
            var xyz: Array = row.get("xyz",[])
            if xyz.size() != 3 or not bool(row.get("foot_support_checked",false)) or not bool(row.get("camera_clearance_checked",false)):
                return false
            if not _vec(xyz).is_finite() or not is_finite(float(xyz[2])) or not is_finite(height_at(_vec(xyz))):
                return false
    var candidate_approaches: Array = complete.get("approaches",[])
    if candidate_approaches.size() != 16:
        return false
    var next_approaches: Dictionary = {}
    for row: Dictionary in candidate_approaches:
        var id := str(row.get("id",""))
        if id.is_empty() or next_approaches.has(id) or str(row.get("status","")) not in ["SOURCE_CLEAR","SOURCE_BLOCKED"]:
            return false
        next_approaches[id] = row
    # Chart registration consumes the exact CI285 source, not a baked city
    # background or a restricted list of four buildable locations.
    if not _load_residence_chart(root,complete):
        return false
    living_slots = roles
    living_approaches = next_approaches
    living_source_ready = true
    # An external source-only inspection need not contain a runtime receipt.
    native_visual_ready = _register_native_art(root,complete) and load_evaluated_routes(root.path_join("evaluated_routes.json"))
    if native_visual_ready:
        var mine_root := root.get_base_dir().path_join("mining_r61")
        if FileAccess.file_exists(mine_root.path_join("manifest.json")):
            mining_r61_active = _install_mining_r61(mine_root)
            if not mining_r61_active:
                push_warning("CI450 sidecar rejected; original mine retained")
        var forge_root: String=root.get_base_dir().path_join("forge_b2")
        if FileAccess.file_exists(forge_root.path_join("manifest.json")) and not forge_b2.load_pack(forge_root,self):
            push_warning("Forge B2 source rejected; existing exterior retained")
    return true

func _install_mining_r61(root: String) -> bool:
    var mp:=root.path_join("manifest.json")
    var rp:=root.path_join("routes.json")
    if FileAccess.get_sha256(mp)!=MINING_R61_MANIFEST or not FileAccess.file_exists(rp) or FileAccess.get_sha256(rp)!=MINING_R61_RECEIPT:
        return false
    var m:=_json(mp)
    var r:=_json(rp)
    if m.get("schema")!="tmb.mining.r61.layer_candidate.v2" or m.get("original_complete_manifest_sha256")!=LIVING_COMPLETE_SHA or r.get("geometry_gate")!="PASS_SOURCE_SAMPLED_CONNECTION" or int(r.get("clear_station_routes",0))!=10 or not bool(r.get("source_unchanged",false)):
        return false
    var art_rows: Dictionary={}
    for key in ["open_context_connected","open_geometry","detail_review"]:
        var row: Dictionary=m.get("layers",{}).get(key,{})
        var file:=str(row.get("file",""))
        var path:=root.path_join(file)
        var bounds: Array=row.get("native_rect",[])
        var dimensions: Array=row.get("size",[])
        if file.is_empty() or file!=file.get_file() or bounds.size()!=4 or dimensions.size()!=2 or not ResourceLoader.exists(path,"Texture2D"):
            return false
        if FileAccess.file_exists(path) and FileAccess.get_sha256(path)!=str(row.get("sha256","")):
            return false
        var tex:=load(path) as Texture2D
        if tex==null or tex.get_size()!=_vec(dimensions):
            return false
        art_rows[key]={"path":path,"rect":_rect(bounds)}
    var stations: Array=r.get("station_routes",[])
    if stations.size()!=10:
        return false
    var new_slots: Array=[]
    var projected_paths: Array[PackedVector2Array]=[]
    var seen: Dictionary={}
    var ore_counts: Dictionary={}
    var accepted_ores:=["thanh_thiet","ore_r01_c2","huyen_thiet","ore_r02_c2","than_mach_tinh"]
    for rec: Dictionary in stations:
        var station:=str(rec.get("station",""))
        var ore:=str(rec.get("ore_appearance",""))
        var facing:=str(rec.get("facing",""))
        var samples: Array=rec.get("samples_xyz",[])
        if station.is_empty() or seen.has(station) or ore not in accepted_ores or facing not in ["left","right"] or rec.get("status")!="SOURCE_SAMPLED_CLEAR" or not rec.get("local_holds",[]).is_empty() or not rec.get("camera_occluders",[]).is_empty() or samples.size()<2000:
            return false
        var points:=PackedVector2Array()
        for xyz: Array in samples:
            if xyz.size()!=3 or xyz[2]==null or not _vec(xyz).is_finite() or not is_finite(float(xyz[2])):
                return false
            points.append(project_native(_vec(xyz),float(xyz[2])))
        if points[0].distance_to(points[-1])<1.0:
            return false
        seen[station]=true
        ore_counts[ore]=int(ore_counts.get(ore,0))+1
        # Use exact contact centroids from the accepted source GLB. These
        # are visual tool targets, never new worker positions or routes.
        var contact: Dictionary=MINE_CONTACT.CONTACTS.get(station,{})
        var contact_xyz: Array=contact.get("xyz",[])
        if contact_xyz.size()!=3 or str(contact.get("ore",""))!=ore:
            return false
        var contact_world:=project_native(_vec(contact_xyz),float(contact_xyz[2]))
        var reach:=contact_world-points[0]
        if not contact_world.is_finite() or reach.length()<15.0 or reach.length()>80.0 or (reach.x<0.0)!=(facing=="left"):
            return false
        new_slots.append({"xyz":samples[0],"station":station,"ore_appearance":ore,"facing":facing,"foot_support_checked":true,"camera_clearance_checked":true,"contact_world":contact_world,"contact_xyz":contact_xyz,"contact_mesh":contact["mesh"],"contact_triangle":contact["triangle"]})
        projected_paths.append(points)
    for ore in accepted_ores:
        if int(ore_counts.get(ore,0))!=2:
            return false
    var old_feature: Dictionary=native_feature_rows.get("mine",{})
    if old_feature.is_empty():
        return false
    var common: Dictionary={}
    for row: Dictionary in native_static_rows:
        if str(row.get("feature",""))=="common_mining":
            common=row
            break
    if common.is_empty():
        return false
    var connected: Dictionary=old_feature.duplicate()
    connected.merge(art_rows["open_context_connected"],true)
    connected.erase("draw_region")
    connected.erase("draw_rect")
    connected["draw_depth"]=maxf(float(old_feature["depth"]),float(common["depth"]))+0.05
    connected["mining_r61"]=true
    var new_draw: Array[Dictionary]=[]
    for row: Dictionary in native_static_rows:
        var key:=str(row.get("feature",""))
        if key=="mine":
            new_draw.append(connected)
        elif key!="common_mining":
            new_draw.append(row)
    if new_draw.size()!=native_static_rows.size()-1:
        return false
    var pick: Dictionary=old_feature.duplicate()
    pick.merge(art_rows["open_geometry"],true)
    pick.erase("draw_region")
    pick.erase("draw_rect")
    pick["mining_r61"]=true
    # Original feature templates for expanded producers stay untouched.
    native_static_rows=new_draw
    mining_r61_feature=pick
    living_slots["mining"]=new_slots
    for key in native_motion_routes.keys():
        if str(key).begins_with("mining:"):
            native_motion_routes.erase(key)
    for i in range(projected_paths.size()):
        _cache_native_motion_route("mining:%d"%i,projected_paths[i])
    print("MAP01 CI450 MINE PRIMARY ACTIVE, 10 exact routes")
    return true

func _mine_slot_matches(role: String,job: Dictionary,slot: int) -> bool:
    if role!="mining" or not mining_r61_active:
        return true
    var slots: Array=living_slots.get("mining",[])
    return slot>=0 and slot<slots.size() and str(job.get("resource_id",""))==str(slots[slot].get("ore_appearance",""))

# Resolve only actual canonical AT13 rows. Local source slots prove support,
# not travel to the worksite. Do not turn them into fake routes or occupancy.
# Missing/extra instances and transfer jobs remain held until physical
# site/route binding is proven; existing runtime and receipts stay unchanged.
func bind_live_jobs(state: SimulationState, jobs: Dictionary) -> Dictionary:
    if not living_source_ready or state == null:
        return {}
    var ids: Array = jobs.keys()
    ids.sort()
    var parts: PackedStringArray = []
    for key in ids:
        var row: Dictionary = jobs[key]
        var worker: DiscipleState = state.disciples.get(StringName(str(key)))
        var cycle_site := str(worker.work_cycle_state.get("building_id","")) if worker!=null else ""
        parts.append(str(key)+":"+str(row.get("job_id",""))+":"+str(row.get("profession",""))+":"+str(row.get("mode",""))+":"+str(row.get("building_id",""))+":"+str(row.get("destination",""))+":"+cycle_site+":"+str(row.get("resource_id","")))
    var signature := "|".join(parts)
    if signature == living_signature:
        return living_targets
    living_signature = signature
    living_targets.clear()
    living_holds.clear()
    _reserve_native_motion_slots(state,jobs,ids)
    var counts: Dictionary = {}
    for key in ids:
        var id := StringName(str(key))
        if not state.disciples.has(id):
            living_holds[str(key)] = "missing_canonical_disciple"
            continue
        var row: Dictionary = jobs[key]
        var role := str(row.get("profession",""))
        var mode := str(row.get("mode",""))
        var building_id := str(row.get("building_id",""))
        # Only actual canonical travel or haul phases may move a worker.
        if role in ["mining","forestry"] and living_motion_slots.has(str(key)) and mode in ["move","carry"]:
            var verified_motion:=native_worker_motion(state,state.disciples[id],row)
            if not verified_motion.is_empty():
                if bool(row.get("mine_paid_haul",false)):
                    living_targets[str(key)]={"building_id":building_id,"job_id":str(row.get("job_id","")),"profession":role,"source_slot":int(living_motion_slots[str(key)]),"world":verified_motion["point"],"ore_appearance":str(row.get("resource_id","")),"mine_paid_haul":true}
                continue
            living_holds[str(key)] = "actual_native_travel_phase_missing"
            continue
        if mode != "work" or role == "logistics":
            living_holds[str(key)] = "global_native_route_unverified"
            continue
        var slot_role := "forging" if role == "artifact" else role
        if not living_slots.has(slot_role):
            living_holds[str(key)] = "source_role_missing"
            continue
        if not building_id.is_empty():
            var building = state.buildings.get(StringName(building_id))
            if not building is BuildingState or building.instance_index != 1:
                living_holds[str(key)] = "expanded_producer_local_route_unverified" if producer_annex_bindings.has(building_id) else "physical_instance_unbound"
                continue
        elif role != "formation":
            living_holds[str(key)] = "actual_site_missing"
            continue
        if role in ["mining","forestry"] and not living_motion_slots.has(str(key)):
            living_holds[str(key)] = "verified_source_slots_exhausted"
            continue
        var ordinal := int(living_motion_slots.get(str(key),counts.get(slot_role,0)))
        var rows: Array = living_slots[slot_role]
        if ordinal >= rows.size():
            living_holds[str(key)] = "verified_source_slots_exhausted"
            continue
        if not living_motion_slots.has(str(key)):
            counts[slot_role] = ordinal+1
        var slot: Dictionary = rows[ordinal]
        var xyz: Array = slot["xyz"]
        living_targets[str(key)] = {"disciple_id":str(key),"job_id":str(row.get("job_id","")),
            "building_id":building_id,"profession":role,"mode":mode,"source_slot":ordinal,
            "xy":_vec(xyz),"height":float(xyz[2]),"world":project_native(_vec(xyz),float(xyz[2])),
            "binding":"SOURCE_SLOT_CANDIDATE","shared_forge":role == "artifact"}
        if role=="mining" and mining_r61_active:
            living_targets[str(key)].merge({"mining_r61":true,"station":slot["station"],"ore_appearance":slot["ore_appearance"],"facing":slot["facing"],"contact_world":slot["contact_world"],"contact_xyz":slot["contact_xyz"],"contact_mesh":slot["contact_mesh"],"contact_triangle":slot["contact_triangle"]},true)
    forge_b2.bind(state,jobs,living_targets,living_holds)
    return living_targets

# Preserve occupied source slots through real phase transitions. Allocate
# only slots whose complete route is a union of CI291 CLEAR sample chains.
func _reserve_native_motion_slots(state: SimulationState,jobs: Dictionary,ids: Array) -> void:
    var old_slots:=living_motion_slots.duplicate()
    var old_roles:=living_motion_roles.duplicate()
    living_motion_slots.clear()
    living_motion_roles.clear()
    var used: Dictionary={"mining":{},"forestry":{}}
    var pending: Dictionary={}
    for key in ids:
        var worker: DiscipleState=state.disciples.get(StringName(str(key)))
        if worker==null:
            continue
        var row: Dictionary=jobs[key]
        var role:=str(row.get("profession",""))
        if role not in ["mining","forestry"] or str(row.get("mode","")) not in ["work","move","carry"]:
            continue
        var site_id:=str(row.get("building_id",""))
        if site_id.is_empty():
            site_id=str(worker.work_cycle_state.get("building_id",""))
        var site=state.buildings.get(StringName(site_id))
        var kind:=BuildingSystem.TYPE_MINE if role=="mining" else BuildingSystem.TYPE_LINH_FOREST
        if not site is BuildingState or site.building_type!=kind or site.instance_index!=1:
            continue
        var slot:=int(old_slots.get(str(key),-1))
        var occupied: Dictionary=used[role]
        if old_roles.get(str(key),"")==role and native_motion_routes.has("%s:%d"%[role,slot]) and not occupied.has(slot) and _mine_slot_matches(role,row,slot):
            occupied[slot]=true
            living_motion_slots[str(key)]=slot
            living_motion_roles[str(key)]=role
        else:
            pending[str(key)]=role
    for key in ids:
        if not pending.has(str(key)):
            continue
        var role: String=pending[str(key)]
        var occupied: Dictionary=used[role]
        var slots: Array=living_slots.get(role,[])
        for slot in range(slots.size()):
            if not occupied.has(slot) and native_motion_routes.has("%s:%d"%[role,slot]) and _mine_slot_matches(role,jobs[key],slot):
                occupied[slot]=true
                living_motion_slots[str(key)]=slot
                living_motion_roles[str(key)]=role
                break

# Exact R1 residence variants are independent images. Their original source
# anchors and pixel sizes remain unchanged when reused for other real houses.
# The logical chart uses a uniform scale and 180-degree axis orientation
# calibrated from CI252's two existing origins: (76,97) west, (71,97) east.
# No site is assigned by a fixed lot, and no state field is rewritten.
# This solves logical round-trip and pair separation only. It does NOT
# establish terrain coverage, physical doors, navigation or occlusion.
func configure_residence_chart(west: Vector2, east: Vector2, extent: Vector2) -> bool:
    residence_chart_ready = false
    if not west.is_finite() or not east.is_finite() or not extent.is_finite():
        return false
    if absf(west.y-east.y) > 0.001 or east.x <= west.x or extent.x <= 0 or extent.y <= 0:
        return false
    var scale := (east.x-west.x)/5.0
    var footprint := Vector2(SectResidenceSiteV1.HOUSE_FOOTPRINT)*scale
    if footprint.x < extent.x or footprint.y < extent.y:
        return false
    var logical_center := Vector2(SectResidenceSiteV1.LEGACY_STARTER)+Vector2(SectResidenceSiteV1.HOUSE_FOOTPRINT)*0.5
    var basis := Transform2D(Vector2(-scale,0),Vector2(0,-scale),Vector2.ZERO)
    residence_chart = Transform2D(basis.x,basis.y,west-basis*logical_center)
    residence_chart_inverse = residence_chart.affine_inverse()
    residence_chart_scale = scale
    residence_chart_ready = true
    return true

func residence_native_cell(cell: Vector2) -> Vector2:
    return residence_chart*cell

func residence_logical_cell(xy: Vector2) -> Vector2:
    return residence_chart_inverse*xy

# Return native draw registration, not loaded textures: this keeps the 35
# existing images from being eagerly decoded for a non-active source map.
func _residence_template(root: String, key: String, raw: Dictionary, base: bool) -> Dictionary:
    var file := str(raw.get("file",""))
    if file.is_empty() or file != file.get_file() or file in [".",".."]:
        return {}
    var path := root.path_join(file)
    if FileAccess.file_exists(path):
        if _verified_file(root,raw).is_empty():
            return {}
    elif not ResourceLoader.exists(path,"Texture2D"):
        return {}
    var bounds: Array = raw.get("source_bounds" if base else "bounds_world",[])
    var size: Array = raw.get("size",[])
    var anchor_raw: Array = raw.get("anchor" if base else "world_zero_px",[])
    if bounds.size() != 2 or not bounds[0] is Array or not bounds[1] is Array or bounds[0].size() != 3 or bounds[1].size() != 3 or size.size() != 2 or anchor_raw.size() != 2:
        return {}
    var lo: Array = bounds[0]
    var hi: Array = bounds[1]
    var extent := Vector2(float(hi[0])-float(lo[0]),float(hi[1])-float(lo[1]))
    var center := Vector2((float(lo[0])+float(hi[0]))*0.5,-(float(lo[1])+float(hi[1]))*0.5)
    var z := float(lo[2])
    if base:
        var src: Array = raw.get("source_origin_xyz",[])
        if src.size() != 3 or float(raw.get("fit_scale",0)) != 1.0 or int(raw.get("rotation_quarters",-1)) != 0:
            return {}
        center = _vec(src)
        z = float(src[2])
    else:
        var axes: Array = raw.get("projection",[])
        if int(raw.get("pixel_scale",0)) != 1 or axes.size() != 2 or float(axes[0]) != 25.0 or float(axes[1]) != 13.0:
            return {}
    var pixels := _vec(size)
    var pivot := _vec(anchor_raw)
    if not base:
        pivot += project_native(center,z)
    var terrain_z := height_at(center)
    if not center.is_finite() or not extent.is_finite() or not pixels.is_finite() or not pivot.is_finite() or not is_finite(terrain_z) or not is_finite(z) or extent.x <= 0 or extent.y <= 0 or pixels.x <= 0 or pixels.y <= 0:
        return {}
    return {"key":key,"path":path,"sha256":str(raw.get("sha256","")),
        "size_px":pixels,"pivot_px":pivot,"source_xy":center,"source_z":z,
        "base_offset_z":z-terrain_z,"extent":extent,"fit_scale":1.0}

func _load_residence_chart(root: String, complete: Dictionary) -> bool:
    if FileAccess.get_sha256(source_root.path_join("manifest.json")) != LIVING_BASE_SHA or FileAccess.get_sha256(root.path_join("complete_manifest.json")) != LIVING_COMPLETE_SHA:
        return false
    var templates: Array[Dictionary] = []
    templates.append(_residence_template(source_root,"residence",residence_base_view,true))
    var groups: Dictionary = complete.get("groups",{})
    for key: String in ["residence_east","residence_north_west","residence_north_east"]:
        templates.append(_residence_template(root,key,groups.get(key,{}),false))
    var largest := Vector2.ZERO
    for row: Dictionary in templates:
        if row.is_empty():
            return false
        var extent: Vector2 = row["extent"]
        largest = Vector2(maxf(largest.x,extent.x),maxf(largest.y,extent.y))
    if not configure_residence_chart(templates[0]["source_xy"],templates[1]["source_xy"],largest):
        return false
    residence_templates = templates
    return _configure_residence_extension()

func residence_safe_native_rect(origin: Vector2i) -> Rect2:
    # Exactly the existing 3x3 logical footprint with its existing clearance.
    # The negative chart axes merely reverse rectangle corners.
    var logical := Rect2i(origin,SectResidenceSiteV1.HOUSE_FOOTPRINT).grow(SectResidenceSiteV1.HOUSE_CLEARANCE)
    var a := residence_native_cell(Vector2(logical.position))
    var b := residence_native_cell(Vector2(logical.end))
    return Rect2(Vector2(minf(a.x,b.x),minf(a.y,b.y)),(a-b).abs())

func _residence_source_coverage() -> Rect2:
    return Rect2(grid_origin,Vector2(grid_size-Vector2i.ONE)*grid_step)


# Native expansion uses the existing reversible chart, translated as a
# whole outside the locked R1 source context. It is a presentation parcel,
# not extra land, capacity, forced lots or another simulation map.
func _configure_residence_extension() -> bool:
    residence_extension_ready = false
    residence_extension_meshes.clear()
    var version := SectResidenceSiteV1.ISOMETRIC_LAYOUT
    var logical_bounds := SectResidenceSiteV1.construction_bounds(version)
    var envelope := Rect2()
    residence_zone_origin_count = 0
    for y in range(logical_bounds.position.y,logical_bounds.end.y-SectResidenceSiteV1.HOUSE_FOOTPRINT.y+1):
        for x in range(logical_bounds.position.x,logical_bounds.end.x-SectResidenceSiteV1.HOUSE_FOOTPRINT.x+1):
            var origin := Vector2i(x,y)
            var safe := Rect2i(origin,SectResidenceSiteV1.HOUSE_FOOTPRINT).grow(SectResidenceSiteV1.HOUSE_CLEARANCE)
            var in_zone := logical_bounds.has_point(SectResidenceSiteV1.doorway(origin))
            for yy in range(safe.position.y,safe.end.y):
                for xx in range(safe.position.x,safe.end.x):
                    if SectResidenceSiteV1.cell_zone(Vector2i(xx,yy),version) != "residence":
                        in_zone = false
            if not in_zone:
                continue
            var rect := residence_safe_native_rect(origin)
            envelope = rect if residence_zone_origin_count == 0 else envelope.merge(rect)
            residence_zone_origin_count += 1
    if residence_zone_origin_count == 0:
        return false
    var source := _residence_source_coverage()
    var south_road := Rect2()
    for road: Dictionary in roads:
        if str(road.get("id","")) == "south_cross":
            south_road = _rect(road["rect"])
            break
    if south_road.size.x <= 0:
        return false
    # Maintain the 53be055a scale/orientation and all logical coordinates.
    # Only translate the visual chart away from occupied source compounds.
    # The existing source road bounds define the south-side reference;
    # this is NOT an evaluated connecting route yet.
    var pad := envelope.grow(2.0)
    var delta := Vector2(source.position.x-residence_extension_ramp-pad.end.x,
        south_road.get_center().y-4.0-pad.end.y)
    residence_chart.origin += delta
    residence_chart_inverse = residence_chart.affine_inverse()
    residence_extension_pad = Rect2(pad.position+delta,pad.size)
    var left := floorf((residence_extension_pad.position.x-4.0)/RESIDENCE_EXTENSION_CHUNK)*RESIDENCE_EXTENSION_CHUNK
    residence_extension_bounds = Rect2(Vector2(left,source.position.y),
        Vector2(source.position.x-left,source.size.y))
    residence_extension_z = height_at(Vector2(residence_templates[0]["source_xy"]))
    if not is_finite(residence_extension_z) or not residence_extension_bounds.encloses(residence_extension_pad):
        return false
    if source.intersects(residence_extension_pad):
        return false
    residence_extension_base_bounds = residence_extension_bounds
    producer_annex_bindings.clear()
    residence_extension_ready = true
    return true

# Existing paid producer slots are presentation-only ordinals. Reuse the
# unoccupied north strip of the same flat annex, never a residence plot or
# the immutable R1 source. Footprints use the actual source mesh AABBs.
# The land extends west only when a real additional instance needs it.
func configure_producer_annex(rows: Array[Dictionary]) -> bool:
    producer_annex_bindings.clear()
    living_signature = ""
    if not residence_extension_ready:
        return false
    var base := residence_extension_base_bounds
    var left := base.position.x
    var lane_y := base.position.y+2.0
    var right := residence_extension_pad.end.x-2.0
    var reserved: Array[Rect2] = []
    for kind: String in ["mine","linh_forest","spirit_field","alchemy_hall"]:
        var raw: Dictionary = native_sites.get(kind,{}).get("A",{})
        var bounds: Array = raw.get("source_bounds",[])
        var xyz: Array = raw.get("source_origin_xyz",[])
        var template: Dictionary = native_feature_rows.get(kind,{})
        if bounds.size()!=2 or xyz.size()!=3 or template.is_empty():
            return false
        var lo: Array = bounds[0]
        var hi: Array = bounds[1]
        var local_min := Vector2(float(lo[0]),-float(hi[1]))-_vec(xyz)
        var extent := Vector2(float(hi[0])-float(lo[0]),float(hi[1])-float(lo[1]))
        var pitch := extent+Vector2(4.0,4.0)
        if extent.x<=0.0 or extent.y<=0.0 or lane_y+pitch.y>residence_extension_pad.position.y:
            return false
        for row: Dictionary in rows:
            var ordinal := int(row.get("instance_index",1))
            if str(row.get("destination",""))!=kind or ordinal<=1:
                continue
            var id := str(row.get("building_id",""))
            if id.is_empty() or not bool(row.get("managed",false)) or ordinal>BuildingSystem.MAX_PRODUCER_INSTANCES or producer_annex_bindings.has(id):
                return false
            var parcel := Rect2(Vector2(right-float(ordinal-1)*pitch.x,lane_y),pitch)
            var footprint := Rect2(parcel.position+Vector2(2,2),extent)
            # Source and home-pad footprints are physically disjoint. Test
            # interior overlap, allowing adjacent reservation boundaries.
            if parcel.intersects(residence_extension_pad) or parcel.intersects(_residence_source_coverage()):
                return false
            for other: Rect2 in reserved:
                if footprint.grow(1.9).intersects(other):
                    return false
            reserved.append(footprint.grow(1.9))
            left=minf(left,parcel.position.x-2.0)
            var origin := footprint.position-local_min
            var at := project_native(origin,residence_extension_z)
            var art := template.duplicate(true)
            var source_rect: Rect2 = template["rect"]
            art["rect"] = Rect2(at+(source_rect.position-Vector2(template["world"])),source_rect.size)
            art["world"] = at
            art["depth"] = origin.x+origin.y
            var stage := Vector2(footprint.get_center().x,footprint.end.y+1.0)
            producer_annex_bindings[id]={"art":art,"world":project_native(stage,residence_extension_z),"native_xy":origin,"footprint":footprint,"parcel":parcel,"status":"HOLD_EXPANDED_ROUTE"}
        lane_y+=pitch.y
    producer_annex_lane_end=lane_y
    # Never pretend an unsupported duplicate site is a mapped building.
    for row: Dictionary in rows:
        if str(row.get("destination",""))!="residence" and int(row.get("instance_index",1))>1 and not producer_annex_bindings.has(str(row.get("building_id",""))):
            return false
    left=floorf(left/RESIDENCE_EXTENSION_CHUNK)*RESIDENCE_EXTENSION_CHUNK
    var next_bounds := Rect2(Vector2(left,base.position.y),Vector2(base.end.x-left,base.size.y))
    if next_bounds!=residence_extension_bounds:
        residence_extension_bounds=next_bounds
        residence_extension_meshes.clear()
    return true

func residence_display_height(xy: Vector2) -> float:
    var source := _residence_source_coverage()
    if xy.x >= source.position.x and xy.x <= source.end.x and xy.y >= source.position.y and xy.y <= source.end.y:
        return height_at(xy)
    if not residence_extension_ready or xy.x < residence_extension_bounds.position.x or xy.x > residence_extension_bounds.end.x or xy.y < residence_extension_bounds.position.y or xy.y > residence_extension_bounds.end.y:
        return NAN
    if xy.x<=source.position.x-residence_extension_ramp:
        return residence_extension_z
    var seam := height_at(Vector2(source.position.x,xy.y))
    var t := clampf((source.position.x-xy.x)/residence_extension_ramp,0.0,1.0)
    return lerpf(seam,residence_extension_z,t*t*(3.0-2.0*t))

# Exact seam sampling uses the existing 0.5-cell heightfield spacing.
# Far flat chunks are coarse meshes; texture UVs retain the existing meadow
# period and world registration. No PNG generation or native source edits.
func _residence_terrain_chunk(rect: Rect2) -> ArrayMesh:
    var key := Vector2i(roundi(rect.position.x),roundi(rect.position.y))
    if residence_extension_meshes.has(key):
        return residence_extension_meshes[key] as ArrayMesh
    var seam_x := _residence_source_coverage().position.x-residence_extension_ramp
    var step := grid_step if rect.end.x > seam_x else 4.0
    var nx := maxi(1,ceili(rect.size.x/step))
    var ny := maxi(1,ceili(rect.size.y/step))
    var vertices := PackedVector2Array()
    var uv := PackedVector2Array()
    var colors := PackedColorArray()
    var indices := PackedInt32Array()
    # CI282 actual green pixels (143817 samples, 5px stride, opaque,
    # G>R+8, G>B+15, R>65, G<210): p5 114/138/95,
    # median 130/155/108, p95 142/163/120. CI297 reserve is visually flat.
    # Color-only meadow patches: no additional mesh vertices/draws, no
    # trees, objects, fake lots or obstruction inside the full legal pad.
    var meadow_low:=Color8(114,138,95)
    var meadow_mid:=Color8(130,155,108)
    var meadow_high:=Color8(142,163,120)
    var bound:=residence_extension_bounds
    for iy in range(ny+1):
        for ix in range(nx+1):
            var xy := rect.position+Vector2(rect.size.x*float(ix)/float(nx),rect.size.y*float(iy)/float(ny))
            var z := residence_display_height(xy)
            if not is_finite(z):
                return null
            vertices.append(project_native(xy,z))
            # Continuous R1 palette shading instead of the repeated gray checker.
            uv.append(xy/32.0)
            # Coherent broad meadow patches with a finer irregular grain;
            # same cached topology and actual source palette at every zoom.
            var patch:=clampf(0.5+0.37*sin(xy.x/23.0+1.2*sin(xy.y/31.0))*cos(xy.y/19.0)+0.24*sin((xy.x-xy.y)/10.0+0.7*cos(xy.y/21.0))+0.12*cos((xy.x+xy.y)/6.5),0.0,1.0)
            var tint:=meadow_low.lerp(meadow_mid,patch*2.0) if patch<0.5 else meadow_mid.lerp(meadow_high,(patch-0.5)*2.0)
            # Irregular color-only margin softens the rectangle in CI296;
            # do not remove, displace, shade out or obstruct any legal lot.
            if not residence_extension_pad.has_point(xy) and xy.x<seam_x:
                var edge:=minf(xy.x-bound.position.x,minf(xy.y-bound.position.y,bound.end.y-xy.y))
                var width:=8.0+2.5*sin((xy.x+xy.y)/13.0)
                tint=tint.lerp(meadow_low,0.85*(1.0-smoothstep(0.0,width,edge)))
            colors.append(tint)
    for iy in range(ny):
        for ix in range(nx):
            var a := iy*(nx+1)+ix
            var b := a+nx+1
            indices.append_array(PackedInt32Array([a,a+1,b+1,a,b+1,b]))
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_COLOR] = colors
    arrays[Mesh.ARRAY_TEX_UV] = uv
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_2D_VERTICES)
    residence_extension_meshes[key] = mesh
    return mesh

func _append_visible_annex_rect(rect: Rect2, camera_world_rect: Rect2, result: Array[Dictionary]) -> void:
    if rect.size.x<=0.0 or rect.size.y<=0.0:
        return
    var projected := Rect2(project_native(rect.position,z_min),Vector2.ZERO)
    for xy: Vector2 in [rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]:
        projected = projected.expand(project_native(xy,z_min))
        projected = projected.expand(project_native(xy,z_max))
    if not projected.intersects(camera_world_rect):
        return
    var mesh := _residence_terrain_chunk(rect)
    if mesh!=null:
        result.append({"mesh":mesh,"native_rect":rect,"world_rect":projected})

func visible_residence_terrain(camera_world_rect: Rect2) -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    if not residence_extension_ready:
        return result
    var bound := residence_extension_bounds
    var seam_x := _residence_source_coverage().position.x-residence_extension_ramp
    # Flat land needs one cached mesh, not hundreds of identical draw calls.
    # Only the 20-unit source transition retains exact 0.5-cell seam sampling.
    _append_visible_annex_rect(Rect2(bound.position,Vector2(seam_x-bound.position.x,bound.size.y)),camera_world_rect,result)
    var ny := ceili(bound.size.y/RESIDENCE_EXTENSION_CHUNK)
    for iy in range(ny):
        var pos := Vector2(seam_x,bound.position.y+float(iy)*RESIDENCE_EXTENSION_CHUNK)
        var rect := Rect2(pos,Vector2(bound.end.x-seam_x,minf(RESIDENCE_EXTENSION_CHUNK,bound.end.y-pos.y)))
        _append_visible_annex_rect(rect,camera_world_rect,result)
    return result

func residence_plot_from_world(world_point: Vector2) -> Vector2i:
    if not residence_extension_ready:
        return SectResidenceSiteV1.UNSELECTED
    var xy := unproject_at_height(world_point,residence_extension_z)
    if not residence_extension_pad.has_point(xy):
        return SectResidenceSiteV1.UNSELECTED
    var logical := residence_logical_cell(xy)
    return Vector2i(roundi(logical.x),roundi(logical.y))

func residence_binding(origin: Vector2i, instance_index: int) -> Dictionary:
    if not residence_chart_ready or residence_templates.size() != 4 or instance_index < 1:
        return {}
    # Use the real instance ordinal only for the art variant, never for site.
    # All future legal origins are still selectable by canonical coordinates.
    var template: Dictionary = residence_templates[(instance_index-1)%residence_templates.size()]
    var center := residence_native_cell(Vector2(origin)+Vector2(SectResidenceSiteV1.HOUSE_FOOTPRINT)*0.5)
    var safe := residence_safe_native_rect(origin)
    var covered := residence_extension_ready and residence_extension_pad.encloses(safe)
    var row := {"logical_origin":origin,"logical_door":SectResidenceSiteV1.doorway(origin),
        "native_xy":center,"mapped_door_xy":residence_native_cell(Vector2(SectResidenceSiteV1.doorway(origin))),
        "native_safe_rect":safe,"source_coverage":_residence_source_coverage().encloses(safe),
        "visual_coverage":covered,"source_module":template["key"],
        "sprite_path":template["path"],"sprite_sha256":template["sha256"],"fit_scale":1.0,
        "status":"HOLD_PHYSICAL_PLACEMENT" if covered else "HOLD_SOURCE_TERRAIN_EXTENSION"}
    if covered:
        var z := residence_display_height(center)+float(template["base_offset_z"])
        if is_finite(z):
            row["native_z"] = z
            row["sprite_rect"] = Rect2(project_native(center,z)-Vector2(template["pivot_px"]),Vector2(template["size_px"]))
    # The mapped logical doorway is NOT an evaluated source entrance; never
    # dispatch an actor along it until the physical route has been resolved.
    return row

func audit_residence_chart(state: SimulationState, houses: Array[Dictionary]) -> Dictionary:
    if state == null or state.sect.world_layout_version != SectResidenceSiteV1.ISOMETRIC_LAYOUT or not residence_chart_ready:
        return {"status":"chart_unavailable"}
    var bindings: Dictionary = {}
    var outside: Array[String] = []
    for house: Dictionary in houses:
        var id := str(house["id"])
        var origin := Vector2i(house["origin"])
        var row := residence_binding(origin,int(house["instance_index"]))
        if row.is_empty():
            return {"status":"template_unavailable","building_id":id}
        bindings[id] = row
        if not bool(row["visual_coverage"]):
            outside.append(id)
    # Same canonical freeform authority, queried once per layout change by
    # the renderer. Do not filter legal plots to the source image bounds.
    var legal := SectResidenceSiteV1.available_plots(state)
    var uncovered := 0
    var coverage := residence_extension_pad
    for origin: Vector2i in legal:
        if not coverage.encloses(residence_safe_native_rect(origin)):
            uncovered += 1
    return {"status":"HOLD_PHYSICAL_PLACEMENT" if residence_extension_ready and outside.is_empty() and uncovered == 0 else "HOLD_SOURCE_TERRAIN_EXTENSION",
        "scale":residence_chart_scale,"bindings":bindings,"outside_visual_coverage":outside,
        "legal_new_plot_count":legal.size(),"legal_new_plots_outside_visual":uncovered,
        "source_coverage_rect":_residence_source_coverage(),"extension_pad":coverage,
        "extension_bounds":residence_extension_bounds,"zone_origin_count":residence_zone_origin_count,
        "authority":"SectResidenceSiteV1 (unchanged)",
        "limits":"native module registration and extension terrain; physical doors, source connection, collision, occlusion and route acceptance pending"}

# Actual source layers/feature sprites, at the native 25:13 registration.
# Source-only residence structures become reusable owned-house sprites;
# do not display four imaginary BuildingStates at their old authoring lots.
func _native_texture_path(root: String, raw: Dictionary) -> String:
    var file := str(raw.get("file",""))
    if file.is_empty() or file != file.get_file() or file in [".",".."]:
        return ""
    var path := root.path_join(file)
    if FileAccess.file_exists(path):
        if _verified_file(root,raw).is_empty():
            return ""
    elif not ResourceLoader.exists(path,"Texture2D"):
        return ""
    return path

func _register_native_art(root: String, complete: Dictionary) -> bool:
    native_static_rows.clear()
    native_feature_rows.clear()
    for key: String in native_sites:
        if key == "residence":
            continue
        var raw: Dictionary = native_sites[key]["A"]
        var path := _native_texture_path(source_root,raw)
        var xyz: Array = raw.get("source_origin_xyz",[])
        var size: Array = raw.get("size",[])
        var pivot: Array = raw.get("anchor",[])
        if path.is_empty() or xyz.size()!=3 or size.size()!=2 or pivot.size()!=2 or float(raw.get("fit_scale",0))!=1.0:
            return false
        var xy := _vec(xyz)
        var at := project_native(xy,float(xyz[2]))
        var row := {"feature":key,"path":path,"rect":Rect2(at-_vec(pivot),_vec(size)),
            "world":at,"depth":xy.x+xy.y,"kind":"feature"}
        native_feature_rows[key] = row
        native_static_rows.append(row)
    var groups: Dictionary = complete.get("groups",{})
    for key: String in groups:
        if key in ["residence_east","residence_north_west","residence_north_east"]:
            continue
        var raw: Dictionary = groups[key]
        var path := _native_texture_path(root,raw)
        var pivot: Array = raw.get("world_zero_px",[])
        var size: Array = raw.get("size",[])
        var depth: Array = raw.get("depth_range",[])
        if path.is_empty() or pivot.size()!=2 or size.size()!=2 or depth.size()!=2 or int(raw.get("pixel_scale",0))!=1:
            return false
        var rect := Rect2(-_vec(pivot),_vec(size))
        var row := {"feature":key,"path":path,"rect":rect,
            "world":rect.get_center(),"depth":(float(depth[0])+float(depth[1]))*.5,"kind":"scenery"}
        if GROUP_DRAW_REGIONS.has(key):
            var region: Rect2=GROUP_DRAW_REGIONS[key]
            if not Rect2(Vector2.ZERO,rect.size).encloses(region):
                return false
            row["draw_region"]=region
            row["draw_rect"]=Rect2(rect.position+region.position,region.size)
        if key == "medicine":
            var bounds: Array = raw["bounds_world"]
            var lo: Array = bounds[0]
            var hi: Array = bounds[1]
            var xy := Vector2((float(lo[0])+float(hi[0]))*.5,-(float(lo[1])+float(hi[1]))*.5)
            row["world"] = project_native(xy,float(lo[2]))
            row["kind"] = "feature"
            native_feature_rows[key] = row
        native_static_rows.append(row)
    return native_feature_rows.size()==12 and native_static_rows.size()==43

# Decoration in the free annex belts only. No collision or land changes.
func native_annex_scenery_rows() -> Array[Dictionary]:
    var result: Array[Dictionary]=[]
    if not residence_extension_ready:
        return result
    var groups: Dictionary={}
    for art: Dictionary in native_static_rows:
        groups[str(art["feature"])]=art
    var reserved: Array[Rect2]=[]
    var bound:=residence_extension_bounds
    var pad:=residence_extension_pad
    var source:=_residence_source_coverage()
    var x_limit:=minf(bound.end.x-residence_extension_ramp-4.0,pad.end.x-3.0)
    # Irregular groves instead of the rows seen in CI295. Transient
    # decoration is removed by actual paid parcel registration; legal house
    # pad, seam and south road stay free, with no placement-rule change.
    var north_height:=maxf(0.0,pad.position.y-bound.position.y-12.0)
    var north_count:=clampi(ceili((x_limit-bound.position.x)/26.0),1,24)
    var west_width:=pad.position.x-bound.position.x
    for belt in range(3):
        if belt==2 and west_width<9.0:
            continue
        var count:=north_count if belt==0 else maxi(1,ceili(float(north_count)*0.65))
        if belt==2:
            count=clampi(ceili(bound.size.y/26.0),1,8)
        for i in range(count):
            var f:=(float(i)+0.5)/float(count)
            var center:=Vector2(lerpf(bound.position.x+7.0,x_limit-4.0,f)+3.5*sin(float(i)*2.39996),bound.position.y+6.0+north_height*(0.48+0.29*sin(float(i)*1.71)))
            if belt==1:
                center.y=163.5+3.0*sin(float(i)*2.17)
            elif belt==2:
                center=Vector2(bound.position.x+west_width*(0.42+0.10*sin(float(i)*2.17)),lerpf(bound.position.y+9.0,bound.end.y-9.0,f))
            for j in range(3):
                var template: Dictionary=ANNEX_SCENERY_REGIONS[posmod(i*3+j+belt*2,5) if j<2 else 5+posmod(i+belt,2)]
                var angle:=float(i)*2.39996+float(j)*2.0944
                var xy:=center+Vector2(cos(angle),sin(angle))*float(3+j*2)
                var radius:=float(template["radius"])+0.5
                var safe:=Rect2(xy-Vector2.ONE*radius,Vector2.ONE*radius*2.0)
                var allowed:=bound.encloses(safe) and safe.end.x<=source.position.x-residence_extension_ramp-2.0 and not pad.grow(2.0).intersects(safe)
                if belt==0 and safe.end.y>=pad.position.y-2.0:
                    allowed=false
                if belt==1 and safe.position.y<156.0:
                    allowed=false
                if belt==2 and (safe.end.x>=pad.position.x-2.0 or (safe.position.y<156.0 and safe.end.y>149.0)):
                    allowed=false
                for producer: Dictionary in producer_annex_bindings.values():
                    if (producer["parcel"] as Rect2).grow(1.0).intersects(safe):
                        allowed=false
                        break
                for old: Rect2 in reserved:
                    if old.intersects(safe):
                        allowed=false
                        break
                if not allowed or not groups.has(str(template["group"])):
                    continue
                var z:=residence_display_height(xy)
                if not is_finite(z):
                    continue
                var at:=project_native(xy,z)
                var region: Rect2=template["region"]
                var dest:=Rect2(at-Vector2(template["pivot"]),region.size)
                result.append({"feature":"annex_scenery","kind":"scenery","annex_source_id":str(template["id"]),"path":groups[str(template["group"])]["path"],"rect":dest,"draw_rect":dest,"draw_region":region,"world":at,"depth":xy.x+xy.y})
                reserved.append(safe)
    return result

func load_evaluated_routes(path: String) -> bool:
    native_route_rows.clear()
    native_route_paths.clear()
    native_motion_routes.clear()
    var receipt := _json(path)
    if receipt.get("schema")!="tmb.imperial.evaluated_routes.v1" or not bool(receipt.get("complete",false)):
        return false
    if receipt.get("source_blend_sha256")!=SOURCE_SHA or receipt.get("complete_manifest_sha256")!=LIVING_COMPLETE_SHA or receipt.get("route_input_sha256")!=EVALUATED_INPUT_SHA:
        return false
    var records: Array = receipt.get("records",[])
    if records.size()!=int(receipt.get("expected_records",0)) or records.size()!=int(receipt.get("completed_records",0)) or records.size() not in [57,58]:
        return false
    for rec: Dictionary in records:
        var id := str(rec.get("id",""))
        var samples: Array = rec.get("samples_xyz",[])
        if id.is_empty() or native_route_rows.has(id) or samples.size()<2:
            return false
        native_route_rows[id] = rec
        if rec.get("status")!="EVALUATED_SAMPLED_CLEAR" or not (rec.get("holds",[]) as Array).is_empty():
            continue
        var points := PackedVector2Array()
        for xyz: Array in samples:
            if xyz.size()!=3 or xyz[2]==null or not _vec(xyz).is_finite() or not is_finite(float(xyz[2])):
                return false
            points.append(project_native(_vec(xyz),float(xyz[2])))
        native_route_paths[id] = points
    _register_native_motion_routes()
    return native_route_rows.size()==records.size()

func native_approach_world(key: String) -> Vector2:
    var aliases := {"main_hall":"hall","ren_than_duong":"body_training","spirit_field":"spirit_field","linh_forest":"spirit_forest","alchemy_hall":"alchemy"}
    var id := "approach:"+str(aliases.get(key,key))
    var record: Dictionary = native_route_rows.get(id,{})
    if record.is_empty():
        record = native_route_rows.get("approach:hall",{})
    var samples: Array = record.get("samples_xyz",[])
    # A held door is NOT traversable. Stage at the last contiguous verified
    # sample before the first obstruction, never on an isolated far-side point.
    # This is a presentation anchor, not approval of a held travel path.
    if not samples.is_empty():
        var last_safe := samples.size()-1
        if record.get("status")!="EVALUATED_SAMPLED_CLEAR":
            last_safe = -1
            var blocked: Dictionary = {}
            for hold: Dictionary in record.get("holds",[]):
                blocked[int(hold.get("i",-1))] = true
            for i in range(samples.size()):
                var sample: Array = samples[i]
                if blocked.has(i) or sample.size()!=3 or sample[2]==null:
                    break
                last_safe = i
        if last_safe>=0:
            var xyz: Array = samples[last_safe]
            if xyz.size()==3 and xyz[2]!=null:
                return project_native(_vec(xyz),float(xyz[2]))
    return Vector2.INF

func native_bounds() -> Rect2:
    var ground: Dictionary = layers.get("ground",{})
    var size: Array = ground.get("size",[])
    if size.size()!=2:
        return Rect2()
    var result := Rect2(-image_origin*image_to_world,_vec(size)*image_to_world)
    var r := residence_extension_bounds
    for xy: Vector2 in [r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)]:
        result = result.expand(project_native(xy,z_min))
        result = result.expand(project_native(xy,z_max))
    return result.grow(64.0)

# Derived arc lengths remove sample-density dependent speed. Never bridge
# a gap or a HOLD using interpolation; preserve the receipt's exact bytes.
func _cache_native_motion_route(id: String,points: PackedVector2Array) -> void:
    if points.size()<2:
        return
    var distances:=PackedFloat64Array([0.0])
    var total:=0.0
    for i in range(1,points.size()):
        total+=points[i-1].distance_to(points[i])
        distances.append(total)
    if total>0.0:
        native_motion_routes[id]={"route_id":id,"path":points,"distances":distances,"length":total}

func _register_native_motion_routes() -> void:
    for role: String in ["mining","forestry"]:
        var haul_id: String="lam_thanh_vu" if role=="mining" else "tran_mac"
        if not native_route_paths.has(haul_id):
            continue
        var haul: PackedVector2Array=native_route_paths[haul_id]
        var haul_xyz: Array=native_route_rows[haul_id]["samples_xyz"]
        var slots: Array=living_slots.get(role,[])
        for i in range(slots.size()):
            var connector_id: String="%s:%d"%[role,i]
            if not native_route_paths.has(connector_id):
                continue
            var connector: PackedVector2Array=native_route_paths[connector_id]
            var samples: Array=native_route_rows[connector_id]["samples_xyz"]
            var root: Array=slots[i]["xyz"]
            var first: Array=samples[0]
            if _vec(root).distance_to(_vec(first))>0.001 or absf(float(root[2])-float(first[2]))>0.001:
                continue
            # Require exact XYZ join, not proximity after 2D projection.
            var join: int=haul_xyz.find(samples[-1])
            if join<0 or join>=haul.size()-1:
                continue
            var points:=connector.duplicate()
            for j in range(join+1,haul.size()):
                points.append(haul[j])
            _cache_native_motion_route(connector_id,points)
    # Every entry in native_route_paths already passed the immutable CLEAR
    # receipt gate. Door transitions may reuse these paths, never HOLDs.
    for raw_id in native_route_paths:
        var id:=str(raw_id)
        if id.begins_with("approach:"):
            _cache_native_motion_route(id,native_route_paths[id])

func native_motion_sample(route: Dictionary,distance: float) -> Dictionary:
    var points: PackedVector2Array=route["path"]
    var lengths: PackedFloat64Array=route["distances"]
    var d:=clampf(distance,0.0,float(lengths[-1]))
    var lo:=0
    var hi:=lengths.size()-1
    while hi-lo>1:
        var mid: int=(lo+hi)>>1
        if float(lengths[mid])<=d:
            lo=mid
        else:
            hi=mid
    var ratio:=clampf((d-float(lengths[lo]))/maxf(float(lengths[hi])-float(lengths[lo]),0.000001),0.0,1.0)
    return {"point":points[lo].lerp(points[hi],ratio),"index":lo,"distance":d}

func native_motion_at_fraction(id: String,fraction: float) -> Dictionary:
    var route: Dictionary=native_motion_routes.get(id,{})
    if route.is_empty():
        return {}
    var motion:=route.duplicate()
    motion.merge(native_motion_sample(route,float(route["length"])*clampf(fraction,0.0,1.0)),true)
    return motion

# Route geometry is independent of the historical actor who earned the
# receipt. Only the actual role, original worksite and source slot qualify.
func native_worker_motion(state: SimulationState, disciple: DiscipleState, job: Dictionary) -> Dictionary:
    if mining_r61_active and bool(job.get("mine_paid_haul",false)) and str(job.get("profession",""))=="mining" and str(job.get("mode",""))=="carry" and int(job.get("mine_reserved_v3",0))>0:
        var paid_site=state.buildings.get(StringName(str(job.get("building_id",""))))
        var paid_slot:=int(living_motion_slots.get(str(disciple.id),-1))
        if paid_site is BuildingState and paid_site.building_type==BuildingSystem.TYPE_MINE and paid_site.instance_index==1 and living_motion_roles.get(str(disciple.id),"")=="mining" and _mine_slot_matches("mining",job,paid_slot):
            var paid_motion:=native_motion_at_fraction("mining:%d"%paid_slot,1.0)
            if not paid_motion.is_empty():
                paid_motion["phase"]="haul_back"
                paid_motion["paid_haul_seconds"]=float(job.get("mine_haul_seconds",0.0))
                return paid_motion
        return {}
    var cycle: Dictionary=disciple.work_cycle_state
    var phase:=str(cycle.get("phase",""))
    var role:=str(job.get("profession",""))
    if phase not in ["travel_out","haul_back"] or role not in ["mining","forestry"] or str(job.get("mode","")) not in ["move","carry"]:
        return {}
    var site=state.buildings.get(StringName(str(cycle.get("building_id",""))))
    if not site is BuildingState or site.instance_index!=1:
        return {}
    var kind:=BuildingSystem.TYPE_MINE if role=="mining" else BuildingSystem.TYPE_LINH_FOREST
    if site.building_type!=kind or str(cycle.get("profession_id",cycle.get("profession","")))!=role:
        return {}
    if living_motion_roles.get(str(disciple.id),"")!=role:
        return {}
    var slot:=int(living_motion_slots.get(str(disciple.id),-1))
    var route_id: String="%s:%d"%[role,slot]
    var definition:=BuildingSystem.new().definition_for(site)
    var maximum:=float(definition.get("work_distance" if phase=="travel_out" else "haul_distance",0.0))
    if maximum<=0.0:
        return {}
    var fraction:=clampf(float(cycle.get("progress",0.0))/maximum,0.0,1.0)
    if phase=="travel_out":
        fraction=1.0-fraction
    var motion:=native_motion_at_fraction(route_id,fraction)
    if not motion.is_empty():
        motion["phase"]=phase
    return motion
