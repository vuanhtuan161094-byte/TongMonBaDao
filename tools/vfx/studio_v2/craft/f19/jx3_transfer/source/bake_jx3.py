"""Offline JX3 source audition and 2.5D mesh bake for the existing F19 compositor.
No generated weapon meshes. Private owner supplied archive required; never redistributes it.
Usage: python bake_jx3.py --archive ZIP --f10 ZIP --background PNG --out DIR
"""
import argparse,io,json,hashlib,zipfile,pathlib,math
import numpy as np
from PIL import Image,ImageDraw
from scipy.ndimage import distance_transform_edt,gaussian_filter
import vtk
from vtk.util.numpy_support import numpy_to_vtk,numpy_to_vtkIdTypeArray,vtk_to_numpy
P=argparse.ArgumentParser();P.add_argument('--archive',type=pathlib.Path,required=True);P.add_argument('--f10',type=pathlib.Path,required=True);P.add_argument('--background',type=pathlib.Path,required=True);P.add_argument('--out',type=pathlib.Path,required=True);args=P.parse_args();out=args.out;out.mkdir(exist_ok=True,parents=True);master=out/'master';master.mkdir(exist_ok=True);review=out/'review';review.mkdir(exist_ok=True)
assert hashlib.sha256(args.archive.read_bytes()).hexdigest()=='01a601a38bde90fcb750f8b867750664d8cd78cdce3eebcd928e778e7730cca2','JX3 archive mismatch'
assert hashlib.sha256(args.f10.read_bytes()).hexdigest()=='2e994cc41b497d225ae9d88fd0cf1506bb1a4ad2b5baa3ea15d0e34ee82fa8aa','F10 archive mismatch'
z=zipfile.ZipFile(args.archive);g=json.loads(z.read(next(n for n in z.namelist() if n.endswith('.gltf'))));buf=z.read('buffer.bin')
def acc(i):
 a=g['accessors'][i]; v=g['bufferViews'][a['bufferView']];dt={5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1'}[a['componentType']];k={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']];off=v.get('byteOffset',0)+a.get('byteOffset',0);return np.ndarray((a['count'],k),dtype=dt,buffer=buf,offset=off,strides=(v.get('byteStride',np.dtype(dt).itemsize*k),np.dtype(dt).itemsize)).copy()
ren=vtk.vtkRenderer();ren.SetBackground(0,0,0);ren.SetBackgroundAlpha(0);w=vtk.vtkRenderWindow();w.SetOffScreenRendering(1);w.SetAlphaBitPlanes(1);w.SetMultiSamples(4);w.AddRenderer(ren);w.SetSize(640,1400);cam=ren.GetActiveCamera();cam.SetPosition(0,0,3);cam.SetFocalPoint(0,0,0);cam.SetViewUp(0,1,0);cam.ParallelProjectionOn();cam.SetParallelScale(.55)
record=[]
def snapshot():
 w.Render();f=vtk.vtkWindowToImageFilter();f.SetInput(w);f.SetInputBufferTypeToRGBA();f.ReadFrontBufferOff();f.Update();return vtk_to_numpy(f.GetOutput().GetPointData().GetScalars()).reshape(1400,640,4)[::-1].copy()
def render(idx,flip=False):
 p=g['meshes'][idx]['primitives'][0];x=acc(p['attributes']['POSITION']);uv=acc(p['attributes']['TEXCOORD_0']);tri=acc(p['indices']).reshape(-1,3);m=g['materials'][p['material']];tex=m['pbrMetallicRoughness']['baseColorTexture'];im=g['images'][g['textures'][tex['index']]['source']]['uri'];q=x-x.mean(0);_,_,v=np.linalg.svd(q,full_matrices=False);q=q@v.T;ext=np.ptp(q,axis=0);q=q[:,[1,0,2]];q[:,1]*=-1
 if flip:q[:,:2]*=-1
 q-=(q.min(0)+q.max(0))/2;q/=max(ext)
 poly=vtk.vtkPolyData();pts=vtk.vtkPoints();pts.SetData(numpy_to_vtk(np.ascontiguousarray(q),deep=True));poly.SetPoints(pts);cells=vtk.vtkCellArray();cells.SetData(numpy_to_vtkIdTypeArray(np.arange(0,len(tri)*3+1,3,dtype=np.int64),deep=True),numpy_to_vtkIdTypeArray(tri.astype(np.int64).ravel(),deep=True));poly.SetPolys(cells);uv[:,1]=1-uv[:,1];poly.GetPointData().SetTCoords(numpy_to_vtk(uv,deep=True));norm=vtk.vtkPolyDataNormals();norm.SetInputData(poly);norm.SplittingOff();norm.ConsistencyOn();norm.Update();pd=norm.GetOutput();mapper=vtk.vtkPolyDataMapper();mapper.SetInputData(pd);a=vtk.vtkActor();a.SetMapper(mapper);a.GetProperty().SetAmbient(.64);a.GetProperty().SetDiffuse(.53);a.GetProperty().SetSpecular(.23);a.GetProperty().SetSpecularPower(32)
 image=Image.open(io.BytesIO(z.read(im))).convert('RGBA');r=np.array(image);d=vtk.vtkImageData();d.SetDimensions(image.width,image.height,1);d.GetPointData().SetScalars(numpy_to_vtk(np.ascontiguousarray(r[::-1].reshape(-1,4)),deep=True,array_type=vtk.VTK_UNSIGNED_CHAR));tx=vtk.vtkTexture();tx.SetInputData(d);tx.InterpolateOn();a.SetTexture(tx);ren.AddActor(a);raw=snapshot()
 # Normal-derived Fresnel mask on the real mesh, not a screen outline alone.
 normals=vtk_to_numpy(pd.GetPointData().GetNormals());rim=np.power(1-np.abs(normals[:,2]),2.5);color=np.uint8(np.clip(rim*255,0,255));pd.GetPointData().SetScalars(numpy_to_vtk(np.repeat(color[:,None],3,1),deep=True,array_type=vtk.VTK_UNSIGNED_CHAR));mapper.SetColorModeToDirectScalars();mapper.ScalarVisibilityOn();a.SetTexture(None);a.GetProperty().SetAmbient(1);a.GetProperty().SetDiffuse(0);a.GetProperty().SetSpecular(0);rimimg=snapshot()[:,:,0]/255.;ren.RemoveActor(a)
 # Neutral geometry pass + original textured render. Color/coverage authored separately.
 alpha=raw[:,:,3]/255.;mask=alpha>.04;ys,xs=np.where(mask);box=(xs.min(),ys.min(),xs.max()+1,ys.max()+1);dist=distance_transform_edt(mask);edge=np.exp(-dist/3.5)*mask;lum=np.clip((raw[:,:,:3]/255.)@np.array([.2126,.7152,.0722]),0,1);detail=np.clip(lum+.20*(lum-gaussian_filter(lum,3)),0,1);surface=np.clip(.68*rimimg+.55*edge,0,1)*mask
 record.append({'mesh_index':idx,'draw_call':g['meshes'][idx]['name'],'triangles':len(tri),'texture':im,'texture_sha256':hashlib.sha256(z.read(im)).hexdigest(),'texture_size':list(image.size),'original_positions_uv_indices_unchanged':True,'orientation':'rigid PCA alignment, uniform scale; no source mesh deformation'})
 Image.fromarray(raw).save(review/f'jx_{idx}_original.png');return raw,alpha,detail,surface,box

def material(raw,alpha,detail,surface,box,accent,case=False):
 # R9.3 adaptation: texture-derived density and actual normal rim, stable core silhouette.
 # High frequency pigment remains visible; broad body is translucent, rim stays readable.
 h,w=alpha.shape;y=np.arange(h)[:,None]/h;focus=(np.exp(-((y-.76)/.095)**2) if not case else np.exp(-((y-.56)/.16)**2))
 flow=.5+.5*np.sin(y*20+np.sin(np.arange(w)[None,:]/43)*.55)
 strength=np.clip(.30+.64*detail+.40*surface+.16*focus,0,1)
 cov=alpha*np.clip(.39+.45*detail+.32*surface+.18*focus,0,.95)
 col=np.array(accent);white=np.array([.95,.98,1.]);base=np.stack([strength]*3,-1);rgb=(col[None,None,:]*(.24+.76*base)+white[None,None,:]*(.49*surface[:,:,None]+.17*focus[:,:,None]))
 rgb=np.clip(rgb*(.88+.12*flow[:,:,None]),0,1);rgb*=np.clip(.79+.46*detail[:,:,None],0,1.2);rgb=np.clip(rgb,0,1)
 return Image.fromarray(np.uint8(np.dstack([rgb,cov])*255),'RGBA').crop(box),Image.fromarray(np.uint8(surface*255),'L').crop(box)

def fit(im,sz,height,center_y,center_x=None):
 scale=height/im.height;im=im.resize((max(1,round(im.width*scale)),height),Image.Resampling.LANCZOS);dst=Image.new(im.mode,sz);x=int((center_x if center_x is not None else sz[0]/2)-im.width/2);y=int(center_y-height/2);dst.paste(im,(x,y));return dst
# Five actually distinct source forms, two genuine jian and three narrow blade/dao forms.
# Two instances of each material variant are cosmetic; do not call ten unique meshes.
ids=[174,141,311,291,13];flips={291,311,13};colors=[(.63,.89,.78),(.97,.79,.70),(.98,.89,.66),(.86,.92,1.),(.61,.86,1.)];bases={i:render(i,i in flips) for i in ids}
for group,idx in enumerate(ids):
 for j in range(2):
  # The alternate instance uses a distinct original mesh from the same source set rather than regenerating a sword.
  k=idx if j==0 else ids[(group+1)%len(ids)];raw,alpha,detail,rim,box=bases[k];col=colors[group];im,mask=material(raw,alpha,detail,rim,box,col);im=fit(im,(320,1152),1099,587.5);mask=fit(mask,(320,1152),1099,587.5);n=group*2+j;im.save(master/f'sword_{n:02d}.png');(out/f'sword_{n:02d}.rgba').write_bytes(im.tobytes());(out/f'sword_{n:02d}.rim').write_bytes(mask.tobytes())
# Source #12 is an icy elongated decorative prop. It is NOT a pre-existing articulated sword case.
# Use the actual texture/silhouette as a closed shell candidate and split its baked silhouette for opening audition.
raw,alpha,detail,rim,box=render(12,False);im,mask=material(raw,alpha,detail,rim,box,(.60,.86,1.),True);shell=fit(im,(512,768),655,361.5);shell.save(master/'closed_source.png')
# Independent left/right surface coverage derived from original source, not generated SVG/primitive parts.
a=np.array(shell);xx=np.arange(512)[None,:];left=a.copy();right=a.copy();left[:,:,3]=(left[:,:,3]*np.clip((276-xx)/26,0,1)).astype(np.uint8);right[:,:,3]=(right[:,:,3]*np.clip((xx-236)/26,0,1)).astype(np.uint8)
# Narrow original central seam retains silhouette; root at original R3 hinge.
sp=a.copy();sp[:,:,3]=(sp[:,:,3]*np.exp(-((xx-256)/25)**2)*.72).astype(np.uint8);clasp=a.copy();yy=np.arange(768)[:,None];clasp[:,:,3]=(clasp[:,:,3]*np.exp(-((xx-256)/37)**2-((yy-615)/48)**2)).astype(np.uint8)
for i,imarr in enumerate([sp,left,right,clasp]):
 (out/f'master_{i}.rgba').write_bytes(imarr.tobytes());Image.fromarray(imarr).save(master/f'case_{i}.png')
with zipfile.ZipFile(args.f10) as f:
 def img(n,mode):return Image.open(io.BytesIO(f.read(n))).convert(mode)
 for n,mode,file in [('Seal.png','RGB','source_seal.rgb'),('F10-Masks.png','L','source_masks.gray')]: (out/file).write_bytes(img(n,mode).tobytes())
 for i in [5,6,7,8,10,11,13,14,15,16]:(out/f'atlas_{i:02d}.rgb').write_bytes(img(f'AT{i:02d}.png','RGB').tobytes())
 (out/'core.hpp').write_bytes(f.read('core.hpp'))
bg=Image.open(args.background).convert('RGB');assert bg.size==(1280,720);(out/'background.rgb').write_bytes(bg.tobytes())
(out/'source_receipt.json').write_text(json.dumps({'archive_sha256':hashlib.sha256(args.archive.read_bytes()).hexdigest(),'render':'VTK offscreen textured mesh + normal mask; fixed orthographic source pose; actual 3D source baked to 2D','master_ids':ids,'case_source':12,'source':record,'disposition':'private offline source audition; rights/native/master approval pending; source case is a split-sprite concept, not articulated 3D','no_svg':True},indent=2))
print('baked',len(record),'source meshes',flush=True)
