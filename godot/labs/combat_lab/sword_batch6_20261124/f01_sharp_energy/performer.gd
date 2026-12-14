extends Node2D
## Reuse AS48 front artwork and socket contract from premium_batch10_review.
const ATLAS = preload("res://labs/character_family/aschar_v9_batch1/assets/atlases/AS48_attack_front_consistency_v2_atlas.png")
const JIAN = preload("res://labs/character_family/aschar_v9_batch1/assets/weapons/AS48_KIEMTU_JIAN_CANDIDATE.png")
const META := "res://labs/character_family/aschar_v9_batch1/meta/AS48_ATTACK_FRONT_SOCKET_V9_3.json"
const FOOT := Vector2(200,429)
const SCALE := 55./338. # modular_disciple_actor pilot height / AS48 visible artwork
var tips := PackedVector2Array()
var rows: Array
var pose := -1
var weapon: Dictionary

func _ready() -> void:
	var contract: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(META))
	rows = contract.body_frames
	weapon = contract.weapon_assets.jian_silver_candidate
	for i in rows.size():
		tips.append(socket(i)*Vector2(weapon.asset_tip_px[0],weapon.asset_tip_px[1]))

func socket(i: int) -> Transform2D:
	var hand: Dictionary = rows[i].grip_sockets.main_hand
	var g := Vector2(hand.body_grip_px[0],hand.body_grip_px[1])
	var pivot := Vector2(weapon.asset_grip_px[0],weapon.asset_grip_px[1])
	return Transform2D(deg_to_rad(hand.rotation_deg),Vector2.ONE*SCALE*weapon.asset_scale*hand.scale_multiplier,
		0.,(g-FOOT)*SCALE).translated_local(-pivot)

func sample(t: float) -> void:
	var cel := 0 if t<.085 or t>=.62 else (1 if t<.2 else (2 if t<.366 else 3))
	if pose != cel:
		pose = cel
		queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2.ZERO,0,Vector2(1,.23))
	draw_circle(Vector2.ZERO,18,Color(0,0,0,.25),true,-1,true)
	var hand: Dictionary = rows[pose].grip_sockets.main_hand
	var front: bool = hand.draw_order=="WEAPON_FRONT_WITH_HAND_MASK"
	var sprite := Rect2(-FOOT*SCALE,Vector2(400,440)*SCALE)
	var src := Rect2(400*pose,0,400,440)
	if front:
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect_region(ATLAS,sprite,src)
	draw_set_transform_matrix(socket(pose))
	draw_texture(JIAN,Vector2.ZERO)
	draw_set_transform(Vector2.ZERO)
	if front:
		var m: Array = hand.hand_mask_rect_px
		var mask := Rect2(m[0],m[1],m[2],m[3])
		draw_texture_rect_region(ATLAS,Rect2((mask.position-FOOT)*SCALE,mask.size*SCALE),
			Rect2(src.position+mask.position,mask.size))
	else:
		draw_texture_rect_region(ATLAS,sprite,src)
