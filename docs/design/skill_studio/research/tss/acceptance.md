# TSS03 · Điều kiện thử thiết kế

Bản đề xuất. Các phép tính dưới đây minh họa quyết định, không phải kết quả chạy game. Chưa duyệt hệ số, giới hạn hiệu năng hay định mức số mục tiêu.

## Ràng buộc kế thừa

- [CF02](../../../TMB_COMBAT_FOUNDATION_DESIGN_CF02.md) FD01–08 theo lựa chọn B. Hình học và tính hợp lệ quyết định đối tượng. Không hồi sinh trần AoE ba mục tiêu. Kiểm tra xuyên qua hơn ba thân trên một đường. Tốc độ đánh thường có sàn 0,25 giây mỗi đòn. Không biến sàn thành giới hạn cộng tốc đánh.
- Giữ k = 2 làm mốc đối chiếu chỉ số, hệ số tương khắc cơ sở 1,25 và 0,8. Thuộc tính lịch sử như wind, nether và lightning không tự ánh xạ vào Ngũ Hành. Tương tác mở rộng cần có thẻ riêng. Chưa gán hệ cho mọi cơ chế mới.
- Khi chuyển bậc, đối chiếu mốc thành thạo 100 bậc trước và yêu cầu không thoái lui. Không tự đặt lại cấp, phí học hoặc mốc mở. Từng phái có ví dụ tiến hóa đánh thường và một hướng đặc trưng trong [hồ sơ](schools.md). Kỹ năng chỉ xuất hiện từ Tiên hoặc Thần không bị ép tạo bản Nhân.
- Phân biệt chủ sở hữu, người hành động, nguồn chỉ số, người trả giá và người được ghi công. Mỗi pha có quyền tiếp xúc, chí mạng và kích hoạt riêng. Giữ nguyên ngoại lệ ghi trong thẻ đã chọn. Đòn phụ không mặc nhiên tạo lượt gốc.
- Khi giải quyết một tiếp xúc, kiểm tra mục tiêu còn đúng thế hệ, vị trí, né, sát thương và phòng thủ, tương khắc, giảm trừ, lớp chắn, mất máu thật rồi phản ứng hợp lệ và kết quả sinh tử duy nhất. Chia thương và nợ mới cần thẻ quy định lớp xử lý trước khi thử phối hợp. Không tính sát thương danh nghĩa là phần đã chặn.

## AI chọn kỹ năng như thế nào

1. Ghi nhận sự kiện quan sát được gồm mục tiêu đổi hướng, bắt đầu vận công, nguy cơ đồng đội, vùng sắp đóng, tài nguyên sắp hết hạn. Không đọc trước số ngẫu nhiên hoặc ý định bí mật.
2. Loại phương án chưa học, bị khóa, hết tài nguyên, thiếu đường đi, đến muộn, ngoài tầm dự kiến hoặc trùng bảo hộ đã đủ. Xét cả đánh thường, bước, chờ có hạn và rút lui. Quyết định trước cam kết có thể thay đổi, sau cam kết tuân theo thẻ.
3. So mức tổn thất có thể ngăn trước lần quyết định kế. Khi không cần cứu nguy, so sát thương hữu dụng sau trừ phần thừa, thời gian kiểm soát hợp lệ, giá trị tài nguyên còn lại và rủi ro bị kẹt lúc hồi. Quy đổi bằng thời gian mục tiêu còn sống và giá trị hành động thay thế, không cộng trực tiếp giây với HP.
4. Trong đội sáu, ghi ý định theo mục tiêu và hạn tới nơi. Thấy đồng đội đã đủ phá chiêu thì giữ lần ngắt khác. Nếu người thứ nhất bị ngắt, nhả ý định ngay. Không khóa độc quyền mục tiêu. Hòa điểm thì ưu tiên hành động đang theo, sau đó dùng khóa ổn định.
5. Kiểm tra lại ở thời điểm thật. Hụt không sinh phần thưởng trúng, đối tượng đã chết không tự chuyển đòn sang kẻ khác trừ khi thẻ cho phép. Chờ kết thúc tại sự kiện dự kiến hoặc khi phương án đánh thường có ích hơn.

### Ba phép thử tay

|Tình huống minh họa|Tính toán|Hành vi mong đợi|
|---|---|---|
|Trận sắp chín|Nổ bây giờ trúng 4 địch × 60 = 240. Đợi chỉ còn 2 × 100 = 200. Cùng chi phí và không có sát thương thừa.|Nổ ngay. Đổi dự báo còn 3 địch thì đợi nếu không có nguy cơ khác.|
|Hai người cùng ngắt|Địch nhả sau 0,55 s. A đến sau 0,30 s, B sau 0,42 s. B còn 0,13 s để bắt đầu nếu chưa ra tay.|Nếu A chắc chắn không bị cản thì giữ B. Nếu A có nguy cơ hụt và giá bỏ lỡ cao, cho B hỗ trợ trước hạn. Không chờ thấy A hụt mới bắt đầu.|
|Độc sắp hết vật chủ|Ba nhịp còn lại mỗi nhịp 40. Trước lúc địch rời chỉ kịp một nhịp, rút sớm được 70. Nếu chỉ còn 25 HP thì cả hai cách đều chỉ làm mất 25.|Rút khi 70 hữu ích hơn 40 và chi phí cơ hội dưới 30. Nếu chắc chết trước khi thoát thì đổi mục tiêu, trừ khi cần kích điều kiện chết.|

## Đối chiếu bản sắc

|Cặp dễ lẫn|Giữ nguyên đầu vào và thay một điều kiện|Hai lựa chọn phải tách ra|
|---|---|---|
|Đao / Quyền|Địch sắp mở thủ nhưng rời khỏi tầm gần|Đao đón theo cung. Quyền bỏ xả để tiếp cận hoặc trả nợ.|
|Song Đao / Kiếm Ảnh|Địch quay lưng, chưa niệm|Song Đao khai thác góc. Ảnh giữ ngắt nếu có nguy cơ niệm sau.|
|Thương / Cung|Địch thẳng hàng nhưng sau hàng là hố|Thương không lao tới điểm nguy hiểm. Cung có thể thả tên nếu thông tuyến.|
|Phù / Trận|Địch phá mất một mắt|Trận tính lại miền. Lá độc lập còn hợp lệ vẫn có thể phát.|
|Độc / Chú|Nạn nhân ngừng hành động nhưng vẫn sống|Độc tiếp tục ủ. Chú dựa trên chi tiêu không tự tích.|
|Chưởng / Triệu Hoán|Chủ phải rời vị trí giao tranh|Chưởng mất góc truyền. Hộ pháp đã neo còn hoạt động theo điều kiện duy trì.|

## Godot Web 4.7.2 · kế hoạch đo

- Đo bản Web 1280×720 cùng phiên bản trình duyệt, thiết bị, dữ liệu, seed và tuyến di chuyển. So với nền cùng cảnh. Chạy cả cảnh ít hiệu ứng lẫn cảnh có đủ trình bày khi được phép. Ghi tải khởi tạo tách khỏi phần ổn định, dùng nhiều lượt cùng thời lượng. Không quy con số CPU thành FPS.
- Lần lượt thử 1 đấu 1, đội 6 săn bầy, 6 gặp Boss đổi pha, 12 đồng thời dùng vùng, 30 đệ tử cùng cụm và phân tán với 40 quái. Camera 100/180/240%. Chạy ít nhất một tình huống có cùng mục tiêu, tránh chỉ thử các cặp xếp lưới.
- So p50/p95/p99 thời gian khung hình, thời gian AI và truy vấn không gian, số mục tiêu xét và hợp lệ, sự kiện đến hạn, số thực thể sống, bộ nhớ sau nhiều chu kỳ hủy. Tách dữ liệu theo cảnh và theo hệ thống. Chưa đặt ngưỡng đạt trước khi có số nền.
- VRAM và trình bày chỉ theo dõi, không sửa VFX. Khi đông, đề xuất dùng lại vùng tìm kiếm theo ô, gom lịch theo hạn, theo dõi thay đổi vị trí, tối ưu số lần AI lập lại kế hoạch. Không bỏ tiếp xúc hợp lệ để giữ tốc độ. Kiểm tra cùng seed ở ba mức zoom cho cùng sổ sát thương và phần thưởng.
- So AI đề xuất với dùng chiêu ngay khi hồi và đánh thường trên cùng nhân vật. Ghi thời gian hạ, tỷ lệ sống, số ngắt thành công, hồi thừa, số đòn vung hụt, thời gian chờ vô ích. Từng build cần có ít nhất một tình huống được ưu tiên và một cách đối phó thực tế. Tách kết quả săn thường, Boss và đấu người.
- Với mỗi phái, chạy ca thử riêng ở [hồ sơ](schools.md). Thêm chết cùng thời điểm, mục tiêu tái sinh dùng lại ID, chủ mất kết nối với triệu hoán, hai dấu trùng nguồn và hết hạn đúng khung hình. Không có quyền nhận hai lần cho một cái chết.

**Điểm dừng.** Cần duyệt thẻ từng kỹ năng và tương tác toàn bộ bộ chiêu trước khi xin phạm vi triển khai. Các chỉ số trên là cách đo, chưa có số liệu runtime.

## TSS05

**Kiểm tra thiết kế trên nền [1781b40a](https://github.com/vuanhtuan161094-byte/TongMonBaDao/tree/1781b40a100e3eab2730a515bdf541c8021f51e9/docs/design/skill_studio/research/tss).** Chỉ dùng tài liệu và phép tính độc lập. Không có kết quả chạy gameplay mới.

|Kiểm tra|Kết quả và giới hạn|
|---|---|
|Định danh|348 cặp phái và mã riêng, mỗi phái 1 E, 15 F, 13 P. Tên không trùng toàn chuỗi. 204 mã M gắn đúng phái, mỗi mã được viện dẫn một lần trong bảng tra cứu. Không thay cho nhận dạng ID cũ.|
|Tiến triển ngoài Kiếm|319 thẻ, 695 dãy theo bậc. Nội suy tại 100 cấp mỗi dãy cho 69.500 giá trị. X và U không giảm, thời gian hồi đọc theo dãy CD không tăng. Tại 376 lần chuyển, giá trị đầu bậc mới bằng cuối bậc trước. Đây là kiểm tra đại lượng chính, không chứng minh vai trò chiến thuật hay DPS không giảm.|
|Chia thương|Duyệt 2.020 tổ hợp HP người đỡ từ tập 0, 120, 320, 500, 1.000 với HP tối đa 1.000, lực còn lại 0–500 bước 5, quỹ 0/25/100/250. Chuyển min(25% lực, quỹ, max(0, HP−300)). Tổng hai phần bằng đầu vào. Không chuyển thêm khi đã ở dưới ngưỡng.|
|Thu dư|1.206 phép tách dư 0–1.000 bước 5 theo tỷ lệ 50/60/70/75/80/100%. Phần trả và phần bỏ cộng đúng dư ban đầu trong sai số dưới 0,0000001. Không chứng minh thứ tự xử lý đồng thời trong game.|
|Kiếm F11|R11–20 cho trần từng bước 10–100, sớm nhất đạt F05 Tiên 75 tại R18. R21–30 cần học F05 Thần từ R25. Chưa đủ để kết luận đã học được, còn điều kiện trận, nguồn và bậc trước.|

### Điểm cần kiểm tra khi nối game

Đọc mã tại cùng nền trong [thư mục chiến đấu](../../../../../godot/src/simulation/combat/). V63FeatureGates đặt mặc định tắt các cờ liên quan, có cơ chế cho phép xem thử. V63ContentRegistry.validate_catalogue kiểm sáu tên phái trong SCHOOL_IDS. Không lấy số sáu này làm tổng số phái toàn game. V63HumanSkillCombatSystem có tra cứu định nghĩa, đặt dấu và xử lý độc riêng. CombatSkillSystem.can_learn_skill và DiscipleCombatLoadoutV2.build là các điểm cần đối chiếu khi nối nguồn đã học vào bộ đang dùng. sword_v4_g1_progression.gd chỉ khai báo mốc tham khảo cho F01, F08, F10, F20. Ví dụ mốc F08 trong đó là 8/15/26 trong khi thẻ R2 ghi 8/18/28. Không dùng dữ liệu tham khảo để thay thẻ đã duyệt.

Giữ nguyên 183 cờ tên Chưởng và 136 dòng Tiên trống cha của Cung, Quyền. Không ánh xạ tự động. Chưa đánh giá chênh lệch công thủ thật giữa 12 phái, tốc độ kiếm XP, hiệu suất duy trì linh thể, thứ tự tranh chấp trong cùng khung hoặc giới hạn Web. Các ví dụ trong từng phái là kết quả mong đợi để thử khi có phạm vi triển khai.
