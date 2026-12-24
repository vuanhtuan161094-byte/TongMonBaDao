set -e
blender -t 2 -b -Y ../JX3-R8.blend --python-exit-code 1 -P studio.py >studio.log
blender -t 2 -b -Y private/JX3-R14.blend --python-exit-code 1 -P portable.py >portable.log
blender -t 2 -b -Y private/JX3-R14.blend --python-exit-code 1 -P reload.py >reload.log
