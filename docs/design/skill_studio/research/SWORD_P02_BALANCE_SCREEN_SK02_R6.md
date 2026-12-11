# SK02-R6 — P02 balance screen
Owner 2026-12-11 17:51 ICT: "kiểm tra lại nhé. xem có quá bá không nhé". Parent 1288cd33ae56c34e815f890c62ca8109d397b281. Additive numerical review of P02-R5; no approval, no runtime changes. F01-R6 accepted, R2/12/22, prior100, M01-C retained.
Executed seeded JS discrete event model, .25 authored-second tick, horizon120 authored seconds except8s clone stress, 17 scenario families 500 samples/config except six-source200; focused10-case C rerun. Baseline ordinary+F01 vs same with P02, actual modeled cast count affected by cooldown reward. Ordinary V4 raw350/420/455 at100 and intervals1.5/1.75/1.75. F01 accepted R6 weights/Kiếm Thế, windup.5/phase.25/recovery.75, CD6→5 Human,5 later. Commit when ready and unoccupied. Actual eligible contact chance/mark admission, per-source target marks, pity, one aperture per contact, own first then oldest eligible other, expiry half, multi-actor starter, no recursion. Refund only remaining eligible F01 CD while not resolving/recovering. Seeds 1234567+Math.imul(i+1,2654435761), uint32 LCG1664525/1013904223, second stream xor0x9e3779b9. Default crit20% for quantity only; raw direct/P02 before crit damage multiplier, DEF/guard/shield/Core. Durable targets, no kill/cleanse/actual AI/terrain. R2/12/22 local1 P02 and current ordinary/F01 L20; ordinary inherited strength not final M01-C, so denominator may exaggerate transition. Pack6 primary plus .55 or1 collateral per phase, ordinary priority only. Clone scenario assumes two independent45% ATK clones for8s, not native admission or final clone stats. No split strike path cancellation modeled. No actual Godot/CI test.
Metric total modeled raw increase vs baseline, not entire kit DPS.
|Scenario|R5 %|B %|C %|
|---|---:|---:|---:|
|R2 L1|5.15|5.15|same parameters|
|R10 L100|8.64|8.64|same parameters|
|R12 L1|16.33|16.33|same parameters|
|R20 L100|21.19|14.70|13.72|
|R22 L1|33.71|31.67|28.23|
|R30 solo|28.60|25.86|22.50|
|R30 50% crit events|31.95|28.82|25.46|
|R30 100% crit events|33.86|30.65|27.44|
|R30 70% contact/80% admission|23.63|20.84|not rerun|
|R30 half basic interval|25.64|23.32|not rerun|
|R30 basic only|13.15|11.84|10.52|
|R30 pack6 .55 collateral|25.08|22.70|19.56|
|R30 pack6 all contacts|21.52|19.69|not rerun|
|R30 two sword sources|35.31|31.17|26.93|
|R30 six sword sources|34.78|28.90|24.21|
|R30 owner+2 assumed clones,8s|26.06|19.69|17.51|
|R30 six swords pack6 all,50% crit|27.39|24.04|not rerun|
R5 risks: mark damage plus Cộng+30%, 2 starter marks and refund1s/6s. R30 solo casts22.29 vs baseline20, C21.92; refund7.63s vs C3.82s. R22 relative increase remains watch item, not universal OP threshold. Full-kit interactions P04/P07/P12/P30 and actual Core unverified. 
## SK02-D05 OPEN, C recommended
|Parameter|A R5|B moderate|C tighter|
|---|---|---|---|
|Human mark L1→100|30→60%|same|same|
|Tiên mark|60→80%|60→75%|60→70%|
|Thần mark|80→100%|75→90%|70→80%|
|Full Tiên100|400%|375%|350%|
|Full Thần100 solo|800%|720%|640%|
|Full Thần100 Cộng ally|890%|774%|688%|
|Cộng bonus|30%|20%|20%|
|Cooldown reward / recipient interval|1s/6s|.75s/8s|.5s/8s|
|Tái Mạch starter|2|1|1|
Keep probabilities25→35/35→45/45→55%, quantity1/2/2–3, threshold3/5/8, typed Thực/Hư/Cộng and mastery identities. C reward .5/8=6.25% authored-time credit cap, not exact DPS. One per recipient globally across targets. No ultimate refund, no arbitrary target cap. C Divine100 Thực240+Hư160+Cộng240 solo or Cộng288 split144/144 on actual cooperative paid strikes. P02 not yet accepted. Preserve F01, all LOCK/HOLD, CSD03/04, no Save/runtime/CI/VFX/main changes. No unrun results, no native proof. Owner decision next.

## Owner provisional decision — 2026-12-11 18:01 ICT
Owner quoted C (60/70/80%) and said "tạm chốt skill này. t k hài lòng lắm đâu. tiếp túc skill tiếp". Record SK02-D05=C PROVISIONAL OWNER_SELECTED. R5 Thực/Hư/Cộng mechanics with exact C envelope; user dissatisfaction retained as a required quality revisit in final cross-kit review. Do not reopen isolated P02 loop now or infer approval for runtime, native status/cooldown/clone/Save, all other families, or final school. Earlier R5 numerical alternative superseded as working candidate; old OPEN text above is historical. F01 remains accepted. Next F03 [SK03-R1](SWORD_F03_MOVEMENT_REVIEW_SK03.md).
