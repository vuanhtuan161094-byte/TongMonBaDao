# Shared render execution contract R3 — 2026-12-25
Character Studio, VFX Studio, World Factory: reuse existing tools, no new Studio.
FAST = actual geometry and original texture screenshot using pinned Three.js
0.170.0 / Playwright 1.49.1, exact exported cameras. Unlit source RGB preview,
not final shader parity. FINAL = existing renderer, resolution, frame rate,
materials and native acceptance. Never downgrade final art. VFX shader timing
and World fog/light need their own renderer; static scene screenshot not PASS.
Cache public dependencies only, verified Blender archives by exact SHA256,
recover existing artifact on miss. Raw third-party assets stay runner-local
or authorized private storage; source reuse requires blob checksum.
World Factory already caches pinned Blender 5.3.0 SHA256
dacb8264197a3f7fda6001285a5a506fc97ee943881261c2c3bd63c882f22e05.
Preserve its engine and LOCK; do not replace it with 5.3.1. Next scoped run
measure cache hit, import, render and native capture, no redundant run.
Existing VFX creature dragon browser route now shares pinned browser cache.
Other paths adopt on their next scoped run; no mass workflow rewriting.
Owner rejected R2 grips. R3 measures actual mesh-edge handle section,
palmar thumb-facing plane and native gauntlet cuff root. Pilot Shenhe,
Ayato, Jianxin (spear, sword, gauntlet); visual two-view hand contact
is mandatory before applying to rest. Native rig/weights unchanged.
CI51720580866 Ayato setup ~45s, import+3 Eevee views ~44s; R1 267s/10.
Measure R3 first and warm install, export, Chromium load and capture vs
same-scene 3 Eevee views. No claimed speedup until measured. R2 CI preserved.
No runtime, release, new Studio or main merge. Source rights not established.
