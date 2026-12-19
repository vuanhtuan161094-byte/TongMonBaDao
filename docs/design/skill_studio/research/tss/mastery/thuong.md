# Thương Tu · 13 nội tại

[Quy tắc chung bắt buộc](README.md) · [Nguồn cơ chế](../../SKILL_KNOWLEDGE_MASTER_INDEX_R19.md) · [Thiết kế trước](../rebuild/thuong.md)

<a id="p02"></a>

## Phá Hàng · P02

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Thương Tu · Nội tại · Đề xuất. K72 · Xuyên kích lưu lực trên đích cho hit sau|
|02 Học|[R2 / R12 / R22](../review/thuong.md#p02) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Mũi xuyên 10/18/25% giáp, cán không hưởng. v = 10 / 18 / 25 theo bậc mở.|
|04 Kích hoạt|Mũi chạm. Kiểm tại sự kiện. x là DEF sau giảm chung.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 7.5 • 8.125 • 8.75 • 9.375 • 10 / T 10 • 12 • 14 • 16 • 18 / S 18 • 19.75 • 21.5 • 23.25 • 25|
|07 Chuyên tinh|L50 Sau cán cho phép dùng mũi ngược trong 2s. L75 Phá Hàng đổi nửa xuyên cá nhân thành giảm giáp chung bằng nửa phần bỏ trong 3s. Không cộng nhiều chủ, giữ nguồn mạnh.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là DEF bỏ qua. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Bị ép dùng cán thì mất xuyên.|
|10 Hiển thị|Biểu tượng Phá Hàng theo mũi chạm, hiện DEF bỏ qua thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 210 (x là DEF sau giảm chung). Đo <code>x*v/100</code> → N 21.0 · T 37.8 · S 52.5 DEF bỏ qua. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p04"></a>

## Thốn Trường · P04

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Thương Tu · Nội tại · Đề xuất. K13 · Range-conditioned behavior|
|02 Học|[R4 / R14 / R24](../review/thuong.md#p04) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đánh cán rồi mũi trong 3s cộng 45/65/85% công. v = 45 / 65 / 85 theo bậc mở.|
|04 Kích hoạt|Cán → Mũi trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là đích trùng.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 33.75 • 36.5625 • 39.375 • 42.1875 • 45 / T 45 • 50 • 55 • 60 • 65 / S 65 • 70 • 75 • 80 • 85|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Hai lượt riêng, không tính quay tại chỗ.|
|10 Hiển thị|Biểu tượng Thốn Trường theo mũi, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là đích trùng). Đo <code>x*v</code> → N 45.0 · T 65.0 · S 85.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p07"></a>

## Trụ Kình · P07

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Thương Tu · Nội tại · Đề xuất. K15 · Finite typed blocks|
|02 Học|[R7 / R17 / R27](../review/thuong.md#p07) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Sau F03 giảm 20% lực cú cận kế trong 2s. v = 20 / 20 / 20 theo bậc mở.|
|04 Kích hoạt|F03 → Cận kích trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là lực cận.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 15 • 16.25 • 17.5 • 18.75 • 20 / T 20 • 20 • 20 • 20 • 20 / S 20 • 20 • 20 • 20 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực giảm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đạn xa không tiêu.|
|10 Hiển thị|Biểu tượng Trụ Kình theo cận kích, hiện lực giảm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 500 (x là lực cận). Đo <code>x*v/100</code> → N 100.0 · T 100.0 · S 100.0 lực giảm. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p09"></a>

## Nhạn Trận · P09

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Thương Tu · Nội tại · Đề xuất. K22 · Ally link and role support|
|02 Học|[R9 / R19 / R29](../review/thuong.md#p09) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đâm qua vị trí bạn tăng 10% tốc đánh cả hai 3s, hồi 6s. v = 10 / 10 / 10 theo bậc mở.|
|04 Kích hoạt|Đâm qua bạn. Kiểm tại sự kiện. x là cặp còn sống ngoài hồi.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 7.5 • 8.125 • 8.75 • 9.375 • 10 / T 10 • 10 • 10 • 10 • 10 / S 10 • 10 • 10 • 10 • 10|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % tốc mỗi người. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Nhiều bạn chọn gần chủ nhất.|
|10 Hiển thị|Biểu tượng Nhạn Trận theo đâm qua bạn, hiện % tốc mỗi người thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là cặp còn sống ngoài hồi). Đo <code>x*v</code> → N 10.0 · T 10.0 · S 10.0 % tốc mỗi người. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p12"></a>

## Bạch Xà · P12

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Thương Tu · Nội tại · Đề xuất. K05 · Post-cast attack transformation|
|02 Học|[R12 / R22](../review/thuong.md#p12) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Mũi trúng khi cán hụt cho E kế thêm 1 ô. v = 1 quyền.|
|04 Kích hoạt|Cán hụt và mũi trúng → E trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là lượt E chính.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là ô thêm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không làm rộng đường xuyên.|
|10 Hiển thị|Biểu tượng Bạch Xà theo e, hiện ô thêm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là lượt E chính). Đo <code>x</code> → T 1.0 · S 1.0 ô thêm. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p14"></a>

## Chuyển Kỳ · P14

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Thương Tu · Nội tại · Đề xuất. K32 · Conditional cooperation|
|02 Học|[R14 / R24](../review/thuong.md#p14) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Chặn giúp bạn cho F07 xuyên thêm 15% phần giáp còn lại. v = 15 / 15 theo bậc mở.|
|04 Kích hoạt|Chặn hộ → F07 trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là giáp còn lại.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 11.25 • 12.1875 • 13.125 • 14.0625 • 15 / S 15 • 15 • 15 • 15 • 15|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là DEF bỏ qua. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Giảm chung tính trước xuyên riêng.|
|10 Hiển thị|Biểu tượng Chuyển Kỳ theo f07, hiện DEF bỏ qua thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 160 (x là giáp còn lại). Đo <code>x*v/100</code> → T 24.0 · S 24.0 DEF bỏ qua. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p16"></a>

## Tảo Trần · P16

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Thương Tu · Nội tại · Đề xuất. K15 · Finite typed blocks|
|02 Học|[R16 / R26](../review/thuong.md#p16) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Gạt thật che sườn 100% công 2s. v = 100 / 100 theo bậc mở.|
|04 Kích hoạt|Gạt. Kiểm tại sự kiện. x là phía sườn còn hợp lệ.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 75 • 81.25 • 87.5 • 93.75 • 100 / S 100 • 100 • 100 • 100 • 100|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đòn từ sau bỏ qua.|
|10 Hiển thị|Biểu tượng Tảo Trần theo gạt, hiện % công chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là phía sườn còn hợp lệ). Đo <code>x*v</code> → T 100.0 · S 100.0 % công chắn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p18"></a>

## Phản Kỵ · P18

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Thương Tu · Nội tại · Đề xuất. K14 · Defense-triggered retaliation|
|02 Học|[R18 / R28](../review/thuong.md#p18) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Địch lao vào tầm chịu phản cán 110% công, hồi 4s. v = 110 / 110 theo bậc mở.|
|04 Kích hoạt|Lao vào. Kiểm tại sự kiện. x là lao thật khi hết hồi.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 82.5 • 89.375 • 96.25 • 103.125 • 110 / S 110 • 110 • 110 • 110 • 110|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Dịch chuyển tức thời không cấp phản.|
|10 Hiển thị|Biểu tượng Phản Kỵ theo lao vào, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là lao thật khi hết hồi). Đo <code>x*v</code> → T 110.0 · S 110.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p22"></a>

## Thiết Lộ · P22

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Thương Tu · Nội tại · Đề xuất. K20 · Typed control, cleanse, trade|
|02 Học|[R22](../review/thuong.md#p22) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Sau F01 giảm 40% thời gian chậm trong 3s. v = 40 theo bậc mở.|
|04 Kích hoạt|F01 → Chậm trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là thời gian chậm hợp lệ.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 30 • 32.5 • 35 • 37.5 • 40|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây giảm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không rút choáng.|
|10 Hiển thị|Biểu tượng Thiết Lộ theo chậm, hiện giây giảm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là thời gian chậm hợp lệ). Đo <code>x*v/100</code> → S 0.8 giây giảm. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p24"></a>

## Lưu Vân · P24

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Thương Tu · Nội tại · Đề xuất. K12 · Physical movement skill|
|02 Học|[R24](../review/thuong.md#p24) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|F11 trúng cho 20 điểm né đòn xa 2s. v = 20 theo bậc mở.|
|04 Kích hoạt|F11 → Đòn xa trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là lần được né.|
|05 Ngẫu nhiên|Bốc một lần mỗi cơ hội. u đều trong [0,1), ngưỡng theo công thức §11.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 15 • 16.25 • 17.5 • 18.75 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lượt né thêm ở nền 0. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Cận chiến không hưởng.|
|10 Hiển thị|Biểu tượng Lưu Vân theo đòn xa, hiện lượt né thêm ở nền 0 thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là lần được né). Đo <code>x*(u&lt;v/100)</code> → S 1.0 (191/1000 lần) lượt né thêm ở nền 0. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p26"></a>

## Song Quan · P26

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Thương Tu · Nội tại · Đề xuất. K27 · Geometry and hit allocation|
|02 Học|[R26](../review/thuong.md#p26) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hai địch cắt tuyến trong 1s tạo khiên 140% công. v = 140 theo bậc mở.|
|04 Kích hoạt|Cắt tuyến → Cắt tuyến trong phép thử tối đa 1s từ bước đầu, kể cả biên. x là số địch khác nhau.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 105 • 113.75 • 122.5 • 131.25 • 140|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn 2s. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Một địch rung qua lại không đủ.|
|10 Hiển thị|Biểu tượng Song Quan theo cắt tuyến, hiện % công chắn 2s thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số địch khác nhau). Đo <code>v*(x>=2)</code> → S 140.0 % công chắn 2s. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p28"></a>

## Xung Tiêu · P28

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Thương Tu · Nội tại · Đề xuất. K35 · Phản chế xen giữa và tiếp tục|
|02 Học|[R28](../review/thuong.md#p28) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Cắt lao thành công cho mũi kế tất trúng nếu còn tiếp xúc. v = 1 quyền.|
|04 Kích hoạt|Cắt lao → Mũi trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là tiếp xúc hợp lệ.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lần bỏ né. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Vật cản vẫn chặn.|
|10 Hiển thị|Biểu tượng Xung Tiêu theo mũi, hiện lần bỏ né thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là tiếp xúc hợp lệ). Đo <code>x</code> → S 1.0 lần bỏ né. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p30"></a>

## Vô Khuyết · P30

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Thương Tu · Nội tại · Đề xuất. K16 · Shield resource conversion|
|02 Học|[R30](../review/thuong.md#p30) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Tuyến cạn quỹ cho đồng minh vừa được che giảm 35% cú kế trong 2s. v = 35 theo bậc mở.|
|04 Kích hoạt|Cạn tuyến → Đòn vào bạn trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là lực đòn kế.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 26.25 • 28.4375 • 30.625 • 32.8125 • 35|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực giảm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Tuyến hết giờ không cấp.|
|10 Hiển thị|Biểu tượng Vô Khuyết theo đòn vào bạn, hiện lực giảm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 420 (x là lực đòn kế). Đo <code>x*v/100</code> → S 147.0 lực giảm. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|
