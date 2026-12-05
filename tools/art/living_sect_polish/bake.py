"""Extract real roof faces, fit exact AT09 module envelopes, bake actual RGBA and ray-traced depth."""
import bpy,bmesh,math,json,pathlib,sys,hashlib,traceback
import numpy as np
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
from bpy_extras.object_utils import world_to_camera_view
F=pathlib.Path(__file__).parent;GROUP=sys.argv[sys.argv.index("--")+1]
OUT=pathlib.Path("hybrid_output")/GROUP;OUT.mkdir(parents=True,exist_ok=True)
targets=[r for r in json.loads((F/"targets.json").read_text()) if r["group"]==GROUP]
sources={r["id"]:r for r in json.loads((F/"sources.json").read_text())}
PPU=25*math.sqrt(2)*2;EL=math.asin(26/50);Z=math.sqrt(2*(25**2-13**2));D=26/Z
def verts_bounds(meshes):
    p=np.array([tuple(o.matrix_world @ v.co) for o in meshes for v in o.data.vertices],dtype=float)
    if len(p)==0:raise ValueError("no geometry")
    return p.min(0),p.max(0)
def load(spec):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    path=pathlib.Path("hybrid_models")/(spec["source"]+".glb")
    assert hashlib.sha256(path.read_bytes()).hexdigest()==sources[spec["source"]]["sha256"]
    bpy.ops.import_scene.gltf(filepath=str(path.resolve()));bpy.context.view_layer.update()
    meshes=[o for o in bpy.context.scene.objects if o.type=="MESH"]
    for o in meshes:
        mat=o.matrix_world.copy();o.data=o.data.copy();o.parent=None;o.matrix_world=Matrix.Identity(4);o.data.transform(mat)
    for o in list(bpy.context.scene.objects):
        if o not in meshes:bpy.data.objects.remove(o,do_unlink=True)
    if spec["kind"]=="roof":
        used=set()
        for o in list(meshes):
            names=[m.name.lower() if m else "" for m in o.data.materials]
            accepted={i for i,n in enumerate(names) if n.startswith("roof") or n.startswith("ridge")}
            bm=bmesh.new();bm.from_mesh(o.data)
            bad=[f for f in bm.faces if f.material_index not in accepted]
            if bad:bmesh.ops.delete(bm,geom=bad,context="FACES")
            loose=[v for v in bm.verts if not v.link_faces]
            if loose:bmesh.ops.delete(bm,geom=loose,context="VERTS")
            if not bm.faces:
                bm.free();meshes.remove(o);bpy.data.objects.remove(o,do_unlink=True);continue
            used.update(names[f.material_index] for f in bm.faces)
            bm.to_mesh(o.data);bm.free();o.data.update()
        assert meshes and any(n.startswith("roof") for n in used),("no roof materials",used)
    else:used={m.name for o in meshes for m in o.data.materials if m}

    if spec["kind"].startswith("extract_"):
        # Select a real connected material island; never compress a whole building into a post.
        candidates=[]
        for o in meshes:
            bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=0.00005)
            bm.faces.ensure_lookup_table();bm.faces.index_update()
            unseen=set(bm.faces)
            while unseen:
                seed=unseen.pop();group=[seed];stack=[seed]
                # Same material island, connected through welded edges.
                while stack:
                    f=stack.pop()
                    for e in f.edges:
                        for other in e.link_faces:
                            if other in unseen and other.material_index==seed.material_index:
                                unseen.remove(other);stack.append(other);group.append(other)
                vs={v for f in group for v in f.verts};p=np.array([tuple(v.co) for v in vs]);span=p.max(0)-p.min(0);w,d,h=span
                name=o.data.materials[seed.material_index].name.lower() if seed.material_index<len(o.data.materials) and o.data.materials[seed.material_index] else ""
                if any(x in name for x in ("roof","ridge","ground","tile","glass")) or len(group)<4:continue
                major=max(w,d);minor=min(w,d)
                if spec["kind"]=="extract_column":
                    ok=h>max(w,d)*4 and minor>0.01 and major/minor<2.6 and h>0.5
                    score=h/(major+1e-6)
                elif spec["kind"]=="extract_beam":
                    ok=major>max(minor,h)*4 and min(minor,h)>0.01 and major>0.5
                    score=major/(max(minor,h)+1e-6)
                else:
                    ok=major>0.5 and h>0.5 and minor<min(major,h)*.25 and .35<major/h<3
                    score=major*h
                if ok:
                    # Duplicate selected faces preserving original UV coordinates and material indices.
                    cp=bm.copy();cp.faces.ensure_lookup_table();keep={f.index for f in group}
                    bad=[f for f in cp.faces if f.index not in keep]
                    bmesh.ops.delete(cp,geom=bad,context="FACES")
                    loose=[v for v in cp.verts if not v.link_faces]
                    if loose:bmesh.ops.delete(cp,geom=loose,context="VERTS")
                    candidates.append((float(score),cp,list(o.data.materials),name))
            bm.free()
        if not candidates: raise ValueError("no matching structural island")
        candidates.sort(key=lambda x:x[0],reverse=True)
        score,chosen,materials,label=candidates[0]
        for _,cp,_,_ in candidates[1:]:cp.free()
        mesh=bpy.data.meshes.new("Extracted structural island")
        for m in materials:
            if m:mesh.materials.append(m)
        chosen.to_mesh(mesh);chosen.free();mesh.update()
        for o in meshes:bpy.data.objects.remove(o,do_unlink=True)
        obj=bpy.data.objects.new("Extracted structural island",mesh);bpy.context.scene.collection.objects.link(obj);meshes=[obj]
        used={label};print("STRUCTURAL_ISLAND",spec["id"],label,score,flush=True)
    lo,hi=verts_bounds(meshes);target_lo=np.array(spec["min"]);target_hi=np.array(spec["max"]);t=target_hi-target_lo
    # AT09 grid is x,-y in Blender. Align source long axis with target long axis.
    if (hi[0]-lo[0]>hi[1]-lo[1])!=(t[0]>t[1]) and max(t[:2])/min(t[:2])>1.10:
        for o in meshes:o.data.transform(Matrix.Rotation(math.pi/2,4,"Z"))
        lo,hi=verts_bounds(meshes)
    target_bl_lo=np.array([target_lo[0],-target_hi[1],target_lo[2]])
    target_bl_hi=np.array([target_hi[0],-target_lo[1],target_hi[2]])
    span=hi-lo;assert min(span)>1e-5
    ratio=(target_bl_hi-target_bl_lo)/span
    if spec["kind"]=="prop":ratio[:]=min(ratio)
    fit_span=span*ratio
    shift=(target_bl_lo+target_bl_hi)/2-(lo+hi)/2*ratio
    shift[2]=target_bl_lo[2]-lo[2]*ratio[2]
    fit=Matrix.Translation(Vector(shift.tolist())) @ Matrix.Diagonal(Vector((*ratio.tolist(),1.0)))
    for o in meshes:o.data.transform(fit)
    lo,hi=verts_bounds(meshes)
    assert np.all(lo>=target_bl_lo-.0002) and np.all(hi<=target_bl_hi+.0002),(spec["id"],lo,hi)
    # Texture-preserving roof tones. Source geometry and UVs are kept.
    tint={"slate":(.60,.78,.95),"indigo":(.45,.61,.88),"ivory":(.89,.94,1.),"rustic":(.76,.80,.68),"amber":(.92,.82,.59),"jade":(.66,.95,.82)}.get(spec["palette"],(1.,1.,1.))
    for m in {m for o in meshes for m in o.data.materials if m and m.use_nodes}:
        nt=m.node_tree
        for n in list(nt.nodes):
            if n.type!="BSDF_PRINCIPLED":continue
            c=n.inputs.get("Base Color")
            if spec["kind"]=="roof" and c:
                if c.is_linked:
                    old=c.links[0];src=old.from_socket
                    mul=nt.nodes.new("ShaderNodeMixRGB");mul.blend_type="MULTIPLY";mul.inputs[0].default_value=1;mul.inputs[2].default_value=(*tint,1)
                    nt.links.remove(old);nt.links.new(src,mul.inputs[1]);nt.links.new(mul.outputs[0],c)
                else:c.default_value=tuple(c.default_value[i]*tint[i] for i in range(3))+(c.default_value[3],)
            em=n.inputs.get("Emission Strength")
            if em:
                for l in list(em.links):nt.links.remove(l)
                em.default_value=0
    return meshes,sorted(used),ratio.tolist()
def scene_setup(center,N):
    s=bpy.context.scene;s.render.engine="CYCLES";s.cycles.device="CPU";s.cycles.samples=96;s.cycles.use_denoising=False;s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.025;s.cycles.max_bounces=5
    s.render.resolution_x=N;s.render.resolution_y=N;s.render.resolution_percentage=100;s.render.film_transparent=True
    s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGBA";s.render.image_settings.color_depth="8"
    s.world=bpy.data.worlds.new("Soft ambient");s.world.use_nodes=True;s.world.node_tree.nodes.get("Background").inputs["Color"].default_value=(.84,.9,1.,1);s.world.node_tree.nodes.get("Background").inputs["Strength"].default_value=.8
    s.view_settings.view_transform="AgX"
    try:s.view_settings.look="AgX - Medium High Contrast"
    except Exception:pass
    s.view_settings.exposure=.15
    for name,offset,power,size,color in [("Key",(-6,-8,12),2300,8,(1,.88,.75)),("Fill",(7,1,8),950,9,(.78,.89,1)),("Rim",(-4,6,9),900,7,(1,.94,.84))]:
        l=bpy.data.lights.new(name,"AREA");l.energy=power;l.shape="DISK";l.size=size;l.color=color;o=bpy.data.objects.new(name,l);s.collection.objects.link(o);o.location=center+Vector(offset);o.rotation_euler=(center-o.location).to_track_quat("-Z","Y").to_euler()
    c=bpy.data.cameras.new("MAP01");c.type="ORTHO";c.ortho_scale=N/PPU;c.clip_end=200
    cam=bpy.data.objects.new("MAP01",c);s.collection.objects.link(cam)
    direction=Vector((math.cos(EL)/math.sqrt(2),-math.cos(EL)/math.sqrt(2),math.sin(EL)))
    cam.location=center+20*direction;cam.rotation_euler=(center-cam.location).to_track_quat("-Z","Y").to_euler();s.camera=cam;bpy.context.view_layer.update()
    return s,cam
def screen(s,c,p,N):
    a=world_to_camera_view(s,c,Vector(p));return np.array([a.x*N,(1-a.y)*N])
def depth_map(meshes,cam,N,rawfile):
    image=bpy.data.images.load(str(rawfile.resolve()),check_existing=False)
    rgba=np.empty(N*N*4,dtype=np.float32);image.pixels.foreach_get(rgba);alpha=rgba.reshape(N,N,4)[::-1,:,3].copy();bpy.data.images.remove(image)
    vs=[];polys=[]
    for o in meshes:
        off=len(vs);vs.extend(o.matrix_world@v.co for v in o.data.vertices);polys.extend(tuple(off+i for i in p.vertices) for p in o.data.polygons)
    bvh=BVHTree.FromPolygons(vs,polys,all_triangles=False)
    q=cam.matrix_world.to_quaternion();right=q@Vector((1,0,0));up=q@Vector((0,1,0));direction=q@Vector((0,0,-1))
    depth=np.full((N,N),-1e8,dtype=np.float32)
    ys,xs=np.nonzero(alpha>=8/255)
    for y,x in zip(ys,xs):
        start=cam.location+right*((float(x)+.5-N/2)/PPU)+up*((N/2-float(y)-.5)/PPU)
        hit,normal,index,distance=bvh.ray_cast(start,direction,200)
        if hit is None:
            hits=[]
            for dx,dy in ((-.33,-.33),(.33,-.33),(-.33,.33),(.33,.33)):
                hh,_,_,_=bvh.ray_cast(start+right*(dx/PPU)-up*(dy/PPU),direction,200)
                if hh is not None:hits.append(hh.x-hh.y+D*hh.z)
            if hits:depth[y,x]=max(hits)
        else:depth[y,x]=hit.x-hit.y+D*hit.z
    opaque=alpha>=.5;coverage=float(np.count_nonzero(opaque&(depth>-1e7))/max(1,np.count_nonzero(opaque)))
    assert coverage>.985,("depth coverage",coverage)
    return depth,coverage
records=[];rejected=[]
for spec in targets:
    local=[]
    try:
        meshes,mats,fit=load(spec)
        lo,hi=verts_bounds(meshes);extent=hi-lo
        N=max(256,int(math.ceil((max((extent[0]+extent[1])*50,(extent[0]+extent[1])*26+extent[2]*PPU*math.cos(EL))+100)/128))*128)
        assert N<=1536
        for angle in (0,90,180,270):
            for o in meshes:o.matrix_world=Matrix.Rotation(math.radians(-angle),4,"Z")
            bpy.context.view_layer.update()
            low,high=verts_bounds(meshes);center=Vector(((low+high)/2).tolist())
            s,cam=scene_setup(center,N);origin=screen(s,cam,(0,0,0),N)
            delta=[((screen(s,cam,p,N)-origin)/2).tolist() for p in [(1,0,0),(0,-1,0)]]
            assert np.allclose(delta,[[25,13],[-25,13]],atol=.015),delta
            stem=spec["id"]+"_r"+str(angle//90)
            f=OUT/(stem+"_raw.png");s.render.filepath=str(f.resolve());bpy.ops.render.render(write_still=True)
            depth,coverage=depth_map(meshes,cam,N,f);np.savez_compressed(OUT/(stem+"_raw_depth.npz"),depth=depth)
            local.append({"id":spec["id"],"rotation":angle//90,"source":spec["source"],"source_sha256":sources[spec["source"]]["sha256"],"kind":spec["kind"],"target_min":spec["min"],"target_max":spec["max"],"fit_scale":fit,"materials":mats,"raw":f.name,"raw_depth":stem+"_raw_depth.npz","origin_2x":origin.tolist(),"projection":delta,"opaque_depth_coverage":coverage,"mesh_faces":sum(len(o.data.polygons) for o in meshes)})
            # Preserve mesh objects but remove lighting/camera before next orientation.
            for o in list(bpy.context.scene.objects):
                if o.type in ("CAMERA","LIGHT"):bpy.data.objects.remove(o,do_unlink=True)
        records.extend(local);print("EXTRACTED_FOUR",spec["id"],min(r["opaque_depth_coverage"] for r in local),flush=True)
    except Exception as e:
        traceback.print_exc();rejected.append({"id":spec["id"],"reason":str(e)})
    (OUT/"raw.json").write_text(json.dumps({"records":records,"rejected":rejected},indent=2))
(OUT/"raw.json").write_text(json.dumps({"records":records,"rejected":rejected},indent=2))
