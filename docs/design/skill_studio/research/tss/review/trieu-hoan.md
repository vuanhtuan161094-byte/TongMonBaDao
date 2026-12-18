# Triệu Hoán · 29 thẻ

[TSS07 · Tự chiến và phối hợp](../myth/trieu-hoan.md) · Chỉ hiện **Né** khi xét né thành công. Không mặc định chạy khỏi vùng.

[12 phái](../README.md) · [Luật chung 12 mục](luat.md) · [Đối kháng](doikhang.md)

Một thú, một kiếm linh, một hộ pháp mỗi chủ. Mỗi loại có 25% HP chủ, sống 12s, không hồi sinh. Tầm liên lạc 8 ô, mất liên lạc chỉ tìm đường về. Lệnh đổi nhiệm vụ không đặt lại đồng hồ đánh. Dùng công chủ lúc gọi. Đòn con không có nội tại của chủ, không tạo linh thể. Chủ chết hủy lượt chưa phóng, đạn đã bay giữ chủ gốc, mỗi lần hạ chỉ ghi công một lần. Thiên Xa thay cơ chế mở rộng chắn F29 cũ. Khi tách quỹ bằng F13, xe chỉ mang đúng tổng còn lại rồi chia lại theo tỷ lệ cũ.

- **Săn bầy** · Phân đích theo lượng máu sau các đòn đang bay. Gọi thú về sau khi dọn, không giao thêm lượt đánh khi đổi đích.
- **Boss** · Thu hồi trước đòn quét, dùng kiếm chặn đạn khi có thể, tránh hiến kiếm nếu cần chắn lượt sau.
- **Đấu người** · Địch ép chủ rời neo. Rút linh thể yếu trước rồi cân nhắc giữ cửa hay thu hộ pháp. Không đuổi khi quá tầm.
- **Phép thử** · Kiếm đánh mỗi 1,6s. Đổi lượt đầu sang đỡ thì đòn sớm nhất kế là 3,2s từ triệu, kể cả đỡ hụt.

- **Tiên** · F01 • Có thể chọn thú đi kèm chủ, chỉ bám trong 4 ô thay vì 8 để giảm thời gian gọi về.
- **Thần** · F13 • Có thể dành nửa quỹ che sườn 90° ngay lúc đặt. Hai phần độc lập, F29 chỉ mang phần còn thật.

[E](#e) · [F01](#f01) · [F03](#f03) · [F05](#f05) · [F06](#f06) · [F07](#f07) · [F08](#f08) · [F10](#f10) · [F11](#f11) · [F13](#f13) · [F15](#f15) · [F19](#f19) · [F20](#f20) · [F21](#f21) · [F27](#f27) · [F29](#f29) · [P02](#p02) · [P04](#p04) · [P07](#p07) · [P09](#p09) · [P12](#p12) · [P14](#p14) · [P16](#p16) · [P18](#p18) · [P22](#p22) · [P24](#p24) · [P26](#p26) · [P28](#p28) · [P30](#p30)

<a id="e"></a>

## Điểm Tướng · E

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Đánh thường · Mộc · Đề xuất.|
|02 Học|R1 / R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R1 · 75 / 81,0606 / 87,3737 / 93,6869 / 100<br>R11 · 100 / 107,2727 / 114,8485 / 122,4242 / 130<br>R21 · 130 / 138,4848 / 147,3232 / 156,1616 / 165<br>Chu kỳ 1,25s · 0,4I + 0,6I.|
|04 Kích hoạt và kết thúc|Đánh đơn 5 ô ghi địch ưu tiên 3s. Tiên có thể chỉ định bạn cần hộ thay dấu địch, Thần tách vai cho từng linh thể còn sống.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Cho giữ lệnh hộ qua một E lên địch khác, bỏ dấu E lần đó.|
|07 Chuyên tinh|L75, chọn trước phiên · Ngự Thú · tầm chỉ 4, dấu còn 5s thay 3s.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Theo dõi thời gian đến lượt thật của từng linh thể. Hủy lệnh phụ thuộc linh thể đã mất liên lạc.|
|10 Dấu hiệu|Tách nhịp chuẩn bị và cửa chạm.|
|11 Kiểm tra|Thử tăng tốc vượt sàn 0,25s. Không chồng lượt hoặc đổi kết quả sau cam kết. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f01"></a>

## Triệu Lang · F01

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Mộc · Đề xuất.|
|02 Học|R1 / R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R1 · 52,5 / 56,7424 / 61,1616 / 65,5808 / 70<br>R11 · 70 / 75,0909 / 80,3939 / 85,697 / 91<br>R21 · 91 / 96,9394 / 103,1263 / 109,3131 / 115,5<br>Hồi chiêu 14s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Gọi thú trong 2, tốc chạy 4, cắn tầm 1,5 mỗi 1,4s một X, lần đầu sau đủ chu kỳ. Bị thả diều mất lượt.|
|05 Biến cố|Khi thú tới được sườn đúng mục tiêu đầu, 30% được giữ dấu săn thêm 1s qua lần đổi lệnh đầu, không cấp lượt cắn.|
|06 Thành thạo|L50 · Thú dừng ở sườn trống gần nhất thay cố đi xuyên hàng trước.|
|07 Chuyên tinh|L75, chọn trước phiên · Dạ Lang · thú chạy 5 thay 4, thời gian sống còn 10s.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Theo dõi thời gian đến lượt thật của từng linh thể. Hủy lệnh phụ thuộc linh thể đã mất liên lạc.|
|10 Dấu hiệu|Tuổi linh thể, lệnh, lần đánh tới và độ bền.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f03"></a>

## Quy Quần · F03

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Thủy · Đề xuất.|
|02 Học|R3 / R13 / R23. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R3 · 6,72 / 6,5455 / 6,3636 / 6,1818 / 6<br>R13 · 6 / 5,8982 / 5,7921 / 5,6861 / 5,58<br>R23 · 5,58 / 5,4927 / 5,4018 / 5,3109 / 5,22<br>Hồi chiêu xem dãy CD · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Đặt điểm trong 4, gọi linh thể tới với tốc 5. Không dịch xuyên tường, ngừng đánh khi về.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Cho tách điểm về thành hai bên cách tâm 1 ô, cùng giới hạn đi.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Theo dõi thời gian đến lượt thật của từng linh thể. Hủy lệnh phụ thuộc linh thể đã mất liên lạc.|
|10 Dấu hiệu|Tuổi linh thể, lệnh, lần đánh tới và độ bền.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f05"></a>

## Bảo Linh · F05

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Thổ · Đề xuất.|
|02 Học|R5 / R15 / R25. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R5 · 108,75 / 117,5379 / 126,6919 / 135,846 / 145<br>R15 · 145 / 155,5455 / 166,5303 / 177,5152 / 188,5<br>R25 · 188,5 / 200,803 / 213,6187 / 226,4343 / 239,25<br>Hồi chiêu 10s · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Ra lệnh một linh thể dừng truy 2s, cho nó khiên X trong thời gian đó. Hết khi tự đổi lệnh.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Giữ nguyên lệnh dừng kể cả vỡ khiên, không làm mới thời gian.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|So thời điểm đòn tới với lúc đỡ sẵn sàng. Đòn đến sau khi hết hạn xuyên lớp đỡ này.|
|10 Dấu hiệu|Hiện phần quỹ còn thật và hướng hở.|
|11 Kiểm tra|Đổi nguồn từ trước mặt sang bên hông ngay trước tiếp xúc. Đỡ không được vượt phạm vi ghi trên thẻ. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f06"></a>

## Thế Vai · F06

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Thủy · Đề xuất.|
|02 Học|R9 / R19 / R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R9 · 8,96 / 8,7273 / 8,4848 / 8,2424 / 8<br>R19 · 8 / 7,8642 / 7,7228 / 7,5814 / 7,44<br>R29 · 7,44 / 7,3236 / 7,2024 / 7,0812 / 6,96<br>Hồi chiêu xem dãy CD · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Trong 3s sau mất một linh thể chỉ định con khác giữ chỗ hoặc bám dấu thay. Không nhận kỹ năng hay tầm đánh của con đã mất.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Được kế nhiệm vụ canh cửa khi mất hộ pháp, không kế quỹ chắn.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Theo dõi thời gian đến lượt thật của từng linh thể. Hủy lệnh phụ thuộc linh thể đã mất liên lạc.|
|10 Dấu hiệu|Tuổi linh thể, lệnh, lần đánh tới và độ bền.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f07"></a>

## Giáp Công · F07

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Kim · Đề xuất.|
|02 Học|R7 / R17 / R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R7 · 131,25 / 141,8561 / 152,904 / 163,952 / 175<br>R17 · 175 / 187,7273 / 200,9848 / 214,2424 / 227,5<br>R27 · 227,5 / 242,3485 / 257,8157 / 273,2828 / 288,75<br>Hồi chiêu 7s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Chủ đánh đơn tầm 3 và lệnh thú vòng phía đối diện. Thú chỉ cắn vào lượt kế, bỏ vòng nếu nguy hiểm.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Bỏ lệnh vòng khi đường đi dài hơn 5 ô, chủ vẫn đánh đúng nhịp.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Theo dõi thời gian đến lượt thật của từng linh thể. Hủy lệnh phụ thuộc linh thể đã mất liên lạc.|
|10 Dấu hiệu|Tuổi linh thể, lệnh, lần đánh tới và độ bền.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f08"></a>

## Kiếm Linh · F08

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Kim · Đề xuất.|
|02 Học|R8 / R18 / R28. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R8 · 59,925 / 64,7674 / 69,8116 / 74,8558 / 79,9<br>R18 · 79,9 / 88,3897 / 97,2331 / 106,0766 / 114,92<br>R28 · 114,92 / 124,1206 / 133,7046 / 143,2885 / 152,8725<br>Hồi chiêu 15s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Gọi kiếm trong 2, theo chủ cách tối đa 3, phóng tốc 14 tầm 4 mỗi 1,6s một X. Bẻ góc cắt đường bắn.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Được giữ kiếm ở một bên vai cách 1 ô để mở góc bắn thay bám giữa.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|So điểm dừng với vùng nguy hiểm sắp mở. Không tự phát lệnh chạy khỏi vùng.|
|10 Dấu hiệu|Hiện điểm dừng thực, không báo vượt vật cản.|
|11 Kiểm tra|Dựng vật cản sau khi ngắm. Không xuyên địa hình khi chưa có quyền. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f10"></a>

## Vạn Thú Linh Khế · F10

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Mộc · Đề xuất.|
|02 Học|R10 / R20 / R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R10 · 69,825 / 75,4674 / 81,3449 / 87,2225 / 93,1<br>R20 · 93,1 / 103,4636 / 114,2591 / 125,0545 / 135,85<br>R30 · 135,85 / 144,7167 / 153,9528 / 163,1889 / 172,425<br>Hồi chiêu 25s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Trong 6s phân đích trong 6 theo máu trừ đòn đang bay, thú cắn thêm X mỗi lượt tối đa bốn lượt. Đơn mục tiêu giữ đích nếu còn máu. Nhân một con săn theo máu dự kiến. Tiên cho đổi một lượt cộng X thành lệnh cắn chặn đường chạy. Thần cho chuyển đích sau nhả của chủ nhưng trước khi thú cam kết.|
|05 Biến cố|Thú đổi từ con mồi vừa chết sang địch khác có 30% hiện dấu thủ lĩnh. Thú đi nhanh thêm 40% trong 1s, không đặt lại lượt cắn.|
|06 Thành thạo|L50 loại đích đã đủ sát thương đang bay. L75 nếu không còn con mồi, giữ quyền còn lại chờ hết thời gian chứ không đánh xác.|
|07 Chuyên tinh|L75, chọn trước phiên · Thú Vệ · chỉ ba lần cắn thêm, thú chỉ áp sát địch đang nhắm chủ, tăng tốc chạy thêm 1 ô/s. Bắn vào đồng minh để tách thú.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Bắn vào đồng minh để tách thú. Theo dõi thời gian đến lượt thật của từng linh thể.|
|10 Dấu hiệu|Báo lúc nhả và nhịp chạm. Chỉ hiện «Né» khi thật sự né, giữ nguyên vị trí.|
|11 Kiểm tra|Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f11"></a>

## Đỡ Thay · F11

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Thổ · Đề xuất.|
|02 Học|R9 / R19 / R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R9 · 180 / 194,5455 / 209,697 / 224,8485 / 240<br>R19 · 240 / 257,4545 / 275,6364 / 293,8182 / 312<br>R29 · 312 / 332,3636 / 353,5758 / 374,7879 / 396<br>Hồi chiêu 8s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Đổi lượt kiếm kế thành chặn một đạn trong 2 ô tối đa X suốt 1s. Không gặp đạn vẫn mất lượt.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Bỏ đạn nhỏ dưới 20% X nếu còn thời hạn gạt, vẫn mất lượt khi hụt.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Theo dõi thời gian đến lượt thật của từng linh thể. Hủy lệnh phụ thuộc linh thể đã mất liên lạc.|
|10 Dấu hiệu|Tuổi linh thể, lệnh, lần đánh tới và độ bền.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f13"></a>

## Hộ Pháp · F13

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Thổ · Đề xuất.|
|02 Học|R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R11 · 270 / 291,8182 / 314,5455 / 337,2727 / 360<br>R21 · 360 / 386,1818 / 413,4545 / 440,7273 / 468<br>Hồi chiêu 16s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Đặt hộ pháp trong 4, chắn cung 100° bán kính 2 cho bạn phía sau bằng quỹ X, không tấn công. Đánh lưng hoặc phá thân.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đặt lệch tâm nửa ô để không che góc bắn của chủ, vẫn trong tầm đặt.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|So số thân còn ở trong hình khi trả lực. Từng thân có quyền né tự xét độc lập.|
|10 Dấu hiệu|Đánh dấu hướng và thời điểm khép vùng.|
|11 Kiểm tra|Cho bốn thân cùng ở trong vùng. Không bỏ thân thứ tư, không trả hai lần vì chạm hai mép. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f15"></a>

## Chuyển Diện · F15

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Thủy · Đề xuất.|
|02 Học|R13 / R23. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R13 · 6,72 / 6,5455 / 6,3636 / 6,1818 / 6<br>R23 · 6 / 5,8982 / 5,7921 / 5,6861 / 5,58<br>Hồi chiêu xem dãy CD · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Quay mặt hộ pháp tối đa 120° sau 0,25s. Đánh lạc hướng trước khi quay xong.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chọn quay 60° trong 0,15s thay 120°.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Theo dõi thời gian đến lượt thật của từng linh thể. Hủy lệnh phụ thuộc linh thể đã mất liên lạc.|
|10 Dấu hiệu|Tuổi linh thể, lệnh, lần đánh tới và độ bền.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f19"></a>

## Linh Dẫn · F19

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Mộc · Đề xuất.|
|02 Học|R15 / R25. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R15 · 138,75 / 149,9621 / 161,6414 / 173,3207 / 185<br>R25 · 185 / 198,4545 / 212,4697 / 226,4848 / 240,5<br>Hồi chiêu 10s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Hồi X cho một linh thể trong 6, không chữa quỹ chắn, không tăng tuổi. Ưu tiên con còn hoạt động lâu.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Khi thân sắp hết tuổi cho đổi hồi thành khiên nửa X tới hết tuổi.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Theo dõi thời gian đến lượt thật của từng linh thể. Hủy lệnh phụ thuộc linh thể đã mất liên lạc.|
|10 Dấu hiệu|Tuổi linh thể, lệnh, lần đánh tới và độ bền.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f20"></a>

## Thần Kiếm Linh Hợp Nhất · F20

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Kim · Đề xuất.|
|02 Học|R20 / R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R20 · 97,5 / 105,3788 / 113,5859 / 121,7929 / 130<br>R30 · 130 / 139,4545 / 149,303 / 159,1515 / 169<br>Hồi chiêu 21s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Thu kiếm còn sống, trong 5s tối đa ba E trúng thêm X, không lâu hơn tuổi kiếm còn lại. Không còn lượt độc lập. Tiên thu thực thể và xóa hàng đợi chưa phóng. Thần được trì hoãn thu đến sau phát kế tối đa 0,5s, tuổi kiếm vẫn trôi.|
|05 Biến cố|Khi kiếm đã chặn đạn, 30% một trong ba quyền được đổi thành gạt đạn cho chủ, trần X, thay một nhát cộng. Không sinh kiếm mới.|
|06 Thành thạo|L50 quyền gạt được dành cho đạn mạnh hơn nửa X. L75 có thể bỏ gạt để giữ quyền cuối khi cần kết liễu.|
|07 Chuyên tinh|L75, chọn trước phiên · Nhất Thể · chỉ hai E, mỗi lần thêm 1,3X, mất gạt. Dùng khi kiếm còn sống ngắn, ép chủ rời tầm.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Dùng khi kiếm còn sống ngắn, ép chủ rời tầm. Theo dõi thời gian đến lượt thật của từng linh thể.|
|10 Dấu hiệu|Báo lúc nhả và nhịp chạm. Chỉ hiện «Né» khi thật sự né, giữ nguyên vị trí.|
|11 Kiểm tra|Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f21"></a>

## Hồi Trảo · F21

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Hỏa · Đề xuất.|
|02 Học|R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R21 · 202,5 / 218,8636 / 235,9091 / 252,9545 / 270<br>Hồi chiêu 12s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Chủ đánh quạt 100° tầm 3 hướng về thú đang trở về trong 5. Hụt nếu địch không đuổi.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi quạt sang hướng điểm về nếu thú vừa khuất, không tự trúng.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|So số thân còn ở trong hình khi trả lực. Từng thân có quyền né tự xét độc lập.|
|10 Dấu hiệu|Đánh dấu hướng và thời điểm khép vùng.|
|11 Kiểm tra|Cho bốn thân cùng ở trong vùng. Không bỏ thân thứ tư, không trả hai lần vì chạm hai mép. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f27"></a>

## Hộ Tống · F27

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Thổ · Đề xuất.|
|02 Học|R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R27 · 217,5 / 235,0758 / 253,3838 / 271,6919 / 290<br>Hồi chiêu 16s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Trong 4s một linh thể theo đồng đội trong 6 ở tốc 4, cấp khiên X một lần lúc tới trong 1,5 ô. Mất liên lạc trước tới thì hủy.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chọn hộ tống người ở phía kia điểm tập kết khi người cũ chết trước nhả.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|So thời điểm đòn tới với lúc đỡ sẵn sàng. Đòn đến sau khi hết hạn xuyên lớp đỡ này.|
|10 Dấu hiệu|Hiện phần quỹ còn thật và hướng hở.|
|11 Kiểm tra|Đổi nguồn từ trước mặt sang bên hông ngay trước tiếp xúc. Đỡ không được vượt phạm vi ghi trên thẻ. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f29"></a>

## Cửu Tiêu Thiên Xa · F29

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Chủ động · Thổ · Đề xuất.|
|02 Học|R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R29 · 315 / 340,4545 / 366,9697 / 393,4848 / 420<br>Hồi chiêu 26s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Thần thay thế Đại Thiên Cơ. Chọn hộ pháp còn sống trong 6 làm xe, thu mặt chắn trong 2s. Báo 0,5s rồi xe lao 8 ô tốc 10, dải rộng 2. Mỗi thân chịu X toàn chuyến, thử xô ngang 1 ô một lần. Điểm cuối dựng chắn từ quỹ còn thật khi hết chuyến, trong tầm liên lạc mới hoạt động. Gặp tường rút ngắn cả hai đường. Mất thân hủy phần chưa đi.|
|05 Biến cố|Khi còn cả thú và hộ pháp, 30% thiên mã mở đường trở về sau 0,5s. Chuyển 35% X từ chuyến đi sang chuyến về, lượt về bám đúng đường cũ. Từng lượt xe xét né riêng, không buộc nạn nhân di chuyển.|
|06 Thành thạo|L50 lái lệch tối đa 20° trước xuất phát. L75 được chọn dừng sớm ở cạnh đồng minh để đón đạn, mất lượt về. L100 bảo toàn đồng hồ đánh của thú dù có thiên mã. Xe kết ở đầu đường nếu quay về.|
|07 Chuyên tinh|L75, chọn trước phiên · Ngự Liễn · đi 5 ô, rộng 3, bỏ lượt về và xô, chuyển 40% X thành quỹ chắn tạm 2s cho xe. Dụ xe va địa hình để giảm số thân.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Dụ xe va địa hình để giảm số thân. Theo dõi thời gian đến lượt thật của từng linh thể.|
|10 Dấu hiệu|Vạch tim bánh xe, điểm dừng và mũi tên hồi trình. Hủy mũi tên khi xe bị phá.|
|11 Kiểm tra|Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Thay Đại Thiên Cơ Hộ Pháp trong bản đề xuất. Chờ duyệt. Không kích hoạt trong game.|

<a id="p02"></a>

## Ngửi Dấu · P02

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Mộc · Đề xuất.|
|02 Học|R2 / R12 / R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R2 · 6,72 / 6,5455 / 6,3636 / 6,1818 / 6<br>R12 · 6 / 5,8982 / 5,7921 / 5,6861 / 5,58<br>R22 · 5,58 / 5,4927 / 5,4018 / 5,3109 / 5,22<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Thú nhận dấu mới xa hơn 3 ô được 30% tốc chạy 1s. Lặp cùng đích không tính.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Bỏ tăng tốc nếu vừa vào tầm, giữ tới lần bám tiếp trong 1s.|
|07 Chuyên tinh|L75, chọn trước phiên · Truy Dấu · chỉ kích từ cách trên 5 ô, giữ tốc chạy thêm 1s.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Không có tầm niệm riêng. Giữ đúng thế hệ nguồn, đổi đích trước lúc tiêu để cắt liên kết.|
|10 Dấu hiệu|Hiện hạn trên đúng thân đang giữ dấu.|
|11 Kiểm tra|Cho đích chết rồi tái sinh cùng mã trước lúc nhận. Không mang quyền cũ sang đời mới. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p04"></a>

## Song Liệp · P04

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Kim · Đề xuất.|
|02 Học|R4 / R14 / R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R4 · 41,25 / 44,5833 / 48,0556 / 51,5278 / 55<br>R14 · 55 / 59 / 63,1667 / 67,3333 / 71,5<br>R24 · 71,5 / 76,1667 / 81,0278 / 85,8889 / 90,75<br>Hồi nội 4s · tự động.|
|04 Kích hoạt và kết thúc|Chủ và thú đánh cùng địch từ hai hướng chênh ≥120° trong 1s thêm X tại lần sau, không đếm chính phần thêm.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chấp nhận góc 100° với 70% X nếu đứng sát vật cản.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Không có tầm niệm riêng. Hủy lệnh phụ thuộc linh thể đã mất liên lạc.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p07"></a>

## Định Chủ · P07

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Thổ · Đề xuất.|
|02 Học|R7 / R17 / R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R7 · 71,25 / 77,0076 / 83,0051 / 89,0025 / 95<br>R17 · 95 / 101,9091 / 109,1061 / 116,303 / 123,5<br>R27 · 123,5 / 131,5606 / 139,9571 / 148,3535 / 156,75<br>Hồi nội 8s · tự động.|
|04 Kích hoạt và kết thúc|Linh thể về đến điểm F03 đầu tiên cho chủ khiên X 2s nếu chủ cách điểm dưới 2.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Cho thú về sau nhận nửa khiên nếu chủ đã đầy khiên, trừ phần chia từ chủ.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p09"></a>

## Hợp Âm · P09

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Thủy · Đề xuất.|
|02 Học|R9 / R19 / R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R9 · 48,75 / 52,6894 / 56,7929 / 60,8965 / 65<br>R19 · 65 / 69,7273 / 74,6515 / 79,5758 / 84,5<br>R29 · 84,5 / 90,0152 / 95,7601 / 101,5051 / 107,25<br>Hồi nội 5s · tự động.|
|04 Kích hoạt và kết thúc|E chủ trúng trong 0,6s sau kiếm trên cùng đích thêm X. Đòn chủ đi trước không tính.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Cho quyền qua một lần chủ né tại chỗ, giữ hạn thật.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Không có tầm niệm riêng. Giữ đúng thế hệ nguồn, đổi đích trước lúc tiêu để cắt liên kết.|
|10 Dấu hiệu|Hiện hạn trên đúng thân đang giữ dấu.|
|11 Kiểm tra|Cho đích chết rồi tái sinh cùng mã trước lúc nhận. Không mang quyền cũ sang đời mới. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p12"></a>

## Dư Kiếm · P12

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Kim · Đề xuất.|
|02 Học|R12 / R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R12 · 56,25 / 60,7955 / 65,5303 / 70,2652 / 75<br>R22 · 75 / 80,4545 / 86,1364 / 91,8182 / 97,5<br>Hồi nội 5s · tự động.|
|04 Kích hoạt và kết thúc|Kiếm chặn thật mở E kế trong 2s thêm X lên nguồn đạn. Không trả lượt kiếm.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chuyển lực thưởng sang cú đánh chủ F07 nếu nguồn đạn áp sát.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p14"></a>

## Cơ Quan · P14

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Thổ · Đề xuất.|
|02 Học|R14 / R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|U · R14 · 0,6 / 0,6364 / 0,6742 / 0,7121 / 0,75<br>R24 · 0,75 / 0,7864 / 0,8242 / 0,8621 / 0,9<br>Hồi nội 0s · tự động.|
|04 Kích hoạt và kết thúc|Trừ độ bền đúng phần chặn thật. Khi quỹ lần đầu xuống dưới nửa báo chủ và cho phép rút mặt chắn trong 1s đổi lấy giảm 30% lực đánh vào thân trong 1s, không hồi bền.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Có thể rút mặt chắn sớm ở ngưỡng 60%, thời gian che thân giảm một nửa.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p16"></a>

## Tái Hợp · P16

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Mộc · Đề xuất.|
|02 Học|R16 / R26. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R16 · 63,75 / 68,9015 / 74,2677 / 79,6338 / 85<br>R26 · 85 / 91,1818 / 97,6212 / 104,0606 / 110,5<br>Hồi nội 7s · tự động.|
|04 Kích hoạt và kết thúc|Linh thể tự tìm về sau mất liên lạc được hồi X một lần mỗi đời. Không phục hồi khi hết tuổi.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Ưu tiên hồi khi về được sau khi bị đẩy khỏi liên lạc, không tự kích bằng đổi lệnh.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Không có tầm niệm riêng. So phần thiếu thật trước khi tiêu, ép hồi thừa bằng đổi đích.|
|10 Dấu hiệu|Tách lượng hồi hữu ích và phần bị mất.|
|11 Kiểm tra|Thử đầy máu và cùng khung tử vong. Không tự hồi sinh. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p18"></a>

## Dẫn Bầy · P18

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Thủy · Đề xuất.|
|02 Học|R18 / R28. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R18 · 7,84 / 7,6364 / 7,4242 / 7,2121 / 7<br>R28 · 7 / 6,8812 / 6,7575 / 6,6337 / 6,51<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Thú góp hạ đích có dấu cho phép chuyển dấu một lần tới địch cách xác 2 ô còn đúng hạn cũ.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Cho chuyển dấu vào địch đã bị chủ đánh khi có nhiều thân cạnh xác.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Không có tầm niệm riêng. Giữ đúng thế hệ nguồn, đổi đích trước lúc tiêu để cắt liên kết.|
|10 Dấu hiệu|Hiện hạn trên đúng thân đang giữ dấu.|
|11 Kiểm tra|Cho đích chết rồi tái sinh cùng mã trước lúc nhận. Không mang quyền cũ sang đời mới. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p22"></a>

## Hộ Ấn · P22

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Thổ · Đề xuất.|
|02 Học|R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R22 · 90 / 97,2727 / 104,8485 / 112,4242 / 120<br>Hồi nội 8s · tự động.|
|04 Kích hoạt và kết thúc|Khiên F05 hết do địch đánh vỡ che chủ X trong 1,5s nếu trong 3 ô. Tự hủy không cấp.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chuyển che sang người đang được hộ tống trong 2 ô nếu chủ an toàn.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p24"></a>

## Thú Tâm · P24

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Hỏa · Đề xuất.|
|02 Học|R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R24 · 86,25 / 93,2197 / 100,4798 / 107,7399 / 115<br>Hồi nội 8s · tự động.|
|04 Kích hoạt và kết thúc|Thú trúng từ sau khi chủ đang bị chính đích đó nhắm thêm X, không thêm lượt.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi lực cắn thêm lấy chậm 20% trong 1s để cứu chủ.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Không có tầm niệm riêng. Giữ đúng thế hệ nguồn, đổi đích trước lúc tiêu để cắt liên kết.|
|10 Dấu hiệu|Hiện hạn trên đúng thân đang giữ dấu.|
|11 Kiểm tra|Cho đích chết rồi tái sinh cùng mã trước lúc nhận. Không mang quyền cũ sang đời mới. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p26"></a>

## Hồi Linh · P26

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Mộc · Đề xuất.|
|02 Học|R26. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R26 · 108,75 / 117,5379 / 126,6919 / 135,846 / 145<br>Hồi nội 10s · tự động.|
|04 Kích hoạt và kết thúc|Kiếm hết tuổi tự nhiên hồi X cho chủ nếu kiếm đã phóng trúng. Thu kiếm sớm mất quyền.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Nếu kiếm chỉ chặn thành công mà chưa bắn thì hồi nửa X khi hết tuổi.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Không có tầm niệm riêng. So phần thiếu thật trước khi tiêu, ép hồi thừa bằng đổi đích.|
|10 Dấu hiệu|Tách lượng hồi hữu ích và phần bị mất.|
|11 Kiểm tra|Thử đầy máu và cùng khung tử vong. Không tự hồi sinh. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p28"></a>

## Cự Môn · P28

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Thổ · Đề xuất.|
|02 Học|R28. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R28 · 97,5 / 105,3788 / 113,5859 / 121,7929 / 130<br>Hồi nội 9s · tự động.|
|04 Kích hoạt và kết thúc|Hộ pháp thật sự chặn đòn cho hai người khác nhau trong 2s hồi X cho thân hộ pháp. Quỹ không tăng.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Cho giữ nửa hồi tới lần trúng vào thân trong 1s nếu hiện đã đầy.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p30"></a>

## Vạn Linh Đồng Quy · P30

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Kim · Đề xuất.|
|02 Học|R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R30 · 138,75 / 149,9621 / 161,6414 / 173,3207 / 185<br>Hồi nội 15s · tự động.|
|04 Kích hoạt và kết thúc|Thú và kiếm cùng trúng một địch trong 2s khi hộ pháp còn sống mở E chủ kế trên địch đó thêm X trong 3s. Không triệu hồi lại.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Khi mất một linh thể sau lúc đủ điều kiện, giữ quyền đã sinh nhưng không cấp lại.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Chủ giữ công trạng. Lệnh mới giữ nguyên lịch của linh thể, không sinh lượt miễn phí.|
|09 AI và khắc chế|Không có tầm niệm riêng. So phần thiếu thật trước khi tiêu, ép hồi thừa bằng đổi đích.|
|10 Dấu hiệu|Tách lượng hồi hữu ích và phần bị mất.|
|11 Kiểm tra|Thử đầy máu và cùng khung tử vong. Không tự hồi sinh. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|
