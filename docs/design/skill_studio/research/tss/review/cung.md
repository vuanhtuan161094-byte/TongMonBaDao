# Cung Tu · 29 thẻ

[TSS07 · Tự chiến và phối hợp](../myth/cung.md) · Chỉ hiện **Né** khi xét né thành công. Không mặc định chạy khỏi vùng.

[12 phái](../README.md) · [Luật chung 12 mục](luat.md) · [Đối kháng](doikhang.md)

Tên thường tốc 14 ô/s, rộng 0,4, dừng ở vật cản hoặc thân đầu trừ khi ghi xuyên. Dấu săn giữ 5s trên một địch, điểm rơi giữ 4s tại đất. Đổi hướng sau nhả không bẻ tên. Gồng trước cam kết cộng thời gian thực vào hành động. 

- **Săn bầy** · Dùng dấu rơi dự báo, phủ lối thoát. Nếu đội đã gom chắc, giữ dải hẹp. Cần dấu đơn thì đánh trước khi bầy nhập.
- **Boss** · Ngắm lúc Boss đứng hồi. Chọn tên nhanh nếu thời gian còn lại thấp hơn thời gian kéo cộng thời gian bay.
- **Đấu người** · Đối thủ đổi hướng khi thấy kéo. Hạ dây lấy góc an toàn, không tự sửa hướng tên trên không.
- **Phép thử** · Tên bay 7 ô tốc 14 cần 0,5s. Mục tiêu rời sau 0,4s kể từ nhả thì đường cũ hụt nếu đã ra khỏi bề rộng.

- **Tiên** · F07 • Được giảm tầm về 6 để tăng tốc tên lên 22, đổi trước nhả.
- **Thần** · F10 • Có thể giảm 1 ô tầm để rút 0,3s kéo cần thiết cho mức xuyên tối đa.

[E](#e) · [F01](#f01) · [F03](#f03) · [F05](#f05) · [F06](#f06) · [F07](#f07) · [F08](#f08) · [F10](#f10) · [F11](#f11) · [F13](#f13) · [F15](#f15) · [F19](#f19) · [F20](#f20) · [F21](#f21) · [F27](#f27) · [F29](#f29) · [P02](#p02) · [P04](#p04) · [P07](#p07) · [P09](#p09) · [P12](#p12) · [P14](#p14) · [P16](#p16) · [P18](#p18) · [P22](#p22) · [P24](#p24) · [P26](#p26) · [P28](#p28) · [P30](#p30)

<a id="e"></a>

## Truy Vũ · E

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Đánh thường · Kim · Đề xuất.|
|02 Học|R1 / R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R1 · 94,05 / 101,65 / 109,5667 / 117,4833 / 125,4<br>R11 · 125,4 / 139,3733 / 153,9289 / 168,4844 / 183,04<br>R21 · 183,04 / 194,1067 / 205,6344 / 217,1622 / 228,69<br>Chu kỳ 1,25s · 0,4I + 0,6I.|
|04 Kích hoạt và kết thúc|Tên đơn tầm 6. Tiên kéo thêm 0,2s được thêm 2 ô, Thần chọn xuyên nửa lực trên mọi thân hoặc đủ lực thân đầu.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Nhả sớm khi góc sắp khuất, không nhận tầm kéo thêm.|
|07 Chuyên tinh|L75, chọn trước phiên · Nhạn Ảnh · tầm còn 5, tốc tên 19, không xuyên.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Tính thời gian tên tới trước khi kéo. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Tách nhịp chuẩn bị và cửa chạm.|
|11 Kiểm tra|Thử tăng tốc vượt sàn 0,25s. Không chồng lượt hoặc đổi kết quả sau cam kết. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f01"></a>

## Liệp Ấn · F01

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Mộc · Đề xuất.|
|02 Học|R1 / R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R1 · 108,75 / 117,5379 / 126,6919 / 135,846 / 145<br>R11 · 145 / 155,5455 / 166,5303 / 177,5152 / 188,5<br>R21 · 188,5 / 200,803 / 213,6187 / 226,4343 / 239,25<br>Hồi chiêu 6s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Bắn 7 ô, đánh dấu nếu lúc trúng không có đồng bọn địch trong 2 ô. Có đồng bọn ở gần khi chạm thì không gắn dấu.|
|05 Biến cố|Chạm đúng địch cô lập ở hơn 5 ô, 25% rụng lông vũ tại chân nó 2s, chủ đi qua được rút 0,15s niệm F07 kế trong 2s.|
|06 Thành thạo|L50 · Khi có địch khác rời vòng trước chạm, lấy khoảng cách lúc chạm để mở dấu.|
|07 Chuyên tinh|L75, chọn trước phiên · Bạch Ưng · khoảng cách cô lập 3 thay 2, dấu tồn tại 7s thay 5.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Tính thời gian tên tới trước khi kéo. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Độ kéo, điểm chạm dự kiến và dấu săn.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f03"></a>

## Tà Bộ · F03

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Thủy · Đề xuất.|
|02 Học|R3 / R13 / R23. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R3 · 6,72 / 6,5455 / 6,3636 / 6,1818 / 6<br>R13 · 6 / 5,8982 / 5,7921 / 5,6861 / 5,58<br>R23 · 5,58 / 5,4927 / 5,4018 / 5,3109 / 5,22<br>Hồi chiêu xem dãy CD · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Bước chéo 2 ô ra góc có đường bắn. Bỏ nếu mở góc cho địch nguy hiểm hơn.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Lướt ngang thay chéo nếu vẫn giữ được góc bắn, chỉ đi 1,5 ô.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|So điểm dừng với vùng nguy hiểm sắp mở. Không tự phát lệnh chạy khỏi vùng.|
|10 Dấu hiệu|Hiện điểm dừng thực, không báo vượt vật cản.|
|11 Kiểm tra|Dựng vật cản sau khi ngắm. Không xuyên địa hình khi chưa có quyền. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f05"></a>

## Chiết Tiễn · F05

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Kim · Đề xuất.|
|02 Học|R5 / R15 / R25. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R5 · 116,25 / 125,6439 / 135,4293 / 145,2146 / 155<br>R15 · 155 / 166,2727 / 178,0152 / 189,7576 / 201,5<br>R25 · 201,5 / 214,6515 / 228,351 / 242,0505 / 255,75<br>Hồi chiêu 9s · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Gạt một đạn được phép trong 1 ô quanh thân suốt 0,7s tối đa X rồi lùi 1 ô nếu trống.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi bước lùi sau gạt lấy đứng yên giữ điểm ngắm.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|So thời điểm đòn tới với lúc đỡ sẵn sàng. Đòn đến sau khi hết hạn xuyên lớp đỡ này.|
|10 Dấu hiệu|Hiện phần quỹ còn thật và hướng hở.|
|11 Kiểm tra|Đổi nguồn từ trước mặt sang bên hông ngay trước tiếp xúc. Đỡ không được vượt phạm vi ghi trên thẻ. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f06"></a>

## Hạ Huyền · F06

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Mộc · Đề xuất.|
|02 Học|R6 / R16 / R26. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R6 · 7,84 / 7,6364 / 7,4242 / 7,2121 / 7<br>R16 · 7 / 6,8812 / 6,7575 / 6,6337 / 6,51<br>R26 · 6,51 / 6,4082 / 6,3021 / 6,1961 / 6,09<br>Hồi chiêu xem dãy CD · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Bỏ phát đang kéo trước thả để bước ngay 1 ô. Không hoàn tên đã bay, không đặt lại E.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Bỏ bước của F06, cúi tại chỗ và giữ 0,15s sức kéo trong 1s.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Tính thời gian tên tới trước khi kéo. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Độ kéo, điểm chạm dự kiến và dấu săn.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f07"></a>

## Đón Gió · F07

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Thủy · Đề xuất.|
|02 Học|R7 / R17 / R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R7 · 206,25 / 222,9167 / 240,2778 / 257,6389 / 275<br>R17 · 275 / 305,4 / 337,0667 / 368,7333 / 400,4<br>R27 · 400,4 / 421,2533 / 442,9756 / 464,6978 / 486,42<br>Hồi chiêu 7s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Bắn 9 ô tốc 18 theo vận tốc thấy trong 0,3s vừa qua. Nếu tên đi chệch thì trượt, không kích nội tại né.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Dùng vận tốc 0,15s cuối thay 0,3s khi đối thủ vừa quay.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Tính thời gian tên tới trước khi kéo. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Độ kéo, điểm chạm dự kiến và dấu săn.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f08"></a>

## Thám Lộ · F08

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Mộc · Đề xuất.|
|02 Học|R8 / R18 / R28. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R8 · 101,25 / 109,4318 / 117,9545 / 126,4773 / 135<br>R18 · 135 / 144,8182 / 155,0455 / 165,2727 / 175,5<br>R28 · 175,5 / 186,9545 / 198,8864 / 210,8182 / 222,75<br>Hồi chiêu 6s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Tên tầm 8 ghi điểm chạm tường 3s để tránh lặp góc bị chắn. Trúng thân trả X, không nhìn xuyên.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Ghi mép vật cản gần đường đích nhất để chọn phía bước.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Tính thời gian tên tới trước khi kéo. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Độ kéo, điểm chạm dự kiến và dấu săn.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f10"></a>

## Nhất Tiễn Phá Tinh · F10

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Kim · Đề xuất.|
|02 Học|R10 / R20 / R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R10 · 349,3125 / 377,5398 / 406,9432 / 436,3466 / 465,75<br>R20 · 465,75 / 516,2155 / 568,7836 / 621,3518 / 673,92<br>R30 · 673,92 / 701,7055 / 730,6486 / 759,5918 / 788,535<br>Hồi chiêu 24s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Tầm 8, kéo thêm tối đa 1s cộng tuyến tính 3 ô và 25 điểm % xuyên phòng thủ. Một thân, ngắt khi tụ mất phát. Nhân vòng nằm trên mặt đất. Tiên cho đặt tinh điểm ngắn hơn tầm cuối 1 ô. Thần có thể bỏ vòng để giữ 0,25s sức kéo cho E kế trong 2s.|
|05 Biến cố|Kéo từ 0,7s có 25% sinh tinh điểm tại điểm ngắm. Tên hụt thân đích nhưng chạm điểm được vỡ thành vòng 1 ô trả 40% X, chỉ khi chưa đánh thân nào.|
|06 Thành thạo|L50 tinh điểm được báo cả hai bên khi khóa hướng. L75 có thể giải trừ trước thả để ưu tiên phát nhanh, mất quyền vỡ.|
|07 Chuyên tinh|L75, chọn trước phiên · Đục Thành · mất tinh điểm và 2 ô tầm, đổi lấy xuyên thân đầu với 35% X lên thân thứ hai thẳng hàng. Chắn bằng vật cản thật.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Chắn bằng vật cản thật. Tính thời gian tên tới trước khi kéo.|
|10 Dấu hiệu|Báo lúc nhả và nhịp chạm. Chỉ hiện «Né» khi thật sự né, giữ nguyên vị trí.|
|11 Kiểm tra|Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f11"></a>

## Phân Vũ · F11

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Thủy · Đề xuất.|
|02 Học|R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R11 · 153,75 / 166,1742 / 179,1162 / 192,0581 / 205<br>R21 · 205 / 219,9091 / 235,4394 / 250,9697 / 266,5<br>Hồi chiêu 9s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Tên 7 ô chạm dấu săn tách hai tia ±35° dài 3, mỗi tia nửa X, loại thân đầu. Không dấu chỉ trả X.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chuyển hai tia sang cùng phía trống, hai tia phụ không đánh cùng thân.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Tính thời gian tên tới trước khi kéo. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Độ kéo, điểm chạm dự kiến và dấu săn.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f13"></a>

## Lạc Tinh · F13

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Thổ · Đề xuất.|
|02 Học|R9 / R19 / R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R9 · 127,5 / 137,803 / 148,5354 / 159,2677 / 170<br>R19 · 170 / 182,3636 / 195,2424 / 208,1212 / 221<br>R29 · 221 / 235,4242 / 250,4495 / 265,4747 / 280,5<br>Hồi chiêu 8s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Đặt điểm trong 7, sau 0,6s rơi X bán kính 2 tại đó. Đặt trước hướng tiến.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Có thể khóa điểm cũ 0,25s muộn hơn và lùi lịch rơi tương ứng.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|So số thân còn ở trong hình khi trả lực. Từng thân có quyền né tự xét độc lập.|
|10 Dấu hiệu|Đánh dấu hướng và thời điểm khép vùng.|
|11 Kiểm tra|Cho bốn thân cùng ở trong vùng. Không bỏ thân thứ tư, không trả hai lần vì chạm hai mép. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f15"></a>

## Hoành Vũ · F15

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Kim · Đề xuất.|
|02 Học|R15 / R25. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R15 · 101,25 / 109,4318 / 117,9545 / 126,4773 / 135<br>R25 · 135 / 144,8182 / 155,0455 / 165,2727 / 175,5<br>Hồi chiêu 10s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Năm tia trải 70° tầm 6, mỗi thân nhận tối đa hai tia X. Lùi xa làm thưa.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Thu quạt còn 45° khi đối thủ đi qua khe hẹp.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|So điểm dừng với vùng nguy hiểm sắp mở. Không tự phát lệnh chạy khỏi vùng.|
|10 Dấu hiệu|Hiện điểm dừng thực, không báo vượt vật cản.|
|11 Kiểm tra|Dựng vật cản sau khi ngắm. Không xuyên địa hình khi chưa có quyền. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f19"></a>

## Tước Dực · F19

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Kim · Đề xuất.|
|02 Học|R13 / R23. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R13 · 176,25 / 190,4924 / 205,3283 / 220,1641 / 235<br>R23 · 235 / 252,0909 / 269,8939 / 287,697 / 305,5<br>Hồi chiêu 11s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Tên tầm 7 chạm đích đang lao làm chậm 30% sau khi kết thúc lao 1,5s. Không ngắt lệnh đã cam kết.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Nếu đích ngừng lao trước chạm cho bỏ chậm đổi lại 0,15s hồi thân.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Chỉ dùng nếu kịp trước lần giải quyết. Tự tẩy nếu đủ điều kiện.|
|10 Dấu hiệu|Báo rõ thành công, quá hạn hoặc bị miễn.|
|11 Kiểm tra|Đặt sự kiện đúng hạn và sát hai phía hạn. Không ngắt đòn đã nhả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f20"></a>

## Tam Hành Phá Không · F20

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Kim · Đề xuất.|
|02 Học|R20 / R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R20 · 135 / 145,9091 / 157,2727 / 168,6364 / 180<br>R30 · 180 / 193,0909 / 206,7273 / 220,3636 / 234<br>Hồi chiêu 22s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Ba tuyến xuyên dài 9 rộng 0,6 giao tại điểm cách 5, nhả cách 0,25s. Mỗi tuyến X, xét từng lần chạm tại nút giao. Tiên ba đường giao cố định. Thần tuyến ba được xoay 25° quanh điểm giao trước nhả nếu đích vừa đổi hướng.|
|05 Biến cố|Đường đầu trúng đúng dấu săn có 35% đổi đường ba thành tia từ giao điểm ra sau hướng chạy cuối cùng. Vẫn chỉ ba tia.|
|06 Thành thạo|L50 được đặt điểm giao gần hơn 1 ô. L75 có thể bỏ tia ba để tự lùi sau tia hai, lùi không cấp né.|
|07 Chuyên tinh|L75, chọn trước phiên · Xuyên Nhật · ba tia song song cách 1 ô, mỗi thân chỉ nhận tối đa hai tia. Đổi khả năng dồn lấy quét hàng.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Đổi khả năng dồn lấy quét hàng. Tính thời gian tên tới trước khi kéo.|
|10 Dấu hiệu|Báo lúc nhả và nhịp chạm. Chỉ hiện «Né» khi thật sự né, giữ nguyên vị trí.|
|11 Kiểm tra|Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f21"></a>

## Phần Thảo · F21

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Hỏa · Đề xuất.|
|02 Học|R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R21 · 75 / 81,0606 / 87,3737 / 93,6869 / 100<br>Hồi chiêu 14s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Tên đất tầm 6 tạo vùng bán kính 2,5 trong 3s, mỗi giây X. Dùng chặn ngõ, không truy đuổi.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi vùng tròn lấy dải 5×2 giữ đường rút.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|So số thân còn ở trong hình khi trả lực. Từng thân có quyền né tự xét độc lập.|
|10 Dấu hiệu|Đánh dấu hướng và thời điểm khép vùng.|
|11 Kiểm tra|Cho bốn thân cùng ở trong vùng. Không bỏ thân thứ tư, không trả hai lần vì chạm hai mép. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f27"></a>

## Lưu Tinh · F27

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Kim · Đề xuất.|
|02 Học|R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R27 · 258,75 / 279,6591 / 301,4394 / 323,2197 / 345<br>Hồi chiêu 16s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Hai phát X tầm 8 cách 0,5s, phát sau cần chủ đứng yên và tái ngắm được. Ép di chuyển cắt đôi.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Dừng trước phát hai để đặt dấu chân an toàn, không trả lực còn lại.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Tính thời gian tên tới trước khi kéo. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Độ kéo, điểm chạm dự kiến và dấu săn.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f29"></a>

## Thiên Vũ Phúc Thiên · F29

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Chủ động · Thủy · Đề xuất.|
|02 Học|R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R29 · 116,25 / 125,6439 / 135,4293 / 145,2146 / 155<br>Hồi chiêu 27s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Bốn dải 5×2 tiến mỗi 0,45s một ô từ điểm trong 7, mỗi dải X. Đi ngược chiều để rời nhanh. Thần chọn trước trải dọc hoặc tách đôi lực sang hai cánh. Hướng rơi cuối báo trước 0,35s. Không cộng hai phần đủ lực trên cùng thân.|
|05 Biến cố|Hai dải đầu cùng trúng dấu có 30% làm dải cuối rơi ngược chiều từ bên kia vùng. Vẫn bốn dải.|
|06 Thành thạo|L50 được quyết định giữ dải thứ ba thêm 0,2s. L75 nếu đích chết sớm có thể giữ hướng cũ thay đổi đích.|
|07 Chuyên tinh|L75, chọn trước phiên · Vũ Liêm · bỏ dải cuối, ba dải trước tạo chậm 15% trong 1s không cộng. Di chuyển ngược cuốn chiếu.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Di chuyển ngược cuốn chiếu. Tính thời gian tên tới trước khi kéo.|
|10 Dấu hiệu|Báo lúc nhả và nhịp chạm. Chỉ hiện «Né» khi thật sự né, giữ nguyên vị trí.|
|11 Kiểm tra|Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p02"></a>

## Tĩnh Nhãn · P02

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Kim · Đề xuất.|
|02 Học|R2 / R12 / R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R2 · 4,48 / 4,3636 / 4,2424 / 4,1212 / 4<br>R12 · 4 / 3,9321 / 3,8614 / 3,7907 / 3,72<br>R22 · 3,72 / 3,6618 / 3,6012 / 3,5406 / 3,48<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Hai phát chính trúng cùng địch trong 4s cho phát kế lên nó tốc 20 trong 2s, đổi đích mất.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Được dành tốc cho F07 nếu bắn cùng đích, không cộng hai tốc.|
|07 Chuyên tinh|L75, chọn trước phiên · Độc Nhãn · phải giữ ba lần trúng, hai phát sau đều được tăng tốc trong 3s.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Không có tầm niệm riêng. Giữ đúng thế hệ nguồn, đổi đích trước lúc tiêu để cắt liên kết.|
|10 Dấu hiệu|Hiện hạn trên đúng thân đang giữ dấu.|
|11 Kiểm tra|Cho đích chết rồi tái sinh cùng mã trước lúc nhận. Không mang quyền cũ sang đời mới. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p04"></a>

## Tá Hành · P04

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Mộc · Đề xuất.|
|02 Học|R4 / R14 / R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R4 · 6,72 / 6,5455 / 6,3636 / 6,1818 / 6<br>R14 · 6 / 5,8982 / 5,7921 / 5,6861 / 5,58<br>R24 · 5,58 / 5,4927 / 5,4018 / 5,3109 / 5,22<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Tên chính qua vùng đồng minh cho mượn hệ (đề xuất thử với vùng sương F19 Độc Tu mang Mộc hoặc băng F08 Chưởng Tu mang Thủy) dùng hệ vùng đầu tới hết chuyến. Bỏ khi hệ kém hơn, không nhân đôi.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Khóa hệ theo vùng cuối thay vùng đầu khi lập phương án bắn.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Không có tầm niệm riêng. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p07"></a>

## Thính Phong · P07

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Thủy · Đề xuất.|
|02 Học|R7 / R17 / R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R7 · 6,72 / 6,5455 / 6,3636 / 6,1818 / 6<br>R17 · 6 / 5,8982 / 5,7921 / 5,6861 / 5,58<br>R27 · 5,58 / 5,4927 / 5,4018 / 5,3109 / 5,22<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Hạ dây trước đạn sắp tới trong 0,3s cho thêm 1 ô bước nếu đường sạch.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Bỏ bước thêm nếu đang ở mép vực, giữ trong 0,5s.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Không có tầm niệm riêng. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p09"></a>

## Cô Tinh · P09

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Kim · Đề xuất.|
|02 Học|R9 / R19 / R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R9 · 82,5 / 89,1667 / 96,1111 / 103,0556 / 110<br>R19 · 110 / 118 / 126,3333 / 134,6667 / 143<br>R29 · 143 / 152,3333 / 162,0556 / 171,7778 / 181,5<br>Hồi nội 9s · tự động.|
|04 Kích hoạt và kết thúc|Dấu săn giữ lẻ liên tục 2s thêm X vào phát đơn đầu trên đích trước khi dấu hết.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Cho tiêu dấu ngay để đổi X thành xuyên 15% phòng thủ một phát.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Không có tầm niệm riêng. Giữ đúng thế hệ nguồn, đổi đích trước lúc tiêu để cắt liên kết.|
|10 Dấu hiệu|Hiện hạn trên đúng thân đang giữ dấu.|
|11 Kiểm tra|Cho đích chết rồi tái sinh cùng mã trước lúc nhận. Không mang quyền cũ sang đời mới. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p12"></a>

## Xuyên Diệp · P12

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Mộc · Đề xuất.|
|02 Học|R12 / R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R12 · 41,25 / 44,5833 / 48,0556 / 51,5278 / 55<br>R22 · 55 / 59 / 63,1667 / 67,3333 / 71,5<br>Hồi nội 4s · tự động.|
|04 Kích hoạt và kết thúc|Tên xuyên chạm địch thứ hai thêm X chỉ trên thân này, cùng đích không tính lại.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Bỏ phần cộng thân hai để giữ cho thân ba nếu tia còn đi được.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Không có tầm niệm riêng. Giữ đúng thế hệ nguồn, đổi đích trước lúc tiêu để cắt liên kết.|
|10 Dấu hiệu|Hiện hạn trên đúng thân đang giữ dấu.|
|11 Kiểm tra|Cho đích chết rồi tái sinh cùng mã trước lúc nhận. Không mang quyền cũ sang đời mới. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p14"></a>

## Dấu Chân · P14

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Thổ · Đề xuất.|
|02 Học|R14 / R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R14 · 8,96 / 8,7273 / 8,4848 / 8,2424 / 8<br>R24 · 8 / 7,8642 / 7,7228 / 7,5814 / 7,44<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Địch rời vòng F13 trước rơi lưu hướng chạy 1s cho AI chọn điểm chặn. Không theo dõi khi khuất.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Theo vết qua một lần dừng dưới 0,2s khi còn thấy thân.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p16"></a>

## Tàn Vũ · P16

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Kim · Đề xuất.|
|02 Học|R16 / R26. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R16 · 60 / 64,8485 / 69,899 / 74,9495 / 80<br>R26 · 80 / 85,8182 / 91,8788 / 97,9394 / 104<br>Hồi nội 6s · tự động.|
|04 Kích hoạt và kết thúc|Một tia tách hạ địch cho E kế trong 2s thêm X lên đích mang dấu còn sống.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Giữ quyền cho E xuyên nhưng chỉ trả trên một thân mang dấu.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Không có tầm niệm riêng. Giữ đúng thế hệ nguồn, đổi đích trước lúc tiêu để cắt liên kết.|
|10 Dấu hiệu|Hiện hạn trên đúng thân đang giữ dấu.|
|11 Kiểm tra|Cho đích chết rồi tái sinh cùng mã trước lúc nhận. Không mang quyền cũ sang đời mới. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p18"></a>

## Lùi Dây · P18

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Thủy · Đề xuất.|
|02 Học|R18 / R28. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R18 · 7,84 / 7,6364 / 7,4242 / 7,2121 / 7<br>R28 · 7 / 6,8812 / 6,7575 / 6,6337 / 6,51<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Gạt đạn đủ lực mở kéo cung kế trong 2s ngay khi vừa lùi xong, giảm 0,1s niệm F07.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi giảm niệm lấy tăng 2 ô/s tốc tên F07.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Không có tầm niệm riêng. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p22"></a>

## Địa Nhãn · P22

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Thổ · Đề xuất.|
|02 Học|R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R22 · 8,96 / 8,7273 / 8,4848 / 8,2424 / 8<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Khi chủ đổi chỗ tìm được đường trống quanh cạnh vật cản vừa ghi cho phát đầu lướt cách điểm cũ tối đa 1 ô trong 3s thêm 2 ô tầm. Không xuyên tường còn đứng.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chọn mép cản còn lại nếu điểm đầu bị che bởi địch mới.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Không có tầm niệm riêng. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p24"></a>

## Thiên Trục · P24

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Thủy · Đề xuất.|
|02 Học|R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R24 · 97,5 / 105,3788 / 113,5859 / 121,7929 / 130<br>Hồi nội 9s · tự động.|
|04 Kích hoạt và kết thúc|Đích trúng đủ ba tuyến F20 chịu thêm X một lần tại tuyến cuối. Lệch một tuyến là mất.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Xét theo ba đường riêng kể cả khi đích di chuyển cùng tuyến.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Không có tầm niệm riêng. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p26"></a>

## Hỏa Vĩ · P26

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Hỏa · Đề xuất.|
|02 Học|R26. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R26 · 90 / 97,2727 / 104,8485 / 112,4242 / 120<br>Hồi nội 8s · tự động.|
|04 Kích hoạt và kết thúc|Địch tự rời vùng lửa sau hai nhịp chịu X trong 2s, tẩy cắt đuôi.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi đuôi lửa thành lộ vị trí 1s khi còn trong tầm nhìn.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Không có tầm niệm riêng. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p28"></a>

## Tụ Vũ · P28

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Thủy · Đề xuất.|
|02 Học|R28. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R28 · 6,72 / 6,5455 / 6,3636 / 6,1818 / 6<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Hai thân cùng trúng vùng cho loạt vùng kế trong 3s tùy thu rộng 25% để rơi sớm 0,15s. Không tăng lực.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Ưu tiên giữ bề ngang khi địch bắt đầu phân tán.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Không có tầm niệm riêng. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p30"></a>

## Tuyệt Xạ · P30

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Kim · Đề xuất.|
|02 Học|R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R30 · 131,25 / 141,8561 / 152,904 / 163,952 / 175<br>Hồi nội 15s · tự động.|
|04 Kích hoạt và kết thúc|Thân cuối bị xuyên ở xa hơn 7 ô nhận thêm X khi chuyến kết thúc nếu còn đúng thế hệ. Không chuyển khi chết.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Ghi thân cuối theo quãng thực, bỏ thân đã chết và không chuyển thưởng.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tia đi theo hướng đã nhả, không sửa đường khi mất đích.|
|09 AI và khắc chế|Không có tầm niệm riêng. Tên gặp vật cản thì trượt, chạm thân mới xét né.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|
