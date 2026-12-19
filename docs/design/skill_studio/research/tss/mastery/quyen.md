# Quyền Tu · 13 nội tại

[Quy tắc chung bắt buộc](README.md) · [Nguồn cơ chế](../../SKILL_KNOWLEDGE_MASTER_INDEX_R19.md) · [Thiết kế trước](../rebuild/quyen.md)

<a id="p02"></a>

## Thính Kình · P02

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Đề xuất. K99 · Hộ thể tích lũy khi duy trì HP cao|
|02 Học|[R2 / R12 / R22](../review/quyen.md#p02) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Luyện cốt tăng 12/22/32% HP tối đa từ HP nền, tính trước xuất trận. v = 12 / 22 / 32 theo bậc mở.|
|04 Kích hoạt|Vào trận. Kiểm tại sự kiện. x là HP nền.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 9 • 9.75 • 10.5 • 11.25 • 12 / T 12 • 14.5 • 17 • 19.5 • 22 / S 22 • 24.5 • 27 • 29.5 • 32|
|07 Chuyên tinh|L50 Sàn tự trả F13 xét cả kỳ nợ đến trước lượt kế. L75 Thiết Thân đổi một nửa % HP tăng thành giảm trực tiếp bằng nửa phần bỏ theo điểm %, chỉ khi đứng trụ. Không hồi khi đổi trước phiên, không giảm lại nợ.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là HP tăng. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không tính lại khi hồi sinh.|
|10 Hiển thị|Biểu tượng Thính Kình theo vào trận, hiện HP tăng thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 8000 (x là HP nền). Đo <code>x*v/100</code> → N 960.0 · T 1760.0 · S 2560.0 HP tăng. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p04"></a>

## Phá Tĩnh · P04

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Đề xuất. K29 · Health-sensitive damage|
|02 Học|[R4 / R14 / R24](../review/quyen.md#p04) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Cú quyền đầu sau 2s không chạm cộng 1/1,5/2% HP tối đa bản thân. v = 1 / 1.5 / 2 theo bậc mở.|
|04 Kích hoạt|Quyền mở. Kiểm tại sự kiện. x là HP tối đa sau nghỉ tiếp xúc đủ 2s.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 0.75 • 0.8125 • 0.875 • 0.9375 • 1 / T 1 • 1.125 • 1.25 • 1.375 • 1.5 / S 1.5 • 1.625 • 1.75 • 1.875 • 2|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực thêm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đổi thân không đặt lại giờ nghỉ.|
|10 Hiển thị|Biểu tượng Phá Tĩnh theo quyền mở, hiện lực thêm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 9000 (x là HP tối đa sau nghỉ tiếp xúc đủ 2s). Đo <code>x*v/100</code> → N 90.0 · T 135.0 · S 180.0 lực thêm. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p07"></a>

## Luyện Cốt · P07

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Đề xuất. K14 · Defense-triggered retaliation|
|02 Học|[R7 / R17 / R27](../review/quyen.md#p07) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Tự đỡ đòn nặng nhận một kình và phản 15% phần chặn, không phản lặp. v = 15 / 15 / 15 theo bậc mở.|
|04 Kích hoạt|Đỡ nặng. Kiểm tại sự kiện. x là lực chặn thật trước đòn phản.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 11.25 • 12.1875 • 13.125 • 14.0625 • 15 / T 15 • 15 • 15 • 15 • 15 / S 15 • 15 • 15 • 15 • 15|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là lực phản. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Kình tối đa năm, đầy vẫn chỉ phản một lần.|
|10 Hiển thị|Biểu tượng Luyện Cốt theo đỡ nặng, hiện lực phản thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 280 (x là lực chặn thật trước đòn phản). Đo <code>x*v/100</code> → N 42.0 · T 42.0 · S 42.0 lực phản. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p09"></a>

## Hoán Khí · P09

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Đề xuất. K96 · Công kích thực phát động hồi máu|
|02 Học|[R9 / R19 / R29](../review/quyen.md#p09) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Tiêu hai kình và trúng hồi 2/3/4% HP tối đa, hồi 5s. v = 2 / 3 / 4 theo bậc mở.|
|04 Kích hoạt|Quyền trúng. Kiểm tại sự kiện. x là kình vừa tiêu, HP tối đa 8000 thiếu 600 ngoài hồi.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. N 1.5 • 1.625 • 1.75 • 1.875 • 2 / T 2 • 2.25 • 2.5 • 2.75 • 3 / S 3 • 3.25 • 3.5 • 3.75 • 4|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là HP hồi. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đã tiêu mà hụt không hồi.|
|10 Hiển thị|Biểu tượng Hoán Khí theo quyền trúng, hiện HP hồi thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là kình vừa tiêu, HP tối đa 8000 thiếu 600 ngoài hồi). Đo <code>min(600,80*v)*(x==2)</code> → N 160.0 · T 240.0 · S 320.0 HP hồi. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p12"></a>

## Nhẫn Đau · P12

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Đề xuất. K42 · Trì hoãn quyết toán sát thương|
|02 Học|[R12 / R22](../review/quyen.md#p12) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Trả hết kỳ nợ tạo khiên bằng nửa kỳ trong 1s. v = 50 / 50 theo bậc mở.|
|04 Kích hoạt|Trả nợ. Kiểm tại sự kiện. x là HP trả đủ kỳ còn sống.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 37.5 • 40.625 • 43.75 • 46.875 • 50 / S 50 • 50 • 50 • 50 • 50|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là khiên. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không chắn kỳ nợ kế.|
|10 Hiển thị|Biểu tượng Nhẫn Đau theo trả nợ, hiện khiên thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 310 (x là HP trả đủ kỳ còn sống). Đo <code>x*v/100</code> → T 155.0 · S 155.0 khiên. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p14"></a>

## Truy Bộ · P14

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Đề xuất. K35 · Phản chế xen giữa và tiếp tục|
|02 Học|[R14 / R24](../review/quyen.md#p14) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|F07 hụt giữ một kình đã chi, hồi 5s. v = 1 quyền.|
|04 Kích hoạt|F07 hụt. Kiểm tại sự kiện. x là kình đã chi ngoài hồi.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là kình giữ. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không hoàn cả hai.|
|10 Hiển thị|Biểu tượng Truy Bộ theo f07 hụt, hiện kình giữ thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là kình đã chi ngoài hồi). Đo <code>min(1,x)</code> → T 1 · S 1 kình giữ. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p16"></a>

## Thủ Huyết · P16

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Đề xuất. K69 · Thế HP cao hoặc HP thấp có đánh đổi|
|02 Học|[R16 / R26](../review/quyen.md#p16) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Còn huyết vốn tăng 12% công, không tính vốn lần hai. v = 12 / 12 theo bậc mở.|
|04 Kích hoạt|Huyết vốn. Kiểm tại sự kiện. x là công trước tăng khi còn vốn.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. T 9 • 9.75 • 10.5 • 11.25 • 12 / S 12 • 12 • 12 • 12 • 12|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là công thêm. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Thu vốn hết thì tắt.|
|10 Hiển thị|Biểu tượng Thủ Huyết theo huyết vốn, hiện công thêm thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 210 (x là công trước tăng khi còn vốn). Đo <code>x*v/100</code> → T 25.2 · S 25.2 công thêm. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p18"></a>

## Tiềm Long · P18

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Đề xuất. K26 · Resource/cadence interaction|
|02 Học|[R18 / R28](../review/quyen.md#p18) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Xóa kỳ cuối giữ kình 3s khỏi rơi. v = 1 quyền.|
|04 Kích hoạt|Xóa cuối. Kiểm tại sự kiện. x là lần tất toán hợp lệ.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây giữ kình. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Tự hết nợ do trả không cấp.|
|10 Hiển thị|Biểu tượng Tiềm Long theo xóa cuối, hiện giây giữ kình thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là lần tất toán hợp lệ). Đo <code>3*x</code> → T 3.0 · S 3.0 giây giữ kình. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p22"></a>

## Song Thủ · P22

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Đề xuất. K17 · Stored force and reflect|
|02 Học|[R22](../review/quyen.md#p22) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Đỡ hai nguồn trong 1s thêm 120% công vào khuỷu đầu. v = 120 theo bậc mở.|
|04 Kích hoạt|Đỡ A → Đỡ B trong phép thử tối đa 1s từ bước đầu, kể cả biên. x là số nguồn khác nhau.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 90 • 97.5 • 105 • 112.5 • 120|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Giữ cho khuỷu đầu trong 2s.|
|10 Hiển thị|Biểu tượng Song Thủ theo đỡ b, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số nguồn khác nhau). Đo <code>v*(x>=2)</code> → S 120.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p24"></a>

## Hồi Sơn · P24

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Đề xuất. K20 · Typed control, cleanse, trade|
|02 Học|[R24](../review/quyen.md#p24) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Chống đẩy thật giảm 2s hồi F21. v = 2 theo bậc mở.|
|04 Kích hoạt|Chống đẩy. Kiểm tại sự kiện. x là hồi F21 còn lại.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 1.5 • 1.625 • 1.75 • 1.875 • 2|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây rút. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không kích nếu đối phương chưa đẩy.|
|10 Hiển thị|Biểu tượng Hồi Sơn theo chống đẩy, hiện giây rút thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1.3 (x là hồi F21 còn lại). Đo <code>min(v,x)</code> → S 1.3 giây rút. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p26"></a>

## Bế Khí · P26

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Đề xuất. K42 · Trì hoãn quyết toán sát thương|
|02 Học|[R26](../review/quyen.md#p26) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Nợ vượt 15% HP tối đa dời kỳ cuối 1s, một lần mỗi khoản. v = 1 quyền.|
|04 Kích hoạt|Ghi nợ. Kiểm tại sự kiện. x là % HP tối đa còn nợ chưa dời.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Giữ điều kiện nhị phân và thời điểm theo §03 ở cả năm mốc, không nhân số quyền theo cấp.|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là giây dời. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đúng 15% không dời.|
|10 Hiển thị|Biểu tượng Bế Khí theo ghi nợ, hiện giây dời thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 16 (x là % HP tối đa còn nợ chưa dời). Đo <code>v*(x>15)</code> → S 1.0 giây dời. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p28"></a>

## Kim Thân · P28

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Đề xuất. K16 · Shield resource conversion|
|02 Học|[R28](../review/quyen.md#p28) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Vỡ F20 tiêu hai kình chặn tối đa 245% công cú sau. v = 245 theo bậc mở.|
|04 Kích hoạt|F20 vỡ → Đòn thẳng trong phép thử tối đa 2s từ bước đầu, kể cả biên. x là kình còn trước đòn lực 300% công.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 183.75 • 199.062 • 214.375 • 229.688 • 245|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là % công chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Thiếu kình bỏ, đủ trừ đúng hai.|
|10 Hiển thị|Biểu tượng Kim Thân theo đòn thẳng, hiện % công chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là kình còn trước đòn lực 300% công). Đo <code>min(v,300)*(x>=2)</code> → S 245.0 % công chắn. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p30"></a>

## Huyết Lộ · P30

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Quyền Tu · Nội tại · Đề xuất. K21 · Finite form and low-HP posture|
|02 Học|[R30](../review/quyen.md#p30) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Thu hết vốn dưới nửa HP hồi 8% HP tối đa một lần mỗi vùng. v = 8 theo bậc mở.|
|04 Kích hoạt|Thu hết vốn. Kiểm tại sự kiện. x là HP tối đa khi dưới nửa chưa hồi vùng này.|
|05 Ngẫu nhiên|Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Thông số v theo mục 03, mốc 1/25/50/75/100. S 6 • 6.5 • 7 • 7.5 • 8|
|07 Chuyên tinh|Không mở nhánh riêng vì chưa có đánh đổi độc lập. Giữ cách dùng mặc định.|
|08 Tương tác|Theo đòn nguồn nếu tăng lực. Hiệu ứng hỗ trợ không nhân hệ. Đơn vị kiểm tra là HP hồi. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Hết thời gian giữ vốn không thưởng.|
|10 Hiển thị|Biểu tượng Huyết Lộ theo thu hết vốn, hiện HP hồi thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 9000 (x là HP tối đa khi dưới nửa chưa hồi vùng này). Đo <code>x*v/100</code> → S 720.0 HP hồi. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|
