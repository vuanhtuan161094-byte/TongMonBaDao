# TSS10 · Đo riêng hiệu quả nội tại

[Thiết kế](README.md) · [Thử chung](test10.csv) · [Thử từng phái](iso.csv) · [Boss](stress.csv) · [Tái lập](lap.md)

**Chưa duyệt cân bằng.** 2.808 lượt thử chung, 4.356 lượt bật tắt theo phái, 324 lượt thay HP Boss. Tổng 7.488 lượt ngoại tuyến có dùng lại đối chứng. Không cộng thành các mẫu độc lập. Mỗi lượt tối đa 120s. Đơn và đội so tỷ lệ HP còn, Boss phải hạ thật.

## Tắt riêng rồi bật lại từng nhóm

Giữ bên kia cố định. 66 lượt mỗi số gồm 11 đối thủ × ba hạt × đổi bên. Kiếm giữ mốc so sánh. Kiểm tra đủ 33 ô bật lại đều tái lập đúng bảng thử chung.

|Phái|Nhân|Tiên|Thần|
|---|---:|---:|---:|
|Đao Tu|38→46|47→52|41→50|
|Song Đao|14→53|42→60|31→58|
|Thương Tu|28→34|25→28|24→25|
|Cung Tu|10→15|37→38|28→34|
|Quyền Tu|1→12|11→36|9→44|
|Chưởng Tu|17→26|39→47|38→43|
|Độc Tu|2→29|1→13|5→12|
|Phù Tu|15→21|0→1|0→0|
|Chú Tu|40→58|17→30|17→38|
|Trận Tu|0→0|1→6|5→9|
|Triệu Hoán|24→37|10→19|9→17|

Quyền và Song Đao phụ thuộc mạnh vào HP và chuỗi đánh. Phù Thần vẫn 0/66 dù có bóng phù. Cần kiểm tra chu kỳ cấp giấy và việc F20 tiêu cực trước F11. Trận Nhân chưa nhận đủ lợi ích khi đấu một người. Không dùng kết quả này giảm Kiếm hoặc tăng đồng loạt 11 phái.

## Bật cùng lúc

Theo thứ tự Nhân / Tiên / Thần. Mỗi ô tắt → bật. 18 trận đội có phái ở bên được ghi mỗi bậc. Đổi cả đối thủ nên có thể giảm điểm dù thử riêng tăng.

|Phái|Đơn trên 66|6v6 trên 18|
|---|---:|---:|
|Kiếm Tu|66→65 / 66→66 / 66→66|13→11 / 18→17 / 15→16|
|Đao Tu|54→46 / 55→52 / 60→50|12→12 / 11→9 / 11→11|
|Song Đao|31→53 / 54→60 / 43→58|7→7 / 5→6 / 7→7|
|Thương Tu|47→34 / 34→28 / 37→25|6→5 / 11→10 / 10→11|
|Cung Tu|23→15 / 42→38 / 44→34|9→7 / 9→9 / 5→5|
|Quyền Tu|6→12 / 23→36 / 18→44|8→8 / 8→9 / 9→10|
|Chưởng Tu|31→26 / 52→47 / 52→43|10→11 / 12→12 / 10→10|
|Độc Tu|12→29 / 12→13 / 9→12|6→5 / 5→6 / 6→7|
|Phù Tu|28→21 / 4→1 / 0→0|10→9 / 7→5 / 8→8|
|Chú Tu|54→58 / 28→30 / 32→38|9→9 / 8→7 / 10→10|
|Trận Tu|1→0 / 4→6 / 12→9|9→10 / 12→12 / 11→12|
|Triệu Hoán|43→37 / 22→19 / 23→17|9→8 / 8→6 / 6→7|

## Độ nhạy Boss

Mỗi số là lượt thắng trong 12. Giữ nguyên đội, chỉ nhân HP giả định. Mốc giữa phân hóa tốt hơn. Không áp dụng hệ số thử cho Boss thật.

|Boss|×1|×1,5|×2|
|---|---:|---:|---:|
|Thiết Giáp Sơn Viên|12|8|0|
|Xích Viêm Lang Vương|12|10|0|
|Bách Độc Chu Hậu|12|5|0|
|Lôi Ngục Tiên Tướng|12|6|0|
|Hàn Nguyệt Ảo Hậu|12|2|0|
|U Minh Cổ Tiên|12|9|0|
|Cửu Tiêu Kiếp Long|12|5|0|
|Bất Diệt Huyết Ma Tôn|12|2|1|
|Thái Sơ Pháp Tắc Đế|12|8|0|

## Phạm vi được đo

- Giữ bộ E/F từ TSS07 với nhịp và nợ fist của TSS09. Kiếm vẫn dùng mô hình cũ cả hai bên thử. Loại quy tắc P cũ ngoài Kiếm trong bảng sự kiện, giữ tài nguyên nền. Vì thế đây là thử thêm các P được chọn vào nền rút gọn. Không phải so sánh trọn bộ cũ với trọn bộ mới.
- 14 P ngoài Kiếm được diễn giải một phần hoặc toàn phần. Đao P04, Song Đao P02/P04, Thương P02, Cung P02, Quyền P02, Chưởng P02/P04, Độc P02, Phù P02, Chú P02/P04, Trận P02, Triệu Hoán P02. Các P còn lại chưa kết luận tần suất thật.
- Giả định công 100, DEF 60, k=2, crit cơ sở 10%, hệ số 1,5 ở lượt chính có gắn mã, chưa tính đủ kháng crit, hút máu, trang bị hay Ngũ Hành. Chỉ phần chuẩn P04 Chưởng bỏ DEF. HP Quyền tăng khi khởi tạo, một số ngưỡng AI còn dùng HP nền. Tăng HP không sửa Save.
- Lưới cố định thay vị trí thật. Xấp xỉ mũi thương bằng E, luân tay bằng E/F01/F07 trúng, đẩy bằng E Chưởng trúng địch thường, vùng mắt bằng ô gần chủ, tuyến F10 Trận thêm hai kỳ ở tâm. Cắn thú giả định còn kết nối. Chưa xét toàn bộ xác suất, quãng đường, biến thể, sáu ngoại lệ riêng hay từng cấp. Kết quả không chứng minh đã triển khai 348 kỹ năng.
