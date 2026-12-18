# Quyền Tu · 29 thẻ

[TSS07 · Tự chiến và phối hợp](../myth/quyen.md) · Chỉ hiện **Né** khi xét né thành công. Không mặc định chạy khỏi vùng.

[12 phái](../README.md) · [Luật chung 12 mục](luat.md) · [Đối kháng](doikhang.md)

Kình tối đa 5, được 1 mỗi lượt E hoặc quyền trực tiếp trúng trong 1,5 ô, sau 4s không chạm mất 1 mỗi giây. Nợ là phần HP lẽ ra mất sau chắn, chia ba kỳ cách 1s, không giảm lại, có thể chết. Huyết vốn là HP tự trả còn chưa thu, hết sau 8s. 

- **Săn bầy** · Bám kẻ đầu, tiết kiệm kình cho nợ. Chỉ dùng đẩy nếu còn đường rút và không phá vùng đồng đội.
- **Boss** · So thời điểm kỳ nợ tới với nhả Điều Tức. Nếu quá trễ, ưu tiên né đòn mới. Không dùng HP lấy kình dưới ngưỡng.
- **Đấu người** · Địch thả diều làm mất kình. Chỉ bám khi còn đường trở về, bỏ phản đòn nếu họ ngừng đánh.
- **Phép thử** · Sau chắn còn 300. Hoãn 105, trả ngay 195. Xóa 70 trước kỳ đầu thì ba kỳ cộng lại chỉ được đòi 35.

- **Tiên** · F05 • Khi đỡ đủ một đòn, có thể nhả thủ ngay để bước, mất phần quỹ chưa dùng.
- **Thần** · F08 • Có thể trả nợ thành hai kỳ cách 1s để rút ngắn thời gian mắc nợ, cùng tổng nợ.

[E](#e) · [F01](#f01) · [F03](#f03) · [F05](#f05) · [F06](#f06) · [F07](#f07) · [F08](#f08) · [F10](#f10) · [F11](#f11) · [F13](#f13) · [F15](#f15) · [F19](#f19) · [F20](#f20) · [F21](#f21) · [F27](#f27) · [F29](#f29) · [P02](#p02) · [P04](#p04) · [P07](#p07) · [P09](#p09) · [P12](#p12) · [P14](#p14) · [P16](#p16) · [P18](#p18) · [P22](#p22) · [P24](#p24) · [P26](#p26) · [P28](#p28) · [P30](#p30)

<a id="e"></a>

## Thám Quyền · E

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Đánh thường · Thổ · Đề xuất.|
|02 Học|R1 / R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R1 · 71,25 / 77,0076 / 83,0051 / 89,0025 / 95<br>R11 · 95 / 101,9091 / 109,1061 / 116,303 / 123,5<br>R21 · 123,5 / 131,5606 / 139,9571 / 148,3535 / 156,75<br>Chu kỳ 0,95s · 0,4I + 0,6I.|
|04 Kích hoạt và kết thúc|Đấm đơn 1,5 ô. Tiên chia 30% sang khuỷu sau 0,15s nếu sát thân, Thần sau đỡ được tiến nửa ô trước đấm.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Bỏ nối khuỷu khi đích sắp lùi ra ngoài, dồn vào nắm đấm.|
|07 Chuyên tinh|L75, chọn trước phiên · Thiết Thốn · tầm 1 ô, chu kỳ giảm 0,1s, không nối khuỷu.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Đếm kỳ nợ trước khi trả kình. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Tách nhịp chuẩn bị và cửa chạm.|
|11 Kiểm tra|Thử tăng tốc vượt sàn 0,25s. Không chồng lượt hoặc đổi kết quả sau cam kết. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f01"></a>

## Hạ Mã · F01

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Thổ · Đề xuất.|
|02 Học|R1 / R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R1 · 116,25 / 125,6439 / 135,4293 / 145,2146 / 155<br>R11 · 155 / 166,2727 / 178,0152 / 189,7576 / 201,5<br>R21 · 201,5 / 214,6515 / 228,351 / 242,0505 / 255,75<br>Hồi chiêu 5s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Đấm thấp đơn 1,5 ô, thêm 60% X lên chắn nếu đích đang thủ. Xét né tại tiếp xúc.|
|05 Biến cố|Đấm trúng đang thủ, 20% phát kình trễ 0,25s với 30% lực chuyển từ nhát gốc. Có thể bị đỡ riêng.|
|06 Thành thạo|L50 · Khi chắn chỉ còn dưới 20% X, giữ nhát vào chân để khỏi đánh thừa phần phá.|
|07 Chuyên tinh|L75, chọn trước phiên · Tỏa Tất · bỏ phần áp khiên, chạm khiên thành công chậm chân 25% trong 1s nếu được phép.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|So điểm dừng với vùng nguy hiểm sắp mở. Không tự phát lệnh chạy khỏi vùng.|
|10 Dấu hiệu|Hiện điểm dừng thực, không báo vượt vật cản.|
|11 Kiểm tra|Dựng vật cản sau khi ngắm. Không xuyên địa hình khi chưa có quyền. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f03"></a>

## Bôn Lôi Bộ · F03

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Hỏa · Đề xuất.|
|02 Học|R3 / R13 / R23. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R3 · 5,6 / 5,4545 / 5,303 / 5,1515 / 5<br>R13 · 5 / 4,9152 / 4,8268 / 4,7384 / 4,65<br>R23 · 4,65 / 4,5773 / 4,5015 / 4,4258 / 4,35<br>Hồi chiêu xem dãy CD · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Tiến tối đa 3 ô dừng cách mép địch 1 ô. Bỏ nếu lao vào vùng sắp nổ.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Rút ngắn bước còn 2 ô để tránh vùng nổ, không tự trúng.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|So số thân còn ở trong hình khi trả lực. Từng thân có quyền né tự xét độc lập.|
|10 Dấu hiệu|Đánh dấu hướng và thời điểm khép vùng.|
|11 Kiểm tra|Cho bốn thân cùng ở trong vùng. Không bỏ thân thứ tư, không trả hai lần vì chạm hai mép. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f05"></a>

## Khép Sơn · F05

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Thổ · Đề xuất.|
|02 Học|R5 / R15 / R25. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R5 · 142,5 / 154,0152 / 166,0101 / 178,0051 / 190<br>R15 · 190 / 203,8182 / 218,2121 / 232,6061 / 247<br>R25 · 247 / 263,1212 / 279,9141 / 296,7071 / 313,5<br>Hồi chiêu 9s · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Đỡ X phía trước 100° trong 1,2s. Cú sau cạn quỹ vẫn lọt.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Hạ khuỷu sớm sau đỡ đổi hướng mặt ngay.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|So thời điểm đòn tới với lúc đỡ sẵn sàng. Đòn đến sau khi hết hạn xuyên lớp đỡ này.|
|10 Dấu hiệu|Hiện phần quỹ còn thật và hướng hở.|
|11 Kiểm tra|Đổi nguồn từ trước mặt sang bên hông ngay trước tiếp xúc. Đỡ không được vượt phạm vi ghi trên thẻ. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f06"></a>

## Trụ Tấn · F06

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Thổ · Đề xuất.|
|02 Học|R6 / R16 / R26. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R6 · 8,96 / 8,7273 / 8,4848 / 8,2424 / 8<br>R16 · 8 / 7,8642 / 7,7228 / 7,5814 / 7,44<br>R26 · 7,44 / 7,3236 / 7,2024 / 7,0812 / 6,96<br>Hồi chiêu xem dãy CD · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Trả 1 kình giảm 70% quãng bị đẩy trong 2s, giảm tốc chạy 30%. Không dùng khi cần rút.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chủ động nhả tấn khi đã chống được một lần xô, mất kháng còn lại.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Đếm kỳ nợ trước khi trả kình. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Kình, nợ và giờ kỳ gần nhất.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f07"></a>

## Thốn Kình · F07

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Kim · Đề xuất.|
|02 Học|R7 / R17 / R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R7 · 157,5 / 170,2273 / 183,4848 / 196,7424 / 210<br>R17 · 210 / 225,2727 / 241,1818 / 257,0909 / 273<br>R27 · 273 / 290,8182 / 309,3788 / 327,9394 / 346,5<br>Hồi chiêu 7s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Đấm đơn trong 1 ô, trả tối đa 2 kình, mỗi điểm thêm 25% X. Giữ kình khi nợ sắp tới.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Khi nợ đến trong 1s chỉ chi tối đa một kình.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Đếm kỳ nợ trước khi trả kình. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Kình, nợ và giờ kỳ gần nhất.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f08"></a>

## Tá Thương · F08

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Thủy · Đề xuất.|
|02 Học|R8 / R18 / R28. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R8 · 180 / 194,5455 / 209,697 / 224,8485 / 240<br>R18 · 240 / 257,4545 / 275,6364 / 293,8182 / 312<br>R28 · 312 / 332,3636 / 353,5758 / 374,7879 / 396<br>Hồi chiêu 13s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Trong 3s chuyển 35% HP sắp mất thành nợ tối đa X cộng dồn. Không nhận phần chia, tự trả hoặc nợ.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Cho chọn hoãn 20% thay 35% để giữ quỹ cho đòn nặng.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Đếm kỳ nợ trước khi trả kình. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Kình, nợ và giờ kỳ gần nhất.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f10"></a>

## Sơn Hà Chấn Thiên · F10

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Thổ · Đề xuất.|
|02 Học|R10 / R20 / R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R10 · 280,8 / 303,4909 / 327,1273 / 350,7636 / 374,4<br>R20 · 374,4 / 384,4218 / 394,8612 / 405,3006 / 415,74<br>R30 · 415,74 / 461,5945 / 509,3597 / 557,1248 / 604,89<br>Hồi chiêu 23s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Đấm một thân tầm 2, mở chấn bán kính 3 tại chạm lên các thân khác bằng 70% X. Hụt mất chấn. Nhân lấy điểm chạm. Tiên nếu thân đầu bị đẩy cho chấn hai tại điểm dừng cách tối đa 2. Thần cho đảo thứ tự hai phần nếu địch đang tụ.|
|05 Biến cố|Đấm vào chắn có 30% dội chấn lần hai sau 0,35s. Chia phần 70% X thành 40% và 30%, không đánh lại thân gốc.|
|06 Thành thạo|L50 có thể giữ nguyên tâm. L75 cho dừng bước ngay sau khi đấm trúng, mất quyền dời tâm.|
|07 Chuyên tinh|L75, chọn trước phiên · Chấn Cốt · bỏ vùng sau, phần chấn chỉ đánh quỹ chắn trên thân đầu, không tràn sang HP. Tách bầy hoặc tắt chắn.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Tách bầy hoặc tắt chắn. Đếm kỳ nợ trước khi trả kình.|
|10 Dấu hiệu|Báo lúc nhả và nhịp chạm. Chỉ hiện «Né» khi thật sự né, giữ nguyên vị trí.|
|11 Kiểm tra|Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f11"></a>

## Điều Tức · F11

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Mộc · Đề xuất.|
|02 Học|R9 / R19 / R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R9 · 105 / 113,4848 / 122,3232 / 131,1616 / 140<br>R19 · 140 / 150,1818 / 160,7879 / 171,3939 / 182<br>R29 · 182 / 193,8788 / 206,2525 / 218,6263 / 231<br>Hồi chiêu 10s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Tiêu 1–3 kình xóa tối đa X nợ mỗi điểm theo kỳ gần trước, chỉ tiêu đủ dùng, không hồi HP.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Xóa kỳ có lượng lớn nhất trước nếu kỳ gần chưa chí tử.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Đếm kỳ nợ trước khi trả kình. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Kình, nợ và giờ kỳ gần nhất.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f13"></a>

## Nhiên Huyết · F13

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Hỏa · Đề xuất.|
|02 Học|R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R11 · 13,44 / 13,0909 / 12,7273 / 12,3636 / 12<br>R21 · 12 / 11,7964 / 11,5842 / 11,3721 / 11,16<br>Hồi chiêu xem dãy CD · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Trả 8% HP tối đa lấy 2 kình nếu còn ít nhất 40% sau trả và đủ chỗ. Giữ khi có nợ gần hạn.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi nửa mức trả HP lấy một kình nếu chỉ thiếu một.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Đếm kỳ nợ trước khi trả kình. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Kình, nợ và giờ kỳ gần nhất.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f15"></a>

## Hoạt Huyết Quyền · F15

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Mộc · Đề xuất.|
|02 Học|R13 / R23. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R13 · 156 / 168,6061 / 181,7374 / 194,8687 / 208<br>R23 · 208 / 223,1273 / 238,8848 / 254,6424 / 270,4<br>Hồi chiêu 9s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Đấm đơn 1,5 ô, hồi 30% HP thực lấy đi tối đa 40% X. Khiên chặn hết thì không hồi.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Xuất quyền về mục tiêu không có khiên khi hai đích cùng tầm.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Đếm kỳ nợ trước khi trả kình. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Kình, nợ và giờ kỳ gần nhất.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f19"></a>

## Liên Hoàn Trửu · F19

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Kim · Đề xuất.|
|02 Học|R15 / R25. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R15 · 86,25 / 93,2197 / 100,4798 / 107,7399 / 115<br>R25 · 115 / 123,3636 / 132,0758 / 140,7879 / 149,5<br>Hồi chiêu 10s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Ba khuỷu tầm 1,5 cách 0,2s mỗi cú X. Cần bám sát, chỉ sinh một kình.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Được dừng sau khuỷu thứ hai để vận Điều Tức.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Đếm kỳ nợ trước khi trả kình. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Kình, nợ và giờ kỳ gần nhất.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f20"></a>

## Bất Động Kim Chung · F20

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Thổ · Đề xuất.|
|02 Học|R20 / R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R20 · 158,625 / 171,4432 / 184,7955 / 198,1477 / 211,5<br>R30 · 211,5 / 252,0624 / 294,3149 / 336,5675 / 378,82<br>Hồi chiêu 22s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Đứng yên đỡ X mọi phía trong 2s, kết tự nhiên đổi nửa phần chặn thật thành khiên 3s. Đẩy khỏi chỗ phá thế. Tiên cố thủ đủ hai giây. Thần nếu nhận đẩy có thể giải tư thế sớm để không bị đưa vào hố, mất khiên kết.|
|05 Biến cố|Nếu quỹ còn khi tiếng chuông thứ hai vang, 35% tiếng ngân đặt nửa khiên kết trên đồng đội thiếu máu nhất trong 2 ô thay chủ. Không có đích thì giữ.|
|06 Thành thạo|L50 có thể từ chối chia trước vào thế. L75 ghi riêng lực chắn thực từ đòn xuyên, không tính nợ.|
|07 Chuyên tinh|L75, chọn trước phiên · Chuông Rỗng · thời gian 1,2s, quỹ 70%, nhận khiên kết sau đủ 1,2s. Chờ hết chuông rồi đánh.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Chờ hết chuông rồi đánh. Đếm kỳ nợ trước khi trả kình.|
|10 Dấu hiệu|Báo lúc nhả và nhịp chạm. Chỉ hiện «Né» khi thật sự né, giữ nguyên vị trí.|
|11 Kiểm tra|Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f21"></a>

## Phá Trụ · F21

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Thổ · Đề xuất.|
|02 Học|R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R21 · 262,5 / 283,7121 / 305,8081 / 327,904 / 350<br>Hồi chiêu 14s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Tiêu 2 kình đánh quạt 80° dài 2,5, đẩy 1 ô nếu hợp lệ. Không ép khỏi vùng đồng đội.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Ép hai thân ra hai phía thay vì cùng hướng, vẫn giới hạn 1 ô.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|So số thân còn ở trong hình khi trả lực. Từng thân có quyền né tự xét độc lập.|
|10 Dấu hiệu|Đánh dấu hướng và thời điểm khép vùng.|
|11 Kiểm tra|Cho bốn thân cùng ở trong vùng. Không bỏ thân thứ tư, không trả hai lần vì chạm hai mép. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f27"></a>

## Phục Hổ · F27

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Kim · Đề xuất.|
|02 Học|R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R27 · 345 / 372,8788 / 401,9192 / 430,9596 / 460<br>Hồi chiêu 18s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Giữ 0,6s đợi đòn cận chiến trực diện, phản một cú tầm 2 nếu còn sống. Hết cửa phản mà chưa nhận đòn hợp lệ thì mất lượt.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Được trả tư thế sau 0,3s để rút, bỏ quyền phản.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Đếm kỳ nợ trước khi trả kình. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Kình, nợ và giờ kỳ gần nhất.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f29"></a>

## Huyết Hải Quyền Vực · F29

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Chủ động · Hỏa · Đề xuất.|
|02 Học|R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R29 · 285 / 308,0303 / 332,0202 / 356,0101 / 380<br>Hồi chiêu 25s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Trong 6s bán kính 3 theo chủ, mỗi quyền chạm thật thu lại tối đa một phần tư X huyết vốn, tổng X. Kéo xa cắt hồi. Thần mạch máu đi theo chân, mỗi lần thu cần trúng một lượt quyền riêng. Hết vốn thì vùng không hồi nữa.|
|05 Biến cố|Khi còn huyết vốn và dưới 40% HP, một lần 40% thu hai phần tư thay một trên cú đầu đủ điều kiện. Trừ đúng hai phần.|
|06 Thành thạo|L50 có thể từ chối thu khi gần đầy máu. L75 đổi một phần tư quyền thu còn lại lấy xóa nợ tối đa cùng lượng, trừ cả vốn.|
|07 Chuyên tinh|L75, chọn trước phiên · Xích Tâm · vùng cố định bán kính 4, chủ phải đứng trong, mỗi quyền hợp lệ cho phép dùng nửa phần thu trả nợ thay HP. Không đủ vốn thì không tạo máu.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Không đủ vốn thì không tạo máu. Đếm kỳ nợ trước khi trả kình.|
|10 Dấu hiệu|Báo lúc nhả và nhịp chạm. Chỉ hiện «Né» khi thật sự né, giữ nguyên vị trí.|
|11 Kiểm tra|Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p02"></a>

## Thính Kình · P02

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Thủy · Đề xuất.|
|02 Học|R2 / R12 / R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R2 · 3,36 / 3,2727 / 3,1818 / 3,0909 / 3<br>R12 · 3 / 2,9491 / 2,8961 / 2,843 / 2,79<br>R22 · 2,79 / 2,7464 / 2,7009 / 2,6555 / 2,61<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Đấm trúng trong 0,3s đầu hồi thân đối thủ cấp thêm 1 kình. Không thưởng cú đánh vào trạng thái đứng chờ.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Có thể dành kình thưởng tới lúc vừa xả trong 0,4s, không vượt trần.|
|07 Chuyên tinh|L75, chọn trước phiên · Tĩnh Thính · cửa 0,45s nhưng kình được sau 0,6s và mất nếu bị choáng trước đó.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p04"></a>

## Phá Tĩnh · P04

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Hỏa · Đề xuất.|
|02 Học|R4 / R14 / R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R4 · 97,5 / 105,3788 / 113,5859 / 121,7929 / 130<br>R14 · 130 / 139,4545 / 149,303 / 159,1515 / 169<br>R24 · 169 / 180,0303 / 191,5202 / 203,0101 / 214,5<br>Hồi nội 8s · tự động.|
|04 Kích hoạt và kết thúc|Đánh từ trạng thái hết kình sau ít nhất 2s không chạm thêm X trên thân đầu.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi phần X lấy 1 kình ngay sau chạm.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p07"></a>

## Luyện Cốt · P07

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Thổ · Đề xuất.|
|02 Học|R7 / R17 / R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R7 · 5,6 / 5,4545 / 5,303 / 5,1515 / 5<br>R17 · 5 / 4,9152 / 4,8268 / 4,7384 / 4,65<br>R27 · 4,65 / 4,5773 / 4,5015 / 4,4258 / 4,35<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Tự đỡ ít nhất 10% công một lần cho 1 kình, khoản hoãn nợ không tính.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Ghi lượng chắn chung của một cú đánh qua nhiều lớp bản thân.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p09"></a>

## Hoán Khí · P09

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Mộc · Đề xuất.|
|02 Học|R9 / R19 / R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R9 · 41,25 / 44,5833 / 48,0556 / 51,5278 / 55<br>R19 · 55 / 59 / 63,1667 / 67,3333 / 71,5<br>R29 · 71,5 / 76,1667 / 81,0278 / 85,8889 / 90,75<br>Hồi nội 5s · tự động.|
|04 Kích hoạt và kết thúc|Tiêu đủ 2 kình bằng một quyền trúng hồi X sau kết toán. Không trả cho quyền hụt.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Nếu đầy máu cho đổi hồi thành xóa cùng lượng nợ.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Không có tầm niệm riêng. So phần thiếu thật trước khi tiêu, ép hồi thừa bằng đổi đích.|
|10 Dấu hiệu|Tách lượng hồi hữu ích và phần bị mất.|
|11 Kiểm tra|Thử đầy máu và cùng khung tử vong. Không tự hồi sinh. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p12"></a>

## Nhẫn Đau · P12

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Thổ · Đề xuất.|
|02 Học|R12 / R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R12 · 63,75 / 68,9015 / 74,2677 / 79,6338 / 85<br>R22 · 85 / 91,1818 / 97,6212 / 104,0606 / 110,5<br>Hồi nội 8s · tự động.|
|04 Kích hoạt và kết thúc|Trả hết một kỳ nợ còn sống cho khiên X 1s chỉ chặn sát thương mới. Không chặn kỳ sau.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi khiên ngắn lấy khiên nửa lực trong 2s.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p14"></a>

## Truy Bộ · P14

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Hỏa · Đề xuất.|
|02 Học|R14 / R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R14 · 6,72 / 6,5455 / 6,3636 / 6,1818 / 6<br>R24 · 6 / 5,8982 / 5,7921 / 5,6861 / 5,58<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Địch rời cự ly trong lúc F07 hụt cho tốc chạy 25% trong 1s về phía nó.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chuyển hướng đuổi theo mục tiêu thật tới khi mất tầm nhìn.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p16"></a>

## Thủ Huyết · P16

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Mộc · Đề xuất.|
|02 Học|R16 / R26. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R16 · 6,72 / 6,5455 / 6,3636 / 6,1818 / 6<br>R26 · 6 / 5,8982 / 5,7921 / 5,6861 / 5,58<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Tự trả hợp lệ ghi riêng huyết vốn, giữ thêm 2s cho khoản mới khi đang có nợ. Không tính là bị địch đánh.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Giữ huyết vốn khi xóa kỳ cuối trước khi hết hạn, không làm mới.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p18"></a>

## Tiềm Long · P18

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Thủy · Đề xuất.|
|02 Học|R18 / R28. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R18 · 10,08 / 9,8182 / 9,5455 / 9,2727 / 9<br>R28 · 9 / 8,8473 / 8,6882 / 8,5291 / 8,37<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Tự xóa kỳ cuối trước hạn giữ kình khỏi suy giảm thêm 2s một lần.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi giữ kình lấy 0,5s kháng kéo 50%.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Không có tầm niệm riêng. Giữ đúng thế hệ nguồn, đổi đích trước lúc tiêu để cắt liên kết.|
|10 Dấu hiệu|Hiện hạn trên đúng thân đang giữ dấu.|
|11 Kiểm tra|Cho đích chết rồi tái sinh cùng mã trước lúc nhận. Không mang quyền cũ sang đời mới. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p22"></a>

## Song Thủ · P22

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Kim · Đề xuất.|
|02 Học|R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R22 · 78,75 / 85,1136 / 91,7424 / 98,3712 / 105<br>Hồi nội 7s · tự động.|
|04 Kích hoạt và kết thúc|Đỡ hai nguồn khác nhau trong 1s thêm X lên đòn khuỷu đầu trong 2s. Không tự phản.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Khuỷu có thể chọn một trong hai nguồn, không nhân đôi.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p24"></a>

## Hồi Sơn · P24

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Thổ · Đề xuất.|
|02 Học|R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R24 · 8,96 / 8,7273 / 8,4848 / 8,2424 / 8<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Tự chống đẩy thật từ F06 giảm 0,15s niệm F21 kế trong 2s.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chuyển giảm niệm sang F19 khi cần giữ tuyến.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p26"></a>

## Bế Khí · P26

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Thủy · Đề xuất.|
|02 Học|R26. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R26 · 14,56 / 14,1818 / 13,7879 / 13,3939 / 13<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Khi nợ vượt 15% máu tối đa kéo kỳ cuối chưa tới lùi 1s một lần mỗi khoản. Không giảm nợ.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Cho dời kỳ gần nhất thay kỳ cuối nếu còn ít nhất 0,3s, giữ thứ tự trả.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kỳ nợ đã chốt không được xét né lần nữa.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p28"></a>

## Kim Thân · P28

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Thổ · Đề xuất.|
|02 Học|R28. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R28 · 183,75 / 198,5985 / 214,0657 / 229,5328 / 245<br>Hồi nội 20s · tự động.|
|04 Kích hoạt và kết thúc|Chặn cạn F20 mở một lần tiêu 2 kình để đỡ tối đa X đòn thẳng kế trong 2s. Không đủ thì bỏ.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chọn trước ngăn đòn tầm xa thay vì cú cận gần, giữ điều kiện trả kình.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p30"></a>

## Huyết Lộ · P30

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Mộc · Đề xuất.|
|02 Học|R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R30 · 86,25 / 93,2197 / 100,4798 / 107,7399 / 115<br>Hồi nội 9s · tự động.|
|04 Kích hoạt và kết thúc|Thu hết vốn trong vùng khi còn dưới nửa máu hồi thêm X. Hết hạn vốn không thưởng.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Khi hồi dư đổi tối đa nửa phần dư thành giảm nợ.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kình trừ một lần. Nợ không quay lại bước đỡ, tự mất máu không phải đòn địch.|
|09 AI và khắc chế|Không có tầm niệm riêng. So phần thiếu thật trước khi tiêu, ép hồi thừa bằng đổi đích.|
|10 Dấu hiệu|Tách lượng hồi hữu ích và phần bị mất.|
|11 Kiểm tra|Thử đầy máu và cùng khung tử vong. Không tự hồi sinh. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|
