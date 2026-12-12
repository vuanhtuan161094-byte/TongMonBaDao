extends AnimatedSprite2D
class_name SectASCharCandidateSpriteV1
## Candidate AS-CHAR held prop renderer: independent Sprite2D per socket,
## per authored keyframe; no rig, frame generation or VFX. The source manifests
## are read-only. A known missing grip is used as recorded fallback, not silently
## claimed as artist-approved.
@export_file("*.json") var socket_manifest_path := ""
const WEAPON_LIBRARY := "res://assets/p3/baked_candidates/weapon_library_v1/candidate/ASCHAR_24_ACTOR_WEAPON_BINDINGS_V9_3_CANDIDATE.json"
var _socket_frames: Dictionary = {}
var _props: Dictionary = {}
var _body_baseline := 359.0
var _attachments: Array = []
var _asset_library: Dictionary = {}
var _source_weapon: Dictionary = {}
# MAP01 only: authored coordinates must survive Web import downsampling.
# Other consumers retain their accepted existing animation/attachment path.
const NATIVE_AUTHORED_SCALE := 55.0 / 338.0
var _native_map_registration := false
var _manifest_loaded := false
var _authored_canvas := Vector2(384.0,384.0)
var _native_receipt: Dictionary = {}

func enable_native_map_registration() -> void:
    _native_map_registration=true
    refresh_native_registration()

func refresh_native_registration() -> void:
    if _native_map_registration and _manifest_loaded:
        _aschar_frame_changed()

func native_registration_receipt() -> Dictionary:
    return _native_receipt.duplicate(true) if _native_map_registration else {}

static func _positive_canvas(raw: Variant,fallback: Vector2) -> Vector2:
    if raw is Array and raw.size()==2:
        var v:=Vector2(float(raw[0]),float(raw[1]))
        if v.is_finite() and v.x>0.0 and v.y>0.0:
            return v
    return fallback

func _ready() -> void:
    centered = true
    var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(socket_manifest_path))
    if data is Dictionary:
        _body_baseline = float(data.get("foot_baseline_y_px",359.0))
        _authored_canvas = _positive_canvas(data.get("body_canvas_px",[]),Vector2(384.0,384.0))
        _attachments = Array(data.get("attachments",[]))
        _source_weapon = Dictionary(data.get("weapon_asset",{}))
        for row in data.get("body_frames",[]):
            if row is Dictionary:
                _socket_frames["%s:%d" % [str(row.get("clip","")),int(row.get("frame",-1))]] = row
    var library: Variant = JSON.parse_string(FileAccess.get_file_as_string(WEAPON_LIBRARY))
    if library is Dictionary:
        _asset_library = Dictionary(library.get("asset_library",{}))
    for attach in _attachments:
        if not (attach is Dictionary):
            continue
        var asset_id := str(attach.get("asset_id",""))
        var info: Dictionary = _asset_library.get(asset_id,{})
        if asset_id == "owner_liked_jian_existing":
            info = _source_weapon
        var path := str(info.get("path",""))
        if path.is_empty() or not ResourceLoader.exists(path,"Texture2D"):
            continue
        var texture := ResourceLoader.load(path,"Texture2D") as Texture2D
        if texture == null:
            continue
        var prop := Sprite2D.new()
        prop.name = "ASCHARHeld_"+asset_id
        prop.texture = texture
        prop.centered = false
        add_child(prop)
        _props[str(attach.get("slot",""))] = {
            "node":prop,"asset":info,"slot":str(attach.get("slot",""))}
    _manifest_loaded=true
    frame_changed.connect(_aschar_frame_changed)
    animation_changed.connect(_aschar_frame_changed)
    _aschar_frame_changed()

func _aschar_frame_changed() -> void:
    if sprite_frames == null or not sprite_frames.has_animation(animation):
        return
    var tex := sprite_frames.get_frame_texture(animation,frame)
    if tex == null:
        return
    var source_action := str(animation)
    if source_action == "stand":
        source_action = "idle_front"
    elif source_action == "walk":
        source_action = "walk_front" if _socket_frames.has("walk_front:%d" % frame) else "idle_front"
    var raw: Dictionary = _socket_frames.get("%s:%d" % [source_action,frame],{})
    if _native_map_registration:
        _apply_native_frame(tex,raw,source_action)
        return
    var grips: Dictionary = raw.get("grip_sockets",{})
    var baseline := float(raw.get("source_foot_baseline_y_px",
        430.0 if tex.get_size() == Vector2(400,440) else _body_baseline))
    offset = Vector2(0.0,tex.get_height()*0.5-baseline)
    var foot := Vector2(tex.get_width()*0.5,baseline)
    for row in _props.values():
        var prop: Sprite2D = row["node"]
        var slot := str(row.get("slot",""))
        var grip: Dictionary = grips.get(slot,{})
        if grip.is_empty() and slot != "main_hand":
            grip = grips.get("main_hand",{})
        if grip.is_empty():
            prop.visible = false
            continue
        var info: Dictionary = row["asset"]
        var anchor: Array = grip.get("body_grip_px",[foot.x,foot.y-100])
        var weapon_grip: Array = info.get("grip_px",
            info.get("asset_grip_px",[prop.texture.get_width()*0.5,prop.texture.get_height()*0.5]))
        var base_scale := float(info.get("asset_scale",0.0))
        var socket_scale := float(grip.get("scale_multiplier",0.30))
        if base_scale <= 0.0:
            base_scale = socket_scale
        prop.position = Vector2(float(anchor[0]),float(anchor[1]))-foot
        prop.scale = Vector2.ONE*maxf(base_scale,0.01)
        prop.offset = -Vector2(float(weapon_grip[0]),float(weapon_grip[1]))
        prop.rotation_degrees = float(grip.get("rotation_deg",0.0))
        prop.visible = bool(raw.get("weapon_visible",true)) or slot.begins_with("hand_")
        prop.show_behind_parent = str(grip.get("draw_order","")).contains("BEHIND")

# Convert the complete source canvas, not per-frame alpha bounds. A 160/192px
# Web import, 384px original, or authored 256px directional atlas therefore
# uses the same anatomical scale and ground root. Never invent side sockets.
func _apply_native_frame(tex: Texture2D,raw: Dictionary,source_action: String) -> void:
    var authored:=_positive_canvas(raw.get("source_canvas_px",[]),_authored_canvas)
    var imported:=tex.get_size()
    if imported.x<=0.0 or imported.y<=0.0:
        return
    var ratio:=imported/authored
    var baseline:=float(raw.get("source_foot_baseline_y_px",_body_baseline))
    var foot:=Vector2(authored.x*0.5,baseline)
    offset=Vector2(0.0,imported.y*0.5-baseline*ratio.y)
    scale=Vector2.ONE*NATIVE_AUTHORED_SCALE/ratio
    var grips: Dictionary=raw.get("grip_sockets",{})
    var body_error: float=(Vector2(0.0,baseline*ratio.y-imported.y*0.5)+offset).length()
    var max_error:=0.0
    var visible_props:=0
    var held_slots: Array[String]=[]
    for value in _props.values():
        var row: Dictionary=value
        var prop: Sprite2D=row["node"]
        var slot:=str(row.get("slot",""))
        var grip: Dictionary=grips.get(slot,{})
        var anchor: Variant=grip.get("body_grip_px",[])
        if not anchor is Array or anchor.size()!=2 or (not bool(raw.get("weapon_visible",true)) and not slot.begins_with("hand_")):
            prop.hide()
            continue
        var info: Dictionary=row["asset"]
        var original_weapon:=_positive_canvas(info.get("dimensions_px",[]),prop.texture.get_size())
        var weapon_ratio:=prop.texture.get_size()/original_weapon
        var weapon_grip: Variant=info.get("grip_px",info.get("asset_grip_px",[]))
        if not weapon_grip is Array or weapon_grip.size()!=2 or weapon_ratio.x<=0.0 or weapon_ratio.y<=0.0:
            prop.hide()
            continue
        var asset_scale:=float(info.get("asset_scale",0.0))
        if asset_scale<=0.0:
            asset_scale=float(grip.get("scale_multiplier",0.0))
        if asset_scale<=0.0:
            prop.hide()
            continue
        var angle:=deg_to_rad(float(grip.get("rotation_deg",0.0)))
        var at: Vector2=Vector2(float(anchor[0]),float(anchor[1]))-foot
        var bx:=Vector2(cos(angle),sin(angle))*asset_scale
        var by:=Vector2(-sin(angle),cos(angle))*asset_scale
        if flip_h:
            # AnimatedSprite2D flips its pixels, not its child Sprite2D.
            # Reflect the same authored grip and both rigid-weapon axes.
            at.x=-at.x
            bx.x=-bx.x
            by.x=-by.x
        var imported_grip:=Vector2(float(weapon_grip[0]),float(weapon_grip[1]))*weapon_ratio
        prop.flip_h=false
        prop.flip_v=false
        prop.offset=-imported_grip
        prop.transform=Transform2D(bx*ratio/weapon_ratio.x,by*ratio/weapon_ratio.y,at*ratio)
        prop.show_behind_parent=str(grip.get("draw_order","")).contains("BEHIND")
        prop.show()
        var actual: Vector2=(prop.transform*(imported_grip+prop.offset))*scale
        max_error=maxf(max_error,actual.distance_to(at*NATIVE_AUTHORED_SCALE))
        visible_props+=1
        held_slots.append(slot)
    _native_receipt={"kind":"authored_sprite","clip":source_action,"frame":frame,
        "authored":[authored.x,authored.y],"imported":[imported.x,imported.y],
        "authored_world_scale":NATIVE_AUTHORED_SCALE,"foot_error_px":body_error,
        "grip_error_world_px":max_error,"visible_props":visible_props,"held_slots":held_slots,
        "authored_socket_row":not raw.is_empty(),"mirrored":flip_h}
