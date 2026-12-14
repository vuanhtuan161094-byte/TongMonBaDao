#!/usr/bin/env bash
# Linux x86-64, Debian 13. Run from the source folder or extracted delivery.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../.." && pwd)
cache=${JADE_CACHE:-"$HOME/.cache/tmb-jade"}
mkdir -p "$cache"
cd "$cache"
export LIBGL_ALWAYS_SOFTWARE=${LIBGL_ALWAYS_SOFTWARE:-1}
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-"$cache/runtime"}
mkdir -pm 700 "$XDG_RUNTIME_DIR"
get() {
  if ! test -f "$1"; then
    curl --fail --location --silent --show-error --retry 2 "$2" -o "$1.part"
    mv "$1.part" "$1"
  fi
  echo "$3  $1" | sha256sum -c -
}
release=https://github.com/effekseer/Effekseer/releases/download/1807
get Effekseer1.80.7Linux.zip "$release/Effekseer1.80.7Linux.zip" 462a18b289ebee09a792d38f7d5824c5333c0559aff29cb76ddfcf401c9a0505
get plugin.zip https://github.com/effekseer/EffekseerForGodot4/releases/download/1.80.7/EffekseerForGodot4-180_7.zip 581e02b4ad773df39674c6c5d57bc6c132adf6fe38ae60a75bf230f251d56fef
get EffekseerForWebGL1.80.7.zip "$release/EffekseerForWebGL1.80.7.zip" 4d6f1d399b661e509231d1fcb375377e79bb02561022f892a8acb2f5eee93a8b
unzip -qn Effekseer1.80.7Linux.zip -d Effekseer1.80.7Linux
unzip -qn EffekseerForWebGL1.80.7.zip -d EffekseerForWebGL1.80.7
unzip -qn plugin.zip
editor=$PWD/Effekseer1.80.7Linux/Effekseer1.80.7Linux/Tool/bin
if [[ -z "${DISPLAY:-}" ]]; then
  export DISPLAY=:147
  if ! command -v Xvfb >/dev/null; then
    get xvfb.deb 'https://snapshot.debian.org/archive/debian/20261117T190000Z/pool/main/x/xorg-server/xvfb_21.1.16-1.3+deb13u4_amd64.deb' 893d87bf159b6de077a929fc796a73c39f837d45310b2076e3eeebebb80552b6
    dpkg-deb -x xvfb.deb x11
    export PATH="$PWD/x11/usr/bin:$PATH"
  fi
  Xvfb "$DISPLAY" -screen 0 1680x1000x24 -nolisten tcp >xvfb.log 2>&1 &
  xvfb=$!
  trap 'kill "$xvfb" 2>/dev/null || true' EXIT
  sleep 1
  kill -0 "$xvfb"
fi
if [[ ${1:-} == edit ]]; then
  cd "$editor"
  ./Effekseer "$here/Jade.efkefc" &
  pid=$!
  ./EffekseerMaterialEditor "$here/Materials/Jade.efkmat"
  wait "$pid"
  exit
fi
work=$(mktemp -d "$cache/verify.XXXXXXXX")
(cd "$editor"; ./Effekseer -cui -i "$here/Jade.efkefc" -e "$work/Jade.efk")
cmp "$work/Jade.efk" "$here/Jade.efk"
echo "Effekseer runtime identical: $work"
if [[ ${1:-} != web ]]; then exit; fi
godot --version | grep -F 4.7.2.stable
template=${XDG_DATA_HOME:-"$HOME/.local/share"}/godot/export_templates/4.7.2.stable/web_dlink_nothreads_release.zip
if [[ ! -f "$template" ]]; then
  mkdir -p "$(dirname "$template")"
  zipfile=${GODOT_TPZ:-"$cache/templates.tpz"}
  if [[ ! -f "$zipfile" ]]; then
    curl -fsSL --retry 2 https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz -o "$zipfile"
  fi
  unzip -p "$zipfile" templates/web_dlink_nothreads_release.zip > "$work/template.zip"
  echo "555acaddcfde759a431f326a244cb7e20209ef534f7d221b3e2f10879821d8ee  $work/template.zip" | sha256sum -c -
  cp "$work/template.zip" "$template"
fi
lab=$work/lab
mkdir "$lab" "$work/web"
fixture=$root/tools/vfx/free_native_lab
preset=$root/godot/export_presets.cfg
if test -d "$here/fixture/base"; then
  fixture=$here/fixture/base
  preset=$fixture/export_presets.cfg
fi
cp "$fixture/effekseer_project.godot" "$lab/project.godot"
cp "$fixture/reference_capture.tscn" "$lab/"
cp -r EffekseerForGodot4-180_7/addons "$here"/{Jade.efkefc,Materials,Texture,fixture/reference_capture.gd} "$lab/"
sed 's|variant/extensions_support=false|variant/extensions_support=true|' "$preset" > "$lab/export_presets.cfg"
godot --headless --path "$lab" --import
godot --headless --path "$lab" --export-release Web "$work/web/index.html"
test -s "$work/web/libeffekseer.nothreads.wasm"
echo "Web: $work/web"
