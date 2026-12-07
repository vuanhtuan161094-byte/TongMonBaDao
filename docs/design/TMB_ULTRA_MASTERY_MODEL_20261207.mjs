// Design only. Exact source pin f0f2843912a19ca6db88c51bf3c582df05d25fa2. Run from repository root.
import fs from 'node:fs';
const nodes=JSON.parse(fs.readFileSync('godot/data/combat/v63_sword_combat_catalog.json','utf8')).skills;
function ultraLab(nodes){
 const round=(x,d=3)=>+x.toFixed(d),ceil=s=>Math.ceil((s-1e-9)/.25)*.25;
 const G=(r,f=1)=>1.65**(r-1)*1.03**(f-1);
 const core=(r,b,f=1,bf=f)=>({atk:20*G(r,f)+3*G(b,bf),def:12*G(r,f)+7*G(b,bf),hp:100*G(r,f)+90*G(b,bf)});
 const post=(a,d,ratio)=>a*ratio*2*a/(2*a+d);
 const configs=[{id:"old20",k:{basic:1.2,active:1.2,ultimate:1.2},p:.85},{id:"master",k:{basic:2.5,active:4,ultimate:5},p:.85},{id:"grandmaster",k:{basic:3.5,active:6,ultimate:8},p:1.35},{id:"ultra_original_curve",k:{basic:5,active:8,ultimate:10},p:.85},{id:"ultra",k:{basic:5,active:8,ultimate:10},p:1.35}];
 const u=l=>(l-1)/99, mult=(c,slot,l)=>1+((c.k[slot]||1)-1)*u(l)**c.p;
 const guard=(b,l)=>Math.max(b,Math.min(.55,1-(1-b)**(1+2*u(l)**.85)));
 const levels=[1,10,20,40,60,80,100];
 const curves=configs.map(c=>({id:c.id,p:c.p,levels:levels.map(l=>({level:l,...Object.fromEntries(["basic","active","ultimate"].map(s=>[s,round(mult(c,s,l))]))}))}));
 const branches=["ngu_kiem","sat_kiem","ho_kiem"],forms=[["human","base",1],["immortal","a",11],["immortal","b",11],["divine","a",21],["divine","b",21]];
 const coreRatios=[0,1,2,3,4,5].map(gap=>{let a=core(1,1),b=core(1+gap,1+gap);return {gap,core:round(G(1+gap),4),relative_target_hp_fraction_for_same_packet:round((post(a.atk,b.def,1)/b.hp)/(post(a.atk,a.def,1)/a.hp),4),equal_continuous_dps_multiplier_to_tie_ttk:round((b.hp/post(a.atk,b.def,1))/(a.hp/post(b.atk,a.def,1)),4)}});
 const pick=(b,g,l)=>nodes.filter(n=>(n.branch===b||!n.branch)&&n.generation===g&&(n.lineage===l||n.lineage==="base")&&n.variant_type!=="rare_replacement"&&["basic","active","ultimate"].includes(n.slot)&&["damage","guard"].includes(n.effect));
 const winding=n=>ceil(n.slot==="basic"?.25*1.5:Math.max(.25,n.cast_time)*1.5);
 const rec=n=>n.slot==="basic"?.25*1.5:.5*1.5;
 const cd=n=>ceil(Math.max(n.slot==="basic"?.75:.25,n.cooldown)*1.5);
 const travel=(n,d)=>n.effect==="damage"&&n.projectile_speed>0?ceil(d/n.projectile_speed*1.5):0;
 function actor(branch,gen,lineage,r,b,level,config,focus,policy,dist){
  const s=core(r,b);const skills=pick(branch,gen,lineage).filter(n=>n.effect==="guard"||dist<=n.range);
  return {branch,gen,lineage,r,b,level,config,focus,policy,dist,...s,left:s.hp,skills,ready:Object.fromEntries(skills.map(n=>[n.id,0])),busy:0,pending:[],guards:[],casts:0,damage:0,prevented:0,overkill:0,firstHit:null,firstDeath:null,maxPacket:0,bySlot:{basic:0,active:0,ultimate:0}};
 }
 const skillLv=(a,n)=>a.focus==="all"||a.focus===n.family_id||a.focus===n.slot?a.level:1;
 const amount=(a,n)=>n.effect==="damage"?n.damage_ratio*mult(a.config,n.slot,skillLv(a,n)):guard(n.power,skillLv(a,n));
 const residual=(a,t)=>1-Math.max(0,...a.guards.filter(g=>g.end>t).map(g=>g.power));
 function choose(a,t,threats,openings,count){
  if(a.left<=0||t+1e-9<a.busy)return null;
  const opts=a.skills.filter(n=>{
   if(a.ready[n.id]>t+1e-9)return false;
   if(a.policy==="ready")return true;
   if(n.effect==="guard"){
    const arrive=t+winding(n);return threats.some(h=>h.t>=arrive&&h.t<=t+2.5&&h.t<arrive+n.duration&&residual(a,h.t)>1-amount(a,n)+1e-9);
   }
   if(a.branch==="sat_kiem"&&n.slot==="ultimate"&&openings.length&&t<a.ready[n.id]+8&&!openings.some(([x,y])=>t+winding(n)+travel(n,a.dist)>=x&&t+winding(n)+travel(n,a.dist)<y))return false;
   return true;
  });
  opts.sort((x,y)=>{
   const score=n=>a.policy==="ready"?(n.slot==="ultimate"?100:n.slot==="active"?50:0):n.effect==="guard"?200+amount(a,n):n.slot==="ultimate"?100:n.slot==="active"?20+amount(a,n)*Math.min(count,n.target_limit||1):1;
   return score(y)-score(x)||x.id.localeCompare(y.id);
  });
  return opts[0]||null;
 }
 function start(a,n,t){
  a.ready[n.id]=t+cd(n);a.busy=t+winding(n)+rec(n);a.casts++;
  a.pending.push({n,t:t+winding(n)+travel(n,a.dist),amount:amount(a,n)});
 }
 function events(a,t){
  const due=a.pending.filter(x=>x.t<=t+1e-9);a.pending=a.pending.filter(x=>x.t>t+1e-9);
  for(const x of due.filter(x=>x.n.effect==="guard"))a.guards.push({end:t+x.n.duration,power:x.amount});
  return due.filter(x=>x.n.effect==="damage");
 }
 // Fixed geometry, source packet coefficients, no native consumer or source acquisition simulation.
 // Rotation counts uncapped damage potential; threat is a scripted telegraph on one protected actor.
 function rotation(b,g,l,r,c,level,focus,sc,policy){
  const count=sc==="cluster"?3:1,dist=sc==="range"?6:2;
  const a=actor(b,g,l,r,r,level,c,focus,policy,dist),target=core(r,r);
  const threats=sc==="telegraph"?[7,19,31,43,55,67,79,91,103,115].map((t,i)=>({t,amount:target.hp*(i%3===2?.25:.12)})):[];
  const openings=sc==="telegraph"?[[5,10],[55,60],[105,110]]:[];
  let prevented=0,opening=0,raw=0,maxPacket=0,hitCount=0;
  for(let i=0;i<480;i++){
   const t=i*.25;
   for(const x of events(a,t)){
    const d=post(a.atk,target.def,x.amount),n=Math.min(count,x.n.target_limit||1);
    raw+=d*n;maxPacket=Math.max(maxPacket,d);hitCount+=n;a.bySlot[x.n.slot]+=d*n;
    if(openings.some(([lo,hi])=>t>=lo&&t<hi))opening+=d*n;
   }
   for(const h of threats.filter(h=>h.t===t))prevented+=h.amount*(1-residual(a,t));
   const n=choose(a,t,threats,openings,count);if(n)start(a,n,t);
  }
  return {branch:b,generation:g,lineage:l,realm:r,config:c.id,level,focus,scenario:sc,policy,damage_hp_units:round(raw/target.hp),max_packet_hp:round(maxPacket/target.hp),opening_hp_units:round(opening/target.hp),prevented_hp_units:round(prevented/a.hp),casts:a.casts,hitCount,bySlot:Object.fromEntries(Object.entries(a.bySlot).map(([k,v])=>[k,round(v/target.hp)]))};
 }
 // Simultaneous impact batches, deterministic no crit, guard applied before same-step damage.
 // Both actors same school/branch/form unless caller explicitly chooses successor. No movement, mobs, actual PvP mode or rewards.
 function duel(b,g,l,r,c,level,focus,gap,track,enemyLevel,policy,enemyForm=null,dist=2){
  const er=r+(track==="body"?0:gap),eb=r+(track==="tuvi"?0:gap);
  const a=actor(b,g,l,r,r,level,c,focus,policy,dist);
  const z=actor(b,enemyForm?.[0]||g,enemyForm?.[1]||l,er,eb,enemyLevel,c,"all",policy,dist);
  let result="timeout",time=120;
  for(let i=0;i<480;i++){
   const t=i*.25;
   const ea=events(a,t),ez=events(z,t);
   function take(src,dst,ev){
    let d=0;
    for(const x of ev){const raw=post(src.atk,dst.def,x.amount),net=raw*residual(dst,t);src.prevented+=0;dst.prevented+=raw-net;d+=net;src.maxPacket=Math.max(src.maxPacket,net/dst.hp);if(src.firstHit===null&&net>0)src.firstHit=t;}
    const actual=Math.min(dst.left,d);src.damage+=actual;src.overkill+=Math.max(0,d-dst.left);dst.left=Math.max(0,dst.left-d);
   }
   // Both committed batches can resolve at same instant; no ordering victory from array order.
   take(a,z,ea);take(z,a,ez);
   if(a.left<=0||z.left<=0){result=a.left<=0&&z.left<=0?"mutual":a.left<=0?"loss":"win";time=t;break;}
   const threat=x=>x.pending.filter(e=>e.n.effect==="damage").map(e=>({t:e.t}));
   const na=choose(a,t,threat(z),[],1),nz=choose(z,t,threat(a),[],1);
   if(na)start(a,na,t);if(nz)start(z,nz,t);
  }
  return {branch:b,generation:g,lineage:l,realm:r,enemy_realm:er,enemy_body:eb,config:c.id,level,focus,gap,track,enemyLevel,policy,enemy_form:enemyForm?.join("/")||g+"/"+l,dist,result,time,remaining_hp:round(a.left/a.hp),enemy_remaining_hp:round(z.left/z.hp),max_packet_hp:round(a.maxPacket),first_hit:a.firstHit,casts:a.casts,overkill_hp:round(a.overkill/z.hp)};
 }
 const rotations=[];
 for(const [g,l,r] of forms)for(const b of branches)for(const c of configs)for(const lv of [1,20,40,60,80,100])for(const sc of ["single","cluster","range","telegraph"])for(const policy of ["ready","tactical"])rotations.push(rotation(b,g,l,r,c,lv,"all",sc,policy));
 const focused=[];
 for(const c of configs)for(const b of branches)for(const focus of ["basic","active","ultimate","all"])for(const sc of ["single","cluster","telegraph"])focused.push(rotation(b,"human","base",1,c,100,focus,sc,"tactical"));
 const duels=[];
 for(const [g,l,r] of forms)for(const b of branches)for(const c of configs)for(const gap of [0,1,2,3])for(const track of gap===0?["both"]:["both","tuvi","body"])for(const lv of [40,100])for(const enemyLevel of gap===0?[1,100]:[1])duels.push(duel(b,g,l,r,c,lv,"all",gap,track,enemyLevel,"tactical"));
 const focusDuels=[];
 for(const c of configs)for(const b of branches)for(const focus of ["basic","active","ultimate","all"])for(const gap of [0,1,2,3])focusDuels.push(duel(b,"human","base",1,c,100,focus,gap,"both",1,"tactical"));
 const transitions=[];
 for(const [r,g,l,ng,nl] of [[10,"human","base","immortal","a"],[10,"human","base","immortal","b"],[20,"immortal","a","divine","a"],[20,"immortal","b","divine","b"]])for(const b of branches)for(const c of configs)transitions.push(duel(b,g,l,r,c,100,"all",1,"both",1,"tactical",[ng,nl]));
 const burst=[];
 const h=core(1,1);for(const c of configs)for(const n of nodes.filter(n=>n.slot==="ultimate"&&n.effect==="damage"))for(const lv of [20,40,60,80,100]){
  const r=n.generation==="human"?1:n.generation==="immortal"?11:21;
  const a=core(r,r);
  burst.push({id:n.id,branch:n.branch,variant:n.variant_type,config:c.id,level:lv,ratio:round(n.damage_ratio*mult(c,"ultimate",lv)),windup:winding(n),cd:cd(n),hp_fractions:[0,1,2,3].map(gap=>{const e=core(r+gap,r+gap);return round(post(a.atk,e.def,n.damage_ratio*mult(c,"ultimate",lv))/e.hp);}),same_tier_guard55_fraction:round(post(a.atk,a.def,n.damage_ratio*mult(c,"ultimate",lv))*.45/a.hp)});
 }
 const sourceUltimate=nodes.filter(n=>n.tier==="human"&&n.slot==="ultimate").map(n=>({id:n.id,branch:n.branch,name:n.name,ratio:n.damage_ratio,power:n.power,cast:n.cast_time,cd:n.cooldown,windup:winding(n),world_cd:cd(n),guardDuration:n.duration}));
 const hpSensitivity=configs.map(c=>({id:c.id,ngu_kiem_ult:[1,2,3,5,10].map(hp=>({hp_factor:hp,packet_fraction:round(post(h.atk,h.def,3*mult(c,"ultimate",100))/(h.hp*hp))})),sat_kiem_ult:[1,2,3,5,10].map(hp=>({hp_factor:hp,packet_fraction:round(post(h.atk,h.def,3.6*mult(c,"ultimate",100))/(h.hp*hp))}))}));
 const compare=configs.map(c=>{
  const rr=rotations.filter(x=>x.generation==="human"&&x.level===100&&x.scenario==="single"&&x.policy==="tactical"&&x.config===c.id);
  const d=duels.filter(x=>x.config===c.id&&x.level===100&&x.enemyLevel===1&&x.track==="both");
  const equal=duels.filter(x=>x.config===c.id&&x.level===100&&x.enemyLevel===100&&x.gap===0);
  return {id:c.id,rotation:rr.map(x=>({branch:x.branch,hp_units:x.damage_hp_units,ratio_to_lv1:round(x.damage_hp_units/rotations.find(y=>y.branch===x.branch&&y.generation==="human"&&y.level===1&&y.scenario==="single"&&y.policy==="tactical"&&y.config===c.id).damage_hp_units),max_packet_hp:x.max_packet_hp,casts:x.casts})),gap_results:[0,1,2,3].map(gap=>{const v=d.filter(x=>x.gap===gap);return {gap,n:v.length,win:v.filter(x=>x.result==="win").length,loss:v.filter(x=>x.result==="loss").length,mutual:v.filter(x=>x.result==="mutual").length,timeout:v.filter(x=>x.result==="timeout").length,median_time:round(v.map(x=>x.time).sort((a,b)=>a-b)[Math.floor(v.length/2)])};}),equal_mastery:{n:equal.length,mutual:equal.filter(x=>x.result==="mutual").length,median_time:round(equal.map(x=>x.time).sort((a,b)=>a-b)[Math.floor(equal.length/2)]),le3s:equal.filter(x=>x.time<=3).length}};
 });
 const tests=[];
 const test=(name,ok)=>tests.push({name,pass:!!ok});
 test("Locked core reference (190,23,19)",h.hp===190&&h.atk===23&&h.def===19);
 test("Locked mitigation reference 23 vs 19",Math.abs(post(23,19,1)-16.2769230769)<1e-8);
 test("No mastery stat mutation",configs.every(c=>mult(c,"basic",1)===1&&mult(c,"active",1)===1&&mult(c,"ultimate",1)===1));
 test("Caps exact and monotonic",configs.every(c=>["basic","active","ultimate"].every(s=>mult(c,s,100)===c.k[s]&&Array.from({length:99},(_,i)=>mult(c,s,i+2)>mult(c,s,i+1)).every(Boolean))));
 test("Guard independent of Ultra cap, positive residual",nodes.filter(n=>n.effect==="guard").every(n=>Array.from({length:100},(_,i)=>guard(n.power,i+1)).every(v=>v>=n.power&&v<1)));
 test("Ready rotations do not change cast/hit count when only mastery coefficient differs",rotations.filter(x=>x.config==="master"&&x.policy==="ready").every(x=>{const z=rotations.find(y=>y.config==="ultra"&&y.policy==="ready"&&y.branch===x.branch&&y.generation===x.generation&&y.lineage===x.lineage&&y.level===x.level&&y.scenario===x.scenario);return z&&x.casts===z.casts&&x.hitCount===z.hitCount;}));
 test("All packet HP damage finite/nonnegative",rotations.every(x=>Number.isFinite(x.damage_hp_units)&&x.damage_hp_units>=0)&&duels.every(x=>x.remaining_hp>=0&&x.remaining_hp<=1&&x.enemy_remaining_hp>=0&&x.enemy_remaining_hp<=1));
 test("Same-source same-mastery symmetrical duel not array-order advantage",duels.filter(x=>x.gap===0&&x.level===x.enemyLevel).every(x=>x.result==="mutual"||x.result==="timeout"));
 test("Realm offsets no beyond R30",duels.every(x=>x.enemy_realm<=30&&x.enemy_body<=30));
 test("Ultra slow curve not stronger early than same caps fast",levels.every(l=>["basic","active","ultimate"].every(s=>mult(configs[4],s,l)<=mult(configs[3],s,l)+1e-9)));
 test("All 183 source IDs unique",nodes.length===183&&new Set(nodes.map(n=>n.id)).size===183);
 test("Rare excluded from equip simulation; evaluated as isolated hypothetical packet",forms.every(([g,l])=>branches.every(b=>pick(b,g,l).every(n=>n.variant_type!=="rare_replacement"))));
 return {configs,curves,coreRatios,sourceUltimate,rotations,focused,duels,focusDuels,transitions,burst,hpSensitivity,compare,tests};
}
const result=ultraLab(nodes);
console.log(JSON.stringify(result,null,2));
if(result.tests.some(t=>!t.pass))process.exitCode=1;
