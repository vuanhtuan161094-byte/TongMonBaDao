"""Seamless, opaque body-study shell, scale in metres. Author in T pose."""
import vtk,json,numpy as np
from vtk.util.numpy_support import vtk_to_numpy,numpy_to_vtk
from scipy.interpolate import PchipInterpolator
from pathlib import Path
J={k:np.array(p[0]) for k,p in json.load(open('rig.json')).items()}
C=-.057
h=.003
start=np.array([-.77,-.266,-.025]);end=np.array([.66,.120,1.63])
shape=np.ceil((end-start)/h).astype(int)
U=np.full(tuple(shape),.12,dtype=np.float32)
def patch(lo,hi,func,blend):
    d=blend+h*2
    a=np.maximum(0,((lo-d-start)/h).astype(int));b=np.minimum(shape,((hi+d-start)/h).astype(int)+1)
    idx=tuple(slice(i,j) for i,j in zip(a,b))
    v=U[idx];p=np.ogrid[idx]
    val=func(*(start[i]+h*x.astype(np.float32) for i,x in enumerate(p)))
    v[:]=np.minimum(v,val)-.25/blend*np.maximum(blend-np.abs(v-val),0)**2
def egg(c,r,k=.014):
    c=np.array(c);r=np.array(r)
    def f(*p):
        return (np.sqrt(sum(((x-y)/a)**2 for x,y,a in zip(p,c,r)))-1)*min(r)
    patch(c-r,c+r,f,k)
def link(a,b,r,t,k=.012):
    ab=b-a
    def f(*p):
        u=np.clip(sum((q-x)*v for q,x,v in zip(p,a,ab))/np.dot(ab,ab),0,1)
        return np.sqrt(sum((q-x-u*v)**2 for q,x,v in zip(p,a,ab)))-r-u*(t-r)
    patch(np.minimum(a,b)-max(r,t),np.maximum(a,b)+max(r,t),f,k)
def profile(rows,k=.02):
    table=np.array(rows);lo,hi=table[0,0],table[-1,0]
    def f(x,y,z):
        a,b,w,d=np.moveaxis(PchipInterpolator(table[:,0],table[:,1:])(z.clip(lo,hi)),3,0)
        return np.maximum((np.sqrt(((x-a)/w)**2+((y-b)/d)**2)-1)*np.minimum(w,d),np.maximum(lo-z,z-hi))
    patch(np.array([min(table[:,1]-table[:,3]),min(table[:,2]-table[:,4]),lo]),np.array([max(table[:,1]+table[:,3]),max(table[:,2]+table[:,4]),hi]),f,k)
profile([(z,C,y,w,d) for z,y,w,d in [
 (.747,-.090,.026,.034),(.769,-.087,.073,.066),(.812,-.082,.123,.084),(.848,-.082,.128,.087),
 (.907,-.086,.113,.08),(.980,-.079,.088,.064),(1.028,-.075,.083,.062),(1.092,-.079,.095,.068),
 (1.169,-.089,.118,.083),(1.222,-.082,.122,.089),(1.271,-.068,.123,.072),
 (1.299,-.062,.112,.06),(1.326,-.062,.067,.043),(1.352,-.066,.041,.038),(1.402,-.07,.036,.035),(1.438,-.069,.038,.033)]])
# Single opaque helmet and inset chin profile.
profile([(z,C,y,w,d) for z,y,w,d in [(1.384,-.116,.018,.028),(1.398,-.105,.041,.054),(1.438,-.086,.065,.079),(1.50,-.078,.076,.09),(1.545,-.076,.064,.077),(1.572,-.074,.039,.048),(1.583,-.074,.009,.012)]],.011)
for side,sg in [('Left',1),('Right',-1)]:
    A,E,W,H,K,L,T=[J[side+n] for n in ['Arm','ForeArm','Hand','UpLeg','Leg','Foot','ToeBase']]
    egg(A,[.052,.051,.048],.024)
    link(J[side+'Shoulder'],A,.039,.041,.019)
    def along(a,b,q):return a+(b-a)*q
    link(A,along(A,E,.42),.041,.037,.014)
    link(along(A,E,.37),E,.037,.029,.010)
    link(E,along(E,W,.30),.029,.031,.009)
    link(along(E,W,.3),W,.031,.018,.008)
    egg(W+[sg*.043,.002,-.005],[.047,.036,.016],.008)
    link(W,W+[sg*.05,0,-.005],.018,.015,.006)
    for finger in ['Thumb','Index','Middle','Ring','Pinky']:
        a,b,c,d=[J[side+'Hand'+finger+str(i)] for i in range(1,5)]
        q=.007 if finger!='Thumb' else .008
        if finger=='Pinky':q=.0062
        link(a-[sg*.016,0,0],a,q*1.4,q,.004)
        link(a,b,q,q*.92,.002);link(b,c,q*.92,q*.84,.002);link(c,d,q*.84,q*.79,.002)
    x,y,z=H
    profile([(L[2]-.04,L[0],L[1],.02,.026),(L[2],L[0],L[1],.023,.029),
        (.164,L[0],L[1],.023,.026),(.257,L[0]-.004*sg,L[1]-.006,.034,.042),
        (.321,L[0]-.010*sg,-.068,.041,.047),(.38,K[0],-.088,.036,.038),
        (K[2],K[0],K[1],.038,.043),(.472,K[0],-.093,.04,.046),
        (.587,x+.016*sg,-.091,.048,.056),(.69,x+.010*sg,-.091,.055,.066),
        (.765,x+.007*sg,y*.65-.026,.061,.074),(.825,x,y*.50-.038,.059,.068),(.862,x,y*.50-.038,.04,.04)],.019)
    egg(L+[0,0,-.045],[.031,.039,.051],.011)
    link(L+[0,-.012,-.008],T,.025,.027,.016)
    egg(T+[0,-.010,-.010],[.036,.061,.025],.014)
    egg((L+T)*.5+[0,0,-.028],[.031,.075,.025],.01)
# Flat load-bearing soles.
U[:]=np.maximum(U,-(start[2]+np.arange(shape[2])*h)[None,None,:])
img=vtk.vtkImageData();img.SetDimensions(*map(int,shape));img.SetSpacing(h,h,h);img.SetOrigin(*start)
img.GetPointData().SetScalars(numpy_to_vtk(U.ravel(order='F'),deep=True))
prev=img
def stage(obj,**kw):
    global prev
    obj.SetInputData(prev)
    for method,val in kw.items():getattr(obj,'Set'+method)(val)
    obj.Update();prev=obj.GetOutput()
mc=vtk.vtkFlyingEdges3D();mc.SetValue(0,0);stage(mc,ComputeNormals=False)
print('initial',prev.GetNumberOfPoints(),flush=True)
stage(vtk.vtkPolyDataConnectivityFilter(),ExtractionMode=vtk.VTK_EXTRACT_LARGEST_REGION)
stage(vtk.vtkCleanPolyData())
stage(vtk.vtkQuadricDecimation(),TargetReduction=1-26000/prev.GetNumberOfPoints(),VolumePreservation=True)
stage(vtk.vtkWindowedSincPolyDataFilter(),NumberOfIterations=14,PassBand=.098,NormalizeCoordinates=True)
stage(vtk.vtkPolyDataNormals(),Consistency=True,AutoOrientNormals=True,Splitting=False)
v=vtk_to_numpy(prev.GetPoints().GetData());f=vtk_to_numpy(prev.GetPolys().GetData()).reshape(-1,4)[:,1:]
print('final',v.min(0),v.max(0),len(v),len(f),flush=True)
np.savez('shell.npz',V=v,F=f)
