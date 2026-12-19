# TSS12 M1b — Kiếm Tu deep review (bounded mechanic fixtures)

Base f950ace87646a30304e533be6ab1e94137dc1259. Read 16 E/F §02–09 and 13 P updated cards, TSS10 overlays and eight original Sword sources for E+11 selections. [Source E/F](../review/kiem.md) · [P](../mastery/kiem.md) · [Exact authority](../../sword/README.md) · [CF02](../../../../TMB_COMBAT_FOUNDATION_DESIGN_CF02.md).

## Corrections/precedence

- P07 R2: ordinary primary with real HP loss, not any Fire hit. Six allies cannot stack wounds on a single target; heal ignition and rare offensive-release/death residual must conserve remaining budget. TSS11 'Hỏa thật' fixture is not sufficient to define admission; original owner-selected R2 prevails.
- P02: actual own E primary or F01 first eligible surviving positive contact per root/victim; 3/4 marks pay on separate later qualified contact; no build + pay same root. Vô Ảnh only changes producer weights. TSS11 three E fixture is not automatic three marks.
- P04: four own primary contacts with valid HP loss/eligible shield, partial decay and fixed FULL, no refresh. TSS11 4s fixture isn't general clock. Tụ Kiếm/Phân Quang are exclusive, not additional roots. S75 20% permanent external AS is unlock, not guarantee .25s.
- F06 release wins timestamp tie; P16 is authored break gauge not duplicate actual cancellation. F08 flight independent of hand-held E. F10 3/6/12 paid formations, no triple damage.
- F11 remains OPEN; P12 direction only; P14 depends on P12. F19 original Tàng Kiếm and later TSS10 Hộ Hạp alternatives need one choice, not combined. P18 §03/09 need explicit team threshold subject (owner vs recipient) before integrated simulation. F05 own prevention only; F13/P18 cannot credit F05 force. P28 rescue not resurrection.

## Executed fixtures

29 distinct families, 141 assertions. Each row is one bounded mechanics test, NOT complete model of the card. F19 additionally 32,768 seeded uncanceled chain samples; not battles. Numerical illustrative inputs are fixtures, not tuning. No native hitboxes, full event scheduler, mastery curves all ages, natural trigger rates or duel/team/Boss proof.

|ID|Test|Assertions|Observed|
|---|---|---:|---|
|E|cadence/fast gate|6|20% is unlock, not saturation; full .253289s at +20% external|
|F01|paid shares and actual typed stun|6|300/480/750 base total; not D per hit|
|F03|real distance and canceled path|4|wall stops, no assumed complete movement; phase share conserved|
|F05|own prevention and return provenance|5|accepted guard before shield; own G400, return480 cap; shield does not feed guard|
|F06|contact before release, single cancellation|4|exact release wins tie; one terminal event|
|F07|element split not added root|3|at S100 100 becomes 140 =70 Fire+70 remaining|
|F08|out/return independently admitted|7|out miss does not erase return; no extra full D|
|F10|formation not sword count|6|3/6/12 paid tri-sword contacts, single-center budget|
|F11|exclusive impact zones; prerequisite|4|OPEN: nominal R21 not sufficient; actual F05 dependency retained|
|F13|capacity shield and transfer conservation|3|same-source strongest remaining, half transfer not duplication|
|F15|dynamic entry|2|late entry gets no retroactive pulse|
|F19|geometric chain finite budget|3|32768 haps: mean swords 2.0023, raw 340.849, max observed 13; no fixed cap|
|F20|line geometry and transfer|3|five legal bodies; rift reallocates 30%|
|F21|edge dedup and destroyed node|3|one crossing at shared vertex; no closure after node loss|
|F27|canceled segment and early finish|3|early finish is 70% not full, blocked segments do not pay|
|F29|finite response rights|10|five independent hostile active roots maximum|
|P02|mark producer, separate consumption, fast weight|7|overflow4 then consume on next root; fast 25% weight, not payout|
|P04|primary-only FULL state|6|no child stack or FULL refresh; exact expiry; specialty multipliers only|
|P07|finite wound budget; exact R2 source|9|positive ordinary primary (not Fire-only), one finite wound; no six-owner stack|
|P09|rare subset; token source gate|12|no second dodge roll; source/gen; no extra E|
|P12|direction-only E profile|5|candidate only; not accepted full card|
|P14|one redirect, remaining path|3|depends P12 proposal; no extra path|
|P16|break gauge not damage|3|only actual authored gauge; no F06 cancellation double count|
|P18|threshold crossing and living recipient|3|whose threshold in team requires owner clarification|
|P22|distinct reaction provenance|5|no F05 or child reflection recursion|
|P24|three distinct roots, real entity|3|destroyed at 2.5s loses third; no inherited P|
|P26|one whitelist dispel|2|no permanent equipment dispel|
|P28|one crisis consume|4|reserve before clone; second lethal allowed|
|P30|three roots, next root consumes|7|not same root; no Hạp/clone credit; separate 8s/3s timers pending|

Reproduce: node deep-kiem.mjs (standalone, no dependencies). Owner-selected cards unchanged; proposals remain proposals. No gameplay, Save, CI or merge.

M1d correction: F05 guard precedes F13 capacity shield, not upstream shield first. Re-executed corrected Kiếm script, 141 checks. See [cross-fixtures](cross-fixtures.md).
