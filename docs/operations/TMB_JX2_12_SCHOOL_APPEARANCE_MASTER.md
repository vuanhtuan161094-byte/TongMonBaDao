# JX2 — ngoại hình tự do, animation theo vũ khí

**Owner scope 2026-12-30 ICT · ARCHITECTURE / SOURCE INDEX READY · RUNTIME OPEN.** Inherits `435b8096386794503c15f9fbe11af8afd78d2a8c`. Supersedes only exclusive school appearance and mandatory cosmetic prop assumptions in the previous owner-review proposal. The previous 24 visual selections are preserved as optional presets, not fixed classes, mandatory loadouts or approval. Historical decisions remain in git.

## 1. Shared appearance library
Four native family boundaries: MA_STD (16), MA_SUP (26), FM_SEX (7), FM_EFF (9). 58 complete FOUR_CLIP_MATRIX_PASS outfits (42 male, 16 female). Every family may be used by any learned school within exact body/slot compatibility. 174 HEAD/BODY/LEGS refs and 425 distinct source dependency bytes hash-checked. 24 suggested presets retain the same exact source outfit and are reusable across schools; 0 previous slot-reference corrections based on native matrix. No random mixing of incompatible HEAD/BODY/LEGS, no re-rig, no donor, no new art. 40 parent-follow / 82 HOLD excluded from approved source pool.

| School | Optional presets | Restriction |
|---|---|---|
| sword | JX2-sword-male / JX2-sword-female | None on appearance |
| blade | JX2-blade-male / JX2-blade-female | None on appearance |
| dual_blade | JX2-dual_blade-male / JX2-dual_blade-female | None on appearance |
| spear | JX2-spear-male / JX2-spear-female | None on appearance |
| bow | JX2-bow-male / JX2-bow-female | None on appearance |
| fist | JX2-fist-male / JX2-fist-female | None on appearance |
| palm | JX2-palm-male / JX2-palm-female | None on appearance |
| poison | JX2-poison-male / JX2-poison-female | None on appearance |
| talisman | JX2-talisman-male / JX2-talisman-female | None on appearance |
| curse | JX2-curse-male / JX2-curse-female | None on appearance |
| formation | JX2-formation-male / JX2-formation-female | None on appearance |
| summon | JX2-summon-male / JX2-summon-female | None on appearance |

## 2. Equipment versus motion stance
Existing earned gear has 240 design templates in 8 families: sword 30, blade 30, spear 30, fist 30, staff 30, fan 30, orb 30, bow 30. These are not 240 native meshes or owned items. WP03 has 12 source configurations (14 geometry records); Practical R84 has 28 body/weapon groups, 148 existing clip references, not all outfits. Pair blades, claw and brush are source stances, not authority to invent item types. None of these is a default gear grant.

| Motion stance | Guard | Run | Attack | All 3 | Native evidence / limit |
|---|---:|---:|---:|---:|---|
| unarmed | 58 | 39 | 45 | 37 | no held prop; actual equipped fist gear still follows gameplay |
| one_hand_sword | 37 | 37 | 37 | 37 | WP03 01/02 source refs; R84 01 base |
| one_hand_blade_candidate | 37 | 37 | 37 | 37 | WP03 03/04; R84 03; sword-labelled one-hand ANI is candidate only |
| paired_blade | 56 | 37 | 56 | 37 | WP03 07 L/R; R84 07 |
| spear | 52 | 56 | 52 | 50 | WP03 05; R84 05 |
| bow | 52 | 56 | 52 | 50 | WP03 06/11; R84 06; arrow/string and hand support open |
| claw | 37 | 37 | 37 | 37 | WP03 08 L/R; R84 08 |
| staff_cudgel | 37 | 37 | 37 | 37 | WP03 09; R84 09 |
| staff_monk | 23 | 23 | 23 | 23 | WP03 10; no R84 base combination |
| brush | 37 | 37 | 40 | 37 | WP03 12; no R84 base combination |
| fan | 0 | 0 | 0 | 0 | no verified WP03 equivalent or exact action selector in scoped matrix |
| orb | 0 | 0 | 0 | 0 | no verified WP03 equivalent or exact action selector in scoped matrix |

Counts are exact source label intersections in the 58-outfit prior matrix, not newly tested combinations. The blade row deliberately shares the sword-labelled one-hand source candidates; no proven equivalent blade timing. Sum 382 stance/outfit rows with three labels (not distinct fitted weapon combos); 205 distinct matrix ANI hashes, 205 raw ANI now reverified (previously 83; see shared animation revision below). Fan/orb zero means not resolved by this scoped exact selector, not proof the original client lacks assets. Four-action unarmed outfit matrix and CF03 four base families are separate evidence. No fabricated animation, no alias guard→ordinary idle or run→walk.

## 3. Existing consumer integration plan (not activated)
- Preserve canonical gameplay authority, learned branch, actual inventory and equipped item. Existing SectASCharCandidateBridgeV1 currently resolves visual school to AS48–71; retain that path as unchanged fallback. Do not make combat branch an appearance selector in the new native path.
- Use existing DiscipleActorVisualCatalog.default_appearance_for_disciple / normalize_appearance_profile and stable disciple visual seed as identity boundary. Do not change Save schema or reseed on school change. Use an explicit valid existing appearance choice or a stable same-family preset; session-only review until persistence is authorized. No fabricated equipment grants.
- Resolve native slot assembly from exact compatible outfit/part IDs and actual item visual crosswalk. Stance is derived from exact held item + hands/attachment contract, not school or label similarity. Missing mapping retains current renderer; never duplicate a weapon over baked geometry.
- Resolve clip by body family + exact slots/outfit + actual weapon variant/profile + action + direction. Keep exact source SHA, frame and raw interval. Use existing JX2 HD binding and ModularDiscipleActor only after action/facing contracts and private staging are verified. Shared motion requires same-family compatible source; optional school skill pose only on authoritative combat receipt. Do not alter hit windows or use a generic cast when incompatible.
- Cosmetic paper/brush, compass, contract/seal, beads, needles/gourd, wraps/bracers are optional art/VFX, not required held items. Real gameplay talisman, artifact, and formation items, costs and skill restrictions remain unchanged. D16 R8 explicit bow requirements for attack and none for palm/poison/curse remain. V63 gated schools and all HOLDs remain gated.
- Validate one isolated actual Godot Web 1280×720 journey: same disciple changes school without changing face/clothes; two same-family outfits swap with fixed identity; equipped item switch selects correct stance without double prop, unsupported combos retain original renderer; no change to CI336 Save or gameplay receipts. Only then extend the verified route. No new renderer or blanket baked cross product.

## 4. Delivery
[Updated crosswalk](TMB_JX2_12_SCHOOL_APPEARANCE_MASTER.json) lists all 58 outfits, 24 nonexclusive presets, per-outfit stance masks (guard=1/run=2/attack=4), native coverage and source pin. Private detailed source index preserves every exact ANI choice and slot dependency, base CF03 actions and 148 R84 clip references. Runtime ready 0, no new model or render, no automatic activation. Missing ordinary idle/walk, cultivate, jobs, rest/heal/downed, exact cast, fan/orb, canonical direction and Godot route remain explicit. No main merge or Codex Cloud.

## Shared animation library — 2026-12-30 ICT
Expanded existing R7 source inventory: 525 distinct labels × 4 families (2100 records), 1416 prior compatible records reverified by raw SHA/layout and finite kind10 matrices, 1400 distinct ANI / 422 labels. Closed all 205 prior matrix ANI byte checks. 15,766 exact family/outfit/label weighted-bone coverage matches across 58 outfits; not fitted or rendered combinations. Ordinary unarmed idle 57/58, walk 58/58, run 39/58, meditation and herb gathering 37/58 each. Additional exact source labels include alert, block, dodge, knockdown, getup, victory, clap, puzzled, dance, lightness jump, snowball and firecracker. No new gameplay mechanics from these labels. Missing job-specific poses and mounted behavior remain open. See [shared animation receipt](TMB_JX2_SHARED_ANIMATION_LIBRARY_RECEIPT.md); private catalogue is source-hash-pinned and keyed by body/slots/actual stance, not school. Preserve old renderer until exact runtime validation.


## Living sect animation — 2026-12-30 ICT
Full original catalogue beyond R7 combat subset: 47 targeted labels, 152 raw single-clip ANI verified (120 additional to prior 1400); 135 unique family body-order candidates; seven multi-clip records held. Mining (采矿), forestry (伐木), farming-related (收耕), silk (抽丝), leather (制皮): four family variants, 37 outfit candidates each. Seed collection (收种) 13 outfits in MA_SUP only by exact layout; no sowing or separate harvest claim. Sit/lie transitions, wave, bow, salute, kneel, emotions: 39 outfits by exact layout. Native tool channels retained and seven original work props mesh/material SHA verified. 17 relevant NPC objects / 15 ANI exact source bindings reviewed; no transfer to player. No rendering, no gameplay changes, no new job types. Existing gameplay work-state receipts govern presentation. See [living sect receipt](TMB_JX2_LIVING_SECT_ANIMATION_RECEIPT.md) and private pinned catalogue. All runtime acceptance remains OPEN.


## Full combat animation library — 2026-12-30 ICT
Consolidated 60 exact body-family/source-stance rows, 55 with numbered attack variant candidates and 54 with native critical-labelled motion. Reused all 148 R84 atlas SHA references (28 body/weapon groups; 108 distinct underlying ANI). Targeted full-catalogue extension: 412 previously unverified catalogue rows across scoped 95 labels; 84 additional raw single-clip ANI passed, of which 71 uniquely match a prior exact ordered channel layout and outfit weighted-name coverage. 13 raw-only, 328 rows (322 distinct hashes) held for unsupported raw layout; prior HOLDs not promoted. Total distinct raw ANI verified across combined library: 1604. 1046 inherited family-label original skill-reference rows across 316 labels are indexed, not mapped to TMB skills. Variants 00/01/02 and named source phases are not approved combo sequencing. Gameplay timings, equipment identity, authored restrictions, Save, and original renderer unchanged. Fan/orb visual stance unresolved. See [combat library receipt](TMB_JX2_FULL_COMBAT_ANIMATION_RECEIPT.md).
