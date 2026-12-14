extends RefCounted
## Physical mining presentation only. Preserve original work atlas, actor
## pivot, station roots and paid job clock. No harvest/deposit event here.
## Contact centroids extracted from actual visible triangles in the exact
## CI447 R6.1 GLB, retained unchanged by CI450 ramp integration.
const SOURCE_GLB_SHA := "3765f00ac79fff6ff27a26ff7465755f3bbd606f34d35b769910a6850bb1005a"
const CELL := 256.0
const PIVOT := Vector2(128,236)
const STRIKE := 5
const CONTACTS := {
    "mine_station_01":{"xyz":[149.496017,124.753876,1.187756],"ore":"thanh_thiet","mesh":"KK_mine_station_01_host_7b4df0","triangle":26},
    "mine_station_02":{"xyz":[158.926256,124.980802,1.658524],"ore":"ore_r01_c2","mesh":"KK_mine_station_02_vein_1_1ce84a","triangle":7},
    "mine_station_03":{"xyz":[149.483734,122.399862,1.222199],"ore":"ore_r01_c2","mesh":"KK_mine_station_03_host_abadba","triangle":26},
    "mine_station_04":{"xyz":[159.04073,122.757451,1.971406],"ore":"huyen_thiet","mesh":"KK_mine_station_04_vein_0_ffd4d8","triangle":4},
    "mine_station_05":{"xyz":[149.478038,120.041504,1.256641],"ore":"huyen_thiet","mesh":"KK_mine_station_05_host_5ebc6c","triangle":26},
    "mine_station_06":{"xyz":[158.995182,120.311634,1.748347],"ore":"ore_r02_c2","mesh":"KK_mine_station_06_vein_1_19c592","triangle":11},
    "mine_station_07":{"xyz":[149.519307,117.698112,1.187756],"ore":"ore_r02_c2","mesh":"KK_mine_station_07_host_eb8975","triangle":26},
    "mine_station_08":{"xyz":[158.989593,117.82213,2.152197],"ore":"than_mach_tinh","mesh":"KK_mine_station_08_vein_1_99419e","triangle":7},
    "mine_station_09":{"xyz":[149.484873,115.349167,1.222199],"ore":"than_mach_tinh","mesh":"KK_mine_station_09_host_da5d10","triangle":26},
    "mine_station_10":{"xyz":[158.964346,115.398715,2.122463],"ore":"thanh_thiet","mesh":"KK_mine_station_10_vein_1_81c705","triangle":7}
}
# Manual alpha masks in the original 256-square cel coordinates. Remove the
# baked ore floor prop and low-position pick portion outside the hand grip.
# The wind-up cels (2/3) keep the original overhead pick. No body rescale.
const CUTS := [
    [Vector2(159,183),Vector2(177,178),Vector2(178,144),Vector2(215,142),Vector2(215,168),Vector2(256,168),Vector2(256,256),Vector2(154,256),Vector2(154,227),Vector2(161,217),Vector2(162,208),Vector2(157,204)],
    [Vector2(159,165),Vector2(177,155),Vector2(177,125),Vector2(185,92),Vector2(256,92),Vector2(256,256),Vector2(155,256),Vector2(155,230),Vector2(166,217),Vector2(164,204),Vector2(158,190)],
    [Vector2(180,183),Vector2(211,169),Vector2(256,169),Vector2(256,256),Vector2(153,256),Vector2(153,228),Vector2(164,216),Vector2(173,202)],
    [Vector2(180,183),Vector2(211,169),Vector2(256,169),Vector2(256,256),Vector2(153,256),Vector2(153,228),Vector2(164,216),Vector2(173,202)],
    [Vector2(158,174),Vector2(177,169),Vector2(177,142),Vector2(220,142),Vector2(220,169),Vector2(256,169),Vector2(256,256),Vector2(154,256),Vector2(154,225),Vector2(163,214),Vector2(157,202)],
    [Vector2(151,179),Vector2(168,163),Vector2(169,145),Vector2(181,134),Vector2(256,134),Vector2(256,256),Vector2(142,256),Vector2(142,229),Vector2(157,214),Vector2(151,202)],
    [Vector2(151,179),Vector2(167,163),Vector2(169,135),Vector2(190,125),Vector2(256,125),Vector2(256,256),Vector2(142,256),Vector2(142,229),Vector2(157,214),Vector2(151,202)],
    [Vector2(190,193),Vector2(215,177),Vector2(256,177),Vector2(256,256),Vector2(155,256),Vector2(155,225),Vector2(174,214)]
]
const GRIPS := [Vector2(142,195),Vector2(150,169),Vector2(0,0),Vector2(0,0),Vector2(141,180),Vector2(140,187),Vector2(141,187),Vector2(0,0)]
const REBUILT := [0,1,4,5,6]
const HEAD_SIZE := Vector2i(112,132)
const HEAD_SOCKET := Vector2(52,58)
const HEAD_TIP := Vector2(15,121)
const HEAD_OUTLINE := [Vector2(7,132),Vector2(7,88),Vector2(20,48),Vector2(46,28),Vector2(80,10),Vector2(112,8),Vector2(112,32),Vector2(84,48),Vector2(67,56),Vector2(64,72),Vector2(49,71),Vector2(34,99),Vector2(17,132)]
const ORE_TINTS := {"thanh_thiet":Color("adc9d5"),"ore_r01_c2":Color("d68d48"),"huyen_thiet":Color("b296df"),"ore_r02_c2":Color("e0d1aa"),"than_mach_tinh":Color("83e8bd")}
static var _body: Texture2D
static var _head: Texture2D
static var _removed := 0

static func _prepare(base: Texture2D) -> bool:
    if _body!=null and _head!=null:
        return true
    if base==null:
        return false
    var source:=base.get_image()
    if source==null or source.get_size()!=Vector2i(1024,512):
        return false
    if source.is_compressed() and source.decompress()!=OK:
        return false
    source.convert(Image.FORMAT_RGBA8)
    var body:=source.duplicate() as Image
    var removed:=0
    for frame in range(8):
        var origin:=Vector2i((frame%4)*256,floori(float(frame)/4.0)*256)
        var cut:=PackedVector2Array(CUTS[frame])
        for y in range(90,256):
            for x in range(142,256):
                if not Geometry2D.is_point_in_polygon(Vector2(x+0.5,y+0.5),cut):
                    continue
                var pixel:=origin+Vector2i(x,y)
                if body.get_pixelv(pixel).a>0.01:
                    body.set_pixelv(pixel,Color.TRANSPARENT)
                    removed+=1
    # Reuse the painted head of the exact existing raised pick (cel 2),
    # isolate it from hair/shaft. Transparent outside the authored outline.
    var head:=source.get_region(Rect2i(Vector2i(512,0),HEAD_SIZE))
    var outline:=PackedVector2Array(HEAD_OUTLINE)
    for y in range(HEAD_SIZE.y):
        for x in range(HEAD_SIZE.x):
            if not Geometry2D.is_point_in_polygon(Vector2(x+0.5,y+0.5),outline):
                head.set_pixel(x,y,Color.TRANSPARENT)
    if removed<1000 or head.get_used_rect().size.x<30:
        return false
    _removed=removed
    _body=ImageTexture.create_from_image(body)
    _head=ImageTexture.create_from_image(head)
    return _body!=null and _head!=null

static func body_texture(base: Texture2D) -> Texture2D:
    return _body if _prepare(base) else null

static func evidence() -> Dictionary:
    return {"source_glb":SOURCE_GLB_SHA,"contact_count":CONTACTS.size(),"masked_pixels":_removed,"body_ready":_body!=null,"head_ready":_head!=null,"strike_frame":STRIKE}

static func tool_pose(frame: int,foot: Vector2,extent: float,contact: Vector2,left: bool) -> Dictionary:
    if frame not in REBUILT:
        return {}
    var scale:=extent/CELL
    var side: float=-1.0 if left else 1.0
    var socket_px: Vector2=GRIPS[frame]
    var grip:=foot+Vector2((socket_px.x-PIVOT.x)*side,socket_px.y-PIVOT.y)*scale
    var target:=contact
    var reach:=contact-grip
    match frame:
        0: target=grip+reach*0.65+Vector2(0,-extent*0.035)
        1: target=grip+Vector2(side*extent*0.36,-extent*0.48)
        4: target=contact-reach.normalized()*extent*0.07+Vector2(0,-extent*0.085)
        5: target=contact
        6: target=grip+reach*0.80+Vector2(0,-extent*0.095)
    var aim:=(target-grip).normalized()
    if aim.length_squared()<0.01:
        aim=Vector2(side,0)
    # Orient the original blade around its measured socket and tip, then
    # solve the handle end. At strike the chosen blade tip is exactly target.
    var original:=(HEAD_TIP-HEAD_SOCKET).normalized()
    var blade_dir:=aim.rotated(-side*0.85)
    var angle:=blade_dir.angle()-original.angle()
    var head_scale:=scale*0.86
    var head_socket:=target-(HEAD_TIP-HEAD_SOCKET).rotated(angle)*head_scale
    var shaft_dir:=(head_socket-grip).normalized()
    if shaft_dir.length_squared()<0.01:
        shaft_dir=aim
    return {"grip":grip,"tip":target,"head_socket":head_socket,"angle":angle,"head_scale":head_scale,"tail":grip-shaft_dir*extent*0.095}

static func draw_tool(canvas: CanvasItem,base: Texture2D,frame: int,foot: Vector2,extent: float,contact: Vector2,left: bool,ore: String) -> void:
    if frame not in REBUILT or not _prepare(base):
        return
    var pose:=tool_pose(frame,foot,extent,contact,left)
    var grip: Vector2=pose["grip"]
    var tip: Vector2=pose["tip"]
    var socket: Vector2=pose["head_socket"]
    var tail: Vector2=pose["tail"]
    var scale:=extent/CELL
    # Small lacquered handle with layered light and dark strokes; head is
    # the actual source sprite. Both views share the identical draw routine.
    canvas.draw_line(tail,socket,Color("251d24"),maxf(0.6,15.0*scale),true)
    canvas.draw_line(tail,socket,Color("a3754f"),maxf(0.5,10.0*scale),true)
    canvas.draw_line(tail+Vector2(0,-scale),socket+Vector2(0,-scale),Color("d9b67f"),maxf(0.35,3.0*scale),true)
    canvas.draw_circle(grip,maxf(0.5,5.0*scale),Color("c4a17c"),true,-1.0,true)
    var points:=PackedVector2Array()
    for p: Vector2 in [Vector2.ZERO,Vector2(HEAD_SIZE.x,0),Vector2(HEAD_SIZE),Vector2(0,HEAD_SIZE.y)]:
        points.append(socket+(p-HEAD_SOCKET).rotated(float(pose["angle"]))*float(pose["head_scale"]))
    canvas.draw_polygon(points,PackedColorArray([Color.WHITE]),PackedVector2Array([Vector2.ZERO,Vector2(1,0),Vector2.ONE,Vector2(0,1)]),_head)
    if frame==STRIKE or frame==6:
        # Local, short-lived mineral flecks at the fixed physical contact.
        # Not an extraction, reward, cargo, damage or simulation event.
        var tint: Color=ORE_TINTS.get(ore,Color("c4b8a2"))
        var strength: float=1.0 if frame==STRIKE else 0.55
        var radius:=extent*0.09
        for i in range(5):
            var angle:=float(i)*1.29+0.28
            var d:=Vector2.from_angle(angle)
            var at:=contact+d*radius*(0.32 if frame==STRIKE else 0.82)
            var tangent:=d.orthogonal()
            canvas.draw_colored_polygon(PackedVector2Array([at+d*radius*0.40,at+tangent*radius*0.13,at-tangent*radius*0.13]),Color(tint.r,tint.g,tint.b,strength))
        if frame==STRIKE:
            canvas.draw_circle(contact,maxf(0.5,extent*0.028),Color(1.0,0.93,0.76,0.85),true,-1.0,true)
