# TSS12 M1a — Đao Tu: kiểm chứng nối nguồn P14/P04 (fixture, không phải trận)

Source: 83317342f91a1ad1be6610d039e10cb8215b8c46. [Đao E/F](../review/dao.md) · [P14/P04 TSS11](../mastery/dao.md) · [CF02](../../../../TMB_COMBAT_FOUNDATION_DESIGN_CF02.md). TSS11 thay hiệu ứng P14 bỏng trong TSS08/09 bằng xuyên DEF của F11 sau F08; P04 cũ sửa góc khi E hụt được thay bằng crit nhát đầu. Không cộng dồn hai đời thiết kế. Chưa phê duyệt hai P.

## P14 — Toái Giáp → Tận Phong

Thử F08 tầm 2 và F11 cung 45° tầm 4, niệm 0.25/0.25s, chọn điểm ngoài cán ở trường hợp chuẩn; fixture điểm tâm, không phải mô hình collider CF02 hoàn chỉnh. F08 chạm hợp lệ lúc 0.25, F11 chạm sau khoảng dt có chủ đích; đánh dấu theo target+generation, không tạo dấu khi hụt/né. P14 T/S L100 xuyên 25% DEF còn sau shred; chưa học hoặc hết hạn không hưởng. Mỗi packet duy nhất. ATK=100, DEF=180, F11 Tiên L100 X290, K=2; yếu tố trung tính, bỏ qua crit, shield, gear, CC, HP death. Đây là damage trước lớp phòng hộ, không phải DPS/HP thực. L1–100 dùng đường P14 Tiên, Thần giữ 25%. Biên 4s là cửa TSS11; không nâng thành luật chung. Mốc F11 R11, P14 R14 và F08 R17 ở bản Tiên; ca thử giả định đã học hợp lệ (không tự mở từ R). Chưa kiểm shield-only hit hoặc lựa chọn F11 ở AI tự nhiên.

18 ca đã thực thi với assertion. Cùng đích hợp lệ bỏ qua 45 DEF; sau shred40%, riêng P14 bỏ qua 27 DEF. Sai thân, sai generation, hết hạn, không học, hụt/né, ngoài vùng hoặc chết: 0. Dữ liệu: [p14-fixtures.csv](p14-fixtures.csv).

## P04 — Nghe Gió và F10 chín sóng

Một lần xét thêm crit cho nhát đầu gốc đủ điều kiện, không nhân theo chín hình sóng. Thử comparator crit nền 10%, cùng một u cho hai đối chứng; không dùng bốc thứ hai độc lập. Mỗi tuổi 4096 roots, 9 phase/root; chỉ đếm quyền P04, không mô phỏng sát thương tất cả phase, tường, rare dội, vị trí, F10 dừng sáu sóng, target identity, crit resistance hoặc AI. Chuyên tinh L75 đổi nửa phần crit cộng thêm thành crit damage gấp đôi phần bỏ. Cột age0/1/2 = Nhân/Tiên/Thần. [p04-crit.csv](p04-crit.csv) · [p04-specialization.csv](p04-specialization.csv).

## Kiểm tra cấu trúc nguồn

Ở M0 HEAD đã fetch đủ 12 trang review (348 thẻ, 4.176 mục) và 12 trang mastery (156 thẻ, 1.872 mục); mỗi thẻ có đủ 12 tiêu đề. Đó là kiểm tra cấu trúc, không phải duyệt nội dung toàn phái. TSS12 M1a chỉ kiểm hai P thuộc Đao; 154 P còn lại chưa kiểm nguồn phát tích hợp. Không có trận 1v1/6v6/Boss nào được chạy trong pilot này. Không tuning, không gameplay, không Save, không CI, không main.

Tái lập offline: node pilot-dao.mjs; script chỉ dùng số nguồn/tham số fixture nêu trên, không truy cập runtime. 
