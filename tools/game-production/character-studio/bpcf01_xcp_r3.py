"""XCP01 R3: fit actual R2 garment/hand geometry; offline candidate only."""
import bpy, math, sys, json, hashlib
from pathlib import Path
from mathutils import Vector, Quaternion, Matrix
from bpy_extras.object_utils import world_to_camera_view
from statistics import median
src,out=map(lambda p:Path(p).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert sha(src)=="3309fe11363cab59b892ed61ed5d53e58bda6b988bf4543f6bc65b40e4a64577"
bpy.ops.wm.open_mainfile(filepath=str(src))
sc=bpy.context.scene;rig=bpy.data.objects["XCP R2 offline skeleton"]
rig.animation_data_clear()
for b in rig.pose.bones:b.matrix_basis=Matrix.Identity(4)
bpy.context.view_layer.update()
def obj(n):return bpy.data.objects[n]
def pts(o):return [o.matrix_world@v.co for v in o.data.vertices]
def edit(o,fn):
    inv=o.matrix_world.inverted()
    for v in o.data.vertices:v.co=inv@fn(o.matrix_world@v.co)
    o.data.update()
def bs(n):return bpy.data.materials[n].node_tree.nodes["Principled BSDF"]
def color(n,c,r=None):
    b=bs(n);b.inputs["Base Color"].default_value=(*c,1)
    if r is not None:b.inputs["Roughness"].default_value=r
# R2 measured images show detached hoop. Fit real waist cross sections.
torso=pts(obj("R2 jacket"))+pts(obj("R2 inner"))
def waist_profile(z):
    near=[p for p in torso if abs(p.z-z)<.023 and abs(p.x)<.14]
    assert len(near)>6,(z,len(near))
    x=max(abs(p.x) for p in near)
    y0=min(p.y for p in near);y1=max(p.y for p in near)
    return max(.035,x),max(.03,(y1-y0)/2),(y0+y1)/2
rx,ry,cy=waist_profile(.535)
# Sash is body-fitted, coat originates at waist rather than the old floating rim.
def band(p,ox,oy,gap):
    return Vector((p.x/ox*(rx+gap),p.y/oy*(ry+gap)+cy,p.z))
for o in list(sc.objects):
    if o.name=="R2 narrow sash":edit(o,lambda p:band(p,.166,.133,.007))
    elif o.name.startswith("R2 sash piping"):edit(o,lambda p:band(p,.17,.137,.009))
    elif o.name in ("R2 long ivory robe","R2 left jade coat","R2 right jade coat"):
        is_inner="ivory" in o.name
        z0=.54 if is_inner else .55;z1=.135 if is_inner else .205
        ox=.148 if is_inner else .156;oy=.118 if is_inner else .125
        def fit(p):
            t=max(0,min(1,(z0-p.z)/(z0-z1)))
            k=(1-t)**2
            a=math.atan2(p.x,p.y)
            # Lower hem retains volume but follows vertical fabric folds;
            # asymmetric coat ends break the rigid cylinder silhouette.
            endx=.84 if is_inner else .82
            endy=.84
            nx=p.x*(endx+( (rx+(.008 if is_inner else .014))/ox-endx)*k)
            ny=p.y*(endy+((ry+(.008 if is_inner else .014))/oy-endy)*k)+cy*k
            nz=p.z+t*t*(.020*math.sin(3*a)+(0 if is_inner else .020*math.sin(a)))
            return Vector((nx,ny,nz))
        edit(o,fit)
# Single wrap collar rather than two thick crossed straps. Remove opposite
# lower crossing and narrow remaining lapel. Collar vertices are in paired rows.
for o in [obj("R2 cross collar -1"),obj("R2 cross collar 1")]:
    inv=o.matrix_world.inverted()
    vs=o.data.vertices
    for i in range(0,len(vs),2):
        a=o.matrix_world@vs[i].co;b=o.matrix_world@vs[i+1].co;c=(a+b)/2
        w=.62
        if o.name.endswith("1") and i>=4:
            # Short lower segment terminates into the wrap instead of X.
            c.x=0.025;c.z=.686 if i==4 else .657
            c.y=min(p.y for p in torso if abs(p.z-c.z)<.045 and abs(p.x-c.x)<.045)-.004
            w=.43
        vs[i].co=inv@(c+(a-(a+b)/2)*w);vs[i+1].co=inv@(c+(b-(a+b)/2)*w)
    o.data.update()
# Clear brighter shoulder/chest separation and textile response.
color("R2 moon silk",(.76,.79,.74),.79)
color("R2 ink jade",(.045,.205,.21),.77)
color("R2 charcoal cloth",(.023,.039,.052),.83)
color("R2 antique brass",(.58,.40,.17),.41)
color("R2 dark hair",(.026,.024,.032),.55)
color("R2 cool hair",(.044,.048,.061),.57)
# Fix visible crown scalp holes and heavy forward fringe using actual face bounds.
headpts=[p for p in pts(obj("R2 face")) if p.z>.90]
assert headpts
hx=(max(p.x for p in headpts)+min(p.x for p in headpts))/2
hy=(max(p.y for p in headpts)+min(p.y for p in headpts))/2
for o in list(sc.objects):
    if o.name.startswith("R2 hair crown"):
        def hairfix(p):
            q=p.copy()
            # Widen only crown near the visible scalp; raise front fringe tips.
            if q.y<hy and q.z<.978:
                f=max(0,min(1,(.978-q.z)/.050))
                q.z+=.028*f;q.y+=.009*f
            return q
        edit(o,hairfix)
    elif o.name.startswith("R2 face framing"):
        edit(o,lambda p:Vector((p.x+(0.008 if p.x>hx else -.008)*max(0,min(1,(.98-p.z)/.10)),p.y+.008,p.z)))
# Fill crown using surface directly derived from upper scalp, not a sphere cap.
face=obj("R2 face"); vs=pts(face); inv=face.matrix_world.inverted()
f=[tuple(p.vertices) for p in face.data.polygons if all(vs[i].z>.966 for i in p.vertices)]
assert f,"Crown scalp patch empty"
ids=sorted({i for poly in f for i in poly});mp={i:j for j,i in enumerate(ids)}
me=bpy.data.meshes.new("R3 fitted crown root");me.from_pydata([tuple(vs[i]+Vector((0,0,.004))) for i in ids],[],[tuple(mp[i] for i in poly) for poly in f]);me.update()
patch=bpy.data.objects.new(me.name,me);sc.collection.objects.link(patch);me.materials.append(bpy.data.materials["R2 dark hair"])
for q in me.polygons:q.use_smooth=True
g=patch.vertex_groups.new(name="head");g.add(list(range(len(me.vertices))),1,"REPLACE");m=patch.modifiers.new("Offline skin","ARMATURE");m.object=rig
# Fit the sword to the existing right hand geometry (not a hardcoded world point).
hand=obj("R2 hands"); hv=[p for p in pts(hand) if p.x<0]
assert len(hv)>30
wrist=rig.data.bones["hand.R"].head_local.copy()
# Hand long axis from wrist toward extremity; select a palm band before fingertips.
tip=max(hv,key=lambda p:(p-wrist).length);axis=(tip-wrist).normalized()
proj=[(p-wrist).dot(axis) for p in hv]; span=max(proj)
assert span>.025
palm=[p for p in hv if span*.24<(p-wrist).dot(axis)<span*.60]
assert len(palm)>5
center=sum(palm,Vector())/len(palm)
# Palm transverse grip: use front direction projected perpendicular to the hand
# length. Curl fingers toward palm gradually; no independent finger bones claimed.
front=Vector((0,-1,0));gripaxis=axis.cross(front).normalized()
if gripaxis.z<0:gripaxis=-gripaxis
curl=front-axis*front.dot(axis);curl.normalize()
def curl_hand(p):
    if p.x>=0:return p
    t=(p-wrist).dot(axis)/span
    k=max(0,min(1,(t-.52)/.48))
    return p-axis*(.012*k*k)+curl*(.019*k*k)
edit(hand,curl_hand)
weapons=[obj("R2 independent jian"),obj("R2 guard")]
oldv=pts(weapons[0]);oldgrip=Vector((sum(p.x for p in oldv)/len(oldv),sum(p.y for p in oldv)/len(oldv),.415))
# Keep all blade dimensions, rigidly rotate and register to palm.
q=Vector((0,0,1)).rotation_difference(gripaxis)
for o in weapons:edit(o,lambda p:center+q@(p-oldgrip))
# Add waist / robe weight continuity with torso at upper edges. Lower coat stays
# with pelvis; soft hem motion is authored via shape keys, not physics.
for o in list(sc.objects):
    if not any(k in o.name for k in ("R2 narrow sash","R2 sash piping","R2 long ivory robe","R2 left jade coat","R2 right jade coat")):continue
    g=o.vertex_groups.get("spine") or o.vertex_groups.new(name="spine")
    pelvis=o.vertex_groups.get("pelvis")
    for v in o.data.vertices:
        z=(o.matrix_world@v.co).z
        w=max(0,min(.24,(z-.48)*2.8))
        g.add([v.index],w,"REPLACE");pelvis.add([v.index],1-w,"REPLACE")
    if "robe" in o.name or "coat" in o.name:
        o.shape_key_add(name="Basis")
        key=o.shape_key_add(name="R3 hem follow through")
        for v,k in zip(o.data.vertices,key.data):
            w=max(0,min(1,(.44-v.co.z)/.30))
            k.co.x+=.028*w*w;k.co.y+=.018*w*w
# Hair follow-through with a delayed, modest deformation of the tips.
for o in list(sc.objects):
    if o.name.startswith("R2 tied back hair"):
        o.shape_key_add(name="Basis");key=o.shape_key_add(name="R3 hair follow through")
        for v,k in zip(o.data.vertices,key.data):
            w=max(0,min(1,(.90-v.co.z)/.25))
            k.co.x+=.027*w*w;k.co.y+=.012*w*w
def rot(n,angles):
    b=rig.pose.bones[n];b.rotation_mode="QUATERNION";q=Quaternion()
    basis=rig.data.bones[n].matrix_local.to_quaternion().inverted()
    for axis,deg in angles:q=Quaternion(basis@Vector(axis),math.radians(deg))@q
    b.rotation_quaternion=q
X=(1,0,0);Y=(0,1,0);Z=(0,0,1)
# Seven deliberate poses with torso anticipation and recovery, not arm-only.
phases=[0,-.42,-1,.95,.55,.18,0]
def pose(t):
    ph=phases[t]
    for b in rig.pose.bones:b.matrix_basis=Matrix.Identity(4)
    rot("pelvis",[(Z,-6*ph)])
    rot("spine",[(Z,-11*ph),(X,4+3*ph)])
    rot("chest",[(Z,-16*ph),(Y,-3*ph)])
    rot("head",[(Z,16*ph),(X,-3)])
    # Arms rotated in multiple planes; hands are posed with the forearms.
    rot("upper.R",[(Y,37+38*ph),(Z,-25-25*ph),(X,-8-18*ph)])
    rot("fore.R",[(X,-29-45*ph),(Z,12*ph)])
    rot("hand.R",[(Y,-20*ph),(Z,-12*ph)])
    rot("upper.L",[(Y,-28+8*ph),(Z,14+13*ph)])
    rot("fore.L",[(X,-23),(Z,-8*ph)])
    # Small opposite leg compensation; exact foot plant remains manual review.
    rot("thigh.R",[(Z,6*ph),(X,-5-4*ph)])
    rot("shin.R",[(X,6+4*ph)])
    rot("foot.R",[(X,-1)])
    rot("thigh.L",[(Z,6*ph),(X,3+3*ph)])
    rot("shin.L",[(X,-3-3*ph)])
    for o in sc.objects:
        if o.type=="MESH" and o.data.shape_keys:
            for k in o.data.shape_keys.key_blocks:
                if k.name.startswith("R3 "):k.value=[0,-.20,-.48,.10,.85,.48,0][t]
    bpy.context.view_layer.update()
cam=sc.camera;cam.data.ortho_scale=1.65
target=Vector((0,0,.53))
def aim(a,e):
    a=math.radians(a);e=math.radians(e)
    cam.location=target+Vector((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e)))*3
    cam.rotation_euler=(target-cam.location).to_track_quat("-Z","Y").to_euler()
sc.render.resolution_x=512;sc.render.resolution_y=512;sc.render.resolution_percentage=100
sc.cycles.samples=48;sc.cycles.use_adaptive_sampling=True;sc.cycles.adaptive_threshold=.025
sc.cycles.use_denoising=False
for o in sc.objects:
    if o.type=="LIGHT":o.data.energy*=1.12
r={"status":"R3_PENDING_VISUAL","source_blend_sha256":sha(src),"master_approved":False,"runtime_activation":False,
   "waist_profile":{"rx":rx,"ry":ry,"cy":cy},"grip_center":list(center),"grip_axis":list(gripaxis),"rig":"offline multi-axis candidate; finger curl and planted foot not manually verified","frames":[]}
def save():(out/"receipt.json").write_text(json.dumps(r,indent=2))
def render(n):
    p=out/(n+".png");sc.render.filepath=str(p);bpy.ops.render.render(write_still=True);assert p.stat().st_size>1000
    root=world_to_camera_view(sc,cam,Vector((0,0,0)))
    r["frames"].append({"file":p.name,"sha256":sha(p),"root":[root.x*512,(1-root.y)*512]});save()
for o in weapons:o.hide_render=True
pose(0)
for n,a,e in [("front",0,0),("game",45,31.3),("reverse",225,31.3)]:aim(a,e);render("r3_"+n)
aim(45,31.3)
for t in range(7):
    sc.frame_set(t+1);pose(t)
    for b in rig.pose.bones:b.keyframe_insert(data_path="rotation_quaternion",frame=t+1)
    for o in sc.objects:
        if o.type=="MESH" and o.data.shape_keys:
            for k in o.data.shape_keys.key_blocks:
                if k.name.startswith("R3 "):k.keyframe_insert(data_path="value",frame=t+1)
    for o in weapons:o.hide_render=True
    render("body_%02d"%t)
    for o in weapons:o.hide_render=False
    render("armed_%02d"%t)
    visible=[o for o in sc.objects if o.type=="MESH" and not o.hide_render and o not in weapons]
    for o in visible:o.hide_render=True
    render("weapon_%02d"%t)
    for o in visible:o.hide_render=False
sc.frame_start=1;sc.frame_end=7;sc.render.fps=12;sc.frame_set(1)
bpy.context.preferences.filepaths.save_version=0;bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(out/"xcp01_r3.blend"))
r["blend_sha256"]=sha(out/"xcp01_r3.blend");r["status"]="R3_RENDERED_PENDING_VISUAL";save()
