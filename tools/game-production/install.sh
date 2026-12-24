#!/usr/bin/env bash
set -euo pipefail
profile="${1:-all}"
root="${GAME_TOOLCHAIN_HOME:-$HOME/.cache/game-production-v2}"
case "$profile" in core|art|all) ;; *) exit 2;; esac
sudo apt-get update -qq
sudo apt-get install -y -qq python3-venv ffmpeg imagemagick webp pngquant optipng libvips-tools jq ripgrep
"${GAME_TOOLCHAIN_PYTHON:-python3}" -m venv "$root/venv"
"$root/venv/bin/python" -m pip install --disable-pip-version-check -r "$(dirname "$0")/requirements.txt"
"$root/venv/bin/python" -m playwright install --with-deps chromium
if [[ "$profile" != core ]]; then
  sudo apt-get install -y -qq tiled inkscape xvfb xauth libx11-6 libxi6 libxrender1 libxfixes3 libxkbcommon0 libsm6 libgl1
  version=5.3.0
  release=https://download.blender.org/release/Blender5.3
  archive="blender-$version-linux-x64.tar.xz"
  dest="$root/blender-$version"
  mkdir -p "$root/downloads" "$root/bin"
  curl -fsSL --retry 3 "$release/blender-$version.sha256" -o "$root/downloads/blender-$version.sha256"
  if ! test -s "$root/downloads/$archive"; then
    curl -fsSL --retry 3 "$release/$archive" -o "$root/downloads/$archive.part"
    mv "$root/downloads/$archive.part" "$root/downloads/$archive"
  fi
  (cd "$root/downloads" && awk -v name="$archive" '$2 == name || $2 == "*" name {print}' "blender-$version.sha256" | sha256sum --check --strict)
  if ! test -x "$dest/blender"; then
    mkdir -p "$dest"
    tar -xf "$root/downloads/$archive" -C "$dest" --strip-components=1
  fi
  ln -sfn "$dest/blender" "$root/bin/blender"
  "$root/bin/blender" --version | sed -n '1p'
fi
if [[ "$profile" == all ]]; then
  mkdir -p "$root/web"
  npm install --prefix "$root/web" --no-save --package-lock=false phaser@3.90.0 pixi.js@8.8.1
fi
echo "GAME_TOOLCHAIN_HOME=$root"
