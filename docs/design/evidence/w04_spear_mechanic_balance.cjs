// W04 design-only deterministic moving fixture. Node.js, no dependencies.
// node docs/design/evidence/w04_spear_mechanic_balance.cjs [register.json] [spear.json] [atlas.json] [output.json]
const fs=require('node:fs');
function run(w,source,atlas){
 const eps=1e-9,dt=.25,T=60,S=1.5,rec=.75,q=x=>Math.ceil((x-eps)/dt)*dt, rnd=x=>Math.round(x*1e6)/1e6, clamp=(x,a,b)=>Math.max(a,Math.min(b,x)),dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y),ang=(a,b)=>Math.atan2(b.y-a.y,b.x-a.x),ad=(a,b)=>Math.atan2(Math.sin(a-b),Math.cos(a-b));
 const branches=["pha_tran_thuong","long_thuong","ho_quan_thuong"],slots=["basic","mobility","active_01","active_02","active_03","active_04","ultimate","passive_01","passive_02","passive_03","passive_04","passive_05","innate"],variants=["human","immortal.a","immortal.b","divine.a","divine.b","rare.a","rare.b"],levels=[1,25,40,70,100];
 const profiles=[
 {id:"stationary",n:1,move:0,r:3.3,spacing:0,hp:2.8,rate:3.5,hit:.054,party:1,guard:false},
 {id:"sidestep",n:1,move:1.8,r:4.2,spacing:0,hp:3.2,rate:3,hit:.06,party:1,guard:false},
 {id:"guarded",n:1,move:.5,r:3.3,spacing:0,hp:3.6,rate:3.8,hit:.07,party:1,guard:true},
 {id:"fast",n:1,move:.9,r:2.7,spacing:0,hp:3.1,rate:1.5,hit:.043,party:1,guard:false},
 {id:"lane3",n:3,move:.30,r:2.8,spacing:.12,hp:2,rate:4,hit:.036,party:1,guard:false},
 {id:"scatter6",n:6,move:1.15,r:3.5,spacing:.8,hp:1.35,rate:5,hit:.022,party:1,guard:false},
 {id:"party_focus",n:3,move:.55,r:3.5,spacing:.22,hp:3.2,rate:2.1,hit:.13,party:6,guard:true},
 {id:"party_switch",n:6,move:1.1,r:3.5,spacing:.65,hp:2.2,rate:3.2,hit:.105,party:6,guard:false},
 {id:"party_focus_sustain",n:3,move:.55,r:3.5,spacing:.22,hp:3.2,rate:3.2,hit:.058,party:6,guard:true,allyAttack:.025,windup:1.25},
 {id:"party_switch_sustain",n:6,move:1.1,r:3.5,spacing:.65,hp:2.2,rate:3.8,hit:.043,party:6,guard:false,allyAttack:.025,windup:.75}
 ];
 const familyById=Object.fromEntries(w.families.map(f=>[f.id,f])), src=Object.fromEntries(source.skills.map(n=>[n.id,n]));let sourceMatches=0,sourceMismatch=[],manifestMismatch=[];
 for(const f of w.families)for(const n of f.forms){const ss=src[n.id];if(!ss||atlas.nodes[n.id]?.family!==f.id||atlas.nodes[n.id]?.parent!==ss.parent_skill_id)manifestMismatch.push(n.id);for(let i=0;i<w.sourceColumns.length;i++){const key=w.sourceColumns[i];if(JSON.stringify(n.source[i])===JSON.stringify(ss?.[key]??null))sourceMatches++;else sourceMismatch.push([n.id,key]);}}
 const load=(branch,v)=>slots.map(slot=>{let fam=familyById["tmb.skill.spear."+((slot==="basic"||slot==="mobility")?"":branch+".")+slot];let [tier,line]=v.split(".");let rare=tier==="rare";if(rare)tier="divine";let row=fam.forms.find(n=>n.tier===tier&&(n.lineage===line||n.lineage==="base")&&!!n.rarity===Boolean(rare&&(slot==="ultimate"||slot==="passive_05")));if(!row)throw Error(fam.id+" "+v);return {...Object.fromEntries(w.sourceColumns.map((k,i)=>[k,row.source[i]])),id:row.id,slot,family:fam.id,delta:row.candidateDelta,lineage:line??"base"};});
 const metrics=["useful","hits","miss","kills","selfHP","allyHP","dead","allyDead","shieldSelf","shieldAlly","casts","mobility","receiptCreate","receiptUse","receiptExpire","split","splitHit2","splitMiss2","aim","guardSelect","guardWasted","readyIdle","rootTime","targetLocks","defer","deferHit","deferMiss","allyUseful"];
 const metric=()=>Object.fromEntries(metrics.map(k=>[k,0]));
 function sim(branch,v,L,p,opt={}){
  let forms=load(branch,v),by=Object.fromEntries(forms.map(n=>[n.slot,n])),line=v.split(".")[1]??"base", passive=forms.filter(n=>n.effect==="passive"||n.effect==="innate"),active=forms.filter(n=>!["passive","innate"].includes(n.effect)), M=metric(),per={},trace=[],invariant=0;
  let unit={x:0,y:0,hp:1,max:1,id:0,shield:0,until:-1,shieldRoot:null},allies=[unit,...Array.from({length:p.party-1},(_,i)=>({x:1.4+Math.cos(i*1.3)*1.1,y:Math.sin(i*1.3)*2.2,hp:[.62,.9,1,.82,.72][i],max:1,id:i+1,shield:0,until:-1,shieldRoot:null}))];
  let enemies=Array.from({length:p.n},(_,i)=>({id:i,x:0,y:0,hp:p.hp,max:p.hp,phase:i*.57,attackAt:q(.5+i*.47),pending:null}));
  let ready=0,cd={},receipt=null,pending=null,root=0,traceRoot={};
  const log=(t,e,d={})=>{if(opt.trace&&trace.length<300)trace.push({t:rnd(t),e,...d})};
  const note=(slot,k,v=1)=>{let x=per[slot]??(per[slot]={});x[k]=(x[k]??0)+v;};
  const isRaw=opt.arm==="raw"||opt.arm==="raw_corrected";
  const getDelta=n=>isRaw||opt.mechanicDrop===n.family?{}:n.delta;
  const modCache={};
  function mods(slot,incoming=false){
   const key=slot+(incoming?"|incoming":"");if(modCache[key])return modCache[key];
   let out={outgoing:1,crit:0,attack:0,cast:0,cd:0,guard:1};
   for(const n of passive){if(opt.drop===n.family)continue;const d=n.delta,scope=opt.unscoped===n.family||isRaw?null:(opt.passiveScopeOverride?.family===n.family?opt.passiveScopeOverride.scope:d.passiveScope);
    if(scope&&!(scope.includes(slot)||(incoming&&scope.includes("incoming_direct"))))continue;
    const m=opt.arm==="raw"?n.passive_modifiers:(d.passive_modifiers??n.passive_modifiers);
    out.outgoing*=1+clamp(m.outgoing_factor??0,-.5,.5);out.crit+=m.crit_bonus??0;out.attack+=m.attack_speed_factor??0;out.cast+=m.cast_speed_factor??0;out.cd+=m.cooldown_recovery_factor??0;out.guard*=clamp(m.guard_factor??1,.5,1);
   }return modCache[key]=out;
  }
  const factor=(n)=>{const z=mods(n.slot),cap=n.slot==="basic"?3.5:n.slot==="ultimate"?8:6;return n.damage_ratio*(1+(cap-1)*((L-1)/99)**1.35)*.043*z.outgoing*(1+.5*z.crit);};
  const guardUntil=(e,t)=>{if(!p.guard)return -1;let phase=(t+e.phase)%4;return phase<2.25?t+(2.25-phase):-1;};
  const guard=(e,t)=>guardUntil(e,t)>t+eps?.65:1;
  const valid=e=>e&&e.hp>eps;
  function updatePos(t){for(const e of enemies){let i=e.id,theta=i*p.spacing+(p.move===0?0:Math.sin(t*(.9+.13*i)+e.phase)*p.move*.42),rad=p.r+(i%3)*.78+(p.move?Math.sin(t*.7+e.phase)*.8:0);e.x=Math.cos(theta)*rad;e.y=Math.sin(theta)*rad;}
   for(const a of allies.slice(1)){let i=a.id;a.x=1.6+Math.cos(i*1.3+t*.27)*(p.id.startsWith("party_switch")?3.3:1.4);a.y=Math.sin(i*1.3+t*.37)*(p.id.startsWith("party_switch")?3.7:2.1);}
  }
  const liveEnemies=()=>enemies.filter(valid);
  const inLine=(e,origin,heading,n)=>{let x=e.x-origin.x,y=e.y-origin.y,c=Math.cos(heading),s=Math.sin(heading),along=x*c+y*s;return along>=-eps&&along<=n.radius+eps&&Math.abs(y*c-x*s)<=.85+eps;};
  const lineTargets=(origin,heading,n,cap)=>liveEnemies().filter(e=>inLine(e,origin,heading,n)).sort((a,b)=>((a.x-b.x)*Math.cos(heading)+(a.y-b.y)*Math.sin(heading))||a.id-b.id).slice(0,cap);
  const own=(e,t)=>receipt&&receipt.target===e?.id&&t+eps<receipt.until&&valid(e);
  function advanceReceipt(t){if(receipt&&(receipt.until<=t+eps||!valid(enemies[receipt.target]))){M.receiptExpire++;receipt=null;log(t,"receipt_expire");}}
  function chooseGuard(n,t,d,origin){
   let pool=allies.filter(a=>a.hp>eps&&dist(origin,a)<=n.range+eps);
   if(n.guard_target_policy==="self")return unit.hp>eps?unit:null;
   if(!pool.length)return null;
   // _support_candidates(..., true) includes self, even solo; _same_p0_support_party returns true for own ID.
   if(opt.selfUltimate&&n.slot==="ultimate"&&line==="b")return unit.hp>eps?unit:null;
   let weak=[...pool].sort((a,b)=>a.hp-b.hp||a.id-b.id)[0];
   if(d.mechanic?.mode==="PREDICTED_PREVENTABLE_HP_SELECTOR"){
    let scored=pool.map(a=>{let current=a.until>t?a.shield:0,cap=n.guard_capacity_ratio*a.max,committed=enemies.filter(e=>valid(e)&&e.pending&&e.pending.target===a.id&&e.pending.at>(opt.selectorAware?q(t+Math.max(.25,n.cast_time/(1+mods(n.slot).cast))*S):t)+eps&&e.pending.at<=(opt.selectorAware?q(t+Math.max(.25,n.cast_time/(1+mods(n.slot).cast))*S):t)+n.duration+eps).reduce((x,e)=>x+e.pending.damage,0);
     return {a,score:Math.min(Math.max(0,cap-current),Math.max(0,committed-current),a.hp)};}).sort((a,b)=>b.score-a.score||a.a.id-b.a.id);
    if(scored[0].score>eps)return scored[0].a;
   }return weak;
  }
  function select(n,t){
   if(opt.drop===n.family||cd[n.slot]>t+eps)return null;
   const d=getDelta(n),cap=d.target_limit??n.target_limit;
   if(n.effect==="guard"){
    let a=chooseGuard(n,t,d,unit);if(!a)return null;
    let current=a.until>t?a.shield:0,threat=enemies.some(e=>valid(e)&&e.pending?.target===a.id);
    // observed threat only; source-like low HP fallback; same policy across variants
    if(current>=n.guard_capacity_ratio*a.max-eps||(!threat&&a.hp>.79))return null;
    let weakest=allies.filter(x=>x.hp>eps&&dist(unit,x)<=n.range+eps).sort((a,b)=>a.hp-b.hp||a.id-b.id)[0];return {n,d,a,guardChanged:!!weakest&&weakest.id!==a.id,score:(n.slot==="ultimate"?1.2:.8)+(1-a.hp)+(threat?.65:0),origin:{x:unit.x,y:unit.y}};
   }
   if(n.effect==="mobility"){
    const e=liveEnemies().sort((a,b)=>dist(unit,a)-dist(unit,b))[0];if(!e||dist(unit,e)<=by.basic.range+1.1)return null;
    return {n,d,target:e,score:.62,origin:{x:unit.x,y:unit.y}};
   }
   let pool=liveEnemies().filter(e=>dist(unit,e)<=n.range+eps);if(!pool.length)return null;
   let arr=pool.map(e=>{let h=ang(unit,e),count=n.shape==="line"?lineTargets(unit,h,n,cap).length:1;
    let predicted=factor(n)*guard(e,t)*count,skillOwn=own(e,t);
    let priority=n.slot==="basic"?.60:1;
    if(!isRaw&&branch==="long_thuong"&&skillOwn&&["active_03","active_04","ultimate"].includes(n.slot))priority*=1.14;
    if(!isRaw&&branch==="ho_quan_thuong"&&["active_02","active_04"].includes(n.slot)&&e.pending&&(line==="b"?e.pending.target===0:e.pending.target!==0))priority*=1.15;
    return {n,d,target:e,heading:h,origin:{x:unit.x,y:unit.y},score:Math.min(predicted,pool.reduce((x,z)=>x+z.hp,0))*priority,cap};
   });
   return arr.sort((a,b)=>b.score-a.score||dist(unit,a.target)-dist(unit,b.target)||a.target.id-b.target.id)[0];
  }
  function hit(t,cast,e,weight,second=false){
   if(!valid(e)){M.miss++;note(cast.n.slot,"miss");return false;}
   const n=cast.n,base=factor(n)*weight*guard(e,t),hp=e.hp,damage=Math.min(hp,Math.max(0,base));e.hp=Math.max(0,hp-damage);M.useful+=damage;M.hits++;note(n.slot,"useful",damage);note(n.slot,"hits");
   if(hp>eps&&e.hp<=eps)M.kills++;
   if(damage>base+eps||e.hp<0)invariant++;
   if(damage>eps&&!cast.used){let m=cast.d.mechanic;
    if(m?.mode==="OWN_MAIN_TARGET_RECEIPT_CREATE"&&e.id===cast.target.id&&e.hp>eps){receipt={target:e.id,until:t+3};M.receiptCreate++;note(n.slot,"receiptCreate");log(t,"receipt_create",{target:e.id,root:cast.root});cast.used=true;}
    else if(["OWN_RECEIPT_CONSUME","OWN_RECEIPT_SPLIT"].includes(m?.mode)&&e.id===cast.target.id&&own(e,t)&&(m.mode!=="OWN_RECEIPT_SPLIT"||cast.split||cast.deferred)){
     receipt=null;M.receiptUse++;note(n.slot,"receiptUse");cast.used=true;log(t,"receipt_consume",{root:cast.root,target:e.id,slot:n.slot});if(m.mode==="OWN_RECEIPT_CONSUME"&&m.cdReduction)cd[n.slot]=q(cast.start+cast.cooldown*(1-m.cdReduction));}
   }log(t,"hit",{root:cast.root,slot:n.slot,target:e.id,weight,damage:rnd(damage),guard:guard(e,t),second});return damage>eps;
  }
  function release(t,c){
   let n=c.n,d=c.d,m=d.mechanic;
   if(n.effect==="guard"){
    const a=c.a;if(a.hp<=eps||dist(unit,a)>n.range+eps){M.guardWasted++;note(n.slot,"wasted");log(t,"guard_invalid",{root:c.root});}
    else {let cap=n.guard_capacity_ratio*a.max,current=a.until>t?a.shield:0;let prev=a.shield,oldUntil=a.until;
     if(opt.arm==="raw"||opt.arm==="raw_corrected"){a.shield=Math.max(current,cap);a.until=Math.max(a.until,t+n.duration);a.shieldRoot=c.root;}
     else if(cap>current+eps){a.shield=cap;a.until=t+n.duration;a.shieldRoot=c.root;}else{M.guardWasted++;note(n.slot,"wasted");}
     if(m?.mode==="PREDICTED_PREVENTABLE_HP_SELECTOR"&&c.guardChanged){M.guardSelect++;note(n.slot,"selector");}
     log(t,"shield",{root:c.root,target:a.id,capacity:rnd(a.shield),until:rnd(a.until),prev:rnd(prev),oldUntil});
    }
    pending=null;ready=q(t+rec);return;
   }
   if(n.effect==="mobility"){
    if(valid(c.target)){let dd=dist(unit,c.target),move=Math.min(n.range,Math.max(0,dd-by.basic.range*.8));if(move>eps){let a=ang(unit,c.target);unit.x+=Math.cos(a)*move;unit.y+=Math.sin(a)*move;M.mobility++;note(n.slot,"move");}}
    pending=null;ready=q(t+rec);return;
   }
   let heading=c.heading, e=c.target;
   let correct=m?.mode==="ONE_RELEASE_AIM_CORRECTION"&&valid(e)&&dist(c.origin,e)<=n.range+eps&&Math.abs(ad(ang(c.origin,e),heading))<=(opt.aimDegrees??20)*Math.PI/180+eps;
   if(correct&&(opt.arm==="trial"||opt.aimDegrees!==undefined)){
    // Only change heading if the original committed ray would miss the original target.
    correct=!inLine(e,c.origin,heading,n);
   }
   if(correct){let change=Math.abs(ad(ang(c.origin,e),heading));heading=ang(c.origin,e);if(change>eps){M.aim++;note(n.slot,"aim");log(t,"aim",{root:c.root,delta:rnd(change*180/Math.PI)});}}
   let pool=n.shape==="line"?lineTargets(c.origin,heading,n,c.cap):valid(e)&&dist(unit,e)<=n.range+eps?[e]:[];
   if(m?.mode==="ONE_RELEASE_AIM_CORRECTION"&&correct)pool=pool.filter(x=>x.id===e.id); // if correction used, cannot hit a different front target
   c.heading=heading;
   let split=m?.mode==="OWN_RECEIPT_SPLIT"&&own(e,t)&&pool.some(x=>x.id===e.id);
   if(split&&(opt.arm==="trial"||opt.splitPolicy==="guard_only")){
    const deadline=q(t+m.schedule[1][0]),expiry=guardUntil(e,t),first=factor(n)*m.schedule[0][1]*guard(e,t);
    // Conservative alternative: only spend the extra root time when an observed active guard expires by the second scheduled hit.
    split=expiry>t+eps&&expiry<=deadline+eps&&e.hp>first+eps;
   }
   if(split&&opt.splitPolicy==="defer"){const expiry=guardUntil(e,t),deadline=q(expiry);if(expiry>t+eps&&deadline<=t+.5+eps&&receipt.until>deadline+eps&&e.hp>factor(n)*guard(e,t)+eps){c.deferred=true;c.follow=e;c.next=deadline;c.weight=1;c.stage=2;M.defer++;note(n.slot,"defer");pending=c;log(t,"defer",{root:c.root,target:e.id,deadline,expiry});return;}split=false;}
   if(opt.splitPolicy==="single")split=false;
   c.split=Boolean(split);
   if(split){M.split++;note(n.slot,"split");c.follow=e;c.next=q(t+m.schedule[1][0]);c.weight=m.schedule[1][1];pool=pool.filter(x=>x.id===e.id);log(t,"split",{root:c.root,target:e.id,second:c.next,observedGuardUntil:rnd(guardUntil(e,t))});}
   if(pool.length===0){M.miss++;note(n.slot,"miss");log(t,"miss",{root:c.root,slot:n.slot});}
   for(const tar of pool)hit(t,c,tar,split?m.schedule[0][1]:1);
   if(split&&valid(e)){pending=c;c.stage=2;return;}
   if(split){M.splitMiss2++;note(n.slot,"splitMiss2");}
   pending=null;ready=q(t+(n.slot==="basic"?.375:rec));
  }
  for(let tick=0;tick<=T/dt;tick++){
   let t=tick*dt;updatePos(t);advanceReceipt(t);
   // incoming actions are committed one tick cycle ahead, only currently pending attacks are visible to the selector
   for(const e of enemies){
    if(!valid(e)){e.pending=null;continue;}
    if(e.pending&&e.pending.at<=t+eps){let a=allies[e.pending.target];if(a.hp>eps){let dmg=e.pending.damage*(a.id===0?mods("incoming_direct",true).guard:1), absorbed=Math.min(dmg,a.until>t?a.shield:0);a.shield=Math.max(0,a.shield-absorbed);a.hp=Math.max(0,a.hp-(dmg-absorbed));if(a.id===0)M.shieldSelf+=absorbed;else M.shieldAlly+=absorbed;log(t,"incoming",{target:a.id,attacker:e.id,damage:rnd(dmg),absorbed:rnd(absorbed),hp:rnd(a.hp)});}e.pending=null;e.attackAt=q(t+Math.max(.25,p.rate-(p.windup??.75)));}
    if(!e.pending&&e.attackAt<=t+eps){let alive=allies.filter(a=>a.hp>eps);if(alive.length){let id=0;if(p.party>1){let preferred=p.id.startsWith("party_focus")?((Math.floor(t/9)+2)%p.party):((Math.floor(t/3)+e.id+1)%p.party);id=alive.find(a=>a.id===preferred)?.id??alive[0].id;}e.pending={target:id,at:q(t+(p.windup??.75)),damage:p.hit};log(t,"enemy_commit",{attacker:e.id,target:id,at:e.pending.at});}}
   }
   // Supplemental party fixtures: fixed normalized ally basic packets, no claimed native AI/skill mechanics.
   if(p.allyAttack)for(const a of allies.slice(1)){if(a.hp<=eps||tick%10!==a.id%10)continue;let e=liveEnemies().filter(e=>dist(a,e)<=4.5).sort((e,f)=>dist(a,e)-dist(a,f)||e.id-f.id)[0];if(e){let amount=Math.min(e.hp,p.allyAttack*guard(e,t));e.hp-=amount;M.allyUseful+=amount;}}
   if(liveEnemies().length===0)break;if(unit.hp<=eps){pending=null;continue;}
   if(pending&&pending.next<=t+eps){let c=pending;if(c.stage===2){let e=c.follow,n=c.n,legal=valid(e)&&dist(c.origin,e)<=n.range+eps&&(n.shape!=="line"||inLine(e,c.origin,c.heading,n));if(legal){if(c.deferred){M.deferHit++;note(n.slot,"deferHit");}else{M.splitHit2++;note(n.slot,"splitHit2");}hit(t,c,e,c.weight,true);}else{if(c.deferred){M.deferMiss++;note(n.slot,"deferMiss");}else{M.splitMiss2++;note(n.slot,"splitMiss2");}M.miss++;log(t,"late_miss",{root:c.root,target:e?.id});}pending=null;ready=q(t+rec);}else release(t,c);}
   if(!pending&&t+eps>=ready){let choices=active.map(n=>select(n,t)).filter(Boolean).sort((a,b)=>b.score-a.score||slots.indexOf(a.n.slot)-slots.indexOf(b.n.slot));
    if(choices.length){let c=choices[0],n=c.n,z=mods(n.slot),basic=n.slot==="basic";
     let windup=basic?.375:Math.max(.25,n.cast_time/(1+z.cast))*S, cooldown=basic?Math.max(1.125,n.cooldown*S/(1+z.attack)):Math.max(.25,n.cooldown/(1+z.cd))*S;
     c.start=t;c.cooldown=cooldown;c.next=q(t+windup);c.stage=1;c.root=++root;cd[n.slot]=q(t+cooldown);pending=c;M.casts++;M.rootTime+=q(windup);note(n.slot,"casts");log(t,"cast",{root:c.root,slot:n.slot,target:c.target?.id??c.a?.id,release:c.next});
    }else{M.readyIdle++;const e=liveEnemies().sort((a,b)=>dist(unit,a)-dist(unit,b))[0];if(e){let dd=dist(unit,e),move=Math.min(.30,Math.max(0,dd-by.basic.range*.9));if(move>eps){let h=ang(unit,e);unit.x+=Math.cos(h)*move;unit.y+=Math.sin(h)*move;}}}
   }
  }
  M.selfHP=unit.hp;M.allyHP=allies.slice(1).reduce((v,a)=>v+a.hp,0);M.dead=unit.hp<=eps?1:0;M.allyDead=allies.slice(1).filter(a=>a.hp<=eps).length;
  if(M.receiptUse>M.receiptCreate||M.splitHit2+M.splitMiss2>M.split||M.deferHit+M.deferMiss>M.defer||M.useful+M.allyUseful>enemies.reduce((x,e)=>x+e.max,0)+eps||Object.values(M).some(x=>!Number.isFinite(x)||x< -eps))invariant++;
  return {m:M,per,invariant,trace};
 }
 const empty=()=>({n:0,changed:0,delta:{},wins:{},losses:{}}),sum=(o,b,c)=>{o.n++;let changed=false;for(const k of metrics){let d=c[k]-b[k];if(Math.abs(d)>1e-8){changed=true;o.delta[k]=(o.delta[k]??0)+d;let v=d>0?o.wins:o.losses;v[k]=(v[k]??0)+1;}}if(changed)o.changed++;};
 const modelSummary={},roleSummary={},familySummary={},scopeSummary={},traceCases=[],ablationRows=[],baselineRows=[],alternativeSummary={},alternativeRows=[],examples={},record=(k,a,b,meta)=>{let o=modelSummary[k]??(modelSummary[k]=empty());sum(o,a.m,b.m);if((Math.abs(a.m.useful-b.m.useful)>.01||Math.abs(a.m.allyHP-b.m.allyHP)>.01||a.m.dead!==b.m.dead)&&!examples[k])examples[k]=meta;};
 let evaluations=0,violations=0;
 const runCase=(b,v,L,p,opt)=>{let z=sim(b,v,L,p,opt);evaluations++;violations+=z.invariant;return z;};
 for(const b of branches)for(const v of variants)for(const L of levels)for(const p of profiles){
  const split=[25,70].includes(L)?"holdout":"screen",key=[b,v,L,p.id],base=runCase(b,v,L,p,{arm:"base"}),raw=runCase(b,v,L,p,{arm:"raw"}),norm=runCase(b,v,L,p,{arm:"raw_corrected"}),trial=runCase(b,v,L,p,{arm:"trial"});
  record(b+"|"+split+"|raw_to_corrected",raw,norm,key);record(b+"|"+split+"|corrected_to_authored",norm,base,key);record(b+"|"+split+"|authored_to_trial",base,trial,key);
  const compact=m=>metrics.map(k=>rnd(m[k]));
  const tests=[];if(b==="pha_tran_thuong"&&v.endsWith(".b"))for(const degrees of [25,30,35])tests.push(["aim"+degrees,{aimDegrees:degrees}]);if(b==="long_thuong"){if(v.endsWith(".b"))tests.push(["conditional_split",{splitPolicy:"guard_only"}],["single_fallback",{splitPolicy:"single"}],["deferred_single",{splitPolicy:"defer"}]);tests.push(["p01_payoff_scope",{passiveScopeOverride:{family:"tmb.skill.spear.long_thuong.passive_01",scope:["active_03","active_04"]}}]);}if(b==="ho_quan_thuong"){if(v.endsWith(".a"))tests.push(["selector_after_release",{selectorAware:true}]);if(v.endsWith(".b"))tests.push(["self_ultimate",{selfUltimate:true}]);}for(const [name,options] of tests){let z=runCase(b,v,L,p,{arm:"base",...options});sum(alternativeSummary[b+"|"+name+"|"+split]??(alternativeSummary[b+"|"+name+"|"+split]=empty()),base.m,z.m);sum(alternativeSummary[b+"|"+name+"|"+p.id]??(alternativeSummary[b+"|"+name+"|"+p.id]=empty()),base.m,z.m);alternativeRows.push([...key,name,compact(z.m)]);}

  baselineRows.push([...key,compact(raw.m),compact(norm.m),compact(base.m),compact(trial.m)]);
  for(const f of w.families.filter(f=>f.branch===b||f.branch==="common")){
   const z=runCase(b,v,L,p,{arm:"base",drop:f.id}),o=familySummary[f.id]??(familySummary[f.id]={screen:empty(),holdout:empty(),byVariant:{},mechanic:empty()});sum(o[split],z.m,base.m);sum(o.byVariant[v]??(o.byVariant[v]=empty()),z.m,base.m);
   const isP=f.slot.startsWith("passive")||f.slot==="innate";
   if(isP){let s=runCase(b,v,L,p,{arm:"base",unscoped:f.id});sum(scopeSummary[f.id]??(scopeSummary[f.id]=empty()),s.m,base.m);}
   else if(f.forms.some(n=>n.candidateDelta.mechanic||n.candidateDelta.target_limit!==undefined)){let no=runCase(b,v,L,p,{arm:"base",mechanicDrop:f.id});sum(o.mechanic,no.m,base.m);}
   ablationRows.push([...key,f.id,compact(z.m)]);
  }
 }
 for(const b of branches)for(const tier of ["immortal","divine","rare"])for(const L of levels)for(const p of profiles){
  let a=baselineRows.find(r=>r[0]===b&&r[1]===tier+".a"&&r[2]===L&&r[3]===p.id),c=baselineRows.find(r=>r[0]===b&&r[1]===tier+".b"&&r[2]===L&&r[3]===p.id);let as=Object.fromEntries(metrics.map((k,i)=>[k,a[6][i]])),bs=Object.fromEntries(metrics.map((k,i)=>[k,c[6][i]]));sum(roleSummary[b+"|"+p.id]??(roleSummary[b+"|"+p.id]=empty()),as,bs);
 }
 // Focused exact-node state fixtures: separate from full rotation counts.
 const focus={aim:[],split:[],shield:[]};
 for(const v of ["immortal.b","divine.b","rare.b"])for(const L of levels){
  for(const n of load("pha_tran_thuong",v).filter(n=>n.delta.mechanic?.mode==="ONE_RELEASE_AIM_CORRECTION"))for(const deg of [0,5,10,15,20,21,30])for(const r of [2.8,n.range*.9,n.range+.1]){
   const rad=deg*Math.PI/180,old=Math.abs(r*Math.sin(rad))<=.85&&r*Math.cos(rad)<=n.radius,corrected=deg<=20&&r<=n.range&&r<=n.radius;focus.aim.push([n.id,L,deg,rnd(r),old,old||corrected]);
  }
  for(const n of load("long_thuong",v).filter(n=>n.delta.mechanic?.mode==="OWN_RECEIPT_SPLIT"))for(const g of [0,.25,.5,1])for(const hp of [.1,.6,1.4])for(const legal of [false,true]){
   let packet=n.damage_ratio*(1+((n.slot==="ultimate"?8:6)-1)*((L-1)/99)**1.35)*.043,sc=n.delta.mechanic.schedule,delay=q(sc[1][0]),f=g>0?.65:1,second=g>delay?.65:1,base=Math.min(hp,packet*f),h1=Math.min(hp,packet*f*sc[0][1]),h2=legal?Math.min(hp-h1,packet*second*sc[1][1]):0;
   let trial=g>0&&g<=delay&&hp>h1+eps;focus.split.push([n.id,L,g,hp,legal,rnd(base),rnd(h1+h2),rnd(trial?h1+h2:base),trial]);
  }
 }
 for(const v of variants)for(const n of load("ho_quan_thuong",v).filter(n=>n.effect==="guard"))for(const old of [0,.2,.6,.8])for(const expiry of [0,2,7,10]){let cap=n.guard_capacity_ratio,duration=n.duration;focus.shield.push([n.id,old,expiry,cap,duration,Math.max(old,cap),Math.max(expiry,duration),cap>old?cap:old,cap>old?duration:expiry]);}
 let pairSignatures=[];for(const f of w.families.filter(f=>f.slot.startsWith("passive")||f.slot==="innate"))for(const a of f.forms.filter(n=>n.lineage==="a")){let b=f.forms.find(n=>n.tier===a.tier&&n.rarity===a.rarity&&n.lineage==="b");if(!b)continue;let z=n=>JSON.stringify([n.candidateDelta.passive_modifiers??src[n.id].passive_modifiers,n.candidateDelta.passiveScope??null]);pairSignatures.push({a:a.id,b:b.id,same:z(a)===z(b),rare:!!a.rarity});}
 for(const [k,key] of Object.entries(examples)){let [b,v,L,pid]=key,p=profiles.find(x=>x.id===pid);let arms=k.endsWith("authored_to_trial")?["base","trial"]:k.endsWith("raw_to_corrected")?["raw","raw_corrected"]:["raw_corrected","base"];traceCases.push({key,comparison:k,arms:arms.map(arm=>({arm,...sim(b,v,L,p,{arm,trace:true})}))});}
 const tidy=o=>JSON.parse(JSON.stringify(o,(k,v)=>typeof v==="number"?rnd(v):v));
 return tidy({status:"SYNTHETIC_DESIGN_HOLD",sourceMatches,sourceMismatch,manifestMismatch,evaluations,violations,baselineCases:baselineRows.length,ablationCases:ablationRows.length,modelSummary,roleSummary,familySummary,scopeSummary,pairSignatures,focus,traceCases,baselineRows,ablationRows,alternativeSummary,alternativeRows,columns:{baseline:["branch","form","level","profile","raw","rawCorrected","authored","trial"],ablation:["branch","form","level","profile","familyRemoved","metrics"],alternative:["branch","form","level","profile","trial","metrics"],metrics,focusAim:["id","level","degrees","range","oldHit","correctionHit"],focusSplit:["id","level","guardRemaining","targetHP","secondLegal","oneHit","authoredSplit","conditionalTrial","trialSelected"],shield:["id","oldCapacity","oldExpiry","newCapacity","newDuration","rawMergeCapacity","rawMergeDuration","rootCapacity","rootDuration"]},settings:{dt,T,S,rec,profiles,variants,levels,assumptions:"Normalized deterministic 60s finite HP, actual moving geometry .85 line half-width, no respawns, simulated observed enemy commitments, source coefficients and M17 envelope; synthetic HP/damage/AI/crit expectation and positions, no native Core/gear/terrain/Boss. Candidate passive scopes and root-consistent shields vs source-like aggregate; heavy party profiles no ally attacks; two supplemental sustain profiles use fixed normalized ally attacks (0.025 before guard) and slower/lower damage, including 1.25s synthetic telegraph. Source support candidates include self in solo and party; combat continues for allies after caster death. Party survival conditional on simulated incoming and optional fixed normalized ally attacks. Rare forms equip rare ultimate/P05 only. Ablation removes whole family, not ownership or learned gate; mechanism removal clears named family delta only. Holdout levels 25,70."}});
}
const paths=process.argv.slice(2);const j=JSON.parse(fs.readFileSync(paths[0]||"docs/design/TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json",'utf8'));const w=j.pending_systems_review.final_shared_contract.total_skill_mechanic_authoring.passive_talent_identity_next_school.w04;const s=JSON.parse(fs.readFileSync(paths[1]||"godot/data/combat/v63_spear_combat_catalog.json",'utf8'));const a=JSON.parse(fs.readFileSync(paths[2]||"godot/data/presentation/pixel_fantasy_skill_atlas_v1.json",'utf8'));const out=run(w,s,a);fs.writeFileSync(paths[3]||'w04_spear_reproduced.json',JSON.stringify(out));if(out.violations||out.sourceMismatch.length||out.manifestMismatch.length)process.exitCode=1;console.log(JSON.stringify({evaluations:out.evaluations,violations:out.violations,sourceMatches:out.sourceMatches}));
