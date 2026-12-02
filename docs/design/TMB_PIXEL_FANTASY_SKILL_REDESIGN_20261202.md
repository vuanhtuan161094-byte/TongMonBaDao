# Pixel Fantasy Xianxia — toàn bộ skill / 02-12-2026
Phạm vi: 12 hệ phái, 36 nhánh, 420 family, 2.196 node. 204 Human cast master, 216 passive/innate chỉ có biểu tượng và event cue đúng receipt. 144 node hiếm là dữ liệu hiện có, không tăng tỷ lệ rơi. 492 source codex declared, 1.704 thiếu source codex ID; không coi source declared là đã có đường kiếm được. 23 quan hệ cha-con thay đổi effect/shape/cap, cần đối soát; mọi fallback còn phải so với Human và receipt thực. Nguồn catalogue tại 55d26540e6d68a4a6332a4c4c95f5f320f82ecec.
## Bản sắc kiếm
- Ngự Kiếm: thanh ngọc, phi kiếm thật (có chuôi khi là vật thể), nhiều quỹ đạo phối hợp, kiếm trận. Thiên Hà Vạn Kiếm / Chu Thiên Kiếm Trận là đề xuất truyền thừa Vạn Kiếm Quy Tông.
- Sát Kiếm: đen đỏ tím, kiếm mang cực mảnh, cự kiếm, phản lực và dư ảnh. Nhất Niệm Tịch Diệt / Thái Hư Đoạn Thiên.
- Hộ Kiếm: kim bạch, kiếm trụ, hộ cương bán trong suốt. Kim Liên Kiếm Giới / Cửu Thiên Hộ Đạo.
Không đổi thuộc tính metal của Kiếm Tu bằng màu mỹ thuật. Tên gốc/ID và mechanic tooltip giữ nguyên; tên đề xuất không tự đổi UI trước khi duyệt. Không suy từ tên "phản" ra cơ chế phản đòn nếu canonical chỉ damage.
## Cảm giác sưu tầm
Tàng Kinh Các phân theo hệ/nhánh/family. Hiển thị đã lĩnh ngộ, chưa tìm thấy, truyền thừa A/B và bí truyền hiếm theo node thật. Human dễ đọc, Tiên nâng motif, Thần có dị tượng riêng, rare có biểu tượng/đỉnh chuyển động riêng; không chỉ scale/tint, không tự tăng sát thương. Đường kiếm được từ bí cảnh, boss, di tích và truyền thừa là đề xuất thiết kế; kiểm learning/loot/catalog source authority trước khi triển khai. Không tạo nguồn rơi hoặc thưởng giả.
## Nguồn học
- Phàm Nhân Tu Tiên: ý tưởng hệ phi kiếm, bản mệnh pháp bảo, kiếm trận; tham khảo https://inkeast.com/novel/rmji/rmji-chapter-788/ ; thiết kế riêng, không sao chép câu chữ hoặc hình ảnh.
- PixelFX: https://github.com/patch-gg/pixelfx (tham khảo pipeline, không nhập asset/code chưa kiểm giấy phép).
- Godot sample: https://github.com/yksalun/spritevfx-godot-samples (tham khảo SpriteFrames / nearest, không nhập sẵn).
## Studio
Dùng `python tools/vfx/studio_v2/pixel_fantasy.py --school sword --out /tmp/pixel-sword` hoặc `--skill <canonical-id>`. Import source RGBA do người vẽ/ImageGen sản xuất qua `--source <png> --grid <cols> <rows>` để xem nguồn pixel ở scale nguyên và xuất frame regions/hash. Không tự chuyển nhân vật/ảnh cũ thành pixel; không tạo hình chính bằng blur/vector. V2/R2 compositor cũ giữ nguyên cho source legacy. Bước kế: master mới Kiếm Tu 3 nhánh, cổng art-first G3, rồi tích hợp nearest riêng VFX, Godot native ×1, owner review.
## Scope
Đây là metadata thiết kế và công cụ production queue, không phải 204 atlas đã vẽ, 2.196 skill đã đổi mechanic hoặc Tàng Kinh Các đã có UI hoàn chỉnh. API presentation bổ sung collection_design, không đổi tên hiển thị hiện có, tooltip hoặc unlock. No rig, no Codex Cloud, no merge. PvE HOLD.
