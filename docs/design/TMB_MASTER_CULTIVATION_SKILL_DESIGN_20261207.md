# TÔNG MÔN BÁ ĐẠO — MASTER CULTIVATION & SKILL DESIGN
Date 2026-12-07 ICT | OWNER LOCK M01C–M14C | Design authority for skill research only
Baseline `0ecc0c55723c52f49346fe332ab8485e9c1fad16` | Draft PR #72 | ONE GAME | Web only

Owner explicitly approved all fourteen C choices. [Decision register](TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json) is the machine-readable record. This document is the scoped authoritative research contract referenced by existing [D16 master index](TMB_DESIGN_COMPLETION_MASTER_20261118.md), not a replacement product, branch, runtime schema, or second progress ledger. Latest explicit owner locks prevail; preserve D01–D15, D16/R24 and exact runtime evidence. **EXP/Core/Boss/+25 LOCK, ECONOMY FREEZE, VFX HOLD. No gameplay, Save, code/data, CI cancellation, main merge, Codex Cloud, art creation or gate activation.** Detailed mechanisms, coefficients and content acceptance remain pending.

## 1. Decisions and conflict resolution
| ID | Approved C direction |
|---|---|
| M01C | Tiến hóa họ kỹ năng xuyên suốt 30 đại cảnh, không thiết kế 30 bộ skill. |
| M02C | Giữ quyền học và sở hữu skill cơ sở; mở năng lực nâng cao theo mốc, không áp gate mới ngầm. |
| M03C | Khai báo cơ sở Tu Vi / Luyện Thể / Hybrid theo từng năng lực; hai tiến trình độc lập. |
| M04C | Pháp Thân là trạng thái thân thể; Pháp Tướng là hình thái biểu hiện, cơ chế riêng theo nhánh, không mặc định summon. |
| M05C | Pháp Vực chuyên biệt theo nhánh; Trận Tu có ưu thế bố trí, duy trì, tương tác trận pháp. |
| M06C | Đại Đạo là sự hoàn thiện công pháp, thần thông, Pháp Tắc và Đạo Lịch; không EXP mới. |
| M07C | Pháp Tắc chỉ đổi quy tắc hữu hạn có điều kiện, giới hạn, đối sách, giữ Core/Boss. |
| M08C | Giữ 12 trường phái / 36 nhánh; mỗi nhánh có vòng lặp, vai trò, điểm yếu thực sự. |
| M09C | Giữ họ/ID/tiền nhiệm Nhân–Tiên–Thần và A/B; tiến hóa có khác biệt cơ chế, không chỉ chỉ số. |
| M10C | Giữ tối đa 12 ô: 1 thường,1 thân pháp,4 chủ động,1 đại chiêu,5 nội tại; thiên phú dẫn xuất; 1 Chủ Tu+2 Phụ Tu. |
| M11C | Học qua nguồn hợp lệ, truyền thừa, thực chiến, tự ngộ, nghiên cứu; giữ kinh tế, thời gian, ownership/receipt. |
| M12C | Một danh mục cơ chế chung; mở rộng có tổng điều phối duyệt, không code riêng trái luật. |
| M13C | AI tự chiến đấu; không universal Mana/Nộ Khí/Kiếm Ý; trạng thái/bộ đếm hữu hạn nếu cần. |
| M14C | Chốt cơ chế, tiến hóa và runtime contract trước VFX; Studio V2, VFX HOLD. |

| ID | Conflict | Authority | Resolution |
|---|---|---|---|
| C01 | 3 hệ Kiếm–Thể–Pháp lịch sử vs 12 school/36 branch | M08C | 12 school là chuẩn nghiên cứu; không xóa hoặc tự map legacy. Giữ mọi source ID và lịch sử. |
| C02 | 11 ô cũ và mô hình D16 4 active incl mobility/ultimate vs runtime 12 | M10C | Runtime 1 basic+1 mobility+4 active+1 ultimate+5 passive; innate dẫn xuất, 3 ô công pháp riêng. Mô hình cũ là bằng chứng lịch sử, benchmark lại khi có thiết kế mới. |
| C03 | 30 đại cảnh vs 3 thế hệ skill | M01C,M02C | 30 mốc năng lực mang tính định hướng, không thêm node theo mỗi cảnh. Giữ đường học hiện hữu; không tước quyền hoặc grant tự động. |
| C04 | Mốc 1/11/21 R24 vs 21/25/29 công pháp và rare | M02C,M09C,M11C | 1/11/21 là required_realm trên 1408 route, không phải điều kiện duy nhất; 21/25/29 là công pháp stage. Rare có route/parent/receipt riêng; Vạn Kiếm rare A hiện r21, 40 practice, 2500 mastery, 480 contribution+192 LT, 288 ticks. Không tự chuyển r29. |
| C05 | Pháp Thân là đại cảnh Body 12 vs trạng thái combat | M03C,M04C | Pháp Thân cảnh giới là nền tảng; trạng thái cần nội dung/điều kiện rõ. Không thêm HP/summon tự động. Pháp Tướng có thể chỉ VFX, trạng thái hoặc summon thật theo hợp đồng. |
| C06 | A/B từng family vs runtime lineage toàn nhánh | M09C | Cùng family một node; runtime equip loại successor khác lineage trong cùng branch. Không tự cho mix A/B; bảo toàn học/mastery/history và switching ngoài combat. |
| C07 | D16 cũ rare r29+ benchmark vs source R24 | M09C,M11C | Benchmark lịch sử có giả định; runtime gate và earned receipt mới là quyền học; không diễn giải benchmark thành grant. |
| C08 | Khống chế/displacement/Pháp Tắc trong spec vs engine support chưa đủ | M07C,M12C | Phân loại SOURCE_CONSUMER / LEGACY_DESIGN_ONLY / PROPOSED / DEFERRED; không coi mô tả là live. Không sửa Boss hoặc Core. |
| C09 | Tài nguyên chiến đấu, hiệu ứng và kinh tế | M06C,M11C,M13C | Không tạo đường EXP Đại Đạo, Mana chung, phí mới hoặc tiêu Phù vật phẩm chỉ vì tên môn phái. Giữ R24 ECONOMY FREEZE. |
| C10 | VFX Human-first SOP vs năng lực mới | M14C | Không bãi bỏ SOP; thiết kế contract trước; native/art acceptance vẫn riêng, VFX HOLD. Không mở sản xuất Cửu Long. |

## 2. Ontology and progression laws
Kỹ → Khí → Ý → Tâm → Tướng → Vực → Tắc → Đạo is a design vocabulary, not eight extra levels, mandatory bars or a new stat tree. Raw power remains existing realm/body, Core, gear, roots, traits, bloodline, physique, skills and eligible techniques. Chủ Đạo is active school/branch, soft switching outside combat under existing lawful rules; no generic class level. Công Pháp is not a skill; a technique guides compatible learning and effects, not a free full kit. Đạo Lịch is meaningful history (valid practice, milestones, mastery, feats), not a generic multiplier. Grade/rarity, generation, realm and mastery are distinct. Five mastery milestones, six technique grades, 1 main+2 aux, permanent archive rights versus personal knowledge versus equipped effects preserved per D10. No new XP, cash, material, reward or fake receipt.

Both independent tracks have 30 major realms ×10 floors, 300 each. Global floor=(realm-1)*10+floor; no equality gate, no 31st realm, no Luyện Tâm track. Tu Vi/Body/Hybrid basis must be explicit per ability; do not silently gate a body-only character by matching Tu Vi. Existing Core G(r,f)=1.65^(r-1)*1.03^(f-1) untouched, minor floors automatic and major Tu Vi attempt explicit owner, body deterministic own conditions. No new mandatory boss or changed XP/rates. Ascension 10→11 and Thần Kiếp 20→21 are existing transition content directions, not new realms.

## 3. 30×2 realm ability map
Names and order are locked in Realm Ladder V2. Capability labels below are the approved **research direction**, not automatic buffs, actual runtime unlock, numerical balancing or grant. Branch reports explain meaningful differences, including consolidation-only realms; propose exact unlock/conditions separately. Existing ownership is protected.
| # | Tu Vi | Direction | Luyện Thể | Direction |
|---:|---|---|---|---|
| 1 | Phàm Nhân | Võ kỹ, binh khí, kiến thức nhập môn | Phàm Thân | Thân thể thông thường |
| 2 | Luyện Khí | Dẫn khí, phát linh lực ra ngoài | Luyện Bì | Chịu va chạm, bảo vệ thân thể |
| 3 | Trúc Cơ | Linh lực ổn định, hình thành ý thức chiến đấu đặc trưng | Luyện Nhục | Phát lực chủ động, hiệu quả võ kỹ |
| 4 | Tử Phủ | Điều khiển nhiều luồng linh lực | Dịch Cân | Chuyển lực, linh hoạt, thân pháp |
| 5 | Kim Đan | Ngưng tụ bản mệnh, tích lực và bộc phát | Đoán Cốt | Chịu trọng kích, phát lực mạnh |
| 6 | Nguyên Anh | Điều khiển linh lực từ xa bằng thần thức | Thông Mạch | Vận hành lực toàn thân |
| 7 | Hóa Thần | Thần niệm, dị tượng, phối hợp nhiều thành phần | Tôi Tạng | Chịu tổn thương, duy trì chiến đấu |
| 8 | Luyện Hư | Hư thực, biến hóa quỹ đạo và hình thái | Luyện Huyết | Huyết khí, sức bền, bộc phát |
| 9 | Hợp Thể | Cộng hưởng công pháp và kỹ năng | Khai Khiếu | Phát huy thể chất theo chuyên môn |
| 10 | Đại Thừa | Cực hạn Nhân thuật; chuẩn bị Độ Kiếp | Linh Thân | Thích nghi linh lực cao cấp |
| 11 | Nhân Tiên | Tiên thuật, chuyên hóa A/B | Kim Thân | Thân thể Tiên hóa |
| 12 | Địa Tiên | Cộng hưởng môi trường, địa mạch | Pháp Thân | Nền tảng đủ để lĩnh ngộ trạng thái Pháp Thân |
| 13 | Thiên Tiên | Dẫn thiên địa chi lực | Huyền Thân | Vận dụng thể lực tinh tế |
| 14 | Chân Tiên | Thần thông ổn định | Thánh Khu | Chịu tải thần thông |
| 15 | Huyền Tiên | Mốc Pháp Tướng chuyên biệt | Tiên Khu | Thích ứng Tiên thuật cao cấp |
| 16 | Kim Tiên | Củng cố bản mệnh thần thông | Chân Thân | Thống nhất thân thể và bản mệnh |
| 17 | Thái Ất Kim Tiên | Phối hợp nhiều hiệu ứng thần thông | Bất Hoại | Duy trì trạng thái hộ thể |
| 18 | Đại La Kim Tiên | Mốc Pháp Vực chuyên biệt | Thái Ất Kim Thân | Chịu tải nhiều tầng sức mạnh |
| 19 | Tiên Vương | Quy luật sơ khai | Đại La Kim Thân | Thích ứng áp lực Pháp Vực |
| 20 | Tiên Đế | Cực hạn Tiên thuật; chuẩn bị Thần Kiếp | Đế Thân | Cực hạn thể chất Tiên Giới |
| 21 | Thần Nhân | Pháp Tắc sơ khai, công pháp Thần bước 1 | Thần Khu | Thân thể cấp Thần |
| 22 | Chân Thần | Ổn định Pháp Tắc | Thần Cốt | Chịu tải thần lực |
| 23 | Thiên Thần | Kết hợp Pháp Tắc và thần thông | Thần Mạch | Vận hành thần lực toàn thân |
| 24 | Thần Quân | Tương tác/phá giải hiệu ứng quy luật | Thần Tạng | Duy trì thần lực |
| 25 | Thần Vương | Công pháp Thần bước 2 | Thần Tủy | Chiều sâu sức mạnh thân thể |
| 26 | Thần Hoàng | Thống nhất thần thông cùng hệ | Thần Khiếu | Vận dụng thần lực chính xác |
| 27 | Thần Đế | Hoàn thiện Pháp Tướng, Pháp Vực | Thần Thể | Thần thể hoàn chỉnh |
| 28 | Thần Tôn | Vượt giới hạn thông thường có điều kiện | Bất Diệt Thần Thể | Nền tảng bảo mệnh hữu hạn, không bất tử |
| 29 | Hỗn Độn Thần | Công pháp Thần bước 3 | Hỗn Độn Thần Thể | Thích ứng sức mạnh Hỗn Độn |
| 30 | Sáng Thế Chủ | Chứng Đạo, cực hạn Đại Đạo bản mệnh | Sáng Thế Thần Thể | Cực hạn Luyện Thể |

Nhân: foundational language, gradually deeper use. Tiên: successor A/B, divine manifestations and local domain where suitable. Thần: bounded rules, 21/25/29 technique stage, 30 Chứng Đạo. Luyện Khí phát khí; Trúc Cơ điều khiển; Kim Đan ngưng tụ; Hóa Thần phối hợp bằng thần niệm. Do not create 30 skill copies or conflate visual quantity with hits. 12 Body Pháp Thân, 15 Tu Vi Pháp Tướng, 18 Tu Vi Pháp Vực are anchor directions; exact admission (including Body-only alternative if appropriate) is open, no automatic unlock. Lower tier skills retain legitimate basic motifs: a Nhân skill named Vạn Kiếm or Cửu Long is not automatically a high-tier rule or summon.

## 4. Advanced power contract
- **Pháp Thân**: state on original actor, normally not summon. Body 12 foundation, eligible authored state only; clear start/end, source, condition, duration, tradeoff, HP ratio/absorption/mitigation distinction. No free healing from form toggles. No automatic immortal/invulnerable body. E.g. Bá Thể, Kim Cang, Huyết Chiến, Kiếm Cốt, Hộ Quân are proposed identities, not new registered IDs.
- **Pháp Tướng**: external manifestation of strength, candidate high-Tiên motif. Each declares CAST_VISUAL (no mechanics), OWNER_STATE (same actor), or TRUE_SUMMON (separate finite actor only with actual consumer). Sword, blade soul, moon/shadow, dragon/spear, celestial bow, vajra, solar/lunar, Gu spirit, talisman, constellation, soul seal, spirit beast are motifs only; no compulsory giant human avatar.
- **Pháp Vực**: caster's specialized finite zone; formation is authored placement/anchor/array. Formation remains superior in arrangement/maintenance/team interactions, not every branch owns a domain. Specify geometry world cells, owner, anchor/moving policy, duration, tick, target cap, entry/exit, stacking, break/end, source attribution. Early existing zones/arrays may remain; no new realm gate imposed on them. No infinite XP aura.
- **Pháp Tắc**: candidate primitive families Phá/Ngự/Trấn/Sinh/Diệt/Hư/Lực/Khế, NOT new registered global taxonomy. Specify exactly which authorized event/consumer step is affected, preconditions, max, duration, tier, ICD, counterplay, boss downgrade or hold. Never ignore all armor/control/phase rules or create infinite loops. Raw damage not hard-disabled just because effect tier lower.
- **Đại Đạo**: Định Đạo → Tu Đạo → Ngộ Đạo → Diễn Đạo → Hợp Đạo → Chứng Đạo; use actual Đạo Lịch, technique and learned skill history. One active branch/lineage according to existing ownership; no thirteenth school, universal new stat, EXP bar or automatic grants. 21 first bounded law /25 coordination /29 advanced /30 complete identity are design anchors. No four new loadout slots.

## 5. 12-school identity and 36-branch register
| School ID | Trường phái | Nhân | Tiên | Thần | Strength/tradeoff |
|---|---|---|---|---|---|
| sword | Kiếm Tu | kiếm khí, phi kiếm | kiếm trận, Kiếm Tướng | Kiếm Vực, Kiếm Đạo | linh hoạt; không vượt mọi chuyên môn |
| blade | Đao Tu | đao kình, trọng trảm | đao hồn, Thiên Đao | Phá Pháp Đao Đạo | bộc phát; cam kết thời gian ra đòn |
| dual_blade | Song Đao | tốc độ, liên thức | huyễn ảnh, liên trảm | Ảnh Đạo, Sát Đạo | cơ động; phụ thuộc vị trí và nhịp |
| spear | Thương Tu | đâm, quét, xuyên tuyến | thương hồn, Long Thương | Xuyên Pháp Thương Đạo | cận–trung, xuyên tuyến; cần hướng/đội hình |
| bow | Cung Tu | tiễn thuật, tầm xa | linh tiễn, Thiên Tiễn | Thiên Mệnh Tiễn Đạo | tầm xa; bất lợi khi bị áp sát; không thêm stat accuracy |
| fist | Quyền Tu | quyền kình, hộ thể | Pháp Thân, Kim Cang | Lực Chi Đạo | thể chất; hạn chế tiếp cận tầm xa |
| palm | Chưởng Tu | chưởng lực, nguyên tố | nhật luân, hàn nguyệt, sinh cơ | Hỏa/Hàn/Sinh Cơ Pháp Tắc | công thủ đa dạng; tùy nhánh |
| poison | Độc Tu | độc châm, tích độc | độc vực, cổ linh | Vạn Độc Pháp Tắc | tích lũy; cần thời gian |
| talisman | Phù Tu | phù thuật, phù ấn | phù trận, lôi/hỏa | Thiên Phù Pháp Tắc | bộc phát, hiệu ứng; phụ thuộc nhịp; không tự tiêu vật phẩm Phù |
| formation | Trận Tu | trận bàn, vùng hỗ trợ | liên trận, đại trận | Thiên Địa Trận Đạo | kiểm soát, hỗ trợ; phụ thuộc vùng |
| curse | Chú Tu | chú ấn, thanh tẩy | hồn chú, phong ấn | Nhân Quả, Hồn Đạo | suy yếu, hỗ trợ; phụ thuộc trạng thái và kháng |
| summon | Triệu Hoán | linh thể, khôi lỗi | linh khế, thần thú/hộ pháp | Vạn Linh Đạo | đa thực thể; vòng đời/cap hữu hạn |

Source branch names and A/B labels below are preserved. Loop descriptions are approved design directions to be developed, not proof of live consumers.
| Branch key | Nhánh | A | B | Candidate loop |
|---|---|---|---|---|
| sword/ngu_kiem | Ngự Kiếm | Vân Du | Kiếm Trận | điều khiển kiếm → bố trí → công kích |
| sword/sat_kiem | Sát Kiếm | Vô Ảnh | Đoạn Thiên | tìm sơ hở → dồn lực → kết liễu |
| sword/ho_kiem | Hộ Kiếm | Hộ Tâm | Thiên Cương | hộ vệ → đón đòn → phản kích |
| blade/cuong_dao | Cuồng Đao | Cuồng Tâm | Cửu Trùng | tích thế → trọng trảm |
| blade/tram_phach_dao | Trảm Phách Đao | Phách Ấn | Đoạn Thiên | đặt dấu → phá giải → bộc phát |
| blade/tran_dao | Trấn Đao | Thiết Quan | Thiên Sơn | trấn thủ → chịu áp lực → phản công |
| dual_blade/anh_nhan | Ảnh Nhẫn | Vô Tung | Thiên Ảnh | tiếp cận → đổi vị trí → truy sát |
| dual_blade/lien_hoan | Liên Hoàn | Nối Thức | Thập Nhị | nối thức → duy trì nhịp → kết chuỗi |
| dual_blade/huyet_nguyet | Huyết Nguyệt | Tàn Nguyệt | Táng Thiên | tích huyết thế → tiêu thụ → hồi phục |
| spear/pha_tran_thuong | Phá Trận Thương | Thiết Mạch | Vạn Quân | chọn hướng → xuyên tuyến |
| spear/long_thuong | Long Thương | Vân Long | Cửu Long | dẫn thương khí → hội tụ → xuyên phá |
| spear/ho_quan_thuong | Hộ Quân Thương | Đồng Tâm | Thương Bích | giữ đội hình → bảo vệ → ngăn địch |
| bow/liep_anh | Liệp Ảnh | Truy Hồn | Phá Tinh | đánh dấu → truy đuổi → kết liễu |
| bow/linh_tien | Linh Tiễn | Dưỡng Linh | Phá Không | vận dụng linh tiễn → công thủ linh hoạt |
| bow/thien_vu | Thiên Vũ | Liên Châu | Phúc Thiên | bố trí góc bắn → áp chế khu vực |
| fist/ba_quyen | Bá Quyền | Khai Sơn | Chấn Thiên | áp sát → trọng quyền → phá thế |
| fist/kim_cang | Kim Cang | Kim Thân | Bất Động | hộ thể → bảo vệ → phản chấn |
| fist/huyet_quyen | Huyết Quyền | Huyết Mạch | Huyết Hải | chịu tổn thương → chuyển hóa → phản công |
| palm/liet_duong_chuong | Liệt Dương Chưởng | Kim Ô | Phần Thiên | tích nhiệt → bộc phát |
| palm/han_ngoc_chuong | Hàn Ngọc Chưởng | Băng Tâm | Cửu Hàn | tích hàn → hạn chế hoạt động |
| palm/hoi_phong_chuong | Hồi Phong Chưởng | Dưỡng Mạch | Hồi Thiên | dưỡng mạch → hồi phục → cứu nguy |
| poison/doc_cham | Độc Châm | Thấu Cốt | Vạn Độc | tích độc đơn mục tiêu → tiêu thụ |
| poison/co_doc | Cổ Độc | Cổ Ấn | Phệ Giới | đặt cổ → duy trì → kích hoạt |
| poison/duoc_doc | Dược Độc | Thanh Mạch | Giải Ách | nhận diện độc → thanh tẩy → hỗ trợ |
| talisman/loi_phu | Lôi Phù | Dẫn Lôi | Cửu Thiên | dẫn lôi → tập trung → bộc phát |
| talisman/hoa_phu | Hỏa Phù | Hỏa Tâm | Phần Thiên | đặt phù → tạo vùng → kích nổ |
| talisman/phong_an_phu | Phong Ấn Phù | Thái Huyền | Phong Giới | đặt ấn → suy yếu → khóa hiệu ứng hợp lệ |
| formation/tu_linh_tran | Tụ Linh Trận | Tinh Bàn | Vạn Linh | bố trí → cộng hưởng → hỗ trợ |
| formation/phong_toa_tran | Phong Tỏa Trận | Bát Môn | Phong Tuyệt | định vùng → hạn chế → duy trì |
| formation/sat_phat_tran | Sát Phạt Trận | Địa Mạch | Tru Tiên | xây trận → dẫn địch → kích sát |
| curse/tran_hon_chu | Trấn Hồn Chú | Huyền Văn | Cửu U | khắc chú → hạn chế → trấn áp |
| curse/phe_linh_chu | Phệ Linh Chú | Dẫn Chú | Vạn Hồn | đặt nguyền → tích lũy → tiêu thụ |
| curse/ho_menh_chu | Hộ Mệnh Chú | Chính Ngôn | Thái Thượng | bảo hộ → thanh tẩy → cứu nguy |
| summon/kiem_linh | Kiếm Linh | Kiếm Khế | Hợp Nhất | liên kết → phối hợp → hợp nhất |
| summon/linh_thu | Linh Thú | Thú Khế | Vạn Thú | triệu hoán → chỉ huy → cộng hưởng |
| summon/khoi_loi_ho_phap | Khôi Lỗi Hộ Pháp | Thiên Cơ | Hộ Pháp | triển khai → hộ vệ → duy trì |

Use branch differences (role, distance, timing, risk, target geometry, setup/payoff, counterplay), not one common formula recolored. A/B differ tactically, neither strictly dominates by default. Do not equate Kiếm Tu Ngự Kiếm with Triệu Hoán Kiếm Linh, Hộ Kiếm with Trận Tu, Sát Kiếm with Sát Phạt Trận, or Hàn Ngọc with all control. The common 1–5 role scores shown in owner discussion are qualitative targets only, not balance coefficients; branch reports supply concrete scenarios.

## 6. Skill family and ownership contract
Current source 420 families, 2196 nodes, 36 branches, 12 schools; 204 cast master families, 216 passive/innate families (historical presentation taxonomy, recheck at branch intake). Per school 35 families (2 shared + 3×11), 183 nodes; sword verified separately. Preserve exact primary ID, family, parent/replacement, generation and lineage. 1 basic, 1 mobility, 4 active, 1 ultimate, 5 passive = 12 equipped; innate derived according to actual consumer, not free extra slot. Common slots unlock through existing rules; current sect training floors basic1/mobility2/active 1,3,5,7/passive 2,4,6,8,10/ultimate10 and immortal101/divine201 apply only relevant source path. Current R24 route required_realm distribution 270 r1,540 r11,598 r21; actual admission also opt-in, availability, source ownership, practice, costs and applicable mastery/parent conditions. 252 R24 techniques at r1/11/21/25/29; do not conflate with 84 original techniques or node count. Rare replacement must have completed personal durable study where required. No blanket rare r29 restriction, no free rare. One family active; A/B exclusivity at branch level per runtime; no new simultaneous lineages. Preserve learned history, valid source receipts, one main job, funded transactions, prior ownership. Existing Save compatibility proposal required if later gate changes approved. D16 historical reference runs not owner/runtime pass. Keep raw source values alongside proposals; do not overwrite.

## 7. Shared combat design contract
Use canonical Combat V2 stat registry/element matchup, one simulation authority and real cast events. World step .25s, world action factor1.5 applied once (not all timers), recovery .75s; team up to6, current combat 30 disciples/40 monsters/6 summon actors, default AoE cap3. These are current runtime limits, not global population or automatic limits for hypothetical new effects; any requested expansion is explicit decision, not authorization.
Each skill defines: actual primary ID/family/parent/lineage, basis, generation and grade, weapon/element, prerequisites/earned source, cast/start/commit/release/impact/recovery/CD, target selector/geometry in world units, projectile travel vs instant line, hit count and total/per-hit coefficient, duration/tick/ICD, stack cap/refresh, source-owner lifecycle, effect hit/resist/tier, boss behavior, AI priority/reselect/cancel, VFX contract, negative tests, cost/slot and provenance.
- Damage uses locked Core and existing order. No independent raw stat or extra XP. Separate true/fixed only if already explicitly authorized. Multi-hit proc budget and exact event IDs, no recursive reflection or follow-up.
- Guard vs absorb shield vs interception distinct. Actual HP damage/heal only; no overheal income, self-cost triggering enemy loss, repeated lethal protection, indefinite immunity or implicit resurrection.
- DoT/poison/burn owner, stack cap, interval, expiry/consume, actual damage; current poison owner cap5, Boss cap30 and tick1s where consumer applies. No infinite stacking.
- Control/cleanse/dispel: source tier Nhân/Tiên/Thần, accuracy/resist via existing channels, authored stack/ICD and lower-tier degradation, no permanent stun lock. Legacy spec envisages slow/root/stagger/interrupt/displacement; verify consumer before claiming available. Boss locks unchanged. Distinguish current engine support vs proposed geometry/conditions.
- Zones and summons finite, cleanup on expiry/death/cancel as authored, targetability and victory participation explicit. No fake target or loot/XP; decorative dragons/swords not actors.
- AI uses real role, distance, valid target, state, setup/payoff, timing and cost; no universal mana/rage. A branch-specific finite counter allowed only with meaningful benefit and explicit counterplay, UI and save/offline implications. No player microcontrol required. Preserve one committed primary action, secondary effect only when authorized.
- VFX contracts: 2D world isometric 25:13, actual cast/release/hit/status events, world anchor/target socket, facing, duration, scope, render layering and budget; no artistic hit invention. Material research not runtime. Existing SOP/native/owner gates remain; freeze VFX production until skill contract acceptance.

## 8. Research organization and acceptance
12 waves in this order: Kiếm, Đao, Song Đao, Thương, Cung, Quyền, Chưởng, Độc, Phù, Trận, Chú, Triệu Hoán. Three parallel chats, each owns one branch per wave; coordinator owns common skills and cross-branch arbitration. Same PR72 same branch, not three release branches or three code streams. Each branch result uses disjoint docs/design paths specified in its prompt. Fetch live HEAD each write; pin source read baseline; expected-SHA non-force commit; do not overwrite other's file. If lease fails re-read and rebase scoped files only. Coordinator updates shared master, D16 index and checkpoint/handoff; workers record handoff in their own research report; no competing shared status ledger. New branches start only after owner/coordinator accepts prior wave. Chat context is not automatic coordination. No implementation permission.
Research levels: R0 exact source manifest; R1 identity and 30×2 conditional progression (30 paired rows with independent gates); R2 every family and every node with exact original values, proposed mechanics and tradeoffs; R3 advanced power and A/B, build, AI, counterplay, ownership and source; R4 design validation and VFX semantics; R5 handoff and owner review. Use statuses VERIFIED_SOURCE, LEGACY_DESIGN_ONLY, PROPOSED, HOLD plus separate evidence/runtime test field; never use source inspection as LIVE/PASS. KEEP/REFINE/REWORK/HOLD per node with reasons. No deletion/ID renames, no new mechanics deployed. External lore/game reference if researched is citation and inspiration only, no asset copying, no unsupported claimed mechanics. Detailed numbers/gates/consumer additions need coordinator/owner approval.
Minimum acceptance each sword report: exact 59 branch nodes/11 families + reference 6 shared nodes/2 families; source coverage check (zero missing/duplicate/unexplained ID), 30 realm rows and 30 body directions, all 5 human casts, 5 passive and innate, A/B and rare wherever present, separate source coefficients vs proposal, non-overlap with other branches, 12-slot build, valid acquired inputs, independent Tu Vi and Body examples, same-tier and cross-tier scenarios, boss/anti-loop/AI/party tests as design scenarios (not native execution). VFX semantic manifest no asset production. Record blockers and proposed owner decisions, no approval by agent. After all three, coordinator reconciles 183 unique sword nodes = 177 branch+6 shared, performs school-wide review, asks owner to lock; 0/36 branch designs accepted at initial master commit.

## 9. Source pins and audit limits
Source baseline `0ecc0c55723c52f49346fe332ab8485e9c1fad16`. Blob SHA snapshot:
| File | Git blob |
|---|---|
| `docs/REALM_LADDER_V2_SPEC.md` | `a7a6f0744c8d4f5b5a950f094a315e511006d557` |
| `docs/BODY_CULTIVATION_V2_SPEC.md` | `6ac7fdf4654c45e35c061ebc97393e87030af894` |
| `docs/COMBAT_SKILLS_V2_SPEC.md` | `1975205ef4ce8387ec3a471a5c11f14f22e4dfb8` |
| `docs/CULTIVATION_PATH_V2_SPEC.md` | `0464e94cefd8d941c6d989a1dec2ced7cc674c95` |
| `docs/TECHNIQUE_V2_SPEC.md` | `aedd26ebc5894b97de419d70b35c79611a929aa9` |
| `docs/design/TMB_DESIGN_COMPLETION_MASTER_20261118.md` | `36538b613798c7416020e02f53ae3eed25c4252c` |
| `godot/data/presentation/pixel_fantasy_skill_atlas_v1.json` | `e595cf4e4dba932c7caaa17a0d50219a356ed9f8` |
| `godot/data/combat/r24_direct_skill_study.json` | `a6682220cf623698dbb7e5cf3fedbc8a00deae23` |
| `godot/data/combat/r24_earned_techniques.json` | `cbd6c6162b46eca51ae83b2df265a2e7bf1ba790` |
| `godot/data/combat/v63_sword_combat_catalog.json` | `091a54335feb8ed2b6d328974c0540ef0357c189` |
| `godot/src/simulation/combat/v63_human_skill_combat_system.gd` | `afa9ffce8f59d142eeb4ac58aa9034e57e46dbfd` |
| `godot/src/simulation/combat/map_battle_v2.gd` | `9076223b7309a71d89981c64c36fb46d8bf3ab27` |
Static source verification only, no Godot test or runtime/Save/asset/CI alteration. Source data must be re-read at each branch intake, not assume historical spec implements features. Prior D16 per-node audit A/B/C, coefficients, transmission and reference benchmark files remain valuable; do not redo bulk simulations just for count. This contract resolves design precedence; exact per-node semantics, unlocks, coefficients and runtime feasibility remain open. No full D16 closure claim.

## 10. SYSTEMS DESIGN REVIEW — 2026-12-07 — PROPOSED, NOT OWNER LOCKED
Owner requested review of the entire skill foundation using other games and game design methodology before regrettable expansion. This is a design amendment for review, NOT reversal of M01C–M14C or permission to implement. Audit pin `b53c4fbc9c43ea7b0a7b346b01c9ad15f229011b`; write baseline `b53c4fbc9c43ea7b0a7b346b01c9ad15f229011b`. Existing W01 prompts are valid for source audit and identity research, but do not finalize mastery, new unlock gates, numerical coefficients or common mechanisms until owner approves shared review. No cancellation of concurrent work, no gameplay/economy/Save/CI/VFX changes.

### 10.1 Experience-first design and researched comparisons
Reference research is document-based, not hands-on play or comparative performance testing. Use Mechanics–Dynamics–Aesthetics (MDA, Hunicke/LeBlanc/Zubek 2004) to work backwards from desired player experience, then validate actual interactions, rather than treat number of skills as quality. Desired experience: become a sect master, discover talent, nurture distinctive disciples across generations, form a self-sustaining team and recognize their accomplishments in combat. Player choices are strategic, not 30-character micro. Core loop: choose a disciple/goal → admit lawful study or training → assign a finite job and resources → observe real growth/actual combat → settle lawful rewards/receipts → inspect outcome → adjust build or next goal. Time, worker capacity and funds are opportunity costs already present. Progression cadence: short meaningful feedback (cast/action/study), medium build milestone, long realm/sect inheritance; no artificial daily chores, no exact pacing promises before real measurement.
| Reference | Observed documented mechanic | TMB lesson, not a copy |
|---|---|---|
| [MDA paper, AAAI 2004](https://aaai.org/papers/ws04-04-001-mda-a-formal-approach-to-game-design-and-game-research/) | Rules interact to create player experience | Prove systems work together, iterate qualitative and numerical tests |
| [Amazing Cultivation Simulator](https://store.steampowered.com/app/955900/Amazing_Cultivation_Simulator/) | cultivation laws, tribulation, disciple expeditions, formation pillar/auxiliaries | different progression needs; roles matter, sect enables individual growth |
| [Tale of Immortal](https://store.steampowered.com/app/1468810/_Tale_of_Immortal/) | breakthroughs and destiny choices; martial/spiritual, mind, motion, special and ultimate skills | skill roles and realm-linked choice, not 30 copies or direct ARPG control |
| [The Lost Village](https://store.steampowered.com/app/1963040/The_Lost_Village/) | sect construction, work/rest/cultivation, pills, artifacts, exploration, individual Dao features | integrate training and expedition with sect capacity, avoid disconnected modules |
| [Last Epoch official specialization](https://support.lastepoch.com/hc/en-us/articles/46363203944859-Skill-Specialization) | specialized skills natural cap20, skill trees, catch-up minimum level | cap size not depth; preserve investment, authored behavior and controlled catch-up |
| [Grim Dawn official character guide](https://www.grimdawn.com/guide/character/character-basics/) | dual mastery, skills/modifiers, items, competing skill-point investments | synergy and tradeoffs, not every modifier stacked automatically |
| [FFXII official Square Enix overview](https://www.square-enix-games.com/en_GB/news/2019-review-final-fantasy-x-final-fantasy-xii) | Gambit configurable automatic party behavior | concise role priorities and observable AI decisions, no complex programming burden |
| [RuneScape Dragonwilds Jagex skill guide](https://runescapedragonwilds.help.jagex.com/hc/en-gb/articles/33769638026641-Skills-and-the-Skill-Tree) | relevant activities award skill XP; visible milestones and up-to-99 skill progression | use-based progress and preview of next milestone, not arbitrary copied cap |

### 10.2 Evidence audit and design debt
At audit pin, parse 12 V63 combat catalogues (human/immortal/divine + sword/blade/dual_blade/spear/palm/formation/summon/curse/talisman): 2196 rows, 2196 unique primary IDs, 1044 basic/mobility/active/ultimate nodes, 776 cast nodes whose parent_skill_id is present. Parent comparison raw fields changed counts: damage_ratio 529, cooldown 518, cast_time 381, range 334, duration 207, projectile_speed 67, shape 13, target_limit 13, effect 10, hit_count 2. 751/776 preserve all four effect/shape/target_limit/hit_count. Changes overlap; raw metadata comparison does NOT rule out bespoke P1/P2/lineage consumers or new state interactions. This is a triage metric, not a verdict of 751 identical runtime skills. Each branch must audit actual consumer.
Runtime MAX_SKILLS_PER_DISCIPLE=12: 2 common +4 active+ultimate+5 passive equals all 12 equipable family slots within a branch; derived innate separate. Full kit has low within-lineage slot selection pressure; do not add 13th slot to fix it. Build agency from branch/lineage, mastery time, AI priorities, techniques, gear, synergy, situational use. If truly insufficient after pilot, explicit owner decision, not extra arbitrary skills.
Personal skill record level1/mastery_xp0. Both linked record_cast_mastery (V63HumanSkillCombatSystem) and detached settlement (V63PveMasteryReceipts) cap Human level12, others3; level=min(cap,1+floor(xp/100)); XP itself max1e6; detached XP delta1–1.3. Some derived equipped moves without learned record acknowledge but do not earn XP. Pending per actor256, historical per skill4096 constant; inspect actual receipt pruning/idempotency before longer progression. Technique mastery is separate 0/100/400/1000/2500 five-stage thresholds, active effect consumers and gates. R24 previous_mastery raw gates and 40 distinct practice/2500 rare example remain separate, not converted by UI level. Existing earlier learning path reads raw levels (e.g. human active7/ultimate4); changing scale requires audit of every reader, never silently reinterpret.
Illustrative counterexample, NOT runtime rate: at 1 XP per valid cast, 2s basic vs 40s ultimate and continuous eligible combat, 1000 XP requires 2000s=0.56h vs40000s=11.11h. Extending same 100XP/level to level100 requires9900 XP:5.5h vs110h active perfect cadence, not counting travel, cooldown setup, rest, targets or failures. This disparity is design issue, not measured TMB playtime. No blind cap expansion.
| Finding | Risk | Required closure |
|---|---|---|
| Per-node cap12/3 | tiny visible progress, repetitive successor restart | family vs node scope, bounded reward, migration |
| Equal XP per event | fast attacks dominate rare support/ultimate | measure meaningful opportunity, normalize fairly without double-count |
| All branch slots available | forced full kit, shallow choice | distinct lineages/role builds, tactical AI and technique/gear tradeoffs |
| 30 realms vs 3 generations | labels without milestones or 30 redundant copies | progression experience map + real access/use conditions |
| 751 stable raw semantic fields | stat-only evolution risk | per-node consumer evidence and identity-specific redesign |
| Archive vs acquired/learned/equipped | fake progression or inaccessible build | complete source→cost/time→receipt→consumer→outcome |
| D16 reference models vs actual battle | false balance confidence | paper tests + future exact-SHA actual play; keep Boss/EXP/Core locked |

### 10.3 Unified player/character/sect architecture
Do not create new independent growth tracks for every fantasy term.
- Tu Vi/Luyện Thể: vertical eligibility/core; independent 300-floor tracks, no free bonuses outside current authority.
- Chủ Đạo/lineage: identity, combat loop, choices; not another class level or permanent lock. Switching outside combat per existing rules, preserves learned history.
- Công pháp: 1 main+2 aux, cultivation and authored compatible modifiers/conditions; separate technique mastery, no duplicate effect from family mastery or all owned manuals.
- Skill family: one persistent knowledge/proficiency investment; node is distinct learned generation/lineage form, owns eligibility/cast behavior; mastery is competence, not automatically access. Gear/roots/traits alter allowed channels; no double multiplying Core.
- Sect: archive, mentor, real facilities/slots, funded resource/time investment; Sect knowledge not personal skill. Profession worker has value without needing all combat skills. No new mandatory currency or building. Distinguish practice while genuinely fighting from active study job; do not train in sect and hunt at same time. Existing D15 progression and D10/R24 source conditions protected.
- Outcome: PvE meaningful play, rewards/receipts, survival, feedback. Reinvest through existing lawful economy; do not solve master design with invented wage/price/loot/EXP.

### 10.4 Mastery candidate M15–M17
Recommend **Lv1–100 per family** as one persistent visible progress, rather than 100 independent levels per each of 2196 nodes. 420 families are content, not all must be learned. An active branch has 13 families (2 common+11 branch including innate), 12 equipped. New generation is individually learned and equipped; no automatic access at level thresholds. Maintain branch lineage exclusivity, exact predecessor and personal practice receipts. Skill level and five Sơ Học/Nhập Môn/Tiểu Thành/Đại Thành/Viên Mãn bands distinguish familiarity from generation. Proposed bands 1–20 /21–40 /41–60 /61–80 /81–100. Do not reinterpret current technique stages, grade or existing gate XP. Show one progress indicator in UI; no parallel mandatory mastery grind. For derived innate, review existing source, do not create a fake learned record/level or separate training job.
Comparison: A existing caps cheap but shallow; B independent100 supports specialization but repeats grind and 2196 authoring curves; C shared family preserves investment but requires auditable source aggregation and lineage competency proof. Recommend C pending approval; no Save edits. If later adopted use one authoritative XP representation; existing per-node raw XP/receipts remain protected for existing requirements until migration approved. Define deterministic migration from actual earned raw records, deduplicate cast IDs, do not sum copied/inherited XP, never award family and node magnitude twice; preserve old gate truth and ownership on reload. A/B mastery carryover not permission to use unlearned forms. If aggregation invalid or ambiguous, preserve state and HOLD. No retroactive loss.
Practice design: distinguish damage valid hits, effective healing, absorption, useful control, valid movement/target, valid passive study/trigger; one root action budget, no per-target/hit inflation, no self-damage/overheal/low-risk spam, no false offline battles. Normalize against expected meaningful opportunities of a skill class so low-frequency ultimates/support can progress comparably; use authored reference cadence and bounded credit, not elapsed time alone or cooldown reduction exploit. Candidate training with real work/mentor and available funding, existing lawful receipts. Measure practice rates across active jobs, opportunities, failure and wall-clock. Do not change Tu Vi/Body EXP, drop, money, enemy or CD to repair mastery. No new paid source authorized. Exact curve/cap/speed/catch-up not locked; pilot compare three curves at existing progression time budgets, preserve valid old thresholds.
Rewards: gradual modest improvement to ONE existing eligible channel (damage/heal/absorption/control reliability/other utility); no universal damage multiplier or Core change. Example only: 0–20% bounded relative own base magnitude by lv100, compare lower cap and diminishing curve in paper tests; not global coefficient. Qualitative authored milestone only if it changes meaningful behavior, not arbitrary +hit/range/area. No automatically stronger CC, overlapping stacking, CD→0, 100 individual skills. Full family Lv100 ≠ all forms learned; mastery plus current source/gate and branch readiness. Visible next milestone and reason locked.
 
### 10.5 Coherent ability pacing and advanced powers
Keep 30×2 approved direction from section3; specify at each major realm whether unlock, refine or consolidate; not all 30 open a new mechanic. Use macro stages (early foundation: r1–3; specialization: r4–6; complete Human: r7–10; Tiên evolution:11–14; manifestation/domain anchors15–20; Thần law:21–25; completion26–30), exact access remains individual proposal. Body12 independent, not Tu Vi12 gate. Old basic skill entitled earlier remains lawful; early visual motif can be minimal, fully authored high-tier functionality requires real eligibility. Gate relation: realm/basis AND owned eligible form AND authored conditions AND source/mastery where appropriate. Not mastery100 requirement for every realm. No permanent cap based on starting quality; no requirement to master all 12 skills before progressing. Do not introduce a new resource at every milestone. Pháp Thân/Tướng/Vực/Tắc/Đại Đạo attached to actual learned ability or technique, classify visual/state/actor/zone/rule, lifecycle, source and counterplay. See section4. A realm that only refines is meaningful when outcome and next target visible.
 
### 10.6 Build and AI vertical slice — Kiếm Tu (candidate, not branch approval)
Maintain source names/lineages: Ngự Kiếm Vân Du/Kiếm Trận, Sát Kiếm Vô Ảnh/Đoạn Thiên, Hộ Kiếm Hộ Tâm/Thiên Cương. 59 nodes per branch+6 common. For a disciple same realm, actual choices: lineage, time spent mastering one signature vs broad basics, 1+2 technique synergy, gear, tactical policy, teammates. Do not assume gear/technique obtained. No extra slots, generic shared resources or free mastery. A/B branch-wide lineage constraint maintained.
| Stage | Example of intended experience / actual question |
|---|---|
| Phàm Nhân→Luyện Khí | starter basic, learn one useful action by genuine available source; no requirement for second worker or Boss; retain existing legal early spells |
| Trúc Cơ→Kim Đan | choose Ngự/Sát/Hộ via eligible path; one basic setup/payoff or defensive loop, determine whether focusing mastery or cultivation is worth time |
| Nguyên Anh→Đại Thừa | complete baseline role; each active has a distinct tactical reason, not five damage buttons; same-realm specialist team handles relevant encounter better than blind all-DPS in some scenarios, no scripted win |
| Nhân Tiên→Tiên Đế | learned A/B successor changes tactical choice; mastery retained if M15C approved; manifestations/zones finite and readably tied to actual events |
| Thần Nhân→Sáng Thế Chủ | finite Pháp Tắc condition; complete Daodao identity without ignoring boss rules or +unlimited damage; visible history and specialization |
Ngự Kiếm example (proposal): Phi Kiếm Truy Ảnh = reliable ranged pressure, Kiếm Vũ Hồi Phong = clustered opportunity, Tứ Phương Phi Nhận = aligned targets, Kiếm Quang Hồi Chủ = conditional follow-through/recovery distinct from first skill, Vạn Kiếm Quy Tông = high-impact setup payoff. Vân Du emphasizes mobility/reselection, Kiếm Trận formation position; any new mark, retarget or zone consumer proposed not live. Sát Kiếm finds openings and invests committed timing, not same ranged loop. Hộ Kiếm chooses ally pressure and guards/conditional counter, not permanent tank immunity. Exact node coefficients and trigger semantics pending branch research.
AI policy examples (not runtime): role priority (focus target/keep range/hold formation/guard endangered ally); ultimate policy ready vs valid high-value window, finite wait fallback (no infinite holding); heal/shield prioritize eligible actual missing HP/threat, no duplicate application; retreat/reposition within existing movement rules, no new teleport. Player sets coarse policy or preset; AI uses actual facts and explains why skill not cast (CD/range/condition/target). All per-node proposals declare trigger, priority, fallback, target selector, cancel/recovery, counterplay and event budget. No manual 30-hunter Gambit programming. Shared vocabulary must be approved before all waves.

### 10.7 Validation, scope and decisions
Design proof before scale: one full school with both lineages, 183 exact nodes (177 exclusive +6 common), 30×2 ability matrix, end-to-end legal learning/source and cost/time map, mastery curve sensitivity, team counterplay, AI choice and UI narrative. Use existing D16 R4–R7 offline model evidence as reference not proof, no redundant 76k scenarios for show. Test small discriminating cases: same realm+gear at low/high mastery; realm vs mastery independent; longCD vs basic equal opportunity; learned predecessor vs unlearned successor; saved high-level owner; branch switch/cold reload without duplication; static passive vs trigger; partial/overheal/shield; one target vs 3; moving/interrupted; Boss unchanged; 6 party support/30 hunters budget; novice/master/mentored; funded job schedule and no circular input; actual display timing .25s, 1.5 world pace once. Compare actual event semantics, expected useful contribution and observed choices, not DPS alone. Exact acceptance thresholds and benchmark scenarios owner-reviewed, then future Godot/Web authorized separately. Research complete when coherent, not just 2196 rows.
- **M15 — Mastery scope (PENDING, recommend C)**: A: keep node 12/3 caps; B: each node 100 independent levels; C: 100 family mastery levels shared across generations; retain node learning and branch practice gates. Research a family display level from one authoritative progression ledger; no double XP or automatic successor ownership; preserve legacy raw XP and existing gate units pending approved migration.
- **M16 — Practice and progression pace (PENDING, recommend C)**: A: constant XP/cast only; B: time only; C: meaningful practice receipts normalized by eligible opportunity/cadence, limited training/mentoring options. No penalty for long-CD support/ultimates, no idle or overheal XP; measure accepted event rate, wall-clock time, job tradeoff, 4096 history and bounded storage.
- **M17 — Mastery rewards (PENDING, recommend C)**: A: only damage; B: new ability every level; C: modest bounded numerical improvement + 5 competence bands + authored qualitative milestones. One effect budget per family, no generic multiplier on Core, no duplicated passive/mastery effects, no compulsory new mechanic every milestone. All thresholds and caps candidate.
- **M18 — Build agency and AI (PENDING, recommend C)**: A: auto use all whenever ready; B: add more skill slots/trees; C: retain M10 and branch lineage, meaningful priorities, tactics, technique/gear synergy, opportunity cost of mastery. No manual micro or new slots; propose 2-3 role policies with actual observable effects; same-realm A/B choices and fallback, no mandatory one-of-each school.
- **M19 — Realm milestones (PENDING, recommend C)**: A: every realm unlock new effect; B: only raw stats except wave boundaries; C: coherent capability tiers with consolidation realms, existing lower forms preserved. Use approved 30x2 map, visible milestone, actual eligibility and source, qualitative effects only where fit, avoid automatic buffs or a third realm track.
- **M20 — Sect progression and inheritance (PENDING, recommend C)**: A: manual study independent of sect economy; B: new mandatory currency and facility chain; C: link existing archive, study, practice, mentor, Tông chủ choices and funded time/stock. One main job, D10/R24, no price/rate change, legal new recruit catch-up proposal via existing mentoring/qualified training; avoid mandatory grind loop.
- **M21 — Advanced power and readability (PENDING, recommend C)**: A: new systems and bars for each; B: decorative only; C: limited advanced behavior attached to existing node/technique, shared primitive catalogue and concise UI. Pháp Thân same actor; Tướng visual/state/true summon explicit, Vực finite, Tắc bounded, Đại Đạo completion identity. Explain one source, one state, one resolution channel, no hit inflation.
- **M22 — Validation before scale (PENDING, recommend C)**: A: author all 36 immediately; B: start art from names; C: vertical-slice design and quantitative paper tests of one complete school first, then owner approves research standard for remaining waves. W01 source audit may proceed; no branch design acceptance until shared mastery/AI/gates locked; no runtime/VFX until authorization.
No M15–M22 owner choice inferred. Preserve M01–M14. W01 audit/identity work can proceed; common progression design is pending, no final branch acceptance or art production. The coordinator updates all three briefs after approval, not parallel conflicting definitions.


## 11. MASTER GAME DESIGN LAB — 2026-12-07 (OWNER REVIEW)
Owner rejects +20% mastery cap at Lv100; supersedes only the example in §10.4, not locked M01–M14. [Detailed M15–M22 lab](TMB_MASTER_GAME_DESIGN_LAB_20261207.md) · [paper model](TMB_MASTER_GAME_DESIGN_LAB_MODEL_20261207.mjs) · [results](TMB_MASTER_GAME_DESIGN_LAB_RESULTS_20261207.json). Read pin `c62a4e9a3286a94820ceef545333b1218535472f`; 183 exact node IDs, 35 families, 160 R24 routes, 30 realm pairs; 360 paper cases, 12/12 model/static assertions. Proposal family100, XP curve p1.65, eligible reference 120/120/160/180/140h, damage max ×2.5/4/5, non-damage channel budgets, catch-up HOLD for Sword pending real consumer, no mastery realm hard gate. Source labels Sát/Hộ conflict noted; no rename. **All M15–M22 pending owner approval, W01 0/36 accepted**, no gameplay/Save/EXP/Core/Boss/economy/VFX or workflow changes. Paper results are not runtime acceptance. Next: owner strength/pacing/lineage review, then reconcile W01 reports.


## 12. ULTRA MASTERY LAB — owner B research (2026-12-07)
[Report](TMB_ULTRA_MASTERY_LAB_20261207.md) · [model](TMB_ULTRA_MASTERY_MODEL_20261207.mjs) · [summary](TMB_ULTRA_MASTERY_RESULTS_20261207.json). Inherits c161a6dd and exact source f0f2843912a19ca6db88c51bf3c582df05d25fa2. 5730 synthetic timeline cases + 350 isolated packets, 12/12 offline assertions. Compare old20, Master 2.5/4/5, Grandmaster 3.5/6/8, Ultra 5/8/10 reward p=.85 and 1.35; recommend Ultra p1.35 as power ceiling candidate, not locked, explicit same-tier burst/short-duel warning and Grandmaster fallback. Locked Core/DEF used, no generic ATK multiplier, no non-damage scaling by damage cap. No native proof, real enemy HP/AI/gear/technique or boss validation. M15–M22 remain pending; W01 detailed node review required. No runtime, Save, EXP/Core/Boss/+25, economy/VFX/CI changes or main merge.


## 13. GRANDMASTER owner A — W01 coordinated design (2026-12-07)
Owner selects the M17 damage envelope: basic ×3.5, active damage ×6, ultimate damage ×8, reward exponent 1.35. This supersedes §§10–12 illustrative damage recommendations only; prior evidence retained. [Canonical Grandmaster scoped design](TMB_GRANDMASTER_SWORD_DESIGN_20261207.md) · [decision register](TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json) · [offline QA](TMB_GRANDMASTER_SWORD_DESIGN_QA_20261207.json). W01 three branch-exclusive reports and exact node manifests + six common references cover all 183 nodes/35 families and 160 declared R24 routes. M01–14 locked; M15/16/18–22, utility, display labels, individual node mechanics and actual guard/rare/burst counterplay remain pending. 0/36 owner accepted; design only, no gameplay, Save, EXP/Core/Boss, ECONOMY/VFX/CI or main change. Current implementation status only in CURRENT_CHECKPOINT.


## 14. W01 Grandmaster final review — owner ballot (2026-12-07)
The owner requested final design review following 52b1cd59. [Existing W01 coordinated design §10](TMB_GRANDMASTER_SWORD_DESIGN_20261207.md#10-final-review-candidate--owner-gate) is the scoped final-review authority; its per-node `final_review` fields distinguish proposed base/timing/guard/passive/AI/learning changes from unchanged source and historical candidate fields. [Original register](TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json) holds the M15–M22 ballot; only M17 Grandmaster damage caps ×3.5/6/8 p1.35 are selected. 22 new static/paper assertions and 6048 paired counterplay fixtures are design evidence, not combat runtime proof. Other rules and proposed node deltas pending, Sword mentor/two rare guard routes/persistent advanced mechanics HOLD. No gameplay/Save/LOCK edits, no automatic branch acceptance or next wave. Current progress only in CURRENT_CHECKPOINT.


## 15. Realm-first W01 depth research — 2026-12-07
Owner requested qualitative 30+30 progression before FINAL. [Existing W01 coordinator §11](TMB_GRANDMASTER_SWORD_DESIGN_20261207.md#11-total-realm-cultivation-deep-design--realm-first-research) is the scoped realm-first design: 180 lineage-stage trajectories, 90 independent Body-role cases, 183 exact source refs and 15 optional bounded advanced modes; [crosswalk/QA](TMB_GRANDMASTER_SWORD_REALM_DEPTH_20261207.json) contains 23 new static/paper checks and 90000 independent track-floor pairs. It does not replace the realm ladder or existing node manifests. [Register](TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json) holds RD01–09 pending, M01–M14 locked and M17 damage caps selected, previous M15–22/explicit node deltas remain pending. No advanced mode automatically learned, no new skill or runtime, no Save/LOCK/CI change. Source VERSION2 25%×29 vs historical variable chance doc flagged without modifying. Owner review realm-first before node reconciliation or other schools; current status only in CURRENT_CHECKPOINT.


## 16. TOTAL SKILL ATLAS — quantitative source + redesign candidate (2026-12-07)

**One interactive master atlas:** [TMB_TOTAL_SKILL_ATLAS.html](TMB_TOTAL_SKILL_ATLAS.html) (download the HTML from GitHub and open locally; no game executable, no external API or dependency). Source pin `f60e5d607f2cd3a5e85c9ced478195f4b5055213`; inherits `15040021`. It projects the existing catalogues, not a new runtime registry. Every exact source ID, family, lineage, generation, slot, effect, numeric payload, source reference, predecessor, acquisition route, animation and VFX reference remains distinguishable from PROPOSED output. 2196 nodes/420 families/12 schools/36 branches, 1408 exact R24 study routes, 252 R24 +84 legacy technique rows, 159 archive codices/492 matching node references. Exact source level is Human 12 and advanced 3 for learned records; proposed mastery100 per family/M15–M16 pending; 180 innate derived nodes have no personal level, 48 higher common forms are derived. 201600 non-innate level projections (not independent mastery families), 1976400 offline anchor×level evaluations, 17 offline assertions including JavaScript parse and minimal DOM initialization. No actual browser screenshot, native runtime or game Save QA in this packet.

### Real defects in data/structure, not automatic runtime permission
- All authored caps are ≤3: 1830 rows cap1 (includes non-target utility), 20 cap2, 346 cap3. 1615 successors retain effect/shape/cap/hit signature, 259 AoE successors retain cap, only six increase raw cap. 190 exact numeric-signature groups/507 rows and 141 of 215 A/B comparisons flagged for contextual review; no automatic deletion or proof that a whole branch is inferior. `V63HumanSkillCombatSystem.MAX_TARGETS=3`, `MapBattleV2.MAX_TARGETS_AOE=3`, Formation cap3, Immortal/Divine and Summon validation/records cap3. Changing data alone cannot implement higher caps. No validator/consumer changes in this task.
- Proposed generation/realm anchor cap table at Lv100 (existing multi-target forms only, not automatic ownership; Human maximum R10/Tiên R20/Thần R30):

| Class | R1 | R5 | R11 | R15 | R18 | R21 | R25 | R29 | R30 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Single | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 |
| Line specialist | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 10 |
| Wide active | 3 | 4 | 5 | 6 | 7 | 8 | 10 | 11 | 12 |
| Wide ultimate | 3 | 4 | 6 | 8 | 10 | 12 | 14 | 16 | 18 |

Other ordinary/line/control/zone/support classes use the exact embedded profile arrays. Current source single-target skills stay single; support same party cap6; summon owner/actor constraints unchanged. Candidate mastery cap growth follows Lv1/40/80 milestones, never below source cap. Geometry and target membership still required; extra target falloff .65/.45/.25. Per-target direct ratio split across authored hit count; zone pulse and summons have distinct semantics. 74 proposed area base-ratio tradeoffs against existing single-role reference; no selected Grandmaster cap change. All numeric alternatives are design, not owner acceptance of existing W01 §10/RD01–09 candidates. Explicit candidate fields, source baseline and side-by-side filters in atlas.

### Attribute audit and direction
Source ten CombatStatsV2 types and canonical Kim→Mộc→Thổ→Thủy→Hỏa→Kim counter chain ×1.25 favorable/.85 unfavorable; other matchups unity, five mutations not new cycle. Resistance separate (remaining damage). Source tags 874 Kim,349 Thổ,253 U Minh,194 Mộc,177 Hỏa,124 Phong,118 Lôi,107 Thủy; zero Băng/Dương in 2196 source nodes. V63 Root V2 exact calculations and conditional preview checks exist; DEFAULT OFF and persisted standard preview override omits `spiritual_root_v2`; no verified full live activation. Root matching effect/mastery/resistance not same thing as target elemental counter. Four exact Hàn Nguyệt/Dương Ấn ultimate/rare same-ID conditional Băng/Dương mode candidates are HOLD, require actual awakened relevant mutation and proven compatible learned form/consumer (Dương own eligible remaining DoT). No automatic conversion or universal reaction/crit/mana system. Existing Root V2 locked values not changed. References and lessons from Guild Wars 2 AoE, Path of Exile Chain/AoE support, Amazing Cultivation Simulator Five Elements and Genshin KQM reactions are embedded with links. They guide geometry, meaningful tradeoffs and ownership, not copied game numbers.

### User-facing workflow and scope
Filter school/branch/generation/element/effect/audit issues, source vs proposal, realm and mastery level. Select skill for 100 levels, 30 realms/family path, source/candidate damage per hit and target, source CD/range/radius/power, advancement/route and techniques/codex, two-node comparison, CSV export (filtered, 100 levels, or single node 30×100). Hypothetical ATK/DEF/resist and Root V2 toggle explicitly separate from actual runtime. Audit flags expose problematic progression instead of adding duplicate nodes. 50 rare source gaps HOLD; no invented fees, sources or grant. Read [decision register](TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json) AT01–AT05; all new alternatives pending. Existing M01–M14 locks and M17 selected envelope stay, M15–22/RD01–09 open. SOURCE authored / PROPOSED design / PARTIAL runtime audit / HOLD activation, 0 of 2196 individually LIVE-verified in inherited audit (not evidence that no skill works). No gameplay, Save, EXP/Core/Boss/+25, ECONOMY FREEZE, VFX HOLD, CI, main merge. Current status only in CURRENT_CHECKPOINT.
