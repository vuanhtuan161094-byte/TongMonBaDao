extends RefCounted
## MAP01 V4 MASTER: one complete source, or the unchanged compatibility art.
## No new layout, save fields, work slots, simulation or PvE data.
const ROOT := "res://art/map01/master/"
const MANIFEST := ROOT + "manifest.json"
const MANIFEST_SHA := "64e96b415f0b8bb09c3c3881537de67c311c7cefef028857835930b66078822f"
const MASTER_SHA := "c90256dc9b629f90cbfce01087662dbc52f06c5c66bbcfaa9f52fb2edebcb7cf"
const REQUIRED_SITES := ["main_hall","warehouse","forge","residence","cultivation","ren_than_duong","medicine","alchemy_hall","mine","linh_forest","spirit_field","guidance","gate"]
const REQUIRED_DECOR := ["bamboo","pond","rock_cluster","peach"]
const REQUIRED_MATERIALS := ["meadow","paving"]
var ready := false
var status := "not_checked"
var _attempted := false
var _sites: Dictionary = {}
var _decor: Dictionary = {}
var _materials: Dictionary = {}

func _reject(reason: String) -> bool:
    status = reason
    return false

# Godot JSON decodes numeric tokens to floats. Compare numeric values explicitly;
# Array Variant equality can reject [50.0,26.0] against an integer literal array.
static func projection_matches(pixel_scale: Variant, projection: Variant) -> bool:
    if not (pixel_scale is int or pixel_scale is float) or float(pixel_scale) != 2.0:
        return false
    if not projection is Array or projection.size() != 2:
        return false
    for value: Variant in projection:
        if not (value is int or value is float):
            return false
    return float(projection[0]) == 50.0 and float(projection[1]) == 26.0

func load_all() -> bool:
    if _attempted:
        return ready
    _attempted = true
    if not FileAccess.file_exists(MANIFEST):
        return _reject("master_pack_absent")
    if FileAccess.get_sha256(MANIFEST) != MANIFEST_SHA:
        return _reject("manifest_digest_mismatch")
    var f := FileAccess.open(MANIFEST,FileAccess.READ)
    if f == null:
        return _reject("manifest_open_failed")
    var parsed: Variant = JSON.parse_string(f.get_as_text())
    if not parsed is Dictionary:
        return _reject("manifest_not_dictionary")
    var doc: Dictionary = parsed
    if doc.get("schema") != "tmb.map01.master.runtime.v1" or doc.get("master_sha256") != MASTER_SHA:
        return _reject("source_identity_mismatch")
    if not projection_matches(doc.get("pixel_scale"),doc.get("projection")):
        return _reject("projection_mismatch")
    var all_sites: Variant = doc.get("sites")
    var all_decor: Variant = doc.get("decor")
    var all_materials: Variant = doc.get("materials")
    if not all_sites is Dictionary or not all_decor is Dictionary or not all_materials is Dictionary:
        return _reject("manifest_sections_missing")
    if all_sites.size() != REQUIRED_SITES.size() or all_decor.size() != REQUIRED_DECOR.size() or all_materials.size() != REQUIRED_MATERIALS.size():
        return _reject("manifest_scope_mismatch")
    var next_sites: Dictionary = {}
    var next_decor: Dictionary = {}
    var next_materials: Dictionary = {}
    for kind: String in REQUIRED_SITES:
        var views: Variant = all_sites.get(kind)
        if not views is Dictionary:
            return _reject("site_missing:" + kind)
        var pair: Dictionary = {}
        for view: String in ["A","B"]:
            var rec := _load_entry(views.get(view),kind + ("_0.png" if view == "A" else "_1.png"))
            if rec.is_empty():
                return _reject("site_invalid:" + kind + ":" + view)
            pair[view] = rec
        next_sites[kind] = pair
    for kind: String in REQUIRED_DECOR:
        var rec := _load_entry(all_decor.get(kind),"decor_" + kind + ".png")
        if rec.is_empty():
            return _reject("decor_invalid:" + kind)
        next_decor[kind] = rec
    for kind: String in REQUIRED_MATERIALS:
        var rec := _load_entry(all_materials.get(kind),kind + ".png")
        if rec.is_empty():
            return _reject("material_invalid:" + kind)
        next_materials[kind] = rec
    # Retain every texture; CanvasItem only retains draw commands.
    _sites = next_sites
    _decor = next_decor
    _materials = next_materials
    ready = true
    status = "master_pack_complete"
    return true

func _load_entry(raw: Variant, expected_file: String) -> Dictionary:
    if not raw is Dictionary:
        return {}
    var row: Dictionary = raw
    if row.get("file") != expected_file:
        return {}
    var dimensions: Variant = row.get("size")
    var anchor_data: Variant = row.get("anchor")
    if not dimensions is Array or not anchor_data is Array:
        return {}
    if dimensions.size() != 2 or anchor_data.size() != 2:
        return {}
    for v: Variant in [dimensions[0],dimensions[1],anchor_data[0],anchor_data[1]]:
        if not (v is int or v is float):
            return {}
    var size := Vector2(float(dimensions[0]),float(dimensions[1]))
    var anchor := Vector2(float(anchor_data[0]),float(anchor_data[1]))
    if not size.is_finite() or not anchor.is_finite() or size.x <= 0 or size.y <= 0:
        return {}
    if absf(anchor.x) > size.x*2.0 or absf(anchor.y) > size.y*2.0:
        return {}
    var sha := str(row.get("sha256",""))
    if sha.length() != 64 or not sha.is_valid_hex_number():
        return {}
    var path := ROOT + expected_file
    # Native checkout has PNG bytes. Exported Web has imported resources;
    # the build gate must hash the originals before export.
    if FileAccess.file_exists(path) and FileAccess.get_sha256(path) != sha:
        return {}
    if not ResourceLoader.exists(path,"Texture2D"):
        return {}
    var tex := ResourceLoader.load(path) as Texture2D
    if tex == null or tex.get_size() != size:
        return {}
    return {"texture":tex,"anchor":anchor}

func entry_for_site(kind: String,view: String) -> Dictionary:
    if not ready:
        return {}
    var pair: Dictionary = _sites.get(kind,{})
    return pair.get(view,{})

func entry_for_decor(kind: String) -> Dictionary:
    return _decor.get(kind,{}) if ready else {}

func material_texture(kind: String) -> Texture2D:
    var row: Dictionary = _materials.get(kind,{})
    return row.get("texture") as Texture2D if ready else null

func draw_site(world: Node2D,at: Vector2,kind: String,view: String,tint: Color = Color.WHITE) -> bool:
    var row := entry_for_site(kind,view)
    if row.is_empty():
        return false
    var tex := row["texture"] as Texture2D
    var anchor: Vector2 = row["anchor"]
    world.draw_texture_rect(tex,Rect2(at-anchor*0.5,tex.get_size()*0.5),false,tint)
    return true
