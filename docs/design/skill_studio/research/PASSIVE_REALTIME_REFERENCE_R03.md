# CRL-R03 — Passive mechanics and real-time encounter reference
2026-12-11 ICT · Tông Môn Bá Đạo · PR72 · DESIGN REFERENCE ONLY.
## Resume / authority
Owner: "nghiên cứu thêm các cơ chế, t chưa thấy có nheièu bị động. với lại xem các skill nào là combat quần chiến, boss nhé. chứ có đánh theo lượt hay gì gì đâu nhé. học hỏi tiếp đi. cứ học đi cho biết rộng rồi hãy làm game". Keep learning; do NOT proceed to design lock/implementation. Live publication parent 1232a4a6177f17882a6e40e131fad3c4a8ceef91; KGC-R01 (K01–K33) and CRL-R02 (K34–K67) untouched, Sword source dossier blob c775652da75f94dad955918ffd7fe441a759469e. R03 contributes 40 passive-oriented reference patterns K68–K107 (16 categories labeled distinct from earlier, 24 refinements), 43 source cards, qualitative five-environment classification of all 107 reference entries and 28 current Sword families. Counts include conceptual refinements, not implemented abilities. Separate Boss control examples §5, not counted as passive patterns. All R01/R02 sources/limits persist. No new Sword decisions: V4-D01–08=B, D10=B, D15=C reference-only, D09/D11–14 and six KGC candidates OPEN, R24 exact, no clone extension F29. No other school design edits, ONE GAME, Save/Core/gear/economy/Root/Body/EXP/+25/Boss/AT/B2/cap3/slots/CI/VFX/IDs/tooling/implementation/main LOCK/HOLD.
## 1. Real-time filter — supersedes any turn-based analogy in R02
TMB autonomous continuous-time world simulation, actual path and action occupancy, .25s tick in existing MapBattleV2, NOT player turns, round initiative or card order. Use seconds, eligible actual roots, time of cast/impact/settlement, actual HP loss, status admission and actor gen. "Lượt chém/nhịp" means paid hit attempt in one continuous skill or action commitment, never turn. No extra turn, turn-meter manipulation, round skill order, global MP/Fury/Void import, skill reset on arbitrary child, or fake perfect forecast. R02 K35/K55 turn/action analogies remain HOLD; can only be studied if translated to lawful continuous-time scheduler (no permission now). K54 follow-up/echo is a real paid child event with explicit budget, not bonus turn; attack floor and simultaneous event tie-break unchanged. User specifically wants passive variety: permanent stat is not the only P; types are attack modifier, event reaction, persistent condition, timer readiness, same-target memory, spatial logic, temporary form trigger, protection ledger, cooperative mark, source-specific enhancement, and specialized choice. Auto-learned passives stay automatic; new active rights/slots not granted.
## 2. Encounter taxonomy and strength labels
S = pack PvE (actual repeated kills, movement/loot cadence), Q = quần chiến PvP (3v3/6v6, no assumed kills until real events, focus/buff/control), B0 = party vs single Boss with no adds (high HP/DEF and control restrictions, actual uptime/phase), B+ = party vs Boss with valid adds (add waves can open kill mechanics; not guaranteed), D = PvP duel no allies. In B0/B+ Boss tier resistance is assumed only as a constraint to test, not an imported exact status rule. H=high potential in representative situation, M=medium/general, C=conditional on specific event/enemy/geometry, L=low opportunity (not necessarily zero damage). These are editorial mechanical-fit tags, NOT observed win rates, skill ratings, numeric stat recommendations or current balance; e.g. H for a passive can still be zero if trigger never happens. Boss with adds must be scored by actual Boss HP damage separately from add clear, not count all AoE as Boss DPS. S/ Q differ because pack HP and kill rate, PvP movement/dispel/control/target priority differ. Team buffs in B0 assume party members, D no allies. Sở trường chính is a narrower editorial shortlist, not a performance ranking; H indicates plausible high contribution if trigger exists, not a claim equally strong modes. Prefer primary specialty when selecting skill builds. New reference pattern rows labeled N distinct event mechanism, R refinement/variant of older K patterns. 
Evidence retrieval 11 Dec 2026. AFK Journey profiles state updated Oct2026; AFK Arena distinct title. Dota official page readable only Spectre in retrieved search; technical Liquipedia others, versions may differ (e.g. 7.42a descriptions, no use of Dark Carnival variant); LoL official short description, Kindred technical wiki. PoE wiki/PoEDB crawled at differing dates; choose mechanics not patch values. Diablo PTR/patch 2.0 historical and 2.6 stagger note, not latest class build. LE official support trees February/March2026, some rows in trees have template anomalies (unrelated wolf text), use only clearly described named nodes above, no imported exact stats. Grim Dawn official guide is high-quality source-specific trigger reference. Tân OMG3Q separate title, Mộng Tam Quốc patch historic. No current client opened, no complete latest hero roster, no game/runtime simulation, no copy of external art or formulas.
## 3. Source register (R03 local Sxx)
|ID|Source|URL|Observed mechanism, qualitative paraphrase|
|---|---|---|---|
|S01|AFK Journey Odie|[source](https://www.prydwen.gg/afk-journey/characters/odie)|Natural Hunter: ưu tiên đánh địch trúng độc, normal hit tăng sức mạnh độc của riêng đích có trần.|
|S02|AFK Journey Marilee|[source](https://www.prydwen.gg/afk-journey/characters/marilee)|Hyperfocus: đứng xa địch nhận công/tốc; Battlefield Learning: ultimate đồng đội tích lực.|
|S03|AFK Journey Korin|[source](https://www.prydwen.gg/afk-journey/characters/korin)|Air Strike: crit theo cự ly; Vine Arms: các ultimate đủ số mở follow-up theo HP mục tiêu có trần theo ATK.|
|S04|AFK Journey Temesia|[source](https://www.prydwen.gg/afk-journey/characters/temesia)|Passive thay normal bằng xung kích xuyên đội hình; tốc đánh/haste đổi thành lực thay đổi cadence.|
|S05|AFK Journey Shakir|[source](https://www.prydwen.gg/afk-journey/characters/shakir)|Wolf's Will: aura trong biến thân thưởng theo đồng đội không triệu hoán thực sự đứng trong vùng; nâng cấp chia lợi ích.|
|S06|AFK Journey Kruger|[source](https://www.prydwen.gg/afk-journey/characters/kruger)|Lone Warrior thưởng khi bản thân không kề ally; debuff armor hỗ trợ vật lý; sức mạnh khi hạ mục tiêu đã đánh dấu.|
|S07|AFK Journey Vala|[source](https://www.prydwen.gg/afk-journey/characters/vala)|Địch đánh dấu chết thì đổi mục tiêu theo mode, mở tăng tốc/ẩn thân/hồi HP; đếm non-summoned kill.|
|S08|AFK Journey Florabelle|[source](https://www.prydwen.gg/afk-journey/characters/florabelle)|Protective Blessing: đồng minh triệu hoán mới vào chiến trường nhận bảo hộ; nhiều loại pet phối hợp khác nhau.|
|S09|AFK Journey Thoran|[source](https://www.prydwen.gg/afk-journey/characters/thoran)|Soul Pact: liên kết ally phía sau, chuyển gánh damage và tiêu HP ally cứu chủ theo điều kiện, không phải chỉ thêm DEF.|
|S10|AFK Arena Scarlet|[source](https://www.afk.global/afk-arena/characters/scarlet)|Shaded Corruption: tầng debuff phát triển thành antiheal/control; Dark Aura phản ứng với mục tiêu HP thấp, vùng đông địch.|
|S11|AFK Arena Grezhul|[source](https://www.afk.global/afk-arena/characters/grezhul)|Deathly Protection: giảm damage đội theo loại attacker; Demonic Assault lấy sức mạnh địch, liên kết chấm dứt khi đích/chủ chết hoặc đổi đích.|
|S12|PoE War of Attrition|[source](https://www.poewiki.net/wiki/War_of_Attrition)|Tăng damage theo thời gian rare/unique trong phạm vi hiện diện; pause khi ngoài range/untargetable; khác gen không kế thừa.|
|S13|PoE Impale / Master of Metal|[source](https://poedb.tw/us/Impale)|Đòn tạo phần damage lưu trên địch, các hit sau lấy phần lưu có số hit/expiry; mastery thưởng thêm cho ally.|
|S14|PoE Duelist passives|[source](https://poedb.tw/us/Duelist)|Endless Hunger overkill leech; Brutal Fervour giữ leech khi đầy HP; Impact tăng AoE sau kill; block gần đây đổi xác suất. |
|S15|PoE Explode / Gratuitous Violence / Profane Bloom|[source](https://www.poewiki.net/wiki/Explode)|Địch đang bleed/curse bị hạ nổ, khác kỹ năng đánh lan thông thường.|
|S16|PoE Poison|[source](https://www.poewiki.net/wiki/Poison)|Độc từng stack expiry riêng; mastery có first poison mạnh hơn, lợi ích hồi khi giết địch trúng độc, cấm crit từ địch trúng độc; Viper Strike of the Mamba là biến thể active 1 độc mạnh không chồng (không ghi nhầm là passive).|
|S17|Dota Spectre|[source](https://www.dota2.com/hero/spectre)|Desolate thưởng khi mục tiêu cô lập; Dispersion phản damage giảm theo khoảng cách.|
|S18|Dota Bristleback|[source](https://liquipedia.net/dota2/Bristleback)|DEF theo hướng lưng/sườn; ngưỡng damage nhận từ sau lưng tạo Quill Spray thụ động.|
|S19|Dota Tidehunter|[source](https://liquipedia.net/dota2/Tidehunter)|Kraken Shell block vật lý; nhận đủ player-based damage sau giảm trừ thì giải trạng thái, có reset timer.|
|S20|Dota Legion Commander|[source](https://liquipedia.net/dota2/Legion_Commander)|Moment of Courage đếm đòn đến rồi phản công hút máu; đây là bản profile tại retrieval, không dùng bản Dark Carnival.|
|S21|Dota Abaddon|[source](https://liquipedia.net/dota2/Abaddon)|Curse of Avernus cho ally đánh địch bị nguyền nhận AS, riêng chủ mạnh hơn; đổi sang đích không dấu làm mất bonus.|
|S22|Dota Ursa|[source](https://liquipedia.net/dota2/Ursa)|Fury Swipes: đòn liên tiếp cùng đích tăng bonus, mất sau thời gian không đánh; Roshan có thời lượng riêng.|
|S23|Dota Slark|[source](https://liquipedia.net/dota2/Slark)|Essence Shift: đánh hero lấy thuộc tính tạm; không nhập phần cướp vĩnh viễn.|
|S24|LoL Braum|[source](https://www.leagueoflegends.com/en-us/champions/braum/)|Chủ mở dấu, ally basic góp tầng; đủ tầng control; có refractory chống lặp.|
|S25|LoL Kennen|[source](https://www.leagueoflegends.com/en-us/champions/kennen/)|Nhiều kỹ năng cùng tạo dấu, đủ số mở stun; một kỹ năng passive nối normal với cùng dấu.|
|S26|LoL Shaco|[source](https://www.leagueoflegends.com/en-us/champions/shaco/)|Backstab tăng sát thương từ sau lưng.|
|S27|LoL Katarina|[source](https://www.leagueoflegends.com/en-us/champions/katarina/)|Hạ/assist hero đủ điều kiện giảm CD; nhặt dao phát chém vùng (không mặc định kill reset tất cả).|
|S28|Diablo IV official 2.0 PTR (historical)|[source](https://news.blizzard.com/en-gb/article/24130178/the-2-0-ptr-what-you-need-to-know)|Key passive Barb Barbed Carapace tiêu Fury tích phản damage aura; Sorc Energy Focus tạo barrier khi không mất HP; Enlightenment thưởng luân chuyển nguyên tố. PTR không phải latest live.|
|S29|Diablo IV official 2.0 patch (historical)|[source](https://news.blizzard.com/en-gb/article/24140808/diablo-iv-patch-notes-2-0)|Victimize có phiên bản gộp proc damage hoãn sang lần sau; Alchemical Admixture theo nhiều loại phi vật lý; thông số thay giữa patch.|
|S30|Diablo IV official 2.6 patch|[source](https://news.blizzard.com/en-gb/article/24266869/diablo-iv-patch-notes-2-6)|Boss stagger có resistance sau stagger, threshold tăng theo party; phiên bản 2.6 bỏ decay của buildup. Không suy diễn mọi patch khác.|
|S31|Guild Wars 2 Defiance bar|[source](https://wiki.guildwars2.com/wiki/Defiance_bar)|Thanh locked/unlocked/recharging; hard CC trừ trực tiếp, soft CC theo thời gian; Boss có cửa sổ phá thế riêng. Hosted community, một số bảng bị đánh dấu outdated.|
|S32|Grim Dawn official Devotion|[source](https://www.grimdawn.com/guide/character/devotion/)|Gắn Celestial Power vào skill hợp lệ; trigger khác attack/crit/kill/hurt/block; nếu gắn pet summon thì pet là source.|
|S33|Last Epoch official Paladin Passive Tree 14/2/2026|[source](https://support.lastepoch.com/hc/en-us/articles/46363365896987-Paladin-Passive-Tree)|Divine Essence tích phòng hộ khi HP cao; Divine Bolt khi melee hit có giới hạn; tướng giữ HP cao được lợi.|
|S34|Last Epoch official Sentinel Passive Tree 20/2/2026|[source](https://support.lastepoch.com/hc/en-us/articles/46363384093595-Sentinel-Passive-Tree)|Aegis of Renewal hồi khi block; Axe Thrower thêm phi vật theo đường thực khi đánh, ICD; Armor Clad giảm damage nguồn gần.|
|S35|Last Epoch official Void Knight Passive Tree 18/2/2026|[source](https://support.lastepoch.com/hc/en-us/articles/46363371591067-Void-Knight-Passive-Tree)|Echo bản thân sau delay, loại movement; Essence of the End có kill hoặc rare/Boss hit; Void Aegis dùng essence khi nhận hit lớn; Abyssal Fluctuation chuyển loại damage nhận; Rot Ripples lan Time Rot khi kill.|
|S36|Last Epoch official Beastmaster Passive Tree 17/2/2026|[source](https://support.lastepoch.com/hc/en-us/articles/46363359002651-Beastmaster-Passive-Tree)|The Circle of Life kill hoặc rare/Boss hit; Artor's Loyalty/Natural Bond một pet mạnh; companion ability buff/heal chủ-thú; Ambush đòn tiếp theo theo timer.|
|S37|Last Epoch official Lich Passive Tree 20/2/2026|[source](https://support.lastepoch.com/hc/en-us/articles/46363387775003-Lich-Passive-Tree)|HP thiếu tăng damage; Accursed Feast hồi bị giới hạn ngưỡng HP; Spectral Wounds dàn damage hit Boss/rare theo thời gian; đổi DoT nhận sang poison.|
|S38|Last Epoch official Bladedancer Passive Tree 20/2/2026|[source](https://support.lastepoch.com/hc/en-us/articles/46363419903259-Bladedancer-Passive-Tree)|Apostacy bỏ dodge đổi glancing; All In đổi noncrit/DoT lấy crit; Rhythm/Pulse theo skill khác nhau; Skiasynthesis tạo shadow hồi HP và thưởng shadow daggers lên rare/Boss.|
|S39|Last Epoch official Paladin Skill Tree 26/3/2026|[source](https://support.lastepoch.com/hc/en-us/articles/46362493169691-Paladin-Skill-Tree)|Cleric's Hammer attack trực tiếp trúng kích heal giảm sức và có cost; Divine Catalyst heal trực tiếp phát bolt; Cloud Voyager direct heal ally hồi riêng CD; đây là specialization node, không phải toàn bộ innate passive.|
|S40|Tân OMG3Q official roster (separate title)|[source](https://tanomg3q.vnggames.com/)|Hoa Đà ghi Đào Diệp theo lần thi triển tăng trị liệu; Lư Thực dù lơ lửng theo timer, mỗi chém dù tích giảm damage và hồi.|
|S41|Mộng Tam Quốc patch 7/2025|[source](https://www.m3guo.com/v2/news/patch/1751877805.html)|Mộng Trương Phi đánh thường/thi triển tích công và cơ động, full mở active xung kích; lịch sử/mode-specific.|
|S42|LoL Kindred technical wiki|[source](https://wiki.leagueoflegends.com/en-us/Kindred)|Di chuyển và tấn công tích Hunter's Vigor, đủ thì đòn kế hồi khi thiếu HP; Wolf có nhánh monster riêng.|
|S43|Diablo IV Rogue community snapshot|[source](https://diablo4.life/database/skills/rogue)|Reactive Defense tăng DR khi bị impairing effects; Rugged chống DoT; Balestra/Evasive class examples ở official PTR S28.|
## 4. Forty passive-oriented research patterns K68–K107
|ID|Name|N/R|R03 source|Related old patterns|Trigger and effect|S|Q|B0|B+|D|Sở trường chính|Counterplay / boundary|
|---|---|---|---|---|---|---|---|---|---|---|---|---|
|K68|Cô lập mục tiêu|R|S17|K06 K07 K24|Khi địch không có đơn vị cùng phe hợp lệ trong bán kính, đòn thật được thêm lực.|M|M|H|M|H|D/B0|Cụm địch làm mất bonus; Boss solo có thể quá dễ đạt, riêng tier/cap; không nhập pure damage.|
|K69|Thế HP cao hoặc HP thấp có đánh đổi|R|S33 S37|K21 K29|HP thực tại admission/impact thay cường độ; chọn giữ HP cao hoặc chịu rủi ro HP thấp.|M|M|H|H|H|Đa dụng|Hysteresis/expiry rõ, không thưởng đồng thời max full-life và low-life; không cố tình chết; HP/DR luật gốc.|
|K70|Phòng thủ/công kích theo hướng|N|S18 S26|K12 K27|So vector hướng cơ thể và hướng va chạm thật, cạnh/lưng/mặt trước quyết định phần thưởng/giảm damage.|M|H|M|M|H|D/Q|Actual facing/collision not sprite flip; không dùng cho hit không có direction; đường đánh thật, no perfect pivot; native HOLD.|
|K71|Tích lực theo thời gian hiện diện với tinh anh|R|S12|K02 K58|Đếm giây thực ở phạm vi với rare/Boss sống và targetable, pause khi ra ngoài hoặc bất khả chọn; cap theo đích.|L|L|H|H|M|B0/B+|Không tích offline, đổi gen reset; không biến toàn bộ Boss phase thành DPS guaranteed.|
|K72|Xuyên kích lưu lực trên đích cho hit sau|N|S13|K09 K10 K56|Đòn trúng tạo ngân sách damage lưu theo source/target; những hit đủ điều kiện sau của chủ hoặc ally tiêu một quyền.|M|M|H|H|H|B0/B+|Expiry/hit budget; không nạp từ chính child; ghi rõ raw/mitigated stage trước khi đề xuất, no double mitigation; Core HOLD.|
|K73|Đồng đội cộng dồn dấu trên cùng mục tiêu|R|S24 S25|K03 K09 K56|Chủ gieo dấu trước, ally thật đánh trúng góp tầng, đủ tầng mở một payoff; per-target refractory.|M|H|C|H|M|Q/B|Khác meter của chủ ở K56; không tính summon/child mặc định, Boss control denial có thể 0.|
|K74|Hai điều kiện tích cùng trạng thái: kill hoặc Boss hit|N|S35 S36|K04 K36 K58|Giết địch thường mở buff; nếu rare/Boss, actual hit hợp lệ có cơ hội mở cùng buff với ICD riêng/compatible.|H|M|H|H|M|S/B|Không fake kill, không cấp heal-on-kill/loot cho boss hit, nếu chung trạng thái cap không stack hai nhánh; độ mạnh điều kiện cần đo.|
|K75|Vết thương tăng theo đòn liên tiếp trên từng đích|R|S22|K02 K09|Stack thuộc target gen, mỗi hit thực củng cố, inactivity làm mất; có thể tách nhiều đích với cap.|M|M|H|H|H|B0/D|Phân biệt source-wide tốc đánh P04 và target-specific wound; không đổi target để lấy stack cũ; Boss duration riêng HOLD.|
|K76|Đòn đánh làm mạnh độc/DoT đang tồn tại|R|S01|K02 K09 K10|Chỉ hit vào đích đã có poison record của chủ tăng potency có trần, không phải mỗi tick tự tăng.|M|M|H|H|M|B0/B+|No application on resisted/expired poison; không nhân cả thời gian, crit, potency và stack mỗi lần; DoT formula HOLD.|
|K77|Hạ địch đang chịu trạng thái tạo nổ|R|S15 S07|K04 K10 K23|Actual own eligible kill trên đích bleed/curse/mark hợp lệ phát one paid burst tại vị trí chết.|H|H|L|H|L|S/Q|Boss trống không có cơ hội trước khi chết, không sinh loot/kill chain vô hạn; cap source ATK thay nhập %HP vô hạn.|
|K78|Mạnh lần gieo độc đầu hoặc nhiều độc độc lập|R|S16|K06 K09 K63|Phân biệt first application mạnh với stack DoT riêng thời hạn; lựa chọn build burst độc hoặc duy trì.|H|M|H|H|M|B/S|So cùng raw budget/tick; giới hạn stack/expiry TMB; không lấy Viper Strike active làm passive; no uncapped import.|
|K79|Hạ địch mở rộng hình học công kích|N|S14|K04 K27|Kill thực gần đây cấp một stack radius/reach hữu hạn cho skill phù hợp.|H|H|L|H|L|S/Q|Khu vực lớn chỉ có lợi nếu actual contact, không vượt cap3, expiry; không miễn phí tăng cả damage và radius.|
|K80|Nhận đủ sát thương để tự giải trạng thái|N|S19|K14 K17 K20|Sổ HP loss đủ ngưỡng kích một typed cleanse; reset khi lâu không chịu damage.|M|H|C|M|H|Q/D|Không lấy raw damage trước guard; cleanse không xóa mọi trạng thái; Boss debuff cần whitelist, no recursive damage.|
|K81|Phản kích đếm số đòn nhận thay vì tổng damage|R|S20|K03 K14 K17|Mỗi hostile root attack hợp lệ góp 1, đủ N trả counter hữu hạn.|H|H|C|H|M|Q/S|4 hit nhỏ khác 1 đòn lớn, không đếm 12 subhit giả 12 root; ICD và disarm/occupancy.|
|K82|Bảo hộ theo loại nguồn gây damage|R|S11 S34 S43|K15 K22|Phân loại attack/spell/DoT hoặc cự ly nguồn để bảo hộ bản thân/ally có chọn lọc.|M|H|C|C|M|Q/B theo loại|Không nhập phân lớp Intelligence của AFK; dùng typed native damage if verified; không cộng cùng strongest group.|
|K83|Chuyển loại sát thương nhận|N|S35 S37|K16 K49|Tách phần damage sang damage type khác trước áp phòng thủ tương ứng, không phải miễn sát thương.|C|H|C|C|H|HOLD|Raw sum conserved; không mitigation hai lần; Core elemental/Root HOLD, không tự chuyển toàn bộ sang kháng cao nhất.|
|K84|Tăng sức chịu đựng khi đang bị khống chế|N|S43|K20 K21|Trong trạng thái CC hợp lệ được nhận DR/kháng theo loại mà không xóa CC.|L|H|C|M|H|Q/D|Không biến thành immunity; không reward denied control; Boss vẫn có ích nếu thật sự gây CC; typed group cap.|
|K85|Hút máu còn dư duy trì sau đầy HP|N|S14|K16 K30|Giữ phần leech hồi dần đã tạo trong ledger đến khi expiry, có thể hồi khi mất HP sau đó.|H|M|H|H|M|B0/sustain|Không ngân hàng overheal vô hạn; source lifetime/cap/rate; không dùng leech tạo shield rồi tái leech; Core heal HOLD.|
|K86|Tích lực theo quãng đường thực di chuyển|N|S42|K02 K12 K53|Cộng actual distance walked trong combat hoặc hit đủ loại, mở đòn hồi/đòn cường hóa tiếp theo.|H|H|C|M|H|S/Q|Không tích teleport giả, idle ngoài encounter hoặc chạy vòng vô hạn; cap/timeout; Boss stationary giảm cơ hội.|
|K87|Dùng các kỹ năng khác nhau để tích thế|R|S28 S38|K34 K44 K47|Theo family/tag khác nhau đã được cast thật, đủ chuỗi tạo nhịp cường hóa.|M|H|H|H|H|Đa dụng|Không spam cùng family; một root một credit; đổi mode không tạo family mới; M17 giữ nguyên.|
|K88|Tàn ảnh lặp lại đòn sau độ trễ|N|S35|K43 K64|Một root hợp lệ đặt delayed copy của chính payload được cho phép, không phải clone actor hoặc spell steal.|H|H|H|H|H|Đa dụng|Echo sử dụng source snapshot/target validity, không tự echo hay phát normal proc, không copy movement; P24 giữ nguyên.|
|K89|Nội tại chỉ gắn vào nguồn phát động phù hợp|N|S32|K54 K63 K67|Một passive producer được gắn skill tag/trigger source cụ thể (hit, crit, block, kill); pet source tách riêng.|C|C|C|C|C|Event grammar|Architecture/reference not stat buff; TMB 13 P tự động không đổi slot; chỉ nghiên cứu lọc event theo family/type; không sao chép XP.|
|K90|Thay đánh thường thành di chuyển công kích|R|S04|K01 K11 K12 K21|Thay toàn bộ ordinary routine bằng actual xung kích theo path; cường độ có thể phụ thuộc tốc nhưng không sinh thêm normal root.|H|H|M|H|M|S/Q|Chỉ là alternate style, không đồng thời full basic cadence; collision/time/attack floor HOLD.|
|K91|Điểm ngọt cự ly và chính xác đòn đánh|R|S03 S02|K07 K13 K27|Khoảng cách thực tại impact ảnh hưởng crit/bonus; đứng đúng cự ly nhận lợi ích.|M|M|H|H|H|B0/D|Không guaranteed crit mới ngoài Core; exact range band và projectile/target motion; không cho AI tự dịch chuyển phi pháp.|
|K92|Dấu địch cho đồng đội tốc đánh khi tập trung đánh dấu|N|S21|K09 K22 K56|Ally nhận buff nhịp đánh vì thực sự đánh địch marked, đổi đích mất buff; chủ có thể lợi hơn.|M|H|H|H|M|B0/Q|Không buff cả map, expiry và target link; strongest speed/floor; clone policy tách.|
|K93|Hào quang tương hỗ theo ally hiện diện|R|S05 S06|K22 K24 K40|Aura buff ally trong vùng, owner được ích từ số ally thật nhận aura; cô lập bản thân là lựa chọn đối lập.|M|H|H|H|L|Q/B đội|Không đếm clone/summon/corpse, ra khỏi vùng mất; tránh bắt buộc stack đội vào một điểm nguy hiểm.|
|K94|Đoạt thuộc tính tạm từ đối thủ|N|S23 S11|K10 K43|Actual hit vào địch hợp lệ giảm chỉ số chiến đấu tạm, chủ nhận phần hữu hạn theo hiệu ứng.|M|H|C|C|H|Q/D|Khác P26 cướp buff có sẵn; không cướp vĩnh viễn realm/gear/Linh Căn, không scale ATK vô hạn từ Boss; Core HOLD.|
|K95|Hồi máu thực phát động công kích|R|S39|K48 K30 K54|Direct heal tạo child bolt khi thực sự hồi cho mục tiêu đủ điều kiện.|M|H|H|H|M|Q/B đội|One paid child/root, không heal từ chính child cấp lại; overheal=0 không trigger nếu actual-heal contract.|
|K96|Công kích thực phát động hồi máu|R|S39 S34|K14 K30 K54|Attack trực tiếp trúng địch hoặc block hợp lệ mở heal/ward của support có budget riêng.|H|H|H|H|M|B0/Q|Attack root vs proc child tách; không miễn phí toàn bộ active heal, cost/ICD; heal không sinh lại attack vô hạn.|
|K97|Hộ pháp theo lúc triệu hoán vào chiến trường|R|S08|K22 K28 K31|Actual new summon generation enters, grant one shield/buff eligible; support chuyên nuôi pet.|M|H|H|H|C|Q/B triệu hoán|Không grant lại khi refresh/VFX/respawn giả; cap actor và gen; không sửa P24.|
|K98|Một triệu hoán mạnh hoặc nhiều triệu hoán yếu|R|S36|K28 K33|Passive specialization giảm số lượng entity đổi sức mạnh từng companion, hoặc ngược lại.|H|M|H|H|C|B0/S triệu hoán|Cân bằng tổng actual actions, HP, target selection; không tự đổi cap hoặc stat P24, one school approval.|
|K99|Hộ thể tích lũy khi duy trì HP cao|R|S33 S28|K02 K16 K21|Ở trạng thái HP cao/không nhận HP loss trong thời gian đủ điều kiện thì tạo lớp dự phòng hữu hạn.|M|M|H|H|H|B0/D|Không tích ngoài combat; mỗi layer expiry, mất khi đã dùng; không bảo đảm miễn nhiễm mọi hit, shield source law.|
|K100|Tích trữ hộ mệnh rồi tiêu khi nhận đòn lớn|R|S35|K16 K23 K57|Có sẵn reserve, actual eligible hit vượt ngưỡng làm tiêu một resource để mở phòng hộ tiếp theo.|M|H|H|H|H|B0/Q|Thời điểm trước/sau hit rõ; không hồi sinh khi đã chết; đòn nhỏ bait không tự tiêu; core P28 HOLD.|
|K101|Đổi né tránh lấy đỡ một phần hoặc đánh đổi crit|N|S38|K11 K25 K33|Chuyên tinh loại bỏ dodge để nhận glancing; hoặc tăng crit multiplier đổi giảm noncrit/DoT.|M|H|H|H|H|HOLD|Hai ví dụ riêng, không cộng all; Core hit/crit/DR authority HOLD; không guaranteed evade rồi giảm thêm.|
|K102|Trạng thái địch hạn chế loại đòn của địch|N|S16 S10|K10 K20 K45|Độc/ấn có thể hạn chế crit hoặc antiheal, đủ tầng mới mở control khác.|M|H|C|H|H|Q/D|Không vô hiệu all boss attacks; type/tiers/stack cap, chống crit chứ không giảm mọi damage, cleanse/refractory.|
|K103|Hồi phục từ hạ địch và phần damage dư|R|S14 S16|K04 K29 K30|Actual kill của địch phù hợp mở recovery riêng; overkill có thể là nguồn leech có cap trong reference.|H|H|L|H|L|S/Q|Không dùng damage vượt HP làm actual HP loss; TMB native overkill/lifesteal/loot giữ, separate Core HOLD.|
|K104|Tài nguyên tiêu hao chuyển thành phản damage duy trì|R|S28|K16 K17 K26|Chi tiêu resource hợp lệ mở dự phòng phản damage có trần, release theo cửa sổ được khai báo.|H|M|M|H|M|Đa dụng, HOLD|No MP/Fury port; chỉ nghiên cứu existing paid action cost nếu có; reflection no recursive; không gán cho mọi spender.|
|K105|Gộp nhiều proc nhỏ thành một hiệu ứng có hạn|N|S29|K03 K17 K63|Nhiều lần đủ trigger tạo credit hạn chế; tới cửa sổ phát một aggregate payload thay 10 VFX/10 root.|H|H|H|H|M|Đa dụng|Không nổ cả từ denied/expired events, cap, expiry, attribution; không nhân lại raw input; giải quyết event load chứ không đổi HP Core.|
|K106|Đòn đánh sẵn sàng theo thời gian thực|R|S36|K03 K47 K52|Timer thực cấp một đòn mạnh tiếp theo, hold đến khi actual commit trong window; khác đếm đòn.|H|M|H|H|H|B0/D|Không cộng quyền khi idle ngoài combat, tối đa 1, miss consume, không thêm action.|
|K107|Đổi nguyên tố/loại kỹ năng mở trạng thái riêng|R|S28 S29|K44 K62 K87|Các tag khác nhau đã resolve mở window buff infusion; không chỉ lặp một tag mạnh nhất.|M|H|H|H|M|Đa dụng|Ngũ Hành native giữ nguyên; tag hợp lệ, window/expiry, không thêm SP hay nhập bảng nguyên tố khác.|
K89 is a passive source grammar (not a combat buff), K98/K101 specialization and K104 reference resource semantics are research not extra universal P. K107 and K87 overlap but differ (type/element diversity vs distinct skill family sequence); no both by default. Source S10 Dark Aura and S27 dagger pickup are reactive/active-related examples; source S39 is skill specialization, not mislabeled as an innate passive. R03 counts reference patterns rather than a number of new actual game passives.
## 5. Boss and group combat — research patterns beyond DPS
B01 Diablo IV Stagger: boss CC immune directly but admitted control contributions fill a separate stagger resource; patch2.6 shows post-stagger resistance and scaling threshold by group. B02 GW2 Defiance: separate locked/unlocked/recharging phases, hard/soft CC contribution different, break can interrupt a specific dangerous action or expose enemy. Two different patterns, not one imported global rule; Diablo 2.6 no decay, GW2 regeneration in many fights; preserve distinctions and all existing Boss/CC locks. 
Lessons:
- Boss-kill passives weak with no adds; use either specialize for pack, or a separate non-kill boss-hit trigger as K74 (Last Epoch Essence of the End / Circle of Life), not grant false kill credit. A kill bonus can remain intentionally weak at boss.
- Boss with adds: damage stats must report boss HP, add HP, overkill, time on boss, targeting diversion, protection, real kills and remaining time. No universal boss executes or %maxHP with no ATK cap.
- Control role in B0: existing raw damage from a control skill remains if actual hit; control may deny. A separate boss poise/defiance resource, if later authorized, would use admitted typed control attempts only in valid phase and cap per encounter, post-break refractory, no free damage or hard stun of every boss. Do not implement.
- Team focus: K72 (stored hit budget), K73 (ally marks), K92 (attack marked target haste), K76 (hit strengthens poison) make support contribute to boss without adding generic damage multipliers. Test actual target uptime, strongest armor group, no false extra hits.
- Defense density: K81 counts unique hostile roots, K80 counts actual pressure amount, K70 facing, K82 type. One heavy Boss hit differs from six PvP attacks and twenty small monsters. Compare actual survival and damage windows, not only expected outgoing DPS.
- Sustain vs burst: compare same source profile in early 15s, mid 30s, long 60/120s. 120s is design window, not proof native max90s MapBattleV2 encounter cap changes. Actual world encounter/session rules unchanged; no setting time scale.
### Illustrative deterministic traces actually calculated (not game simulation)
Presence trace: dt [10 in range, 5 outside, 7 untargetable, 9 in range same gen, 4 next gen] -> [10,10,10,19,4] accumulated seconds. Boss phase identity not inferred. 
Dual-trigger trace: fixture ICD4s, actual kill at0, boss hit .5/4, childKill8, false kill9, bossHit10 -> [{"t":0,"credit":true,"count":1},{"t":0.5,"credit":false,"count":1},{"t":4,"credit":true,"count":2},{"t":8,"credit":false,"count":2},{"t":9,"credit":false,"count":2},{"t":10,"credit":true,"count":3}]. In real reference passive chance is separate; here isolate ownership/cadence, no native values. 
Incoming count: hostile hit packets with root IDs [1,1,1,2,3,4] -> distinct root count [1,1,1,2,3,4], one counter ready after fourth unique; a four-hit visual alone is one root. 
Mode illustration at authored raw per hit H=100, 3 eligible independent targets vs one, area packet cap3 gives raw300 vs100, concentrated bonus160 vs160 (no collateral); actual mitigation/contact/overkill absent. Boss with adds can still be better off using focus if objective is boss HP. No actual combat/stat/gear acceptance, only math and event grammar.
## 6. Complete legacy K01–K67 contextual index (classification only)
These mode tags supplement R01/R02, never supersede mechanism definitions. H/M/C/L qualitative potential, see §2. For structural grammar entries H means broad applicability rather than bonus damage. Some effects remain HOLD.
|Existing pattern|S|Q|B0|B+|D|
|---|---|---|---|---|---|
|K01 Multi-strike tempo|M|H|H|H|H|
|K02 Encounter ramp / spend|M|H|H|H|H|
|K03 Cadence finisher|H|H|H|H|H|
|K04 Kill continuation|H|H|L|H|L|
|K05 Post-cast attack transformation|H|H|H|H|H|
|K06 Focus vs spread|H|H|H|H|H|
|K07 Target intent|H|H|M|H|H|
|K08 Bounce and fork|H|H|C|H|M|
|K09 Transferable marks/links|H|H|H|H|H|
|K10 Debuff creation and conversion|H|H|C|H|H|
|K11 Convert saturated stat|H|H|H|H|H|
|K12 Physical movement skill|H|H|M|H|H|
|K13 Range-conditioned behavior|H|H|M|H|H|
|K14 Defense-triggered retaliation|H|H|C|H|H|
|K15 Finite typed blocks|H|H|H|H|H|
|K16 Shield resource conversion|M|H|H|H|H|
|K17 Stored force and reflect|H|H|C|H|H|
|K18 Persistent area|H|H|H|H|M|
|K19 Acquisition mask / decoy|M|H|C|H|H|
|K20 Typed control, cleanse, trade|M|H|C|H|H|
|K21 Finite form and low-HP posture|H|H|H|H|H|
|K22 Ally link and role support|H|H|H|H|M|
|K23 Once-per-encounter crisis/death|M|H|H|H|H|
|K24 Formation interaction|M|H|H|H|L|
|K25 Cast mode exchange|H|H|H|H|H|
|K26 Resource/cadence interaction|H|H|H|H|M|
|K27 Geometry and hit allocation|H|H|H|H|H|
|K28 Summon lifecycle|H|H|H|H|H|
|K29 Health-sensitive damage|H|H|C|H|H|
|K30 Heal/overheal transformation|H|H|H|H|M|
|K31 Death and recall command|H|H|M|H|M|
|K32 Conditional cooperation|M|H|H|H|L|
|K33 Opportunity cost and unusual build|H|H|H|H|H|
|K34 Luân chuyển thức pháp|H|H|H|H|H|
|K35 Phản chế xen giữa và tiếp tục|M|H|C|H|H|
|K36 Nhánh thay thế khi control không hợp lệ|M|H|H|H|H|
|K37 Hoán vị đối xứng giao dịch|M|H|C|H|H|
|K38 Cô lập khỏi chiến trường|L|H|L|C|H|
|K39 Vai trò theo giai đoạn tham chiến|M|H|H|H|M|
|K40 Thưởng theo đồng đội còn sống|M|H|H|H|L|
|K41 Hồi chuyển trạng thái cục bộ|M|H|H|H|H|
|K42 Trì hoãn quyết toán sát thương|M|H|H|H|H|
|K43 Đoạt pháp whitelist|M|H|C|C|H|
|K44 Tổ hợp nguyên tố thành thức|H|H|H|H|H|
|K45 Phong nội tại có phân loại|L|H|C|C|H|
|K46 Lan truyền phép định danh|H|H|L|H|M|
|K47 Nội tại mở quyền chủ động|H|H|H|H|H|
|K48 Hỗ trợ tích lực công kích|M|H|H|H|L|
|K49 Chia raw damage trước mitigation|M|H|H|H|M|
|K50 Một kỹ năng thay hành vi họ khác|H|H|H|H|H|
|K51 Song dụng tùy phe nhận|H|H|H|H|H|
|K52 Ngân sách lượt cường hóa|H|H|H|H|H|
|K53 Tụ lực bằng thời gian không đánh|M|H|H|H|H|
|K54 Trợ kích theo root đồng đội|H|H|H|H|L|
|K55 Dịch thời điểm hành động kế|M|H|H|H|H|
|K56 Ally tạo tiến độ chuyên tinh|H|H|H|H|M|
|K57 Khôi phục quyền đã tiêu hao|M|H|H|H|M|
|K58 Phân loại đối tượng nhận thưởng|H|H|H|H|H|
|K59 Liên kết damage–heal hai phe|M|H|H|H|M|
|K60 Vật thể/địch bị đẩy làm đường công kích|H|H|C|H|H|
|K61 Trận địa × thức kết hợp|H|H|H|H|M|
|K62 Nguyên tố tồn lưu và thứ tự phản ứng|H|H|H|H|H|
|K63 Tách damage hit khỏi status application|H|H|H|H|H|
|K64 Cộng hưởng copy theo tag không đệ quy|H|H|H|H|M|
|K65 Phản ứng với chiêu không tấn công|L|H|C|H|H|
|K66 Một họ có cả chủ động và bị động|H|H|H|H|H|
|K67 Thứ tự sự kiện trước–trong–sau|H|H|H|H|H|
## 7. Kiếm Tu classification — existing V4 / selected D10 only
Read-only classification of 13 P and 15 A including one mobility/three U. Exact source c775652da75f94dad955918ffd7fe441a759469e; modes and pending refinements identified, no numerical change. Boss labels mean potential, not a gate overriding Boss immunity. Do not assume D09 or D11–14 selected. Name uses family base.
|ID|Family|S Q B0 B+ D|Sở trường chính|Reason / weak situation|
|---|---|---|---|---|
|P02|Kiếm Ý Phá Hộ|H H H H H|B0/Q|Phá giáp mục tiêu/cá nhân tách D09 OPEN; Boss có giá trị mạnh nếu DEF và tier cho phép; lan chỉ có lợi khi nhiều địch, shield weaken typed HOLD.|
|P04|Kiếm Tâm Thông Minh|M M H H H|B0/D|Giữ contact liên tục cùng mục tiêu, AS floor đã khóa; khi đổi đích dễ mất nhịp. Kill-retarget D13 OPEN.|
|P07|Ngũ Kiếm Bạo Kình|H H M H M|S/Q|Kiếm khí theo nhịp, giá trị area phụ thuộc actual contact; focus wave D13 OPEN.|
|P09|Kiếm Bộ Vô Ảnh|M H C H H|Q/D|Né đòn thường đủ điều kiện, không tự né Boss AoE/DoT; actual counter/decoy HOLD.|
|P12|Tiên Kiếm Phân Quang|H H H H H|S/Q/B (hội tụ)|Phân kiếm nhiều mục tiêu, hội tụ khi không có đích khác; giữ nhánh exclusive và cap3; Boss có nhánh hội tụ đã có trong V4.|
|P14|Kiếm Phong Truy Mệnh|H H L H L|S/Q|Kill chain riêng săn/quần; Boss không add không có target khác; không biến solo hit thành kill, nếu nghiên cứu K74 phải là payoff khác có cap và duyệt.|
|P16|Kiếm Tâm Đoạt Pháp|M H C H H|Q/D|Threat actual pending cast, boss immunity không được giả interrupt; readiness D12 OPEN; kiểm tra damage riêng, không tự thêm fallback.|
|P18|Hộ Chủ Tiên Kiếm|M H H H L|Q/B đội|Ally low-HP crossing shield; solo owner-only duel không phải cứu đồng đội; Boss party có giá trị; readiness D12 OPEN.|
|P22|Kiếm Tâm Phản Kiếp|M H C H H|Q/D|Actual guard/evade receipt; boss hits đúng loại mới có counter, không tạo marginal HP saved giả.|
|P24|Vô Tướng Kiếm Linh|H H H H H|Đa dụng|Giữ nguyên baseline; actual clone normal/cadence/HP/life, boss AoE có thể giết clone; không thay clone.|
|P26|Thần Kiếm Đoạt Phúc|C H C M H|Q/D|Chỉ địch có temporary removable buff và actual crit; boss protected buff không cướp; không có buff không có payoff.|
|P28|Kiếm Tôn Thế Mệnh|C H H H H|B/Q sinh tồn|Predeath bounded save, đúng hit đủ điều kiện và reserve/clone thật; not resurrection, source HOLD.|
|P30|Vạn Kiếm Tuyệt Mệnh|M M H H H|B0/D|Genuine normal roots, crit/marks, charge commit; kill trash dễ lãng phí, Boss contact thuận lợi.|
|F01|Khai Phong / Phá Giới|M H H H H|B0/Q|Đơn mục tiêu mở giáp, Phá Thế chỉ guard; không cộng dồn cùng group.|
|F03|Yến Hồi / Vô Ảnh|H H H H H|Q/S/B (nhánh)|D10=B short slash, repeated solo coefficients giảm; escape vs offense exclusive. D11 early Lv40 OPEN, no immunity.|
|F05|Hoành Kiếm / Hộ Đạo|M H H H H|Q/B/D|Guard đúng thời điểm, actual attack eligible; không parry mọi DoT/area. |
|F06|Đoạt Phong / Trảm Pháp|M H C H H|Q/D|Damage + actual pending interrupt; Boss không bị control nhưng damage vẫn resolve nếu hợp lệ, no free bonus.|
|F07|Kiếm Ý / Hóa Thiên|H M H H H|B0/S tùy form|Form thực với basic contact; balanced/Trọng/Phi, không tự mở extension; B29 giữ.|
|F08|Phi Kiếm / Xuyên Không|H H H H H|S/Q/B|Hai đường contact có thể quay trúng Boss hoặc nhiều địch, miss return giảm payoff.|
|F10|Bách Kiếm / Quy Nguyên|H H M H M|Q/S|Convergence nhiều stream không nhân từng stream, cần actual contact; đánh đơn vẫn có base2 group, không gọi là boss-only.|
|F11|Cự Kiếm / Trấn Hải|H H M H M|Q/S|Impact center vs outer, Boss thường không hất/choáng; direct damage có giá trị, không tự thêm stagger.|
|F13|Thiên Cương / Hộ Mệnh|M H H H H|Q/B đội|Guard hữu hạn, bảo hộ cá nhân/ally; party Boss cần đúng đòn nguy hiểm; charge có thể bị tiêu bởi hit nhỏ đủ ngưỡng.|
|F15|Thiên Hà / Tinh Hà Kiếm Vũ|H H H H M|Q/S/B đứng vùng|Timed field, boss to đứng vùng dễ contact, boss di động/phase giảm; KGC03 ramp OPEN.|
|F19|Vạn Kiếm Thiên La|H H H H H|Đa dụng tùy mode|Stationary/assist/orbit khác nhau; orbit low contact prior, ally anchor D13 OPEN. Single target không tự ăn 12 nhát nếu đường không trúng.|
|F20|Nhất Kiếm Đoạn Thiên|M H H H H|B0/D|Priority line/crit, burst Boss rất hợp nhưng có collateral thực; no guaranteed execute.|
|F21|Vạn Kiếm Ngục|H H M H M|Q/S|Exit/boundary control mạnh quần, Boss miễn displacement không có exit payoff; pure collapse alternative có direct damage.|
|F27|Hư Không Vạn Kiếm|H H H H H|B0/Q tùy mode|D10 retains U, route actual multi/solo, short8/long12, focus KGC02 OPEN, no full immunity.|
|F29|Vạn Cổ Kiếm Vực|M H C H H|Q/B tùy mode|Tịch Thời/Vạn Cổ/Thiên Đạo exclusive; boss freeze/suppression typed denial, mark+collapse có tiềm năng nếu actual contacts; không kéo dài clone.|
Sát Kiếm likely strongest continuous single-target focus; Ngự Kiếm excels area and can still use convergence; Thân Kiếm route/interrupt valuable PvP, Boss value depends on mobility and eligible hits; Hộ Kiếm survival and peel useful Q/B, not pure DPS; Kiếm Thể maintained form/clones useful sustained and area but clones can die. This is design intent, not ranking or test.
## 8. Research next, not game building
Owner specifically asks continue learning first. No auto V5 redesign or SAS50. Suggested next R04 source research: passive interactions in classic real-time RTS/ARPG/MMO/MOBA (Warcraft III, Grim Dawn actual mastery skill procs, Diablo/PoE boss encounter specialist mechanics, Lost Ark stagger/counter/weak-point, Guild Wars 2 traits, Vietnamese VLTK/Kiếm Thế and 3Q official older skills), plus real-time auto-combat hero team roles and PvE vs PvP action constraints. Need verify specific sources rather than list names. Can deepen passive design from same-root effects, aura topology, partial misses/parry, positional support, cast/attack reaction order, anti-CC and damage typed defenses, Boss phases and targetable windows. No new school or runtime changes until explicit owner scope. 
