# TSS07 · Đo tự chiến

[Phạm vi](README.md) · [Trận](tran-dau.csv) · [Theo chiêu](do-phu.csv) · [Phối hợp](lien-phai.csv) · [Boss](boss.csv) · [Tái lập](tai-lap.md)

**Chưa đủ cơ sở chốt cân bằng.** Kiếm có né, tốc đánh và dấu riêng trong khi nhiều hiệu ứng của phái khác mới quy về nhóm. Chênh lệch có thể đến từ cách tính. Không dùng số dưới để tự giảm P09 hay nâng cả phái.

4.320 trận trên 80 hạt số mỗi bậc. Gồm 1.440 trận 6v6 và 2.880 trận đội 6 đánh Boss. Mỗi hạt chia 12 phái vào hai đội không trùng, đổi bên khi đối kháng, mỗi nửa đánh từng Boss cùng bậc. Tối đa 120 giây. 6v6 tính đội còn nhiều tỷ phần máu hơn khi hết giờ, hòa tính nửa. Boss đòi hạ hẳn. Các lượt cùng hạt có liên hệ.

|Ghi nhận khi bật phối hợp|6v6 · 480 trận|Boss · 1.440 trận|
|---|---:|---:|
|E đã dùng|12|12|
|F đã dùng|180|180|
|P có sự kiện đại diện|156|156|
|Tiếp xúc xét P09|24307|6646|
|Né tại chỗ|6109|1689|
|Thừa Hư được cấp|1128|477|
|E tiêu đúng đích|636|450|
|Hạp đã phóng|638|1308|
|Kiếm đã phóng|1256|2645|
|Đủ bốn trụ|336|1431|
|Còn ba trụ|217|0|
|Hai nắp quan|71|356|
|Đại Chỉ|284|572|
|Có dư chấn|36|101|
|Thiên Xa|192|414|
|Xe trở về|42|67|

Ba dòng đầu đếm mã duy nhất, còn lại đếm sự kiện. 152 nội tại góp qua phối hợp, 4 nội tại Kiếm dùng phép tính riêng. Dư chấn và xe về trên mọi lượt thấp hơn 30% vì còn yêu cầu nhiệt hoặc linh thú. [Bộ đếm](thong-ke.csv).

## Độ nhạy của kết quả đội

Mỗi ô là % thắng của đội có phái đó trên 80 lượt khi tắt phối hợp → bật → thử thay hệ số. Hệ số thử nhân X của 11 phái, kể cả hồi và chắn. Giữ Kiếm làm mốc. **Bác bỏ đưa bộ nhân vào thẻ** vì nhiều dòng chạm cận 2,2 mà chênh lệch vẫn lớn.

|Đội có|Nhân|Tiên|Thần|
|---|---:|---:|---:|
|Kiếm Tu|71.2 → 68.8 → 60.0|95.0 → 96.2 → 57.5|98.8 → 98.8 → 72.5|
|Đao Tu|66.2 → 62.5 → 58.8|55.0 → 56.2 → 63.7|43.8 → 42.5 → 56.2|
|Song Đao|41.2 → 41.2 → 56.2|37.5 → 43.8 → 51.2|43.8 → 42.5 → 46.2|
|Thương Tu|46.2 → 42.5 → 43.8|51.2 → 53.8 → 57.5|43.8 → 42.5 → 48.8|
|Cung Tu|48.8 → 46.2 → 46.2|33.8 → 33.8 → 47.5|48.8 → 46.2 → 50.0|
|Quyền Tu|45.0 → 42.5 → 40.0|45.0 → 51.2 → 43.8|48.8 → 46.2 → 51.2|
|Chưởng Tu|56.2 → 56.2 → 53.8|47.5 → 48.8 → 60.0|58.8 → 57.5 → 58.8|
|Độc Tu|37.5 → 38.8 → 40.0|42.5 → 41.2 → 40.0|31.2 → 31.2 → 33.8|
|Phù Tu|62.5 → 62.5 → 56.2|53.8 → 56.2 → 58.8|52.5 → 50.0 → 51.2|
|Chú Tu|37.5 → 36.2 → 58.8|48.8 → 47.5 → 40.0|50.0 → 50.0 → 43.8|
|Trận Tu|58.8 → 55.0 → 56.2|47.5 → 45.0 → 47.5|40.0 → 37.5 → 51.2|
|Triệu Hoán|36.2 → 32.5 → 45.0|42.5 → 41.2 → 32.5|47.5 → 47.5 → 28.7|

|Bậc|Chênh cao nhất và thấp nhất khi bật|Sau thử hệ số|Trận đổi kết quả khi bật trên 160|
|---|---:|---:|---:|
|Nhân|36.2 điểm %|20.0 điểm %|15|
|Tiên|62.5 điểm %|31.2 điểm %|8|
|Thần|67.5 điểm %|43.8 điểm %|4|

## Đội sáu người săn Boss

Thứ tự 0–8, mỗi dòng 160 lượt mỗi cấu hình. HP và công trước nhân bậc chỉ dùng đặt sức ép để thấy ba pha. Đã dò khoảng thử trên mẫu trước. Không so độ khó thật giữa các Boss. Cột nhả đếm lần có gói đầu tiên, kể cả khi chưa trúng ai.

|Boss|HP / công thử|% hạ khi tắt → bật|Giây trung vị bật|Tới pha 3|Niệm riêng|Bị phá|Đã nhả|
|---|---:|---:|---:|---:|---:|---:|---:|
|Thiết Giáp Sơn Viên|32500 / 770|33.8 → 51.9|71.6|160|3510|2|3465|
|Xích Viêm Lang Vương|42700 / 900|32.5 → 49.4|78.5|160|2551|2|2522|
|Bách Độc Chu Hậu|38100 / 825|19.4 → 39.4|72.7|160|2229|1|2201|
|Lôi Ngục Tiên Tướng|48000 / 960|32.5 → 47.5|78.9|160|1961|26|1909|
|Hàn Nguyệt Ảo Hậu|48000 / 960|20.0 → 33.1|79.8|160|1969|31|1922|
|U Minh Cổ Tiên|53500 / 1000|36.2 → 56.2|87.9|160|2157|28|2094|
|Cửu Tiêu Kiếp Long|41600 / 850|35.0 → 50.0|65.5|160|3028|38|2971|
|Bất Diệt Huyết Ma Tôn|36300 / 825|38.1 → 50.0|69.6|160|3371|45|3292|
|Thái Sơ Pháp Tắc Đế|43900 / 870|41.2 → 51.9|70.1|160|3500|39|3423|

Niệm trừ bị phá và đã nhả là lượt chờ khi dừng trận hoặc Boss đã chết. Cả 38 chiêu riêng và 9 đòn thường đều có lần nhả.

## Tín hiệu phối hợp phổ biến nhất theo phái nhận

Tần suất cao chưa chứng minh mạnh. Mỗi ô ghi bên phát → nội tại và số lần xử lý.

|Phái nhận|6v6|Boss|
|---|---|---|
|Kiếm Tu|Thương Tu → P18 (104)|Thương Tu → P18 (217)|
|Đao Tu|Song Đao → P04 (262)|Song Đao → P04 (599)|
|Song Đao|Kiếm Tu → P12 (237)|Chưởng Tu → P12 (504)|
|Thương Tu|Song Đao → P04 (312)|Song Đao → P04 (682)|
|Cung Tu|Chú Tu → P02 (307)|Chú Tu → P02 (816)|
|Quyền Tu|Song Đao → P02 (335)|Song Đao → P02 (742)|
|Chưởng Tu|Thương Tu → P04 (445)|Thương Tu → P04 (1073)|
|Độc Tu|Song Đao → P04 (233)|Song Đao → P04 (583)|
|Phù Tu|Độc Tu → P02 (596)|Độc Tu → P02 (1431)|
|Chú Tu|Song Đao → P02 (332)|Song Đao → P02 (788)|
|Trận Tu|Thương Tu → P09 (174)|Thương Tu → P09 (385)|
|Triệu Hoán|Thương Tu → P09 (172)|Thương Tu → P09 (417)|

**Khuyến nghị.** Giữ hệ số gốc. Đo riêng lượng chuyển và hồi hữu ích của Chú, Quyền, Độc. Đếm thời gian thú còn sống và số lượt thực đánh. Cần cùng độ chi tiết với Kiếm trước khi sửa lực.
