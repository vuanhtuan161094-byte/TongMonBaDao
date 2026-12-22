"""Render isolated environment masters, preserving source physical scale; reuse architecture review helpers."""
import ast,bpy,math,sys,json,hashlib
from pathlib import Path
from mathutils import Vector
D=Path(__file__).resolve().parent
source,out=map(lambda p:Path(p).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
# Reuse tested definitions without running AM01–03 comparison loop.
base=ast.parse((D/"pve_pxt06_architecture_review.py").read_text())
defs=[n for n in base.body if isinstance(n,ast.FunctionDef)]
exec(compile(ast.Module(body=defs,type_ignores=[]),str(D/"pve_pxt06_architecture_review.py"),"exec"),globals())
rows=json.loads((source/"source_receipt.json").read_text())
assert len(rows)==12
result=[]
for row in rows:
    id=row["id"];reset()
    glb=source/(id+".glb");assert sha(glb)==row["sha256"]
    bpy.ops.import_scene.gltf(filepath=str(glb))
    objs=meshes();assert objs
    lo,hi=bounds(objs);span=hi-lo
    assert all(math.isfinite(v) for v in [*lo,*hi]) and max(span)>0
    # Source geometry remains unscaled, named objects and original relative transforms intact.
    for o in objs:o.data.calc_loop_triangles()
    tris=sum(len(o.data.loop_triangles) for o in objs)
    assert tris==sum(m["triangles"] for m in row["meshes"]), (id,tris)
    vertex_color=sum(bool(o.data.color_attributes) for o in objs)
    uv=sum(bool(o.data.uv_layers) for o in objs)
    used={m for o in objs for m in o.data.materials if m}
    textured=sum(any(n.type=="TEX_IMAGE" and n.image for n in m.node_tree.nodes) for m in used if m.use_nodes)
    alpha=sum(any(n.type=="BSDF_PRINCIPLED" and n.inputs["Alpha"].is_linked for n in m.node_tree.nodes) for m in used if m.use_nodes)
    if row["cutout_meshes"]:assert alpha>0,(id,"cutout alpha lost")
    width=max(span.x,span.y,span.z)
    s,cam=setup(width)
    # Adjust neutral backdrop and key/fill to source dimensions, not geometry.
    ground=bpy.data.objects.get("REVIEW_GROUND");ground.location.z=lo.z-.035
    ground.scale=(max(1,width/80),)*3
    center=(lo+hi)/2
    for o in s.objects:
        if o.type=="LIGHT":
            factor=max(1.,width/8)
            o.location=center+o.location*factor;o.data.energy*=factor**2;o.data.size*=factor
            o.rotation_euler=(center-o.location).to_track_quat("-Z","Y").to_euler()
    s.cycles.samples=32;s.cycles.adaptive_threshold=.045
    elev=math.asin(26/50);direction=Vector((math.cos(elev)/math.sqrt(2),-math.cos(elev)/math.sqrt(2),math.sin(elev)))
    cam.location=center+direction*max(35,width*3)
    cam.rotation_euler=(center-cam.location).to_track_quat("-Z","Y").to_euler()
    right=cam.rotation_euler.to_matrix()@Vector((1,0,0));up=cam.rotation_euler.to_matrix()@Vector((0,1,0))
    corners=[Vector((x,y,z))-center for x in (lo.x,hi.x) for y in (lo.y,hi.y) for z in (lo.z,hi.z)]
    cam.data.ortho_scale=1.16*max(2*max(abs(v.dot(right)) for v in corners),2*max(abs(v.dot(up)) for v in corners)*1280/720)
    cam.data.clip_end=max(500,width*8)
    bpy.ops.file.pack_all()
    bpy.ops.wm.save_as_mainfile(filepath=str(out/(id+".blend")))
    pic=out/(id+".png");render(s,pic)
    result.append({"id":id,"blender":bpy.app.version_string,"source_sha256":row["sha256"],"method":row["method"],"triangles":tris,"mesh_count":len(objs),"uv_meshes":uv,"vertex_color_meshes":vertex_color,"textured_materials":textured,"alpha_linked_materials":alpha,"bounds":[list(lo),list(hi)],"camera_ortho_scale":cam.data.ortho_scale,"image_sha256":sha(pic),"blend_sha256":sha(out/(id+".blend")),"canonical_activation":False,"owner_accepted":False})
    (out/"review_receipt.json").write_text(json.dumps(result,indent=2))
