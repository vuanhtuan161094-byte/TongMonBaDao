'use strict';
// Continuous Blade Studio battle fixture; no game runtime or new design authority.
window.TMBBladeHuntEngine=(function makeHuntEngine(M){
"use strict";
const DT=.25,EPS=1e-7,dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y),clamp=(n,l,u)=>Math.min(u,Math.max(l,n)),finite=(n,def,l,u)=>Number.isFinite(+n)?clamp(+n,l,u):def,alive=a=>a&&a.hp>0,byId=(a,b)=>a.id.localeCompare(b.id),tierSuffix=(tier,line)=>tier==="human"?"human":tier+"."+line;
function loadout(I,B,S,row,mode="design"){
 const chosen=M.model(I,B,row,mode),tier=chosen.tier,line=chosen.line,stage=tierSuffix(tier,line==="base"?"a":line);
 const all=[],take=(shard,key,suffix)=>{const q=shard.rows.find(x=>x[0].endsWith("."+key+"."+suffix));if(q)all.push(M.model(I,shard,q,mode))};
 if(B.key!=="blade/shared"){for(const k of ["active_01","active_02","active_03","active_04","ultimate","passive_01","passive_02","passive_03","passive_04","passive_05","innate"])take(B,k,stage)}
 for(const k of ["basic","mobility"])take(S,k,tier==="human"?"human":tier+".base");
 const actions=all.filter(x=>x.active&&!x.rare),passives=all.filter(x=>!x.active&&!x.rare),get=(key,field)=>passives.find(p=>p.key===key)?.raw.passive_modifiers?.[field]||0;
  // Static, already authored source channels only; contextual replacements/typed/gear remain HOLD.
  if(mode==="design"&&chosen.branch==="cuong_dao")for(const a of actions.filter(a=>a.branch==="cuong_dao"&&a.raw.effect==="damage")){a.wind=Math.max(.375,a.wind/(1+get("passive_03","cast_speed_factor")));a.cd=a.cd/(1+get("passive_04","cooldown_recovery_factor"))}
  const basicRate=mode==="design"&&chosen.branch==="tram_phach_dao"?1+get("passive_04","attack_speed_factor"):1;
  const staticDR=mode==="design"&&chosen.branch==="tran_dao"?passives.filter(p=>["passive_03","innate"].includes(p.key)||(tier==="human"&&["passive_01","passive_02","passive_05"].includes(p.key))).reduce((n,p)=>n*(p.raw.passive_modifiers.guard_factor??1),1):1;
 return {chosen,actions,passives,basicRate,staticDR,branch:chosen.branch,tier,line,mode,rare:chosen.rare};
}
function create(L,options={}){
 const atk=finite(options.atk,1000,1,1e7),heroHP=finite(options.heroHP,14000,100,1e8),mobHP=finite(options.mobHP,5000,100,1e8),incoming=finite(options.incoming,650,1,1e7),pack=Math.round(finite(options.pack,3,1,6)),party=options.party!==false,respawn=options.respawn!==false,focusOnly=options.focusOnly===true,enemyType=["normal","elite","caster","boss"].includes(options.enemyType)?options.enemyType:"normal";
 const actionBy=Object.fromEntries(L.actions.map(a=>[a.key,a])),chosen=L.chosen;
 const st={t:0,units:[],cooldowns:{},cast:null,waves:[],recover:0,events:[],effects:[],tokens:[],marks:[],team:null,guards:{},roots:{},receipt:null,cover:null,requested:null,kills:0,totalDamage:0,totalSaved:0,casts:0,rootSeq:0,allyReady:2.5,status:L.rare?"RARE HOLD":"Đang săn",lastSkill:"—",complete:false,params:{atk,heroHP,mobHP,incoming,pack,party,respawn,focusOnly,enemyType},metrics:{contacts:0,markPayoffs:0,markBonus:0,interrupts:0,ccRejected:0,ccApplied:0,enemyCasts:0,enemyMisses:0}};
 const unit=(id,kind,x,y,hp)=>({id,gen:1,kind,x,y,hp,max:hp,pose:"idle",poseUntil:0,facing:1,attackAt:0,respawnAt:0,evadeUntil:0,intent:null,stunUntil:0,rootUntil:0,slowUntil:0,controlLock:0});
 const hero=unit("H","hero",1.8,3.2,heroHP);st.units.push(hero);
 if(party)st.units.push(unit("A","ally",2.0,4.55,heroHP*.8));
 const spawnPos=i=>({x:7.5+(i%3)*1.25,y:2+Math.floor(i/3)*2.5+(i%3)*.6});
 for(let i=0;i<pack;i++){const p=spawnPos(i);st.units.push(unit("Q"+(i+1),"enemy",p.x,p.y,mobHP))}
 const ref=u=>({id:u.id,gen:u.gen}),find=q=>q&&st.units.find(u=>u.id===q.id&&u.gen===q.gen),eq=(a,b)=>a&&b&&a.id===b.id&&a.gen===b.gen,near=(u)=>st.units.filter(x=>x.kind==="enemy"&&alive(x)).sort((a,b)=>dist(u,a)-dist(u,b)||byId(a,b)),ally=()=>st.units.find(x=>x.kind==="ally"&&alive(x)),liveEnemies=()=>st.units.filter(x=>x.kind==="enemy"&&alive(x));
 function log(text,kind="info"){st.events.unshift({t:st.t,text,kind});if(st.events.length>32)st.events.length=32}
 function fx(type,a,b,amount=0,meta={}){st.effects.push({type,x:a.x,y:a.y,toX:b?.x??a.x,toY:b?.y??a.y,amount,born:st.t,life:type==="float"?1.1:type==="wave"?.75:type==="guard"?1:.5,...meta})}
 function pose(a,p,until){a.pose=p;a.poseUntil=until}
 function move(a,b,speed,stop){const dx=b.x-a.x,dy=b.y-a.y,n=Math.hypot(dx,dy);if(n<=stop+EPS)return false;const k=Math.min(speed*DT,n-stop)/n;a.x=clamp(a.x+dx*k,.6,12.4);a.y=clamp(a.y+dy*k,1.2,6.4);a.facing=dx<0?-1:1;pose(a,"walk",st.t+DT*1.5);return true}
 function attackHP(target,amount,src,tag="damage"){if(!alive(target))return 0;const d=Math.min(target.hp,Math.max(0,amount));target.hp-=d;if(d>0){fx("float",target,null,d,{tag});pose(target,target.hp<=0?"die":"hit",st.t+.4);if(target.kind==="enemy"&&src?.kind!=="enemy")st.totalDamage+=d;if(target.hp<=0){target.respawnAt=st.t+3;if(target.kind==="enemy"){st.kills++;log(target.id+" hạ gục","kill")}else log(target.id==="H"?"Đệ tử gục":"Đồng đội gục","bad")}}return d}
 function expire(){
  st.tokens=st.tokens.filter(x=>x.until>st.t+EPS);st.marks=st.marks.filter(x=>x.until>st.t+EPS&&alive(find(x.target)));if(st.team&&(st.team.until<=st.t+EPS||!alive(find(st.team.target))))st.team=null;
  for(const [id,g] of Object.entries(st.guards)){const u=st.units.find(x=>x.id===id);if(!alive(u)||g.until<=st.t+EPS||u.gen!==g.gen||g.zone&&dist(u,g.zone)>g.zone.radius+EPS){delete st.guards[id];log("Guard "+id+" hết hiệu lực","guard")}}
  for(const [id,g] of Object.entries(st.roots))if(g.until<=st.t+EPS||!alive(hero)){delete st.roots[id]}
  if(st.receipt&&(st.receipt.until<=st.t+EPS||!alive(find(st.receipt.target))||!st.roots[st.receipt.root]))st.receipt=null;
  st.effects=st.effects.filter(x=>x.born+x.life>=st.t-EPS);
 }
 function ready(a){return a&&!L.rare&&alive(hero)&&!st.cast&&st.recover<=st.t+EPS&&(st.cooldowns[a.id]??0)<=st.t+EPS}
 function targets(a,center,origin,heading,main){
  const m=a.raw,e=liveEnemies(),k=a.key;
  if(a.cap===1&&m.shape==="single_target"||a.design&&a.branch==="cuong_dao"&&a.advanced&&a.b&&k==="ultimate"){const z=find(main);return alive(z)&&dist(z,origin)<=m.range+.08?[z]:[]}
  if(m.shape==="circle")return e.filter(z=>dist(z,center)<=m.radius+EPS).sort((x,y)=>dist(x,center)-dist(y,center)||byId(x,y)).slice(0,a.cap);
  if(m.shape==="line"){const len=m.radius>0?m.radius:m.range;return e.map(z=>{const dx=z.x-origin.x,dy=z.y-origin.y;return {z,s:dx*heading.x+dy*heading.y,w:Math.abs(dx*heading.y-dy*heading.x)}}).filter(x=>x.s>=-EPS&&x.s<=len+EPS&&x.w<=.85+EPS).sort((x,y)=>x.s-y.s||byId(x.z,y.z)).slice(0,a.cap).map(x=>x.z)}
  const z=find(main);return alive(z)&&dist(z,origin)<=m.range+.08?[z]:[];
 }
 function protectTarget(a){
  if(!a.design)return a.raw.guard_target_policy==="self"?hero:([hero,ally()].filter(alive).sort((x,y)=>x.hp/x.max-y.hp/y.max||byId(x,y))[0]||hero);
  if(a.key==="active_01"||!a.advanced)return hero;
  const z=ally();if(!z||dist(hero,z)>a.raw.range+EPS)return hero;
   const threat=u=>liveEnemies().reduce((n,q)=>n+(q.intent&&eq(q.intent.target,ref(u))?3:dist(q,u)<2.6?1:0),0)+(1-u.hp/u.max);
   return threat(z)>threat(hero)?z:hero;
 }
 function mobilityReach(a){return a.branch==="tram_phach_dao"&&a.key==="active_04"?(actionBy.active_01?.raw.range??2.9):(actionBy.basic?.raw.range??2.2)}
 function commit(a,z){
  if(!ready(a))return false;
  const m=a.raw,isGuard=m.effect==="guard",mob=m.effect==="mobility";
  if(mob){if(!z||dist(hero,z)<=mobilityReach(a)+.2||dist(hero,z)>m.range+EPS)return false;const n=dist(hero,z),stop=mobilityReach(a)-.1;st.cooldowns[a.id]=st.t+a.cd;st.recover=st.t+.75;hero.evadeUntil=st.t+m.duration;st.cast={a,mob:true,target:ref(z),goal:{x:z.x+(hero.x-z.x)*stop/n,y:z.y+(hero.y-z.y)*stop/n},id:++st.rootSeq,started:st.t,release:st.t+.75};st.casts++;st.lastSkill=a.name;log(a.name+" · bộ pháp","cast");fx("dash",hero,st.cast.goal);return true}
  if(isGuard)z=protectTarget(a);
  if(!alive(z)||dist(hero,z)>m.range+.08)return false;
  const dx=z.x-hero.x,dy=z.y-hero.y,n=Math.hypot(dx,dy)||1,id=++st.rootSeq,origin={x:hero.x,y:hero.y},center={x:z.x,y:z.y};
  if(isGuard&&a.design&&a.dual)Object.assign(center,origin);
  const heading={x:dx/n,y:dy/n};
  st.cast={id,a,target:ref(z),origin,center,heading,started:st.t,release:st.t+a.wind,mark:null,receipt:null};
  if(a.sink){const eligible=targets(a,center,origin,heading,ref(z));st.cast.mark=st.marks.find(mark=>eligible.some(e=>eq(mark.target,ref(e))))??null;if(st.cast.mark)st.cast.mark={target:{...st.cast.mark.target},version:st.cast.mark.version}}
  if(a.counter&&st.receipt&&eq(st.receipt.target,ref(z)))st.cast.receipt={...st.receipt};
  st.cooldowns[a.id]=st.t+Math.max(a.key==="basic"?1.125/L.basicRate:DT,a.cd);st.casts++;st.lastSkill=a.name;hero.facing=dx<0?-1:1;pose(hero,a.key==="basic"?"attack":"cast",st.t+a.wind+.2);log(a.name,"cast");
  return true
 }
 function applyGuard(c){
  const a=c.a,p=a.raw.power,T=a.raw.duration,z=find(c.target),own=a.design?(a.key==="active_01"||!a.advanced||!alive(z)||z.id==="H"||a.dual):z?.id==="H",candidate=ally(),dual=!!(a.dual&&candidate&&dist(candidate,c.center)<=a.raw.radius+EPS&&dist(candidate,hero)<=a.raw.range+EPS),selected=dual?candidate:a.dual?hero:alive(z)&&dist(z,c.center)<=(a.raw.radius||.15)+EPS&&dist(z,hero)<=a.raw.range+EPS?z:hero;
  const allowReserve=a.design&&a.advanced&&a.b&&own&&!!candidate&&(a.key==="active_01"||a.key==="ultimate"||selected.id==="H"),r=allowReserve?(a.tier==="immortal"?.055:.06):0;
  const actualSelf=dual?.6*(p-r):selected.id==="H"?p-r:0,actualAlly=dual?.4*(p-r):selected.id!=="H"?p:0;
  const root={id:c.id,until:st.t+T,reserve:r,used:false,range:a.raw.range,ally:actualAlly?ref(selected):null,zone:a.raw.shape==="circle"?{x:c.center.x,y:c.center.y,radius:a.raw.radius}:null,source:a.id};
  st.roots[c.id]=root;
  function admit(u,power){if(!alive(u)||power<.05-EPS||root.zone&&dist(u,root.zone)>root.zone.radius+EPS)return false;const old=st.guards[u.id];if(old&&old.power>=power-EPS)return false;const until=old?Math.min(old.until,root.until):root.until;st.guards[u.id]={root:c.id,gen:u.gen,power,until,zone:root.zone};fx("guard",u,null,0,{power});log(u.id+" guard "+M.pct(power),"guard");return true}
  if(actualSelf>0)admit(hero,actualSelf);
  if(actualAlly>0)admit(selected,actualAlly);
  if(dual)log("Bảo hộ kép "+M.pct(actualSelf)+" / "+M.pct(actualAlly)+" · dự trữ "+M.pct(r),"guard");
 }
 function markApply(c,target){
  if(!alive(target))return;const a=c.a;if(!a.design)return;
  const q=ref(target),until=st.t+a.raw.duration,power=a.raw.power,isTeam=a.team&&!!ally();
  if(isTeam){if(st.team&&(st.team.used||st.team.power>=power-EPS))return;st.team={target:q,power,used:false,version:c.id,until:st.team?Math.min(st.team.until,until):until};log("Team opening 1 lượt · "+target.id,"mark");fx("mark",target);return}
  const old=st.marks.find(x=>eq(x.target,q));if(old){if(old.power>=power-EPS)return;old.power=power;old.version=c.id;old.until=Math.min(old.until,until)}else{if(st.marks.length>=2)return;st.marks.push({target:q,until,power,version:c.id})}
  log("Phách Ấn riêng · "+target.id,"mark");fx("mark",target)
 }
 function useCover(c,actual){
  const q=c.receipt;if(!q||!st.receipt||!eq(q.target,st.receipt.target)||q.root!==st.receipt.root||q.until<=st.t+EPS||!actual.some(e=>eq(ref(e),q.target)))return;
  st.receipt=null;const root=st.roots[q.root],z=ally();if(!root||root.used||root.until<=st.t+EPS||root.reserve<.05||!alive(z))return;
  const old=st.guards[z.id];if(old&&old.power>=root.reserve-EPS)return;
  if(root.ally&&!eq(root.ally,ref(z))&&st.guards[root.ally.id]?.root===root.id)return;
  if(dist(z,hero)>root.range+EPS||root.zone&&dist(z,root.zone)>root.zone.radius+EPS)return;
  root.used=true;st.guards[z.id]={root:root.id,gen:z.gen,power:root.reserve,until:old?Math.min(old.until,root.until):root.until,oneShot:true,zone:root.zone};root.ally=ref(z);fx("guard",z,null,0,{power:root.reserve});log("Hồi Sơn · cover 1 đòn "+M.pct(root.reserve),"guard")
 }
 function release(c){
  const a=c.a,m=a.raw,z=find(c.target);st.cast=null;st.recover=st.t+(a.key==="basic"?.375:.75);
  if(m.effect==="guard"){applyGuard(c);return}
  if(m.shape!=="line"&&!alive(z)){log("Mất mục tiêu trước release","bad");return}
  if(z&&dist(z,c.origin)>m.range+.08&&m.shape!=="line"){log("Ngoài tầm lúc release","bad");return}
  const selected=targets(a,c.center,c.origin,c.heading,c.target);if(!selected.length){log("Không còn mục tiêu hợp lệ","bad");return}
  if(a.spend){let n=a.key==="ultimate"?st.tokens.length:a.b?Math.min(1,st.tokens.length):0;st.tokens.sort((x,y)=>x.until-y.until||x.root-y.root).splice(0,n);if(n)log("Tiêu "+n+" Đao Thế","resource")}
  const hits=a.design&&a.branch==="cuong_dao"&&a.advanced&&a.key==="ultimate"?(a.b?1:3):m.effect==="damage"?Math.max(1,m.hit_count):1,spaced=a.design&&hits>1; // distinct illustrative contacts; same root and total authored ratio
  const root={c,cohort:selected.map(ref),hits,done:0,useful:new Map(),markUsed:false};for(let j=0;j<hits;j++)st.waves.push({due:st.t+(spaced?j*DT:0),root,index:j});
  st.recover=Math.max(st.recover,st.t+(spaced?(hits-1)*DT:0)+(a.key==="basic"?.375:.75))
 }
 function settle(w){
  const root=w.root,c=root.c,a=c.a,m=a.raw,amount=atk*m.damage_ratio/root.hits,eligible=new Set(targets(a,c.center,c.origin,c.heading,c.target).map(z=>z.id+":"+z.gen));
  for(const q of root.cohort){const z=find(q);if(!alive(z)||!eligible.has(q.id+":"+q.gen))continue;
    fx(a.key==="basic"?"slash":a.key==="ultimate"?"wave":m.shape==="line"?"line":"slash",hero,z,0,{branch:a.branch,ultimate:a.key==="ultimate",phase:w.index});
    const mi=a.sink&&!root.markUsed&&c.mark&&eq(c.mark.target,q)?st.marks.findIndex(x=>eq(x.target,q)&&x.version===c.mark.version&&x.until>st.t+EPS):-1;
     // Raw source illustration, not a final typed/gear coefficient.
     const multiplier=mi>=0?clamp(st.marks[mi].power,1,1.15):1,before=z.hp,d=attackHP(z,amount*multiplier,hero);
     if(d>0){st.metrics.contacts++;root.useful.set(q.id+":"+q.gen,z);if(mi>=0){st.marks.splice(mi,1);root.markUsed=true;st.metrics.markPayoffs++;st.metrics.markBonus+=Math.max(0,d-Math.min(before,amount));log("Tiêu Phách Ấn ×"+M.fmt(multiplier)+" (hệ số nguồn minh họa)","mark");fx("mark",z)}}
  }
  root.done++;
  if(root.done===root.hits){const actual=[...root.useful.values()];
    if(a.prod){let n=Math.min(3-st.tokens.length,a.key==="active_01"?Math.min(1,actual.length):actual.length);for(let i=0;i<n;i++)st.tokens.push({until:st.t+24,root:c.id,source:a.id});if(n)log("Đao Thế +"+n+" ("+st.tokens.length+"/3)","resource")}
    if(m.effect==="mark"&&actual.length)markApply(c,actual[0]);
    if(a.counter)useCover(c,actual);
  }
 }
 function enemyStrike(e,u){
  if(!alive(u)||u.evadeUntil>st.t+EPS){fx("float",u??hero,null,0,{text:"NÉ",tag:"guard"});return}
  const g=st.guards[u.id],raw=incoming*(u===hero?L.staticDR:1),without=Math.min(u.hp,raw),factor=g?1-g.power:1,loss=Math.min(u.hp,raw*factor),saved=Math.max(0,without-loss);
  fx("enemy",e,u);attackHP(u,loss,e);if(saved>EPS){st.totalSaved+=saved;fx("float",u,null,saved,{text:"−"+M.fmt(saved,0)+" tổn hại",tag:"guard"});if(g.oneShot)delete st.guards[u.id];
    if(u===hero&&L.mode==="design"&&L.branch==="tran_dao"&&alive(hero)&&st.roots[g.root]&&!g.oneShot){
      if(L.line==="b"&&L.tier!=="human"&&!st.receipt&&!st.roots[g.root].used){st.receipt={root:g.root,target:ref(e),until:g.until};log("Quyền Hồi Sơn · "+e.id,"resource")}
      else{const rates=L.passives.filter(p=>!(p.advanced&&p.key==="passive_05")&&p.raw.passive_modifiers.absorbed_reflect_ratio).map(p=>p.raw.passive_modifiers.absorbed_reflect_ratio);const f=Math.max(0,...rates);if(f>0&&alive(e)){attackHP(e,saved*Math.min(.30,f),hero,"reflect");fx("reflect",hero,e);log("Phản lực "+M.fmt(saved*f,0),"guard")}}
    }
  }
 }
 function choose(){
  const e=near(hero)[0];if(!e)return;
  let choices=[];const priority=st.requested&&L.actions.find(a=>a.id===st.requested);
  if(priority&&priority.raw.effect==="mobility"&&ready(priority)){const d=dist(hero,e),reach=priority.raw.range,basicReach=mobilityReach(priority)+.2;if(d>reach+EPS){move(hero,e,2.05,Math.max(basicReach+.15,reach-.1));return}if(d<=basicReach){log("Bộ pháp: đã trong tầm, không phát lệnh","bad");st.requested=null}else if(commit(priority,e)){st.requested=null;return}}
  if(priority&&st.requested)choices.push(priority);
  if(!focusOnly){if(L.branch==="tran_dao"){const threat=liveEnemies().some(x=>x.intent||dist(x,hero)<2.6||ally()&&dist(x,ally())<2.6);if(threat)choices.push(actionBy.ultimate,actionBy.active_01,actionBy.active_03);if(st.receipt)choices.push(actionBy.active_02,actionBy.active_04)}
    if(L.branch==="cuong_dao")choices.push(...(st.tokens.length?[actionBy.ultimate,actionBy.active_04]:[]),actionBy.active_01,actionBy.active_03,actionBy.active_02,actionBy.active_04,actionBy.ultimate);
    else if(L.branch==="tram_phach_dao")choices.push(...(st.marks.length?[actionBy.active_01,actionBy.active_02]:[]),actionBy.active_03,actionBy.ultimate,actionBy.active_01,actionBy.active_02,actionBy.active_04);
    else if(L.branch==="tran_dao")choices.push(actionBy.active_02,actionBy.active_04);
  }else if(chosen.active&&!chosen.rare)choices.push(chosen);
  choices.push(actionBy.basic);const unique=[...new Set(choices.filter(Boolean))];
  for(const a of unique){if(!ready(a))continue;let z=e;
     if(a.design&&a.branch==="cuong_dao"&&a.advanced){const legal=near(hero).filter(q=>dist(hero,q)<=a.raw.range+EPS);if(legal.length){if(a.b&&["active_01","active_02","active_04","ultimate"].includes(a.key))z=legal.sort((x,y)=>y.hp-x.hp||byId(x,y))[0];else if(!a.b&&a.raw.shape==="circle")z=legal.sort((x,y)=>liveEnemies().filter(q=>dist(q,y)<=a.raw.radius+EPS).length-liveEnemies().filter(q=>dist(q,x)<=a.raw.radius+EPS).length||byId(x,y))[0]}}
     if(a.design&&a.branch==="tram_phach_dao"&&a.key==="active_04"){const q=a.b&&!st.team?.used?find(st.team?.target):!a.b?find(st.marks[0]?.target):null;if(alive(q))z=q}
     if(a.counter&&st.receipt&&alive(find(st.receipt.target)))z=find(st.receipt.target);if(a.sink&&st.marks.length&&alive(find(st.marks[0].target)))z=find(st.marks[0].target);if(a.raw.effect==="guard"&&a!==priority&&near(hero).every(q=>dist(q,hero)>2.6)&&(!ally()||near(ally()).every(q=>dist(q,ally())>2.6)))continue;if(commit(a,z)){if(priority===a)st.requested=null;return}}
  const next=unique.find(a=>ready(a)&&a.raw.effect!=="guard"&&a.raw.effect!=="mobility");
  if(next){const z=next.counter&&st.receipt&&alive(find(st.receipt.target))?find(st.receipt.target):e;const reach=next.raw.shape==="line"?Math.min(next.raw.range,next.raw.radius||next.raw.range):next.raw.range;if(dist(hero,z)>reach-.1){if(ready(actionBy.mobility)&&dist(hero,z)>reach+1&&commit(actionBy.mobility,z))return;move(hero,z,2.05,Math.max(.8,reach-.15))}}
 }
 function step(){
  if(L.rare||!alive(hero)||st.complete)return st;
  st.t=+(st.t+DT).toFixed(4);expire();
  for(const u of st.units){if(alive(u)&&u.poseUntil<=st.t)u.pose="idle";if(!alive(u)&&u.kind==="enemy"&&respawn&&u.respawnAt<=st.t+EPS){const p=spawnPos(Number(u.id.slice(1))-1);u.gen++;u.x=p.x;u.y=p.y;u.hp=u.max;u.pose="idle";u.intent=null;u.stunUntil=u.rootUntil=u.slowUntil=u.controlLock=0;u.attackAt=st.t+1;log(u.id+" tái xuất hiện (mẫu)")}}
  if(st.cast){const c=st.cast;if(c.mob){move(hero,c.goal,5.5,0);if(dist(hero,c.goal)<.05||st.t>=c.release+1.25){st.cast=null;st.recover=Math.max(st.recover,st.t+.25);log(dist(hero,c.goal)<.05?"Bộ pháp hoàn tất":"Bộ pháp hủy","cast")}}else if(st.t>=c.release-EPS)release(c)}
  const due=st.waves.filter(w=>w.due<=st.t+EPS);st.waves=st.waves.filter(w=>w.due>st.t+EPS);for(const w of due)settle(w);
  for(const e of liveEnemies()){
    if(e.stunUntil>st.t+EPS){pose(e,"idle",st.t+DT);continue}
    const candidates=[hero,ally()].filter(alive).sort((a,b)=>dist(e,a)-dist(e,b)||byId(a,b)),u=candidates[0];if(!u)continue;
    const reach=enemyType==="caster"?4.1:1.1,wind=enemyType==="boss"?1.25:enemyType==="caster"?1:enemyType==="elite"?.75:.5;
    if(e.intent){const q=find(e.intent.target);if(st.t>=e.intent.release-EPS){e.intent=null;if(alive(q)&&dist(e,q)<=reach+.15){pose(e,"attack",st.t+.45);enemyStrike(e,q)}else{st.metrics.enemyMisses++;log(e.id+" đánh hụt · mục tiêu rời tầm","bad")}}continue}
    e.facing=u.x<e.x?-1:1;if(dist(e,u)>reach){if(e.rootUntil<=st.t+EPS)move(e,u,e.slowUntil>st.t+EPS?.575:1.15,reach-.05)}
    else if(e.attackAt<=st.t+EPS){e.attackAt=st.t+wind+2.25;e.intent={target:ref(u),release:st.t+wind};st.metrics.enemyCasts++;pose(e,"attack",st.t+wind);log(e.id+" chuẩn bị "+(enemyType==="caster"?"thi pháp":"tấn công"),"enemy")}
  }
  const a=ally();if(a){const e=near(a)[0];if(e){const primary=L.actions.find(x=>x.key==="active_01"&&["damage","mark"].includes(x.raw.effect)&&x.raw.shape==="single_target"),usePrimary=!!(primary&&st.team&&!st.team.used&&eq(st.team.target,ref(e))),action=usePrimary?primary:actionBy.basic,reach=action?.raw.range??2.2;if(dist(a,e)>reach)move(a,e,1.6,reach-.1);else if(st.allyReady<=st.t+EPS&&action){st.allyReady=st.t+Math.max(1.125,action.cd);pose(a,"attack",st.t+.5);const d=attackHP(e,atk*.55*action.raw.damage_ratio,a);fx("slash",a,e,0,{branch:"shared"});if(usePrimary&&d>0&&st.team&&eq(st.team.target,ref(e))){st.team.used=true;log("Team opening · "+primary.name+" (ally mẫu), bonus HOLD; tombstone giữ tới hạn","mark")}}}}
  if(!st.cast&&st.recover<=st.t+EPS)choose();
  if(!alive(hero)){st.complete=true;st.status="Đệ tử gục — thử lại"}else if(!respawn&&!liveEnemies().length){st.complete=true;st.status="Hoàn tất lượt săn"}else st.status=st.cast?st.cast.a.name:st.recover>st.t?"Hồi phục":"Săn quái";
  return st;
 }
 // Independent manual mechanics fixture only. No authored skill binds to this method.
 function testCC(kind){
   const q=near(hero)[0];if(!alive(hero)||!q||L.rare||L.mode!=="design"||st.complete)return false;
   if(!["stun","push","root","slow","interrupt"].includes(kind))return false;
   const hard=["stun","push","interrupt"].includes(kind);
   if((hard&&enemyType==="boss")||(hard&&q.controlLock>st.t+EPS)){st.metrics.ccRejected++;log(q.id+" KHÁNG "+kind+" (fixture)","bad");return false}
   if(kind==="interrupt"&&!q.intent){st.metrics.ccRejected++;log(q.id+" không có chiêu đang chuẩn bị","bad");return false}
   if(kind==="stun"){q.stunUntil=st.t+1;q.controlLock=st.t+2}
   if(kind==="root")q.rootUntil=st.t+2;
   if(kind==="slow")q.slowUntil=st.t+2;
   if(kind==="push"){const dx=q.x-hero.x,dy=q.y-hero.y,n=Math.hypot(dx,dy)||1;q.x=clamp(q.x+dx/n*1.5,.6,12.4);q.y=clamp(q.y+dy/n*1.5,1.2,6.4);q.controlLock=st.t+2}
   if(hard&&q.intent){q.intent=null;st.metrics.interrupts++;log(q.id+" bị ngắt chiêu thật","mark")}
   if(kind==="interrupt")q.controlLock=st.t+2;
   st.metrics.ccApplied++;fx("mark",q);log(q.id+" · "+kind+" [CC FIXTURE — chưa gán skill]","mark");return true
 }
 function request(id){const a=L.actions.find(x=>x.id===id);if(!a||L.rare)return false;st.requested=id;return true}
 log(L.rare?"Rare HOLD, không live cast":"Bãi săn mô phỏng · chỉ số và AI mẫu");
 return {state:st,step,request,testCC,ready,loadout:L,hero};
}
return {loadout,create,DT,dist};
})(window.TMBBladeModel);
