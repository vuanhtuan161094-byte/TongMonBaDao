# Tông Môn Bá Đạo · 12 kho kỹ năng

**[TSS11 · 156 nội tại theo 12 mục](mastery/README.md)** · [Thử riêng 299 tổ hợp](mastery/lab.md). Giữ thẻ đã chọn. Mô phỏng trận đầy đủ còn mở.

**[TSS10 · Rà lại 348 kỹ năng](rebuild/README.md)** · [Mô phỏng có đối chứng](rebuild/thu.md). Thiết kế chờ duyệt.

**[TSS09 · Rà từng kỹ năng](refine/README.md)** · [Đối kháng, đội và Boss](refine/can-bang.md) · [Sáu nội tại](refine/sau-ca.md). Đủ 348 thẻ, chờ duyệt thiết kế. Cân bằng còn mở.

**[TSS08 · Total Practical Combat](practical/README.md)** · [Kết quả và quyết định từng phái](practical/ket-qua.md) · [6 ngoại lệ](practical/ngoai-le.md) · [Tái lập](practical/tai-lap.md). 86 đề xuất rút gọn, 8.544 trận ngoại tuyến. Chưa duyệt cân bằng.

**[TSS07 · Tự chiến 12 phái](myth/README.md)** · 180 chủ động, 156 nội tại và 12 đòn thường. Né tại chỗ, không ép chạy khỏi vùng. [4.320 trận thử](myth/ket-qua.md) · [Độ phủ](myth/do-phu.csv) · [9 Boss](myth/boss.csv). Mô hình gần đúng, chưa chốt cân bằng hay tích hợp.

## Nền TSS06

**TSS06 · 348 thẻ theo mẫu 12 mục, chờ duyệt** · 12 đánh thường, 180 chủ động và 156 nội tại. Mỗi phái có một kho tự do. Không có nhánh hay biến thể A/B. Lấy 15 chủ động và 13 nội tại của Kiếm Tu làm quy mô thử cho 11 phái còn lại. Chưa quy định số chiêu mang vào trận.

[Bảng tra cứu 348 thẻ](review/348.csv) · [Cách đọc và tiến cấp](review/luat.md) · [Đối kháng 12 phái](review/doikhang.md) · [Ma trận chi tiết](review/cap-dau.csv) · [Tái lập](review/tai-lap.md)

### Bốn thay đổi lớn

- [Ngũ Hành Vô Tận Kiếm Hạp · Kiếm F19](review/kiem.md#f19) rút hệ riêng cho từng thanh và cho mỗi kiếm 50% phóng tiếp. Không đặt trần số kiếm. Phá hạp hoặc rời đường bắn để ngắt.
- [Tứ Trụ Táng Thiên Quan · Trận F20](review/tran.md#f20) dùng bốn trụ thật để khóa một thân trong vùng, mất trụ thì mở quan. Trụ riêng không phá quy tắc ba mắt thường.
- [Kình Thiên Nhất Chỉ · Chưởng F29](review/chuong.md#f29) đánh tâm và vành loại trừ nhau. Xé Trời đổi đại chỉ thẳng xuống thành đường rạch qua đất.
- [Cửu Tiêu Thiên Xa · Triệu Hoán F29](review/trieu-hoan.md#f29) dùng chính hộ pháp làm chiến xa. Lượt về chia lực với lượt đi. Không sao chép linh thể hay quỹ chắn.

Mỗi thẻ có 12 mục. 69 chuyên tinh mới thử đánh đổi trước trận, 47 thẻ có đề xuất biến cố ngẫu nhiên mới. Phần còn lại ưu tiên tương tác xác định, mốc thành thạo hoặc quyền đã chọn. Các con số mới dùng để xét duyệt. Đối kháng mới lấy mẫu kỹ năng đại diện, chưa kiểm chứng toàn bộ 348 cơ chế hoặc Godot.


|Phái · mở đủ 29 thẻ|Điểm khác biệt|Ba tuyệt kỹ trong kho|
|---|---|---|
|[Kiếm Tu](review/kiem.md)|Đổi giữa kiếm cầm tay, phi kiếm, kiếm trận và bảo vệ|Vạn Kiếm Ngự Lệnh · Nhất Kiếm Đoạn Thiên · Vạn Cổ Kiếm Vực|
|[Đao Tu](review/dao.md)|Đổi thế tích được khi chém trúng lấy phá chắn hoặc sức đỡ|Cửu Trùng Cuồng Đao · Trảm Phách Đoạn Thiên · Thiên Sơn Trấn Đao|
|[Song Đao](review/song-dao.md)|Đổi tay, đánh sườn, tự quyết khi nào dừng chuỗi|Thập Nhị Liên Hoàn Trảm · Thiên Ảnh Phân Sát · Huyết Nguyệt Táng Thiên|
|[Thương Tu](review/thuong.md)|Giữ cự ly mũi thương, dùng cán khi bị áp sát|Nhất Thương Phá Vạn Quân · Cửu Long Liệt Không · Vạn Quân Thương Bích|
|[Cung Tu](review/cung.md)|Đổi thời gian kéo lấy góc, tầm hoặc độ xuyên|Nhất Tiễn Phá Tinh · Tam Hành Phá Không · Thiên Vũ Phúc Thiên|
|[Quyền Tu](review/quyen.md)|Chia kình cho đòn ngắn, phòng thủ và xử lý nợ|Sơn Hà Chấn Thiên · Bất Động Kim Chung · Huyết Hải Quyền Vực|
|[Chưởng Tu](review/chuong.md)|Gom và truyền lực theo khoảng trống sau đích|Thái Thanh Hồi Thiên Chưởng · Cửu Hàn Phong Nguyệt · Kình Thiên Nhất Chỉ|
|[Độc Tu](review/doc.md)|Chọn lúc ủ, thu sớm hoặc chuyển độc|Vạn Cổ Phệ Giới · Vạn Độc Xuyên Tâm · Vạn Linh Giải Ách|
|[Phù Tu](review/phu.md)|Quyết định cách phát bằng thứ tự nét và vật mang|Vạn Phù Phần Thiên · Cửu Thiên Vạn Lôi Phù · Thái Huyền Phong Giới Phù|
|[Chú Tu](rebuild/chu.md)|Lời chú giới hạn theo nguồn, đích và thời điểm thực hiện|Vạn Hồn Phệ Linh · Cửu U Trấn Hồn Đại Chú · Thái Thượng Hộ Mệnh Chú|
|[Trận Tu](rebuild/tran.md)|Mắt còn sống quyết định đường biên và miền|Vạn Tượng Tru Tiên Trận · Tứ Trụ Táng Thiên Quan · Thái Sơ Vạn Linh Trận|
|[Triệu Hoán](rebuild/trieu-hoan.md)|Giao nhiệm vụ cho linh thể có lượt đánh riêng|Vạn Thú Linh Khế · Thần Kiếm Linh Hợp Nhất · Cửu Tiêu Thiên Xa|

**Phân biệt trạng thái.** Kiếm Tu có 12 thẻ đã chọn, F11 đang mở, P12 đã chọn hướng và 15 thẻ đề xuất khác. Đọc chênh lệch điều kiện F11 tại [bảng Kiếm](review/kiem.md). Mười một phái còn lại có 319 thẻ đề xuất, gồm 176 ý tưởng đã phát triển thành thẻ và 143 thẻ bổ sung. Không đổi quyết định cũ, nguồn học, gameplay, Save, VFX, CI hay Studio.

Mỗi mã cần đi cùng tên phái. Trang của phái dẫn đến từng thẻ. Các trang gốc TSS05 giữ vai trò đối chiếu lịch sử. [Bảng đầu vào TSS05](cards.csv) và [phép kiểm tra trước đó](acceptance.md#tss05).

## Tài liệu nền và lịch sử

**TSS03 sửa kiến trúc và TSS04 Kiếm Tu · [16 thẻ tiếp theo và F11](sword.md)**

Mỗi phái có đúng một kho. Không chia nhánh và không có biến thể A/B. Mọi thống kê nhánh và A/B bên dưới chỉ mô tả kho lịch sử. Không ánh xạ tự động sang kỹ năng mới. Các nhãn phong cách không giới hạn cách phối hợp.

**TSS01–03 · 18/12/2026 · Bản thiết kế để duyệt trên PR #72.** Không cấp quyền học, không thay thông số, nguồn, Save, combat, VFX hay công cụ Studio. [CF02 §12](../../../TMB_COMBAT_FOUNDATION_DESIGN_CF02.md#12-owner-acceptance--2026-12-12-0957-ict) và [các thẻ Kiếm đã chọn](../sword/README.md) được ưu tiên. Các nhánh, giới hạn và ID trước lần đặt lại quyết định combat ngày 12/12 chỉ dùng đối chiếu.

|Câu hỏi|Nơi tra|
|---|---|
|Mỗi phái chơi thế nào, AI chọn gì khi gặp bầy, Boss và người chơi?|[12 kho và ví dụ phối hợp tự do](review/schools.md)|
|Cơ chế nào có thể mượn nguyên lý, dễ hỏng ở đâu?|[22 game và đối chiếu cơ chế](review/research.md)|
|Cần lọc theo phái, chức năng hoặc mức duyệt?|[204 mục](mechanics.csv) gồm 28 nhóm Kiếm, 160 đề xuất và 16 ý tưởng Chưởng tách khỏi ID|
|Kỹ năng cũ cần xem lại thế nào?|[420 nhóm](families.csv) và [2.196 ID](ids.csv)|
|Điều kiện để chuyển sang thẻ chi tiết?|[AI, tương tác, phép thử và Godot Web](review/acceptance.md)|

## TSS01 · Kết quả kiểm kê

Đọc tại [ef49524f](https://github.com/vuanhtuan161094-byte/TongMonBaDao/tree/ef49524fb0203154a6bf40615deb635985cd5d66/docs/design/skill_studio). Kiểm tra [chỉ mục](../../INDEX.json), [48 phân vùng](../../BRANCHES.jsonl) gồm 36 nhánh và 12 phần chung. Mỗi phái có 3 × 11 + 2 nhóm, 3 × 59 + 6 ID. Tất cả 48 phân vùng cùng ghi nguồn lịch sử d476f4b3. Có 420 Nhân, 816 Tiên và 960 Thần, trong đó 144 bản thay thế cùng bậc Thần. Đã kiểm tra định danh duy nhất, số dòng từng phân vùng, khóa nhóm, cặp dòng thuộc tính và đường dẫn cha được khai báo. Tất cả 1.640 liên kết cha có đích cùng nhóm, gồm 144 trường hợp thay thế. Không tự suy cha cho biến thể trống.

|Phái|Nhóm / ID|Xung đột tên định danh|Trống mã bí tịch|Nhóm trùng bộ chỉ số Nhân|Nhóm đổi cấu trúc so với Nhân|
|---|---:|---:|---:|---:|---:|
|Đao Tu|35 / 183|0|183|18|2|
|Cung Tu|35 / 183|0|19|26|8|
|Chú Tu|35 / 183|0|183|18|0|
|Song Đao|35 / 183|0|183|18|0|
|Quyền Tu|35 / 183|0|19|24|27|
|Trận Tu|35 / 183|0|183|18|0|
|Chưởng Tu|35 / 183|183|183|16|5|
|Độc Tu|35 / 183|0|19|17|17|
|Thương Tu|35 / 183|0|183|20|0|
|Triệu Hoán|35 / 183|0|183|15|0|
|Kiếm Tu|35 / 183|0|183|18|0|
|Phù Tu|35 / 183|0|183|16|7|
|Tổng|420 / 2.196|183|1.704|224|59|

### Ba việc cần xử lý trước khi chuyển dữ liệu

1. **Chưởng Tu** có cờ xung đột ở 177 ID nhánh và 6 ID chung. ID đầy đủ vẫn duy nhất trong bộ dữ liệu. Cần bảng tên cũ, khóa nguồn và nơi sử dụng trước khi quyết định ánh xạ. Không đồng nhất hai kỹ năng chỉ vì chúng cùng tên.
2. **Cung Tu và Quyền Tu** mỗi phái có 68 ID Tiên trống cha. Lọc parent_signature = NO_PARENT. Ví dụ tmb.skill.bow.liep_anh.active_01.immortal.a có mã bí tịch nhưng cha trống. Cần xác định học độc lập hay thiếu liên kết. Trường bí tịch trống trên toàn kho cũng chỉ là tín hiệu kiểm tra, không kết luận thiếu vật phẩm.
3. **Tiến hóa hình thức** cần kiểm tra trước khi tăng hệ số. Trong 864 cặp A/B cùng nhóm, bậc và loại thay thế, 519 cặp bằng nhau trên 12 trường nguồn. Có 234 bộ giá trị Nhân khác nhau, 38 bộ lặp phủ 224 nhóm. Riêng Trọng Nhận, Nợ Đao và Hồi Thế cùng nằm trong một cụm 30 nhóm. Cần thẻ điều kiện kích hoạt, chủ sở hữu, cách tiêu và thời hạn để phân biệt. Không xóa hay nhập nhóm theo số liệu này.

### Phương pháp tra và giới hạn

- [ids.csv](ids.csv) ghi đúng thứ tự nguồn. Đường dẫn là `branches/{shard}.json` tính từ Skill Studio. Dùng row0 đếm từ 0 cho cả rows và source_rows. Cột replaces lấy từ replaces_skill_id, không dùng nhãn rare_divine làm ID. Ô trống trong báo cáo có thể là null hoặc chuỗi rỗng nguồn.
- signature so sánh effect, element, shape, hit_count và target_limit cũ. Có 45/1.640 liên kết thay đổi chữ ký này. Cột changed_vs_human so từng bản với Nhân, kể cả khi trống cha. 59 là số nhóm có ít nhất một khác biệt. Chữ ký không thể hiện sự kiện, sát thương, góc thực hoặc logic AI.
- paired_fields ở dòng B so với A tương ứng theo 12 trường từ effect qua health_cost_ratio của source_fields, giữ khác biệt giữa null và 0. first_family là đại diện cụm bằng nhau, không chỉ định bản ưu tiên. Không suy ra trùng hành vi runtime.
- design_ref chỉ ghi tình trạng đối chiếu lịch sử. Đây không phải bảng di chuyển ID. Chẳng hạn Đao Tu có dữ liệu cũ ghi Phá Vây Khai Sơn là đơn mục tiêu tầm 8. Trước khi thiết kế thành quét cận chiến cần xem lại đơn vị và hình học thật. Không âm thầm thay tầm.

|Hướng xử lý|Nhóm|Câu hỏi khi duyệt thẻ|
|---|---:|---|
|HOLD_ALIAS|35|Xác minh định danh trước khi nối vào nguồn|
|V4_ONLY|35|Dùng hồ sơ Kiếm V4 và quyết định sau reset, bỏ cách suy theo nhánh cũ|
|BASE_REVIEW / MOVE_REVIEW|10 + 10|Đánh thường tạo nhịp gì, di chuyển thoát hay áp sát, có tính đòn không?|
|CORE_REVIEW / SIGNATURE|30 + 30|Bẩm sinh làm thay đổi lựa chọn nào, tuyệt kỹ tiêu tài nguyên nào?|
|TRIGGER|150|Xác định ai kích, đòn con có quyền gì, khi nào hết hạn|
|DIFFERENTIATE|18|Chủ động trùng bộ Nhân, thử tách bằng hình học hoặc thời điểm tiêu|
|TRACE_CHANGE|18|Chủ động khác bộ Nhân và có biến đổi cấu trúc, thử tiến hóa không tụt vai trò|
|REVIEW|84|So hiệu quả hữu dụng trong cùng kịch bản, chưa có căn cứ loại|

Thứ tự phân loại đi từ Chưởng, Kiếm, loại kỹ năng đến độ trùng và thay đổi. Không coi nhóm không đổi chữ ký là đã đạt. Các kiểm tra này bao phủ kho thiết kế cũ, chưa chứng minh 2.196 ID được game nạp.
