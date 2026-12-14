# Phá Phong · F01 Nhân cấp · Golden Sample

**DESIGN-DRIVEN VFX PREVIEW — NOT LIVE COMBAT IMPLEMENTATION.**

Nguồn và Web kiểm tra tại `7dd11e195c6484cbe3e2ae58a9c396c4e399e755`. OWNER REVIEW. Chưa duyệt mỹ thuật hoặc tích hợp PvE. F01-R8, một lần phát, Kim, Lv100. Mẫu giữ nguyên gameplay và bốn cel AS48 Front. Không có đối tượng nhận đòn, tính va chạm, sát thương hay receipt trong cảnh này.

[Video 1×](pha-phong-1x.mp4) · [0,25×](pha-phong-025x.mp4) · [Bật dần từng lớp](layers.mp4) · [Nền sáng](light.png) · [Nền tối](dark.png) · [Tỷ lệ 1×](native_dark.png) · [Lưới và UV](wire.png) · [Năm mask](textures.png)

## Xem trong Studio V2

Từ thư mục gốc, dùng Godot 4.7.2 và mẫu xuất Web không luồng. Mở `http://127.0.0.1:8941/editor.html`, chọn F01 và mở mẫu. Thư mục tạm chỉ lấy tài nguyên phụ thuộc của cảnh từ dự án hiện hành. Preset phát hành vẫn loại bỏ labs.

```sh
python tools/vfx/studio_v2/sword_production/export_sharp.py tools/vfx/studio_v2/sword_production/web
python -m http.server 8941 --bind 127.0.0.1 --directory tools/vfx/studio_v2
```

Space phát/dừng, R phát lại, 1/2/3 chọn 1×/0,5×/0,25×. B đổi nền, C bật/tắt chạm thử, Z đổi tỷ lệ 1×/5×, G bật lưới. Kéo thanh thời gian, nhấn từng lớp để đối chiếu. Lưới chân minh họa dải 2,6 × 1,0 ô theo phép chiếu (25,13) với hướng chéo theo trục ngang màn hình. 1× dùng chiều cao chuẩn 55/338 của AS48, không mô phỏng zoom động hay mật độ của PvE.

## Nhịp và vật liệu

- 0–0,20 s [tụ lực](charge.png) theo socket AS48, nâng thế ở 0,085 s. Mốc 0,20 s mở [một cung](release.png). Lộ theo lũy thừa 1,56 trong khoảng 142 ms.
- 0,32 s chạm thử tùy chọn. [Trượt](miss.png) không có chớp và mảnh chạm. Kiểm tra vùng sân khấu cho kết quả giống nhau ở 0,313 s và khác cục bộ ở 0,350 s.
- Sau 0,317 s mép bắt đầu [tan từ đuôi](dissolve.png). Cel hồi ở 0,366 s. Mốc 0,50 s kết thúc chiếm dụng theo thiết kế. [Phần sáng còn lại](residue.png) tắt sau thân. Bộ đệm 65 điểm xóa ở 0,71 s. [Kết thúc](end.png) trùng cảnh tắt toàn bộ lớp trong vùng sân khấu. Chu kỳ xem 0,84 s.
- M01 có 1.536 tam giác. Kiểm tra bản CPU của biến dạng shader mỗi 1 ms trong 406 mẫu cho kết quả không lật mặt. M02 nội suy đầu kiếm qua lịch sử 300 Hz rồi bám mép cùng nhát chém. M03 gồm 5 mảnh nhọn, kèm 12 tia dọc cung, 16 tia ở chạm và 8 tia tụ. Vân sáng nằm trong shader.
- [Mã nguồn](https://github.com/vuanhtuan161094-byte/TongMonBaDao/tree/7dd11e195c6484cbe3e2ae58a9c396c4e399e755/godot/labs/combat_lab/sword_batch6_20261124/f01_sharp_energy) và [shader](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/7dd11e195c6484cbe3e2ae58a9c396c4e399e755/godot/labs/combat_lab/sword_batch6_20261124/f01_sharp_energy/energy.gdshaderinc). `body.gdshader` MIX, `core.gdshader` ADD dùng chung `energy.gdshaderinc`. Tham số `silhouette/current/erosion`, `seconds`, `body_opacity=0.94`, `edge_width=0.045`, `flow_speed=1.55`, `filaments/dissolve`, `bronze/amber/gold/ivory/heart`. Năm mask RGBA có nguồn `sharp_masks.py` và SHA-256 trong `masks.json`. Màu RGB trắng, hình nằm trong alpha. Không cắt ảnh tham chiếu.
- Ảnh và video từ WebGL 2.0 thực. Ghi canvas bằng MediaRecorder rồi đổi VP8 sang H.264, giữ nhịp biến thiên. Tốc độ phát trong Studio tách biệt với FPS thu hình. Có cảnh báo ReadPixels trên SwiftShader. Sáu lần phát lại giữ 7 node và lịch sử về 0. Số object tăng từ 1.410 lên 1.419 rồi giữ nguyên trong năm lần sau cùng. [Dữ liệu chuột, phím và phát lại](interactions.json).

## Đo Web

Godot 4.7.2 stable official ed1daf0bf, Compatibility, Chromium 156.0.8078.79, Linux x86_64, Xeon Platinum 8573C, 4 vCPU quota. GPU báo ANGLE (Google, Vulkan 1.3.0 (SwiftShader Device (Subzero) (0x0000C0DE)), SwiftShader driver). 1280×720, camera 1×. Mỗi lượt bỏ qua 1,5 s đầu, đo 180 khoảng thời gian giữa các lần trình duyệt thấy Godot cập nhật, không ghi video khi đo. FPS tính theo trung bình thời gian, phân vị lấy thứ hạng gần trên. Mỗi hàng dùng cùng một diễn viên. Mỗi mẫu JSON lần lượt ghi khoảng thời gian ms, node, object, lượt vẽ, bộ nhớ tĩnh Godot, heap JS theo byte và thời điểm preview theo giây. Các hiệu ứng phát đồng thời, 30 là tải tổng hợp. Pool tăng theo nhu cầu và giữ tối đa 30 bộ cho lượt sau.

| Số hiệu ứng | FPS | P95 ms | P99 ms | Node | Object tối đa | Draw tối đa | JS heap MiB |
|---|---:|---:|---:|---:|---:|---:|---:|
| 0 | 22.78 | 54.1 | 64.3 | 7 | 1418 | 47 | 48.3–51.0 |
| 1 | 20.23 | 74 | 91.5 | 7 | 1418 | 55 | 10.9–52.3 |
| 6 | 19.81 | 65.2 | 71.1 | 22 | 1433 | 95 | 10.1–12.7 |
| 30 | 15.35 | 111.6 | 135.8 | 94 | 1505 | 287 | 10.6–12.9 |
| 1_after_pool | 22.01 | 54.8 | 57.6 | 94 | 1505 | 55 | 11.0–11.8 |

[Khoảng thời gian và bộ đếm gốc](performance.json). Web trả về 0 cho bộ nhớ tĩnh Godot, ghi nhận là thiếu số liệu. Heap JS không đo tổng bộ nhớ WASM hay VRAM. Mốc 60 FPS và hai mục tiêu phân vị chưa đạt trên máy này. Lượt một hiệu ứng đầu có P95 cao hơn nền 19,9 ms và lần đo lại sau tải nặng cao hơn 0,7 ms. Số đo biến thiên, chưa đủ kết luận chi phí ổn định dưới 3 ms. Chênh lệch P95 không tách riêng thời gian GPU.

## Tự đánh giá

Giữ lõi trắng, đường cong lệch, ánh kim và chớp nhỏ tại mũi. So với ảnh Sharp Energy, đuôi ngắn hơn để giữ chân nhân vật rõ, móc đầu cong hơn và vân xoáy mảnh mất chi tiết khi thu về 1×. Quầng sáng trên nền sáng ít tương phản. Bốn cel gốc làm chuyển thế còn gắt, nhất là ở 0,25×. Chưa kiểm chứng trên GPU phần cứng. Hai video YouTube không truy cập trực tiếp được, dùng ảnh chủ dự án và ghi chú chuyển động trong kho. Trang Naver mở được, không nhập tài sản ngoài.

Tự chấm 82/100 gồm hình 13/15, vật liệu 12/15, chuyển động 15/20, nhịp 14/15, chạm 8/10, phân lớp 9/10, bản sắc 7/10, dễ đọc 4/5. Dưới mục tiêu 85. Chờ chủ dự án đánh giá, không mở thêm kỹ năng.
