# SSC06 — SIMPLE SWORD DESIGN CRITIQUE
2026-12-19 ICT | owner A | SSC05 13675cdd, source 13675cdd2631250fc5f176a4b92a36bf499730de PR72 draft. Conceptual adversarial critique and revised proposals, not owner approvals. Historical exact 12 selected remain authority pending explicit delta ballots; no gameplay/Save/data/asset/CI/economy/LOCK/HOLD/merge/Codex/new Studio. Fees PARKED. 
## 1. Evidence and scope
Read SSC05 29 cards including technical sections, SSC04 inherited, TSS review/mastery and CG-D05, CF02 owner decision, existing project director/AGENTS/registry/checkpoint. Prior source evidence map_battle_v2.gd 805–884 and v63_sword_skill_combat_system.gd 200–213 (SSC05 at 901ee42c) identifies old max-active-range/branch and busy/hold constraints; not fresh runtime evidence. Existing harness connector-only routing; no CLI execution claim. No external research restart; inherited SSC04/05 game studies. This is a gameplay concept critique, not VFX review/production. No numerical scores presented as facts. 
Criteria per family: player immediate identity and observation; designer niche, independent value, age evolution, tradeoff and overlap; AI observable condition, legal geometry, target selection and failure fallback. Verdict KEEP = SSC05 core proposal retained (not blanket approval of old/new exact parameters), ADJUST = meaningful refinement, REPLACE = replace core of SSC05. Counts 10 KEEP, 15 ADJUST, 4 REPLACE. 
## 2. Major flaws
- SSC05 simplified away distinct play in some late families: P14 only dead targets, P16 stat-like prep boost, F29 reacts only to caster, P30 conditional fusion without payoff. Avoid replacing every stat with extra hits. 
- F01/F03/F27 must have different locomotion/commitment; F05/F13/F29/P22 reactive overlap; F10/F11/F15/F20/F21 shape and persistence overlap. Revised F13 moving orbit, F29 domain-origin, F11 no default push, F21 closure baseline. 
- ALL learned passives automatic per CG-D05. At max learned/mastered state, passive lists do not differentiate disciples; previous build examples misleading. Profile choice, active repertoire, legitimate gear/stat specialization and contextual play are differentiation. Do not add passive slots/points or assume scarce learning forever. Active count OPEN; prove at same mastery/gear and also different legitimate gear. If equal-mastery builds converge, revisit choices (owner approval), not silent passive disable. 
- SSC05 F05 card erroneously says P22 takes unblocked HP hits and F13 shield; conflicts with SSC05 P22 actual evade and F13 offensive. This packet explicitly corrects candidate interfaces (P22 evade, F13 autonomous orbit, F05 own guard before any lawful shield), no runtime change. 
- SSC05 F07/P12/P04 incompatible if learned auto P04 disappears; fix by authored form composition, not additional passive slots or hidden disabled state. F08 plant gratuitous and redundant with F15; remove in candidate, keep distinct return.
- P28 continuous world boundary missing: proposal reset on lawful end of hunt and return/recovery, not per kill. Still HOLD until source+Save authority and owner vote. F19 potential long-tail CPU: finite p<1 and schedule only next shot, exact p/decay/lifetime/perf OPEN, no invented target cap.
## 3. 29-card critique and decisions
All entries below are authoritative proposal deltas over SSC05 only after owner selects; exact historical docs immutable. Common CG-D01–05 and CF02 retained: local mastery L1–100 per age, prior age100 + lawful new source, realm cap, previous complete form retained, no free acquisition, .25s E floor, actual legal geometry/no arbitrary AoE max3, actual owner/generation/phase, guard before shield, pre-release interrupt only. Fee PARKED. Learning R gates reproduced from SSC05/TSS; not grants, F11 prereq open. No exact rates/coefficients/CDs/timing/geometry/odds/skill count selection. Milestones can be scalar when justified; no automatic L50 mode or forced rare.

### E — Thường thức Kiếm Tu · ADJUST
- **Source / gate:** R1/11/21; SSC05 E; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Ba profile tốt nhưng P04/P12/F07 chồng quyền biến hình; Vô Ảnh quá phụ thuộc hit rate.
- **New recommended concept:** Giữ kiếm cầm tay, Vô Ảnh và ngự kiếm P12 là ba profile loại trừ nhau trước trận. Đòn thường không tự sinh thêm root. P04 thay hình thức, F07 đổi hỏa và dạng thường; định rõ biến thể hợp lệ.
- **Age / mastery / specialization:** Nhân kiếm thật; Tiên kiếm khí; Thần Vô Ảnh chuyên tốc hoặc giữ form cũ; P12 mở tầm xa theo tuổi. Không chốt tỷ lệ mới. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI tiếp cận tầm E thật nếu không có chủ động phù hợp; ranged không đứng ngoài tầm E chỉ vì F10 có tầm xa. Vô Ảnh đổi tầm/lực lấy tốc, không miễn phí.
- **Visible identity and interaction:** Dáng cầm kiếm vs điều kiếm, nhịp khác nhau rõ; F07/P04/P12 cùng một root; P02/P07/P24 chuẩn hóa cơ hội theo thời gian.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

### F01 — Liên Kiếm Phá Giới · ADJUST
- **Source / gate:** R1/11/21; SSC05 F01; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** 1/3/5 nhát dễ giống F27; đánh khiên có thể ít giá trị ở farm.
- **New recommended concept:** Liên trảm tại chỗ, nhát cuối chuyên phá chắn thật. Vẫn có sát thương thân hợp lệ khi địch không có chắn. Thiên Kiếm thay nhát cuối, không thêm cả chuỗi.
- **Age / mastery / specialization:** Nhân một nhát phá thế; Tiên ba nhát; Thần năm; tiến hóa tăng nhịp và thế kết thúc, không biến thành lao qua địch. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI ưu tiên địch có chắn hoặc địch đủ bền trong tầm; không ép quay vòng tìm target; hủy nhát chưa nhả khi mất điều kiện.
- **Visible identity and interaction:** Một thế kiếm cố định và nhát cuối rõ. P02 xuyên giáp cá nhân không trùng phá chắn. STUN100 và RNG cũ là comparator lịch sử, không tự bỏ/giữ số.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

### F03 — Yến Hồi Kiếm Bộ · ADJUST
- **Source / gate:** R3/13/23; SSC05 F03; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Nhiều nhát lao tới làm mờ vai trò thoát hiểm và giống F27.
- **New recommended concept:** Một lần thân pháp thực sự qua đường hợp lệ, có một đường chém. Tiên có thể trở về nếu cần; Thần có thể chọn điểm kết thúc xa nguy hiểm hơn trong phạm vi đã cấp, không phải liên trảm.
- **Age / mastery / specialization:** N lướt; T quay lại tùy tình huống bằng phần chuyển động đã cấp; S điều chỉnh điểm kết thúc, giữ các form học được. Số đoạn và timing cũ cần đối chiếu khi duyệt. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** Ưu tiên vị trí an toàn khi nguy hiểm, tiến gần khi ngoài tầm, không lướt vô lý vào vùng địch. Không i-frame, không đi xuyên tường, không giả sử biết sát thương tương lai.
- **Visible identity and interaction:** Nhìn thấy đệ tử đổi vị trí. P18 tạo ảnh một lần sau dịch chuyển thực; F27 ưu tiên tấn công nhiều pha, không trùng vai trò.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

### F05 — Hoành Kiếm Hộ Thể · ADJUST
- **Source / gate:** R5/15/25; SSC05 F05; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Một phản kích cuối ổn nhưng AI có thể tích phòng thủ thừa, taunt cũ làm sai vai trò.
- **New recommended concept:** Tự đỡ đòn thực tế và trả một kiếm khi kết thúc, từ phần lực thực được ngăn chặn theo ngân sách duyệt sau. Không khiêu khích mặc định, không bảo vệ đồng đội.
- **Age / mastery / specialization:** N thủ thế; T tăng cơ hội bắt đòn; S cho phép phản kiếm theo hình rộng hoặc tập trung khi có lực thực, cùng quỹ; nếu không có lực chặn không phản. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI dùng trước áp lực quan sát được, không chỉ khi máu thấp. Kết thúc hồi thân theo luật; địch có thể chờ/thay mục tiêu. Không hoàn CD vì đỡ hụt.
- **Visible identity and interaction:** Kiếm chắn ngang, phản kiếm có hướng; né trước guard, guard trước shield; P22 chỉ né; F13 không còn phản kích khi mất HP.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

### F06 — Trảm Pháp Kiếm · KEEP
- **Source / gate:** R6/16/26; SSC05 F06; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Ngắt niệm là bản sắc rất tốt; đừng thêm meter/đòn con cho đủ độc đáo.
- **New recommended concept:** Giữ đúng cơ chế cắt kỹ năng trước lúc nhả, sát thương đường kiếm độc lập; không hủy phép đã nhả. Không thêm biến cố mới.
- **Age / mastery / specialization:** Giữ mốc tiến hóa/chuyên tinh đã chọn theo thẻ cũ; hướng cắt duy trì/xuyên ở tuổi sau là cơ chế có giá trị, không tự sửa timing. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** Ưu tiên pending cast còn đủ thời gian để tiếp xúc thật; khi không có caster dùng như đòn nhanh nếu không cần giữ; boss miễn ngắt vẫn nhận lực hợp lệ.
- **Visible identity and interaction:** Tụ lực địch bị cắt mới hiển thị đứt mạch; P16 không tự sửa thời điểm ngắt của F06; giữ nguyên authority đã chọn.
- **Decision:** KEEP, OWNER_REVIEW; no coefficient or implementation approval.

### F07 — Hỏa Kiếm Nhập Thân · ADJUST
- **Source / gate:** R7/17/27; SSC05 F07; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Khóa với P12 khiến học ngự kiếm làm bỏ một active; P04 chồng hình thái.
- **New recommended concept:** Hỏa nhập kiếm áp dụng cả ba profile: thường cận thành cung hỏa, Vô Ảnh hỏa kiếm ngắn nhanh, P12 phi kiếm hỏa có điểm tiếp xúc bùng nhỏ từ phần lực sẵn. Khi P04 đổi form, dùng form hỏa tương ứng, không cộng hai AoE đầy đủ.
- **Age / mastery / specialization:** Nhân lưỡi hỏa; Tiên cung hỏa hoặc phi kiếm hỏa nếu học P12; Thần duy trì bản sắc profile, không tăng cả tốc/tầm/lực miễn phí. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI dùng nếu có cửa sổ đánh E hữu ích; không dùng khi đang rút hoặc sắp hết thời gian tiếp xúc. Hỏa matchup là đánh đổi.
- **Visible identity and interaction:** Vũ khí và đường chém biến đổi, không chỉ đổi màu. P07 vết bỏng vẫn độc lập; đúng một cơ hội từ E primary; bảng form còn phải chốt.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

### F08 — Phi Kiếm Hồi Quang · ADJUST
- **Source / gate:** R8/18/28; SSC05 F08; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Lưu kiếm găm đất chỉ để P30 có nguyên liệu, trì hoãn return làm suy yếu bản sắc và trùng F15.
- **New recommended concept:** Bỏ Lưu Kiếm khỏi ứng viên SSC05. Kiếm bay ra và quay về, Tiên thu theo vị trí chủ thay đổi, Thần có thể chỉnh một đường về hợp lệ. Lượt đi/về là phần lực đã chia. Giữ bản R2 chính xác làm comparator, không cần găm đất.
- **Age / mastery / specialization:** N trực hồi; T hồi quang thích ứng; S một lần đổi trục nếu học. Mọi mốc và Tam Hồi lịch sử cần vote riêng nếu thay đổi; đề xuất không thêm lượt thứ ba từ RNG. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI chọn đường đi có ích và đón đường hồi theo vị trí thật, không chạy chỉ để tạo đường kiếm; đường về có thể hụt.
- **Visible identity and interaction:** Hai quỹ đạo khác nhau thật. Không P30, không P14 homing cho đường kiếm xuyên cố định; P18 từ thân pháp chứ không từ phi kiếm.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

### F10 — Bách Kiếm Quy Tông · KEEP
- **Source / gate:** R10/20/30; SSC05 F10; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Đủ bản sắc, dễ bị yếu nếu coi như mưa kiếm F15 hoặc cự kiếm F11.
- **New recommended concept:** Giữ chính xác R2/BC01: lệnh hội tụ, các cụm kiếm trả theo phần lực, một kết thúc; biến cố elip hoặc cự kiếm theo thẻ. Không gắn resource mới.
- **Age / mastery / specialization:** Giữ 9/18/36 kiếm hiển thị, nhóm trả lực và tiến hóa đã chọn; không thay hệ số hay timing. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI ưu tiên mục tiêu bền/cụm địch hợp lệ; không chọn nơi chỉ đẹp; thực tế có thể hụt/gián đoạn theo thẻ.
- **Visible identity and interaction:** Kiếm từ không trung hội tụ, không găm đất như F15 hay giáng một kiếm đơn như F11. Loại khỏi P14/P30/P16 chỉnh ngắm mới mặc định.
- **Decision:** KEEP, OWNER_REVIEW; no coefficient or implementation approval.

### F11 — Cự Kiếm Trấn Sơn · ADJUST
- **Source / gate:** R11/21; F05 prereq OPEN; SSC05 F11; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Đẩy lùi không mặc định tốt: đẩy quái khỏi F15/F21, boss miễn dịch, AI khó phối hợp.
- **New recommended concept:** Một cự kiếm giáng vào tâm vùng, lực trọng kích ở lõi và lực thấp hơn ở vành, loại trừ nhau. Không đẩy lùi mặc định. Có thể giữ old push alternative khi owner muốn, nhưng không thiết kế synergy dựa trên push.
- **Age / mastery / specialization:** T một tâm/biên rõ; S mở vùng tâm hoặc thay hình trước trận nếu có đánh đổi thực; không thêm kiếm găm. F05 prerequisite vẫn cần vote. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI nhắm tâm mục tiêu bền hoặc cụm địch; ưu tiên giữ quái trong vùng đồng đội, boss miễn CC không làm mất damage.
- **Visible identity and interaction:** Một nhát rơi rất nặng, khác F10 nhiều cụm và F20 đường dài. P16 chỉnh ngắm trong lúc tụ nếu đủ điều kiện; không P30.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

### F13 — Thiên Cương Kiếm Luân · REPLACE
- **Source / gate:** R13/23; SSC05 F13; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Nhận HP hit mới phóng kiếm là phản kích thứ ba; build sống sót tốt lại ít dùng, ranged đứng ngoài cũng vô nghĩa.
- **New recommended concept:** Kiếm luân xoay quanh chủ, mỗi thanh kiếm quét trúng địch trong đường quay một lần rồi tan. Thanh chưa dùng có thể hợp kiếm P30. Không cần bị đánh, không chắn, không auto phóng khi hết hạn. Chọn melee orbit là mục đích; kiếm hết hạn chưa chạm thì mất quyền.
- **Age / mastery / specialization:** Tiên có vòng kiếm nhỏ, Thần nâng số kiếm hoặc vùng quét có đánh đổi; prior 3/5 chỉ comparator; hình học thật, mỗi kiếm tối đa một paid contact event có thể có nhiều mục tiêu chỉ nếu authored; không tick mỗi frame. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI kích hoạt khi có địch gần hoặc sắp đi vào tầm quét theo vị trí/di chuyển quan sát; không dùng khi đang đứng xa. Không dí theo địch vô lý chỉ để tiêu kiếm; đối thủ có thể tách khỏi vòng.
- **Visible identity and interaction:** Vòng kiếm là vùng công kích di động theo chủ; biến mất khi đã đánh. F05 phòng thủ, P22 phản né; P30 tùy chọn trước contact; không P12 bắt buộc.
- **Decision:** REPLACE, OWNER_REVIEW; no coefficient or implementation approval.

### F15 — Thiên Hà Kiếm Vũ · KEEP
- **Source / gate:** R15/25; SSC05 F15; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Mưa kiếm có găm kiếm là đủ hay nếu quyền còn lại không được nhân đôi; trùng F10 nếu chỉ đếm số kiếm.
- **New recommended concept:** Giữ SSC05: mưa kiếm cố định, phần cuối tồn tại thành kiếm găm tự xuất kích nếu có địch hợp lệ. P30 thay cho lượt phóng, không cộng thêm.
- **Age / mastery / specialization:** Tiên mưa kiếm + phần cuối; Thần cải thiện vùng/phân bố kiếm thật. Số wave, kiếm và thời gian OPEN, không lấy số lượng là toàn bộ tiến hóa. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI thả vào nơi mục tiêu có khả năng ở trong vùng theo trạng thái hiện tại; đối thủ ra khỏi vùng/phá kiếm; boss đứng yên vẫn dùng được.
- **Visible identity and interaction:** Mưa rơi theo vùng rồi kiếm còn trên đất; F10 hội tụ động, F13 đi cùng chủ, F21 biên. Không ép F20.
- **Decision:** KEEP, OWNER_REVIEW; no coefficient or implementation approval.

### F19 — Ngũ Hành Vô Tận Kiếm Hạp · KEEP
- **Source / gate:** R19/29; SSC05 F19; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Signature RNG hay nhất nhưng nếu chỉ khác màu/ATK thì ngũ hành thiếu ý nghĩa; đuôi chuỗi cần cân bằng.
- **New recommended concept:** Mỗi kiếm rút một hệ có hiệu quả đã thiết kế khác nhau (Kim xuyên giáp, Mộc hồi theo HP thực, Thủy làm chậm, Hỏa trả lực theo thời gian, Thổ phá chắn), tiếp tục bằng draw độc lập. Các hiệu quả cũ là comparator chưa chốt; không thêm phản ứng toàn trường.
- **Age / mastery / specialization:** Tiên có hạp hoàn chỉnh; Thần cải thiện khả năng chọn hướng/duy trì hợp lệ hoặc chất lượng thanh kiếm, không nâng đồng thời mọi rate/lực. Không thêm jackpot ngoài đuôi chuỗi. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** Mục tiêu hợp lệ theo line, hạp bị phá hoặc chủ chết dừng. Chỉ hẹn một lần bắn tiếp; continuation p phải <1, lực decay r và thời hạn/điều kiện dừng phải chứng minh workload hữu hạn; không áp trần tùy tiện.
- **Visible identity and interaction:** Chất liệu/hành vi ngũ hành khác nhau thật, thanh nào phát huy đúng tác dụng mới biểu diễn. Không P30 lấy quyền chưa rút, không proc nội tại theo mọi kiếm.
- **Decision:** KEEP, OWNER_REVIEW; no coefficient or implementation approval.

### F20 — Nhất Kiếm Đoạn Thiên · ADJUST
- **Source / gate:** R20/30; SSC05 F20; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Đòn chém dài đơn thuần có thể giống F06 nếu chỉ tăng damage/tầm.
- **New recommended concept:** Một kiếm pháp tụ lực rồi cắt thẳng toàn tuyến, lựa trục qua nhiều địch; phần lõi tập trung lực với đường rõ, không ngắt niệm đặc biệt, không vùng tồn tại gây thêm hit. Thần có thể chọn đường hẹp xuyên xa hoặc rộng ngắn nếu thực sự cần build.
- **Age / mastery / specialization:** Tiên một tuyến; Thần chuyên tinh tầm-vùng đánh đổi, không mở cả hai miễn phí; không cự kiếm giáng như F11. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI chọn trục tốt từ mục tiêu hợp lệ, chốt hướng trước nhả trừ P16 cho phép một chỉnh; bị CC/mục tiêu dịch chuyển có thể hụt.
- **Visible identity and interaction:** Một đường kiếm liền, dư âm không damage. F06 nhanh hẹp interrupt, F20 chuẩn bị lâu và AoE tuyến. Không yêu cầu kiếm găm.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

### F21 — Vạn Kiếm Lao · ADJUST
- **Source / gate:** R21; SSC05 F21; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Chỉ gây khi đi qua biên khiến Boss đứng yên gần như vô dụng; ba node có thể làm quá tải AI.
- **New recommended concept:** Ba kiếm tạo biên cắt khi địch thực sự qua biên. Nếu cả ba còn sống lúc kết thúc, một nhát hội lao đánh vùng bên trong, dùng phần lực đã dành sẵn. Phá node làm đứt cạnh và hủy hội lao, không khóa vô hạn.
- **Age / mastery / specialization:** Thần L1 đủ vòng đời biên và hội lao, các mốc sau cải thiện một tham số hữu ích, không buộc thêm cơ chế. Tầm/kích thước/HP/thời gian OPEN. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI đặt quanh địch hoặc đường di chuyển hợp lệ; boss đứng trong vùng nhận hội lao nếu còn đủ node; địch phá node hoặc ra ngoài; không ép boss di chuyển.
- **Visible identity and interaction:** Biên thật, node vỡ thấy cạnh tắt; cuối hội lao khác mưa kiếm. Node cấu trúc không dùng P30.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

### F27 — Vô Cực Liên Trảm · ADJUST
- **Source / gate:** R27; SSC05 F27; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Đổi target nhưng nếu spam lao vào cùng Boss chỉ là F01 kèm chuyển động; nguy cơ AI tự sát.
- **New recommended concept:** Chuỗi hữu hạn thật, ưu tiên đổi sang địch hợp lệ gần nhất sau mỗi nhát; khi chỉ có một Boss, dùng chuỗi chém quanh các vị trí hợp lệ hoặc tại chỗ nếu không có điểm hợp lệ cho di chuyển, không chạy vòng bắt buộc. Kết thúc bằng một nhát riêng trong quỹ. Không tự kéo dài vì RNG.
- **Age / mastery / specialization:** Thần L1 có chuỗi chính; mốc thành thạo cải thiện chọn target, độ an toàn và kết thúc; không mặc định tăng 5/8/12/18. Số pha/tầm/timing OPEN. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** Mỗi bước kiểm tra đường và nguy hiểm quan sát; nếu không còn mục tiêu chấm dứt phần chưa nhả. Không miễn thương, không teleport, không lặp hit mỗi bước.
- **Visible identity and interaction:** Nhịp di chuyển và đổi địch rõ; F01 đứng chém chắn, F03 thân pháp một nhiệm vụ; P18 tối đa một ảnh mỗi root.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

### F29 — Vạn Cổ Kiếm Vực · REPLACE
- **Source / gate:** R29; SSC05 F29; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Phản kích khi địch dùng chủ động quá hẹp, trùng F06/F13/P22, kỹ năng cuối không xứng tầm.
- **New recommended concept:** Dựng kiếm vực có các linh kiếm cố định. Khi chủ và mục tiêu cùng ở trong vực, đòn thường có thể xuất phát từ thanh kiếm sống gần mục tiêu nhất nếu hợp lệ, thay cho xuất kiếm từ tay. Chỉ một origin cho toàn root, không sinh lượt đánh mới; nếu không có origin hợp lệ thì dùng E bình thường. Vực không tự đánh, không phản kích, không chắn đồng đội.
- **Age / mastery / specialization:** Thần L1 vực đổi nguồn E; tiến hóa thành thạo cải thiện phạm vi/thời gian/độ bền theo ngân sách sau, không thêm số lượt E. Đặt kiếm vực có chi phí cơ hội so với active tấn công trực tiếp. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI chọn origin hợp lệ tại mỗi commit E theo khoảng cách/LOS/ràng buộc tầm của profile; chủ/mục tiêu phải trong vực, origin và đường không xuyên tường, không chuyển origin sau commit. Không giữ đòn chờ node. Địch phá kiếm, rời vùng hoặc đẩy chủ ra ngoài.
- **Visible identity and interaction:** Kiếm xuất từ trụ thật thay cho tay; chủ ra lệnh. Dùng chung profile/P04/F07 trong bảng hình thái một root; không tăng tốc, không tự cấp tầm ngoài vực; P30 không ăn node; P18 ảnh một đòn phụ khác hẳn. Rủi ro source-origin và E balance cần duyệt, phương án cũ là alternative.
- **Decision:** REPLACE, OWNER_REVIEW; no coefficient or implementation approval.

### P02 — Kiếm Huyệt · ADJUST
- **Source / gate:** R2/12/22; SSC05 P02; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Debuff ngẫu nhiên + xuyên giáp thường chỉ là stat, nhanh đánh hưởng lợi quá mức; stack cũ rối.
- **New recommended concept:** Khi chủ đánh trúng mục tiêu hợp lệ và huyệt chưa có/đã hết, mở một huyệt riêng trong thời hạn; ưu tiên gate xác định theo thời gian, không roll mỗi hit. Các đòn trực tiếp tiếp theo của chủ khai thác xuyên giáp; không đánh dấu đồng đội hưởng miễn phí, không hướng/stack.
- **Age / mastery / specialization:** Nhân huyệt đơn; Tiên giữ huyệt ổn định lâu hơn; Thần tăng hiệu quả hoặc tốc độ mở lại trong giới hạn. Không cần tiến hóa thay cơ chế mọi passive. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** Đánh Boss lâu hiệu quả rõ, farm quái chết nhanh lợi ích thấp; không tìm góc hay giữ combo. Gate/mark refresh không thể vô hạn, exact OPEN.
- **Visible identity and interaction:** Vết sơ hở nhỏ và một cue xuyên giáp; F01 phá chắn không trùng giáp. P04/F07 chỉ một primary, projectile hợp lệ có thể mở.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

### P04 — Kiếm Tâm Thông Minh · ADJUST
- **Source / gate:** R4/14/24; SSC05 P04; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Song/Tam/Quy dễ thành RNG số hit; không thể để F07 hoặc P12 làm passive đã học mất tác dụng.
- **New recommended concept:** Đòn thường đôi khi biến kiếm thức: Song hai đường gần nhau, Tam mở quạt, Quy hội tụ tập trung. Một cơ hội chuẩn hóa thời gian, một draw ở commit, dùng quỹ form riêng đã duyệt, không nhân toàn bộ D theo số thanh. Có biến thể cận/nhanh/xa và hỏa; nếu chưa học form tương ứng, dùng E thường chứ không mất đòn.
- **Age / mastery / specialization:** Nhân mở Song; Tiên Tam; Thần Quy. Chuyên tinh tùy chọn Tập Trung hoặc Phân Quang chỉ nếu tradeoff đủ, không ép thêm FULL. Odds/gate/geometry OPEN. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI nhắm theo hình học form thực, không reroll theo số địch; ordinary vẫn tốt nếu hiếm không nổ. Vô Ảnh không được hưởng same rate per hit.
- **Visible identity and interaction:** Form ảnh hưởng đường và mục tiêu chứ không chỉ VFX; P12 đổi profile, F07 áp hỏa, F29 chọn origin; P02/P07/P24 chỉ receipt chính.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

### P07 — Hỏa Tâm Tàng Kiếm · KEEP
- **Source / gate:** R7/17/27; SSC05 P07; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Lửa cháy hữu ích cả boss; ignition lúc hồi máu có đặc điểm riêng. Tránh nhầm thành anti-heal toàn phần hoặc thêm damage gấp đôi.
- **New recommended concept:** Giữ vết bỏng có quỹ hữu hạn và nếu địch thực hồi máu thì trả phần còn lại ngay; không ngăn hồi máu nếu chưa được cấp, không trả cả quỹ lần hai. SSC05 bỏ biến cố địch nhả chiêu/chết là delta cần duyệt.
- **Age / mastery / specialization:** Giữ core, N/T/S cải thiện quỹ/thời hạn/gate; không ép mỗi cảnh giới thêm elemental reaction. Exact R2 lịch sử còn hiệu lực trước delta. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** Tự vận hành trên primary đủ điều kiện, không cần F07, có giá trị đánh Boss kể cả không hồi máu. Rate gate chuẩn hóa; địch chết xử lý phần dư theo lựa chọn sau.
- **Visible identity and interaction:** Vết linh hỏa nhỏ, bùng đúng heal; F07 hợp tự nhiên nhưng không phụ thuộc; không gây vụ nổ lan ngoài luật.
- **Decision:** KEEP, OWNER_REVIEW; no coefficient or implementation approval.

### P09 — Lưu Ảnh Kiếm Bộ · KEEP
- **Source / gate:** R9/19/29; SSC05 P09; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Né tại chỗ đơn giản, có thể không đặc biệt một mình, nhưng là nền phòng thủ hợp lý; không cần ép thêm proc.
- **New recommended concept:** Giữ SSC05 né trực tiếp có điều kiện, không dịch chuyển thật và không tự cộng damage. Bỏ source-specific bonus R4 là delta chủ duyệt; P22 mới biến né thành phản kích.
- **Age / mastery / specialization:** N/T/S tăng mức né theo đúng typed stat/curve, không thêm 3 cấp RNG. Không coi mọi DoT/field là dodgeable. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI không làm gì để kích; né theo luật, tác dụng rõ nếu bị nhắm, kẻ địch dùng loại hit không né được vẫn có đối trọng.
- **Visible identity and interaction:** Tàn ảnh tại chỗ, dấu né thật; P18 không nhận receipt này, P22 phản chính attacker. Không giả iframe.
- **Decision:** KEEP, OWNER_REVIEW; no coefficient or implementation approval.

### P12 — Ngự Kiếm Thức · KEEP
- **Source / gate:** R12/22; SSC05 P12; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Một trong các lựa chọn build tốt nhất, nhưng range quá tốt nếu không đánh đổi; không được biến melee thành sai lựa chọn.
- **New recommended concept:** Giữ hướng true ranged E 4/6 cũ, không có đòn cận đồng thời. Đánh đổi lực/nhịp/khả năng quét cận tùy proposal; người chơi chọn profile trước trận, không passive slot.
- **Age / mastery / specialization:** Tiên 4, Thần 6 theo hướng đã chọn; actual projectile speed, force, interval, practice OPEN. Học tuổi sau vẫn giữ form trước. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI giữ khoảng cách hữu ích, không chạy khỏi địch mỗi tick; dùng E nếu hợp lệ dù địch áp sát. Cần reconcile old preferred_offensive_range=max active.
- **Visible identity and interaction:** Vũ khí bay thật, P14 dẫn đường, F07 hỏa phi kiếm, P04 có ranged forms; F29 vùng đặc biệt thay origin, không tăng free range ngoài vực.
- **Decision:** KEEP, OWNER_REVIEW; no coefficient or implementation approval.

### P14 — Lưu Quang Chuyển Kiếm · REPLACE
- **Source / gate:** R14/24; SSC05 P14; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Chỉ đổi target chết/biến mất gần như vô dụng khi đấu Boss một mục tiêu.
- **New recommended concept:** Phi kiếm có thể bẻ hướng một lần để bám mục tiêu đang di chuyển khi đường bay ban đầu sắp trượt; nếu mục tiêu cũ không còn hợp lệ, dùng cùng quyền một lần để chọn mục tiêu hợp lệ khác. Không homing vô hạn và không auto-hit.
- **Age / mastery / specialization:** Tiên một chỉnh hướng hợp lệ; Thần góc/độ dài còn lại hiệu quả hơn có giới hạn; cả hai cùng một quyền, không split. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI dựa vào vị trí/di chuyển quan sát ở thời điểm chỉnh; chỉ projectile khóa mục tiêu có quyền dẫn, không F08 đường xuyên cố định, F19, F10, node. Đường bị chắn/ngoài tầm vẫn hụt.
- **Visible identity and interaction:** Đường kiếm bẻ cong thật; giá trị thấy rõ khi Boss di chuyển, không lợi ích trên Boss đứng yên đã trúng; P12/P04 ranged là natural producers, không bắt buộc exact F.
- **Decision:** REPLACE, OWNER_REVIEW; no coefficient or implementation approval.

### P16 — Kiếm Ý Tùy Tâm (tên đề xuất thay Kiếm Đạo Đốn Ngộ) · REPLACE
- **Source / gate:** R16/26; SSC05 P16; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Chỉ giảm thời gian tụ lực rất khó thấy, dễ phá BC01 và tăng DPS thầm, trùng với chỉ số tốc thi triển.
- **New recommended concept:** Một kiếm pháp nhắm đất/tuyến đang tụ lực có thể chỉnh hướng/điểm ngắm một lần ngay trước nhả nếu mục tiêu ban đầu đã dịch chuyển khỏi vùng hữu ích. Không tăng tốc, không reset CD, không bẻ kiếm đã bay. Dùng cơ hội xác định khi sẵn sàng, gate OPEN; không có cơ hội nếu mục tiêu không dịch chuyển.
- **Age / mastery / specialization:** Tiên chỉnh trong miền nhỏ quanh aim ban đầu; Thần miền chỉnh tốt hơn nhưng vẫn bounded tầm hợp lệ và telegraph; không tăng số lần chỉnh. Chỉ whitelist F11/F15/F20 sau duyệt; F06/F10/F27 fixed/excluded mặc định. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI chỉ chỉnh nếu thấy mục tiêu hiện tại và đúng thời điểm, không dự đoán tương lai; phải cập nhật cảnh báo trước nhả theo min warning OPEN, nếu không đủ thì giữ aim cũ; không perfect-hit. Enemy can move after commit.
- **Visible identity and interaction:** Đường tụ lực/điểm rơi đổi thật. P14 sau phóng, P16 trước phóng, không cùng packet sửa hai lần nếu interface không cho phép. Giá trị đánh địch di động, không tự tăng lực.
- **Decision:** REPLACE, OWNER_REVIEW; no coefficient or implementation approval.

### P18 — Kiếm Ngân Lưu Ảnh · ADJUST
- **Source / gate:** R18/28; SSC05 P18; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Để ảnh rồi chờ đúng đòn kế tiếp và đúng tầm cũ tạo nhiều cơ hội chết; đứng im đánh Boss không phát huy, không nên ép AI chạy.
- **New recommended concept:** Khi thực sự hoàn tất di chuyển chiến đấu đủ điều kiện, để lại một kiếm ảnh tại điểm cũ. Ảnh tự chém một lần vào địch hợp lệ trong tầm của nó rồi tan (nếu chưa có địch, chờ đến hạn ngắn). Bỏ điều kiện phải E/active kế tiếp. Không clone full skill, không ward.
- **Age / mastery / specialization:** Tiên một ảnh, Thần cải thiện cửa sổ/tầm của ảnh trong giới hạn; tối đa một ảnh sống và một cơ hội/root; gate theo thời gian, không tạo vì rung vị trí/path jitter. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** Chỉ normal combat relocation/F03/F27 thật, không đi dạo chỉ để proc. Nếu Boss đứng im và chủ không di chuyển, P18 có thể không phát huy: đúng chuyên môn Ảnh Kiếm, không ép universal value. Nếu đang lướt tránh đòn boss vẫn có cơ hội.
- **Visible identity and interaction:** Ảnh đứng chém một lần ở nơi cũ; P24 thực thể tự đi/đánh nhiều lần, P09 không dịch chuyển, F29 thay origin E chứ không sinh ảnh. No child proc.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

### P22 — Thần Lai Nhất Kiếm · KEEP
- **Source / gate:** R22; SSC05 P22; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Phản né hợp lý nhưng trước có ba cơ chế phản kích cạnh tranh; sau bỏ F13/F29 reactive thì đủ bản sắc.
- **New recommended concept:** Giữ phản kiếm vào attacker thực sau một evade hợp lệ, có gate; không xảy ra từ guard, giảm damage, P28 cứu mạng hoặc miễn nhiễm. P09 và trang bị né là nguồn không khóa ID.
- **Age / mastery / specialization:** Thần L1 counter; mốc sau điều chỉnh độ tin cậy/tầm trong quỹ; không nhân counter mỗi tick hoặc thêm RNG rare vô ích. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** Nếu attacker ngoài tầm/LOS hoặc đã chết, không tìm mục tiêu khác; ưu tiên sống, không bắt AI nhận đòn. Địch không đánh chủ thì không proc.
- **Visible identity and interaction:** Một pha né rồi kiếm phản theo nguồn thật. F05 đỡ và trả lực, khác P22 phản vì né; P18 phải có di chuyển thật.
- **Decision:** KEEP, OWNER_REVIEW; no coefficient or implementation approval.

### P24 — Vô Tướng Kiếm Linh · KEEP
- **Source / gate:** R24; SSC05 P24; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Nội tại hấp dẫn, nhưng ba cấp hiếm không được chỉ khác số damage hoặc màu.
- **New recommended concept:** Giữ một linh thể độc lập hữu hạn: Kiếm Đồng bắn xa, Đấu Kiếm áp sát và truy đuổi hợp lệ, Kiếm Hồn cổ thực hiện một tuyệt chiêu riêng dùng hết ngân sách. Một roll spawn và dạng, không full skill copy.
- **Age / mastery / specialization:** Thần L1 common, mốc sau rare/cực hiếm theo authored gate; không học thêm chiêu của chủ tự do. Thời hạn, HP, actions, odds OPEN. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** Tự chọn địch hợp lệ; bị phá hoặc chủ chết thì xóa; không spawn nối khi còn sống; spawn rate theo thời gian không phải mọi hit. Không thêm loot/mastery root.
- **Visible identity and interaction:** Silhouette và hành vi ba dạng thật khác, P18 một ảnh một hit, P28 bản mệnh không hy sinh P24 bắt buộc, P30 không ăn linh thể.
- **Decision:** KEEP, OWNER_REVIEW; no coefficient or implementation approval.

### P26 — Kiếm Tâm Bất Chiết · KEEP
- **Source / gate:** R26; SSC05 P26; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Cleanse ít hào nhoáng nhưng game 12 phái cần đối trọng thực; cấm biến thành miễn mọi CC.
- **New recommended concept:** Giữ phá một root/silence dispellable đã thực áp dụng, theo readiness; không stun/suppression/knockback, không hồi chiêu hoặc khôi phục cast đã hủy; không miễn nhiễm sau đó.
- **Age / mastery / specialization:** Thần L1 một quyền theo gate, L25–100 nâng availability có giới hạn nếu cân bằng; không thêm hết các debuff. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI không tự kích tùy thích; actual status receipt, ưu tiên xử lý silence/root đồng thời theo thứ tự explicit OPEN; no recursive remove/apply.
- **Visible identity and interaction:** Phong ấn vỡ và icon biến mất. Không cùng chức năng F06 (cắt địch), P09 (né), P28 (chí tử).
- **Decision:** KEEP, OWNER_REVIEW; no coefficient or implementation approval.

### P28 — Kiếm Tôn Thế Mệnh · ADJUST
- **Source / gate:** R28; SSC05 P28; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Một lần/trận không xác định được khi auto hunt liên tục; 1 HP có thể chết ngay và bị farm reset exploit.
- **New recommended concept:** Giữ bản mệnh cứu khỏi một lethal hợp lệ về 1 HP, độc lập kiếm linh. Proposal ranh giới: arena/boss instance bắt đầu hợp lệ có một charge; PvE liên tục chỉ tái chuẩn bị khi thực sự kết thúc lượt xuất chinh và phục hồi hợp lệ ở tông môn, không reset mỗi quái/thoát UI/map/reload. Không thêm invuln/heal, không reset lúc combat. Cần approval Save/encounter mapping trước chốt.
- **Age / mastery / specialization:** Thần L1 đủ cơ chế; mastery có thể không tăng sức mạnh nếu không có tham số tốt, không tăng số mạng. Exact qualifying lethal/reset/receipt OPEN. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** AI không dùng cứu mạng để tank, sau khi cứu dùng quy tắc thoát nguy hiểm hiện hữu; lethal tiếp theo giết được, hiệu ứng khác giải quyết theo CF02.
- **Visible identity and interaction:** Bản mệnh kiếm vỡ, 1HP và icon hết quyền; không biến thành P24 hy sinh. Nguồn reset HOLD, không sửa Save.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

### P30 — Thiên Kiếm Cộng Minh · ADJUST
- **Source / gate:** R30; SSC05 P30; old selected cards retain authority until vote. Prior source/practice/fee mapping HOLD/PARKED.
- **Critique (player/designer/AI):** Gộp hai kiếm mà chỉ cộng tổng D có thể là downgrade vì chậm/miss, hoặc thêm cả damage thành exploit. F08 plant bị ép để nuôi passive.
- **New recommended concept:** Chỉ hợp hai quyền chưa dùng từ F13/F15 (cùng nguồn hoặc hai nguồn). Một cự kiếm xuyên tuyến từ vị trí hợp lệ thay hai cuộc công kích; tổng quỹ còn lại không tăng. Lợi thế tập trung/đường xuyên, đánh đổi mất vùng quét/đa mục tiêu và thời điểm mặc định. Không có lợi ích thì để hai kiếm tự đánh. F08 loại khỏi eligible.
- **Age / mastery / specialization:** Thần L1 đủ hợp hai quyền; mastery cải thiện chọn hình học/availability, không cộng quyền thứ ba theo cấp. Không bắt buộc mọi build có fusion. All specific local levels, endpoints and exact unlocks OPEN unless inherited unchanged. 
- **Auto combat / counterplay:** Tại free event hợp lệ, chỉ khi có target/line thực và lợi ích so với default dựa trạng thái hiện tại; reserve atomic cả hai, không chờ perfect combo; nếu có va chạm/default commit trước, quyền đã dùng không lấy lại. Địch phá trước commit hủy.
- **Visible identity and interaction:** Hai thanh kiếm thực sự biến mất thành một đường kiếm lớn; không làm lại F10 cự kiếm từ trời. F13 có thể đủ nguồn một mình; F15 đủ nếu còn >=2 quyền; P24/F21/F29/F19/F10 excluded.
- **Decision:** ADJUST, OWNER_REVIEW; no coefficient or implementation approval.

## 4. Simplified interface and precedence (candidate only)
### E shape chain (single original root)
1. Select learned complete profile before hunt: standard/fast/ranged. P12 is optional learned profile authorization, not an equipable passive; all eligible learned passive mechanics still live. Lawful old form retained. 
2. At real E commit, choose one eligible P04 form under rate gate if available; otherwise profile's default. Shape table: standard = body primary/paid projection as authored; fast = short fast primary only; ranged = real projectile. Song/Tam/Quy are alternative form budgets within same profile, not full appended root. Every form has explicit primary phase only. If not authored at current age use default, no paid loss or extra roll. 
3. F07 if active applies fire delivery to that chosen form. Default melee = flame arc, fast = short flame, ranged = contact flame portion. For exceptional P04 form, use authored equivalent fire variant with same intended shape (no extra AoE appended); elemental conversion and all distribution/damage numbers OPEN. Need exact table before implementation. No separate generic status reactor.
4. F29 optional domain-origin chooses legal origin at commit instead of body for the complete authored E form; original actor occupied and owns E, form interval and budget unchanged. For a domain origin, emit projected sword delivery from node matching chosen form's actual shapes; no body melee hit plus node hit, no movement of actor, no body-based projection simultaneously. Only if owner and target inside live domain and node geometry legal, including profile-specific reach and LOS. If unsupported form/origin, body default selected before commitment; no switching after. Actor may legally move when free but never stalls to get node. Exact source geometry and per-form candidate matrix must be approved; otherwise F29 cannot enter code. 
5. P14 can adjust an authorized unspent target-locked projectile after launch once; no aim changes for fixed line/area. P16 adjusts eligible active before release once, not E and not F06/F10/F27. No same root uses both by default. Telegraphed correction must preserve minimum readable reaction window.
6. Actual positive primary/hit/evade etc receipt evaluated once, P02/P07/P24 at eligible rate gates; P04 already chosen once, no child proc, no extra loot/mastery. P09 defense is incoming, never treated as E producer. F07 forms don't disable P04 learned passive.
### Defense event table (qualitative, actual CF02 typed order controls)
|Event|Valid reaction candidates|Excluded|
|---|---|---|
|Actual eligible evade|P09 chance integrated; P22 when ready|F05 prevented-damage credit from missed attack, P18 stationary dodge, P28 lethal|
|Actual guard prevention|F05 own return pool; guard before lawful shield|P22, no F13 on HP hit|
|Actual remaining HP hit|ordinary damage, potentially lethal evaluation|F13/F29 reactive retired; P22|
|Actual lethal after mitigation|P28 once if ready and eligible|P22, no heal or resurrection|
|Actual dispellable root/silence applied|P26 gate|restoring canceled cast, all-CC immunity|
|Actual completed qualifying relocation|P18 one image independent|P09 stationary image, duplicate per F27 phase|
F13 physical orbit independent of incoming damage. P24 independent summon. No hidden mandatory resource, no pair dependency.
### Sword entities
F13 orbit sword unused contact right, F15 planted sword unused launch right are only fusion sources for SSC06 P30. F08 returns on own path; no plant. F21/F29 nodes structural, F19 hạp and future draw, F10 groups, P18 ghost, P24 spirit excluded. P30 only if useful geometry/target and two live unused rights, no universal damage multiplier, no extra root; consumed objects lose default attacks. No cross-owner fusion. F13 actual orbit contact must use swept geometry, each sword once authored, no per-frame collision exploit. F15 default launch useful without P30. F29 node only origin, not independent offense. Reserve then commit with source generation/ordering; if invalid before commit no double-spend; if no legal pair default immediately. Exact fusion time/line width/reach/budget math OPEN.
## 5. Real build differentiation after learning every passive
At same age, same gear and all passives learned, only active repertoire and E profile are guaranteed distinct choice handles; optional within-family modes only if earned and meaningful tradeoff. Do not label passive lists as loadout. These are example active preferences, not active slots or mandatory combos. 
|Orientation|E profile / active emphasis|Visible distinct play|Weakness / counterfactual|
|---|---|---|---|
|Tật Kiếm|Vô Ảnh when lawfully unlocked; F07/F01/F03|short repeated melee, temporary flame, occasional P04 form|low reach, chase time; remove F07 -> ordinary fast still works|
|Bá Kiếm|standard; F01/F11/F20/F05|standing committed heavy strike, shield break, targeted center and line|slow commitment, miss against moving enemy; remove F11 -> F20 still useful|
|Ngự Kiếm|P12 ranged; F08/F10/F15/F19|stand-off, return blade, convergence, sword rain/hạp|obstruction and mobile target; remove F15 -> ranged+return still works; F13 not default for ranged|
|Ảnh Kiếm|standard or fast; F03/F06/F27|true reposition, cast interruption, multi-target moving sequence, P18 when moving|CC/blocked routes; remove F03 -> F27/ordinary relocation can still leave image|
|Kiếm Vực|standard or ranged; F15/F21/F29/F11|placed persistent field, E-origin changed by live node, closing prison|break nodes / leave field; remove F29 -> rain/prison viable|
|Hộ Kiếm|standard; F05/F13/F06/F03|brace, orbit sweep under proximity, counter evade if learned|lower sustained offense/range; remove F13 -> guard and ordinary attacks independent|
Do not guarantee all four listed actives equip at once; count OPEN. No new branches or points. P02/P04/P07/P09 etc all active when learned; differences emerge by real trigger eligibility, attack profile, engagement distance, enemy and actual gear effects. P14/P18/P22/P26/P30 intentionally specialist conditional, not universal benefit. P28 reset issue remains. Before claiming build depth, compare at equal age/learned skills/gear, then legitimate stat variation (AS/ATK/evasion etc actual source), using actual chosen actives and profile; measure E vs F time, move/stand-off, damage origin, effective targets, survival, wasted casts. Equal average DPS alone neither proves fun nor distinct behavior.
## 6. Adversarial walkthroughs — design desk checks, not simulation
|Scenario|What SSC05 could fail|SSC06 expected rule (still untested)|
|---|---|---|
|One stationary armored Boss, no casts/heal|P14/P16/P18/F29 old mostly inert; F21 boundary never crossed|P02/F01/P07/F10/F19 independent; F21 closure if nodes live; F29 E-origin useful if position needs range; specialist P14/P16/P18 may correctly be inert, do not force motion or fake triggers|
|Moving Boss, aim shifts|P14 only death, prep shortening still misses|P14 one steer after launch; P16 one eligible pre-release correction with warning; can still miss, no aim omniscience; F27 movement risk|
|Pack of small melee enemies|F13 old requires damage taken and P30 may delay all attacks|F13 sweeps close enemies without taking damage; P30 fuses only if useful vs default; F01/F20 lines, P04 fan, F15 zone distinct|
|Caster opponents|F06 and F29 old compete trigger|F06 interrupts observed cast; F29 spatial attack, independent. P26 only dispellable effects; enemy can still release before contact|
|Distant archer vs ranged Sword|F07 hidden inactive in P12, F13 wasted cast|F07 authored ranged fire, P04 forms eligible; F13 AI does not spend when not close, no artificial approach; choose F08/F10|
|6v6 crowded|many extra procs and field paths can obscure true events|F13 no hit-reaction loop; P22 only evade; one P18 image, one spirit, actual nodes; only primary proc opportunity, no child chains. Actual overlap and readability not yet tested|
|Two same-source swords + P30, one destroyed|reservation double spend|only actual live unused pair before commit, if invalid use surviving default; post-commit paths settle once, not two defaults plus fusion|
|Vô Ảnh .25s vs normal interval|per-hit opportunities explode|one rate-gated/categorical opportunity per authored root, no child loops. Need time-normalized rates tested before replacing historical .25 P02 fast-specific weight; no blanket nerf to legitimate AS damage|
|Continuous PvE lethal followed by another hit/reload|per-kill rescue refresh exploit|P28 consumed charge stays spent, no per-kill/reload reset; only approved encounter or end-hunt/rest provenance can rearm. Implementation HOLD|
|All passives mastered, two active preferences|same visual attack spam|compare same gear with different E/active profiles; true movement, zone, orbit, heavy line, stand-off distinct; if actual test converges, revise selection tradeoffs not fake slots|
## 7. Decisions and residual blockers
KEEP 10: F06, F10, F15, F19, P07, P09, P12, P22, P24, P26. ADJUST 15: E, F01, F03, F05, F07, F08, F11, F20, F21, F27, P02, P04, P18, P28, P30. REPLACE 4: F13, F29, P14, P16.
A — concept review package: F13 orbit sweep, F29 field origin (largest technical risk), P14 steer, P16 aim correction, F08 no plant, P18 independent ghost, F07/P04/P12 compatible shape chain, P30 fusion only two eligible rights. F21 closure, F11 no default push, defense correction, build distinction. B — safer alternative for F29 if source-origin cost too high: keep SSC05 reactive field with one authored terminal collapse replacing unspent responses (not extra), still distinct after F13 changes; not preferred because less unique. C — retain old exact selected cards and only change previously open, against owner critique intent.
No need SSC07 general critique loop. Next step owner selects these concept deltas and fills exact standard 12 fields in manageable groups, starting E/P04/P12/F07 compatibility plus F13/F15/P30 and F29 interface, then numerical balance, not VFX. Source mapping, actual acquisition, age unlocks, range, CD, timings, odds, scalars, budget, gear, target geometry, cast priority, active slots, P28 Save boundary and F29 origin remain OPEN/HOLD. No executable test, video/frame or runtime claim, no simulated fights; TSS previous evidence not verification of these new concepts. 
