"""Camera-scale L02 gaps only. Existing World Factory. Two material-led surfaces."""
import ast,bpy,sys,math,json,hashlib
from pathlib import Path
from mathutils import Vector
from mathutils.noise import noise as n3
D=Path(__file__).resolve().parent;sys.path.insert(0,str(D))
from professional_blender_craft import noise,ramp,mix,bump,mathnode
out=Path(sys.argv[sys.argv.index("--")+1]).resolve();out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def defs(path,names):
    t=ast.parse(path.read_text());exec(compile(ast.Module(body=[n for n in t.body if isinstance(n,ast.FunctionDef) and n.name in names],type_ignores=[]),str(path),"exec"),globals())
defs(D/"pve_pxt06_architecture_review.py",{"meshes","bounds","light","setup","render"})
defs(D/"pve_pxt06_landscape_l01.py",{"frame_scene"})
q=json.loads((D/"LANDSCAPE_PRODUCTION_QUEUE.json").read_text())
ids=[id for id,row in q["L02"].items() if row[0]=="BUILD"];assert ids==["G05","G06"]
bpy.ops.wm.read_factory_settings(use_empty=True);scratch=bpy.context.scene
def j(x,y,z):return n3(Vector((x,y,z)))
def material(name):
    m=bpy.data.materials.new(name);m.use_nodes=True;t=m.node_tree;b=t.nodes.get("Principled BSDF");b.inputs["Roughness"].default_value=.88
    return m,t,b,t.nodes.new("ShaderNodeNewGeometry").outputs["Position"]
def terrain(name,fn,mat):
    nx,ny=84,70
    vs=[(x,y,fn(x,y)) for k in range(ny+1) for y in [12*(k/ny-.5)] for i in range(nx+1) for x in [15*(i/nx-.5)]]
    fs=[]
    for k in range(ny):
        for i in range(nx):
            a=k*(nx+1)+i;fs.append((a,a+1,a+nx+2,a+nx+1))
    me=bpy.data.meshes.new(name);me.from_pydata(vs,[],fs);me.update();me.materials.append(mat)
    for p in me.polygons:p.use_smooth=True
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o);return o
def g05():
    m,t,b,p=material("Warm wind-sorted sand")
    macro,_=noise(t,p,.47,3);col=ramp(t,macro,[(.15,(.32,.19,.09,1)),(.52,(.58,.38,.19,1)),(.85,(.80,.60,.34,1))])
    v=t.nodes.new("ShaderNodeVectorMath");v.operation="MULTIPLY";t.links.new(p,v.inputs[0]);v.inputs[1].default_value=(.45,8.8,.35)
    ripple,_=noise(t,v.outputs[0],2.5,2);t.links.new(mix(t,col,(.78,.57,.32,1),mathnode(t,"MULTIPLY",ripple,.15)),b.inputs["Base Color"]);bump(t,b,ripple,.23,.035)
    def h(x,y):
        u=y+.55*math.sin(x*.42)+.22*math.sin(x*.93);a=.5+.5*math.sin(u*.98+x*.13)
        return .18+1.45*a**1.7*(.68+.32*math.sin(x*.23+1.4)**2)+.13*j(x*.32,y*.36,3)
    return terrain("Large asymmetric wind ridges",h,m)
def g06():
    m,t,b,p=material("Dry mineral clay and salt fissures")
    macro,_=noise(t,p,.72,4);fine,_=noise(t,p,13,3)
    distort=t.nodes.new("ShaderNodeTexNoise");distort.inputs["Scale"].default_value=1.8;distort.inputs["Detail"].default_value=2;t.links.new(p,distort.inputs["Vector"])
    scale=t.nodes.new("ShaderNodeVectorMath");scale.operation="SCALE";t.links.new(distort.outputs["Color"],scale.inputs[0]);scale.inputs["Scale"].default_value=.32
    add=t.nodes.new("ShaderNodeVectorMath");add.operation="ADD";t.links.new(p,add.inputs[0]);t.links.new(scale.outputs[0],add.inputs[1])
    vor=t.nodes.new("ShaderNodeTexVoronoi");vor.feature="DISTANCE_TO_EDGE";vor.inputs["Scale"].default_value=2.15;t.links.new(add.outputs[0],vor.inputs["Vector"])
    mask=mathnode(t,"LESS_THAN",vor.outputs["Distance"],.032)
    col=ramp(t,macro,[(.13,(.22,.14,.09,1)),(.53,(.45,.31,.19,1)),(.89,(.68,.55,.36,1))])
    t.links.new(mix(t,col,(.075,.052,.034,1),mathnode(t,"MULTIPLY",mask,.83)),b.inputs["Base Color"])
    relief=mathnode(t,"ADD",mathnode(t,"MULTIPLY",fine,.12),mathnode(t,"MULTIPLY",mathnode(t,"SUBTRACT",1,mask),.88));bump(t,b,relief,.43,.065)
    return terrain("Shallow dry soil erosion",lambda x,y:.11*j(x*.4,y*.4,7)+.045*j(x*1.2,y*1.2,8),m)
rows=[];scenes={}
for id,fn in zip(ids,(g05,g06)):
    s=bpy.data.scenes.new(id);bpy.context.window.scene=s;o=fn();o.data.calc_loop_triangles()
    s,cam,lo,hi=frame_scene(id,[o]);s.cycles.samples=24;s.cycles.adaptive_threshold=.055
    rows.append({"id":id,"triangles":len(o.data.loop_triangles),"microgeometry":False,"status":"CANDIDATE_REVIEW","canonical_activation":False})
    scenes[id]=s
bpy.context.window.scene=scenes[ids[0]];bpy.data.scenes.remove(scratch);bpy.ops.file.pack_all()
blend=out/"L02_surface_shared.blend";bpy.ops.wm.save_as_mainfile(filepath=str(blend))
(out/"library_receipt.json").write_text(json.dumps({"blend_sha256":sha(blend),"scenes":ids,"canonical_activation":False},indent=2))
for row in rows:
    id=row["id"];s=scenes[id];bpy.context.window.scene=s;pic=out/(id+".png");render(s,pic);row.update(image_sha256=sha(pic),rendered_this_run=True)
    (out/"review_receipt.json").write_text(json.dumps(rows,indent=2))
