"""Generate editable, individual raster prop cards in Blender; no game activation."""
import bpy,sys,json
from pathlib import Path
folder=Path(sys.argv[-2]).resolve();output=Path(sys.argv[-1]).resolve()
reg=json.loads((folder/"registry.json").read_text())
bpy.ops.wm.read_factory_settings(use_empty=True)
for a in reg["assets"]:
 if a["kind"]!="prop":continue
 image=bpy.data.images.load(str(folder/a["file"])); image.pack()
 h=a["display_height"]/100;w=h*image.size[0]/image.size[1]
 mesh=bpy.data.meshes.new(a["id"]);mesh.from_pydata([(-w/2,0,-h*.06),(w/2,0,-h*.06),(w/2,0,h*.94),(-w/2,0,h*.94)],[],[(0,1,2,3)]);mesh.update()
 uv=mesh.uv_layers.new()
 for i,xy in enumerate([(0,0),(1,0),(1,1),(0,1)]):uv.data[i].uv=xy
 mat=bpy.data.materials.new(a["id"]+"_rgba");mat.use_nodes=True
 n=mat.node_tree.nodes;l=mat.node_tree.links;n.clear()
 tex=n.new("ShaderNodeTexImage");tex.image=image
 emit=n.new("ShaderNodeEmission");l.new(tex.outputs["Color"],emit.inputs[0])
 trans=n.new("ShaderNodeBsdfTransparent");blend=n.new("ShaderNodeMixShader")
 l.new(tex.outputs["Alpha"],blend.inputs[0]);l.new(trans.outputs[0],blend.inputs[1]);l.new(emit.outputs[0],blend.inputs[2])
 output_node=n.new("ShaderNodeOutputMaterial");l.new(blend.outputs[0],output_node.inputs[0])
 mesh.materials.append(mat)
 c=bpy.data.collections.new(a["id"]);bpy.context.scene.collection.children.link(c)
 obj=bpy.data.objects.new(a["id"],mesh);c.objects.link(obj)
 obj["anchor"]="bottom_center";obj["art_only"]=True;obj["imagegen_scope"]="PVE_ENVIRONMENT_ASSETS_ONLY"
 c.hide_render=True
assert len(bpy.data.objects)==12
output.parent.mkdir(exist_ok=True,parents=True)
bpy.ops.wm.save_as_mainfile(filepath=str(output),compress=True)
print("PXT08_EDITABLE_CARDS_PASS",len(bpy.data.objects))
