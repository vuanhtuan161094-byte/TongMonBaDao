// Design-only normalized experiment. No runtime/Save/CI/VFX changes.
const fs=require('node:fs');
function build(source,priorSource){
 const prev=new Function(priorSource.slice(priorSource.indexOf("function rebuild("),priorSource.indexOf("const registry="))+";return rebuild;")();
 let code=prev(source);
 code=code.slice(0,code.indexOf(" const mapping="));
 const rep=(a,b)=>{if(code.split(a).length!==2)throw Error("ambiguous "+a.slice(0,90));code=code.replace(a,b)};
 rep("reserve:0,echo:0","swapOpen:0,feedSpend:0,feedRefund:0,capOpen:0,earlyClose:0,paidPriority:0,reserve:0,echo:0");
 rep('branch==="cuong_dao"&&["active_01","active_03"].includes(r.slot)','branch==="cuong_dao"&&(isB&&pflag("producer_swap")?["active_01","active_02"]:["active_01","active_03"]).includes(r.slot)');
 rep('state={n:Math.min(2,old+1),end:now+5,target:m.id,last:r.slot};o.producers++','state={n:Math.min(2,old+1),end:now+5,target:m.id,last:r.slot};o.producers++;if(isB&&pflag("producer_swap")&&r.slot==="active_02")o.swapOpen++');
 rep('if(branch==="lien_hoan"&&["active_01","active_02"].includes(r.slot)&&isB&&pflag("one_state_close"))','if(branch==="lien_hoan"&&["active_01","active_02"].includes(r.slot)&&isB&&pflag("cap_one")){if(!old){state={n:1,end:now+4,target:m.id,last:r.slot};o.producers++;o.capOpen++}}else if(branch==="lien_hoan"&&["active_01","active_02"].includes(r.slot)&&isB&&pflag("one_state_close"))');
 rep('m.hp-=d;if(root.echoMode',`m.hp-=d;
 if(isB&&branch==="cuong_dao"&&pflag("feedback_sink")&&r.slot==="active_03"&&!root.created&&m.hp>eps&&state.target===m.id&&liveState(m)>0){
  const heavies=acts.filter(x=>["active_04","ultimate"].includes(x.slot)),prod=acts.find(x=>x.slot==="active_01"),next=heavies.map(x=>q(Math.max(now+(p.scheduledHitFractions.at(-1)[0]||0)+.75,ready[x.id]??0)+Math.max(.25,x.candidate.cast*S/(1+mod(x.slot,"cast_speed_factor")))+(x.candidate.projectile?dist(actor,pos(m,now))/x.candidate.projectile:0)));
  if(prod&&next.every(t=>t>=state.end-eps)&&ready[prod.id]>now+eps){const refund=Math.min(ready[prod.id]-now,.10*cooldown(prod),state.end-now);if(refund>eps){state.n--;ready[prod.id]-=refund;root.created=true;o.payoffs++;o.feedSpend++;o.feedRefund+=refund;log("feedback_sink",r.id,m.id,refund)}}}
 if(root.echoMode`);
 rep('if(root.shortClose&&!root.shortSpent&&liveState(m)===1){state.n=0;root.shortSpent=true;o.short++;o.payoffs++;','if(root.shortClose&&!root.shortSpent&&liveState(m)===1){state.n=0;root.shortSpent=true;o.short++;if(pflag("early_close"))o.earlyClose++;o.payoffs++;');
 rep('let schedule=p.scheduledHitFractions;',`let schedule=p.scheduledHitFractions;
 if(isB&&branch==="lien_hoan"&&pflag("early_close")&&r.slot==="active_03"&&selected.length===1&&p.targetCap===1&&!p.projectile&&schedule.length>1&&liveState(selected[0])===1){const m=selected[0],first=packet(r)*mf(m)*schedule[0][1],base=packet(r)*mf(m),P=threat(),last=q(now+schedule.at(-1)[0]);const finish=first+eps<m.hp&&m.hp<=base+eps,escape=m.hp>base+eps&&P&&knownPath()&&exitPossible(now+.75,P.eta)&&!exitPossible(last+.75,P.eta);if(finish||escape){root.shortClose=true;schedule=[[0,1]]}}`);
 rep('options.sort((a,b)=>b.score-a.score||a.r.id.localeCompare(b.r.id));const best=options[0];',`options.sort((a,b)=>b.score-a.score||a.r.id.localeCompare(b.r.id));let best=options[0];
 if(isB&&branch==="huyet_nguyet"&&pflag("paid_intercept")&&best&&m.pend?.who==="actor"&&m.pend.point&&knownPath()&&s.profile!=="tracking"){
 const finish=x=>{const z=x.r.candidate;if(!z.hits||z.targetCap!==1||z.shape!=="single_target"||z.projectile||z.scheduledHitFractions[0][0]!==0)return false;const eta=q(now+Math.max(.25,z.cast*S/(1+mod(x.r.slot,"cast_speed_factor"))));return eta<m.pend.eta-eps&&dist(actor,pos(m,eta))<=z.range+eps&&packet(x.r)*mf(m)*z.scheduledHitFractions[0][1]>=m.hp+eps};
 if(!finish(best)&&!options.some(x=>!x.r.candidate.selfCostMaxHP&&finish(x))){const paid=options.find(x=>x.r.candidate.selfCostMaxHP&&finish(x));if(paid){best=paid;o.paidPriority++;log("paid_intercept",paid.r.id,m.id,m.pend.eta)}}}`);
 return code+`
 const subset=scenarios.map((s,j)=>({s,j})).filter(({s})=>s.seed===1+((+(s.L===70)+ +(s.layout==="kite")+ +(s.profile==="fast")+ +(s.profile==="tracking"))%2)&&s.party===((s.L===70)!==(s.layout==="kite")!==(s.profile==="armor")));
 const cols=["useful","allyUseful","alive","allyAlive","hp","allyHP","clear","elapsed","casts","miss","payoffs","producers","cost","guardSaved","allySaved","heal","avoids","swapOpen","feedSpend","feedRefund","capOpen","earlyClose","paidPriority","echo","echoBlocked","counterPayoff"];
 const trials={cuong_dao:["producer_swap","feedback_sink"],lien_hoan:["cap_one","early_close"],huyet_nguyet:["paid_intercept"],anh_nhan:["impact_echo"]},activation={producer_swap:"swapOpen",feedback_sink:"feedSpend",cap_one:"capOpen",early_close:"earlyClose",paid_intercept:"paidPriority",impact_echo:"echo"};
 const out={status:"RESEARCH_HOLD",model:"normalized 60s prior role closure; old baseline",profiles,settings:subset,metrics:cols,baseline:[],trials:[],summary:{},build:{},runs:0,violations:0};
 const arr=x=>cols.map(k=>round(x[k]));
 const agg=(o,v)=>{o.n=(o.n||0)+1;for(const k of cols)o[k]=(o[k]||0)+v[k]};
 for(const {s,j} of subset)for(const p of profiles)for(const b of branches){const ss={...s,stat:p.stat},all={};for(const form of forms){const x=fight(b,form,ss,"old");all[form]=x;out.runs++;out.violations+=x.invalid;out.baseline.push([b,form,p.name,j,arr(x)]);agg(out.build[b+"|"+form+"|"+p.name]??={},x)}
 for(const form of ["ib","db"])for(const policy of trials[b]||[]){const x=fight(b,form,{...ss,policy},"old"),old=all[form],aa=all[form[0]+"a"],d=out.summary[policy]??={n:0,activations:0,changed:0,clearGain:0,clearLoss:0,aliveGain:0,aliveLoss:0,delta:{},ab:{},strata:{}};out.runs++;out.violations+=x.invalid;d.n++;d.activations+=x[activation[policy]];d.changed+=+cols.slice(0,17).some(k=>Math.abs(x[k]-old[k])>eps);d.clearGain+=+(x.clear>old.clear);d.clearLoss+=+(x.clear<old.clear);d.aliveGain+=+(x.alive>old.alive);d.aliveLoss+=+(x.alive<old.alive);for(const k of cols){d.delta[k]=(d.delta[k]||0)+x[k]-old[k];d.ab[k]=(d.ab[k]||0)+x[k]-aa[k]}const str=d.strata[p.name+"|"+s.layout+"|"+s.profile]??={n:0,clear:0,alive:0,useful:0,activations:0};str.n++;str.clear+=x.clear-old.clear;str.alive+=x.alive-old.alive;str.useful+=x.useful-old.useful;str.activations+=x[activation[policy]];out.trials.push([b,form,p.name,j,policy,arr(x)])}}
 for(const d of Object.values(out.summary)){for(const k of ["delta","ab"])for(const m of cols)d[k][m]=round(d[k][m]);for(const v of Object.values(d.strata))v.useful=round(v.useful)}for(const d of Object.values(out.build))for(const m of cols)d[m]=round(d[m]);return out
 }`;
}
function boundary(records,prior){
 const rows=prior.modes.find(x=>x.key==="anh_nhan").nodes.map(id=>{const r=records.find(x=>x.id===id);if(!r)throw Error(id);return {id,tolerance:r.candidate.anchorTolerance,offsets:r.candidate.scheduledHitFractions,range:r.candidate.range,eligible:r.candidate.anchorTolerance!=null&&r.candidate.scheduledHitFractions.length>1}});
 const cases=[];let violations=0;
 for(const r of rows.filter(x=>x.eligible))for(const hit of [false,true])for(const useful of [0,1])for(const alive of [false,true])for(const sameRoot of [false,true])for(const sameGeneration of [false,true])for(const distance of [0,r.tolerance,r.tolerance+.001])for(const inRange of [false,true]){
 const anchor=hit&&useful>0,admit=anchor&&alive&&sameRoot&&sameGeneration&&distance<=r.tolerance&&inRange;
 const expected=!( !hit||useful===0||!alive||!sameRoot||!sameGeneration||distance>r.tolerance||!inRange);if(admit!==expected)violations++;
 cases.push([r.id,hit,useful,alive,sameRoot,sameGeneration,distance,inRange,admit])}
 return {rows,cases,violations,meaning:"predicate-only contract fixtures; no native proof"};
}
const r=JSON.parse(fs.readFileSync(process.argv[2]||'docs/design/TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json','utf8')).pending_systems_review.final_shared_contract.total_skill_mechanic_authoring;const source=fs.readFileSync('docs/design/evidence/w02_w03_role_closure.cjs','utf8'),prior=fs.readFileSync('docs/design/evidence/w02_w03_core_loop_reforge.cjs','utf8');const out=new Function(build(source,prior)+';return integration;')()(r.records);out.boundaries=boundary(r.records,r.four_weak_branch_reconstruction_build_synergy);fs.writeFileSync(process.argv[3]||'w02_w03_core_loop_build_reconstruction_trace.json',JSON.stringify(out));if(out.violations||out.boundaries.violations)process.exitCode=1;
