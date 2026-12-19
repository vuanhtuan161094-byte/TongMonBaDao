# TSS09 · Đọc kết quả trước khi chỉnh lực

[12 phái](README.md) · [Sáu nội tại](sau-ca.md) · [Tái lập](tai-lap.md)

**Chưa chốt cân bằng.** Giữ hệ số của thẻ đã chọn. Thay đổi cách tính thời gian ra đòn đã làm đảo kết quả nhiều đội. Trong khi đó Kiếm vẫn áp đảo đấu đơn và Trận quá yếu khi mất giá trị khống chế vùng. Không dùng cùng một phần trăm tăng lực cho các phái yếu.

Đây là tính toán ngoại tuyến ở cuối Nhân, Tiên và Thần. Mỗi cụm ba số luôn theo thứ tự ấy. Mỗi trận tối đa 120 giây. Đấu người so tỷ lệ HP còn lại, hòa tính nửa điểm. Boss chỉ được tính thắng khi HP về 0. Khác biệt nhỏ trên 48 lượt không đủ để xếp hạng. Các phép thử lặp lại hạt và đổi bên có tương quan.

## 1. Kết quả sau khi chỉnh nhịp và cách dùng kình

[Nguồn theo phái](nhip.csv) · Dùng dòng fist. Đơn tính điểm trên 176. Đội ghi lượt thắng trên 48 khi phái có mặt ở bên được theo dõi. Có thể thắng cùng nhờ đồng đội. Không quy kết đó là đóng góp riêng.

|Phái|Đơn /176|6v6 /48|Đội hạ Boss /48|
|---|---:|---:|---:|
|[Kiếm Tu](kiem.md)|175 / 176 / 176|24 / 43 / 45|48 / 48 / 48|
|[Đao Tu](dao.md)|92 / 112 / 139|29 / 22 / 27|48 / 48 / 48|
|[Song Đao](song-dao.md)|159 / 160 / 156|16 / 26 / 27|48 / 48 / 48|
|[Thương Tu](thuong.md)|104 / 107 / 102|28 / 24 / 24|48 / 48 / 48|
|[Cung Tu](cung.md)|62 / 114 / 89|27 / 25 / 26|48 / 48 / 48|
|[Quyền Tu](quyen.md)|16 / 46 / 45|14 / 18 / 18|48 / 48 / 48|
|[Chưởng Tu](chuong.md)|43 / 139 / 121|25 / 29 / 24|48 / 48 / 48|
|[Độc Tu](doc.md)|39 / 18 / 34|21 / 22 / 16|48 / 48 / 48|
|[Phù Tu](phu.md)|107 / 32 / 13|34 / 21 / 27|48 / 48 / 48|
|[Chú Tu](chu.md)|124 / 81 / 80|16 / 25 / 22|48 / 48 / 48|
|[Trận Tu](tran.md)|0 / 0 / 4|29 / 23 / 21|48 / 48 / 48|
|[Triệu Hoán](trieu-hoan.md)|135 / 71 / 97|19 / 22 / 23|48 / 48 / 48|

**Bài Boss bị bão hòa.** Cả 288 lượt đội ở cấu hình fist đều hạ được Boss, nên không thể dùng tỷ lệ thắng để xếp phái. Mỗi bậc có ba hồ sơ, mỗi hồ sơ có 32 lượt. Thử lại bằng thời gian hạ ở mục 2. HP và lực Boss là giả định của phòng thử. Chỉ danh sách, hành động và điều kiện phase tham chiếu dữ liệu game.

**Tách nhịp khỏi kình.** clock dùng thời gian bận theo mục 03 của 165 F ngoài Kiếm. Với Kiếm, thay chín thời gian có cơ sở để ước lượng, giữ sáu giá trị nền còn lại. qi đổi trần tích kình từ ba lên năm và cho một kình sau lượt chạm trực tiếp hợp lệ. fist bổ sung kiểm tra đủ kình, ngưỡng tự trả, giữ một kình khi mắc nợ, ba kỳ nợ, xóa theo kỳ gần, hồi F15 theo HP thực và thu vốn F29. So với mô hình cũ, lần trúng của F10 còn giả định đứng gần và các đòn phụ không tự đẻ kình. Chưa mô phỏng hao kình do rời tầm. Những thay đổi ở fist đi cùng nhau.

|Quyền Tu|Đơn /176|6v6 /48|
|---|---:|---:|
|clock|12 / 8 / 9|15 / 16 / 18|
|qi|15 / 8 / 12|15 / 15 / 18|
|fist|16 / 46 / 45|14 / 18 / 18|

## 2. Thử cách chọn chiêu trên hạt mới

[Đối chứng và thay đổi](chon-chieu.csv) · Mỗi ô ghi trước → sau. Điều chỉnh cùng lúc ba phái để đo tương tác. Các phái khác vẫn có thể thay đổi kết quả khi gặp họ. Mỗi phái có 88 lượt đấu đơn và hiện diện trong 48 đội mỗi bậc. Thời gian Boss là trung vị giây của 48 đội có mặt phái đó.

- Quyền chờ hai kình mới ưu tiên F07, bỏ lao và trụ tấn khi đã áp sát trên lưới tĩnh, thử bỏ F13 để đo giá tự hao máu.
- Độc kiểm độc trước giải, đúng vật chủ trước nuôi hoặc thu, F11 tiêu vết khi trúng. Tạm bỏ F15 và chuyển kén trong đối chứng này. Không dùng phép thử này để đo P30.
- Trận giữ mắt tới khi bạn dưới 35% HP mới xét F05, ưu tiên đặt mắt và đánh cạnh. Bỏ thao tác dời mắt, nối lại, chọn chiều và chuyển quỹ trên lưới cố định.

|Phái|Đơn /88|6v6 /48|Giây đánh Boss|
|---|---:|---:|---:|
|Kiếm Tu|86→86 / 88→88 / 88→88|32→33 / 40→42 / 44→44|45,83→45,14 / 52,5→51,64 / 42,18→41,05|
|Đao Tu|46→46 / 62→62 / 65→64|32→33 / 25→22 / 32→29|46,1→45,87 / 54,38→53,06 / 43,34→41,7|
|Song Đao|81→81 / 80→80 / 78→78|16→17 / 26→24 / 16→17|45,67→45,41 / 52,2→51,36 / 44,0→41,9|
|Thương Tu|51→51 / 54→52 / 51→48|24→26 / 29→29 / 19→18|46,36→46,05 / 53,75→52,38 / 44,36→42,98|
|Cung Tu|33→26 / 53→53 / 42→41|24→27 / 22→23 / 28→28|45,96→45,16 / 53,75→52,55 / 41,94→40,99|
|Quyền Tu|8→8 / 23→30 / 23→32|18→18 / 15→18 / 22→21|47,65→46,93 / 55,74→54,14 / 44,28→41,96|
|Chưởng Tu|18→16 / 69→69 / 59→59|32→32 / 33→32 / 27→25|46,18→45,92 / 53,25→51,83 / 42,52→41,13|
|Độc Tu|22→32 / 11→17 / 18→17|17→20 / 22→22 / 23→21|45,67→44,92 / 54,34→52,55 / 45,27→42,24|
|Phù Tu|54→54 / 14→2 / 5→0|36→35 / 19→19 / 25→23|46,16→45,94 / 55,41→54,26 / 44,7→43,09|
|Chú Tu|60→60 / 37→36 / 43→43|21→23 / 20→20 / 17→16|47,1→46,15 / 54,36→53,39 / 44,78→44,03|
|Trận Tu|0→0 / 0→6 / 3→8|24→26 / 21→26 / 21→25|47,41→46,93 / 55,36→53,6 / 44,88→42,55|
|Triệu Hoán|69→68 / 37→33 / 53→50|24→22 / 22→23 / 20→21|46,14→45,97 / 55,0→53,93 / 44,38→43,03|

## 3. Những gì đã loại trừ ở Kiếm

[Đối chứng hai bên](kiem-doi-chung.csv) · [Bỏ từng F của Kiếm](chu-dong.csv). Dùng nhịp ban đầu để tách nguyên nhân. Khi tắt P hoặc chỉ đánh E thì **cả hai bên** cùng đổi. Khi bỏ P09 chỉ Kiếm mất nguồn né này, cả phản kiếm dựa trên nó cũng giảm. Bỏ F chỉ loại khỏi danh sách có thể chọn, cho phép dùng chiêu khác thay vào thời gian trống.

|Phép thử|Điểm Kiếm /176|
|---|---:|
|Hai bên chỉ E, tắt P|0 / 48 / 80|
|E và F, tắt P|172 / 176 / 176|
|Bỏ nguồn né P09|169 / 176 / 176|
|Đủ bộ mô phỏng|176 / 176 / 176|

Trong ngoặc là chênh tỷ lệ HP còn lại trung bình theo điểm phần trăm. Mỗi hàng gồm 176 lượt mỗi bậc.

|Không cho dùng|Nhân|Tiên|Thần|
|---|---:|---:|---:|
|Đủ bộ|176 (38,0)|176 (59,6)|176 (65,7)|
|F01|173 (25,6)|176 (59,5)|176 (67,4)|
|F10|176 (29,2)|176 (56,3)|176 (63,6)|
|F01+F10|146 (11,5)|176 (57,0)|176 (65,2)|

Không đủ cơ sở hạ riêng P09, F01 hay F10. Bỏ cả hai F ảnh hưởng rõ nhất ở Nhân. Tiên và Thần còn đủ chiêu thay thế. Trong phòng thử mọi phái có thể dùng mọi chiêu đã mở, nên cần đo thêm theo bộ trang bị thực sự được duyệt. Không đặt giới hạn mang chiêu mới.

## 4. Nền trước sửa nhịp

[66 cặp × 3 bậc](cap.csv) · [Đội và Boss](doi.csv). Dùng policy. Mỗi cặp có tám hạt đổi bên, tổng 3.168 lượt đấu đơn. 48 cách chia đội mỗi bậc đổi bên, bốn cấu hình, mỗi cấu hình đánh người và đánh Boss. Tổng 1.152 lượt 6v6 và 1.152 lượt Boss. Đơn, đội và Boss đều ghi theo phần trăm.

|Phái|Đơn|6v6|Boss|
|---|---:|---:|---:|
|Kiếm Tu|100,0 / 100,0 / 100,0|64,6 / 100,0 / 97,9|97,9 / 77,1 / 89,6|
|Đao Tu|72,2 / 67,6 / 79,0|58,3 / 39,6 / 50,0|58,3 / 37,5 / 43,8|
|Song Đao|76,1 / 90,9 / 86,4|37,5 / 56,2 / 56,2|70,8 / 37,5 / 56,2|
|Thương Tu|49,4 / 40,3 / 40,9|58,3 / 45,8 / 50,0|68,8 / 37,5 / 52,1|
|Cung Tu|40,9 / 59,1 / 54,5|56,2 / 45,8 / 45,8|64,6 / 37,5 / 45,8|
|Quyền Tu|8,5 / 0,6 / 3,4|31,2 / 37,5 / 37,5|58,3 / 22,9 / 31,2|
|Chưởng Tu|23,9 / 65,3 / 71,0|58,3 / 54,2 / 41,7|68,8 / 39,6 / 41,7|
|Độc Tu|39,8 / 26,7 / 27,3|50,0 / 50,0 / 31,2|70,8 / 35,4 / 33,3|
|Phù Tu|44,3 / 18,8 / 10,2|64,6 / 52,1 / 54,2|66,7 / 37,5 / 47,9|
|Chú Tu|53,4 / 45,5 / 48,9|33,3 / 58,3 / 45,8|60,4 / 52,1 / 41,7|
|Trận Tu|0,6 / 8,5 / 13,6|54,2 / 52,1 / 45,8|64,6 / 31,2 / 41,7|
|Triệu Hoán|90,9 / 76,7 / 64,8|45,8 / 45,8 / 43,8|75,0 / 41,7 / 50,0|

Đo chênh cao nhất trừ thấp nhất giữa các phái trong 6v6 theo điểm phần trăm. Cột cuối là tỷ lệ hạ Boss của tất cả đội.

|Cấu hình|Khoảng cách|Boss %|
|---|---:|---:|
|core|35,4 / 64,6 / 64,6|64,6 / 38,5 / 52,1|
|policy|33,3 / 62,5 / 66,7|68,8 / 40,6 / 47,9|
|auto|33,3 / 62,5 / 60,4|68,8 / 38,5 / 46,9|
|delta|37,5 / 62,5 / 66,7|72,9 / 41,7 / 52,1|

core dùng điều kiện nội tại đã sửa và ưu tiên nền. policy thay thứ tự ra chiêu theo trạng thái. auto thêm lựa chọn E Thủy của Kiếm ở Tiên và Thần khi hạt lẻ, chỉ thử phần lực và chu kỳ. delta dùng policy với 12 thay đổi lực từng F ở bảng change trong [mã tái lập](tai-lap.md). Không áp dụng gói này vì khoảng cách không thu hẹp ổn định.

## 5. Quyết định thiết kế từng phái

|Phái|Giữ hoặc sửa trong đề xuất|Điểm cần kiểm trước khi thay lực|
|---|---|---|
|Kiếm|Giữ P09 né tại chỗ. Hạp F19 bốc tiếp 50% sau mỗi kiếm, thu thì dừng hẳn.|Tách đòn đang bay khỏi thời gian bận. Đo tỷ lệ F10 gom trúng thật và số lần phải bỏ F03 vì chắn đường.|
|Đao|F10 có thể ngắt sau đợt sáu để giữ mạng, mất ba đợt cuối.|Trước khi giảm lực Nhân, đếm số lần đợt bảy tới chín thực sự còn thân địch.|
|Song Đao|F01 chỉnh tay thứ hai nếu tay đầu trượt, tối đa hai nhát.|Đơn cao nhưng đội phụ thuộc đích còn sống. Không tăng cả F01 và F10 theo tỷ lệ đội.|
|Thương|Giữ F07 chọn tuyến đông và F10 chỉ tính qua đường cắt.|Lưới hai hàng không đo được chiều dài thật. So một thân Boss với hai thân cùng hàng.|
|Cung|F07 khóa hướng khi tên rời dây. F10 giữ trần thưởng kéo.|Lưới tĩnh bỏ lợi thế tầm xa. So thời điểm tên đầu đến với lúc cận chiến áp sát trước khi bù lực.|
|Quyền|Giữ cấp kình theo lượt chạm, F11 xóa nợ theo kỳ gần. Ưu tiên F07 khi đủ hai kình và không sắp trả nợ.|Thử riêng việc giữ F13 khi đã có kình. Ở Thần, đổi ưu tiên giúp đơn 23→32/88 nhưng đội 22→21/48. Không xóa F13.|
|Chưởng|Giữ F29 dạng tâm và tuyến loại trừ nhau. Ba nhiệt mới xét nhịp phụ, không tăng tổng lực.|Không hạ F10 Nhân dựa trên số địch tự đứng dính chùm.|
|Độc|F11 chỉ rải sau khi có vết, kiểm đúng vật chủ trước F07. Giữ F13 và F29 cho nguồn độc thật.|Đơn Nhân 22→32/88 nhưng Thần 18→17. Đo kỳ độc bị ngăn và mạng cứu trước khi nâng hồi.|
|Phù|Ưu tiên F11 khi đủ hai cực và có địch trên tuyến. Để F20 thu khi không còn đường nối.|Đơn Thần mất cả năm điểm ở hạt mới trong khi đội vẫn 23/48. Kiểm số cực và trang còn lại mỗi lần đốt.|
|Chú|F10 ngừng chi khi người cần cứu đã đầy. F15 không chia khi cạn quỹ.|Tách HP chuyển cho người gánh với lượng tổn thất thực sự tránh được.|
|Trận|Ưu tiên giữ miền khi chưa cần F05, tách F20 khỏi ba mắt. Ba trụ chỉ còn nửa lực và không nhốt.|Đội tăng ở cả ba bậc. Đơn Nhân vẫn 0/88. Mô hình chưa theo dõi đủ ba dải F10, không nhân ba mặc định.|
|Triệu Hoán|F10 chỉ cường hóa lượt cắn còn hợp lệ. F29 cần sói mới có lượt về 35%.|So số lượt cắn bị mất do hộ tống và quãng đi. Tránh tính cả lượt săn và lượt che.|

## 6. Giới hạn và kiểm tra

- Đối chiếu 348 cặp phái và mã, đúng tên, đúng thứ tự, mỗi thẻ gốc có 12 mục và mỗi dòng mới có lựa chọn cùng ca biên. Ca biên là tiêu chí thiết kế. Chưa chạy 348 ca này trong Godot.
- Mô phỏng đọc toàn bộ danh mục nhưng giản lược thời gian, địa hình, hướng, khiên, phản kích, kỹ năng theo vùng và cách tích tài nguyên. Chưa mô phỏng mọi mốc L50/L75, mọi chuyên tinh hoặc mọi nhánh ngẫu nhiên. Chỉ cho né khi có nguồn hợp lệ trong mô hình, không thêm hành động chạy tránh.
- [Sáu nội tại](sau-ca.md) đã có phép thử riêng. Không cộng sự kiện thử riêng vào tỷ lệ kích hoạt tự nhiên. Kiếm P14 chờ mô hình đường bay, P24 và P30 đã tách điều kiện theo lượt. Độc P24/P30 và Phù P12/P24 được loại khỏi phép tính đội để tránh kích sai. Chưa có bằng chứng 348 mã đều tự kích trong trận thông thường.
- Chưa chứng minh cân bằng toàn bộ 12 phái. Ưu tiên kiểm tra F10 Trận theo từng cạnh, điều kiện tiêu hao Lôi Cực của Phù, độ trễ và cự ly của Kiếm. Đánh lại Boss với chỉ số tham chiếu phù hợp trước khi duyệt bất kỳ hệ số nào. Không sửa dữ liệu game, Save hoặc LOCK.
