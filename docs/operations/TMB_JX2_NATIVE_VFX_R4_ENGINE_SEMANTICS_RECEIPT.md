# JX2 native VFX R4 — original engine semantics recovery (partial)
2026-12-30 ICT. Inherits 927c172713b4389d83af1163f6427ba1774edf97. Existing R1/R2/R3/R5 private source/output unchanged. No accepted TMB school VFX, character art, canonical runtime, gameplay, Save or HOLD changes. No Codex Cloud, redundant HD render or main merge.

## Recovered original client
User's private JXII V16.0 Client folder located (JXII spelling); version.cfg VersionShow=16.0 Version=223. Four PE32 binaries downloaded and SHA256 verified:
- Represent3.dll: a370e53f5912c6ac3ded90a70dfc80393fe7dda9e09232aeee07afcea29bceba
- Engine.dll: 5bccd51d2a78528424bb0e68787acc9d3e38a87a131fb6a6cf00c15656c62613
- SO2Game.exe: 68d2d486d8f3b59e3b8a43f1b84229deb0ac8c50a15abae91bdfb651ec53f8f2
- jxonline2.exe: c39e398b471f78b35efab7d6042abbf33fcac9a6da779760965227a8b7b36ddf
Original client folder remains private; no executable or proprietary code published. Static disassembly of Represent3.dll only. No Windows/Wine executable route available; no original client playback, no live connection.

## Native semantics evidenced
Legacy 3DE loader validates header and native record/track sizes; dispatch maps file primitive types 1..6 to internal 1,0,4,3,2,5. Raw flags retained. ARGB track loader normalizes bytes; applies RGB clamp(0.5*channel + signed record byte1/256,0,1), leaves alpha unchanged. Linear interpolation functions identified; internal color is not final framebuffer color. Global renderer clock QPC/frequency*1000 (milliseconds), exact constant verified. Per-effect/MINA time mapping not established. D3D9 draw path blend selectors 1=(ZERO,SRCCOLOR), 2=(DESTCOLOR,SRCCOLOR), 3=(ONE,INVSRCCOLOR), restores SRCALPHA/INVSRCALPHA. Mapping from each raw primitive flag to draw selector, complete texture stages and emitter dynamics remain open. No invented interpretation.

## Reproducible source audit
Executed original archive parser and SHA checks on 233 tagged roots, 1469 primitives (1:251,2:71,3:2,4:62,5:148,6:935), 807 unique source hashes verified; 4251 original color keys inspected; three nonmonotonic tracks retained. For 534 type1-5 primitive sprite refs, 521 exact SHA matches, 13 lack catalogue match. Type6 has 17 mesh, 4 animation and 1 sprite reference gaps. These count occurrences, not unique assets. R3's 18 matrix exceptions collapse to two mesh/animation pairs with 8 and 61 vertices, respectively 8 and 3 weight sums outside 1e-4 tolerance. Native weight rule unverified, no normalization, retain HOLD. No additional full-effect candidates approved or rendered. R3's 61 roots remain candidate-only.

## Delivery / next gate
Private audit archive JX2_NATIVE_VFX_R4_SEMANTICS_PRIVATE.zip 137092 bytes SHA256 7ac6d80e0b15f30cc87431a61eb64ede41d7ecee846fe679d699a81cee576d1b CRC PASS. Includes own audit script, source-by-source JSON and evidence notes, no binary/disassembly. Drive SHA and private status verified. Remaining full type1-5 geometry/emitter rules, blend binding, per-effect clock and weight exceptions not closed. Native validation requires authorized isolated Windows/D3D9 route and legitimate offline test context. No fabricated complete-effect motion evidence; no duplicate R3 playback represented as R4. Only this receipt added.
