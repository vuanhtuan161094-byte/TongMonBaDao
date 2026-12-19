# Trận Tu · 13 nội tại

[Quy tắc chung bắt buộc](README.md) · [Nguồn cơ chế](../../SKILL_KNOWLEDGE_MASTER_INDEX_R19.md) · [Thiết kế trước](../rebuild/tran.md)

<a id="p02"></a>

## Địa Lợi · P02

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Đề xuất. K93 · Hào quang tương hỗ theo ally hiện diện|
|02 Học|[R2 / R12 / R22](../review/tran.md#p02) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Khi có mắt, chủ và bạn trong 3 ô quanh mắt tăng 6/10/14% công, chỉ nhận nguồn mạnh nhất. v = 6 / 10 / 14 theo bậc mở.|
|04 Kích hoạt|Đứng gần mắt. Kiểm tại sự kiện. x là công nền người trong 3 ô.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 4.5 • 4.875 • 5.25 • 5.625 • 6 / T 6 • 7 • 8 • 9 • 10 / S 10 • 11 • 12 • 13 • 14|
|07 Chuyên tinh|L50 Chuyển mắt trong vùng chồng không làm gián đoạn hào quang. L75 Hộ Sơn đổi tăng công thành giảm sát thương trực tiếp bằng nửa mức tăng công. Mất mắt cuối thì mất ngay trừ P30.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là công tăng. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Nhiều mắt lấy mạnh nhất, rời mắt cuối mất.|
|10 Hiển thị|Biểu tượng Địa Lợi theo đứng gần mắt, hiện công tăng thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 250 (x là công nền người trong 3 ô). Đo <code>x*v/100</code> → N 15.0 · T 25.0 · S 35.0 công tăng. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p04"></a>

## Lưu Đồ · P04

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Đề xuất. K24 · Formation interaction|
|02 Học|[R4 / R14 / R24](../review/tran.md#p04) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đặt đúng điểm E tăng 1s tuổi mắt một lần. v = 1 quyền.|
|04 Kích hoạt|E → Đặt mắt trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là lần đặt trong nửa ô đúng điểm.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây thêm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Dời lại không gia hạn.|
|10 Hiển thị|Biểu tượng Lưu Đồ theo đặt mắt, hiện giây thêm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là lần đặt trong nửa ô đúng điểm). Đo <code>min(x,1)</code> → N 1.0 · T 1.0 · S 1.0 giây thêm. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p07"></a>

## Hồi Cục · P07

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Đề xuất. K16 · Shield resource conversion|
|02 Học|[R7 / R17 / R27](../review/tran.md#p07) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Mắt bị phá khi kín che chủ 110% công 2s. v = 110 / 110 / 110 theo bậc mở.|
|04 Kích hoạt|Phá mắt. Kiểm tại sự kiện. x là miền kín ngay trước phá.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 82.5 • 89.375 • 96.25 • 103.125 • 110 / T 110 • 110 • 110 • 110 • 110 / S 110 • 110 • 110 • 110 • 110|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Tự thu F05 không cấp.|
|10 Hiển thị|Biểu tượng Hồi Cục theo phá mắt, hiện % công chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là miền kín ngay trước phá). Đo <code>v*x</code> → N 110.0 · T 110.0 · S 110.0 % công chắn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p09"></a>

## Định Biên · P09

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Đề xuất. K18 · Persistent area|
|02 Học|[R9 / R19 / R29](../review/tran.md#p09) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Địch đứng trong miền giảm 10/15/20% tốc đánh, ra ngoài mất ngay. v = 10 / 15 / 20 theo bậc mở.|
|04 Kích hoạt|Trong miền. Kiểm tại sự kiện. x là tốc đánh địch trước giảm.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 7.5 • 8.125 • 8.75 • 9.375 • 10 / T 10 • 11.25 • 12.5 • 13.75 • 15 / S 15 • 16.25 • 17.5 • 18.75 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là đòn mỗi giây giảm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Phá đỉnh gỡ giảm tốc.|
|10 Hiển thị|Biểu tượng Định Biên theo trong miền, hiện đòn mỗi giây giảm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là tốc đánh địch trước giảm). Đo <code>v*x/100</code> → N 0.2 · T 0.3 · S 0.4 đòn mỗi giây giảm. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p12"></a>

## Thiên Cơ · P12

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Đề xuất. K72 · Xuyên kích lưu lực trên đích cho hit sau|
|02 Học|[R12 / R22](../review/tran.md#p12) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Cạnh vừa nối có địch cho F07 xuyên 30% giáp. v = 30 / 30 theo bậc mở.|
|04 Kích hoạt|Nối → F07 trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là DEF địch trên cạnh vừa nối.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 22.5 • 24.375 • 26.25 • 28.125 • 30 / S 30 • 30 • 30 • 30 • 30|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là DEF bỏ qua. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không chuyển thưởng sang cạnh khác.|
|10 Hiển thị|Biểu tượng Thiên Cơ theo f07, hiện DEF bỏ qua thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 240 (x là DEF địch trên cạnh vừa nối). Đo <code>v*x/100</code> → T 72.0 · S 72.0 DEF bỏ qua. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p14"></a>

## Huyền Môn · P14

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Đề xuất. K20 · Typed control, cleanse, trade|
|02 Học|[R14 / R24](../review/tran.md#p14) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Địch đi ngược chiều tuyến bị chậm 20% trong 1s, mỗi thân một lần. v = 20 / 20 theo bậc mở.|
|04 Kích hoạt|Vượt nghịch. Kiểm tại sự kiện. x là tốc chạy trước chậm.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 15 • 16.25 • 17.5 • 18.75 • 20 / S 20 • 20 • 20 • 20 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là ô mỗi giây giảm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Ép đẩy không coi là tự vượt.|
|10 Hiển thị|Biểu tượng Huyền Môn theo vượt nghịch, hiện ô mỗi giây giảm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 5 (x là tốc chạy trước chậm). Đo <code>v*x/100</code> → T 1.0 · S 1.0 ô mỗi giây giảm. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p16"></a>

## Hữu Ích · P16

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Đề xuất. K30 · Heal/overheal transformation|
|02 Học|[R16 / R26](../review/tran.md#p16) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hồi thật cho lần tích mắt kế thêm 40% công. v = 40 / 40 theo bậc mở.|
|04 Kích hoạt|Hồi thật → Tích trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là chỗ trống theo % công.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 30 • 32.5 • 35 • 37.5 • 40 / S 40 • 40 • 40 • 40 • 40|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công nạp. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Hồi thừa không nạp.|
|10 Hiển thị|Biểu tượng Hữu Ích theo tích, hiện % công nạp thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 28 (x là chỗ trống theo % công). Đo <code>min(x,v)</code> → T 28.0 · S 28.0 % công nạp. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p18"></a>

## Mộc Tủy · P18

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Đề xuất. K09 · Transferable marks/links|
|02 Học|[R18 / R28](../review/tran.md#p18) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Mắt thu vỡ chuyển nửa dư sang mắt còn nối. v = 50 / 50 theo bậc mở.|
|04 Kích hoạt|Mắt vỡ. Kiểm tại sự kiện. x là dư khi mắt kề còn chỗ 80.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 37.5 • 40.625 • 43.75 • 46.875 • 50 / S 50 • 50 • 50 • 50 • 50|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là quỹ chuyển. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Mất đường nối trước vỡ thì không chuyển.|
|10 Hiển thị|Biểu tượng Mộc Tủy theo mắt vỡ, hiện quỹ chuyển thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 180 (x là dư khi mắt kề còn chỗ 80). Đo <code>min(80,x*v/100)</code> → T 80 · S 80 quỹ chuyển. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p22"></a>

## Cân Bằng · P22

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Đề xuất. K15 · Finite typed blocks|
|02 Học|[R22](../review/tran.md#p22) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Mắt được nạp đầy giảm 25% đòn kế trong 2s. v = 25 theo bậc mở.|
|04 Kích hoạt|Đầy mắt → Trúng trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là lực đòn đầu.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 18.75 • 20.3125 • 21.875 • 23.4375 • 25|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực giảm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Nạp thiếu không kích.|
|10 Hiển thị|Biểu tượng Cân Bằng theo trúng, hiện lực giảm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 240 (x là lực đòn đầu). Đo <code>x*v/100</code> → S 60.0 lực giảm. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p24"></a>

## Bế Trận · P24

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Đề xuất. K24 · Formation interaction|
|02 Học|[R24](../review/tran.md#p24) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Kín 3s cho F10 thêm 80% công ở cạnh cuối nếu còn ba mắt trước thu. v = 80 theo bậc mở.|
|04 Kích hoạt|Khép → F10 trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là mắt sống ngay trước thu sau đủ 3s kín.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 60 • 65 • 70 • 75 • 80|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Mất cạnh cuối không trả thưởng.|
|10 Hiển thị|Biểu tượng Bế Trận theo f10, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là mắt sống ngay trước thu sau đủ 3s kín). Đo <code>v*(x==3)</code> → S 80.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p26"></a>

## Tam Tài · P26

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Đề xuất. K22 · Ally link and role support|
|02 Học|[R26](../review/tran.md#p26) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hồi thật ba người cùng đợt cho người yếu nhất khiên 150% công. v = 150 theo bậc mở.|
|04 Kích hoạt|Hồi diện. Kiểm tại sự kiện. x là người thực tăng máu cùng đợt.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 112.5 • 121.875 • 131.25 • 140.625 • 150|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn 2s. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Chọn người yếu nhất sau hồi.|
|10 Hiển thị|Biểu tượng Tam Tài theo hồi diện, hiện % công chắn 2s thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là người thực tăng máu cùng đợt). Đo <code>v*(x>=3)</code> → S 150.0 % công chắn 2s. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p28"></a>

## Ngược Dòng · P28

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Đề xuất. K18 · Persistent area|
|02 Học|[R28](../review/tran.md#p28) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Vào lại từ cạnh khác trong 2s chịu 120% công một lần. v = 120 theo bậc mở.|
|04 Kích hoạt|Rời → Vào trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là số cạnh khác nhau.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 90 • 97.5 • 105 • 112.5 • 120|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Dời mắt qua thân đứng yên không tính.|
|10 Hiển thị|Biểu tượng Ngược Dòng theo vào, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số cạnh khác nhau). Đo <code>v*(x==2)</code> → S 120.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p30"></a>

## Nhãn Tâm · P30

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Trận Tu · Nội tại · Đề xuất. K276 · Hào quang duy trì có thể đổi thành một thức kết thúc|
|02 Học|[R30](../review/tran.md#p30) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Khi thu đủ ba mắt duy trì hào quang quanh chủ 3s, không cộng với mắt mới. v = 1 quyền.|
|04 Kích hoạt|Thu miền. Kiểm tại sự kiện. x là mắt thu đủ từ một miền.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây giữ hào quang. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Trong 3 ô chủ, không chồng mắt mới.|
|10 Hiển thị|Biểu tượng Nhãn Tâm theo thu miền, hiện giây giữ hào quang thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là mắt thu đủ từ một miền). Đo <code>3*(x==3)</code> → S 3 giây giữ hào quang. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|
