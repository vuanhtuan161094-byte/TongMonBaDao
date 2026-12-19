# Chú Tu · 13 nội tại

[Quy tắc chung bắt buộc](README.md) · [Nguồn cơ chế](../../SKILL_KNOWLEDGE_MASTER_INDEX_R19.md) · [Thiết kế trước](../rebuild/chu.md)

<a id="p02"></a>

## Dư Âm · P02

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chú Tu · Nội tại · Đề xuất. K10 · Debuff creation and conversion|
|02 Học|[R2 / R12 / R22](../review/chu.md#p02) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|E trúng khiến đòn đánh thường kế của địch có 10/16/22% hụt trong 2s, không chồng. v = 10 / 16 / 22 theo bậc mở.|
|04 Kích hoạt|E trúng → E địch trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là lần đánh thường chịu yểm.|
|05 Ngẫu nhiên|Bốc một lần mỗi cơ hội. u đều trong [0,1), ngưỡng theo công thức §11.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 7.5 • 8.125 • 8.75 • 9.375 • 10 / T 10 • 11.5 • 13 • 14.5 • 16 / S 16 • 17.5 • 19 • 20.5 • 22|
|07 Chuyên tinh|L50 Ưu tiên áp hụt lên kẻ đánh thường nhanh. L75 Mê Tâm đổi hụt lấy giảm lực chắc chắn bằng nửa xác suất trên E kế trong 2s. Không chặn phép, không nhân né.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lượt hụt. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Phép không tiêu, hụt không xét né lần hai.|
|10 Hiển thị|Biểu tượng Dư Âm theo e địch, hiện lượt hụt thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là lần đánh thường chịu yểm). Đo <code>x*(u&lt;v/100)</code> → N 1.0 (90/1000 lần) · T 1.0 (158/1000 lần) · S 1.0 (210/1000 lần) lượt hụt. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p04"></a>

## Minh Sổ · P04

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chú Tu · Nội tại · Đề xuất. K26 · Resource/cadence interaction|
|02 Học|[R4 / R14 / R24](../review/chu.md#p04) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Mỗi khoản chưa tiêu tăng 3/5/7% lực E, tối đa ba. v = 3 / 5 / 7 theo bậc mở.|
|04 Kích hoạt|E. Kiểm tại sự kiện. x là khoản chưa tiêu.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 2.25 • 2.4375 • 2.625 • 2.8125 • 3 / T 3 • 3.5 • 4 • 4.5 • 5 / S 5 • 5.5 • 6 • 6.5 • 7|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % lực thêm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Rút khoản để hồi thì giảm công ngay.|
|10 Hiển thị|Biểu tượng Minh Sổ theo e, hiện % lực thêm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là khoản chưa tiêu). Đo <code>min(3,x)*v</code> → N 9.0 · T 15.0 · S 21.0 % lực thêm. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p07"></a>

## Phản Yểm · P07

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chú Tu · Nội tại · Đề xuất. K128 · Phản đòn trạng thái có số lần|
|02 Học|[R7 / R17 / R27](../review/chu.md#p07) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Trả một dị trạng được phép về nguồn với nửa thời gian, hồi 8s. v = 50 / 50 / 50 theo bậc mở.|
|04 Kích hoạt|Nhận dị trạng. Kiểm tại sự kiện. x là thời gian được phép trả ngoài hồi.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 37.5 • 40.625 • 43.75 • 46.875 • 50 / T 50 • 50 • 50 • 50 • 50 / S 50 • 50 • 50 • 50 • 50|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây trả. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không sao bản phản, nguồn miễn thì bỏ.|
|10 Hiển thị|Biểu tượng Phản Yểm theo nhận dị trạng, hiện giây trả thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là thời gian được phép trả ngoài hồi). Đo <code>v*x/100</code> → N 1.5 · T 1.5 · S 1.5 giây trả. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p09"></a>

## Mảnh Khế · P09

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chú Tu · Nội tại · Đề xuất. K16 · Shield resource conversion|
|02 Học|[R9 / R19 / R29](../review/chu.md#p09) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Khế bị đứt vì xa che chủ 90% công 2s. v = 90 / 90 / 90 theo bậc mở.|
|04 Kích hoạt|Đứt xa. Kiểm tại sự kiện. x là khế đứt do xa.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 67.5 • 73.125 • 78.75 • 84.375 • 90 / T 90 • 90 • 90 • 90 • 90 / S 90 • 90 • 90 • 90 • 90|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Tự giải không thưởng.|
|10 Hiển thị|Biểu tượng Mảnh Khế theo đứt xa, hiện % công chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là khế đứt do xa). Đo <code>x*v</code> → N 90.0 · T 90.0 · S 90.0 % công chắn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p12"></a>

## Đồng Tâm · P12

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chú Tu · Nội tại · Đề xuất. K96 · Công kích thực phát động hồi máu|
|02 Học|[R12 / R22](../review/chu.md#p12) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Sau chia còn dưới nửa HP hồi 25% phần đã gánh, hồi 4s. v = 25 / 25 theo bậc mở.|
|04 Kích hoạt|Gánh. Kiểm tại sự kiện. x là HP đã gánh dưới nửa máu ngoài hồi.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 18.75 • 20.3125 • 21.875 • 23.4375 • 25 / S 25 • 25 • 25 • 25 • 25|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là HP hồi. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Chỉ sau khi còn sống.|
|10 Hiển thị|Biểu tượng Đồng Tâm theo gánh, hiện HP hồi thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 300 (x là HP đã gánh dưới nửa máu ngoài hồi). Đo <code>x*v/100</code> → T 75.0 · S 75.0 HP hồi. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p14"></a>

## Tri Mệnh · P14

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chú Tu · Nội tại · Đề xuất. K22 · Ally link and role support|
|02 Học|[R14 / R24](../review/chu.md#p14) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Chạm sàn gánh ngắt chia, giảm 20% lực trực tiếp lên người gánh 2s. v = 20 / 20 theo bậc mở.|
|04 Kích hoạt|Chạm sàn → Đòn mới trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là lực trực tiếp sau đóng chia.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 15 • 16.25 • 17.5 • 18.75 • 20 / S 20 • 20 • 20 • 20 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực giảm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không giảm lại phần đã gánh.|
|10 Hiển thị|Biểu tượng Tri Mệnh theo đòn mới, hiện lực giảm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 420 (x là lực trực tiếp sau đóng chia). Đo <code>x*v/100</code> → T 84.0 · S 84.0 lực giảm. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p16"></a>

## Tiết Linh · P16

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chú Tu · Nội tại · Đề xuất. K26 · Resource/cadence interaction|
|02 Học|[R16 / R26](../review/chu.md#p16) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Tiêu khoản thứ ba rút 0,2s duy trì F11 kế. v = 0.2 / 0.2 theo bậc mở.|
|04 Kích hoạt|Tiêu ba → F11 trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là giây duy trì còn cần.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 0.15 • 0.1625 • 0.175 • 0.1875 • 0.2 / S 0.2 • 0.2 • 0.2 • 0.2 • 0.2|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây rút. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không rút niệm.|
|10 Hiển thị|Biểu tượng Tiết Linh theo f11, hiện giây rút thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 0.7 (x là giây duy trì còn cần). Đo <code>min(x,v)</code> → T 0.2 · S 0.2 giây rút. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p18"></a>

## Hồi Đáp · P18

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chú Tu · Nội tại · Đề xuất. K35 · Phản chế xen giữa và tiếp tục|
|02 Học|[R18 / R28](../review/chu.md#p18) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Bị nguồn yểm ngắt F11 khiến E kế lên nó chắc crit nếu trúng. v = 1 quyền.|
|04 Kích hoạt|F11 bị ngắt → E trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là lực gốc trên đúng nguồn, crit mẫu 1,5.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực tổng. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Vẫn xét trúng, không nhân thêm crit khác.|
|10 Hiển thị|Biểu tượng Hồi Đáp theo e, hiện lực tổng thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 210 (x là lực gốc trên đúng nguồn, crit mẫu 1,5). Đo <code>1.5*x</code> → T 315.0 · S 315.0 lực tổng. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p22"></a>

## Cố Kết · P22

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chú Tu · Nội tại · Đề xuất. K22 · Ally link and role support|
|02 Học|[R22](../review/chu.md#p22) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hai đầu đứng gần 2s tăng 1s hạn hộ một lần. v = 1 quyền.|
|04 Kích hoạt|Hai đầu gần. Kiểm tại sự kiện. x là giây trong 2 ô chưa gia hạn.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây thêm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không nạp quỹ.|
|10 Hiển thị|Biểu tượng Cố Kết theo hai đầu gần, hiện giây thêm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là giây trong 2 ô chưa gia hạn). Đo <code>v*(x>=2)</code> → S 1.0 giây thêm. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p24"></a>

## Sám Ngôn · P24

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chú Tu · Nội tại · Đề xuất. K95 · Hồi máu thực phát động công kích|
|02 Học|[R24](../review/chu.md#p24) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Ngắt bằng F19 hồi đầu khế 150% công. v = 150 theo bậc mở.|
|04 Kích hoạt|F19 ngắt. Kiểm tại sự kiện. x là HP thiếu của người được hộ theo % công.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 112.5 • 121.875 • 131.25 • 140.625 • 150|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công hồi. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Bạn đã chết không hồi.|
|10 Hiển thị|Biểu tượng Sám Ngôn theo f19 ngắt, hiện % công hồi thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 190 (x là HP thiếu của người được hộ theo % công). Đo <code>min(x,v)</code> → S 150.0 % công hồi. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p26"></a>

## Tán Ấn · P26

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chú Tu · Nội tại · Đề xuất. K43 · Đoạt pháp whitelist|
|02 Học|[R26](../review/chu.md#p26) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Địch tẩy yểm còn khoản chịu 45% công mỗi khoản, không chuyển lần hai. v = 45 theo bậc mở.|
|04 Kích hoạt|Tẩy yểm. Kiểm tại sự kiện. x là khoản còn lại.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 33.75 • 36.5625 • 39.375 • 42.1875 • 45|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Xóa sổ trước phản ứng.|
|10 Hiển thị|Biểu tượng Tán Ấn theo tẩy yểm, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là khoản còn lại). Đo <code>min(3,x)*v</code> → S 135.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p28"></a>

## Lặng Thinh · P28

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chú Tu · Nội tại · Đề xuất. K41 · Hồi chuyển trạng thái cục bộ|
|02 Học|[R28](../review/chu.md#p28) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Yểm hết không chi rút 2s hồi F01. v = 2 theo bậc mở.|
|04 Kích hoạt|Hết khế. Kiểm tại sự kiện. x là hồi F01 khi không chi.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 1.5 • 1.625 • 1.75 • 1.875 • 2|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây rút. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Chi dù chỉ một khoản cũng mất.|
|10 Hiển thị|Biểu tượng Lặng Thinh theo hết khế, hiện giây rút thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 4 (x là hồi F01 khi không chi). Đo <code>min(v,x)</code> → S 2.0 giây rút. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p30"></a>

## Thế Nguyện · P30

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Chú Tu · Nội tại · Đề xuất. K23 · Once-per-encounter crisis/death|
|02 Học|[R30](../review/chu.md#p30) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Cạn quỹ mà hai đầu sống cho người gánh khiên 180% công và kháng câm 2s. v = 180 theo bậc mở.|
|04 Kích hoạt|Cạn quỹ. Kiểm tại sự kiện. x là số đầu còn sống.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 135 • 146.25 • 157.5 • 168.75 • 180|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Cạn do chia thật mới kháng câm, không tẩy câm đang có.|
|10 Hiển thị|Biểu tượng Thế Nguyện theo cạn quỹ, hiện % công chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số đầu còn sống). Đo <code>v*(x==2)</code> → S 180.0 % công chắn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|
