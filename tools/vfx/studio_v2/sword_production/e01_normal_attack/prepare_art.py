import sys
from pathlib import Path
from PIL import Image, ImageChops
source, out = map(Path, sys.argv[1:])
def split(im, name):
    im = im.convert("RGBA")
    box = im.getchannel("A").getbbox()
    assert box is not None
    im = im.crop(box)
    # Preserve independent original raster; derive emission only from bright RGB.
    rgb = im.convert("RGB")
    light = rgb.convert("L").point(lambda x: max(0,min(255,(x-140)*255//115)))
    glow = ImageChops.multiply(light, im.getchannel("A"))
    core = im.copy()
    core.putalpha(glow)
    im.save(out/(name+".png"))
    core.save(out/(name+"_core.png"))
    print(name, im.size, "body/core")
atlas = Image.open(source/"painted_module_studies.png")
assert atlas.size == (768,768)
split(atlas.crop((0,0,256,256)), "kim_wake")
# Existing detached water blade cell; it remains a source candidate, not K01.
blade = Image.open(source/"K02_K05_K06_painted_sources.png")
assert blade.size == (768,256)
split(blade.crop((0,0,256,256)), "thuy_blade")
