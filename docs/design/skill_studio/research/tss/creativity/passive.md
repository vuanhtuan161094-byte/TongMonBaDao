# SSC01 — 9 nội tại chưa chốt (P12 direction only)

Mọi nội dung dưới đây là CANDIDATE B, không tự duyệt, A giữ bản thiết kế cũ OPEN. Không đưa vào gameplay. Các tỷ lệ L100 là đề xuất minh họa ban đầu, loại trừ nhau theo từng roll (F27 4 kết quả); không dùng rarity acquisition; odds có điều kiện trên sự kiện nêu rõ. Mốc chưa mở không tự học: L1/25/50/75/100 vẫn theo mastery và prior age gate; odds trung gian, coefficient, exact per-hit budget và thời gian chưa nêu là HOLD, không suy từ fixture. N/T/S chỉ có dạng thật đã tồn tại theo gate; không thêm Nhân vào family Tiên/Thần. Các biến thể tiêu cùng paid right hoặc explicit pool mới cần owner chọn trước simulation; không hidden damage.

## P12 — Ngự Kiếm Thức

**Nguồn cũ:** [Ngự Kiếm Thức](../mastery/kiem.md#p12); E Thủy 4/6 ô, chọn trước trận, chưa full card.

|03 Thông số|Chọn E Thủy trước phiên, một mục tiêu, tầm 4/6. Tốc 12 ô/s, nửa rộng 0,25. Không tự bám. 130→160 / 160→210. Chu kỳ cơ sở 1,8/1,7. Phóng tại 40% chu kỳ, hồi hết chu kỳ.|

|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|

**Tham chiếu:** R03 R07; K K25 ([nguồn](references.md)).

**Cơ chế B:** Giữ direction đã duyệt. Kiếm thật rời thân, vận hành E riêng; hai lựa chọn L50: tầm dài hoặc đường ngắn nhanh. Bổ sung thử nghiệm hình thái đạn khi primary release: kiếm mở cánh hoặc tách 2 mũi chia ngân sách nhưng chỉ cùng target, không tự chuyển thành AoE.

**Biến cố:** T100 85/13/2, S100 80/17/3 một roll trên P12 E release đã trả. Thường kiếm thẳng; hiếm Lưu Vân đổi đường cong một waypoint trong tổng path; cực hiếm Song Ngự hai mũi nối tiếp chia một primary, tổng lực giữ nguyên, một cơ hội P14 per root. Nếu đường không hợp lệ giữ dạng thẳng trước bốc, không reroll.

**Tiến hóa và chuyên tinh:** N không có; T tầm4, S6 đã chọn hướng, 160/210 L100 và chu kỳ 1.8/1.7 comparator giữ; L50 tầm ngắn đổi tốc. Chưa xác lập E/P02/P04 tương thích, không tự cấp F07.

**Cộng hưởng, AI, đối trọng:** P14 chỉ một child/redirect trong path budget; không Vô Ảnh, không F07; P02/P04/P09 liên kết phải có thẻ full riêng. A giữ deterministic hoặc B RNG, direction không đổi.

**Choreography / Game Feel:** Kiếm treo ngang vai → chỉ tay thả kiếm → đường bay có lõi và đuôi nước → rare đổi hình dáng, cùng collider hiển thị.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## P14 — Lưu Quang Chuyển Kiếm

**Nguồn cũ:** [Lưu Quang Chuyển Kiếm](../mastery/kiem.md#p14); P12 mất đích trước contact, bẻ một lần.

|03 Thông số|Khi mục tiêu E phóng bởi P12 chết trước tiếp xúc, bẻ một lần tới địch hợp lệ cách kiếm 3/4 ô trong quãng đường còn lại. Giữ 60→80 / 80→100% lực còn lại. CD nội 9/7 từ lúc bẻ.|

|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|

**Tham chiếu:** R04 R02; K K08 ([nguồn](references.md)).

**Cơ chế B:** Giữ quyền cứu một phi kiếm đã phóng, thêm trigger đích hụt do thân chắn hợp lệ chỉ nếu chưa thanh toán damage (alternative B, tránh kích quá hiếm); không bẻ sau hit đã trả. Rare kiếm có thể chia một phần còn thành hai đường tới hai đích khác hợp lệ.

**Biến cố:** T100 85/13/2; S100 80/17/3 một roll khi có đích thay trong quãng dư. Thường bẻ một lần; hiếm Lưu Quang chọn đường ít cản; cực hiếm Phân Lưu chia quỹ còn 60/40, hai đích riêng, cả hai chấm dứt. Không thêm path hoặc proc chain; A giữ cũ.

**Tiến hóa và chuyên tinh:** N không có; T bẻ3 ô, S4; L50 ưu tiên clear path, L75 phân lưu chỉ khi hai target hợp lệ. Không đổi hồi khi chưa mô hình.

**Cộng hưởng, AI, đối trọng:** P12 là prerequisite full card OPEN, không copy F08/F10. Root terminal nếu không có đích, không P02/P04 qua child.

**Choreography / Game Feel:** Kiếm chệch hướng một lần với đuôi Thủy kéo cong → rare tách đôi ở điểm bẻ, đuôi khác hướng → tan.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## P16 — Kiếm Đạo Đốn Ngộ (ứng viên thay Lôi Ấn Dự Kiếm)

**Nguồn cũ:** [Lôi Ấn Dự Kiếm](../mastery/kiem.md#p16); Ấn phá thế chỉ có giá trị với địch có gauge.

|03 Thông số|Thấy địch trong 6/8 ô bắt đầu chiêu có thanh phá thế, ghi một ấn đến lúc nhả hoặc hủy. Đòn E hoặc F06 thật đầu tiên trước hạn tiêu ấn. Đóng góp 4→7 / 7→10% sức chứa thanh phá thế nếu hồ sơ đích cho phép. CD nội 10/8 khi tiêu.|

|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|

**Tham chiếu:** R03 R05; K K304 ([nguồn](references.md)).

**Cơ chế B:** Sau một active gốc có contact dương, một lần khi gate ready có thể học được một kiếm thức trong trận: một quyền biến đổi active khác nằm trong whitelist đã duyệt, không hồi chiêu hoặc miễn phí cast. Đổi phương án A giữ P16 phá thế; B đốn ngộ bỏ cơ chế gauge cũ.

**Biến cố:** T100 85% không ấn/13% Linh Ngộ/2% Thiên Ngộ; S100 80/17/3. Roll một lần sau root terminal hợp lệ, không roll lại khi ấn đang có. Linh Ngộ cho chọn một alternate shape hợp lệ đã học ở cast kế; Thiên Ngộ chọn một rare form đã học có điều kiện thật. Không sửa odds 12 selected, whitelist chỉ F11/F15/F20/F21/F27/F29 sau duyệt; thay mode roll của root tiếp, không cộng.

**Tiến hóa và chuyên tinh:** N không có; T chỉ F11/F15/F20 nếu đã học; S thêm F21/F27/F29. Ấn hết hạn nếu không dùng; L50 chọn hai candidate trước trận, AI chọn hợp lệ. Thời hạn/gate/chính sách force rare cân bằng HOLD.

**Cộng hưởng, AI, đối trọng:** F06 vẫn ngắt thật và gauge riêng; tránh biến 3% thành jackpot hàng loạt. Không nhận ấn từ echo, summon, child, hoặc cast tiêu ấn. Không dùng khi mode không đủ điều kiện, không refund.

**Choreography / Game Feel:** Kim văn sáng phía sau đầu → biểu tượng kiếm thư → đường viền skill được biến đổi → khi dùng, chữ kiếm ý tan thành hình thức mới.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## P18 — Hộ Chủ Tiên Kiếm
> **SSC02 owner feedback:** P18 ally-ward A/B rejected; do not use this historical section as current candidate. See [SSC02 §3](SSC02.md#3-p18-c--kiếm-ngân-lưu-ảnh). P24 and P28 related support cleanup candidates in SSC02 §4; all OPEN.


**Nguồn cũ:** [Hộ Chủ Tiên Kiếm](../mastery/kiem.md#p18); Tụt dưới 30% tạo khiên, chủ thể chưa rõ.

|03 Thông số|Sau mất máu còn sống và vượt xuống dưới 30% HP, gửi kiếm hộ đến đồng minh trong 4/6 ô, tốc 14 ô/s. Solo mới xét bản thân. Khiên 120→180 / 180→260 trong 2/3 giây. CD nội 25/20 từ phóng.|

|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|

**Tham chiếu:** R11 R02; K K22 ([nguồn](references.md)).

**Cơ chế B:** Chọn rõ người nhận: trong đội một đồng đội khác thực sự từ >=30% xuống <30% và còn sống; solo chính chủ. Một hộ kiếm tự bay từ chủ đến đích, có thể chặn đòn kế tiếp theo dung lượng. Không biến thấp HP liên tục thành trigger.

**Biến cố:** T100 85/13/2; S100 80/16/4, roll khi hộ kiếm đến người sống. Thường khiên; hiếm Hộ Ảnh, hộ kiếm chuyển hướng đỡ một đòn hướng tới bạn bằng cùng capacity; cực hiếm Song Hộ, chia capacity giữa người nguy và một đồng minh gần (chọn hai trước phóng, không double). Không miễn thương.

**Tiến hóa và chuyên tinh:** N không có; T một hộ kiếm, S cho chọn share variant; L50 delay .3 nếu vùng cấm thực sự sắp hết (không dự đoán tương lai vô căn cứ).

**Cộng hưởng, AI, đối trọng:** P28 nhận actual prevention nếu người nhận khác chủ, không F05; P22 chỉ F13 nên không tự mở phản; guard ordering giữ CF02. A chủ trigger, B recipient trigger khuyến nghị, chưa chốt.

**Choreography / Game Feel:** Kiếm hộ lao thật → xoay mũi theo đòn đến → chặn và rạn → rare một kiếm tách hai đường, thanh capacity hiển thị.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## P22 — Thần Lai Nhất Kiếm (đề xuất Kiếm Tâm Phản Kiếp)

**Nguồn cũ:** [Kiếm Tâm Phản Kiếp](../mastery/kiem.md#p22); Né hoặc tự chắn F13 trả một phi kiếm.

|03 Thông số|Né thật hoặc tự ngăn bằng khiên F13 của chính mình trên bản thân cho một phản kiếm về đúng nguồn trong 4 ô. Loại F05, phản và đòn chuyển. 105→175, CD nội 6 từ phóng, tốc 16 ô/s.|

|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|

**Tham chiếu:** R01 R02; K K14 ([nguồn](references.md)).

**Cơ chế B:** Giữ đúng receipt né/F13. Rare thay đường phản bằng kiếm ảnh phản từ góc khác; jackpot chém đối thủ bằng tàn ảnh tại vị trí hợp lệ, chủ không dịch chuyển. Đây là signature phản kích, không phải E miễn phí.

**Biến cố:** S100 82/15/3 per ready eligible receipt; thường phản kiếm, hiếm Phản Ảnh qua một điểm neo có LOS, cực hiếm Thần Lai một nhát tàn ảnh từ phía đối diện nguồn nếu vị trí và LOS hợp lệ; một paid reaction budget thay nhau. Không nhập lại P09 lottery.

**Tiến hóa và chuyên tinh:** N/T không có; S L50 đợi .2s nếu vật che sắp rời theo thông tin hiện tại; L75 rare anchor. CD cũ là comparator, không chỉnh.

**Cộng hưởng, AI, đối trọng:** P09 vẫn cấp Thừa Hư của nó riêng, P22 không nhân B0 hay tự tạo E; F05 bị loại; F13 self actual receipt only, no reflection loop.

**Choreography / Game Feel:** Né/chắn lóe một nhịp → vệt kiếm phản mảnh; hiếm bóng từ cạnh → jackpot tàn ảnh kiếm sĩ hiện ra đúng góc rồi tan.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## P24 — Vô Tướng Kiếm Linh

**Nguồn cũ:** [Vô Tướng Kiếm Linh](../mastery/kiem.md#p24); 3 E trong6s tạo phân thân, 3 đòn, thực thể có HP.

|03 Thông số|Sau ba E chính trúng từ ba lượt riêng trong 6 giây, tạo một phân thân trong 2 ô trống, máu 20% HP tối đa, tầm 3, sống 5 giây. Tối đa 3 đòn × 70→110 vào giây 1, 2, 3. CD nội 24 từ tạo. Không kế thừa nội tại.|

|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|

**Tham chiếu:** R02 R04 R11; K K28 ([nguồn](references.md)).

**Cơ chế B:** Một linh thể nhận một trong ba tính cách khi sinh: Kiếm Đồng, Kiếm Vệ, Kiếm Hồn. Mỗi dạng có hành vi khác chứ không chỉ tăng công. Chỉ tối đa một thực thể cùng họ; slot P24 không mở copy skill thật của chủ.

**Biến cố:** S100 75/22/3 per successful spawn. Kiếm Đồng 3 kiếm tự bắn; Kiếm Vệ thay 1 lượt bằng chắn cho chủ, 2 lượt còn; Kiếm Hồn chọn một echo whitelist của F15/F20/F27 theo profile đã học, dùng cả 3 lượt để diễn một silhouette rút gọn, không gọi root gốc, không CC/rare/mark/XP. Không sao chép F10 nguyên bản.

**Tiến hóa và chuyên tinh:** N/T không có; S L1 giữ Kiếm Đồng, L50 Kiếm Vệ giữ lối, L75 Kiếm Hồn. Trước unlock gộp odds vào đồng. Tối đa 3 paid actions; HP cũ 20% comparator.

**Cộng hưởng, AI, đối trọng:** P28 tiêu linh thể thì các lượt chưa trả mất; P26 không tước buff từ echo; P30 có thể tiêu spirit nếu được chốt khác, mặc định không; không P24 con.

**Choreography / Game Feel:** Linh thể từ kiếm trồi ra → kiếm đồng thanh mảnh/kiếm vệ nặng/kiếm hồn áo sáng khác silhouette → hành động có animation riêng → tan mảnh ngọc.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## P26 — Toái Kiếm Trùng Sinh (ứng viên thay Trảm Phúc Kiếm Ấn)

**Nguồn cũ:** [Trảm Phúc Kiếm Ấn](../mastery/kiem.md#p26); E trúng tước một buff hợp lệ, ít signature.

|03 Thông số|Quan sát trong 6 ô. Đòn E chính trúng đích có lợi ích tạm thời được phép tước thì xóa một hiệu ứng sau sát thương. CD nội 18→12 khi tước thành công. Không thêm sát thương.|

|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|

**Tham chiếu:** R04 R05; K K43 ([nguồn](references.md)).

**Cơ chế B:** A giữ dispel utility. B khi một kiếm thực thể tự sở hữu bị địch phá (F13 thanh bị depletion; F15 di vật hoặc F21 nút có HP), ghi receipt vỡ để một mảnh kiếm tiếp tục theo hướng phá. Không giữ dispel đồng thời. Không tự hồi node/field.

**Biến cố:** S100 75% vụn tan/22% Phi Vũ/3% Trùng Sinh, một roll trên actual destruction khi gate ready. Phi Vũ hai mảnh chia pool phản riêng; Trùng Sinh hợp một linh kiếm ngắn sống một action; không hồi HP, không tái tạo F21 cạnh hay F13 shield. Không bốc từ tự thu/hết hạn/child.

**Tiến hóa và chuyên tinh:** N/T không có; S L1 mảnh một lần, L50 cho hai mảnh; L75 linh kiếm. Gate/pool chưa cân bằng.

**Cộng hưởng, AI, đối trọng:** F13 rare Toái Vũ và P26 tranh cùng destruction token, chọn một, không cả hai. F21 mất nút vẫn mất sập; P24 không được tái sinh từ token. A dispel có ích PvP, cần đánh đổi.

**Choreography / Game Feel:** Thanh vỡ vật liệu → mảnh bay theo impact → hiếm mảnh tự đổi hướng → jackpot hợp kiếm nứt ánh sáng, tự tan sau action.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## P28 — Kiếm Tôn Thế Mệnh

**Nguồn cũ:** [Kiếm Tôn Thế Mệnh](../mastery/kiem.md#p28); Cứu 1 HP bằng dự trữ hoặc P24, một lần/trận.

|03 Thông số|Trước tử vong do đòn hợp lệ, tự tiêu một dự trữ hộ mệnh nếu có, nếu thiếu mới tiêu phân thân P24 còn sống trong 5 ô. Dự trữ tối đa một, mất khi hết trận, kiếm được sau ba lượt địch riêng có sát thương thật bị khiên F13 hoặc P18 của mình ngăn cho đồng đội khác. Khi kích hoạt, giữ chủ ở 1 HP. Một lần mỗi trận, không hồi sinh. CD nội 120→90 qua các trận, không cấp miễn thương.|

|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|

**Tham chiếu:** R11 R02; K K23 ([nguồn](references.md)).

**Cơ chế B:** Giữ deterministic cứu mạng khi có nguồn: không bắt người chơi bốc để sống. Biến cố chỉ thay hậu cảnh/phần tài nguyên còn lại sau cứu, không cấp miễn thương hoặc hồi sinh. Nếu dùng P24, kiếm linh tan thật; nếu reserve, hộ kiếm vỡ thật.

**Biến cố:** S100 85/13/2 một roll sau cứu đã hợp lệ. Thường vỡ và 1 HP; hiếm Di Ảnh để lại tàn ảnh không hitbox, chỉ VFX, không né thêm; cực hiếm Thế Kiếm, nguồn đã tiêu để lại một mảnh kiếm có một phản kích nhỏ được budget riêng sau khi sống thật và còn hợp lệ. Không roll lại nếu chết; phương án deterministic A ưu tiên nếu rare gây snowball.

**Tiến hóa và chuyên tinh:** N/T không có; S L50 chọn giữ linh ngoài tầm như cũ; L75 mở hình thái hậu cứu. Không thay một lần/trận và nguồn cũ.

**Cộng hưởng, AI, đối trọng:** P24 bị consume mất action chưa trả; P26 loại self-consume; P22 không phản từ lethal rescue; không thay death/Save luật.

**Choreography / Game Feel:** Cảnh chí tử → hộ kiếm chen vào → kiếm vỡ thành bụi, nhân vật vẫn ở 1HP → rare linh ảnh hiện chớp, không invul giả.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## P30 — Thiên Kiếm Cộng Minh (ứng viên thay Vạn Kiếm Tuyệt Mệnh)

**Nguồn cũ:** [Vạn Kiếm Tuyệt Mệnh](../mastery/kiem.md#p30); 3 root cùng đích trong8s, tiêu án một lần, thêm lực.

|03 Thông số|Ba lượt E chính hoặc F20 khác nhau trúng cùng đích trong 8 giây mở phán quyết 3 giây. Lượt hợp lệ kế tiếp mới tiêu trên đúng đích. Thêm 210→330 một lần, CD nội 18 từ tiêu. Dùng tiếp xúc gốc, không bảo đảm kết liễu.|

|05 Ngẫu nhiên|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ. Không bốc thêm ở bước đo. Né, crit và kháng do đòn nguồn xét.|

**Tham chiếu:** R04 R06 R07; K K03 ([nguồn](references.md)).

**Cơ chế B:** A giữ kết án cũ. B khi cùng tồn tại >=2 loại kiếm thực (F13, F15, F19, F21, P24) và có primary dương hợp lệ, một quyền cộng minh tiêu đúng một action chưa dùng ở mỗi trong hai nguồn chọn. Không thêm full active, không tự rút F10 đã duyệt vào pool. Kết quả là hợp kích chung, không cần 5 hệ/phái.

**Biến cố:** S100 75% không cộng minh/22% Song Kiếm Đồng Minh/3% Thiên Kiếm Cộng Minh, một roll per gate ready eligible primary; rare hai nguồn cùng hướng hoặc giao nhau; jackpot hai kiếm hợp một thiên kiếm có budget đúng tổng quyền đã tiêu, không nhân ba. Nếu không thể tiêu nguyên tử cả hai thì không roll. Không thu nhiều hơn 2 nguồn.

**Tiến hóa và chuyên tinh:** N/T không có; S L1 chọn hai loại đã học, L50 ưu tiên Boss hay bầy, L75 mở hợp nhất. Nguồn phù hợp phải actual live + unused rights, gate chưa định.

**Cộng hưởng, AI, đối trọng:** F19 chỉ quyền phóng đã lên lịch (không cướp kiếm chưa bốc); F21 chỉ closure khi đã đủ điều kiện, không tái tạo; F13 không lấy shield còn bảo vệ trừ khi explicit preselected tradeoff; P24 action chưa trả. P30 không tự tạo quyền tiếp, mọi child không proc P16/P26/P30. A và B loại trừ nhau.

**Choreography / Game Feel:** Hai nguồn kiếm sáng cùng nhịp → ngừng từng animation đang chờ → hai kiếm bay từ vị trí thực → giao/nhập thành một đại kiếm → hit, nguồn đã mất quyền hiển thị.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.
