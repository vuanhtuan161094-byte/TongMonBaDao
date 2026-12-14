# PVE-ECO01 — Encounter dossiers / 25 local leaders +9 named bosses
14/12/2026 ICT · OWNER_AUTHORIZED_RESEARCH / 34/34 first deep encounter candidates / NEW NUMBERS OPEN / IMPLEMENTATION_NOT_GRANTED.
Owner C — TOTAL PVE ECOSYSTEM CLOSURE, inherits e8041599 and MIV02. This is a detailed continuation of [PVE-X MB04–05](TMB_PVE_X_MONSTER_BOSS_REFOUNDATION.md), [MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), [CF02](TMB_COMBAT_FOUNDATION_DESIGN_CF02.md), [reset](../decisions/README.md#combat-decision-reset--owner-2026-12-12). Existing roster exactly 60 species +25 variants +9 named=94 profiles. E03=A, ONE GAME, Save v5, existing source/admission, economy, XP/progression/Body/+25, receipt, art/VFX LOCKs, Q order, no runtime/data/Save/CI/art/source change, no main merge/Codex Cloud. All proposed secondary stats/affinity/phase/skill/AI parameters OPEN. Source declarations not earned, live fight or approved mechanic.
- docs/design/D16_MONSTER_ANCHOR_COMBAT_CANDIDATE.json 917114e1b31a162b157feb249e3e5c1c4465fbe2
- godot/data/combat/r24_local_leaders.json 95a2752ef71e4da4f1ff03d4bc1a587e525cafec
- docs/design/D16_BOSS_LIFECYCLE_COMBAT_CANDIDATE.json 95b6baccd5aa6955624596aabd8022872d472b61
- godot/src/simulation/combat/hunting_map_v2.gd 8207e7a970f815c322415cc6e08e50bb54439e8d
- godot/src/simulation/combat/monster_catalogue_v2.gd 63ae94b258b8f152a96a60c6d276121d7574a2b9
- godot/data/combat/v63_human_combat_catalog.json dd0d74b7ec82ccaad03756eef6d6bdb3359484df
- godot/data/combat/v63_immortal_combat_catalog.json 96a9339ba4d211d1dfc4abde6206462f854f21c0
- godot/data/combat/v63_divine_combat_catalog.json ced59e0dc9957259882c939546694a5766b95021
- godot/src/simulation/combat/v63_human_skill_combat_system.gd 3b15fcd31799789682b752626db07427367b182e
- docs/design/TMB_PVE10_POWER_BALANCE_EVIDENCE.json b5f690fad725e2eafe3413fdd299b69e223862c4
- docs/design/TMB_PVE_X_MONSTER_BOSS_REFOUNDATION.md ce246d1cc6e0b925082e20325a8ba7ae1fb91c99
- docs/design/TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md a010930b672dca8f50b8afc78f895c7bd4b96070
- docs/design/TMB_PVE_MONSTER_ENCYCLOPEDIA_BOSSES.md 975cf19352f34a6ca21bf5bbc4054b5176072547
- docs/design/TMB_COMBAT_FOUNDATION_DESIGN_CF02.md e010eaacfb289d51102816b963df67d983bef23e

## 1. Source corrections and cross-game lessons
[GW2 defiance](https://wiki.guildwars2.com/wiki/Defiance_bar) suggests typed window pressure, not imported immunity or size scaling; [FFXII Gambit](https://blog.playstation.com/2017/07/07/extended-play-how-final-fantasy-xiis-gambit-created-one-of-the-most-distinct-rpgs-ever/) conditional autonomous AI; [FFXIV Duty Support](https://na.finalfantasyxiv.com/game_manual/dutysupport/) NPC party examples. Our game all AI, no pixel recognition/manual puzzle or forced school. 
- 25 local leaders each once-eligible roll D1–5 1/3/8/16/100%, replaces actor0 (3/4/5/6/7 existing count), NOT guaranteed D5 if gate/cooldown denied. Source cooldown 30/45/60 sim ticks, 1 tick=1 sim minute. 24 source phase attack_speed@45%, one DR@45%; 12 no signature field (control_signature separately present; not proof consumer). Source local actor behavior_ready=false, loot_ready=false. New phase replaces source generic phase proposal, not additional buff. 
- Ranked named install replaces actor0, existing escorts kept, source primary calculation uses G, origin factor, boss tier and LEVELS and boss factor once. Origin technical race/element/basic inherited (install sets no new actor element); actual boss skill element declared individually, proposed new defending affinity below NOT current source. Named ranked 1–30 eligible with ordinary party groups ≤6; legacy exact6; 90s finite cap, separate continuous session/respawn. Do not invent headcount or victory gates. Existing source rank and loot independent from origin; no double reward. 
- **Recovery correction:** ranked_boss_recovery actually uses elapsed=max(0,tick-settled_tick)×60 seconds, HP ratio += max(0,elapsed−20)×rate, clipped1. Rates per simulated SECOND after delay: thu_linh .002, dai_yeu .0015, yeu_vuong .001. Prior per-tick descriptions incorrect. Retry available settled+8 ticks if retreated else+1; cooldown after win uses source route/divisor4. Keep life/phase/difficulty/seed; no offline combat/reward. Example HP=.30 after non-win: 1 tick→.38/.36/.34, 8 ticks→1/.99/.76; only eligibility at retry tick, not extra regen on UI view. Do not change recovery or source clock. Source old summaries cannot authorize revival. 
- Primary source verification: 125 leader D rows and 45 independent named source formula D rows against rounded PVE10; 0 mismatches. Old D16 named candidate kept separate, do not multiply or adopt. Boss HP can exceed 2^32 (Bất Diệt D5 >5b); integer display only; verify native numeric transport, Save, UI width later, no new truncation or integer runtime change.

## 2. Shared event and AI contract (proposed)
Local leader inherits its exact species' MMD card as base behavior/visual; secondary candidate vector from MIV02 with generic effect resistance +.05 capped .22, crit resistance +.04 capped .20; typed bonuses from species +5pp on stun/root/knockback only capped60; element resist same base native channel +5pp capped45, others unchanged. No random affinity/floor/profile, no duplicated ordinary elite trait. This explicit proposal preserves differences; no automatic boss-tier multiplier. Local phase one-use opportunity consumes at first eligible start after threshold; phase latch at actual HP loss, no heal reset. Trigger enters pending transition; if already casting finish current committed schedule, next legal opportunity within tactical choice; no invulnerability or forced HP floor; if HP0 no phase action. Interrupt consumes use and releases no further packets. If no legal target, hold opportunity until legal or death; phase eligibility persists, not free attacks. Phase cooldown n/a once/life (source phase timer not combined); no hidden AS buff. Candidate basic/signature as MMD reference (exact basic ref, signature if existing species; 12 missing leader signature consumer HOLD), plus one special phase replacing ordinary elite trait. 
Named three phase thresholds source as design candidate; phase number monotonic, crossing both in one hit opens phase3 without forcing phase2 attack, no minimum time, no HP floor. Phase thresholds give permissions, not auto cast or immunity. Phase opening only after actual HP loss event and actor alive. Basic legal clock, never reset. Each skill unlocks at minimum phase (all earlier still usable), choose utility (CF02) and legal reach. One occupied cast/action, no overlapping root schedules; CD starts on first release, next action after last scheduled release+recovery; for persistent field (Chu Hậu 4 ticks) owner release schedule blocks until last for this conservative design, no additional field actors. Multi-hit schedule all locked at start; each later shape visibly marked from start until its release, no tracking; first warning actual windup. Actual geometry/path at release, each eligible gen once per packet, no global cap3. Range for projectile legal target at windup+release, actual projectile flight/collision, miss on blocked path; no invisible/free damage. Named basic geometry single legal contact, ratio/timing below. 
Secondary, elemental, CC: CF02 five-element cycle 1.25/.8, extensions neutral (no innate Lôi weak to Thủy or Băng weak to Hỏa from old counter metadata). Generic + typed admission once, p=clamp(base+hit−generic−typed,0,1), all new immunity false; outside protected window hard duration×.35 named/.60 leader, soft×.65/.85 proposed; root categorized hard movement-only, slow soft, silence hard cast-only, taunt separate uncommitted redirect (no forced move). Poison/burn/mark/shred/ATK-down duration not automatically shortened. Displacement valid path and distance per CF02; no wall dmg unless separate actual authored. Shield/DR/shred/pen/DoT/heal rights per CF02. Pen max in own packet category; shared shred strongest, then private pen; DR multiplicative remaining; shield max remaining not HP; same-source mark distinct. DoT snapshot total budget divided over authored ticks, no child proc/crit/heal or repeated application per root+target if stated. True heal cap and missingHP, no double lifesteal on drain root. Heal/cleanse does not reset phase/receipts; cleanse removes oldest eligible harmful timed status by priority root/silence/poison/burn/mark/shred/slow, tie event_id; not phase/provenance, no cleanse of already released packet. 
**Break:** only on authored skills below, window same as real windup 3/3.5/4s. Human/Immortal/Divine base100/125/150 points (proposal), ordinary legal control roots hard25, explicit interrupt35, soft slow10; root movement hard25 not duplicated as soft10. During protected windup qualifying interruption converted to pressure instead of unconditional cancel. One distinct root per window and max category, no DoT/child/multi-hit/clone duplication; validate actual landed legal contact and chance; if interrupted by real break, cancel unreleased packets, stagger2s, no free damage buff. Native source has different counter/gauge, no automatic reactivation. Team reserve actual ready legal control with ETA<window end; if unavailable, prioritize path exit/guard, never require school/element. Protected break windup is fixed real duration, not shortened by the proposed cast_speed (regular skill windup still uses CF02); window threshold stays fixed (no headcount scaling), solo can evade/guard rather than mandatory break. Xích Viêm ultimate extended to3s to make optional break real, previous2s inconsistent with 100/3s. For Bất Diệt divine_4 / Pháp Tắc divine_4 no unavoidable wipe on missed break: heal/cleanse has finite cost, counter via DPS/recovery. All proposed numerical windows OPEN. 
No new summoned actor, all effects visual/field data. Old native source summon metadata (divine max4) remains implementation evidence; not removal now. No phase or spawn update on save/view, exact-once settlement source, no loot/EXP/economy change. If durable pending phase/consumed/cast state not already supported Save v5, HOLD implementation until proof/explicit migration decision.

## 3. 25 local leader deep dossiers

### Thiết Bối Hùng · Thủ Lĩnh — `hunt_r02/c10/leader/thiet_boi_hung`
Map hunt_r02/c10 (logical only); R2.1 (Lv11) · yeu_thu · fixed metal. Origin thiet_boi_hung; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 30 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 1577/27/68 | 1767/29/72 | 1987/31/75 | 2240/32/79 | 2524/34/83 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 0.92/-0.07/0/0/0.045/1.6/0.02/0/0/0.03/0.04/0/0; NEW 0.92/-0.07/0/0/0.045/1.6/0.06/0/0/0.08/0.04/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 15/0/0/0/0/0/0/0/0/0 → 29/5/0/0/12/5/0/5/0/0.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 20/15/10/5/5/10/0/35/5/0/0/5; no immunity.
**Basic ref** `tmb.monster.skill.thiet_boi_hung.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** `tmb.monster.skill.thiet_boi_hung.signature` source field; candidate uses species exact `tmb.monster.skill.thiet_boi_hung.signature` subject to consumer.
**Old source phase:** 45% damage_reduction 12%/6s, source warning1.5s.
**NEW phase once:** 60% HP, Kim Bối Thiết Thành, self, total 0 ATK, windup1.5s, last release offset0s, recovery0.5s; legal ordinary interrupt before release, no break gauge here; shield22% Hmax/4s, max remaining same bucket; no additional DR.
**Counterplay/AI/visual:** Giáp lưng dựng, ngắt trước release hoặc chờ khiên; Hỏa khắc Kim. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.1` D1–5: 2/3/4/6/8; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R02; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `yeu_dan` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Xích Diễm Báo · Thủ Lĩnh — `hunt_r03/c10/leader/xich_diem_bao`
Map hunt_r03/c10 (logical only); R3.4 (Lv24) · yeu_thu · fixed fire. Origin xich_diem_bao; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 30 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 1083/97/37 | 1212/102/38 | 1364/108/40 | 1537/114/42 | 1732/121/45 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.04/0/0/0/0.06/1.7/0.02/0.04/0/0.03/0/0/0; NEW 1.18/0.06/0/0/0.08/1.7/0.06/0.05/0.03/0.08/0/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/15/0/0/0/0/0/0 → 0/5/0/31/5/0/8/0/0/0.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 13/10/18/0/0/5/15/10/0/0/0/0; no immunity.
**Basic ref** `tmb.monster.skill.xich_diem_bao.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** `tmb.monster.skill.xich_diem_bao.signature` source field; candidate uses species exact `tmb.monster.skill.xich_diem_bao.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 55% HP, Xích Ảnh Truy Sát, single R5, dash≤3 each, total 2.7 ATK, windup1.2s, last release offset3.2s, recovery0.55s; legal ordinary interrupt before release, no break gauge here; Chọn HP% thấp legal; mark public 5s (không buff dmg), first1.35 then second1.35 at +3.2s, each warning≥1.2s; second requires same living target/path, else skip; no stun.
**Counterplay/AI/visual:** Bảo hộ target, chạy ngang lối lao; Thủy khắc Hỏa. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Actor species khớp bảng vùng: `tmb.monster.material.r03.essence` ×1 (10%); `tmb.monster.material.r03.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.1` D1–5: 2/3/4/6/8; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R03; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r03.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Hàn Sương Hồ · Thủ Lĩnh — `hunt_r04/c10/leader/han_suong_ho`
Map hunt_r04/c10 (logical only); R4.7 (Lv37) · yeu_thu · fixed ice. Origin han_suong_ho; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 30 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 3389/141/123 | 3795/149/129 | 4270/158/136 | 4812/166/143 | 5422/176/150 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.16/0.07/0/0/0.075/1.5/0.08/0/0/0.12/0/0/0; NEW 1.15/0.05/0.08/0/0.07/1.55/0.1/0/0.08/0.15/0/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/0/0/0/22/0/0 → 0/5/12/0/0/0/5/37/0/5.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 13/15/30/35/5/8/0/10/5/0/0/0; no immunity.
**Basic ref** `tmb.monster.skill.han_suong_ho.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** `tmb.monster.skill.han_suong_ho.signature` source field; candidate uses species exact `tmb.monster.skill.han_suong_ho.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 65% HP, Băng Vực Hồ Ảnh, circle R3 range6, total 1.6 ATK, windup1.5s, last release offset0s, recovery0.5s; legal ordinary interrupt before release, no break gauge here; slow35%/4s p85%; fixed center, no freeze.
**Counterplay/AI/visual:** Tản trước vòng, Băng neutral. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.1` D1–5: 3/4/5/7/9; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R04; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r04.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Hồ Yêu Mị Sư · Thủ Lĩnh — `hunt_r05/c10/leader/ho_yeu_mi_su`
Map hunt_r05/c10 (logical only); R5.8 (Lv48) · yeu_thu · fixed metal. Origin ho_yeu_mi_su; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 30 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 7153/253/229 | 8012/268/240 | 9013/284/251 | 10158/299/265 | 11445/316/279 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.16/0.07/0/0/0.075/1.5/0.08/0/0/0.12/0/0/0; NEW 1.02/0/0.1/0/0.06/1.55/0.1/0.02/0.12/0.17/0/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 22/0/0/0/0/0/0/0/0/0 → 33/5/0/0/0/0/5/0/0/8.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 13/13/10/5/20/10/0/10/18/15/0/0; no immunity.
**Basic ref** `tmb.monster.skill.ho_yeu_mi_su.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** control_signature only; general signature absent, actual consumer HOLD; candidate uses species exact `tmb.monster.skill.ho_yeu_mi_su.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 50% HP, Mị Tâm Cấm Chú, single R6, total 1 ATK, windup1.4s, last release offset0s, recovery0.5s; legal ordinary interrupt before release, no break gauge here; silence1.5s p80%; only blocks new casts; no mind control.
**Counterplay/AI/visual:** Ngắt trước release, ranged outside reach; Hỏa khắc Kim. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.1` D1–5: 3/4/5/7/9; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R05; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r05.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Phù Văn Thạch Linh · Thủ Lĩnh — `hunt_r06/c10/leader/phu_van_thach_linh`
Map hunt_r06/c10 (logical only); R6.8 (Lv58) · linh_thu · fixed earth. Origin phu_van_thach_linh; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 30 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 11803/418/377 | 13219/443/396 | 14871/468/415 | 16760/493/438 | 18884/522/460 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.16/0.07/0/0/0.075/1.5/0.08/0/0/0.12/0/0/0; NEW 0.78/-0.1/-0.03/0/0.045/1.5/0.14/0/0.1/0.18/0.05/0/0.04.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/22/0/0/0/0/0 → 10/0/6/8/37/5/0/10/0/0.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 27/25/18/15/8/18/10/43/12/8/0/8; no immunity.
**Basic ref** `tmb.monster.skill.phu_van_thach_linh.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** control_signature only; general signature absent, actual consumer HOLD; candidate uses species exact `tmb.monster.skill.phu_van_thach_linh.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 65% HP, Phù Thạch Trấn Địa, circle R3 range5, total 1.6 ATK, windup1.5s, last release offset0s, recovery0.55s; legal ordinary interrupt before release, no break gauge here; root1s p80%; no silence or additional prison actor.
**Counterplay/AI/visual:** Mộc khắc Thổ, tránh vòng. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.1` D1–5: 3/4/5/7/9; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R06; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r06.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Ảnh Dực Ma Sát · Thủ Lĩnh — `hunt_r07/c10/leader/anh_duc_ma_sat`
Map hunt_r07/c10 (logical only); R7.2 (Lv62) · ma_toc · fixed wind. Origin anh_duc_ma_sat; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 30 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 13628/430/370 | 15264/456/388 | 17172/482/407 | 19352/508/429 | 21805/538/451 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.4/-0.14/0/0/0.03/1.7/0.02/0/0/0.03/0/0/0.04; NEW 1.32/-0.08/0.04/0/0.045/1.65/0.06/0.02/0.09/0.095/0/0/0.04.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/0/0/15/0/0/0 → 0/5/0/0/0/0/33/0/0/10.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 10/10/18/0/5/32/0/10/0/0/0/0; no immunity.
**Basic ref** `tmb.monster.skill.anh_duc_ma_sat.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** `tmb.monster.skill.anh_duc_ma_sat.signature` source field; candidate uses species exact `tmb.monster.skill.anh_duc_ma_sat.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 55% HP, Độc Phong Phệ Mạch, cone120 R5, total 1.1 ATK, windup1.5s, last release offset0s, recovery0.55s; legal ordinary interrupt before release, no break gauge here; poison total .8 ATK/5s p85%, 5×.16; no summon.
**Counterplay/AI/visual:** Đứng sườn, giải độc nếu có, Phong neutral. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Actor species khớp bảng vùng: `tmb.monster.material.r07.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.2` D1–5: 3/4/5/7/9; `r24.enhance.ward.2`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R07; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r07.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Hàn Dực Yêu Nga · Thủ Lĩnh — `hunt_r08/c10/leader/han_duc_yeu_nga`
Map hunt_r08/c10 (logical only); R8.9 (Lv79) · yeu_thu · fixed ice. Origin han_duc_yeu_nga; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 30 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 21878/1265/862 | 24503/1341/905 | 27566/1417/948 | 31066/1493/1000 | 35004/1581/1051 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.16/0.07/0/0/0.075/1.5/0.08/0/0/0.12/0/0/0; NEW 1.15/0.03/0.08/0/0.065/1.6/0.09/0.04/0.1/0.15/0/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/0/0/0/22/0/0 → 0/0/12/0/0/0/12/39/0/0.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 10/10/28/35/8/10/0/8/0/0/0/0; no immunity.
**Basic ref** `tmb.monster.skill.han_duc_yeu_nga.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** `tmb.monster.skill.han_duc_yeu_nga.signature` source field; candidate uses species exact `tmb.monster.skill.han_duc_yeu_nga.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 50% HP, Băng Vũ Phá Giáp, line7×1.4, total 1.7 ATK, windup1.6s, last release offset0s, recovery0.55s; legal ordinary interrupt before release, no break gauge here; shared shred22% DEF/4s p80%, same category strongest.
**Counterplay/AI/visual:** Né dải/áp sát, Băng neutral. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.2` D1–5: 3/4/5/7/9; `r24.enhance.ward.2`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R08; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r08.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Kim Vũ Ưng · Thủ Lĩnh — `hunt_r09/c10/leader/kim_vu_ung`
Map hunt_r09/c10 (logical only); R9.5 (Lv85) · yeu_thu · fixed metal. Origin kim_vu_ung; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 30 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 48520/1717/1551 | 54343/1820/1628 | 61136/1923/1706 | 68899/2026/1799 | 77633/2147/1892 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.16/0.14/0/0/0.09/1.5/0.02/0/0/0.03/0/0/0; NEW 1.24/0.1/0/0/0.09/1.6/0.06/0.06/0.035/0.09/0/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 15/0/0/0/0/0/0/0/0/0 → 31/0/0/0/0/5/18/0/0/0.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 10/10/16/0/0/5/0/9/0/0/0/0; no immunity.
**Basic ref** `tmb.monster.skill.kim_vu_ung.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** control_signature only; general signature absent, actual consumer HOLD; candidate uses species exact `tmb.monster.skill.kim_vu_ung.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 55% HP, Kim Vũ Thiên Trụ, 2 lines6×1.2 perpendicular, total 1.8 ATK, windup1.4s, last release offset0.8s, recovery0.6s; legal ordinary interrupt before release, no break gauge here; 2×.9 ATK, second +.8s, lock both lines at start, both warning1.4s and2.2s, no tracking or flight bypass.
**Counterplay/AI/visual:** Né từng dải, đứng ngoài giao điểm; Hỏa khắc Kim. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Actor species khớp bảng vùng: `tmb.monster.material.r09.essence` ×1 (10%); `tmb.monster.material.r09.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.2` D1–5: 3/4/5/7/9; `r24.enhance.ward.2`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R09; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r09.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Hắc Liên Ma Nữ · Thủ Lĩnh — `hunt_r10/c10/leader/hac_lien_ma_nu`
Map hunt_r10/c10 (logical only); R10.8 (Lv98) · ma_toc · fixed nether. Origin hac_lien_ma_nu; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 30 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 40568/3619/1373 | 45436/3836/1441 | 51116/4053/1510 | 57607/4270/1592 | 64909/4523/1675 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 0.92/0/0/0/0.06/1.6/0.08/0.04/0/0.12/0/0/0; NEW 1.05/0.02/0.12/0/0.075/1.65/0.1/0.05/0.12/0.17/0/0.025/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/0/0/0/0/0/22 → 0/5/0/0/5/0/5/8/0/37.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 13/17/12/12/16/22/0/15/10/18/0/0; no immunity.
**Basic ref** `tmb.monster.skill.hac_lien_ma_nu.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** `tmb.monster.skill.hac_lien_ma_nu.signature` source field; candidate uses species exact `tmb.monster.skill.hac_lien_ma_nu.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 45% HP, Hắc Liên Bạo Ấn, circle R2 range6, total 1.65 ATK, windup1.5s, last release offset0s, recovery0.55s; legal ordinary interrupt before release, no break gauge here; Chọn target cô lập legal, visual mark3s, lock ground center at start (not following target), no bonus mark damage.
**Counterplay/AI/visual:** Tách đội/rời tâm; Âm neutral. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.2` D1–5: 4/5/6/8/10; `r24.enhance.ward.2`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R10; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r10.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Băng Phách Lộc · Thủ Lĩnh — `hunt_r12/c10/leader/bang_phach_loc`
Map hunt_r12/c10 (logical only); R12.7 (Lv117) · yeu_thu · fixed ice. Origin bang_phach_loc; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 45 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 201055/7744/5684 | 225182/8209/5968 | 253330/8674/6252 | 285499/9138/6593 | 321689/9680/6934 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 0.92/0.07/0/0/0.075/1.6/0.08/0/0/0.12/0/0/0; NEW 1.1/0.03/0.12/0/0.045/1.6/0.11/0/0.06/0.17/0/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/0/0/0/22/0/0 → 0/10/15/0/0/0/8/38/0/0.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 13/20/30/38/12/8/0/11/8/0/0/0; no immunity.
**Basic ref** `tmb.monster.skill.bang_phach_loc.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** `tmb.monster.skill.bang_phach_loc.signature` source field; candidate uses species exact `tmb.monster.skill.bang_phach_loc.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 60% HP, Băng Linh Hộ Quần, ally circle R4/self, total 0 ATK, windup1.6s, last release offset0s, recovery0.6s; legal ordinary interrupt before release, no break gauge here; Heal each existing ally excluding self min(8% ally Hmax,missingHP); total≤24% caster Hmax, pro-rata if exceeded; self shield15% Hmax/4s, no revive.
**Counterplay/AI/visual:** Ngắt heal, hạ lộc trước; Băng neutral. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.2` D1–5: 4/5/6/8/10; `r24.enhance.ward.2`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R12; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r12.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Hắc Vũ Yêu Tướng · Thủ Lĩnh — `hunt_r13/c10/leader/hac_vu_yeu_tuong`
Map hunt_r13/c10 (logical only); R13.9 (Lv129) · yeu_thu · fixed nether. Origin hac_vu_yeu_tuong; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 45 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 333421/13753/9691 | 373432/14578/10176 | 420111/15403/10660 | 473458/16228/11242 | 533474/17191/11823 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.28/-0.14/0/0/0.03/1.6/0.02/0/0/0.03/0/0/0; NEW 1.22/-0.06/0/0/0.06/1.65/0.07/0.04/0.05/0.095/0.01/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/0/0/0/0/0/15 → 0/0/0/0/0/0/18/0/0/31.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 15/13/18/5/5/10/0/15/5/0/0/0; no immunity.
**Basic ref** `tmb.monster.skill.hac_vu_yeu_tuong.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** control_signature only; general signature absent, actual consumer HOLD; candidate uses species exact `tmb.monster.skill.hac_vu_yeu_tuong.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 55% HP, Hắc Vũ Phá Trận, line7×1.8, total 1.85 ATK, windup1.5s, last release offset0s, recovery0.6s; legal ordinary interrupt before release, no break gauge here; stun .5s p80%; path legal; no teleport.
**Counterplay/AI/visual:** Né dải, Âm neutral. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Actor species khớp bảng vùng: `tmb.monster.material.r13.essence` ×1 (15%); `tmb.monster.material.r13.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.3` D1–5: 4/5/6/8/10; `r24.enhance.ward.3`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R13; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r13.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Bạch Cốt Yêu Nhân · Thủ Lĩnh — `hunt_r14/c10/leader/bach_cot_yeu_nhan`
Map hunt_r14/c10 (logical only); R14.2 (Lv132) · yeu_thu · fixed earth. Origin bach_cot_yeu_nhan; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 45 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 251823/22463/8520 | 282042/23811/8946 | 317298/25159/9372 | 357589/26506/9884 | 402918/28079/10395 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.4/-0.07/0/0/0.045/1.7/0.02/0.04/0/0.03/0/0/0; NEW 1.28/0.05/0/0/0.075/1.7/0.07/0.05/0.06/0.095/0/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/15/0/0/0/0/0 → 8/0/0/0/27/0/5/10/0/15.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 13/15/12/10/8/22/0/17/5/0/5/0; no immunity.
**Basic ref** `tmb.monster.skill.bach_cot_yeu_nhan.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** `tmb.monster.skill.bach_cot_yeu_nhan.signature` source field; candidate uses species exact `tmb.monster.skill.bach_cot_yeu_nhan.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 45% HP, Bạch Cốt Phá Mạch, single R6, total 1.65 ATK, windup1.4s, last release offset0s, recovery0.55s; legal ordinary interrupt before release, no break gauge here; shared shred25%/4s p80%; protect target, not multiply mark.
**Counterplay/AI/visual:** Mộc khắc Thổ, bảo hộ mục tiêu. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Actor species khớp bảng vùng: `tmb.monster.material.r14.essence` ×1 (15%); `tmb.monster.material.r14.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.3` D1–5: 4/5/6/8/10; `r24.enhance.ward.3`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R14; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r14.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Hắc Phong Cùng Kỳ · Thủ Lĩnh — `hunt_r16/c10/leader/hac_phong_cung_ky`
Map hunt_r16/c10 (logical only); R16.8 (Lv158) · yeu_thu · fixed wind. Origin hac_phong_cung_ky; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 45 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 1454145/67977/45958 | 1628642/72056/48256 | 1832222/76135/50554 | 2064886/80213/53311 | 2326632/84972/56069 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 0.92/0/0/0/0.06/1.6/0.08/0/0/0.12/0/0/0; NEW 1.28/0.08/0/0/0.085/1.7/0.1/0.05/0.07/0.14/0/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/0/0/22/0/0/0 → 0/0/0/0/0/0/40/0/0/14.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 15/13/24/5/5/12/0/15/8/0/0/0; no immunity.
**Basic ref** `tmb.monster.skill.hac_phong_cung_ky.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** control_signature only; general signature absent, actual consumer HOLD; candidate uses species exact `tmb.monster.skill.hac_phong_cung_ky.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 55% HP, Cuồng Phong Liên Tập, 2 lines6×1.6, total 2 ATK, windup1.3s, last release offset1.1s, recovery0.65s; legal ordinary interrupt before release, no break gauge here; 2×1 ATK, both direction locks at start, second +1.1s, warning1.3/2.4s; actual path each; skip blocked.
**Counterplay/AI/visual:** Né dải, no flight wall-pass. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.3` D1–5: 5/6/7/9/11; `r24.enhance.ward.3`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R16; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r16.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Bích Lân Yêu Cơ · Thủ Lĩnh — `hunt_r17/c10/leader/bich_lan_yeu_co`
Map hunt_r17/c10 (logical only); R17.8 (Lv168) · yeu_thu · fixed metal. Origin bich_lan_yeu_co; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 45 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 2912778/103091/93096 | 3262311/109276/97751 | 3670100/115461/102406 | 4136144/121647/107991 | 4660444/128863/113577 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 0.92/0.07/0/0/0.075/1.6/0.08/0/0/0.12/0/0/0; NEW 1.08/0.03/0.1/0/0.065/1.6/0.1/0.04/0.12/0.16/0/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 22/0/0/0/0/0/0/0/0/0 → 37/0/12/0/0/5/5/0/0/0.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 15/15/15/8/20/12/0/13/12/5/0/0; no immunity.
**Basic ref** `tmb.monster.skill.bich_lan_yeu_co.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** control_signature only; general signature absent, actual consumer HOLD; candidate uses species exact `tmb.monster.skill.bich_lan_yeu_co.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 60% HP, Kim Lân Cấm Thuật, circle R2.8 range6, total 1.1 ATK, windup1.6s, last release offset0s, recovery0.55s; legal ordinary interrupt before release, no break gauge here; silence1.2s p80%, positive loss contact, no forced cancel already released.
**Counterplay/AI/visual:** Hỏa khắc Kim, tản/ngắt. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.3` D1–5: 5/6/7/9/11; `r24.enhance.ward.3`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R17; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r17.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Huyền Uyên Ma Quân · Thủ Lĩnh — `hunt_r18/c10/leader/huyen_uyen_ma_quan`
Map hunt_r18/c10 (logical only); R18.9 (Lv179) · ma_toc · fixed nether. Origin huyen_uyen_ma_quan; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 45 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 4950266/175202/158217 | 5544297/185714/166128 | 6237335/196227/174038 | 7029377/206739/183531 | 7920425/219003/193024 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.04/0.14/0/0/0.09/1.7/0.02/0/0/0.03/0/0/0; NEW 1.06/0.1/0.06/0/0.08/1.7/0.08/0.04/0.08/0.11/0.025/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/0/0/0/0/0/15 → 5/0/0/0/10/0/0/0/0/33.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 20/17/15/8/12/18/0/25/10/5/0/8; no immunity.
**Basic ref** `tmb.monster.skill.huyen_uyen_ma_quan.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** control_signature only; general signature absent, actual consumer HOLD; candidate uses species exact `tmb.monster.skill.huyen_uyen_ma_quan.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 50% HP, Huyền Uyên Hám Địa, circle R3.2 range5, total 1.9 ATK, windup1.7s, last release offset0s, recovery0.6s; legal ordinary interrupt before release, no break gauge here; push1.2 cells p85%, legal displacement, no wall damage.
**Counterplay/AI/visual:** Rời vòng, Âm neutral. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Actor species khớp bảng vùng: `dai_la_kim_cot` ×1 (15%); `tmb.monster.material.r18.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.3` D1–5: 5/6/7/9/11; `r24.enhance.ward.3`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R18; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `dai_la_kim_cot` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Bất Tử Huyết Ma · Thủ Lĩnh — `hunt_r19/c10/leader/bat_tu_huyet_ma`
Map hunt_r19/c10 (logical only); R19.2 (Lv182) · ma_toc · fixed nether. Origin bat_tu_huyet_ma; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 45 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 4783974/175281/179382 | 5358051/185798/188351 | 6027807/196315/197320 | 6793243/206832/208083 | 7654358/219102/218846 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.16/-0.14/0/0/0.03/1.5/0.02/0/0/0.03/0/0/0.04; NEW 1.12/-0.08/0.04/0/0.055/1.55/0.08/0.02/0.07/0.11/0/0.06/0.04.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/0/0/0/0/0/15 → 0/0/0/12/0/0/0/0/0/34.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 17/15/12/5/8/25/12/17/5/0/0/5; no immunity.
**Basic ref** `tmb.monster.skill.bat_tu_huyet_ma.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** `tmb.monster.skill.bat_tu_huyet_ma.signature` source field; candidate uses species exact `tmb.monster.skill.bat_tu_huyet_ma.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 40% HP, Huyết Mạch Hồi Sinh, self, total 0 ATK, windup2s, last release offset0s, recovery0.6s; legal ordinary interrupt before release, no break gauge here; heal min(12% Hmax,missingHP), once consumed on start, interrupt cancels, no revival.
**Counterplay/AI/visual:** Giữ ngắt hợp lệ; no need special element. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Actor species khớp bảng vùng: `tmb.monster.material.r19.essence` ×1 (15%); `tmb.monster.material.r19.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.4` D1–5: 5/6/7/9/11; `r24.enhance.ward.4`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R19; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r19.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Vạn Kiếm Cơ Vệ · Thủ Lĩnh — `hunt_r21/c10/leader/van_kiem_co_ve`
Map hunt_r21/c10 (logical only); R21.8 (Lv208) · linh_thu · fixed metal. Origin van_kiem_co_ve; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 60 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 21589526/764107/690028 | 24180269/809954/724530 | 27202803/855800/759031 | 30657127/901647/800433 | 34543242/955134/841835 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 0.92/0.07/0/0/0.075/1.6/0.08/0/0/0.12/0/0/0; NEW 0.96/-0.03/0.08/0/0.065/1.65/0.12/0.08/0.08/0.17/0.03/0/0.04.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 22/0/0/0/0/0/0/0/0/0 → 41/0/0/0/12/8/5/0/0/0.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 20/17/14/12/8/22/5/33/10/5/0/8; no immunity.
**Basic ref** `tmb.monster.skill.van_kiem_co_ve.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** control_signature only; general signature absent, actual consumer HOLD; candidate uses species exact `tmb.monster.skill.van_kiem_co_ve.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 65% HP, Thất Tinh Kiếm Trận, 3 lines7×1.1, total 2.1 ATK, windup1.2s, last release offset1.4s, recovery0.65s; legal ordinary interrupt before release, no break gauge here; 3×.7, +.7/+1.4s; all three lines lock at start, warning1.2/1.9/2.6s; no sword actor.
**Counterplay/AI/visual:** Hỏa khắc Kim, đọc dải rồi né. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.4` D1–5: 5/6/7/9/11; `r24.enhance.ward.4`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R21; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r21.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Hắc Nhật Ma Vương · Thủ Lĩnh — `hunt_r22/c10/leader/hac_nhat_ma_vuong`
Map hunt_r22/c10 (logical only); R22.8 (Lv218) · ma_toc · fixed fire. Origin hac_nhat_ma_vuong; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 60 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 16519281/1473548/558923 | 18501594/1561961/586869 | 20814294/1650374/614815 | 23457379/1738787/648351 | 26430849/1841936/681886 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.4/0/0/0/0.06/1.7/0.08/0.04/0/0.12/0/0/0; NEW 1.1/0.04/0.1/0/0.08/1.7/0.09/0.05/0.1/0.16/0/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/22/0/0/0/0/0/0 → 0/0/0/40/0/0/5/0/5/15.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 13/15/12/0/12/12/25/13/8/5/0/0; no immunity.
**Basic ref** `tmb.monster.skill.hac_nhat_ma_vuong.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** `tmb.monster.skill.hac_nhat_ma_vuong.signature` source field; candidate uses species exact `tmb.monster.skill.hac_nhat_ma_vuong.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 50% HP, Hắc Nhật Thiêu Thiên, circle R3.4 range7, total 1.5 ATK, windup1.7s, last release offset0s, recovery0.6s; legal ordinary interrupt before release, no break gauge here; burn total .7 ATK/5s p80%, 5×.14.
**Counterplay/AI/visual:** Thủy khắc Hỏa, rời vòng. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.4` D1–5: 6/7/8/10/12; `r24.enhance.ward.4`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R22; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r22.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Thái Dương Kim Ô · Thủ Lĩnh — `hunt_r23/c10/leader/thai_duong_kim_o`
Map hunt_r23/c10 (logical only); R23.10 (Lv230) · linh_thu · fixed metal. Origin thai_duong_kim_o; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 60 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 44516581/2251111/1623397 | 49858570/2386178/1704567 | 56090892/2521245/1785736 | 63213545/2656311/1883140 | 71226529/2813889/1980544 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 0.92/0/0/0/0.06/1.6/0.08/0/0/0.12/0/0/0; NEW 1.18/0.05/0.08/0/0.07/1.65/0.1/0.06/0.1/0.15/0/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 22/0/0/0/0/0/0/0/0/0 → 39/0/0/16/0/0/10/0/12/0.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 11/10/22/0/10/5/18/10/0/0/0/0; no immunity.
**Basic ref** `tmb.monster.skill.thai_duong_kim_o.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** `tmb.monster.skill.thai_duong_kim_o.signature` source field; candidate uses species exact `tmb.monster.skill.thai_duong_kim_o.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 55% HP, Nhật Mang Phân Không, line8×2, total 1.9 ATK, windup1.6s, last release offset0s, recovery0.6s; legal ordinary interrupt before release, no break gauge here; private pen25%, max native pen (not additive).
**Counterplay/AI/visual:** Hỏa khắc Kim, né dải. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.4` D1–5: 6/7/8/10/12; `r24.enhance.ward.4`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R23; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r23.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Hỗn Độn Hung Thú · Thủ Lĩnh — `hunt_r24/c10/leader/hon_don_hung_thu`
Map hunt_r24/c10 (logical only); R24.10 (Lv240) · yeu_thu · fixed yang. Origin hon_don_hung_thu; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 60 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 102889106/3641503/3288465 | 115235798/3859994/3452889 | 129640273/4078484/3617312 | 146102530/4296974/3814620 | 164622569/4551879/4011928 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.4/-0.07/0/0/0.045/1.7/0.02/0/0/0.03/0/0/0; NEW 1.05/-0.05/0/0/0.055/1.65/0.1/0.02/0.05/0.13/0.04/0/0.02.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/0/0/0/0/15/0 → 5/0/0/10/10/0/0/0/35/8.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 23/17/15/10/10/18/8/37/12/8/0/8; no immunity.
**Basic ref** `tmb.monster.skill.hon_don_hung_thu.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** control_signature only; general signature absent, actual consumer HOLD; candidate uses species exact `tmb.monster.skill.hon_don_hung_thu.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 45% HP, Hỗn Độn Phá Sơn, cone150 R5, total 2 ATK, windup1.7s, last release offset0s, recovery0.65s; legal ordinary interrupt before release, no break gauge here; push1.5 cells p80%; no extra packets from legs/wings.
**Counterplay/AI/visual:** Đánh sườn, Dương neutral. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Actor species khớp bảng vùng: `tmb.monster.material.r24.essence` ×1 (15%); `tmb.monster.material.r24.bone` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.4` D1–5: 6/7/8/10/12; `r24.enhance.ward.4`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R24; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r24.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Vạn Cốt Huyết Hổ · Thủ Lĩnh — `hunt_r25/c10/leader/van_cot_huyet_ho`
Map hunt_r25/c10 (logical only); R25.9 (Lv249) · yeu_thu · fixed earth. Origin van_cot_huyet_ho; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 60 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 76432874/6817945/2586075 | 85604819/7227022/2715378 | 96305422/7636098/2844682 | 108534682/8045175/2999847 | 122292599/8522431/3155011 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.16/0/0/0/0.06/1.5/0.08/0.04/0/0.12/0/0/0; NEW 1.24/0.06/0/0/0.085/1.7/0.095/0.055/0.075/0.15/0/0.025/0.02.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/22/0/0/0/0/0 → 8/0/0/6/35/0/0/0/0/14.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 17/13/16/5/5/20/8/19/5/5/0/0; no immunity.
**Basic ref** `tmb.monster.skill.van_cot_huyet_ho.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** `tmb.monster.skill.van_cot_huyet_ho.signature` source field; candidate uses species exact `tmb.monster.skill.van_cot_huyet_ho.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 55% HP, Huyết Hổ Bách Liệp, single R6, total 1.8 ATK, windup1.5s, last release offset0s, recovery0.6s; legal ordinary interrupt before release, no break gauge here; visual mark4s, same target legal, heal25% actual HP loss ≤missingHP, root excludes ordinary LS.
**Counterplay/AI/visual:** Mộc khắc Thổ, bảo hộ target/antiheal. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.5` D1–5: 6/7/8/10/12; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R25; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r25.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Hư Không Yêu Liên · Thủ Lĩnh — `hunt_r26/c10/leader/hu_khong_yeu_lien`
Map hunt_r26/c10 (logical only); R26.4 (Lv254) · yeu_thuc · fixed wood. Origin hu_khong_yeu_lien; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 60 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 124055640/10081987/3680772 | 138942317/10686906/3864810 | 156310107/11291826/4048849 | 176159009/11896745/4269695 | 198489024/12602484/4490542 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 0.8/0/0/0/0.06/1.5/0.02/0/0/0.03/0/0/0; NEW 0.82/-0.07/0.13/0/0.045/1.6/0.08/0/0.12/0.12/0/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/15/0/0/0/0/0/0/0/0 → 0/37/13/0/5/0/0/0/0/8.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 15/27/15/8/10/15/0/25/5/5/0/0; no immunity.
**Basic ref** `tmb.monster.skill.hu_khong_yeu_lien.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** control_signature only; general signature absent, actual consumer HOLD; candidate uses species exact `tmb.monster.skill.hu_khong_yeu_lien.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 60% HP, Liên Đài Cấm Mạch, circle R3.5 range7, total 1.3 ATK, windup1.7s, last release offset0s, recovery0.65s; legal ordinary interrupt before release, no break gauge here; root1.4s p80%, not stun/silence.
**Counterplay/AI/visual:** Kim khắc Mộc, tản/thoát vòng. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Actor species khớp bảng vùng: `tmb.monster.material.r26.essence` ×1 (35%). Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.5` D1–5: 6/7/8/10/12; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R26; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r26.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Thái Cổ Cơ Hoàng · Thủ Lĩnh — `hunt_r27/c10/leader/thai_co_co_hoang`
Map hunt_r27/c10 (logical only); R27.10 (Lv270) · linh_thu · fixed earth. Origin thai_co_co_hoang; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 60 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 408921284/17797600/10098811 | 457991838/18865456/10603752 | 515240818/19933312/11108692 | 580668223/21001168/11714621 | 654274055/22247000/12320550 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.4/0/0/0/0.06/1.7/0.08/0/0/0.12/0/0/0; NEW 0.82/-0.08/0.06/0/0.055/1.65/0.14/0.04/0.1/0.18/0.05/0/0.04.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/22/0/0/0/0/0 → 15/0/0/6/41/5/0/0/0/0.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 29/23/18/10/10/25/8/43/12/8/0/10; no immunity.
**Basic ref** `tmb.monster.skill.thai_co_co_hoang.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** control_signature only; general signature absent, actual consumer HOLD; candidate uses species exact `tmb.monster.skill.thai_co_co_hoang.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 50% HP, Cơ Hoàng Quang Pháo, line8×2, total 2 ATK, windup1.8s, last release offset0s, recovery0.7s; legal ordinary interrupt before release, no break gauge here; shared shred20%/4s p80%, no extra splash.
**Counterplay/AI/visual:** Mộc khắc Thổ, né dải. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.5` D1–5: 6/7/8/10/12; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R27; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r27.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Hỗn Độn Cổ Thụ · Thủ Lĩnh — `hunt_r28/c10/leader/hon_don_co_thu`
Map hunt_r28/c10 (logical only); R28.7 (Lv277) · yeu_thuc · fixed wood. Origin hon_don_co_thu; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 60 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 369059235/29993400/10950109 | 413346343/31793004/11497615 | 465014636/33592608/12045120 | 524064113/35392212/12702127 | 590494776/37491750/13359133 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 0.92/0.07/0/0/0.075/1.6/0.08/0/0/0.12/0/0/0; NEW 0.72/-0.1/0.06/0/0.045/1.6/0.14/0/0.1/0.19/0.04/0/0.04.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/22/0/0/0/0/0/0/0/0 → 0/43/12/0/15/0/0/0/0/8.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 27/30/20/12/10/22/0/45/12/8/0/10; no immunity.
**Basic ref** `tmb.monster.skill.hon_don_co_thu.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** `tmb.monster.skill.hon_don_co_thu.signature` source field; candidate uses species exact `tmb.monster.skill.hon_don_co_thu.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 45% HP, Cổ Thụ Sinh Mệnh, self + circle R3 self, total 0 ATK, windup2.2s, last release offset0s, recovery0.65s; legal ordinary interrupt before release, no break gauge here; heal min(10% Hmax,missingHP), once consumed on start; after release slow25%/3s p80% on legal pulse contact (no damage), no revive.
**Counterplay/AI/visual:** Kim khắc Mộc, ngắt/rời vùng. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.5` D1–5: 7/8/9/11/13; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R28; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r28.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

### Hỗn Độn Yêu Thánh · Thủ Lĩnh — `hunt_r29/c10/leader/hon_don_yeu_thanh`
Map hunt_r29/c10 (logical only); R29.8 (Lv288) · yeu_thu · fixed metal. Origin hon_don_yeu_thanh; morphology/ecology and base skill/AI from [MMD/MIV02](TMB_PVE_MONSTER_INDIVIDUAL_VARIATION_MIV02.md), no rank/name/affinity random. Source cooldown 60 sim ticks, eligible roll once, replaces actor0.
| Source HP/ATK/DEF integer | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| fixed | 1186081859/41978410/37908670 | 1328411682/44497115/39804103 | 1494463143/47015819/41699537 | 1684236240/49534524/43974057 | 1897730975/52473013/46248577 |
**13 secondary raw in order** move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: SOURCE 1.4/0.07/0/0/0.075/1.7/0.08/0/0/0.12/0/0/0; NEW 1.05/0.04/0/0/0.075/1.65/0.115/0.075/0.08/0.17/0.035/0/0.
**10 elemental source/new (%):** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 22/0/0/0/0/0/0/0/0/0 → 41/0/0/0/10/5/0/0/0/8.
**12 typed NEW pp:** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 22/17/16/8/10/10/5/30/12/5/0/10; no immunity.
**Basic ref** `tmb.monster.skill.hon_don_yeu_thanh.basic`, base behavior/timing/skill from species MMD (NOT double tier/elite trait). **Signature ref:** control_signature only; general signature absent, actual consumer HOLD; candidate uses species exact `tmb.monster.skill.hon_don_yeu_thanh.signature` subject to consumer.
**Old source phase:** 45% attack_speed 12%/6s, source warning1.5s.
**NEW phase once:** 40% HP, Kim Luân Phá Giới, circle R4 self, total 2.1 ATK, windup1.8s, last release offset0s, recovery0.65s; legal ordinary interrupt before release, no break gauge here; private pen25% max own category, no multiple luan hits.
**Counterplay/AI/visual:** Hỏa khắc Kim, giữ ngoài vòng. Use actual legal path/shape and utility, no forced manual. No ordinary elite phase stacking.
**Rewards SOURCE:** blueprint 6% conditional actual claim/forge; gear25%, existing enhancement and material source by region; no independent new drop or kill reward for phase. Không có material row riêng khớp species; không suy diễn guaranteed drop. Các escort thắng hợp lệ vẫn theo bảng vùng. `r24.enhance.crystal.5` D1–5: 7/8/9/11/13; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R29; thử blueprint 6% nếu exact local_id/receipt/forge active; chase ingredient `tmb.monster.material.r29.essence` là yêu cầu rare route, không bảo đảm rơi.  
**Gate:** fixed exact ID, actual route/admission/receipt and full phase/typed/path/visual/Save validation later.

## 4. Nine named bosses — exact ranked source and all 38 skill refs

### Thiết Giáp Sơn Viên — `tmb.boss.thiet_giap_son_vien`
**Identity:** thu_linh · R1.5 (Lv5) · thanh_truc_lam. Technical origin nham_giap_thu, actual source actor affinity earth; proposed defending affinity earth fixed (not inferred from technical origin). Hộ giáp đá, sơn viên cao2.05 radius.65, trấn khe đá; không đồng nhất dị thú nguyên bản. R1 dạy đọc quạt/khiên. Source tier/rank/level unchanged, no random.
**Phase/AI:** thresholds 70%/35%; 70% mở khiên và xuyên giáp;35% hai vòng; giữ chính diện, chỉ dùng khiên khi dự báo loss. Source theme/counter=—/—, source gauge=—, source window=—s; metadata not adopted. Break only active_02, ultimate 100 points/3s, stagger2s optional, no mandatory counter element. 
**Lifecycle SOURCE:** win cooldown 30 sim ticks; retry after failed attempt1 tick or retreat8, recovery 0.2% Hmax/sim SECOND after20s, existing life/phase/difficulty/seed; no duplicate actor/receipt. Ranked 1–30 eligible; legacy admission separate.
| Integer reference HP/ATK/DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked formula | 521/25/33 | 695/30/38 | 973/36/42 | 1355/42/48 | 1877/50/55 |
| Historical D16 candidate, HOLD | 855/30/27 | 958/32/28 | 1078/33/29 | 1215/35/31 | 1369/37/33 |
**13 secondary:** proposed move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: 0.9/-0.04/0/0/0.05/1.55/0.1/0.02/0.05/0.13/0.04/0/0.03. Historical D16 (not native): 0.9/0/0/0/0.05/1.5/0.12/0/0.05/0.18/0/0/0. Native ranked origin core extras not replaced by D16. 
**10 elemental NEW %** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 8/0/5/0/30/0/0/8/0/0. Historical candidate 0/0/0/0/20/0/0/0/0/0; actual source origin differs, no change.
**12 typed NEW pp** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 20/15/15/10/10/12/0/30/12/5/0/8; no immunity; duration/pressure contract above.
**Basic:** reach/base interval/windup/recovery/ratio/packet element 2.4/2.4/.55/.55/1/physical; actual legal one contact. 
**All skill refs exact** (source fields preserved below for comparison, NEW candidate all OPEN). Target geometry/facing locked at windup; release offsets in seconds from first release, recovery .55s default; final phase .7s, divine_1 .4s. All packet elements explicit. For all non-Thái-Sơ skills use source skill element (verify named identity not origin). 
| Exact source skill suffix/name | Source ratio/shape/windup/CD | NEW name / min phase | NEW geometry | ATK total / elements | Windup/CD/recovery | Release offsets and effect |
|---|---|---|---|---|---|---|
| `rock_slam` Nham Chấn | 1.25/circle/0.8/7 | Nham Chấn / P1 | vòng R2.6 quanh boss | 1.25 earth (1.25) | 1.2/8/0.55s | offsets 0s; single release; đẩy .6 ô 80% |
| `stone_breaker` Phá Sơn Kích | 1.8/single_target/1.1/12 | Phá Sơn Kích / P2 | đơn tầm3.6 | 1.8 earth (1.8) | 1.25/12/0.55s | offsets 0s; single release; pen20% |
| `active_01` Hoành Sơn Chưởng | 1.85/single_target/1.8/11 | Hoành Sơn Chưởng / P1 | quạt100° R4.8 | 1.6 earth (1.6) | 1.4/11/0.55s | offsets 0s; single release; khóa hướng |
| `active_02` Liệt Địa Chấn | 0.05/circle/2/16 | Liệt Địa Chấn / P2 | bản thân | 0 earth (0) | 3/17/0.55s | offsets 0s; single release; khiên22% HP/4s; phá thế; BREAK eligible |
| `active_03` Phi Thạch Truy Sát | 1.45/single_target/1.7/13 | Phi Thạch Truy Sát / P1 | đơn projectile tầm8 | 1.3 earth (1.3) | 1.5/13/0.55s | offsets 0s; single release; mark riêng+12%/4s 80% |
| `ultimate` Sơn Băng Liệt Địa | 1.25/circle/3/38 | Sơn Băng Liệt Địa / P3 | 2 vòng R3.2, tâm khóa riêng | 1.7 earth (0.85+0.85) | 3/38/0.7s | offsets 0,1.2s; both centers locked at start; lượt2 sau1.2s báo riêng1.2s; phá thế; BREAK eligible |
**Counterplay:** earth affinity fixed; CF02 base cycle only, extension elements neutral. Evade/guard alternative to break; no guaranteed win or compulsory build. 
**Rewards SOURCE:** Thắng vùng legacy: `linh_moc` ×3 cơ sở, `thanh_thiet` ×1 cơ sở, `thanh_linh_thao` ×1 cơ sở; rare `linh_tuy`; Linh Tủy thêm mỗi 4 thắng hợp lệ. `r24.enhance.crystal.1` D1–5: 2/3/4/6/8; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R01. Blueprint 10% tại R01 (forge active, scale version, actual claim); chase material `yeu_dan` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `thanh_thiet` ×1 (100%); `tinh_lang_bi` ×1 (25%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). No extra origin, phase or summon receipt. 
**Acceptance:** actual cast/element/resistance/geometry/AI/replay/phase and source reward; no code or visual evidence.

### Xích Viêm Lang Vương — `tmb.boss.xich_viem_lang_vuong`
**Identity:** dai_yeu · R1.7 (Lv7) · bach_thach_khe. Technical origin hac_lang_vuong, actual source actor affinity nether; proposed defending affinity fire fixed (not inferred from technical origin). Sói đỏ bờm lửa dài2.2 radius.60; thủ lĩnh đàn, chỉ ally sói hiện hữu, no summon. Source tier/rank/level unchanged, no random.
**Phase/AI:** thresholds 70%/35%; 70% ưu tiên kẻ có dấu + hú bầy hợp lệ;35% ba dải khác hướng. Nếu không sói ally bỏ buff, không ép spawn. Source theme/counter=—/—, source gauge=—, source window=—s; metadata not adopted. Break only ultimate 100 points/3s, stagger2s optional, no mandatory counter element. 
**Lifecycle SOURCE:** win cooldown 60 sim ticks; retry after failed attempt1 tick or retreat8, recovery 0.15% Hmax/sim SECOND after20s, existing life/phase/difficulty/seed; no duplicate actor/receipt. Ranked 1–30 eligible; legacy admission separate.
| Integer reference HP/ATK/DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked formula | 489/34/24 | 652/41/27 | 913/48/30 | 1272/57/34 | 1761/68/39 |
| Historical D16 candidate, HOLD | 1588/34/25 | 1779/36/26 | 2001/38/27 | 2255/40/29 | 2541/42/30 |
**13 secondary:** proposed move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: 1.18/0.04/0/0/0.075/1.65/0.08/0.04/0.06/0.12/0/0/0. Historical D16 (not native): 0.9/0/0/0/0.05/1.5/0.12/0/0.05/0.18/0/0/0. Native ranked origin core extras not replaced by D16. 
**10 elemental NEW %** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/5/0/33/5/0/8/0/0/8. Historical candidate 0/0/0/20/0/0/0/0/0/0; actual source origin differs, no change.
**12 typed NEW pp** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 12/10/15/0/8/10/24/12/8/5/0/0; no immunity; duration/pressure contract above.
**Basic:** reach/base interval/windup/recovery/ratio/packet element 2.1/2/.4/.45/1.05/physical; actual legal one contact. 
**All skill refs exact** (source fields preserved below for comparison, NEW candidate all OPEN). Target geometry/facing locked at windup; release offsets in seconds from first release, recovery .55s default; final phase .7s, divine_1 .4s. All packet elements explicit. For all non-Thái-Sơ skills use source skill element (verify named identity not origin). 
| Exact source skill suffix/name | Source ratio/shape/windup/CD | NEW name / min phase | NEW geometry | ATK total / elements | Windup/CD/recovery | Release offsets and effect |
|---|---|---|---|---|---|---|
| `active_01` Hỏa Lang Đột | 1.75/single_target/1.9/12 | Hỏa Lang Đột / P1 | dải7×1.4 | 1.65 fire (1.65) | 1.3/12/0.55s | offsets 0s; single release; bỏng .4 ATK/3s 80% |
| `active_02` Lang Nha Xé | 0.85/single_target/1/11 | Lang Nha Xé / P1 | đơn tầm3.8 | 1.2 fire (1.2) | 1/11/0.55s | offsets 0s; single release; mark riêng+15%/4s 85% |
| `active_03` Lang Vương Khiếu | 0.05/circle/1.5/20 | Lang Vương Khiếu / P2 | vòng R5 đồng loại hiện hữu | 0 fire (0) | 1.4/20/0.55s | offsets 0s; single release; ATK+20%/5s; không ally bỏ cast |
| `ultimate` Liệt Hỏa Lang Nguyên | 0.7/circle/2.7/36 | Liệt Hỏa Lang Nguyên / P3 | 3 dải6×1.2 khác hướng | 1.95 fire (0.65+0.65+0.65) | 3/36/0.7s | offsets 0,0.8,1.6s; all directions locked at start; cách .8s, báo từng dải ≥1.2s, không khóa CC; BREAK eligible |
**Counterplay:** fire affinity fixed; CF02 base cycle only, extension elements neutral. Ally buff targets only actual existing eligible wolf; no ally skip. Evade/guard alternative to break; no guaranteed win or compulsory build. 
**Rewards SOURCE:** Thắng vùng legacy: `thanh_thiet` ×2 cơ sở, `tinh_lang_bi` ×2 cơ sở, `tu_van_thao` ×2 cơ sở; rare `huyen_thiet`. `r24.enhance.crystal.1` D1–5: 2/3/4/6/8; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 60%; Q3 55/Q4 30/Q5 13/Q6 2; set 35%, pool R01. Blueprint 10% tại R01 (forge active, scale version, actual claim); chase material `yeu_dan` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `tinh_lang_bi` ×2 (100%); `yeu_dan` ×1 (35%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). No extra origin, phase or summon receipt. 
**Acceptance:** actual cast/element/resistance/geometry/AI/replay/phase and source reward; no code or visual evidence.

### Bách Độc Chu Hậu — `tmb.boss.bach_doc_chu_hau`
**Identity:** yeu_vuong · R1.9 (Lv9) · hac_phong_coc. Technical origin u_hon, actual source actor affinity nether; proposed defending affinity nether fixed (not inferred from technical origin). Chu hậu tám chân, thân1.9 radius.68, tơ và độc, không tạo nhện con. Source tier/rank/level unchanged, no random.
**Phase/AI:** thresholds 70%/35%; 70% độc vực,35% độc triều; chọn tâm chặn đường, không khóa toàn sân. Source theme/counter=—/—, source gauge=—, source window=—s; metadata not adopted. Break only ultimate 100 points/3s, stagger2s optional, no mandatory counter element. 
**Lifecycle SOURCE:** win cooldown 120 sim ticks; retry after failed attempt1 tick or retreat8, recovery 0.1% Hmax/sim SECOND after20s, existing life/phase/difficulty/seed; no duplicate actor/receipt. Ranked 1–30 eligible; legacy admission separate.
| Integer reference HP/ATK/DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked formula | 316/36/15 | 421/44/17 | 590/51/19 | 821/61/22 | 1137/72/25 |
| Historical D16 candidate, HOLD | 2407/37/29 | 2696/40/30 | 3033/42/32 | 3418/44/34 | 3851/47/35 |
**13 secondary:** proposed move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: 1.05/-0.03/0.04/0/0.05/1.55/0.08/0.02/0.08/0.14/0.02/0/0.02. Historical D16 (not native): 0.9/0/0/0/0.05/1.5/0.12/0/0.05/0.18/0/0/0. Native ranked origin core extras not replaced by D16. 
**10 elemental NEW %** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/10/0/0/8/0/32. Historical candidate 0/0/0/0/0/0/0/0/0/20; actual source origin differs, no change.
**12 typed NEW pp** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 12/25/20/10/10/35/0/20/10/8/0/5; no immunity; duration/pressure contract above.
**Basic:** reach/base interval/windup/recovery/ratio/packet element 4.4/2.3/.45/.5/.85/nether; actual legal one contact. 
**All skill refs exact** (source fields preserved below for comparison, NEW candidate all OPEN). Target geometry/facing locked at windup; release offsets in seconds from first release, recovery .55s default; final phase .7s, divine_1 .4s. All packet elements explicit. For all non-Thái-Sơ skills use source skill element (verify named identity not origin). 
| Exact source skill suffix/name | Source ratio/shape/windup/CD | NEW name / min phase | NEW geometry | ATK total / elements | Windup/CD/recovery | Release offsets and effect |
|---|---|---|---|---|---|---|
| `active_01` Độc Châm Phún | 1.1/circle/0.9/9 | Độc Châm Phún / P1 | quạt85° R7 | 1.05 nether (1.05) | 1.2/9/0.55s | offsets 0s; single release; độc .6 ATK/5s 80% |
| `active_02` Thiên Võng Phược Thân | 0.05/single_target/1.8/16 | Thiên Võng Phược Thân / P1 | vòng R2 tầm6 | 0.55 nether (0.55) | 1.4/16/0.55s | offsets 0s; single release; root1.1s 80% |
| `active_03` Độc Vụ Tràn Hang | 0.55/circle/2/20 | Độc Vụ Tràn Hang / P2 | vòng R3.2 tầm7.5, 4 nhịp cách1s | 1.2 nether (0.3+0.3+0.3+0.3) | 1.7/20/0.55s | offsets 0,1,2,3s; fixed circle at start; vùng4s, độc .35 ATK/4s 75% mỗi root/gen một lần |
| `ultimate` Vạn Độc Phun Triều | 2.05/circle/2.8/39 | Vạn Độc Phun Triều / P3 | quạt150° R8 | 1.9 nether (1.9) | 3/39/0.7s | offsets 0s; single release; độc .9 ATK/6s 85%, phá thế; BREAK eligible |
**Counterplay:** nether affinity fixed; CF02 base cycle only, extension elements neutral. Evade/guard alternative to break; no guaranteed win or compulsory build. 
**Rewards SOURCE:** Thắng vùng legacy: `tinh_lang_bi` ×2 cơ sở, `yeu_dan` ×2 cơ sở; rare `huyen_thiet`. `r24.enhance.crystal.1` D1–5: 2/3/4/6/8; `r24.enhance.ward.1`: 0/0/1/1/2. Gear 100%; Q4 65/Q5 30/Q6 5; set 60%, pool R01. Blueprint 10% tại R01 (forge active, scale version, actual claim); chase material `yeu_dan` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `yeu_dan` ×3 (100%); `linh_tuy` ×1 (45%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). No extra origin, phase or summon receipt. 
**Acceptance:** actual cast/element/resistance/geometry/AI/replay/phase and source reward; no code or visual evidence.

### Lôi Ngục Tiên Tướng — `tmb.boss.loi_nguc_tien_tuong`
**Identity:** thu_linh · R11.6 (Lv106) · hunt_r11. Technical origin huyet_lang_dau_dan, actual source actor affinity fire; proposed defending affinity lightning fixed (not inferred from technical origin). Tiên tướng pháp giáp lôi cao1.8 radius.48, trấn linh sơn, không phải thần thoại định danh. Source tier/rank/level unchanged, no random.
**Phase/AI:** thresholds 72%/36%; 72% đánh dấu theo cụm,36% ba vòng lôi; giữ tầm4–5, lựa chọn tâm dựa trên target công khai. Source theme/counter=storm_lane/water, source gauge=3, source window=1.55s; metadata not adopted. Break only immortal_3 125 points/3.5s, stagger2s optional, no mandatory counter element. 
**Lifecycle SOURCE:** win cooldown 60 sim ticks; retry after failed attempt1 tick or retreat8, recovery 0.2% Hmax/sim SECOND after20s, existing life/phase/difficulty/seed; no duplicate actor/receipt. Ranked 1–30 eligible; legacy admission separate.
| Integer reference HP/ATK/DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked formula | 67947/4889/2908 | 90597/5962/3304 | 126835/7035/3701 | 176663/8347/4196 | 244611/9837/4791 |
| Historical D16 candidate, HOLD | 131777/4586/4118 | 147590/4861/4324 | 166039/5137/4530 | 187123/5412/4777 | 210843/5733/5024 |
**13 secondary:** proposed move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: 1.08/0.02/0.05/0/0.07/1.65/0.08/0.04/0.09/0.15/0.025/0/0.02. Historical D16 (not native): 0.9/0/0/0/0.05/1.5/0.12/0/0.05/0.18/0/0/0. Native ranked origin core extras not replaced by D16. 
**10 elemental NEW %** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 5/0/0/0/0/35/8/0/0/0. Historical candidate 0/0/0/0/0/20/0/0/0/0; actual source origin differs, no change.
**12 typed NEW pp** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 18/12/15/5/10/8/0/18/10/5/0/5; no immunity; duration/pressure contract above.
**Basic:** reach/base interval/windup/recovery/ratio/packet element 4.5/2.15/.45/.45/.95/lightning; actual legal one contact. 
**All skill refs exact** (source fields preserved below for comparison, NEW candidate all OPEN). Target geometry/facing locked at windup; release offsets in seconds from first release, recovery .55s default; final phase .7s, divine_1 .4s. All packet elements explicit. For all non-Thái-Sơ skills use source skill element (verify named identity not origin). 
| Exact source skill suffix/name | Source ratio/shape/windup/CD | NEW name / min phase | NEW geometry | ATK total / elements | Windup/CD/recovery | Release offsets and effect |
|---|---|---|---|---|---|---|
| `immortal_1` Thiên Lôi Khai Ngục | 1.35/line/1.4/9 | Thiên Lôi Khai Ngục / P1 | dải8×1.5 | 1.55 lightning (1.55) | 1.35/9/0.55s | offsets 0s; single release; Lôi, choáng .35s 80% |
| `immortal_2` Trấn Hồn Áp Mạch | 0.42/circle/1.9/15 | Trấn Hồn Áp Mạch / P2 | vòng R3.2 tầm7 | 0.85 lightning (0.85) | 1.6/15/0.55s | offsets 0s; single release; Lôi, mark riêng+15%/4s 85% |
| `immortal_3` Tiên Đạo Tuyệt Thức | 1.75/circle/2.5/28 | Lôi Ngục Thiên Kiếp / P3 | 3 vòng R2.5 tại 3 tâm | 1.95 lightning (0.65+0.65+0.65) | 3.5/28/0.7s | offsets 0,1,2s; all centers locked at start; cách1s, báo riêng1.2s, phá thế; BREAK eligible |
**Counterplay:** lightning affinity fixed; CF02 base cycle only, extension elements neutral. Evade/guard alternative to break; no guaranteed win or compulsory build. 
**Rewards SOURCE:** Actor origin không khớp material row của vùng; escort có roll theo species thực. `r24.enhance.crystal.2` D1–5: 4/5/6/8/10; `r24.enhance.ward.2`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R11. Blueprint 10% tại R11 (forge active, scale version, actual claim); chase material `linh_thu_cot_ngoc` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `linh_thu_cot_ngoc` ×1 (100%); `tmb.monster.material.r11.bone` ×1 (25%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). No extra origin, phase or summon receipt. 
**Acceptance:** actual cast/element/resistance/geometry/AI/replay/phase and source reward; no code or visual evidence.

### Hàn Nguyệt Ảo Hậu — `tmb.boss.han_nguyet_ao_hau`
**Identity:** dai_yeu · R15.7 (Lv147) · hunt_r15. Technical origin u_hon, actual source actor affinity nether; proposed defending affinity ice fixed (not inferred from technical origin). Ảo hậu pháp bào băng, cao1.6 radius.40, kính nguyệt, ảo ảnh chỉ visual có viền giả riêng. Source tier/rank/level unchanged, no random.
**Phase/AI:** thresholds 72%/36%; 72% gương thật/giả,36% nguyệt lạc; AI nhận event thật chứ không phân tích pixel, không tạo actor giả. Source theme/counter=mirage_moon/fire, source gauge=3, source window=1.55s; metadata not adopted. Break only immortal_3 125 points/3.5s, stagger2s optional, no mandatory counter element. 
**Lifecycle SOURCE:** win cooldown 120 sim ticks; retry after failed attempt1 tick or retreat8, recovery 0.15% Hmax/sim SECOND after20s, existing life/phase/difficulty/seed; no duplicate actor/receipt. Ranked 1–30 eligible; legacy admission separate.
| Integer reference HP/ATK/DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked formula | 356513/38816/15670 | 475351/47337/17807 | 665491/55858/19944 | 926934/66272/22615 | 1283446/78106/25820 |
| Historical D16 candidate, HOLD | 1901402/38630/27666 | 2129570/40947/29049 | 2395767/43265/30432 | 2699991/45583/32092 | 3042243/48287/33752 |
**13 secondary:** proposed move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: 1.03/-0.04/0.08/0/0.06/1.6/0.08/0.02/0.1/0.16/0/0/0. Historical D16 (not native): 0.9/0/0/0/0.05/1.5/0.12/0/0.05/0.18/0/0/0. Native ranked origin core extras not replaced by D16. 
**10 elemental NEW %** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/10/0/0/0/5/36/0/8. Historical candidate 0/0/0/0/0/0/0/20/0/0; actual source origin differs, no change.
**12 typed NEW pp** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 12/18/30/38/12/15/0/10/12/8/0/0; no immunity; duration/pressure contract above.
**Basic:** reach/base interval/windup/recovery/ratio/packet element 4.8/2.25/.48/.45/.9/ice; actual legal one contact. 
**All skill refs exact** (source fields preserved below for comparison, NEW candidate all OPEN). Target geometry/facing locked at windup; release offsets in seconds from first release, recovery .55s default; final phase .7s, divine_1 .4s. All packet elements explicit. For all non-Thái-Sơ skills use source skill element (verify named identity not origin). 
| Exact source skill suffix/name | Source ratio/shape/windup/CD | NEW name / min phase | NEW geometry | ATK total / elements | Windup/CD/recovery | Release offsets and effect |
|---|---|---|---|---|---|---|
| `immortal_1` Thiên Lôi Khai Ngục | 1.35/line/1.4/9 | Hàn Nguyệt Xuyên Ảnh / P1 | dải7×1.4 | 1.4 ice (1.4) | 1.4/9/0.55s | offsets 0s; single release; Băng, slow35%/3s 85% |
| `immortal_2` Hàn Nguyệt Kính Ảnh | 0.55/single_target/1.9/15 | Hàn Nguyệt Kính Ảnh / P2 | 2 vòng R2 tầm6, 1 thật/1 ảo | 1.35 ice (1.35) | 1.8/15/0.55s | offsets 0s; single release; ảo không hit/loot/actor; thật root1s 80% |
| `immortal_3` Tiên Đạo Tuyệt Thức | 1.75/circle/2.5/28 | Nguyệt Lạc Băng Vực / P3 | vòng R4 tầm8 | 1.9 ice (1.9) | 3.5/28/0.7s | offsets 0s; single release; Băng slow45%/3s 85%, phá thế; BREAK eligible |
**Counterplay:** ice affinity fixed; CF02 base cycle only, extension elements neutral. False circle has distinct hollow rim and structured false flag, no actor/hit/loot. Evade/guard alternative to break; no guaranteed win or compulsory build. 
**Rewards SOURCE:** Actor origin không khớp material row của vùng; escort có roll theo species thực. `r24.enhance.crystal.3` D1–5: 4/5/6/8/10; `r24.enhance.ward.3`: 0/0/1/1/2. Gear 60%; Q3 55/Q4 30/Q5 13/Q6 2; set 35%, pool R15. Blueprint 10% tại R15 (forge active, scale version, actual claim); chase material `tmb.monster.material.r15.essence` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `tien_thu_chan_cot` ×2 (100%); `tmb.monster.material.r15.bone` ×1 (35%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). No extra origin, phase or summon receipt. 
**Acceptance:** actual cast/element/resistance/geometry/AI/replay/phase and source reward; no code or visual evidence.

### U Minh Cổ Tiên — `tmb.boss.u_minh_co_tien`
**Identity:** yeu_vuong · R20.10 (Lv200) · hunt_r20. Technical origin hac_lang_vuong, actual source actor affinity nether; proposed defending affinity nether fixed (not inferred from technical origin). Cổ tiên âm linh cao1.75 radius.48, pháp trượng, không gọi linh hồn có loot. Source tier/rank/level unchanged, no random.
**Phase/AI:** thresholds 72%/36%; 72% thực mạch,36% hút linh diện rộng. Chọn drain khi missingHP và target legal; no double LS. Source theme/counter=soul_link_poison/lightning, source gauge=4, source window=1.55s; metadata not adopted. Break only immortal_3 125 points/3.5s, stagger2s optional, no mandatory counter element. 
**Lifecycle SOURCE:** win cooldown 240 sim ticks; retry after failed attempt1 tick or retreat8, recovery 0.1% Hmax/sim SECOND after20s, existing life/phase/difficulty/seed; no duplicate actor/receipt. Ranked 1–30 eligible; legacy admission separate.
| Integer reference HP/ATK/DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked formula | 8406993/538687/349018 | 11209323/656936/396612 | 15693053/775184/444205 | 21858181/919710/503697 | 30265173/1083944/575087 |
| Historical D16 candidate, HOLD | 38988951/562460/403334 | 43667625/596207/423501 | 49126078/629955/443667 | 55364311/663703/467867 | 62382322/703075/492067 |
**13 secondary:** proposed move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: 1.02/-0.04/0.08/0/0.06/1.65/0.09/0.02/0.1/0.16/0.025/0/0.02. Historical D16 (not native): 0.9/0/0/0/0.05/1.5/0.12/0/0.05/0.18/0/0/0. Native ranked origin core extras not replaced by D16. 
**10 elemental NEW %** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/0/5/0/0/8/0/36. Historical candidate 0/0/0/0/0/0/0/0/0/20; actual source origin differs, no change.
**12 typed NEW pp** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 18/20/18/15/15/30/0/20/12/10/0/5; no immunity; duration/pressure contract above.
**Basic:** reach/base interval/windup/recovery/ratio/packet element 4.8/2.3/.5/.45/.9/nether; actual legal one contact. 
**All skill refs exact** (source fields preserved below for comparison, NEW candidate all OPEN). Target geometry/facing locked at windup; release offsets in seconds from first release, recovery .55s default; final phase .7s, divine_1 .4s. All packet elements explicit. For all non-Thái-Sơ skills use source skill element (verify named identity not origin). 
| Exact source skill suffix/name | Source ratio/shape/windup/CD | NEW name / min phase | NEW geometry | ATK total / elements | Windup/CD/recovery | Release offsets and effect |
|---|---|---|---|---|---|---|
| `immortal_1` Thiên Lôi Khai Ngục | 1.35/line/1.4/9 | U Minh Phệ Linh / P1 | đơn tầm7 | 1.45 nether (1.45) | 1.4/9/0.55s | offsets 0s; single release; hồi30% loss thực ≤8% HP/lần |
| `immortal_2` Cổ Tiên Thực Mạch | 0.7/circle/1.9/15 | Cổ Tiên Thực Mạch / P2 | vòng R3.2 tầm7 | 0.85 nether (0.85) | 1.7/15/0.55s | offsets 0s; single release; độc .7 ATK/5s 80% |
| `immortal_3` Tiên Đạo Tuyệt Thức | 1.75/circle/2.5/28 | Vạn Hồn Thôn Thiên / P3 | vòng R4 tầm8 | 1.8 nether (1.8) | 3.5/28/0.7s | offsets 0s; single release; hồi25% tổng loss ≤10% HP/lần, phá thế; BREAK eligible |
**Counterplay:** nether affinity fixed; CF02 base cycle only, extension elements neutral. Evade/guard alternative to break; no guaranteed win or compulsory build. 
**Rewards SOURCE:** Actor origin không khớp material row của vùng; escort có roll theo species thực. `r24.enhance.crystal.4` D1–5: 5/6/7/9/11; `r24.enhance.ward.4`: 0/0/1/1/2. Gear 100%; Q4 65/Q5 30/Q6 5; set 60%, pool R20. Blueprint 10% tại R20 (forge active, scale version, actual claim); chase material `tmb.monster.material.r20.essence` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `dai_la_kim_cot` ×3 (100%); `tmb.monster.material.r20.essence` ×1 (45%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). No extra origin, phase or summon receipt. 
**Acceptance:** actual cast/element/resistance/geometry/AI/replay/phase and source reward; no code or visual evidence.

### Cửu Tiêu Kiếp Long — `tmb.boss.cuu_tieu_kiep_long`
**Identity:** thu_linh · R30.10 (Lv300) · hunt_r30. Technical origin huyet_lang_dau_dan, actual source actor affinity fire; proposed defending affinity lightning fixed (not inferred from technical origin). Long thân dài3.5, đầu1.8 radius.72, bốn chân, lôi vảy; một actor, không bay vượt nav. Source tier/rank/level unchanged, no random.
**Phase/AI:** thresholds 70%/35%; 70% nhiều tâm lôi,35% hai quạt long tức; quay hướng thật, no automatic world lightning. Source theme/counter=storm_law/water, source gauge=4, source window=1.8s; metadata not adopted. Break only divine_5 150 points/4s, stagger2s optional, no mandatory counter element. 
**Lifecycle SOURCE:** win cooldown 90 sim ticks; retry after failed attempt1 tick or retreat8, recovery 0.2% Hmax/sim SECOND after20s, existing life/phase/difficulty/seed; no duplicate actor/receipt. Ranked 1–30 eligible; legacy admission separate.
| Integer reference HP/ATK/DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked formula | 1244222953/85792659/48808931 | 1658963937/104625193/55464694 | 2322549512/123457728/62120458 | 3234979678/146475271/70440162 | 4479202631/172631569/80423807 |
| Historical D16 candidate, HOLD | 2413038454/80480918/69123497 | 2702603069/85309773/72579672 | 3040428452/90138628/76035847 | 3426514605/94967483/80183257 | 3860861527/100601147/84330667 |
**13 secondary:** proposed move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: 1.15/0.04/0/0/0.08/1.7/0.1/0.04/0.1/0.18/0.035/0/0.03. Historical D16 (not native): 0.9/0/0/0/0.05/1.5/0.12/0/0.05/0.18/0/0/0. Native ranked origin core extras not replaced by D16. 
**10 elemental NEW %** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 8/0/0/0/5/38/12/0/0/0. Historical candidate 0/0/0/0/0/20/0/0/0/0; actual source origin differs, no change.
**12 typed NEW pp** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 20/15/20/5/12/10/0/28/12/8/0/8; no immunity; duration/pressure contract above.
**Basic:** reach/base interval/windup/recovery/ratio/packet element 2.5/2.2/.5/.5/1.05/physical; actual legal one contact. 
**All skill refs exact** (source fields preserved below for comparison, NEW candidate all OPEN). Target geometry/facing locked at windup; release offsets in seconds from first release, recovery .55s default; final phase .7s, divine_1 .4s. All packet elements explicit. For all non-Thái-Sơ skills use source skill element (verify named identity not origin). 
| Exact source skill suffix/name | Source ratio/shape/windup/CD | NEW name / min phase | NEW geometry | ATK total / elements | Windup/CD/recovery | Release offsets and effect |
|---|---|---|---|---|---|---|
| `divine_1` Thiên Tôn Trảo Kích | 1.9/single_target/0.3/2.4 | Thiên Tôn Trảo Kích / P1 | đơn tầm2.8 | 1.65 lightning (1.65) | 0.6/3/0.4s | offsets 0s; single release; Lôi; không reset thường kích |
| `divine_2` Thần Lôi Phân Dã | 1.5/line/1.7/10 | Thần Lôi Phân Dã / P1 | dải9×2 | 1.75 lightning (1.75) | 1.6/10/0.55s | offsets 0s; single release; Lôi, khóa hướng |
| `divine_3` Thiên Địa Áp Cảnh | 0.75/circle/2/17 | Thiên Địa Áp Cảnh / P2 | vòng R4 tầm8 | 1.05 lightning (1.05) | 1.8/17/0.55s | offsets 0s; single release; Lôi mark riêng+15%/4s 85% |
| `divine_4` Pháp Tắc Đoạn Mạch | 0.65/circle/2.2/22 | Kiếp Lôi Đoạn Mạch / P2 | 3 vòng R2.5 tại tâm khác nhau tầm8 | 1.65 lightning (0.55+0.55+0.55) | 2/22/0.55s | offsets 0,0.9,1.8s; all centers locked at start; cách .9s báo riêng1.2s; slow30%/3s 80% mỗi root/gen 1 lần |
| `divine_5` Cửu Tiêu Diệt Thế | 3.3/circle/3.5/42 | Cửu Tiêu Diệt Thế / P3 | 2 quạt150° R9 khác hướng | 2.5 lightning (1.25+1.25) | 4/42/0.7s | offsets 0,1.3s; both cone directions locked at start; cách1.3s báo riêng1.5s, phá thế; BREAK eligible |
**Counterplay:** lightning affinity fixed; CF02 base cycle only, extension elements neutral. Evade/guard alternative to break; no guaranteed win or compulsory build. 
**Rewards SOURCE:** Actor origin không khớp material row của vùng; escort có roll theo species thực. `r24.enhance.crystal.5` D1–5: 7/8/9/11/13; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 25%; Q2 45/Q3 40/Q4 13/Q5 2; set 15%, pool R30. Blueprint 10% tại R30 (forge active, scale version, actual claim); chase material `tmb.monster.material.r29.essence` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `tmb.monster.material.r29.bone` ×1 (100%); `tmb.monster.material.r29.essence` ×1 (25%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). No extra origin, phase or summon receipt. 
**Acceptance:** actual cast/element/resistance/geometry/AI/replay/phase and source reward; no code or visual evidence.

### Bất Diệt Huyết Ma Tôn — `tmb.boss.bat_diet_huyet_ma_ton`
**Identity:** dai_yeu · R30.10 (Lv300) · hunt_r30. Technical origin hac_lang_vuong, actual source actor affinity nether; proposed defending affinity fire fixed (not inferred from technical origin). Ma tôn huyết giáp đỏ cao2.0 radius.60; bất diệt chỉ danh hiệu, no revive. Source tier/rank/level unchanged, no random.
**Phase/AI:** thresholds 70%/35%; 70% huyết ngục và một lần huyết mạch;35% huyết hải; heal consume on start even interrupt, no revive. Source theme/counter=blood_seal/water, source gauge=4, source window=1.8s; metadata not adopted. Break only divine_4 150 points/4s, stagger2s optional, no mandatory counter element. 
**Lifecycle SOURCE:** win cooldown 180 sim ticks; retry after failed attempt1 tick or retreat8, recovery 0.15% Hmax/sim SECOND after20s, existing life/phase/difficulty/seed; no duplicate actor/receipt. Ranked 1–30 eligible; legacy admission separate.
| Integer reference HP/ATK/DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked formula | 1409176754/89522774/60032375 | 1878902338/109174115/68218608 | 2630463273/128825455/76404841 | 3663859559/152843761/86637632 | 5073036313/180137289/98916982 |
| Historical D16 candidate, HOLD | 4574718736/89091920/63593618 | 5123684984/94437435/66773298 | 5764145607/99782950/69952979 | 6496100605/105128465/73768596 | 7319549978/111364900/77584213 |
**13 secondary:** proposed move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: 1.07/0.03/0/0/0.075/1.65/0.1/0.045/0.1/0.18/0.03/0/0.04. Historical D16 (not native): 0.9/0/0/0/0.05/1.5/0.12/0/0.05/0.18/0/0/0. Native ranked origin core extras not replaced by D16. 
**10 elemental NEW %** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 0/0/0/38/5/0/0/0/0/16. Historical candidate 0/0/0/20/0/0/0/0/0/0; actual source origin differs, no change.
**12 typed NEW pp** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 18/15/15/0/12/25/28/20/12/8/0/8; no immunity; duration/pressure contract above.
**Basic:** reach/base interval/windup/recovery/ratio/packet element 2.4/2.15/.46/.5/1.05/physical; actual legal one contact. 
**All skill refs exact** (source fields preserved below for comparison, NEW candidate all OPEN). Target geometry/facing locked at windup; release offsets in seconds from first release, recovery .55s default; final phase .7s, divine_1 .4s. All packet elements explicit. For all non-Thái-Sơ skills use source skill element (verify named identity not origin). 
| Exact source skill suffix/name | Source ratio/shape/windup/CD | NEW name / min phase | NEW geometry | ATK total / elements | Windup/CD/recovery | Release offsets and effect |
|---|---|---|---|---|---|---|
| `divine_1` Thiên Tôn Trảo Kích | 1.9/single_target/0.3/2.4 | Huyết Trảo / P1 | đơn tầm3 | 1.65 fire (1.65) | 0.65/3/0.4s | offsets 0s; single release; Hỏa, hồi20% loss thực |
| `divine_2` Thần Lôi Phân Dã | 1.5/line/1.7/10 | Huyết Hà Trảm / P1 | dải8×1.8 | 1.7 fire (1.7) | 1.5/10/0.55s | offsets 0s; single release; Hỏa mark riêng+12%/4s 80% |
| `divine_3` Thiên Địa Áp Cảnh | 0.75/circle/2/17 | Huyết Ngục / P2 | vòng R3.6 tầm8 | 1.05 fire (1.05) | 1.9/17/0.55s | offsets 0s; single release; Hỏa bỏng .8 ATK/5s 80% |
| `divine_4` Pháp Tắc Đoạn Mạch | 0.65/circle/2.2/22 | Bất Diệt Huyết Mạch / P2 | bản thân | 0 fire (0) | 4/22/0.55s | offsets 0s; single release; hồi12% HP tối đa thành công tối đa1/life; phá thế; BREAK eligible |
| `divine_5` Cửu Tiêu Diệt Thế | 3/circle/3.5/42 | Huyết Hải Diệt Thế / P3 | vòng R5 quanh thân | 2.5 fire (2.5) | 2.8/42/0.7s | offsets 0s; single release; Hỏa hồi20% loss thực ≤10% HP/lần |
**Counterplay:** fire affinity fixed; CF02 base cycle only, extension elements neutral. Heal one attempt per life, not reset on interrupt/heal/retreat. Evade/guard alternative to break; no guaranteed win or compulsory build. 
**Rewards SOURCE:** Actor origin không khớp material row của vùng; escort có roll theo species thực. `r24.enhance.crystal.5` D1–5: 7/8/9/11/13; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 60%; Q3 55/Q4 30/Q5 13/Q6 2; set 35%, pool R30. Blueprint 10% tại R30 (forge active, scale version, actual claim); chase material `tmb.monster.material.r29.essence` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `bat_diet_than_cot` ×2 (100%); `tmb.monster.material.r29.bone` ×1 (35%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). No extra origin, phase or summon receipt. 
**Acceptance:** actual cast/element/resistance/geometry/AI/replay/phase and source reward; no code or visual evidence.

### Thái Sơ Pháp Tắc Đế — `tmb.boss.thai_so_phap_tac_de`
**Identity:** yeu_vuong · R30.10 (Lv300) · hunt_r30. Technical origin u_hon, actual source actor affinity nether; proposed defending affinity metal fixed (not inferred from technical origin). Pháp tắc đế cao1.95 radius.53, kim văn và thủy luân visual, không thay đổi thời gian thế giới. Source tier/rank/level unchanged, no random.
**Phase/AI:** thresholds 70%/35%; 70% tịnh hóa tối đa2 debuff hợp lệ;35% pháp lệnh Kim/Thủy. Defensive affinity fixed Kim, skill packets explicit; no hidden affinity rotation. Source theme/counter=phap_tac/metal, source gauge=4, source window=1.8s; metadata not adopted. Break only divine_4 150 points/4s, stagger2s optional, no mandatory counter element. 
**Lifecycle SOURCE:** win cooldown 360 sim ticks; retry after failed attempt1 tick or retreat8, recovery 0.1% Hmax/sim SECOND after20s, existing life/phase/difficulty/seed; no duplicate actor/receipt. Ranked 1–30 eligible; legacy admission separate.
| Integer reference HP/ATK/DEF | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| SOURCE ranked formula | 923741283/89522774/37585487 | 1231655044/109174115/42710781 | 1724317062/128825455/47836074 | 2401727336/152843761/54242691 | 3325468620/180137289/61930632 |
| Historical D16 candidate, HOLD | 7038028825/93473490/72391154 | 7882592284/99081899/76010711 | 8867916319/104690308/79630269 | 9994000931/110298718/83973738 | 11260846119/116841862/88317207 |
**13 secondary:** proposed move_speed/attack_speed/cast_speed/cooldown_recovery/crit_chance/crit_damage/crit_resistance/defense_penetration/effect_hit/effect_resistance/damage_reduction/lifesteal/lifesteal_reduction: 1.03/0/0.06/0/0.07/1.65/0.11/0.05/0.12/0.2/0.035/0/0.03. Historical D16 (not native): 0.9/0/0/0/0.05/1.5/0.12/0/0.05/0.18/0/0/0. Native ranked origin core extras not replaced by D16. 
**10 elemental NEW %** metal/wood/water/fire/earth/lightning/wind/ice/yang/nether: 32/0/15/0/8/0/0/0/0/10. Historical candidate 20/0/0/0/0/0/0/0/0/0; actual source origin differs, no change.
**12 typed NEW pp** stun/root/slow/freeze/silence/poison/burn/knockback/taunt/mark/defense_down/attack_down: 20/18/18/12/18/18/8/22/15/12/0/8; no immunity; duration/pressure contract above.
**Basic:** reach/base interval/windup/recovery/ratio/packet element 2.4/2.2/.46/.5/1.05/metal; actual legal one contact. 
**All skill refs exact** (source fields preserved below for comparison, NEW candidate all OPEN). Target geometry/facing locked at windup; release offsets in seconds from first release, recovery .55s default; final phase .7s, divine_1 .4s. All packet elements explicit. For all non-Thái-Sơ skills use source skill element (verify named identity not origin). 
| Exact source skill suffix/name | Source ratio/shape/windup/CD | NEW name / min phase | NEW geometry | ATK total / elements | Windup/CD/recovery | Release offsets and effect |
|---|---|---|---|---|---|---|
| `divine_1` Thiên Tôn Trảo Kích | 1.9/single_target/0.3/2.4 | Thái Sơ Kim Ấn / P1 | đơn tầm3 | 1.7 metal (1.7) | 0.65/3/0.4s | offsets 0s; single release; Kim, pen20% |
| `divine_2` Thần Lôi Phân Dã | 1.5/line/1.7/10 | Hàn Thủy Phân Dã / P1 | dải9×1.8 | 1.65 water (1.65) | 1.6/10/0.55s | offsets 0s; single release; Thủy slow30%/3s 80% |
| `divine_3` Thiên Địa Áp Cảnh | 0.75/circle/2/17 | Thiên Địa Luật Ấn / P2 | vòng R3.8 tầm8 | 1.1 nether (1.1) | 1.9/17/0.55s | offsets 0s; single release; Âm mark riêng+15%/4s 85% |
| `divine_4` Pháp Tắc Đoạn Mạch | 0.65/circle/2.2/22 | Pháp Tắc Tịnh Hóa / P2 | bản thân | 0 metal (0) | 4/22/0.55s | offsets 0s; single release; Kim, gỡ tối đa2 debuff hợp lệ; không xóa life/phase/proc; phá thế; BREAK eligible |
| `divine_5` Thái Sơ Luật Lệnh | 3.3/circle/3.5/42 | Thái Sơ Luật Lệnh / P3 | 2 vòng R4 tầm8, Kim/Thủy luân phiên | 2.7 metal/water (1.35+1.35) | 2.8/42/0.7s | offsets 0,1.3s; both circles locked at start, Kim then Thủy; cách1.3s, báo riêng1.5s, từng packet 1 hành |
**Counterplay:** metal affinity fixed; CF02 base cycle only, extension elements neutral. Cleanse at most two actual eligible debuffs, deterministic priority; not global invulnerability. Evade/guard alternative to break; no guaranteed win or compulsory build. 
**Rewards SOURCE:** Actor origin không khớp material row của vùng; escort có roll theo species thực. `r24.enhance.crystal.5` D1–5: 7/8/9/11/13; `r24.enhance.ward.5`: 0/0/1/1/2. Gear 100%; Q4 65/Q5 30/Q6 5; set 60%, pool R30. Blueprint 10% tại R30 (forge active, scale version, actual claim); chase material `tmb.monster.material.r29.essence` là điều kiện công thức, không phải guaranteed drop. Manual/codex theo nguồn V63SectArchiveSystem và gate riêng, không cấp kỹ năng trực tiếp. **D16 candidate cũ:** `hon_don_tuy_hoa` ×3 (100%); `tmb.monster.material.r29.essence` ×1 (45%), không thay source. [Công dụng theo ID](TMB_PVE_MONSTER_ENCYCLOPEDIA_LOOT_INDEX.md). No extra origin, phase or summon receipt. 
**Acceptance:** actual cast/element/resistance/geometry/AI/replay/phase and source reward; no code or visual evidence.

## 5. Review state
25/25 local leader cards,9/9 named,38/38 exact skill refs,125+45 source D triples,1464 structural/numeric checks,0 source mismatch. No new runtime, source admission, rewards or art. Local leader/38 named new mechanics, source-defending-affinity decoupling, break/typed duration, phase save state, summons conflict all OPEN. Phase/recovery arithmetic and synthetic party/eco comparisons in [PVE-ECO02](TMB_PVE_ECOSYSTEM_BALANCE_AND_PROGRESSION.md); real school skill kit not complete, actual counterplay/geometry, learned skills, Save, FPS and earnings unverified. No stat retuning yet; see balance proposal and decision gates.
