"""Test centres against the rest shell. Positive clearance means inside."""
import vtk,json,csv,numpy as np
from vtk.util.numpy_support import numpy_to_vtk,numpy_to_vtkIdTypeArray
from pathlib import Path
a=np.load('skin.npz');V=a['V'];F=a['F']
mesh=vtk.vtkPolyData();p=vtk.vtkPoints();p.SetData(numpy_to_vtk(V,deep=True));mesh.SetPoints(p)
c=vtk.vtkCellArray()
c.SetCells(len(F),numpy_to_vtkIdTypeArray(np.c_[np.full(len(F),3),F].astype('int64').ravel(),deep=True))
mesh.SetPolys(c)
edges=vtk.vtkFeatureEdges();edges.SetInputData(mesh);edges.FeatureEdgesOff();edges.ManifoldEdgesOff();edges.NonManifoldEdgesOn();edges.BoundaryEdgesOn();edges.Update()
bad=edges.GetOutput().GetNumberOfCells()
print('Nonmanifold or open edges',bad)
d=vtk.vtkImplicitPolyDataDistance();d.SetInput(mesh)
B=json.load(open('rig.json'));dist={n:round(-d.EvaluateFunction(pt)*1000,3) for n,(pt,_) in B.items()}
print('Outside',[(k,v) for k,v in dist.items() if v<0])
print('deform min',min((dist[n],n) for n in a['N']))
path=Path('JX3-R11-74Xuong.csv')
with path.open(encoding='utf-8-sig') as f:rows=list(csv.reader(f))
assert len(rows)==75
with path.open('w',encoding='utf-8-sig',newline='') as f:
    w=csv.writer(f);w.writerow(rows[0][:13]+['Khoảng cách có dấu tới bề mặt R11 ở T-pose (mm), dương là bên trong'])
    for row in rows[1:]:w.writerow(row[:13]+[dist[row[0]]])
Path('inside.json').write_text(json.dumps(dict(bad_edges=bad,depth_mm=dist),indent=2))
