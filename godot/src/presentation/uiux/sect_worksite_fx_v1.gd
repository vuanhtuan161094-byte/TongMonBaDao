extends Control
## PU06: quiet production UI. A real receipt gets one short raster flourish.
## Routine work uses its progress bar; no continuous simulated sparks.
const SKIN = preload("res://src/presentation/uiux/imperial_ui02_skin.gd")
const QUALITY = preload("res://src/presentation/uiux/sect_quality_visual_v1.gd")
var working: bool = false
var receipt_glow: TextureRect
var receipt_tween: Tween

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    receipt_glow = TextureRect.new()
    receipt_glow.texture = SKIN.texture("vfx/gold_wisp")
    receipt_glow.position = Vector2(64,-36)
    receipt_glow.size = Vector2(55,44)
    receipt_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    receipt_glow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    receipt_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
    receipt_glow.hide()
    add_child(receipt_glow)

func set_activity(is_working: bool, _color: Color, _fx_mode: String = "jade_flow", _receipt_mode: String = "reward") -> void:
    working = is_working

func show_receipt_burst() -> void:
    if receipt_glow == null or receipt_glow.texture == null or not QUALITY.effects_enabled or QUALITY.reduced_motion:
        return
    if receipt_tween != null and receipt_tween.is_valid():
        receipt_tween.kill()
    receipt_glow.show()
    receipt_glow.modulate.a = 0.65
    receipt_tween = create_tween()
    receipt_tween.tween_property(receipt_glow,"modulate:a",0.0,0.55)
    receipt_tween.tween_callback(receipt_glow.hide)
