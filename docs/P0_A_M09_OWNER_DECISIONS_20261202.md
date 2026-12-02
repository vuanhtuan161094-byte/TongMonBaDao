# P0-A — M09 owner decisions

Approved 2026-12-02. Design only; no runtime activation or override of M01–M08.

| ID | Decision |
|---|---|
|41B|Toàn bộ thuộc Kho Tông Môn|
|42C|Kết hợp rớt trực tiếp và chế tạo|
|43C|Nguyên liệu chung kết hợp nguyên liệu đặc trưng|
|44B|Nguyên liệu và cơ hội trang bị|
|45C|Có cả vật phẩm riêng và tỷ lệ đồ hiếm cao hơn|
|46C|Kết hợp trang bị, nguyên liệu, bản vẽ và truyền thừa|
|47C|Theo cảnh giới, cấp quái và độ hiếm nguồn rớt|
|48C|Chỉ bảo hiểm vật phẩm thiết yếu cho tiến trình|
|49C|Tàng Kinh Các, truyền thừa, Boss và cơ duyên|
|50C|Chủ yếu luyện đan, nguồn đặc biệt có thể nhận trực tiếp|
|51C|Tự động đề xuất, tông chủ có quyền khóa và phân bổ|
|52C|Bán, phân giải hoặc giữ trong kho|
|53C|Túi chiến lợi phẩm tạm, đầy túi thì trở về|
|54C|Một chiến lợi phẩm chung, EXP theo đóng góp và luật hợp lệ|

Implementation invariants: one authoritative reward receipt per kill; idempotent delivery; temporary loot is not spendable stock; no duplicate reward for multi-team kills. Exact thresholds, contribution eligibility, EXP authority, item IDs and drop rates require reconciliation with canonical design and existing code before implementation. These invariants are engineering proposals, not new owner-approved mechanics. M10–M16 remain open.
