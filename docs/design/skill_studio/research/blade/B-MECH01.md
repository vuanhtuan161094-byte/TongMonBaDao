# B-MECH01 — BLADE COMBAT MECHANICS & SKILL IDENTITY OVERHAUL
2026-12-09. Owner opens B research/preview, requests more saber skill references. Initial review 18b59231895584774683e9c26c67f0d4b7302e15; compatible implementation 83ebc260, b349ac0e, fd537d7a. B-FINAL retains all 50 choices, exact 183/35, six lines, 12 builds. No source/catalogue, game runtime, Save, CI, official VFX, merge main, new Studio or new game. All rare/typed/R24/Root/Boss HOLD and external LOCK retained. New C01–12 are proposed, not approved/attached to skills.

## Research references (mechanics patterns; no imported asset/coefficients)
| Game / reference | Sample techniques | Transferable design pattern |
|---|---|---|
| [Naraka Bladepoint official weapons](https://www.narakathegame.com/guide/weapon/) | Stone Form, Storm Slash, Rockfall Slash, Brutal Tide, Wave Breaker, Torrent Flow, Unyielding Hilt | Clash stability, charge risk, separate multi-hit routes, defense to offense. |
| [Guild Wars 2 Warrior](https://wiki.guildwars2.com/wiki/List_of_warrior_skills), [Full Counter](https://wiki.guildwars2.com/wiki/Full_Counter), [Defiance](https://wiki.guildwars2.com/wiki/Defiance_bar) | Hundred Blades, Bladetrail, Rush, Whirlwind Attack, Arcing Slice, Eviscerate, Fierce Blow, Earthshaker, Full Counter | Resource payoff, spatial return, windup, separate contact, resistance, conditional counter. Do not import boss stun or all weapon identities. |
| [Monster Hunter Wilds Great Sword](https://www.monsterhunterwiki.org/wiki/MHWilds/Great_Sword_Mechanics) | Tackle, Charged Slash, True Charged Slash, Offset Rising Slash, Perfect Guard, Perforating Slash | Committed power vs movement, interruption risk, opening and wound exploitation, reactive attack. |
| [Black Desert Armor Break](https://bdocodex.com/us/skill/1748/), [Warrior Awakening](https://bdoclasshub.com/classes/warrior/awakening/index.html) | Armor Break, Solar Flare, Overwhelm, Pulverize, Grave Digging, Frenzied Strikes | Guard into armor-break, upper impact, sweep, ground smash, positional setup. |
| [Where Winds Meet Mo Dao](https://www.gamewolf.tw/wherewindsmeet/article/martial_arts_10) | 嗟夫刀法, 風捲殘雲, 氣貫長虹, 鷹揚虎視 | Charge stages, stance/war intent, sweeping follow-up; no copy of shield or coefficient, distinguish Song Đao HP. |
| [Lost Ark Tempest Slash](https://lostarkcodex.com/uo/skill/16190/), [Shoulder Charge](https://lostarkcodex.com/uo/skill/16060/) | Tempest Slash, Shoulder Charge | Dash/launch/sequential contacts, stagger resistance, real transition instead of cosmetic phase. |
Official Naraka and community game wikis/databases are inspiration, not canonical TMB specifications.

## Exact family review
All 33 branch families preserve normal suffix human, immortal.a/b, divine.a/b; ultimate/P05 additionally 2 rare read-only per branch. Shared basic/mobility each 3 stages. 81 actions, 90 passives/innate, 12 rare. No new ID/slot, no simultaneous A/B.
| Exact family | Human name | Normal/rare | Identity contract / candidate |
|---|---|---:|---|
| shared.basic | Đao Pháp Nhập Môn | 3/0 | Keep separate ordinary packet, no branch CC/token/mark/receipt. |
| shared.mobility | Thiết Mã Đạp Quan | 3/0 | Keep lawful actual movement, evasion on command, no damage/teleport; obstacles and cancellation depend on common route authority. |
| cuong_dao.active_01 | Phá Vây Khai Sơn · Nhân Giai | 5/0 | C02 A push, B brief stagger/poise pressure if approved; one valid contact/root, no target cap increase. |
| cuong_dao.active_02 | Liên Sơn Trảm · Nhân Giai | 5/0 | C03 A first-contact slow, B durable priority; two separate hit times; no extra hit. |
| cuong_dao.active_03 | Cửu Trùng Hồi Đao · Nhân Giai | 5/0 | C03 3 distinct contacts with position and generation revalidation, one token/distinct useful HP target per root, never each hit. |
| cuong_dao.active_04 | Cuồng Đao Phá Vây · Nhân Giai | 5/0 | C04 A bounded cleave candidate, B heavy break; ≤1 token, lawful zero fallback; no new coefficient. |
| cuong_dao.ultimate | Cửu Trùng Cuồng Đao | 5/2 | C04 A three waves one fixed cohort, B one priority heavy impact; candidate displacement/poise break once/root; cap3 remains, 4–6 HOLD. |
| cuong_dao.passive_01 | Trọng Nhận · Nhân Giai | 5/0 | C09 contextual other-producer budget, original source provenance, no same-root feedback. |
| cuong_dao.passive_02 | Nợ Đao · Nhân Giai | 5/0 | C09 A02 cohort/priority real crit condition, not guaranteed. |
| cuong_dao.passive_03 | Hồi Thế · Nhân Giai | 5/0 | Static source cast-speed with existing timing floor; preview enabled. |
| cuong_dao.passive_04 | Tĩnh Ý · Nhân Giai | 5/0 | Static source cooldown recovery; no retroactive refund; preview enabled. |
| cuong_dao.passive_05 | Cuồng Tâm · Nhân Giai | 5/2 | C09 one ultimate token-dependent budget, no per-target/wave multiplication; rare HOLD. |
| cuong_dao.innate | Đao Tâm Quyết Đoán | 5/0 | One derived outgoing factor, no new slot; typed/aggregation HOLD. |
| tram_phach_dao.active_01 | Trảm Phách Nhất Tuyến · Nhân Giai | 5/0 | Named A01 own mark sink with version reservation, raw source payoff illustrated. C05 priority weak point, not instant kill. |
| tram_phach_dao.active_02 | Vân Giáp Trảm · Nhân Giai | 5/0 | C05 A02 front3 with one reserved marked beneficiary; actual armor-down is a distinct candidate, not implied by skill name or mark. |
| tram_phach_dao.active_03 | Phách Ấn · Nhân Giai | 5/0 | C06 private mark max2, actual useful HP/living/status admission; B short root candidate separately resistible. |
| tram_phach_dao.active_04 | Đoạn Thiên Tầm Kích · Nhân Giai | 5/0 | A04 legal approach to usable private/team focus, no new damage/teleport/mark. |
| tram_phach_dao.ultimate | Trảm Phách Đoạn Thiên | 5/2 | A private, Divine B one team allowance and tombstone. C06 B interrupt only pending hostile intent if approved; numeric ally bonus HOLD. |
| tram_phach_dao.passive_01 | Tầm Phách · Nhân Giai | 5/0 | C09 conditional own named sink crit; prehit, not guaranteed. |
| tram_phach_dao.passive_02 | Đoạn Mạch · Nhân Giai | 5/0 | C09 conditional own named sink outgoing; replace broad budget, no double multiplier. |
| tram_phach_dao.passive_03 | Định Tức · Nhân Giai | 5/0 | Static crit source, actual roll/typed authority HOLD. |
| tram_phach_dao.passive_04 | Truy Ảnh · Nhân Giai | 5/0 | Static basic-rate source preview; no extra skill attack. |
| tram_phach_dao.passive_05 | Mạch Tâm · Nhân Giai | 5/2 | C09 A durable target/B team readiness, no ally coefficient; rare HOLD. |
| tram_phach_dao.innate | Phách Đao Chân Ý | 5/0 | One derived crit channel, no additional slot. |
| tran_dao.active_01 | Thiết Quan Hộ Thể · Nhân Giai | 5/0 | C07 self mitigation with B reserve; candidate short anti-interrupt on legal commit, not shield/full immunity. |
| tran_dao.active_02 | Sơn Môn Trảm · Nhân Giai | 5/0 | C08 same-attacker counter, candidate stagger after own margin; A ordinary damage unless new approval. |
| tran_dao.active_03 | Hồi Sơn Chấn Đao · Nhân Giai | 5/0 | C07 one threatened ally or self fallback; directed taunt/rescue candidate, no mass aura or new damage. |
| tran_dao.active_04 | Định Quan Trảm · Nhân Giai | 5/0 | C08 front2 with original attacker one payoff; push candidate, no extra receipt/cover. |
| tran_dao.ultimate | Thiên Sơn Trấn Đao | 5/2 | C07 A one recipient/B dual 60/40 after reserve, fixed zone/expiry; candidate bounded anti-interrupt, no capacity shield/new recipient. |
| tran_dao.passive_01 | Trấn Cước · Nhân Giai | 5/0 | C09 Human static, advanced timing based on actual observed threat, no extra action/duration/CD. |
| tran_dao.passive_02 | Thiết Ý · Nhân Giai | 5/0 | C09 Human static/advanced typed direct contact on self; no universal DR+taunt. |
| tran_dao.passive_03 | Hồi Kình · Nhân Giai | 5/0 | Static personal DR source preview. |
| tran_dao.passive_04 | Thủ Quan · Nhân Giai | 5/0 | Strongest own actual marginal HP reflection OR same-packet receipt; no ally/shield credit or recursion. |
| tran_dao.passive_05 | Thiên Quan · Nhân Giai | 5/2 | C09 A protect-other/B counter-commit scoped personal replacement; rare HOLD. |
| tran_dao.innate | Quan Sơn Đao Tâm | 5/0 | One derived personal DR, preview source multiplication, no slot/guard capacity. |

## Twelve retained build templates — actual predicate matrix, not new gear stats
| Direction | Build | Scenario / distinct metric | Fail closed |
|---|---|---|---|
| Liên Trảm | B01 Sát Tinh | dense pack, legal direct crit and useful target count | no guaranteed crit |
| Liên Trảm | B02 Thiên Kích | moving pack, active context, revalidated wave contacts | no free recovery |
| Cuồng Thế | B03 Phá Cương | armored/real shield elite, valid armor-down or gear predicate | mark/guard/token not DEF-down |
| Cuồng Thế | B04 Hộ Sơn | heavy actual incoming, commitment vs surviving | no immunity |
| Mạch Trảm | B05 Sát Tinh | private named sink on marked elite, actual crit | no basic consume |
| Mạch Trảm | B06 Huyền Ấn | own mark admitted vs resistant enemy | team mark not own |
| Định Phách | B07 Huyền Ấn | own valid status while coordinating ally | team allowance separate |
| Định Phách | B08 Hộ Sơn | heavy actual incoming and ally timing | no invented ally coefficient |
| Thiết Quan | B09 Hộ Sơn | endangered ally, actual damage avoided | no personal credit from ally |
| Thiết Quan | B10 Tịnh Thần | real control tags and positional protection | no unconditional CC immunity |
| Hồi Sơn | B11 Hộ Sơn | own guard margin vs independent DR | no nominal/shield-only margin |
| Hồi Sơn | B12 Tịnh Thần | same-attacker receipt, actual status and expiry | no wrong attacker/extra cover |
Keep exact B-FINAL stage bindings, gear/root/typed/ownership and R24 mismatch STOP/HOLD; H base then Tiên A/B then same-line Thần. This matrix is a build test plan; no 24 build simulations or balance acceptance claimed.

## Owner decisions C01–C12 (all PENDING)
| ID | A retain | B recommended | C reject |
|---|---|---|---|
| C01 Common control | damage only | unified hard/soft CC, interrupt, displacement, status resistance and actual receipt | independent incompatible system per school |
| C02 Phá Vây | damage only | Liên Trảm short push / Cuồng Thế stagger on valid contact once/root; same cap | launch entire pack |
| C03 multi-hit | separated timing only | A02 first-contact slow; A03 revalidate each contact; no extra hit or ratio | full ratio every hit |
| C04 Đao Thế | stock only | one conserved A04/ULT payoff budget, A cleave/B poise-break; exact coefficients and B2/AT caps separately reviewed | free stack/execute/refresh |
| C05 Mạch Trảm | existing private named mark | separate real A02 armor-down with duration/amount approval, A01 focus | automatic true damage/pierce |
| C06 Định Phách | team opening only | B A03 finite root; Divine B ult interrupts pending cast only; one eligible allied primary packet | all target CC + unlimited team |
| C07 Thiết Quan | mitigation only | directed protection and short anti-interrupt/taunt under real threat and fixed region | mass invulnerability/shield |
| C08 Hồi Sơn | counter only | A02/A04 stagger or displacement on original attacker after own margin, no added cover/reflect | reflect+counter+reset |
| C09 passives | static/context HOLD | exact scoped replacement budgets with actual condition, typed/coefficient review, real crit/DR/clock | stack broad and replacement |
| C10 resistance | no new CC | shared immunity and diminishing returns; boss hard CC immune, no boss break vulnerability without separate authorization | permanent boss CC |
| C11 AI | nearest and cooldown | actual telegraph, threat, legal path, density/priority, expiry, party, finite fallback | forced scripted outcome |
| C12 gear/build | no new gear effects | evaluate all twelve after exact predicates and R24 authority resolve | bonuses inferred from name |
No automatic assignment of C01–12 in code. Numerical manual CC values are test fixtures only: stun1s, push1.5 field units, root2s, slow2s at 50%, hard control lock2s; ordinary/elite/caster/boss sample windups, boss rejects hard CC. Not source balance.

## Shared interface with Spear
At verified fd537d7a Spear SIMULATION blob a93e7d87e17919865935fa41e20e50d1835ce4f1 still states choreography did not introduce CC, knockback, projectile settlement, DEF-down, CD refund or gear. Spear mechanics-overhaul owner request is not yet implemented in inspected record. Propose neutral common interface only: encounter, source/owner generation, root and target generation, effect class, attempt/admission/expiry, actual HP/shield/contact, resistance reason, actual cancel/movement/mitigation evidence. Commit → windup/telegraph → release/revalidate → contacts → recovery. Stun disables movement/actions, root movement only, slow movement rate, interrupt pending intent only, knockback actual displacement, armor-down actual DEF value not mark, shield capacity not mitigation; boss hard-CC immune. No shared authority/module or Spear edits in this scope.

## Implementation and focused evidence
- Engine 83ebc260 (blob 11bc6a5bbe726f02b6569ae59e37e07006a37931): existing one-root ratios/cohorts preserved, distinct .25s contact spacing in design mode; token provenance/expiry; exact private mark version reservation and raw authored factor up to existing source clamp 1.15 (source illustration, not final converted coefficient). Team used tombstone, no new ally multiplier. Existing static cast/CD, basic rate and own DR previews only, contextual passives/crit/typed/gear HOLD. Density/priority, threatened recipient and A04 targeting; enemy windup and actual range miss.
- UI b349ac0e (blob 60dc058c6d6c378c4f3d119cc6ce8e536b922b1c): normal/elite/caster/boss fixture selection, visible intent countdown/status; independent manual CC buttons, disabled in source/rare/complete, no skill binding. Same Studio only.
- Offline fd537d7a (blob b29c590e9735d1991eb264e067515d9590c30a30): replaced exact embedded engine/UI scripts, 13 inline scripts parsed.
- Focused JS execution against exact pinned shards and model: 183 unique IDs/35 families, 81/90/12; 162 action/mode cases, selected exact skill observed 162/162, 4,270 casts, 4,701 contacts, finite HP/position and caps3/2; private mark controlled raw-source illustration 227.36 actual HP bonus at ATK1000; 8/8 manual interrupt/push cases normal/elite/caster/boss, no errors. Not real browser canvas or Godot; no CI invoked.
- Open: automatic CC, actual armor-down and poise, full contextual effects, status admission and gear authority, team numeric, obstacle path, complete 12-build live selectors/24 configurations, real-browser/human acceptance. No assertion of final combat balance. Owner chooses C01–12 before applying conflicting authored effects.
