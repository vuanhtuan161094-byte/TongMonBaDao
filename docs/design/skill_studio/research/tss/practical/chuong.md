# Chưởng Tu · Tự chiến

[12 phái](README.md) · [Thẻ 12 mục](../review/chuong.md)

## Đòn thường và chủ động

|Thẻ|Xử lý|Quyết định khi tới lượt|
|---|---|---|
|[E Khai Bi](../review/chuong.md#e)|Rút gọn|Đẩy dọc trục hiện tại|
|[F01 Quy Phong](../review/chuong.md#f01)|Rút gọn|Hút về một tâm cố định|
|[F03 Tùy Phong](../review/chuong.md#f03)|Giữ|Trượt theo lực thật khi máu thấp|
|[F05 Nhu Chưởng](../review/chuong.md#f05)|Rút gọn|Một cung đỡ phía trước|
|[F06 Đảo Lưu](../review/chuong.md#f06)|Rút gọn|Chỉ chỉnh hướng một lần khi đích đổi trước khóa|
|[F07 Toàn Cơ](../review/chuong.md#f07)|Giữ|Gạt một đạn đủ điều kiện|
|[F08 Hàn Tức](../review/chuong.md#f08)|Rút gọn|Một tâm băng ở chạm thật|
|[F10 Thái Thanh Hồi Thiên Chưởng](../review/chuong.md#f10)|Giữ|Hút rồi đẩy, kiểm lại vùng|
|[F11 Băng Tuyến](../review/chuong.md#f11)|Rút gọn|Một đường băng thẳng|
|[F13 Dương Kình](../review/chuong.md#f13)|Giữ|Ghi đúng một vật dẫn|
|[F15 Cách Sơn](../review/chuong.md#f15)|Rút gọn|Lan qua một quạt sau vật dẫn|
|[F19 Không Minh](../review/chuong.md#f19)|Giữ|Dùng lên Boss cố định|
|[F20 Cửu Hàn Phong Nguyệt](../review/chuong.md#f20)|Rút gọn|Vành co đều, bỏ dừng giữa chừng|
|[F21 Hồi Hải](../review/chuong.md#f21)|Rút gọn|Rẽ hai phía cố định theo tuyến|
|[F27 Liệt Nhật](../review/chuong.md#f27)|Giữ|Hai nhịp tại điểm cũ|
|[F29 Kình Thiên Nhất Chỉ](../review/chuong.md#f29)|Rút gọn|Tâm theo cụm, tự tiêu nhiệt, dư chấn không ghìm lại|

## Nội tại

Cột giữa là điều kiện gốc rút từ thẻ. Hai cột cuối là quy tắc và kết quả thử riêng. Số giây tính từ sự kiện đầu. Khi chỉ có một sự kiện thì xét ngay.

|Thẻ|Gốc|Điều kiện thử|Xử lý thử|
|---|---|---|---|
|[P02 Tàng Phong](../review/chuong.md#p02)|Địch tự vượt vành tâm gió mở một lần tăng tầm đặt F01 thêm 1 ô trong 8s. Hút không tự kích.|F10 → F01 trong 8s|thêm 6% cho đòn trực tiếp kế trong 3s|
|[P04 Thừa Thế](../review/chuong.md#p04)|Sau đẩy đi đủ 1 ô cho E cùng trục thêm X trong 2s.|F13 → E trong 2s, cùng địch|thêm lực một lần|
|[P07 Thu Ba](../review/chuong.md#p07)|Gạt thành công cho lần đổi hướng F06 kế trong 3s bỏ chậm nhả.|F07 → F06 trong 3s|rút 0,12s chờ lượt sau|
|[P09 Hộ Tâm Chưởng](../review/chuong.md#p09)|Đẩy địch ra khỏi tầm 1 ô của đồng đội máu dưới 40% che người đó X trong 2s.|F10, có bạn dưới 40%|che người thấp máu|
|[P12 Chiết Hàn](../review/chuong.md#p12)|Địch tự đổi hướng trên băng trên 60° nhận X một lần mỗi vũng. Đẩy cưỡng bức không tính.|F08 → trúng trực tiếp trong 4s, cùng địch|thêm lực một lần|
|[P14 Sương Tích](../review/chuong.md#p14)|Băng tan tự nhiên tạo khiên X 2s cho đồng đội gần tâm nhất trong 2 ô.|F08 → băng tan trong 4.1s|che người thấp máu|
|[P16 Tụ Dương](../review/chuong.md#p16)|Chưởng chạm hai thân cùng đường rộng 1 dài 6 thu 1 nhiệt. Không tích theo số thân.|trúng từ hai thân|thêm một nhiệt, tối đa ba|
|[P18 Dẫn Khí](../review/chuong.md#p18)|Gom được hai thân từ hai phía cho phép đặt tâm băng F08 kế trong 3s lệch 1 ô theo hướng lực.|trúng từ hai thân → F08 trong 3s|thêm 6% cho đòn trực tiếp kế trong 3s|
|[P22 Nghịch Thủy](../review/chuong.md#p22)|Tự lùi ra khỏi băng sau đỡ cho E kế trong 2s thêm X lên nguồn đòn.|khiên đỡ thật → E trong 2s, cùng địch|thêm lực một lần|
|[P24 Cốt Hỏa](../review/chuong.md#p24)|Vật dẫn tự hết dấu khi còn sống nhận X. Truyền thành công tiêu dấu, mất phần này.|F13 → hết dấu dương trong 4.1s, cùng địch|thêm lực một lần|
|[P26 Tĩnh Hải](../review/chuong.md#p26)|Đứng yên hết một lần co vành cho kháng đẩy 50% trong 2s. Bị kéo mất quyền.|F20 → kết vành trong 2.1s, không lướt trong cửa|giảm 20% cú trực tiếp kế trong 2s|
|[P28 Tản Nhiệt](../review/chuong.md#p28)|Khi đủ 3 nhiệt, chưởng đơn kế trong 3s có thể tiêu 1 đổi X lên khiên đích. Giữ nếu sắp dùng F29.|E, đầy nhiệt và đích còn chắn|đổi một nhiệt phá khiên|
|[P30 Vạn Lưu](../review/chuong.md#p30)|Một thân đi qua cả vành gió và mép lạnh của chủ trong 2s bị chưởng kế thêm X trong 2s. Không đẩy lần nữa.|F10 → F08 trong 2s, cùng địch|thêm lực một lần|
