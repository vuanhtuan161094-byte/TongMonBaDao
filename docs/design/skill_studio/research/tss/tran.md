# Trận Tu · 29 kỹ năng

[Tra 12 kho](README.md) · [Quy tắc đọc thẻ và điều kiện học](quy-tac.md) · [Ý tưởng ban đầu](schools.md)

Mỗi chủ tối đa ba mắt trong 6 ô, 20% HP tối đa chủ mỗi mắt, sống 9s. Cạnh nối hai mắt cách nhau từ 1 đến 6 không bị chắn. Miền cần đủ ba cạnh và diện tích ít nhất 1 ô vuông. Mất mắt hủy cạnh kề ngay. Mỗi mắt thu chứa 200% công. Dời mắt không tính địch vượt biên.

Phong Tỏa Nhân dùng chậm quanh mắt, Tiên bắt cắt tuyến, Thần có thể dồn quyền chặn vào cạnh đón. Thử ba mắt cùng đường thẳng chỉ có đoạn, không có miền. F01 đặt hai lần rồi F07, F08 và F11 canh lối, F13 nuôi đội. Không cố đặt mắt thứ ba nếu cả bầy sắp rời.

## Cách dùng trong trận

- **Săn bầy** · Dựng hai mắt trước để có cạnh hữu dụng, chỉ đặt mắt thứ ba nếu bầy còn ở đó. Đội cần HP thì dùng mắt thu.
- **Boss** · Giữ một cạnh qua đường di chuyển và một mắt sau đội. Đừng thu hết miền trước đợt hồi cần thiết.
- **Đấu người** · Đối thủ phá mắt, ưu tiên dời điểm phục hồi diện tích. Không tính dời mắt là dịch chuyển địch.
- **Phép thử** · Ba điểm (0,0), (2,0), (4,0) cho diện tích 0. Dời điểm cuối đến (4,1) cho diện tích 1, kiểm lại chiều dài cạnh.

## Tiến hóa

- **Tiên** · F01 • Hai mắt sát nối nhau tạo chậm 15% trong 1s ở lần qua đầu, không cộng chậm mạnh hơn.
- **Thần** · F08 • Được đánh dấu cả hai chiều trên một cạnh với mức chậm giảm về 20%, vẫn một lần mỗi thân.

X tính theo % công. Mỗi dãy bắt đầu bằng mốc cảnh giới rồi đến giá trị cấp 1 → 100. Nhịp tính bằng giây. Cột cuối cho biết thời gian niệm + hồi thân. Mã M dẫn về cơ chế cũ, dấu gạch ngang là ý tưởng bổ sung. 

## Đánh thường

|Kỹ năng · hệ|Cách dùng và giới hạn|Tiến triển|Nhịp|Niệm + hồi|
|---|---|---|---|---|
|**E · Điểm Tinh Bút**<br>Kim · M173|Đánh đơn 5 ô ghi điểm dự kiến 3s. Tiên hiển thị cạnh có thể nối, Thần chọn đỉnh khép miền theo vị trí thật, không tự sinh mắt.|X<br>R1　71,25→95<br>R11　95→123,5<br>R21　123,5→156,75|1,25|0,4I + 0,6I|

## 15 chủ động

|Kỹ năng · hệ|Cách dùng và giới hạn|Tiến triển|Nhịp|Niệm + hồi|
|---|---|---|---|---|
|**F01 · Sát Nhãn**<br>Hỏa · M177|Đặt mắt cách 6, chạm X bán kính 1,5, chậm 20% trong vùng đó 2s. Địch phá mắt dừng chậm.|X<br>R1　105→140<br>R11　140→182<br>R21　182→231|3|0,25 + 0,25|
|**F03 · Di Tinh**<br>Thủy · M174|Dời mắt chưa khóa tối đa 2 ô tới điểm trống trong 6. Giữ tuổi và HP, hủy nếu mắt vỡ.|CD<br>R3　5,6→5<br>R13　5→4,65<br>R23　4,65→4,35|theo cấp|0,10 + 0,20|
|**F05 · Thu Nhãn**<br>Thổ · M175|Thu một mắt còn sống, che người ở gần mắt nhất trong 2 ô bằng X nhân tỷ lệ máu mắt còn lại trong 2s.|X<br>R5　120→160<br>R15　160→208<br>R25　208→264|8|0,10 + 0,20|
|**F06 · Tái Nối**<br>Kim · M176|Sau mất đỉnh hoặc khi còn hai mắt ngoài tầm nối thường, ghép lại hai mắt còn sống trong khoảng tới 7 ô trong 3s nếu thông. Không hồi đỉnh hoặc trả lực cạnh cũ.|CD<br>R6　6,72→6<br>R16　6→5,58<br>R26　5,58→5,22|theo cấp|0,10 + 0,20|
|**F07 · Đoạn Mạch**<br>Kim · M178|Phóng X dọc một cạnh rộng 1, kiểm lúc nhả. Phá một đầu trước nhả để hủy.|X<br>R7　172,5→230<br>R17　230→299<br>R27　299→379,5|7|0,25 + 0,25|
|**F08 · Giới Tuyến**<br>Thủy · M181|Chọn cạnh và chiều vào trong 4s. Qua đúng chiều chậm 35% 1,5s, mỗi thân một lần. Đi ngược an toàn.|CD<br>R8　7,84→7<br>R18　7→6,51<br>R28　6,51→6,09|theo cấp|0,25 + 0,25|
|**F11 · Phược Địa**<br>Mộc · M182|Canh cạnh 3s, lần vượt hợp lệ đầu mỗi thân nhận X và thử trói 0,8s. Đã đặt F08 thì theo chiều đó.|X<br>R9　135→180<br>R19　180→234<br>R29　234→297|11|0,25 + 0,25|
|**F10 · Vạn Tượng Tru Tiên Trận**<br>Hỏa · M180|Khóa ba mắt, thu lần lượt ba cạnh vào trọng tâm cách 0,4s, mỗi dải quét X mỗi thân một lần. Mất đỉnh hủy cạnh liên quan, kết thu các mắt còn lại.|X<br>R10　138,75→185<br>R20　185→240,5<br>R30　240,5→305,25|24|0,55 + 0,40|
|**F13 · Sinh Nhãn**<br>Mộc · M185|Đặt mắt thu cạnh đồng minh trong 6. Mỗi giây có đồng minh thiếu máu trong 2 ô tích X tới đầy, không tự hồi.|X<br>R11　67,5→90<br>R21　90→117|4|0,25 + 0,25|
|**F19 · Tụ Sinh**<br>Mộc · —|Rút tối đa X từ một mắt để hồi một đồng minh trong 3 ô từ nó. Nếu hai người cùng nguy ưu tiên người sẽ trúng trước.|X<br>R12　180→240<br>R22　240→312|9|0,40 + 0,30|
|**F15 · Dẫn Mạch**<br>Mộc · M186|Chuyển tối đa X quỹ qua một cạnh vào mắt còn chỗ, trừ đúng phần nhận. Mắt sát giữ được quỹ chuyển.|X<br>R13　116,25→155<br>R23　155→201,5|8|0,25 + 0,25|
|**F20 · Cửu Cung Phong Tuyệt Trận**<br>Thủy · M184|Canh miền 5s, chuyển cạnh ưu tiên mỗi 1s theo hướng lao. Mỗi lần cắt cạnh đang chọn nhận X và thử ngắt lao, cách 1,5s mỗi thân.|X<br>R20　176,25→235<br>R30　235→305,5|22|0,55 + 0,40|
|**F21 · Phản Chiếu**<br>Thổ · —|Bọc mắt bị nhắm bằng khiên X 3s. Địch đổi mục tiêu, không dời khiên.|X<br>R21　195→260|13|0,40 + 0,30|
|**F27 · Tinh Hà**<br>Kim · —|Phóng dọc hai cạnh kề rộng 1, cùng thời điểm. Địch ở giao chỉ nhận một X. Dùng khi bị ép vào đỉnh.|X<br>R27　236,25→315|17|0,40 + 0,30|
|**F29 · Thái Sơ Vạn Linh Trận**<br>Mộc · M188|Trong miền còn kín rút tối đa X quỹ tổng chia theo HP thiếu, phần dư giữ lại. Không chia nếu mọi người đầy máu.|X<br>R29　367,5→490|25|0,55 + 0,40|

## 13 nội tại

|Kỹ năng · hệ|Cách dùng và giới hạn|Tiến triển|Nhịp|Niệm + hồi|
|---|---|---|---|---|
|**P02 · Địa Lợi**<br>Thổ · M179|Địch ở liên tục trong miền 2s cho lần phóng cạnh kế trúng nó trong 2s thêm X. Mất miền xóa đếm.|X<br>R2　45→60<br>R12　60→78<br>R22　78→99|5|tự động|
|**P04 · Lưu Đồ**<br>Thủy · —|Dời đúng điểm E vừa dự kiến trong bán kính 0,5 cho mắt thêm 1s tuổi một lần.|CD<br>R4　6,72→6<br>R14　6→5,58<br>R24　5,58→5,22|theo cấp|tự động|
|**P07 · Hồi Cục**<br>Thổ · —|Mắt bị địch phá khi miền đang kín cho chủ khiên X trong 2s. Tự thu không tính.|X<br>R7　60→80<br>R17　80→104<br>R27　104→132|7|tự động|
|**P09 · Định Biên**<br>Thổ · M183|Sau lần vượt thật, chỉ xét lại khi ra xa ít nhất 0,5 ô rồi quay về. Lần quay hợp lệ thêm X trên một cạnh đang phát.|X<br>R9　52,5→70<br>R19　70→91<br>R29　91→115,5|5|tự động|
|**P12 · Thiên Cơ**<br>Kim · —|Một cạnh vừa nối lại có địch đứng trên đó cho F07 kế trong 2s thêm X trên cạnh này.|X<br>R12　63,75→85<br>R22　85→110,5|8|tự động|
|**P14 · Huyền Môn**<br>Thủy · —|Địch tự đi ngược chiều F08 cho đổi chiều một lần trong 1s khi cạnh còn hiệu lực. Không xóa danh sách đã trúng.|CD<br>R14　7,84→7<br>R24　7→6,51|theo cấp|tự động|
|**P16 · Hữu Ích**<br>Mộc · M187|Hồi thật từ mắt cho lần tích kế của mắt thu gần nhất thêm 40% công trong 3s. Hồi thừa không tính.|CD<br>R16　5,6→5<br>R26　5→4,65|theo cấp|tự động|
|**P18 · Mộc Tủy**<br>Mộc · —|Mắt thu bị phá chuyển tối đa X quỹ dư sang mắt kề còn sống theo cạnh ngay trước phá. Không sinh thêm quỹ.|X<br>R18　56,25→75<br>R28　75→97,5|6|tự động|
|**P22 · Cân Bằng**<br>Thổ · —|Chuyển đầy mắt sát cho mắt đó giảm 25% đòn trực tiếp kế trong 2s. Không nhân qua chuyển lại.|CD<br>R22　8,96→8|theo cấp|tự động|
|**P24 · Bế Trận**<br>Kim · —|Giữ miền kín 3s cho F21 kế trong 2s thêm X tại giao hai cạnh, không nhân hai.|X<br>R24　86,25→115|8|tự động|
|**P26 · Tam Tài**<br>Mộc · —|Ba đồng đội khác nhau thực nhận hồi cùng đợt cho chủ khiên X 2s.|X<br>R26　93,75→125|9|tự động|
|**P28 · Ngược Dòng**<br>Thủy · —|Một thân rời rồi vào lại miền từ cạnh khác trong 2s chịu X tại lần vào. Di chuyển đỉnh không kích.|X<br>R28　116,25→155|10|tự động|
|**P30 · Nhãn Tâm**<br>Thổ · —|Khi mất hai mắt do địch trong 1s giữ mắt cuối bằng khiên X 3s. Cả ba mất không phục dựng.|X<br>R30　165→220|18|tự động|
