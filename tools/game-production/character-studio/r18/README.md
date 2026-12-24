# R18 · Kiếm Tu PvE · review OPEN

Desktop review only. The existing world accepts enable_r18_visuals(directory, ids) for selected disciples. The default path stays off. Use the static terrain cache only with a fixed camera in this review. No combat rules, progression, save, VFX or release locks changed.

combat.gd feeds MapBattleV2.setup_open_world and step into the game world with controlled test stats. The 30 vs 40 load test uses five groups of six. Windup drives the sword toward contact. Hit, interruption and downed states take precedence. Eight headings use hysteresis. The separate sequence is a scripted pose review. Riding, flight and meditation do not grant new combat actions.

Private inputs are R17-Motion-Pack.zip and R18-Transitions.zip (SHA256 bd50d77e2e68687a5b55a55ba7f6d621e7c76122afffdf1f53644ff00e9d3cb2). Extract separately. R17 ZIP SHA256 676e05862cc2ce56b1f6ec4a1f3456d0f1f940f9914204d4978524d679f92f84. Follow [Motion resume](../README.md#motion-resume) in a fresh working directory with the current checkout scripts. Use the archive only for inputs. bridge.py is for rebaking in the private R17 source environment. The precomputed 35 directed links each have five poses in eight headings. Other edges can cut directly. Do not publish character packs.

## Measurements

Godot 4.8 GL Compatibility, 1280×720, Xvfb Mesa llvmpipe, vsync off. Focused local export with game map fallback and game monster atlases. No capture in 16 s timing runs, first ~2 s excluded. Fixed terrain reuse and reduced crowd texture size. Video uses deterministic 30 fps capture and cannot establish real-time FPS.

| Load | Initial FPS | Optimized FPS | p95 ms | Samples | Hit / down |
| --- | ---: | ---: | ---: | ---: | ---: |
| 6 vs 8 | 12.51 | 28.20 | 55.13 | 395 | 24 / 1 |
| 30 vs 40 | 4.64 | 18.77 | 83.66 | 262 | 162 / 0 |

70 actors in view throughout the crowd benchmark. No missing motion frames reported. Close melee can obscure silhouettes and bars. Keep rollout open pending target GPU and Web timings, crowd readability, interruption review and owner approval. No FINAL LOCK.
