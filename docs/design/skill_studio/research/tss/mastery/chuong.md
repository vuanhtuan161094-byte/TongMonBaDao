# Chưởng Tu · 13 nội tại

[Quy tắc chung bắt buộc](README.md) · [Nguồn cơ chế](../../SKILL_KNOWLEDGE_MASTER_INDEX_R19.md) · [Thiết kế trước](../rebuild/chuong.md)

<a id="p02"></a>

## Tàng Phong · P02

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Đề xuất. K157 · Cường độ, thời lượng và lượt dùng là ba kiểu cộng dồn khác|
|02 Học|[R2 / R12 / R22](../review/chuong.md#p02) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Mỗi nhiệt tăng 3/5/7% lực E, tối đa ba. v = 3 / 5 / 7 theo bậc mở.|
|04 Kích hoạt|E. Kiểm tại sự kiện. x là nhiệt trước nhả.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 2.25 • 2.4375 • 2.625 • 2.8125 • 3 / T 3 • 3.5 • 4 • 4.5 • 5 / S 5 • 5.5 • 6 • 6.5 • 7|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % lực tăng. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|So lượng còn sau chi phá chắn.|
|10 Hiển thị|Biểu tượng Tàng Phong theo e, hiện % lực tăng thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là nhiệt trước nhả). Đo <code>min(x,3)*v</code> → N 9.0 · T 15.0 · S 21.0 % lực tăng. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p04"></a>

## Thừa Thế · P04

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Đề xuất. K72 · Xuyên kích lưu lực trên đích cho hit sau|
|02 Học|[R4 / R14 / R24](../review/chuong.md#p04) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Sau đẩy, E kế đổi 15/25/35% lực sang chuẩn bỏ DEF, vẫn chịu chắn. v = 15 / 25 / 35 theo bậc mở.|
|04 Kích hoạt|Đẩy → E trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là lực gốc chưa giảm.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 11.25 • 12.1875 • 13.125 • 14.0625 • 15 / T 15 • 17.5 • 20 • 22.5 • 25 / S 25 • 27.5 • 30 • 32.5 • 35|
|07 Chuyên tinh|L50 Giữ cửa 2s nếu Boss miễn đẩy nhưng chưởng chạm và tiêu một nhiệt. L75 Thấu Cốt đổi phần bỏ DEF lấy gấp đôi tỷ lệ đó làm lực phá khiên, không tràn. Không tiêu nhiệt nếu đã đẩy thật.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực bỏ DEF. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Trừ khỏi phần thường, miễn đẩy không mở mặc định.|
|10 Hiển thị|Biểu tượng Thừa Thế theo e, hiện lực bỏ DEF thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 420 (x là lực gốc chưa giảm). Đo <code>x*v/100</code> → N 63.0 · T 105.0 · S 147.0 lực bỏ DEF. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p07"></a>

## Thu Ba · P07

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Đề xuất. K14 · Defense-triggered retaliation|
|02 Học|[R7 / R17 / R27](../review/chuong.md#p07) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Gạt thành công phản 20% lực đã gạt, một lần mỗi 3s. v = 20 / 20 / 20 theo bậc mở.|
|04 Kích hoạt|Gạt. Kiểm tại sự kiện. x là lực gạt khi ngoài hồi.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 15 • 16.25 • 17.5 • 18.75 • 20 / T 20 • 20 • 20 • 20 • 20 / S 20 • 20 • 20 • 20 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực phản. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không phản thêm từ đạn trả.|
|10 Hiển thị|Biểu tượng Thu Ba theo gạt, hiện lực phản thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 380 (x là lực gạt khi ngoài hồi). Đo <code>x*v/100</code> → N 76.0 · T 76.0 · S 76.0 lực phản. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p09"></a>

## Hộ Tâm Chưởng · P09

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Đề xuất. K22 · Ally link and role support|
|02 Học|[R9 / R19 / R29](../review/chuong.md#p09) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đẩy địch khỏi bạn yếu cho bạn khiên 100% công 2s. v = 100 / 100 / 100 theo bậc mở.|
|04 Kích hoạt|Đẩy hộ. Kiểm tại sự kiện. x là số bạn dưới 40% HP được đẩy địch ra khỏi 1 ô.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 75 • 81.25 • 87.5 • 93.75 • 100 / T 100 • 100 • 100 • 100 • 100 / S 100 • 100 • 100 • 100 • 100|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Chọn bạn ít HP nhất.|
|10 Hiển thị|Biểu tượng Hộ Tâm Chưởng theo đẩy hộ, hiện % công chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số bạn dưới 40% HP được đẩy địch ra khỏi 1 ô). Đo <code>min(x,1)*v</code> → N 100.0 · T 100.0 · S 100.0 % công chắn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p12"></a>

## Chiết Hàn · P12

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Đề xuất. K20 · Typed control, cleanse, trade|
|02 Học|[R12 / R22](../review/chuong.md#p12) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Địch trên băng giảm 15% tốc đánh đến khi rời. v = 15 / 15 theo bậc mở.|
|04 Kích hoạt|Đứng trên băng. Kiểm tại sự kiện. x là tốc đánh trước giảm.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 11.25 • 12.1875 • 13.125 • 14.0625 • 15 / S 15 • 15 • 15 • 15 • 15|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là đòn mỗi giây giảm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Rời vùng gỡ đúng nguồn.|
|10 Hiển thị|Biểu tượng Chiết Hàn theo đứng trên băng, hiện đòn mỗi giây giảm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là tốc đánh trước giảm). Đo <code>x*v/100</code> → T 0.3 · S 0.3 đòn mỗi giây giảm. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p14"></a>

## Sương Tích · P14

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Đề xuất. K16 · Shield resource conversion|
|02 Học|[R14 / R24](../review/chuong.md#p14) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Băng tan che người gần nhất 110% công 2s. v = 110 / 110 theo bậc mở.|
|04 Kích hoạt|Tan tự nhiên. Kiểm tại sự kiện. x là số bạn gần tâm trong 2 ô.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 82.5 • 89.375 • 96.25 • 103.125 • 110 / S 110 • 110 • 110 • 110 • 110|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Phá băng sớm không thưởng.|
|10 Hiển thị|Biểu tượng Sương Tích theo tan tự nhiên, hiện % công chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là số bạn gần tâm trong 2 ô). Đo <code>min(x,1)*v</code> → T 110.0 · S 110.0 % công chắn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p16"></a>

## Tụ Dương · P16

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Đề xuất. K02 · Encounter ramp / spend|
|02 Học|[R16 / R26](../review/chuong.md#p16) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hai thân cùng tuyến cho thêm một nhiệt mỗi 3s. v = 1 quyền.|
|04 Kích hoạt|Tuyến chạm. Kiểm tại sự kiện. x là số địch khi nhiệt còn chỗ ngoài hồi.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là nhiệt. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Một lần mỗi tuyến.|
|10 Hiển thị|Biểu tượng Tụ Dương theo tuyến chạm, hiện nhiệt thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 4 (x là số địch khi nhiệt còn chỗ ngoài hồi). Đo <code>v*(x>=2)</code> → T 1.0 · S 1.0 nhiệt. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p18"></a>

## Dẫn Khí · P18

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Đề xuất. K27 · Geometry and hit allocation|
|02 Học|[R18 / R28](../review/chuong.md#p18) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Gom từ hai phía mở rộng băng kế 20%. v = 20 / 20 theo bậc mở.|
|04 Kích hoạt|Gom → Băng trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là bán kính gốc khi gom đủ hai phía.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 15 • 16.25 • 17.5 • 18.75 • 20 / S 20 • 20 • 20 • 20 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là ô mở rộng. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Cùng phía không mở.|
|10 Hiển thị|Biểu tượng Dẫn Khí theo băng, hiện ô mở rộng thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2.5 (x là bán kính gốc khi gom đủ hai phía). Đo <code>x*v/100</code> → T 0.5 · S 0.5 ô mở rộng. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p22"></a>

## Nghịch Thủy · P22

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Đề xuất. K14 · Defense-triggered retaliation|
|02 Học|[R22](../review/chuong.md#p22) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đỡ trên băng thì E kế trúng nguồn thêm 85% công. v = 85 theo bậc mở.|
|04 Kích hoạt|Đỡ trên băng → E trong phép thử tối đa 2s từ bước đầu, kể cả biên. x xác nhận đúng nguồn.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 63.75 • 69.0625 • 74.375 • 79.6875 • 85|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đổi thân không chuyển thưởng.|
|10 Hiển thị|Biểu tượng Nghịch Thủy theo e, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x xác nhận đúng nguồn). Đo <code>x*v</code> → S 85.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p24"></a>

## Cốt Hỏa · P24

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Đề xuất. K10 · Debuff creation and conversion|
|02 Học|[R24](../review/chuong.md#p24) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Dấu Dương hết tự nhiên đốt 115% công. v = 115 theo bậc mở.|
|04 Kích hoạt|Dấu tự hết. Kiểm tại sự kiện. x là vật dẫn còn sống.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 86.25 • 93.4375 • 100.625 • 107.812 • 115|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Truyền dấu trước hạn mất đốt.|
|10 Hiển thị|Biểu tượng Cốt Hỏa theo dấu tự hết, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là vật dẫn còn sống). Đo <code>x*v</code> → S 115.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p26"></a>

## Tĩnh Hải · P26

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Đề xuất. K15 · Finite typed blocks|
|02 Học|[R26](../review/chuong.md#p26) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đứng yên hết co vành giảm 20% lực trực tiếp 2s. v = 20 theo bậc mở.|
|04 Kích hoạt|Co vành → Trúng trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là lực đến sau đứng yên hết co.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 15 • 16.25 • 17.5 • 18.75 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực giảm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Bị kéo mất điều kiện.|
|10 Hiển thị|Biểu tượng Tĩnh Hải theo trúng, hiện lực giảm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 570 (x là lực đến sau đứng yên hết co). Đo <code>x*v/100</code> → S 114.0 lực giảm. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p28"></a>

## Tản Nhiệt · P28

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Đề xuất. K163 · Một skill dùng chiêu đã phá giáp như tài nguyên tiêu thụ|
|02 Học|[R29](../review/chuong.md#p28) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Tiêu một nhiệt phá 150% công lên chắn, bỏ nếu đang giữ F29. v = 150 theo bậc mở.|
|04 Kích hoạt|Phá chắn. Kiểm tại sự kiện. x là chắn còn theo % công khi đủ nhiệt và không giữ F29.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 112.5 • 121.875 • 131.25 • 140.625 • 150|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công phá. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không tràn HP, chỉ trả nhiệt nếu có chắn.|
|10 Hiển thị|Biểu tượng Tản Nhiệt theo phá chắn, hiện % công phá thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 100 (x là chắn còn theo % công khi đủ nhiệt và không giữ F29). Đo <code>min(v,x)</code> → S 100.0 % công phá. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p30"></a>

## Vạn Lưu · P30

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chưởng Tu · Nội tại · Đề xuất. K24 · Formation interaction|
|02 Học|[R30](../review/chuong.md#p30) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Qua cả gió và lạnh trong 2s khiến chưởng kế đổi 40% lực thành chuẩn bỏ DEF, không cộng với P04. v = 40 theo bậc mở.|
|04 Kích hoạt|Gió → Lạnh trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là lực chưởng kế đúng thân.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 30 • 32.5 • 35 • 37.5 • 40|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực bỏ DEF. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Hỗ trợ cả thứ tự ngược, lấy mức cao nhất với P04.|
|10 Hiển thị|Biểu tượng Vạn Lưu theo lạnh, hiện lực bỏ DEF thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 480 (x là lực chưởng kế đúng thân). Đo <code>x*v/100</code> → S 192.0 lực bỏ DEF. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|
