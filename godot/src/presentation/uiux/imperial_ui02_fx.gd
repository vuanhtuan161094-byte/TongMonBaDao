extends Control
## Source-derived non-combat UI, worksite and environmental FX.
## No simulation mutation. Loop callers must provide real activity/anchor; bursts must
## be called by an accepted receipt or real completion. No default autoplay.
const ROOT := "res://art/uiux/imperial_ui02/"
const QUALITY := preload("res://src/presentation/uiux/sect_quality_visual_v1.gd")
const FLOW := preload("res://src/presentation/uiux/shaders/imperial_ui02_flow.gdshader")
const BURSTS := ["gold_wisp","pill_completion","harvest","reward","upgrade","achievement","profession_harvest","profession_pill","profession_forge"]
const LOOPS := ["selection_ring","formation","jade_flow","alchemy","forge","mine","petals","clouds","mountain_mist","water_reflection"]
var loop_mode := ""
var burst_mode := ""
var running := false
var burst_time := 0.0
var elapsed := 0.0
var frame_time := 0.0
var reduced_motion := false
var _textures: Dictionary = {}
var _flow_rect: TextureRect
var _flow_mat: ShaderMaterial

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_process(false)
    _flow_rect = TextureRect.new()
    _flow_rect.name = "PaintedFlowLayer"
    _flow_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _flow_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    _flow_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    _flow_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _flow_mat = ShaderMaterial.new()
    _flow_mat.shader = FLOW
    _flow_rect.material = _flow_mat
    _flow_rect.hide()
    add_child(_flow_rect)

func _tex(id: String) -> Texture2D:
    if not _textures.has(id):
        var path := ROOT+id+".png"
        _textures[id] = load(path) as Texture2D if ResourceLoader.exists(path) else null
    return _textures[id] as Texture2D

func set_context(kind: String, active: bool) -> void:
    var motion_changed := reduced_motion != QUALITY.reduced_motion
    reduced_motion = QUALITY.reduced_motion
    var valid := active and kind in LOOPS and QUALITY.effects_enabled
    if loop_mode == (kind if valid else "") and running == valid and not motion_changed:
        return
    loop_mode = kind if valid else ""
    running = valid
    elapsed = 0.0
    _configure_flow()
    set_process(running or burst_time > 0.0)
    queue_redraw()

func play(kind: String) -> void:
    if kind not in BURSTS or not QUALITY.effects_enabled:
        return
    reduced_motion = QUALITY.reduced_motion
    burst_mode = kind
    burst_time = 1.6
    set_process(true)
    queue_redraw()

func _configure_flow() -> void:
    if _flow_rect == null:
        return
    var key := ""
    var mode := 0
    match loop_mode:
        "jade_flow": key = "vfx/jade_flow"
        "mountain_mist":
            key = "vfx/mountain_mist"
            mode = 1
        "water_reflection":
            key = "vfx/water_reflection"
            mode = 2
    _flow_rect.texture = _tex(key) if not key.is_empty() else null
    _flow_rect.visible = running and _flow_rect.texture != null
    _flow_mat.set_shader_parameter("motion_mode",mode)
    _flow_mat.set_shader_parameter("opacity",0.70 if mode == 1 else 0.82)
    _flow_mat.set_shader_parameter("amplitude",0.0 if reduced_motion else 0.009)

func _process(delta: float) -> void:
    if not QUALITY.effects_enabled:
        running = false
        burst_time = 0.0
        if _flow_rect != null:
            _flow_rect.hide()
        set_process(false)
        queue_redraw()
        return
    var was_burst: bool = burst_time > 0.0
    burst_time = maxf(0.0,burst_time-delta)
    var motion_changed: bool = reduced_motion != QUALITY.reduced_motion
    if motion_changed:
        reduced_motion = QUALITY.reduced_motion
        elapsed = 0.0
        _configure_flow()
        if _flow_mat != null:
            _flow_mat.set_shader_parameter("phase",0.0)
        queue_redraw()
    if not is_visible_in_tree():
        # Age real receipts even while hidden, but do not advance or repaint
        # hidden loop animation. A hidden receipt must not replay on reopen.
        if was_burst and burst_time <= 0.0:
            queue_redraw()
        if not running and burst_time <= 0.0:
            set_process(false)
        return
    # Reduced-mode loops are static. Only a real in-flight receipt needs
    # animated fading; retain quality polling and expiry without redraw spam.
    if not reduced_motion:
        elapsed = fmod(elapsed+delta,120.0)
    if not reduced_motion or burst_time > 0.0:
        frame_time += delta
        if frame_time >= 1.0/30.0:
            frame_time = 0.0
            if _flow_rect != null and _flow_rect.visible:
                _flow_mat.set_shader_parameter("phase",0.0 if reduced_motion else elapsed)
            queue_redraw()
    if was_burst and burst_time <= 0.0:
        queue_redraw()
    if not running and burst_time <= 0.0:
        set_process(false)
        queue_redraw()

func _paint(id: String, center: Vector2, extent: Vector2, opacity: float, angle: float = 0.0) -> void:
    var texture := _tex(id)
    if texture == null or opacity <= 0.0:
        return
    var ratio := minf(extent.x/maxf(1.0,texture.get_width()),extent.y/maxf(1.0,texture.get_height()))
    var rect_size := texture.get_size()*ratio
    draw_set_transform(center,angle,Vector2.ONE)
    draw_texture_rect(texture,Rect2(-rect_size*0.5,rect_size),false,Color(1,1,1,clampf(opacity,0.0,1.0)))
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)

func _sparks(center: Vector2, radius: float, count: int, speed: float, opacity: float) -> void:
    for i in range(count):
        var phase := fmod((0.0 if reduced_motion else elapsed)*speed+float(i)/float(count),1.0)
        var a := float(i)*2.399963
        var p := center + Vector2(cos(a)*phase,-0.45-0.80*phase+0.18*sin(a))*radius
        var d := maxf(5.0,radius*(0.10+0.10*(1.0-phase)))
        _paint("layers/gold_spark",p,Vector2(d,d),opacity*sin(phase*PI))

func _draw() -> void:
    if size.x < 4.0 or size.y < 4.0:
        return
    var c := size*0.5
    var u := minf(size.x,size.y)
    var t := 0.0 if reduced_motion else elapsed
    if running:
        match loop_mode:
            "selection_ring":
                _paint("vfx/selection_ring",c,Vector2(u,u)*(0.93+0.03*sin(t*2.0)),0.78,0.035*sin(t*0.9))
            "formation":
                # Keep the perspective formation and columns upright; animate its halo, not the whole painted tableau.
                _paint("vfx/formation",c,Vector2(u,u),0.78+0.12*sin(t*1.4))
                _sparks(c+Vector2(0,u*0.12),u*0.36,6,0.26,0.60)
            "jade_flow","mountain_mist","water_reflection":
                pass # independent shader layer, not a flattened screenshot animation
            "alchemy":
                for i in range(3):
                    var p := fmod(t*0.31+float(i)/3.0,1.0)
                    _paint("layers/alchemy_smoke",c+Vector2(sin(p*TAU+i)*u*0.07,u*(0.23-p*0.50)),Vector2(u,u)*(0.48+0.25*p),0.64*sin(p*PI))
                _sparks(c+Vector2(0,u*0.30),u*0.25,5,0.46,0.55)
            "forge":
                # Fixed real forge scene; independent sparks at caller-supplied anchor, no swinging baked illustration.
                _sparks(c+Vector2(0,u*0.22),u*0.54,9,0.84,0.86)
            "mine":
                _paint("vfx/jade_flow",c+Vector2(0,u*0.08),Vector2(u,u)*0.65,0.44+0.13*sin(t*2.0))
                _sparks(c+Vector2(0,u*0.20),u*0.36,5,0.42,0.65)
            "petals":
                for i in range(8):
                    var p := fmod(t*(0.11+float(i%3)*0.015)+float(i)/8.0,1.0)
                    var xy := Vector2(fmod(float(i)*0.379+p*0.36,1.0)*size.x,size.y*p)
                    var d := u*(0.045+float(i%3)*0.025)
                    _paint("layers/petal_"+["a","b","c"][i%3],xy,Vector2(d,d),0.85*sin(p*PI),t*0.7+float(i))
            "clouds":
                for i in range(2):
                    var p := fmod(t*0.032+float(i)*0.5,1.0)
                    _paint("vfx/clouds",Vector2(size.x*(p*1.2-0.10),c.y+float(i)*u*0.12),Vector2(u,u)*0.85,0.58*sin(p*PI))
    if burst_time <= 0.0:
        return
    var p := 1.0-burst_time/1.6
    var fade := sin(p*PI)
    # IR03–05 candidate choreography. Existing independently painted layers,
    # bounded to the caller's portrait stage. No gameplay or stock inference.
    # Reduced motion keeps the painted arrangement still and only fades.
    if burst_mode in ["profession_harvest","profession_pill","profession_forge"]:
        var phase := 0.55 if reduced_motion else p
        var rise := smoothstep(0.0,0.45,p)*(1.0-smoothstep(0.55,1.0,p))
        var tail := smoothstep(0.18,0.5,p)*(1.0-smoothstep(0.65,1.0,p))
        var center_fx := c+Vector2(0,-u*0.14*phase)
        match burst_mode:
            "profession_harvest":
                _paint("vfx/jade_flow",center_fx,Vector2.ONE*u*(0.76+0.17*phase),rise*0.75)
                _paint("resources/herb",center_fx,Vector2.ONE*u*0.43,rise*0.90)
                for i in range(6):
                    var angle := float(i)*TAU/6.0
                    var offset := Vector2(cos(angle)*0.36,sin(angle)*0.23-0.20)*u*phase
                    _paint("layers/petal_"+["a","b","c"][i%3],center_fx+offset,Vector2.ONE*u*0.12,tail*0.9,angle+phase)
            "profession_pill":
                _paint("layers/alchemy_smoke",center_fx+Vector2(0,u*0.10),Vector2.ONE*u*(0.75+0.18*phase),tail*0.56)
                _paint("vfx/pill_completion_composite",center_fx,Vector2.ONE*u*(0.66+0.12*phase),rise*0.96)
                _paint("vfx/gold_wisp",center_fx,Vector2.ONE*u*0.85,fade*0.66)
            "profession_forge":
                _paint("vfx/gold_wisp",center_fx,Vector2.ONE*u*(0.72+0.19*phase),rise*0.80)
                for i in range(10):
                    var angle := -PI*float(i)/9.0
                    var offset := Vector2(cos(angle)*0.47,sin(angle)*0.44)*u*phase
                    _paint("layers/gold_spark",center_fx+offset,Vector2.ONE*u*(0.15-0.06*phase),tail*0.97,angle)
        return
    var center := c+Vector2(0,-u*0.19*p)
    var icon := ""
    match burst_mode:
        "gold_wisp": icon = "vfx/gold_wisp"
        "pill_completion": icon = "vfx/pill_completion_composite"
        "harvest": icon = "resources/cargo"
        "reward": icon = "resources/cargo"
        "upgrade": icon = "vfx/upgrade_composite"
        "achievement": icon = "vfx/achievement_composite"
    if not icon.is_empty():
        _paint(icon,center,Vector2(u,u)*(0.52+0.31*p),fade*0.90)
    _paint("vfx/gold_wisp",center,Vector2(u,u)*(0.75+0.16*p),fade*0.53)
    if burst_mode == "reward" or burst_mode == "harvest":
        # Generic gold receipt flourish only; never infer a specific earned material from artwork.
        for i in range(5):
            var a := float(i)*TAU/5.0
            _paint("layers/gold_spark",center+Vector2(cos(a),sin(a))*u*p*0.39,Vector2(u,u)*0.17,fade)
