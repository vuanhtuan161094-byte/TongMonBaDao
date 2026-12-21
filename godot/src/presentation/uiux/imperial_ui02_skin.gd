extends RefCounted
## Presentation-only integration. Existing buttons, values and command connections remain authoritative.
const ROOT := "res://art/uiux/imperial_ui02/"
# One shared material grammar for HUD, navigation, facilities and management.
# Existing raster assets remain the source of the frame and icon artwork.
const PALETTE := {
    "jade_deep": Color("0c2827"),
    "jade": Color("153b34"),
    "jade_lift": Color("234a3f"),
    "jade_edge": Color("587568"),
    "gold": Color("c9a96a"),
    "gold_light": Color("ead09a"),
    "ivory": Color("eee6d3"),
    "ivory_light": Color("f7f1e3"),
    "ink": Color("263a32"),
    "muted": Color("77715f"),
    "cinnabar": Color("a34b42"),
    "line": Color("c7b991")
}
const TYPE_SCALE := {"caption":12,"body":14,"body_strong":15,"section":20,"title":28,"hero":34}
const SPACE := {"xs":4,"sm":8,"md":12,"lg":16,"xl":24}
const FX := preload("res://src/presentation/uiux/imperial_ui02_fx.gd")
const FACILITY := {"main_hall":"main_hall","residence":"disciple_residence","guidance":"recruitment_altar","cultivation":"cultivation_altar","ren_than_duong":"body_training","medicine":"medicine_hall","alchemy_hall":"alchemy","forge":"forge","mine":"mine","linh_forest":"forest","spirit_field":"field","warehouse":"warehouse","gate":"sect_gate"}
const GLYPHS := {"spirit_stone":"resources/ling_stone","wood":"resources/spirit_wood","leaf":"resources/herb","ore":"resources/ore","resource":"resources/cargo","recruit_order":"resources/disciple_token","bed":"facilities/disciple_residence","guide":"facilities/recruitment_altar","gate":"facilities/sect_gate","hall":"facilities/main_hall","temple":"facilities/main_hall","person":"facilities/disciple","portrait":"facilities/disciple","worker":"facilities/disciple","map":"facilities/world_map","hunt":"facilities/pve","warehouse":"facilities/warehouse"}
const ITEMS := {"spirit_stone":"ling_stone","thanh_thiet":"ore","huyen_thiet":"dark_ore","linh_moc":"spirit_wood","thanh_linh_thao":"herb","hoi_xuan_dan":"jade_pills","tu_khi_dan":"blue_orb","linh_tuy":"spirit_flask","yeu_dan":"fire_core"}
static var _cache: Dictionary = {}
static var _style_cache: Dictionary = {}
static var _nav_style_cache: Dictionary = {}
static var _global_nav_cache: Dictionary = {}

static func texture(key: String) -> Texture2D:
    if key.is_empty():
        return null
    if not _cache.has(key):
        var path := ROOT+key+".png"
        _cache[key] = load(path) as Texture2D if ResourceLoader.exists(path) else null
    return _cache[key] as Texture2D

static func glyph(kind: String) -> Texture2D:
    return texture(str(GLYPHS.get(kind,"")))

static func item(resource_id: StringName) -> Texture2D:
    return texture("resources/"+str(ITEMS[str(resource_id)])) if ITEMS.has(str(resource_id)) else null

static func _style(key: String, m: Vector4, content: Vector4, tint: Color = Color.WHITE) -> StyleBoxTexture:
    var cache_key := "%s|%s|%s|%s" % [key,str(m),str(content),str(tint)]
    if _style_cache.has(cache_key):
        return _style_cache[cache_key] as StyleBoxTexture
    var tex := texture(key)
    if tex == null:
        return null
    var s := StyleBoxTexture.new()
    s.texture = tex
    s.modulate_color = tint
    s.set_texture_margin(SIDE_LEFT,m.x)
    s.set_texture_margin(SIDE_TOP,m.y)
    s.set_texture_margin(SIDE_RIGHT,m.z)
    s.set_texture_margin(SIDE_BOTTOM,m.w)
    s.set_content_margin(SIDE_LEFT,content.x)
    s.set_content_margin(SIDE_TOP,content.y)
    s.set_content_margin(SIDE_RIGHT,content.z)
    s.set_content_margin(SIDE_BOTTOM,content.w)
    _style_cache[cache_key] = s
    return s

static func surface_style(role: String = "paper", state: String = "normal") -> StyleBoxFlat:
    var fill: Color = PALETTE["ivory"]
    var edge: Color = PALETTE["line"]
    match role:
        "shell":
            fill = PALETTE["jade_deep"]
            edge = PALETTE["gold"]
        "jade", "metric":
            fill = PALETTE["jade"]
            edge = PALETTE["jade_edge"]
        "selected":
            fill = PALETTE["jade_lift"]
            edge = PALETTE["gold"]
        "quiet":
            fill = PALETTE["ivory_light"]
            edge = Color(0,0,0,0)
        "warning":
            fill = Color("f2e7d8")
            edge = PALETTE["cinnabar"]
    if state == "hover":
        edge = PALETTE["gold_light"]
        fill = fill.lightened(0.045)
    elif state == "pressed":
        fill = fill.darkened(0.055)
    elif state == "disabled":
        fill = fill.darkened(0.035)
        edge = PALETTE["muted"]
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = edge
    style.set_border_width_all(0 if role == "quiet" else 1)
    style.set_corner_radius_all(8)
    style.shadow_color = Color(0.02,0.04,0.03,0.16)
    style.shadow_size = 0 if role in ["quiet","metric"] else 2
    style.shadow_offset = Vector2(0,2)
    style.content_margin_left = 10
    style.content_margin_right = 10
    style.content_margin_top = 8
    style.content_margin_bottom = 8
    return style

static func skin_surface(target: Control, role: String = "paper", state: String = "normal") -> void:
    target.add_theme_stylebox_override("panel",surface_style(role,state))

static func skin_button(button: Button, primary: bool, glyph_offset: bool = false) -> void:
    var key := "ui/gold_button" if primary else "ui/jade_button"
    var inset := Vector4(43,2,5,2) if glyph_offset else Vector4(5,2,5,2)
    var margin := Vector4(28,14,28,14)
    for state in ["normal","hover","pressed","disabled"]:
        var tint := Color.WHITE
        if state == "hover": tint = Color(1.12,1.12,1.12)
        elif state == "pressed": tint = Color(0.82,0.87,0.84)
        elif state == "disabled": tint = Color(0.72,0.74,0.68,0.82)
        var s := _style(key,margin,inset,tint)
        if s != null:
            button.add_theme_stylebox_override(state,s)
    var focus := StyleBoxFlat.new()
    focus.bg_color = Color(0,0,0,0)
    focus.border_color = PALETTE["gold_light"]
    focus.set_border_width_all(2)
    focus.set_corner_radius_all(6)
    button.add_theme_stylebox_override("focus",focus)
    var foreground: Color = PALETTE["ink"] if primary else PALETTE["ivory_light"]
    for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
        button.add_theme_color_override(state,foreground)
    button.add_theme_color_override("font_disabled_color",PALETTE["muted"])

static func skin_panel(panel: Control, parchment: bool = false) -> void:
    var key := "ui/parchment_panel" if parchment else "ui/jade_panel"
    var s := _style(key,Vector4(34,60,34,35),Vector4(10,10,10,10))
    if s != null:
        panel.add_theme_stylebox_override("panel",s)
    # Small source-art corner accents at the frame edge; preserve content
    # geometry and all original input/command handlers.
    if not parchment and panel.size.x >= 200.0 and panel.size.y >= 120.0:
        var corner := _picture(panel,"ImperialFrameGoldCorner","ui/gold_corner",Vector2.ZERO,Vector2(22,22))
        if corner != null:
            corner.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
            corner.offset_left = -25.0
            corner.offset_top = -25.0
            corner.offset_right = -3.0
            corner.offset_bottom = -3.0
            corner.modulate.a = 0.72

static func skin_progress(bar: ProgressBar) -> void:
    # Native range/value retained; only visual style changes. No fixed painted value.
    var bg := _style("layers/progress_track",Vector4(6,2,6,2),Vector4(1,1,1,1))
    var fill := _style("layers/progress_fill_strip",Vector4(3,2,3,2),Vector4(0,0,0,0))
    if bg != null and fill != null:
        bar.add_theme_stylebox_override("background",bg)
        bar.add_theme_stylebox_override("fill",fill)

# Compact navigation uses a real filled surface, not an elongated painted
# ornament stretched across a 30px control. Retain the hand-painted glyph.
static func _nav_style(active: bool, state: String, external_glyph: bool) -> StyleBoxFlat:
    var key := "%s|%s|%s" % [str(active),state,str(external_glyph)]
    if _nav_style_cache.has(key):
        return _nav_style_cache[key] as StyleBoxFlat
    var style := StyleBoxFlat.new()
    style.bg_color = PALETTE["jade_lift"] if active else PALETTE["jade_deep"]
    style.border_color = PALETTE["gold"] if active else PALETTE["jade_edge"]
    if state == "hover":
        style.bg_color = PALETTE["jade_lift"] if active else PALETTE["jade"]
        style.border_color = PALETTE["gold_light"]
    elif state == "pressed":
        style.bg_color = Color("102f2b")
        style.border_color = PALETTE["gold_light"]
    elif state == "focus":
        style.draw_center = false
        style.border_color = PALETTE["gold_light"]
    style.set_border_width_all(2 if active or state == "focus" else 1)
    style.set_corner_radius_all(7 if external_glyph else 5)
    if state != "focus":
        style.shadow_color = Color(0.02,0.07,0.06,0.48)
        style.shadow_size = 2
        style.shadow_offset = Vector2(0,2)
        style.border_width_bottom = 2
    style.content_margin_left = 43.0 if external_glyph else 7.0
    style.content_margin_right = 21.0 if external_glyph else 6.0
    style.content_margin_top = 3.0
    style.content_margin_bottom = 3.0
    _nav_style_cache[key] = style
    return style

static func skin_navigation(button: Button, active: bool, external_glyph: bool = false) -> void:
    for state in ["normal","hover","pressed","focus"]:
        button.add_theme_stylebox_override(state,_nav_style(active,state,external_glyph))
    var ink: Color = PALETTE["gold_light"] if active else PALETTE["ivory_light"]
    for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
        button.add_theme_color_override(state,ink)
    button.add_theme_constant_override("h_separation",6)
    button.alignment = HORIZONTAL_ALIGNMENT_CENTER if external_glyph else HORIZONTAL_ALIGNMENT_LEFT
    button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
    button.clip_text = true
    # Keep the painted ornament separate from the readable filled surface.
    # The bottom bar reserves a right margin, so it cannot overlap the label.
    if external_glyph:
        var accent := _picture(button,"ImperialNavGoldCorner","ui/gold_corner",Vector2.ZERO,Vector2(16,16))
        if accent != null:
            accent.set_anchors_preset(Control.PRESET_TOP_RIGHT)
            accent.offset_left = -19.0
            accent.offset_right = -3.0
            accent.offset_top = 3.0
            accent.offset_bottom = 19.0
            accent.visible = active
            accent.modulate.a = 0.95

# Global navigation is a different component from compact facility tabs.
# One selection underline, quiet unselected states, and no stretched ornaments.
static func global_nav_style(active: bool, interaction: String) -> StyleBoxFlat:
    var key := "%s/%s" % [str(active),interaction]
    if _global_nav_cache.has(key):
        return _global_nav_cache[key] as StyleBoxFlat
    var style := StyleBoxFlat.new()
    style.bg_color = Color("183e36") if active else Color("102e2b")
    if interaction == "hover":
        style.bg_color = Color("285349") if active else Color("20483e")
    elif interaction == "pressed":
        style.bg_color = Color("0a201e")
    elif interaction == "disabled":
        style.bg_color = Color("102725")
    style.set_corner_radius_all(6)
    style.border_color = PALETTE["gold_light"] if active else Color("35534b")
    style.border_width_bottom = 3 if active else 0
    if interaction == "focus":
        style.draw_center = false
        style.border_color = PALETTE["gold_light"]
        style.set_border_width_all(2)
    style.content_margin_left = 42
    style.content_margin_right = 18
    style.content_margin_top = 6
    style.content_margin_bottom = 6
    _global_nav_cache[key] = style
    return style

static func skin_global_navigation(button: Button, active: bool) -> void:
    for interaction in ["normal","hover","pressed","focus","disabled"]:
        button.add_theme_stylebox_override(interaction,global_nav_style(active,interaction))
    var ink: Color = PALETTE["gold_light"] if active else PALETTE["ivory_light"]
    for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
        button.add_theme_color_override(state,ink)
    button.add_theme_color_override("font_disabled_color",Color("82948b"))
    button.add_theme_constant_override("h_separation",12)
    button.add_theme_constant_override("icon_max_width",40)
    button.alignment = HORIZONTAL_ALIGNMENT_LEFT
    button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
    button.expand_icon = true
    button.clip_text = true
    button.set_meta("ui_foundation_selected",active)

static func skin_tab(button: Button, key: String, active: bool) -> void:
    skin_navigation(button,active)
    if FACILITY.has(key):
        var tex := texture("facilities/"+str(FACILITY[key]))
        if tex != null:
            button.icon = tex
            button.expand_icon = true
            button.add_theme_constant_override("icon_max_width",22)

static func _picture(parent: Control, node_name: String, key: String, at: Vector2, extent: Vector2) -> TextureRect:
    var tex := texture(key)
    if tex == null:
        return null
    var node := parent.get_node_or_null(node_name) as TextureRect
    if node == null:
        node = TextureRect.new()
        node.name = node_name
        node.mouse_filter = Control.MOUSE_FILTER_IGNORE
        node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        parent.add_child(node)
    node.texture = tex
    node.position = at
    node.size = extent
    return node

# These chips are views of the two existing ledger fields, not new currencies.
# Keep the approved painted icon distinct from the live label and exact tooltip.
static func _hud_balance_chip(top: Control, key: String, caption: String, icon_key: String, at: Vector2, extent: Vector2) -> void:
    var chip := top.get_node_or_null(key) as Panel
    if chip == null:
        chip = Panel.new()
        chip.name = key
        chip.mouse_filter = Control.MOUSE_FILTER_PASS
        top.add_child(chip)
    chip.position = at
    chip.size = extent
    var metric := surface_style("metric")
    metric.set_border_width_all(0)
    metric.set_corner_radius_all(5)
    chip.add_theme_stylebox_override("panel",metric)
    _picture(chip,"LedgerIcon",icon_key,Vector2(5,2),Vector2(36,36))
    for entry in [{"name":"Caption","text":caption,"font":12,"y":1,"h":16,"ink":Color("c7c5ad")},{"name":"Amount","text":"","font":19,"y":16,"h":23,"ink":Color("f4e6c6")}]:
        var label := chip.get_node_or_null(str(entry["name"])) as Label
        if label == null:
            label = Label.new()
            label.name = str(entry["name"])
            label.mouse_filter = Control.MOUSE_FILTER_IGNORE
            chip.add_child(label)
        label.text = str(entry["text"])
        label.position = Vector2(45,float(entry["y"]))
        label.size = Vector2(extent.x-52,float(entry["h"]))
        label.clip_text = true
        label.add_theme_font_size_override("font_size",int(entry["font"]))
        label.add_theme_color_override("font_color",Color(entry["ink"]))

static func sync_hud_values(resource_label: Label, treasury_text: String, stone_text: String, treasury_exact: String, stone_exact: String, detail: String) -> bool:
    var top := resource_label.get_parent() as Control
    if top == null:
        return false
    var treasury := top.get_node_or_null("ImperialTreasuryChip/Amount") as Label
    var stone := top.get_node_or_null("ImperialStoneChip/Amount") as Label
    if treasury == null or stone == null:
        return false
    treasury.text = treasury_text
    stone.text = stone_text
    (treasury.get_parent() as Control).tooltip_text = "Quỹ tông môn: "+treasury_exact
    (stone.get_parent() as Control).tooltip_text = "Linh Thạch: "+stone_exact
    resource_label.text = detail
    # The superclass briefly writes a two-line ledger, which can grow a
    # Label's minimum height. Restore the single-line bounds after text settles.
    resource_label.size = Vector2(380,24)
    resource_label.set_deferred("size",Vector2(380,24))
    # Keep the complete canonical Warehouse tooltip supplied by super.
    return true

static func skin_hud(root: Control, resource_label: Label, time_label: Label) -> void:
    var top := resource_label.get_parent() as Control
    if top != null:
        var header := StyleBoxFlat.new()
        header.bg_color = PALETTE["jade_deep"]
        header.border_color = PALETTE["gold"]
        header.border_width_bottom = 2
        top.add_theme_stylebox_override("panel",header)
        _picture(top,"ImperialUI02Emblem","ui/sect_emblem",Vector2(9,1),Vector2(65,69))
        var logo := _picture(top,"ImperialUI02Logo","ui/logo",Vector2(76,0),Vector2(218,70))
        if logo != null:
            for child in top.get_children():
                if child is Label and (child as Label).text == "TÔNG MÔN BÁ ĐẠO":
                    child.hide()
            time_label.position = Vector2(310,6)
            time_label.size = Vector2(380,26)
            time_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
            time_label.add_theme_font_size_override("font_size",TYPE_SCALE["body"])
            time_label.clip_text = true
        var legacy_stone := top.get_node_or_null("ImperialUI02SpiritStone") as Control
        if legacy_stone != null:
            legacy_stone.hide()
        _hud_balance_chip(top,"ImperialTreasuryChip","Quỹ tông môn","resources/gold_orb",Vector2(833,15),Vector2(205,40))
        _hud_balance_chip(top,"ImperialStoneChip","Linh Thạch","resources/ling_stone",Vector2(1044,15),Vector2(222,40))
        # Secondary live status shares the time group, not the lower edge.
        resource_label.position = Vector2(310,39)
        resource_label.autowrap_mode = TextServer.AUTOWRAP_OFF
        resource_label.size = Vector2(380,24)
        resource_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        resource_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
        resource_label.add_theme_color_override("font_color",PALETTE["ivory_light"])
        resource_label.add_theme_font_size_override("font_size",TYPE_SCALE["body"])
        resource_label.clip_text = true
        resource_label.mouse_filter = Control.MOUSE_FILTER_PASS
    var bottom := root.get_node_or_null("PlayerBottomBar") as Control
    if bottom != null:
        var index := 0
        for child in bottom.get_children():
            if child is Button:
                skin_global_navigation(child as Button,index == 0)
                index += 1

static func fx_node(parent: Control, name: String, at: Vector2, extent: Vector2) -> Control:
    var n := parent.get_node_or_null(name) as Control
    if n == null:
        n = FX.new()
        n.name = name
        n.mouse_filter = Control.MOUSE_FILTER_IGNORE
        parent.add_child(n)
    n.position = at
    n.size = extent
    return n

static func skin_dock(dock: Control, manage: Button) -> void:
    skin_panel(dock)
    skin_button(manage,true)
    var ring := fx_node(dock,"ImperialUI02SelectedRing",Vector2(8,6),Vector2(86,86))
    dock.move_child(ring,0)
    ring.call("set_context","selection_ring",true)

static func sync_facility(panel: Control, destination: String, active: bool) -> void:
    if panel == null:
        return
    var stage := panel.get_node_or_null("BuildingOperationArtFrame/BuildingOperationArt") as Control
    if stage == null:
        return
    # Verified Art02 working authority covers mine/forest/field/alchemy only.
    var mode := str({"mine":"mine","linh_forest":"jade_flow","spirit_field":"jade_flow","alchemy_hall":"alchemy"}.get(destination,""))
    var extent := Vector2(84,84)
    var n := fx_node(stage,"ImperialUI02FacilityFlow",Vector2(maxf(0,stage.size.x-90),maxf(0,stage.size.y-90)),extent)
    n.call("set_context",mode,active and not mode.is_empty())
    n.visible = active and not mode.is_empty()
