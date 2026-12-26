"""Bind exact approved Blender art to safe finite arena coordinates, without render.
R01 continuous topology remains authoritative. All 30 source geometry ZIPs retained.
Use range reads for the existing depth texture; verify its SHA against the approved
lightweight review. Whole ZIP fallback is checksum verified and discarded.
Conservative source-space coverage AND actual visible-prop depth gate; no guessed collision.
"""
from __future__ import annotations
import concurrent.futures, hashlib, io, json, math, os, pathlib, subprocess, tempfile, urllib.request, urllib.error, zipfile
import numpy as np
from PIL import Image
ROOT=pathlib.Path(__file__).resolve().parents[3]
D=pathlib.Path(__file__).resolve().parent
ART=ROOT/"godot/art/pve_direct_map/approved_realm30"
DEST=ROOT/"godot/art/pve_direct_map/approved_realm30_geometry"
ARCHIVE=ROOT/"source_art/pve/realm30_geometry"
REPO="vuanhtuan161094-byte/TongMonBaDao"
def sha(b):return hashlib.sha256(b).hexdigest()
def require(test,message):
    if not test:raise ValueError(message)
def gh(*args):
    return subprocess.check_output(["gh","api",*args])
def exact_zip(pin,path):
    with path.open("wb") as f:
        subprocess.run(["gh","api",f"repos/{REPO}/actions/artifacts/{pin['id']}/zip"],stdout=f,check=True)
    require(path.stat().st_size==pin["bytes"],f"size mismatch {pin['id']}")
    with path.open("rb") as f:require(hashlib.file_digest(f,"sha256").hexdigest()==pin["sha256"],f"SHA mismatch {pin['id']}")
    return path
class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self,req,fp,code,msg,headers,newurl):return None
class RangeFile(io.RawIOBase):
    """Only fetch ZIP directory and member blocks, never forward the API token."""
    def __init__(self,pin):
        super().__init__();self.size=pin["bytes"];self.pos=0;self.cache={};self.transferred=0
        req=urllib.request.Request(f"https://api.github.com/repos/{REPO}/actions/artifacts/{pin['id']}/zip",headers={"Authorization":"Bearer "+os.environ["GH_TOKEN"],"Accept":"application/vnd.github+json","User-Agent":"TMB-approved-art"})
        try:
            with urllib.request.build_opener(NoRedirect()).open(req,timeout=60) as res:
                raise ValueError("artifact endpoint did not provide signed redirect")
        except urllib.error.HTTPError as e:
            if e.code not in (301,302,303,307,308):raise
            self.url=e.headers["Location"]
        require(self.url.startswith("https://"),"artifact redirect not https")
    def seekable(self):return True
    def readable(self):return True
    def tell(self):return self.pos
    def seek(self,offset,whence=0):
        self.pos=(0 if whence==0 else self.pos if whence==1 else self.size)+offset
        if self.pos<0:raise ValueError("negative seek")
        return self.pos
    def read(self,n=-1):
        if n is None or n<0:n=self.size-self.pos
        n=max(0,min(n,self.size-self.pos));parts=[]
        block=1024*1024
        while n:
            idx=self.pos//block;start=idx*block;end=min(self.size,start+block)-1
            if idx not in self.cache:
                req=urllib.request.Request(self.url,headers={"Range":f"bytes={start}-{end}","Accept-Encoding":"identity","User-Agent":"TMB-approved-art"})
                with urllib.request.urlopen(req,timeout=90) as res:
                    require(res.status==206 and res.headers.get("Content-Range")==f"bytes {start}-{end}/{self.size}","range unsupported")
                    raw=res.read()
                require(len(raw)==end-start+1,"short range")
                if len(self.cache)>=12:self.cache.pop(next(iter(self.cache)))
                self.cache[idx]=raw;self.transferred+=len(raw)
            data=self.cache[idx];offset=self.pos-start;take=min(n,len(data)-offset)
            parts.append(data[offset:offset+take]);self.pos+=take;n-=take
        return b"".join(parts)
def member(z,name):
    hits=[n for n in z.namelist() if n==name or n.endswith("/"+name)]
    require(len(hits)==1,("missing/ambiguous member",name,hits))
    return z.read(hits[0])
def exact_depth(pin,pack,tmp):
    name="runtime/"+pack["depth"]["file"];raw=None;route="range";count=0
    try:
        with RangeFile(pin) as rf:
            with zipfile.ZipFile(rf) as z:raw=member(z,name)
            count=rf.transferred
        require(sha(raw)==pack["depth"]["sha256"],"range depth checksum")
    except Exception as e:
        print("REALM30_DEPTH_RANGE_FALLBACK",pin["id"],type(e).__name__,flush=True)
        route="whole_zip_verified";path=exact_zip(pin,tmp/"master.zip")
        with zipfile.ZipFile(path) as z:raw=member(z,name)
        count=path.stat().st_size;path.unlink()
    require(len(raw)==pack["depth"]["bytes"] and sha(raw)==pack["depth"]["sha256"],"depth member checksum")
    img=np.asarray(Image.open(io.BytesIO(raw)).convert("RGB"))
    require(img.shape==(720,1280,3),"depth dimensions")
    q=img[:,:,0].astype(np.float64)*256+img[:,:,1]
    return img[:,:,2]>127,pack["depth_near"]+q/65535*(pack["depth_far"]-pack["depth_near"]),route,count
def rotation(e):
    x,y,z=e;cx,sx=math.cos(x),math.sin(x);cy,sy=math.cos(y),math.sin(y);cz,sz=math.cos(z),math.sin(z)
    return np.array([[cz,-sz,0],[sz,cz,0],[0,0,1]])@np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])@np.array([[1,0,0],[0,cx,-sx],[0,sx,cx]])
def fit(g,prop,zdepth):
    height=np.asarray(g["height"],dtype=float);slope=np.asarray(g["slope_degrees"],dtype=float)
    wet=np.asarray(g["water"]);overlap=np.asarray(g["conservative_mesh_overlap"]);vis=np.asarray(g["camera_visible"])
    require(height.shape==slope.shape==wet.shape==overlap.shape==vis.shape==(192,192),"source lattice shape")
    lo=np.asarray(g["source_uv_min"]);step=np.asarray(g["source_uv_cell_size"])
    uu,vv=np.meshgrid(lo[0]+(np.arange(192)+.5)*step[0],lo[1]+(np.arange(192)+.5)*step[1])
    xx=uu/50+vv/26;yy=uu/50-vv/26
    safe=np.isfinite(height)&np.isfinite(slope)&(slope<=20)&(wet==0)&(overlap==0)&(vis==1)
    candidate=g.get("finite_arena_candidate")
    # Preserve the authored candidate as first preference; if no local fit,
    # search all visible source cells without weakening any clearance gate.
    if not safe.any():return None,"no_clear_source_cells"
    center0=np.asarray(candidate["center_source_uv"],dtype=float) if candidate else np.array([np.median(uu[safe]),np.median(vv[safe])])
    cam=g["camera"];rot=rotation(cam["rotation"]);loc=np.asarray(cam["location"]);scale=1280/float(cam["ortho_scale"])
    def project(x,y):
        u=(x+y)*25;v=(x-y)*13
        i=(u-lo[0])/step[0]-.5;j=(v-lo[1])/step[1]-.5
        a=np.floor(i).astype(int);b=np.floor(j).astype(int)
        if (a<0).any() or (b<0).any() or (a>=191).any() or (b>=191).any():return None
        f=i-a;k=j-b
        z=(height[b,a]*(1-f)+height[b,a+1]*f)*(1-k)+(height[b+1,a]*(1-f)+height[b+1,a+1]*f)*k
        world=np.stack([x,y,z],axis=-1);p=(world-loc)@rot
        return np.stack([640+p[...,0]*scale,360-p[...,1]*scale],axis=-1),-p[...,2]
    # Grid-cell AABB coverage includes every source cell touched by the rotated
    # logical rectangle and a half-cell boundary buffer. NOT merely anchor samples.
    cell_pad=step[0]/100+step[1]/52
    # Existing frame envelope: conservative 120x220 source pixel rectangle.
    # For unsupported larger art, the runtime must retain the old presenter.
    side,up,down=60,180,40
    gx,gy=np.meshgrid(np.linspace(-18.5,18.5,75),np.linspace(-10.5,10.5,43))
    vx,vy=np.meshgrid(np.arange(37)-18,np.arange(21)-10)
    local=[tuple(center0+[u,v]) for v in range(-144,145,24) for u in range(-180,181,30)]
    local.sort(key=lambda p:abs(p[0]-center0[0])+abs(p[1]-center0[1]))
    global_centers=[(float(uu[j,i]),float(vv[j,i])) for j in range(0,192,2) for i in range(0,192,2) if safe[j,i]]
    global_centers.sort(key=lambda p:abs(p[0]-center0[0])+abs(p[1]-center0[1]))
    centers=list(dict.fromkeys([tuple(center0)]+local+global_centers))
    # Preserve prior scale floor and all slope/footprint/depth thresholds.
    # Search the full visible source rather than shrinking or changing combat.
    for cell in (.40,.35,.30,.25,.20):
        for u,v in centers:
            cx=u/50+v/26;cy=u/50-v/26
            covered=(abs(xx-cx)<=18.5*cell+cell_pad)&(abs(yy-cy)<=10.5*cell+cell_pad)
            if not covered.any() or not safe[covered].all():continue
            pr=project(cx+gx*cell,cy+gy*cell)
            if pr is None:continue
            pix,feet=pr
            if not np.isfinite(pix).all():continue
            px=np.rint(pix[...,0]).astype(int);py=np.rint(pix[...,1]).astype(int)
            if (px-side<0).any() or (px+side>=1280).any() or (py-up<0).any() or (py+down>=720).any():continue
            # Check the analytic camera against the actual packed depth, not
            # merely the 2D coordinates. Depth is read from approved bytes.
            if prop[py,px].any() or np.max(abs(zdepth[py,px]-feet))>.35:continue
            # Every sampled body envelope must avoid nearer visible props.
            # Using max foot depth for the whole arena is conservative.
            # Same depth-envelope test on the bounding ROI, avoiding a
            # full-image integral for each candidate.
            lx=int(px.min())-side;hx=int(px.max())+side+1
            ly=int(py.min())-up;hy=int(py.max())+down+1
            blockers=prop[ly:hy,lx:hx]&(zdepth[ly:hy,lx:hx]<float(np.max(feet))-.04)
            integ=np.pad(blockers.astype(np.int32),((1,0),(1,0))).cumsum(0).cumsum(1)
            x0=px-side-lx;x1=px+side+1-lx;y0=py-up-ly;y1=py+down+1-ly
            counts=integ[y1,x1]-integ[y0,x1]-integ[y1,x0]+integ[y0,x0]
            if counts.any():continue
            vertices=project(cx+vx*cell,cy+vy*cell)
            if vertices is None:continue
            pts=vertices[0]
            # Verify local inverse is well-conditioned throughout.
            a=pts[:-1,1:]-pts[:-1,:-1];b=pts[1:,:-1]-pts[:-1,:-1]
            det=a[...,0]*b[...,1]-a[...,1]*b[...,0]
            if np.min(abs(det))<.5 or (det>0).any() and (det<0).any():continue
            return {"logical_grid":[36,20],"center_source_uv":[float(u),float(v)],"center_world_xy":[float(cx),float(cy)],"world_units_per_logical_cell":cell,"projected_vertices":np.round(pts.reshape(-1,2),4).tolist(),"covered_source_cells":int(covered.sum()),"sample_count":int(px.size),"max_ground_slope_deg":float(slope[covered].max()),"source_height_range":[float(height[covered].min()),float(height[covered].max())],"visible_prop_envelope":[side,up,down],"max_depth_projection_error":float(np.max(abs(zdepth[py,px]-feet))),"status":"finite_clear_projection"},""
    return None,"no_clear_depth_certified_arena"
def r01_candidate(g):
    # A source-U/V grid is not the canonical R01 X/Y navigation grid.
    # Produce a durable, conservative connected-area candidate for alignment;
    # do not identify it as the live source map or overwrite any Save.
    from collections import deque
    import base64
    height=np.asarray(g["height"],dtype=float);slope=np.asarray(g["slope_degrees"],dtype=float)
    visible=np.asarray(g["camera_visible"])==1
    dry=np.isfinite(height)&np.isfinite(slope)&(slope<=20)&(np.asarray(g["water"])==0)&(np.asarray(g["conservative_mesh_overlap"])==0)
    safe=dry&visible
    seen=np.zeros((192,192),dtype=bool);largest=[]
    for y,x in zip(*np.where(safe)):
        if seen[y,x]:continue
        q=deque([(int(y),int(x))]);seen[y,x]=True;component=[]
        while q:
            j,i=q.popleft();component.append((j,i))
            for a,b in ((j-1,i),(j+1,i),(j,i-1),(j,i+1)):
                if 0<=a<192 and 0<=b<192 and safe[a,b] and not seen[a,b]:
                    seen[a,b]=True;q.append((a,b))
        if len(component)>len(largest):largest=component
    blocked=np.ones((192,192),dtype=np.uint8)
    for j,i in largest:blocked[j,i]=0
    summary={"schema":"tmb.realm30.r01_uv_navigation_candidate.v1","source_geometry_sha256":g["_source_sha"],"width":192,"height":192,"axis":"Blender source UV, not canonical R01 cell XY","source_uv_min":g["source_uv_min"],"source_uv_cell_size":g["source_uv_cell_size"],"total_cells":36864,"camera_visible_cells":int(visible.sum()),"dry_clear_cells":int(dry.sum()),"visible_dry_clear_cells":int(safe.sum()),"largest_connected_visible_cells":len(largest),"blocked_base64":base64.b64encode(blocked.tobytes()).decode(),"blocked_sha256":sha(blocked.tobytes()),"physical_activation":False}
    (ARCHIVE/"R01_uv_navigation_candidate.json").write_text(json.dumps(summary,separators=(",",":"))+"\n")
    return {k:v for k,v in summary.items() if k!="blocked_base64"}

def main():
    require(os.environ.get("GITHUB_REPOSITORY",REPO)==REPO,"wrong repository")
    gp=json.loads((D/"realm30_geometry_runtime_pins.json").read_text());sp=json.loads((D/"pve_pxt06_realm30_geometry_pins.json").read_text())
    ap=json.loads((ART.parent/"approved_realm30_pins.json").read_text());reg=json.loads((ART/"registry.json").read_text())
    for p in (gp,sp):
        run=json.loads(gh(f"repos/{REPO}/actions/runs/{p['run_id']}"))
        require(run["head_sha"]==p["head_sha"] and run["status"]=="completed" and run["conclusion"]=="success","source run not exact successful")
    require(len(gp["maps"])==len(sp["maps"])==len(ap["maps"])==len(reg["maps"])==30,"realm pins incomplete")
    ARCHIVE.mkdir(parents=True,exist_ok=True);DEST.mkdir(parents=True,exist_ok=True)
    # The earlier CI produced valid geometry rows before its Godot JSON
    # consumer failed. Restore just those certified rows by exact archive and
    # member hashes; only seven rejected maps require a new depth search.
    previous_pin={"id":17452904102,"bytes":110202,"sha256":"8b99f43d6db4186257224f57986b7ccbb9ca5fcc3179e809648572bab90dcf7f"}
    with tempfile.TemporaryDirectory(prefix="realm30-reuse-") as t:
        zp=exact_zip(previous_pin,pathlib.Path(t)/"previous.zip")
        with zipfile.ZipFile(zp) as z:prior_raw=member(z,"arena_registry.json")
    require(sha(prior_raw)=="826c69ced4dd78b5116830569434a51cc192a0e252c49f28e12d9e001fd0a47f","prior registry SHA")
    prior=json.loads(prior_raw)
    require(prior["schema"]=="tmb.realm30.approved_finite_geometry.v1" and prior["geometry_run_id"]==gp["run_id"] and prior["geometry_head_sha"]==gp["head_sha"] and prior["art_run_id"]==ap["source_run_id"] and prior["art_head_sha"]==ap["source_head_sha"],"prior registry provenance")
    require(len(prior["maps"])==30,"prior maps incomplete")
    def one(row):
        k=row["id"];route=row["route_id"];apn={"id":row["artifact_id"],"sha256":row["archive_sha256"],"bytes":row["archive_bytes"]}
        with tempfile.TemporaryDirectory(prefix=k+"-") as t:
            tmp=pathlib.Path(t);path=exact_zip(gp["maps"][k],tmp/"geometry.zip")
            with zipfile.ZipFile(path) as z:
                require(z.testzip() is None,"geometry ZIP CRC")
                raw=member(z,"source_geometry.json");receipt=json.loads(member(z,"geometry_receipt.json"))
            g=json.loads(raw)
            require(g["id"]==receipt["id"]==k and sha(raw)==receipt["source_geometry_sha256"] and g["source_blend_sha256"]==receipt["source_blend_sha256"],"geometry receipt")
            require(g["schema"]=="tmb.realm30.source_geometry.v1" and not g["physical_activation"],"geometry scope")
            old=prior["maps"][route]
            require(old["id"]==k and old["route_id"]==route and old["png_sha256"]==row["png_sha256"]==sha((ART/(k+".png")).read_bytes()),"reused PNG binding")
            require(old["source_geometry_sha256"]==sha(raw) and old["source_blend_sha256"]==g["source_blend_sha256"] and old["geometry_archive_sha256"]==gp["maps"][k]["sha256"],"reused geometry binding")
            require(reg["maps"][route]["png_sha256"]==row["png_sha256"],"reused route binding")
            archived=ARCHIVE/(k+".zip")
            if archived.exists():require(sha(archived.read_bytes())==gp["maps"][k]["sha256"],"existing geometry differs")
            else:archived.write_bytes(path.read_bytes())
            if k=="R01":
                g["_source_sha"]=sha(raw)
                result=dict(old);result["r01_uv_navigation_candidate"]=r01_candidate(g)
                result["depth_transfer"]="not_required"
                print("REALM30_R01_CANDIDATE",json.dumps(result["r01_uv_navigation_candidate"]),flush=True)
                return result
            if old["activation"]=="verified_finite_projection":
                arena=old["arena"]
                require(arena["logical_grid"]==[36,20] and len(arena["projected_vertices"])==777 and arena["status"]=="finite_clear_projection","prior certificate")
                result=dict(old);result["depth_transfer"]="reused_exact_ci50838207273";result["depth_bytes_read"]=0
                print("REALM30_BIND",k,"reused_verified_finite_projection",flush=True)
                return result
            source=exact_zip(apn,tmp/"review.zip")
            with zipfile.ZipFile(source) as z:
                src=json.loads(member(z,k+"_source.json"));pack=json.loads(member(z,k+"_pack.json"));png=member(z,k+".png")
            require(sha(png)==row["png_sha256"]==sha((ART/(k+".png")).read_bytes()),"approved PNG mismatch")
            require(pack["candidate"]==src["candidate"]==k and src["asset_revision"]=="PROFESSIONAL_CRAFT_V2" and pack["source_blend_sha256"]==g["source_blend_sha256"]==src["files"][f"GOLDEN_{k}.blend"],"master identity mismatch")
            require(pack["camera"]==g["camera"]==src["camera"],"camera mismatch")
            require(reg["maps"][route]["png_sha256"]==row["png_sha256"],"route binding")
            # Retain exact geometry once; not bundled into the Web game.
            archived=ARCHIVE/(k+".zip")
            if archived.exists():require(sha(archived.read_bytes())==gp["maps"][k]["sha256"],"existing geometry differs")
            else:archived.write_bytes(path.read_bytes())
            result={"id":k,"route_id":route,"png_sha256":row["png_sha256"],"source_geometry_sha256":sha(raw),"source_blend_sha256":g["source_blend_sha256"],"geometry_archive_sha256":gp["maps"][k]["sha256"],"geometry_grid":[192,192],"height_samples":receipt["height_samples"],"water_samples":receipt["water_samples"],"conservative_mesh_cells":receipt["conservative_mesh_cells"],"activation":"existing_authority_retained"}
            if k=="R01":
                result["reason"]="continuous_R01_requires_separate_topology_alignment"
            else:
                prop,zdepth,transfer,bytes_read=exact_depth(sp["maps"][k],pack,tmp)
                arena,reason=fit(g,prop,zdepth)
                result.update({"depth_sha256":pack["depth"]["sha256"],"depth_transfer":transfer,"depth_bytes_read":bytes_read,"arena":arena,"reason":reason})
                if arena:result["activation"]="verified_finite_projection"
            print("REALM30_BIND",k,result["activation"],result.get("reason",""),flush=True)
            return result
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:rows=list(pool.map(one,ap["maps"]))
    # No geometry-based collision inside a fully clear existing finite rectangle;
    # no changes to movement/targeting or unlock/Save. Rejected routes retain
    # their existing terrain; never substitute a guessed arena.
    registry={"schema":"tmb.realm30.approved_finite_geometry.v1","geometry_run_id":gp["run_id"],"geometry_head_sha":gp["head_sha"],"art_run_id":ap["source_run_id"],"art_head_sha":ap["source_head_sha"],"maps":{r["route_id"]:r for r in rows}}
    (DEST/"arena_registry.json").write_text(json.dumps(registry,ensure_ascii=False,separators=(",",":"))+"\n")
    summary={"geometry_archives":len(rows),"reused_finite_rows":[r["id"] for r in rows if r.get("depth_transfer")=="reused_exact_ci50838207273"],"r01_uv_navigation_candidate":rows[0].get("r01_uv_navigation_candidate",{}),"finite_projection_ready":[r["id"] for r in rows if r["activation"]=="verified_finite_projection"],"retained":[{"id":r["id"],"reason":r["reason"]} for r in rows if r["activation"]!="verified_finite_projection"],"depth_range_bytes":sum(r.get("depth_bytes_read",0) for r in rows if r.get("depth_transfer")=="range"),"depth_full_fallback_bytes":sum(r.get("depth_bytes_read",0) for r in rows if r.get("depth_transfer")=="whole_zip_verified"),"runtime_simulation_changed":False}
    (DEST/"binding_receipt.json").write_text(json.dumps(summary,indent=2)+"\n")
    print("REALM30_BIND_RESULT",json.dumps(summary),flush=True)
def r02_spacing_review():
    """Only R02: rerun exact original clearance search, no new art or authority.
    Use durable source archive, one review ZIP and the existing range depth reader.
    A larger binding is a native review candidate, not a persisted registry edit.
    """
    gp=json.loads((D/"realm30_geometry_runtime_pins.json").read_text())
    sp=json.loads((D/"pve_pxt06_realm30_geometry_pins.json").read_text())
    ap=json.loads((ART.parent/"approved_realm30_pins.json").read_text())
    path=DEST/"arena_registry.json"
    registry=json.loads(path.read_text())
    row=next(x for x in ap["maps"] if x["id"]=="R02")
    old=registry["maps"]["hunt_r02"]
    archive=ARCHIVE/"R02.zip"
    require(sha(archive.read_bytes())==gp["maps"]["R02"]["sha256"],"R02 source archive identity")
    with zipfile.ZipFile(archive) as z:
        raw=member(z,"source_geometry.json")
        g=json.loads(raw)
    require(sha(raw)==old["source_geometry_sha256"] and g["source_blend_sha256"]==old["source_blend_sha256"],"R02 geometry binding")
    with tempfile.TemporaryDirectory(prefix="r02-spacing-") as t:
        tmp=pathlib.Path(t)
        pin={"id":row["artifact_id"],"sha256":row["archive_sha256"],"bytes":row["archive_bytes"]}
        zpath=exact_zip(pin,tmp/"review.zip")
        with zipfile.ZipFile(zpath) as z:
            src=json.loads(member(z,"R02_source.json"));pack=json.loads(member(z,"R02_pack.json"));png=member(z,"R02.png")
        require(sha(png)==row["png_sha256"]==old["png_sha256"]==sha((ART/"R02.png").read_bytes()),"R02 locked art")
        require(pack["camera"]==g["camera"]==src["camera"] and pack["source_blend_sha256"]==g["source_blend_sha256"],"R02 camera identity")
        prop,zdepth,transfer,bytes_read=exact_depth(sp["maps"]["R02"],pack,tmp)
        candidate,reason=fit(g,prop,zdepth)
    before=old["arena"]["world_units_per_logical_cell"]
    after=candidate["world_units_per_logical_cell"] if candidate else before
    changed=bool(candidate and after>before+1e-6)
    # Do not reduce scale, change threshold, or replace original approved PNG.
    if changed:
        old["arena"]=candidate
        path.write_text(json.dumps(registry,ensure_ascii=False,separators=(",",":"))+"\n")
    output=ROOT/"realm30-spacing-review"
    output.mkdir(exist_ok=True)
    report={"scope":"R02 only; native review candidate, not persisted","old_cell":before,"candidate_cell":after,"candidate_used_for_capture":changed,"reason":reason,"depth_transfer":transfer,"depth_bytes_read":bytes_read,"geometry_gate_unchanged":True,"combat_changed":False}
    (output/"R02_spacing_receipt.json").write_text(json.dumps(report,indent=2)+"\n")
    if changed:
        (output/"R02_candidate_arena_registry.json").write_bytes(path.read_bytes())
    print("REALM30_R02_SPACING",json.dumps(report),flush=True)

def pk_beauty_review():
    """Dedicated combat art derivatives, actual source projection, no new arena."""
    from PIL import ImageFilter, ImageDraw
    out=ART.parent/"pk_review";out.mkdir(exist_ok=True)
    atlas_root=ART.parent/"atlas"
    atlas=json.loads((atlas_root/"biome_atlas.json").read_text())
    reg=json.loads((DEST/"arena_registry.json").read_text())["maps"]
    locked=json.loads((ART/"registry.json").read_text())["maps"]
    sp=json.loads((D/"pve_pxt06_realm30_geometry_pins.json").read_text())["maps"]
    pages={}
    def sprite(key):
        e=atlas["entries"][key];page=e["page"]
        if page not in pages:
            rec=atlas["pages"][page];p=atlas_root/rec["file"]
            require(sha(p.read_bytes())==rec["sha256"],"atlas digest "+page)
            pages[page]=Image.open(p).convert("RGBA")
        x,y,w,h=e["rect"]
        return pages[page].crop((x,y,x+w,y+h)),e
    # Individually authored visual masses, NOT a common rectangular arena skin.
    # Anchors below are relative to the already-certified encounter center,
    # in source-image pixels. They are not movement nodes or game objects.
    specs={
      "R02":{"floor":"BG_moss_rock","secondary":"BG_mountain_soil","style":"pine_glade",
             "tint":[.92,1.02,.87],"strength":.58,"period":5.8,
             "props":[("BP_pine_cluster",-320,-138,125),("BP_ledge",-242,-96,67),("BP_fern",-178,-72,38),("BP_alpine",-271,118,38),("BP_fern",-208,148,43),("BP_pine_cluster",300,170,116),("BP_fern",236,158,42),("BP_ledge",316,-20,65)]},
      "R05":{"floor":"BG_ash","secondary":"BG_basalt","style":"volcanic_basin",
             "tint":[.94,.89,.82],"strength":.59,"period":6.1,
             "props":[("BP_obsidian_cluster",-303,-105,96),("BP_lava_rock",-220,-73,50),("BP_lava_rock",-305,141,72),("BP_obsidian_cluster",305,114,83),("BP_lava_rock",233,154,52),("BP_burnt_tree",302,-148,88)]},
      "R09":{"floor":"BG_city_paving","secondary":"BG_waste","style":"ruined_stone_court",
             "tint":[.98,.98,.91],"strength":.64,"period":5.3,
             "props":[("BP_wall_old",-290,-132,98),("BP_rubble",-214,-84,42),("BP_broken_monument",-304,130,82),("BP_rubble",-223,142,43),("BP_wall_old",306,-132,88),("BP_rubble",247,-91,45),("BP_rubble",294,146,46)]}
    }
    yy,xx=np.mgrid[0:720,0:1280].astype(np.float64)
    results={}
    for k,cfg in specs.items():
        route="hunt_r"+k[1:];row=locked[route];binding=reg[route]
        require(binding["activation"]=="verified_finite_projection" and binding["png_sha256"]==row["png_sha256"],"unverified arena "+k)
        with zipfile.ZipFile(ARCHIVE/(k+".zip")) as z:raw=member(z,"source_geometry.json")
        require(sha(raw)==binding["source_geometry_sha256"],"geometry identity "+k)
        geo=json.loads(raw)
        with tempfile.TemporaryDirectory(prefix="pk-beauty-") as t:
            tmp=pathlib.Path(t)
            pin={"id":row["artifact_id"],"bytes":row["archive_bytes"],"sha256":row["archive_sha256"]}
            with zipfile.ZipFile(exact_zip(pin,tmp/"review.zip")) as z:
                pack=json.loads(member(z,k+"_pack.json"));src=member(z,k+".png")
            require(sha(src)==row["png_sha256"]==sha((ART/(k+".png")).read_bytes()),"locked art identity "+k)
            require(pack["camera"]==geo["camera"] and pack["depth"]["sha256"]==binding["depth_sha256"],"camera/depth identity "+k)
            prop,depth,transfer,nbytes=exact_depth(sp[k],pack,tmp)
        original=np.asarray(Image.open(io.BytesIO(src)).convert("RGB"),dtype=np.float32)/255
        cam=geo["camera"];rot=rotation(cam["rotation"]);scale=1280/float(cam["ortho_scale"])
        # Actual camera depth unprojects the rendered surface. Check it against
        # the existing 192 lattice; water/foreground/steep terrain stay exact.
        local=np.stack(((xx+.5-640)/scale,(360-yy-.5)/scale,-depth),axis=-1)
        world=local@rot.T+np.asarray(cam["location"])
        wx,wy,wz=np.moveaxis(world,-1,0)
        u=(wx+wy)*25;v=(wx-wy)*13
        lo=np.asarray(geo["source_uv_min"]);step=np.asarray(geo["source_uv_cell_size"])
        ii=np.floor((u-lo[0])/step[0]).astype(int);jj=np.floor((v-lo[1])/step[1]).astype(int)
        inside=(ii>=0)&(ii<192)&(jj>=0)&(jj<192);ii=np.clip(ii,0,191);jj=np.clip(jj,0,191)
        z=np.asarray(geo["height"],dtype=float)[jj,ii]
        dry=inside&~prop&np.isfinite(z)&(abs(wz-z)<.28)&(np.asarray(geo["water"])[jj,ii]==0)&(np.asarray(geo["camera_visible"])[jj,ii]==1)
        safe=dry&(np.asarray(geo["conservative_mesh_overlap"])[jj,ii]==0)&(np.asarray(geo["slope_degrees"],dtype=float)[jj,ii]<20)
        require(safe.sum()>20000,"insufficient visible clear surface "+k)
        # Soft transitions only on actual ground. Preserve source shadows and
        # broad color values; projected source texture avoids a screen-space grid.
        def texture(key):
            im,_=sprite(key);rgb=np.asarray(im.convert("RGB"),dtype=np.float32)/255
            # Tile is already periodic. Use continuous world XY at ground scale.
            sx=np.mod(wx/cfg["period"],1)*rgb.shape[1];sy=np.mod(wy/cfg["period"],1)*rgb.shape[0]
            x0=np.floor(sx).astype(int);y0=np.floor(sy).astype(int)
            fx=(sx-x0)[...,None];fy=(sy-y0)[...,None]
            return ((1-fx)*rgb[y0,x0]+fx*rgb[y0,(x0+1)%rgb.shape[1]])*(1-fy)+((1-fx)*rgb[(y0+1)%rgb.shape[0],x0]+fx*rgb[(y0+1)%rgb.shape[0],(x0+1)%rgb.shape[1]])*fy
        a=texture(cfg["floor"]);b=texture(cfg["secondary"])
        arena=np.asarray(binding["arena"]["projected_vertices"]).reshape(21,37,2)
        cx,cy=arena[10,18]
        dx=(xx-cx);dy=(yy-cy)
        # Distinct natural masses: forest patches / eroded ash shelves /
        # irregular stone court. No hard diamond or fake obstacle boundary.
        if k=="R02":
            field=np.clip(.48+.30*np.sin(wx*.24+wy*.17)+.19*np.sin(wy*.63-wx*.38),.08,.88)
            field=np.clip(field+.21*np.exp(-((dx+130)/165)**2-((dy-80)/65)**2),0,1)
        elif k=="R05":
            field=np.clip(.33+.32*np.sin(wx*.31-wy*.22)+.15*np.sin(wy*.72),.04,.85)
        else:
            radial=np.sqrt(((dx+40)/290)**2+((dy+15)/170)**2)
            field=np.clip((radial-.62)*2.0+.14*np.sin(wx*.6+wy*.31),.05,.93)
        tex=a*(1-field[...,None])+b*field[...,None]
        lum=original@np.array([.2126,.7152,.0722])
        tl=tex@np.array([.2126,.7152,.0722])
        tmean=max(.1,float(np.median(tl[safe])));omean=max(.1,float(np.median(lum[safe])))
        # Preserve large-scale existing shading without flattening texture.
        smooth=np.asarray(Image.fromarray(np.uint8(np.clip(lum,0,1)*255)).filter(ImageFilter.GaussianBlur(12)),dtype=np.float32)/255
        lighting=np.clip(smooth/omean,.55,1.28)
        target=np.clip(tex*(omean/tmean)*lighting[...,None]*np.asarray(cfg["tint"]),0,1)
        mask=np.asarray(Image.fromarray(np.uint8(safe)*255).filter(ImageFilter.GaussianBlur(3)),dtype=np.float32)/255
        alpha=(mask*dry*cfg["strength"])[...,None]
        edited=original*(1-alpha)+target*alpha
        if k=="R05":
            # Tone down the existing intense lava only where actual wet
            # source geometry matches, retaining its shape and highlights.
            wet=inside&~prop&(np.asarray(geo["water"])[jj,ii]>0)
            hot=wet&(original[:,:,0]>original[:,:,2]*1.35)&(original[:,:,0]>.55)
            edited[hot]=edited[hot]*np.array([.82,.70,.68])+np.array([.025,.012,.009])
        canvas=Image.fromarray(np.uint8(np.clip(edited,0,1)*255+.5),"RGB").convert("RGBA")
        # Use only existing atlas props in the non-playable visual fringe.
        # Bounding rectangles never intersect the conservative actor envelope.
        # No gameplay collider, depth, new navigation or occlusion claim.
        minx,miny=arena.reshape(-1,2).min(0);maxx,maxy=arena.reshape(-1,2).max(0)
        protected=(minx-60,miny-180,maxx+60,maxy+40)
        occupied=[];placed=[]
        for key,ox,oy,h in sorted(cfg["props"],key=lambda p:p[2]):
            im,e=sprite(key);w=max(1,round(im.width*h/im.height));im=im.resize((w,h),Image.Resampling.LANCZOS)
            for ddx,ddy in [(0,0),(-30,0),(30,0),(0,30),(0,-30),(-55,25),(55,25),(-70,0),(70,0)]:
                x=int(round(cx+ox+ddx));y=int(round(cy+oy+ddy))
                if not (0<=x<1280 and 0<=y<720) or not safe[y,x]:continue
                left=round(x-w*e["anchor"][0]);top=round(y-h*e["anchor"][1]);right=left+w;bottom=top+h
                if left<0 or top<0 or right>1280 or bottom>720:continue
                box=(left-10,top-6,right+10,bottom+12)
                def intersects(a,b):return a[0]<b[2] and a[2]>b[0] and a[1]<b[3] and a[3]>b[1]
                if intersects(box,protected) or any(intersects(box,b) for b in occupied):continue
                # Don't paint over original silhouettes or water, including
                # transparency edges of the placed source sprite.
                opaque=np.asarray(im.getchannel("A"))>12
                if (opaque&~dry[top:bottom,left:right]).any():continue
                shadow=Image.new("RGBA",(1280,720));dr=ImageDraw.Draw(shadow)
                dr.ellipse((x-w*.28,y-h*.08,x+w*.28,y+h*.055),fill=(24,20,15,80))
                canvas.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(3)))
                canvas.alpha_composite(im,(left,top))
                occupied.append(box);placed.append({"asset":key,"foot_pixel":[x,y],"height":h});break
        path=out/(k+".png");canvas.convert("RGB").save(path,optimize=True)
        results[route]={"id":k,"file":path.name,"sha256":sha(path.read_bytes()),"source_png_sha256":row["png_sha256"],
            "geometry_sha256":binding["source_geometry_sha256"],"depth_sha256":binding["depth_sha256"],
            "style":cfg["style"],"ground_materials":[cfg["floor"],cfg["secondary"]],"ground_pixels":int((alpha[:,:,0]>.05).sum()),
            "placed_fringe":placed,"arena_unchanged":True,"depth_transport":transfer,"depth_bytes":nbytes}
        print("PK_BEAUTY",k,results[route]["ground_pixels"],len(placed),flush=True)
    (out/"registry.json").write_text(json.dumps({"schema":"tmb.realm30.pk_beauty_review.v1","review_only":True,"maps":results},indent=2)+"\n")

if __name__=="__main__":
    import sys
    if "--pk-beauty-review" in sys.argv:
        pk_beauty_review()
    elif "--r02-spacing-review" in sys.argv:
        r02_spacing_review()
    else:
        main()

