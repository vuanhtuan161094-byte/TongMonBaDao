#!/usr/bin/env bash
set -euo pipefail
# Run outside the source tree with a desktop display and the PR72 checkout as argument.
project="$(realpath "$1/godot")"
export TMB_R17_PACK="$PWD/pack"
sha256sum -c pages.sha256
godot --headless --path "$project" --import
for mode in hero grid; do
 export GRID=0 R17_OUT="$PWD/$mode"
 if test "$mode" = grid; then export GRID=1; fi
 mkdir -p "$mode"
 godot --path "$project" --audio-driver Dummy --rendering-method gl_compatibility --fixed-fps 30 --script "$PWD/record.gd" >"$mode.log" 2>&1
 bash encode.sh "$mode" "$mode.mp4"
done
