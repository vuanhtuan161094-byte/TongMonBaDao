# Triệu Hoán · 13 nội tại

[Quy tắc chung bắt buộc](README.md) · [Nguồn cơ chế](../../SKILL_KNOWLEDGE_MASTER_INDEX_R19.md) · [Thiết kế trước](../rebuild/trieu-hoan.md)

<a id="p02"></a>

## Ngửi Dấu · P02

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Đề xuất. K206 · Kế thừa có chọn lọc thuộc tính chủ cho linh thú|
|02 Học|[R2 / R12 / R22](../review/trieu-hoan.md#p02) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Linh thú tăng 12/20/28% lực cắn cơ sở theo liên kết chủ, mất khi đứt liên lạc. v = 12 / 20 / 28 theo bậc mở.|
|04 Kích hoạt|Cắn. Kiểm tại sự kiện. x là lực cơ sở khi còn liên lạc.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 9 • 9.75 • 10.5 • 11.25 • 12 / T 12 • 14 • 16 • 18 • 20 / S 20 • 22 • 24 • 26 • 28|
|07 Chuyên tinh|L50 Kết nối lại tiếp tục đồng hồ cắn ban đầu. L75 Hộ Lang chuyển nửa thưởng cắn sang HP tối đa thú cùng tỷ lệ lúc gọi. Không nhân lại khi đổi vai.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực cắn thêm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không nhân lần hai khi đổi vai.|
|10 Hiển thị|Biểu tượng Ngửi Dấu theo cắn, hiện lực cắn thêm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 170 (x là lực cơ sở khi còn liên lạc). Đo <code>v*x/100</code> → N 20.4 · T 34.0 · S 47.6 lực cắn thêm. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p04"></a>

## Song Liệp · P04

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Đề xuất. K32 · Conditional cooperation|
|02 Học|[R4 / R14 / R24](../review/trieu-hoan.md#p04) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Chủ và thú đánh hai phía trong 1s thêm 55/75/95% công một lần. v = 55 / 75 / 95 theo bậc mở.|
|04 Kích hoạt|Chủ → Thú trong phép thử tối đa 1s từ bước đầu, kể cả biên. x là góc độ trên cùng đích.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 41.25 • 44.6875 • 48.125 • 51.5625 • 55 / T 55 • 60 • 65 • 70 • 75 / S 75 • 80 • 85 • 90 • 95|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Thứ tự ngược cũng hợp lệ, đứng cùng phía không thưởng.|
|10 Hiển thị|Biểu tượng Song Liệp theo thú, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 125 (x là góc độ trên cùng đích). Đo <code>v*(x>=120)</code> → N 55.0 · T 75.0 · S 95.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p07"></a>

## Định Chủ · P07

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Đề xuất. K16 · Shield resource conversion|
|02 Học|[R7 / R17 / R27](../review/trieu-hoan.md#p07) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Con đầu về che chủ 100% công 2s. v = 100 / 100 / 100 theo bậc mở.|
|04 Kích hoạt|Về đầu. Kiểm tại sự kiện. x là số con về cùng nhịp trong 2 ô.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 75 • 81.25 • 87.5 • 93.75 • 100 / T 100 • 100 • 100 • 100 • 100 / S 100 • 100 • 100 • 100 • 100|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Chỉ ghi con về trước.|
|10 Hiển thị|Biểu tượng Định Chủ theo về đầu, hiện % công chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số con về cùng nhịp trong 2 ô). Đo <code>min(1,x)*v</code> → N 100.0 · T 100.0 · S 100.0 % công chắn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p09"></a>

## Hợp Âm · P09

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Đề xuất. K01 · Multi-strike tempo|
|02 Học|[R9 / R19 / R29](../review/trieu-hoan.md#p09) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Kiếm rồi E cùng thân trong 0,6s tăng 20 điểm crit cho E đó. v = 20 / 20 / 20 theo bậc mở.|
|04 Kích hoạt|Kiếm → E trong phép thử tối đa 0.6s từ bước đầu, kể cả biên. x là cùng đích thật.|
|05 Ngẫu nhiên|Bốc một lần mỗi cơ hội. u đều trong [0,1), ngưỡng theo công thức §11.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 15 • 16.25 • 17.5 • 18.75 • 20 / T 20 • 20 • 20 • 20 • 20 / S 20 • 20 • 20 • 20 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lượt crit thêm ở nền 0. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|E trước không nhận.|
|10 Hiển thị|Biểu tượng Hợp Âm theo e, hiện lượt crit thêm ở nền 0 thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là cùng đích thật). Đo <code>x*(u&lt;v/100)</code> → N 1.0 (190/1000 lần) · T 1.0 (178/1000 lần) · S 1.0 (180/1000 lần) lượt crit thêm ở nền 0. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p12"></a>

## Dư Kiếm · P12

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Đề xuất. K14 · Defense-triggered retaliation|
|02 Học|[R12 / R22](../review/trieu-hoan.md#p12) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Gạt thật khiến E kế lên nguồn thêm 80% công. v = 80 / 80 theo bậc mở.|
|04 Kích hoạt|Gạt → E trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là đích đúng nguồn.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 60 • 65 • 70 • 75 • 80 / S 80 • 80 • 80 • 80 • 80|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Gạt hụt không nhận.|
|10 Hiển thị|Biểu tượng Dư Kiếm theo e, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là đích đúng nguồn). Đo <code>x*v</code> → T 80.0 · S 80.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p14"></a>

## Cơ Quan · P14

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Đề xuất. K15 · Finite typed blocks|
|02 Học|[R14 / R24](../review/trieu-hoan.md#p14) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Quỹ hộ pháp dưới nửa giảm 20% hao cú kế một lần. v = 20 / 20 theo bậc mở.|
|04 Kích hoạt|Dưới nửa → Đỡ trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là hao gốc trong quỹ còn lại.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 15 • 16.25 • 17.5 • 18.75 • 20 / S 20 • 20 • 20 • 20 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là quỹ tiết kiệm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Chỉ lần đầu mỗi đời hộ pháp.|
|10 Hiển thị|Biểu tượng Cơ Quan theo đỡ, hiện quỹ tiết kiệm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 150 (x là hao gốc trong quỹ còn lại). Đo <code>x*v/100</code> → T 30.0 · S 30.0 quỹ tiết kiệm. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p16"></a>

## Tái Hợp · P16

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Đề xuất. K28 · Summon lifecycle|
|02 Học|[R16 / R26](../review/trieu-hoan.md#p16) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Tự về sau đứt liên lạc hồi 20% HP thú một lần mỗi đời. v = 20 / 20 theo bậc mở.|
|04 Kích hoạt|Tự về. Kiểm tại sự kiện. x là HP tối đa thú thiếu 350 chưa hồi đời này.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 15 • 16.25 • 17.5 • 18.75 • 20 / S 20 • 20 • 20 • 20 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là HP hồi. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Gọi lại chủ động không được tính.|
|10 Hiển thị|Biểu tượng Tái Hợp theo tự về, hiện HP hồi thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2000 (x là HP tối đa thú thiếu 350 chưa hồi đời này). Đo <code>min(350,v*x/100)</code> → T 350 · S 350 HP hồi. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p18"></a>

## Dẫn Bầy · P18

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Đề xuất. K04 · Kill continuation|
|02 Học|[R18 / R28](../review/trieu-hoan.md#p18) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Thú góp hạ địch chuyển dấu sang thân gần giữ hạn. v = 1 quyền.|
|04 Kích hoạt|Góp hạ. Kiểm tại sự kiện. x là giây còn của dấu khi có đích trong 2 ô.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây chuyển. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không làm mới hạn khi hạ tiếp.|
|10 Hiển thị|Biểu tượng Dẫn Bầy theo góp hạ, hiện giây chuyển thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1.7 (x là giây còn của dấu khi có đích trong 2 ô). Đo <code>x</code> → T 1.7 · S 1.7 giây chuyển. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p22"></a>

## Hộ Ấn · P22

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Đề xuất. K16 · Shield resource conversion|
|02 Học|[R22](../review/trieu-hoan.md#p22) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Vỡ khiên F05 che chủ 120% công 1,5s. v = 120 theo bậc mở.|
|04 Kích hoạt|Vỡ F05. Kiểm tại sự kiện. x là con ở trong 3 ô khi bị đánh vỡ.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 90 • 97.5 • 105 • 112.5 • 120|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Hết hạn không kích.|
|10 Hiển thị|Biểu tượng Hộ Ấn theo vỡ f05, hiện % công chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là con ở trong 3 ô khi bị đánh vỡ). Đo <code>x*v</code> → S 120.0 % công chắn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p24"></a>

## Thú Tâm · P24

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Đề xuất. K07 · Target intent|
|02 Học|[R24](../review/trieu-hoan.md#p24) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Thú cắn kẻ nhắm chủ tăng 25% lực cắn. v = 25 theo bậc mở.|
|04 Kích hoạt|Cắn kẻ nhắm chủ. Kiểm tại sự kiện. x là lực cắn nền.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 18.75 • 20.3125 • 21.875 • 23.4375 • 25|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực cắn thêm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Cộng trên nền cùng P02, đổi đích mất.|
|10 Hiển thị|Biểu tượng Thú Tâm theo cắn kẻ nhắm chủ, hiện lực cắn thêm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 200 (x là lực cắn nền). Đo <code>x*v/100</code> → S 50.0 lực cắn thêm. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p26"></a>

## Hồi Linh · P26

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Đề xuất. K31 · Death and recall command|
|02 Học|[R26](../review/trieu-hoan.md#p26) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Kiếm hết tuổi sau khi trúng hồi chủ 145% công, hợp nhất không tính. v = 145 theo bậc mở.|
|04 Kích hoạt|Kiếm hết tuổi. Kiểm tại sự kiện. x là HP chủ thiếu theo % công sau kiếm trúng.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 108.75 • 117.812 • 126.875 • 135.938 • 145|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công hồi. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Thu vào F20 không tính.|
|10 Hiển thị|Biểu tượng Hồi Linh theo kiếm hết tuổi, hiện % công hồi thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 130 (x là HP chủ thiếu theo % công sau kiếm trúng). Đo <code>min(v,x)</code> → S 130.0 % công hồi. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p28"></a>

## Cự Môn · P28

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Đề xuất. K22 · Ally link and role support|
|02 Học|[R28](../review/trieu-hoan.md#p28) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hộ pháp che hai bạn trong 2s hồi 15% HP thân, không nạp quỹ. v = 15 theo bậc mở.|
|04 Kích hoạt|Che → Che trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là bạn khác nhau khi hộ pháp có 2000 HP tối đa thiếu 500.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 11.25 • 12.1875 • 13.125 • 14.0625 • 15|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là HP hồi. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Hồi thân không tăng quỹ.|
|10 Hiển thị|Biểu tượng Cự Môn theo che, hiện HP hồi thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là bạn khác nhau khi hộ pháp có 2000 HP tối đa thiếu 500). Đo <code>20*v*(x>=2)</code> → S 300.0 HP hồi. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p30"></a>

## Vạn Linh Đồng Quy · P30

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Triệu Hoán · Nội tại · Đề xuất. K32 · Conditional cooperation|
|02 Học|[R30](../review/trieu-hoan.md#p30) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Thú và kiếm cùng trúng trong 2s khi hộ pháp sống thêm 185% công vào E kế, xóa bộ. v = 185 theo bậc mở.|
|04 Kích hoạt|Thú → Kiếm trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là bộ đúng thân khi hộ pháp còn sống.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 138.75 • 150.312 • 161.875 • 173.438 • 185|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công cho E kế. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Cho phép thứ tự ngược, xóa bộ khi tiêu, không thêm lượt thú.|
|10 Hiển thị|Biểu tượng Vạn Linh Đồng Quy theo kiếm, hiện % công cho E kế thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là bộ đúng thân khi hộ pháp còn sống). Đo <code>x*v</code> → S 185.0 % công cho E kế. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|
