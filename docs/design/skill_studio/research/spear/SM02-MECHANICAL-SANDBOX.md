# SM02 — MECHANICAL COMBAT SANDBOX

Owner 2026-12-09 13:49 ICT: implement SM01 candidate on existing live Studio, prioritize real mechanics, no new animation; always give options; assess three-branch redundancy. Review 18b59231895584774683e9c26c67f0d4b7302e15; write parent bfc801fe6fcca220b7e9a94019ce19de81c3f4cb. **CANDIDATE / SANDBOX_ONLY / NOT_RUNTIME_OR_BALANCE_APPROVAL.** Existing S-FINAL comparison, exact 183 IDs/35 families (81 ordinary actions,90 modifiers,12 rare), 12 builds, all unrelated LOCK/HOLD, ONE GAME, PR72 retained. No Godot/Save/CI/combat VFX/catalogue/main change.

## Integrated
Existing Studio + existing offline HTML: SM02 vs S-FINAL skill rules, seven scenarios (mixed, pack, caster, Boss, rescue, shield, moving). Actual state-based AI, CC timers/DR, repeated HP debits and lost pulses, interrupts, charge/sweep/push/retreat, sample DEF-down, Hồi Lưu A03 candidate refund, shield cleanse/brace/ward and existing relay. Same assets; no new animation. VFX toggle suppresses choreography/floating labels; contact paths/shield/state cues remain. S-FINAL skill rules on same new sample arena/DEF/hostile AI, not bit-identical historical world; technical diagram and source modes preserved.

## Executed evidence
Actual candidate JS against pinned source models: 81/81 ordinary action IDs cast in mixed 60s; 24/24 build/tier cases cast in 60s; 12 rare remain stopped. Finite HP/position/shield. 10 mocked DOM/controller checks (mode, arena, build, tier, diagram, visual toggle leaves snapshot unchanged); 11 offline script blocks parsed. Targeted 120s scenarios: charge 6 movements, 9 CC; sweep 21 hit contacts / 5 pushes; long A04 18 extra hits / 11 lost pulses (S-FINAL extra hits 0); Boss 4 resisted hard CC / 0 applied; Hộ A02 4 actual pending interrupts; U 2 ward denials; A01 1 cleanse; A04 3 rescue approach movements. Aggregate sample 408 damage packets, 75 extra hits, 51 hard CC, 9 interrupts, 16 candidate A03 CD refunds. All 9 targeted gates passed. Exact evidence blob bd08f3f84c58f802c146ef116cecff97662262a8 (unreferenced object); retain focused summary here, not giant chat log.

## Limits
Clear bounded arena with body collision, no actual navmesh/obstacles; sample DEF250/Boss600 factor 1000/(1000+DEF), 30 Hz inherited time, .25s pulse spacing and sample stats. D03 guard expiry timing, A receipt lifetime, exact A04 reward, R24 actual DEF producer, shared status/DR and other source/consumer gates still HOLD. Brace ordinary-push protection coded, not separately exercised by current incoming attacks; Boss push is not blocked. Rescue approach not proof of prevented death. CC/DR duration and damage are not final balance. No real Chromium render/image decode, Godot execution or visual acceptance. No rare, passive or gear grants. Candidate is not new gameplay authority.

## Branch options (owner choice required)
A — Keep 3 distinct combat roles and 6 directions/12 templates. Phá = position/CC, Long = tempo/multi-hit, Hộ = prevention/interrupt/rescue. Best for 6-disciple teams if each provides unique utility.
B — Merge Phá + Long into offensive Thương with control vs tempo directions; keep Hộ. Reduce overlap and build complexity; requires exact-ID migration without deleting skills, save/reset or hidden unlock. Do not implement yet.
C — One school, 3 switchable stances/loadouts, shared basics and signature packages. Larger source/learning/slot changes; requires coordinator and owner.
D — Keep 3 branches but simplify each to 2 builds total (one per direction, 6 builds total); preserve all IDs and learned progress. Evaluate distinctiveness before removing templates.

Recommend **D for simplification after mechanical review**, A during comparison; only choose B if Phá/Long remain mechanically interchangeable. No structural change made.

Resume compact: live PR72 head, this summary + SM01 exact family, <=8 focused IDs/12k chars handoff, no full catalogue/export/history. Next owner selects branch structure or focused SM03 comparative playtest; no automatic global CC migration.
