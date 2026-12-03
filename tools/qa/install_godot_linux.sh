#!/usr/bin/env bash
# Shared pinned Linux installer. Same binary and checksum as existing CI.
set -euo pipefail
url="https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_linux.x86_64.zip"
sha="cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
curl --fail --location --retry 3 -o "$tmp/godot.zip" "$url"
printf '%s  %s\n' "$sha" "$tmp/godot.zip" | sha256sum --check --strict
unzip -q "$tmp/godot.zip" -d "$tmp"
sudo install -m 0755 "$tmp/Godot_v4.7.2-stable_linux.x86_64" /usr/local/bin/godot
