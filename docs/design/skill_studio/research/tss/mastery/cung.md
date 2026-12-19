# Cung Tu · 13 nội tại

[Quy tắc chung bắt buộc](README.md) · [Nguồn cơ chế](../../SKILL_KNOWLEDGE_MASTER_INDEX_R19.md) · [Thiết kế trước](../rebuild/cung.md)

<a id="p02"></a>

## Tĩnh Nhãn · P02

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Đề xuất. K188 · Phòng hộ, thần thông và đòn thường có điều kiện chí mạng khác|
|02 Học|[R2 / R12 / R22](../review/cung.md#p02) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|E trúng cùng thân tăng 4/6/8 điểm crit mỗi lượt sau, tối đa ba tầng, đổi thân xóa. v = 4 / 6 / 8 theo bậc mở.|
|04 Kích hoạt|E kế. Kiểm tại sự kiện. x là số lượt trúng cũ cùng thân.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 3 • 3.25 • 3.5 • 3.75 • 4 / T 4 • 4.5 • 5 • 5.5 • 6 / S 6 • 6.5 • 7 • 7.5 • 8|
|07 Chuyên tinh|L50 Lưu một tầng khi chủ hạ đúng đích. L75 Tĩnh Sát bỏ lưu, tầng ba thay thưởng crit bằng xuyên 30% DEF. Tên tách không tích.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là điểm crit. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đổi đích đặt lại trước khi bốc.|
|10 Hiển thị|Biểu tượng Tĩnh Nhãn theo e kế, hiện điểm crit thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 5 (x là số lượt trúng cũ cùng thân). Đo <code>min(x,3)*v</code> → N 12.0 · T 18.0 · S 24.0 điểm crit. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p04"></a>

## Tá Hành · P04

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Đề xuất. K32 · Conditional cooperation|
|02 Học|[R4 / R14 / R24](../review/cung.md#p04) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Qua vùng bạn nhận hệ vùng cho phần phụ 25% công, một lần mỗi 3s. v = 25 / 25 / 25 theo bậc mở.|
|04 Kích hoạt|Qua vùng → Chạm trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là số vùng có hệ khi ngoài hồi.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 18.75 • 20.3125 • 21.875 • 23.4375 • 25 / T 25 • 25 • 25 • 25 • 25 / S 25 • 25 • 25 • 25 • 25|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Lấy vùng đầu, tên tách không sao chép.|
|10 Hiển thị|Biểu tượng Tá Hành theo chạm, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số vùng có hệ khi ngoài hồi). Đo <code>min(1,x)*v</code> → N 25.0 · T 25.0 · S 25.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p07"></a>

## Thính Phong · P07

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Đề xuất. K101 · Đổi né tránh lấy đỡ một phần hoặc đánh đổi crit|
|02 Học|[R7 / R17 / R27](../review/cung.md#p07) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Sau hạ dây tăng 20 điểm né đạn 1s. v = 20 / 20 / 20 theo bậc mở.|
|04 Kích hoạt|Hạ dây → Đạn trong phép thử tối đa 1s từ bước đầu, kể cả biên. x là lượt né hợp lệ.|
|05 Ngẫu nhiên|Bốc một lần mỗi cơ hội. u đều trong [0,1), ngưỡng theo công thức §11.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 15 • 16.25 • 17.5 • 18.75 • 20 / T 20 • 20 • 20 • 20 • 20 / S 20 • 20 • 20 • 20 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lần né thêm ở nền 0. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không dùng nếu đã khóa kéo.|
|10 Hiển thị|Biểu tượng Thính Phong theo đạn, hiện lần né thêm ở nền 0 thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là lượt né hợp lệ). Đo <code>x*(u&lt;v/100)</code> → N 1.0 (191/1000 lần) · T 1.0 (184/1000 lần) · S 1.0 (200/1000 lần) lần né thêm ở nền 0. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p09"></a>

## Cô Tinh · P09

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Đề xuất. K29 · Health-sensitive damage|
|02 Học|[R9 / R19 / R29](../review/cung.md#p09) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Địch cô lập 2s nhận thêm 12/18/24% sát thương E. v = 12 / 18 / 24 theo bậc mở.|
|04 Kích hoạt|E đơn. Kiểm tại sự kiện. x là giây đích cô lập, E lực 200.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 9 • 9.75 • 10.5 • 11.25 • 12 / T 12 • 13.5 • 15 • 16.5 • 18 / S 18 • 19.5 • 21 • 22.5 • 24|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực thêm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Bạn đến trước tiếp xúc phá lẻ.|
|10 Hiển thị|Biểu tượng Cô Tinh theo e đơn, hiện lực thêm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là giây đích cô lập, E lực 200). Đo <code>2*v*(x>=2)</code> → N 24.0 · T 36.0 · S 48.0 lực thêm. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p12"></a>

## Xuyên Diệp · P12

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Đề xuất. K72 · Xuyên kích lưu lực trên đích cho hit sau|
|02 Học|[R12 / R22](../review/cung.md#p12) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Thân thứ hai bị xuyên chịu thêm 65% công. v = 65 / 65 theo bậc mở.|
|04 Kích hoạt|Xuyên. Kiểm tại sự kiện. x là thứ tự thân khác nhau.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 48.75 • 52.8125 • 56.875 • 60.9375 • 65 / S 65 • 65 • 65 • 65 • 65|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không thưởng trên thân đầu.|
|10 Hiển thị|Biểu tượng Xuyên Diệp theo xuyên, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là thứ tự thân khác nhau). Đo <code>v*(x==2)</code> → T 65.0 · S 65.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p14"></a>

## Dấu Chân · P14

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Đề xuất. K07 · Target intent|
|02 Học|[R14 / R24](../review/cung.md#p14) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Rời vòng F13 để lại dấu 2s, phát đầu vào dấu giảm 20 điểm né. v = 20 / 20 theo bậc mở.|
|04 Kích hoạt|Rời F13 → Tên trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là điểm né đang có.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 15 • 16.25 • 17.5 • 18.75 • 20 / S 20 • 20 • 20 • 20 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là điểm né giảm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không hạ né dưới 0.|
|10 Hiển thị|Biểu tượng Dấu Chân theo tên, hiện điểm né giảm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 14 (x là điểm né đang có). Đo <code>min(v,x)</code> → T 14.0 · S 14.0 điểm né giảm. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p16"></a>

## Tàn Vũ · P16

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Đề xuất. K04 · Kill continuation|
|02 Học|[R16 / R26](../review/cung.md#p16) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Tia phụ hạ địch cho E kế tất trúng qua né, vẫn cần đường. v = 1 quyền.|
|04 Kích hoạt|Tia hạ → E trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là đường còn thông.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lần bỏ né. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Tường chặn vẫn mất tên.|
|10 Hiển thị|Biểu tượng Tàn Vũ theo e, hiện lần bỏ né thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là đường còn thông). Đo <code>x</code> → T 1.0 · S 1.0 lần bỏ né. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p18"></a>

## Lùi Dây · P18

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Đề xuất. K35 · Phản chế xen giữa và tiếp tục|
|02 Học|[R18 / R28](../review/cung.md#p18) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Gạt đạn giảm 0,2s kéo F07 kế. v = 0.2 / 0.2 theo bậc mở.|
|04 Kích hoạt|Gạt → Kéo F07 trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là thời gian kéo còn cần.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 0.15 • 0.1625 • 0.175 • 0.1875 • 0.2 / S 0.2 • 0.2 • 0.2 • 0.2 • 0.2|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây rút. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không kéo nhanh tên đang bay.|
|10 Hiển thị|Biểu tượng Lùi Dây theo kéo f07, hiện giây rút thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 0.35 (x là thời gian kéo còn cần). Đo <code>min(x,v)</code> → T 0.2 · S 0.2 giây rút. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p22"></a>

## Địa Nhãn · P22

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Đề xuất. K13 · Range-conditioned behavior|
|02 Học|[R22](../review/cung.md#p22) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đường thông sau đổi chỗ cho phát kế xuyên 25% giáp. v = 25 theo bậc mở.|
|04 Kích hoạt|Thông sau đổi chỗ → Tên trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là DEF còn lại.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 18.75 • 20.3125 • 21.875 • 23.4375 • 25|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là DEF bỏ qua. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Bị chặn lại thì bỏ.|
|10 Hiển thị|Biểu tượng Địa Nhãn theo tên, hiện DEF bỏ qua thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 125 (x là DEF còn lại). Đo <code>x*v/100</code> → S 31.25 DEF bỏ qua. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p24"></a>

## Thiên Trục · P24

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Đề xuất. K27 · Geometry and hit allocation|
|02 Học|[R24](../review/cung.md#p24) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Ba tuyến F20 cùng trúng trả thêm 140% công một lần. v = 140 theo bậc mở.|
|04 Kích hoạt|F20 kết. Kiểm tại sự kiện. x là số tuyến trúng một thân.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 105 • 113.75 • 122.5 • 131.25 • 140|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không cộng ba nạn nhân.|
|10 Hiển thị|Biểu tượng Thiên Trục theo f20 kết, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là số tuyến trúng một thân). Đo <code>v*(x==3)</code> → S 140.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p26"></a>

## Hỏa Vĩ · P26

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Đề xuất. K77 · Hạ địch đang chịu trạng thái tạo nổ|
|02 Học|[R26](../review/cung.md#p26) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Hạ địch đang cháy nổ 90% công bán kính 2, không nối. v = 90 theo bậc mở.|
|04 Kích hoạt|Hạ thân cháy. Kiểm tại sự kiện. x là số thân sống trong 2 ô.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 67.5 • 73.125 • 78.75 • 84.375 • 90|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công tổng. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Nổ hạ tiếp không phát lại.|
|10 Hiển thị|Biểu tượng Hỏa Vĩ theo hạ thân cháy, hiện % công tổng thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 4 (x là số thân sống trong 2 ô). Đo <code>v*x</code> → S 360.0 % công tổng. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p28"></a>

## Tụ Vũ · P28

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Đề xuất. K06 · Focus vs spread|
|02 Học|[R28](../review/cung.md#p28) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Vùng trúng nhiều thân giảm 2s hồi F29, hồi nội tại 8s. v = 2 theo bậc mở.|
|04 Kích hoạt|Vùng chạm. Kiểm tại sự kiện. x là số địch riêng khi F29 còn 5s và ngoài hồi.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 1.5 • 1.625 • 1.75 • 1.875 • 2|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây rút. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không rút vào lần hồi tương lai.|
|10 Hiển thị|Biểu tượng Tụ Vũ theo vùng chạm, hiện giây rút thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số địch riêng khi F29 còn 5s và ngoài hồi). Đo <code>v*(x>=2)</code> → S 2.0 giây rút. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p30"></a>

## Tuyệt Xạ · P30

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Cung Tu · Nội tại · Đề xuất. K13 · Range-conditioned behavior|
|02 Học|[R30](../review/cung.md#p30) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Mỗi ô sau ô thứ ba cộng 8 điểm sát thương crit trên tên chính, tối đa 40. v = 8 theo bậc mở.|
|04 Kích hoạt|Tên chính chí mạng. Kiểm tại sự kiện. x là khoảng cách ô.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 6 • 6.5 • 7 • 7.5 • 8|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là điểm sát thương crit. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Địch áp sát giảm lực.|
|10 Hiển thị|Biểu tượng Tuyệt Xạ theo tên chính chí mạng, hiện điểm sát thương crit thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 9 (x là khoảng cách ô). Đo <code>min(40,v*max(0,x-3))</code> → S 40 điểm sát thương crit. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|
