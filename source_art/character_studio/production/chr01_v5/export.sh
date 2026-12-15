#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
game=../../../../godot
stage=$(mktemp -d)
out=$1
mkdir -p "$out/Web"
cp "$out"/{SE,SW,NE,NW}.png "$out/audit.json" proof.gd "$game/art/onegame_world_r2/pve_stone_clearing.webp" "$game/export_presets.cfg" "$stage"
sed 's|res://scenes/p3/p3_2_landscape_sect.tscn|res://proof.tscn|' "$game/project.godot" > "$stage/project.godot"
printf '[gd_scene format=3]\n[ext_resource type="Script" path="res://proof.gd" id="1"]\n[node name="CHR01" type="Node2D"]\nscript = ExtResource("1")\n' > "$stage/proof.tscn"
godot --headless --path "$stage" --import
godot --headless --path "$stage" --export-release Web "$out/Web/index.html"
