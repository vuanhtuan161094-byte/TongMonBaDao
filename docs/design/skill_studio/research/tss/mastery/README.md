# TSS11 · Nội tại 12 phái

Kế thừa 907ef57f. [TSS10](../rebuild/README.md) · [Mẫu 12 mục](../../SWORD_SKILL_REVIEW_STANDARD_FORM.md) · [390 cơ chế](../rebuild/r19.csv) · [CF02](../../../TMB_COMBAT_FOUNDATION_DESIGN_CF02.md) · [Hợp đồng học](../../SWORD_LEARNING_MASTERY_SPECIALIZATION_CONTRACT.md). Harness 52 kiểm tra, 15 tình huống. Mỗi dòng dưới đây gồm 13 thẻ. Những điều khoản chung này là một phần của từng thẻ.

## Điều khoản chung

- **02** Mốc R ghi theo thứ tự Nhân/Tiên/Thần có thể học. Mở tại tầng đầu sau khi đủ điều kiện, dạng kế cần dạng trước đạt 100 trừ lần đầu của họ. Chưa gán nguồn, thầy, độ hiếm, thời gian hoặc phí mới. Đủ R không tự cấp. Không yêu cầu thêm ô nội tại.
- **03–04** Không niệm riêng, không chi tài nguyên hoặc hồi nội bộ ngoài điều ghi rõ. Theo tiếp xúc và tầm nguồn, không tự mở tầm. Khi không ghi riêng, thưởng cho lượt kế hết khi tiêu hoặc hết giao tranh, làm mới thay chồng. Mỗi chủ, thế hệ và mục tiêu giữ trạng thái riêng. Đòn hụt không sinh thưởng trúng. Mất nguồn hoặc đổi thế hệ hủy phần chưa cam kết. Chuỗi ở §04 là tình huống phòng thử, thời gian thử không đặt thêm hạn cho thẻ đã chọn. Thông số Kiếm ưu tiên thẻ được duyệt. Tên kế thừa để tra cứu.
- **05–06** v là trị số đo ở cấp 100 của bậc tương ứng. Với P ngoài Kiếm, v tăng theo các mốc ghi trong thẻ, nối tuyến tính giữa mốc, các ngưỡng và trần giữ nguyên. Mốc 100 là trị số đầy đủ, không cộng cả hai bậc. Phép thử giả định đủ điều kiện học. XP Kiếm theo CG-D01–03, đề xuất áp dụng ngoài Kiếm khi phù hợp. X(L)=round(100000×((L−1)/99)^1,65), trần min(100,max(0,10×(R−10a))) với a=0/1/2. Hiệu chuẩn 30/45/60 giờ thời gian chiến đấu hữu ích. Chỉ nhận thời gian có xác nhận thực hành đúng họ theo hợp đồng, không nhân XP theo số đích hay đòn con.
- **07** Mặc định dùng tự động. Chuyên tinh nếu có chọn trước phiên thay mặc định, không đổi trong trận. Mốc L50 tự động và L75 tùy chọn theo [TSS10](../rebuild/tien-cap.md) trừ quyết định riêng.
- **08–09** Trực tiếp xét chí mạng, kháng, DEF sau xuyên, chắn và chia theo CF02. Hút máu theo HP thực mất. Đòn phụ không tự sinh crit, hút máu, trang bị, Pháp bảo, Phù, Chân văn hay vòng phản. Giữ +25. Boss giữ miễn khống chế, không chuyển thành sát thương. Solo bỏ điều kiện thiếu bạn, bầy chọn đích hợp lệ gần nhất nếu ngang ưu tiên, đội không nhân quyền qua phân thân. Không chạy để né, không có đích thì trở lại vòng đánh.
- **10–12** Chỉ báo khi có kết quả thật, âm báo một lần lúc tiêu quyền. VFX và runtime chưa triển khai. Bằng chứng là mô phỏng sự kiện có kiểm soát, x do phòng thử cấp, v theo bậc. Không chứng minh kích hoạt tự nhiên, đầy đủ hình học, tần suất trong trận, Save, hiệu năng hay cân bằng. Giữ mọi LOCK, chưa merge.

## Kết quả

[Đọc bàn giao TSS11 cho phiên tiếp theo](#bàn-giao-tss11-cho-phiên-tiếp-theo)

[Thử 156 nội tại](lab.md) · [299 trường hợp theo bậc](out.csv). Kiểm riêng sự kiện ở cấp 100. Đã sửa phân bậc R30. Chưa duyệt cân bằng thực chiến.

## Tra cứu 12 phái

- [Kiếm Tu](kiem.md)
- [Đao Tu](dao.md)
- [Song Đao](song-dao.md)
- [Thương Tu](thuong.md)
- [Cung Tu](cung.md)
- [Quyền Tu](quyen.md)
- [Chưởng Tu](chuong.md)
- [Độc Tu](doc.md)
- [Phù Tu](phu.md)
- [Chú Tu](chu.md)
- [Trận Tu](tran.md)
- [Triệu Hoán](trieu-hoan.md)

## Bàn giao TSS11 cho phiên tiếp theo

**Trạng thái Q05** · Đã có thiết kế và phép thử riêng cho 156 nội tại. Chưa xác nhận tần suất tự kích trong trận, cân bằng 12 phái hoặc gameplay Godot. Chưa có lệnh triển khai TSS12. Không tự chuyển sang sửa runtime.

### Mốc cần giữ

|Mốc|Dùng để làm gì|
|---|---|
|[907ef57f](https://github.com/vuanhtuan161094-byte/TongMonBaDao/commit/907ef57f)|TSS10, 348 thẻ và thử từng phần 14 nội tại ngoài Kiếm. Giữ làm đối chứng lịch sử.|
|[b014bd7a](https://github.com/vuanhtuan161094-byte/TongMonBaDao/commit/b014bd7a)|Bản đúng sau khi bổ sung 12 P30. Đọc toàn bộ 12 trang ở mốc này hoặc bản kế thừa. Các commit phái trước sửa không đủ số đo R30.|
|[edccb4c9](https://github.com/vuanhtuan161094-byte/TongMonBaDao/commit/edccb4c9)|Checkpoint Q05 và đường dẫn khôi phục qua Harness cho skills và combat.|
|b43a86a9|HEAD khi đối chiếu bàn giao. Đã so 12 trang, cases.csv, out.csv và hai khối mã trong lab.md với bản dùng để chạy lại. Khi tiếp tục luôn kiểm tra HEAD mới trước khi ghi.|

Giữ PR #72 trên nhánh integration/pve-p0-playable-ui-20261103, không force, không merge main. Đọc [quyết định sau reset](../../../../decisions/README.md), [CF02 §12](../../../TMB_COMBAT_FOUNDATION_DESIGN_CF02.md), [hợp đồng tiến cấp](../../SWORD_LEARNING_MASTERY_SPECIALIZATION_CONTRACT.md) và [hồ sơ Kiếm](../../sword/README.md). Giữ E, F01/F03/F05/F06/F07/F08/F10 và P02/P04/P07/P09 đã chọn. F11 còn mở, P12 chỉ chọn hướng. Không phục hồi nhánh A/B hay trần ba mục tiêu. Né tại chỗ, không điều khiển chạy để né. Giữ Save v5, Tu Vi, Luyện Thể, kinh tế, trang bị +25, điều kiện nguồn học và các LOCK khác. Không suy ra quyền tự học từ cấp R.

### Đọc và tái lập

1. Lấy HEAD mới của PR72. Chạy trong checkout tương ứng, thay HEAD_SHA bằng SHA đầy đủ vừa lấy. Lặp lại với combat để kiểm tra hai đường dẫn. Hai gói đều phải tìm thấy mastery/README.md và mastery/lab.md. Mốc bàn giao đạt 52 kiểm tra với 15 tình huống.
   
       node tools/luna/tmb_skill_router.cjs --expected-head HEAD_SHA --domain skills --task "nội tại TSS11" --recover
       node tools/luna/tmb_skill_router.cjs --expected-head HEAD_SHA --self-test

2. Dùng [R19](../../SKILL_KNOWLEDGE_MASTER_INDEX_R19.md) để tra nguồn K và [bảng đối chiếu](../rebuild/r19.csv) để tìm nơi dùng. 390 là số tham khảo. TSS10 dùng trực tiếp 61 mẫu trên 348 mã. Không nhân số nội tại dựa trên số tham khảo. Từng thẻ đọc cùng điều khoản chung ở đầu trang.
3. Chép 12 trang phái, [cases.csv](cases.csv) và [348.csv](../review/348.csv) vào thư mục tạm. Lưu riêng bản [out.csv](out.csv) đã bàn giao để so sánh. Chép hai khối từ [lab.md](lab.md) thành lab.py và check.py. Chạy Python 3.12, lần lượt python lab.py và python check.py, bật assert. So đầu ra với bản lưu. Không chạy trong thư mục nguồn trò chơi.
4. Kết quả tái lập trùng từng byte. Có 156 cặp phái–mã, 1.872 mục, 47 trường hợp Nhân, 96 Tiên, 156 Thần. 299 là tổng tổ hợp hợp lệ ở cấp 100, gồm đúng 12 P30. Độc P09 chỉ từ R11. Công thức bậc là (R−1)//10. Không dùng R//10. Kiểm độc lập với các biên 10, 20, 30 và từng mốc trong 348.csv.
5. Có 1.629 kiểm tra sự kiện, 12 cặp ngưỡng và 12 kiểm tra tương tác hoặc giới hạn. 28.271 lượt đo gồm 271 mẫu tất định và 28 cấu hình ngẫu nhiên × 1.000. Đây không phải 28.271 trận. Mỗi phép thử nhận đầu vào x đã chuẩn bị và đo một đầu ra. Không dùng cột positive làm tỷ lệ kích hoạt thực chiến.

|Tệp|SHA-256 khi bàn giao|
|---|---|
|cases.csv|73e5b3d81a41ea02587b6412bb85633aa0300060d38bb92e2cb618fc99b8e986|
|out.csv|7573e467dc8ec9cbc070f6da9a64e403b79b8842831a205da2fe1cec8c7df2d4|

### Công việc còn mở theo từng phái

Nếu chủ dự án duyệt mô phỏng tích hợp, ưu tiên chứng minh nguồn phát thực tế trước khi chỉnh lực. Bảng dưới là danh sách cần kiểm, không phải kết quả đã đạt.

|Phái|Chuỗi cần kiểm trong trận|Sai lệch cần tránh|
|---|---|---|
|Kiếm|P09 né → P22 phản, P24 ảnh → P28 cứu, P30 mở rồi tiêu|Né hiếm nằm trong tổng né. Không cho phản kích tự gọi lại.|
|Đao|F08 → F11, tích chặn P09 và dư F15 → F29|Tách từng nguồn và trừ sổ đã tiêu. F10 không nhận chín lần thưởng P04.|
|Song Đao|Luân tay P02, P04, sáu đoạn F10 → P22, F15 → P30|Đếm lượt thật, không đếm hình chém. Hồi chia phải trừ khỏi chủ.|
|Thương|Cán → mũi, P02 và P14 xuyên, P26 cắt tuyến|Phân biệt thân, không cộng xuyên hai lần trên DEF ban đầu.|
|Cung|E cùng thân → P02, P09 cô lập, P30 theo khoảng cách|Đổi đích xóa tầng. Kiểm tra cô lập tại tiếp xúc, không bỏ qua tường.|
|Quyền|P02 tăng HP → F13 trả vốn, F08 hoãn, F11 xóa, P26 dời nợ|Tính đúng HP tối đa mới. Chắn và chia trước hoãn, không giảm lại nợ.|
|Chưởng|P02 nhiệt, P04 và P30 đổi lực, F29 tiêu nhiệt|Chỉ đổi phần lực đã trừ khỏi phần thường. Không cộng hai tỷ lệ bỏ DEF.|
|Độc|P02 theo HP, P24 bỏ trễ F13, P30 theo từng liều F29|Nguồn độc phải có kỳ thực. Giữ trần Boss, đúng 130% chưa kích P30.|
|Phù|F08 → F11 hoặc F20, P12/P24 nối cực, P02 và P30 in bóng|Theo dõi giấy, số cực, tuyến đứt và bóng phụ. P30 thay lần bốc P02.|
|Chú|P02 hụt → xét né, F13/F15 chia, P30 cạn quỹ|Hụt không xét né lại. Không vượt sàn gánh hoặc phát sinh phản dây chuyền.|
|Trận|P02 theo mắt, F10 ba cạnh, F20 bốn trụ, P30 giữ hào quang|Đo từng cạnh ở thời điểm chạm. Ba trụ còn nửa lực, không nhốt.|
|Triệu Hoán|P02 cắn, P09 kiếm rồi E, F20 hợp nhất, P30 cùng thân|Đồng hồ độc lập, không bắn khi đã thu kiếm hoặc tính hai lần HP thú.|

### Phạm vi đề nghị cho lần kế tiếp

Đề xuất TSS12 nếu được chọn. Đọc 12 E và 180 F từ [kho thẻ](../review/348.csv), [tự chiến](../practical/README.md), [cộng hưởng](../rebuild/README.md) cùng 156 P tại đây. Sinh sự kiện từ hành động thật của mô hình. Báo riêng số cơ hội, số đủ điều kiện, số kích hoạt, số có hiệu lực và nguyên nhân bị loại theo từng phái, bậc, 1v1, 6v6 và chín Boss. Giữ ca dựng riêng ngoài thống kê trận. Ghi hạt, đổi bên, đối chứng bật/tắt và đường tái lập. Không giảm Kiếm hay tăng đồng loạt các phái dựa vào TSS10. Giữ riêng đánh giá thiết kế, số đo ngoại tuyến và bằng chứng Godot. Bàn giao theo từng phái vào cùng PR, kiểm HEAD trước mỗi lần ghi.

