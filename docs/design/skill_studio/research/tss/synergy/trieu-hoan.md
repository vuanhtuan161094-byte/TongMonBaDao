# Triệu Hoán — TSS12 M0: bảng nối nguồn

Nguồn a5ba4414c6d88af829be90d5ae1dbd7469099a1e. Bảng truy xuất từ CSV, chưa thay cho việc đọc và duyệt từng thẻ. [Thẻ 12 mục](../review/trieu-hoan.md) · [TSS10](../rebuild/trieu-hoan.md) · [TSS11](../mastery/trieu-hoan.md). Thông số mô hình cũ chỉ đối chứng. Không thay lựa chọn chủ dự án.

## E/F — 16 hành động

|Mã / tên|Mốc R|Lực/CD N-T-S mô hình cũ|Cơ chế gốc|Biến cố / chuyên tinh|K tham khảo|
|---|---|---|---|---|---|
|[E Điểm Tướng](../review/trieu-hoan.md#e)|R1 / R11 / R21|100.0/1.25; 130.0/1.25; 165.0/1.25|Đánh đơn 5 ô ghi địch ưu tiên 3s. Tiên có thể chỉ định bạn cần hộ thay dấu địch, Thần tách vai cho từng linh thể còn sống.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; L75, chọn trước phiên · Ngự Thú · tầm chỉ 4, dấu còn 5s thay 3s.|K07|
|[F01 Triệu Lang](../review/trieu-hoan.md#f01)|R1 / R11 / R21|70.0/14.0; 91.0/14.0; 115.5/14.0|Gọi thú trong 2, tốc chạy 4, cắn tầm 1,5 mỗi 1,4s một X, lần đầu sau đủ chu kỳ. Bị thả diều mất lượt.|Khi thú tới được sườn đúng mục tiêu đầu, 30% được giữ dấu săn thêm 1s qua lần đổi lệnh đầu, không cấp lượt cắn.; L75, chọn trước phiên · Dạ Lang · thú chạy 5 thay 4, thời gian sống còn 10s.|K28|
|[F03 Quy Quần](../review/trieu-hoan.md#f03)|R3 / R13 / R23|0/6.0; 0/5.58; 0/5.22|Đặt điểm trong 4, gọi linh thể tới với tốc 5. Không dịch xuyên tường, ngừng đánh khi về.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K31|
|[F05 Bảo Linh](../review/trieu-hoan.md#f05)|R5 / R15 / R25|145.0/10.0; 188.5/10.0; 239.25/10.0|Ra lệnh một linh thể dừng truy 2s, cho nó khiên X trong thời gian đó. Hết khi tự đổi lệnh.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K22|
|[F06 Thế Vai](../review/trieu-hoan.md#f06)|R9 / R19 / R29|0/8.0; 0/7.44; 0/6.96|Trong 3s sau mất một linh thể chỉ định con khác giữ chỗ hoặc bám dấu thay. Không nhận kỹ năng hay tầm đánh của con đã mất.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K277|
|[F07 Giáp Công](../review/trieu-hoan.md#f07)|R7 / R17 / R27|175.0/7.0; 227.5/7.0; 288.75/7.0|Chủ đánh đơn tầm 3 và lệnh thú vòng phía đối diện. Thú chỉ cắn vào lượt kế, bỏ vòng nếu nguy hiểm.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K32|
|[F08 Kiếm Linh](../review/trieu-hoan.md#f08)|R8 / R18 / R28|79.9/15.0; 114.92/15.0; 152.8725/15.0|Gọi kiếm trong 2, theo chủ cách tối đa 3, phóng tốc 14 tầm 4 mỗi 1,6s một X. Bẻ góc cắt đường bắn.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K28|
|[F10 Vạn Thú Linh Khế](../review/trieu-hoan.md#f10)|R10 / R20 / R30|93.1/25.0; 135.85/25.0; 172.425/25.0|Trong 6s phân đích trong 6 theo máu trừ đòn đang bay, thú cắn thêm X mỗi lượt tối đa bốn lượt. Đơn mục tiêu giữ đích nếu còn máu. Nhân một con săn theo máu dự kiến. Tiên cho đổi một lượt cộng X thành lệnh cắn chặn đường chạy. Thần cho chuyển đích sau nhả của chủ nhưng trước khi thú cam kết.|Thú đổi từ con mồi vừa chết sang địch khác có 30% hiện dấu thủ lĩnh. Thú đi nhanh thêm 40% trong 1s, không đặt lại lượt cắn.; L75, chọn trước phiên · Thú Vệ · chỉ ba lần cắn thêm, thú chỉ áp sát địch đang nhắm chủ, tăng tốc chạy thêm 1 ô/s. Bắn vào đồng minh để tách thú.|K02|
|[F11 Đỡ Thay](../review/trieu-hoan.md#f11)|R9 / R19 / R29|240.0/8.0; 312.0/8.0; 396.0/8.0|Đổi lượt kiếm kế thành chặn một đạn trong 2 ô tối đa X suốt 1s. Không gặp đạn vẫn mất lượt.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K15|
|[F13 Hộ Pháp](../review/trieu-hoan.md#f13)|R11 / R21|0/0; 360.0/16.0; 468.0/16.0|Đặt hộ pháp trong 4, chắn cung 100° bán kính 2 cho bạn phía sau bằng quỹ X, không tấn công. Đánh lưng hoặc phá thân.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K15|
|[F15 Chuyển Diện](../review/trieu-hoan.md#f15)|R13 / R23|0/0; 0/6.0; 0/5.58|Quay mặt hộ pháp tối đa 120° sau 0,25s. Đánh lạc hướng trước khi quay xong.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K27|
|[F19 Linh Dẫn](../review/trieu-hoan.md#f19)|R15 / R25|0/0; 185.0/10.0; 240.5/10.0|Hồi X cho một linh thể trong 6, không chữa quỹ chắn, không tăng tuổi. Ưu tiên con còn hoạt động lâu.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K30|
|[F20 Thần Kiếm Linh Hợp Nhất](../review/trieu-hoan.md#f20)|R20 / R30|0/0; 130.0/21.0; 169.0/21.0|Thu kiếm còn sống, trong 5s tối đa ba E trúng thêm X, không lâu hơn tuổi kiếm còn lại. Không còn lượt độc lập. Tiên thu thực thể và xóa hàng đợi chưa phóng. Thần được trì hoãn thu đến sau phát kế tối đa 0,5s, tuổi kiếm vẫn trôi.|Khi kiếm đã chặn đạn, 30% một trong ba quyền được đổi thành gạt đạn cho chủ, trần X, thay một nhát cộng. Không sinh kiếm mới.; L75, chọn trước phiên · Nhất Thể · chỉ hai E, mỗi lần thêm 1,3X, mất gạt. Dùng khi kiếm còn sống ngắn, ép chủ rời tầm.|K301|
|[F21 Hồi Trảo](../review/trieu-hoan.md#f21)|R21|0/0; 0/0; 270.0/12.0|Chủ đánh quạt 100° tầm 3 hướng về thú đang trở về trong 5. Hụt nếu địch không đuổi.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K27|
|[F27 Hộ Tống](../review/trieu-hoan.md#f27)|R27|0/0; 0/0; 290.0/16.0|Trong 4s một linh thể theo đồng đội trong 6 ở tốc 4, cấp khiên X một lần lúc tới trong 1,5 ô. Mất liên lạc trước tới thì hủy.|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.; Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|K22|
|[F29 Cửu Tiêu Thiên Xa](../review/trieu-hoan.md#f29)|R29|0/0; 0/0; 420.0/26.0|Thần thay thế Đại Thiên Cơ. Chọn hộ pháp còn sống trong 6 làm xe, thu mặt chắn trong 2s. Báo 0,5s rồi xe lao 8 ô tốc 10, dải rộng 2. Mỗi thân chịu X toàn chuyến, thử xô ngang 1 ô một lần. Điểm cuối dựng chắn từ quỹ còn thật khi hết chuyến, trong tầm liên lạc mới hoạt động. Gặp tường rút ngắn cả hai đường. Mất thân hủy phần chưa đi.|Khi còn cả thú và hộ pháp, 30% thiên mã mở đường trở về sau 0,5s. Chuyển 35% X từ chuyến đi sang chuyến về, lượt về bám đúng đường cũ. Từng lượt xe xét né riêng, không buộc nạn nhân di chuyển.; L75, chọn trước phiên · Ngự Liễn · đi 5 ô, rộng 3, bỏ lượt về và xô, chuyển 40% X thành quỹ chắn tạm 2s cho xe. Dụ xe va địa hình để giảm số thân.|K01|

## P — 13 đích nhận sự kiện

TSS11 là phép thử cô lập. Cửa thử và sample không phải tham số trận. Chỉ lấy x từ trạng thái thật, không phát giả từ tên P. Mã nguồn dưới đây chỉ là tham chiếu văn bản, chưa chứng minh producer.

|Mã / tên|Chuỗi thử TSS11|Cửa thử (s)|Mã E/F nêu trực tiếp|Mức L100 N/T/S|Công thức thử riêng|K|
|---|---|---:|---|---|---|---|
|[P02 Ngửi Dấu](../mastery/trieu-hoan.md#p02)|Cắn|0|Ánh xạ ngữ nghĩa OPEN|12/20/28|v*x/100|K206|
|[P04 Song Liệp](../mastery/trieu-hoan.md#p04)|Chủ>Thú|1|Ánh xạ ngữ nghĩa OPEN|55/75/95|v*(x>=120)|K32|
|[P07 Định Chủ](../mastery/trieu-hoan.md#p07)|Về đầu|0|Ánh xạ ngữ nghĩa OPEN|100/100/100|min(1,x)*v|K16|
|[P09 Hợp Âm](../mastery/trieu-hoan.md#p09)|Kiếm>E|0.6|E|20/20/20|x*(u<v/100)|K01|
|[P12 Dư Kiếm](../mastery/trieu-hoan.md#p12)|Gạt>E|2|E|80/80/80|x*v|K14|
|[P14 Cơ Quan](../mastery/trieu-hoan.md#p14)|Dưới nửa>Đỡ|3|Ánh xạ ngữ nghĩa OPEN|20/20/20|x*v/100|K15|
|[P16 Tái Hợp](../mastery/trieu-hoan.md#p16)|Tự về|0|Ánh xạ ngữ nghĩa OPEN|20/20/20|min(350,v*x/100)|K28|
|[P18 Dẫn Bầy](../mastery/trieu-hoan.md#p18)|Góp hạ|0|Ánh xạ ngữ nghĩa OPEN|1/1/1|x|K04|
|[P22 Hộ Ấn](../mastery/trieu-hoan.md#p22)|Vỡ F05|0|F05|120/120/120|x*v|K16|
|[P24 Thú Tâm](../mastery/trieu-hoan.md#p24)|Cắn kẻ nhắm chủ|0|Ánh xạ ngữ nghĩa OPEN|25/25/25|x*v/100|K07|
|[P26 Hồi Linh](../mastery/trieu-hoan.md#p26)|Kiếm hết tuổi|0|Ánh xạ ngữ nghĩa OPEN|145/145/145|min(v,x)|K31|
|[P28 Cự Môn](../mastery/trieu-hoan.md#p28)|Che>Che|2|Ánh xạ ngữ nghĩa OPEN|15/15/15|20*v*(x>=2)|K22|
|[P30 Vạn Linh Đồng Quy](../mastery/trieu-hoan.md#p30)|Thú>Kiếm|2|Ánh xạ ngữ nghĩa OPEN|185/185/185|x*v|K32|

## Cổng tiếp theo

Đọc đầy đủ từng thẻ §01–12 và overlay TSS10, kiểm nguồn phát §04, phép đo §11 và các quyền đã chọn. Phân biệt contact/miss/né/chắn, tầm, cooldown, chủ/đích/generation, tài nguyên, thời điểm, phase. M1 natural producer, M2 tiến cấp/chuyên tinh và M3 trận vẫn OPEN. Không tính ca dựng vào số liệu natural. Không đổi gameplay.
