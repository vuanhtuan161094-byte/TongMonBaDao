extends RefCounted
## Forge presentation only: existing painted character and physical station.
## Do not invent limbs, tools, books, or a second anvil over the source art.
const PROFILES: Array[String]=["material","craft","study","enhance"]
const STATIONS: Array[String]=["F01","F02","F03","F04","F05"]
const MAX_FRAME:=8
const JOB_ICON: Texture2D=preload("res://art/map01/at13/05_luyen_khi/job_icon.png")

static func valid(profile: String,station: String,delta: Vector2) -> bool:
    return profile in PROFILES and station in STATIONS and delta.is_finite() and delta.length()>=1.0 and delta.length()<=100.0

static func body_rect(rect: Rect2,profile: String,frame: int,unit: float) -> Rect2:
    # Quiet breathing; preserve the painted proportions and registered foot.
    var p: float=(1.0+sin(float(frame)*TAU/8.0))*.5
    var r: Rect2=rect
    var amplitude: float=.45 if profile=="study" else .7
    r.size.y-=unit*amplitude*p
    r.position.y=rect.position.y+(rect.size.y-r.size.y)*236.0/256.0
    return r

static func draw_activity(c: CanvasItem,foot: Vector2,contact: Vector2,station: String,profile: String,frame: int,unit: float=1.0) -> void:
    if unit<=0.0 or not valid(profile,station,(contact-foot)/unit):
        return
    # Small cues on existing furniture, not simulated hand/tool contact.
    var f: int=posmod(frame,MAX_FRAME)
    var phase: float=float(f)*TAU/8.0
    if station=="F01":
        c.draw_circle(contact,4.5*unit,Color(1.0,.55,.15,.09+.035*sin(phase)))
    elif station=="F03":
        c.draw_circle(contact,3.0*unit,Color(.42,.82,.75,.09+.035*sin(phase)))
    elif station in ["F02","F05"] and f in [4,5]:
        var age: float=float(f-4)
        for i in range(2):
            var offset: Vector2=Vector2(-1.5 if i==0 else 1.5,-1.0-age*2.5)*unit
            c.draw_circle(contact+offset,maxf(.5,unit*.8),Color(1.0,.72,.33,.55-age*.25))
    # F04 uses the real blueprint desk without an artificial book or quill.

static func draw_badge(c: CanvasItem,at: Vector2,_profile: String,unit: float=1.0) -> void:
    # Reuse the original raster profession icon, not another drawn glyph.
    var extent: Vector2=Vector2.ONE*19.0*unit
    c.draw_texture_rect(JOB_ICON,Rect2(at-extent*.5,extent),false)
