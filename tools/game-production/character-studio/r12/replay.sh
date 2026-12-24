#!/usr/bin/env bash
set -euo pipefail
# Run from a fresh private copy of this folder. Keep all generated assets out of git.
sha256sum -c <<'SUMS'
c3dd569df9671e386e945e91bf607abdc0b8c0193076236ecb0be54170e119ec  ../JX3-R8.blend
2ec0f70e169a925299d5c316fa686d84b335fa52f25aa5ade86d5724c7930844  ../regions.json
c14e3e3e15edb153150df90c971278157902297ee2051315e790e0232688e6a5  ../r6/components.json
a925456b1a9889b6ed1aacee54f4d1726d60ce8947ebe0f8e5731bab1c5971d9  ../r11/marks.json
3fc010f2fc31b50974343469e295d3055723c1cad174817497f50a3a56c39852  tc.zip
SUMS
export OPENBLAS_NUM_THREADS=1 OMP_THREAD_LIMIT=1
unzip -jo tc.zip '*FBX_Pack/Animation/*IP.fbx' '*FBX_Pack/Animation/*Idle*.fbx'
blender -b -Y ../JX3-R8.blend --python-exit-code 1 -P capture.py
blender -b -Y --python-exit-code 1 -P blade.py
g++ -O3 -ffast-math -fopenmp -shared -fPIC raster.cpp -o raster.so
bash runfilm.sh
python3 intro.py
python3 finish.py
python3 verify.py
