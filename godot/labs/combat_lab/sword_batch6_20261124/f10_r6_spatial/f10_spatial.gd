extends "res://labs/combat_lab/sword_batch6_20261124/f10_refoundation/f10_review.gd"
## R6: true spatial effects. The inherited 2D actor and path data are fixture-only.
## X/Z anchors, release, command, closure, group budget and actor clock stay unchanged.
const R6 := "res://labs/combat_lab/sword_batch6_20261124/f10_r6_spatial/"
const CREAM := Color(.96,1.0,.91)
const ICE := Color(.54,.84,1.0)
const MINT := Color(.33,.85,.75)
const AMBER := Color(1.0,.83,.46)
var stage3: Node3D
var cam3: Camera3D
var actor_cels: Array[Sprite3D]=[]
var enemy_cels: Array[Sprite3D]=[]
var swords3: Array[MeshInstance3D]=[]
var sword_mats: Array[ShaderMaterial]=[]
var ribbons3: ImmediateMesh
var ribbon_mat: ShaderMaterial
var ribbon_node: MeshInstance3D
var ribbon_open := false
var spatial_ready := false
var r6_steps: Dictionary={}
var r6_done := false
var r6_arrived := 0
var heights: Array[float]=[]
var start_height := 1.25
var blade_mesh: ArrayMesh

func _ready() -> void:
    var request: String=OS.get_environment("TMB_F10_CASE")
    if request not in ["S_CLEAN","S_CLEAN_LIGHT"]:
        push_error("F10_R6_ORDINARY_S_ONLY"); get_tree().quit(1); return
    super._ready()
    if not ready_ok:
        return
    if tier!=2 or groups!=12 or speed!=1.0 or mode!="circle":
        push_error("F10_R6_SCOPE_INVALID"); get_tree().quit(1); return
    stage3=Node3D.new()
    stage3.name="SpatialPresentation"
    add_child(stage3)
    cam3=Camera3D.new()
    stage3.add_child(cam3)
    cam3.projection=Camera3D.PROJECTION_ORTHOGONAL
    cam3.keep_aspect=Camera3D.KEEP_HEIGHT
    cam3.size=720.0/PX
    cam3.near=.05
    cam3.far=100.0
    cam3.position=Vector3(0.0,Y_RATIO*24.0,sqrt(1.0-Y_RATIO*Y_RATIO)*24.0)
    cam3.look_at(Vector3.ZERO,Vector3.UP)
    cam3.current=true
    make_ground()
    for i in range(3):
        actor_cels.append(make_cel())
    for i in range(mobs.size()):
        enemy_cels.append(make_cel())
    actor.hide()
    for m in mobs:
        m.hide()
    for b in blades:
        b.hide()
    giant.hide()
    impact_fore.hide()
    hud.hide()
    blade_mesh=make_blade_mesh()
    var sh:=load(R6+"spirit_volume.gdshader") as Shader
    var rs:=load(R6+"fluid_ribbon.gdshader") as Shader
    if sh==null or rs==null or blade_mesh==null:
        push_error("F10_R6_MATERIAL_MISSING"); get_tree().quit(1); return
    for i in range(36):
        var b:=MeshInstance3D.new()
        b.name="VolumeSword%02d" % (i+1)
        b.mesh=blade_mesh
        b.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var mat:=ShaderMaterial.new()
        mat.shader=sh
        mat.set_shader_parameter("light_scene",1.0 if bright else 0.0)
        mat.set_shader_parameter("accent",float(int(floor(float(i)/3.0))%3)/2.0)
        mat.set_shader_parameter("opacity",0.0)
        b.material_override=mat
        b.hide()
        stage3.add_child(b)
        swords3.append(b)
        sword_mats.append(mat)
    ribbons3=ImmediateMesh.new()
    ribbon_mat=ShaderMaterial.new()
    ribbon_mat.shader=rs
    ribbon_mat.set_shader_parameter("light_scene",1.0 if bright else 0.0)
    ribbon_node=MeshInstance3D.new()
    ribbon_node.name="SpatialFlowRibbons"
    ribbon_node.mesh=ribbons3
    ribbon_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    stage3.add_child(ribbon_node)
    # Three elevation bands, no change to paid ground waypoints.
    # Rear groups higher, nearer groups lower; lateral groups alternate.
    for i in range(groups):
        var rel: float=(waypoints[i].y-aim.y)/(stage_r*PX*Y_RATIO)
        heights.append(lerpf(2.85,1.05,clampf((rel+1.0)*.5,0.0,1.0))+.16*float(i%3))
    var max_error: float=0.0
    for point in [ORIGIN,aim,final_center]+waypoints:
        var err: float=cam3.unproject_position(ground_point(point)).distance_to(point)
        max_error=maxf(err,max_error)
    if max_error>.75:
        push_error("F10_R6_PROJECTION_DRIFT "+str(max_error)); get_tree().quit(1); return
    spatial_ready=true
    sync_cels()
    var s: Vector3=billboard_point(cue_anchor,ORIGIN,.08)
    start_height=maxf(.7,s.y)
    phase_time=-prep
    print("F10_R6_READY case=",case_name," actual_meshes=36 shared_geometry=true groups=12 ground_projection_px=",max_error," heights=",heights," no_gameplay=true")
    render_frame(-prep)

func ground_point(p: Vector2) -> Vector3:
    return Vector3((p.x-640.0)/PX,0.0,(p.y-360.0)/(PX*Y_RATIO))

func billboard_point(screen: Vector2,anchor: Vector2,bias: float) -> Vector3:
    return ground_point(anchor)+cam3.global_basis.x*((screen.x-anchor.x)/PX)+cam3.global_basis.y*((anchor.y-screen.y)/PX)+cam3.global_basis.z*bias

func make_cel() -> Sprite3D:
    var s:=Sprite3D.new()
    s.pixel_size=1.0/PX
    s.centered=true
    s.shaded=false
    s.double_sided=true
    s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
    s.alpha_scissor_threshold=.17
    s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
    s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    stage3.add_child(s)
    return s

func set_cel_texture(s: Sprite3D,tex: Texture2D) -> void:
    if tex is AtlasTexture:
        var a:=tex as AtlasTexture
        s.texture=a.atlas
        s.region_enabled=true
        s.region_rect=a.region
    else:
        s.region_enabled=false
        s.texture=tex

func mirror_cel(src: Sprite2D,dst: Sprite3D,bias: float) -> void:
    set_cel_texture(dst,src.texture)
    dst.visible=src.visible
    dst.flip_h=src.flip_h
    dst.flip_v=src.flip_v
    var pos: Vector2=src.to_global(src.get_rect().get_center())
    var orient: Basis=cam3.global_basis*Basis(Vector3(0,0,1),-src.global_rotation)
    dst.transform=Transform3D(orient.scaled_local(Vector3(absf(src.global_scale.x),absf(src.global_scale.y),1.0)),billboard_point(pos,ORIGIN,bias))

func sync_cels() -> void:
    mirror_cel(body,actor_cels[0],.035)
    mirror_cel(equipped,actor_cels[1],.055)
    mirror_cel(hand_cover,actor_cels[2],.075)
    for i in range(mobs.size()):
        var src: AnimatedSprite2D=mobs[i]
        var dst: Sprite3D=enemy_cels[i]
        set_cel_texture(dst,src.sprite_frames.get_frame_texture(src.animation,src.frame))
        dst.flip_h=src.flip_h
        dst.flip_v=src.flip_v
        var p: Vector2=src.to_global(src.offset)
        dst.transform=Transform3D(cam3.global_basis.scaled_local(Vector3(absf(src.global_scale.x),absf(src.global_scale.y),1.0)),billboard_point(p,src.position,.025))

func make_ground() -> void:
    var floor_node:=MeshInstance3D.new()
    var plane:=PlaneMesh.new()
    plane.size=Vector2(34,34)
    floor_node.mesh=plane
    floor_node.position.y=-.035
    var mat:=ShaderMaterial.new()
    mat.shader=load(R6+"courtyard.gdshader") as Shader
    mat.set_shader_parameter("light_scene",1.0 if bright else 0.0)
    floor_node.material_override=mat
    stage3.add_child(floor_node)
    var shadow_material:=ShaderMaterial.new()
    shadow_material.shader=load(R6+"contact_shadow.gdshader") as Shader
    var shadow_points: Array[Vector2]=[ORIGIN]
    for m in mobs:
        shadow_points.append(m.position)
    for point in shadow_points:
        var shadow:=MeshInstance3D.new()
        var disk:=PlaneMesh.new()
        disk.size=Vector2(.94,.77)
        shadow.mesh=disk
        shadow.material_override=shadow_material
        shadow.position=ground_point(point)+Vector3(0,.006,0)
        shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        stage3.add_child(shadow)

func make_blade_mesh() -> ArrayMesh:
    # Hand-authored curved sectional profile. Not a flat quad or SVG.
    # x / vertical half-width / thickness; flared qi guard, pointed tip.
    var sections: Array[Vector3]=[
        Vector3(-.86,.008,.008),Vector3(-.73,.055,.035),
        Vector3(-.59,.072,.045),Vector3(-.49,.205,.065),
        Vector3(-.40,.085,.055),Vector3(-.30,.162,.082),
        Vector3(-.12,.225,.105),Vector3(.18,.196,.095),
        Vector3(.50,.128,.068),Vector3(.78,.052,.028),
        Vector3(.93,.003,.003)]
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var sides: int=12
    for i in range(sections.size()-1):
        for j in range(sides):
            blade_vertex(st,sections,i,j,sides)
            blade_vertex(st,sections,i+1,j,sides)
            blade_vertex(st,sections,i+1,j+1,sides)
            blade_vertex(st,sections,i,j,sides)
            blade_vertex(st,sections,i+1,j+1,sides)
            blade_vertex(st,sections,i,j+1,sides)
    return st.commit()

func blade_vertex(st: SurfaceTool,sections: Array[Vector3],i: int,j: int,sides: int) -> void:
    var s: Vector3=sections[i]
    var angle: float=TAU*float(j)/float(sides)
    var n: Vector3=Vector3(0,cos(angle)/s.y,sin(angle)/s.z).normalized()
    st.set_normal(n)
    st.set_uv(Vector2((s.x+.86)/1.79,float(j)/float(sides)))
    st.add_vertex(Vector3(s.x,s.y*cos(angle),s.z*sin(angle)))

func _process(delta: float) -> void:
    if not spatial_ready:
        return
    elapsed+=delta
    phase_time=(elapsed-.24)*speed-prep
    render_frame(phase_time)

func _draw() -> void:
    # 3D world is rendered by the main viewport; no flat 2D VFX overlay.
    pass

func group_height(i: int,t: float) -> float:
    if t<command:
        return lerpf(start_height,heights[i],smoothstep(0.0,arrivals[i],t))
    var f: float=clampf((t-command)/maxf(.001,inbound[i]),0.0,1.0)
    return lerpf(heights[i],.87,smoothstep(0.0,1.0,f))

func spatial_center(i: int,t: float) -> Vector3:
    return ground_point(group_position(i,t))+Vector3.UP*group_height(i,t)

func direction3(i: int,t: float) -> Vector3:
    var a: float=group_heading(i,t)
    var rise: float=.12+.08*float(i%3)
    if t<command:
        var stage_blend: float=smoothstep(arrivals[i]-.06,arrivals[i]+.045,t)
        rise=lerpf(.15,1.24+.15*float(i%3),stage_blend)
    else:
        var u: float=smoothstep(command,command+.055,t)
        rise=lerpf(1.24+.15*float(i%3),-.68-.12*float(i%3),u)
    return Vector3(cos(a),rise,sin(a)/Y_RATIO).normalized()

func beat(name: String,t: float) -> void:
    if r6_steps.has(name):
        return
    r6_steps[name]=t
    print("F10_R6_BEAT case=",case_name," beat=",name," t=",t," meshes=",active_count," staged=",stage_count," arrived=",r6_arrived," fixture=true")

func render_frame(t: float) -> void:
    if not spatial_ready:
        return
    animate_actor(t)
    sync_cels()
    for b in swords3:
        b.hide()
    active_count=0
    stage_count=0
    r6_arrived=0
    ribbons3.clear_surfaces()
    ribbon_open=false
    ribbon_mat.set_shader_parameter("phase_clock",t)
    if t>=-prep and t<0.0:
        var q: float=clampf((t+prep)/prep,0.0,1.0)
        if q>0.0:
            beat("GATHER",t)
            var hand: Vector3=billboard_point(cue_anchor,ORIGIN,.08)
            var tip3: Vector3=billboard_point(equipped.to_global(tip+equipped.offset),ORIGIN,.09)
            start_height=maxf(.7,hand.y)
            for k in range(3):
                var pts:=PackedVector3Array()
                for j in range(21):
                    var u: float=float(j)/20.0
                    var a: float=TAU*(.72*u+float(k)/3.0)+q*3.6
                    var rad: float=lerpf(1.12,.36,q)*(1.0-u)
                    pts.append(hand+Vector3(cos(a)*rad,sin(a*.83)*rad*.8,sin(a)*rad))
                ribbon(pts,.19+.15*q,[ICE,MINT,CREAM][k],smoothstep(0.0,.15,q)*.87)
            var axis:=PackedVector3Array([hand,hand.lerp(tip3,.4)+Vector3.UP*.09,tip3])
            ribbon(axis,.20+.14*q,CREAM,q*.91)
    elif t>=0.0 and t<closure:
        var launch: float=smoothstep(0.0,.20,t)
        var knot: Vector3=ground_point(final_center)+Vector3.UP*.87
        for i in range(groups):
            if t<command and t>=arrivals[i]:
                stage_count+=1
            if t>=command+inbound[i]:
                r6_arrived+=1
                continue
            var pos: Vector3=spatial_center(i,t)
            var f: Vector3=direction3(i,t)
            var side: Vector3=f.cross(Vector3.UP).normalized()
            if side.length_squared()<.001:
                side=Vector3.RIGHT
            var up: Vector3=side.cross(f).normalized()
            var orient:=Basis(f,up, f.cross(up).normalized())
            var approach: float=0.0 if t<command else clampf((t-command)/maxf(.001,inbound[i]),0.0,1.0)
            for j in range(3):
                var b: MeshInstance3D=swords3[i*3+j]
                var escort: float=float(j-1)
                var rank_scale: float=1.04 if j==1 else .73
                var size: float=rank_scale*lerpf(1.0,.68,approach*approach*approach)
                var offset: Vector3=side*escort*.19-f*absf(escort)*.29+Vector3.UP*(escort*.13)
                b.transform=Transform3D(orient.scaled_local(Vector3(size,size,size)),pos+offset)
                b.visible=true
                var mat: ShaderMaterial=sword_mats[i*3+j]
                mat.set_shader_parameter("phase_clock",t)
                mat.set_shader_parameter("opacity",lerpf(.055,1.0,launch)*lerpf(1.0,.53,smoothstep(.84,1.0,approach))*(1.0 if j==1 else .82))
                active_count+=1
            # Ribbon centerline samples the actual flight segment; height is visual only.
            if t<command and t>=arrivals[i]:
                var trail:=PackedVector3Array()
                for j in range(9):
                    var u: float=float(j)/8.0
                    trail.append(pos-f*(1.03-.53*u)+side*sin(u*PI+t*11.0+float(i))*.06*(1.0-u))
                ribbon(trail,.19,ICE,.50)
            elif t>.04:
                var trail:=PackedVector3Array()
                var leg: float=0.0 if t<command else command
                for j in range(11):
                    var u: float=float(j)/10.0
                    var tt: float=maxf(leg,t-(1.0-u)*.092)
                    var pp: Vector3=spatial_center(i,tt)-f*(.38+.25*(1.0-u))
                    pp+=side*sin(u*TAU+t*17.0+float(i)*.67)*.09*(1.0-u)
                    trail.append(pp)
                ribbon(trail,.26 if i%3==0 else .19,ICE if i%3==0 else MINT,.86*launch*lerpf(1.0,.63,approach))
        max_active=maxi(max_active,active_count)
        if t<command:
            beat("STAGE" if stage_count==groups else "DEPLOY",t)
            if t<.19:
                var p: Vector3=ground_point(ORIGIN)+Vector3.UP*start_height
                var f: Vector3=(ground_point(aim)-ground_point(ORIGIN)).normalized()
                ribbon(PackedVector3Array([p-f*.28,p+f*.58+Vector3.UP*.14,p+f*(1.7*launch+.52)]),.55,CREAM,.90*(1.0-launch))
        else:
            beat("COMMAND",t)
            if t>=command+.05:
                beat("CONVERGE",t)
            if t<command+.085:
                var p: Vector3=billboard_point(cue_anchor,ORIGIN,.09)
                var u: float=clampf((t-command)/.085,0.0,1.0)
                var pts:=PackedVector3Array()
                for j in range(14):
                    var a: float=TAU*float(j)/13.0
                    pts.append(p+Vector3(cos(a),sin(a)*.7,sin(a)*.34)*(.18+.63*u))
                ribbon(pts,.18,CREAM,.88*(1.0-u))
            if r6_arrived>0:
                beat("KNOT",t)
                make_knot(knot,float(r6_arrived)/float(groups),t,.96)
    elif t>=closure and t<closure+.48:
        r6_arrived=groups
        beat("CLOSURE",t)
        var dt: float=t-closure
        var u: float=clampf(dt/.48,0.0,1.0)
        if dt>.12:
            beat("FADE",t)
        var peak: float=1.0-smoothstep(.065,.27,dt)
        var origin: Vector3=ground_point(final_center)
        make_knot(origin+Vector3.UP*.87,1.0,t,peak*.86)
        # A short cut-like bloom rises from the same terminal point, no added target.
        for i in range(6):
            var a: float=TAU*float(i)/6.0+.28
            var d:=Vector3(cos(a),0,sin(a))
            var pts:=PackedVector3Array()
            for j in range(14):
                var v: float=float(j)/13.0
                pts.append(origin+d*(.13+v*(.65+2.35*smoothstep(0.0,.17,dt)))+Vector3.UP*(.56+sin(v*PI)*(.62+.22*float(i%2))+.7*v*(1.0-u)))
            ribbon(pts,.37*(1.0-u)+.055,CREAM if i%3==0 else ICE,peak*.94)
        var spine:=PackedVector3Array([origin+Vector3.UP*.12,origin+Vector3.UP*(1.08+.7*u),origin+Vector3.UP*(2.28+.45*u)+Vector3(.10,0,.10)])
        ribbon(spine,.36,AMBER,peak*.70)
        # Broken feathered arcs on the actual X/Z plane, inside radius, never a rune wheel.
        var radius: float=area_r*(.20+.80*(1.0-pow(1.0-u,3.1)))
        var fade: float=1.0-smoothstep(.035,.48,dt)
        for i in range(5):
            var pts:=PackedVector3Array()
            for j in range(18):
                var a: float=TAU*float(i)/5.0+.17+float(j)/17.0*1.05
                var rr: float=radius*(.87+.035*sin(a*7.0))
                pts.append(origin+Vector3(cos(a)*rr,.035+sin(float(j)/17.0*PI)*.16*(1.0-u),sin(a)*rr))
            ribbon(pts,.20+.20*(1.0-u),ICE,fade*.83)
        for i in range(10):
            var a: float=TAU*float(i)/10.0+.36
            var d:=Vector3(cos(a),0,sin(a))
            var h: float=.14+sin(u*PI)*(.24+.20*float(i%3))
            var p: Vector3=origin+d*radius*.71+Vector3.UP*h
            ribbon(PackedVector3Array([p-d*(.20+.35*(1.0-u)),p]),.075,AMBER if i%4==0 else CREAM,fade*.75)
    elif t>=closure+.48 and not r6_done:
        r6_done=true
        beat("DONE",t)
        for key in ["GATHER","DEPLOY","STAGE","COMMAND","CONVERGE","KNOT","CLOSURE","FADE","DONE"]:
            if not r6_steps.has(key):
                push_error("F10_R6_MISSING_BEAT "+key); get_tree().quit(1); return
        if max_active!=36 or not last_command_seen or not release_seen or not idle_seen:
            push_error("F10_R6_COUNT_OR_ACTOR"); get_tree().quit(1); return
        if float(r6_steps["COMMAND"])<command or float(r6_steps["CLOSURE"])<closure:
            push_error("F10_R6_CLOCK_EARLY"); get_tree().quit(1); return
        print("F10_R6_RECEIPT case=",case_name," max_visible=36 beats=9 true_mesh_3d=true ground_anchors=UNCHANGED clock=UNCHANGED source=FIXTURE_ONLY production=HOLD")
    if ribbon_open:
        ribbons3.surface_end()

func make_knot(p: Vector3,density: float,t: float,alpha: float) -> void:
    for i in range(3):
        var pts:=PackedVector3Array()
        for j in range(23):
            var u: float=float(j)/22.0
            var a: float=TAU*(.83*u+float(i)/3.0)+t*9.0
            var radius: float=(.38+.55*density)*(1.0-u)
            pts.append(p+Vector3(cos(a)*radius,sin(a*.77)*radius*.85,sin(a)*radius))
        ribbon(pts,.18+.19*density,[ICE,MINT,CREAM][i],alpha*(.45+.55*density))

func ribbon(pts: PackedVector3Array,width: float,tint: Color,alpha: float) -> void:
    if pts.size()<2 or alpha<.008:
        return
    if not ribbon_open:
        ribbons3.surface_begin(Mesh.PRIMITIVE_TRIANGLES,ribbon_mat)
        ribbon_open=true
    var left:=PackedVector3Array()
    var right:=PackedVector3Array()
    for j in range(pts.size()):
        var u: float=float(j)/float(pts.size()-1)
        var tangent: Vector3=(pts[mini(j+1,pts.size()-1)]-pts[maxi(0,j-1)]).normalized()
        var n: Vector3=tangent.cross(cam3.global_basis.z).normalized()
        if n.length_squared()<.001:
            n=cam3.global_basis.x
        var w: float=width*.5*(.15+.85*pow(maxf(0.0,sin(PI*u)),.55))
        left.append(pts[j]+n*w)
        right.append(pts[j]-n*w)
    for j in range(pts.size()-1):
        var u0: float=float(j)/float(pts.size()-1)
        var u1: float=float(j+1)/float(pts.size()-1)
        ribbon_vertex(left[j],Vector2(u0,0),tint,alpha)
        ribbon_vertex(right[j],Vector2(u0,1),tint,alpha)
        ribbon_vertex(right[j+1],Vector2(u1,1),tint,alpha)
        ribbon_vertex(left[j],Vector2(u0,0),tint,alpha)
        ribbon_vertex(right[j+1],Vector2(u1,1),tint,alpha)
        ribbon_vertex(left[j+1],Vector2(u1,0),tint,alpha)

func ribbon_vertex(p: Vector3,uv: Vector2,tint: Color,alpha: float) -> void:
    ribbons3.surface_set_color(Color(tint.r,tint.g,tint.b,alpha))
    ribbons3.surface_set_uv(uv)
    ribbons3.surface_add_vertex(p)
