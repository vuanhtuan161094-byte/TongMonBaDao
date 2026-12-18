# Trận Tu · Tự chiến

[12 phái](README.md) · [Thẻ 12 mục](../review/tran.md)

## Đòn thường và chủ động

|Thẻ|Xử lý|Quyết định khi tới lượt|
|---|---|---|
|[E Điểm Tinh Bút](../review/tran.md#e)|Giữ|Một điểm dự kiến|
|[F01 Sát Nhãn](../review/tran.md#f01)|Giữ|Đặt mắt dưới cụm đông|
|[F03 Di Tinh](../review/tran.md#f03)|Rút gọn|Chỉ dời một mắt chưa khóa, không dò nhiều bố cục|
|[F05 Thu Nhãn](../review/tran.md#f05)|Giữ|Thu mắt yếu nhất nếu cần cứu|
|[F06 Tái Nối](../review/tran.md#f06)|Rút gọn|Nối cặp gần nhất hợp lệ|
|[F07 Đoạn Mạch](../review/tran.md#f07)|Rút gọn|Kiểm cạnh một lần khi nhả|
|[F08 Giới Tuyến](../review/tran.md#f08)|Giữ|Một chiều đặt cố định|
|[F10 Vạn Tượng Tru Tiên Trận](../review/tran.md#f10)|Rút gọn|Khép theo thứ tự mắt đã đặt|
|[F11 Phược Địa](../review/tran.md#f11)|Giữ|Chỉ trói lần vượt hợp lệ|
|[F13 Sinh Nhãn](../review/tran.md#f13)|Giữ|Thu khi có người thật|
|[F15 Dẫn Mạch](../review/tran.md#f15)|Giữ|Chuyển tối đa phần có thật|
|[F19 Tụ Sinh](../review/tran.md#f19)|Rút gọn|Rút từ mắt gần người cần cứu nhất|
|[F20 Tứ Trụ Táng Thiên Quan](../review/tran.md#f20)|Giữ|Bốn trụ riêng, đủ bốn mới khóa|
|[F21 Phản Chiếu](../review/tran.md#f21)|Giữ|Che mắt đang bị nhắm|
|[F27 Tinh Hà](../review/tran.md#f27)|Giữ|Giao điểm chỉ tính một lần|
|[F29 Thái Sơ Vạn Linh Trận](../review/tran.md#f29)|Giữ|Chia quỹ tổng theo HP thiếu|

## Nội tại

Cột giữa là điều kiện gốc rút từ thẻ. Hai cột cuối là quy tắc và kết quả thử riêng. Số giây tính từ sự kiện đầu. Khi chỉ có một sự kiện thì xét ngay.

|Thẻ|Gốc|Điều kiện thử|Xử lý thử|
|---|---|---|---|
|[P02 Địa Lợi](../review/tran.md#p02)|Địch ở liên tục trong miền 2s cho lần phóng cạnh kế trúng nó trong 2s thêm X. Mất miền xóa đếm.|F01 → F07 trong 6s, cùng đích sau ít nhất 2s|thêm lực một lần|
|[P04 Lưu Đồ](../review/tran.md#p04)|Dời đúng điểm E vừa dự kiến trong bán kính 0,5 cho mắt thêm 1s tuổi một lần.|E → F03 trong 3s|ghi một lần giữ mắt|
|[P07 Hồi Cục](../review/tran.md#p07)|Mắt bị địch phá khi miền đang kín cho chủ khiên X trong 2s. Tự thu không tính.|cạn khiên, đủ ba mắt|che bản thân|
|[P09 Định Biên](../review/tran.md#p09)|Sau lần vượt thật, chỉ xét lại khi ra xa ít nhất 0,5 ô rồi quay về. Lần quay hợp lệ thêm X trên một cạnh đang phát.|F08 → trúng trực tiếp trong 4s, cùng địch|thêm lực một lần|
|[P12 Thiên Cơ](../review/tran.md#p12)|Một cạnh vừa nối lại có địch đứng trên đó cho F07 kế trong 2s thêm X trên cạnh này.|F06 → F07 trong 2s|thêm lực một lần|
|[P14 Huyền Môn](../review/tran.md#p14)|Địch tự đi ngược chiều F08 cho đổi chiều một lần trong 1s khi cạnh còn hiệu lực. Không xóa danh sách đã trúng.|F08 → F03 trong 4s|rút 0,12s chờ lượt sau|
|[P16 Hữu Ích](../review/tran.md#p16)|Hồi thật từ mắt cho lần tích kế của mắt thu gần nhất thêm 40% công trong 3s. Hồi thừa không tính.|F19 → F13 trong 3s|đưa thêm 40 vào quỹ hồi|
|[P18 Mộc Tủy](../review/tran.md#p18)|Mắt thu bị phá chuyển tối đa X quỹ dư sang mắt kề còn sống theo cạnh ngay trước phá. Không sinh thêm quỹ.|F13 → cạn khiên trong 4s|giữ phần chắn dư cho mắt sau|
|[P22 Cân Bằng](../review/tran.md#p22)|Chuyển đầy mắt sát cho mắt đó giảm 25% đòn trực tiếp kế trong 2s. Không nhân qua chuyển lại.|F15 → mất máu trực tiếp trong 2s|giảm 20% cú trực tiếp kế trong 2s|
|[P24 Bế Trận](../review/tran.md#p24)|Giữ miền kín 3s cho F21 kế trong 2s thêm X tại giao hai cạnh, không nhân hai.|F13 → F21 trong 8s, đủ ba mắt ít nhất 3s|che bản thân|
|[P26 Tam Tài](../review/tran.md#p26)|Ba đồng đội khác nhau thực nhận hồi cùng đợt cho chủ khiên X 2s.|F29, ba bạn thực hồi|che bản thân|
|[P28 Ngược Dòng](../review/tran.md#p28)|Một thân rời rồi vào lại miền từ cạnh khác trong 2s chịu X tại lần vào. Di chuyển đỉnh không kích.|F08 → F27 trong 4s, cùng địch|thêm lực một lần|
|[P30 Nhãn Tâm](../review/tran.md#p30)|Khi mất hai mắt do địch trong 1s giữ mắt cuối bằng khiên X 3s. Cả ba mất không phục dựng.|cạn khiên → cạn khiên trong 3s|che bản thân|
