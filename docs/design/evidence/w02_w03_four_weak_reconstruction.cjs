// W02/W03 focused research only; reuses existing normalized role model.
const fs=require('node:fs');
function rebuild(source){
 let code=source.slice(source.indexOf("function integration(records){"),source.indexOf(" const policies={"));
 function rep(a,b){if(code.split(a).length!==2)throw Error("ambiguous seam "+a.slice(0,90));code=code.replace(a,b)}
 rep("byNode:{},uses:{},events:[]","bank:0,split:0,corridor:0,focus:0,byNode:{},uses:{},events:[]");
 rep('state.end>now&&(branch!=="lien_hoan"||state.target===m.id)?state.n:0','state.end>now&&(branch!=="lien_hoan"||state.target===m.id)&&(state.bankTarget==null||state.bankTarget===m.id)?state.n:0');
 rep("const packet=(r,ratio=0)=>","const packet=(r,ratio=0,tradeOverride=null)=>");
 rep("p.ratio*M*(1+ratio)+p.tradeBonus","p.ratio*M*(1+ratio)+(tradeOverride??p.tradeBonus)");
 rep("const validGeo=(r,origin,anchor,m,off)=>","const corridorGeo=(origin,anchor,x,radius)=>{const dx=origin.x-anchor.x,dy=origin.y-anchor.y,len=Math.hypot(dx,dy);if(len<eps)return false;const px=x.x-anchor.x,py=x.y-anchor.y,u=(px*dx+py*dy)/len,v=Math.abs(px*dy-py*dx)/len;return u>=-eps&&u<=Math.min(len,2*radius)+eps&&v<=radius/2+eps};\n  const validGeo=(r,origin,anchor,m,off,root=null)=>");
 rep("return !(p.anchorTolerance!=null&&off>0&&dist(anchor,x)>p.anchorTolerance+eps)","return !(p.anchorTolerance!=null&&off>0&&!(root?.shadowCorridor?corridorGeo(origin,anchor,x,p.anchorTolerance):dist(anchor,x)<=p.anchorTolerance+eps))");
 rep("validGeo(r,root.origin,root.anchor,m,off)","validGeo(r,root.origin,root.anchor,m,off,root)");
 rep("if(root.sealed)b={...b,ratio:0};",`if(root.sealed)b={...b,ratio:0};
    const alternate=acts.find(z=>z.slot!==r.slot&&["active_04","ultimate"].includes(z.slot));
    const nextImpact=(last)=>alternate?q(Math.max(now+last+.75,ready[alternate.id]??0)+Math.max(.25,alternate.candidate.cast*S/(1+mod(alternate.slot,"cast_speed_factor")))+(alternate.candidate.projectile?dist(actor,pos(m,now))/alternate.candidate.projectile:0)):Infinity;
    if(isB&&branch==="cuong_dao"&&pflag("guard_bank")&&["active_04","ultimate"].includes(r.slot)&&b.n>0&&state.target===m.id&&m.guardEnd>now&&m.guardEnd<state.end&&nextImpact(0)<state.end-eps&&m.hp>normalPacket*mf(m)+eps){
      b={...b,n:b.n-1,ratio:Math.min(p.bonus.max,(b.n-1)*p.bonus.each)};state.bankTarget=m.id;o.bank++;log("guard_bank",r.id,m.id,b.n,state.end,m.guardEnd);
    }
    if(isB&&branch==="lien_hoan"&&pflag("split_close")&&!root.sealed&&["active_04","ultimate"].includes(r.slot)&&b.n===2&&state.target===m.id&&nextImpact(p.scheduledHitFractions.at(-1)[0])<state.end-eps&&m.hp>normalPacket*mf(m)+eps){
      b={...b,n:1,ratio:p.bonus.each};o.split++;log("split_close",r.id,m.id,state.end);
    }`);
 rep("root.b=b;root.raw=packet(r,b.ratio);","root.b=b;root.raw=packet(r,b.ratio);if(isB&&branch==='huyet_nguyet'&&pflag('blood_open')&&p.selfCostMaxHP>0&&p.tradeBonus>0&&off===0&&p.targetCap===1&&p.scheduledHitFractions.length>1){root.bloodExtra=root.raw-packet(r,b.ratio,0);o.focus++;log('blood_open',r.id,m.id,round(root.bloodExtra));}");
 rep("const raw=root.raw*w*root.weight*mf(m)","const raw=(root.bloodExtra?((root.raw-root.bloodExtra)*w+(off===0?root.bloodExtra:0)):root.raw*w)*root.weight*mf(m)");
 rep("if(state.end<=now||branch===\"lien_hoan\"&&mobs[state.target]?.hp<=eps)state.n=0;","if(state.end<=now||branch===\"lien_hoan\"&&mobs[state.target]?.hp<=eps||state.bankTarget!=null&&mobs[state.bankTarget]?.hp<=eps)state.n=0;");
 rep("let schedule=p.scheduledHitFractions;","let schedule=p.scheduledHitFractions;\n     if(isB&&branch==='anh_nhan'&&pflag('return_corridor')&&selected.length===1&&p.targetCap===1&&p.anchorTolerance!=null&&schedule.length>1&&knownPath()&&s.profile!=='tracking'){const x=pos(selected[0],now),dx=root.origin.x-root.anchor.x,dy=root.origin.y-root.anchor.y,len=Math.hypot(dx,dy);if(len>eps&&((x.x-root.anchor.x)*dx+(x.y-root.anchor.y)*dy)/len>eps&&corridorGeo(root.origin,root.anchor,x,p.anchorTolerance)){root.shadowCorridor=true;o.corridor++;log('return_corridor',r.id,selected[0].id)}}");
 return code+`
 const mapping={cuong_dao:["guard_bank","bank"],anh_nhan:["return_corridor","corridor"],lien_hoan:["split_close","split"],huyet_nguyet:["blood_open","focus"]};
 const cols=["useful","allyUseful","alive","allyAlive","hp","allyHP","clear","elapsed","casts","miss","payoffs","producers","cost","avoids","bank","corridor","split","focus"];
 const useProfiles=profiles.filter(x=>["neutral","metal100_vs_wood","water100_tempo","wood_earth100","tempo_gear","offense_gear","defense_gear"].includes(x.name));
 const selected=scenarios.map((s,j)=>({s,j})).filter(({s})=>s.seed===1+((+(s.L===70)+ +(s.layout==="kite")+ +(s.profile==="fast")+ +(s.profile==="tracking"))%2));
 const out={status:"RESEARCH_HOLD",baseline:"old (prior role_closure)",profiles:useProfiles,scenarios:selected,metrics:cols,summary:{},strata:{},pairs:[],examples:{},runs:0,violations:0};
 function tally(x,a,b,c,key){x.n=(x.n||0)+1;x.changed=(x.changed||0)+ +(cols.slice(0,14).some(k=>Math.abs(b[k]-c[k])>eps));x.activations=(x.activations||0)+c[key];for(const k of cols){(x.delta??={})[k]=(x.delta[k]||0)+c[k]-b[k];(x.abBaseline??={})[k]=(x.abBaseline[k]||0)+b[k]-a[k];(x.abTrial??={})[k]=(x.abTrial[k]||0)+c[k]-a[k]}x.clearGain=(x.clearGain||0)+ +(c.clear>b.clear);x.clearLoss=(x.clearLoss||0)+ +(c.clear<b.clear);x.aliveGain=(x.aliveGain||0)+ +(c.alive>b.alive);x.aliveLoss=(x.aliveLoss||0)+ +(c.alive<b.alive)}
 for(const [branch,[policy,key]] of Object.entries(mapping))for(const tier of ["i","d"])for(const profile of useProfiles)for(const {s,j} of selected){const ss={...s,stat:profile.stat},a=fight(branch,tier+"a",ss,"old"),b=fight(branch,tier+"b",ss,"old"),c=fight(branch,tier+"b",{...ss,policy},"old");out.runs+=3;out.violations+=a.invalid+b.invalid+c.invalid;tally(out.summary[branch]??={},a,b,c,key);tally(out.strata[branch+"|"+profile.name+"|"+s.layout+"|"+s.profile+"|"+(s.party?"party":"solo")]??={},a,b,c,key);
 out.pairs.push([branch,tier,profile.name,j,cols.map(k=>round(a[k])),cols.map(k=>round(b[k])),cols.map(k=>round(c[k]))]);
 const direction=c.clear>b.clear||c.alive>b.alive?"gain":c.clear<b.clear||c.alive<b.alive?"loss":c[key]?"activation":null;
 if(direction&&!out.examples[branch+"|"+direction]){out.examples[branch+"|"+direction]={tier,profile:profile.name,j,old:fight(branch,tier+"b",ss,"old",[],null,true),trial:fight(branch,tier+"b",{...ss,policy},"old",[],null,true)};out.runs+=2;out.violations+=out.examples[branch+"|"+direction].old.invalid+out.examples[branch+"|"+direction].trial.invalid}}
 for(const x of [...Object.values(out.summary),...Object.values(out.strata)])for(const k of ["delta","abBaseline","abTrial"])for(const m of cols)x[k][m]=round(x[k][m]);return out
}`;
}
const registry=JSON.parse(fs.readFileSync(process.argv[2]||'docs/design/TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json','utf8'));const source=fs.readFileSync('docs/design/evidence/w02_w03_role_closure.cjs','utf8');const f=new Function(rebuild(source)+';return integration;')();const out=f(registry.pending_systems_review.final_shared_contract.total_skill_mechanic_authoring.records);fs.writeFileSync(process.argv[3]||'w02_w03_four_weak_reconstruction_trace.json',JSON.stringify(out));if(out.violations)process.exitCode=1;
