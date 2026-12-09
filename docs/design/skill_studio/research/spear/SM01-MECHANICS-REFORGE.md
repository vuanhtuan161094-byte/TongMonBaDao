# SM01 — SPEAR MECHANICS REFORGE (owner B, 2026-12-09 13:43 ICT)

Owner: “ko phải do animation đâu. do m làm quá chán thếu cơ chế đó. khống chế,cc các thứ chả có. làm phương án B đi. với lại xem lại hình như tràn context liên tục r”.
MECHANICAL_RESEARCH_REOPENED / CANDIDATE_NOT_NUMERICALLY_APPROVED / IMPLEMENTATION_NOT_GRANTED. Reopen W04 only for gameplay mechanisms, not animation. Retain S-FINAL and D01–D26 as historical baseline; explicit candidate conflicts below, no silent overwrite. ONE GAME, existing Studio, PR72, all unrelated LOCK/HOLD, Boss immunity, Root OFF, 12 rare read-only, 183 IDs/35 families and 12 build templates retained. No runtime/Save/CI/combat VFX/catalogue/other-school edits, no main merge.

Evidence a1582e12b620ed5c0f23a813e8fddaf8843b9ae5; INDEX pin d476f4b3b19b936d2ea5522547217fb332b19e88. Re-read four branches/spear shards, paired rows by array position; exact ordinary suffix human/immortal.a,b,base/divine.a,b,base excludes six rare ultimate rows. 183 total, 81 normal action IDs/17 families all hit_count=1, 90 normal modifiers, 12 rare. 8 line-damage families, 5 single-target damage, 3 guards, 1 movement. SpearHuntPreview.js single settlement and 17 procedural visual profiles do not establish CC, repeated real damage or forced movement. See [S-FINAL](S-FINAL.md) and [SIMULATION](SIMULATION.md).

## SM01A — candidate common mechanics; no new shared authority

- Time: proposed world seconds, .25s settlement grid, pulse offset from first legal release. Keep source range/CD/ratio/cast unless explicit change below. Action occupied until final pulse; actual R8.1 timing/CD origin still HOLD. D = ATK × exact tier/lineage source damage ratio before DEF. One paid root, fixed admitted cohort; no new cast, free retry, cost, XP, mastery or loot per pulse. Weights sum to 1D per target unless explicit AoE delta; revalidate generation, living target, range/geometry/terrain each pulse; lost share not redistributed. Distinct pulse debit IDs; at most one mark/receipt/CC per authorized root-target.
- Hard CC: stun blocks movement/new action; knockdown same with grounded state; interrupt cancels only actual interruptible pending windup, never released damage, no CD refund; push moves along legal collision-checked segment, no wall penetration. Hard CC requires positive HP contact, not shield-only. One hard CC per root-target; sweep/ult primary only. Blocked push has no compensating stun. Soft CC: slow affects movement only, strongest magnitude wins, equal/weaker cannot refresh, no additive stacking. DEF-down separate debuff.
- Proposed anti-chain interface: target 6s window starting first successful hard CC; first 100%, second 50%, third denied. Duration rounded down to .25s; no additive duration (replace only if later expiry), no increment/refresh from resisted attempt; displacement also halved on second. Boss/immune elites fully immune to stun/knockdown/interrupt/forced displacement; slow/DEF-down or removal of designated Boss effects only if explicit existing Boss authority permits. Damage still resolves, no compensation. Cross-school DR/tenacity/status consumer HOLD, not automatic global change.
- Progression: Human base → Tiên A/B → Thần same lineage, not both. No automatic duration escalation. Candidate changes shape/hit schedule/CC status, not ID or raw source. No new taunt, aggro override or interception of HP. All 90 modifiers/rare and gear/root grants remain HOLD as before.

## SM01B — common (6 normal IDs)

Exact prefix tmb.skill.spear.; suffix basic/mobility.human, immortal.base, divine.base.
| Family | Mechanic |
|---|---|
| basic Thương Thức Khai Môn | Single normal thrust, 1D; no free CC, fallback while CDs run. |
| mobility Bộ Pháp Tầm Phong | Keep path-legal movement only and existing .35s evasion; no teleport, damage or free proc. Offensive charge belongs to Phá A03. |

## SM01C — Phá Trận Thương (25 normal IDs)

Prefix tmb.skill.spear.pha_tran_thuong.; suffix active_01..04/ultimate + human, immortal.a/b, divine.a/b.
| Family | Human candidate | Khai Lộ A | Phá Giáp B |
|---|---|---|---|
| A01 Khai Lộ Xuyên Trận (ratio1.40/range6.6/CD10) | Straight pierce cap3, 1D per target; positive HP slow25% 1.5s. | Prefer current observed lane>=2, lawful single fallback D07. | Cap1, original target, miss-only aim30. |
| A02 Thiết Mạch Phá Giáp (1.62/4.4/12) | Line cap1, 1D; actual DEF-down proposed 12% for 4s on HP contact, not additive/no refresh/no bypass. | Set up priority target. | D08: prefer ready in-range A03 on genuine own A02 status, no consume/extend/wait; R24 mismatch remains HOLD. |
| A03 Trường Phong Đoạt Tiêu (1.28/3.1/9) | Legal offensive charge to melee contact within source range; 1D, stun .75s on HP. Path/target lost = miss; occupied movement, no teleport/evasion. | Initiation on priority enemy. | Prefer own A02 status target if legal, ordinary fallback. |
| A04 Hồi Mã Chấn Quan (1.50/5.8/13) | 120-degree sweep within raw radius, cap3 distinct ranks primary then nearest eligible; 1/.45/.25D, primary push .6 units under collision/DR. | Cap3, one precommit alternative legal heading. | Cap1 original target, miss-only aim30, one push. |
| U Nhất Thương Phá Vạn Quân (2.35/7/46) | Heavy straight cap3, one hit each; first admitted positive-HP target only knockdown 1s. | D01/D12: Tiên4/Thần6, weights 1/1/1/.6/.35/.15, count-first and Thần equal-count HP proxy. | Cap1, same primary CC; exact Thần guard-gap D03 retained, no immunity/shield bypass. |

Conflict: A03 charge + stun new; A04 Human/A replaces D09 line cap1 with sweep cap3; precommit/no postcommit retarget unchanged. A04 max1.70D vs old1D (+70% nominal multi-target ceiling) proposed, not balance-approved. A01 slow/A02 actual DEF-down/U knockdown new; no pack-wide hard CC. Compare AoE budget with Đao/Quyền/Cung. No raw source change.

## SM01D — Long Thương (25 normal IDs)

Prefix tmb.skill.spear.long_thuong.; same five ordinary variants per family.
| Family | Human candidate | Vân Long A | Lưu Thủy B |
|---|---|---|---|
| A01 Vân Long Điểm Thủy (1.38/6.2/10) | Two pulses 0/.25s, .60/.40D each admitted target cap2. Only first positive HP on original main can create one receipt. | Count-first, lawful same-main A03; A lifetime UNKNOWN, no refund. | 3s own main receipt D15, second hit/new cast cannot refresh/replace. |
| A02 Long Ảnh Xuyên Vân (1.72/5.8/14) | Three straight pulses 0/.25/.50s, .40/.35/.25D, original target cap1, final HP contact slow25% 1s. | Long range tempo, no bend/receipt. | Same, no receipt creation. |
| A03 Lưu Thủy Hồi Phong (1.25/3.5/8) | Single close strike then legal .8-unit retreat away from target, no free damage/evasion, blocked retreat stays. | Prefer lawful same main with receipt; no refund. | D16 one owned main claim at commit; actual positive HP before expiry + nonzero payoff for candidate 10% current-CD refund. |
| A04 Thương Hải Quy Nhất (1.56/5.3/12) | Four straight pulses 0/.25/.50/.75s, .20/.20/.20/.40D, original target, final hit finisher. | No bend or feedback. | Tiên ordinary. Exact Thần alternate sink only if A03 due>=expiry, one claim, final positive HP before expiry. A04 magnitude UNKNOWN/HOLD, earlier pulses no extra sink. |
| U Cửu Long Liệt Không (2.35/7/46) | Straight cap3, one hit per distinct target, HP-contact slow30% 1.5s. | Tiên straight; Thần D04 strict capped count gain, path<=7.56, halfwidth .85, bend<=45 degrees, positive HP anchor, tie straight, dedup cap3. | Cap1 three pulses 0/.25/.50s, .25/.25/.50D, same target, final HP contact slow30% 1.5s; no Hồi Lưu/refund. |

Conflict: new pulse schedules replace prior one-packet restrictions for four listed profiles, including B ultimate; no old echo65/35 restored. D15–18 one receipt/claim retained with pulse-aware settlement. A04 final-before-expiry stricter candidate. A03 retreat new self movement, not knockback. No retarget, free proc or status refresh per pulse. Longer action occupation makes fleeing/interrupting meaningful; unused shares lost. Each split still sums to 1D.

## SM01E — Hộ Quân Thương (25 normal IDs)

Prefix tmb.skill.spear.ho_quan_thuong.; same five ordinary variants per family.
| Family | Human candidate | Liên Trận A | Trấn Tuyến B |
|---|---|---|---|
| A01 Liên Trận Hộ Tâm (guard/range6/CD16) | One paid ally shield; admitted new root removes one ordinary movement slow, not hard CC/Boss status. Rejected shield cannot cleanse. | D06: prefer known committed threat after release, weakest fallback. | Ordinary ally shield, no relay. |
| A02 Hồi Thương Thủ Vị (1.42/3.1/13) | Counter-thrust 1D; actual positive HP against pending interruptible windup allows .5s stagger/interrupt under hard DR. No free reactive cast. | Prefer hostile threatening ally if independently ready. | Prefer own threat when useful; ordinary fallback. |
| A03 Trấn Tuyến Khai Môn (self guard/2.5/18) | Self shield; while positive capacity, resist ordinary forced displacement (prehit check), not stun/knockdown or Boss mechanics. | Own survival while supporting ally. | Prioritize brace on observed self threat, no taunt. |
| A04 Tả Hữu Tương Y (1.35/4.5/12) | Single 1D hit; HP-contact slow35% 1.5s. | Approach <=2 units along legal path toward known hostile with committed ally threat, within original range; no teleport or aggro redirection. If blocked use lawful ordinary hit or miss. | Hold ground, ordinary slow hit, no rescue dash. |
| U Vạn Quân Thương Bích (guard/6/48) | One paid shield root with one proposed ward token; deny one ordinary hard CC from same incoming hit if actual shield absorb>0, excluding Boss. Only successful denial consumes token. | Tiên ally; Thần D06/D21–23 residual relay once same root/expiry; unused token transfers with residual, never duplicates. | Self shield/ward, no relay; raw weakest_ally conflict HOLD. |

D21 final .8 recipient MaxHP cap, D22 whole-root replacement retained. New cleanse/brace/ward/interrupt need shared CC/incoming attribution gate. D24 observed threat priority retained; no automatic damage reflection, forced redirection, HP interception, or duplicated mitigation credit. Hộ identity is active rescue/denial, not a damage class with decorative shield.

## SM01F — acceptance & compact resume

- Next: focused mechanical packets per family (<=8 exact IDs): shared CC/status consumer and Boss gate, Phá charge/sweep/DEF/CC, Long pulse scheduler/receipt, Hộ interrupt/rescue/shield. Compare adjacent schools only for exact conflict. Keep R24 mismatch, A receipt duration, A04 reward, B self-ult policy, scoped modifier/gear/Root/B2/AT and other HOLDs explicit. No global approval by implication.
- Existing Studio candidate mode as next scoped preview step: baseline vs SM01, same battlefield and official assets; actual AI actions, pulse debits, misses, legal displacement, CC timers, resisted status, actual interruption/ward. Use regular pack, moving targets, casting enemies, shield-only, CC-resistant elite, immune Boss, ally rescue. No scripted wins or extra damage from VFX. Compare TTK, actual CC uptime, interrupt count, lost pulse damage, useful shield/denial and survival. Acceptance is mechanically different combat with VFX disabled, not prettier effects. 12 builds retain identity, later update priorities using observed state only.
- Evidence limited to source read + arithmetic (four pulse splits sum1D, sweep ceiling1.70D, Khai Lộ ceiling4.10D). Not live simulation, runtime, balance, browser or owner numeric approval.
- Context protocol: fresh PR72 HEAD each task; read this summary + exact relevant family/shard and necessary consumer only; max8 focus IDs, handoff<=12k chars, no full register/Atlas/export/base64, no default 11-school sweep, no reread entire chat. Split exact scope rather than silently truncate. One specialist per school, serial expected-HEAD writes. Store owner decisions, alternatives, conflicts, evidence and next task in Git; chat only deltas/blockers. No new tooling.
