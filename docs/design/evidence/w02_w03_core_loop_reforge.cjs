// W02/W03 focused research only; reuses existing normalized role model.
const fs=require('node:fs');
function rebuild(source){
 let code=source.slice(source.indexOf("function integration(records){"),source.indexOf(" const policies={"));
 function rep(a,b){if(code.split(a).length!==2)throw Error("ambiguous seam "+a.slice(0,90));code=code.replace(a,b)}
 rep("byNode:{},uses:{},events:[]","reserve:0,echo:0,echoBlocked:0,short:0,oneOpen:0,paidSingle:0,byNode:{},uses:{},events:[]");
 rep("const validGeo=(r,origin,anchor,m,off)=>","const validGeo=(r,origin,anchor,m,off,root=null)=>");
 rep("dist(anchor,x)>p.anchorTolerance+eps","dist(root?.echoAnchor??anchor,x)>p.anchorTolerance+eps");
 rep("validGeo(r,root.origin,root.anchor,m,off)","validGeo(r,root.origin,root.anchor,m,off,root)");
 rep("const r=root.r,p=r.candidate,n=node(r);if(m.hp<=eps||","const r=root.r,p=r.candidate,n=node(r);if(root.echoMode&&off>0&&!root.echoAnchor){o.miss++;o.echoBlocked++;return}if(m.hp<=eps||");
 rep("b=bonus(r,m);const normalPacket=",`b=bonus(r,m);
    if(isB&&branch==="cuong_dao"&&pflag("heavy_commit")&&["active_04","ultimate"].includes(r.slot)&&root.b.n>0&&root.b.n>b.n&&root.stateTarget===m.id&&root.target===m&&root.stateEnd>root.start&&root.stateEnd<=now){b={...root.b};o.reserve++;log("reserve_spend",r.id,m.id,b.n,root.stateEnd)}
    const normalPacket=`);
 rep('if(branch==="lien_hoan"&&["active_01","active_02"].includes(r.slot)){','if(branch==="lien_hoan"&&["active_01","active_02"].includes(r.slot)&&isB&&pflag("one_state_close")){if(!old){state={n:1,end:now+4,target:m.id,last:r.slot};o.producers++;o.oneOpen++;log("one_state_open",m.id,state.end)}}else if(branch==="lien_hoan"&&["active_01","active_02"].includes(r.slot)){');
 rep("m.hp-=d;o.useful+=d;","m.hp-=d;if(root.echoMode&&off===0){root.echoAnchor=pos(m,now);o.echo++;log('echo_anchor',r.id,m.id,root.echoAnchor.x,root.echoAnchor.y)}if(root.shortClose&&!root.shortSpent&&liveState(m)===1){state.n=0;root.shortSpent=true;o.short++;o.payoffs++;log('short_close',r.id,m.id)}o.useful+=d;");
 rep("let schedule=p.scheduledHitFractions;",`let schedule=p.scheduledHitFractions;
     if(isB&&branch==="anh_nhan"&&pflag("impact_echo")&&selected.length===1&&p.targetCap===1&&p.anchorTolerance!=null&&schedule.length>1&&p.shape==="single_target"&&schedule[0][0]===0)root.echoMode=true;
     if(isB&&branch==="lien_hoan"&&pflag("one_state_close")&&r.slot==="active_03"&&selected.length===1&&p.targetCap===1&&!p.projectile&&schedule.length>1&&liveState(selected[0])===1){root.shortClose=true;schedule=[[0,1]]}
     if(isB&&branch==="huyet_nguyet"&&pflag("paid_commit")&&p.selfCostMaxHP>0&&p.tradeBonus>0&&selected.length===1&&p.targetCap===1&&!p.projectile&&schedule.length>1){schedule=[[0,1]];o.paidSingle++;log("paid_commit",r.id,selected[0].id)}`);
 rep("b:bonus(r,m),hit:false","b:bonus(r,m),stateTarget:state.target,stateEnd:state.end,hit:false");
 return code+`
 const mapping={cuong_dao:["heavy_commit","reserve"],anh_nhan:["impact_echo","echo"],lien_hoan:["one_state_close","short"],huyet_nguyet:["paid_commit","paidSingle"]};
 const cols=["useful","allyUseful","alive","allyAlive","hp","allyHP","clear","elapsed","casts","miss","payoffs","producers","cost","avoids","reserve","echo","echoBlocked","short","oneOpen","paidSingle"];
 const useProfiles=profiles.filter(x=>x.name!=="fire100_vs_fire");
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
const registry=JSON.parse(fs.readFileSync(process.argv[2]||'docs/design/TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json','utf8'));const source=fs.readFileSync('docs/design/evidence/w02_w03_role_closure.cjs','utf8');const f=new Function(rebuild(source)+';return integration;')();const out=f(registry.pending_systems_review.final_shared_contract.total_skill_mechanic_authoring.records);fs.writeFileSync(process.argv[3]||'w02_w03_core_loop_reforge_trace.json',JSON.stringify(out));if(out.violations)process.exitCode=1;
