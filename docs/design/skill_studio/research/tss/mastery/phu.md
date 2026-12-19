# Phù Tu · 13 nội tại

[Quy tắc chung bắt buộc](README.md) · [Nguồn cơ chế](../../SKILL_KNOWLEDGE_MASTER_INDEX_R19.md) · [Thiết kế trước](../rebuild/phu.md)

<a id="p02"></a>

## Thu Tro · P02

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Phù Tu · Nội tại · Đề xuất. K05 · Post-cast attack transformation|
|02 Học|[R2 / R12 / R22](../review/phu.md#p02) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|F01 hoặc F07 gốc trúng có 20/35/50% in bóng gây 60% lực chính sau 0,3s, không sinh giấy hay nối. v = 20 / 35 / 50 theo bậc mở.|
|04 Kích hoạt|F01 gốc → In bóng trong phép thử tối đa 0.3s từ bước đầu, kể cả biên. x là lực chính trúng.|
|05 Ngẫu nhiên|Bốc một lần mỗi cơ hội. u đều trong [0,1), ngưỡng theo công thức §11.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 15 • 16.25 • 17.5 • 18.75 • 20 / T 20 • 23.75 • 27.5 • 31.25 • 35 / S 35 • 38.75 • 42.5 • 46.25 • 50|
|07 Chuyên tinh|L50 Lá bóng giữ đúng hệ lúc in. L75 Liên Ấn giảm lực mỗi bóng còn 35%, mỗi bóng lại xét nửa xác suất gốc để nối, chỉ hẹn một nhịp sau 0,3s. Không tự sinh giấy hay P30, mất đích dừng.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực bóng. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|F07 cùng quyền, bóng không tự in mặc định.|
|10 Hiển thị|Biểu tượng Thu Tro theo in bóng, hiện lực bóng thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 250 (x là lực chính trúng). Đo <code>0.6*x*(u&lt;v/100)</code> → N 150.0 (195/1000 lần) · T 150.0 (363/1000 lần) · S 150.0 (497/1000 lần) lực bóng. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p04"></a>

## Khô Mực · P04

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Phù Tu · Nội tại · Đề xuất. K26 · Resource/cadence interaction|
|02 Học|[R4 / R14 / R24](../review/phu.md#p04) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hết giấy E kế thêm 55/75/95% công. v = 55 / 75 / 95 theo bậc mở.|
|04 Kích hoạt|Hết giấy → E trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là lần hết thật.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 41.25 • 44.6875 • 48.125 • 51.5625 • 55 / T 55 • 60 • 65 • 70 • 75 / S 75 • 80 • 85 • 90 • 95|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không xả lá hộ cuối nếu sắp bị khóa.|
|10 Hiển thị|Biểu tượng Khô Mực theo e, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là lần hết thật). Đo <code>v*x</code> → N 55.0 · T 75.0 · S 95.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p07"></a>

## Mặc Giáp · P07

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Phù Tu · Nội tại · Đề xuất. K16 · Shield resource conversion|
|02 Học|[R7 / R17 / R27](../review/phu.md#p07) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Chặn dị trạng cho khiên 100% công 2s. v = 100 / 100 / 100 theo bậc mở.|
|04 Kích hoạt|Chặn dị trạng. Kiểm tại sự kiện. x là lượt cản thật.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 75 • 81.25 • 87.5 • 93.75 • 100 / T 100 • 100 • 100 • 100 • 100 / S 100 • 100 • 100 • 100 • 100|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đã miễn từ nguồn khác không kích.|
|10 Hiển thị|Biểu tượng Mặc Giáp theo chặn dị trạng, hiện % công chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là lượt cản thật). Đo <code>x*v</code> → N 100.0 · T 100.0 · S 100.0 % công chắn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p09"></a>

## Tinh Bút · P09

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Phù Tu · Nội tại · Đề xuất. K06 · Focus vs spread|
|02 Học|[R9 / R19 / R29](../review/phu.md#p09) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Nổ một thân tăng 15/22/30% sát thương trực tiếp. v = 15 / 22 / 30 theo bậc mở.|
|04 Kích hoạt|Nổ. Kiểm tại sự kiện. x là số thân khi lực gốc 200.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 11.25 • 12.1875 • 13.125 • 14.0625 • 15 / T 15 • 16.75 • 18.5 • 20.25 • 22 / S 22 • 24 • 26 • 28 • 30|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực thêm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Tính lại số thân lúc nổ.|
|10 Hiển thị|Biểu tượng Tinh Bút theo nổ, hiện lực thêm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là số thân khi lực gốc 200). Đo <code>2*v*(x==1)</code> → N 30.0 · T 44.0 · S 60.0 lực thêm. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p12"></a>

## Dư Điện · P12

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Phù Tu · Nội tại · Đề xuất. K42 · Trì hoãn quyết toán sát thương|
|02 Học|[R12 / R22](../review/phu.md#p12) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đứt tuyến lúc tụ giữ 90% công cho lần nối thành công trong 5s. v = 90 / 90 theo bậc mở.|
|04 Kích hoạt|Đứt → Nối trong phép thử tối đa 5s từ bước đầu, kể cả biên. x là số tuyến cứu hợp lệ.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 67.5 • 73.125 • 78.75 • 84.375 • 90 / S 90 • 90 • 90 • 90 • 90|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đứt lần hai không cộng dự trữ.|
|10 Hiển thị|Biểu tượng Dư Điện theo nối, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là số tuyến cứu hợp lệ). Đo <code>min(x,1)*v</code> → T 90.0 · S 90.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p14"></a>

## Liền Nét · P14

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Phù Tu · Nội tại · Đề xuất. K34 · Luân chuyển thức pháp|
|02 Học|[R14 / R24](../review/phu.md#p14) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hai lá khác hệ trong 2s kéo lá đầu thêm 1s một lần. v = 1 quyền.|
|04 Kích hoạt|Đặt → Đặt trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là số hệ khác nhau.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây kéo. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Lá trước đã mất không gọi lại.|
|10 Hiển thị|Biểu tượng Liền Nét theo đặt, hiện giây kéo thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số hệ khác nhau). Đo <code>v*(x==2)</code> → T 1.0 · S 1.0 giây kéo. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p16"></a>

## Quy Sách · P16

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Phù Tu · Nội tại · Đề xuất. K12 · Physical movement skill|
|02 Học|[R16 / R26](../review/phu.md#p16) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Về đúng mốc giảm 2s hồi Hộ Phù. v = 2 / 2 theo bậc mở.|
|04 Kích hoạt|Quy Chỉ về. Kiểm tại sự kiện. x là hồi Hộ Phù còn lại.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 1.5 • 1.625 • 1.75 • 1.875 • 2 / S 2 • 2 • 2 • 2 • 2|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây rút. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Bị ngắt giữa đường mất.|
|10 Hiển thị|Biểu tượng Quy Sách theo quy chỉ về, hiện giây rút thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1.5 (x là hồi Hộ Phù còn lại). Đo <code>min(v,x)</code> → T 1.5 · S 1.5 giây rút. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p18"></a>

## Liên Hỏa · P18

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Phù Tu · Nội tại · Đề xuất. K10 · Debuff creation and conversion|
|02 Học|[R18 / R28](../review/phu.md#p18) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hai lá khác nhau chạm trong 1s gây thêm 135% công một lần. v = 135 / 135 theo bậc mở.|
|04 Kích hoạt|Lá → Lá trong phép thử tối đa 1s từ bước đầu, kể cả biên. x là số lá gốc khác nhau cùng đích.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 101.25 • 109.688 • 118.125 • 126.562 • 135 / S 135 • 135 • 135 • 135 • 135|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không dùng lá sao.|
|10 Hiển thị|Biểu tượng Liên Hỏa theo lá, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số lá gốc khác nhau cùng đích). Đo <code>v*(x>=2)</code> → T 135.0 · S 135.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p22"></a>

## Hoàn Chỉ · P22

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Phù Tu · Nội tại · Đề xuất. K26 · Resource/cadence interaction|
|02 Học|[R22](../review/phu.md#p22) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Lá cấm hết không ghi niệm hoàn một giấy nếu còn chỗ. v = 1 quyền.|
|04 Kích hoạt|Cấm hết. Kiểm tại sự kiện. x là ô giấy trống khi chưa ghi niệm.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giấy hoàn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không hoàn do tẩy.|
|10 Hiển thị|Biểu tượng Hoàn Chỉ theo cấm hết, hiện giấy hoàn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là ô giấy trống khi chưa ghi niệm). Đo <code>min(1,x)</code> → S 1 giấy hoàn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p24"></a>

## Bắc Cầu · P24

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Phù Tu · Nội tại · Đề xuất. K27 · Geometry and hit allocation|
|02 Học|[R24](../review/phu.md#p24) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hai đầu rời nhau lúc tụ cho thêm 1 ô nối F11, không tăng tầm đặt. v = 1 quyền.|
|04 Kích hoạt|F11 nhả. Kiểm tại sự kiện. x là số đầu rời nhau trong lúc tụ.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là ô nối. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không tăng tầm đặt cực đầu.|
|10 Hiển thị|Biểu tượng Bắc Cầu theo f11 nhả, hiện ô nối thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số đầu rời nhau trong lúc tụ). Đo <code>v*(x==2)</code> → S 1.0 ô nối. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p26"></a>

## Tĩnh Chú · P26

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Phù Tu · Nội tại · Đề xuất. K35 · Phản chế xen giữa và tiếp tục|
|02 Học|[R26](../review/phu.md#p26) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|F15 ngắt thật cho E kế lên nguồn bỏ 50% DEF. v = 50 theo bậc mở.|
|04 Kích hoạt|F15 ngắt → E trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là DEF còn của đúng đích.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 37.5 • 40.625 • 43.75 • 46.875 • 50|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là DEF bỏ qua. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đã nhả không tính ngắt.|
|10 Hiển thị|Biểu tượng Tĩnh Chú theo e, hiện DEF bỏ qua thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 160 (x là DEF còn của đúng đích). Đo <code>x*v/100</code> → S 80.0 DEF bỏ qua. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p28"></a>

## Hồi Văn · P28

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Phù Tu · Nội tại · Đề xuất. K41 · Hồi chuyển trạng thái cục bộ|
|02 Học|[R28](../review/phu.md#p28) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Tẩy lá cuối rút 1s hồi giấy nếu đang hết. v = 1 quyền.|
|04 Kích hoạt|Tẩy cuối. Kiểm tại sự kiện. x là hồi giấy còn khi hết.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây rút. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không khởi động hồi mới.|
|10 Hiển thị|Biểu tượng Hồi Văn theo tẩy cuối, hiện giây rút thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 0.6 (x là hồi giấy còn khi hết). Đo <code>min(1,x)</code> → S 0.6 giây rút. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p30"></a>

## Phù Tâm · P30

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Phù Tu · Nội tại · Đề xuất. K22 · Ally link and role support|
|02 Học|[R30](../review/phu.md#p30) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Dùng ba loại lá trong 6s mở một lần in bóng chắc chắn thay lần bốc P02, tiêu bộ. v = 1 quyền.|
|04 Kích hoạt|Lá A → Lá B → Lá C trong phép thử tối đa 6s từ bước đầu, kể cả biên. x là loại lá khác nhau trước F01 lực 250.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực bóng chắc chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Thay lần bốc P02, không cộng hai bóng.|
|10 Hiển thị|Biểu tượng Phù Tâm theo lá c, hiện lực bóng chắc chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là loại lá khác nhau trước F01 lực 250). Đo <code>150*(x==3)</code> → S 150 lực bóng chắc chắn. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|
