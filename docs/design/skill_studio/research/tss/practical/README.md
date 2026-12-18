# TSS08 · Total Practical Combat

[Kho thẻ 12 mục](../README.md) · [Mốc mô phỏng trước](../myth/README.md) · [Quy tắc thử 156 nội tại](noi-tai.csv)

**Phạm vi C · đề xuất, chưa duyệt.** Kế thừa a3aed031. Mỗi phái có 1 E, 15 F, 13 P. Đã rà 192 đòn thường và chủ động, giữ 8 quyết định Kiếm, giữ cách dùng chính của 98 thẻ, đề xuất rút gọn 86 thẻ. Đối chiếu 156 nội tại với sự kiện của chính phái. Không lấy tín hiệu phối hợp thay cho điều kiện gốc. Cột thử là giả thuyết để đánh giá chi phí, chưa thay nội dung thẻ. Quyết định đã chọn được ưu tiên tuyệt đối.

[Kiếm](kiem.md) · [Đao](dao.md) · [Song Đao](song-dao.md) · [Thương](thuong.md) · [Cung](cung.md) · [Quyền](quyen.md) · [Chưởng](chuong.md) · [Độc](doc.md) · [Phù](phu.md) · [Chú](chu.md) · [Trận](tran.md) · [Triệu Hoán](trieu-hoan.md)

## Luật tự chiến

- Chỉ quyết định khi đến lượt hoặc khi nhận sự kiện liên quan. Kiểm tra sống, tầm, hồi chiêu, tài nguyên và mục tiêu trước. Cứu người nguy cấp hoặc phá niệm còn kịp, sau đó giữ mục tiêu. Cùng ưu tiên thì chọn mục tiêu gần, cuối cùng theo ID. Không cần người chơi điều khiển.
- Đứng nguyên khi né thành công và chỉ hiện Né. Không cấp né cho cả đội. Trượt khỏi vùng, chắn, kháng và né là các kết quả khác nhau. Lướt là hành động riêng. Không tìm đường né chiêu, không đọc kết quả ngẫu nhiên tương lai.
- Mỗi hiệu ứng chờ gắn với chủ, đích, đời đối tượng và hạn. Hết trận xóa. Không nối phản từ phản, không thêm EXP hoặc tài nguyên. Mỗi lần phóng Hạp có đúng một cơ hội 50% gọi kiếm kế, không cắt chuỗi theo số kiếm. Trụ, đại chỉ và xe dùng lại ngân sách TSS07.
- Giữ các mốc thành thạo và chuyên tinh. Quy tắc đơn giản được xét thay cách dùng tương ứng nếu duyệt, không cộng hai phiên bản. Không thêm ô hay nhánh. P12 Kiếm chỉ định hướng. F11 còn mở. Các mã Chưởng và liên kết cha còn chờ giữ nguyên.

## Bàn giao mốc A

Đã có bảng rà và dữ liệu đầu vào. B còn phải ghi kết quả thử nội tại, so sánh đổi bên và Boss, tách lượt không kích khỏi trường hợp mô hình chưa đo được. Không code gameplay, không merge main, không tự LOCK.
