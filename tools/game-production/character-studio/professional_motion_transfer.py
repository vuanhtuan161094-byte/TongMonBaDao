"""Executed by existing armed_source_review.py in transfer mode.
Retarget actual Kevin Iglesias FBX action samples, not authored pose cycles.
Private runner-only source and GLB. Render a bounded pilot first.
"""
from mathutils import Quaternion
manifest=json.loads(pathlib.Path(__file__).with_name("professional_motion_sources.json").read_text())
source_dir=SRC/"professional-motion";source_dir.mkdir(exist_ok=True)
def donor_file(kind):
    row=manifest["actors"][actor][kind];p=source_dir/(kind+".fbx")
    if not p.exists():
        url="https://raw.githubusercontent.com/"+manifest["repo"]+"/"+manifest["pin"]+"/"+urllib.parse.quote(row["path"],safe="/")
        with urllib.request.urlopen(url,timeout=90) as response:p.write_bytes(response.read())
    data=p.read_bytes()
    assert len(data)==row["bytes"] and hashlib.sha1(b"blob "+str(len(data)).encode()+b"\0"+data).hexdigest()==row["blob"]
    return p,hashlib.sha256(data).hexdigest()
def load_donor(kind):
    p,sha=donor_file(kind);old=set(bpy.data.objects);old_actions=set(bpy.data.actions)
    bpy.ops.import_scene.fbx(filepath=str(p),use_anim=True,automatic_bone_orientation=False,ignore_leaf_bones=False)
    objs=[o for o in bpy.data.objects if o not in old]
    a=next(o for o in objs if o.type=="ARMATURE")
    action=a.animation_data.action if a.animation_data else None
    assert action is not None,kind
    for o in objs:o.hide_render=True
    return a,action,objs,sha
def remove_donor(objs):
    for o in objs:bpy.data.objects.remove(o,do_unlink=True)
# Direct semantic source-to-target map. Do not touch edit bones or weights.
map_pairs={"hips":"Pelvis","spine":"Spine","chest":"Spine1","neck":"Neck","head":"Head"}
for side in ("L","R"):
    for sk,tk in (("shoulder","Clavicle"),("upperArm","UpperArm"),("forearm","Forearm"),("hand","Hand"),("thigh","Thigh"),("shin","Calf"),("foot","Foot"),("toe","Toe0")):
        map_pairs[sk+"."+side]=side+tk
    for n,stem in enumerate(("thumb","indexFinger","middleFinger","ringFinger","pinky")):
        for j in range(3):map_pairs[stem+f"{j+1:02d}."+side]=side+"Finger"+str(n)+("" if j==0 else str(j))
def target_bone(key):
    return bone(key) or (bone(key.replace("Forearm","LowerArm")) if "Forearm" in key else None)
def donor_bone(a,name):
    return a.pose.bones.get("B-"+name)
def world_rest(a,b):
    return a.matrix_world@b.bone.matrix_local
def world_pose(a,b):
    return a.matrix_world@b.matrix
def body_basis(a,keys):
    r0,l0=keys["upperArm.R"],keys["upperArm.L"]
    v=world_rest(a,r0).translation-world_rest(a,l0).translation;v.z=0;v.normalize()
    up0=Vector((0,0,1));fw=v.cross(up0).normalized()
    foot0,toe0=keys["foot.R"],keys["toe.R"];d=world_rest(a,toe0).translation-world_rest(a,foot0).translation;d.z=0
    if d.length>1e-6 and d.dot(fw)<0:fw.negate()
    # map right and up using a proper rotation (handedness preserved).
    return Matrix((v,up0.cross(v),up0)).transposed().to_quaternion(),fw
def bone_order(a,b):
    n=0
    while b.parent:n+=1;b=b.parent
    return n
def set_world_rotation(b,q):
    # Convert desired world rotation into the native local basis without
    # writing an artificial unit-scale pose matrix. This matters for PSK
    # rigs imported with object scale 0.01 and intermediate twist bones.
    # Never allow the active target action to overwrite the evaluated sample.
    assert arm.animation_data.action is None,"target action bound during source sampling"
    pose=b.matrix.copy()
    rot=(arm.matrix_world.to_quaternion().inverted()@q).normalized()
    desired=Matrix.LocRotScale(pose.translation,rot,pose.to_scale())
    kwargs={}
    if b.parent:
        kwargs={"parent_matrix":b.parent.matrix,"parent_matrix_local":b.parent.bone.matrix_local}
    local=b.bone.convert_local_to_pose(desired,b.bone.matrix_local,invert=True,**kwargs)
    b.rotation_mode="QUATERNION"
    b.rotation_quaternion=local.to_quaternion().normalized()
    bpy.context.view_layer.update()
# Actual anatomical palm frames, derived from joint positions rather than
# importer-local axes. Preserve the original hand bone and weight data.
def palm_frame(a,keys,side,is_rest=False):
    fn=world_rest if is_rest else world_pose
    get=lambda k:fn(a,keys[k+"."+side]).translation
    origin=get("hand")
    along=(get("middleFinger01")-origin).normalized()
    across=get("indexFinger01")-get("pinky01");across-=along*along.dot(across);across.normalize()
    normal=along.cross(across).normalized()
    return Matrix((along,across,normal)).transposed().to_quaternion(),origin
def align_segment(b,child,desired):
    # Swing only, retain existing twist from donor orientation transfer.
    d=world(child)-world(b)
    if d.length<1e-7 or desired.length<1e-7:return
    swing=d.normalized().rotation_difference(desired.normalized())
    set_world_rotation(b,swing@(arm.matrix_world@b.matrix).to_quaternion())
def grip_calibrate():
    # One constant weapon-side calibration in the actual transferred guard
    # pose; no per-frame procedural weapon movement or guessed rig.
    for gd in transfer_grip_data:
        if gd["grip_calibrated"]:continue
        root=gd["root"];bind=gd["bind"]
        # Use the same pocket measured from the actual bent finger chain.
        hand=bone("RHand");m0=bone("RFinger2");m1=bone("RFinger21");m2=bone("RFinger22")
        ix=bone("RFinger1");pk=bone("RFinger4")
        assert all((hand,m0,m1,m2,ix,pk))
        palm=(world(ix)+world(pk))*.5
        v0=world(m1)-world(m0);v1=world(m2)-world(m1)
        # Midpoint of the first and second flexed phalanx, offset from the
        # back of hand towards the actual donor-defined curl pocket.
        pocket=palm+(v0*.58+v1*.24)
        across=(world(ix)-world(pk)).normalized()
        old_anchor=root.matrix_world@gd["source_anchor"]
        old_axis=(root.matrix_world.to_3x3()@gd["source_axis"]).normalized()
        if across.dot(old_axis)<0:across.negate()
        if actor=="Shenhe":rotation=old_axis.rotation_difference(across)
        else:rotation=Quaternion((0,0,1),0)  # Jinxi: keep reviewed blade orientation
        # Root and children use original mesh transforms, socket unchanged.
        # Constant offset is calculated in the current native socket space.
        mw=Matrix.Translation(pocket)@rotation.to_matrix().to_4x4()@Matrix.Translation(-old_anchor)@root.matrix_world
        root.matrix_world=mw;bpy.context.view_layer.update()
        gd["grip_calibrated"]=True
        local=(arm.matrix_world@bind.matrix).inverted()@root.matrix_world
        receipt["grips"][0]["calibration"]={"method":"DONOR_GRIP_POCKET_NATIVE_SOCKET_OFFSET","translation_h":(pocket-old_anchor).length/h,"rotation_deg":math.degrees(rotation.angle),"socket_local_matrix":[list(row) for row in local],"visual":"PENDING"}
        assert (root.matrix_world@gd["source_anchor"]-pocket).length<h*.001
def donor_duration(action):
    f0,f1=map(float,action.frame_range)
    assert f1-f0>1,(action.name,f0,f1)
    return f0,f1
def capture_pose(name,frame_no,views_list,output):
    # Same source-evaluated mesh/cameras as R3 screenshot path. No raw GLB
    # artifact publication. One static GLB per chosen source time.
    dg=bpy.context.evaluated_depsgraph_get();dups=[];mats={}
    for o in mesh+weapon_meshes:
        if o.hide_render:continue
        e=o.evaluated_get(dg);data=bpy.data.meshes.new_from_object(e,preserve_all_data_layers=True,depsgraph=dg)
        dup=bpy.data.objects.new("MotionPreview_"+o.name,data);scene.collection.objects.link(dup);dup.matrix_world=e.matrix_world.copy();dups.append(dup)
        for i,mat in enumerate(data.materials):
            if mat is None:continue
            if mat.name not in mats:
                nm=bpy.data.materials.new("Preview_"+mat.name);nm.use_nodes=True;bs=nm.node_tree.nodes.get("Principled BSDF")
                tx=next((n for n in mat.node_tree.nodes if n.type=="TEX_IMAGE" and n.image),None) if mat.use_nodes else None
                if tx:
                    t=nm.node_tree.nodes.new("ShaderNodeTexImage");t.image=tx.image;nm.node_tree.links.new(t.outputs["Color"],bs.inputs["Base Color"])
                else:bs.inputs["Base Color"].default_value=mat.diffuse_color
                mats[mat.name]=nm
            data.materials[i]=mats[mat.name]
    for n,m,scale in views_list:
        cd=camd.copy();cd.ortho_scale=scale
        co=bpy.data.objects.new(n,cd);scene.collection.objects.link(co);co.matrix_world=m;dups.append(co)
    bpy.ops.object.select_all(action="DESELECT")
    for o in dups:o.select_set(True)
    bpy.context.view_layer.objects.active=dups[0]
    glb=output/(name+".glb")
    bpy.ops.export_scene.gltf(filepath=str(glb),export_format="GLB",use_selection=True,export_cameras=True,export_animations=False)
    for o in dups:bpy.data.objects.remove(o,do_unlink=True)
    pr={"preview_glb_sha256":hashlib.sha256(glb.read_bytes()).hexdigest(),"preview_views":[n for n,_,_ in views_list]}
    (output/(name+".json")).write_text(json.dumps(pr))
    return name
# Donor mask is independently sampled (finger joints only). It is a real
# source pose, never invented finger rotation. Locomotion keeps source legs.
mask,mask_action,mask_objs,mask_sha=load_donor("grip")
scene.frame_set(int(mask_action.frame_range[0]));bpy.context.view_layer.update()
finger_delta={};mask_segments={}
mask_keys={k:donor_bone(mask,k) for k in map_pairs}
mask_palms={side:palm_frame(mask,mask_keys,side)[0] for side in ("L","R")}
for sk,tk in map_pairs.items():
    if not any(q in sk for q in ("Finger","thumb","pinky")):continue
    b=donor_bone(mask,sk)
    if b:
        restq=world_rest(mask,b).to_quaternion();poseq=world_pose(mask,b).to_quaternion()
        # local rest-frame relative motion, independent of parent pose.
        finger_delta[sk]=b.matrix_basis.to_quaternion().copy()
        stem,side=sk.rsplit(".",1)
        j=int(stem[-2:])
        if j<3:
            nxt=mask_keys.get(stem[:-2]+f"{j+1:02d}."+side)
            if nxt:
                d=world_pose(mask,nxt).translation-world_pose(mask,b).translation
                if d.length>1e-8:mask_segments[sk]=mask_palms[side].inverted()@d.normalized()
remove_donor(mask_objs)
receipt["motion"]="PROFESSIONAL_SOURCE_TRANSFER_PILOT_PENDING_VISUAL"
receipt["donor"]={"publisher":manifest["publisher"],"repo":manifest["repo"],"pin":manifest["pin"],"grip_sha256":mask_sha,"mask_fingers":len(finger_delta),"origin":"source FBX; not native game motion"}
receipt["clips"]={};receipt["fast_samples"]=[]
pv=pathlib.Path(os.environ["TMB_PREVIEW_DIR"])/actor;pv.mkdir(parents=True,exist_ok=True)
# The fast pilot intentionally uses three sample poses per clip, not hundreds
# of Eevee frames before grip and transfer visual review.
for clip in ("guard","run","attack"):
    arm.animation_data_create();arm.animation_data.action=None
    scene.render.fps=30;scene.render.fps_base=1
    donor,action,objs,sha=load_donor(clip)
    keys={k:donor_bone(donor,k) for k in map_pairs}
    targets={k:target_bone(v) for k,v in map_pairs.items()}
    mapped=[k for k in keys if keys[k] and targets[k]]
    assert len(mapped)>=45,(len(mapped),[k for k in keys if k not in mapped])
    mapped.sort(key=lambda k:bone_order(arm,targets[k]))
    sq,sfront=body_basis(donor,keys);tq,tfront=body_basis(arm,targets);C=tq@sq.inverted()
    sr={k:world_rest(donor,keys[k]).to_quaternion() for k in mapped}
    tr={k:world_rest(arm,targets[k]).to_quaternion() for k in mapped}
    s_height=(world_rest(donor,keys["head"]).translation-world_rest(donor,keys["foot.R"]).translation).length
    t_height=(world_rest(arm,targets["head"]).translation-world_rest(arm,targets["foot.R"]).translation).length
    ratio=t_height/s_height
    f0,f1=donor_duration(action)
    # FBX import frame rate is scene fps at import; preserve source duration.
    fps=scene.render.fps/scene.render.fps_base
    duration=(f1-f0)/fps;assert .08<duration<30,(clip,duration,fps)
    n=max(2,round(duration*60))
    donor_h0=world_rest(donor,keys["hips"]).translation
    target_h0=world_rest(arm,targets["hips"]).translation
    arm.animation_data_create();arm.animation_data.action=None
    results=[];first_hips=None;last_q={};motion_points=[]
    contact_records=[];leg_direction_records=[]
    source_samples=[];expected_joints=[];sample_alignment=[]
    feet=["foot.R","foot.L"]
    target_palm_rest={side:palm_frame(arm,targets,side,True)[0] for side in ("L","R")}
    limb_next={k+"."+side:v+"."+side for side in ("L","R") for k,v in (("thigh","shin"),("shin","foot"),("foot","toe"))}
    src_foot_rest={k:world_rest(donor,keys[k]).translation.copy() for k in feet}
    tgt_foot_rest={k:world_rest(arm,targets[k]).translation.copy() for k in feet}
    # Full source interpolation sampled into target skeleton at 60fps.
    # Bake rotations and pelvis displacement; no IK or artificial gait.
    for i in range(n+1):
        f=f0+(f1-f0)*i/n
        scene.frame_set(math.floor(f),subframe=f-math.floor(f))
        bpy.context.view_layer.update()
        # The target action MUST remain detached for the entire donor sampling pass.
        # Previously keyframe_insert created an action here while scene.frame_set
        # advanced donor time, re-evaluating target at the wrong clock.
        assert arm.animation_data.action is None
        for b in arm.pose.bones:b.matrix_basis=rest[b.name]
        bpy.context.view_layer.update()
        hp=world_pose(donor,keys["hips"]).translation
        delta=C@(hp-donor_h0)*ratio
        # In-place run from source in-place clip; retain vertical motion.
        hip=targets["hips"];m=hip.matrix.copy()
        m.translation=arm.matrix_world.inverted()@(target_h0+delta);hip.matrix=m
        bpy.context.view_layer.update()
        for k in mapped:
            b=targets[k];sb=keys[k]
            q=C@world_pose(donor,sb).to_quaternion()@sr[k].inverted()@C.inverted()@tr[k]
            # Source world-delta retarget alone leaves large rest-axis errors
            # on the PSK legs. Align actual hip/knee/ankle segment directions
            # to the donor at this exact sample, retaining source timing/twist.
            if actor!="Shenhe" and k in limb_next:
                nxt=limb_next[k]
                d=world_pose(donor,keys[nxt]).translation-world_pose(donor,sb).translation
                set_world_rotation(b,q)
                align_segment(b,targets[nxt],C@d)
                e=world(targets[nxt])-world(b)
                if e.length>1e-7 and d.length>1e-7:sample_alignment.append(math.degrees(e.angle(C@d)))
            elif actor in ("Shenhe","Jinxi") and k.startswith("hand."):
                side=k[-1];donor_palm,_=palm_frame(donor,keys,side)
                set_world_rotation(b,C@donor_palm@target_palm_rest[side].inverted()@tr[k])
            else:set_world_rotation(b,q)
            if k in finger_delta:
                # Source grip pose local rotations calibrated by source rest
                # and target rest bone orientations; not an authored curl.
                sp=sr[k];tp=tr[k];a=tp.inverted()@C@sp
                b.rotation_mode="QUATERNION";b.rotation_quaternion=a@finger_delta[k]@a.inverted()
                bpy.context.view_layer.update()
                if actor in ("Shenhe","Jinxi") and k in mask_segments:
                    stem,side=k.rsplit(".",1);j=int(stem[-2:]);nxt=stem[:-2]+f"{j+1:02d}."+side
                    if targets.get(nxt):
                        # Use the donor grip pose's actual joint directions
                        # in anatomical palm coordinates; no invented curl.
                        target_palm,_=palm_frame(arm,targets,side)
                        align_segment(b,targets[nxt],target_palm@mask_segments[k])
            b.rotation_mode="QUATERNION"
            q0=b.rotation_quaternion.copy()
            if k in last_q and q0.dot(last_q[k])<0:q0.negate();b.rotation_quaternion=q0
            last_q[k]=q0
            # Store transforms in the second pass, after source evaluation.
        # Source-driven stance alignment. Preserve the donor's foot timing,
        # including treadmill travel in an in-place run. Correct only the
        # shared pelvis displacement toward the lower source ankle(s).
        src_feet={k:world_pose(donor,keys[k]).translation for k in feet}
        dz={k:(src_feet[k]-src_foot_rest[k]).z for k in feet}
        low=min(dz.values());support=[k for k in feet if dz[k]<=low+.025*s_height]
        goals={k:tgt_foot_rest[k]+C@(src_feet[k]-src_foot_rest[k])*ratio for k in feet}
        before={k:(world(targets[k])-goals[k]).length/h for k in support}
        delta_foot=sum((goals[k]-world(targets[k]) for k in support),Vector())/len(support)
        # No forced horizontal lock during in-place running. Avoid large
        # retarget translations and report residual rather than hiding it.
        if clip=="run":delta_foot=up*delta_foot.dot(up)
        if delta_foot.length>h*.075:delta_foot=delta_foot.normalized()*h*.075
        if delta_foot.length>h*.0001:
            hm=hip.matrix.copy();hm.translation+=arm.matrix_world.to_3x3().inverted()@delta_foot;hip.matrix=hm
            bpy.context.view_layer.update()
        after={k:(world(targets[k])-goals[k]).length/h for k in support}
        # Compare anatomical segment direction as well as historical
        # rest-offset ankle residual (the latter includes proportions).
        angle_err={}
        for k,nxt in limb_next.items():
            srcd=C@(world_pose(donor,keys[nxt]).translation-world_pose(donor,keys[k]).translation)
            tgtd=world(targets[nxt])-world(targets[k])
            if srcd.length>1e-7 and tgtd.length>1e-7:angle_err[k]=math.degrees(srcd.angle(tgtd))
        leg_direction_records.append(angle_err)
        if actor in ("Shenhe","Jinxi") and clip=="guard" and i==0:grip_calibrate()
        contact_records.append({"frame":i+1,"support":support,"before":before,"after":after,"pelvis_correction_h":delta_foot.length/h})
        source_samples.append({b.name:(b.location.copy(),b.rotation_quaternion.copy(),b.scale.copy()) for b in targets.values() if b is not None})
        expected_joints.append({k:world(targets[k]).copy() for k in mapped})
        if i in (0,n//2,n):results.append({"sample":i,"source_frame":f,"right_hand":list(world(targets["hand.R"])),"left_foot":list(world(targets["foot.L"]))})
    # End source evaluation before creating or binding the output action.
    donor_action_name=action.name
    remove_donor(objs)
    assert arm.animation_data.action is None
    scene.render.fps=60;scene.render.fps_base=1
    scene.frame_start=1;scene.frame_end=n
    # Bake every mapped transform including pelvis location. Non-pelvis
    # location and scale are the unchanged rest values. No frame_set in
    # this write phase, so playback cannot contaminate sampled transforms.
    for i,row in enumerate(source_samples,1):
        for name,(loc,rot,sc) in row.items():
            b=arm.pose.bones[name];b.rotation_mode="QUATERNION"
            b.location=loc;b.rotation_quaternion=rot;b.scale=sc
            for prop in ("location","rotation_quaternion","scale"):
                b.keyframe_insert(data_path=prop,frame=i,group=name)
    baked=arm.animation_data.action;assert baked
    baked.name=actor+"_Kevin_"+clip;baked.use_fake_user=True
    replay_errors=[];replay_pts=[];replay_ankles=[]
    for i,expected in enumerate(expected_joints,1):
        scene.frame_set(i);bpy.context.view_layer.update()
        replay_errors.append(max((world(targets[k])-pos).length/h for k,pos in expected.items()))
        replay_ankles.append(max((world(targets[k])-expected[k]).length/h for k in feet))
        replay_pts.extend(points(weighted+weapon_meshes))
    replay_max=max(replay_errors);replay_ankle_max=max(replay_ankles)
    # Fail closed if Blender replay differs from the actual retarget sample.
    # Numerical tolerance is body-height relative, not a visual pass.
    receipt.setdefault("replay_checks",{})[clip]={"max_joint_error_h":replay_max,"max_ankle_error_h":replay_ankle_max,"samples":len(expected_joints),"sampling_action_detached":True,"immediate_segment_alignment_max_deg":max(sample_alignment,default=0)}
    save()
    assert replay_max<.002,(clip,"bake replay mismatch",replay_max)
    # Avoid repeated five-pose exports; continuous video is already available.
    frames=[1,max(1,n//2),n] if clip=="guard" else [max(1,n//2)]
    # Camera covers every replayed frame, not just the midpoint of attack.
    view(22,replay_pts);bpy.context.view_layer.update();main_cam=cam.matrix_world.copy();main_scale=camd.ortho_scale
    for i in frames:
        scene.frame_set(i);bpy.context.view_layer.update()
        vn=[("motion",main_cam,main_scale)]
        if clip=="guard" and i==1:
            p0=world(targets["hand.R"]);cam.location=p0+(front*.85+right*.52+up*.1)*h;aim(cam,p0);camd.ortho_scale=h*.38;bpy.context.view_layer.update();vn.append(("grip",cam.matrix_world.copy(),camd.ortho_scale))
            cam.location=p0+(front*.25-right*.95+up*.12)*h;aim(cam,p0);bpy.context.view_layer.update();vn.append(("grip_other",cam.matrix_world.copy(),camd.ortho_scale))
        nm=clip+"_"+str(i).zfill(4);receipt["fast_samples"].append(capture_pose(nm,i,vn,pv))
    receipt["clips"][clip]={"source_action":donor_action_name,"bake_replay_max_error_h":replay_max,"bake_replay_ankle_max_error_h":replay_ankle_max,"source_stance_residual_max_before_h":max(max(x["before"].values()) for x in contact_records),"source_stance_residual_max_after_h":max(max(x["after"].values()) for x in contact_records),"stance_records":contact_records,"leg_direction_error_max_deg":max(max(x.values()) for x in leg_direction_records),"source_sha256":sha,"source_frames":[f0,f1],"source_fps":fps,"duration_s":duration,"target_action":baked.name,"frames_60fps":n,"mapped_bones":len(mapped),"samples":results,"status":"BAKED_PENDING_FAST_VISUAL"}
    save()
    # Export real animated target GLB privately for continuous fast preview.
    # Temporarily adapt materials for glTF, restore the original scene
    # afterwards. Export only active action and selected actor hierarchy.
    scene.frame_set(1);bpy.context.view_layer.update()
    cd=camd.copy();cd.ortho_scale=main_scale
    co=bpy.data.objects.new("motion_camera",cd);scene.collection.objects.link(co);co.matrix_world=main_cam
    include=set([arm,co]+mesh+weapon_meshes)
    for obj in list(include):
        p=obj.parent
        while p:include.add(p);p=p.parent
    swaps=[];temp_mats={}
    for obj in mesh+weapon_meshes:
        if obj.type!="MESH":continue
        for mi,mat in enumerate(obj.data.materials):
            if not mat:continue
            if mat.name not in temp_mats:
                nm=bpy.data.materials.new("MotionGLTF_"+mat.name);nm.use_nodes=True
                bs=nm.node_tree.nodes.get("Principled BSDF")
                tx=next((x for x in mat.node_tree.nodes if x.type=="TEX_IMAGE" and x.image),None) if mat.use_nodes else None
                if tx:
                    t=nm.node_tree.nodes.new("ShaderNodeTexImage");t.image=tx.image;nm.node_tree.links.new(t.outputs["Color"],bs.inputs["Base Color"])
                else:bs.inputs["Base Color"].default_value=mat.diffuse_color
                temp_mats[mat.name]=nm
            swaps.append((obj,mi,mat));obj.data.materials[mi]=temp_mats[mat.name]
    bpy.ops.object.select_all(action="DESELECT")
    for obj in include:
        if not obj.hide_render or obj.type!="MESH":obj.select_set(True)
    bpy.context.view_layer.objects.active=arm
    nm=clip+"_continuous";glb=pv/(nm+".glb")
    try:
        props=bpy.ops.export_scene.gltf.get_rna_type().properties
        opts={"filepath":str(glb),"export_format":"GLB","use_selection":True,"export_cameras":True,"export_animations":True,"export_frame_range":True,"export_force_sampling":True}
        if "export_animation_mode" in props:
            modes=[x.identifier for x in props["export_animation_mode"].enum_items]
            opts["export_animation_mode"]="ACTIVE_ACTIONS" if "ACTIVE_ACTIONS" in modes else "SCENE"
        bpy.ops.export_scene.gltf(**opts)
    finally:
        for obj,mi,mat in swaps:obj.data.materials[mi]=mat
        bpy.data.objects.remove(co,do_unlink=True)
    # Inspect GLB JSON before browser evaluation: tracks and channels must exist.
    import struct
    data=glb.read_bytes();size,typ=struct.unpack_from("<II",data,12);g=json.loads(data[20:20+size])
    assert g.get("animations") and any(x.get("channels") for x in g["animations"])
    (pv/(nm+".json")).write_text(json.dumps({"preview_glb_sha256":hashlib.sha256(data).hexdigest(),"preview_views":["motion_camera"],"preview_motion":{"action":baked.name,"duration_s":duration,"fps":12}}))
    receipt["clips"][clip]["continuous_glb_animations"]=[{"name":x.get("name"),"channels":len(x.get("channels",[]))} for x in g["animations"]]
    save()
    # Keep clip actions in memory only. A full HD render is a later scoped
    # action after fast grip review, not another premature R2 batch.
receipt["rig_weight_signature_after"]=rig_signature();receipt["rig_weight_signature_before"]=rig_before
assert receipt["rig_weight_signature_after"]==rig_before
receipt["status"]="TRANSFER_BAKED_FAST_SAMPLES_PENDING_VISUAL"
receipt["video_status"]="NOT_RENDERED; R4 requires source-sample replay integrity and visual approval"
save()
