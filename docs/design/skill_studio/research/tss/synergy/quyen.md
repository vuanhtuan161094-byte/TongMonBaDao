# Quyền Tu — TSS12 M0: bảng nối nguồn

Nguồn a5ba4414c6d88af829be90d5ae1dbd7469099a1e. Bảng truy xuất từ CSV, chưa thay cho việc đọc và duyệt từng thẻ. [Thẻ 12 mục](../review/quyen.md) · [TSS10](../rebuild/quyen.md) · [TSS11](../mastery/quyen.md). Thông số mô hình cũ chỉ đối chứng. Không thay lựa chọn chủ dự án.

## E/F — 16 hành động

|Mã / tên|Mốc R|Lực/CD N-T-S mô hình cũ|Cơ chế gốc|Biến cố / chuyên tinh|K tham khảo|
|---|---|---|---|---|---|
|[E Thám Quyền](../review/quyen.md#e)|R1 / R11 / R21|95.0/0.95; 123.5/0.95; 156.75/0.95|Đấm đơn 1,5 ô. Tiên chia 30% sang khuỷu sau 0,15s nếu sát thân, Thần sau đỡ được tiến nửa ô trước đấm.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; L75, chọn trước phiên · Thiết Thốn · tầm 1 ô, chu kỳ giảm 0,1s, không nối khuỷu.|K26|
|[F01 Hạ Mã](../review/quyen.md#f01)|R1 / R11 / R21|155.0/5.0; 201.5/5.0; 255.75/5.0|Đấm thấp đơn 1,5 ô, thêm 60% X lên chắn nếu đích đang thủ. Xét né tại tiếp xúc.|Đấm trúng đang thủ, 20% phát kình trễ 0,25s với 30% lực chuyển từ nhát gốc. Có thể bị đỡ riêng.; L75, chọn trước phiên · Tỏa Tất · bỏ phần áp khiên, chạm khiên thành công chậm chân 25% trong 1s nếu được phép.|K163|
|[F03 Bôn Lôi Bộ](../review/quyen.md#f03)|R3 / R13 / R23|0/5.0; 0/4.65; 0/4.35|Tiến tối đa 3 ô dừng cách mép địch 1 ô. Bỏ nếu lao vào vùng sắp nổ.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K12|
|[F05 Khép Sơn](../review/quyen.md#f05)|R5 / R15 / R25|190.0/9.0; 247.0/9.0; 313.5/9.0|Đỡ X phía trước 100° trong 1,2s. Cú sau cạn quỹ vẫn lọt.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K15|
|[F06 Trụ Tấn](../review/quyen.md#f06)|R6 / R16 / R26|0/8.0; 0/7.44; 0/6.96|Trả 1 kình giảm 70% quãng bị đẩy trong 2s, giảm tốc chạy 30%. Không dùng khi cần rút.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K20|
|[F07 Thốn Kình](../review/quyen.md#f07)|R7 / R17 / R27|210.0/7.0; 273.0/7.0; 346.5/7.0|Đấm đơn trong 1 ô, trả tối đa 2 kình, mỗi điểm thêm 25% X. Giữ kình khi nợ sắp tới.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K02|
|[F08 Tá Thương](../review/quyen.md#f08)|R8 / R18 / R28|240.0/13.0; 312.0/13.0; 396.0/13.0|Trong 3s chuyển 35% HP sắp mất thành nợ tối đa X cộng dồn. Không nhận phần chia, tự trả hoặc nợ.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K42|
|[F10 Sơn Hà Chấn Thiên](../review/quyen.md#f10)|R10 / R20 / R30|374.4/23.0; 415.74/23.0; 604.89/23.0|Đấm một thân tầm 2, mở chấn bán kính 3 tại chạm lên các thân khác bằng 70% X. Hụt mất chấn. Nhân lấy điểm chạm. Tiên nếu thân đầu bị đẩy cho chấn hai tại điểm dừng cách tối đa 2. Thần cho đảo thứ tự hai phần nếu địch đang tụ.|Đấm vào chắn có 30% dội chấn lần hai sau 0,35s. Chia phần 70% X thành 40% và 30%, không đánh lại thân gốc.; L75, chọn trước phiên · Chấn Cốt · bỏ vùng sau, phần chấn chỉ đánh quỹ chắn trên thân đầu, không tràn sang HP. Tách bầy hoặc tắt chắn.|K27|
|[F11 Điều Tức](../review/quyen.md#f11)|R9 / R19 / R29|140.0/10.0; 182.0/10.0; 231.0/10.0|Tiêu 1–3 kình xóa tối đa X nợ mỗi điểm theo kỳ gần trước, chỉ tiêu đủ dùng, không hồi HP.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K26|
|[F13 Nhiên Huyết](../review/quyen.md#f13)|R11 / R21|0/0; 0/12.0; 0/11.16|Trả 8% HP tối đa lấy 2 kình nếu còn ít nhất 40% sau trả và đủ chỗ. Giữ khi có nợ gần hạn.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K69|
|[F15 Hoạt Huyết Quyền](../review/quyen.md#f15)|R13 / R23|0/0; 208.0/9.0; 270.4/9.0|Đấm đơn 1,5 ô, hồi 30% HP thực lấy đi tối đa 40% X. Khiên chặn hết thì không hồi.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K96|
|[F19 Liên Hoàn Trửu](../review/quyen.md#f19)|R15 / R25|0/0; 115.0/10.0; 149.5/10.0|Ba khuỷu tầm 1,5 cách 0,2s mỗi cú X. Cần bám sát, chỉ sinh một kình.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K01|
|[F20 Bất Động Kim Chung](../review/quyen.md#f20)|R20 / R30|0/0; 211.5/22.0; 378.82/22.0|Đứng yên đỡ X mọi phía trong 2s, kết tự nhiên đổi nửa phần chặn thật thành khiên 3s. Đẩy khỏi chỗ phá thế. Tiên cố thủ đủ hai giây. Thần nếu nhận đẩy có thể giải tư thế sớm để không bị đưa vào hố, mất khiên kết.|Nếu quỹ còn khi tiếng chuông thứ hai vang, 35% tiếng ngân đặt nửa khiên kết trên đồng đội thiếu máu nhất trong 2 ô thay chủ. Không có đích thì giữ.; L75, chọn trước phiên · Chuông Rỗng · thời gian 1,2s, quỹ 70%, nhận khiên kết sau đủ 1,2s. Chờ hết chuông rồi đánh.|K16|
|[F21 Phá Trụ](../review/quyen.md#f21)|R21|0/0; 0/0; 350.0/14.0|Tiêu 2 kình đánh quạt 80° dài 2,5, đẩy 1 ô nếu hợp lệ. Không ép khỏi vùng đồng đội.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K20|
|[F27 Phục Hổ](../review/quyen.md#f27)|R27|0/0; 0/0; 460.0/18.0|Giữ 0,6s đợi đòn cận chiến trực diện, phản một cú tầm 2 nếu còn sống. Hết cửa phản mà chưa nhận đòn hợp lệ thì mất lượt.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K14|
|[F29 Huyết Hải Quyền Vực](../review/quyen.md#f29)|R29|0/0; 0/0; 380.0/25.0|Trong 6s bán kính 3 theo chủ, mỗi quyền chạm thật thu lại tối đa một phần tư X huyết vốn, tổng X. Kéo xa cắt hồi. Thần mạch máu đi theo chân, mỗi lần thu cần trúng một lượt quyền riêng. Hết vốn thì vùng không hồi nữa.|Khi còn huyết vốn và dưới 40% HP, một lần 40% thu hai phần tư thay một trên cú đầu đủ điều kiện. Trừ đúng hai phần.; L75, chọn trước phiên · Xích Tâm · vùng cố định bán kính 4, chủ phải đứng trong, mỗi quyền hợp lệ cho phép dùng nửa phần thu trả nợ thay HP. Không đủ vốn thì không tạo máu.|K18|

## P — 13 đích nhận sự kiện

TSS11 là phép thử cô lập. Cửa thử và sample không phải tham số trận. Chỉ lấy x từ trạng thái thật, không phát giả từ tên P. Mã nguồn dưới đây chỉ là tham chiếu văn bản, chưa chứng minh producer.

|Mã / tên|Chuỗi thử TSS11|Cửa thử (s)|Mã E/F nêu trực tiếp|Mức L100 N/T/S|Công thức thử riêng|K|
|---|---|---:|---|---|---|---|
|[P02 Thính Kình](../mastery/quyen.md#p02)|Vào trận|0|Ánh xạ ngữ nghĩa OPEN|12/22/32|x*v/100|K99|
|[P04 Phá Tĩnh](../mastery/quyen.md#p04)|Quyền mở|0|Ánh xạ ngữ nghĩa OPEN|1/1.5/2|x*v/100|K29|
|[P07 Luyện Cốt](../mastery/quyen.md#p07)|Đỡ nặng|0|Ánh xạ ngữ nghĩa OPEN|15/15/15|x*v/100|K14|
|[P09 Hoán Khí](../mastery/quyen.md#p09)|Quyền trúng|0|Ánh xạ ngữ nghĩa OPEN|2/3/4|min(600,80*v)*(x==2)|K96|
|[P12 Nhẫn Đau](../mastery/quyen.md#p12)|Trả nợ|0|Ánh xạ ngữ nghĩa OPEN|50/50/50|x*v/100|K42|
|[P14 Truy Bộ](../mastery/quyen.md#p14)|F07 hụt|0|F07|1/1/1|min(1,x)|K35|
|[P16 Thủ Huyết](../mastery/quyen.md#p16)|Huyết vốn|0|Ánh xạ ngữ nghĩa OPEN|12/12/12|x*v/100|K69|
|[P18 Tiềm Long](../mastery/quyen.md#p18)|Xóa cuối|0|Ánh xạ ngữ nghĩa OPEN|1/1/1|3*x|K26|
|[P22 Song Thủ](../mastery/quyen.md#p22)|Đỡ A>Đỡ B|1|Ánh xạ ngữ nghĩa OPEN|120/120/120|v*(x>=2)|K17|
|[P24 Hồi Sơn](../mastery/quyen.md#p24)|Chống đẩy|0|Ánh xạ ngữ nghĩa OPEN|2/2/2|min(v,x)|K20|
|[P26 Bế Khí](../mastery/quyen.md#p26)|Ghi nợ|0|Ánh xạ ngữ nghĩa OPEN|1/1/1|v*(x>15)|K42|
|[P28 Kim Thân](../mastery/quyen.md#p28)|F20 vỡ>Đòn thẳng|2|F20|245/245/245|min(v,300)*(x>=2)|K16|
|[P30 Huyết Lộ](../mastery/quyen.md#p30)|Thu hết vốn|0|Ánh xạ ngữ nghĩa OPEN|8/8/8|x*v/100|K21|

## Cổng tiếp theo

Đọc đầy đủ từng thẻ §01–12 và overlay TSS10, kiểm nguồn phát §04, phép đo §11 và các quyền đã chọn. Phân biệt contact/miss/né/chắn, tầm, cooldown, chủ/đích/generation, tài nguyên, thời điểm, phase. M1 natural producer, M2 tiến cấp/chuyên tinh và M3 trận vẫn OPEN. Không tính ca dựng vào số liệu natural. Không đổi gameplay.
