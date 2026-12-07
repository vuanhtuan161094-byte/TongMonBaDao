"""Grand Imperial Living Sect -- two original editable Blender design candidates.
Uses the verified World Factory mesh/material functions unchanged.
No runtime resources, Save or gameplay authority. Render only the selected parcel.
blender -b -t 4 --python-exit-code 1 --python tools/art/original_world_factory/imperial_review.py -- hall
"""
from pathlib import Path
import sys, json, hashlib, math
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
import bpy
factory=Path(__file__).with_name("factory.py")
# Load the already-tested primitive library, never the old group execution.
source=factory.read_text(encoding="utf-8").split('\ngroups={',1)[0]
assert "def sanitize_render_geometry(" in source
exec(compile(source,str(factory),"exec"))
kind=sys.argv[sys.argv.index("--")+1]
assert kind in ("hall","gate","residence","cultivation","body_training","agroforestry","manufacturing","mining","logistics")
out=Path("imperial_review")/kind
out.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
M.clear()
palette("indigo")
mat("imperial_gold",(.58,.36,.09),.36,.55,.08)
mat("glazed_jade",(.055,.26,.23),.43,.12,.13)
mat("cream_marble",(.70,.68,.56),.69,0,.09)
mat("vermillion",(.38,.045,.024),.48,0,.15)
mat("lattice_shadow",(.055,.041,.031),.73,0,.07)
mat("dark_gold",(.29,.17,.052),.55,.24,.05)
mat("paving_stone",(.46,.45,.36),.85,0,.13)

# A lightweight carved stone balustrade and three-tier carved terrace.
def slab(name,x,y,z,w,d,h,material="cream_marble"):
    cube(name,(x,y,z+h/2),(w,d,h),material,.075)
def stone_post(x,y,z,h=.78):
    slab("balustrade square foot",x,y,z,.43,.43,.12,"stone")
    slab("carved marble post",x,y,z+.12,.28,.28,h-.23)
    slab("post cornice",x,y,z+h-.12,.42,.42,.10)
    sphere("carved finial",(x,y,z+h+.045),.14,"cream_marble")
def stone_rail(a,b,z):
    a,b=Vector(a),Vector(b)
    L=(b-a).length
    count=max(1,round(L/1.20))
    for i in range(count+1):
        p=a.lerp(b,i/count);stone_post(p.x,p.y,z)
    for i in range(count):
        p=a.lerp(b,(i+.5)/count)
        # rails are solid geometry; leave gaps at designated entrance.
        rod((a.x+(b.x-a.x)*i/count,a.y+(b.y-a.y)*i/count,z+.58),
            (a.x+(b.x-a.x)*(i+1)/count,a.y+(b.y-a.y)*(i+1)/count,z+.58),.115,"cream_marble",n=8)
        slab("pierced marble panel",p.x,p.y,z+.13,.67 if abs(b.x-a.x)>abs(b.y-a.y) else .13,.13 if abs(b.x-a.x)>abs(b.y-a.y) else .67,.35,"stone")
def stair(x,y_front,y_back,width,height,n):
    depth=(y_back-y_front)/n
    for i in range(n):
        h=height*(i+1)/n
        # Each tread is a separate real solid with cut stone nosing.
        slab("imperial stair tread",x,y_front+depth*(i+.5),0,width,depth+.018,h,"cream_marble")
        cube("step nosing",(x,y_front+depth*i+.035,h-.022),(width+.05,.11,.065),"ivory",.018)
    for side in (-1,1):
        for i in range(n):
            y=y_front+depth*(i+.5);h=height*(i+1)/n
            slab("stair carved side",x+side*(width/2+.20),y,0,.40,depth+.03,h+.22,"stone")
        stone_post(x+side*(width/2+.2),y_front+.2,0,.55)
def column(x,y,z,h,r=.17):
    slab("carved column plinth",x,y,z,.49,.49,.17)
    rod((x,y,z+.17),(x,y,z+h-.18),r,"vermillion",n=16)
    for zz in (z+.23,z+h-.31):
        rod((x,y,zz),(x,y,zz+.10),r*1.19,"imperial_gold",n=16)
    slab("capital",x,y,z+h-.20,.48,.48,.20,"wood_light")
    for i in range(3):
        slab("dougong bracket",x,y,z+h-.13+i*.095,.42+i*.21,.45+i*.19,.095,"wood_light" if i%2==0 else "dark_gold")
def lattice(cx,cy,z,w,h,front=True):
    # Recessed screen, red lattice and golden crossbars.
    if front:
        cube("recessed screen",(cx,cy,z+h/2),(w,.15,h),"lattice_shadow",.025)
        for i in range(1,5):
            x=cx-w/2+w*i/5;cube("golden lattice upright",(x,cy-.095,z+h/2),(.055,.07,h),"wood_light",.009)
        for i in range(1,4):
            zz=z+h*i/4;cube("lattice transom",(cx,cy-.10,zz),(w,.075,.055),"wood_light",.009)
    else:
        cube("recessed side screen",(cx,cy,z+h/2),(.15,w,h),"lattice_shadow",.025)
        for i in range(1,5):
            y=cy-w/2+w*i/5;cube("side upright",(cx+.095,y,z+h/2),(.07,.055,h),"wood_light",.009)
        for i in range(1,4):
            zz=z+h*i/4;cube("side transom",(cx+.10,cy,zz),(.075,w,.055),"wood_light",.009)
def roof_tier(w,d,z,rise,cx,cy,corner):
    # Exact original curved-glaze roof mesh library, with gold ridge trim.
    roof(w,d,z,rise,corner=corner,cx=cx,cy=cy)
    for yy in (-1,1):
        tube_batch("gilded upturned eave", [[(cx+w*.5*(-1+2*j/48),cy+yy*d*.5,z+.075+corner*(abs(-1+2*j/48)**6)) for j in range(49)]],.055,"imperial_gold",8)
    for side in (-1,1):
        # ridge finial and upward sweeping jade-gold ornament.
        tube_batch("ridge ornament",[[(cx+side*(w*.265+.26*t),cy,z+rise+.15+.58*t*t) for t in [j/16 for j in range(17)]]],.064,"imperial_gold",8)
def hall_story(cx,cy,z,w,d,h,rise,bays,upper=False):
    slab("upper stone sill" if upper else "marble hall threshold",cx,cy,z,w+.20,d+.20,.16)
    xs=[cx-w*.44+w*.88*i/bays for i in range(bays+1)]
    fy=cy-d*.43;by=cy+d*.43
    for x in xs:
        for y in (fy,by):
            column(x,y,z+.16,h-.16,.17 if not upper else .13)
    for y in (fy,by):
        cube("continuous main lintel",(cx,y,z+h-.19),(w*.98,.30,.30),"vermillion",.03)
        cube("gold frieze",(cx,y,z+h+.015),(w*1.015,.33,.075),"imperial_gold",.015)
    for x in (xs[0],xs[-1]):
        cube("return lintel",(x,cy,z+h-.19),(.27,d*.94,.30),"wood",.03)
    # Closed wall inside a deep visible open colonnade, not blank boxes.
    for i in range(bays):
        x=(xs[i]+xs[i+1])*.5
        bw=(xs[i+1]-xs[i])*.76
        if not upper and i==bays//2:
            cube("grand double doors",(x,cy-d*.32,z+h*.44),(bw,.20,h*.82),"vermillion",.035)
            cube("golden door divider",(x,cy-d*.32-.13,z+h*.44),(.08,.07,h*.82),"imperial_gold",.01)
            for k in (-1,1):
                for j in range(3):
                    sphere("door brass bosses",(x+k*bw*.28,cy-d*.32-.15,z+h*.25+j*h*.18),.067,"imperial_gold")
        else:
            lattice(x,cy-d*.33,z+.24,bw,h*.73)
        lattice(x,cy+d*.33,z+.24,bw,h*.73)
    for sign in (-1,1):
        for j in (-1,0,1):
            lattice(cx+sign*w*.40,cy+j*d*.24,z+.24,d*.20,h*.73,False)
    for x in (xs[1],xs[-2]):
        lantern(x,fy-.22,z+h-.66)
    roof_tier(w*1.16,d*1.23,z+h+.11,rise,cx,cy,.39 if not upper else .26)
def wing(cx,cy,z):
    hall_story(cx,cy,z,3.35,4.6,2.55,1.02,2)
    hall_story(cx,cy,z+3.42,2.03,2.74,1.45,.78,2,True)
def imperial_hall():
    # 24 x 20 reserved architectural parcel, 3 elevated stone terraces.
    slab("lowest ceremonial foundation",0,.5,0,21.2,16.2,.42,"stone")
    slab("middle marble terrace",0,1.1,.42,19.6,13.8,.57)
    slab("highest marble podium",0,1.65,.99,17.8,11.6,.71)
    for h,w,d,y in ((.42,21.2,16.2,.5),(.99,19.6,13.8,1.1),(1.70,17.8,11.6,1.65)):
        for side in (-1,1):
            # Continuous side cornices, never a wall across the stairs.
            cube("terrace cornice",(side*w/2,y,h-.055),(.15,d,.15),"ivory",.025)
            stone_rail((side*(w/2-.35),y-d/2+.28,0),(side*(w/2-.35),y+d/2-.28,0),h)
        stone_rail((-w/2+.35,y+d/2-.35,0),(w/2-.35,y+d/2-.35,0),h)
    stair(0,-9.65,-4.08,6.4,1.70,12)
    for side in (-1,1):
        stone_rail((side*3.75,-4.08,0),(side*8.55,-4.08,0),1.70)
    # Tall central palace with three stepped, supported glazed roof levels.
    hall_story(0,1.65,1.70,12.8,7.6,3.00,1.72,5)
    hall_story(0,1.65,6.18,8.55,4.95,2.05,1.30,3,True)
    hall_story(0,1.65,9.42,5.55,3.15,1.42,1.30,3,True)
    for side in (-1,1):
        wing(side*8.35,2.55,.99)
        # Connecting galleries, open under glazed roofs.
        x=side*6.65
        for y in (3.9,5.0):
            for u in (-.56,.56):column(x+u,y,1.70,1.65,.10)
        roof_tier(2.0,2.6,3.44,.65,x,4.45,.17)
        # Golden standing lanterns flank the stair, outside the walk axis.
        for y in (-6.9,-3.1):
            xx=side*4.30;z=.42 if y<-4.08 else 1.70
            slab("ceremonial lantern footing",xx,y,z,.66,.66,.20)
            rod((xx,y,z+.20),(xx,y,z+1.34),.12,"stone",n=12)
            slab("lantern platform",xx,y,z+1.30,.60,.60,.17,"bronze")
            sphere("amber lamp",(xx,y,z+1.63),.23,"paper")
            roof_tier(.92,.92,z+1.91,.33,xx,y,.12)
    # Insignia geometry, no text baked into an unverified sign.
    cube("imperial plaque",(0,-1.97,4.20),(3.20,.20,.60),"ink",.045)
    cube("plaque gold upper frame",(0,-2.09,4.53),(3.35,.11,.095),"imperial_gold",.02)
    cube("plaque gold lower frame",(0,-2.09,3.87),(3.35,.11,.095),"imperial_gold",.02)
def imperial_gate():
    # 16 x 12 parcel. Raised but open ceremonial passage through the gate.
    slab("gateway foundation",0,0,0,14.75,8.25,.36,"stone")
    slab("gate upper terrace",0,0,.36,13.65,6.65,.34)
    stair(0,-5.75,-3.25,5.2,.70,6)
    # Rear steps also connect to the sect's central road.
    for i in range(6):
        h=.70*(6-i)/6;slab("rear passage step",0,3.25+(i+.5)*2.50/6,0,5.2,2.50/6+.025,h)
    # Open triple passage, four supporting column pairs. No solid core on ground.
    for x in (-4.05,-1.80,1.80,4.05):
        for y in (-1.64,1.64):column(x,y,.70,3.75,.22)
    for y in (-1.64,1.64):
        cube("great gate lintel",(0,y,4.20),(9.25,.36,.45),"vermillion",.04)
        cube("golden frieze",(0,y,4.47),(9.60,.36,.10),"imperial_gold",.025)
    for x in (-3.85,3.85):
        cube("side beam",(x,0,4.20),(.36,3.7,.45),"wood",.04)
        lantern(x,-1.98,3.52)
    roof_tier(10.15,5.30,4.57,1.45,0,0,.43)
    hall_story(0,0,5.83,6.1,3.0,1.72,1.16,3,True)
    # Two flank watch towers support a clear gate silhouette.
    for side in (-1,1):
        x=side*5.45
        slab("watchtower pedestal",x,0,.70,3.22,4.85,.51)
        hall_story(x,0,1.21,3.02,3.9,2.85,1.05,2)
        hall_story(x,0,4.97,2.05,2.66,1.47,.83,2,True)
        for y in (-3.66,3.66):
            stone_rail((side*3.02,y,0),(side*6.90,y,0),.36)
    cube("sect gate plaque",(0,-1.88,3.91),(3.20,.22,.62),"ink",.045)
    for z in (3.57,4.25):cube("gate plaque gilt frame",(0,-2.01,z),(3.35,.13,.09),"imperial_gold",.02)
    for x in (-2.25,2.25):lantern(x,-1.85,3.58)

if kind in ("hall","gate"):
    (imperial_hall if kind=="hall" else imperial_gate)()
else:
    zone_file=Path(__file__).with_name("imperial_zones.py")
    exec(compile(zone_file.read_text(encoding="utf-8"),str(zone_file),"exec"))
    ZONE_BUILDERS[kind]()
objs=[o for o in bpy.context.scene.objects if o.type=="MESH"]
lo,hi=bounds(objs)
parcel=(24,20) if kind=="hall" else (16,12) if kind=="gate" else ZONE_PARCELS[kind]
assert lo.x>=-parcel[0]/2-.01 and hi.x<=parcel[0]/2+.01 and lo.y>=-parcel[1]/2-.01 and hi.y<=parcel[1]/2+.01,(lo[:],hi[:],parcel)
# Save editable scene first. Crop a real RGBA render after actual camera setup.
N=1280 if kind=="hall" else 1024 if kind=="gate" else 2560
s,c=scene_setup(lo,hi,N)
if kind not in ("hall","gate"):
    # More camera clearance for large zone compounds; identical orthographic axes.
    c.location+=c.matrix_world.to_quaternion()@Vector((0,0,60))
    c.data.clip_end=250
c.data.ortho_scale=N/(25*math.sqrt(2))
# Center true 3D projected bounds, keep the verified orthographic projection.
bpy.context.view_layer.update()
uvs=[world_to_camera_view(s,c,o.matrix_world@Vector(v)) for o in objs for v in o.bound_box]
mn=Vector((min(v.x for v in uvs),min(v.y for v in uvs)))
mx=Vector((max(v.x for v in uvs),max(v.y for v in uvs)))
shift=(mn+mx)/2-Vector((.5,.5))
c.location += c.matrix_world.to_quaternion()@Vector((shift.x*c.data.ortho_scale,shift.y*c.data.ortho_scale,0))
bpy.context.view_layer.update()
uvs=[world_to_camera_view(s,c,o.matrix_world@Vector(v)) for o in objs for v in o.bound_box]
assert all(.015<v.x<.985 and .015<v.y<.985 and v.z>0 for v in uvs),"camera clipping"
origin=screen(s,c,(0,0,0),N)
a=screen(s,c,(1,0,0),N);b=screen(s,c,(0,-1,0),N)
projection=[[a[i]-origin[i] for i in range(2)],[b[i]-origin[i] for i in range(2)]]
assert all(abs(projection[j][i]-((25,13),(-25,13))[j][i])<.02 for i in range(2) for j in range(2)),projection
s.cycles.samples=24;s.cycles.adaptive_threshold=.08;s.cycles.max_bounces=4
s.render.threads_mode="FIXED";s.render.threads=4
# Global daylight for the larger compound; preserve World Factory materials.
for ob in list(s.objects):
    if ob.type=="LIGHT":
        bpy.data.objects.remove(ob,do_unlink=True)
sun=bpy.data.lights.new("Imperial warm daylight","SUN");sun.energy=2.5;sun.angle=math.radians(14);sun.color=(1,.88,.76)
sun_ob=bpy.data.objects.new("Imperial warm daylight",sun);s.collection.objects.link(sun_ob);sun_ob.rotation_euler=Vector((.55,.35,-1)).to_track_quat("-Z","Y").to_euler()
s.world.node_tree.nodes.get("Background").inputs["Strength"].default_value=.80
blend=out/(kind+"_imperial.blend")
bpy.ops.wm.save_as_mainfile(filepath=str(blend.resolve()))
# The old verified sanitizer protects the Cycles BVH from degenerate roof faces.
sanitize_render_geometry(objs)
raw=out/(kind+"_imperial.png")
s.render.filepath=str(raw.resolve());bpy.ops.render.render(write_still=True)
manifest={"status":"DESIGN_CANDIDATE_ONLY","asset":kind,"parcel":list(parcel),"bounds_min":list(lo),"bounds_max":list(hi),"projection":projection,"anchor_px":origin,"pixels_per_source_cell":25,"render_size":[N,N],"source_factory_sha256":hashlib.sha256(factory.read_bytes()).hexdigest(),"mesh_objects":len(objs),"blender":bpy.app.version_string,"blend":blend.name,"image":raw.name,"image_sha256":hashlib.sha256(raw.read_bytes()).hexdigest(),"blend_sha256":hashlib.sha256(blend.read_bytes()).hexdigest(),"limits":"One true orthographic orientation, review only. No approved collision, navigation, tier mapping, runtime integration or Save migration."}
(out/"manifest.json").write_text(json.dumps(manifest,indent=2))
if kind not in ("hall","gate"):
    manifest["polish_stage"]="IMPERIAL_MASTER_POLISH"
    manifest["zone_source_sha256"]=hashlib.sha256(zone_file.read_bytes()).hexdigest()
    manifest["scope"]="Local architectural study within recorded zone extent; not exact prior parcel placement or full masterplan composition."
    (out/"manifest.json").write_text(json.dumps(manifest,indent=2))
print("IMPERIAL_BLENDER_REVIEW_COMPLETE",kind,manifest,flush=True)
