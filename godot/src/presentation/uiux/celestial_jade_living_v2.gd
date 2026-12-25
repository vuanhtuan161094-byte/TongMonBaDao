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
static func set_frame_motion(panel: Panel, enabled: bool, animate: bool) -> void:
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
    var positions := [Vector2(8,8),Vector2(8+w-3,8),Vector2(8,8+h-3),Vector2(8,8)]
    var spans := [w,h,w,h]
    var starts := [0.0,w,w+h,2.0*w+h]
    var is_vertical := side % 2 == 1
    strip.position = positions[side]
    strip.size = Vector2(3,h) if is_vertical else Vector2(w,3)
    var mat := strip.material as ShaderMaterial
    mat.set_shader_parameter("span_px",spans[side])
    mat.set_shader_parameter("start_px",starts[side])
    mat.set_shader_parameter("perimeter_px",2.0*(w+h))
    mat.set_shader_parameter("vertical",is_vertical)
    mat.set_shader_parameter("reverse",side >= 2)
