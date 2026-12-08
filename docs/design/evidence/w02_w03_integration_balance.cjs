// W02/W03 integration rotation and passive ablation (design only).
// Run: node docs/design/evidence/w02_w03_integration_balance.cjs [register] [output]
const fs=require('node:fs');
function integration(records){
 const eps=1e-8,dt=.25,S=1.5,round=x=>Math.round(x*1e6)/1e6,q=x=>Math.ceil((x-eps)/dt)*dt,branches=["cuong_dao","tram_phach_dao","tran_dao","anh_nhan","lien_hoan","huyet_nguyet"],families=["passive_01","passive_02","passive_03","passive_04","passive_05","innate"],forms=["hh","ia","ib","da","db"],scenarios=[];
 for(const L of [25,70])for(const layout of ["solo","kite","dense"])for(const profile of ["plain","fast","armor","tracking"])for(const seed of [1,2])scenarios.push({L,layout,profile,seed,party:(seed===2),hp0:seed===1?.65:1,life:L===25?2.8:5.5,pressure:seed===1?.085:.060,guardResidual:seed===1?.5:.82,path:profile==="tracking"?"unknown":seed===2?"variable":"clear"});
 const by=(branch,form)=>{const school=branches.indexOf(branch)<3?"blade":"dual_blade",tier=form==="hh"?"human":form[0]==="i"?"immortal":"divine";return records.filter(r=>r.school===school&&(r.branch==="common"&&r.tier===tier||r.branch.split("/").at(-1)===branch&&r.form===form))};
 const builds=Object.fromEntries(branches.flatMap(b=>forms.map(f=>[b+"|"+f,by(b,f)])));
 function fight(branch,form,s,arm="old",drop=[],scopeEdit=null,trace=false){
  const group=builds[branch+"|"+form],line=form.at(-1),isB=line==="b",acts=group.filter(r=>r.candidate.hits||["guard","mobility"].includes(r.candidate.effect)),pass=group.filter(r=>families.includes(r.slot)&&!drop.includes(r.slot)),N=s.layout==="dense"?3:1;
  let now=0,actor={x:0,y:0,hp:s.hp0},ally={x:.5,y:.8,hp:s.party?.75:0},move=null,root=null,busy=0,ready={},state={n:0,end:-1,target:-1,last:""},angle=-1,receipts={},seq=0;
  const mobs=Array.from({length:N},(_,i)=>({id:i,hp:s.life*(N===1?1:.65),max:s.life*(N===1?1:.65),next:1+i*.25+(s.seed-1)*.25,pend:null,last:-Infinity,serial:0,used:0,starts:0,guardEnd:-1,guardNext:4,markEnd:-1,markPower:1}));
  const o={casts:0,useful:0,allyUseful:0,alive:0,allyAlive:0,hp:0,allyHP:0,clear:0,elapsed:0,miss:0,payoffs:0,producers:0,guardSaved:0,allySaved:0,cost:0,heal:0,reflect:0,avoids:0,closeOld:0,closeNew:0,heavyOld:0,heavyNew:0,cover:0,coverSaved:0,counterReceipts:0,counterPayoff:0,counterCD:0,blocked:0,invalid:0,byNode:{},uses:{},events:[]};
  const log=(...e)=>{if(trace)o.events.push([now,...e])},node=r=>o.byNode[r.slot]??(o.byNode[r.slot]={casts:0,hits:0,useful:0});
  const eligible=(r,slot)=>{const sc=scopeEdit?.slot===r.slot?scopeEdit.scope:scopeEdit&&Object.hasOwn(scopeEdit,r.slot)?scopeEdit[r.slot]:r.candidate.passiveScope;return !sc||sc.includes(slot)||(sc.includes("incoming_direct")&&slot.startsWith("incoming_"))};
  const vals=(slot,key)=>pass.filter(r=>eligible(r,slot)&&r.candidate.passives?.[key]!=null);
  const mod=(slot,key)=>vals(slot,key).reduce((n,r)=>n+r.candidate.passives[key],0);
  const gmod=slot=>Math.min(1,...vals(slot,"guard_factor").map(r=>Math.max(.5,Math.min(1,r.candidate.passives.guard_factor))));
  const touch=(slot,key)=>{for(const r of vals(slot,key))o.uses[r.slot]=(o.uses[r.slot]??0)+1};
  const dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y),pos=(m,time)=>({x:2+(.85*m.id)+(s.layout==="kite"?1.15:.25)*Math.sin(time*.7+m.id+s.seed),y:s.layout==="dense"?(m.id-1)*.85+.35*Math.sin(time*.8+m.id):s.layout==="kite"?.75*Math.sin(time*.8+s.seed):0});
  const living=()=>mobs.filter(m=>m.hp>eps),liveState=m=>state.end>now&&(branch!=="lien_hoan"||state.target===m.id)?state.n:0;
  const cooldown=(r,ratio=0)=>r.candidate.cd*S*(1-ratio)/(1+mod(r.slot,r.slot==="basic"?"attack_speed_factor":"cooldown_recovery_factor"));
  const packet=(r,ratio=0)=>{const p=r.candidate,cap=r.slot==="basic"?3.5:r.slot==="ultimate"?8:6,M=1+(cap-1)*((s.L-1)/99)**1.35;return (p.ratio*M*(1+ratio)+p.tradeBonus)*.085*(1+mod(r.slot,"outgoing_factor"))*(1+.5*mod(r.slot,"crit_bonus"))};
  const mf=m=>m.guardEnd>now?.65:1,interval=s.profile==="fast"?1.65:2.475,windup=s.profile==="fast"?.5:s.profile==="tracking"?.75:1.0;
  const nextKind=m=>(m.starts+1)%11===0?"ultimate":(m.starts+1)%5===0?"active":"basic";
  const who=k=>k==="ally"?ally:actor, threat=()=>living().filter(m=>m.pend?.who==="actor"&&m.pend.point&&m.pend.eta>now).sort((a,b)=>a.pend.eta-b.pend.eta)[0]?.pend;
  const knownPath=()=>s.path!=="unknown",exitPossible=(readyAt,eta)=>knownPath()&&q(readyAt+.25)<=eta+eps;
  function dodge(p){return p.point&&dist(actor,p.center)>.6}
  const validGeo=(r,origin,anchor,m,off)=>{const p=r.candidate,x=pos(m,now);if(dist(origin,x)>p.range+eps)return false;if(p.shape==="circle"&&dist(anchor,x)>p.radius+eps)return false;if(p.shape==="line"){const dx=anchor.x-origin.x,dy=anchor.y-origin.y,len=Math.hypot(dx,dy)||1,vx=x.x-origin.x,vy=x.y-origin.y;if(vx*dx/len+vy*dy/len<0||Math.abs(vx*dy-vy*dx)/len>.85)return false}return !(p.anchorTolerance!=null&&off>0&&dist(anchor,x)>p.anchorTolerance+eps)};
  function bonus(r,m){const p=r.candidate,b=p.bonus;if(!b)return {ratio:0,cd:0,n:0,kind:""};let n=0,ratio=0,cd=0;const kind=b.kind;
   if(kind.startsWith("state")){n=Math.min(b.consume??1,liveState(m));const x=Math.min(b.max,n*b.each);if(kind==="state_ratio")ratio=x;else cd=x}
   if(kind==="own_mark_ratio"&&m.markEnd>now){n=1;ratio=b.max}
   if(kind.startsWith("position")&&angle>now){n=1;if(kind==="position_ratio")ratio=b.max;else cd=b.max}
   if(kind.startsWith("counter")&&receipts[m.id]?.end>now){n=1;if(kind==="counter_ratio")ratio=b.max;else cd=b.max}
   return {ratio,cd,n,kind}
  }
  function incoming(m,p){const a=who(p.who);if(a.hp<=eps)return;if(p.who==="actor"&&dodge(p)){o.avoids++;log("avoid",m.id,p.kind);return}if(p.who==="ally"&&p.point&&dist(a,p.center)>.6){return}if(!p.point&&dist(pos(m,now),a)>3.6){return}
   const raw=s.pressure*(p.kind==="ultimate"?1.7:p.kind==="active"?1.2:1)/Math.sqrt(N),scope=p.kind==="ultimate"?"incoming_ultimate_direct":p.kind==="active"?"incoming_nonultimate_active_direct":"incoming_basic_direct";
   const base=p.who==="actor"?gmod(scope):1,g=a.guard&&a.guard.end>now?a.guard:null,guard=g&&dist(actor,a)<=g.range+eps&&(now<g.originalEnd-eps||g.extended&&g.coverMob===m.id&&g.coverAttack===p)?g:null,res=Math.min(base,guard?.factor??1),before=a.hp,loss=Math.min(before,raw*res),saved=Math.max(0,Math.min(before,raw*base)-loss),allSaved=Math.max(0,Math.min(before,raw)-loss);
   a.hp-=loss;o.guardSaved+=allSaved;if(p.who==="ally")o.allySaved+=allSaved;else{touch(scope,"guard_factor");touch(scope,"absorbed_reflect_ratio")}
   if(guard&&saved>eps&&guard.producer&&branch==="tran_dao"&&isB&&now<guard.originalEnd-eps){receipts[m.id]={end:now+3,guard,who:p.who};o.counterReceipts++;log("receipt",m.id,guard.id,p.who,round(saved))}
   if(guard&&guard.extended&&now>=guard.originalEnd-eps&&saved>eps){o.coverSaved+=saved;log("cover_saved",guard.id,m.id,round(saved))}
   if(p.who==="actor"&&guard&&saved>eps&&a.hp>eps){const ratio=Math.min(.30,Math.max(0,...vals(scope,"absorbed_reflect_ratio").map(r=>r.candidate.passives.absorbed_reflect_ratio)));const ref=Math.min(m.hp,saved*ratio*mf(m));m.hp-=ref;o.reflect+=ref;o.useful+=ref}
   if(p.kind==="basic"&&loss>eps){m.last=now;m.serial++}log("incoming",m.id,p.kind,p.who,round(loss),round(a.hp),guard?.id??null)
  }
  function create(r,m){if(m.hp<=eps)return;const old=liveState(m);if(branch==="cuong_dao"&&["active_01","active_03"].includes(r.slot)){state={n:Math.min(2,old+1),end:now+5,target:m.id,last:r.slot};o.producers++}
   if(branch==="lien_hoan"&&["active_01","active_02"].includes(r.slot)){if(!isB&&line==="a"){if(!old||state.last!==r.slot){state={n:old?Math.min(2,old+1):1,end:now+4,target:m.id,last:r.slot};o.producers++}}else if(r.slot==="active_01"||old){state={n:r.slot==="active_01"?1:Math.min(2,old+1),end:now+4,target:m.id,last:r.slot};o.producers++}}
  }
  function resolve(root,m,off,w){
   const r=root.r,p=r.candidate,n=node(r);if(m.hp<=eps||!validGeo(r,root.origin,root.anchor,m,off)){o.miss++;return}
   if(p.selfCostMaxHP&&!root.paid&&actor.hp-p.selfCostMaxHP<(p.minimumPostTradeHP??.35)-eps){o.blocked++;return}
   let b=root.b;if(!root.hit){b=bonus(r,m);const normalPacket=packet(r,b.ratio),base=packet(r,0),possible=isB&&branch==="cuong_dao"&&["active_04","ultimate"].includes(r.slot)&&b.n>0&&m.hp>eps&&m.guardEnd<=now&&!m.pend&&m.serial>0&&m.used!==m.serial&&m.next>now;
    let tempo=0;
    if(possible&&m.hp>normalPacket+eps&&now-m.last<1){tempo=[0,.375,.75][b.n];o.heavyOld++}
    else if(possible&&arm==="integrated"&&m.hp>normalPacket+eps&&now-m.last>=1&&now-m.last<=interval+eps&&nextKind(m)==="basic"&&!s.party&&s.profile!=="tracking"&&knownPath()){
     const eta=q(m.next+windup),delay=[0,.375,.75][b.n],newEta=q(m.next+delay+windup),exit=q(now+.75+.25);if(exit>eta+eps&&exit<=newEta+eps){tempo=delay;b={...b,ratio:0};o.heavyNew++;log("late_heavy",r.id,m.id,round(normalPacket-base),eta,newEta)}
    }
    if(root.sealed)b={...b,ratio:0};
    if(tempo){m.next+=tempo;m.used=m.serial}
    root.b=b;root.raw=packet(r,b.ratio);
    if(b.n){o.payoffs++;if(b.kind.startsWith("state"))state.n=Math.max(0,state.n-b.n);else if(b.kind.startsWith("position"))angle=-1;else if(b.kind==="own_mark_ratio"){m.markEnd=-1;if(branch==="tram_phach_dao"&&!isB){const prod=acts.find(x=>x.slot==="active_03");if(prod&&ready[prod.id]>now)ready[prod.id]-=Math.min(3,(ready[prod.id]-now)*.5)}}else if(b.kind.startsWith("counter")){
      const rec=receipts[m.id],g=rec?.guard,a=rec?who(rec.who):null;delete receipts[m.id];o.counterPayoff++;
      if(b.kind==="counter_cd"){
       const pnd=m.pend,extension=arm==="integrated"&&rec&&g&&a.hp>eps&&a.guard===g&&g.end>now+eps&&!g.extended&&dist(actor,a)<=g.range+eps&&m.hp>root.raw*mf(m)+eps&&pnd&&pnd.who===rec.who&&pnd.eta>g.originalEnd+eps&&pnd.eta<g.originalEnd+.75-eps;
       if(extension){g.end=pnd.eta+eps*4;g.extended=true;g.coverMob=m.id;g.coverAttack=pnd;b={...b,cd:0};root.b=b;o.cover++;log("extend",r.id,g.id,m.id,rec.who,g.originalEnd,pnd.eta)}else{o.counterCD++;log("counter_cd",r.id,m.id)}
      }
    }ready[r.id]=root.start+cooldown(r,b.cd)}
    root.hit=true;touch(r.slot,"outgoing_factor");touch(r.slot,"crit_bonus")
   }
   const raw=root.raw*w*root.weight*mf(m)*(branch==="tram_phach_dao"&&isB&&m.markEnd>now?m.markPower:1),d=Math.min(m.hp,Math.max(0,raw));if(d<=eps)return;
   if(p.selfCostMaxHP&&!root.paid){actor.hp-=p.selfCostMaxHP;root.paid=true;o.cost+=p.selfCostMaxHP;if(actor.hp<(p.minimumPostTradeHP??.35)-eps)o.invalid++}
   m.hp-=d;o.useful+=d;n.useful+=d;n.hits++;root.useful+=d;
   if(!root.created){root.created=true;create(r,m)}
   if(p.healFromUsefulDamage){const gain=Math.min(1-actor.hp,Math.max(0,p.healCapOwnMaxHP-root.healed),p.healFromUsefulDamage*d);actor.hp+=gain;root.healed+=gain;o.heal+=gain}
   if(p.markMode&&m.hp>eps&&off===0){m.markEnd=now+p.duration;m.markPower=p.markMode==="STRONGEST_VULNERABILITY"?Math.min(1.15,p.power):1}
   if(root.useful>root.raw*root.budget*1.15+eps)o.invalid++;
   log("hit",r.id,m.id,off,round(d),round(m.hp))
  }
  for(let tick=0;tick<=60/dt;tick++){now=tick*dt;if(actor.hp<=eps||!living().length)break;o.elapsed=now;
   if(move&&move.end<=now){actor.x=move.x;actor.y=move.y;move=null}
   if(state.end<=now||branch==="lien_hoan"&&mobs[state.target]?.hp<=eps)state.n=0;
   for(const m of living()){
    if(m.pend&&m.pend.eta<=now){incoming(m,m.pend);m.pend=null}
    if(m.hp<=eps)continue;
    if(s.profile==="armor"&&!m.pend&&m.hp/m.max<.75&&now>=m.guardNext){m.guardEnd=now+4;m.guardNext=now+13.5}
    if(!m.pend&&m.next<=now){const whoKey=s.party&&ally.hp>eps&&(m.starts+m.id)%3===1?"ally":"actor",a=who(whoKey);if(dist(a,pos(m,now))<=3.6){const kind=nextKind(m);m.starts++;m.pend={kind,who:whoKey,eta:q(now+windup),center:{x:a.x,y:a.y},point:s.profile!=="tracking"};m.next=now+interval;log("commit",m.id,kind,whoKey,m.pend.eta)}}
   }
   if(actor.hp<=eps)break;
   if(s.party&&ally.hp>eps&&tick%5===0){const m=living()[0];if(m){const d=Math.min(m.hp,.065*mf(m));m.hp-=d;o.allyUseful+=d}}
   if(root&&root.release<=now&&!root.released){const r=root.r,p=r.candidate;root.released=true;
    if(p.effect==="guard"){const candidates=s.party?[{k:"actor",a:actor},{k:"ally",a:ally}]:[{k:"actor",a:actor}];let target=p.guardPolicy==="self"?candidates.slice(0,1):candidates.filter(z=>z.a.hp>eps&&dist(actor,z.a)<=p.range).sort((x,y)=>x.a.hp-y.a.hp).slice(0,p.targetCap);for(const z of target){const factor=s.guardResidual;if(!z.a.guard||z.a.guard.end<=now||z.a.guard.factor>=factor){const end=now+p.duration;z.a.guard={id:root.seq,producer:p.counterCreate,originalEnd:end,end,factor,range:p.guardPolicy==="self"?Infinity:p.range,extended:false};log("guard",r.id,z.k,end)}}}
    else if(p.effect==="mobility"){const z=pos(root.target,now),d=dist(actor,z),delta=Math.min(p.range,Math.max(0,d-1.25));if(delta>0){actor.x+=(z.x-actor.x)*delta/d;actor.y+=(z.y-actor.y)*delta/d;if(branch==="anh_nhan"&&r.slot==="active_01"&&delta>=1)angle=now+3}}
    else {
     let selected=(p.shape==="single_target"?[root.target]:living().filter(m=>validGeo(r,root.origin,root.anchor,m,0))).filter(m=>m.hp>eps&&validGeo(r,root.origin,root.anchor,m,0));selected.sort((a,b)=>dist(pos(a,now),root.anchor)-dist(pos(b,now),root.anchor)||a.id-b.id);
     if(p.targetMode!=="AREA_ALL_BURST")selected=selected.slice(0,p.targetCap);root.weight=p.targetMode==="AREA_ALL_BURST"?Math.min(1,(p.allBudget??3)/Math.max(1,selected.length)):1;root.budget=selected.length*root.weight;
     let schedule=p.scheduledHitFractions;
     if(isB&&branch==="lien_hoan"&&["active_04","ultimate"].includes(r.slot)&&p.targetCap===1&&!p.projectile&&selected.length===1&&liveState(selected[0])===1){const m=selected[0],b=bonus(r,m),base=packet(r)*mf(m),first=packet(r,b.ratio)*mf(m)*schedule[0][1],old=first+eps<m.hp&&m.hp<=base+eps,P=threat(),last=q(now+schedule.at(-1)[0]),emergency=arm==="integrated"&&!old&&m.hp>packet(r,b.ratio)+eps&&first+eps<base&&P&&knownPath()&&exitPossible(now+.75,P.eta)&&!exitPossible(last+.75,P.eta);
      if(old||emergency){root.sealed=true;schedule=[[0,1]];if(old)o.closeOld++;else{o.closeNew++;log("emergency_close",r.id,m.id,P.eta,round(packet(r,b.ratio)-packet(r)))}}
     }
     for(const m of selected)for(const [off,w] of schedule)root.events.push({m,off,w,time:q(now+(p.projectile?dist(root.origin,root.anchor)/p.projectile:0)+off)});
     if(!selected.length)o.miss++;
    }
   }
   if(root&&root.released){const due=root.events.filter(e=>e.time<=now);root.events=root.events.filter(e=>e.time>now);for(const e of due)resolve(root,e.m,e.off,e.w);
    if(root.r.candidate.targetCap===1&&root.target.hp<=eps)root.events=[];if(!root.events.length){busy=q(now+(root.r.slot==="basic"?.375:.75));root=null}}
   if(actor.hp<=eps||root||move||now<busy||!living().length)continue;
   const P=threat();if(P&&knownPath()&&P.eta<=now+.75&&exitPossible(now,P.eta)){if(s.path!=="variable"||((tick+s.seed)%5!==0)){const dx=actor.x-P.center.x,dy=actor.y-P.center.y,len=Math.hypot(dx,dy),v=len?{x:dx/len,y:dy/len}:{x:0,y:1};move={x:actor.x+.8*v.x,y:actor.y+.8*v.y,end:now+.25};continue}else log("path_changed")}
   const m=living().sort((a,b)=>dist(actor,pos(a,now))-dist(actor,pos(b,now))||a.id-b.id)[0],d=dist(actor,pos(m,now)),options=[];
   for(const r of acts){const p=r.candidate;if((ready[r.id]??0)>now||p.selfCostMaxHP&&actor.hp-p.selfCostMaxHP<(p.minimumPostTradeHP??.35)-eps)continue;
    if(p.effect==="mobility"){if(d>2.9)options.push({r,score:.24});continue}
    if(p.effect==="guard"){const a=s.party&&p.guardPolicy!=="self"&&ally.hp>eps&&ally.hp<actor.hp?ally:actor;if(a.hp<.92&&(!a.guard||a.guard.end<=now+.25)&&dist(actor,a)<=p.range+eps)options.push({r,score:.24+(1-a.hp)*.2+(s.party&&a===ally?.08:0)});continue}
    if(d>p.range)continue;const b=bonus(r,m),cnt=p.shape==="single_target"?1:Math.min(N,p.targetCap??1),score=Math.min(m.hp,packet(r,b.ratio)*mf(m))*cnt/(Math.max(.25,p.cast*S/(1+mod(r.slot,"cast_speed_factor")))+.75+(p.scheduledHitFractions.at(-1)?.[0]??0));
    options.push({r,score:score+(p.healFromUsefulDamage&&actor.hp<.8?.06:0)-(p.selfCostMaxHP??0)*.2})
   }
   options.sort((a,b)=>b.score-a.score||a.r.id.localeCompare(b.r.id));const best=options[0];
   if(!best){const z=pos(m,now),delta=Math.min(.55,Math.max(0,d-1.25));if(d>eps)move={x:actor.x+(z.x-actor.x)*delta/d,y:actor.y+(z.y-actor.y)*delta/d,end:now+.25};continue}
   const r=best.r,p=r.candidate,cast=Math.max(.25,p.cast*S/(1+mod(r.slot,"cast_speed_factor")));touch(r.slot,"cast_speed_factor");touch(r.slot,r.slot==="basic"?"attack_speed_factor":"cooldown_recovery_factor");
   ready[r.id]=now+cooldown(r);root={seq:++seq,r,target:m,origin:{x:actor.x,y:actor.y},anchor:pos(m,now),start:now,release:q(now+cast),released:false,events:[],weight:1,budget:0,b:bonus(r,m),hit:false,created:false,paid:false,healed:0,useful:0};o.casts++;node(r).casts++;log("cast",r.id,m.id,root.release)
  }
  o.alive=+(actor.hp>eps);o.allyAlive=s.party?+(ally.hp>eps):0;o.hp=Math.max(0,actor.hp);o.allyHP=s.party?Math.max(0,ally.hp):0;o.clear=+!living().length;
  if(o.hp>1+eps||o.allyHP>1+eps||o.useful+o.allyUseful>mobs.reduce((a,m)=>a+m.max,0)+eps||o.coverSaved>o.guardSaved+eps||Object.entries(o).some(([k,v])=>typeof v==="number"&&!Number.isFinite(v)))o.invalid++;
  return o
 }
 const metrics=["useful","allyUseful","alive","allyAlive","hp","allyHP","clear","elapsed","casts","miss","payoffs","producers","guardSaved","allySaved","cost","heal","reflect","avoids","closeOld","closeNew","heavyOld","heavyNew","cover","coverSaved","counterReceipts","counterPayoff","counterCD","blocked"];
 const core=["useful","alive","allyAlive","hp","allyHP","clear","elapsed","casts","miss","payoffs","guardSaved","cost","heal","avoids","counterPayoff"];
 let runs=0,violations=0;const aggregates={},paired=[],examples={},baseCache={};
 function run(b,f,s,arm,drop=[],scopeEdit=null,trace=false){const r=fight(b,f,s,arm,drop,scopeEdit,trace);runs++;violations+=r.invalid;return r}
 function tally(key,caseId,b,c){const a=aggregates[key]??(aggregates[key]={n:0,changed:0,base:{},trial:{},up:{},down:{}});a.n++;let change=false;for(const k of metrics){a.base[k]=(a.base[k]??0)+b[k];a.trial[k]=(a.trial[k]??0)+c[k];if(c[k]>b[k]+eps){a.up[k]=(a.up[k]??0)+1;if(core.includes(k))change=true}else if(c[k]<b[k]-eps){a.down[k]=(a.down[k]??0)+1;if(core.includes(k))change=true}}
  if(change)a.changed++;paired.push([key,caseId,metrics.map(k=>round(b[k])),metrics.map(k=>round(c[k]))]);
 }
 for(const b of branches)for(const f of forms)for(let i=0;i<scenarios.length;i++){const s=scenarios[i],id=b+"|"+f+"|"+i;const base=run(b,f,s,"old");baseCache[id]=base;
  const activeTrial=["cuong_dao","lien_hoan","tran_dao"].includes(b)&&f.endsWith("b"),cur=activeTrial?run(b,f,s,"integrated"):base;baseCache[id+"|integrated"]=cur;
  if(activeTrial){tally("mechanic|"+b+"|"+f+"|"+s.profile,id,base,cur);const k=b==="cuong_dao"?"heavyNew":b==="lien_hoan"?"closeNew":"cover";if(cur[k]>0&&!examples[k])examples[k]={caseId:id,scenario:s,base:run(b,f,s,"old",[],null,true),trial:run(b,f,s,"integrated",[],null,true)}}
  for(const p of families){const drop=run(b,f,s,activeTrial?"integrated":"old",[p]);tally("passive|"+b+"|"+p+"|"+f,id,drop,cur)}
  if(b==="lien_hoan"||b==="anh_nhan"||b==="cuong_dao"){
   const group=b==="lien_hoan"?["passive_01","innate"]:b==="anh_nhan"?["passive_01","passive_05","innate"]:["passive_01","innate"];const off=run(b,f,s,activeTrial?"integrated":"old",group);tally("bundle|"+b+"|"+f,id,off,cur)
  }
  if(b==="tran_dao"){const arm=activeTrial?"integrated":"old",rest=["passive_01","passive_03","innate"];const off=run(b,f,s,arm,rest);tally("guard_shadow|with_P02|"+f,id,off,cur);const onlyNoP02=run(b,f,s,arm,["passive_02"]);const all=run(b,f,s,arm,["passive_02",...rest]);tally("guard_shadow|without_P02|"+f,id,all,onlyNoP02);const edit={passive_01:["incoming_basic_direct"],passive_02:["incoming_nonultimate_active_direct"],passive_03:["incoming_ultimate_direct"]};const scopeGuard=run(b,f,s,arm,[],edit);tally("guard_scope|"+f,id,cur,scopeGuard)}
  if(b==="lien_hoan"&&f!=="hh"){const scope=f.endsWith("a")?["active_01","active_02"]:["active_04","ultimate"],trial=run(b,f,s,activeTrial?"integrated":"old",[],{slot:"passive_03",scope});tally("scope|"+b+"|passive_03|"+f,id,cur,trial)}
 }
 for(const b of branches)for(const tier of ["i","d"])for(let i=0;i<scenarios.length;i++){const a=baseCache[b+"|"+tier+"a|"+i],base=baseCache[b+"|"+tier+"b|"+i];tally("AB|"+b+"|"+tier,b+"|"+i,a,base);if(["cuong_dao","lien_hoan","tran_dao"].includes(b))tally("AB_integrated|"+b+"|"+tier,b+"|"+i,a,baseCache[b+"|"+tier+"b|"+i+"|integrated"])}
 for(const a of Object.values(aggregates))for(const k of ["base","trial"])for(const m of metrics)a[k][m]=round(a[k][m]);
 return {status:"DESIGN_ONLY_SYNTHETIC_ROTATION_NOT_NATIVE",runs,violations,scenarios,metrics,aggregates,paired,examples,coverage:{branches:branches.length,regularForms:forms.length,passiveFamilies:branches.length*families.length,records:records.length,rare:"excluded from combat; prior exact audit retained"},limitations:["Synthetic ordinary enemy and one scripted ally, not actual species, gear, 6-person party, navigation or runtime. Fast/armor/point-lock, 0.5/0.75/1.0 attack windups, movement and guard residual .5/.82 are assumptions.","World grid .25s, time factor 1.5, fixed .375/.75 recovery; actual path availability modeled, not native path authority.","Guard winner per recipient and original guard-root receipt are proposed provenance, not current engine behavior. Reflect is modeled only on active winning guard and living defender, max scoped ratio capped .30, from additional HP saved by guard and capped by enemy HP; source reflect ignores candidate scope and has other mitigation/gear consumers, so no live consumer claim.","No boss/Core/EXP/economy/VFX/Save changes. Rare excluded; exact source rows unchanged. Matched A/B includes inherited A vs old B and, for three branches, integrated B. No owner approval."]}
}
const t=JSON.parse(fs.readFileSync(process.argv[2]||'docs/design/TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json','utf8')).pending_systems_review.final_shared_contract.total_skill_mechanic_authoring;
const r=integration(t.records);fs.writeFileSync(process.argv[3]||'w02_w03_integration_balance_trace.json',JSON.stringify(r));console.log(JSON.stringify({runs:r.runs,violations:r.violations,paired:r.paired.length,coverage:r.coverage}));if(r.violations)process.exitCode=1;
