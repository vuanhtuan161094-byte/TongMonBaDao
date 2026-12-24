#!/usr/bin/env bash
# Shared pinned Linux installer; optional archive cache is verified on every use.
set -euo pipefail
url="https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip"
sha="df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893"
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
sudo install -m 0755 "$tmp/Godot_v4.8-stable_linux.x86_64" /usr/local/bin/godot

version="$(godot --headless --version)"
[[ "$version" == 4.8.stable.official.* ]] || { echo "Unexpected Godot version: $version" >&2; exit 1; }
echo "GODOT_VERSION=$version"
