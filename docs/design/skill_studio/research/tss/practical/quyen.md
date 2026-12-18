# Quyền Tu · Tự chiến

[12 phái](README.md) · [Thẻ 12 mục](../review/quyen.md)

## Đòn thường và chủ động

|Thẻ|Xử lý|Quyết định khi tới lượt|
|---|---|---|
|[E Thám Quyền](../review/quyen.md#e)|Giữ|Giữ đích sát thân|
|[F01 Hạ Mã](../review/quyen.md#f01)|Giữ|Ưu tiên địch có chắn|
|[F03 Bôn Lôi Bộ](../review/quyen.md#f03)|Giữ|Tiến khi ngoài tầm đấm|
|[F05 Khép Sơn](../review/quyen.md#f05)|Giữ|Một cung đỡ có quỹ|
|[F06 Trụ Tấn](../review/quyen.md#f06)|Rút gọn|Trả kình để chống đẩy, bỏ chọn chân|
|[F07 Thốn Kình](../review/quyen.md#f07)|Giữ|Tự dùng tối đa hai kình|
|[F08 Tá Thương](../review/quyen.md#f08)|Rút gọn|Một sổ nợ theo kỳ, bỏ tách nửa kỳ|
|[F10 Sơn Hà Chấn Thiên](../review/quyen.md#f10)|Giữ|Chấn quanh thân bị đấm|
|[F11 Điều Tức](../review/quyen.md#f11)|Rút gọn|Xóa nợ gần nhất trước|
|[F13 Nhiên Huyết](../review/quyen.md#f13)|Giữ|Chặn tự trả nếu xuống dưới sàn|
|[F15 Hoạt Huyết Quyền](../review/quyen.md#f15)|Giữ|Hồi theo HP thực lấy đi|
|[F19 Liên Hoàn Trửu](../review/quyen.md#f19)|Rút gọn|Ba khuỷu cùng đích|
|[F20 Bất Động Kim Chung](../review/quyen.md#f20)|Rút gọn|Kết tự nhiên mới hoàn, bỏ mở khe chuông|
|[F21 Phá Trụ](../review/quyen.md#f21)|Giữ|Đủ hai kình mới đẩy|
|[F27 Phục Hổ](../review/quyen.md#f27)|Rút gọn|Đợi đòn cận chiến đầu, bỏ nhử cú hai|
|[F29 Huyết Hải Quyền Vực](../review/quyen.md#f29)|Rút gọn|Vùng theo chủ, không chủ động đóng sớm|

## Nội tại

Cột giữa là điều kiện gốc rút từ thẻ. Hai cột cuối là quy tắc và kết quả thử riêng. Số giây tính từ sự kiện đầu. Khi chỉ có một sự kiện thì xét ngay.

|Thẻ|Gốc|Điều kiện thử|Xử lý thử|
|---|---|---|---|
|[P02 Thính Kình](../review/quyen.md#p02)|Đấm trúng trong 0,3s đầu hồi thân đối thủ cấp thêm 1 kình. Không thưởng cú đánh vào trạng thái đứng chờ.|trúng trực tiếp, địch vừa ra đòn ≤0,3s|thêm một kình, tối đa ba|
|[P04 Phá Tĩnh](../review/quyen.md#p04)|Đánh từ trạng thái hết kình sau ít nhất 2s không chạm thêm X trên thân đầu.|trúng trực tiếp, nghỉ chạm ≥2s, hết kình|thêm lực một lần|
|[P07 Luyện Cốt](../review/quyen.md#p07)|Tự đỡ ít nhất 10% công một lần cho 1 kình, khoản hoãn nợ không tính.|khiên đỡ thật, đỡ ≥10|thêm một kình, tối đa ba|
|[P09 Hoán Khí](../review/quyen.md#p09)|Tiêu đủ 2 kình bằng một quyền trúng hồi X sau kết toán. Không trả cho quyền hụt.|F07, đã tiêu hai kình|hồi bản thân|
|[P12 Nhẫn Đau](../review/quyen.md#p12)|Trả hết một kỳ nợ còn sống cho khiên X 1s chỉ chặn sát thương mới. Không chặn kỳ sau.|trả nợ|che bản thân|
|[P14 Truy Bộ](../review/quyen.md#p14)|Địch rời cự ly trong lúc F07 hụt cho tốc chạy 25% trong 1s về phía nó.|hụt đòn chính|rút 0,12s chờ lượt sau|
|[P16 Thủ Huyết](../review/quyen.md#p16)|Tự trả hợp lệ ghi riêng huyết vốn, giữ thêm 2s cho khoản mới khi đang có nợ. Không tính là bị địch đánh.|F13, có nợ|giữ vốn hai giây|
|[P18 Tiềm Long](../review/quyen.md#p18)|Tự xóa kỳ cuối trước hạn giữ kình khỏi suy giảm thêm 2s một lần.|F08 → F11 trong 4s|thêm một kình, tối đa ba|
|[P22 Song Thủ](../review/quyen.md#p22)|Đỡ hai nguồn khác nhau trong 1s thêm X lên đòn khuỷu đầu trong 2s. Không tự phản.|khiên đỡ thật → khiên đỡ thật trong 1s, hai nguồn khác nhau|gửi lực vào lần đánh kế trong 3s|
|[P24 Hồi Sơn](../review/quyen.md#p24)|Tự chống đẩy thật từ F06 giảm 0,15s niệm F21 kế trong 2s.|F06 → F21 trong 3s|rút 0,12s chờ lượt sau|
|[P26 Bế Khí](../review/quyen.md#p26)|Khi nợ vượt 15% máu tối đa kéo kỳ cuối chưa tới lùi 1s một lần mỗi khoản. Không giảm nợ.|mất máu trực tiếp, có nợ|hoãn kỳ nợ 1s|
|[P28 Kim Thân](../review/quyen.md#p28)|Chặn cạn F20 mở một lần tiêu 2 kình để đỡ tối đa X đòn thẳng kế trong 2s. Không đủ thì bỏ.|F20 → cạn khiên trong 2s, đủ hai kình|che bản thân|
|[P30 Huyết Lộ](../review/quyen.md#p30)|Thu hết vốn trong vùng khi còn dưới nửa máu hồi thêm X. Hết hạn vốn không thưởng.|F29, HP dưới nửa|hồi bản thân|
