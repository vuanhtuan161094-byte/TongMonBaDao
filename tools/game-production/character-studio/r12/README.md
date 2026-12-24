# JX3-04 R12 | Dressed sword motion review

24 December 2026. Owner requested a single complete video covering all 12 moves with costume, hair, ornaments and sword. This expands the previous body-only review to a private dressed render. Owner review is **open**. Keep R4 static, R7.2 rejected, G1 open, VFX HOLD, gameplay, One Game, Save v5 and all existing locks unchanged. No Godot integration, merge, release or visual signoff. No third-party binary in Git.

## Bàn giao R12 và kế hoạch tiếp theo

**Mốc nguồn** [9b2262e9](https://github.com/vuanhtuan161094-byte/TongMonBaDao/commit/9b2262e9d14e64b4f0917630b3f13d8d2db278d9) trên Draft PR72. Khi tiếp nhận, kiểm tra HEAD mới nhất, đối chiếu các thay đổi ở Character Studio và [Q06](../../../../docs/operations/luna/checkpoint/q06.md) rồi dùng mốc này để so sánh. Video riêng, mã kiểm tra, cách khôi phục và số khung từng động tác ở các mục bên dưới. Chỉ có yêu cầu bàn giao và lập kế hoạch. Chưa có quyết định duyệt mỹ thuật hay lệnh sản xuất R13.

### Phần có thể kế thừa

- Giữ mẫu tĩnh R4. Dùng bản sao có trang phục R12, mốc giải phẫu R11B, bốn FBX TC từ Drive, vị trí cầm kiếm, vật liệu và góc máy làm đối chứng. Không ghi đè nguồn hoặc dùng lại trọng số đã bị loại.
- Video đã kiểm tra thời lượng, khung hình và độ ổn định tương đối của tay với kiếm. Số đo tay–kiếm không chứng minh ngón tay ôm đúng chuôi hay cổ tay xoay tự nhiên. Cần xem cả hai vai, ngón cái, lòng bàn tay, cổ tay và tiếp đất.
- Có 12 đoạn trình diễn. Ba nhát chém và hai kỹ năng có chung nguồn combo. Né, trúng đòn và ngã có phần chuyển động dựng bằng mã. Chưa có bộ 12 clip tái sử dụng độc lập trên rig đích. Chưa xác nhận rig gốc, va chạm vải, chuyển trạng thái hoặc chạy trong Godot.

### Điểm cần kiểm tra khi nối vòng

Đọc dữ liệu đỉnh 3D đã lưu, trước khi chiếu lên màn hình. Với mỗi tệp, lấy khoảng cách Euclid giữa cùng một đỉnh ở khung đầu và cuối, nhân 1.000 để đổi sang mm rồi lấy giá trị lớn nhất. Chỉ số đỉnh tính từ 0 trên mảng ghép trong film.py.

| Đoạn | Tệp trong takes | Đỉnh | Chênh lệch đầu–cuối | Bước lớn nhất giữa hai khung liền nhau của đỉnh đó trong đoạn |
|---|---|---:|---:|---:|
| Tĩnh tâm | 00.npy | 94 | 32,63 mm | 3,03 mm |
| Thủ kiếm | 01.npy | 4135 | 31,15 mm | 3,53 mm |
| Đi bộ | 02.npy | 149 | 43,39 mm | 40,40 mm |
| Chạy | 03.npy | 1125 | 83,87 mm | 32,67 mm |

Đây là tín hiệu cần kiểm tra nếu phát lặp. Video hiện tại cắt sang động tác khác. Các giá trị này không đo độ trượt chân. Ưu tiên dải áo thuộc thành phần 2 của lưới 0979 khi chạy và tóc ở tư thế thủ kiếm. Kiểm tra lịch sử chuyển động ở đầu vòng trong actor.py, nhất là mẫu trễ sáu khung, pha dao động và vận tốc tại điểm nối. Khi đo lại, dùng cùng thứ tự đỉnh hoặc ánh xạ về cùng vị trí trên bề mặt nếu đổi lưới.

### Thứ tự thực hiện đề xuất

1. **R13 · Chốt vai, tay cầm và chân trụ trên một nhân vật.** Đọc phản hồi duyệt R12 nếu có. Dùng đúng mẫu JX3-04, chọn Thủ kiếm, Chạy, Chém chéo và Gục ngã từ video làm bốn tình huống đối chứng. Kiểm tra xương đòn, tâm xoay vai, khuỷu, cổ tay, hông, gối, cổ chân và ngón chân từ trước, sau và hai bên. Soát G1 trên cơ thể đủ độ chi tiết rồi G2 trên lưới thật. Chỉ kiểm tra lại nguồn gốc khi có tệp mới khớp nhân vật, tư thế liên kết và trọng số. Nếu thiếu, ghi rõ dùng rig tùy chỉnh và phần còn chưa xác minh. Dừng mở rộng khi vai còn sụp, khuỷu xoắn, bàn tay hở chuôi hoặc chân trụ sai. Lưu bản chỉnh sửa được và so sánh với R12 cùng góc máy.
2. **Sau khi G1 và G2 đạt · Hoàn thiện chuyển động và trang phục.** Tách 12 clip có tên, phạm vi, quy ước di chuyển và tư thế vào–ra. Giữ thứ tự ba nhát liên chiêu. Kiểm tra khả năng phân biệt hai kỹ năng bằng dáng và nhịp kiếm khi tắt VFX. Chạy liên tục ít nhất ba vòng cho từng đoạn 01–04, kiểm tra điểm nối cả vị trí lẫn vận tốc. Đo chân trụ theo mặt đất sau khi tính vận tốc tiến của nhân vật. Kiểm tra từng lớp áo, tóc, phụ kiện, kiếm đeo và kiếm cầm khi xoay, hạ gối, né và ngã. Chỉ mô phỏng vải sau khi xác nhận hình thể va chạm. Dùng G3 và G4 hiện có, giữ bản dựng riêng và trình một video hoàn chỉnh cho chủ dự án.
3. **Sau duyệt và khi được phép tích hợp · Thử trong Godot.** Nhập lại bộ rig và clip đã xuất, kiểm tra hướng trục, tỉ lệ, vị trí gắn kiếm, nối trạng thái và tốc độ ở cảnh thử được phép. Đối chiếu ở 100%, 180% và 240% trước khi cân nhắc nhân rộng. Áp dụng Visual Sync cho đúng phạm vi tích hợp. Ghi nguồn, phiên bản, clip thực sự được dùng và bằng chứng chạy. Không tự mở Q06, VFX, gameplay, Save v5, phát hành hay merge main.

### Câu lệnh gợi ý cho lần tiếp theo

> Tiếp tục R13 trên PR72, kế thừa R12 tại 9b2262e9 và HEAD mới nhất. Chỉ xử lý một nhân vật JX3-04 ngoại tuyến. Kiểm tra và sửa G1–G2, ưu tiên vai, bàn tay cầm kiếm, chân trụ và điểm nối khi chạy. Dùng Thủ kiếm, Chạy, Chém chéo và Gục ngã làm đối chứng. Giữ R4 và mọi LOCK. Bàn giao nguồn chỉnh sửa được lên kho riêng, cập nhật PR72 và chỉ trình một video so sánh R12–R13 cho tôi duyệt. Chưa tích hợp Godot, chưa nhân rộng, không merge main.

## Private video

JX3-R12.mp4 in owner Library, ID libfile_7b130d0c737881918d9c16256f9aaade. SHA256 f0e292b3402655bd6654c30f3627aab97c020c42b8a39847aa102551b7534239. Silent H.264 1280×720 at 60 fps. 108 frames of opening detail then 1,464 full-character frames. Verified decode, 1,572 presentation timestamps, 26.2 seconds. Frame numbers below are zero-based and inclusive.

| Frames | Shot | Motion |
|---|---|---|
| 0–107 | Kiếm Tu | Close orbit on ready pose |
| 108–263 | 01 Tĩnh tâm | Lowered blade and relaxed hand |
| 264–443 | 02 Thủ kiếm | TC ready |
| 444–587 | 03 Đi bộ | Two in-place walk cycles |
| 588–719 | 04 Chạy | Three in-place run cycles |
| 720–795 | 05 Chém chéo | Combo phase I |
| 796–875 | 06 Hoành kiếm | Combo phase II |
| 876–959 | 07 Phản kiếm | Combo phase III |
| 960–1103 | 08 Hồi phong | Re-timed combo, leap and turn |
| 1104–1247 | 09 Trảm địa | Later combo section with low cut and recovery |
| 1248–1337 | 10 Né ngang | Lateral displacement and foot offsets |
| 1338–1419 | 11 Trúng đòn | Recoil and recovery |
| 1420–1571 | 12 Gục ngã | Staged fall with grip and landing correction |

## Transfer and limitations

Blender extracts the six source meshes, UVs, textures, a hand pose and a local sword transform from a copy of the R8 archive. The R4 master is unchanged. Use R11B landmarks and the TC skeleton for segment directions, the TC weapon tip for orientation and the R8 grasp for the fingers. Rebuild the posed copy for each sample. Add two short sleeve bridges, a pleated lining, thigh clearance, leg-driven panels, hair and ornament lag. Suppress crossing seam faces and concealed proximal leg faces on the copy only. Render actual posed triangles with depth buffering and 2× linear supersampling. Codex performed implementation and review without independent signoff.

Four TC FBX inputs drive twelve performances. Strikes share a combo, skills reuse sections and reactions are procedural. There is no recovered native JX3 bind or cloth simulation. This is an offline vertex performance, with no independent finger controls, action library export or engine validation. Check shoulder shape, high steps, foot slide, skirt and back attachment overlap and landing weight before reuse. No claim of contact-free clothing, native anatomy, seamless looping or third-party redistribution clearance.

An earlier landing deformed the grip. The final landing moves the blade and hand together with a separate fabric mask. Across all full-body frames the maximum change in distances from 139 hand vertices to three blade vertices was below 0.0002 mm. This measures rigidity only. Projected vertex margins were at least 47 px. Checked the opening, stationary grip from six angles, representative frames of all 12 shots and fall progression. Independent owner approval and runtime work remain pending.

## Reproduce privately

Use a clean private copy of this directory outside the checkout. Use Blender 4.3.2, Python with NumPy and SciPy, GNU C++ with OpenMP, unzip, FFmpeg 7.1.6 with drawtext and libx264, ffprobe, Inter Bold and Lora Regular. Set FONT_DIR for a different font root using the subpaths in finish.py. Rendered bytes can vary across toolchains.

- From [R8](../r8/README.md) extract JX3-R8.blend and regions.json to the parent directory.
- From the [R6 archive identified in R7](../r7/README.md) place components.json in ../r6/.
- From [R11B](../r11b/README.md) place marks.json in ../r11/.
- Restore [MCO_TC_Sword_Free_Pack_01.zip](https://drive.google.com/file/d/1aQjzS0gxgMbP0PNl7EhlOVaBrwmhQ_OX/view) from the owner's Drive as tc.zip in this directory. The Wuxia archive was inspected separately and is unused.
- Run bash replay.sh from this directory. Input hashes are checked before extraction. If memory is limited, reduce parallelism in runfilm.sh. Each shot produces a private mesh cache, a CSV and a take. Use python3 film.py with shot index 0–11 to rerender one, then rerun intro.py, finish.py and verify.py. Keep derivatives private. Roll back by dropping the isolated directory and its three index entries, leaving earlier work intact.
