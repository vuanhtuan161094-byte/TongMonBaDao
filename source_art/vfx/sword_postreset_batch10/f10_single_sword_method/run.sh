#!/usr/bin/env bash
set -euo pipefail
export HOME=/work/home XDG_CACHE_HOME=/work/home/.cache XDG_CONFIG_HOME=/work/home/.config LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe
mkdir -p "$HOME" /out
G=/work/godot
P=/work/lab
"$G" --version | tee /out/godot_version.txt
python3 /work/bake_mesh.py --out /out | tee /out/mesh_bake.log
cp /out/jian.png /out/jian_roll_atlas.png "$P/source/"
timeout 240 "$G" --headless --path "$P" --editor --import > /out/import.log 2>&1
python3 /work/import_master.py --source /out/jian.png --out /out/studio --name jian --size 256 96 --anchor 256 96 --origin original --provenance 'original editable mesh and offline spectral material bake, source-only, exact workflow SHA' --sampling lanczos > /out/studio.log
python3 /work/prepare_g3_source_review.py --source /out/jian.png --motif-width 104 --out /out/jian_g3_104.png --manifest /out/jian_g3_104.json
python3 /work/prepare_g3_source_review.py --source /out/jian.png --motif-width 76 --out /out/jian_g3_76.png --manifest /out/jian_g3_76.json
for spec in single_jian; do
  timeout 90 "$G" --headless --path "$P" --script res://addons/maneki_vfx/tools/validate.gd -- "res://source/$spec.vfx.json" > "/out/${spec}_validate.log" 2>&1
done
: > /out/status.tsv
failed=0
for tag in maneki_dark maneki_light maneki_dark_close maneki_light_close; do
  mode="maneki"
  bg="${tag#maneki_}"
  rc=0
  timeout 180 xvfb-run -a -s '-screen 0 1280x720x24' "$G" --path "$P" --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 60 --write-movie "/out/$tag.avi" --quit-after 115 res://motion_review.tscn -- "$mode" "$bg" > "/out/$tag.log" 2>&1 || rc=$?
  if [ "$rc" = 0 ]; then
    if ! test -s "/out/$tag.avi" || ! test -s "/out/${tag}_receipt.json"; then rc=20; fi
  fi
  if [ "$rc" = 0 ]; then
    ffmpeg -hide_banner -loglevel error -y -i "/out/$tag.avi" -an -c:v libx264 -crf 17 -pix_fmt yuv420p -movflags +faststart "/out/$tag.mp4" || rc=$?
    if [ "$rc" = 0 ]; then rm -f "/out/$tag.avi"; fi
  fi
  printf '%s\t%s\n' "$tag" "$rc" >> /out/status.tsv
  if [ "$rc" != 0 ]; then failed=1; fi
done
python3 /work/review_native.py /out
cat /out/status.tsv
exit "$failed"
