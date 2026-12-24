# Knee and hem envelopes in pelvis coordinates. The inner lining follows the legs
# while the outer fabric stays beyond the same ellipse.
levels=np.linspace(0,1,23);phi=np.arange(60)*np.pi/30
fac=[];tex=[]
for j in range(len(levels)-1):
 for k in range(60):
  a,b=60*j+k,60*j+(k+1)%60
  fac.extend([(a,b,b+60),(a,b+60,a+60)])
  u=.11 if j==21 else .42 if j==20 else .80
  tex.extend([[(u,.5)]*3]*2)
item=dict(F=fac,uv=tex,tex=np.array([[[.68,.48,.26,1],[.29,.20,.39,1],[.275,.215,.37,1]]]))
prepare(item);src.append(item)
def cloth(legs,hip,D,ids,i,lag,wave,phase,num):
 R,L=[(np.array(row)-hip)@D for row in legs]
 def curve(leg,k):
  u=ramp(k,.0,.60);v=ramp(k,.55,1.06)
  return comb(comb(leg[0],leg[1],u),leg[2],v)
 def axes(k):
  a,b=curve(R,k),curve(L,k)
  q=(a+b)*.5;q[:,2]=-.011-k*.567
  delta=.5*np.abs(a-b)
  size=np.clip(k*4,0,1)
  rx=delta[:,0]*1.12+.087+.025*k+.017*size
  ry=delta[:,1]*1.11+.115+.012*k+.014*size
  return q,rx,ry
 q,x,y=axes(levels)
 fl=1+np.cos(12*phi[None,:]+levels[:,None]*.76)*.059*levels[:,None]
 panel=np.stack([x[:,None]*np.cos(phi)*fl*.86,y[:,None]*np.sin(phi)*fl*.77,.022*levels[:,None]*np.cos(6*phi)[None,:]],2)
 panel+=q[:,None,:]
 panel=hip+panel.reshape(-1,3)@D.T
 # Support long, low topology sheets with a little extra clearance at the knees.
 a=V[ids]-pel
 k=np.clip((-a[:,2]-.024)/.646,0,1)
 q,x,y=axes(k)
 d=a[:,:2];rho=np.sqrt(((d/[.155,.15])**2).sum(1))
 d=d/np.maximum(rho[:,None],.03)
 r=np.clip(rho-.18,1.24,1.48)
 outer=a.copy()
 outer[:,:2]=q[:,:2]+np.stack([x,y],1)*d*r[:,None]/[.155,.15]
 outer[:,2]+=k*(.063+.078*np.linalg.norm(L[-1]-R[-1]))
 outer[:,:2]=comb(outer[:,:2],a[:,:2]+q[:,:2],.31*ramp(rho,1.4,2.3))
 outer[:,2]+=ramp(k,.5,1.)*(.019*np.cos(6*np.arctan2(d[:,0],d[:,1])+(phase if num<4 else .11*i))+.018)
 outer=comb(a,outer,ramp(k,-.12,.12))
 outer=hip+outer@D.T+ramp(k,.45,1)[:,None]*(lag*.35+[0,.026+.014*wave(.13),0])
 return panel,outer
