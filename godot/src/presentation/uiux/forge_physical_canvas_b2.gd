extends Control
## Exact B2 high-density source + the real order-bound source positions.
## No local fake NPC, scheduler, extra job or new character atlas.
const WORKER=preload("res://src/presentation/p3/at13_worker_visual.gd")
const MOTION=preload("res://src/presentation/uiux/forge_work_motion.gd")
var texture: Texture2D
var native_rect: Rect2
var source_rect: Rect2
var people: Array[Dictionary]=[]
var frame: int=0
var signature: String=""

func configure(physical: Dictionary,bindings: Dictionary,rows: Array[Dictionary]) -> void:
    if physical.is_empty():
        hide()
        people.clear()
        texture=null
        signature=""
        return
    var path: String=str(physical.get("path",""))
    if texture==null or texture.resource_path!=path:
        texture=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
        source_rect=Rect2()
        if texture!=null:
            source_rect=_visible_source_rect(texture)
    if texture==null:
        hide()
        return
    native_rect=physical["rect"]
    var next: Array[Dictionary]=[]
    for row: Dictionary in rows:
        var binding: Dictionary=bindings.get(str(row["worker_id"]),{})
        if bool(row["active"]) and bool(binding.get("forge_b2",false)) and str(binding.get("job_id",""))==str(row["job_id"]):
            next.append({"world":binding["world"],"study":str(row["activity"])=="study","job_id":row["job_id"],"activity":str(row["activity"]),"station":str(binding.get("station","")),"premium":binding.has("forge_contact_world"),"contact":binding.get("forge_contact_world",binding["world"])})
    next.sort_custom(func(a: Dictionary,b: Dictionary)->bool:return Vector2(a["world"]).y<Vector2(b["world"]).y)
    var key: String=JSON.stringify(next)
    show()
    if key!=signature:
        people=next
        signature=key
        queue_redraw()

func _ready() -> void:
    clip_contents=true
    resized.connect(queue_redraw)

# Trim only transparent padding on the already accepted source. The exact
# native world-to-pixel relation is used for every existing worker and contact.
# Cache the bounds on texture change; never scan the image in _draw().
func _visible_source_rect(tex: Texture2D) -> Rect2:
    var full:=Rect2(Vector2.ZERO,tex.get_size())
    var image: Image=tex.get_image()
    if image==null or image.is_empty():
        return full
    if image.is_compressed() and image.decompress()!=OK:
        return full
    var used: Rect2i=image.get_used_rect()
    if used.size.x<=0 or used.size.y<=0:
        return full
    var padding: int=maxi(8,roundi(float(maxi(used.size.x,used.size.y))*0.035))
    var bounded: Rect2i=used.grow(padding).intersection(Rect2i(Vector2i.ZERO,image.get_size()))
    return Rect2(Vector2(bounded.position),Vector2(bounded.size)) if bounded.has_area() else full

func set_frame(value: int) -> void:
    if value!=frame and visible:
        frame=value
        queue_redraw()

func _draw() -> void:
    if texture==null or native_rect.size.x<=0 or native_rect.size.y<=0:
        return
    var source: Rect2=source_rect if source_rect.has_area() else Rect2(Vector2.ZERO,texture.get_size())
    var units_per_pixel: Vector2=native_rect.size/texture.get_size()
    var framed_world:=Rect2(native_rect.position+source.position*units_per_pixel,source.size*units_per_pixel)
    var ratio: float=minf((size.x-24.0)/framed_world.size.x,(size.y-24.0)/framed_world.size.y)
    if ratio<=0.0:
        return
    var extent: Vector2=framed_world.size*ratio
    var origin: Vector2=(size-extent)*.5
    draw_texture_rect_region(texture,Rect2(origin,extent),source)
    for person: Dictionary in people:
        var foot: Vector2=origin+(Vector2(person["world"])-framed_world.position)*ratio
        var study: bool=bool(person["study"])
        var profile: String=str(person["activity"])
        var station: String=str(person["station"])
        var contact: Vector2=origin+(Vector2(person["contact"])-framed_world.position)*ratio
        var premium: bool=bool(person["premium"]) and MOTION.valid(profile,station,(contact-foot)/ratio)
        var atlas: Texture2D=WORKER.texture_for("05_luyen_khi","idle" if study or premium else "work")
        if atlas==null:
            continue
        var f: int=(frame+posmod(hash(str(person["job_id"])),8))%8
        var src:=Rect2(Vector2.ZERO,Vector2(256,256)) if study or premium else Rect2(Vector2(float(f%4)*256.,float(floori(float(f)/4.))*256.),Vector2(256,256))
        var sprite_size: float=64.*ratio
        var rect:=Rect2(foot-Vector2(.5,236./256.)*sprite_size,Vector2.ONE*sprite_size)
        draw_texture_rect_region(atlas,MOTION.body_rect(rect,profile,f,ratio) if premium else rect,src)
        if premium:
            MOTION.draw_activity(self,foot,contact,station,profile,f,ratio)
            if sprite_size>=36.0:
                MOTION.draw_badge(self,foot+Vector2(0,-57.0)*ratio,profile,ratio*.68)
