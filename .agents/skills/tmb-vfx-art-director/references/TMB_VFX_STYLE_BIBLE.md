# Tông Môn Bá Đạo — Visual Quality & Light Language V1

## Owner's confirmed design decisions
- Owner likes procedural **sét** and **rắn ánh sáng V9** because moving light feels alive.
- Reject V9–V17 sword work when it looks like stiff geometric shapes, identical glowing sticks, physical steel blades or overlapping UI circles. Green CI is NOT art approval.
- Use provided classic-Võ-Lâm screenshot as visual direction: many **unequal** blue-white tapered streaks orbit around a character; white-hot thin core + soft blue-violet falloff + misty ground ring. Actor remains readable in center; no constant opaque blue disk. A screenshot shows appearance, not production technique or actual movement frame timing.
- Gold standard: **light defines the silhouette, rather than painting a shape blue and applying glow**. Test at 1× gameplay scale, not oversized preview.

## Aesthetic grammar by family
| Family | Physical silhouette | Light signature | Motion | Contact | Reject |
| --- | --- | --- | --- | --- | --- |
| Kiếm khí | none/energy only | pointed white-core azure haze, narrow tapered light | accelerates, bends gently, clear lead/trail | brief razor-cut + fragments | metallic hilt/guard, flat triangle, repeated ellipses |
| Phi kiếm thực thể | real sword | lit edge, fin and thin tail, steel stays shaded | coherent orientation and arrival | point piercing / cut by actual event | all-blend-add washes metal into white |
| Kiếm trận | no need for steel | orbiting unequal long/short luminous needles | multiple rings, slight phase/velocity differences | inward collapse only after actual trigger | 12 uniform spokes or solid donut |
| Lôi | energy branch | bright core with cyan/violet aurora | restless fractal forks, quick fade | localized lightning flash | static zigzag ladder |
| Cổ độc | serpentine energy | jade + violet moving core | 2–3 twisted wave lanes with distinct moving head | bite flicker, quiet status mark | blob snake PNG, fake DoT |
| Độc châm | sharp micro-line | dark violet + toxic small bright tip | ultrafast straight/fan | single puncture | fake poison on damage-only skill |
| Dược độc | lotus / jade air | gentle green-white wave | rising/wrapping | heal/cleanse only when real | violent damage burst on heal |
| Hỏa | optional smoke/flame tongues | yellow-white inner fire, orange-red gradient | turbulent rising and shedding ember | localized burst/scorch | one flat orange circle |
| Băng | physical crystal | icy highlighted edges, pale fog | grow then shatter | sharp crack + fading mist | glow-only when ice must crystallize |
| Thủy | fluid | cyan light crests / layered alpha | unequal overlapping ripples & swirls | directional droplets | uniform blue rings |
| Phong | air shear | thin white/teal outer rim | angular-curved, asymmetric moving wake | brief sweeping cut | a stationary outline |
| Phù/Trận | original glyphs & lines | fine strokes + joint glows | staged line-appearance/activation | event-bound discharge | commercial copied JX glyph |
| Hộ thể | thin aura | faint always-on edge, hotspot at blocked hit | restrained stable | only a real guard proc | opaque permanent globe obscuring player |
| Triệu hồi | original formation | portal opening light + brief motes | ring opens, actor appears, ring dissolves | no extra fake hit | visual actor counted as gameplay spawn |

## Five stages — one consistent choreography
A. **Tụ khí**: a few light strands gather near hand/weapon or ritual source, minimal alpha; actor remains visible.
B. **Xuất chiêu**: short high-energy emission and meaningful change in acceleration; energy scale stays connected to caster.
C. **Phi hành/duy trì**: clear head/axis, living wake, nonuniform bends/brightness; group spell has compositional hierarchy.
D. **Va chạm thật**: a *single localized sharp peak* only on confirmed target/hit/status event; no fake additional contacts and no crossing through chest of monster.
E. **Tan biến**: tip shortens/erodes, halo softly fades, debris sparse; no static white line left over.

## Layer implementation in Godot 4.7.2 GL Compatibility
- Light core: thin continuous high-value gradient, tapered to sharp point.
- Mid energy field: colored soft falloff, aligned to same spine, separate from real body material.
- Outer halo: smooth distance-based alpha fade, not multiple fully opaque hard-edge geometric pieces.
- Trail: follows real path history, high energy near tip and low near tail; avoid identical shifted copies.
- Ground atmosphere: gentle ellipse oriented with terrain/caster footing; transparent center and no fake AoE.
- Material-specific geometry for literal sword/ice/rock, otherwise favor original shader/ribbon/particle light. Optional authored sprites are fine with rights + production QA; do not claim JX uses no textures.
- Fixed LOD budgets, event-driven lifetime, deterministic replay; no unnecessary Forward+ HDR bloom dependency.

## Project status and reference doc

a) `docs/operations/VFX18_JX_SOURCEA_LIGHT_LANGUAGE_RESEARCH_20261113.md` — full owner-style audit.
b) `godot/labs/combat_lab/combat_lab_v9_energy_fx.gd` — serpentine energy technique praised by owner.
c) `godot/labs/combat_lab/combat_lab_v14_sword_fx.gd` — physical metal-like blade (not the sword-qi target).
d) `godot/labs/combat_lab/research01/` and `research02/` — prior rejected/awaiting approval baseline and Godot evidence.

These are working references, not permission to edit game runtime. Read live GitHub HEAD and latest owner comments before acting.

## 2026-12-14 — Owner-selected moving-energy reference standard (four videos)

**Scope:** Owner supplied four videos, selected C (research all four, apply to F01, existing LOCKs, at most 100 existing vidIQ credits, no purchase), then explicitly requested durable preservation as the VFX reference standard. This is the common art benchmark for future VFX, not blanket production approval or a replacement Studio/SOP. F01 is the first validation skill; do not propagate an unapproved F01 candidate to the other skills. Skill-specific motifs, approved original assets, source-first G3, no rig, G3.5–G8, gameplay receipts, production/PvE HOLD, ONE GAME, Save v5 and Web GL Compatibility remain binding. 3D may be used as an offline authoring technique for original RGBA frames/energy meshes; this does NOT authorize changing the game to 3D, skeletal rigs, an engine migration or a new pipeline. Pixel/painted stylistic rules still apply where appropriate to the specific family; use this reference to improve motion and material, not to force every spell to look the same.

### A. Evidence register (VIDIQ_REPORTED_VISUAL — not directly inspected source frames)
All four original owner-supplied URLs resolved. Titles and timestamp observations below come from completed vidIQ video-watch reports; source videos/frames and actual shader graphs, mesh topology, emitter counts, blends, implementation code and rights were not independently inspected. Timestamp ranges are approximate report intervals, not exact frame timings or confirmed runtime contracts. Do not label them VERIFIED_SOURCE or independently OBSERVED_FRAME. External work is for study only, no copying or importing commercial assets. Use original TMB art and independently implement transferable methods.

| Ref | Source | Reported visible observations and learning points |
| --- | --- | --- |
| V01 | [Marimo — Unity Game Effect Portfolio 2023 (1:01)](https://www.youtube.com/watch?v=AZiuNvRrM3E) | 00:00–03 crimson ground burst, expanding ring/debris; 00:06–08 blue sphere with orbital circles and bright core, inward convergence; 00:09–11 ground rune and rising debris; 00:13–15 emerald crescent slash following weapon, separate green hit burst; 00:17–21 fire eruption, core/smoke/embers; 00:25–27 purple spin and overlapping arcs; 00:30–33 golden diagonal fan of successive sharp slashes (key F01 reference); 00:35–37 icy crystal cluster; 00:43–45 pink expanding distorted-edge nova; 00:47–52 different elemental overlays surrounding sword silhouettes. |
| V02 | [CosmicGalaxyEnt.Studio — V1 Pack Combat VFX, FAB (4:16)](https://www.youtube.com/watch?v=gW6DFSq_wSo) | 00:01–05 expanding ring; 00:08–11 translucent nested cyan-green sphere and core; 00:13–16 directional ground fissure/debris; 00:20–35 radial burst/smoke; 00:36–45 violet pulse and branching lightning; 00:50–56 hollow helical vortex with counter-motion; 01:00–12 high-speed elongated core and turbulent wake; 01:21–30 sharp crystalline shatter; 01:34–40 rising pillar, shockwave and debris; 01:50–59 spiral fire sphere; 02:04–14 elongated dark fissure; 02:20–31 clean tapered beam with low clutter; 02:34–47 opposite vortex rotation; 03:12–27 eruption and glowing surface cracks; 03:30–34 wide crescent slash with residual trail. Empty gray showcase floor; no actor/map occlusion or gameplay proof. |
| V03 | [VinFX — Unity VFX Portfolio: Katana Slash (0:07)](https://www.youtube.com/watch?v=YQyVmq44fkA) | 00:00–01 wind-up, red energy around weapon and dash; 00:01–03 intersecting sharp diagonal red slashes, bright white core, embers and brief apparent shockwave; 00:03–06 recovery, trailing residue and dissolution. Key reference for anticipation, coherent weapon/energy movement, energetic cut silhouette and decay. Do NOT copy dash or add a second gameplay hit to F01 Human. |
| V04 | [뚜꾸리 — Unreal Effect Portfolio (1:49)](https://www.youtube.com/watch?v=ecKkWdYihCM) | 00:06–08 ground telegraph/spawn; 00:08–10 converging purple sphere at hand; 00:11–13 bright-core beam and ring; 00:18–21 radial contact with ground mark/debris; 00:31–34 jagged violet sword arc; 00:37–43 layered vertical pillar; 00:43–45 dissipating smoke; 01:01–03 white vertical telegraph; 01:21–26 dual orange-red arcs, bright leading edge and transparent smoky tail; 01:35–37 slam and glowing fissure; 01:40–43 curling sweep and ground ring. 3D rendering look, not proof of source engine internals. |

Research receipts: 4/4 completed written moving-image analyses, metadata identified all four; 55 credits charged in final research turn (5 metadata + 25 each V02/V04; V01/V03 reused completed reports at 0 polling charge); reported balance 45, no credit purchase. Prior public retrieval CI [49194068737](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/49194068737) failed to retrieve frames. No third-party media copied into repo. Any future direct source inspection must keep this evidence distinction.

### B. Transferable quality standard (applies across schools; original designs)
1. **Energy shape first.** Build a recognizable moving, tapered, asymmetric volume/surface with one main silhouette, not a generic thin line, filled polygon, rigid glowing stick, opaque disk or collection of equally bright particles. A summoned literal sword and its emitted sword qi remain distinct but compositionally coherent; preserve owner-approved weapon identity.
2. **Material hierarchy.** Separate small white-hot/local edge or core, semitransparent colored body, soft irregular outer field, and sparse debris. Maintain contrast on dark and bright maps; use MIX/alpha body and restrained local ADD rather than additive wash over the entire effect. Keep true alpha, original master and visible internal negative space; depict energy, not opaque metal or plastic.
3. **Flow, erosion and depth.** Use original authored RGBA poses/flipbook or dynamic mesh surface with scrolling/turbulent texture, directional gradient, tapered tips, different speeds across layers, front/back ordering and coherent foreshortening. Erode along the path, do not just fade the whole rectangle. Offline 3D render or 2D equivalent are candidate techniques, not facts about source videos. No skeletal rig; use existing authored frame-by-frame actor and socket contract.
4. **Intentional choreography.** Telegraph/anticipation → gather into hand/blade/ritual → accelerated release with clear leading edge and tail lag → localized contact peak → directional secondary response → decay. Negative space and restrained pre-cast leave the actor visible; distinguish tiers by shape, motion and climax, not only recolor or enlarged particle count.
5. **Coherent attachment.** Weapon, actor pose, energy edge and path history share the appropriate transform/pivot. The trail is generated from swept blade motion or authored corresponding poses, not a detached offset. Compress/extend visual energy to communicate acceleration. Every contact/status visual is bound to the proper event; lab synthetic receipts are not gameplay evidence.
6. **Directed impact.** Cut: short sharp contact plus wave and fragments following cut axis. Plunge: concentrated downward contact followed by radial expansion and upward-moving residual shards. Ground marks/dust/decals visual-only, never a new damage region. On misses do not play target-contact FX or invent hits. Brief distortion optional only if it improves legibility and Web measured cost permits; no full-screen blur/whiteout spam.
7. **Element identity.** Kim: ivory/white-hot edge, warm gold body, selective silver/gold sharp fragments, hard directional cutting/crystalline breakup (not primarily lightning). Hỏa: hot core, curling flame, embers. Thủy: translucent fluid layered crests. Other schools retain their canonical own motifs. Separate material, silhouette, motion and contact language rather than recolor alone.
8. **Performance and scale.** Source/QA at actual 1×, secondary 180%/240% views; test bright/dark ground, actor readability, target motion, contact/miss, crowd LOD, overdraw, texture budget and GL Compatibility/Web. Encoded 60 FPS is not measured gameplay FPS. Keep deterministic bounded visual lifetime; no gratuitous new 3D runtime/Forward+ dependency.

### C. F01 application — next candidate, not owner visual acceptance
R2 evidence at [5dcf97c8](https://github.com/vuanhtuan161094-byte/TongMonBaDao/commit/5dcf97c8), archive `F01_Kim_Mach_R2_Source.zip` SHA256 6e26aa3b8fb2ed5674990ccd9325f246114ff04b20e3639435be228a4d8f0647. R3 local candidate retained for comparison (`F01_Kim_Mach_R3_Source_Candidate.zip`, `F01_R3_Godot_Runtime_Evidence.zip` from conversation; not verified as repository source). Prior local R3 review: 3 isolated clips, 636 encoded frames, 1280x720/60, 240%; no final art acceptance, full directions, Web perf or live PvE validation. Preserve R2/R3 history, original approved spirit sword shape, AS48/Jian/socket and receipt interface. Do not reuse R3 as art master. [Godot 4.7.2 engine recovery CI SUCCESS](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/49193039390), pinned workflow at b4563862; engine capability distinct from F01 source/art proof.

**Proposed next production batch: F01-R4 VOLUMETRIC ENERGY MASTER (Human first).** No additional research or purchase prerequisite. First make one independent high-quality original energy-cut master/animated poses using Blender offline if useful or equivalent 2D authored source + Godot mesh/shader. Prove its silhouette/material/acceleration/impact in Godot before multiplying to Immortal/Divine. Rebuild formation, convergence, moving body, trail and impact; no cosmetic patch on thin R3. Human: one readable broad cut, real socket-aligned pose, visible anticipation, crisp directed contact and clean recovery. Immortal: three distinct cuts joined by coherent visual flow; Divine: four cuts then one climactic downward plunge into circular area. Long strips chop, terminal circle stabs. No new damage, CC, cast rules, targets, attack count or skill progression. Existing canonical combat authority is post-reset; below are visual fixture pins only, not newly approved mechanical values:
- Review-only cadence 0.7/1.5/2.6 seconds (42/90/156 frames at 60); release frames [18], [18,44,70], [18,44,70,100,133]. Locked prior fixture releases [12], [12,27,42], [12,27,42,57,72], ends 30/60/90. Keep clocks separate.
- Preserve existing visual fixture reach 2.6/3.5/5 cells, strip width 1/1.2/1.6, cross +/-30 degrees, transverse length 3.6, terminal radius 1.4. No gameplay adoption of review timings or fixture geometry.
- G3 inspect genuinely changing original RGBA poses and layer breakdown at 1×. G3.5 three genuine Godot images (charge/peak/contact) on moving target, early stop if source/semantic/contrast fails. G4/G5 continuous real Godot 1280x720 movie at 1× and 240%, compare R2/R3 at same camera, check all phases (>=12 checkpoints where applicable), eight directional fixtures and miss/mixed/multi when advancing; distinguish genuine body direction coverage from front/mirror. Use existing Art-First V4 and QA rubric (core criteria >=4/5 as internal goal, owner still decides); no full-game activation. Measure Web impact/LOD later before any authorized integration.
- Do not move to the other nine Sword VFX until this reference master and F01 are owner-approved; review each other skill independently, don't duplicate its silhouette.

**Status at record:** REFERENCE_RESEARCH_SAVED; F01-R4 source and native proof NOT EXECUTED; F01 remains ART_REWORK_REQUIRED / OWNER_VISUAL_PENDING, production/PvE HOLD. This is a documentation-only preservation batch.
