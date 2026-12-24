#!/usr/bin/env bash
set -euo pipefail
root="${GAME_TOOLCHAIN_HOME:-$HOME/.cache/game-production-v2}"
version="${TMB_BLENDER_VERSION:-5.3.1}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo 'Expected exact x.y.z release' >&2; exit 2; }
series="${version%.*}"
release="https://download.blender.org/release/Blender$series"
archive="blender-$version-linux-x64.tar.xz"
dest="$root/blender-$version"
mkdir -p "$root/downloads" "$root/bin"
# A version-specific official checksum must exist, and the archive must match it.
curl -fsSL --retry 3 "$release/blender-$version.sha256" -o "$root/downloads/blender-$version.sha256.part"
mv "$root/downloads/blender-$version.sha256.part" "$root/downloads/blender-$version.sha256"
expected="$(awk -v n="$archive" '$2 == n || $2 == "*"n {print $1}' "$root/downloads/blender-$version.sha256")"
[[ "$expected" =~ ^[0-9a-fA-F]{64}$ ]] || { echo 'Missing or ambiguous official checksum' >&2; exit 2; }
if ! test -s "$root/downloads/$archive"; then
  curl -fsSL --retry 3 "$release/$archive" -o "$root/downloads/$archive.part"
  printf '%s  %s\n' "$expected" "$root/downloads/$archive.part" | sha256sum --check --strict
  mv "$root/downloads/$archive.part" "$root/downloads/$archive"
fi
printf '%s  %s\n' "$expected" "$root/downloads/$archive" | sha256sum --check --strict
if ! test -x "$dest/blender"; then
  stage="$(mktemp -d "$root/.blender-$version.XXXXXX")"
  trap 'rm -rf -- "$stage"' EXIT
  tar -xf "$root/downloads/$archive" -C "$stage" --strip-components=1
  test -x "$stage/blender"
  test ! -e "$dest"
  mv "$stage" "$dest"
fi
actual="$(env -u LD_PRELOAD "$dest/blender" --version | sed -n '1p')"
[[ "$actual" == "Blender $version" || "$actual" == "Blender $version LTS" ]] || { echo "Version mismatch: $actual" >&2; exit 3; }
env -u LD_PRELOAD "$dest/blender" -b --factory-startup --disable-autoexec --python-exit-code 1 --python-expr "import bpy; assert bpy.app.version_string.split()[0] == '$version'; print('TMB_BLENDER_BPY_OK', bpy.app.version_string)"
# Do not alter the current executable link until version and bpy actually pass.
ln -sfn "$dest/blender" "$root/bin/blender"
printf '%s\n' "$actual"
