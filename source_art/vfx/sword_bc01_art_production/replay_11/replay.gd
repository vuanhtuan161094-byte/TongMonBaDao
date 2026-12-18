extends "res://sword.gd"

const IDS=["F01","F03","F05","F08","F10","F06","F07","P02","P04","P07","P09"]
const MOBS=["hac_lang_vuong","huyet_lang_dau_dan","nham_giap_thu","thanh_lang","u_hon"]
var elapsed=-.45
var selected=0
var stage=2
var view=2.4
var angle=0.0
var mode=0
var count=1
var pause=false
var speed=1.0
var use_light=false
var active_contacts=0
var max_batch=0
var file
var serial=0
var quads_max=0
var use_canvas=true
var force_tier=-1
var stats=[]
var current_fx=0

func length_of(id,h):
	return {"F01":[1.08,1.84,2.5][h],"F03":1.12+.23*h,"F05":3.12+h,"F08":[1.40,1.82,2.04][h],"F10":[2.29,2.96,3.84][h],"F06":.97,"F07":4.84+h,"P02":2.05,"P04":1.64,"P07":3.05,"P09":1.84}[id]
func ui(key,x,y,right=false):
	var tex=imgs[names[key]]
	var w=tex.get_width()*.5
	tile(key,Vector2(x+(-w if right else w)*.5,y),w,.5*tex.get_height(),0,Color.WHITE,1,false)
func actor(p,face,anim,i):
	sprite(anim+'_'+face+'_%02d'%i,p+V*38.63*z,104,104,0,Color.WHITE,1,false)
func shadow(p,size):
	sprite("halo",p,size,size*.33,0,Color.BLACK,.91,false)
func victim(p,i,hit,flip):
	var tex=MOBS[i%5]+("hit0" if hit else "idle"+str(int((t+10)*6)%3))
	var w=81*z
	tile(tex,p+V*34*z,-w if flip else w,w,0,Color.WHITE,1,false)
func contact(events,at,p,angle0,c,f=1.0):
	events.append({"type":"contact","at":at,"p":p,"ang":angle0,"tint":c,"force":f,"seed":events.size()+17})
func fixture(id,h,time,origin,w,phi,variant,index):
	# Test producer only. No damage, input polling, timers or combat authority here.
	z=w
	var u=iso(phi)
	var d=u.normalized()
	var dist={"F01":[2.55,3.45,4.25][h],"F03":2.2,"F05":1.95+h*.65,"F08":4.6+h*.86,"F10":4.9,"F06":2.93+h,"F07":1.32,"P02":1.66,"P04":1.86,"P07":1.92,"P09":1.45}[id]
	var root=origin
	var start=origin+V*28*w+d*w*14
	var dest=origin+u*w*48*dist+V*28*w
	var ev=[]
	var bodies=[dest]
	var ok=variant!=1
	var side=variant==2
	if not ok:bodies=[dest+d.orthogonal()*w*(78 if id!="F10" else 126)]
	if side:
		if id=="F10":bodies+=[dest+Vector2(53,-39)*w,dest+Vector2(-46,38)*w]
		elif id=="F05":bodies+=[start+Vector2(17,-46)*w,start+Vector2(-62,19)*w]
		elif id=="F03":pass
		elif id=="F08" or id=="F01":bodies+=[start.lerp(dest,.45)]
	var actor_phase=-1.0
	var kind="cast"
	match id:
		"F01":
			var hits=[[.30],[.30,.65,1.0],[.35,.65,.95,1.25,1.55]][h]
			for j in hits.size():
				var q=hits[j]
				if time>=q-.245 and time<q+.205:actor_phase=(time-q+.245)/.45
				if ok:
					for pt in bodies:contact(ev,q,pt,PI/2 if j==4 else d.angle()+.22*(-1 if j%2 else 1),K,1.38 if j==4 else .92)
			kind="attack"
		"F03":
			var span=[.40,.30,.25][h]
			var path=[origin]
			bodies=[]
			for j in h+1:
				var step=iso(phi+([.0,-1.46,2.64][j] if h else .0))*[3 if not h else 2.5,2,1.5][j]*48*w
				var p=path[-1]
				var q=p+step
				var x=.1+span*j
				ev.append({"type":"dash","p":p+V*w*28,"q":q+V*w*28,"at":x,"duration":span,"index":j})
				path.append(q)
				if time>=x:root=p.lerp(q,minf(1,(time-x)/span))
				if j==0 or side:
					var pt=p+step*.76+V*w*28
					bodies.append(pt if ok else pt+d.orthogonal()*w*100)
					if ok:contact(ev,x+span*.76,pt,step.angle(),M,.83)
			if time>=0 and time<.1+(h+1)*span+.15:actor_phase=time/(.25+(h+1)*span)
			kind="attack"
		"F05":
			actor_phase=time/.61
			if ok:
				for p in bodies:contact(ev,.25,p,(p-start).angle(),K,.72)
				contact(ev,.98,start+d*21*w,phi+PI,K,.84)
				ev.append({"type":"return","at":2.35+h})
				contact(ev,2.35+h+dist/20,dest,d.angle(),K,1.08)
		"F08":
			actor_phase=time/.55
			var tip=dest+u*16*w
			var dur=(tip-start).length()/u.length()/48/w/12
			var pause_time=[.15,.37,.45][h]
			var at=.15+dur+pause_time
			ev.append({"type":"fly","p":start,"q":tip,"at":.15,"duration":dur,"index":0})
			ev.append({"type":"hover","p":tip,"at":.15+dur,"duration":pause_time})
			var end=start+(V*37*w if h>0 else Vector2.ZERO)
			if h>0:root+=V*37*w*e((time-.5)/.35)
			var turn=tip.lerp(end,.47)-d.orthogonal()*45*w
			var legs=[tip,turn,end] if h==2 else [tip,end]
			for j in legs.size()-1:
				var dt=((legs[j+1]-legs[j])/Vector2(1,.5)).length()/w/48/12
				ev.append({"type":"fly","p":legs[j],"q":legs[j+1],"at":at,"duration":dt,"index":j+1})
				if ok and j==0:contact(ev,at+.024,dest,d.angle()+PI,M,.92)
				at+=dt
			if ok:
				for p in bodies:contact(ev,.15+dur*start.distance_to(p)/start.distance_to(tip),p,d.angle(),M,1)
		"F10":
			actor_phase=time/[.75,1.0,1.25][h]
			if ok:
				for p in bodies:contact(ev,[1.45,2.05,2.75][h],p,PI*.5,K,1.28)
		"F06":
			actor_phase=time/.55
			var at=.12+start.distance_to(dest)/w/48/20
			if ok:
				ev.append({"type":"sever","at":at})
				contact(ev,at,dest,d.angle(),K,1)
		"F07":
			actor_phase=time/.5
			for hit in [1.1,2.85,4.0+h]:
				if time>hit-.28 and time<hit+.3:
					kind="attack"
					actor_phase=(time-hit+.28)/.58
				ev.append({"type":"swing","at":hit})
				if ok:contact(ev,hit,dest,d.angle(),R,.92)
		"P02":
			if ok:
				for j in 3:
					ev.append({"type":"mark","at":.4*j,"duration":.4,"index":j+1})
				ev.append({"type":"spend","at":1.2})
				contact(ev,1.2,dest,d.angle(),K,1)
		"P04","P09":
			actor_phase=(time-.58)/.6
			kind="attack"
			ev.append({"type":"ready","at":.04,"duration":.83})
			if id=="P09":ev.append({"type":"dodge","at":0.0})
			ev.append({"type":"swing","at":.87})
			if ok:
				contact(ev,.87,dest,d.angle(),K,1)
				if id=="P04":
					for j in [1,2,5][h]:
						var at=.87+(j+1)*[.05,.05,.03][h]
						ev.append({"type":"child","at":at,"duration":dist/20})
						contact(ev,at+dist/20,dest,d.angle(),K,.46)
		"P07":
			if ok:
				ev.append({"type":"wound","at":.06,"duration":2.0})
				ev.append({"type":"ignite","at":2.06})
				contact(ev,2.06,dest,-PI/2,R,1)
	var pack={"time":time,"skill":id,"realm":h,"scale":w,"root":root,"hand":(root+V*28*w if id=="F05" else start),"aim":dest,"events":ev}
	t=time
	shadow(root,84)
	for pt in bodies:shadow(pt-V*w*28,114)
	if show_fx:present(pack,true)
	var face="left" if d.x<0 else "right"
	if absf(d.x)<.25:face="back" if d.y<0 else "front"
	var hero_idle=actor_phase<0 or actor_phase>=1
	var cel=int((time+10)*4.7)%6 if hero_idle else clampi(int(actor_phase*6),0,5)
	if id=="F07":
		# Only the review plate facing right is measured. The remaining directions are estimates.
		var edges=[[115,196,183,241],[109,190,168,242],[112,146,65,135],[165,161,251,164],[173,184,250,202],[115,196,183,241]]
		var edge=edges[cel] if kind=="attack" and not hero_idle else ([115,189,154,243] if not hero_idle else edges[0])
		pack.edge_a=root+(d*(edge[0]-140)+V*(244-edge[1]))*w*(104./280.)
		pack.edge_b=root+(d*(edge[2]-140)+V*(244-edge[3]))*w*(104./280.)
	for layer in 2:
		for j in bodies.size():
			var pt=bodies[j]
			if int(pt.y+28*w>root.y)!=layer:continue
			var struck=false
			for k in ev:
				if k.type=="contact" and k.p.distance_to(pt)<2 and time>=k.at and time<k.at+.128:struck=true
			victim(pt-V*w*28,index+j,struck,d.x>0)
		if layer==0: actor(root,face,"idle" if hero_idle else kind,cel)
	if show_fx:present(pack,false)

func scene(id,h,time,mag=2.4,phi=0.0,variant=0,n=1):
	stream.clear()
	event_count=0
	blade_count=0
	tile("light" if use_light else "ground",Vector2(640,360),1280,720,0,Color.WHITE,1,false)
	tile("edge",Vector2(640,360),1280,720,0,Color.WHITE,1,false)
	if n==1:
		var offset={"F01":72+h*22,"F03":76,"F05":41,"F08":106+h*16,"F10":187,"F06":82,"F07":32,"P02":37,"P04":38,"P07":40,"P09":33}[id]
		var origin=Vector2(640,465 if id=="F10" else 447)-iso(phi)*mag*offset
		if id=="F10":
			origin.x+=cos(phi)*mag*19.0*(1-e((time-.41)/.62))
			origin.y+=iso(phi).y*mag*(offset-235.2)
			if absf(sin(phi))>.7:origin.y=390.0-iso(phi).y*mag*118
		fixture(id,h,time,origin,mag,phi,variant,0)
	else:
		var cols=6 if n>12 else (4 if n>6 else 3)
		var rows=ceili(float(n)/cols)
		for j in n:
			var sx=(j%cols+.5)*1240/cols+20
			var sy=(floori(float(j)/cols)+.5)*554/rows+110
			var w=mag*minf(1.0,3.46/cols)
			var role="F10" if id=="F10" else IDS[j%5]
			var tt=fposmod(time+.187*(j%7),length_of(role,h)+.32)-.16
			fixture(role,h,tt,Vector2(sx-81*w,sy+21*w),w,0,0,j)
	active_contacts=event_count
	quads_max=maxi(quads_max,stream.size()/17)
	var tag="mix" if n>1 else id
	ui("id"+tag,42,39)
	ui("name"+tag,41,76)
	ui("stage"+str(h),1239,46,true)
	ui(["ok","skip","many"][variant] if n==1 else "n"+str(n),1239,76,true)
	ui("proof",42,680)
	ui("z"+str(roundi(mag*100)),1239,680,true)
	if use_canvas:apply_canvas()
	if file:
		file.store_32(stream.size()/17)
		file.store_buffer(stream.to_byte_array())
		serial+=1

func _ready():
	var args=OS.get_cmdline_user_args()
	var capture=args.size()>0
	prepare(capture and args[0]=="inspect")
	if capture:
		var job=args[0]
		if job=="bench":
			bench()
			get_tree().quit()
			return
		file=FileAccess.open("res://capture/"+job+".bin",FileAccess.WRITE)
		if job=="inspect":
			for id in IDS:
				for h in 3:
					var time={"F01":[.26,.63,1.51][h],"F03":.34,"F05":.72,"F08":.37,"F10":[.81,1.22,1.53][h],"F06":.25,"F07":1.11,"P02":.91,"P04":.97,"P07":2.13,"P09":.12}[id]
					scene(id,h,time)
		elif job=="peaks":
			for id in IDS.slice(0,5):
				for time in {"F01":[.23,.35,.69,1.45,1.58,1.74],"F03":[.09,.21,.37,.54,.67,.81],"F05":[.25,.39,.67,1.02,4.31,4.46],"F08":[.24,.63,.72,.98,1.28,1.52],"F10":[.4,.62,.75,1.55,2.6,2.78]}[id]:
					scene(id,2,time)
		elif job=="check":
			test_all()
		elif job=="stills":
			for mag in [1.,1.8,2.4]:
				for id in IDS.slice(0,5):
					scene(id,2,{"F01":.32,"F03":.267,"F05":.59,"F08":.51,"F10":1.48}[id],mag)
		elif job=="crowd":
			for n in [6,12,30]:
				for i in 150:
					zoom=1.0
					choose_lod(n,.033,12.0,n*.112)
					scene("F10" if n==12 else "F01",2,i/30.,1.,0,0,n)
		elif job=="views":
			for m in [1.,1.8,2.4]:
				for j in 8:scene("F01",1,.318,m,j*PI/4)
		elif job=="trial":
			for id in IDS.slice(0,5):
				for variant in [1,2]:
					use_light=variant==1
					for i in roundi((length_of(id,1)+.23)*30):scene(id,1,i/30.-.21,1.8,0,variant)
		else:
			var h=int(args[1])
			for id in IDS.slice(0,5) if job.begins_with("realm") else IDS.slice(5):
				var frames=roundi((length_of(id,h)+.46)*60)
				print(id," ",h," ",serial," ",frames)
				for i in frames:scene(id,h,i/60.-.40,2.4)
		file.close()
		print(job," frames=",serial," max_quads=",quads_max)
		get_tree().quit()
	else:
		RenderingServer.set_default_clear_color(Color.BLACK)

func _process(delta):
	if file or OS.get_cmdline_user_args().size():return
	if not pause:elapsed+=delta*speed
	if elapsed>=length_of(IDS[selected],stage):elapsed=-.35
	zoom=view
	choose_lod(count,delta,1000*delta,count*.12)
	scene(IDS[selected],stage,elapsed,view,angle,mode,count)
func _unhandled_key_input(ev):
	if not ev.pressed or ev.echo:return
	match ev.keycode:
		KEY_RIGHT:selected=(selected+1)%IDS.size()
		KEY_LEFT:selected=posmod(selected-1,IDS.size())
		KEY_1,KEY_2,KEY_3:stage=ev.keycode-KEY_1
		KEY_SPACE:pause=not pause;return
		KEY_TAB:mode=(mode+1)%3
		KEY_D:angle+=PI*.25
		KEY_C:view=1.8 if view==1.0 else (2.4 if view==1.8 else 1.0)
		KEY_B:use_light=not use_light;return
		KEY_S:speed=.25 if speed==1. else 1.;return
		KEY_N:count=6 if count==1 else (12 if count==6 else (30 if count==12 else 1))
		KEY_F:show_fx=not show_fx;return
		KEY_PERIOD:pause=true;elapsed+=1./60;return
		KEY_R:pass
		_:return
	elapsed=-.38
func test_all():
	var misses=0
	var observations=0
	var peaks=[]
	for id in IDS.slice(0,5):
		for h in 3:
			var peak=0
			for i in roundi(length_of(id,h)*60):
				scene(id,h,i/60.,1.8,i%8*PI/4,1)
				misses+=event_count
				observations+=1
				if id=="F10":peak=maxi(peak,blade_count)
			if id=="F10":peaks.append(peak)
	scene("F10",2,5.)
	print("observations=",observations," false_contacts=",misses," peaks=",peaks," after=",event_count,"/",blade_count)
	assert(misses==0 and peaks==[9,18,36] and blade_count==0 and event_count==0)
func bench():
	for n in [1,6,12,30]:
		for enabled in [false,true]:
			show_fx=enabled
			var samples=[]
			quads_max=0
			for i in 650:
				zoom=1.
				choose_lod(n,.016,12.,n*.112)
				var begin=Time.get_ticks_usec()
				scene("F10",2,fposmod(i/60.,4.0),1.,0,0,n)
				if i>=50:samples.append((Time.get_ticks_usec()-begin)/1000.)
			samples.sort()
			print(JSON.stringify({"actors":n,"fx":enabled,"mean_ms":samples.reduce(func(x,y):return x+y,0.)/samples.size(),"p95":samples[569],"p99":samples[593],"peak_quads":quads_max,"lod":detail,"pool":items.size(),"mem":OS.get_static_memory_usage()}))
