# Kiếm Tu · 13 nội tại

[Quy tắc chung bắt buộc](README.md) · [Nguồn cơ chế](../../SKILL_KNOWLEDGE_MASTER_INDEX_R19.md) · [Thiết kế trước](../rebuild/kiem.md)

<a id="p02"></a>

## Kiếm Huyệt · P02

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Kiếm Tu · Nội tại · Đã chọn, giữ nguyên. K72 · Xuyên kích lưu lực trên đích cho hit sau|
|02 Học|[R2 / R12 / R22](../review/kiem.md#p02) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Tam Huyệt 80/140/220. Tuyệt Huyệt 120/210/330 khi tràn đúng điều kiện. Dấu khác nạn nhân không cộng. Tùy tiếp xúc gốc. Không tự niệm.|
|04 Kích hoạt|E → E → E trong phép thử tối đa 5s từ bước đầu, kể cả biên. x là số huyệt hợp lệ cùng thân.|
|05 Ngẫu nhiên|Cấp 100, xác suất 0/1/2 dấu là 65/30/5%, 55/37/8%, 45/43/12% trước điều chỉnh. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Dùng đúng các mốc 1, 25, 50, 75, 100 trong §06 của [thẻ đầy đủ](../../SWORD_E_F01_P02_F03_P04_STANDARD_CARDS.md). Xem đường gốc tại §02, không nội suy lại.|
|07 Chuyên tinh|Thần 50 chọn phạm vi tiêu dấu theo thẻ, không tự cấp quyền cho mọi E.|
|08 Tương tác|Kim. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Giữ đúng con mồi, đổi thân chia dấu.|
|10 Hiển thị|Biểu tượng Kiếm Huyệt theo e, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là số huyệt hợp lệ cùng thân). Đo <code>v*(x>=3)</code> → N 80.0 · T 140.0 · S 220.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đã chọn, giữ nguyên. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p04"></a>

## Kiếm Tâm Thông Minh · P04

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Kiếm Tu · Nội tại · Đã chọn, giữ nguyên. K06 · Focus vs spread|
|02 Học|[R4 / R14 / R24](../review/kiem.md#p04) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Bốn tầng đủ cho 12/20/32% tốc đánh. Đòn con không tự thành lượt E mới. Bốn tầng tồn tại khi đầy 4/5/6s ở cấp 100.|
|04 Kích hoạt|E → E → E → E trong phép thử tối đa 4s từ bước đầu, kể cả biên. x là tầng còn hiệu lực.|
|05 Ngẫu nhiên|Ở Thần 100, thường/Song/Tam/Quy là 45/35/15/5% trước chuyên tinh, một lượt bốc. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Dùng đúng các mốc 1, 25, 50, 75, 100 trong §06 của [thẻ đầy đủ](../../SWORD_E_F01_P02_F03_P04_STANDARD_CARDS.md). Xem đường gốc tại §02, không nội suy lại.|
|07 Chuyên tinh|Tiên 50 có Linh Hoạt, Tụ Kiếm, Phân Quang. Chọn trước phiên.|
|08 Tương tác|Theo quyền của E. Đơn vị kiểm tra là % tốc đánh. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Ưu tiên tập trung khi đơn, đợi đầy rồi phân quang khi đông.|
|10 Hiển thị|Biểu tượng Kiếm Tâm Thông Minh theo e, hiện % tốc đánh thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 4 (x là tầng còn hiệu lực). Đo <code>v*min(4,x)/4</code> → N 12.0 · T 20.0 · S 32.0 % tốc đánh. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đã chọn, giữ nguyên. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p07"></a>

## Hỏa Tâm Tàng Kiếm · P07

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Kiếm Tu · Nội tại · Đã chọn, giữ nguyên. K76 · Đòn đánh làm mạnh độc/DoT đang tồn tại|
|02 Học|[R7 / R17 / R27](../review/kiem.md#p07) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|R2 giữ tổng 120/180/260 trong 3/4/5s. Xét đốt thực, không đếm mọi nhát thành tầng. Cách đề nghị ít nhất 4s. Nhịp 1s.|
|04 Kích hoạt|Hỏa thật. Kiểm tại sự kiện. x là tỷ lệ kỳ đốt đi đủ.|
|05 Ngẫu nhiên|Ở cấp 100, Hỏa Thương/Phản Viêm/Tàn Hỏa là 80/15/5%, 75/18/7%, 70/20/10%. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|Dùng đúng các mốc 1, 25, 50, 75, 100 trong §06 của [thẻ đầy đủ](../../SWORD_P07_HOA_TAM_TANG_KIEM_REFOUNDATION_R2.md). Xem đường gốc tại §02, không nội suy lại.|
|07 Chuyên tinh|Giữ R2. Chưa mở phản ứng dây chuyền ngũ hành.|
|08 Tương tác|Hỏa. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Địch tẩy sớm mất phần chưa cháy.|
|10 Hiển thị|Biểu tượng Hỏa Tâm Tàng Kiếm theo hỏa thật, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là tỷ lệ kỳ đốt đi đủ). Đo <code>x*v</code> → N 120.0 · T 180.0 · S 260.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đã chọn, giữ nguyên. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p09"></a>

## Lưu Ảnh Kiếm Bộ · Thừa Hư Kiếm Ý · P09

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Kiếm Tu · Nội tại · Đã chọn, giữ nguyên. K101 · Đổi né tránh lấy đỡ một phần hoặc đánh đổi crit|
|02 Học|[R9 / R19 / R29](../review/kiem.md#p09) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|R4 né 20/25/30%, phần hiếm 5/7/10% nằm trong tỷ lệ né. Không dịch chuyển, chỉ thưởng đúng nguồn. Cửa 4/5/6s. Hồi cấp quyền 6/5/4s, né không có hồi riêng.|
|04 Kích hoạt|Đòn trực tiếp. Kiểm tại sự kiện. x xác nhận được né.|
|05 Ngẫu nhiên|Phần hiếm nằm trong lần né, không nhân xác suất hai lần. Bốc một lần mỗi cơ hội. u đều trong [0,1), ngưỡng theo công thức §11.|
|06 Thành thạo|Dùng đúng các mốc 1, 25, 50, 75, 100 trong §06 của [thẻ đầy đủ](../../SWORD_P09_LUU_ANH_KIEM_BO_STANDARD_CARD.md). Xem đường gốc tại §02, không nội suy lại.|
|07 Chuyên tinh|R4 giữ vị trí. Chỉ tiêu trên E chính hợp lệ.|
|08 Tương tác|Kế thừa E. Đơn vị kiểm tra là lượt né. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Giữ vị trí, không dùng phản giả để lấy Thừa Hư.|
|10 Hiển thị|Biểu tượng Lưu Ảnh Kiếm Bộ · Thừa Hư Kiếm Ý theo đòn trực tiếp, hiện lượt né thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x xác nhận được né). Đo <code>x*(u&lt;v/100)</code> → N 1.0 (208/1000 lần) · T 1.0 (248/1000 lần) · S 1.0 (299/1000 lần) lượt né. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đã chọn, giữ nguyên. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p12"></a>

## Ngự Kiếm Thức · P12

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Kiếm Tu · Nội tại · Chỉ chọn hướng, thông số chờ duyệt. K25 · Cast mode exchange|
|02 Học|[R12 / R22](../review/kiem.md#p12) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Chọn E Thủy trước phiên, một mục tiêu, tầm 4/6. Tốc 12 ô/s, nửa rộng 0,25. Không tự bám. 130→160 / 160→210. Chu kỳ cơ sở 1,8/1,7. Phóng tại 40% chu kỳ, hồi hết chu kỳ.|
|04 Kích hoạt|Chọn Thủy. Kiểm tại sự kiện. x là quyền chọn trước phiên.|
|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|L50 · Được rút ngắn tầm 1 ô đổi tốc kiếm 16. Xem đường gốc tại §02, không nội suy lại.|
|07 Chuyên tinh|Ngự Kiếm Thức là cấu hình E trước phiên. Không cùng dùng Vô Ảnh hoặc ghép F07 khi chưa duyệt.|
|08 Tương tác|Thủy. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Không tự đổi khi địch áp sát.|
|10 Hiển thị|Biểu tượng Ngự Kiếm Thức theo chọn thủy, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là quyền chọn trước phiên). Đo <code>v*x</code> → T 160.0 · S 210.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Chỉ chọn hướng, thông số chờ duyệt. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p14"></a>

## Lưu Quang Chuyển Kiếm · P14

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Kiếm Tu · Nội tại · Đề xuất. K08 · Bounce and fork|
|02 Học|[R14 / R24](../review/kiem.md#p14) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Khi mục tiêu E phóng bởi P12 chết trước tiếp xúc, bẻ một lần tới địch hợp lệ cách kiếm 3/4 ô trong quãng đường còn lại. Giữ 60→80 / 80→100% lực còn lại. CD nội 9/7 từ lúc bẻ.|
|04 Kích hoạt|Mất đích. Kiểm tại sự kiện. x là lực còn lại có đích thay.|
|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|L50 · Cho phép chủ ưu tiên hướng ít thân che thay vì thân gần nhất trong phần đường còn, không đổi lần hai. Xem đường gốc tại §02, không nội suy lại.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Thủy. Đơn vị kiểm tra là lực chuyển. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Mất đích lần hai hủy kiếm.|
|10 Hiển thị|Biểu tượng Lưu Quang Chuyển Kiếm theo mất đích, hiện lực chuyển thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 100 (x là lực còn lại có đích thay). Đo <code>x*v/100</code> → T 80.0 · S 100.0 lực chuyển. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p16"></a>

## Lôi Ấn Dự Kiếm · P16

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Kiếm Tu · Nội tại · Đề xuất. K304 · Phá thế của địch và tiến độ hợp kích của đội là hai cửa điều kiện độc lập|
|02 Học|[R16 / R26](../review/kiem.md#p16) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Thấy địch trong 6/8 ô bắt đầu chiêu có thanh phá thế, ghi một ấn đến lúc nhả hoặc hủy. Đòn E hoặc F06 thật đầu tiên trước hạn tiêu ấn. Đóng góp 4→7 / 7→10% sức chứa thanh phá thế nếu hồ sơ đích cho phép. CD nội 10/8 khi tiêu.|
|04 Kích hoạt|Chạm trước nhả. Kiểm tại sự kiện. x là sức chứa thanh hợp lệ.|
|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|L50 · Ưu tiên chiêu có thanh còn dưới 10% khi hai địch cùng bắt đầu. Xem đường gốc tại §02, không nội suy lại.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kim. Đơn vị kiểm tra là điểm phá. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Ưu tiên thanh sắp vỡ, đã hủy thì bỏ.|
|10 Hiển thị|Biểu tượng Lôi Ấn Dự Kiếm theo chạm trước nhả, hiện điểm phá thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 500 (x là sức chứa thanh hợp lệ). Đo <code>x*v/100</code> → T 35.0 · S 50.0 điểm phá. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p18"></a>

## Hộ Chủ Tiên Kiếm · P18

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Kiếm Tu · Nội tại · Đề xuất. K22 · Ally link and role support|
|02 Học|[R18 / R28](../review/kiem.md#p18) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Sau mất máu còn sống và vượt xuống dưới 30% HP, gửi kiếm hộ đến đồng minh trong 4/6 ô, tốc 14 ô/s. Solo mới xét bản thân. Khiên 120→180 / 180→260 trong 2/3 giây. CD nội 25/20 từ phóng.|
|04 Kích hoạt|Vượt ngưỡng thấp. Kiểm tại sự kiện. x là quyền phóng đến người sống.|
|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|L50 · Đợi thêm tối đa 0,3s nếu đồng đội sắp ra khỏi vùng cấm nhận khiên, không kéo dài hạn bảo hộ. Xem đường gốc tại §02, không nội suy lại.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Thổ. Đơn vị kiểm tra là % công chắn. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đích tái sinh đổi thế hệ thì bỏ chuyến.|
|10 Hiển thị|Biểu tượng Hộ Chủ Tiên Kiếm theo vượt ngưỡng thấp, hiện % công chắn thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là quyền phóng đến người sống). Đo <code>x*v</code> → T 180.0 · S 260.0 % công chắn. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p22"></a>

## Kiếm Tâm Phản Kiếp · P22

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Kiếm Tu · Nội tại · Đề xuất. K14 · Defense-triggered retaliation|
|02 Học|[R22](../review/kiem.md#p22) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Né thật hoặc tự ngăn bằng khiên F13 của chính mình trên bản thân cho một phản kiếm về đúng nguồn trong 4 ô. Loại F05, phản và đòn chuyển. 105→175, CD nội 6 từ phóng, tốc 16 ô/s.|
|04 Kích hoạt|Né hoặc tự chắn F13. Kiểm tại sự kiện. x là nguồn thật trong bốn ô.|
|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|L50 · Chấp nhận phản chậm 0,2s để chờ nguồn lộ sau vật che. Xem đường gốc tại §02, không nội suy lại.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kim. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Địch ra khỏi tầm không sinh kiếm.|
|10 Hiển thị|Biểu tượng Kiếm Tâm Phản Kiếp theo né hoặc tự chắn f13, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 1 (x là nguồn thật trong bốn ô). Đo <code>v*x</code> → S 175.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p24"></a>

## Vô Tướng Kiếm Linh · P24

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Kiếm Tu · Nội tại · Đề xuất. K28 · Summon lifecycle|
|02 Học|[R24](../review/kiem.md#p24) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Sau ba E chính trúng từ ba lượt riêng trong 6 giây, tạo một phân thân trong 2 ô trống, máu 20% HP tối đa, tầm 3, sống 5 giây. Tối đa 3 đòn × 70→110 vào giây 1, 2, 3. CD nội 24 từ tạo. Không kế thừa nội tại.|
|04 Kích hoạt|E → E → E trong phép thử tối đa 6s từ bước đầu, kể cả biên. x là số chỗ trống.|
|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|L50 · Cho phân thân giữ một lối thay truy địch, mất một lượt đánh. Xem đường gốc tại §02, không nội suy lại.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kim. Đơn vị kiểm tra là % công nếu ảnh đủ ba nhát. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Hạ ảnh trước giây ba để mất nhát cuối.|
|10 Hiển thị|Biểu tượng Vô Tướng Kiếm Linh theo e, hiện % công nếu ảnh đủ ba nhát thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số chỗ trống). Đo <code>3*v*min(1,x)</code> → S 330.0 % công nếu ảnh đủ ba nhát. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p26"></a>

## Trảm Phúc Kiếm Ấn · P26

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Kiếm Tu · Nội tại · Đề xuất. K43 · Đoạt pháp whitelist|
|02 Học|[R26](../review/kiem.md#p26) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Quan sát trong 6 ô. Đòn E chính trúng đích có lợi ích tạm thời được phép tước thì xóa một hiệu ứng sau sát thương. CD nội 18→12 khi tước thành công. Không thêm sát thương.|
|04 Kích hoạt|E trúng. Kiểm tại sự kiện. x là lợi ích tạm được tước.|
|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|L50 · Khi hai lợi ích bằng hạn, tước đẩy lùi trước tăng công nếu có đồng đội sắp áp sát. Xem đường gốc tại §02, không nội suy lại.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kim. Đơn vị kiểm tra là hiệu ứng. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Giữ hồi khi đích chỉ có trạng thái cố định.|
|10 Hiển thị|Biểu tượng Trảm Phúc Kiếm Ấn theo e trúng, hiện hiệu ứng thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là lợi ích tạm được tước). Đo <code>min(x,1)</code> → S 1 hiệu ứng. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p28"></a>

## Kiếm Tôn Thế Mệnh · P28

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Kiếm Tu · Nội tại · Đề xuất. K23 · Once-per-encounter crisis/death|
|02 Học|[R28](../review/kiem.md#p28) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Trước tử vong do đòn hợp lệ, tự tiêu một dự trữ hộ mệnh nếu có, nếu thiếu mới tiêu phân thân P24 còn sống trong 5 ô. Dự trữ tối đa một, mất khi hết trận, kiếm được sau ba lượt địch riêng có sát thương thật bị khiên F13 hoặc P18 của mình ngăn cho đồng đội khác. Khi kích hoạt, giữ chủ ở 1 HP. Một lần mỗi trận, không hồi sinh. CD nội 120→90 qua các trận, không cấp miễn thương.|
|04 Kích hoạt|Đòn chí tử. Kiểm tại sự kiện. x là số nguồn cứu hợp lệ.|
|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|L50 · Cho giữ phân thân ngoài tầm cứu làm mồi, không dịch phân thân lúc chủ nguy. Xem đường gốc tại §02, không nội suy lại.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Thổ. Đơn vị kiểm tra là HP giữ lại. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đòn thứ hai vẫn có thể hạ chủ.|
|10 Hiển thị|Biểu tượng Kiếm Tôn Thế Mệnh theo đòn chí tử, hiện HP giữ lại thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 2 (x là số nguồn cứu hợp lệ). Đo <code>min(x,1)</code> → S 1 HP giữ lại. Kiểm x=0, thiếu bước, trùng, đích mất. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|

<a id="p30"></a>

## Vạn Kiếm Tuyệt Mệnh · P30

|Mục|Thiết kế ngoại tuyến|
|---|---|
|01 Nhận diện|Kiếm Tu · Nội tại · Đề xuất. K03 · Cadence finisher|
|02 Học|[R30](../review/kiem.md#p30) · Cần nguồn học hợp lệ theo §02 chung. Chỉ dùng khi có nguồn sự kiện ở §04.|
|03 Thông số|Ba lượt E chính hoặc F20 khác nhau trúng cùng đích trong 8 giây mở phán quyết 3 giây. Lượt hợp lệ kế tiếp mới tiêu trên đúng đích. Thêm 210→330 một lần, CD nội 18 từ tiêu. Dùng tiếp xúc gốc, không bảo đảm kết liễu.|
|04 Kích hoạt|Mở án → Chạm đúng thân trong phép thử tối đa 3s từ bước đầu, kể cả biên. x là số gốc trong tám giây trước mở.|
|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|
|06 Thành thạo|L50 · Đánh dấu con mồi trước nhát F20, không tự đổi sau khi địch chết. Xem đường gốc tại §02, không nội suy lại.|
|07 Chuyên tinh|Không mở ô riêng. Quyền ở mục 06 là lựa chọn trong trận, giữ nguyên cách mặc định.|
|08 Tương tác|Kim. Đơn vị kiểm tra là % công. Áp dụng §08 chung.|
|09 Tự chiến và khắc chế|Đổi mục tiêu khi mất đích thì bỏ phán quyết.|
|10 Hiển thị|Biểu tượng Vạn Kiếm Tuyệt Mệnh theo chạm đúng thân, hiện % công thực nhận. Hủy thì tắt, không báo trúng giả.|
|11 Thử riêng|x = 3 (x là số gốc trong tám giây trước mở). Đo <code>v*(x>=3)</code> → S 330.0 % công. Kiểm x=0, thiếu bước, trùng, đích mất, quá hạn. Giới hạn theo §11 chung.|
|12 Quyết định|Đề xuất. Chưa tích hợp. Giữ LOCK và điều kiện học.|
