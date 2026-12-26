# Kiếm Tu trong VFX Studio V2

Bản duyệt mỹ thuật offline của PR72. Chủ dự án chưa nghiệm thu. Native, Web và PvE vẫn HOLD. Không phát hành tài nguyên riêng tư. Mở `KiemTu.html` hoặc chọn thẻ **Kiếm Tu** trong VFX Studio V2 và nạp cùng tệp. **Xem ca mẫu** chọn một cảnh Boss ở Thần, thành thạo 100 và nguồn phù hợp. Dùng các điều khiển gốc của TEC01 để đổi cảnh giới, hình thái, nguồn, đội hình và thành thạo. Chọn nguồn **moving** cho P14 cấp 1. Bật lưới, tọa độ, vật cản, đường kiểm tra, đội hình hay tắt chế độ ứng viên sẽ quay về hình mô phỏng để không che bằng chứng cơ chế. Dữ liệu đánh giá mỹ thuật dùng khóa lưu riêng. Xuất ghi chú trước khi rời thẻ trong iframe.

## Nguồn và giới hạn

- [TEC01 QSYNC03 + Q4](../../../../../docs/design/skill_studio/research/Kiem_Tu_Total_Combat_Experience_TEC01.html) có blob Git `f4a37a57a8fa30b35c1b74fdf72c0817ecd27842`. CI51879082503 là bằng chứng lịch sử về mô phỏng. Bản xuất dùng lại các hàm mô phỏng, thẻ, bộ chọn và điều kiện pháp quyết của chính tệp này. Không ghi vào bản gốc. Mọi thuật ngữ “trúng”, “mất quyền”, “né” trong video thuộc ca mô phỏng.
- Địa hình lấy từ `godot/art/pve_direct_map/atlas` gồm R04 và các cây trang trí. Nhân vật, hướng nhìn, vị trí và động tác gốc từ TEC01. Phép chiếu 50×26, mặc định 1,15× khi vào trận. Đây là sân khấu cố định, không phải bản đồ có va chạm. Nhân vật mô phỏng có thể có khoảng hở tay–kiếm. Không xác nhận socket, nhân vật thật hay tích hợp game.
- Hình gốc do `art.js` và `ink.js` dựng từ nét vẽ, đường bao, vật liệu, lớp sắc tố chuyển động và hạt. Không dùng ảnh từ atlas 05, 08, Sharp hoặc E01 Final Art R1 đã bị loại. Không gắn nhãn master cho các mẫu mới. Không phục dựng hay sửa F19, C15 R7.1, FX08 R2, Hàng Long R9.4. Chưa có các gói Drive R103–105 hay các lớp riêng tư đã xác minh trong phiên tạo bản này.
- F19 giữ mô phỏng TEC01. Có thể nạp MP4 khóa riêng tư trong mục F19, đối chiếu SHA-256 trong trình duyệt trước khi xem. Chỉ nhận `0c85d894f8f96caf2f61524ff4407d7a3959d15213857ed68fffe57628163dbb`. Video này không đi kèm. Xem [biên nhận F19](../../../../../.agents/skills/tmb-vfx-art-director/references/VFX_PRODUCTION_HANDBOOK.md#f19-provisional-offline-visual-lock--2026-12-23-ict).
- Nhịp tính của TEC01 là 50 ms. Bộ xuất lấy mẫu chuyển động ánh sáng ở 60 Hz, giữ nguyên mốc mô phỏng và chỉ nhận va chạm từ cue impact. Chỉ thể hiện tích lực khi đã có dấu hiệu từ nguồn. Lượt bay, hồi kiếm, thay đổi vị trí, tiêu kiếm và hết hạn không tự sinh hit. Hình thể hiện ý niệm, không thay cho vùng kiểm tra. Số hình kiếm trình diễn ở mật độ cao có thể khác số quyền thật, đặc biệt khi nhóm trùng vị trí.
- Hình thái hiếm/cực hiếm là ca ép do TEC01 cho phép. Video là trích đoạn, một số nhánh có thể giống nhau tới khi xảy ra điều kiện riêng. Không suy ra đã kích hoạt mọi quyền muộn, mọi liên kết hay mọi mốc thành thạo chỉ từ việc chọn hình thái. Chưa duyệt thẩm mỹ cuối, chưa kiểm chứng FPS gameplay, chưa có atlas đầy đủ từng khung hình cho game.

## Dấu hiệu nhận diện

| Họ | Điểm neo và chuyển động |
|---|---|
| E | Kim chạm trực tiếp, Thủy trượt theo đường phân lưu, có thể hồi theo nguồn |
| F01 | Vết vàng chạy theo các trục đã cắt và giao điểm |
| F03 | Yến tím tách đuôi ở đoạn lướt, đổi hướng theo từng pha |
| F05 | Quạt kiếm sau lưng khi còn lực bảo vệ, kiếm phản hồi đi theo sự kiện thật |
| F06 | Tia lam gãy nhánh trên tuyến Trảm Pháp, nứt cục bộ |
| F07 | Lông phượng đỏ cam chuyển động theo nhịp cánh quanh người |
| F08 | Kiếm có đốc, đôi vây thủy bám thân khi đi và về |
| F10 | Kiếm đoàn ngọc bích hội tụ, nở hoa tại tâm lệnh |
| F11 | Cự kiếm giáng theo trục đứng, quầng bụi tỏa ngang chân kiếm |
| F13 | Hai tầng kiếm chạy ngược chiều theo từng phần tử còn lại |
| F15 | Kiếm mưa xiên, kiếm mộ cắm tại vị trí tồn kho |
| F19 | Provisional LOCK riêng tư, không thay thế |
| F20 | Giao tuyến sáng trắng với mép lửa dựng từ mặt đất |
| F21 | Các nút kiếm tím dựng thẳng, mất nút thì dừng phát từ nút đó |
| F27 | Ba nhịp phân tán và thu về cự kiếm đỏ |
| F29 | Trụ kiếm vàng mang cánh, tắt theo từng quyền đã dùng |
| P02 | Cánh chu sa quanh huyệt trên mục tiêu có dấu |
| P04 | Quạt bạc nở ở người thi triển trước khi kiếm phụ bay |
| P07 | Liên hỏa trên mục tiêu biến đổi theo lượng đốt còn lại |
| P09 | Yến ảnh phân đôi khi né, vệt tan về hai phía |
| P12 | Một phi kiếm có đuôi ngọc tách theo trục thân |
| P14 | Hai bờ hồi âm lông nước bám từng đoạn đường đã ghi |
| P16 | Chùm sáng ngộ đạo và ảnh tuyến khi dùng quyền sau |
| P18 | Kiếm ảnh tím xuất phát từ các vết đã tạo |
| P22 | Kiếm phản phong lôi lướt về nguồn sau né hợp lệ |
| P24 | Linh thể có vây ngọc riêng và các kiếm vệ còn quyền |
| P26 | Ấn hồng gãy vỡ khi phá phong, dấu tiếp theo theo nguồn |
| P28 | Kiếm chúc mũi trên đài sen khi có cứu chí tử |
| P30 | Các kiếm hội tâm xoắn vào một thân kiếm xanh vàng |

## Tái xuất

Chạy từ thư mục này trong checkout PR72 trên Linux. Cần Python 3, Pillow, Playwright, Chromium ở /usr/bin/chromium có WebCodecs H.264 và FFmpeg có libx264 cùng drawtext. NumPy và SciPy dùng khi tổng hợp tiếng gió, lửa, kim loại, va chạm. Đầu ra chỉ phục vụ duyệt riêng.

```sh
out=/workspace/Premium
python -B export.py "$out"
python -B atlas.py "$out"
python -B capture.py "$out"
python -B capture.py "$out" --late
python -B capture.py "$out" --solo
python -B capture.py "$out" --forms
python -B reel.py "$out"
python -B reel.py "$out" --forms
```

Các lệnh ghi đè đầu ra cùng tên. Để cập nhật một họ, dùng ví dụ `python -B capture.py "$out" P24`. Mỗi JSON có mã nguồn mô phỏng, tham số cảnh, khoảng khung [đầu, cuối), các cue phân biệt quan sát được, trạng thái mẫu, số liệu cuối và SHA-256 video. Hai cue cùng dữ liệu có thể gộp trong JSON, hãy lấy số trúng từ TEC01. Tệp riêng từng họ không có tiếng. Hai bản tổng hợp có tiếng và chương. Thư mục late chứa các pha đến muộn, có cắt thời gian chờ.

Atlas có tám cặp PNG 4×7, mỗi ô 320×192 RGBA thẳng, pivot (76,96), mũi (276,96). Khung 0–11 và 12–23 là hai họ nét chuyển động 23 FPS. Các ô 24–27 là kiếm, cánh hoa, lông, yến. Ghép thân theo alpha, phát sáng theo cộng. Mẫu `ink.gdshader` dùng hai sampler trên cùng UV, cel do bên hiển thị cấp, alpha tiền nhân ở đầu ra. Các cặp PNG ngoài atlas chỉ là mẫu tách lớp toàn sân khấu tại một thời điểm. Hậu tố 0/1/2 ứng với Nhân/Tiên/Thần.

Hoàn tác bằng cách bỏ bản xuất riêng và hoàn nguyên commit thêm thư mục này cùng thẻ Kiếm Tu trong workspace.mjs. Không có dữ liệu game hay Save phải chuyển đổi.

## Biên nhận Cloud

- Đã so sánh observe(), synergy() và presentation() sau tối đa 380 bước giữa TEC01 gốc và bản duyệt trên Chromium. 29 ca Thần cấp 100 cùng một ca P14 cấp 1 có mục tiêu di chuyển cho kết quả khớp. P14 cấp 1 với Boss đứng yên và nguồn admitted không có cue P14 trong 19 giây. Ca moving riêng có kích hoạt. Không suy diễn từ một seed sang mọi lần chơi.
- Đã xem chuỗi hình giải mã, giảm cháy sáng ở giao trục, tách dấu P02 khỏi vết chém, tăng độ rõ hai bờ P14, giữ linh thể P24 tới khi hết hạn dù hết kiếm phụ. Ở mật độ lớn các thanh kiếm vẫn có thể chồng lên nhau. Cần chủ dự án xem chuyển động và quyết định mỹ thuật.
- Đã thử mở bản xuất trong Studio V2, đổi P28, F19 và F07. Godot 4.8.stable.official.6b1d9928d GL Compatibility, Mesa llvmpipe trên Xvfb đã dựng riêng cel 24 màu sun. Chưa chạy game bằng shader này. Visual Sync vẫn chặn tích hợp do baseline cũ và chưa có biên nhận nghiệm thu.

## R2 · Kiếm Tu · Bản duyệt riêng

Đợt 1 thay nét E bằng dòng có nhánh và bọt cuốn, F03 bằng yến vỗ cánh và ảnh thân pháp, F07 bằng cánh có khớp và ba lớp lông, F10 bằng nhóm kiếm ngọc bội, F11 bằng kiếm trấn sơn tách cạnh, vân sáng và đá vỡ. Dùng đúng sự kiện phát nhóm và tiếp đất. F11 dùng vị trí địch gần nhất lúc thấy động tác chuẩn bị để minh họa. Điểm rơi thực luôn theo sự kiện. Ở cảnh đổi mục tiêu, hai vị trí có thể lệch nhau. F19 không thay đổi.

Mỗi bản trong solo dùng cảnh Thần, tắt nhân vật và địa hình. Tệp tổng hợp theo đợt dùng tùy chọn `--batch 1`, `--batch 2` hoặc `--batch 3` của reel.py. Tùy chọn `--before` nhận thư mục bản bbca1b250 đã xuất cùng zoom 1,15× ở Thần, cùng tham số và khung mô phỏng. Nửa trái là bản cũ, nửa phải là R2, cắt lề nhưng giữ nguyên tỷ lệ. Camera vẫn cho chọn zoom kiểm tra 1,65×. Trình duyệt cần hỗ trợ H.264 Annex B trong WebCodecs. Trang localhost của bộ xuất được Playwright trả nội dung trực tiếp.

Để quay lại bản duyệt trước, lấy riêng thư mục này từ bbca1b2506f22c9eb955f465425fc647c343b44b trong checkout riêng. Không cần thay đổi workspace.mjs, master hay dữ liệu trò chơi.

### Các tệp R2

- Chọn **Nền duyệt** trong bản HTML để đổi qua địa hình với nhân vật mô phỏng, mực tối hoặc lụa sáng. Hai nền trơn tắt nhân vật, vẫn giữ các hiệu ứng đang tương tác trong cảnh. Bản kỹ thuật TEC01 và F19 không thay đổi.
- Đợt 2 gồm F01, F05, F06, F08, F13, F15, F20, F21, F27, F29. Vệt cắt vàng, kiếm hộ thể, nứt không gian, kiếm hồi nước, quỹ đạo kép và mưa kiếm dùng các đường diễn khác nhau. Ấn F21 và trụ F29 biến mất theo tình trạng của nút. Phần trình diễn F27 theo nhóm thực đã phát.
- Đợt 3 gồm 13 nội tại, từ dấu huyệt P02 đến hợp kiếm P30. Liên kết với nguồn sự kiện, giữ riêng điều kiện phản kích, đốn ngộ và hồi sinh. Các đòn của nguồn vẫn có thể xuất hiện cạnh hiệu ứng bị động. Trong cảnh nhiều hiệu ứng, cánh, ấn và kiếm có thể che một phần người thi triển hoặc mục tiêu.
- Dùng `python -B atlas.py "$out" --motion` để xuất chuyển động mẫu ở Thần cấp 100. Mỗi cặp trong motion có 15 ô, 30 FPS, xếp 3×5 từ trái sang phải, mỗi ô 1280×720, gốc trái trên. Xem first_tick_60 trong JSON để biết thời điểm bắt đầu theo đơn vị 1/60 giây. Tọa độ chân các chủ thể được ghi cho từng ô. Dùng motion_sheet trên shader, cel 0–14. Với một ảnh mẫu cả sân khấu, dùng full_plate. Khi dùng atlas nét vẽ 4×7, tắt cả hai tùy chọn. Godot 4.8 GL Compatibility trên llvmpipe đã hiển thị riêng ô F07 số 5 tại 1280×720. Chuỗi ngắn này dùng để duyệt lớp. Bản hoạt ảnh đầy đủ do art.js và ink.js dựng từ cue.
- Dùng `python -B capture.py "$out" --scenes` rồi `python -B reel.py "$out" --scenes` để xuất TinhHuong.mp4 với các mốc thành thạo 1, 25, 50, 75 và 100. Bao gồm đám đông, mục tiêu di chuyển, phá nút và hợp kiếm. Không suy diễn độ bao phủ mọi nhánh từ những trích đoạn này.
- Để tái tạo thư mục đối chứng, dùng `python -B capture.py "$out" --baseline /workspace/KiemTu/KiemTu.html` rồi `python -B reel.py "$out" --batch 1 --before "$out/before"`. Bộ xuất chỉ đọc đúng SHA-256 của bản cũ, giữ nguyên mỹ thuật, đổi zoom khi vào trận và lấy canvas trực tiếp cho bộ mã hóa.

## F15 R3 · Thiên Hà Kiếm Mộ

Bản thử riêng trong Studio V2. Xem F15 ở Tiên, Thần và Thần hiếm. Tham chiếu chuyển động từ hai video riêng 6252 và 6531 do chủ dự án cung cấp. Không nhập hình hay tiếng từ hai video vào game. SMD01 §17 và TEC01 chi phối 4 đợt với 6, 12 hoặc 18 hình kiếm mỗi đợt và vị trí cắm hợp lệ từ stock.plants. Sương sáng là mỹ thuật, không cấp trạng thái băng. Đường rơi dự báo quanh tâm ban đầu của kho. Trong trường hợp đổi tâm hoặc chuyển hóa P16, điểm rơi minh họa có thể lệch. Vùng sương lấy từ cue thật. Chưa kiểm chứng toàn bộ trường hợp mất quyền, vật cản, P16 và P30. HOLD tích hợp và chờ duyệt mỹ thuật.

Dùng NumPy và SciPy khi xuất HTML. galaxy.py tạo ba lớp nguồn. galaxy.js dựng mưa, kiếm găm, sương và dòng đảo lưu. Chạy trong thư mục này với biến out chỉ tới thư mục riêng.

```sh
mkdir -p "$out"
python -B galaxy.py "$out"
python -B capture.py "$out" --f15
python -B atlas.py "$out" --motion F15
python -B reel.py "$out" --f15
```

Hoàn tác bằng cách hoàn nguyên riêng commit F15 R3. Giữ nguyên master, Save, F19 và các họ khác.

## F15 R4 · thử nghiệm offline trong Studio V2

Dùng lại bốn lệnh xuất của R3. Giữ TEC01 f4a37a57a8fa30b35c1b74fdf72c0817ecd27842 và SMD01 §17. Chỉ đánh giá hình ảnh, P2–P6 của master và native vẫn HOLD. Chờ owner xem.

- river.py gọi trực tiếp bộ dựng mesh của source_art/vfx/sword_postreset_batch10/f10_single_sword_method/bake_mesh.py. Thay hình học bằng lưỡi sống nổi và hộ thủ hai cánh. Atlas 4×2, ô 512×192, mũi tại (486,96). Kế thừa kỹ thuật, không dùng lại mẫu F10 bị loại.
- galaxy.js áp dụng cách lấy lịch sử từ craft/f19/render_f19.cpp cho quỹ đạo riêng F15. UV chạy theo chiều dài cung. Dư âm tối đa 325 ms. Các đợt theo stock.ready + 0/0.55/1.10/1.65 giây. Phản ứng mặt đất theo cue area. Không đổi F19.
- Xem lại 5 mẫu riêng, dùng 6252 và 6531 để đối chiếu độ liên tục của mưa. Không sao chép pixel hoặc âm thanh. Chưa xác minh được gói F10 private. Đối chiếu takes R3 và R4 trùng nhau cho Tiên, Thần, solo, hiếm và pack.
- Giới hạn còn lại của R3 về đổi tâm và P16 vẫn áp dụng. Cue group cung cấp số lượng, thiếu tọa độ từng kiếm đã tiêu nên đảo lưu minh họa phân bố đều. Chưa xác minh P30, mất quyền hay vật cản. Tia ở đợt dày có thể chồng lên tên nhân vật.
- Hoàn tác bằng git revert riêng commit R4. Không đưa binary tham khảo vào repo.

## F15 R5 · nghiên cứu chuyển động và va chạm offline

Giữ nguyên atlas đối chứng R4, SHA256 b96d911132d067de83137e236a2f6fe346189bb1b92bfd74296d1660d84bdad2. Chưa xác định được bản kiếm Blender owner chỉ định. Không chế tác lại kiếm. Đặt `export F15_ROLL_ATLAS=/path/to/steel.png` trước các lệnh R3 để dùng cache, không gọi wings(). Atlas 2048×384, pivot và bố cục như R4. Không dùng file .blend trực tiếp làm atlas.

Mưa đi theo trục cố định 0.88 radian. Phóng đơn đi thẳng đến mục tiêu. Chỉ đảo lưu nhóm giữ chuyển động nâng lên. Vệt khí ngược bám cue blade, mặt áp lực, sương và mảnh văng bám cue area. Đây là lớp hình ảnh thử, chưa phục hồi master riêng C15 hoặc FX08. Giữ giới hạn về P16, P30 và vị trí thu hồi R4. Chờ owner, native HOLD. Revert riêng commit R5 để quay về R4.
