// W02/W03 focused synthetic design verification. No runtime/Save/CI/VFX change.
// Run from repo root: node docs/design/evidence/w02_w03_mechanic_reconstruction.cjs [register] [trace] [--full]
// Fixed candidate input pin 934457563b1b7e76871597b2d6cd26051aa07525; candidate records unchanged.
const fs=require('node:fs');
function reconstruction(records,full=false){
 const eps=1e-8,S=1.5,round=x=>Math.round(x*1e7)/1e7,q=(t,dt)=>dt?Math.ceil((t-eps)/dt)*dt:t;
 const trace=[],cases=[],pairAudit=[],summary={},examples={};let violations=0,n=0; const byGrid={};
 const get=(b,t,l,s)=>records.find(r=>r.id.includes("."+b+".")&&r.tier===t&&r.id.endsWith("."+l)&&r.slot===s&&r.id.includes("."+t+"."));
 const mods=(b,t,l,slot,k,drop)=>records.filter(r=>r.id.includes("."+b+".")&&r.id.includes("."+t+".")&&r.id.endsWith("."+l)&&r.slot!==drop&&(!r.candidate.passiveScope||r.candidate.passiveScope.includes(slot))).reduce((v,r)=>v+(r.candidate.passives?.[k]??0),0);
 const pack=(r,L)=>{const b=r.branch.split("/").at(-1),p=r.candidate,l=r.id.slice(-1),cap=r.slot==="ultimate"?8:6;return p.ratio*(1+(cap-1)*((L-1)/99)**1.35)*.085*(1+mods(b,r.tier,l,r.slot,"outgoing_factor"))*(1+.5*mods(b,r.tier,l,r.slot,"crit_bonus"))};
 const clean=o=>Object.fromEntries(Object.entries(o).filter(([k])=>k!=="events"));
 function add(kind,split,profile,key,b,c){
  const B=clean(b),C=clean(c),group=[kind,split,profile].join("|"),s=summary[group]??(summary[group]={n:0,changed:0,delta:{},up:{},down:{}}); const dt=kind==="counter"?key[3]:key[2],grid=byGrid[group+"|"+dt]??(byGrid[group+"|"+dt]={n:0,changed:0,delta:{},up:{},down:{}}); n++;grid.n++;
  s.n++;let changed=false;for(const k of Object.keys(B)){if(typeof B[k]!=="number")continue;if(!Number.isFinite(B[k])||!Number.isFinite(C[k]))violations++;const d=C[k]-B[k];if(Math.abs(d)>eps){changed=true;s.delta[k]=round((s.delta[k]??0)+d);const dir=d>0?s.up:s.down;dir[k]=(dir[k]??0)+1;grid.delta[k]=round((grid.delta[k]??0)+d);const gd=d>0?grid.up:grid.down;gd[k]=(gd[k]??0)+1}}
  if(changed){s.changed++;grid.changed++}
  if(full||changed)cases.push([kind,split,profile,key,B,C]);
  if(changed&&!examples[group])examples[group]={key,baseline:b,trial:c};
 }
 // Actual release and impact fixture. No target tracking, no unknown future read for selection.
 // An ordinary point-locked committed attack can be avoided only by moving via a currently legal exit AFTER fixed recovery.
 function close(r,L,s,arm,dt){
  const p=r.candidate,P=pack(r,L),guard=t=>s.guardUntil>t?.65:1,last=p.scheduledHitFractions.at(-1)[0],bonus=s.same&&s.live?p.bonus.each*Math.min(s.stack,2):0;
  const first=P*(1+bonus)*p.scheduledHitFractions[0][1]*guard(0),base=P*guard(0),hp0=s.hp*P;
  const legal=s.normal&&s.same&&s.live&&s.stack===1&&s.inRange&&p.targetCap===1&&p.projectile===0;
  const old=legal&&first+eps<hp0&&hp0<=base+eps;
  const early=q(.75,dt),late=q(q(last,dt)+.75,dt),earlyExit=q(early+s.move,dt),lateExit=q(late+s.move,dt);
  const observedSafe=s.known&&s.committed&&s.pointLock&&s.targetsSelf&&s.path&&earlyExit<=s.attackETA+eps&&lateExit>s.attackETA+eps;
  const emergency=legal&&!old&&hp0>P*(1+bonus)+eps&&first+eps<base&&observedSafe;
  const selected=old||arm==="emergency"&&emergency;
  let hp=hp0,useful=0,consumed=0,end=q(last,dt),events=[],miss=0;
  if(s.inRange){for(const [offset,w] of selected?[[0,1]]:p.scheduledHitFractions){
   if(hp<=eps)break;const t=q(offset,dt);if(offset&&s.lateMiss){miss++;events.push(["late_miss",t]);continue}
   const raw=P*(selected?1:1+bonus)*guard(t)*w,d=Math.min(hp,raw);hp-=d;useful+=d;
   if(d>eps&&!consumed&&s.same&&s.live)consumed=Math.min(s.stack,p.bonus.consume);
   events.push(["hit",round(t),round(raw),round(d),round(hp)]);
   if(hp<=eps){end=t;break}
  }}else {end=0;events.push(["release_miss",0])}
  if(selected)end=0;
  const ready=q(end+.75,dt),exit=q(ready+s.move,dt),avoided=hp>eps&&s.committed&&s.pointLock&&s.targetsSelf&&s.path&&s.actualPath&&exit<=s.attackETA+eps,
   incoming=hp>eps&&s.committed&&s.targetsSelf&&!avoided?s.incoming:0;
  events.push(["root_ready",round(ready)],["exit_complete_if_legal",round(exit)],["attack_impact",s.attackETA,round(incoming)]);
  if(selected&&!legal||consumed>2||useful>hp0+eps||selected&&useful>base+eps||emergency&&hp0<=P*(1+bonus)+eps)violations++;
  return {selected:+selected,emergency:+(selected&&emergency),useful:round(useful),ready:round(ready),kill:+(hp<=eps),consumed,lateMiss:miss,avoided:+avoided,incoming:round(incoming),events};
 }
 // Heavy: existing <1s receipt window retained. Extended opening only if the ordinary basic is uncommitted,
 // can be delayed enough to permit a legal exit, and normal bonus would NOT kill. It trades the entire state ratio for timing.
 function heavy(r,L,s,arm,dt){
  const p=r.candidate,P=pack(r,L),t=q(s.impact,dt),ready=q(t+.75,dt),exit=q(ready+s.move,dt),guard=s.guardUntil>t?.65:1,delay=[0,.375,.75][s.stack],normal=P*(1+p.bonus.each*s.stack)*guard;
  const legal=s.normal&&s.hit&&s.same&&s.live&&s.stack>0&&!s.used&&!s.pending&&guard===1&&s.last<=t&&s.next>t&&t-s.last<=s.interval+eps;
  const old=legal&&t-s.last<1;
  const oldETA=q(s.next+s.windup,dt),newETA=q(s.next+delay+s.windup,dt);
  const extension=legal&&!old&&s.hp*P>normal+eps&&s.known&&s.pointLock&&s.targetsSelf&&s.path&&exit>oldETA+eps&&exit<=newETA+eps;
  const convert=arm==="opening"&&extension,raw=convert?P:normal;
  const useful=s.hit?Math.min(s.hp*P,raw):0,alive=s.hp*P-useful>eps,applied=alive&&(old||convert)?delay:0,ETA=q(s.next+applied+s.windup,dt);
  const avoided=alive&&s.pointLock&&s.targetsSelf&&s.path&&s.actualPath&&exit<=ETA+eps;
  const incoming=alive&&s.targetsSelf&&!avoided?s.incoming:0;
  if(applied&&(!legal||!alive||applied>delay+eps)||convert&&(!extension||raw>P+eps)||convert&&!alive)violations++;
  return {conversion:+convert,useful:round(useful),delay:round(applied),kill:+(!alive),avoided:+avoided,incoming:round(incoming),next:round(s.next+applied),events:[["impact",round(t),round(raw),round(useful)],["attack_receipt",s.last,s.next,s.used,s.pending],["actor_ready",round(ready)],["exit_complete_if_legal",round(exit)],["attack_impact",round(ETA),round(incoming)]]};
 }
 // Hoi Son: A02 on the actual attacker, own receipt, positive saved HP, same live guard instance and recipient.
 // Trade old A02 12% own cooldown refund for extension of a single currently live guard to cover a KNOWN committed direct impact.
 // Resolve A02, incoming impact and expiry in timestamp order; no premature guard activation or damage.
 function counter(tier,L,s,arm,dt){
  const r=get("tran_dao",tier,"b","active_02"),g=get("tran_dao",tier,"b",s.producer),p=r.candidate,gp=g.candidate,P=pack(r,L);
  const hit=q(p.cast*S,dt),nextImpact=q(s.attackETA,dt),end=gp.duration-s.age;
  let guardEnd=end,used=false,extended=false,damage=0,guardSaved=0,HP=s.hp,ally=s.allyHP,enemy=s.enemy*P,events=[],ownCD=0,applied=0,payoff=0;
  const receipt=s.receipt,order=[["counter",hit],["incoming",nextImpact]].sort((a,b)=>a[1]-b[1]||(a[0]==="incoming"?-1:1));
  for(const [type,t] of order){
   if(type==="counter"){
    if(!s.hit||!s.inRange||enemy<=eps||HP<=eps){events.push(["A02_miss_or_dead",round(t)]);continue}
    const d=Math.min(enemy,P);enemy-=d;const eligible=s.normal&&receipt.own&&receipt.direct&&receipt.same&&receipt.saved>0&&receipt.expires>t&&!receipt.used&&s.sameAttacker&&s.inRange;
    const extend=arm==="cover"&&eligible&&enemy>eps&&s.guardOwn&&!s.stronger&&!s.guardUsed&&s.guardSameRecipient&&s.known&&s.committed&&s.direct&&s.sameAttacker&&s.guardInRange&&guardEnd>t+eps&&nextImpact>guardEnd+eps&&nextImpact<guardEnd+.75-eps;
    if(eligible){used=true;payoff++;if(extend){guardEnd=nextImpact+eps*2;applied=guardEnd-end;extended=true}}
    ownCD=q(p.cd*S*(eligible&&!extend?.88:1)/(1+mods("tran_dao",tier,"b","active_02","cooldown_recovery_factor")),dt);
    events.push(["counter_hit",round(t),round(d),round(enemy),eligible,extend,round(guardEnd),round(ownCD)]);
   }else{
    if(enemy<=eps){events.push(["incoming_cancelled_target_dead",round(t)]);continue}
    const protectedHit=s.guardOwn&&!s.stronger&&s.guardSameRecipient&&s.guardInRange&&s.actualRange&&guardEnd>t&&s.direct;
    const incoming=s.incoming,actual=protectedHit?incoming*s.residual:incoming;
    const before=s.party?ally:HP,loss=Math.min(before,actual);guardSaved+=Math.min(before,incoming)-loss;damage+=loss;
    if(s.party)ally-=loss;else HP-=loss;
    events.push(["incoming_hit",round(t),protectedHit,round(loss),round(HP),round(ally)]);
   }
  }
  if(extended&&(!used||applied>.75+eps*4||s.guardUsed||s.stronger||!s.guardOwn||!s.sameAttacker||!s.normal||!s.known||!s.committed)||guardSaved< -eps)violations++;
  return {extended:+extended,extension:round(applied),payoff,ownCD:round(ownCD),damage:round(damage),guardSaved:round(guardSaved),alive:+(HP>eps&&ally>eps),actorHP:round(HP),allyHP:round(ally),kill:+(enemy<=eps),events};
 }
 const tiers=["immortal","divine"],levels=[1,25,40,70,100],steps=[.25,.05];
 for(const tier of tiers)for(const L of levels)for(const dt of steps){
  const split=[25,70].includes(L)?"holdout":"screen";
  for(const slot of ["active_04","ultimate"]){
   const r=get("lien_hoan",tier,"b",slot);
   for(const attackETA of [.65,.95,1.2,1.45,1.8])for(const hp of [.7,.94,1.05,1.35,2.5])for(const stack of [0,1,2])for(const move of [.1,.3])for(const guardUntil of [-1,.2,1])for(const profile of ["clear","late_miss","path_changed","unknown","tracking","wrong","expired","miss","boss","uncommitted"]){
    const s={normal:profile!=="boss",same:profile!=="wrong",live:profile!=="expired",stack,inRange:profile!=="miss",known:profile!=="unknown",committed:profile!=="uncommitted",pointLock:profile!=="tracking",targetsSelf:true,path:true,actualPath:profile!=="path_changed",lateMiss:profile==="late_miss",move,attackETA,guardUntil,hp,incoming:.15};
    const b=close(r,L,s,"old",dt),c=close(r,L,s,"emergency",dt);if(!["clear","late_miss","path_changed"].includes(profile)&&c.emergency)violations++;
    add("closing",split,profile,[r.id,L,dt,attackETA,hp,stack,move,guardUntil],b,c)
   }
   const h=get("cuong_dao",tier,"b",slot);
   for(const [speed,interval] of [["fast",1.65],["normal",2.475],["heavy",3.5]])for(const age of [.6,1,1.3,2,2.8])for(const left of [.1,.35,.6,1.0])for(const stack of [1,2])for(const hp of [1.05,1.4,2.5])for(const move of [.15,.35])for(const profile of ["clear","path_changed","guard","pending","used","unknown","tracking","wrong","expired","miss","boss"]){
    if(age+left>interval+eps)continue;
    const s={normal:profile!=="boss",hit:profile!=="miss",same:profile!=="wrong",live:profile!=="expired",used:profile==="used",pending:profile==="pending",known:profile!=="unknown",pointLock:profile!=="tracking",targetsSelf:true,path:true,actualPath:profile!=="path_changed",stack,impact:4,last:4-age,next:4+left,interval,windup:.375,guardUntil:profile==="guard"?5:-1,move,hp,incoming:.15};
    const b=heavy(h,L,s,"old",dt),c=heavy(h,L,s,"opening",dt);if(!["clear","path_changed"].includes(profile)&&c.conversion)violations++;
    add("heavy",split,speed+"_"+profile,[h.id,L,dt,age,left,stack,hp,move],b,c)
   }
  }
  for(const producer of ["active_01","active_03","ultimate"]){
   const g=get("tran_dao",tier,"b",producer);
   for(const age of [.5,1.4,2.1,2.6])for(const attackETA of [.4,.75,1.1,1.5,2.2,3.2])for(const party of [false,true])for(const residual of [.5,.82])for(const hp of [.1,.5])for(const enemy of [.8,2.5])for(const profile of ["clear","foreign","stronger","wrong","expired","used","out_of_range","guard_spent","unknown","uncommitted","dot","boss","miss","recipient_moved"]){
    const s={producer,age,attackETA,party,residual,hp,allyHP:hp,enemy,normal:profile!=="boss",sameAttacker:profile!=="wrong",inRange:profile!=="out_of_range",guardOwn:profile!=="foreign",stronger:profile==="stronger",guardUsed:profile==="guard_spent",guardSameRecipient:profile!=="wrong",guardInRange:profile!=="out_of_range",actualRange:profile!=="recipient_moved",known:profile!=="unknown",committed:profile!=="uncommitted",direct:profile!=="dot",hit:profile!=="miss",incoming:.15,receipt:{own:profile!=="foreign",direct:profile!=="dot",same:profile!=="wrong",saved:.05,expires:profile==="expired"?0:2.8,used:profile==="used"}};
    const b=counter(tier,L,s,"old",dt),c=counter(tier,L,s,"cover",dt);if(!["clear","recipient_moved"].includes(profile)&&c.extended)violations++;
    add("counter",split,profile,[tier,producer,L,dt,age,attackETA,party,residual,hp,enemy],b,c)
   }
  }
  // Exact, quantized, and one-family removed: isolate timing, not a simulated full combat claim.
  for(const line of ["a","b"])for(const family of ["passive_01","passive_03","innate"]){
   const p=get("lien_hoan",tier,line,family),slot=family==="passive_03"?"active_04":"basic",r=slot==="basic"?records.find(r=>r.school==="dual_blade"&&r.slot==="basic"&&r.tier===tier&&r.branch==="common"):get("lien_hoan",tier,line,slot);
   for(const phase of [0,.06,.13,.19])for(const horizon of [20,60]){
    const clock=(drop)=>{const k=slot==="basic"?"attack_speed_factor":"cast_speed_factor",m=mods("lien_hoan",tier,line,slot,k,drop?family:undefined),dur=(slot==="basic"?r.candidate.cd:r.candidate.cast)*S/(1+m),cd=slot==="basic"?dur:r.candidate.cd*S,events=[];let t=q(phase,dt);
     while(t<horizon-eps){const impact=q(t+(slot==="basic"?0:dur),dt);if(impact<horizon-eps)events.push(round(impact));t=q(t+cd,dt)}
     return {exactDuration:round(dur),count:events.length,first:events[0],sum:round(events.reduce((v,x)=>v+x,0)),events};
    };
    const b=clock(true),c=clock(false);add("passive",split,family+"_"+dt,[p.id,L,dt,phase,horizon],b,c)
   }
  }
 }
 // Explicit A/B role disposition for all 34 non-rare pairs. Rare source remains separately held.
 const reason={
  anh_nhan:{passive_01:"Nhịp basic nền cho hai lối đánh; không phải cơ chế đổi góc/nhát hồi.",passive_02:"Cast A02/A04 hỗ trợ hai lịch hit khác nhau; thử đổi scope cũ không có lợi ích bền.",passive_03:"A01/A03 là vòng đổi góc và tiếp cận; thử scope cũ giảm useful/tăng miss ở cả hai tier.",passive_04:"Crit A04/ultimate trên hai lịch và hình học khác nhau; không thêm crit hay clone.",passive_05:"Basic tempo trùng trục P01; giữ hệ số nguồn, không thêm một proc để phân biệt.",innate:"Nền tốc độ chung; hai nhánh khác ở action và hình học, không phải bắt buộc ở innate."},
  lien_hoan:{passive_01:"Nhịp basic nền; ablation chính xác/fine-grid và world tick tách riêng; không thêm Liên Thức từ basic.",passive_02:"A02/A03 phục vụ A nối chuỗi và B dồn nhát đầu bằng lịch khác nhau; giữ đúng scope.",passive_03:"Cast A04 chung nhưng A giữ thế, B tiêu thế; chênh thời gian nhỏ có thể bị lượng tử hóa. Không ép scope mới khi chưa có bằng chứng rotation.",passive_05:"Ultimate A giảm CD, B tiêu thế/burst; modifier nguồn giống nhưng consumer khác.",innate:"Nền attack speed, chung với P01; không tự tạo state, giữ source và đo marginal thực."},
  huyet_nguyet:{passive_01:"A01/A03 là nhịp fallback không tự cost; cả hai cần khi HP thấp.",passive_02:"Residual .97 đã có ứng viên sửa semantics; giữ nguyên, không mở guard stack.",passive_03:"Crit chỉ A03, sustain phụ thuộc useful damage thực, khác tỷ lệ/hit của A/B.",passive_04:"CD A02/A04 trên lịch HP trade; trial scope cũ đổi heal/cost trái chiều Tiên/Thần, giữ.",passive_05:"Ultimate khác cost/heal và hit; giữ modifier nguồn, không tăng trade.",innate:"Nền outgoing chung; không ép đổi thành tự HP trade hoặc heal."}
 };
 for(const a of records.filter(r=>/passive|innate/.test(r.slot)&&r.id.endsWith(".a")&&/\.(immortal|divine)\.a$/.test(r.id))){
  const b=records.find(r=>r.id===a.id.slice(0,-1)+"b");if(!b||JSON.stringify(a.candidate)!==JSON.stringify(b.candidate))continue;
  pairAudit.push({a:a.id,b:b.id,modifier:a.candidate.passives,scope:a.candidate.passiveScope,decision:"KEEP_EXISTING_SCOPE_HOLD",reason:reason[a.branch]?.[a.slot]??"No robust role evidence for changing scope."});
 }
 if(pairAudit.length!==34)violations++;
 // compact trace: all paired numeric results; event examples carry chronological event receipts; output regenerable.
 const packed={};for(const [kind,split,profile,key,B,C] of cases){const z=packed[kind]??(packed[kind]={columns:Object.keys(B),rows:[]});z.rows.push([split,profile,key,z.columns.map(k=>B[k]),z.columns.map(k=>C[k])])}
 return {status:"FOCUSED_DESIGN_FIXTURES_NOT_RUNTIME",n,violations,summary,byGrid,pairAudit,examples,packed};
}
const a=JSON.parse(fs.readFileSync(process.argv[2]||'docs/design/TMB_MASTER_CULTIVATION_SKILL_DECISIONS_20261207.json','utf8')).pending_systems_review.final_shared_contract.total_skill_mechanic_authoring;
const r=reconstruction(a.records,process.argv.includes('--full'));
fs.writeFileSync(process.argv[3]||'w02_w03_mechanic_reconstruction_trace.json',JSON.stringify(r));
console.log(JSON.stringify({n:r.n,violations:r.violations,pairs:r.pairAudit.length,byGrid:r.byGrid},null,2));
if(r.violations)process.exitCode=1;
