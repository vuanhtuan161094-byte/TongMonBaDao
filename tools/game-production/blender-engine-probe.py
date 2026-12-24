import bpy, json, os
from pathlib import Path
out=Path(os.environ["TMB_BLENDER_PROOF"])
out.mkdir(parents=True,exist_ok=True)
assert bpy.app.version_string.split()[0]=="5.3.1"
scene=bpy.context.scene
# Technical render only: exercise the actual Cycles engine and editable file IO.
scene.render.engine="CYCLES"
scene.cycles.device="CPU"
scene.cycles.samples=8
scene.render.resolution_x=256
scene.render.resolution_y=256
scene.render.resolution_percentage=100
scene.render.image_settings.file_format="PNG"
scene.render.film_transparent=True
cube=bpy.data.objects.get("Cube")
assert cube and cube.type=="MESH"
material=bpy.data.materials.new("TMB_Engine_Probe")
material.use_nodes=True
p=material.node_tree.nodes.get("Principled BSDF")
p.inputs["Base Color"].default_value=(0.12,0.48,0.42,1)
p.inputs["Metallic"].default_value=0.35
p.inputs["Roughness"].default_value=0.32
cube.data.materials.clear()
cube.data.materials.append(material)
bpy.ops.wm.save_as_mainfile(filepath=str(out/"engine_probe.blend"))
scene.render.filepath=str(out/"engine_probe.png")
bpy.ops.render.render(write_still=True)
assert (out/"engine_probe.png").stat().st_size>0
(out/"engine_probe.json").write_text(json.dumps({"version":bpy.app.version_string,"build":bpy.app.build_hash.decode(),"engine":scene.render.engine,"resolution":[256,256],"technical_only":True},indent=2))
