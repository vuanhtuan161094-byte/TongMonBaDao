import bpy,numpy as np
s=bpy.context.scene
np.savez('target.npz',**{o.name:np.array([v.co[:] for v in o.data.vertices]) for o in s.objects if o.type=='MESH'})
