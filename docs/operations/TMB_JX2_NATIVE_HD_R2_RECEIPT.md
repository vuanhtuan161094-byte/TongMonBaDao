# JX2 Native HD R2 — expansion receipt (2026-12-29 ICT)

Status: HD_CANDIDATE_NOT_GODOT_APPROVED. Actual direct CPU production, no Codex Cloud. PR72 base 07d1cb73ff094a260bc969725ae2bd17d269cfc2. R1 restored and verified against both private backup part hashes and complete ZIP SHA256 870e3252c8495fb1c0bfbdb98a6aaee1c60cf3e25001def676626b66c6e23635; CRC PASS. Retain R1 untouched.

## Executed output
Reused actual R1 texture preparation and WP03 native raster, TMB02 source mesh parser/material slot assembly and exact native matrix skinning, WP02 socket polar transform plus existing offsets. Same R1 camera yaw 3.5 rad, logical 384x320 canvas/pivot (192,235), 3x sampling, 2x physical output, alpha-aware resolve, bounded material/tonal grade. No inferred rig, geometry rebuild, generated motion or source modification. Original comparison is same-pose 1x native raster with original texture and no new grade, not original game client.

| Scope | IDs | Clips | Native samples |
|---|---:|---:|---:|
| CF03 unarmed character motion | 4 families | 28 | 474 |
| TMB02 four-clip exact native outfits, unarmed | 58 sets | 232 | 6593 |
| Additional WP03 weapons 2/4/10/11/12 on MA_STD, WP02 native source | 5 | 15 | 289 |
| Total R2 | | 275 | 7356 |

R1 had 148 clips/2424 frames and seven weapon IDs; R2 covers remaining five of WP03's twelve weapon IDs on MA_STD, not full four-family weapon parity. R2's 58 outfits cover the exact matrix-pass subset of 180 complete sets; 40 parent-follow and 82 HOLD sets excluded; no coverage claim for all other indexed configurations. No R1 icon rerender.

13 initial cast atlas packing errors resolved by choosing feasible column count within 4096px (no frame loss or camera change). Final 275/275 atlas SHA and frame rectangle checks; all frames nonempty, zero reported tile edge-touch, maximum atlas dimension 4096. Total PNG atlas bytes 203323575. Actual video decoded successfully: 1280x720, 579 encoded frames/60fps, 9.65s, 249 native samples held at source cadence; offline paired motion, not engine FPS. Comparison PNG uses same source pose and review scale. FM_EFF-137 includes pre-existing long source strips; source cloth/grip uncertainties are not repaired or approved.

## Private archive
JX2_NATIVE_HD_R2_PRIVATE.zip, 205932856 bytes, SHA256 44b40980c83824553cb0d3a4a1c26dba18967d6a4fee1feaae2fb8e062c1bcd7, ZIP CRC PASS. Contains reproducible render_r2.py/finish_r2.py, atlas files, manifest, receipt, comparison PNG and motion MP4. Split into three parts, each Drive metadata SHA256 matches local bytes; verified private owner-only folder, no public sharing. Private backup receipt records part hashes/sizes and full hash. Concatenate parts in numeric order then verify full ZIP hash before unpacking. No private IDs or asset bytes published here.

## Remaining gate
One baked camera, no Godot Web integration/acceptance. Compact 2x frame rectangles/origins require explicit compatible consumer adapter. Candidate art not owner-approved; no promotion of locked masters or activation of HOLD. No changes to gameplay, Save, canonical runtime or main; no merge. No redundant CI (documentation-only receipt).