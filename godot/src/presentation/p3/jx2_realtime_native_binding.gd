extends Node2D
# Private single-actor JX2 source palette consumer. The original row-affine
# inverse-bind @ ANI transforms are used directly, without decomposing or retargeting.
const DECODED_TEXTURE_SHA := {
    "014076f8c7b58a5972938f51258a05028c7580f491c703640d172200811f5dbf.png":"086e96383de0f3589697b29337a644703933e79f8ce37c78d0c91ea6a7a20325",
    "88461efebdde206eba39eaa1470f9448517b917cecb9c09e391fb4fa39d2e2d8.png":"e817a02cedb9d3da840b869685203660010d3aa8a2695ca91bfb65f4e65aae1c",
    "d8ded1916501351ba06f37371a857078357556847e9fc193e56cf959134a29f1.png":"ba45f75c7fb36b77e99c4abf1806ca89169153d6aef317be1f8b71f5b05b8532"
}
# Private staging appends .bin to the original bytes to bypass texture import.
# No host paths or runtime downloads are needed by the Web export.
const PACKED_PALETTE := "res://private_jx2/native_palette_candidate.json.bin"
const PALETTE_SHA := "52bb9004ca8dbce6d16ada5b1a2158aaac77b4fb2fb37ec7216181845e97de17"

static func palette_path() -> String:
    if not OS.has_feature("web"):
        var path := OS.get_environment("TMB_JX2_REALTIME_PALETTE")
        if not path.is_empty():
            return path
    if OS.has_feature("tmb_private_jx2"):
        return PACKED_PALETTE if FileAccess.file_exists(PACKED_PALETTE) else ""
    return ""

var viewport: SubViewport
var camera: Camera3D
var sprite: Sprite2D
var data: Dictionary
var parts: Array[Dictionary] = []
var action := ""
var elapsed := 0.0
var frame := -1
var yaw := 3.5
var display_height := 55.0
var ready_ok := false

func open_private(path: String) -> bool:
    if ready_ok or not is_inside_tree() or path.is_empty() or not FileAccess.file_exists(path):
        return false
    var bytes := FileAccess.get_file_as_bytes(path)
    if _digest(bytes) != PALETTE_SHA:
        return false
    var parsed: Variant = JSON.parse_string(bytes.get_string_from_utf8())
    if not parsed is Dictionary or parsed.get("schema") != "tmb.jx2.native.runtime_palette_candidate.v1" or parsed.get("actor_candidate") != "candidate_0016":
        return false
    var base := path.get_base_dir()
    var suffix := ".bin" if path == PACKED_PALETTE else ""
    # Finish source validation before allocating a viewport or any RenderingServer RID.
    var images := {}
    for row: Dictionary in parsed["parts"]:
        for pair in [[row["mesh_sha256"],"mesh"],[row["material_sha256"],"mtl"]]:
            if FileAccess.get_sha256(base.path_join("native/"+pair[0]+"."+pair[1]+suffix)) != pair[0]:
                return false
        for tx: Dictionary in row["textures"]:
            var src := base.path_join(str(tx["path"]))
            if FileAccess.get_sha256(src+suffix) != tx["sha256"]:
                return false
            var png := src.get_basename()+".png"
            if not DECODED_TEXTURE_SHA.has(png.get_file()) or not FileAccess.file_exists(png+suffix):
                return false
            var pixels := FileAccess.get_file_as_bytes(png+suffix)
            if _digest(pixels) != DECODED_TEXTURE_SHA[png.get_file()]:
                return false
            var image := Image.new()
            if image.load_png_from_buffer(pixels) != OK:
                return false
            images[tx["path"]] = image
    for key: String in parsed["clips"]:
        var h: String = parsed["clips"][key]["source_sha256"]
        if FileAccess.get_sha256(base.path_join("native/"+h+".ani"+suffix)) != h:
            return false
    data = parsed
    viewport = SubViewport.new()
    viewport.size = Vector2i(224,224) if display_height <= 55.0 else Vector2i(512,512)
    viewport.own_world_3d = true
    viewport.transparent_bg = true
    viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
    viewport.msaa_3d = Viewport.MSAA_4X
    add_child(viewport)
    var env_node := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color.BLACK
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.91,0.94,1.0)
    env.ambient_light_energy = 0.82
    env_node.environment = env
    viewport.add_child(env_node)
    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-48,-35,0)
    light.light_color = Color(1.0,0.95,0.86)
    light.light_energy = 0.52
    viewport.add_child(light)
    camera = Camera3D.new()
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 260.0
    camera.near = 0.1
    camera.far = 2000.0
    viewport.add_child(camera)
    camera.current = true
    sprite = Sprite2D.new()
    sprite.texture = viewport.get_texture()
    sprite.centered = false
    sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
    add_child(sprite)
    for row: Dictionary in data["parts"]:
        if not _make_part(row,images[row["textures"][0]["path"]]):
            _release()
            return false
    ready_ok = true
    _camera()
    play_source("idle","down")
    return true

func _v3(v: Array) -> Vector3:
    return Vector3(float(v[0]),float(v[1]),float(v[2]))

func _digest(bytes: PackedByteArray) -> String:
    var context := HashingContext.new()
    if bytes.is_empty() or context.start(HashingContext.HASH_SHA256)!=OK or context.update(bytes)!=OK:
        return ""
    return context.finish().hex_encode()

func _make_part(row: Dictionary,im: Image) -> bool:
    var verts := PackedVector3Array()
    var norms := PackedVector3Array()
    var uv := PackedVector2Array()
    var indices := PackedInt32Array()
    var bones := PackedInt32Array()
    var weights := PackedFloat32Array()
    for i in range(row["positions"].size()):
        verts.append(_v3(row["positions"][i]))
        norms.append(_v3(row["normals"][i]))
        var t: Array = row["uv"][i]
        uv.append(Vector2(t[0],t[1]))
        var w: Array = row["weights_normalized_runtime_candidate"][i]
        var n := 0
        for j in range(w.size()):
            if float(w[j]) > 0.0:
                bones.append(j)
                weights.append(w[j])
                n += 1
        if n > 4 or n == 0:
            return false
        for j in range(n,4):
            bones.append(0)
            weights.append(0.0)
    for tri: Array in row["indices"]:
        for idx: int in tri:
            indices.append(idx)
    var arrays: Array = []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = verts
    arrays[Mesh.ARRAY_NORMAL] = norms
    arrays[Mesh.ARRAY_TEX_UV] = uv
    arrays[Mesh.ARRAY_INDEX] = indices
    arrays[Mesh.ARRAY_BONES] = bones
    arrays[Mesh.ARRAY_WEIGHTS] = weights
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    var mat := StandardMaterial3D.new()
    mat.albedo_texture = ImageTexture.create_from_image(im)
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    mat.roughness = 1.0
    mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
    mat.alpha_scissor_threshold = 0.15
    mesh.surface_set_material(0,mat)
    var skel := RenderingServer.skeleton_create()
    RenderingServer.skeleton_allocate_data(skel,row["bone_palette"].size(),false)
    var inst := RenderingServer.instance_create()
    RenderingServer.instance_set_base(inst,mesh.get_rid())
    RenderingServer.instance_set_scenario(inst,viewport.find_world_3d().scenario)
    RenderingServer.instance_attach_skeleton(inst,skel)
    RenderingServer.instance_set_custom_aabb(inst,AABB(Vector3(-160,-50,-160),Vector3(320,320,320)))
    parts.append({"slot":row["slot"],"mesh":mesh,"mat":mat,"skel":skel,"inst":inst})
    return true

func _camera() -> void:
    var target := Vector3(0,80,0)
    var angle := deg_to_rad(30.0)
    camera.position = target + Vector3(sin(yaw)*cos(angle),sin(angle),cos(yaw)*cos(angle))*600.0
    camera.look_at(target)
    # Calibrated at the exact source idle frame, fixed across other frames.
    var factor := display_height / (166.00809684807908 * float(viewport.size.y) / 260.0)
    sprite.scale = Vector2.ONE*factor
    sprite.position = -camera.unproject_position(Vector3.ZERO)*factor

# Imperial is an orthographic view at 30 degrees. Undo the foreshortening
# before taking the azimuth, leaving the feet and simulation path alone.
static func route_yaw(delta: Vector2) -> float:
    return PI - atan2(delta.x,delta.y / sin(deg_to_rad(30.0)))

func play_source(key: String,facing: String,route_delta := Vector2.ZERO) -> bool:
    if not ready_ok or not data["clips"].has(key):
        return false
    var next_yaw: float = 3.5 + float({"down":0,"left":1,"up":2,"right":3}.get(facing,0))*PI/2.0
    if not route_delta.is_zero_approx():
        next_yaw = route_yaw(route_delta)
    var redraw := not visible or not is_equal_approx(next_yaw,yaw)
    if not is_equal_approx(next_yaw,yaw):
        yaw = next_yaw
        _camera()
    if action != key:
        action = key
        elapsed = 0
        _pose(0)
    show()
    if redraw:
        _request_render()
    set_process(is_visible_in_tree())
    return true

func _pose(idx: int) -> void:
    var clip: Dictionary = data["clips"][action]
    for part: Dictionary in parts:
        var transforms: Array = clip["palette_row_matrices_by_part"][part["slot"]][idx]
        for j in range(transforms.size()):
            var m: Array = transforms[j]
            # Source row-vector affine matrix -> Godot column-vector basis.
            var t := Transform3D(Basis(_v3(m[0]),_v3(m[1]),_v3(m[2])),_v3(m[3]))
            RenderingServer.skeleton_bone_set_transform(part["skel"],j,t)
    frame = idx
    _request_render()

func _process(delta: float) -> void:
    if not ready_ok or action.is_empty() or not is_visible_in_tree():
        return
    elapsed += delta*1000.0
    var clip: Dictionary = data["clips"][action]
    var idx := posmod(floori(elapsed/float(clip["interval_raw"])),int(clip["frames"]))
    if idx != frame:
        _pose(idx)

func suspend() -> void:
    hide()
    set_process(false)
    if viewport != null:
        viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _request_render() -> void:
    if ready_ok and is_visible_in_tree():
        viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func _notification(what: int) -> void:
    if what == NOTIFICATION_VISIBILITY_CHANGED and ready_ok:
        set_process(is_visible_in_tree())
        if is_visible_in_tree():
            _request_render()
        else:
            viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _exit_tree() -> void:
    _release()

func _release() -> void:
    ready_ok = false
    set_process(false)
    for part: Dictionary in parts:
        RenderingServer.free_rid(part["inst"])
        RenderingServer.free_rid(part["skel"])
    parts.clear()
    if is_instance_valid(sprite):
        sprite.free()
    if is_instance_valid(viewport):
        viewport.free()
    sprite = null
    viewport = null
    camera = null
    action = ""
    frame = -1
    yaw = 3.5
    data = {}
