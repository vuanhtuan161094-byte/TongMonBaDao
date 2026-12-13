extends Node
# Isolated Effekseer reference capture only. No TMB assets, simulation or game code.
var emitter: Node
var ticks: int = 0
var active_ticks: int = 0
var started: bool = false
var case_name: String = ""
var is_2d: bool = false
var effect_path: String = ""

func _ready() -> void:
    var args: PackedStringArray = OS.get_cmdline_user_args()
    if args.size() != 3:
        push_error("EF_LAB_BAD_ARGS"); get_tree().quit(2); return
    case_name=args[0]
    is_2d=args[1]=="2d"
    effect_path=args[2]
    var cls: StringName = &"EffekseerEmitter2D" if is_2d else &"EffekseerEmitter3D"
    if not ClassDB.class_exists(cls):
        push_error("EF_LAB_EXTENSION_NOT_LOADED "+str(cls)); get_tree().quit(3); return
    var effect: Resource = ResourceLoader.load(effect_path)
    if effect==null or effect.get_class()!="EffekseerEffect":
        push_error("EF_LAB_EFFECT_LOAD_FAILED "+effect_path); get_tree().quit(4); return
    if is_2d:
        RenderingServer.set_default_clear_color(Color("28333e"))
        var e2: Node2D=ClassDB.instantiate(cls) as Node2D
        e2.position=Vector2(640,390)
        e2.scale=Vector2(48,48)
        e2.set("orientation",Vector3(45,0,0))
        emitter=e2
    else:
        var env:=WorldEnvironment.new()
        var en:=Environment.new()
        en.background_mode=Environment.BG_COLOR
        en.background_color=Color("202b39")
        en.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
        en.ambient_light_color=Color("bac8d9")
        en.ambient_light_energy=.7
        en.glow_enabled=false
        env.environment=en
        add_child(env)
        var floor_mesh:=MeshInstance3D.new()
        var plane:=PlaneMesh.new()
        plane.size=Vector2(30,30)
        floor_mesh.mesh=plane
        var mat:=StandardMaterial3D.new()
        mat.albedo_color=Color("354450")
        mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
        floor_mesh.material_override=mat
        add_child(floor_mesh)
        var cam:=Camera3D.new()
        cam.projection=Camera3D.PROJECTION_ORTHOGONAL
        cam.size=11.5
        cam.position=Vector3(8,7,8)
        add_child(cam)
        cam.look_at(Vector3(0,1.0,0),Vector3.UP)
        cam.current=true
        var e3: Node3D=ClassDB.instantiate(cls) as Node3D
        e3.position=Vector3(0,.7,0)
        emitter=e3
    emitter.set("effect",effect)
    emitter.set("autoplay",false)
    add_child(emitter)
    print("EF_LAB_READY case=",case_name," class=",str(cls)," effect=",effect_path," renderer=",RenderingServer.get_current_rendering_method())

func _process(_delta: float) -> void:
    if not is_instance_valid(emitter):
        return
    ticks+=1
    # 0.33s still baseline, then actual plugin play. No other moving scene elements.
    if ticks==11:
        emitter.call("play")
        started=true
        print("EF_LAB_PLAY case=",case_name," tick=",ticks)
    if started and bool(emitter.call("is_playing")):
        active_ticks+=1
    if ticks>=100:
        print("EF_LAB_RECEIPT case=",case_name," started=",started," active_ticks=",active_ticks," ticks=",ticks," real_extension=true")
        get_tree().quit(0 if active_ticks>=2 else 5)
