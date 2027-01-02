# JX2 R5

Các tệp nguồn đã đối chiếu theo SHA-256 từ gói bàn giao. Ba ảnh PNG giải mã dùng tên băm của TGA gốc. SHA256SUMS ghi mã của chính từng tệp. Không tự kích hoạt các bộ đồ hoặc vũ khí chưa xác minh.

Từ thư mục gốc repo với Godot 4.8 và dự án đã import, chạy kiểm thử riêng bằng lệnh sau.

```sh
(cd source-assets/jx2/r5 && sha256sum -c SHA256SUMS)
TMB_JX2_REALTIME_PALETTE="$PWD/source-assets/jx2/r5/native_palette_candidate.json" godot --path godot --script res://tests/presentation/jx2_realtime_binding_test.gd
```

Khi đóng gói Web riêng, dùng thư mục này làm đầu vào cho tools/game-production/stage_jx2_realtime.py trên bản sao dự án ngoài repo. Giữ nguyên điều kiện nhận dạng và trang bị trong game.
