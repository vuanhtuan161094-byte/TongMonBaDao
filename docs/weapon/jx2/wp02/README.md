# WP02 — Native Grip & Motion / RENDERED CANDIDATE, NOT LOCKED

Parent weapon HEAD 7480fd9392a5c24b0d4e958353954702bf8e1e7d. PR72 live 93bec328280030be2db2958386ef598aa643e5cc. Chat01 branch observed at same PR72 base; CF01 private master separately verified. No shared skeleton, registry, gameplay, VFX, factory, runtime or main modification. No new CI.

Dependencies byte-verified with SHA256 and ZIP CRC:
- WP01 1eOT1nVHfoN6aVeJbxDsNXgnrGTn82CGz SHA256 005dd0b2437c2d49a51db42d09097bffae3e755fcd3f9cf87552b4fee6e03bda.
- CF01 18t3OkVrVslK7n4GLVPoFFCYRhgnyuIPR SHA256 2b3e49aceffd8dfeaf03395fd48614d60cee1b61986f860f956b8ac535711f83. Exact CF01 MA_STD WZ012 mesh/weight/texture read-only, weighted bone coverage checked. Exact historical R1/R2 transfer equivalence remains unverified.
- Reused 14 original WP01 weapon meshes byte-equivalent. Source skills table 0xe3181eca rows 3/4 both declare 单手类剑暴击,单手类剑攻击03 for Blade/Sword. Found critical binary, not normal 03. All twelve configurations now have source-declared native critical attack, plus native ready and run. 22 distinct ANI clips snapshotted read-only, 681 sample instances. No invented saber animation.
- Polar decomposition of native S_HR/S_HL linear matrices removes scale; native direction/origin retained apart from bounded static lateral offsets, original mesh scale and x-pivot unchanged. Finger/palm weighted vertex grip-axis proxy, shaft cross-section, nearest non-hand body vertex diagnostic. Retained seven offsets across six weapons, reverted three trials (sword01, staff, brush); four bow/claw meshes unchanged. No signed collision proof or certified hand fit. Spear/staff secondary hand not consistently near shaft; cane guard/critical near, run separated. Brush critical has large socket/palm separation, not claimed intentional detachment. Bow/claw semantics open.
- Python/Numba CPU raster + FFmpeg actual native sample hold at ANI ms/sample, two viewpoints, 1280x720 60fps, 3294 encoded frames, 54.9s, full decode exit 0. No interpolation claim. Replay script reproduced one selected saber frame pixel-identically. Blender/Godot unavailable in local environment; original client engine parity unverified.
- ONE HTML existing WP01 viewer adapted with exact CF01 body and actual mesh/texture switching, source cadence, original-grip toggle. JS syntax and serialized data checked. Chromium local navigation ERR_BLOCKED_BY_ADMINISTRATOR; runtime not verified.

Private Drive folder 10CC1StfNvz9NgJKJ5MoaWRrhwK6yj10T, all three uploaded metadata digests match locally:
- master 1MWn-4J16MlF2CdoyrIbk2HsX4vlzbYQl, 30748536 bytes, SHA256 2f010b4ec2771e077a5c9f5c4c7d0ed7b8b4e1205bb095c399382838cf433aed. Manifest, reproducible replay, executed cells, clips, evidence; CRC clean.
- HTML 13MRxGalafA5XcVs64GRbAfximAD_OEzM, SHA256 adac48cf7e484ac01cb86c16d4aa1cbf9907efe344bc4730e6ec4ca582327e88
- MP4 1DRZm9olFozPK6aX65cW6_UDOdHC6EuT1, SHA256 a5f3535b358c126e08dd2de1f492376fa3f4d9ca3b953736a8b963712cca4d7b

Rights unverified; private research only. WP02 not native engine/runtime/visual LOCK. Next: target grip/shaft and collision semantics with source contract, no bulk promotion.
