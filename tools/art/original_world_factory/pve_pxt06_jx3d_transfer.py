"""Isolated JX3D craft study. Independently authored, no canonical map/route IDs."""
import math
import numpy as np
REV="JX3D_CRAFT_TRANSFER_V1"
SOURCE_TREE="3882274d58905ed8f01ed8d6dd57eb2c1db53c08"

def recipe(mode,tag,profile,cfg):
    assert (mode,tag) in (("SECT","R12"),("PVE","R02"))
    profile=dict(profile);cfg=dict(cfg)
    profile.update(map_id=None,route_id=None)
    if mode=="SECT":
        profile.update(name="Linh Dien Son Trang - candidate",biome="jade",layout="court",hero="hall",seed=22122601,palette=["42563D","778D56","A7AA78"])
        cfg.update(focus=[710,335],hero_scale=1.12,court=[710,435,200,115],path=[[-120,740],[260,710],[510,590],[740,590],[1010,585],[1260,655],[1640,685]],branch=[[740,590],[710,505],[710,435]],road_width=44,extra_routes=[[[510,590],[420,515],[365,435]],[[1010,585],[1090,495],[1150,410]],[[1010,585],[1080,680],[1100,720]]],clear=[730,735,155,95],groves=[[140,230,125,135,4.5],[1050,165,200,100,4.4],[1375,250,155,160,4.4],[175,940,170,115,3.8],[1420,960,145,110,3.5]],ridges=[[140,230,170,150,1.1],[1050,165,235,125,1.3],[1375,250,180,190,1.2],[175,940,185,130,.65],[1420,960,160,130,.75]],grove_limit=9,accents=[["AG05_JX_WORKSHOP",365,435,1.,0],["AG05_JX_STOREHOUSE",1150,410,.92,0],["AG05_JX_HERB_PLOT",1100,770,1.1,0],["AG05_JX_DWELLING",370,865,.88,0]],art_lots=[[365,435,145,95],[1150,410,140,85],[1100,770,195,130],[370,865,135,90]])
    else:
        profile.update(name="Tung Son Co Dao - candidate",biome="pine",layout="pass",hero="gate",seed=22122602,palette=["344B39","67805B","A5AD80"])
        cfg.update(focus=[720,305],hero_scale=1.2,court=[720,395,160,84],path=[[-140,780],[250,735],[460,650],[755,645],[1030,635],[1370,710],[1640,770]],branch=[[755,645],[740,510],[720,395]],road_width=54,extra_routes=[],clear=[765,650,360,222],groves=[[145,235,175,155,5.1],[420,140,185,100,5.0],[1170,180,225,135,4.9],[1400,390,150,155,4.6],[140,965,155,110,3.8],[1420,980,130,100,3.9]],ridges=[[145,235,205,175,1.8],[420,140,215,135,2.0],[1170,180,250,155,1.8],[1400,390,170,180,1.6],[140,965,170,130,.65],[1420,980,155,130,.8]],grove_limit=10,accents=[["AG05_JX_RUIN",355,395,.92,.25],["AG05_JX_RUIN",1170,390,.85,-.40]],art_lots=[[355,395,130,86],[1170,390,125,80]])
    cfg.update(name=profile["name"],revision=REV+"_"+mode,extra_courts=[],river=[],lake=None,bridge=None)
    return profile,cfg

def lot_mask(u,v,cfg,smooth):
    mask=np.zeros(np.broadcast_shapes(u.shape,v.shape))
    for x,y,rx,ry in cfg["art_lots"]:
        mask=np.maximum(mask,smooth((1.12-np.sqrt(((u-x)/rx)**2+((v-y)/ry)**2))/.30))
    return mask

def relief(u,v,cfg,protected):
    # Independently authored slope-aware decorative relief, not HighMap simulation.
    slope=np.zeros(np.broadcast_shapes(u.shape,v.shape))
    for x,y,rx,ry,h in cfg["ridges"]:
        du=(u-x)/rx;dv=(v-y)/ry
        slope+=h*np.exp(-2.1*(du*du+dv*dv))*np.sqrt((du/rx)**2+(dv/ry)**2)*100
    return -.14*np.clip(slope,0,1)*(.5+.5*np.cos(u*.043+v*.021+.8*np.sin(v*.016)))**4*(1-protected)

def build(F,kind):
    F["palette"]("slate")
    F["mat"]("plaster_old",(.47,.43,.32),.88,0,.17)
    F["mat"]("soil_bed",(.20,.115,.056),.92,0,.20)
    F["mat"]("crop_dark",(.075,.20,.032),.78,0,.18)
    F["mat"]("crop_light",(.22,.34,.065),.8,0,.13)
    cube,rod,roof,mesh,post=(F[x] for x in ("cube","rod","roof","mesh","post"))
    if kind in ("workshop","storehouse","dwelling"):
        w,d,h={"workshop":(4.7,3.,2.15),"storehouse":(3.8,3.5,2.35),"dwelling":(4.1,2.7,1.95)}[kind]
        cube("stone footing",(0,0,.14),(w+.4,d+.36,.28),"stone")
        cube("rear lime wall",(0,d*.43,.28+h*.49),(w,.15,h*.98),"plaster_old")
        for x in (-w*.46,w*.46):
            cube("side lime wall",(x,0,.28+h*.49),(.15,d*.86,h*.98),"plaster_old")
        for x in (-w*.46,0,w*.46):
            for y in (-d*.43,d*.43):post(x,y,.28,h)
        for y in (-d*.43,d*.43):cube("timber beam",(0,y,.28+h-.10),(w+.18,.18,.22),"wood")
        if kind!="workshop":
            for x in (-w*.33,w*.33):
                cube("front wall bay",(x,-d*.43,.28+h*.5),(w*.30,.15,h),"plaster_old")
                for i in range(4):cube("window lattice",(x+(i-1.5)*.14,-d*.52,1.28),(.045,.08,.60),"wood")
            cube("recessed door",(0,-d*.35,.98),(w*.31,.12,1.4),"wood")
        else:
            for x in (-w*.25,w*.25):
                cube("workbench",(x,-.25,.92),(1.35,.66,.13),"wood_light")
                for dx in (-.51,.51):
                    for dy in (-.22,.22):cube("bench leg",(x+dx,-.25+dy,.55),(.1,.1,.64),"wood")
            cube("kiln plinth",(w*.29,d*.19,.59),(.8,.78,.62),"stone")
        for i in range(3):cube("entry step",(0,-d*.5-.12*i,.20-.055*i),(w*.38,.28,.15),"stone")
        roof(w*1.14,d*1.22,.28+h+.03,h*.41,ridge_ratio=.68,corner=.09)
    elif kind=="herbs":
        for j in range(6):
            y=(j-2.5)*.72;vs=[];fs=[]
            for i in range(29):
                x=-2.8+i*.2;mid=y+.08*math.sin(x*1.6+j)
                for dy,z in ((-.31,.03),(-.19,.16),(0,.23),(.19,.16),(.31,.03)):vs.append((x,mid+dy,z))
            for i in range(28):
                for k in range(4):
                    a=i*5+k;fs.append((a,a+5,a+6,a+1))
            mesh("curved medicinal bed",vs,fs,"soil_bed",True)
            lv=[];lf=[]
            for i in range(12):
                x=-2.5+i*.45;mid=y+.08*math.sin(x*1.6+j)
                for q in range(5):
                    a=q*2*math.pi/5+i*.71;dx,dy=math.cos(a),math.sin(a);base=len(lv);z=.23
                    lv.extend([(x,mid,z),(x+dx*.15-dy*.085,mid+dy*.15+dx*.085,z+.15),(x+dx*.29,mid+dy*.29,z+.12),(x+dx*.15+dy*.085,mid+dy*.15-dx*.085,z+.15)])
                    lf.append((base,base+1,base+2,base+3))
            mesh("medicinal crop leaves",lv,lf,"crop_light" if j%2 else "crop_dark",True)
        for x in (-3.05,3.05):
            for y in (-2.4,0,2.4):rod((x,y,0),(x,y,.68),.055,"wood")
            for z in (.25,.52):rod((x,-2.4,z),(x,2.4,z),.035,"wood_light")
        for y in (-2.4,2.4):
            for x in (-3.05,-.72,.72,3.05):rod((x,y,0),(x,y,.68),.055,"wood")
            for x0,x1 in ((-3.05,-.72),(.72,3.05)):
                for z in (.25,.52):rod((x0,y,z),(x1,y,z),.035,"wood_light")
    elif kind=="ruin":
        cube("old stone footing",(0,0,.13),(3.9,1.15,.26),"stone")
        for i,h in enumerate((1.25,1.55,1.25,.80,.54,1.12,1.65)):
            x=(i-3)*.49
            for j in range(max(1,round(h/.24))):cube("irregular wall block",(x+.035*math.sin(j+i),0,.25+j*.24),(.47,.65+.04*math.sin(i+j),.225),"stone",.025)
        for x in (-1.72,1.72):cube("fragmented pier",(x,0,.83),(.42,.78,1.4),"stone")
    else:raise ValueError(kind)
