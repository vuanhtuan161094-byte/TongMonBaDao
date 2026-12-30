# JX2 — đề xuất ngoại hình mặc định 12 phái

**OWNER REVIEW ONLY / KHÔNG KÍCH HOẠT RUNTIME** · PR72 input `3e89286f709e09d96422183eece8f3e7e8a8990a` · 2026-12-30 ICT.

Chọn 24 bộ native khác nhau từ đúng 58 bộ FOUR_CLIP_MATRIX_PASS. Tất cả HEAD/BODY/LEGS thuộc cùng family và cùng outfit; không chọn 40 parent-follow, 82 HOLD, không dùng donor JX3 hoặc tạo model mới. Phân màu và silhouette dưới đây là quyết định mỹ thuật đề xuất dựa trên ảnh guard có sẵn, không phải bản sắc môn phái nguyên bản JX2. Giữ AS48–71 và gameplay hiện tại.

| Phái | Nam — family / set | Nữ — family / set | Nhận diện | Vũ khí native dự kiến | Gate |
|---|---|---|---|---|---|
| Kiếm Tu | MA_STD / CF02-05 | FM_SEX / R2-SET-FM_SEX-111 | Trắng–đen, áo dài viền kim | Kiếm 01 (WP03 1) | Candidate |
| Đao Tu | MA_STD / CF02-25 | FM_SEX / R2-SET-FM_SEX-100 | Đỏ–cam, dải vải và giáp sắc cạnh | Đao 01 (WP03 3) | Candidate |
| Song Đao | MA_SUP / R2-SET-MA_SUP-083 | FM_EFF / R2-SET-FM_EFF-169 | Giáp chiến, mũ cao, tông đen–kim | Song đao L/R (WP03 7) | Candidate |
| Thương Tu | MA_SUP / R2-SET-MA_SUP-074 | FM_EFF / R2-SET-FM_EFF-161 | Giáp xanh lam–bạc, dáng chiến binh | Thương (WP03 5) | Candidate |
| Cung Tu | MA_SUP / R2-SET-MA_SUP-064 | FM_EFF / R2-SET-FM_EFF-152 | Giáp nhẹ xám–đen, viền cam hoặc bạc | Cung 01 (WP03 6) | Candidate |
| Quyền Tu | MA_STD / CF02-30 | FM_EFF / R2-SET-FM_EFF-163 | Nâu–cam, tay chân thoáng, võ phục | Chưa xác minh | Blocked đầy đủ pháp khí/animation |
| Chưởng Tu | MA_STD / CF02-42 | FM_EFF / R2-SET-FM_EFF-147 | Xanh ngọc–kem, dáng võ phục mềm | Chưa xác minh | Blocked đầy đủ pháp khí/animation |
| Độc Tu | MA_STD / CF02-40 | FM_EFF / R2-SET-FM_EFF-153 | Xanh chàm–đỏ, họ trang phục Ngũ Độc nguồn | Chưa xác minh | Blocked đầy đủ pháp khí/animation |
| Phù Tu | MA_STD / CF02-20 | FM_SEX / R2-SET-FM_SEX-112 | Vàng kim, áo dài | Bút (WP03 12) | Blocked đầy đủ pháp khí/animation |
| Chú Tu | MA_STD / CF02-41 | FM_SEX / R2-SET-FM_SEX-114 | Tím–đen, vạt áo và dáng pháp tu | Chưa xác minh | Blocked đầy đủ pháp khí/animation |
| Trận Tu | MA_STD / CF02-43 | FM_SEX / R2-SET-FM_SEX-118 | Xanh lam–trắng, áo dài và giáp nhẹ | Chưa xác minh | Blocked đầy đủ pháp khí/animation |
| Triệu Hồi | MA_SUP / R2-SET-MA_SUP-057 | FM_EFF / R2-SET-FM_EFF-157 | Đỏ thẫm–tím hồng, vạt áo khác biệt | Chưa xác minh | Blocked đầy đủ pháp khí/animation |

## Hợp đồng animation

CF03 có 4 family × 7 action nguồn (guard/walk/run/attack/cast/hit/death), không chứng minh toàn bộ 24 bộ mặc định tương thích với mọi action. 24 bộ có 96 atlas unarmed đã tồn tại, 1.951 mẫu nguồn; không render thêm. Exact matrix xác nhận cho từng bộ 3 lựa chọn guard/run/attack theo loại vũ khí hoặc tay không, nhưng đây chỉ là khả năng dữ liệu xương, không phải nghiệm thu kỹ năng, grip hay toàn bộ combo. Đao sử dụng họ ANI một tay nguồn; không khẳng định timing Đao Tu. WP03/R84 có bằng chứng tổ hợp thân gốc + kiếm/đao/song đao/thương/cung, không tự động chứng minh bộ đồ đã chọn. Phù Tu có bút WP03 12, thiếu giấy và hành vi; không suy ra bút phù hợp mọi family. Không lấy trảo thay quyền, không lấy côn/trượng thay pháp khí. Các prop thiếu để null.

- **Kiếm Tu:** Kiếm một tay; cast riêng theo kỹ năng; đối chiếu kiếm đã trang bị.
- **Đao Tu:** Nguồn dùng họ ANI một tay; cần xác minh lực chém, grip và timing Đao Tu.
- **Song Đao:** Hai tay, hai socket, không dùng chung attack một kiếm.
- **Thương Tu:** Hai tay, tầm thương, tiếp xúc tay phụ và clearance.
- **Cung Tu:** Cung tay trái; dây, mũi tên và pha kéo/bắn chưa được xác minh trên bộ đồ này.
- **Quyền Tu:** Quyền tay không; chưa xác minh băng tay native; trảo WP03 08 không thay cho quyền.
- **Chưởng Tu:** Chưởng tay không; cần chuyển động lòng bàn tay, hộ uyển native chưa xác minh.
- **Độc Tu:** Nguồn tay không chỉ là ứng viên thân; phi châm/hồ lô và động tác phóng độc chưa xác minh.
- **Phù Tu:** WP03 bút là ứng viên nguồn; giấy phù và cast/đổi tay chưa xác minh; không cấp vật phẩm.
- **Chú Tu:** Chuỗi hạt native chưa xác minh; cần chú ấn/cast đúng động tác.
- **Trận Tu:** La bàn/chỉ trận native chưa xác minh; cần đặt trận và chỉ hướng riêng.
- **Triệu Hồi:** Khế ước/ấn triệu hồi native chưa xác minh; cần summon cast và phối hợp linh thú.

Dùng chung locomotion, sinh hoạt, hit/death chỉ khi đúng family, bộ slot và clip nguồn tương thích; không ép guard thành idle hoặc run thành walk. Mọi phái cần attack/cast riêng theo hành vi và vũ khí. Tu luyện, lao động, chữa thương, nghỉ, hướng canonical và trang bị động vẫn OPEN. Không thêm gameplay requirement; Chưởng/Độc/Chú không bắt buộc vũ khí theo design R8. Prop ngoại hình không phải item grant.

## Owner review

24/24 lựa chọn ngoại hình thân, 12 có ứng viên primary prop WP03 (gồm 2 bút chưa đủ bộ Phù), 10 candidate có họ vũ khí chính trong Practical R84; 14 blocked ở full prop/semantic gate; 0 canonical ready. Không thay tài nguyên hay auto-promote. Xem [crosswalk JSON](TMB_JX2_12_SCHOOL_APPEARANCE_MASTER.json) để biết exact ID HEAD/UPPER/LOWER, nguồn và animation cho từng nhân vật; [receipt](TMB_JX2_12_SCHOOL_APPEARANCE_MASTER_RECEIPT.md) ghi giới hạn.
