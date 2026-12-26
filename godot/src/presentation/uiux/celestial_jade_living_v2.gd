extends RefCounted
## CJ02 presentation-only reusable components. Host owns state and commands.
# Existing component implementation; the immutable data Resource owns style.
const ArtProfile = preload("res://src/presentation/uiux/ui_art_profile.gd")
const PROFILE_ROOT := "res://src/presentation/uiux/profiles/"
static var _profiles: Dictionary = {}
const EDGE_NAME := "CJ02LivingEdge"
static var _themes: Dictionary = {}

static func review_profile(direction: String) -> ArtProfile:
    var id: String = "imperial_reference" if direction == "imperial_profile" else "celestial_jade"
    if not _profiles.has(id):
        var loaded: ArtProfile = ResourceLoader.load(PROFILE_ROOT+id+".tres","Resource") as ArtProfile
        if loaded == null:
            push_error("Missing UI art profile: "+id)
            return ArtProfile.new()
        _profiles[id] = loaded
    return _profiles[id] as ArtProfile

static func _profile(value: Resource) -> ArtProfile:
    var chosen: ArtProfile = value as ArtProfile
    return chosen if chosen != null else review_profile("celestial")

static func _rgba(values: Array) -> Color:
    return Color(float(values[0]),float(values[1]),float(values[2]),float(values[3]))

static func _vec(values: Array) -> Vector2:
    return Vector2(float(values[0]),float(values[1]))

static func _theme_key(p: ArtProfile, body: Font, strong: Font = null) -> String:
    return "%s/%s/%s" % [str(p.get_instance_id()),str(body.get_instance_id()) if body != null else "0",str(strong.get_instance_id()) if strong != null else "0"]

static func flat(fill: Color, stroke: Color = Color.TRANSPARENT, radius: int = 5) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = fill
    s.border_color = stroke
    s.set_border_width_all(0 if stroke.a == 0.0 else 1)
    s.set_corner_radius_all(radius)
    s.content_margin_left = 8
    s.content_margin_right = 8
    s.content_margin_top = 4
    s.content_margin_bottom = 4
    return s

# Candidate resource: native controls retain their native semantics/signals.
# No controls created merely to showcase a feature absent from the game.
static func component_theme(body: Font, profile: Resource = null) -> Theme:
    var p: ArtProfile = _profile(profile)
    var key := _theme_key(p,body)
    if _themes.has(key):
        return _themes[key] as Theme
    var theme := Theme.new()
    theme.default_font = body
    var controls: Dictionary = p.section("controls")
    theme.default_font_size = int(controls.get("default_font_px",16))
    var quiet := flat(p.tint("ivory"),p.tint("quiet_edge"),int(p.section("controls").get("flat_radius",5)))
    var selected := flat(p.tint("selected"),p.tint("gold"))
    var dark := flat(p.tint("jade"),p.tint("dark_edge"))
    for type_name in ["LineEdit","TextEdit"]:
        theme.set_stylebox("normal",type_name,quiet)
        theme.set_stylebox("focus",type_name,selected)
        theme.set_color("font_color",type_name,p.tint("ink"))
        theme.set_color("caret_color",type_name,p.tint("ink"))
        theme.set_color("selection_color",type_name,p.tint("selected"))
    for type_name in ["HScrollBar","VScrollBar"]:
        var track: StyleBoxFlat = flat(p.tint("scroll_track"))
        var breadth: float = float(controls.get("scrollbar_min_width",10))
        track.content_margin_left = breadth*0.5 if type_name == "VScrollBar" else 1.0
        track.content_margin_right = track.content_margin_left
        track.content_margin_top = breadth*0.5 if type_name == "HScrollBar" else 1.0
        track.content_margin_bottom = track.content_margin_top
        theme.set_stylebox("scroll",type_name,track)
        var margins := Vector4(breadth*0.5,1,breadth*0.5,1) if type_name == "VScrollBar" else Vector4(1,breadth*0.5,1,breadth*0.5)
        var thumb: StyleBoxFlat = _compact_flat(p.tint("jade"),p.tint("dark_edge"),4,margins)
        var thumb_hover: StyleBoxFlat = _compact_flat(p.tint("selected"),p.tint("gold"),4,margins)
        theme.set_stylebox("grabber",type_name,thumb)
        theme.set_stylebox("grabber_highlight",type_name,thumb_hover)
        theme.set_stylebox("grabber_pressed",type_name,thumb)
    for type_name in ["HSlider","VSlider"]:
        theme.set_stylebox("slider",type_name,quiet)
        theme.set_stylebox("grabber_area",type_name,dark)
        theme.set_stylebox("grabber_area_highlight",type_name,selected)
    var progress_track: StyleBox = native_style("progress_track",Color.WHITE,p)
    var progress_fill: StyleBox = native_style("progress_fill",Color.WHITE,p)
    if progress_track == null:
        progress_track = _compact_flat(p.tint("slot_fill"),p.tint("quiet_edge"),4,Vector4(1,1,1,1))
    if progress_fill == null:
        progress_fill = _compact_flat(p.tint("jade"),p.tint("dark_edge"),4,Vector4.ZERO)
    theme.set_stylebox("background","ProgressBar",progress_track)
    theme.set_stylebox("fill","ProgressBar",progress_fill)
    theme.set_color("font_color","ProgressBar",p.tint("ink"))
    theme.set_stylebox("panel","PopupMenu",quiet)
    theme.set_stylebox("hover","PopupMenu",selected)
    theme.set_color("font_color","PopupMenu",p.tint("ink"))
    theme.set_color("font_hover_color","PopupMenu",p.tint("ink"))
    for type_name in ["OptionButton","CheckBox","CheckButton"]:
        var radius: int = int(controls.get("dropdown_radius" if type_name == "OptionButton" else "toggle_radius",5))
        var control_normal: StyleBoxFlat = flat(p.tint("ivory"),p.tint("quiet_edge"),radius)
        var control_hover: StyleBoxFlat = flat(p.tint("selected"),p.tint("gold"),radius)
        var control_down: StyleBoxFlat = flat(p.tint("jade"),p.tint("dark_edge"),radius)
        var control_disabled: StyleBoxFlat = flat(p.tint("disabled_fill"),p.tint("quiet_edge"),radius)
        var control_focus: StyleBoxFlat = flat(Color.TRANSPARENT,p.tint("focus"),radius)
        control_focus.draw_center = false
        control_focus.set_border_width_all(2)
        theme.set_stylebox("normal",type_name,control_normal)
        theme.set_stylebox("hover",type_name,control_hover)
        theme.set_stylebox("pressed",type_name,control_down)
        theme.set_stylebox("hover_pressed",type_name,control_down)
        theme.set_stylebox("disabled",type_name,control_disabled)
        theme.set_stylebox("focus",type_name,control_focus)
        for ink_key in ["font_color","font_hover_color","font_focus_color"]:
            theme.set_color(ink_key,type_name,p.tint("ink"))
        for ink_key in ["font_pressed_color","font_hover_pressed_color"]:
            theme.set_color(ink_key,type_name,p.tint("tab_ink"))
        theme.set_color("font_disabled_color",type_name,p.tint("disabled_ink"))
    theme.set_color("font_placeholder_color","LineEdit",p.tint("placeholder"))
    _themes[key] = theme
    return theme

# Four strips are anchored to the actual Panel, not the content Container.
# Fixed thickness (3 px) and no mouse/input interception. Hidden panels do not draw.
static func set_frame_motion(panel: Panel, enabled: bool, animate: bool, clearance: Vector2 = Vector2(8,8), profile: Resource = null) -> void:
    if not enabled:
        for side in range(4):
            var old := panel.get_node_or_null(EDGE_NAME+str(side)) as ColorRect
            if old != null:
                old.hide()
        return
    var p: ArtProfile = _profile(profile)
    var fx: Dictionary = p.section("ui_vfx")
    var shader_path: String = str(fx.get("edge_shader",""))
    enabled = enabled and bool(fx.get("enabled",false)) and ResourceLoader.exists(shader_path,"Shader")
    panel.set_meta("cj_edge_clearance",clearance)
    panel.set_meta("cj_edge_inset",float(fx.get("inset",8)))
    panel.set_meta("cj_edge_thickness",float(fx.get("thickness",3)))
    for i in range(4):
        var name := EDGE_NAME + str(i)
        var strip := panel.get_node_or_null(name) as ColorRect
        if not enabled:
            if strip != null:
                strip.hide()
            continue
        if strip == null:
            strip = ColorRect.new()
            strip.name = name
            strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
            strip.focus_mode = Control.FOCUS_NONE
            strip.z_index = 1
            var material := ShaderMaterial.new()
            material.shader = ResourceLoader.load(shader_path,"Shader") as Shader
            strip.material = material
            panel.add_child(strip)
        var shader_material := strip.material as ShaderMaterial
        shader_material.shader = ResourceLoader.load(shader_path,"Shader") as Shader
        shader_material.set_shader_parameter("animate",animate)
        _sync_strip(panel,strip,i)
        strip.show()
    # Godot identifies bound calls by the underlying callable; use one
    # connection per panel rather than four bindings of the same method.
    if enabled:
        var resize_callback := _sync_frame_strips.bind(panel)
        if not panel.resized.is_connected(resize_callback):
            panel.resized.connect(resize_callback)

static func _sync_frame_strips(panel: Panel) -> void:
    for side in range(4):
        var strip := panel.get_node_or_null(EDGE_NAME+str(side)) as ColorRect
        if strip != null and strip.visible:
            _sync_strip(panel,strip,side)

static func _sync_strip(panel: Panel, strip: ColorRect, side: int) -> void:
    if not is_instance_valid(strip):
        return
    var inset: float = float(panel.get_meta("cj_edge_inset",8.0))
    var thickness: float = float(panel.get_meta("cj_edge_thickness",3.0))
    var w := maxf(1.0,panel.size.x - 2.0*inset)
    var h := maxf(1.0,panel.size.y - 2.0*inset)
    var clear: Vector2 = panel.get_meta("cj_edge_clearance",Vector2(8,8))
    var inset_x := clampf(clear.x-inset,0.0,maxf(0.0,(w-1.0)*0.5))
    var inset_y := clampf(clear.y-inset,0.0,maxf(0.0,(h-1.0)*0.5))
    var horizontal_span := maxf(1.0,w-2.0*inset_x)
    var vertical_span := maxf(1.0,h-2.0*inset_y)
    var positions := [Vector2(inset+inset_x,inset),Vector2(inset+w-thickness,inset+inset_y),Vector2(inset+inset_x,inset+h-thickness),Vector2(inset,inset+inset_y)]
    var spans := [horizontal_span,vertical_span,horizontal_span,vertical_span]
    var starts := [inset_x,w+inset_y,w+h+inset_x,2.0*w+h+inset_y]
    var is_vertical := side % 2 == 1
    strip.position = positions[side]
    strip.size = Vector2(thickness,vertical_span) if is_vertical else Vector2(horizontal_span,thickness)
    var mat := strip.material as ShaderMaterial
    mat.set_shader_parameter("span_px",spans[side])
    mat.set_shader_parameter("start_px",starts[side])
    mat.set_shader_parameter("perimeter_px",2.0*(w+h))
    mat.set_shader_parameter("vertical",is_vertical)
    mat.set_shader_parameter("reverse",side >= 2)

# CJ06: independent native components for the existing isolated celestial review.
# Never owns simulation values, actions, recipe activation or global theme.
static var _native_textures: Dictionary = {}
static var _native_styles: Dictionary = {}
static var _native_themes: Dictionary = {}
const BUTTON_STYLE_STATES := ["normal","hover","pressed","hover_pressed","disabled","focus"]
const BUTTON_INK_STATES := ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color","font_disabled_color"]

static func native_texture(key: String, profile: Resource = null) -> Texture2D:
    var p: ArtProfile = _profile(profile)
    var path := p.texture_path(key)
    if path.is_empty():
        return null
    if not _native_textures.has(path):
        _native_textures[path] = ResourceLoader.load(path,"Texture2D") if ResourceLoader.exists(path,"Texture2D") else null
    return _native_textures[path] as Texture2D

static func native_item(id: StringName, profile: Resource = null) -> Texture2D:
    # Exact resource-ID mapping only; no gameplay or grade aliases.
    return native_texture("item_"+str(id),profile)

# Explicit refresh of one preview profile; no global cache reset.
static func invalidate_profile(profile: Resource) -> void:
    if profile == null:
        return
    var id := str(profile.get_instance_id())
    for key in _native_styles.keys():
        if str(key).begins_with(id+"|"):
            _native_styles.erase(key)
    for cache: Dictionary in [_themes,_native_themes]:
        for key in cache.keys():
            if str(key).begins_with(id+"/"):
                cache.erase(key)

static func native_style(key: String, tint: Color = Color.WHITE, profile: Resource = null) -> StyleBox:
    var p: ArtProfile = _profile(profile)
    var cache_key := str(p.get_instance_id())+"|"+key+"|"+str(tint)
    if _native_styles.has(cache_key):
        return _native_styles[cache_key] as StyleBox
    var controls := p.section("controls")
    var role_margins: Dictionary = controls.get("style_content_margins",{})
    var content: Array = role_margins.get(key,controls.get("content_margins",[12,7,12,7]))
    var flat_roles: Dictionary = controls.get("flat_roles",{})
    if flat_roles.has(key):
        var spec: Array = flat_roles[key]
        var solid := flat(Color(str(spec[0]))*tint,Color(str(spec[1]))*tint,int(spec[2]))
        for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
            solid.set_content_margin(side,float(content[side]))
        _native_styles[cache_key] = solid
        return solid
    var art := native_texture(key,p)
    var slices: Dictionary = p.section("frames").get("slices",{})
    if art == null or not slices.has(key):
        return null
    var margin: Array = slices[key]
    if margin.size() != 4 or float(margin[0])+float(margin[2]) >= art.get_width() or float(margin[1])+float(margin[3]) >= art.get_height():
        push_warning("UI profile invalid nine-patch: "+p.style_id+"/"+key)
        return null
    var style := StyleBoxTexture.new()
    style.texture = art
    style.modulate_color = tint
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
        style.set_texture_margin(side,float(margin[side]))
        style.set_content_margin(side,float(content[side]))
    _native_styles[cache_key] = style
    return style

static func native_frame(control: Control, large_shell: bool, tint: Color = Color.WHITE, profile: Resource = null) -> void:
    # The elaborate source corners require at least 190 x 169; compact
    # controls use a separate quiet ivory texture rather than crushed corners.
    var p: ArtProfile = _profile(profile)
    var frames := p.section("frames")
    var minimum := _vec(frames.get("large_min",[191,170]))
    var use_large := large_shell and control.size.x >= minimum.x and control.size.y >= minimum.y
    if use_large and bool(frames.get("layered",false)):
        var body := native_style("frame_body",tint,p)
        var trim_style := native_style("frame_trim",tint,p)
        if body != null and trim_style != null:
            control.add_theme_stylebox_override("panel",body)
            var trim := control.get_node_or_null("CJ08PaintedTrim") as Panel
            if trim == null:
                trim = Panel.new()
                trim.name = "CJ08PaintedTrim"
                trim.mouse_filter = Control.MOUSE_FILTER_IGNORE
                trim.focus_mode = Control.FOCUS_NONE
                control.add_child(trim)
                control.move_child(trim,0)
            trim.add_theme_stylebox_override("panel",trim_style)
            trim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
            trim.show()
            return
    clear_native_frame(control)
    var style: StyleBox = native_style("panel_jade" if use_large else "panel_ivory",tint,p)
    var compact_min: Vector2 = _vec(frames.get("compact_min",[47,47]))
    # Do not crush raster corners when a laid-out control is genuinely small.
    if not use_large and control.size.x > 0.0 and control.size.y > 0.0 and (control.size.x < compact_min.x or control.size.y < compact_min.y):
        style = flat(p.tint("ivory")*tint,p.tint("quiet_edge")*tint)
    if style != null:
        control.add_theme_stylebox_override("panel",style)

static func clear_native_frame(control: Control) -> void:
    var trim := control.get_node_or_null("CJ08PaintedTrim") as Panel
    if trim != null:
        trim.hide()
    clear_native_header(control)

# CJ10: fixed painted end caps and stretchable jade center, no lettering
# baked into art. Host retains the actual Unicode Label and its commands.
const HEADER_KEYS := ["header_left","header_center","header_right"]

static func clear_native_header(panel: Control) -> void:
    var header := panel.get_node_or_null("CJ10PaintedHeader") as Control
    if header != null:
        header.hide()
    if not panel.has_meta("cj10_header_layout"):
        return
    var saved: Dictionary = panel.get_meta("cj10_header_layout")
    var title := saved.get("title") as Label
    if is_instance_valid(title):
        title.position = saved["title_position"]
        title.size = saved["title_size"]
    var caption := saved.get("caption") as Label
    if is_instance_valid(caption):
        caption.position = saved["caption_position"]
        caption.size = saved["caption_size"]
    panel.remove_meta("cj10_header_layout")

static func native_header(panel: Control, title: Label, profile: Resource = null) -> bool:
    clear_native_header(panel)
    var p: ArtProfile = _profile(profile)
    var layout := p.section("layout")
    var ornament := p.section("ornaments")
    if not bool(ornament.get("header_enabled",false)):
        return false
    var caps := _vec(ornament.get("cap_widths",[80,55]))
    var height: float = float(ornament.get("height",76))
    var origin := _vec(layout.get("header_origin",[24,0]))
    var caption_origin := _vec(layout.get("caption_origin",[30,57]))
    if panel.size.y < float(layout.get("header_min_panel_height",82)) or title.text.is_empty():
        return false
    var face := title.get_theme_font("font")
    var px := title.get_theme_font_size("font_size")
    if face == null or px != int(p.section("typography").get("window_px",32)):
        return false
    var text_width := ceilf(face.get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x)
    var text_height := ceilf(face.get_height(px))
    var width := maxf(float(layout.get("header_min_width",260)),text_width+float(layout.get("header_text_padding",160)))
    if width > minf(float(layout.get("header_max_width",900)),panel.size.x-float(layout.get("header_reserved_width",280))) or text_height > float(layout.get("header_max_text_height",66)):
        return false
    var caption: Label
    for child in panel.get_children():
        var other := child as Label
        if other != null and other != title and other.visible and absf(other.position.y-caption_origin.y)<1.0 and absf(other.position.x-caption_origin.x)<1.0:
            if caption != null:
                return false
            caption = other
    var caption_x := origin.x+width+float(layout.get("caption_gap",14))
    var caption_width := minf(float(layout.get("caption_right_limit",1048)),panel.size.x-float(layout.get("caption_reserve",230)))-caption_x
    if caption != null:
        var caption_face := caption.get_theme_font("font")
        if caption_width <= 0.0 or caption_face == null or caption_face.get_string_size(caption.text,HORIZONTAL_ALIGNMENT_LEFT,-1,caption.get_theme_font_size("font_size")).x > caption_width:
            return false
    var textures: Array[Texture2D] = []
    for key in HEADER_KEYS:
        var texture := native_texture(str(key),p)
        if texture == null:
            return false
        textures.append(texture)
    var header := panel.get_node_or_null("CJ10PaintedHeader") as Control
    if header == null:
        header = Control.new()
        header.name = "CJ10PaintedHeader"
        header.mouse_filter = Control.MOUSE_FILTER_IGNORE
        header.focus_mode = Control.FOCUS_NONE
        panel.add_child(header)
        panel.move_child(header,title.get_index())
    header.position = origin
    header.size = Vector2(width,height)
    var widths := [caps.x,width-caps.x-caps.y,caps.y]
    var x := 0.0
    for i in range(3):
        var part := header.get_node_or_null("PaintedPart%d" % i) as TextureRect
        if part == null:
            part = TextureRect.new()
            part.name = "PaintedPart%d" % i
            part.mouse_filter = Control.MOUSE_FILTER_IGNORE
            part.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
            part.stretch_mode = TextureRect.STRETCH_SCALE
            header.add_child(part)
        part.texture = textures[i]
        part.position = Vector2(x,0)
        part.size = Vector2(float(widths[i]),height)
        x += float(widths[i])
    var saved := {"title":title,"title_position":title.position,"title_size":title.size}
    if caption != null:
        saved["caption"] = caption
        saved["caption_position"] = caption.position
        saved["caption_size"] = caption.size
        caption.position = Vector2(caption_x,float(layout.get("caption_y",42)))
        caption.size.x = caption_width
    panel.set_meta("cj10_header_layout",saved)
    title.position = Vector2(origin.x+caps.x,origin.y+float(layout.get("header_text_center_y",48))-text_height*0.5)
    title.size = Vector2(width-caps.x-caps.y,text_height)
    header.show()
    return true

# Retire old title images; the actual native Label remains the authority.
static func clear_legacy_title_art(label: Label) -> void:
    # CJ09: all headings are native Unicode labels. Static CJ08 artwork is
    # retained as review evidence only, never selected by title string.
    var art := label.get_node_or_null("CJ08FixedTitle") as TextureRect
    if art != null:
        art.hide()
    if label.has_meta("cj08_title_modulate"):
        var saved: Color = label.get_meta("cj08_title_modulate")
        label.self_modulate = saved
        label.remove_meta("cj08_title_modulate")

# Use the existing exact output Q, not a newly assigned rarity.
static func native_quality_frame(icon: TextureRect, quality: int, profile: Resource = null) -> void:
    if quality < 1 or quality > 4:
        var previous := icon.get_node_or_null("CJ08QualityRim") as TextureRect
        if previous != null:
            previous.hide()
        return
    var p: ArtProfile = _profile(profile)
    var art: Texture2D = native_texture("quality_q%d" % quality,p)
    var dedicated: bool = art != null
    if art == null:
        art = native_texture("quality_frame",p)
    if art == null:
        var old := icon.get_node_or_null("CJ08QualityRim") as TextureRect
        if old != null:
            old.hide()
        return
    var rim := icon.get_node_or_null("CJ08QualityRim") as TextureRect
    if rim == null:
        rim = TextureRect.new()
        rim.name = "CJ08QualityRim"
        rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
        rim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        rim.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        icon.add_child(rim)
    rim.texture = art
    rim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var tints: Array = p.section("item_presentation").get("quality_tints",[])
    if not dedicated and tints.size() != 4:
        rim.hide()
        return
    rim.modulate = Color.WHITE if dedicated else Color(str(tints[quality-1]))
    rim.modulate.a = float(p.section("item_presentation").get("rim_alpha",0.7))
    rim.show()

static func native_title(label: Label, face: Font, title_size: int) -> void:
    # Native text, no image of a dynamic name. Exact bundled font selection
    # stays with SECT_UI_THEME and the approved font staging script.
    label.add_theme_font_override("font",face)
    label.add_theme_font_size_override("font_size",title_size)
    label.add_theme_constant_override("outline_size",0)

static func native_component_theme(body: Font, strong: Font, profile: Resource = null) -> Theme:
    var p: ArtProfile = _profile(profile)
    var controls := p.section("controls")
    var cache_id: String = _theme_key(p,body,strong)
    if _native_themes.has(cache_id):
        return _native_themes[cache_id] as Theme
    var theme := component_theme(body,p).duplicate() as Theme
    for role in ["CJNativePrimary","CJNativeTab","CJNativeTabSelected"]:
        theme.set_type_variation(role,"Button")
        var primary: bool = role == "CJNativePrimary"
        var selected: bool = role == "CJNativeTabSelected"
        var base := "button_normal" if primary else ("tab_selected" if selected else "tab_normal")
        var normal := native_style(base,Color.WHITE,p)
        if normal != null:
            theme.set_stylebox("normal",role,normal)
        var hover: StyleBox = native_style(base+"_hover",Color.WHITE,p) if not primary else null
        if hover == null:
            hover = native_style("button_hover" if primary else base,_rgba(controls.get("primary_hover_tint" if primary else "tab_hover_tint",[1,1,1,1])),p)
        if hover != null:
            theme.set_stylebox("hover",role,hover)
        var press: StyleBox = native_style(base+"_pressed",Color.WHITE,p) if not primary else null
        if press == null:
            press = native_style("button_pressed" if primary else base,_rgba(controls.get("primary_pressed_tint" if primary else "tab_pressed_tint",[1,1,1,1])),p)
        if press != null:
            theme.set_stylebox("pressed",role,press)
            theme.set_stylebox("hover_pressed",role,press)
        # Keep the 39px tab artwork in disabled tabs, not the 44px action skin.
        var disabled: StyleBox = native_style(base+"_disabled",Color.WHITE,p) if not primary else null
        if disabled == null:
            disabled = native_style("button_disabled" if primary else base,_rgba(controls.get("primary_disabled_tint" if primary else "tab_disabled_tint",[1,1,1,1])),p)
        if disabled != null:
            theme.set_stylebox("disabled",role,disabled)
        var focus := flat(Color.TRANSPARENT,p.tint("focus"),int(controls.get("focus_radius",8)))
        focus.draw_center = false
        focus.set_border_width_all(int(controls.get("focus_width",2)))
        theme.set_stylebox("focus",role,focus)
        var dark_ink: bool = primary or (selected and not bool(controls.get("selected_uses_light_ink",false)))
        var ink := p.tint("button_ink" if dark_ink else "tab_ink")
        for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
            theme.set_color(key,role,ink)
        theme.set_color("font_disabled_color",role,p.tint("disabled_ink" if dark_ink else "disabled_tab_ink"))
        theme.set_font("font",role,strong)
        theme.set_font_size("font_size",role,int(controls.get("button_size",16)))
        theme.set_constant("icon_max_width",role,int(controls.get("icon_width",24)))
    var tooltip := native_style("tooltip",Color.WHITE,p)
    if tooltip != null:
        theme.set_stylebox("panel","TooltipPanel",tooltip)
    theme.set_color("font_color","TooltipLabel",p.tint("ink"))
    theme.set_font("font","TooltipLabel",body)
    theme.set_font_size("font_size","TooltipLabel",int(controls.get("tooltip_size",14)))
    _native_themes[cache_id] = theme
    return theme

static func native_button(button: Button, primary: bool, active: bool, body: Font, strong: Font, profile: Resource = null) -> void:
    var p: ArtProfile = _profile(profile)
    var theme := native_component_theme(body,strong,p)
    var role := "CJNativePrimary" if primary else ("CJNativeTabSelected" if active else "CJNativeTab")
    button.theme = theme
    button.theme_type_variation = StringName(role)
    # ART05 has previous local overrides. Replace only visual keys, keeping
    # existing text, icon, sizing, signal connections, disabled and toggle state.
    for key in BUTTON_STYLE_STATES:
        if theme.has_stylebox(key,role):
            button.add_theme_stylebox_override(key,theme.get_stylebox(key,role))
    for key in BUTTON_INK_STATES:
        button.add_theme_color_override(key,theme.get_color(key,role))
    button.add_theme_font_override("font",strong)
    button.add_theme_font_size_override("font_size",maxi(14,button.get_theme_font_size("font_size")))
    button.add_theme_constant_override("icon_max_width",int(p.section("controls").get("icon_width",24)))

# Shared navigation controls outlive their review skin. A Theme swap alone
# does not remove Control-local overrides. Snapshot only presentation keys
# owned by this skin; never capture or restore text, signals or game state.
static func remember_button_skin(button: Button) -> void:
    if button.has_meta("cj06_original_theme"):
        return
    var styles: Dictionary = {}
    var colors: Dictionary = {}
    for key in BUTTON_STYLE_STATES:
        if button.has_theme_stylebox_override(key):
            styles[key] = button.get_theme_stylebox(key)
    for key in BUTTON_INK_STATES:
        if button.has_theme_color_override(key):
            colors[key] = button.get_theme_color(key)
    var saved := {"theme":button.theme,"variation":button.theme_type_variation,"styles":styles,"colors":colors}
    if button.has_theme_font_override("font"):
        saved["font"] = button.get_theme_font("font")
    if button.has_theme_font_size_override("font_size"):
        saved["font_size"] = button.get_theme_font_size("font_size")
    if button.has_theme_constant_override("icon_max_width"):
        saved["icon_max_width"] = button.get_theme_constant("icon_max_width")
    button.set_meta("cj06_original_theme",saved)

static func restore_button_skin(button: Button) -> void:
    clear_native_audio(button)
    if not button.has_meta("cj06_original_theme"):
        return
    var saved: Dictionary = button.get_meta("cj06_original_theme")
    button.theme = saved.get("theme") as Theme
    button.theme_type_variation = StringName(saved.get("variation",""))
    var styles: Dictionary = saved.get("styles",{})
    var colors: Dictionary = saved.get("colors",{})
    for key in BUTTON_STYLE_STATES:
        if styles.has(key):
            button.add_theme_stylebox_override(key,styles[key])
        elif button.has_theme_stylebox_override(key):
            button.remove_theme_stylebox_override(key)
    for key in BUTTON_INK_STATES:
        if colors.has(key):
            button.add_theme_color_override(key,colors[key])
        elif button.has_theme_color_override(key):
            button.remove_theme_color_override(key)
    if saved.has("font"):
        button.add_theme_font_override("font",saved["font"])
    elif button.has_theme_font_override("font"):
        button.remove_theme_font_override("font")
    if saved.has("font_size"):
        button.add_theme_font_size_override("font_size",int(saved["font_size"]))
    elif button.has_theme_font_size_override("font_size"):
        button.remove_theme_font_size_override("font_size")
    if saved.has("icon_max_width"):
        button.add_theme_constant_override("icon_max_width",int(saved["icon_max_width"]))
    elif button.has_theme_constant_override("icon_max_width"):
        button.remove_theme_constant_override("icon_max_width")
    button.remove_meta("cj06_original_theme")

static func native_tooltip(control: Control, body: Font, strong: Font, profile: Resource = null) -> void:
    # Existing tooltip text remains the sole authority for exact quantities.
    control.theme = native_component_theme(body,strong,profile)

static func native_quality_label(label: Label, quality: int, strong: Font, profile: Resource = null) -> void:
    # The host supplies its existing medicine Q value. No cross-mapping into
    # disciple rarity tiers, no invented tier or change to the label text.
    if quality < 1 or quality > 4:
        return
    var colors: Array = _profile(profile).section("item_presentation").get("quality_ink",[])
    if colors.size() != 4:
        return
    label.add_theme_color_override("font_color",Color(str(colors[quality-1])))
    label.add_theme_font_override("font",strong)


# CJ12 shared component roles, not new control classes or gameplay state.
static func _compact_flat(fill: Color, edge: Color, radius: int, margins: Vector4) -> StyleBoxFlat:
    var style: StyleBoxFlat = flat(fill,edge,radius)
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
        style.set_content_margin(side,margins[side])
    return style

static func native_progress(bar: ProgressBar, body: Font, profile: Resource) -> void:
    var p: ArtProfile = _profile(profile)
    var theme: Theme = component_theme(body,p)
    for key in ["background","fill"]:
        bar.add_theme_stylebox_override(key,theme.get_stylebox(key,"ProgressBar"))
    bar.add_theme_color_override("font_color",p.tint("ink"))
    bar.custom_minimum_size.y = maxf(bar.custom_minimum_size.y,float(p.section("controls").get("progress_min_height",9)))

static func native_metric_style(profile: Resource) -> StyleBox:
    var p: ArtProfile = _profile(profile)
    var spec: Dictionary = p.section("hud")
    var raster_key: String = str(spec.get("metric_raster_key",""))
    if not raster_key.is_empty():
        var art: StyleBox = native_style(raster_key,Color.WHITE,p)
        if art != null:
            return art
    var m: Array = spec.get("margins",[10,5,8,5])
    return _compact_flat(p.tint("metric_fill"),p.tint("metric_edge"),int(spec.get("metric_radius",5)),Vector4(float(m[0]),float(m[1]),float(m[2]),float(m[3])))

static func native_card_style(profile: Resource) -> StyleBoxFlat:
    var p: ArtProfile = _profile(profile)
    var spec: Dictionary = p.section("controls")
    var m: Array = spec.get("card_margins",[10,6,10,6])
    return _compact_flat(p.tint("card_fill"),p.tint("card_edge"),int(spec.get("card_radius",6)),Vector4(float(m[0]),float(m[1]),float(m[2]),float(m[3])))

static func native_portrait(button: Button, selected: bool, profile: Resource) -> void:
    var p: ArtProfile = _profile(profile)
    var spec: Dictionary = p.section("controls")
    for mode in BUTTON_STYLE_STATES:
        var edge: Color = p.tint("gold") if selected or mode in ["hover","focus"] else p.tint("portrait_edge")
        var fill: Color = p.tint("portrait_selected" if selected else "portrait_fill")
        if mode == "disabled":
            fill = fill.darkened(0.25)
        var style: StyleBoxFlat = flat(fill,edge,int(spec.get("portrait_radius",7)))
        style.set_border_width_all(int(spec.get("portrait_border",2)) if selected or mode == "focus" else 1)
        if mode == "focus":
            style.draw_center = false
        button.add_theme_stylebox_override(mode,style)

static func native_item_slot(texture: Texture2D, profile: Resource) -> PanelContainer:
    var p: ArtProfile = _profile(profile)
    var slot: Dictionary = p.section("item_presentation").get("slot",{})
    var extent: float = float(slot.get("extent",48))
    var inset: float = float(slot.get("inset",4))
    var holder := PanelContainer.new()
    holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
    holder.custom_minimum_size = Vector2(extent,extent)
    holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    var raster_key: String = str(slot.get("raster_key",""))
    var style: StyleBox = native_style(raster_key,Color.WHITE,p) if not raster_key.is_empty() else null
    if style == null:
        style = _compact_flat(p.tint("slot_fill"),p.tint("slot_edge"),int(slot.get("radius",6)),Vector4.ZERO)
    holder.add_theme_stylebox_override("panel",style)
    var margin := MarginContainer.new()
    margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
    for key in ["margin_left","margin_top","margin_right","margin_bottom"]:
        margin.add_theme_constant_override(key,int(inset))
    holder.add_child(margin)
    var art := TextureRect.new()
    art.texture = texture
    art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    art.mouse_filter = Control.MOUSE_FILTER_IGNORE
    art.custom_minimum_size = Vector2.ONE*maxf(1.0,extent-2.0*inset)
    margin.add_child(art)
    return holder

# Reversible scrollbar styling only on existing shared ScrollContainer bars.
const SCROLL_KEYS := ["scroll","grabber","grabber_highlight","grabber_pressed"]
static func native_scroll(scroll: ScrollContainer, body: Font, profile: Resource) -> void:
    clear_native_scroll(scroll)
    var theme: Theme = component_theme(body,profile)
    for bar in [scroll.get_h_scroll_bar(),scroll.get_v_scroll_bar()]:
        var saved: Dictionary = {}
        for key in SCROLL_KEYS:
            if bar.has_theme_stylebox_override(key):
                saved[key] = bar.get_theme_stylebox(key)
            bar.add_theme_stylebox_override(key,theme.get_stylebox(key,bar.get_class()))
        bar.set_meta("cj12_scroll_styles",saved)

static func clear_native_scroll(scroll: ScrollContainer) -> void:
    if not is_instance_valid(scroll):
        return
    for bar in [scroll.get_h_scroll_bar(),scroll.get_v_scroll_bar()]:
        if not bar.has_meta("cj12_scroll_styles"):
            continue
        var saved: Dictionary = bar.get_meta("cj12_scroll_styles")
        for key in SCROLL_KEYS:
            if saved.has(key):
                bar.add_theme_stylebox_override(key,saved[key])
            elif bar.has_theme_stylebox_override(key):
                bar.remove_theme_stylebox_override(key)
        bar.remove_meta("cj12_scroll_styles")

static func window_size(profile: Resource, family: String) -> Vector2:
    var layout: Dictionary = _profile(profile).section("layout")
    var families: Dictionary = layout.get("families",{})
    var sizes: Dictionary = layout.get("window_sizes",{})
    var size_id: String = family if sizes.has(family) else str(families.get(family,"M"))
    return _vec(sizes.get(size_id,[640,460]))

static func native_popup_motion(control: Control, reduced: bool, profile: Resource) -> void:
    var p: ArtProfile = _profile(profile)
    var spec: Dictionary = p.section("motion")
    var old_tween := control.get_meta("cj13_popup_tween",null) as Tween if control.has_meta("cj13_popup_tween") else null
    if old_tween != null and old_tween.is_valid():
        old_tween.kill()
    control.pivot_offset = control.size*0.5
    control.scale = Vector2.ONE
    control.modulate.a = 0.0
    var tween := control.create_tween()
    control.set_meta("cj13_popup_tween",tween)
    tween.set_trans(Tween.TRANS_QUAD)
    tween.set_ease(Tween.EASE_OUT)
    if reduced:
        tween.tween_property(control,"modulate:a",1.0,float(spec.get("reduced_fade",0.1)))
        return
    control.scale = Vector2.ONE*float(spec.get("popup_start_scale",0.985))
    tween.set_parallel(true)
    var duration: float = float(spec.get("popup_duration",0.18))
    tween.tween_property(control,"modulate:a",1.0,duration)
    tween.tween_property(control,"scale",Vector2.ONE,duration)

# Explicit debug-only audition of original CJ02 selection audio. No new
# command handler, global mixer, or default sound. Reversible on shared buttons.
static func bind_native_audio(button: Button, profile: Resource) -> void:
    var p: ArtProfile = _profile(profile)
    var spec: Dictionary = p.section("audio")
    if not OS.is_debug_build() or OS.get_environment("TMB_UI_AUDIO") != "1" or not bool(spec.get("enabled",false)):
        clear_native_audio(button)
        return
    var path: String = str(spec.get("selection_stream",""))
    if path.is_empty() or not ResourceLoader.exists(path,"AudioStream"):
        clear_native_audio(button)
        return
    var binding_key: String = p.style_id+"|"+path+"|"+str(spec.get("volume_db",-18.0))
    if button.get_meta("cj13_audio_key","") == binding_key and button.has_meta("cj12_audio_callback"):
        var previous: Callable = button.get_meta("cj12_audio_callback")
        if button.pressed.is_connected(previous):
            return
    clear_native_audio(button)
    var stream: AudioStream = ResourceLoader.load(path,"AudioStream") as AudioStream
    if stream == null:
        return
    var player := button.get_node_or_null("CJ12SelectionAudio") as AudioStreamPlayer
    if player == null:
        player = AudioStreamPlayer.new()
        player.name = "CJ12SelectionAudio"
        button.add_child(player)
    player.stream = stream
    player.volume_db = float(spec.get("volume_db",-18.0))
    var callback: Callable = _play_selection.bind(button,player)
    button.pressed.connect(callback)
    button.set_meta("cj12_audio_callback",callback)
    button.set_meta("cj13_audio_key",binding_key)

static func _play_selection(button: Button, player: AudioStreamPlayer) -> void:
    if is_instance_valid(button) and is_instance_valid(player) and button.is_visible_in_tree() and not button.disabled:
        player.play()

static func clear_native_audio(button: Button) -> void:
    if button.has_meta("cj13_audio_key"):
        button.remove_meta("cj13_audio_key")
    if button.has_meta("cj12_audio_callback"):
        var callback: Callable = button.get_meta("cj12_audio_callback")
        if button.pressed.is_connected(callback):
            button.pressed.disconnect(callback)
        button.remove_meta("cj12_audio_callback")
    var player := button.get_node_or_null("CJ12SelectionAudio") as AudioStreamPlayer
    if player != null:
        player.stop()
