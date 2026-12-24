#!/usr/bin/env bash
# Run inside the extracted R18 folder next to the R17 private pack.
set -euo pipefail
export TMB_R18_PACK=$(realpath "$2/pack") TMB_R18_LINKS="$PWD/links" TMB_R18_FAST="$PWD/fast"
project=$(realpath "$1/godot")
sha256sum -c bridge.sha256
(cd "$2" && sha256sum -c pages.sha256)
mkdir -p fast
if ! test -e pack; then ln -s "$TMB_R18_PACK" pack; fi
test "$(realpath pack)" = "$TMB_R18_PACK"
python3 lod.py
godot --headless --path "$project" --import
for mode in opt6 fps70 duel crowd sequence; do
 export BENCH=0 CROWD=0 SEQUENCE=0 TRIAL=0 R18_OUT="$PWD/$mode"
 case "$mode" in opt6|fps70) export BENCH=1;; esac
 case "$mode" in crowd|fps70) export CROWD=1;; esac
 if test "$mode" = sequence; then export SEQUENCE=1; fi
 mkdir -p "$mode"
 godot --path "$project" --audio-driver Dummy --rendering-method gl_compatibility --disable-vsync --script "$PWD/combat.gd" >"$mode.log" 2>&1
 if grep -qE 'ERROR:|FAIL ' "$mode.log"; then exit 1; fi
done
bash encode.sh duel 540
bash encode.sh crowd 300
bash encode.sh sequence 1540
