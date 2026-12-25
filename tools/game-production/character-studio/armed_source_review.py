"""Existing Character Studio: research-only armed source audition, 10 candidates.
Uses original FBX/PSK meshes, skeletons, skin weights and textures. No runtime.
R2: source color and grasp refinement; three authored native-rig motion pilots.
No original game clips are claimed; no owner acceptance or release.
"""
import bpy, sys, pathlib, urllib.request, urllib.parse, hashlib, json, math, zipfile, subprocess, shutil, os, time
from concurrent.futures import ThreadPoolExecutor
from mathutils import Vector, Matrix
import numpy as np

actor,out_name,addon_dir=sys.argv[sys.argv.index("--")+1:]
MODE=os.environ.get("TMB_CAPTURE_MODE","final");assert MODE in ("final","fast","benchmark","transfer")
timing={};t_acquire=time.perf_counter()
OUT=pathlib.Path(out_name).resolve();OUT.mkdir(parents=True,exist_ok=True)
SRC=OUT.parent/("source-"+actor);SRC.mkdir(exist_ok=True)
entry=json.loads(pathlib.Path(__file__).with_name("armed_source_roster.json").read_text())[actor]
receipt={"actor":actor,"source":entry["repo"],"pin":entry["pin"],"weapon":entry["label"],
         "status":"INTAKE","rights":"research candidate only; no release clearance",
         "motion":"NO_NATIVE_ACTIONS_PROVEN","materials":[],"grips":[]}
def save():
    (OUT/"receipt.json").write_text(json.dumps(receipt,indent=2,ensure_ascii=False),encoding="utf-8")
def acquire(row):
    p=SRC/row["path"];p.parent.mkdir(parents=True,exist_ok=True)
    url="https://raw.githubusercontent.com/"+entry["repo"]+"/"+entry["pin"]+"/"+urllib.parse.quote(row["path"],safe="/")
    if p.is_file():raw=p.read_bytes()
    else:
        with urllib.request.urlopen(url,timeout=120) as response: raw=response.read()
    assert len(raw)==row["bytes"] and hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()==row["blob"],row["path"]
    p.write_bytes(raw);return {"path":row["path"],"sha256":hashlib.sha256(raw).hexdigest(),"bytes":len(raw),"git_blob":row["blob"]}
with ThreadPoolExecutor(max_workers=5) as pool: receipt["files"]=list(pool.map(acquire,entry["files"]))
timing["source_acquire_s"]=time.perf_counter()-t_acquire
save()
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
if entry["kind"]=="Wuwa":
    sys.path.insert(0,str(pathlib.Path(addon_dir)))
    wheel=next(pathlib.Path(addon_dir).glob("io_scene_psk_psa/wheels/*.whl"))
    wd=SRC/"wheel-unpacked"
    with zipfile.ZipFile(wheel) as z: z.extractall(wd)
    sys.path.insert(0,str(wd))
    import io_scene_psk_psa as addon
    addon.register()
    from psk_psa_py.psk.reader import read_psk_from_file
    from io_scene_psk_psa.psk.importer import PskImportOptions,import_psk
def import_source(path):
    old=set(bpy.data.objects)
    if path.suffix.lower()==".fbx":
        bpy.ops.import_scene.fbx(filepath=str(path),use_anim=False,use_image_search=True,automatic_bone_orientation=False,ignore_leaf_bones=False)
    else:
        psk=read_psk_from_file(str(path));opts=PskImportOptions();opts.bone_orientation="ORIGINAL";opts.scale=.01;opts.bone_length=1.0
        res=import_psk(psk,bpy.context,path.stem,opts)
        assert res.mesh_object
    return [o for o in bpy.data.objects if o not in old]
def normalized(s):return "".join(c for c in s.lower() if c.isalnum())
def mat_preview(mat,path):
    if not mat or not path or not path.exists():return False
    mat.use_nodes=True;nt=mat.node_tree;nt.nodes.clear()
    t=nt.nodes.new("ShaderNodeTexImage");t.image=bpy.data.images.load(str(path),check_existing=True)
    # Genshin diffuse alpha is a packed shader mask, not blanket opacity.
    # CHANNEL_PACKED preserves RGB independently; do not link Alpha.
    t.image.alpha_mode="CHANNEL_PACKED"
    bs=nt.nodes.new("ShaderNodeBsdfPrincipled")
    nt.links.new(t.outputs["Color"],bs.inputs["Base Color"])
    # Color fidelity: source RGB with restrained diffuse shaping, not additive overexposure.
    em=nt.nodes.new("ShaderNodeEmission");nt.links.new(t.outputs["Color"],em.inputs["Color"]);em.inputs["Strength"].default_value=.85
    mix=nt.nodes.new("ShaderNodeMixShader");mix.inputs[0].default_value=.30
    nt.links.new(em.outputs[0],mix.inputs[1]);nt.links.new(bs.outputs[0],mix.inputs[2])
    bs.inputs["Roughness"].default_value=.78;bs.inputs["Alpha"].default_value=1.0
    out=nt.nodes.new("ShaderNodeOutputMaterial");nt.links.new(mix.outputs[0],out.inputs["Surface"])
    receipt["materials"].append({"material":mat.name,"diffuse":str(path.relative_to(SRC)),"alpha":"OPAQUE_DIAGNOSTIC"})
    return True
def resolve_wuwa(mat,folder):
    meta=next((p for p in folder.glob("*.json") if normalized(p.stem)==normalized(mat.name)),None)
    if meta is None:meta=next((p for p in SRC.rglob("*.json") if normalized(p.stem)==normalized(mat.name.split(".")[0])),None)
    if meta is None:return None
    tex=json.loads(meta.read_text()).get("Textures",{})
    val=next((tex[k] for k in ("MainTex","PM_Diffuse","Diffuse","BaseColor","BaseColorTexture") if isinstance(tex.get(k),str)),None)
    if not val:val=next((v for v in tex.values() if isinstance(v,str) and v.split(".")[-1].endswith("_D")),None)
    return next((p for p in folder.glob("*.png") if val and p.name.lower()==(val.split(".")[-1]+".png").lower()),None) or next((p for p in SRC.rglob("*.png") if val and p.name.lower()==(val.split(".")[-1]+".png").lower()),None)
def materials(objs,folder,is_weapon=False):
    for o in objs:
        if o.type!="MESH":continue
        n=o.name.lower()
        # Hide nonphysical effect helper meshes, not skin/clothing.
        if "effectmesh" in n or "eyestar" in n:o.hide_render=True;continue
        for mat in o.data.materials:
            if mat is None:continue
            if entry["kind"]=="Wuwa" and "xingstar" in mat.name.lower():
                # Nonphysical eye/effect overlay; source texture not shipped in this repository.
                mat.use_nodes=True;nt=mat.node_tree;nt.nodes.clear();tr=nt.nodes.new("ShaderNodeBsdfTransparent");o0=nt.nodes.new("ShaderNodeOutputMaterial");nt.links.new(tr.outputs[0],o0.inputs["Surface"])
                receipt["materials"].append({"material":mat.name,"status":"UNAVAILABLE_EFFECT_OVERLAY_HIDDEN"});continue
            if entry["kind"]=="Wuwa":
                path=resolve_wuwa(mat,folder)
            elif is_weapon:
                path=next(iter(sorted(folder.glob("*_01_Tex_Diffuse.png"))),None)
                if path is None:path=next(iter(sorted(folder.glob("*Diffuse.png"))),None)
            else:
                k=mat.name.lower()
                kind="Hair" if "hair" in k else "Face" if any(t in k for t in ("face","eye","brow")) or n in ("brow","face_eye") else "Body"
                path=next(iter(sorted(folder.glob("*_Tex_"+kind+"_Diffuse.png"))),None)
            if not mat_preview(mat,path):
                receipt["materials"].append({"material":mat.name,"status":"UNRESOLVED_SOURCE_MATERIAL"})
    return [o for o in objs if o.type=="MESH" and not o.hide_render]
body_path=SRC/entry["body"];body=import_source(body_path)
arms=[o for o in body if o.type=="ARMATURE"];assert len(arms)==1
arm=arms[0];mesh=materials(body,body_path.parent)
weighted=[o for o in mesh if o.vertex_groups and any(m.type=="ARMATURE" for m in o.modifiers)]
assert weighted
receipt["bones"]=len(arm.data.bones)
receipt["bone_names"]=[b.name for b in arm.data.bones]
receipt["weighted_meshes"]=[{"name":o.name,"vertices":len(o.data.vertices),"groups":len(o.vertex_groups)} for o in weighted]
receipt["imported_actions"]=[a.name for a in bpy.data.actions]
bone_map={normalized(b.name):b for b in arm.pose.bones}
def bone(name):return bone_map.get(normalized("Bip001"+name))
def world(b):return arm.matrix_world@b.head
def points(objs):
    dg=bpy.context.evaluated_depsgraph_get()
    return [e.matrix_world@Vector(v) for o in objs for e in [o.evaluated_get(dg)] for v in e.bound_box]
def bounds(vs):return Vector([min(v[i] for v in vs) for i in range(3)]),Vector([max(v[i] for v in vs) for i in range(3)])
bpy.context.view_layer.update()
lo,hi=bounds(points(weighted));h=hi.z-lo.z;assert h>1e-5
up=Vector((0,0,1))
r=bone("RUpperArm");l=bone("LUpperArm");assert r and l
right=(world(r)-world(l));right.z=0;right.normalize()
foot=bone("RFoot");toe=bone("RToe0")
front=right.cross(up);front.normalize()
if foot and toe:
    f=world(toe)-world(foot);f.z=0
    if f.length>h*.005 and f.dot(front)<0:front.negate()
# Native bone pose, not new skeleton. Rotate using child joint direction, not
# imported display tails (which can point differently from anatomy).
def aim_joint(b,child,desired):
    if not b or not child:return
    current=(child.head-b.head)
    target=arm.matrix_world.to_3x3().inverted()@desired
    if current.length<1e-7 or target.length<1e-7:return
    q=current.normalized().rotation_difference(target.normalized())
    loc=b.head.copy()
    b.matrix=Matrix.Translation(loc)@q.to_matrix().to_4x4()@Matrix.Translation(-loc)@b.matrix
    bpy.context.view_layer.update()
# R2 actual authored pose on the original skeleton. World-space anatomical
# targets are derived from measured native joints. No rest/skin edits.
def rig_signature():
    j=[(b.name,b.parent.name if b.parent else None,[float(x) for row in b.matrix_local for x in row]) for b in arm.data.bones]
    g=[(o.name,len(o.data.vertices),len(o.data.polygons),[(v.index,[(w.group,round(w.weight,7)) for w in v.groups]) for v in o.data.vertices]) for o in weighted]
    return hashlib.sha256(json.dumps([j,g],separators=(",",":")).encode()).hexdigest()
rig_before=rig_signature()
rest={b.name:b.matrix_basis.copy() for b in arm.pose.bones}
rest_world={b.name:arm.matrix_world@b.matrix.copy() for b in arm.pose.bones}
changed=set()
for b in arm.pose.bones:b.rotation_mode="QUATERNION"
def reset_pose():
    for b in arm.pose.bones:b.matrix_basis=rest[b.name]
    bpy.context.view_layer.update()
def mark(b):
    if b:changed.add(b.name)
def shift_joint(b,delta):
    if not b:return
    m=b.matrix.copy();m.translation+=arm.matrix_world.to_3x3().inverted()@delta;b.matrix=m;mark(b)
    bpy.context.view_layer.update()
def rotate_joint(b,axis,angle):
    if not b or abs(angle)<1e-7:return
    a=arm.matrix_world.to_3x3().inverted()@axis
    if a.length<1e-8:return
    loc=b.head.copy()
    b.matrix=Matrix.Translation(loc)@Matrix.Rotation(angle,4,a.normalized())@Matrix.Translation(-loc)@b.matrix
    mark(b);bpy.context.view_layer.update()
def aim_mark(b,c,d):
    if b and c:aim_joint(b,c,d);mark(b)
def solve_chain(a,b,c,target,pole):
    # Analytic 2-link IK, no extra bones or constraints.
    assert a and b and c
    A,B,C=world(a),world(b),world(c);la=(B-A).length;lb=(C-B).length
    assert min(la,lb)>h*.005
    v=target-A;dist=v.length
    if dist<1e-8:return None
    d=max(abs(la-lb)+h*.0002,min(la+lb-h*.0002,dist));v.normalize()
    p=pole-v*pole.dot(v)
    if p.length<1e-6:p=right-v*right.dot(v)
    if p.length<1e-6:p=up-v*up.dot(v)
    p.normalize();x=(la*la+d*d-lb*lb)/(2*d)
    joint=A+v*x+p*math.sqrt(max(0,la*la-x*x))
    aim_mark(a,b,joint-A);aim_mark(b,c,(A+v*d)-world(b))
    return (world(c)-target).length/h
def leg(side,target):
    a,b,c=[bone(side+x) for x in ("Thigh","Calf","Foot")]
    err=solve_chain(a,b,c,target,front)
    m=arm.matrix_world.inverted()@rest_world[c.name]
    m.translation=c.head.copy();c.matrix=m;mark(c);bpy.context.view_layer.update()
    return err
def palm_basis(side):
    hand=bone(side+"Hand");i=bone(side+"Finger1");p=bone(side+"Finger4");m=bone(side+"Finger2")
    assert hand and i and p and m
    along=(world(m)-world(hand)).normalized()
    across=world(i)-world(p);across-=along*across.dot(along);across.normalize()
    inward=along.cross(across);inward.normalize()
    thumb=bone(side+"Finger01");mid=(world(i)+world(p))*.5
    if thumb and (world(thumb)-mid).dot(inward)<0:inward.negate()
    pos=mid+along*h*.006+inward*h*.009
    return hand,pos,across,along,inward
def wrist_roll(side,wanted):
    hand,pos,across,along,inward=palm_basis(side)
    d=wanted-along*wanted.dot(along)
    if d.length<1e-6:return
    d.normalize()
    angle=math.atan2(along.dot(across.cross(d)),across.dot(d))
    # Limit twist, keep hand aligned with forearm.
    rotate_joint(hand,along,max(-1.45,min(1.45,angle)))
def close_hand(side,amount=1):
    hand,pos,across,along,inward=palm_basis(side)
    for k in (1,2,3,4):
        chain=[bone(side+"Finger"+str(k)+suffix) for suffix in ("","1","2")]
        if any(b is None for b in chain):continue
        for j in (0,1):
            q=(.96,2.06)[j]*amount
            aim_mark(chain[j],chain[j+1],along*math.cos(q)+inward*math.sin(q))
        # Distal phalanx uses existing joint's local longitudinal axis.
        rotate_joint(chain[2],across,(1 if across.dot(along.cross(inward))>0 else -1)*.72*amount)
    thumb=[bone(side+"Finger0"+suffix) for suffix in ("","1","2")]
    if all(thumb):
        aim_mark(thumb[0],thumb[1],along*.36-across*.78+inward*.52)
        aim_mark(thumb[1],thumb[2],along*.05-across*.88+inward*.42)
rest_feet={side:world(bone(side+"Foot")).copy() for side in ("R","L")}
def ease(x):x=max(0.,min(1.,x));return x*x*(3-2*x)
def pose(clip,t):
    reset_pose()
    phase=2*math.pi*t
    attack=0
    if clip=="run":
        dip=.043+.025*(.5+.5*math.cos(phase*2));twist=.13*math.sin(phase)
        stride=.14;lift=.082;lean=.14
    elif clip=="attack":
        # authored anticipation, acceleration, strike and recovery, no game motion claim
        keys=[(0,0),(.24,-.65),(.38,-.9),(.51,1),(.65,.73),(1,0)]
        attack=0
        for (x,a),(y,b) in zip(keys,keys[1:]):
            if x<=t<=y:attack=a+(b-a)*ease((t-x)/(y-x));break
        dip=.040+.025*abs(attack);twist=.36*attack;lean=.08+.08*max(attack,0)
    else:
        attack=0;dip=.040+.003*math.sin(phase);twist=.035*math.sin(phase);lean=.045
    pelvis=bone("Pelvis");assert pelvis
    shift_joint(pelvis,-up*h*dip+front*h*(.022*math.sin(phase) if clip=="run" else .018*max(attack,0)))
    rotate_joint(pelvis,up,twist*.45)
    rotate_joint(bone("Spine"),up,twist*.55);rotate_joint(bone("Spine1"),right,-lean)
    err={}
    for side,sign in (("R",1),("L",-1)):
        if clip=="run":
            u=(t+(0 if side=="R" else .5))%1
            if u<.58:offset=stride*(1-2*u/.58);height=0.
            else:
                v=(u-.58)/.42;offset=stride*(-1+2*ease(v));height=lift*math.sin(math.pi*v)
        elif clip=="attack":offset=(.045 if side=="R" else -.035)+(.09*max(attack,0) if side=="R" else 0);height=0.
        else:offset=.045 if side=="R" else -.035;height=0.
        target=rest_feet[side]+front*h*offset+right*h*sign*.018+up*h*height
        err[side]=leg(side,target)
    for side,sign in (("R",1),("L",-1)):
        a=bone(side+"UpperArm");b=bone(side+"Forearm") or bone(side+"LowerArm");c=bone(side+"Hand")
        assert a and b and c
        shoulder=world(a)
        if side=="R":
            out=.10;fwd=.095;drop=.205
            if entry["type"]=="gauntlet":out=.04;fwd=.16;drop=.145
            if clip=="run":fwd+=.06*math.sin(phase);drop+=.025*math.cos(phase)
            if clip=="attack":out+=.05*max(attack,0);fwd+=.13*attack;drop-=.04*max(attack,0)
        else:
            out=.06;fwd=.065;drop=.225
            if entry["type"]=="gauntlet":out=.04;fwd=.16;drop=.145
            if clip=="run":fwd-=.09*math.sin(phase);drop-=.025*math.cos(phase)
            if clip=="attack":fwd-=.05*attack
        solve_chain(a,b,c,shoulder+right*h*sign*out+front*h*fwd-up*h*drop,right*sign-up*.55)
    # Weapon's long axis stays outside the facial silhouette, except natural
    # travel during strike. The attachment itself remains fixed in hand space.
    wanted=right*.85+front*.38+up*(.20 if entry["type"]=="pole" else -.32)
    if clip=="run":wanted=right*.42-front*.75-up*.38
    if clip=="attack":
        wanted=(right*(.85-.35*max(attack,0))+front*(.30+.80*attack)+up*(.22-.45*max(attack,0)))
    if entry["type"]!="gauntlet":
        wrist_roll("R",wanted);close_hand("R")
    else:
        close_hand("R",.75);close_hand("L",.75)
    # Small delayed secondary motion on existing cloth/hair roots only;
    # not physics or collision simulation.
    if clip!="guard":
        for b in arm.pose.bones:
            n=b.name.lower()
            if any(k in n for k in ("hair","skirt","hem","sleeve")) and (b.parent is None or not any(k in b.parent.name.lower() for k in ("hair","skirt","hem","sleeve"))):
                rotate_joint(b,right,.045*math.sin(phase-.55) if clip=="run" else -.035*math.sin(math.pi*t))
    bpy.context.view_layer.update()
    return err
if MODE!="transfer":pose("guard",0)
weapon_meshes=[]
attachments=[]
transfer_grip_data=[]
if MODE=="transfer":
    # Source socket is evaluated through the importer basis. Preserve source
    # weapon transforms; no center/PCA grip guess. Final contact still visual.
    for rel in entry["weapons"]:
        path=SRC/rel;objs=import_source(path);physical=materials(objs,path.parent,True);assert physical
        bpy.context.view_layer.update()
        socket_name="WeaponR" if actor=="Shenhe" else "WeaponProp02"
        socket=bone_map.get(normalized(socket_name))
        socket_obj=next((o for o in body if normalized(o.name.split(".")[0])==normalized(socket_name)),None) if not socket else None
        assert socket or socket_obj,(socket_name,[o.name for o in body if "weapon" in o.name.lower()],[b.name for b in arm.pose.bones if "weapon" in b.name.lower()])
        # FBX null sockets can be imported as objects; preserve the original
        # hierarchy, or bind the unchanged local rest offset to its known hand.
        hand=bone("RHand");assert hand
        socket_rest=(arm.matrix_world@socket.matrix) if socket else socket_obj.matrix_world.copy()
        socket_local=(arm.matrix_world@hand.matrix).inverted()@socket_rest
        root=bpy.data.objects.new("NativeSocket_"+path.stem,None);scene.collection.objects.link(root)
        for o in objs:
            if o.parent not in objs:
                mw=o.matrix_world.copy();o.parent=root;o.matrix_world=mw
        wa=next((o for o in objs if o.type=="ARMATURE"),None)
        # Align native weapon root in its imported world basis; mesh-only
        # weapons retain author origin and axes. No rescaling of weapon.
        source_anchor=Matrix.Identity(4)
        if wa:
            rb=next((b for b in wa.data.bones if b.parent is None),None)
            if rb:source_anchor=wa.matrix_world@rb.matrix_local
        else:
            source_anchor=physical[0].matrix_world.copy()
        q=source_anchor.to_quaternion().to_matrix().to_4x4();q.translation=source_anchor.translation
        sm=socket_rest;target=sm.to_quaternion().to_matrix().to_4x4();target.translation=sm.translation
        grip_offset=None
        if actor=="Jinxi":
            # R5Knife004 PSK raw X range [-20.6463,133.0586]; root dao1
            # at zero (blade/guard side), actual handle on negative-X side.
            # Determine its corresponding imported axis from actual geometry,
            # orient toward the short pommel end, and center the handle.
            xyz=np.array([list(o.matrix_world@v.co) for o in physical for v in o.data.vertices])
            center=np.mean(xyz,axis=0);_,_,vv=np.linalg.svd(xyz-center,full_matrices=False)
            av=Vector(vv[0]);p0=(xyz-np.array(source_anchor.translation))@np.array(av)
            lo0,hi0=float(p0.min()),float(p0.max())
            if abs(lo0)>abs(hi0):av.negate();lo0,hi0=-hi0,-lo0
            assert lo0<0<hi0 and abs(lo0)<.30*hi0,(lo0,hi0)
            # Source mesh hilt occupies the short side of the root; move
            # the actual mid-hilt, not blade root, to the native socket.
            grip_offset=av*(lo0*.52)
            q.translation+=grip_offset
        # Record the real source shaft axis and grip anchor before attaching.
        # Shenhe's FBX null coincides with the wrist, not the grasp pocket.
        # Keep the native socket, calibrate a constant weapon-side offset
        # after source grip pose has actually been transferred.
        xyz=np.array([list(o.matrix_world@v.co) for o in physical for v in o.data.vertices])
        ctr=np.mean(xyz,axis=0);_,_,axes=np.linalg.svd(xyz-ctr,full_matrices=False)
        av=Vector(axes[0]);pr=(xyz-np.array(q.translation))@np.array(av)
        if actor=="Shenhe":
            # Near the author pivot, fit the center of the narrow shaft
            # instead of using the weapon origin or the whole mesh centroid.
            pairs_a=[];pairs_b=[]
            for o in physical:
                vv=np.array([list(o.matrix_world@v.co) for v in o.data.vertices])
                ee=np.array([list(e.vertices) for e in o.data.edges],dtype=int)
                if len(ee):pairs_a.extend(vv[ee[:,0]]);pairs_b.extend(vv[ee[:,1]])
            ea=np.array(pairs_a);eb=np.array(pairs_b);ax=np.array(av);qa=np.array(q.translation)
            pa=(ea-qa)@ax;pb=(eb-qa)@ax
            extent=float(pr.max()-pr.min());choices=[]
            for t in np.linspace(max(float(pr.min())+.10*extent,-.15*extent),min(float(pr.max())-.10*extent,.15*extent),41):
                mk=((pa-t)*(pb-t)<=0)&(np.abs(pb-pa)>1e-9)
                if np.count_nonzero(mk)<4:continue
                xs=ea[mk]+((t-pa[mk])/(pb[mk]-pa[mk]))[:,None]*(eb[mk]-ea[mk])
                med=np.median(xs,axis=0);rad=float(np.quantile(np.linalg.norm(xs-med,axis=1),.8))
                if rad<extent*.001:continue
                choices.append((rad/extent+.10*abs(t)/extent,med,rad))
            assert choices,"Shenhe shaft section near native pivot missing"
            _,med,rad=min(choices,key=lambda x:x[0]);q.translation=Vector(med)
        root.matrix_world=target@q.inverted()
        bpy.context.view_layer.update();mw=root.matrix_world.copy()
        root.parent=arm;root.parent_type="BONE";root.parent_bone=socket.name if socket else hand.name;root.matrix_world=mw
        bpy.context.view_layer.update()
        bind=socket if socket else hand
        attachments.append((root,bind.name,(arm.matrix_world@bind.matrix).inverted()@root.matrix_world))
        transfer_grip_data.append({"root":root,"bind":bind,"source_anchor":q.translation.copy(),"source_axis":av.copy(),"initial_root":root.matrix_world.copy(),"grip_calibrated":False})
        receipt["grips"].append({"weapon":rel,"socket":socket_name,"socket_representation":"POSE_BONE" if socket else "FBX_NULL_REST_OFFSET","socket_rest_local_to_hand":[list(row) for row in socket_local],"parent":bind.name,"hilt_offset_world":list(grip_offset) if grip_offset is not None else None,"status":"NATIVE_SOCKET_AND_HILT_CORRECTION_PENDING_VISUAL"})
        weapon_meshes.extend(physical)
else:
    for index,rel in enumerate(entry["weapons"]):
        path=SRC/rel;objs=import_source(path);physical=materials(objs,path.parent,True);assert physical
        bpy.context.view_layer.update()
        side="L" if entry["type"]=="gauntlet" and "_L." in path.name else "R"
        hand,pos,across,along,inward=palm_basis(side)
        source_xyz=np.array([list(o.matrix_world@v.co) for o in physical for v in o.data.vertices])
        assert len(source_xyz)>10
        mean=source_xyz.mean(0);_,_,vh=np.linalg.svd(source_xyz-mean,full_matrices=False)
        axis=Vector(vh[0]);proj=(source_xyz-mean)@vh[0]
        length=float(proj.max()-proj.min())
        assert length>1e-6
        # Derive the actual handle using cross sections of native mesh edges,
        # not fixed length fractions or global weapon centroid.
        origin=Vector((0,0,0));origin_proj=(origin-Vector(mean)).dot(axis)
        radius=None;section_count=0;method="SOURCE_MESH_EDGE_SECTION"
        if entry["type"]=="gauntlet":
            wa=next((o for o in objs if o.type=="ARMATURE"),None)
            rb=next((b for b in wa.data.bones if b.name.lower().startswith("root")),None) if wa else None
            assert rb,"native gauntlet root missing"
            grip=wa.matrix_world@rb.head_local
            cb=next(iter(rb.children),None)
            if cb:
                d=(wa.matrix_world@cb.head_local)-grip
                if d.length>length*.03:axis=d.normalized()
            pos=world(hand);target=along;frac=None;method="NATIVE_GAUNTLET_ROOT_TO_WRIST"
        else:
            if abs(origin_proj-proj.max())<abs(origin_proj-proj.min()):axis.negate();proj=-proj;origin_proj=-origin_proj
            lo0=float(proj.min());av=np.array(axis)
            ea=[];eb=[]
            for o in physical:
                xyz=np.array([list(o.matrix_world@v.co) for v in o.data.vertices])
                edges=np.array([list(e.vertices) for e in o.data.edges],dtype=int)
                if len(edges):ea.extend(xyz[edges[:,0]]);eb.extend(xyz[edges[:,1]])
            ea=np.array(ea);eb=np.array(eb);pa=(ea-mean)@av;pb=(eb-mean)@av
            domain=(.32,.62) if entry["type"]=="pole" else (.055,.27)
            candidates=[]
            for f in np.linspace(*domain,49):
                q=lo0+float(f)*length;mask=((pa-q)*(pb-q)<=0)&(np.abs(pb-pa)>1e-9)
                if np.count_nonzero(mask)<4:continue
                x=ea[mask]+((q-pa[mask])/(pb[mask]-pa[mask]))[:,None]*(eb[mask]-ea[mask])
                c=np.median(x,axis=0);d=x-c;rad=float(np.quantile(np.linalg.norm(d,axis=1),.80))
                if rad<length*.001:continue
                preferred=.45 if entry["type"]=="pole" else max(.085,min(.20,(origin_proj-lo0)/length))
                candidates.append((rad/length+.10*abs(f-preferred),float(f),c,rad,len(x)))
            assert candidates,"no supported handle cross section"
            _,frac,c,radius,section_count=min(candidates,key=lambda x:x[0]);grip=Vector(c);target=across
            i=bone(side+"Finger1");m=bone(side+"Finger2");p=bone(side+"Finger4");m1=bone(side+"Finger21")
            phalanx=(world(m1)-world(m)).length
            pos=(world(i)+world(p))*.5+along*phalanx*.45+inward*(radius+phalanx*.14)
            if radius>phalanx*.8:method="OVERSIZE_HANDLE_REVIEW"
        q=axis.rotation_difference(target)
        root=bpy.data.objects.new("ResearchGrip_"+side+"_"+path.stem,None);scene.collection.objects.link(root)
        for o in objs:
            if o.parent not in objs:
                mw=o.matrix_world.copy();o.parent=root;o.matrix_world=mw
        root.matrix_world=Matrix.Translation(pos)@q.to_matrix().to_4x4()@Matrix.Translation(-grip)
        bpy.context.view_layer.update();mw=root.matrix_world.copy()
        root.parent=arm;root.parent_type="BONE";root.parent_bone=hand.name;root.matrix_world=mw
        bpy.context.view_layer.update()
        attach_local=(arm.matrix_world@hand.matrix).inverted()@root.matrix_world
        attachments.append((root,hand.name,attach_local))
        receipt["grips"].append({"weapon":rel,"hand":hand.name,"shaft_to_body_height":length/h,"position_fraction":frac,
              "anchor_method":method,"handle_radius_body_height":radius/h if radius is not None else None,"section_vertices":section_count,"status":"R3_GRASP_CANDIDATE; actual surface contact not approved"})
        weapon_meshes.extend(physical)
# Render true imported geometry. Neutral materials approximate game shaders.
scene.render.resolution_x=1280;scene.render.resolution_y=720;scene.render.resolution_percentage=100
scene.render.fps=60
try:scene.render.engine="BLENDER_EEVEE_NEXT"
except:scene.render.engine="BLENDER_EEVEE"
scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGB"
scene.world=bpy.data.worlds.new("Studio neutral");scene.world.use_nodes=True
bg=scene.world.node_tree.nodes["Background"];bg.inputs[0].default_value=(.17,.19,.23,1);bg.inputs[1].default_value=.30
try:scene.view_settings.view_transform="Standard";scene.view_settings.exposure=-.25
except:pass
if hasattr(scene,"eevee") and hasattr(scene.eevee,"taa_render_samples"):scene.eevee.taa_render_samples=8
center=(lo+hi)*.5
camd=bpy.data.cameras.new("Armed research");cam=bpy.data.objects.new("Armed research",camd);scene.collection.objects.link(cam);scene.camera=cam;camd.type="ORTHO";camd.clip_start=max(.00001,h*.0001);camd.clip_end=max(100,h*30)
def aim(o,t):o.rotation_euler=(t-o.location).to_track_quat("-Z","Y").to_euler()
for name,pos,power in [("Key",front*1.8-right+up*1.6,170),("Fill",front*.7+right+up*.8,85),("Rim",-front*1.5+up*1.4,130)]:
    d=bpy.data.lights.new(name,"AREA");o=bpy.data.objects.new(name,d);scene.collection.objects.link(o);o.location=center+pos*h;aim(o,center);d.energy=power*(h/1.75)**2;d.size=h*.9
def view(angle,pts):
    a=math.radians(angle)
    cam.location=center+(front*math.cos(a)+right*math.sin(a)+up*.06)*h*4;aim(cam,center)
    q=cam.rotation_euler.to_matrix();r=q@Vector((1,0,0));u=q@Vector((0,1,0))
    xs=[v.dot(r) for v in pts];ys=[v.dot(u) for v in pts]
    cam.location+=r*((min(xs)+max(xs))/2-cam.location.dot(r))+u*((min(ys)+max(ys))/2-cam.location.dot(u))
    camd.ortho_scale=1.15*max(max(xs)-min(xs),(max(ys)-min(ys))*1280/720)
def render(name):
    scene.render.filepath=str(OUT/(name+".png"));bpy.ops.render.render(write_still=True)
# Render front/angle and detail, then pilot animation on three named actors.
if MODE=="transfer":
    # Reuse the same Studio intake, material and camera code. Source action
    # transfer is isolated from the rejected procedural pose path.
    exec(compile(pathlib.Path(__file__).with_name("professional_motion_transfer.py").read_text(), "professional_motion_transfer.py", "exec"),globals())
    sys.exit(0)
allpts=points(weighted+weapon_meshes)
views=[]
view(12,allpts);bpy.context.view_layer.update();views.append(("armed_front",cam.matrix_world.copy(),camd.ortho_scale))
view(65,allpts);bpy.context.view_layer.update();views.append(("armed_angle",cam.matrix_world.copy(),camd.ortho_scale))
hand,p0,_,_,_=palm_basis("R")
cam.location=p0+(front*.85+right*.52+up*.10)*h;aim(cam,p0);camd.ortho_scale=h*.38
bpy.context.view_layer.update();views.append(("grip_detail",cam.matrix_world.copy(),camd.ortho_scale))
if MODE in ("fast","benchmark"):
    t0=time.perf_counter()
    dg=bpy.context.evaluated_depsgraph_get();dups=[];mats={}
    for o in mesh+weapon_meshes:
        if o.hide_render:continue
        e=o.evaluated_get(dg)
        data=bpy.data.meshes.new_from_object(e,preserve_all_data_layers=True,depsgraph=dg)
        dup=bpy.data.objects.new("Preview_"+o.name,data);scene.collection.objects.link(dup);dup.matrix_world=e.matrix_world.copy();dups.append(dup)
        for i,mat in enumerate(data.materials):
            if not mat:continue
            if mat.name not in mats:
                nm=bpy.data.materials.new("Preview_"+mat.name);nm.use_nodes=True
                bs=nm.node_tree.nodes.get("Principled BSDF")
                src_tex=next((n for n in mat.node_tree.nodes if n.type=="TEX_IMAGE" and n.image),None) if mat.use_nodes else None
                if src_tex:
                    tx=nm.node_tree.nodes.new("ShaderNodeTexImage");tx.image=src_tex.image;nm.node_tree.links.new(tx.outputs["Color"],bs.inputs["Base Color"])
                else:bs.inputs["Base Color"].default_value=mat.diffuse_color
                bs.inputs["Roughness"].default_value=.78;mats[mat.name]=nm
            data.materials[i]=mats[mat.name]
    for name,m,scale in views:
        cd=camd.copy();cd.ortho_scale=scale
        co=bpy.data.objects.new(name,cd);scene.collection.objects.link(co);co.matrix_world=m;dups.append(co)
    bpy.ops.object.select_all(action="DESELECT")
    for o in dups:o.select_set(True)
    bpy.context.view_layer.objects.active=dups[0]
    preview_dir=pathlib.Path(os.environ["TMB_PREVIEW_DIR"]);preview_dir.mkdir(parents=True,exist_ok=True)
    glb=preview_dir/(actor+".glb")
    bpy.ops.export_scene.gltf(filepath=str(glb),export_format="GLB",use_selection=True,export_cameras=True,export_animations=False)
    for o in dups:bpy.data.objects.remove(o,do_unlink=True)
    timing["preview_export_s"]=time.perf_counter()-t0
    receipt["preview_glb_sha256"]=hashlib.sha256(glb.read_bytes()).hexdigest()
    receipt["preview_views"]=[n for n,_,_ in views]
if MODE in ("final","benchmark"):
    t0=time.perf_counter()
    for name,m,scale in views:
        cam.matrix_world=m;camd.ortho_scale=scale;render(name)
    timing["eevee_three_views_s"]=time.perf_counter()-t0
receipt["status"]="BEAUTY_GRIP_RENDERED_PENDING_VISUAL" if MODE!="fast" else "FAST_PREVIEW_EXPORTED_PENDING_CAPTURE"
receipt["rig_weight_signature_before"]=rig_before
receipt["rig_weight_signature_after"]=rig_signature()
assert receipt["rig_weight_signature_after"]==rig_before
receipt["renders"]=[p.name for p in OUT.glob("*.png")]
receipt["motion"]="PILOT_NOT_SELECTED";receipt["capture_mode"]=MODE;receipt["timing_s"]=timing
save()
# Owner rejected the R2 procedural motion. Preserve historical implementation
# in Git history, not in the active renderer. Static grip previews are only
# diagnostics until real skeletal clips and matching weapon transforms arrive.
if actor in ("Shenhe","Jiyan","Jinxi"):
    receipt["motion"]="BLOCKED_NATIVE_CLIP_PAYLOAD_MISSING"
    receipt["procedural_r2_disabled"]=True
    receipt["native_socket_candidates"]={"right":"WeaponR","left":"WeaponL"} if actor=="Shenhe" else {"right":"WeaponProp02","left":"WeaponProp01"}
    receipt["native_socket_note"]="Source bone names and parent relation verified; grip animation and weapon-side transform not validated."
    save()
