# Chưởng Tu · 29 thẻ

[TSS07 · Tự chiến và phối hợp](../myth/chuong.md) · Chỉ hiện **Né** khi xét né thành công. Không mặc định chạy khỏi vùng.

[12 phái](../README.md) · [Luật chung 12 mục](luat.md) · [Đối kháng](doikhang.md)

Mỗi chưởng ghi hướng từ tay đến điểm chạm trong 2s. Mỗi chủ có một tâm gió, một mép lạnh và tối đa 3 nhiệt trong 5s. Ép dịch chuyển chỉ đi phần đường hợp lệ, không bù lực khi miễn. Độc lập với 183 mã HOLD_ALIAS. F29 mới thay hình quạt, mọi đề xuất đảo thứ tự xả quạt cũ đều dừng.

- **Săn bầy** · Gom qua mép lạnh trước khi đẩy. Nếu đồng đội vừa rải độc, giữ nội kình tại chỗ.
- **Boss** · Đứng ngoài hướng đẩy vào đồng đội. Dùng Không Minh cho Boss miễn dịch chuyển.
- **Đấu người** · Phá hàng thẳng để chặn truyền qua vật dẫn. Đừng xoáy đạn có cờ không đổi hướng.
- **Phép thử** · Muốn đẩy 2 ô mà tường cách 0,4 thì chỉ đi 0,4. Mép băng cách 1 không bị cắt.

- **Tiên** · F01 • Có thể lệch tâm hút 0,5 ô về phía chủ trước nhả, vẫn trong tầm đặt.
- **Thần** · F13 • Có thể giữ vật dẫn tại chỗ, bỏ đẩy để mở góc cho F15.

[E](#e) · [F01](#f01) · [F03](#f03) · [F05](#f05) · [F06](#f06) · [F07](#f07) · [F08](#f08) · [F10](#f10) · [F11](#f11) · [F13](#f13) · [F15](#f15) · [F19](#f19) · [F20](#f20) · [F21](#f21) · [F27](#f27) · [F29](#f29) · [P02](#p02) · [P04](#p04) · [P07](#p07) · [P09](#p09) · [P12](#p12) · [P14](#p14) · [P16](#p16) · [P18](#p18) · [P22](#p22) · [P24](#p24) · [P26](#p26) · [P28](#p28) · [P30](#p30)

<a id="e"></a>

## Khai Bi · E

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Đánh thường · Thổ · Ý tưởng · HOLD_ALIAS.|
|02 Học|R1 / R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R1 · 104,4 / 112,8364 / 121,6242 / 130,4121 / 139,2<br>R11 · 139,2 / 154,6182 / 170,6788 / 186,7394 / 202,8<br>R21 · 202,8 / 216,0364 / 229,8242 / 243,6121 / 257,4<br>Chu kỳ 1,3s · 0,4I + 0,6I.|
|04 Kích hoạt và kết thúc|Chạm đơn 2 ô đẩy 0,5. Tiên có thể chuyển 30% lực sang quạt 60° dài 2 sau điểm chạm, Thần được bỏ đẩy để giữ đội hình.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Nghiêng pháp tuyến 20° khi đánh mép để tránh đẩy sai hướng.|
|07 Chuyên tinh|L75, chọn trước phiên · Nhu Pháp · bỏ đẩy đổi tầm 2,5, không chuyển quạt.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Chọn hướng để không đẩy địch khỏi vùng của đồng minh. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Tách nhịp chuẩn bị và cửa chạm.|
|11 Kiểm tra|Thử tăng tốc vượt sàn 0,25s. Không chồng lượt hoặc đổi kết quả sau cam kết. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f01"></a>

## Quy Phong · F01

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Mộc · Ý tưởng · HOLD_ALIAS.|
|02 Học|R1 / R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R1 · 119,475 / 129,1295 / 139,1864 / 149,2432 / 159,3<br>R11 · 159,3 / 175,9909 / 193,3773 / 210,7636 / 228,15<br>R21 · 228,15 / 251,1409 / 275,0898 / 299,0386 / 322,9875<br>Hồi chiêu 7s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Tâm đặt cách 4, hút các thân trong bán kính 2,5 về tối đa 1 ô, giữ tâm 4s. Không kéo qua vật cản.|
|05 Biến cố|Hai thân thực sự bị hút, 30% còn một tâm tĩnh 1s, E đi qua tâm không đẩy và chuyển 20% lực sang thân sau trong 1 ô.|
|06 Thành thạo|L50 · Nếu tâm bị chắn được đặt lùi gần nhất 0,5 ô trước nhả.|
|07 Chuyên tinh|L75, chọn trước phiên · Hấp Tinh · tâm thu hẹp bán kính 1,5, đổi kéo tối đa 1,5 thay 1.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|So số thân còn ở trong hình khi trả lực. Từng thân có quyền né tự xét độc lập.|
|10 Dấu hiệu|Đánh dấu hướng và thời điểm khép vùng.|
|11 Kiểm tra|Cho bốn thân cùng ở trong vùng. Không bỏ thân thứ tư, không trả hai lần vì chạm hai mép. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f03"></a>

## Tùy Phong · F03

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Thủy · Ý tưởng · HOLD_ALIAS.|
|02 Học|R3 / R13 / R23. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R3 · 6,72 / 6,5455 / 6,3636 / 6,1818 / 6<br>R13 · 6 / 5,8982 / 5,7921 / 5,6861 / 5,58<br>R23 · 5,58 / 5,4927 / 5,4018 / 5,3109 / 5,22<br>Hồi chiêu xem dãy CD · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Trượt 2,5 ô theo hướng lực vừa ghi hoặc ngược lại. Bỏ khi lọt vào góc bí.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Dừng trượt ở mép lạnh thay kết thúc đủ đường.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Chọn hướng để không đẩy địch khỏi vùng của đồng minh. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Pháp tuyến, tâm, nhiệt và biên lạnh.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f05"></a>

## Nhu Chưởng · F05

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Thủy · Ý tưởng · HOLD_ALIAS.|
|02 Học|R5 / R15 / R25. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R5 · 135 / 145,9091 / 157,2727 / 168,6364 / 180<br>R15 · 180 / 193,0909 / 206,7273 / 220,3636 / 234<br>R25 · 234 / 249,2727 / 265,1818 / 281,0909 / 297<br>Hồi chiêu 9s · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Đón trước mặt 120° trong 1s, giảm 50% lực đẩy và đỡ tối đa X. Đánh sườn để phá.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi kháng đẩy thành kháng hút trước khi đỡ.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Chọn hướng để không đẩy địch khỏi vùng của đồng minh. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Pháp tuyến, tâm, nhiệt và biên lạnh.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f06"></a>

## Đảo Lưu · F06

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Thủy · Ý tưởng · HOLD_ALIAS.|
|02 Học|R6 / R16 / R26. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R6 · 8,96 / 8,7273 / 8,4848 / 8,2424 / 8<br>R16 · 8 / 7,8642 / 7,7228 / 7,5814 / 7,44<br>R26 · 7,44 / 7,3236 / 7,2024 / 7,0812 / 6,96<br>Hồi chiêu xem dãy CD · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Đổi hướng chưởng đang tụ tối đa 60° một lần trước khóa, chậm nhả 0,15s. Không đổi sau nhả.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Được chỉnh nhỏ 30° chỉ trả chậm 0,08s.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Chọn hướng để không đẩy địch khỏi vùng của đồng minh. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Pháp tuyến, tâm, nhiệt và biên lạnh.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f07"></a>

## Toàn Cơ · F07

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Thủy · Ý tưởng · HOLD_ALIAS.|
|02 Học|R7 / R17 / R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R7 · 131,25 / 141,8561 / 152,904 / 163,952 / 175<br>R17 · 175 / 187,7273 / 200,9848 / 214,2424 / 227,5<br>R27 · 227,5 / 242,3485 / 257,8157 / 273,2828 / 288,75<br>Hồi chiêu 10s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Lệch một đạn cho phép trong 2 ô đi 45° nếu lực còn lại ≤ X. Không đổi chủ, không bật ngược.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chọn phía lệch không cắt đồng đội, nếu cả hai nguy thì bỏ.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Chọn hướng để không đẩy địch khỏi vùng của đồng minh. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Pháp tuyến, tâm, nhiệt và biên lạnh.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f08"></a>

## Hàn Tức · F08

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Thủy · Ý tưởng · HOLD_ALIAS.|
|02 Học|R8 / R18 / R28. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R8 · 175,875 / 190,0871 / 204,8914 / 219,6957 / 234,5<br>R18 · 234,5 / 264,7909 / 296,3439 / 327,897 / 359,45<br>R28 · 359,45 / 380,8106 / 403,0612 / 425,3119 / 447,5625<br>Hồi chiêu 7s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Chưởng đơn tầm 3 đặt băng bán kính 2 ở chạm trong 4s, chậm 20% khi còn đứng. Đòn bị né thì không tạo tâm băng trên thân.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Lưu tâm tại chân đích trước khi đẩy thay sau đẩy.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|So số thân còn ở trong hình khi trả lực. Từng thân có quyền né tự xét độc lập.|
|10 Dấu hiệu|Đánh dấu hướng và thời điểm khép vùng.|
|11 Kiểm tra|Cho bốn thân cùng ở trong vùng. Không bỏ thân thứ tư, không trả hai lần vì chạm hai mép. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f10"></a>

## Thái Thanh Hồi Thiên Chưởng · F10

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Mộc · Ý tưởng · HOLD_ALIAS.|
|02 Học|R10 / R20 / R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R10 · 285 / 308,0303 / 332,0202 / 356,0101 / 380<br>R20 · 380 / 407,6364 / 436,4242 / 465,2121 / 494<br>R30 · 494 / 526,2424 / 559,8283 / 593,4141 / 627<br>Hồi chiêu 24s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Tạo tâm trong 4 ô bán kính 3, hút 1 ô, sau 0,7s đẩy 2 và gây X trên thân còn trong. Xét lại thân còn trong vùng giữa hai nhịp. Nhân một xoáy. Tiên cho xê tâm đẩy 0,6 theo hướng chưởng. Thần chuyển lực đẩy thành trượt tiếp tuyến khi có hố phía sau, cùng giới hạn đường.|
|05 Biến cố|Nếu hút thật từ hai phía, 30% xuất hiện mắt gió lặng ở tâm bán kính 0,75. Thân ở đó nhận lực nhưng không bị đẩy.|
|06 Thành thạo|L50 được giữ chậm 0,2s trước đẩy. L75 có thể chọn chiều xoáy theo vùng độc đồng đội.|
|07 Chuyên tinh|L75, chọn trước phiên · Thái Cực · bán kính còn 2, giữ tâm đứng yên nhưng cho kéo thêm 0,5 thay một ô đẩy. Kiểm lại vùng lúc đảo.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Kiểm lại vùng lúc đảo. Chọn hướng để không đẩy địch khỏi vùng của đồng minh.|
|10 Dấu hiệu|Báo lúc nhả và nhịp chạm. Chỉ hiện «Né» khi thật sự né, giữ nguyên vị trí.|
|11 Kiểm tra|Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f11"></a>

## Băng Tuyến · F11

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Thủy · Ý tưởng · HOLD_ALIAS.|
|02 Học|R9 / R19 / R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R9 · 146,25 / 158,0682 / 170,3788 / 182,6894 / 195<br>R19 · 195 / 209,1818 / 223,9545 / 238,7273 / 253,5<br>R29 · 253,5 / 270,0455 / 287,2803 / 304,5152 / 321,75<br>Hồi chiêu 9s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Kẻ đoạn dài 5 cách chủ tối đa 4 trong 4s. Mỗi thân qua lần đầu nhận X và chậm 30% 1s. Đi vòng.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Gập đoạn băng một góc 30° ở giữa, tổng dài 5.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Chọn hướng để không đẩy địch khỏi vùng của đồng minh. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Pháp tuyến, tâm, nhiệt và biên lạnh.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f13"></a>

## Dương Kình · F13

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Hỏa · Ý tưởng · HOLD_ALIAS.|
|02 Học|R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R11 · 161,25 / 174,2803 / 187,8535 / 201,4268 / 215<br>R21 · 215 / 230,6364 / 246,9242 / 263,2121 / 279,5<br>Hồi chiêu 8s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Đánh đơn 3 ô lưu vật dẫn 4s, đẩy 1 ô khi phía sau trống. Tẩy dấu cắt truyền.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi đẩy thẳng thành chéo 30° nếu sau đích có vật cản.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Chọn hướng để không đẩy địch khỏi vùng của đồng minh. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Pháp tuyến, tâm, nhiệt và biên lạnh.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f15"></a>

## Cách Sơn · F15

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Hỏa · Ý tưởng · HOLD_ALIAS.|
|02 Học|R13 / R23. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R13 · 221,25 / 239,1288 / 257,7525 / 276,3763 / 295<br>R23 · 295 / 316,4545 / 338,803 / 361,1515 / 383,5<br>Hồi chiêu 11s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Chạm vật dẫn trong 3, quạt sau nó 70° dài 4 nhận X, vật dẫn nửa X. Xét các thân nằm trong quạt lúc truyền.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Thu quạt còn 40° lấy thêm 1 ô chiều dài.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|So số thân còn ở trong hình khi trả lực. Từng thân có quyền né tự xét độc lập.|
|10 Dấu hiệu|Đánh dấu hướng và thời điểm khép vùng.|
|11 Kiểm tra|Cho bốn thân cùng ở trong vùng. Không bỏ thân thứ tư, không trả hai lần vì chạm hai mép. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f19"></a>

## Không Minh · F19

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Thổ · Ý tưởng · HOLD_ALIAS.|
|02 Học|R15 / R25. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R15 · 198,75 / 214,8106 / 231,5404 / 248,2702 / 265<br>R25 · 265 / 284,2727 / 304,3485 / 324,4242 / 344,5<br>Hồi chiêu 10s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Nén lực đơn 2 ô không đẩy. Dùng đánh Boss cố định, không tăng X vì miễn.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đẩy nội kình chậm 0,25s sau chạm để canh khiên sắp rơi, không tăng lực.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Chọn hướng để không đẩy địch khỏi vùng của đồng minh. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Pháp tuyến, tâm, nhiệt và biên lạnh.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f20"></a>

## Cửu Hàn Phong Nguyệt · F20

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Thủy · Ý tưởng · HOLD_ALIAS.|
|02 Học|R20 / R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R20 · 303,75 / 328,2955 / 353,8636 / 379,4318 / 405<br>R30 · 405 / 434,4545 / 465,1364 / 495,8182 / 526,5<br>Hồi chiêu 23s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Vành rộng 1 co từ bán kính 4 về tâm băng trong 2s. Chỉ chạm một lần, thoát ra trước khi khép. Tiên co về tâm cũ. Thần chọn một trong hai đầu mép băng cách tâm cũ tối đa 2 làm tâm co mới lúc cam kết.|
|05 Biến cố|Có mép băng cắt vành khi đặt, 35% tách thành hai bán nguyệt, nửa xa trễ 0,4s. Một thân chỉ được trả một lần.|
|06 Thành thạo|L50 băng tan vẫn giữ tâm đã khóa. L75 có thể chọn cho một nửa tan sớm nếu đối phương đã thoát để hồi thân sớm 0,15s.|
|07 Chuyên tinh|L75, chọn trước phiên · Tuyết Táng · vành thu trong 1,2s nhưng bán kính còn 3. Thân ở khe giữa không bị chạm.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Thân ở khe giữa không bị chạm. Chọn hướng để không đẩy địch khỏi vùng của đồng minh.|
|10 Dấu hiệu|Báo lúc nhả và nhịp chạm. Chỉ hiện «Né» khi thật sự né, giữ nguyên vị trí.|
|11 Kiểm tra|Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f21"></a>

## Hồi Hải · F21

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Thủy · Ý tưởng · HOLD_ALIAS.|
|02 Học|R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R21 · 187,5 / 202,6515 / 218,4343 / 234,2172 / 250<br>Hồi chiêu 13s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Đẩy từ tâm gió ra hai bên dải 6×2 mỗi bên 1,5 ô. Bỏ khi sẽ đẩy khỏi vùng độc.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi hai bên thành gạt một bên, giảm quãng còn 1.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|So số thân còn ở trong hình khi trả lực. Từng thân có quyền né tự xét độc lập.|
|10 Dấu hiệu|Đánh dấu hướng và thời điểm khép vùng.|
|11 Kiểm tra|Cho bốn thân cùng ở trong vùng. Không bỏ thân thứ tư, không trả hai lần vì chạm hai mép. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f27"></a>

## Liệt Nhật · F27

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Hỏa · Ý tưởng · HOLD_ALIAS.|
|02 Học|R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R27 · 285 / 308,0303 / 332,0202 / 356,0101 / 380<br>Hồi chiêu 16s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Nện vào điểm cách 3, bán kính 2. Sau 0,5s nổ lần nữa nửa X tại điểm cũ, xét từng thân còn trong vùng.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Giữ lần nổ sau tới 0,8s khi thấy địch sắp quay lại tâm.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|So số thân còn ở trong hình khi trả lực. Từng thân có quyền né tự xét độc lập.|
|10 Dấu hiệu|Đánh dấu hướng và thời điểm khép vùng.|
|11 Kiểm tra|Cho bốn thân cùng ở trong vùng. Không bỏ thân thứ tư, không trả hai lần vì chạm hai mép. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f29"></a>

## Kình Thiên Nhất Chỉ · F29

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Chủ động · Hỏa · Ý tưởng · HOLD_ALIAS.|
|02 Học|R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R29 · 399,75 / 432,053 / 465,702 / 499,351 / 533<br>Hồi chiêu 25s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Thần thay quạt cũ. Một đại chỉ từ trời ép xuống điểm trong 7 ô, báo trước 0,9s sau nhả. Tâm bán kính 1,3 chịu 1,5X, vành tới 3,5 chịu 0,75X và đẩy ra 1 ô ở nhịp đầu. Tâm thử ghìm chân 0,65s một lần. Tiêu tối đa 3 nhiệt, mỗi điểm +8% lực. Boss miễn ghìm không đổi ra sát thương.|
|05 Biến cố|Nếu có đủ ba nhiệt lúc khóa tâm, 30% hiện vân tay thứ hai. Chia lực trên cùng vùng làm 70% chạm và 30% dư chấn sau 0,55s. Nhịp sau xét tiếp xúc mới, ngoài vùng không kích né.|
|06 Thành thạo|L25 hiện tâm khi niệm. L50 nếu đã đặt dương kình lên đích được dời tâm một lần tối đa 1 ô trước 0,35s cuối. L75 dư chấn giữ tâm đã dời. L100 có thể bỏ đẩy vành trước nhả.|
|07 Chuyên tinh|L75, chọn trước phiên · Xé Trời · kéo ngón theo tuyến 6×1,5 từ tâm về phía chủ trong 0,6s, mỗi thân một X, bỏ ghìm và dư chấn, giữ hệ số nhiệt. Ưu tiên ngắt khi kịp, nếu không xét né rồi đỡ.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Ưu tiên ngắt khi kịp, nếu không xét né rồi đỡ. Chọn hướng để không đẩy địch khỏi vùng của đồng minh.|
|10 Dấu hiệu|Hai vành tâm và ngoài, vân tay thứ hai chỉ khi đã bốc. Báo khóa tâm trước 0,35s cuối.|
|11 Kiểm tra|Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Thay Thái Dương Phần Thiên trong bản đề xuất. Chờ duyệt. Không kích hoạt trong game.|

<a id="p02"></a>

## Tàng Phong · P02

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Mộc · Ý tưởng · HOLD_ALIAS.|
|02 Học|R2 / R12 / R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R2 · 5,6 / 5,4545 / 5,303 / 5,1515 / 5<br>R12 · 5 / 4,9152 / 4,8268 / 4,7384 / 4,65<br>R22 · 4,65 / 4,5773 / 4,5015 / 4,4258 / 4,35<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Địch tự vượt vành tâm gió mở một lần tăng tầm đặt F01 thêm 1 ô trong 8s. Hút không tự kích.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi tầm thêm thành dịch tâm trước nhả 0,6 ô.|
|07 Chuyên tinh|L75, chọn trước phiên · Nghịch Phong · chỉ nhận khi địch thoát ra, thời hạn tầm thêm thành 12s.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p04"></a>

## Thừa Thế · P04

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Thổ · Ý tưởng · HOLD_ALIAS.|
|02 Học|R4 / R14 / R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R4 · 48,75 / 52,6894 / 56,7929 / 60,8965 / 65<br>R14 · 65 / 69,7273 / 74,6515 / 79,5758 / 84,5<br>R24 · 84,5 / 90,0152 / 95,7601 / 101,5051 / 107,25<br>Hồi nội 5s · tự động.|
|04 Kích hoạt và kết thúc|Sau đẩy đi đủ 1 ô cho E cùng trục thêm X trong 2s.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Cho E từ đầu đối diện trên cùng trục nhận lực.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p07"></a>

## Thu Ba · P07

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Thủy · Ý tưởng · HOLD_ALIAS.|
|02 Học|R7 / R17 / R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R7 · 7,84 / 7,6364 / 7,4242 / 7,2121 / 7<br>R17 · 7 / 6,8812 / 6,7575 / 6,6337 / 6,51<br>R27 · 6,51 / 6,4082 / 6,3021 / 6,1961 / 6,09<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Gạt thành công cho lần đổi hướng F06 kế trong 3s bỏ chậm nhả.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi miễn trễ lấy chỉnh góc thêm 15°.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p09"></a>

## Hộ Tâm Chưởng · P09

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Thổ · Ý tưởng · HOLD_ALIAS.|
|02 Học|R9 / R19 / R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R9 · 75 / 81,0606 / 87,3737 / 93,6869 / 100<br>R19 · 100 / 107,2727 / 114,8485 / 122,4242 / 130<br>R29 · 130 / 138,4848 / 147,3232 / 156,1616 / 165<br>Hồi nội 8s · tự động.|
|04 Kích hoạt và kết thúc|Đẩy địch ra khỏi tầm 1 ô của đồng đội máu dưới 40% che người đó X trong 2s.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Nếu hai đồng đội đều được cứu, ưu tiên người sắp trúng đòn khác.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p12"></a>

## Chiết Hàn · P12

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Thủy · Ý tưởng · HOLD_ALIAS.|
|02 Học|R12 / R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R12 · 52,5 / 56,7424 / 61,1616 / 65,5808 / 70<br>R22 · 70 / 75,0909 / 80,3939 / 85,697 / 91<br>Hồi nội 5s · tự động.|
|04 Kích hoạt và kết thúc|Địch tự đổi hướng trên băng trên 60° nhận X một lần mỗi vũng. Đẩy cưỡng bức không tính.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Ghi góc theo hai đoạn tự đi, bỏ đoạn do hút.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p14"></a>

## Sương Tích · P14

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Thủy · Ý tưởng · HOLD_ALIAS.|
|02 Học|R14 / R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R14 · 71,25 / 77,0076 / 83,0051 / 89,0025 / 95<br>R24 · 95 / 101,9091 / 109,1061 / 116,303 / 123,5<br>Hồi nội 6s · tự động.|
|04 Kích hoạt và kết thúc|Băng tan tự nhiên tạo khiên X 2s cho đồng đội gần tâm nhất trong 2 ô.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chọn người ở đầu mép băng khi không có ai giữa vũng.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p16"></a>

## Tụ Dương · P16

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Hỏa · Ý tưởng · HOLD_ALIAS.|
|02 Học|R16 / R26. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R16 · 4,48 / 4,3636 / 4,2424 / 4,1212 / 4<br>R26 · 4 / 3,9321 / 3,8614 / 3,7907 / 3,72<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Chưởng chạm hai thân cùng đường rộng 1 dài 6 thu 1 nhiệt. Không tích theo số thân.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Nếu đã đầy, giữ hạn thêm 0,5s một lần mỗi đợt.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p18"></a>

## Dẫn Khí · P18

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Mộc · Ý tưởng · HOLD_ALIAS.|
|02 Học|R18 / R28. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R18 · 10,08 / 9,8182 / 9,5455 / 9,2727 / 9<br>R28 · 9 / 8,8473 / 8,6882 / 8,5291 / 8,37<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Gom được hai thân từ hai phía cho phép đặt tâm băng F08 kế trong 3s lệch 1 ô theo hướng lực.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Dùng hướng ngược khi đồng đội vừa đặt mưa sau lưng.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p22"></a>

## Nghịch Thủy · P22

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Thủy · Ý tưởng · HOLD_ALIAS.|
|02 Học|R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R22 · 82,5 / 89,1667 / 96,1111 / 103,0556 / 110<br>Hồi nội 7s · tự động.|
|04 Kích hoạt và kết thúc|Tự lùi ra khỏi băng sau đỡ cho E kế trong 2s thêm X lên nguồn đòn.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi X thành kéo dài chậm sẵn có của băng thêm 0,4s trên đúng nguồn.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p24"></a>

## Cốt Hỏa · P24

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Hỏa · Ý tưởng · HOLD_ALIAS.|
|02 Học|R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R24 · 101,25 / 109,4318 / 117,9545 / 126,4773 / 135<br>Hồi nội 9s · tự động.|
|04 Kích hoạt và kết thúc|Vật dẫn tự hết dấu khi còn sống nhận X. Truyền thành công tiêu dấu, mất phần này.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chọn xả sớm 60% X bằng bỏ vật dẫn khi còn 0,5s.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Không có tầm niệm riêng. Giữ đúng thế hệ nguồn, đổi đích trước lúc tiêu để cắt liên kết.|
|10 Dấu hiệu|Hiện hạn trên đúng thân đang giữ dấu.|
|11 Kiểm tra|Cho đích chết rồi tái sinh cùng mã trước lúc nhận. Không mang quyền cũ sang đời mới. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p26"></a>

## Tĩnh Hải · P26

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Thổ · Ý tưởng · HOLD_ALIAS.|
|02 Học|R26. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R26 · 11,2 / 10,9091 / 10,6061 / 10,303 / 10<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Đứng yên hết một lần co vành cho kháng đẩy 50% trong 2s. Bị kéo mất quyền.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Sai lệch vị trí trong nửa ô vẫn giữ quyền, không tự dời chân.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p28"></a>

## Tản Nhiệt · P28

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Hỏa · Ý tưởng · HOLD_ALIAS.|
|02 Học|R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R29 · 112,5 / 121,5909 / 131,0606 / 140,5303 / 150<br>Hồi nội 10s · tự động.|
|04 Kích hoạt và kết thúc|Khi đủ 3 nhiệt, chưởng đơn kế trong 3s có thể tiêu 1 đổi X lên khiên đích. Giữ nếu sắp dùng F29.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Giới hạn trừ nhiệt ở phần chắn còn thật, không tiêu nếu khiên đã vỡ.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p30"></a>

## Vạn Lưu · P30

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Mộc · Ý tưởng · HOLD_ALIAS.|
|02 Học|R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R30 · 142,5 / 154,0152 / 166,0101 / 178,0051 / 190<br>Hồi nội 16s · tự động.|
|04 Kích hoạt và kết thúc|Một thân đi qua cả vành gió và mép lạnh của chủ trong 2s bị chưởng kế thêm X trong 2s. Không đẩy lần nữa.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Cho đổi thứ tự hai mép, vẫn yêu cầu chính một thân đi qua.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Tính quãng đi thật. Miễn đẩy không thành tổn thương.|
|09 AI và khắc chế|Không có tầm niệm riêng. Kiểm tra thân thật trên tuyến khi chạm.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|
