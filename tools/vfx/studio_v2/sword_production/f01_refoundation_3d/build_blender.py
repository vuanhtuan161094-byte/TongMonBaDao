"""F01 Human R3 independent geometry authoring. True 3D mesh render to RGBA animation; no sword or actor replacement."""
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
sc.cycles.samples=12
sc.cycles.use_adaptive_sampling=True
sc.cycles.adaptive_threshold=.13
sc.cycles.use_denoising=False
sc.cycles.transparent_max_bounces=12
sc.render.threads_mode='FIXED';sc.render.threads=4
sc.render.resolution_x=384;sc.render.resolution_y=384;sc.render.resolution_percentage=100
sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA';sc.render.image_settings.color_depth='8'
sc.render.film_transparent=True
sc.render.fps=60
sc.view_settings.view_transform='Standard'
sc.view_settings.look='None'
sc.world.color=(0,0,0)
sc.frame_start=1;sc.frame_end=38
W,H=384,384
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

# Independent animated surfaces: the blade body itself is never generated.
# X is the sword axis, Y is actual depth, Z is vertical. Camera is oblique.
# Every sampled pose contains actual meshes and transparent emission materials.
import hashlib
from math import exp
def clamp(v):return max(0.,min(1.,v))
def bell(u):return max(0.,sin(pi*clamp(u)))**.62
def smooth(u):return ease(u)
def camera_r3(name,scale,elevation=3.0,center=(0,0,0)):
    dat=bpy.data.cameras.new(name);dat.type='ORTHO';dat.ortho_scale=scale
    o=bpy.data.objects.new(name,dat);sc.collection.objects.link(o)
    c=Vector(center);o.location=c+Vector((0,-9,elevation));o.rotation_euler=(c-o.location).to_track_quat('-Z','Y').to_euler()
    return o
def veil(name,alpha,phase,tint=0.0):
    # Flow follows UV along the curved surface, not a cloud painted over it.
    m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes;n.clear();l=m.node_tree.links
    uv=n.new('ShaderNodeTexCoord');s=n.new('ShaderNodeSeparateXYZ');l.new(uv.outputs['UV'],s.inputs[0])
    def op(kind,a,b=0):
        q=n.new('ShaderNodeMath');q.operation=kind
        for i,x in enumerate((a,b)):
            if isinstance(x,(int,float)):q.inputs[i].default_value=x
            else:l.new(x,q.inputs[i])
        return q.outputs[0]
    u,v=s.outputs['X'],s.outputs['Y']
    taper=op('POWER',op('MAXIMUM',op('SINE',op('MULTIPLY',u,pi)),0),.42)
    # Long smooth striations and subtle turbulence, leaving open space.
    stretch=n.new('ShaderNodeVectorMath');stretch.operation='MULTIPLY';l.new(uv.outputs['UV'],stretch.inputs[0]);stretch.inputs[1].default_value=(1.6,19,1)
    shift=n.new('ShaderNodeVectorMath');shift.operation='ADD';l.new(stretch.outputs[0],shift.inputs[0]);shift.inputs[1].default_value=(-phase*.45,phase*.09,0)
    noise=n.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=2.4;noise.inputs['Detail'].default_value=1.5;noise.inputs['Roughness'].default_value=.46;l.new(shift.outputs[0],noise.inputs['Vector'])
    flow=noise.outputs['Fac'];one=op('SUBTRACT',1,v)
    longitudinal=op('ADD',.35,op('MULTIPLY',flow,.65))
    edge=op('POWER',one,5)
    body=op('POWER',one,.7)
    # Grazing angle provides an additional thin rim on actual bent geometry.
    facing=n.new('ShaderNodeLayerWeight');facing.inputs['Blend'].default_value=.4
    grazing=op('ADD',.70,op('MULTIPLY',facing.outputs['Fresnel'],.30))
    mask=op('MULTIPLY',op('MULTIPLY',taper,body),op('ADD',op('MULTIPLY',longitudinal,.83),op('MULTIPLY',edge,.20)))
    mask=op('MINIMUM',op('MULTIPLY',op('MULTIPLY',mask,grazing),alpha),.92)
    ramp=n.new('ShaderNodeValToRGB')
    l.new(op('ADD',op('MULTIPLY',one,.81),op('MULTIPLY',flow,.19)),ramp.inputs[0])
    cr=ramp.color_ramp;cr.elements.remove(cr.elements[1]);cr.elements[0].color=(.09,.018,.004,1)
    for p,c in [(.24,(.24,.066,.012,1)),(.52,(.72,.30,.055,1)),(.76,(1,.66,.24,1)),(.90,(1,.91,.66,1)),(1,(1,.99,.94,1))]:
        cr.elements.new(p).color=c
    em=n.new('ShaderNodeEmission');l.new(ramp.outputs[0],em.inputs['Color']);em.inputs['Strength'].default_value=1.03+tint
    tr=n.new('ShaderNodeBsdfTransparent');mix=n.new('ShaderNodeMixShader');l.new(mask,mix.inputs[0]);l.new(tr.outputs[0],mix.inputs[1]);l.new(em.outputs[0],mix.inputs[2])
    o=n.new('ShaderNodeOutputMaterial');l.new(mix.outputs[0],o.inputs['Surface'])
    return m
def crest(name,fn,width,alpha,white=True,n=56):
    m=mat_flat(name,(1,.96,.84) if white else (1,.62,.20),clamp(alpha),1.38 if white else 1.12)
    return strand(name,fn,width,m,n)
def flat_path(name,pts,w,alpha,color=(1,.78,.35)):
    return tube(name,pts,[w]*len(pts),mat_flat(name,color,alpha,1.12),6)
def arc_pts(rad,a,b,z=0,n=42):
    return [(rad*cos(a+(b-a)*i/n),rad*sin(a+(b-a)*i/n),z) for i in range(n+1)]
# One shared physical cut surface for L06 (body), L07 (edge) and L09 (decay).
# It sweeps from raised blade to lowered end, then peels back without a second strike.
def cutpoint(u,v,q,layer=0):
    phase=smooth(q/.39);settle=smooth((q-.39)/.61)
    ang=.60-1.04*phase-.08*settle
    length=4.05*(.66+.34*smooth(q/.30))
    env=bell(u)
    offset=(.07+.56*env)*v*(.55+.45*smooth(q/.37))
    a=ang+.56*sin(pi*u)+.14*(1-u)+offset
    rr=length*u-(.10+.23*env)*v
    return (-1.95+rr*cos(a),.10+.30*env*sin(2*pi*u+.7*q)+(.27+.10*sin(pi*u))*v*env+layer*.065*env,
            -.08+rr*sin(a)+.065*v*env*sin(13*u+6*q)+layer*.045*env)
def slash_fade(q):return (.43+.57*smooth(q/.15))*(1-.98*smooth((q-.42)/.58))
def build(layer,q):
    objs=[]
    envelope=(.46+.54*smooth(q/.20))*(1-.94*smooth((q-.58)/.42))
    if layer=="L02_COAT":
        # Two open translucent shells surround the exact held-sword axis.
        # Longitudinal profiles are elliptical cross sections, not flat arcs.
        for j in range(3):
            angle0=j*2*pi/3+.42+q*2.0
            def point(u,v,j=j,angle0=angle0):
                env=bell(u);a=angle0+v*(1.52+.12*j)+.30*sin(pi*u)
                rr=(.16+.21*env)*(.77+.23*smooth(q/.24))*(1+.10*sin(8*u+q*4))
                return(-2.0+4.0*u,rr*cos(a),rr*sin(a))
            objs.append(surface("Curved sheath section",point,veil("Sheath glass qi",envelope*(.66 if j!=1 else .45),q*2+j*.25),48,12))
            if j!=1:objs.append(crest("Sheath edge",lambda u,point=point:point(u,.018),.014,envelope*.66,j==0,42))
    elif layer=="L03_SEAL":
        # Raised and recessed rings on the actual X-Y ground plane, blades of
        # decorative energy geometry, no invented language or new game state.
        pulse=.77+.23*smooth(q/.25);rad=1.72*pulse
        for j in range(4):
            aa=j*pi/2+q*.40+.065;bb=aa+pi/2-.13
            objs.append(flat_path("Raised outer ring segment",arc_pts(rad,aa,bb,.04),.018,envelope*.84))
            objs.append(flat_path("Inner bronze ring",arc_pts(rad*.83,aa-.11,bb-.11,-.018),.012,envelope*.68,(.95,.49,.13)))
            objs.append(flat_path("Inner white ring",arc_pts(rad*.54,aa+.05,bb+.05,.025),.014,envelope*.86,(1,.93,.62)))
            # Ribbon-like annular face, translucent on ground.
            def ring(u,v,aa=aa,bb=bb):
                a=aa+(bb-aa)*u;rr=rad*(.95-.10*v)
                return(rr*cos(a),rr*sin(a),-.015+.03*sin(pi*v))
            objs.append(surface("Etched annular veil",ring,veil("Ground seal translucent metal",envelope*.46,q*2+j*.3),40,6))
        for j in range(16):
            a=j*pi/8-q*.25
            r=rad*(.74 if j%2 else 1.045)
            m=.045 if j%2 else .075
            d=Vector((cos(a),sin(a),0));t=Vector((-sin(a),cos(a),0));p=d*r+Vector((0,0,.034))
            pts=[p+d*m,p+t*m*.54,p-d*m,p-t*m*.54,p+d*m]
            objs.append(flat_path("Seal engraved diamond",pts,.010,envelope*.78))
        for j in range(4):
            a=j*pi/2+pi/4-q*.18;d=Vector((cos(a),sin(a),0));t=Vector((-sin(a),cos(a),0))
            pts=[d*rad*.37+t*.04,d*rad*.70,d*rad*.37-t*.04,d*rad*.37+t*.04]
            pts=[p+Vector((0,0,.05)) for p in pts]
            objs.append(flat_path("Compass blade engraving",pts,.013,envelope*.90,(1,.93,.69)))
    elif layer=="L04_GATHER":
        # Inward helical surfaces occupy three different depths, collapsing
        # onto the hilt. Particle motes are separate native Effekseer nodes.
        contraction=1-.78*smooth(q)
        for j in range(3):
            ph=j*2*pi/3+q*3.2
            def pos(u,v,j=j,ph=ph):
                a=ph+u*2.55+v*.14
                rr=(.26+1.07*(1-u))*(.35+.65*contraction)
                w=.19*bell(u)*(1-.62*q)
                rr-=w*v
                return(rr*cos(a),.34*rr*sin(a+ph*.45)+.21*bell(u)*sin(pi*v),rr*sin(a))
            f=(.48+.52*smooth(q/.34))*(1-.80*smooth((q-.83)/.17))
            objs.append(surface("Converging curled qi sheet",pos,veil("Gather fluid sheet",f*[.85,.63,.46][j],q*4+j*.3),48,10))
            objs.append(crest("Gather bright crest",lambda u,pos=pos:pos(u,.03),.021 if j==0 else .012,f*.82,j!=2,44))
        rr=.065+.075*smooth(q/.8)
        # Actual small nested ellipsoid at convergence, not a giant white disk.
        for j in range(2):
            bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,radius=rr*(1+.55*j))
            o=bpy.context.object;o.name="Convergence seed";o.scale=(1,.70,.86)
            o.data.materials.append(mat_flat("Seed glow",(1,.87,.55),(.74 if j==0 else .21)*smooth(q/.35)*(1-.8*smooth((q-.8)/.2)),1.3));objs.append(o)
    elif layer=="L05_RIBBON":
        # Broad helical strips physically wind around the sword axis, at
        # unequal radii. Shading and silhouette change with projected depth.
        for j in range(2):
            ph=j*pi+q*3.5
            def pos(u,v,j=j,ph=ph):
                env=bell(u);a=ph+2*pi*(1.18*u+.13*u*u)+(.72+.24*env)*v
                rad=(.20+.37*env)*(1+.11*sin(6*u+q*5+j))
                return(-2.02+4.04*u+.16*v*env,rad*cos(a),rad*sin(a))
            objs.append(surface("Helical ribbon with real depth",pos,veil("Silk spiral body",envelope*(.88 if j==0 else .64),q*4+j*.4),64,12))
            objs.append(crest("Ribbon illuminated lip",lambda u,pos=pos:pos(u,.02),.020 if j==0 else .012,envelope*(.92 if j==0 else .75),j==0,56))
            objs.append(crest("Ribbon secondary fold",lambda u,pos=pos:pos(u,.76),.009,envelope*.38,False,50))
    elif layer=="L06_CUT":
        fade=slash_fade(q)
        for j,(lo,hi,v0,v1,alpha) in enumerate([(0,1,0,1,.87),(.06,.89,.42,1.42,.51),(.17,.96,.74,1.62,.30)]):
            def pos(u,v,j=j,lo=lo,hi=hi,v0=v0,v1=v1):
                return cutpoint(lo+(hi-lo)*u,v0+(v1-v0)*v,q,j)
            objs.append(surface("Shearing translucent curved skin",pos,veil("Fluid cutting sheet",fade*alpha,q*3+j*.37,.05),68,15))
        # Narrow inner bands are attached to that same cut, not unrelated lines.
        for j in range(3):
            lo=.06+.07*j;hi=.96-.09*j
            def inner(u,v,j=j,lo=lo,hi=hi):
                t=lo+(hi-lo)*u;v0=.22+.23*j+.055*sin(9*u+q*6)
                return cutpoint(t,v0+.15*v,q,1)
            objs.append(surface("Peeling interior flow strip",inner,veil("Warm interior vein",fade*(.57-.09*j),q*3+j*.4,.12),48,6))
    elif layer=="L07_EDGE":
        fade=slash_fade(q)
        # Same sampled geometry and phase as L06; thin edge + streaks only.
        objs.append(crest("Primary ivory cutting edge",lambda u:cutpoint(u,.004,q,0),.027,fade*.99,True,72))
        objs.append(crest("Localized gold inner cutting rim",lambda u:cutpoint(.035+.93*u,.12,q,0),.014,fade*.79,False,60))
        for j in range(3):
            lo=.08+.08*j;hi=.92-.11*j
            objs.append(crest("Curved wake filament",lambda t,j=j,lo=lo,hi=hi:cutpoint(lo+(hi-lo)*t,.28+.25*j+.09*sin(7*t+q*5+j),q,1),.008-.0015*j,fade*(.55-.09*j),j==0,44))
    elif layer=="L08_CONTACT":
        # Compact oblique split, with a transparent pressure veil and actual
        # geometry shards; native particles supplement, IMP01 untouched.
        fade=(.88+.12*smooth(q/.1))*(1-.98*smooth(q))
        L=.38+.28*smooth(q/.38)
        def split(u,v):
            t=-L+2*L*u
            return(t,.14*sin(pi*u)*sin(pi*v),-.62*t+.37*v*bell(u)*(1+q))
        objs.append(surface("Oblique contact pressure veil",split,veil("Contact liquid veil",fade*.80,q*3,.17),44,10))
        objs.append(crest("White local split",lambda u:split(u,0),.035,fade*.95,True,36))
        for j in range(5):
            aa=-.85+j*.35;rr=.11+.63*q*(.75+.07*j);p=Vector((rr*cos(aa),.06*sin(aa),rr*sin(aa)-.05))
            end=p+Vector((.16+.045*(j%3),.018*sin(j),-.09-.025*(j%2)))
            objs.append(tube("Local tapered contact glint",[p,end],[.014*(1-.6*q),.001],mat_flat("Warm spark",(1,.75,.31),fade*.80,1.38),5))
    elif layer=="L09_DECAY":
        # Sparse peeling fragments on the end of the *same* slash. Each
        # changes position and shape in 3D; not random dots or smoke.
        fade=(1-smooth(q))**1.25
        for j in range(8):
            lo=.07+.102*j;hi=min(.98,lo+.10+.025*(j%2))
            def pos(u,v,j=j,lo=lo,hi=hi):
                t=lo+(hi-lo)*u;p=Vector(cutpoint(t,.43+.13*(j%3)+.11*v,.65,1))
                p+=Vector((.12*q+.17*q*(j%3),.10*q*sin(j*2.1),.38*q+.13*q*sin(j)))
                return p
            objs.append(surface("Breaking transparent shear fragment",pos,veil("Decaying fragment",fade*(.56-.04*(j%3)),q*4+j*.31),20,5))
            if j%2==0:objs.append(crest("Fading fragment crest",lambda u,pos=pos:pos(u,.03),.009,fade*.50,False,20))
    else:raise ValueError(layer)
    return objs

layers={
 "L02_COAT":(20,5.15,3.0),"L03_SEAL":(24,4.75,5.1),
 "L04_GATHER":(12,3.55,2.5),"L05_RIBBON":(22,5.15,3.0),
 "L06_CUT":(18,6.05,2.25),"L07_EDGE":(18,6.05,2.25),
 "L08_CONTACT":(16,2.20,2.8),"L09_DECAY":(24,6.05,2.25)}
poses=[];cameras={};f=1;step=2
for layer,(life,scale,elevation) in layers.items():
    cam=camera_r3(layer,scale,elevation);cameras[layer]=cam
    marker=sc.timeline_markers.new(layer,frame=f);marker.camera=cam
    count=life//step
    for k in range(count):
        q=k/(count-1)
        # Leave a subtle but real last image, then Effekseer removes the particle.
        # Avoid zero-alpha geometry and verify the first/last frames are distinct.
        q=min(.965,q)
        objs=build(layer,q)
        assert len(objs)>=2,(layer,k)
        visible_only(objs,f)
        poses.append({"layer":layer,"index":k,"frame":f,"life":life,"step":step,
                      "file":layer+"_"+str(k).zfill(2)+".png","meshes":len(objs)})
        f+=1
sc.frame_end=f-1
sc.frame_set(next(p["frame"] for p in poses if p["layer"]=="L06_CUT" and p["index"]==3))
sc.camera=cameras["L06_CUT"]
bpy.ops.wm.save_as_mainfile(filepath=str(out/"F01_R3_3D_Master.blend"))
for rec in poses:
    sc.frame_set(rec["frame"]);sc.camera=cameras[rec["layer"]]
    sc.render.filepath=str(out/rec["file"])
    bpy.ops.render.render(write_still=True)
    rec["sha256"]=hashlib.sha256((out/rec["file"]).read_bytes()).hexdigest()
    print("F01_R3_POSE",rec["file"],"3D meshes",rec["meshes"],flush=True)
meta={"revision":"R3_TRUE3D_FLIPBOOK","engine":sc.render.engine,"blender":bpy.app.version_string,
      "size":[W,H],"layers":{k:{"life":v[0],"scale":v[1]} for k,v in layers.items()},
      "poses":poses,"character_animation":False,"weapon_replacement":False,"gameplay":False}
(out/"blender_manifest.json").write_text(json.dumps(meta,indent=2))
print("F01_R3_3D_DONE",len(poses),"poses",sum(p["meshes"] for p in poses),"mesh instances",flush=True)
