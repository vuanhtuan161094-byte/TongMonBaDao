# Song Đao · Tự chiến

[12 phái](README.md) · [Thẻ 12 mục](../review/song-dao.md)

## Đòn thường và chủ động

|Thẻ|Xử lý|Quyết định khi tới lượt|
|---|---|---|
|[E Song Yến](../review/song-dao.md#e)|Rút gọn|Hai tay luân phiên bằng một cờ, không ghi góc liên tục|
|[F01 Liên Nha](../review/song-dao.md#f01)|Giữ|Giữ hai nhát cùng đích|
|[F03 Đảo Bộ](../review/song-dao.md#f03)|Rút gọn|Một điểm bên sườn gần nhất, không tìm cung thứ hai|
|[F05 Thập Tự Giá](../review/song-dao.md#f05)|Giữ|Đỡ cú trực diện đầu|
|[F06 Thu Nhận](../review/song-dao.md#f06)|Rút gọn|Xóa dấu tay nghịch khi mất đích|
|[F07 Phá Tiết](../review/song-dao.md#f07)|Giữ|Phá chắn nếu còn chắn|
|[F08 Thám Ảnh](../review/song-dao.md#f08)|Rút gọn|Nhớ mã địch vừa nhắm chủ thay cho lịch sử quay mặt|
|[F10 Thập Nhị Liên Hoàn Trảm](../review/song-dao.md#f10)|Giữ|Dừng tại ranh đoạn khi đích chết|
|[F11 Lướt Nguyệt](../review/song-dao.md#f11)|Rút gọn|Lướt thẳng đến ô sườn trống|
|[F13 Tơ Máu](../review/song-dao.md#f13)|Giữ|Ghi một vết trên mỗi đích|
|[F15 Vặn Nguyệt](../review/song-dao.md#f15)|Giữ|Thu một vết của chủ khi thiếu máu|
|[F19 Song Tiễn](../review/song-dao.md#f19)|Rút gọn|Hai tia cố định, không chỉnh riêng|
|[F20 Thiên Ảnh Phân Sát](../review/song-dao.md#f20)|Rút gọn|Tối đa ba điểm chạm đã ghi, bỏ điểm không còn hợp lệ|
|[F21 Ẩn Bộ](../review/song-dao.md#f21)|Rút gọn|Chỉ nhớ điểm xuất phát gần nhất|
|[F27 Vô Thanh](../review/song-dao.md#f27)|Giữ|Ưu tiên địch đang đánh đồng đội|
|[F29 Huyết Nguyệt Táng Thiên](../review/song-dao.md#f29)|Giữ|Thu vết riêng từng đích đúng một lần|

## Nội tại

Cột giữa là điều kiện gốc rút từ thẻ. Hai cột cuối là quy tắc và kết quả thử riêng. Số giây tính từ sự kiện đầu. Khi chỉ có một sự kiện thì xét ngay.

|Thẻ|Gốc|Điều kiện thử|Xử lý thử|
|---|---|---|---|
|[P02 Hợp Phách](../review/song-dao.md#p02)|Ba lượt luân tay trúng cùng đích đúng nhịp thêm X tại lượt ba rồi xóa đếm. Hụt cắt chuỗi.|trúng trực tiếp → trúng trực tiếp trong 4s, ba lần cùng địch|thêm lực một lần|
|[P04 Chiết Ảnh](../review/song-dao.md#p04)|Hai lượt trong 2s chênh góc tiếp cận ít nhất 90° trên cùng thân thêm X ở lượt sau. Đứng xoay không tính.|F03 → trúng trực tiếp trong 2s, cùng địch|thêm lực một lần|
|[P07 Mài Nhận](../review/song-dao.md#p07)|Tay nghịch đầu sau đỡ thành công trong 2s thêm X lên đúng nguồn.|khiên đỡ thật → trúng trực tiếp trong 2s, cùng địch|thêm lực một lần|
|[P09 Mượn Lực](../review/song-dao.md#p09)|Thoát sườn qua F03 khi địch đang vung cho khiên X 1s lúc đến. Bước bị chặn không cấp.|F03, đang bị nhắm|che bản thân|
|[P12 Săn Đôi](../review/song-dao.md#p12)|Hạ địch bằng tay nghịch lưu hướng cho E thuận kế trong 2s trên kẻ cách xác 2 ô. Không sao chép vết.|hạ địch → E trong 2s|rút 0,12s chờ lượt sau|
|[P14 Đổi Mạch](../review/song-dao.md#p14)|Đổi tay đúng nhịp trên vết còn sống dời nhịp cuối thêm 1s giữ cửa thu, không sinh nhịp.|F13 → trúng trực tiếp trong 3s, cùng địch|thêm 6% cho đòn trực tiếp kế trong 3s|
|[P16 Phúc Thủ](../review/song-dao.md#p16)|Thu vết khi đầy máu chuyển phần hồi thừa thành khiên 2s tối đa 80% công. Không tính là hồi thật.|F15, đầy máu|che bản thân|
|[P18 Giao Điểm](../review/song-dao.md#p18)|Hai tia F19 chạm cùng thân trong 0,15s tăng X vào tia sau. Không thưởng hai nạn nhân khác nhau.|F19 → tia F19 thứ hai trong 0.16s, cùng địch|thêm lực một lần|
|[P22 Lỡ Nhịp](../review/song-dao.md#p22)|Dừng F10 trước đoạn cuối cho tốc chạy 25% trong 1s nếu đã trúng ít nhất một đoạn.|F10 → hạ địch trong 1.5s|rút 0,12s chờ lượt sau|
|[P24 Đối Ảnh](../review/song-dao.md#p24)|Khi mục tiêu quay hơn 90° trong dấu F08 cho F11 kế thêm 1 ô đi trong 2s. Vẫn cần đường trống.|F08 → F11 trong 4s, cùng địch|rút 0,12s chờ lượt sau|
|[P26 Ngân Tuyến](../review/song-dao.md#p26)|Vết đi hết ba nhịp tự nhiên mở 2s cho chém tay thuận trên thân đó thêm X. Thu sớm mất quyền.|F13 → E trong 5s, cùng địch|thêm lực một lần|
|[P28 Tuyệt Tức](../review/song-dao.md#p28)|Đâm lưng thật khi địch đang niệm thêm X lên chắn, không tự ngắt.|F27, đích còn chắn|chỉ phá khiên|
|[P30 Đồng Sinh](../review/song-dao.md#p30)|Hồi thật từ F15 chia tối đa nửa phần đó cho đồng đội dưới 35% máu trong 3 ô, trần X, trừ khỏi chủ.|F15, có bạn dưới 40%|hồi người thiếu máu|
