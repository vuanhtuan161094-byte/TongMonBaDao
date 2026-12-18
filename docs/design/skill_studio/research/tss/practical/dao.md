# Đao Tu · Tự chiến

[12 phái](README.md) · [Thẻ 12 mục](../review/dao.md)

## Đòn thường và chủ động

|Thẻ|Xử lý|Quyết định khi tới lượt|
|---|---|---|
|[E Đoạn Nhạc](../review/dao.md#e)|Rút gọn|Một hướng theo đích hiện tại, bỏ đổi cung giữa đòn|
|[F01 Khai Sơn](../review/dao.md#f01)|Giữ|Chém vào cụm trước mặt|
|[F03 Hoành Bộ](../review/dao.md#f03)|Rút gọn|Một bước ngang khi máu dưới nửa, không dò đạn|
|[F05 Thiết Tích](../review/dao.md#f05)|Giữ|Đỡ theo hướng đang nhìn|
|[F06 Dứt Đà](../review/dao.md#f06)|Giữ|Tự bỏ tụ khi không còn đích|
|[F07 Hồi Phong Trảm](../review/dao.md#f07)|Rút gọn|Chỉ quét nếu có địch phía sau|
|[F08 Toái Giáp](../review/dao.md#f08)|Giữ|Khóa phần phá chắn trên khiên đã chạm|
|[F10 Cửu Trùng Cuồng Đao](../review/dao.md#f10)|Rút gọn|Chín sóng cùng trục, không xoay lại|
|[F11 Tận Phong](../review/dao.md#f11)|Giữ|Chọn đích đang ở tầm mép|
|[F13 Trấn Môn](../review/dao.md#f13)|Rút gọn|Cắm cửa trước chủ một lần|
|[F15 Bàn Sơn](../review/dao.md#f15)|Giữ|Tiêu số thế đang có khi cần chắn|
|[F19 Phá Niệm](../review/dao.md#f19)|Giữ|Chỉ ngắt khi còn niệm|
|[F20 Trảm Phách Đoạn Thiên](../review/dao.md#f20)|Rút gọn|Bổ một tuyến, thêm lực lên chắn theo thế|
|[F21 Trảm Lưu](../review/dao.md#f21)|Rút gọn|Một vệt, ghi lần cắt đầu từng địch|
|[F27 Xích Triều](../review/dao.md#f27)|Rút gọn|Lửa về điểm xuất đao ban đầu|
|[F29 Thiên Sơn Trấn Đao](../review/dao.md#f29)|Rút gọn|Chỉ giữ tổng lực bị chặn theo từng nguồn, xóa khi nguồn chết|

## Nội tại

Cột giữa là điều kiện gốc rút từ thẻ. Hai cột cuối là quy tắc và kết quả thử riêng. Số giây tính từ sự kiện đầu. Khi chỉ có một sự kiện thì xét ngay.

|Thẻ|Gốc|Điều kiện thử|Xử lý thử|
|---|---|---|---|
|[P02 Đao Bất Tận](../review/dao.md#p02)|Tự hạ địch bằng lưỡi đao giữ thế thêm 2s nếu chạm địch khác trong 1,2s. Không nối từ phản.|hạ địch → trúng trực tiếp trong 1.2s|rút 0,12s chờ lượt sau|
|[P04 Nghe Gió](../review/dao.md#p04)|Khi hụt toàn cung E, lần xoay E kế trong 2s được chỉnh thêm 25° trước khóa. Không bù sát thương.|hụt đòn chính → E trong 3s|thêm 6% cho đòn trực tiếp kế trong 3s|
|[P07 Định Cước](../review/dao.md#p07)|Giữ chân liên tục 0,6s tính cả thời gian trước niệm tới lúc nhả giảm đẩy 35% tới hết hồi thân, hết ngay khi bước.|F05|giảm 20% cú trực tiếp kế trong 2s|
|[P09 Khắc Oán](../review/dao.md#p09)|Ghi lượng tự chặn thật vào áp lực. Kẻ đánh rời giao tranh thì xóa phần của hắn.|khiên đỡ thật|ghi áp lực riêng lên nguồn chờ F29|
|[P12 Đạp Sóng](../review/dao.md#p12)|Lách qua đường đạn mà không trúng cho bước thường kế trong 1s thêm 25% tốc chạy. Cần đường thật cắt nhau.|F03 → E trong 3s|rút 0,12s chờ lượt sau|
|[P14 Liệt Tích](../review/dao.md#p14)|F11 trúng mép ngoài sau F08 trong 4s gây bỏng X chia hai giây. Tẩy xóa phần sau.|F08 → F11 trong 4s, cùng địch|chia lực thành hai kỳ|
|[P16 Thủ Quan](../review/dao.md#p16)|Đạn bị mốc chặn cho đồng đội gần mốc nhất trong 2 ô một khiên X trong 2s, loại chủ.|F13 → khiên đỡ thật trong 4s|che người thấp máu|
|[P18 Đoạt Thế](../review/dao.md#p18)|Tự ngắt thành công bằng đao trúng cho thêm 1 thế. Miễn ngắt không thưởng.|F19, Boss có cửa phá|rút 0,12s chờ lượt sau|
|[P22 Kiên Nhẫn](../review/dao.md#p22)|Giữ đủ 3 thế trong 1s cho F20 kế trong 3s khóa hướng muộn hơn 0,15s, vẫn phải trả thế.|khiên đỡ thật → F20 trong 4s|thêm 6% cho đòn trực tiếp kế trong 3s|
|[P24 Dư Chấn](../review/dao.md#p24)|Lần đầu địch phá mốc bằng đòn trực tiếp tạo chấn X bán kính 2 tại mốc. Hết giờ không nổ.|F13 → cạn khiên trong 4s|phản đúng nguồn|
|[P26 Đoạn Hậu](../review/dao.md#p26)|Sau tự chặn, E đầu trúng đúng kẻ vừa vòng ra sau trong 2s thêm X. Mất khi quay mặt trước sự kiện vòng.|khiên đỡ thật → E trong 2s, cùng địch|thêm lực một lần|
|[P28 Dưỡng Đao](../review/dao.md#p28)|Tự bỏ tụ hợp lệ hồi X trong 3s khi còn dưới 40% máu. Đòn trực tiếp ngắt hồi.|F06, HP dưới nửa|hồi bản thân|
|[P30 Gánh Núi](../review/dao.md#p30)|Khiên F15 tự hết hạn chuyển tối đa X phần dư cho một đồng minh bị nhắm cách 3 trong 2s. Không truyền tiếp.|F15 → khiên tự hết trong 3.1s|chuyển chắn dư, trần X|
