#!/usr/bin/env bash
set -euo pipefail
root=$(pwd)
lab="$root/tools/vfx/studio_v2/sword_production/f01_refoundation_3d"
out="$root/f01-refoundation-evidence";master="$root/f01-r2-input";blender="$root/f01-3d-input"
mkdir -p "$out/source" "$out/videos" "$out/logs" "$out/receipts" "$out/frames"
(cd "$master" && sha256sum -c SHA256SUMS > "$out/logs/master-sha256.txt")
cache=$(mktemp -d);stage=$(mktemp -d)
trap 'rm -rf "$cache" "$stage"' EXIT
export LIBGL_ALWAYS_SOFTWARE=1
export XDG_RUNTIME_DIR="$cache/xdg"
mkdir -m700 "$XDG_RUNTIME_DIR"
curl -fLsS --retry 2 https://github.com/effekseer/Effekseer/releases/download/1807/Effekseer1.80.7Linux.zip -o "$cache/editor.zip"
curl -fLsS --retry 2 https://github.com/effekseer/EffekseerForGodot4/releases/download/1.80.7/EffekseerForGodot4-180_7.zip -o "$cache/plugin.zip"
echo "462a18b289ebee09a792d38f7d5824c5333c0559aff29cb76ddfcf401c9a0505  $cache/editor.zip" | sha256sum -c -
echo "581e02b4ad773df39674c6c5d57bc6c132adf6fe38ae60a75bf230f251d56fef  $cache/plugin.zip" | sha256sum -c -
unzip -q "$cache/editor.zip" -d "$cache/editor"
unzip -q "$cache/plugin.zip" -d "$cache"
tool="$cache/editor/Effekseer1.80.7Linux/Tool/bin"
python3 "$lab/bake_native.py" "$master/source" "$blender" "$out/source" | tee "$out/logs/author.log"
cp "$blender/blender_manifest.json" "$out/blender_manifest.json"
effects="F01_L02_COAT F01_L03_SEAL F01_L04_GATHER F01_L05_RIBBON F01_L06_CUT F01_L07_EDGE F01_L08_CONTACT F01_L09_DECAY"
for name in $effects; do
  (cd "$tool"; ./Effekseer -cui -in "$out/source/$name.efkproj" -o "$out/source/$name.efkefc" -e "$out/source/$name.efk") > "$out/logs/$name-export.log" 2>&1
  test -s "$out/source/$name.efkefc";test -s "$out/source/$name.efk"
done
cp "$root/tools/vfx/free_native_lab/effekseer_project.godot" "$stage/project.godot"
cp "$lab/capture.gd" "$stage/reference_capture.gd"
cat >"$stage/reference_capture.tscn" <<'TSCN'
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://reference_capture.gd" id="1"]
[node name="F01Individual" type="Node2D"]
script = ExtResource("1")
TSCN
cp -r "$cache/EffekseerForGodot4-180_7/addons" "$stage/"
cp -r "$out/source" "$stage/energy"
as48="$root/godot/labs/character_family/aschar_v9_batch1"
atlas="$as48/assets/atlases/AS48_attack_front_consistency_v2_atlas.png"
sword="$as48/assets/weapons/AS48_KIEMTU_JIAN_CANDIDATE.png"
socket="$as48/meta/AS48_ATTACK_FRONT_SOCKET_V9_3.json"
test "$(git hash-object "$atlas")" = 21b0a0742c63d77b3e5979ff5526da8aa1db1de2
test "$(git hash-object "$sword")" = 134101c95d4cd9a4b8261400d9f64889ed2d7942
test "$(git hash-object "$socket")" = 321b22589eb3eb6e80b346d415a7ef001dc162f2
mkdir -p "$stage/actor"
cp "$atlas" "$sword" "$socket" "$stage/actor/"
sed -E 's@res://labs/character_family/aschar_v9_batch1/(assets/atlases/|assets/weapons/|meta/)@res://actor/@g' "$root/godot/labs/combat_lab/sword_batch6_20261124/f01_sharp_energy/performer.gd" > "$stage/actor/performer.gd"
sha256sum "$atlas" "$sword" "$socket" > "$out/logs/held-reference-sha256.txt"
godot --version | tee "$out/logs/godot-version.txt"
godot --headless --path "$stage" --import > "$out/logs/import.log" 2>&1
if grep -E 'SCRIPT ERROR|Parse Error' "$out/logs/import.log"; then exit 2; fi
render() {
  name="$1";mode="$2";stem="$name-$mode"
  export F01_RECEIPT="$out/receipts/$stem.json"
  godot --path "$stage" --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --fixed-fps 60 --write-movie "$cache/$stem.avi" --quit-after 260 -- --case="$name" --mode="$mode" > "$out/logs/$stem.log" 2>&1
  grep -F F01_DONE "$out/logs/$stem.log"
  if grep -E 'SCRIPT ERROR|Parse Error' "$out/logs/$stem.log"; then exit 3; fi
  ffmpeg -nostdin -hide_banner -loglevel error -y -i "$cache/$stem.avi" -an -c:v libx264 -preset fast -crf 19 -pix_fmt yuv420p "$out/videos/$stem.mp4"
  rm "$cache/$stem.avi"
}
for name in $effects; do render "$name" slow;done
render F01_COMPOSITE_HIT slow
render F01_COMPOSITE_HIT fast
render F01_COMPOSITE_HIT light
render F01_COMPOSITE_MISS slow
python3 "$lab/verify.py" "$out" | tee "$out/logs/verify.txt"
(cd "$out" && find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS)
