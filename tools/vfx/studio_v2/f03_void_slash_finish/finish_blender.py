from pathlib import Path
import bpy
R=Path(__file__).parent
sc=bpy.context.scene
for m in bpy.data.materials:
    if not m.name.startswith('Void / '): continue
    n=m.node_tree.nodes;l=m.node_tree.links;name=m.name.split(' / ')[1]
    em=next(x for x in n if x.type=='EMISSION');uv=next(x for x in n if x.type=='TEX_COORD');tex=next(x for x in n if x.type=='TEX_IMAGE')
    sep=n.new('ShaderNodeSeparateXYZ');l.new(uv.outputs['UV'],sep.inputs[0]);sep.label='Local arc parameter'
    mul=n.new('ShaderNodeMath');mul.operation='MULTIPLY';mul.inputs[1].default_value=25;l.new(sep.outputs['X'],mul.inputs[0])
    phase=n.new('ShaderNodeMath');phase.operation='ADD';l.new(mul.outputs[0],phase.inputs[0]);phase.label='Advected interior crest'
    for f in [1,60]:
        phase.inputs[1].default_value=-f*.27;phase.inputs[1].keyframe_insert('default_value',frame=f)
    sn=n.new('ShaderNodeMath');sn.operation='SINE';l.new(phase.outputs[0],sn.inputs[0])
    scale=n.new('ShaderNodeMath');scale.operation='MULTIPLY_ADD';scale.inputs[1].default_value=.12 if name=='core' else .19;scale.inputs[2].default_value=1.01;l.new(sn.outputs[0],scale.inputs[0])
    rgb=n.new('ShaderNodeMixRGB');rgb.blend_type='MULTIPLY';rgb.inputs[0].default_value=.24 if 'tear' in name or 'split' in name else .06
    rgb.inputs[2].default_value=(.53,.80,1.,1);l.new(tex.outputs['Color'],rgb.inputs[1]);l.new(rgb.outputs[0],em.inputs['Color'])
    strength=n.new('ShaderNodeMath');strength.operation='MULTIPLY';strength.inputs[1].default_value=1.06 if name=='core' else 1.0;l.new(scale.outputs[0],strength.inputs[0]);l.new(strength.outputs[0],em.inputs['Strength'])
    for i,node in enumerate([sep,mul,phase,sn,scale,rgb,strength]):node.location=(-450+(i%3)*220,-520-(i//3)*180)
sc.frame_set(21);sc.render.filepath=str(R/'peak_blender.png');sc.cycles.samples=24
bpy.ops.wm.save_as_mainfile(filepath=str(R/'VoidSlash_Finish.blend'));bpy.ops.render.render(write_still=True)
sc.cycles.samples=12;sc.render.filepath=str(R/'frames'/'rift_');bpy.ops.render.render(animation=True)
