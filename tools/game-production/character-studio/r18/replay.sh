#!/usr/bin/env bash
# Execute the version in PR72 from a fresh private working directory.
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
r17=$(realpath "$2")
r18=$(realpath "${3:-.}")
python3 "$src/review.py" --source "$r17" "$r18"
for path in opt6 fps70 duel crowd sequence fast; do
 if [[ -e "$path" || -L "$path" ]]; then echo "Use fresh output directory: $path exists" >&2; exit 1; fi
done
if [[ "$r18" != "$PWD" ]]; then ln -s "$r18/links" links; fi
export TMB_R18_PACK=$(realpath "$2/pack") TMB_R18_LINKS="$PWD/links" TMB_R18_FAST="$PWD/fast"
project=$(realpath "$1/godot")
test "$(realpath links)" = "$(realpath "$r18/links")"
mkdir -p fast
if ! test -e pack; then ln -s "$TMB_R18_PACK" pack; fi
test "$(realpath pack)" = "$TMB_R18_PACK"
python3 "$src/lod.py"
godot --headless --path "$project" --import
for mode in opt6 fps70 duel crowd sequence; do
 export BENCH=0 CROWD=0 SEQUENCE=0 TRIAL=0 R18_OUT="$PWD/$mode"
 case "$mode" in opt6|fps70) export BENCH=1;; esac
 case "$mode" in crowd|fps70) export CROWD=1;; esac
 if test "$mode" = sequence; then export SEQUENCE=1; fi
 mkdir -p "$mode"
 godot --path "$project" --audio-driver Dummy --rendering-method gl_compatibility --disable-vsync --script "$src/combat.gd" >"$mode.log" 2>&1
 if grep -qE 'ERROR:|FAIL ' "$mode.log"; then exit 1; fi
done
bash "$src/encode.sh" duel 540
bash "$src/encode.sh" crowd 300
bash "$src/encode.sh" sequence 1540

python3 "$src/review.py" --review . > review.json.tmp
mv review.json.tmp review.json
cat review.json
