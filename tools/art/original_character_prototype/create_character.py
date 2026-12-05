"""AT10: original Guofeng male cultivator, all geometry authored in Blender Python.
No external geometry, textures, ImageGen, or runtime gameplay dependencies.
Front = -Y; ground origin = (0,0,0); Z up. Run from repository root.
"""
import bpy, math, json, pathlib, sys
from math import sin, cos, pi, sqrt
from mathutils import Vector, Matrix
from bpy_extras.object_utils import world_to_camera_view

OUT=pathlib.Path("character_prototype_output")
OUT.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
S=bpy.context.scene
M={}
C={}
for name in ("Anatomy","Face","Hair","Garments","Accessories","Weapon"):
    col=bpy.data.collections.new(name)
    S.collection.children.link(col)
    C[name]=col

def mat(name,color,rough=.48,metal=0,cloth=0):
    m=bpy.data.materials.new(name)
    m.diffuse_color=(*color,1)
    m.use_nodes=True
    n=m.node_tree.nodes
    p=n.get("Principled BSDF")
    p.inputs["Base Color"].default_value=(*color,1)
    p.inputs["Roughness"].default_value=rough
    p.inputs["Metallic"].default_value=metal
    if cloth:
        noise=n.new("ShaderNodeTexNoise")
        noise.inputs["Scale"].default_value=45
        noise.inputs["Detail"].default_value=2
        ramp=n.new("ShaderNodeValToRGB")
        ramp.color_ramp.elements[0].color=(*(v*(1-cloth) for v in color),1)
        ramp.color_ramp.elements[1].color=(*(min(1,v*(1+cloth)) for v in color),1)
        m.node_tree.links.new(noise.outputs["Fac"],ramp.inputs["Fac"])
        m.node_tree.links.new(ramp.outputs["Color"],p.inputs["Base Color"])
    M[name]=m

for args in [
    ("skin",(.72,.43,.30),.46,0,0),("skin_warm",(.60,.28,.19),.48,0,0),
    ("hair",(.018,.021,.028),.48,0,0),("hair_high",(.030,.034,.044),.48,0,0),
    ("hair_dark",(.014,.013,.021),.44,0,0),("brow",(.033,.021,.023),.55,0,0),
    ("eye_white",(.89,.79,.67),.35,0,0),("iris",(.10,.061,.045),.29,0,0),
    ("pupil",(.009,.007,.01),.28,0,0),("glint",(.95,.95,.89),.30,0,0),
    ("lip",(.35,.105,.084),.58,0,0),
    ("robe",(.025,.165,.132),.70,0,.10),("robe_light",(.055,.29,.215),.66,0,.10),
    ("robe_dark",(.021,.106,.10),.63,0,.10),("silk",(.72,.75,.60),.56,0,.07),
    ("silk_shadow",(.39,.49,.39),.65,0,.08),("thread",(.69,.50,.20),.47,.27,0),
    ("bronze",(.48,.29,.085),.32,.62,0),("gold",(.72,.49,.15),.32,.65,0),
    ("jade",(.085,.48,.29),.23,.12,0),("leather",(.044,.044,.045),.67,0,0),
    ("steel",(.58,.68,.73),.25,.72,0),("steel_ridge",(.81,.86,.84),.25,.72,0)
]: mat(*args)

def mesh(name,verts,faces,material,group,smooth=True):
    me=bpy.data.meshes.new(name)
    me.from_pydata(verts,[],faces)
    me.update()
    ob=bpy.data.objects.new(name,me)
    C[group].objects.link(ob)
    ob.data.materials.append(M[material])
    if smooth:
        for p in me.polygons: p.use_smooth=True
    return ob

def ellipsoid(name,center,scale,material,group,n=40,k=24):
    # Closed parametric surface with non-degenerate poles.
    x,y,z=center; rx,ry,rz=scale
    vs=[(x,y,z-rz)]
    for j in range(1,k):
        t=-pi/2+pi*j/k
        vs += [(x+rx*cos(t)*cos(2*pi*i/n),y+ry*cos(t)*sin(2*pi*i/n),z+rz*sin(t)) for i in range(n)]
    vs.append((x,y,z+rz))
    f=[(0,1+(i+1)%n,1+i) for i in range(n)]
    for j in range(k-2):
        a=1+j*n; b=a+n
        f += [(a+i,a+(i+1)%n,b+(i+1)%n,b+i) for i in range(n)]
    a=1+(k-2)*n; top=len(vs)-1
    f += [(a+i,a+(i+1)%n,top) for i in range(n)]
    return mesh(name,vs,f,material,group)

def loft(name,rings,material,group,n=64,fold=0,cap=True):
    # Horizontal sections: (z, center_x, center_y, radius_x, radius_y).
    vs=[]
    for j,(z,x,y,rx,ry) in enumerate(rings):
        for i in range(n):
            a=2*pi*i/n
            pleat=1+fold*(.5+.5*cos(10*a+.22*j))*sin(pi*(j+.5)/len(rings))
            vs.append((x+rx*pleat*cos(a),y+ry*pleat*sin(a),z))
    f=[]
    if cap: f.append(tuple(reversed(range(n))))
    for j in range(len(rings)-1):
        f += [(j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i) for i in range(n)]
    if cap: f.append(tuple(range((len(rings)-1)*n,len(rings)*n)))
    return mesh(name,vs,f,material,group)

def sweep(name,sections,material,group,n=24):
    # Closed elliptical sections following a spatial path; no external assets.
    pts=[Vector(s[0]) for s in sections]
    vs=[]
    for i,(p,rx,ry) in enumerate(sections):
        p=Vector(p)
        t=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
        ref=Vector((0,1,0))
        if abs(t.dot(ref))>.95: ref=Vector((1,0,0))
        u=t.cross(ref).normalized(); v=t.cross(u).normalized()
        vs.extend(tuple(p+rx*cos(2*pi*j/n)*u+ry*sin(2*pi*j/n)*v) for j in range(n))
    f=[tuple(reversed(range(n)))]
    for i in range(len(pts)-1):
        f += [(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for j in range(n)]
    f.append(tuple(range((len(pts)-1)*n,len(pts)*n)))
    return mesh(name,vs,f,material,group)

def line(name,pts,r,material,group):
    return sweep(name,[(p,r,r) for p in pts],material,group,12)

def ribbon(name,pts,widths,material,group):
    pts=[Vector(p) for p in pts]
    vs=[]
    for i,p in enumerate(pts):
        t=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
        u=t.cross(Vector((0,-1,0))).normalized()
        w=widths[i] if isinstance(widths,(list,tuple)) else widths
        vs.extend((tuple(p-u*w/2),tuple(p+u*w/2)))
    f=[(2*i,2*i+1,2*i+3,2*i+2) for i in range(len(pts)-1)]
    o=mesh(name,vs,f,material,group,False)
    mod=o.modifiers.new("Silk thickness","SOLIDIFY"); mod.thickness=.006; mod.offset=0
    b=o.modifiers.new("Bound edges","BEVEL"); b.width=.003; b.segments=2
    return o

# ANATOMY. Proportions approx. 3.2 heads tall (without hair ornament).
# Legs and torso are separate editable modules; not claimed rig-ready.
for side in (-1,1):
    x=.17*side
    loft("Trouser leg "+str(side),[(.13,x,.025,.115,.11),(.30,x,.02,.12,.12),(.60,x,.01,.115,.115),(.93,.15*side,0,.125,.13)],"robe_dark","Garments")
    ellipsoid("Soft boot "+str(side),(x,-.085,.102),(.155,.245,.102),"leather","Garments")
    loft("Boot cuff "+str(side),[(.13,x,.02,.126,.125),(.24,x,.02,.128,.127),(.30,x,.02,.118,.12)],"leather","Garments")
    loft("Boot embroidery "+str(side),[(.238,x,.02,.131,.130),(.26,x,.02,.129,.129)],"thread","Accessories")
loft("Neck",[(1.81,0,0,.13,.12),(1.98,0,-.006,.132,.12),(2.13,0,-.006,.147,.135)],"skin","Anatomy")
torso=[(1.19,0,.01,.252,.20),(1.32,0,.01,.255,.21),(1.48,0,.01,.29,.23),(1.65,0,.014,.34,.245),(1.78,0,.014,.35,.22),(1.88,0,0,.29,.17),(1.96,0,0,.155,.132)]
loft("Cross collar inner tunic",torso,"robe","Garments")

# Pleated robe: hem, inner skirt and open outer robe panels; geometry rather than decal.
skirt=[(.245,0,.035,.49,.335),(.29,0,.032,.49,.334),(.43,0,.032,.46,.31),(.66,0,.025,.39,.27),(.90,0,.015,.32,.235),(1.11,0,.01,.275,.218),(1.30,0,.01,.253,.205)]
loft("Long pleated inner robe",skirt,"silk","Garments",fold=.12)
# R2 visual acceptance: R1's independent folded inner and outer radii
# intersected, creating irregular ivory stripes on all four renders.
# This single continuous robe shell follows the exact inner pleat function,
# with positive outward clearance everywhere and no overlapping rear seam.
def outer_point(j,a,extra=0):
    z,x,y,rx,ry=skirt[j]
    inner=1+.12*(.5+.5*cos(10*a+.22*j))*sin(pi*(j+.5)/len(skirt))
    clearance=.145+.018*(1+cos(6*a+.32*j))
    if j==len(skirt)-1: clearance=.048 # tuck under the waist belt
    return (x+(rx*(inner+clearance)+extra)*cos(a),
            y+(ry*(inner+clearance)+extra)*sin(a),z)
n=112
vs=[]
for j in range(len(skirt)):
    opening=.48+.12*(1-j/(len(skirt)-1))
    start=-pi/2+opening
    stop=3*pi/2-opening
    for i in range(n+1):
        a=start+(stop-start)*i/n
        vs.append(outer_point(j,a))
f=[]
for j in range(len(skirt)-1):
    for i in range(n):
        a=j*(n+1)+i
        f.append((a,a+1,a+n+2,a+n+1))
outer=mesh("Continuous folded outer hanfu robe",vs,f,"robe","Garments")
sol=outer.modifiers.new("Tailored cloth thickness","SOLIDIFY")
sol.thickness=.008
sol.offset=0
for side,index in [("Right",0),("Left",n)]:
    edge=[vs[j*(n+1)+index] for j in range(len(skirt))]
    line(side+" embroidered opening",edge,.009,"thread","Accessories")
hem=vs[:n+1]
line("Continuous bound hem",hem,.010,"robe_dark","Accessories")
line("Continuous gold hem",[(x,y,z+.014) for x,y,z in hem],.006,"thread","Accessories")
def outer_surface(z,a,extra=.009):
    for j in range(len(skirt)-1):
        z0,z1=skirt[j][0],skirt[j+1][0]
        if z0<=z<=z1:
            p=Vector(outer_point(j,a,extra))
            q=Vector(outer_point(j+1,a,extra))
            return tuple(p.lerp(q,(z-z0)/(z1-z0)))
    raise ValueError("Decoration outside robe height")

# Sleeve drape with wide cuff openings and tapered arms.
for sgn in (-1,1):
    p=[((sgn*.275,.018,1.765),.138,.14),((sgn*.39,.011,1.71),.19,.19),
       ((sgn*.51,-.005,1.54),.185,.194),((sgn*.60,-.045,1.40),.195,.215),
       ((sgn*.69,-.09,1.29),.197,.217),((sgn*.71,-.11,1.27),.19,.207)]
    sweep("Wide draped sleeve "+str(sgn),p,"robe","Garments",40)
    sweep("Cuff facing "+str(sgn),[p[-3],((sgn*.704,-.102,1.276),.208,.227),((sgn*.732,-.125,1.244),.194,.208)],"robe_dark","Garments",40)
    sweep("Cuff gold border "+str(sgn),[((sgn*.705,-.103,1.274),.210,.229),((sgn*.725,-.12,1.252),.201,.220)],"thread","Accessories",40)
    ellipsoid("Hand "+str(sgn),(sgn*.765,-.145,1.205),(.105,.082,.126),"skin","Anatomy")
    ellipsoid("Thumb "+str(sgn),(sgn*.72,-.21,1.228),(.045,.046,.074),"skin","Anatomy",28,18)
# R2: tailor both crossed lapels directly onto the torso's front surface.
# Project every vertex onto the local elliptical cross-section; the old
# ribbons used hand-entered Y values and disappeared inside the chest.
def torso_front(x,z):
    for a,b in zip(torso,torso[1:]):
        if a[0]<=z<=b[0]:
            u=(z-a[0])/(b[0]-a[0])
            cy=a[2]*(1-u)+b[2]*u
            rx=a[3]*(1-u)+b[3]*u
            ry=a[4]*(1-u)+b[4]*u
            return cy-ry*sqrt(max(.015,1-(x/rx)**2))
    raise ValueError("Collar outside torso")
def fitted_lapel(name,knots,width,depth,material,piping=False):
    pts=[]
    for a,b in zip(knots,knots[1:]):
        for i in range(10):
            u=i/10
            pts.append(Vector((a[0]*(1-u)+b[0]*u,a[1]*(1-u)+b[1]*u)))
    pts.append(Vector(knots[-1]))
    vv=[]; edge=[]
    for i,p in enumerate(pts):
        tangent=(pts[min(i+1,len(pts)-1)]-pts[max(0,i-1)]).normalized()
        normal=Vector((-tangent.y,tangent.x))
        for j in range(7):
            q=p+normal*width*(j/6-.5)
            x,z=q.x,q.y
            y=torso_front(x,z)-depth
            vv.append((x,y,z))
            if j==6:edge.append((x,y-.005,z))
    ff=[]
    for i in range(len(pts)-1):
        for j in range(6):
            a=i*7+j
            ff.append((a,a+1,a+8,a+7))
    o=mesh(name,vv,ff,material,"Garments",True)
    mod=o.modifiers.new("Tailored lapel thickness","SOLIDIFY")
    mod.thickness=.004
    mod.offset=0
    if piping: line(name+" fine piping",edge,.0045,"thread","Accessories")
# Broad crossed silk lapel, layered above the inner collar at the crossing.
fitted_lapel("Inner right silk collar",[(-.105,1.915),(-.185,1.835),(-.092,1.70),(.075,1.555),(.206,1.415)],.084,.011,"silk")
fitted_lapel("Outer left crossed silk collar",[(.105,1.915),(.185,1.835),(.090,1.70),(-.072,1.555),(-.206,1.415)],.103,.025,"silk",True)
loft("Wide woven waist belt",[(1.205,0,.01,.266,.221),(1.23,0,.01,.278,.234),(1.33,0,.01,.277,.233),(1.36,0,.01,.266,.221)],"robe_dark","Garments")
for z in (1.235,1.327):
    loft("Belt gold cord",[(z,0,.01,.281,.237),(z+.014,0,.01,.281,.237)],"thread","Accessories")
ellipsoid("Belt medallion bezel",(0,-.238,1.282),(.099,.032,.079),"bronze","Accessories")
ellipsoid("Carved jade belt clasp",(0,-.263,1.282),(.075,.024,.056),"jade","Accessories")
ribbon("Falling waist sash",[(.016,-.25,1.21),(.045,-.264,.96),(.03,-.285,.68),(.09,-.327,.40)],[.135,.12,.105,.07],"robe_dark","Accessories")
line("Sash gold seam",[(.075,-.253,1.2),(.10,-.268,.96),(.079,-.289,.68),(.122,-.331,.40)],.009,"thread","Accessories")
line("Jade pendant cord",[(-.13,-.239,1.22),(-.19,-.253,1.10),(-.18,-.266,.97)],.012,"thread","Accessories")
ellipsoid("Pendant stone",(-.18,-.282,.91),(.056,.025,.08),"jade","Accessories")
for i in range(5):
    x=-.18+(i-2)*.016
    line("Pendant tassel",[(x,-.28,.85),(x+.01,-.29,.77),(x-.003,-.30,.71)],.007,"thread","Accessories")
# Embroidery follows the actual new shell, not guessed independent radii.
# Broad jade robe remains the dominant field; gold is restrained.
for side in (-1,1):
    for z in (.41,.59):
        pts=[]
        for i in range(37):
            u=i/36
            a=-pi/2+side*(.79+.39*u)
            zz=z+.027*sin(2*pi*u)
            pts.append(outer_surface(zz,a,.008))
        line("Cloud embroidery",pts,.0048,"thread","Accessories")
# Small rear motif echoes the curved clouds without a large flat decal.
for k in range(3):
    pts=[]
    for i in range(41):
        u=i/40
        a=pi/2+(k-1)*.30+.25*(u-.5)
        z=.48+.026*cos(2*pi*u)
        pts.append(outer_surface(z,a,.009))
    line("Rear cloud stitch",pts,.0045,"thread","Accessories")

# Face: custom sectioned chibi head with rounded cheeks and small jaw.
HEAD=[(2.045,0,-.025,.105,.12),(2.09,0,-.022,.178,.17),(2.15,0,-.012,.252,.223),
      (2.23,0,0,.319,.27),(2.32,0,.006,.369,.31),(2.42,0,.01,.399,.335),
      (2.53,0,.014,.411,.347),(2.64,0,.015,.397,.343),(2.75,0,.016,.354,.31),
      (2.85,0,.018,.275,.246),(2.93,0,.019,.165,.151),(2.975,0,.02,.045,.042)]
loft("Sculpted face and cranium",HEAD,"skin","Anatomy",96)
def face_y(x,z):
    for a,b in zip(HEAD,HEAD[1:]):
        if a[0]<=z<=b[0]:
            t=(z-a[0])/(b[0]-a[0])
            cy=a[2]*(1-t)+b[2]*t; rx=a[3]*(1-t)+b[3]*t; ry=a[4]*(1-t)+b[4]*t
            return cy-ry*sqrt(max(.015,1-(x/rx)**2))
    return -.16
def facept(x,z,d=.012): return (x,face_y(x,z)-d,z)
def patch(name,cx,cz,rx,rz,material,depth,almond=False):
    n=48
    vs=[facept(cx,cz,depth+.003)]
    for j in range(1,5):
        t=j/4
        for i in range(n):
            a=2*pi*i/n; xx=cx+rx*t*cos(a)
            zz=cz+rz*t*sin(a)*(abs(sin(a))**.55 if almond else 1)
            if almond: zz+=.013*(xx-cx)/rx*(1 if cx>0 else -1)
            vs.append(facept(xx,zz,depth))
    f=[(0,1+i,1+(i+1)%n) for i in range(n)]
    for j in range(3):
        a=1+j*n;b=a+n
        f += [(a+i,b+i,b+(i+1)%n,a+(i+1)%n) for i in range(n)]
    return mesh(name,vs,f,material,"Face")
for sgn in (-1,1):
    cx=sgn*.155; cz=2.485
    patch("Almond sclera "+str(sgn),cx,cz,.112,.062,"eye_white",.009,True)
    patch("Warm iris "+str(sgn),cx-sgn*.005,cz-.003,.048,.051,"iris",.016)
    patch("Pupil "+str(sgn),cx-sgn*.005,cz-.002,.024,.033,"pupil",.023)
    patch("Eye reflection "+str(sgn),cx-.019,cz+.020,.014,.017,"glint",.029)
    eyelid=[]
    for i in range(25):
        t=-1+2*i/24; xx=cx+.112*t; zz=cz+.062*(max(0,1-t*t)**.775)+.013*t*sgn
        eyelid.append(facept(xx,zz,.017))
    line("Upper eyelash "+str(sgn),eyelid,.0105,"brow","Face")
    brow=[]
    for i in range(17):
        t=-1+2*i/16;xx=cx+.106*t;zz=2.61+.022*(1-t*t)+.022*t*sgn
        brow.append((facept(xx,zz,.013),.004+.013*(1-t*t),.006+.004*(1-t*t)))
    sweep("Sculpted eyebrow "+str(sgn),brow,"brow","Face",14)
    ellipsoid("Ear "+str(sgn),(sgn*.397,.009,2.407),(.084,.074,.125),"skin","Anatomy")
    ellipsoid("Inner ear "+str(sgn),(sgn*.433,-.042,2.409),(.038,.027,.071),"skin_warm","Face")
ellipsoid("Small stylized nose",(0,face_y(0,2.365)-.011,2.365),(.047,.041,.061),"skin","Face")
line("Gentle mouth",[facept(-.060+ .12*i/16,2.254+.014*((-1+2*i/16)**2),.009) for i in range(17)],.007,"lip","Face")

# Hair cap is fitted to cranium, with a sculpted asymmetric hairline.
vs=[(0,.026,3.025)]; faces=[]; n=96; k=26
for j in range(1,k+1):
    t=j/k
    for i in range(n):
        a=2*pi*i/n; front=max(0,-sin(a)); back=max(0,sin(a))
        end=1.85-.57*front+ .69*back+.075*cos(3*a)
        th=t*end
        vs.append((.441*sin(th)*cos(a),.025+.377*sin(th)*sin(a),2.535+.49*cos(th)))
faces += [(0,1+i,1+(i+1)%n) for i in range(n)]
for j in range(k-1):
    a=1+j*n;b=a+n
    faces += [(a+i,b+i,b+(i+1)%n,a+(i+1)%n) for i in range(n)]
cap=mesh("Fitted swept hair cap",vs,faces,"hair","Hair")
# Sculpted locks with controlled silhouettes; all sections are modeled, not painted.
locks=[
    [((.17,-.10,2.99),.105,.075),((.07,-.25,2.92),.145,.076),((-.11,-.336,2.82),.125,.069),((-.27,-.308,2.72),.085,.045),((-.35,-.253,2.60),.012,.012)],
    [((.21,-.095,2.985),.09,.064),((.30,-.225,2.89),.118,.059),((.36,-.233,2.76),.085,.047),((.39,-.158,2.60),.012,.012)],
    [((-.05,-.11,3.00),.080,.060),((-.22,-.248,2.925),.095,.058),((-.34,-.25,2.82),.055,.033),((-.397,-.151,2.68),.009,.009)],
    [((-.32,-.08,2.82),.075,.06),((-.395,-.052,2.61),.062,.049),((-.408,-.04,2.40),.048,.037),((-.35,-.125,2.24),.009,.009)],
    [((.33,-.055,2.81),.073,.06),((.413,-.035,2.62),.061,.045),((.421,-.015,2.40),.043,.035),((.37,-.11,2.29),.009,.009)],
]
for i,sections in enumerate(locks):
    # Flatten sculpted locks into flowing ribbons close to the scalp.
    # One subdivision smooths the angular joints without expanding silhouette.
    slim=[]
    for p,rx,ry in sections:
        x,y,z=p
        slim.append(((x,y+.010 if i<3 else y,z),rx*.84,ry*.65))
    lock=sweep("Sculpted flattened swept lock %02d"%i,slim,"hair_high" if i==2 else "hair","Hair",24)
    sub=lock.modifiers.new("Smooth swept hair silhouette","SUBSURF")
    sub.levels=1
    sub.render_levels=1
# Raised strands on back follow cap curvature, with restrained tonal contrast.
for i in range(10):
    a=.16+ (pi-.32)*i/9
    pts=[]
    for j in range(20):
        th=.24+2.18*j/19
        aa=a+.12*sin(th)
        pts.append((.447*sin(th)*cos(aa),.025+.383*sin(th)*sin(aa),2.535+.495*cos(th)))
    line("Combed back strand %02d"%i,pts,.0045,"hair_high","Hair")
ellipsoid("Topknot",(0,.055,3.092),(.185,.158,.177),"hair","Hair")
loft("Topknot bronze crown",[(3.015,0,.055,.155,.139),(3.045,0,.055,.17,.147),(3.076,0,.055,.168,.145)],"bronze","Accessories")
line("Jade hairpin",[(-.235,.062,3.072),(.24,.062,3.115)],.021,"gold","Accessories")
ellipsoid("Hairpin jade finial",(.241,.062,3.115),(.038,.034,.038),"jade","Accessories")
for i in range(7):
    a=2*pi*i/7
    pts=[(.182*cos(a)*sin(t),.055+.158*sin(a)*sin(t),3.092+.179*cos(t)) for t in [.24+j*1.44/15 for j in range(16)]]
    line("Topknot comb line",pts,.0045,"hair_high","Hair")
sweep("Long tied back hair",[
    ((0,.30,2.70),.15,.10),((.012,.37,2.48),.16,.105),((.055,.40,2.24),.155,.087),
    ((.08,.395,2.00),.12,.072),((.02,.37,1.82),.08,.045),((-.07,.34,1.73),.009,.009)],"hair","Hair",36)
for i in range(3):
    x=(i-1)*.07
    line("Ponytail strand",[(x,.405,2.52),(x+.05,.49,2.27),(x+.05,.47,2.02),(x-.02,.40,1.84)],.0048,"hair_high","Hair")
# Sword: faceted blade, guard and hilt. Downward ready stance, not a floating prop.
grip=Vector((.765,-.15,1.205))
axis=Vector((.48,-.10,-.87)).normalized()
def at(t):return tuple(grip+axis*t)
sweep("Wrapped sword grip",[(at(-.18),.037,.032),(at(.145),.037,.032)],"leather","Weapon",24)
ellipsoid("Sword pommel",at(-.195),(.055,.041,.052),"bronze","Weapon")
for i in range(7):
    t=-.15+i*.042
    sweep("Hilt gold binding",[(at(t),.039,.034),(at(t+.011),.039,.034)],"thread","Weapon",18)
u=axis.cross(Vector((0,-1,0))).normalized()
v=axis.cross(u).normalized()
g=Vector(at(.15))
sweep("Flared sword guard",[(tuple(g-u*.15),.031,.03),(tuple(g-u*.07),.049,.034),(tuple(g+u*.07),.049,.034),(tuple(g+u*.15),.031,.03)],"bronze","Weapon",20)
ellipsoid("Guard jade inlay",tuple(g+Vector((0,-.035,0))),(.042,.025,.042),"jade","Weapon")
vs=[]
for t,w,d in [(.177,.073,.025),(.26,.087,.023),(.78,.067,.019),(1.12,.028,.011),(1.18,.001,.001)]:
    p=Vector(at(t))
    vs.extend(tuple(p+q) for q in (u*w,v*d,-u*w,-v*d))
f=[(3,2,1,0)]
for i in range(4):
    for j in range(4): f.append((4*i+j,4*i+(j+1)%4,4*(i+1)+(j+1)%4,4*(i+1)+j))
f.append((16,17,18,19))
blade=mesh("Forged diamond-section blade",vs,f,"steel","Weapon",False)
blade.data.materials.append(M["steel_ridge"])
for p in blade.data.polygons:
    if p.index%2==0:p.material_index=1

# All objects share one origin and scale. Preserve modular mesh collections.
root=bpy.data.objects.new("Cultivator_ROOT_ground_pivot",None)
S.collection.objects.link(root)
objects=[o for o in S.objects if o.type=="MESH"]
assert len(objects)>60
for o in objects:
    world=o.matrix_world.copy()
    o.parent=root
    o.matrix_world=world
SCALE=.55
base=Matrix.Diagonal((SCALE,SCALE,SCALE,1))
root.matrix_world=base
root["front_axis"]="-Y";root["source"]="100% original scripted geometry";root["rig_status"]="static prototype; no animation acceptance"
bpy.context.view_layer.update()

# MAP01 camera exactly matches verified architecture: 50x26 tile, 2x raw PPU.
RAW=192; N=576; PPU=50*sqrt(2); EL=math.asin(26/50)
center=Vector((0,0,.79))
d=bpy.data.cameras.new("MAP01 character camera")
d.type="ORTHO";d.ortho_scale=RAW/PPU;d.clip_end=100
cam=bpy.data.objects.new("MAP01 character camera",d);S.collection.objects.link(cam)
direction=Vector((cos(EL)/sqrt(2),-cos(EL)/sqrt(2),sin(EL)))
cam.location=center+20*direction
cam.rotation_euler=(center-cam.location).to_track_quat("-Z","Y").to_euler();S.camera=cam
S.render.engine="CYCLES";S.cycles.device="CPU";S.cycles.samples=32
S.cycles.use_adaptive_sampling=True;S.cycles.adaptive_threshold=.04
S.cycles.use_denoising=False;S.cycles.max_bounces=5
S.render.resolution_x=N;S.render.resolution_y=N;S.render.resolution_percentage=100
S.render.film_transparent=True;S.render.image_settings.file_format="PNG";S.render.image_settings.color_mode="RGBA"
S.world=bpy.data.worlds.new("Soft cool sky");S.world.use_nodes=True
S.world.node_tree.nodes.get("Background").inputs["Color"].default_value=(.83,.90,1,1)
S.world.node_tree.nodes.get("Background").inputs["Strength"].default_value=.65
S.view_settings.view_transform="AgX"
try:S.view_settings.look="AgX - Medium High Contrast"
except Exception:pass
for name,position,power,size,color in [
    ("Warm key",(-3,-5,6),650,4,(1,.89,.78)),
    ("Soft fill",(4,-2,3),350,4,(.78,.90,1)),
    ("Cool rim",(-2,4,5),520,3,(.79,.90,1))]:
    light=bpy.data.lights.new(name,"AREA");light.energy=power;light.shape="DISK";light.size=size;light.color=color
    ob=bpy.data.objects.new(name,light);S.collection.objects.link(ob);ob.location=center+Vector(position)
    ob.rotation_euler=(center-ob.location).to_track_quat("-Z","Y").to_euler()
bpy.context.view_layer.update()
def screen(p):
    v=world_to_camera_view(S,cam,Vector(p))
    return [float(v.x*N),float((1-v.y)*N)]
origin=screen((0,0,0));a=screen((1,0,0));b=screen((0,-1,0))
delta=[[(a[i]-origin[i])/6 for i in range(2)],[(b[i]-origin[i])/6 for i in range(2)]]
assert all(abs(delta[j][i]-((25,13),(-25,13))[j][i])<.02 for j in range(2) for i in range(2)),delta
# Validate original meshes before render. No modifiers applied to editable source.
for o in objects:
    o.data.validate(verbose=False)
    assert all(math.isfinite(q) for vert in o.data.vertices for q in vert.co),o.name
assert all(o.parent==root for o in objects)
S["map01_projection_game_px"]=str(delta)
S["map01_anchor_game_px"]=str([q/6 for q in origin])
bpy.ops.wm.save_as_mainfile(filepath=str((OUT/"jade_cultivator.blend").resolve()),compress=False)
records=[]
for r in range(4):
    root.matrix_world=Matrix.Rotation(-r*pi/2,4,"Z")@base
    bpy.context.view_layer.update()
    pts=[o.matrix_world@Vector(v) for o in objects for v in o.bound_box]
    lo=[min(p[i] for p in pts) for i in range(3)];hi=[max(p[i] for p in pts) for i in range(3)]
    filename="jade_cultivator_r%d_review.png"%r
    S.render.filepath=str((OUT/filename).resolve())
    bpy.ops.render.render(write_still=True)
    records.append({"rotation":r,"yaw_degrees":-90*r,"review":filename,"anchor_review_px":origin,"anchor_2x_px":[q/3 for q in origin],"anchor_game_px":[q/6 for q in origin],"bounds_min":lo,"bounds_max":hi})
    print("CHARACTER_DIRECTION_BAKED",r,flush=True)
manifest={"revision":"R2","visual_review_basis":"R1 CI 47515910140 artifact 15931081452: intersecting robe, clipped collar, bulky hair","asset":"jade_cultivator","source":"original Blender Python meshes only","blender":bpy.app.version_string,"status":"STATIC_PROTOTYPE_ART_REVIEW_REQUIRED","mesh_objects":len(objects),"mesh_vertices":sum(len(o.data.vertices) for o in objects),"height_scale":SCALE,"map_tile_px":[50,26],"camera_elevation_deg":math.degrees(EL),"projection_game_px":delta,"review_px":N,"raw_2x_px":RAW,"game_px":RAW//2,"rig":False,"directions":records}
(OUT/"raw.json").write_text(json.dumps(manifest,indent=2))
print("ORIGINAL_CHARACTER_BAKED",json.dumps(manifest),flush=True)
