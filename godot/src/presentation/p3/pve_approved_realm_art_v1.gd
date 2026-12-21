extends RefCounted
## Owner-locked scenic art is an entrance/location presentation resource.
## It is not a 192x192 terrain, collider, or navigation authority.
const ROOT := "res://godot/art/pve_direct_map/approved_realm30/"
const REGISTRY := ROOT+"registry.json"
static var _registry: Dictionary = {}

static func entry_for_route(route_id: String) -> Dictionary:
    if _registry.is_empty():
        if not FileAccess.file_exists(REGISTRY):
            return {}
        var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(REGISTRY))
        if not (parsed is Dictionary) or str(parsed.get("schema",""))!="tmb.realm30.approved_scenic.v1":
            return {}
        if int(parsed.get("source_run_id",0))!=50712581368 or str(parsed.get("source_head_sha",""))!="148e37bbd336a518b92ff4c298e7a384ef88f03d":
            return {}
        _registry=parsed
    var maps: Dictionary = _registry.get("maps",{})
    var row: Dictionary = maps.get(route_id,{})
    if str(row.get("route_id",""))!=route_id:
        return {}
    return row.duplicate(true)

static func load_route(route_id: String) -> Texture2D:
    var row := entry_for_route(route_id)
    if row.is_empty():
        return null
    var id := str(row.get("id",""))
    if id.length()!=3 or not id.begins_with("R") or str(row.get("file",""))!=id+".png":
        return null
    var path := ROOT+id+".png"
    if not ResourceLoader.exists(path,"Texture2D"):
        return null
    # Ignore the global resource cache so only the current route's texture is held.
    var texture := ResourceLoader.load(path,"Texture2D",ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
    if texture == null or texture.get_size()!=Vector2(1280,720):
        return null
    return texture

static func draw_card(canvas: CanvasItem, stage: Rect2, texture: Texture2D, title: String, subtitle: String, alpha: float, accent: Color) -> void:
    if texture==null or alpha<=0.0 or stage.size.x<200.0 or stage.size.y<180.0:
        return
    var width:=minf(320.0,minf(stage.size.x*0.56,(stage.size.y-80.0)*16.0/9.0))
    var image_size:=Vector2(width,width*9.0/16.0)
    var panel_size:=image_size+Vector2(12.0,54.0)
    var panel:=Rect2(stage.get_center()-panel_size*0.5,panel_size)
    canvas.draw_rect(panel,Color(0.012,0.026,0.030,0.94*alpha))
    canvas.draw_texture_rect(texture,Rect2(panel.position+Vector2(6.0,6.0),image_size),false,Color(1,1,1,alpha))
    canvas.draw_rect(panel,Color(accent.r,accent.g,accent.b,0.88*alpha),false,1.2)
    var font: Font = ThemeDB.fallback_font
    if font!=null:
        var text_at:=panel.position+Vector2(6.0,image_size.y+23.0)
        canvas.draw_string(font,text_at,title,HORIZONTAL_ALIGNMENT_CENTER,width,16,Color(0.98,0.94,0.82,alpha))
        canvas.draw_string(font,text_at+Vector2(0.0,17.0),subtitle,HORIZONTAL_ALIGNMENT_CENTER,width,10,Color(accent.r,accent.g,accent.b,alpha))
