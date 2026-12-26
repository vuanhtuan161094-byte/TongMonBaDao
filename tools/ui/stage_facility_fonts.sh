#!/usr/bin/env bash
set -euo pipefail
# Ubuntu packaged Noto (SIL OFL), same faces for Godot capture and Web export.
# No changes to the map or underlying game state.
cd "$(dirname "$0")/../.."
if [[ ! -s /usr/share/fonts/truetype/noto/NotoSans-Regular.ttf || ! -s /usr/share/fonts/truetype/noto/NotoSerif-Bold.ttf ]]; then
  sudo apt-get update -qq
  sudo apt-get install -y -qq fonts-noto-core
fi
target=godot/art/uiux/fonts
mkdir -p "$target"
for name in NotoSans-Regular.ttf NotoSans-Bold.ttf NotoSerif-Bold.ttf; do
  install -m 0644 "/usr/share/fonts/truetype/noto/$name" "$target/$name"
  test -s "$target/$name"
done
if [[ -f /usr/share/doc/fonts-noto-core/copyright ]]; then
  cp /usr/share/doc/fonts-noto-core/copyright "$target/NOTICES.txt"
fi
# Owner-approved display face, opt-in review build staging until native acceptance.
# The Web runtime has no network font fetch.
if [[ "${TMB_CJ09_FONT_CANDIDATE:-}" == charm ]]; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  base=https://raw.githubusercontent.com/google/fonts/ba5b6e57f9ba58c967fbe54dafb5eaa12fcc77c9/ofl/charm
  curl --fail --silent --show-error --location "$base/Charm-Bold.ttf" -o "$tmp/Charm-Bold.ttf"
  curl --fail --silent --show-error --location "$base/OFL.txt" -o "$tmp/OFL.txt"
  test "$(git hash-object "$tmp/Charm-Bold.ttf")" = 975aa923642c830f2fddfd9d5d7ba7e4f80659ed
  printf '%s  %s\n' 6e1fa92fda7ab74fcce8ed5d7a9de10a0fb43d777590e8ef9f6931da6e932481 "$tmp/Charm-Bold.ttf" | sha256sum -c -
  test "$(git hash-object "$tmp/OFL.txt")" = d5578cb38ede47b23ad26b9dbfb82274fead74cf
  install -m 0644 "$tmp/Charm-Bold.ttf" "$target/Charm-Bold.ttf"
  install -m 0644 "$tmp/OFL.txt" "$target/Charm-OFL.txt"
fi
sha256sum "$target"/*.ttf
