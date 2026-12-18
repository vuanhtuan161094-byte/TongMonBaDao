# Tông Môn Bá Đạo · Nền tảng kỹ năng 12 phái

**TSS03 sửa kiến trúc và TSS04 Kiếm Tu · [16 thẻ tiếp theo và F11](sword.md)**

Mỗi phái có đúng một kho. Không chia nhánh và không có biến thể A/B. Mọi thống kê nhánh và A/B bên dưới chỉ mô tả kho lịch sử. Không ánh xạ tự động sang kỹ năng mới. Các nhãn phong cách không giới hạn cách phối hợp.

**TSS01–03 · 18/12/2026 · Bản thiết kế để duyệt trên PR #72.** Không cấp quyền học, không thay thông số, nguồn, Save, combat, VFX hay công cụ Studio. [CF02 §12](../../../TMB_COMBAT_FOUNDATION_DESIGN_CF02.md#12-owner-acceptance--2026-12-12-0957-ict) và [các thẻ Kiếm đã chọn](../sword/README.md) được ưu tiên. Các nhánh, giới hạn và ID trước lần đặt lại quyết định combat ngày 12/12 chỉ dùng đối chiếu.

|Câu hỏi|Nơi tra|
|---|---|
|Mỗi phái chơi thế nào, AI chọn gì khi gặp bầy, Boss và người chơi?|[12 kho và ví dụ phối hợp tự do](schools.md)|
|Cơ chế nào có thể mượn nguyên lý, dễ hỏng ở đâu?|[22 game và đối chiếu cơ chế](research.md)|
|Cần lọc theo phái, chức năng hoặc mức duyệt?|[204 mục](mechanics.csv) gồm 28 nhóm Kiếm, 160 đề xuất và 16 ý tưởng Chưởng tách khỏi ID|
|Kỹ năng cũ cần xem lại thế nào?|[420 nhóm](families.csv) và [2.196 ID](ids.csv)|
|Điều kiện để chuyển sang thẻ chi tiết?|[AI, tương tác, phép thử và Godot Web](acceptance.md)|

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

## Quyết định đề xuất cho vòng tiếp

Giữ đủ sáu hướng Kiếm. Ưu tiên xem thẻ F11 đã mở, sau đó duyệt các đề xuất P12 đến P30. Song song đối chiếu nguồn Chưởng và 136 cha trống trước khi chuyển ID. Với phái mới, thử trước ba cặp dễ lẫn là Đao với Quyền, Trận với Phù, Độc với Chú. Hai hướng chỉ khác hệ số khi chạy cùng tình huống cần thiết kế lại. Chưa có quyết định loại kỹ năng, khóa thiết kế hay cho phép triển khai.
