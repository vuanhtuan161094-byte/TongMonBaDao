# Natural environment craft — gap-only production, no map
Owner instruction 2026-12-23: landscapes acceptable, especially EM02 ground; scale later; learn JX3D and external repositories, prioritize isolated snow/cave/water and scenery systems, not map composition. Retain AC R2 and GV R2 component locks, prior Imperial Native and Realm30. No rerender of dry source or existing 30 maps.
## Verified source research
JX3D commit 3882274d58905ed8f01ed8d6dd57eb2c1db53c08:
- season.ts 7e2cb492578b0cd5495fd28ebb020dcefb336cd2: coarse/fine snow mask, upward normal, catchment exposure, path wear, preserve leaf alpha. precipitation.ts 11aa286409040b993ba96949f4069cd07f1943bf: overhead height render target determines drop landing and exposure. Static transfer here approximates worn path by source color difference and explicit top-down rock BVH, not exact mask or precipitation simulation.
- wet-ground.ts a67198b7ebdd20834c057cece6cdbf7d7c00d0e5: wet absorption, roughness, local puddle probability, ripple normals, projected reflection. weather.ts 7d5de6677e55131a106261d0fe3c714c2fe49b7b: climate lighting/fog and mirror layer exclusion; runoff.ts a5e6ec1d26496d3f835338b8660288d374c0678d: sampled roof channels -> falling ribbons. NE02 only static material study, not actual rainfall, dynamic ripple, roof runoff or physically pooled water.
- village/coast.ts b5c275a3ecd9caedb20b263dd17136cf1873dcb7: signed distance shared across land, shore and bridge alignment. waterfront.ts 086e3e55e708fccf5e2b8101c073d0d49538051c: depth distance, directional wave noise, broken surf and clustered shingle/plant banks. NE04 independent bounded field, not upstream map.
External exact source reads (no imported framework or copied implementation):
- https://github.com/princeton-vl/infinigen tree 3a33ea7191a9cece395eb572ee6136643b3c2a80 BSD-3-Clause. Cave core.py 64db8e35b8a446ad3323720c466bd54678d33773 uses path vertices, Skin, subdivision, voxel remesh; caves.h 25d3f4a6cd8b427ab25a3c1a7f340fcc2c25c6ea occupancy sampling and Perlin variation. NE03 independent variable cross-section continuous inner/outer arch shell; not full SDF union or branching cavern generator yet. Snow scatter 45c0b1ee424aca693d40179b26a6eacd7931ef51 delegates Real Snow. Waterfall shader a92e6962a18e0e73d9c697a4e8f41d43eceafc76 inspected.
- https://github.com/marcopavanello/real-snow GPL-3.0 real_snow.py 5324ae63a131f5abab9a1ce0412e5e42aed1c744: selected upward surface, metaball particles and modifier finishing. Independent NE01 uses ray-sampled exposed rock surfaces plus snow edge thickness, no addon install or GPL code.
- https://github.com/Jtfinlay/stylized-water-shader CC0-1.0 Shaders/water.gdshader 185b8d872910c73cb7f8732642c31e45779f098a: depth reconstruct, foam distance, two panning normals, Fresnel and ripple texture. Blender study uses explicit physical depth attribute and noise, not Godot shader integration.
- https://github.com/CaptainProton42/GodotWaterfallShader MIT assets/shader/waterfall.shader 720e408d69129ec594ace05f641d479de29f9981: longitudinal UV noise, rim whitening, bottom spray and depth-driven interaction. NE05 authored connected static water curtain, plunge foam; no simulated fluid or animated shader yet.
## First gap-only batch
NE01 snow/thaw on exact EM02 with scan rocks, existing oak, snow masks and actual sampled cap geometry. NE02 post-rain exact EM01 material variant with localized wet roughness, darkening and clear coat. NE03 connected cave shell/entrance, irregular cross-section, dripstone and seep pool; separate inside camera, no duplicate mesh. NE04 river bed, bank/vegetation and depth-water using one signed-distance field, broken shore foam. NE05 high channel, escarpment, continuous fall surface and plunge pool, scanned rocks and interrupted foam. Five scenes, six 1280x720 review PNGs, one packed shared editable library. Sources exact EM archive 17532155908 and PXT06 archive 16914061210 pinned in existing workflow; preserve EM01/02/03 and all AC/GV LOCK. No new Studio, no map, no Godot runtime, no gameplay, no activation. No claim of moving water/snow or commercial rights. Next only after beauty evidence: refine serious blockers, then independent temporal surface/VFX studies (water motion, rain, roof runoff, mist, falling snow), plus genuinely missing ice cave, crystal grotto, lava, desert/erosion and marsh variants if existing Realm30 library does not cover them. Avoid recreating existing rock/tree/cave/water masters merely for quantity.

## NE R1 visual review and targeted R2
CI51216512303 @ 51d4bb6c SUCCESS, six actual 1280x720 images checked. R1 review 17614371529 SHA256 3e6f70ed90e40a63b90ae3d08f2d0c66d318fe9cfda8e660b11e08d5b6f676fa; editable 17612849187 SHA256 e6eca0ac65511ac3578eaabf904ceca9d2101d587c94dad4a2507ffb435f57ab; library 0f20981ade85260444efbc9299f1f8bfd78b3b764be9712ea02fa221df610554. Preserve NE01 snow image/scene (component candidate; road overly white). NE02 weak wet read, NE03 exterior tube and white gaps, NE04 overly flat water and dry bank, NE05 clipped terrain and discontinuous fall. R1 uses global REVIEW_GROUND lookup despite per-scene Blender name suffix: R2 resolves per scene and positions below true bounds. R2 only modifies affected four scenes in verified R1 library, no source export. Local wet reflection study; cave feet buried and rear contour sealed, exterior relief and light; directional surface noise and bank tint; carve under actual fall profile. NE01 exact PNG reused. No new source authoring or map render, no dynamic effect/runtime claims. R2 beauty pending real images. Keep previous LOCK/HOLD.

## Owner correction — isometric first (2026-12-23)
No first-person cave interiors; mountains and cave mouths are exterior landmarks at existing TMB orthographic camera. JX3D space.ts elevation 28.35°, azimuth 46°; preserve TMB 31.3°/45°. season.ts snow slope/exposure/wear retains original pigment; paths.ts route controls and types.ts west gate (-67,6). NE01 uses approximate linear road segments mapped onto exact EM02 patch [-69,-7,-43,16], patchy snow mask, reduced canopy whitening, retained rock caps. NE03 replaces rejected cave tube with asymmetrical exterior escarpment and short portal reveal, retains dry EM02 source and scan rocks/ferns, no interior render. R2 CI51218124444 failed on MixRGB factor NodeSocketFloat assigned to default_value; fixed linking. [natural-environment-isometric] mode reuses exact R1 library, renders only NE01/03, keeps NE02/04/05 R1 on HOLD, no map/runtime. No beauty acceptance until evidence. Source road approximation not pixel parity. All earlier LOCK preserved.

## TOTAL LANDSCAPE MASTER LIBRARY — production batches (owner direction 2026-12-23)
Owner: NE01 R3 snow is very beautiful; close snow beauty at component level. Exact CI 51219587411 commit a24735ac64c12c5d567f1a05c984acd14333214d SUCCESS, review artifact 17614019083 SHA256 8248ccd5e26469ca6eccaa7434ba7739ee4050e1f08dcd086299e169adfcb3c3, shared editable artifact 17615845729 SHA256 ea8b62099102f3d945cddc8b60adb1466cf1cf8c1426313aa055aa9ddd683be8, NE_shared.blend SHA256 50f8a4f341ca2e76c23db8fbfacd1a2feedca4e8da31e32eb03da21aefdc5e0d. Lock only NE01 R3 visual and material recipe; no further snow-ground revision. NE03 still unapproved; NE02/04/05 HOLD. No activation or binary archive migration in this documentation step.
Owner says research/one-by-one production is too slow; prioritize landscape library, not map layout. The following 48 families are a proposed coverage registry, not 48 new assets or 48 new maps. REUSE/LOCK means retain; ASSEMBLE means reuse sources and author only genuine missing connections; UPGRADE means known weak candidate; GAP means proposed missing specialization pending exact asset lookup. Existing Realm30 biomes prove coverage demand, not absence of standalone masters. Check exact source receipts before production and skip duplicates. No first-person cave interior. Camera first, existing TMB orthographic 31.3°/45° at 1280x720. No new Studio, no map assembly, no main merge, preserve all old LOCK/HOLD.

| ID | Family | Treatment | Evidence / target |
|---|---|---|---|
| M01 | Layered cliff | UPGRADE | Replace generic cliff silhouette; coherent strata and feet |
| M02 | Karst peaks | GAP | Distinct Chinese limestone towers; source-first |
| M03 | Rock shelf / boulder cluster | REUSE | GV04 R2 and scanned rock masters |
| M04 | Gorge / ravine | GAP | Paired cliffs and readable ground corridor |
| M05 | Cave mouth exterior | UPGRADE | NE03 HOLD; short recess only, no interior |
| M06 | Mountain ridge / pass | ASSEMBLE | Cliff and existing path modules |
| M07 | Natural stone arch | GAP | Independent exterior landmark, not a tunnel |
| M08 | Floating mountain / island | GAP | Distinct xianxia silhouette, no hidden interior |
| W01 | Rocky brook | UPGRADE | NE04 HOLD; shallow bed and foam |
| W02 | Wide meandering river | ASSEMBLE | Shared water/shore system |
| W03 | Clear lake / deep pool | ASSEMBLE | Shared depth and shoreline material |
| W04 | Single waterfall | UPGRADE | NE05 HOLD; connected lip, sheet, pool |
| W05 | Multi-tier cascades | ASSEMBLE | Reuse waterfall components with genuinely different geometry |
| W06 | Shallow shore / gravel bar | GAP | Wet bank transition and shingle clusters |
| W07 | Lotus pond | ASSEMBLE | Existing lotus, EM11 bridge, water system |
| W08 | Marsh / reed wetland | GAP | Wet substrate and clustered reeds, clear walkable lane |
| G01 | Dry meadow / worn earth | REUSE | EM02 reference ground |
| G02 | Flagstone court | REUSE | EM01 |
| G03 | Broken paved trail | REUSE | GV02 R2 |
| G04 | Raised terrace and steps | REUSE | GV01 R2 |
| G05 | Sand dunes / wind erosion | GAP | Check existing desert masters before authoring |
| G06 | Cracked dry soil / salt earth | GAP | Nonuniform cracks and exposed sediment |
| G07 | Volcanic ash and basalt ground | UPGRADE | Realm30 volcanic/ash source art; retain locks |
| G08 | Ancient battlefield ground | ASSEMBLE | Existing ruin and surface masters; scattered debris |
| F01 | Bamboo grove | REUSE | Existing Imperial/Realm bamboo; verify exact source |
| F02 | Pine forest | REUSE | Existing pine masters; verify exact source |
| F03 | Blossom grove | REUSE | EM03/EM05 |
| F04 | Autumn maple grove | REUSE | EM03 |
| F05 | Willow shore | REUSE | Existing willow master; EM03 palette variation not true willow |
| F06 | Ancient tree and root garden | REUSE | GV05 R2 / EM03 |
| F07 | Understorey / herbs / flowers | REUSE | EM04 and GV03 R2 |
| F08 | Dead woodland | GAP | Check existing ash/waste tree source; author only genuine gap |
| S01 | Patchy snow on ground | LOCK | Owner approved NE01 R3 on 2026-12-23 |
| S02 | Snow on roof / trees / cliff | ASSEMBLE | Transfer NE01 mask; no new roof/tree |
| S03 | Frozen lake / broken ice | UPGRADE | Realm30 snow/ice source; distinguish water and ice |
| S04 | Ice cliff and icicles | GAP | Exterior only |
| S05 | Ice cave mouth | ASSEMBLE | Reuse M05 and S04; no interior |
| S06 | Wet court / puddle surface | UPGRADE | NE02 HOLD; physically readable wetness |
| S07 | Low mist / mountain cloud | GAP | Layered atmosphere at game camera |
| S08 | Rain / snowfall / wind / leaf motion | GAP | Reusable time-based effects, separate from static master |
| X01 | Lava channel / basalt crust | UPGRADE | Realm30 volcanic source; hot fissures and cooled crust |
| X02 | Crystal outcrop / spirit ore | UPGRADE | Check existing crystal/monolith; avoid generic cones |
| X03 | Spirit spring | ASSEMBLE | Shared pool and distinct emissive accent |
| X04 | Poisonous wetland | ASSEMBLE | W08 plus visible swamp material and mist |
| X05 | Blood-colored lake | ASSEMBLE | W03 plus distinct bank/deposit and material; not just tint |
| X06 | Thunder pool | ASSEMBLE | W03 plus stone and controlled lightning VFX |
| X07 | Astral ground / celestial rock | UPGRADE | Realm30 astral source; recognizable geometry and material |
| X08 | Ancient ruined precinct | REUSE | AC04 R2 and AM03; do not rerender approved source |

Batch M+W first (16 families, one reuse and 15 candidate assembly/upgrade/gap before exact asset deduplication); research sources in parallel, inspect JX3D shore/terrain plus Infinigen rock/water and existing Poly Haven/CC0 source bank. One existing Blender workflow, independent jobs if useful, reuse shared texture/mesh bank, review all changed specimens as grouped evidence, no re-export/re-render of REUSE/LOCK. Then G+F (16 families), S+X (16 families), skip pure reuse. Water/atmosphere motion evidence only for dynamic families; static PNG alone does not prove flow. A/B/C look variants only if genuinely different; no redundant QA, no repeated CI per family. Beauty acceptance by batch: LOCK good parts, only significant failed parts get a targeted correction; if source quality inadequate, replace from verified better source rather than endless generator revisions. Retain owner approval and source hashes; artifact expiry remains a separate archive concern. User has not yet approved exact 48-family production scope, it is a proposed backlog.

## L01 authorized production — M01–M08 + W01–W08 (2026-12-23)
Owner explicitly authorized L01 only; 16 families, one exact retained M03, 15 fresh candidate views. Research read in parallel: JX3D waterfront.ts 086e3e55e708fccf5e2b8101c073d0d49538051c (shore depth texture, directional noise, discontinuous foam, density), coast.ts b5c275a3ecd9caedb20b263dd17136cf1873dcb7 (shared signed shore and bank height); Infinigen boulder.py 34befafcf95230b0c8b1cf075ec11f84eb7dbbdf (rock volume, hull/remesh/secondary erosion), river_water.py f35f6f2c8538b7a47da1a9750b2f575ace62763a (transmission and IOR 1.33, geometric fine ripples); Jtfinlay shader 185b8d872910c73cb7f8732642c31e45779f098a (depth/shore intersection and foam); Poly-Haven/polyhavenassets README d141f66711919e958ed7ff8b02cdd23a21fb5fd3. New source candidates confirmed public asset pages: https://polyhaven.com/a/rock_face_01 , https://polyhaven.com/a/rock_face_02 , https://polyhaven.com/a/coastal_cliff_01 . Existing PXT06 ingest requests exact glTF/2k files+dependencies from official API, records provider size/MD5 and acquired SHA256. No claim source downloaded until source job passes. No new framework. Source receipt survives source failure.
Existing source archive pins: EM 17532155908, PXT06 16914061210, GV review 17536236672, exact botanical CI396 16603499414 (blend f9c744ddd6ec096740b8186b0ce62a242ede46071971f39387eb27a3e563b04d). M03 copies exact GV04 R2 PNG and cites retained GV04 blend 17535573678, no rerender or repack. Lotus/reed append exact BOT_R3 objects from pinned candidate library; EM11 bridge reused. Ground M families use EM02, rock scan masters and existing EM03. M01–02/M04–08 use distinct new volumetric geological bodies with source scan faces; M05 short portal only, M07 open natural arch, M08 inverted floating mass. No first-person interior. W01–03/06–08 share signed waterline field driving clipped water polygons, bed height, pigment, bank wetness and scatter exclusion. W04/05 use connected physical reach/height/lip parameters, vertical falling surfaces and basin foam. Material look is static Blender study, not proof of flowing animation or Godot Web performance. Two parallel M/W jobs share one acquired source artifact, reuse one mesh/material bank each, save one editable .blend per group before rendering, partial receipts/errors/images on actual failure; no per-family CI or independent file duplications. 1280x720 existing orthographic 31.3°/45°. No map, no gameplay, no new Studio, no merge main, NE01 R3 owner visual LOCK never loaded or changed; prior NE02/03/04/05 HOLD and all older locks remain until candidate evidence reviewed. Do not activate JX3D source study in canonical game; source permission still unresolved. Static review must not be interpreted as dynamic water proof.
