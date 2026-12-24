"""JX source-backed local-only review export. No proprietary sprites in Git.
Requires Python 3 + Pillow. Source: user-authorized local JX data checkout,
or explicitly requested pinned public-source retrieval. No release permission.
"""
import argparse, hashlib, io, json, math, struct, urllib.request
from pathlib import Path
from PIL import Image

PIN = "df82d71e5ce0a507725b8798f3d4f9fd56ff08b7"
BASE = "https://raw.githubusercontent.com/huynq55-v3/jxonline-data/" + PIN + "/"
FOLDER = "client/spr/npcres/man/"
PARTS = ["bd","lh","rh","hd","hr","rw"]
# JX Rust npcres.rs default order, retaining only source parts in this candidate.
DIRS = {
    "front": (0, ["hr","rw","rh","bd","lh","hd"]),
    "right": (6, ["lh","bd","hr","hd","rw","rh"]),
    "back": (4, ["lh","bd","hr","hd","rh","rw"]),
    "left": (2, ["rw","rh","bd","hr","hd","lh"]),
}
ACTIONS = {"idle":("st04",25/18),"run":("rn02",14/18),
           "attack":("at03",None),"cast":("mg02",None),
           "hit":("ij02",10/18),"die":("de02",14/18)}
# Exact Git blob identities verified against pinned upstream tree.
EXPECTED = {
"st04": ["2a47a087a173f2c4f8a557d39de37899ba3ad26f","1ad159f683fc2a681fa0b9e56e65f7f4af6d071f","85a11d89509cb1f944e6c8b9bceb961a1ddb2d73","b2f0dff7570449be0f01449261753e34fa93c4c6","3328c8b83e848b0bb938915312e3e86c2439a0dc","45ef36c7609e9811f9133a0a0e4c49cd87e42975"],
"rn02": ["378fef45fe0ee4b43f0c221b7a1307882ff4551d","6925aa18a0d53bf1977c913c8ca706fda565d0ee","44b24f7774c5a663049800bce7a7302f8d5799a7","73bee8e233fddfdef936506fc666f72140aaa13c","721cc291190777b7f06eb02e9b166231cfb0fc64","76817d8a4bed9ba6203d0e907cc8b51560ffc7fc"],
"at03": ["2f882b239677d9a0da99bfc7e5db5a8be2871322","43678a0b1a4e570dbbe50ea14ab6d994a2384d01","66c6b92971be659095b3af765e2a0691873e9e54","990fe1179ea5e5501f84d24c7075e0650be26d39","9ebfa0dde16f62318a60c69f64426459ad65186a","a1ee3c1787c087dab644a11b7945efee7d86a301"],
"mg02": ["f683edc7cff2abfcb9460fbab793c0d35e8a273a","f1aff4cd2c9284b81cb3c19f0a52887f39fba8fe","220df98daf024dbe39528ac668fa6850976352eb","da246f7287caa6b7534852c210b8f9d8cc84f3f9","4ab8b86ce848184ac31760396d945d23368112e8","b3cecf798e123aee9ffbb49e96f09fbb55714ea4"],
"ij02": ["b088cd76e3c6f444346c267a30efcd31f361d436","a235ea63469e7406cc872a15e28453e2fcbe290c","0a1693aa954447c689792a57ec315a1183e95b3e","7f981e472a5cb16a6f4726c2b7cc1b3b38b41afa","f3b876222fdc804fd58ceb4302b02059d8821e8e","4e0927fe04684e990ed30fb263907dbe446625f9"],
"de02": ["edcf8074cff49d7b725b941a8936c131646765c5","72be09abbefef3311c76b684ac396ee55fffc8e8","c804fbe98183ce393772367d47874f018fcdd248","d242c10471abec4ed7414245019bee130e4f5789","e6d24b62e48430ccf1c5dd9ef2b0d5f97782a8cf","1f40aa0e0d64977852a3a5f0b5f4d3b70d7323aa"],
}

class Spr:
    def __init__(self, data):
        self.data = data
        if data[:3] != b"SPR": raise ValueError("Not SPR")
        width,height,cx,cy,nf,nc,dirs,interval = struct.unpack_from("<HHhhHHHH",data,4)
        if dirs != 8 or nf == 0 or nf % dirs or not 0 < nc <= 256:
            raise ValueError("Unexpected frame topology")
        self.count=nf//dirs
        self.center=(cx,cy) if (cx or cy) else ((160,192) if width>160 else (0,0))
        self.palette=data[32:32+nc*3]
        self.table=32+nc*3
        self.base=self.table+nf*8
    def frame(self, direction, index):
        data=self.data
        off,size=struct.unpack_from("<II",data,self.table+8*(direction*self.count+index))
        p=self.base+off; end=p+size
        if p+8>end or end>len(data): raise ValueError("Truncated frame")
        w,h,x,y=struct.unpack_from("<HHhh",data,p); p+=8
        if w>2048 or h>2048: raise ValueError("Unexpected cel dimensions")
        rgba=bytearray(w*h*4)
        for row in range(h):
            col=0
            while col<w:
                if p+2>end: raise ValueError("Truncated run")
                n,alpha=data[p:p+2];p+=2
                if not n or col+n>w: raise ValueError("Invalid row run")
                if alpha:
                    if p+n>end: raise ValueError("Truncated palette indices")
                    for k in range(n):
                        i=data[p+k]*3
                        if i+3>len(self.palette): raise ValueError("Invalid palette index")
                        z=(row*w+col+k)*4
                        rgba[z:z+4]=self.palette[i:i+3]+bytes((alpha,))
                    p+=n
                col+=n
        im=Image.frombytes("RGBA",(w,h),bytes(rgba)) if w and h else None
        return im,x-self.center[0],y-self.center[1]

def source_bytes(path,args):
    if args.source:
        return (args.source/path).read_bytes()
    with urllib.request.urlopen(BASE+path,timeout=60) as response:
        return response.read()

def file_id(part,code):
    return 12 if part in ("hd","hr") else (0 if code=="mg02" else 19) if part=="rw" else 15

def main():
    p=argparse.ArgumentParser()
    group=p.add_mutually_exclusive_group(required=True)
    group.add_argument("--source",type=Path)
    group.add_argument("--from-public-source",action="store_true")
    p.add_argument("--out",required=True,type=Path,help="New private output folder outside Git checkout")
    p.add_argument("--review-only",required=True,action="store_true")
    args=p.parse_args()
    out=args.out.resolve()
    repo=Path(__file__).resolve().parents[3]
    if out==repo or repo in out.parents: raise SystemExit("Do not export rights-uncleared artwork into Git")
    out.mkdir(parents=True,exist_ok=False)
    manifest={"schema":"jx_direct_preview_v1","review_only":True,"release_permission":"UNVERIFIED",
              "source_commit":PIN,"candidate":"MA_BD_015 / HD_012 / RW_019","sources":{},"clips":{}}
    for action,(code,cycle) in ACTIONS.items():
        assets={}
        for part,expected in zip(PARTS,EXPECTED[code]):
            path=FOLDER+f"ma_{part}_{file_id(part,code):03d}_{code}.spr"
            data=source_bytes(path,args)
            actual=hashlib.sha1(f"blob {len(data)}\0".encode()+data).hexdigest()
            if actual!=expected: raise ValueError("Source identity mismatch: "+path)
            assets[part]=Spr(data)
            manifest["sources"][path]={"git_blob":actual,"sha256":hashlib.sha256(data).hexdigest()}
        n=assets["bd"].count
        if any(s.count!=n for s in assets.values()): raise ValueError("Unsynchronized part frames")
        duration=cycle if cycle is not None else min(.85,max(.42,n/18))
        for name,(direction,order) in DIRS.items():
            frames=[{part:s.frame(direction,k) for part,s in assets.items()} for k in range(n)]
            b=[(x,y,x+im.width,y+im.height) for f in frames for im,x,y in f.values() if im is not None]
            x0=min(q[0] for q in b); y0=min(q[1] for q in b)
            width=max(q[2] for q in b)-x0; height=max(q[3] for q in b)-y0
            cols=min(8,n); rows=math.ceil(n/cols)
            atlases=[Image.new("RGBA",(cols*width,rows*height)) for _ in range(3)]
            split=order.index("rw")
            groups=[order[:split],["rw"],order[split+1:]]
            previews=[]
            for k,f in enumerate(frames):
                cells=[Image.new("RGBA",(width,height)) for _ in groups]
                for cell,parts in zip(cells,groups):
                    for part in parts:
                        im,x,y=f[part]
                        if im is not None: cell.alpha_composite(im,(x-x0,y-y0))
                for atlas,cell in zip(atlases,cells):
                    atlas.paste(cell,((k%cols)*width,(k//cols)*height))
                if action=="attack" and name=="right":
                    combined=Image.new("RGBA",(width,height))
                    for cell in cells: combined.alpha_composite(cell)
                    previews.append(combined)
            key=f"{action}_{name}"
            names=[f"{key}_{layer}.png" for layer in ("body_back","weapon","body_front")]
            for atlas,path in zip(atlases,names): atlas.save(out/path)
            manifest["clips"][key]={"count":n,"cols":cols,"cell":[width,height],"origin":[x0,y0],
                                     "cycle_secs":duration,"layers":names,"source_direction":direction}
            if previews:
                previews[0].save(out/"attack_right.gif",save_all=True,append_images=previews[1:],
                                 duration=round(duration*1000/n),loop=0,disposal=2)
    (out/"manifest.json").write_text(json.dumps(manifest,indent=2),encoding="utf-8")
    print(f"{len(manifest['clips'])} clips, {sum(c['count'] for c in manifest['clips'].values())} cels; private review only")
if __name__=="__main__": main()
