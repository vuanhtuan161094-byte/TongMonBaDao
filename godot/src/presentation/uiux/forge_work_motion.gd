extends RefCounted
## FA02–06: one bounded occupational motion renderer shared by MAP01 and
## the actual room. Only admitted job/station/contact inputs, no item IDs.
const PROFILES: Array[String]=["material","craft","study","enhance"]
const STATIONS: Array[String]=["F01","F02","F03","F04","F05"]
const DARK:=Color("172a29")
const GOLD:=Color("e2bd76")
const STEEL:=Color("a3bfc2")
const EMBER:=Color("ffb34c")
const MAX_FRAME:=8

static func valid(profile: String,station: String,delta: Vector2) -> bool:
    return profile in PROFILES and station in STATIONS and delta.is_finite() and delta.length()>=1.0 and delta.length()<=100.0

static func body_rect(rect: Rect2,profile: String,frame: int,unit: float) -> Rect2:
    # Foot pivot stays fixed; small upper silhouette lean only (not a new rig).
    var p: float=sin(float(frame)*TAU/8.0)
    var r: Rect2=rect
    r.size.y-=unit*(1.5+1.5*p) if profile=="study" else unit*(1.2+1.2*p)
    # The pivot is 236/256 of the atlas, not the bottom transparent padding.
    r.position.y=rect.position.y+(rect.size.y-r.size.y)*236.0/256.0
    return r

static func _line(c: CanvasItem,a: Vector2,b: Vector2,color: Color,width: float) -> void:
    c.draw_line(a,b,color,maxf(width,.5),true)

static func _spark(c: CanvasItem,at: Vector2,frame: int,unit: float,count: int) -> void:
    if frame not in [4,5,6]:
        return
    var life: float=float(frame-3)/3.0
    for i in range(count):
        var angle: float=-PI*.92+float(i)*PI*.84/float(maxi(1,count-1))
        var d: Vector2=Vector2.from_angle(angle)
        var p: Vector2=at+d*(4.0+life*15.0)*unit+Vector2(0,3.0*life*life)*unit
        _line(c,p,p-d*(3.5*unit),Color(1.0,.67,.19,1.0-life*.65),unit*1.15)
    c.draw_circle(at,2.5*unit,Color(1.0,.86,.42,1.0-life*.75))

# A small painted sleeve and hand connect the tool to the existing actor.
# The occupation atlas remains shared; no per-item rig or attachment nodes.
static func _arm(c: CanvasItem,foot: Vector2,hand: Vector2,facing: float,unit: float) -> void:
    var shoulder: Vector2=foot+Vector2(facing*4.0,-29.0)*unit
    var elbow: Vector2=shoulder.lerp(hand,.48)+Vector2(facing*1.8,2.5)*unit
    _line(c,shoulder,elbow,Color("30262b"),5.5*unit)
    _line(c,elbow,hand,Color("30262b"),4.2*unit)
    _line(c,shoulder,elbow,Color("80615a"),2.7*unit)
    _line(c,elbow,hand,Color("947167"),1.9*unit)
    c.draw_circle(hand,1.8*unit,Color("ecc9a2"))

static func _tool(c: CanvasItem,hand: Vector2,tip: Vector2,unit: float,small: bool) -> void:
    var direction: Vector2=(tip-hand).normalized()
    if direction.length_squared()<.1:
        return
    var normal: Vector2=direction.orthogonal()
    _line(c,hand,tip,DARK,3.0*unit)
    _line(c,hand,tip,Color("956b3e"),1.65*unit)
    var span: float=(3.3 if small else 5.0)*unit
    var half_depth: float=2.2*unit
    var shape:=PackedVector2Array([tip-direction*half_depth-normal*span,tip+direction*half_depth-normal*span,tip+direction*half_depth+normal*span,tip-direction*half_depth+normal*span])
    c.draw_colored_polygon(shape,Color("56686b"))
    _line(c,shape[0],shape[1],STEEL,unit)
    _line(c,shape[1],shape[2],Color("d3dcd4"),unit)

static func draw_activity(c: CanvasItem,foot: Vector2,contact: Vector2,station: String,profile: String,frame: int,unit: float=1.0) -> void:
    if unit<=0.0 or not valid(profile,station,(contact-foot)/unit):
        return
    var f: int=posmod(frame,MAX_FRAME)
    var phase: float=float(f)*TAU/8.0
    var facing: float=1.0 if contact.x>=foot.x else -1.0
    var lift: float=2.4*sin(phase)
    var hand: Vector2=foot+Vector2(facing*(10.5+1.5*cos(phase)),-21.5-lift)*unit
    if profile=="material":
        # Transparent layered hearth, coal flicker, and tongs; never emit
        # new item art. Smoke/embers bounded to 3 + 4 primitives.
        c.draw_circle(contact,13.0*unit,Color(1.,.28,.045,.10))
        c.draw_circle(contact,8.0*unit,Color(1.,.41,.065,.16))
        for i in range(3):
            var h: float=(13.0+4.0*sin(phase+float(i)*1.7))*unit
            var p: Vector2=contact+Vector2(float(i-1)*5.0,1.0)*unit
            c.draw_colored_polygon(PackedVector2Array([p+Vector2(-4,2)*unit,p+Vector2(-3,-4)*unit,p+Vector2(sin(phase+float(i))*3.0*unit,-h),p+Vector2(3,-3)*unit,p+Vector2(4,2)*unit]),Color(1.0,.32+.12*float(i),.065,.70))
            c.draw_colored_polygon(PackedVector2Array([p+Vector2(-2,1)*unit,p+Vector2(0,-h*.55/unit)*unit,p+Vector2(2,1)*unit]),Color(1.,.79,.30,.85))
            var rise: float=fmod(float(f)+float(i)*2.7,8.0)/8.0
            c.draw_circle(p+Vector2(sin(rise*PI+float(i))*4.0,-12.0-rise*19.0)*unit,(2.0+rise*3.0)*unit,Color(.48,.45,.38,.16*(1.0-rise)))
        var tip: Vector2=contact+Vector2(0,-2.5+sin(phase)*1.5)*unit
        var grip: Vector2=hand
        var jaw: Vector2=(tip-grip).normalized().orthogonal()*1.7*unit
        _line(c,grip,tip+jaw,Color("473b34"),2.2*unit)
        _line(c,grip,tip-jaw,Color("9b8b72"),1.4*unit)
        _arm(c,foot,grip,facing,unit)
        _spark(c,contact,f,unit,4)
    elif profile=="study":
        # Page edge and quill, not hammering or a fictional item output.
        var page: Vector2=contact+Vector2(0,-1)*unit
        var turn: float=1.0+2.0*maxf(0.0,sin(phase))
        c.draw_colored_polygon(PackedVector2Array([page+Vector2(-7,-2)*unit,page+Vector2(0,-5-turn)*unit,page+Vector2(7,-2)*unit,page+Vector2(0,2)*unit]),Color("f4dfaa"))
        _line(c,page+Vector2(0,-4)*unit,page+Vector2(0,2)*unit,Color("846849"),unit*.7)
        # Hold a small reading folio beside the actual hand; no absurd
        # pen stretching across the entire gap to the blueprint desk.
        var folio: Vector2=hand+Vector2(facing*3.0,1.0)*unit
        c.draw_colored_polygon(PackedVector2Array([folio+Vector2(-5,-4)*unit,folio+Vector2(0,-1)*unit,folio+Vector2(5,-4)*unit,folio+Vector2(5,3)*unit,folio+Vector2(0,5)*unit,folio+Vector2(-5,3)*unit]),Color("cbb58a"))
        _line(c,folio+Vector2(0,-1)*unit,folio+Vector2(0,5)*unit,Color("816044"),.7*unit)
        _arm(c,foot,hand,facing,unit)
        var quill: Vector2=page+Vector2(sin(phase)*3.0,-1.0)*unit
        _line(c,quill,quill+Vector2(3,-6)*unit,Color("90704e"),unit)
    elif station=="F03":
        var stroke: Vector2=contact+Vector2(sin(phase)*5.5,cos(phase)*1.5)*unit
        _line(c,hand,stroke,Color("77563b"),2.0*unit)
        _line(c,stroke+Vector2(-4,0)*unit,stroke+Vector2(4,-1)*unit,STEEL,2.4*unit)
        _arm(c,foot,hand,facing,unit)
        if f in [3,4,5]:
            _line(c,contact+Vector2(-6,-2)*unit,contact+Vector2(6,1)*unit,Color(.77,.90,.88,.75),unit)
            _spark(c,contact,f,unit,3)
    else:
        # F02 broad hammer / F05 compact toolmaker hammer. The impact is
        # the registered anvil top. Nothing is spawned or settled here.
        var rise: float=0.0 if f==4 else sin(float(posmod(f+4,8))*PI/8.0)
        # Rotate the same handle length around the hand; contact is exact
        # at frame 4. The previous extension looked like a floating tool.
        var tip: Vector2=hand+(contact-hand).rotated(-facing*rise*.72)
        _tool(c,hand,tip,unit,station=="F05")
        _arm(c,foot,hand,facing,unit)
        _spark(c,contact,f,unit,6 if station=="F02" else 4)

static func draw_badge(c: CanvasItem,at: Vector2,profile: String,unit: float=1.0) -> void:
    # Exactly four reusable job glyphs. Never draw template/product names.
    c.draw_circle(at,10.5*unit,DARK)
    c.draw_arc(at,10.5*unit,0.,TAU,24,GOLD,maxf(.8,unit),true)
    if profile=="material":
        c.draw_colored_polygon(PackedVector2Array([at+Vector2(-5,3)*unit,at+Vector2(-4,-1)*unit,at+Vector2(1,-7)*unit,at+Vector2(5,0)*unit,at+Vector2(4,5)*unit,at+Vector2(-3,5)*unit]),EMBER)
        c.draw_circle(at+Vector2(0,2)*unit,2.4*unit,Color("ffe6a0"))
    elif profile=="study":
        c.draw_colored_polygon(PackedVector2Array([at+Vector2(-6,-5)*unit,at+Vector2(0,-2)*unit,at+Vector2(6,-5)*unit,at+Vector2(6,4)*unit,at+Vector2(0,6)*unit,at+Vector2(-6,4)*unit]),Color("f4dfaa"))
        _line(c,at+Vector2(0,-2)*unit,at+Vector2(0,6)*unit,Color("8b6c40"),unit)
    elif profile=="enhance":
        c.draw_colored_polygon(PackedVector2Array([at+Vector2(0,-7)*unit,at+Vector2(5,0)*unit,at+Vector2(0,7)*unit,at+Vector2(-5,0)*unit]),Color("87d4cb"))
        _line(c,at+Vector2(-5,0)*unit,at+Vector2(5,0)*unit,GOLD,unit)
    else:
        _line(c,at+Vector2(-4,6)*unit,at+Vector2(2,-4)*unit,Color("d2a66b"),2.4*unit)
        _line(c,at+Vector2(-4,-6)*unit,at+Vector2(6,0)*unit,STEEL,3.3*unit)
