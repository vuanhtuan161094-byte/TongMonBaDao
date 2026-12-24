#!/bin/bash
# Run only in a private scratch copy of this folder with sibling inputs.
set -euo pipefail
test -z "$(find . -maxdepth 1 -name '*.FBX' -print -quit)"
printf '%s\n' \
  '8f77e7c19de694dbedf09f5a1e774fd43589d55fd1763df15a934f9268f18d0d  ../R8-Fit.blend' \
  'c3dd569df9671e386e945e91bf607abdc0b8c0193076236ecb0be54170e119ec  ../JX3-R8.blend' \
  '2ec0f70e169a925299d5c316fa686d84b335fa52f25aa5ade86d5724c7930844  ../regions.json' \
  '81556a07540d34e3a79b267c28135f6f65eabc6ac3b77d23ec7b59c9840d71fa  ../orig9.zip' \
  '01a601a38bde90fcb750f8b867750664d8cd78cdce3eebcd928e778e7730cca2  ../gl9.zip' | sha256sum -c -
unzip -j ../orig9.zip '*.FBX'
mkdir frames
blender -b -Y --python-exit-code 1 -P source.py
for script in map audit section shoulder; do
    blender -b -Y ../R8-Fit.blend --python-exit-code 1 -P "$script.py"
done
python3 compare9.py
blender -b -Y --python-exit-code 1 -P turn.py
blender -b -Y ../JX3-R8.blend --python-exit-code 1 -P cloth.py
python3 review.py
python3 verify.py
bash media.sh output
