#!/usr/bin/env bash
set -euo pipefail
root=$(pwd)
out="$root/e01-energy-evidence"
lab="$root/tools/vfx/studio_v2/sword_production/e01_energy_master"
jade="$root/source_art/vfx/jade_current"
mkdir -p "$out/source" "$out/videos" "$out/frames" "$out/logs" "$out/editor"
cache=$(mktemp -d)
stage=$(mktemp -d)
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
if [[ ${E01_ATLAS_R2:-0} == 1 ]]; then
  python3 "$lab/author_r2.py" "$jade" "$out/source" "$root/source_art/vfx/sword_bc01_art_production/modular_r2/e01_r2/atlas/AT01_ENERGY_clean.png" | tee "$out/logs/author.log"
else
  python3 "$lab/author.py" "$jade" "$out/source" | tee "$out/logs/author.log"
fi
# MaterialEditor has no batch-save switch. Open each graph in real GUI under
# Xvfb, use the actual Save shortcut and require rebuilt compiled material.
for layer in L01 L02 L03 L04 L05 L06; do
  mat="$out/source/$layer/Materials/Energy.efkmat"
  cp "$mat" "$cache/$layer.before"
  saved=0
  # The GUI occasionally misses Ctrl+S during startup. Retry a clean editor
  # process, rather than bypassing the compiled material proof.
  for launch in 1 2 3; do
    cp "$cache/$layer.before" "$mat"
    if (
      cd "$tool" || exit 1
      ./EffekseerMaterialEditor "$mat" > "$out/logs/$layer-editor-$launch.log" 2>&1 &
      pid=$!
      trap 'kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true' EXIT
      wid=$(timeout 25 xdotool search --sync --onlyvisible --pid "$pid" | tail -1 || true)
      if [[ -z "$wid" ]]; then
        wid=$(timeout 20 xdotool search --sync --onlyvisible --name 'Effekseer' | tail -1 || true)
      fi
      [[ -n "$wid" ]] || exit 1
      sleep 4
      for attempt in 1 2 3 4; do
        xdotool windowfocus --sync "$wid" || exit 1
        xdotool key --clearmodifiers ctrl+s || exit 1
        sleep 3
        if python3 "$lab/check_material.py" "$mat" "$cache/$layer.before" >> "$out/logs/material-saves.log" 2>&1; then
          import -window "$wid" "$out/editor/$layer.png" || true
          exit 0
        fi
      done
      import -window "$wid" "$out/editor/$layer-failed-$launch.png" || true
      exit 1
    ); then
      saved=1
      break
    fi
    echo "MATERIAL_EDITOR_RETRY $layer launch=$launch" | tee -a "$out/logs/material-saves.log"
  done
  [[ "$saved" -eq 1 ]] || { echo "Material Editor failed all launches for $layer"; exit 1; }
  python3 "$lab/check_material.py" "$mat" "$cache/$layer.before" | tee -a "$out/logs/material-saves.log"
done
for name in E01_L01 E01_L02 E01_L03 E01_L04 E01_L05 E01_L06 E01_COMPOSITE; do
  (cd "$tool"; ./Effekseer -cui -in "$out/source/$name.efkproj" -o "$out/source/$name.efkefc" -e "$out/source/$name.efk") > "$out/logs/$name-export.log" 2>&1
  test -s "$out/source/$name.efkefc"
  test -s "$out/source/$name.efk"
done
cp "$root/tools/vfx/free_native_lab/effekseer_project.godot" "$stage/project.godot"
cp "$lab/reference_capture.gd" "$stage/reference_capture.gd"
cat >"$stage/reference_capture.tscn" <<'TSCN'
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://reference_capture.gd" id="1"]
[node name="E01EnergyMaster" type="Node2D"]
script = ExtResource("1")
TSCN
cp -r "$cache/EffekseerForGodot4-180_7/addons" "$stage/"
cp -r "$out/source" "$stage/energy"
godot --version | tee "$out/logs/godot-version.txt"
godot --headless --path "$stage" --import > "$out/logs/import.log" 2>&1
if grep -E 'SCRIPT ERROR|Parse Error' "$out/logs/import.log"; then exit 2; fi
render() {
  name="$1"
  mode="$2"
  stem="$name-$mode"
  godot --path "$stage" --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --fixed-fps 60 --write-movie "$cache/$stem.avi" --quit-after 260 -- --case="$name" --mode="$mode" > "$out/logs/$stem.log" 2>&1
  grep -F E01_ENERGY_DONE "$out/logs/$stem.log"
  if grep -E 'SCRIPT ERROR|Parse Error' "$out/logs/$stem.log"; then exit 3; fi
  ffmpeg -nostdin -hide_banner -loglevel error -y -i "$cache/$stem.avi" -an -c:v libx264 -preset fast -crf 19 -pix_fmt yuv420p "$out/videos/$stem.mp4"
  rm "$cache/$stem.avi"
  ffmpeg -nostdin -hide_banner -loglevel error -y -ss 0.18 -i "$out/videos/$stem.mp4" -frames:v 1 "$out/frames/$stem.png"
}
for id in L01 L02 L03 L04 L05 L06; do render "E01_$id" slow; done
render E01_COMPOSITE slow
render E01_COMPOSITE light
render E01_COMPOSITE fast
python3 "$lab/verify.py" "$out" | tee "$out/logs/verify.txt"
(cd "$out" && find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS)
