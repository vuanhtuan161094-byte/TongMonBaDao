# SAS44 — DESIGN LAB V3 REFERENCE (not runtime or CI)
Pinned 0d8a4925a627ee25f11fbbb7d0cd32491a9e87c3. Both sides use SAS43 divine candidate base, side0 V3 adds six new P and four new A variants. Exploratory rounds exposed F05 sweep short-circuit, F27 swept-only loss of terminal contact, low swept collateral, orbit placement and a post-release hard-CC omission. Final V3 settles every admitted sweep contact, uses actual cross-target endpoint on even beats bounded to3 and terminal/sweep union, moving orbit angular samples every quarter tick (one blade, four rotations, one gen/revolution cap3), legal ring reposition, and suppresses individual F27 hop/finish attempts during actual hard CC on both sides. P18 transfer excludes original owner and recipient. Prior exploratory rounds excluded from final count. Discrete contact samples, no actual terrain/LOS/canonical authority. Extract JS and rerun. All proposals OPEN.

```js
function rules(){
 const marginal=(d,g,other,h,s)=>Math.max(0,Math.min(h,Math.max(0,d-other-s))-Math.min(h,Math.max(0,d-g-s)));
 const chain=(hpLoss,dead,waiver,link)=>link<2&&(dead||hpLoss>0&&waiver)?{advance:true,waiver:waiver&&dead}: {advance:false,waiver};
 const boundary=(p,q,c,r)=>{let dx=q.x-p.x,dy=q.y-p.y,ux=p.x-c.x,uy=p.y-c.y,A=dx*dx+dy*dy,B=2*(ux*dx+uy*dy),C=ux*ux+uy*uy-r*r;if(A===0||C>1e-7||Math.hypot(q.x-c.x,q.y-c.y)<=r+1e-7)return null;let f=(-B+Math.sqrt(Math.max(0,B*B-4*A*C)))/(2*A);return {x:p.x+dx*Math.max(0,Math.min(1,f)),y:p.y+dy*Math.max(0,Math.min(1,f))}};
 const lethal=(h,d,cap,ready,direct)=>ready&&direct&&d>=h&&h>Math.max(0,d-cap)?{ok:true,hp:h-Math.max(0,d-cap)}:{ok:false,hp:Math.max(0,h-d)};
 const fork=(others,alive,upgrade)=>others.length?{kind:"fork",ids:others.slice(0,3)}:alive&&upgrade?{kind:"return",ids:[]}:null;
 const response=(a,expiry,t)=>!!a&&expiry>t;
 const sweep=(G,A)=>G>0&&A>0?(60+Math.min(70,25*G/A))*6:0;
 const counter=(G,A,evade)=>220+(evade?80:Math.min(100,25*G/A));
 const crossHop=(p,z,lim)=>{let d=Math.hypot(z.x-p.x,z.y-p.y);if(d<=1e-8||d+.75>lim+1e-8)return null;let q={x:z.x+(z.x-p.x)/d*.75,y:z.y+(z.y-p.y)/d*.75};return q.x>=0&&q.x<=20&&q.y>=0&&q.y<=12?q:null};
 const arcHit=(p,z,rad,w,start,span)=>{let d=Math.hypot(z.x-p.x,z.y-p.y);if(Math.abs(d-rad)>w)return false;let theta=Math.atan2(z.y-p.y,z.x-p.x),a=((theta-start)%(2*Math.PI)+2*Math.PI)%(2*Math.PI);return a<=span+1e-8||2*Math.PI-a<=w/Math.max(rad,.01)||a-span<=w/Math.max(rad,.01)};
 return {marginal,chain,boundary,lethal,fork,response,sweep,counter,crossHop,arcHit};
}
function runLab(){
 const R=rules(),S=4,T=480,N=24,cap=3,Q=x=>Math.ceil(x*4-1e-8),clamp=(n,a,b)=>Math.min(b,Math.max(a,n)),dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y),point=a=>({x:a.x,y:a.y}),project=(a,b,l)=>{let d=dist(a,b)||1;return {x:clamp(a.x+(b.x-a.x)*l/d,0,20),y:clamp(a.y+(b.y-a.y)*l/d,0,12)}},seg=(p,a,b)=>{let x=b.x-a.x,y=b.y-a.y,d=x*x+y*y,k=clamp(((p.x-a.x)*x+(p.y-a.y)*y)/(d||1),0,1);return Math.hypot(p.x-a.x-k*x,p.y-a.y-k*y)};
 const builds=[["F07","F29","F19a","F01","F20"],["F19s","F15","F10","F11","F08"],["F13","F05","F06","F21","F27"]];
 const specs={F19o:[32,1,1.75,5],F01:[5,.5,1.25,3.2],F03:[7,.5,1.75,4.5],F05:[7.5,.5,3.5,3.2],F06:[11,.5,1.25,3],F07:[26,.25,.75,4.5],F08:[14,.75,1.5,5],F10:[24,1,1.75,5.5],F11:[18,.75,1.5,6],F13:[16,.5,1.25,4],F15:[26,1,1.75,7],F19s:[28,1,1.75,6],F19a:[32,1,1.75,5],F20:[32,1.25,2,7],F21:[30,1,1.75,6],F27:[36,.5,4.25,6],F29:[52,1,1.75,6],E:[8,1,1.75,5]};
 const allA=["F01","F03","F05","F06","F07","F08","F10","F11","F13","F15","F19","F20","F21","F27","F29"],allP=[2,4,7,9,12,14,16,18,22,24,26,28,30];
 function one(fixture,variant,domain,seed,flip=false){
  let x=seed>>>0,r=()=>((x=(Math.imul(1664525,x)+1013904223)>>>0)/4294967296),t=0,id=0,actors=[],fields=[],prisons=[],orbits=[],queue=Array.from({length:T+50},()=>[]),coverageA={},coverageP={},receipts={},metrics={damage:[0,0],cloneDamage:[0,0],roots:[0,0],formHits:[0,0],casts:[0,0],activeTicks:[0,0],basicTicks:[0,0],moveTicks:[0,0],saves:[0,0],sac:[0,0],self:[0,0],deaths:[0,0],kills:[0,0],dispels:[0,0],stolen:[0,0],blockedBuff:[0,0],judgments:[0,0],domainCollapse:[0,0],domainMarks:[0,0],lifeExtend:[0,0],assists:[0,0],cloneSpawn:[0,0],cloneEmp:[0,0],peakClones:0,maxQueue:0,overlap:0,lateSource:0,capFail:0,refractory:0,guards:[0,0],cc:[0,0],finish:120}; 
  function actor(side,b,x,y,synthetic=false,boss=false,owner=null){
   let a={id:++id,side,b,x,y,synthetic,boss,owner,clone:!!owner,new:owner?owner.new:!synthetic,smart:owner?owner.smart:!synthetic,upgrade:owner?owner.upgrade:!synthetic&&side===0&&variant.startsWith("v3"),split:!owner&&side===0&&variant!=="v3direct",short:!owner&&side===0&&variant==="v3short",orbit:!owner&&side===0&&variant==="v3orbit",domain:side===0?domain:"charge",alive:true,A:owner?45:boss?145:synthetic?85:100,D:owner?90:boss?180:synthetic?100:150,H:owner?1500:boss?65000:synthetic?2500:5000,hp:0,expiry:owner?t+32:1e9,free:t,next:t,occ:"",cc:0,ccReady:0,slow:0,disarm:0,cd:{},pass:{},pending:null,shield:0,shieldEnd:0,form:0,extend:0,as:0,st:0,stTarget:0,stEnd:0,full:0,wave:0,waveEnd:0,charge:0,marks:0,markEnd:0,cloneCount:0,cloneStage:0,extended:false,armor:0,armorEnd:0,buff:null,stolen:null,embargo:{},embargoCD:{},guardEnd:0,guardCap:0,wardEnd:0,wards:0,opening:0,assistEnd:0,assist:0,assistReady:0,mask:0};a.hp=a.H;a.shadow=0;a.rescueMeta=null;a.stored=0;a.guardStore=false;actors.push(a);return a
  }
  let num=fixture==="duel"?1:fixture==="3v3"?3:fixture==="30stress"?30:6,enemyNum=fixture==="boss"?1:fixture==="pack"?18:num;
  for(let side of [0,1])for(let i=0;i<(side?enemyNum:num);i++){
   let left=(side===0)!==flip,xx=left?3+Math.floor(i/6)*.6:17-Math.floor(i/6)*.6,yy=2+(i%6)*1.6;
   actor(side,i%3,xx,yy,side===1&&["boss","pack"].includes(fixture),side===1&&fixture==="boss")
  }
  let real=s=>actors.filter(a=>a.alive&&!a.clone&&a.side===s),allies=a=>actors.filter(b=>b.alive&&b.side===a.side&&!b.clone),foes=a=>actors.filter(b=>b.alive&&b.side!==a.side),clones=a=>actors.filter(b=>b.alive&&b.owner===a);
  const count=(o,k)=>o[k]=(o[k]||0)+1,coverA=k=>count(coverageA,k.slice(0,3)==="F19"?"F19":k),coverP=k=>count(coverageP,k);
  const receipt=(k,a)=>{if(a.side===0&&a.upgrade)count(receipts,k)};
  const get=i=>actors.find(a=>a.id===i),ready=(a,k)=>!(a.pass[k]>t),proc=(a,k,p,cd)=>{if(!ready(a,k)||r()>=p)return false;a.pass[k]=t+Q(cd);return true};
  function later(dt,e){let ti=t+Math.max(1,Q(dt));if(ti<T)queue[ti].push(e)}
  function shield(a,n,life,meta=null){if(a.shieldEnd<=t||n>=a.shield){a.shield=n;a.shieldEnd=t+Q(life);a.rescueMeta=meta;return true}return false}
  function kill(a){if(!a.alive)return;a.alive=false;a.hp=0;if(!a.clone){metrics.deaths[a.side]++;for(let c of clones(a))kill(c)}}
  function freeze(a,sec){if(a.boss||a.ccReady>t||r()>=.75){metrics.refractory++;return false}a.cc=t+Q(sec);a.ccReady=t+16;metrics.cc[1-a.side]++;if(a.pending&&a.pending.release>t){a.pending.cancel=true;a.pending=null}return true}
  function buff(a,k,n,life){if(a.embargo[k]>t){metrics.blockedBuff[a.side]++;return}a.buff={k,n,end:t+Q(life)}}
  function stolen(a){return a.stolen&&a.stolen.end>t?a.stolen:null}
  function inField(a){return fields.some(f=>f.owner.alive&&f.end>t&&(f.owner===a||a.owner===f.owner)&&dist(a,f.p)<=f.rad)}
  function speed(a){let b=a.buff&&a.buff.end>t&&a.buff.k==="as"?a.buff.n:0,s=stolen(a);return Math.max(a.clone&&a.new?.4:0,a.clone?0:a.st*.1,b,s?.k==="as"?s.n:0,inField(a)?.4:0)}
  function reach(a){return Math.max(a.clone?2.8:2.8,a.clone&&a.new?4:0,a.form>t||inField(a)?4:0,a.charge>t&&!a.clone&&a.new?4.5:0)}
  function nearest(a,limit=Infinity){return foes(a).filter(b=>b.mask<=t&&dist(a,b)<=limit).sort((b,c)=>dist(a,b)-dist(a,c)||b.id-c.id)[0]}
  function area(a,p,rad){return foes(a).filter(b=>dist(b,p)<=rad).sort((b,c)=>dist(b,p)-dist(c,p)||b.id-c.id).slice(0,cap)}
  function line(a,p,q,w){return foes(a).filter(b=>seg(b,p,q)<=w).sort((b,c)=>dist(b,p)-dist(c,p)||b.id-c.id).slice(0,cap)}
  function offerArmor(b,p,d){if(b.armorEnd<=t||p>=b.armor){b.armor=p;b.armorEnd=t+Q(d)}}
  function counter(a,b,G=0,evade=false){if(a.clone||a.synthetic||!b?.alive||a.free>t||a.cc>t||dist(a,b)>4.5||!proc(a,"22",.30,4))return false;coverP(22);later(.25,{type:"line",a:a.id,p:point(a),q:project(a,b,4.5),w:.7,raw:a.upgrade?R.counter(G,a.A,evade):220,others:100,priority:b.id,counter:a.upgrade});return true}
  function assist(a,b){let o=a.clone?a.owner:a;if(o.alive&&o.assist>0&&o.assistEnd>t&&o.assistReady<=t&&b.alive&&dist(o,b)<=3.5){o.assist--;o.assistReady=t+3;metrics.assists[o.side]++;later(.5,{type:"line",a:o.id,p:point(o),q:point(b),w:.5,raw:240,one:true})}}
  function p14(a,b,qual){let z=foes(a).filter(z=>z.id!==b.id&&dist(b,z)<=3.5).sort((u,v)=>dist(b,u)-dist(b,v)||u.id-v.id)[0];if(!qual||!z||!ready(a,"14"))return false;if(proc(a,"14",.3,4)){coverP(14);later(.5,{type:"chain",a:a.id,b:z.id,raw:140,link:0,seen:[b.id],waiver:a.upgrade})}return true}
  function damage(a,b,ratio,opt={}){
   if(!a?.alive||!b?.alive)return 0;let pre=b.hp;
   if(opt.basic&&!b.clone&&!b.synthetic&&proc(b,"9",.2,4)){coverP(9);b.moveBuff=t+6;if(b.upgrade)b.shadow=t+8;counter(b,a,0,true);return 0}
   let bBuff=b.buff&&b.buff.end>t?b.buff:null,st=stolen(b),D=b.D*(1-(b.armorEnd>t?b.armor:0))*(1+Math.max(bBuff?.k==="def"?bBuff.n:0,st?.k==="def"?st.n:0)),dr=Math.max(bBuff?.k==="dr"?bBuff.n:0,st?.k==="dr"?st.n:0);
   if(b.shieldEnd<=t){b.shield=0;b.rescueMeta=null}let d=ratio*a.A/100*2*a.A/(2*a.A+D)*(1-dr)*(opt.crit?1.5:1);
   if(!opt.periodic&&!b.clone&&!b.synthetic){
    let g=b.guardEnd>t?Math.min(b.guardCap,d*.6):0,w=b.wardEnd>t&&b.wards>0&&(d>=b.H*.06||d>=b.hp+b.shield)?Math.min(b.H*.12,d*.35):0;
    if(g>=w&&g>0){let G=R.marginal(d,g,w,b.hp,b.shield);b.guardCap-=g;d-=g;metrics.guards[b.side]++;if(G>=b.H*.05){if(b.guardStore)b.stored+=G;else b.opening=t+8}}
    else if(w>0){let G=R.marginal(d,w,g,b.hp,b.shield);b.wards--;d-=w;metrics.guards[b.side]++;if(G>=b.H*.06){b.opening=t+8;if(!counter(b,a,G,false)&&b.free<=t&&b.cc<=t)later(.25,{type:"hit",a:b.id,b:a.id,raw:90})}}
   }
   if(b.shieldEnd<=t)b.shield=0;
   let absorbed=Math.min(b.shield,d),meta=b.rescueMeta;b.shield-=absorbed;d-=absorbed;let depleted=absorbed>0&&b.shield<=1e-9&&meta;if(depleted)b.rescueMeta=null;let saveShield=false;
   if(!b.clone&&!b.synthetic&&b.new&&!opt.periodic&&d>=b.hp&&ready(b,"28")){
     let c=clones(b).filter(k=>dist(k,b)<=4).sort((u,v)=>u.expiry-v.expiry||u.id-v.id)[0],budget=b.H*(c?1:.5),residual=Math.max(0,d-budget);
     if(R.lethal(b.hp,d,budget,true,true).ok){if(c){kill(c);metrics.sac[b.side]++}else metrics.self[b.side]++;d=residual;b.pass["28"]=t+144;metrics.saves[b.side]++;coverP(28);saveShield=true}
   }
   let realD=Math.min(b.hp,Math.max(0,d));b.hp-=realD;metrics.damage[a.side]+=realD;if(a.clone)metrics.cloneDamage[a.side]+=realD;
   if(b.hp<=1e-7){kill(b);metrics.kills[a.side]++}
   else if(!b.clone&&!b.synthetic&&!b.new&&pre>=b.H*.3&&b.hp<b.H*.3&&ready(b,"28")){b.pass["28"]=t+72;shield(b,b.H*.12,2.5);coverP(28)}
   if(b.alive&&saveShield)shield(b,b.H*.20,2.5);
   if(b.alive&&depleted){let o=get(meta.owner);if(o?.alive&&o.upgrade){receipt("P18 deplete",o);let z=allies(o).filter(z=>z!==b&&z!==o&&z.hp<z.H*.35&&dist(b,z)<=3).sort((u,v)=>u.hp/u.H-v.hp/v.H||u.id-v.id)[0];if(z)later(.5,{type:"transfer",a:o.id,b:z.id,p:point(z),from:point(b),raw:meta.raw*.5})}}
   if(b.alive&&!b.clone&&pre>=b.H*.35&&b.hp<b.H*.35)for(let z of allies(b).filter(z=>z!==b&&!z.synthetic&&dist(z,b)<=4.5&&proc(z,"18",.25,8))){coverP(18);later(.5,{type:"rescue",a:z.id,b:b.id})}
   if(opt.cc&&b.alive)freeze(b,opt.cc);
   if(opt.armor&&b.alive&&r()<(opt.armorP??.75))offerArmor(b,opt.armor,opt.armorDur??3);
   return realD+absorbed
  }
  function normalHit(a,b,e){
   if(!b?.alive||a.cc>t||dist(a,b)>e.reach+.6||r()<.05)return;
   let crit=!a.clone&&!a.synthetic&&r()<clamp(.15+(a.full>t&&b.armorEnd>t?.08:0)+(e.charged?.60:0),0,1),raw=a.synthetic?100:a.clone?180*(e.emp?2:1):315+Math.max(e.form?90:0,e.charged?(a.new?240:40):0);
   let hit=damage(a,b,raw,{basic:true,crit});if(!hit)return;
   if(a.synthetic)return;
   if(a.clone){if(e.emp)metrics.cloneEmp[a.side]++;else if(a.new)a.cloneStage=Math.min(2,a.cloneStage+1);if(b.alive)later(.5,{type:"hit",a:a.id,b:b.id,raw:80,range:4.6});assist(a,b)}
   else{
    if(e.form){metrics.formHits[a.side]++;if(!b.alive&&a.form>t&&a.extend<2){a.form+=3;a.extend++}}
    if(e.charged&&a.new)metrics.judgments[a.side]++;
    if(b.alive)later(.5,{type:"secondary",a:a.id,b:b.id,p:point(b),raw:Math.max(e.form?270:140,e.charged&&a.new?220:0),track:e.charged&&a.new?1.5:1});
    if(b.alive&&proc(a,"2",.2,2)){coverP(2);offerArmor(b,b.armorEnd>t&&b.armor<.14?.14:.12,3)}
    if(!a.full&&a.stTarget===b.id){a.st=Math.min(4,a.st+1);a.stEnd=t+14;coverP(4);if(a.st===4)a.full=t+16}
    a.wave++;a.waveEnd=t+28;if(a.wave===5){a.wave=0;coverP(7);later(.25,{type:"line",a:a.id,p:point(a),q:project(a,b,4.5),w:1.1,raw:140})}
    if(!p14(a,b,!b.alive)){let others=foes(a).filter(z=>z!==b&&dist(z,b)<=3.5),mode=R.fork(others.map(z=>z.id),b.alive,a.upgrade);if(mode&&proc(a,"12",.3,3)){coverP(12);if(mode.kind==="return")later(.75,{type:"returnBlade",a:a.id,b:b.id,p:point(a),q:point(b),raw:85});else for(let z of others.slice(0,3))later(.5,{type:"hit",a:a.id,b:z.id,raw:85,range:7})}}
    if(clones(a).length<2&&proc(a,"24",.25,3)){coverP(24);let c=actor(a.side,a.b,clamp(a.x+.45,0,20),clamp(a.y+.45,0,12),false,false,a);c.next=t+2;c.free=t+2;metrics.cloneSpawn[a.side]++}
    if(crit&&b.alive&&b.buff&&b.buff.end>t&&proc(a,"26"+(a.new?"":b.id),a.new?.40:.30,a.new?6:5.5)){
      coverP(26);let k=b.buff.k;b.buff=null;metrics.dispels[a.side]++;
      if(a.new){a.stolen={k,n:k==="as"||k==="move"?.30:k==="def"?.25:.20,end:t+12};metrics.stolen[a.side]++;if(!(b.embargoCD[k]>t)){b.embargo[k]=t+10;b.embargoCD[k]=t+24}}
    }
    if(!e.charged&&!a.charge){if(a.new){a.marks=Math.min(6,a.marks+1+(crit?1:0));a.markEnd=t+40;if(a.marks===6){a.charge=t+32;a.marks=0;coverP(30)}}else if(r()<.18){a.charge=t+28;coverP(30)}}
    assist(a,b)
   }
   for(let f of fields)if(f.owner.alive&&f.owner.new&&f.mode==="charge"&&f.end>t&&(a===f.owner||a.owner===f.owner)&&dist(a,f.p)<=f.rad&&dist(b,f.p)<=f.rad&&f.ready<=t&&f.marks<6){f.marks++;f.ready=t+2;metrics.domainMarks[a.side]++}
  }
  function cast(a,k,b){
   let [cd,wind,occ,rg]=specs[k];if(k==="F27"&&a.short)occ=3.25;if(a.free>t){metrics.overlap++;return}a.cd[k]=t+Q(cd);a.free=t+Q(occ);a.occ="active";metrics.casts[a.side]++;coverA(k);let token={release:t+Q(wind),cancel:false};a.pending=token;let p=k==="F29"?{x:(a.x+b.x)/2,y:(a.y+b.y)/2}:point(b),o=point(a);later(wind,{type:"release",a:a.id,b:b.id,k,token,p,o});
   if(k!=="F03")for(let z of foes(a).filter(z=>!z.clone&&!z.synthetic&&z.free<=t&&z.cc<=t&&dist(z,a)<=4&&dist(z,b)<=3.5&&proc(z,"16",.25,5))){coverP(16);later(.25,{type:"interrupt",a:z.id,b:a.id,token})}
  }
  function release(a,b,e){
   if(e.token.cancel||a.pending!==e.token)return;a.pending=null;let k=e.k,p=e.p,o=point(a),id=a.id,areaLater=(dt,rad,raw,extra={})=>later(dt,{type:"area",a:id,p,rad,raw,...extra}),lineLater=(dt,start,end,w,raw,extra={})=>later(dt,{type:"line",a:id,p:start,q:end,w,raw,...extra});
   if(k==="F03"){if(!b?.alive)return;let end=project(a,b,Math.min(3,Math.max(0,dist(a,b)-1.6)));walk(a,end);for(let z of line(a,o,point(a),.55))damage(a,z,420);return}
   if(k==="F07"){a.form=t+Q(a.new?8:6);a.extend=0;return}
   if(k==="F05"){a.guardEnd=t+9;a.guardCap=a.H*.4;a.guardStore=a.upgrade;a.stored=0;if(a.upgrade){a.opening=0;later(3,{type:"tang",a:id,p:point(a),q:p})}return}
   if(k==="F13"){a.wards=2;a.wardEnd=t+20;return}
   if(k==="F19a"){a.assist=4;a.assistEnd=t+24;a.assistReady=t;return}
   if(k==="F29"){let mode=a.new?a.domain:"freeze",life=a.new?(mode==="extend"?6:5):3;fields.push({owner:a,p,rad:a.new?4:3.5,end:t+Q(life),mode,seen:new Set(),marks:0,ready:t});return}
   if(k==="F21"){prisons.push({owner:a,p,rad:2.5,end:t+12,inside:new Set(area(a,p,2.5).map(z=>z.id)),exit:new Set(),stop:new Set()});areaLater(.25,2.5,330);return}
   if(k==="F01"||k==="F06"||k==="E"){if(!b?.alive||dist(a,b)>specs[k][3])return;let opening=k==="F06"&&a.opening>t;if(opening)a.opening=0;let v=damage(a,b,k==="F01"?720:k==="F06"?720+(opening?270:0):800,{armor:k==="F01"?.16:0});if(v&&k==="F06"&&!b.boss&&b.pending&&b.pending.release>t){b.pending.cancel=true;b.pending=null}if(v&&!b.alive&&!a.synthetic)p14(a,b,true);return}
   if(k==="F08"){let q=project(o,p,5);lineLater(.5,o,q,.65,570,{others:360,priority:e.b});lineLater(2,q,o,.65,480);return}
   if(k==="F10"){let n={x:-(p.y-o.y),y:p.x-o.x},norm=Math.hypot(n.x,n.y)||1;let paths=[-1,-.5,0,.5,1].map(z=>({x:(o.x+p.x)/2+n.x/norm*z*1.4,y:(o.y+p.y)/2+n.y/norm*z*1.4}));later(.5,{type:"converge",a:id,p,o,paths});return}
   if(k==="F11"){areaLater(.25,2,900,{core:.9,outer:660,cc:.75,push:1.25});return}
   if(k==="F15"){[3.2,2.6,2,1.6].forEach((rad,j)=>areaLater(.25+.75*j,rad,[150,180,210,330][j],{periodic:true,slow:j===0?2.5:0}));return}
   if(k==="F19s"){for(let j=0;j<3;j++)later(.25+j*1.25,{type:"volley",a:id,p});return}
   if(k==="F19o"){orbits.push({owner:a,start:t,end:t+20,angle:Math.atan2(p.y-o.y,p.x-o.x),groups:Array.from({length:4},()=>new Set())});receipt("F19 orbit arm",a);return}
   if(k==="F20"){let q=project(o,p,7);if(a.upgrade&&a.split){lineLater(.25,o,q,.9,640,{priority:e.b,others:360,crit:.5,critArmor:.2,tearFirst:true});lineLater(1.5,o,q,.9,400,{priority:e.b,others:240,tearSecond:true})}else lineLater(.25,o,q,.9,1040,{priority:e.b,others:600,crit:.5,critArmor:.2});return}
   if(k==="F27"){let n=a.short?8:12;a.mask=t+n;for(let j=0;j<n;j++)later(.25+j*.25,{type:"hop",a:id,b:e.b,j});later(n*.25,{type:"finish",a:id,b:e.b,dir:{x:p.x-o.x,y:p.y-o.y}});return}
  }
  function walk(a,to){for(let f of prisons){if(!f.owner.alive||!f.owner.upgrade||f.owner.side===a.side||f.end<=t||f.stop.has(a.id)||f.stop.size>=cap)continue;let cross=R.boundary(a,to,f.p,f.rad);if(!cross)continue;f.stop.add(a.id);if(!a.boss&&a.ccReady<=t&&r()<.75){a.x=cross.x;a.y=cross.y;a.ccReady=t+16;receipt("F21 boundary",f.owner);return}}a.x=to.x;a.y=to.y}
  for(t=0;t<T;t++){
   if(!real(0).length||!real(1).length){metrics.finish=t/4;break}
   for(let a of actors)if(a.alive){if(a.expiry<=t||a.clone&&!a.owner.alive){kill(a);continue}if(a.shieldEnd<=t){a.shield=0;a.rescueMeta=null;}if(a.full&&a.full<=t){a.full=0;a.st=0;a.stEnd=0}if(!a.full&&a.stEnd<=t)a.st=0;if(a.waveEnd<=t)a.wave=0;if(a.charge<=t)a.charge=0;if(a.markEnd<=t)a.marks=0;if(a.free>t&&!a.clone){if(a.occ==="active")metrics.activeTicks[a.side]++;else metrics.basicTicks[a.side]++}}
   // Real occupancy and finite fields, expiry before next action.
   for(let f of orbits.filter(f=>f.owner.alive&&t>f.start&&t<=f.end)){let tick=t-f.start-1,rev=Math.floor(tick/5),seen=f.groups[rev],angle=f.angle+(tick%5)*2*Math.PI/5;if(!seen)continue;let zs=foes(f.owner).filter(z=>!seen.has(z.id)&&R.arcHit(f.owner,z,2.5,.45,angle,2*Math.PI/5)).sort((u,v)=>dist(f.owner,u)-dist(f.owner,v)||u.id-v.id);for(let z of zs){if(seen.size>=cap)break;seen.add(z.id);if(damage(f.owner,z,240))receipt("F19 orbit contact",f.owner)}}
   orbits=orbits.filter(f=>f.owner.alive&&f.end>t);
   for(let f of fields.filter(f=>f.owner.alive)){
    if(t>=f.end){for(let z of area(f.owner,f.p,f.rad))damage(f.owner,z,(95+(f.mode==="charge"?15*f.marks:0))*6,{periodic:true});metrics.domainCollapse[f.owner.side]++;continue}
    if(f.mode==="freeze")for(let z of foes(f.owner).filter(z=>dist(z,f.p)<=f.rad&&!f.seen.has(z.id))){if(f.seen.size>=cap)break;f.seen.add(z.id);freeze(z,2)}
    if(f.mode==="extend")for(let z of clones(f.owner).filter(z=>!z.extended&&dist(z,f.p)<=f.rad)){z.expiry+=12;z.extended=true;metrics.lifeExtend[f.owner.side]++}
   }
   fields=fields.filter(f=>f.owner.alive&&f.end>t);
   for(let f of prisons.filter(f=>f.owner.alive)){
    if(f.end<=t){for(let z of area(f.owner,f.p,f.rad))damage(f.owner,z,510);continue}
    for(let z of foes(f.owner)){let inside=dist(z,f.p)<=f.rad;if(inside)f.inside.add(z.id);else if(f.inside.has(z.id)&&!f.exit.has(z.id)){f.exit.add(z.id);damage(f.owner,z,210);if(!f.owner.upgrade&&z.alive&&!z.boss&&r()<.75){let q=project(z,f.p,Math.min(.75,dist(z,f.p)));z.x=q.x;z.y=q.y}}}
   }
   prisons=prisons.filter(f=>f.owner.alive&&f.end>t);
   for(let e of queue[t]){
    let a=get(e.a),b=get(e.b);if(!a?.alive){metrics.lateSource++;continue}
    if(e.type==="release")release(a,b,e);
    else if(e.type==="basic")normalHit(a,b,e);
    else if(e.type==="secondary"){if(b?.alive&&dist(b,e.p)<=e.track)damage(a,b,e.raw)}
    else if(e.type==="hit"){if(b?.alive&&(!e.range||dist(a,b)<=e.range))damage(a,b,e.raw)}
    else if(e.type==="rescue"){if(b?.alive&&dist(a,b)<=5)shield(b,120,3,a.upgrade?{owner:a.id,raw:120}:null)}
    else if(e.type==="transfer"){if(b?.alive&&dist(b,e.p)<=1&&dist(e.from,b)<=6&&shield(b,e.raw,2))receipt("P18 transfer",a)}
    else if(e.type==="returnBlade"){if(b?.alive&&seg(b,e.p,e.q)<=.55&&damage(a,b,e.raw))receipt("P12 return",a)}
    else if(e.type==="shadowStep"){if(a.cc<=t&&a.occ==="basic"&&a.free>t){let p0=point(a);walk(a,e.q);if(dist(p0,a)>1e-8)receipt("P09 step",a)}}
    else if(e.type==="tang"){let raw=R.sweep(a.stored,a.A);a.stored=0;a.guardStore=false;if(raw>0&&a.free<=t&&a.cc<=t){let z=line(a,point(a),project(a,{x:a.x+e.q.x-e.p.x,y:a.y+e.q.y-e.p.y},3.2),.9);let applied=false;for(let b of z)if(damage(a,b,raw)>0)applied=true;if(applied)receipt("F05 stored sweep",a)}}
    
    else if(e.type==="interrupt"){if(b?.alive&&a.free<=t&&a.cc<=t&&dist(a,b)<=4){let v=damage(a,b,90);if(v&&b.alive&&!b.boss&&b.pending===e.token&&e.token.release>t){e.token.cancel=true;b.pending=null;if(a.upgrade){for(let z of area(a,b,1.25).filter(z=>z!==b).slice(0,cap-1))if(damage(a,z,60))receipt("P16 splash",a);receipt("P16 true interrupt",a)}}}}
    else if(e.type==="chain"){if(b?.alive){let h=b.hp;damage(a,b,e.raw);let q=R.chain(h-b.hp,!b.alive,e.waiver,e.link);if(q.advance){let z=foes(a).filter(z=>z!==b&&!e.seen.includes(z.id)&&dist(b,z)<=(e.link===1?4:3.5))[0];if(z){if(b.alive)receipt("P14 waiver",a);later(.5,{type:"chain",a:a.id,b:z.id,raw:[140,110,80][e.link+1],link:e.link+1,seen:[...e.seen,b.id],waiver:q.waiver})}}}}
    else if(e.type==="line"){let zs=line(a,e.p,e.q,e.w);if(e.one)zs=zs.slice(0,1);for(let z of zs){let pr=z.id===e.priority,c=pr&&e.crit&&r()<e.crit;let v=damage(a,z,pr||!e.others?e.raw:e.others,{crit:c,armor:c?e.critArmor:0});if(v&&e.tearSecond)receipt("F20 second cut",a);if(v&&pr&&e.counter){receipt("P22 empowered counter",a);if(z.alive&&!z.boss&&z.ccReady<=t&&r()<.75){z.disarm=t+3;z.ccReady=t+16;receipt("P22 disarm",a)}}}}
    else if(e.type==="area"){for(let z of area(a,e.p,e.rad)){let core=e.core&&dist(z,e.p)<=e.core;damage(a,z,e.core&&!core?e.outer:e.raw,{periodic:e.periodic,cc:core?e.cc:0});if(z.alive&&!core&&e.push&&!z.boss&&r()<.75){let p=project(e.p,z,dist(e.p,z)+e.push);z.x=p.x;z.y=p.y}if(e.slow)z.slow=t+Q(e.slow)}}
    else if(e.type==="converge"){let zs=foes(a).filter(z=>e.paths.some(m=>seg(z,e.o,m)<=.55||seg(z,m,e.p)<=.55)).slice(0,cap);for(let z of zs)damage(a,z,440);later(.25,{type:"area",a:a.id,p:e.p,rad:1.25,raw:760})}
    else if(e.type==="volley"){for(let [dx,dy] of [[2.2,0],[-2.2,0],[0,2.2],[0,-2.2]]){let p={x:e.p.x+dx,y:e.p.y+dy},z=foes(a).filter(z=>dist(p,z)<=4.5).sort((b,c)=>dist(p,b)-dist(p,c))[0];if(z)later(.5,{type:"line",a:a.id,p,q:point(z),w:.5,raw:84,one:true})}}
    else if(e.type==="hop"){if(a.cc>t){receipt("F27 hard CC blocked hop",a);continue}let z=b?.alive&&dist(a,b)<=(e.j?3:6)?b:nearest(a,e.j?3:6);if(z){let start=point(a),p=project(z,a,Math.min(1,dist(z,a)));if(a.upgrade&&e.j%2===1){let cross=R.crossHop(start,z,3);if(cross){p=cross;receipt("F27 crossed target",a)}}a.x=p.x;a.y=p.y;if(a.upgrade&&e.j%2===1){let swept=dist(start,p)>1e-8?line(a,start,p,.7):[],terminal=dist(a,z)<=1.25?[z]:[],union=[...terminal,...swept.filter(q=>!terminal.includes(q))].slice(0,cap);for(let q of union)if(damage(a,q,80)){receipt("F27 union contact",a);if(q!==z)receipt("F27 swept collateral",a)}}else damage(a,z,e.j?80:88)}}
    else if(e.type==="finish"){if(a.cc>t){a.mask=0;receipt("F27 hard CC blocked finish",a);continue}let zs=a.short?line(a,point(a),project(a,{x:a.x+e.dir.x,y:a.y+e.dir.y},5),.7):area(a,a,2);for(let z of zs)if(damage(a,z,z===b?800:480)&&a.short)receipt("F27 short line finish",a);a.mask=0}
   }
   let living=actors.filter(a=>a.alive);metrics.peakClones=Math.max(metrics.peakClones,living.filter(a=>a.clone).length);metrics.maxQueue=Math.max(metrics.maxQueue,queue[t].length);if(living.some(a=>!a.clone&&clones(a).length>2))metrics.capFail++;
   for(let a of living){if(!a.alive)continue;if(!a.clone&&t%(fixture==="buffstress"?8:40)===a.id%4){let k=["as","def","dr","move"][Math.floor(t/40+a.id)%4];buff(a,k,.2,5)}
    if(a.cc>t||a.free>t)continue;let b=nearest(a);if(!b)continue;
    let reachNow=reach(a),d=dist(a,b),shadowReady=a.upgrade&&!a.clone&&a.shadow>t&&d<=reachNow+.75;
    if(!a.clone&&!a.synthetic&&a.stTarget!==b.id){a.st=0;a.full=0;a.stTarget=b.id;a.stEnd=0}
    let list=a.synthetic?["E"]:a.clone?[]:builds[a.b].map(k=>a.orbit&&k==="F19s"?"F19o":k),chosen=null;
    if(!a.synthetic&&!a.clone&&d>reachNow+.4&&d<=4.5&&!(a.cd.F03>t))chosen="F03";
    if(!chosen)for(let k of list){
     if(a.cd[k]>t||d>specs[k][3])continue;if(k==="F19o"&&Math.abs(d-2.5)/2.1>3.75)continue;
     if(k==="F05"&&!(a.hp<a.H*.8||b.pending))continue;if(k==="F06"&&!b.pending&&a.opening<=t)continue;if(k==="F13"&&a.hp>a.H*.85&&!b.pending)continue;
     if(k==="F07"&&a.form>t)continue;
     if(a.smart&&k==="F29"&&a.domain==="charge"&&(d>reachNow+.25||(a.form<=t&&clones(a).length===0)))continue;
     if(a.smart&&k==="F29"&&a.domain==="extend"&&!clones(a).some(c=>dist(c,a)<=4&&c.expiry>t+4))continue;
     if(a.smart&&fields.some(f=>f.owner===a&&f.mode==="charge"&&f.end>t&&dist(a,f.p)<=f.rad)&&["F19a","F01","F20"].includes(k))continue;
     if(a.form>t&&["F01","F20","F08","F10","F15"].includes(k))continue;
     chosen=k;break
    }
    if(chosen){cast(a,chosen,b);continue}
    if(orbits.some(f=>f.owner===a&&f.end>t)&&d>.01&&Math.abs(d-2.5)>.32){let mv=Math.min(Math.abs(d-2.5),2.1*(a.slow>t?.8:1)/4),q=project(a,b,d>2.5?mv:-mv);walk(a,q);metrics.moveTicks[a.side]++;receipt("F19 orbit reposition",a);continue}
    if(d>reachNow&&!shadowReady){let st=stolen(a),mv=Math.max(a.moveBuff>t?.2:0,inField(a)?.5:0,st?.k==="move"?st.n:0,a.buff?.end>t&&a.buff.k==="move"?a.buff.n:0);let step=Math.min(d-reachNow,2.1*(1+mv)*(a.slow>t?.8:1)/4);let p=project(a,b,step);walk(a,p);if(!a.clone)metrics.moveTicks[a.side]++;continue}
    if(a.next>t||a.disarm>t)continue;
    let ch=!a.clone&&a.charge>t,emp=a.clone&&a.new&&a.cloneStage>=2;if(ch)a.charge=0;if(emp)a.cloneStage=0;if(shadowReady){a.shadow=0;let q=project(a,b,Math.min(.75,Math.max(0,d-reachNow+.25)));later(.25,{type:"shadowStep",a:a.id,q})}
    a.free=t+4;a.occ="basic";a.next=t+Q(Math.max(1.125,1.75/(1+speed(a))));if(!a.clone)metrics.roots[a.side]++;
    later(.5,{type:"basic",a:a.id,b:b.id,charged:ch,emp,form:a.form>t,reach:reachNow});
   }
  }
  metrics.survive=[real(0).length,real(1).length];metrics.hp=[real(0).reduce((s,a)=>s+a.hp,0),real(1).reduce((s,a)=>s+a.hp,0)];metrics.coverageA=coverageA;metrics.coverageP=coverageP;metrics.receipts=receipts;metrics.winner=metrics.survive[0]&&!metrics.survive[1]?0:metrics.survive[1]&&!metrics.survive[0]?1:-1;return metrics
 }
 const configs=[...["duel","3v3","6v6","pack","boss","buffstress"].flatMap(f=>[{f,v:"v2",d:"charge"},{f,v:"v3",d:"charge"}]),...["6v6","boss"].flatMap(f=>[{f,v:"v3",d:"freeze"},{f,v:"v3",d:"extend"},{f,v:"v3short",d:"charge"},{f,v:"v3orbit",d:"charge"},{f,v:"v3direct",d:"charge"}]),{f:"30stress",v:"v3",d:"extend"}];
 let rows=[],ca={},cp={},receipts={},bad={overlap:0,capFail:0};for(let c of configs){let n=c.f==="30stress"?4:N,acc={},w=[0,0,0],peaks=0,queue=0,rr={};for(let i=0;i<n;i++){let a=one(c.f,c.v,c.d,0x719bca33+7919*i,!!(i%2));for(let [k,v] of Object.entries(a.receipts)){receipts[k]=(receipts[k]||0)+v;rr[k]=(rr[k]||0)+v;}for(let [k,v] of Object.entries(a.coverageA))ca[k]=(ca[k]||0)+v;for(let [k,v] of Object.entries(a.coverageP))cp[k]=(cp[k]||0)+v;bad.overlap+=a.overlap;bad.capFail+=a.capFail;w[a.winner<0?2:a.winner]++;peaks=Math.max(peaks,a.peakClones);queue=Math.max(queue,a.maxQueue);for(let k of ["damage","cloneDamage","roots","formHits","casts","activeTicks","basicTicks","moveTicks","saves","sac","self","dispels","stolen","blockedBuff","judgments","domainCollapse","domainMarks","lifeExtend","assists","cloneSpawn","cloneEmp","survive","hp"]){for(let s of [0,1])acc[k+s]=(acc[k+s]||0)+a[k][s]/n}acc.finish=(acc.finish||0)+a.finish/n}rows.push({f:c.f,v:c.v,d:c.d,n,w,peakClones:peaks,queue,receiptCounts:rr,...Object.fromEntries(Object.entries(acc).map(([k,v])=>[k,+v.toFixed(2)]))})}
 return {rows,receipts,coverageA:ca,coverageP:cp,missingA:allA.filter(k=>!ca[k]),missingP:allP.filter(k=>!cp[k]),bad,schedules:rows.reduce((s,r)=>s+r.n,0)}
}
console.log(JSON.stringify(runLab(),null,2));
```

## Final executed results

```json
{
  "rows": [
    {
      "f": "duel",
      "v": "v2",
      "d": "charge",
      "n": 24,
      "w": [
        10,
        14,
        0
      ],
      "peakClones": 3,
      "queue": 5,
      "receiptCounts": {},
      "damage0": 5889.45,
      "damage1": 5875.01,
      "cloneDamage0": 233.95,
      "cloneDamage1": 309.21,
      "roots0": 11.12,
      "roots1": 11.54,
      "formHits0": 4.08,
      "formHits1": 4.04,
      "casts0": 7.38,
      "casts1": 7.5,
      "activeTicks0": 36.42,
      "activeTicks1": 36.75,
      "basicTicks0": 32.79,
      "basicTicks1": 34.13,
      "moveTicks0": 10,
      "moveTicks1": 9,
      "saves0": 0.71,
      "saves1": 0.58,
      "sac0": 0.29,
      "sac1": 0.29,
      "self0": 0.42,
      "self1": 0.29,
      "dispels0": 0.42,
      "dispels1": 0.46,
      "stolen0": 0.42,
      "stolen1": 0.46,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 0.71,
      "judgments1": 0.96,
      "domainCollapse0": 1,
      "domainCollapse1": 1,
      "domainMarks0": 3.04,
      "domainMarks1": 3.08,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 0.83,
      "assists1": 0.83,
      "cloneSpawn0": 1.62,
      "cloneSpawn1": 2.25,
      "cloneEmp0": 0.96,
      "cloneEmp1": 1.21,
      "survive0": 0.42,
      "survive1": 0.58,
      "hp0": 449.71,
      "hp1": 883.18,
      "finish": 28.08
    },
    {
      "f": "duel",
      "v": "v3",
      "d": "charge",
      "n": 24,
      "w": [
        11,
        13,
        0
      ],
      "peakClones": 4,
      "queue": 6,
      "receiptCounts": {
        "F20 second cut": 24,
        "P12 return": 20,
        "P22 empowered counter": 2,
        "P22 disarm": 2,
        "P16 true interrupt": 1
      },
      "damage0": 5906.86,
      "damage1": 5841.49,
      "cloneDamage0": 199.03,
      "cloneDamage1": 291.7,
      "roots0": 10.71,
      "roots1": 11.04,
      "formHits0": 4.25,
      "formHits1": 4.13,
      "casts0": 7.29,
      "casts1": 7.46,
      "activeTicks0": 35.92,
      "activeTicks1": 36.33,
      "basicTicks0": 31.67,
      "basicTicks1": 32.67,
      "moveTicks0": 10,
      "moveTicks1": 9,
      "saves0": 0.67,
      "saves1": 0.62,
      "sac0": 0.29,
      "sac1": 0.33,
      "self0": 0.38,
      "self1": 0.29,
      "dispels0": 0.38,
      "dispels1": 0.33,
      "stolen0": 0.38,
      "stolen1": 0.33,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 0.71,
      "judgments1": 0.87,
      "domainCollapse0": 1,
      "domainCollapse1": 1,
      "domainMarks0": 2.96,
      "domainMarks1": 3.25,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 0.83,
      "assists1": 0.83,
      "cloneSpawn0": 1.75,
      "cloneSpawn1": 2.17,
      "cloneEmp0": 0.71,
      "cloneEmp1": 1.17,
      "survive0": 0.46,
      "survive1": 0.54,
      "hp0": 402.12,
      "hp1": 666.72,
      "finish": 27.27
    },
    {
      "f": "3v3",
      "v": "v2",
      "d": "charge",
      "n": 24,
      "w": [
        7,
        17,
        0
      ],
      "peakClones": 8,
      "queue": 10,
      "receiptCounts": {},
      "damage0": 16324.98,
      "damage1": 17133.55,
      "cloneDamage0": 595.71,
      "cloneDamage1": 684.41,
      "roots0": 26.54,
      "roots1": 26.92,
      "formHits0": 4.08,
      "formHits1": 4.63,
      "casts0": 24.12,
      "casts1": 27.29,
      "activeTicks0": 157.92,
      "activeTicks1": 170.08,
      "basicTicks0": 78.79,
      "basicTicks1": 79.71,
      "moveTicks0": 27.25,
      "moveTicks1": 26.37,
      "saves0": 2.25,
      "saves1": 1.62,
      "sac0": 0.67,
      "sac1": 0.58,
      "self0": 1.58,
      "self1": 1.04,
      "dispels0": 0.46,
      "dispels1": 0.62,
      "stolen0": 0.46,
      "stolen1": 0.62,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 1.58,
      "judgments1": 1.25,
      "domainCollapse0": 1,
      "domainCollapse1": 1,
      "domainMarks0": 2.46,
      "domainMarks1": 2.54,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 0.71,
      "assists1": 0.92,
      "cloneSpawn0": 4.08,
      "cloneSpawn1": 4.42,
      "cloneEmp0": 3.21,
      "cloneEmp1": 3.5,
      "survive0": 0.5,
      "survive1": 1.58,
      "hp0": 423.85,
      "hp1": 1756.85,
      "finish": 34.69
    },
    {
      "f": "3v3",
      "v": "v3",
      "d": "charge",
      "n": 24,
      "w": [
        6,
        18,
        0
      ],
      "peakClones": 7,
      "queue": 14,
      "receiptCounts": {
        "F20 second cut": 24,
        "F27 crossed target": 144,
        "F27 union contact": 144,
        "P22 empowered counter": 8,
        "P22 disarm": 4,
        "P18 deplete": 13,
        "P14 waiver": 6,
        "P12 return": 34,
        "P16 splash": 6,
        "P16 true interrupt": 6,
        "P09 step": 1
      },
      "damage0": 16641.21,
      "damage1": 17470.1,
      "cloneDamage0": 680.04,
      "cloneDamage1": 600.29,
      "roots0": 27.17,
      "roots1": 28.87,
      "formHits0": 4.17,
      "formHits1": 4.79,
      "casts0": 25.33,
      "casts1": 27.83,
      "activeTicks0": 167.54,
      "activeTicks1": 172.71,
      "basicTicks0": 80.58,
      "basicTicks1": 85.67,
      "moveTicks0": 27.08,
      "moveTicks1": 26.04,
      "saves0": 2.54,
      "saves1": 1.92,
      "sac0": 0.92,
      "sac1": 0.54,
      "self0": 1.62,
      "self1": 1.38,
      "dispels0": 0.71,
      "dispels1": 0.79,
      "stolen0": 0.71,
      "stolen1": 0.79,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 1.87,
      "judgments1": 1.67,
      "domainCollapse0": 1,
      "domainCollapse1": 1,
      "domainMarks0": 2.63,
      "domainMarks1": 2.92,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 0.83,
      "assists1": 0.92,
      "cloneSpawn0": 4.92,
      "cloneSpawn1": 4.38,
      "cloneEmp0": 3.87,
      "cloneEmp1": 3,
      "survive0": 0.46,
      "survive1": 1.38,
      "hp0": 335.95,
      "hp1": 1485.49,
      "finish": 36.72
    },
    {
      "f": "6v6",
      "v": "v2",
      "d": "charge",
      "n": 24,
      "w": [
        11,
        13,
        0
      ],
      "peakClones": 14,
      "queue": 17,
      "receiptCounts": {},
      "damage0": 33635.35,
      "damage1": 34457.94,
      "cloneDamage0": 916.37,
      "cloneDamage1": 1233.19,
      "roots0": 50.88,
      "roots1": 53.79,
      "formHits0": 8.04,
      "formHits1": 8.04,
      "casts0": 54.67,
      "casts1": 52.58,
      "activeTicks0": 347,
      "activeTicks1": 329.79,
      "basicTicks0": 150.21,
      "basicTicks1": 159.42,
      "moveTicks0": 55.75,
      "moveTicks1": 52.75,
      "saves0": 4.5,
      "saves1": 4.04,
      "sac0": 1.54,
      "sac1": 1.29,
      "self0": 2.96,
      "self1": 2.75,
      "dispels0": 0.96,
      "dispels1": 1.29,
      "stolen0": 0.96,
      "stolen1": 1.29,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 2.38,
      "judgments1": 3.62,
      "domainCollapse0": 2,
      "domainCollapse1": 2,
      "domainMarks0": 5.38,
      "domainMarks1": 5.96,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 1.25,
      "assists1": 1.5,
      "cloneSpawn0": 8.08,
      "cloneSpawn1": 8.63,
      "cloneEmp0": 4.75,
      "cloneEmp1": 6.21,
      "survive0": 1.33,
      "survive1": 1.83,
      "hp0": 1184.02,
      "hp1": 1660.35,
      "finish": 38.17
    },
    {
      "f": "6v6",
      "v": "v3",
      "d": "charge",
      "n": 24,
      "w": [
        13,
        11,
        0
      ],
      "peakClones": 12,
      "queue": 17,
      "receiptCounts": {
        "F20 second cut": 24,
        "F27 crossed target": 288,
        "F27 union contact": 288,
        "P18 deplete": 45,
        "P12 return": 27,
        "P18 transfer": 13,
        "P16 splash": 31,
        "P16 true interrupt": 30,
        "P09 step": 4,
        "P22 empowered counter": 12,
        "P22 disarm": 9,
        "P14 waiver": 5,
        "F05 stored sweep": 8
      },
      "damage0": 33717.03,
      "damage1": 33262.67,
      "cloneDamage0": 1012.68,
      "cloneDamage1": 1213.82,
      "roots0": 51.04,
      "roots1": 52.54,
      "formHits0": 8.29,
      "formHits1": 8.38,
      "casts0": 53.04,
      "casts1": 52.46,
      "activeTicks0": 340.67,
      "activeTicks1": 331.38,
      "basicTicks0": 150.96,
      "basicTicks1": 156,
      "moveTicks0": 57.38,
      "moveTicks1": 55.38,
      "saves0": 4.17,
      "saves1": 4.08,
      "sac0": 1.38,
      "sac1": 1.25,
      "self0": 2.79,
      "self1": 2.83,
      "dispels0": 1.33,
      "dispels1": 1.08,
      "stolen0": 1.33,
      "stolen1": 1.08,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 2.67,
      "judgments1": 2.5,
      "domainCollapse0": 2,
      "domainCollapse1": 2,
      "domainMarks0": 5.92,
      "domainMarks1": 5.79,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 1.5,
      "assists1": 1.33,
      "cloneSpawn0": 8.13,
      "cloneSpawn1": 8.71,
      "cloneEmp0": 5.08,
      "cloneEmp1": 6.5,
      "survive0": 1.54,
      "survive1": 1.38,
      "hp0": 2156.72,
      "hp1": 1496.42,
      "finish": 37.79
    },
    {
      "f": "pack",
      "v": "v2",
      "d": "charge",
      "n": 24,
      "w": [
        24,
        0,
        0
      ],
      "peakClones": 8,
      "queue": 20,
      "receiptCounts": {},
      "damage0": 45000,
      "damage1": 12421.68,
      "cloneDamage0": 1556.6,
      "cloneDamage1": 0,
      "roots0": 37.83,
      "roots1": 101.25,
      "formHits0": 8.46,
      "formHits1": 0,
      "casts0": 39.92,
      "casts1": 41.12,
      "activeTicks0": 246.96,
      "activeTicks1": 237.75,
      "basicTicks0": 112.25,
      "basicTicks1": 294.71,
      "moveTicks0": 78.75,
      "moveTicks1": 303.71,
      "saves0": 1,
      "saves1": 0,
      "sac0": 0,
      "sac1": 0,
      "self0": 1,
      "self1": 0,
      "dispels0": 0.87,
      "dispels1": 0,
      "stolen0": 0.87,
      "stolen1": 0,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 2.83,
      "judgments1": 0,
      "domainCollapse0": 2,
      "domainCollapse1": 0,
      "domainMarks0": 6.54,
      "domainMarks1": 0,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 3.37,
      "assists1": 0,
      "cloneSpawn0": 6.79,
      "cloneSpawn1": 0,
      "cloneEmp0": 6.21,
      "cloneEmp1": 0,
      "survive0": 5,
      "survive1": 0,
      "hp0": 18277.62,
      "hp1": 0,
      "finish": 26.13
    },
    {
      "f": "pack",
      "v": "v3",
      "d": "charge",
      "n": 24,
      "w": [
        24,
        0,
        0
      ],
      "peakClones": 7,
      "queue": 19,
      "receiptCounts": {
        "F20 second cut": 96,
        "F21 boundary": 109,
        "F27 crossed target": 288,
        "F27 union contact": 864,
        "F27 swept collateral": 576,
        "P16 splash": 56,
        "P16 true interrupt": 31,
        "P09 step": 11,
        "P22 empowered counter": 7,
        "P12 return": 5,
        "P22 disarm": 4,
        "P14 waiver": 30,
        "P18 deplete": 1
      },
      "damage0": 45000,
      "damage1": 12245.37,
      "cloneDamage0": 1351.3,
      "cloneDamage1": 0,
      "roots0": 36.79,
      "roots1": 86.71,
      "formHits0": 8.71,
      "formHits1": 0,
      "casts0": 37.87,
      "casts1": 39.79,
      "activeTicks0": 238.71,
      "activeTicks1": 228.92,
      "basicTicks0": 108.29,
      "basicTicks1": 250.21,
      "moveTicks0": 84.13,
      "moveTicks1": 359.13,
      "saves0": 1,
      "saves1": 0,
      "sac0": 0,
      "sac1": 0,
      "self0": 1,
      "self1": 0,
      "dispels0": 0.71,
      "dispels1": 0,
      "stolen0": 0.71,
      "stolen1": 0,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 2.5,
      "judgments1": 0,
      "domainCollapse0": 2,
      "domainCollapse1": 0,
      "domainMarks0": 6.46,
      "domainMarks1": 0,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 3.42,
      "assists1": 0,
      "cloneSpawn0": 6.5,
      "cloneSpawn1": 0,
      "cloneEmp0": 5.17,
      "cloneEmp1": 0,
      "survive0": 5,
      "survive1": 0,
      "hp0": 18578.78,
      "hp1": 0,
      "finish": 24.99
    },
    {
      "f": "boss",
      "v": "v2",
      "d": "charge",
      "n": 24,
      "w": [
        24,
        0,
        0
      ],
      "peakClones": 11,
      "queue": 13,
      "receiptCounts": {},
      "damage0": 65000,
      "damage1": 5127.62,
      "cloneDamage0": 5190.86,
      "cloneDamage1": 0,
      "roots0": 104.25,
      "roots1": 23.08,
      "formHits0": 18.71,
      "formHits1": 0,
      "casts0": 76.25,
      "casts1": 6.17,
      "activeTicks0": 486.67,
      "activeTicks1": 36.71,
      "basicTicks0": 310.75,
      "basicTicks1": 68.88,
      "moveTicks0": 56,
      "moveTicks1": 10,
      "saves0": 0.04,
      "saves1": 0,
      "sac0": 0,
      "sac1": 0,
      "self0": 0.04,
      "self1": 0,
      "dispels0": 2.38,
      "dispels1": 0,
      "stolen0": 2.38,
      "stolen1": 0,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 12.58,
      "judgments1": 0,
      "domainCollapse0": 2,
      "domainCollapse1": 0,
      "domainMarks0": 6.83,
      "domainMarks1": 0,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 9.58,
      "assists1": 0,
      "cloneSpawn0": 20.88,
      "cloneSpawn1": 0,
      "cloneEmp0": 30,
      "cloneEmp1": 0,
      "survive0": 6,
      "survive1": 0,
      "hp0": 25978.96,
      "hp1": 0,
      "finish": 49.2
    },
    {
      "f": "boss",
      "v": "v3",
      "d": "charge",
      "n": 24,
      "w": [
        24,
        0,
        0
      ],
      "peakClones": 10,
      "queue": 15,
      "receiptCounts": {
        "F20 second cut": 88,
        "F27 crossed target": 519,
        "F27 union contact": 519,
        "P12 return": 537,
        "F05 stored sweep": 26,
        "P22 empowered counter": 6,
        "P18 deplete": 2
      },
      "damage0": 65000,
      "damage1": 5065.64,
      "cloneDamage0": 4920.84,
      "cloneDamage1": 0,
      "roots0": 102.92,
      "roots1": 22.67,
      "formHits0": 18.29,
      "formHits1": 0,
      "casts0": 75.58,
      "casts1": 6.13,
      "activeTicks0": 480.88,
      "activeTicks1": 36.54,
      "basicTicks0": 306.54,
      "basicTicks1": 67.58,
      "moveTicks0": 56,
      "moveTicks1": 10,
      "saves0": 0.04,
      "saves1": 0,
      "sac0": 0,
      "sac1": 0,
      "self0": 0.04,
      "self1": 0,
      "dispels0": 2.71,
      "dispels1": 0,
      "stolen0": 2.71,
      "stolen1": 0,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 12.25,
      "judgments1": 0,
      "domainCollapse0": 2,
      "domainCollapse1": 0,
      "domainMarks0": 6.67,
      "domainMarks1": 0,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 9.71,
      "assists1": 0,
      "cloneSpawn0": 19.13,
      "cloneSpawn1": 0,
      "cloneEmp0": 28.96,
      "cloneEmp1": 0,
      "survive0": 6,
      "survive1": 0,
      "hp0": 25727.41,
      "hp1": 0,
      "finish": 48.55
    },
    {
      "f": "buffstress",
      "v": "v2",
      "d": "charge",
      "n": 24,
      "w": [
        12,
        12,
        0
      ],
      "peakClones": 14,
      "queue": 17,
      "receiptCounts": {},
      "damage0": 34574.22,
      "damage1": 33373.61,
      "cloneDamage0": 986.67,
      "cloneDamage1": 1137.03,
      "roots0": 52.38,
      "roots1": 55.92,
      "formHits0": 8.17,
      "formHits1": 8.46,
      "casts0": 54.62,
      "casts1": 53.71,
      "activeTicks0": 349.38,
      "activeTicks1": 339.92,
      "basicTicks0": 155.33,
      "basicTicks1": 165.71,
      "moveTicks0": 57.29,
      "moveTicks1": 53.04,
      "saves0": 4.33,
      "saves1": 4.13,
      "sac0": 1.17,
      "sac1": 1.29,
      "self0": 3.17,
      "self1": 2.83,
      "dispels0": 2,
      "dispels1": 2.42,
      "stolen0": 2,
      "stolen1": 2.42,
      "blockedBuff0": 2.04,
      "blockedBuff1": 1.83,
      "judgments0": 2.46,
      "judgments1": 3.25,
      "domainCollapse0": 2,
      "domainCollapse1": 2,
      "domainMarks0": 5.42,
      "domainMarks1": 6.13,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 1.29,
      "assists1": 1.46,
      "cloneSpawn0": 8.04,
      "cloneSpawn1": 8.71,
      "cloneEmp0": 5.42,
      "cloneEmp1": 5.58,
      "survive0": 1.29,
      "survive1": 1.67,
      "hp0": 1476.53,
      "hp1": 1488.12,
      "finish": 39.52
    },
    {
      "f": "buffstress",
      "v": "v3",
      "d": "charge",
      "n": 24,
      "w": [
        11,
        13,
        0
      ],
      "peakClones": 12,
      "queue": 17,
      "receiptCounts": {
        "F20 second cut": 24,
        "F27 crossed target": 306,
        "F27 union contact": 307,
        "P12 return": 47,
        "P18 deplete": 54,
        "P18 transfer": 14,
        "P22 empowered counter": 12,
        "P22 disarm": 6,
        "P16 splash": 15,
        "P16 true interrupt": 24,
        "F05 stored sweep": 7,
        "P14 waiver": 12,
        "P09 step": 2,
        "F27 swept collateral": 2
      },
      "damage0": 34666.96,
      "damage1": 33662.07,
      "cloneDamage0": 1061.58,
      "cloneDamage1": 1247.97,
      "roots0": 52.75,
      "roots1": 55.33,
      "formHits0": 8.29,
      "formHits1": 8.17,
      "casts0": 54.83,
      "casts1": 53.79,
      "activeTicks0": 352.54,
      "activeTicks1": 340.17,
      "basicTicks0": 156.17,
      "basicTicks1": 164.38,
      "moveTicks0": 59.21,
      "moveTicks1": 54.79,
      "saves0": 4.33,
      "saves1": 4.33,
      "sac0": 1.88,
      "sac1": 1.13,
      "self0": 2.46,
      "self1": 3.21,
      "dispels0": 2.5,
      "dispels1": 2.38,
      "stolen0": 2.5,
      "stolen1": 2.38,
      "blockedBuff0": 1.96,
      "blockedBuff1": 2.38,
      "judgments0": 3.25,
      "judgments1": 3.46,
      "domainCollapse0": 2,
      "domainCollapse1": 2,
      "domainMarks0": 5.83,
      "domainMarks1": 5.46,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 1.58,
      "assists1": 1.29,
      "cloneSpawn0": 8.83,
      "cloneSpawn1": 8.92,
      "cloneEmp0": 5.79,
      "cloneEmp1": 6.13,
      "survive0": 1.46,
      "survive1": 1.46,
      "hp0": 1683.22,
      "hp1": 1077.02,
      "finish": 39.94
    },
    {
      "f": "6v6",
      "v": "v3",
      "d": "freeze",
      "n": 24,
      "w": [
        23,
        1,
        0
      ],
      "peakClones": 10,
      "queue": 17,
      "receiptCounts": {
        "F20 second cut": 49,
        "F27 crossed target": 288,
        "F27 union contact": 288,
        "P18 deplete": 33,
        "P16 splash": 46,
        "P16 true interrupt": 34,
        "P14 waiver": 20,
        "P12 return": 14,
        "P18 transfer": 10,
        "P22 empowered counter": 7,
        "P22 disarm": 4,
        "F05 stored sweep": 2,
        "P09 step": 1
      },
      "damage0": 33433.09,
      "damage1": 28107.46,
      "cloneDamage0": 1245.67,
      "cloneDamage1": 745.21,
      "roots0": 54.67,
      "roots1": 39.54,
      "formHits0": 9.67,
      "formHits1": 6.58,
      "casts0": 51.67,
      "casts1": 45.04,
      "activeTicks0": 314,
      "activeTicks1": 286.71,
      "basicTicks0": 162.42,
      "basicTicks1": 117.79,
      "moveTicks0": 59.37,
      "moveTicks1": 55.25,
      "saves0": 2,
      "saves1": 5.29,
      "sac0": 0.58,
      "sac1": 1.33,
      "self0": 1.42,
      "self1": 3.96,
      "dispels0": 1.63,
      "dispels1": 0.83,
      "stolen0": 1.63,
      "stolen1": 0.83,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 3.38,
      "judgments1": 1.67,
      "domainCollapse0": 2,
      "domainCollapse1": 1.96,
      "domainMarks0": 0,
      "domainMarks1": 5.58,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 5.79,
      "assists1": 0.38,
      "cloneSpawn0": 9.5,
      "cloneSpawn1": 6.08,
      "cloneEmp0": 7.04,
      "cloneEmp1": 3.21,
      "survive0": 3.71,
      "survive1": 0.08,
      "hp0": 6225.37,
      "hp1": 136.37,
      "finish": 35.88
    },
    {
      "f": "6v6",
      "v": "v3",
      "d": "extend",
      "n": 24,
      "w": [
        8,
        16,
        0
      ],
      "peakClones": 11,
      "queue": 17,
      "receiptCounts": {
        "F20 second cut": 27,
        "F27 crossed target": 296,
        "F27 union contact": 296,
        "P12 return": 39,
        "P22 empowered counter": 23,
        "P22 disarm": 15,
        "P18 deplete": 45,
        "F05 stored sweep": 3,
        "P16 splash": 18,
        "P16 true interrupt": 20,
        "P18 transfer": 11,
        "P14 waiver": 9,
        "P09 step": 2
      },
      "damage0": 33513.36,
      "damage1": 34292.55,
      "cloneDamage0": 1056.9,
      "cloneDamage1": 1159.55,
      "roots0": 50.04,
      "roots1": 54.96,
      "formHits0": 8.5,
      "formHits1": 8.58,
      "casts0": 52.79,
      "casts1": 54.42,
      "activeTicks0": 340.71,
      "activeTicks1": 343.46,
      "basicTicks0": 148.25,
      "basicTicks1": 163.46,
      "moveTicks0": 57.08,
      "moveTicks1": 56.79,
      "saves0": 4.83,
      "saves1": 3.67,
      "sac0": 1.83,
      "sac1": 1,
      "self0": 3,
      "self1": 2.67,
      "dispels0": 1.21,
      "dispels1": 1.21,
      "stolen0": 1.21,
      "stolen1": 1.21,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 2.67,
      "judgments1": 3.29,
      "domainCollapse0": 1.13,
      "domainCollapse1": 2,
      "domainMarks0": 0,
      "domainMarks1": 6.08,
      "lifeExtend0": 1.71,
      "lifeExtend1": 0,
      "assists0": 3.5,
      "assists1": 1.71,
      "cloneSpawn0": 8.17,
      "cloneSpawn1": 8.71,
      "cloneEmp0": 5,
      "cloneEmp1": 6.37,
      "survive0": 0.92,
      "survive1": 1.92,
      "hp0": 824.2,
      "hp1": 1998.99,
      "finish": 39.42
    },
    {
      "f": "6v6",
      "v": "v3short",
      "d": "charge",
      "n": 24,
      "w": [
        11,
        13,
        0
      ],
      "peakClones": 10,
      "queue": 16,
      "receiptCounts": {
        "F20 second cut": 26,
        "F27 crossed target": 192,
        "F27 union contact": 192,
        "F27 short line finish": 48,
        "P12 return": 63,
        "P18 deplete": 47,
        "P09 step": 1,
        "P16 true interrupt": 28,
        "P16 splash": 35,
        "P14 waiver": 9,
        "P22 empowered counter": 22,
        "P22 disarm": 15,
        "P18 transfer": 7
      },
      "damage0": 33295.25,
      "damage1": 35269.71,
      "cloneDamage0": 1135.69,
      "cloneDamage1": 1191.9,
      "roots0": 52.04,
      "roots1": 53.04,
      "formHits0": 8.21,
      "formHits1": 8.33,
      "casts0": 55.17,
      "casts1": 53.46,
      "activeTicks0": 335.29,
      "activeTicks1": 335.29,
      "basicTicks0": 154.29,
      "basicTicks1": 156.42,
      "moveTicks0": 58.29,
      "moveTicks1": 53.96,
      "saves0": 4.5,
      "saves1": 3.92,
      "sac0": 1.25,
      "sac1": 1.33,
      "self0": 3.25,
      "self1": 2.58,
      "dispels0": 1.21,
      "dispels1": 1,
      "stolen0": 1.21,
      "stolen1": 1,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 2.63,
      "judgments1": 3.62,
      "domainCollapse0": 2,
      "domainCollapse1": 2,
      "domainMarks0": 5.5,
      "domainMarks1": 5.92,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 2,
      "assists1": 1.96,
      "cloneSpawn0": 8.54,
      "cloneSpawn1": 8.58,
      "cloneEmp0": 5.29,
      "cloneEmp1": 5.58,
      "survive0": 1.46,
      "survive1": 1.71,
      "hp0": 1809.49,
      "hp1": 1775.78,
      "finish": 39.77
    },
    {
      "f": "6v6",
      "v": "v3orbit",
      "d": "charge",
      "n": 24,
      "w": [
        5,
        19,
        0
      ],
      "peakClones": 11,
      "queue": 18,
      "receiptCounts": {
        "F20 second cut": 25,
        "F27 crossed target": 288,
        "F27 union contact": 288,
        "F19 orbit arm": 64,
        "F19 orbit contact": 196,
        "F19 orbit reposition": 80,
        "P18 deplete": 35,
        "P22 empowered counter": 10,
        "P22 disarm": 10,
        "P16 splash": 14,
        "P16 true interrupt": 21,
        "P12 return": 19,
        "F05 stored sweep": 10,
        "P14 waiver": 7,
        "P18 transfer": 10,
        "P09 step": 4
      },
      "damage0": 32460.18,
      "damage1": 33712.63,
      "cloneDamage0": 940.23,
      "cloneDamage1": 1129.69,
      "roots0": 47.88,
      "roots1": 52.17,
      "formHits0": 7.58,
      "formHits1": 7.83,
      "casts0": 49.79,
      "casts1": 55.46,
      "activeTicks0": 319.92,
      "activeTicks1": 357.13,
      "basicTicks0": 141.75,
      "basicTicks1": 154.79,
      "moveTicks0": 63.46,
      "moveTicks1": 59.5,
      "saves0": 5.21,
      "saves1": 4.38,
      "sac0": 1.92,
      "sac1": 1.42,
      "self0": 3.29,
      "self1": 2.96,
      "dispels0": 0.96,
      "dispels1": 1.46,
      "stolen0": 0.96,
      "stolen1": 1.46,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 2.08,
      "judgments1": 3,
      "domainCollapse0": 1.83,
      "domainCollapse1": 2,
      "domainMarks0": 5.5,
      "domainMarks1": 5.33,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 1.33,
      "assists1": 0.92,
      "cloneSpawn0": 7.92,
      "cloneSpawn1": 8.75,
      "cloneEmp0": 5,
      "cloneEmp1": 6.29,
      "survive0": 0.29,
      "survive1": 1.87,
      "hp0": 223.94,
      "hp1": 2068.13,
      "finish": 42.58
    },
    {
      "f": "6v6",
      "v": "v3direct",
      "d": "charge",
      "n": 24,
      "w": [
        12,
        12,
        0
      ],
      "peakClones": 11,
      "queue": 17,
      "receiptCounts": {
        "F27 crossed target": 288,
        "F27 union contact": 288,
        "P12 return": 45,
        "P18 deplete": 56,
        "P16 splash": 11,
        "P16 true interrupt": 16,
        "P18 transfer": 18,
        "P14 waiver": 10,
        "P22 empowered counter": 10,
        "P22 disarm": 6,
        "F05 stored sweep": 5,
        "P09 step": 1
      },
      "damage0": 33576.91,
      "damage1": 33490.09,
      "cloneDamage0": 912.5,
      "cloneDamage1": 1213.7,
      "roots0": 50.08,
      "roots1": 52.67,
      "formHits0": 8.12,
      "formHits1": 7.92,
      "casts0": 53.92,
      "casts1": 51.62,
      "activeTicks0": 345.17,
      "activeTicks1": 324.75,
      "basicTicks0": 147.96,
      "basicTicks1": 155.96,
      "moveTicks0": 58.38,
      "moveTicks1": 52.17,
      "saves0": 4.5,
      "saves1": 4.04,
      "sac0": 1.21,
      "sac1": 1.71,
      "self0": 3.29,
      "self1": 2.33,
      "dispels0": 1.21,
      "dispels1": 1.13,
      "stolen0": 1.21,
      "stolen1": 1.13,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 2.54,
      "judgments1": 2.96,
      "domainCollapse0": 2,
      "domainCollapse1": 2,
      "domainMarks0": 5.67,
      "domainMarks1": 5.67,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 1.5,
      "assists1": 1.33,
      "cloneSpawn0": 7.92,
      "cloneSpawn1": 9.08,
      "cloneEmp0": 4.63,
      "cloneEmp1": 6.25,
      "survive0": 1.5,
      "survive1": 1.79,
      "hp0": 1737.8,
      "hp1": 1863.33,
      "finish": 37.31
    },
    {
      "f": "boss",
      "v": "v3",
      "d": "freeze",
      "n": 24,
      "w": [
        24,
        0,
        0
      ],
      "peakClones": 8,
      "queue": 13,
      "receiptCounts": {
        "F20 second cut": 96,
        "F27 crossed target": 570,
        "F27 union contact": 570,
        "P12 return": 513,
        "P18 deplete": 11,
        "P22 empowered counter": 2
      },
      "damage0": 65000,
      "damage1": 5679.23,
      "cloneDamage0": 4526.91,
      "cloneDamage1": 0,
      "roots0": 101.83,
      "roots1": 23.42,
      "formHits0": 19.42,
      "formHits1": 0,
      "casts0": 78.21,
      "casts1": 6.33,
      "activeTicks0": 511.13,
      "activeTicks1": 36.92,
      "basicTicks0": 303.46,
      "basicTicks1": 70.04,
      "moveTicks0": 53,
      "moveTicks1": 13,
      "saves0": 0.13,
      "saves1": 0,
      "sac0": 0,
      "sac1": 0,
      "self0": 0.13,
      "self1": 0,
      "dispels0": 2.75,
      "dispels1": 0,
      "stolen0": 2.75,
      "stolen1": 0,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 12.04,
      "judgments1": 0,
      "domainCollapse0": 2,
      "domainCollapse1": 0,
      "domainMarks0": 0,
      "domainMarks1": 0,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 12.58,
      "assists1": 0,
      "cloneSpawn0": 17.83,
      "cloneSpawn1": 0,
      "cloneEmp0": 26.5,
      "cloneEmp1": 0,
      "survive0": 6,
      "survive1": 0,
      "hp0": 24366.87,
      "hp1": 0,
      "finish": 50.19
    },
    {
      "f": "boss",
      "v": "v3",
      "d": "extend",
      "n": 24,
      "w": [
        24,
        0,
        0
      ],
      "peakClones": 9,
      "queue": 13,
      "receiptCounts": {
        "F20 second cut": 88,
        "F27 crossed target": 525,
        "F27 union contact": 525,
        "P12 return": 535,
        "P22 empowered counter": 5,
        "F05 stored sweep": 24,
        "P18 deplete": 5
      },
      "damage0": 65000,
      "damage1": 5190.51,
      "cloneDamage0": 5217.87,
      "cloneDamage1": 0,
      "roots0": 101,
      "roots1": 22.87,
      "formHits0": 18.29,
      "formHits1": 0,
      "casts0": 76.33,
      "casts1": 6.04,
      "activeTicks0": 487.08,
      "activeTicks1": 36.17,
      "basicTicks0": 300.71,
      "basicTicks1": 67.92,
      "moveTicks0": 56,
      "moveTicks1": 10,
      "saves0": 0,
      "saves1": 0,
      "sac0": 0,
      "sac1": 0,
      "self0": 0,
      "self1": 0,
      "dispels0": 2.54,
      "dispels1": 0,
      "stolen0": 2.54,
      "stolen1": 0,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 12.29,
      "judgments1": 0,
      "domainCollapse0": 2,
      "domainCollapse1": 0,
      "domainMarks0": 0,
      "domainMarks1": 0,
      "lifeExtend0": 3.04,
      "lifeExtend1": 0,
      "assists0": 11.13,
      "assists1": 0,
      "cloneSpawn0": 19.33,
      "cloneSpawn1": 0,
      "cloneEmp0": 29.54,
      "cloneEmp1": 0,
      "survive0": 6,
      "survive1": 0,
      "hp0": 25869.96,
      "hp1": 0,
      "finish": 48.61
    },
    {
      "f": "boss",
      "v": "v3short",
      "d": "charge",
      "n": 24,
      "w": [
        24,
        0,
        0
      ],
      "peakClones": 10,
      "queue": 13,
      "receiptCounts": {
        "F20 second cut": 86,
        "F27 crossed target": 361,
        "F27 union contact": 361,
        "F27 short line finish": 81,
        "P12 return": 533,
        "F05 stored sweep": 47,
        "P18 deplete": 4,
        "P22 empowered counter": 1
      },
      "damage0": 65000,
      "damage1": 4703.86,
      "cloneDamage0": 4952.19,
      "cloneDamage1": 0,
      "roots0": 104,
      "roots1": 22.5,
      "formHits0": 18.71,
      "formHits1": 0,
      "casts0": 75.21,
      "casts1": 6,
      "activeTicks0": 466.71,
      "activeTicks1": 36,
      "basicTicks0": 310.29,
      "basicTicks1": 67.42,
      "moveTicks0": 56,
      "moveTicks1": 10,
      "saves0": 0,
      "saves1": 0,
      "sac0": 0,
      "sac1": 0,
      "self0": 0,
      "self1": 0,
      "dispels0": 2.71,
      "dispels1": 0,
      "stolen0": 2.71,
      "stolen1": 0,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 11.88,
      "judgments1": 0,
      "domainCollapse0": 2,
      "domainCollapse1": 0,
      "domainMarks0": 6.92,
      "domainMarks1": 0,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 9.79,
      "assists1": 0,
      "cloneSpawn0": 19.25,
      "cloneSpawn1": 0,
      "cloneEmp0": 29.42,
      "cloneEmp1": 0,
      "survive0": 6,
      "survive1": 0,
      "hp0": 26481.1,
      "hp1": 0,
      "finish": 48.17
    },
    {
      "f": "boss",
      "v": "v3orbit",
      "d": "charge",
      "n": 24,
      "w": [
        24,
        0,
        0
      ],
      "peakClones": 10,
      "queue": 11,
      "receiptCounts": {
        "F20 second cut": 90,
        "F27 crossed target": 546,
        "F27 union contact": 546,
        "F19 orbit arm": 96,
        "P12 return": 548,
        "F19 orbit reposition": 144,
        "F19 orbit contact": 196,
        "P22 empowered counter": 4,
        "F05 stored sweep": 24,
        "P18 deplete": 5
      },
      "damage0": 65000,
      "damage1": 5193.91,
      "cloneDamage0": 5168.12,
      "cloneDamage1": 0,
      "roots0": 103.58,
      "roots1": 23.25,
      "formHits0": 18.71,
      "formHits1": 0,
      "casts0": 76.87,
      "casts1": 6.38,
      "activeTicks0": 491.62,
      "activeTicks1": 37.5,
      "basicTicks0": 308.29,
      "basicTicks1": 69.54,
      "moveTicks0": 60,
      "moveTicks1": 10,
      "saves0": 0.08,
      "saves1": 0,
      "sac0": 0,
      "sac1": 0,
      "self0": 0.08,
      "self1": 0,
      "dispels0": 3,
      "dispels1": 0,
      "stolen0": 3,
      "stolen1": 0,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 12.29,
      "judgments1": 0,
      "domainCollapse0": 2,
      "domainCollapse1": 0,
      "domainMarks0": 6.54,
      "domainMarks1": 0,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 9.67,
      "assists1": 0,
      "cloneSpawn0": 20.12,
      "cloneSpawn1": 0,
      "cloneEmp0": 31.25,
      "cloneEmp1": 0,
      "survive0": 6,
      "survive1": 0,
      "hp0": 25802.01,
      "hp1": 0,
      "finish": 49.71
    },
    {
      "f": "boss",
      "v": "v3direct",
      "d": "charge",
      "n": 24,
      "w": [
        24,
        0,
        0
      ],
      "peakClones": 10,
      "queue": 15,
      "receiptCounts": {
        "F27 crossed target": 513,
        "F27 union contact": 513,
        "P12 return": 537,
        "F05 stored sweep": 26,
        "P22 empowered counter": 6,
        "P18 deplete": 2
      },
      "damage0": 65000,
      "damage1": 5061.66,
      "cloneDamage0": 4903.75,
      "cloneDamage1": 0,
      "roots0": 102.63,
      "roots1": 22.63,
      "formHits0": 18.29,
      "formHits1": 0,
      "casts0": 75.5,
      "casts1": 6.13,
      "activeTicks0": 479.96,
      "activeTicks1": 36.54,
      "basicTicks0": 305.79,
      "basicTicks1": 67.46,
      "moveTicks0": 56,
      "moveTicks1": 10,
      "saves0": 0.04,
      "saves1": 0,
      "sac0": 0,
      "sac1": 0,
      "self0": 0.04,
      "self1": 0,
      "dispels0": 2.71,
      "dispels1": 0,
      "stolen0": 2.71,
      "stolen1": 0,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 12.17,
      "judgments1": 0,
      "domainCollapse0": 2,
      "domainCollapse1": 0,
      "domainMarks0": 6.67,
      "domainMarks1": 0,
      "lifeExtend0": 0,
      "lifeExtend1": 0,
      "assists0": 9.71,
      "assists1": 0,
      "cloneSpawn0": 19.04,
      "cloneSpawn1": 0,
      "cloneEmp0": 28.79,
      "cloneEmp1": 0,
      "survive0": 6,
      "survive1": 0,
      "hp0": 25731.39,
      "hp1": 0,
      "finish": 48.43
    },
    {
      "f": "30stress",
      "v": "v3",
      "d": "extend",
      "n": 4,
      "w": [
        4,
        0,
        0
      ],
      "peakClones": 25,
      "queue": 61,
      "receiptCounts": {
        "P18 deplete": 53,
        "F20 second cut": 131,
        "F21 boundary": 24,
        "F27 crossed target": 188,
        "F27 union contact": 564,
        "F27 swept collateral": 363,
        "P18 transfer": 23,
        "P16 splash": 117,
        "P16 true interrupt": 61,
        "P22 empowered counter": 2,
        "P22 disarm": 1,
        "P14 waiver": 8,
        "P12 return": 1
      },
      "damage0": 161814.57,
      "damage1": 130605.88,
      "cloneDamage0": 3643.48,
      "cloneDamage1": 2288.51,
      "roots0": 198.5,
      "roots1": 150.5,
      "formHits0": 32.25,
      "formHits1": 16,
      "casts0": 223.5,
      "casts1": 180.5,
      "activeTicks0": 1293.5,
      "activeTicks1": 1129.5,
      "basicTicks0": 589.75,
      "basicTicks1": 442,
      "moveTicks0": 211.5,
      "moveTicks1": 186,
      "saves0": 15.5,
      "saves1": 29,
      "sac0": 3.75,
      "sac1": 6.5,
      "self0": 11.75,
      "self1": 22.5,
      "dispels0": 3.75,
      "dispels1": 3,
      "stolen0": 3.75,
      "stolen1": 3,
      "blockedBuff0": 0,
      "blockedBuff1": 0,
      "judgments0": 8.75,
      "judgments1": 5.75,
      "domainCollapse0": 4.75,
      "domainCollapse1": 3.5,
      "domainMarks0": 0,
      "domainMarks1": 12,
      "lifeExtend0": 8.5,
      "lifeExtend1": 0,
      "assists0": 20.5,
      "assists1": 5.75,
      "cloneSpawn0": 33,
      "cloneSpawn1": 23.25,
      "cloneEmp0": 20.5,
      "cloneEmp1": 10.25,
      "survive0": 13.75,
      "survive1": 0,
      "hp0": 32772.44,
      "hp1": 0,
      "finish": 36.25
    }
  ],
  "receipts": {
    "F20 second cut": 898,
    "P12 return": 3517,
    "P22 empowered counter": 139,
    "P22 disarm": 76,
    "P16 true interrupt": 272,
    "F27 crossed target": 5600,
    "F27 union contact": 6553,
    "P18 deplete": 411,
    "P14 waiver": 116,
    "P16 splash": 349,
    "P09 step": 27,
    "P18 transfer": 106,
    "F05 stored sweep": 182,
    "F21 boundary": 133,
    "F27 swept collateral": 941,
    "F27 short line finish": 129,
    "F19 orbit arm": 160,
    "F19 orbit contact": 392,
    "F19 orbit reposition": 224
  },
  "coverageA": {
    "F20": 1952,
    "F19": 4472,
    "F03": 4319,
    "F07": 2105,
    "F29": 1546,
    "F01": 4764,
    "F15": 2739,
    "F21": 2068,
    "F27": 1844,
    "F11": 3227,
    "F10": 2537,
    "F13": 2729,
    "F08": 3501,
    "F05": 4249,
    "F06": 340,
    "E": 2978
  },
  "coverageP": {
    "2": 6814,
    "4": 34589,
    "7": 5651,
    "9": 4984,
    "12": 7766,
    "14": 374,
    "16": 1714,
    "18": 1847,
    "22": 385,
    "24": 8043,
    "26": 1235,
    "28": 2326,
    "30": 5007
  },
  "missingA": [],
  "missingP": [],
  "bad": {
    "overlap": 0,
    "capFail": 0
  },
  "schedules": 532
}
```

## Executed arithmetic/contract boundary checks

```json
[
  {
    "name": "marginal guard vs alternate after shield",
    "actual": 150,
    "expected": 150,
    "pass": true
  },
  {
    "name": "guard fully absorbed by shield",
    "actual": 0,
    "expected": 0,
    "pass": true
  },
  {
    "name": "Tàng Kiếm no benefit no payout",
    "actual": 0,
    "expected": 0,
    "pass": true
  },
  {
    "name": "Tàng Kiếm upper ceiling",
    "actual": 780,
    "expected": 780,
    "pass": true
  },
  {
    "name": "P22 evade",
    "actual": 300,
    "expected": 300,
    "pass": true
  },
  {
    "name": "P22 finite guard",
    "actual": 320,
    "expected": 320,
    "pass": true
  },
  {
    "name": "P12 fork not fallback on three",
    "actual": {
      "kind": "fork",
      "ids": [
        1,
        2,
        3
      ]
    },
    "expected": {
      "kind": "fork",
      "ids": [
        1,
        2,
        3
      ]
    },
    "pass": true
  },
  {
    "name": "P12 single target fallback",
    "actual": {
      "kind": "return",
      "ids": []
    },
    "expected": {
      "kind": "return",
      "ids": []
    },
    "pass": true
  },
  {
    "name": "P12 dead priority no fallback",
    "actual": null,
    "expected": null,
    "pass": true
  },
  {
    "name": "P14 waiver consumed on positive surviving contact",
    "actual": {
      "advance": true,
      "waiver": false
    },
    "expected": {
      "advance": true,
      "waiver": false
    },
    "pass": true
  },
  {
    "name": "P14 no second waiver",
    "actual": {
      "advance": false,
      "waiver": false
    },
    "expected": {
      "advance": false,
      "waiver": false
    },
    "pass": true
  },
  {
    "name": "P14 genuine kill allows remaining link",
    "actual": {
      "advance": true,
      "waiver": false
    },
    "expected": {
      "advance": true,
      "waiver": false
    },
    "pass": true
  },
  {
    "name": "P14 no fourth link",
    "actual": {
      "advance": false,
      "waiver": true
    },
    "expected": {
      "advance": false,
      "waiver": true
    },
    "pass": true
  },
  {
    "name": "P14 shield-only not HP loss",
    "actual": {
      "advance": false,
      "waiver": true
    },
    "expected": {
      "advance": false,
      "waiver": true
    },
    "pass": true
  },
  {
    "name": "F21 crossing exact boundary",
    "actual": {
      "x": 2.5,
      "y": 0
    },
    "expected": {
      "x": 2.5,
      "y": 0
    },
    "pass": true
  },
  {
    "name": "F21 no exit",
    "actual": null,
    "expected": null,
    "pass": true
  },
  {
    "name": "F21 already outside",
    "actual": null,
    "expected": null,
    "pass": true
  },
  {
    "name": "R28 clone equality lethal",
    "actual": {
      "ok": false,
      "hp": 0
    },
    "expected": {
      "ok": false,
      "hp": 0
    },
    "pass": true
  },
  {
    "name": "R28 clone surviving",
    "actual": {
      "ok": true,
      "hp": 15
    },
    "expected": {
      "ok": true,
      "hp": 15
    },
    "pass": true
  },
  {
    "name": "R28 self fallback",
    "actual": {
      "ok": true,
      "hp": 15
    },
    "expected": {
      "ok": true,
      "hp": 15
    },
    "pass": true
  },
  {
    "name": "R28 periodic cannot save",
    "actual": {
      "ok": false,
      "hp": 0
    },
    "expected": {
      "ok": false,
      "hp": 0
    },
    "pass": true
  },
  {
    "name": "R28 unavailable ICD",
    "actual": {
      "ok": false,
      "hp": 0
    },
    "expected": {
      "ok": false,
      "hp": 0
    },
    "pass": true
  },
  {
    "name": "F20 precrit full native budget",
    "actual": 130,
    "expected": 130,
    "pass": true
  },
  {
    "name": "F20 collateral budget",
    "actual": 75,
    "expected": 75,
    "pass": true
  }
]
```


## Additional union/cap checks

```json
[
  {
    "case": "F27 same eligible priority plus two distinct swept contacts",
    "ids": [
      5,
      2,
      5,
      3,
      4
    ],
    "expected": [
      5,
      2,
      3
    ],
    "actual": [
      5,
      2,
      3
    ],
    "pass": true
  },
  {
    "case": "F27 no terminal contact; actual swept only",
    "ids": [
      2,
      2,
      3,
      4
    ],
    "expected": [
      2,
      3,
      4
    ],
    "actual": [
      2,
      3,
      4
    ],
    "pass": true
  },
  {
    "case": "F27 no legal contact",
    "ids": [],
    "expected": [],
    "actual": [],
    "pass": true
  }
]
```


## Additional cross-hop and orbit geometry checks

```json
[
  {
    "name": "F27 legal cross and bounded displacement",
    "actual": {
      "x": 4.75,
      "y": 2
    },
    "expected": {
      "x": 4.75,
      "y": 2
    },
    "pass": true
  },
  {
    "name": "F27 overlength rejected",
    "actual": null,
    "expected": null,
    "pass": true
  },
  {
    "name": "F27 outside arena rejected",
    "actual": null,
    "expected": null,
    "pass": true
  },
  {
    "name": "F19 arc contact actual angle",
    "actual": true,
    "expected": true,
    "pass": true
  },
  {
    "name": "F19 outside annulus",
    "actual": false,
    "expected": false,
    "pass": true
  },
  {
    "name": "F19 outside current arc",
    "actual": false,
    "expected": false,
    "pass": true
  }
]
```
