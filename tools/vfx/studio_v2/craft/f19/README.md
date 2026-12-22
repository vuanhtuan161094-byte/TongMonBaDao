# F19 — Ngũ Hành Dưỡng Kiếm Hạp R2
Candidate SK08 source-only production in existing VFX Studio V2, 2026-12-22. Not an accepted visual master, gameplay, native Godot/Web proof or balance approval.

## Reproduce
Requires original owner-provided `F10-LinhKiem.zip` (SHA256 `2e994cc41b497d225ae9d88fd0cf1506bb1a4ad2b5baa3ea15d0e34ee82fa8aa`), same captured `Godot_Golden_R01.png` 1280×720, Python + NumPy/Pillow/CairoSVG/SciPy/OpenCV, C++17 compiler, FFmpeg. No new engine. Original source atlas and map are not duplicated into this ZIP. Existing original craft_material.hpp is included; `prepare_f19.py` verifies SHA and derives the exact layered variant from it. The `craft_layered.hpp` here is a reference snapshot, regenerated automatically. Run from source directory (use absolute paths):
```sh
python prepare_f19.py --archive /path/F10-LinhKiem.zip --craft "$PWD/craft_material.hpp" --background /path/Godot_Golden_R01.png --out /tmp/f19-r2
python sound_f19.py /tmp/f19-r2/f19.wav
cd /tmp/f19-r2
g++ -O3 -std=c++17 -march=native render_f19.cpp -o f19
mkdir -p rawlayers
F19_LAYER_DIR="$PWD/rawlayers" ./f19 $(seq 0 269) | ffmpeg -v error -y -f rawvideo -pix_fmt rgb24 -s 1280x720 -r 30 -i - -i f19.wav -c:v libx264 -crf 17 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart F19.mp4
# Convert the six default sample pairs; set F19_EXPORT_ALL=1 to export all frames if desired.
python /path/to/source/export_layers.py rawlayers layers
```
The optional all-frame export flag was added after this video; visual formulas are identical, all-frame mode is not executed in this receipt. The six exported pairs are actual render frames 27,57,74,131,218,269. Body = straight sRGB RGBA; emission = 16-bit linear RGB, normalized range 0..4.0. Decode emission as data, multiply normalized values by 4, composite body over linear background, add emission, then tone-map and convert to sRGB. Original five RGB-on-black swords use estimated coverage and independent emission, not authored true alpha. The new master four 512×768 panels are authored RGBA and editable SVG; preview open/closed master uses an expanded canvas. Exact pivot (256,628), five mouth slots x=205+25*k, y=113, common source canvas. No ImageGen, no lathe reuse. The source artwork is a relief-styled 2D hand-authored vector candidate, not a sculpted 3D model. Projection is current Godot 50:26 cell basis at 1.15x; static prior Golden Map screenshot, illustrative world anchors; no actual actor, no Godot execution. F19 9s timeline is storyboard visual timing, not approved cast/attack/CD values. One visual group contact at 2.30,3.25,4.20,5.15,6.10s; terminal 7.04s; closing and harmless return. 3 decorative swords/group; no extra hit rights. Current bright-field trail/formation still low contrast, terminal impulse needs owner review, no art PASS or generic module closure claimed. No gameplay, Save, runtime import, HOLD activation, CI or merge.
