extends RefCounted
## FG10 candidate: asset-backed Trang Bi only. No command, data or Save authority.
## Textures are original separate raster assets; source manifest outside Godot.
const ART := {
    "stage": preload("res://art/uiux/imperial_ui02/fg10_golden/stage.webp"),
    "shell": preload("res://art/uiux/imperial_ui02/fg10_golden/shell.png"),
    "content": preload("res://art/uiux/imperial_ui02/fg10_golden/content.png"),
    "portrait_frame": preload("res://art/uiux/imperial_ui02/fg10_golden/portrait_frame.png"),
    "nameplate": preload("res://art/uiux/imperial_ui02/fg10_golden/nameplate.png"),
    "roster_normal": preload("res://art/uiux/imperial_ui02/fg10_golden/roster_normal.png"),
    "roster_selected": preload("res://art/uiux/imperial_ui02/fg10_golden/roster_selected.png"),
    "tab_normal": preload("res://art/uiux/imperial_ui02/fg10_golden/tab_normal.png"),
    "tab_hover": preload("res://art/uiux/imperial_ui02/fg10_golden/tab_hover.png"),
    "tab_selected": preload("res://art/uiux/imperial_ui02/fg10_golden/tab_selected.png"),
    "tab_pressed": preload("res://art/uiux/imperial_ui02/fg10_golden/tab_pressed.png"),
    "tab_disabled": preload("res://art/uiux/imperial_ui02/fg10_golden/tab_disabled.png"),
    "tab_focus": preload("res://art/uiux/imperial_ui02/fg10_golden/tab_focus.png"),
    "slot_empty": preload("res://art/uiux/imperial_ui02/fg10_golden/slot_empty.png"),
    "slot_occupied": preload("res://art/uiux/imperial_ui02/fg10_golden/slot_occupied.png"),
    "slot_selected": preload("res://art/uiux/imperial_ui02/fg10_golden/slot_selected.png"),
    "slot_locked": preload("res://art/uiux/imperial_ui02/fg10_golden/slot_locked.png"),
    "ornament": preload("res://art/uiux/imperial_ui02/fg10_golden/ornament.png"),
}
static var _styles: Dictionary = {}

static func _skin(key: String, margin: float, content: Vector4, center: bool = true) -> StyleBoxTexture:
    var cache_key := "%s:%s:%s:%s" % [key,margin,content,center]
    if _styles.has(cache_key):
        return _styles[cache_key] as StyleBoxTexture
    var box := StyleBoxTexture.new()
    box.texture = ART[key] as Texture2D
    box.draw_center = center
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
        box.set_texture_margin(side,margin)
        box.set_content_margin(side,content[side])
    if key == "tab_pressed":
        box.modulate_color = Color(0.84,0.88,0.80,1.0)
    _styles[cache_key] = box
    return box

static func _button(button: Button, active: bool) -> void:
    var inset := Vector4(5,2,5,2)
    button.add_theme_stylebox_override("normal",_skin("tab_selected" if active else "tab_normal",20,inset))
    button.add_theme_stylebox_override("hover",_skin("tab_selected" if active else "tab_hover",20,inset))
    button.add_theme_stylebox_override("pressed",_skin("tab_pressed",20,inset))
    button.add_theme_stylebox_override("disabled",_skin("tab_disabled",20,inset))
    button.add_theme_stylebox_override("focus",_skin("tab_focus",20,inset,false))
    # New selected material is dark antique metal, not previous bright gold fill.
    button.add_theme_color_override("font_color",Color("fff0ba") if active else Color("f2ecda"))
    button.add_theme_color_override("font_hover_color",Color("fff0ba"))
    button.add_theme_color_override("font_pressed_color",Color("fff0ba"))
    button.add_theme_color_override("font_disabled_color",Color("abb0a0"))

static func _picture(parent: Control, node_name: String, texture: Texture2D, bounds: Rect2) -> TextureRect:
    var node := parent.get_node_or_null(node_name) as TextureRect
    if node == null:
        node = TextureRect.new()
        node.name = node_name
        parent.add_child(node)
    node.texture = texture
    node.mouse_filter = Control.MOUSE_FILTER_IGNORE
    node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    node.position = bounds.position
    node.size = bounds.size
    node.self_modulate = Color.WHITE
    return node

static func apply_profile(panel: Panel, portrait: Control, active_tab: String) -> void:
    panel.add_theme_stylebox_override("panel",_skin("shell",24,Vector4(8,8,8,8)))
    if portrait != null:
        var showcase := portrait.get_parent() as Control
        if showcase != null:
            var stage := _picture(showcase,"FG10PaintedPortraitStage",ART["stage"] as Texture2D,Rect2(8,8,284,236))
            showcase.move_child(stage,0)
            var cloud := showcase.get_node_or_null("FG10StageCloud") as Control
            if cloud != null:
                cloud.hide()
            if portrait is TextureRect:
                # Keep original image and full-body proportions; align with stage ground.
                portrait.position = Vector2(8,-8)
            var crystal := showcase.get_node_or_null("VIS02CrystalArtwork") as Control
            # Preserve original quality effects, avoiding a second decorative frame
            # over the active celestial crystal artwork.
            if crystal == null or not crystal.visible:
                var trim := NinePatchRect.new()
                trim.name = "FG10GoldenPortraitTrim"
                trim.texture = ART["portrait_frame"] as Texture2D
                trim.draw_center = false
                trim.mouse_filter = Control.MOUSE_FILTER_IGNORE
                trim.patch_margin_left = 24
                trim.patch_margin_top = 24
                trim.patch_margin_right = 24
                trim.patch_margin_bottom = 24
                trim.position = Vector2(7,6)
                trim.size = Vector2(286,240)
                showcase.add_child(trim)
            var plate := showcase.get_node_or_null("ProfileIdentityBackdrop") as Panel
            if plate != null:
                plate.add_theme_stylebox_override("panel",_skin("nameplate",22,Vector4(7,5,7,5)))
                for n in plate.get_children():
                    if n is TextureRect and str(n.name).begins_with("FG10IdentityCorner"):
                        n.hide()
    var roster := panel.find_child("DeepDiscipleRoster",true,false) as VBoxContainer
    if roster != null:
        for node in roster.get_children():
            if not node is Button:
                continue
            var entry := node as Button
            var prior := entry.get_theme_stylebox("normal") as StyleBoxFlat
            # Selection is read from the existing canonical selected presentation.
            var selected := prior != null and prior.bg_color.is_equal_approx(Color(0.31,0.42,0.35,1.0))
            var inset := Vector4(7,5,7,5)
            entry.add_theme_stylebox_override("normal",_skin("roster_selected" if selected else "roster_normal",22,inset))
            entry.add_theme_stylebox_override("hover",_skin("roster_selected" if selected else "roster_normal",22,inset))
            entry.add_theme_stylebox_override("focus",_skin("roster_selected",22,inset,false))
    for node in panel.get_children():
        if node is Button:
            var button := node as Button
            if button.size.y >= 40.0:
                _button(button,str(button.name).begins_with("DeepDiscipleTab_") and button.text == active_tab)
    var scroll := panel.find_child("DiscipleTabContentScroll",true,false) as ScrollContainer
    if scroll == null:
        return
    var details := scroll.get_parent() as Panel
    if details == null:
        return
    details.add_theme_stylebox_override("panel",_skin("content",24,Vector4(7,5,7,5)))
    var painted := details.get_node_or_null("FG10PaintedContentMaterial") as TextureRect
    if painted != null:
        painted.self_modulate = Color(0.67,0.75,0.71,0.16)
    _picture(details,"FG10HeadingLotus",ART["ornament"] as Texture2D,Rect2(details.size.x-154,10,136,28))
    for node in details.get_children():
        if node is Button and (node as Button).size.y >= 40.0:
            _button(node as Button,false)

static func apply_gear_slot(button: Button, selected: bool, equipped: bool, locked: bool, grade: Color) -> void:
    var key := "slot_selected" if selected else ("slot_locked" if locked else ("slot_occupied" if equipped else "slot_empty"))
    var inset := Vector4(3,2,3,2)
    button.add_theme_stylebox_override("normal",_skin(key,22,inset))
    button.add_theme_stylebox_override("hover",_skin(key,22,inset))
    button.add_theme_stylebox_override("pressed",_skin(key,22,inset))
    button.add_theme_stylebox_override("focus",_skin("slot_selected",22,inset,false))
    var marker := button.get_node_or_null("FG10ActualGrade") as ColorRect
    if marker == null:
        marker = ColorRect.new()
        marker.name = "FG10ActualGrade"
        marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
        marker.position = Vector2(8,8)
        marker.size = Vector2(5,5)
        button.add_child(marker)
    marker.visible = equipped
    marker.color = grade
