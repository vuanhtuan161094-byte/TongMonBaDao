"""WPF02 original, editable isolated sword lookdev. No runtime asset binding.
WPF02_R2 — selective beauty refinement, R1 evidence preserved. Six independently authored outlines/guards; F19 loft/sweep craft principles, not its rejected hero meshes.
Blender 4.5.3. Screenshot is visual reference only. No Frostveil binary claimed.
"""
import bpy, math, sys, json, pathlib, hashlib
from mathutils import Vector, Quaternion
from math import sin,cos,pi
out=pathlib.Path(sys.argv[sys.argv.index("--")+1]).resolve();out.mkdir(parents=True,exist_ok=True)
# z, half-width, depth, center-offset; deliberate stepped shoulders / taper, six unique profiles.
S=[
dict(id="K1",name="Han Tinh Bang Kiem",theme="ice",accent=(.035,.46,.83),gem=(.12,.62,.96),metal=(.52,.70,.79),trim=(.79,.86,.90),grip=(.035,.10,.16),guard="ice",section=[(1.03,.115,.065,0),(1.18,.195,.08,0),(1.34,.16,.073,0),(1.76,.145,.064,0),(2.48,.127,.057,0),(3.15,.115,.046,0),(3.66,.093,.033,0),(3.94,.004,.004,0)]),
dict(id="K2",name="Xich Diem Thien Phong",theme="fire",accent=(.85,.13,.025),gem=(.95,.23,.035),metal=(.31,.15,.075),trim=(.83,.48,.13),grip=(.16,.035,.02),guard="fire",section=[(1.02,.125,.066,0),(1.18,.21,.09,0),(1.48,.18,.074,.018),(1.98,.15,.058,.045),(2.54,.175,.067,.075),(3.08,.145,.053,.09),(3.57,.12,.038,.06),(3.94,.004,.004,.15)]),
dict(id="K3",name="Thanh Moc Linh Kiem",theme="wood",accent=(.035,.42,.17),gem=(.10,.63,.26),metal=(.28,.36,.24),trim=(.72,.52,.21),grip=(.035,.14,.085),guard="wood",section=[(1.04,.10,.059,0),(1.25,.14,.066,0),(1.58,.124,.052,0),(2.20,.105,.047,0),(2.82,.092,.041,0),(3.43,.087,.034,0),(4.05,.003,.003,0)]),
dict(id="K4",name="Tu Loi Huyen Kiem",theme="thunder",accent=(.26,.065,.69),gem=(.52,.18,.92),metal=(.18,.17,.27),trim=(.64,.67,.76),grip=(.08,.045,.14),guard="thunder",section=[(1.02,.11,.06,0),(1.22,.225,.087,0),(1.36,.13,.061,0),(1.77,.145,.060,0),(1.91,.18,.068,0),(2.04,.12,.048,0),(2.75,.129,.052,0),(2.89,.152,.059,0),(3.02,.102,.042,0),(3.63,.079,.028,0),(3.97,.003,.003,0)]),
dict(id="K5",name="Huyen Uyen Ma Kiem",theme="abyss",accent=(.38,.018,.06),gem=(.68,.035,.10),metal=(.065,.07,.095),trim=(.56,.36,.12),grip=(.065,.024,.035),guard="abyss",section=[(1.04,.15,.073,0),(1.25,.26,.103,0),(1.42,.20,.088,0),(1.88,.218,.084,0),(2.53,.183,.072,0),(3.20,.168,.066,0),(3.73,.12,.045,0),(4.04,.004,.004,0)]),
dict(id="K6",name="Thai Hu Tien Kiem",theme="celestial",accent=(.26,.63,.68),gem=(.47,.82,.93),metal=(.76,.79,.81),trim=(.80,.58,.25),grip=(.22,.31,.36),guard="celestial",section=[(1.02,.10,.052,0),(1.19,.145,.062,0),(1.43,.112,.046,0),(2.08,.104,.043,0),(2.94,.087,.037,0),(3.63,.072,.028,0),(4.17,.003,.003,0)])]
def mat(name,col,metal,rough,em=0):
 m=bpy.data.materials.new(name);m.diffuse_color=(*col,1);m.use_nodes=True;p=m.node_tree.nodes.get("Principled BSDF")
 p.inputs["Base Color"].default_value=(*col,1);p.inputs["Metallic"].default_value=metal;p.inputs["Roughness"].default_value=rough
 if em:p.inputs["Emission Color"].default_value=(*col,1);p.inputs["Emission Strength"].default_value=em
 return m
def mesh(name,v,f,materials,idx=None,smooth=False):
 me=bpy.data.meshes.new(name);me.from_pydata(v,[],f);me.update();o=bpy.data.objects.new(name,me);weapon.objects.link(o)
 for m in materials:me.materials.append(m)
 for i,p in enumerate(me.polygons):
  if idx is not None:p.material_index=idx[i]
  p.use_smooth=smooth
 # all closed authored surfaces, recalculated outward using Blender's mesh op
 bpy.context.view_layer.objects.active=o;o.select_set(True)
 bpy.ops.object.mode_set(mode="EDIT");bpy.ops.mesh.select_all(action="SELECT");bpy.ops.mesh.normals_make_consistent(inside=False);bpy.ops.object.mode_set(mode="OBJECT");o.select_set(False)
 return o
def bevel(o,w=.006):
 m=o.modifiers.new("Fine metal edge radii","BEVEL");m.width=w;m.segments=2
 n=o.modifiers.new("Weighted highlight normals","WEIGHTED_NORMAL");n.keep_sharp=True;n.weight=40
def loft(name,ss,materials,pattern=None):
 # deep central fuller; separate shoulder bevels on both faces; true knife edge
 ring=[(-1,0),(-.88,-.42),(-.55,-.83),(-.20,-1),(0,-.87),(.20,-1),(.55,-.83),(.88,-.42),(1,0),(.88,.42),(.55,.83),(.20,1),(0,.87),(-.20,1),(-.55,.83),(-.88,.42)]
 n=len(ring);v=[(c+x*w,y*d,z) for z,w,d,c in ss for x,y in ring];f=[tuple(reversed(range(n)))];ind=[0]
 for j in range(len(ss)-1):
  for k in range(n):f.append((j*n+k,j*n+(k+1)%n,(j+1)*n+(k+1)%n,(j+1)*n+k));ind.append(pattern[k] if pattern else 0)
 f.append(tuple(range((len(ss)-1)*n,len(ss)*n)));ind.append(0)
 return mesh(name,v,f,materials,ind)
def sweep(name,pts,rads,m,n=8,flat=1,smooth=True):
 pts=[Vector(p) for p in pts];v=[];f=[]
 for i,p in enumerate(pts):
  t=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
  u=t.cross(Vector((0,1,0)))
  if u.length<.001:u=t.cross(Vector((1,0,0)))
  u.normalize();w=t.cross(u).normalized()
  rad=rads[i] if isinstance(rads,list) else rads
  for k in range(n):
   a=2*pi*k/n;v.append(tuple(p+u*(rad*cos(a))+w*(rad*flat*sin(a))))
 for j in range(len(pts)-1):
  for k in range(n):f.append((j*n+k,j*n+(k+1)%n,(j+1)*n+(k+1)%n,(j+1)*n+k))
 f.extend([tuple(reversed(range(n))),tuple(range((len(pts)-1)*n,len(pts)*n))])
 return mesh(name,v,f,[m],smooth=smooth)
def spline(controls,n=36):
 ps=[Vector(p) for p in controls];out=[]
 for i in range(n+1):
  q=i/n*(len(ps)-1);j=min(int(q),len(ps)-2);t=q-j;p0=ps[max(0,j-1)];p1=ps[j];p2=ps[j+1];p3=ps[min(len(ps)-1,j+2)]
  out.append(tuple(.5*((2*p1)+(-p0+p2)*t+(2*p0-5*p1+4*p2-p3)*t*t+(-p0+3*p1-3*p2+p3)*t*t*t)))
 return out
def petal(name,controls,w,d,m,inset=None):
 pts=spline(controls,32);rad=[max(.003,w*sin(pi*i/32)**.73) for i in range(33)]
 sweep(name,pts,rad,m,8,d/w,False)
 if inset:
  # thin raised gold spine, follows the carved curved volume
  p=[(x,y-d*(sin(pi*i/32)**.73)-.004,z) for i,(x,y,z) in enumerate(pts)]
  sweep(name+"_relief",p,[max(.001,.009*sin(pi*i/32)**.8) for i in range(33)],inset,6)
def lathe(name,sections,m,n=48):
 v=[(rx*cos(2*pi*i/n),ry*sin(2*pi*i/n),z) for z,rx,ry in sections for i in range(n)]
 f=[tuple(reversed(range(n)))]+[(j*n+k,j*n+(k+1)%n,(j+1)*n+(k+1)%n,(j+1)*n+k) for j in range(len(sections)-1) for k in range(n)]+[tuple(range((len(sections)-1)*n,len(sections)*n))]
 return mesh(name,v,f,[m],smooth=True)
def ring(name,c,rx,rz,r,m,phase=0,arc=2*pi):
 pts=[(c[0]+rx*cos(phase+arc*i/80),c[1],c[2]+rz*sin(phase+arc*i/80)) for i in range(81)]
 sweep(name,pts,r,m,10)
def jewel(name,c,w,h,d,m,kind=8):
 x,y,z=c;n=kind;v=[]
 # girdle with tall angular elongated cut, bevel girdle to table and pavilion
 for yoff,scale in [(-d,.54),(-d*.52,1),(d*.34,.92),(d,.40)]:
  v.extend([(x+w*scale*cos(2*pi*k/n),y+yoff,z+h*scale*sin(2*pi*k/n)) for k in range(n)])
 f=[tuple(reversed(range(n)))]+[(j*n+k,j*n+(k+1)%n,(j+1)*n+(k+1)%n,(j+1)*n+k) for j in range(3) for k in range(n)]+[tuple(range(3*n,4*n))]
 return mesh(name,v,f,[m])
def cloud_scroll(name,x,y,z,rx,rz,m,sgn=1):
 pts=[]
 for i in range(43):
  t=i/42;a=sgn*(.3+pi*2.1*t);r=1-.79*t;pts.append((x+rx*r*cos(a),y,z+rz*r*sin(a)))
 sweep(name,pts,[.005+.007*sin(pi*i/42) for i in range(43)],m,8)
def build(s):
 global weapon
 bpy.ops.wm.read_factory_settings(use_empty=True)
 sc=bpy.context.scene;weapon=bpy.data.collections.new("WEAPON_"+s["id"]);sc.collection.children.link(weapon)
 steel=mat("Forged steel",tuple(v*.58 for v in s["metal"]),.88,.26);edge=mat("Polished cutting bevel",(.47,.56,.64),.92,.20);gold=mat("Chased metal",tuple(v*.85 for v in s["trim"]),.86,.27);dark=mat("Patinated recess",tuple(x*.12 for x in s["metal"]),.70,.34)
 crystal=mat("Elemental enamel and gemstone",tuple(v*.67 for v in s["gem"]),.37,.23,.30);energy=mat("Restrained inner spiritual light",s["accent"],.12,.22,2.3);leather=mat("Woven silk grip",tuple(v*.65 for v in s["grip"]),.06,.72)
 # Add a distinct jewel-polished plane to each blade, contrast against a narrow metal edge.
 crystal.node_tree.nodes.get("Principled BSDF").inputs["Coat Weight"].default_value=.32
 # authored blade geometry and integrated face-material zoning
 section=s["section"];pattern=[1,0,2,3,3,2,0,1,1,0,2,3,3,2,0,1]
 if s["guard"]=="ice":pattern=[1,2,2,3,3,2,2,1,1,2,2,3,3,2,2,1]
 if s["guard"]=="abyss":pattern=[1,0,3,0,0,3,0,1,1,0,3,0,0,3,0,1]
 if s["guard"]=="celestial":pattern=[1,0,0,2,2,0,0,1,1,0,0,2,2,0,0,1]
 loft("Forged blade with integrated faceted cutting bevel",section,[steel,edge,crystal,dark],pattern)
 # thin central energy channel bounded by blade width, never hides steel edge
 for sign in (-1,1):
  pts=[(c,sign*d*.88,z) for z,w,d,c in section];sweep("Recessed luminous spine "+str(sign),pts,[max(.001,min(w*.22,.023)) for z,w,d,c in section],energy,6,.55,False)
  # long tapered decorative ribs, relief restricted to ricasso rather than clutter
  for k in (-1,1):
   q=[(c+k*w*.49,sign*d*.88,z) for z,w,d,c in section[:4]]
   sweep("Ricasso inlaid gold "+str(sign)+str(k),q,[.006,.010,.008,.001],gold,6)

 # Hand-authored blade relief motifs; use the blade's local section to keep metalwork seated.
 def at(z):
  for l,r in zip(section[:-1],section[1:]):
   if l[0]<=z<=r[0]:
    t=(z-l[0])/(r[0]-l[0]);return tuple(l[i]*(1-t)+r[i]*t for i in (1,2,3))
  return section[-1][1:]
 def facepoint(u,z,sgn=-1):
  w,d,c=at(z);return (c+w*u,sgn*(d*(1-.38*abs(u))+.007),z)
 for sign in (-1,1):
  for a in (-1,1):
   g=s["guard"]
   if g in ("ice","thunder"):
    motifs=[[(.16,1.28),(.63,1.47),(.38,1.72),(.58,1.91),(.12,2.18)]] if g=="thunder" else [[(.12,1.27),(.66,1.48),(.40,1.88),(.14,2.23)]]
    for j,motif in enumerate(motifs):
     sweep("Cut crystal tracery %s %s %s"%(sign,a,j),[facepoint(a*u,z,sign) for u,z in motif],[.005,.009,.007,.002] if len(motif)==4 else [.005,.009,.007,.006,.002],gold,6,1,False)
   elif g=="fire":
    pts=[facepoint(a*(.12+.49*sin(pi*i/42)**.85),1.30+.96*i/42,sign) for i in range(43)]
    sweep("Chased flame along ricasso %s %s"%(sign,a),pts,[.002+.009*sin(pi*i/42) for i in range(43)],gold,8)
    pts=[facepoint(a*(.10+.33*sin(pi*i/28)),1.45+.49*i/28,sign) for i in range(29)]
    sweep("Secondary fire vein %s %s"%(sign,a),pts,[.002+.006*sin(pi*i/28) for i in range(29)],energy,6)
   elif g=="wood":
    pts=[facepoint(a*(.25+.24*sin(3*pi*i/52)),1.24+1.04*i/52,sign) for i in range(53)]
    sweep("Gold vine relief %s %s"%(sign,a),pts,.006,gold,8)
    for j in range(3):
     z=1.40+j*.25;pp0=[facepoint(a*u,z+dz,sign) for u,dz in [(.16,0),(.62,.075),(.43,.15),(.16,0)]]
     sweep("Jade leaf inlay %s %s %s"%(sign,a,j),pp0,.005,gold,6)
   elif g=="abyss":
    for j in range(4):
     z=1.42+j*.22
     pts=[facepoint(a*u,z+dz,sign) for u,dz in [(.12,0),(.66,.115),(.44,.18),(.18,.24)]]
     sweep("Obsidian blade claw relief %s %s %s"%(sign,a,j),pts,[.008,.012,.008,.001],gold,8,1,False)
   else:
    for j in range(3):
     z=1.36+j*.23
     pts=[facepoint(a*(.12+.45*(1-i/36)*cos(2*pi*i/36)),z+.095*(1-i/36)*sin(2*pi*i/36),sign) for i in range(37)]
     sweep("Auspicious cloud engraving %s %s %s"%(sign,a,j),pts,[.004+.003*sin(pi*i/36) for i in range(37)],gold,8)

 # silk wrapped shaped grip and detailed end fittings
 lathe("Grip foundation",[(.23,.077,.062),(.27,.086,.068),(.38,.076,.061),(.74,.074,.060),(.88,.087,.069),(.93,.083,.066)],leather,32)
 for j in range(15):
  z=.29+j*.038
  for sgn in (-1,1):
   pts=[(.078*cos(sgn*2*pi*i/32),.064*sin(sgn*2*pi*i/32),z+.038*i/32) for i in range(33)]
   sweep("Silk braid %s %s"%(j,sgn),pts,.008,gold if j in (0,14) else leather,6)
 for z,rr in [( .22,.091),(.90,.10),(.97,.111)]:
  bevel(lathe("Chased collar %.2f"%z,[(z-.035,rr*.82,rr*.68),(z-.024,rr,rr*.85),(z+.024,rr,rr*.85),(z+.035,rr*.82,rr*.68)],gold,24),.003)
 g=s["guard"]
 # six different sculpted guard silhouettes; each is a closed tapered swept surface, not raw primitives
 for a in (-1,1):
  def pp(n,coords,w,d,m,inset=None):petal(n+str(a),[(a*x,y,z) for x,y,z in coords],w,d,m,inset)
  if g=="ice":
   pp("Glacial wing",[(.05,0,1.03),(.28,.012,1.03),(.43,.016,1.20),(.54,.012,1.48)],.105,.048,steel,gold)
   pp("Inner crystal wing",[(.08,-.035,1.05),(.26,-.04,1.18),(.35,-.02,1.52)],.073,.04,crystal)
   pp("Reversed icy barb",[(.17,.02,1.06),(.36,.04,.97),(.48,.03,.82)],.067,.039,edge)
  elif g=="fire":
   pp("Flame feather large",[(.04,0,1.04),(.29,.02,1.00),(.48,.035,1.18),(.59,.015,1.43)],.115,.047,gold)
   pp("Searing feather",[(.06,-.04,1.08),(.30,-.043,1.19),(.38,-.01,1.49)],.081,.042,crystal,gold)
   pp("Sun claw",[(.12,.03,1.03),(.35,.06,.83),(.42,.025,.69)],.063,.035,steel,gold)
  elif g=="wood":
   pp("Jade lotus outer",[(.03,0,1.03),(.20,.02,.99),(.38,.025,1.13),(.44,.01,1.32)],.103,.04,crystal,gold)
   pp("Jade lotus inner",[(.035,-.04,1.04),(.16,-.04,1.14),(.23,-.02,1.40)],.067,.037,gold)
   cloud_scroll("Cloud vine "+str(a),a*.16,-.075,1.045,.11,.08,gold,a)
  elif g=="thunder":
   pp("Thunder fork outer",[(.04,0,1.04),(.29,.01,1.03),(.38,.02,1.19),(.49,0,1.14),(.62,0,1.42)],.085,.044,steel,gold)
   pp("Thunder fork inner",[(.08,-.04,1.04),(.24,-.045,1.20),(.32,-.015,1.46)],.059,.029,crystal)
   pp("Hook return",[(.18,.015,1.06),(.40,.035,.92),(.50,.02,.80)],.06,.032,gold)
  elif g=="abyss":
   pp("Black horn sweeping guard",[(.05,0,1.05),(.27,.03,1.04),(.49,.05,.93),(.56,.02,.67),(.63,0,.82)],.128,.057,steel,gold)
   pp("Demon upper fang",[(.10,-.025,1.06),(.34,-.02,1.19),(.48,0,1.42)],.085,.047,dark,gold)
   pp("Crimson fang inlay",[(.14,-.07,1.03),(.29,-.06,.98),(.42,-.03,.83)],.046,.022,crystal)
  else:
   pp("Heavenly lotus blade",[(.035,0,1.04),(.18,.01,1.01),(.39,.015,1.16),(.45,.01,1.35)],.085,.041,steel,gold)
   pp("Heavenly inner leaf",[(.025,-.025,1.04),(.15,-.045,1.17),(.22,-.03,1.37)],.06,.034,crystal,gold)
   ring("Open celestial crescent "+str(a),(0,0,1.05),.37,.23,.023,gold,0 if a==1 else pi,pi*.76)
  # two small authentic metal reliefs at the guard and pommel
  cloud_scroll("Guard repoussé "+str(a),a*.10,-.10,1.10,.055,.065,gold,a)
  pp("Pommel petals",[(.025,0,.22),(.12,.01,.18),(.095,0,.065)],.045,.026,steel,gold)
 jewel("Guard gemstone bezel",(0,-.058,1.06),.155,.198,.064,gold,8)
 jewel("Guard gemstone",(0,-.116,1.06),.105,.145,.058,crystal,6 if g in ("ice","thunder") else 8)
 jewel("Pommel cabochon",(0,0,.12),.08,.11,.063,crystal,8)
 # short woven tassel motif (only wood/celestial), keeps jian language
 if g in ("wood","celestial"):
  p=spline([(0,0,.09),(.10,-.02,.035),(.17,-.04,-.11),(.25,-.05,-.25)],28)
  sweep("Silk knotted cord",p,.014,gold,8)
  for i in range(7):
   q=spline([(.25,-.05,-.25),(.25+.014*i,-.05,-.37),(.29+.018*i,-.04,-.58-.015*i)],16)
   sweep("Individual silk tassel strand "+str(i),q,[.007*(1-.55*j/16) for j in range(17)],leather,5)
 # real sockets included as empties, no game binding
 for n,z in [("GRIP",.55),("TIP",section[-1][0]),("GUARD",1.06)]:
  o=bpy.data.objects.new("Socket_"+n,None);weapon.objects.link(o);o.location=(0,0,z);o.empty_display_size=.05
 return sc
def light(sc,name,loc,power,col,size,shape="DISK",size_y=None):
 d=bpy.data.lights.new(name,"AREA");d.energy=power;d.color=col;d.shape=shape;d.size=size
 if size_y is not None:d.size_y=size_y
 o=bpy.data.objects.new(name,d);sc.collection.objects.link(o);o.location=loc;o.rotation_euler=(Vector((0,0,1.9))-o.location).to_track_quat("-Z","Y").to_euler()
def setup(sc):
 sc.render.engine="CYCLES";sc.cycles.device="CPU";sc.cycles.samples=24;sc.cycles.use_denoising=True;sc.cycles.max_bounces=5
 sc.render.resolution_x=1280;sc.render.resolution_y=720;sc.render.resolution_percentage=100;sc.render.image_settings.file_format="PNG";sc.render.image_settings.color_mode="RGBA";sc.render.film_transparent=True
 sc.world=bpy.data.worlds.new("Slate studio");sc.world.use_nodes=True;bg=sc.world.node_tree.nodes.get("Background");bg.inputs[0].default_value=(.13,.15,.20,1);bg.inputs[1].default_value=.23
 sc.view_settings.view_transform="AgX";sc.view_settings.look="AgX - Medium High Contrast";sc.view_settings.exposure=-.15
 light(sc,"Long softbox metal key",(-3,-5,4),410,(.90,.95,1),2.2,"RECTANGLE",5)
 light(sc,"Warm silver gold rim",(3,2,5),640,(1,.84,.62),1.7,"RECTANGLE",5)
 light(sc,"Narrow polish highlight",(2,-4,0.7),150,(.74,.86,1),.8,"RECTANGLE",3)
 light(sc,"Back silver silhouette",(-3,2,1.2),260,(.73,.84,1),2)
 # restrained optical glow inherited method, no opaque bloom as geometry substitute
 sc.use_nodes=True;tree=sc.node_tree;tree.nodes.clear()
 r=tree.nodes.new("CompositorNodeRLayers");g=tree.nodes.new("CompositorNodeGlare");g.glare_type="FOG_GLOW";g.quality="HIGH"
 if g.inputs.get("Threshold"):g.inputs["Threshold"].default_value=2.2
 elif hasattr(g,"threshold"):g.threshold=2.2
 c=tree.nodes.new("CompositorNodeComposite");tree.links.new(r.outputs["Image"],g.inputs["Image"]);tree.links.new(g.outputs["Image"],c.inputs["Image"])
def camera(sc,loc,center,roll=0):
 d=bpy.data.cameras.new("Review");d.type="ORTHO";d.clip_end=1000
 o=bpy.data.objects.new("Review",d);sc.collection.objects.link(o);o.location=loc;o.rotation_mode="QUATERNION";o.rotation_quaternion=(Vector(center)-o.location).to_track_quat("-Z","Y")@Quaternion((0,0,1),roll);sc.camera=o;return o
receipt=[]
for s in S:
 sc=build(s);setup(sc);meshes=[o for o in weapon.objects if o.type=="MESH"]
 bpy.context.view_layer.update();pts=[o.matrix_world@Vector(v) for o in meshes for v in o.bound_box];lo=Vector([min(v[i] for v in pts) for i in range(3)]);hi=Vector([max(v[i] for v in pts) for i in range(3)]);center=(lo+hi)*.5
 cam=camera(sc,center+Vector((2.1,-10,1.0)),center,math.radians(56))
 q=cam.rotation_quaternion.inverted();proj=[q@(v-center) for v in pts];w=max(p.x for p in proj)-min(p.x for p in proj);h=max(p.y for p in proj)-min(p.y for p in proj);cam.data.ortho_scale=max(w,h*1280/720)*1.14
 name=s["id"];sc.render.filepath=str(out/(name+"_closeup.png"));bpy.ops.render.render(write_still=True)
 # save full editable candidate with beauty camera and isolated master collection.
 bpy.ops.object.select_all(action="DESELECT")
 for o in weapon.objects:o.select_set(True)
 bpy.context.view_layer.objects.active=meshes[0]
 bpy.ops.export_scene.gltf(filepath=str(out/(name+"_master.glb")),export_format="GLB",use_selection=True,export_animations=False)
 bpy.ops.wm.save_as_mainfile(filepath=str(out/(name+"_master.blend")))
 # Actual small 2.5D projected scale probe, not a game screenshot or final socket scale.
 cam.location=center+Vector((6,-6,5.15));cam.rotation_quaternion=(Vector(center)-cam.location).to_track_quat("-Z","Y")@Quaternion((0,0,1),math.radians(34))
 q=cam.rotation_quaternion.inverted();proj=[q@(v-center) for v in pts];w=max(p.x for p in proj)-min(p.x for p in proj);h=max(p.y for p in proj)-min(p.y for p in proj)
 cam.data.ortho_scale=max(w,h)*1280/64;sc.cycles.samples=12;sc.render.filepath=str(out/(name+"_gameplay_scale.png"));bpy.ops.render.render(write_still=True)
 receipt.append(dict(id=name,name=s["name"],theme=s["theme"],mesh_objects=len(meshes),vertices=sum(len(o.data.vertices) for o in meshes),faces=sum(len(o.data.polygons) for o in meshes),scale_probe_px=64,master_approved=False))
 (out/"receipt.json").write_text(json.dumps(dict(status="ISOLATED_CANDIDATES_PENDING_BEAUTY",blender=bpy.app.version_string,reference="owner screenshot; Frostveil binary not acquired",scope="no runtime, no gameplay, no merge; F19 loft/sweep and selective emission craft only",models=receipt),indent=2))
