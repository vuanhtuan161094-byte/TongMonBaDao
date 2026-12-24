#!/usr/bin/env bash
set -euo pipefail
# Run from a private working copy alongside a completed R14 bake.
export PYTHONPATH=../r14 OPENBLAS_NUM_THREADS=1 OMP_THREAD_LIMIT=1
mkdir -p out data
ln -sf ../r14/{*.npz,*.npy,raster.so,deer.glb,panels.py} .
cp project.godot.template project.godot
blender -t 2 -b --python-exit-code 1 -P rest.py
python3 build.py
godot --headless --fixed-fps 30 --quit-after 1466 -- --record >clean.log 2>&1
test "$(grep -c '^CLIP ' clean.log)" = 16
if grep -q 'ERROR' clean.log; then exit 1; fi
printf '%s\n' 14 13 12 15 {0..11} | xargs -P 6 -n1 python3 capture.py
python3 finish.py
ffmpeg -v error -xerror -i Kiem-Tu-R15.mp4 -f null -
