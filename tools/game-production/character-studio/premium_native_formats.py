"""Premium source-format adapter in existing Character Studio. Offline review only.
No re-rig, retarget, material invention, runtime changes, or binary commit.
"""
import bpy, pathlib, sys, json, math, hashlib, urllib.request, urllib.parse, re
from mathutils import Vector
from concurrent.futures import ThreadPoolExecutor

SOURCES = {
  "Jiyan": {
    "repo": "peroperoroooo/wuwa-assets",
    "pin": "0d0990927a95f310951448d104b325099833745b",
    "files": [
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/MI_R2T1JiyanMd10011Bangs.json",
        "7d4ffcaf9e189d6321c535df9834069fe91fd9cf",
        2787
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/MI_R2T1JiyanMd10011Down.json",
        "05c5dff8e71f4a578edf4bf2426174189ab0f1bc",
        3100
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/MI_R2T1JiyanMd10011Face.json",
        "4235bd702294fcd8c1f42b22e2bb22f205486cbb",
        2769
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/MI_R2T1JiyanMd10011Hair.json",
        "306b9c5494004345f8ef1dc350fe1d34263821d4",
        2711
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/MI_R2T1JiyanMd10011Up.json",
        "18101a1ddb029c1d71e418e91047e781e8473708",
        4417
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/MI_R2T1JiyanMd1001Eye.json",
        "767a9833e12f3a6f1c81fca18bc6cdc06e843b30",
        2821
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/R2T1JiyanMd10011.psk",
        "41912fd356d1df7fd9ccb3d852a99f60688f105d",
        4032152
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/T_R2T1JiyanMd10011Bangs_D.png",
        "219419486691d83ecf4ae116bc904800e0ff60f7",
        1857675
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/T_R2T1JiyanMd10011Bangs_HM.png",
        "164940dcb39e3a1c7bf2e7ae5bf4f42273adccfb",
        1429638
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/T_R2T1JiyanMd10011Down_D.png",
        "30cb002e99b5c09e2873a8a1a662b17fa0a2075c",
        3200397
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/T_R2T1JiyanMd10011Down_N.png",
        "d1037574eff4e1dd39be4925f28a5cb5d68fcbd0",
        3808246
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/T_R2T1JiyanMd10011Eye_D.png",
        "bd3e53afcc59d0edc971741be4e0cbd7892f94b2",
        1219076
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/T_R2T1JiyanMd10011Face_D.png",
        "b6f2aa111a24441d813d72a80549a02a140ef442",
        857275
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/T_R2T1JiyanMd10011Hair_D.png",
        "0103f4694df96fbdda991a54496ac1e8954c623b",
        1434713
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/T_R2T1JiyanMd10011Hair_HM.png",
        "b4dc41792484b841c991146366b26dcf8a837a46",
        1171268
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/T_R2T1JiyanMd10011Up_D.png",
        "4f4c0df1fb5f06cdc2c848046fd1bdb7da09f7e3",
        4100767
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/T_R2T1JiyanMd10011Up_FX.png",
        "9a2772d5b6b845561d55314a49069d7c0009903b",
        19836
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/T_R2T1JiyanMd10011Up_ID.png",
        "d221e874d07ce1f11ddda78f16c85f21107ca5bf",
        127590
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/T_R2T1JiyanMd10011Up_N.png",
        "234adb962d0fc0e6864626c9a0e46b14b4a9ba6c",
        4180323
      ],
      [
        "Character/Jiyan/R2T1JiyanMd10011/Model/T_R2T1JiyanMd10011_Skin.png",
        "968d85e99324eb74bcff607ad63004ee96281bca",
        1559
      ]
    ]
  },
  "Jianxin": {
    "repo": "peroperoroooo/wuwa-assets",
    "pin": "0d0990927a95f310951448d104b325099833745b",
    "files": [
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/MI_R2T1JianxinMd10011Bangs.json",
        "f317e1163678e79c45b42ef655173c63ad93d2cd",
        2733
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/MI_R2T1JianxinMd10011Down.json",
        "395d27f649f73c71d0f5c511dc51cdaf4f47b1d2",
        3726
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/MI_R2T1JianxinMd10011Eye.json",
        "e023b6b2d629a2ee78d2ef01b3bfc9c0507d8d94",
        3496
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/MI_R2T1JianxinMd10011Face.json",
        "d9e52a2555cf91640f97e5dde09e93e6b56a6fd0",
        2372
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/MI_R2T1JianxinMd10011Hair.json",
        "c05078b5621e9fc514f803575db09c0b1c6c3ac3",
        2814
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/MI_R2T1JianxinMd10011Up.json",
        "cb37506f8557450152962c34b29215643203fc1f",
        3924
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/R2T1JianxinMd10011.psk",
        "411767ae83aecf263d0bfd0c8ef13bc8e424eb73",
        4405172
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/T_R2T1JianxinMd10011Bangs_D.png",
        "3b63fb9a7ce00f4476a58a261c8566e9aa7f8f70",
        1276586
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/T_R2T1JianxinMd10011Bangs_HM.png",
        "3df977a2bfeac9f6bc41ba9f17e34216903d5386",
        628743
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/T_R2T1JianxinMd10011Down_D.png",
        "c33cf4694ccf53fb61a1c4873d37353b3cb3070a",
        2626268
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/T_R2T1JianxinMd10011Down_ID.png",
        "963d30dce6e095c6638e1c5a970192d1b1cf169f",
        38758
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/T_R2T1JianxinMd10011Down_N.png",
        "d00f5961ff7e40bcc0fb7cd5a5db0963580072a9",
        3652480
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/T_R2T1JianxinMd10011Eye_D.png",
        "46fd850b69cd36a6b0649b037a6e0da946b9785c",
        846234
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/T_R2T1JianxinMd10011Face_D.png",
        "8c5f4c0c0b60f8b6ba8382cfc471a2831422d267",
        1198327
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/T_R2T1JianxinMd10011Hair_D.png",
        "ec18819b860a11d10cea8fa0783fc2ef61a39e1c",
        1587865
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/T_R2T1JianxinMd10011Hair_HM.png",
        "0b0db6ffb1fd401b4463c8d3631924a95d2247a2",
        733542
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/T_R2T1JianxinMd10011Up_D.png",
        "7fc3d4290ade12afb38a6560d6628728a9a30803",
        2126662
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/T_R2T1JianxinMd10011Up_ID.png",
        "6ec26df6c50d8196ec0a53f42b0c515b2cafe3bf",
        22847
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/T_R2T1JianxinMd10011Up_N.png",
        "10180884439e5290760332c313cb71049f53a690",
        3339937
      ],
      [
        "Character/Jianxin/R2T1JianxinMd10011/Model/T_R2T1JianxinMd10011_Skin.png",
        "2a3cd902d9ae79b46c446635ece3261693e833e2",
        1350
      ]
    ]
  },
  "Jinxi": {
    "repo": "peroperoroooo/wuwa-assets",
    "pin": "0d0990927a95f310951448d104b325099833745b",
    "files": [
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/MI_R2T1JinxiMd10011Bangs.json",
        "9ab8ef27cc3f75d2eef1e5f9fb98745a0f1ebc37",
        2871
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/MI_R2T1JinxiMd10011Down.json",
        "e22fab373921bbafdade20f7cd5418c38cee3b4e",
        4045
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/MI_R2T1JinxiMd10011Eye.json",
        "5cc2bfc76c6756f29dfc7e8d7199e723e5934fb2",
        3342
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/MI_R2T1JinxiMd10011Face.json",
        "05f272a0270eb677fc4a2b4c2726bdc91cf397bd",
        2806
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/MI_R2T1JinxiMd10011Hair.json",
        "ed3b102cf052f0a2783f4847313fa30deb7fcbdd",
        3031
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/MI_R2T1JinxiMd10011Skirt.json",
        "982afe25141fbc099acf047616bb4fc0e3724fc6",
        3212
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/R2T1JinxiMd10011.psk",
        "ea9c154ec8e10434c8b5366b36b848c3daee37fc",
        5813336
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/T_R2T1JinxiMd10011Bangs_D.png",
        "cf4405d9bf9330560c694b32749fff3d33cac13a",
        1183625
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/T_R2T1JinxiMd10011Bangs_HM.png",
        "f6fa57df1f25f48637fc8b73ea06477800faff59",
        448258
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/T_R2T1JinxiMd10011Down_D.png",
        "a293c9caa5f631f9c02f581f234199cb679f3927",
        3990996
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/T_R2T1JinxiMd10011Down_ID.png",
        "db1378b33fc7b69009365405cb9f895b068a2984",
        43776
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/T_R2T1JinxiMd10011Down_N.png",
        "349447a3a9cf7c76eaf1e901d8927b5874d6ca83",
        4419131
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/T_R2T1JinxiMd10011Eye_D.png",
        "6301026b4c1ff3de01fd6ab3858138bc217fef1c",
        1605086
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/T_R2T1JinxiMd10011Face_D.png",
        "c99953b9a874b995a9ae7872bf59ccfdc4bcc817",
        642859
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/T_R2T1JinxiMd10011Hair_D.png",
        "47e67503150b2983d049593bc863d89422ecbb7c",
        532273
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/T_R2T1JinxiMd10011Hair_HM.png",
        "50eb9f06d90d61e29b2c86a54260d1c6f5d78228",
        1007155
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/T_R2T1JinxiMd10011Skirt_D.png",
        "fa2014c0a10ac6b4ace75a73cd82edc5bca929ac",
        4087649
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/T_R2T1JinxiMd10011Skirt_N.png",
        "7a8c1ffdbd50a7c90bde303f93c85132169cfe0a",
        4892927
      ],
      [
        "Character/Jinxi/R2T1JinxiMd10011/Model/T_R2T1JinxiMd10011_Skin.png",
        "216e80538599b84191b86224e13fc6ebcd55f63d",
        1387
      ]
    ]
  },
  "Sekiro": {
    "repo": "EanoJiang/SekiroToUnity",
    "pin": "b5219f46aa3082fc176abb3fc8f0e761576b9c87",
    "files": [
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Animation/Fbx/c1020@Skeleton.fbx",
        "5fc019577fd3b82757f712c98d9911073f425828",
        4012784
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Animation/Fbx/c1020@a000_003000.fbx",
        "738275dab7b55069c3c09313e64edda8b90aa5fc",
        3427504
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Materials.meta",
        "9b8c20c4ec733f19d62e455ba812139cf84cb4f8",
        172
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Materials/c1020_acc.mat",
        "c797f0c6acd9e318aee8783d9f249926ff2b9657",
        2305
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Materials/c1020_acc.mat.meta",
        "3c6015fa92c84ae02926e974abaa052a7c5e92c1",
        188
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Materials/c1020_body_01.mat",
        "a2c5bcf12bb7b35f8a83392bb848c319371aa4b7",
        2386
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Materials/c1020_body_01.mat.meta",
        "30121d456d506eed9f6e59f868249226a8a57bc2",
        188
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Materials/c1020_cloth_01.mat",
        "2174c211dd7db9f48f13dc084d6a34922c794228",
        2310
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Materials/c1020_cloth_01.mat.meta",
        "95c49dbfa6c35bff8ce912ab9a204a5acc350654",
        188
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Materials/c1020_cloth_02.mat",
        "bc5c4ddb099227305719bfb060558d5893439b09",
        2310
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Materials/c1020_cloth_02.mat.meta",
        "007a2381a58ecada77878ba3d1f9e7939acdbbbd",
        188
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Materials/c1020_head_01.mat",
        "c060818a640047ad74bcd58b30a45bb24cdae80b",
        2386
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Materials/c1020_head_01.mat.meta",
        "dba30657da91a3931f0336440c93693e423b51ef",
        188
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Materials/c1020_weapons.mat",
        "6c38881e723505fd920aaa8fb679302552d596e6",
        2386
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Materials/c1020_weapons.mat.meta",
        "6cc3f20af77fedbf7e31a2e2227faf8682985eb5",
        188
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures.meta",
        "7f5895bcdf6aaccb167d5ef4ff3dad3eead7455f",
        172
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_Fabric_02_a.PNG",
        "916b28379a2451bae12feae3b28dfdc237b342ef",
        114128
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_Fabric_02_a.PNG.meta",
        "3578619992cfa6e984001d26c669db70fb4ba6ce",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_Fabric_02_n.PNG",
        "4d317e41fa844eebc2e629ff5bc398c7f3ee3a80",
        165708
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_Fabric_02_n.PNG.meta",
        "07607affb96497822b51135cfa3c4804caf8efb9",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_Spun_gold_a.PNG",
        "3af35f5377456bd6c65e9a491b61d28f128b4c6a",
        126713
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_Spun_gold_a.PNG.meta",
        "4cdd34dece6e3514a6340dcec1a323092a23c305",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_Spun_gold_n.PNG",
        "e5d18ec358b3715b639edc16f81003015872f542",
        713485
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_Spun_gold_n.PNG.meta",
        "90e16b142f94c17c42c069d2d8553f409f1f0bcd",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_acc_a.PNG",
        "b0b5fb8217681e6c44711e17ed10ea964794b46f",
        700327
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_acc_a.PNG.meta",
        "a460bb2c8c4804a021b1e9557108dc59e6809210",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_acc_n.PNG",
        "c7f4e393b2c7acc128779c6a6b1a05ce08b5898b",
        908641
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_acc_n.PNG.meta",
        "5945562ff7f925ae86539a7d71667d1d7105d739",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_body_01_a.PNG",
        "9b68357c789eb65713ae67bc41a406a20ab02321",
        3702995
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_body_01_a.PNG.meta",
        "ce370b88e2c98167aa9c5a5190a8c5fdc1824f69",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_body_01_m.PNG",
        "3ecb1cc30fdb277d624a50947e9274f32bed2fa3",
        45905
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_body_01_m.PNG.meta",
        "653a6f61b0eefdd7a1f3e6e663b4c8b0d21a8f30",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_body_01_n.PNG",
        "54560e393434063cf4c7c8046ad3d7a24b4a7678",
        3924961
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_body_01_n.PNG.meta",
        "b2a664002a66623219b9462f3d73bb5af13e5483",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_cloth_01_a.PNG",
        "7d16f28a387f0f09340569e74d4c19e88df2daac",
        964376
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_cloth_01_a.PNG.meta",
        "e19c80e8ab1303fe7ef0a4c76c0686759c8892c9",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_cloth_01_n.PNG",
        "faaa22acee49cd0de3efca507bbfc07006537fb7",
        941412
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_cloth_01_n.PNG.meta",
        "3070533fddba57844840be08f1e69b24dfeca9a7",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_cloth_02_a.PNG",
        "c22a64bc6898b2f57d7ebf8dd8108835d01e745c",
        1216516
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_cloth_02_a.PNG.meta",
        "3124fcb6d8b68cebd4a8a14db869589aa98ca035",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_cloth_02_n.PNG",
        "95f2f0a7ab4767c9ef273213443dfd7f996ff8d5",
        1440641
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_cloth_02_n.PNG.meta",
        "053dade9175ff39370fcf6d5bb43160b1490e9f3",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_head_01_a.PNG",
        "46d70ad717c70fdafd96924192f826265d6787c1",
        425045
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_head_01_a.PNG.meta",
        "9cbb98e212815a921b0a7c0ac2053ef19d452b06",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_head_01_m.PNG",
        "c9834f4b0a9aeabecdbe6f57a24f3263061d76cb",
        974
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_head_01_m.PNG.meta",
        "eb79afba6dcdd87829995299c0eb5da4b2da0fe3",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_head_01_n.PNG",
        "0b08a741843fa49d245add92551d95e1860b7572",
        576580
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_head_01_n.PNG.meta",
        "117cf91a0d2c12ed949cbfd491fc081e90988042",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_weapons_a.PNG",
        "fc07919c96302c1d8bed8116e037bda21f6855de",
        399321
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_weapons_a.PNG.meta",
        "55b640f93f10b1f246fcc3554ab627fdfdcbd1d9",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_weapons_m.PNG",
        "74b90decd7ec4a8ba42f46533a7912cf45fd2f0c",
        9006
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_weapons_m.PNG.meta",
        "b6dad09a26001a5a87fc273e8b7460d3ddf49f8e",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_weapons_n.PNG",
        "8903d18ca62e048b72237c8dbd619fa0a09b01a2",
        322378
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/Textures/c1020_weapons_n.PNG.meta",
        "9e1ff2233b67553c56f66cd5f23e3e0c40be01d2",
        2591
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/c1020.fbx",
        "55cebc0e3cb85883264f987da5984bd641d5aff6",
        8648444
      ],
      [
        "Assets/JiangYinuo/Character/Sekiro/c1020/Fbx/Model/c1020.fbx.meta",
        "226f1c7cf495df1b85c220b39dffec311c43309c",
        2830
      ]
    ]
  }
}
actor,out_name,addon_dir=sys.argv[sys.argv.index("--")+1:]
out=pathlib.Path(out_name).resolve();out.mkdir(parents=True,exist_ok=True)
cache=out.parent/("source-"+actor);cache.mkdir(exist_ok=True)
entry=SOURCES[actor]
receipt={"actor":actor,"source_repo":entry["repo"],"source_commit":entry["pin"],"status":"INTAKE","source_files":[],"materials":[],"blender":bpy.app.version_string,"motion_status":"SOURCE_MISSING" if actor!="Sekiro" else "PENDING_BIND_PROOF","native_no_retarget":True,"visual_approval":False}
def save():
 (out/"receipt.json").write_text(json.dumps(receipt,indent=2,ensure_ascii=False),encoding="utf-8")
def acquire(row):
 p,blob,n=row;dst=cache/p;dst.parent.mkdir(parents=True,exist_ok=True)
 if dst.exists():raw=dst.read_bytes()
 else:
  url="https://raw.githubusercontent.com/"+entry["repo"]+"/"+entry["pin"]+"/"+urllib.parse.quote(p,safe="/")
  with urllib.request.urlopen(url,timeout=90) as f:raw=f.read()
  dst.write_bytes(raw)
 assert len(raw)==n and hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()==blob,p
 return {"path":p,"git_blob":blob,"sha256":hashlib.sha256(raw).hexdigest(),"bytes":n}
with ThreadPoolExecutor(max_workers=5) as pool:receipt["source_files"]=list(pool.map(acquire,entry["files"]))
save()
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene;s.render.fps=60
def texture_path(name):
 return next((p for p in cache.rglob("*") if p.is_file() and p.name.lower()==name.lower()),None)
def mat_nodes(m,diffuse,normal=None,metal=None,alpha=False):
 m.use_nodes=True;nt=m.node_tree
 bs=next((n for n in nt.nodes if n.type=="BSDF_PRINCIPLED"),None)
 if not bs:return
 # Exact source textures, standard Blender shader preview. Do not claim proprietary toon parity.
 if diffuse:
  t=nt.nodes.new("ShaderNodeTexImage");t.image=bpy.data.images.load(str(diffuse),check_existing=True);t.image.colorspace_settings.name="sRGB"
  nt.links.new(t.outputs["Color"],bs.inputs["Base Color"])
  if alpha:nt.links.new(t.outputs["Alpha"],bs.inputs["Alpha"])
 if normal:
  t=nt.nodes.new("ShaderNodeTexImage");t.image=bpy.data.images.load(str(normal),check_existing=True);t.image.colorspace_settings.name="Non-Color"
  n=nt.nodes.new("ShaderNodeNormalMap");nt.links.new(t.outputs["Color"],n.inputs["Color"]);nt.links.new(n.outputs["Normal"],bs.inputs["Normal"])
 if metal:
  t=nt.nodes.new("ShaderNodeTexImage");t.image=bpy.data.images.load(str(metal),check_existing=True);t.image.colorspace_settings.name="Non-Color"
  sep=nt.nodes.new("ShaderNodeSeparateColor");nt.links.new(t.outputs["Color"],sep.inputs["Color"]);nt.links.new(sep.outputs["Red"],bs.inputs["Metallic"])
 receipt["materials"].append({"material":m.name,"diffuse":str(diffuse.relative_to(cache)) if diffuse else None,"normal":str(normal.relative_to(cache)) if normal else None,"metallic":str(metal.relative_to(cache)) if metal else None})
if actor=="Sekiro":
 src=next(cache.rglob("c1020.fbx"));bpy.ops.import_scene.fbx(filepath=str(src),use_anim=False,automatic_bone_orientation=False)
 # Resolve Unity texture references by exact GUID in the paired source metadata.
 guids={}
 for p in cache.rglob("*.meta"):
  m=re.search(r"^guid:\s*([a-f0-9]+)",p.read_text(errors="replace"),re.M)
  if m and p.name.lower().endswith(".png.meta"):guids[m.group(1)]=p.with_suffix("")
 for m in bpy.data.materials:
  p=texture_path(m.name+".mat")
  if not p:continue
  text=p.read_text()
  def by_guid(slot):
   hit=re.search(r"- "+re.escape(slot)+r":\s*\n\s*m_Texture:\s*\{[^}]*guid:\s*([a-f0-9]+)",text)
   return guids.get(hit.group(1)) if hit else None
  mat_nodes(m,by_guid("_MainTex"),by_guid("_BumpMap"),by_guid("_MetallicGlossMap"))
 receipt["material_note"]="Unity GUID-resolved source textures; standard Blender shader, no game-specific shader claim"
 # Probe the source motion separately, do not assign an action from a different bind basis.
 # Source motion FBX contains a Unity Null transform hierarchy, not matching imported Blender armature actions.
 existing=set(bpy.data.objects)
 clip=next(cache.rglob("c1020@a000_003000.fbx"))
 bpy.ops.import_scene.fbx(filepath=str(clip),use_anim=True,automatic_bone_orientation=False)
 added=[o for o in bpy.data.objects if o not in existing]
 target=[o for o in existing if o.type=="ARMATURE"]
 source=[o for o in added if o.type=="ARMATURE"]
 receipt["motion_probe"]={"source_clip":clip.name,"imported_object_types":{t:sum(o.type==t for o in added) for t in sorted({o.type for o in added})},"source_armatures":len(source),"target_armatures":len(target),"source_action_names":[a.name for a in bpy.data.actions]}
 for o in added:bpy.data.objects.remove(o,do_unlink=True)
 receipt["motion_status"]="BLOCKED_NATIVE_BIND_COMPATIBILITY_NOT_PROVEN"
else:
 sys.path.insert(0,str(pathlib.Path(addon_dir)))
 # Wheel contains an implicit namespace (psk_psa_py/shared); zipimport cannot resolve it.
 import zipfile
 wheel=next(pathlib.Path(addon_dir).glob("io_scene_psk_psa/wheels/*.whl"))
 wheel_dir=cache/"wheel-unpacked"
 with zipfile.ZipFile(wheel) as z:
  z.extractall(wheel_dir)
 assert (wheel_dir/"psk_psa_py/shared/data.py").is_file()
 sys.path.insert(0,str(wheel_dir))
 import io_scene_psk_psa as addon
 addon.register()
 from psk_psa_py.psk.reader import read_psk_from_file
 from io_scene_psk_psa.psk.importer import PskImportOptions,import_psk
 src=next(cache.rglob("*.psk"));psk=read_psk_from_file(str(src));opts=PskImportOptions();opts.bone_orientation="ORIGINAL";opts.scale=.01;opts.bone_length=1.0
 res=import_psk(psk,bpy.context,actor,opts)
 assert res.armature_object and res.mesh_object
 receipt["import_warnings"]=res.warnings;receipt["native_psk_bones"]=len(psk.bones);receipt["native_psk_weight_records"]=len(psk.weights)
 for m in res.mesh_object.data.materials:
  if m is None:continue
  p=texture_path(m.name+".json")
  if not p:
   receipt["materials"].append({"material":m.name,"status":"SOURCE_METADATA_MISSING"});continue
  tex=json.loads(p.read_text()).get("Textures",{})
  value=next((tex[k] for k in ("MainTex","PM_Diffuse","Diffuse","BaseColor","BaseColorTexture") if isinstance(tex.get(k),str)),None)
  if not value:value=next((v for k,v in tex.items() if isinstance(v,str) and v.split(".")[-1].endswith("_D")),None)
  diffuse=texture_path(value.split(".")[-1]+".png") if value else None
  # The game packs normals/roughness/metal into shared channels; do not connect them as ordinary normal maps.
  mat_nodes(m,diffuse)
 receipt["material_note"]="Exact MainTex/PM_Diffuse from source JSON; packed toon normal/mask and proprietary shader not reconstructed"
 receipt["motion_status"]="NO_PSA_IN_PINNED_SOURCE"
meshes=[o for o in s.objects if o.type=="MESH"];arms=[o for o in s.objects if o.type=="ARMATURE"]
assert meshes and arms
receipt["mesh_objects"]=len(meshes);receipt["armatures"]=[{"name":o.name,"bones":len(o.data.bones)} for o in arms];receipt["vertex_groups"]=sum(len(o.vertex_groups) for o in meshes)
assert any(o.vertex_groups and any(m.type=="ARMATURE" for m in o.modifiers) for o in meshes)
bpy.context.view_layer.update()
pts=[]
for o in meshes:
 e=o.evaluated_get(bpy.context.evaluated_depsgraph_get())
 pts.extend(e.matrix_world@Vector(v) for v in e.bound_box)
lo=Vector([min(v[i] for v in pts) for i in range(3)]);hi=Vector([max(v[i] for v in pts) for i in range(3)]);center=(lo+hi)/2;h=hi.z-lo.z
assert h>1e-5 and math.isfinite(h)
receipt["bounds"]=[list(lo),list(hi)];save()
s.render.resolution_x=1280;s.render.resolution_y=720;s.render.resolution_percentage=100
try:s.render.engine="BLENDER_EEVEE_NEXT"
except:s.render.engine="BLENDER_EEVEE"
s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB"
s.world=bpy.data.worlds.new("Native audition neutral");s.world.use_nodes=True;bg=s.world.node_tree.nodes["Background"];bg.inputs[0].default_value=(.17,.19,.23,1);bg.inputs[1].default_value=.5
def aim(o,t):o.rotation_euler=(t-o.location).to_track_quat("-Z","Y").to_euler()
camd=bpy.data.cameras.new("Native audition");cam=bpy.data.objects.new("Native audition",camd);s.collection.objects.link(cam);s.camera=cam;camd.type="ORTHO";camd.clip_end=max(100,h*20);camd.clip_start=max(.0001,h*.0001)
lights=[]
for name,xyz,power in [("Key",(-1,-1.8,1.5),450),("Fill",(1,-.7,.7),160),("Rim",(.2,1.5,1.4),300)]:
 d=bpy.data.lights.new(name,"AREA");o=bpy.data.objects.new(name,d);s.collection.objects.link(o);d.energy=power*(h/1.75)**2;d.size=h*.9;lights.append((o,Vector(xyz)))
# Native orientation unknown for FBX/PSK source; label camera by actual azimuth rather than assuming front.
for deg in (0,90,180,270):
 a=math.radians(deg);rot=lambda v:Vector((math.cos(a)*v.x-math.sin(a)*v.y,math.sin(a)*v.x+math.cos(a)*v.y,v.z))
 cam.location=center+rot(Vector((0,-1,.08)))*h*3;aim(cam,center)
 for light,v in lights:light.location=center+rot(v)*h;aim(light,center)
 q=cam.rotation_euler.to_matrix();right=q@Vector((1,0,0));up=q@Vector((0,1,0))
 xs=[v.dot(right) for v in pts];ys=[v.dot(up) for v in pts]
 cam.location+=right*((min(xs)+max(xs))/2-cam.location.dot(right))+up*((min(ys)+max(ys))/2-cam.location.dot(up))
 camd.ortho_scale=1.12*max(max(xs)-min(xs),(max(ys)-min(ys))*1280/720)
 s.render.filepath=str(out/("view_%03d.png"%deg));bpy.ops.render.render(write_still=True)
receipt["status"]="STATIC_RENDERED_PENDING_VISUAL";save()
