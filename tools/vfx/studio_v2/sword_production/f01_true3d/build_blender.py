"""Original F01 Human 3D kinetic cut, authoring only.
Blender renders actual moving meshes with emission/transparent materials.
No R4/R5 textures, no imported third-party assets, no gameplay or actor rig.
Run: blender -b -t 4 --python build_blender.py -- OUT_DIR
"""
import bpy, math, json, sys, os
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
from math import sin, cos, pi, sqrt
out=Path(sys.argv[sys.argv.index("--")+1]).resolve()
out.mkdir(parents=True,exist_ok=True)
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
sc=bpy.context.scene
sc.render.engine='CYCLES'
sc.cycles.device='CPU'
sc.cycles.samples=24
sc.cycles.use_adaptive_sampling=True
sc.cycles.adaptive_threshold=.10
sc.cycles.use_denoising=False
sc.cycles.transparent_max_bounces=12
sc.render.threads_mode='FIXED';sc.render.threads=4
sc.render.resolution_x=480;sc.render.resolution_y=360;sc.render.resolution_percentage=100
sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA';sc.render.image_settings.color_depth='8'
sc.render.film_transparent=True
sc.render.fps=60
sc.view_settings.view_transform='Standard'
sc.view_settings.look='None'
sc.world.color=(0,0,0)
sc.frame_start=1;sc.frame_end=38
W,H=480,360
def camera(name,center,scale):
    dat=bpy.data.cameras.new(name);dat.type='ORTHO';dat.ortho_scale=scale
    o=bpy.data.objects.new(name,dat);sc.collection.objects.link(o)
    c=Vector(center);o.location=c+Vector((0,-8,4.87));o.rotation_euler=(c-o.location).to_track_quat('-Z','Y').to_euler()
    return o
cams={'cut':camera('CUT orthographic aligned to direction 0',(1.30,0,.98),3.82),
      'charge':camera('CHARGE local weapon',(0,0,0),1.35),
      'hit':camera('CONTACT local impact',(0,0,0),1.10)}
def project(cam,p):
    bpy.context.view_layer.update()
    q=world_to_camera_view(sc,cam,Vector(p))
    return [q.x*W,(1-q.y)*H]
def mat_flat(name,color,alpha,strength=1.0):
    m=bpy.data.materials.new(name);m.use_nodes=True
    n=m.node_tree.nodes;n.clear();l=m.node_tree.links
    o=n.new('ShaderNodeOutputMaterial');mix=n.new('ShaderNodeMixShader');t=n.new('ShaderNodeBsdfTransparent');e=n.new('ShaderNodeEmission')
    e.inputs['Color'].default_value=(*color,1);e.inputs['Strength'].default_value=strength
    mix.inputs[0].default_value=alpha;l.new(t.outputs[0],mix.inputs[1]);l.new(e.outputs[0],mix.inputs[2]);l.new(mix.outputs[0],o.inputs['Surface'])
    m.diffuse_color=(*color,alpha)
    return m
def body_material(name,fade,phase,outer=False):
    # UV: U = longitudinal, V = distance behind cutting edge.
    # Anisotropic moving turbulence and narrow bright knife edge; actual alpha transmission.
    m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes;n.clear();l=m.node_tree.links
    uv=n.new('ShaderNodeTexCoord');sep=n.new('ShaderNodeSeparateXYZ');l.new(uv.outputs['UV'],sep.inputs[0])
    vm=n.new('ShaderNodeVectorMath');vm.operation='MULTIPLY';l.new(uv.outputs['UV'],vm.inputs[0]);vm.inputs[1].default_value=(1.65,8.5,1)
    shift=n.new('ShaderNodeVectorMath');shift.operation='ADD';l.new(vm.outputs[0],shift.inputs[0]);shift.inputs[1].default_value=(-phase*.42,phase*.24,0)
    noise=n.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=2.4;noise.inputs['Detail'].default_value=3.;noise.inputs['Roughness'].default_value=.68;l.new(shift.outputs[0],noise.inputs['Vector'])
    def mathn(op,a,b):
        k=n.new('ShaderNodeMath');k.operation=op
        for i,x in enumerate((a,b)):
            if isinstance(x,(int,float)):k.inputs[i].default_value=x
            else:l.new(x,k.inputs[i])
        return k.outputs[0]
    # Longitudinal taper; near and far points fade rather than cut off.
    s=mathn('SINE',mathn('MULTIPLY',sep.outputs['X'],pi),0)
    taper=mathn('POWER',mathn('MAXIMUM',s,0),.36)
    inv=mathn('SUBTRACT',1.,sep.outputs['Y'])
    trail=mathn('POWER',inv,.78)
    # Broken veins and gaps, especially at trailing edge.
    turbulence=mathn('POWER',mathn('MAXIMUM',mathn('SUBTRACT',noise.outputs['Fac'],.13),0),.65)
    edge=mathn('POWER',inv,9)
    alpha=mathn('MULTIPLY',mathn('MULTIPLY',taper,trail),mathn('ADD',mathn('MULTIPLY',turbulence,1.35),mathn('MULTIPLY',edge,.42)))
    alpha=mathn('MULTIPLY',alpha,fade*(.38 if outer else 1.0))
    ramp=n.new('ShaderNodeValToRGB');l.new(inv,ramp.inputs[0])
    cr=ramp.color_ramp
    cr.elements.remove(cr.elements[1]);cr.elements[0].position=0.;cr.elements[0].color=(.12,.022,.005,1)
    for p,c in [(.19,(.22,.052,.009,1)),(.38,(.62,.19,.025,1)),(.60,(1,.57,.15,1)),(.82,(1,.79,.39,1)),(.94,(1,.94,.77,1)),(1,(1,1,.94,1))]:
        cr.elements.new(p).color=c
    mix=n.new('ShaderNodeMixShader');l.new(alpha,mix.inputs[0])
    trans=n.new('ShaderNodeBsdfTransparent');em=n.new('ShaderNodeEmission');l.new(ramp.outputs[0],em.inputs['Color']);em.inputs['Strength'].default_value=1.45 if not outer else .82
    l.new(trans.outputs[0],mix.inputs[1]);l.new(em.outputs[0],mix.inputs[2]);o=n.new('ShaderNodeOutputMaterial');l.new(mix.outputs[0],o.inputs['Surface'])
    return m
def surface(name,fn,mat,nu=56,nv=16):
    vs=[];fs=[]
    for i in range(nu+1):
        for j in range(nv+1):vs.append(fn(i/nu,j/nv))
    for i in range(nu):
        for j in range(nv):
            a=i*(nv+1)+j;b=a+nv+1;fs.append((a,b,b+1,a+1))
    mesh=bpy.data.meshes.new(name);mesh.from_pydata(vs,[],fs);mesh.update()
    uv=mesh.uv_layers.new(name='EnergyUV')
    for poly in mesh.polygons:
        for li in poly.loop_indices:
            k=mesh.loops[li].vertex_index;uv.data[li].uv=(k//(nv+1)/nu,k%(nv+1)/nv)
    o=bpy.data.objects.new(name,mesh);sc.collection.objects.link(o);o.data.materials.append(mat)
    return o
def tube(name,points,radii,mat,sides=7):
    # True variable-width tube mesh, with distinct ends and world-space depth.
    vs=[];fs=[]
    for i,p in enumerate(points):
        p=Vector(p);d=(Vector(points[min(i+1,len(points)-1)])-Vector(points[max(0,i-1)])).normalized()
        a=d.cross(Vector((0,0,1)))
        if a.length<.00001:a=d.cross(Vector((0,1,0)))
        a.normalize();b=d.cross(a).normalized()
        for j in range(sides):
            ang=2*pi*j/sides;vs.append(p+radii[i]*(a*cos(ang)+b*sin(ang)))
    for i in range(len(points)-1):
        for j in range(sides):
            a=i*sides+j;b=i*sides+(j+1)%sides;fs.append((a,b,b+sides,a+sides))
    mesh=bpy.data.meshes.new(name);mesh.from_pydata(vs,[],fs);mesh.update()
    o=bpy.data.objects.new(name,mesh);sc.collection.objects.link(o);o.data.materials.append(mat)
    return o
def strand(name,fn,width,mat,n=48):
    points=[fn(i/n) for i in range(n+1)];rad=[max(.0004,width*(max(0.,sin(pi*i/n))**.45)) for i in range(n+1)]
    return tube(name,points,rad,mat)
def visible_only(objs,f):
    for o in objs:
        o.hide_render=True;o.hide_viewport=True
        for k in (max(0,f-1),f+1):
            o.keyframe_insert('hide_render',frame=k);o.keyframe_insert('hide_viewport',frame=k)
        o.hide_render=False;o.hide_viewport=False
        o.keyframe_insert('hide_render',frame=f);o.keyframe_insert('hide_viewport',frame=f)
        # first key must be hidden at frame 0 even for the earliest scene frame
        o.hide_render=True;o.hide_viewport=True
        o.keyframe_insert('hide_render',frame=0);o.keyframe_insert('hide_viewport',frame=0)
def ease(t):return max(0,min(1,t))**2*(3-2*max(0,min(1,t)))
frames=[];collections=[]
# Charge: gathering paired strands spiral inward around blade axis, tighten, then release.
for k in range(12):
    f=k+1;q=k/11
    objs=[]
    fade=.25+.75*ease(q*2)
    if k==11:fade=.68
    for j in range(2):
        phase=pi*j+q*4.2
        m=mat_flat('Charge %02d %d'%(k,j),(1,.66+.06*(j%2),.20+.14*(j%2)),fade*.84,1.3)
        def path(u,j=j,phase=phase):
            radius=(.19-.12*q)*(.55+.45*sin(pi*u))
            a=phase+u*(pi*(1.45+.12*j))
            return (-.50+u*1.0,radius*cos(a),radius*sin(a))
        objs.append(strand('Converging helix core',path,.018,m,40))
        rm=body_material('Converging translucent ribbon',fade*.85,q*4)
        def ribbon(u,v,j=j,phase=phase):
            radius=(.25-.14*q)*(.48+.52*sin(pi*u))
            a=phase+u*(pi*(1.32+.18*j))
            w=(.095-.026*q)*max(0.,sin(pi*u))**.55
            return (-.50+u, (radius-w*v)*cos(a-v*.35),(radius-w*v)*sin(a-v*.35))
        objs.append(surface('Helical flow sheet',ribbon,rm,48,10))
    # Small, inward-pointing sparks, placed on a coherent helix, not random noise.
    for j in range(7):
        u=(j*.173+q*.22)%1;ang=j*2.399+q*3.5;rad=.22*(1-.72*q)
        p=Vector((-.49+u*.98,cos(ang)*rad,sin(ang)*rad));end=p+Vector((.06, -p.y*.34,-p.z*.34))
        m=mat_flat('Charge spark',(1,.88,.48),fade*.62,1.45)
        objs.append(tube('Inward fleck',[p,end],[.002,.007],m,5))
    visible_only(objs,f);frames.append(('charge',k,f))
# Cut: one broad downward energy sheet. A curved front sweeps through 3D space;
# width in ground coordinates bounded to [-.5,.5]. Length peaks at exactly 2.6.
growth=[.38,.61,.81,.94,1.,1.,1.,1.,1.,1.,1.,1.,1.,1.,1.,1.,1.,1.]
angles=[1.02,.86,.61,.29,-.01,-.30,-.56,-.68,-.70,-.70,-.70,-.70,-.70,-.70,-.70,-.70,-.70,-.70]
for k in range(18):
    f=13+k;objs=[];g=growth[k]
    # Preserve the swept wake after contact: erode in place, never rotate it back into a hook.
    fade=1. if k<=6 else (1-ease((k-6)/11))**1.32
    theta=angles[k];trail=min(1.26,.36+.18*k) if k<=7 else 1.26
    length=2.6*g
    def pos(u,v,shell=0):
        # Folded curved shell: depth varies across the actual 3D swept surface.
        # Tight at grip; opens mid-stroke; sharp tip, irregular trailing silhouette.
        envelope=max(0.,sin(pi*u))**.62
        a=theta+v*trail*(.38+.62*envelope)
        x=.045+(length-.045)*u-.18*v*envelope-.19*v*v*envelope*(.5+.5*sin(4.9*u))
        y=max(-.49,min(.49,.46*envelope*sin(a*1.52)+.035*envelope*sin(7*u+4*v+theta)+shell*.030*envelope))
        z=.90+u*(.95*sin(theta)-.14)+.26*sin(pi*u)+v*(.82*envelope+.38*u)*trail/1.26+.15*v*envelope*sin(8.1*u+2.8*v)+shell*.047*envelope
        return (x,y,z)
    # Two distinct 3D sheets with thickness/offset and local transmission. The outer
    # skin is faint, not a duplicated opaque silhouette.
    if fade>.001:
        m=body_material('Main cut body %02d'%k,fade,k/4)
        objs.append(surface('Swept energy shell',lambda u,v:pos(u,v),m))
        m2=body_material('Backflow skin %02d'%k,fade*.90,k/4+.4,True)
        objs.append(surface('Rear energy skin',lambda u,v:pos(u,min(1,v*.91+.09),1),m2,48,14))
        # Razor edge follows the SAME swept surface. Partial tapered streams add depth.
        edge=mat_flat('Ivory cutting lip',(1,.94,.76),.96*fade,1.65)
        objs.append(strand('Razor lip',lambda u:pos(u,.012),.021,edge,56))
        for j,(v0,lo,hi,w,alpha) in enumerate([(.18,.10,.93,.012,.56),(.43,.16,.86,.009,.40),(.67,.22,.78,.006,.24)]):
            m3=mat_flat('Gold inner flow',(1,.55+.09*(j%2),.16+.14*(j%2)),fade*alpha,1.25)
            def path(t,j=j,v0=v0,lo=lo,hi=hi):
                u=lo+(hi-lo)*t
                v=v0+.061*sin(t*11.2+k*.53+j)
                return pos(u,v,1 if j%2 else 0)
            objs.append(strand('Longitudinal turbulent vein',path,w,m3,40))
        # sparse tapering slivers moving along cut direction, not a second hit
        if 3<=k<=13:
            for j in range(10):
                u=.31+.64*((j*.173+(k-3)*.041)%1)
                p=Vector(pos(u,.56+(j%3)*.13));p+=Vector((-.025*(k-3),0,.018*(k-3)))
                end=p+Vector((.12+.035*(j%3),.02*(-1 if j%2 else 1),-.05))
                m4=mat_flat('Flow shard',(1,.68,.28),fade*(.37+.09*(j%3)),1.2)
                objs.append(tube('Shed sharp fragment',[p,end],[.002,.007],m4,5))
    visible_only(objs,f);frames.append(('cut',k,f))
# Contact: small angled bright split, fragments propelled in the cutting direction.
for k in range(8):
    f=31+k;q=k/7;objs=[]
    fade=(1-q)**1.6
    if fade>.001:
        m=mat_flat('Contact flash',(1,.94,.72),fade*.98,2.2)
        l=.13+.10*ease(q*2)
        objs.append(strand('Local diagonal contact',lambda u:(-l+2*l*u,.015*sin(pi*u),.15-.30*u),.023*max(.25,1-q),m,26))
        m2=mat_flat('Small pressure echo',(1,.56,.13),fade*.58,1.4)
        objs.append(strand('Secondary directed trace',lambda u:(-.13+.32*u,.02+.06*sin(pi*u),.08-.20*u),.018*max(.25,1-q),m2,25))
        for j in range(12):
            a=(j-5.5)*.21;dist=.04+q*(.27+.025*(j%3))
            p=Vector((dist*cos(a),dist*sin(a),-.04+q*(.06+.045*(j%4))))
            e=p+Vector((.065+.045*(j%3),.035*sin(a),-.045-.008*(j%3)))
            m3=mat_flat('Contact fragment',(1,.65+.06*(j%3),.23),fade*.8,1.3)
            objs.append(tube('Directed contact splinter',[p,e],[.009,.001],m3,5))
    visible_only(objs,f);frames.append(('hit',k,f))
# Set camera on each authored group. The .blend timeline is editable: individual
# animated visibility of each 3D pose, camera markers, actual mesh and material nodes.
for name,f in [('charge',1),('cut',13),('hit',31)]:
    mk=sc.timeline_markers.new(name.upper(),frame=f);mk.camera=cams[name]
meta={'revision':'BROAD_SHEAR_MATERIAL_R2','blender_version':bpy.app.version_string,'engine':sc.render.engine,'image_size':[W,H],
      'source':'original 3D swept surface/skin and variable-radius strand meshes; no external textures',
      'cameras':{},'cut_length_cells':2.6,'fixture_width_cells':1.,'poses':[]}
for name,cam in cams.items():
    sc.camera=cam
    meta['cameras'][name]={'origin_px':project(cam,(0,0,0)),'unit_x_px':project(cam,(1,0,0)),'end_px':project(cam,(2.6,0,0)),'ortho_scale':cam.data.ortho_scale}
sc.frame_set(18);sc.camera=cams['cut'];bpy.ops.wm.save_as_mainfile(filepath=str(out/'F01_True3D_Master.blend'))
for name,k,f in frames:
    sc.frame_set(f);sc.camera=cams[name]
    filename=f'{name}_{k:02d}.png';sc.render.filepath=str(out/filename)
    bpy.ops.render.render(write_still=True)
    meta['poses'].append({'file':filename,'phase':name,'index':k,'blender_frame':f,'visible_meshes':sum(1 for o in sc.objects if o.type=='MESH' and not o.hide_render)})
    print('F01_3D_POSE',filename,meta['poses'][-1]['visible_meshes'],flush=True)
(out/'blender_receipt.json').write_text(json.dumps(meta,indent=2))
print('F01_3D_DONE',len(frames),flush=True)
