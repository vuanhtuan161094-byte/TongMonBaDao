"""Read the locked TEC01 simulation through the existing Studio capture harness.
Only its timing and anchor samples go to the isolated native preview."""

import json
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tec01"))
from capture import BLOB, MASTER, sync_playwright

out = Path(sys.argv[1])
assert (
    subprocess.check_output(["git", "hash-object", MASTER], text=True).strip() == BLOB
)
with sync_playwright() as pw:
    b = pw.chromium.launch(executable_path="/usr/bin/chromium", args=["--disable-gpu"])
    p = b.new_page()
    p.route(
        "http://localhost/**",
        lambda r: r.fulfill(body="<body></body>", content_type="text/html"),
    )
    p.goto("http://localhost/trace")
    p.evaluate("window.requestAnimationFrame=()=>0")

    for k, frames in [("F07", 54), ("F08", 62), ("F13", 91), ("F20", 48), ("F21", 99)]:
        sample = """([id,n])=>{
   $('closureMode').checked=true;$('tecAge').value=2;$('tecMastery').value=id=='F07'?75:100
   $('tecScene').value=id=='F07'?'pack':'boss'
   selectFamily(id);$('indVariant').value='normal';$('indSource').value='natural';reset()
   const seen=new Set(),events=[],rows=[],xy=p=>[p.x,p.y]
   for(let i=0;i<n;i++){
    let a=actors[0], s=a.stock.find(s=>s.id===id)
    rows.push([xy(a),enemies.map(xy),s?.orbit?.filter(v=>!(v.ready>t)).map(v=>[v.i,v.ring,v.angle])||[],a.domain?.nodes.map(n=>[xy(n.p),n.ring,n.hp>0,n.spent])||[]])
    for(let f of fx)if(!seen.has(f)&&(f.id===id||id==='F07'&&f.id==='E')){
     seen.add(f);events.push({kind:f.kind,id:f.id,a:xy(f.a),b:xy(f.b),start:+f.start.toFixed(4),life:f.life,r:f.r})
    }
    step()
   }
   return {id,age,mastery,rows,events}
  }"""
        if k == "F07":
            p.set_content(
                MASTER.read_text().replace(
                    "window.TEC01={reset,",
                    "window.sample=" + sample + ";window.TEC01={reset,",
                )
            )
        data = p.evaluate("sample", [k, frames])
        print(
            k,
            [(e["id"], e["kind"], e["start"]) for e in data["events"]][:27],
            len(data["rows"][-1][2]),
        )
        (out / f"{k}.json").write_text(json.dumps(data, separators=(",", ":")))
