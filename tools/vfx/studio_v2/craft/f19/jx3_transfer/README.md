# F19 JX3 / Hàng Long craft transfer — isolated candidate

This is a bounded source-and-motion audition of the existing F19 R3 renderer, not an art lock or a complete 3D master. The rejected SVG and self-generated 3D heroes are not used. Five original owner-supplied JX3 mesh profiles (including three curved blades) and one original decorative shell are rendered from actual geometry and texture. The shell is a 2D cut of a single source prop, not a true articulated 3D case. Ten material assignments yield twenty visual instances; no new attack rights. R9.2 distance clock, R9.3 optical masks/flow and R9.4 pulse/pressure ideas are independently adapted to C++/VTK, not an exact Three.js port. The existing R3 background, projection, choreography, source atlas, contact schedule and audio are reused. No Blender/native integration/owner art approval.

## Reproduce locally
Requires Python, NumPy, SciPy, Pillow, VTK, OpenCV, g++ C++17 and FFmpeg. Owner-provided JX3 glTF ZIP, exact F10-LinhKiem ZIP, and existing 1280x720 Golden R01 background PNG required. Hashes checked before use. No external package asset copies in Git; private derivative source review only.

```sh
python source/bake_jx3.py --archive /path/JX3-gltf.zip --f10 /path/F10-LinhKiem.zip --background /path/Godot_Golden_R01.png --out /tmp/f19-jx3
cp source/{render_f19_transfer.cpp,craft_layered.hpp} /tmp/f19-jx3/
cd /tmp/f19-jx3
g++ -O3 -ffast-math -march=native -std=c++17 render_f19_transfer.cpp -o render_transfer
./render_transfer $(seq 0 635) | ffmpeg -y -f rawvideo -pix_fmt rgb24 -r 60 -s 1280x720 -i - -c:v libx264 -preset veryfast -crf 19 -pix_fmt yuv420p silent.mp4
```

Use original R3 `sound_f19_r3.py OUTPUT.wav` then mux AAC. Optional existing `F19_LAYER_DIR` produces sampled straight RGBA and linear RGB16 emission; `export_layers.py RAW_DIR OUT_DIR` converts to PNG. Exact rendered result and shortcomings in manifest. Do not publish user-provided geometry, texture, derived sprites or video to a public repo without separate authorization/rights. No native/gameplay/Save/LOCK/HOLD/main changes.
