extends Control
## Exact B2 high-density source + the real order-bound source positions.
## No local fake NPC, scheduler, extra job or new character atlas.
const WORKER=preload("res://src/presentation/p3/at13_worker_visual.gd")
const MOTION=preload("res://src/presentation/uiux/forge_work_motion.gd")
var texture: Texture2D
var native_rect: Rect2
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

func set_frame(value: int) -> void:
    if value!=frame and visible:
        frame=value
        queue_redraw()

func _draw() -> void:
    if texture==null or native_rect.size.x<=0 or native_rect.size.y<=0:
        return
    var ratio: float=minf(size.x/native_rect.size.x,size.y/native_rect.size.y)
    var extent: Vector2=native_rect.size*ratio
    var origin: Vector2=(size-extent)*.5
    draw_texture_rect(texture,Rect2(origin,extent),false)
    for person: Dictionary in people:
        var foot: Vector2=origin+(Vector2(person["world"])-native_rect.position)*ratio
        var study: bool=bool(person["study"])
        var profile: String=str(person["activity"])
        var station: String=str(person["station"])
        var contact: Vector2=origin+(Vector2(person["contact"])-native_rect.position)*ratio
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
