"""XCP01 R2: repair actual inspected blockout, offline authoring only."""
import bpy, math, json, sys, hashlib
from pathlib import Path
from mathutils import Vector, Quaternion
from bpy_extras.object_utils import world_to_camera_view
src,out=map(lambda x:Path(x).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert sha(src)=="deb026dc386710e3c8f914bd7f67ad96ecccacc8c4b371d8942bc89d5159ef4f"
bpy.ops.wm.open_mainfile(filepath=str(src))
sc=bpy.context.scene
body=max((o for o in sc.objects if o.type=="MESH" and o.name.startswith("Derived ")),key=lambda o:len(o.data.vertices))
v=[body.matrix_world@p.co for p in body.data.vertices]
faces=[tuple(p.vertices) for p in body.data.polygons]
normal=[body.matrix_world.to_3x3()@p.normal for p in body.data.vertices]
assert len(v)==12502
# Preserve exact R1 source in the original artifact; remove visible overlapping
# R1 shells from this derivative, not from source or gameplay.
for o in sc.objects:
    if o.type=="MESH" and (o.name[:2].isdigit() or o==body):
        o.hide_render=True;o.hide_set(True)
def material(n,c,rough=.65,metal=0):
    m=bpy.data.materials.new(n);m.use_nodes=True
    b=m.node_tree.nodes["Principled BSDF"];b.inputs["Base Color"].default_value=(*c,1)
    b.inputs["Roughness"].default_value=rough;b.inputs["Metallic"].default_value=metal
    return m
skin=material("R2 warm skin",(.51,.31,.23),.76)
ivory=material("R2 moon silk",(.64,.72,.68),.78)
jade=material("R2 ink jade",(.032,.135,.14),.73)
dark=material("R2 charcoal cloth",(.025,.039,.05),.8)
gold=material("R2 antique brass",(.45,.29,.12),.48,.45)
hair=material("R2 dark hair",(.018,.017,.024),.62)
hairhi=material("R2 cool hair",(.028,.036,.044),.66)
steel=material("R2 blade",(.48,.64,.68),.29,.78)
modules=[]
def mesh(n,vs,fs,m,thick=0):
    d=bpy.data.meshes.new(n);d.from_pydata(vs,[],fs);d.update()
    o=bpy.data.objects.new(n,d);sc.collection.objects.link(o);d.materials.append(m)
    for p in d.polygons:p.use_smooth=True
    if thick:
        mod=o.modifiers.new("Cloth thickness","SOLIDIFY");mod.thickness=thick
    modules.append(o);return o
armmax=max(abs(p.x) for p in v)
# Disjoint face ownership removes R1 skin/cloth z-fighting. Derive each garment
# surface from the anatomical mesh instead of layering multiple intersecting copies.
groups={k:[] for k in ("face","hands","inner","jacket","sleeves","boots")}
for f in faces:
    p=sum((v[i] for i in f),Vector())/len(f)
    if p.z>.855:k="face"
    elif abs(p.x)>armmax*.70 and p.z<.55 and p.z>.24:k="hands"
    elif p.z<.105:k="boots"
    elif p.z>.47 and abs(p.x)>armmax*.40:k="sleeves"
    elif p.z>.48:k="jacket"
    else:k="inner"
    groups[k].append(f)
for k,m in (("face",skin),("hands",skin),("inner",dark),("jacket",ivory),("sleeves",jade),("boots",dark)):
    fs=groups[k];assert fs,k
    ids=sorted(set(i for f in fs for i in f));mp={i:j for j,i in enumerate(ids)}
    # no overlapping offsets at boundaries: watertight adjacent surface patches
    mesh("R2 "+k,[v[i] for i in ids],[tuple(mp[i] for i in f) for f in fs],m)
# Art-directed coat panels: narrower waist and a long split hem, restrained folds.
def panel(n,m,z0,z1,rx0,rx1,ry0,ry1,a0,a1,fold,thick=.003):
    vs=[];fs=[];nr=18;nc=40
    for i in range(nr+1):
        t=i/nr
        for j in range(nc+1):
            a=a0+(a1-a0)*j/nc
            wave=1+fold*math.sin(6*a+t*.8)*t
            vs.append(Vector((math.sin(a)*(rx0+(rx1-rx0)*t)*wave,
                -math.cos(a)*(ry0+(ry1-ry0)*t)*wave,z0+(z1-z0)*t+.006*t*math.cos(3*a))))
    for i in range(nr):
        for j in range(nc):
            k=i*(nc+1)+j;fs.append((k,k+1,k+nc+2,k+nc+1))
    return mesh(n,vs,fs,m,thick)
panel("R2 long ivory robe",ivory,.54,.135,.148,.182,.118,.15,.22,2*math.pi-.22,.055)
panel("R2 left jade coat",jade,.55,.205,.156,.195,.125,.163,.54,math.pi-.09,.07)
panel("R2 right jade coat",jade,.55,.205,.156,.195,.125,.163,math.pi+.09,2*math.pi-.54,.07)
panel("R2 narrow sash",dark,.552,.514,.166,.166,.133,.133,.001,2*math.pi-.001,0)
for z in (.551,.517):
    panel("R2 sash piping %.3f"%z,gold,z,z-.004,.17,.17,.137,.137,.001,2*math.pi-.001,0)
# Broad asymmetric collar bands on actual anterior silhouette (-Y).
def ribbon(n,points,widths,m,depth=.003):
    vs=[];fs=[]
    for i,p in enumerate(points):
        p=Vector(p)
        t=Vector(points[min(i+1,len(points)-1)])-Vector(points[max(i-1,0)])
        sideways=t.cross(Vector((0,1,0))).normalized()
        vs.extend((p-sideways*widths[i],p+sideways*widths[i]))
    for i in range(len(points)-1):fs.append((2*i,2*i+1,2*i+3,2*i+2))
    return mesh(n,vs,fs,m,depth)
# Set lapel depth using actual source surface at sampled heights.
def front(x,z):
    ps=[p.y for p in v if abs(p.x-x)<.035 and abs(p.z-z)<.025]
    return min(ps)-.009 if ps else -.11
for sign in (-1,1):
    pp=[]
    for x,z in [(sign*.045,.842),(sign*.09,.75),(sign*.025,.65),(-sign*.075,.55)]:
        pp.append((x,front(x,z),z))
    ribbon("R2 cross collar "+str(sign),pp,[.016,.024,.018,.012],jade)
# Fit the hair to actual head bounds; asymmetrical part, crown, side and
# back locks independently authored rather than a helmet-like round cap.
hp=[p for p in v if p.z>.89]
hx=(min(p.x for p in hp)+max(p.x for p in hp))/2
hy=(min(p.y for p in hp)+max(p.y for p in hp))/2
rx=(max(p.x for p in hp)-min(p.x for p in hp))/2
ry=(max(p.y for p in hp)-min(p.y for p in hp))/2
def lock(n,centers,radii,m):
    vs=[];fs=[];N=12
    for i,c in enumerate(centers):
        c=Vector(c);t=Vector(centers[min(i+1,len(centers)-1)])-Vector(centers[max(0,i-1)])
        t.normalize();a=t.cross(Vector((0,1,0)))
        if a.length<.001:a=t.cross(Vector((1,0,0)))
        a.normalize();b=t.cross(a).normalized()
        for j in range(N):
            q=2*math.pi*j/N
            vs.append(c+radii[i]*(a*math.cos(q)+b*.36*math.sin(q)))
    for i in range(len(centers)-1):
        for j in range(N):fs.append((i*N+j,i*N+(j+1)%N,(i+1)*N+(j+1)%N,(i+1)*N+j))
    fs.append(tuple(range(N-1,-1,-1)));fs.append(tuple((len(centers)-1)*N+j for j in range(N)))
    return mesh(n,vs,fs,m)
# Sculpted swept crown surfaces follow different arcs; no straight horizontal fringe.
for i in range(13):
    a=2*math.pi*i/13
    xs=math.sin(a);ys=-math.cos(a)
    lock("R2 hair crown %02d"%i,[(hx-.012,hy+.018,1.014),
        (hx+xs*rx*.75,hy+ys*ry*.67,1.002),
        (hx+xs*rx*1.06,hy+ys*ry*1.10,.961),
        (hx+xs*rx*.99,hy+ys*ry*1.03,.93-(.052 if ys>0 else .008))],
        [.012,rx*.31,rx*.30,.0025],hair if i%3 else hairhi)
for s in (-1,1):
    lock("R2 face framing "+str(s),[(hx-.012,hy-ry*.55,1.011),(hx+s*rx*.6,hy-ry*.95,.985),
        (hx+s*rx*1.02,hy-ry*.7,.925),(hx+s*rx*.9,hy-ry*.58,.87)], [.009,rx*.25,rx*.19,.0015],hairhi)
for i in range(5):
    x=hx+(i-2)*rx*.24
    lock("R2 tied back hair %d"%i,[(hx,hy+ry*.56,1.016),(x,hy+ry*1.15,.949),
        (x*1.1,hy+ry*1.35,.83),(x*1.25,hy+ry*1.62,.70),(x*1.33,hy+ry*1.76,.64+.017*abs(i-2))],
        [rx*.18,rx*.28,rx*.29,rx*.18,.0015],hair if i%2 else hairhi)
# Offline rig. Landmark estimates are explicitly candidate only.
rigdata=bpy.data.armatures.new("XCP R2 offline skeleton");rig=bpy.data.objects.new("XCP R2 offline skeleton",rigdata);sc.collection.objects.link(rig)
bpy.context.view_layer.objects.active=rig;rig.select_set(True);bpy.ops.object.mode_set(mode="EDIT")
bones={}
def bone(n,h,t,parent=None):
    b=rigdata.edit_bones.new(n);b.head=h;b.tail=t
    if parent:b.parent=bones[parent]
    bones[n]=b
bone("pelvis",(0,0,.48),(0,0,.57))
bone("spine",(0,0,.57),(0,0,.72),"pelvis")
bone("chest",(0,0,.72),(0,0,.84),"spine")
bone("head",(0,0,.84),(0,0,1.01),"chest")
for sign,s in [(-1,"R"),(1,"L")]:
    # fitted to source arms-down topology; refine landmarks after visual review.
    x=armmax*sign
    bone("upper."+s,(x*.61,0,.76),(x*.83,0,.60),"chest")
    bone("fore."+s,(x*.83,0,.60),(x*.91,0,.45),"upper."+s)
    bone("hand."+s,(x*.91,0,.45),(x*.95,0,.38),"fore."+s)
    bone("thigh."+s,(sign*.075,0,.48),(sign*.08,0,.27),"pelvis")
    bone("shin."+s,(sign*.08,0,.27),(sign*.08,0,.075),"thigh."+s)
    bone("foot."+s,(sign*.08,0,.075),(sign*.08,-.09,.045),"shin."+s)
bpy.ops.object.mode_set(mode="OBJECT")
def segdist(p,b):
    a=b.head_local;d=b.tail_local-a;t=max(0,min(1,(p-a).dot(d)/d.length_squared))
    return (p-a-d*t).length
def bind(o,keys=None,rigid=None):
    keys=keys or list(rigdata.bones.keys())
    vg={k:o.vertex_groups.new(name=k) for k in keys}
    for p in o.data.vertices:
        w=o.matrix_world@p.co
        if rigid: weights=[(rigid,1)]
        else:
            s="R" if w.x<0 else "L"
            if w.z>.85: candidates=["head","chest"]
            elif w.z>.49 and abs(w.x)<armmax*.53:candidates=["pelvis","spine","chest"]
            elif abs(w.x)>armmax*.55 and w.z>.24:candidates=["chest","upper."+s,"fore."+s,"hand."+s]
            else:candidates=["pelvis","thigh."+s,"shin."+s,"foot."+s]
            candidates=[k for k in candidates if k in vg] or keys
            pairs=sorted((segdist(w,rigdata.bones[k]),k) for k in candidates)[:2]
            inv=[1/max(d,.018)**3 for d,k in pairs];total=sum(inv)
            weights=[(k,a/total) for (_,k),a in zip(pairs,inv)]
        for k,wgt in weights:vg[k].add([p.index],wgt,"REPLACE")
    mod=o.modifiers.new("Offline skin","ARMATURE");mod.object=rig
for o in modules:
    n=o.name
    if "hair" in n:bind(o,["head"],"head")
    elif any(k in n for k in ("robe","coat","sash")):bind(o,["pelvis"],"pelvis")
    else:bind(o)
# Preserve imported facial accessory meshes but attach to the offline head.
for o in sc.objects:
    if o.type=="MESH" and o.name.startswith("Derived ") and o!=body and not o.hide_render:
        bind(o,["head"],"head")
# Jian geometry independent, rigidly weighted to right hand. Grip is approximate.
grip=Vector((-armmax*.94,-.025,.415))
vs=[];fs=[]
for z,w,d in [(-.065,.009,.009),(.023,.009,.009),(.035,.015,.004),(.37,.011,.003),(.43,.0005,.0005)]:
    for x,y in [(w,0),(0,d),(-w,0),(0,-d)]:vs.append(grip+Vector((x,y,z)))
for i in range(4):
    for j in range(4):fs.append((i*4+j,i*4+(j+1)%4,(i+1)*4+(j+1)%4,(i+1)*4+j))
fs.extend([(0,3,2,1),(16,17,18,19)])
sword=mesh("R2 independent jian",vs,fs,steel);bind(sword,["hand.R"],"hand.R")
guard=lock("R2 guard",[grip+Vector((-.028,0,.022)),grip+Vector((0,0,.022)),grip+Vector((.028,0,.022))],[.005,.009,.005],gold);bind(guard,["hand.R"],"hand.R")
weapons=[sword,guard]
cam=sc.camera;cam.data.type="ORTHO";cam.data.ortho_scale=1.65
target=Vector((0,0,.53))
def aim(angle,elev):
    a=math.radians(angle);e=math.radians(elev)
    cam.location=target+Vector((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e)))*3
    cam.rotation_euler=(target-cam.location).to_track_quat("-Z","Y").to_euler()
sc.render.resolution_x=512;sc.render.resolution_y=512;sc.render.resolution_percentage=100
sc.cycles.samples=24;sc.cycles.use_denoising=False
sc.render.film_transparent=True
for o in sc.objects:
    if o.type=="LIGHT":o.data.energy*=.8
def rot(n,axis,angle):
    b=rig.pose.bones[n];b.rotation_mode="QUATERNION"
    local=rigdata.bones[n].matrix_local.to_quaternion().inverted()@Vector(axis)
    b.rotation_quaternion=Quaternion(local,math.radians(angle))
def pose(t):
    for b in rig.pose.bones:b.rotation_mode="QUATERNION";b.rotation_quaternion=Quaternion()
    # Seven authored poses; no production attack timing implied.
    phase=[0,-.4,-1,.9,.5,.18,0][t]
    rot("chest",(0,0,1),-18*phase)
    rot("upper.R",(0,1,0),22+34*phase)
    rot("upper.R",(1,0,0),-16) if False else None
    rot("fore.R",(1,0,0),-36-40*phase)
    rot("hand.R",(0,1,0),-18*phase)
    rot("upper.L",(0,1,0),-14+8*phase)
    rot("fore.L",(1,0,0),-18)
    bpy.context.view_layer.update()
r={"status":"R2_PENDING_VISUAL","source_blend_sha256":sha(src),"ratio_target":7.5,"master_approved":False,"runtime_activation":False,
   "rig":"offline approximate landmarks and two-bone skin; no manual deformation approval",
   "weapon":"separate rigid hand-weighted geometry; grip/occlusion pending","modules":[o.name for o in modules],"frames":[]}
def save(): (out/"receipt.json").write_text(json.dumps(r,indent=2))
def render(name,record=True):
    p=out/(name+".png");sc.render.filepath=str(p);bpy.ops.render.render(write_still=True)
    assert p.stat().st_size>1000
    root=world_to_camera_view(sc,cam,Vector((0,0,0)))
    if record:r["frames"].append({"file":p.name,"sha256":sha(p),"root":[root.x*512,(1-root.y)*512]});save()
pose(0)
for o in weapons:o.hide_render=True
for name,a,e in [("front",0,0),("game",45,31.3),("reverse",225,31.3)]:
    aim(a,e);render("r2_"+name)
aim(45,31.3)
# Save actual armature animation and render all frames at one fixed camera/root.
for t in range(7):
    sc.frame_set(t+1);pose(t)
    for b in rig.pose.bones:b.keyframe_insert(data_path="rotation_quaternion",frame=t+1)
    for o in weapons:o.hide_render=True
    render("body_%02d"%t)
    for o in weapons:o.hide_render=False
    render("armed_%02d"%t)
    visible=[o for o in sc.objects if o.type=="MESH" and not o.hide_render and o not in weapons]
    for o in visible:o.hide_render=True
    render("weapon_%02d"%t)
    for o in visible:o.hide_render=False
sc.frame_start=1;sc.frame_end=7;sc.render.fps=12;sc.frame_set(1)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(out/"xcp01_r2.blend"))
r["blend_sha256"]=sha(out/"xcp01_r2.blend");r["status"]="R2_RENDERED_PENDING_VISUAL";save()
