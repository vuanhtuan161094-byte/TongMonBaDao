
## Owner update 2026-12-02 — Pixel Fantasy Xianxia, skill collection and school identity
Owner requests redesign of all skill families with cultivation-novel inspiration, recognizable school/branch style and collectible inheritance. **New VFX authoring direction is Pixel Fantasy**, not a conversion of existing 24 AS-CHAR actors or approved legacy VFX. Read the exact canonical ID and `godot/data/presentation/pixel_fantasy_skill_atlas_v1.json` through `tools/vfx/studio_v2/pixel_fantasy.py`. 36 branch identities, 420 families and 2,196 nodes are a design/production index, not art or runtime PASS. Start with 204 Human cast masters; no casts for passive/innate without receipts. Preserve real gameplay, cooldown, damage, source/unlock authority, parent lineage and SaveService; proposed inheritance names and sources remain authoring-only until reviewed. New mastery: original RGBA pixel clusters, nearest VFX sampling at intended scale, restrained soft secondary light, independent poses, receipt-driven motion, distinguish branch silhouette without relying solely on hue. Do not pixelate existing approved art as a shortcut. Use VFX Studio for brief, source import, layer/atlas output and Godot factory integration; art-first and owner gates remain binding. Keep PvE HOLD until actual visual approval and separate live integration authorization. No rig, no Codex Cloud, no merge.

> **OWNER FINAL ART-FIRST LOCK · 19/11/2026 — ALL VFX SCHOOLS.** Follow [root AGENTS.md](../../AGENTS.md), the existing mandatory Production System V4 and [cross-school §12](../../docs/operations/TMB_VFX_CROSS_SCHOOL_LESSONS_AND_EFFICIENT_WORKFLOW_20261118.md#12-owner-final-vfx-lock--19112026-all-vfx-chats). **G3 art source visually FAIL = STOP before Godot/CI**; create real high-quality illustrated RGBA masters and changing frame-by-frame poses, inspect on actual 1× dark/light motif scale with `tools/vfx/prepare_g3_source_review.py` (source-only, not native). Bézier ribbon/poster fragments are not equivalent to authored hero art. Then native 3-phase moving-target proof and later full motion, 1× semantic/contrast before owner. **Owner-approved luminance reference:** [POI15 Hóa Độc Tán R1B](https://github.com/vuanhtuan161094-byte/TongMonBaDao/actions/runs/43999563772); do not duplicate its Poison Tu motif. No Codex Cloud/rig/default GIF/PvE or merge.

> **OWNER RESTORATION (18/11/2026):** Original first-party illustrated master + **genuinely changing authored animation poses** are once again mandatory for animated VFX under Production System V4; the subsequent one-sprite FIST14 R4 quick-candidate allowance was revoked after owner rejected its art. **Art/source G3 STOP before implementing a full Godot scene**; native exact-SHA G3.5 and later CI cannot redeem inadequate source artwork. JX/Kiếm Thế readability is desired, but visual simplicity is **not** a waiver of original source quality or G2/G3. See [reinstatement](docs/operations/TMB_VFX_REINSTATE_ART_FIRST_V4_AND_FIST14_R4_REJECTION_20261118.md).

## LATEST OWNER RULE 2026-11-16: NO GIF

Do not auto-create GIF concepts or video exports and do not require them as a G2/G5 step. GIF-first V4.2 is revoked by owner. Deliver **Godot-native animated VFX (MP4)** from original true-alpha sprite layers, plus screenshots and exact-SHA acceptance. For Poison basic tiers, fix wobbling trails and make Human/Immortal/Divine art visibly evolve beyond recolors. Explicit user request is the only GIF exception. Older GIF mentions below are historical and subordinate.

## OWNER 2026-11-16 — CROSS-CHAT PRODUCTION SYSTEM V4 ENFORCEMENT (LATEST BINDING RULE)

Before **ANY** VFX research intended for implementation, artwork, sprite generation, scene integration, CI claim or handoff, read the current branch HEAD and mandatory addendum **Production System V4** inside docs/operations/TMB_VFX_ART_FIRST_SINGLE_SKILL_SOP_V3_20261114.md. Also read AGENTS.md, the shared sprite-layer pipeline, the school-specific playbook, actual skill catalogue and docs/templates/VFX_SKILL_ART_FIRST_TEMPLATE.md. Do not ask the owner to restate these rules. Older sections below are subordinate where they imply a universal 8–12 atlas frame quota, fixed demo length, inferred hit times or approval from CI.

Enforce six visual-production controls: (1) independent high-quality **original, source-preserved, transparent master art**, no tiny poster crop as full hero; (2) genuinely changing authored key poses, with frame count and cadence justified by clip duration, no rig; (3) MIX material / restrained ADD local core / separate soft bloom / impact and residue with clear color purity and school identity; (4) mandatory genuine Godot 1280×720 **three-frame G3.5 STOP gate** at charge/peak/contact on moving monster, side-by-side native-scale source fidelity; (5) motion/occlusion QA on stationary, horizontal-moving and multiple targets, real anchor and timeline; (6) full native movie (>=12 checkpoint inspections where applicable) + exact-SHA technical QA + independent human/owner art gates. No amount of pixel/hash validity makes ugly motion acceptable.

**Timing is a first-class art contract.** Keep THREE separate clocks: declared cast/cooldown/projectile/status durations and actual Combat V2 receipts; local charge/release/travel/impact/fade; and LAB-only loop/pre-roll. Unknown combat hit/release moment must say RUNTIME_MAPPING_PENDING. Never invent damage/mark/DoT/guard, false extra hit, target tracking or projectile based on promotional reference. A 4-second guard or 6-second mark is persistent state, not a cast occupying that duration. Responsive hit visual must anchor to correct receipt/target, never the arbitrary demonstration timestamp.

**Required response/handoff:** checked HEAD and school-owned paths, skill ID and exact contract, complete time/pose matrix, source/master/alpha provenance and durability, 3-frame G3.5 visual STOP result, continuous true Godot motion observations and moving target contact, scored art rubric, exact-SHA CI QA evidence, owner VISUAL_PENDING/APPROVED or REWORK, physical QA/PvE HOLD. If no code or actual video was executed, state NOT_EXECUTED. Keep accepted revisions unchanged unless explicitly asked to improve a specific phase. Approved versions must remain reproducible even after CI artifacts expire. Do not silently broaden an art-only task into gameplay.

---
---
name: tmb-vfx-art-director
description: "TMB professional VFX production art director for Godot 4.7.2; use whenever asked about combat FX/skill effects, kiếm khí, phi kiếm, kiếm trận, sét, rắn ánh sáng, độc, hỏa, băng, Source JX, Source A, animation render, or visual QA. Prevents visually ugly geometry and false PASS claims."
---
# TMB VFX Art Director — Professional Light-First Combat FX

## OWNER STYLE LOCK (2026-11-13)
Tông Môn Bá Đạo owner loves **branching lightning** and **V9 dynamic light-serpent**, rejects unattractive geometry-like sword FX V9–V17. Owner screenshot shows many slim, uneven, pointed blue-white **light streaks** orbiting a character with faint circular ground atmosphere and a CLEAR readable center. This is a visual reference, **not proof of the source engine or code**.

**KIẾM KHÍ ≠ PHI KIẾM THỰC THỂ:** Kiếm khí is composed of light and motion: hairline white-hot tapered core, azure soft continuous falloff, short dynamic tail, clear directional blade-like impression. Do NOT default to metallic sword with guard/hilt, filled neon polygon, static blue ellipses, uniform arrows or repeated giant glowing rings. Phi kiếm may have actual metal blade/guard ONLY when the skill's mechanic genuinely summons an object. Ice/stone/physical props CAN be real textured materials. “Every VFX needs zero images” is not an owner rule; the perceived result must look like living light.

**Sét / rắn ánh sáng V9 are quality references**, not a generic particle generator to recolor. A light sword must remain sharp rather than wobbling like a snake. Separate school motifs; avoid 12 equally bright identical strokes and overlaid AOEs.

## BEFORE ANY ACTION: authority, sources, permission
Read latest owner message → live `AGENTS.md` → architecture, `CURRENT_CHECKPOINT.md`, `NEXT_CHAT_HANDOFF.md` → specific active VFX research/spec → live PR HEAD and original code. Historically repo `vuanhtuan161094-byte/TongMonBaDao`, PR **#72** Draft, branch `integration/pve-p0-playable-ui-20261103`; ALWAYS re-check, never assume the previous SHA is current.

- Project Godot **4.7.2**, **GL Compatibility** Windows/Android, 1280×720. Combat V2/V6.3 event journal owns hit/target/HP/cooldown/DoT/guard/heal/summon. VFX is VIEW-ONLY. NO unasked changes to gameplay, V6.3 enabled flag, SaveService, AI, targeting, skill math or live PvE.
- If owner asks **research/compare**, DO NOT create/edit VFX renderer; if owner explicitly asks **code**, code an isolated LAB variant and QA it; **PvE still HOLD until explicit owner visual approval and separate integration permission**. No new branch/merge unless explicitly directed. One writer per subsystem.
- Do not blindly copy proprietary JX / Kiếm Thế / Source A commercial assets into game. Source availability != commercial redistribution permission. Distinguish source VERIFIED, frame OBSERVED, technical INFERRED, and design PROPOSED.
- Always consult `references/SOURCE_COMPARISON.md` before source-based claims. Owner's screenshot alone cannot reveal whether source used shader, sprites, particles or code.

## OWNER 2026-11-16 — RADIANT POISON BURST / PURE LIGHT STANDARD (MANDATORY)
Owner reviewed three legacy Võ Lâm VFX flipbook sheets and explicitly prefers the older Độc Tu skill's **organic expanding circular radiant glow** ("tỏa tỏa tròn tròn"), with high color purity and luminous detail. For new Tông Môn Bá Đạo skills, preserve **converging charge → asymmetric soft circular outburst → white-hot local contact → short multi-layered luminous residue** while each skill retains a DIFFERENT original silhouette, material and combat contract. Colors: limited intentional pure primary hue plus tight bright white/jade highlight; clean falloff rather than murky overdraw. The burst should look like living energy, NOT a flat mathematical ring, neon-vector UI overlay or generic recolored circle. Use actual first-party painted alpha sprites and own layered frame-by-frame motion, not an unlicensed VL/JX crop; visually inspect true Godot 1× with moving enemies. One target versus radius and target cap must follow the catalogue; never create fake status/HP events. Native MP4 technical PASS does not equal owner art PASS. This is a *style and craft rule*, not approval of every future skill.

## REQUIRED EIGHT-GATE PIPELINE
**R0 — Inspect.** Identify precise skill id, action type and real target/AOE geometry; review latest GitHub source, best V9 serpent/sét and rejected V14/Research01/Research02, ground/actor rendering at real scale. Confirm sword qi versus real flying weapon.

**R1 — Research.** Inspect actual JX1, Source VL, Source A and JXQY2 **separately**, reference game screenshots, existing Godot scenes. Record exact paths, source origin, frames/timings/rights and what remains UNKNOWN. Do not pretend that a video was watched based on a search result or an exported still.

**R2 — Art brief BEFORE code.** Specify distinct silhouette, palette and lighting hierarchy, **five stages** (charge / release / flight or sustained state / contact / fade), energy head-body-tail, ground layering, two or three hero keyframes, exact caster and confirmed target anchor. Show how effect still reads at **native 1× 1280×720** and on crowded backgrounds. Include LOD and deterministic budget.

**R3 — Build one outstanding master, THEN multiply.** For sword qi: first ONE luminous streak; only when beautiful, compose three, and finally an asymmetric orbit or multiple volleys. Code a dedicated, isolated Combat Lab candidate (e.g. LightCore2D) with continuous soft feathered edge (shader distance/gradient or controlled low-alpha passes), high-contrast razor tip, 1–2 trailing ribbons following true trajectory. Real physical sword separately. DO NOT compensate a weak silhouette with more glow or 9 identical projectiles.

**R4 — Actual full-motion visual QA.** Export genuine Godot 4.7.2 native 1280×720 video and visually inspect >=8 times (windup, full formation, launch, early flight, midpoint, near contact, impact, dissolve). Capture same-clock SAME CAMERA 1× baseline vs candidate screenshots and side-by-side MP4. Inspect real-world Source A game-like actor/terrain art when possible; grid mockup alone insufficient. Before presenting, fix obvious flat hard edges, occlusion, uniform spacing, fake hit, clipping and weak contact. **Never pass a generated illustration as Godot output.**

**R5 — Technical checks distinct from beauty.** Strict Godot import/parse/focused exact SHA with run ID/logs, source/file provenance/rights, actual video dimensions, no script errors, no change to combat and save. An artificial fixed 60FPS movie DOES NOT prove physical FPS. CI-only shim of upstream parse issues ≠ full clean project PASS. Physical Windows/Android = PENDING until run.

**R6 — Performance/scale.** Test one FX, then 3 victims, 6v8, and planned 30 disciples + 40 monsters. Pool resources, cap particles/draw calls, LOD and avoid permanent additive flash. Profile actual hardware when available; no invented metrics.

**R7 — Owner art gate.** Art quality self-score using `references/QA_AND_EVIDENCE.md`, record remaining defects with timestamps. Only owner explicit approval produces `OWNER_VISUAL_APPROVED`; otherwise `OWNER_VISUAL_PENDING` or `ART_REWORK_REQUIRED`. Never auto-enable skill/PvE; never mass-produce 12 schools before one family is accepted.

## VFX FAMILY ROUTING
- Light sword qi: tapered hot core + dynamic short trail + directional slash/dissolve, no hilt.
- True summoned sword: blade/hilt material, energy is edge/trail accent.
- Sword array: non-uniform tangent orbit depths + breathing faint ground halo, center empty/readable, distinct velocities; cosmetic sword count ≠ damage hits.
- Lightning: branched short-lived traveling white-blue/violet energy; dynamic path and sparse sparks.
- Poison needle / gu serpent / healing lotus: 3 distinct branch styles; no fake poison, tick or heal from visual name.
- Fire: rising turbulent plumes + hot yellow-white core + ember trail; no opaque orange disk.
- Ice: crystalline growth / shatter + soft mist; water: distorted layered wavelets; wind: curved shear; don't recolor one generic arc.
- Hộ thể / Phù / Trận / Triệu Hồi: original symbols or shield/formation shapes, only display confirmed real block, status, or summoned actor events.
Read `references/TMB_VFX_STYLE_BIBLE.md` for precise comparisons.

## REQUIRED HANDOFF
For EACH task report: checked branch/live SHA, skill family and mechanic truth, sources and rights, what was actually viewed, art brief, code files if permitted, QA exact SHA/test scope, **user-visible genuine Godot video/stills**, objective tech PASS separately from subjective ART score, owner decision, physical PENDING and next 2–3 steps. Preserve source in `docs/operations/` or proper VFX packet on PR #72 and PR comment so future chats/Codex use a shared truth. Use `references/HANDOFF_TEMPLATE.md`.
