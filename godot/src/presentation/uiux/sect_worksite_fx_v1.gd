extends Control
## Independent-layer feedback for real receipts, never simulated yield.
const SKIN = preload("res://src/presentation/uiux/imperial_ui02_skin.gd")
const QUALITY = preload("res://src/presentation/uiux/sect_quality_visual_v1.gd")
var working: bool = false
var source_tint: Color = Color("e9be79")
var source_mode: String = "reward"
var receipt_glow: TextureRect
var receipt_core: TextureRect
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
    receipt_glow=_layer("vfx/gold_wisp",Vector2(46,-37),Vector2(84,36))
    receipt_core=_layer("vfx/jade_flow",Vector2(71,-35),Vector2(34,30))
    receipt_accent=_layer("layers/gold_spark",Vector2(94,-31),Vector2(19,19))
    set_process(false)

func set_activity(is_working: bool, tint: Color, _fx_mode: String="jade_flow", receipt_mode: String="reward") -> void:
    working=is_working
    source_tint=tint
    source_mode=receipt_mode
    if not QUALITY.effects_enabled or QUALITY.reduced_motion:
        _clear()

func _clear() -> void:
    if receipt_tween!=null and receipt_tween.is_valid():
        receipt_tween.kill()
    if receipt_glow!=null:
        receipt_glow.hide()
        receipt_core.hide()
        receipt_accent.hide()
    set_process(false)

func _process(_delta: float) -> void:
    if not QUALITY.effects_enabled or QUALITY.reduced_motion or not is_visible_in_tree():
        _clear()

func show_receipt_burst(event: Dictionary={}) -> void:
    if event.is_empty() or receipt_glow==null or not QUALITY.effects_enabled or QUALITY.reduced_motion or not is_visible_in_tree():
        return
    _clear()
    var has_output: bool=int(event.get("amount",0))>0
    var cool: bool=source_mode=="harvest" or source_mode=="forest"
    var tint: Color=source_tint.lerp(Color.WHITE,0.44)
    receipt_glow.texture=SKIN.texture("vfx/jade_flow" if cool or not has_output else "vfx/gold_wisp")
    receipt_glow.position=Vector2(46,-37)
    receipt_glow.modulate=Color(tint.r,tint.g,tint.b,0.55 if has_output else 0.28)
    receipt_glow.visible=receipt_glow.texture!=null
    receipt_core.texture=SKIN.texture("vfx/gold_wisp" if has_output and not cool else "vfx/jade_flow")
    receipt_core.position=Vector2(71,-35)
    receipt_core.modulate=Color(1.0,0.94,0.76,0.60)
    receipt_core.visible=has_output and receipt_core.texture!=null
    receipt_accent.position=Vector2(94,-31)
    receipt_accent.modulate=Color(tint.r,tint.g,tint.b,0.88)
    receipt_accent.visible=has_output and receipt_accent.texture!=null
    receipt_tween=create_tween().set_parallel(true)
    receipt_tween.tween_property(receipt_glow,"position",Vector2(46,-53),0.74).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    receipt_tween.tween_property(receipt_glow,"modulate:a",0.0,0.74)
    receipt_tween.tween_property(receipt_core,"position",Vector2(71,-46),0.55)
    receipt_tween.tween_property(receipt_core,"modulate:a",0.0,0.55)
    receipt_tween.tween_property(receipt_accent,"position",Vector2(116,-48),0.49).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    receipt_tween.tween_property(receipt_accent,"modulate:a",0.0,0.49)
    receipt_tween.chain().tween_callback(func()->void:
        receipt_glow.hide()
        receipt_core.hide()
        receipt_accent.hide()
        set_process(false)
    )
    set_process(true)
