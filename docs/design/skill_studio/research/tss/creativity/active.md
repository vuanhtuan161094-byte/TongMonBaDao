# SSC01 — 8 chủ động chưa chốt

Mọi nội dung dưới đây là CANDIDATE B, không tự duyệt, A giữ bản thiết kế cũ OPEN. Không đưa vào gameplay. Các tỷ lệ L100 là đề xuất minh họa ban đầu, loại trừ nhau theo từng roll (F27 4 kết quả); không dùng rarity acquisition; odds có điều kiện trên sự kiện nêu rõ. Mốc chưa mở không tự học: L1/25/50/75/100 vẫn theo mastery và prior age gate; odds trung gian, coefficient, exact per-hit budget và thời gian chưa nêu là HOLD, không suy từ fixture. N/T/S chỉ có dạng thật đã tồn tại theo gate; không thêm Nhân vào family Tiên/Thần. Các biến thể tiêu cùng paid right hoặc explicit pool mới cần owner chọn trước simulation; không hidden damage.

## F11 — Thiên Ngoại Phi Tiên (giữ ID Cự Kiếm Trấn Sơn)

**Nguồn cũ:** [Cự Kiếm Trấn Sơn](../review/kiem.md#f11); Giáng cự kiếm một vùng, có Trấn Mạch/Phá Nhạc.

|03 Thông số|Tiên và Thần, tâm 550/850 hoặc vành 350/550. Một thân chỉ nhận một vùng. Xem điều kiện R bên dưới. Bán kính tâm/vành 1,2/3 và 1,6/4. Hồi 16/14s.|

|05 Biến cố|Cấp 100, thường/Trấn Mạch/Phá Nhạc là 80/15/5% rồi 75/18/7%. Cần thực sự chạm tường để xét Phá Nhạc.|

**Tham chiếu:** R01 R03 R10; K K27 ([nguồn](references.md)).

**Cơ chế B:** Một kiếm từ thiên khung, chọn tròn hay quạt trước cast; sau tiếp xúc thật có thể tách đầu kiếm thành ba phi kiếm hoặc găm một cổ kiếm làm neo. Đây là phương án B thay cả bộ biến cố cũ, A giữ thẻ OPEN cũ.

**Biến cố:** T100 80/17/3; S100 75/20/5, một bốc sau tiếp xúc chính dương sống; Thường: trấn sơn; Hiếm: Tam Tinh tách phần lực dự trữ thành 3 đường; Cực hiếm: Trấn Thiên neo kiếm tại điểm va chạm, một xung khi hết hạn thay phần dự trữ. Nếu chọn không có nhánh hợp lệ mất phần đã phân bổ.

**Tiến hóa và chuyên tinh:** N không có. T: vùng tròn; S: quạt từ L50, neo có hình riêng; điều kiện F05 R18/R25 vẫn OPEN.

**Cộng hưởng, AI, đối trọng:** F21 có thể chọn neo hợp lệ làm điểm nhìn chiến thuật nhưng không thay nút/HP; F15 không nhận thêm pulse; đẩy thật theo địa hình, Boss typed. A giữ Trấn Mạch/Phá Nhạc hoặc B thay; không gộp.

**Choreography / Game Feel:** Mây mở .0–.5 → bóng hình tròn/quạt → cự kiếm giáng → đá vỡ theo hit → 3 mũi kiếm bung hoặc một cự kiếm găm, vệt dư tắt. Không kéo dài body do tail.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## F13 — Thiên Cương Kiếm Luân

**Nguồn cũ:** [Thiên Cương Kiếm Luân](../review/kiem.md#f13); Khiên dung lượng đặt mình/đồng đội, L50 thu nửa phần còn.

|03 Thông số|Đặt khiên lên mình hoặc đồng đội trong 4/6 ô, tồn tại 4/5 giây. Cùng nguồn chỉ giữ dung lượng còn lại lớn hơn. Khiên 180→260 / 260→380. Niệm 0,35, hồi thân 0,25, CD 15/13.|

|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|

**Tham chiếu:** R04 R11; K K15 ([nguồn](references.md)).

**Cơ chế B:** Biến dung lượng khiên thành 3/5 thanh kiếm hữu hình chia đều; mỗi thanh bị vỡ tương ứng dung lượng đã mất. Khi hết hạn hợp lệ, kiếm chưa vỡ có thể rời vòng thành phản kiếm thay vì giữ khiên. Không nhân full shield vào mỗi thanh.

**Biến cố:** T100 85/13/2; S100 80/16/4, một bốc tại lần hấp thụ dương đầu tiên của vòng. Thường giữ vòng; Hiếm: Toái Vũ, phần cuối của thanh vỡ thành 2 mảnh một hướng chia quỹ hiệu ứng riêng; Cực hiếm: Hợp Luân, kiếm còn nguyên hợp một thanh hộ vệ che một đòn kế tiếp thay cho phản kiếm. Không bốc khi không đỡ.

**Tiến hóa và chuyên tinh:** N không có; T 3 kiếm; S 5 kiếm, chọn hộ chủ/hộ đồng đội trước cast; L50 chuyển nửa dung lượng còn giữ đúng debit.

**Cộng hưởng, AI, đối trọng:** P22 chỉ nhận receipt chắn trên mình; P28 chỉ nhận thực đỡ cho bạn; F05 không nhận credit. Kiếm con không đẻ kiếm con, không dùng như F21 node. Đòn phản chỉ trong pool mới cần duyệt, không mặc nhiên đổi mọi khiên dư thành damage.

**Choreography / Game Feel:** Kim luân mở từng kiếm → quay chậm đọc được → một kiếm rạn/vỡ theo depletion → vỡ 2 mảnh hoặc hợp thành hộ kiếm → tắt từng vòng.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## F15 — Thiên Hà Kiếm Vũ / Kiếm Mộ

**Nguồn cũ:** [Thiên Hà Kiếm Vũ](../review/kiem.md#f15); Mưa 4/5 đợt, vùng cố định; L50 có hai lựa chọn cũ xung đột.

|03 Thông số|Đặt mưa kiếm cách 5/7 ô, bán kính 3/4. Vùng cố định, đợt đầu ngay lúc nhả, kiểm tra lại thân mỗi 0,6 giây. 4/5 đợt × 65→90 / 90→120 mỗi đợt. Niệm 0,45, hồi 0,35, CD 14/12.|

|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|

**Tham chiếu:** R04 R06; K K18 ([nguồn](references.md)).

**Cơ chế B:** Mưa kiếm có kiếm thực găm xuống thành 2/3 di vật vị trí đã rơi. Di vật tách ngân sách khỏi đợt cuối; không làm thêm damage vì chỉ nhìn thấy kiếm. Khi hết vùng, hoặc F20 đi qua hợp lệ, tiêu một lần để phóng/cắt đường. Lựa chọn mặc định nếu không muốn giữ di vật: mưa gốc.

**Biến cố:** T100 82/15/3; S100 76/20/4, một roll ở đợt đầu có hit. Thường mưa + di vật hữu hạn; Hiếm: Kiếm Mộ, các di vật dựng một làn kiếm nối tiếp thay đợt cuối; Cực hiếm: Cổ Kiếm thức tỉnh, một kiếm lớn phóng xuyên một hướng từ di vật, tiêu cùng ngân sách cuối.

**Tiến hóa và chuyên tinh:** N không có. T hai di vật, S ba; L50 chọn giữ đợt cuối hoặc di vật, L75 chọn hướng từ các vị trí thực, không dịch tâm miễn phí.

**Cộng hưởng, AI, đối trọng:** F20 tiêu di vật thay đường rạn cũ, P30 chỉ tiêu kiếm mộ nếu chọn mode riêng; một object_id một consumer; F21 không được tái tạo di vật. Rời vùng, phá di vật chặn phần chưa trả.

**Choreography / Game Feel:** Mưa từ trên xuống theo nhịp → kiếm cắm đất, bụi đất → cổ kiếm rung → kiếm bay hoặc hợp cổ kiếm → tàn mưa. Di vật dùng silhouette kiếm cắm, khác F21 trụ.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## F19 — Ngũ Hành Vô Tận Kiếm Hạp

**Nguồn cũ:** [Ngũ Hành Vô Tận Kiếm Hạp](../review/kiem.md#f19); 5 hệ đều 20%, nối 50%, lực giảm .72; hạp thật.

|03 Thông số|Tiên R19 · X 120 → 156,8. Thần R29 · 156,8 → 217,6. Niệm 0,45s, hồi thân 0,35s, CD 18/16s. Kiếm thứ n dùng X × 0,72^(n−1), tính từ n=1. Không giới hạn số lần bốc. Chỉ hẹn một lần kế tiếp, tách lịch khỏi đòn con.|

|05 Biến cố|Lần mở hạp luôn có một kiếm. Mỗi lần kiếm rời miệng hạp bốc độc lập một hệ, mỗi hệ 20%, đồng thời tung đúng một lần 50% để hẹn kiếm kế, kể cả khi kiếm này sẽ hụt. Mỗi kiếm mới lại giữ quyền đó. Không đếm theo số thân.|

**Tham chiếu:** R04 R07 R08; K K02 ([nguồn](references.md)).

**Cơ chế B:** Giữ tuyệt học này làm signature. Tách mode A giữ nguyên; B mở tương sinh thành quyền dung hợp: chỉ khi đã bốc quyền phóng kế, có hai hệ liên tiếp tương sinh và hạp/đích còn hợp lệ. Dung hợp thay đúng thanh kế (không thêm lần nối).

**Biến cố:** Mỗi kiếm vẫn 20% từng hệ và 50% nối, độc lập kể cả hụt; B: tại một cửa tương sinh hợp lệ/root 80% giữ đường, 17% Hợp Nguyên đổi hình thái thanh kế, 3% Ngũ Sắc kiếm năm dải vật liệu một đường; một roll/root, odds có điều kiện chứ không phải 3% mỗi cast. Không roll nếu không có thanh kế.

**Tiến hóa và chuyên tinh:** N không có. T giữ chuỗi gốc; S L75 mở nghiên cứu B; Tàng Kiếm 0.16s/nửa HP đối chiếu Hộ Hạp, chọn một trước trận.

**Cộng hưởng, AI, đối trọng:** Không tạo phản ứng Ngũ Hành toàn game; không nhân 5 lần D; Kim/Mộc/Thủy/Hỏa/Thổ gốc giữ trong A, B phải định nghĩa một typed profile thay thế trước duyệt. Không P02/P04/P30; phá hạp hủy chưa phóng.

**Choreography / Game Feel:** Hạp có nắp và lõi quay → từng kiếm vật liệu khác (kim loại/gỗ ngọc/nước/lửa/đá) → nhịp nhanh dần chỉ khi thật → hai hệ quấn vào kiếm kế → Ngũ Sắc silhouette rõ, không spam glow.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## F20 — Nhất Kiếm Đoạn Thiên

**Nguồn cũ:** [Nhất Kiếm Đoạn Thiên](../review/kiem.md#f20); Chém tuyến, rạn 25% khi qua F15, chuyển 30% lực.

|03 Thông số|Chém thẳng dài 7/10, rộng toàn phần 1,2/1,6. Khóa hướng trước nhả 0,3 giây. Mỗi thân một lần. 520→720 / 720→980. Niệm 0,8, hồi 0,55, CD 18/16.|

|05 Biến cố|Khi khóa đường đi qua vùng của F15 còn hoạt động, 25% mở đường rạn sau 0,45s. Chuyển 30% lực sang đường rạn cùng vị trí, hụt không hoàn.|

**Tham chiếu:** R04 R10; K K72 ([nguồn](references.md)).

**Cơ chế B:** Bạt kiếm một nhát có đường cắt tồn tại ngắn. Nếu qua di vật F15 được dùng thật, đường kiếm có thể đánh thức chúng thành một nhát cắt vuông góc hoặc hai đường cắt gấp khúc theo vị trí kiếm còn. Thay cơ chế rạn cũ chứ không cộng lên.

**Biến cố:** Ngoài F15: bình thường 100%, không roll. Có di vật hợp lệ tại khóa: T 75/22/3, S 75/20/5; thường chém đủ, hiếm rạn từ một di vật, cực hiếm hai di vật giao nhát thành đường cắt chéo. Dùng cùng 30% ngân sách chuyển và tiêu di vật một lần; thiếu di vật không được jackpot.

**Tiến hóa và chuyên tinh:** N không có; T một rạn; S hai đường cắt có thể đổi trục theo geometry; Bạt Kiếm L75 vẫn đánh đổi lock sớm/hồi thân, không đổi RNG.

**Cộng hưởng, AI, đối trọng:** F15 chỉ một consumer; P30 chỉ tính F20 primary, không tính rạn; tránh F01 multi-hit. Địch rời trục trước rạn thì hụt, không đuổi theo.

**Choreography / Game Feel:** Im lặng ngắn → bạt kiếm một đường mảnh → hit nặng rõ → vết nứt xuất hiện đúng .45s nếu biến cố → di vật rung và cắt chéo, không lag giả.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## F21 — Vạn Kiếm Lao

**Nguồn cũ:** [Vạn Kiếm Lao](../review/kiem.md#f21); Ba nút tam giác, địch qua cạnh trúng, đủ nút mới sập.

|03 Thông số|Ba nút cách tâm 3 ô, tâm cách người dùng tối đa 5. Tồn tại 5 giây, mỗi nút 12% HP tối đa chủ. Qua cạnh nguyên vẹn mới trúng. 110→160 mỗi lần qua, cách tối thiểu 1 giây mỗi đích. Hết hạn đủ ba nút mới sập gây 180→260 trong tam giác. Niệm 0,6, hồi 0,4, CD 20.|

|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|

**Tham chiếu:** R06 R09; K K24 ([nguồn](references.md)).

**Cơ chế B:** Giữ thực thể và phá nút. Sau lần qua cạnh đầu tiên dương trên một cạnh nguyên, kiếm trận có thể biến đổi cấu trúc hoặc cách sập, không biến thành vòng damage chung. Thay vì xoay mọi nút liên tục, cho một lần chuyển một nút nếu có điểm trống.

**Biến cố:** S100 78/18/4 một roll/root khi có crossing thật. Thường tam giác; Hiếm: Tam Tài chuyển một nút, hai cạnh mới chỉ xét lần qua sau khi đã báo; Cực hiếm: Thiên Lao, ba nút phóng ba kiếm hội tụ tại tâm thay đòn sập, dùng ngân sách sập; nếu nút chết mất hội tụ. Không gây hit từ cạnh dịch ngang qua địch.

**Tiến hóa và chuyên tinh:** N/T không có, S L1 tam giác; L50 mở thu nút như cũ; L75 mở rare dịch nút theo AI, không tái tạo nút.

**Cộng hưởng, AI, đối trọng:** F15 đặt vùng trong tam giác; F29 đánh pháp sư nhưng không tự kích crossing; có thể phá nút, không tường cứng, góc giao dedup, không reset CD đích do chuyển nút.

**Choreography / Game Feel:** 3 cổ kiếm cắm → dây kiếm khí nối → crossing lóe đúng cạnh → rare một nút bay sang điểm báo trước → sập tam giác hoặc 3 kiếm lao tâm.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## F27 — Vô Cực Liên Trảm (đề xuất thay Hư Không Vạn Kiếm)

**Nguồn cũ:** [Hư Không Vạn Kiếm](../review/kiem.md#f27); 3 đoạn lao, đòn kết 420, chưa RNG, trùng F03.

|03 Thông số|Khóa đích trong 6 ô, áp sát theo đường hợp lệ tối đa 6 ô, sau đó hai đoạn tối đa 3 ô mỗi đoạn, rộng 1 ô. Kết ở vị trí thật bán kính 2. Ba đoạn × 95→135 và kết 270→420. Niệm 0,35, mỗi đoạn 0,25, hồi 0,5, CD 22.|

|05 Biến cố|Không bốc thêm. Chỉ xét né tại chỗ trên tiếp xúc cho phép, kháng theo thẻ.|

**Tham chiếu:** R01 R10; K K01 ([nguồn](references.md)).

**Cơ chế B:** Kiếm Tu hóa thân thành một chuỗi liên trảm, liên tục tái định hướng tới thân hợp lệ gần điểm dừng; mỗi nhát là chuyển động thực và có contact riêng. Một mục tiêu cô lập được chém nhiều góc; nhiều đích phân bố theo trọng số giữ mục tiêu vs đổi đích. Không bất tử, không teleport, không chém xuyên tường. Tốc đánh ảnh hưởng nhịp trong khoảng giới hạn thiết kế, không làm mọc hit không trả giá.

**Biến cố:** S100 70/22/7/1 tại commit (một categorical): 5 nhát; Trùng Ảnh 5 thân +3 echo; Thiên Kiếm 8 thân +4 echo; Vô Cực 8 thân +9 echo +1 kết. 5/8/12/18 là số trình diễn tối đa, mỗi nhát chia quỹ riêng, không nhân 18 lần hệ số. Dừng sớm khi hard CC/mất target/path; đã trả echo hợp lệ theo luật root.

**Tiến hóa và chuyên tinh:** N/T không có. S L1 5 nhát, L50 quyền dừng kết sớm như cũ; L75 cho chọn ưu tiên Boss hoặc phân tán trước cast, không thay F03. Các rare unlock theo L, phần chưa mở gộp vào thường; L100 odds nêu trên.

**Cộng hưởng, AI, đối trọng:** Không tự tiêu E/P04/P02 mỗi nhát, không thêm né P09; F13 bảo hộ có thể giúp nhưng không miễn thương. P30 chỉ main F27 nếu một future candidate chấp nhận, mặc định không. A giữ F27 cũ hoặc B liên trảm; không thêm family 30.

**Choreography / Game Feel:** Kiếm rút .35 → liên chém nhiều góc theo tầm hợp lệ, camera giữ chiến trường → echo màu lạnh xuất hiện đồng nhịp → 1 nhát kết có impact riêng → thân trở về vị trí thật. Không screen shake liên tục. Cắt clip riêng cho 5/8/12/18.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.

---

## F29 — Vạn Cổ Kiếm Vực

**Nguồn cũ:** [Vạn Cổ Kiếm Vực](../review/kiem.md#f29); Vùng theo chủ, 5 phản ứng khi địch nhả active, Kính Kiếm 20%.

|03 Thông số|Kiếm vực bán kính 6 theo chủ trong 6 giây. Năm quyền phản ứng khi địch trong vùng nhả chiêu chủ động thù địch, mỗi lượt gốc một quyền. Mỗi kiếm 120→185, cách nhau ít nhất 0,35 giây, niệm 0,5, hồi 0,4, CD 24.|

|05 Biến cố|Mỗi quyền có 20% xuất hiện Kính Kiếm thay kiếm thường. Cùng một X, đi từ biên vào sau 0,25s, cắt đúng kẻ nhả. Không cấp thêm quyền.|

**Tham chiếu:** R07 R08 R02; K K18 ([nguồn](references.md)).

**Cơ chế B:** Đổi thành vực kiếm có 5 kiếm treo ở biên biểu thị 5 quyền. Mỗi lần enemy release hợp lệ một kiếm rời biên hoặc từ chủ; còn lại thấy rõ, không chờ queue. Bản rare cho hình phản chế khác, không vô hiệu hóa chiêu đã nhả.

**Biến cố:** S100 78/20/2 per consumed right, không phải per enemy hit. Thường một kiếm; Kính Kiếm từ biên qua điểm ghi; Cực hiếm: Kiếm Môn, một cặp kiếm từ hai góc chia một quyền và ngân sách, chỉ target nguồn; không thêm quyền. Giữ A 80/20 hoặc B 78/20/2.

**Tiến hóa và chuyên tinh:** N/T không có. S L50 ghi hướng, L75 chọn Tĩnh Vực hoặc theo chủ; giữ quyền cuối cho chiêu tụ dài như cũ.

**Cộng hưởng, AI, đối trọng:** F21 giữ biên, không cưỡng ép enemy cast; F06 hủy trước release thì không sinh quyền F29. P22 không nhận phản kiếm con, không P04. Đánh thường/ra khỏi vùng khắc chế.

**Choreography / Game Feel:** 5 kiếm dựng quanh biên → từng kiếm sáng báo hướng → một kiếm rời vòng; rare hai góc khóa giao → vòng trống tắt.

**Quyết định:** OPEN; không đổi source cũ. Chưa xác nhận coefficients, AI runtime, mastery/cost source hoặc cân bằng.
