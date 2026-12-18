# Triệu Hoán · Tự chiến

[12 phái](README.md) · [Thẻ 12 mục](../review/trieu-hoan.md)

## Đòn thường và chủ động

|Thẻ|Xử lý|Quyết định khi tới lượt|
|---|---|---|
|[E Điểm Tướng](../review/trieu-hoan.md#e)|Giữ|Ghi một đích ưu tiên|
|[F01 Triệu Lang](../review/trieu-hoan.md#f01)|Rút gọn|Thú bám một đích đến khi mất hoặc có lệnh mới|
|[F03 Quy Quần](../review/trieu-hoan.md#f03)|Giữ|Một điểm gọi đàn|
|[F05 Bảo Linh](../review/trieu-hoan.md#f05)|Giữ|Che linh thể yếu nhất|
|[F06 Thế Vai](../review/trieu-hoan.md#f06)|Giữ|Đổi con giữ vị trí, không sao chép tuổi|
|[F07 Giáp Công](../review/trieu-hoan.md#f07)|Rút gọn|Chủ trúng mới ra lệnh kẹp, bỏ tìm vòng tối ưu|
|[F08 Kiếm Linh](../review/trieu-hoan.md#f08)|Rút gọn|Kiếm giữ một mục tiêu, không dò góc tường|
|[F10 Vạn Thú Linh Khế](../review/trieu-hoan.md#f10)|Rút gọn|Phân theo HP còn khi ra lệnh, bỏ dự báo toàn bộ đòn bay|
|[F11 Đỡ Thay](../review/trieu-hoan.md#f11)|Giữ|Đổi đúng một lượt kiếm để chặn|
|[F13 Hộ Pháp](../review/trieu-hoan.md#f13)|Giữ|Ghi mặt chắn làm trục xe|
|[F15 Chuyển Diện](../review/trieu-hoan.md#f15)|Rút gọn|Quay một lần theo địch vừa đánh|
|[F19 Linh Dẫn](../review/trieu-hoan.md#f19)|Giữ|Bỏ qua linh thể sắp hết tuổi|
|[F20 Thần Kiếm Linh Hợp Nhất](../review/trieu-hoan.md#f20)|Giữ|Thu kiếm còn sống, tối đa ba E|
|[F21 Hồi Trảo](../review/trieu-hoan.md#f21)|Giữ|Quét theo vị trí thú đang về|
|[F27 Hộ Tống](../review/trieu-hoan.md#f27)|Giữ|Một linh thể theo một bạn|
|[F29 Cửu Tiêu Thiên Xa](../review/trieu-hoan.md#f29)|Giữ|Giữ mặt chắn khi chủ nguy cấp, xe về dùng trục cũ|

## Nội tại

Cột giữa là điều kiện gốc rút từ thẻ. Hai cột cuối là quy tắc và kết quả thử riêng. Số giây tính từ sự kiện đầu. Khi chỉ có một sự kiện thì xét ngay.

|Thẻ|Gốc|Điều kiện thử|Xử lý thử|
|---|---|---|---|
|[P02 Ngửi Dấu](../review/trieu-hoan.md#p02)|Thú nhận dấu mới xa hơn 3 ô được 30% tốc chạy 1s. Lặp cùng đích không tính.|F01|thêm 6% cho đòn trực tiếp kế trong 3s|
|[P04 Song Liệp](../review/trieu-hoan.md#p04)|Chủ và thú đánh cùng địch từ hai hướng chênh ≥120° trong 1s thêm X tại lần sau, không đếm chính phần thêm.|sói cắn → trúng trực tiếp trong 1s, cùng địch|thêm lực một lần|
|[P07 Định Chủ](../review/trieu-hoan.md#p07)|Linh thể về đến điểm F03 đầu tiên cho chủ khiên X 2s nếu chủ cách điểm dưới 2.|F03, còn linh thể|che bản thân|
|[P09 Hợp Âm](../review/trieu-hoan.md#p09)|E chủ trúng trong 0,6s sau kiếm trên cùng đích thêm X. Đòn chủ đi trước không tính.|kiếm linh chạm → E trong 0.6s, cùng địch|thêm lực một lần|
|[P12 Dư Kiếm](../review/trieu-hoan.md#p12)|Kiếm chặn thật mở E kế trong 2s thêm X lên nguồn đạn. Không trả lượt kiếm.|F11 → E trong 2s, cùng địch|thêm lực một lần|
|[P14 Cơ Quan](../review/trieu-hoan.md#p14)|Trừ độ bền đúng phần chặn thật. Khi quỹ lần đầu xuống dưới nửa báo chủ và cho phép rút mặt chắn trong 1s đổi lấy giảm 30% lực đánh vào thân trong 1s, không hồi bền.|F13 → khiên đỡ thật trong 3s|giảm 20% cú trực tiếp kế trong 2s|
|[P16 Tái Hợp](../review/trieu-hoan.md#p16)|Linh thể tự tìm về sau mất liên lạc được hồi X một lần mỗi đời. Không phục hồi khi hết tuổi.|F03 → F19 trong 4s, còn linh thể|hồi người thiếu máu|
|[P18 Dẫn Bầy](../review/trieu-hoan.md#p18)|Thú góp hạ đích có dấu cho phép chuyển dấu một lần tới địch cách xác 2 ô còn đúng hạn cũ.|sói cắn → hạ địch trong 2s, cùng địch|thêm 6% cho đòn trực tiếp kế trong 3s|
|[P22 Hộ Ấn](../review/trieu-hoan.md#p22)|Khiên F05 hết do địch đánh vỡ che chủ X trong 1,5s nếu trong 3 ô. Tự hủy không cấp.|F05 → cạn khiên trong 3s|che bản thân|
|[P24 Thú Tâm](../review/trieu-hoan.md#p24)|Thú trúng từ sau khi chủ đang bị chính đích đó nhắm thêm X, không thêm lượt.|sói cắn, đang bị nhắm|thêm lực một lần|
|[P26 Hồi Linh](../review/trieu-hoan.md#p26)|Kiếm hết tuổi tự nhiên hồi X cho chủ nếu kiếm đã phóng trúng. Thu kiếm sớm mất quyền.|kiếm hết tuổi, kiếm đã trúng|hồi bản thân|
|[P28 Cự Môn](../review/trieu-hoan.md#p28)|Hộ pháp thật sự chặn đòn cho hai người khác nhau trong 2s hồi X cho thân hộ pháp. Quỹ không tăng.|khiên đỡ thật → khiên đỡ thật trong 2s, hai nguồn khác nhau|che bản thân|
|[P30 Vạn Linh Đồng Quy](../review/trieu-hoan.md#p30)|Thú và kiếm cùng trúng một địch trong 2s khi hộ pháp còn sống mở E chủ kế trên địch đó thêm X trong 3s. Không triệu hồi lại.|sói cắn → kiếm linh chạm trong 2s, hộ pháp còn sống|gửi lực vào lần đánh kế trong 3s|
