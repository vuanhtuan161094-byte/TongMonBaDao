# F19 R3 — Ethereal Celestial Sword Hap

Offline Studio V2 source candidate, not production or owner art acceptance. Reuses R2 renderer and c35238f6 material/ribbon path; no runtime change. Original authored SVG and matching straight RGBA PNGs: ten blade profiles (320x1152) and four case shell/hinge parts (512x768). Three owner-supplied reference images informed proportions, silver/glass, filigree and fan geometry; no reference pixels used. Twenty visible swords (two instances per master; five groups of four); visual-only count, five existing group contacts and one existing terminal, no added attack rights. R2 preserved.

Visual storyboard: condense 0.04–0.67s; slow shell opening 0.58–2.42s; per-sword unfolding 0.72–2.52s; first group release 2.8s; 0.95s group spacing; each group contact 0.8s after group release; final 8.34s; harmless light returns 8.58–9.18s; close 8.87–9.60s; dissolve by 10.40s. This is visual timing, not locked gameplay timing. No new hit rights. The transparent artwork and contrast treatment improve outline readability, but fine detail is still small at game zoom; impact remains an offline art candidate.

## Reproduce
Requires original pinned `F10-LinhKiem.zip`, original c35238f6 `craft_material.hpp`, Python Pillow/numpy/cairosvg/scipy/opencv, g++ C++17, ffmpeg. Background exact previous captured Golden R01 PNG (provided in editable archive); not live Godot.

```sh
python source/prepare_f19_r3.py --archive /path/F10-LinhKiem.zip --craft source/craft_material.hpp --background background.png --out /tmp/f19-r3
cd /tmp/f19-r3
g++ -O3 -ffast-math -march=native -std=c++17 render_f19_r3.cpp -o f19_r3
python /path/to/source/sound_f19_r3.py /tmp/f19.wav
mkdir -p layers
F19_LAYER_DIR=layers ./f19_r3 $(seq 0 635) | ffmpeg -y -f rawvideo -pixel_format rgb24 -video_size 1280x720 -framerate 60 -i - -i /tmp/f19.wav -c:v libx264 -preset fast -crf 17 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart -shortest F19_R3_Ethereal_60fps.mp4
python /path/to/source/export_layers.py layers layers_png
```

Actual render used checksum-verified cached R2 atlas/mask/ground inputs and rebuilt the sword/case masters; no repeat extraction or new CI. 636 frames decoded, 1280x720/60 FPS/10.6 s. Six sample pairs of straight sRGB body RGBA and linear RGB16 emission (radiance 0–4); final pair zero. Full sequence export not run. Art, actor/animation, Godot Web and game balance not accepted. Preserve VFX/PvE HOLD, no main merge.
