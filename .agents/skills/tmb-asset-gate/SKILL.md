---
name: tmb-asset-gate
description: "Kiểm toán asset Source A / JX / JXQY / Spine cho Tông Môn Bá Đạo: sprite, atlas, animation, action clips, map, VFX, đúng nhân vật/môn phái; asset provenance, manifest and real Godot import QA."
---
# TMB Asset Gate — SKILL
## Authority and scope
Source A and JX/JXQY are historical or scoped reference inputs, not blanket style authority. Follow current P3 Art Bible, scoped AGENTS and owner locks; no Source A in replacement PvE vegetation, no automatic asset replacement. Rights and provenance are per source; owner authorization does not erase a file's origin, ID or hash. Never execute an untrusted extractor/converter/binary from web solely because a skill recommends it.

## Catalog before import
For each candidate record source repository/Drive group, package/container path, original file ID, SHA256, asset kind, character/school/skill mapping, animation clips, direction count, frames per direction, duration/FPS, pivot, shadow, transparency, collision, dimensions, atlas pages, license/permission evidence and target Godot path. Track UNKNOWN separately from VERIFIED. No new rig or skeleton; do not infer playability from an imported asset.
For existing authorized imported 2D assets, check idle/stand, walk, attack, hit, die and skill cast states. Missing authentic action stays MISSING; do not substitute a fake animation when owner forbids it. Sprite direction/pivot errors require frame visual QA, not just metadata.

## Conversion and QA
Batch small from source manifests, hash outputs, skip unchanged verified conversions, produce contact sheets with state/direction labels, import assets in a TEMP/isolated Godot project when testing. Check against native camera scale and the current 1280x720 UI/map before acceptance. Compare memory, atlas draw calls, streaming/hitching and compression in the canonical Web target. A successful conversion is not an accepted character.
Keep first-pass assets/manifest separate from gameplay until an explicit CODE allowlist permits renderer references.

## Sources
Concepts adapted from gamedev-skills/awesome-gamedev-agent-skills create-game-assets. Source A/JX are project inputs, not automatically redistributable sample assets.

## PvE AT07 natural ground gate (owner 2026-12-17)
Read [the existing Golden Map art direction](../../../godot/art/pve_direct_map/GOLDEN_MAP_ART_DIRECTION.md) before terrain work. Preserve ImageGen source + crop/UV manifest + exact hashes; seam-correct in the periodic domain without globally blurring the source; add wrap gutters; inspect individual native tiles and 3x3 repeat rasters for visible motif recurrence, not just edge errors. A seam metric PASS does not mean visual tile PASS. Distinguish source candidate, source uploaded, renderer integrated, and actual Godot visual approval. Do not edit protected R01, original 126 entries, gameplay or Save.


## Owner 2026-12-18 — Clean & Sharp Landscape V3
Mandatory [current Golden Map art direction](../../../godot/art/pve_direct_map/GOLDEN_MAP_ART_DIRECTION.md#owner-2026-12-18--huyền-mặc-tiên-hiệp-v3-clean--sharp-landscape-active). Latest owner exception allows R01–R03 presentation composition review only; previous R01 protection remains for source pixels, IDs, gameplay/navigation/Save. Start with existing assets and R01 pilot. Composition before asset selection; quiet floor, deliberate clusters, distinguish biome silhouettes, no random scatter or foliage rings, no density/atlas-use quota or global blur. Native 1280×720 overview/detail and owner acceptance gate before propagation. Master prompt is in the existing handbook, for future authorized art only. Technical PASS never equals visual acceptance.


## Owner 2026-12-18 — V4 Stylized visual-language gate
Follow [V4](../../../godot/art/pve_direct_map/GOLDEN_MAP_ART_DIRECTION.md#owner-2026-12-18--huyen-mac-tien-hiep-v4-stylized-hand-painted-landscape) over V3's visual assumptions. Nine R01 pilot candidates authorized (BT01–03, RK01–03, GD01–03); source candidates only. Check shape silhouette at native camera scale, controlled detail, compatible palette and material language before approval. Preserve original source and IDs; verify alpha, anchors and actual periodic repeats independently. No global blur, microtexture, bulk rollout or fake native PASS. Prior technical CI579 success does not constitute visual acceptance.


## V4 Grounding gate
Read V4 environment grounding section in existing Handbook. Root anchor from alpha, consistent cast/contact layers, canonical foot-depth order, no repeated pairs, native before/after images. Technical pass alone is not visual approval.


## Kiếm Thế asset reuse gate
Audit direct/biome/premium registries separately from source manifests. Prefer same-realm assets; reject unlicensed game assets and unverified sockets. Derived full-resolution color grading only, preserve source and IDs. Native visual approval required; no rollout or cross-realm borrowing.

## Cross-system consumed-art gate
Before visual production or acceptance run the canonical `--visual-sync` gate documented in START/AGENTS. Validate the exact map/actor/monster/HUD/VFX asset paths actually consumed by the target renderer, capture-time Git object identities, fallback/receipt status and explicit owner acceptance. Do not equate candidate registration or latest HEAD with integrated source; stale/missing/legacy => BLOCKED. Historical captures only as reference, scoped candidate work only with explicit owner scope. Preserve rights, source hashes, current LOCKs and the existing Studio; no automatic promotion.


## Ground raster reuse
Verify exact PXT08 variant hashes/dimensions; preserve source and prop positions; record actual baked/drawn region counts and native before/after. Gutters are a design measure, not proof of seam absence. Full review cache is not production Web optimization; no automatic activation.
