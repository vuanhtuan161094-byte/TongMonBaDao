"""Reloaded joint tests on the private study. 3 axes per bone, independent resets."""
import bpy, numpy as np,json,math,csv
from mathutils import Matrix as M,Quaternion as Q
from pathlib import Path
s=bpy.context.scene;s.frame_set(1)
r=bpy.data.objects['R11.Anatomy'];m=bpy.data.objects['R11.Body'];b=r.pose.bones
def coords(o):
    g=bpy.context.evaluated_depsgraph_get()
    e=o.evaluated_get(g)
    a=np.empty(len(e.data.vertices)*3,np.float32);e.data.vertices.foreach_get('co',a)
    return a.reshape(-1,3).astype(float)
diff=np.max(np.linalg.norm(coords(m)-np.load('anchor.npy'),axis=1))*1000
ref=np.load('skin.npz');N=list(ref['N']);W=ref['W'];V=ref['V']
actual=np.zeros_like(W)
for p in m.data.vertices:
    for g in p.groups:actual[p.index,g.group]=g.weight
assert np.max(abs(actual-W))<1e-6
assert diff<.01
s.frame_set(190)
align={p.name:list(p.head) for p in b}
r.animation_data_clear()
def setrot(p,axis,degrees):
    q=p.bone.matrix_local.to_quaternion();p.rotation_quaternion=q.inverted()@Q(axis,math.radians(degrees))@q
report={'reload_max_mm':float(diff),'vertices':len(V),'faces':len(m.data.polygons),'normalization_error':float(abs(actual.sum(1)-1).max()),'unweighted':int(sum(actual.sum(1)==0)),'bones':len(b),'deform':len(N),'shoulders':{}}
p0=coords(m)
for side,sg in [('Left',1),('Right',-1)]:
    n=side+'Arm';p=b[n];q=p.rotation_quaternion.copy()
    pos=np.array(p.bone.head_local)
    cap=(np.linalg.norm(V-pos,axis=1)<.062)&((V[:,0]-pos[0])*sg>0)&(V[:,2]>pos[2])
    others=(V[:,0]+.057)*sg<-.21
    p.rotation_quaternion=q@p.bone.matrix_local.to_quaternion().inverted()@Q((0,1,0),-sg*math.pi/4)@p.bone.matrix_local.to_quaternion()
    bpy.context.view_layer.update()
    d=np.linalg.norm(coords(m)-p0,axis=1)*1000
    report['shoulders'][side]=dict(samples=int(sum(cap)),over_1mm=int(sum(d[cap]>1)),opposite_peak_mm=float(max(d[others])),median_mm=float(np.median(d[cap])))
    p.rotation_quaternion=q
for p in b:p.matrix_basis=M.Identity(4)
bpy.context.view_layer.update()
base=coords(m);counts=[];meas=json.load(open('alignment.json'))
with open('JX3-R11-74Xuong.csv','w',encoding='utf-8-sig',newline='') as f:
    w=csv.writer(f)
    w.writerow(['Xương','Cha','Loại','X khớp mm ở tư thế R4','Y mm','Z mm','Độ dài mm','Đỉnh có trọng số','Đỉnh dịch >0.1 mm gồm xương con','Đỉnh đối diện dịch >0.1 mm','Độ dịch lớn nhất mm','Mốc tham chiếu','Sai lệch tới mốc đặt mm'])
    for p in b:
        n=p.name
        d=np.zeros(len(V))
        for axis in [(1,0,0),(0,1,0),(0,0,1)]:
            setrot(p,axis,12);bpy.context.view_layer.update()
            d=np.maximum(d,np.linalg.norm(coords(m)-base,axis=1)*1000)
        p.matrix_basis=M.Identity(4)
        direct=int(sum(actual[:,N.index(n)]>0)) if n in N else 0
        sg=1 if n.startswith('Left') else -1 if n.startswith('Right') else 0
        opp=((V[:,0]+.057)*sg<-.045)
        op=int(sum(d[opp]>.1)) if sg else ''
        kind='Biến dạng' if direct else ('Điều khiển gốc' if n=='Root' else 'Đầu mút hoặc điểm gắn')
        origin='Dựng theo cơ thể tham chiếu'
        if n in meas:origin='Mốc ước lượng dưới áo hoặc giày' if n.endswith(('UpLeg','ToeBase')) or n in ('LeftArm','RightArm') else 'Trung vị 3 lát cắt R4'
        counts.append((n,direct,int(sum(d>.1)),op))
        w.writerow([n,p.parent.name if p.parent else '',kind,*np.round(np.array(align[n])*1000,3),round(p.bone.length*1000,3),direct,int(sum(d>.1)),op,round(float(max(d)),4),origin,meas.get(n,'')])
report['tested_axes']=3*len(b)
report['direct_but_static']=[n for n,k,d,o in counts if k and not d]
report['opposite_moved']={n:o for n,k,d,o in counts if o}
report['no_direct']=[n for n,k,d,o in counts if not k]
print(report)
Path('report.json').write_text(json.dumps(report,indent=2))
