"""Biome master geometry for Realm30. Original Blender mesh assets, deterministic
local seeds. Reuse World Factory roof/tile and timber construction; no atlas images."""
import math,random
from mathutils import Vector
from math import sin,cos,pi
def build(F,kind,variant=0,biome="jade"):
    rng=random.Random(92026+variant*771+sum(map(ord,kind+biome)))
    mat,mesh,cube,rod,tube=map(F.get,("mat","mesh","cube","rod","tube_batch"))
    F["palette"]("indigo" if kind=="pagoda" else ("jade" if biome in ("jade","bamboo","pine","willow","wind") else "slate"))
    # Surface detail lives in the reusable assets, not the terrain shader.
    for n,col,rough,metal,grain in [
        ("bark",(.115,.074,.039),.93,0,.38),("bark_lite",(.23,.14,.073),.91,0,.34),
        ("needle_deep",(.035,.105,.055),.89,0,.23),("needle_mid",(.075,.22,.105),.83,0,.22),
        ("needle_tip",(.20,.37,.14),.80,0,.19),("willow_deep",(.065,.18,.045),.84,0,.2),
        ("willow_mid",(.16,.34,.075),.82,0,.24),("willow_tip",(.32,.47,.13),.81,0,.2),
        ("snow_tip",(.76,.86,.89),.88,0,.12),("snow_shadow",(.36,.49,.54),.85,0,.16),
        ("basalt",(.14,.15,.16),.87,0,.35),("rock_edge",(.25,.27,.27),.83,0,.25),
        ("rock_dark",(.078,.083,.088),.95,0,.32),("moss_detail",(.18,.27,.085),.91,0,.26),
        ("dry_grass",(.32,.23,.105),.93,0,.25),("bone",(.58,.50,.36),.82,0,.22),
        ("ash_gravel",(.27,.22,.18),.94,0,.35),("ember",(.57,.09,.019),.48,.10,.18),
        ("carved_stone",(.29,.33,.30),.81,0,.23),("stone_trim",(.47,.49,.41),.73,0,.16),
        ("old_stone",(.29,.28,.23),.87,0,.3),("gold_trim",(.53,.32,.085),.43,.62,.15),
        ("glazed_panel",(.055,.21,.18),.53,.10,.19),("plaster",(.58,.51,.38),.82,0,.15),
        ("crystal",(.085,.21,.34),.31,.23,.19),("crystal_lite",(.29,.48,.62),.33,.17,.15)]:
        mat(n,col,rough,metal,grain)
    def beam(name,a,b,width,material):
        a,b=Vector(a),Vector(b);d=b-a
        if d.length<1e-5:return
        # rods are actual tapered-looking structural members at this scale.
        return rod(a,b,width,material,name,n=8)
    def tapered(name,points,radii,material,n=9):
        vs=[];fs=[]
        for i,p in enumerate(points):
            p=Vector(p);d=(Vector(points[min(i+1,len(points)-1)])-Vector(points[max(i-1,0)])).normalized()
            u=d.cross(Vector((0,0,1)))
            if u.length<1e-5:u=d.cross(Vector((1,0,0)))
            u.normalize();v=d.cross(u)
            vs.extend([tuple(p+radii[i]*(cos(2*pi*j/n)*u+sin(2*pi*j/n)*v)*(1+.10*sin(j*2.3+i))) for j in range(n)])
        fs=[tuple(reversed(range(n))),tuple((len(points)-1)*n+j for j in range(n))]
        fs += [(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(len(points)-1) for j in range(n)]
        return mesh(name,vs,fs,material,True)
    # Folded leaf geometry, batched by pigment. Never use sphere/ellipsoid foliage.
    leaves={}
    def leaf(p,d,length,width,material,arch=.12):
        p=Vector(p);d=Vector(d).normalized()
        side=d.cross(Vector((0,0,1)))
        if side.length<1e-5:side=d.cross(Vector((1,0,0)))
        side.normalize();mid=p+d*length*.48;tip=p+d*length+Vector((0,0,-length*arch))
        v,f=leaves.setdefault(material,([],[]));off=len(v)
        v.extend([tuple(p),tuple(mid+side*width),tuple(mid+Vector((0,0,width*.32))),tuple(mid-side*width),tuple(tip)])
        f.extend([(off,off+1,off+2),(off,off+2,off+3),(off+1,off+4,off+2),(off+2,off+4,off+3)])
    def flush():
        for material,(v,f) in leaves.items():
            if f:mesh("layered foliage "+material,v,f,material,True)
    def pine():
        h=3.8+variant*.16;lean=.13 if biome=="wind" else .065
        def center(z):return Vector((lean*z+.06*sin(z*1.3),.09*sin(z*.7),z))
        pts=[center(h*i/7) for i in range(8)]
        tapered("tapered pine trunk",pts,[.16*(1-i/8)+.012 for i in range(8)],"bark",10)
        for k in range(5):
            a=k*2*pi/5;tip=Vector((.44*cos(a),.44*sin(a),.025))
            tapered("root flare",[center(.18),tip],[.09,.018],"bark")
        for tier in range(9):
            z=h*(.29+tier*.077);radius=h*(.33*(1-tier/10)+.025)
            for j in range(3 if tier<6 else 2):
                a=tier*2.399+j*2*pi/3+rng.uniform(-.23,.23)
                start=center(z-.10);end=center(z)+Vector((radius*cos(a),radius*sin(a),.10+rng.uniform(-.06,.18)))
                bend=start.lerp(end,.55)+Vector((0,0,-.09))
                tapered("angled pine limb",[start,bend,end],[.052*(1-tier*.07),.025,.008],"bark",7)
                for k in range(5):
                    q=bend.lerp(end,k/5);theta=a+(-1)**k*.72
                    tip=q+Vector((cos(theta),sin(theta),.34))*radius*.34
                    beam("twig",q,tip,.009,"bark_lite")
                    for m in range(18):
                        f=rng.uniform(.06,1);p=q.lerp(tip,f)+Vector((rng.uniform(-.11,.11),rng.uniform(-.11,.11),rng.uniform(-.06,.08)))
                        ang=theta+rng.uniform(-1.3,1.3)
                        color=rng.choice(("needle_deep","needle_mid","needle_mid","needle_tip")) if biome!="snow" else rng.choice(("needle_deep","snow_shadow","snow_tip","snow_tip"))
                        for n in range(3):
                            angle=ang+(n-1)*.70
                            leaf(p,(cos(angle),sin(angle),rng.uniform(.05,.65)),rng.uniform(.17,.36),rng.uniform(.019,.045),color,.08)
        for j in range(40):
            a=j*2.399;p=center(h*.85+rng.random()*h*.15)
            leaf(p,(cos(a),sin(a),.65),.25,.035,"snow_tip" if biome=="snow" else "needle_tip")
        flush()
    def willow():
        h=3.6+variant*.15
        p0=Vector((0,0,0));p1=Vector((.18,-.12,h*.48));p2=Vector((-.05,.08,h*.78))
        tapered("gnarled willow trunk",[p0,p1,p2,Vector((.18,.18,h))],[.19,.145,.09,.025],"bark")
        for j in range(10):
            a=j*2.399;rad=rng.uniform(.75,1.5);start=p1.lerp(p2,rng.uniform(.1,1))
            mid=Vector((.6*rad*cos(a),.6*rad*sin(a),h*.88))
            tip=Vector((rad*cos(a),rad*sin(a),h*rng.uniform(.75,.96)))
            tapered("arching willow branch",[start,mid,tip],[.075,.04,.014],"bark",8)
            for k in range(6):
                q=mid.lerp(tip,(k+1)/7)
                ang=a+(k-2.5)*.18
                bend=q+Vector((.22*cos(ang),.22*sin(ang),-.28))
                end=bend+Vector((.12*cos(ang),.12*sin(ang),-rng.uniform(.7,1.25)))
                tapered("pendulous willow twig",[q,bend,end],[.012,.007,.003],"bark_lite",5)
                for m in range(14):
                    b=bend.lerp(end,m/14);theta=ang+(-1)**m*.85
                    leaf(b,(cos(theta),sin(theta),-.8),rng.uniform(.17,.31),.033,rng.choice(("willow_deep","willow_mid","willow_mid","willow_tip")),.12)
        flush()
    def deadwood():
        h=2.85+variant*.18
        pts=[(0,0,0),(.12,.02,h*.35),(-.10,.08,h*.68),(.22,-.12,h)]
        tapered("weathered split trunk",pts,[.18,.12,.075,.023],"bark",10)
        for i in range(6):
            a=i*2.399;z=h*(.28+.105*i)
            q=Vector((.08*sin(i),.025,z));b=q+Vector((.43*cos(a),.43*sin(a),.34))
            t=b+Vector((.40*cos(a+.25),.40*sin(a+.25),.33))
            tapered("broken angular limb",[q,b,t],[.068,.035,.011],"bark_lite",8)
            for k in (-1,1):
                end=t+Vector((.22*cos(a+k*.75),.22*sin(a+k*.75),.28))
                tapered("forked dry twig",[b.lerp(t,.65),t,end],[.019,.012,.004],"bark",6)
        for i in range(5):
            a=i*2*pi/5
            tapered("exposed root",[(0,0,.18),(.42*cos(a),.42*sin(a),.02)],[.10,.02],"bark")
    def rock_cluster(small=False):
        count=4 if small else 6
        for j in range(count):
            a=j*2.399;rad=(.16 if small else .38)*math.sqrt(j)
            x,y=rad*cos(a),rad*sin(a)
            ht=rng.uniform(.12,.38) if small else rng.uniform(.70,2.9)*(1 if j==0 else .72)
            R=rng.uniform(.10,.25) if small else rng.uniform(.30,.65)
            n=8;vs=[]
            crystal=biome in ("astral","storm","snow") and not small
            for level in range(5):
                z=level/4;rr=R*[.91,1,.84,.65,.12][level]
                for i in range(n):
                    b=i*2*pi/n+.11*level
                    r=rr*rng.uniform(.74,1.24)
                    vs.append((x+r*cos(b)+.12*z,y+r*sin(b)-.10*z,ht*z+rng.uniform(-.045,.045)*ht))
            fs=[tuple(reversed(range(n)))]
            for level in range(4):
                for i in range(n):
                    k=level*n+i;l=level*n+(i+1)%n
                    fs.extend([(k,l,l+n),(k,l+n,k+n)])
            fs.append(tuple(range(4*n,5*n)))
            material=("crystal" if j%2 else "crystal_lite") if crystal else ("ash_gravel" if biome in ("volcanic","ash","waste","blood") else "basalt")
            o=mesh("weathered layered mineral",vs,fs,material)
            o.data.materials.append(F["M"]["rock_edge"])
            o.data.materials.append(F["M"]["rock_dark"])
            if not crystal:
                for poly in o.data.polygons:
                    if poly.index%11==0:poly.material_index=1
                    elif poly.index%7==0:poly.material_index=2
    def clutter():
        if kind=="debris":
            rock_cluster(True)
            if biome=="volcanic":
                for j in range(3):
                    a=j*2.4;cube("cooled lava ember seam",(.12*cos(a),.12*sin(a),.035),(.13,.027,.025),"ember",.006)
            elif biome in ("blood","waste","ash"):
                for j in range(2):
                    a=rng.uniform(0,pi);beam("small weathered bone",(.12*cos(a),.12*sin(a),.06),(.33*cos(a),.33*sin(a),.10),.028,"bone")
            return
        for j in range(22 if kind=="grass" else 36):
            a=rng.uniform(0,2*pi);r=rng.uniform(.025,.23 if kind=="grass" else .36)
            p=(r*cos(a),r*sin(a),.015);h=rng.uniform(.15,.43 if kind=="grass" else .58)
            theta=a+rng.uniform(-.8,.8)
            material=rng.choice(("needle_mid","needle_tip","willow_mid","moss_detail"))
            if biome=="snow":material="snow_shadow"
            leaf(p,(.52*cos(theta),.52*sin(theta),.83),h,rng.uniform(.018,.040),material,.09)
            if kind=="shrub":
                leaf((p[0],p[1],h*.35),(cos(theta),sin(theta),.4),h*.55,.047,"willow_tip",.17)
        flush()
    def plinth(w,d,z=.0):
        cube("foundation course",(0,0,z+.075),(w,d,.15),"carved_stone")
        cube("moulded stone edge",(0,0,z+.19),(w*.96,d*.96,.11),"stone_trim")
        cube("paved deck",(0,0,z+.28),(w*.91,d*.89,.10),"carved_stone")
        for j in range(3):
            cube("broad approach stair",(0,-d*.44-.16-j*.16,z+.23-j*.07),(w*.58,.34,.13),"stone_trim",.018)
        for x in (-w*.38,w*.38):
            cube("stair cheek",(x,-d*.48,z+.25),(.25,.65,.28),"carved_stone")
    def bracket(x,y,z):
        for d in (-1,1):
            cube("dougong transverse arm",(x+d*.19,y,z),(.48,.17,.13),"wood_light",.018)
            cube("dougong cross arm",(x,y+d*.17,z+.09),(.18,.43,.12),"wood",.018)
        cube("golden bracket cap",(x,y,z+.16),(.42,.39,.10),"gold_trim",.012)
    def hall(w,d,h,grand=False):
        plinth(w*1.13,d*1.15);z=.33
        F["pavilion"](w,d,h,z=z,back=True,rails=True)
        for x in (-w*.39,w*.39):
            for y in (-d*.36,d*.36):bracket(x,y,z+h-.19)
        # Side screens with openings, decorative base rails and a restrained signboard.
        for x in (-w*.39,w*.39):
            for i in range(5):
                y=-d*.15+i*d*.12
                cube("side fretwork vertical",(x,y,z+.80),(.065,.065,.91),"wood_light",.012)
            for k in (.35,.74,1.19):
                cube("side fretwork rail",(x,d*.09,z+k),(.08,d*.51,.06),"wood",.01)
        cube("framed plaque",(0,-d*.40,z+h-.38),(w*.39,.095,.36),"wood",.02)
        cube("gilt plaque inset",(0,-d*.457,z+h-.38),(w*.33,.035,.23),"gold_trim",.01)
        if grand:
            # Decorative upper roof, using a true curved tiled roof over a clerestory.
            base=z+h+h*.40
            cube("upper clerestory",(0,0,base+.17),(w*.43,d*.40,.40),"plaster")
            for x in (-w*.18,w*.18):
                for y in (-d*.15,d*.15):F["post"](x,y,base,.60)
            F["roof"](w*.59,d*.65,base+.64,h*.24,corner=.15)
    def gate():
        plinth(5.7,1.85)
        # Moon portal retained as iconic silhouette; replace blank panels with framed lattice and coursed masonry.
        z=.33
        for i in range(30):
            a=2*pi*i/30+.013;b=2*pi*(i+1)/30-.013
            F["stone_arch_segment"](a,b,1.19,1.52,z+1.50,.24,"stone_trim" if i%3 else "carved_stone")
        for side in (-1,1):
            x=side*2.06
            for row in range(5):
                cube("masonry screen course",(x,0,z+.19+row*.31),(1.18,.43,.295),"carved_stone" if row%2 else "old_stone",.015)
            for dx in (-.51,.51):
                F["post"](x+dx,0,z,2.33)
                bracket(x+dx,0,z+2.1)
            cube("painted screen panel",(x,-.24,z+1.49),(.72,.05,.61),"glazed_panel")
            for j in range(5):
                cube("screen lattice",(x-.28+j*.14,-.28,z+1.49),(.032,.038,.56),"gold_trim",.005)
            F["roof"](1.55,1.16,z+2.34,.45,cx=x,corner=.14)
            F["lantern"](x,-.50,z+1.95)
        F["roof"](3.55,1.70,z+3.08,.72,corner=.27)
        cube("gate inscription",(0,-.31,z+2.91),(1.13,.09,.25),"gold_trim",.02)
    def ruin():
        # Individual broken masonry courses with bevels, stepped foot and fallen fragments.
        for i,(x,top) in enumerate(((-1.5,1.85),(-.3,.83),(1.15,1.42))):
            cube("weathered foundation",(x,0,.11),(.92,.96,.22),"old_stone",.045)
            for j in range(int(top/.28)):
                w=.60-rng.uniform(0,.11);o=cube("fractured coursed pier",(x+rng.uniform(-.035,.035),rng.uniform(-.045,.045),.26+j*.28),(w,.69,.26),"carved_stone" if j%3 else "old_stone",.055)
            cube("broken cornice",(x,0,.23+int(top/.28)*.28),(.84,.82,.16),"stone_trim",.035)
        o=cube("fallen lintel",(-.7,-.65,.16),(1.68,.45,.29),"old_stone",.05)
        o.rotation_euler.z=.12
        for j in range(7):
            a=j*2.399;cube("masonry rubble",(1.7*cos(a),.75*sin(a),.09),(rng.uniform(.18,.40),.28,.18),"old_stone",.04)
    def monument():
        plinth(2.7,2.35)
        material="crystal" if kind=="crystal" else "carved_stone"
        cube("pedestal foot",(0,0,.45),(1.40,1.15,.22),"old_stone")
        cube("beveled pedestal",(0,0,.64),(1.19,.93,.17),"stone_trim")
        if kind=="crystal":
            rock_cluster()
        else:
            cube("carved stele body",(0,0,1.72),(.83,.49,2.04),material,.095)
            cube("recessed inscription",(0,-.255,1.76),(.59,.045,1.49),"old_stone",.02)
            for i in range(6):
                z=1.18+i*.20
                cube("incised glyph stroke",(-.10,-.285,z),(.22,.022,.036),"gold_trim",.005)
                cube("incised glyph upright",(.07,-.285,z+.04),(.035,.023,.14),"gold_trim",.004)
            F["roof"](1.18,.90,2.78,.25,corner=.07)
        for x in (-1.0,1.0):
            cube("companion plinth",(x,.13,.36),(.52,.48,.15),"stone_trim")
            cube("companion tablet",(x,.13,.80),(.34,.29,.73),"carved_stone",.045)
    def bones():
        for i in range(6):
            x=(i-2.5)*.55;R=1.0*(1-.045*i);z=1.55*(1-.045*i)
            for side in (-1,1):
                pts=[(x+.08*sin(a),side*R*sin(a),.16+z*cos(a)) for a in [j*1.46/16 for j in range(17)]]
                tapered("tapered fossil rib",pts,[.105*(1-j/19)+.008 for j in range(17)],"bone",8)
            F["polygon_cylinder"]("weathered vertebra",(x,0,z+.12),.16,.14,"bone",8)
        for j in range(4):
            a=j*2.4;beam("fallen fossil",(.6*cos(a),1.0*sin(a),.075),(.6*cos(a)+.35,1.0*sin(a)+.19,.14),.06,"bone")
    def smallprop():
        if kind=="lantern":
            cube("carved lantern footing",(0,0,.07),(.48,.48,.14),"carved_stone")
            F["post"](0,0,.14,1.05)
            cube("lantern floor",(0,0,1.19),(.48,.48,.12),"stone_trim")
            cube("warm silk chamber",(0,0,1.43),(.33,.33,.38),"paper",.025)
            for x in (-.20,.20):
                for y in (-.20,.20):beam("lantern corner lattice",(x,y,1.22),(x,y,1.63),.025,"wood")
            F["roof"](.65,.65,1.64,.25,corner=.08)
        else:
            cube("stela foundation",(0,0,.075),(.64,.59,.15),"old_stone")
            cube("moulded foot",(0,0,.21),(.52,.48,.14),"stone_trim")
            cube("carved small tablet",(0,0,.68),(.38,.30,.82),"carved_stone",.052)
            cube("inset panel",(0,-.157,.69),(.24,.028,.52),"old_stone",.012)
            for j in range(3):cube("small carved mark",(0,-.175,.52+j*.14),(.13,.022,.032),"gold_trim",.004)
            cube("stone cap",(0,0,1.15),(.52,.41,.13),"stone_trim",.035)
    def bridge():
        L=3.45;W=.94
        def z(x):return .06+.65*max(0,1-(x/L)**2)
        for i in range(25):
            x=-L+2*L*(i+.5)/25
            cube("arched stone deck block",(x,0,z(x)-.05),(2*L/25+.016,2*W,.18),"stone_trim",.024)
        for side in (-1,1):
            paths=[]
            for offset in (.31,.63):
                paths.append([(x,side*W,z(x)+offset) for x in [-L+2*L*j/36 for j in range(37)]])
            tube("arched lacquer rails",paths,.055,"wood_light",9)
            for j in range(9):
                x=-L+2*L*j/8;zz=z(x)
                beam("bridge post",(x,side*W,zz),(x,side*W,zz+.67),.075,"wood")
                cube("post cap",(x,side*W,zz+.68),(.20,.20,.10),"gold_trim",.025)
            for j in range(16):
                x=-L+2*L*(j+.5)/16;zz=z(x)
                beam("bridge baluster",(x,side*W,zz+.05),(x,side*W,zz+.31),.033,"wood")
        for x in (-L,L):
            cube("stone abutment",(x,0,.05),(.43,2.1,.17),"carved_stone")
    if kind=="pine":pine()
    elif kind=="willow":willow()
    elif kind=="deadwood":deadwood()
    elif kind=="rock":rock_cluster()
    elif kind in ("grass","shrub","debris"):clutter()
    elif kind=="pavilion":hall(3.5,2.65,2.30)
    elif kind=="hall":hall(4.6,3.0,2.8,grand=True)
    elif kind=="pagoda":
        F["build_world"]("cloudwatch_pagoda")
        plinth(4.75,4.75)
        for j in range(8):
            a=j*2*pi/8;bracket(1.68*cos(a),1.68*sin(a),2.21)
    elif kind in ("gate","arch"):gate()
    elif kind=="ruin":ruin()
    elif kind in ("monolith","crystal"):monument()
    elif kind=="bones":bones()
    elif kind in ("stela","lantern"):smallprop()
    elif kind=="bridge":bridge()
    else:raise ValueError(kind)
