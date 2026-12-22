"""AC R2: edit only the two failed compound scenes in the exact R1 editable master.
No source regeneration. AC02/03 remain untouched and reuse their exact rendered PNGs.
"""
import bpy, math, random, json, sys, hashlib, shutil, statistics
from pathlib import Path
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
src,old,out=map(lambda x:Path(x).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with open(p,"rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
assert sha(src)=="90e71f39c2c3ad627b7daa3d3729fdb62993d75a453fd96031c9664e598e6be3"
rows=json.loads((old/"review_receipt.json").read_text())
lib=json.loads((old/"library_receipt.json").read_text())
assert lib["sha256"]==sha(src) and lib["component_lock"]=="813185907a0f4a43a1662c5614321865368699d1"
assert [r["id"] for r in rows]==["AC01","AC02","AC03","AC04"]
for r in rows:assert sha(old/(r["id"]+".png"))==r["image_sha256"]
bpy.ops.wm.open_mainfile(filepath=str(src))
def activate(id):
    s=bpy.data.scenes[id];bpy.context.window.scene=s;bpy.context.view_layer.update();return s
def box_bounds(obs):
    bpy.context.view_layer.update()
    pts=[o.matrix_world@Vector(v) for o in obs for v in o.bound_box]
    return Vector(tuple(min(v[i] for v in pts) for i in range(3))),Vector(tuple(max(v[i] for v in pts) for i in range(3)))
def objects_for(s,prefix):
    cs=[c for c in s.collection.children if c.name.startswith(prefix)]
    assert len(cs)==1,(prefix,[c.name for c in cs])
    return [o for o in cs[0].objects if o.type=="MESH"]
def mathop(t,op,a,b):
    n=t.nodes.new("ShaderNodeMath");n.operation=op
    for inp,val in zip(n.inputs,(a,b)):
        if isinstance(val,(float,int)):inp.default_value=val
        else:t.links.new(val,inp)
    return n.outputs[0]
def smooth(t,s,a,b):
    n=t.nodes.new("ShaderNodeMapRange");n.clamp=True;n.interpolation_type="SMOOTHSTEP"
    t.links.new(s,n.inputs["Value"]);n.inputs["From Min"].default_value=a;n.inputs["From Max"].default_value=b
    n.inputs["To Min"].default_value=0;n.inputs["To Max"].default_value=1
    return n.outputs[0]
def mix(t,a,b,f,mode="MIX"):
    n=t.nodes.new("ShaderNodeMixRGB");n.blend_type=mode
    for inp,val in zip(n.inputs,(f,a,b)):
        if isinstance(val,(float,int,tuple,list)):inp.default_value=val
        else:t.links.new(val,inp)
    return n.outputs[0]
def source_socket(inp):
    return inp.links[0].from_socket if inp.is_linked else (float(inp.default_value) if isinstance(inp.default_value,(float,int)) else tuple(inp.default_value))
def noise(t,scale,detail=3):
    n=t.nodes.new("ShaderNodeTexNoise");n.inputs["Scale"].default_value=scale;n.inputs["Detail"].default_value=detail
    pos=t.nodes.new("ShaderNodeNewGeometry");t.links.new(pos.outputs["Position"],n.inputs["Vector"])
    return n.outputs["Fac"]
def ramp(t,s,stops):
    n=t.nodes.new("ShaderNodeValToRGB");r=n.color_ramp
    r.elements[0].position=stops[0][0];r.elements[0].color=stops[0][1]
    r.elements[1].position=stops[-1][0];r.elements[1].color=stops[-1][1]
    for x,c in stops[1:-1]:r.elements.new(x).color=c
    t.links.new(s,n.inputs["Fac"]);return n.outputs["Color"]
def hall_material(oldmat):
    oldmat.use_fake_user=True
    m=oldmat.copy();m.name="AC01 R2 ceramic jade, aged lacquer and stone";t=m.node_tree
    bs=next(n for n in t.nodes if n.type=="BSDF_PRINCIPLED")
    src=source_socket(bs.inputs["Base Color"]);assert not isinstance(src,tuple)
    sep=t.nodes.new("ShaderNodeSeparateColor");sep.mode="HSV";t.links.new(src,sep.inputs[0])
    hue,sat,val=sep.outputs[0:3]
    satmask=smooth(t,sat,.22,.44)
    yellow=mathop(t,"MULTIPLY",satmask,mathop(t,"MULTIPLY",smooth(t,hue,.036,.064),mathop(t,"SUBTRACT",1,smooth(t,hue,.155,.20))))
    red=mathop(t,"MULTIPLY",satmask,mathop(t,"MAXIMUM",mathop(t,"SUBTRACT",1,smooth(t,hue,.025,.055)),smooth(t,hue,.91,.96)))
    pale=mathop(t,"MULTIPLY",mathop(t,"SUBTRACT",1,smooth(t,sat,.10,.28)),smooth(t,val,.30,.66))
    # Preserve original UV diffuse pattern, normals and ORM. Region-specific ceramic/wood/stone palette.
    jade=ramp(t,val,[(.08,(.045,.085,.075,1)),(.43,(.105,.205,.165,1)),(.95,(.275,.405,.315,1))])
    lacquer=mix(t,src,(.47,.67,.64,1),1,"MULTIPLY")
    stone=mix(t,src,(.56,.59,.54,1),1,"MULTIPLY")
    col=mix(t,src,jade,yellow);col=mix(t,col,lacquer,red);col=mix(t,col,stone,pale)
    patina=ramp(t,noise(t,1.8),[(.18,(.59,.64,.55,1)),(.82,(1,1,.96,1))])
    col=mix(t,col,patina,.44,"MULTIPLY")
    t.links.new(col,bs.inputs["Base Color"])
    # Source ORM still drives variation, but the roof is glazed ceramic, not solid gold.
    met=source_socket(bs.inputs["Metallic"]);t.links.new(mathop(t,"MULTIPLY",met,.18),bs.inputs["Metallic"])
    rough=source_socket(bs.inputs["Roughness"]);t.links.new(mathop(t,"ADD",mathop(t,"MULTIPLY",rough,.45),.38),bs.inputs["Roughness"])
    n=t.nodes.new("ShaderNodeBump");n.inputs["Strength"].default_value=.19;n.inputs["Distance"].default_value=.018
    t.links.new(noise(t,17),n.inputs["Height"])
    if bs.inputs["Normal"].is_linked:t.links.new(bs.inputs["Normal"].links[0].from_socket,n.inputs["Normal"])
    t.links.new(n.outputs["Normal"],bs.inputs["Normal"]);return m
def transform_group(obs,xy,angle,terrain=None,bury=0.):
    lo,hi=box_bounds(obs);c=(lo+hi)/2
    move=Matrix.Translation(Vector((xy[0],xy[1],c.z)))@Matrix.Rotation(angle,4,"Z")@Matrix.Translation(-c)
    for o in obs:o.matrix_world=move@o.matrix_world
    bpy.context.view_layer.update()
    if terrain:
        lo,hi=box_bounds(obs)
        samples=[]
        for x in (lo.x,(lo.x+hi.x)/2,hi.x):
            for y in (lo.y,(lo.y+hi.y)/2,hi.y):
                hit=terrain.ray_cast(Vector((x,y,50)),Vector((0,0,-1)),100)[0]
                if hit is not None:samples.append(hit.z)
        assert samples
        dz=statistics.median(samples)-bury-lo.z
        for o in obs:o.location.z+=dz
    bpy.context.view_layer.update()
    lo,hi=box_bounds(obs);return [list(lo),list(hi)]
def ground_tree(s):
    g=[o for o in s.objects if o.type=="MESH" and o.name.startswith("EM02 ") and ("dry ground" in o.name.lower() or "static color" in o.name.lower())]
    assert len(g)==1,[o.name for o in g]
    o=g[0];return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[tuple(p.vertices) for p in o.data.polygons])
def wall_weather(mat):
    m=mat.copy();m.name=mat.name+" AC04 weathered";t=m.node_tree
    bs=t.nodes.get("Principled BSDF");col=source_socket(bs.inputs["Base Color"])
    patina=ramp(t,noise(t,5.5),[(.15,(.41,.41,.26,1)),(.72,(.87,.85,.72,1))])
    t.links.new(mix(t,col,patina,.83,"MULTIPLY"),bs.inputs["Base Color"]);return m
def render(s,id):
    p=out/(id+".png");s.render.filepath=str(p)
    bpy.ops.render.render(write_still=True);assert p.is_file() and p.stat().st_size>1000
    return sha(p)
# Preserve original data blocks; material changes are object-level overrides on Mint instance only.
s=activate("AC01");hall=objects_for(s,"Ceremonial double-eave hall phoi | Mint")
assert len(hall)==1
for o in hall:
    for slot in o.material_slots:
        assert slot.material
        m=hall_material(slot.material);slot.link="OBJECT";slot.material=m
rows[0]["revision"]="AC_R2_TARGETED";rows[0]["refinement"]=["Mint-only material instance: muted jade ceramic roof, darker aged red wood and weathered stone; UV and source normal retained","no geometry or layout changes"]
rows[0]["image_sha256"]=render(s,"AC01")
# Keep approved scenes as-is, copy original evidence.
for i in (1,2):
    id=rows[i]["id"];shutil.copyfile(old/(id+".png"),out/(id+".png"))
    assert sha(out/(id+".png"))==rows[i]["image_sha256"]
# Real R1 view shows EM02 diagonal road spur. Align whole locked GV02 to it, not regenerate stone geometry.
s=activate("AC04");terrain=ground_tree(s)
path=objects_for(s,"Locked broken pavement approach | GV02")
path_bounds=transform_group(path,(5.2,-4.2),math.radians(60),terrain,.055)
for q in rows[3]["instances"]:
    if q["source"]=="GV02":q["bounds"]=path_bounds;q["angle_degrees"]+=60
# Remove the artificial garden edging only from this ruin scene; preserve EM04 in other scenes/source.
gardens=[c for c in s.collection.children if c.name.startswith("Verge and rubble vegetation | EM04")]
assert len(gardens)==2
for c in gardens:
    obs=[o for o in c.objects if o.type=="MESH"];lo,hi=box_bounds(obs);left=(lo.x+hi.x)<0
    for o in list(obs):
        if "stone edging" in o.name.lower():
            c.objects.unlink(o);obs.remove(o)
    assert obs
    b=transform_group(obs,(-6.9,-6.7) if left else (7.5,-8.7),math.radians(26 if left else -35),terrain,.025)
    for q in rows[3]["instances"]:
        if q["role"]=="Verge and rubble vegetation" and (q["bounds"][0][0]+q["bounds"][1][0]<0)==left:
            q["bounds"]=b;q["angle_degrees"]+=26 if left else -35
            q["parts"]=[n for n in q["parts"] if "stone edging" not in n.lower()]
wall=next(o for o in s.objects if o.type=="MESH" and o.name.startswith("AC04 missing broken enclosure"))
# Only new unapproved wall mesh is changed. Chipped upper surfaces and broken masonry variation.
wall.data=wall.data.copy()
vs=wall.data.vertices;assert len(vs)%24==0
rng=random.Random(2404)
for i in range(0,len(vs),24):
    c=sum((v.co for v in vs[i:i+24]),Vector())/24
    offsets=[Vector((rng.uniform(-.037,.037),rng.uniform(-.033,.033),rng.uniform(-.047,.028))) for _ in range(8)]
    for j in range(24):
        v=vs[i+j];a=offsets[j%8]*(.5 if j<8 else 1)
        v.co+=a
        if j>=16 and c.z>.65 and rng.random()<.18:v.co.z-=rng.uniform(.04,.10)
        v.co.y+=1.40
wall.data.update()
for slot in wall.material_slots:
    m=wall_weather(slot.material);slot.link="OBJECT";slot.material=m
# Keep original roof, tree and terrain; no new props or map.
obs=[o for o in s.objects if o.type=="MESH" and o.name!="REVIEW_GROUND"]
for o in obs:o.data.calc_loop_triangles()
lo,hi=box_bounds(obs);rows[3].update({"revision":"AC_R2_TARGETED","refinement":["GV02 rotated and translated onto existing EM02 approach","decorative stone edging excluded from ruin-only instance; existing plants moved away from path","new enclosure shifted behind approach, chipped and weathered"],"bounds":[list(lo),list(hi)],"triangles":sum(len(o.data.loop_triangles) for o in obs),"mesh_objects":len(obs),"image_sha256":render(s,"AC04")})
(out/"review_receipt.json").write_text(json.dumps(rows,indent=2))
activate("AC01");bpy.ops.file.pack_all()
blend=out/"AC_compounds.blend";bpy.ops.wm.save_as_mainfile(filepath=str(blend))
lib.update({"sha256":sha(blend),"parent_blend_sha256":sha(src),"revision":"AC_R2_TARGETED","rendered_scenes":["AC01","AC04"],"reused_images":["AC02","AC03"],"canonical_activation":False})
(out/"library_receipt.json").write_text(json.dumps(lib,indent=2))
