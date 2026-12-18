# Thương Tu · Tự chiến

[12 phái](README.md) · [Thẻ 12 mục](../review/thuong.md)

## Đòn thường và chủ động

|Thẻ|Xử lý|Quyết định khi tới lượt|
|---|---|---|
|[E Điểm Tinh](../review/thuong.md#e)|Giữ|Xét cán hay mũi khi chạm|
|[F01 Khai Lộ](../review/thuong.md#f01)|Giữ|Lao đến vị trí hợp lệ phía sau|
|[F03 Chống Sào](../review/thuong.md#f03)|Rút gọn|Lùi thẳng khi địch vào cán|
|[F05 Bạt Vân](../review/thuong.md#f05)|Rút gọn|Gạt sườn có kẻ vừa tấn công|
|[F06 Đoản Thương](../review/thuong.md#f06)|Rút gọn|Đổi đoản thương khi địch áp sát, hết giờ tự trả|
|[F07 Xuyên Vân](../review/thuong.md#f07)|Rút gọn|Một đường thẳng xuyên hàng|
|[F08 Du Long](../review/thuong.md#f08)|Giữ|Quét theo hướng nhìn|
|[F10 Nhất Thương Phá Vạn Quân](../review/thuong.md#f10)|Rút gọn|Để tuyến thẳng sau đâm, bỏ gập góc|
|[F11 Hồi Mã Thương](../review/thuong.md#f11)|Rút gọn|Đâm theo trục lùi sau F03|
|[F13 Hộ Quân](../review/thuong.md#f13)|Rút gọn|Cố định tuyến hộ khi đặt|
|[F15 Chặn Kỵ](../review/thuong.md#f15)|Giữ|Chờ địch lao cắt tuyến|
|[F19 Tước Binh](../review/thuong.md#f19)|Rút gọn|Kéo thẳng một lần nếu đích chạy xa|
|[F20 Cửu Long Liệt Không](../review/thuong.md#f20)|Rút gọn|Bầy tỏa chín tia, Boss đơn hợp ba nhịp chung quỹ tâm|
|[F21 Lôi Đài](../review/thuong.md#f21)|Giữ|Cả hai chấn ở cùng điểm|
|[F27 Tinh Tú](../review/thuong.md#f27)|Rút gọn|Giữ thưởng cuối tuyến, bỏ đổi góc|
|[F29 Vạn Quân Thương Bích](../review/thuong.md#f29)|Rút gọn|Ba tuyến song song chung quỹ, bỏ xếp cửa|

## Nội tại

Cột giữa là điều kiện gốc rút từ thẻ. Hai cột cuối là quy tắc và kết quả thử riêng. Số giây tính từ sự kiện đầu. Khi chỉ có một sự kiện thì xét ngay.

|Thẻ|Gốc|Điều kiện thử|Xử lý thử|
|---|---|---|---|
|[P02 Phá Hàng](../review/thuong.md#p02)|Chạm hai tâm cách nhau dọc trục ít nhất 1,5 ô trong một đâm cho E kế thêm X trong 2s.|trúng từ hai thân → E trong 2s|thêm lực một lần|
|[P04 Thốn Trường](../review/thuong.md#p04)|Cán rồi mũi cùng địch trong 3s thêm X ở mũi, xóa nhớ, không tính cùng lượt.|F06 → E trong 3s, cùng địch|thêm lực một lần|
|[P07 Trụ Kình](../review/thuong.md#p07)|Kết thúc F03 đủ đường giảm đẩy 50% trong 1s, không kháng kéo.|F03|giảm 20% cú trực tiếp kế trong 2s|
|[P09 Nhạn Trận](../review/thuong.md#p09)|Đâm xuyên từ sau một đồng minh cách 2 ô cho người đó 20% tốc chạy 1s nếu hạ được địch.|F07 → hạ địch trong 0.1s|tăng nhịp một bạn|
|[P12 Bạch Xà](../review/thuong.md#p12)|Quét hụt cán nhưng trúng mũi mở cú E ngược hướng trong 2s thêm X lên thân vừa trúng.|F08 → E trong 2s, cùng địch|thêm lực một lần|
|[P14 Chuyển Kỳ](../review/thuong.md#p14)|Chặn giúp đồng đội mở thêm một lần quay tuyến còn sống tối đa 90° trong 1s. Không làm đầy quỹ.|F13 → khiên đỡ thật trong 3s|rút 0,12s chờ lượt sau|
|[P16 Tảo Trần](../review/thuong.md#p16)|Gạt thành công cho khiên X 1,5s về phía sườn đối diện. Không gạt nối.|F05 → khiên đỡ thật trong 2s|che bản thân|
|[P18 Phản Kỵ](../review/thuong.md#p18)|Địch lao qua đầu thương cho nhát cán kế lên nó thêm X trong 1s. Dịch chuyển tức thời không tính.|E, đích vừa lướt|thêm lực một lần|
|[P22 Thiết Lộ](../review/thuong.md#p22)|Dừng F01 đúng điểm phía sau cho giảm 40% thời gian chậm kế trong 2s. Va tường mất.|F01 → mất máu trực tiếp trong 2s|giảm 20% cú trực tiếp kế trong 2s|
|[P24 Lưu Vân](../review/thuong.md#p24)|Đâm F11 trúng cho bước ngang kế trong 1s đi nhanh hơn 30%, vẫn phải đi được.|F11|rút 0,12s chờ lượt sau|
|[P26 Song Quan](../review/thuong.md#p26)|Hai địch khác nhau cắt cùng tuyến trong 1s cho chủ khiên X 2s. Một thân rung không tính.|F07, từ hai thân|che bản thân|
|[P28 Xung Tiêu](../review/thuong.md#p28)|Tự ngắt lao mở E mũi kế trong 3s thêm X lên chính kẻ đó. Miễn ngắt không mở.|F15 → E trong 3s, cùng địch|thêm lực một lần|
|[P30 Vô Khuyết](../review/thuong.md#p30)|Tuyến hộ vỡ vì cạn quỹ che đòn kế trong 2s cho đồng đội vừa cứu tối đa X. Hết hạn tự nhiên không cấp.|F13 → cạn khiên trong 3s|che người thấp máu|
