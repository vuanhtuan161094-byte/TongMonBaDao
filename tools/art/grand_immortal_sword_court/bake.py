"""Original scripted Blender architectural models. No imported geometry or paid service."""
import bpy, bmesh, math, json, pathlib, sys, hashlib
from mathutils import Vector,Matrix
from bpy_extras.object_utils import world_to_camera_view
from math import sin,cos,pi,sqrt
OUT=pathlib.Path("sword_output")/sys.argv[sys.argv.index("--")+1];OUT.mkdir(parents=True,exist_ok=True)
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
def polygon_cylinder(name,c,R,h,material,n=32):
    x,y,z=c
    vs=[(x+R*cos(2*pi*i/n),y+R*sin(2*pi*i/n),z+k*h) for k in (0,1) for i in range(n)]
    fs=[tuple(reversed(range(n))),tuple(range(n,2*n))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    return mesh(name,vs,fs,material)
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

import numpy as np
from collections import deque
SOURCE={r["id"]:r for r in json.loads(pathlib.Path("sword_models/sources.json").read_text())}
COLORS={"silver":(.65,.73,.78),"jade":(.08,.54,.34),"azure":(.12,.37,.75),"amber":(.86,.43,.10),"violet":(.40,.18,.65),"obsidian":(.075,.10,.17),"celestial":(.78,.79,.59)}
def import_sword(family,variant,height,pos=(0,0,0),angle=0,display_width=1.0):
    p=pathlib.Path("sword_models")/(family+".glb")
    assert hashlib.sha256(p.read_bytes()).hexdigest()==SOURCE[family]["sha256"]
    before=set(bpy.context.scene.objects)
    bpy.ops.import_scene.gltf(filepath=str(p.resolve()));bpy.context.view_layer.update()
    new=[o for o in bpy.context.scene.objects if o not in before]
    def scabbard(o):
        while o:
            if any(k in o.name.lower() for k in ("scabbard","sheath","blade cover")):return True
            o=o.parent
        return False
    keep=[o for o in new if o.type=="MESH" and not scabbard(o)]
    assert keep,"missing sword mesh"
    # Preserve UVs and source topology, discard only named scabbard subtree.
    removed=[o.name for o in new if o.type=="MESH" and o not in keep]
    for o in keep:
        transform=o.matrix_world.copy();o.data=o.data.copy();o.parent=None;o.matrix_world=Matrix.Identity(4);o.data.transform(transform)
    for o in new:
        if o not in keep:bpy.data.objects.remove(o,do_unlink=True)
    points=np.array([tuple(v.co) for o in keep for v in o.data.vertices]);lo=points.min(0);hi=points.max(0);span=hi-lo
    axis=int(span.argmax());assert span[axis]>max(span[i] for i in range(3) if i!=axis)*2
    # Determine narrow tip end from the actual mesh rather than inventing a weapon shape.
    def width(sign):
        sel=points[:,axis]<=lo[axis]+span[axis]*.075 if sign==1 else points[:,axis]>=hi[axis]-span[axis]*.075
        q=points[sel];return float(np.linalg.norm(np.ptp(q,axis=0))) if len(q)>1 else 0.0
    tip_sign=1 if width(1)<=width(-1) else -1
    direction=Vector(tuple(float(tip_sign if i==axis else 0) for i in range(3)))
    rot=direction.rotation_difference(Vector((0,0,1))).to_matrix().to_4x4()
    for o in keep:o.data.transform(rot)
    if display_width != 1.0:
        # Art-only monument proportion: align the blade plane to a ground axis.
        # This avoids edge-on disappearance in all four MAP01 rotations.
        xy=np.array([tuple(v.co)[:2] for o in keep for v in o.data.vertices]);_,eigen=np.linalg.eigh(np.cov(xy.T));axis2=eigen[:,-1]
        align=Matrix.Rotation(-math.atan2(float(axis2[1]),float(axis2[0])),4,"Z")
        widen=Matrix.Diagonal((display_width,1.0,1.0,1.0))
        for o in keep:o.data.transform(widen @ align)
    a,b=bounds(keep);scale=height/(b.z-a.z)
    normal=Matrix.Translation(Vector(pos)) @ Matrix.Rotation(angle,4,"Z") @ Matrix.Scale(scale,4) @ Matrix.Translation(Vector((-(a.x+b.x)/2,-(a.y+b.y)/2,-a.z)))
    for o in keep:o.data.transform(normal)
    # Materials are per-import copies; no baked glow or animated effects.
    mats={}
    for o in keep:
        for slot in o.material_slots:
            original=slot.material
            if original is None:continue
            if original.name not in mats:
                m=original.copy();mats[original.name]=m
                if m.use_nodes:
                    for n in list(m.node_tree.nodes):
                        if n.type!="BSDF_PRINCIPLED":continue
                        em=n.inputs.get("Emission Strength")
                        if em is not None:
                            for l in list(em.links):m.node_tree.links.remove(l)
                            em.default_value=0
                        bc=n.inputs.get("Base Color")
                        if bc is not None:
                            name=original.name.lower()
                            if any(k in name for k in ("blade","crystal","ember","edge","steel","core","energy","metal")) and not any(k in name for k in ("guard","pommel","grip","gold","brass")):
                                if bc.is_linked:
                                    link=bc.links[0];up=link.from_socket;m.node_tree.links.remove(link)
                                    mix=m.node_tree.nodes.new("ShaderNodeMixRGB");mix.blend_type="MIX";mix.inputs[0].default_value=.52;mix.inputs[2].default_value=(*COLORS[variant],1)
                                    m.node_tree.links.new(up,mix.inputs[1]);m.node_tree.links.new(mix.outputs[0],bc)
                                else:bc.default_value=(*COLORS[variant],1)
                            elif variant!="silver" and any(k in name for k in ("grip","leather","wrap")) and not bc.is_linked:
                                bc.default_value=(*(v*.42 for v in COLORS[variant]),1)
                m.name=family+"_"+variant+"_"+original.name
            slot.material=mats[original.name]
    return keep,{"family":family,"variant":variant,"source_sha256":SOURCE[family]["sha256"],"removed_scabbard_meshes":removed,"orientation_tip_end":tip_sign,"display_width_multiplier":display_width,"material_names":sorted(mats)}

def add_gallery(x,y,theme):
    before=set(bpy.context.scene.objects);pavilion(3.8,2.5,2.3,back=True,rails=False)
    for o in set(bpy.context.scene.objects)-before:o.location+=Vector((x,y,0))

def build_court(tier):
    palette(("slate","jade","indigo","plum")[tier-1])
    mat("court_stone",(.26,.33,.31),.76,0,.16)
    mat("court_border",(.17,.24,.25),.65,0,.16)
    mat("court_inlay",(.38,.50,.46),.55,.15,.08)
    size=[10,12,14,16][tier-1];h=size/2
    # Broad level court, no floating platform. Central monument stays in place.
    cube("court foundation",(0,0,.026),(size,size,.052),"court_stone",.008)
    for sign in (-1,1):
        cube("border", (sign*(h-.18),0,.056),(.28,size,.012),"court_border",0)
        cube("border", (0,sign*(h-.18),.056),(size-.56,.28,.012),"court_border",0)
    paths=[]
    for i in range(-int(h)+1,int(h)):
        paths.extend([[(i,-h+.3,.059),(i,h-.3,.059)],[(-h+.3,i,.059),(h-.3,i,.059)]])
    tube_batch("subtle stone paving seams",paths,.009,"court_inlay",4)
    # Patterned annulus made of actual stone faces, flush with the walking floor.
    if tier>=2:
        mat("court_jade_inlay",(.085,.28,.23),.6,.12,.13)
        mat("court_pale_inlay",(.46,.52,.43),.65,.03,.10)
        for j in range(32):
            inner=h*.46;outer=inner+.30;aa=j*pi/16+.012;bb=(j+1)*pi/16-.012
            mesh("segmented inlaid ring",[(inner*cos(aa),inner*sin(aa),.070),(outer*cos(aa),outer*sin(aa),.070),(outer*cos(bb),outer*sin(bb),.070),(inner*cos(bb),inner*sin(bb),.070)],[(0,1,2,3)],"court_jade_inlay" if j%2==0 else "court_pale_inlay")
        if tier>=3:
            for j in range(8):
                a=j*pi/4;cx,cy=h*.57*cos(a),h*.57*sin(a)
                # Decorative cloud/diamond inlays on the floor, not collision or VFX.
                vertices=[(cx+.30*cos(a+i*pi/2),cy+.30*sin(a+i*pi/2),.072) for i in range(4)]
                mesh("jade diamond floor ornament",vertices,[(0,1,2,3)],"court_jade_inlay")
    for r in (1.55,h*.46,h*.76):ring(0,0,.073,r,"bronze" if tier>1 else "court_inlay",.021)
    for j in range(8):
        a=j*pi/4
        rod((1.63*cos(a),1.63*sin(a),.074),(h*.75*cos(a),h*.75*sin(a),.074),.020,"court_inlay")
    # Small central pedestal; not a raised floor.
    R=.65+.13*tier
    polygon_cylinder("monument footing",(0,0,.055),R,.16,"court_border",12)
    polygon_cylinder("monument jade socket",(0,0,.215),R*.72,.20,"jade" if tier>=2 else "stone",12)
    ring(0,0,.424,R*.58,"bronze",.039)
    family=["jian","crystal","jian","crystal"][tier-1]
    variant=["silver","jade","amber","azure"][tier-1]
    _,credit=import_sword(family,variant,[2.4,3.2,4.0,4.8][tier-1],(0,0,.42),0,display_width=1.85)
    used=[credit]
    count=[0,4,6,8][tier-1]
    # Satellite swords on separate pedestals. Keep them away from core training slots.
    for j in range(count):
        a=j*2*pi/count;radius=h-.95;x=radius*cos(a);y=radius*sin(a)
        # Keep the south entry axis free: replace that sword by a symmetrically offset one.
        if y<-h+.97 and abs(x)<.6:
            a+=.20;x=radius*cos(a);y=radius*sin(a)
        polygon_cylinder("satellite sword socket",(x,y,.055),.36,.22,"court_border",8)
        polygon_cylinder("jade socket",(x,y,.275),.25,.12,"jade",8)
        _,r=import_sword(("jian","crystal","flame")[j%3],("jade","azure","amber","violet")[j%4],1.08+tier*.13,(x,y,.395),0 if j%2==0 else pi/2,display_width=1.55);used.append(r)
    # Rear-corner galleries, off the open center; real original roof geometry.
    if tier>=3:
        for x in (-h+2.25,h-2.25):add_gallery(x,h-1.65,"jade")
    # Inlaid stone corner lanterns; no walls across the front or around work slots.
    for x in (-h+.72,h-.72):
        for y in (-h+.72,h-.72):
            polygon_cylinder("lantern base",(x,y,.055),.29,.13,"stone",8)
            polygon_cylinder("jade lantern column",(x,y,.185),.16,.62,"court_border",8)
            sphere("spirit lantern stone",(x,y,.88),.15,"jade")
    return size,used,count

def nav_check(objects,size,tier):
    # Conservative evaluated mesh AABBs intersecting the actor's lower 1.1 tiles.
    # Ground and flat inlays below .12 remain walkable; overhead roofs do not block.
    bpy.context.view_layer.update()
    dg=bpy.context.evaluated_depsgraph_get();rects=[]
    for o in objects:
        eo=o.evaluated_get(dg);p=[eo.matrix_world@Vector(c) for c in eo.bound_box]
        lo=[min(v[i] for v in p) for i in range(3)];hi=[max(v[i] for v in p) for i in range(3)]
        if hi[2]>.12 and lo[2]<1.1:
            rects.append([lo[0]-.19,lo[1]-.19,hi[0]+.19,hi[1]+.19])
    h=size/2
    def inside(x,y):return (abs(x)<=h-.27 and abs(y)<=h-.27) or (abs(x)<=.60 and -9.5<=y<=-h+.55)
    def safe(x,y):return inside(x,y) and not any(a<=x<=c and b<=y<=d for a,b,c,d in rects)
    grid={(i,j) for i in range(-20,21) for j in range(-20,21) if safe(i/2,j/2)}
    entry=(0,-19);assert entry in grid
    moves=((1,0),(-1,0),(0,1),(0,-1))
    def adjacent(n,allowed):
        for dx,dy in moves:
            m=(n[0]+dx,n[1]+dy)
            if m in allowed and all(safe((n[0]+dx*f)/2,(n[1]+dy*f)/2) for f in (.25,.5,.75)):yield m
    seen={entry};q=deque([entry]);edges=[]
    while q:
        n=q.popleft()
        for m in adjacent(n,grid):
            if m not in seen:seen.add(m);q.append(m)
            if n<m:edges.append((n,m))
    stable=[(-5,-5),(5,-5),(-5,5),(5,5)]
    assert all(n in seen for n in stable),("core work slot blocked",stable)
    slots=stable[:];count=[4,8,12,16][tier-1]
    options=sorted(seen,key=lambda p:(abs(np.hypot(*p)-(size*.64)),p[0],p[1]))
    for p in options:
        if len(slots)>=count:break
        if abs(p[1])>size-2 or abs(p[0])>size-2 or np.hypot(*p)<3.2:continue
        if all(np.hypot(p[0]-x,p[1]-y)>=3 for x,y in slots):slots.append(p)
    assert len(slots)==count,(len(slots),count)
    def rotate(n,r):
        x,y=n
        for _ in range(r):x,y=y,-x
        return (x,y)
    tests=[]
    for r in range(4):
        nodes={rotate(n,r) for n in seen};g={n:[] for n in nodes}
        for u,v in edges:
            u,v=rotate(u,r),rotate(v,r);g[u].append(v);g[v].append(u)
        start=rotate(entry,r);s={start};q=deque([start])
        while q:
            for m in g[q.popleft()]:
                if m not in s:s.add(m);q.append(m)
        assert s==nodes and all(rotate(n,r) in s for n in slots)
        tests.append({"rotation":r,"connected_nodes":len(nodes),"edges":len(edges),"slots":len(slots)})
    return {"coordinate_system":"Blender x,y in half-tile units; MAP01 x,-y","footprint":[size,size],"reserved_plot":[20,20],"entry_half_tiles":entry,"slots_half_tiles":slots,"connected_nodes_half_tiles":sorted(seen),"edges_half_tiles":edges,"obstacle_aabb_tiles":rects,"four_rotation_graph_checks":tests,"method":"conservative static AABB and sampled edges; no crowd simulation or runtime pathfinding"}
def bake(asset,objects,credits,nav=None):
    lo,hi=bounds(objects)
    root=bpy.data.objects.new("MAP01 pivot",None);bpy.context.scene.collection.objects.link(root)
    for o in objects:
        world=o.matrix_world.copy();o.parent=root;o.matrix_world=world
    extent=hi-lo
    N=max(384,math.ceil((max((extent.x+extent.y)*50,(extent.x+extent.y)*26+extent.z*PPU*cos(EL))+150)/128)*128)
    assert N<=2304,(asset,N)
    s,c=scene_setup(lo,hi,N)
    s.cycles.samples=32 if nav else 24;s.cycles.adaptive_threshold=.06;s.cycles.max_bounces=4
    s.render.threads_mode="FIXED";s.render.threads=4
    origin=screen(s,c,(0,0,0),N);a=screen(s,c,(1,0,0),N);b=screen(s,c,(0,-1,0),N)
    delta=[[(a[i]-origin[i])/2 for i in range(2)],[(b[i]-origin[i])/2 for i in range(2)]]
    assert np.allclose(delta,[[25,13],[-25,13]],atol=.015),delta
    # Store real editable mesh, including imported source geometry and material variants.
    bpy.ops.wm.save_as_mainfile(filepath=str((OUT/(asset+".blend")).resolve()))
    local=[]
    for r in range(4):
        root.matrix_world=Matrix.Rotation(-r*pi/2,4,"Z");bpy.context.view_layer.update()
        f=asset+"_r"+str(r)+"_raw.png";s.render.filepath=str((OUT/f).resolve());bpy.ops.render.render(write_still=True)
        low,high=bounds(objects)
        local.append({"asset":asset,"rotation":r,"raw":f,"anchor_2x":origin,"projection":delta,"bounds_min":list(low),"bounds_max":list(high),"blend":asset+".blend","sources":credits,"nav":asset+"_nav.json" if nav else None})
    if nav:(OUT/(asset+"_nav.json")).write_text(json.dumps(nav,separators=(",",":")))
    return local
records=[]
if GROUP in ("jian","crystal","flame"):
    for variant in COLORS:
        bpy.ops.wm.read_factory_settings(use_empty=True);M.clear()
        objects,credit=import_sword(GROUP,variant,3.0,angle=pi/9)
        records+=bake(GROUP+"_"+variant,objects,[credit])
        (OUT/"raw.json").write_text(json.dumps(records,indent=2))
else:
    tier=int(GROUP[-1])
    bpy.ops.wm.read_factory_settings(use_empty=True);M.clear()
    size,credits,count=build_court(tier)
    objects=[o for o in bpy.context.scene.objects if o.type=="MESH"]
    sanitize_render_geometry(objects)
    nav=nav_check(objects,size,tier);nav["satellite_swords"]=count
    records+=bake("sword_court_t"+str(tier),objects,credits,nav)
    (OUT/"raw.json").write_text(json.dumps(records,indent=2))
(OUT/"source_credits.json").write_text(json.dumps(list(SOURCE.values()),indent=2))
print("SWORD_BATCH_COMPLETE",GROUP,len(records),flush=True)
