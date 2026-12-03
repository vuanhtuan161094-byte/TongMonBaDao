// R4 offline design event replay: 36 existing special families. Not gameplay.
// Events are already authorized/settled by the caller. Cast-start modifiers are
// replayed from a successful action receipt, never consumed on an aborted cast.
// Actual inventory, tier compatibility, target legality and source gates must precede this kernel.
export function makeReplayState(owner,target,items){
 return {owner:{...owner},target:{...target},items:items.map(i=>({...i,ready:0,left:i.mode==="sustained"||i.charges==null?null:i.charges})),buffs:[],seen:new Set(),budget:new Map(),receipts:[]}
}
const ratio=a=>a.maxhp>0?a.hp/a.maxhp:1;
const baseElement=e=>["metal","wood","water","fire","earth","lightning","wind","ice","yang","nether"].includes(e);
function validItem(i,s){
 if(!i.owned||!i.equipped||s.owner.tuvi<(i.realm||i.minimum_realm))return false;
 if(i.kind==="chan_van"&&(i.grade!==12||i.slot!==i.eligible_slot||!i.capacityOK))return false;
 if(i.kind==="phap_bao"&&!i.attuned)return false;
 return true;
}
function heal(actor,n){if(actor.hp<=0||actor.healDisabled)return 0;let h=Math.min(Math.max(0,actor.maxhp-actor.hp),Math.max(0,n));actor.hp+=h;return h}
function procPacket(s,e,coefficient){
 let a=s.owner,t=s.target;if(t.hp<=0||a.hp<=0)return 0;if(typeof s.settleProc==='function')return s.settleProc(e,coefficient);
 let atk=a.atk,def=Math.max(0,t.def*(1-Math.max(0,Math.min(1,a.penetration||0))));
 let x=coefficient*atk*(2*atk/(2*atk+def))*(1-Math.max(0,Math.min(.95,t.res?.[e.element]||0)))*(1-Math.max(0,Math.min(.95,t.dr||0)))*(t.guardRemaining??1)*(e.elementFactor??1);
 if(t.shield>0){let n=Math.min(t.shield,x);t.shield-=n;x-=n}
 let n=Math.min(t.hp,Math.max(0,x));if(t.fatalSave&&n>=t.hp&&t.hp>1){n=t.hp-1;t.fatalSave=false}t.hp-=n;return n
}
function buff(s,e,channel,value,seconds,condition="always"){s.buffs=s.buffs.filter(b=>b.id!==e.itemId);s.buffs.push({id:e.itemId,channel,value,from:e.now,until:e.now+seconds,condition,target:e.targetId??null,root:e.rootId})}
export function consumeBuffs(s,event){
 const out={...event};s.buffs=s.buffs.filter(b=>b.until>event.now);
 for(let b of [...s.buffs]){
 if(b.root===event.rootId)continue;
 if(b.condition==="next_basic"&&event.kind==="outgoing_direct"&&event.basic){out.damageFactor=(out.damageFactor||1)*(1+b.value);s.buffs.splice(s.buffs.indexOf(b),1)}
 if(b.condition==="next_fire"&&event.kind==="cast_start"&&event.element==="fire"){out.skillFactor=(out.skillFactor||1)*(1+b.value);s.buffs.splice(s.buffs.indexOf(b),1)}
 if(b.condition==="next_direct_same_target"&&event.kind==="outgoing_direct"&&!event.basic&&event.targetId===b.target){out.damageFactor=(out.damageFactor||1)*(1+b.value);s.buffs.splice(s.buffs.indexOf(b),1)}
 if(b.condition==="always"&&b.channel==="move_speed")out.moveSpeedAdd=(out.moveSpeedAdd||0)+b.value;
 if(b.condition==="always"&&b.channel==="cast_speed"&&event.kind==="cast_start")out.castSpeedAdd=(out.castSpeedAdd||0)+b.value;
 }return out
}
function action(i,s,e){
 const a=s.owner,t=s.target,k=e.kind,own=e.ownedAction===true,direct=e.direct===true,skill=own&&direct&&!e.basic,eligibleStatus=e.resistible===true&&e.tierAllowed===true;
 const positiveDamage=e.hpDamage>0,validHeal=e.effectiveHeal>0&&t.hp>0&&t.hp<t.maxhp&&!t.healDisabled,alive=a.hp>0,move=e.displacement>0;
 switch(i.id){
 case "design.chanvan.01":if(k==="after_outgoing"&&skill&&e.school==="sword"&&positiveDamage&&t.hp>0)return {extra:procPacket(s,e,.12)};break;
 case "design.chanvan.02":if(k==="incoming_packet"&&direct&&e.packet>0)return {packet:e.packet*.85};break;
 case "design.chanvan.03":if(k==="after_outgoing"&&skill&&positiveDamage&&alive&&ratio(a)<=.30&&!a.healDisabled)return {heal:heal(a,.04*a.maxhp)};break;
 case "design.chanvan.04":if(k==="mobility_commit"&&own&&move){buff(s,e,"move_speed",.12,4);return {buff:true}}break;
 case "design.chanvan.05":if(k==="incoming_status"&&eligibleStatus)return {resistanceAdd:.12};break;
 case "design.chanvan.06":if(k==="after_outgoing"&&skill&&e.element==="lightning"&&e.critical&&positiveDamage&&t.hp>0)return {extra:procPacket(s,e,.10)};break;
 case "design.chanvan.07":if(k==="heal_commit"&&own&&validHeal)return {heal:heal(t,.04*a.maxhp)};break;
 case "design.chanvan.08":if(k==="shield_commit"&&own&&e.school==="sword"&&e.shield>0)return {shield:e.shield*1.10};break;
 case "design.chanvan.09":if(k==="after_outgoing"&&own&&direct&&e.basic&&positiveDamage){buff(s,e,"basic_damage",.10,4,"next_basic");return {buff:true}}break;
 case "design.chanvan.10":if(k==="cast_commit"&&own&&!e.basic){buff(s,e,"cast_speed",.10,4);return {buff:true}}break;
 case "design.chanvan.11":if(k==="dot_apply"&&own&&e.applied&&e.dotDuration>0)return {dotDuration:Math.min(e.dotDuration*1.1,e.dotCap??Infinity)};break;
 case "design.chanvan.12":if(k==="incoming_packet"&&direct&&baseElement(e.element)&&e.packet>0)return {packet:e.packet*.82};break;
 case "design.phu.01":if(k==="cast_commit"&&own&&e.element==="fire"){buff(s,e,"skill_effect",.08,5,"next_fire");return {buff:true}}break;
 case "design.phu.02":if(k==="incoming_packet"&&direct&&e.packet>0&&ratio(a)<=.40)return {packet:e.packet*.8};break;
 case "design.phu.03":if(k==="after_incoming"&&alive&&ratio(a)<=.35&&!a.healDisabled)return {heal:heal(a,.08*a.maxhp)};break;
 case "design.phu.04":if(k==="mobility_commit"&&own&&move){buff(s,e,"move_speed",.10,5);return {buff:true}}break;
 case "design.phu.05":if(k==="incoming_status"&&eligibleStatus)return {resistanceAdd:.10};break;
 case "design.phu.06":if(k==="derived_stats"&&e.inBattle)return {defenseFactor:1.06};break;
 case "design.phu.07":if(k==="natural_job"&&e.mainJob==="chuyen_tu"&&e.baseNatural>0)return {naturalBonus:.05*e.baseNatural};break;
 case "design.phu.08":if(k==="cast_start"&&own&&["water","ice"].includes(e.element))return {skillFactor:1.08};break;
 case "design.phu.09":if(k==="cast_start"&&skill&&e.element==="lightning")return {critAdd:.05};break;
 case "design.phu.10":if(k==="cast_start"&&skill&&e.targetDefenseDown)return {penetrationAdd:.06};break;
 case "design.phu.11":if(k==="outgoing_status"&&own&&eligibleStatus)return {effectHitAdd:.08};break;
 case "design.phu.12":if(k==="outgoing_direct"&&skill&&e.eliteOrBoss)return {damageFactor:1.06};break;
 case "design.phapbao.01":if(k==="after_outgoing"&&skill&&e.school==="sword"&&positiveDamage&&t.hp>0)return {extra:procPacket(s,e,.16)};break;
 case "design.phapbao.02":if(k==="incoming_packet"&&direct&&alive&&e.packet>0)return {packet:e.packet*.88};break;
 case "design.phapbao.03":if(k==="heal_commit"&&own&&validHeal)return {heal:heal(t,.05*a.maxhp)};break;
 case "design.phapbao.04":if(k==="natural_job"&&e.mainJob==="chuyen_tu"&&e.baseNatural>0)return {naturalBonus:.08*e.baseNatural};break;
 case "design.phapbao.05":if(k==="mobility_commit"&&own&&move){buff(s,e,"move_speed",.12,5);return {buff:true}}break;
 case "design.phapbao.06":if(k==="outgoing_status"&&own&&eligibleStatus&&["water","ice"].includes(e.element))return {effectHitAdd:.10};break;
 case "design.phapbao.07":if(k==="cast_start"&&skill&&e.element==="lightning")return {critDamageFactor:1.12};break;
 case "design.phapbao.08":if(k==="shield_commit"&&own&&e.group&&e.shield>0)return {shield:e.shield*1.12};break;
 case "design.phapbao.09":if(k==="after_outgoing"&&skill&&positiveDamage&&alive&&ratio(a)<=.35&&!a.healDisabled)return {heal:heal(a,.05*(a.maxhp-a.hp))};break;
 case "design.phapbao.10":if(k==="dot_tick"&&own&&positiveDamage){buff(s,e,"direct_damage",.10,5,"next_direct_same_target");return {buff:true}}break;
 case "design.phapbao.11":if(k==="cast_start"&&skill&&e.realBoss)return {damageFactor:1.12};break;
 case "design.phapbao.12":if(k==="incoming_packet"&&direct&&baseElement(e.element)&&e.packet>0)return {packet:e.packet*.85};break;
 }return null
}
export function resolveSpecial(s,event){
 if(!event.settled||!event.root||!event.valid||!event.eventId||!event.rootId||s.seen.has(event.eventId))return {event:{...event},receipts:[]};
 s.seen.add(event.eventId);let e=consumeBuffs(s,event),receipts=[];
 let budget=s.budget.get(e.rootId)||{cv:0,artifact:0};let order=[...s.items].sort((a,b)=>a.kind==="chan_van"&&b.kind!=="chan_van"?-1:b.kind==="chan_van"&&a.kind!=="chan_van"?1:a.id.localeCompare(b.id));
 for(let i of order){
 if(!validItem(i,s)||i.ready>e.now||i.left===0)continue;
 let group=i.kind==="chan_van"?"cv":"artifact",sustained=i.icd_seconds===0;if(!sustained&&budget[group]>=1)continue;
 let result=action(i,s,{...e,itemId:i.id});if(!result)continue;
 if(result.heal===0||result.extra===0)continue;
 for(let [k,v] of Object.entries(result)){if(["packet","shield","dotDuration"].includes(k))e[k]=v;else if(k.endsWith("Factor"))e[k]=(e[k]||1)*v;else if(k.endsWith("Add")||k==="naturalBonus")e[k]=(e[k]||0)+v}
 if(!sustained){budget[group]++;i.ready=e.now+i.icd_seconds;if(i.left!==null)i.left--;}
 let rec={id:i.id,rootId:e.rootId,eventId:e.eventId,now:e.now,result,chargesLeft:i.left};receipts.push(rec);s.receipts.push(rec)
 }
 s.budget.set(e.rootId,budget);return {event:e,receipts}
}
