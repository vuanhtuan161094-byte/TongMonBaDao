# CHR01 · U Minh Hồ Cơ V5 · candidate

Bốn atlas native 1254 × 1254, mỗi ô danh nghĩa 209 px. Tất cả tham chiếu ảnh V5 trong hội thoại. Ảnh gốc chưa có bản tệp trong workspace để lưu hash. SW lần đầu nhìn sai hướng nên đã vẽ lại riêng. Không dùng ảnh lật. Hậu kỳ giữ nguyên kích thước từng hình, dò khoảng xanh giữa các ô, tách alpha, căn theo trục thân và khoảng lệch đến chân Idle01. Canvas 280 × 280 theo Character Studio V3. Không tìm thấy công cụ V3.1 riêng.

Trong checkout, chạy từ thư mục này với Python, Pillow, NumPy và Godot 4.7.2 có template Web. Chọn thư mục xuất mới.

    python bake.py /tmp/chr01
    python gifs.py /tmp/chr01
    bash export.sh /tmp/chr01
    python -m http.server 8480 --bind 127.0.0.1 -d /tmp/chr01/Web

Web dùng bản sao cấu hình Godot và nền đá PvE của dự án. Đoạn chạy là chuyển động xem thử, chưa áp dụng vận tốc gameplay hoặc kiểm chứng trượt chân trong combat. Thời gian 100 ms mỗi frame lấy theo AS48 V3 để xem thử. Không có Walk. Không sửa scene thật.

## Tự đánh giá

Bảy trạng thái và bốn góc nhìn đã có hình. Run ở SE và hai hướng lưng chưa thể hiện rõ chân đối diện qua tà áo. Hướng NE Hit khó phân biệt với hồi thế, bàn tay khi Cast NW khuất sau tóc. Hình dáng đầu trượng và các chi tiết nhỏ còn biến đổi. Victory cuối SE gần với Cast. Rà biên tự động còn báo một số ô sát khoảng cắt. Cần đối chiếu từng cờ trong audit.json. REPAIRABLE là phân loại sơ bộ vì phải khử xanh toàn bộ và kiểm tra chuyển động. Chưa chứng nhận giải phẫu, khớp chân hoặc duyệt mỹ thuật. Chưa thêm micro motion khi macro chưa đạt.
