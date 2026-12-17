---
name: tmb-asset-gate
description: "Kiểm toán asset Source A / JX / JXQY / Spine cho Tông Môn Bá Đạo: sprite, atlas, animation, action clips, map, VFX, đúng nhân vật/môn phái; asset provenance, manifest and real Godot import QA."
---
# TMB Asset Gate — SKILL
## Authority and scope
Source A is the approved primary TMB art style; JX/JXQY may be investigated for authorized combat/skills and reference mechanics but do not silently swap the project's visual direction. Rights and provenance are per source; owner authorization does not erase a file's origin, ID or hash. Never execute an untrusted extractor/converter/binary from web solely because a skill recommends it.

## Catalog before import
For each candidate record source repository/Drive group, package/container path, original file ID, SHA256, asset kind, character/school/skill mapping, animation clips, direction count, frames per direction, duration/FPS, pivot, shadow, transparency, collision, dimensions, atlas pages, license/permission evidence and target Godot path. Track UNKNOWN separately from VERIFIED. Do not call an NPC rig a playable player without evidence.
For Spine/2D, check idle/stand, walk, attack, hit, die and skill cast states. Missing authentic action stays MISSING; do not substitute a fake animation when owner forbids it. Sprite direction/pivot errors require frame visual QA, not just metadata.

## Conversion and QA
Batch small from source manifests, hash outputs, skip unchanged verified conversions, produce contact sheets with state/direction labels, import assets in a TEMP/isolated Godot project when testing. Check against native camera scale and the current 1280x720 UI/map before acceptance. Compare memory, atlas draw calls, streaming/hitching and compression on Android. A successful conversion is not an accepted character.
Keep first-pass assets/manifest separate from gameplay until an explicit CODE allowlist permits renderer references.

## Sources
Concepts adapted from gamedev-skills/awesome-gamedev-agent-skills create-game-assets. Source A/JX are project inputs, not automatically redistributable sample assets.

## PvE AT07 natural ground gate (owner 2026-12-17)
Read [the existing Golden Map art direction](../../../godot/art/pve_direct_map/GOLDEN_MAP_ART_DIRECTION.md) before terrain work. Preserve ImageGen source + crop/UV manifest + exact hashes; seam-correct in the periodic domain without globally blurring the source; add wrap gutters; inspect individual native tiles and 3x3 repeat rasters for visible motif recurrence, not just edge errors. A seam metric PASS does not mean visual tile PASS. Distinguish source candidate, source uploaded, renderer integrated, and actual Godot visual approval. Do not edit protected R01, original 126 entries, gameplay or Save.
