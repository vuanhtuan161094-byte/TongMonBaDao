"""Build a read-only evidence pack for existing Studio R4/V3, not an actor project."""
import base64, hashlib, json, sys
from pathlib import Path
src,dst=map(Path,sys.argv[1:])
r=json.loads((src/'receipt.json').read_text())
assert r['status']=='RENDERED_PENDING_VISUAL' and r['master_approved'] is False and r['runtime_activation'] is False
items=[]
for c in r['candidates']:
    for f in c['renders']:
        p=src/f['file']
        assert p.resolve().is_relative_to(src.resolve())
        b=p.read_bytes()
        assert hashlib.sha256(b).hexdigest()==f['sha256']
        assert b[:8]==b'\x89PNG\r\n\x1a\n' and int.from_bytes(b[16:20],'big')==512 and int.from_bytes(b[20:24],'big')==512
        items.append(dict(id=c['id'],file=f['file'],source_sha256=c['source_sha256'],sha256=f['sha256'],png_b64=base64.b64encode(b).decode('ascii'),view=f.get('view','unregistered baseline view'),preset=f.get('preset','baseline')))
dst.write_text(json.dumps(dict(schema='tmb-character-source-review-v1',master_approved=False,runtime_activation=False,items=items),separators=(',',':')))
