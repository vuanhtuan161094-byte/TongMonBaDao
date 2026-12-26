#!/usr/bin/env python3
"""Package the exact Godot Web build, not a second renderer."""
import base64
import gzip
from pathlib import Path
import sys
root=Path(sys.argv[1])
out=Path(sys.argv[2])
html=(root/"index.html").read_text()
js=(root/"index.js").read_text()
types={"index.wasm":"application/wasm","index.pck":"application/octet-stream","index.audio.worklet.js":"text/javascript","index.audio.position.worklet.js":"text/javascript"}
parts=[]
for name in types:
    data=(root/name).read_bytes()
    if name.endswith((".wasm",".pck")):
        data=gzip.compress(data,compresslevel=6,mtime=0)
    parts.append('<script type="application/octet-stream" id="tmb-'+name+'">'+base64.b64encode(data).decode()+'</script>')
loader=r'''<script>
(() => {
 const types={"index.wasm":"application/wasm","index.pck":"application/octet-stream","index.audio.worklet.js":"text/javascript","index.audio.position.worklet.js":"text/javascript"};
 const files=new Map(),compressed=new Map();
 function bytes(name){
  const el=document.getElementById('tmb-'+name),value=el.textContent.trim();
  const data=new Uint8Array(value.length*3/4-(value.endsWith('==')?2:value.endsWith('=')?1:0));
  let offset=0;
  for(let pos=0;pos<value.length;pos+=65536){const raw=atob(value.slice(pos,pos+65536));for(let i=0;i<raw.length;i++)data[offset++]=raw.charCodeAt(i);}
  el.remove();return data;
 }
 for(const [name,type] of Object.entries(types)){
  const data=bytes(name);
  if(name.endsWith('.wasm')||name.endsWith('.pck'))compressed.set(name,new Blob([data]));
  else files.set(name,URL.createObjectURL(new Blob([data],{type})));
 }
 const originalFetch=window.fetch.bind(window);
 window.fetch=(resource,opts)=>{
  const url=typeof resource==='string'?resource:resource.url||String(resource);
  const name=url.split(/[?#]/)[0].split('/').pop();
  if(compressed.has(name))return Promise.resolve(new Response(compressed.get(name).stream().pipeThrough(new DecompressionStream('gzip')),{headers:{'content-type':types[name]}}));
  return originalFetch(files.get(name)||resource,opts);
 };
 window.__tmbAsset=name=>files.get(name)||name;
})();
</script>'''
# A local file has an opaque origin. This isolated authoring tool has no
# audio requirement or PWA/update service. Use Godot's built-in dummy audio
# fallback on file:// and skip only unsupported service-worker calls.
# Keep the normal multi-file Web export and every actual renderer/input check.
for old,new in [
    ('function _godot_audio_is_available(){','function _godot_audio_is_available(){if(location.protocol==="file:"){return 0}'),
    ('function _godot_js_pwa_cb(p_update_cb){','function _godot_js_pwa_cb(p_update_cb){if(location.protocol==="file:"){return}'),
    ('function _godot_js_pwa_update(){','function _godot_js_pwa_update(){if(location.protocol==="file:"){return 1}'),
]:
    assert js.count(old)==1, old
    js=js.replace(old,new)
for suffix in ("audio.worklet.js","audio.position.worklet.js"):
    old="return "+chr(96)+"$"+"{loadPath}."+suffix+chr(96)+";"
    new="return window.__tmbAsset("+chr(96)+"$"+"{loadPath}."+suffix+chr(96)+");"
    assert js.count(old)==1, suffix
    js=js.replace(old,new)
for name in ("index.icon.png","index.apple-touch-icon.png","index.png"):
    html=html.replace('"'+name+'"','"data:image/png;base64,'+base64.b64encode((root/name).read_bytes()).decode()+'"')
assert html.count('<script src="index.js"></script>')==1
html=html.replace('<script src="index.js"></script>','\n'.join(parts)+loader+'<script>\n'+js.replace('</script','<\\/script')+'\n</script>')
out.write_text(html)
print("TMB_FACTORY_SINGLE_HTML_BYTES",out.stat().st_size)
