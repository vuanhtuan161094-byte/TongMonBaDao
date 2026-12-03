// R6 OFFLINE DESIGN SIMULATOR ONLY. No Godot imports, no gameplay or EXP changes.
import {rootStats} from './D16_SKILL_EVENT_MODEL_R4_REFERENCE_20261203.mjs';
import {selectTargets,lineagePolicy} from './D16_COMBAT_INTEGRATION_R5_SPATIAL_GATE_REFERENCE_20261203.mjs';
import {moveR6} from './D16_COMBAT_INTEGRATION_R6_MOBILITY_P1_REFERENCE_20261203.mjs';
import {makeReplayState,resolveSpecial} from './D16_COMBAT_BUILD_SPECIAL_EVENT_REPLAY_R4_20261203.mjs';
import {equipmentModifiers,applyChannelModifiers} from './D16_COMBAT_BUILD_MODIFIER_EVENT_REPLAY_R4_20261203.mjs';
export function createR6Model(api,catalogue,lineageRows){
 const clamp=(x,a,b)=>Math.min(b,Math.max(a,x)),dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y),cycle={metal:"wood",wood:"earth",earth:"water",water:"fire",fire:"metal"},support=s=>["heal","guard","cleanse","shield","attack_buff"].includes(s.effect),passive=s=>["passive","innate"].includes(s.slot),pair=new Map(lineageRows.flatMap(p=>[[p.a,"a"],[p.b,"b"]]));
 const effectFactor=(a,s)=>a.rootEffects?.[s.effective.element]||1;
 const core=(r,f,p)=>1.65**(r-1)*1.03**(f-1)*(1+.0005*p);
 function makeActor({id,team,realm=1,floor=1,x=0,y=0,stats={},roots={},potential=0,flat={},skills=[],equipment=[],specials=[],techniques=[],role="damage",phaseThresholds=[],phaseModifier=null,element=null}){
  const root=api.rootStats(roots,potential),g=core(realm,floor,potential);
  let a={id,team,realm,tuvi:realm,floor,x,y,maxhp:stats.max_hp??(190*g+(flat.max_hp||0))*root.hp,atk:stats.attack??23*g+(flat.attack||0),def:stats.defense??(19*g+(flat.defense||0))*root.def,element:element||Object.entries(roots).sort((a,b)=>b[1]-a[1])[0]?.[0]||null,rootEffects:root.effects,res:stats.resistances||root.res,penetration:(stats.defense_penetration||0)+root.penetration,out:root.out,crit:stats.crit_chance??.05,critDamage:stats.crit_damage??1.5,critRes:stats.crit_resistance||0,dr:stats.damage_reduction||0,as:(stats.attack_speed||0)+root.as,cs:(stats.cast_speed||0)+root.cs,cr:stats.cooldown_recovery||0,move:stats.move_speed||1,ls:stats.lifesteal||0,antiLs:stats.lifesteal_reduction||0,healFactor:1,poisonFactor:1,shield:0,shieldUntil:0,guardRemaining:1,guardUntil:0,marks:{},dots:[],slowUntil:0,slowFactor:1,stunUntil:0,ready:{},casting:null,busy:0,ownedSkills:new Set(skills.map(s=>s.id)),skills,equipment,specials,techniques,role,phaseThresholds,phaseModifier,phase:1,summon:null,zone:null,passiveMods:{},fatalSave:false,damage:0,healing:0,absorbed:0,passiveReceipts:[],lastMove:-Infinity,life:0,poisonHealed:0,boss:role==="boss",elite:role==="elite"};
  a.hp=a.maxhp;return a;
 }
 function runBattle(config){
  const actors=config.actors,byId=new Map(actors.map(a=>[a.id,a])),bounds=config.bounds||{minX:-20,maxX:20,minY:-20,maxY:20},dt=config.dt??.25,pace=1.5,limit=config.limit??180;let now=0,seq=0,seed=config.seed??123456789,errors=[],events=0,records=[],used=new Set(),applied=new Set(),modifierSources=new Set(),specialSources=new Set(),techSources=new Set(),passiveChannels=new Set(),targetMax=0,moves=0,interrupted=0,miss=0,finished=false;
  const rand=()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296};
  const log=(kind,a,s,t,value)=>{events++;if(config.trace)records.push({now,kind,actor:a.id,skill:s?.id||null,target:t?.id||null,value});};
  const living=()=>actors.filter(a=>a.hp>0),foes=a=>living().filter(t=>t.team!==a.team),friends=a=>living().filter(t=>t.team===a.team);
  const rootID=a=>a.id+":"+(++seq);
  const state=a=>a.specialState??=api.makeReplayState(a,a,a.specials);
  const flags=(a,t,s,more={})=>{let e=s?.effective||{},element=e.element,active=s?.slot!=="basic",own=a.ownedSkills.has(s?.id),tag=s?.effect||"",f={owned:own,basic:s?.slot==="basic",skill:active,cast:active,direct:!!more.direct,directSkill:active&&!!more.direct,hit:!!more.hit,critical:!!more.critical,eliteBoss:!!(t?.elite||t?.boss),elite:!!t?.elite,selfLow35:a.hp/a.maxhp<=.35,selfLow20:a.hp/a.maxhp<=.2,targetLow35:!!t&&t.hp/t.maxhp<=.35,ally:!!t&&a.team===t.team,sword:s?.school==="sword",elemental:!!element&&element!=="physical",fiveElement:!!cycle[element],waterIce:["water","ice"].includes(element),windOrMobility:element==="wind"||s?.slot==="mobility",mobility:s?.slot==="mobility",group:(e.target_cap||1)>1,support:support(s||{}),shield:!!e.shield_target_hp_ratio,guard:tag==="guard",defensive:tag==="guard",recovery:tag==="heal",notLifesteal:tag==="heal",cleanse:tag==="cleanse",dot:tag==="poison",dotApply:tag==="poison",debuff:["mark","poison","slow"].includes(tag),slowChill:tag==="slow",targetChilled:!!t&&t.slowUntil>now,targetOwnDot:!!t?.dots?.some(d=>d.owner===a&&d.until>now),targetOwnDebuff:!!t&&(t.marks[a.id]?.until>now||t.dots.some(d=>d.owner===a&&d.until>now)),targetDefenseDown:!!t&&t.defUntil>now,targetHardOrShield:!!t&&(t.def>=a.atk||t.shield>0),recentDisplacement:now-a.lastMove<=3,guarding:a.guardUntil>now||a.shieldUntil>now,counterMatchup:!!t&&cycle[element]===t.element,unfavorable:!!t&&cycle[t.element]===element};if(element)f[element]=true;return {...f,...more};};
  function modifiers(a,t,s,kind,base,more={}){if(!a.equipment.length)return base;let ms=api.equipmentModifiers(catalogue,a.equipment,{kind,valid:true,settled:true,root:true,flags:flags(a,t,s,more)});for(let m of ms)if(Object.hasOwn(base,m.channel))modifierSources.add(m.source);return api.applyChannelModifiers(base,ms);}
  function special(a,t,s,kind,root,extra={}){if(!a.specials.length)return extra;let st=state(a);st.owner=a;st.target=t||a;let res=api.resolveSpecial(st,{...extra,kind,now,eventId:root+":"+kind+":"+a.id+":"+(++seq),rootId:root,root:true,valid:true,settled:true,ownedAction:a.ownedSkills.has(s?.id),school:s?.school,element:s?.effective?.element,basic:s?.slot==="basic",targetId:t?.id,eliteOrBoss:!!(t?.elite||t?.boss),realBoss:!!t?.boss});for(let r of res.receipts){specialSources.add(r.id);if(r.result.heal)a.healing+=r.result.heal;if(r.result.extra)a.damage+=r.result.extra;log("special",a,s,t,r.id)}return res.event;}
  function tech(a,t,s,channel,mode){
   let groups={};for(let q of a.techniques){if(!q.owned||!q.active||q.school!==s?.school||(q.branch&&q.branch!=="common"&&q.branch!==s.branch))continue;let e=q.effect_candidate||q.effect;if(!e||e.channel!==channel)continue;let c=e.condition||"",e0=s.effective,ok=false;
    if(channel==="direct_damage")ok=mode==="direct"&&(!/single-target/.test(c)||e0.target_cap===1)&&(!/multi-target/.test(c)||e0.target_cap>1)&&(!/ranged/.test(c)||e0.range>=5)&&(!/fire/.test(c)||e0.element==="fire")&&(!/lightning/.test(c)||e0.element==="lightning")&&!/heavy strike/.test(c);
    else if(channel==="heal_factor")ok=mode==="heal";
    else if(channel==="defense_penetration")ok=mode==="direct"&&(!/melee/.test(c)||e0.range<=4)&&(!/line/.test(c)||e0.shape==="line");
    else if(channel==="damage_reduction")ok=mode==="incoming"&&(!/guard/.test(c)||a.guardUntil>now);
    else if(channel==="lifesteal")ok=mode==="direct";
    else if(channel==="poison_factor")ok=mode==="dot";
    else if(channel==="crit_chance")ok=mode==="direct";
    else if(channel==="attack_speed")ok=s.slot==="basic";
    else if(channel==="cooldown_recovery")ok=mode==="cooldown";
    else if(["summon_damage_factor","summon_hp_factor","summon_damage_reduction"].includes(channel))ok=mode==="summon";
    else if(channel==="move_speed")ok=mode==="move";
    if(!ok)continue;let n=(e.mastery_values?.[clamp(q.masteryRank??0,0,4)]||0)*(q.slot==="aux"?(e.aux_factor??.5):1);let k=e.unique_group||q.branch||q.key||q.id;groups[k]=Math.max(groups[k]||0,n);techSources.add(q.id||q.key);
   }return Object.values(groups).reduce((x,y)=>x+y,0);
  }
  for(let a of actors){
   let m=modifiers(a,a,null,"derived_stats",{attack:a.atk,defense:a.def,max_hp:a.maxhp,crit_chance:a.crit,crit_damage:a.critDamage,damage_reduction:a.dr,attack_speed:a.as,cast_speed:a.cs,cooldown_recovery:a.cr,move_speed:a.move});
   Object.assign(a,{atk:m.attack,def:m.defense,maxhp:m.max_hp,hp:m.max_hp,crit:m.crit_chance,critDamage:m.crit_damage,dr:m.damage_reduction,as:m.attack_speed,cs:m.cast_speed,cr:m.cooldown_recovery,move:m.move_speed});
   let fx=special(a,a,null,"derived_stats",rootID(a),{inBattle:true});a.def*=fx.defenseFactor||1;
   let fam=new Set();for(let s of a.skills.filter(passive)){if(fam.has(s.family_id))continue;fam.add(s.family_id);let pm=s.effective.passive_modifiers||{},f=effectFactor(a,s);for(let [k,v] of Object.entries(pm)){if(typeof v!=="number")continue;passiveChannels.add(k);a.passiveMods[k]=(a.passiveMods[k]||0)+v;switch(k){case"outgoing_factor":a.out*=1+v*f;break;case"crit_bonus":a.crit+=v;break;case"heal_factor":a.healFactor*=1+v*f;break;case"cast_speed_factor":a.cs+=v;break;case"cooldown_recovery_factor":a.cr+=v;break;case"attack_speed_factor":a.as+=v;break;case"lifesteal":a.ls+=v;break;case"guard_factor":a.dr=1-(1-a.dr)*clamp(1-(1-v)*f,.5,1);break;case"poison_factor":a.poisonFactor*=1+v*f;break;case"fatal_save_charges":a.fatalSave||=v>0;break;} }a.passiveReceipts.push(s.id);applied.add(s.id);log("passive",a,s,a,Object.keys(pm).length);}
  }
  function strike(a,t,s,ratio,mode,root,cast={}){
   if(a.hp<=0||t.hp<=0||!(ratio>0))return 0;let e=s.effective,direct=mode==="direct",crit=direct&&rand()<clamp(a.crit+tech(a,t,s,"crit_chance",mode)+(cast.critAdd||0)-t.critRes,0,1);
   let ms=modifiers(a,t,s,"outgoing_direct",{direct_damage:1,all_damage:1,basic_attack_damage:1,skill_effect:1,defense_penetration:a.penetration,crit_damage:a.critDamage,dot_potency:1},{direct,hit:true,critical:crit});
   let fo=direct?special(a,t,s,"outgoing_direct",root,{direct,critical:crit}):{};
   let pen=clamp(ms.defense_penetration+tech(a,t,s,"defense_penetration",mode)+(cast.penetrationAdd||0),0,1),def=t.def*(t.defUntil>now?t.defFactor:1)*(1-pen);
   let raw=a.atk*ratio*(2*a.atk/(2*a.atk+Math.max(0,def)))*a.out*(cycle[e.element]===t.element?1.25:cycle[t.element]===e.element?.85:1)*(1-clamp(t.res[e.element]||0,0,.95));
   raw*=ms.all_damage*(direct?ms.direct_damage*(s.slot==="basic"?ms.basic_attack_damage:ms.skill_effect)*(1+tech(a,t,s,"direct_damage",mode))*(fo.damageFactor||1)*(cast.skillFactor||1)*(cast.damageFactor||1):mode==="dot"?ms.dot_potency*(1+tech(a,t,s,"poison_factor",mode)):1);
   if(direct&&t.marks[a.id]?.until>now)raw*=t.marks[a.id].factor;if(mode!=="dot")raw*=effectFactor(a,s);if(crit)raw*=ms.crit_damage*(cast.critDamageFactor||1);
   const mi=modifiers(t,a,s,"incoming_packet",{damage_reduction:t.dr},{incoming:true,direct,hit:true,largePacket:raw>=.2*t.maxhp,critical:crit});
   let pkt=raw*(1-clamp(mi.damage_reduction,0,.95))*(1-clamp(tech(t,a,t.skills.find(x=>x.slot==="basic")||s,"damage_reduction","incoming"),0,.95))*(t.guardUntil>now?t.guardRemaining:1);
   if(direct)pkt=special(t,a,s,"incoming_packet",root,{direct:true,packet:pkt}).packet??pkt;
   let absorb=Math.min(t.shieldUntil>now?t.shield:0,pkt);t.shield-=absorb;t.absorbed+=absorb;let n=Math.min(t.hp,Math.max(0,pkt-absorb));
   if(t.fatalSave&&n>=t.hp&&t.hp>1){n=t.hp-1;t.fatalSave=false;}t.hp-=n;a.damage+=n;log(mode,a,s,t,n);
   if(direct&&n>0){let ls=clamp(a.ls+tech(a,t,s,"lifesteal",mode)-t.antiLs,0,.5),h=Math.min(a.maxhp-a.hp,n*ls);a.hp+=h;a.healing+=h;special(a,t,s,"after_outgoing",root,{direct:true,critical:crit,hpDamage:n});if(t.hp>0)special(t,a,s,"after_incoming",root,{direct:true,hpDamage:n});}
   if(mode==="dot"&&n>0)special(a,t,s,"dot_tick",root,{direct:false,hpDamage:n});
   return n;
  }
  function heal(a,t,s,root){let e=s.effective;if(t.hp<=0)return;let m=modifiers(a,t,s,"heal_commit",{healing_done:1},{effectiveHeal:true}),r=modifiers(t,a,s,"heal_commit",{healing_received:1},{effectiveHeal:true});let n=Math.min(t.maxhp-t.hp,t.maxhp*e.heal_target_hp_ratio*effectFactor(a,s)*a.healFactor*(1+tech(a,t,s,"heal_factor","heal"))*m.healing_done*r.healing_received);if(s.school==="poison"){n=Math.min(n,Math.max(0,Math.min(t.maxhp*.12,(t.maxhp-t.hp+t.poisonHealed)*.35)-t.poisonHealed));t.poisonHealed+=n}t.hp+=n;a.healing+=n;log("heal",a,s,t,n);if(n>0)special(a,t,s,"heal_commit",root,{effectiveHeal:n});}
  function targets(a,s){let us=support(s)?friends(a):foes(a);if(s.effect==="guard")us=us.filter(t=>t.guardUntil<=now&&t.shieldUntil<=now);if(s.effect==="cleanse")for(let t of us){t.debuffCount=t.dots.filter(d=>d.until>now).length;t.debuffSeverity=t.debuffCount;}if(s.effect==="heal")us=us.filter(t=>t.hp<t.maxhp*.85);
   let threat=foes(a);for(let t of us){t.threatened=actors.some(x=>x.hp>0&&x.team!==t.team&&(x.casting?.targetIds.includes(t.id)||dist(x,t)<=3));t.pursuedAllies=friends(a).filter(x=>dist(x,t)<3).length;t.threatToCarry=friends(a).filter(x=>x.role==="damage"&&dist(x,t)<3).length;t.ownMark=t.marks[a.id]?.until>now;}a.threatened=threat.some(t=>t.casting?.targetIds.includes(a.id)||dist(a,t)<=3);a.summonPresent=!!a.summon&&a.summon.until>now;
   return api.selectTargets(a,s,us,pair.has(s.id)?api.lineagePolicy(s.branch,pair.get(s.id),s.effect):"nearest").slice(0,s.effective.target_cap);
  }
  function commit(a,s,ts,root){let e=s.effective;if(a.hp<=0)return false;if(s.slot==="mobility"){let t=foes(a).sort((x,y)=>dist(a,x)-dist(a,y))[0];if(!t)return false;let sign=dist(a,t)<2.5?-1:1,dest={x:a.x+(t.x-a.x)*sign,y:a.y+(t.y-a.y)*sign};let mv=api.moveR6(a,s,dest,bounds);if(!mv.distance)return false;Object.assign(a,{x:mv.x,y:mv.y,lastMove:now});moves++;special(a,t,s,"mobility_commit",root,{displacement:mv.distance});log("mobility",a,s,t,mv.distance);return true;}
   if(!ts.length)return false;let fx=special(a,ts[0],s,"cast_start",root,{direct:!support(s)&&e.direct_ratio>0,targetDefenseDown:ts[0].defUntil>now});special(a,ts[0],s,"cast_commit",root,{direct:!support(s)&&e.direct_ratio>0});targetMax=Math.max(targetMax,ts.length);
   if(s.effect==="summon"){if(a.summon||!e.summon)return false;let z=e.summon,m=a.passiveMods;a.summon={s,root,until:now+Math.min(60,z.duration_seconds*(1+clamp(m.summon_duration_factor||0,0,.5))),next:now+dt,hp:a.maxhp*z.hp_ratio*(1+clamp((m.summon_hp_factor||0)+tech(a,a,s,"summon_hp_factor","summon"),0,.5)),ratio:z.attack_damage_ratio*(1+clamp((m.summon_damage_factor||0)+tech(a,a,s,"summon_damage_factor","summon"),0,.5)),interval:z.attack_interval_seconds/(1+clamp(m.summon_attack_speed_factor||0,0,.5)),range:z.attack_range,targetCap:z.target_limit};log("summon",a,s,ts[0],a.summon.hp);return true;}
   if(s.effect==="formation_zone"){if(a.zone||!e.zone)return false;let z=e.zone;a.zone={s,root,x:ts[0].x,y:ts[0].y,until:now+z.duration_seconds,next:now+z.interval_seconds,interval:z.interval_seconds,ratio:z.ratio_per_tick,cap:z.target_cap};log("zone",a,s,ts[0],z.duration_seconds);return true;}
   let cost=e.health_trade?.health_cost_ratio||0;if(cost>0&&a.hp-a.maxhp*cost<1)return false;
   let any=false;for(let t of ts){if(t.hp<=0)continue;let n=0,ratio=e.direct_ratio||0;if(s.effect==="consume_poison"){let own=t.dots.filter(x=>x.owner===a&&x.until>now);ratio+=s.school==="poison"?Math.min(.6,.08*own.length+.4*own.reduce((sum,x)=>sum+x.ratio*Math.max(0,Math.ceil(x.until-Math.max(now,x.next))),0)):Math.min(.75,.05*own.length);}
    if(cost>0)ratio+=e.health_trade.health_trade_bonus_ratio||0;
    if(ratio>0){let hits=Math.max(1,e.split_hits||1);for(let i=0;i<hits;i++)n+=strike(a,t,s,ratio/hits,"direct",root,fx);any||=n>0;}
    switch(s.effect){case"heal":heal(a,t,s,root);any=true;break;
    case"guard":case"shield":if(e.shield_target_hp_ratio>0){let m=modifiers(a,t,s,"shield_commit",{shield_effect:1});let amount=t.maxhp*e.shield_target_hp_ratio*effectFactor(a,s)*m.shield_effect;amount=special(a,t,s,"shield_commit",root,{shield:amount,group:e.target_cap>1}).shield??amount;t.shield=Math.max(t.shieldUntil>now?t.shield:0,Math.min(.8*t.maxhp,amount));t.shieldUntil=now+Math.max(.25,e.guard_duration_seconds||s.duration||1);}else{t.guardRemaining=Math.min(t.guardUntil>now?t.guardRemaining:1,1-clamp(e.guard_reduction*effectFactor(a,s),0,.8));t.guardUntil=now+Math.max(.25,e.guard_duration_seconds||s.duration||1);}log("guard",a,s,t,t.shield||1-t.guardRemaining);any=true;break;
    case"cleanse":{let before=t.dots.length;t.dots.splice(0,Math.max(0,e.cleanse_count||0));log("cleanse",a,s,t,before-t.dots.length);any||=before>t.dots.length;break;}
    case"poison":if(n>0&&t.hp>0){let count=Math.max(0,Math.min(5-t.dots.filter(d=>d.owner===a).length,30-t.dots.length,e.poison_stacks_apply||0)),duration=clamp(e.poison_duration_seconds||0,0,10);if(count>0&&duration>0){duration=special(a,t,s,"dot_apply",root,{applied:true,dotDuration:duration,dotCap:10}).dotDuration??duration;for(let i=0;i<count;i++)t.dots.push({owner:a,s,root,until:now+duration,next:now+1,ratio:clamp(e.poison_tick_ratio*a.poisonFactor*effectFactor(a,s),0,.2)});log("dot_apply",a,s,t,count);}}break;
    case"consume_poison":if(n>0)t.dots=t.dots.filter(d=>d.owner!==a);break;
    case"mark":if(n>0&&t.hp>0){t.marks[a.id]={factor:clamp(e.mark_factor||1,1,1.5),until:now+(e.mark_duration||0)};log("mark",a,s,t,e.mark_factor);}break;
    case"slow":if(n>0&&t.hp>0){let k=t.boss?(e.boss_slow_strength_factor??.35):1;t.slowFactor=1-(1-(e.slow_factor||1))*k;t.slowUntil=now+(e.slow_duration||0)*(t.boss?(e.boss_slow_duration_factor??.4):1);log("slow",a,s,t,t.slowFactor);}break;
    case"stagger":case"knockback":case"root":if(n>0&&t.hp>0&&!t.boss){t.stunUntil=now+(s.duration||0);if(t.casting&&t.casting.s.interruptible===true&&s.effect!=="root"){t.casting=null;interrupted++;}}break;
    case"defense_down":if(n>0){t.defFactor=1-clamp(s.power||0,0,.8);t.defUntil=now+(s.duration||0);}break;
    case"attack_buff":a.out=1+(s.power||0);break;}
   }if(cost>0&&any)a.hp=Math.max(1,a.hp-a.maxhp*cost);return any;
  }
  function walk(a,t,s){let d=dist(a,t);if(!d)return;let wanted=Math.max(.7,(s?.effective.range||2)*.9);if(d<=wanted)return;let speed=modifiers(a,t,s,"movement",{move_speed:a.move}).move_speed;let step=Math.min(d-wanted,3*speed*(a.slowUntil>now?a.slowFactor:1)*dt/pace);a.x+=(t.x-a.x)*step/d;a.y+=(t.y-a.y)*step/d;}
  for(now=0;now<=limit;now+=dt){let live=living();if(new Set(live.map(x=>x.team)).size<2){finished=true;break;}
   for(let a of live){if(a.hp<=0)continue;a.phase=1+a.phaseThresholds.filter(x=>a.hp/a.maxhp<=x).length;if(a.phaseModifier&&a.phase>(a.lastPhase||1)){a.guardRemaining=1-a.phaseModifier.value;a.guardUntil=now+a.phaseModifier.duration_seconds;}a.lastPhase=a.phase;
    a.dots=a.dots.filter(d=>d.until>now&&d.owner.hp>0);let count=a.dots.length,fair=(Math.min(count,12)+.5*clamp(count-12,0,12)+.25*Math.max(0,count-24))/Math.max(1,count);for(let d of a.dots)if(d.next<=now&&a.hp>0){strike(d.owner,a,d.s,d.ratio*fair,"dot",d.root);d.next+=1;}if(a.hp<=0)continue;
    if(a.zone){let z=a.zone;if(z.until<=now)a.zone=null;else if(z.next<=now){let ts=foes(a).filter(t=>dist(z,t)<=z.s.effective.radius).slice(0,z.cap);for(let t of ts)strike(a,t,z.s,z.ratio,"zone",z.root);z.next+=z.interval;}}
    if(a.summon){let z=a.summon;if(z.until<=now||z.hp<=0)a.summon=null;else if(z.next<=now){let ts=foes(a).filter(t=>dist(a,t)<=z.range).slice(0,z.targetCap);for(let t of ts)strike(a,t,z.s,z.ratio,"summon",z.root);z.next+=z.interval;}}
    if(a.casting&&a.casting.release<=now){let c=a.casting;a.casting=null;let valid=targets(a,c.s).filter(t=>c.targetIds.includes(t.id));if(c.s.slot==="mobility"||valid.length){if(commit(a,c.s,valid,c.root)){applied.add(c.s.id);let e=c.s.effective,cr=modifiers(a,a,c.s,"cooldown",{cooldown_recovery:a.cr}).cooldown_recovery+tech(a,a,c.s,"cooldown_recovery","cooldown");a.ready[c.s.id]=now+Math.max(dt,pace*(e.cooldown_seconds??e.basic_interval_seconds??1)/(1+clamp(cr,-.9,2)));log("commit",a,c.s,valid[0],valid.length);}else miss++;}else miss++;}
    if(a.hp<=0||a.casting||a.stunUntil>now||a.busy>now)continue;
    let skills=a.skills.filter(s=>!passive(s)&&(a.ready[s.id]||0)<=now&&(s.minimum_phase||1)<=a.phase);
    let choice=null,ts=[];for(let s of skills){if(s.effect==="summon"&&a.summon||s.effect==="formation_zone"&&a.zone)continue;if(s.slot==="mobility"){let t=foes(a)[0];if(config.forceMobility||t&&dist(a,t)>Math.max(3,a.skills.find(x=>x.slot==="basic")?.effective.range||2)){choice=s;break;}continue;}let tt=targets(a,s);if(tt.length){choice=s;ts=tt;break;}}
    if(choice){let s=choice,e=s.effective,root=rootID(a);if(s.slot==="basic"){if(commit(a,s,ts,root)){applied.add(s.id);let speed=modifiers(a,a,s,"basic",{attack_speed:a.as}).attack_speed+tech(a,a,s,"attack_speed","basic");a.ready[s.id]=now+Math.max(dt,pace*(e.basic_interval_seconds||1.7)/(1+clamp(speed,-.9,2)));log("commit",a,s,ts[0],ts.length);}}else{let cs=modifiers(a,a,s,"cast_start",{cast_speed:a.cs}).cast_speed;a.casting={s,targetIds:ts.map(t=>t.id),root,release:now+Math.max(dt,pace*(e.cast_seconds||0)/(1+clamp(cs,-.9,2)))};log("cast_start",a,s,ts[0],a.casting.release);}}
    else {let t=foes(a).sort((x,y)=>dist(a,x)-dist(a,y))[0];if(t)walk(a,t,a.skills.find(s=>s.slot==="basic"));}
   }
  }
  for(let a of actors)if(!Number.isFinite(a.hp)||a.hp< -1e-6||a.hp>a.maxhp+1e-6||a.dots.length>30)errors.push(a.id);
  let teams=[...new Set(actors.map(a=>a.team))],wins=teams.filter(t=>actors.some(a=>a.team===t&&a.hp>0)),seconds=Math.min(limit,Math.max(dt,now));return {winner:finished&&wins.length===1?wins[0]:null,seconds,events,used:[...applied],passiveChannels:[...passiveChannels],modifierSources:[...modifierSources],specialSources:[...specialSources],techSources:[...techSources],targetMax,moves,interrupted,miss,errors,stats:actors.map(a=>({id:a.id,team:a.team,hp:a.hp,maxhp:a.maxhp,damage:a.damage,healing:a.healing,absorbed:a.absorbed})),...(config.trace?{records}:{})};
 }
 return {makeActor,runBattle};
}
export const makeR6=(catalogue,lineageRows)=>createR6Model({rootStats,selectTargets,lineagePolicy,moveR6,makeReplayState,resolveSpecial,equipmentModifiers,applyChannelModifiers},catalogue,lineageRows);
