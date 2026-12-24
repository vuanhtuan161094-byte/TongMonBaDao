"""R10 game-scale art direction. Derive exact R09, never modify original source.
FL02-style actual EM01 render -> planar raster artwork; no image generation service.
"""
import bpy, math, sys, json, hashlib
from pathlib import Path
from mathutils import Vector, Matrix
src,out,deps=map(Path,sys.argv[sys.argv.index('--')+1:])
sys.path.insert(0,str(deps))
from PIL import Image,ImageDraw,ImageOps,ImageEnhance,ImageFilter
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
source_hash=sha(src)
assert source_hash=='54d6cb8a79fb4d97a3ca6048d3fbbcfce0b55e0862f04bb273c82b0be0e054ec'
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False)
scene=bpy.context.scene;scene.name='DAN_VIEN_R11_GAME_SCALE_COMPOSITION'
# Recover original real EM01 paving from the hidden R07 placement, without
# modifying visibility or any mesh/material in the source collection.
original=next((o for o in scene.objects if o.name.startswith('main_court_') and o.instance_collection),None)
assert original is not None,'Missing original EM01 paving instance'
source_name=original.instance_collection.name
sample=bpy.data.scenes.new('R10_TEMP_EM01_TEXTURE_CAPTURE')
ob=bpy.data.objects.new('EM01 source capture',None);sample.collection.objects.link(ob)
ob.instance_type='COLLECTION';ob.instance_collection=original.instance_collection
ob.scale=original.scale.copy()
world=bpy.data.worlds.new('Texture capture neutral');world.use_nodes=True
world.node_tree.nodes.get('Background').inputs[0].default_value=(.8,.8,.8,1)
world.node_tree.nodes.get('Background').inputs[1].default_value=.85
sample.world=world
sample.render.engine='CYCLES';sample.cycles.samples=16;sample.cycles.use_denoising=True
sample.view_settings.view_transform='Standard';sample.view_settings.exposure=0
sample.render.resolution_x=1024;sample.render.resolution_y=1024;sample.render.resolution_percentage=100
sample.render.film_transparent=True;sample.render.image_settings.file_format='PNG';sample.render.image_settings.color_mode='RGBA'
d=bpy.data.cameras.new('Texture capture top');d.type='ORTHO';d.ortho_scale=6.2;d.clip_end=100
cam=bpy.data.objects.new('Texture capture top',d);sample.collection.objects.link(cam);cam.location=(0,0,20);cam.rotation_euler=(0,0,0);sample.camera=cam
sample.render.filepath=str(out/'EM01_ACTUAL_TOP_CAPTURE.png')
bpy.ops.render.render(scene=sample.name,write_still=True)
im=Image.open(sample.render.filepath).convert('RGBA')
# Search the actual rendered alpha for a fully covered square. Avoid baking
# the irregular outer edge of source paving into the repeatable texture.
alpha=im.getchannel('A');patch=None
for size in (640,512,384,256):
    candidates=[]
    for y in range(64,1024-size+1,32):
        for x in range(64,1024-size+1,32):
            a=alpha.crop((x,y,x+size,y+size))
            if a.getextrema()[0]>=250:candidates.append((abs(x+size/2-512)+abs(y+size/2-512),x,y))
    if candidates:
        _,x,y=min(candidates);patch=im.crop((x,y,x+size,y+size)).convert('RGB');crop=[x,y,size,size];break
assert patch is not None,'No opaque source paving capture; do not substitute fake texture'
bpy.data.scenes.remove(sample)
# Layout image: real EM01 stone with broad carved inlay, not micro geometry.
# Coordinates match 60x52 site. Ground pixel density remains independent of camera.
W,H=3072,2662
stone=ImageEnhance.Color(patch).enhance(.65)
stone=Image.blend(stone,Image.new('RGB',stone.size,(143,135,115)),.17)
tile=stone.resize((432,432),Image.Resampling.LANCZOS)
atlas=Image.new('RGB',(W,H))
for iy,y in enumerate(range(0,H,432)):
    for ix,x in enumerate(range(0,W,432)):
        t=ImageOps.mirror(tile) if ix%2 else tile
        if iy%2:t=ImageOps.flip(t)
        atlas.paste(t,(x,y))
# Broad, restrained inlaid bands and a lotus formation. Raster overlays keep
# the actual underlying stone detail visible (not opaque flat vector fill).
overlay=Image.new('RGBA',(W,H));draw=ImageDraw.Draw(overlay)
def xy(x,y):return ((x+30)*W/60,(26-y)*H/52)
def rect(x,y,w,h,fill=None,outline=None,stroke=.1):
    p=xy(x-w/2,y+h/2);q=xy(x+w/2,y-h/2)
    draw.rectangle([p,q],fill=fill,outline=outline,width=max(1,round(stroke*W/60)))
def line(pts,color,w):draw.line([xy(*p) for p in pts],fill=color,width=max(1,round(w*W/60)),joint='curve')
def circle(x,y,r,color,w,fill=None):
    draw.ellipse([xy(x-r,y+r),xy(x+r,y-r)],fill=fill,outline=color,width=max(1,round(w*W/60)))
dark=(40,53,48,205);warm=(190,158,88,215);light=(220,199,146,175);jade=(54,91,77,165)
rect(0,-1,23.7,23.7,outline=dark,stroke=.45)
rect(0,-1,22.65,22.65,outline=warm,stroke=.20)
rect(0,-1,21.9,21.9,outline=dark,stroke=.13)
# Wide approach: long borders guide the eye, without clutter or fake text.
for x in (-4.1,4.1):
    line([(x,-25.5),(x,-13.2)],dark,.34);line([(x*.91,-25.5),(x*.91,-13.2)],warm,.14)
for yy in (-22,-18,-14.5):
    line([(-3.55,yy),(3.55,yy)],light,.18)
# Central 18-unit diameter formation, readable at overview scale.
# A broad jade stone ring and warm inlaid lotus, not thin painted line art.
circle(0,-1,9.45,dark,.46)
circle(0,-1,9.05,warm,.34)
circle(0,-1,8.72,jade,.48)
circle(0,-1,8.45,dark,.25);circle(0,-1,6.4,jade,.26)
circle(0,-1,3.8,warm,.38);circle(0,-1,3.35,dark,.24)
for i in range(8):
    a=i*math.tau/8
    pts=[]
    for j in range(65):
        t=j/64;rad=3.6+4.1*math.sin(math.pi*t);ang=a+.22*math.sin(math.tau*t)
        pts.append((rad*math.cos(ang),-1+rad*math.sin(ang)))
    draw.polygon([xy(*p) for p in pts],fill=(53,87,75,79))
    line(pts,dark,.49)
    line(pts,warm,.30)
    # Four-point stone inlay at each outer sector, sized for game camera.
    ca,sa=math.cos(a),math.sin(a)
    def rot(r,d):return (r*ca-d*sa,-1+r*sa+d*ca)
    pts=[rot(8.75,0),rot(8.45,.36),rot(8.15,0),rot(8.45,-.36),rot(8.75,0)]
    line(pts,light,.19)
# Side paths have framing rather than central ceremony symbols.
for x,y,w,h in [(20.4,-1,14.6,24),(-20.7,-.8,2.3,24),(-20,-13.7,16,3.2),(20,-13.7,16,3.2)]:
    rect(x,y,w-.30,h-.30,outline=dark,stroke=.15)
atlas=Image.alpha_composite(atlas.convert('RGBA'),overlay).convert('RGB')
atlas_path=out/'FL02_R10_COURTYARD_ARTWORK.png';atlas.save(atlas_path,optimize=True)
# Hide only derived R08/R09 geometric floor, and retain original source
# hidden placements. Replace with one union mesh, non-overlapping UV quads.
old=bpy.data.collections.get('AK04_R08_CONTINUOUS_SITE_PAVING');assert old
hidden=[];old_faces=0
for ob in list(old.all_objects):
    if ob is None:continue
    if ob.type=='MESH':old_faces+=len(ob.data.polygons)
    ob.hide_render=True
    if ob.name in bpy.context.view_layer.objects:ob.hide_set(True)
    hidden.append(ob.name)
# Hide the derived paving collection itself as well: collection instances and
# hidden view-layer objects must not leave the R09 floor visible.
old.hide_render=True
bpy.context.view_layer.update()
regions=[(0,-1,24,24),(0,-19.4,9,13.2),(0,13.1,26,4.5),
 (-20,-13.7,16,3.2),(20,-13.7,16,3.2),(-20,12.4,16,3.2),(20,12.4,16,3.2),
 (-20.7,-.8,2.3,24),(20.4,-1,14.6,24)]
regions += [(12.65,y,2.5,3.2) for y in (-8.8,0,8.8)]
bounds=[(x-w/2,x+w/2,y-h/2,y+h/2) for x,y,w,h in regions]
xs=sorted(set(q for a,b,c,d in bounds for q in (a,b)));ys=sorted(set(q for a,b,c,d in bounds for q in (c,d)))
v=[];f=[]
for a,b in zip(xs,xs[1:]):
    for c,d in zip(ys,ys[1:]):
        if not any(l<=(a+b)/2<=r and low<=(c+d)/2<=high for l,r,low,high in bounds):continue
        i=len(v);v.extend([(a,c,.045),(b,c,.045),(b,d,.045),(a,d,.045)]);f.append((i,i+1,i+2,i+3))
me=bpy.data.meshes.new('FL02 continuous paving union');me.from_pydata(v,[],f);me.update()
uv=me.uv_layers.new(name='SiteArtworkUV')
for loop in me.loops:
    x,y,z=me.vertices[loop.vertex_index].co;uv.data[loop.index].uv=((x+30)/60,(y+26)/52)
floor=bpy.data.objects.new('R10 FL02 image-mapped ancient stone court',me)
derived=bpy.data.collections.new('R10_GAME_SCALE_DERIVATIVE');scene.collection.children.link(derived);derived.objects.link(floor)
mat=bpy.data.materials.new('R10 FL02 artwork stone');mat.use_nodes=True
n=mat.node_tree.nodes;l=mat.node_tree.links;p=n.get('Principled BSDF')
tex=n.new('ShaderNodeTexImage');tex.image=bpy.data.images.load(str(atlas_path),check_existing=False);tex.image.pack()
tex.interpolation='Linear';tex.extension='EXTEND'
l.new(tex.outputs['Color'],p.inputs['Base Color']);p.inputs['Roughness'].default_value=.84
floor.data.materials.append(mat)
# Monumental silhouette: enlarge hall as a whole, including its decorative
# instance transforms, without scaling the whole site or modifying source data.
grand=bpy.data.collections.get('R06_GRAND_ALCHEMY_HALL_3_STOREYS');assert grand
targets={ob for ob in grand.all_objects if ob is not None}
prefix=('AK01_main_column_','AK01_second_tier_','AK01_third_tier_','AK02_top_ridge_','AK02_corner_','AK03_ground_panel_','AK03_tier_','AK03_','AK04_palace_rail_','tier_','roof_corner_fin_','top_ridge_fin_','top_ridge_pearl_','hall_silk_lantern_')
for ob in scene.objects:
    if ob is not None and ob.name.startswith(prefix):targets.add(ob)
pivot=Vector((0,18.1,0))
T=Matrix.Translation(pivot)@Matrix.Diagonal((1.13,1.06,1.05,1))@Matrix.Translation(-pivot)
for ob in targets:ob.matrix_world=T@ob.matrix_world
# Broad low terrace extension at front; keep access and step rise visible.
stone_mat=bpy.data.materials.get('carved_stone') or bpy.data.materials.get('AK_stone_edge') or mat
def block(name,x,y,z,w,d,h,material):
    vs=[(x+i*w/2,y+j*d/2,z+k*h/2) for k in (-1,1) for j in (-1,1) for i in (-1,1)]
    m=bpy.data.meshes.new(name);m.from_pydata(vs,[],[(0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(0,4,6,2),(1,3,7,5)]);m.update()
    ob=bpy.data.objects.new(name,m);derived.objects.link(ob);m.materials.append(material);return ob
block('R10 broad approach lower step',0,11.8,.125,8.7,.85,.16,stone_mat)
# Consistent roof silhouette using existing AK06 reusable gallery module.
# Replace the thatched annex only in derived site; original retained hidden.
gallery=bpy.data.collections.get('AK06_COVERED_PREPARATION_GALLERY');assert gallery
def duplicate_instance(source,name,location,scale=None,rotation=None):
    ob=bpy.data.objects.new(name,None);derived.objects.link(ob);ob.instance_type='COLLECTION';ob.instance_collection=source.instance_collection if hasattr(source,'instance_collection') else source
    ob.location=location;ob.scale=scale if scale else (1,1,1)
    if rotation is not None:ob.rotation_euler.z=math.radians(rotation)
    return ob
annex=bpy.data.objects.get('small_annex')
if annex:
    annex.hide_render=True
    if annex.name in bpy.context.view_layer.objects:annex.hide_set(True)
    hidden.append(annex.name)
# Retain functional closed architecture rather than a second empty canopy.
# Copy original warehouse assembly as a separate local instance, not new source mesh.
store=bpy.data.objects.get('medicine_store')
assert store and store.instance_collection,'Missing real storehouse source'
duplicate_instance(store,'R11 west medicinal storehouse',(-21.7,18,.06),tuple(store.scale),0)
# Distinguish the west storehouse by a substantial matching roofed porch.
duplicate_instance(gallery,'R11 west working porch',(-21.7,13.85,.06),(.79,.79,.79),0)
# Add matching covered walks on the rear side wings, using a common existing
# roof palette; retain the actual AM01 production workshop and storehouse.
for side in (-1,1):
    ob=bpy.data.objects.get('covered_walk_%s'%side)
    if ob:
        ob.hide_render=True
        if ob.name in bpy.context.view_layer.objects:ob.hide_set(True)
        hidden.append(ob.name)
    # Avoid a row of identical freestanding empty shelters.
    if side>0:duplicate_instance(gallery,'R11 east covered access',(16.6,13.8,.06),(.79,.79,.79),0)
# Larger foliage groups, positioned in open edge gardens, not on walking lanes.
for n,source,pos,scale,rot in [
 ('west entry','front_blossom_-1',(-15.8,-20.2,.035),1.24,23),
 ('east entry','front_blossom_1',(17.2,-20.6,.035),1.10,-18),
 ('west grove','bamboo_0',(-26.6,-13.4,.035),1.45,18),
 ('west rear grove','bamboo_1',(-27.0,15.9,.035),1.35,32),
 ('east rear grove','bamboo_4',(27.1,12.4,.035),1.25,-27),
 ('west garden','maple_accent',(-25.3,-21.2,.04),.82,38)]:
    ob=bpy.data.objects.get(source)
    if ob and ob.instance_collection:duplicate_instance(ob,'R10 '+n,pos,tuple(q*scale for q in ob.scale),rot)
# Broad planted entry islands, with large source foliage and restrained raised
# stone edges. Do not place foliage on paved paths or working stations.
for side in (-1,1):
    for x,y,w,d in [(side*13.1,-19.8,9.0,5.7),(side*22.5,-22.6,6.6,3.6)]:
        block('R11 garden terrace stone foundation',x,y,.10,w,d,.20,stone_mat)
        # actual ground texture on inset top, not a new uniform colored box
        ground_source=bpy.data.objects.get('terrain_panel_0_0')
        # garden mesh is sourced from the existing planted collection
        # and raised above the edge without altering original source.
        g=bpy.data.objects.get('entry_plant_%s'%side)
        if g and g.instance_collection:
            duplicate_instance(g,'R11 planted island %s %.1f'%(side,x),(x,y,.23),tuple(q*.89 for q in g.scale),0)
    # Reuse existing flowering tree and bamboo for larger readable silhouettes.
    for key,pos,mult in [
        ('blossom_%s'%side,(side*11.6,-18.7,.23),1.20),
        ('front_blossom_%s'%side,(side*21.8,-22.5,.23),.92)]:
        ob=bpy.data.objects.get(key)
        if ob and ob.instance_collection:
            duplicate_instance(ob,'R11 entry canopy '+key,pos,tuple(q*mult for q in ob.scale),15*side)
# Strengthen arrival with a deeper, wider gate silhouette. Scale only its
# derivative geometry as a group, preserve central passage and approach.
gate_col=bpy.data.collections.get('R06_THROUGH_GATE_CANDIDATE')
if gate_col:
    gp=Vector((0,-23.5,0))
    gt=Matrix.Translation(gp)@Matrix.Diagonal((1.11,1.35,1.25,1))@Matrix.Translation(-gp)
    gate_objs={ob for ob in gate_col.all_objects if ob is not None}
    gate_objs.update(ob for ob in scene.objects if ob.name.startswith('gate_silk_lantern_'))
    for ob in gate_objs:ob.matrix_world=gt@ob.matrix_world
# Preserve 1 hero and 8 production lô. Add readable visual emphasis to the
# hero only through size and contrast, not new micro ornament.
hero=bpy.data.objects.get('AK05_GRAND_DING')
assert hero is not None
hero.scale=tuple(s*1.10 for s in hero.scale)
# Direction follows source game projection HALF_W=25, HALF_H=13.
# Fit is a Blender planning view, not a claim of runtime pixel parity.
el=math.asin(13/25);direction=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
def camera(name,target,scale,top=False):
    d=bpy.data.cameras.new(name);d.type='ORTHO';d.ortho_scale=scale;d.clip_end=500
    o=bpy.data.objects.new(name,d);scene.collection.objects.link(o)
    o.location=Vector(target)+(Vector((0,0,1)) if top else direction)*120
    o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler();return o
views=[('01_GAME_SCALE_OVERVIEW',camera('R10 game view',(0,0,3.7),101)),
 ('02_GAME_SCALE_COURT',camera('R10 court',(0,4,4.0),60)),
 ('03_GAME_SCALE_HERBS',camera('R10 herbs',(-19,-1,1.5),42)),
 ('04_GAME_SCALE_PRODUCTION',camera('R10 production',(19,-1,1.8),42)),
 ('05_TOP_MASTERPLAN',camera('R10 top',(0,0,0),100,True))]
scene.render.engine='CYCLES';scene.cycles.samples=32;scene.cycles.use_denoising=True
scene.render.resolution_x=1280;scene.render.resolution_y=720;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.render.film_transparent=False
scene.view_settings.exposure=.15
sun=next((o.data for o in scene.objects if o.type=='LIGHT' and o.data.type=='SUN'),None)
if sun:sun.energy=2.25;sun.angle=math.radians(6)
scene.camera=views[0][1];bpy.ops.file.pack_all()
dest=out/'DAN_VIEN_R10_MASTER.blend';bpy.ops.wm.save_as_mainfile(filepath=str(dest),compress=True)
rec={'revision':'R11_GAME_SCALE_COMPOSITION','parent_render_run':51501248683,'status':'CANDIDATE_NOT_BEAUTY_LOCKED','source_r09_sha256':source_hash,'source_capture_collection':source_name,'source_capture_crop':crop,'source_capture_sha256':sha(out/'EM01_ACTUAL_TOP_CAPTURE.png'),'artwork_sha256':sha(atlas_path),'site':[60,52],'court':[24,24],'old_floor_mesh_faces_hidden':old_faces,'new_floor_quads':len(f),'hall_transform':[1.13,1.06,1.05],'hidden_derived_objects':hidden,'camera_projection':{'half_w':25,'half_h':13,'azimuth':45,'elevation':math.degrees(el),'resolution':[1280,720],'note':'matching projection angle, chosen offline framing, no runtime pixel-parity claim'},'master_sha256':sha(dest),'images':{}}
def write():(out/'receipt.json').write_text(json.dumps(rec,ensure_ascii=False,indent=2))
write()
for name,cam in views:
    scene.camera=cam;scene.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True);rec['images'][name+'.png']=sha(out/(name+'.png'));write()
assert sha(src)==source_hash
print('R10_GAME_SCALE_RENDER',len(rec['images']),old_faces,len(f),flush=True)
