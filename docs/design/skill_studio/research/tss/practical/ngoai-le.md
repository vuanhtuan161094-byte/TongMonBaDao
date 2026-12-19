# Sáu nội tại không phát sinh trong cấu hình thử

[Kết quả chính](ket-qua.md) · [53 ca kiểm tra tính riêng](ca-rieng.csv) · [Cách chạy](tai-lap.md)

Tổng 12 E, 180 F được gọi và 150 P có lần xử lý ở tuned. Không lấy 6 mã dưới cộng thành 156 đã kích tự nhiên. Các hàm kiểm tra riêng được viết trực tiếp từ điều kiện thẻ, không đưa đích giả vào mẫu trận.

|Nội tại|Vì sao cần tách|Quyết định và điều kiện kiểm tra|
|---|---|---|
|Kiếm P12 Ngự Kiếm Thức|Mẫu dùng E mặc định. Theo dõi E đủ bậc chỉ là quan sát. P14 dùng sự kiện thay thế, chưa chứng minh cặp P12/P14.|Chỉ chọn trước phiên. Tiên ở 4 ô được 160, Thần ở 6 ô được 210, ngoài tầm hay đổi giữa trận bị từ chối. Chờ duyệt thế.|
|Kiếm P26 Trảm Phúc Kiếm Ấn|Mẫu đánh dấu lợi ích từ tăng công Boss, không có lượt E đủ điều kiện tước ở bậc kiểm tra.|Chỉ E chính trúng mới tước một lợi ích tạm sau sát thương. Có hai lợi ích cũng chỉ xóa một. Nếu toàn hiệu ứng cố định, giữ hồi.|
|Độc P24 Ngưng Tán|Không đủ đồng thời độc, máu nguy kịch và F13. Bài đội không có Độc ở cả hai phía. Boss gây độc trong hồ sơ Nhân/Tiên không đồng bậc P24.|Cần đồng minh dưới 30% do độc trong 4 ô, nhả trong 2s. Bỏ trễ 0,4s đúng điều kiện. 30% tròn không kích. Loại quy đổi thành giảm chờ 0,12s trong cột thử.|
|Độc P30 Dư Dược|Mẫu chỉ nhận biết còn độc, chưa đo dự trữ độc thật trên người vừa được F29 tẩy.|Giữ điều kiện dư lớn hơn X. Với X bằng 130, dư 130 không nhận, 131 nhận chắn 130 trong 2s, hồi nội 10s. Không gửi sang người khác.|
|Phù P12 Dư Điện|F11 cần hai cực, F20 có thể dùng mất cực trước đó. F03 không phải bằng chứng đứt tuyến. Mẫu có rất ít lượt F11.|Bỏ liên hệ giả với F03. Chỉ lưu một khoản khi đã nối hợp lệ rồi đứt trước phóng. Tái nối trong 5s được 117 ở Thần, hai lần đứt không cộng dồn.|
|Phù P24 Bắc Cầu|Đội hình ô cố định không đo được hai đầu cùng đi xa. Bật F08 trước F11 không chứng minh dịch chuyển.|Giữ hai lần đọc khoảng cách lúc bắt đầu và lúc khóa. Chỉ khi hai cực cùng rời xa mới cho nối 5 → 6 ô. Không nâng tầm chọn ban đầu, không tự tìm đường.|

**Cách đọc ca riêng.** 29 ca đầu kiểm sáu tình huống trên. Các ca còn lại kiểm phân bố né P09, tiêu dấu cơ bản P02, trần tốc P04, tổng đốt P07 và chín lần chia trước hoãn nợ. Chỉ xác minh công thức rời. P02 chưa xác nhận biến thể tràn, P04 chưa đo toàn bộ lượt kiếm phụ. Còn [574 ca kiểm bộ lọc](bien.csv) tách biệt, trong đó 152 ca nhận và 422 ca từ chối. Đầu vào từng nhóm theo thứ tự tham số ở cuối [tài liệu tái lập](tai-lap.md).

**Đối soát thứ tự.** Nhận 100 sau chắn, người đỡ chỉ dư 20 trên sàn. Chú chuyển 20. Quyền có đủ quỹ thì hoãn 35% của 80 bằng 28. Trả ngay 52. Tổng 20 + 28 + 52 = 100. Bảng lần đầu ở 8fecdd81 dùng thứ tự cũ. Đã chạy lại mẫu chính và các cặp tắt từng phái theo thứ tự đúng, dùng kết quả trong thư mục hiện tại.
