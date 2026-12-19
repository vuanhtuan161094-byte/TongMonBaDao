extends "res://replay.gd"
# Presentation-only variant; original replay.gd and sword.gd remain immutable.
# Exact fixture positions, event clocks and paid-contact decisions are inherited.
func scene(id,h,time,mag=2.4,phi=0.0,variant=0,n=1):
	ribbon_uv.clear()
	super.scene(id,h,time,mag,phi,variant,n)

# Whole-strip U from accumulated arc length. No texture stamps or UV reset at joints.
func filament(points,width,col,f,mat='flow',fade=.65,plus=true):
	if f<.003 or points.size()<2:return
	var lengths=PackedFloat32Array([0.0])
	for i in range(1,points.size()):lengths.append(lengths[-1]+points[i].distance_to(points[i-1]))
	var total=lengths[-1]
	if total<.01:return
	var l0=Vector2.ZERO
	var h0=Vector2.ZERO
	var prev=0.0
	for i in points.size():
		var u=lengths[i]/total
		var tangent=(points[mini(points.size()-1,i+1)]-points[maxi(0,i-1)]).normalized()
		var k=pow(maxf(.0002,sin(PI*u)),fade)
		var w=width*z*.5*k
		var l=points[i]-tangent.orthogonal()*w
		var h=points[i]+tangent.orthogonal()*w
		var strength=f*minf(1,k*2.6)
		if i>0 and lengths[i]-lengths[i-1]>.01:
			var offset=stream.size()
			quad(mat,l0,l,h,h0,col,prev,strength,plus)
			if stream.size()>offset:ribbon_uv[offset]=Vector2(lengths[i-1]/total,u)
		l0=l
		h0=h
		prev=strength

# Preserve real RGB blade pigment. Restrict emission to the edge and small optical glints.
func sword(tip,ang,length,col,f,skin=1):
	if f<.01:return
	blade_count+=1
	var d=vec(ang)*length*z
	var p=tip-d*.5
	var size=[.309,.289,.283,.307,.813,.813,.813,.813][skin]*length
	if detail>=2:
		sprite('blade'+str(skin),p,size,length,ang-PI*.5,Color.WHITE,f,false)
		return
	if detail==0:line(tip-d*.83,tip,length*.37,col,.20*f,'halo')
	sprite('blade'+str(skin),p,size,length,ang-PI*.5,Color.WHITE,f,false)
	sprite('blade'+str(skin),p,size,length,ang-PI*.5,col,.13*f)
	line(tip-d*.68,tip-d*.035,length*.037,W,.48*f)
	if detail==0 and length>40:
		var q=tip-d*(.32+.18*sin(t*10))
		sprite('spark',q,length*.21,length*.11,ang,W,.34*f)

# Grounded shock is drawn behind actors and only for an admitted fixture contact.
func present(packet,back):
	super.present(packet,back)
	if back and detail<2:
		for k in receipts:
			if k.type!='contact':continue
			var age=t-k.at
			if age<0 or age>.46:continue
			var u=e(age/.38)
			var fade=1-e(age/.46)
			var foot=k.p-V*28*z
			var sz=(28+u*73)*k.force
			sprite('ash',foot,sz*1.8,sz*.68,k.ang,k.tint,.24*fade)
			sprite('dust',foot,sz*1.22,sz*.48,k.ang,k.tint,.18*fade)
		if sid=='F03':
			for k in receipts:
				if k.type!='dash':continue
				var age=t-k.at
				if age<=.03 or age>k.duration+.16:continue
				var facing='right' if k.q.x>=k.p.x else 'left'
				for j in range(1,3+r):
					var past=age-.052*j
					if past<0 or past>k.duration:continue
					var foot=k.p.lerp(k.q,clampf(past/k.duration,0,1))-V*28*z
					var alpha=(.20-.025*j)*(1-e(maxf(0,age-k.duration)/.16))
					sprite('attack_'+facing+'_%02d'%clampi(int(past/k.duration*6),0,5),foot+V*38.63*z,104,104,0,Color(.45,.83,1),alpha,false)

# Directional burst: narrow short core, broad colored shear, individually aged debris.
func burst(p,x,ang,col,power,seedval):
	if x<0 or x>.47:return
	event_count+=1
	var u=clampf(x/.38,0,1)
	var f=1-e(x/.34)
	var d=vec(ang)
	var reach=1-pow(1-u,3)
	power*=[1.0,.87,.72,.67][detail]
	if detail<2:
		sprite('mist',p+d*reach*15*z,94*power*(.55+reach),58*power,ang,D,.60*f,false)
		sprite('spray',p+d*reach*26*z,166*power,84*power,ang,col,.72*f)
		for j in [-1,1]:
			var sweep=arc(p+d*reach*12*z,(18+reach*41)*power,ang+j*.23,j*1.38,.64,0,14)
			filament(sweep,15*power,col,.55*f,'flow',.55)
			filament(sweep,2.8*power,W,.65*f,'rim')
	lit(p,92*power,col,.46*f)
	sprite('burst',p,76*power,76*power,ang,col,.86*(1-e(x/.14)))
	sprite('spark',p,112*power,36*power,ang,W,1-e(x/.10))
	line(p-d*18*z*power,p+d*62*z*power,7*power,W,1-e(x/.09))
	for j in [24,12,6,3][detail]:
		var rng=noise(seedval*9+j)
		var age=x/(.19+.25*noise(j*3))
		if age>=1:continue
		var v=vec(ang+(noise(11+j)-.5)*2.35+(PI if j%5==0 else 0.0))
		var l=(24+78*rng)*power
		var sp=p+(v*l*(1-pow(1-age,3))+Vector2.DOWN*21*age*age)*z
		line(sp-v*z*(l*.33*(1-age)+1.8),sp,1.0+2.4*noise(j+12),W.lerp(col,rng),pow(1-age,.8),'chip')

# Water form: broad tapering pigment flow, secondary curled stream, clear blade silhouette.
func water(p,q,x,dur,returning,blink=false):
	if x<0 or x>dur+.23:return
	var u=minf(1,x/dur)
	var f=1-e((x-dur)/.23)
	var d=(q-p).normalized()
	var pts=PackedVector2Array()
	var pts2=PackedVector2Array()
	for j in 27:
		var v=j/26.0
		var h=lerpf(maxf(0,u-.78+.62*(1-f)),u,v)
		var center=p.lerp(q,h)
		var fold=sin(PI*v)*sin(v*8.8-t*12)
		pts.append(center+d.orthogonal()*z*fold*(2.8+r*1.4))
		pts2.append(center+d.orthogonal()*z*sin(PI*v)*sin(v*9.4-t*13+1.9)*(7+r*3))
	var tone=J if returning else M
	var weight=.85+r*.19
	var op=f*(.93 if blink else .78)
	filament(pts,43*weight,D,.65*op,'rim',.62,false)
	filament(pts,42*weight,tone,1.0*op,'flow',.60)
	filament(pts,4*weight,W,.83*op,'rim')
	if detail<2:
		filament(pts2,13*weight,tone,.72*op,'flow')
		filament(pts2,1.7*weight,W,.42*op,'rim')
	var tip=p.lerp(q,u)
	if not blink:
		if detail<2:
			var trail_len=tip.distance_to(pts[0])/z
			if trail_len>10:sprite('silk',tip.lerp(pts[0],.57),trail_len*.83,32+r*9,d.angle(),tone,.32*op)
		var skin=[0,5,7][r]
		sword(tip,d.angle(),[66,72,80][r],tone,f*(1-e((x-dur)/.045))*e(x/.042),skin)
	else:
		slash(tip,-1.51,2.94,32+r*4,d.angle(),x,M,dur+.13)
	if detail<2:
		for j in 9:
			var pt=pts[3+j*2]+d.orthogonal()*z*(noise(j)-.5)*31
			lit(pt,3+noise(35+j)*5,tone,.7*f)

# Formation: unchanged lane counts, timing and ground paths, revised optical depth and closing composition.
func command():
	var launch=[.4,.5,.65][r]
	var cue=[1.10,1.65,2.0][r]
	var close=[1.45,2.05,2.75][r]
	var fly=[16,18,20][r]
	var size=[2.5,3.2,4.0][r]*48
	var count=[3,6,12][r]
	var age=t-close
	var target=b-V*25*z
	var radius=48*(1+r)
	
	var tone=[K,Color(.37,.79,1),Color(.57,.35,1)][r]
	if pass_index==0:
		seal(o,51+10*r,tone,window(t,0,launch*.83,launch,launch+.32),r)
		var intensity=window(t,launch,launch+.45,close,close+.43)*[1.,.95,.75,.55][detail]
		seal(target,size,K,intensity*(.30+.14*e((t-cue)/.33)),r)
		if detail<2:
			sprite("coil",target,2.26*size,2.26*size,-t*.59,tone,intensity*.27,true,.5)
			lit(target,size*2,tone,.19*intensity,.55)
		if age>=0:
			var w=1-pow(maxf(0,1-age/.64),3)
			sprite('ash',target,size*2.10*w,size*1.05*w,-.24,K,1-e(age/.51))
			sprite('dust',target,size*2.3*w,size*1.1*w,.12,tone,1-e(age/.58))
	else:
		charge(a,t,launch,K)
	if t<0:return
	for j in count:
		var ang=TAU*(j+.5)/count+dir.angle()
		var wp=b+iso(ang)*radius*z
		var front=sin(ang)>.03
		if front!=(pass_index==1):continue
		var way=(wp-a)/Vector2(1,.5)
		var out_time=way.length()/z/48/fly
		var inward=radius/48/fly
		var arrival=launch+out_time
		var path=(wp-a).angle()
		var u=clampf((t-launch)/out_time,0,1)
		var h=clampf((t-cue)/inward,0,1)
		var aim=(b-wp).angle()
		var home=(t<cue)
		var p=a.lerp(wp,u) if home else wp.lerp(b,h)
		var wing=(float(j)+.5)/count-.5
		var initial=a+Vector2(wing*(114+24*r)+22,-54-68*absf(wing)-float(j%3)*r*13)*z
		var orient=path
		var life=window(t,.03+absf(wing)*.13,launch*.85,cue+inward,cue+inward+.16)
		if t<launch:
			p=initial.lerp(a,e((t-launch*.65)/(launch*.35)))
			orient=lerp_angle(-PI*.5+wing*1.35,path,e((t-launch*.45)/(.55*launch)))
		elif t>=arrival:
			orient=lerp_angle(path,PI*.5+cos(ang)*.31,e((t-arrival)/.128))
			orient=lerp_angle(orient,aim,e((t-cue+.24)/.24))
			var hold=window(t,arrival,arrival+.18,cue-.16,cue)
			p.y-=minf(z*(17+6*sin(ang*2+t*5)+r*(7+float(j%3)*9))*hold,maxf(0,p.y-(92+55*z)))
			if hold>0 and detail==0:
				line(wp,p,10,tone,.52*hold,'flow')
				sprite('sig',wp,49,24,0,K,.6*hold)
		if life>0:
			var travel=(t>launch and t<arrival) or (t>=cue and h<1)
			var spread=(5.3+r*1.4) if travel else (8+r*2)
			if travel or t<launch:
				var overlap=clampf(p.distance_to(a)/(112*z),0.0,1.0) if home else clampf(p.distance_to(b)/(96*z),0.0,1.0)
				life*=lerpf(1.18/count,.83,overlap*overlap)
			if t>=cue+inward:life*=1.1/count
			if travel and detail<3:
				var q=p-vec(orient)*z*minf(99,(wp-a).length()/z*.55)
				var trail=PackedVector2Array()
				for m in 13:
					var v=m/12.0
					trail.append(q.lerp(p,v)+vec(orient).orthogonal()*z*4*sin(PI*v)*sin(v*5+t*7+j))
				filament(trail,24,tone,.54*life,'flow')
				filament(trail,4,W,life*.65,'rim')
			for k in [-1,0,1]:
				var end=p+vec(orient).orthogonal()*k*spread*z-vec(orient)*abs(k)*9*z
				sword(end,orient+(0 if travel else .07*k),[44,49,55][r]*(1-.18*abs(k)),K if not k else tone,life*(.71 if k else .98),[4,4,5][r] if k else 1)
		if detail==0 and t>=arrival and age<.18:
			var u2=window(t,arrival,arrival+.18,cue+.04,close+.18)
			var points=arc(target,radius,ang+.4*t,TAU/count*.85,.5,0,12)
			filament(points,6,K,u2*.72,'rim')
			if t>=cue-.2:
				var flow=e((t-cue+.2)/.45)
				var q=PackedVector2Array()
				for k in 13:
					var x=k/12.0
					q.append(b+iso(ang+(1-x)*flow*1.75)*radius*z*x-V*z*4+V*z*sin(PI*x)*flow*67)
				filament(q,14,tone,(.4+flow*.45)*u2,'flow')
				filament(q,2.8,W,u2,'rim')
	if pass_index==0:return
	var finish=window(age,-.28,-.115,.031,.39)
	if r==2 and finish>0:
		var tip=b+V*z*68*(1-pow(e((age+.31)/.31),2))
		sword(tip,PI*.5,143,K,finish,6)
		line(tip,tip+V*z*120,37,tone,finish*.43,'flow')
		sprite('spark',tip+V*z*88,62,24,0,K,finish*.55)
	elif r<2:
		for i in 2+r:
			slash(b,i*2.4+t*2,3.02,53+15*r,.24*i,age+.25,K if i%2==0 else tone,.49)
	if age>=0:
		var fade=1-e(age/.54)
		lit(b,size*1.28,K,fade*.24)
		sprite('burst',b,112,112,0,K,.68*(1-e(age/.18)))
		for j in [26,17,9,4][detail]:
			var d=vec(j*2.4)*Vector2(1,.62)
			var p=b+d*size*z*(1-exp(-age*7))*(.37+.69*noise(j))
			line(p,p-d*(12+32*noise(j+1))*z,2+4*noise(j),K.lerp(W,noise(j)),fade,'chip')

# Ward: layered sword cage, readable half-shell silk, preserve original guard events.
func guard(x,life):
	super.guard(x,life)
	if detail>=2 or r==0 or x<0 or x>life+.38:return
	var f=window(x,0,.19,life,life+.38)*(.55+.15*sin(x*4))
	var rad=46+r*9
	var start=0.08 if pass_index==1 else PI+.08
	var q=PackedVector2Array()
	for j in 25:
		var u=j/24.0
		var phi=start+u*(PI-.16)
		q.append(a+Vector2(cos(phi)*rad,sin(phi)*rad*.42-15*sin(PI*u))*z)
	filament(q,20+r*5,K,.48*f,'flow',.42)
	filament(q,2.7,W,.76*f,'rim',.42)
	if pass_index==0 and r==2:
		sprite('coil',o,rad*2.25,rad*2.25,x*.48,K,.21*f,true,.5)
