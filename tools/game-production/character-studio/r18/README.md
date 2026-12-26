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

## Private sword pack on desktop · R3

Commit `9d2d37b1` adds a second opt-in format to this same R18 player. Keep the master and rendered pages outside the checkout. No release authorization or default character changes. The original replay.sh and 35 transition pages remain specific to the R17 baseline.

For regular desktop play set `TMB_R18_PACK` to the absolute directory containing `r18_armed.json` and `TMB_R18_ACTOR` to one existing disciple ID before starting Godot. Enter open-field PvE with that disciple and a school identity. Use a new process without these settings to restore the ordinary presentation. This path leaves battle simulation, saves, skill timing and VFX unchanged.

Run a controlled R18 capture from the repository root using a new local output directory. The source checkout needs its usual Godot 4.8 import first.

```sh
export TMB_R18_PACK=/absolute/private/path/pack
export R18_OUT="$(mktemp -d)"
TMB_R18_SOLO=1 TMB_R18_ZOOM=240 godot --path godot --audio-driver Dummy --rendering-method gl_compatibility --disable-vsync --script "$PWD/tools/game-production/character-studio/r18/combat.gd"
```

For a party omit TMB_R18_SOLO and use TMB_R18_ZOOM=180. For five groups use CROWD=1 and TMB_R18_ZOOM=100. SEQUENCE=1 selects all 15 actions in eight headings, including the unmounted rider pose. The remaining actions in the scripted review do not grant gameplay abilities. Use a fresh R18_OUT for each capture.

The private pack uses R17 176 px/m pages with signed foot offsets, in S, SE, E, NE, N, NW, W, SW order. The manifest contains counts, 60 Hz source ticks and SHA-256 per page. Slots 7 and 8 are unused. Attack and cast follow existing windup cues. One baked weapon is visible per pack. Change the socketed mesh in the private Blender file and rebake to change weapons.

Verification for the first pack covered 120 pages and 2,816 lossless frames in the production decoder. The headless MapBattleV2 image capture used the R18 encounter setup and scoped presentation functions with a CPU blit. No missing frames in 1 vs 1, 6 vs 8 or 30 vs 40. This is offline evidence. Full-window playback, performance on target hardware and owner visual approval remain open.
