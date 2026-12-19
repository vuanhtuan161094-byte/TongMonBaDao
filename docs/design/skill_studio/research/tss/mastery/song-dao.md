# Song Đao · 13 nội tại

[Quy tắc chung bắt buộc](README.md) · [Nguồn cơ chế](../../SKILL_KNOWLEDGE_MASTER_INDEX_R19.md) · [Thiết kế trước](../rebuild/song-dao.md)

<a id="p02"></a>

## Hợp Phách · P02

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Song Đao · Nội tại · Đề xuất. K03 · Cadence finisher|
|02 Học|[R2 / R12 / R22](../review/song-dao.md#p02) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Ba lượt luân tay cùng đích thêm 50/65/82,5% công. v = 50 / 65 / 82.5 theo bậc mở.|
|04 Kích hoạt|Thuận → Nghịch → Thuận trong phép thử tối đa 4s từ bước đầu, kể cả biên. x là lượt trúng đúng thân không đứt.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 37.5 • 40.625 • 43.75 • 46.875 • 50 / T 50 • 53.75 • 57.5 • 61.25 • 65 / S 65 • 69.375 • 73.75 • 78.125 • 82.5|
|07 Chuyên tinh|L50 Giữ đếm qua một lần đỡ chủ động trong 1s. L75 Huyết Phách chuyển nửa lực thêm thành hồi theo HP thực đã lấy, tối đa phần bỏ. Khiên chặn hết không hồi.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đổi thân cắt chuỗi, có thể mở bằng tay nghịch.|
|10 Hiển thị|Biểu tượng Hợp Phách theo thuận, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là lượt trúng đúng thân không đứt). Đo <code>v*(x>=3)</code> → N 50.0 · T 65.0 · S 82.5 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p04"></a>

## Chiết Ảnh · P04

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Song Đao · Nội tại · Đề xuất. K101 · Đổi né tránh lấy đỡ một phần hoặc đánh đổi crit|
|02 Học|[R4 / R14 / R24](../review/song-dao.md#p04) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đổi tay trúng tăng né 8/12/16 điểm trong 2s, không cộng tầng. v = 8 / 12 / 16 theo bậc mở.|
|04 Kích hoạt|Đổi tay trúng → Đòn đến trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là lượt được né.|
|05 Ngẫu nhiên|Bốc một lần mỗi cơ hội. u đều trong [0,1), ngưỡng theo công thức §11.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 6 • 6.5 • 7 • 7.5 • 8 / T 8 • 9 • 10 • 11 • 12 / S 12 • 13 • 14 • 15 • 16|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lượt né thêm ở nền 0. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Tái kích chỉ làm mới.|
|10 Hiển thị|Biểu tượng Chiết Ảnh theo đòn đến, hiện lượt né thêm ở nền 0 thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là lượt được né). Đo <code>x*(u&lt;v/100)</code> → N 1.0 (75/1000 lần) · T 1.0 (121/1000 lần) · S 1.0 (158/1000 lần) lượt né thêm ở nền 0. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p07"></a>

## Mài Nhận · P07

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Song Đao · Nội tại · Đề xuất. K14 · Defense-triggered retaliation|
|02 Học|[R7 / R17 / R27](../review/song-dao.md#p07) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đỡ xong tay nghịch kế hút 25% HP mất thật. v = 25 / 25 / 25 theo bậc mở.|
|04 Kích hoạt|Đỡ → Nghịch trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là HP thực lấy, chủ thiếu 120.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 18.75 • 20.3125 • 21.875 • 23.4375 • 25 / T 25 • 25 • 25 • 25 • 25 / S 25 • 25 • 25 • 25 • 25|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là HP hồi. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Nhắm nguồn vừa đỡ.|
|10 Hiển thị|Biểu tượng Mài Nhận theo nghịch, hiện HP hồi thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 600 (x là HP thực lấy, chủ thiếu 120). Đo <code>min(120,v*x/100)</code> → N 120 · T 120 · S 120 HP hồi. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p09"></a>

## Mượn Lực · P09

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Song Đao · Nội tại · Đề xuất. K388 · Hoàn thành hai đoạn công kích định danh trực tiếp kích hoạt quyền hiệu ứng né hoàn hảo|
|02 Học|[R9 / R19 / R29](../review/song-dao.md#p09) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hoàn tất F01 cả hai nhát cho 20 điểm né cú kế trong 2s. v = 20 / 20 / 20 theo bậc mở.|
|04 Kích hoạt|F01 đủ → Đòn đến trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là số nhát F01 trúng.|
|05 Ngẫu nhiên|Bốc một lần mỗi cơ hội. u đều trong [0,1), ngưỡng theo công thức §11.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 15 • 16.25 • 17.5 • 18.75 • 20 / T 20 • 20 • 20 • 20 • 20 / S 20 • 20 • 20 • 20 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lượt né thêm ở nền 0. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không nhận nếu nhát hai bị chặn hoàn toàn.|
|10 Hiển thị|Biểu tượng Mượn Lực theo đòn đến, hiện lượt né thêm ở nền 0 thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số nhát F01 trúng). Đo <code>(x==2)*(u&lt;v/100)</code> → N 1 (205/1000 lần) · T 1 (206/1000 lần) · S 1 (211/1000 lần) lượt né thêm ở nền 0. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p12"></a>

## Săn Đôi · P12

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Song Đao · Nội tại · Đề xuất. K04 · Kill continuation|
|02 Học|[R12 / R22](../review/song-dao.md#p12) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hạ địch bằng tay nghịch cho E kế đánh đôi, nhát phụ 55%. v = 55 / 55 theo bậc mở.|
|04 Kích hoạt|Nghịch hạ → E trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là lực E.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 41.25 • 44.6875 • 48.125 • 51.5625 • 55 / S 55 • 55 • 55 • 55 • 55|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực phụ. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Nếu E hụt không truy kích.|
|10 Hiển thị|Biểu tượng Săn Đôi theo e, hiện lực phụ thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 240 (x là lực E). Đo <code>x*v/100</code> → T 132.0 · S 132.0 lực phụ. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p14"></a>

## Đổi Mạch · P14

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Song Đao · Nội tại · Đề xuất. K157 · Cường độ, thời lượng và lượt dùng là ba kiểu cộng dồn khác|
|02 Học|[R14 / R24](../review/song-dao.md#p14) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Mỗi lần luân tay trúng tăng 4% tốc đánh trong 3s, tối đa 5 tầng. v = 4 / 4 theo bậc mở.|
|04 Kích hoạt|Luân tay. Kiểm tại sự kiện. x là số lần nối trong cửa 3s.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 3 • 3.25 • 3.5 • 3.75 • 4 / S 4 • 4 • 4 • 4 • 4|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % tốc đánh. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Chờ chuỗi rơi khi địch mất tầm.|
|10 Hiển thị|Biểu tượng Đổi Mạch theo luân tay, hiện % tốc đánh thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 7 (x là số lần nối trong cửa 3s). Đo <code>min(5,x)*v</code> → T 20.0 · S 20.0 % tốc đánh. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p16"></a>

## Phúc Thủ · P16

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Song Đao · Nội tại · Đề xuất. K30 · Heal/overheal transformation|
|02 Học|[R16 / R26](../review/song-dao.md#p16) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hồi thừa khi thu tơ đổi khiên tối đa 80% công 2s. v = 80 / 80 theo bậc mở.|
|04 Kích hoạt|Thu tơ. Kiểm tại sự kiện. x là hồi dư theo % công.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 60 • 65 • 70 • 75 • 80 / S 80 • 80 • 80 • 80 • 80|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đầy HP mới đổi phần dư, không phát sự kiện hồi.|
|10 Hiển thị|Biểu tượng Phúc Thủ theo thu tơ, hiện % công chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 120 (x là hồi dư theo % công). Đo <code>min(v,x)</code> → T 80.0 · S 80.0 % công chắn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p18"></a>

## Giao Điểm · P18

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Song Đao · Nội tại · Đề xuất. K27 · Geometry and hit allocation|
|02 Học|[R18 / R28](../review/song-dao.md#p18) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hai tia cùng đích thêm 90% công một lần. v = 90 / 90 theo bậc mở.|
|04 Kích hoạt|Tia một → Tia hai trong phép thử tối đa 0.15s từ bước đầu, kể cả biên. x là số tia trên cùng thân.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 67.5 • 73.125 • 78.75 • 84.375 • 90 / S 90 • 90 • 90 • 90 • 90|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Hai đích tách không cộng.|
|10 Hiển thị|Biểu tượng Giao Điểm theo tia hai, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số tia trên cùng thân). Đo <code>v*(x==2)</code> → T 90.0 · S 90.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p22"></a>

## Lỡ Nhịp · P22

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Song Đao · Nội tại · Đề xuất. K01 · Multi-strike tempo|
|02 Học|[R22](../review/song-dao.md#p22) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Sau sáu đoạn trúng F10, E kế thêm một nhát 75%. v = 75 theo bậc mở.|
|04 Kích hoạt|F10 → E trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là số đoạn trúng trước E lực 200.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 56.25 • 60.9375 • 65.625 • 70.3125 • 75|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực phụ. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Tự dừng trước sáu đoạn mất thưởng.|
|10 Hiển thị|Biểu tượng Lỡ Nhịp theo e, hiện lực phụ thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 6 (x là số đoạn trúng trước E lực 200). Đo <code>2*v*(x>=6)</code> → S 150.0 lực phụ. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p24"></a>

## Đối Ảnh · P24

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Song Đao · Nội tại · Đề xuất. K09 · Transferable marks/links|
|02 Học|[R24](../review/song-dao.md#p24) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đánh lên dấu F08 giảm 1s hồi F11 mỗi 3s. v = 1 quyền.|
|04 Kích hoạt|Đánh dấu F08. Kiểm tại sự kiện. x là hồi F11 còn lại sau khóa 3s.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây rút. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Dấu phải còn khi chạm.|
|10 Hiển thị|Biểu tượng Đối Ảnh theo đánh dấu f08, hiện giây rút thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 4 (x là hồi F11 còn lại sau khóa 3s). Đo <code>min(v,x)</code> → S 1.0 giây rút. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p26"></a>

## Ngân Tuyến · P26

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Song Đao · Nội tại · Đề xuất. K42 · Trì hoãn quyết toán sát thương|
|02 Học|[R26](../review/song-dao.md#p26) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Tơ tự chín cấp 30 điểm crit cho một tay thuận trong 2s. v = 30 theo bậc mở.|
|04 Kích hoạt|Tơ chín → Thuận trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là số dấu chín đúng thân.|
|05 Ngẫu nhiên|Bốc một lần mỗi cơ hội. u đều trong [0,1), ngưỡng theo công thức §11.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 22.5 • 24.375 • 26.25 • 28.125 • 30|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lượt crit thêm ở nền 0. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Thu tơ sớm mất quyền.|
|10 Hiển thị|Biểu tượng Ngân Tuyến theo thuận, hiện lượt crit thêm ở nền 0 thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số dấu chín đúng thân). Đo <code>(x>0)*(u&lt;v/100)</code> → S 1 (309/1000 lần) lượt crit thêm ở nền 0. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p28"></a>

## Tuyệt Tức · P28

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Song Đao · Nội tại · Đề xuất. K163 · Một skill dùng chiêu đã phá giáp như tài nguyên tiêu thụ|
|02 Học|[R28](../review/song-dao.md#p28) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Tay nghịch xuyên 35% giáp khi đích đang niệm. v = 35 theo bậc mở.|
|04 Kích hoạt|Nghịch gặp niệm. Kiểm tại sự kiện. x là DEF địch đang niệm.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 26.25 • 28.4375 • 30.625 • 32.8125 • 35|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là DEF bỏ qua. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đã nhả thì không xuyên.|
|10 Hiển thị|Biểu tượng Tuyệt Tức theo nghịch gặp niệm, hiện DEF bỏ qua thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 200 (x là DEF địch đang niệm). Đo <code>x*v/100</code> → S 70.0 DEF bỏ qua. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p30"></a>

## Đồng Sinh · P30

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Song Đao · Nội tại · Đề xuất. K22 · Ally link and role support|
|02 Học|[R30](../review/song-dao.md#p30) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Chia 35% hồi F15 cho bạn dưới 35% HP, phần chia không còn ở chủ. v = 35 theo bậc mở.|
|04 Kích hoạt|F15 hồi. Kiểm tại sự kiện. x là hồi thực khi bạn dưới 35% còn thiếu 80.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 26.25 • 28.4375 • 30.625 • 32.8125 • 35|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là HP chuyển. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Trừ đúng phần bạn nhận khỏi chủ.|
|10 Hiển thị|Biểu tượng Đồng Sinh theo f15 hồi, hiện HP chuyển thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 300 (x là hồi thực khi bạn dưới 35% còn thiếu 80). Đo <code>min(80,x*v/100)</code> → S 80 HP chuyển. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|
