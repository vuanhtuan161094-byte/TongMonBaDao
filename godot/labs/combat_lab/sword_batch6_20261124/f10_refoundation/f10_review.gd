extends Node2D
## F10 source-first REFOUNDATION. Presentation fixture only.
## No legacy VFX atlas, combat simulation, hit numbers, loot, Save or production IDs.
const ROOT := "res://labs/combat_lab/sword_batch6_20261124/f10_refoundation/"
const AS48 := "res://assets/p3/baked_candidates/aschar48/"
const BODY_FOOT := Vector2(128,240)
const BODY_SCALE := .64
const ORIGIN := Vector2(230,470)
const PX := 76.0
const Y_RATIO := 0.76
const MAX_BLADES := 36
const BLADE_LENGTH := 112.0
const BLADE_TEX_WIDTH := 384.0
const GIANT_TEX_WIDTH := 600.0
const GIANT_SCALE := .67
const JADE := Color("89e2cc")
const IVORY := Color("fff5cc")
const GOLD := Color("d9b36d")
const CAMERA_BASE := Vector2(640,360)
var case_name := "S"
var tier := 2
var groups := 12
var mode := "circle"
var bright := false
var speed := 0.45
var prep := .55
var command := .75
var closure := 1.15
var move_speed := 20.0
var stage_r := 3.0
var area_r := 4.0
var core_r := 1.25
var aim := Vector2(755,460)
var final_center := Vector2(755,460)
var elapsed := 0.0
var phase := ""
var actor: Node2D
var body: Sprite2D
var body_atlas: AtlasTexture
var hand_atlas: AtlasTexture
var hand_cover: Sprite2D
var equipped: Sprite2D
var giant: Sprite2D
var rows: Dictionary = {}
var last_pose := ""
var pose_count: Dictionary = {}
var actor_pose := ""
var recovery := .70
var busy_case := false
var socket_offset := Vector2.ZERO
var command_gesture := false
var occupied := false
var cue_anchor := Vector2.ZERO
var last_command_seen := false
var release_seen := false
var idle_seen := false
var grip := Vector2.ZERO
var tip := Vector2.ZERO
var blades: Array[Sprite2D] = []
var mobs: Array[AnimatedSprite2D] = []
var waypoints: Array[Vector2] = []
var arrivals: Array[float] = []
var inbound: Array[float] = []
var sword_texture: Texture2D
var glow_texture: Texture2D
var impact_texture: Texture2D
var giant_texture: Texture2D
var body_material: ShaderMaterial
var glow_material: ShaderMaterial
var alpha_probe := false
var impact_fore: Sprite2D
var hud: Node2D
var clean_view := false
var ready_ok := false
var reported: Dictionary = {}
var active_count := 0
var stage_count := 0
var max_active := 0
var phase_time := 0.0

func _ready() -> void:
    case_name=OS.get_environment("TMB_F10_CASE")
    if case_name.is_empty():
        case_name="S"
    if case_name=="ALPHA_PROBE":
        setup_alpha_probe()
        return
    match case_name:
        "N": tier=0
        "T": tier=1
        "S": tier=2
        "S_LIGHT": tier=2; bright=true
        "ELLIPSE": tier=2; mode="ellipse"
        "GIANT": tier=2; mode="giant"; bright=true
        "S_REAL": tier=2; speed=1.0
        "S_BUSY": tier=2; busy_case=true
        "S_CLEAN": tier=2; speed=1.0; clean_view=true
        "S_CLEAN_LIGHT": tier=2; speed=1.0; clean_view=true; bright=true
        _: push_error("F10_INVALID_CASE"); get_tree().quit(1); return
    groups=[3,6,12][tier]
    prep=[.35,.45,.55][tier]
    recovery=[.40,.55,.70][tier]
    command=[.50,.75,.75][tier]
    closure=[.70,1.05,1.15][tier]
    move_speed=[16.0,18.0,20.0][tier]
    stage_r=[1.0,2.0,3.0][tier]
    area_r=[2.5,3.2,4.0][tier]
    core_r=[.75,1.0,1.25][tier]
    aim=ORIGIN+Vector2([4.0,5.6,6.4][tier]*PX,-25)
    final_center=aim+Vector2(0 if tier==0 else 32,-16 if tier>0 else 0)
    sword_texture=load(ROOT+"spirit_energy_mask.svg") as Texture2D
    glow_texture=load(ROOT+"qi_glow.svg") as Texture2D
    impact_texture=load(ROOT+"ethereal_impact.svg") as Texture2D
    giant_texture=load(ROOT+"celestial_energy_mask.svg") as Texture2D
    body_material=make_energy_material("ethereal_body.gdshader",bright)
    glow_material=make_energy_material("ethereal_emission.gdshader",bright)
    var body_tex := load(AS48+"directional_sheets/AS48_right_6clips_4x6.png") as Texture2D
    var weapon_tex := load(AS48+"AS48_KIEMTU_JIAN_CANDIDATE.png") as Texture2D
    var monster := load("res://assets/actors/v5_sa_monster_1113031_1/animations.tres") as SpriteFrames
    var meta: Variant=JSON.parse_string(FileAccess.get_file_as_string(AS48+"AS48_4dir_weapon_sockets_v9_3_candidate.json"))
    if sword_texture==null or glow_texture==null or impact_texture==null or giant_texture==null or body_material==null or glow_material==null or body_tex==null or weapon_tex==null or monster==null or not (meta is Dictionary):
        push_error("F10_REAL_ASSETS_MISSING"); get_tree().quit(1); return
    for entry in meta.get("body_frames",[]):
        var clip: String=str(entry.get("clip",""))
        if clip in ["idle_right","cast_right","attack_right"]:
            rows[clip+":"+str(int(entry.get("frame",-1)))]=entry
    var j: Dictionary=meta.get("weapon_asset",{})
    var g: Array=j.get("asset_grip_px",[])
    var p: Array=j.get("asset_tip_px",[])
    if rows.size()!=12 or g.size()!=2 or p.size()!=2 or body_tex.get_size()!=Vector2(1024,1536) or not monster.has_animation(&"walk"):
        push_error("F10_SOURCE_METADATA_INVALID"); get_tree().quit(1); return
    grip=Vector2(float(g[0]),float(g[1]))
    tip=Vector2(float(p[0]),float(p[1]))
    actor=Node2D.new()
    actor.position=ORIGIN
    actor.scale=Vector2.ONE*BODY_SCALE
    actor.z_index=5
    add_child(actor)
    equipped=Sprite2D.new()
    equipped.texture=weapon_tex
    equipped.centered=false
    equipped.offset=-grip
    equipped.z_index=2
    equipped.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    actor.add_child(equipped)
    body=Sprite2D.new()
    body.centered=false
    body.position=-BODY_FOOT
    body.z_index=1
    body.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    body_atlas=AtlasTexture.new()
    body_atlas.atlas=body_tex
    body_atlas.filter_clip=true
    body.texture=body_atlas
    actor.add_child(body)
    # Crop exact pixels from the active body cel above the weapon, matching the original hand mask.
    hand_cover=Sprite2D.new()
    hand_cover.centered=false
    hand_cover.z_index=3
    hand_cover.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    hand_atlas=AtlasTexture.new()
    hand_atlas.atlas=body_tex
    hand_atlas.filter_clip=true
    hand_cover.texture=hand_atlas
    actor.add_child(hand_cover)
    for i in range(3):
        var m := AnimatedSprite2D.new()
        m.sprite_frames=monster
        m.animation=&"walk"
        m.frame=0
        m.pause()
        m.offset=Vector2(0,-135)
        m.scale=Vector2.ONE*.47
        m.position=final_center+Vector2(float(i-1)*88.0 if i!=1 else 0.0, float(i%2)*20)
        if i==1:
            m.position=final_center
        m.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
        m.z_index=4
        add_child(m)
        mobs.append(m)
    for i in range(MAX_BLADES):
        var blade := Sprite2D.new()
        blade.name="SpiritJian%02d" % (i+1)
        attach_energy_layers(blade,sword_texture,body_material,glow_material)
        blade.z_index=10
        blade.visible=false
        add_child(blade)
        blades.append(blade)
    giant=Sprite2D.new()
    giant.name="ExclusiveGiant"
    attach_energy_layers(giant,giant_texture,body_material,glow_material)
    giant.rotation=PI/2.0
    giant.scale=Vector2.ONE*GIANT_SCALE
    giant.z_index=12
    giant.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    giant.visible=false
    add_child(giant)
    impact_fore=Sprite2D.new()
    impact_fore.name="ClosureForeground"
    impact_fore.texture=impact_texture
    impact_fore.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    impact_fore.z_index=11
    impact_fore.visible=false
    add_child(impact_fore)
    hud=Node2D.new()
    hud.z_index=30
    hud.draw.connect(draw_review_hud)
    add_child(hud)
    var base_angle: float=(aim-ORIGIN).angle()
    for i in range(groups):
        var a: float=base_angle+TAU*float(i)/float(groups)
        var w: Vector2=aim+Vector2(cos(a),sin(a)*Y_RATIO)*PX*stage_r
        waypoints.append(w)
        arrivals.append(world_dist(ORIGIN,w)/move_speed)
        inbound.append(world_dist(w,final_center)/move_speed)
        if arrivals[i]>command+.0001 or command+inbound[i]>closure+.0001:
            push_error("F10_FIXTURE_PATH_DEADLINE_INVALID "+str(i)); get_tree().quit(1); return
    pose("idle_right",0)
    if last_pose!="idle_right:0":
        get_tree().quit(1); return
    ready_ok=true
    print("F10_ETHEREAL_READY case=",case_name," body=BLEND_MIX emission=BLEND_ADD masks=2 shared_materials=2 metal=0 sprite_pool=36 light_layer_pool=37")
    print("F10_REFOUNDATION_READY case=",case_name," groups=",groups," swords=",groups*3," asset=ETHEREAL_MASK_SHADER actor=AS48_RIGHT fixture=true")
    render_frame(-prep)

func make_energy_material(file: String,light_bg: bool) -> ShaderMaterial:
    var shader := load(ROOT+file) as Shader
    if shader==null:
        push_error("F10_ETHEREAL_SHADER_MISSING "+file)
        return null
    var mat := ShaderMaterial.new()
    mat.shader=shader
    mat.set_shader_parameter("bright_scene",1.0 if light_bg else 0.0)
    mat.set_shader_parameter("phase_clock",0.0)
    return mat

func attach_energy_layers(blade: Sprite2D,mask: Texture2D,mix_mat: ShaderMaterial,add_mat: ShaderMaterial) -> void:
    blade.texture=mask
    blade.material=mix_mat
    blade.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    var rim := Sprite2D.new()
    rim.name="QiEmission"
    rim.texture=mask
    rim.material=add_mat
    rim.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    rim.z_index=1
    # Inherit the parent's exact pose, visibility and alpha; no second sword actor.
    blade.add_child(rim)

func setup_alpha_probe() -> void:
    # One targeted native material check in the same lab, not a gameplay recording.
    alpha_probe=true
    var normal_mask := load(ROOT+"spirit_energy_mask.svg") as Texture2D
    var rare_mask := load(ROOT+"celestial_energy_mask.svg") as Texture2D
    if normal_mask==null or rare_mask==null:
        push_error("F10_ALPHA_PROBE_MASK_MISSING")
        get_tree().quit(1)
        return
    for light_bg in [false,true]:
        var bm := make_energy_material("ethereal_body.gdshader",light_bg)
        var gm := make_energy_material("ethereal_emission.gdshader",light_bg)
        if bm==null or gm==null:
            get_tree().quit(1)
            return
        bm.set_shader_parameter("phase_clock",.63)
        gm.set_shader_parameter("phase_clock",.63)
        for rare in [false,true]:
            var row: int=(2 if light_bg else 0)+(1 if rare else 0)
            var blade := Sprite2D.new()
            attach_energy_layers(blade,rare_mask if rare else normal_mask,bm,gm)
            blade.position=Vector2(960,126+row*151)
            blade.scale=Vector2.ONE*(.64 if rare else 1.0)
            blade.z_index=2
            add_child(blade)
    print("F10_ALPHA_PROBE_READY rows=4 same_materials=true")
    queue_redraw()

func draw_alpha_probe() -> void:
    draw_rect(Rect2(0,0,1280,720),Color("18272e"))
    var font:=ThemeDB.fallback_font
    draw_string(font,Vector2(100,33),"F10 - ACTUAL GODOT ALPHA TRANSMISSION",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("defff1"))
    draw_string(font,Vector2(100,55),"BASELINE / no effect",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color.WHITE)
    draw_string(font,Vector2(740,55),"SAME BACKGROUND / energy shader",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color.WHITE)
    for row in range(4):
        var light_bg: bool=row>=2
        var y: float=126.0+float(row)*151.0
        var c0:=Color("a9c7b9") if light_bg else Color("263b44")
        var c1:=Color("e3ead7") if light_bg else Color("526f72")
        for x in [320.0,960.0]:
            draw_rect(Rect2(x-220.0,y-62.0,440,124),c0)
            for stripe in range(55):
                if stripe%2==1:
                    draw_rect(Rect2(x-220.0+float(stripe)*8.0,y-62.0,8,124),c1)
        var label: String=("LIGHT" if light_bg else "DARK")+" / "+("CELESTIAL" if row%2==1 else "SPIRIT")
        draw_string(font,Vector2(105,y+80),label,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("defff1"))

func world_dist(a: Vector2,b: Vector2) -> float:
    var v: Vector2=b-a
    return Vector2(v.x,v.y/Y_RATIO).length()/PX

func pose(clip: String,n: int) -> void:
    var key: String=clip+":"+str(n)
    if last_pose==key:
        return
    var entry: Dictionary=rows.get(key,{})
    if entry.is_empty():
        push_error("F10_MISSING_ACTOR_POSE "+key)
        get_tree().quit(1)
        return
    var region: Array=entry.get("atlas_region_px",[])
    var socket: Dictionary=entry.get("grip_sockets",{}).get("main_hand",{})
    var g: Array=socket.get("body_grip_px",[])
    var mask: Array=socket.get("hand_mask_rect_px",[])
    if region.size()!=4 or g.size()!=2 or mask.size()!=4:
        push_error("F10_ACTOR_SOCKET_INVALID "+key)
        get_tree().quit(1)
        return
    body_atlas.region=Rect2(float(region[0]),float(region[1]),float(region[2]),float(region[3]))
    equipped.position=Vector2(float(g[0]),float(g[1]))-BODY_FOOT
    equipped.rotation_degrees=float(socket.get("rotation_deg",0.0))
    equipped.scale=Vector2.ONE*.19*float(socket.get("scale_multiplier",1.0))
    equipped.visible=bool(entry.get("weapon_visible",true))
    hand_cover.visible=equipped.visible and str(socket.get("draw_order",""))=="WEAPON_FRONT_WITH_HAND_MASK"
    hand_atlas.region=Rect2(float(region[0])+float(mask[0]),float(region[1])+float(mask[1]),float(mask[2]),float(mask[3]))
    hand_cover.position=Vector2(float(mask[0]),float(mask[1]))-BODY_FOOT
    last_pose=key
    pose_count[key]=true
    socket_offset=equipped.position
    print("F10_ACTOR_CEL case=",case_name," cel=",key," t=",phase_time," socket=",socket_offset," weapon_visible=",equipped.visible)

func animate_actor(t: float) -> void:
    # Same F10 gameplay clock. These are authored *presentation* cels, never action locks.
    # Before release: use the four actual cast-right source cels, not a melee swing.
    occupied=t>=-prep and t<recovery
    command_gesture=false
    if t< -prep:
        actor_pose="READY"
        pose("idle_right",0)
    elif t<0.0:
        var q: float=clampf((t+prep)/prep,0.0,.9999)
        actor_pose="GATHER"
        pose("cast_right",clampi(int(q*4.0),0,3))
    elif t<recovery:
        var q: float=t/recovery
        actor_pose="RELEASE" if q<.36 else "RECOVER"
        # Release cue is the same authoritative zero of the formation clock.
        # A short cast follow-through and actual recovery cels, not a second attack.
        if q<.36:
            pose("attack_right",2)
            release_seen=true
        elif q<.74:
            pose("attack_right",3)
        else:
            pose("idle_right",0)
    else:
        idle_seen=true
        if busy_case and t>=command-.12 and t<command+.16:
            # A separate ordinary-attack animation fixture is already playing.
            # The command does not interrupt, replace or restart it.
            actor_pose="BUSY_E_FIXTURE"
            var q: float=clampf((t-(command-.12))/.28,0.0,.999)
            pose("attack_right",clampi(int(q*4.0),0,3))
        elif not busy_case and t>=command and t<command+.10:
            # Optional cosmetic gesture only in the idle fixture, no added occupation.
            actor_pose="FREE_COMMAND_GESTURE"
            command_gesture=true
            pose("cast_right",2 if t<command+.065 else 3)
        else:
            actor_pose="FREE_IDLE"
            pose("idle_right",int(maxf(0.0,t-recovery)*5.0)%4)
    # Exact foot anchor is never translated, rotated or rescaled by a pose.
    if actor.position!=ORIGIN or actor.scale!=Vector2.ONE*BODY_SCALE or not equipped.visible:
        push_error("F10_ACTOR_ANCHOR_OR_WEAPON_LOST")
        get_tree().quit(1)
    cue_anchor=equipped.to_global(grip+equipped.offset)
    if t>=command and not last_command_seen:
        last_command_seen=true
        print("F10_ACTOR_COMMAND case=",case_name," occupied=",occupied," busy=",busy_case," body=",actor_pose," gesture=",command_gesture," source=FIXTURE_ONLY")
        if occupied or (busy_case and (command_gesture or actor_pose!="BUSY_E_FIXTURE")):
            push_error("F10_COMMAND_ANIMATION_OVERWRITES_BODY")
            get_tree().quit(1)

func announce(p: String) -> void:
    phase=p
    if not reported.has(p):
        reported[p]=true
        print("F10_PHASE case=",case_name," phase=",p," t=",phase_time," visible=",active_count," staged=",stage_count," no_gameplay=true")

func _process(delta: float) -> void:
    if alpha_probe or not ready_ok:
        return
    elapsed+=delta
    phase_time=(elapsed-.24)*speed-prep
    body_material.set_shader_parameter("phase_clock",phase_time)
    glow_material.set_shader_parameter("phase_clock",phase_time)
    render_frame(phase_time)
    queue_redraw()
    hud.queue_redraw()

func group_position(i: int,t: float) -> Vector2:
    if t<command:
        return ORIGIN.lerp(waypoints[i],clampf(t/arrivals[i],0.0,1.0))
    return waypoints[i].lerp(final_center,clampf((t-command)/maxf(.001,inbound[i]),0.0,1.0))

func group_heading(i: int,t: float) -> float:
    var out: float=(waypoints[i]-ORIGIN).angle()
    var back: float=(final_center-waypoints[i]).angle()
    if t<command:
        return out
    # Single command turns the group, not a repeated homing operation.
    return lerp_angle(out,back,clampf((t-command)/.045,0.0,1.0))

func blade_center(i: int,j: int,t: float) -> Vector2:
    var a: float=group_heading(i,t)
    var forward := Vector2.from_angle(a)
    var side := forward.orthogonal()
    var width: float=19.0 if tier<2 else 17.0
    var v: float=float(j-1)
    return group_position(i,t)+side*v*width-forward*absf(v)*11.0+Vector2(0,-36)

func blade_scale() -> float:
    return (BLADE_LENGTH if tier<2 else 99.0)/BLADE_TEX_WIDTH

func render_frame(t: float) -> void:
    for blade in blades:
        blade.visible=false
    giant.visible=false
    impact_fore.visible=false
    active_count=0
    stage_count=0
    for m in mobs:
        m.modulate=Color.WHITE
    animate_actor(t)
    if t<0:
        announce("01_GATHER")
    elif t<closure:
        for i in range(groups):
            if t>=arrivals[i] and t<command:
                stage_count+=1
            # When a formation reaches its final center it is an arrived energy carrier.
            # Hold a tiny fade at arrival; the actual terminal flash is only at closure.
            # Cosmetic dissolve limits opacity buildup when all groups share the origin.
            var terminal_fade: float=lerpf(.14,1.0,smoothstep(0.0,.15,t))
            var visual_scale: float=1.0
            if t>=command:
                var approach: float=clampf((t-command)/maxf(.001,inbound[i]),0.0,1.0)
                visual_scale=lerpf(1.0,.68,approach*approach)
                terminal_fade=lerpf(1.0,.38,approach*approach*approach)
            if t>=command+inbound[i]:
                terminal_fade=clampf((closure-t)/.085,0.0,1.0)*.36
            var a: float=group_heading(i,t)
            for j in range(3):
                var b: Sprite2D=blades[i*3+j]
                b.position=blade_center(i,j,t)
                b.rotation=a
                b.scale=Vector2.ONE*blade_scale()*visual_scale
                b.modulate=Color(1,1,1,terminal_fade)
                b.visible=true
                active_count+=1
        max_active=maxi(max_active,active_count)
        if t<command:
            if stage_count==groups:
                announce("03_STAGED")
            else:
                announce("02_DEPLOY")
        else:
            announce("04_COMMAND")
        if mode=="giant" and t>=command:
            var q: float=clampf((t-command)/(closure-command),0.0,1.0)
            # Giant tip reaches named target only at the closure clock.
            giant.position=final_center+Vector2(0,-223.0-112.0*(1.0-q*q))
            giant.modulate=Color(1.0,1.0,1.0,clampf(q*3.5,0.0,1.0))
            giant.visible=true
    elif t<closure+.48:
        announce("05_GIANT" if mode=="giant" else ("05_ELLIPSE" if mode=="ellipse" else "05_CLOSURE"))
        var u: float=(t-closure)/.48
        var burst: float=clampf(1.0-u*2.7,0.0,1.0)
        impact_fore.position=final_center+Vector2(0,-54)
        impact_fore.scale=Vector2.ONE*(.29+.34*minf(1.0,u*4.0)) if mode!="giant" else Vector2(.27,.46)*(1.0+u*.32)
        impact_fore.modulate=Color(.90,1.0,.96,burst*.68)
        impact_fore.visible=burst>.01
        if mode=="giant":
            giant.position=final_center+Vector2(0,-223)
            giant.modulate=Color(1,1,1,1.0-u)
            giant.visible=true
            mobs[1].modulate=Color(1.45,1.30,1.05,1.0).lerp(Color.WHITE,u)
        else:
            for m in mobs:
                m.modulate=Color(1.20,1.17,1.03,1.0).lerp(Color.WHITE,u)
    else:
        announce("06_DISSIPATE")
        if not reported.has("receipt"):
            reported["receipt"]=true
            if max_active!=groups*3 or not reported.has("04_COMMAND") or not release_seen or not idle_seen or not last_command_seen or pose_count.size()<6:
                push_error("F10_COUNT_OR_COMMAND_INVALID"); get_tree().quit(1); return
            print("F10_ACTOR_RECEIPT case=",case_name," distinct_cels=",pose_count.size()," foot=FIXED weapon=RETAINED command=NONBLOCKING busy=",busy_case)
            print("F10_RECEIPT case=",case_name," groups=",groups," max_visible=",max_active," mode=",mode," event_source=FIXTURE_ONLY production=HOLD")

func aura(center: Vector2,r: float,alpha: float) -> void:
    draw_texture_rect(glow_texture,Rect2(center-Vector2.ONE*r,Vector2.ONE*r*2.0),false,Color(1,1,1,clampf(alpha,0.0,1.0)))

func tapered_trail(a: Vector2,b: Vector2,width: float,alpha: float) -> void:
    var d: Vector2=b-a
    if d.length()<1.0 or alpha<.01:
        return
    var n: Vector2=d.normalized().orthogonal()
    var mid: Vector2=a.lerp(b,.60)
    # Nested tapered ribbons, not a flat streak: shadow, jade envelope, ivory edge.
    draw_colored_polygon(PackedVector2Array([a,mid+n*width*.63,b+n*width,b-n*width,mid-n*width*.63]),Color(.27,.70,.70,alpha*.16))
    draw_colored_polygon(PackedVector2Array([a.lerp(b,.10),mid+n*width*.36,b+n*width*.56,b-n*width*.56,mid-n*width*.36]),Color(.37,.88,.78,alpha*.31))
    draw_colored_polygon(PackedVector2Array([a.lerp(b,.22),b+n*width*.20,b-n*width*.20]),Color(.85,1.0,.93,alpha*.66))
    draw_line(mid+n*width*.5,b+n*width*.6,Color(.58,.89,.84,alpha*.28),1.1,true)

func arc_band(c: Vector2,r: float,ratio: float,start: float,length: float,alpha: float,thickness: float) -> void:
    var points:=PackedVector2Array()
    var inner: float=maxf(1.0,r-thickness)
    for k in range(25):
        var a: float=start+length*float(k)/24.0
        points.append(c+Vector2(cos(a)*r,sin(a)*r*ratio))
    for k in range(24,-1,-1):
        var a: float=start+length*float(k)/24.0
        points.append(c+Vector2(cos(a)*inner,sin(a)*inner*ratio))
    draw_colored_polygon(points,Color(.47,.86,.76,alpha*.42))
    var rim:=PackedVector2Array()
    for k in range(25):
        var a: float=start+length*float(k)/24.0
        rim.append(c+Vector2(cos(a)*r,sin(a)*r*ratio))
    draw_polyline(rim,Color(.99,.87,.57,alpha*.82),1.7,true)

func rune_diamond(p: Vector2,a: float,size: float,alpha: float) -> void:
    var f:=Vector2.from_angle(a)
    var n:=f.orthogonal()
    var pts:=PackedVector2Array([p+f*size,p+n*size*.49,p-f*size,p-n*size*.49])
    draw_colored_polygon(pts,Color(.17,.42,.43,alpha*.55))
    pts.append(pts[0])
    draw_polyline(pts,Color(.97,.84,.49,alpha),1.4,true)
    draw_line(p-f*size*.42,p+f*size*.42,Color(.88,1.0,.83,alpha),1.4,true)

func formation_seal(t: float) -> void:
    # Ground artwork shows existing waypoints only. Not a hitbox or additional AoE.
    var arrived: float=float(stage_count)/float(groups)
    if t<command and arrived<=0.0:
        return
    var q: float=clampf((t-command)/maxf(.001,closure-command),0.0,1.0)
    var opacity: float=(.18+.56*arrived) if t<command else (.78*(1.0-q))
    var r: float=stage_r*PX
    ground_ring(aim,r,Y_RATIO,0,opacity*.65,2.1)
    ground_ring(aim,r*.91,Y_RATIO,0,opacity*.42,1.1)
    for i in range(groups):
        var a: float=TAU*float(i)/float(groups)+(aim-ORIGIN).angle()
        arc_band(aim,r*1.035,Y_RATIO,a-.14,.28,opacity,7.0)
        if t>=arrivals[i] and t<command:
            var w: Vector2=waypoints[i]
            rune_diamond(w,a,12.0 if tier<2 else 10.0,opacity)
            aura(w+Vector2(0,-25),36.0,opacity*.47)
    if t>=command and q<.44:
        var c: Vector2=aim.lerp(final_center,q/.44)
        ground_ring(c,r*lerpf(.83,.28,q/.44),Y_RATIO,0,(1.0-q/.44)*.65,2.3)

func ground_ring(c: Vector2,r: float,ratio: float,angle: float,alpha: float,width: float) -> void:
    var pts:=PackedVector2Array()
    for k in range(65):
        var a: float=TAU*float(k)/64.0
        pts.append(c+Vector2(cos(a)*r,sin(a)*r*ratio).rotated(angle))
    draw_polyline(pts,Color(.18,.36,.40,alpha*.58),width+3.0,true)
    draw_polyline(pts,Color(.68,.92,.77,alpha),width,true)

func _draw() -> void:
    if alpha_probe:
        draw_alpha_probe()
        return
    var bg:=Color("24343b") if not bright else Color("b8c5b5")
    var earth:=Color("354847") if not bright else Color("a0b29a")
    var ink:=Color("e9f5ed") if not bright else Color("172f32")
    draw_rect(Rect2(0,0,1280,720),bg)
    draw_rect(Rect2(0,184,1280,460),earth)
    for i in range(9):
        var y: float=196.0+float(i)*53.0
        draw_line(Vector2(0,y),Vector2(1280,y+14),Color(.06,.11,.14,.13) if bright else Color(.80,.92,.87,.045),1)
    if not ready_ok:
        return
    for m in mobs:
        draw_set_transform(m.position,0.0,Vector2(1,.31))
        draw_circle(Vector2.ZERO,30,Color(0,0,0,.22))
    draw_set_transform(actor.position,0.0,Vector2(1,.31))
    draw_circle(Vector2.ZERO,30,Color(0,0,0,.25))
    draw_set_transform(Vector2.ZERO)
    var t: float=phase_time
    if t<0:
        var q: float=clampf((t+prep)/prep,0.0,1.0)
        var hand: Vector2=cue_anchor
        var blade_tip: Vector2=equipped.to_global(tip+equipped.offset)
        aura(hand,23.0+35.0*q,.52*q)
        aura(blade_tip,23.0+25.0*q,.65*q)
        # Concentrate along the equipped blade; never spawn extra payable swords in prep.
        draw_line(hand,blade_tip,Color(.55,.92,.92,.65*q),2.0+2.2*q,true)
        draw_line(hand,blade_tip,Color(.95,1.0,.87,.70*q),1.1,true)
        for i in range(16):
            var a: float=TAU*float(i)/16.0+q*1.8
            var v: Vector2=hand+Vector2(cos(a),sin(a))*(64.0-49.0*q)
            draw_circle(v,1.3+q,Color(.85,1.0,.88,q*.9))
    elif t<closure:
        formation_seal(t)
        # Trails are short and separate, so no baked fog covers the actors or formation.
        for i in range(groups):
            var moving: bool=(t<arrivals[i] and t<command) or (t>=command and t<command+inbound[i])
            for j in range(3):
                var center: Vector2=blade_center(i,j,t)
                if moving:
                    var a: float=group_heading(i,t)
                    var v := Vector2.from_angle(a)
                    var rear: Vector2=center-v*BLADE_LENGTH*.34
                    var leg_start: float=0.0 if t<command else command
                    var prev: Vector2=blade_center(i,j,maxf(leg_start,t-.078))-v*BLADE_LENGTH*.34
                    tapered_trail(prev-v*22.0,rear,7.8 if tier<2 else 6.2,.83)
                elif t<command:
                    aura(center,27.0,.32)
        if t>=0.0 and t<.11:
            var release_fade: float=1.0-t/.11
            aura(cue_anchor,58.0,release_fade*.72)
            aura(equipped.to_global(tip+equipped.offset),37.0,release_fade*.78)
        if t>=command and t<command+.10:
            var command_fade: float=1.0-(t-command)/.10
            # Signal at actual equipped-hand socket, even when E is already being animated.
            aura(cue_anchor,62,command_fade*.84)
            ground_ring(ORIGIN,28.0+35.0*(1.0-command_fade),.5,0,command_fade*.60,2.0)
        if mode=="giant" and t>=command:
            aura(giant.position,146,.38)
            var tip_pos: Vector2=giant.position+Vector2(0,190)
            tapered_trail(giant.position-Vector2(0,130),tip_pos-Vector2(0,35),30.0,.38)
    elif t<closure+.48:
        var u: float=clampf((t-closure)/.48,0.0,1.0)
        var a: float=1.0-u
        var c: Vector2=final_center-Vector2(0,31)
        if mode=="giant":
            # Exclusive named-target core, no ordinary area closure.
            aura(c,105+u*80,a*.78)
            draw_texture_rect(impact_texture,Rect2(c-Vector2(90,150),Vector2(180,300)),false,Color(1,.92,.71,a*.82))
            var rr: float=core_r*PX*(.48+.52*minf(1.0,u*3.4))
            ground_ring(final_center,rr,Y_RATIO,0,a*.9,3.2)
            for i in range(4):
                arc_band(final_center,rr,Y_RATIO,float(i)*TAU/4.0+.12,.65,a*.85,12.0)
        else:
            var sx: float=1.5 if mode=="ellipse" else 1.0
            var sy: float=(1.0/1.5) if mode=="ellipse" else 1.0
            var rr: float=area_r*PX*(.26+.74*(1.0-pow(1.0-u,3.0)))
            ground_ring(final_center,rr*sx,Y_RATIO*sy/sx,0,a*.95,4.2)
            ground_ring(final_center,rr*.65*sx,Y_RATIO*sy/sx,0,a*.55,2.0)
            for i in range(6 if tier<2 else 12):
                var k: float=TAU*float(i)/float(6 if tier<2 else 12)
                arc_band(final_center,rr*sx,Y_RATIO*sy/sx,k+.035,TAU/float(6 if tier<2 else 12)*.65,a*.86,14.0 if tier==2 else 10.0)
            aura(c,115+u*140,a*.82)
            draw_texture_rect(impact_texture,Rect2(c-Vector2.ONE*(87+u*100),Vector2.ONE*(174+u*200)),false,Color(1,1,1,a*.9))
        var sparks: int=[12,20,28][tier]
        for i in range(sparks):
            var a0: float=TAU*float(i)/float(sparks)
            var d:=Vector2(cos(a0),sin(a0)*.67)
            var n: Vector2=d.orthogonal()
            var reach: float=85.0 if mode=="giant" else area_r*PX*.67
            var pos: Vector2=c+d*(18.0+u*reach)+Vector2(0,-26.0*sin(PI*u))
            var length: float=19.0*(1.0-u)+5.0
            draw_colored_polygon(PackedVector2Array([pos+d*length,pos+n*2.0,pos-d*3.0,pos-n*2.0]),Color(.99,.91,.63,a*.92))
            draw_line(pos,pos+d*length*.65,Color(.98,1.0,.88,a),1.2,true)
func draw_review_hud() -> void:
    if clean_view or not ready_ok:
        return
    var ink:=Color("e9f5ed") if not bright else Color("172f32")
    hud.draw_rect(Rect2(0,0,1280,132),Color("14242c") if not bright else Color("d1ddc9"))
    var name: String=["NHAN  /  TAN KIEM","TIEN  /  CHUYEN KIEM","THAN  /  VAN KIEM NGU LENH"][tier]
    var label: String=phase.replace("_"," ")
    hud.draw_string(ThemeDB.fallback_font,Vector2(36,43),"F10   |   "+name,HORIZONTAL_ALIGNMENT_LEFT,-1,26,ink)
    hud.draw_string(ThemeDB.fallback_font,Vector2(36,83),label+"  |  "+str(groups*3)+" LINH KIEM  /  "+str(groups)+" NHOM",HORIZONTAL_ALIGNMENT_LEFT,-1,19,ink)
    hud.draw_string(ThemeDB.fallback_font,Vector2(36,111),"MODE: "+mode.to_upper()+"    "+str(speed)+"x    |    "+actor_pose+"    |    NO GAMEPLAY",HORIZONTAL_ALIGNMENT_LEFT,-1,14,ink)
    var stages: Array[String]=["GATHER","DEPLOY","STAGE","COMMAND","CLOSURE","FADE"]
    var names: Array[String]=["01_","02_","03_","04_","05_","06_"]
    for i in range(6):
        var x: float=35.0+i*204.0
        var selected: bool=phase.begins_with(names[i])
        hud.draw_rect(Rect2(x,657,185,5),Color("e5c477") if selected else Color(.55,.65,.61,.4))
        hud.draw_string(ThemeDB.fallback_font,Vector2(x,688),stages[i],HORIZONTAL_ALIGNMENT_LEFT,-1,14,ink)
