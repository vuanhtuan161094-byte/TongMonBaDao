extends Node2D
## Native R1 only: retained child layers using verified source geometry, not
## speculative placement or any weather/gameplay authority.
const SPACE = preload("res://src/presentation/p3/map01_imperial_space.gd")
const FX = preload("res://src/presentation/uiux/imperial_ui02_fx.gd")
const QUALITY = preload("res://src/presentation/uiux/sect_quality_visual_v1.gd")
const LIVING_SKY = preload("res://src/presentation/uiux/shaders/imperial_living_sky_v1.gdshader")
const LIVING_WATER = preload("res://src/presentation/uiux/shaders/imperial_living_water_v1.gdshader")
const PREMIUM_WATER = preload("res://src/presentation/uiux/shaders/tsm05_celestial_water.gdshader")
const LIVING_ROAD = preload("res://src/presentation/uiux/shaders/imperial_living_road_v2.gdshader")
const WATER_PATH := "res://art/uiux/imperial_ui02/vfx/water_reflection.png"
const PETAL_POOL := 4
# At 12% core overview CI348 repeatedly paid the native terrain redraw
# cost for subpixel atmospheric motion. Keep baked R1 art at overview.
const DETAIL_FX_MIN_ZOOM := 0.18
var _space: SPACE
var _petals: Array[Control] = []
var _ridges: Array[Dictionary] = []
var _water: Array[Dictionary] = []
var _clock := 0.0
var _enabled_last := false
var _reduced_last := false
# Presentation-local cycle only; no Save or canonical economy clock changes.
# Default starts at a bright clear day. Preview is an explicit test seam,
# not a second map or gameplay state machine.
var _weather_clock := 0.0
var _weather_preview := -1.0
var _weather_surface: ColorRect
var _weather_material: ShaderMaterial
var _weather_last: Dictionary = {}
var _weather_anim := 0.0
var _weather_preset := 0
var _weather_panel: PanelContainer
var _weather_select: OptionButton
var _weather_label: Label
var _road_patches: Array[Dictionary] = []
var _wetness := 0.0
var _snow_cover := 0.0
var _night_lights: Array[Sprite2D] = []
var _night_fireflies: Array[Sprite2D] = []
var _ambient_audio: Array[AudioStreamPlayer] = []
var _audio_enabled := false
var _glow_texture: Texture2D
var _premium_atmosphere := false
var _storm_wait := 1.7
var _bolt_age := 99.0
var _lightning := 0.0
var _lightning_side := 0.5
var _strike_count := 0
var _thunder_wait := -1.0
var _thunder_count := 0
var _thunder_player: AudioStreamPlayer
var _storm_rng := RandomNumberGenerator.new()

# One original, finite rumble sample; no external recording or loop.
func _thunder_sample() -> AudioStreamWAV:
    var rate := 22050
    var count := rate*4
    var bytes := PackedByteArray()
    bytes.resize(count*2)
    var rng := RandomNumberGenerator.new()
    rng.seed=260517
    var bass := 0.0
    var rumble := 0.0
    for i in range(count):
        var t := float(i)/float(rate)
        var white := rng.randf_range(-1.0,1.0)
        bass=lerpf(bass,white,0.014)
        rumble=lerpf(rumble,white,0.085)
        var attack := smoothstep(0.0,0.07,t)
        var tail := exp(-t*1.35)*(1.0-smoothstep(3.1,4.0,t))
        var crack := rumble*exp(-t*9.0)*0.28
        var low := bass*1.9+sin(t*TAU*43.0)*0.09
        var wave := (low*(0.75+0.25*sin(t*4.7))+crack)*attack*tail
        bytes.encode_s16(i*2,roundi(clampf(wave,-0.64,0.64)*32767.0))
    var clip := AudioStreamWAV.new()
    clip.format=AudioStreamWAV.FORMAT_16_BITS
    clip.mix_rate=rate
    clip.data=bytes
    return clip

func _sync_storm(delta: float, strength: float) -> void:
    _lightning=0.0
    if not _premium_atmosphere or strength<0.55 or QUALITY.reduced_motion:
        _storm_wait=1.7
        _bolt_age=99.0
        _thunder_wait=-1.0
        if is_instance_valid(_thunder_player):
            _thunder_player.stop()
        return
    _storm_wait-=maxf(delta,0.0)
    _bolt_age+=maxf(delta,0.0)
    if _storm_wait<=0.0:
        _bolt_age=0.0
        _strike_count+=1
        _lightning_side=_storm_rng.randf_range(0.22,0.78)
        _storm_wait=_storm_rng.randf_range(8.0,14.0)
        _thunder_wait=_storm_rng.randf_range(0.8,1.6)
    # Single soft flash, no rapid flicker. Reduced-motion disables both
    # the bolt and flash; thunder follows the existing audio opt-in.
    _lightning=(1.0-smoothstep(0.05,0.48,_bolt_age))*strength*0.78
    if _thunder_wait>=0.0:
        _thunder_wait-=maxf(delta,0.0)
        if _thunder_wait<=0.0:
            _thunder_wait=-1.0
            if _audio_enabled and is_instance_valid(_thunder_player):
                _thunder_player.play()
                _thunder_count+=1


func enable_premium_atmosphere(reflection: Texture2D, noise: Texture2D, origin: Vector2, span: Vector2) -> void:
    _premium_atmosphere=true
    _storm_rng.seed=260525
    _weather_material.set_shader_parameter("precipitation_only",true)
    for row: Dictionary in _water:
        var mat: ShaderMaterial=row["material"]
        mat.shader=PREMIUM_WATER
        mat.set_shader_parameter("reflection_art",reflection)
        mat.set_shader_parameter("optical_noise",noise)
        mat.set_shader_parameter("atlas_origin",origin)
        mat.set_shader_parameter("atlas_span",span)


func _configure_night_life() -> void:
    var gradient := Gradient.new()
    gradient.set_color(0,Color(1,1,1,0.94))
    gradient.set_color(1,Color(1,1,1,0))
    gradient.add_point(0.26,Color(1,1,1,0.42))
    var texture := GradientTexture2D.new()
    texture.gradient = gradient
    texture.width = 64
    texture.height = 64
    texture.fill = GradientTexture2D.FILL_RADIAL
    texture.fill_from = Vector2(0.5,0.5)
    texture.fill_to = Vector2(1.0,0.5)
    _glow_texture=texture
    for i in range(16):
        var light := Sprite2D.new()
        light.texture=_glow_texture
        var mat := CanvasItemMaterial.new()
        mat.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
        light.material=mat
        add_child(light,true)
        light.hide()
        _night_lights.append(light)
    for i in range(12):
        var mote := Sprite2D.new()
        mote.texture=_glow_texture
        add_child(mote,true)
        mote.hide()
        _night_fireflies.append(mote)

func _sync_night_life(view: Rect2, zoom: float) -> void:
    var night := 1.0-float(_weather_last.get("daylight",1.0))
    var visible_lamps := 0
    if night>0.15:
        for anchor: Dictionary in _space.imperial_fx_lanterns:
            var at: Vector2=anchor["center"]
            if not view.has_point(at):
                continue
            if visible_lamps>=_night_lights.size():
                break
            var node := _night_lights[visible_lamps]
            node.position=at
            node.scale=Vector2.ONE*(1.40 if _premium_atmosphere else 0.85)
            node.modulate=Color(1.0,0.60,0.22,night*(0.92 if _premium_atmosphere else 0.72))
            node.show()
            visible_lamps+=1
    for i in range(visible_lamps,_night_lights.size()):
        _night_lights[i].hide()
    var count := 0
    if night>0.45 and float(_weather_last.get("rain",0.0))<0.3 and float(_weather_last.get("snow",0.0))<0.3 and not QUALITY.reduced_motion:
        for anchor: Dictionary in _space.imperial_fx_blossoms:
            var bounds: Rect2=anchor["rect"]
            if not view.intersects(bounds):
                continue
            for j in range(3):
                if count>=_night_fireflies.size():
                    break
                var mote := _night_fireflies[count]
                var phase := _weather_anim*0.7+float(count)*2.39996
                mote.position=bounds.get_center()+Vector2(cos(phase)*bounds.size.x*0.26,sin(phase*0.77)*bounds.size.y*0.22)
                mote.scale=Vector2.ONE*clampf(0.10/maxf(zoom,0.18),0.16,0.45)
                mote.modulate=Color(0.86,1.0,0.38,night*(0.30+0.48*pow(0.5+0.5*sin(phase*2.1),2.0)))
                mote.show()
                count+=1
            if count>=_night_fireflies.size():
                break
    for i in range(count,_night_fireflies.size()):
        _night_fireflies[i].hide()

# Optional original synthetic ambience, not field-recorded sound. Generate
# three short bounded seamless-ish loops only on user opt-in. A Web browser
# can require the same click to unlock playback.
func _ambient_loop(kind: int) -> AudioStreamWAV:
    var rate := 12000
    var frames := rate*4
    var samples := PackedByteArray()
    samples.resize(frames*2)
    var rng := RandomNumberGenerator.new()
    rng.seed=27491+kind*129
    var slow := 0.0
    var medium := 0.0
    for i in range(frames):
        var white := rng.randf_range(-1.0,1.0)
        slow=lerpf(slow,white,0.009 if kind==0 else 0.024)
        medium=lerpf(medium,white,0.18)
        var t := float(i)/float(frames)
        var env := smoothstep(0.0,0.04,t)*(1.0-smoothstep(0.96,1.0,t))
        var value := slow*1.8 if kind==0 else (medium*0.38+white*0.14 if kind==1 else medium*(0.26+0.15*sin(t*TAU*3.0))+slow*0.8)
        samples.encode_s16(i*2,roundi(clampf(value*env,-0.75,0.75)*32767.0))
    var stream := AudioStreamWAV.new()
    stream.format=AudioStreamWAV.FORMAT_16_BITS
    stream.mix_rate=rate
    stream.stereo=false
    stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
    stream.loop_begin=0
    stream.loop_end=frames
    stream.data=samples
    return stream

func _set_ambient_audio(enabled: bool) -> void:
    _audio_enabled=enabled
    if enabled and not is_instance_valid(_thunder_player):
        _thunder_player=AudioStreamPlayer.new()
        _thunder_player.stream=_thunder_sample()
        _thunder_player.volume_db=-12.0
        add_child(_thunder_player)
    if not enabled and is_instance_valid(_thunder_player):
        _thunder_player.stop()
    if enabled and _ambient_audio.is_empty():
        for i in range(3):
            var player := AudioStreamPlayer.new()
            player.stream=_ambient_loop(i)
            player.volume_db=-70.0
            add_child(player)
            _ambient_audio.append(player)
    for player in _ambient_audio:
        if enabled and not player.playing:
            player.play()
        elif not enabled:
            player.stop()

func _mix_ambient(permitted: bool, water_visible: bool = false) -> void:
    if not _audio_enabled:
        return
    var gains := [float(_weather_last.get("wind",0.0))*0.10,float(_weather_last.get("rain",0.0))*0.15,0.085 if water_visible else 0.0]
    for i in range(_ambient_audio.size()):
        _ambient_audio[i].volume_db=linear_to_db(maxf(0.0001,float(gains[i]) if permitted else 0.0001))

const WEATHER_NAMES := ["Tự động","Bình minh","Trưa nắng","Hoàng hôn","Đêm trăng","Sương sớm","Mưa","Giông","Tuyết"]
const WEATHER_KEYS := ["daylight","warmth","overcast","mist","rain","snow","wind","sun_side","storm"]

func set_living_weather_preset(index: int) -> void:
    _weather_preset = clampi(index,0,WEATHER_NAMES.size()-1)
    _weather_preview = -1.0
    if is_instance_valid(_weather_select):
        _weather_select.select(_weather_preset)

func show_weather_review(enabled: bool = true) -> void:
    if is_instance_valid(_weather_panel):
        _weather_panel.visible = enabled

func _unhandled_key_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F7:
        if is_instance_valid(_weather_panel) and _weather_panel.is_inside_tree() and (get_parent() as Control).is_visible_in_tree():
            show_weather_review(not _weather_panel.visible)
            get_viewport().set_input_as_handled()

func _preset_weather(index: int) -> Dictionary:
    # Independent solar and precipitation states: no accidental rain at
    # dawn/sunset because unrelated clocks happen to have the same phase.
    var r := {"daylight":1.0,"warmth":0.08,"overcast":0.0,"mist":0.0,"rain":0.0,
        "snow":0.0,"wind":0.12,"sun_side":0.5,"storm":0.0,"label":WEATHER_NAMES[index]}
    match index:
        1:
            r.merge({"daylight":0.60,"warmth":0.92,"sun_side":0.05,"mist":0.18},true)
        3:
            r.merge({"daylight":0.68,"warmth":1.0,"sun_side":0.95},true)
        4:
            r.merge({"daylight":0.08,"warmth":0.0,"sun_side":0.75},true)
        5:
            r.merge({"daylight":0.72,"warmth":0.22,"mist":0.88,"overcast":0.22},true)
        6:
            r.merge({"daylight":0.78,"warmth":0.0,"rain":0.76,"overcast":0.78,"wind":0.42,"mist":0.20},true)
        7:
            r.merge({"daylight":0.60,"warmth":0.0,"rain":1.0,"overcast":1.0,"wind":0.92,"mist":0.35,"storm":1.0},true)
        8:
            r.merge({"daylight":0.88,"warmth":0.0,"snow":0.86,"overcast":0.55,"wind":0.25,"mist":0.24},true)
    return r

func _configure_review(host: Control) -> void:
    _weather_panel = PanelContainer.new()
    _weather_panel.name = "LivingWorldReview"
    _weather_panel.z_index = 6
    host.add_child(_weather_panel)
    # Right-hand lower map corner, below the onboarding card and away
    # from the district rail. Keep the host's existing modal clipping.
    _weather_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
    _weather_panel.offset_left = -208.0
    _weather_panel.offset_top = -190.0
    _weather_panel.offset_right = -16.0
    _weather_panel.offset_bottom = -16.0
    var box := VBoxContainer.new()
    _weather_panel.add_child(box)
    _weather_label = Label.new()
    _weather_label.text = "Môi trường · F7"
    box.add_child(_weather_label)
    _weather_select = OptionButton.new()
    _weather_select.name = "LivingWeatherSelect"
    _weather_select.custom_minimum_size = Vector2(168,34)
    for label: String in WEATHER_NAMES:
        _weather_select.add_item(label)
    _weather_select.item_selected.connect(set_living_weather_preset)
    box.add_child(_weather_select)
    var audio := CheckButton.new()
    audio.text="Âm thanh thử"
    audio.toggled.connect(_set_ambient_audio)
    box.add_child(audio)
    var quality := Button.new()
    quality.text="Hiệu ứng: "+QUALITY.mode_label()
    quality.pressed.connect(func():
        QUALITY.cycle_mode()
        quality.text="Hiệu ứng: "+QUALITY.mode_label()
    )
    box.add_child(quality)
    _weather_panel.hide()

func _register_road_patches(space: SPACE) -> void:
    # Small inset patches only, sampled against source surface and flatness.
    # Skip any projected feature/bridge occluder rectangle; never alter base art.
    var white_image := Image.create(2,2,false,Image.FORMAT_RGBA8)
    white_image.fill(Color.WHITE)
    var white_texture := ImageTexture.create_from_image(white_image)
    for row: Dictionary in space.roads:
        var raw: Array = row.get("rect",[])
        if raw.size()!=4:
            continue
        var rect := Rect2(float(raw[0]),float(raw[1]),float(raw[2]),float(raw[3])).grow(-0.6)
        if rect.size.x<1.2 or rect.size.y<1.2:
            continue
        var nx := maxi(1,ceili(rect.size.x/7.0))
        var ny := maxi(1,ceili(rect.size.y/7.0))
        for iy in range(ny):
            for ix in range(nx):
                if _road_patches.size()>=48:
                    return
                var step := rect.size/Vector2(nx,ny)
                var patch := Rect2(rect.position+Vector2(ix,iy)*step,step).grow(-0.12)
                if patch.size.x<=0.0 or patch.size.y<=0.0:
                    continue
                var points := PackedVector2Array()
                var z0 := space.height_at(patch.get_center())
                var safe := is_finite(z0) and space.source_surface(patch.get_center())=="road"
                for xy: Vector2 in [patch.position,Vector2(patch.end.x,patch.position.y),patch.end,Vector2(patch.position.x,patch.end.y)]:
                    var z := space.height_at(xy)
                    if not is_finite(z) or absf(z-z0)>0.30 or space.source_surface(xy)!="road":
                        safe = false
                        break
                    points.append(space.project_native(xy,z+0.025))
                if not safe or points.size()!=4:
                    continue
                var bounds := Rect2(points[0],Vector2.ZERO)
                for point: Vector2 in points:
                    bounds = bounds.expand(point)
                for feature: Dictionary in space.native_feature_rows.values():
                    var occupied: Rect2 = feature.get("rect",Rect2())
                    if occupied.intersects(bounds):
                        safe=false
                        break
                if not safe:
                    continue
                var node := Polygon2D.new()
                node.name = "LivingRoadSurface"
                node.polygon = points
                # Polygon2D UV requires a texture; one shared white pixel.
                node.texture = white_texture
                node.uv = PackedVector2Array([Vector2.ZERO,Vector2(2,0),Vector2(2,2),Vector2(0,2)])
                var mat := ShaderMaterial.new()
                mat.shader = LIVING_ROAD
                node.material = mat
                add_child(node,true)
                move_child(node,0)
                node.hide()
                _road_patches.append({"node":node,"material":mat,"rect":bounds})

func living_world_receipt() -> Dictionary:
    return {"weather":living_weather_snapshot(),"preset":_weather_preset,
        "water_polygons":_water.size(),"road_patches":_road_patches.size(),
        "source_lantern_anchors":_space.imperial_fx_lanterns.size(),"audio_opt_in":_audio_enabled,
        "wetness":_wetness,"snow_cover":_snow_cover,"reduced_motion":QUALITY.reduced_motion,
        "premium_atmosphere":_premium_atmosphere,"effects_enabled":QUALITY.effects_enabled,
        "lightning":_lightning,"lightning_side":_lightning_side,"strike_count":_strike_count,"thunder_count":_thunder_count}


static func living_weather_at(seconds: float) -> Dictionary:
    var elapsed := maxf(0.0,seconds)
    var day := fposmod(elapsed/1200.0+0.42,1.0)
    var daylight := smoothstep(0.16,0.32,day)*(1.0-smoothstep(0.67,0.83,day))
    var warmth := maxf(1.0-smoothstep(0.0,0.14,absf(day-0.25)),1.0-smoothstep(0.0,0.14,absf(day-0.75)))
    var w := fposmod(elapsed,420.0)
    var fog := smoothstep(68.0,82.0,w)*(1.0-smoothstep(112.0,126.0,w))
    var rain := smoothstep(120.0,142.0,w)*(1.0-smoothstep(242.0,265.0,w))
    var storm := smoothstep(176.0,195.0,w)*(1.0-smoothstep(214.0,235.0,w))
    # Snow is a distinct visual preview; normal plains do not snow on
    # every cycle. The caller may select it through the preview seam.
    var snow := 0.0
    var overcast := clampf(rain*0.72+storm*0.26+fog*0.22,0.0,1.0)
    var wind := clampf(0.12+rain*0.28+storm*0.56,0.0,1.0)
    var label := "Giông" if storm>0.45 else ("Mưa" if rain>0.3 else ("Sương" if fog>0.3 else "Trời quang"))
    var period := "Đêm" if daylight<0.22 else ("Bình minh" if day<0.32 else ("Hoàng hôn" if day>0.67 else "Ban ngày"))
    return {"daylight":daylight,"warmth":warmth,"overcast":overcast,"mist":fog+rain*0.15,
        "rain":rain,"snow":snow,"wind":wind,"storm":storm,"sun_side":clampf((day-0.18)/0.64,0.0,1.0),
        "label":label+" · "+period}

func set_living_weather_preview(seconds: float = -1.0) -> void:
    _weather_preview = seconds

func living_weather_snapshot() -> Dictionary:
    return _weather_last.duplicate(true)

func _configure_weather_surface() -> void:
    # Screen-local sibling shares the EXISTING clipped map host, not the
    # moving world transform; the HUD/actor overlay stays in its old order.
    var host := get_parent() as Control
    if host == null:
        return
    _weather_surface = ColorRect.new()
    _weather_surface.name = "ImperialLivingWeather"
    _weather_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _weather_surface.color = Color.WHITE
    _weather_material = ShaderMaterial.new()
    _weather_material.shader = LIVING_SKY
    _weather_surface.material = _weather_material
    host.add_child(_weather_surface)
    _weather_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _weather_surface.hide()
    _configure_review(host)

func _exit_tree() -> void:
    if is_instance_valid(_weather_surface) and not _weather_surface.is_queued_for_deletion():
        _weather_surface.queue_free()
    if is_instance_valid(_weather_panel) and not _weather_panel.is_queued_for_deletion():
        _weather_panel.queue_free()

func _sync_living_weather(delta: float, permitted: bool, viewport_extent: Vector2) -> void:
    if not is_instance_valid(_weather_surface):
        return
    _weather_surface.visible = permitted
    if not permitted:
        _sync_storm(0.0,0.0)
        _mix_ambient(false)
        return
    if not QUALITY.reduced_motion and _weather_preview < 0.0:
        _weather_clock = fposmod(_weather_clock+maxf(0.0,delta),8400.0)
    var seconds := _weather_preview if _weather_preview>=0.0 else _weather_clock
    var snapshot := _preset_weather(_weather_preset) if _weather_preset>0 else living_weather_at(seconds)
    # Explicit snow proof preset, not automatic seasonal simulation.
    if _weather_preview>=8400.0:
        snapshot["snow"]=0.85
        snapshot["rain"]=0.0
        snapshot["overcast"]=0.68
        snapshot["mist"]=0.28
        snapshot["label"]="Tuyết · Xem thử"
    _weather_anim = fposmod(_weather_anim+maxf(0.0,delta),3600.0) if not QUALITY.reduced_motion else _weather_anim
    if not _weather_last.is_empty():
        for key: String in WEATHER_KEYS:
            snapshot[key] = lerpf(float(_weather_last.get(key,snapshot[key])),float(snapshot[key]),minf(1.0,delta*2.8))
    _weather_last = snapshot
    _wetness = move_toward(_wetness,float(snapshot["rain"]),delta*(0.45 if float(snapshot["rain"])>_wetness else 0.09))
    var snow_target := float(snapshot["snow"])
    # Falling snow and settled coverage are independent; melt more slowly
    # after precipitation ends. No seasonal simulation or Save mutations.
    var melt_rate := 0.11+float(snapshot["rain"])*0.07
    _snow_cover = move_toward(_snow_cover,snow_target,delta*(0.24 if snow_target>_snow_cover else melt_rate))
    _sync_storm(delta,float(snapshot["storm"]))
    if _premium_atmosphere:
        _weather_material.set_shader_parameter("lightning",_lightning)
        _weather_material.set_shader_parameter("lightning_side",_lightning_side)
        _weather_material.set_shader_parameter("lightning_bolt",1.0-smoothstep(0.08,0.30,_bolt_age) if _lightning>0.0 else 0.0)
    if is_instance_valid(_weather_label) and _weather_panel.visible:
        _weather_label.text = str(snapshot["label"])
    for key: String in WEATHER_KEYS:
        _weather_material.set_shader_parameter(key,float(snapshot[key]))
    _weather_material.set_shader_parameter("phase",_weather_anim)
    _weather_material.set_shader_parameter("motion",0.0 if QUALITY.reduced_motion else 1.0)
    _weather_material.set_shader_parameter("viewport_extent",viewport_extent)
    for row in _water:
        var mat: ShaderMaterial = row["material"]
        for key: String in ["daylight","warmth","rain","wind","sun_side"]:
            mat.set_shader_parameter(key,float(snapshot[key]))
        mat.set_shader_parameter("phase",_weather_anim)
        mat.set_shader_parameter("motion",0.0 if QUALITY.reduced_motion else 1.0)
        if _premium_atmosphere:
            mat.set_shader_parameter("overcast",float(snapshot["overcast"]))


func _node_fx(kind: String, opacity: float) -> Control:
    var node: Control = FX.new()
    node.name = "Imperial_"+kind
    node.mouse_filter = Control.MOUSE_FILTER_IGNORE
    node.modulate.a = opacity
    add_child(node,true)
    node.hide()
    return node

func configure(space: SPACE) -> void:
    _space = space
    for i in range(PETAL_POOL):
        _petals.append(_node_fx("petals",0.75))
    # Three peripheral sectors, actual heightfield maxima. No arbitrary
    # screen/sky coordinate or invented mountain polygon.
    var peaks: Array[Dictionary] = [{},{},{}]
    for iy in range(0,space.grid_size.y,4):
        for ix in range(0,space.grid_size.x,4):
            var xy := space.grid_origin+Vector2(ix,iy)*space.grid_step
            var sector := -1
            if xy.y < 0.0:
                sector = 0
            elif xy.x < 0.0:
                sector = 1
            elif xy.x > 184.0:
                sector = 2
            if sector < 0:
                continue
            var height := space.height_at(xy)
            if not is_finite(height) or height < 4.0:
                continue
            if peaks[sector].is_empty() or height > float(peaks[sector]["height"]):
                peaks[sector] = {"xy":xy,"height":height}
    for peak in peaks:
        if peak.is_empty():
            continue
        var center := space.project_native(peak["xy"],float(peak["height"]))
        _ridges.append({"node":_node_fx("mountain_mist",0.38),"mode":"mountain_mist",
            "rect":Rect2(center-Vector2(150,52),Vector2(300,104))})
        _ridges.append({"node":_node_fx("clouds",0.40),"mode":"clouds",
            "rect":Rect2(center-Vector2(180,165),Vector2(360,130))})
    _register_water(space)
    _register_road_patches(space)
    _configure_night_life()
    _configure_weather_surface()

func _level(row: Dictionary, y: float) -> float:
    var levels: Array = row.get("levels",[])
    if levels.is_empty():
        return NAN
    if y <= float(levels[0][0]):
        return float(levels[0][1])
    for i in range(1,levels.size()):
        var a: Array = levels[i-1]
        var b: Array = levels[i]
        if y <= float(b[0]):
            return lerpf(float(a[1]),float(b[1]),clampf((y-float(a[0]))/maxf(0.001,float(b[0])-float(a[0])),0.0,1.0))
    return float(levels.back()[1])

func _register_water(space: SPACE) -> void:
    if not ResourceLoader.exists(WATER_PATH,"Texture2D"):
        return
    var texture := load(WATER_PATH) as Texture2D
    if texture == null:
        return
    # Lakes retain their verified inset masks. Streams use short sections
    # of the actual source centerline; bridge intersections are skipped.
    for row: Dictionary in space.water:
        var candidates: Array[PackedVector2Array] = []
        if row.has("polygon"):
            var polygon := PackedVector2Array()
            for raw: Array in row["polygon"]:
                polygon.append(Vector2(float(raw[0]),float(raw[1])))
            if polygon.size()>=3:
                candidates.assign(Geometry2D.offset_polygon(polygon,-1.0))
        elif row.has("line"):
            var line: Array = row["line"]
            var radius := float(row.get("width",0.0))*0.5-0.4
            if radius<=0.25:
                continue
            for i in range(line.size()-1):
                var a := Vector2(float(line[i][0]),float(line[i][1]))
                var b := Vector2(float(line[i+1][0]),float(line[i+1][1]))
                var direction := (b-a).normalized()
                if direction.is_zero_approx():
                    continue
                var side := direction.orthogonal()*radius
                var count := maxi(1,ceili(a.distance_to(b)/4.0))
                for j in range(count):
                    var u := a.lerp(b,float(j)/float(count))+direction*0.015
                    var v := a.lerp(b,float(j+1)/float(count))-direction*0.015
                    if u.distance_to(v)>0.04:
                        candidates.append(PackedVector2Array([u-side,v-side,v+side,u+side]))
        for inner: PackedVector2Array in candidates:
            if inner.size()<3 or _water.size()>=120:
                continue
            var safe := true
            for bridge: Dictionary in space.bridges:
                var b: Array = bridge["rect"]
                var rect := Rect2(float(b[0]),float(b[1]),float(b[2]),float(b[3])).grow(1.0)
                var mask := PackedVector2Array([rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)])
                if not Geometry2D.intersect_polygons(inner,mask).is_empty():
                    safe=false
                    break
            if not safe:
                continue
            var points := PackedVector2Array()
            for xy: Vector2 in inner:
                var z := _level(row,xy.y)
                if not is_finite(z):
                    safe=false
                    break
                points.append(space.project_native(xy,z))
            if not safe or Geometry2D.triangulate_polygon(points).is_empty():
                continue
            var bounds := Rect2(points[0],Vector2.ZERO)
            for point: Vector2 in points:
                bounds=bounds.expand(point)
            if bounds.size.x<2.0 or bounds.size.y<2.0:
                continue
            var uv := PackedVector2Array()
            for point: Vector2 in points:
                uv.append((point-bounds.position)/bounds.size*texture.get_size())
            var mesh := Polygon2D.new()
            mesh.name="ImperialWater_"+str(row.get("id","water"))
            mesh.polygon=points
            mesh.uv=uv
            mesh.texture=texture
            mesh.texture_repeat=CanvasItem.TEXTURE_REPEAT_DISABLED
            var mat := ShaderMaterial.new()
            mat.shader=LIVING_WATER
            mesh.material=mat
            add_child(mesh,true)
            move_child(mesh,0)
            mesh.hide()
            _water.append({"node":mesh,"rect":bounds,"material":mat})

func _set_fx(node: Control, mode: String, rect: Rect2, active: bool) -> bool:
    var changed: bool = node.visible != active
    if active:
        changed = changed or not node.position.is_equal_approx(rect.position) or not node.size.is_equal_approx(rect.size)
        node.position = rect.position
        node.size = rect.size
    node.visible = active
    node.call("set_context",mode,active)
    return changed

func sync(camera: Camera2D, viewport_extent: Vector2, delta: float, permitted: bool) -> bool:
    var allowed: bool = permitted and QUALITY.effects_enabled and camera != null and is_instance_valid(_space)
    _sync_living_weather(delta,allowed,viewport_extent)
    var active: bool = allowed and camera.zoom.x >= DETAIL_FX_MIN_ZOOM
    var dirty: bool = _enabled_last != active or _reduced_last != QUALITY.reduced_motion
    _enabled_last = active
    _reduced_last = QUALITY.reduced_motion
    if not active:
        for node in _petals:
            node.call("set_context","petals",false)
            node.hide()
        for row in _ridges:
            var node: Control = row["node"]
            node.call("set_context",str(row["mode"]),false)
            node.hide()
        for row in _water:
            var node: Polygon2D = row["node"]
            node.hide()
        for row in _road_patches:
            var node: Polygon2D = row["node"]
            node.hide()
        for node in _night_lights:
            node.hide()
        for node in _night_fireflies:
            node.hide()
        _mix_ambient(false)
        hide()
        return dirty
    show()
    _clock = fmod(_clock+delta,120.0)
    var zoom := maxf(0.025,camera.zoom.x)
    var half := viewport_extent*0.5/zoom
    var view := Rect2(camera.position-half,half*2.0)
    _sync_night_life(view,zoom)
    var water_visible := false
    var visible_count := 0
    if zoom >= 0.14:
        for anchor: Dictionary in _space.imperial_fx_blossoms:
            var rect: Rect2 = anchor["rect"]
            if not view.intersects(rect):
                continue
            if float(_weather_last.get("snow",0.0))>0.5:
                break
            dirty = _set_fx(_petals[visible_count],"petals",rect,true) or dirty
            _petals[visible_count].modulate.a = 0.75*(1.0-float(_weather_last.get("rain",0.0))*0.65)
            visible_count += 1
            if visible_count == _petals.size():
                break
    for i in range(visible_count,_petals.size()):
        dirty = _set_fx(_petals[i],"petals",Rect2(),false) or dirty
    var any := visible_count > 0
    for row in _road_patches:
        var node: Polygon2D = row["node"]
        var rect: Rect2 = row["rect"]
        var mat: ShaderMaterial = row["material"]
        var visible_now := not _premium_atmosphere and view.intersects(rect) and maxf(_wetness,_snow_cover)>0.015
        dirty = dirty or node.visible!=visible_now
        node.visible=visible_now
        if visible_now:
            mat.set_shader_parameter("wetness",_wetness)
            mat.set_shader_parameter("snow_cover",_snow_cover)
            mat.set_shader_parameter("daylight",float(_weather_last.get("daylight",1.0)))
            mat.set_shader_parameter("phase",_weather_anim)
            mat.set_shader_parameter("motion",0.0 if QUALITY.reduced_motion else 1.0)
        any = any or visible_now
    for row in _ridges:
        var rect: Rect2 = row["rect"]
        var visible_now := zoom >= 0.10 and view.intersects(rect) and float(_weather_last.get("snow",0.0))<0.5
        dirty = _set_fx(row["node"],str(row["mode"]),rect,visible_now) or dirty
        any = any or visible_now
    for row in _water:
        var node: Polygon2D = row["node"]
        var rect: Rect2 = row["rect"]
        var visible_now: bool = view.intersects(rect)
        dirty = dirty or node.visible != visible_now
        node.visible = visible_now
        any = any or visible_now
        water_visible = water_visible or visible_now
    _mix_ambient(true,water_visible)
    # Camera movement has its own viewport invalidation. Static reduced-mode
    # overlays need a redraw only when their actual visibility/anchor changes.
    return dirty or (any and not QUALITY.reduced_motion)
