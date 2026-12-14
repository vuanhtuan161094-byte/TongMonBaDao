extends Control
## Real accepted receipts only; no simulated production, fake work or combat VFX.
const SKIN = preload("res://src/presentation/uiux/imperial_ui02_skin.gd")
const QUALITY = preload("res://src/presentation/uiux/sect_quality_visual_v1.gd")
var working: bool = false
var receipt_glow: TextureRect
var receipt_accent: TextureRect
var receipt_tween: Tween

func _layer(key: String, at: Vector2, extent: Vector2) -> TextureRect:
    var node:=TextureRect.new()
    node.texture=SKIN.texture(key)
    node.position=at
    node.size=extent
    node.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    node.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    node.mouse_filter=Control.MOUSE_FILTER_IGNORE
    node.hide()
    add_child(node)
    return node

func _ready() -> void:
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    receipt_glow=_layer("vfx/gold_wisp",Vector2(54,-33),Vector2(68,40))
    receipt_accent=_layer("layers/gold_spark",Vector2(86,-27),Vector2(20,20))

func set_activity(is_working: bool, _color: Color, _fx_mode: String="jade_flow", _receipt_mode: String="reward") -> void:
    working=is_working

func show_receipt_burst(event: Dictionary={}) -> void:
    if receipt_glow==null or receipt_glow.texture==null or not QUALITY.effects_enabled or QUALITY.reduced_motion:
        return
    if receipt_tween!=null and receipt_tween.is_valid():
        receipt_tween.kill()
    var has_output: bool=int(event.get("amount",0))>0
    receipt_glow.position=Vector2(54,-33)
    receipt_glow.modulate=Color(1.0,0.94,0.72,0.42) if has_output else Color(0.80,0.94,0.86,0.34)
    receipt_glow.show()
    receipt_accent.position=Vector2(86,-27)
    receipt_accent.modulate=Color(1.0,0.88,0.58,0.84)
    receipt_accent.visible=has_output and receipt_accent.texture!=null
    receipt_tween=create_tween().set_parallel(true)
    receipt_tween.tween_property(receipt_glow,"position",Vector2(54,-47),0.72).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    receipt_tween.tween_property(receipt_glow,"modulate:a",0.0,0.72)
    receipt_tween.tween_property(receipt_accent,"position",Vector2(105,-43),0.50)
    receipt_tween.tween_property(receipt_accent,"modulate:a",0.0,0.50)
    receipt_tween.chain().tween_callback(func()->void:
        receipt_glow.hide()
        receipt_accent.hide()
    )
