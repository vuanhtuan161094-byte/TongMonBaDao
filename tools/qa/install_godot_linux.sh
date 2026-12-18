#!/usr/bin/env bash
# Shared pinned Linux installer; optional archive cache is verified on every use.
set -euo pipefail
url="https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_linux.x86_64.zip"
sha="cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
archive="${TMB_GODOT_ARCHIVE:-$tmp/godot.zip}"
verify() { printf '%s  %s\n' "$sha" "$1" | sha256sum --check --strict; }
if test -s "$archive" && verify "$archive"; then
  echo "H08_GODOT_ARCHIVE verified_cache_hit bytes=$(stat -c%s "$archive")"
else
  curl --fail --location --retry 3 -o "$tmp/download.zip" "$url"
  verify "$tmp/download.zip"
  mkdir -p "$(dirname "$archive")"
  cp "$tmp/download.zip" "$archive"
  echo "H08_GODOT_ARCHIVE verified_download bytes=$(stat -c%s "$archive")"
fi
verify "$archive"
unzip -q "$archive" -d "$tmp"
sudo install -m 0755 "$tmp/Godot_v4.7.2-stable_linux.x86_64" /usr/local/bin/godot
