# Chú Tu · 29 kỹ năng

[Tra 12 kho](README.md) · [Quy tắc đọc thẻ và điều kiện học](quy-tac.md) · [Ý tưởng ban đầu](schools.md)

Một khế địch và một khế hộ mỗi chủ, duy trì tối đa 8s trong 7 ô thấy được. Người đỡ mặc định là chủ. Ghi chi thành tối đa 3 khoản, mỗi lần chi có mã riêng. Chia sau chắn trước nợ, trừ khỏi người được cứu đúng phần thực chuyển, giữ người đỡ trên 30% HP tối đa, không chia lại. Quỹ bảo hộ không phải HP đã mất.

Hộ Mệnh Tiên tự đóng nếu đòn kế quan sát được sẽ đẩy người đỡ xuống dưới ngưỡng an toàn, Thần có thể dùng F29 bảo toàn phần chưa chi. Thử hai khế ngược chiều, nhận 100 chia 25 thì hai bên chịu 75 và 25 trước nợ, tổng vẫn 100. F01 rồi F07 phạt chi, F13 và F15 bảo vệ người sắp bị tập kích.

## Cách dùng trong trận

- **Săn bầy** · Yểm kẻ thật sự chi linh lực, dành hộ cho người bị nhắm. Solo không giả lập đồng đội để chia.
- **Boss** · Nếu Boss không chi, dùng Thính Chú và ngắt, giữ quỹ cho đòn lớn. Đừng chia sát ngưỡng chết.
- **Đấu người** · Cắt tầm là cách thoát khế. Khi sắp bị kéo xa, chọn đóng lấy khiên trước khi mất quyền.
- **Phép thử** · Người đỡ 320/1.000 HP, phần dự kiến 75. Chỉ chuyển tối đa 20, trả 55 chưa chuyển về người chịu gốc.

## Tiến hóa

- **Tiên** · F01 • Được giữ khoản đầu thêm 1s khi khế hết giờ tự nhiên, chỉ dùng F07 lên đúng đích trong tầm.
- **Thần** · F13 • Khi đóng vì vượt tầm, nếu còn quỹ chuyển tối đa 20% phần dư thành khiên 1s cho đồng đội. Không đi cùng F29.

X tính theo % công. Mỗi dãy bắt đầu bằng mốc cảnh giới rồi đến giá trị cấp 1 → 100. Nhịp tính bằng giây. Cột cuối cho biết thời gian niệm + hồi thân. Mã M dẫn về cơ chế cũ, dấu gạch ngang là ý tưởng bổ sung. U của Minh Sổ nhân vào 25% công thưởng, không nhân số khoản.

## Đánh thường

|Kỹ năng · hệ|Cách dùng và giới hạn|Tiến triển|Nhịp|Niệm + hồi|
|---|---|---|---|---|
|**E · Vấn Danh**<br>Thủy · M157|Ấn đơn 5 ô ghi nguồn đòn trực tiếp kế trong 3s. Tiên chọn đồng đội trong 5 làm người nhận cảnh báo, Thần đổi sau khi đóng lượt cũ.|X<br>R1　73,5→98<br>R11　98→127,4<br>R21　127,4→161,7|1,2|0,4I + 0,6I|

## 15 chủ động

|Kỹ năng · hệ|Cách dùng và giới hạn|Tiến triển|Nhịp|Niệm + hồi|
|---|---|---|---|---|
|**F01 · Trưng Linh**<br>Thủy · M161|Gắn khế địch trong 6 gây X. Mỗi lần địch thật trả linh lực ghi một khoản. Không ghi chi bằng HP.|X<br>R1　93,75→125<br>R11　125→162,5<br>R21　162,5→206,25|6|0,25 + 0,25|
|**F03 · Tương Tùy**<br>Thủy · M158|Bước tối đa 3 về phía đồng đội trong khế. Không đuổi nếu mất tầm duy trì.|CD<br>R3　6,72→6<br>R13　6→5,58<br>R23　5,58→5,22|theo cấp|0,10 + 0,20|
|**F13 · Đồng Mệnh**<br>Thổ · M169|Ghép đồng đội khác trong 5 với chủ, mở quỹ X. Khi chưa kích F15 chỉ chia 10% trên một đòn duy nhất, không thay khế đang sống.|X<br>R4　240→320<br>R14　320→416<br>R24　416→528|12|0,25 + 0,25|
|**F05 · Giải Khế**<br>Mộc · M159|Đóng khế hộ của mình trước lần chia kế khi người đỡ gặp nguy. Hủy phần dự trữ, không đảo khoản đã nhận.|CD<br>R5　6,72→6<br>R15　6→5,58<br>R25　5,58→5,22|theo cấp|0,10 + 0,20|
|**F06 · Hoán Vị**<br>Thổ · M160|Đóng sổ chia cũ, đổi người đỡ sang đồng đội cho phép trong 4 cho lần kế. Giữ quỹ còn lại và hạn, không ghép một người hai vai.|CD<br>R6　10,08→9<br>R16　9→8,37<br>R26　8,37→7,83|theo cấp|0,10 + 0,20|
|**F07 · Tổn Chú**<br>Thủy · M162|Rút một khoản trong 6 gây X, kéo dài niệm chưa bắt đầu kế trong 3s thêm 0,25s nếu được phép. Không tác động chiêu tức thì.|X<br>R7　123,75→165<br>R17　165→214,5<br>R27　214,5→272,25|8|0,25 + 0,25|
|**F08 · Thính Chú**<br>Kim · M165|Yểm thân trong 6 suốt 4s. Niệm đầu tiên lộ nhịp và chịu X khi bắt đầu, không tự ngắt.|X<br>R8　112,5→150<br>R18　150→195<br>R28　195→247,5|7|0,25 + 0,25|
|**F15 · Phân Thương**<br>Thổ · M170|Trong 4s chuyển 25% HP sắp mất theo quỹ khế hộ và mức an toàn. Nếu trùng khế ưu tiên quỹ đủ lớn nhất, chỉ chia một lần.|CD<br>R9　11,2→10<br>R19　10→9,3<br>R29　9,3→8,7|theo cấp|0,25 + 0,25|
|**F10 · Vạn Hồn Phệ Linh**<br>Mộc · M164|Tiêu mọi khoản, mỗi khoản hồi X cho đầu khế hộ thiếu máu nhất còn sống. Xét lại sau mỗi lần, dừng khi đầy.|X<br>R10　105→140<br>R20　140→182<br>R30　182→231|24|0,55 + 0,40|
|**F11 · Trầm Ngôn**<br>Thủy · M166|Duy trì 1s lên địch trong 5, đủ thời gian gây X và chậm 25% 2s. Cắt tầm mất hiệu lực.|X<br>R11　213,75→285<br>R21　285→370,5|10|0,25 + 0,25|
|**F19 · Tuyệt Tức Chú**<br>Kim · —|Đánh một địch đang niệm trong 5, nếu có ấn F08 đã phát trong 1s thì thử ngắt. Trễ chỉ gây X.|X<br>R15　195→260<br>R25　260→338|11|0,40 + 0,30|
|**F20 · Cửu U Trấn Hồn Đại Chú**<br>Thủy · M168|Đóng khế địch tuổi ≥3s gây X và giảm công 20% trong 3s nếu hợp lệ. Mất khoản chưa thu, tẩy sớm để tránh.|X<br>R20　285→380<br>R30　380→494|22|0,55 + 0,40|
|**F21 · Câm Phong**<br>Thủy · —|Ấn đất tầm 5 bán kính 2 trong 3s, lần đầu mỗi địch nhả chủ động trong vùng chịu X. Đi ra trước nhả.|X<br>R21　176,25→235|14|0,40 + 0,30|
|**F27 · Tịnh Khế**<br>Mộc · —|Tẩy một bất lợi cho người đã nhận chia thật trong 3s qua ở tầm 5, hồi X nếu thành công.|X<br>R27　228,75→305|16|0,40 + 0,30|
|**F29 · Thái Thượng Hộ Mệnh Chú**<br>Thổ · M172|Chủ động đóng khế hộ còn sống, chuyển phần quỹ chưa dùng tối đa X thành khiên 3s cho người được bảo vệ. Đóng khác lý do không nhận.|X<br>R29　382,5→510|26|0,55 + 0,40|

## 13 nội tại

|Kỹ năng · hệ|Cách dùng và giới hạn|Tiến triển|Nhịp|Niệm + hồi|
|---|---|---|---|---|
|**P02 · Dư Âm**<br>Kim · —|Chạm E đúng nguồn vừa ghi trước hạn cộng X và xóa ghi. Không tự tạo thêm lượt.|X<br>R2　45→60<br>R12　60→78<br>R22　78→99|5|tự động|
|**P04 · Minh Sổ**<br>Kim · M163|Một khoản cho mỗi lần chi. Nếu một chi trả nhiều thành phần cho E kế trong 2s thêm 25% công một lần, không cộng khoản.|U<br>R4　0,6→0,75<br>R14　0,75→0,9<br>R24　0,9→1|không|tự động|
|**P07 · Phản Yểm**<br>Kim · M167|Trả bản sao dị trạng được phép đầu tiên về nguồn địch trong 5 với nửa thời gian. Bản gốc vẫn còn, cấm phản tiếp.|CD<br>R7　13,44→12<br>R17　12→11,16<br>R27　11,16→10,44|theo cấp|tự động|
|**P09 · Mảnh Khế**<br>Thổ · —|Khế địch đứt do vượt tầm cho chủ khiên X 2s. Tự đóng không thưởng.|X<br>R9　56,25→75<br>R19　75→97,5<br>R29　97,5→123,75|7|tự động|
|**P12 · Đồng Tâm**<br>Mộc · —|Người đỡ dưới nửa máu sau chia nhận hồi X nếu còn sống. Không tính đòn trực tiếp mới.|X<br>R12　60→80<br>R22　80→104|7|tự động|
|**P14 · Tri Mệnh**<br>Mộc · M171|Đóng khế khi phần chia bị giới hạn bởi ngưỡng máu người đỡ. Cho người đỡ 20% tốc chạy 1s, không tái chia.|CD<br>R14　8,96→8<br>R24　8→7,44|theo cấp|tự động|
|**P16 · Tiết Linh**<br>Thủy · —|Tiêu khoản thứ ba trong cùng khế cho F11 kế trong 3s rút 0,2s duy trì. Không rút niệm.|CD<br>R16　8,96→8<br>R26　8→7,44|theo cấp|tự động|
|**P18 · Hồi Đáp**<br>Thủy · —|Nếu F11 bị ngắt bởi chính địch đang yểm, E kế lên nó trong 3s thêm X.|X<br>R18　82,5→110<br>R28　110→143|8|tự động|
|**P22 · Cố Kết**<br>Thổ · —|Hai đầu cùng đứng trong 2 ô suốt 2s tăng hạn khế hộ 1s một lần, giữ quỹ cũ.|CD<br>R22　11,2→10|theo cấp|tự động|
|**P24 · Sám Ngôn**<br>Mộc · —|Địch bị F19 ngắt thật hồi X cho người được bảo vệ còn sống trong 5 ô.|X<br>R24　90→120|9|tự động|
|**P26 · Tán Ấn**<br>Kim · —|Tẩy khế địch khi có khoản để lại X trên lần E chính trong 2s vào đúng thân đó, không trả khoản.|X<br>R26　97,5→130|10|tự động|
|**P28 · Lặng Thinh**<br>Thủy · —|Khế địch hết tự nhiên không có chi rút 2s hồi F01 còn lại. Không tự ép địch hao.|CD<br>R28　11,2→10|theo cấp|tự động|
|**P30 · Thế Nguyện**<br>Thổ · —|Chia cạn quỹ khi cả hai còn sống cho người đỡ khiên X 2s. Không tính đóng bằng F29.|X<br>R30　150→200|17|tự động|
