# R16 · Kiếm Tu · PvE motion review

Owner review remains open. Parent R15 0c2381b8. Playback, sheets and camera runner at 2160aca9. Only the rendered motion pages were approved for publication. Keep source models, rigs, and private parent caches out of the repository.

## Reproduce

Use the R16 PvE Godot viewport workflow on the PR branch. The runner verifies pages.sha256 and imports the focused source tree with the project settings, required preload resources and PvE ground atlas. It records 1,465 poses at each of 100%, 180%, 240% through the actual SectIsometricWorldV1 actor draw path in Godot. The three recordings play side by side, left to right. Each panel is a separate 426×512 camera view. No synthetic zoom. The workflow requires the expected pose index at each draw, all 4,395 frames and a clean script log. Local validation used Godot 4.8 with llvmpipe and the same PR source and art. The CI job uses Godot 4.7.2.

The capture feeds a controlled MapBattleV2 snapshot and a scripted visual timeline to a single review actor. The factory uses its legacy R01 fallback because the optional pre-baked terrain pack is absent. Camera magnification above the gameplay limit is set only by the recorder. Combat AI, hit timings, travel abilities, Save v5, VFX holds and production identities remain unchanged. No approval, roster rollout or merge.

To exercise the adapter on an existing desktop PvE actor set TMB_R16_ACTOR to its exact battle ID and TMB_R16_ATLAS to the absolute sheets directory before launching Godot. Missing pages, unmatched actions and other actors fall through to the existing visual path. The renderer consumes the current action, direction, clock and available duration. There are no automatic gameplay triggers for mount, flight or meditation. The 16-action review uses explicit visual cues. Deployment needs authored direction variants, warmed texture pages, crowd testing and Web memory checks. The largest page is 3840×5120. A three-page cache still requires significant decoded texture memory. One review angle with horizontal mirroring does not validate weapon handedness in eight directions.

## Art direction and reuse

- At 100% identify the action from silhouette with effects off. Separate the raised palm from the chin, keep the blade behind the torso and leave open space between feet and robe edges. Test light and dark terrain.
- At 180% watch weight transfer, supporting foot, shoulder lead, blade contact and recovery. Use distinct anticipation and follow-through per school. Keep contact attached to the existing combat event. Do not stretch the impact uniformly when changing speed.
- At 240% inspect grip, shoulder, hem and mount clearance. Correct the shared rig or attachment first, then bake the outfit. Preserve a separate right-hand sword and flight platform. The free hand forms the seal. Cast no longer launches a loose blade.
- Preserve clip keys and phase markers across body types. Retarget lengths and grip axes per rig. Keep registration at the centerline and 32 pixels above the cell bottom for this profile. Use the same saddle reference for animal and rider. For each variant verify loops, dismount, landing and return to standing before expanding the roster.
- In this folder run python3 verify_motion.py /absolute/path/to/godot/src/presentation/p3/r16_motion.gd with Pillow. This reads frame counts directly from the player, checks transparent borders, rejects missing cels and confirms sheet padding. R16 passed all 1,465 cels with a minimum margin of three pixels on spin. These structural checks cannot approve acting.

For private regeneration run bash rebuild.sh in an isolated sibling of the completed R14 and R15 directories with the original R14 dependencies. The two revised poses are sampled again. Other clips reuse the R14 source caches with temporal filtering and R15 transitions. The retained reverse transitions and single-angle atlas should be reviewed before reuse on other body types.

## Receipt

[R16 viewport CI 51539155824](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/51539155824) passed on 2160aca9. Godot 4.7.2, no script or import errors. Artifact 17748608964, ZIP SHA256 71ad13037cd5ccb79594944777a956771ab83c23569691c3636597499fc009d4. Full MP4 decode passed, 1280×512, 30 fps, 1,465 synchronized frames. R16-PvE-Godot.mp4 SHA256 6f02b1b506e5209ae7562c32c958b5e55cb537ea9f9d8ab3b5f39bf8f7fccfc7. Library libfile_78db93b49c6481918e392a8d4221fb8a.

[General PR smoke 51539155825](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/51539155825) failed at check_lean_workflow_triggers.py on nine unrelated workflows missing manual triggers. No unrelated workflow edits or change to the validator.
