# VS01–VS07 · Kiểm tra công cụ Studio V2

Godot 4.7.2 official ed1daf0bf, WebGL 2 Compatibility, Chromium 156.0.8078.79. Bản Web, ảnh và [video từ canvas](review.mp4) dùng nguồn `29804336ffa0c03bd45b2d5b96b5ebb1b267d3fd`. [Kết quả trình duyệt](check.json) · [nhật ký](browser.log) · [số đo](measure.json). VFX và PvE HOLD. Tất cả mẫu là fixture kỹ thuật cũ. Không quyết định duyệt mỹ thuật.

| Công cụ | Trạng thái | Kiểm tra và giới hạn |
|---|---|---|
| VS01 | IMPLEMENTED | [Timeline](layers.png) · tracks.mjs, workspace.mjs. Atlas tùy lưới, SHA từng nguồn, nhiều lớp chồng nhau, mốc riêng, lặp, giữ, pivot, độ sâu, blend. Kiểm tra pilot và candidate xuất/nhập lại, 24 cel RGBA giống từng byte sau compiler, receipt_manifest giữ nguyên. Candidate trỏ đến nguồn theo SHA, cần nạp lại các atlas ngoài. |
| VS02 | IMPLEMENTED | [Mesh và UV](mesh.png) · studio_stage.py, studio_adapter.gd. Kiểm tra mask Shape gốc, tắt core, chỉnh flow, taper từ bề rộng OBJ Imperial, ribbon và nền sáng. Native dùng bộ mask Sharp gốc. Atlas tùy chọn xem ở timeline. |
| VS03 | IMPLEMENTED | [Godot](web.png) · tracks.mjs, studio_adapter.gd. Ease theo key chuẩn hóa, đổi góc và alpha rồi khôi phục. Tua, pause, bước 1/60 s, replay 1× và 0,25×. Bốn lần về 0,73 s giữ 9 node, lịch sử rỗng. |
| VS04 | IMPLEMENTED | [Factory](factory.png) · studio_adapter.gd. Router AssetVfxReadOnlyBridgeV1 đọc event_trace trong sword_batch1_capture_index.json và binding registry gốc. 25:13, khoảng 2/4/7/9 ô, bán kính KVHP cũ 1,4, dải Sharp trong lưới. 0 contact khi trượt hoặc ngoài vùng, 3 ID trên multi. Nhánh moving dùng độ lệch trình diễn Factory. Các vị trí là bố cục kiểm tra. Không tính va chạm. Travel lấy mốc release để phát nguồn. Status của kỹ năng khác chỉ hiển thị trong nhật ký. |
| VS05 | IMPLEMENTED | [Đối chiếu](qa.png) · workspace.mjs. Bốn liên kết và timecode Style Bible, tua bản ghi cũ tới 2,04 s và đối chiếu nguồn ở cùng canvas 1280×720. Vị trí minh họa khác cảnh cũ. Phiếu G3/G3.5 theo skill và mã nguồn, owner riêng. Không tải lại video bên ngoài. |
| VS06 | IMPLEMENTED | editor.html, sword_production/export_sharp.py, verify_web.py. Cảnh Godot thử AS48 và quái cũ, kiểm tra contact track của KVHP, preview Sharp tách biệt. Video Web thực bằng MediaRecorder chuyển H.264, giữ nhịp biến thiên. Không xuất dự án game thứ hai hay kích hoạt registry. |
| VS07 | PARTIAL | Pool, LOD và đo Web đã triển khai. Có kết quả phần mềm. Chưa có GPU phần cứng, thời gian riêng CPU/GPU hoặc chứng cứ PvE thực. |

## Hiệu năng

Đo tại `32cb6f6742b905af2ff4053d390addb6e5891f1d`, trước chỉnh tua video tham chiếu và phiếu QA. Cùng mã Godot và cùng cấu hình Chromium SwiftShader, Linux Xeon Platinum 8573C, 4 vCPU. Camera 1×, 1280×720. Bỏ 1,2 giây đầu, 120 khoảng giữa các cập nhật Godot quan sát qua requestAnimationFrame mỗi ca. Hai số mỗi ô lần lượt là LOD tắt / bật. LOD chỉ giảm tia phụ và quầng sáng. Không quay khi đo.

| FX | FPS | P50 ms | P95 ms | P99 ms | Draw tối đa |
|---:|---:|---:|---:|---:|---:|
| 0 | 22,23 / 22,47 | 43,1 / 40,8 | 54,5 / 53,8 | 57,7 / 60,8 | 47 / 47 |
| 1 | 22,21 / 21,39 | 42 / 43,2 | 54,3 / 61,1 | 57,5 / 83,5 | 55 / 52 |
| 6 | 19,97 / 20,31 | 49,4 / 49,3 | 66,8 / 62,5 | 76,4 / 71,1 | 95 / 77 |
| 30 | 15,78 / 14,74 | 50,9 / 56,6 | 109,6 / 111,3 | 118,6 / 124,5 | 287 / 197 |

Tải 30 là tổng hợp. LOD giảm lượt vẽ, chưa cải thiện FPS ổn định. Lần đo 1 sau tải 30 giữ pool 96 node, 1.659 object. Bộ nhớ tĩnh Godot không khả dụng. Heap JS trong JSON không bao gồm toàn bộ WASM và VRAM.

## Chạy lại từ thư mục gốc

Cần Godot 4.7.2 với Web template, Python có Pillow và Playwright, Chromium, FFmpeg và Node. Mở editor.html qua HTTP trong thư mục xuất. Thư mục nguồn vẫn giữ luồng pilot cũ. Dùng terminal khác cho hai lệnh kiểm tra cuối.

```sh
S=tools/vfx/studio_v2
node "$S/tracks.test.mjs"
python "$S/studio.py" --out /tmp/vs-legacy
python "$S/sword_production/export_sharp.py" --studio /tmp/vs-web
python -m http.server 8954 --bind 127.0.0.1 --directory /tmp/vs-web
python tools/vfx/studio_v2/verify_web.py http://127.0.0.1:8954 /tmp/vs-check --mode check
python tools/vfx/studio_v2/verify_web.py http://127.0.0.1:8954 /tmp/vs-check --mode measure
```
