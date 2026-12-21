# THE LOST VILLAGE — CHARACTER REVERSE ENGINEERING

**Date:** 2026-12-21  
**Status:** RESEARCH COMPLETE / CHARACTER PRODUCTION HOLD  
**Scope:** Character art, modeling, face, hair, costume, materials, rigging and animation only. No map, environment, VFX or gameplay.

## 1. Executive conclusion

The Lost Village (山门与幻境) is a full-3D sect-management/cultivation game made with Unreal Engine. The developer publicly describes its rendering approach as **cartoon rendering** and says this direction was more familiar to the team from mobile development, easier to optimize and more economical for a small studio. The developer later confirmed that the original game was built on **Unreal Engine 4.26**.

The useful lesson is not "copy its proportions" or "make a photorealistic character". The useful lesson is a disciplined 3D stylized-character pipeline:

1. design sheet with a readable full-body silhouette and face/detail callouts;
2. a controllable base character appearance;
3. sculpted and art-directed face, hair and costume;
4. stylized/cartoon material response rather than expensive realism;
5. rigged 3D posing and animation for consistent motion;
6. fixed game camera, lighting and scale for final presentation.

**Important evidence boundary:** public pages, screenshots and concept images do not expose the actual Lost Village mesh topology, UV layout, texture sets, bone names/count, skin weights, blend-shape implementation, hair/cloth simulation, shader graph or animation clips. Those exact internals cannot honestly be claimed as reverse-engineered without an original model/project file. This document separates observed facts from transferable production recommendations.

## 2. Evidence inspected

### 2.1 Developer statement — cartoon rendering

In the 2025-02-20 interview with FunYoo Games CEO Peng Jing, the developer explicitly says The Lost Village uses cartoon rendering in Unreal. He explains that the team had mobile-game experience, found cartoon rendering easier to produce and optimize, and used this as a practical way to control development cost.

Source: https://www.sohu.com/a/861144970_204728 (paragraph around the question about UE5 and The Lost Village; lines 72–80 in the captured page).

### 2.2 Engine confirmation

The official Steam Community update dated 2026-08-28 says The Lost Village was originally developed using Unreal Engine 4.26 and describes the difficulties of upgrading across several major Unreal versions.

Source: https://steamcommunity.com/app/1963040/allnews/?l=english

### 2.3 Character appearance creation

The game's Bilibili Wiki was created by the official account on 2024-01-18. Its Character Creation page confirms that the player chooses the sect leader's appearance and name before starting the game.

Sources:
- https://wiki.biligame.com/thelostvillage/
- https://wiki.biligame.com/thelostvillage/角色创建

A gameplay character-creation screenshot found in Steam Community/image search shows a 3D character preview with face-shape choices and facial controls. This supports the conclusion that appearance is presented as a controllable system. It does **not** prove whether the implementation uses Blender-style shape keys, morph targets, mesh variants, texture swaps or a combination.

### 2.4 Character concept reference

A character design sheet surfaced in the game's Bilibili Wiki image index shows a full-body design, a face close-up and smaller hair/costume/material callouts. Treat this as a visual workflow reference; authorship of every individual uploaded image is not independently verified.

Reference image index: https://wiki.biligame.com/thelostvillage/

### 2.5 Gameplay video references

- https://www.youtube.com/watch?v=CncJt_SO62w — gameplay preview, 2024-11-02.
- https://www.bilibili.com/video/BV17M4y1Y7FQ/ — full playthrough series with disciple and illusion-realm footage.
- https://www.bilibili.com/video/BV1Fh4y1E7jj/ — female disciple cultivation and combat footage.

Use these to inspect in-game scale, idle stance, locomotion, attack readability and how characters sit inside the game camera. They are not technical evidence of the internal rig.

## 3. What is actually visible in the art

### 3.1 Proportion and silhouette

- The game reads as stylized 3D cultivation art, not pixel art and not photorealism.
- The character-creation preview and concept-sheet figure use a more adult/stylized proportion than TMB's locked Premium Mischievous Dark Chibi.
- The figure is designed as a complete costume silhouette: head/hair, shoulder line, sleeve mass, waist, lower garment and footwear remain distinct.
- Costume silhouette and hair shape carry identity before tiny ornaments are read.

**Transfer:** study silhouette hierarchy, clean body proportions, costume masses and face readability. Do not import the game's adult proportion into TMB automatically; the current TMB character-art lock remains in force unless the owner explicitly changes it.

### 3.2 Face and customization

The visible character-creation UI suggests a controlled appearance workflow rather than one fixed face image. The screen exposes multiple facial choices/controls. Exact underlying implementation is unknown.

**Transfer recommendation for Blender:** one sculpted master face plus a small, art-directed set of non-destructive Shape Keys for:
- eye aperture/size and depth;
- brow angle and brow height;
- nose bridge/height;
- mouth depth and corner angle;
- cheek/jaw/chin silhouette.

Keep eye geometry, iris/highlight, brows, eyelids and mouth material/texture as separate, reviewable components. Shape Keys are our proposed implementation, not a claim about The Lost Village internals. Avoid using a flat eye decal to hide incorrect eyelid/eye-socket geometry.

### 3.3 Hair

The visible concept references separate large hair masses and ornamental elements. The useful production principle is to design the hairstyle as a clear silhouette first, then add secondary locks and ornaments.

**Transfer recommendation:**
- scalp cap as the base;
- large clumps for bangs, side locks, rear mass and ponytail;
- ribbons, pins and ornaments as independent objects;
- only a few small strand cards where they materially improve the silhouette;
- secondary motion controls for long locks, but no uncontrolled hair simulation in the final sprite bake.

### 3.4 Costume

The design sheet uses distinct material and shape families: cloth, leather/armor-like pieces, straps, scarf/ribbon and ornaments. This is a design-level observation, not proof of the in-game mesh-object count.

**Transfer recommendation:** build costumes from authored modules with clear ownership:
- inner robe/body layer;
- outer robe and collar;
- left/right sleeves;
- waist sash/belt;
- lower robe/skirt or trousers;
- boots;
- shoulder/forearm guards;
- ornaments and sect-specific accessories.

Avoid a single monolithic costume mesh with one material when the item must be changed or animated independently. Model cloth thickness and overlapping layers intentionally; do not rely on texture alone to create every fold.

### 3.5 Materials and rendering

**Confirmed:** the developer calls the rendering approach cartoon rendering.  
**Not confirmed:** the exact shader node graph, ramp count, outline technique or texture-painting software.

**Transfer recommendation for Blender:**
- controlled diffuse-to-toon ramp with one principal light-to-shadow transition and a restrained secondary accent;
- painted base-color gradients and material breakup;
- separate roughness/metalness response for skin, hair, silk, leather, metal and jade;
- soft contact shadow and controlled rim light;
- no glossy plastic skin, noisy specular, excessive bloom or photographic skin pores;
- inspect the result under the actual TMB isometric camera, not only a beauty portrait camera.

The goal is consistent stylized shading and clear material separation, not an exact recreation of Unreal's proprietary material graph.

## 4. Transferable 3D production method

This is the proposed method to adapt into the existing TMB Character Studio workflow. It is a production specification, not a claim that the original game uses these exact internals.

### Stage 01 — Character design sheet

Create one identity sheet before modeling:
- front, 3/4 and side silhouette;
- face close-up and expression target;
- hair front/side/back;
- costume layer callouts;
- palette and material callouts;
- weapon silhouette and hand-grip reference.

Lock identity and silhouette before topology work. A beautiful poster is not a usable character master.

### Stage 02 — Base mesh and topology

- Begin from a clean stylized base mesh with known topology, not a random one-piece costume model.
- Sculpt the head/face and body proportions to the approved art direction.
- Retopologize deformation zones around eyes, mouth, shoulders, elbows, wrists, hips, knees and ankles.
- Keep facial loops suitable for expressions; keep sleeve/robe geometry suitable for arm movement.
- Check the model in front, side and 3/4 views before adding detail.
- Record actual mesh statistics and non-manifold/loose geometry; do not set arbitrary polygon targets before a render budget is measured.

### Stage 03 — Face system

- Sculpt real eyelids, eye sockets, nose bridge, nostrils, lips, jaw and chin.
- Separate eye geometry and eye material elements.
- Add controlled Shape Keys for the limited face controls listed above.
- Keep a neutral face as the identity master; expression variants are authored separately.
- Review clay and material renders at the target gameplay size and at face-closeup size.

### Stage 04 — Hair system

- Separate scalp, major hair clumps, ponytail/braid, ribbons and ornaments.
- Use layered geometry with deliberate overlap; avoid thin floating spikes and excessive strand count.
- Define secondary-motion pivots for long locks. Keep those pivots independent from the face and weapon.
- Inspect front, 3/4, side and back silhouette against both light and dark backgrounds.

### Stage 05 — Costume and equipment

- Keep body, hair, costume modules and weapon as identifiable objects in the editable source.
- Use material slots or material IDs for cloth, leather, metal, jade, skin and hair.
- Ensure garment intersections are deliberate and hidden surfaces do not produce gaps during motion.
- Keep the jian/weapon as a separate object with a stable grip origin and longitudinal axis.
- The hand/weapon occlusion order must be reviewed per pose; do not bend or non-uniformly scale a rigid blade to fit a frame.

### Stage 06 — Stylized material lookdev

Create one reusable TMB toon material family in the existing Blender workflow:
- skin;
- hair;
- silk/cloth;
- leather;
- metal;
- jade/gem.

Preserve a consistent light direction and shadow language across the character. The exact Lost Village shader is not public; this is the implementation we should test, not an asserted copy.

### Stage 07 — Offline rig and animation authoring

For this explicitly requested reverse-engineering study, rigging is treated as a **Blender-only authoring technique**:
- a clean humanoid deform skeleton;
- stable pelvis/root and spine chain;
- shoulder, upper/lower arm, wrist and finger/grip controls;
- thigh, calf, ankle and foot controls;
- optional twist bones where sleeves/forearms need them;
- a small number of secondary controls for long hair and loose costume pieces;
- facial Shape Keys for expressions.

Pose tests must check shoulder deformation, elbow volume, wrist/hand grip, hip/knee bends, ankle/foot contact, sleeve penetration and hair/costume clipping. The rig is used to author poses and render cels. It does not imply a Godot runtime rig.

### Stage 08 — Animation authoring

Use pose-to-pose animation with explicit:
- anticipation;
- action/contact;
- follow-through;
- recovery.

Preserve the body's centre of mass, planted foot and ground root. Weapon motion must remain rigid and readable. Hair and cloth follow the body with controlled delay; they must not obscure the face or hand/weapon contact. Begin with one action and one direction only; expand after the motion reads at gameplay scale.

### Stage 09 — Render and handoff to Godot

- Fixed camera matched to TMB's isometric presentation.
- Fixed character scale and ground root across every frame; no per-frame bounding-box autoscale.
- Transparent RGBA output with clean fractional alpha.
- Separate body, weapon and shadow outputs when the existing weapon-swap contract requires independent rendering.
- Per-frame metadata: action, direction, duration, root/foot contact, weapon grip/pivot and occlusion order.
- Import and review through the existing R4/V3 Character Studio; keep Godot 4.7.2 as the runtime.
- The final game remains frame-by-frame 2D sprite animation. Blender's armature is an offline authoring aid only.

## 5. What the previous BPCF01 work actually achieved

The previous BPCF01 workflow was **source import, audit and render**, not a character-production factory. The script explicitly avoids topology/UV/armature mutation and does not author new geometry, costume or weapon separation.

Exact evidence from CI50521551577 and its artifacts:

| Candidate | Observed structure | Visual/production disposition |
|---|---|---|
| VRoid female base | 3 mesh objects, 14 materials, 25 textures, 1 armature, 119 vertex groups, 0 animation clips | Useful as a technical example of separated face/body/hair and skin weights; visual identity (anime/cat-ear) is not TMB's approved art direction. |
| VRoid male base | Imported VRM technical base; retain its source receipt for exact details | Not a Lost Village model and not an approved visual master. |
| Mint female Hanfu | 1 mesh, 1 material, 3 textures, no armature, no animation | Static costume reference only; not modular or animation-ready as delivered. |
| Mint male Wuxia | 1 mesh, 1 material, 3 textures, no armature, no animation; weapon baked into the mesh | Static costume reference only; cannot satisfy independent weapon replacement as delivered. |

All four source imports reached technical render completion in CI50521551577, but the receipts explicitly remain RENDERED_PENDING_VISUAL, weapon_separated=false, new_costume_authored=false, master_approved=false and runtime_activation=false.

The earlier CI50520239007 failure was an OpenImageDenoiser build limitation, not evidence of a malformed face mesh. That failure was addressed by the later render configuration. Do not rerun the old audition or treat its renders as approved masters.

### BPCF01 conclusion

The prior attempt failed to produce a good character because it did not actually create one:
- the VRoid source supplied a pre-existing anime identity and a technical rig, not a custom TMB face;
- the Mint costume models were static one-mesh references without rigging or separate weapons;
- the review script measured and rendered source assets but did not sculpt, retopologize, create facial forms, author costume layers or animate.

Do not continue iterating these four sources as if they were the Lost Village pipeline.

## 6. TMB-specific transfer and boundaries

### Preserve

- Current Art Bible's owner-approved **Premium Mischievous Dark Chibi** identity and AS48 approved appearance.
- Existing 24 AS-CHAR originals and live bindings.
- Existing Character Studio R4 + V3 review workflow.
- Existing Weapon Library / V9.3 source and socket evidence.
- Godot 4.7.2, Web, 1280×720 and frame-by-frame runtime delivery.
- Existing Save, gameplay, economy and VFX LOCK/HOLDs.

### Adapt

- Use Lost Village's concept-to-3D discipline, cartoon material approach and appearance-control thinking.
- Apply those techniques to the current TMB Chibi identity; do not copy Lost Village's more adult character proportions without a separate art-direction decision.
- Use a Blender-only authoring rig to generate consistent poses and frame-by-frame renders.
- Keep weapons separate in the editable Blender source and preserve the existing V9.3 review path; no runtime weapon-system change is implied.

### Do not do

- Do not claim the original game's exact mesh, UV, rig or shader has been recovered.
- Do not use a random VRoid or one-piece static GLB as the final master.
- Do not use MakeHuman/MPFB as a substitute for a deliberate stylized face sculpt.
- Do not create a new Studio.
- Do not switch Godot runtime to 3D or add a runtime rig.
- Do not replace AS48/AS49 or unfreeze the remaining 22 characters under this research packet.
- Do not work on map, VFX, gameplay or Save in this packet.

## 7. Q06 status and next gate

Q06 remains **CHARACTER DEVELOPMENT FROZEN / LIVE VISUAL ACCEPTANCE OPEN**. The owner has now authorized this bounded reverse-engineering research and method-transfer specification only. It does not reopen character production, Character Studio code development, standalone character capture/CI, runtime integration or the remaining 22 character IDs.

A separate explicit owner selection is required before one isolated Blender character pilot, rig/animation authoring, new character capture or Character Studio implementation begins.

## 8. Sources

1. FunYoo Games CEO interview, 2025-02-20: https://www.sohu.com/a/861144970_204728
2. Official Steam Community updates, including UE4.26 engine confirmation: https://steamcommunity.com/app/1963040/allnews/?l=english
3. Bilibili Wiki created by the official account: https://wiki.biligame.com/thelostvillage/
4. Character Creation wiki page: https://wiki.biligame.com/thelostvillage/角色创建
5. Gameplay preview: https://www.youtube.com/watch?v=CncJt_SO62w
6. Full gameplay series: https://www.bilibili.com/video/BV17M4y1Y7FQ/
7. Female disciple cultivation/combat: https://www.bilibili.com/video/BV1Fh4y1E7jj/
