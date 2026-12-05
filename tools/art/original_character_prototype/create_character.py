"""AT10: original Guofeng male cultivator, all geometry authored in Blender Python.
VISUAL PRODUCTION RECORD (persistent, independent of chat):
R1: original mesh and four-direction render, technical PASS, visual 5.6/10.
R2: review actual artifact 15931346313 versus R1 15931081452; visual 6.8/10.
    Preserve continuous robe clearance and surface-fitted lapels.
R3: use integrated parametric hair relief rather than thick independent tubes,
    a short underlap and continuous dominant cross collar, surface-aligned
    edge strips, restrained cloud ornament, an asymmetric static stance,
    and a single rigid transform per sword arm (preserves grip).
    Keep all original editable mesh collections and exact MAP01 ground pivot.
    Review actual render at 576px and native 96px/2x before further work.
    Do not claim an art PASS from CI alone; target 8.5/10 remains manual.
R4: reference-informed silhouette study; retain the original face and design.
    See docs/art/AT10_REFERENCE_DRIVEN_CHARACTER.md for source and calibration.
    Render orthographic front, side and rear for future measured concept fitting.
    Do not claim an exact match without a registered, consistent concept sheet.
R5: fit the original editable model to independent Concept A, using the measured
    R4 projection row intervals in reference_baseline.json. Visual approval is pending.
R6: measure R5 alpha masks and correct semantic geometry by height/profile;
    preserve fixed Concept A, MAP01 projection and shared garment layering.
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
    ("skin",(.72,.44,.32),.47,0,0),("skin_warm",(.58,.28,.20),.51,0,0),
    ("hair",(.018,.021,.028),.48,0,0),("hair_high",(.030,.034,.044),.48,0,0),
    ("hair_dark",(.014,.013,.021),.44,0,0),("brow",(.033,.021,.023),.55,0,0),
    ("eye_white",(.89,.79,.67),.35,0,0),("iris",(.10,.061,.045),.29,0,0),
    ("pupil",(.009,.007,.01),.28,0,0),("glint",(.95,.95,.89),.30,0,0),
    ("lip",(.35,.105,.084),.58,0,0),
    ("robe",(.018,.104,.078),.68,0,.10),("robe_light",(.040,.193,.138),.63,0,.08),
    ("robe_dark",(.012,.050,.043),.65,0,.09),("silk",(.73,.72,.58),.57,0,.06),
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

# R3: smooth tapered fabric with distinct upper/lower sleeves.
# The rest pose is sculpted asymmetrically later, keeping prop and hand together.
for sgn in (-1,1):
    p=[((sgn*.247,.013,1.773),.114,.125),
       ((sgn*.318,.012,1.737),.150,.158),
       ((sgn*.390,.011,1.685),.153,.174),
       ((sgn*.448,.004,1.611),.143,.173),
       ((sgn*.508,-.008,1.536),.139,.179),
       ((sgn*.573,-.037,1.445),.148,.192),
       ((sgn*.634,-.069,1.363),.167,.204),
       ((sgn*.686,-.086,1.300),.180,.210),
       ((sgn*.711,-.108,1.267),.179,.204)]
    sleeve=sweep("Tailored flowing sleeve "+str(sgn),p,"robe","Garments",48)
    sub=sleeve.modifiers.new("Soft fabric transitions","SUBSURF")
    sub.levels=1;sub.render_levels=1
    sweep("Cuff facing "+str(sgn),[((sgn*.660,-.081,1.336),.174,.210),
         ((sgn*.696,-.099,1.287),.185,.218),
         ((sgn*.731,-.125,1.244),.173,.199)],"robe_dark","Garments",48)
    sweep("Cuff gold border "+str(sgn),[((sgn*.703,-.104,1.279),.188,.222),
         ((sgn*.711,-.111,1.267),.186,.218)],"thread","Accessories",48)
    ellipsoid("Hand "+str(sgn),(sgn*.765,-.145,1.205),(.091,.074,.112),"skin","Anatomy")
    ellipsoid("Thumb "+str(sgn),(sgn*.720,-.199,1.231),(.036,.034,.057),"skin","Anatomy",28,18)
    # Small seam marks are cloth geometry, not texture or image overlays.
    line("Sleeve bound seam "+str(sgn),[(sgn*.377,-.153,1.694),
          (sgn*.461,-.170,1.599),(sgn*.531,-.188,1.507),
          (sgn*.596,-.225,1.426),(sgn*.66,-.261,1.336)],
          .005,"robe_light","Accessories")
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
# R3: true crossed-front hanfu structure rather than an X-shaped decoration.
# Short inner lapel ends beneath the dominant right-over-left wrap.
inner_knots=[(-.112,1.911),(-.163,1.850),(-.110,1.773),(-.012,1.687),(.058,1.643)]
outer_knots=[(.112,1.908),(.173,1.846),(.110,1.765),(.018,1.677),(-.082,1.555),(-.165,1.423),(-.196,1.349)]
fitted_lapel("Dark backing inner collar",inner_knots,.125,.012,"robe_dark")
fitted_lapel("Inner ivory collar",inner_knots,.076,.024,"silk")
fitted_lapel("Dark backing wrap collar",outer_knots,.143,.031,"robe_dark")
fitted_lapel("Dominant ivory wrap collar",outer_knots,.092,.044,"silk",True)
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
# R3: build the darker woven edge from the same robe shell vertices.
# This avoids R1's guessed, intersecting layers.
def trim_strip(name,rows,cols,extra):
    vv=[]
    for j in rows:
        for i in cols:
            x,y,z=vs[j*(n+1)+i] # exact outer shell sample
            cx,cy=skirt[j][1:3]
            a=math.atan2(y-cy,x-cx)
            vv.append((x+extra*cos(a),y+extra*sin(a),z))
    width=len(cols);ff=[]
    for j in range(len(rows)-1):
        for i in range(width-1):
            k=j*width+i
            ff.append((k,k+1,k+width+1,k+width))
    o=mesh(name,vv,ff,"robe_dark","Garments")
    return o
trim_strip("Woven continuous hem facing",range(2),range(n+1),.008)
trim_strip("Woven front opening facing right",range(len(skirt)),range(4),.009)
trim_strip("Woven front opening facing left",range(len(skirt)),range(n-3,n+1),.009)
# Geometric cloud-scroll motifs; restrained gold on the deep jade field.
def cloud(name,ca,cz,wa,h):
    pts=[]
    for i in range(72):
        u=i/71
        a=ca+wa*(-.52+u)
        z=cz+h*(.45*sin(2*pi*u)+.18*sin(4*pi*u))
        pts.append(outer_surface(z,a,.014))
    line(name,pts,.0052,"thread","Accessories")
    for sign in (-1,1):
        pts=[]
        for i in range(40):
            u=i/39; angle=sign*1.8*pi*u
            rad=(1-u)*.15
            a=ca+sign*.28*wa+wa*rad*cos(angle)
            z=cz+h*(.38*sin(2*pi*(.5+sign*.28))+.68*rad*sin(angle))
            pts.append(outer_surface(z,a,.016))
        line(name+" scroll",pts,.0048,"thread","Accessories")
for side in (-1,1):
    cloud("Front auspicious cloud",-pi/2+side*1.06,.385,.39,.077)
for k in (-1,0,1):
    cloud("Rear auspicious cloud",pi/2+k*.51,.385,.40,.077)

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
    patch("Almond sclera "+str(sgn),cx,cz,.112,.063,"eye_white",.009,True)
    patch("Warm iris "+str(sgn),cx-sgn*.005,cz-.003,.047,.049,"iris",.016)
    patch("Pupil "+str(sgn),cx-sgn*.005,cz-.002,.024,.033,"pupil",.023)
    patch("Eye reflection "+str(sgn),cx-.019,cz+.020,.014,.017,"glint",.029)
    eyelid=[]
    for i in range(25):
        t=-1+2*i/24; xx=cx+.112*t; zz=cz+.063*(max(0,1-t*t)**.775)+.013*t*sgn
        eyelid.append(facept(xx,zz,.017))
    line("Upper eyelash "+str(sgn),eyelid,.0105,"brow","Face")
    brow=[]
    for i in range(17):
        t=-1+2*i/16;xx=cx+.106*t;zz=2.598+.015*(1-t*t)+.014*t*sgn
        brow.append((facept(xx,zz,.013),.004+.013*(1-t*t),.006+.004*(1-t*t)))
    sweep("Sculpted eyebrow "+str(sgn),brow,"brow","Face",14)
    ellipsoid("Ear "+str(sgn),(sgn*.397,.009,2.407),(.084,.074,.125),"skin","Anatomy")
    ellipsoid("Inner ear "+str(sgn),(sgn*.433,-.042,2.409),(.038,.027,.071),"skin_warm","Face")
ellipsoid("Small stylized nose",(0,face_y(0,2.365)-.011,2.365),(.039,.036,.050),"skin","Face")
line("Gentle mouth",[facept(-.060+ .12*i/16,2.254+.009*((-1+2*i/16)**2),.009) for i in range(17)],.007,"lip","Face")

# R3: single sculpted hair cap with asymmetrical hairline and integrated
# combed strand relief. Avoid separate bulbous front locks / toy pompadour.
def hair_point(t,a,extra=0):
    front=max(0,-sin(a));back=max(0,sin(a))
    end=1.82-.51*front+.73*back
    end+=front*(.19*cos(a)+.050*sin(3*a+.8))
    th=t*end
    aa=a+.37*sin(pi*t)*(.35+.65*front)
    relief=.0055*cos(10*a+2.8*t)*sin(pi*t)**.7
    return ((.441+relief+extra)*sin(th)*cos(aa),
            .025+(.377+relief+extra)*sin(th)*sin(aa),
            2.535+(.490+.5*relief+extra)*cos(th))
hv=[(0,.025,3.025)];hf=[];hn=160;hk=44
for j in range(1,hk+1):
    for i in range(hn):
        hv.append(hair_point(j/hk,2*pi*i/hn))
hf += [(0,1+i,1+(i+1)%hn) for i in range(hn)]
for j in range(hk-1):
    a=1+j*hn;b=a+hn
    hf += [(a+i,b+i,b+(i+1)%hn,a+(i+1)%hn) for i in range(hn)]
cap=mesh("Sculpted continuous combed hair cap",hv,hf,"hair","Hair")
# R4: three broad, softly separated sweep masses instead of many
# narrow comb ribs. Each starts and terminates on the sculpted cap.
for lock in range(3):
    v=[];f=[];count=48;width=16
    for j in range(count+1):
        u=j/count
        th=.18+.82*u
        center=-.82-lock*.38-.44*sin(pi*u*.86)
        half=.022+.215*sin(pi*u)**.75
        for i in range(width+1):
            w=-1+2*i/width
            lift=.003+.036*sin(pi*u)**.75*max(0,1-w*w)**1.4
            v.append(hair_point(th,center+half*w,lift))
    for j in range(count):
        for i in range(width):
            k=j*(width+1)+i
            f.append((k,k+1,k+width+2,k+width+1))
    o=mesh("Broad sculpted swept fringe %d"%lock,v,f,"hair","Hair")
    mod=o.modifiers.new("Fine sculpted lock edge","SOLIDIFY")
    mod.thickness=.003
for side in (-1,1):
    sweep("Tapered temple lock "+str(side),[
        ((side*.353,-.075,2.78),.048,.043),
        ((side*.409,-.045,2.60),.047,.036),
        ((side*.420,-.060,2.43),.032,.029),
        ((side*.377,-.13,2.25),.006,.008)],"hair","Hair",28)
# A compact wrapped topknot, with inset crown and restrained jade hairpin.
ellipsoid("Topknot",(0,.055,3.082),(.166,.147,.157),"hair","Hair")
loft("Topknot bronze crown",[(3.006,0,.055,.143,.126),
     (3.027,0,.055,.159,.137),(3.068,0,.055,.155,.132)],"bronze","Accessories")
for a in (-.60,0,.60):
    x=.151*sin(a);y=.055-.132*cos(a)
    ellipsoid("Crown jade inlay",(x,y,3.047),(.018,.010,.015),"jade","Accessories",20,14)
line("Jade hairpin",[(-.208,.062,3.06),(.222,.062,3.106)],.015,"gold","Accessories")
ellipsoid("Hairpin jade finial",(.228,.062,3.106),(.029,.027,.029),"jade","Accessories")
for i in range(7):
    a=2*pi*i/7
    pts=[(.167*cos(a)*sin(t),.055+.148*sin(a)*sin(t),3.082+.158*cos(t)) for t in [.24+j*1.44/15 for j in range(16)]]
    line("Topknot comb line",pts,.0035,"hair_high","Hair")
# R4 reference-informed half-up flowing hair. The back curtain consists of
# broad, flattened sculptural masses, not a cylinder-like short ponytail.
# Front = -Y. Keep all locks well behind the torso and avoid visible facial overlap.
for side in (-1,1):
    pts=[((side*.099,.292,2.76),.125,.067),
         ((side*.150,.355,2.58),.165,.083),
         ((side*.172,.415,2.37),.171,.071),
         ((side*.185+.020,.456,2.15),.153,.064),
         ((side*.196+.040,.481,1.92),.125,.049),
         ((side*.205+.063,.500,1.68),.088,.038),
         ((side*.224+.050,.489,1.48+(.09 if side>0 else 0)),.040,.020),
         ((side*.244+.027,.463,1.38+(.08 if side>0 else 0)),.004,.005)]
    tail=sweep("Wide flowing back hair "+str(side),pts,"hair","Hair",40)
    sub=tail.modifiers.new("Soft sculpted hair masses","SUBSURF")
    sub.levels=2;sub.render_levels=2
# A broad central lock joins the two sides into a visually coherent silhouette.
central=sweep("Central swept hair curtain",[
    ((0,.324,2.73),.135,.068),((.010,.427,2.54),.176,.079),
    ((.033,.481,2.30),.170,.063),((.078,.526,2.04),.141,.050),
    ((.116,.549,1.80),.099,.037),((.100,.548,1.55),.058,.023),
    ((.035,.515,1.34),.006,.006)],"hair","Hair",40)
sub=central.modifiers.new("Sculpted central flow","SUBSURF")
sub.levels=2;sub.render_levels=2
# Sword: faceted blade, guard and hilt. Downward ready stance, not a floating prop.
grip=Vector((.765,-.15,1.205))
axis=Vector((.760,-.031,-.649)).normalized()
def at(t):return tuple(grip+axis*t)
sweep("Wrapped sword grip",[(at(-.18),.037,.032),(at(.145),.037,.032)],"leather","Weapon",24)
ellipsoid("Sword pommel",at(-.195),(.055,.041,.052),"bronze","Weapon")
for i in range(7):
    t=-.15+i*.042
    sweep("Hilt gold binding",[(at(t),.039,.034),(at(t+.011),.039,.034)],"thread","Weapon",18)
u=axis.cross(Vector((0,-1,0))).normalized()
v=axis.cross(u).normalized()
g=Vector(at(.15))
sweep("Curved cloud sword guard",[(tuple(g-u*.155-axis*.028),.024,.023),
     (tuple(g-u*.10-axis*.005),.035,.029),(tuple(g-u*.045+axis*.015),.044,.031),
     (tuple(g+u*.045+axis*.015),.044,.031),(tuple(g+u*.10-axis*.005),.035,.029),
     (tuple(g+u*.155-axis*.028),.024,.023)],"bronze","Weapon",24)
for side in (-1,1):
    p=g+u*(side*.10)-axis*.007
    ellipsoid("Guard gold finial",tuple(p),(.027,.025,.027),"gold","Weapon",24,14)
ellipsoid("Guard jade inlay",tuple(g+Vector((0,-.035,0))),(.042,.025,.042),"jade","Weapon")
vs=[]
for t,w,d in [(.177,.083,.022),(.25,.101,.024),(.53,.095,.021),(.80,.077,.018),(1.08,.033,.010),(1.14,.001,.001)]:
    p=Vector(at(t))
    vs.extend(tuple(p+q) for q in (u*w,v*d,-u*w,-v*d))
f=[(3,2,1,0)]
for i in range(5):
    for j in range(4): f.append((4*i+j,4*i+(j+1)%4,4*(i+1)+(j+1)%4,4*(i+1)+j))
f.append((20,21,22,23))
blade=mesh("Forged diamond-section blade",vs,f,"steel","Weapon",False)
blade.data.materials.append(M["steel_ridge"])
for p in blade.data.polygons:
    if p.index%2==0:p.material_index=1
# Small original engraved ridge on either side of the ricasso.
for side in (-1,1):
    pts=[tuple(Vector(at(t))+v*(side*.024)) for t in (.28,.36,.44,.52)]
    line("Sword ridge inlay",pts,.003,"steel_ridge","Weapon")
# R3 rest pose: modest asymmetry, preserve the grip by transforming sword
# with the complete right arm. This is still static mesh art, not rigging.
arm_names=("Tailored flowing sleeve ","Cuff facing ","Cuff gold border ",
           "Hand ","Thumb ","Sleeve bound seam ")
for side,tilt,yaw in [(-1,-13,24),(1,10,-20)]:
    pivot=Vector((side*.252,.013,1.77))
    transform=(Matrix.Translation(pivot)@Matrix.Rotation(math.radians(yaw),4,"Z")
        @Matrix.Rotation(math.radians(tilt),4,"Y")@Matrix.Translation(-pivot))
    # R6: measured R5 distal sleeve/hand offset (left -8 px, right +5 px).
    # Translate all weapon vertices rigidly with the hand; only the arm
    # cloth transitions smoothly to the original shoulder.
    distal_shift=Vector((side*(.071 if side==-1 else .048),-.024,0))
    for o in list(S.objects):
        if o.type!="MESH":continue
        is_weapon=side==1 and o in C["Weapon"].objects[:]
        if any(o.name==prefix+str(side) for prefix in arm_names) or is_weapon:
            for vertex in o.data.vertices:
                z=vertex.co.z
                w=1 if is_weapon or o.name.startswith(("Hand ","Thumb ")) else max(0,min(1,(1.77-z)/.43))
                w=w*w*(3-2*w)
                vertex.co=transform@vertex.co+distal_shift*w
            o.data.update()

# R4: sculpt the entire robe as a continuous, asymmetrically draped volume.
# Apply one deformation field to both shells, trim and attached ornaments.
# It preserves layer ordering and waist fit instead of moving surfaces separately.
robe_exact={"Long pleated inner robe","Continuous folded outer hanfu robe",
            "Right embroidered opening","Left embroidered opening",
            "Continuous bound hem","Continuous gold hem",
            "Falling waist sash","Sash gold seam","Jade pendant cord",
            "Pendant stone"}
robe_prefix=("Woven continuous hem facing","Woven front opening facing",
             "Front auspicious cloud","Rear auspicious cloud","Pendant tassel")
def sculpt_robe_point(p):
    x,y,z=p
    w=max(0,min(1,(1.22-z)/.98))
    q=w*w*(3-2*w)
    # A single smooth field preserves the positive R2 shell clearance.
    # Broad floor-level spread and lifted front make the fabric feel less rigid.
    a=math.atan2(y-.025,x)
    front=max(0,-sin(a))
    side=cos(a)
    flutter=.025*sin(3*a+.45)*q
    return Vector((x*(1+.16*q)-.012*q,
                   .025+(y-.025)*(1+.035*q)-.020*q,
                   z+q*(-.066+.025*front+.012*side+.55*flutter)))
for ob in list(S.objects):
    if ob.type!="MESH":continue
    base_name=ob.name.split(".")[0]
    if base_name in robe_exact or base_name.startswith(robe_prefix):
        for vertex in ob.data.vertices:
            vertex.co=sculpt_robe_point(vertex.co)
        ob.data.update()

# R5 concept A measured calibration. R4 crown/skull is too narrow around
# screen row 120 (83 px vs target 110); keep crown small but widen the
# upper cranium and hair smoothly. Rows 208-265 need a broader rear hair
# curtain. R4 hem ends early and shifts right; the shared drape field above
# now lowers and recenters it. The sword arm uses the measured lower and
# inward grip angle above. These are constrained manual mesh corrections,
# not a claim that a 2D outline determines hidden 3D geometry.
def smoothstep(a,b,x):
    u=max(0,min(1,(x-a)/(b-a)))
    return u*u*(3-2*u)
for ob in list(S.objects):
    if ob.type!="MESH":continue
    n0=ob.name.split(".")[0]
    in_hair=ob in C["Hair"].objects[:]
    in_face=ob in C["Face"].objects[:]
    cranial=(n0=="Sculpted face and cranium" or n0.startswith("Ear "))
    if not(in_hair or in_face or cranial):continue
    if n0.startswith("Topknot"):continue
    is_tail=n0.startswith(("Wide flowing back hair","Central swept hair curtain"))
    for vertex in ob.data.vertices:
        x,y,z=vertex.co
        if is_tail:
            w=1-smoothstep(2.25,2.72,z)
            # Wider flowing mass visible from the front; longer, softer tail.
            x*=1+.29*w
            y=.30+(y-.30)*(1-.07*w)
            z-=.105*w
        else:
            w=smoothstep(2.20,2.46,z)*(1-smoothstep(2.90,3.055,z))
            top=math.exp(-((z-2.84)/.20)**2)
            x*=1+.045*w+.14*top
            y*=1+.07*top
        vertex.co=Vector((x,y,z))
    ob.data.update()

# R6: actual R5 row-band residuals, before root scale.
# Front waist/skirt is too wide (row 350: 99px vs 83px); hem needs
# additional ~6px drop. Use one smooth shared field, including the collar,
# belt, ornaments and both cloth layers, to avoid independent intersections.
def profile(z,knots):
    if z<=knots[0][0]: return knots[0][1]
    if z>=knots[-1][0]: return knots[-1][1]
    for (za,a),(zb,b) in zip(knots,knots[1:]):
        if za<=z<=zb:
            q=(z-za)/(zb-za); q=q*q*(3-2*q)
            return a+(b-a)*q
    raise RuntimeError("profile domain")
cloth_exact=robe_exact|{"Cross collar inner tunic","Wide woven waist belt",
    "Belt gold cord","Belt medallion bezel","Carved jade belt clasp"}
cloth_prefix=robe_prefix+("Dark backing inner collar","Inner ivory collar",
    "Dark backing wrap collar","Dominant ivory wrap collar")
for ob in list(S.objects):
    if ob.type!="MESH":continue
    name=ob.name.split(".")[0]
    if name in cloth_exact or name.startswith(cloth_prefix):
        for vertex in ob.data.vertices:
            x,y,z=vertex.co
            sx=profile(z,[(.12,.98),(.25,.94),(.48,.90),(.82,.84),(1.12,.84),(1.36,.87),(1.60,.94),(1.82,1)])
            sy=profile(z,[(.12,1.0),(.25,.98),(.55,.92),(.93,.85),(1.30,.84),(1.65,.94),(1.90,1)])
            drop=.049*(1-smoothstep(.18,.73,z))
            vertex.co=Vector((x*sx,.012+(y-.012)*sy,z-drop))
        ob.data.update()
    elif name.startswith(("Wide flowing back hair","Central swept hair curtain")):
        # Side view: target hair has width 29px at row 240 vs R5 15px.
        # Move the broad volumes forward at the nape and taper at the tips.
        for vertex in ob.data.vertices:
            x,y,z=vertex.co
            q=smoothstep(1.25,1.60,z)*(1-smoothstep(2.35,2.72,z))
            spread=profile(z,[(1.18,1.05),(1.45,1.55),(1.85,1.85),(2.18,1.65),(2.60,1.20),(2.76,1)])
            shift=profile(z,[(1.18,.008),(1.46,-.016),(1.83,-.090),(2.10,-.089),(2.38,-.053),(2.76,0)])
            vertex.co=Vector((x*(1+.13*q),.48+(y-.48)*spread+shift,z))
        ob.data.update()
    elif name.startswith(("Sculpted continuous combed hair cap","Broad sculpted swept fringe","Sculpted face and cranium")):
        # R5 row 100: hair/upper skull is ~38px across, target ~63px.
        # Broaden and slightly lift the upper mass, but anchor the jaw
        # and retain the topknot; no change to the reference image.
        for vertex in ob.data.vertices:
            x,y,z=vertex.co
            q=math.exp(-((z-2.91)/.145)**2)
            vertex.co=Vector((x*(1+.12*q),y*(1+.065*q),z+.052*q))
        ob.data.update()
    elif name.startswith("Soft boot "):
        # More substantial sole in the side view, maintain ground z=0.
        for vertex in ob.data.vertices:
            x,y,z=vertex.co
            side=1 if x>=0 else -1
            cx=side*.17
            vertex.co=Vector((cx+(x-cx)*1.07,-.085+(y+.085)*1.15+.016,z))
        ob.data.update()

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
S.render.engine="CYCLES";S.cycles.device="CPU";S.cycles.samples=64
S.cycles.use_adaptive_sampling=True;S.cycles.adaptive_threshold=.025
S.cycles.use_denoising=False;S.cycles.max_bounces=5
S.render.resolution_x=N;S.render.resolution_y=N;S.render.resolution_percentage=100
S.render.film_transparent=True;S.render.image_settings.file_format="PNG";S.render.image_settings.color_mode="RGBA"
S.world=bpy.data.worlds.new("Soft cool sky");S.world.use_nodes=True
S.world.node_tree.nodes.get("Background").inputs["Color"].default_value=(.83,.90,1,1)
S.world.node_tree.nodes.get("Background").inputs["Strength"].default_value=.46
S.view_settings.view_transform="AgX"
try:S.view_settings.look="AgX - Medium High Contrast"
except Exception:pass
for name,position,power,size,color in [
    ("Warm key",(-3,-5,6),760,3.5,(1,.88,.76)),
    ("Soft fill",(4,-2,3),275,4,(.78,.90,1)),
    ("Cool rim",(-2,4,5),570,3,(.80,.91,1))]:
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
# Reference-view turnarounds: exact orthographic views, not MAP01 game sprites.
# Keep a single root and camera framing; no additional third-party models.
root.matrix_world=base
ref_records=[]
S.cycles.samples=24
for label,axis in [("front",(0,-1,0)),("side",(1,0,0)),("back",(0,1,0))]:
    cam.location=center+20*Vector(axis)
    cam.rotation_euler=(center-cam.location).to_track_quat("-Z","Y").to_euler()
    bpy.context.view_layer.update()
    filename="jade_cultivator_ref_"+label+".png"
    S.render.filepath=str((OUT/filename).resolve())
    bpy.ops.render.render(write_still=True)
    ref_records.append({"view":label,"filename":filename,
        "ground_anchor":screen((0,0,0)),"projection":"orthographic",
        "px_per_world_unit":N/d.ortho_scale})
    print("REFERENCE_ORTHO_BAKED",label,flush=True)
manifest={"revision":"R6","visual_review_basis":"R5 CI 47517521182 artifact 15931084494; exact alpha IoU 0.7978601764/0.8123748053/0.7978113069. Correct sleeve separation, fitted waist, lower hem, broad nape hair and sword profile; locked Concept A","asset":"jade_cultivator","source":"original Blender Python meshes only","blender":bpy.app.version_string,"status":"STATIC_PROTOTYPE_ART_REVIEW_REQUIRED","mesh_objects":len(objects),"mesh_vertices":sum(len(o.data.vertices) for o in objects),"height_scale":SCALE,"map_tile_px":[50,26],"camera_elevation_deg":math.degrees(EL),"projection_game_px":delta,"review_px":N,"raw_2x_px":RAW,"game_px":RAW//2,"rig":False,"directions":records,"reference_views":ref_records,"reference_match_status":"ORIGINAL_CONCEPT_A_FIT; SEE reference_fit_report.json; no external exact-likeness claim"}
(OUT/"raw.json").write_text(json.dumps(manifest,indent=2))
print("ORIGINAL_CHARACTER_BAKED",json.dumps(manifest),flush=True)
