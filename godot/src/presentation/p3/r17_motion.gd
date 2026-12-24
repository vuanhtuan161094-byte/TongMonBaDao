extends RefCounted
const Source = preload("res://src/presentation/p3/r16_motion.gd")
const FRAMES = Source.FRAMES
const ACTION = Source.ACTION
const PX_PER_M := 67.0
static var cache := {}
static var drawn := {}
static var bars := {}
static func direction(facing: Vector2) -> int:
    return posmod(roundi(atan2(facing.x,facing.y)*4.0/PI),8)

static func load_page(path: String,count: int) -> Dictionary:
    if cache.has(path): return cache[path]
    if not FileAccess.file_exists(path): return {}
    var f := FileAccess.open(path,FileAccess.READ)
    if f == null: return {}
    var density := f.get_16()
    if density != 176 or f.get_16()!=count: return {}
    var offsets := []
    for i in count:
        var x := f.get_16()
        var y := f.get_16()
        var length := f.get_32()
        if length<12 or f.get_position()+length>f.get_length(): return {}
        offsets.append([Vector2(x-65536 if x>=32768 else x,y-65536 if y>=32768 else y),f.get_position(),length])
        f.seek(f.get_position()+length)
    if f.get_position()!=f.get_length(): return {}
    var page := {"file":f,"offsets":offsets,"density":density,"textures":{}}
    if cache.size()>=12: cache.erase(cache.keys()[0])
    cache[path]=page
    return page

static func paint(canvas: CanvasItem,id: String,action: String,foot: Vector2,facing: Vector2,age: float,scale: float,visual: Dictionary) -> bool:
    var path := OS.get_environment("TMB_R17_PACK")
    if path.is_empty() or id.is_empty() or not ACTION.has(action): return false
    if id!=OS.get_environment("TMB_R17_ACTOR") and not (canvas.has_meta(&"r17_review") and id.begins_with("r17_")): return false
    var n := int(ACTION[action])
    var k := direction(facing)
    var count := int(FRAMES[n])
    var page := load_page(path.path_join("%02d_%d.bin"%[n,k]),count)
    if page.is_empty(): return false
    var duration := float(visual.get("until",0.0))-float(visual.get("started",0.0))
    var i := floori(age*30.0+0.001)
    if n < 4: i%=count
    elif n in [4,5,6,7,8,9,10,15] and duration>0 and is_finite(duration):
        i=floori(age*count/duration+0.001)
    i=clampi(i,0,count-1)
    var entry: Array=page.offsets[i]
    var textures: Dictionary=page.textures
    if not textures.has(i):
        var f: FileAccess=page.file
        f.seek(entry[1])
        var image:=Image.new()
        if image.load_webp_from_buffer(f.get_buffer(entry[2]))!=OK: return false
        image.fix_alpha_edges()
        if textures.size()>=3: textures.erase(textures.keys()[0])
        textures[i]=ImageTexture.create_from_image(image)
    var tex: Texture2D=textures[i]
    var px := scale*PX_PER_M/float(page.density)
    var origin: Vector2=entry[0]
    canvas.draw_texture_rect(tex,Rect2(foot+origin*px,tex.get_size()*px),false)
    var target := 1.83
    var phase := minf(i,count-1-i)
    if n==13: target+=.70*smoothstep(0.,20.,phase)
    if n==14: target+=1.12*smoothstep(0.,24.,phase)
    if n==12: target-=.61*smoothstep(0.,36.,phase)
    bars[id]=PX_PER_M*scale*target
    drawn[id]=Vector3i(n,k,i)
    return true
