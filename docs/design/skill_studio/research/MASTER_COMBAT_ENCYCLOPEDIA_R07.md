# CRL-R07 — MASTER COMBAT ENCYCLOPEDIA: COMPLETE BUILD CASE STUDIES
2026-12-11 ICT · Tông Môn Bá Đạo · PR72 · REFERENCE ONLY
## Resume and authority
Owner C selected MASTER COMBAT ENCYCLOPEDIA R07. Inherit R01–R06, 059a1b55 and live PR72; study complete kits, Boss, quần chiến, unusual passives, powerful signatures, artifacts, forms, clones, elements, counters, team interaction, cast expression. Depth first, do not design V5 or alter schools, runtime, Save, CI, VFX, main. Live publication parent a0fdadb9fbeb131c3ca387259fc6519697fe1185; concurrent branch update after 059a1b55 reconciled by verifying all nine blobs: 1e4118be73e23964e5d5e39d2b41a93939c1b3f0 / 62d64e4de4e8b2b178fb3512b4442de8efdeabee / e788d4703ed42e27ca9b50bdd5ddb52f24f1f8a3 / 6e6f61e6936d017b3a415dd7c58a72390295f504 / 68f5a0c45b7fe264fb06ee8ef166f643d618d919 / 843579014df2ad3f9166404aa71909fe03df5887 / c775652da75f94dad955918ffd7fe441a759469e / 7eb8be48e3ae3ea9cde8454f81447399ba1c6521 / 9076223b7309a71d89981c64c36fb46d8bf3ab27 (R01–R06, Sword V4, SHARED, MapBattleV2). R07 contains 16 coherent reference build/kit modules B01–B16 (including contrasting archetypes and one illustrative team roster, not 16 tested optimized builds); 32 source cards from nine title families including prior-source deep revisits; 16 pattern entries K196–K211 (8 new categories vs older 195, 8 refinements; cumulative 211 indexed patterns), six isolated synthetic examples. No target quota for future patterns. S32 Korin added to support B14. No new owner skill votes: V4-D01–08=B, D10=B, D15=C reference only, D09/D11–14 and six KGC candidates OPEN. Exact R24/P24, F29 no clone-life extension; Root OFF, M17, Boss/Core/EXP/Body/+25/gear/economy/ONE GAME/Save v5/cap3/slots/actor/source/AT/B2/tooling/CI/VFX/main and other-school LOCK/HOLD. No new equipped skill slots, no artifact design or code, no V5/SAS50. Read exact cases/source only.
## 1. Study methodology
A build case is useful only when it answers: what ordinary/default action does, what generates a state, whether state is owned by caster/target/object/ally, what active uses it, how a passive changes the loop, what signature or transformation changes, what is the alternative route, how it works when enemy does not cooperate, how autonomous AI knows when to act, and how actual hit/state is shown. If a source describes only primary skills, record missing ordinary/passive/gear evidence instead of inventing a full optimized tree. The reference packages below use named source skills and coherent submodules; not independently playtested loadouts, exact rotations, or recommendations for game accounts. Cross-title analogies are original research, not source facts. Real-time only, no turn/initiative, no copied manual button sequences or global meter. 
Evidence retrieved 11 Dec 2026. Official historical publisher descriptions (Lost Ark, Blizzard, Pearl Abyss), official 2026 Last Epoch skill trees, publisher-hosted GW2 wiki, 2026 updated AFK Journey Prydwen profiles, community PoE2 data, BWIKI Chinese cultivation catalogue. PoE2 older Tempest Bell wiki describes different cadence/cap from May 2026 patch history in S03. Neither source is treated as proof of latest exact live values. Lost Ark launch engravings and newer Ark Passive are separate generations, not merged. Diablo Spiritborn preview and 2.4 patch differ, no present-day numeric claim. BDO publisher embeds gameplay but we did not watch the footage or inspect frames. GW2 traits split by mode, mutually exclusive major traits. AFK Journey reviews can include old meta opinions and inconsistent wording; prioritize skill blocks, not rating assertions. R07 source Harak skill block selects weakest eligible unit, review says random. QCBH table uses base-rank values and is community; exact thresholds and skills not transplanted. Dota 7.42 illustrates removal of an earlier clone form, not a rule to copy. No live client or complete footage examination.
## 2. Source register
|ID|Source|Link|Scope / confidence|
|---|---|---|---|
|S01|Quỷ Cốc Bát Hoang / 功法|[source](https://wiki.biligame.com/ggbh/%E5%8A%9F%E6%B3%95)|Community catalogue updated 5 Nov 2026; lines 258–275, 315–332; selected fist and finger patterns, not full affix tree or verified optimal loadout.|
|S02|PoE2 Tempest Bell|[source](https://www.poe2wiki.net/wiki/Tempest_Bell)|Community wiki historical snapshot; check version disagreement with S03; use concept only.|
|S03|PoE2 Tempest Bell data and patch history|[source](https://poe2k.com/db/gems/skills/tempest-bell)|Community DB records May 2026 change in cap and trigger cadence, June bugfix; not identical to older S02, no latest numbers imported.|
|S04|PoE2 Gathering Storm|[source](https://www.poe2wiki.net/wiki/Gathering_Storm)|Community historical; charged dash and bell destruction. No manual perfect-timing condition imported.|
|S05|Lost Ark Academy Souleater|[source](https://www.playlostark.com/en-us/news/articles/souleater-academy?language-picker=true)|Official 2023 historical class overview, two engravings. Later Ark Passive differs, not a claim of current competitive build.|
|S06|Lost Ark Souleater database|[source](https://lostark.wiki/database/classes/souleater-405)|Community current-looking snapshot, explicit Ark Passive and Leap descriptions; compare architecture not mix with old engravings.|
|S07|Lost Ark Academy Arcanist|[source](https://www.playlostark.com/en-gb/news/articles/arcanist-academy?language-picker=true)|Official 2022 historical normal/card and stacking/ruin routes.|
|S08|Diablo IV Spiritborn developer reveal|[source](https://news.blizzard.com/en-us/article/24107497/awaken-the-ferocity-of-a-new-class-spiritborn)|Official 2024 launch preview, four guardian skill groups, two Spirit Hall choices; not live values.|
|S09|Diablo IV 2.4 patch|[source](https://news.blizzard.com/en-us/article/24222917/diablo-iv-patch-notes-2-4)|Official historical patch demonstrates changed primary Spirit Hall and item support; don't merge with reveal.|
|S10|Last Epoch Falconer Skills|[source](https://support.lastepoch.com/hc/en-us/articles/46363186901019-Falconer-Skills)|Official 20 Feb 2026; companion action, physical nets, leap, Dive Bomb pre-impact interrupt partial refund, untargetable falcon.|
|S11|Last Epoch Falconer Skill Tree|[source](https://support.lastepoch.com/hc/en-us/articles/46363019656859-Falconer-Skill-Tree)|Official 26 Mar 2026; United Assault, Aerial Prowess, Talon Knives, Valkyrie and alternative modifier nodes. Not all picked together.|
|S12|Last Epoch Falconer Passive Tree|[source](https://support.lastepoch.com/hc/en-us/articles/46363397844123-Falconer-Passive-Tree)|Official Feb 2026; Ranger's Mark, Tailwind, Intuitive Connection, Coordinated Fade, selective transfer of attributes. Page has duplicate/mismatched names; use clearly identified nodes only.|
|S13|Last Epoch Runemaster Skills|[source](https://support.lastepoch.com/hc/en-us/articles/46363095981723-Runemaster-Skills)|Official 19 Feb 2026; sequence of elemental runes, Frost Wall age-dependent freeze, Runebolt sequence, Flame Rush charge.|
|S14|Last Epoch Runemaster Skill Tree|[source](https://support.lastepoch.com/hc/en-us/articles/46362196459675-Runemaster-Skill-Tree)|Official 26 Mar 2026; Immutable Order, Inscribed Patterns; alternative invocation specialization and mana cost/recharge. No rune system imported.|
|S15|GW2 Mirage|[source](https://wiki.guildwars2.com/wiki/Mirage)|Publisher-hosted community; Cloak, ambush and shatter choices, split modes. Not all grandmaster traits coexist.|
|S16|GW2 Infinite Horizon|[source](https://wiki.guildwars2.com/wiki/Infinite_Horizon)|Publisher-hosted community, in-game description and clone ambush behavior; not P24 authority.|
|S17|GW2 Specter|[source](https://wiki.guildwars2.com/wiki/Specter)|Hosted community; tether to ally, shroud kit, support traits and force generation limitations.|
|S18|GW2 Consume Shadows|[source](https://wiki.guildwars2.com/wiki/Consume_Shadows)|Hosted community; remaining shadow force and accumulated stacks govern exit heal/overheal barrier; mode-split.|
|S19|Black Desert Maegu original publisher preview|[source](https://blackdesert.pearlabyss.com/Asia/en-US/News/Notice/Detail?_boardNo=3556)|Official 2023; charm, knife, fox spirit, doppelganger and swap. Historical, not all current protection rules.|
|S20|Black Desert Maegu Awakening|[source](https://blackdesert.pearlabyss.com/Console/en-US/News/Notice/Detail?_boardNo=11289)|Official 2023 Console description; fans, closerange attack, fox eye, sweep, flank. Not a merged current succession/awakening build.|
|S21|Black Desert Woosa Awakening|[source](https://blackdesert.pearlabyss.com/TR/en-US/News/Notice/Detail?_boardNo=16566)|Official 2023; delayed flowers, tracking explosions, tome and brush, moon manifestation, alternative skill sequence. Embedded combat video exists but not watched.|
|S22|AFK Journey Ulmus|[source](https://www.prydwen.gg/afk-journey/characters/ulmus)|Community profile updated Oct 10 2026; retreat/rooted conversion and displacement synergy.|
|S23|AFK Journey Carolina|[source](https://www.prydwen.gg/afk-journey/characters/carolina)|Community profile Oct 10 2026; frozen field, finite snowball cycles and growth; conditional against actual control.|
|S24|AFK Journey Arden|[source](https://www.prydwen.gg/afk-journey/characters/arden)|Community profile Oct 10 2026; lightning cloud and per-target actual control resource.|
|S25|AFK Journey Lily May|[source](https://www.prydwen.gg/afk-journey/characters/lily-may)|Community profile Oct 10 2026; defensive reaction and Boss damage branch, ally boosts and flurry. R02 reference revisited as full kit.|
|S26|AFK Journey Odie|[source](https://www.prydwen.gg/afk-journey/characters/odie)|Community profile; poison focus, repeated normal/Triple Tap and execute specialization; no universal Boss execution imported.|
|S27|AFK Journey Sonja|[source](https://www.prydwen.gg/afk-journey/characters/sonja)|Community profile Oct 10 2026; two ally covenant, ramp/inheritance, multi-thrust and share/mitigation at progression; no exact formula import.|
|S28|AFK Journey Mikola|[source](https://www.prydwen.gg/afk-journey/characters/mikola)|Community profile Oct 10 2026; territory count advantage held for a duration, following support sphere, healing/ATK and enhanced ally-local damage.|
|S29|AFK Journey Dunlingr|[source](https://www.prydwen.gg/afk-journey/characters/dunlingr)|Community profile Oct 10 2026; both-side rule, mode-dependent offense and protection, ally exception and shortened duration on death.|
|S30|AFK Journey Harak|[source](https://www.prydwen.gg/afk-journey/characters/harak)|Community profile Oct 10 2026; feast mode/expiry consumes weakest eligible ally/enemy, kill refresh and capped gain. Source review calls victim random but skill block says weakest; use skill block, not conflicting review. No native friendly death permission.|
|S31|Dota 2 official 7.42 patch|[source](https://www.dota2.com/patches/7.42?l=dutch)|Official patch, Meepo Megameepo removed in this version, XP duplication concerns and carry/fling changes; historic example of clone rules changing, do not import or alter R24.|
|S32|AFK Journey Korin|[source](https://www.prydwen.gg/afk-journey/characters/korin)|Community profile Oct 10 2026; actual ally shield/reposition, distance-specific crit, capped max-HP-based follow-ups after nearby ally ultimate receipts. Review includes outdated early build advice and current lower rating; not meta evidence.|
## 3. Sixteen coherent kit/build modules
### B01 — Quỷ Cốc — chỉ pháp: phong mạch / thần mạch
**Source evidence (S01):** Source sample: 七星指/灵虚爆 exploit target 内虚; 封魔指/灵影指 consume self 开脉; 神脉指 activates spatial 脉息 left by eligible封脉. 冲虚指 alternatively uses actual resource loss. These are distinct selectable branches, not one simultaneous kit.

**Build engine and choices (research analysis):** Select target-debuff route OR self-buff route. Basic stays productive, active spends the relevant state, signature uses the selected payoff. For TMB research, consider a seal caster whose small attacks inhibit one eligible action, then actual seal traces become beam origins. Do not assume Chú Tu is literally 指法 or add new school. A direct-burst branch can work without spatial resource.

**Encounter fit (hypothesis, not measured):** B0: repeated eligible target state and focused rays potentially strong; if Boss rejects seal or resource loss, no fake credit, choose a non-control route. Q: several actual traces create crossfire and anti-cast opportunities. S: rapid small casts and mark consumption, not waiting long for setup.

**Real-time AI / choreography / boundaries:** Origin points light up, rays travel toward an actual center, end on expiry. AI selects current exposed line, not hidden future target. Root OFF, no global MP loss import, preserve family gates.

**Navigation:** K09 K10 K144 K165; source specificity is stronger than inventing new ID.

### B02 — Quỷ Cốc — quyền pháp: hộ thể và quyền kình
**Source evidence (S01):** Source sample: shield-consuming 崩山拳, orbiting projectile-blocking 金刚拳, shield shadow-based 霸王盾, and alternative incoming-damage-based 巨王拳. Source lists shield creation by particular basic attack affix.

**Build engine and choices (research analysis):** Choose shield retention for defense, spend shield for shock, or use pressure received for aggressive form. These are alternative loops; the shield spent to trigger offensive payoff is no longer available to absorb future pressure. No invisible damage calculation from offered capacity.

**Encounter fit (hypothesis, not measured):** B0: big real attacks test ability to remain alive, steady reserve useful; Q: projectiles and many incoming attacks favor orbit and guard, not unconditional win. S: direct fists and quick shield consumption may be more efficient than waiting for incoming damage.

**Real-time AI / choreography / boundaries:** Body guard stance→shield shadow→actual impact/consumption. Ultimate visually distinct from ranged palm. Counter AI checks shield/HP and actual threat before spending. Core and path HOLD.

**Navigation:** K14 K16 K81 K159 K100; retain R03 distinction count vs actual pressure.

### B03 — PoE2 Monk — Tempest Bell + Gathering Storm
**Source evidence (S02 S03 S04):** Build module: actual strikes earn Combo, deploy bell; attacks can hit bell to produce shockwaves, elemental states change wave effects, and a qualifying Gathering Storm can destroy bell for terminal wave and residual shocked ground. S02/S03 differ in cap/cadence after later patch.

**Build engine and choices (research analysis):** Coherent two policies: keep a resonator near durable priority and strike it for sustained waves, or consume it before enemies leave for a short powerful finish. Not an optimal full PoE gear guide; two core attack/active choices are verified. TMB equivalent could be an attackable nonperson resonator, not a summon or ordinary ward.

**Encounter fit (hypothesis, not measured):** B0: boss near bell over several contacts, sustained payoff. Q/pack: moving group or short target life can favor immediate detonation or ordinary attack. Weak against out-of-reach target, no valid recipient, or when direct attack has greater marginal value.

**Real-time AI / choreography / boundaries:** Place→ring with actual strikes→waves at actual position→optional break, terminal effect once. Need cadence, collision, object classification, friendly targeting and anti-loop authority. Auto should compare remaining useful pulse opportunities to direct attack; no manual perfect-input copied.

**Navigation:** K196 K197 K62 K159; actual self-owned object is new relation.

### B04 — Lost Ark Souleater — Full Moon versus Night's Edge
**Source evidence (S05 S06):** Historical official class: Ghast/Stygian/Deathlord group relationships. Full Moon invests in possession and a finite Deathlord burst; Night's Edge disables that form, builds an Edge gauge with Deathlord actions and then temporarily disallows them while empowering Ghast. Later Ark Passive adds alternate finisher/longer state choices; do not combine historical and later numbers.

**Build engine and choices (research analysis):** Two reference configurations from same school: one saves large strikes for short form; another alternates groups for sustained pressure. Their basic/default work fills idle windows but is not described as a new ordinary attack mechanic in S05. Upgrade should change play rhythm, not make both run same action list with one higher multiplier.

**Encounter fit (hypothesis, not measured):** B0: long stationary vulnerable target good for concentrated burst if timing fits; sustained branch avoids wasting entire burst when boss becomes unreachable. Q: opponent can peel during prep or break contact; rapid burst and sustain serve different roles. S: shorter cycle may be preferable; these are TMB transfer hypotheses, not Lost Ark PvP rankings.

**Real-time AI / choreography / boundaries:** Reaping/slashing base→visible transformation/locked category→high impact→return. AI must honor phase, not cast disabled group or indefinitely hoard. No Deathlord reset, mana or new possession gauge imported; all current F07/M17 gates preserved.

**Navigation:** K204 K122 K123 K184.

### B05 — Lost Ark Arcanist — Emperor versus Empress
**Source evidence (S07):** Historical official profile: normal skills feed card deck, stacking skills place stacks, ruin skills exploit them. Emperor strengthens deck route and adds an area-impact card; Empress strengthens fully stacked ruin payoff and supports resources.

**Build engine and choices (research analysis):** Compare uncertain card opportunities and deliberate target setup, not attack power alone. In TMB analogue a talisman caster might favor prepared rotating charms versus precise ấn ký consumer. Basic actions remain productive during unavailable signature. Keep one deck-style local state only if later authorized; no random draw required.

**Encounter fit (hypothesis, not measured):** B0: one durable target can maintain and spend its own stacks; Q: area card can be valuable against groups but uncertain readiness can miss opportunity. Pack: target turnover can waste stack investment. Not current raid DPS ranking.

**Real-time AI / choreography / boundaries:** Distinguish stack visible over target from held card/state on caster. On commit choose actual legal consumer; no cross-gen stack transfer. No card/economy/extra skill slots.

**Navigation:** K02 K09 K25 K47 K50; mostly integrates known mechanisms into two contrasting builds.

### B06 — Diablo IV Spiritborn — guardian combinations
**Source evidence (S08 S09):** Historical reveal: Jaguar speed/multistrike, Gorilla protection/retaliation, Eagle mobile strikes, Centipede poison; selected Incarnate skills have passive and active. Primary spirit adds a tag and benefit to skills, secondary can reinforce or complement; example Gorilla primary/Jaguar secondary ties shield/thorns to kill/Boss-hit attack cadence. Other documented key passives consume vulnerability or poison. 2.4 changes show versions differ.

**Build engine and choices (research analysis):** Study coherent paired choices, not copying all four guardians: Guardian A sets default identity, B supplies complementary conditional support. A sturdy melee build can use ordinary pressure to generate defensive receipts; a poison caster uses buildup and consumption. Same source tag cannot accidentally multiply all passive triggers; Root OFF and no school mixing authorized.

**Encounter fit (hypothesis, not measured):** B0: dual kill/Boss-hit progression useful, defense supports uptime. Q: area/retaliation/poison propagation roles; S: high kill rate helps speed branch. If incoming pressure or actual hit opportunities absent, protector/retaliation payoff changes.

**Real-time AI / choreography / boundaries:** Manifest guardian claw/impact or shield; ultimate spirit can protect an area or attack line. Do not duplicate spirit and owner actions, no retag all skills in TMB, no Spirit Hall/equipment economy. Actual trigger graph must bound compounded outputs.

**Navigation:** K66 K74 K118 K137 K195; selection tag example high-risk HOLD, not new element law.

### B07 — Last Epoch Falconer — owner/pet joint actions
**Source evidence (S10 S11 S12):** Falconry is passive companion + active order; falcon is untargetable in source. Aerial Assault carries owner then bursts; Dive Bomb has delayed area impact and partial refund if interrupted before impact; Net has different Boss response. Aerial Prowess/United Assault couple actual crit or bow/throw hit to next action, with selected pet-specific inheritance and instant-cast tradeoff.

**Build engine and choices (research analysis):** Sample coherent owner/pet module: choose bow/throw hit synergy for Dive Bomb, use falcon mobility/support, select passive transfers rather than full owner stat copy. Alternative spear Valkyrie leap or trap build changes actual role; not all nodes equipped together. Target module only, not an optimized full passive tree.

**Encounter fit (hypothesis, not measured):** B0: sustained owner contact feeds companion's high-value committed hit; Q: projectile or net/area pressure, position and delayed impact. S: shorter commands and traps can clear enemies. Enemy moving away during dive means miss, not automatically refundable. P24 is a killable clone, not this falcon.

**Real-time AI / choreography / boundaries:** Bird physically carries owner, rises, dives, impact; reserve owner action and companion command clearly. AI distinguish actual source unavailable, pre-impact interruption and completed miss. Core/actor/gear/scheduler HOLD.

**Navigation:** K206 K207 K121 K54 K36.

### B08 — Last Epoch Runemaster — linh văn có thứ tự
**Source evidence (S13 S14):** Runebolt emits fire/lightning/cold sequentially; direct elemental use or channel interval earns ordered runes; Runic Invocation spends sequence to choose effect. Immutable Order alternative uses elemental skill positions, Inscribed Patterns gives held-rune passive. Flame Rush gains terminal power while slower, Frost Wall has age-based entry freeze with Boss exception.

**Build engine and choices (research analysis):** Two module policies: flexible actual sequence chooses next invocation vs deterministic preconfigured recipe. Holding a rune can be useful, not always optimal to spend immediately. In TMB study pre-fight selected spellcraft pattern and real-time legal combo, no universal MP or 27 copied recipes. Only choose allowed family outputs.

**Encounter fit (hypothesis, not measured):** B0: deterministic focus and long actual contact, wall control may deny; Q: choose defensive, area and zone variants by actual geometry. S: fast predictable recipe can avoid planning overhead. Flexible branch harder for AI, deterministic branch may sacrifice adaptability.

**Real-time AI / choreography / boundaries:** Show ordered glyphs above caster, consume on actual commit, wall state with true age and expiry. AI precompute few legal recipes from equipped skills, no extra slot/casts. Root OFF and no retag/native mastery change.

**Navigation:** K198 K205 K44 K62 K53.

### B09 — GW2 Mirage — illusion pressure vs shatter
**Source evidence (S15 S16):** Mirage Cloak replaces ordinary dodge roll and briefly opens ambush; Infinite Horizon makes illusions share cloak and use ambush. Other trait options relate shatter to vigor, mirrors, damage or recovery; mutually exclusive choices cannot all be selected.

**Build engine and choices (research analysis):** Choose clone-preserving synchronized pressure OR consume illusions for a distinct shatter payoff. Owner's real action and clone's own actor action separate; shatter changes availability. TMB research is a comparison of identity types only, never permission to attach skill casting to P24 clones.

**Encounter fit (hypothesis, not measured):** B0: maintain real contact for sustained illusion pressure, or burst when valid. Q: repeated separate sources create targeting difficulty; shatter opens decisive moment, no guarantee. Pack: consumption might waste remaining clone value on dead target. Actual enemy/illusion source rules differ per game.

**Real-time AI / choreography / boundaries:** Ambush stance→each actual valid illusion action; shatter visual corresponds to actual consumption. Do not count clone VFX as more actors; no R24 modification, no copying GW2 invulnerability or unlimited stealth.

**Navigation:** K208 K31 K64 K121; P24 exact, no automatic clone skills.

### B10 — GW2 Specter — shadow combat becomes ally protection
**Source evidence (S17 S18):** Siphon can choose ally/enemy; shroud tethers ally and changes skills; selected Consume Shadows accumulates stacks while in shroud and spends remaining force on exit healing and excess barrier. Certain force producers do not work in shroud.

**Build engine and choices (research analysis):** A complete hybrid module: enter to fight and support a selected ally, choose how long to keep changed kit, then exit for team protection. Remaining reserve is an opportunity cost: consuming it on exit competes with staying in form. This is not merely an attack spell with +heal.

**Encounter fit (hypothesis, not measured):** B0: can protect team before dangerous wave; Q: peel or rescue before lethal focus. S: unnecessary defensive buildup may reduce throughput. Duel: less allied value. These are reference fit, not GW2 meta claims.

**Real-time AI / choreography / boundaries:** Visible tether, shroud silhouette, exit pulse. AI estimates actual ally deficit/threat and remaining reserve; no omniscience or repeated heal loop. No temporary extra HP bar or resource system imported.

**Navigation:** K22 K30 K51 K122 K124; exit conversion depth.

### B11 — Black Desert Maegu — hồ ly, mồi nhử và thức tỉnh
**Source evidence (S19 S20):** Original publisher describes ranged charm, knife approach, fox-spirit cooperation, deceptive double and position exchange. Separate Awakening uses twin fans, close-range foxfire claws/sweep, flank/rear approach. Publisher gives a manual PvE combo, not an auto AI script.

**Build engine and choices (research analysis):** Contrast midrange deception and close-range agile sweeping. A noncombat decoy can create a tactical position anchor without receiving true clone attack rights. High-tier transformation can change weapon silhouette and reach; not all original/awakening attacks automatically coexist. Source does not establish all passive details; don't invent them.

**Encounter fit (hypothesis, not measured):** Q/duel: misdirection and angle choice useful; B0: decoy acquisition value may be absent, direct close-range combo still useful if legal. S: sweep and tracking approach. Counter: legal destination lost or boss moves; no arbitrary teleport through walls.

**Real-time AI / choreography / boundaries:** Charm throw→approach knife; fox silhouette→swap; awakened fan dance→claw sweep. Only described, no video frame analysis. Distinguish decoy/manifestation/true clone, keep P24 exactly.

**Navigation:** K210 K12 K37 K70 K122.

### B12 — Black Desert Woosa — âm hoa và tử địa
**Source evidence (S21):** Publisher Awakening preview: soul tome and brush produce netherworld flowers as mines or timed/tracking attacks; Blooming Death gathers power for lateral release, Moonlit Blast summons exploding flowers, with branching PvE sequence.

**Build engine and choices (research analysis):** Reference caster module: basic/direct cast controls a lane, delayed mines control future routes, later release gathers power. Alternative direct lateral release for single target versus several prepared bloom zones. No claim about unlisted passive/gear nodes; source only describes primary skills and combo.

**Encounter fit (hypothesis, not measured):** B0: place delayed attacks where boss actual targetability and location make them useful; Q: mines force positioning, tracking branch pressures movers. Pack: delayed explosion may miss already-dead trash; shorter direct cast useful.

**Real-time AI / choreography / boundaries:** Tome inscriptions→flowers grow→bloom or chase→explosion/cleanup. AI should not put all delayed skills on dying mob; observe safe legal placement, no perfect prediction. No world terrain or new summon actor.

**Navigation:** K209 K112 K144 K160; source shows artistic identity, not captured frames.

### B13 — AFK Journey control team — Ulmus / Carolina / Arden
**Source evidence (S22 S23 S24 S25):** Ulmus extends an eligible displacement and changes self shield/regeneration when rooted. Carolina's snowballs require controlled recipients; cycling them upgrades output. Arden gains resource from actual control, lightning cloud exploits controlled enemies. Lily May is a documented counter-type example, not mandatory team member.

**Build engine and choices (research analysis):** Analyze a three-role core, not a tested 5/6-member team: controller/extension, control consumer, lightning consumer. First legal displacement/control opens both damage engines under their own cooldowns. This is an alternative to all members providing generic AoE. TMB hypothetical weak target group can be controlled while focus caster hits boss separately.

**Encounter fit (hypothesis, not measured):** Q and S: high opportunity if enemies accept displacement/control; B0: denial of CC removes both passive producers, so entire build can fail even with adequate individual DPS. This weakness is legitimate; not every group skill needs a Boss damage fallback. B+: useful on adds, report boss HP separately.

**Real-time AI / choreography / boundaries:** Show displacement receipt, root extension, actual projectile and lightning impact; cannot treat resisted status as admitted. AI avoids repeated overlapping control without purpose, can attack nonimmune add. No game ratings asserted as TMB results.

**Navigation:** K20 K63 K65 K167 K195; reject indefinite team CC loop and energy port.

### B14 — AFK Journey Boss module — Odie / Sonja / Mikola / Lily May / Korin
**Source evidence (S25 S26 S27 S28; optional S32 below):** Odie focuses poison target and strengthens poison via normal/Triple Tap; Sonja links two allies and grows covenant, multi-thrust; Mikola supports in a contested arena and following sphere; Lily May has separate Boss reaction damage, ally-buff growth. Korin adds distance-dependent passive and ally-ultimate-enabled bounded HP-based attacks (see S32).

**Build engine and choices (research analysis):** This is a role-compatible example roster constructed for research, NOT verified current meta lineup. Compare sustained focus, group support, counter-burst and rescue. Odie's execute and other HP-based damage are bounded by actual external rules; no TMB Boss execute. Sonja placement, Mikola actual region and Korin distances may conflict, so do not assume synergy just because descriptions look good.

**Encounter fit (hypothesis, not measured):** B0: a long-lived target and actual buff/position windows give many opportunities. Q: fragile damage dealer or support can be sniped; count-contest and covenant can fail; focus on protecting actual carry. S: kill transfer, quick retarget and short burst more valuable than long ramp.

**Real-time AI / choreography / boundaries:** Display focus poison, covenant links, sphere and actual follow-up. AI must preserve safe position and select heal based on actual deficit; no automatic 100% uptime. Existing TMB 6-member party and 3×3 rules unchanged.

**Navigation:** K74 K75 K76 K92 K201 K202; quantitative compatibility not tested.

### B15 — AFK Journey Dunlingr — rule-setting counter-build
**Source evidence (S29):** Preselect spellbind (no ultimates) or curelock (no healing others) for eligible units on both sides. Shockwave and own shield conditions change by mode. Progression exempts one ally, death shortens remaining law.

**Build engine and choices (research analysis):** Complete strategic identity: pick law then choose allies who need the restricted action less. Use separate ordinary attacks and nonblocked skills, not an extra universal +ATK. Exemption is limited, not permission to ignore every status. TMB candidate would be a specialist Chú/Phù/Trận capstone question only, no approved school edits.

**Encounter fit (hypothesis, not measured):** Q: strongest when enemy relies much more on the law-restricted behavior than ally. B0: if Boss exempt, self-side restriction can be actively harmful. S: enemy may not use that behavior, so wasted. Counter: protect a permitted carry, use ordinary/nonrestricted attacks, or defeat law caster if lawful.

**Real-time AI / choreography / boundaries:** Bell opens rule with clear icon on affected units; separate exception icon and actual duration. AI cannot change rule after seeing hidden enemy choices. Such strong field law needs explicit Core/Boss/status permission, mode and fair counterplay.

**Navigation:** K199 K200 K116 K45; high-value but HOLD.

### B16 — AFK Journey Harak — mạnh lên bằng cái giá phải trả
**Source evidence (S30):** Feast mode increases offense; qualifying defeat/assist refreshes duration. Expiry may consume the weakest eligible non-summoned unit on either side, under enemy HP gate; growth receives bounded victim-derived benefit. Multi-hit ultimate and pursuit complete aggressive kit. Source review conflicts on victim random vs weakest; use skill block only.

**Build engine and choices (research analysis):** Research lesson: a high-power form can carry real exit risk, and death can create a separate event from ordinary kill. But persistent TMB disciples have long-term value and Save identity. Reject automatic consumption of actual allied disciples, permanent stat theft, forced friendly kills, and importing extreme invulnerability. Softer study questions: fatigue, lose stance, consume lawful temporary reserve, or lose access to a family until recovery.

**Encounter fit (hypothesis, not measured):** S/Q: enemy defeat can maintain form; B0 no adds, refresh may fail, so dangerous cost unless alternate legal producer. Do not treat a self-destructive composition as general optimal game design. Counter: deny defeat, survive power window, protect low-HP ally. Actual TMB death/loot unchanged.

**Real-time AI / choreography / boundaries:** Show escalating form, remaining duration, clear exit/recovery; not every angry blade needs self-harm. Study only, no death authority.

**Navigation:** K203 K04 K21 K23 K58; anti-pattern ledger.

## 4. New reference patterns, deduplicated against R01–R06
N new event or architecture category relative to prior archive, R refinement, not actual skill. H/I/T = Nhân/Tiên/Thần affinity, not assigned realm. S/Q/B0/B+/D = pack/group PvP/Boss without adds party/Boss with adds/duel. H/M/C/L = high/medium/conditional/low potential; not measured rank.
|ID|Pattern|Type|Sources|Related|Real-time event structure|Tier|S Q B0 B+ D|Tradeoff and authority|
|---|---|---|---|---|---|---|---|---|
|K196|Công kích trực tiếp pháp bảo của chính mình|N|S02 S03|K159 K172 K195|An eligible committed attack intersects allied owned object; paid object's shock response is separate from ordinary damage, status on object may modify that response.|I/T|M H H H M|Only objects explicitly interactive; attacks can trade enemy contact for area output. No automatic target/kill/proc permission, no infinite self-hit recursion.|
|K197|Kết thúc sớm vật thể để đổi loại hiệu ứng|R|S04|K31 K137 K160|One lawful release consumes surviving deployable once and emits distinct stronger terminal packet and/or residual field.|I/T|H H H H M|Keep sustained pulses versus immediate burst; retire remaining budget. Death/recall/expiry/consumption distinct; no double finish.|
|K198|Tuổi của trận địa quyết định hiệu quả khi địch đi vào|N|S13|K18 K139|Record field birth, admission threshold and contact age; earlier/later entry may yield different status effect.|I/T|M H C H H|Rewards preparation and placement, not passive aura alone. Tier/status gating; no import of actual Frost Wall duration or Boss control.|
|K199|Luật chiến trường ràng buộc cả hai phe|N|S29|K20 K45 K116|Pre-fight choice applies a typed restriction to eligible units of both teams for finite interval; caster life affects duration per contract.|T|L H L C H|Real strategic opportunity cost; may harm own side. Only study if explicit law/permission; no universal silence, no Root/Boss override.|
|K200|Miễn trừ một đồng đội khỏi luật chung|R|S29|K22 K156 K199|Specific valid ally chosen by stable role/position rule receives exception to same authorized restriction.|T|L H L C M|Single eligible exemption, does not grant immunity to other statuses. Death/invalidation and no retarget abuse.|
|K201|Thừa hưởng sức mạnh đã tích khi liên kết tan|N|S27|K09 K40 K93|An authored ally covenant grows while valid; upon terminal condition, remove its prior grant and transfer defined accumulated portion to owner once.|I/T|M H H H M|Different from kill-stack or stat theft. Avoid rewarding deliberate loss of persistent disciples; no duplication of buffs, no permanent gain.|
|K202|Hai phe tranh quyền kiểm soát trận địa theo hiện diện|N|S28|K18 K24 K40 K116|Count eligible occupants of each side; a sustained advantage for defined time grants control of local field and its benefit.|I/T|M H H H L|Opponent can contest; no instant flipping every tick. Need actor classes, ties, owner death/expiry and actual region. Boss ecology separately authorized.|
|K203|Trạng thái mạnh đi kèm nguy cơ mất kiểm soát khi hết hạn|R|S30 S01|K21 K23 K39|A powerful temporary form has explicit exit cost when renewal opportunity fails; external Harak can devour ally or enemy.|I/T|H H C H H|Do not implement forced death of trained disciples, friendly execution, or loot/EXP from allies. Study only softer costs, fatigue or loss of form if later permitted.|
|K204|Hai build dùng hai vòng trạng thái loại trừ nhau|N|S05 S06|K21 K25 K50 K122|One spec enters finite burst form; alternative spec disables that form and shifts between groups with one group temporarily unavailable.|I/T|H H H H H|Not merely different scaling. Explicit legal groups, exit and recharge; no free global reset or extra slots.|
|K205|Chuyên tinh cố định thứ tự pháp quyết thay cho thứ tự cast|R|S13 S14|K34 K44 K153|One choice produces ordered rune recipe from actual sequence; alternative predefines recipe from selected skill arrangement.|I/T|H H H H H|AI predictable combo vs adaptive choice. No arbitrary extra spells or elemental retag (Root OFF), existing learned slots unchanged.|
|K206|Kế thừa có chọn lọc thuộc tính chủ cho linh thú|R|S11 S12|K28 K33 K89 K174|A specified pet action receives only declared subset of owner stats, not all attributes and effects.|I/T|H H H H H|Build owner/companion interaction; no R24 change, no double count weapon stats or recursive buff. Gear/Core/actor HOLD.|
|K207|Hoàn trả một phần chi phí nếu chiêu bị ngắt trước va chạm|N|S10|K12 K26 K67|Commit creates cost and pending impact; authorized pre-impact interruption can refund limited portion, while actual miss/settled impact does not by default.|I/T|M H H H H|Useful for long signature fairness, not automatic full refund. Need deny reason and exact phase. No CD or mana changes authorized.|
|K208|Chủ và phân thân cùng nhận cửa sổ đòn đặc biệt|R|S15 S16|K28 K54 K64 K121|A real owner state grants each eligible independent illusion one separately limited ambush opportunity.|T|H H H H H|Requires actual actor availability and contact. P24 explicitly frozen; no new active, crit/proc or life for clones in TMB.|
|K209|Trận nhãn truy địch hoặc đợi đủ điều kiện mới nổ|R|S21 S11|K18 K27 K132 K151|Deployable can be stationary mine, delayed detonation or target-tracking path under preselected behavior; terminal actual contact determines payoff.|I/T|H H M H M|Different from static periodic field. No homing every trap by default, no invisible detonation after expiry, cap/path HOLD.|
|K210|Doppelganger để đánh lạc hướng và đổi vị trí, không phải DPS clone|R|S19 S20|K19 K28 K37 K129|Authored decoy anchors misdirection and possible legal position swap; separate weapon/awakening branch changes close-range kit.|I/T|M H C H H|Do not merge with R24 or grant blanket invulnerability. Legal swap/path, target mask and actor definition HOLD.|
|K211|Nội tại gắn với vị trí một kỹ năng trong bộ công pháp|N|S12|K33 K89 K181|Chosen skill slot/family receives one authored on-use passive, independent of all other skills' eligibility.|H/I/T|H H H H H|Useful case of role-specific passive attachment, not new slot law. Avoid changing physical layout to gain unintended effect; use stable family ID if ever studied.|
Additional source design lesson S31: exact clone capabilities are version-specific. Meepo patch removed a merge form and revised experience/carry rules; demonstrates why independent actor classification, kill/death, gear and XP permissions matter. Do not apply new clone actions, XP penalties or carry/throw to R24.
## 5. Cross-build comparison by tactical opportunity
|Case|S|Q|B0|B+|D|Strongest reason / failure|
|---|---|---|---|---|---|---|
|B01 seal/ray|M|H|C|H|H|Target status and spatial trace; tier rejection can deny engine|
|B02 shield fists|H|H|H|H|H|Actual defense and shield spending; never count used shield twice|
|B03 resonator Monk|M|H|H|H|M|Stable contact near object; poor when both caster and target leave area|
|B04 Souleater burst/sustain|H|H|H|H|H|Burst window vs alternating skill groups; phase miss or occupied action|
|B05 card/ruin|M|H|H|H|H|Persistent target mark vs deck-based area; target loss/variance|
|B06 Spiritborn guardian|H|H|H|H|H|Distinct primary/secondary engine; feedback amplification risk|
|B07 Falconer|H|H|H|H|M|Actual owner/pet action and delayed dive; source/geometry/interrupt|
|B08 Runemaster|H|H|H|H|H|Deterministic or flexible sequence; inappropriate recipe or absent target|
|B09 Mirage|H|H|H|H|H|Maintain vs consume illusions; genuine clone availability|
|B10 Specter|M|H|H|H|C|Hybrid support/shroud exit; wasted healing on healthy allies|
|B11 Maegu|H|H|C|H|H|Angle/deception vs awakening direct sweep; decoy ineffective for some enemies|
|B12 Woosa|H|H|M|H|M|Delayed flower geometry; moving boss or trash dies too early|
|B13 control core|H|H|L|H|C|Actual control needed; entire engine weak if boss resists|
|B14 sustained Boss module|M|M|H|H|L|Actual focus, support and position; no verified roster synergy|
|B15 rule-setting|L|H|L|C|H|Enemy reliance exceeds own; harmful when Boss exempt|
|B16 risky feast|H|H|C|H|H|Defeat renewal; high cost if no kills, friendly death rejected in TMB|
H does not mean equivalent strength in all H modes; it indicates plausible opportunity. For sources without PvP or distinct Boss mode (Last Epoch/Poe source modules), Q/D are original TMB applicability hypotheses, not claims the external games have viable PvP. Explicitly separate source mechanics from transfer. 
### 5.1 Four comparisons that matter more than a list of buffs
- **Sát focus vs quần pressure:** B04 burst window, B05 target stacks, B14 poison focus suit durable priority. B03 resonator/B12 flowers/B13 control suit enemies actually concentrated. A skill can be strong in both but should have clear different branch or opportunity.
- **Protection vs offense:** B02 uses shield as retained defense or spent power; B10 uses remaining form reserve for actual allied protection. A support signature can be as important as a damage signature. Losing mitigation to gain burst is not free.
- **Summon identity:** B07 source falcon untargetable and commanded, B09 real illusions have separate ambush behavior in their game, B11 doppelganger anchors position and confusion. B03 bell is neither a disciple nor a pet. Do not collapse these into one clone template; R24 exact.
- **Control vs control payoff:** B13 needs actual status; B15 restricts both teams, B01 consumes marks or resource denial. Q can favor specialization, B0 may favor direct or different trigger. Boss immunity is not a bug that every skill must bypass.
## 6. Real-time AI: skill-policy contracts, not manual rotations
Each policy example is research, not implementation or D14 selection:
|Policy|Observation|Lawful choice|Denial/fallback|
|---|---|---|---|
|AP01 focus/ramp|Current target alive/valid and remaining exposure|Maintain actual contact while target state valuable; use focused finisher if ready|Retarget on actual invalidation; no fake inherited stacks|
|AP02 object engine|Object owned/active, actual reachable enemy nearby|Choose direct hit vs object strike vs early consume based on available paid contact|If object retired or no contact, ordinary attack|
|AP03 phase build|Current form and allowed family, real timer|Choose appropriate ready group; no use of disabled family|When form expires return normal, preserve cooldown|
|AP04 pet commander|Actual companion action state and target location|Use own attack/setup or legal pet command, not both full action budgets blindly|No phantom pet action if missing/denied|
|AP05 recipe|Ordered actual states and equipped allowed family|Select available deterministic recipe or limited adaptive branch|If required state missing, useful base spell, no invented element|
|AP06 team control|Actual admitted displacement/CC, target tier|Prioritize controlled valid target for consumer and avoid redundant control|Boss rejects status → normal legal damage or add targeting|
|AP07 field rule|Known own build and observed legal opponent traits before battle|Commit chosen law; act within it; allow predeclared exception|No switching from hidden information, no forbidden ally action|
|AP08 risk form|Current expiry, eligible real renew event, allies at risk|Use useful aggression during finite window; allow safe exit if authored|Never deliberately kill persistent ally; no false kill/loot|
|AP09 rescue exit|Actual threatened ally and current support reserve|Retain form or exit for meaningful heal/barrier|If no valid ally need, don't spend merely because ready|
AI can be simple and still express style: choose among already learned lawful families at actual decision point, no exact future damage/position oracle, no forced turn, no global timing change. R05 AI01–08 still prior reference, these are case-specific policies only.
## 7. Choreography and high-level cultivation reference
Three-stage identity across existing realm gates (illustrative, no new ranks): Nhân establishes the weapon action and clear purpose; Tiên changes the way the weapon/state is expressed (projection, residue, linked field, controlled spirit); Thần gains a recognizable signature that can reshape a real encounter (giant object, form, co-op burst, rule-setting or protective intervention). High power does not always need 5+ setup conditions. An independent direct heavenly strike can be iconic. Different weapons must still look and feel different. 
|Build family|Nhân cue|Tiên cue|Thần cue|Contact/state fidelity|
|---|---|---|---|---|
|Kiếm/thương/đao|Actual thrust/cut/sweep|Projection, held/returned weapon, real attack path|God weapon changes form, converges or cleaves|No extra contacts from every decorative blade|
|Quyền/chưởng|Bodily punch vs projected palm|Visible guard or force carried through space|Resonator/giant fist/palm shock or protector avatar|Object pulse requires actual paid hit or defined timed action|
|Phù/chú/trận|Rune, stamp, local ward|Ordered traces, delayed bloom, linked seal|Large field or law with own-team cost/exception|Mark/boss status/area active state shown honestly|
|Cung/triệu hoán|Arrow path, one companion action|Command, delayed dive, selective cooperation|Divine creature manifestation or coordinated release|Separate projectile, pet and nonactor; real actor count|
|Hộ pháp|Guard/aid actual ally|Linked field or temporary altered stance|Team-saving manifestation, reserve spent on exit|Actual prevented/healed HP vs offered value|
Do not use field-wide graphics as proof of hit count. Relevant native cap3 remains. No captured video, animations, sprite assets, new VFX or runtime tests. Need actual footage timing review later if accessible. Manual game button sequences not used as auto AI.
## 8. Six executed isolated reference examples
Numbers illustrative and not TMB parameters or evidence of actual game balance:
1. Resonator contract K196/K197: four reserved pulses, .5s cadence, legal own hits, child denied, early consume once, duplicate/after-terminal denied. Output [{"t":0,"k":"ownHit","paid":true,"end":false,"remaining":3,"retired":false},{"t":0.25,"k":"childHit","paid":false,"end":false,"remaining":3,"retired":false},{"t":0.5,"k":"ownHit","paid":true,"end":false,"remaining":2,"retired":false},{"t":0.75,"k":"ownHit","paid":false,"end":false,"remaining":2,"retired":false},{"t":1,"k":"ownHit","paid":true,"end":false,"remaining":1,"retired":false},{"t":1.25,"k":"consume","paid":false,"end":true,"remaining":0,"retired":true},{"t":1.5,"k":"ownHit","paid":false,"end":false,"remaining":0,"retired":true},{"t":1.75,"k":"consume","paid":false,"end":false,"remaining":0,"retired":true}]. Actual pulses 3, terminal 1; remaining rights retired. This is not PoE2 actual cap or cadence.
2. Territory K202: sample observation frames with three seconds uninterrupted advantage and chosen tie-retains-controller policy. [{"t":0,"a":3,"b":2,"candidate":"A","control":null},{"t":1,"a":3,"b":2,"candidate":"A","control":null},{"t":2,"a":2,"b":2,"candidate":null,"control":null},{"t":3,"a":3,"b":2,"candidate":"A","control":null},{"t":4,"a":3,"b":2,"candidate":"A","control":null},{"t":5,"a":3,"b":2,"candidate":"A","control":null},{"t":6,"a":3,"b":2,"candidate":"A","control":"A"},{"t":7,"a":2,"b":3,"candidate":"B","control":"A"},{"t":8,"a":2,"b":3,"candidate":"B","control":"A"},{"t":9,"a":2,"b":3,"candidate":"B","control":"A"},{"t":10,"a":2,"b":3,"candidate":"B","control":"B"}]. Tie resets candidate timer; A at t6, B at t10. This is not AFK exact arena behavior in ties.
3. Law K199/K200: [{"side":"A","kind":"basic","id":"a1","denied":false},{"side":"A","kind":"ult","id":"a2","denied":false},{"side":"A","kind":"ult","id":"a3","denied":true},{"side":"B","kind":"ult","id":"b1","denied":true},{"side":"B","kind":"ult","id":"b2","denied":true},{"side":"B","kind":"heal","id":"b3","denied":false},{"side":"B","kind":"ult","id":"boss","boss":true,"denied":false}]. A has one denied ultimate and one exempt permitted; B two denied, boss exempt; net denied counts are not net damage, cannot infer winner. If A relies on its denied signature more than B on two, restriction may hurt A.
4. Covenant K201: existing hypothetical grants A30/B30 transfer to owner once, no duplicate receipt. [{"e":"A-defeat","transferred":60,"grants":{"A":0,"B":0,"owner":60}},{"e":"duplicate-close","transferred":0,"grants":{"A":0,"B":0,"owner":60}},{"e":"B-defeat","transferred":0,"grants":{"A":0,"B":0,"owner":60}}]. Mathematical conservation only; actual source Sonja termination rules not imported.
5. Burst vs sustain K204: with hypothetical contact windows 2/4/6/8s, committed heavy hits500 at1/2.5/4s vs steady220 every second, no mitigation or movement. [{"window":2,"burst":500,"steady":440},{"window":4,"burst":1500,"steady":880},{"window":6,"burst":1500,"steady":1320},{"window":8,"burst":1500,"steady":1760}]. Timing changes relative payoff; not Lost Ark numbers or proof a mode is superior.
6. Interrupted signature K207: hypothetical payment100, 40% partial refund only before impact, distinct denied-before-commit and completed miss. [{"e":"denied-before-commit","netPaid":0},{"e":"interrupt-before-impact","netPaid":60},{"e":"miss-after-release","netPaid":100},{"e":"hit","netPaid":100},{"e":"duplicate-interrupt","netPaid":0}]. Last Epoch reference uses a different amount; no refund system authorized. Duplicate event has no extra effect. Not a scheduler proof.
## 9. Research synthesis and rejection ledger
What is actually new beyond R06: intentionally attacking own deployable as paid engine, field age affects entry payoff, two-sided battlefield law, covenant termination inheritance, territory contest, mutually exclusive phase cycles, pre-impact partial refund, and passive assignment to one selected skill. Other items are refinements, not new fundamental families. No arbitrary count increase beyond these needed. 
Highest-value conceptual combinations to retain: (a) whole martial loop with a passive changing action type and a meaningful signature (B01/B02/B04/B08); (b) strong resonator/formation with actual spatial participation (B03/B12); (c) actual owner-companion cooperation distinct from clone/decoy (B07/B09/B11); (d) meaningful support and rule-based counters (B10/B13/B14/B15); (e) exceptional power with understandable opportunity cost (B16; reject actual allied death). 
Reject forced friendly execution in TMB, unconditional Boss executes, auto copying full character kit, indefinite crowd-control lock, global all-skill retag/recharge, extra-turn analogies and stacking all mutually exclusive source traits. Also reject overconstraining every skill until boring; a powerful high-tier attack may just be a powerful direct effect with an appropriate geometry and cast. Some weak modes are intentional; some skills deserve alternative actual trigger, not fake kill/CC.
### 9.1 Remaining evidence gaps
We still lack full tested real-time build playback, exact animation frame timings, empirical Boss/Q performance and complete gear/affix trees for all cases. Some cases are modules rather than full character sheets; source materials do not expose every detail. Build research is not a claim to know all games. Next research should prioritize selected deep questions with strong sources: cultivation sect-specific passives/complete kits, legendary choreography footage if accessible, actual autonomous fight cases, strong direct high-tier skills without obligatory meter, class-specific counter/AI examples and distinct build constraints. No automatic V5/SAS50; keep learning under explicit owner scope. 
No changes outside this reference and skills checkpoint. No new IDs in native content, no school modifications, no runtime/Save/CI/VFX/merge. 
