#!/usr/bin/env bash
set -euo pipefail
root=$(pwd)
out="$root/jade-f01-evidence"
mkdir -p "$out"
source="$root/source_art/vfx/jade_current"
export JADE_CACHE="${RUNNER_TEMP:-/tmp}/jade-cache"
bash "$source/restore.sh" | tee "$out/effekseer-roundtrip.log"
stage=$(mktemp -d)
mkdir -p "$stage/actor"
cp "$root/tools/vfx/free_native_lab/effekseer_project.godot" "$stage/project.godot"
sed 's/type="Node"/type="Node2D"/' "$root/tools/vfx/free_native_lab/reference_capture.tscn" > "$stage/reference_capture.tscn"
cp "$root/tools/vfx/studio_v2/sword_production/jade_application/"{reference_capture.gd,light_core_2d.gdshader} "$stage/"
cp -r "$source"/{Jade.efkefc,Materials,Texture} "$stage/"
cp -r "$JADE_CACHE/EffekseerForGodot4-180_7/addons" "$stage/"
as48="$root/godot/labs/character_family/aschar_v9_batch1"
cp "$as48/assets/atlases/AS48_attack_front_consistency_v2_atlas.png" "$stage/actor/"
cp "$as48/assets/weapons/AS48_KIEMTU_JIAN_CANDIDATE.png" "$stage/actor/"
cp "$as48/meta/AS48_ATTACK_FRONT_SOCKET_V9_3.json" "$stage/actor/"
cp "$root/godot/art/onegame_world_r2/pve_stone_clearing.webp" "$stage/actor/"
sed -E 's@res://labs/character_family/aschar_v9_batch1/(assets/atlases/|assets/weapons/|meta/)@res://actor/@g' "$root/godot/labs/combat_lab/sword_batch6_20261124/f01_sharp_energy/performer.gd" > "$stage/actor/performer.gd"
python3 - "$root/godot/export_presets.cfg" "$stage/export_presets.cfg" <<'PY'
import sys,re
s=open(sys.argv[1]).read()
s=re.sub(r'(?m)^exclude_filter=.*$', 'exclude_filter=""',s)
s=re.sub(r'(?m)^include_filter=.*$', 'include_filter="*.json,*.efkmat,*.efkefc"',s)
s=s.replace('variant/extensions_support=false','variant/extensions_support=true')
open(sys.argv[2],'w').write(s)
PY
template="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/4.7.2.stable/web_dlink_nothreads_release.zip"
mkdir -p "$(dirname "$template")"
curl -fLsS --retry 2 https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz -o "$JADE_CACHE/templates.tpz"
unzip -p "$JADE_CACHE/templates.tpz" templates/web_dlink_nothreads_release.zip > "$template"
echo "555acaddcfde759a431f326a244cb7e20209ef534f7d221b3e2f10879821d8ee  $template" | sha256sum -c -
mkdir -p "$out/Web"
godot --version | tee "$out/godot-version.txt"
godot --headless --path "$stage" --import 2>&1 | tee "$out/import.log"
godot --headless --path "$stage" --export-release Web "$out/Web/index.html" 2>&1 | tee "$out/export.log"
test -s "$out/Web/libeffekseer.nothreads.wasm"
python3 -m http.server 8765 --bind 127.0.0.1 --directory "$out/Web" >"$out/http.log" 2>&1 &
server=$!
trap 'kill "$server" 2>/dev/null || true' EXIT
python3 "$root/tools/vfx/studio_v2/sword_production/jade_application/capture.py" "$out"
(cd "$out" && find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS)
