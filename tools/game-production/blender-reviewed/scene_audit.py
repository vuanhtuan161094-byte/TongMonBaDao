"""Read-only Blender scene evidence. Run with Blender --python; no network access."""
import argparse
import json
import math
import sys
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector


def audit_scene(scene=None):
    scene = scene or bpy.context.scene
    findings, objects = [], []
    for obj in scene.objects:
        entry = dict(name=obj.name, type=obj.type, hidden_render=obj.hide_render,
                     location=list(obj.matrix_world.translation), scale=list(obj.scale),
                     materials=[slot.material.name if slot.material else None for slot in obj.material_slots])
        if obj.type == 'MESH':
            # Source topology is evidence, not a verdict on evaluated modifier output.
            bm = bmesh.new()
            try:
                bm.from_mesh(obj.data)
                entry['source_topology'] = dict(vertices=len(bm.verts), faces=len(bm.faces),
                    boundary_edges=sum(e.is_boundary for e in bm.edges),
                    nonmanifold_edges=sum(not e.is_manifold for e in bm.edges),
                    loose_vertices=sum(not v.link_edges for v in bm.verts))
            finally:
                bm.free()
            corners = [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
            entry['bounds_world'] = dict(min=[min(v[i] for v in corners) for i in range(3)],
                                         max=[max(v[i] for v in corners) for i in range(3)])
            entry['modifiers'] = [dict(name=m.name, type=m.type, render=m.show_render) for m in obj.modifiers]
            if not all(math.isfinite(x) for v in obj.matrix_world for x in v):
                findings.append(dict(object=obj.name, issue='nonfinite_transform'))
        objects.append(entry)
    images = []
    for image in bpy.data.images:
        if image.source not in {'FILE', 'TILED'}:
            continue
        path = Path(bpy.path.abspath(image.filepath, library=image.library))
        packed = bool(image.packed_file or image.packed_files)
        tiled = image.source == 'TILED' or '<UDIM>' in str(path)
        missing = not packed and not path.exists() and not tiled
        images.append(dict(name=image.name, path=str(path), packed=packed,
                           missing=missing, tiled_path_unverified=tiled))
        if missing:
            findings.append(dict(image=image.name, issue='missing_external_image'))
    if not scene.camera:
        findings.append(dict(issue='no_active_camera'))
    return dict(blender_version=bpy.app.version_string, scene=scene.name,
        file=bpy.data.filepath, units=dict(system=scene.unit_settings.system, scale=scene.unit_settings.scale_length),
        render=dict(engine=scene.render.engine, camera=scene.camera.name if scene.camera else None,
                    frame=scene.frame_current, frame_start=scene.frame_start, frame_end=scene.frame_end,
                    resolution=[scene.render.resolution_x, scene.render.resolution_y],
                    percentage=scene.render.resolution_percentage, output=scene.render.filepath,
                    format=scene.render.image_settings.file_format,
                    color_mode=scene.render.image_settings.color_mode,
                    view_transform=scene.view_settings.view_transform, exposure=scene.view_settings.exposure),
        objects=objects, images=images, findings=findings,
        interpretation='Source mesh statistics only. Open surfaces may be intentional. No visual quality judgment.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path)
    argv = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
    args = parser.parse_args(argv)
    data = json.dumps(audit_scene(), indent=2)
    if args.output:
        # Refuse accidental overwrite; never save or mutate the .blend.
        with args.output.open('x') as stream:
            stream.write(data+'\n')
    else:
        print(data)


if __name__ == '__main__':
    main()
