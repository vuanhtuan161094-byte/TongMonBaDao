#!/usr/bin/env bash
# Use clean adjacent private copies of r12 and r13. Run from r13.
set -euo pipefail
export OPENBLAS_NUM_THREADS=1 OMP_THREAD_LIMIT=1
sed -n '/^sha256sum/,/^SUMS$/p' ../r12/replay.sh | (cd ../r12 && bash -e)
for x in ../r12/{*.npz,*.npy,raster.so}; do ln -sf "$x" .; done
seq 0 11 | xargs -n1 -P4 python3 take.py
python3 qa.py >qa.json
python3 rig.py
bash bake.sh
blender -t 2 -b -Y private/JX3-R13.blend --python-exit-code 1 -P bend.py >bend.log
seq 0 15 | xargs -n1 -P6 python3 compare.py
python3 finish.py
python3 check_movie.py
