extends RefCounted
# Opt-in visual layer. Never mutate a battle or infer movement abilities.
const FRAMES := [78,90,72,66,38,40,42,72,72,45,41,76,192,204,232,105]
const ACTION := {"idle":0,"ready":1,"walk":2,"run":3,"attack":4,"slash":5,"counter":6,"spin":7,"slam":8,"dodge":9,"hit":10,"die":11,"meditate":12,"sword_flight":13,"ride":14,"cast":15}
static var pages := {}
static var drawn := {}
static func paint(canvas: CanvasItem, id: String, action: String, foot: Vector2, facing: Vector2, age: float, scale: float, visual: Dictionary) -> bool:
    if id != OS.get_environment("TMB_R16_ACTOR") or id.is_empty(): return false
    var path := OS.get_environment("TMB_R16_ATLAS")
    if path.is_empty() or not ACTION.has(action): return false
    var n := int(ACTION[action])
    if not pages.has(n):
        var im := Image.new()
        if im.load(path.path_join("%d.webp"%n)) != OK: return false
        im.fix_alpha_edges()
        im.generate_mipmaps()
        if pages.size() >= 3: pages.erase(pages.keys()[0])
        pages[n] = ImageTexture.create_from_image(im)
    var page: Texture2D = pages[n]
    var count := int(FRAMES[n])
    var cell := page.get_size()/Vector2(12,ceili(count/12.0))
    var i := int(age*30.0+0.001)
    var duration := float(visual.get("until",0.0))-float(visual.get("started",0.0))
    if n < 4: i %= count
    elif n in [4,5,6,7,8,9,10,15] and duration>0 and is_finite(duration):
        i = int(age*count/duration+0.001)
    i = clampi(i,0,count-1)
    var px := scale*0.52
    var dest := Rect2(foot-Vector2(cell.x*0.5,cell.y-32)*px,cell*px)
    if facing.x > 0: dest.size.x *= -1
    canvas.draw_texture_rect_region(page,dest,Rect2(Vector2(i%12,floori(i/12.0))*cell,cell))
    # Keep bars clear of saddle, airborne head and seated figure.
    var height := 73.0
    if n==13: height += 24.0*smoothstep(0.,22.,minf(i,count-1-i))
    if n==14: height += 39.0*smoothstep(0.,26.,minf(i,count-1-i))
    if n==12: height -= 24.0*smoothstep(0.,36.,minf(i,count-1-i))
    canvas.set_meta(&"r16_bar",height*scale)
    drawn[n] = i
    return true
