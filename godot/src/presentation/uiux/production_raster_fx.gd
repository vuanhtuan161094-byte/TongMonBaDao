extends RefCounted
## Existing admitted-job frames and painted raster layers only.
## No new emitter nodes, simulation clock, contact or production event.
const ROOT := "res://art/uiux/imperial_ui02/"
const QUALITY = preload("res://src/presentation/uiux/sect_quality_visual_v1.gd")
static var _textures: Dictionary = {}

static func enabled(canvas: CanvasItem, unit: float) -> bool:
    return unit>0.0 and is_instance_valid(canvas) and QUALITY.effects_enabled and not QUALITY.reduced_motion and canvas.get_global_transform().x.length()*unit>=0.30

static func _texture(id: String) -> Texture2D:
    if _textures.has(id):
        return _textures[id] as Texture2D
    var path: String=ROOT+id+".png"
    if not ResourceLoader.exists(path,"Texture2D"):
        return null
    var tex: Texture2D=load(path) as Texture2D
    if tex!=null:
        _textures[id]=tex
    return tex

static func _paint(canvas: CanvasItem,id: String,at: Vector2,extent: Vector2,tint: Color,alpha: float) -> void:
    if alpha<=0.0 or extent.x<=0.0 or extent.y<=0.0:
        return
    var tex: Texture2D=_texture(id)
    if tex==null:
        return
    var dimensions: Vector2=tex.get_size()
    var fit: float=minf(extent.x/maxf(1.0,dimensions.x),extent.y/maxf(1.0,dimensions.y))
    var size: Vector2=dimensions*fit
    canvas.draw_texture_rect(tex,Rect2(at-size*0.5,size),false,Color(tint.r,tint.g,tint.b,clampf(alpha,0.0,1.0)))

static func _sparks(canvas: CanvasItem,at: Vector2,unit: float,tint: Color,age: float,count: int) -> void:
    for i in range(clampi(count,0,3)):
        var side: float=float(i-1)
        var offset: Vector2=Vector2(side*(2.5+7.0*age),-3.0-(4.0+float(i%2)*2.5)*age)*unit
        var width: float=(3.8-float(i%2)*0.6)*(1.0-age*0.42)*unit
        _paint(canvas,"layers/gold_spark",at+offset,Vector2.ONE*width,tint,0.80*(1.0-age*0.70))

static func mine(canvas: CanvasItem,contact: Vector2,extent: float,frame: int,tint: Color) -> void:
    var unit: float=extent/64.0
    if not enabled(canvas,unit) or not contact.is_finite() or frame not in [5,6]:
        return
    var age: float=0.0 if frame==5 else 0.65
    _paint(canvas,"layers/alchemy_smoke",contact+Vector2(0,-3.0-4.0*age)*unit,Vector2(14.0+12.0*age,11.0+8.0*age)*unit,tint,0.24 if frame==5 else 0.17)
    if frame==5:
        _paint(canvas,"layers/gold_spark",contact,Vector2(10,10)*unit,tint.lerp(Color.WHITE,0.52),0.95)
    _sparks(canvas,contact,unit,tint.lerp(Color.WHITE,0.30),age,3)

static func forge(canvas: CanvasItem,contact: Vector2,station: String,profile: String,frame: int,unit: float) -> void:
    if not enabled(canvas,unit) or not contact.is_finite() or profile=="study":
        return
    var f: int=posmod(frame,8)
    var pulse: float=0.5+0.5*sin(float(f)*TAU/8.0)
    match station:
        "F01":
            _paint(canvas,"vfx/gold_wisp",contact+Vector2(0,-4)*unit,Vector2(19,16)*unit,Color("ffb65e"),0.36+0.16*pulse)
            _paint(canvas,"layers/alchemy_smoke",contact+Vector2(1,-11-3*pulse)*unit,Vector2(15,20)*unit,Color("d6ab83"),0.20+0.10*pulse)
            if f in [4,5]:
                _sparks(canvas,contact,unit,Color("ffcf8b"),0.35 if f==5 else 0.0,2)
        "F03":
            _paint(canvas,"vfx/jade_flow",contact+Vector2(0,-5)*unit,Vector2(14,18)*unit,Color("a1e5e0"),0.30+0.12*pulse)
            _paint(canvas,"layers/alchemy_smoke",contact+Vector2(0,-12-2*pulse)*unit,Vector2(15,18)*unit,Color("c7e8e2"),0.19)
        "F02","F05":
            if f not in [4,5,6]:
                return
            var age: float=float(f-4)*0.43
            if f==4:
                _paint(canvas,"layers/gold_spark",contact,Vector2(11,11)*unit,Color("ffe2aa"),0.94)
            _sparks(canvas,contact,unit,Color("ffbc73"),age,3)
    # F04 and study intentionally quiet.

static func field(canvas: CanvasItem,foot: Vector2,profile: String,frame: int,left: bool,authored_body: bool,unit: float) -> void:
    if not enabled(canvas,unit) or not foot.is_finite() or profile.is_empty():
        return
    var f: int=clampi(frame,0,3) if authored_body else floori(float(clampi(frame,0,7))/2.0)
    var side: float=-1.0 if left else 1.0
    var base: Vector2=foot+Vector2(side*9,-5)*unit
    # Crop-facing cue at the registered actor's feet, not a fabricated tool socket.
    if profile in ["qi_branch","rejuvenate","nursery"]:
        if f in [1,2]:
            _paint(canvas,"vfx/jade_flow",base+Vector2(0,-3)*unit,Vector2(15,19)*unit,Color("a2efc8"),0.33 if f==1 else 0.19)
            _paint(canvas,"layers/gold_spark",base+Vector2(side*3,-7)*unit,Vector2(4,4)*unit,Color("d3f9be"),0.52 if f==1 else 0.28)
    elif profile in ["sow","soil","harvest_root"]:
        if f in [1,2]:
            _paint(canvas,"layers/alchemy_smoke",base+Vector2(side*float(f),0)*unit,Vector2(13+float(f)*3,7)*unit,Color("a58b67"),0.20 if f==1 else 0.13)
    elif profile in ["harvest_leaf","harvest_grain","harvest_fruit"] and f==2:
        _paint(canvas,"layers/gold_spark",base,Vector2(5,5)*unit,Color("c1dc8c"),0.53)
    # Survey/idle quiet. Never an inventory credit here.
