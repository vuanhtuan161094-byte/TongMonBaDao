"""Isolated compound candidates. Reuse immutable source geometry; only missing connectors/props are authored."""
import ast,bpy,math,sys,json,hashlib,random
from pathlib import Path
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=Path(__file__).resolve().parent
am,em,gv,out=map(lambda p:Path(p).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with open(p,"rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
# Proven visual harness, no old authoring loop.
tree=ast.parse((D/"pve_pxt06_architecture_review.py").read_text())
exec(compile(ast.Module(body=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name in {"meshes","bounds","restore_bump","light","setup","render"}],type_ignores=[]),str(D/"pve_pxt06_architecture_review.py"),"exec"),globals())
bpy.ops.wm.read_factory_settings(use_empty=True)
scratch=bpy.context.scene;scratch.name="Source import scratch"
ar={r["id"]:r for r in json.loads((am/"source_receipt.json").read_text())}
er={r["id"]:r for r in json.loads((em/"source_receipt.json").read_text())}
assert set(ar)=={"AM01","AM02","AM03"} and len(er)==12
pins={"Mint":"e19a2b076d07e9db9d909c23f745a1890f2c7c9fee6e54aab8a38f488d865448","GV01":"2e122c21c89a5296a3f9a30def70693ee20bd1fe8e7bd6c10d15aafaf00a5c96","GV02":"32093aabcbbee682e7c2ba7ca388d8515253f0260c175b8cf94343b4c0b46581"}
templates={};source_pins={};restored={}
def load_glb(id,path,row=None):
    digest=sha(path);assert digest==(row["sha256"] if row else pins[id]),id
    before=set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(path));bpy.context.view_layer.update()
    obs=[o for o in bpy.data.objects if o not in before]
    if id=="AM01":restored[id]=restore_bump(row)
    data=[(o.name,o.data,o.matrix_world.copy()) for o in obs if o.type=="MESH"]
    assert data,id
    templates[id]=data;source_pins[id]=digest
    for o in obs:bpy.data.objects.remove(o,do_unlink=True)
for id in ("AM01","AM02","AM03"):load_glb(id,am/(id+".glb"),ar[id])
load_glb("Mint",am/"mint_hall.glb")
for id in ("EM01","EM02","EM03","EM04","EM05","EM06","EM10","EM12"):load_glb(id,em/(id+".glb"),er[id])
def append_locked(id,name):
    path=gv/(id+".blend");assert sha(path)==pins[id]
    with bpy.data.libraries.load(str(path),link=False) as (src,dst):
        assert name in src.objects,(id,name);dst.objects=[name]
    o=dst.objects[0];assert o and o.type=="MESH" and o.parent is None
    scratch.collection.objects.link(o);bpy.context.view_layer.update()
    templates[id]=[(o.name,o.data,o.matrix_world.copy())];source_pins[id]=pins[id]
    bpy.data.objects.remove(o,do_unlink=True)
append_locked("GV01","New stone riser and landing kit")
append_locked("GV02","New broken paving with exposed earth")
stone_mats=list(templates["GV01"][0][1].materials);assert len(stone_mats)>=5
# The exact old geometry stays intact. Only linked data instances get new world transforms.
used=[];ground_bvh=None
def data_bounds(data,rot):
    corners=[]
    for _,me,m in data:
        # Full vertex bounds, using local bounding box corners for conservative footprint.
        lo=Vector(tuple(min(v.co[i] for v in me.vertices) for i in range(3)))
        hi=Vector(tuple(max(v.co[i] for v in me.vertices) for i in range(3)))
        corners.extend(rot@m@Vector((x,y,z)) for x in (lo.x,hi.x) for y in (lo.y,hi.y) for z in (lo.z,hi.z))
    return Vector(tuple(min(v[i] for v in corners) for i in range(3))),Vector(tuple(max(v[i] for v in corners) for i in range(3)))
def ground_z(x,y):
    if ground_bvh:
        hit=ground_bvh.ray_cast(Vector((x,y,50)),Vector((0,0,-1)),100)
        if hit[0] is not None:return hit[0].z
    return 0.
def place(id,x,y,z=None,angle=0.,scale=1.,width=None,select=None,role="",snap=True):
    data=[v for v in templates[id] if select is None or select(v[0])];assert data,(id,role)
    rot=Matrix.Rotation(angle,4,"Z");lo,hi=data_bounds(data,rot)
    if width is not None:scale=width/max(hi.x-lo.x,hi.y-lo.y)
    if z is None:z=ground_z(x,y)-.045 if snap else 0.
    origin=Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))
    t=Matrix.Translation(Vector((x,y,z)))@Matrix.Scale(scale,4)@Matrix.Translation(-origin)@rot
    col=bpy.data.collections.new(role+" | "+id);bpy.context.scene.collection.children.link(col)
    objs=[]
    for name,me,m in data:
        o=bpy.data.objects.new(id+" "+name,me);col.objects.link(o);o.matrix_world=t@m;objs.append(o)
    blo,bhi=bounds(objs)
    used.append({"source":id,"role":role,"scale":scale,"angle_degrees":math.degrees(angle),"bounds":[list(blo),list(bhi)],"parts":[q[0] for q in data]})
    return objs,(blo,bhi)
def base(id,width):
    global ground_bvh
    objs,_=place(id,0,0,-.12,scale=1,width=width,role="Existing ground and paving",select=None)
    # Cast against source surface only; never against shrubs or later structures.
    terrain=next(o for o in objs if "dry ground" in o.name.lower() or "static color" in o.name.lower())
    vs=[terrain.matrix_world@v.co for v in terrain.data.vertices]
    fs=[tuple(p.vertices) for p in terrain.data.polygons];ground_bvh=BVHTree.FromPolygons(vs,fs)
    return objs
def new_mesh(name,verts,faces,mats,ids=None,smooth_faces=False):
    me=bpy.data.meshes.new(name);me.from_pydata(verts,[],faces);me.update()
    for m in mats:me.materials.append(m)
    for i,p in enumerate(me.polygons):
        p.use_smooth=smooth_faces
        if ids is not None:p.material_index=ids[i]
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o);return o
def stone_materials():return stone_mats
# Reuse exact existing masonry authoring helper for NEW support and collapsed wall only.
gvtree=ast.parse((D/"pve_pxt06_ground_vegetation.py").read_text())
exec(compile(ast.Module(body=[n for n in gvtree.body if isinstance(n,ast.ClassDef) and n.name=="Slabs"],type_ignores=[]),str(D/"pve_pxt06_ground_vegetation.py"),"exec"),globals())
def material(name,color,metal=0,rough=.7,grain=8.):
    m=bpy.data.materials.new(name);m.use_nodes=True;m.diffuse_color=(*color,1)
    t=m.node_tree;b=t.nodes.get("Principled BSDF");b.inputs["Metallic"].default_value=metal;b.inputs["Roughness"].default_value=rough
    tex=t.nodes.new("ShaderNodeTexNoise");tex.inputs["Scale"].default_value=grain;tex.inputs["Detail"].default_value=3
    pos=t.nodes.new("ShaderNodeNewGeometry");t.links.new(pos.outputs["Position"],tex.inputs["Vector"])
    ramp=t.nodes.new("ShaderNodeValToRGB");ramp.color_ramp.elements[0].color=(*[c*.50 for c in color],1);ramp.color_ramp.elements[1].color=(*[min(1,c*1.22) for c in color],1)
    t.links.new(tex.outputs["Fac"],ramp.inputs["Fac"]);t.links.new(ramp.outputs["Color"],b.inputs["Base Color"])
    bump=t.nodes.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.20;bump.inputs["Distance"].default_value=.018;t.links.new(tex.outputs["Fac"],bump.inputs["Height"]);t.links.new(bump.outputs["Normal"],b.inputs["Normal"])
    return m
bronze=material("AC original alchemical dark bronze",(.22,.13,.055),.72,.38,8)
gold=material("AC original rim and incised bands",(.43,.27,.095),.70,.36,13)
wood=material("AC seasoned rack timber",(.19,.105,.048),0,.82,12)
bamboo=material("AC woven drying tray",(.40,.28,.13),0,.85,23)
herb=material("AC dried herb bunch",(.19,.29,.065),0,.9,12)
dark=material("AC soot and cavity",(.025,.019,.013),0,.92,10)
def lathe(name,x,y,z,profile,mat,n=48):
    vs=[(x+rad*math.cos(j*math.tau/n),y+rad*math.sin(j*math.tau/n),z+zz) for rad,zz in profile for j in range(n)]
    fs=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(len(profile)-1) for j in range(n)]
    return new_mesh(name,vs,fs,[mat],smooth_faces=True)
def beam(name,a,b,r,mat,n=10):
    a,b=Vector(a),Vector(b);d=b-a
    u=d.normalized().cross(Vector((0,0,1)))
    if u.length<1e-6:u=d.normalized().cross(Vector((0,1,0)))
    u.normalize();v=d.normalized().cross(u)
    vs=[tuple(p+r*(math.cos(j*math.tau/n)*u+math.sin(j*math.tau/n)*v)) for p in (a,b) for j in range(n)]
    fs=[tuple(reversed(range(n)))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]+[tuple(range(n,2*n))]
    return new_mesh(name,vs,fs,[mat],smooth_faces=True)
def box(name,c,size,mat):
    x,y,z=c;a,b,d=[q/2 for q in size]
    vs=[(x+i*a,y+j*b,z+k*d) for k in (-1,1) for j in (-1,1) for i in (-1,1)]
    fs=[(0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(0,4,6,2),(1,3,7,5)]
    return new_mesh(name,vs,fs,[mat])
def alchemy_furnace(x,y,z):
    # New three-legged closed pill-refinement vessel, not an existing generic forge cauldron.
    lathe("AC02 pill furnace — hollow belly",x,y,z,[(.18,.38),(.43,.42),(.77,.67),(.91,1.02),(.86,1.30),(.59,1.51),(.60,1.59),(.48,1.59),(.47,1.46),(.71,1.27),(.75,1.02),(.64,.73),(.30,.54),(.06,.54)],bronze)
    for zz,rr in ((.70,.80),(1.29,.87),(1.53,.60)):
        lathe("AC02 gold collar",x,y,z,[(rr-.02,zz-.038),(rr+.038,zz-.027),(rr+.038,zz+.027),(rr-.02,zz+.038)],gold)
    lathe("AC02 domed perforation-cap silhouette",x,y,z,[(.60,1.63),(.63,1.70),(.53,1.79),(.38,1.92),(.18,2.03),(.09,2.05),(.13,2.12),(.075,2.20),(.015,2.22)],bronze)
    for i in range(3):
        a=i*math.tau/3
        pts=[(x+rr*math.cos(a),y+rr*math.sin(a),z+zz) for rr,zz in ((.44,.62),(.63,.40),(.78,.16),(.92,.10))]
        for j,(aa,bb) in enumerate(zip(pts,pts[1:])):beam("AC02 curved tripod foot",aa,bb,.11-.015*j,bronze,12)
    for side in (-1,1):
        pts=[(x+side*rr,y,z+zz) for rr,zz in ((.79,1.16),(1.08,1.23),(1.14,1.49),(.86,1.56))]
        for aa,bb in zip(pts,pts[1:]):beam("AC02 cast loop handle",aa,bb,.075,gold,12)
    # Engraved band relief reads at game camera; no glowing gameplay VFX.
    for j in range(12):
        a=j*math.tau/12;rr=.905
        beam("AC02 bronze relief rib",(x+rr*math.cos(a),y+rr*math.sin(a),z+.87),(x+rr*math.cos(a+.10),y+rr*math.sin(a+.10),z+1.13),.024,gold,6)
def drying_rack(x,y,z):
    for xx in (-.95,.95):
        for yy in (-.43,.43):beam("AC02 rack post",(x+xx,y+yy,z),(x+xx,y+yy,z+1.7),.045,wood,8)
    for level in (.65,1.23):
        box("AC02 drying tray", (x,y,z+level),(2.05,.95,.075),bamboo)
        for yy in (-.46,.46):box("AC02 tray lip",(x,y+yy,z+level+.07),(2.1,.065,.11),wood)
        for xx in (-1.03,1.03):box("AC02 tray end",(x+xx,y,z+level+.07),(.065,.95,.11),wood)
        rng=random.Random(int(1000+x*17+level*100))
        vs=[];fs=[]
        for i in range(60):
            px=x+rng.uniform(-.9,.9);py=y+rng.uniform(-.37,.37);a=rng.uniform(0,math.tau);l=rng.uniform(.09,.22);w=.035
            st=len(vs);vs.extend([(px,py,z+level+.05),(px+l*.48*math.cos(a)-w*math.sin(a),py+l*.48*math.sin(a)+w*math.cos(a),z+level+.085),(px+l*math.cos(a),py+l*math.sin(a),z+level+.06),(px+l*.48*math.cos(a)+w*math.sin(a),py+l*.48*math.sin(a)-w*math.cos(a),z+level+.085)]);fs.append((st,st+1,st+2,st+3))
        new_mesh("AC02 drying herb leaves",vs,fs,[herb])
def tree_at(x,y,kind,width,role):
    return place("EM03",x,y,width=width,select=lambda n:n.startswith(kind+" "),role=role)
def garden(x,y,width,role):
    return place("EM04",x,y,width=width,role=role)
def ac01():
    base("EM01",34)
    # Exact GV01 tread/landing aligns to raised platform. Roof and wing mesh data untouched.
    steps,b=place("GV01",0,-5.25,.015,role="Locked stair connector")
    platform_front=b[1].y-.06;top=.94
    s=Slabs(2201)
    # Support terrace and perimeter courses only; broad historic stone plinth.
    depth=13.;cy=platform_front+depth/2
    s.add(0,cy,15.3,depth,top,.96,0,2)
    for side in (-1,1):
        for j in range(13):s.add(side*7.59,platform_front+.5+j,.35,.98,top,.23,0,4)
    for j in range(14):
        xx=-7.0+j*1.08
        if abs(xx)>2.35:s.add(xx,platform_front,.99,.35,top,.23,0,4)
    s.build("AC01 new raised terrace support and coping")
    place("Mint",0,cy+.12,top-.02,width=11.7,role="Ceremonial double-eave hall phoi")
    place("AM02",-10.6,-2.6,.04,angle=math.pi/2,width=9.0,role="West reception wing")
    place("AM02",10.6,-2.6,.04,angle=-math.pi/2,width=9.0,role="East ceremonial wing")
    tree_at(-12.6,6.5,"Blossom",3.5,"Garden tree west")
    tree_at(12.7,6.5,"Maple",4.0,"Garden tree east")
    garden(-11,-9.1,3.5,"Low approach greenery west")
    garden(11,-9.1,3.5,"Low approach greenery east")
    return {"purpose":"ceremonial hall, axial forecourt and flanking reception wings","new":["terrace support/coping"],"entrance_axis":"south to north; wings face inward","preserved":["Mint hall mesh","AM02 reading-hall structure","GV01 tread mesh","EM01","EM03","EM04"]}
def ac02():
    base("EM01",30)
    place("AM01",-5.1,5.6,.01,width=12.0,role="Existing L-shaped production house")
    place("EM06",6.5,5.6,.01,width=7.1,role="Ingredient storage")
    place("EM05",7.2,-4.5,.01,width=8.4,angle=0,role="Existing cultivation yard — visual reference")
    # New equipment occupies side court, not the clear central approach.
    s=Slabs(2202);s.add(-4.6,-3.9,3.4,3.0,.19,.19,0,2);s.build("AC02 local fire-safe furnace plinth")
    alchemy_furnace(-4.6,-3.9,.19)
    drying_rack(-9.1,-4.2,.04);drying_rack(-8.3,-6.4,.04)
    garden(-10.8,0.1,2.7,"Low herbs and shrubs")
    tree_at(10.8,1.1,"Blossom",2.8,"Outer boundary tree")
    return {"purpose":"alchemy supply sequence: cultivation, drying, ingredient storage and pill vessel","new":["dedicated tripod pill furnace","drying trays","local furnace plinth"],"entrance_axis":"central south lane; equipment to west, cultivation east","preserved":["AM01","EM06","EM05","EM03","EM04"]}
def ac03():
    base("EM01",35)
    # Source cart court opens east; rotate toward front (-Y) to retain real opening.
    place("EM10",.7,3.5,.01,angle=-math.pi/2,scale=1.,role="Existing U-shaped service workshop")
    place("EM06",-11.0,3.6,.01,width=7.0,role="Existing stockroom extension")
    place("EM12",10.1,-4.8,.01,width=6.2,role="Existing handcart/fence/storage props")
    # A paved loading apron uses original floor, no new furnace/forge props.
    garden(-11.0,-5.0,3.4,"Loading edge planting")
    tree_at(12.7,6.0,"Oak",3.9,"Outer shade tree")
    tree_at(-12,9.3,"Willow palette",3.2,"Outer shade tree")
    return {"purpose":"craft/logistics annex; NOT replacement of locked Imperial forge","new":[],"entrance_axis":"south opening of U court; clear loading court","preserved":["EM10","EM06","EM12","EM01","EM03","EM04","existing Imperial forge retained separately"]}
def ac04():
    base("EM02",28)
    place("AM03",0,5.5,None,scale=1.10,role="Existing collapsed dwelling")
    place("GV02",0,-5.2,None,scale=1.,role="Locked broken pavement approach")
    s=Slabs(2204);rng=random.Random(2204)
    # New interrupted enclosure walls framing the path, not another ruin building.
    for side in (-1,1):
        for j in range(5):
            x=side*(3.3+j*.82);y=-.5+.07*math.sin(j*2)
            z=ground_z(x,y)
            courses=[5,4,2,3,1][j] if side<0 else [4,2,3,2,1][j]
            for row in range(courses):
                s.add(x+(row%2)*.11*side,y,.79-.025*row,.52-.025*row,z+(row+1)*.29,.29,rng.uniform(-.06,.06),rng.randrange(5))
            for n in range(2):
                xx=x+rng.uniform(-.4,.4);yy=y+rng.uniform(-.9,.8)
                s.add(xx,yy,rng.uniform(.23,.43),rng.uniform(.22,.42),ground_z(xx,yy)+.12,.18,rng.uniform(-.8,.8))
    s.build("AC04 missing broken enclosure wall and collapsed masonry")
    tree_at(-8.2,5.2,"Oak",3.8,"Rear overgrowth")
    tree_at(8.3,6.4,"Maple",3.2,"Rear overgrowth")
    garden(-6.8,-4.6,3.8,"Verge and rubble vegetation")
    garden(6.7,-3.7,3.5,"Verge and rubble vegetation")
    return {"purpose":"ruined precinct: broken route, entrance wall remnants and ruined dwelling","new":["broken enclosure segments and rubble connection"],"entrance_axis":"open south lane to visible ruin","preserved":["AM03","GV02","EM02","EM03","EM04"]}
def review(scene,objs):
    lo,hi=bounds(objs);center=(lo+hi)/2;width=max(hi-lo)
    s,cam=setup(width);bpy.data.objects.get("REVIEW_GROUND").location.z=lo.z-.055
    for o in s.objects:
        if o.type=="LIGHT":
            f=max(1.,width/8);o.location=center+o.location*f;o.data.energy*=f*f;o.data.size*=f
            o.rotation_euler=(center-o.location).to_track_quat("-Z","Y").to_euler()
    s.cycles.samples=36;s.cycles.adaptive_threshold=.045
    el=math.asin(26/50);direction=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
    cam.location=center+direction*max(35,width*3);cam.rotation_euler=(center-cam.location).to_track_quat("-Z","Y").to_euler()
    right=cam.rotation_euler.to_matrix()@Vector((1,0,0));up=cam.rotation_euler.to_matrix()@Vector((0,1,0))
    corners=[Vector((x,y,z))-center for x in (lo.x,hi.x) for y in (lo.y,hi.y) for z in (lo.z,hi.z)]
    cam.data.ortho_scale=1.12*max(2*max(abs(v.dot(right)) for v in corners),2*max(abs(v.dot(up)) for v in corners)*1280/720)
    cam.data.clip_end=max(500,width*8)
    return s,cam,lo,hi
rows=[]
for idx,author in enumerate((ac01,ac02,ac03,ac04),1):
    id="AC%02d"%idx
    scene=bpy.data.scenes.new(id);bpy.context.window.scene=scene;used=[];ground_bvh=None
    spec=author();objs=meshes();assert objs
    s,cam,lo,hi=review(scene,objs)
    for o in objs:o.data.calc_loop_triangles()
    pic=out/(id+".png");render(s,pic)
    rows.append({"id":id,**spec,"instances":used,"mesh_objects":len(objs),"triangles":sum(len(o.data.loop_triangles) for o in objs),"bounds":[list(lo),list(hi)],"image_sha256":sha(pic),"blender":bpy.app.version_string,"camera_ortho_scale":cam.data.ortho_scale,"source_pins":{v["source"]:source_pins[v["source"]] for v in used},"canonical_activation":False,"owner_accepted":False})
    (out/"review_receipt.json").write_text(json.dumps(rows,indent=2))
# One shared editable library, four scenes; no duplicated packed texture banks per compound.
bpy.data.scenes.remove(scratch)
bpy.context.window.scene=bpy.data.scenes["AC01"]
bpy.ops.file.pack_all()
blend=out/"AC_compounds.blend";bpy.ops.wm.save_as_mainfile(filepath=str(blend))
(out/"library_receipt.json").write_text(json.dumps({"blend":blend.name,"sha256":sha(blend),"scenes":[r["id"] for r in rows],"source_pins":source_pins,"restored_am01_bump":restored,"component_lock":"813185907a0f4a43a1662c5614321865368699d1","shared_library":True,"canonical_activation":False,"rights":"JX3D source study only; no runtime distribution authorization"},indent=2))
