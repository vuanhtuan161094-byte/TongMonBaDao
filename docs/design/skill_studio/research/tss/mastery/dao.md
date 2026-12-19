# Đao Tu · 13 nội tại

[Quy tắc chung bắt buộc](README.md) · [Nguồn cơ chế](../../SKILL_KNOWLEDGE_MASTER_INDEX_R19.md) · [Thiết kế trước](../rebuild/dao.md)

<a id="p02"></a>

## Đao Bất Tận · P02

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Đao Tu · Nội tại · Đề xuất. K04 · Kill continuation|
|02 Học|[R2 / R12 / R22](../review/dao.md#p02) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hạ bằng lưỡi giữ thế 3s và E kế thêm 35% công. v = 35 / 35 / 35 theo bậc mở.|
|04 Kích hoạt|Hạ bằng đao → E trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là số thế còn giữ.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 26.25 • 28.4375 • 30.625 • 32.8125 • 35 / T 35 • 35 • 35 • 35 • 35 / S 35 • 35 • 35 • 35 • 35|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Chuyển sang đích sống, không thưởng khi phản hạ.|
|10 Hiển thị|Biểu tượng Đao Bất Tận theo e, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số thế còn giữ). Đo <code>v*(x>0)</code> → N 35.0 · T 35.0 · S 35.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p04"></a>

## Nghe Gió · P04

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Đao Tu · Nội tại · Đề xuất. K188 · Phòng hộ, thần thông và đòn thường có điều kiện chí mạng khác|
|02 Học|[R4 / R14 / R24](../review/dao.md#p04) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|E và nhát đầu mỗi F có thêm 8/13/18 điểm chí mạng. v = 8 / 13 / 18 theo bậc mở.|
|04 Kích hoạt|Nhát đầu. Kiểm tại sự kiện. x là số lượt gốc hợp lệ.|
|05 Ngẫu nhiên|Bốc một lần mỗi cơ hội. u đều trong [0,1), ngưỡng theo công thức §11.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 6 • 6.5 • 7 • 7.5 • 8 / T 8 • 9.25 • 10.5 • 11.75 • 13 / S 13 • 14.25 • 15.5 • 16.75 • 18|
|07 Chuyên tinh|L50 Giữ quyền xét chí mạng cho nhát đầu chạm đúng thân chính. L75 Trọng Nhận đổi nửa điểm crit cộng thêm lấy gấp đôi phần bỏ đi dưới dạng điểm sát thương crit. Chín sóng không có chín lần thưởng.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lượt crit thêm khi nền bằng 0. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Ưu tiên nhát nặng, các sóng sau không nhận.|
|10 Hiển thị|Biểu tượng Nghe Gió theo nhát đầu, hiện lượt crit thêm khi nền bằng 0 thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là số lượt gốc hợp lệ). Đo <code>x*(u&lt;v/100)</code> → N 1.0 (83/1000 lần) · T 1.0 (122/1000 lần) · S 1.0 (187/1000 lần) lượt crit thêm khi nền bằng 0. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p07"></a>

## Định Cước · P07

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Đao Tu · Nội tại · Đề xuất. K99 · Hộ thể tích lũy khi duy trì HP cao|
|02 Học|[R7 / R17 / R27](../review/dao.md#p07) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đứng trụ 0,6s giảm 8/12/16% sát thương trực diện. v = 8 / 12 / 16 theo bậc mở.|
|04 Kích hoạt|Trụ → Đòn trước mặt trong phép thử tối đa 1s từ bước đầu, kể cả biên. x là lực đến sau đủ 0,6s trụ.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 6 • 6.5 • 7 • 7.5 • 8 / T 8 • 9 • 10 • 11 • 12 / S 12 • 13 • 14 • 15 • 16|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực giảm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đánh sườn phá lợi thế.|
|10 Hiển thị|Biểu tượng Định Cước theo đòn trước mặt, hiện lực giảm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 320 (x là lực đến sau đủ 0,6s trụ). Đo <code>x*v/100</code> → N 25.6 · T 38.4 · S 51.2 lực giảm. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p09"></a>

## Khắc Oán · P09

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Đao Tu · Nội tại · Đề xuất. K17 · Stored force and reflect|
|02 Học|[R9 / R19 / R29](../review/dao.md#p09) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Ghi 25% lực chặn vào sổ F29, tối đa 150% công mỗi nguồn, trước F29 trả qua E. v = 25 / 25 / 25 theo bậc mở.|
|04 Kích hoạt|Chặn → Trả đúng nguồn trong phép thử tối đa 4s từ bước đầu, kể cả biên. x là tổng chặn thật theo % công.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 18.75 • 20.3125 • 21.875 • 23.4375 • 25 / T 25 • 25 • 25 • 25 • 25 / S 25 • 25 • 25 • 25 • 25|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Trước khi học F29 dùng E, địch rời trận xóa sổ.|
|10 Hiển thị|Biểu tượng Khắc Oán theo trả đúng nguồn, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 800 (x là tổng chặn thật theo % công). Đo <code>min(150,x*v/100)</code> → N 150 · T 150 · S 150 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p12"></a>

## Đạp Sóng · P12

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Đao Tu · Nội tại · Đề xuất. K101 · Đổi né tránh lấy đỡ một phần hoặc đánh đổi crit|
|02 Học|[R12 / R22](../review/dao.md#p12) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Sau đỡ tăng 15 điểm né đạn 2s, hồi 6s. v = 15 / 15 theo bậc mở.|
|04 Kích hoạt|Đỡ → Đạn trong phép thử tối đa 2s từ bước đầu, kể cả biên. x xác nhận đạn được né và đã hết hồi.|
|05 Ngẫu nhiên|Bốc một lần mỗi cơ hội. u đều trong [0,1), ngưỡng theo công thức §11.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 11.25 • 12.1875 • 13.125 • 14.0625 • 15 / S 15 • 15 • 15 • 15 • 15|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lần né thêm ở nền 0. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đòn cận không nhận thưởng.|
|10 Hiển thị|Biểu tượng Đạp Sóng theo đạn, hiện lần né thêm ở nền 0 thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x xác nhận đạn được né và đã hết hồi). Đo <code>x*(u&lt;v/100)</code> → T 1.0 (158/1000 lần) · S 1.0 (152/1000 lần) lần né thêm ở nền 0. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p14"></a>

## Liệt Tích · P14

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Đao Tu · Nội tại · Đề xuất. K163 · Một skill dùng chiêu đã phá giáp như tài nguyên tiêu thụ|
|02 Học|[R14 / R24](../review/dao.md#p14) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|F08 trúng khiến F11 xuyên 25% giáp trong 4s. v = 25 / 25 theo bậc mở.|
|04 Kích hoạt|F08 → F11 trong phép thử tối đa 4s từ bước đầu, kể cả biên. x là DEF còn sau giảm chung.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 18.75 • 20.3125 • 21.875 • 23.4375 • 25 / S 25 • 25 • 25 • 25 • 25|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là DEF bỏ qua. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đổi thân mất xuyên riêng.|
|10 Hiển thị|Biểu tượng Liệt Tích theo f11, hiện DEF bỏ qua thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 180 (x là DEF còn sau giảm chung). Đo <code>x*v/100</code> → T 45.0 · S 45.0 DEF bỏ qua. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p16"></a>

## Thủ Quan · P16

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Đao Tu · Nội tại · Đề xuất. K22 · Ally link and role support|
|02 Học|[R16 / R26](../review/dao.md#p16) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Mốc chặn đạn che bạn gần nhất 90% công trong 2s. v = 90 / 90 theo bậc mở.|
|04 Kích hoạt|Mốc chặn. Kiểm tại sự kiện. x là số bạn trong 2 ô quanh mốc.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 67.5 • 73.125 • 78.75 • 84.375 • 90 / S 90 • 90 • 90 • 90 • 90|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Chọn bạn gần nhất, không tự nhận.|
|10 Hiển thị|Biểu tượng Thủ Quan theo mốc chặn, hiện % công chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số bạn trong 2 ô quanh mốc). Đo <code>min(x,1)*v</code> → T 90.0 · S 90.0 % công chắn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p18"></a>

## Đoạt Thế · P18

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Đao Tu · Nội tại · Đề xuất. K35 · Phản chế xen giữa và tiếp tục|
|02 Học|[R18 / R28](../review/dao.md#p18) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Ngắt thành công nhận một thế và giảm 1s hồi F08. v = 1 quyền.|
|04 Kích hoạt|Ngắt thật. Kiểm tại sự kiện. x là hồi F08 còn lại tính bằng giây.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây rút. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không thưởng khi Boss miễn ngắt.|
|10 Hiển thị|Biểu tượng Đoạt Thế theo ngắt thật, hiện giây rút thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 0.6 (x là hồi F08 còn lại tính bằng giây). Đo <code>min(v,x)</code> → T 0.6 · S 0.6 giây rút. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p22"></a>

## Kiên Nhẫn · P22

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Đao Tu · Nội tại · Đề xuất. K02 · Encounter ramp / spend|
|02 Học|[R22](../review/dao.md#p22) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đủ ba thế, F20 tăng 40 điểm sát thương chí mạng rồi mất thưởng. v = 40 theo bậc mở.|
|04 Kích hoạt|F20 chí mạng. Kiểm tại sự kiện. x là số thế trước trả.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 30 • 32.5 • 35 • 37.5 • 40|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là điểm sát thương chí mạng. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Chỉ tính một lần lúc nhả.|
|10 Hiển thị|Biểu tượng Kiên Nhẫn theo f20 chí mạng, hiện điểm sát thương chí mạng thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là số thế trước trả). Đo <code>v*(x>=3)</code> → S 40.0 điểm sát thương chí mạng. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p24"></a>

## Dư Chấn · P24

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Đao Tu · Nội tại · Đề xuất. K14 · Defense-triggered retaliation|
|02 Học|[R24](../review/dao.md#p24) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Mốc bị phá trả 120% công quanh mốc. v = 120 theo bậc mở.|
|04 Kích hoạt|Địch phá mốc. Kiểm tại sự kiện. x là số thân sống trong bán kính 2.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 90 • 97.5 • 105 • 112.5 • 120|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công tổng. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không nổ khi chủ tự thu.|
|10 Hiển thị|Biểu tượng Dư Chấn theo địch phá mốc, hiện % công tổng thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là số thân sống trong bán kính 2). Đo <code>v*x</code> → S 360.0 % công tổng. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p26"></a>

## Đoạn Hậu · P26

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Đao Tu · Nội tại · Đề xuất. K29 · Health-sensitive damage|
|02 Học|[R26](../review/dao.md#p26) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Mỗi 10% HP mất tăng 4% lực E, tối đa 32%. v = 4 theo bậc mở.|
|04 Kích hoạt|E. Kiểm tại sự kiện. x là phần trăm HP đã mất.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 3 • 3.25 • 3.5 • 3.75 • 4|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % lực tăng. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Hồi trước lúc xuất đòn làm giảm thưởng.|
|10 Hiển thị|Biểu tượng Đoạn Hậu theo e, hiện % lực tăng thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 89 (x là phần trăm HP đã mất). Đo <code>min(32,v*(x//10))</code> → S 32 % lực tăng. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p28"></a>

## Dưỡng Đao · P28

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Đao Tu · Nội tại · Đề xuất. K21 · Finite form and low-HP posture|
|02 Học|[R28](../review/dao.md#p28) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Dưới 40% HP hút 16% máu thực từ lưỡi chính. v = 16 theo bậc mở.|
|04 Kích hoạt|Lưỡi chính. Kiểm tại sự kiện. x là HP lấy thật khi dưới 40% HP, thiếu 90.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 12 • 13 • 14 • 15 • 16|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là HP hồi. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đánh vào khiên không hút.|
|10 Hiển thị|Biểu tượng Dưỡng Đao theo lưỡi chính, hiện HP hồi thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 800 (x là HP lấy thật khi dưới 40% HP, thiếu 90). Đo <code>min(90,x*v/100)</code> → S 90 HP hồi. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p30"></a>

## Gánh Núi · P30

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Đao Tu · Nội tại · Đề xuất. K16 · Shield resource conversion|
|02 Học|[R30](../review/dao.md#p30) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Khiên F15 hết hạn đổi nửa dư thành lực F29, tối đa 160% công trong 5s. v = 50 theo bậc mở.|
|04 Kích hoạt|F15 hết → F29 trong phép thử tối đa 5s từ bước đầu, kể cả biên. x là dư khiên theo % công.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 37.5 • 40.625 • 43.75 • 46.875 • 50|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Khiên bị phá không có dư.|
|10 Hiển thị|Biểu tượng Gánh Núi theo f29, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 450 (x là dư khiên theo % công). Đo <code>min(160,x*v/100)</code> → S 160 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|
