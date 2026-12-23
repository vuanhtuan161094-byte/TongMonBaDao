# F19 cinematic finish — scoped visual review
Owner feedback accepts the concept-derived sword case and swords of 44d0f2b5 for reuse; preserve those exact 25 master image files (20 blade crops, case parts/detail). Do not interpret this as a whole-skill art lock. Source is the owner's approved earlier AI-created concept, individually cropped/matted (approximate alpha); no new ImageGen and no 3D in this finish. Same 50:26 world basis/1.15 preview zoom and old Golden R01 background. No live actor/native gameplay.

Five distinct motion envelopes, nonuniform group clock, anticipatory turns with continuous orientation, independent lane stagger, painted wake and finite residual. The source-art formation has stable medallions, slow outer ornament phase, secondary moving energy and contact-admitted target sectors; source hạp and contact markers visualize the previous→next elemental link. Layered impact is derived from the existing F10 source atlases and R9.4 method, **not** exact recovered C15/FX08 binaries. Nonmelodic original SFX synchronized to motion events. No new combat events or tuning authority.

## Reproduction
Use private exact base ZIP `F19_Multilayer_Editable.zip` (hash in finish_manifest.json), pinned F10-LinhKiem.zip and exact Golden R01 image. Restore rather than re-matte accepted hero art.

```sh
python restore_finish_inputs.py --base /path/F19_Multilayer_Editable.zip --f10 /path/F10-LinhKiem.zip --background /path/Godot_Golden_R01.png --manifest finish_manifest.json --out /tmp/f19finish
cp render_finish.cpp sound_finish.py /tmp/f19finish/
cd /tmp/f19finish
g++ -O3 -ffast-math -march=native -std=c++17 render_finish.cpp -o render_finish
F19_PAIR=1 F19_TERMINAL=1 ./render_finish $(seq 0 635) | ffmpeg -y -f rawvideo -pix_fmt rgb24 -r 60 -s 1280x720 -i - -c:v libx264 -crf 18 -pix_fmt yuv420p silent.mp4
python sound_finish.py f19.wav --groups 5 --terminal
ffmpeg -y -i silent.mp4 -i f19.wav -c:v copy -c:a aac -b:a 192k -movflags +faststart F19_Thien_La_60fps.mp4
```

`F19_GROUPS=3` selects three-group Tiên opening with 12 visible swords, no terminal and no pair cue by default; main five-group ordered-cycle example explicitly enables pair/qualified terminal flags (not an automatic gate on count alone). `F19_PAIR=1` separately enables illustrative qualifying successor cues. Flags are visual storyboard controls, not RNG or actual gameplay conditions. Without explicit qualified terminal flag, five groups also close normally. No destruction/obstruction/alternate RNG/actual pair damage rules implemented by the renderer. `F19_LAYER_DIR` exports the six existing representative RGBA/RGB16 samples; optional full export not run. Source-to-engine acceptance remains separate.
