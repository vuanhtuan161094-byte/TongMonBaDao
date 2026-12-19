# TOTAL DESIGN DECISION CONSOLIDATION — Bách nghệ / Giao thương / PvE
19 Dec 2026 ICT · OWNER_SELECTED B (12/12 DC; 31/31 original votes) / DESIGN DIRECTION ONLY / IMPLEMENTATION_NOT_GRANTED. See §8 for exact owner receipt; §§1–7 are the historical review packet.
Source pin 64ecf9935cd1c5f747cfa767e45bb7ec84a33b68; write base 1b9334b7b4531997a8380e9b2f059cbf2fb4d165 (parallel scoped updates preserved); inherits 966e7f2b PvE collection, 0332f3d0 Giao thương, bde76b6b profession content, 46eed780 skill tree, 1d406ae6 mechanics. PR72 existing integration branch only. Latest source changes after 966e7f2b are TSS skill research and checkpoint, not approval of these votes. Connector-only Intelligent Harness: GAMEPLAY_INDEX, current checkpoint, scoped pve/q02, D06 and GPR/EC-CON design authority. No CLI/runtime. No new decision lock, activation, gameplay, game data, Save, QA/CI, economy rerun, merge or Codex Cloud.
Owner selected C consolidation only, NOT all B choices. Original proposals in cited files still pending; no fabricated approval. This packet groups exactly31 original votes into12 independent bundles for explicit owner selection, preserves IDs and semantics. If owner chooses partial group, only mapped IDs of that group approved with restrictions below, shared prerequisites not silently approved, conflicts default HOLD. If any owner revises a specific ID, record verbatim scope and reconcile its bundle before implementation. Approval means design direction only, no implementation entitlement, not owner acceptance of current runtime or balancing. Existing LOCK and explicit previous owner decisions outrank any proposal. No overwritten source dossiers; this is a consolidated review view, not another product queue.
## 1. Source and precedence
|Document|Pin / blob|
|---|---|
|[ST](TMB_TOTAL_PROFESSION_SKILL_TREE_DESIGN.md)|46eed780 /6420e1c398af17467bd7c1d5cf5f30bd19de83a2|
|[CD](TMB_TOTAL_PROFESSION_CONTENT_DESIGN.md)|bde76b6b /a5a00ba2ff89938c0c7c213eefff8d4ab399e345|
|[GT-M](TMB_GIAO_THUONG_MASTER_SPECIFICATION.md)|0332f3d0 /47c46b62c1e218e19002777ff7c4c1d30f975a10|
|[PC](TMB_TOTAL_PVE_COLLECTION_GAMEPLAY_DEPTH.md)|966e7f2b /76b9c09fc155a40b4ad776b98dcd3f63baf20450|
|[D06 86C–105C](../P3_7_PROFESSION_WORK_MODIFIER_SPEC.md)|1a0d8f906be9d3f2901057c7821186974a819685|
|[GPR/EC-CON](TMB_GAME_DESIGN_RED_TEAM_GOLDEN_GAMEPLAY_R1_R3.md)|77c4016658e921d0c88aa0199fed96f27e68d9bd|
|[Checkpoint](../../CURRENT_CHECKPOINT.md)|3bf690dd983328ac7a75db7fc5f36419f1672576|
|[PvE checkpoint](../operations/luna/checkpoint/pve.md)|fde7ae50143e98fa41674f1f0865d2a61eec0845|
|[Q02 checkpoint](../operations/luna/checkpoint/q02.md)|1629d9c4ec56ef3a519d75e85ac59d7fb8914a15|
Preserve D06 86C–105C, D16/R23/R24 ECONOMY FREEZE, EC-CON01–09=B, GPR01–07=B, Living Sect, P1a functional LOCK and deferred presentation recheck, P1b–P5 HOLD, E03=A and 67 prior PvE selections subject to Combat RESET, M09–13/D13, EQ08, six grades/+25, EXP/Core/Boss LOCK. Q02 earned PARK (R2 not accepted), Q03 only after relevant authorized evidence, R4+ HOLD. ONE GAME, Web1280×720, Save v5, one Warehouse, clock, active main job, actual receipt authority. Historical CI279/336/363–366 are evidence in their scoped contexts, not latest acceptance. No new runtime gate or queue.
## 2. Twelve approval bundles — recommendation B, each pending
|Bundle|Subject|Exact original IDs|Recommended B (design only)|Explicit exclusions|
|---|---|---|---|---|
|DC-01|Kiến trúc Bách nghệ|ST-01, CD-01, GT-M01, GT-M06|8 nghề, 64 kỹ thuật, 24 hướng chuyên môn; Giao thương là tên hiển thị logistics, giữ logistics_talent và role chiến đấu. 8 kỹ thuật Giao thương nằm trong 64, 3 chuyên môn nằm trong24. Mốc Lv0/1/2/5/10 chỉ cho nghiệp vụ mới sau khi được phép.|Không tạo skill points, nghề9, job ID, hoặc hard gate nghề; cơ chế mới H.|
|DC-02|Điều kiện mở khóa và nguồn R2|ST-02, PC-02|Giữ admission hiệu lực hiện tại (selector10 và raw4/2/prep1, không coi 10 là cấp nghề). Xem xét riêng căn chỉnh selector V3 xuống4 sau khi xác định đúng authority; giữ mốc Linh Tuyền legacy10. R2 finite không có material rows, dùng nguồn Mỏ/NPC/R1 hợp lệ.|Không phê duyệt patch4, không chốt 4/10 vĩnh viễn, không thêm drop hoặc mở R2 earned.|
|DC-03|Hiệu suất và consumer|ST-03, ST-06|Giữ công thức cấp/EXP/talent, speed theo route, ceil tick thật, active/passive riêng; một Forge, một job; valid formation trước life Phu, không stack. Hiệu quả thật phải có source và consumer.|Không đồng nhất curve, không bù yield, không cấp Qi/buff hoặc service XP mới.|
|DC-04|Công cụ và công thức|ST-04, CD-04, CD-05|Dùng 3 công cụ Linh thực, 6 cơ chế alternate medicine, research/learn/craft có thật; 7 công cụ vật lý khác chỉ là BOM candidate HOLD. Không thêm vật phẩm hoặc phí tài liệu.|Không chốt BOM/hiệu ứng mới, không nhân đôi Forge hoặc Q5/6 craft.|
|DC-05|Học nghề và thành tựu|ST-07, CD-02, CD-03|32 tài liệu đọc (8 nhập môn+24 chuyên môn), 24 danh hiệu có tiêu chí thực; tiền đề hướng dẫn không khóa native. Đào tạo bằng nguồn hợp lệ, mentor native nếu đủ điều kiện; ghi nhận theo receipt, không bịa provenance.|Không cấp XP vì đọc, không thưởng số mới, chưa có persistence. D06 101C/104C vẫn yêu cầu lợi ích nhỏ hữu hạn về sau: tiêu đề/read-only là bước đầu, hiệu ứng/unlock chưa chốt H.|
|DC-06|Dịch vụ Giao thương|ST-05, CD-06, GT-M02, GT-M04|Thương nhân phục vụ nhu cầu thật, tự nguyện và fallback hợp lệ; 13 nhóm nhu cầu,10 nghiệp vụ trong master; dùng giá/stock/quota/owner/min net thực, không mua bán giả hoặc tăng giá theo talent; giữ recovery và quyền cấp phát trang bị.|Chưa có assigned personal service, không bắt buộc thương nhân, không thêm market/fee/commission/price/wage.|
|DC-07|Ký gửi, tài sản và quyết toán|GT-M03, PC-04|Logical reservation trên đúng merchant_goods, không chuyển vào kho riêng; atomic owner+qty+receipt; không đụng native R7 physical cargo. Giữ HP0 vs finite win loại trừ nhau, giữ quyền sở hữu Sect gear và cá nhân.|Không phê duyệt Save schema hay reservation API. D13 cargo/partial return H; fallback không đụng claim, không refund hàng chưa debit.|
|DC-08|Thu nhập thương nhân|GT-M05|Ưu tiên nghiên cứu transfer ngân sách tông môn cho nghiệp vụ bán hộ mới, 12s chỉ candidate tham chiếu native dispatch. Chưa kích hoạt, không mint, không commission. Nếu không có phê duyệt tài trợ và chứng minh giá trị, chỉ native/fallback.|Không thay đổi D16/ECONOMY LOCK; treasury_funded hiện chỉ talisman/formation; gross/time/tax/XP/capacity phải duyệt riêng.|
|DC-09|Mục tiêu PvE và nguồn cung|PC-01, PC-03, PC-06, PC-07|Nguồn thật→BOM→consumer, săn theo mục tiêu và lựa chọn độ khó hợp lệ; phân biệt source/candidate/earned. Kế thừa 60 anchors+25 local+9 named, 76 material index; giữ EQ08, tỷ lệ/cap, rare right khác gear và +25. 8 nghề là consumer liên thông.|Không mở thêm species/camp, không tự mở R4+, không mandatory Boss/collection, không thay loot/EXP/balance.|
|DC-10|Bí kíp và bản vẽ|PC-05|Dùng gated archive/manual/fragment, actual study/direct practice, ordinary research và rare rights đúng authority. Nguồn drop thường chưa có, duplicate research consumer chưa xác minh: hiển thị rõ, không khuyến khích tiêu hao.|Không tạo 1458 manual IDs, không thêm pity, reward, point shop, drop hoặc triển khai Skill Studio.|
|DC-11|Giao diện và sưu tầm|GT-M07, PC-08, PC-09|Thương hội sáu tab và Vạn Vật Chí năm nhóm đọc source thật, mục tiêu→điều kiện→hành động native; trạng thái catalogue/đủ gate/gặp/đánh bại/nhận/sử dụng phân biệt. Không xác nhận sưu tầm lịch sử nếu thiếu receipt.|Chỉ thiết kế, chưa làm UI/runtime/asset; không ledger/quest/store/Save mới, không auto thưởng.|
|DC-12|Khóa phạm vi và HOLD|CD-07, GT-M08|Giữ mọi H, các quyết định gốc được duyệt theo đúng mapping, không ngầm approve nội dung chi tiết ngoài B; giữ Q02 earned PARK, Q03 dependency, P1a LOCK/P1b HOLD, R4+ HOLD, Combat RESET, ONE GAME, Save v5.|Không implementation, không QA/CI, không merge main, không Codex Cloud; mọi hiệu ứng mới cần riêng owner scope.|
31/31 unique IDs mapped, ST7/CD7/GT-M8/PC9. A = retain current design/native behavior without accepting proposed bundle; HOLD = defer; custom owner edits may be recorded individually. No approval by silence/default checkbox display. DC-02=B does not decide selector4 vs10; DC-08=B does not authorize spending, wage or XP; DC-12=B does not erase individual deferred decisions. These two decisions require separate explicit scope even after full approval.
## 3. Conflict reconciliation (14 seams)
|ID|Cross-reference|Potential conflict/ambiguity|Reconciled boundary|
|---|---|---|---|
|X01|ST-01/CD-01/GT-M01/06|64+8 or24+3 interpreted additive|Giao thương is 8/64 and3/24, no ninth profession; alias only, retain native role.|
|X02|ST-02/CD-07/PC-02|raw site4 vs effective selector10; no R2 drops mistaken for deficit|Effective site gate10 now; separate explicit decision on scoped V3 selector4; raw profession2/prep1 remains, protected legacy Linh Tuyền10; keep current drop table. No source adjustment by consolidation.|
|X03|ST-03/ST-06/CD-04|generic profession speed vs V3 active cap and whole ticks; gear tool score vs passive growth|Use native owning formula once, no generic multiplier stack; no promised faster fixed one-tick R7; no passive effect outside technique.|
|X04|ST-04/CD-04/CD-05/PC-06|Q5/6 HOLD in early crafting incorrectly treated as global removal of native loot|HOLD specifically V3 654 grade5/6 craft candidates/late activation; existing lawful EQ08 high-tier loot/authorized rare rights and historical acquired items stay valid, not auto-earned. No new craft/gear cap change.|
|X05|ST-07/CD-02/CD-03/PC-05|32 readable manuals vs physical codices, blueprint rights and eight GT lesson names|32 =8 entry+24 specialty, GT sublesson labels are sections, not extra physical items; actual codex/fragment/blueprint remains separate authority. No free learned flag.|
|X06|CD-03/PC-08/D06 101C,104C|cosmetic titles/read-only status might be treated as final profession benefits or as collection rewards|24 title candidates are initial information/achievement layer, not full D06 closure; finite meaningful unlock/opportunity remains OPEN until actual consumer, once-only receipt and owner approval. No new stat/EXP/currency now. No lifetime history if receipt absent.|
|X07|ST-05/CD-06/GT-M02/05|no economic change vs new wage from Sect treasury|No monetary change now. GT-M05=B direction to study transfer only; not authorization for new funded payment, XP, 12s workload or code. Native production wage can mint; treasury_funded guard restricted to talisman/formation. Do not redefine LOCK as simply no mint; transfer affects cash and capacity.|
|X08|GT-M03/PC-04/D13|logical personal consignment vs real cargo and direct sale|Personal owner retains goods, availability excludes claim only after future atomically enforced all writer guard; no refund for unremoved goods. Native R7 physical cargo return and PvE HP0/finite receipts untouched. D13 bag/partial return H. No new persistence.|
|X09|GT-M04/PC-07/Living Sect LS-05|any market quote treated as personal sale rights, rare quality markup, or gear ownership|Allowlist+price and native unit schema. Sect equipment is not private loot; paid assignment vs explicit free issue. Current grade price mismatch LS-05 OPEN; retain native quote, no new markup. Protected Body/gate items stay protected.|
|X10|GT-M06/ST-07/D06|new Lv1 appraisal gate blocks existing quote and native fallback, talent/Mị Lực changes price|Proposed gates only new assigned capability, safety/quote visible universally. Talent XP only; buyer-backed Mị Lực/Cơ Duyên H. Native dispatch role retained; no extra slot or job.|
|X11|ST-06/PC-07/GT-M08|shared Forge and nonstacked life effect extended automatically to new service|One shared queue and real paid event; formation before Phu, no Phu charge spent if formation valid; no new Qi/yield or assigned merchant consumer until separately authorized.|
|X12|PC-01/03/06/08/09/GPR/PVE|94 profiles or76 materials interpreted as activated/earned or collection gate|60 species+34 encounter variants, existing 32 finite region routes (3 legacy+29 R24), 76 historical index; source != actual admission != earned. 14/54 ordinary R1–10 historical evidence,40 HOLD; R2 not accepted, R4+ H. No new ecology/loot/boss/EXP, Vạn Vật Chí optional read view only.|
|X13|CD-01/CD-05/PC-07|legacy count vs V3 exact100 units, candidate loot conversion vs live rows|Use actual native unit schema; R1 HP0 amount1 legacy and V3 loot candidate qty100 not interchangeable; R3 finite bone qty1 and V3 candidate qty100 distinct. No automatic grade or quantity conversion. Exact BOM source wins.|
|X14|GT-M07/PC-09/GPR-07/Q03|UI wireframe or historical CI accepted as gameplay and authorization|Native read-only design proposal, no raster/runtime/CLI. Separate art and shared UI owner; Q02 parked, Q03 after evidence; no new QA or product queue.|
Conflicts are semantic design seams, not 14 confirmed runtime bugs. No correction to canonical code or data. Relevant read-only source spot check: medicine.json exact raw R1 Q1 4 rows: heal 300 herb+50 wood→30,2min60s; tuvi400herb+200grain+50wood→20,3min90s; body400grain+100herb+100ore+50wood→20,3min90s; break500herb+200grain+100wood→3,4min120s. Row status candidate and raw gates do not imply all earned. economy_v3_r1_r3.gd field_tool/score source .35/.70/1.00, preserve active/passive split. No price, yield or probability calibration. Use actual quote/recipe/receipt when implementing after separate authorization.
## 4. Explicit open items (no implicit approval)
|HOLD|What remains|Authority needed|
|---|---|---|
|H01 site4/10|Scoped V3 selector authority incl protected legacy10 and actual R2 gate|Owner distinct choice and authorized Q02 evidence; DC-02 direction only|
|H02 physical tools|7 concepts, exact effects/cost/work/slot/source|D06 consumer and existing Forge/LOCK approval|
|H03 training|V3 blocked mentor and new merchant mentor; finite D06 profession benefits|Real supported learning, funded two workers, actual effect and distinct authorized persistence|
|H04 achievement|24 title candidates, individual attribution after pooled stock, one-time history|Actual receipt and Save authority, no inferred provenance|
|H05 personal claim|Atomic reservation all writers, child receipts, cancel/reload/recovery|Save v5 contract proposal + explicit owner authorization, no migration now|
|H06 merchant labor|Treasury transfer guard, workload, tax carry, wage/XP, capacity and benefit|Explicit scoped funding decision and owner approval; 12s candidate only, no commission/mint|
|H07 social/rare commerce|Mị Lực buyer-backed quote, Cơ Duyên authored offer, rare contract, appraisal tool|Actual sources, no invented price or route|
|H08 knowledge|Normal codex drop source, duplicate research effect, TSS candidate activation|Skill owner exact source; Q05 parked as applicable|
|H09 loot/late content|V3 Q5/6 craft candidates, R4+, 40 ordinary routes HOLD, rare/gate alternatives|Existing Q order and LOCK; no activation by catalogue|
|H10 lifecycle|D13 physical bag and partial return versus native HP0/finite/direct deposits|Existing Save/transaction owner; no new ledger|
|H11 UI and discovery|Thương hội and Vạn Vật Chí native UI, new exploration POI, actual interaction/art|Separate authorized design/runtime with existing art/UI owner, no new Studio|
|H12 pricing|LS-05 current gear quote vs six-grade authored mapping|Existing native quote retained until explicit economy choice|
## 5. Dependencies and downstream order (not a new execution queue)
- Phase D (now): review only, choose DC bundles. All original 31 IDs stay traceable, no code. Record explicit selected/declined/deferred ID receipt in this document or append-only linked decision note; no duplicate competing canon.
- Phase U (separately authorized): exact read-only projection / native command UI design for Bách nghệ, Thương hội, Vạn Vật Chí; display status and blockers, no new mutations. Prerequisites DC-01/03/04/05/06/09/10/11 as applicable, no UI claim new feature works. No UI runtime unless explicitly requested. Preserve global UI art ownership.
- Phase T (separately authorized design): only if DC-07/08 selected, specify claim/atomicity/Save compatibility and treasury funded transfer separately. Owner must choose actual labor and persistence authority before any code. No approval of H05/06 by selecting design packet.
- Phase G (future gameplay if separately authorized and actual owning queue allows): use existing authorized commands and actual source consumer; Q02/P1b/R4+ remain HOLD until explicit scope. Q03 dependency untouched. No direct activation of skill candidates or combat/EXP/drop/balance. No generic QA/CI; use relevant historical evidence and only separately authorized targeted native work.
- If partial approvals, hold dependencies: DC-06 without DC-07/08 remains native/fallback/read view; DC-05 without DC-04 no proposed physical tool or recipe; DC-09 without DC-10 no new codex path; DC-11 without upstream approval show only current lawful source and pending labels. No group can override D06 or LOCK.
## 6. Approval receipt template — NOT EXECUTED
Owner may send: "Phê duyệt phương án B của DC-01–DC-12 tại commit tài liệu này. Chỉ chốt định hướng thiết kế và các ID gốc tương ứng; DC-02 không quyết định gate4/10, DC-08 không kích hoạt trả công. Giữ nguyên mọi LOCK/HOLD, Save v5, Q02/Q03, không code/QA/merge."
Or enumerate DC IDs and separate original ID edits. At approval record exact user text, selected group IDs, expanded source IDs, approved date, document commit, explicit exclusions, all other IDs PENDING/HOLD. No inherited acceptance from request to consolidate. 
## 7. Limitations and consultant choices
This is reconciliation of four already-created design dossiers, not a fresh audit of all recipes, all94 PvE profiles, all76 material source paths, archive call graph, or 12 schools. Current archive path remained unresolved in previous PC audit; no new source proof. No local Harness CLI/native play or QA. 12 bundle structure,14 conflict seams,12 HOLD items and ordering are consultant organization, not new owner decisions; grouping maps the original B proposals exactly with clarifications, not numeric approval. Current achievement only title/read-only incomplete D06 meaningful benefit, not silently declared closed. No approval status modified in original docs, no gameplay change, no data/Save/CI/main change.

## 8. OWNER DESIGN SELECTION — 2026-12-19 ICT

**OWNER_SELECTED B — 12/12 DC, 31/31 original IDs. DESIGN DIRECTION APPROVED / IMPLEMENTATION_NOT_GRANTED.**

Owner verbatim:
> Phê duyệt phương án B của DC-01, DC-02, DC-03, DC-04, DC-05, DC-06, DC-07, DC-08, DC-09, DC-10, DC-11, DC-12 tại 3a359125. Ghi nhận các ID ST, CD, GT-M, PC tương ứng. Chỉ chốt định hướng thiết kế; DC-02 không quyết định gate4/10, DC-08 không kích hoạt trả công mới. Giữ nguyên toàn bộ LOCK/HOLD, Save v5, Q02/Q03, không sửa gameplay, không QA thừa, không merge main.

Approved review commit: `3a359125fc032a384938f84b646454427ab57cd4`; exact review blob `d6889f1e3ed9723f0ef0f607f680dc0a1bf0b418`; write base `edccb4c991fe5afb4f2730a9271734fb6a042c97`. Sections 1–7 retain the historical review packet and original proposal wording. This section is the authoritative decision receipt for these 31 IDs; references to pending approval in the historical text are superseded only to the extent explicitly approved here. No edits to the four original dossiers or checkpoint; use this receipt when interpreting their pending votes. No additional owner selections inferred.

|Bundle|Owner selection|Original IDs — each B, design direction only|
|---|---|---|
|DC-01|B — OWNER_SELECTED|ST-01, CD-01, GT-M01, GT-M06|
|DC-02|B — OWNER_SELECTED|ST-02, PC-02|
|DC-03|B — OWNER_SELECTED|ST-03, ST-06|
|DC-04|B — OWNER_SELECTED|ST-04, CD-04, CD-05|
|DC-05|B — OWNER_SELECTED|ST-07, CD-02, CD-03|
|DC-06|B — OWNER_SELECTED|ST-05, CD-06, GT-M02, GT-M04|
|DC-07|B — OWNER_SELECTED|GT-M03, PC-04|
|DC-08|B — OWNER_SELECTED|GT-M05|
|DC-09|B — OWNER_SELECTED|PC-01, PC-03, PC-06, PC-07|
|DC-10|B — OWNER_SELECTED|PC-05|
|DC-11|B — OWNER_SELECTED|GT-M07, PC-08, PC-09|
|DC-12|B — OWNER_SELECTED|CD-07, GT-M08|

Expanded decision register:

|Family|Approved original IDs (all B)|Count|
|---|---|---:|
|ST-|ST-01, ST-02, ST-03, ST-04, ST-05, ST-06, ST-07|7|
|CD-|CD-01, CD-02, CD-03, CD-04, CD-05, CD-06, CD-07|7|
|GT-M|GT-M01, GT-M02, GT-M03, GT-M04, GT-M05, GT-M06, GT-M07, GT-M08|8|
|PC-|PC-01, PC-02, PC-03, PC-04, PC-05, PC-06, PC-07, PC-08, PC-09|9|
|Total|No omitted or duplicate IDs|31|

**Explicit exclusions and preserved authority:** DC-02 does not decide site selector4/10. Current gate remains effective; H01 remains open. DC-08 does not activate or approve new wages, treasury funding extension, 12s workload, compensation rate, EXP or economic redistribution; H06 remains HOLD. All H01–H12 remain unchanged, including personal reservation/Save contract, new tools, mentor, finite meaningful achievement benefits, rare commerce, codex sources, Q5/6 craft candidates, R4+, D13 return, UI/discovery and LS-05 quote discrepancy. No approval of proposed numeric parameters, new Save fields, runtime UI, source activation or implementation by inference. D06 86C–105C, EC-CON01–09, GPR01–07, M09–13/D13, EQ08, E03=A, EXP/Core/Boss/+25, ECONOMY LOCK, Combat RESET, Save v5, ONE GAME and existing Q02/Q03 order unchanged. P1a LOCK/P1b–P5 HOLD. No new queue, no QA/CI, no gameplay/data changes, no merge main. Next work requires separately explicit owner scope; this receipt does not authorize it.

Verification at recording: exact source review blob unchanged; 12 bundles expand to31 unique original IDs (7 ST,7 CD,8 GT-M,9 PC). Recording only, not local Harness CLI, runtime, balancing or earned acceptance.
