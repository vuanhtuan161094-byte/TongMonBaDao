# A clinical matte finish. Gold rings mark bend zones on the body mesh.
s.world=bpy.data.worlds.new('Ink');s.world.color=(.011,.021,.041)
def finish(name,color,glow=False):
    m=bpy.data.materials.new(name);m.use_nodes=True;m.diffuse_color=(*color,1)
    tree=m.node_tree
    if glow:
        e=tree.nodes.new('ShaderNodeEmission');e.inputs[0].default_value=(*color,1);e.inputs[1].default_value=2.1
        tree.links.new(e.outputs[0],tree.nodes.get('Material Output').inputs[0])
    else:
        p=tree.nodes.get('Principled BSDF');p.inputs[0].default_value=(*color,1)
        p.inputs['Roughness'].default_value=.53
    return m
def ramp2(x):
    t=np.clip(x,0,1)
    return t*t*(3-2*t)
m=finish('Porcelain | articulated study',(.25,.44,.57))
body.data.materials.append(m)
tree=m.node_tree;c=tree.nodes.new('ShaderNodeVertexColor');c.layer_name='Zones'
tree.links.new(c.outputs[0],tree.nodes.get('Principled BSDF').inputs[0])
attr=body.data.color_attributes.new(name='Zones',type='FLOAT_COLOR',domain='POINT')
v=D['V'];x,y,z=v.T
a=np.abs(x+.057)
colors=np.zeros((len(v),4));colors[:]=[.32,.54,.66,1]
colors[(z<.96)&(z>.735)]=[.068,.164,.235,1]
colors[(z<.142)]=[.084,.19,.26,1]
colors[(z>1.395)]=[.54,.68,.73,1]
for side,sg in [('Left',1),('Right',-1)]:
    def center(n):return np.array(P[side+n])
    band=(x+.057)*sg>0
    el=center('ForeArm')[0];wr=center('Hand')[0]
    colors[band&(sg*(x-wr)>-.017)]=[.53,.73,.75,1]
    for n,rad in [('Arm',.071),('ForeArm',.042),('Leg',.062),('Foot',.035),('Hand',.026)]:
        dist=np.linalg.norm(v-center(n),axis=1)
        t=ramp2((rad+.020-dist)/.026)[:,None]
        colors[:]=colors*(1-t)+np.array([.028,.42,.43,1])*t
    for axis,pos,w in [(x,el,.012),(x,wr,.007),(z,center('Leg')[2],.011),(z,center('Foot')[2],.010)]:
        t=ramp2(1-np.abs(axis-pos)/w)[:,None]*band[:,None]
        colors[:]=colors*(1-t)+np.array([.99,.52,.12,1])*t
attr.data.foreach_set('color',colors.astype(np.float32).ravel())
for k in parts:bpy.data.objects['R4.'+k].data.materials.append(finish('Source '+k,(.95,.54,.20)))
for loc,power,col,size in [((-2,-3,3.6),310,(1,.91,.8),2.4),((2,-1,2.1),115,(.63,.81,1),2.2),((.7,1.7,2.45),295,(.59,.84,1),1.55)]:
    bpy.ops.object.light_add(type='AREA',location=loc)
    ob=bpy.context.object;ob.data.energy=power;ob.data.color=col;ob.data.size=size;ob.data.shape='DISK'
    ob.rotation_euler=(V((-.057,-.08,.87))-V(loc)).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add()
cam=s.camera=bpy.context.object;cam.data.type='ORTHO';cam.data.ortho_scale=1.86;cam.location=(-.057,-7,.84)
cam.rotation_euler=(math.pi/2,0,0)
s.render.engine='CYCLES';s.cycles.samples=5;s.cycles.use_denoising=False;s.cycles.max_bounces=1
s.render.resolution_percentage=100;s.render.use_persistent_data=True;s.render.image_settings.file_format='PNG';s.render.image_settings.compression=10
s.render.resolution_x=560;s.render.resolution_y=640
bpy.ops.object.select_all(action='DESELECT');bpy.context.view_layer.objects.active=r
# Analytic studio lights on current deformed normals for a consistent inspection render.
def clinical(mat):
    tree=mat.node_tree
    def op(kind,**inputs):
        n=tree.nodes.new('ShaderNode'+kind)
        for key,value in inputs.items():setattr(n,key,value)
        return n
    normal=op('NewGeometry').outputs['Normal']
    def dot(d):
        n=op('VectorMath',operation='DOT_PRODUCT')
        tree.links.new(normal,n.inputs[0]);n.inputs[1].default_value=V(d).normalized()
        return n.outputs[1]
    def scalar(mode,a,b):
        n=op('Math',operation=mode)
        for i,v in enumerate([a,b]):
            if type(v) in (float,int):n.inputs[i].default_value=v
            else:tree.links.new(v,n.inputs[i])
        return n.outputs[0]
    def add(a,b):return scalar('ADD',a,b)
    def mul(a,b):return scalar('MULTIPLY',a,b)
    def lit(d,sharp):return scalar('POWER',scalar('MAXIMUM',dot(d),0),sharp)
    intensity=add(.18,add(mul(1.02,lit((-.6,-.76,.83),1.45)),mul(.59,lit((.8,.41,.75),1.8))))
    intensity=add(intensity,mul(.43,lit((-.72,.92,-.1),1.6)))
    rim=op('LayerWeight');rim.inputs[0].default_value=.5
    intensity=add(intensity,mul(.52,scalar('POWER',rim.outputs['Facing'],3)))
    n=op('Emission');p=tree.nodes.get('ShaderNodeVertexColor')
    if mat.name.startswith("Porcelain"):tree.links.new(next(u for u in tree.nodes if u.type=="VERTEX_COLOR").outputs[0],n.inputs[0])
    else:n.inputs[0].default_value=mat.diffuse_color
    tree.links.new(intensity,n.inputs[1])
    spec=op('Emission');spec.inputs[0].default_value=(.74,.93,1,1)
    tree.links.new(add(mul(.35,lit((-.23,-.75,.43),24)),mul(.48,lit((.91,-.13,.38),14))),spec.inputs[1])
    a=op('AddShader');tree.links.new(n.outputs[0],a.inputs[0]);tree.links.new(spec.outputs[0],a.inputs[1])
    tree.links.new(a.outputs[0],tree.nodes.get('Material Output').inputs[0])
for mat in bpy.data.materials:
    if mat.use_nodes:clinical(mat)
s.cycles.samples=3
