extends "res://canvas.gd"

const W=Color(1,.99,.88)
const K=Color(1,.63,.19)
const M=Color(.18,.86,1)
const I=Color(.34,.43,1)
const R=Color(1,.21,.04)
const D=Color(.014,.021,.065)
const J=Color(.46,1,.85)
const V=Vector2.UP
const H=Vector2.RIGHT
var z=1.0
var t=0.0
var r=0
var o=Vector2.ZERO
var a=Vector2.ZERO
var b=Vector2.ZERO
var dir=H
var sid=""
var receipts=[]
var event_count=0
var targets=[]
var pass_index=0
var show_fx=true
var blade_count=0
var edge_a=Vector2.ZERO
var edge_b=Vector2.ZERO

func e(x):return smoothstep(0.0,1.0,x)
func window(x,lo,m,n,hi):return e((x-lo)/(m-lo))*(1-e((x-n)/(hi-n)))
func vec(ang):return Vector2.from_angle(ang)
func iso(ang):return vec(ang)*Vector2(1,.5)
func noise(j):return fposmod(sin(j*142.051+41.95)*17431.3,1.0)
func sprite(key,p,w,h,ang,col,f,plus=true,squash=1.0):
	tile(key,p,w*z,h*z,ang,col,f,plus,squash)
func lit(p,s,col,f,ratio=1.0):
	sprite('halo',p,s,s*ratio,0,col,f)
func flare(p,s,col,f,ang=0.0):
	sprite('burst',p,s,s,ang,col,f)
	sprite('spark',p,s*1.66,s*.85,ang,W,f)
	lit(p,s*.62,col,f*.68)
func line(p,q,size,col,op,kind='lance',plus=true):
	var path=q-p
	if path.length_squared()<.01:return
	tile(kind,(p+q)*.5,path.length(),size*z,path.angle(),col,op,plus)
func filament(points,width,col,f,mat='flow',fade=.65,plus=true):
	if f<.003:return
	var hi=points.size()-1
	var j0
	var j1
	var prev=0.0
	for i in hi+1:
		var u=float(i)/hi
		var p=points[i]
		var dy=(points[mini(hi,i+1)]-points[maxi(0,i-1)]).normalized().orthogonal()
		var k=pow(maxf(.0002,sin(PI*u)),fade)
		var w=width*z*.5*k
		var l=p-dy*w
		var h=p+dy*w
		var strength=f*minf(1,k*2.6)
		if i:quad(mat,j0,l,h,j1,col,prev,strength,plus,.65)
		prev=strength
		j0=l
		j1=h
func arc(p,rad,start,sweep,tilt,rise,segments=24):
	var q=PackedVector2Array()
	for j in segments+1:
		var u=j/float(segments)
		var phi=start+sweep*u
		q.append(p+(vec(phi)*Vector2(rad,rad*tilt)).rotated(rise)*z)
	return q
func sword(tip,ang,length,col,f,skin=1):
	if f<.01:return
	blade_count+=1
	var d=vec(ang)*length*z
	var p=tip-d*.5
	if detail==0:line(tip-d*.79,tip,length*.65,col,.41*f,'halo')
	var size=[.309,.289,.283,.307,.813,.813,.813,.813][skin]*length
	if detail>=2:
		sprite('blade'+str(skin),p,size,length,ang-PI*.5,W.lerp(col,.27),f)
		return
	sprite('blade'+str(skin),p,size,length,ang-PI*.5,Color.WHITE,f,false)
	sprite('blade'+str(skin),p,size,length,ang-PI*.5,col,.21*f)
	line(tip-d*.74,tip,length*.088,W,.77*f)
	if detail==0 and length>40:flare(tip-d*(.32+.23*sin(t*12)),length*.24,col,.58*f,ang)
func seal(p,size,col,op,level):
	if op<=0:return
	sprite('halo',p,size*2.6,size*1.43,0,D,op*.9,false)
	sprite('seal',p,size*2,size*2,.17*t,col,op*.95,true,.5)
	if level and detail<2:
		sprite('glyph',p+V*z*3,size*2.18,size*2.18,-.39*t,W,op*.82,true,.5)
		sprite('sig',p+V*z*5,size*1.53,size*1.53,-t*.45,col,op,true,.5)
	if level==2 and detail<2:
		sprite('rosette',p+V*z*8,size*.91,size*.91,t*.96,W,op*.75,true,.5)
func charge(p,x,length,col):
	var f=window(x,0,.25*length,length,length+.16)
	if f<=0:return
	var u=clampf(x/length,0,1)
	lit(p,124,col,.35*f)
	if detail==0:
		for j in 3+r:
			var rad=46+15*r+7*sin(j+2.5*x)
			var path=arc(p,rad*(1-.72*u),TAU*j/(3+r)+4*u,1.92,.58,j*.94,12)
			filament(path,9,col,.59*f)
			filament(path,3,W,.7*f,'rim')
		for j in 9+6*r:
			var v=fposmod(noise(j)+u,.999)
			var q=p+vec(j*2.4+u*.7)*(58+25*r)*z*(1-v)
			line(q,q.lerp(p,.25),1.6+v*4,col,f*e(v))
	flare(p,21+29*u,col,f,.2-u*.5)
func burst(p,x,ang,col,power,seedval):
	if x<0 or x>.47:return
	event_count+=1
	var u=clampf(x/.38,0,1)
	var f=1-e(x/.31)
	var d=vec(ang)
	var dist=1-pow(1-u,4)
	power*= [1.0,.87,.72,.67][detail]
	if detail<2:
		sprite("mist",p+d*dist*19*z,89*power*(.5+dist),51*power,ang,D,.73*f,false)
		sprite("dust",p,power*(36+78*dist),power*(33+48*dist),ang+u,col,f*.73)
		sprite("spray",p+d*dist*12*z,146*power,77*power,ang,col,f)
	lit(p,power*117,col,.8*f)
	flare(p,(95-32*u)*power,col,1-e(x/.16),ang)
	line(p-d*35*z*power,p+d*79*z*power,16*power,W,1-e(x/.115))
	for j in [22,12,6,3][detail]:
		var rng=noise(seedval*9+j)
		var age=x/(.17+.27*noise(j*3))
		if age>=1:continue
		var v=vec(ang+(noise(11+j)-.5)*2.85+(PI if j%4==0 else 0.0))
		var l=(18+63*rng)*power
		var sp=p+(v*l*(1-pow(1-age,3))+Vector2.DOWN*18*age*age)*z
		line(sp,sp-v*z*(l*.44*(1-age)+1.6),1.2+2.7*noise(j+12),W.lerp(col,rng),1-age,'chip')
		if detail==0:lit(sp,8,col,.71*(1-age))
func slash(p,start,sweep,rad,angle,x,col,life):
	if x<0 or x>life:return
	var u=x/life
	var f=window(u,0,.16,.48,1)
	var front=1-pow(1-minf(1,u*1.9),2.3)
	var tail=e((u-.12)/.88)
	var rad_now=rad*(.77+.23*front+.07*tail)
	var q=arc(p,rad_now,start+sweep*tail,sweep*(front-tail),.55,angle,22 if detail<2 else 11)
	filament(q,rad*.47,D,.83*f,'flow',.5,false)
	filament(q,rad*.46,col,.94*f)
	filament(q,rad*.085,W,.84*f,'rim')
	if detail<2:
		filament(q,rad*.045,W,f,'rim')
		for j in 3:
			var path=arc(p,rad_now*(.86+.067*j+.045*sin(t*14+j)),start+sweep*tail-.18,sweep*(front-tail)*.97,.54,angle+.026*j,21)
			filament(path,rad*(.021+.12*int(j==0)),col,.72*f,'flow' if j==0 else 'rim')
		flare(q[-1],rad*.51,col,f*.94,angle)
func cut(x,n,down):
	if x<-.23 or x>.49:return
	var u=window(x,-.22,-.046,.012,.23)
	var d=(b-a).normalized()
	var strike=(PI*.5 if down else d.angle()+(.0 if r==0 else [.27,-.26,.13,-.12,0.0][n]))
	var mid=b if down else a.lerp(b,.56)
	var col=K.lerp(W,.13*n)
	if u>0:
		if down:
			u*=e((x+.145)/.11)
		var ang=strike-(1-e((x+.21)/.225))*(.12 if down else 1.58*(-1 if n%2 else 1))
		var tip=b+V*(1-e((x+.22)/.225))*81*z if down else mid+vec(ang)*(b-a).length()*.52
		sword(tip,ang,124 if down else (b-a).length()/z*.84+19,col,u,1 if down else [4,5,6][r])
	if not down:
		slash(mid,(-1.72 if n%2==0 else 1.72),(3.11 if n%2==0 else -3.11),(b-a).length()*.57/z,strike,x+.098,col,.36)
	if x>=0:
		var f=1-e(x/.39)
		var start=b+V*128*z if down else a
		line(start,b,29,col,.78*f,'flow')
		line(start,b,12,W,f)
		if down:
			sprite('ash',b,149*(1-f*.79),75*(1-f*.79),t,col,f)
			sprite('halo',b,58,249,0,col,f*.58)
func stream_path(points,col,weight,op):
	if op<=0:return
	filament(points,31*weight,D,.79*op,'rim',.72,false)
	filament(points,27*weight,col,.86*op)
	filament(points,6*weight,W,op,'rim')
	if detail==0:
		for j in 3:
			var qs=PackedVector2Array()
			for k in points.size():
				var u=float(k)/(points.size()-1)
				var w=(points[mini(k+1,points.size()-1)]-points[maxi(k-1,0)]).normalized().orthogonal()
				qs.append(points[k]+w*z*sin(u*8+j*2+t*11)*weight*7*sin(u*PI))
			filament(qs,2.4,col,.85*op,'rim')
func water(p,q,x,dur,returning,blink=false):
	if x<0 or x>dur+.23:return
	var u=minf(1,x/dur)
	var f=1-e((x-dur)/.23)
	var d=(q-p).normalized()
	var pts=PackedVector2Array()
	for j in 19:
		var v=j/18.0
		var h=lerpf(maxf(0,u-.69+.57*(1-f)),u,v)
		pts.append(p.lerp(q,h)+d.orthogonal()*z*4*sin(v*6+t*11)*sin(PI*v))
	stream_path(pts,J if returning else M,.86+r*.17,f*(1.0 if blink else .64))
	var tip=p.lerp(q,u)
	if not blink:
		sword(tip,d.angle(),63+r*10,M,f*(1-e((x-dur)/.045))*e(x/.042),0)
		if detail<2:sprite('silk',tip-d*61*z,125,67,d.angle(),J,.58*f*e(x/.10))
	else:
		slash(tip,-1.51,2.94,32+r*4,d.angle(),x,M,dur+.13)
	if detail<2:
		for j in 10:
			var pt=pts[j+4]+d.orthogonal()*z*(noise(j)-.5)*35
			lit(pt,4+noise(35+j)*6,M,f)
func guard(x,life):
	if x<0 or x>life+.38:return
	var f=window(x,0,.16,life,life+.38)
	var radius=(39+r*7)*(1+.04*sin(x*5))
	var op=f*(.36+.30*exp(-x*3)+.46*exp(-absf(x-.73)*9))
	for j in 4+r*2:
		var phi=TAU*j/(4+2*r)+x*1.4
		if (sin(phi)>0)!=(pass_index==1):continue
		var p=a+iso(phi)*radius*z+V*z*4*sin(phi*2+x*3)
		var h=47+10*r
		sword(p+V*z*h*.47,-PI*.5+.27*cos(phi),h,K,op,5 if r==0 else 6)
		if r>=1 and detail<2:
			var q=arc(a,radius,phi-.42,.84,.5,0,9)
			filament(q,50,K,.55*op,'flow',.33)
			filament(q,4,W,.67*op,'rim')
	if pass_index==0:
		seal(o,radius*1.38,K,op*.72,r)
		sprite('ash',o,2*radius*(1+e(x/.45)),radius*(1+e(x/.45)),0,K,1-e(x/.6))
	else:
		slash(a,-PI,TAU,48*(2+r),0,x,K,.45)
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
		seal(target,size,K,intensity*(.34+.20*e((t-cue)/.33)),r)
		if detail<2:
			sprite("coil",target,2.26*size,2.26*size,-t*.59,tone,intensity*.38,true,.5)
			lit(target,size*2,tone,.36*intensity,.55)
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
		var initial=a+Vector2(wing*114+22,-54-68*absf(wing))*z
		var orient=path
		var life=window(t,.03+absf(wing)*.13,launch*.85,cue+inward,cue+inward+.16)
		if t<launch:
			p=initial.lerp(a,e((t-launch*.65)/(launch*.35)))
			orient=lerp_angle(-PI*.5+wing*1.35,path,e((t-launch*.45)/(.55*launch)))
		elif t>=arrival:
			orient=lerp_angle(path,PI*.5+cos(ang)*.31,e((t-arrival)/.128))
			orient=lerp_angle(orient,aim,e((t-cue+.24)/.24))
			var hold=window(t,arrival,arrival+.18,cue-.16,cue)
			p+=V*z*(17+6*sin(ang*2+t*5))*hold
			if hold>0 and detail==0:
				line(wp,p,10,tone,.52*hold,'flow')
				sprite('sig',wp,49,24,0,K,.6*hold)
		if life>0:
			var travel=(t>launch and t<arrival) or (t>=cue and h<1)
			var spread=(4.2+r*.9) if travel else (7+r)
			if travel or t<launch:
				var overlap=clampf(p.distance_to(a)/(112*z),0.0,1.0) if home else clampf(p.distance_to(b)/(96*z),0.0,1.0)
				life*=lerpf(1.18/count,.67,overlap*overlap)
			if t>=cue+inward:life*=1.1/count
			if travel and detail<3:
				var q=p-vec(orient)*z*minf(99,(wp-a).length()/z*.55)
				line(q,p,24,tone,.44*life,'flow')
				line(q,p,8,W,life*.64)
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
		var tip=b+V*z*37*(1-pow(e((age+.31)/.31),2))
		sword(tip,PI*.5,121,K,finish,1)
		line(tip,tip+V*z*120,58,tone,finish*.82,'flow')
		flare(tip+V*z*88,77,K,finish,.0)
	elif r<2:
		for i in 2+r:
			slash(b,i*2.4+t*2,3.02,53+15*r,.24*i,age+.25,K if i%2==0 else tone,.49)
	if age>=0:
		var fade=1-e(age/.54)
		lit(b,size*1.75,K,fade*.47)
		flare(b,147,K,1-e(age/.21))
		for j in [26,17,9,4][detail]:
			var d=vec(j*2.4)*Vector2(1,.62)
			var p=b+d*size*z*(1-exp(-age*7))*(.37+.69*noise(j))
			line(p,p-d*(12+32*noise(j+1))*z,2+4*noise(j),K.lerp(W,noise(j)),fade,'chip')
func render_skill():
	if sid=="F10":
		command()
		return
	if sid=="F05":
		var life=float(2+r)
		guard(t-.25,life)
		if pass_index==1:
			charge(a,t,.25,K)
			var q=t-.35-life
			if q>=0 and q<.46 and has("return"):
				var v=a.lerp(b,minf(1.0,q*20/(a.distance_to(b)/z/48)))
				line(a,v,23,K,1-e(q/.42),'flow')
				sword(v,(b-a).angle(),75,K,1-e(q/.38),5)
		return
	if pass_index==0:return
	match sid:
		"F01":
			var times=[[.30],[.30,.65,1.0],[.35,.65,.95,1.25,1.55]][r]
			charge(a,t,times[0],K)
			for j in times.size():cut(t-times[j],j,j==4)
		"F03":
			for k in receipts:
				if k.type=="dash":
					water(k.p,k.q,t-k.at,k.duration,k.index==1,true)
		"F08":
			charge(a,t,.15,M)
			for k in receipts:
				if k.type=="fly":
					water(k.p,k.q,t-k.at,k.duration,k.index>0)
				if k.type=="hover" and t>=k.at and t<k.at+k.duration:
					var u=(t-k.at)/k.duration
					sword(k.p,dir.angle()+PI*e(u),63+r*10,M,window(u,0,.17,.9,1),0)
					sprite('coil',k.p,69,49,t*6,M,.77*sin(PI*u))
		"F06":
			charge(a,t,.12,K)
			var duration=(b-a).length()/z/48/20
			var q=a.lerp(b,clampf((t-.12)/duration,0,1))
			var f=window(t,.12,.16,.12+duration,.39+duration)
			var skew=dir.orthogonal()
			line(a,q,43,D,.91*f,'flow',false)
			for j in r+1:
				var side=(j-r*.5)
				var p0=a+skew*side*z*23
				var helix=PackedVector2Array()
				for m in 17:
					var u=m/16.
					helix.append(p0.lerp(q,u)+skew*z*side*7*sin(u*TAU+t*19)*sin(PI*u))
				filament(helix,7,K,.89*f,'rim')
			line(a,q,36,K,.86*f,'flow')
			line(a,q,11,W,f)
			flare(q,68,K,f,(q-a).angle())
			if has("sever"):
				var x=t-.12-duration
				if x>=0 and x<.35:
					for j in [-1,1]:
						var d=vec(-.97)*j
						line(b+d*x*z*52,b+d*z*57,7,I,1-e(x/.35))
		"F07":
			var f=window(t,.25,.36,4.25+r,4.6+r)
			charge(a,t,.25,R)
			var edge=edge_b-edge_a
			line(edge_a,edge_b,22+r*5,R,.79*f,'flow')
			line(edge_a,edge_b,6,K,.92*f,'rim')
			lit(edge_a.lerp(edge_b,.67),51+r*6,R,.29*f)
			for j in [15,9,4,2][detail]:
				var u=fposmod(t*2.25+noise(j),1.0)
				var p=edge_a.lerp(edge_b,noise(9+j))+z*Vector2(sin(6*u+j)*2,-u*(11+6*r))
				sprite('mist',p,10+3*r,22+r*4,-u*.45,R,(1-u)*f)
				line(p,p+V*z*5,1.9,K,f*(1-u),'chip')
			if r>0:
				var q=arc(edge_b,9+3*r,t*8,4.52,.45,edge.angle(),12)
				filament(q,5,K,f*.85,'flow')
			if r==2:
				sprite('silk',edge_b+V*13*z,48,21,-1.38+sin(t*12)*.15,R,.92*f)
			for k in receipts:
				if k.type=='swing':slash(a,-1.57,3.18,53+7*r,.18,t-k.at+.11,R,.44)
		"P02","P07":
			for k in receipts:
				var x=t-k.at
				if k.type=="mark" and x>=0 and x<k.duration:
					for i in k.index:
						var p=b+V*(49+3*sin(x*7+i)+4*r)*z+H*(i-(k.index-1)*.5)*z*14
						sword(p,PI*.5+(i-(k.index-1)*.5)*r*.14,25,K,.95,4)
						if r==2:lit(p,13,K,.69)
					if r>0:
						var q=arc(b+V*z*56,27,0,PI,.36,0,16)
						filament(q,4,K,.76,'rim')
					if r==2:
						sprite('sig',b+V*58*z,66,55,t,W,.68)
					lit(b+V*56*z,57,K,.38,.52)
				if k.type=="wound" and x>=0 and x<k.duration:
					sprite('coil',b,47,46,-t*1.52,R,.87)
					lit(b,36,R,.36+.18*sin(x*7))
					if r>0:
						sprite('sig',b,35,37,t*.7,K,.68)
						sprite('mist',b+V*z*9,34,58,-.15,R,.78)
					if r==2:
						for j in 3:
							var q=arc(b,21,j*TAU/3-t*1.7,1.6,.78,-.65,10)
							filament(q,5,K,.7,'rim')
					for j in 7:
						var u=fposmod(x*1.41+noise(j),1)
						lit(b+V*z*36*u+H*z*(noise(j)-.5)*25,9,K,1-u)
				if k.type=="spend" and x>=0 and x<.42:
					sprite("dust",b,78,78,-t,K,1-e(x/.42))
				if k.type=="ignite" and x>=0 and x<.55:
					sprite('mist',b+V*z*57*x,77,117,-x,R,1-e(x/.55))
					for j in 2+r:
						var v=V.rotated((j-(1+r)*.5)*.47)
						var p=b+v*z*(21+56*e(x/.52))
						sprite('silk',p,87,34,v.angle(),K if j%2 else R,1-e(x/.55))
		"P04","P09":
			for k in receipts:
				var x=t-k.at
				if k.type=='ready' and x>=0 and x<k.duration:
					sprite('sig',a+V*z*29,34,34,t,K,.78)
					if sid=="P04":
						for j in 4:
							var p=a+V*z*29+vec(PI*.5*j+t*2)*z*13
							lit(p,11,W,.86)
					else:
						for j in r+1:
							var q=arc(a+V*z*29,15+j*5,t*2+j*1.8,2.45,.71,-.62)
							filament(q,5,I,.87,'rim')
					lit(a+V*z*29,39,K,.55)
				if k.type=="dodge" and x>=0 and x<.31:
					for j in r+1:
						sprite("idle_right_00" if dir.x>=0 else "idle_left_00",o+V*38.6*z-dir*(16+j*12)*z*e(x/.27),104,104,0,I,(.69-.13*j)*(1-e(x/.31)))
					sprite('silk',o+V*28*z-dir*14*z,91,82,dir.angle(),M,1-e(x/.31))
				if k.type=='child' and x>=0 and x<k.duration+.18:
					var p=a.lerp(b,clampf(x/k.duration,0,1))
					line(a,p,9,K,1-e((x-k.duration)/.18))
					sword(p,dir.angle(),41,K,1-e((x-k.duration)/.15),4)
				if k.type=='swing':slash(a,-1.52,3.08,61,.07,x+.09,K,.38)
func has(kind):
	for k in receipts:
		if k.type==kind and t>=k.at:return true
	return false

# View-only adapter. Positions in projected pixels, times in seconds relative to commit.
func present(packet,back):
	pass_index=0 if back else 1
	edge_a=packet.get("edge_a",packet.hand)
	edge_b=packet.get("edge_b",packet.hand)
	t=packet.time
	sid=packet.skill
	r=packet.realm
	z=packet.scale
	o=packet.root
	a=packet.hand
	b=packet.aim
	dir=(b-a).normalized()
	receipts=packet.events
	render_skill()
	if back:return
	for k in receipts:
		if k.type=="contact" and t>=k.at and t<k.at+.47:
			burst(k.p,t-k.at,k.ang,k.tint,k.force,k.seed)
