extends Node2D
## Review-only continuation of existing Sword Batch6 Lab. Post-reset IDs are not legacy skill IDs.
## Authored visual fixtures, not gameplay receipts, damage, target limits or balance.
const ROOT := "res://labs/combat_lab/sword_batch6_20261124/"
const AS48 := "res://labs/character_family/aschar_v9_batch1/"
const IDS := ["F01","P02","F03","P04","F05","F06","F07","P07","F08","F10"]
const NAMES := ["Liên Kiếm Phá Giới","Kiếm Huyệt","Yến Hồi Kiếm Bộ","Kiếm Tâm Thông Minh","Hoành Kiếm Hộ Thể","Trảm Pháp Kiếm","Hỏa Kiếm Nhập Thân","Hỏa Tâm Tàng Kiếm","Phi Kiếm Hồi Quang","Vạn Kiếm Ngự Lệnh"]
const PASSIVES := ["P02","P04","P07"]
const HOME := Vector2(345,492)
const TARGET := Vector2(822,493)
const FOOT := Vector2(200,429)
const DURATION := 2.6
const CELL := 192
var sid: String = "F01"
var skill_index: int = 0
var actor: Node2D
var body: Sprite2D
var sword: Sprite2D
var body_atlas: AtlasTexture
var body_source: Texture2D
var fx_source: Texture2D
var rows: Array = []
var grip := Vector2.ZERO
var tip := Vector2.ZERO
var mobs: Array[AnimatedSprite2D] = []
var effects: Array[Sprite2D] = []
var regions: Array[AtlasTexture] = []
var clock := 0.0
var episode: int = 0
var bright := false
var phase_name := ""
var logged: Dictionary = {}
var ready_ok := false

func _ready() -> void:
    sid = OS.get_environment("TMB_PREMIUM_SWORD_ID")
    if sid.is_empty():
        sid = "F01"
    skill_index = IDS.find(sid)
    if skill_index < 0:
        push_error("PREMIUM_BATCH10_UNKNOWN_ID "+sid)
        get_tree().quit(1)
        return
    body_source = load(AS48+"assets/atlases/AS48_attack_front_consistency_v2_atlas.png") as Texture2D
    var weapon := load(AS48+"assets/weapons/AS48_KIEMTU_JIAN_CANDIDATE.png") as Texture2D
    fx_source = load(ROOT+"premium_batch10_generated/"+sid+".png") as Texture2D
    var monster := load("res://assets/actors/v5_sa_monster_1113031_1/animations.tres") as SpriteFrames
    var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(AS48+"meta/AS48_ATTACK_FRONT_SOCKET_V9_3.json"))
    if body_source == null or weapon == null or fx_source == null or monster == null or not (meta is Dictionary):
        push_error("PREMIUM_BATCH10_MISSING_REAL_SOURCE "+sid)
        get_tree().quit(1)
        return
    rows = meta.get("body_frames",[])
    var j: Dictionary = meta.get("weapon_assets",{}).get("jian_silver_candidate",{})
    var g: Array = j.get("asset_grip_px",[])
    var p: Array = j.get("asset_tip_px",[])
    if rows.size() != 4 or g.size()!=2 or p.size()!=2 or fx_source.get_size()!=Vector2(1536,576) or not monster.has_animation(&"walk"):
        push_error("PREMIUM_BATCH10_BAD_SOURCE "+sid)
        get_tree().quit(1)
        return
    grip = Vector2(float(g[0]),float(g[1]))
    tip = Vector2(float(p[0]),float(p[1]))
    actor = Node2D.new()
    actor.position=HOME
    actor.scale=Vector2.ONE*0.40
    actor.z_index=5
    add_child(actor)
    sword=Sprite2D.new()
    sword.texture=weapon
    sword.centered=false
    sword.offset=-grip
    sword.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    actor.add_child(sword)
    body=Sprite2D.new()
    body.centered=false
    body.position=-FOOT
    body.z_index=1
    body.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    body_atlas=AtlasTexture.new()
    body_atlas.atlas=body_source
    body_atlas.filter_clip=true
    body.texture=body_atlas
    actor.add_child(body)
    for i in range(3):
        var mob := AnimatedSprite2D.new()
        mob.sprite_frames=monster
        mob.offset=Vector2(0,-135)
        mob.scale=Vector2.ONE*0.58
        mob.position=TARGET+Vector2(float(i)*104.0,float(i%2)*52.0)
        mob.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
        mob.z_index=4
        add_child(mob)
        mob.play(&"walk")
        mobs.append(mob)
    # Fixed pool. One sprite per visible tri-sword group, not 36 separate emitters.
    for i in range(14):
        var a := AtlasTexture.new()
        a.atlas=fx_source
        a.filter_clip=true
        var s := Sprite2D.new()
        s.texture=a
        s.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
        s.z_index=10
        s.visible=false
        add_child(s)
        effects.append(s)
        regions.append(a)
    pose(0)
    ready_ok=true
    print("PREMIUM_BATCH10_NATIVE_READY id=",sid," actor=AS48_FRONT monster=SOURCE_A fixture_only=true")
    render_fixture()
    
func pose(n: int) -> void:
    body_atlas.region=Rect2(float(n)*400.0,0,400,440)
    var socket: Dictionary = rows[n].get("grip_sockets",{}).get("main_hand",{})
    var g: Array=socket.get("body_grip_px",[])
    if g.size()==2:
        sword.position=Vector2(float(g[0]),float(g[1]))-FOOT
        sword.rotation_degrees=float(socket.get("rotation_deg",0.0))
        sword.scale=Vector2.ONE*0.19

func weapon_tip() -> Vector2:
    return sword.to_global(tip+sword.offset)

func ease_motion(t: float) -> float:
    var v := clampf(t,0.0,1.0)
    return v*v*(3.0-2.0*v)

func fx(slot: int, clip: int, progress: float, pos: Vector2, size: float, angle: float=0.0, opacity: float=1.0) -> void:
    var f: int = clampi(int(progress*8.0),0,7)
    regions[slot].region=Rect2(f*CELL,clip*CELL,CELL,CELL)
    var s: Sprite2D=effects[slot]
    s.position=pos
    s.scale=Vector2.ONE*size
    s.rotation=angle
    s.modulate=Color(1,1,1,clampf(opacity,0.0,1.0))
    s.visible=true

func label_phase(value: String) -> void:
    phase_name=value
    var key: String=str(episode)+":"+value
    if not logged.has(key):
        logged[key]=true
        print("PREMIUM_BATCH10_PHASE id=",sid," episode=",episode," phase=",value," visual_fixture=true no_damage=true")

func _process(delta: float) -> void:
    if not ready_ok:
        return
    clock+=delta
    episode=int(clock/DURATION)
    bright=episode%2==1
    render_fixture()
    queue_redraw()

func render_fixture() -> void:
    var t: float=fmod(clock,DURATION)
    for s in effects:
        s.visible=false
    actor.position=HOME
    for i in range(mobs.size()):
        mobs[i].position=TARGET+Vector2(float(i)*104.0+16.0*sin(t*2.2+float(i)),float(i%2)*52.0)
    var target: Vector2=mobs[0].position+Vector2(0,-69)
    var torso: Vector2=HOME+Vector2(0,-72)
    var passive: bool=PASSIVES.has(sid)
    var n: int=0 if passive else (0 if t<0.25 else (1 if t<0.55 else (2 if t<1.18 else 3)))
    if sid=="F03":
        var step: float=ease_motion((t-0.30)/0.70)
        actor.position=HOME+Vector2(218.0*step,-32.0*sin(step*PI))
    pose(n)
    var origin := weapon_tip()
    var heading := (target-origin).angle()
    var u: float=clampf((t-0.48)/0.62,0.0,1.0)
    match sid:
        "F01":
            if t<0.48:
                label_phase("gather / weapon")
                fx(0,0,t/.48,origin,0.72)
            elif t<1.10:
                label_phase("paid cut / direction")
                fx(0,1,u,origin.lerp(target,ease_motion(u)),1.20,heading)
            elif t<1.65:
                label_phase("positive contact / fracture")
                fx(0,2,(t-1.10)/.55,target,1.25,heading,1.0-(t-1.10)*.45)
        "P02":
            if t<0.68:
                label_phase("admitted mark fixture")
                fx(0,0,fmod(t*1.6,1.0),target+Vector2(0,-22),0.64)
            elif t<1.45:
                label_phase("full aperture fixture")
                fx(0,1,fmod(t*1.5,1.0),target+Vector2(0,-22),0.86)
            elif t<2.0:
                label_phase("paid aperture spend")
                fx(0,2,(t-1.45)/.55,target,0.96)
        "F03":
            if t<0.30:
                label_phase("departure / feet")
                fx(0,0,t/.30,HOME,0.84)
            elif t<1.05:
                label_phase("follow body path")
                fx(0,1,(t-.30)/.75,actor.position+Vector2(-35,-22),1.02,0.0)
            elif t<1.70:
                label_phase("separate return shot fixture")
                var v: float=(t-1.05)/.65
                fx(0,2,v,origin.lerp(target,ease_motion(v)),0.90,(target-origin).angle())
        "P04":
            if t<0.75:
                label_phase("FULL entry / no cast")
                fx(0,0,fmod(t*1.4,1.0),torso,0.85)
            elif t<1.32:
                label_phase("one paid child emission fixture")
                var v: float=(t-.75)/.57
                fx(0,1,v,origin.lerp(target,ease_motion(v)),0.76,heading)
            elif t<1.85:
                label_phase("child contact")
                fx(0,2,(t-1.32)/.53,target,0.78)
        "F05":
            if t<0.80:
                label_phase("self guard")
                fx(0,0,fmod(t*1.4,1.0),torso,1.30)
            elif t<1.38:
                label_phase("actual prevention fixture / self")
                fx(0,0,fmod(t*1.4,1.0),torso,1.20)
                fx(1,1,(t-.80)/.58,torso+Vector2(25,-4),1.18)
            elif t<2.05:
                label_phase("earned return fixture")
                var v: float=(t-1.38)/.67
                fx(0,2,v,origin.lerp(target,ease_motion(v)),1.00,heading)
        "F06":
            if t<1.08:
                label_phase("directional sever")
                var v: float=clampf((t-.20)/.88,0.0,1.0)
                fx(0,0,v,origin.lerp(target,ease_motion(v)),1.24,heading)
            elif t<1.60:
                label_phase("lawful contact")
                fx(0,1,(t-1.08)/.52,target,1.08,heading)
            elif t<2.20 and episode%2==1:
                label_phase("successful cancellation study / conditional")
                fx(0,2,(t-1.60)/.60,target,1.23)
        "F07":
            if t<0.58:
                label_phase("stance arm / weapon")
                fx(0,0,t/.58,origin,0.90,heading)
            elif t<1.90:
                label_phase("transformed E / flame edge fixture")
                fx(0,0,fmod(t*1.5,1.0),origin,0.65,heading,.78)
                var attack: float=fmod((t-.58)/.66,1.0)
                fx(1,1,attack,origin.lerp(origin+Vector2(95,0),attack),1.32,heading)
            elif t<2.42:
                label_phase("stance expiry fixture")
                fx(0,2,(t-1.90)/.52,origin,0.85,heading)
        "P07":
            if t<0.85:
                label_phase("admitted wound / victim")
                fx(0,0,fmod(t*1.5,1.0),target,0.62)
            elif t<1.46 and episode%2==0:
                label_phase("authorized ignition fixture")
                fx(0,1,(t-.85)/.61,target,1.12)
            elif t>=.85 and t<1.65 and episode%2==1:
                label_phase("alternative death ember fixture")
                var v: float=(t-.85)/.80
                fx(0,2,v,target.lerp(target+Vector2(112,-38),ease_motion(v)),0.70)
        "F08":
            if t<0.40:
                label_phase("independent spirit sword")
                fx(0,0,t/.40,origin,0.86)
            elif t<1.12:
                label_phase("outbound path")
                var v: float=(t-.40)/.72
                fx(0,1,fmod(v*1.6,1.0),origin.lerp(target,ease_motion(v))+Vector2(0,-24*sin(v*PI)),0.95,heading)
                if t>.92:
                    fx(1,2,(t-.92)/.20,target,0.86)
            elif t<2.18:
                label_phase("return path / equipped blade stays")
                var v: float=(t-1.12)/1.06
                var pos: Vector2=target.lerp(origin,ease_motion(v))+Vector2(0,-60*sin(v*PI))
                fx(0,1,fmod(v*1.8,1.0),pos,0.95,(origin-target).angle())
        "F10":
            var mode: int=episode%4
            if mode==3:
                label_phase("exclusive rare giant fixture")
                if t<2.15:
                    fx(0,2,clampf(t/1.8,0.0,1.0),target+Vector2(0,-105*(1.0-ease_motion(t/1.5))),2.10,0.0,1.0 if t<1.65 else clampf((2.15-t)/.5,0.0,1.0))
            else:
                var groups: int=[3,6,12][mode]
                if t<1.72:
                    label_phase("tri-sword groups "+str(groups)+" / command at midflight")
                    var v: float=clampf((t-.28)/1.44,0.0,1.0)
                    for i in range(groups):
                        var a: float=TAU*float(i)/float(groups)
                        var start: Vector2=torso+Vector2(cos(a)*108.0,sin(a)*69.0-68)
                        var cmd: Vector2=Vector2(588,350)+Vector2(cos(a)*155.0,sin(a)*88.0)
                        var end: Vector2=target+Vector2(cos(a)*45.0,sin(a)*23.0)
                        var pos: Vector2=start.lerp(cmd,ease_motion(v*2.0)) if v<.5 else cmd.lerp(end,ease_motion((v-.5)*2.0))
                        var direction: float=(cmd-start).angle() if v<.5 else (end-cmd).angle()
                        fx(i,0,fmod(t*2.0+float(i)*.07,1.0),pos,0.76 if groups<12 else 0.58,direction,.96)
                elif t<2.42:
                    label_phase("one closure group fixture")
                    fx(0,1,(t-1.72)/.70,target,2.12,0.0,1.0-(t-1.72)*.55)
    
func _draw() -> void:
    var background := Color("c7d3c5") if bright else Color("16252f")
    var ground := Color("aabca9") if bright else Color("2b3d42")
    var ink := Color("233630") if bright else Color("ecf6ed")
    draw_rect(Rect2(0,0,1280,720),background)
    draw_rect(Rect2(0,235,1280,485),ground)
    for i in range(8):
        var y: float=250.0+float(i)*55.0
        draw_line(Vector2(0,y),Vector2(1280,y+20),Color(0.1,0.2,0.2,0.06) if bright else Color(0.9,1.0,0.9,0.035))
    if ready_ok:
        for mob in mobs:
            draw_set_transform(mob.position,0.0,Vector2(1.0,.29))
            draw_circle(Vector2.ZERO,37,Color(0,0,0,.19))
        draw_set_transform(actor.position,0.0,Vector2(1.0,.29))
        draw_circle(Vector2.ZERO,34,Color(0,0,0,.23))
        draw_set_transform(Vector2.ZERO)
    draw_string(ThemeDB.fallback_font,Vector2(32,52),sid+"  |  "+NAMES[skill_index],HORIZONTAL_ALIGNMENT_LEFT,-1,29,ink)
    draw_string(ThemeDB.fallback_font,Vector2(32,89),phase_name,HORIZONTAL_ALIGNMENT_LEFT,-1,19,ink)
    draw_string(ThemeDB.fallback_font,Vector2(32,684),"GODOT NATIVE ART REVIEW  /  AS48 FRONT  /  VISUAL FIXTURE ONLY  /  "+("LIGHT" if bright else "DARK"),HORIZONTAL_ALIGNMENT_LEFT,-1,15,ink)
