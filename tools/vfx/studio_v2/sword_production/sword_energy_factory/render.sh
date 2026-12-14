#!/usr/bin/env bash
set -euo pipefail
root=$(pwd)
lab="$root/tools/vfx/studio_v2/sword_production/sword_energy_factory"
out="$root/sword-energy-evidence"
master="$root/e01-r2-input"
mkdir -p "$out/source" "$out/videos" "$out/logs" "$out/receipts" "$out/frames"
(cd "$master" && sha256sum -c SHA256SUMS > "$out/logs/master-sha256.txt")
cache=$(mktemp -d); stage=$(mktemp -d)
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
python3 "$lab/factory.py" "$master/source" "$out/source" | tee "$out/logs/factory.log"
for name in SF_CHARGE SF_RING SF_BARRIER SF_WAKE SF_THRUST SF_RESIDUE; do
  (cd "$tool"; ./Effekseer -cui -in "$out/source/$name.efkproj" -o "$out/source/$name.efkefc" -e "$out/source/$name.efk") > "$out/logs/$name-export.log" 2>&1
  test -s "$out/source/$name.efkefc"
  test -s "$out/source/$name.efk"
done
cp "$root/tools/vfx/free_native_lab/effekseer_project.godot" "$stage/project.godot"
cp "$lab/capture.gd" "$stage/reference_capture.gd"
cat >"$stage/reference_capture.tscn" <<'TSCN'
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://reference_capture.gd" id="1"]
[node name="SwordEnergyFactory" type="Node2D"]
script = ExtResource("1")
TSCN
cp -r "$cache/EffekseerForGodot4-180_7/addons" "$stage/"
cp -r "$out/source" "$stage/energy"
godot --version | tee "$out/logs/godot-version.txt"
godot --headless --path "$stage" --import > "$out/logs/import.log" 2>&1
if grep -E 'SCRIPT ERROR|Parse Error' "$out/logs/import.log"; then exit 2; fi
for name in F01 F03 F05 F08 F10; do
  export FACTORY_RECEIPT="$out/receipts/$name.json"
  godot --path "$stage" --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --fixed-fps 60 --write-movie "$cache/$name.avi" --quit-after 380 -- --case="$name" > "$out/logs/$name.log" 2>&1
  grep -F FACTORY_DONE "$out/logs/$name.log"
  if grep -E 'SCRIPT ERROR|Parse Error' "$out/logs/$name.log"; then exit 3; fi
  ffmpeg -nostdin -hide_banner -loglevel error -y -i "$cache/$name.avi" -an -c:v libx264 -preset fast -crf 19 -pix_fmt yuv420p "$out/videos/$name.mp4"
  rm "$cache/$name.avi"
done
python3 "$lab/verify.py" "$out" | tee "$out/logs/verify.txt"
(cd "$out" && find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS)
