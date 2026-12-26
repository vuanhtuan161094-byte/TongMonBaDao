extends RefCounted
# Private opt-in visual adapter. No gameplay, asset distribution or species changes.
const CAPACITY := 12
var clips: Dictionary = {}
var source_dir := ""
var reference_height := 345.0
var cache: Dictionary = {}
var lru: Array[String] = []
var peak_cache_count := 0
var peak_cache_rgba_bytes := 0
var cache_hits := 0
var cache_misses := 0
var last_key := ""
var last_box := Rect2()
var last_offset := 0.0
var last_action := ""
var last_tint := Color.WHITE
func prepare(path: String) -> bool:
    var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path.path_join("motion_manifest.json")))
    if not data is Dictionary or int(data.get("fps",0)) != 30: return false
    var height := float(data.get("body_reference_px",0.0))
    if height <= 0.0 or not is_finite(height): return false
    var new_clips: Dictionary = data.get("clips",{})
    for key in ["idle","walk","attack","cast","dash"]:
        if not new_clips.has(key): return false
    for key in new_clips:
        if not new_clips[key] is Dictionary: return false
        var frames: Array = new_clips[key].get("frames",[])
        if frames.is_empty(): return false
        for row in frames:
            var name := str(row.get("file",""))
            if name.is_empty() or name.is_absolute_path() or name.contains("..") or name.contains("\\") or not name.ends_with(".webp"): return false
            if not FileAccess.file_exists(path.path_join(name)) or not bool(row.get("visible_rgba_exact",false)): return false
            if row.get("anchor",[]).size()!=2: return false
    source_dir=path
    reference_height=height
    clips=new_clips
    cache.clear()
    lru.clear()
    return true
func cel(row: Dictionary) -> Texture2D:
    var key := str(row.file)
    if cache.has(key):
        cache_hits+=1
        lru.erase(key)
        lru.append(key)
        return cache[key] as Texture2D
    cache_misses+=1
    var im := Image.load_from_file(source_dir.path_join(key))
    if im==null or im.is_empty(): return null
    var tex := ImageTexture.create_from_image(im)
    if lru.size()>=CAPACITY: cache.erase(lru.pop_front())
    cache[key]=tex
    lru.append(key)
    peak_cache_count=maxi(peak_cache_count,cache.size())
    var resident:=0
    for item in cache.values():
        var t:Texture2D=item
        resident+=t.get_width()*t.get_height()*4
    peak_cache_rgba_bytes=maxi(peak_cache_rgba_bytes,resident)
    return tex
func paint(canvas: CanvasItem, action: String, foot: Vector2, age: float, cue: Dictionary, zoom: float, body_px: float = 300.0) -> bool:
    if clips.is_empty() or zoom<=0.0: return false
    var key:="idle"
    match action:
        "run","walk": key="walk"
        "attack": key="attack_q3" if clips.has("attack_q3") else "attack"
        "dash": key="dash"
        "cast": key="hair_spell" if clips.has("hair_spell") else "cast"
        "hit","die","idle": key="idle"
    var frames: Array=clips[key].frames
    var i:=mini(floori(maxf(age,0.0)*30.0),frames.size()-1)
    if key in ["idle","walk"]: i=posmod(i if action in ["hit","die"] else floori(maxf(age,0.0)*30.0),frames.size())
    if key in ["attack","attack_q3","cast","hair_spell"]:
        var duration:=float(cue.get("until",0.0))-float(cue.get("started",0.0))
        if duration>0.0 and is_finite(duration): i=clampi(floori(age/duration*frames.size()),0,frames.size()-1)
    var tint:=Color.WHITE
    if action=="hit":
        tint=Color.WHITE.lerp(Color("ffab92"),1.0-clampf(age/0.22,0.0,1.0))
    elif action=="die":
        i=0
        tint=Color(0.78,0.72,0.69,1.0-smoothstep(0.0,0.8,age))
    var row:Dictionary=frames[i]
    var tex:=cel(row)
    if tex==null: return false
    var anchor:=Vector2(float(row.anchor[0]),float(row.anchor[1]))
    var px:=body_px/(reference_height*zoom)
    var dest:=Rect2(foot-anchor*px,tex.get_size()*px)
    canvas.draw_texture_rect(tex,dest,false,tint)
    var screen_foot:=canvas.get_canvas_transform()*foot
    last_box=Rect2(screen_foot-anchor*px*zoom,tex.get_size()*px*zoom)
    last_offset=anchor.y*px+8.0
    last_key=key
    last_action=action
    last_tint=tint
    return true
