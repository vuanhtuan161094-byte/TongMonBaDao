extends Panel
## MC01 source candidate; only a binding to the existing CJ02 frame factory.
const CJ02 = preload("res://src/presentation/uiux/celestial_jade_living_v2.gd")
const FRAME_PROFILE = preload("res://src/presentation/uiux/profiles/r5_mc01_frame.tres")

func _ready() -> void:
    var style: StyleBox = CJ02.native_style("panel_jade", Color.WHITE, FRAME_PROFILE)
    if style == null:
        push_error("MC01 R5 frame style missing")
        return
    add_theme_stylebox_override("panel", style)
