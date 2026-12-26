extends Panel
## MC01: native frame, explicit preview profile refresh; no gameplay authority.
const CJ02 = preload("res://src/presentation/uiux/celestial_jade_living_v2.gd")
const FRAME_PROFILE = preload("res://src/presentation/uiux/profiles/r5_mc01_frame.tres")

@export var frame_profile: Resource = FRAME_PROFILE
@export var frame_tint: Color = Color.WHITE

func _ready() -> void:
    if not apply_frame_profile(frame_profile,frame_tint):
        push_error("MC01 R5 frame style missing")

func apply_frame_profile(profile: Resource, tint: Color = Color.WHITE) -> bool:
    var style: StyleBox = CJ02.native_style("panel_jade",tint,profile)
    if style == null:
        return false
    frame_profile = profile
    frame_tint = tint
    add_theme_stylebox_override("panel",style)
    return true
