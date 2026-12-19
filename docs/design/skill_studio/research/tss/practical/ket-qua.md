# Kết quả cân bằng · TSS08

[Thiết kế](README.md) · [Mã và cách chạy](tai-lap.md) · [Ca tách riêng](ngoai-le.md) · [Thống kê theo mã](kich-hoat.csv)

**Giữ hệ số hiện tại để tiếp tục đánh giá.** Không đưa gói tăng lực hoặc đổi ưu tiên đồng loạt vào thẻ. Lợi thế Kiếm ở Tiên và Thần xuất hiện cả khi tắt nội tại trong mẫu đầu. Không thể quy toàn bộ chênh lệch cho P09. Mô hình quy đổi đường đánh, hỗ trợ và nhịp phụ khác nhau giữa các phái, nên kết quả phản ánh cả sai số này.

## 1. Đóng góp trong đội

[3.456 trận chính](tran.csv). Mỗi ô ghi % thắng của đội **có** phái đó, khi tắt P / bật P / thử cả hệ số và ưu tiên, 48 trận mỗi số. Hai cột cuối là số điểm phần trăm chênh khi bật riêng bộ P của phái so với tắt nó. Lấy từ [1.728 cặp](tach-phai.csv) dùng 288 trận nền chung và 1.728 trận tắt từng người. 72 so sánh mỗi ô. Đổi bên và dùng lại đội tạo tương quan, chênh nhỏ không đủ để xếp hạng. Không so cột đóng góp với tỷ lệ solo.

|Phái|Nhân|Tiên|Thần|Δ 6v6|Δ Boss|
|---|---:|---:|---:|---:|---:|
|Kiếm Tu|47,9 / 72,9 / 70,8|87,5 / 93,8 / 97,9|87,5 / 97,9 / 97,9|23,6|34,7|
|Đao Tu|54,2 / 52,1 / 54,2|50,0 / 43,8 / 39,6|64,6 / 50,0 / 47,9|1,4|11,1|
|Song Đao|33,3 / 41,7 / 45,8|35,4 / 31,2 / 27,1|31,2 / 29,2 / 29,2|5,6|15,3|
|Thương Tu|47,9 / 50,0 / 54,2|37,5 / 37,5 / 43,8|45,8 / 45,8 / 47,9|2,8|4,2|
|Cung Tu|45,8 / 37,5 / 39,6|60,4 / 52,1 / 50,0|56,2 / 56,2 / 56,2|-1,4|8,3|
|Quyền Tu|20,8 / 35,4 / 35,4|47,9 / 47,9 / 52,1|33,3 / 29,2 / 31,2|0,0|1,4|
|Chưởng Tu|58,3 / 60,4 / 60,4|58,3 / 54,2 / 52,1|64,6 / 50,0 / 50,0|4,2|4,2|
|Độc Tu|27,1 / 35,4 / 45,8|39,6 / 39,6 / 39,6|39,6 / 39,6 / 37,5|5,6|11,1|
|Phù Tu|56,2 / 54,2 / 66,7|45,8 / 45,8 / 50,0|50,0 / 43,8 / 45,8|0,0|1,4|
|Chú Tu|31,2 / 43,8 / 47,9|50,0 / 54,2 / 54,2|41,7 / 52,1 / 52,1|2,8|8,3|
|Trận Tu|62,5 / 58,3 / 66,7|45,8 / 45,8 / 50,0|54,2 / 50,0 / 50,0|5,6|4,2|
|Triệu Hoán|39,6 / 45,8 / 50,0|41,7 / 41,7 / 43,8|43,8 / 43,8 / 41,7|6,9|11,1|

## 2. Tách hệ số và cách chọn đích

[Mẫu kiểm tra độc lập](kiem-lai.csv) gồm 3.072 trận, 64 hạt mỗi bậc từ 870000 + 1000 × chỉ số bậc. 6v6 dùng năm cấu hình. Đánh Boss xoay lần lượt ba Boss mỗi bậc và dùng ba cấu hình có ý nghĩa ở đơn mục tiêu. Cùng luật chia trước rồi hoãn nợ. Không thay hệ số Kiếm.

- **core** giữ nguyên. **coeff** chỉ đổi X của 15 chiêu theo bảng cuối. **priority** chỉ thay thứ tự ra chiêu.
- **focus** ưu tiên người gây mất nhiều HP nhất ở khung ba giây liền trước nếu đạt 8% máu cơ sở. **local** giới hạn xét cùng cột hoặc cột kề. Cả hai chỉ là phép thử nhắm đích trên ô cố định, chưa xác minh tầm và đường thấy trong game.
- Khoảng cách là cao nhất trừ thấp nhất trong 12 tỷ lệ có mặt, theo điểm phần trăm. Tỷ lệ hạ Boss tính trên 384 lượt/cấu hình. Dấu trống là cấu hình không chạy.

|Mẫu|Chênh Nhân / Tiên / Thần|Đội có Kiếm % Nhân / Tiên / Thần|Hạ Boss %|
|---|---:|---:|---:|
|core|46,9 / 70,3 / 62,5|68,8 / 100,0 / 98,4|56,0|
|coeff|50,0 / 70,3 / 62,5|73,4 / 100,0 / 98,4|62,8|
|priority|34,4 / 65,6 / 62,5|56,2 / 96,9 / 98,4|70,6|
|focus|45,3 / 48,4 / 57,8|70,3 / 87,5 / 87,5|—|
|local|50,0 / 51,6 / 56,2|75,0 / 90,6 / 92,2|—|

**Kết luận.** Đổi ưu tiên khiến Boss dễ hạ hơn rõ rệt, trong khi đội có Kiếm vẫn thắng rất thường xuyên ở hai bậc sau. Đổi đích theo áp lực giúp giảm ưu thế đó ở Tiên nhưng có thể dồn hỏa lực quá mức vào tuyến sau. Không duyệt tự động bắt mục tiêu toàn bản đồ. Cần phân biệt chiêu trúng thật với chiêu chỉ được gọi khi xem lại bộ TSS07.

## 3. Boss trong mẫu chính

Mỗi dòng là 96 lượt mỗi cấu hình. [Theo chiêu](boss.csv) ghi số lần bắt đầu, bị phá, đã nhả ở phương án thử. Đếm gói đầu, chiêu bị dừng do kết thúc trận không phải phá thế.

|Boss|Hạ % tắt P / bật P / thử|Số chiêu riêng đã nhả|Số lần bị phá|
|---|---:|---:|---:|
|Thiết Giáp Sơn Viên|22,9 / 70,8 / 97,9|6|3|
|Xích Viêm Lang Vương|24,0 / 71,9 / 99,0|4|0|
|Bách Độc Chu Hậu|8,3 / 51,0 / 76,0|4|1|
|Lôi Ngục Tiên Tướng|9,4 / 44,8 / 75,0|3|6|
|Hàn Nguyệt Ảo Hậu|4,2 / 28,1 / 56,2|3|5|
|U Minh Cổ Tiên|17,7 / 49,0 / 85,4|3|9|
|Cửu Tiêu Kiếp Long|9,4 / 55,2 / 76,0|5|19|
|Bất Diệt Huyết Ma Tôn|11,5 / 52,1 / 82,3|5|32|
|Thái Sơ Pháp Tắc Đế|6,2 / 55,2 / 84,4|5|21|

## 4. Phương án từng phái

Các số dưới là hệ số nhân X Nhân / Tiên / Thần **đã thử, chưa áp dụng**. Nếu chỉ ghi chiến thuật thì không đổi X. Bảo toàn mọi mốc đã chọn và không cộng dồn với chuyên tinh.

|Phái|Biến số thử|Quyết định đề xuất|
|---|---|---|
|Kiếm Tu|Giữ nguyên|Giữ P09. Đo lại chi phí thời gian F01, số cụm F10 thật sự chạm, phản kiếm và phân thân trước khi bàn giảm lực.|
|Đao Tu|F10 × 0,9 / 1,0 / 1,0|Giữ chín sóng một trục. Không giảm cả chín vì một kết quả Nhân. Kiểm tra số sóng bị mất khi ngắt.|
|Song Đao|F01 × 1,2 / 1,3 / 1,4, F10 × 1,2 / 1,2 / 1,3|Ưu tiên liên đao cùng đích, kết thúc ở ranh đoạn nếu đích chết. Ngân sách 12 nhát phụ thuộc thời gian bám, không nhân bù toàn chuỗi.|
|Thương Tu|F07 × 1,1 / 1,1 / 1,1|Giữ một tuyến. Đo riêng sát thương cán và mũi trước khi tăng F07. Không buộc Boss đổi vị trí.|
|Cung Tu|F07 × 1,1 / 1,2 / 1,3|Giữ điều kiện cô lập khi chạm. Không mặc định ba tuyến đều trúng. Đo theo số tuyến thực chạm.|
|Quyền Tu|F07 × 1,2 / 1,3 / 1,4, F10 × 1,1 / 1,2 / 1,3|Ưu tiên dùng kình khi có thể trả hết nợ. Không lấy hồi F11 làm lượng hồi HP trực tiếp.|
|Chưởng Tu|F10 × 1,0 / 1,0 / 1,0|Không giảm Đại Chỉ theo tỷ lệ vùng. Theo dõi số thân vào tâm, số thân ở vành và nhiệt còn thực.|
|Độc Tu|F08 × 1,2 / 1,2 / 1,3, F10 × 1,2 / 1,2 / 1,3|Giữ F13 cho độc thật sắp trả, tách hồi do tẩy khỏi sát thương cổ. Không thêm độc giả để tăng tỷ lệ kích.|
|Phù Tu|F10 × 0,9 / 1,0 / 1,1|Khi có hai cực hợp lệ, ưu tiên F11 trước F20 nếu cần giữ đường nối. Chỉ tiêu cực đúng một lần. Bỏ điều kiện F03 thay cho đứt tuyến.|
|Chú Tu|F01 × 1,2 / 1,3 / 1,3, F10 × 1,2 / 1,3 / 1,4|Xét lượng được chia sau chắn và trước nợ. Không tự ghi nhiều khoản cho một chi trả. Hoãn F10 khi đội gần đầy HP.|
|Trận Tu|F07 × 1,1 / 1,2 / 1,3|Giữ mắt thứ ba khi cần cứu, không ép thu miền chỉ để tăng sát thương. Đo cả phần hồi thực.|
|Triệu Hoán|F01 × 1,1 / 1,2 / 1,3|Gọi sói trước F10. Tính đủ lượt cắn, mất liên lạc và thời gian hết tuổi trước khi tăng lực từng lượt.|

Phần tăng ưu tiên trong thử nghiệm gồm Song Đao F01/F10, Thương F07, Cung F07/F15, Quyền F07/F10, Độc F01/F08/F19 và F13 khi có độc, Phù F01/F07, Chú F01/F13/F15, Trận F01/F07 và F13 khi thiếu mắt, Triệu Hoán F01/F08/F10. Hạ ưu tiên Chú F10 khi người yếu nhất còn trên 90% HP.
