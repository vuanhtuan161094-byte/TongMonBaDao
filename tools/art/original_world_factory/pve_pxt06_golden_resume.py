"""Resume from the verified successful depth bake at f961d980. Never rerender art."""
import sys,json,hashlib,shutil
from pathlib import Path
tag,src,dst=sys.argv[1:]
src,dst=Path(src),Path(dst)
pins={"A":["d54d70e95ccf28fdcc2993b163b86f7887537eb5545a054fbe837e10d0bdfee3","f440470d144577cec708f277c92a9ab5f05ad6b70b2f997115737e56ace1df05","c7af6572e14dbf2b86ddc05122159771ed994e52417741cd62792b6a766536ea","3e4e4a1ef143275bcca00f3e4ad7ad2b5a6c5bddfb308b34e0e0480e73365af4","2b9580a73a4e3053288dc17628fef851053b71c9f8c34e6013415885ebea8b49"],"B":["9baaef062a03d3ce824ab8f774fe4c2dffd535650fdb212fced89336ec46bb3b","97127ab5ccce2d27b67bd2d2ab63a96e829eafbb54da3bf2076096f47e5e1931","5226c64164ec6b0e485941f64da028d2aec7a5e4824e554320ec1a179c22aeec","2d13c84857adc79e7bf435e60667f58ed19d193ad89a303e8399cbbea75ec842","61445543e32a6b552729c6e52063e943e2ecca8beac1b70e0bc580e5b71c20d1"],"C":["7a932447ac7f344a56625b8743ffcf4c4d3d91bd38640ea57e4f7382634e1cd4","09f4af3172f5c19c714b8ad4e7a7a53c9d32b6e30e1276155b295122c99f09a7","5eb3d70afeecce9214a92095f7d80c06f249411726ad7c85a2e0563552f2cf2b","00aa15b880831f8aea08150a809b488d1474bb5d1930b36ca6c40b19441b260d","248928841dd4cca0a697119169c6e7ffb7c39a7281a23ff20e83b233d8ff7d14"]}
names=("approved_master.png","full_depth.exr","surface_depth.exr","surface_only.png","bake_receipt.json")
for n,expected in zip(names,pins[tag]):
    p=src/n
    with p.open("rb") as f: actual=hashlib.file_digest(f,"sha256").hexdigest()
    assert actual==expected,(tag,n,actual)
    shutil.copyfile(p,dst/n)
r=json.loads((dst/"bake_receipt.json").read_text())
assert r["candidate"]==tag and r["art_only"] and not r["physical_activation"]
print("GOLDEN_BAKE_RESUME",tag,"50521175119","5/5 exact hashes, no Blender rerender")
