import pathlib,sys,json,subprocess
blender,root,out=sys.argv[1:];root=pathlib.Path(root);out=pathlib.Path(out)
registry=json.loads((out/"source_registry.json").read_text())
results=[]
for r in registry:
 if r.get("status")!="DOWNLOADED":continue
 # Prefer GLB, then FBX, then GLTF/BLEND; one model per distinct source.
 choices=sorted(r.get("models",[]),key=lambda p:({".glb":0,".fbx":1,".gltf":2,".blend":3}.get(pathlib.Path(p).suffix.lower(),9),p))
 if not choices:continue
 model=root/choices[0];dest=out/r["id"]
 try:
  p=subprocess.run([blender,"-b","-t","4","--factory-startup","--disable-autoexec","--python-exit-code","1","--python",str(pathlib.Path(__file__).with_name("render.py")),"--",str(model),str(dest),r["id"]],timeout=240)
  results.append({"id":r["id"],"model":choices[0],"exit":p.returncode,"status":"RENDERED_REVIEW_PENDING" if p.returncode==0 else "FAIL"})
 except subprocess.TimeoutExpired:results.append({"id":r["id"],"status":"BLOCKED_TIMEOUT"})
(out/"model_runs.json").write_text(json.dumps(results,indent=2))
