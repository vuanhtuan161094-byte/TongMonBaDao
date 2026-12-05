"""Original scripted Blender architectural models. No imported geometry or paid service."""
import bpy, bmesh, math, json, pathlib, sys, hashlib
from mathutils import Vector,Matrix
from bpy_extras.object_utils import world_to_camera_view
from math import sin,cos,pi,sqrt
OUT=pathlib.Path("world_factory_output")/sys.argv[sys.argv.index("--")+1];OUT.mkdir(parents=True,exist_ok=True)
GROUP=OUT.name
PPU=50*sqrt(2);EL=math.asin(26/50)
M={}
def mat(name,color,rough=.5,metal=0,grain=0):
    m=bpy.data.materials.new(name);m.diffuse_color=(*color,1);m.use_nodes=True
    n=m.node_tree.nodes;p=n.get("Principled BSDF")
    p.inputs["Base Color"].default_value=(*color,1);p.inputs["Roughness"].default_value=rough;p.inputs["Metallic"].default_value=metal
    if grain:
        noise=n.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=6;noise.inputs["Detail"].default_value=2
        ramp=n.new("ShaderNodeValToRGB");ramp.color_ramp.elements[0].color=(*(v*(1-grain) for v in color),1);ramp.color_ramp.elements[1].color=(*(min(1,v*(1+grain)) for v in color),1)
        m.node_tree.links.new(noise.outputs["Fac"],ramp.inputs["Fac"]);m.node_tree.links.new(ramp.outputs["Color"],p.inputs["Base Color"])
    M[name]=m;return m
def palette(theme):
    colors={"jade":(.055,.25,.21),"indigo":(.045,.105,.22),"slate":(.105,.15,.19),"amber":(.29,.16,.055),"plum":(.20,.095,.20)}
    c=colors[theme]
    mat("tile",c,.47,.08,.22);mat("rib",tuple(min(1,v*1.23+.009) for v in c),.43,.09,.16)
    mat("ridge",tuple(v*.70 for v in c),.42,.10,.12)
    mat("wood",(.26,.082,.043),.54,0,.21);mat("wood_light",(.42,.17,.075),.53,0,.17)
    mat("stone",(.52,.48,.38),.72,0,.12);mat("ivory",(.69,.69,.54),.68,0,.10)
    mat("ink",(.045,.053,.052),.6,0,.12);mat("bronze",(.48,.29,.095),.34,.64,.16)
    mat("jade",(.095,.55,.37),.27,.11,.1);mat("water",(.036,.24,.25),.24,.18,.07)
    mat("paper",(.71,.53,.28),.64,0,.10);mat("red",(.55,.073,.037),.48,0,.12)
def mesh(name,v,f,material,smooth=False):
    me=bpy.data.meshes.new(name);me.from_pydata(v,[],f);me.update()
    o=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(o);o.data.materials.append(M[material])
    if smooth:
        for p in me.polygons:p.use_smooth=True
    return o
def cube(name,center,size,material,bevel=.035):
    x,y,z=center;dx,dy,dz=[v/2 for v in size]
    o=mesh(name,[(x+i*dx,y+j*dy,z+k*dz) for k in (-1,1) for j in (-1,1) for i in (-1,1)],[(0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(0,4,6,2),(1,3,7,5)],material)
    if bevel:
        b=o.modifiers.new("Soft arris","BEVEL");b.width=min(bevel,min(size)*.18);b.segments=2
        o.modifiers.new("Weighted normals","WEIGHTED_NORMAL")
    return o
def rod(a,b,r,material,name="round timber",n=12):
    a,b=Vector(a),Vector(b);axis=b-a
    if axis.length<1e-6:return
    u=axis.normalized().cross(Vector((0,0,1)))
    if u.length<1e-6:u=axis.normalized().cross(Vector((0,1,0)))
    u.normalize();v=axis.normalized().cross(u)
    verts=[tuple(c+r*(cos(2*pi*i/n)*u+sin(2*pi*i/n)*v)) for c in (a,b) for i in range(n)]
    faces=[tuple(reversed(range(n))),tuple(range(n,2*n))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    return mesh(name,verts,faces,material,True)
def sphere(name,c,r,material):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10,radius=r,location=c);o=bpy.context.object;o.name=name;o.data.materials.append(M[material])
    for p in o.data.polygons:p.use_smooth=True
    return o
def tube_batch(name,paths,r,material,n=6):
    vs=[];fs=[]
    for path in paths:
        path=[Vector(p) for p in path];offset=len(vs)
        if len(path)<2:continue
        for i,p in enumerate(path):
            t=(path[min(i+1,len(path)-1)]-path[max(i-1,0)]).normalized();u=t.cross(Vector((0,0,1)))
            if u.length<1e-6:u=t.cross(Vector((1,0,0)))
            u.normalize();v=t.cross(u)
            vs += [tuple(p+r*(cos(2*pi*j/n)*u+sin(2*pi*j/n)*v)) for j in range(n)]
        for k in range(len(path)-1):
            for j in range(n):fs.append((offset+k*n+j,offset+k*n+(j+1)%n,offset+(k+1)*n+(j+1)%n,offset+(k+1)*n+j))
    if vs:return mesh(name,vs,fs,material,True)
def rail(x0,x1,y,z):
    rod((x0,y,z),(x1,y,z),.055,"wood")
    rod((x0,y,z-.38),(x1,y,z-.38),.037,"wood_light")
    count=max(2,round((x1-x0)/.40))
    for i in range(count+1):
        x=x0+(x1-x0)*i/count;rod((x,y,z-.56),(x,y,z+.045),.045,"wood")
def post(x,y,z,h):
    cube("stone foot",(x,y,z+.055),(.34,.34,.11),"stone")
    rod((x,y,z+.11),(x,y,z+h),.125,"wood",n=16)
    for k in (.15,h-.19):
        rod((x,y,z+k),(x,y,z+k+.07),.151,"bronze" if k>.5 else "stone",n=16)
    cube("capital",(x,y,z+h-.04),(.36,.36,.16),"wood_light")
def lantern(x,y,z):
    rod((x,y,z+.26),(x,y,z+.45),.019,"ink")
    sphere("silk lantern",(x,y,z+.13),.16,"paper")
    rod((x,y,z-.07),(x,y,z+.32),.027,"bronze")
def roof(w,d,eave,rise,ridge_ratio=.53,corner=.28,cx=0,cy=0):
    # Four genuinely curved roof panels sharing a ridge. Tile runs are curved meshes.
    W=w/2;D=d/2;R=W*ridge_ratio
    def p(side,u,t):
        if side==0 or side==1:
            x=u*(W+(R-W)*t);y=(1 if side==0 else -1)*D*(1-t)
        else:
            x=(1 if side==2 else -1)*(W+(R-W)*t);y=u*D*(1-t)
        z=eave+rise*(.22*t+.78*t*t)+corner*(abs(u)**6)*(1-t)**2
        return (cx+x,cy+y,z)
    for side in range(4):
        nu=max(18,int((w if side<2 else d)/.12));nt=16
        verts=[p(side,-1+2*i/nu,j/nt) for j in range(nt+1) for i in range(nu+1)]
        faces=[(j*(nu+1)+i,j*(nu+1)+i+1,(j+1)*(nu+1)+i+1,(j+1)*(nu+1)+i) for j in range(nt) for i in range(nu)]
        # Outward-facing (upward) normals: opposite panels have opposite winding.
        # Otherwise the Solidify modifier extrudes above the roof and buries tile ribs.
        if side in (0,3):faces=[tuple(reversed(face)) for face in faces]
        o=mesh("curved glazed roof",verts,faces,"tile",True)
        assert all(p.normal.z>=-1e-5 for p in o.data.polygons if p.area>1e-8), "roof panel normals must face upward"
        b=o.modifiers.new("Roof thickness","SOLIDIFY");b.thickness=.085;b.offset=-1
        count=max(9,round((w if side<2 else d)/.155))
        paths=[]
        for i in range(count+1):
            u=-1+2*i/count
            paths.append([(x,y,z+.045) for x,y,z in [p(side,u,j/18) for j in range(19)]])
        tube_batch("glazed tile ribs",paths,.033,"rib")
        for u in (-1,1):
            tube_batch("curving hip seam",[[(x,y,z+.055) for x,y,z in [p(side,u,j/18) for j in range(19)]]],.066,"ridge",8)
        tube_batch("eave edge",[[p(side,-1+2*i/36,0) for i in range(37)]],.074,"ridge",8)
    ridge=[(cx+R*(-1+2*i/30),cy,eave+rise+.075+.16*(abs(-1+2*i/30)**6)) for i in range(31)]
    tube_batch("ridge cap",[ridge],.096,"ridge",10)
    for side in (-1,1):
        sphere("bronze ridge pearl",(cx+side*R,cy,eave+rise+.29),.09,"bronze")
        tube_batch("upturned ridge fin",[[(cx+side*(R-.20+.36*t),cy,eave+rise+.08+.38*t*t) for t in [j/12 for j in range(13)]]],.052,"bronze",8)
def pavilion(w,d,h,z=0,upper=False,back=False,rails=True):
    # Ground-level open room. No tall platform or walls across front.
    cube("flush stone threshold",(0,0,z+.035),(w,d,.07),"stone",.02)
    xs=(-w*.40,0,w*.40) if w>4.5 else (-w*.39,w*.39)
    ys=(-d*.36,d*.36)
    for x in xs:
        for y in ys:post(x,y,z+.07,h-.07)
    for y in ys:
        cube("main lintel",(0,y,z+h-.13),(w*.9,.21,.22),"wood")
    for x in (xs[0],xs[-1]):
        cube("side lintel",(x,0,z+h-.13),(.21,d*.82,.22),"wood")
    if rails:
        rail(xs[0],xs[-1],ys[1],z+.74)
    if back:
        for i in range(6):
            x=-w*.36+w*.72*i/5;cube("back lattice",(x,ys[1],z+h*.48),(.05,.085,h*.66),"wood_light")
        for j in range(3):
            cube("lattice crossbar",(0,ys[1],z+.55+j*.47),(w*.78,.08,.05),"wood_light")
    for x in (xs[0]+.32,xs[-1]-.32):lantern(x,ys[0],z+h-.63)
    roof(w*1.12,d*1.20,z+h+.02,h*.42)
    if upper:
        # Independent clerestory, supported above lower ridge; taller landmark.
        z2=z+h+h*.34
        cube("clerestory walls",(0,0,z2+.27),(w*.48,d*.42,.64),"ivory")
        for x in (-w*.20,w*.20):
            for y in (-d*.18,d*.18):post(x,y,z2,.78)
        roof(w*.65,d*.66,z2+.83,h*.34,corner=.21)
def ring(cx,cy,z,R,material,r=.04):
    tube_batch("circular ornament",[[(cx+R*cos(2*pi*i/64),cy+R*sin(2*pi*i/64),z) for i in range(65)]],r,material,10)
def build(asset):
    if asset=="scripture_library":
        palette("indigo");pavilion(5.6,3.7,2.6,upper=True,back=True)
        for x in (-1.65,1.65):
            cube("open bookcase",(x,.65,.90),(.88,.44,1.72),"wood")
            for z in (.42,.90,1.38):
                cube("bookshelf",(x,.39,z),(.82,.46,.07),"wood_light")
                for j in range(5):cube("bound scroll",(x-.31+j*.14,.32,z+.16),(.105,.18,.26),"paper" if j%2 else "red",.015)
    elif asset=="lotus_pavilion":
        palette("jade");pavilion(4.0,3.6,2.45,back=False,rails=True)
        cube("tea table",(0,0,.57),(1.1,.72,.14),"wood_light")
        for x in (-.43,.43):
            for y in (-.22,.22):rod((x,y,.08),(x,y,.51),.045,"wood")
        for x in (-.82,.82):cube("stone stool",(x,0,.25),(.42,.42,.5),"ivory")
    elif asset=="star_observatory":
        palette("plum");pavilion(4.0,3.8,2.45,upper=True,back=True)
        rod((0,-.9,.05),(0,-.9,1.26),.16,"bronze")
        for tilt in (0,pi/3,-pi/3):
            tube_batch("celestial ring",[[(.66*cos(2*pi*i/72),-.9+.66*sin(2*pi*i/72)*cos(tilt),1.42+.66*sin(2*pi*i/72)*sin(tilt)) for i in range(73)]],.044,"bronze",8)
        sphere("celestial jade",(0,-.9,1.42),.16,"jade")
    elif asset=="herbal_gallery":
        palette("amber");pavilion(5.8,2.9,2.42,back=True,rails=False)
        for x in (-1.75,0,1.75):
            cube("drying table",(x,-.42,.62),(1.22,.76,.13),"wood_light")
            for xx in (x-.49,x+.49):
                for yy in (-.68,-.16):rod((xx,yy,.07),(xx,yy,.56),.055,"wood")
            for j in range(6):
                sphere("herbal tray",(x-.45+j*.18,-.42,.75),.079,"jade" if j%2 else "paper")
    elif asset=="spirit_spring":
        palette("jade")
        R=2.05;verts=[(R*cos(2*pi*i/64),R*sin(2*pi*i/64),.03) for i in range(64)]+[(R*cos(2*pi*i/64),R*sin(2*pi*i/64),.17) for i in range(64)]
        mesh("flush circular pool",verts,[tuple(range(64,128))]+[(i,(i+1)%64,(i+1)%64+64,i+64) for i in range(64)],"water",True)
        for i in range(32):
            a=2*pi*i/32;x=R*cos(a);y=R*sin(a);o=cube("stone coping",(x,y,.19),(.39,.26,.18),"stone",.035);# rotation around own center by vertex transform
            for v in o.data.vertices:
                X,Y=v.co.x-x,v.co.y-y;v.co.x=x+X*sin(a)+Y*cos(a);v.co.y=y-X*cos(a)+Y*sin(a)
        for i in range(6):
            a=2*pi*i/6;cx=1.08*cos(a);cy=1.08*sin(a)
            for j in range(7):
                t=2*pi*j/7;rod((cx,cy,.18),(cx+.23*cos(t),cy+.23*sin(t),.35),.07,"jade")
            sphere("lotus bud",(cx,cy,.38),.09,"paper")
        ring(0,0,.19,.82,"bronze");rod((0,0,.17),(0,0,.94),.15,"stone");sphere("spring jewel",(0,0,1.08),.23,"jade")
    elif asset=="celestial_gate":
        palette("indigo");w=5.8;h=2.85
        for x in (-2.22,2.22):
            for y in (-.42,.42):post(x,y,.02,h)
        for y in (-.42,.42):
            cube("gate crossbeam",(0,y,h-.34),(w,.24,.31),"wood")
        cube("gate plaque",(0,-.63,h-.59),(2.25,.12,.46),"ink")
        # Plaque intentionally contains no baked text.
        for x in (-2.22,2.22):lantern(x,-.65,h-.76)
        roof(w+1.1,2.35,h+.02,1.05,corner=.37)
        cube("clerestory",(0,0,h+.98),(2.1,.86,.45),"ivory")
        roof(3.05,1.82,h+1.39,.68,corner=.22)
    else:raise ValueError(asset)
def bounds(objects):
    bpy.context.view_layer.update();ps=[o.matrix_world@Vector(v) for o in objects for v in o.bound_box]
    return Vector(tuple(min(p[i] for p in ps) for i in range(3))),Vector(tuple(max(p[i] for p in ps) for i in range(3)))
def scene_setup(lo,hi,N):
    s=bpy.context.scene;s.render.engine="CYCLES";s.cycles.device="CPU";s.cycles.samples=64;s.cycles.use_denoising=False;s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.03;s.cycles.max_bounces=5
    s.render.resolution_x=N;s.render.resolution_y=N;s.render.resolution_percentage=100;s.render.film_transparent=True;s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGBA"
    s.world=bpy.data.worlds.new("Soft warm daylight");s.world.use_nodes=True
    s.world.node_tree.nodes.get("Background").inputs["Color"].default_value=(.83,.90,1,1);s.world.node_tree.nodes.get("Background").inputs["Strength"].default_value=.75
    s.view_settings.view_transform="AgX"
    try:s.view_settings.look="AgX - Medium High Contrast"
    except Exception:pass
    center=Vector((0,0,(lo.z+hi.z)*.46))
    for name,pos,power,size,color in [("Key",(-5,-7,11),2100,7,(1,.86,.71)),("Fill",(6,2,8),1000,8,(.76,.88,1)),("Rim",(-4,7,10),950,6,(1,.93,.80))]:
        d=bpy.data.lights.new(name,"AREA");d.energy=power;d.shape="DISK";d.size=size;d.color=color;o=bpy.data.objects.new(name,d);s.collection.objects.link(o);o.location=center+Vector(pos);o.rotation_euler=(center-o.location).to_track_quat("-Z","Y").to_euler()
    d=bpy.data.cameras.new("MAP01");d.type="ORTHO";d.ortho_scale=N/PPU;d.clip_end=200
    c=bpy.data.objects.new("MAP01",d);s.collection.objects.link(c);direction=Vector((cos(EL)/sqrt(2),-cos(EL)/sqrt(2),sin(EL)));c.location=center+20*direction;c.rotation_euler=(center-c.location).to_track_quat("-Z","Y").to_euler();s.camera=c;bpy.context.view_layer.update()
    return s,c
def screen(s,c,p,N):
    v=world_to_camera_view(s,c,Vector(p));return [v.x*N,(1-v.y)*N]

# World art expansion. Original mesh generators, no imported geometry.
def oct_roof(cx,cy,R,eave,rise,inner=.13):
    for side in range(8):
        a=2*pi*side/8; b=2*pi*(side+1)/8
        def p(u,t):
            x=(1-u)*cos(a)+u*cos(b);y=(1-u)*sin(a)+u*sin(b)
            rr=R*(1-(1-inner)*t)
            z=eave+rise*(.18*t+.82*t*t)+.24*(abs(2*u-1)**5)*(1-t)**2
            return (cx+x*rr,cy+y*rr,z)
        nu=14;nv=14
        vs=[p(i/nu,j/nv) for j in range(nv+1) for i in range(nu+1)]
        fs=[(j*(nu+1)+i,j*(nu+1)+i+1,(j+1)*(nu+1)+i+1,(j+1)*(nu+1)+i) for j in range(nv) for i in range(nu)]
        if (Vector(vs[fs[0][1]])-Vector(vs[fs[0][0]])).cross(Vector(vs[fs[0][3]])-Vector(vs[fs[0][0]])).z<0:fs=[tuple(reversed(f)) for f in fs]
        o=mesh("octagonal glazed roof panel",vs,fs,"tile",True)
        mod=o.modifiers.new("roof underside","SOLIDIFY");mod.thickness=.075;mod.offset=-1
        paths=[[(x,y,z+.043) for x,y,z in [p(i/14,j/18) for j in range(19)]] for i in range(15)]
        tube_batch("radiating curved glazed tiles",paths,.028,"rib")
        tube_batch("hip ridge",[[p(0,j/20) for j in range(21)]],.056,"ridge")
        tube_batch("curved eave",[[p(i/24,0) for i in range(25)]],.055,"ridge")
        x,y,z=p(0,0);sphere("eave jewel",(x,y,z+.07),.067,"bronze")
    rod((cx,cy,eave+rise-.04),(cx,cy,eave+rise+.31),R*inner*.6,"bronze")
def polygon_cylinder(name,c,R,h,material,n=32):
    x,y,z=c
    vs=[(x+R*cos(2*pi*i/n),y+R*sin(2*pi*i/n),z+k*h) for k in (0,1) for i in range(n)]
    fs=[tuple(reversed(range(n))),tuple(range(n,2*n))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    return mesh(name,vs,fs,material)
def ellipsoids(name,items,material,n=10,m=6):
    vs=[];fs=[]
    for x,y,z,rx,ry,rz in items:
        off=len(vs)
        for j in range(m+1):
            p=pi*j/m
            for i in range(n):
                a=2*pi*i/n;vs.append((x+rx*sin(p)*cos(a),y+ry*sin(p)*sin(a),z+rz*cos(p)))
        for j in range(m):
            for i in range(n):fs.append((off+j*n+i,off+j*n+(i+1)%n,off+(j+1)*n+(i+1)%n,off+(j+1)*n+i))
    if vs:return mesh(name,vs,fs,material,True)
def stone_arch_segment(a,b,ri,ro,center_z,half_depth,material):
    v=[(r*cos(t),y,center_z+r*sin(t)) for y in (-half_depth,half_depth) for r in (ri,ro) for t in (a,b)]
    return mesh("individual carved arch voussoir",v,[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)],material)
def pine(cx,cy,h,seed):
    import random
    rng=random.Random(seed);z0=.02
    trunk=[Vector((cx,cy,z0)),Vector((cx+.13*h,cy-.05*h,h*.42)),Vector((cx+.06*h,cy+.1*h,h*.79)),Vector((cx-.03*h,cy+.13*h,h))]
    for i,(a,b) in enumerate(zip(trunk,trunk[1:])):rod(a,b,.09*h*(1-.23*i),"wood",n=10)
    blobs=[];small=[]
    for i in range(9):
        ang=i*2.399;z=h*(.38+i*.066);r=h*(.42-i*.024);x=cx+r*cos(ang);y=cy+r*sin(ang)
        mid=Vector((cx+.06*h,cy+.04*h,z-.12*h));tip=Vector((x,y,z))
        rod(mid,tip,.035*h*(1-i*.045),"wood",n=8)
        for j in range(6):
            th=j*2*pi/6;rr=r*.48
            xx=x+rr*cos(th);yy=y+rr*sin(th);zz=z+rng.uniform(-.04,.05)*h
            blobs.append((xx,yy,zz,r*.62,r*.46,h*.09))
            small.append((xx-.05,yy,zz+h*.065,r*.47,r*.34,h*.07))
    ellipsoids("cloud-cut pine boughs",blobs,"pine_dark");ellipsoids("pine foliage upper highlights",small,"pine_light")
def landscape_mats():
    mat("pine_dark",(.055,.18,.10),.78,0,.23);mat("pine_light",(.17,.34,.12),.75,0,.18)
    mat("rock",(.25,.29,.27),.82,0,.22);mat("moss",(.15,.24,.075),.83,0,.25)
    mat("peach_deep",(.48,.14,.23),.79,0,.16);mat("peach_light",(.86,.43,.52),.74,0,.10);mat("peach_tip",(.91,.70,.67),.76,0,.08)
    mat("lotus",(.62,.22,.34),.64,0,.12);mat("sand",(.47,.44,.31),.84,0,.14)
def build_world(asset):
    import random
    if asset=="cloudwatch_pagoda":
        palette("indigo")
        polygon_cylinder("octagonal flush plinth",(0,0,0),2.35,.12,"stone",8)
        for i,(R,base,h) in enumerate([(1.68,.12,2.3),(1.28,2.98,1.61),(.90,5.02,1.15)]):
            for j in range(8):
                a=j*2*pi/8;post(R*cos(a),R*sin(a),base,h)
            if i:
                polygon_cylinder("octagonal clerestory core",(0,0,base),R*.69,h*.92,"ivory",8)
            for j in range(8):
                a=j*2*pi/8;b=(j+1)*2*pi/8
                rod((R*cos(a),R*sin(a),base+h-.1),(R*cos(b),R*sin(b),base+h-.1),.12,"wood")
                if j%2==0:lantern(.94*R*cos(a),.94*R*sin(a),base+h-.48)
            oct_roof(0,0,R*1.55,base+h,.77 if i==0 else .55)
        for z,r in [(6.80,.17),(7.05,.12),(7.26,.07)]:
            sphere("celestial finial",(0,0,z),r,"bronze")
    elif asset=="jade_moon_gate":
        palette("jade")
        for i in range(28):
            a=2*pi*i/28+.012;b=2*pi*(i+1)/28-.012
            stone_arch_segment(a,b,1.25,1.53,1.60,.23,"ivory" if i%3 else "stone")
        for side in (-1,1):
            x=side*2.14
            cube("white garden screen",(x,0,1.12),(1.33,.41,2.24),"ivory")
            cube("grey dado",(x,0,.19),(1.37,.48,.38),"stone")
            for z in (.42,1.94):
                cube("dark timber trim",(x,0,z),(1.34,.48,.09),"wood")
            roof(1.66,.92,2.25,.42,cx=x,corner=.09,ridge_ratio=.62)
            post(side*2.88,0,0,2.23)
            lantern(side*1.72,-.36,1.95)
        roof(3.42,1.42,3.17,.72,corner=.24)
    elif asset=="rain_bridge":
        palette("slate");L=3.45;W=1.0
        def deck_z(x):return .07+.70*max(0,1-(x/L)**2)
        for i in range(24):
            x=-L+2*L*(i+.5)/24
            cube("stone bridge voussoir",(x,0,deck_z(x)-.055),(2*L/24+.018,2*W,.20),"stone",.02)
        for side in (-1,1):
            for j in range(9):
                x=-L+2*L*j/8;z=deck_z(x)
                rod((x,side*W,z),(x,side*W,z+.66),.067,"wood")
            tube_batch("arched handrail",[[(x,side*W,deck_z(x)+.66) for x in [-L+2*L*j/40 for j in range(41)]]],.069,"wood")
            for x in (-2.2,0,2.2):
                post(x,side*.86,deck_z(x),2.7-deck_z(x))
            cube("gallery lintel",(0,side*.86,2.61),(5.25,.19,.21),"wood")
        roof(5.82,2.62,2.74,.94,corner=.32)
        for x in (-1.38,1.38):
            for y in (-.80,.80):lantern(x,y,2.13)
    elif asset=="sword_trial_court":
        palette("plum")
        polygon_cylinder("flush circular slate court",(0,0,0),3.0,.065,"stone",64)
        for R in (2.85,2.28,1.30):ring(0,0,.082,R,"bronze",.027)
        for j in range(8):
            a=j*2*pi/8
            rod((1.34*cos(a),1.34*sin(a),.085),(2.26*cos(a),2.26*sin(a),.085),.035,"bronze")
            x=2.7*cos(a);y=2.7*sin(a)
            polygon_cylinder("carved jade rune post",(x,y,.065),.24,.70,"ivory",8)
            sphere("spirit stone",(x,y,.87),.15,"jade")
        polygon_cylinder("sword plinth",(0,0,.065),.64,.23,"ink",8)
        # Faceted blade, guard and pommel. All decoration is solid geometry, not baked VFX.
        mesh("celestial sword blade",[(-.19,0,.26),(.19,0,.26),(.32,0,2.91),(-.32,0,2.91),(0,-.095,.46),(0,-.14,2.8),(0,.095,.46),(0,.14,2.8)],[(0,1,4),(1,2,5,4),(2,3,5),(3,0,4,5),(0,6,1),(1,6,7,2),(2,7,3),(3,7,6,0)],"jade")
        cube("sword crossguard",(0,0,3.02),(1.11,.28,.16),"bronze",.06)
        rod((0,0,3.10),(0,0,3.60),.10,"ink",n=12);sphere("pommel",(0,0,3.66),.15,"bronze")
    elif asset=="cloud_rockery":
        palette("slate");landscape_mats();rng=random.Random(842)
        for i,(x,y,h) in enumerate([(-1.25,.2,1.70),(.1,.55,2.30),(1.38,.35,1.38),(-.7,-.72,.82),(.9,-.64,.62)]):
            R=.50+h*.25;n=8;vs=[]
            for j in range(5):
                f=j/4;rr=R*(1-.70*f)
                for k in range(n):
                    a=2*pi*k/n;noise=rng.uniform(.76,1.23)
                    vs.append((x+rr*cos(a)*noise+.18*f,y+rr*sin(a)*noise,h*f+.04))
            fs=[(j*n+k,j*n+(k+1)%n,(j+1)*n+(k+1)%n,(j+1)*n+k) for j in range(4) for k in range(n)]+[tuple(range(4*n,5*n))]
            mesh("weathered scholar rock",vs,fs,"rock")
            ellipsoids("moss pockets",[(x+.12,y-.22,h*.12,R*.7,R*.48,.09)],"moss")
        pine(-1.0,.20,2.75,42);pine(1.0,.72,1.90,41)
    elif asset=="peach_blossom_grove":
        palette("slate");landscape_mats();rng=random.Random(2525)
        for ix,(cx,cy,h) in enumerate([(-1.45,.2,3.0),(1.46,.62,3.45),(0,-1.0,2.45)]):
            rod((cx,cy,0),(cx+.13,cy,h*.47),.12,"wood")
            deep=[];light=[];tip=[]
            for i in range(8):
                a=i*2.399+ix;rr=h*rng.uniform(.24,.39);z=h*rng.uniform(.64,.95)
                x=cx+rr*cos(a);y=cy+rr*sin(a)
                rod((cx+.13,cy,h*.39),(x,y,z-.13),.037,"wood",n=8)
                for j in range(7):
                    th=2*pi*j/7;r=h*.13
                    xx=x+r*cos(th);yy=y+r*sin(th);zz=z+rng.uniform(-.13,.13)
                    deep.append((xx,yy,zz,h*.15,h*.13,h*.115));light.append((xx-.02,yy,zz+.10,h*.11,h*.10,h*.10))
                    if j%2==0:tip.append((xx,yy,zz+.18,h*.065,h*.065,h*.05))
            ellipsoids("deep pink blossom clusters",deep,"peach_deep");ellipsoids("blossom highlights",light,"peach_light");ellipsoids("pale spring petals",tip,"peach_tip")
        cube("garden stone bench",(0,.38,.34),(1.55,.5,.16),"stone")
        for x in (-.55,.55):cube("bench foot",(x,.38,.12),(.20,.40,.24),"stone")
    elif asset=="bamboo_court":
        palette("jade");landscape_mats();rng=random.Random(121)
        for group in [(-1.18,.5),(1.30,.70),(-.95,-.9),(1.08,-.65)]:
            for i in range(6):
                cx=group[0]+rng.uniform(-.39,.39);cy=group[1]+rng.uniform(-.40,.40);h=rng.uniform(2.1,3.75)
                x=cx+rng.uniform(-.26,.26);y=cy+rng.uniform(-.22,.22)
                rod((cx,cy,0),(x,y,h),.045,"pine_light",n=10)
                for j in range(1,8):
                    t=j/8;xx=cx+(x-cx)*t;yy=cy+(y-cy)*t
                    rod((xx,yy,h*t-.018),(xx,yy,h*t+.018),.055,"jade",n=10)
                vs=[];fs=[]
                for j in range(12):
                    a=rng.uniform(0,2*pi);t=rng.uniform(.45,.99);r=rng.uniform(.28,.65);c=Vector((cx+(x-cx)*t,cy+(y-cy)*t,h*t));end=c+Vector((r*cos(a),r*sin(a),rng.uniform(-.25,.17)))
                    rod(c,end,.014,"pine_dark",n=6)
                    for k in range(3):
                        q=c+(end-c)*(k+1)/3;ang=a+(-1)**k*.8;v=Vector((cos(ang),sin(ang),-.35));side=Vector((-sin(ang),cos(ang),0))*.045;l=.30
                        off=len(vs);vs.extend([tuple(q),tuple(q+v*l*.42+side),tuple(q+v*l),tuple(q+v*l*.42-side)]);fs.append(tuple(range(off,off+4)))
                mesh("lanceolate bamboo leaves",vs,fs,"pine_dark")
        for i in range(5):cube("garden step",(0,-1.3+i*.62,.045),(.56,.42,.09),"stone",.045)
    elif asset=="moon_lotus_pond":
        palette("jade");landscape_mats();rng=random.Random(768)
        n=64;xy=[]
        for i in range(n):
            a=2*pi*i/n;r=1+.10*cos(3*a)+.065*sin(5*a);xy.append((r*2.8*cos(a),r*1.9*sin(a)))
        mesh("irregular jade water surface",[(x,y,.035) for x,y in xy],[tuple(range(n))],"water")
        for i in range(0,n,2):
            x,y=xy[i];ellipsoids("natural shoreline stone",[(x,y,.07,.23+rng.random()*.12,.19+rng.random()*.10,.13)],"rock",8,5)
        for i in range(9):
            a=i*2.399;r=rng.uniform(.45,1.48);x=r*cos(a);y=r*.74*sin(a);R=rng.uniform(.17,.34)
            vs=[(x,y,.061)]+[(x+R*cos(2*pi*j/20),y+R*sin(2*pi*j/20),.065) for j in range(1,20)]
            mesh("notched lotus leaf",vs,[(0,j,j+1) for j in range(1,len(vs)-1)],"jade")
            if i%2==0:
                petals=[]
                for j in range(8):
                    a=j*pi/4;petals.append((x+.09*cos(a),y+.09*sin(a),.13,.09,.07,.055))
                ellipsoids("lotus blossom",petals,"lotus")
                sphere("lotus heart",(x,y,.15),.048,"paper")
        for x,y in [(-2.18,1.08),(1.92,-1.0)]:
            ellipsoids("shore moss",[(x,y,.12,.46,.38,.12)],"moss")
    else: raise ValueError(asset)

def sanitize_render_geometry(objects):
    # Cycles BVH build crashed on the complex first pagoda scene on Ubuntu.
    # Evaluate modifiers, weld tiny duplicate vertices, remove degenerate faces,
    # triangulate explicitly, and validate real geometry before constructing the BVH.
    bpy.context.view_layer.update()
    dg=bpy.context.evaluated_depsgraph_get()
    for o in objects:
        evaluated=o.evaluated_get(dg)
        clean=bpy.data.meshes.new_from_object(evaluated,preserve_all_data_layers=True,depsgraph=dg)
        o.modifiers.clear()
        o.data=clean
        bm=bmesh.new();bm.from_mesh(clean)
        bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=0.00001)
        bmesh.ops.dissolve_degenerate(bm,edges=list(bm.edges),dist=0.000001)
        bad=[f for f in bm.faces if f.calc_area()<1e-10]
        if bad:bmesh.ops.delete(bm,geom=bad,context="FACES")
        loose=[v for v in bm.verts if not v.link_faces]
        if loose:bmesh.ops.delete(bm,geom=loose,context="VERTS")
        if not bm.faces: raise RuntimeError("Sanitization removed all faces: "+o.name)
        bmesh.ops.triangulate(bm,faces=list(bm.faces))
        bm.to_mesh(clean);bm.free();clean.validate(verbose=False);clean.update()
        assert all(math.isfinite(v) for p in clean.vertices for v in p.co)
    bpy.context.view_layer.update()
    print("SANITIZED_RENDER_MESHES",len(objects),flush=True)

groups={"landmarks":["cloudwatch_pagoda","jade_moon_gate"],"courts":["rain_bridge","sword_trial_court"],"gardens":["cloud_rockery","peach_blossom_grove"],"nature":["bamboo_court","moon_lotus_pond"]}
records=[]
for asset in groups[GROUP]:
    bpy.ops.wm.read_factory_settings(use_empty=True);M.clear();build_world(asset)
    objects=[o for o in bpy.context.scene.objects if o.type=="MESH"]
    if GROUP=="landmarks":sanitize_render_geometry(objects)
    lo,hi=bounds(objects)
    root=bpy.data.objects.new("Original architecture root",None);bpy.context.scene.collection.objects.link(root)
    for o in objects:
        world=o.matrix_world.copy();o.parent=root;o.matrix_world=world
    extent=hi-lo;N=max(512,math.ceil((max((extent.x+extent.y)*50,(extent.x+extent.y)*26+extent.z*PPU*cos(EL))+150)/128)*128)
    assert N<=1792
    s,c=scene_setup(lo,hi,N)
    if GROUP=="landmarks":
        s.render.threads_mode="FIXED";s.render.threads=2
        if hasattr(s.cycles,"use_bvh_spatial_split"):s.cycles.use_bvh_spatial_split=False
    origin=screen(s,c,(0,0,0),N);a=screen(s,c,(1,0,0),N);b=screen(s,c,(0,-1,0),N)
    delta=[[(a[i]-origin[i])/2 for i in range(2)],[(b[i]-origin[i])/2 for i in range(2)]]
    assert all(abs(delta[j][i]-((25,13),(-25,13))[j][i])<.015 for j in range(2) for i in range(2)),delta
    # Editable original Blender project; no third-party geometry.
    bpy.ops.wm.save_as_mainfile(filepath=str((OUT/(asset+".blend")).resolve()))
    for r in range(4):
        root.matrix_world=Matrix.Rotation(-r*pi/2,4,"Z");bpy.context.view_layer.update();low,high=bounds(objects)
        f=asset+"_r"+str(r)+"_raw.png";s.render.filepath=str((OUT/f).resolve());bpy.ops.render.render(write_still=True)
        records.append({"asset":asset,"rotation":r,"raw":f,"anchor_2x":origin,"projection":delta,"bounds_min":list(low),"bounds_max":list(high),"original_geometry":True,"mesh_objects":len(objects),"blend":asset+".blend"})
    print("ORIGINAL_BAKED_FOUR",asset,flush=True)
    (OUT/"raw.json").write_text(json.dumps(records,indent=2))
