# Song Đao — TSS12 M0: bảng nối nguồn

Nguồn a5ba4414c6d88af829be90d5ae1dbd7469099a1e. Bảng truy xuất từ CSV, chưa thay cho việc đọc và duyệt từng thẻ. [Thẻ 12 mục](../review/song-dao.md) · [TSS10](../rebuild/song-dao.md) · [TSS11](../mastery/song-dao.md). Thông số mô hình cũ chỉ đối chứng. Không thay lựa chọn chủ dự án.

## E/F — 16 hành động

|Mã / tên|Mốc R|Lực/CD N-T-S mô hình cũ|Cơ chế gốc|Biến cố / chuyên tinh|K tham khảo|
|---|---|---|---|---|---|
|[E Song Yến](../review/song-dao.md#e)|R1 / R11 / R21|80.0/0.85; 104.0/0.85; 132.0/0.85|Chém đơn 1,5 ô, tay thuận ghi hướng tiếp xúc 2s. Tiên được chọn tay mở khi hết nhịp, Thần giữ nhịp qua một lần đổi địch kề nhau trong 2 ô.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; L75, chọn trước phiên · Nghịch Thủ · luôn mở bằng tay nghịch sau ngắt chuỗi, mất dấu hướng ban đầu.|K01|
|[F01 Liên Nha](../review/song-dao.md#f01)|R1 / R11 / R21|89.3/5.0; 143.26/5.0; 216.315/5.0|Hai nhát cách 0,16s vào cùng đích tầm 2. Mỗi nhát X, kiểm lại tầm, chỉ tính tay mở.|Nếu cùng thân ăn đủ hai nhát, 25% được giấu tay trong 0,5s, kẻ địch không thấy hướng định bước tiếp theo, vẫn thấy đường đi thật.; L75, chọn trước phiên · Uyên Ương · nhát thứ hai đổi sang thân kề trong 1 ô, chỉ trả 80% X và không chém lại đích đầu.|K01|
|[F03 Đảo Bộ](../review/song-dao.md#f03)|R3 / R13 / R23|0/5.0; 0/4.65; 0/4.35|Vòng cung đi 2 ô quanh địch trong 2, không xuyên thân. Bỏ nếu hai sườn đều bị chặn.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K12|
|[F05 Thập Tự Giá](../review/song-dao.md#f05)|R5 / R15 / R25|125.0/9.0; 162.5/9.0; 206.25/9.0|Trong 0,8s chặn tối đa X từ cú cận chiến trực diện đầu. Mồi bằng đòn nhẹ.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K15|
|[F06 Thu Nhận](../review/song-dao.md#f06)|R6 / R16 / R26|0/7.0; 0/6.51; 0/6.09|Ngay khi tới tay nghịch xóa hướng đã ghi trên địch trong 2 ô để giảm 0,2s hồi thân còn lại của đòn chém vừa hoàn tất. Không rút chu kỳ E.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K26|
|[F07 Phá Tiết](../review/song-dao.md#f07)|R7 / R17 / R27|210.0/8.0; 273.0/8.0; 346.5/8.0|Chậm thêm 0,25s, đâm đơn 2 ô thêm nửa X lên khiên. Chỉ đổi nhịp khi chắn còn dày.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K35|
|[F08 Thám Ảnh](../review/song-dao.md#f08)|R8 / R18 / R28|120.0/6.0; 156.0/6.0; 198.0/6.0|Chạm tầm 2 ghi mặt địch 3s để dự báo đường vòng. Địch vẫn quay được, xét sườn bằng mặt thật.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K09|
|[F10 Thập Nhị Liên Hoàn Trảm](../review/song-dao.md#f10)|R10 / R20 / R30|42.24/24.0; 76.128/24.0; 114.84/24.0|Ba đoạn bốn nhát, mỗi nhát X tầm 2 cách 0,12s. Dừng tại ranh đoạn nếu sắp bị quét, không trả nhát còn lại. Nhân được cắt chuỗi ở nhát bốn. Tiên chuyển sườn qua khe giữa đoạn. Thần nếu tới sau lưng, gộp bốn nhát cuối thành một lần cắt 4X hoặc thu vết, không nhận cả hai.|Cuối đoạn đầu đủ bốn nhát trúng, 30% mở một cửa đảo tay. Đổi tay trong đoạn hai, kết lượt chỉ đổi tay gốc một lần.; L75, chọn trước phiên · Đao Ảnh · chỉ tám nhát nhưng trong mỗi khoảng trống giữa hai nhát đi được 0,25 ô, tổng 1,75. Địch xoay lưng vào tường.|K01|
|[F11 Lướt Nguyệt](../review/song-dao.md#f11)|R9 / R19 / R29|155.0/8.0; 201.5/8.0; 255.75/8.0|Đi thẳng tối đa 3 đến sườn trống rồi chém đơn tầm 1,5. Đích quay kịp mất lợi thế góc.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K12|
|[F13 Tơ Máu](../review/song-dao.md#f13)|R4 / R14 / R24|150.0/7.0; 195.0/7.0; 247.5/7.0|Cắt đơn 2 ô, trúng sườn mở vết tổng X ngoài nhát X. Vết mới chỉ thay nếu mạnh hơn phần dư.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K42|
|[F15 Vặn Nguyệt](../review/song-dao.md#f15)|R11 / R21|0/0; 180.0/10.0; 234.0/10.0|Chạm 1,5 ô thu vết để hồi bằng 70% lực còn lại, tối đa X. Tẩy trước làm hụt.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K96|
|[F19 Song Tiễn](../review/song-dao.md#f19)|R15 / R25|0/0; 130.0/10.0; 169.0/10.0|Ném hai lưỡi theo hai tia lệch 20° dài 5 tốc 14. Mỗi tia X lên thân đầu, không đổi tay. Dùng khi bị kéo xa.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K165|
|[F20 Thiên Ảnh Phân Sát](../review/song-dao.md#f20)|R20 / R30|0/0; 175.0/21.0; 227.5/21.0|Tái đi tối đa ba điểm đã chạm khác góc trong 4s, mỗi bước tối đa 3 ô. Mỗi điểm chém đích cũ tầm 2 một X, dừng ở vật cản. Tiên phải lần lại dấu chân theo giờ. Thần được nối hai điểm đầu cuối qua một đoạn đi hợp lệ nếu điểm giữa đã bị chắn, bỏ nhát điểm giữa.|Đủ ba góc có 25% cho đảo thứ tự qua điểm. Cùng ba lần chạm, không xuất hiện phân thân thật.; L75, chọn trước phiên · Nguyệt Khuyết · giữ hai điểm tối đa 6s thay vì ba điểm 4s. Phong lối nối khắc chế cả hai.|K06|
|[F21 Ẩn Bộ](../review/song-dao.md#f21)|R21|0/0; 0/0; 0/14.0|Lùi theo đường vào gần nhất tối đa 3 ô trong 0,3s nếu dấu chân dưới 2s. Không miễn đòn đang bay.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K19|
|[F27 Vô Thanh](../review/song-dao.md#f27)|R27|0/0; 0/0; 375.0/16.0|Đâm sau lưng đơn 2 ô, thêm 35% X nếu đối thủ đang đánh người khác. Mất góc trước nhả thì chuyển chém nửa lực.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K35|
|[F29 Huyết Nguyệt Táng Thiên](../review/song-dao.md#f29)|R29|0/0; 0/0; 430.0/26.0|Quét tròn 3 ô, mỗi thân X cộng phần còn treo của chính chủ, xóa vết đã thu. Dạt xa để giữ vết ngoài vòng. Thần nếu thân cũ chết trước khi trăng khép, chuyển nửa phần treo thành hồi cho chủ, nửa kia mất. Tẩy trăng chặn cả phần này.|Thu được ít nhất hai vết, 30% khóa phần dư lớn nhất vào trăng khuyết 0,5s trước khi trả lên thân cũ, không nhân đôi.; L75, chọn trước phiên · Thực Nguyệt · bán kính còn 2, đổi 40% phần dư thành hồi thay sát thương, trần hồi 160% công. Mỗi thân chịu phần vết của mình.|K29|

## P — 13 đích nhận sự kiện

TSS11 là phép thử cô lập. Cửa thử và sample không phải tham số trận. Chỉ lấy x từ trạng thái thật, không phát giả từ tên P. Mã nguồn dưới đây chỉ là tham chiếu văn bản, chưa chứng minh producer.

|Mã / tên|Chuỗi thử TSS11|Cửa thử (s)|Mã E/F nêu trực tiếp|Mức L100 N/T/S|Công thức thử riêng|K|
|---|---|---:|---|---|---|---|
|[P02 Hợp Phách](../mastery/song-dao.md#p02)|Thuận>Nghịch>Thuận|4|Ánh xạ ngữ nghĩa OPEN|50/65/82.5|v*(x>=3)|K03|
|[P04 Chiết Ảnh](../mastery/song-dao.md#p04)|Đổi tay trúng>Đòn đến|2|Ánh xạ ngữ nghĩa OPEN|8/12/16|x*(u<v/100)|K101|
|[P07 Mài Nhận](../mastery/song-dao.md#p07)|Đỡ>Nghịch|2|Ánh xạ ngữ nghĩa OPEN|25/25/25|min(120,v*x/100)|K14|
|[P09 Mượn Lực](../mastery/song-dao.md#p09)|F01 đủ>Đòn đến|2|F01|20/20/20|(x==2)*(u<v/100)|K388|
|[P12 Săn Đôi](../mastery/song-dao.md#p12)|Nghịch hạ>E|3|E|55/55/55|x*v/100|K04|
|[P14 Đổi Mạch](../mastery/song-dao.md#p14)|Luân tay|0|Ánh xạ ngữ nghĩa OPEN|4/4/4|min(5,x)*v|K157|
|[P16 Phúc Thủ](../mastery/song-dao.md#p16)|Thu tơ|0|Ánh xạ ngữ nghĩa OPEN|80/80/80|min(v,x)|K30|
|[P18 Giao Điểm](../mastery/song-dao.md#p18)|Tia một>Tia hai|0.15|Ánh xạ ngữ nghĩa OPEN|90/90/90|v*(x==2)|K27|
|[P22 Lỡ Nhịp](../mastery/song-dao.md#p22)|F10>E|3|F10, E|75/75/75|2*v*(x>=6)|K01|
|[P24 Đối Ảnh](../mastery/song-dao.md#p24)|Đánh dấu F08|0|F08|1/1/1|min(v,x)|K09|
|[P26 Ngân Tuyến](../mastery/song-dao.md#p26)|Tơ chín>Thuận|2|Ánh xạ ngữ nghĩa OPEN|30/30/30|(x>0)*(u<v/100)|K42|
|[P28 Tuyệt Tức](../mastery/song-dao.md#p28)|Nghịch gặp niệm|0|Ánh xạ ngữ nghĩa OPEN|35/35/35|x*v/100|K163|
|[P30 Đồng Sinh](../mastery/song-dao.md#p30)|F15 hồi|0|F15|35/35/35|min(80,x*v/100)|K22|

## Cổng tiếp theo

Đọc đầy đủ từng thẻ §01–12 và overlay TSS10, kiểm nguồn phát §04, phép đo §11 và các quyền đã chọn. Phân biệt contact/miss/né/chắn, tầm, cooldown, chủ/đích/generation, tài nguyên, thời điểm, phase. M1 natural producer, M2 tiến cấp/chuyên tinh và M3 trận vẫn OPEN. Không tính ca dựng vào số liệu natural. Không đổi gameplay.
