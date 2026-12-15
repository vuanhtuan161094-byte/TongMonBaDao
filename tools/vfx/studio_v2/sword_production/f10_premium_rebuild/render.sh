#!/usr/bin/env bash
set -euo pipefail
root=$(pwd)
lab="$root/tools/vfx/studio_v2/sword_production/f10_premium_rebuild"
out="$root/f10-rebuild-evidence"
mkdir -p "$out/source" "$out/Web" "$out/logs"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/actor"
cp "$lab"/{project.godot,f10.tscn,f10_composite.gd,blade_flow.gdshader,ribbon.gdshader,pillar.gdshader,timeline.json} "$stage/"
cp "$root/source_art/vfx/sp01_a/jade-blade.png" "$stage/blade.png"
cp "$root/godot/labs/combat_lab/sword_batch6_20261124/source/sword_05_24f.png" "$stage/impact_atlas.png"
as48="$root/godot/labs/character_family/aschar_v9_batch1"
cp "$as48/assets/atlases/AS48_attack_front_consistency_v2_atlas.png" "$stage/actor/"
cp "$as48/assets/weapons/AS48_KIEMTU_JIAN_CANDIDATE.png" "$stage/actor/"
cp "$as48/meta/AS48_ATTACK_FRONT_SOCKET_V9_3.json" "$stage/actor/"
cp "$root/godot/art/onegame_world_r2/pve_stone_clearing.webp" "$stage/actor/"
sed -E 's@res://labs/character_family/aschar_v9_batch1/(assets/atlases/|assets/weapons/|meta/)@res://actor/@g' "$root/godot/labs/combat_lab/sword_batch6_20261124/f01_sharp_energy/performer.gd" > "$stage/actor/performer.gd"
sed -E 's/^exclude_filter=.*/exclude_filter=""/;s/^include_filter=.*/include_filter="*.json"/' "$root/godot/export_presets.cfg" > "$stage/export_presets.cfg"
cp -r "$stage"/. "$out/source/"
cp "$lab/README.md" "$out/source/"
godot --version | tee "$out/logs/version.txt"
godot --headless --path "$stage" --import >"$out/logs/import.log" 2>&1
if grep -Ei 'SCRIPT ERROR|Parse Error|Shader compilation failed' "$out/logs/import.log"; then exit 2; fi
render(){
 local name="$1"; shift
 godot --path "$stage" --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --fixed-fps 60 --write-movie "$stage/$name.avi" --quit-after 600 -- --capture "$@" >"$out/logs/$name.log" 2>&1
 grep -F 'F10_REBUILD_READY swords=108 ribbons=4 waves=4' "$out/logs/$name.log"
 grep -F 'F10_REBUILD_DONE frames=600' "$out/logs/$name.log"
 if grep -Ei 'SCRIPT ERROR|Parse Error|Shader compilation failed' "$out/logs/$name.log"; then exit 3; fi
 ffmpeg -nostdin -v error -y -i "$stage/$name.avi" -an -c:v libx264 -crf 18 -pix_fmt yuv420p "$out/$name.mp4"
 rm "$stage/$name.avi"
}
render F10_Premium_Rebuild_Close
render F10_Premium_Rebuild_Slow --slow
for time in 0.65 1.22 1.70 2.22 2.76 3.32 3.85 4.55; do
 ffmpeg -v error -y -ss "$time" -i "$out/F10_Premium_Rebuild_Close.mp4" -frames:v 1 "$out/frame-$time.png"
done
template_dir="$HOME/.local/share/godot/export_templates/4.7.2.stable"
mkdir -p "$template_dir"
curl -fLsS --retry 2 https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz -o "$stage/templates.tpz"
unzip -p "$stage/templates.tpz" templates/web_nothreads_release.zip > "$template_dir/web_nothreads_release.zip"
test -s "$template_dir/web_nothreads_release.zip"
godot --headless --path "$stage" --export-release Web "$out/Web/index.html" >"$out/logs/web-export.log" 2>&1
test -s "$out/Web/index.wasm"
(cd "$out" && find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS)
