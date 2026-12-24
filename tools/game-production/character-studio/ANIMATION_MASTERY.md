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
