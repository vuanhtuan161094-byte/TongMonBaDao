# JX3D spatial composition study — ECT V2 design input

## Source and failure to avoid
JX3D tree 3882274d58905ed8f01ed8d6dd57eb2c1db53c08, exact files pinned in jx3d_spatial_plan.json. ECT01/02 CI50999653364 source 7b90f80e: Blender/Godot technical PASS, visual REWORK. Observed five isolated structures and oversized empty lawn for SECT; detached ruin fragments, flat terrain and repeated perimeter trees for PVE. Do not fix by scattering more trees. V1 artifacts retained. No runtime or approved art replacement.

## What JX3D actually does
- types.ts: walled village extents 108 x 95 m, four gates, 15 named reserved lots including orchard; physical lot boundaries are explicit. Not a collection of unconnected props.
- paths.ts: 24 road definitions, main routes approx 4.8–5.2 m, narrow tracks approx 2.2–3.5 m, Catmull-Rom shared sampling and signed road-edge distance. Entrance and bridge alignment drive road paint, wheel ruts, gravel, plant exclusion.
- buildings.ts: academy is entrance + reading hall + paired cloisters + paved skywell; cartwright is workshop + two sheds + equipment around U-shaped shared court. Storehouse sits behind market; well is adjacent to keeper cottage; orientation is authored per structure.
- trees.ts: individually authored interior trees, clusters of 2–6 outside; tree height/spread, camera azimuth/elevation, gate aperture and projected occlusion jointly exclude placement. Regional batches, deterministic seed, low foreground and mixed palettes.
- terrain.ts: plants on road verges, at walls and plot corners; quiet courtyard and gate exclusions; small stones biased to wheel tracks, bends and wall bases. Scatter supports functions, not blanket noise.
- orchard.ts (prior verified source): curved beds, shared plant/soil alignment, entrance gap in fence.

## Transfer into existing World Factory
Use jx3d_spatial_plan.json as candidate topology, not a new editor or physical map. Work order: (1) circulation and destination graph, (2) lots/entrances/compound hierarchy, (3) terrain macro masses and sightlines, (4) material zones and edge transitions, (5) vegetation and props by habitat, (6) existing Blender/Godot candidate output. Check camera-facing entrances, actual evaluated asset bounds and shadow/readability before scatter; derive all exclusion masks from shared routes/lots. Do not assume normalized coordinates correspond to gameplay units. Preserve Imperial Native legal plots, actual job IDs and route HOLD; preserve Realm30 locked source, R01 topology and 36x20 finite battle authority. No new gameplay, fake job, or physical collider.

SECT: central hall and forecourt, productive wings connected to a cross spine, residential and herb groups along local lanes, gate access and compound yards. PVE: entry -> approach -> combat clearing -> exit, secondary landmark branch, rear terrain masses, quiet arena and low near-camera foliage. Do not treat the art topology as authorization for new physical paths, production rights or spawn sites.

Current change: source study + two explicit candidate layout specifications; graph connectivity, lot interior disjointness and entrance-node membership checked in authoring data only. No Blender/Godot run or visual acceptance, no generator/runtime changes. On next expressly scoped candidate render translate this plan with actual master bounds, one batch of two scenes, retain V1 and prior LOCK. The approved master assets are reused and only missing structural modules should be authored.
