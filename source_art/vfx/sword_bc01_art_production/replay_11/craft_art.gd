extends "res://premium_art.gd"
# F10 craft transfer; existing fixture and all gameplay remain unchanged.
var craft_enabled=true
func render_skill():
	if sid!="F01" or r!=1 or not craft_enabled:
		super.render_skill()
		return
	var clocks=[.30,.65,1.0]
	if pass_index==0:
		for j in 3:
			var age=t-clocks[j]
			if age>=0 and age<.32 and has_contact_at(clocks[j]):
				var g=b-V*28*z
				sprite('ash',g,52+age*100,23+age*45,0,K,.42*(1-e(age/.32)),false)
		return
	for j in 3:craft_cut(t-clocks[j],j)
func has_contact_at(clock):
	for receipt in receipts:
		if receipt.type=='contact' and absf(receipt.at-clock)<.001:return true
	return false
func craft_cut(age,j):
	if age<-.19 or age>.27:return
	var u=e((age+.19)/.19)
	var d=(b-a).normalized()
	var normal=d.orthogonal()
	var flip=1.0 if j!=1 else -1.0
	var angle0=d.angle()+[.12,-.26,.05][j]
	var reach=(b-a).length()/z
	if age<0:
		var charge_f=window(age,-.19,-.12,-.02,.006)
		var focus=a+d*z*(12+13*u)
		for k in 3:
			var offset=vec(k*2.4+u*2.7)*Vector2(1,.68)*z*(18+10*k)*(1-.8*u)
			sprite('spark',focus+offset,12,5,offset.angle(),K,.65*charge_f)
		lit(focus,25+8*u,K,.42*charge_f)
	var swing=e((age+.12)/.145)
	var ang=angle0+flip*lerpf(-1.32,.36,swing)
	var mid=a.lerp(b,.09+.47*e((age+.115)/.15))+normal*flip*z*(8+9*sin(swing*PI))
	var tip=mid+vec(ang)*z*(reach*.37+15)
	var body_f=window(age,-.14,-.045,.015,.13)
	if body_f>.001:sword(tip,ang,reach*[.52,.57,.68][j]+17,K,body_f,1)
	# Existing authored wave pigment has real irregular taper and internal streaks.
	var spread=window(age,-.085,.005,.045,.20)
	if spread>.001:
		var progress=e((age+.085)/.20)
		var center=a.lerp(b,.48+.15*progress)+normal*z*flip*(16-26*progress)
		var width=reach*(.85+.20*progress)
		var height=[78.,93.,128.][j]*(.78+.28*progress)
		var theta=angle0+flip*lerpf(-.65,.15,progress)
		sprite('wave',center+V*9*z,width,height*flip,theta,Color(.10,.12,.23),.72*spread,false)
		sprite('wave',center,width,height*flip,theta,Color(1,.69,.24),.91*spread)
		sprite('wave',center+V*3*z,width*.92,height*.78*flip,theta,Color(1,.97,.79),.65*spread)
		if j==2:sprite('wave',center+V*22*z,width*.67,-height*.60*flip,theta-.28,Color(.45,.79,1),.45*spread)
		sprite('silk',a.lerp(b,.63)+normal*z*flip*22,reach*.45,23+8*j,theta,Color(.63,.8,1),.35*spread)
	if age>=0 and age<.19:
		for k in 6+j*3:
			var v=noise(j*39+k)
			var local=age/(.11+.09*v)
			if local>=1:continue
			var q=a.lerp(b,.25+.59*noise(k*7+j))+normal*z*flip*(6+v*27)*(1-exp(-local*4))
			sprite('spark',q,9+12*v,3+v*3,angle0+flip*.24,Color(1,.83,.48),(1-e(age/.19))*(1-local)*.7)
func burst(p,x,ang,col,power,seedval):
	if sid!="F01" or r!=1 or not craft_enabled:
		super.burst(p,x,ang,col,power,seedval)
		return
	if x<0 or x>.35:return
	event_count+=1
	var d=vec(ang)
	var u=e(x/.24)
	var f=1-e(x/.29)
	var core=1-e(x/.085)
	sprite('burst',p,45+u*17,40+u*12,ang,Color(1,.78,.35),.94*core)
	sprite('spark',p,76,20,ang,W,.95*core)
	sprite('spray',p+d*u*17*z,75+u*32,42+u*15,ang,K,.82*f)
	for k in 15:
		var q=noise(seedval*19+k)
		var local=x/(.14+.18*q)
		if local>1:continue
		var v=vec(ang+(noise(k+26)-.5)*2.2)
		var at=p+v*z*(22+q*59)*(1-pow(1-local,3))
		sprite('spark',at,7+q*15,3+q*3,v.angle(),K.lerp(W,q),.82*(1-local))
