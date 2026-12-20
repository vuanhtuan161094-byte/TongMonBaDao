"""HCF03 R2: revise actual reviewed packed Blender asset, no MPFB download.
Original face topology and UV retained. Isolated art candidate only.
"""
import bpy, sys, json, hashlib, math
from pathlib import Path
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from collections import defaultdict

baseline,out=map(lambda p:Path(p).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
r=json.loads((baseline/"receipt.json").read_text())
src=baseline/"F01_lookdev/HCF_cheek_blush.blend"
assert sha(src)==r["variants"][0]["blend_sha256"]=="9a3e09b3e4661575c72f129b7068e65bf112fa2fef902404069a805cd67b23e4"
assert Path(bpy.data.filepath).resolve()==src
scene=bpy.context.scene
meshes=[o for o in scene.objects if o.type=="MESH"]
body=next(o for o in meshes if len(o.data.vertices)==19158 and o.data.shape_keys)
def part(suffix):
    matches=[o for o in meshes if o.name.split(".")[-1]==suffix]
    assert len(matches)==1,(suffix,[o.name for o in meshes])
    return matches[0]
eye=part("high-poly");hair=part("long01");brow=part("eyebrow001");lash=part("eyelashes01")
topo=lambda:hashlib.sha256(json.dumps([list(p.vertices) for p in body.data.polygons],separators=(",",":")).encode()).hexdigest()
assert topo()==r["variants"][0]["topology_sha256"]
receipt={"status":"PENDING_VISUAL","candidate":"F01_lookdev_R2","source_run":50643965437,"source_blend_sha256":sha(src),"topology_sha256":topo(),"runtime_activation":False,"master_approved":False,"shape_edits":[],"material_edits":[],"hair_edit":{},"renders":[]}
def save():
    (out/"receipt.json").write_text(json.dumps(receipt,indent=2))
save()
keys=body.data.shape_keys.key_blocks
# HCF03 front/profile shows inflated protruding lips. Reverse the earlier
# increase, retain the existing mouth anatomy, tighten the center seam.
changes={"mouth-upperlip-volume-incr":.015,"mouth-lowerlip-volume-incr":.0,
         "mouth-upperlip-middle-down":.44,"mouth-lowerlip-middle-up":.50,
         "mouth-angles-up":.045,"mouth-cupidsbow-incr":.08,
         "nose-point-width-decr":.34,"nose-scale-depth-incr":.08}
for target,value in changes.items():
    matches=[k for k in keys if k.name==target or k.name.endswith(target)]
    assert len(matches)==1,(target,[k.name for k in keys])
    k=matches[0];old=k.value;k.value=value
    receipt["shape_edits"].append({"key":k.name,"before":old,"after":k.value})
# A localized, editable corrective key derived from the existing lip region,
# not a new generic head mesh. The transition follows the real mesh adjacency.
lip_slots={i for i,m in enumerate(body.data.materials) if m and m.name.endswith(".lips")}
lip_ids={i for p in body.data.polygons if p.material_index in lip_slots for i in p.vertices}
assert len(lip_ids)>10
adj=defaultdict(set)
for e in body.data.edges:
    a,b=e.vertices;adj[a].add(b);adj[b].add(a)
basis=keys[0];ring1={j for i in lip_ids for j in adj[i]}-lip_ids
ring2={j for i in ring1 for j in adj[i]}-lip_ids-ring1
mid=sum((body.matrix_world@basis.data[i].co).x for i in lip_ids)/len(lip_ids)
width=max(abs((body.matrix_world@basis.data[i].co).x-mid) for i in lip_ids)
assert width>.005
sculpt=body.shape_key_add(name="HCF03 R2 | lip profile retreat",from_mix=False)
sculpt.relative_key=basis
inv=body.matrix_world.to_3x3().inverted()
for ids,weight in [(lip_ids,1.0),(ring1,.38),(ring2,.10)]:
    for i in ids:
        x=(body.matrix_world@basis.data[i].co).x-mid
        falloff=math.exp(-.7*(x/width)**4)
        sculpt.data[i].co=basis.data[i].co+inv@Vector((0,.0018*weight*falloff,0))
sculpt.value=1.0
receipt["lip_corrective"]={"lip_vertices":len(lip_ids),"feather_vertices":len(ring1|ring2),"max_world_retreat_m":.0018,"shape_key":sculpt.name}
bpy.context.view_layer.update()
# Material connections must be edited, not just unlinked default values.
def shader_nodes(obj):
    for m in obj.data.materials:
        if m and m.use_nodes:
            for n in m.node_tree.nodes:
                if n.type=="BSDF_PRINCIPLED":yield m,n
def force(m,n,key,value):
    sock=n.inputs.get(key)
    if sock is None:return
    linked=sock.is_linked
    for l in list(sock.links):m.node_tree.links.remove(l)
    sock.default_value=value
    receipt["material_edits"].append({"material":m.name,"socket":key,"replaced_link":linked,"value":value})
def input_source(m,n,key):
    sock=n.inputs[key];source=sock.links[0].from_socket if sock.is_linked else None
    for l in list(sock.links):m.node_tree.links.remove(l)
    return sock,source
# Broader dark iris and pupil, reduced white glare. Retain true fitted eye geometry.
for m,n in shader_nodes(eye):
    ramps=[a for a in m.node_tree.nodes if a.type=="VALTORGB"]
    assert len(ramps)==1
    elems=ramps[0].color_ramp.elements
    assert len(elems)==8
    stops=[(0,(.002,.0015,.001,1)),(.255,(.002,.0015,.001,1)),
           (.29,(.032,.018,.011,1)),(.43,(.055,.033,.020,1)),
           (.53,(.017,.010,.006,1)),(.575,(.007,.004,.003,1)),
           (.61,(.63,.59,.54,1)),(1,(.63,.59,.54,1))]
    for i in reversed(range(len(stops))):
        elems[i].position=stops[i][0];elems[i].color=stops[i][1]
    force(m,n,"Roughness",.33);force(m,n,"Specular IOR Level",.16)
    force(m,n,"Coat Weight",0.0);force(m,n,"Emission Strength",0.0)
# The previous brown tint preserved brown highlights. Use actual source
# luminance/strand detail as texture variation, remap to dark silk colors.
for m,n in shader_nodes(hair):
    tree=m.node_tree;sock,source=input_source(m,n,"Base Color")
    if source is not None:
        bw=tree.nodes.new("ShaderNodeRGBToBW");tree.links.new(source,bw.inputs[0])
        ramp=tree.nodes.new("ShaderNodeValToRGB");ramp.label="R2 ebony silk, texture retained"
        ramp.color_ramp.elements[0].position=0.0
        ramp.color_ramp.elements[0].color=(.006,.0045,.0055,1)
        ramp.color_ramp.elements[1].position=.48
        ramp.color_ramp.elements[1].color=(.047,.038,.041,1)
        tree.links.new(bw.outputs[0],ramp.inputs[0]);tree.links.new(ramp.outputs["Color"],sock)
    else:sock.default_value=(.015,.011,.013,1)
    for key,value in [("Metallic",0.),("Roughness",.63),("Specular IOR Level",.13),
                      ("Coat Weight",0.),("Sheen Weight",0.),("Anisotropic IOR Level",.18),
                      ("Emission Strength",0.)]:force(m,n,key,value)
# Use real source lash/brow silhouette and alpha. Strengthen contrast,
# do not paint arbitrary eyebrows on the skin or replace their UVs.
for obj,col in [(brow,(.035,.021,.018,1)),(lash,(.012,.008,.008,1))]:
    for m,n in shader_nodes(obj):
        force(m,n,"Base Color",col)
        alpha=n.inputs.get("Alpha")
        if alpha and alpha.is_linked:
            tree=m.node_tree;srca=alpha.links[0].from_socket
            tree.links.remove(alpha.links[0])
            power=tree.nodes.new("ShaderNodeMath");power.operation="POWER";power.inputs[1].default_value=.63
            tree.links.new(srca,power.inputs[0]);tree.links.new(power.outputs[0],alpha)
        force(m,n,"Roughness",.62);force(m,n,"Specular IOR Level",.15)
for m,n in shader_nodes(body):
    if not (m.name.endswith(".body") or m.name.endswith(".lips")):continue
    lips=m.name.endswith(".lips")
    if lips:
        tree=m.node_tree;sock,source=input_source(m,n,"Base Color")
        if source is not None:
            mix=tree.nodes.new("ShaderNodeMixRGB");mix.inputs[0].default_value=.35
            mix.inputs[2].default_value=(.23,.067,.060,1)
            tree.links.new(source,mix.inputs[1]);tree.links.new(mix.outputs[0],sock)
        else:sock.default_value=(.23,.067,.060,1)
    force(m,n,"Roughness",.48 if lips else .55)
    force(m,n,"Specular IOR Level",.23 if lips else .29)
    force(m,n,"Subsurface Weight",.035)
# Reframe the existing hairline with a modest asymmetric frontal sweep.
# Keep its actual textured cards. Use the evaluated body as collision surface.
# No crude new hair tubes or generation of body primitives.
bpy.context.view_layer.update()
deps=bpy.context.evaluated_depsgraph_get()
ev=body.evaluated_get(deps)
vertices=[ev.matrix_world@v.co for v in ev.data.vertices]
polys=[list(p.vertices) for p in ev.data.polygons]
bvh=BVHTree.FromPolygons(vertices,polys,all_triangles=False)
eyes=r["lookdev"][next(i for i,x in enumerate(r["lookdev"]) if "eyes" in x)]["eyes"]
ec=[Vector(e["center"]) for e in eyes]
center=(ec[0]+ec[1])*.5
hk=hair.shape_key_add(name="HCF03 R2 | face framing sweep",from_mix=False)
hb=hair.data.shape_keys.key_blocks[0]
invh=hair.matrix_world.inverted()
moved=0;max_move=0.
for i,v in enumerate(hb.data):
    p=hair.matrix_world@v.co
    x=p.x-center.x;z=p.z-center.z;y=p.y-center.y
    if y>.025 or z<.022 or z>.125 or abs(x)>.105:continue
    front=max(0.,min(1.,(.025-y)/.035))
    g=front*math.exp(-((z-.066)/.034)**2-((x-.018)/.065)**2)
    if g<.06:continue
    q=p+Vector((.006*g,0,-.010*g))
    loc,normal,index,dist=bvh.find_nearest(q)
    if loc is not None and (q-loc).dot(normal)<.001:
        q=loc+normal*.001
    delta=(q-p).length
    # Reject untrustworthy projections rather than displacing a whole card.
    if delta>.016:continue
    hk.data[i].co=invh@q;moved+=1;max_move=max(max_move,delta)
hk.value=1
receipt["hair_edit"]={"shape_key":hk.name,"vertices_changed":moved,"max_displacement_m":max_move,"hair_geometry":"existing long01 cards, not original groom"}
assert topo()==receipt["topology_sha256"]
save()
# Reuse original camera and light positions for comparable images.
cam=scene.camera
target=cam.location.copy()+Vector((0,1,0))
scale=cam.data.ortho_scale
lights=[(o,o.location.copy()-target) for o in scene.objects if o.type=="LIGHT"]
def aim(obj,point):
    obj.rotation_euler=(point-obj.location).to_track_quat("-Z","Y").to_euler()
body_mats=list(body.data.materials);eye_mats=list(eye.data.materials)
clay=bpy.data.materials.new("HCF03 R2 neutral clay");clay.use_nodes=True
bs=clay.node_tree.nodes.get("Principled BSDF")
bs.inputs["Base Color"].default_value=(.34,.34,.34,1)
bs.inputs["Roughness"].default_value=.7
def shot(name,angle=0,mode="material",close=False,hair_on=True):
    a=math.radians(angle)
    def rot(v):return Vector((math.cos(a)*v.x-math.sin(a)*v.y,math.sin(a)*v.x+math.cos(a)*v.y,v.z))
    cam.location=target+rot(Vector((0,-1,0)));aim(cam,target)
    cam.data.ortho_scale=scale*(.75 if close else 1)
    for o,v in lights:o.location=target+rot(v);aim(o,target)
    is_clay=mode=="clay"
    for i,m in enumerate(body_mats):body.data.materials[i]=clay if is_clay else m
    for i,m in enumerate(eye_mats):eye.data.materials[i]=clay if is_clay else m
    hair.hide_render=is_clay or not hair_on
    brow.hide_render=is_clay;lash.hide_render=is_clay
    f=out/(name+".png");scene.render.filepath=str(f)
    bpy.ops.render.render(write_still=True)
    assert f.stat().st_size>1000
    receipt["renders"].append({"file":f.name,"sha256":sha(f)});save()
for name,angle,mode,close,hair_on in [
    ("front_material",0,"material",False,True),
    ("threequarter_material",45,"material",False,True),
    ("profile_material",90,"material",False,True),
    ("close_material",0,"material",True,True),
    ("front_without_hair_material",0,"material",False,False),
    ("front_clay",0,"clay",False,False),
    ("profile_clay",90,"clay",False,False)]:
    shot(name,angle,mode,close,hair_on)
for i,m in enumerate(body_mats):body.data.materials[i]=m
for i,m in enumerate(eye_mats):eye.data.materials[i]=m
hair.hide_render=False;brow.hide_render=False;lash.hide_render=False
cam.location=target+Vector((0,-1,0));aim(cam,target);cam.data.ortho_scale=scale
for o,v in lights:o.location=target+v;aim(o,target)
bpy.ops.file.pack_all()
bpy.context.preferences.filepaths.save_version=0
blend=out/"F01_lookdev_R2.blend"
bpy.ops.wm.save_as_mainfile(filepath=str(blend))
receipt["blend_sha256"]=sha(blend);receipt["status"]="RENDERED_PENDING_VISUAL";save()
