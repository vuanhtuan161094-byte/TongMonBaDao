# Chú Tu · Tự chiến

[12 phái](README.md) · [Thẻ 12 mục](../review/chu.md)

## Đòn thường và chủ động

|Thẻ|Xử lý|Quyết định khi tới lượt|
|---|---|---|
|[E Vấn Danh](../review/chu.md#e)|Giữ|Nhớ nguồn đánh gần nhất|
|[F01 Trưng Linh](../review/chu.md#f01)|Giữ|Một lần chi ghi một khoản|
|[F03 Tương Tùy](../review/chu.md#f03)|Giữ|Theo người trong khế khi thiếu tầm|
|[F05 Giải Khế](../review/chu.md#f05)|Giữ|Đóng khế nếu bên đỡ chạm sàn|
|[F06 Hoán Vị](../review/chu.md#f06)|Rút gọn|Đổi người đỡ sang thân có dư an toàn lớn nhất|
|[F07 Tổn Chú](../review/chu.md#f07)|Giữ|Tiêu một khoản cho một lần kéo niệm|
|[F08 Thính Chú](../review/chu.md#f08)|Giữ|Chỉ nghe lần niệm đầu|
|[F10 Vạn Hồn Phệ Linh](../review/chu.md#f10)|Rút gọn|Chia theo phần thiếu khi nhả, không đổi tên mỗi kỳ|
|[F11 Trầm Ngôn](../review/chu.md#f11)|Rút gọn|Chỉ hoàn khi niệm đủ|
|[F13 Đồng Mệnh](../review/chu.md#f13)|Giữ|Một cặp, một quỹ hộ|
|[F15 Phân Thương](../review/chu.md#f15)|Giữ|Áp sàn sống trước khi chia|
|[F19 Tuyệt Tức Chú](../review/chu.md#f19)|Giữ|Ưu tiên người đã bị yểm|
|[F20 Cửu U Trấn Hồn Đại Chú](../review/chu.md#f20)|Rút gọn|Đóng sổ đủ tuổi một lần|
|[F21 Câm Phong](../review/chu.md#f21)|Giữ|Một vùng, mỗi thân một lần nhả|
|[F27 Tịnh Khế](../review/chu.md#f27)|Giữ|Tẩy người nhận chia thật|
|[F29 Thái Thượng Hộ Mệnh Chú](../review/chu.md#f29)|Giữ|Phân khiên theo máu thiếu|

## Nội tại

Cột giữa là điều kiện gốc rút từ thẻ. Hai cột cuối là quy tắc và kết quả thử riêng. Số giây tính từ sự kiện đầu. Khi chỉ có một sự kiện thì xét ngay.

|Thẻ|Gốc|Điều kiện thử|Xử lý thử|
|---|---|---|---|
|[P02 Dư Âm](../review/chu.md#p02)|Chạm E đúng nguồn vừa ghi trước hạn cộng X và xóa ghi. Không tự tạo thêm lượt.|mất máu trực tiếp → E trong 3s, cùng địch|thêm lực một lần|
|[P04 Minh Sổ](../review/chu.md#p04)|Một khoản cho mỗi lần chi. Nếu một chi trả nhiều thành phần cho E kế trong 2s thêm 25% công một lần, không cộng khoản.|F07, đã ghi khoản|gửi lực vào lần đánh kế trong 3s|
|[P07 Phản Yểm](../review/chu.md#p07)|Trả bản sao dị trạng được phép đầu tiên về nguồn địch trong 5 với nửa thời gian. Bản gốc vẫn còn, cấm phản tiếp.|mất máu trực tiếp, đang chậm|trả chậm nửa thời gian|
|[P09 Mảnh Khế](../review/chu.md#p09)|Khế địch đứt do vượt tầm cho chủ khiên X 2s. Tự đóng không thưởng.|khế tự hết|che bản thân|
|[P12 Đồng Tâm](../review/chu.md#p12)|Người đỡ dưới nửa máu sau chia nhận hồi X nếu còn sống. Không tính đòn trực tiếp mới.|nhận chia, HP dưới nửa|hồi bản thân|
|[P14 Tri Mệnh](../review/chu.md#p14)|Đóng khế khi phần chia bị giới hạn bởi ngưỡng máu người đỡ. Cho người đỡ 20% tốc chạy 1s, không tái chia.|chia chạm sàn|giảm 20% cú trực tiếp kế trong 2s|
|[P16 Tiết Linh](../review/chu.md#p16)|Tiêu khoản thứ ba trong cùng khế cho F11 kế trong 3s rút 0,2s duy trì. Không rút niệm.|F10 → F11 trong 3s|rút 0,12s chờ lượt sau|
|[P18 Hồi Đáp](../review/chu.md#p18)|Nếu F11 bị ngắt bởi chính địch đang yểm, E kế lên nó trong 3s thêm X.|mất máu trực tiếp → E trong 3s, cùng địch|thêm lực một lần|
|[P22 Cố Kết](../review/chu.md#p22)|Hai đầu cùng đứng trong 2 ô suốt 2s tăng hạn khế hộ 1s một lần, giữ quỹ cũ.|F13 → F15 trong 4s|giữ khế thêm 1s|
|[P24 Sám Ngôn](../review/chu.md#p24)|Địch bị F19 ngắt thật hồi X cho người được bảo vệ còn sống trong 5 ô.|F19, Boss có cửa phá|hồi người thiếu máu|
|[P26 Tán Ấn](../review/chu.md#p26)|Tẩy khế địch khi có khoản để lại X trên lần E chính trong 2s vào đúng thân đó, không trả khoản.|F20 → E trong 2s, cùng địch|thêm lực một lần|
|[P28 Lặng Thinh](../review/chu.md#p28)|Khế địch hết tự nhiên không có chi rút 2s hồi F01 còn lại. Không tự ép địch hao.|khế tự hết, chưa có khoản|rút 1s hồi F01|
|[P30 Thế Nguyện](../review/chu.md#p30)|Chia cạn quỹ khi cả hai còn sống cho người đỡ khiên X 2s. Không tính đóng bằng F29.|F15 → cạn khiên trong 3s|che bản thân|
