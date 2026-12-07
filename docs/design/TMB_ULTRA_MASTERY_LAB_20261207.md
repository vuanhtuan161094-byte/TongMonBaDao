# ULTRA MASTERY LAB — M17 power envelopes
2026-12-07 ICT | Owner selected B research, **PROPOSED / NOT LOCKED** | PR72
Inherits c161a6dd, master M01C–M14C and prior M15–M22 candidate; exact read pin f0f2843912a19ca6db88c51bf3c582df05d25fa2. No gameplay/Save, EXP/Core/Boss/+25, economy, VFX or CI change; no main merge. M17 replaces neither prior candidate nor runtime without owner approval.

## 1. Design thesis
100 family levels should reward extreme specialization, not turn into a universal ATK multiplier or a hard realm gate. Compare old20 and Master ×2.5/4/5 against Grandmaster ×3.5/6/8 and Ultra ×5/8/10 (basic/active/ultimate damage). Test Ultra with original reward exponent 0.85 versus 1.35. New exponent is only the **reward** curve, not XP. Preserve the earlier proposed normalized family XP curve (100000×u^1.65), timing model and legal forms as separate pending choices. No Lv100 requirement for realm breakthrough. No reset on evolution or arbitrary realm-cap suppression.

## 2. Locked core, actual source timing
Read docs/DV2_REALM_BODY_COMBAT_CURVES_V1_PROPOSAL.md and existing battle source. G(r,f)=1.65^(r−1)×1.03^(f−1); ATK=20G(Tu Vi)+3G(Body), DEF=12G(Tu Vi)+7G(Body), HP=100G(Tu Vi)+90G(Body), Tiềm Lực 0 for isolated model. Post-DEF=A×ratio×2A/(2A+D) with no penetration/crit/resistance. Mastery applies **once to ratio**, not attacker current ATK in denominator. This matters: attack scaling and defense interaction must not be accidentally increased twice. Compare at equal minor floor 1, both independent tracks. Same-minor major ratio is ×1.65, while 10→next 1 is only ~×1.26 per track.
World timing read from MapBattleV2: 0.25 step, fixed 1.5 world action factor, Sword light basic .25×1.5 windup and .25×1.5 recovery, skills max(.25,cast)×1.5 and .5×1.5 recovery. Quantize impact/CD once. No change to cast/cooldown/range/hit count.
| Both-track gap | Core ratio | Relative fraction of target HP per same packet | Continuous multiplier required to tie reciprocal TTK |
|---:|---:|---:|---:|
| 0 | 1 | 1 | 1 |
| 1 | 1.65 | 0.5093 | 3.6614 |
| 2 | 2.7225 | 0.2443 | 13.6726 |
| 3 | 4.4921 | 0.1102 | 52.7685 |
| 4 | 7.412 | 0.0469 | 211.3512 |
| 5 | 12.2298 | 0.0191 | 875.534 |
Last column is not a victory prediction; same packet cadence assumed, no opening burst. Example +2 aligned realms require >13× continuous output to tie survival time, despite Core ratio only 2.72. A lower-realm master can threaten, not automatically win.

## 3. Reward curves
M(L)=1+(K−1)u^p, u=(L−1)/99. XP exponent unchanged at 1.65 pending M16 approval. Original reward curve .85 frontloads Ultra; new candidate p=1.35 puts more payoff in long investment. Both converge to exactly K at Lv100.
| Level | Master basic/active/ult | Grandmaster | Ultra old p=.85 | Ultra p=1.35 |
|---:|---|---|---|---|
| 1 | 1 / 1 / 1 | 1 / 1 / 1 | 1 / 1 / 1 | 1 / 1 / 1 |
| 10 | 1.195 / 1.391 / 1.521 | 1.098 / 1.196 / 1.275 | 1.521 / 1.912 / 2.172 | 1.157 / 1.275 / 1.353 |
| 20 | 1.369 / 1.738 / 1.983 | 1.269 / 1.538 / 1.754 | 1.983 / 2.721 / 3.213 | 1.431 / 1.754 / 1.969 |
| 40 | 1.68 / 2.359 / 2.812 | 1.711 / 2.422 / 2.99 | 2.812 / 4.171 / 5.077 | 2.137 / 2.99 / 3.559 |
| 60 | 1.966 / 2.932 / 3.576 | 2.243 / 3.486 / 4.48 | 3.576 / 5.509 / 6.797 | 2.989 / 4.48 / 5.475 |
| 80 | 2.238 / 3.476 / 4.302 | 2.843 / 4.687 / 6.162 | 4.302 / 6.778 / 8.429 | 3.95 / 6.162 / 7.636 |
| 100 | 2.5 / 4 / 5 | 3.5 / 6 / 8 | 5 / 8 / 10 | 5 / 8 / 10 |
Damage coefficients only; guard, healing, shield, mobility, control, reflect, crit and tempo not multiplied by 5/8/10. Keep the previous provisional single-channel budget for passive and guard: ordinary delta ×2, tempo/reflect delta ≤×1.5, guard saturation≤55% when baseline below, preserve stronger authored baseline, no new cap in runtime. Do not turn a guard ultimate into damage just because it occupies an ultimate slot. Support needs effective HP/mitigation contribution, not DPS parity. No stacking whole stat multipliers or extra procs. Native audit needed across existing root, gear, technique, lifesteal and reflection consumers.

## 4. Reproducible model, actual scope
5730 timeline cases (3600 rotation, 180 specialization rotations, 1650 synthetic mirrored duels, 240 focus duels, 60 generation-transition duels) + 350 isolated burst checks. Three branches × five legal generation/lineage pairs; exact 183-node catalogue. Fixed distances 2/6, cluster cap as declared, one actor's guard, max-overlap assumption; 120s, deterministic, source coefficient and timing with actual locked DEF/HP. Simultaneous impact batches, guard resolves before damage within same step, no array-order first-player victory. No movement/LOS, root/gear/passive/technique/crit, healing, CC, true AI, actual monster stats, actual PvP mode, boss phases, economic rewards or 30-hunter simulation. Telegraph fixture known up to 2.5 seconds, duels react only to opponent's committed pending cast, not future events. Identical form except explicit Human→Immortal/Immortal→Divine crossing; isolated rare packets hypothetical, not granted. Source monster catalogue itself marks many values provisional, so sensitivity on normalized HP is **not** measured enemy TTK. The earlier 360-case model remains as historical separate design proof; new model corrects basic recovery and min-windup assumptions. 
Run `node docs/design/TMB_ULTRA_MASTERY_MODEL_20261207.mjs` from pinned repository root, emits full cases. Saved JSON contains summary and selected details; not a second runtime catalogue.

### 4.1 120-second rotation, same realm, all damage mastery100
Values are aggregate damage / reference HP, not kill counts (target respawn and rewards are not simulated).
| Candidate | Ngự HP units (× vs Lv1) | Sát HP units (× vs Lv1) | Hộ HP units (× vs Lv1) |
|---|---|---|---|
| old20 | 7.91 (1.2×) | 8.126 (1.2×) | 6.219 (1.2×) |
| master | 22.896 (3.474×) | 23.773 (3.51×) | 15.592 (3.008×) |
| grandmaster | 34.022 (5.162×) | 35.415 (5.23×) | 22.531 (4.347×) |
| ultra_original_curve | 45.791 (6.948×) | 47.546 (7.021×) | 31.183 (6.016×) |
| ultra | 45.791 (6.948×) | 47.546 (7.021×) | 31.183 (6.016×) |
### 4.2 Synthetic mirror duels: lower R mastery100 vs novice mastery1, both tracks gap
Each cell wins / 15 (3 branches ×5 forms); same form at different realms to isolate Core. Not actual competitive mode.
| Candidate | +0 | +1 | +2 | +3 | Equal Lv100 median duel time (s) | Equal Lv100 ≤3s |
|---|---|---|---|---|---:|---:|
| old20 | 15/15; mutual 0 | 0/15; mutual 0 | 0/15; mutual 0 | 0/15; mutual 0 | 11.25 | 0/15 |
| master | 15/15; mutual 0 | 8/15; mutual 2 | 0/15; mutual 0 | 0/15; mutual 0 | 2.25 | 12/15 |
| grandmaster | 15/15; mutual 0 | 15/15; mutual 0 | 0/15; mutual 0 | 0/15; mutual 0 | 2 | 15/15 |
| ultra_original_curve | 15/15; mutual 0 | 15/15; mutual 0 | 0/15; mutual 1 | 0/15; mutual 0 | 2 | 15/15 |
| ultra | 15/15; mutual 0 | 15/15; mutual 0 | 0/15; mutual 1 | 0/15; mutual 0 | 2 | 15/15 |
Synthetic mirrored equal mastery fights are symmetric and may end mutual; a warning about tempo and full-kit escalation, not real PVP win/loss. 
Track sensitivity (wins among 15, master lower vs novice higher):
| Candidate / higher track | +1 | +2 | +3 |
|---|---|---|---|
| master / both | 8/15 | 0/15 | 0/15 |
| master / tuvi | 15/15 | 0/15 | 0/15 |
| master / body | 15/15 | 15/15 | 0/15 |
| grandmaster / both | 15/15 | 0/15 | 0/15 |
| grandmaster / tuvi | 15/15 | 0/15 | 0/15 |
| grandmaster / body | 15/15 | 15/15 | 9/15 |
| ultra / both | 15/15 | 0/15 | 0/15 |
| ultra / tuvi | 15/15 | 6/15 | 0/15 |
| ultra / body | 15/15 | 15/15 | 10/15 |
Generation crossing (R10→11 and R20→21 with next learned form and both track +1, no skill availability guarantee):
| old20 | 0/12 | 0 mutual | 12 loss | 0 timeout |
| master | 4/12 | 2 mutual | 6 loss | 0 timeout |
| grandmaster | 12/12 | 0 mutual | 0 loss | 0 timeout |
| ultra_original_curve | 12/12 | 0 mutual | 0 loss | 0 timeout |
| ultra | 12/12 | 0 mutual | 0 loss | 0 timeout |

### 4.3 Burst, actual source Human signature ultimates
| Option | Skill | Ratio at Lv100 | Same-tier HP fraction | +1 | +2 | +3 | Same tier after 55% guard |
|---|---|---:|---:|---:|---:|---:|---:|
| master | ngu_kiem | 15 | 1.285 | 0.654 | 0.314 | 0.142 | 0.578 |
| master | sat_kiem | 18 | 1.542 | 0.785 | 0.377 | 0.17 | 0.694 |
| grandmaster | ngu_kiem | 24 | 2.056 | 1.047 | 0.502 | 0.226 | 0.925 |
| grandmaster | sat_kiem | 28.8 | 2.467 | 1.257 | 0.603 | 0.272 | 1.11 |
| ultra | ngu_kiem | 30 | 2.57 | 1.309 | 0.628 | 0.283 | 1.157 |
| ultra | sat_kiem | 36 | 3.084 | 1.571 | 0.753 | 0.34 | 1.388 |
Human Vạn Kiếm Quy Tông source 3.0, Nhất Kiếm Đoạn Thiên 3.6; source target cap 3 and 1 respectively. Human Hộ ultimate is guard .26 not damage. The 55% guard is prior design candidate, not universal guard availability. Rare isolated checks retained in full model but Hộ rare acquisition gaps unchanged.
A single hit at ×10 can exceed HP even with unchanged DEF; **same-realm opponents at full mastery may die before a second decision**. At HP 3× reference, Ngự/Sát ultra ult fractions 0.857/1.028; do not infer actual monsters have these HP values. No added damage ceiling, HP inflation, realm immunity or boss change. Real acceptance should measure time-to-decision and overkill, not only theoretical coefficient.

### 4.4 Specialization and tactics
| Ultra Lv100 focus | Ngự (HP units) | Sát | Hộ |
|---|---:|---:|---:|
| basic | 17.899 | 18.08 | 18.89 |
| active | 27.544 | 27.911 | 17.476 |
| ultimate | 13.53 | 15.099 | 5.183 |
| all | 45.791 | 47.546 | 31.183 |
"Active" focus here means all damaging active families are 100, not equivalent training cost to one family; common basic, ultimate and all other families remain Lv1 in individual focus cases. An ultimate support specialist does not gain damage artificially. Compare both absolute contribution and time investment. 
| Config / branch | ready damage | tactical damage | ready opening | tactical opening | ready prevented | tactical prevented |
|---|---:|---:|---:|---:|---:|---:|
| master / ngu_kiem | 23.391 | 22.896 | 2.663 | 2.976 | 0 | 0 |
| master / sat_kiem | 23.987 | 23.987 | 2.853 | 6.194 | 0 | 0 |
| master / ho_kiem | 13.947 | 14.589 | 1.645 | 1.645 | 0.34 | 0.7 |
| grandmaster / ngu_kiem | 34.744 | 34.022 | 3.908 | 4.4 | 0 | 0 |
| grandmaster / sat_kiem | 35.715 | 35.715 | 4.215 | 9.689 | 0 | 0 |
| grandmaster / ho_kiem | 20.192 | 21.091 | 2.382 | 2.339 | 0.34 | 0.7 |
| ultra / ngu_kiem | 46.782 | 45.791 | 5.325 | 5.952 | 0 | 0 |
| ultra / sat_kiem | 47.974 | 47.974 | 5.705 | 12.388 | 0 | 0 |
| ultra / ho_kiem | 27.894 | 29.179 | 3.29 | 3.29 | 0.34 | 0.7 |
Ngự clustered pressure; Sát opening burst; Hộ useful finite guard. Fixed distance6 omits movement so Sát/Hộ cannot be declared unviable. No new universal resource, cast action, hit cap, effect/CC, invulnerability or game mode.

## 5. Recommendation and gate
Recommend **Ultra ceiling 5/8/10 with reward exponent 1.35 as candidate for a strong cultivation fantasy**, not unconditional runtime approval. Keep Grandmaster 3.5/6/8 as conservative fallback. Same-tier one-hit/tempo warning remains even with delayed reward, because Lv100 endpoints unchanged. At equal Lv100 ultra median 2s, 15/15 cases ≤3s vs grandmaster median 2s, 15/15 ≤3s. Do not pretend this proves tactical depth or full balance. Candidate design rule: ×5/8/10 applies to authored damage channel maximum; no extra arbitrary conditional multiplier or free stronger skill. Each W01 node must justify its timing, targeting, purpose, windup and counterplay in existing framework; if cannot, mark HOLD and request coefficient adjustment rather than rewrite locked Core or invent cap. Consider tactical tradeoffs (single vs AoE, exposed windup, finite guard, utility, lineages) before accepting a school. No rarity, mastery band, technique or realm double multiplying the same effect. A new damage cap/gating rule or boss defense is out of scope. Real trace replay and earned PvE test must verify ordinary enemies, healing/guard/reflect, skill scheduling, legacy learning raw XP gates, sources/availability, 30 hunters, gear/công pháp roots and independent body before any later runtime request. 
All 12/12 offline assertions pass (not native CI):
- Locked core reference (190,23,19): PASS
- Locked mitigation reference 23 vs 19: PASS
- No mastery stat mutation: PASS
- Caps exact and monotonic: PASS
- Guard independent of Ultra cap, positive residual: PASS
- Ready rotations do not change cast/hit count when only mastery coefficient differs: PASS
- All packet HP damage finite/nonnegative: PASS
- Same-source same-mastery symmetrical duel not array-order advantage: PASS
- Realm offsets no beyond R30: PASS
- Ultra slow curve not stronger early than same caps fast: PASS
- All 183 source IDs unique: PASS
- Rare excluded from equip simulation; evaluated as isolated hypothetical packet: PASS
Owner B authorized research only. M15–M22 still PENDING; preserve prior mastery pacing and catch-up proposals and existing 183-node detailed review blockers. Next decision: U-A Grandmaster safer 3.5/6/8; U-B Ultra 5/8/10 p1.35 (recommended fantasy ceiling subject to node validation); U-C Ultra exact original curve .85 (not recommended due early surge). No automatic implementation, no branch acceptance.
