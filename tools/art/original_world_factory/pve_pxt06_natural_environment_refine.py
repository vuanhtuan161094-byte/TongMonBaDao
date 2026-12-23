"""NE R2: targeted fixes using the exact saved R1 library; no regeneration."""
import bpy, math, json, hashlib, sys, shutil
from pathlib import Path
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
from mathutils.noise import noise as n3
D=Path(__file__).resolve().parent
sys.path.insert(0,str(D))
from professional_blender_craft import noise,mix,bump,mathnode,ramp
argv=sys.argv[sys.argv.index("--")+1:]
src,old,out=map(lambda s:Path(s).resolve(),argv[:3])
iso=len(argv)>3 and argv[3]=="isometric"
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with open(p,"rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
assert sha(src)=="0f20981ade85260444efbc9299f1f8bfd78b3b764be9712ea02fa221df610554"
rows=json.loads((old/"review_receipt.json").read_text())
lib=json.loads((old/"library_receipt.json").read_text())
for row in rows:
    for f,d in row["files"].items():assert sha(old/f)==d
bpy.ops.wm.open_mainfile(filepath=str(src))
def activate(id):
    s=bpy.data.scenes[id];bpy.context.window.scene=s;bpy.context.view_layer.update();return s
def obj(s,prefix):
    matches=[o for o in s.objects if o.name.startswith(prefix)];assert len(matches)==1,(s.name,prefix,[o.name for o in matches]);return matches[0]
def objects(s):return [o for o in s.objects if o.type=="MESH" and not o.name.startswith("REVIEW_GROUND")]
def bounds(s):
    bpy.context.view_layer.update()
    pts=[o.matrix_world@Vector(v) for o in objects(s) for v in o.bound_box]
    return Vector(tuple(min(v[i] for v in pts) for i in range(3))),Vector(tuple(max(v[i] for v in pts) for i in range(3)))
def floor(s):
    # Crucial: object lookup scoped to this scene, not global bpy.data.objects.
    o=obj(s,"REVIEW_GROUND");lo,hi=bounds(s);o.location.z=lo.z-.16
    bpy.context.view_layer.update()
    assert o.location.z<lo.z-.10
    return float(o.location.z)
def smooth(a,b,x):
    t=max(0,min(1,(x-a)/(b-a)));return t*t*(3-2*t)
def attr(t,name):
    n=t.nodes.new("ShaderNodeAttribute");n.attribute_name=name;return n.outputs["Fac"]
def remap(t,q,a,b):
    n=t.nodes.new("ShaderNodeMapRange");n.clamp=True;n.interpolation_type="SMOOTHSTEP";n.inputs["From Min"].default_value=a;n.inputs["From Max"].default_value=b;t.links.new(q,n.inputs["Value"]);return n.outputs[0]
def scaled(t,p,v):
    n=t.nodes.new("ShaderNodeVectorMath");n.operation="MULTIPLY";t.links.new(p,n.inputs[0]);n.inputs[1].default_value=v;return n.outputs[0]
def material(o):
    m=o.data.materials[0];assert m and m.use_nodes
    # Per-object copy keeps all original/source and other-scene graphs intact.
    o.material_slots[0].link="OBJECT";o.material_slots[0].material=m.copy();m=o.material_slots[0].material
    t=m.node_tree;b=next(n for n in t.nodes if n.type=="BSDF_PRINCIPLED");return t,b
def get(b,key):
    s=b.inputs[key]
    return s.links[0].from_socket if s.is_linked else (tuple(s.default_value) if hasattr(s.default_value,"__len__") else float(s.default_value))
def assign(t,s,v):
    if isinstance(v,(int,float,tuple,list)):s.default_value=v
    else:t.links.new(v,s)
def mult(t,a,b,f=1.):
    n=t.nodes.new("ShaderNodeMixRGB");n.blend_type="MULTIPLY";assign(t,n.inputs[0],f);assign(t,n.inputs[1],a);assign(t,n.inputs[2],b);return n.outputs[0]
def geometry(o):
    o.data=o.data.copy();return o.data
def point(s,name,loc,power,color,radius):
    d=bpy.data.lights.new(name,"AREA");d.energy=power;d.color=color;d.shape="DISK";d.size=radius
    o=bpy.data.objects.new(name,d);s.collection.objects.link(o);o.location=loc;o.rotation_euler=(Vector((0,0,0))-o.location).to_track_quat("-Z","Y").to_euler()
def bank(o,cave=False):
    t,b=material(o);pos=t.nodes.new("ShaderNodeNewGeometry").outputs["Position"]
    base=get(b,"Base Color");broad,_=noise(t,pos,.72,3);fine,_=noise(t,pos,3.1,3)
    green=ramp(t,broad,[(.13,(.28,.42,.13,1)),(.50,(.45,.63,.23,1)),(.85,(.78,.85,.46,1))])
    weight=mathnode(t,"SUBTRACT",1.,attr(t,"Bank"))
    if cave:
        col=mult(t,base,(.72,.76,.62,1),.55)
    else:
        tint=mult(t,base,green,.80);col=mix(t,base,tint,weight)
        col=mix(t,col,mult(t,base,(.54,.66,.58,1)),mathnode(t,"MULTIPLY",attr(t,"Wet"),.65))
    t.links.new(col,b.inputs["Base Color"])
    oldnormal=get(b,"Normal")
    bump(t,b,fine,.22,.048,oldnormal if not isinstance(oldnormal,tuple) else None)
def water(o,fall=False):
    t,b=material(o);p=t.nodes.new("ShaderNodeNewGeometry").outputs["Position"]
    # Longitudinal, nonuniform capillary patterns instead of a smooth blue fill.
    a,_=noise(t,scaled(t,p,(3.4,1.10,.28) if fall else (1.3,.55,1.)),4.6,3)
    c,_=noise(t,scaled(t,p,(8.,2.3,.55) if fall else (.61,2.25,1.)),6.0,2)
    q=mathnode(t,"ADD",mathnode(t,"MULTIPLY",a,.63),mathnode(t,"MULTIPLY",c,.37))
    color=get(b,"Base Color");shade=ramp(t,q,[(.18,(.44,.66,.65,1)),(.52,(.83,.94,.90,1)),(.83,(1,1,1,1))])
    color=mult(t,color,shade,.85)
    crest=remap(t,q,.64,.79)
    strength=.60 if fall else .34
    color=mix(t,color,(.81,.92,.91,1),mathnode(t,"MULTIPLY",crest,strength))
    t.links.new(color,b.inputs["Base Color"])
    rr=ramp(t,q,[(.18,(.09,.09,.09,1)),(.83,(.27,.27,.27,1))])
    t.links.new(rr,b.inputs["Roughness"]);b.inputs["Coat Weight"].default_value=.56
    bump(t,b,q,.48,.085 if fall else .045)
    b.inputs["Transmission Weight"].default_value=.12 if fall else .45
def ne02(s):
    o=obj(s,"EM01 Flagstones");t,b=material(o);p=t.nodes.new("ShaderNodeNewGeometry").outputs["Position"]
    n,_=noise(t,p,.53,3);fine,_=noise(t,p,4.2,3)
    mask=remap(t,mathnode(t,"ADD",mathnode(t,"MULTIPLY",n,.84),mathnode(t,"MULTIPLY",fine,.16)),.50,.64)
    t.links.new(mult(t,get(b,"Base Color"),(.45,.51,.56,1),mask),b.inputs["Base Color"])
    t.links.new(mix(t,(.39,.39,.39,1),(.035,.035,.035,1),mask),b.inputs["Roughness"])
    b.inputs["Coat Weight"].default_value=.65;b.inputs["Coat Roughness"].default_value=.06
    # Broad reflection source at specular angle for the existing orthographic camera.
    point(s,"NE02 reflected overcast opening",(-5.5,7.0,8.0),2300,(.79,.88,1),6.5)
def ne03(s):
    shell=obj(s,"NE continuous irregular cave shell");me=geometry(shell)
    ns,na=94,64;off=(ns+1)*(na+1);assert len(me.vertices)==2*off
    for v in me.vertices:
        idx=v.index%off; j,i=divmod(idx,na+1);a=math.pi*i/na;y=v.co.y
        # Sink both wall feet into the actual floor; retain the interior radius elsewhere.
        v.co.z-=.42*(abs(math.cos(a))**12)
        if v.index>=off:
            # Asymmetric outer limestone masses, not a smooth constant-thickness pipe.
            f=math.sin(a)*(.28+.22*math.sin(y*1.1+a*4)+.20*math.sin(y*2.6-a*5))
            v.co.z+=max(0,f)*1.4
            v.co.x+=math.cos(a)*(.30+.22*math.sin(y*1.2+a*3))*math.sin(a*.5)
    me.update()
    # Close the far opening with a solid irregular rock plug, independently of review backdrop.
    verts=[tuple(me.vertices[ns*(na+1)+i].co) for i in range(na+1)]
    verts.append((sum(v[0] for v in verts)/len(verts),7.70,-.52))
    # A fan follows the exact end contour, closes tunnel, extends below floor.
    rim=[(x,y+.11,z) for x,y,z in verts[:-1]]
    center=(sum(v[0] for v in rim)/len(rim),7.73,.08)
    vv=rim+[center,(rim[0][0],7.61,-.65),(rim[-1][0],7.61,-.65)]
    ci=len(rim);fs=[(i,i+1,ci) for i in range(len(rim)-1)]+[(0,ci,ci+1),(len(rim)-1,ci+2,ci),(ci,ci+2,ci+1)]
    cap=bpy.data.meshes.new("NE R2 sealed rear chamber");cap.from_pydata(vv,[],fs);cap.update();cap.materials.append(me.materials[0]);ob=bpy.data.objects.new("NE R2 rock rear chamber",cap);s.collection.objects.link(ob)
    for p in cap.polygons:p.use_smooth=True
    bank(obj(s,"NE cave floor"),True)
    # Interior floor and wall must be readable, without pretending a white exit exists.
    point(s,"NE03 interior bounced light",(0,-2.7,2.05),380,(.77,.84,1),2.2)
    point(s,"NE03 far chamber reflected light",(-1,3.2,2.15),210,(.72,.88,.91),1.4)
def ne04(s):
    bank(obj(s,"NE shared river bed"))
    water(obj(s,"NE river surface"))
def ne05(s):
    bed=obj(s,"NE carved stepped escarpment");me=geometry(bed)
    fall=obj(s,"NE continuous waterfall curtain");water(fall,True)
    # Read exact authored curtain cross-sections, derive an under-surface envelope.
    n,m=72,38;assert len(fall.data.vertices)==(n+1)*(m+1)
    stations=[]
    for j in range(n+1):
        vs=[fall.data.vertices[j*(m+1)+i].co for i in range(m+1)]
        stations.append((sum(v.y for v in vs)/len(vs),min(v.z for v in vs),min(v.x for v in vs),max(v.x for v in vs)))
    stations.sort()
    def section(y):
        for a,b in zip(stations,stations[1:]):
            if a[0]<=y<=b[0]:
                t=(y-a[0])/max(1e-8,b[0]-a[0]);return tuple(a[i]*(1-t)+b[i]*t for i in (1,2,3))
        return None
    for v in me.vertices:
        x,y,z=v.co;sec=section(y)
        if sec:
            zz,x0,x1=sec;c=(x0+x1)*.5;hw=(x1-x0)*.5
            weight=1-smooth(hw*.92,hw+.48,abs(x-c))
            v.co.z-=max(0,z-(zz-.085))*weight
        elif y>1.42:
            c=.28*math.sin(y*.64);hw=1.05+.17*math.sin(y*.74)
            weight=1-smooth(hw*.90,hw+.40,abs(x-c));v.co.z-=max(0,z-2.52)*weight
    me.update()
    bank(bed);water(obj(s,"NE upper water channel"));water(obj(s,"NE lower plunge pool"))
def dry_ground(s):
    return next(o for o in objects(s) if o.name.startswith("EM02") and ("dry ground" in o.name.lower() or "static color" in o.name.lower()))
def snow_iso(s):
    ground=dry_ground(s)
    for o in objects(s):
        if not (o==ground or o.name.startswith(("EM02","EM03","Retained rock"))):continue
        me=geometry(o)
        if o==ground:
            pts=[o.matrix_world@v.co for v in me.vertices]
            x0,x1=min(v.x for v in pts),max(v.x for v in pts);y0,y1=min(v.y for v in pts),max(v.y for v in pts)
            # Source EM02 rect [-69,-7,-43,16]; west gate and roads from JX3D paths.ts.
            routes=[(2.6,[(-79,6),(-67,6),(-57,6),(-44.5,5.9),(-34,6)]),(2,[(-49,-13),(-54,-5),(-57,6)]),(2.05,[(-57,6),(-47.4,12),(-44.4,18)]),(1.45,[(-43.5,0),(-43.4,3.8),(-41,5.8)])]
            vals=[]
            for p in pts:
                x=-69+26*(p.x-x0)/(x1-x0);z=16-23*(p.y-y0)/(y1-y0);wear=0.
                for half,line in routes:
                    for (ax,az),(bx,bz) in zip(line,line[1:]):
                        dx,dz=bx-ax,bz-az;t=max(0,min(1,((x-ax)*dx+(z-az)*dz)/(dx*dx+dz*dz)))
                        wear=max(wear,1-smooth(half*.58,half*1.18,math.hypot(x-ax-t*dx,z-az-t*dz)))
                vals.append(wear)
            at=me.attributes.new(name="NETravelWear",type="FLOAT",domain="POINT");at.data.foreach_set("value",vals)
        changed=0
        for i,orig in enumerate(list(me.materials)):
            if not orig or not orig.use_nodes:continue
            m=orig.copy();me.materials[i]=m;t=m.node_tree
            b=next((n for n in t.nodes if n.type=="BSDF_PRINCIPLED"),None)
            if not b or not b.inputs["Base Color"].is_linked:continue
            last=b.inputs["Base Color"].links[0].from_node
            if last.type!="MIX_RGB" or not last.inputs[0].is_linked:continue
            oldmask=last.inputs[0].links[0].from_socket
            pos=t.nodes.new("ShaderNodeNewGeometry").outputs["Position"]
            coarse,_=noise(t,pos,.48,3);fine,_=noise(t,pos,2.4,3)
            q=mathnode(t,"ADD",mathnode(t,"MULTIPLY",coarse,.74),mathnode(t,"MULTIPLY",fine,.26))
            mask=mathnode(t,"MULTIPLY",oldmask,remap(t,q,.43,.65))
            if o==ground:mask=mathnode(t,"MULTIPLY",mask,mathnode(t,"SUBTRACT",1.,mathnode(t,"MULTIPLY",attr(t,"NETravelWear"),.96)))
            else:mask=mathnode(t,"MULTIPLY",mask,.46)
            t.links.new(mask,last.inputs[0]);changed+=1
            if b.inputs["Roughness"].is_linked:
                rr=b.inputs["Roughness"].links[0].from_node
                if rr.type=="MIX_RGB":t.links.new(mask,rr.inputs[0])
        if o==ground:assert changed,"snow mix not found"
def new_mesh(s,name,vs,fs,mat):
    me=bpy.data.meshes.new(name);me.from_pydata(vs,[],fs);me.update();me.materials.append(mat)
    o=bpy.data.objects.new(name,me);s.collection.objects.link(o)
    for p in me.polygons:p.use_smooth=True
    return o
def cliff_iso(s):
    shell=obj(s,"NE continuous irregular cave shell");rockmat=shell.data.materials[0]
    for o in list(s.objects):
        if o.name.startswith(("NE continuous irregular cave shell","NE cave floor","NE mineral dripstone","NE small seep pool","NE03 interior review camera","Cave cool bounce","Cave reflected pool")):bpy.data.objects.remove(o,do_unlink=True)
    # Retain exact EM02 geometry, restore the dry shader input saved by R1 snow mix.
    src=dry_ground(bpy.data.scenes["NE01"])
    ground=bpy.data.objects.new("NE03 retained dry EM02 ground",src.data.copy());s.collection.objects.link(ground)
    ground.matrix_world=Matrix.Translation(Vector((-1.0,0,0)))@Matrix.Rotation(math.pi/2,4,"Z")@src.matrix_world
    for i,orig in enumerate(list(ground.data.materials)):
        if not orig or not orig.use_nodes:continue
        m=orig.copy();ground.data.materials[i]=m;t=m.node_tree;b=next((n for n in t.nodes if n.type=="BSDF_PRINCIPLED"),None)
        if not b:continue
        for key in ("Base Color","Roughness"):
            sock=b.inputs[key]
            if not sock.is_linked:continue
            n=sock.links[0].from_node
            if n.type!="MIX_RGB":continue
            inp=n.inputs[1]
            if inp.is_linked:t.links.new(inp.links[0].from_socket,sock)
            else:
                val=tuple(inp.default_value);t.links.remove(sock.links[0]);sock.default_value=val if key=="Base Color" else val[0]
    bpy.context.view_layer.update()
    tree=BVHTree.FromPolygons([ground.matrix_world@v.co for v in ground.data.vertices],[tuple(p.vertices) for p in ground.data.polygons])
    def hz(x,y):
        hit,_,_,_=tree.ray_cast(Vector((x,y,60)),Vector((0,0,-1)),100)
        return hit.z if hit is not None else 0.
    z0=hz(0,-4.2);N,R,B=64,18,24;vs=[];fs=[]
    # Broad asymmetrical escarpment, recessed portal. No traversable interior geometry.
    def front(a,t):
        u,v=math.cos(a),math.sin(a);inner=(1.33*u-.09,-4.25+.15*v,z0-.18+(2.27+.18*math.cos(a*3))*v)
        outline=1+.11*math.sin(a*3.4+.4)+.06*math.sin(a*8.1)
        outer=(5.4*u*outline+.43*v,-3.25+1.0*v+.35*u,z0-.35+(4.65+1.05*math.cos(a*1.7-.2)+.44*math.sin(a*5.2))*v)
        x,y,z=[(1-t)*inner[k]+t*outer[k] for k in range(3)]
        return (x,y+math.sin(math.pi*t)*(.38*n3(Vector((x*.75,t*3.1,z*.54)))+.20*math.sin(z*6.4+x*.62)),z+.21*math.sin(math.pi*t)*n3(Vector((x*.8,y,z*1.2))))
    for j in range(R+1):
        for i in range(N+1):vs.append(front(math.pi*i/N,j/R))
    for j in range(1,B+1):
        t=j/B
        for i in range(N+1):
            a=math.pi*i/N;x,y,z=front(a,1)
            vs.append((x*(1-.54*t)+.85*math.sin(t*2.6)*math.sin(a),y+7.7*t,z0-.35+(z-z0+.35)*(1-t**1.65)+.60*n3(Vector((math.cos(a)*2,t*2.8,math.sin(a)*2)))*math.sin(math.pi*t)*math.sin(a)))
    for j in range(R+B):
        for i in range(N):
            a=j*(N+1)+i;fs.append((a,a+N+1,a+N+2,a+1))
    end=(R+B)*(N+1);fs.append(tuple(end+i for i in reversed(range(N+1))))
    new_mesh(s,"NE03 exterior escarpment",vs,fs,rockmat)
    dark=bpy.data.materials.new("NE03 portal shadow rock");dark.use_nodes=True;bs=dark.node_tree.nodes.get("Principled BSDF");bs.inputs["Base Color"].default_value=(.022,.029,.027,1);bs.inputs["Roughness"].default_value=.94
    vv=[];ff=[]
    for layer in (0,1):
        for i in range(N+1):
            x,y,z=front(math.pi*i/N,0);vv.append((x*(1-.10*layer),y+1.25*layer,z))
    for i in range(N):ff.append((i,i+1,i+N+2,i+N+1))
    ff.append(tuple(N+1+i for i in range(N+1)))
    recess=new_mesh(s,"NE03 short portal reveal",vv,ff,rockmat);recess.data.materials.append(dark);recess.data.polygons[-1].material_index=1
    for i,o in enumerate([q for q in objects(s) if q.name.startswith("Retained rock")]):
        x,y=[(-3.6,-3.9),(3.5,-3.5),(-4.6,-1.8),(4.7,-.6),(-2.6,-3.45),(2.6,-3.35)][i%6];o.location.x=x;o.location.y=y
        bpy.context.view_layer.update();o.location.z+=hz(x,y)-.16-min((o.matrix_world@Vector(v)).z for v in o.bound_box)
    for i,o in enumerate([q for q in objects(s) if q.name.startswith("Retained fern")]):
        x,y=[(-3.25,-5.15),(3.05,-4.95),(-4.4,-3.9)][i%3];o.location.x=x;o.location.y=y
        bpy.context.view_layer.update();o.location.z+=hz(x,y)-min((o.matrix_world@Vector(v)).z for v in o.bound_box)
    lo,hi=bounds(s);c=(lo+hi)/2;cam=s.camera;el=math.asin(26/50);d=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
    cam.location=c+d*max(35,max(hi-lo)*3);cam.rotation_euler=(c-cam.location).to_track_quat("-Z","Y").to_euler()
    right=cam.rotation_euler.to_matrix()@Vector((1,0,0));up=cam.rotation_euler.to_matrix()@Vector((0,1,0))
    corners=[Vector((x,y,z))-c for x in (lo.x,hi.x) for y in (lo.y,hi.y) for z in (lo.z,hi.z)]
    cam.data.ortho_scale=1.12*max(2*max(abs(v.dot(right)) for v in corners),2*max(abs(v.dot(up)) for v in corners)*1280/720)

def render(s,name):
    target=out/name;s.render.filepath=str(target);bpy.ops.render.render(write_still=True);assert target.is_file() and target.stat().st_size>1000;return sha(target)
if iso:
    for id in ("NE02","NE04","NE05"):
        shutil.copy2(old/(id+".png"),out/(id+".png"))
        next(r for r in rows if r["id"]==id).update({"revision":"NE_R1_UNCHANGED","status":"HOLD_UNAPPROVED","rendered_this_run":False})
    for id,fn in (("NE03",cliff_iso),("NE01",snow_iso)):
        s=activate(id);fn(s);fz=floor(s);obs=objects(s)
        for o in obs:o.data.calc_loop_triangles()
        lo,hi=bounds(s)
        row=next(r for r in rows if r["id"]==id)
        row.update({"revision":"NE_ISOMETRIC_R3","status":"CANDIDATE_REVIEW","rendered_this_run":True,"files":{id+".png":render(s,id+".png")},"purpose":"patchy snow and retained travel lane" if id=="NE01" else "exterior mountain and short cave portal; no interior level","bounds":[list(lo),list(hi)],"triangles":sum(len(o.data.loop_triangles) for o in obs),"mesh_objects":len(obs),"review_floor_z":fz})
        (out/"review_receipt.json").write_text(json.dumps(rows,indent=2))
    activate("NE01");bpy.ops.file.pack_all();blend=out/"NE_shared.blend";bpy.ops.wm.save_as_mainfile(filepath=str(blend))
    lib.update({"sha256":sha(blend),"parent_blend_sha256":sha(src),"revision":"NE_ISOMETRIC_R3","rendered_scenes":["NE01","NE03"],"reused_images":["NE02","NE04","NE05"],"hold_scenes":["NE02","NE04","NE05"],"interior_review":False,"canonical_activation":False})
    (out/"library_receipt.json").write_text(json.dumps(lib,indent=2))
else:
    shutil.copy2(old/"NE01.png",out/"NE01.png")
    changes={"NE02":["scene-local review floor","stronger wet-patch reflectance and overhead reflection"],"NE03":["scene-local review floor","buried wall feet","irregular exterior mass and closed rear chamber","readable interior lighting"],"NE04":["scene-local review floor","directional capillary water detail","green bank pigment retaining PBR"],"NE05":["scene-local review floor","terrain clearance from actual fall and upper-channel sections","directional water and bank material"]}
    for id,fn in (("NE02",ne02),("NE03",ne03),("NE04",ne04),("NE05",ne05)):
        s=activate(id);fn(s);fz=floor(s)
        row=next(r for r in rows if r["id"]==id)
        cam=s.camera
        files={id+".png":render(s,id+".png")}
        if id=="NE03":
            s.camera=obj(s,"NE03 interior review camera");files["NE03_interior.png"]=render(s,"NE03_interior.png");s.camera=cam
        obs=objects(s)
        for o in obs:o.data.calc_loop_triangles()
        lo,hi=bounds(s)
        row.update({"revision":"NE_R2_TARGETED","refinement":changes[id],"files":files,"bounds":[list(lo),list(hi)],"triangles":sum(len(o.data.loop_triangles) for o in obs),"mesh_objects":len(obs),"review_floor_z":fz})
        (out/"review_receipt.json").write_text(json.dumps(rows,indent=2))
    activate("NE01");bpy.ops.file.pack_all();blend=out/"NE_shared.blend";bpy.ops.wm.save_as_mainfile(filepath=str(blend))
    lib.update({"sha256":sha(blend),"parent_blend_sha256":sha(src),"revision":"NE_R2_TARGETED","rendered_scenes":["NE02","NE03","NE04","NE05"],"reused_images":["NE01"],"canonical_activation":False})
    (out/"library_receipt.json").write_text(json.dumps(lib,indent=2))
