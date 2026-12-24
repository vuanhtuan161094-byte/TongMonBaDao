#!/bin/bash
# Work in a fresh private folder. The three parent inputs are from R8.
set -euo pipefail
mkdir frames output
run_blender() {
    local job="$1"
    local scene="$2"
    shift 2
    blender -b -Y "$scene" --python-exit-code 1 -P "$job.py" -- "$@"
}
run_blender extract ../JX3-R8.blend
run_blender landmarks ../R8-Fit.blend
python3 adapt.py
python3 surface.py
python3 skin.py
blender -b -Y --python-exit-code 1 -P build.py
run_blender joints JX3-R11.blend
python3 inside.py
run_blender distance JX3-R11.blend
run_blender sweep JX3-R11.blend
python3 verify.py
for pass in board compare limbs film detail; do
    run_blender shots JX3-R11.blend "$pass"
done
for pass in boards film detail; do
    bash media.sh output "$pass"
done
cp JX3-R11-74Xuong.csv output/
zip -q output/JX3-R11-Source.zip JX3-R11.blend HUONG-DAN.md JX3-R11-74Xuong.csv report.json inside.json sweep.json marks.json alignment.json limbs.json
unzip -tq output/JX3-R11-Source.zip
