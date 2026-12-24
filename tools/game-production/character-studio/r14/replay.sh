#!/usr/bin/env bash
set -euo pipefail
# Private r12, r13 and r14 sibling directories. Reuse R12 arrays and pinned sources.
export OPENBLAS_NUM_THREADS=1 OMP_THREAD_LIMIT=1
sed -n '/^sha256sum/,/^SUMS$/p' ../r12/replay.sh | (cd ../r12 && bash -e)
echo "38e6ab533258c65d242ac473cdf35a0f52c3b01a761de4b8ac61cf061c128231  deer.glb" | sha256sum -c
for x in ../r12/{*.npz,*.npy}; do ln -sf "$x" .; done
ln -sf ../r13/support.py .
mkdir -p out
g++ -O3 -ffast-math -fopenmp -shared -fPIC raster.cpp -o raster.so
blender -b -t 3 --python-exit-code 1 -P animal.py
bash package.sh
blender -t 2 -b -Y private/JX3-R14.blend --python-exit-code 1 -P mount_check.py
bash render_all.sh
python3 finish.py
ffmpeg -v error -xerror -i Kiem-Tu-R14.mp4 -f null -
