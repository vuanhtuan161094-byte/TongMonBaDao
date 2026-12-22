# Ground & vegetation factory — gap-only production
User instruction: retain good assets; create only missing pieces, learn source techniques and improve craft. EM01–EM12 technical evidence CI 51022789903. Existing EM03 tree and PXT06 CC0 photo meshes / PBR are reused, no source regeneration. Existing Imperial pine/bamboo/willow/lotus templates and Realm30 are out of scope and not rerendered.
## Reuse registry
- JX3D source study archive 17532155908 SHA256 ade1d29591fd580b61a15aea6bfea7ccc9cb8af7ec33d7d6d2cbd521ec0128f8 (read only EM03 and receipt).
- Existing PXT06 CC0 archive 16914061210 SHA256 841ce75d31fa1ddd20e978347f9c32adeb31dc5003b7cb6cdf22129280011915, packed terrain.blend SHA256 448440e82c11186b58c2febc75d0834be3d081feecc0256ab34e42847153a429. Reuse existing source_pbr resolver, exact materials and rock_moss_set_01/fern_02/shrub_02/weed_plant_02 data. No new photo acquisition; only exact missing channel recovery if helper requires it.
- Retained EM01 courtyard, EM02 road mask, EM04 source shrubs and flowers, EM05 orchard unchanged, no duplicated render. See JX3D_ENVIRONMENT_LIBRARY.md and PREMIUM_ENVIRONMENT_RESEARCH.md.
## New gaps, five isolated specimens (not a map)
GV01 raised terrace connector with independent irregular cut-stone risers, staggered landing and vegetation exclusion. GV02 interrupted stone trail with exposed soil and clear lane. GV03 actual multisegment tapered blades, curved camber and patch density with reused photo fern/weed/shrub meshes. GV04 low-route-to-moss-rock slope with existing scanned geometry, scaled clusters and grass exclusion. GV05 tree-root apron, reused exact EM03 Oak trunk/crown pair, leaf litter and curved edge with short slab connector. Each specimen max approximately 12x10m; no whole map.
## Craft transfer
JX3D source plaza stones, road-edge mask and clustered understory; Infinigen prior study curved tapered grass blades and suitability density; MTree prior study branch hierarchy (no need new trees, retain proven ones); Poly Haven exact packed PBR (diffuse, roughness and tangent normals for planar ground; box-projected roughness and noise bump on new stone). Original new geometry and material graphs. No upstream add-on install. Distinct topology and composition, not recolor variants. Reuse stock botanical geometry, no new Studio.
## Gate
One existing PXT06 opt-in job [ground-vegetation-factory], verified source archives, five 1280x720 PNGs and five editable .blend, source receipts and hashes. Art-only candidate; no canonical activation, no Godot, no map render, no LOCK changes. No claim of superior beauty until real renders reviewed. JX3D exact tree stays study-only pending reuse permission. Procedural Blender material graphs need later bake/export for runtime, no runtime claim.

## R2 targeted beauty correction
CI51028793127 technical PASS, actual 5 PNGs reviewed. Reject pale uniform terrain and dispersed microtufts; keep source EM03 and photo models intact. All five GV candidates share failed terrain/grass materials; rerender only these five. New macro green/earth/litter pigments with retained photo microstructure and existing normal/roughness, clustered density, larger varied curved blades with fewer segments, structural long stairs, continuous damaged paving, compact rock shelf and tree-base clusters. Do not touch EM01–12, Imperial or Realm30. R2 is candidate pending real image review; no runtime claim.

## R2 component beauty closure — 2026-12-22
CI 51031091959 at 0beca7f2b8f7ce94cd5ad790e562427c77ee9dd7 SUCCESS; five actual 1280x720 images reviewed against R1 and EM02, ZIP and PNG SHA256 verified. User authorizes locking accepted parts, not blanket owner final art approval. Status COMPONENT_LOCK / SOURCE_STUDY, no canonical activation.
- Review artifact 17536236672 SHA256 ed104431cee13581bb08c06a2b693941474294c5a6f940b2b74faa85fd13c074.
- Editable artifact 17535573678 SHA256 73329a5b69179dd9f1f1ec0677f97569f44c99b9de8adba131f0da659793a29c (metadata verified; individual blend hashes from receipt, not re-downloaded). Actions retention-limited, not permanent binary persistence.
| ID | Locked component | R2 triangles | R2 blend SHA256 (receipt) |
|---|---|---:|---|
| GV01 | Long staggered stair treads, landing and edging | 86473 | 2e122c21c89a5296a3f9a30def70693ee20bd1fe8e7bd6c10d15aafaf00a5c96 |
| GV02 | Broken paved segments and clear route | 105482 | 32093aabcbbee682e7c2ba7ca388d8515253f0260c175b8cf94343b4c0b46581 |
| GV03 | Curved grass blades and clustered density, supplement only | 148316 | e8f6a15622e0c9100b72212a0ae174984a466c60af3ade3f84854fd3b679a9e0 |
| GV04 | Scan rock geometry and connected ledge composition | 205226 | 4bfa7b7d73588196449bbb8bd39f2e5973076d147a67257b801030846dcbfccc |
| GV05 | Exact EM03 oak and root-apron / path-edge arrangement | 100742 | 101da6207c5861f836a72c57771e2e2ca1687f3e1917414e6382b34025533bbf |
Surface HOLD: R2 macro green/soil separation clearer than R1 but diffuse smoother, less grain and rut detail than EM02. Prefer EM02 dry road mask/material study and EM01 flagstone master where appropriate; do not promote R2 base ground shader as replacement. Keep EM04 leafy shrubs/flowers; GV03 supplements, does not replace. Assess transitions during later composition, no isolated R3. JX3D reuse rights unresolved. R1 total 1003001 triangles -> R2 646239 (-35.6%), not runtime performance evidence. No further render or QA for closure. Preserve Imperial Native/Realm30 LOCK/HOLD. Next architecture compound; later candidate composition only on owner direction.
