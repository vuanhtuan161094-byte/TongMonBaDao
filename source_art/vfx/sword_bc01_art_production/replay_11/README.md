# Kiếm Tu • Bản kiểm tra VFX độc lập

Mở project.godot trong Godot rồi chạy F6 với replay.tscn hoặc F5. Bản này dùng trực tiếp các tệp PNG trong tex. Không cần biên dịch C++ để xem bằng trình biên tập. Camera 1280 × 720. Chưa xuất Web.

| Phím | Thao tác |
|---|---|
| ← → | Đổi kỹ năng |
| 1 / 2 / 3 | Nhân / Tiên / Thần |
| Space / . | Tạm dừng / tiến một khung ở 60 Hz |
| R / S | Phát lại / tốc độ 1× và 0,25× |
| C / D | Zoom 100, 180, 240% / xoay hướng 45° |
| Tab / B | Trúng, trượt, nhiều mục tiêu / đổi nền |
| N / F | Một, 6, 12, 30 người / bật tắt lớp VFX |

## Phạm vi

Năm mẫu chính gồm F01, F03, F05, F08, F10. Sáu mẫu bổ sung gồm F06, F07, P02, P04, P07, P09. Mỗi mẫu có ba cảnh giới. Bộ E01 giữ nguyên ở nguồn cũ, chưa đưa vào đây. Không dùng các nội tại để suy ra E01 đã được duyệt. Các mục F11 trở đi chưa có đủ quyết định thiết kế để kích hoạt. Không thay đổi gameplay, Save hay danh mục V63.

Mã trong replay.gd phát sự kiện kiểm thử theo lịch. sword.gd nhận vị trí đã chiếu, thời gian tương đối, hướng, dữ liệu biểu diễn và danh sách sự kiện. Gọi present(packet,true) trước nhân vật rồi present(packet,false) sau nhân vật trong luồng lệnh vẽ. Chỉ contact tạo phản hồi trúng. Hiệu ứng kết thúc vùng, kiếm và pháp trận có thể vẫn tồn tại khi trượt. Các vị trí đặt tay là ước lượng từ khung AS48. Chưa đo socket trong game. Hướng quái dùng sprite hai chiều, hướng nhân vật dùng bốn bộ khung. Kịch bản minh họa một số nhánh hợp lệ, chưa bao phủ mọi kết quả RNG, gián đoạn hay mục tiêu di động. Các vòng chờ và đường bay trong bản xem thử không có quyền quyết định sát thương.

Đầu vào F10 thử đường thẳng đến điểm tập kết và một tâm cố định. Chỉ mô tả nhánh cự kiếm ở Thần. F03 thử đường lướt cơ bản. F05 thử phản kích khi có sự kiện. F08 có chờ và đổi hướng. P02 thử ba dấu. P04 minh họa đòn con khi có sự kiện. P07 không tự lan lửa. Phím Tab dùng đủ ba trường hợp trong nhóm năm mẫu chính. Video quần chiến bố trí các cặp theo ô, có thu nhỏ riêng để lọt khung, dùng logic LOD theo số người. Không chạy AI hoặc bản đồ PvE.

## Bằng chứng và giới hạn

Godot 4.8 stable 6b1d9928d đã chạy headless với sprite, mảng tam giác, sự kiện, LOD và vòng đời. Máy không mở được X11. GPU và Web chưa kiểm chứng. Video dùng compositor.cpp đọc đúng luồng tứ giác, UV, tint, alpha và thứ tự từ Godot, lấy mẫu song tuyến tính cùng mipmap trên CPU. Đây là bản dựng phần mềm. Trình kết xuất Compatibility thật có thể khác ở vùng lóe sáng, cạnh tam giác, mipmap và màu. Không dùng thời lượng file để suy FPS. Bản ghi không âm thanh.

| F10 Thần đồng thời | p95 tắt VFX | p95 bật VFX trước chỉnh | p95 sau chỉnh |
|---|---:|---:|---:|
| 1 | 0,116 ms | 3,380 ms | 1,122 ms |
| 6 | 0,490 ms | 15,541 ms | 7,106 ms |
| 12 | 1,103 ms | 11,073 ms | 5,528 ms |
| 30 | 1,499 ms | 25,738 ms | 11,541 ms |

Mỗi cấu hình chạy 50 khung khởi động rồi 600 mẫu thời gian tạo và gửi lệnh đến RenderingServer headless, đồng hồ mô phỏng 60 Hz, zoom 100%, giả định đầu vào LOD 12 ms. Không gồm raster CPU ngoại tuyến, GPU, Web hay logic chiến đấu. Peak quads là số hình gửi vào bộ vẽ, không phải draw call GPU. Mốc 30 người giảm từ 3.638 còn 1.340 tứ giác nhờ bỏ bớt phát sáng, đường nối và lớp phụ. Pool giữ số phần tử cao nhất tới khi thoát cảnh. Bài kiểm tra check có 2.169 mẫu trượt luân phiên hướng và 0 contact giả, cực đại 9/18/36 kiếm F10, sau 5 giây F10 còn 0 kiếm và 0 hiệu ứng trúng. Kết quả chi tiết trong capture.

G01–G06 và G12 còn chờ đánh giá mỹ thuật. Ở đỉnh, một số kiếm chồng sáng, quái kém chi tiết hơn nhân vật tại 240%, chuyển động cận chiến và đòn phụ cần so với socket thật. G07–G11 mới có bằng chứng mô phỏng. Cần thử Godot 4.7.2 Compatibility, Web và journal chiến đấu chính thức trước mọi quyết định tích hợp. Không chấm 9/10 hoặc tự khóa chất lượng.

## Tái lập

Trong thư mục chứa project.godot, chạy bash full.sh trên máy có Godot 4.8, g++ 17 và FFmpeg. Video, ảnh kiểm tra ghi vào ../out. Chạy python3 combine.py từ cùng thư mục để ghép video. Dữ liệu atlas đóng gói sẵn. Chỉ dùng pack.py khi có nguồn gốc tương ứng trong ../ref, ../act, ../mob, Python với Pillow, NumPy, SciPy và phông Noto. Nguồn lần lượt là KiemTu-Source, F10-LinhKiem, ảnh nền R06, atlas cử động AS48 V3 và tmb-seven-monsters-source của dự án. Chưa xác minh quyền phân phối thương mại. Giữ các tệp hình ảnh trong gói nội bộ. Không đóng gói các tệp gốc vào bản công khai.

Xóa thư mục thử nghiệm để hoàn tác. Không có thay đổi cảnh mặc định hay tài khoản người chơi.
