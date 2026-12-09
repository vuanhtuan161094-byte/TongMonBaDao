# K04 — Vạn Kiếm Quy Tông: recipient, commitment, bounded area payoff
School specialist: sword (whole Kiếm Tu); current work unit Ngự Kiếm signature only. Owner 2026-12-09 sent 12 school-specialist chats and directs next Sword step. **D01–D10 owner research selections retained; K04-D11–D13 PENDING; implementation NOT_GRANTED.** Reviewed evidence HEAD `4e145187cc21b8a0d2d1500180fcd33f036d26ac`, current pre-write HEAD `5d0e1ab22e32b1d5fcfd1dac01347c70ce63b747`, source pin `d476f4b3b19b936d2ea5522547217fb332b19e88`. Read [branch Resume](../ngu_kiem.md#resume--current-owner-decisions-and-next-task), [school dossier](../README.md), [INDEX](../../../INDEX.json), [SHARED](../../../SHARED.json). No canonical change, no new tooling, Save, CI, VFX or runtime; Q05 broader PARKED. One school writer; other specialists' files and shared checkpoint left unchanged for coordinator reconciliation. Git links provide persistence; no real-time sync claimed.

## Exact scope and source vs consumer
Primary family `tmb.skill.sword.ngu_kiem.ultimate`, five normal stage IDs; dependencies A01 Divine B, A02 Divine B, A04 Divine A, eight distinct focus IDs (prior retained focus); rare two ultimate rows stay gated, not approved or reviewed here. Source [Ngự Kiếm shard](../../../branches/sword/ngu_kiem.json), sword catalogue blob 091a54335feb8ed2b6d328974c0540ef0357c189, Atlas/Register/handoff and catalogue match frozen INDEX at evidence and pre-write HEAD. Exact prefix `tmb.skill.sword.ngu_kiem.`.
| Suffix | Catalogue pointer | Raw shape/cap | Raw ratio | Raw range / cast / CD |
| --- | --- | --- | --- | --- |
| ultimate.human | /skills/26 | circle/3 | 3 | 9 / 1.1 / 32 |
| ultimate.immortal.a | /skills/27 | circle/3 | 3.24 | 10.1088 / 1.0185 / 29.6296 |
| ultimate.immortal.b | /skills/28 | circle/3 | 3.3696 | 9.72 / 1.0185 / 28.49 |
| ultimate.divine.a | /skills/29 | circle/3 | 3.48 | 10.8576 / .9483 / 27.5862 |
| ultimate.divine.b | /skills/30 | circle/3 | 3.6192 | 10.44 / .9483 / 26.5252 |
| active_01.divine.b | /skills/10 | single_target/1 | 1.6286 | 9.28 / .2414 / 6.6313 |
| active_02.divine.b | /skills/15 | circle/3 | .9892 | 8.12 / .3103 / 8.2891 |
| active_04.divine.a | /skills/24 | single_target/1 | 1.682 | 8.4448 / .431 / 11.2069 |

All source status CANDIDATE_GATED_SOURCE_PENDING, element metal, no authored hit_count in these rows, no approved source grant. Parent/source/rare retain exact gates. No inference of effective cast time from raw numbers.

Static consumer evidence: `godot/src/simulation/combat/v63_human_skill_combat_system.gd`, blob `1db5ec7931d50aed8cbe8a47e156a3b77008b8e0` (same at evidence/pre-write HEAD):
- L6 MAX_TARGETS=3; L70 source validator cap; L876–903 best circle center score counts actual legal candidates capped at 3, ties distance then ID; L1456–1462 capture target, position, shape, ratio and clamp cap/hit_count. L1853–1897 circle release enumerates current live eligible targets at center, world mode nearest-center order (ID tie); otherwise ID order except specialized branch mark sort. No assumption of fixed recipient cohort from existing center alone.
- L740–772 cast loadout/cooldown/eligibility then enemy selector (Sword can_cast gate at L747); L814–858 current selector generic world geometry/fallback for non-P1, P1 branch rules shown do not specify Ngự Kiếm. L860–874 live hostile permitted in range. L1052–1074 existing pending-cast/ally-threat helpers are observable information; not evidence Sword uses them. L1330–1349 effective cast/projectile timing and event identity.
- L1628–1658 repeat hits restricted to blade/dual_blade damage; Sword defaults 1 in this path, _deal_direct called per admitted target/hit with ratio. No proof of Sword 70/20/10 or falloff consumer in examined path. L1937–1942 single-target resolve original target ID/alive/side. This does not prove all runtime paths/earned state. Actual full end-to-end implementation remains HOLD, no test or patch. B2/AT01–02 cap>3 and repeat hits blocked; M01–14, M17 selected envelope ×3.5/6/8 p1.35, EXP/Core/Boss/+25 and all shared gates unchanged. No invented mastery or final damage multiplier.

One named comparison: [Linh Tiễn B01](../../bow/linh_tien.md), reviewed blob `c48d12db9ef3b2881c7a10eff1db4594d7278951` at evidence HEAD. Bow specialist's choices PENDING (A02 heal/damage lineage mismatch, possible single-ally heal/area support), not owner-selected Sword grants. Ngự Kiếm intervention is killing/pressuring hostile source, NOT direct healing, mark armor-down, guard or guaranteed rescue; do not steal bow's support identity or silently resolve bow choices. No write to Bow. Qualified links W01/sword/ngu_kiem/K01-D01–D04, K02-D05–D08, K03-D09/D10; D09/10 local to this signature, no global cap policy.

## Vân Du — decisive remote intervention (D05=B)
Human: shared normal committed circle. Tiên A: prioritize one actual hostile recipient; Thần A: proposed same-target 70/20/10 already retained, manifestation Thiên Kiếm Pháp Tướng within cast; no extra actor. Research A04 clone separate admission (D06–08), does not duplicate or extend ultimate. A target is legal only if present, alive, hostile, in admissible range/position at commitment; evaluate current observed pending threat, ally position/HP and useful damage conservatively, no future oracle. If an observed enemy pending cast threatens ally, compare whether intervention is useful given own timing, not guarantee cancel (enemy may still act). If no viable threat, useful finish or ordinary valid target; do not hold ultimate forever, do not chase on delayed slices, no transfer or free refund. Preventing enemy action by kill does not yield guard receipt; Boss retains immunity/cast rules. Own ability to finish before impact remains a paper estimate, not current selector proof.

**K04-D11 — Vân Du AI target priority (PENDING):**
A choose low-HP enemy/finish first, useful farming, may waste tactical intervention.
B (recommend) observed threat first when lawful and useful; otherwise useful kill/current valid target. No guaranteed interrupt/cancellation, no forced cast when utility poor. Different from generic nearest/maximum circle.
C prioritize highest-HP/elite/Boss for reliable damage, loses rescue identity; no Boss bonus.
Owner decision concerns priority, not new coefficient, control or extra hit.

## Kiếm Trận — finite committed center (D03=A, D09=B)
A01 positive hit on living target -> own Ấn Trận 4s candidate -> legal center/geometry choice using A02/A03/ultimate. Mark is owner-specific geometry, not armor-down, team mark or persistent damaging field; no new status trigger from passive/innate. Choose ordinary action if mark expired or clusters dispersed. V18 mark-consuming Divine pulse remains HOLD; no new tick/second grant. The distinction between **fixed center** and **fixed recipient list** matters: current circle code enumerates live recipients at release, not snapshot list at commit. Future Thần cap6 only a research target, no widened radius or retarget authority.

**K04-D12 — choose actual AoE recipients (PENDING):**
A lock exact enemy identities/generations and center at commitment; only still-eligible in-area identities at impact can receive payoff, lost slots stay empty. Strong commitment, less flexible vs moving packs; source/consumer HOLD.
B (recommend) lock legal center at commitment, take one deterministic eligible roster at first lawful release based on current distance to center (stable ID tie), then freeze that roster/primary ranking for any authorized remaining pulses. No new targets after first release, no moving center or post-commit chase. This is a candidate explicit timing contract; not permission to retarget an already fixed single-target cast or to silently extend existing delayed behavior. In contrast to A it uses actual arrival occupancy, can hit newly entering enemies only at the first release. No reassigning lost slots or using a new area tick as another cast. Actual generation/legal selector and mark consumption HOLD.
C dynamic roster every pulse (bounded per-cast budget); stronger moving-pack coverage, undermines commitment and requires new occupancy/dedup contract; defer under D03=A.
For any option, primary/secondary rank stable at first cohort admission, not recalculated to promote a weak hit after a kill; only legal eligible living targets. No forced aggro, root, control or free on-entry damage.

## Bounded AoE payoff candidate (D10=B)
Use illustrative normalized unit D = one admitted target's *nominal* pre-target-specific base payoff under a hypothetical approved formula. This is not current damage or M17, no new formula or runtime cap. Limit primary cohort to at most three full recipients, then lower shares for rank 4/5/6. Nhân three, Tiên B max four, Thần B max six candidate; Vân Du one, all other skills keep source caps. Do not convert an unused share into bonus on another target; misses/expiry discard. Separate planned cast coefficient budget from target-specific DEF/crit/gear actual damage; verify M17 envelope and exact consumer before setting any actual cap or multiplier. No per-target duplicated mastery/reward/mark/HP debit; if nominal aggregate budget chosen, physical final damage can differ per target due to authorized modifiers, no claim of actual hard damage cap or change in mitigation order.
| Candidate | Rank 1/2/3 | Rank 4/5/6 | Total for 4 | Total for 6 |
| --- | --- | --- | ---: | ---: |
| A conservative | 100/100/100% | 50/25/10% | 3.50D | 3.85D (+28.33% vs 3D) |
| B balanced (recommend) | 100/100/100% | 60/40/20% | 3.60D | 4.20D (+40%) |
| C wide sweep | 100/100/100% | 75/50/25% | 3.75D | 4.50D (+50%) |

**K04-D13 — research falloff profile (PENDING):** A, B or C above. D10 already requires diminishing + bounded aggregate, so none is 6x full damage. This owner choice would select paper profile for later exact formula/consumer review only, not an approved numeric effect or universal AoE rule. If M17/authority cannot support it, keep HOLD and bring exact conflict to owner. No hidden damage compensation to Vân Du; single-target nominal baseline remains its own source/authority. Need later evaluate damage units/coefficients and real authored timing, enemy density, AI useful damage and actual earned gear; no QA loop now.

Paper cases (not runtime observations):
- 1 Boss or durable elite: each nominal candidate max 1D (its own lineage baseline), no multiplied single-target damage from empty slots; Vân Du 70/20/10 has opportunity cost if late hits miss; preserve Boss immunity.
- 2–3 mobs: ordinary primary payoff; no forced wait to fill quota. Vân Du can choose a dangerous target apart from group; Kiếm Trận can choose actual worthwhile cluster.
- 6 eligible grouped enemies (Thần B candidate): B weights 1,1,1,.6,.4,.2 total 4.2D. Three extra recipients expand coverage without doubling nominal cast payoff. If rank2 leaves after cohort freeze, 3.2D remaining at most; do not promote rank4 or reallocate rank2 budget.
- Moving group: under D12 A only commit-time identities still eligible; B center unchanged, first release occupancy snapshot; if center empty use existing lawful miss/fallback, no target migration. AI decides from current position, not future prediction.
- Party6 / world 30 hunter / many active monsters do not prove six eligible enemies in radius; no new global caps or party receipts. Compare actual clustered density/performant selectors only with separate authorization.

## Next and persistence
Ask owner D11–D13; keep all alternatives, reason and PENDING until owner selects. Then finalize paper signature contract, continue exact active A01/A02/A03/A04 tasks, passive/innate and character/build interaction within same Sword specialist. Existing A01 mark / A02 geometry / A03 line / A04 original return vs clone candidate are dependencies, not changed in this K04. No new IDs or source/consumer activation. Existing Studio backup retains D01–D10 selected histories; K04 pending choices saved in this durable research record, not a fabricated browser snapshot. On selection, update the applicable scoped journal/task with prior versions preserved and 12k packets. No new tooling, no shared file/checkpoint edits by this parallel specialist in this commit; coordinator may link this scoped commit, and school Resume points to it now.
