// W04 focused isolation and receipt-duration counterfactuals, design only.
const fs=require('node:fs');
function runReforge(w,source,atlas,base){
 const extract=base.slice(base.indexOf("function run("),base.indexOf(" const empty="));
 function factory(dt){
  let x=extract;
  function rep(a,b){if(!x.includes(a))throw Error("anchor missing: "+a);x=x.replace(a,b);}
  rep("dt=.25,T=60","dt="+dt+",T=60");
  rep('if(opt.drop===n.family)continue;const d=n.delta','if(opt.drop===n.family||((opt.p01Recovery||opt.p01Window)&&n.family==="tmb.skill.spear.long_thuong.passive_01"))continue;const d=n.delta');
  rep('priority*=1.14;','priority*=1.14; if(opt.payoffPriority&&branch==="long_thuong"&&line==="b"&&n.slot==="active_03"&&skillOwn&&q(t+Math.max(.25,n.cast_time/(1+mods(n.slot).cast))*S)+eps<receipt.until)priority*=opt.payoffPriority;');
  rep('if(damage>eps&&!cast.used){','if(damage>eps&&e.id===cast.target?.id&&n.slot==="active_02"&&branch==="pha_tran_thuong"&&line==="b"&&dist(cast.origin,e)>=n.range*.55&&dist(cast.origin,e)<=n.range+eps&&guard(e,t)===1){cast.precise=true;} if(damage>eps&&!cast.used){');
  rep('pending=null;ready=q(t+(n.slot==="basic"?.375:rec));','let recovery=n.slot==="basic"?.375:rec; if(opt.tipRecovery&&c.precise){recovery=Math.max(.25,recovery-opt.tipRecovery);note(n.slot,"tipRecovery");log(t,"tip_recovery",{root:c.root,seconds:opt.tipRecovery});} if(opt.p01Recovery&&n.slot==="active_03"&&line==="b"&&c.used&&c.d.mechanic?.mode==="OWN_RECEIPT_CONSUME"){recovery=Math.max(.25,recovery-opt.p01Recovery);note(n.slot,"p01Recovery");log(t,"p01_recovery",{root:c.root,seconds:opt.p01Recovery});} pending=null;ready=q(t+recovery);');
  rep("receipt={target:e.id,until:t+3}","receipt={target:e.id,until:t+(line===\"b\"?(opt.p01Window??3):3)}");
  rep("c.start=t;c.cooldown=cooldown;","c.isolated=liveEnemies().filter(e=>dist(c.origin,e)<=n.range+eps).length===1;c.start=t;c.cooldown=cooldown;");
  rep("const n=cast.n,base=factor(n)*weight*guard(e,t),hp=e.hp,damage=","const isolated=liveEnemies().filter(x=>dist(cast.origin,x)<=cast.n.range+eps).length===1; const n=cast.n,base=factor(n)*weight*guard(e,t),hp=e.hp,damage=");
  rep("if(damage>eps&&!cast.used){","if(opt.focusRefund&&branch===\"pha_tran_thuong\"&&line===\"b\"&&[\"active_01\",\"active_02\",\"active_04\",\"ultimate\"].includes(n.slot)&&cast.cap===1&&cast.isolated&&isolated&&e.id===cast.target.id&&damage>eps&&!cast.focusRefundUsed){cast.focusRefundUsed=true;cd[n.slot]=Math.max(t,q(cast.start+cast.cooldown*(1-opt.focusRefund)));note(n.slot,\"focusRefund\");log(t,\"focus_refund\",{root:cast.root,target:e.id,fraction:opt.focusRefund});} if(damage>eps&&!cast.used){");
  if(dt!==.25){rep('tick%10!==a.id%10','tick%Math.round(2.5/dt)!==Math.round(a.id*.25/dt)%Math.round(2.5/dt)');rep('Math.min(.30,Math.max(0,dd-by.basic.range*.9))','Math.min(.30*dt/.25,Math.max(0,dd-by.basic.range*.9))');}
  return new Function("w","source","atlas",x+'\n return {sim,profiles,variants,levels,sourceMatches,sourceMismatch,manifestMismatch,metrics};}\n return run(w,source,atlas);')(w,source,atlas);
 }
 const m25=factory(.25),m05=factory(.05);let evaluations=0,violations=0,rows=[],examples={},summary={};const focus=["useful","kills","selfHP","allyHP","dead","allyDead","receiptCreate","receiptUse","receiptExpire","casts","miss","hits"];
 const p01="tmb.skill.spear.long_thuong.passive_01",rnd=x=>Math.round(x*1e6)/1e6;
 function run(m,b,v,L,p,opt){let z=m.sim(b,v,L,p,opt);evaluations++;violations+=z.invariant;return z;}
 function agg(k,old,z,events){const u=summary[k]??(summary[k]={n:0,changed:0,usefulGain:0,usefulLoss:0,extraDeath:0,extraAllyDeath:0,events:0,delta:{}});u.n++;if(focus.some(k=>Math.abs(z.m[k]-old.m[k])>1e-8))u.changed++;if(z.m.useful>old.m.useful+1e-8)u.usefulGain++;if(z.m.useful<old.m.useful-1e-8)u.usefulLoss++;u.extraDeath+=Math.max(0,z.m.dead-old.m.dead);u.extraAllyDeath+=Math.max(0,z.m.allyDead-old.m.allyDead);u.events+=events;for(const k of focus)u.delta[k]=(u.delta[k]??0)+(z.m[k]-old.m[k]);}
 function compare(m,grid,b,v,L,p,opt,baseZ,name,trialOpt){let z=run(m,b,v,L,p,{...opt,...trialOpt}),event=Object.values(z.per).reduce((n,x)=>n+(x.focusRefund??0),0),split=[25,70].includes(L)?"holdout":"screen";agg([name,grid,split].join("|"),baseZ,z,event);agg([name,grid,p.id].join("|"),baseZ,z,event);rows.push([name,grid,b,v,L,p.id,focus.map(k=>rnd(baseZ.m[k])),focus.map(k=>rnd(z.m[k])),event]);if(!examples[name]&&(event||z.m.receiptUse>baseZ.m.receiptUse)&&Math.abs(z.m.useful-baseZ.m.useful)>1e-8)examples[name]={grid,b,v,L,profile:p.id,baseline:m.sim(b,v,L,p,{...opt,trace:true}),candidate:m.sim(b,v,L,p,{...opt,...trialOpt,trace:true})};return z;}
 for(const [grid,m] of [[".25",m25],[".05",m05]])for(const v of m.variants.filter(x=>x.endsWith(".b")))for(const L of m.levels)for(const p of m.profiles){
  let b="pha_tran_thuong",opt={arm:"base",aimDegrees:30},old=run(m,b,v,L,p,opt),a=run(m,b,v.replace(".b",".a"),L,p,{arm:"base"});
  for(const amount of [.15,.25]){let z=compare(m,grid,b,v,L,p,opt,old,"focusRefund"+amount,{focusRefund:amount});agg(["focusRefund"+amount+"_vs_A",grid,p.id].join("|"),a,z,Object.values(z.per).reduce((n,x)=>n+(x.focusRefund??0),0));}
  b="long_thuong";opt={arm:"base",splitPolicy:"single"};old=run(m,b,v,L,p,opt);
  for(const window of [3.5,4,5])compare(m,grid,b,v,L,p,opt,old,"p01Window"+window,{p01Window:window});
 }
 const tidy=o=>JSON.parse(JSON.stringify(o,(k,v)=>typeof v==="number"?rnd(v):v));
 return tidy({status:"DESIGN_ONLY_HOLD",evaluations,violations,sourceMatches:m25.sourceMatches,sourceMismatch:m25.sourceMismatch,manifestMismatch:m25.manifestMismatch,rows,summary,examples,columns:["trial","grid","branch","variant","level","profile","baseline","candidate","events"],metrics:focus,notes:"Prior W04 selected Pha aim30 and Long single fallback baseline. Focus refund only on positive same-target cap1 hit, original target isolated within range both at commit and release, once/root, current timer only; guard and damage unchanged. P01 B alternative replaces 2.5% scoped cast speed with single own receipt expiration 3.5/4/5 seconds, no stack/extra receipt. Synthetic grid .25/.05, no Boss/native. No example traced runs counted."});
}
const base=fs.readFileSync("docs/design/evidence/w04_spear_mechanic_balance.cjs",'utf8');
const j=JSON.parse(fs.readFileSync("docs/design/TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json",'utf8'));
const w=j.pending_systems_review.final_shared_contract.total_skill_mechanic_authoring.passive_talent_identity_next_school.w04;
const t=runReforge(w,JSON.parse(fs.readFileSync("godot/data/combat/v63_spear_combat_catalog.json",'utf8')),JSON.parse(fs.readFileSync("godot/data/presentation/pixel_fantasy_skill_atlas_v1.json",'utf8')),base);
fs.writeFileSync(process.argv[2]||'w04_specialization_focused_trace.json',JSON.stringify(t)); if(t.violations||t.sourceMismatch.length||t.manifestMismatch.length)process.exitCode=1;console.log(JSON.stringify({evaluations:t.evaluations,violations:t.violations,sourceMatches:t.sourceMatches,rows:t.rows.length}));
