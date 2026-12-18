# Cung Tu · Tự chiến

[12 phái](README.md) · [Thẻ 12 mục](../review/cung.md)

## Đòn thường và chủ động

|Thẻ|Xử lý|Quyết định khi tới lượt|
|---|---|---|
|[E Truy Vũ](../review/cung.md#e)|Giữ|Đánh đích còn dấu trong tầm|
|[F01 Liệp Ấn](../review/cung.md#f01)|Giữ|Xét cô lập khi chạm|
|[F03 Tà Bộ](../review/cung.md#f03)|Rút gọn|Bước một lần nếu địch áp sát, không thử nhiều góc|
|[F05 Chiết Tiễn](../review/cung.md#f05)|Giữ|Gạt một đạn có quyền gạt|
|[F06 Hạ Huyền](../review/cung.md#f06)|Giữ|Tự hạ dây nếu mất đích|
|[F07 Đón Gió](../review/cung.md#f07)|Rút gọn|Ngắm vị trí hiện tại lúc thả, bỏ lưu lịch vận tốc|
|[F08 Thám Lộ](../review/cung.md#f08)|Rút gọn|Ghi vật cản cuối, lần kế bỏ góc bị chắn|
|[F10 Nhất Tiễn Phá Tinh](../review/cung.md#f10)|Giữ|Kéo đủ nếu không bị áp sát|
|[F11 Phân Vũ](../review/cung.md#f11)|Rút gọn|Tách hai tia cố định ở dấu săn|
|[F13 Lạc Tinh](../review/cung.md#f13)|Rút gọn|Bỏ sao giả, giữ sao thật và nhịp phụ theo dấu|
|[F15 Hoành Vũ](../review/cung.md#f15)|Rút gọn|Năm tia một hướng quạt|
|[F19 Tước Dực](../review/cung.md#f19)|Giữ|Canh kẻ đang lao, không dự đoán điểm đáp|
|[F20 Tam Hành Phá Không](../review/cung.md#f20)|Giữ|Ba tuyến khóa một tâm|
|[F21 Phần Thảo](../review/cung.md#f21)|Rút gọn|Một vùng cháy ba nhịp|
|[F27 Lưu Tinh](../review/cung.md#f27)|Giữ|Phát sau xét lại điều kiện đứng yên|
|[F29 Thiên Vũ Phúc Thiên](../review/cung.md#f29)|Rút gọn|Bốn dải cùng chiều định sẵn|

## Nội tại

Cột giữa là điều kiện gốc rút từ thẻ. Hai cột cuối là quy tắc và kết quả thử riêng. Số giây tính từ sự kiện đầu. Khi chỉ có một sự kiện thì xét ngay.

|Thẻ|Gốc|Điều kiện thử|Xử lý thử|
|---|---|---|---|
|[P02 Tĩnh Nhãn](../review/cung.md#p02)|Hai phát chính trúng cùng địch trong 4s cho phát kế lên nó tốc 20 trong 2s, đổi đích mất.|trúng trực tiếp → trúng trực tiếp trong 4s, cùng địch|thêm 6% cho đòn trực tiếp kế trong 3s|
|[P04 Tá Hành](../review/cung.md#p04)|Tên chính qua vùng đồng minh cho mượn hệ (đề xuất thử với vùng sương F19 Độc Tu mang Mộc hoặc băng F08 Chưởng Tu mang Thủy) dùng hệ vùng đầu tới hết chuyến. Bỏ khi hệ kém hơn, không nhân đôi.|E, có sương Độc đồng đội|mượn hệ, không thêm lượt|
|[P07 Thính Phong](../review/cung.md#p07)|Hạ dây trước đạn sắp tới trong 0,3s cho thêm 1 ô bước nếu đường sạch.|F06, đang bị nhắm|rút 0,12s chờ lượt sau|
|[P09 Cô Tinh](../review/cung.md#p09)|Dấu săn giữ lẻ liên tục 2s thêm X vào phát đơn đầu trên đích trước khi dấu hết.|F01 → E trong 5s, cùng đích sau ít nhất 2s|thêm lực một lần|
|[P12 Xuyên Diệp](../review/cung.md#p12)|Tên xuyên chạm địch thứ hai thêm X chỉ trên thân này, cùng đích không tính lại.|F10, từ hai thân|đánh thân thứ hai|
|[P14 Dấu Chân](../review/cung.md#p14)|Địch rời vòng F13 trước rơi lưu hướng chạy 1s cho AI chọn điểm chặn. Không theo dõi khi khuất.|F13 → hụt đòn chính trong 2s|thêm 6% cho đòn trực tiếp kế trong 3s|
|[P16 Tàn Vũ](../review/cung.md#p16)|Một tia tách hạ địch cho E kế trong 2s thêm X lên đích mang dấu còn sống.|hạ địch → E trong 2s|thêm lực một lần|
|[P18 Lùi Dây](../review/cung.md#p18)|Gạt đạn đủ lực mở kéo cung kế trong 2s ngay khi vừa lùi xong, giảm 0,1s niệm F07.|khiên đỡ thật → F07 trong 2s|rút 0,12s chờ lượt sau|
|[P22 Địa Nhãn](../review/cung.md#p22)|Khi chủ đổi chỗ tìm được đường trống quanh cạnh vật cản vừa ghi cho phát đầu lướt cách điểm cũ tối đa 1 ô trong 3s thêm 2 ô tầm. Không xuyên tường còn đứng.|F03 → F08 trong 4s|thêm 6% cho đòn trực tiếp kế trong 3s|
|[P24 Thiên Trục](../review/cung.md#p24)|Đích trúng đủ ba tuyến F20 chịu thêm X một lần tại tuyến cuối. Lệch một tuyến là mất.|F20 → tia F20 tiếp trong 0.45s, ba lần cùng địch|thêm lực một lần|
|[P26 Hỏa Vĩ](../review/cung.md#p26)|Địch tự rời vùng lửa sau hai nhịp chịu X trong 2s, tẩy cắt đuôi.|F21 → kỳ lửa trong 2.1s, ba lần cùng địch|chia lực thành hai kỳ|
|[P28 Tụ Vũ](../review/cung.md#p28)|Hai thân cùng trúng vùng cho loạt vùng kế trong 3s tùy thu rộng 25% để rơi sớm 0,15s. Không tăng lực.|trúng từ hai thân → F13 trong 4s|rút 0,12s chờ lượt sau|
|[P30 Tuyệt Xạ](../review/cung.md#p30)|Thân cuối bị xuyên ở xa hơn 7 ô nhận thêm X khi chuyến kết thúc nếu còn đúng thế hệ. Không chuyển khi chết.|F20, từ hai thân|đánh thân cuối|
