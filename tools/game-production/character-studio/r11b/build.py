import bpy,numpy as np,json,math,sys
from pathlib import Path
from mathutils import Vector as V,Quaternion as Q,Matrix as M
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
D=np.load('skin.npz');J=json.load(open('rig.json'));F=D['F'].tolist()
P={k:V(p[0]) for k,p in J.items()}
T={k:V(p) for k,p in json.load(open('marks.json')).items()}
def mesh(name,v,f):
    d=bpy.data.meshes.new(name);d.from_pydata(v,[],f);d.update()
    o=bpy.data.objects.new(name,d);s.collection.objects.link(o)
    for poly in d.polygons:poly.use_smooth=True
    return o
body=mesh('R11.Body',D['V'].tolist(),F)
r=bpy.data.objects.new('R11.Anatomy',bpy.data.armatures.new('R11'))
s.collection.objects.link(r);r.show_in_front=True;r.data.display_type='OCTAHEDRAL'
bpy.context.view_layer.objects.active=r;r.select_set(True);bpy.ops.object.mode_set(mode='EDIT')
E=r.data.edit_bones
def endpoint(n):
    sequence=['Hips','Spine','Spine1','Spine2','Neck','Head']
    if n in sequence[:-1]:return P[sequence[sequence.index(n)+1]]
    if n=='Head':return P[n]+V((0,0,.135))
    if n=='Root':return P[n]+V((0,.095,0))
    if n.startswith('hand_') or 'Prop' in n:return P[n]+V((0,-.034,0))
    if n[-1].isdigit():
        if n.endswith('4'):return P[n]+.33*(P[n]-P[n[:-1]+'3'])
        return P[n[:-1]+str(int(n[-1])+1)]
    side='Left' if n.startswith('Left') else 'Right'
    k=n[len(side):].replace('Roll','')
    if k=='ToeBase':return P[n]+V((0,-.041,-.002))
    return P[side+dict(Shoulder='Arm',Arm='ForeArm',ForeArm='Hand',Hand='HandMiddle1',UpLeg='Leg',Leg='Foot',Foot='ToeBase')[k]]
for n in P:
    e=E.new(n);e.head=P[n];e.tail=endpoint(n);e.use_deform=n in D['N']
    assert e.length>.001
for n,(_,parent) in J.items():
    if parent:E[n].parent=E[parent]
bpy.ops.object.mode_set(mode='OBJECT')
def bind(o,W,names):
    for i,name in enumerate(names):
        g=o.vertex_groups.new(name=str(name))
        for k in np.nonzero(W[:,i])[0]:g.add([int(k)],float(W[k,i]),'REPLACE')
    mod=o.modifiers.new('Dual quaternion','ARMATURE');mod.object=r;mod.use_deform_preserve_volume=True
    o.parent=r
bind(body,D['W'],D['N'])
b=r.pose.bones
def reset():
    for p in b:p.rotation_mode='QUATERNION';p.matrix_basis=M.Identity(4)
def apply(n,q):
    a=r.data.bones[n].matrix_local.to_quaternion()
    b[n].rotation_quaternion=a.inverted()@q@a
def rot(axis,degrees):return Q(axis,math.radians(degrees))
X,Y,Z=(1,0,0),(0,1,0),(0,0,1)
def align():
    reset()
    for side in ['Left','Right']:
        for seq in [('Arm','ForeArm','Hand'),('UpLeg','Leg','Foot','ToeBase')]:
            parent=Q()
            for k,n in zip(seq,seq[1:]):
                u=side+k;v=side+n
                orient=(P[v]-P[u]).rotation_difference(T[v]-T[u])
                apply(u,parent.inverted()@orient)
                parent=orient
            if seq[0]=='Arm':
                # Aim the palm towards the visible finger base, independent of elbow swing.
                sg=1 if side=='Left' else -1
                aim=V((.125 if sg>0 else .045,-.066,-1))
                orient=V((sg,0,0)).rotation_difference(aim)
                apply(side+'Hand',parent.inverted()@orient)
    bpy.context.view_layer.update()
def coords(o):
    e=o.evaluated_get(bpy.context.evaluated_depsgraph_get())
    a=np.empty(len(e.data.vertices)*3,np.float32);e.data.vertices.foreach_get('co',a)
    return a.reshape(-1,3).astype(float)
def put(o,a):
    o.data.vertices.foreach_set('co',np.ascontiguousarray(a,dtype=np.float32).ravel())
    o.data.update();bpy.context.view_layer.update()
align()
residual={n:round(1000*(b[n].head-t).length,4) for n,t in T.items()}
print('fit mm',residual)
Path('alignment.json').write_text(json.dumps(residual,indent=1))
# Separate source-only limb copies for the elbow and knee skin trial. Invert each posed
# dual-quaternion transform by sampling its affine basis, without altering any source point.
parts=json.load(open('parts.json'));trial={}
for key,(vs,fs) in parts.items():
    side='Left' if key[0]=='L' else 'Right'
    arm=key.endswith('arm')
    names=[side+n for n in (['Arm','ForeArm','Hand'] if arm else ['UpLeg','Leg','Foot','ToeBase'])]
    o=mesh('R4.'+key,vs,fs);A=np.array(vs);W=np.zeros((len(A),len(names)))
    def ramp(x):
        t=np.clip(x,0,1);return t*t*(3-2*t)
    e=T[names[1]];w=T[names[2]]
    hi=ramp((A[:,2]-e.z)/(.084 if arm else .128)+.5)
    low=ramp((w.z-A[:,2])/(.061 if arm else .090)+.5)
    W[:,0]=hi;W[:,1]=1-hi-low;W[:,2]=low
    if not arm:
        toe=ramp((w.y-A[:,1]-.076)/.055)
        W[:,3]=low*toe;W[:,2]-=W[:,3]
    bind(o,W,names)
    put(o,np.zeros_like(A));origin=coords(o);ax=[]
    for axis in np.eye(3):
        put(o,np.zeros_like(A)+axis);ax.append(coords(o)-origin)
    put(o,np.linalg.solve(np.stack(ax,axis=2),(A-origin)[:,:,None])[:,:,0])
    trial[key]=float(np.linalg.norm(coords(o)-A,axis=1).max()*1000)
    o.hide_render=True;o.hide_set(True)
Path('limbs.json').write_text(json.dumps(trial))
print('roundtrip mm',trial)
assert max(trial.values())<.01
# Continuous laboratory joint exercises. No combat or garment motion.
def pose(raise_deg=22,flex=0,wrist=0,fingers=0,leg=0,knee=0,ankle=0,toe=0,yaw=0,nod=0,roll=0,which='Left'):
    reset()
    for side,sg in [('Left',1),('Right',-1)]:
        clav=max(0,(raise_deg-40)*.225)
        apply(side+'Shoulder',rot(Y,-sg*clav))
        apply(side+'Arm',rot(Y,sg*(90-raise_deg+clav)))
        apply(side+'ForeArm',rot(Z,-sg*flex))
        apply(side+'ForeArmRoll',rot(X,sg*roll*.5))
        apply(side+'Hand',rot(X,sg*roll)@rot(Y,sg*wrist))
        for finger in ['Index','Middle','Ring','Pinky','Thumb']:
            for j,ang in enumerate([43,58,32],1):
                q=rot(Y,sg*ang*fingers)
                if finger=='Thumb':q=rot(Z,sg*[7,14,12][j-1]*fingers)@rot(Y,sg*15*fingers)
                apply(side+'Hand'+finger+str(j),q)
        if side==which:
            apply(side+'UpLeg',rot(X,-leg))
            apply(side+'Leg',rot(X,knee))
            apply(side+'Foot',rot(X,-ankle))
            apply(side+'ToeBase',rot(X,-toe))
    for name,amount in [('Spine',.22),('Spine1',.36),('Spine2',.42)]:apply(name,rot(Z,yaw*amount))
    apply('Neck',rot(Z,-yaw*.36)@rot(X,nod*.5));apply('Head',rot(X,nod*.5))
def key(f):
    for p in b:p.keyframe_insert('rotation_quaternion',frame=f,group=p.name)
for f,kw in [(1,{}),(17,dict(raise_deg=92)),(25,dict(raise_deg=115)),(39,dict(raise_deg=33)),(54,dict(raise_deg=33,flex=103,wrist=-12,fingers=.88,roll=45)),(62,dict(raise_deg=33,flex=88,wrist=16,fingers=.14,roll=-35)),(73,{}),(89,dict(leg=66,knee=87,ankle=18,toe=15,raise_deg=40)),(103,{}),(119,dict(leg=65,knee=88,ankle=16,toe=12,which='Right',raise_deg=40)),(133,{}),(146,dict(yaw=-30,nod=15)),(160,dict(yaw=32,nod=-12)),(173,{})]:
    pose(**kw);key(f)
align();key(190)
s.frame_start=1;s.frame_end=173;s.render.fps=24
for f,n in [(1,'Ready'),(17,'Abduction'),(25,'Overhead'),(54,'Elbows and curl'),(62,'Wrist rotation'),(89,'Left leg'),(119,'Right leg'),(146,'Spine and neck'),(190,'R4 alignment only')]:s.timeline_markers.new(n,frame=f)
for fc in r.animation_data.action.fcurves:
    for pt in fc.keyframe_points:pt.interpolation='BEZIER';pt.handle_left_type=pt.handle_right_type='AUTO_CLAMPED'
s.frame_set(1)
r.animation_data.action.name='R11 | joint laboratory'
exec(open('studio.py').read())
s.frame_set(1)
np.save('anchor.npy',coords(body))
bpy.ops.wm.save_as_mainfile(filepath=str(Path('JX3-R11.blend').resolve()),compress=True)
