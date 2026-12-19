# Độc Tu · 13 nội tại

[Quy tắc chung bắt buộc](README.md) · [Nguồn cơ chế](../../SKILL_KNOWLEDGE_MASTER_INDEX_R19.md) · [Thiết kế trước](../rebuild/doc.md)

<a id="p02"></a>

## Đọc Mạch · P02

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Độc Tu · Nội tại · Đề xuất. K78 · Mạnh lần gieo độc đầu hoặc nhiều độc độc lập|
|02 Học|[R2 / R12 / R22](../review/doc.md#p02) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|E chạm thêm độc bằng 0,6/1/1,4% HP tối đa đích sau 1s, tối đa 65% công, không crit. v = 0.6 / 1 / 1.4 theo bậc mở.|
|04 Kích hoạt|E → Kỳ độc trong phép thử tối đa 1s từ bước đầu, kể cả biên. x là HP tối đa đích khi công chủ 100.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 0.45 • 0.4875 • 0.525 • 0.5625 • 0.6 / T 0.6 • 0.7 • 0.8 • 0.9 • 1 / S 1 • 1.1 • 1.2 • 1.3 • 1.4|
|07 Chuyên tinh|L50 Ở trần độc giữ lịch kỳ cũ thay đặt lại. L75 Tủy Độc giảm nửa tỷ lệ theo HP, tăng trần từ 65 lên 95% công. Đánh Boss không bỏ trần.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực độc. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Gặp Boss giữ trần, tẩy trước kỳ thì mất.|
|10 Hiển thị|Biểu tượng Đọc Mạch theo kỳ độc, hiện lực độc thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 12000 (x là HP tối đa đích khi công chủ 100). Đo <code>min(65,x*v/100)</code> → N 65 · T 65 · S 65 lực độc. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p04"></a>

## Ủ Men · P04

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Độc Tu · Nội tại · Đề xuất. K76 · Đòn đánh làm mạnh độc/DoT đang tồn tại|
|02 Học|[R4 / R14 / R24](../review/doc.md#p04) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Cổ trên mẫu đủ 1s tăng lực kỳ cuối 30/45/60%. v = 30 / 45 / 60 theo bậc mở.|
|04 Kích hoạt|Mẫu đủ → Cổ cuối trong phép thử tối đa 4s từ bước đầu, kể cả biên. x là lực kỳ cuối chưa thưởng.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 22.5 • 24.375 • 26.25 • 28.125 • 30 / T 30 • 33.75 • 37.5 • 41.25 • 45 / S 45 • 48.75 • 52.5 • 56.25 • 60|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực tăng. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Thu sớm không thưởng.|
|10 Hiển thị|Biểu tượng Ủ Men theo cổ cuối, hiện lực tăng thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 90 (x là lực kỳ cuối chưa thưởng). Đo <code>x*v/100</code> → N 27.0 · T 40.5 · S 54.0 lực tăng. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p07"></a>

## Thanh Lộ · P07

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Độc Tu · Nội tại · Đề xuất. K20 · Typed control, cleanse, trade|
|02 Học|[R7 / R17 / R27](../review/doc.md#p07) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Tự tẩy dưới 40% HP hồi 5% HP tối đa, hồi 8s. v = 5 / 5 / 5 theo bậc mở.|
|04 Kích hoạt|Tự tẩy. Kiểm tại sự kiện. x là HP tối đa khi dưới 40% ngoài hồi.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 3.75 • 4.0625 • 4.375 • 4.6875 • 5 / T 5 • 5 • 5 • 5 • 5 / S 5 • 5 • 5 • 5 • 5|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là HP hồi. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không dùng lúc đã sạch.|
|10 Hiển thị|Biểu tượng Thanh Lộ theo tự tẩy, hiện HP hồi thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 6000 (x là HP tối đa khi dưới 40% ngoài hồi). Đo <code>x*v/100</code> → N 300.0 · T 300.0 · S 300.0 HP hồi. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p09"></a>

## Di Chủ · P09

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Độc Tu · Nội tại · Đề xuất. K09 · Transferable marks/links|
|02 Học|[R11 / R21](../review/doc.md#p09) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Chết khi cổ non chuyển 60% dư sang đích gần một lần. v = 60 / 60 theo bậc mở.|
|04 Kích hoạt|Chết non. Kiểm tại sự kiện. x là dư cổ có đích trong 3 ô.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 45 • 48.75 • 52.5 • 56.25 • 60 / S 60 • 60 • 60 • 60 • 60|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực chuyển. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Mầm chuyển không nhảy tiếp.|
|10 Hiển thị|Biểu tượng Di Chủ theo chết non, hiện lực chuyển thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 170 (x là dư cổ có đích trong 3 ô). Đo <code>x*v/100</code> → T 102.0 · S 102.0 lực chuyển. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p12"></a>

## Bảo Dược · P12

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Độc Tu · Nội tại · Đề xuất. K340 · Độc hoặc chú phát tác theo đòn đánh nhưng vẫn thuộc nhóm sát thương theo thời gian|
|02 Học|[R12 / R22](../review/doc.md#p12) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đang có vết giảm hồi nhận 20% đến khi F11 tiêu vết. v = 20 / 20 theo bậc mở.|
|04 Kích hoạt|Hồi trên vết. Kiểm tại sự kiện. x là lượng hồi trước giảm.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 15 • 16.25 • 17.5 • 18.75 • 20 / S 20 • 20 • 20 • 20 • 20|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là HP ngăn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|F11 tiêu vết thì hết cấm hồi phần này.|
|10 Hiển thị|Biểu tượng Bảo Dược theo hồi trên vết, hiện HP ngăn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 500 (x là lượng hồi trước giảm). Đo <code>x*v/100</code> → T 100.0 · S 100.0 HP ngăn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p14"></a>

## Tiên Giải · P14

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Độc Tu · Nội tại · Đề xuất. K15 · Finite typed blocks|
|02 Học|[R14 / R24](../review/doc.md#p14) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Giải trước kỳ dưới 0,4s cho khiên bằng kỳ đó tối đa 120% công. v = 120 / 120 theo bậc mở.|
|04 Kích hoạt|Giải kịp. Kiểm tại sự kiện. x là kỳ sắp đến sau 0,3s tính theo % công.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 90 • 97.5 • 105 • 112.5 • 120 / S 120 • 120 • 120 • 120 • 120|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn 2s. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Còn đúng 0,4s không thưởng.|
|10 Hiển thị|Biểu tượng Tiên Giải theo giải kịp, hiện % công chắn 2s thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 160 (x là kỳ sắp đến sau 0,3s tính theo % công). Đo <code>min(x,v)</code> → T 120.0 · S 120.0 % công chắn 2s. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p16"></a>

## Hộ Dược · P16

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Độc Tu · Nội tại · Đề xuất. K16 · Shield resource conversion|
|02 Học|[R16 / R26](../review/doc.md#p16) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đủ hai liều giảm 15% lực độc nhận. v = 15 / 15 theo bậc mở.|
|04 Kích hoạt|Trúng độc. Kiểm tại sự kiện. x là liều còn khi chịu 260 lực độc.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 11.25 • 12.1875 • 13.125 • 14.0625 • 15 / S 15 • 15 • 15 • 15 • 15|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực giảm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Tiêu liều trước kỳ mất giảm.|
|10 Hiển thị|Biểu tượng Hộ Dược theo trúng độc, hiện lực giảm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là liều còn khi chịu 260 lực độc). Đo <code>2.6*v*(x==2)</code> → T 39.0 · S 39.0 lực giảm. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p18"></a>

## Tiết Châm · P18

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Độc Tu · Nội tại · Đề xuất. K72 · Xuyên kích lưu lực trên đích cho hit sau|
|02 Học|[R18 / R28](../review/doc.md#p18) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Kim xuyên hai thân cho F11 ở thân xa thêm 90% công. v = 90 / 90 theo bậc mở.|
|04 Kích hoạt|Xuyên → F11 trong phép thử tối đa 4s từ bước đầu, kể cả biên. x là số thân kim xuyên khi F11 trúng thân xa.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 67.5 • 73.125 • 78.75 • 84.375 • 90 / S 90 • 90 • 90 • 90 • 90|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đổi sang thân gần mất thưởng.|
|10 Hiển thị|Biểu tượng Tiết Châm theo f11, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số thân kim xuyên khi F11 trúng thân xa). Đo <code>v*(x>=2)</code> → T 90.0 · S 90.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p22"></a>

## Lưu Hương · P22

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Độc Tu · Nội tại · Đề xuất. K18 · Persistent area|
|02 Học|[R22](../review/doc.md#p22) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Ở trong sương hai kỳ giảm 15 điểm chính xác đòn thường trong 2s. v = 15 theo bậc mở.|
|04 Kích hoạt|Sương → Sương trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là kỳ liên tục cùng đích.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 11.25 • 12.1875 • 13.125 • 14.0625 • 15|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là điểm chính xác giảm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Rời trước kỳ hai thì không mờ.|
|10 Hiển thị|Biểu tượng Lưu Hương theo sương, hiện điểm chính xác giảm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là kỳ liên tục cùng đích). Đo <code>v*(x>=2)</code> → S 15.0 điểm chính xác giảm. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p24"></a>

## Ngưng Tán · P24

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Độc Tu · Nội tại · Đề xuất. K35 · Phản chế xen giữa và tiếp tục|
|02 Học|[R24](../review/doc.md#p24) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Độc hạ bạn dưới 30% trong 4 ô mở F13 tức thời 2s, hồi 9s. v = 1 quyền.|
|04 Kích hoạt|Độc hạ ngưỡng → F13 trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là bạn dưới 30% trong 4 ô ngoài hồi.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây bỏ trễ. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không bỏ hồi phục khi đã bỏ trễ.|
|10 Hiển thị|Biểu tượng Ngưng Tán theo f13, hiện giây bỏ trễ thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là bạn dưới 30% trong 4 ô ngoài hồi). Đo <code>0.4*(x>0)</code> → S 0.4 giây bỏ trễ. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p26"></a>

## Tuyệt Mầm · P26

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Độc Tu · Nội tại · Đề xuất. K29 · Health-sensitive damage|
|02 Học|[R26](../review/doc.md#p26) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Thu cổ sau ba kỳ thêm 3% HP đã mất của đích, trần 160% công. v = 3 theo bậc mở.|
|04 Kích hoạt|Thu chín. Kiểm tại sự kiện. x là HP đã mất sau ba kỳ khi công chủ 100.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 2.25 • 2.4375 • 2.625 • 2.8125 • 3|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực thêm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không thu phần đã tẩy.|
|10 Hiển thị|Biểu tượng Tuyệt Mầm theo thu chín, hiện lực thêm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 7200 (x là HP đã mất sau ba kỳ khi công chủ 100). Đo <code>min(160,x*v/100)</code> → S 160 lực thêm. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p28"></a>

## Bách Thảo · P28

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Độc Tu · Nội tại · Đề xuất. K96 · Công kích thực phát động hồi máu|
|02 Học|[R28](../review/doc.md#p28) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Tẩy hai người trong 5s hồi chủ 6% HP tối đa. v = 6 theo bậc mở.|
|04 Kích hoạt|Tẩy → Tẩy trong phép thử tối đa 5s từ bước đầu, kể cả biên. x là người khác nhau khi chủ HP tối đa 8000 thiếu 500.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 4.5 • 4.875 • 5.25 • 5.625 • 6|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là HP hồi. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không hạch toán cùng một người hai lần.|
|10 Hiển thị|Biểu tượng Bách Thảo theo tẩy, hiện HP hồi thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là người khác nhau khi chủ HP tối đa 8000 thiếu 500). Đo <code>min(500,80*v)*(x>=2)</code> → S 480.0 HP hồi. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p30"></a>

## Dư Dược · P30

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Độc Tu · Nội tại · Đề xuất. K16 · Shield resource conversion|
|02 Học|[R30](../review/doc.md#p30) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Liều F29 ngăn trên 130% công tạo khiên 130% công trong 2s. v = 130 theo bậc mở.|
|04 Kích hoạt|F29 tẩy. Kiểm tại sự kiện. x là lực ngăn theo % công một liều.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 97.5 • 105.625 • 113.75 • 121.875 • 130|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đúng 130 chưa đạt, xét riêng từng liều.|
|10 Hiển thị|Biểu tượng Dư Dược theo f29 tẩy, hiện % công chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 131 (x là lực ngăn theo % công một liều). Đo <code>v*(x>130)</code> → S 130.0 % công chắn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|
