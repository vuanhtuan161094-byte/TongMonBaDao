"""Camera-scale closure: exact L01 parents, new independent cultivation floor bank.
No locked source scene is saved over, no maps, no interiors or simulation."""
import bpy,ast,sys,math,json,hashlib,random
from pathlib import Path
from mathutils import Vector
D=Path(__file__).resolve().parent
sys.path.insert(0,str(D))
from professional_blender_craft import source_pbr,node_image,noise,ramp,mix,bump,mathnode
from PIL import Image, ImageDraw
root,out=map(lambda x:Path(x).resolve(),sys.argv[sys.argv.index("--")+1:-1]);group=sys.argv[-1]
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def defs(path,names):
    t=ast.parse(path.read_text())
    exec(compile(ast.Module(body=[n for n in t.body if isinstance(n,ast.FunctionDef) and n.name in names],type_ignores=[]),str(path),"exec"),globals())
defs(D/"pve_pxt06_architecture_review.py",{"meshes","bounds","light","setup","render"})
defs(D/"pve_pxt06_landscape_l01.py",{"frame_scene"})
def mat(name):
    m=bpy.data.materials.new(name);m.use_nodes=True;t=m.node_tree;b=t.nodes.get("Principled BSDF");p=t.nodes.new("ShaderNodeNewGeometry").outputs["Position"];return m,t,b,p
def attr(t,name):
    n=t.nodes.new("ShaderNodeAttribute");n.attribute_name=name;return n.outputs["Fac"]
def remap(t,a,lo,hi):
    n=t.nodes.new("ShaderNodeMapRange");n.clamp=True;n.interpolation_type="SMOOTHSTEP";t.links.new(a,n.inputs["Value"]);n.inputs["From Min"].default_value=lo;n.inputs["From Max"].default_value=hi;return n.outputs["Result"]
def mult(t,a,b):
    n=t.nodes.new("ShaderNodeMixRGB");n.blend_type="MULTIPLY";n.inputs[0].default_value=1.
    for s,v in ((n.inputs[1],a),(n.inputs[2],b)):
        if isinstance(v,tuple):s.default_value=v
        else:t.links.new(v,s)
    return n.outputs[0]
def mesh(name,vs,fs,mats,idx=None):
    me=bpy.data.meshes.new(name);me.from_pydata(vs,[],fs);me.update()
    for m in mats:me.materials.append(m)
    if idx:
        for p,i in zip(me.polygons,idx):p.material_index=i
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o);return o
def active(id):
    s=bpy.data.scenes[id];bpy.context.window.scene=s;return s
def obs(s):
    return [o for o in s.objects if o.type=="MESH" and not o.name.startswith("REVIEW_GROUND")]
def center(o):
    return sum((o.matrix_world@Vector(v) for v in o.bound_box),Vector())/8
def replace(o,old,new):
    for i,m in enumerate(o.data.materials):
        if m and m.name.startswith(old):
            o.data.materials[i]=new
def stone(name,palette,rough=.82):
    m,t,b,p=mat(name);n,_=noise(t,p,1.1,3);fine,_=noise(t,p,12,3)
    t.links.new(ramp(t,n,[(.12,palette[0]),(.52,palette[1]),(.87,palette[2])]),b.inputs["Base Color"])
    b.inputs["Roughness"].default_value=rough;bump(t,b,fine,.23,.035);return m
def new_bank():
    m,t,b,p=mat("Closure bank | visible meadow and damp earth")
    macro,_=noise(t,p,.78,4);micro,_=noise(t,p,15,2)
    grass=ramp(t,macro,[(.12,(.055,.095,.022,1)),(.47,(.16,.25,.065,1)),(.84,(.35,.42,.17,1))])
    soil=ramp(t,macro,[(.14,(.12,.075,.035,1)),(.53,(.29,.21,.12,1)),(.86,(.47,.37,.23,1))])
    c=mix(t,grass,soil,attr(t,"Bank"));c=mix(t,c,(.095,.12,.065,1),mathnode(t,"MULTIPLY",attr(t,"Wet"),.43))
    # Steep exposed faces are geology instead of stretched green soil.
    geo=t.nodes.new("ShaderNodeNewGeometry");sep=t.nodes.new("ShaderNodeSeparateXYZ");t.links.new(geo.outputs["Normal"],sep.inputs[0])
    steep=mathnode(t,"SUBTRACT",1.,remap(t,sep.outputs["Z"],.37,.84))
    strata=t.nodes.new("ShaderNodeVectorMath");strata.operation="MULTIPLY";t.links.new(p,strata.inputs[0]);strata.inputs[1].default_value=(.7,.7,4.8)
    n,_=noise(t,strata.outputs[0],2.2,3)
    rock=ramp(t,n,[(.12,(.075,.075,.065,1)),(.53,(.22,.20,.15,1)),(.86,(.40,.36,.27,1))])
    t.links.new(mix(t,c,rock,steep),b.inputs["Base Color"]);b.inputs["Roughness"].default_value=.84
    bump(t,b,micro,.25,.04);return m
def new_water(fall=False):
    m,t,b,p=mat("Closure falling ribbons" if fall else "Closure painted depth and reflections")
    dep=attr(t,"Depth");foam=attr(t,"Foam")
    stretch=t.nodes.new("ShaderNodeVectorMath");stretch.operation="MULTIPLY";t.links.new(p,stretch.inputs[0]);stretch.inputs[1].default_value=(7.,1.,.4) if fall else (.7,4.0,.4)
    waves,_=noise(t,stretch.outputs[0],2.1,2)
    small,_=noise(t,p,6,2)
    color=ramp(t,dep,[(0.,(.28,.54,.34,1)),(.30,(.085,.32,.29,1)),(1.,(.018,.11,.16,1))])
    if fall:color=ramp(t,waves,[(.12,(.095,.28,.31,1)),(.50,(.35,.61,.62,1)),(.86,(.79,.89,.87,1))])
    else:color=mix(t,color,(.45,.68,.58,1),mathnode(t,"MULTIPLY",remap(t,waves,.64,.82),.23))
    f=mathnode(t,"MULTIPLY",foam,remap(t,waves,.47,.77))
    t.links.new(mix(t,color,(.76,.88,.83,1),f),b.inputs["Base Color"])
    b.inputs["Roughness"].default_value=.27 if fall else .20;b.inputs["IOR"].default_value=1.333
    # Controlled reflection/transmission, no physically simulated fluid.
    b.inputs["Transmission Weight"].default_value=.12 if fall else .28
    b.inputs["Coat Weight"].default_value=.38;b.inputs["Coat Roughness"].default_value=.18
    bump(t,b,waves,.16,.018);return m
def water_fix():
    bank=new_bank();water=new_water();fall=new_water(True)
    for id in ["W%02d"%i for i in range(1,9)]:
        s=active(id)
        for o in obs(s):
            replace(o,"L01 bank / wet silt",bank)
            replace(o,"L01 transparent depth-water",water)
            replace(o,"L01 falling sheet",fall)
            if id in ("W04","W05") and o.name.startswith("Continuous stepped stream bed"):
                # Soften the artificial cross-section only OUTSIDE the retained channel.
                lips=[1.55] if id=="W04" else [2.9,-.65]
                for v in o.data.vertices:
                    x,y,z=v.co;cx=.38*math.sin(y*.48);side=max(0.,min(1.,(abs(x-cx)-1.48)/2.2))
                    for lip in lips:
                        delta=y-lip
                        if abs(delta)<2.0 and side>0:
                            hh=3.30 if id=="W04" else (2.45 if lip>0 else 2.2)
                            t=max(0.,min(1.,(delta+1.5)/3.0));t=t*t*(3-2*t)
                            v.co.z+=side*hh*(t-(1 if delta>=0 else 0))
                            v.co.z+=side*.22*math.sin(x*2.0+y*3.0)*(1-abs(delta)/2.)
                o.data.update()
            if id in ("W04","W05") and o.name.startswith("Connected falling sheet"):
                # Irregular curtain edges and broad directional ribbons.
                xs=[v.co.x for v in o.data.vertices];cx=(min(xs)+max(xs))/2;span=max(xs)-min(xs)
                for v in o.data.vertices:
                    x,y,z=v.co;edge=min(1.,abs(x-cx)/max(.01,span*.5))
                    v.co.x=cx+(x-cx)*(1-.06*edge*(.5+.5*math.sin(z*4.2+y*1.8)))
                    v.co.y+=.045*math.sin(x*13+z*2)*math.sin(edge*math.pi)
                o.data.update()
        s.cycles.samples=48;s.cycles.adaptive_threshold=.035
    return ["W%02d"%i for i in range(1,9)]
def mountain_fix():
    ids=["M05","M07","M08"]
    for id in ids:
        s=active(id)
        if id=="M08":
            top=next(o for o in obs(s) if o.name.startswith("Open green crown"))
            turf=stone("Crown | meadow earth without stretched UV",[(.075,.12,.035,1),(.21,.31,.09,1),(.39,.45,.19,1)])
            top.data.materials.clear();top.data.materials.append(turf)
            # Cover the previously visible cap with a wider irregular crown, not a map.
            for v in top.data.vertices:
                v.co.x*=1.20;v.co.y*=1.20;v.co.z+=.13
            top.data.update()
            body=next(o for o in obs(s) if o.name.startswith("Floating island inverted rock body"))
            for poly in body.data.polygons:
                if len(poly.vertices)>20 and poly.center.z>8:
                    body.data.materials.append(turf);poly.material_index=len(body.data.materials)-1
        else:
            # Preserve scanned data; adjust only the candidate shoulder/span transforms.
            for o in obs(s):
                if o.name.startswith(("rock_face_01 |","rock_face_02 |","coastal_cliff_01 |")):
                    c=center(o)
                    if id=="M05" and abs(c.x)<1.8 and c.z>2.3:
                        o.location.z+=.28;o.location.y+=.22
                    if id=="M07" and c.z>3.65:
                        o.location.z-=.20;o.location.y+=.08
                if id=="M05" and o.name.startswith("Short dark portal backing"):
                    o.location.y-=.18
        s.cycles.samples=40
    return ids
# Floor masks are original editable material inlays. No individual rune meshes.
N=1536;SIZE=16.
def motif(id):
    im=Image.new("L",(N,N),0);d=ImageDraw.Draw(im)
    def xy(p):return (round((p[0]/SIZE+.5)*N),round((.5-p[1]/SIZE)*N))
    def line(pts,width=.075,value=255):d.line([xy(p) for p in pts],fill=value,width=max(1,round(width*N/SIZE)),joint="curve")
    def poly(pts,value=255):d.polygon([xy(p) for p in pts],fill=value)
    def ring(r,width=.085,c=(0,0),value=255):
        box=[xy((c[0]-r,c[1]+r)),xy((c[0]+r,c[1]-r))];d.ellipse(box,outline=value,width=round(width*N/SIZE))
    def polar(r,a):return (r*math.cos(a),r*math.sin(a))
    def square(r,width=.09):line([(-r,-r),(r,-r),(r,r),(-r,r),(-r,-r)],width)
    if group=="FL_SIMPLE":
        # One restrained emblem; no dense UI-like glyphs, no raised inlay.
        square(7.10,.075)
        if id=="FL01":
            line([polar(2.1,math.pi/8+i*math.pi/4) for i in range(9)],.10,200)
            ring(.78,.10,value=175)
        elif id=="FL02":
            ring(3.45,.105,value=210)
            ring(1.40,.095,value=210)
            # Single taiji medallion with clear dots and eight readable trigrams.
            rr=1.36
            d.pieslice([xy((-rr,rr)),xy((rr,-rr))],90,270,fill=200)
            for y,v in ((rr/2,200),(-rr/2,0)):
                r0=rr/2
                d.ellipse([xy((-r0,y+r0)),xy((r0,y-r0))],fill=v)
            for y,v in ((rr/2,0),(-rr/2,200)):
                d.ellipse([xy((-.17,y+.17)),xy((.17,y-.17))],fill=v)
            for i,tr in enumerate(((1,1,1),(1,1,0),(1,0,1),(1,0,0),(0,0,0),(0,0,1),(0,1,0),(0,1,1))):
                a=math.pi/2+i*math.pi/4;u=(math.cos(a),math.sin(a));v=(-u[1],u[0])
                for k,b in enumerate(tr):
                    r=2.30+k*.25
                    def at(t):return (u[0]*r+v[0]*t,u[1]*r+v[1]*t)
                    if b:line([at(-.44),at(.44)],.125,210)
                    else:
                        line([at(-.44),at(-.10)],.125,210);line([at(.10),at(.44)],.125,210)
        else:
            # Eastern-style circular formation, not the earlier pentagram.
            ring(4.1,.12,value=195);ring(3.65,.075,value=170)
            for i in range(8):
                a=i*math.pi/4
                line([polar(3.65,a),polar(4.1,a)],.13,195)
            line([polar(1.25,math.pi/8+i*math.pi/4) for i in range(9)],.11,185)
    else:
        square(7.15,.12);square(6.82,.06)
    if group=="FL_SIMPLE":
        pass
    elif id=="FL01":
        # Restrained sect court: central octagonal medallion, axial paths and key fret borders.
        for r in (3.05,2.78):line([polar(r,math.pi/8+i*math.pi/4) for i in range(9)],.10)
        for a in range(4):
            theta=a*math.pi/2
            for sign in (-1,1):
                pts=[(x*math.cos(theta)-y*math.sin(theta),x*math.sin(theta)+y*math.cos(theta)) for x,y in [(3.4,sign*.65),(5.7,sign*.65),(5.7,sign*.27),(6.7,sign*.27)]]
                line(pts,.09)
        for i in range(8):
            a=i*math.pi/4;line([polar(1.1,a),polar(2.45,a)],.09)
        ring(1.1,.09)
    elif id=="FL02":
        for r in (5.0,4.72,3.45,3.18,1.9):ring(r,.085)
        # Yin-yang contrast: filled half disk and two offset lobes in same inlay mask.
        pts=[polar(1.83,math.pi/2+i*math.pi/80) for i in range(81)]
        pts += [( .915*math.sin(i*math.pi/40),-.915-.915*math.cos(i*math.pi/40)) for i in range(41)]
        pts += [(-.915*math.sin(i*math.pi/40),.915-.915*math.cos(i*math.pi/40)) for i in range(41)]
        poly(pts,210)
        for y,v in ((.915,0),(-.915,255)):
            rr=.22;d.ellipse([xy((-rr,y+rr)),xy((rr,y-rr))],fill=v)
        # Eight unique trigrams, broad readable solid/broken lines.
        trigrams=[(1,1,1),(1,1,0),(1,0,1),(1,0,0),(0,0,0),(0,0,1),(0,1,0),(0,1,1)]
        for i,tr in enumerate(trigrams):
            a=math.pi/2+i*math.pi/4;u=(math.cos(a),math.sin(a));v=(-u[1],u[0])
            for k,b in enumerate(tr):
                r=3.68+k*.34
                def at(t):return (u[0]*r+v[0]*t,u[1]*r+v[1]*t)
                if b:line([at(-.59),at(.59)],.15)
                else:
                    line([at(-.59),at(-.13)],.15);line([at(.13),at(.59)],.15)
    elif id in ("FL03","FL05"):
        for r in (5.6,5.27,4.40,3.22,1.2):ring(r,.08)
        for i in range(8):
            a=i*math.pi/4;line([polar(3.22,a),polar(5.22,a)],.10)
            c=polar(4.83,a);ring(.22,.07,c)
        for shift in (0,math.pi/4):
            line([polar(3.13,shift+i*math.pi/2) for i in range(5)],.12)
        for i in range(5):
            a=math.pi/2+i*math.tau/5;line([polar(2.1,a),polar(2.1,a+2*math.tau/5)],.10)
        if id=="FL05":
            rng=random.Random(55)
            for _ in range(29):
                x,y=rng.uniform(-6,6),rng.uniform(-6,6);rx,ry=rng.uniform(.16,.73),rng.uniform(.15,.58)
                d.ellipse([xy((x-rx,y+ry)),xy((x+rx,y-ry))],fill=0)
    else:
        # Lotus, two petal rings, no text or glowing UI symbols.
        for r in (5.25,4.94,1.0):ring(r,.09)
        for n,r0,r1,shift in ((8,.85,4.55,0),(8,.7,2.75,math.pi/8)):
            for i in range(n):
                a=i*math.tau/n+shift;points=[]
                for k in range(65):
                    t=k/64;rr=r0+(r1-r0)*math.sin(math.pi*t)
                    aa=a+.31*math.sin(math.tau*t)
                    points.append(polar(rr,aa))
                line(points,.11)
    path=out/(id+"_inlay.png");im.save(path)
    img=bpy.data.images.load(str(path),check_existing=False);img.colorspace_settings.name="Non-Color";img.pack()
    return img,path
def floor_mat(id,img,base,accent,variant):
    m,t,b,p=mat(id+" stone and inlaid motif "+str(variant));n,_=noise(t,p,1.7,3);fine,_=noise(t,p,13,2)
    c=mult(t,base,ramp(t,n,[(.12,(.50,.54,.50,1)),(.52,(.83,.85,.80,1)),(.86,(1,1,.95,1))]))
    # Shared world-space UV across all flagstones, motif continues over joints.
    scale=t.nodes.new("ShaderNodeVectorMath");scale.operation="SCALE";t.links.new(p,scale.inputs[0]);scale.inputs["Scale"].default_value=1/SIZE
    add=t.nodes.new("ShaderNodeVectorMath");add.operation="ADD";t.links.new(scale.outputs[0],add.inputs[0]);add.inputs[1].default_value=(.5,.5,0)
    tex=t.nodes.new("ShaderNodeTexImage");tex.image=img;tex.extension="CLIP";t.links.new(add.outputs[0],tex.inputs["Vector"])
    t.links.new(mix(t,c,accent,tex.outputs["Color"]),b.inputs["Base Color"])
    b.inputs["Roughness"].default_value=.73 if id!="FL05" else .88
    bump(t,b,fine,.24,.022);return m
def flat_floor_scene(id):
    img,path=motif(id)
    palettes={"FL01":((.29,.31,.29,1),(.44,.40,.29,1)),"FL02":((.21,.29,.26,1),(.51,.47,.33,1)),"FL03":((.23,.29,.31,1),(.43,.49,.46,1))}
    base,accent=palettes[id]
    m,t,b,p=mat(id+" continuous gameplay stone")
    broad,_=noise(t,p,.85,3);fine,_=noise(t,p,12,2)
    c=mult(t,base,ramp(t,broad,[(.15,(.73,.76,.72,1)),(.52,(.91,.92,.88,1)),(.86,(1,1,.97,1))]))
    # Regular large slabs suggested by shallow shader lines only.
    split=t.nodes.new("ShaderNodeSeparateXYZ");t.links.new(p,split.inputs[0])
    ds=[]
    for axis in ("X","Y"):
        q=mathnode(t,"FRACT",mathnode(t,"MULTIPLY",split.outputs[axis],.75))
        ds.append(mathnode(t,"MINIMUM",q,mathnode(t,"SUBTRACT",1,q)))
    distance=mathnode(t,"MINIMUM",ds[0],ds[1])
    joint=mathnode(t,"SUBTRACT",1,remap(t,distance,.004,.017))
    c=mix(t,c,tuple(x*.68 for x in base[:3])+(1,),mathnode(t,"MULTIPLY",joint,.48))
    scale=t.nodes.new("ShaderNodeVectorMath");scale.operation="SCALE";t.links.new(p,scale.inputs[0]);scale.inputs["Scale"].default_value=1/SIZE
    add=t.nodes.new("ShaderNodeVectorMath");add.operation="ADD";t.links.new(scale.outputs[0],add.inputs[0]);add.inputs[1].default_value=(.5,.5,0)
    tex=t.nodes.new("ShaderNodeTexImage");tex.image=img;tex.extension="CLIP";t.links.new(add.outputs[0],tex.inputs["Vector"])
    t.links.new(mix(t,c,accent,tex.outputs["Color"]),b.inputs["Base Color"])
    b.inputs["Roughness"].default_value=.81
    bump(t,b,fine,.10,.006)
    o=mesh(id+" single flat floor",[(-8,-8,0),(8,-8,0),(8,8,0),(-8,8,0)],[(0,1,2,3)],[m])
    s,cam,lo,hi=frame_scene(id,[o]);s.cycles.samples=24
    return path

def artistic_floor_scene(id):
    # One continuous quad. Material carries staggered stone courses and engraved ornament.
    from PIL import ImageFilter
    N=1536;size=16.
    im=Image.new("L",(N,N),0);draw=ImageDraw.Draw(im)
    def xy(x,y):return (round((x/size+.5)*(N-1)),round((.5-y/size)*(N-1)))
    def stroke(points,width=.085,value=180):
        draw.line([xy(*p) for p in points],fill=value,width=max(1,round(width*N/size)),joint="curve")
    def ellipse(x,y,rx,ry,width=.09,value=190,fill=None):
        draw.ellipse([xy(x-rx,y+ry),xy(x+rx,y-ry)],outline=value,width=max(1,round(width*N/size)),fill=fill)
    def ring(r,width=.09,value=180):ellipse(0,0,r,r,width,value)
    def polar(r,a):return (r*math.cos(a),r*math.sin(a))
    def rotate(p,a):x,y=p;return (x*math.cos(a)-y*math.sin(a),x*math.sin(a)+y*math.cos(a))
    def cloud(x,y,angle,scale=1.):
        # restrained ruyi/cloud-scroll corner ornament, drawn as a smooth continuous sweep
        pts=[]
        for i in range(81):
            q=i/80;theta=math.pi*(.1+2.25*q);rad=.65*(1-q)+.075
            pts.append((rad*math.cos(theta),rad*math.sin(theta)))
        pts=[(-1.2,-.13),(-.78,-.13),(-.62,.02)]+pts
        stroke([(x+u,y+v) for u,v in (rotate((px*scale,py*scale),angle) for px,py in pts)],.09,150)
    # Border is deliberately one wide dark stone course, not a bright UI frame.
    if id=="FL01":
        # Old stone court, small seal and four restrained cloud corners; wide plain center.
        for k in range(4):
            a=k*math.pi/2
            x,y=rotate((5.85,5.85),a);cloud(x,y,a+math.pi/4,.92)
        stroke([polar(1.7,math.pi/8+i*math.pi/4) for i in range(9)],.085,160)
        ring(.72,.095,155)
    elif id=="FL02":
        # A material medallion: dark/light stone rather than gold paint or a glowing rune.
        ring(3.3,.12,205);ring(3.05,.06,145)
        rr=1.32
        draw.pieslice([xy(-rr,rr),xy(rr,-rr)],90,270,fill=215)
        ellipse(0,rr/2,rr/2,rr/2,.01,215,215)
        ellipse(0,-rr/2,rr/2,rr/2,.01,0,0)
        ellipse(0,rr/2,.15,.15,.01,0,0);ellipse(0,-rr/2,.15,.15,.01,215,215)
        ring(rr,.065,185)
        for i,tr in enumerate(((1,1,1),(1,1,0),(1,0,1),(1,0,0),(0,0,0),(0,0,1),(0,1,0),(0,1,1))):
            a=math.pi/2+i*math.pi/4
            for j,bit in enumerate(tr):
                def at(t):return rotate((t,2.05+j*.28),a)
                if bit:stroke([at(-.45),at(.45)],.12,180)
                else:stroke([at(-.45),at(-.10)],.12,180);stroke([at(.10),at(.45)],.12,180)
    else:
        # Eight broad stylised lotus petals, no star/radial network. Carved low contrast.
        ring(3.5,.09,165)
        for i in range(8):
            a=i*math.pi/4
            pts=[]
            for j in range(65):
                q=j/64
                rad=.56+2.48*math.sin(math.pi*q)
                ang=a+.24*math.sin(math.tau*q)
                pts.append(polar(rad,ang))
            stroke(pts,.11,200)
        ring(.54,.10,170)
        for k in range(4):
            a=k*math.pi/2;x,y=rotate((5.7,5.7),a);cloud(x,y,a+math.pi/4,.72)
    path=out/(id+"_inlay.png");im=im.filter(ImageFilter.GaussianBlur(.65));im.save(path)
    img=bpy.data.images.load(str(path),check_existing=False);img.colorspace_settings.name="Non-Color";img.pack()
    palettes={
        "FL01":((.24,.225,.19,1),(.40,.36,.28,1),(.43,.39,.31,1),(.145,.14,.12,1)),
        "FL02":((.13,.23,.19,1),(.30,.42,.34,1),(.52,.56,.42,1),(.085,.14,.12,1)),
        "FL03":((.17,.205,.23,1),(.34,.37,.36,1),(.40,.42,.36,1),(.105,.13,.15,1))}
    low,high,accent,edge=palettes[id]
    m,t,b,p=mat(id+" | hand-weathered natural stone")
    M=lambda op,x,y=None:mathnode(t,op,x,y)
    macro,_=noise(t,p,.37,4);fine,_=noise(t,p,7.8,3)
    color=ramp(t,macro,[(.14,low),(.85,high)])
    # Retained verified scan pigment, mapped at a material scale, not a tile photograph.
    real=node_image(t,art_images[("mossy_rock","diff")],p,.43)
    color=mix(t,color,mult(t,color,real),.30)
    # Rectangular large blocks staggered every other row, seams reduced to a thin dark trace.
    sep=t.nodes.new("ShaderNodeSeparateXYZ");t.links.new(p,sep.inputs[0])
    y=M("MULTIPLY",sep.outputs["Y"],.56)
    row=M("FLOOR",y);offset=M("MULTIPLY",M("MODULO",row,2),.5)
    x=M("ADD",M("MULTIPLY",sep.outputs["X"],.39),offset)
    fx=M("FRACT",x);fy=M("FRACT",y)
    # Negative-coordinate modulo can be negative, but stagger by +/- .5 is equivalent.
    dist=M("MINIMUM",M("MINIMUM",fx,M("SUBTRACT",1,fx)),M("MINIMUM",fy,M("SUBTRACT",1,fy)))
    edge_noise=M("MULTIPLY",M("SUBTRACT",fine,.5),.012)
    joint=M("SUBTRACT",1,remap(t,M("ADD",dist,edge_noise),.002,.012))
    cell=t.nodes.new("ShaderNodeCombineXYZ");t.links.new(M("FLOOR",x),cell.inputs[0]);t.links.new(row,cell.inputs[1])
    rand=t.nodes.new("ShaderNodeTexWhiteNoise");t.links.new(cell.outputs[0],rand.inputs["Vector"])
    color=mult(t,color,ramp(t,rand.outputs["Value"],[(0.,(.82,.83,.80,1)),(1.,(1.,1.,.97,1))]))
    color=mix(t,color,edge,M("MULTIPLY",joint,.55))
    # Continuous, low-contrast border course, softly weathered, no raised rim.
    extent=M("MAXIMUM",M("ABSOLUTE",sep.outputs["X"]),M("ABSOLUTE",sep.outputs["Y"]))
    border=remap(t,extent,6.75,7.15)
    color=mix(t,color,edge,M("MULTIPLY",border,.48))
    scale=t.nodes.new("ShaderNodeVectorMath");scale.operation="SCALE";t.links.new(p,scale.inputs[0]);scale.inputs["Scale"].default_value=1/size
    add=t.nodes.new("ShaderNodeVectorMath");add.operation="ADD";t.links.new(scale.outputs[0],add.inputs[0]);add.inputs[1].default_value=(.5,.5,0)
    tex=t.nodes.new("ShaderNodeTexImage");tex.image=img;tex.extension="CLIP";t.links.new(add.outputs[0],tex.inputs["Vector"])
    worn=M("MULTIPLY",tex.outputs["Color"],remap(t,macro,.23,.63))
    color=mix(t,color,accent,M("MULTIPLY",worn,.78 if id=="FL02" else .60))
    t.links.new(color,b.inputs["Base Color"])
    t.links.new(mix(t,(.79,.79,.79,1),(.53,.53,.53,1),macro),b.inputs["Roughness"])
    # Engraving is negative micro relief in a shader, not geometry.
    relief=M("SUBTRACT",M("MULTIPLY",fine,.22),M("ADD",M("MULTIPLY",joint,.32),M("MULTIPLY",worn,.26)))
    bump(t,b,relief,.28,.021)
    o=mesh(id+" continuous stone court",[(-8,-8,0),(8,-8,0),(8,8,0),(-8,8,0)],[(0,1,2,3)],[m])
    scene,cam,lo,hi=frame_scene(id,[o]);scene.cycles.samples=36
    return path

def floor_scene(id):
    if group=="FL_ART":return artistic_floor_scene(id)
    if group=="FL_SIMPLE":return flat_floor_scene(id)
    img,path=motif(id)
    palettes={"FL01":((.25,.28,.26,1),(.52,.43,.25,1)),"FL02":((.19,.27,.25,1),(.67,.57,.32,1)),"FL03":((.15,.22,.26,1),(.49,.65,.58,1)),"FL04":((.29,.40,.35,1),(.72,.64,.43,1)),"FL05":((.25,.23,.20,1),(.42,.35,.24,1))}
    base,accent=palettes[id];mats=[]
    for i in range(5):
        f=.84+i*.085;col=tuple(min(1,x*f) for x in base[:3])+(1,)
        mats.append(floor_mat(id,img,col,accent,i))
    edge=stone(id+" edge and grout",[(.07,.08,.07,1),(.15,.17,.15,1),(.28,.29,.26,1)])
    border=floor_mat(id,img,tuple(x*1.3 for x in base[:3])+(1,),accent,5)
    mats.extend([edge,border])
    rng=random.Random(130+int(id[-2:]));vs=[];fs=[];mi=[]
    def slab(x,y,w,d,z,idx):
        chip=.055+rng.random()*.035;bevel=.027;start=len(vs)
        for inset,level in ((0,z-.17),(0,z-bevel),(bevel,z)):
            a=w/2-inset;b=d/2-inset;c=min(chip,a*.45,b*.45)
            vs.extend([(x+u,y+v,level) for u,v in [(-a+c,-b),(a-c,-b),(a,-b+c),(a,b-c),(a-c,b),(-a+c,b),(-a,b-c),(-a,-b+c)]])
        for j in range(2):
            for i in range(8):
                a=start+j*8+i;b=start+j*8+(i+1)%8;fs.append((a,b,b+8,a+8));mi.append(5 if j==0 else idx)
        fs.append(tuple(start+16+i for i in range(8)));mi.append(idx)
    # 14x14 regular field, independent border courses, visible broad geometry not micro stones.
    for j in range(14):
        for i in range(14):
            x=-6.5+i;y=-6.5+j
            if id=="FL05" and ((i+j*3)%53==0):continue
            slab(x,y,.969,.969,.19+rng.uniform(-.008,.008),rng.randrange(5))
    for i in range(14):
        x=-6.5+i
        for side in (-1,1):
            slab(x,side*7.48,.976,.93,.20,6);slab(side*7.48,x,.93,.976,.20,6)
    for x in (-7.48,7.48):
        for y in (-7.48,7.48):slab(x,y,.93,.93,.20,6)
    o=mesh(id+" batched chamfered flagstones",vs,fs,mats,mi)
    # Mortar/plinth under open joints.
    box=[(-8,-8,-.11),(8,-8,-.11),(8,8,-.11),(-8,8,-.11),(-8,-8,.025),(8,-8,.025),(8,8,.025),(-8,8,.025)]
    b=mesh(id+" shared plinth",box,[(0,3,2,1),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,6,7)],[edge])
    s,cam,lo,hi=frame_scene(id,[o,b]);s.cycles.samples=36
    return path
rows=[];source=None;extra={}
if group in ("M","W"):
    source=root/("L01_"+group+"_shared.blend");before=sha(source);bpy.ops.wm.open_mainfile(filepath=str(source))
    ids=mountain_fix() if group=="M" else water_fix()
    extra={"source_blend_sha256":before,"source_unchanged":True}
    assert sha(source)==before
elif group in ("FL","FL_SIMPLE","FL_ART"):
    # Independent candidate; source packed texture bank is opened read-only.
    if group=="FL_ART":
        src=root/"pxt06-source/terrain.blend"
        assert sha(src)=="448440e82c11186b58c2febc75d0834be3d081feecc0256ab34e42847153a429"
        prov=json.loads((root/"pxt06-assets/provenance.json").read_text())
        assert prov["license"]=="CC0"
        bpy.ops.wm.open_mainfile(filepath=str(src))
        art_images=source_pbr(root/"pxt06-assets",prov)
        for o in list(bpy.data.objects):bpy.data.objects.remove(o,do_unlink=True)
        extra["retained_pbr_sha256"]=sha(src)
    else:
        bpy.ops.wm.read_factory_settings(use_empty=True)
    scratch=bpy.context.scene;ids=["FL%02d"%i for i in range(1,4 if group in ("FL_SIMPLE","FL_ART") else 6)]
    for id in ids:
        s=bpy.data.scenes.new(id);bpy.context.window.scene=s
        path=floor_scene(id)
        extra[id]={"inlay_sha256":sha(path),"source":"original pattern; JX3D masonry principle only"}
    bpy.context.window.scene=bpy.data.scenes[ids[0]]
    bpy.data.scenes.remove(scratch)
else:raise ValueError(group)
active(ids[0]);bpy.ops.file.pack_all();blend=out/(group+"_closure_shared.blend")
bpy.ops.wm.save_as_mainfile(filepath=str(blend))
(out/"library_receipt.json").write_text(json.dumps({"group":group,"blend_sha256":sha(blend),"scenes_changed":ids,"source":extra,"canonical_activation":False},indent=2))
for id in ids:
    s=active(id);objects=obs(s)
    for o in objects:o.data.calc_loop_triangles()
    pic=out/(id+".png");render(s,pic)
    rows.append({"id":id,"image_sha256":sha(pic),"triangles":sum(len(o.data.loop_triangles) for o in objects),"status":"CANDIDATE_REVIEW","static_only":True,"canonical_activation":False})
    (out/"review_receipt.json").write_text(json.dumps(rows,indent=2))
if source:assert sha(source)==before
