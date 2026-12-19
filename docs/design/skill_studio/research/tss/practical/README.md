# TSS08 · Total Practical Combat

[Kết quả 12 phái](ket-qua.md) · [Sáu ngoại lệ](ngoai-le.md) · [Kho thẻ 12 mục](../README.md) · [Mốc mô phỏng trước](../myth/README.md) · [Quy tắc thử 156 nội tại](noi-tai.csv)

**Phạm vi C · đề xuất, chưa duyệt.** Kế thừa a3aed031. Mỗi phái có 1 E, 15 F, 13 P. Đã rà 192 đòn thường và chủ động, giữ 8 quyết định Kiếm, giữ cách dùng chính của 98 thẻ, đề xuất rút gọn 86 thẻ. Đối chiếu 156 nội tại với sự kiện của chính phái. Không lấy tín hiệu phối hợp thay cho điều kiện gốc. Cột thử là giả thuyết để đánh giá chi phí, chưa thay nội dung thẻ. Quyết định đã chọn được ưu tiên tuyệt đối.

[Kiếm](kiem.md) · [Đao](dao.md) · [Song Đao](song-dao.md) · [Thương](thuong.md) · [Cung](cung.md) · [Quyền](quyen.md) · [Chưởng](chuong.md) · [Độc](doc.md) · [Phù](phu.md) · [Chú](chu.md) · [Trận](tran.md) · [Triệu Hoán](trieu-hoan.md)

## Luật tự chiến

- Chỉ quyết định khi đến lượt hoặc khi nhận sự kiện liên quan. Kiểm tra sống, tầm, hồi chiêu, tài nguyên và mục tiêu trước. Cứu người nguy cấp hoặc phá niệm còn kịp, sau đó giữ mục tiêu. Cùng ưu tiên thì chọn mục tiêu gần, cuối cùng theo ID. Không cần người chơi điều khiển.
- Đứng nguyên khi né thành công và chỉ hiện Né. Không cấp né cho cả đội. Trượt khỏi vùng, chắn, kháng và né là các kết quả khác nhau. Lướt là hành động riêng. Không tìm đường né chiêu, không đọc kết quả ngẫu nhiên tương lai.
- Mỗi hiệu ứng chờ gắn với chủ, đích, đời đối tượng và hạn. Hết trận xóa. Không nối phản từ phản, không thêm EXP hoặc tài nguyên. Mỗi lần phóng Hạp có đúng một cơ hội 50% gọi kiếm kế, không cắt chuỗi theo số kiếm. Trụ, đại chỉ và xe dùng lại ngân sách TSS07.
- Giữ các mốc thành thạo và chuyên tinh. Quy tắc đơn giản được xét thay cách dùng tương ứng nếu duyệt, không cộng hai phiên bản. Không thêm ô hay nhánh. P12 Kiếm chỉ định hướng. F11 còn mở. Các mã Chưởng và liên kết cha còn chờ giữ nguyên.

## Bàn giao 19/12/2026 · PR #72

Đã rà 348 thẻ và chạy 8.544 trận mô hình, gồm 3.456 mẫu chính, 288 nền và 1.728 lần tắt bộ P của một phái, 3.072 kiểm tra độc lập. Tất cả dùng thứ tự chia sát thương cho Chú trước khi Quyền hoãn nợ. [Dữ liệu và cách tái lập](tai-lap.md). Cấu hình tuned ghi nhận 342 mã. Sáu nội tại còn lại được kiểm bằng ca riêng. Không kết luận cân bằng cuối, không chuyển các hệ số thử vào gameplay.

**Quyết định đề xuất** · Đơn giản hóa cách chọn hướng, giữ né tại chỗ. Bỏ quy đổi ở sáu trường hợp theo [ngoại lệ](ngoai-le.md), ưu tiên thẻ gốc ở những dòng đó. Không triển khai 152 tín hiệu cộng thêm cùng lúc. Cần đo đủ phạm vi đòn, thời gian thực chiếm lượt, số nhịp triệu hồi, điều kiện đổi thế và nguồn độc có thật trước khi duyệt cân bằng. Chưa đụng Godot, Save v5, CI, kinh tế, LOCK hoặc main.

## Đọc kết quả đúng phạm vi

Đây là mô hình ngoại tuyến dùng để phát hiện lỗi và so phương án. Đơn vị lực là % công quy ước. Nguồn X, CD và tuổi mở lấy từ [348 thẻ](../review/348.csv) và [đầu vào TSS07](../myth/bo-chieu.csv). Mỗi lần thử dùng cấp 100 ở R10, R20 hoặc R30. Tuổi học chỉ lọc phạm vi, không cấp quyền học. Chỉ số HP, công và giảm lực 17% kế thừa giả định TSS07. Không chuyển sang chỉ số nhân vật thật.

### Thay đổi so với TSS07

1. Tắt 152 tín hiệu phối hợp phụ trong cả ba cấu hình. Riêng từng P có bảng sự kiện đầu, sự kiện kết, thời hạn, điều kiện và hồi nội. Chỉ theo dõi sự kiện đã đăng ký của chủ, kiểm tra đích ở điều kiện cùng thân, dùng kết quả thực tế của đòn chính khi mô hình có tiếp xúc. Hiệu ứng phụ không tự gọi lại quy trình đánh trực tiếp. Không dùng tỷ lệ ra chiêu chung cho toàn phái.
2. Bốn P đã chọn của Kiếm dùng phép tính riêng như mô hình trước. P02 đếm tiêu dấu từ E, P04 đếm lần xử lý E, P07 đếm lần đốt khi còn thế, P09 đếm lần né. Chưa đủ điều chỉnh xác suất, thời hạn tầng và chuyên tinh của bản đã duyệt. P12 chỉ ghi cơ hội đủ bậc, không ép đổi E. Hàng không có sự kiện phải giữ số 0.
3. Bổ sung thời điểm kiếm linh và thú đánh, phần thưởng theo lần cắn thay cho đánh vùng ngay F10. Thêm sổ chia có sàn 30%, nợ Quyền trả trễ, kình, thử trạng thái độc, ba loại giấy, theo dõi đủ mắt, nhiệt và cửa dùng điểm phá. Lượt tương tác không bảo đảm có lợi, chẳng hạn ghi một khiên yếu hơn có thể không tăng khiên.
4. Vẫn dùng hai hàng ba cột và ánh xạ vùng của TSS07, không mô phỏng quãng chạy thật. Các cửa quay góc, di chuyển qua cạnh, đẩy, khoảng cách, tuổi vật thể, tẩy và phản được thay bằng trình tự đơn giản tại cột thử hoặc chưa có đủ tác dụng. Ví dụ giữ vốn, giữ mắt chỉ ghi trạng thái. Chặn đạn được ước lượng bằng chặn của khiên. Tốc bước quy thành nhịp, vài biến thể dùng thêm 6% cho đòn kế. Kiểm tra điều kiện và số lần xử lý không xác nhận toàn bộ hiệu ứng gốc.
5. Phép thử chưa mô tả hết sát thương con theo thế hệ, kháng, trượt, điều kiện mở từng chuyên tinh và mọi lần tung biến cố. Đòn hẹn trước có thể dùng đích cũ. Một số lệnh tính ở lúc phát lệnh, trúng nhiều thân có thể chỉ tách được đích chính. Không dùng số liệu này để chốt chi phí CPU hoặc kết luận hành vi Godot.

### Thí nghiệm

- Mẫu chính dùng 48 hạt mỗi bậc từ 823000 + 1000 × chỉ số bậc. Một hoán vị 12 phái chia hai đội, đổi bên khi đánh đội, mỗi nửa gặp 3 Boss cùng bậc. Cùng cách đặt hạt, các nhánh có thể tiêu số ngẫu nhiên khác nhau. 120 giây tối đa. Hết giờ 6v6 so tỷ phần HP còn lại, hòa nửa điểm. Boss phải hạ hẳn. Mỗi hạt tạo nhiều lượt liên quan nhau.
- **off** tắt P trong mô hình để đối chứng. **core** bật điều kiện P. **tuned** bật P, đổi ưu tiên ra chiêu và thử hệ số riêng của một số F. Thay đổi kết quả giữa hai cột cuối bao gồm cả hai tác động. Đây là thử nghiệm độ nhạy, không áp hệ số vào thẻ. Giữ nguyên Kiếm.
- **Tách từng phái** dùng 24 hạt mới mỗi bậc từ 858000 + 1000 × bậc, đi hai phía. Với cùng đội và seed, lần lượt tắt P của một người bên trái, giữ 11 người còn lại trong 6v6 hoặc 5 người còn lại khi đánh Boss. Mỗi hạt đánh một Boss theo vòng ba. Kết quả nhỏ, không suy ra thứ hạng chính thức.
- Số liệu [theo chiêu](kich-hoat.csv) chỉ ở tuned. team và boss là số lần dùng E/F hoặc xử lý P. try là lần gặp sự kiện kết, gate là qua kiểm tra trước khi xử lý. Bốn P Kiếm riêng không đi qua hai cột này. [Lực](luc.csv) ghi HP thực lấy đi, phần bị chắn và hồi nhận trên chính người nhận. Không dùng hồi nhận để chấm điểm người chữa. [Lịch](tran.csv) dùng mã phái 0–11 theo thứ tự mục lục và Boss −1 cho 6v6, 0–8 theo thứ tự trong [bảng Boss](boss.csv).
- [Thử biên](bien.csv) đưa sự kiện trực tiếp vào bộ lọc, tách khỏi trận tự chạy. yes là đủ tín hiệu, missing thiếu mở, late quá giờ, wrong sai điều kiện, cool đang hồi. Chỉ thử trường hợp phù hợp với quy tắc. Không cộng ca dựng vào số lần phát sinh trong trận.
