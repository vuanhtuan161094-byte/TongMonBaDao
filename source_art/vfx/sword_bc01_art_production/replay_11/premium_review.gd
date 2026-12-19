extends "res://premium_art.gd"
var frame_index:int=0
var total:int=0
var jobs:Array=[]
func _ready():
	prepare(false)
	RenderingServer.set_default_clear_color(Color.BLACK)
	var args=OS.get_cmdline_user_args()
	var mode_arg=args[0] if args.size()>0 else 'probe'
	if mode_arg=='probe':
		for row in [['F01',2,.35],['F03',2,.267],['F05',2,.59],['F08',2,.51],['F10',2,1.48],['F10',2,2.70],['F10',2,2.78]]:jobs.append([row[0],row[1],10,row[2]])
	else:
		for h in ([0,1,2] if mode_arg=='all' else [2]):
			for id in IDS.slice(0,5):jobs.append([id,h,roundi((length_of(id,h)+.46)*60),-.40])
	for job in jobs:total+=job[2]
	print('PREMIUM total=',total)
func ui(key,x,y,right=false):
	if key=='proof':return
	super.ui(key,x,y,right)
func _process(_dt):
	var k=frame_index
	for job in jobs:
		if k<job[2]:
			var age=job[3]+(k/60. if job[2]>10 else 0.0)
			scene(job[0],job[1],age,2.4)
			break
		k-=job[2]
	frame_index+=1
	if frame_index>=total:
		print('PREMIUM complete frames=',frame_index)
		get_tree().quit()
