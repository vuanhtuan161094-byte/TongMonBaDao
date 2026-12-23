import hashlib,json,pathlib,sys,urllib.request
root=pathlib.Path(sys.argv[1]);out=pathlib.Path(sys.argv[2]);root.mkdir(parents=True,exist_ok=True);out.mkdir(parents=True,exist_ok=True)
base="https://media.githubusercontent.com/media/shrekshao/SwordsmanshipU3D/9ee8e42c9112faf6f5a792d7c67a13155470ea07/"
m="Assets/Models/Di-model/di_T_rigged_no_inner_legs_no_hat"
pins=[(m+".fbx","character.fbx",12467808,"5883660d003e2f2189eb075b81ab24f701c51b7ad04f58c989de079c61d4e350"),("Assets/Animations/animation_idle_battle.fbx","idle.fbx",212560,"3ffa0005618968a2bbc14db6f621b05c75af9b0e9cf01094e833997ea3fbc77b"),("Assets/Animations/animation_swing_left_swing.fbx","attack.fbx",230640,"550293eb3d1a78c034476211edd289948e0366907b1540303ec2408c90dd5381")]
for n,s,h in [("black_shoes.png",2573796,"0e637f00b484241d08ac83c06e44ad2290439133e4f4b936dcbf90230cdcf2fc"),("nolegbodyandhead.png",1230635,"ac5cfa8dbb2adea248b2b95c79d641d6c300636bf1cdc418b65b3a022838ba65"),("pants.png",2647549,"1e4c3ad9b3b44efa1010b56e8af67b275a17ef6479c36cd2cfb240ca49e4381d"),("rough_cloth.jpg",1898419,"c65416151d870943238eaad6e24f3f5eba2b8c412208b3feb1ab7c8cd8e77d5a"),("shirt_di.png",3582273,"19e5634a5556066cf010446ce17b453d1e48e233fc758577ca5eb864a808ef0b")]:pins.append((m+".fbm/"+n,"character.fbm/"+n,s,h))
r={"scope":"author-public reference only, license unspecified, no asset integration","files":[]}
for path,n,s,h in pins:
    x={"path":path};r["files"].append(x)
    try:
        with urllib.request.urlopen(urllib.request.Request(base+path,headers={"User-Agent":"TMB-reference"}),timeout=30) as f:b=f.read(s+1)
        x.update(bytes=len(b),sha256=hashlib.sha256(b).hexdigest())
        assert len(b)==s and x["sha256"]==h
        if n.endswith(".fbx"):assert b.startswith(b"Kaydara FBX Binary")
        t=root/n;t.parent.mkdir(parents=True,exist_ok=True);t.write_bytes(b);x["status"]="OK"
    except Exception as e:x.update(status="BLOCKED",error=repr(e))
    (out/"source_receipt.json").write_text(json.dumps(r,indent=2))
    if x["status"]!="OK":sys.exit(2)
