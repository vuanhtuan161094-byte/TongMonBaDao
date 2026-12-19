extends "res://craft_art.gd"
var review_frame=0
var review_mode="candidate"
var frame_count=138
func _ready():
	prepare(false)
	var args=OS.get_cmdline_user_args()
	if args.size()>0:review_mode=args[0]
	craft_enabled=review_mode!="before"
	if review_mode=="probe":frame_count=36
func ui(key,x,y,right=false):
	if key=="proof":return
	super.ui(key,x,y,right)
func _process(_dt):
	var age=-.40+review_frame/60.0
	if review_mode=="probe":age=[.22,.30,.35,.57,.65,.70,.91,1.0,1.06][review_frame/4]
	scene("F01",1,age,2.4,0,1 if review_mode=="miss" else 0)
	review_frame+=1
	if review_frame>=frame_count:
		print("CRAFT_COMPLETE ",review_mode," frames=",review_frame)
		get_tree().quit()
