extends RefCounted
## Explicit local single-actor JX visual preview; never active in Web builds.
## No Save, skill, actor identity, damage, VFX or gameplay authority.
static var _directory := ""
static var _clips: Dictionary = {}
static var _textures: Dictionary = {}
static var _attempted := false

static func _load_manifest(directory: String) -> bool:
    if _attempted:
        return directory == _directory and _clips.size() == 24
    _attempted = true
    _directory = directory
    if not directory.is_absolute_path():
        return false
    var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(directory.path_join("manifest.json")))
    if not parsed is Dictionary:
        return false
    if str(parsed.get("schema","")) != "jx_direct_preview_v1" or not bool(parsed.get("review_only",false)):
        return false
    if str(parsed.get("source_commit","")) != "df82d71e5ce0a507725b8798f3d4f9fd56ff08b7":
        return false
    var clips: Dictionary = parsed.get("clips",{})
    for action in ["idle","run","attack","cast","hit","die"]:
        for direction in ["front","right","back","left"]:
            var key: String = action+"_"+direction
            var row: Dictionary = clips.get(key,{})
            var files: Array = row.get("layers",[])
            if files.size() != 3 or int(row.get("count",0)) <= 0 or int(row.get("cols",0)) <= 0 or float(row.get("cycle_secs",0.0)) <= 0.0:
                return false
            var cell: Array = row.get("cell",[])
            var origin: Array = row.get("origin",[])
            if cell.size() != 2 or origin.size() != 2 or int(cell[0]) <= 0 or int(cell[1]) <= 0:
                return false
            for file in files:
                var name := str(file)
                if name.get_file() != name or not name.ends_with(".png") or not FileAccess.file_exists(directory.path_join(name)):
                    return false
    _clips = clips
    return _clips.size() == 24

static func _layer_textures(key: String, row: Dictionary) -> Array:
    if _textures.has(key):
        return _textures[key]
    var textures: Array = []
    var cell: Array = row["cell"]
    var cols: int = int(row["cols"])
    var rows: int = ceili(float(row["count"])/float(cols))
    for file in row["layers"]:
        var image := Image.load_from_file(_directory.path_join(str(file)))
        if image == null or image.is_empty() or image.get_size() != Vector2i(int(cell[0])*cols,int(cell[1])*rows):
            _textures[key] = []
            return []
        textures.append(ImageTexture.create_from_image(image))
    _textures[key] = textures
    return textures

static func draw_actor(canvas: CanvasItem, actor_id: String, sex: String, action: String,
        foot: Vector2, facing: Vector2, age: float, crowd_scale: float, cue: Dictionary) -> bool:
    if OS.has_feature("web"):
        return false
    var requested := OS.get_environment("TMB_JX_PREVIEW_ACTOR_ID")
    var directory := OS.get_environment("TMB_JX_DIRECT_PREVIEW_DIR")
    if requested.is_empty() or requested != actor_id or sex.to_lower() != "male" or directory.is_empty():
        return false
    if not _load_manifest(directory):
        return false
    var verb := action
    if verb == "walk":
        verb = "run"
    elif verb in ["death","downed"]:
        verb = "die"
    if verb not in ["idle","run","attack","cast","hit","die"]:
        return false
    var direction := "front"
    if absf(facing.x) >= absf(facing.y):
        direction = "right" if facing.x >= 0.0 else "left"
    else:
        direction = "front" if facing.y >= 0.0 else "back"
    var key := verb+"_"+direction
    var row: Dictionary = _clips[key]
    var textures := _layer_textures(key,row)
    if textures.size() != 3:
        return false
    var duration := float(row["cycle_secs"])
    var elapsed := maxf(0.0,age)
    if verb in ["idle","run"]:
        elapsed = fposmod(elapsed,duration)
    elif verb != "die" and str(cue.get("action","")) == action:
        var span := float(cue.get("until",0.0))-float(cue.get("started",0.0))
        if is_finite(span) and span > 0.0:
            elapsed = duration*clampf(elapsed/span,0.0,1.0)
    var count := int(row["count"])
    var index := clampi(floori(elapsed/duration*count),0,count-1)
    var cols := int(row["cols"])
    var cell_data: Array = row["cell"]
    var origin_data: Array = row["origin"]
    var cell := Vector2(float(cell_data[0]),float(cell_data[1]))
    var origin := Vector2(float(origin_data[0]),float(origin_data[1]))
    var region := Rect2(Vector2(float(index%cols),float(floori(float(index)/float(cols))))*cell,cell)
    var draw_scale := 0.90*maxf(0.0,crowd_scale)
    var dest := Rect2(foot+origin*draw_scale,cell*draw_scale)
    for texture in textures:
        canvas.draw_texture_rect_region(texture,dest,region,Color.WHITE)
    return true
