extends RefCounted
## Shared, presentation-only styles and compact controls for the three facility screens.
## All values shown by these helpers are supplied by the host screen/view model.

# Exact palette mirror of Imperial UI02: warm paper, dark jade, antique gold and cinnabar.
const INK := Color("f7f1e3")
const DEEP := Color("0c2827")
const SURFACE := Color("eee6d3")
const SURFACE_LIGHT := Color("f7f1e3")
const PAPER := Color("263a32")
const TEXT := Color("2b3e35")
const MUTED := Color("77715f")
const JADE := Color("2b5a48")
const GOLD := Color("c9a96a")
const RED := Color("a34b42")
const BLUE := Color("647f8a")
const BORDER := Color("c7b991")
const IMPERIAL_UI02 = preload("res://src/presentation/uiux/imperial_ui02_skin.gd")

const ICON_SCRIPT = preload("res://src/presentation/uiux/sect_ui_icon_v1.gd")
const ILLUSTRATION_SCRIPT = preload("res://src/presentation/uiux/sect_facility_art_v2.gd")

# A bundled, Vietnamese-capable font family is staged for native evidence
# and the Web export. Local checkout without the staged assets remains usable.
const DISPLAY_WINDOW_SIZE := 32
const DISPLAY_HALL_SIZE := 44
const UI_ART_PROFILE = preload("res://src/presentation/uiux/ui_art_profile.gd")
static var _fonts: Dictionary = {}

# Same native loader/cache for every style. Missing optional staged font
# falls back to the existing role; never downloads at runtime.
static func profile_font(profile: UI_ART_PROFILE, role: String) -> Font:
	var path := profile.font_path(role)
	var key := "profile:"+path
	if _fonts.has(key):
		return _fonts[key] as Font
	if not path.is_empty() and ResourceLoader.exists(path,"FontFile"):
		var face := ResourceLoader.load(path,"FontFile") as Font
		if face != null:
			_fonts[key] = face
			return face
	return font_face("title" if role == "display" else role)
static func font_face(role: String = "body") -> Font:
	if _fonts.has(role):
		return _fonts[role]
	# CJ10 owner-approved Charm Bold display identity. Never fetch at runtime.
	# Native acceptance is still open; only the debug Celestial review requests it.
	if role == "display":
		var display_path := "res://art/uiux/fonts/Charm-Bold.ttf"
		if ResourceLoader.exists(display_path,"FontFile"):
			var display_face := ResourceLoader.load(display_path,"FontFile") as Font
			if display_face != null:
				_fonts[role] = display_face
				return display_face
		return font_face("title")
	var file := "NotoSerif-Bold.ttf" if role == "title" else ("NotoSans-Bold.ttf" if role == "strong" else "NotoSans-Regular.ttf")
	var path := "res://art/uiux/fonts/" + file
	var face: Font
	if ResourceLoader.exists(path,"FontFile"):
		face = ResourceLoader.load(path,"FontFile") as Font
	if face == null:
		var fallback := SystemFont.new()
		fallback.font_names = PackedStringArray(["Noto Serif","Georgia","Noto Sans"] if role == "title" else ["Noto Sans","Arial","DejaVu Sans"])
		fallback.font_weight = 700 if role in ["strong","title"] else 400
		face = fallback
	_fonts[role] = face
	return face

# A dedicated rendered frame, with no baked text or gameplay values.
# Use only on focal surfaces; repeated items deliberately keep clean flat backgrounds.
const PREMIUM_FRAME = preload("res://art/uiux/premium/panel_jade_gold.webp")

const PREMIUM_JADE_BUTTON = preload("res://art/uiux/premium/button_jade.webp")
const PREMIUM_GOLD_BUTTON = preload("res://art/uiux/premium/button_gold.webp")
const PREMIUM_IVORY_BUTTON = preload("res://art/uiux/premium/button_ivory.webp")

static func facility_texture(key: String) -> Texture2D:
	var resolved := str({"main_hall":"hall","ren_than_duong":"training","alchemy_hall":"alchemy","linh_forest":"forest","spirit_field":"field","gate":"hall"}.get(key,key))
	var path := "res://art/uiux/premium/%s_scene.webp" % resolved
	if not ResourceLoader.exists(path,"Texture2D"):
		return null
	# ResourceLoader reuses live resources; avoid permanently pinning all twelve scenes.
	return ResourceLoader.load(path,"Texture2D") as Texture2D

static func scene_picture(key: String, min_size: Vector2) -> TextureRect:
	var picture := TextureRect.new()
	picture.name = "PremiumScenePicture"
	picture.set_meta("premium_facility_kind",key)
	picture.texture = facility_texture(key)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = min_size
	picture.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return picture

static func primary_button_skin(tint: Color = Color.WHITE, material: String = "jade") -> StyleBoxTexture:
	var skin := StyleBoxTexture.new()
	skin.texture = PREMIUM_GOLD_BUTTON if material == "gold" else (PREMIUM_IVORY_BUTTON if material == "ivory" else PREMIUM_JADE_BUTTON)
	skin.modulate_color = tint
	skin.set_texture_margin(SIDE_LEFT,19.0)
	skin.set_texture_margin(SIDE_RIGHT,19.0)
	skin.set_texture_margin(SIDE_TOP,10.0)
	skin.set_texture_margin(SIDE_BOTTOM,10.0)
	skin.set_content_margin(SIDE_LEFT,22.0)
	skin.set_content_margin(SIDE_RIGHT,22.0)
	skin.set_content_margin(SIDE_TOP,8.0)
	skin.set_content_margin(SIDE_BOTTOM,8.0)
	return skin

# Facility illustrations are optional presentation-only assets. Never block
# the existing game when an artwork has not yet been staged/imported.
static func add_facility_backdrop(parent: Control, key: String) -> void:
	var texture := facility_texture(key)
	if texture == null:
		return
	var art := TextureRect.new()
	art.name = "PremiumFacilityBackdrop"
	art.texture = texture
	# Preserve contrast behind the live forms while focal scene art stays vivid.
	art.modulate = Color(1,1,1,0.48)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(art)

static func apply_premium_frame(target: PanelContainer) -> void:
	var frame := StyleBoxTexture.new()
	frame.texture = PREMIUM_FRAME
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
		frame.set_texture_margin(side,18.0)
		frame.set_content_margin(side,16.0)
	frame.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	frame.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	target.add_theme_stylebox_override("panel",frame)

static func panel(node_name: String, accent: Color, tone: Color) -> PanelContainer:
	var result := PanelContainer.new()
	result.name = node_name
	var style := IMPERIAL_UI02.surface_style("quiet")
	style.bg_color = tone
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.shadow_color = Color(0.02,0.04,0.03,0.10)
	style.shadow_size = 0
	style.shadow_offset = Vector2(0, 2)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	result.add_theme_stylebox_override("panel", style)
	return result

static func label(text_value: String, font_size: int, color: Color, bold: bool) -> Label:
	var result := Label.new()
	result.text = text_value
	result.add_theme_font_size_override("font_size", font_size)
	result.add_theme_color_override("font_color", color)
	result.add_theme_font_override("font",font_face("title" if font_size >= 24 and bold else ("strong" if bold else "body")))
	result.add_theme_constant_override("outline_size",0)
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return result

static func button(text_value: String, primary: bool, accent: Color) -> Button:
	var result := Button.new()
	result.text = text_value
	result.custom_minimum_size = Vector2(52, 48)
	result.focus_mode = Control.FOCUS_ALL
	result.add_theme_font_size_override("font_size", 16)
	result.add_theme_font_override("font",font_face("strong" if primary else "body"))
	result.add_theme_color_override("font_color", INK if primary else TEXT)
	result.add_theme_color_override("font_hover_color", INK if primary else PAPER)
	result.add_theme_color_override("font_pressed_color", INK if primary else PAPER)
	result.add_theme_color_override("font_disabled_color", Color(0.48,0.46,0.41))
	result.add_theme_constant_override("outline_size",0)
	result.add_theme_stylebox_override("normal", _button_style(primary, accent, 0.78))
	result.add_theme_stylebox_override("hover", _button_style(primary, accent, 0.98))
	result.add_theme_stylebox_override("pressed", _button_style(primary, accent, 0.60))
	result.add_theme_stylebox_override("disabled", _button_style(false, BORDER, 0.35))
	if primary:
		result.add_theme_stylebox_override("normal",primary_button_skin())
		result.add_theme_stylebox_override("hover",primary_button_skin(Color(1.12,1.12,1.12)))
		result.add_theme_stylebox_override("pressed",primary_button_skin(Color(0.77,0.84,0.80)))
	else:
		result.add_theme_stylebox_override("normal",primary_button_skin(Color.WHITE,"ivory"))
		result.add_theme_stylebox_override("hover",primary_button_skin(Color(1.0,0.96,0.83),"ivory"))
	return result

static func section_heading(title: String, icon_kind: String, accent: Color) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(icon(icon_kind, 26, accent))
	var title_label := label(title, 19, PAPER, true)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title_label)
	return row

# FG06: use only the existing imported painted assets. Semantic category
# icons are not fabricated item portraits. Unmapped utility glyphs retain
# their old fallback instead of displaying an unrelated resource.
const COMMERCIAL_RASTER := {
	"hall":"facilities/main_hall","office":"resources/disciple_token",
	"rank":"resources/gold_orb","upgrade":"resources/manual",
	"person":"facilities/disciple","portrait":"facilities/disciple",
	"worker":"facilities/disciple","assignment":"facilities/disciple",
	"bed":"facilities/disciple_residence","build":"facilities/disciple_residence",
	"guide":"facilities/recruitment_altar","recruit_order":"resources/disciple_token",
	"gold":"resources/ling_stone","spirit_stone":"resources/ling_stone",
	"resource":"resources/cargo","wood":"resources/spirit_wood",
	"leaf":"resources/herb","ore":"resources/ore","root":"resources/body_orb",
	"manual":"resources/manual","sword":"resources/sword",
	"alchemy":"facilities/alchemy","warehouse":"facilities/warehouse",
	"map":"facilities/world_map","gate":"facilities/sect_gate"
}
static var _commercial_textures: Dictionary = {}

static func commercial_texture(kind: String) -> Texture2D:
	var key: String = str(COMMERCIAL_RASTER.get(kind,""))
	if key.is_empty():
		return null
	if not _commercial_textures.has(key):
		var path: String = "res://art/uiux/imperial_ui02/"+key+".png"
		_commercial_textures[key] = ResourceLoader.load(path,"Texture2D") as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	return _commercial_textures[key] as Texture2D

static func commercial_button_skin(primary: bool, active: bool = false, state: String = "normal") -> StyleBoxFlat:
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color("153b34") if primary or active else Color("eee6d3")
	skin.border_color = Color("c9a96a") if primary or active else Color("c7b991")
	if state == "hover":
		skin.bg_color = skin.bg_color.lightened(0.08)
	elif state == "pressed":
		skin.bg_color = skin.bg_color.darkened(0.10)
	elif state == "disabled":
		skin.bg_color = Color("ddd7c8")
		skin.border_color = Color("b8b09a")
	elif state == "focus":
		skin.bg_color = Color.TRANSPARENT
		skin.border_color = Color("ead09a")
	skin.set_border_width_all(2 if active or state == "focus" else 1)
	skin.set_corner_radius_all(6)
	skin.content_margin_left = 10
	skin.content_margin_right = 10
	skin.content_margin_top = 5
	skin.content_margin_bottom = 5
	return skin

static func commercial_button(text_value: String, primary: bool, accent: Color) -> Button:
	var result := Button.new()
	result.text = text_value
	result.tooltip_text = text_value
	result.custom_minimum_size = Vector2(52,40)
	result.focus_mode = Control.FOCUS_ALL
	result.clip_text = true
	result.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	result.add_theme_font_override("font",font_face("strong" if primary else "body"))
	result.add_theme_font_size_override("font_size",15)
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		result.add_theme_color_override(key,Color("f7f0dd") if primary else TEXT)
	result.add_theme_color_override("font_disabled_color",Color("6b6c60"))
	for state in ["normal","hover","pressed","disabled","focus"]:
		var style := commercial_button_skin(primary,false,state)
		if primary and state not in ["disabled","focus"]:
			style.border_color = accent.lightened(0.18)
		result.add_theme_stylebox_override(state,style)
	return result

static func commercial_tab(button: Button, active: bool, kind: String) -> void:
	var art := commercial_texture(kind)
	if art != null:
		button.icon = art
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width",24)
		button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.tooltip_text = button.text
	button.clip_text = true
	button.add_theme_font_size_override("font_size",15)
	button.add_theme_constant_override("h_separation",7)
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		button.add_theme_color_override(key,Color("f5de9d") if active else Color("e9ece0"))
	for state in ["normal","hover","pressed","focus"]:
		var skin := commercial_button_skin(true,active,state)
		if not active and state != "focus":
			skin.bg_color = Color("1b3732").lightened(0.08 if state == "hover" else 0.0)
			skin.border_color = Color("58796e")
		button.add_theme_stylebox_override(state,skin)

static func icon(icon_kind: String, size: int = 24, accent: Color = GOLD) -> Control:
	var painted := commercial_texture(icon_kind)
	if painted != null:
		var raster := TextureRect.new()
		raster.name = "CommercialRasterIcon"
		raster.texture = painted
		raster.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		raster.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		raster.custom_minimum_size = Vector2(size,size)
		raster.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		raster.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		raster.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return raster
	var result = ICON_SCRIPT.new()
	result.kind = icon_kind
	result.tint = accent
	result.custom_minimum_size = Vector2(size, size)
	return result

static func metric_card(title: String, value: String, icon_kind: String, accent: Color) -> PanelContainer:
	var card := panel("MetricCard", accent, SURFACE_LIGHT)
	card.custom_minimum_size = Vector2(142, 66)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 9)
	row.add_child(icon(icon_kind, 30, accent))
	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 1)
	var title_label := label(title, 12, MUTED, false)
	title_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_label.tooltip_text = title
	stack.add_child(title_label)
	var value_label := label(value, 19, TEXT, true)
	value_label.tooltip_text = value
	value_label.name = "MetricValue"
	value_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	value_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	stack.add_child(value_label)
	row.add_child(stack)
	card.add_child(row)
	return card

static func portrait_slot(display_name: String, texture_value: Variant, size: Vector2) -> PanelContainer:
	var card := panel("PortraitSlot", GOLD, SURFACE_LIGHT)
	card.custom_minimum_size = size
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if texture_value is Texture2D:
		var texture_rect := TextureRect.new()
		texture_rect.texture = texture_value
		texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		texture_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		card.add_child(texture_rect)
	else:
		# Do not render the repeated first letter of "Chưa bổ nhiệm" as a fake portrait.
		# A neutral silhouette is used only when the host supplies no real texture.
		var placeholder := label("—",20,MUTED,false)
		placeholder.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		placeholder.name = "UnassignedPortraitGlyph"
		placeholder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		placeholder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		card.add_child(placeholder)
	return card

static func resource_item(resource_name: String, amount: String, icon_kind: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.add_child(icon(icon_kind, 22, GOLD))
	var name_label := label(resource_name, 14, MUTED, false)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(name_label)
	var amount_label := label(amount, 15, TEXT, true)
	amount_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	amount_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(amount_label)
	return row

static func illustration(kind: String) -> Control:
	var result = ILLUSTRATION_SCRIPT.new()
	result.facility_kind = kind
	result.custom_minimum_size = Vector2(300, 185)
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	result.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return result

static func _button_style(primary: bool, accent: Color, opacity: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = accent.lerp(Color(0.12,0.20,0.15),0.15) if primary else Color(0.99,0.98,0.95)
	if not primary:
		style.bg_color = style.bg_color.lerp(SURFACE_LIGHT,1.0-opacity)
	style.border_color = accent if primary else BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.shadow_color = Color(0.025, 0.035, 0.032, 0.42)
	style.shadow_size = 0
	style.shadow_offset = Vector2(0, 2)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style
