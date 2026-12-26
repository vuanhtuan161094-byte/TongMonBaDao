#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
OUT="${1:?absolute output directory}"
mkdir -p "$OUT/web" "$OUT/proof"
STAGE="$(mktemp -d "$RUNNER_TEMP/ui-factory-project.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT
export XDG_DATA_HOME="$HOME/.local/share"
TMB_CJ09_FONT_CANDIDATE=charm bash tools/ui/stage_facility_fonts.sh
# Stage only the exact dependency closure of the authoring scene, never gameplay.
python3 - "$STAGE" <<'PY'
import pathlib, re, shutil, sys
source=pathlib.Path("godot")
stage=pathlib.Path(sys.argv[1])
initial=[
"labs/ui_factory_v1/ui_factory_v1.gd","labs/ui_factory_v1/ui_factory_v1.tscn",
"src/presentation/uiux/celestial_jade_living_v2.gd","src/presentation/uiux/ui_art_profile.gd",
"src/presentation/uiux/r5_mc01_frame.gd","src/presentation/uiux/profiles/r5_mc01_frame.tres",
"src/presentation/uiux/profiles/celestial_jade.tres","scenes/uiux/r5_mc01_window_frame.tscn"]
seen=set()
def copy(rel):
    if rel in seen: return
    src=source/rel
    if not src.is_file(): raise SystemExit("Missing UI dependency: "+rel)
    seen.add(rel)
    dest=stage/rel
    dest.parent.mkdir(parents=True,exist_ok=True)
    shutil.copyfile(src,dest)
    if src.suffix in (".gd",".tscn",".tres",".gdshader"):
        # Literal file references only; profile directory lookup is staged explicitly.
        for dep in re.findall(r'res://([A-Za-z0-9_./-]+\.(?:gdshader|gd|tscn|tres|png|webp|jpg|svg|ttf|otf|ogg|wav|mp3))',src.read_text()):
            copy(dep)
for rel in initial: copy(rel)
for rel in ("art/uiux/fonts/NOTICES.txt","art/uiux/fonts/Charm-OFL.txt"):
    if (source/rel).is_file(): copy(rel)
project=(source/"project.godot").read_text()
project=re.sub(r'run/main_scene="[^"]+"','run/main_scene="res://labs/ui_factory_v1/ui_factory_v1.tscn"',project)
project=project.replace('config/name="Tong Mon Ba Dao"','config/name="TMB UI Factory V1"')
(stage/"project.godot").write_text(project)
preset=(source/"export_presets.cfg").read_text()
preset=re.sub(r'exclude_filter="[^"]*"','exclude_filter=""',preset)
preset=re.sub(r'include_filter="[^"]*"','include_filter=""',preset)
(stage/"export_presets.cfg").write_text(preset)
print("UI_FACTORY_DEPENDENCY_FILES",len(seen))
PY
bash tools/qa/run_godot_strict.sh --headless --path "$STAGE" --editor --import --quit
bash tools/qa/run_godot_strict.sh --headless --path "$STAGE" --check-only --script res://labs/ui_factory_v1/ui_factory_v1.gd
bash tools/qa/run_godot_strict.sh --headless --path "$STAGE" --export-release Web "$OUT/web/index.html"
for ext in html js wasm pck; do test -s "$OUT/web/index.$ext"; done
printf '%s\n' 'TMB UI Factory V1 — isolated authoring preview only. Serve this directory locally; no Internet after extraction. python3 -m http.server 8765 --bind 127.0.0.1' > "$OUT/web/START.txt"
printf 'source_sha=%s\n' "$GITHUB_SHA" > "$OUT/proof/source-sha.txt"
python3 tools/ui/pack_native_factory_v1.py "$OUT/web" "$OUT/TMB_UI_FACTORY_V1.html"
npm install --silent --no-fund --no-audit --prefix "$RUNNER_TEMP/ui-factory-browser" playwright-core@1.56.1 pngjs@7.0.0
CHROME_EXECUTABLE="$(command -v google-chrome || command -v chromium || true)"
test -n "$CHROME_EXECUTABLE"
python3 -m http.server 8765 --bind 127.0.0.1 --directory "$OUT/web" > "$OUT/proof/server.log" 2>&1 &
SERVER=$!
trap 'kill "$SERVER" 2>/dev/null || true; rm -rf "$STAGE"' EXIT
NODE_PATH="$RUNNER_TEMP/ui-factory-browser/node_modules" CHROME_EXECUTABLE="$CHROME_EXECUTABLE" node tools/ui/check_native_factory_v1.cjs "$OUT/proof" "$OUT/TMB_UI_FACTORY_V1.html"
python3 - "$OUT" <<'PY'
import pathlib,zipfile,sys,json
out=pathlib.Path(sys.argv[1])
with zipfile.ZipFile(out/'proof'/'native_export.zip') as z:
    assert z.testzip() is None
    assert set(z.namelist())=={'TMB_UI_scene.tscn','TMB_UI_profile.tres','preset.json'}
    scene=z.read('TMB_UI_scene.tscn').decode()
    assert '[gd_scene' in scene and 'PaintedFrame' in scene and 'TabRail' in scene
    assert 'r5_mc01_frame.gd' in scene
    assert '[gd_resource' in z.read('TMB_UI_profile.tres').decode()
    preset=json.loads(z.read('preset.json'))
    assert preset['schema']==1
print("UI_FACTORY_NATIVE_EXPORT_CRC_PASS")
PY
(cd "$OUT" && find web proof TMB_UI_FACTORY_V1.html -type f ! -name SHA256SUMS.txt -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS.txt)
echo UI_FACTORY_WEB_REVIEW_COMPLETE
