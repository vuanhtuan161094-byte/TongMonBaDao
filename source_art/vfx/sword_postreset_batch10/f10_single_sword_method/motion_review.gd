extends Node2D
# Isolated source-art tool preview. No TMB scene, data, combat, actor, Save or input.
const Vfx = preload("res://addons/maneki_vfx/maneki_vfx.gd")
const FPS: int=60
const LEAD: int=12
var player: Node2D
var blade_node: Node2D
var emitter: Node2D
var mode: String
var bg: String
var ticks: int=0
var active_ticks: int=0
var played: bool=false
var stopped: bool=false
var samples: Array=[]
var failure: bool=false

func _ready() -> void:
    var args:=OS.get_cmdline_user_args()
    if args.size()!=2:
        push_error("JIAN_LAB_ARGS"); get_tree().quit(2); return
    mode=args[0]; bg=args[1]
    if mode not in ["maneki","effekseer"] or bg not in ["dark","light"]:
        get_tree().quit(2); return
    RenderingServer.set_default_clear_color(Color("#1b2533") if bg=="dark" else Color("#d6cbb9"))
    if mode=="effekseer":
        if not ClassDB.class_exists(&"EffekseerEmitter2D"):
            push_error("JIAN_LAB_EF_EXTENSION_MISSING"); get_tree().quit(3); return
        var resource: Resource=load("res://effects/samples/Simple_Ribbon_Parent.efkefc")
        if resource==null or resource.get_class()!="EffekseerEffect":
            push_error("JIAN_LAB_EF_RESOURCE_MISSING"); get_tree().quit(4); return
        emitter=ClassDB.instantiate(&"EffekseerEmitter2D") as Node2D
        emitter.set("effect",resource)
        emitter.set("autoplay",false)
        emitter.set("color",Color(0.50,0.84,1.0,0.68))
        emitter.set("speed",1.0)
        emitter.scale=Vector2(20,20)
        emitter.set("orientation",Vector3(0,0,0))
        emitter.z_index=-2
        add_child(emitter)
    var path: String="res://source/single_jian.vfx.json" if mode=="maneki" else "res://source/single_jian_effekseer.vfx.json"
    var loaded: Dictionary=Vfx.load_effect(path,{"seed":261213})
    if not loaded.ok:
        push_error("JIAN_LAB_LOAD "+JSON.stringify(loaded.errors)); get_tree().quit(5); return
    player=loaded.player as Node2D
    player.position=Vector2(640,360)
    player.autofree=false
    player.drive_camera=false
    player.cull=false
    add_child(player)
    for layer in player.core.layers:
        if layer.def.get("id","")=="jian":
            blade_node=layer.node as Node2D
    if blade_node==null:
        push_error("JIAN_LAB_BLADE_NODE"); get_tree().quit(6); return
    player.seek(0.0)
    player.hide()
    print("JIAN_LAB_READY renderer=",RenderingServer.get_current_rendering_method()," mode=",mode," actual_maneki=true")

func _process(_delta: float) -> void:
    if not is_instance_valid(player) or not is_instance_valid(blade_node):
        return
    var t: float=float(ticks-LEAD)/FPS
    if ticks>=LEAD:
        player.show()
        player.seek(minf(t,float(player.duration())))
        if is_instance_valid(emitter):
            # Follow the actual Maneki blade node; do not duplicate guide motion in the harness.
            emitter.global_position=blade_node.global_position+Vector2(-34,0).rotated(blade_node.global_rotation)
            emitter.global_rotation=blade_node.global_rotation
            if not played:
                emitter.call("play")
                played=true
            if t>=1.05 and not stopped:
                emitter.call("stop_root")
                stopped=true
            if bool(emitter.call("is_playing")):
                active_ticks+=1
        samples.append({"frame":ticks,"t":t,"center":[blade_node.global_position.x,blade_node.global_position.y],"angle":blade_node.global_rotation_degrees,"visible":blade_node.visible})
    if ticks>=LEAD+90:
        if is_instance_valid(emitter): emitter.call("stop")
        var report: Dictionary={"scope":"ONE_BLADE_NATIVE_SOURCE_TOOL_ONLY","mode":mode,"background":bg,"renderer":RenderingServer.get_current_rendering_method(),"fps":FPS,"canvas":[1280,720],"lead_frames":LEAD,"samples":samples,"effekseer_played":played,"effekseer_active_ticks":active_ticks,"G3_full_skill":"HOLD","art":"OWNER_REVIEW_PENDING"}
        var f:=FileAccess.open("/out/"+mode+"_"+bg+"_receipt.json",FileAccess.WRITE)
        if f==null:
            get_tree().quit(7); return
        f.store_string(JSON.stringify(report,"  ")); f.close()
        print("JIAN_LAB_RECEIPT mode=",mode," samples=",samples.size()," native_effekseer_active_ticks=",active_ticks)
        get_tree().quit(0 if mode=="maneki" or active_ticks>=2 else 8)
    ticks+=1
