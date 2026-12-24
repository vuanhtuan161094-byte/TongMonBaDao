"""TSM04 toolchain audition in existing World Factory. No source master writes.
Read the exact TSM04 assembly, render one unchanged comparator, then improve
only assembly-owned ground/road materials on a derivative and render again.
Native bpy adaptation of registered Luna core/environment/PBR/lookdev guidance."""
import bpy, sys, json, hashlib, time, platform
from pathlib import Path
from collections import Counter
src, prior, out, deps = map(Path,sys.argv[sys.argv.index('--')+1:])
sys.path.insert(0,str(deps))
from PIL import Image, __version__ as pillow_version
import numpy as np
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
r=json.loads((src.parent/'receipt.json').read_text())
assert r['revision']=='TSM04_PLAINS_SECT'
assert sha(src)==r['master_sha256']=='918a165e8f6c02c9f7412711b87c3c28ca19332bbfa19af8d6bfd511f3c4a13d'
assert len(r['sites'])==13
for n,h in r['images'].items():
    assert sha(prior/n)==h
assert bpy.app.version[:3]==(5,3,0),bpy.app.version_string
assert pillow_version=='13.0.0',pillow_version
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False,use_scripts=False)
sc=bpy.context.scene
locked={o.name:o.get('input_sha256') for o in sc.objects if o.name.startswith('SITE_')}
assert sorted(locked.values())==sorted(s['sha256'] for s in r['sites'])
# Record actual runtime, not system Python assumptions. CPU is the existing CI lane.
receipt={'status':'CANDIDATE_NOT_BEAUTY_LOCKED','source_sha256':sha(src),'source_run':51590030193,'blender':bpy.app.version_string,'build_hash':bpy.app.build_hash.decode(errors='replace'),'python':sys.version,'pillow':pillow_version,'numpy':np.__version__,'platform':platform.platform(),'locked_sites':locked,'render_engine':sc.render.engine,'cycles_device':sc.cycles.device,'original_scene_objects':len(sc.objects),'material_nodes':dict(Counter(n.type for m in bpy.data.materials if m.use_nodes for n in m.node_tree.nodes)),'source_images':{'packed':sum(bool(i.packed_file) for i in bpy.data.images),'total':len(bpy.data.images)},'renders':{},'changes':[]}
def write():(out/'toolchain_receipt.json').write_text(json.dumps(receipt,indent=2,ensure_ascii=False))
def render(name,cam):
    sc.camera=cam;sc.render.filepath=str(out/(name+'.png'))
    t=time.monotonic();bpy.ops.render.render(write_still=True)
    p=out/(name+'.png')
    with Image.open(p) as im:assert im.size==(1280,720)
    receipt['renders'][name]={'sha256':sha(p),'seconds':round(time.monotonic()-t,2),'camera':cam.name,'samples':sc.cycles.samples}
    write()
cam=next(o for o in sc.objects if o.type=='CAMERA' and o.name=='central axis')
sc.render.resolution_x=1280;sc.render.resolution_y=720;sc.render.resolution_percentage=100
write()
render('01_TSM04_BLENDER53_BASELINE',cam)
# Preserve existing color graph. Add source-driven micro-height and roughness
# only to copies of materials assigned to common terrain and road geometry.
# Grayscale luminance is a lookdev proxy, not a measured displacement/normal map.
targets=[o for o in sc.objects if o.type=='MESH' and (o.name.startswith('continuous terraced common terrain') or o.name.startswith('hierarchical connected FL02 road mesh') or o.name.startswith('curved garden pedestrian path') or o.name.startswith('ceremonial ascending stone stairs'))]
assert len(targets)>=4,[o.name for o in targets]
copies={}
for o in targets:
    o.data=o.data.copy()
    for j,slot in enumerate(o.material_slots):
        original=slot.material
        if not original or not original.use_nodes:continue
        key=original.name
        if key not in copies:
            m=original.copy();m.name='TSM04_TOOLCHAIN_'+key;nt=m.node_tree
            p=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
            tex=next(n for n in nt.nodes if n.type=='TEX_IMAGE' and n.image)
            ground='ground' in key.lower() or 'meadow' in key.lower()
            # Map the existing color image through luminance, with a bounded
            # roughness response. Do not mark shared sRGB albedo Non-Color.
            bw=nt.nodes.new('ShaderNodeRGBToBW');nt.links.new(tex.outputs['Color'],bw.inputs['Color'])
            rough=nt.nodes.new('ShaderNodeMapRange');rough.inputs['From Min'].default_value=.12;rough.inputs['From Max'].default_value=.80
            rough.inputs['To Min'].default_value=.79 if ground else .67;rough.inputs['To Max'].default_value=.95 if ground else .86
            nt.links.new(bw.outputs[0],rough.inputs['Value']);nt.links.new(rough.outputs['Result'],p.inputs['Roughness'])
            bump=nt.nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.18 if ground else .23;bump.inputs['Distance'].default_value=.035 if ground else .055
            nt.links.new(bw.outputs[0],bump.inputs['Height']);nt.links.new(bump.outputs['Normal'],p.inputs['Normal'])
            copies[key]=m
            receipt['changes'].append({'original':key,'copy':m.name,'source_image':tex.image.name,'color_space':tex.image.colorspace_settings.name,'roughness':'bounded luminance proxy','normal':'subtle bump; no geometry displacement'})
        slot.material=copies[key]
# Existing source material IDs untouched; all derivative assignments are on
# common geometry only. Same camera, lighting and sampling for comparison.
assert {o.name:o.get('input_sha256') for o in sc.objects if o.name.startswith('SITE_')}==locked
render('02_TSM04_BLENDER53_MATERIAL_CANDIDATE',cam)
# A second view evaluates the terrain response at whole-map scale, not detail polish.
overview=next(o for o in sc.objects if o.type=='CAMERA' and o.name=='whole sect game projection')
render('03_TSM04_BLENDER53_OVERVIEW',overview)
sc.camera=cam;bpy.ops.file.pack_all()
master=out/'TSM04_TOOLCHAIN53_CANDIDATE.blend'
bpy.ops.wm.save_as_mainfile(filepath=str(master),compress=True)
assert sha(src)==receipt['source_sha256']
receipt['derivative_sha256']=sha(master)
receipt['note']='No runtime, GPU benchmark, final beauty acceptance, or automatic promotion. Native skill techniques applied; external scripts not installed.'
write()
print('TSM04_TOOLCHAIN_REAL_RENDER',len(receipt['renders']),len(locked),bpy.app.version_string,flush=True)
