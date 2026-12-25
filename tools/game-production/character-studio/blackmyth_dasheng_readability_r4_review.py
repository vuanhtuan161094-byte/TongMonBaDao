from pathlib import Path
import json,sys
from PIL import Image
p=Path(sys.argv[1]);rows=[]
for name in ("360_180","300_150"):
 d=p/name;r=json.loads((d/"receipt.json").read_text());rows.append(r)
 for path in sorted(d.glob("phase_*.png")):
  im=Image.open(path).convert("RGB");im.thumbnail((844,390),Image.Resampling.LANCZOS)
  screen=Image.new("RGB",(844,390),(12,12,12));screen.paste(im,((844-im.width)//2,(390-im.height)//2))
  screen.save(d/(path.stem+"_phone_fit.png"))
assert rows[0]["combat_events"]==rows[1]["combat_events"],"simulation parity not established"
assert rows[0]["map_source_sha"]==rows[1]["map_source_sha"]
(p/"receipt.json").write_text(json.dumps({"status":"R4_COMPARISON_RENDERED_PENDING_OWNER_REVIEW","private_input_sha256":"8a97ef022c7c172c023daf9a33d30cee11b5c41edbaba20b5e26583ceff35934","source_artifact":17840460028,"no_blender_rebake":True,"comparison":rows},indent=2))
