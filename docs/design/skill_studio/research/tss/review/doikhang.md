# Đối kháng 12 phái · TSS06

[Chọn phái](../README.md) · [Phương pháp và mã tái lập](tai-lap.md) · [Kết quả chi tiết](cap-dau.csv)

**Phép đo 1 đấu 1 có giới hạn.** Chấm 1 khi thắng, 0 khi thua và 0,5 khi hòa. Hiển thị theo phần trăm, mỗi đối thủ có trọng số như nhau. Cột trước dùng bộ chiêu TSS06 với hệ số thử ban đầu, cột sau dùng cùng cơ chế với hệ số hiệu chỉnh. Hai cột không phải so sánh bản game cũ và mới.

|Phái|Trước|Sau|Nhân|Tiên|Thần|Gần|Xa|Cơ động|
|---|---:|---:|---:|---:|---:|---:|---:|---:|
|Kiếm Tu|77,3|54,8|50,8|52,6|61,1|63,2|47,2|54,1|
|Đao Tu|29,0|49,9|49,3|49,5|50,9|59,1|41,4|49,2|
|Song Đao|61,8|47,7|47,9|48,1|47,2|57,8|36,4|49,0|
|Thương Tu|69,9|50,8|51,7|48,8|51,8|46,8|56,9|48,7|
|Cung Tu|35,2|49,7|50,8|50,4|47,9|43,8|59,2|46,1|
|Quyền Tu|84,4|51,3|50,8|56,5|46,8|59,5|41,0|53,6|
|Chưởng Tu|25,5|48,3|47,6|47,5|49,8|57,4|39,1|48,3|
|Độc Tu|58,9|49,8|49,7|51,0|48,8|43,5|54,8|51,2|
|Phù Tu|28,2|49,5|49,5|47,9|51,3|39,8|58,4|50,4|
|Chú Tu|28,9|48,1|49,2|48,5|46,7|40,3|51,1|53,0|
|Trận Tu|29,3|50,9|54,9|49,2|48,5|44,8|57,5|50,3|
|Triệu Hoán|71,4|49,1|47,8|50,1|49,4|43,9|57,2|46,1|

Ở cấu hình chuẩn, biên điểm bình quân giảm từ 25,5–84,4% về 47,7–54,8%. Thời gian trung bình từ 16,31 xuống 14,54 giây, nên cần xem lại nhịp trận nếu muốn người chơi thấy đủ kỹ năng cuối. Kiếm Thần vẫn đạt 61,1%. Không dùng số bình quân che các chênh lệch theo cảnh giới hay ngụ ý tất cả cặp đều cân.

## Khi trận quá ngắn

|Phái|Máu 72%|Máu 72% đổi ưu tiên|Máu 135%|Đối thủ khó nhất ở máu chuẩn|Điểm trước đối thủ đó|
|---|---:|---:|---:|---|---:|
|Kiếm Tu|68,0|65,6|53,9|Thương Tu|46,7|
|Đao Tu|56,2|52,5|51,1|Độc Tu|44,6|
|Song Đao|37,0|46,1|49,7|Kiếm Tu|41,1|
|Thương Tu|51,7|46,8|46,6|Cung Tu|38,5|
|Cung Tu|56,0|51,0|45,5|Quyền Tu|34,9|
|Quyền Tu|47,6|46,2|51,5|Trận Tu|40,5|
|Chưởng Tu|51,4|48,1|46,0|Quyền Tu|42,1|
|Độc Tu|47,7|44,4|48,8|Cung Tu|38,2|
|Phù Tu|37,7|54,3|52,1|Cung Tu|40,5|
|Chú Tu|51,0|47,3|52,9|Cung Tu|40,5|
|Trận Tu|42,8|49,1|58,0|Cung Tu|44,1|
|Triệu Hoán|52,8|48,7|44,0|Cung Tu|38,2|

**Điều chỉnh AI được đề xuất khi giao tranh sắp kết thúc sớm.** Chỉ dùng dự báo từ máu, cự ly và đòn đã thấy. Mức 72% là tham số thử, chưa có ngưỡng AI thật.

- Song Đao ưu tiên đỡ F05, tạo vết F13 rồi nối F01 trước F10. Tăng từ 37,0 lên 46,1%. Không đánh cả chuỗi dài khi sắp bị ép lùi.
- Phù Tu kích F07 ngay khi có lá, thay vì ưu tiên F10. Áp dụng ở Tiên và Thần, riêng Nhân thử khi mở gần. Tăng từ 37,7 lên 54,3%. Điều này cũng cho thấy chiến thuật cũ đã đánh giá thấp đơn phù.
- Trận Tu chuẩn bị mắt và dùng cạnh trước khi đặt quan. Tăng từ 42,8 lên 49,1%. Nếu không thể khép đủ bốn trụ, dành thời gian cho nguồn lực có ngay.
- Không tăng lực đầu trận cho Triệu Hoán. Tránh tự cân bằng bằng thưởng bí mật cho phái có tỷ lệ thấp. Kiếm Tu vẫn đạt 65,6% ở thử ngắn sau đổi ưu tiên. Cần đo tỷ lệ thoát điểm hội tụ và khả năng phá hạp trên bản đồ trước khi chạm thẻ đã duyệt.

## Ma trận ở máu chuẩn sau chỉnh

Đọc điểm phái ở hàng trước phái ở cột. Thứ tự số theo bảng dưới, gộp ba bậc và ba điều kiện.

|Phái|1|2|3|4|5|6|7|8|9|10|11|12|
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|1 Kiếm Tu|—|55,1|58,9|46,7|63,5|53,3|48,2|60,7|58,5|54,9|53,7|49,7|
|2 Đao Tu|44,9|—|58,1|44,9|62,3|45,1|46,4|44,6|52,1|52,8|45,9|51,8|
|3 Song Đao|41,1|41,9|—|52,0|60,6|48,9|55,6|41,2|44,4|43,9|46,7|48,6|
|4 Thương Tu|53,3|55,1|48,0|—|38,5|45,8|55,7|55,4|47,7|59,2|49,0|50,6|
|5 Cung Tu|36,5|37,7|39,4|61,5|—|34,9|38,2|61,8|59,5|59,5|55,9|61,8|
|6 Quyền Tu|46,7|54,9|51,1|54,2|65,1|—|57,9|48,4|42,8|47,5|40,5|55,7|
|7 Chưởng Tu|51,8|53,6|44,4|44,3|61,8|42,1|—|48,1|42,7|46,8|43,8|51,6|
|8 Độc Tu|39,3|55,4|58,8|44,6|38,2|51,6|51,9|—|52,4|56,0|52,2|47,7|
|9 Phù Tu|41,5|47,9|55,6|52,3|40,5|57,2|57,3|47,6|—|47,5|47,7|50,1|
|10 Chú Tu|45,1|47,2|56,1|40,8|40,5|52,5|53,2|44,0|52,5|—|51,7|45,7|
|11 Trận Tu|46,3|54,1|53,3|51,0|44,1|59,5|56,2|47,8|52,3|48,3|—|46,8|
|12 Triệu Hoán|50,3|48,2|51,4|49,4|38,2|44,3|48,4|52,3|49,9|54,3|53,2|—|

<a id="he-so"></a>

## Hệ số đề xuất

Chỉ thay X ở cấp 100 của các thẻ dưới. Đầu cấp 1 bậc kế bằng cuối cấp 100 bậc trước. Cấp 1 đầu tiên dùng cùng tỷ số chỉnh với cấp 100 đầu tiên. Các bậc chưa mở để trống. Hệ số đã nằm trong từng thẻ, không nhân thêm lần hai. Dòng F19 Kiếm so **lực thanh đầu** của hạp mới với tham số ban đầu dành riêng cho thử nghiệm. Giá trị cũ của Vạn Kiếm Thiên La không dùng cho hạp.

|Phái|Thẻ|Nhân trước → sau|Tiên trước → sau|Thần trước → sau|
|---|---|---:|---:|---:|
|Kiếm Tu|F19|—|245 → 156,8|340 → 217,6|
|Đao Tu|F01|185,0 → 249,75|240,5 → 336,7|305,25 → 457,875|
|Đao Tu|F10|62,0 → 76,26|80,6 → 101,556|102,3 → 136,059|
|Đao Tu|E|120,0 → 146,4|156,0 → 195,0|198,0 → 275,22|
|Song Đao|F10|48,0 → 42,24|62,4 → 76,128|79,2 → 114,84|
|Song Đao|F01|95,0 → 89,3|123,5 → 143,26|156,75 → 216,315|
|Thương Tu|F10|420,0 → 285,6|546,0 → 546,0|693,0 → 831,6|
|Thương Tu|F07|220,0 → 189,2|286,0 → 317,46|363,0 → 482,79|
|Cung Tu|F07|220,0 → 275,0|286,0 → 400,4|363,0 → 486,42|
|Cung Tu|E|110,0 → 125,4|143,0 → 183,04|181,5 → 228,69|
|Cung Tu|F10|405,0 → 465,75|526,5 → 673,92|668,25 → 788,535|
|Quyền Tu|F20|—|470,0 → 211,5|611,0 → 378,82|
|Quyền Tu|F10|390,0 → 374,4|507,0 → 415,74|643,5 → 604,89|
|Quyền Tu|F15|—|260,0 → 208,0|338,0 → 270,4|
|Chưởng Tu|F01|135,0 → 159,3|175,5 → 228,15|222,75 → 322,9875|
|Chưởng Tu|F08|175,0 → 234,5|227,5 → 359,45|288,75 → 447,5625|
|Chưởng Tu|E|120,0 → 139,2|156,0 → 202,8|198,0 → 257,4|
|Chưởng Tu|F29|—|—|410,0 → 533,0|
|Độc Tu|E|82,0 → 102,5|106,6 → 130,052|135,3 → 202,95|
|Phù Tu|F01|105,0 → 141,75|136,5 → 180,18|173,25 → 220,0275|
|Phù Tu|F07|215,0 → 279,5|279,5 → 354,965|354,75 → 443,4375|
|Phù Tu|E|105,0 → 139,65|136,5 → 178,815|173,25 → 242,55|
|Chú Tu|E|98,0 → 157,78|127,4 → 179,634|161,7 → 258,72|
|Chú Tu|F01|125,0 → 175,0|162,5 → 203,125|206,25 → 251,625|
|Chú Tu|F07|165,0 → 217,8|214,5 → 268,125|272,25 → 337,59|
|Trận Tu|F01|140,0 → 168,0|182,0 → 238,42|231,0 → 348,81|
|Trận Tu|F07|230,0 → 287,5|299,0 → 484,38|379,5 → 592,02|
|Trận Tu|E|95,0 → 112,1|123,5 → 158,08|156,75 → 221,0175|
|Triệu Hoán|F10|95,0 → 93,1|123,5 → 135,85|156,75 → 172,425|
|Triệu Hoán|F08|85,0 → 79,9|110,5 → 114,92|140,25 → 152,8725|

Các thay đổi lớn như E Chú Tu hoặc F07 Trận Tu có nguy cơ làm quá mạnh khi có cả đội. Kiểm lại ở 6 người trước khi duyệt. Không lấy kết quả đấu đơn để tăng lực hồi, áp khiên hoặc sức khống chế đại trà.

## Kiểm tra cơ chế đặc trưng

- **Kiếm Hạp** · 200.000 lần mở không bị cắt cho trung bình 1,998045 kiếm, trung vị 1, p95 là 5, p99 là 7, dài nhất quan sát 18. Có 1.594 chuỗi từ 8 kiếm và 103 chuỗi từ 12 kiếm. Lực Thần 100 trung bình 339,59% công, sát giá trị lý thuyết 340%. Số lượt bốc Kim, Mộc, Thủy, Hỏa, Thổ lần lượt 80.030, 79.976, 79.932, 79.885, 79.786. Thử này không tính mất mục tiêu hoặc phá hạp.
- **Tứ Trụ** · 200.000 lần mỗi mức. Với rủi ro mất một trụ độc lập lần lượt 0%, 10%, 21%, 40%, tỷ lệ đủ bốn trụ là 100%, 65,68%, 39,04%, 12,84%. Khi chỉ ba trụ thì còn tam giác nửa lực. Đây là xác suất còn đủ hình, chưa nhân xác suất địch còn trong hình, miễn và kháng.
- **Nhất Chỉ** · Thần 100 đủ nhiệt có tâm 991,38%, vành 495,69% công. Tại 1,3 ô nhận tâm, trên 1,3 tới 3,5 nhận vành, quá 3,5 không ăn lực trong phép thử điểm. Không cộng hai vùng. Boss lớn phải kiểm lại thân giao nhau thật.
- **Thiên Xa** · 16 tổ hợp lượt đi, về, xe còn sống và quyền quay đầu không vượt một X mỗi thân. Thêm 16.016 phép chia thương trước nợ, không cộng khoản chuyển vào nợ lần hai.

## Giới hạn

Tổng năm cấu hình công bố là 266.112 lượt so sánh, trong đó 152.064 lượt trước và sau ở máu chuẩn. Đây là mô hình lịch hành động lấy mẫu. 75 mã E/F có trong danh sách ưu tiên và P02 Song Đao được xấp xỉ riêng. Không mô phỏng đủ 348 cơ chế, mọi chuyên tinh hay từng nhánh ngẫu nhiên. Từng thẻ ghi rõ mức kiểm tra. Chưa kết luận khả năng thắng trong Godot, hiệu năng Web, tác dụng trang bị, cách đánh Boss, PvE đông hoặc 6 đấu 6. Tín hiệu yếu nhất để suy rộng là các phái hỗ trợ vì không có đồng minh trong mô hình.
