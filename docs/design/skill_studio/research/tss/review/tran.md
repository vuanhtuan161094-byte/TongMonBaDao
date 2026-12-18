# Trận Tu · 29 thẻ

[TSS07 · Tự chiến và phối hợp](../myth/tran.md) · Chỉ hiện **Né** khi xét né thành công. Không mặc định chạy khỏi vùng.

[12 phái](../README.md) · [Luật chung 12 mục](luat.md) · [Đối kháng](doikhang.md)

Mỗi chủ tối đa ba mắt trong 6 ô, 20% HP tối đa chủ mỗi mắt, sống 9s. Cạnh nối hai mắt cách nhau từ 1 đến 6 không bị chắn. Miền cần đủ ba cạnh và diện tích ít nhất 1 ô vuông. Mất mắt hủy cạnh kề ngay. Mỗi mắt thu chứa 200% công. Dời mắt không tính địch vượt biên. F20 dùng bốn trụ riêng, không yêu cầu phải có ba mắt. Không dùng lại quyền chặn lao của Cửu Cung.

- **Săn bầy** · Dựng hai mắt trước để có cạnh hữu dụng, chỉ đặt mắt thứ ba nếu bầy còn ở đó. Đội cần HP thì dùng mắt thu.
- **Boss** · Giữ một cạnh qua đường di chuyển và một mắt sau đội. Đừng thu hết miền trước đợt hồi cần thiết.
- **Đấu người** · Đối thủ phá mắt, ưu tiên dời điểm phục hồi diện tích. Không tính dời mắt là dịch chuyển địch.
- **Phép thử** · Ba điểm (0,0), (2,0), (4,0) cho diện tích 0. Dời điểm cuối đến (4,1) cho diện tích 1, kiểm lại chiều dài cạnh.

- **Tiên** · F01 • Hai mắt sát nối nhau tạo chậm 15% trong 1s ở lần qua đầu, không cộng chậm mạnh hơn.
- **Thần** · F08 • Được đánh dấu cả hai chiều trên một cạnh với mức chậm giảm về 20%, vẫn một lần mỗi thân.

[E](#e) · [F01](#f01) · [F03](#f03) · [F05](#f05) · [F06](#f06) · [F07](#f07) · [F08](#f08) · [F10](#f10) · [F11](#f11) · [F13](#f13) · [F15](#f15) · [F19](#f19) · [F20](#f20) · [F21](#f21) · [F27](#f27) · [F29](#f29) · [P02](#p02) · [P04](#p04) · [P07](#p07) · [P09](#p09) · [P12](#p12) · [P14](#p14) · [P16](#p16) · [P18](#p18) · [P22](#p22) · [P24](#p24) · [P26](#p26) · [P28](#p28) · [P30](#p30)

<a id="e"></a>

## Điểm Tinh Bút · E

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Đánh thường · Kim · Đề xuất.|
|02 Học|R1 / R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R1 · 84,075 / 90,8689 / 97,946 / 105,023 / 112,1<br>R11 · 112,1 / 123,2467 / 134,8578 / 146,4689 / 158,08<br>R21 · 158,08 / 173,3376 / 189,2309 / 205,1242 / 221,0175<br>Chu kỳ 1,25s · 0,4I + 0,6I.|
|04 Kích hoạt và kết thúc|Đánh đơn 5 ô ghi điểm dự kiến 3s. Tiên hiển thị cạnh có thể nối, Thần chọn đỉnh khép miền theo vị trí thật, không tự sinh mắt.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Ưu tiên điểm hoàn thiện miền thay điểm sát địch khi còn hai mắt.|
|07 Chuyên tinh|L75, chọn trước phiên · Thám Đồ · tầm 6, lực 85% X và điểm tồn tại thêm 1s.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Dựng góc có đường rút, bảo vệ đỉnh yếu nhất. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Tách nhịp chuẩn bị và cửa chạm.|
|11 Kiểm tra|Thử tăng tốc vượt sàn 0,25s. Không chồng lượt hoặc đổi kết quả sau cam kết. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f01"></a>

## Sát Nhãn · F01

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Hỏa · Đề xuất.|
|02 Học|R1 / R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R1 · 126 / 136,1818 / 146,7879 / 157,3939 / 168<br>R11 · 168 / 185,0715 / 202,8543 / 220,6372 / 238,42<br>R21 · 238,42 / 265,1812 / 293,0575 / 320,9337 / 348,81<br>Hồi chiêu 3s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Đặt mắt cách 6, chạm X bán kính 1,5, chậm 20% trong vùng đó 2s. Địch phá mắt dừng chậm.|
|05 Biến cố|Khi dựng được cạnh đầu tiên, 25% xuất hiện bóng mắt 1,5s ở trung điểm, được dùng làm điểm đến F03. Không tính là mắt sống.|
|06 Thành thạo|L50 · Đặt mắt không gây lực để tránh phá trạng thái ngủ, thêm 1s tuổi.|
|07 Chuyên tinh|L75, chọn trước phiên · Phục Nhãn · không gây lực lúc đặt, sau 1s gây X nếu mắt sống, tăng bán kính lên 2.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|So số thân còn ở trong hình khi trả lực. Từng thân có quyền né tự xét độc lập.|
|10 Dấu hiệu|Đánh dấu hướng và thời điểm khép vùng.|
|11 Kiểm tra|Cho bốn thân cùng ở trong vùng. Không bỏ thân thứ tư, không trả hai lần vì chạm hai mép. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f03"></a>

## Di Tinh · F03

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Thủy · Đề xuất.|
|02 Học|R3 / R13 / R23. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R3 · 5,6 / 5,4545 / 5,303 / 5,1515 / 5<br>R13 · 5 / 4,9152 / 4,8268 / 4,7384 / 4,65<br>R23 · 4,65 / 4,5773 / 4,5015 / 4,4258 / 4,35<br>Hồi chiêu xem dãy CD · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Dời mắt chưa khóa tối đa 2 ô tới điểm trống trong 6. Giữ tuổi và HP, hủy nếu mắt vỡ.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Dời qua góc hẹp theo hai đoạn, tổng không quá 2 ô.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Dựng góc có đường rút, bảo vệ đỉnh yếu nhất. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Mắt thực, cạnh đang nối, quỹ ở từng mắt.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f05"></a>

## Thu Nhãn · F05

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Thổ · Đề xuất.|
|02 Học|R5 / R15 / R25. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R5 · 120 / 129,697 / 139,798 / 149,899 / 160<br>R15 · 160 / 171,6364 / 183,7576 / 195,8788 / 208<br>R25 · 208 / 221,5758 / 235,7172 / 249,8586 / 264<br>Hồi chiêu 8s · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Thu một mắt còn sống, che người ở gần mắt nhất trong 2 ô bằng X nhân tỷ lệ máu mắt còn lại trong 2s.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Thu mắt thấp máu nhất khi hai mắt cùng giữ một bạn.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|So thời điểm đòn tới với lúc đỡ sẵn sàng. Đòn đến sau khi hết hạn xuyên lớp đỡ này.|
|10 Dấu hiệu|Hiện phần quỹ còn thật và hướng hở.|
|11 Kiểm tra|Đổi nguồn từ trước mặt sang bên hông ngay trước tiếp xúc. Đỡ không được vượt phạm vi ghi trên thẻ. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f06"></a>

## Tái Nối · F06

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Kim · Đề xuất.|
|02 Học|R6 / R16 / R26. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R6 · 6,72 / 6,5455 / 6,3636 / 6,1818 / 6<br>R16 · 6 / 5,8982 / 5,7921 / 5,6861 / 5,58<br>R26 · 5,58 / 5,4927 / 5,4018 / 5,3109 / 5,22<br>Hồi chiêu xem dãy CD · 0,10 + 0,20s.|
|04 Kích hoạt và kết thúc|Sau mất đỉnh hoặc khi còn hai mắt ngoài tầm nối thường, ghép lại hai mắt còn sống trong khoảng tới 7 ô trong 3s nếu thông. Không hồi đỉnh hoặc trả lực cạnh cũ.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Cho rút nối sớm khi mắt thứ ba xuất hiện, không tạo đăng ký trùng.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Dựng góc có đường rút, bảo vệ đỉnh yếu nhất. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Mắt thực, cạnh đang nối, quỹ ở từng mắt.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f07"></a>

## Đoạn Mạch · F07

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Kim · Đề xuất.|
|02 Học|R7 / R17 / R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R7 · 215,625 / 233,0492 / 251,1995 / 269,3497 / 287,5<br>R17 · 287,5 / 335,2285 / 384,9457 / 434,6628 / 484,38<br>R27 · 484,38 / 510,4745 / 537,6564 / 564,8382 / 592,02<br>Hồi chiêu 7s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Phóng X dọc một cạnh rộng 1, kiểm lúc nhả. Phá một đầu trước nhả để hủy.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Dồn tia vào nửa cạnh có địch, tăng rộng lên 1,4.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Dựng góc có đường rút, bảo vệ đỉnh yếu nhất. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Mắt thực, cạnh đang nối, quỹ ở từng mắt.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Đã đổi hệ số trong [bảng hiệu chỉnh](doikhang.md#he-so). Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f08"></a>

## Giới Tuyến · F08

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Thủy · Đề xuất.|
|02 Học|R8 / R18 / R28. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R8 · 7,84 / 7,6364 / 7,4242 / 7,2121 / 7<br>R18 · 7 / 6,8812 / 6,7575 / 6,6337 / 6,51<br>R28 · 6,51 / 6,4082 / 6,3021 / 6,1961 / 6,09<br>Hồi chiêu xem dãy CD · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Chọn cạnh và chiều vào trong 4s. Qua đúng chiều chậm 35% 1,5s, mỗi thân một lần. Đi ngược an toàn.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi hướng vào thành hướng thoát trước khi có lần vượt đầu.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Dựng góc có đường rút, bảo vệ đỉnh yếu nhất. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Mắt thực, cạnh đang nối, quỹ ở từng mắt.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f10"></a>

## Vạn Tượng Tru Tiên Trận · F10

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Hỏa · Đề xuất.|
|02 Học|R10 / R20 / R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R10 · 138,75 / 149,9621 / 161,6414 / 173,3207 / 185<br>R20 · 185 / 198,4545 / 212,4697 / 226,4848 / 240,5<br>R30 · 240,5 / 256,197 / 272,548 / 288,899 / 305,25<br>Hồi chiêu 24s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Khóa ba mắt, thu lần lượt ba cạnh vào trọng tâm cách 0,4s, mỗi dải quét X mỗi thân một lần. Mất đỉnh hủy cạnh liên quan, kết thu các mắt còn lại. Nhân thu cạnh theo giờ. Tiên chọn đỉnh bắt đầu. Thần khi mất mắt giữa quá trình, cạnh đối còn sống vẫn được thu vào trọng tâm cũ một lần.|
|05 Biến cố|Miền có ba địch lúc khóa có 30% thu ngược cạnh dài nhất sau cùng. Không tạo cạnh thứ tư.|
|06 Thành thạo|L50 cho bỏ cạnh đầu nếu trống để thu sớm 0,2s. L75 giữ một mắt thay vì thu hết, bỏ phần lực của cạnh cuối.|
|07 Chuyên tinh|L75, chọn trước phiên · Địa Võng · cả ba cạnh thu cùng lúc, mỗi thân tối đa 1,6X toàn đợt. Phá một mắt sớm để mất hai cạnh.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Phá một mắt sớm để mất hai cạnh. Dựng góc có đường rút, bảo vệ đỉnh yếu nhất.|
|10 Dấu hiệu|Báo lúc nhả và nhịp chạm. Chỉ hiện «Né» khi thật sự né, giữ nguyên vị trí.|
|11 Kiểm tra|Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f11"></a>

## Phược Địa · F11

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Mộc · Đề xuất.|
|02 Học|R9 / R19 / R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R9 · 135 / 145,9091 / 157,2727 / 168,6364 / 180<br>R19 · 180 / 193,0909 / 206,7273 / 220,3636 / 234<br>R29 · 234 / 249,2727 / 265,1818 / 281,0909 / 297<br>Hồi chiêu 11s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Canh cạnh 3s, lần vượt hợp lệ đầu mỗi thân nhận X và thử trói 0,8s. Đã đặt F08 thì theo chiều đó.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chỉ trói lần đầu kẻ lao tới, bỏ qua địch đi chậm.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Dựng góc có đường rút, bảo vệ đỉnh yếu nhất. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Mắt thực, cạnh đang nối, quỹ ở từng mắt.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f13"></a>

## Sinh Nhãn · F13

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Mộc · Đề xuất.|
|02 Học|R11 / R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R11 · 67,5 / 72,9545 / 78,6364 / 84,3182 / 90<br>R21 · 90 / 96,5455 / 103,3636 / 110,1818 / 117<br>Hồi chiêu 4s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Đặt mắt thu cạnh đồng minh trong 6. Mỗi giây có đồng minh thiếu máu trong 2 ô tích X tới đầy, không tự hồi.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đặt mắt khi đồng minh sắp vào vòng, chưa có ai thì chưa tích.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Dựng góc có đường rút, bảo vệ đỉnh yếu nhất. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Mắt thực, cạnh đang nối, quỹ ở từng mắt.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f15"></a>

## Dẫn Mạch · F15

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Mộc · Đề xuất.|
|02 Học|R13 / R23. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R13 · 116,25 / 125,6439 / 135,4293 / 145,2146 / 155<br>R23 · 155 / 166,2727 / 178,0152 / 189,7576 / 201,5<br>Hồi chiêu 8s · 0,25 + 0,25s.|
|04 Kích hoạt và kết thúc|Chuyển tối đa X quỹ qua một cạnh vào mắt còn chỗ, trừ đúng phần nhận. Mắt sát giữ được quỹ chuyển.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Dừng chuyển ở nửa quỹ để giữ sức hồi tại mắt nguồn.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Dựng góc có đường rút, bảo vệ đỉnh yếu nhất. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Mắt thực, cạnh đang nối, quỹ ở từng mắt.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f19"></a>

## Tụ Sinh · F19

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Mộc · Đề xuất.|
|02 Học|R12 / R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R12 · 180 / 194,5455 / 209,697 / 224,8485 / 240<br>R22 · 240 / 257,4545 / 275,6364 / 293,8182 / 312<br>Hồi chiêu 9s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Rút tối đa X từ một mắt để hồi một đồng minh trong 3 ô từ nó. Nếu hai người cùng nguy ưu tiên người sẽ trúng trước.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Cho chia một khoản theo hai người sát mắt, không tăng tổng.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Dựng góc có đường rút, bảo vệ đỉnh yếu nhất. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Mắt thực, cạnh đang nối, quỹ ở từng mắt.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f20"></a>

## Tứ Trụ Táng Thiên Quan · F20

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Thủy · Đề xuất.|
|02 Học|R20 / R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R20 · 176,25 / 190,4924 / 205,3283 / 220,1641 / 235<br>R30 · 235 / 252,0909 / 269,8939 / 287,697 / 305,5<br>Hồi chiêu 22s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Thay thế Cửu Cung trong bản thử. Đặt tâm cách 5 ô. Bốn trụ tạm nằm ở góc vuông cạnh 4, mọc lần lượt sau 0/0,2/0,4/0,6s, HP mỗi trụ bằng 8% HP chủ. Tại 1,2s nếu cả bốn còn sống, mọi địch trong hình vuông chịu X, riêng thân gần tâm nhất thử bị phong vào quan trong 0,8s. Vẫn nhận sát thương, không thể đi hay nhả F mới. Phá một trụ giải ngay, hủy nắp chưa rơi. Chỉ ba trụ lúc 1,2s thì đánh 0,5X trong tam giác, không khóa. Ít hơn thì tan. Boss miễn vẫn chịu lực vùng. Trụ không phải mắt thường.|
|05 Biến cố|Khi đủ bốn trụ, 25% hiện Huyền Quan. Nắp thứ hai đóng sau 0,45s, chuyển 35% X sang nhịp sau. Không kéo dài thời gian phong ấn. Hai nắp chung một quyền khóa.|
|06 Thành thạo|Tiên dựng theo giờ. L50 chọn góc đầu. L75 phát hiện trước vị trí không thể dựng và bỏ cam kết. Thần có thể xoay toàn hình 45° trước đặt, cho đồng đội phá trụ bằng lệnh giải, không thưởng phá. Hết sau 2s.|
|07 Chuyên tinh|L75, chọn trước phiên · Quan Hành · cạnh còn 3, tâm đi theo đích tối đa 1 ô trong 0,4s đầu, chỉ sinh trụ sau khi tâm dừng, toàn bộ lịch lùi 0,4s. Lướt qua góc hoặc dồn phá trụ yếu.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Lướt qua góc hoặc dồn phá trụ yếu. Dựng góc có đường rút, bảo vệ đỉnh yếu nhất.|
|10 Dấu hiệu|Bốn góc hiện máu trụ và đường thoát. Chỉ báo quan khóa khi thân thực bị giữ.|
|11 Kiểm tra|Đã thử riêng các xác suất mất trụ trong bảng đối kháng. Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Có trong tập hành động mô phỏng giản lược.|
|12 Quyết định|Thay Cửu Cung Phong Tuyệt Trận trong bản đề xuất. Chờ duyệt. Không kích hoạt trong game.|

<a id="f21"></a>

## Phản Chiếu · F21

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Thổ · Đề xuất.|
|02 Học|R21. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R21 · 195 / 210,7576 / 227,1717 / 243,5859 / 260<br>Hồi chiêu 13s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Bọc mắt bị nhắm bằng khiên X 3s. Địch đổi mục tiêu, không dời khiên.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi khiên bảo vệ mắt sang mắt kề khi địch chưa ra tay, mất 25% dư.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|So thời điểm đòn tới với lúc đỡ sẵn sàng. Đòn đến sau khi hết hạn xuyên lớp đỡ này.|
|10 Dấu hiệu|Hiện phần quỹ còn thật và hướng hở.|
|11 Kiểm tra|Đổi nguồn từ trước mặt sang bên hông ngay trước tiếp xúc. Đỡ không được vượt phạm vi ghi trên thẻ. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f27"></a>

## Tinh Hà · F27

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Kim · Đề xuất.|
|02 Học|R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R27 · 236,25 / 255,3409 / 275,2273 / 295,1136 / 315<br>Hồi chiêu 17s · 0,40 + 0,30s.|
|04 Kích hoạt và kết thúc|Phóng dọc hai cạnh kề rộng 1, cùng thời điểm. Địch ở giao chỉ nhận một X. Dùng khi bị ép vào đỉnh.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chọn hai cạnh có giao nguy hiểm nhất, bỏ cạnh thứ hai nếu đỉnh đã vỡ.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Dựng góc có đường rút, bảo vệ đỉnh yếu nhất. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Mắt thực, cạnh đang nối, quỹ ở từng mắt.|
|11 Kiểm tra|Thử mất mục tiêu tại lúc cam kết và sau khi nhả. Chỉ lần sau mới giữ chi phí đã trả. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="f29"></a>

## Thái Sơ Vạn Linh Trận · F29

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Chủ động · Mộc · Đề xuất.|
|02 Học|R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R29 · 367,5 / 397,197 / 428,1313 / 459,0657 / 490<br>Hồi chiêu 25s · 0,55 + 0,40s.|
|04 Kích hoạt và kết thúc|Trong miền còn kín rút tối đa X quỹ tổng chia theo HP thiếu, phần dư giữ lại. Không chia nếu mọi người đầy máu. Thần trừ theo từng lượt hồi thật, không kéo người ngoài vào sổ. Mất một mắt ngay trước nhịp phải kiểm miền lại.|
|05 Biến cố|Có ba mắt đầy trên nửa quỹ có 40% cho giữ 25% phần định xả tới sau 0,6s, chia lại theo thiếu máu mới. Mất miền hủy lượt hai, phần chưa lấy ở lại mắt.|
|06 Thành thạo|L50 ưu tiên người sắp bị nhắm khi ngang thiếu hụt. L75 cho từ chối giữ quỹ khi dự kiến mất đỉnh.|
|07 Chuyên tinh|L75, chọn trước phiên · Phản Sinh · chỉ xả 65% X, dùng được trên đoạn giữa hai mắt thu khi mất miền, đồng đội phải đứng cách đoạn dưới 1 ô. Phá tiếp một mắt.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Phá tiếp một mắt. Dựng góc có đường rút, bảo vệ đỉnh yếu nhất.|
|10 Dấu hiệu|Báo lúc nhả và nhịp chạm. Chỉ hiện «Né» khi thật sự né, giữ nguyên vị trí.|
|11 Kiểm tra|Thử nhánh thường và hiếm riêng, giải trừ giữa hai nhịp. Không dùng lại lực đã tiêu. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p02"></a>

## Địa Lợi · P02

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Thổ · Đề xuất.|
|02 Học|R2 / R12 / R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R2 · 45 / 48,6364 / 52,4242 / 56,2121 / 60<br>R12 · 60 / 64,3636 / 68,9091 / 73,4545 / 78<br>R22 · 78 / 83,0909 / 88,3939 / 93,697 / 99<br>Hồi nội 5s · tự động.|
|04 Kích hoạt và kết thúc|Địch ở liên tục trong miền 2s cho lần phóng cạnh kế trúng nó trong 2s thêm X. Mất miền xóa đếm.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Giữ đếm khi địch đứng trên cạnh trong sai số 0,05 ô nhưng chưa ra ngoài.|
|07 Chuyên tinh|L75, chọn trước phiên · Thủ Địa · bỏ X, bù một lần miễn xóa đếm khi đối phương rời miền dưới 0,3s, không tính thời gian ngoài.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Không có tầm niệm riêng. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p04"></a>

## Lưu Đồ · P04

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Thủy · Đề xuất.|
|02 Học|R4 / R14 / R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R4 · 6,72 / 6,5455 / 6,3636 / 6,1818 / 6<br>R14 · 6 / 5,8982 / 5,7921 / 5,6861 / 5,58<br>R24 · 5,58 / 5,4927 / 5,4018 / 5,3109 / 5,22<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Dời đúng điểm E vừa dự kiến trong bán kính 0,5 cho mắt thêm 1s tuổi một lần.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Cho chọn dời tới đúng hướng điểm ghi nếu ô cũ vừa bị chiếm, lệch tối đa 0,25.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Không có tầm niệm riêng. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p07"></a>

## Hồi Cục · P07

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Thổ · Đề xuất.|
|02 Học|R7 / R17 / R27. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R7 · 60 / 64,8485 / 69,899 / 74,9495 / 80<br>R17 · 80 / 85,8182 / 91,8788 / 97,9394 / 104<br>R27 · 104 / 110,7879 / 117,8586 / 124,9293 / 132<br>Hồi nội 7s · tự động.|
|04 Kích hoạt và kết thúc|Mắt bị địch phá khi miền đang kín cho chủ khiên X trong 2s. Tự thu không tính.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chuyển khiên cho người gần mắt đã mất nhất trong 1,5 ô.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p09"></a>

## Định Biên · P09

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Thổ · Đề xuất.|
|02 Học|R9 / R19 / R29. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R9 · 52,5 / 56,7424 / 61,1616 / 65,5808 / 70<br>R19 · 70 / 75,0909 / 80,3939 / 85,697 / 91<br>R29 · 91 / 96,9394 / 103,1263 / 109,3131 / 115,5<br>Hồi nội 5s · tự động.|
|04 Kích hoạt và kết thúc|Sau lần vượt thật, chỉ xét lại khi ra xa ít nhất 0,5 ô rồi quay về. Lần quay hợp lệ thêm X trên một cạnh đang phát.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chỉ cho quay lại sau đủ quãng đường kể cả từng bước rất nhỏ.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Không có tầm niệm riêng. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p12"></a>

## Thiên Cơ · P12

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Kim · Đề xuất.|
|02 Học|R12 / R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R12 · 63,75 / 68,9015 / 74,2677 / 79,6338 / 85<br>R22 · 85 / 91,1818 / 97,6212 / 104,0606 / 110,5<br>Hồi nội 8s · tự động.|
|04 Kích hoạt và kết thúc|Một cạnh vừa nối lại có địch đứng trên đó cho F07 kế trong 2s thêm X trên cạnh này.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Giữ X cho tới khi kẻ đứng trên cạnh đầu tiên đổi hướng trong hạn.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Không có tầm niệm riêng. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p14"></a>

## Huyền Môn · P14

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Thủy · Đề xuất.|
|02 Học|R14 / R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R14 · 7,84 / 7,6364 / 7,4242 / 7,2121 / 7<br>R24 · 7 / 6,8812 / 6,7575 / 6,6337 / 6,51<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Địch tự đi ngược chiều F08 cho đổi chiều một lần trong 1s khi cạnh còn hiệu lực. Không xóa danh sách đã trúng.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Thu ngắn chiều cấm về nửa cạnh đổi quyền quay lại lần hai, không xóa danh sách thân.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Không có tầm niệm riêng. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p16"></a>

## Hữu Ích · P16

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Mộc · Đề xuất.|
|02 Học|R16 / R26. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R16 · 5,6 / 5,4545 / 5,303 / 5,1515 / 5<br>R26 · 5 / 4,9152 / 4,8268 / 4,7384 / 4,65<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Hồi thật từ mắt cho lần tích kế của mắt thu gần nhất thêm 40% công trong 3s. Hồi thừa không tính.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chuyển thưởng tới mắt còn chỗ thật, không đổ vào mắt đầy.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Không có tầm niệm riêng. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p18"></a>

## Mộc Tủy · P18

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Mộc · Đề xuất.|
|02 Học|R18 / R28. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R18 · 56,25 / 60,7955 / 65,5303 / 70,2652 / 75<br>R28 · 75 / 80,4545 / 86,1364 / 91,8182 / 97,5<br>Hồi nội 6s · tự động.|
|04 Kích hoạt và kết thúc|Mắt thu bị phá chuyển tối đa X quỹ dư sang mắt kề còn sống theo cạnh ngay trước phá. Không sinh thêm quỹ.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chọn mắt nhận có đường tới người cần cứu ngắn nhất trong các cạnh cũ.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Không có tầm niệm riêng. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p22"></a>

## Cân Bằng · P22

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Thổ · Đề xuất.|
|02 Học|R22. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|CD · R22 · 8,96 / 8,7273 / 8,4848 / 8,2424 / 8<br>Hồi nội xem dãy CD · tự động.|
|04 Kích hoạt và kết thúc|Chuyển đầy mắt sát cho mắt đó giảm 25% đòn trực tiếp kế trong 2s. Không nhân qua chuyển lại.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi giảm đòn trực tiếp thành giảm cùng mức một đòn vùng.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Không có tầm niệm riêng. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p24"></a>

## Bế Trận · P24

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Kim · Đề xuất.|
|02 Học|R24. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R24 · 86,25 / 93,2197 / 100,4798 / 107,7399 / 115<br>Hồi nội 8s · tự động.|
|04 Kích hoạt và kết thúc|Giữ miền kín 3s cho F21 kế trong 2s thêm X tại giao hai cạnh, không nhân hai.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Giữ phần giao bằng cách hủy một dải trước nhả, không nhân X.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Không có tầm niệm riêng. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p26"></a>

## Tam Tài · P26

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Mộc · Đề xuất.|
|02 Học|R26. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R26 · 93,75 / 101,3258 / 109,2172 / 117,1086 / 125<br>Hồi nội 9s · tự động.|
|04 Kích hoạt và kết thúc|Ba đồng đội khác nhau thực nhận hồi cùng đợt cho chủ khiên X 2s.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Chia khiên cho một người trong ba người có máu thấp nhất thay chủ.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p28"></a>

## Ngược Dòng · P28

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Thủy · Đề xuất.|
|02 Học|R28. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R28 · 116,25 / 125,6439 / 135,4293 / 145,2146 / 155<br>Hồi nội 10s · tự động.|
|04 Kích hoạt và kết thúc|Một thân rời rồi vào lại miền từ cạnh khác trong 2s chịu X tại lần vào. Di chuyển đỉnh không kích.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi lực lấy chậm 30% trong 1s nếu kẻ vào lại đang lao, không cộng chậm.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Không có tầm niệm riêng. Phá đỉnh trước khi đối thủ thu cạnh.|
|10 Dấu hiệu|Báo điều kiện đã đạt, ẩn khi hết quyền.|
|11 Kiểm tra|Gửi lại cùng mã sự kiện hai lần. Không tăng hai lần hoặc kéo dài hạn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|

<a id="p30"></a>

## Nhãn Tâm · P30

|Mục|Nội dung|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Thổ · Đề xuất.|
|02 Học|R30. [Điều kiện chung](luat.md). Chưa gán nguồn hoặc chi phí.|
|03 Thông số|X · R30 · 165 / 178,3333 / 192,2222 / 206,1111 / 220<br>Hồi nội 18s · tự động.|
|04 Kích hoạt và kết thúc|Khi mất hai mắt do địch trong 1s giữ mắt cuối bằng khiên X 3s. Cả ba mất không phục dựng.|
|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|
|06 Thành thạo|L50 · Đổi khiên cuối thành kéo tuổi mắt 1,5s nếu nó chưa bị nhắm.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Dời mắt không tính cắt cạnh. Trụ quan có vòng đời độc lập với mắt.|
|09 AI và khắc chế|Không có tầm niệm riêng. Dùng đòn mồi trước đòn nặng để ép tiêu quyền đỡ.|
|10 Dấu hiệu|Đổi màu quỹ khi thực sự ngăn được lực.|
|11 Kiểm tra|Thử cùng một đòn qua hai lớp đỡ. Chỉ tính phần chủ thực ngăn. Chưa đo riêng trong đấu tay đôi.|
|12 Quyết định|Chờ duyệt. Không kích hoạt trong game.|
