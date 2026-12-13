#!/usr/bin/env bash
# Executed only inside the disposable no-network container.
set -euo pipefail
export HOME=/work/home
export XDG_CACHE_HOME=/work/home/.cache
export XDG_CONFIG_HOME=/work/home/.config
export LIBGL_ALWAYS_SOFTWARE=1
export GALLIUM_DRIVER=llvmpipe
mkdir -p "$HOME" /out
G=/work/godot
"$G" --version | tee /out/godot_version.txt
tool="$1"
if [ "$tool" = maneki ]; then
  P=/work/maneki
  base="addons/maneki_vfx/examples"
  # Exact upstream native renderer + validator, not our own renderer.
  timeout 180 "$G" --headless --path "$P" --editor --import > /out/import.log 2>&1
  cases=(painterly_slash painterly_impact summoning_circle)
  specs=("$base/styles/painterly/slash.vfx.json" "$base/styles/painterly/impact.vfx.json" "$base/magic/summoning_circle_3d.vfx.json")
  : > /out/status.tsv
  for i in 0 1 2; do
    name="${cases[$i]}"
    spec="res://${specs[$i]}"
    rc=0
    timeout 90 "$G" --headless --path "$P" --script res://addons/maneki_vfx/tools/validate.gd -- "$spec" > "/out/${name}_validate.log" 2>&1 || rc=$?
    printf '%s\tvalidate\t%s\n' "$name" "$rc" >> /out/status.tsv
  done
  for renderer in forward_plus gl_compatibility; do
    driver=vulkan
    [ "$renderer" != gl_compatibility ] || driver=opengl3
    for i in 0 1 2; do
      # Compatibility covers the two contrasting painterly and spatial cases.
      if [ "$renderer" = gl_compatibility ] && [ "$i" = 1 ]; then continue; fi
      name="${cases[$i]}"
      spec="res://${specs[$i]}"
      tag="${name}_${renderer}"
      rc=0
      timeout 180 xvfb-run -a -s '-screen 0 1280x720x24' "$G" --path "$P" --audio-driver Dummy --rendering-method "$renderer" --rendering-driver "$driver" res://addons/maneki_vfx/tools/render.tscn -- --spec "$spec" --out "/out/$tag.png" --tile 320x240 --cols 5 > "/out/$tag.log" 2>&1 || rc=$?
      if [ "$rc" = 0 ]; then
        if ! test -s "/out/$tag.png" || ! grep -E 'MVFX_REPORT .*"ok":true' "/out/$tag.log" >/dev/null; then rc=20; fi
      fi
      printf '%s\t%s\t%s\n' "$name" "$renderer" "$rc" >> /out/status.tsv
    done
  done
  # Capture continuous real movie via the original renderer for a successful native sample.
  for i in 0 2; do
    name="${cases[$i]}"
    spec="res://${specs[$i]}"
    if ! grep -Fx "$(printf '%s\tforward_plus\t0' "$name")" /out/status.tsv >/dev/null; then continue; fi
    rc=0
    timeout 180 xvfb-run -a -s '-screen 0 1280x720x24' "$G" --path "$P" --audio-driver Dummy --rendering-method forward_plus --rendering-driver vulkan --resolution 1280x720 --fixed-fps 30 --write-movie "/out/$name.avi" --quit-after 150 res://addons/maneki_vfx/tools/render.tscn -- --spec "$spec" > "/out/${name}_movie.log" 2>&1 || rc=$?
    if [ "$rc" = 0 ] && test -s "/out/$name.avi"; then
      ffmpeg -y -hide_banner -loglevel error -i "/out/$name.avi" -an -c:v libx264 -crf 19 -pix_fmt yuv420p -movflags +faststart "/out/$name.mp4" || rc=$?
      rm -f "/out/$name.avi"
    else
      rm -f "/out/$name.avi"
      [ "$rc" != 0 ] || rc=21
    fi
    printf '%s\tmovie_forward_plus\t%s\n' "$name" "$rc" >> /out/status.tsv
  done
  cat /out/status.tsv
  # Distinguish individual render and compatibility outcomes. No blanket PASS.
  grep -Fx "$(printf 'painterly_slash\tvalidate\t0')" /out/status.tsv
  grep -Fx "$(printf 'painterly_slash\tforward_plus\t0')" /out/status.tsv
  grep -Fx "$(printf 'summoning_circle\tforward_plus\t0')" /out/status.tsv
elif [ "$tool" = effekseer ]; then
  P=/work/effekseer
  # Editor must execute official import plugin in disposable project.
  timeout 240 "$G" --headless --path "$P" --editor --import > /out/import.log 2>&1
  : > /out/status.tsv
  run_sample() {
    local name="$1" space="$2" renderer="$3" asset="$4" driver=vulkan rc=0
    local tag="${name}_${space}_${renderer}"
    [ "$renderer" != gl_compatibility ] || driver=opengl3
    timeout 180 xvfb-run -a -s '-screen 0 1280x720x24' "$G" --path "$P" --audio-driver Dummy --rendering-method "$renderer" --rendering-driver "$driver" --resolution 1280x720 --fixed-fps 30 --write-movie "/out/$tag.avi" --quit-after 108 res://reference_capture.tscn -- "$name" "$space" "$asset" > "/out/$tag.log" 2>&1 || rc=$?
    if [ "$rc" = 0 ]; then
      if ! test -s "/out/$tag.avi" || ! grep -E "EF_LAB_RECEIPT .*active_ticks=[0-9]+.*real_extension=true" "/out/$tag.log" >/dev/null; then rc=20; fi
    fi
    if [ "$rc" = 0 ]; then
      ffmpeg -y -hide_banner -loglevel error -i "/out/$tag.avi" -an -c:v libx264 -crf 18 -pix_fmt yuv420p -movflags +faststart "/out/$tag.mp4" || rc=$?
      # Inspect actual effect-only changing pixels vs baseline: stationary scene, no HUD.
      if [ "$rc" = 0 ]; then
        python3 - "/out/$tag.mp4" "/out/$tag.pixels.json" <<'PY'
import sys,json,subprocess
from pathlib import Path
from PIL import Image,ImageChops
from io import BytesIO
video,out=sys.argv[1:]
def frame(t):
    b=subprocess.check_output(['ffmpeg','-v','error','-ss',str(t),'-i',video,'-frames:v','1','-f','image2pipe','-vcodec','png','-'])
    return Image.open(BytesIO(b)).convert('RGB')
base=frame(.16)
samples=[]
for t in [.48,.70,.95,1.20,1.50,1.90,2.40,2.90]:
    im=frame(t)
    d=ImageChops.difference(base,im)
    mask=d.point(lambda x:255 if x>22 else 0).convert('L').point(lambda x:255 if x>0 else 0)
    fraction=mask.histogram()[255]/(base.width*base.height)
    samples.append({'t':t,'changed_fraction':fraction})
    im.save(Path(out).with_name(Path(out).stem.replace('.pixels','')+f'_{t:.2f}.png'))
peak=max(x['changed_fraction'] for x in samples)
Path(out).write_text(json.dumps({'samples':samples,'peak':peak,'visible':peak>=.0003,'note':'motion evidence only, not aesthetic acceptance'},indent=2))
if peak<.0003: sys.exit(23)
PY
        rc=$?
      fi
      rm -f "/out/$tag.avi"
    else
      rm -f "/out/$tag.avi"
    fi
    printf '%s\t%s\t%s\t%s\n' "$name" "$space" "$renderer" "$rc" >> /out/status.tsv
  }
  # Run all probes even if a renderer is unsupported.
  set +e
  run_sample ribbon_sword 3d gl_compatibility res://effects/samples/Simple_Ribbon_Sword.efkefc
  run_sample holy 3d gl_compatibility res://effects/effect-materials/ef_holy01.efkefc
  run_sample ring 2d gl_compatibility res://effects/samples/Simple_Ring_Shape1.efkefc
  run_sample holy 3d forward_plus res://effects/effect-materials/ef_holy01.efkefc
  set -e
  cat /out/status.tsv
  # Native extension and at least one visible successful sample required.
  grep -Eq $'\t0$' /out/status.tsv
else
  echo "unknown lab tool"; exit 2
fi
