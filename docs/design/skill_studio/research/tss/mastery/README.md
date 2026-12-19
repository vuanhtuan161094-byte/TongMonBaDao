# TSS11 · Nội tại 12 phái

Kế thừa 907ef57f. [TSS10](../rebuild/README.md) · [Mẫu 12 mục](../../SWORD_SKILL_REVIEW_STANDARD_FORM.md) · [390 cơ chế](../rebuild/r19.csv) · [CF02](../../../TMB_COMBAT_FOUNDATION_DESIGN_CF02.md) · [Hợp đồng học](../../SWORD_LEARNING_MASTERY_SPECIALIZATION_CONTRACT.md). Harness 52 kiểm tra, 15 tình huống. Mỗi dòng dưới đây gồm 13 thẻ. Những điều khoản chung này là một phần của từng thẻ.

## Điều khoản chung

- **02** Mốc R ghi theo thứ tự Nhân/Tiên/Thần có thể học. Mở tại tầng đầu sau khi đủ điều kiện, dạng kế cần dạng trước đạt 100 trừ lần đầu của họ. Chưa gán nguồn, thầy, độ hiếm, thời gian hoặc phí mới. Đủ R không tự cấp. Không yêu cầu thêm ô nội tại.
- **03–04** Không niệm riêng, không chi tài nguyên hoặc hồi nội bộ ngoài điều ghi rõ. Theo tiếp xúc và tầm nguồn, không tự mở tầm. Khi không ghi riêng, thưởng cho lượt kế hết khi tiêu hoặc hết giao tranh, làm mới thay chồng. Mỗi chủ, thế hệ và mục tiêu giữ trạng thái riêng. Đòn hụt không sinh thưởng trúng. Mất nguồn hoặc đổi thế hệ hủy phần chưa cam kết. Chuỗi ở §04 là tình huống phòng thử, thời gian thử không đặt thêm hạn cho thẻ đã chọn. Thông số Kiếm ưu tiên thẻ được duyệt. Tên kế thừa để tra cứu.
- **05–06** v là trị số đo ở cấp 100 của bậc tương ứng. Với P ngoài Kiếm, v tăng theo các mốc ghi trong thẻ, nối tuyến tính giữa mốc, các ngưỡng và trần giữ nguyên. Mốc 100 là trị số đầy đủ, không cộng cả hai bậc. Phép thử giả định đủ điều kiện học. XP Kiếm theo CG-D01–03, đề xuất áp dụng ngoài Kiếm khi phù hợp. X(L)=round(100000×((L−1)/99)^1,65), trần min(100,max(0,10×(R−10a))) với a=0/1/2. Hiệu chuẩn 30/45/60 giờ thời gian chiến đấu hữu ích. Chỉ nhận thời gian có xác nhận thực hành đúng họ theo hợp đồng, không nhân XP theo số đích hay đòn con.
- **07** Mặc định dùng tự động. Chuyên tinh nếu có chọn trước phiên thay mặc định, không đổi trong trận. Mốc L50 tự động và L75 tùy chọn theo [TSS10](../rebuild/tien-cap.md) trừ quyết định riêng.
- **08–09** Trực tiếp xét chí mạng, kháng, DEF sau xuyên, chắn và chia theo CF02. Hút máu theo HP thực mất. Đòn phụ không tự sinh crit, hút máu, trang bị, Pháp bảo, Phù, Chân văn hay vòng phản. Giữ +25. Boss giữ miễn khống chế, không chuyển thành sát thương. Solo bỏ điều kiện thiếu bạn, bầy chọn đích hợp lệ gần nhất nếu ngang ưu tiên, đội không nhân quyền qua phân thân. Không chạy để né, không có đích thì trở lại vòng đánh.
- **10–12** Chỉ báo khi có kết quả thật, âm báo một lần lúc tiêu quyền. VFX và runtime chưa triển khai. Bằng chứng là mô phỏng sự kiện có kiểm soát, x do phòng thử cấp, v theo bậc. Không chứng minh kích hoạt tự nhiên, đầy đủ hình học, tần suất trong trận, Save, hiệu năng hay cân bằng. Giữ mọi LOCK, chưa merge.

## Kết quả

[Thử 156 nội tại](lab.md) · [299 trường hợp theo bậc](out.csv). Kiểm riêng sự kiện ở cấp 100. Đã sửa phân bậc R30. Chưa duyệt cân bằng thực chiến.

## Bàn giao

- [Kiếm Tu](kiem.md)
- [Đao Tu](dao.md)
- [Song Đao](song-dao.md)
- [Thương Tu](thuong.md)
- [Cung Tu](cung.md)
- [Quyền Tu](quyen.md)
- [Chưởng Tu](chuong.md)
- [Độc Tu](doc.md)
- [Phù Tu](phu.md)
- [Chú Tu](chu.md)
- [Trận Tu](tran.md)
- [Triệu Hoán](trieu-hoan.md)
