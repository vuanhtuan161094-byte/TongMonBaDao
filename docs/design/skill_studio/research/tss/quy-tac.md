# Cách đọc thẻ của 11 phái ngoài Kiếm Tu

[Tra 12 kho](README.md) · [Quyết định CF02](../../../TMB_COMBAT_FOUNDATION_DESIGN_CF02.md#12-owner-acceptance--2026-12-12-0957-ict) · [Mẫu kiểm tra](../SWORD_SKILL_REVIEW_STANDARD_FORM.md)

**Đề xuất để thử.** Mỗi dòng trong bảng của phái, quy tắc riêng đầu trang và quy tắc dưới đây hợp thành một thẻ. Ưu tiên nội dung cụ thể của thẻ. Không áp dụng công thức này cho Kiếm Tu. Xem riêng [hồ sơ Kiếm](kiem.md).

## 01 · Vai trò

Mỗi phái có một kho. E là đánh thường, F là chủ động, P tự xét khi đã học. F10, F20, F29 là tuyệt kỹ trong nhóm F. M chỉ nối về ý tưởng trong [thư viện cơ chế](mechanics.csv). Mã E/F/P chỉ có nghĩa trong phái, không phải khóa của game. Số sau chữ là số tra cứu, cột R mới chỉ thời điểm dự kiến. Quy mô bằng Kiếm là giả định biên tập để so sánh, chưa phải giới hạn thiết kế.

## 02 · Điều kiện học

Mỗi R là cảnh giới Tu Vi sớm nhất đề xuất cho bậc tương ứng. R1–10 Nhân, R11–20 Tiên, R21–30 Thần. Không tự mở khi tới R. Cần đúng nguồn học, quyền học và thành thạo 100 ở bậc trước nếu bậc ấy tồn tại. Không tạo bản Nhân cho thẻ lần đầu xuất hiện ở Tiên. Mã bí tịch, nguồn, giá, thời gian học, hiếm và điều kiện liên phái còn chờ đối chiếu. Nội tại đòi sự kiện cụ thể sẽ nằm yên nếu chưa có công cụ tạo sự kiện ấy. Không phát vật phẩm hay trừ tiền theo tài liệu này.

## 03 · Số liệu và hình học

- Mỗi ô tiến triển là R mở dự kiến, rồi L1 → L100. X là % công trước phòng thủ cho đòn chính, hoặc dung lượng, lượng hồi hay tổng độc nếu hàng ghi rõ. Ví dụ Đao Tu F01 ở R1 có X từ 138,75 tới 185. L100 chạm ba thân hợp lệ thì mỗi thân chịu 185 trước phòng thủ, chủ chỉ nhận một thế. Khi không ghi riêng, một đòn chạm gây X một lần. Trả theo từng nhát chỉ khi có lịch nhát riêng. Rút dư, chuyển nợ hay cấp khiên không cộng thêm đòn X.
- Hàng CD chỉ cải thiện số giây hồi, không có X. Hàng U không có hồi nội và nhân U vào đúng phần phụ được chỉ ra dưới bảng. Quy tắc chống tính trùng luôn áp dụng đủ. Cột nhịp là chu kỳ gốc I của E, hồi chiêu F hoặc hồi nội P tính bằng giây. Với hàng CD, đọc trực tiếp dãy CD thay cho cột nhịp mốc.
- Chu kỳ E thực bằng max(0,25 giây, I gốc chia cho 1 cộng tỷ lệ tăng tốc hợp lệ). Nhả tại 40% chu kỳ thực. Cộng thêm thời gian kéo có chủ ý nếu chọn. Niệm và hồi thân ghi bằng giây, khoảng giữa gồm thời gian giữ, đi hoặc đánh nhiều nhát. Phi đạn, điểm đặt, bảo hộ và linh thể có lịch riêng, không giữ thân sau nhả trừ chiêu ghi duy trì. Khoảng cách bằng ô, chiều rộng là toàn phần, đo tới biên thân. Vùng đặt cố định theo điểm lúc nhả, quạt và dải lấy gốc tại người dùng nếu không nói khác. Bước không ghi tốc đi ở 10 ô/s. Đánh đơn không ghi thời gian bay xét tại nhả. Với chuỗi không ghi khoảng cách giữa hai nhát, dùng 0,2s. Mỗi thân chỉ được tính một lần trong cùng pha trừ khi thẻ ghi rõ. Điểm dừng phải hợp lệ.
- Không thêm chi phí linh lực chung. Chỉ trừ tài nguyên chiến đấu ghi rõ, không coi đây là duyệt miễn phí. Khi được chọn số điểm chi, giữ đủ cho phản ứng cứu mạng đã dự kiến, tiêu phần nhỏ nhất đủ đạt mục tiêu.

## 04 · Kích hoạt và vòng đời

Chốt hướng tại nhả, bắt đầu hồi và trả giá một lần. Có thể hủy trước nhả khi mục tiêu mất hoặc bị ngắt, không mất giá, mất thời gian đã tụ. Chiêu cho phép cắt động tác chỉ dùng ở cửa sổ ghi riêng và tự trả hồi của nó. Khi được dùng trong lúc niệm hoặc hồi của chiêu khác, lệnh cắt có hiệu lực ngay và thay phần động tác còn lại bằng nhịp riêng. Sau nhả hụt không hoàn, giữ nguyên chi phí. Kiểm lại đường, thân, thế hệ và khả năng bị tác động ở từng nhịp. Hết hạn trước sự kiện mới cùng lúc, nhịp cuối đã ghi rõ đúng hạn vẫn trả trước khi đóng. Ưu tiên nợ đến hạn, sau đó kỹ năng đã nhả theo thời điểm và mã lượt ổn định, rồi hành động mới. Mỗi lần tiêu đóng quyền trước phản ứng tiếp theo.

Hồi nội bắt đầu khi tạo lợi ích thật. Quyền chờ một lần tiêu ở lần đủ điều kiện đầu, hết hạn mất. Cùng chủ, đích và tên không cộng dồn ngoài chỗ có ghi, lấy mức còn lại lớn hơn và hạn dài hơn, không tái dùng phần đã chi. Phản ứng của hai chủ độc lập trừ chia thương. Mất chủ xóa quyền tương lai, vật đã phóng tự hoàn thành theo nguồn cũ. Chết xóa dấu trên nạn nhân sau khi xét quyền chuyển đúng một lần. Hết giao tranh xóa trạng thái tạm, không đặt lại đồng hồ hồi để lách luật.

## 05 · Ngẫu nhiên

Không thêm lượt rút thăm riêng. Điều kiện đúng mới xét hiệu ứng, vẫn xét né, chặn, kháng và miễn tương ứng. Không thưởng hụt trừ sự kiện hụt được nêu. Không đổi miễn khống chế thành sát thương. Boss chỉ bị ngắt hoặc đẩy khi hồ sơ thật cho phép.

## 06 · Thành thạo và tiến hóa

Dùng nội suy tuyến tính giữa hai đầu mỗi bậc. Mốc 1, 25, 50, 75, 100 ứng với phần 0, 24/99, 49/99, 74/99, 1. L1 bậc sau bằng L100 bậc trước về đại lượng chính. Quyền Tiên và Thần trong thẻ áp dụng khi đã học đúng bậc, không tự cấp kỹ năng liên quan. Giữ cách dùng cũ trọn gói, không kích hoạt hai bản đồng thời. Tác dụng mới không được bắt buộc đẩy địch hoặc chia lực khi cách cũ có lợi hơn.

Đề xuất thử quy tắc thành thạo của [Kiếm Tu](../SWORD_LEARNING_MASTERY_SPECIALIZATION_CONTRACT.md) cho các phái này. Trần cấp là 10 lần thứ tự cảnh giới trong bậc, tối đa 100. Ngưỡng XP làm tròn 100000 × ((L−1)/99)^1,65. So ở 30, 45, 60 giờ hoạt động hợp lệ theo bậc. Mỗi lượt gốc tối đa một ghi nhận cho mỗi kỹ năng thực sự có ích. Đánh trúng, chặn thật, đi hữu ích, tạo hoặc tiêu trạng thái hợp lệ mới tính. Chỉ ghi thời gian đủ điều kiện kể từ mốc trước, tối đa 3s cho E, hai lần CD cho F, 30s cho P. Không nhân theo số thân, không tích quá trần hay trả thụ động lúc nghỉ.

## 07 · Chuyên tinh

Chưa thêm chuyên tinh khóa lựa chọn cho 11 phái. Mỗi cách xoay, giữ, dừng, phân bổ là quyết định chiến thuật ở cửa sổ của thẻ, không dùng hai cách tiêu cùng một quyền. Không buộc học theo bộ gợi ý. Kiếm Tu giữ chuyên tinh đã chọn riêng.

## 08 · Thuộc tính và tương tác

Hệ đi với kỹ năng. Với kỹ năng thuần hỗ trợ hệ chỉ là nhãn, không nhân quỹ đỡ, hồi hay chi phí. Dùng mốc k = 2, tương khắc 1,25 và 0,8 cho phần sát thương hợp lệ. Không thêm phản ứng Ngũ Hành toàn cục. Sử dụng chỉ số thực từ Tu Vi, Luyện Thể và trang bị được phép, không sửa đường tăng trưởng hoặc +25. Đòn trực tiếp có thể xét chí mạng và hút máu theo HP thực mất. Phần độc, phản, chuyển, đòn phụ và linh thể không tự thừa kế quyền đó. Xuyên chỉ tham gia bước phòng thủ một lần. Khấu trừ tương khắc, phòng thủ, đỡ, chắn, chia, nợ rồi HP theo điều kiện, sau đó xét phản ứng hợp lệ và sinh tử duy nhất. Không cho đòn phụ sinh lượt gốc, tự kích lại, hoặc gọi dây chuyền vật phẩm, Pháp bảo, Phù và Chân văn chưa có quyền. Không giới hạn ba thân cho vùng.

## 09 · AI và đối sách

Mỗi trang có mục tiêu khi đi một mình, gặp bầy, Boss và đối thủ biết né. Áp dụng [bộ lọc AI](acceptance.md) rồi xét tình huống ghi trên hàng. Tầm đứng dự kiến khác tầm đánh. Không có phương án hợp lệ thì bước về vị trí an toàn hoặc đánh thường, chỉ chờ đến sự kiện thấy trước còn kịp. Đội sáu trừ phần đồng đội đã dự kiến thực hiện khi chọn mục tiêu, không trừ HP trước khi trúng.

## 10 · Hiển thị

Dùng tên và mô tả ở hàng kỹ năng. Hiện số dấu, tuổi còn lại, quỹ còn thật hoặc cạnh còn hiệu lực, báo vùng trước nhả. Chỉ hiện tổn thương và phát âm trúng sau kết toán. Không dựng hình hoặc âm thanh trong đợt này.

## 11 · Phạm vi kiểm tra

[Đối chiếu nguồn và phép thử](acceptance.md#tss05). Cân bằng giữa các phái, học thật, ánh xạ mã, tương tác chỉ số, AI, Save và hiệu năng Web chưa nghiệm thu.

## 12 · Trạng thái

Toàn bộ 319 thẻ ở 11 phái là đề xuất. Chưởng Tu giữ riêng 183 định danh đang cần làm rõ. Không thay kho lịch sử, không bật tính năng hoặc chốt thiết kế.
