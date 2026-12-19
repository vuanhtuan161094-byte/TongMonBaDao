function run(){
 const cases=[];let checks=0;const eq=(a,b)=>{checks++;if(typeof a==="number"&&typeof b==="number"?Math.abs(a-b)>1e-7:a!==b)throw Error(`${a} != ${b}`)};
 const add=(name,fn)=>{const before=checks;let detail=fn();cases.push({name,checks:checks-before,detail})};
 // Local ordered fixture clock, never used as natural AI / gameplay.
 function timeline(events,fn){return events.map((e,i)=>({...e,i})).sort((a,b)=>a.t-b.t||(a.priority??0)-(b.priority??0)||a.i-b.i).map(fn)}
 add("Sword F05 -> F13 -> P22 (own layer receipts)",()=>{
  let pool=400,ward=200,hp=1000,guarded=0,absorbed=0;const result=timeline([{t:.1,v:100,kind:"direct"},{t:.25,kind:"arm",priority:1},{t:.25,v:100,kind:"direct",priority:0},{t:.5,v:800,kind:"direct"},{t:.8,v:50,kind:"reflect"}],e=>{
   if(e.kind==="arm")return "arm";const active=e.t>.25&&e.kind==="direct";const g=active?Math.min(pool,e.v*.65):0;pool-=g;guarded+=g;const a=Math.min(ward,e.v-g);ward-=a;absorbed+=a;hp-=e.v-g-a;return {t:e.t,kind:e.kind,g,a,hp};
  });eq(result[1].g,0);eq(result[2],"arm");eq(result[3].g,400);eq(result[3].a,0);eq(guarded,400);eq(absorbed,200);eq(hp,550);eq(Math.min(guarded*1.2,480),480);eq(1000-hp+guarded+absorbed,1050);return {result,returnRaw:480,comment:"Prior equal-time hit before arm; guard then shield; F05 does not itself feed P22."}
 });
 add("Sword P09 -> F07 -> P04/P02/P07: accepted budgets",()=>{
  const T=6,C=4,B0=210,m=1,k=1.4,f=.5,rare=1.5;let token=null,gate=0,reserved=null;
  const grant=(source,t,u)=>{const dodge=u<.3;if(dodge&&u<.1&&source&&t>=gate&&!token&&!reserved){token={source,t,expiry:t+T};gate=t+C}return dodge};
  const commit=(id,source,t)=>{if(token&&t>=token.expiry)token=null;if(token&&source===token.source&&t>token.t){reserved={id,source};token=null;return true}return false};
  const settle=(id,source,hit)=>{if(!reserved||id!==reserved.id)return 0;const valid=hit&&source===reserved.source;reserved=null;return valid?m*B0:0};
  eq(grant("A@1",1,.08),true);eq(commit("same","A@1",1),false);eq(commit("wrong","B@1",2),false);eq(commit("correct","A@1",6.9),true);eq(grant("A@1",7,.01),true);eq(settle("correct","A@1",7.1>0),210);eq(settle("correct","A@1",true),0);
  const originalNonfire=B0*k*(1-f),originalFire=B0*k*f*rare,bonus=m*B0;
  eq(originalNonfire,147);eq(originalFire,220.5);eq(originalNonfire+originalFire,367.5);eq(originalNonfire+originalFire+bonus,577.5);
  eq(bonus*(1-f),105);eq(bonus*f,105);
  return {B0,originalNonfire,originalFire,P04_original_basis:367.5,P09_add:210,combinedRaw:577.5,comment:"One existing primary; no multiplying P09 by k/h, no P04 copy of bonus; P02 probabilities unchanged. P07 offer only after real HP settlement."}
 });
 add("Sword P07 positive HP contact -> incumbent -> real release/heal",()=>{
  let remaining=0,expires=0,ready=0,paid=0,offers=0,mode="",hp=1000,shield=100;
  const log=timeline([{t:0,kind:"E",damage:80,mode:"normal"},{t:1,kind:"E",damage:120,mode:"reactive"},{t:2,kind:"E",damage:100,mode:"normal"},{t:2,kind:"tick",priority:-1},{t:2.5,kind:"enemy_windup"},{t:3,kind:"offensive_release"},{t:3.5,kind:"heal",amount:100},{t:5,kind:"E",damage:100,mode:"normal"},{t:6,kind:"tick"},{t:6.5,kind:"heal",amount:10}],e=>{
   let effect=0,loss=0;
   if(e.kind==="E"){let a=Math.min(shield,e.damage);shield-=a;loss=Math.min(hp,e.damage-a);hp-=loss;if(loss>0&&hp>0&&e.t>=ready&&remaining===0){offers++;ready=e.t+4;mode=e.mode;remaining=260*(mode==="reactive"?1.25:1);expires=e.t+5}}
   else if(e.kind==="tick"&&remaining>0&&e.t<=expires){effect=Math.min(remaining,260*(mode==="reactive"?1.25:1)/5)}
   else if(e.kind==="offensive_release"&&mode==="reactive")effect=remaining;
   else if(e.kind==="heal"){let heal=Math.min(1000-hp,e.amount);hp+=heal;if(heal>0)effect=remaining}
   remaining-=effect;paid+=effect;hp=Math.max(0,hp-effect);return {t:e.t,kind:e.kind,loss,effect,remaining,hp,offers};
  });eq(log[0].loss,0);eq(log[0].offers,0);eq(log[1].loss,100);eq(log[1].offers,1);eq(log[2].effect,65);eq(log[3].offers,1);eq(log[4].effect,0);eq(log[5].effect,260);eq(log[6].effect,0);eq(log[7].offers,2);eq(log[8].effect,52);eq(log[9].effect,208);eq(paid,585);eq(remaining,0);return {log,paid,comment:"Neutral raw fixture with no resists, forced normal/reactive variants; no automatic Fire-hit proc or recursive ignition; not a natural draw."}
 });
 add("Dao F08 shield notch -> F11/P14",()=>{
  let shield=90,mark=null,notch=null;const damage=(raw,def)=>raw*200/(200+def);
  const log=timeline([{t:.25,skill:"F08",target:"A@1",raw:188.5},{t:1,skill:"F11",target:"A@1",raw:290},{t:1.5,skill:"F11",target:"A@2",raw:290,control:true}],e=>{
   const pen=mark&&mark.target===e.target&&e.t<=mark.until?45:0;let normal=damage(e.raw,180-pen),bonus=0;
   if(e.skill==="F08"){mark={target:e.target,until:e.t+4};notch=shield>0?{target:e.target,shieldId:"S@1",until:e.t+4}:null}
   if(e.skill==="F11"&&notch&&notch.target===e.target&&e.t<=notch.until&&!e.control){bonus=Math.min(shield,60);shield-=bonus;notch=null}
   let absorb=e.control?0:Math.min(shield,normal);if(!e.control)shield-=absorb;
   return {skill:e.skill,target:e.target,pen,bonus,normal,absorb,hpLoss:normal-absorb};
  });eq(log[0].pen,0);eq(log[0].absorb,90);eq(log[1].pen,45);eq(log[1].bonus,0);eq(log[1].normal,173.13432835820896);eq(log[2].pen,0);return {log,comment:"F08 consumed shield, old notch has no HP spill. F11 wrong generation is independent control, not an extra legal cast; single-target timing fixture."}
 });
 add("Dao F06/F19 -> P18 -> F08 ready",()=>{
  let stance=2,ready=7,hostile="preparing",own="prelock";const log=timeline([{t:1,skill:"F06"},{t:2,skill:"F19",release:2.1},{t:2,skill:"F19",release:2.1},{t:2.2,skill:"F19",release:2.2}],e=>{
   let trigger=false;if(e.skill==="F06"&&own==="prelock"&&stance>0){own="canceled";stance--}
   if(e.skill==="F19"&&hostile==="preparing"&&e.t<e.release){hostile="canceled";trigger=true;stance=Math.min(3,stance+1);ready=Math.max(e.t,ready-1)}
   return {t:e.t,skill:e.skill,stance,ready,trigger};
  });eq(log[0].trigger,false);eq(log[0].stance,1);eq(log[1].trigger,true);eq(log[1].stance,2);eq(log[1].ready,6);eq(log[2].trigger,false);eq(log[3].trigger,false);return {log,comment:"P18 extra stance only, no claim about base F19 stance until arbitration."}
 });
 add("Dao F05/P09 -> F15/P30 -> F29 no duplicated resource",()=>{
  let base=new Map([["A@1",200],["B@1",80]]);let p09=new Map([...base].map(([id,v])=>[id,Math.min(150,.25*v)]));
  // Candidate A uses 25% as distinct bonus; candidate B as partition within base, not approved.
  const pay=(variant,id)=>{let g=base.get(id)||0,p=p09.get(id)||0;base.delete(id);p09.delete(id);return variant==="add"?g+p:g};
  eq(pay("add","A@1"),250);eq(pay("add","A@1"),0);eq(pay("partition","B@1"),80);
  let remain=448.5-100,refund=Math.min(160,.5*remain);eq(refund,160);let first=refund;refund=0;eq(first+refund,160);
  return {candidateA_on200:250,candidateB_on200:200,delta:50,remainingShield:remain,P30:160,comment:"No owner decision. Propose single base prevention receipt with explicit incremental P09, independent 150/200 caps to be reconciled, P30 once per cast allocation, not per victim."}
 });
 return {cases,checks};
}
console.log(JSON.stringify(run(),null,2));
