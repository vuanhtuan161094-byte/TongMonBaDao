#!/usr/bin/env bash
set -euo pipefail
root=$(pwd)
out="$root/e01-normal-evidence"
mkdir -p "$out"
stage=$(mktemp -d)
cache=$(mktemp -d)
trap 'rm -rf "$stage" "$cache"' EXIT
lab="$root/tools/vfx/studio_v2/sword_production/e01_normal_attack"
src="$root/source_art/vfx/sword_bc01_art_production/painted_r1"
jade="$root/source_art/vfx/jade_current"
mkdir -p "$stage/actor" "$stage/art"
cp "$root/tools/vfx/free_native_lab/effekseer_project.godot" "$stage/project.godot"
cp "$lab/reference_capture.gd" "$stage/reference_capture.gd"
cat >"$stage/reference_capture.tscn" <<'TSCN'
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://reference_capture.gd" id="1"]
[node name="E01NormalAttack" type="Node2D"]
script = ExtResource("1")
TSCN
cp -r "$jade"/{Jade.efkefc,Materials,Texture} "$stage/"
curl -fLsS --retry 2 https://github.com/effekseer/EffekseerForGodot4/releases/download/1.80.7/EffekseerForGodot4-180_7.zip -o "$cache/plugin.zip"
echo "581e02b4ad773df39674c6c5d57bc6c132adf6fe38ae60a75bf230f251d56fef  $cache/plugin.zip" | sha256sum -c -
unzip -q "$cache/plugin.zip" -d "$cache"
cp -r "$cache/EffekseerForGodot4-180_7/addons" "$stage/"
as48="$root/godot/labs/character_family/aschar_v9_batch1"
cp "$as48/assets/atlases/AS48_attack_front_consistency_v2_atlas.png" "$stage/actor/"
cp "$as48/assets/weapons/AS48_KIEMTU_JIAN_CANDIDATE.png" "$stage/actor/"
cp "$as48/meta/AS48_ATTACK_FRONT_SOCKET_V9_3.json" "$stage/actor/"
cp "$root/godot/art/onegame_world_r2/pve_stone_clearing.webp" "$stage/actor/"
cp "$root/godot/assets/p3/vfx/factory_r2/9d2c9ea4656e_impact_master.webp" "$stage/art/impact.webp"
sed -E 's@res://labs/character_family/aschar_v9_batch1/(assets/atlases/|assets/weapons/|meta/)@res://actor/@g' "$root/godot/labs/combat_lab/sword_batch6_20261124/f01_sharp_energy/performer.gd" > "$stage/actor/performer.gd"
python3 "$lab/prepare_art.py" "$src" "$stage/art" | tee "$out/source-art.log"
godot --version | tee "$out/godot-version.txt"
grep -F '4.7.2.stable' "$out/godot-version.txt"
godot --headless --path "$stage" --import > "$out/import.log" 2>&1
if grep -E 'SCRIPT ERROR|Parse Error' "$out/import.log"; then exit 2; fi
export LIBGL_ALWAYS_SOFTWARE=1
export XDG_RUNTIME_DIR="$cache/xdg"
mkdir -m700 "$XDG_RUNTIME_DIR"
for tier in 0 1 2; do
  case "$tier" in 0) age=nhan;; 1) age=tien;; 2) age=than;; esac
  for mode in normal slow; do
    name="$age-$mode"
    export E01_RECEIPT="$out/$name.json"
    xvfb-run -a -s "-screen 0 1280x720x24" godot --path "$stage" --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --fixed-fps 60 --write-movie "$cache/$name.avi" --quit-after 500 -- --tier="$tier" --mode="$mode" > "$out/$name.log" 2>&1
    grep -F E01_FINISHED "$out/$name.log"
    if grep -E 'SCRIPT ERROR|Parse Error' "$out/$name.log"; then exit 3; fi
    test -s "$E01_RECEIPT"
    ffmpeg -nostdin -hide_banner -loglevel error -y -i "$cache/$name.avi" -an -c:v libx264 -preset fast -crf 19 -pix_fmt yuv420p "$out/$name.mp4"
    rm "$cache/$name.avi"
    stamp=4.116
    if [[ "$mode" == slow ]]; then stamp=0.52; fi
    ffmpeg -nostdin -hide_banner -loglevel error -y -ss "$stamp" -i "$out/$name.mp4" -frames:v 1 "$out/$name.png"
  done
done
python3 "$lab/verify.py" "$out" | tee "$out/receipt-summary.txt"
(cd "$out" && find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS)
