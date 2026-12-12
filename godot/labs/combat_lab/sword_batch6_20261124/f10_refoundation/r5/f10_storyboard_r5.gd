extends "res://labs/combat_lab/sword_batch6_20261124/f10_refoundation/f10_review.gd"
## R5: isolated ordinary Thần G1 artwork candidate. Inherited geometry, actor, and clock.
## No R4 artwork is displayed. No actual combat hit, movement, or Save authority.
const ART := "res://labs/combat_lab/sword_batch6_20261124/f10_refoundation/r5_art/"
const R5 := "res://labs/combat_lab/sword_batch6_20261124/f10_refoundation/r5/"
var painted: Dictionary = {}
var gather_front: Sprite2D
var knot_front: Sprite2D
var arrived_count := 0
var r5_steps: Dictionary = {}
var r5_done := false

func _ready() -> void:
    var requested: String=OS.get_environment("TMB_F10_CASE")
    if requested not in ["S_CLEAN","S_CLEAN_LIGHT"]:
        push_error("F10_R5_ONLY_ORDINARY_S_G1"); get_tree().quit(1); return
    for name in ["sword","trail","gather","knot","impact","wave"]:
        var texture := load(ART+"r5_"+str(name)+".png") as Texture2D
        if texture==null:
            push_error("F10_R5_PAINT_SOURCE_MISSING "+str(name)); get_tree().quit(1); return
        painted[name]=texture
    gather_front=new_qi_sprite("GatherBrush","gather",9)
    knot_front=new_qi_sprite("ArrivedEnergyKnot","knot",9)
    # The base creates the real existing AS48_RIGHT actor and exact fixture route.
    # Its material hooks are overridden below, before any ordinary blade is drawn.
    super._ready()
    if not ready_ok:
        return
    impact_fore.texture=painted["impact"] as Texture2D
    if groups!=12 or tier!=2 or mode!="circle" or speed!=1.0 or not clean_view:
        push_error("F10_R5_SCOPE_INVALID"); get_tree().quit(1); return
    print("F10_R5_READY case=",case_name," source=RGBA_BRUSH_6 sprite_pool=36 groups=12 clock=R2 mode=G1_CIRCLE no_gameplay=true")

func new_qi_sprite(node_name: String,asset: String,z: int) -> Sprite2D:
    var sprite:=Sprite2D.new()
    sprite.name=node_name
    sprite.texture=painted[asset] as Texture2D
    sprite.z_index=z
    sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    sprite.visible=false
    add_child(sprite)
    return sprite

func make_energy_material(file: String,light_bg: bool) -> ShaderMaterial:
    var shader_file: String="r5_body.gdshader" if file=="ethereal_body.gdshader" else "r5_emission.gdshader"
    var shader := load(R5+shader_file) as Shader
    if shader==null:
        push_error("F10_R5_SHADER_MISSING "+shader_file)
        return null
    var mat:=ShaderMaterial.new()
    mat.shader=shader
    mat.set_shader_parameter("bright_scene",1.0 if light_bg else 0.0)
    mat.set_shader_parameter("phase_clock",0.0)
    return mat

func attach_energy_layers(blade: Sprite2D,_mask: Texture2D,mix_mat: ShaderMaterial,add_mat: ShaderMaterial) -> void:
    # Both passes use the new authored brush pixels, not the old SVG mask.
    # The inherited rare sprite is never made visible in this ordinary review.
    super.attach_energy_layers(blade,painted["sword"] as Texture2D,mix_mat,add_mat)

func blade_center(i: int,j: int,t: float) -> Vector2:
    var a: float=group_heading(i,t)
    var f:=Vector2.from_angle(a)
    var n:=f.orthogonal()
    var side: float=float(j-1)
    return group_position(i,t)+n*side*14.0-f*absf(side)*17.0+Vector2(0,-42)

func blade_scale() -> float:
    return 120.0/320.0

func brush_tint(alpha: float) -> Color:
    # Dark teal on light terrain, luminous jade on dark terrain.
    # Keep the authored transparent coverage, no white opaque fill.
    return Color(.36,.71,.76,clampf(alpha,0.0,1.0)) if bright else Color(1.0,1.0,1.0,clampf(alpha,0.0,1.0))

func mark_r5(name: String,t: float) -> void:
    if r5_steps.has(name):
        return
    r5_steps[name]=t
    print("F10_R5_BEAT case=",case_name," beat=",name," t=",t," visible=",active_count," staged=",stage_count," arrived=",arrived_count," source=FIXTURE_ONLY")

func render_frame(t: float) -> void:
    # No new scheduler or physics. Inherited R2 t=0 release, .75 command, 1.15 closure.
    for blade in blades:
        blade.visible=false
    giant.visible=false
    gather_front.visible=false
    knot_front.visible=false
    impact_fore.visible=false
    active_count=0
    stage_count=0
    arrived_count=0
    for m in mobs:
        m.modulate=Color.WHITE
    animate_actor(t)
    if t<0.0:
        var q: float=clampf((t+prep)/prep,0.0,1.0)
        if q>0.0:
            mark_r5("GATHER",t)
            var hand: Vector2=cue_anchor
            var blade_tip: Vector2=equipped.to_global(tip+equipped.offset)
            gather_front.position=hand.lerp(blade_tip,.27)
            gather_front.rotation=lerpf(-.65,.23,q)
            gather_front.scale=Vector2.ONE*lerpf(1.02,.53,q)
            gather_front.modulate=brush_tint(smoothstep(0.0,.20,q)*.93)
            gather_front.visible=true
            knot_front.position=blade_tip
            knot_front.scale=Vector2.ONE*lerpf(.13,.33,q)
            knot_front.modulate=brush_tint(q*q*.94)
            knot_front.visible=q>.16
        return
    if t<closure:
        for i in range(groups):
            if t>=arrivals[i] and t<command:
                stage_count+=1
            if t>=command+inbound[i]:
                arrived_count+=1
                continue
            # Formation position remains exactly the paid route. All 36 begin at t=0.
            # Only presentation opacity is ramped as the shared-origin shapes separate.
            var reveal: float=lerpf(.10,1.0,smoothstep(.025,.215,t))
            # Alpha only: damp shared-origin overlap without hiding or delaying any released lane.
            var approach: float=0.0
            if t>=command:
                approach=clampf((t-command)/maxf(.001,inbound[i]),0.0,1.0)
            var alpha: float=reveal*lerpf(1.0,.55,smoothstep(.76,1.0,approach))
            for j in range(3):
                var blade: Sprite2D=blades[i*3+j]
                var central: bool=j==1
                blade.position=blade_center(i,j,t)
                blade.rotation=group_heading(i,t)
                blade.scale=Vector2.ONE*blade_scale()*(1.0 if central else .72)*lerpf(1.0,.68,approach*approach*approach)
                blade.modulate=Color(1,1,1,alpha*(1.0 if central else .78))
                blade.visible=true
                active_count+=1
        max_active=maxi(max_active,active_count)
        if t<command:
            mark_r5("STAGE" if stage_count==groups else "DEPLOY",t)
        else:
            mark_r5("COMMAND",t)
            if t>=command+.05:
                mark_r5("CONVERGE",t)
            if arrived_count>0:
                mark_r5("KNOT",t)
                var density: float=float(arrived_count)/float(groups)
                knot_front.position=final_center+Vector2(0,-42)
                knot_front.scale=Vector2.ONE*(.35+.65*sqrt(density))
                knot_front.rotation=.22*sin((t-command)*12.0)
                knot_front.modulate=brush_tint(.48+.50*density)
                knot_front.visible=true
            if t<command+.09:
                var q: float=clampf((t-command)/.09,0.0,1.0)
                gather_front.position=cue_anchor
                gather_front.scale=Vector2.ONE*(.27+.35*q)
                gather_front.rotation=.3+q*.65
                gather_front.modulate=brush_tint(.82*(1.0-q))
                gather_front.visible=true
        return
    if t<closure+.48:
        arrived_count=groups
        var dt: float=t-closure
        var u: float=clampf(dt/.48,0.0,1.0)
        mark_r5("CLOSURE",t)
        if dt>.12:
            mark_r5("FADE",t)
        # Terminal effect is only a ground-shape fixture; no fake damage numbers or hit receipt.
        # Peak is at the authorized closure, followed by purely cosmetic decay.
        var burst: float=1.0-smoothstep(.08,.36,dt)
        impact_fore.position=final_center+Vector2(0,-42)
        impact_fore.scale=Vector2.ONE*(.83+.51*smoothstep(0.0,.13,dt))
        impact_fore.modulate=brush_tint(burst*.96)
        impact_fore.visible=burst>.015
        knot_front.position=impact_fore.position
        knot_front.rotation=.13
        knot_front.scale=Vector2.ONE*(.48+.18*u)
        knot_front.modulate=brush_tint((1.0-smoothstep(0.0,.18,dt))*.76)
        knot_front.visible=dt<.18
        return
    if not r5_done:
        r5_done=true
        mark_r5("DONE",t)
        for beat in ["GATHER","DEPLOY","STAGE","COMMAND","CONVERGE","KNOT","CLOSURE","FADE","DONE"]:
            if not r5_steps.has(beat):
                push_error("F10_R5_MISSING_BEAT "+beat); get_tree().quit(1); return
        if max_active!=36 or not release_seen or not idle_seen or not last_command_seen or pose_count.size()<6:
            push_error("F10_R5_COUNT_OR_ACTOR_INVALID"); get_tree().quit(1); return
        if float(r5_steps["COMMAND"])<command or float(r5_steps["CLOSURE"])<closure:
            push_error("F10_R5_CLOCK_EARLY"); get_tree().quit(1); return
        print("F10_R5_RECEIPT case=",case_name," max_visible=",max_active," distinct_actor_cels=",pose_count.size()," beats=",r5_steps.size()," clock=UNCHANGED source=FIXTURE_ONLY production=HOLD")

func paint_at(asset: String,p: Vector2,size: Vector2,angle: float,alpha: float) -> void:
    if alpha<.005 or size.x<1.0 or size.y<1.0:
        return
    draw_set_transform(p,angle,Vector2.ONE)
    draw_texture_rect(painted[asset] as Texture2D,Rect2(-size*.5,size),false,brush_tint(alpha))
    draw_set_transform(Vector2.ZERO)

func paint_ribbon(rear: Vector2,head: Vector2,thickness: float,alpha: float) -> void:
    var d: Vector2=head-rear
    if d.length()<3.0:
        return
    # Independent authored liquid brush ribbon, tangent to the actual route.
    paint_at("trail",(rear+head)*.5,Vector2(d.length(),thickness),d.angle(),alpha)

func _draw() -> void:
    var ground:=Color("30474b") if not bright else Color("b5c7b1")
    draw_rect(Rect2(0,0,1280,720),ground)
    # Neutral textured review ground, not a new production map or screenshot composite.
    for i in range(96):
        var x: float=fmod(float(i*157+31),1260.0)
        var y: float=fmod(float(i*89+29),710.0)
        var len: float=10.0+float(i%9)*3.5
        draw_line(Vector2(x,y),Vector2(x+len,y+float(i%3)-1.0),Color(.07,.15,.17,.10) if bright else Color(.62,.81,.77,.065),1.0,true)
    if not ready_ok:
        return
    for m in mobs:
        draw_set_transform(m.position,0.0,Vector2(1,.31))
        draw_circle(Vector2.ZERO,30,Color(0,0,0,.19))
    draw_set_transform(actor.position,0.0,Vector2(1,.31))
    draw_circle(Vector2.ZERO,30,Color(0,0,0,.21))
    draw_set_transform(Vector2.ZERO)
    var t: float=phase_time
    if t<0.0:
        var q: float=clampf((t+prep)/prep,0.0,1.0)
        var hand: Vector2=cue_anchor
        var blade_tip: Vector2=equipped.to_global(tip+equipped.offset)
        paint_at("gather",hand+Vector2(-18,15),Vector2(236,146)*lerpf(1.0,.69,q),-.32+q*.40,smoothstep(0.0,.18,q)*.73)
        paint_ribbon(hand,blade_tip,35.0,q*.90)
        return
    if t<closure:
        if t<.175:
            # One broader origin brush while all lanes remain released.
            var q: float=clampf(t/.175,0.0,1.0)
            var f: Vector2=(aim-ORIGIN).normalized()
            paint_ribbon(ORIGIN+Vector2(0,-42)-f*15.0,ORIGIN+Vector2(0,-42)+f*(35.0+115.0*q),62.0,(1.0-q)*.88)
        for i in range(groups):
            if t>=command+inbound[i]:
                continue
            var center: Vector2=group_position(i,t)+Vector2(0,-42)
            var angle: float=group_heading(i,t)
            var f:=Vector2.from_angle(angle)
            if t<command and t>=arrivals[i]:
                # Stationary staged blades. A short living current instead of a mechanical ring.
                var breathe: float=.78+.22*sin(t*12.0+float(i)*.71)
                paint_ribbon(center-f*78.0,center-f*17.0,29.0,.38*breathe)
            elif t>=.035:
                var leg: float=0.0 if t<command else command
                var previous: Vector2=group_position(i,maxf(leg,t-.07))+Vector2(0,-42)
                var head: Vector2=center-f*14.0
                var rear: Vector2=previous-f*43.0
                var length: float=minf((head-rear).length(),124.0)
                var tangent: Vector2=(head-rear).normalized()
                var a: float=.83*smoothstep(.055,.23,t)
                if t>=command:
                    a*=lerpf(1.0,.54,smoothstep(.66,1.0,clampf((t-command)/maxf(.001,inbound[i]),0.0,1.0)))
                paint_ribbon(head-tangent*length,head,39.0,a)
        if t>=command:
            # One soft, inward drawing current at the actual selected center, not a rotating wheel.
            var f: float=clampf((t-command)/(closure-command),0.0,1.0)
            paint_at("wave",final_center,Vector2(area_r*PX*1.35,area_r*PX*Y_RATIO*1.35)*lerpf(.96,.26,f),0.0,.30*(1.0-f))
        return
    if t<closure+.48:
        var dt: float=t-closure
        var u: float=clampf(dt/.48,0.0,1.0)
        # Feathered authored qi waves remain within the selected circle. No hard rune ring.
        var radius: float=area_r*PX*(.20+.80*(1.0-pow(1.0-u,3.1)))
        var opacity: float=1.0-smoothstep(.04,.48,dt)
        paint_at("wave",final_center,Vector2(radius*2.0,radius*2.0*Y_RATIO),0.0,opacity*.98)
        paint_at("wave",final_center,Vector2(radius*1.24,radius*1.24*Y_RATIO),.0,opacity*.63)
        # Distinct fading brush fragments, no persistent damage field.
        for i in range(9):
            var a: float=TAU*float(i)/9.0+.17
            var d:=Vector2(cos(a),sin(a)*Y_RATIO)
            var p: Vector2=final_center+d*radius*.73+Vector2(0,-18.0*(1.0-u))
            paint_ribbon(p-d*(30.0*(1.0-u)+8.0),p,15.0,opacity*.68)
