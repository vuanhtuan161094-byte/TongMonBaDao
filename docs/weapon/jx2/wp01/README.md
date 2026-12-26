# WP01 — Native Weapon Pilot / PRIVATE REVIEW CANDIDATE

Base PR72 checkpoint: 93bec328280030be2db2958386ef598aa643e5cc
Owned branch: jx2/03-weapon. No shared registry, body skeleton, game runtime or main changes.

Execution receipt: original image.pak (580897553 B) and Update_c.pak (817582428 B) reconstructed from verified parts, SHA-256 matched. 375 source configurations; 323 preliminary texture-linked rows (not proven equivalent to R2 293). 12 selected configurations, nine families, 14 equipped meshes. 25 distinct MA_STD source clips; 10 weapons have attack playback, two sabers have only ready/hit/run. 539 source frames rendered, 1078 output frames, 1280x720 30fps MP4. Review cadence 15 source samples/s, not engine timing. HTML contains actual selectable mesh/texture, baked native bone-derived body poses and native socket matrices, WebGL runtime not accepted (file navigation blocked, alternate set_content test timed out).

Exact R2 archive and MA_STD R1 transfer not located; reconstructed MA_STD source base from original PAK, not R1 byte-equivalence. Native S_HR/S_HL normalized rotation and origin pivot candidate; two-hand alignment, direction/scale and original shader not certified. All-zero alpha interpreted opaque. First resolved diffuse candidate. Qin omitted in favor of second bow due missing male qin action. No substitute attack for sabers. No Godot/Blender run claimed; Python/Numba CPU raster and FFmpeg actually executed. Existing runner WPF03 run 51282805245 and artifact 17640597516 inspected; no new CI.

Private Drive folder 10CC1StfNvz9NgJKJ5MoaWRrhwK6yj10T:
- Master ZIP 1eOT1nVHfoN6aVeJbxDsNXgnrGTn82CGz, SHA256 005dd0b2437c2d49a51db42d09097bffae3e755fcd3f9cf87552b4fee6e03bda (CRC clean; manifest, executed Python transcript, owned weapon binaries, evidence).
- ONE HTML 1C4qsfWmBmULq3Td-mqt5cAOSygiflXvq, SHA256 c3f9042a97ec7f125172a72b87b35117b47c933275a3d67405c9cee4b5ba5b37.
- MP4 1R8G9aWWLPNC6CAv53dqLK7OYVmA6PHBG, SHA256 b68b8f881bcb63002354389996a635fd30ae662d611d6629fde6661d5705d9fe.
All three Drive metadata SHA256s matched, owner-only permissions. Rights not verified; no publication. No master promotion or WP01 PASS.
