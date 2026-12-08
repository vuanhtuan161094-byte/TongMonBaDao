// W04 Divine focused design-only fixture. Run at repository root.

function run(a,source,manifest,base,prev){
 const w=a.passive_talent_identity_next_school.w04, selected=a.w04_mechanic_depth_balance_passives.selected;
 const overlay=new Map(selected.flatMap(o=>o.nodes.map(id=>[id,o.id])));
 const parentSource=Object.fromEntries(source.skills.map(s=>[s.id,s]));
 const familyRows=[],nodeRows=[],divineRows=[];
 for(const f of w.families){
 const ns=f.forms.map(n=>{let s=parentSource[n.id];if(!s||manifest.nodes[n.id]?.family!==f.id||manifest.nodes[n.id]?.parent!==s.parent_skill_id)throw Error(n.id);
 for(let i=0;i<w.sourceColumns.length;i++)if(JSON.stringify(n.source[i])!==JSON.stringify(s[w.sourceColumns[i]]??null))throw Error(n.id+" field "+i);
 const d={id:n.id,family:f.id,tier:n.tier,lineage:n.lineage,rare:!!n.rarity,parent:s.parent_skill_id||null,element:s.element,overlay:overlay.get(n.id)||null};
 if(n.tier==="divine"&&!n.rarity){let p=f.forms.find(x=>x.id===s.parent_skill_id);if(!p||p.tier!=="immortal")throw Error(n.id+" parent");divineRows.push({...d,slot:f.slot,branch:f.branch||"common",sourceChanges:w.sourceColumns.filter(k=>JSON.stringify(s[k]??null)!==JSON.stringify(parentSource[p.id][k]??null)),sameDelta:JSON.stringify(n.candidateDelta)===JSON.stringify(p.candidateDelta)});}
 nodeRows.push(d);return d;});
 familyRows.push({id:f.id,name:f.name,slot:f.slot,branch:f.branch||"common",forms:ns.length,mechanics:f.mechanics});}
 if(nodeRows.length!==183||familyRows.length!==35||divineRows.length!==68||overlay.size!==22||selected.length!==4)throw Error("coverage");
 const attributesSource=prev.slice(prev.indexOf(" const G="),prev.indexOf(" const extract="));
 const {attrs,attr}=new Function(attributesSource+";return {attrs,attr}")();
 const extract=base.slice(base.indexOf("function run("),base.indexOf(" const empty="));
 function factory(dt){let x=extract;function rep(a,b){if(!x.includes(a))throw Error("missing anchor "+a);x=x.replace(a,b);}
 rep("dt=.25,T=60","dt="+dt+",T=60");
 rep("let out={outgoing:1,crit:0,attack:0,cast:0,cd:0,guard:1};","let out={outgoing:p.attr?.outgoing??1,crit:0,attack:p.attr?.attack??0,cast:p.attr?.cast??0,cd:p.attr?.cd??0,guard:p.attr?.incoming??1};");
 rep("*.043*z.outgoing","*.043*(p.attr?.damage??1)*z.outgoing");
 rep("if(opt.drop===n.family)continue;const d=n.delta","if(opt.drop===n.family||(opt.p01Replace&&n.family==='tmb.skill.spear.long_thuong.passive_01'))continue;const d=n.delta");
 rep("let predicted=factor(n)*guard(e,t)*count,skillOwn=own(e,t);","let predicted=factor(n)*guard(e,t)*count,skillOwn=own(e,t);const exactLane=(opt.phaLane&&branch==='pha_tran_thuong'&&line==='a'||opt.longLane&&branch==='long_thuong'&&line==='a'&&n.slot==='ultimate')&&n.shape==='line';if(exactLane){let lane=lineTargets(unit,h,n,cap);predicted=lane.reduce((sum,z)=>sum+Math.min(z.hp,factor(n)*guard(z,t)),0);if(opt.longLane&&own(e,t)&&lane.length>=2&&lane.some(z=>z.id===e.id)){predicted*=1.12;}}");
 rep("if(correct){let change=","if(correct){c.corrected=true;let change=");
 rep("const n=cast.n,base=factor(n)*weight*guard(e,t),hp=e.hp,damage=","const n=cast.n,base=factor(n)*weight*guard(e,t),hp=e.hp,damage=");
 rep("if(damage>eps&&!cast.used){let m=cast.d.mechanic;","if(opt.phaRefund&&branch==='pha_tran_thuong'&&line==='b'&&cast.corrected&&cast.cap===1&&cast.isolated&&liveEnemies().filter(z=>dist(cast.origin,z)<=n.range+eps).every(z=>z.id===e.id)&&e.id===cast.target.id&&damage>eps&&!cast.refund){cast.refund=true;cd[n.slot]=Math.max(t,q(cast.start+cast.cooldown*.75));note(n.slot,'precisionRefund');} if(opt.longLane&&branch==='long_thuong'&&line==='a'&&n.slot==='ultimate'&&cast.anchored&&e.id===cast.target.id&&own(e,t)&&damage>eps&&!cast.used){receipt=null;M.receiptUse++;note(n.slot,'laneReceipt');cast.used=true;} if(damage>eps&&!cast.used){let m=cast.d.mechanic;");
 rep("c.heading=heading;","c.heading=heading;if(opt.longLane&&branch==='long_thuong'&&line==='a'&&n.slot==='ultimate'&&own(e,t)&&pool.length>=2&&pool.some(z=>z.id===e.id)){c.anchored=true;}");
 rep("if(choices.length){let c=choices[0],n=c.n,z=mods(n.slot),basic=n.slot===\"basic\";","if(choices.length){let c=choices[0];if(opt.longPriority&&branch==='long_thuong'&&line==='b'){const alt=choices.find(c=>c.n.slot==='active_03'&&own(c.target,t)&&q(t+Math.max(.25,c.n.cast_time/(1+mods(c.n.slot).cast))*S)<receipt.until-eps);if(alt&&c!==alt&&c.score<=alt.score*opt.longPriority+eps&&c.n.slot!=='mobility'){c=alt;note('active_03','deliveryChoice');}}let n=c.n,z=mods(n.slot),basic=n.slot===\"basic\";");
 rep("c.start=t;c.cooldown=cooldown;","c.isolated=liveEnemies().filter(e=>dist(c.origin,e)<=n.range+eps).length===1;c.start=t;c.cooldown=cooldown;");
 rep("if(d.mechanic?.mode===\"PREDICTED_PREVENTABLE_HP_SELECTOR\"){","if(opt.guardExact&&line==='a'&&d.mechanic?.mode==='PREDICTED_PREVENTABLE_HP_SELECTOR'){let release=q(t+Math.max(.25,n.cast_time/(1+mods(n.slot).cast))*S);const evalHP=(a,withShield)=>{let hp=a.hp,shield=a.until>t?a.shield:0,expiry=a.until;const hits=enemies.filter(e=>valid(e)&&e.pending?.target===a.id&&e.pending.at<=release+n.duration+eps).map(e=>e.pending).sort((x,y)=>x.at-y.at);let applied=false;function apply(){if(applied||!withShield)return;applied=true;if(expiry<=release+eps)shield=0;let cap=n.guard_capacity_ratio*a.max;if(hp>eps&&cap>shield+eps){shield=cap;expiry=release+n.duration;}}for(const h of hits){if(h.at>release+eps)apply();if(expiry<=h.at+eps)shield=0;let dmg=h.damage*(a.id===0?mods('incoming_direct',true).guard:1),absorbed=Math.min(dmg,shield);shield-=absorbed;hp=Math.max(0,hp-(dmg-absorbed));}return hp;};let scored=pool.map(a=>({a,score:evalHP(a,true)-evalHP(a,false)})).sort((a,b)=>b.score-a.score||a.a.id-b.a.id);if(scored[0].score>eps){note(n.slot,'guardExactOpportunity');return scored[0].a;}return weak;} if(d.mechanic?.mode===\"PREDICTED_PREVENTABLE_HP_SELECTOR\"){");
 rep("if(current>=n.guard_capacity_ratio*a.max-eps||(!threat&&a.hp>.79))return null;","if(opt.guardTiming&&line==='b'&&a.id===0&&(n.slot==='active_03'||n.slot==='ultimate')){const release=q(t+Math.max(.25,n.cast_time/(1+mods(n.slot).cast))*S);let impacts=enemies.filter(e=>valid(e)&&e.pending?.target===0).map(e=>e.pending.at);if(impacts.length&&impacts.every(x=>x<=release+eps)&&a.hp>.79){note(n.slot,'guardTooLate');return null;}if(a.until<=release+eps)current=0;} if(current>=n.guard_capacity_ratio*a.max-eps||(!threat&&a.hp>.79))return null;");
 if(dt!==.25){rep("tick%10!==a.id%10","tick%Math.round(2.5/dt)!==Math.round(a.id*.25/dt)%Math.round(2.5/dt)");rep("Math.min(.30,Math.max(0,dd-by.basic.range*.9))","Math.min(.30*dt/.25,Math.max(0,dd-by.basic.range*.9))");}
 return new Function("w","source","atlas",x+"\n return {sim,profiles,sourceMatches,sourceMismatch,manifestMismatch};}\n return run(w,source,atlas);")(w,source,manifest);}
 const fields=["useful","allyUseful","kills","selfHP","allyHP","dead","allyDead","shieldSelf","shieldAlly","casts","mobility","miss","receiptCreate","receiptUse","receiptExpire"],summary={},rows=[],examples={},round=x=>Math.round(x*1e6)/1e6;
 let evaluations=0,violations=0;function go(m,b,v,L,p,o){const z=m.sim(b,v,L,p,o);evaluations++;violations+=z.invariant;return z;}
 const common=(b,v)=>({arm:"base",...(b==="pha_tran_thuong"&&v.endsWith(".b")?{aimDegrees:30}:{}),...(b==="long_thuong"?{splitPolicy:"single"}:{}),...(b==="ho_quan_thuong"?(v.endsWith(".a")?{selectorAware:true}:{selfUltimate:true}):{})});
 const configs=[
 ["PHA_A_LANE","pha_tran_thuong","a",{phaLane:true},""],
 ["PHA_B_PRECISION_REFUND","pha_tran_thuong","b",{phaRefund:true},"precisionRefund"],
 ["LONG_A_LANE_RECEIPT","long_thuong","a",{longLane:true},"laneReceipt"],
 ["LONG_B_DELIVERY","long_thuong","b",{longPriority:1.35},"deliveryChoice"],
 ["LONG_B_P01_DELIVERY_REPLACE","long_thuong","b",{longPriority:1.35,p01Replace:true},"deliveryChoice"],
 ["LONG_B_P01_ABLATION","long_thuong","b",{p01Replace:true},""],
 ["HO_A_EXACT_GUARD","ho_quan_thuong","a",{guardExact:true},"guardExactOpportunity"],
 ["HO_B_RELEASE_TIMING","ho_quan_thuong","b",{guardTiming:true},"guardTooLate"]
 ];
 function add(key,old,z,ev){const q=summary[key]??(summary[key]={n:0,changed:0,events:0,gain:0,loss:0,extraDeath:0,extraAllyDeath:0,delta:Object.fromEntries(fields.map(k=>[k,0]))});q.n++;q.events+=ev;q.changed+=fields.some(k=>Math.abs(z.m[k]-old.m[k])>1e-8)?1:0;q.gain+=z.m.useful>old.m.useful+1e-8?1:0;q.loss+=z.m.useful<old.m.useful-1e-8?1:0;q.extraDeath+=Math.max(0,z.m.dead-old.m.dead);q.extraAllyDeath+=Math.max(0,z.m.allyDead-old.m.allyDead);for(const k of fields)q.delta[k]+=z.m[k]-old.m[k];}
 // Tier held fixed: Divine only. Cross levels and attributes independently. Fine grid held-out levels/profiles.
 for(const dt of [.25,.05]){const m=factory(dt);if(m.sourceMismatch.length||m.manifestMismatch.length||m.sourceMatches!==4026)throw Error("source mismatch");
 const lv=dt===.25?[25,70]:[40,100],as=attrs.filter(a=>(dt===.25?["equal","body_lead2","thuy80","kim80_vs_moc","tho80"]:["equal","thuy80","tempo","kim80_vs_hoa"]).includes(a.id));
 const ps=m.profiles.filter(p=>(dt===.25?["stationary","sidestep","guarded","lane3","party_focus_sustain"]:["sidestep","fast","scatter6","party_switch_sustain"]).includes(p.id));
 for(const L of lv)for(const at of as)for(const p0 of ps)for(const b of ["pha_tran_thuong","long_thuong","ho_quan_thuong"])for(const l of ["a","b"]){let v="divine."+l,p={...p0,attr:attr(v,at)},old=go(m,b,v,L,p,common(b,v));for(const [name,br,line,options,event] of configs.filter(c=>c[1]===b&&c[2]===l)){let z=go(m,b,v,L,p,{...common(b,v),...options}),ev=event?Object.values(z.per).reduce((s,x)=>s+(x[event]||0),0):0;add(name+"|"+dt,old,z,ev);add(name+"|"+dt+"|"+p.id,old,z,ev);rows.push([name,dt,L,p.id,at.id,fields.map(k=>round(old.m[k])),fields.map(k=>round(z.m[k])),ev]);if(ev&&!examples[name])examples[name]={dt,L,p:p.id,attr:at.id};}}}
 return JSON.parse(JSON.stringify({status:"DESIGN_ONLY_HOLD",counts:{families:familyRows.length,nodes:nodeRows.length,divine:divineRows.length,overlays:overlay.size,sourceMatches:4026,evaluations,pairs:rows.length,violations},familyRows,nodeRows,divineRows,fields,configs,rows,summary,examples,limits:"Inherited normalized deterministic 60s fixture, Divine tier fixed; cross mastery and attributes independently; finer grid has different held-out profiles and levels, not a pure timestep replication. GuardExact estimates visible committed impacts at selection with expiry/root and finite HP, not future events or native combat. Opportunity count is selector evaluations, not committed casts. No exact species/gear/terrain/Root/Boss/30 actors/Chromium/owner acceptance. No source/LOCK changes."},(k,v)=>typeof v==="number"?round(v):v));
}

const fs=require('node:fs'), read=p=>fs.readFileSync(p,'utf8'); const a=JSON.parse(read('docs/design/TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json')).pending_systems_review.final_shared_contract.total_skill_mechanic_authoring; const out=run(a,JSON.parse(read('godot/data/combat/v63_spear_combat_catalog.json')),JSON.parse(read('godot/data/presentation/pixel_fantasy_skill_atlas_v1.json')),read('docs/design/evidence/w04_spear_mechanic_balance.cjs'),read('docs/design/evidence/w04_total_realm_element_combat_reforge.cjs')); fs.writeFileSync(process.argv[2]||'w04_divine_combat_loop_trace.json',JSON.stringify(out)); if(out.counts.violations)process.exitCode=1;
