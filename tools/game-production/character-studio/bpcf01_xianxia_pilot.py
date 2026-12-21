"""XCP01: artist-base male cultivator mesh and garment blockout, NOT approved art."""
import bpy, math, json, sys, hashlib
from pathlib import Path
from mathutils import Vector
bundle,out=map(lambda x:Path(x).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
choices=[]
for f in sorted(bundle.rglob("*.blend")):
    with bpy.data.libraries.load(str(f),link=False) as (src,dst):
        choices.extend((f,n) for n in src.collections if n.lower().startswith("body male") and "stylized" in n.lower() and "primit" not in n.lower())
assert choices,"No finished artist male collection"
f,name=sorted(choices,key=lambda x:(len(x[1]),str(x[0]),x[1]))[0]
r={"status":"BLOCKOUT_PENDING_VISUAL","source_collection":name,"source_blend_sha256":sha(f),"source":"Blender Studio Human Base Meshes v1.2.0 CC0","landmark":"estimated chin, not verified","master_approved":False,"runtime_activation":False,"animation":"NOT_AUTHORED","variants":[]}
def save():(out/"receipt.json").write_text(json.dumps(r,indent=2))
save()
def mat(name,col,rough=.55,metal=0):
    m=bpy.data.materials.new(name);m.use_nodes=True
    bs=m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value=(*col,1)
    bs.inputs["Roughness"].default_value=rough
    bs.inputs["Metallic"].default_value=metal
    return m
def mesh(name,verts,faces,m,thick=0):
    d=bpy.data.meshes.new(name);d.from_pydata(verts,[],faces);d.update()
    o=bpy.data.objects.new(name,d);bpy.context.scene.collection.objects.link(o);d.materials.append(m)
    for p in d.polygons:p.use_smooth=True
    if thick:
        mod=o.modifiers.new("Cloth thickness","SOLIDIFY");mod.thickness=thick
    return o
def aim(o,t):o.rotation_euler=(Vector(t)-o.location).to_track_quat("-Z","Y").to_euler()
for ratio in (5.5,6.5,7.5):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    with bpy.data.libraries.load(str(f),link=False) as (src,dst):dst.collections=[name]
    coll=dst.collections[0];sc=bpy.context.scene;sc.collection.children.link(coll)
    bpy.context.view_layer.update()
    srcs=[o for o in coll.all_objects if o.type=="MESH" and not o.hide_render]
    assert srcs
    body=max(srcs,key=lambda o:len(o.data.vertices))
    dep=bpy.context.evaluated_depsgraph_get();ev=body.evaluated_get(dep)
    pts=[ev.matrix_world@v.co for v in ev.data.vertices]
    lo=Vector([min(v[i] for v in pts) for i in range(3)])
    hi=Vector([max(v[i] for v in pts) for i in range(3)])
    h=hi.z-lo.z;assert h>0
    cx=(hi.x+lo.x)/2;cy=(hi.y+lo.y)/2
    def norm(v):return Vector(((v.x-cx)/h,(v.y-cy)/h,(v.z-lo.z)/h))
    vv=[norm(v) for v in pts]
    necks=[]
    for i in range(77,92):
        z=i/100;row=[v for v in vv if abs(v.z-z)<.008 and abs(v.x)<.19]
        if len(row)>16:necks.append((max(v.x for v in row)-min(v.x for v in row),z))
    assert necks,"No neck landmark"
    neck=min(necks)[1];chin=min(.91,max(.76,neck+.025));target=1-1/ratio
    def deform(v):
        z=v.z
        # Isotropic head scaling, lower body vertical proportion adjustment.
        s=(1-target)/(1-chin) if z>=chin else 1
        return Vector((v.x*s,v.y*s,z*target/chin if z<chin else target+(z-chin)*s))
    skin=mat("Warm skin",(.53,.32,.22),.63)
    ivory=mat("Ivory silk",(.73,.79,.75),.48)
    teal=mat("Jade outer robe",(.045,.23,.25),.45)
    deep=mat("Ink blue cloth",(.018,.043,.06),.65)
    gold=mat("Antique brass",(.48,.30,.095),.33,.58)
    black=mat("Ink hair",(.014,.012,.018),.38)
    # Derive real anatomical surface meshes; original artist mesh remains in source collection.
    extracted=[]
    for srcob in srcs:
        e=srcob.evaluated_get(dep)
        coords=[norm(e.matrix_world@v.co) for v in e.data.vertices]
        polys=[tuple(p.vertices) for p in e.data.polygons]
        extracted.append((srcob,coords,polys,[m for m in e.data.materials],[p.material_index for p in e.data.polygons]))
    for srcob,coords,polys,mats,indices in extracted:
        ob=mesh("Derived "+srcob.name,[deform(v) for v in coords],polys,skin)
        if srcob!=body and mats:
            ob.data.materials.clear()
            for m in mats:ob.data.materials.append(m or skin)
            for p,i in zip(ob.data.polygons,indices):p.material_index=min(i,len(mats)-1)
        if srcob==body:bodyv=coords;bodyfaces=polys
        srcob.hide_render=True;srcob.hide_set(True)
    arm=max(abs(v.x) for v in bodyv)
    normals=[Vector((0,0,0)) for _ in bodyv]
    for face in bodyfaces:
        if len(face)<3:continue
        n=(bodyv[face[1]]-bodyv[face[0]]).cross(bodyv[face[2]]-bodyv[face[0]])
        for idx in face:normals[idx]+=n
    def fitted(label,m,pred,offset):
        verts=[];remap={};faces=[]
        for face in bodyfaces:
            c=sum((bodyv[i] for i in face),Vector((0,0,0)))/len(face)
            if not pred(c):continue
            row=[]
            for i in face:
                if i not in remap:
                    remap[i]=len(verts);verts.append(deform(bodyv[i]+normals[i].normalized()*offset))
                row.append(remap[i])
            faces.append(row)
        assert faces,label
        return mesh(label,verts,faces,m,.004)
    fitted("01 Inner robe and trousers",deep,lambda v:.035<v.z<neck-.015 and abs(v.x)<arm*.85,.012)
    fitted("02 Ivory upper robe",ivory,lambda v:.43<v.z<neck-.035 and abs(v.x)<arm*.83,.024)
    fitted("03 Jade shoulders and sleeves",teal,lambda v:.47<v.z<neck-.025 and arm*.28<abs(v.x)<arm*.79,.036)
    fitted("04 Footwear",deep,lambda v:v.z<.09,.012)
    def drape(label,m,start,end,w,d,opening):
        verts=[];faces=[];rows=12;cols=48
        for i in range(rows+1):
            t=i/rows
            for j in range(cols+1):
                a=opening+(2*math.pi-2*opening)*j/cols
                fold=1+.085*t*math.cos(a*7+.8*t)+.03*t*math.sin(a*13)
                verts.append(deform(Vector((math.sin(a)*w*(.64+.36*t)*fold,-math.cos(a)*d*(.72+.28*t)*fold,start+(end-start)*t+.018*t*math.cos(a*3)))))
        for i in range(rows):
            for j in range(cols):
                k=i*(cols+1)+j;faces.append((k,k+1,k+cols+2,k+cols+1))
        return mesh(label,verts,faces,m,.009)
    drape("05 Ivory inner skirt",ivory,.53,.12,.20,.14,.18)
    drape("06 Split jade outer robe",teal,.52,.21,.23,.16,.66)
    drape("07 Sash",gold,.53,.49,.19,.145,.005)
    hp=[v for v in bodyv if v.z>chin+.055 and abs(v.x)<.2]
    assert hp
    hx=(min(v.x for v in hp)+max(v.x for v in hp))/2;hy=(min(v.y for v in hp)+max(v.y for v in hp))/2
    rx=(max(v.x for v in hp)-min(v.x for v in hp))/2;ry=(max(v.y for v in hp)-min(v.y for v in hp))/2
    verts=[];faces=[];nr=16;nc=48
    for i in range(nr+1):
        for j in range(nc+1):
            a=2*math.pi*j/nc;t=i/nr;theta=t*(1.36+.38*(1-math.cos(a))/2)
            verts.append(deform(Vector((hx+(rx+.015)*math.sin(theta)*math.sin(a),hy-(ry+.015)*math.sin(theta)*math.cos(a),.905+.113*math.cos(theta)))))
    for i in range(nr):
        for j in range(nc):
            k=i*(nc+1)+j;faces.append((k,k+1,k+nc+2,k+nc+1))
    mesh("08 Crown hair",verts,faces,black,.008)
    for k in range(5):
        verts=[];faces=[]
        for i in range(15):
            t=i/14
            for j in range(9):
                s=j/8*2-1
                verts.append(deform(Vector((hx+(k-2)*rx*.29*(1+.3*t)+s*rx*.34*(1-.8*t),hy+ry+.018+.04*t+.011*(1-s*s),.945-.31*t+.012*math.sin(t*math.pi)*(k-2)))))
        for i in range(14):
            for j in range(8):
                k0=i*9+j;faces.append((k0,k0+1,k0+10,k0+9))
        mesh("09 Back hair lock %d"%k,verts,faces,black,.008)
    weapon=mesh("10 Separate jian - unbound",[(0,0,0),(.015,.004,.12),(0,0,.52),(-.015,.004,.12),(.015,-.004,.12),(-.015,-.004,.12)],[(0,1,2,3),(0,5,2,4),(1,4,2),(3,2,5)],mat("Jian steel",(.54,.66,.70),.24,.75))
    weapon.hide_render=True;weapon.location=(.8,0,0)
    sc.render.engine="CYCLES";sc.cycles.device="CPU";sc.cycles.samples=24;sc.cycles.use_denoising=False
    sc.cycles.use_adaptive_sampling=True;sc.cycles.adaptive_threshold=.045
    sc.render.threads_mode="FIXED";sc.render.threads=4
    sc.render.resolution_x=512;sc.render.resolution_y=640;sc.render.resolution_percentage=100
    sc.render.film_transparent=True;sc.render.image_settings.file_format="PNG";sc.render.image_settings.color_mode="RGBA"
    sc.view_settings.view_transform="AgX"
    sc.world=bpy.data.worlds.new("XCP01 neutral studio");sc.world.use_nodes=True;sc.world.node_tree.nodes["Background"].inputs[1].default_value=.35
    cd=bpy.data.cameras.new("Fixed game angle");cam=bpy.data.objects.new(cd.name,cd);sc.collection.objects.link(cam);sc.camera=cam;cd.type="ORTHO";cd.ortho_scale=1.32
    for label,pos,power,size in [("Key",(-1,-2,2),45,1.25),("Fill",(1,-1,1),22,1.4),("Rim",(.2,1,1.6),34,.9)]:
        ld=bpy.data.lights.new(label,"AREA");ld.energy=power;ld.shape="DISK";ld.size=size
        lamp=bpy.data.objects.new(label,ld);sc.collection.objects.link(lamp);lamp.location=pos;aim(lamp,(0,0,.55))
    prefix="ratio_"+str(ratio).replace(".","_")
    rec={"ratio_target":ratio,"chin_estimate":chin,"source_vertices":len(bodyv),"source_faces":len(bodyfaces),"modules":[o.name for o in sc.objects if o.name[:2].isdigit()],"renders":[]}
    for label,angle,elev in [("game",45,31.3),("reverse",225,31.3),("front",0,0)]:
        a=math.radians(angle);e=math.radians(elev);target=Vector((0,0,.52))
        cam.location=target+Vector((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e)))*3;aim(cam,target)
        p=out/(prefix+"_"+label+".png");sc.render.filepath=str(p);bpy.ops.render.render(write_still=True)
        assert p.stat().st_size>1000;rec["renders"].append({"file":p.name,"sha256":sha(p)})
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.file.pack_all();p=out/(prefix+".blend");bpy.ops.wm.save_as_mainfile(filepath=str(p))
    rec["blend_sha256"]=sha(p);r["variants"].append(rec);save()
r["status"]="RENDERED_BLOCKOUT_PENDING_VISUAL";save()
