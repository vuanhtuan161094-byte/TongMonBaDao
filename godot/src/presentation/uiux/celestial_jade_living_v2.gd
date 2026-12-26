extends RefCounted
## CJ02 presentation-only reusable components. Host owns state and commands.
const EDGE_SHADER = preload("res://src/presentation/uiux/celestial_jade_living_v2.gdshader")
const JADE := Color("48787c")
const INK := Color("173a36")
const IVORY := Color("e5efea")
const GOLD := Color("d5bb82")
const EDGE_NAME := "CJ02LivingEdge"
static var _theme: Theme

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
static func component_theme(body: Font) -> Theme:
    if _theme != null:
        return _theme
    var theme := Theme.new()
    theme.default_font = body
    theme.default_font_size = 16
    var quiet := flat(IVORY,Color("a4c2bd"))
    var selected := flat(Color("c9e0d8"),GOLD)
    var dark := flat(JADE,Color("83ada7"))
    for type_name in ["LineEdit","TextEdit"]:
        theme.set_stylebox("normal",type_name,quiet)
        theme.set_stylebox("focus",type_name,selected)
        theme.set_color("font_color",type_name,INK)
        theme.set_color("caret_color",type_name,INK)
        theme.set_color("selection_color",type_name,Color("c0dad3"))
    for type_name in ["HScrollBar","VScrollBar"]:
        theme.set_stylebox("scroll",type_name,flat(Color("d6e5df")))
        theme.set_stylebox("grabber",type_name,dark)
        theme.set_stylebox("grabber_highlight",type_name,selected)
        theme.set_stylebox("grabber_pressed",type_name,dark)
    for type_name in ["HSlider","VSlider"]:
        theme.set_stylebox("slider",type_name,quiet)
        theme.set_stylebox("grabber_area",type_name,dark)
        theme.set_stylebox("grabber_area_highlight",type_name,selected)
    theme.set_stylebox("background","ProgressBar",quiet)
    theme.set_stylebox("fill","ProgressBar",dark)
    theme.set_color("font_color","ProgressBar",INK)
    theme.set_stylebox("panel","PopupMenu",quiet)
    theme.set_stylebox("hover","PopupMenu",selected)
    theme.set_color("font_color","PopupMenu",INK)
    theme.set_color("font_hover_color","PopupMenu",INK)
    theme.set_stylebox("normal","OptionButton",quiet)
    theme.set_stylebox("hover","OptionButton",selected)
    theme.set_stylebox("pressed","OptionButton",dark)
    theme.set_color("font_color","OptionButton",INK)
    theme.set_color("font_hover_color","OptionButton",INK)
    theme.set_color("font_pressed_color","OptionButton",Color.WHITE)
    theme.set_color("font_color","CheckBox",INK)
    theme.set_color("font_hover_color","CheckBox",INK)
    theme.set_color("font_pressed_color","CheckBox",INK)
    _theme = theme
    return theme

# Four strips are anchored to the actual Panel, not the content Container.
# Fixed thickness (3 px) and no mouse/input interception. Hidden panels do not draw.
static func set_frame_motion(panel: Panel, enabled: bool, animate: bool, clearance: Vector2 = Vector2(8,8)) -> void:
    panel.set_meta("cj_edge_clearance",clearance)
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
            material.shader = EDGE_SHADER
            strip.material = material
            panel.add_child(strip)
            panel.resized.connect(_sync_strip.bind(panel,strip,i))
        var shader_material := strip.material as ShaderMaterial
        shader_material.set_shader_parameter("animate",animate)
        _sync_strip(panel,strip,i)
        strip.show()

static func _sync_strip(panel: Panel, strip: ColorRect, side: int) -> void:
    if not is_instance_valid(strip):
        return
    var w := maxf(1.0,panel.size.x - 16.0)
    var h := maxf(1.0,panel.size.y - 16.0)
    var clear: Vector2 = panel.get_meta("cj_edge_clearance",Vector2(8,8))
    var inset_x := clampf(clear.x-8.0,0.0,maxf(0.0,(w-1.0)*0.5))
    var inset_y := clampf(clear.y-8.0,0.0,maxf(0.0,(h-1.0)*0.5))
    var horizontal_span := maxf(1.0,w-2.0*inset_x)
    var vertical_span := maxf(1.0,h-2.0*inset_y)
    var positions := [Vector2(8+inset_x,8),Vector2(8+w-3,8+inset_y),Vector2(8+inset_x,8+h-3),Vector2(8,8+inset_y)]
    var spans := [horizontal_span,vertical_span,horizontal_span,vertical_span]
    var starts := [inset_x,w+inset_y,w+h+inset_x,2.0*w+h+inset_y]
    var is_vertical := side % 2 == 1
    strip.position = positions[side]
    strip.size = Vector2(3,vertical_span) if is_vertical else Vector2(horizontal_span,3)
    var mat := strip.material as ShaderMaterial
    mat.set_shader_parameter("span_px",spans[side])
    mat.set_shader_parameter("start_px",starts[side])
    mat.set_shader_parameter("perimeter_px",2.0*(w+h))
    mat.set_shader_parameter("vertical",is_vertical)
    mat.set_shader_parameter("reverse",side >= 2)

# CJ06: independent native components for the existing isolated celestial review.
# Never owns simulation values, actions, recipe activation or global theme.
const NATIVE_ROOT := "res://art/uiux/celestial_jade_native/"
const NATIVE_SLICES := {
    "panel_jade": Vector4(95,78,95,91),
    "cj08_jade_body": Vector4(95,78,95,91),
    "cj08_jade_trim": Vector4(95,78,95,91),
    "panel_ivory": Vector4(23,23,23,23),
    "button_normal": Vector4(30,18,30,18),
    "button_hover": Vector4(30,18,30,18),
    "button_pressed": Vector4(30,18,30,18),
    "button_disabled": Vector4(30,18,30,18),
    "tab_normal": Vector4(30,16,30,13),
    "tab_selected": Vector4(30,16,30,13),
    "tooltip": Vector4(19,15,19,15)
}
const MATERIAL_IDS := ["thanh_linh_thao","linh_moc","thanh_thiet","linh_coc","tu_van_thao","forest_r01_wood2","forest_r02_wood","forest_r02_wood2","ore_r01_c2","ore_r02_c2","huyen_thiet"]
# Exact ResourceRegistry literals and MedicineCatalogueV2 item_id outputs.
# This list is art lookup only, never recipe availability.
const CJ08_PILL_IDS := ["hoi_xuan_dan","tu_khi_dan","sx02_heal_r01_q1","sx02_heal_r01_q2","sx02_heal_r01_q3","sx02_heal_r01_q4","sx02_tuvi_r01_q1","sx02_tuvi_r01_q2","sx02_tuvi_r01_q3","sx02_tuvi_r01_q4","sx02_body_r01_q1","sx02_body_r01_q2","sx02_body_r01_q3","sx02_body_r01_q4","sx02_break_r01_q1","sx02_break_r01_q2","sx02_break_r01_q3","sx02_break_r01_q4"]
static var _native_textures: Dictionary = {}
static var _native_styles: Dictionary = {}
static var _native_theme: Theme
const BUTTON_STYLE_STATES := ["normal","hover","pressed","hover_pressed","disabled","focus"]
const BUTTON_INK_STATES := ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color","font_disabled_color"]

static func native_texture(key: String) -> Texture2D:
    if not _native_textures.has(key):
        var path := NATIVE_ROOT+key+".png"
        _native_textures[key] = ResourceLoader.load(path,"Texture2D") if ResourceLoader.exists(path,"Texture2D") else null
    return _native_textures[key] as Texture2D

static func native_item(id: StringName) -> Texture2D:
    # Exact source material and pill IDs only; no recipe or grade aliases.
    var key := str(id)
    return native_texture("item_"+key) if key in MATERIAL_IDS or key in CJ08_PILL_IDS else null

static func native_style(key: String, tint: Color = Color.WHITE) -> StyleBoxTexture:
    var cache_key := key+"|"+str(tint)
    if _native_styles.has(cache_key):
        return _native_styles[cache_key] as StyleBoxTexture
    var art := native_texture(key)
    if art == null or not NATIVE_SLICES.has(key):
        return null
    var margin: Vector4 = NATIVE_SLICES[key]
    # Reject malformed slice metadata rather than stretch an invalid center.
    if margin.x+margin.z >= art.get_width() or margin.y+margin.w >= art.get_height():
        push_warning("CJ native invalid nine-patch: "+key)
        return null
    var style := StyleBoxTexture.new()
    style.texture = art
    style.modulate_color = tint
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
        style.set_texture_margin(side,margin[side])
        style.set_content_margin(side,12.0 if side in [SIDE_LEFT,SIDE_RIGHT] else 7.0)
    _native_styles[cache_key] = style
    return style

static func native_frame(control: Control, large_shell: bool, tint: Color = Color.WHITE) -> void:
    # The elaborate source corners require at least 190 x 169; compact
    # controls use a separate quiet ivory texture rather than crushed corners.
    var use_large := large_shell and control.size.x >= 191.0 and control.size.y >= 170.0
    if use_large:
        var body := native_style("cj08_jade_body",tint)
        var trim_style := native_style("cj08_jade_trim",tint)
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
    var style := native_style("panel_jade" if use_large else "panel_ivory",tint)
    if style != null:
        control.add_theme_stylebox_override("panel",style)

static func clear_native_frame(control: Control) -> void:
    var trim := control.get_node_or_null("CJ08PaintedTrim") as Panel
    if trim != null:
        trim.hide()
    clear_native_header(control)

# CJ10: fixed painted end caps and stretchable jade center, no lettering
# baked into art. Host retains the actual Unicode Label and its commands.
const HEADER_CAP_LEFT := 80.0
const HEADER_CAP_RIGHT := 55.0
const HEADER_HEIGHT := 76.0
const HEADER_KEYS := ["cj10_header_flower_cap","cj10_header_jade_center","cj10_header_cloud_cap"]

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

static func native_header(panel: Control, title: Label) -> bool:
    clear_native_header(panel)
    if panel.size.y < 82.0 or title.text.is_empty():
        return false
    var face := title.get_theme_font("font")
    var px := title.get_theme_font_size("font_size")
    if face == null or px != 32:
        return false
    var text_width := ceilf(face.get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x)
    var text_height := ceilf(face.get_height(px))
    var width := maxf(260.0,text_width+160.0)
    if width > minf(900.0,panel.size.x-280.0) or text_height > 66.0:
        return false
    var caption: Label
    for child in panel.get_children():
        var other := child as Label
        if other != null and other != title and other.visible and absf(other.position.y-57.0)<1.0 and absf(other.position.x-30.0)<1.0:
            if caption != null:
                return false
            caption = other
    var caption_x := 24.0+width+14.0
    var caption_width := minf(1048.0,panel.size.x-230.0)-caption_x
    if caption != null:
        var caption_face := caption.get_theme_font("font")
        if caption_width <= 0.0 or caption_face == null or caption_face.get_string_size(caption.text,HORIZONTAL_ALIGNMENT_LEFT,-1,caption.get_theme_font_size("font_size")).x > caption_width:
            return false
    var textures: Array[Texture2D] = []
    for key in HEADER_KEYS:
        var texture := native_texture(str(key))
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
    header.position = Vector2(24,0)
    header.size = Vector2(width,HEADER_HEIGHT)
    var widths := [HEADER_CAP_LEFT,width-HEADER_CAP_LEFT-HEADER_CAP_RIGHT,HEADER_CAP_RIGHT]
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
        part.size = Vector2(float(widths[i]),HEADER_HEIGHT)
        x += float(widths[i])
    var saved := {"title":title,"title_position":title.position,"title_size":title.size}
    if caption != null:
        saved["caption"] = caption
        saved["caption_position"] = caption.position
        saved["caption_size"] = caption.size
        caption.position = Vector2(caption_x,42)
        caption.size.x = caption_width
    panel.set_meta("cj10_header_layout",saved)
    title.position = Vector2(24.0+HEADER_CAP_LEFT,48.0-text_height*0.5)
    title.size = Vector2(width-HEADER_CAP_LEFT-HEADER_CAP_RIGHT,text_height)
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
static func native_quality_frame(icon: TextureRect, quality: int) -> void:
    if quality < 1 or quality > 4:
        return
    var art := native_texture("cj08_quality_frame")
    if art == null:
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
    var tints := [Color("a6c8ba"),Color("a5ded3"),Color("d1c1ee"),Color("fff0bf")]
    rim.modulate = tints[quality-1]
    rim.modulate.a = 0.70
    rim.show()

static func native_title(label: Label, face: Font, title_size: int) -> void:
    # Native text, no image of a dynamic name. Exact bundled font selection
    # stays with SECT_UI_THEME and the approved font staging script.
    label.add_theme_font_override("font",face)
    label.add_theme_font_size_override("font_size",title_size)
    label.add_theme_constant_override("outline_size",0)

static func native_component_theme(body: Font, strong: Font) -> Theme:
    if _native_theme != null:
        return _native_theme
    var theme := component_theme(body).duplicate() as Theme
    for role in ["CJNativePrimary","CJNativeTab","CJNativeTabSelected"]:
        theme.set_type_variation(role,"Button")
        var primary: bool = role == "CJNativePrimary"
        var selected: bool = role == "CJNativeTabSelected"
        var base := "button_normal" if primary else ("tab_selected" if selected else "tab_normal")
        var normal := native_style(base)
        if normal != null:
            theme.set_stylebox("normal",role,normal)
        var hover := native_style("button_hover" if primary else base,Color.WHITE if primary else Color(1.07,1.07,1.05))
        if hover != null:
            theme.set_stylebox("hover",role,hover)
        var press := native_style("button_pressed" if primary else base,Color.WHITE if primary else Color(0.86,0.91,0.90))
        if press != null:
            theme.set_stylebox("pressed",role,press)
            theme.set_stylebox("hover_pressed",role,press)
        # Keep the 39px tab artwork in disabled tabs, not the 44px action skin.
        var disabled := native_style("button_disabled" if primary else base,Color.WHITE if primary else Color(0.72,0.76,0.75,0.82))
        if disabled != null:
            theme.set_stylebox("disabled",role,disabled)
        var focus := flat(Color.TRANSPARENT,Color("b4eee5"),8)
        focus.draw_center = false
        focus.set_border_width_all(2)
        theme.set_stylebox("focus",role,focus)
        var ink := Color("263b37") if primary or selected else Color("f5f4e5")
        for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
            theme.set_color(key,role,ink)
        theme.set_color("font_disabled_color",role,Color("435c60") if primary or selected else Color("d3e0dc"))
        theme.set_font("font",role,strong)
        theme.set_font_size("font_size",role,16)
        theme.set_constant("icon_max_width",role,24)
    var tooltip := native_style("tooltip")
    if tooltip != null:
        theme.set_stylebox("panel","TooltipPanel",tooltip)
    theme.set_color("font_color","TooltipLabel",INK)
    theme.set_font("font","TooltipLabel",body)
    theme.set_font_size("font_size","TooltipLabel",14)
    _native_theme = theme
    return theme

static func native_button(button: Button, primary: bool, active: bool, body: Font, strong: Font) -> void:
    var theme := native_component_theme(body,strong)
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
    button.add_theme_constant_override("icon_max_width",24)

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

static func native_tooltip(control: Control, body: Font, strong: Font) -> void:
    # Existing tooltip text remains the sole authority for exact quantities.
    control.theme = native_component_theme(body,strong)

static func native_quality_label(label: Label, quality: int, strong: Font) -> void:
    # The host supplies its existing medicine Q value. No cross-mapping into
    # disciple rarity tiers, no invented tier or change to the label text.
    if quality < 1 or quality > 4:
        return
    var colors := [Color("415f56"),Color("28635d"),Color("635184"),Color("785b25")]
    label.add_theme_color_override("font_color",colors[quality-1])
    label.add_theme_font_override("font",strong)
