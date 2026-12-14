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
sc.cycles.samples=32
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
    # Directional, elongated UV flow with transparent interstices.
    # Independent 3D mesh layers share the cutting surface; no opaque fan fill.
    m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes;n.clear();l=m.node_tree.links
    uv=n.new('ShaderNodeTexCoord');sep=n.new('ShaderNodeSeparateXYZ');l.new(uv.outputs['UV'],sep.inputs[0])
    def op(kind,a,b=0):
        k=n.new('ShaderNodeMath');k.operation=kind
        for i,x in enumerate((a,b)):
            if isinstance(x,(int,float)):k.inputs[i].default_value=x
            else:l.new(x,k.inputs[i])
        return k.outputs[0]
    def noise(scale,shift,detail):
        vm=n.new('ShaderNodeVectorMath');vm.operation='MULTIPLY';l.new(uv.outputs['UV'],vm.inputs[0]);vm.inputs[1].default_value=scale
        v=n.new('ShaderNodeVectorMath');v.operation='ADD';l.new(vm.outputs[0],v.inputs[0]);v.inputs[1].default_value=shift
        t=n.new('ShaderNodeTexNoise');t.inputs['Scale'].default_value=2.;t.inputs['Detail'].default_value=detail;t.inputs['Roughness'].default_value=.62;l.new(v.outputs[0],t.inputs['Vector'])
        return t.outputs['Fac']
    flow=noise((1.25,18.,1.),(-phase*.52,phase*.13,0.),2.4)
    fracture=noise((5.,26.,1.),(-phase*.41,-phase*.07,0.),1.6)
    u=sep.outputs['X'];v=sep.outputs['Y'];inv=op('SUBTRACT',1.,v)
    taper=op('POWER',op('MAXIMUM',op('SINE',op('MULTIPLY',u,pi)),0),.40)
    core=op('POWER',inv,10.)
    body=op('POWER',inv,.63)
    wisps=op('POWER',op('MAXIMUM',op('SUBTRACT',flow,.13),0),.76)
    broken=op('ADD',.37,op('MULTIPLY',fracture,.63))
    coverage=op('ADD',op('ADD',.15,op('MULTIPLY',op('MULTIPLY',wisps,broken),1.42)),op('MULTIPLY',core,.42))
    alpha=op('MULTIPLY',op('MULTIPLY',op('MULTIPLY',taper,body),coverage),fade*(.54 if outer else 1.))
    # Cool pale gold at the edge, warmer bronze in the turbulent wake.
    ramp=n.new('ShaderNodeValToRGB');l.new(op('ADD',op('MULTIPLY',inv,.88),op('MULTIPLY',flow,.12)),ramp.inputs[0]);cr=ramp.color_ramp
    cr.elements.remove(cr.elements[1]);cr.elements[0].color=(.18,.038,.008,1)
    for p,c in [(.18,(.30,.077,.013,1)),(.39,(.71,.22,.028,1)),(.62,(1,.55,.10,1)),(.86,(1,.82,.42,1)),(.96,(1,.98,.87,1)),(1.,(1,1,.97,1))]:
        cr.elements.new(p).color=c
    mix=n.new('ShaderNodeMixShader');l.new(alpha,mix.inputs[0])
    trans=n.new('ShaderNodeBsdfTransparent');em=n.new('ShaderNodeEmission');l.new(ramp.outputs[0],em.inputs['Color']);em.inputs['Strength'].default_value=1.32 if not outer else .96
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
# CHARGE: open asymmetric streams compress toward the blade rather than
# two decorative complete coils. Each is a true tapered mesh sheet.
for k in range(12):
    f=k+1;q=k/11;objs=[]
    fade=(.25+.75*ease(q*2.0))*(1-.15*ease((q-.90)/.10))
    for j in range(3):
        phase=j*2.15+q*2.7
        alpha=fade*[.92,.60,.33][j]
        def p(u,v=0,j=j,phase=phase):
            rad=(.28-.18*q)*(.43+.57*sin(pi*u))*(1-.42*u)
            ang=phase+u*(1.22*pi+.15*j)
            width=(.112-.040*q)*max(0.,sin(pi*u))**.55
            rr=rad-width*v
            return(-.48+u*.97,rr*cos(ang-v*.32),rr*sin(ang-v*.32))
        m=body_material('Charge flowing sheet',alpha,q*3.2)
        objs.append(surface('Inward curved spirit ribbon',lambda u,v:p(u,v),m,52,12))
        m=mat_flat('Charge narrow bright crest',(1,.91,.64),alpha*.84,1.5)
        objs.append(strand('Charge crest',lambda u:p(u,.015),.012 if j==0 else .0075,m,48))
    # Small short sparks travel INWARD, ending at the weapon. No ground mark.
    for j in range(9):
        u=(j*.173+q*.29)%1;ang=j*2.399+q*3.2;rad=.27*(1-.76*q)
        p=Vector((-.45+u*.92,cos(ang)*rad,sin(ang)*rad))
        e=p+Vector((.08,-p.y*.55,-p.z*.55))
        m=mat_flat('Gathering spark',(1,.82,.38),fade*.53,1.5)
        objs.append(tube('Gathering fleck',[p,e],[.002,.008],m,5))
    visible_only(objs,f);frames.append(('charge',k,f))
# CUT: a falling shear. The leading cutting lip traverses the authored
# 2.6-cell axis. Irregular, shorter wake sheets peel away behind it.
# No single uniform fan polygon, no rotation-back hook.
growth=[.16,.30,.52,.73,.90,1.,1.,1.,1.,1.,1.,1.,1.,1.,1.,1.,1.,1.]
angles=[1.12,.96,.71,.40,.05,-.27,-.48,-.55,-.55,-.55,-.55,-.55,-.55,-.55,-.55,-.55,-.55,-.55]
for k in range(18):
    f=13+k;objs=[];g=growth[k];length=2.6*g
    theta=angles[k]
    fade=1. if k<=5 else (1-ease((k-5)/12))**1.65
    spread=min(1.,.23+.16*k) if k<=6 else 1.-.32*ease((k-6)/11)
    def pos(u,v,layer=0):
        env=max(0.,sin(pi*u))**.63
        # The outer point reaches the full axis; the lip arches and then cuts down.
        # The trailing part recedes along the axis, not a second moving blade.
        x=.045+(length-.045)*u-(.21+.14*sin(4.8*u))*v*env
        lip_y=.40*env*sin(theta*1.25+.52*sin(pi*u))
        y=max(-.49,min(.49,lip_y+v*.24*env*cos(5.4*u+theta)+layer*.045*env))
        lip_z=.90+u*(.94*sin(theta)-.12)+.27*sin(pi*u)-.09*sin(2*pi*u)
        ripple=.072*sin(10.1*u+v*3.3+k*.27)+.038*sin(21*u-v*4)
        wake=(.63*env+.10*u)*v*spread*(.70+.24*sin(5.6*u+.7)+.06*sin(15.3*u+k*.27))
        z=lip_z+wake+v*env*ripple+layer*.045*env
        return (x,y,z)
    if fade>.001:
        main=body_material('Kinetic primary shear',fade,k/3.8)
        objs.append(surface('Primary cut shell',lambda u,v:pos(u,v),main,72,20))
        # Soft shearing back skin is displaced in actual depth and has shorter
        # longitudinal extent. Separate wake sheets leave negative space.
        for j,(lo,hi,v0,v1,alpha) in enumerate([(.08,.87,.50,1.52,.52),(.24,.95,.86,1.66,.31)]):
            m=body_material('Peeling wake %d'%j,fade*alpha,k/3.8+j*.43,True)
            def wake(u,v,j=j,lo=lo,hi=hi,v0=v0,v1=v1):
                x=lo+(hi-lo)*u
                a=v0+(v1-v0)*v*(.65+.35*sin(pi*u))
                return pos(x,a,1+j)
            objs.append(surface('Peeling three-dimensional wake',wake,m,56,15))
        # Bright leading line is narrow and tapered, with a separate translucent
        # soft edge shell. Same geometry and same one attack.
        m=mat_flat('Ivory cutting crest',(1,.96,.83),fade*.94,1.75)
        lip_pts=[pos(u/72,.009) for u in range(73)]
        lip_rad=[max(.0004,.016*(max(0.,sin(pi*u/72))**.40)*(.80+.20*sin(u*.22+k*.3))) for u in range(73)]
        objs.append(tube('Primary razor crest',lip_pts,lip_rad,m,7))
        # Inner hot flow is a translucent surface, not another blade.
        warm=body_material('Inner broad incandescent current',fade*.66,k/3.8+.2)
        def current(u,v):
            x=.045+.88*u
            vv=.15+(.16+.05*sin(u*8.+k*.41))*v
            return pos(x,vv,0)
        objs.append(surface('Inner broad flow band',current,warm,64,10))
        # Unequal thin flows run along the interior, NOT an evenly-spaced grid.
        for j,(v0,lo,hi,w,alpha) in enumerate([(.23,.04,.74,.010,.66),(.46,.27,.98,.008,.48),(.92,.14,.66,.0055,.29)]):
            m=mat_flat('Inner moving filament',(1,.74+.06*(j%2),.34+.13*(j%2)),fade*alpha,1.42)
            def path(t,j=j,v0=v0,lo=lo,hi=hi):
                u=lo+(hi-lo)*t
                v=v0+.10*sin(t*8.3+k*.42+j)*sin(pi*t)
                return pos(u,v,1 if j==2 else 0)
            objs.append(strand('Asymmetric flowing filament',path,w,m,50))
        # Sparse directional needle shards separate from the trailing edge
        # after release; diminishing alpha, no secondary hit.
        if 3<=k<=14:
            age=(k-3)/11.
            for j in range(9):
                u=.26+.62*((j*.193+age*.18)%1)
                p=Vector(pos(u,.78+.10*(j%3),1))
                p+=Vector((-.09*age,.04*sin(j*2.4)*age,.13*age))
                e=p+Vector((.08+.085*(j%3),.018*sin(j),-.035-.020*(j%3)))
                m=mat_flat('Trailing cut splinter',(1,.74,.32),fade*(.28+.08*(j%3)),1.3)
                objs.append(tube('Sharp wake fragment',[p,e],[.002,.0065],m,5))
    visible_only(objs,f);frames.append(('cut',k,f))
# CONTACT: a concentrated local directional flash with a small broken
# pressure bloom, then slivers continuing the cut. Never a second attack.
for k in range(8):
    f=31+k;q=k/7;objs=[];fade=(1-q)**1.75
    if fade>.001:
        m=mat_flat('Local white hot split',(1,.97,.84),fade*.93,1.7)
        L=.145+.085*ease(q*2)
        objs.append(strand('Contact cutting notch',lambda u:(-L+2*L*u,.014*sin(pi*u),.16-.33*u),.019*max(.25,1-q),m,32))
        m=body_material('Local pressure veil',fade*.85,q*3)
        def bloom(u,v):
            x=-.10+(.38+.08*q)*u
            y=.075*sin(pi*u)*sin(v*pi)
            z=.10-.23*u+v*.21*sin(pi*u)*(1+q*.3)
            return (x,y,z)
        objs.append(surface('Tapered local pressure veil',bloom,m,40,12))
        # concentrated bright seed; radius smaller than a quarter cell.
        if k<4:
            rr=(.036+.019*q)*(1-q)
            bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=rr,location=(.015,0,.015))
            seed=bpy.context.object;seed.name='Contact incandescent seed';seed.scale=(1.0,.62,.82)
            seed.data.materials.append(mat_flat('Contact seed',(1,.91,.61),fade*.53,1.6))
            objs.append(seed)
        for j in range(11):
            a=(j-5)*.16
            dist=.025+q*(.28+.033*(j%3))
            p=Vector((dist*cos(a),dist*sin(a),-.055+q*(.07+.038*(j%4))))
            e=p+Vector((.045+.053*(j%3),.023*sin(a),-.055-.015*(j%3)))
            m=mat_flat('Directed glint splinter',(1,.69+.06*(j%3),.25),fade*.84,1.4)
            objs.append(tube('Cut-direction contact shard',[p,e],[.0085,.001],m,5))
    visible_only(objs,f);frames.append(('hit',k,f))
# Set camera on each authored group. The .blend timeline is editable: individual
# animated visibility of each 3D pose, camera markers, actual mesh and material nodes.
for name,f in [('charge',1),('cut',13),('hit',31)]:
    mk=sc.timeline_markers.new(name.upper(),frame=f);mk.camera=cams[name]
meta={'revision':'CINEMATIC_SHEAR_R61','material_pass':'DENSE_FLOW_B','blender_version':bpy.app.version_string,'engine':sc.render.engine,'image_size':[W,H],
      'source':'R6.1 original kinetic shear crest, separated peeling 3D wake surfaces, directional flow materials and local contact; no external textures',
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
