# Offline character motion | CP01–CP12

Start at the [Studio](README.md) and check the [art receipt](../../../docs/operations/luna/checkpoint/art.md) and [Q06](../../../docs/operations/luna/checkpoint/q06.md). The CA references describe techniques within CP. They neither unlock scope nor create a second Studio. Use the IDs in the router's character_motion packet. Always perform CA12. Preserve immutable masters and one writer per candidate.

## Responsibilities

The project director scopes the exact source, output and protected work. Preferred executor is GPT-6 via Codex where available. This registry routes instructions and does not select or invoke a provider. Record the actual executor and tools. Use one technical pass for CA01–07, one motion and interaction pass for CA08–11, then a fresh review of the rendered result for CA12. The same model can perform sequential passes. Never claim an independent review unless performed. Blender evaluates geometry and animation. FFmpeg only packages footage. The owner decides visual acceptance. Keep native integration, gameplay, Save, VFX HOLD and protected sources unchanged.

## CA01 Character anatomy

Measure shoulder, elbow, wrist, hip, knee and ankle in the mesh bind space from front and side. Record left and right lengths separately. Compare the bone pivot with the center of several mesh cross sections. If an ankle is displaced from its boot, correct the bind adapter before solving contact. Mirroring a posed, asymmetric master can shift one foot even with identical source rotations.

## CA02 Character topology

Build adjacency from mesh edges. Mask the working region below the joint and flood-fill again. A connected costume can contain disconnected legs below the waist. Inspect bounds, material and seam duplicates per region. Save the input hash and seed vertices. Stop on changed topology or unexpected group sizes. Reconcile coincident seam weights without welding the master.

## CA03 Rigging

Keep source, control and deform bones distinct. Save rest matrices before editing. For a two-link chain of lengths a and b, limit reach d to the open interval between |a−b| and a+b. Project the original knee into the plane perpendicular to the hip-to-ankle direction. Use distance (a²+d²−b²)/(2d) along that direction and the remaining perpendicular height to place the joint. Carry the previous pole through singularities and flag unreachable contacts. Bake and reload before review.

## CA04 Skinning

Classify skin, soles, trim, cuff and cloth by region. Remove stale influences on edited vertices and normalize the replacement set. Crossfade over measured joint bands using smoothstep. Use rigid foot weights below the ankle and isolate calf weights above. Check finite weights, unit sums, side leakage and seam divergence. Review bent knee and cuff as well as rest. A clean rest pose alone is insufficient.

## CA05 Corrective deformation

Compare the same camera at rest, half bend and maximum bend. Inspect volume and silhouette at shoulder, elbow and knee. Correct pivots and weights first. For remaining local collapse, create a derivative pose corrective and drive it with swing in parent space. Test zero influence at rest and return. Reject changes to master geometry, UV, packed textures or shader graph. Skip shape changes when outside scope.

## CA06 Retargeting

Record clip, source frame rate, target sampling times, axis basis, scale, root mode and rest matrices. In a common world basis apply source pose times inverse source rest to the aligned target rest. Convert back through the posed parent. Validate both primary axis and roll. Make quaternion signs continuous before interpolation. Compare effector positions, blade direction and arcs, not only total angular travel. Preserve the original swing when fixing lower-body contacts.

## CA07 Locomotion and support

Find candidate contacts by heel/toe height and horizontal velocity. Inspect source frames to distinguish pivot, plant, slide and deliberate in-place treadmill travel. Record explicit windows. Blend the target into support and out before swing. Check the evaluated sole centroid against its first support sample, minimum heel/toe height and knee continuity. Never lock the airborne leg. R7 windows are specific to this cut.

## CA08 Combat animation

Mark preparation, plant, acceleration, crossing and recovery on the source. Check pelvis lead, shoulder turn and blade speed using a time-aligned overlay or side-by-side render. Inspect the instant before and after contact. Preserve gameplay event times. If the source ends mid-combo label the excerpt and avoid synthetic recovery or loop smoothing.

## CA09 Weapon grip

Identify palm center, knuckle line, guard, hilt and blade tip independently. Store the socket in hand coordinates and test drift after reloading. Check the hilt against finger pads and thumb from two views. A zero socket residual proves only transform agreement. A grouped grasp remains provisional until the mesh actually encloses the handle without penetration or a broken wrist.

## CA10 Cloth and hair

Separate front, side and back panels from limbs. Attach trim to its parent panel. Drive waist from the pelvis and attenuate knee/ankle translation with delayed hem response. Check ground clearance separately from body intersections. For remaining penetration measure signed clearance against leg proxies, then adjust local panel constraints or bake collisions on a derivative. Inspect hair attachments at reversal. Do not label bone follow a physical simulation.

## CA11 Animation direction

Watch once at actual speed before using slow motion. Check readable silhouette, center of mass, direction of force, recoil and wrist alignment. Hold camera, lighting and scale constant between target versions. Change one variable at a time and retain a rollback point. Recheck the same timestamps. Preserve the approved character's appearance. Reject camera tricks, slowed playback as the only evidence, and global suppression of the strike.

## CA12 Motion QA

Verify source hashes and timebase. Reload the saved scene and compare evaluated positions to the bake. Record support windows, measurement units, vertex sets, frame counts and worst values. Decode the movie and inspect first, last, peak and worst frames. Include a normal-speed sequence and clearly marked slow replay. State what is untested, separate numerical checks from visual approval and keep private payloads outside Git. Rework severe intersections before expanding clips. Native Visual Sync and Godot evidence remain separate gates.


## JX direct sprite audition — 2026-12-24 ICT
Owner selected JX direct production, replacing the prior rig research route for this audition. Connector read exact upstream JX data df82d71e5ce0a507725b8798f3d4f9fd56ff08b7 and Rust 54c655d49d54796ba74f475a97c8f89cfc5b0d6c; rendered 10 male, 10 female, 10 boss and 10 beast static source candidates. Male body 015 / head and hair 012 / right weapon 019 selected provisionally (not an official named gear set). Five body layers plus native separate right-hand weapon; absent shoulder art not fabricated. Magic uses exact mapped RW_000_MG02. Four authored cardinal directions, 11 idle, 11 run, 14 attack, 12 cast, 8 hit, 11 die cels per direction; all 1,608 component cels decoded from upstream bytes in connector memory. No full-resolution atlas persistence in this environment. JX enemy059 attack source 15 cels demonstrated via reduced 32-color diagnostic GIF; not a production master.

Source-only exporter `jx_direct_native_export.py` verifies all 36 pinned source blobs, writes private 24-clip back-body/weapon/front-body RGBA atlases and manifest. Native world presentation adapter `jx_direct_preview_v1.gd` is disabled by default and in Web; only an explicitly selected male actor ID and local manifest enable it. No asset bytes committed to public TMB repository; third-party game art rights UNKNOWN, not cleared for redistribution/release. Local DNS and Godot unavailable, connector-only code write, exporter and Godot runtime NOT executed; no visual sync PASS, no master LOCK, no gameplay, Save, VFX or main merge. A private review invocation requires local authorized data and a new output directory outside Git; env TMB_JX_DIRECT_PREVIEW_DIR plus TMB_JX_PREVIEW_ACTOR_ID, existing real PvE capture. All existing fallback routes unchanged when preview is disabled.


## MU modular transfer — 24/12/2026 ICT (owner-scoped offline candidate)
Pinned OpenMU implementation 39bced3e44f2c1232501c71abf0b18d318d390ad: playerObject creates five body part objects with LinkParent=true, modelObject.ts assigns the parent player skeleton to their meshes and stops their independent animation groups. Player GLB is rig-only. Independent weapons use native bone sockets, not armor skin; right 33, left 42, back 47. Converter uses bone-local rigid vertex weights; client playback uses PlaySpeed * 25 * bakedKeyDt. Reuse validated ad2efb27 renderer. `mu_modular_swap.py` executes sets 47/52/54 on one player skeleton and uninterrupted action clock. Verify exact joint order/name/parent for source parts. `shared_skeleton_contract.py` runs on existing pinned BPCF01 male/female technical VRM sources, checks source inverse-bind matrices, joint order/rest hierarchy signatures, original normalized multi-bone skin weights and actual weighted vertex evaluation under isolated bend; no automatic fit, no Golden approval. Different bind signatures require profile-specific fit/weights and a verified semantic motion adapter, never direct substitution. CP04/06 integrate this contract; CP08 socket, CP09 motion, CP11 garment/hair collision, CP12 offline four-direction sprite remain existing gates. R4 beauty LOCK unchanged; no rig acceptance or approved Golden Male established; R11-R15 remain review. Do not apply rigid MU weights to soft skin/robe. No new Studio, gameplay, Save, runtime, asset redistribution/release or main merge. Actual render/audit receipt from existing MU review workflow required before technical claims.

Actual execution: CI [51540035595](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/51540035595) at 1ee832f6 SUCCESS, artifact 17749506455; ZIP SHA256 d895d3035920322453470e42ec235f4efb25280114bda881c9ffcfbe9d117c1b independently matched, CRC and full 405-frame 1280x720/30fps 13.5s movie decode PASS. Same source skeleton (61 joints), 284 source actions, three complete five-slot sets 47/52/54, six mid-action equipment changes over idle/run/attack; fixed camera, no skeleton or action reset on swap. CPU source renderer, not original client; low-resolution source texture unchanged. Existing BPCF technical VRM candidates: 54 humanoid roles each, male 91 and female 119 joints, up to 4 bone influences, one exact skin signature per candidate, different signatures across candidates; source LBS evaluation with a 25-degree local elbow rotation executed, no source mutation. Primitive report counts repeated shared accessors, not unique vertex counts or independent garment weights; don't sum them as model complexity. No actual Golden body/robe fit, collision, motion approval or new character asset. Current R4 static LOCK and single-owner R11-R15 repair lane preserved. Next dependency: one accepted anatomical/deformation profile per sex, then garment compatibility on that exact profile. Do not restart MU acquisition.


## TMB native modular transfer — R15 scoped source candidate, 24/12/2026
Actual R4 finalization ZIP recovered from private Drive (SHA256 4b29999b9ace36ecebd0b718c0fbcd07401650de85379bbece215a1de0bf9efd). R2 GLB restored from visible Library, SHA256 3c598f9119044777570ce9cd18ed28a3b33f28fdfc45db55046bf37c1ba61d00. Actual five-node static draw call audit and original-texture CPU renders: DrawCall_0908 hair 619 verts, 0914 head module 153, 0947 back weapon 292, 0979 fused body/clothing 3859, 0993 face 5633. Rendered original, back weapon hidden, head module hidden. Same camera, no source mutation. Head module off exposes incomplete hair; not approved alternative hairstyle. No skin or animation in R2. Separate original clothing pilot recovered, explicitly static/no body collision or rig, different base R1-08, REWORK. Existing W01-W06 weapon pack recovered but no approved fit on R15; no substitute grip. R4 LOCK unchanged. R15/R13/R14 private source packs unavailable from current Library/Drive (source code and receipts present but not exact geometry/MDD bytes); R16/R17 are baked sprite pages, no recovery of modular 3D. No fake render, no new rig or sprite export. `native_modular_slots.py` makes static scene-selection GLBs retaining original BIN, meshes and materials. `r15/modular_capture.py` is an opt-in private replay on exact R15 archive and original captured geometry for module equip/unequip, using same render and pose clock. It fails closed without source. Full alternate wardrobe/rig and actual video are OPEN, not established by visibility toggle. CP04/06 same bind signature and independent weighted garment required, CP08 authentic weapon grip, CP11 cloth review. Existing AS-CHAR38/40 and PvE renderer retained without live changes; do not activate R16/R17 or retrofit new game rig without approval. No ImageGen, new Studio, QA rerun, Save, main merge.
