# TSS07 · Tự chiến 12 phái

[348 thẻ gốc và mục lục](../README.md) · [Kết quả 4.320 trận](ket-qua.md) · [Bộ chiêu đưa vào thử](bo-chieu.csv) · [Tái lập ngoại tuyến](tai-lap.md)

**Quyết định thiết kế ngày 18/12/2026** · Khi xét né thành công, đệ tử đứng nguyên và hiện **Né**. Không yêu cầu người chơi dừng bước, đọc góc hay điều khiển né. Chiều sâu nằm ở thứ tự ra chiêu, trạng thái, đối tượng và cách đồng đội phối hợp. Đây là bản để duyệt, chưa tích hợp.

## Một đòn đến nơi

1. Xét chủ đích, thân còn sống, đúng lần sinh, cự ly và vùng. Tên đi chệch là trượt. Địch ngoài vòng không có sự kiện chạm. Cả hai đều không kích nội tại né. Không tự chuyển vị trí để tạo trượt.
2. Tôn trọng miễn và quyền của gói. Chỉ tiếp xúc trực tiếp cho né mới xét nguồn né đang có. Thành công hiện một chữ **Né** trên người đó, không trừ HP, không mất khiên, không gắn hiệu ứng cần trúng, không phản đòn mặc định. Không dịch chuyển, không thêm thời gian hồi thân. Người khác trong cùng vùng vẫn xét riêng. Gộp chữ trùng khi hiển thị không được gộp các lần tính lực.
3. Nếu không né, theo [CF02](../../../../TMB_COMBAT_FOUNDATION_DESIGN_CF02.md) và thẻ đã duyệt để giải quyết lực, phòng thủ, kháng, chia, hoãn nợ. Kháng choáng vẫn có thể nhận lực. Đỡ hết bằng khiên là đỡ. Không hiện «Né» cho hai trường hợp đó.
4. Không xét né lại ở kỳ độc, bỏng, nợ đã nhận, phản lực, tự trừ máu, chiêu chắc trúng hay trạng thái thuần. Đòn có nhiều nhịp sát thương độc lập xét theo đúng quyền mỗi nhịp. Ba kiếm cùng một cụm F10 chỉ có một lần chạm. Không dùng số vật thể vẽ để nhân số lần né.
5. Lướt F03, đẩy, hút và truy mục tiêu vẫn làm đổi vị trí theo thẻ. Chúng không tự cấp né. Nội tại đòi đi đủ quãng hoặc cắt đường đạn vẫn cần sự kiện thật. Không thay chúng bằng chữ Né. Chiêu chưa rõ quyền tiếp xúc tiếp tục chờ xác nhận.

**Ví dụ.** [P09 Kiếm Tu R4](../../SWORD_P09_LUU_ANH_KIEM_BO_STANDARD_CARD.md) ở Thần 100, một lần bốc từ 0 tới dưới 1. Dưới 0,10 né và xét cấp Thừa Hư, từ 0,10 đến dưới 0,30 chỉ né, phần còn lại qua bước né này. Nếu cửa cấp đang hồi, lượt hiếm vẫn né. Thừa Hư chỉ tăng một E hợp lệ đánh chính kẻ vừa bị né trước hạn. Không cho thêm 10% lên trên 30%, không thêm chỉ số chung cho 11 phái khác.

## Cách lên cấp và tự quyết

Bản nâng bổ sung mục 04, 06, 07 và 09 của [mẫu 12 mục](../../SWORD_SKILL_REVIEW_STANDARD_FORM.md). Các thẻ gốc, mốc học và quyền đã duyệt có ưu tiên cao hơn. Mỗi phái vẫn một kho 15 F, 13 P và E. Kế thừa đường tăng 1/25/50/75/100, mốc cảnh giới và quyền giữ bản cũ. Mỗi F chưa chốt có một cách dùng nâng cao ở bảng dưới. Nếu trùng chuyên tinh đang có thì dùng thay cách cũ, không cộng dồn. Cấu hình chọn trước phiên. Cấp 75 không tự mở chiêu chưa học.

Tất cả lựa chọn về hướng hay thời điểm do AI làm khi đến lượt. Dùng sự kiện đã xảy ra, trạng thái nhìn thấy và mục tiêu đang có. Khi còn nhiều phương án, ưu tiên cứu người dưới 30% nếu cứu được, sau đó phá thế kịp hạn, tiếp theo giữ mục tiêu hiện tại rồi ưu tiên cụm đông nhất. Hòa thì lấy mục tiêu gần hơn rồi ID ổn định. Không dự đoán kết quả ngẫu nhiên, tìm đường né vùng hay ra lệnh đồng đội bằng tay. Thiếu điều kiện dùng dạng gốc hợp lệ hoặc tiếp tục E. Quy tắc này thay các mô tả đòi phản xạ tay trong ví dụ cũ.

|Phái|Tình huống tự xử lý|
|---|---|
|[Kiếm](kiem.md)|Hạp phóng từng kiếm, mỗi thanh lại có 50% nối. Kiếm bị né vẫn có quyền bốc tiếp.|
|[Đao](dao.md)|Chín sóng tự căn lại sau mỗi ba sóng, đổi trục mất một sóng.|
|[Song Đao](song-dao.md)|Đích chết giữa chuỗi thì thu tay, không chém nốt vào khoảng trống.|
|[Thương](thuong.md)|Chín rồng tỏa đánh bầy. Gặp một Boss thì hợp hình giáng ba lần 40/30/30 trên ngân sách ba tiếp xúc tâm, cách 0,36 giây.|
|[Cung](cung.md)|Dấu săn quyết định sao rơi có nhịp hai. Tẩy đúng lúc cắt nhịp sau.|
|[Quyền](quyen.md)|Tự đặt thứ tự xóa nợ, chấp nhận kỳ gần khi muốn xóa khoản xa.|
|[Chưởng](chuong.md)|Ba nhiệt mới có 30% cơ hội chia Đại Chỉ thành chạm và dư chấn.|
|[Độc](doc.md)|Cổ giấu lực đến kỳ ba. Bị tẩy sớm mất phần đã dồn.|
|[Phù](phu.md)|Đọc nét Hỏa khi đơn mục tiêu, giữ Địa khi đông.|
|[Chú](chu.md)|Kiểm tra máu bên đỡ trước khi chuyển nợ, không phá sàn an toàn.|
|[Trận](tran.md)|Đủ bốn trụ mới khóa người gần tâm. Ba trụ còn nửa lực, Boss miễn khóa.|
|[Triệu Hoán](trieu-hoan.md)|Hộ pháp hóa xe mất quyền che trong chuyến đi, còn sói mới xét chuyến về.|

## Nội tại phối hợp

Giữ 156 điều kiện gốc. Thử 152 tương tác bổ sung khi học đủ chủ, chiêu theo sau và nội tại đạt 75. Bốn P Kiếm đã chốt chỉ theo thẻ gốc. Không trang bị ô mới. Chỉ bật cấu hình phối hợp trước phiên. Trong phiên mọi điều kiện tự xét. Không nhận tương tác bổ sung và biến thể chuyên tinh khác trên cùng nội tại. Chọn dạng gốc khi đi một mình.

- Mỗi đội nhớ lần gần nhất của từng nhóm trong 4 giây. Đồng minh khác phái phát tín hiệu, người nhận còn sống thực hiện chiêu cột ba. Mỗi tín hiệu dùng một lần, không phát ngược từ kết quả. Hồi 8 giây riêng cho nội tại nhận. Nếu nhiều P tranh cùng một lượt, xét mã tăng dần và chỉ trả kết quả đầu đủ điều kiện. Hết trận xóa hết. Tín hiệu đến sau ghi đè tín hiệu cùng nhóm.
- Ví dụ Cung phát tuyến bằng F10. Đao đặt F05 sau đó có thể dùng P09 Khắc Oán để hợp kích. Đòn hợp kích không ghi thêm nợ. Nếu Song Đao đã dùng tín hiệu tuyến cho P09 trước thì Đao không được dùng lại. Tín hiệu không tự tạo lần đỡ thật để cộng vào sổ gốc.
- Khi đòn chính bị né hoàn toàn, không phát tín hiệu dựa vào trúng. Hành động tạo vật, lập khiên hoặc đặt vùng có thể báo đã tạo thành công, riêng phần lực đến sau vẫn phải xét tiếp xúc. Chặn không sinh vòng lặp ngắt, thu hồi, kinh nghiệm hoặc chiến lợi phẩm.

|Tên|Tác dụng quy ước trong thử nghiệm|
|---|---|
|Bắt nhịp|Rút 0,12 giây khoảng chờ sau hành động tiếp theo, sàn 0,25 giây. Không cấp đòn mới.|
|Hộ bạn|Che người phát 86 đơn vị trong 2 giây. Lấy lớp lớn hơn, không nhân số khiên.|
|Tiếp sức|Hồi 78 cho người thiếu tỷ lệ máu cao nhất còn sống, không vượt trần.|
|Hợp kích|65 lực phụ vào đích còn sống, không tạo lượt hay lần né mới.|
|Phá thế|10 điểm vào cửa phá đang mở của Boss, hết cửa mất cơ hội. Đấu đội dùng chậm 18% trong 0,9 giây.|

## Phần đã mô phỏng và phần còn thiếu

[Danh sách](bo-chieu.csv) chứa đủ 348 dòng. Nhân/Tiên/Thần đo tại R10/20/30 ở cấp 100 giả định đã học hợp lệ. Số 1/1,32/1,75 nhân HP, công Boss và đơn vị phối hợp theo bậc. Đệ tử dùng HP cơ sở 6.900, phòng vệ quy ước 17%. Không dùng HP nhân vật thật. Đội đứng thành hai hàng, ba cột. Vùng thử dùng khoảng cách ô, tuyến dùng cùng cột. Không cắt ba mục tiêu. Không mô phỏng chạy khỏi vùng. Lệnh di chuyển đại diện bằng thay đổi nhịp vì đội hình đo cố định.

- **Điều đã chạy** · Vòng xoay tự động ưu tiên chiêu ít dùng và có xen E để quan sát đủ kho. X và hồi chiêu theo bảng, một số điều kiện thật như giấy, cực, mắt, tuổi cổ, khế, thú và hộ pháp. Hạp có chuỗi 50% không giới hạn cứng, lực sau bằng 72%, năm hệ đồng xác suất. Trụ xét 1,2 giây, nắp phụ chia 65/35. Đại Chỉ chia 70/30. Thiên Xa chia 65/35. [Hồ sơ Boss](../../../../../../godot/data/combat/pve_ranked_actions_v1.json) cung cấp pha, thời gian niệm, hồi, nhịp, hiệu ứng và ngưỡng phá. Lực mỗi nhịp chia theo số mốc.
- **Phép gần đúng** · Không chạy đủ mọi nhánh 12 mục. Đa số F dùng nhóm đơn, vùng, tuyến, chuẩn bị, hộ hoặc hồi. Nhóm chuẩn bị thường quy về 6% ở đòn kế. Một số CD và lượt con dùng lịch rút gọn. 152 P được đo qua tín hiệu thay cho logic nội tại gốc, 4 P Kiếm đo qua dấu, tốc, lửa và né rút gọn. Bộ đếm P04 là lần xử lý E, P02 là lần tiêu, P07 là lần đốt, P09 là né thành công. Chưa tái tạo đủ kháng, chí mạng, AI phòng thủ, đẩy, khóa, tất cả biến cố, nợ, vòng đời linh thể, quỹ hồi và cách tìm đường. Các thử nghiệm xoay đủ kho không quy định số ô chiêu.
- **Giới hạn riêng** · Điểm phá quy ước 35 cho phản chế và 10 cho vùng cản hoặc tín hiệu phá, cộng trước nhịp đầu. Trụ bị phá dùng xác suất độc lập 11% mỗi đối thủ ở 6v6, Boss không đánh trụ trong bài thử. Nhiệt đại diện qua E/F13/F15/F27. Chưa có va chạm tường, máu hạp và quay xe bị cắt giữa đường. Tín hiệu tính theo lúc thi triển hoặc chạm đầu, một số đòn trễ báo trước khi biết kết quả. Chưa dùng để kết luận hiệu năng hay cân bằng thật.
- **Kế thừa** · TSS05 9cd7c9ee → TSS06 def418ad → TSS07. Đã chạy bộ định tuyến Harness, phục hồi phạm vi skills/PvE/economy, tự kiểm 44 điều kiện qua hàm xuất của công cụ trên bản nguồn GitHub. Chưa chạy Godot hay CI. E + 11 thẻ Kiếm đã chọn vẫn giữ nguyên, F11 mở, P12 chỉ định hướng, giữ chờ 183 mã Chưởng và 136 cha còn thiếu. Không đổi Save v5, kinh tế, gameplay, tài nguyên, cấu hình triển khai hay trạng thái LOCK.
