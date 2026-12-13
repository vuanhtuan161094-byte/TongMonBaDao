extends Node2D
# Exact native Maneki source preview only. No gameplay or game scene.
const Vfx = preload("res://addons/maneki_vfx/maneki_vfx.gd")
const FPS:int=60
const LEAD:int=12
var player:Node2D
var blade_node:Node2D
var ribbons:Dictionary={}
var bg:String
var closeup:bool=false
var camera:Camera2D
var ticks:int=0
var samples:Array=[]
var anchor_errors:Array=[]
var max_error:float=0.0
func _ready()->void:
    var args:=OS.get_cmdline_user_args()
    if args.size()!=2 or args[0]!="maneki" or args[1] not in ["dark","light","dark_close","light_close"]:
        get_tree().quit(2); return
    bg=args[1]
    closeup=bg.ends_with("_close")
    RenderingServer.set_default_clear_color(Color("#1b2533") if bg.begins_with("dark") else Color("#d6cbb9"))
    var loaded:Dictionary=Vfx.load_effect("res://source/single_jian.vfx.json",{"seed":261213})
    if not loaded.ok:
        push_error("JIAN_PREMIUM_LOAD "+JSON.stringify(loaded.errors)); get_tree().quit(3); return
    player=loaded.player as Node2D
    player.position=Vector2(640,360)
    player.autofree=false
    player.drive_camera=false
    player.cull=false
    add_child(player)
    for layer in player.core.layers:
        var id:String=layer.def.get("id","")
        if id=="jian": blade_node=layer.node as Node2D
        elif id in ["outbound_body","inbound_body"]: ribbons[id]=layer.node
    if blade_node==null or ribbons.size()!=2:
        push_error("JIAN_PREMIUM_MISSING_LAYER"); get_tree().quit(4); return
    player.seek(0)
    if closeup:
        camera=Camera2D.new()
        camera.zoom=Vector2(4,4)
        camera.position=blade_node.global_position
        add_child(camera)
        camera.make_current()
        camera.force_update_scroll()
    player.hide()
    print("JIAN_PREMIUM_READY renderer=",RenderingServer.get_current_rendering_method()," actual_maneki=true")

func _process(_delta:float)->void:
    if not is_instance_valid(player) or not is_instance_valid(blade_node): return
    var t:float=float(ticks-LEAD)/FPS
    if ticks>=LEAD:
        player.show()
        player.seek(minf(t,float(player.duration())))
        if closeup:
            camera.global_position=blade_node.global_position-Vector2(36,0).rotated(blade_node.global_rotation)
            camera.force_update_scroll()
        var anchor:Vector2=blade_node.to_global(Vector2(65.0/512.0-0.5,0.0))
        var id:String="outbound_body" if t>=0.035 and t<=0.60 else ("inbound_body" if t>=0.815 and t<=1.05 else "")
        if id!="":
            var ribbon:MeshInstance2D=ribbons[id]
            if ribbon.mesh==null or ribbon.mesh.get_surface_count()==0:
                push_error("JIAN_PREMIUM_RIBBON_MISSING"); get_tree().quit(5); return
            var arrays:Array=ribbon.mesh.surface_get_arrays(0)
            var verts:PackedVector2Array=arrays[Mesh.ARRAY_VERTEX]
            if verts.size()<2:
                get_tree().quit(6); return
            var head:Vector2=ribbon.to_global((verts[0]+verts[1])*0.5)
            var error:float=head.distance_to(anchor)
            max_error=maxf(max_error,error)
            anchor_errors.append({"t":t,"ribbon":id,"error_px":error,"anchor":[anchor.x,anchor.y],"head":[head.x,head.y]})
        samples.append({"frame":ticks,"t":t,"center":[blade_node.global_position.x,blade_node.global_position.y],"angle":blade_node.global_rotation_degrees,"visible":blade_node.visible})
    if ticks>=LEAD+90:
        var report:Dictionary={"scope":"ONE_BLADE_NATIVE_SOURCE_TOOL_ONLY","mode":"maneki","background":bg,"camera_zoom":4 if closeup else 1,"renderer":RenderingServer.get_current_rendering_method(),"fps":FPS,"canvas":[1280,720],"lead_frames":LEAD,"samples":samples,"anchor_errors":anchor_errors,"max_anchor_error_px":max_error,"effekseer_active_ticks":0,"G3_full_skill":"HOLD","art":"OWNER_REVIEW_PENDING"}
        var f:=FileAccess.open("/out/maneki_"+bg+"_receipt.json",FileAccess.WRITE)
        if f==null:
            get_tree().quit(7); return
        f.store_string(JSON.stringify(report,"  ")); f.close()
        print("JIAN_PREMIUM_RECEIPT background=",bg," actual_anchor_samples=",anchor_errors.size()," max_error_px=",max_error)
        get_tree().quit(0 if anchor_errors.size()>=45 and max_error<=1.5 else 8)
    ticks+=1
