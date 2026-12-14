# Studio V2 · V01–V18 · bản xét duyệt nội bộ

[Studio](studio.png) · [25 mẫu](sheet.jpg) · [video Web 53 giây](review.mp4) · [ảnh nền sáng 5×](zoom.png) · [số đo](components.json) · [kiểm kê](inventory.csv)

Mở editor.html qua HTTP, chọn Godot Web → Fixture → Components. Xem riêng để thay toàn bộ tổ hợp hiện tại bằng mẫu đã chọn. Dùng + Lớp để thêm, chọn thanh thời gian để sửa, Lưu và Mở cho tài liệu JSON. Giới hạn 24 lớp, 20 sprite mỗi lớp, 2 giây. Mốc parent tính từ lúc lớp cha bắt đầu. Mốc contact lấy lần tiếp xúc đầu của bản ghi KVHP đã qua router. Miss và outside khóa cả nhánh contact. Các vị trí trong tổ hợp dùng tọa độ biên tập cố định. Không phát event combat.

- [Tổ hợp 8 lớp](mix.json) · [khung hình](composite.png). Thử tụ, phóng, tiếp xúc, mặt đất, mảnh và dư âm. Chỉ phần contact bám receipt. Video lần lượt chạy V01–V18, bảy biến thể rồi tổ hợp từ khoảng giây 40.
- [Tổ hợp 7 lớp](ink.json) · [khung hình](ink.png). Pháp trận và giấy phù làm lớp nền cho khói, mực và khúc xạ. Thử riêng với Mở. Tắt lớp đầu còn 5 track, bật lại 7. Miss chỉ còn 3 track độc lập.

## Đánh giá hình ảnh ở 1× của người thực hiện

| Nhóm | Có thể dùng trong Studio | Cần sửa hoặc bổ sung trước duyệt |
|---|---|---|
| V01 Energy | Vệt linh lưu có biên cọ | Còn tĩnh ở giữa vòng đời |
| V02 Charge | Tụ xoáy đọc rõ | Thiếu dòng hút vào tâm |
| V03 Slash | Hai lưỡi tương phản | Cần chuyển động nội tại |
| V04 Trail | Đuôi sáng hẹp | Chưa có dải uốn theo lịch sử vị trí |
| V05 Impact | Đọc rõ tâm nổ, đã làm mềm đáy | Cần cel co tàn riêng |
| V06 Shockwave | Vành mở rộng rõ | Hình đều, cần phá đối xứng |
| V07 Ground | Đã chỉnh tâm vệt nóng và biên | Thiếu vết nứt nguội phân nhánh |
| V08 Debris | Đá bắn và tàn kim có quỹ đạo khác | Lặp hình mảnh |
| V09 Dust & Smoke | Khói độc có lớp đậm nhạt | Tối trên nền đá, thiếu bụi đất trung tính |
| V10 Formation | Trận văn đọc được | Tâm dễ cháy sáng khi cộng lớp |
| V11 Rune | Phù có nét chữ và viền | Cần triện độc lập ở cỡ nhỏ |
| V12 Projectile | Linh kiếm và phi lưu phân biệt được | Đầu linh kiếm còn đơn giản |
| V13 Aura | Kim cang có hình rõ | Chưa thử mức che nhân vật |
| V14 Distortion | Khúc xạ nền bằng screen texture | Cần thử nền nhiều chi tiết trên GPU thật |
| V15 Particle | Hạt tỏa có hướng | Dễ chìm nền sáng |
| V16 Element | Năm hình riêng cho ngũ hành | Mộc và Thổ yếu hơn Hỏa, cần thống nhất nét |
| V17 Aftermath | Cel tan xanh | Thiếu tro tàn dài |
| V18 Ink Wash | Có vùng mực tím động | Biên trên còn gắt, thiếu cọ khô đơn sắc |

Chưa có owner approval cho tổ hợp. Cả hai là thử phối lớp, chưa phải kỹ năng được phê duyệt. VFX và PvE HOLD.

## Nguồn và quyền

[Danh mục](../../components.json) trỏ về ảnh gốc. Khi export, Studio tính SHA-256 từng ảnh trong components.json của bản Web. CSV quét cây Git theo phạm vi trong [audit_components.py](../../audit_components.py), gồm mã, atlas, shader, tài liệu và dữ liệu tham khảo. Đường dẫn có thể khớp nhiều nhóm. 25 mục tuyển chọn được xem trong Web. Các nhãn còn lại là gợi ý theo tên, 1.303 dòng chưa phân loại. Không coi số dòng là số ảnh độc lập hay chứng nhận quyền.

- Factory R2, F10, poison06 và ảnh Lab dùng để thử nội bộ. Chưa xác nhận thương mại từng nguồn. Trận Tu có manifest riêng và gate riêng. Imperial có OBJ, GLSL và nghiên cứu chuyển động, Spirit Pixel có shader và tham khảo. Giữ chúng trong quy trình nghiên cứu và đối chiếu sẵn có, không nhập shader ngoài vào gameplay.
- Maneki và REEBOO dùng MIT theo manifest R1. V15 dùng painterly_spark và kèm LICENSE, THIRD_PARTY. Hai ZIP [Cethiel](https://opengameart.org/content/light-magic-effect) và [Mikodrak](https://lpc.opengameart.org/content/2d-spell-effects) khớp SHA-256, CC0 cho phép thương mại. Có thể khảo sát thêm các chuỗi light, rain và energy ball. Chưa đóng chúng vào Web.
- Flare CC BY-SA 3.0 có nghĩa vụ ghi công và chia sẻ tương tự khi áp dụng. KanaWorks chỉ có chỉ mục và điều khoản riêng. Chưa đưa hai nguồn này vào danh mục tuyển chọn. Bốn video tham khảo trong tab Đối chiếu chỉ dùng nghiên cứu hình ảnh, gồm Marimo, CosmicGalaxyEnt, VinFX và 뚜꾸리. Mã V01–V04 của video độc lập với mã nhóm.
- Export và capture từ commit cục bộ 9c264e61e, chuyển nguyên thay đổi lên 7400c110 sau cập nhật tài liệu PvE đồng thời. Cây tools/vfx/studio_v2 của cả hai cùng Git tree c4f5eb224d81d6f3b36ce43e33a09b9318f03941. Godot 4.7.2 Web 1280×720, Chromium SwiftShader. 120 mẫu, 20,75 FPS, P95 58,8 ms, P99 60,5 ms. Đỉnh 16 draw, 37 sprite, 48 node. Hết 2 giây còn 0 sprite hoạt động. Rời thư viện còn 10 node. Chưa xác minh GPU thật hay bộ nhớ dài hạn.

Tái hiện bằng export_sharp.py --studio, phục vụ thư mục đã xuất qua HTTP rồi chạy verify_web.py URL OUTPUT --mode components. Tạo lại CSV bằng audit_components.py OUTPUT.csv.
