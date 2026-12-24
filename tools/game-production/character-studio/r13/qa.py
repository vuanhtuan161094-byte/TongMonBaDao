from compare import *
result={}
for n in range(12):
 a,b=pair(n);m={}
 if n<4:
  m['join_max_mm']=[float(np.linalg.norm(p[0]-p[-1],axis=1).max()*1000) for p in (a,b)]
  m['join_vertex1125_mm']=[float(np.linalg.norm(p[0,1125]-p[-1,1125])*1000) for p in (a,b)]
  m['period_error_mm']=float(np.max(abs(b[period[n]:]-b[:-period[n]]))*1000) if n>=2 else None
  m['contacts']={}
  for side in limbs:
   ids=np.array(labels[side[0]+'_leg']);ids=ids[V[ids,2]<.08]
   for version,p in enumerate((a,b)):
    q=p[:,ids].copy();on=np.ones(len(q),bool)
    if n>=2:
     for i in range(len(q)):
      f,L,speed,w=step(n,i,side)
      on[i]=abs(f)<=w;q[i,:,1]-=speed*f
    ab=q[on].mean(1)[:,:2]
    m['contacts'][side+str(version)]=dict(frames=int(on.sum()),centroid_span_mm=float(np.linalg.norm(ab-ab[0],axis=1).max()*1000),sole_height_range_mm=[float(x*1000) for x in np.percentile(q[on,:,2].min(1),[0,100])])
 ids=np.array(labels['R_arm']);ids=ids[V[ids,2]<.84]
 if n==0:ref={}
 variation=0.
 for idx in [10556,10646,10711]:
  d=np.linalg.norm(b[:,ids]-b[:,idx:idx+1],axis=-1)
  ref.setdefault(idx,d[0])
  variation=max(variation,np.max(abs(d-ref[idx])))
 m['grip_variation_mm']=float(variation*1000)
 m['blade_min_mm']=float(b[:,10556:10837,2].min()*1000)
 result[n]=m
print(json.dumps(result,indent=1))
