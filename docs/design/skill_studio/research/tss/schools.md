# TSS03 · Mười hai trường phái

Các hướng chơi là cách phối hợp, không ép chọn nhánh nhân vật. Mã M dẫn tới [thư viện](mechanics.csv). Mỗi dòng ngoài Kiếm có bốn lựa chọn theo thứ tự mở, chuyển, nội tại, tuyệt kỹ. Dòng chung là đánh thường, di chuyển, phòng vệ, biến đổi. Vị trí trong bảng không cấp ô trang bị. Các nhánh cũ chỉ dùng để tìm ý tưởng. Các kỹ năng cùng tên vẫn là đề xuất mới trừ quyết định Kiếm đã ghi rõ. Mã R tra [nguồn](research.md).

## Kiếm Tu

[Hồ sơ ưu tiên](../sword/README.md) · [Vai trò và tầm đánh](../SWORD_SIX_BUILD_RANGE_AND_ROLE_CONTRACT.md). Giữ E và 11 thẻ đã chọn. P12 mới có hướng, F11 đang mở, 15 thẻ khác thuộc khung tham khảo. Không ghép 35 nhóm cũ vào 28 thẻ theo số thứ tự. Tên trong dự thảo có thể đổi.

E cơ sở Nhân đánh chính tầm 2, Tiên thêm dải Thủy phụ, Thần tầm chính 3 với hình phụ theo thẻ. Chế độ chuyên biệt chỉ hoạt động khi đủ điều kiện. F10 tăng từ 3 lên 6 rồi 12 cụm, chỉ huy một lần. Giữ P07 R2, nghiên cứu R3 không thay thế. P09 R4 thưởng đúng kẻ đánh sau né tại chỗ. F11 còn mở, không dùng trong bộ đã duyệt.

|Hướng|Mã và trạng thái|AI đề xuất và điểm yếu|
|---|---|---|
|Tật|M001 P04 SELECTED · M002 F07 SELECTED · M003 P07 SELECTED|F07 khi còn đủ thời gian bám địch, P04 và P07 chỉ nhận đầu vào hợp lệ. Bị ép rút sẽ mất nhịp.|
|Bá|M004 F01 SELECTED · M005 P02 SELECTED · M006 F20 DRAFT · M007 P30 DRAFT|Theo huyệt P02 trên cùng địch rồi dùng F01 khi chắc chạm. Không tiêu nhịp dài vào mục tiêu sắp chết.|
|Ngự|M008 F08 SELECTED · M009 P12 DIRECTION · M010 P14 DRAFT · M011 F10 SELECTED|F08 đón tuyến về, F10 chờ bầy tụ hoặc Boss hết di chuyển. Đổi hướng đột ngột làm hụt đường về.|
|Ảnh|M012 F03 SELECTED · M013 F06 SELECTED · M014 P09 SELECTED · M015 P16 DRAFT · M016 F27 DRAFT|So thời điểm F06 chạm với lúc địch nhả chiêu, F03 tìm góc nếu đủ thời gian. Muộn thì né thay vì cố ngắt.|
|Hộ|M017 F05 SELECTED · M018 F11 OPEN · M019 F13 DRAFT · M020 P18 DRAFT · M021 P22 DRAFT · M022 P26 DRAFT · M023 P28 DRAFT|F05 tự đỡ khi bị nhắm. Thiếu công cụ cứu viện đã duyệt thì ưu tiên đổi vị trí, không giả định F11 đã có.|
|Vực|M024 F15 DRAFT · M025 F19 DRAFT · M026 F21 DRAFT · M027 P24 DRAFT · M028 F29 DRAFT|Dự thảo giữ hẹp bằng nút và biên, ưu tiên khi địch buộc đi qua. Địch phá nút hoặc rời miền thì dừng đầu tư.|

**AI và Web.** Bầy chọn đường xuyên hoặc vùng, Boss ưu tiên thời điểm chạm và duy trì tiếp xúc, đấu người giữ hồi dấu tránh truy đuổi mù. Giữ sổ gốc riêng cho F08 và F10. Kiểm tra một lượt đi hụt nhưng về trúng, không thêm lần kích P04. Đối chứng R4, R11, R25.

## Đao Tu

Đao thế chỉ đến từ cú chém đã cam kết và thực trúng. Giữ đòn để lấy góc đổi lấy rủi ro bị ngắt.

- **Đánh thường** · Bổ chéo → thu đao nối quét → chọn dừng tại mục tiêu đầu hoặc kết thúc cả cung.
- **Trảm Phách** · Nhân dồn một nhát vào mặt chắn → Tiên giữ lực sang nhát sau khi thật sự phá thủ → Thần chọn bổ hẹp cắt chiêu hoặc quét sau phá thủ.
- **Build lai** · Trấn + Cuồng giữ cửa rồi phản quét, mất đỉnh sát thương phá giáp.
- **Phối đội** · Thương Tu giữ tuyến để Đao không hụt.

|Hướng|Mở|Chuyển|Nội tại|Kết|Quyết định AI|
|---|---|---|---|---|---|
|Nhịp đao|M029 Bổ gọn ghìm bước khi ra đao|M030 Lách ngang giữ hướng mặt|M031 Đỡ bằng sống đao giảm lực trước mặt|M032 Bỏ thế để thoát giai đoạn chuẩn bị trước cam kết|Chọn theo khoảng cách và nguy cơ trước khi ra đòn.|
|Cuồng Đao|M033 Chém trúng mở đà cho lần vung sau|M034 Chém ngược dùng khoảng trống sau lưng|M035 Nội tại giữ đà qua hạ địch nếu đòn kế đến đúng nhịp|M036 Cửu Trùng Cuồng Đao chia lực thành sóng, khóa hướng từ đầu|Chọn quét khi địch tụ, bỏ nối nếu sắp dính đòn nặng|
|Trảm Phách|M037 Gõ khiên mở vết lõm trên đúng mục tiêu|M038 Dồn trọng tâm vào đoạn cuối lưỡi|M039 Nội tại nhận thế khi tự cắt được vận công|M040 Trảm Phách Đoạn Thiên đổi hết thế lấy cú bổ một đường phá thủ|Giữ thế ăn cửa hở, gặp khiên giả thì dùng gõ|
|Trấn Đao|M041 Cắm đao làm mốc chắn phía trước|M042 Chuyển thế thành sức đỡ có hạn|M043 Nội tại ghi áp lực đã chặn theo kẻ đánh|M044 Thiên Sơn Trấn Đao xả áp thành quạt phản kích|Đứng giữa đồng đội và địch, bị đánh từ sau phải xoay lại|

- **Bầy** · Đợi cụm tụ, chém về phía trống cho tuyến sau.
- **Boss** · Giữ đòn phá thế cho lúc Boss báo chiêu, không tích qua miễn nhiễm.
- **Đấu người** · Nhử đao hụt rồi vượt qua sườn, AI bỏ tụ nếu đối phương thoát cung.
- **Web và ca thử** · Ghi một lần tiêu thế theo đòn gốc. Thử chém trúng 8 thân chỉ nhận một lần thế.
- **Tham khảo** · R11, R12, R15.

## Song Đao

Tay thuận tạo cơ hội, tay nghịch đổi phần thưởng. Đếm lượt hành động gốc, loại đòn phụ.

- **Đánh thường** · Chém so le → đổi tay mở chuỗi mới → giữ nhịp qua một lần đổi mục tiêu hợp lệ.
- **Liên Hoàn** · Nhân nối hai tay trên một địch → Tiên đổi sườn ở ranh giới hai đoạn → Thần rẽ nhánh sang thu vết hoặc kết thúc phía sau.
- **Build lai** · Ảnh + Huyết vào sườn rồi rút vết, yếu trước đội hình khép.
- **Phối đội** · Chú Tu giữ nguồn đe dọa khi đổi sườn.

|Hướng|Mở|Chuyển|Nội tại|Kết|Quyết định AI|
|---|---|---|---|---|---|
|Đảo thủ|M045 Tay thuận đánh dấu hướng vừa trúng|M046 Đảo bước đổi sườn mà không gây sát thương|M047 Giao đao chặn cú cận chiến đầu tiên|M048 Tay nghịch xóa dấu của chính mình để thu ngắn hồi tư thế|Chọn theo khoảng cách và nguy cơ trước khi ra đòn.|
|Liên Hoàn|M049 Mở nhịp bằng hai nhát chung một lượt|M050 Đòn ngắt nhịp đổi tốc lấy phá thủ|M051 Nội tại thưởng chuỗi tay xen kẽ thực trúng|M052 Thập Nhị Liên Hoàn Trảm chia chuỗi thành đoạn có thể dừng|Duy trì trên mục tiêu bền, ngừng khi sắp miễn nhiễm|
|Ảnh Nhẫn|M053 Ghim hướng nhìn của con mồi tại lúc thăm dò|M054 Trượt đến sườn còn trống nếu đường hợp lệ|M055 Nội tại thưởng đổi góc giữa hai lượt đánh|M056 Thiên Ảnh Phân Sát cắt qua các sườn đã tiếp cận, không sinh bản sao|Chọn mục tiêu quay lưng, nếu bị áp tường quay về chính diện|
|Huyết Nguyệt|M057 Rạch vết nông khi đánh từ mép bên|M058 Vặn lưỡi đổi vết thương còn lại lấy hồi phục hữu hạn|M059 Nội tại kéo dài vết thương khi đổi tay đúng nhịp|M060 Huyết Nguyệt Táng Thiên thu các vết của mình trong vòng chém|Thu sớm để sống, thu muộn để kết liễu, bị tẩy thì rút|

- **Bầy** · Đổi sang địch gần khi hạ mục tiêu, không lao vào vùng nguy hiểm.
- **Boss** · Áp sát khi Boss vừa hết động tác, cắt chuỗi để rút trước quét.
- **Đấu người** · Đổi hướng làm mất sườn. AI giữ đường về trước khi áp sát.
- **Web và ca thử** · Một chỉ số tay và mốc hết hạn. Thử một chiêu 12 nhát không được thành 12 lượt.
- **Tham khảo** · R0, R2, R12.

## Thương Tu

Tính lợi thế bằng vị trí thân địch trên cán hay mũi thương. Một lần xuyên chỉ thanh toán một vùng mỗi thân.

- **Đánh thường** · Đâm đầu thương → quét cán ở cự ly gần → thu cán đổi đầu đâm khi bị áp sát.
- **Hộ Quân** · Nhân bảo vệ bằng đâm chặn → Tiên quay tuyến một lần sau cứu viện → Thần chọn hai cánh hẹp hoặc một mặt rộng, chia cùng lực chặn.
- **Build lai** · Long + Phá xuyên rồi hồi mã, giảm thời gian bảo hộ.
- **Phối đội** · Phù Tu đặt tuyến đón sau điểm xuyên.

|Hướng|Mở|Chuyển|Nội tại|Kết|Quyết định AI|
|---|---|---|---|---|---|
|Bộ thương|M061 Mũi đâm thưởng ở vành xa|M062 Chống cán lùi khỏi áp sát|M063 Xoay cán gạt đòn bên hông|M064 Rút ngắn tầm đổi lấy tốc độ đổi hướng|Chọn theo khoảng cách và nguy cơ trước khi ra đòn.|
|Phá Trận|M065 Chọn điểm dừng phía sau hàng đầu|M066 Xuyên hàng giữ hướng dù mục tiêu đầu chết|M067 Nội tại thưởng số hàng thực sự xuyên qua|M068 Nhất Thương Phá Vạn Quân để lại tuyến cản bước cắt đội hình|Không lao nếu điểm dừng bị chặn, đổi sang đâm đứng|
|Long Thương|M069 Lượn mũi thương thành cung quanh thân|M070 Hồi mã đâm theo đường vừa rút|M071 Nội tại thưởng đổi từ cán sang mũi trên cùng đối thủ|M072 Cửu Long Liệt Không xoay các đường đâm quanh điểm neo|Giữ khoảng cách, ưu tiên đối thủ đang truy đuổi|
|Hộ Quân|M073 Định tuyến phòng thủ trước đồng minh|M074 Đón kẻ băng qua tuyến bằng đâm chặn|M075 Nội tại nhận quyền xoay tuyến khi cứu viện thành công|M076 Vạn Quân Thương Bích dựng nhiều đoạn đón xung phong|Che người đang niệm, đổi sang kèm nếu địch đánh xa|

- **Bầy** · Tìm đường xuyên nhiều thân mà điểm dừng vẫn an toàn.
- **Boss** · Giữ tầm đầu thương tính trên biên thân lớn, bỏ đẩy khi miễn nhiễm.
- **Đấu người** · Lọt vào sát nách làm giảm lực đâm, AI lùi hoặc xoay cán.
- **Web và ca thử** · Dùng đoạn quét và tập ID đã chạm. Boss nằm cả hai vùng chỉ nhận ưu tiên mũi.
- **Tham khảo** · R3, R11, R25.

## Cung Tu

Chọn đường bắn và thời điểm rời dây. Đánh đổi quãng kéo cung với độ chắc chắn mục tiêu còn ở đường tên.

- **Đánh thường** · Bắn thẳng → giữ dây điều chỉnh cự ly → chọn xuyên tuyến hay ghim mục tiêu đầu.
- **Thiên Vũ** · Nhân một dải rơi cố định → Tiên dịch dải sau theo hướng quan sát → Thần tách hai cánh hoặc hội tụ vào một chỗ còn mục tiêu.
- **Build lai** · Liệp + Linh đánh dấu rồi xuyên góc, mất phủ bầy.
- **Phối đội** · Trận Tu cung cấp đường bắn qua vùng.

|Hướng|Mở|Chuyển|Nội tại|Kết|Quyết định AI|
|---|---|---|---|---|---|
|Khai cung|M077 Bắn nhanh khi chưa kéo đủ dây|M078 Bước chéo ra khỏi góc khuất|M079 Gạt tên cận thân để thoát áp sát|M080 Hạ dây bỏ phát bắn chưa thả để tránh nguy|Chọn theo khoảng cách và nguy cơ trước khi ra đòn.|
|Liệp Ảnh|M081 Chấm dấu lên con mồi lẻ|M082 Bắn đón đầu theo vận tốc quan sát|M083 Nội tại tăng độ ổn định khi không đổi con mồi|M084 Nhất Tiễn Phá Tinh chuyển thời gian ngắm thành tầm xuyên giáp|Chọn địch đơn độc, tránh ngắm lâu khi bị truy|
|Linh Tiễn|M085 Tên thử đường ghi điểm chạm vật cản|M086 Tách nhánh sau khi gặp dấu hợp lệ|M087 Nội tại đổi thuộc tính lần bắn qua vùng đồng minh cho phép|M088 Tam Hành Phá Không xếp ba đường tên có thứ tự giao nhau|Chọn tuyến có đồng minh hỗ trợ, thiếu vùng thì bắn thẳng|
|Thiên Vũ|M089 Ghim điểm rơi trên hướng di chuyển của bầy|M090 Rải tên quạt ngang lối thoát|M091 Nội tại thu hẹp vùng loạt sau nếu bầy còn tụ|M092 Thiên Vũ Phúc Thiên đổ mưa theo dải cuốn chiếu|Bắn sau khi đồng đội gom quái, bầy tan thì ngừng rải|

- **Bầy** · Ước lượng tuyến địch sắp đi qua trước khi thả loạt.
- **Boss** · Giữ tầm và nhắm thời điểm hết lớp chắn, không đứng tụ trong vùng đỏ.
- **Đấu người** · Đổi hướng sau khi tên rời dây có thể né. AI ưu tiên tên nhanh khi địch cơ động.
- **Web và ca thử** · Tính giao đoạn đường bay với ô có thân. Kiểm tra mục tiêu chết giữa chuyến không tự bẻ tên.
- **Tham khảo** · R0, R3, R4.

## Quyền Tu

Tích kình bằng tiếp xúc gần. Đổi kình giữa phá thế, chịu đòn và hồi sức, mỗi phần chỉ tiêu một lần.

- **Đánh thường** · Đấm ngắn → nối khuỷu khi áp sát → chuyển trọng tâm từ đòn vừa chặn sang cú kế.
- **Kim Cang** · Nhân đưa một phần thành nợ → Tiên tiêu kình để xử lý nợ → Thần chọn giải sớm hoặc giữ dự trữ đỡ đợt tiếp.
- **Build lai** · Bá + Kim đỡ rồi ép phá thế, thiếu hồi chủ động.
- **Phối đội** · Hộ Mệnh Chú chia trước, phần chuyển không được chia lại.

|Hướng|Mở|Chuyển|Nội tại|Kết|Quyết định AI|
|---|---|---|---|---|---|
|Nhập thân|M093 Đấm dò đo khoảng hở|M094 Rút ngắn khoảng cách đến mép thân|M095 Khép khuỷu nhận đòn vào thế thủ|M096 Xả kình xuống chân để kháng dịch chuyển có hạn|Chọn theo khoảng cách và nguy cơ trước khi ra đòn.|
|Bá Quyền|M097 Quyền thấp ép kẻ đang thủ|M098 Thốn kình dồn lực ở sát thân|M099 Nội tại thưởng chạm đúng cuối động tác đối thủ|M100 Sơn Hà Chấn Thiên truyền chấn động từ địch đầu xuống đất|Ưu tiên phá thủ, đứng hụt tầm thì giữ kình|
|Kim Cang|M101 Dẫn một phần đòn nhận thành nợ trả dần|M102 Vận khí dùng kình xóa phần nợ chưa trả|M103 Nội tại tách phần đỡ thật khỏi sát thương nợ|M104 Bất Động Kim Chung cố thủ, chuyển phần vừa chặn thành khiên ngắn|Rời thủ khi địch đổi mục tiêu, còn nợ thì ưu tiên xử lý|
|Huyết Quyền|M105 Đổi phần máu an toàn thành kình tức thời|M106 Quyền hồi huyết theo tổn thương thực lên địch|M107 Nội tại ghi máu tự trả riêng khỏi đòn bị đánh|M108 Huyết Hải Quyền Vực cho phép thu hồi dần phần đã trả qua tiếp xúc|Bỏ trả máu nếu còn nợ hoặc sắp bị dồn, dùng quyền thường|

- **Bầy** · Bám một địch tuyến đầu, giữ đường rút.
- **Boss** · Đỡ đòn nhỏ để dành phá thế, né đòn không thể đỡ.
- **Đấu người** · Thả diều làm mất kình, AI chỉ đuổi trong tầm có thể trở về.
- **Web và ca thử** · Một sổ kình và nợ thương. Thử cùng lúc xả kình và nhận sát thương chí tử, không hồi sau chết.
- **Tham khảo** · R10, R13, R15.

## Chưởng Tu

**HOLD_ALIAS cho toàn bộ 183 ID. Chỉ nghiên cứu ý tưởng độc lập.**

Hướng truyền lực và khoảng trống sau địch quyết định phát kình. Mọi ý tưởng độc lập với ID đang tranh chấp.

- **Đánh thường** · Đẩy trước mặt → chưởng lan từ điểm chạm → chọn hóa giải hoặc truyền lực xuyên hàng.
- **Liệt Dương** · Nhân đánh bật ở điểm chạm → Tiên truyền qua một thân mở quạt → Thần đảo chiều xả nhiệt khi hàng địch bị chia.
- **Build lai** · Hàn + Phong ghìm rồi gom, giảm áp lực đốt đơn.
- **Phối đội** · Độc Tu cần gom, tránh đẩy ra ngoài vùng.

|Hướng|Mở|Chuyển|Nội tại|Kết|Quyết định AI|
|---|---|---|---|---|---|
|Dẫn khí|M109 Áp chưởng ghi pháp tuyến va chạm|M110 Trượt dọc hướng lực để thoát|M111 Nhu chưởng giảm xung từ trước|M112 Đổi hướng xả trước lúc rời tay|Chọn theo khoảng cách và nguy cơ trước khi ra đòn.|
|Hồi Phong|M113 Hút nhẹ về tâm trống hợp lệ|M114 Xoáy lệch luồng đạn có thể đổi hướng|M115 Nội tại tích phong khi địch tự vượt vành|M116 Thái Thanh Hồi Thiên Chưởng đảo chiều cuốn thành đẩy|Gom cho đồng đội, chỉ đẩy khi tuyến sau bị đe dọa|
|Hàn Ngọc|M117 Lưu hàn khí tại nơi chạm|M118 Dựng mép băng làm chậm khi đi qua|M119 Nội tại thưởng lần đầu đổi hướng trên băng|M120 Cửu Hàn Phong Nguyệt co vành lạnh về tâm đã đánh dấu|Chặn lối thoát, tránh lãng phí lên miễn khống chế|
|Liệt Dương|M121 Gửi dương kình vào thân trước|M122 Chưởng sau xuyên qua vật dẫn mở quạt phía sau|M123 Nội tại thu nhiệt khi nhiều thân thẳng hàng|M124 Thái Dương Phần Thiên kích nội nhiệt theo thứ tự gần xa|Tìm hàng dọc, đơn mục tiêu dùng chưởng áp sát|

- **Bầy** · Đẩy vào cụm, tránh phá vùng sát thương đồng minh.
- **Boss** · Dùng nội kình tại chỗ nếu không thể dịch mục tiêu, không quy đổi miễn nhiễm thành sát thương.
- **Đấu người** · Tách hàng chặn truyền kình, AI đổi hướng chưởng ra khỏi tuyến đồng đội.
- **Web và ca thử** · Dùng một truy vấn theo trục mỗi lần phát. Thử thân đứng sát tường không giả lập quãng đẩy.
- **Tham khảo** · R6, R7, R25.

## Độc Tu

Quản tuổi độc theo cặp người gieo và nạn nhân. Phần đã rút sớm không được nổ lần nữa.

- **Đánh thường** · Châm gieo độc → châm nuôi đúng chủng → chọn rút phần còn lại hay để ủ.
- **Cổ Độc** · Nhân gieo và ủ trên một vật chủ → Tiên chọn chuyển một mầm khi chết → Thần thu sớm các mầm đang có hoặc giữ để ép tẩy.
- **Build lai** · Châm + Dược đổi thời gian ủ lấy cứu viện, yếu khi cần bùng nổ.
- **Phối đội** · Cung Tu dứt điểm đúng vật chủ giữa bầy.

|Hướng|Mở|Chuyển|Nội tại|Kết|Quyết định AI|
|---|---|---|---|---|---|
|Dẫn độc|M125 Kim thử gieo mẫu có tuổi|M126 Lùi chéo giữ khoảng cách ủ|M127 Giải một lớp độc có thể tẩy trên mình|M128 Chọn rút mẫu để thu hồi phần chưa phát tác|Chọn theo khoảng cách và nguy cơ trước khi ra đòn.|
|Cổ Độc|M129 Cấy ấu cổ vào mục tiêu bền|M130 Nuôi cổ bằng thời gian tồn tại thật|M131 Nội tại chuyển một mầm chưa trưởng thành khi vật chủ chết|M132 Vạn Cổ Phệ Giới thu mạng vật chủ, mầm con không tự lây|Ưu tiên mục tiêu sống lâu, bỏ nuôi nếu sắp chuyển pha|
|Độc Châm|M133 Châm xuyên gây vết dẫn thuốc|M134 Phủ thuốc vào vết của chính mình|M135 Nội tại giữ liều khi châm hụt chưa phóng|M136 Vạn Độc Xuyên Tâm tiêu phần độc còn lại trên một con mồi|Dồn vào địch ưu tiên, không rút liều nếu địch đã chắc chết|
|Dược Độc|M137 Đánh dấu một đồng đội cần giải|M138 Chiết độc đã tẩy thành một liều dược|M139 Nội tại thưởng giải đúng trước đợt độc tiếp theo|M140 Vạn Linh Giải Ách phân liều theo tổn thương còn ngăn được|Ưu tiên cứu người, không có độc thì dùng châm hỗ trợ|

- **Bầy** · Ước lượng lúc chết để gieo nguồn lây ở giữa bầy.
- **Boss** · Chọn chu kỳ dài nếu còn thời gian trước đổi pha, rút trước thanh tẩy quan sát được.
- **Đấu người** · Tẩy sớm cắt chu kỳ, AI giữ liều khác thay vì ném chồng.
- **Web và ca thử** · Lịch đến hạn theo cặp, không một thực thể mỗi tầng. Thử hai người gieo và cùng lúc tẩy, chết, nổ.
- **Tham khảo** · R2, R23, R27.

## Phù Tu

Thứ tự hai dấu trên giấy quyết định cách phát và tải hiệu ứng. Một lá dùng một lần.

- **Đánh thường** · Phóng phù đơn → lưu dấu đầu → đảo thứ tự hai dấu trước khi phóng.
- **Lôi Phù** · Nhân một dấu phát lôi → Tiên hai cực nối thành đường → Thần cho chọn hướng duyệt các cực, dừng khi đứt tuyến.
- **Build lai** · Hỏa + Phong Ấn giữ vùng rồi đốt, chậm hơn lôi đơn.
- **Phối đội** · Thương Tu đón mục tiêu qua đường dẫn.

|Hướng|Mở|Chuyển|Nội tại|Kết|Quyết định AI|
|---|---|---|---|---|---|
|Bút pháp|M141 Nét đầu chọn vật mang|M142 Bộ phù đổi chỗ về mốc còn hiệu lực|M143 Nét phòng hộ tiêu lá trống chặn dị trạng|M144 Đảo nét đổi ưu tiên phát tán sang tập trung|Chọn theo khoảng cách và nguy cơ trước khi ra đòn.|
|Hỏa Phù|M145 Dán hỏa ấn lên mặt đất|M146 Châm lửa từ vị trí ấn đã đặt|M147 Nội tại thu tàn tro khi ấn cháy hết tự nhiên|M148 Vạn Phù Phần Thiên đốt tuần tự theo thứ tự viết|Phủ đường tiến, nếu địch sắp ra thì nổ ngay|
|Lôi Phù|M149 Viết cực dẫn trên thân địch|M150 Phóng giữa hai cực còn hợp lệ|M151 Nội tại tích điện khi đường dẫn bị cắt trước phóng|M152 Cửu Thiên Vạn Lôi Phù nối tuyến dẫn không quay lại nút đã thăm|Chọn cặp có đường xuyên tốt, thiếu cặp dùng lôi đơn|
|Phong Ấn|M153 Gắn điều kiện vào lần vận công kế|M154 Kích nét khóa đúng cửa sổ có thể ngắt|M155 Nội tại thu lại giấy trắng khi ấn hết hạn không kích|M156 Thái Huyền Phong Giới Phù trải tuyến cấm thi triển hữu hạn|Giữ cho pháp sư nguy hiểm, không khóa chồng lúc miễn|

- **Bầy** · Đặt dấu phát tán trước tải sát thương nếu bầy đang vào vùng.
- **Boss** · Chuẩn bị phù trì hoãn lúc Boss vận sức, giữ phù đơn nếu sắp đổi pha.
- **Đấu người** · Ép đối thủ dùng phù sớm, AI hủy chờ khi sắp mất mục tiêu.
- **Web và ca thử** · Chỉ tra cặp có công thức. Thử hai lệnh kích hoạt cùng lá, chỉ tiêu một lần.
- **Tham khảo** · R1, R21, R28.

## Chú Tu

Lời chú là giao ước có hướng giữa hai bên, có điều kiện chấm dứt. Chỉ chuyển phần hợp lệ của một sự kiện gốc.

- **Đánh thường** · Gắn ấn → chọn đầu nhận → đổi đầu nhận cho sự kiện kế khi liên kết cũ đã đóng.
- **Hộ Mệnh** · Nhân chia một phần cho người đỡ → Tiên đóng sớm khi người đỡ gặp nguy → Thần đổi phần dự trữ thành che chắn lúc đứt khế hợp lệ.
- **Build lai** · Phệ Linh + Trấn Hồn khắc chế pháp sư, hụt giá trị trước đánh thường.
- **Phối đội** · Quyền Tu tiếp nhận phần đủ điều kiện trong giới hạn.

|Hướng|Mở|Chuyển|Nội tại|Kết|Quyết định AI|
|---|---|---|---|---|---|
|Lập khế|M157 Ấn thăm dò ghi nguồn đòn trực tiếp|M158 Lùi về gần đầu nhận để giữ liên kết|M159 Đơn phương giải khế trước khi bị kéo vào hiểm|M160 Đổi người chịu phần kế sau khi đóng sổ cũ|Chọn theo khoảng cách và nguy cơ trước khi ra đòn.|
|Phệ Linh|M161 Ghi lần tiêu tài nguyên thực của địch|M162 Rút phần đã ghi để suy yếu vận công kế|M163 Nội tại giới hạn thu một lần trên mỗi lần chi|M164 Vạn Hồn Phệ Linh phân khoản đã thu cho liên kết thiếu hụt|Ưu tiên kẻ tiêu nhiều, không có khoản chi thì chuyển hỗ trợ|
|Trấn Hồn|M165 Chú báo trước khi mục tiêu bắt đầu niệm|M166 Nén lời chú khi bản thân duy trì không bị ngắt|M167 Nội tại phản một dị trạng hợp lệ về đúng nguồn|M168 Cửu U Trấn Hồn Đại Chú đóng các khế đủ thời gian thành suy yếu|Giữ khoảng cách, ngắt duy trì để tránh đòn chí tử|
|Hộ Mệnh|M169 Ghép người bảo hộ với đồng đội nguy cấp|M170 Chia một phần tổn thương gốc trong ngân sách an toàn|M171 Nội tại đóng khế trước khi người đỡ rơi xuống ngưỡng nguy hiểm|M172 Thái Thượng Hộ Mệnh Chú đổi phần dự trữ chưa chi thành bảo hộ|Chỉ nối khi người đỡ còn dư sức, cắt khi sắp nhận đòn diện rộng|

- **Bầy** · Yểm địch có thời gian sống đủ dài, liên kết người dễ bị tập kích.
- **Boss** · Giữ chú suy yếu cho nhịp sát thương lớn, không rút tài nguyên Boss không sở hữu.
- **Đấu người** · Ra khỏi tầm hoặc tẩy ấn để cắt, AI không cố nối mục tiêu mất dấu.
- **Web và ca thử** · Bản ghi nguồn, đích, hạn, phần còn lại. Thử hai liên kết ngược chiều không chuyển vòng.
- **Tham khảo** · R5, R18, R19.

## Trận Tu

Hiệu lực phụ thuộc hình học giữa các mắt còn sống. Mất mắt thu hẹp chức năng theo cấu trúc còn lại.

- **Đánh thường** · Đặt điểm → nối thành đoạn → khép thành miền nếu ba điểm không thẳng hàng.
- **Phong Tỏa** · Nhân đặt một mắt làm chậm → Tiên nối đoạn kiểm tra vượt tuyến → Thần khép miền, chọn một cạnh ưu tiên đón.
- **Build lai** · Tụ + Sát nuôi tuyến giữa rồi ép góc, dễ bị đánh thẳng vào mắt.
- **Phối đội** · Chưởng Tu dẫn địch qua biên, không tính rung.

|Hướng|Mở|Chuyển|Nội tại|Kết|Quyết định AI|
|---|---|---|---|---|---|
|Định vị|M173 Đánh thường xác định điểm dự kiến đặt mắt|M174 Dời một mắt chưa khóa sang ô trống|M175 Thu hồi mắt nguy cấp đổi lấy che chắn tại chỗ|M176 Nối lại cặp mắt còn sống sau mất đỉnh|Chọn theo khoảng cách và nguy cơ trước khi ra đòn.|
|Sát Phạt|M177 Đặt mắt sát ở giao tuyến|M178 Phóng lực dọc cạnh đang có địch|M179 Nội tại ghi thời gian chiếm vùng liên tục|M180 Vạn Tượng Tru Tiên Trận thu cạnh vào tâm theo thứ tự|Khép sớm khi bầy đổi hướng, không tiêu khi miền rỗng|
|Phong Tỏa|M181 Đánh dấu biên giới một chiều|M182 Trói tại lần vượt biên hợp lệ|M183 Nội tại khóa lặp do dao động sát mép|M184 Cửu Cung Phong Tuyệt Trận đổi cạnh chặn theo hướng xung kích|Ưu tiên đường vào hậu tuyến, cho phép đường rút của đồng minh|
|Tụ Linh|M185 Đặt mắt thu tại vùng có đồng đội|M186 Chuyển dự trữ giữa hai mắt|M187 Nội tại ghi hỗ trợ có ích thay cho thời gian đứng đầy máu|M188 Thái Sơ Vạn Linh Trận xả dự trữ theo thiếu hụt thực trong miền|Dời tâm theo tuyến đồng đội, không tiêu vào hồi thừa|

- **Bầy** · Bố trí quanh đường giao nhau, tránh đặt nơi quái đã rời.
- **Boss** · Dùng đường biên kèm tuyến sau khi Boss di chuyển, chờ đứng ổn mới khép.
- **Đấu người** · Phá mắt hoặc rời vùng. AI sửa đúng mắt tạo diện tích hữu dụng nhất.
- **Web và ca thử** · Cập nhật đa giác khi thay mắt, kiểm tra cắt cạnh theo đường đi. Thử ba điểm thẳng hàng và phá mắt cùng lúc.
- **Tham khảo** · R1, R3, R17.

## Triệu Hoán

Tách quyền hành động của chủ và linh thể. Mệnh lệnh thay đổi nhiệm vụ, không cấp lượt đánh miễn phí.

- **Đánh thường** · Chỉ định địch → đổi nhiệm vụ hộ vệ → phân vai theo linh thể còn sống.
- **Khôi Lỗi** · Nhân giữ một hướng cố định → Tiên đổi mặt theo báo động → Thần chọn thu neo bảo vệ chủ hoặc mở rộng chắn và hao bền nhanh.
- **Build lai** · Thú + Kiếm chuyển giữa săn và hộ, không cộng lượt khi đổi.
- **Phối đội** · Đao Tu dùng khoảng chắn để tích lực.

|Hướng|Mở|Chuyển|Nội tại|Kết|Quyết định AI|
|---|---|---|---|---|---|
|Ngự lệnh|M189 Đánh thường đánh dấu ưu tiên cho lượt kế|M190 Gọi về điểm tập kết có đường đi|M191 Lệnh ngừng truy kích để bảo toàn linh thể|M192 Đổi vai tác chiến khi linh thể cùng nhóm mất|Chọn theo khoảng cách và nguy cơ trước khi ra đòn.|
|Linh Thú|M193 Thả thú bám dấu con mồi|M194 Kẹp sườn theo vị trí thực của chủ|M195 Nội tại thưởng khi chủ và thú đánh từ hai phía|M196 Vạn Thú Linh Khế chia con mồi theo lượng sát thương đã đặt trước|Nếu thú mắc đường thì đổi sang hộ vệ gần|
|Kiếm Linh|M197 Triệu kiếm linh có tầm hoạt động quanh chủ|M198 Giao quyền chặn một luồng đạn thay lượt đánh|M199 Nội tại ghi cộng hưởng khi chủ đánh sau linh thể|M200 Thần Kiếm Linh Hợp Nhất thu thực thể đổi tư thế, ngừng lượt độc lập|Hợp khi linh thể bị uy hiếp, không thu giữa lệnh chặn đã cam kết|
|Khôi Lỗi|M201 Đặt hộ pháp trấn một điểm|M202 Chuyển mặt chắn về hướng bị tấn công|M203 Nội tại hao độ bền theo phần đã chặn|M204 Đại Thiên Cơ Hộ Pháp neo thân đổi cơ động lấy diện chắn|Bỏ neo nếu đội rời xa, không vừa di chuyển vừa chắn|

- **Bầy** · Tách mục tiêu để tránh dồn thừa, gọi về khi tách đội.
- **Boss** · Kéo vật triệu hồi khỏi vùng nguy hiểm rồi tái nhập theo cửa sổ.
- **Đấu người** · Cắt liên lạc hoặc ép chủ rút. AI ưu tiên cứu chủ hơn đuổi con mồi.
- **Web và ca thử** · Danh sách theo chủ và vòng đời. Thử mất chủ khi đòn đã phóng, loại lệnh mới và không nhân đôi công trạng.
- **Tham khảo** · R8, R17, R19.
