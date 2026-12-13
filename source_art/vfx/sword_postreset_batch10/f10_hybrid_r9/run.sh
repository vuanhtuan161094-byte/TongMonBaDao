#!/usr/bin/env bash
set -euo pipefail
export HOME=/work/home XDG_CACHE_HOME=/work/home/.cache XDG_CONFIG_HOME=/work/home/.config LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe
mkdir -p "$HOME" /out
G=/work/godot
P=/work/maneki
"$G" --version | tee /out/godot_version.txt
timeout 180 "$G" --headless --path "$P" --editor --import > /out/import.log 2>&1
: > /out/status.tsv
failed=0
for name in gather ribbon formation knot closure; do
  spec="res://f10_source/$name.vfx.json"
  mkdir -p "/out/$name"
  rc=0
  timeout 90 "$G" --headless --path "$P" --script res://addons/maneki_vfx/tools/validate.gd -- "$spec" > "/out/${name}_validate.log" 2>&1 || rc=$?
  printf '%s\tvalidate\t%s\n' "$name" "$rc" >> /out/status.tsv
  if [ "$rc" != 0 ]; then failed=1; continue; fi
  timeout 180 xvfb-run -a -s '-screen 0 1280x720x24' "$G" --path "$P" --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3 res://bake_f10.tscn -- "$spec" "/out/$name" 24 > "/out/${name}_bake.log" 2>&1 || rc=$?
  if [ "$rc" = 0 ] && ! test -s "/out/$name/receipt.json"; then rc=20; fi
  printf '%s\tcompatibility_source_bake\t%s\n' "$name" "$rc" >> /out/status.tsv
  if [ "$rc" != 0 ]; then failed=1; fi
done
python3 /work/prepare_review.py /out
cat /out/status.tsv
exit "$failed"
