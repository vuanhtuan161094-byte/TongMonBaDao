# Độc Tu · Tự chiến

[12 phái](README.md) · [Thẻ 12 mục](../review/doc.md)

## Đòn thường và chủ động

|Thẻ|Xử lý|Quyết định khi tới lượt|
|---|---|---|
|[E Thám Độc Châm](../review/doc.md#e)|Giữ|Một mẫu ba kỳ có thể tẩy|
|[F01 Ký Cổ](../review/doc.md#f01)|Rút gọn|Một đồng hồ tuổi cho mỗi cổ|
|[F03 Tị Phong](../review/doc.md#f03)|Giữ|Lùi một lần nếu cự ly còn hợp lệ|
|[F05 Tịnh Thân](../review/doc.md#f05)|Giữ|Tự giải độc dư lớn nhất|
|[F06 Rút Mẫu](../review/doc.md#f06)|Rút gọn|Thu 80% dư một lượt|
|[F07 Dưỡng Cổ](../review/doc.md#f07)|Giữ|Chỉ nuôi cổ đã chín|
|[F08 Dẫn Dược](../review/doc.md#f08)|Giữ|Một đường kim đánh dấu từng thân thật|
|[F10 Vạn Cổ Phệ Giới](../review/doc.md#f10)|Rút gọn|Thu đồng thời các cổ chín, bỏ xếp lịch theo tuổi|
|[F11 Phúc Độc](../review/doc.md#f11)|Giữ|Tiêu đúng một vết|
|[F13 Huyền Y](../review/doc.md#f13)|Giữ|Tẩy người mang độc nguy hiểm nhất|
|[F15 Chiết Dịch](../review/doc.md#f15)|Giữ|Chỉ chiết sau tự tẩy thật|
|[F19 Chướng Khí](../review/doc.md#f19)|Rút gọn|Một vùng cố định ba kỳ|
|[F20 Vạn Độc Xuyên Tâm](../review/doc.md#f20)|Giữ|Chốt phần dư khi kim chạm|
|[F21 Đoạt Hương](../review/doc.md#f21)|Giữ|Giảm hồi trên đích mang mẫu|
|[F27 Đổi Kén](../review/doc.md#f27)|Rút gọn|Một lần đổi chủ khi còn vết, bỏ xác kén|
|[F29 Vạn Linh Giải Ách](../review/doc.md#f29)|Rút gọn|Tự chọn tối đa hai người theo độc dư|

## Nội tại

Cột giữa là điều kiện gốc rút từ thẻ. Hai cột cuối là quy tắc và kết quả thử riêng. Số giây tính từ sự kiện đầu. Khi chỉ có một sự kiện thì xét ngay.

|Thẻ|Gốc|Điều kiện thử|Xử lý thử|
|---|---|---|---|
|[P02 Đọc Mạch](../review/doc.md#p02)|Mẫu đi đủ ba nhịp mở lần châm chính kế thêm X trong 2s trên đích cũ.|mẫu đủ ba kỳ → E trong 2s, cùng địch|thêm lực một lần|
|[P04 Ủ Men](../review/doc.md#p04)|Đặt cổ lên thân có mẫu ít nhất 1s cộng X vào nhịp cuối cổ gốc. Thu sớm mất thưởng này.|F01, mẫu tuổi ≥1s|gửi lực vào kỳ cuối cổ|
|[P07 Thanh Lộ](../review/doc.md#p07)|Tự giải khi còn dưới 40% máu tăng tốc chạy 25% trong 2s.|F05, HP dưới nửa|rút 0,12s chờ lượt sau|
|[P09 Di Chủ](../review/doc.md#p09)|Khi vật chủ chết còn cổ non chuyển 60% dư đến thân gần nhất trong 3 ô. Mầm chuyển giữ tuổi, cấm chuyển tiếp.|hạ địch, cổ tuổi <2s|chuyển 60% phần còn lại|
|[P12 Bảo Dược](../review/doc.md#p12)|Mất mục tiêu F11 trước nhả giữ vết chưa tẩy thêm 1s một lần. Kim đã rời tay không hoàn.|hụt đòn chính, còn vết|thêm 6% cho đòn trực tiếp kế trong 3s|
|[P14 Tiên Giải](../review/doc.md#p14)|Tẩy trước nhịp kế dưới 0,4s cho người được giải khiên X trong 2s. Không thưởng độc hết hạn.|F13, có độc còn hạn|che người thấp máu|
|[P16 Hộ Dược](../review/doc.md#p16)|Chiết liều thứ hai che chủ X trong 2s. Không kích khi đã đầy.|F15, liều thứ hai|che bản thân|
|[P18 Tiết Châm](../review/doc.md#p18)|Kim F08 xuyên hai thân cho vết xa nhất thêm X lúc F11 phát tác lần đầu. Tẩy mất.|F08 → F11 trong 4s, kim trước xuyên hai thân cùng tuyến|thêm lực một lần|
|[P22 Lưu Hương](../review/doc.md#p22)|Địch tự rời sương sau hai nhịp cho kim kế nhắm nó trong 2s thêm 2 ô tầm. Không bám tên.|F19 → kỳ sương trong 2.1s, ba lần cùng địch|thêm 6% cho đòn trực tiếp kế trong 3s|
|[P24 Ngưng Tán](../review/doc.md#p24)|Khi đồng đội trong 4 ô còn dưới 30% máu do độc, F13 kế trong 2s bỏ trễ 0,4s. Vẫn cần nhả.|F13, bạn dưới 30% và còn độc|rút 0,12s chờ lượt sau|
|[P26 Tuyệt Mầm](../review/doc.md#p26)|Tự thu cổ chín sau ba nhịp gây thêm X trên một vật chủ nhiều HP còn lại nhất. Mầm con bị loại.|F10, cổ đủ ba kỳ|thêm lực một lần|
|[P28 Bách Thảo](../review/doc.md#p28)|Sau tẩy cho hai người khác nhau trong 5s, hồi X cho chủ nếu còn sống. Không tự sinh liều.|F13 → F29 trong 5s|hồi bản thân|
|[P30 Dư Dược](../review/doc.md#p30)|Một liều F29 ngăn được độc có dư lớn hơn X cho khiên X 2s trên người vừa tẩy.|F29, có độc còn hạn|che người thấp máu|
