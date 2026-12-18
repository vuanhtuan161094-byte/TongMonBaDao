# Quyền Tu · 29 kỹ năng

[Tra 12 kho](README.md) · [Quy tắc đọc thẻ và điều kiện học](quy-tac.md) · [Ý tưởng ban đầu](schools.md)

Kình tối đa 5, được 1 mỗi lượt E hoặc quyền trực tiếp trúng trong 1,5 ô, sau 4s không chạm mất 1 mỗi giây. Nợ là phần HP lẽ ra mất sau chắn, chia ba kỳ cách 1s, không giảm lại, có thể chết. Huyết vốn là HP tự trả còn chưa thu, hết sau 8s.

Kim Cang dùng F08 để hoãn, Tiên F11 có thể giới hạn mức xóa vào kỳ sớm nhất, vẫn áp trần X mỗi kình, Thần có thể đặt trước 1 kình để tự đỡ 60% công trong 2s sau xả, tiêu khi chặn. Thử cùng lúc trả nợ chí tử và hồi, kết toán nợ đến hạn trước hành động mới. Ép khiên F01 rồi F07, dùng F13 và F29 khi còn máu an toàn.

## Cách dùng trong trận

- **Săn bầy** · Bám kẻ đầu, tiết kiệm kình cho nợ. Chỉ dùng đẩy nếu còn đường rút và không phá vùng đồng đội.
- **Boss** · So thời điểm kỳ nợ tới với nhả Điều Tức. Nếu quá trễ, ưu tiên né đòn mới. Không dùng HP lấy kình dưới ngưỡng.
- **Đấu người** · Địch thả diều làm mất kình. Chỉ bám khi còn đường trở về, bỏ phản đòn nếu họ ngừng đánh.
- **Phép thử** · Sau chắn còn 300. Hoãn 105, trả ngay 195. Xóa 70 trước kỳ đầu thì ba kỳ cộng lại chỉ được đòi 35.

## Tiến hóa

- **Tiên** · F05 • Khi đỡ đủ một đòn, có thể nhả thủ ngay để bước, mất phần quỹ chưa dùng.
- **Thần** · F08 • Có thể trả nợ thành hai kỳ cách 1s để rút ngắn thời gian mắc nợ, cùng tổng nợ.

X tính theo % công. Mỗi dãy bắt đầu bằng mốc cảnh giới rồi đến giá trị cấp 1 → 100. Nhịp tính bằng giây. Cột cuối cho biết thời gian niệm + hồi thân. Mã M dẫn về cơ chế cũ, dấu gạch ngang là ý tưởng bổ sung. 

## Đánh thường

|Kỹ năng · hệ|Cách dùng và giới hạn|Tiến triển|Nhịp|Niệm + hồi|
|---|---|---|---|---|
|**E · Thám Quyền**<br>Thổ · M093|Đấm đơn 1,5 ô. Tiên chia 30% sang khuỷu sau 0,15s nếu sát thân, Thần sau đỡ được tiến nửa ô trước đấm.|X<br>R1　71,25→95<br>R11　95→123,5<br>R21　123,5→156,75|0,95|0,4I + 0,6I|

## 15 chủ động

|Kỹ năng · hệ|Cách dùng và giới hạn|Tiến triển|Nhịp|Niệm + hồi|
|---|---|---|---|---|
|**F01 · Hạ Mã**<br>Thổ · M097|Đấm thấp đơn 1,5 ô, thêm 60% X lên chắn nếu đích đang thủ. Lùi một bước để né.|X<br>R1　116,25→155<br>R11　155→201,5<br>R21　201,5→255,75|5|0,25 + 0,25|
|**F03 · Bôn Lôi Bộ**<br>Hỏa · M094|Tiến tối đa 3 ô dừng cách mép địch 1 ô. Bỏ nếu lao vào vùng sắp nổ.|CD<br>R3　5,6→5<br>R13　5→4,65<br>R23　4,65→4,35|theo cấp|0,10 + 0,20|
|**F05 · Khép Sơn**<br>Thổ · M095|Đỡ X phía trước 100° trong 1,2s. Cú sau cạn quỹ vẫn lọt.|X<br>R5　142,5→190<br>R15　190→247<br>R25　247→313,5|9|0,10 + 0,20|
|**F06 · Trụ Tấn**<br>Thổ · M096|Trả 1 kình giảm 70% quãng bị đẩy trong 2s, giảm tốc chạy 30%. Không dùng khi cần rút.|CD<br>R6　8,96→8<br>R16　8→7,44<br>R26　7,44→6,96|theo cấp|0,10 + 0,20|
|**F07 · Thốn Kình**<br>Kim · M098|Đấm đơn trong 1 ô, trả tối đa 2 kình, mỗi điểm thêm 25% X. Giữ kình khi nợ sắp tới.|X<br>R7　157,5→210<br>R17　210→273<br>R27　273→346,5|7|0,25 + 0,25|
|**F08 · Tá Thương**<br>Thủy · M101|Trong 3s chuyển 35% HP sắp mất thành nợ tối đa X cộng dồn. Không nhận phần chia, tự trả hoặc nợ.|X<br>R8　180→240<br>R18　240→312<br>R28　312→396|13|0,25 + 0,25|
|**F11 · Điều Tức**<br>Mộc · M102|Tiêu 1–3 kình xóa tối đa X nợ mỗi điểm theo kỳ gần trước, chỉ tiêu đủ dùng, không hồi HP.|X<br>R9　105→140<br>R19　140→182<br>R29　182→231|10|0,25 + 0,25|
|**F10 · Sơn Hà Chấn Thiên**<br>Thổ · M100|Đấm một thân tầm 2, mở chấn bán kính 3 tại chạm lên các thân khác bằng 70% X. Hụt mất chấn.|X<br>R10　292,5→390<br>R20　390→507<br>R30　507→643,5|23|0,55 + 0,40|
|**F13 · Nhiên Huyết**<br>Hỏa · M105|Trả 8% HP tối đa lấy 2 kình nếu còn ít nhất 40% sau trả và đủ chỗ. Giữ khi có nợ gần hạn.|CD<br>R11　13,44→12<br>R21　12→11,16|theo cấp|0,25 + 0,25|
|**F15 · Hoạt Huyết Quyền**<br>Mộc · M106|Đấm đơn 1,5 ô, hồi 30% HP thực lấy đi tối đa 40% X. Khiên chặn hết thì không hồi.|X<br>R13　195→260<br>R23　260→338|9|0,25 + 0,25|
|**F19 · Liên Hoàn Trửu**<br>Kim · —|Ba khuỷu tầm 1,5 cách 0,2s mỗi cú X. Cần bám sát, chỉ sinh một kình.|X<br>R15　86,25→115<br>R25　115→149,5|10|0,40 + 0,30|
|**F20 · Bất Động Kim Chung**<br>Thổ · M104|Đứng yên đỡ X mọi phía trong 2s, kết tự nhiên đổi nửa phần chặn thật thành khiên 3s. Đẩy khỏi chỗ phá thế.|X<br>R20　352,5→470<br>R30　470→611|22|0,55 + 0,40|
|**F21 · Phá Trụ**<br>Thổ · —|Tiêu 2 kình đánh quạt 80° dài 2,5, đẩy 1 ô nếu hợp lệ. Không ép khỏi vùng đồng đội.|X<br>R21　262,5→350|14|0,40 + 0,30|
|**F27 · Phục Hổ**<br>Kim · —|Giữ 0,6s đợi đòn cận chiến trực diện, phản một cú tầm 2 nếu còn sống. Địch nhử rồi dừng thì mất lượt.|X<br>R27　345→460|18|0,40 + 0,30|
|**F29 · Huyết Hải Quyền Vực**<br>Hỏa · M108|Trong 6s bán kính 3 theo chủ, mỗi quyền chạm thật thu lại tối đa một phần tư X huyết vốn, tổng X. Kéo xa cắt hồi.|X<br>R29　285→380|25|0,55 + 0,40|

## 13 nội tại

|Kỹ năng · hệ|Cách dùng và giới hạn|Tiến triển|Nhịp|Niệm + hồi|
|---|---|---|---|---|
|**P02 · Thính Kình**<br>Thủy · M099|Đấm trúng trong 0,3s đầu hồi thân đối thủ cấp thêm 1 kình. Không thưởng cú đánh vào trạng thái đứng chờ.|CD<br>R2　3,36→3<br>R12　3→2,79<br>R22　2,79→2,61|theo cấp|tự động|
|**P04 · Phá Tĩnh**<br>Hỏa · —|Đánh từ trạng thái hết kình sau ít nhất 2s không chạm thêm X trên thân đầu.|X<br>R4　97,5→130<br>R14　130→169<br>R24　169→214,5|8|tự động|
|**P07 · Luyện Cốt**<br>Thổ · M103|Tự đỡ ít nhất 10% công một lần cho 1 kình, khoản hoãn nợ không tính.|CD<br>R7　5,6→5<br>R17　5→4,65<br>R27　4,65→4,35|theo cấp|tự động|
|**P09 · Hoán Khí**<br>Mộc · —|Tiêu đủ 2 kình bằng một quyền trúng hồi X sau kết toán. Không trả cho quyền hụt.|X<br>R9　41,25→55<br>R19　55→71,5<br>R29　71,5→90,75|5|tự động|
|**P12 · Nhẫn Đau**<br>Thổ · —|Trả hết một kỳ nợ còn sống cho khiên X 1s chỉ chặn sát thương mới. Không chặn kỳ sau.|X<br>R12　63,75→85<br>R22　85→110,5|8|tự động|
|**P14 · Truy Bộ**<br>Hỏa · —|Địch rời cự ly trong lúc F07 hụt cho tốc chạy 25% trong 1s về phía nó.|CD<br>R14　6,72→6<br>R24　6→5,58|theo cấp|tự động|
|**P16 · Thủ Huyết**<br>Mộc · M107|Tự trả hợp lệ ghi riêng huyết vốn, giữ thêm 2s cho khoản mới khi đang có nợ. Không tính là bị địch đánh.|CD<br>R16　6,72→6<br>R26　6→5,58|theo cấp|tự động|
|**P18 · Tiềm Long**<br>Thủy · —|Tự xóa kỳ cuối trước hạn giữ kình khỏi suy giảm thêm 2s một lần.|CD<br>R18　10,08→9<br>R28　9→8,37|theo cấp|tự động|
|**P22 · Song Thủ**<br>Kim · —|Đỡ hai nguồn khác nhau trong 1s thêm X lên đòn khuỷu đầu trong 2s. Không tự phản.|X<br>R22　78,75→105|7|tự động|
|**P24 · Hồi Sơn**<br>Thổ · —|Tự chống đẩy thật từ F06 giảm 0,15s niệm F21 kế trong 2s.|CD<br>R24　8,96→8|theo cấp|tự động|
|**P26 · Bế Khí**<br>Thủy · —|Khi nợ vượt 15% máu tối đa kéo kỳ cuối chưa tới lùi 1s một lần mỗi khoản. Không giảm nợ.|CD<br>R26　14,56→13|theo cấp|tự động|
|**P28 · Kim Thân**<br>Thổ · —|Chặn cạn F20 mở một lần tiêu 2 kình để đỡ tối đa X đòn thẳng kế trong 2s. Không đủ thì bỏ.|X<br>R28　183,75→245|20|tự động|
|**P30 · Huyết Lộ**<br>Mộc · —|Thu hết vốn trong vùng khi còn dưới nửa máu hồi thêm X. Hết hạn vốn không thưởng.|X<br>R30　86,25→115|9|tự động|
