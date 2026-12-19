# TSS10 · Kiểm toán và tái thiết

Mốc 1739cb6f trên PR72. Phạm vi thiết kế Q05, không kích hoạt gameplay, Save hay chỉnh kinh tế. Phục hồi bằng cách bỏ lớp đề xuất này và hoàn nguyên riêng thay đổi định tuyến.

[Thành thạo và chuyên tinh](tien-cap.md) · [Mô phỏng](thu.md) · [390 mã và nơi dùng](r19.csv)

348 dòng, 61 mẫu K khác nhau được dẫn trực tiếp. Dòng trống ở cột links là tài liệu dự trữ. Tên cũ giữ để tra mã. Khi P đã đổi chức năng, ưu tiên nội dung mới để thử, chưa đổi tên chính thức.

## Thứ tự đọc

1. Đọc [quyết định](../../../../decisions/README.md) và [CF02 §12](../../../TMB_COMBAT_FOUNDATION_DESIGN_CF02.md). FD01–08 B được chọn sau reset. C01–06, CF01 và CSD01–03 dùng đối chiếu lịch sử. Không phục hồi giới hạn cũ.
2. Đối chiếu [R19](../../SKILL_KNOWLEDGE_MASTER_INDEX_R19.md) và [ma trận 12 phái §4](../../TOTAL_SKILL_KNOWLEDGE_AUDIT_R19.md). 390 mã liên tục K01–390, đường dẫn tới 19 tệp nguồn đều tồn tại. Cơ chế là tham khảo, không cấp quyền tự động. Kiểm kê đệ quy Skill Studio gồm 435 mục, 284 Markdown. Kiểm theo đường dẫn và nội dung trọng điểm, không tuyên bố đã đọc từng dòng lịch sử.
3. Giữ [hợp đồng thành thạo](../../SWORD_LEARNING_MASTERY_SPECIALIZATION_CONTRACT.md), [Kiếm](../../sword/README.md), E+11 đã chọn, F11 mở, P12 chỉ hướng. Giữ nguồn học, hoãn phí, không tạo ô bắt buộc. Không đổi mã hay mở các HOLD cũ.
4. So [348 thẻ](../review/348.csv), [biến cố](../myth/README.md), [tự chiến](../practical/README.md) và [TSS09](../refine/README.md). TSS09 thiếu ánh xạ K, dùng phòng thủ cố định, bỏ sót chí mạng và tương tác hệ, Boss bão hòa. Tách kiểm tra thiết kế và mô phỏng.

## Harness

Bổ sung nhận diện yêu cầu nội tại và đối kháng. Đưa tài liệu vào cả kết quả định tuyến và khôi phục skills/combat. Kiểm tra 52 điều kiện, 15 tình huống so với 44/13 trước sửa. Không thay ưu tiên VFX. Các bài này kiểm đường dẫn, không xác nhận sức mạnh.


## Cách áp dụng

Đọc cùng thẻ 12 mục. Giữ ID, điều kiện học, phần không xung đột và các quyết định chủ dự án. E/F cập nhật cách dùng hoặc nhánh thay thế. P ngoài Kiếm thay hiệu ứng chính và bỏ điều kiện cũ không còn phù hợp. Không cộng hai phiên bản. Ba số theo Nhân/Tiên/Thần, dùng bậc đã mở. % công dựa trên công chủ, điểm là điểm phần trăm. Lượt phụ không tự kích lại. Ca né tại chỗ chỉ hiện Né. K là nguồn gợi ý, không sao chép hệ số.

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
