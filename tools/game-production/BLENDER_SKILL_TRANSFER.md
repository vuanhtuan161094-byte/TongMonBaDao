# Blender production skill transfer — 2026-12-25 ICT

Owner C: upgrade the shared Blender authoring toolchain and capability selection across the existing factories. This is an additive offline-authoring route, not a new Studio, product renderer, rig runtime, gameplay, Save, or owner art approval. Keep all historical source masters and 4.5.3 reproduction binaries. No automatic third-party installer, MCP bridge, generated geometry substitution, bulk conversion or asset publication.

## Execution and version authority

- Candidate target: Blender 5.3.1 Linux x64 (official Blender stable build branch, not 5.4 alpha). The prior 5.3.0 installer pin is not proof of a successful run. Use the official release archive and its matching upstream SHA-256. Fail closed on unavailable or mismatching bytes. Install alongside prior versions; activate the local bin symlink only after exact version and background bpy checks. For historical jobs select their exact old executable, never reopen and save a LOCK master in a newer format.
- Recovered historical toolchain: CI 51282805245 artifact 17640597516, Blender 4.5.3 build 67807e1800cc. Four chunks and complete archive verified in the previous recovery. Removing LD_PRELOAD for Blender execution fixed the local startup conflict; do not unset unrelated environment variables. It is a rollback tool, not the new target.
- New candidate runner uses the existing game-production-toolchain workflow, a single explicit [blender-candidate] push marker, and the same installer used by art/all profile. The emitted version, checksum, render and recoverable archive are technical evidence only. Do not claim 5.3.1 PASS before inspecting the actual run.
- Explicit headless executable, factory startup, disable autoexec, python-exit-code 1. Work on derivative copies outside Git; use one matching specialist and the existing Harness. Use no MCP unless the selected runtime has an authenticated compatible bridge; direct bpy is the default. Do not use context-sensitive brush operators headless or pretend an absent GUI ran.

## Factory capability routing

| Existing owner lane | Existing specialist authority | Skill Router discovery IDs | Actual application |
|---|---|---|---|
| Character Studio / Character Creation | CP01–CP03 / Beauty First | blender_character, blender_lookdev | Preserve selected artist geometry and UV; correct skin/hair/cloth materials; matching front/three-quarter/back/detail renders before lock |
| Rig / Animation Library | CP04–CP12, CA01–CA12 | blender_motion, blender_core | Verify neutral rest, actual skeletal axes, source weights, isolated bends, contact and grip; preserve corrected silhouette; bake approved offline frames |
| VFX Art Director | P0–P6 / VFX Handbook | blender_vfx, blender_lookdev | Hero mesh, material, transparent core/edge, layered emission and temporal effects; actual rendered alpha and motion, no HOLD activation |
| World Factory | Existing world-art skill and Golden art methods | blender_world, blender_lookdev | Reuse locked texture/art/geometry; use geometry nodes only for a demonstrated environmental need; bake actual source map layers |
| Weapon Factory | Existing independent weapon/asset contract | blender_weapon, blender_lookdev | Real prop mesh, normals, roughness/metal and blade silhouette; separate attachment pivot, game-scale review |
| Creature Factory | Existing monster art production skill | blender_creature, blender_motion | Preserve source rig, correct creature-specific articulation and actual movement; don't transplant human joints by name |
| Shared export/toolchain | Existing asset gate / game-production-toolchain | blender_core | Readable input, verified executable, source-copy writes, render and import parity; no automatic Godot integration |

Use `node tools/luna/tmb_skill_router.cjs --expected-head <live-sha> --discover <capability-id>` for bounded public discovery only. Skills and upstream scripts are candidate references, not automatically executable. The eight upstream pins below are immutable. Check the exact SKILL.md blob, per-file license, script/dependencies and scope before selectively using a script. No arbitrary network installs or private asset/task disclosure. Use original TMB adapter logic; no upstream code vendored in this commit. For JX3-R4-08 use selected exact original, not an earlier rejected female or a generated substitute. First production pilot on 5.3.1 only after binary execution verified.

## Reviewed source registry

| ID | Upstream | Commit | License disposition |
|---|---|---|---|
| core | [EL4CTEO/blender-skills](https://github.com/EL4CTEO/blender-skills/tree/04fbfe6f4e93a9c9df623144e4ba64e43645a58b) | 04fbfe6f4e93a9c9df623144e4ba64e43645a58b | MIT root license observed; per-file check before execution |
| astra | [icesixgod/awesome-astra-blender-characters](https://github.com/icesixgod/awesome-astra-blender-characters/tree/2b54222f8d39db7ba7ae7444d6fec985be7ad5b1) | 2b54222f8d39db7ba7ae7444d6fec985be7ad5b1 | MIT for inspected character-workflow skill |
| cc | [RobLe3/cc-blender-skill](https://github.com/RobLe3/cc-blender-skill/tree/a2634b588e80265e796aa53f8ab178d75105c2af) | a2634b588e80265e796aa53f8ab178d75105c2af | MIT root license observed; per-file check before execution |
| expert | [edemaistre/blender-expert-skills](https://github.com/edemaistre/blender-expert-skills/tree/2c03822b33152cebe2f8fce2dded39de4ad8265c) | 2c03822b33152cebe2f8fce2dded39de4ad8265c | License unverified; reference only |
| art | [digitalkeed/blender-agent-skills](https://github.com/digitalkeed/blender-agent-skills/tree/98ce7f7d4d5b9eea79782736cf08e671e0a7e87c) | 98ce7f7d4d5b9eea79782736cf08e671e0a7e87c | MIT root license observed; per-file check before execution |
| ai | [proyecto26/blender-ai-plugin](https://github.com/proyecto26/blender-ai-plugin/tree/2075bdaec0cf5e788dc2be07b5f1d6c1b8e054be) | 2075bdaec0cf5e788dc2be07b5f1d6c1b8e054be | MIT root license observed; per-file check before execution |
| nodes | [ra100/blender-claude-plugin](https://github.com/ra100/blender-claude-plugin/tree/78e9151fdc9e01ce37f1d16a9b677c3047411885) | 78e9151fdc9e01ce37f1d16a9b677c3047411885 | MIT root license observed; per-file check before execution |
| script | [MartinRapcan/blender-claude-skill](https://github.com/MartinRapcan/blender-claude-skill/tree/ae55304ca63c67cc6bce5c8ad447f8af8dc0e455) | ae55304ca63c67cc6bce5c8ad447f8af8dc0e455 | MIT root license observed; per-file check before execution |

Source review: EL4CTEO core SKILL blob 0d99440c63fe3576fbdc44cd152846c3c56c9c1a and headless runner blob 167f24be1425ae96f0bddd0cd532b4ceb1f09395. Astra character workflow blob 2a61c00be33a74f0c0952bd0c4c96f01622c4017; preserve exact character, compare real views, no mandatory ImageGen. RobLe3 README blob eb03cf8b0b40814522389ae9e3868236f169104d; reference alignment and bounded repair, not automatic success. Digitalkeed README 71a0b618aa46554d18232f7293a3f2b35fc7a111; build-to-review loop. Proyecto26 README 90617dd8e04f125de9749512824cb7128f309355; route by specialty, no plugin auto-install. ra100 README 1497563bde85b409b65703937b22e4565b37aebe; node/physics references, API verification required. MartinRapcan README 0ea1d68699a0467cbf6e6d9a0362c287a92c56a6; fail-loud headless, explicit operator context, actual image review. Expert SKILL blob 42f663b2788f957477c466d9bcee7e464469bdcf; license not established, do not copy or execute.

No claim of upstream script validation, artistic improvement, new native release or completed private master until evidence exists. Drive masters remain private. Roll back by selecting exact previous executable/source revision, not overwriting accepted assets. Normal Git revert only, no force/main merge.
