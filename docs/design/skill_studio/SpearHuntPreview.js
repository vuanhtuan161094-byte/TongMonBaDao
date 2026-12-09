'use strict';
// Presentation-only: live training simulation on existing PvE artwork; never Godot runtime/Save authority.
window.TMBSpearHuntPreview=(function makeHuntPreview(G,A,M){
"use strict";
const fmt=(n,d=1)=>Number(n).toLocaleString("vi-VN",{maximumFractionDigits:d}),cp=x=>JSON.parse(JSON.stringify(x)),tick=t=>Math.ceil((t-1e-9)*4)/4,dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y),idName=id=>id==="T"?"Đệ tử Thương Tu":/^[ABC]$/.test(id)?"Đồng đội "+id:"Thanh Lang "+id.slice(1),pct=n=>fmt(100*n,2)+"%",BR={pha_tran_thuong:"Phá Trận Thương",long_thuong:"Long Thương",ho_quan_thuong:"Hộ Quân Thương",shared:"Kỹ năng chung"};
const source=Object.assign({ground:G.url},A.assets,M.assets),loaded={},loading={},listeners=new Set();
function loadImages(notify){
if(notify)listeners.add(notify);
for(const [k,uri] of Object.entries(source)){if(loaded[k]||loading[k])continue;const img=new window.Image();loading[k]=img;img.onload=()=>{loaded[k]=img;delete loading[k];for(const f of [...listeners])f()};img.onerror=()=>{delete loading[k];loaded[k]=null;for(const f of [...listeners])f()};img.src=uri}
return ()=>listeners.delete(notify);
}
function contextualize(m,base,params={}){
const R={...base,frames:cp(base.frames),hunt:true,basicNominal:0,basicDebit:0,basicId:null};
if(!m.active||m.rare||m.raw.effect==="mobility")return R;
const start=R.frames[0],intro=cp(start),move=cp(start),hero=intro.units.find(u=>u.id==="T"),h2=move.units.find(u=>u.id==="T");
if(hero&&h2){hero.x-=1.45;h2.x-=.65;for(const f of [intro,move]){f.paths=[];f.labels=[];f.ledger=null;f.huntPhase="approach"}intro.t=start.t-1.5;move.t=start.t-.75;intro.title="Vào bãi săn";intro.note="Hoạt cảnh đệ tử tiếp cận Thanh Lang. Các vị trí và chỉ số là tình huống kiểm tra, không phải AI PvE thực.";move.title="Áp sát";move.note="Đệ tử đi đến vị trí cam kết của tình huống skill, chưa phát sinh sát thương.";R.frames.unshift(intro,move)}
if(m.raw.effect!=="damage"||m.key==="basic"||!base.hitIds.length)return R;
const B=M.basic[m.tier];if(!B)return R;
const last=R.frames.at(-1),post=cp(last),h=post.units.find(u=>u.id==="T"),target=post.units.filter(u=>u.kind==="enemy"&&u.health>0).sort((a,b)=>dist(h,a)-dist(h,b)||a.id.localeCompare(b.id))[0];
if(!target||!h)return R;
let t=last.t+.25;post.paths=[];post.labels=[];post.ledger=null;
post.huntPhase="followup";post.title="Kỹ năng đang hồi";post.note="Đòn thường tiếp theo chỉ là minh họa vòng săn. Không reset hồi chiêu hoặc tạo thêm receipt, không cộng vào sát thương skill.";post.t=t;R.frames.push(cp(post));
const d=dist(h,target);
if(d>B.range){
 const go=d-(B.range-.18);h.x+=(target.x-h.x)*go/d;h.y+=(target.y-h.y)*go/d;
 t+=1;post.t=t;post.huntPhase="followupMove";post.title="Tiếp cận quái còn sống";post.note="Giả định khoảng đất trống, di chuyển tới tầm đánh thường. Không dùng Bộ Pháp hay kích hoạt bonus di chuyển.";R.frames.push(cp(post));
}
if(dist(h,target)>B.range+1e-8)return R;
const wind=cp(post);wind.t=t+.25;wind.huntPhase="basicWind";wind.title="Đánh thường khi chờ hồi chiêu";wind.note="Đòn thường riêng "+B.id+" · hệ số "+pct(B.ratio)+" · tầm "+fmt(B.range,4)+". Không có hit phụ từ skill.";R.frames.push(wind);
const atk=Math.max(1,Math.min(1e9,Number(params.atk)||1000)),nominal=atk*B.ratio,debit=Math.min(target.health,nominal);
target.health-=debit;post.t=tick(wind.t+.75);post.huntPhase="basicImpact";post.title="Thương Thức Khai Môn";post.note="Đòn thường mẫu "+fmt(nominal,2)+" trước DEF, HP mẫu mất "+fmt(debit,2)+". Kết quả này tách riêng, không thuộc skill đang xem.";post.paths=[{kind:"basic",points:[[h.x,h.y],[target.x,target.y]],label:"Đánh thường"}];post.labels=[{id:target.id,text:"−"+fmt(debit,1),type:"damage"}];post.basic={id:B.id,nominal,debit,target:target.id};R.frames.push(cp(post));R.basicNominal=nominal;R.basicDebit=debit;R.basicId=B.id;
post.t+=.25;post.huntPhase="cooldown";post.title="Kết thúc lượt săn thử";post.note="Hoàn tất một lần thi triển skill và một đòn thường hợp lệ sau đó. Không mô phỏng vòng săn lặp, loot, EXP hay Save.";post.paths=[];post.labels=[];R.frames.push(cp(post));return R;
}
// Presentation-only choreography: identity, body lean, weapon angle, impact lifetime.
const CH={
 "shared.basic":["jab",.28,[-5,4,9,0],[-14,6,2,-8]],
 "shared.mobility":["dash",.48,[8,16,11,0],[-25,-42,-32,0]],
 "pha_tran_thuong.active_01":["pierce",.65,[-12,-8,15,2],[-24,-10,8,0]],
 "pha_tran_thuong.active_02":["crush",.57,[-9,-14,19,-3],[-62,-24,2,-10]],
 "pha_tran_thuong.active_03":["lunge",.39,[9,-3,22,0],[22,12,-8,0]],
 "pha_tran_thuong.active_04":["shock",.76,[-16,-19,16,5],[-48,32,-4,-18]],
 "pha_tran_thuong.ultimate":["colossus",1.12,[-22,-16,23,-7],[-68,-40,0,-20]],
 "long_thuong.active_01":["water",.62,[4,-8,9,3],[-25,30,-5,18]],
 "long_thuong.active_02":["needle",.50,[-6,5,16,0],[-36,-10,-3,-20]],
 "long_thuong.active_03":["return",.67,[5,-13,7,0],[26,-60,42,5]],
 "long_thuong.active_04":["converge",.85,[-5,-14,12,0],[-15,-70,4,0]],
 "long_thuong.ultimate":["dragon",1.02,[-12,12,20,-7],[-36,60,-9,26]],
 "ho_quan_thuong.active_01":["ward",.88,[0,-7,3,0],[65,45,72,35]],
 "ho_quan_thuong.active_02":["brace",.56,[-11,-7,14,0],[45,15,-5,37]],
 "ho_quan_thuong.active_03":["armor",.96,[4,-7,0,0],[78,-55,82,42]],
 "ho_quan_thuong.active_04":["escort",.70,[-4,-9,13,0],[35,-22,-12,35]],
 "ho_quan_thuong.ultimate":["citadel",1.24,[-8,-15,3,0],[80,65,86,50]]
};
function profile(s,tier){const key=(s.branch||"shared")+"."+s.key,p=CH[key];return p?{key,kind:p[0],life:p[1],lean:p[2],weapon:p[3],tier:s.tier||tier||"human",line:s.line||"base",id:s.id}:null}
const BUILD_ORDER={
 "pha_tran_thuong.a.1":["active_01","ultimate","active_02","active_03","active_04","mobility"],
 "pha_tran_thuong.a.2":["mobility","active_04","active_01","ultimate","active_03","active_02"],
 "pha_tran_thuong.b.1":["active_02","active_03","ultimate","active_01","active_04","mobility"],
 "pha_tran_thuong.b.2":["active_03","active_04","active_02","active_01","ultimate","mobility"],
 "long_thuong.a.1":["mobility","active_01","active_03","ultimate","active_02","active_04"],
 "long_thuong.a.2":["active_01","active_02","active_03","active_04","ultimate","mobility"],
 "long_thuong.b.1":["active_01","active_03","active_04","active_02","ultimate","mobility"],
 "long_thuong.b.2":["basic","active_03","active_04","active_01","active_02","ultimate","mobility"],
 "ho_quan_thuong.a.1":["active_01","ultimate","active_02","active_04","active_03","mobility"],
 "ho_quan_thuong.a.2":["active_03","active_01","active_02","ultimate","active_04","mobility"],
 "ho_quan_thuong.b.1":["active_03","active_02","active_04","ultimate","active_01","mobility"],
 "ho_quan_thuong.b.2":["ultimate","active_03","active_04","active_02","active_01","mobility"]
};
function mechanicalProfile(s){
 const k=s.key,b=s.b;
 if(s.branch==="pha_tran_thuong"){
  if(k==="active_01")return{slow:[.25,1.5],desc:"Xuyên tuyến · chậm 25% / 1,5s"};
  if(k==="active_02")return{armor:true,desc:"Phá giáp 12% / 4s"};
  if(k==="active_03")return{charge:true,hard:["stun",.75],desc:"Xung phong thật · choáng 0,75s"};
  if(k==="active_04")return{sweep:true,cap:b?1:3,weights:b?[1]:[1,.45,.25],hard:["push",.6],desc:"Quét 120° · đẩy lùi · cap "+(b?1:3)};
  if(k==="ultimate")return{hard:["down",1],desc:"Xuyên quân · đánh ngã 1s"};
 }
 if(s.branch==="long_thuong"){
  if(k==="active_01")return{pulses:[.6,.4],desc:"2 hit 60/40% · Hồi Lưu main"};
  if(k==="active_02")return{pulses:[.4,.35,.25],slow:[.25,1],desc:"3 hit · hit cuối làm chậm"};
  if(k==="active_03")return{retreat:.8,desc:"Đánh rồi lùi thật · claim Hồi Lưu"};
  if(k==="active_04")return{pulses:[.2,.2,.2,.4],desc:"4 hit · đòn cuối bộc phát"};
  if(k==="ultimate")return{pulses:b?[.25,.25,.5]:[1],slow:[.3,1.5],desc:b?"3 hit đơn mục tiêu · chậm":"Xuyên/chiết tuyến · chậm"};
 }
 if(s.branch==="ho_quan_thuong"){
  if(k==="active_01")return{cleanse:true,desc:"Khiên đồng đội · giải slow"};
  if(k==="active_02")return{interrupt:true,desc:"Ngắt windup thật · stagger 0,5s"};
  if(k==="active_03")return{brace:true,desc:"Khiên mình chống đẩy lùi"};
  if(k==="active_04")return{rescue:!b&&s.advanced,slow:[.35,1.5],desc:"Áp sát cứu viện · chậm 35%"};
  if(k==="ultimate")return{ward:true,desc:"Khiên · chống 1 lượt CC trên đòn hấp thụ"};
 }
 return{desc:k==="mobility"?"Bộ pháp không sát thương":"Một đòn thường"};
}
function createLive(m,params={},related=[]){
 const clamp=(x,a,b)=>Math.max(a,Math.min(b,x)),val=(x,v)=>Number.isFinite(Number(x))?Number(x):v, dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y), alive=u=>!!u&&u.health>0, point=u=>[u.x,u.y], fmt=n=>Math.round(n).toLocaleString("vi-VN"), order=(a,b)=>a.id.localeCompare(b.id);
 const compare=typeof params.rules==="string",mech=params.rules==="sm02"&&m.design&&!m.rare,arena=["pack","mixed","caster","boss","rescue","shield","moving"].includes(params.arena)?params.arena:"pack",stats={packets:0,extraHits:0,lostPulses:0,cc:0,resist:0,interrupts:0,pushes:0,ward:0,cleanse:0,armor:0,retreat:0,charge:0,ccSeconds:0,slowSeconds:0,enemyCasts:0,enemyHits:0,refund:0,rescueMoves:0};
 const rules=s=>mech?mechanicalProfile(s):{};
 const atk=clamp(val(params.atk,1000),1,1e9),hp=clamp(val(params.hp,10000),1,1e9),scalar=clamp(val(params.scalar,1),.5,2),basic=M.basic[m.tier]||M.basic.human,dt=1/30,units=[],effects=[],labels=[],log=[],ready=new Map(),visuals=[],castById={},build=BUILD_ORDER[params.build]?params.build:null;
 let t=0,acc=0,auto=true,manual=false,action=null,travel=null,receipt=null,root=0,title="Đệ tử ở giữa bầy Thanh Lang",note="Quái tuần tra, phát hiện và tấn công theo vị trí thực tế.",kills=0,deaths=0,respawns=0,casts=0,misses=0,hits=0,skillDamage=0,basicDamage=0,supportDamage=0,absorbed=0,basicReady=0,selectedReady=0;
 const make=(id,kind,x,y,max)=>{const u={id,kind,x,y,max,health:max,shield:0,home:[x,y],pose:"idle",facing:1,hitUntil:0,deathAt:0,respawn:0,pending:null,attackAt:0,evasion:0,guard:null,generation:0,hardUntil:0,hardKind:'',drUntil:0,drCount:0,slowUntil:0,slow:0,armorUntil:0,armorOwner:null,immune:false,role:'melee',def:0,spawnShield:0};units.push(u);return u};
 const hero=make("T","hero",0,.35,hp),withAllies=arena==="rescue"||!!(build&&m.branch==="ho_quan_thuong")||m.raw.effect==="guard"||m.design&&m.branch==="ho_quan_thuong"&&m.advanced&&!m.b;
 if(withAllies){const a=make("A","ally",-1.8,.55,hp),b=make("B","ally",1.8,-.65,hp);if(arena==="rescue"){a.health=hp*.45;b.health=hp*.65}}
 const homes=arena==="boss"?[[2.5,.35]]:arena==="caster"?[[-2.7,.35],[2.8,.6],[.4,2.1]]:arena==="rescue"?[[-2.9,.55],[2.8,-.65],[-2.8,2.1],[3.1,1.4]]:arena==="shield"||arena==="moving"?[[-2.7,.35],[2.8,.6],[.4,2.1],[3.5,-1.05]]:[[-3.7,.1],[-2.35,1.95],[-.9,-1.05],[1.2,1.9],[2.9,.45],[4.45,1.75],[3.5,-1.05],[-4.3,2.45]];
 homes.forEach(([x,y],i)=>{const boss=arena==="boss",e=make("E"+(i+1),"enemy",x,y,boss?Math.max(atk*50,hp*4):Math.max(atk*(arena==="caster"||arena==="rescue"?9:3.2),hp*.18));e.role=boss?"boss":arena==="caster"||arena==="rescue"&&i<2||arena==="mixed"&&i%4===0?"caster":arena==="moving"||arena==="mixed"&&i===2?"runner":"melee";e.immune=boss;e.speed=e.role==="runner"?2.4:.75+(i%3)*.16;e.def=compare?(boss?600:250):0;e.phase=i*1.81;e.attackAt=.15+i*.18;e.spawnShield=arena==="shield"?atk*3:0;e.shield=e.spawnShield});
 const enemy=()=>units.filter(u=>u.kind==="enemy"&&alive(u)),friends=()=>units.filter(u=>u.kind!=="enemy"&&alive(u)),get=id=>units.find(u=>u.id===id),near=(u,v)=>[...v].sort((a,b)=>dist(u,a)-dist(u,b)||order(a,b))[0],p=(x,y)=>({x,y}),bound=u=>u.x>=-5&&u.x<=5&&u.y>=-1.6&&u.y<=2.8;
 const support=related.filter(s=>s.active&&!s.rare&&s.id!==m.id),mod=Object.entries(m.raw.passive_modifiers||{})[0],modEligible=!m.active&&m.design&&!m.rare&&params.eligible!==false;
 const bm={id:basic.id,key:"basic",branch:"shared",tier:m.tier,raw:{effect:"damage",shape:"single_target",range:basic.range,damage_ratio:basic.ratio},cap:1,weights:[1],wind:.75,cd:basic.cd*1.5};
 if(modEligible&&mod?.[0]==="attack_speed_factor"&&(m.branch==="long_thuong"||m.branch==="pha_tran_thuong"&&!m.b))bm.cd/=1+mod[1];
 function event(a,b){title=a;note=b;log.push({t,title,note});if(log.length>36)log.shift()}
 function move(u,to,speed,gap=0){if(u.hardUntil>t)return false;if(u.slowUntil>t)speed*=1-u.slow;const n=dist(u,to),v=Math.min(Math.max(0,n-gap),speed*dt);if(v<1e-7)return false;const dx=(to.x-u.x)/n,dy=(to.y-u.y)/n;u.x=clamp(u.x+dx*v,-5,5);u.y=clamp(u.y+dy*v,-1.6,2.8);if(Math.abs(dx)>.02)u.facing=dx>0?1:-1;u.pose=u.kind==="enemy"?"run":"walk";return true}
 function fx(kind,pts){effects.push({kind,points:pts.map(a=>a.slice()),until:t+.24})}
 function show(s,origin,points,contacts=[],extra={}){const v=profile(s,m.tier);if(v)visuals.push({...v,at:t,until:t+v.life,origin:point(origin),points:points.map(a=>a.slice()),contacts:contacts.map(a=>({...a})),...extra})}
 function countCast(s){casts++;castById[s.id]=(castById[s.id]||0)+1;selectedReady=t+s.cd;manual=false}
 function buildUse(){const all=[m,...support].filter((s,i,a)=>s.active&&!s.rare&&a.findIndex(x=>x.id===s.id)===i),eligible=all.filter(s=>t+1e-8>=(ready.get(s.id)||0));let ordered=BUILD_ORDER[build].map(k=>k==="basic"?bm:eligible.find(s=>s.key===k)).filter(Boolean);
  if(m.branch==="long_thuong"&&m.b&&receipt&&receipt.expiry>t){const claim=ordered.find(s=>s.key==="active_03")||ordered.find(s=>s.key==="active_04"&&s.sink);if(claim)ordered=[claim,...ordered.filter(s=>s!==claim)]}
  for(const s of ordered){if(s.key==="basic"){if(start(s,"basic"))return true;continue}
   if(s.sink&&s.b&&s.key==="active_04"&&receipt){const a03=all.find(x=>x.key==="active_03");if(a03&&t>=(ready.get(a03.id)||0)&&dist(hero,get(receipt.id)||hero)<=a03.raw.range)continue}
   if(s.raw.effect==="guard"){const u=guardTarget(s);if(!u||u.shield>0&&(u.guard?.expiry-t>1.0))continue}
   if(start(s,"skill"))return true
  }return false
 }
 function label(u,text,type="damage"){labels.push({id:u.id,text,type,x:u.x,y:u.y,at:t,until:t+.8})}
 function threat(u){return Math.min(Infinity,...enemy().filter(e=>e.pending?.id===u.id&&e.pending.due>t).map(e=>e.pending.due))}
 function relay(u){const g=u.guard;if(!g?.relay||g.transfers||!u.shield||g.expiry<=t)return;const own=threat(u);if(!Number.isFinite(own))return;const v=friends().filter(a=>a!==u&&dist(hero,a)<=g.range&&a.shield<=0&&u.shield<=.8*a.max&&threat(a)<own).sort((a,b)=>threat(a)-threat(b)||a.health/a.max-b.health/b.max||order(a,b))[0];if(!v)return;v.shield=u.shield;u.shield=0;u.guard=null;v.guard=g;g.transfers=1;fx("transfer",[point(u),point(v)]);label(v,"Chuyển khiên","good");event("Thương bích chuyển khiên","Chuyển toàn bộ dư, một lần, giữ root và expiry; đích có đòn cam kết sớm hơn nguồn.")}
 function legalMove(u,goal,max,exclude=null){const n=dist(u,goal);if(n<1e-7||max<=0)return 0;const amount=Math.min(n,max),dx=(goal.x-u.x)/n,dy=(goal.y-u.y)/n;let moved=0;while(moved+1e-7<amount){const q=Math.min(.1,amount-moved),pt={x:u.x+dx*q,y:u.y+dy*q};if(!bound(pt)||units.some(v=>v!==u&&v!==exclude&&alive(v)&&dist(pt,v)<.38&&dist(pt,v)<dist(u,v)))break;u.x=pt.x;u.y=pt.y;moved+=q}return moved}
 function cc(u,type,value,origin,offensive=true,sourceBoss=false){
 const deny=()=>{if(offensive){stats.resist++;label(u,"Kháng CC","bad");event("Kháng CC",u.id+" · "+type)}return false};
 if(!alive(u)||u.immune||type==="push"&&u.guard?.brace&&u.shield>0&&!sourceBoss)return deny();
 if(type==="interrupt"&&(!u.pending||u.pending.due<=t||!u.pending.interruptible))return false;
 const n=u.drUntil>t?u.drCount:0;if(n>=2)return deny();const factor=n===1?.5:1;
 if(type==="push"){if(legalMove(u,extend(origin,u,dist(origin,u)+value*factor),value*factor)<.01)return deny();if(offensive)stats.pushes++}
 else{const dur=Math.floor(value*factor*4+1e-8)/4;if(dur<=0||u.hardUntil>=t+dur-1e-8)return deny();const interrupted=!!u.pending||u===hero&&!!(action||travel);u.hardUntil=t+dur;u.hardKind=type;u.pending=null;u.attackAt=Math.max(u.attackAt,t+dur+.2);if(u===hero){if(action?.rule?.pulses)stats.lostPulses+=Math.max(0,action.rule.pulses.length-action.pulse)*(action.chosen.rank?.length||1);action=null;travel=null;manual=false}if(offensive&&interrupted)stats.interrupts++}
 if(n===0)u.drUntil=t+6;u.drCount=n+1;if(offensive)stats.cc++;
 label(u,type==="push"?"Đẩy lùi":type==="down"?"Đánh ngã":type==="interrupt"?"Ngắt chiêu":"Choáng","bad");event(type==="interrupt"?"Ngắt thi pháp":type==="push"?"Đẩy lùi":type==="down"?"Đánh ngã":"Choáng",u.id+" · "+(n===1?"DR 50%":"100%"));return true
 }
 function slow(u,mag,duration,offensive=true){if(u.immune){if(offensive){stats.resist++;label(u,"Kháng chậm","bad")}return false}if(u.slowUntil>t&&u.slow>=mag)return false;u.slow=mag;u.slowUntil=t+duration;label(u,"Chậm "+Math.round(mag*100)+"%","bad");return true}
 function damage(u,n,kind,incoming=null){if(!alive(u)||!(n>0))return{hp:0,shield:0};if(u.kind==="enemy"&&u.def)n*=1000/(1000+u.def*(u.armorUntil>t?.88:1));const a=Math.min(u.shield,n),b=Math.min(u.health,n-a);u.shield-=a;u.health-=b;u.hitUntil=t+.18;if(u.guard){u.guard.absorbed+=a;absorbed+=a}if(b>0)label(u,"−"+fmt(b));if(a>0)label(u,"−"+fmt(a)+" khiên","shield");if(kind==="skill")skillDamage+=b;if(kind==="basic")basicDamage+=b;if(kind==="support")supportDamage+=b;
 if(u.health<=1e-7){u.health=0;u.shield=0;u.guard=null;u.pending=null;u.pose="die";u.deathAt=t;u.respawn=t+(u.kind==="enemy"?3.2:3.5);if(u.kind==="enemy")kills++;else if(u===hero){deaths++;action=null;travel=null;receipt=null;manual=false;event("Đệ tử bị hạ","Hồi sinh sandbox sau 3,5s; không ghi thương thế hoặc Save.")}}else{if(incoming?.hard&&(a>0||b>0)){if(mech&&a>0&&u.guard?.ward&&!incoming.boss){u.guard.ward=false;stats.ward++;label(u,"Chặn CC","good");event("Thương bích chặn CC",u.id+" · hấp thụ thật")}else cc(u,incoming.hard[0],incoming.hard[1],incoming.origin,false,incoming.boss)}if(incoming?.slow&&(a>0||b>0))slow(u,...incoming.slow,false);if(a>0)relay(u)}return{hp:b,shield:a}}
 function extend(a,b,n){const d=dist(a,b);return d>1e-8?p(a.x+(b.x-a.x)*n/d,a.y+(b.y-a.y)*n/d):p(a.x+n,a.y)}
 function line(a,b,us){const dx=b.x-a.x,dy=b.y-a.y,n=dist(a,b);if(n<1e-8)return [];return us.map(u=>({u,d:((u.x-a.x)*dx+(u.y-a.y)*dy)/n,w:Math.abs((u.x-a.x)*dy-(u.y-a.y)*dx)/n})).filter(z=>z.d>=0&&z.d<=n+1e-8&&z.w<=.85).sort((a,b)=>a.d-b.d||order(a.u,b.u)).map(z=>z.u)}
 function aim(s,preferred){const origin=p(hero.x,hero.y),all=enemy(),targets=all.filter(u=>dist(origin,u)<=s.raw.range);if(!targets.length)return null;
 const rule=rules(s);
 if(rule.sweep){const arc=(u,v)=>{const n=dist(origin,u),d=dist(origin,v);return n<=s.raw.range&&n>1e-7&&d>1e-7&&((u.x-origin.x)*(v.x-origin.x)+(u.y-origin.y)*(v.y-origin.y))/(n*d)>=.5-1e-8};let opts=targets.map(v=>({origin,id:v.id,sweepDir:p(v.x,v.y),rank:[v,...targets.filter(u=>u!==v&&arc(u,v)).sort((a,b)=>dist(origin,a)-dist(origin,b)||order(a,b))].slice(0,rule.cap).map(u=>u.id)}));if(preferred&&opts.some(a=>a.id===preferred))opts=opts.filter(a=>a.id===preferred);opts.sort((a,b)=>b.rank.length-a.rank.length||dist(origin,get(a.id))-dist(origin,get(b.id))||a.id.localeCompare(b.id));return opts[0]}
 if(s.raw.shape!=="line")return{origin,id:(targets.find(u=>u.id===preferred)||near(hero,targets)).id};
 let opts=targets.map(u=>{const end=extend(origin,u,s.raw.range),us=line(origin,end,all).slice(0,s.cap);return{origin,id:u.id,path:[origin,end],rank:us.map(a=>a.id),count:us.length,value:us.reduce((n,a,i)=>n+Math.min(a.health,atk*s.raw.damage_ratio*(s.weights[i]??1)),0)}});
 if(preferred&&opts.some(a=>a.id===preferred))opts=opts.filter(a=>a.id===preferred);
 const countFirst=s.fall||s.bend||s.design&&s.branch==="pha_tran_thuong"&&!s.b&&s.key==="active_01";
 opts.sort((a,b)=>(countFirst?b.count-a.count||b.value-a.value:0)||dist(origin,get(a.id))-dist(origin,get(b.id))||a.id.localeCompare(b.id));let best=opts[0];
 if(s.bend){const bends=[];for(const a of targets){const l1=dist(origin,a);if(l1<.3||l1>=7.56)continue;for(const b of targets){if(a===b)continue;const l2=dist(a,b);if(l2<.3||l1+l2>7.56||((a.x-origin.x)*(b.x-a.x)+(a.y-origin.y)*(b.y-a.y))/(l1*l2)<Math.cos(Math.PI/4))continue;const x=p(a.x,a.y),y=p(b.x,b.y);if(!bound(x)||!bound(y))continue;const first=line(origin,x,all),second=line(x,y,all).filter(u=>!first.includes(u)),rank=[...first,...second].slice(0,s.cap);if(rank.length>best.count)bends.push({origin,id:a.id,anchor:a.id,path:[origin,x,y],rank:rank.map(u=>u.id),count:rank.length,value:rank.reduce((n,u)=>n+Math.min(u.health,atk*s.raw.damage_ratio),0)})}}bends.sort((a,b)=>b.count-a.count||b.value-a.value||a.id.localeCompare(b.id));if(bends.length)best=bends[0]}
 return best}
 function prefer(s){if(mech&&s.branch==="pha_tran_thuong"&&s.b&&s.key==="active_03"){const a=enemy().filter(u=>u.armorUntil>t&&u.armorOwner==="T"&&dist(hero,u)<=s.raw.range);if(a.length)return near(hero,a).id}if(mech&&rules(s).interrupt){const a=enemy().filter(e=>e.pending?.interruptible&&e.pending.due>t+s.wind&&dist(hero,e)<=s.raw.range).sort((a,b)=>(get(b.pending.id)?.kind==="ally"?1:0)-(get(a.pending.id)?.kind==="ally"?1:0)||a.pending.due-b.pending.due);if(a.length)return a[0].id}if(s.sink&&s.b&&receipt&&receipt.expiry>t)return receipt.id;if(s.design&&s.branch==="ho_quan_thuong"&&s.advanced&&!s.b)return enemy().filter(e=>get(e.pending?.id)?.kind==="ally").sort((a,b)=>a.pending.due-b.pending.due||order(a,b))[0]?.id;return null}
 function guardTarget(s){if(s.self)return hero;const f=friends().filter(u=>u!==hero&&dist(hero,u)<=s.raw.range);return f.sort((a,b)=>{const ta=threat(a),tb=threat(b);return(s.design&&s.advanced&&!s.b&&s.key==="active_01"?(ta>t+s.wind?ta:Infinity)-(tb>t+s.wind?tb:Infinity):0)||a.health/a.max-b.health/b.max||order(a,b)})[0]}
 function start(s,kind){if(!alive(hero)||hero.hardUntil>t||action||travel||t+1e-8<(kind==="basic"?basicReady:ready.get(s.id)||0))return false;
 if(s.raw.effect==="mobility"){const target=near(hero,enemy().filter(u=>dist(hero,u)>basic.range+.2&&dist(hero,u)<=Math.min(7.76,s.raw.range)));if(!target)return false;const goal=extend(target,hero,basic.range-.15);if(!bound(goal))return false;travel={goal,s,from:point(hero),began:t};hero.evasion=t+.35;ready.set(s.id,t+s.cd);if(kind==="skill")countCast(s);event("Bộ pháp","Đi tới vị trí hợp lệ theo đường thực; không teleport, không sát thương.");return true}
 let chosen;if(s.raw.effect==="guard"){const u=guardTarget(s);if(!u)return false;chosen={id:u.id,origin:p(hero.x,hero.y)}}else chosen=aim(s,prefer(s));if(!chosen)return false;
 action={s,kind,chosen,began:t,due:t+Math.max(dt,s.wind)};
 if(mech&&s.raw.effect==="damage"&&s.key!=="basic"){const q=rules(s),target=get(chosen.id);if(s.branch==="long_thuong"&&(q.pulses?.length||0)>1&&s.cap===1)chosen.rank=[chosen.id];chosen.rank=chosen.rank||[chosen.id];chosen.generations=Object.fromEntries(chosen.rank.map(id=>[id,get(id)?.generation]));action.rule=q;action.pulse=0;action.contacts=0;action.positive=new Set();action.primaryUsed=false;
 if(q.charge||q.rescue&&get(target.pending?.id)?.kind==="ally"){const d=dist(hero,target),len=q.charge?Math.max(0,d-.68):Math.min(2,Math.max(0,d-.9));if(len>0){action.goal=extend(hero,target,len);action.due=Math.max(action.due,t+len/5+.08)}}
 if(s.sink&&s.b&&receipt?.id===chosen.id&&receipt.expiry>t){const a03=[m,...support].find(x=>x.key==="active_03");if(s.key==="active_03"||s.key==="active_04"&&a03&&(ready.get(a03.id)||0)>=receipt.expiry){action.claim={...receipt};receipt=null}}
 }hero.pose=kind==="basic"?"attack":"cast";hero.facing=get(chosen.id).x>=hero.x?1:-1;if(kind==="basic")basicReady=t+s.cd;else ready.set(s.id,t+s.cd);if(kind==="skill")countCast(s);return true}
 function resolve({s,kind,chosen}){const target=get(chosen.id);
 if(s.raw.effect==="guard"){if(!alive(target)||dist(hero,target)>s.raw.range){if(kind==="skill")misses++;event("Bảo hộ hụt","Mục tiêu không còn hợp lệ tại release, không đổi người nhận.");return}const capacity=s.design?Math.min(.8*target.max,hp*s.raw.guard_capacity_ratio*scalar):hp*s.raw.guard_capacity_ratio,expiry=t+s.raw.duration;if(target.shield>0&&(!s.design||target.shield>=capacity||target.guard?.expiry>expiry)){event("Giữ khiên cũ","Không chồng hoặc gia hạn khiên khi không đủ điều kiện.");return}target.shield=capacity;target.guard={id:++root,initial:capacity,absorbed:0,expiry,transfers:0,relay:s.relay,range:s.raw.range,visual:profile(s,m.tier)?.kind,ward:!!rules(s).ward,brace:!!rules(s).brace};if(rules(s).cleanse&&target.slowUntil>t){target.slowUntil=0;target.slow=0;stats.cleanse++;label(target,"Giải chậm","good")}show(s,hero,[point(target)],[{id:target.id,x:target.x,y:target.y,shield:true}],{guard:true});label(target,"+"+fmt(capacity)+" khiên","good");event("Bảo hộ "+target.id,"Khiên "+fmt(capacity)+" từ exact ID; thời hạn "+s.raw.duration+"s.");return}
 const path=chosen.path;let us=[],ranks=[],count=0,total=0,main=false,anchor=false,contacts=[],kindFX=s.key==="basic"?"basic":path?"thrust":"strike";
 if(!path){if(alive(target)&&dist(hero,target)<=s.raw.range)us=[target];ranks=[0]}else{const first=line(path[0],path[1],enemy());if(s.fall){us=chosen.rank.map(get).filter(u=>first.includes(u));ranks=us.map(u=>chosen.rank.indexOf(u.id))}else{us=first.slice(0,s.cap);ranks=us.map((_,i)=>i)}}
 function hit(u,rank){const result=damage(u,atk*s.raw.damage_ratio*(s.weights[rank]??1),kind);if(result.hp||result.shield){count++;total+=result.hp;contacts.push({id:u.id,x:u.x,y:u.y,shield:result.hp===0&&result.shield>0})}if(u.id===chosen.id){main=result.hp>0;if(u.id===chosen.anchor)anchor=main}}
 us.forEach((u,i)=>hit(u,ranks[i]));if(path?.length===3&&anchor&&count<s.cap){const seen=new Set(us.map(u=>u.id));line(path[1],path[2],enemy()).filter(u=>!seen.has(u.id)).slice(0,s.cap-count).forEach((u,i)=>hit(u,count+i));kindFX="bend"}
 show(s,hero,path?path.slice(0,path.length===3&&!anchor?2:path.length).map(point):target?[point(hero),point(target)]:[point(hero)],contacts,{bend:kindFX==="bend",miss:!count});
 if(s.receipt&&s.b&&main&&(!receipt||receipt.expiry<=t)){receipt={id:chosen.id,expiry:t+3};label(hero,"Hồi Lưu 3s","good")}
 if(s.sink&&s.b&&receipt?.id===chosen.id&&receipt.expiry>t&&main){const a03=support.find(x=>x.key==="active_03");if(s.key==="active_03"||s.key==="active_04"&&a03&&(ready.get(a03.id)||0)>=receipt.expiry){receipt=null;label(hero,"Claim · feedback HOLD","good")}}
 if(kind==="skill"){hits+=count;if(!count){misses++;event("Kỹ năng hụt",s.name+" · mục tiêu rời tầm/tuyến hoặc đã chết; CD vẫn chạy.")}else event(s.name,count+"/"+s.cap+" mục tiêu · "+fmt(total)+" HP thực mất"+(s.wait?" · guard provenance HOLD, timing thường":"")+(s.bend&&path?.length===3&&!anchor?" · neo không mất HP, hủy đoạn hai":""))}
 }
 function resolveMechanical(a){const {s,kind,chosen,rule:q}=a,sequence=q.pulses||[1],weight=sequence[a.pulse],final=a.pulse===sequence.length-1,target=get(chosen.id),contacts=[],path=chosen.path,origin=chosen.origin;let anchor=false,count=0,total=0;
 const eligible=u=>alive(u)&&u.generation===chosen.generations[u.id];
 const inArc=u=>{const n=dist(origin,u),d=dist(origin,chosen.sweepDir);return n<=s.raw.range&&n>1e-7&&d>1e-7&&((u.x-origin.x)*(chosen.sweepDir.x-origin.x)+(u.y-origin.y)*(chosen.sweepDir.y-origin.y))/(n*d)>=.5-1e-8};
 for(const [i,id] of chosen.rank.entries()){const u=get(id);let ok=eligible(u);
 if(ok){if(q.charge)ok=id===chosen.id&&dist(hero,u)<=1.12;else if(q.sweep)ok=inArc(u);else if(path){const first=line(path[0],path[1],[u]).includes(u),second=path.length===3&&anchor&&line(path[1],path[2],[u]).includes(u);ok=first||second;if(s.cap===1&&s.branch==="long_thuong"&&line(path[0],path[1],enemy())[0]!==u)ok=false}else ok=dist(hero,u)<=s.raw.range}
 if(!ok){if(sequence.length>1)stats.lostPulses++;continue}
 const d=damage(u,atk*s.raw.damage_ratio*weight*((q.weights||s.weights)[i]??1),kind);if(!d.hp&&!d.shield){if(sequence.length>1)stats.lostPulses++;continue}
 count++;total+=d.hp;contacts.push({id:u.id,x:u.x,y:u.y,shield:!d.hp});if(kind==="skill"||kind==="support"){stats.packets++;if(a.pulse>0)stats.extraHits++}
 if(id===chosen.anchor)anchor=d.hp>0;
 if(d.hp>0){const first=!a.positive.has(id);a.positive.add(id);
 if(q.armor&&first&&!u.immune&&u.armorUntil<=t&&alive(u)){u.armorUntil=t+4;u.armorOwner="T";stats.armor++;label(u,"DEF −12%","bad")}else if(q.armor&&u.immune){stats.resist++}
 if(q.slow&&final&&alive(u))slow(u,...q.slow);
 if(q.hard&&!a.primaryUsed&&(q.sweep?id===chosen.id:true)){a.primaryUsed=true;if(alive(u))cc(u,...q.hard,hero)}
 if(q.interrupt&&first&&alive(u)){if(u.immune){stats.resist++;label(u,"Kháng ngắt","bad")}else cc(u,"interrupt",.5,hero)}
 if(s.receipt&&s.b&&id===chosen.id&&first&&alive(u)&&(!receipt||receipt.expiry<=t)){receipt={id,expiry:t+3,generation:u.generation};label(hero,"Hồi Lưu 3s","good")}
 if(final&&a.claim?.id===id&&a.claim.generation===u.generation&&a.claim.expiry>t&&s.key==="active_03"){const rem=Math.max(0,(ready.get(s.id)||0)-t);if(rem>0){ready.set(s.id,t+rem*.9);if(s.id===m.id)selectedReady=t+rem*.9;stats.refund++;label(hero,"Hồi chiêu −10%","good")}}
 }
 }
 a.contacts+=count;if(kind==="skill")hits+=count;
 show(s,hero,path?path.slice(0,path.length===3&&!anchor?2:path.length).map(point):target?[point(hero),point(target)]:[point(hero)],contacts,{bend:path?.length===3&&anchor,miss:!count});
 if(q.retreat&&final&&count&&target&&dist(hero,target)>.01){if(legalMove(hero,extend(target,hero,dist(target,hero)+q.retreat),q.retreat)>0){stats.retreat++;label(hero,"Hồi thương · lùi","good")}}
 if(final){if(kind==="skill"&&!a.contacts)misses++;event(s.name,(sequence.length>1?"Nhịp "+(a.pulse+1)+"/"+sequence.length+" · ":"")+count+" trúng · "+fmt(total)+" HP"+(a.claim&&s.key==="active_04"?" · payoff HOLD":""));return true}
 event(s.name,"Nhịp "+(a.pulse+1)+"/"+sequence.length+" · "+count+" trúng · "+fmt(total)+" HP");a.pulse++;a.due+=.25;return false
 }
 function tick(){t+=dt;if(receipt&&(receipt.expiry<=t||!alive(get(receipt.id))||receipt.generation!==undefined&&get(receipt.id).generation!==receipt.generation))receipt=null;
 if(compare)for(const e of enemy()){if(e.hardUntil>t)stats.ccSeconds+=dt;if(e.slowUntil>t)stats.slowSeconds+=dt}
 for(const u of units){u.pose=alive(u)?"idle":"die";if(u.guard&&u.guard.expiry<=t){u.guard=null;u.shield=0}if(!alive(u)&&t>=u.respawn){[u.x,u.y]=u.home;u.health=u.max;u.shield=u.spawnShield;u.guard=null;u.pending=null;u.generation++;u.hardUntil=u.drUntil=u.slowUntil=u.armorUntil=0;u.drCount=0;u.slow=0;u.armorOwner=null;u.attackAt=t+.5;u.pose="idle";if(u.kind==="enemy")respawns++;else if(u===hero){ready.clear();basicReady=selectedReady=t;event("Đệ tử hồi sinh","Bãi săn tiếp tục, không đặt lại quái.")}}}
  for(const e of enemy()){if(e.hardUntil>t){e.pose="idle";continue}const ranged=e.role==="caster",boss=e.role==="boss",reach=ranged?3.8:boss?1.8:.96,preferred=arena==="rescue"?friends().filter(a=>a.kind==="ally"):[],pool=preferred.length?preferred:friends();
 if(e.pending){e.pose="attack";if(t>=e.pending.due){const a=get(e.pending.id),cast=e.pending;e.pending=null;e.attackAt=t+(ranged?1.8:1.35);if(alive(a)&&a.generation===cast.generation&&dist(e,a)<=reach&&t>=a.evasion){let n=hp*(ranged?.045:boss?.075:.018);if(a===hero&&modEligible&&mod?.[0]==="guard_factor"&&(m.branch==="ho_quan_thuong"||m.branch==="pha_tran_thuong"&&m.key==="passive_05"))n*=1-mod[1];damage(a,n,"enemy",ranged?{hard:["stun",.75],slow:[.2,1],origin:e,boss:false}:boss?{hard:["push",.7],origin:e,boss:true}:null);if(ranged)stats.enemyHits++;fx("hit",[point(e),point(a)])}}continue}
 const a=near(e,pool);if(!a)continue;const gap=ranged?2.35:boss?1.35:.62;if(e.role==="runner"&&dist(e,a)<2.2){if(legalMove(e,extend(a,e,dist(a,e)+1),e.speed*(e.slowUntil>t?1-e.slow:1)*dt)>0)e.pose="run";continue}
 if(dist(e,a)<=(ranged?5:boss?8:3.75)){if(dist(e,a)>reach*.82)move(e,a,e.speed,gap);else if(t>=e.attackAt){e.pending={id:a.id,generation:a.generation,due:t+(ranged?1.55:boss?1.15:.46),interruptible:ranged||!boss};if(ranged)stats.enemyCasts++;e.pose="attack";e.facing=a.x>=e.x?1:-1}}
 else move(e,p(e.home[0]+.7*Math.cos(t*.62+e.phase),e.home[1]+.55*Math.sin(t*.78+e.phase)),.47,.05)
 }
 for(const a of friends().filter(u=>u!==hero)){if(a.hardUntil>t)continue;const e=near(a,enemy());if(!e)continue;if(a.pending){a.pose="attack";if(t>=a.pending.due){const u=get(a.pending.id);a.pending=null;a.attackAt=t+basic.cd*1.5;if(alive(u)&&dist(a,u)<=basic.range){damage(u,atk*basic.ratio*.55,"ally");fx("basic",[point(a),point(u)])}}}else if(dist(a,e)>basic.range*.82)move(a,e,.9,basic.range*.72);else if(t>=a.attackAt){a.pending={id:e.id,due:t+.75};a.pose="attack";a.facing=e.x>=a.x?1:-1}}
 if(alive(hero)&&hero.hardUntil<=t){if(travel){if(!move(hero,travel.goal,4.1,.02)||dist(hero,travel.goal)<.035){show(travel.s,{x:travel.from[0],y:travel.from[1]},[travel.from,point(hero)]);travel=null;event("Bộ pháp hoàn tất","Đã di chuyển thật đến tọa độ mục tiêu.")}}else if(action){hero.pose=action.kind==="basic"?"attack":"cast";if(action.goal){const moved=legalMove(hero,action.goal,5*(hero.slowUntil>t?1-hero.slow:1)*dt,get(action.chosen.id));if(moved>0){hero.pose="walk";if(!action.moved){action.moved=true;if(action.rule.charge)stats.charge++;else stats.rescueMoves++}}}if(t>=action.due){const a=action;if(a.rule){if(resolveMechanical(a))action=null}else{action=null;resolve(a)}}}else{const want=m.active&&(auto||manual),a=near(hero,enemy());let used=!!(build&&want&&buildUse());if(!build&&want&&m.sink&&m.b&&!receipt){const s=support.find(x=>x.key==="active_01");used=!!s&&start(s,"support")}if(!build&&!used&&want&&m.key==="active_04"&&m.sink&&receipt){const s=support.find(x=>x.key==="active_03");used=!!s&&start(s,"support")}if(!used&&want&&!build)used=start(m,"skill");if(!build&&!used&&want&&m.receipt&&m.b&&receipt){const s=support.find(x=>x.key==="active_03");used=!!s&&start(s,"support")}if(!used&&a){const gap=(want&&t>=selectedReady&&m.raw.effect==="damage"?Math.min(basic.range,m.raw.range):basic.range)*.8;if(dist(hero,a)>gap)move(hero,a,1.65,gap);else if(!(m.key==="basic"&&want))start(bm,"basic")}}}
 const us=units.filter(alive);for(let i=0;i<us.length;i++)for(let j=i+1;j<us.length;j++){const a=us[i],b=us[j],n=dist(a,b);if(n>=.46)continue;const dx=n>1e-6?(b.x-a.x)/n:1,dy=n>1e-6?(b.y-a.y)/n:0,q=(.46-n)*.5;if(!(a===hero&&(action||travel))&&!a.pending&&a.hardUntil<=t){a.x=clamp(a.x-dx*q,-5,5);a.y=clamp(a.y-dy*q,-1.6,2.8)}if(!(b===hero&&(action||travel))&&!b.pending&&b.hardUntil<=t){b.x=clamp(b.x+dx*q,-5,5);b.y=clamp(b.y+dy*q,-1.6,2.8)}}
 }
 function advance(seconds){if(m.rare)return;acc+=clamp(val(seconds,0),0,3);while(acc+1e-8>=dt){tick();acc-=dt}while(effects.length&&effects[0].until<=t)effects.shift();while(labels.length&&labels[0].until<=t)labels.shift();for(let i=visuals.length-1;i>=0;i--)if(visuals[i].until<=t)visuals.splice(i,1)}
 function snapshot(){const current=action?{...profile(action.s,m.tier),progress:clamp((t-action.began)/Math.max(dt,action.due-action.began),0,1),origin:point(hero),aim:action.chosen.path?.map(point)||[point(hero),point(get(action.chosen.id)||hero)]}:travel?{...profile(travel.s,m.tier),progress:clamp(dist({x:travel.from[0],y:travel.from[1]},hero)/Math.max(dt,dist({x:travel.from[0],y:travel.from[1]},travel.goal)),0,1),origin:travel.from,aim:[travel.from,point(hero)]}:null;
 return{build,mechanics:mech,arena,totalEnemies:homes.length,stats:{...stats},castById:{...castById},cooldowns:build?[m,...support].filter(s=>s.active&&!s.rare).map(s=>({id:s.id,key:s.key,cd:Math.max(0,(ready.get(s.id)||0)-t)})):[],motion:current,choreography:visuals.map(v=>({...v,age:clamp((t-v.at)/v.life,0,1)})),receiptTarget:receipt?.id||null,t,title:m.rare?"RARE HOLD":title,note:m.rare?"Chỉ đọc exact ID, không chạy chiến đấu.":note,live:true,huntPhase:"live",units:units.filter(u=>alive(u)||t-u.deathAt<.65).map(u=>({id:u.id,kind:u.kind,x:u.x,y:u.y,max:u.max,health:u.health,shield:u.shield,pose:u.pose,facing:u.facing,hit:t<u.hitUntil,guardVisual:u.guard?.visual||null,role:u.role,immune:u.immune,hard:Math.max(0,u.hardUntil-t),hardKind:u.hardKind,slow:u.slowUntil>t?u.slow:0,armor:u.armorUntil>t,casting:u.pending?.interruptible&&u.role==="caster"?Math.max(0,u.pending.due-t):0,ward:!!u.guard?.ward})),paths:effects.filter(e=>e.until>t).map(e=>({kind:e.kind,points:e.points})),labels:labels.filter(l=>l.until>t).map(l=>({...l,age:(t-l.at)/.8})),cd:Math.max(0,selectedReady-t),kills,deaths,respawns,casts,misses,skillHits:hits,skillDamage,basicDamage,otherDamage:supportDamage,absorbed,alive:enemy().length,heroHP:hero.health,heroMax:hero.max,pose:hero.pose,receipt:receipt?Math.max(0,receipt.expiry-t):0,log:log.slice(-8)}}
 return{advance,snapshot,requestCast(){if(m.active&&!m.rare&&alive(hero))manual=true},setAuto(v){auto=!!v},playable:!m.rare,model:m};
}
// Effects follow actual cast / resolved-contact geometry. No extra hits, AoE, push or debuff.
function drawChoreography(c,v,X,Y){
 const a=v.age??0,q=Math.max(0,1-a),stage=v.tier==="divine"?3:v.tier==="immortal"?2:1,L=v.line==="b",K=v.kind,metal=v.key.startsWith("pha"),water=v.key.startsWith("long"),guard=v.key.startsWith("ho"),col=metal?"#ffc465":water?"#82e8ff":guard?"#7fffd1":"#e8e8bd",white="#fff7d9";
 const P=z=>[X(z[0]),Y(z[1])-42],O=P(v.origin),pts=v.points.map(P),end=pts.at(-1)||O,dx=end[0]-O[0],dy=end[1]-O[1],len=Math.hypot(dx,dy)||1,U=[dx/len,dy/len],N=[-U[1],U[0]],at=(s,w=0)=>[O[0]+U[0]*s+N[0]*w,O[1]+U[1]*s+N[1]*w],r=8+stage*3,w=(L?.78:1)*(1+stage*.15);
 const line=(pp,width=3,color=col,alpha=1)=>{if(pp.length<2)return;c.save();c.strokeStyle=color;c.globalAlpha=q*alpha;c.lineWidth=width;c.lineCap="round";c.lineJoin="round";c.beginPath();pp.forEach(([x,y],i)=>i?c.lineTo(x,y):c.moveTo(x,y));c.stroke();c.restore()};
 const poly=(pp,color=col,alpha=1)=>{c.save();c.fillStyle=color;c.globalAlpha=q*alpha;c.beginPath();pp.forEach(([x,y],i)=>i?c.lineTo(x,y):c.moveTo(x,y));c.closePath();c.fill();c.restore()};
 const arc=(p,rx,ry,from,to,width=2,color=col,alpha=1)=>{c.save();c.strokeStyle=color;c.globalAlpha=q*alpha;c.lineWidth=width;c.beginPath();c.ellipse(p[0],p[1],Math.max(1,rx),Math.max(1,ry),0,from,to);c.stroke();c.restore()};
 const ring=(p,rx,ry,width=2,color=col,alpha=1)=>arc(p,rx,ry,0,Math.PI*2,width,color,alpha);
 const ray=(from,to,width=2,color=col,alpha=1)=>line([from,to],width,color,alpha);
 const shape=(p,rx,ry,sides,rot=0)=>Array.from({length:sides+1},(_,i)=>[p[0]+Math.cos(rot+i*Math.PI*2/sides)*rx,p[1]+Math.sin(rot+i*Math.PI*2/sides)*ry]);
 const contacts=v.contacts.map(z=>[X(z.x),Y(z.y)-39,z.shield]);
 const target=contacts[0]||end,reach=len,base=Math.max(10,reach-45);
 c.save();c.shadowColor=col;c.shadowBlur=stage===3?11:5;
 if(v.miss){line([O,at(Math.min(len,45),-6),at(Math.min(len,65),0)],2,col,.4);c.restore();return}
 switch(K){
 case "jab":poly([at(9,-4),at(reach,0),at(9,4)],white,.86);break;
 case "dash":for(let i=1;i<=4+stage;i++){const f=i/(5+stage),p=at(len*f);line([[p[0]-U[0]*30,p[1]-U[1]*30],[p[0],p[1]]],3+i*.7,col,.5*(1-f/2))}break;
 case "pierce":poly([at(0,-5),at(base,-12*w),at(reach,0),at(base,12*w),at(0,5)],col,.68);ray(O,at(reach),3,white);for(let i=0;i<stage;i++){ray(at(15,-(15+i*9)*w),at(reach*.85,-(9+i*7)*w),2,col,.58);ray(at(15,(15+i*9)*w),at(reach*.85,(9+i*7)*w),2,col,.58)}break;
 case "crush":line([at(5),at(reach)],7,col,.8);for(let i=0;i<stage+2;i++){const rr=10+i*7+a*16;line(shape(target,rr,rr,4,Math.PI/4),2,col,.8-i*.12)}poly([at(base,-14),at(reach,0),at(base,14)],white,.9);break;
 case "lunge":poly([at(0,-9),at(reach,0),at(0,9),at(20,0)],white,.8);for(let i=0;i<3+stage;i++){const z=18+i*9;ray(at(-z,-9-i*3),at(15,-9-i*3),2,col,.5)}break;
 case "shock":ray(O,at(reach),4,white,.8);for(let i=0;i<2+stage;i++){const x=at(reach*(.43+i*.13)),rr=(18+i*7+a*19)*w;arc(x,rr,rr*.7,-1.15,1.15,4,col,.9-i*.1)}break;
 case "colossus":{const h=22*w;poly([at(0,-h*.3),at(reach*.68,-h),at(reach,0),at(reach*.68,h),at(0,h*.3)],col,.76);poly([at(0,-3),at(reach*.78,-h*.28),at(reach,0),at(reach*.78,h*.28),at(0,3)],white,.94);for(let i=0;i<stage+1;i++){const p=at(reach*(.25+i*.17));ring(p,12+i*6,24+i*9,2,col,.55);ray(at(reach*.3,-h*(1.3+i*.35)),at(reach*.78,-h*.65),2,col,.5);ray(at(reach*.3,h*(1.3+i*.35)),at(reach*.78,h*.65),2,col,.5)}}break;
 case "water":{const waves=Array.from({length:17},(_,i)=>at(reach*i/16,Math.sin(i*Math.PI/4)*9*w));line(waves,4,col,.9);line(waves,1.6,white,.92);for(const p of contacts)for(let i=0;i<stage+1;i++)ring(p,9+i*7+a*10,6+i*4+a*7,2,col,.65)}break;
 case "needle":ray(at(0),at(reach),2,white);for(let i=0;i<stage+2;i++){ray(at(i*6,-6-i*5),at(reach*.86,-2-i*2),1.7,col,.76);ray(at(i*6,6+i*5),at(reach*.86,2+i*2),1.7,col,.76)}poly([at(base,-5),at(reach,0),at(base,5)],white,.9);break;
 case "return":{const pp=Array.from({length:25},(_,i)=>{const f=i/24;return at(reach*Math.sin(Math.PI*f),Math.sin(2*Math.PI*f)*24*w)});line(pp,5,col,.86);line(pp,1.8,white,.95);for(let i=0;i<stage;i++)arc(O,20+i*9+a*9,14+i*6,0,Math.PI*1.6,2,col,.72)}break;
 case "converge":for(let i=0;i<stage+3;i++){const k=(i-(stage+2)/2)*16*w;line([at(0,k),at(reach*.45,k*.6),at(reach,0)],2.5,col,.75)}poly(shape(target,13+a*8,13+a*8,4,Math.PI/4),white,.8);ring(target,21+a*15,21+a*15,2,col,.7);break;
 case "dragon":{const path=pts.length>1?pts:[O,end];for(let j=1;j<path.length;j++){const p=path[j-1],z=path[j],ddx=z[0]-p[0],ddy=z[1]-p[1],n=Math.hypot(ddx,ddy)||1;const wave=Array.from({length:31},(_,i)=>{const f=i/30,b=Math.sin(f*Math.PI*(stage+2))*Math.sin(f*Math.PI)*18*w;return[p[0]+ddx*f-ddy/n*b,p[1]+ddy*f+ddx/n*b]});line(wave,12*w,col,.5);line(wave,4,white,.94);for(let i=0;i<stage+2;i++){const f=(i+1)/(stage+3),pp=wave[Math.floor(f*30)];arc(pp,9+i*2,7+i,0,Math.PI*1.4,2,col,.8)}}if(v.bend&&pts.length===3){line(shape(pts[1],16+a*8,16+a*8,6),3,white,.9);ring(pts[1],28,21,2,col,.65)}}break;
 case "ward":{const p=end;line([O,[O[0],p[1]-55],[p[0],p[1]-55],p],3,col,.7);line(shape(p,31+a*8,38+a*8,6,Math.PI/6),4,col,.9);ring(p,20,25,1.5,white,.8);break}
 case "brace":arc(O,33*w,30,-1.2,1.2,7,col,.65);poly([at(10,-8),at(reach,0),at(10,8)],white,.9);break;
 case "armor":for(let i=0;i<stage+1;i++){const rr=27+i*8+a*9;line(shape(O,rr,rr*1.24,6,Math.PI/6+i*.2),3,col,.8-i*.1)}ring(O,40+a*13,13,3,white,.8);break;
 case "escort":line([at(0,-14),at(reach*.7,-9),at(reach,0),at(reach*.7,9),at(0,14)],3,col,.83);ring(O,23+a*9,26+a*7,2,col,.8);ray(O,at(reach),2,white);break;
 case "citadel":{const p=end;for(let i=0;i<stage+2;i++){const rr=32+i*9+a*15;line(shape(p,rr,rr*1.15,8,Math.PI/8),3,col,.9-i*.1)}for(let i=0;i<4+stage*2;i++){const x=p[0]+Math.cos(i*Math.PI*2/(4+stage*2))*43,y=p[1]+Math.sin(i*Math.PI*2/(4+stage*2))*48;line([[x-5,y+9],[x,y-12],[x+5,y+9]],2,white,.85)}ray(O,p,3,col,.7);break}
 }
 if(!v.guard&&K!=="dash"){for(const p of contacts){const rr=(r+a*18)*(metal?1.25:1);for(let i=0;i<stage+3;i++){const theta=i*Math.PI*2/(stage+3)+a;ray([p[0]+Math.cos(theta)*rr*.25,p[1]+Math.sin(theta)*rr*.25],[p[0]+Math.cos(theta)*rr,p[1]+Math.sin(theta)*rr],metal?3:1.7,p[2]?"#a2ffda":white,.9)}}}
 // Evolution is visual only: Tiên adds a moving edge seal; Thần adds two
 // orbiting seals. A is an open diamond, B a focused closed ring, at real contacts only.
 if(stage>1&&K!=="dash"){for(const p of contacts){for(let i=0;i<stage-1;i++){const th=a*2.5+i*Math.PI,rad=(18+stage*3+a*14),z=[p[0]+Math.cos(th)*rad,p[1]+Math.sin(th)*rad*.58];if(L)ring(z,5+i,5+i,1.5,white,.78);else line(shape(z,6+i,6+i,4,Math.PI/4),1.5,white,.78)}}}
 c.restore()
}
// A contact reaction is screen-space only; no displacement, stun, knockback, extra damage or hit.
function reactionSample(f,u){const v=(f.choreography||[]).filter(v=>!v.guard&&v.kind!=="dash"&&v.contacts.some(p=>p.id===u.id)&&v.age*v.life<.25).at(-1);if(!v)return[0,0,0];const t=v.age*v.life/.25,q=1-t,dir=u.facing<0?-1:1;switch(v.kind){
 case "crush":case "shock":case "colossus":return[dir*7*q*Math.sin(t*Math.PI),2*q*Math.sin(t*Math.PI),dir*5*q*Math.sin(t*Math.PI)];
 case "pierce":case "lunge":return[dir*4*q*Math.sin(t*Math.PI),0,dir*2*q];
 case "water":case "return":case "dragon":return[Math.sin(t*10)*3*q,-2*q*Math.sin(t*Math.PI),Math.sin(t*8)*2*q];
 case "needle":case "converge":return[Math.sin(t*16)*2.5*q,0,0];
 case "brace":case "escort":return[dir*2*q,-1*q*Math.sin(t*Math.PI),dir*2*q];
 default:return[Math.sin(t*12)*1.5*q,0,0]
}}
function motionSample(v){if(!v?.lean)return[0,0,0];const f=Math.max(0,Math.min(.999,v.progress??0))*(v.lean.length-1),i=Math.floor(f),k=f-i,lerp=a=>a[i]+(a[i+1]-a[i])*k;return[lerp(v.lean),lerp(v.weapon),lerp(v.lean)*.45]}
function create(host,doc){
 const canvas=doc.createElement("canvas");canvas.width=1280;canvas.height=546;canvas.setAttribute("role","img");canvas.setAttribute("aria-label","Chiến trường săn Thanh Lang — mô phỏng thiết kế");canvas.style.display="block";canvas.style.width="100%";canvas.style.height="auto";
 const c=canvas.getContext?.("2d");if(!c||!window.Image)return null;
 let latest=null,off=null;
 function paint(m,f,prior,blend,R){
  latest=[m,f,prior,blend,R];if(canvas.parentNode!==host)host.replaceChildren(canvas);
  if(!off)off=loadImages(()=>{if(canvas.parentNode===host&&latest)draw(...latest);else if(off){off();off=null}});
  draw(m,f,prior,blend,R);
 }
 function draw(m,f,prior,blend,R){
  const live=!!f.live,blind=live&&!!R?.blind,W=1280,H=546,ox=live?640:235,oy=live?345:342,sx=live?105:111,sy=live?57:53,X=x=>ox+x*sx,Y=y=>oy-y*sy,color=m.branch==="ho_quan_thuong"?"#9cf5d3":m.branch==="long_thuong"?"#b8ecff":"#ffe1a1",moved=(a,b)=>b&&dist(a,b)>.03;
  c.clearRect(0,0,W,H);c.fillStyle="#25402f";c.fillRect(0,0,W,H);
  if(loaded.ground){const size=384;for(let y=0;y<H;y+=size)for(let x=0;x<W;x+=size)c.drawImage(loaded.ground,x,y,size,size)}
  const shade=c.createLinearGradient(0,0,0,H);shade.addColorStop(0,"rgba(7,21,18,.52)");shade.addColorStop(.32,"rgba(8,22,17,.13)");shade.addColorStop(.8,"rgba(6,15,15,.08)");shade.addColorStop(1,"rgba(5,11,18,.75)");c.fillStyle=shade;c.fillRect(0,0,W,H);
  function ellipse(x,y,rx,ry,col){c.fillStyle=col;c.beginPath();c.ellipse(x,y,rx,ry,0,0,Math.PI*2);c.fill()}
  if(loaded.stone){c.save();c.globalAlpha=.42;c.drawImage(loaded.stone,382,205,500,220);c.restore()}
  function tree(x,y,h){const a=loaded.tree;if(!a)return;const w=h*a.naturalWidth/a.naturalHeight;c.save();c.globalAlpha=.96;c.drawImage(a,x-w/2,y-h,w,h);c.restore()}
  // Existing PvE vegetation at the edges, outside the sample combat footprint.
  for(const [x,y,h] of [[35,182,195],[137,100,145],[382,77,126],[634,69,118],[858,90,148],[1182,130,198],[1260,390,182],[65,500,200]])tree(x,y,h);
  function text(x,y,s,size=16,col="#e9f1dc",align="left",weight=600){c.save();c.font=weight+" "+size+"px system-ui, sans-serif";c.textAlign=align;c.textBaseline="middle";c.lineWidth=3;c.strokeStyle="rgba(9,19,17,.95)";c.strokeText(String(s),x,y);c.fillStyle=col;c.fillText(String(s),x,y);c.restore()}
  function panel(x,y,w,h,fill="rgba(10,22,25,.82)",stroke="rgba(227,194,121,.38)"){c.fillStyle=fill;c.strokeStyle=stroke;c.lineWidth=1.2;c.fillRect(x,y,w,h);c.strokeRect(x+.6,y+.6,w-1.2,h-1.2)}
  function meter(x,y,w,h,r,col){c.fillStyle="rgba(8,15,17,.86)";c.fillRect(x,y,w,h);c.fillStyle=col;c.fillRect(x+1,y+1,Math.max(0,(w-2)*Math.min(1,Math.max(0,r))),h-2);c.strokeStyle="rgba(232,240,232,.25)";c.lineWidth=1;c.strokeRect(x,y,w,h)}
  const impact=f.title==="Giải quyết"||f.huntPhase==="basicImpact",castEvent=f.title==="Cam kết một action"||f.title==="Guard hết hạn"||f.title==="Tạo khiên"||f.title==="Luân chuyển",phase=f.huntPhase,contact=blend>=.44||!prior;
  const tUnit=f.units.find(u=>u.id==="T"),priorHero=prior?.units.find(u=>u.id==="T");
  const heroWalk=phase==="approach"||phase==="followupMove"||(m.raw.effect==="mobility"&&moved(tUnit,priorHero));
  let heroPose=heroWalk?"walk":phase==="basicWind"||phase==="basicImpact"||(impact&&m.key==="basic")?"attack":castEvent||impact?"cast":"idle";
  if(live)heroPose=f.pose==="walk"?"walk":f.pose==="attack"?"attack":f.pose==="cast"?"cast":"idle";else if(m.rare||!m.active)heroPose="idle";
  function heroSprite(x,y,key,s,weaponTurn=0){
    const b=loaded[key],socket=A.sockets[key];if(!b||!socket)return false;const base=socket.base,px=x-192*s,py=y-base*s;c.drawImage(b,px,py,384*s,384*s);
    const g=socket.main,weap=loaded.spear;if(g&&weap){const w=g.scale_multiplier*s;c.save();c.translate(px+g.body_grip_px[0]*s,py+g.body_grip_px[1]*s);c.rotate((g.rotation_deg+weaponTurn)*Math.PI/180);c.drawImage(weap,-A.weapon.grip[0]*w,-A.weapon.grip[1]*w,A.weapon.size[0]*w,A.weapon.size[1]*w);c.restore();for(const gr of [socket.main,socket.off]){if(gr?.hand_mask_rect_px?.length!==4)continue;const [mx,my,mw,mh]=gr.hand_mask_rect_px;c.drawImage(b,mx,my,mw,mh,px+mx*s,py+my*s,mw*s,mh*s)}}
    return true;
  }
  // Only settled contacts/transfer cues: no debug grid, target corridors or fake damage.
  for(const p of f.paths||[]){
    if(!["thrust","bend","basic","strike","hit","transfer","shield","aura"].includes(p.kind))continue;
    if((p.kind==="shield"||p.kind==="aura")&&p.points.length===1){const [x,y]=p.points[0];ellipse(X(x),Y(y)+2,45,14,"rgba(100,241,187,.22)");continue}
    if(p.points.length<2||!contact)continue;const pts=p.points.map(([x,y])=>[X(x),Y(y)-40]),col=p.kind==="hit"?"#ff9b75":p.kind==="transfer"?"#8af4cf":color;
    c.save();c.lineCap="round";c.lineJoin="round";c.shadowColor=col;c.shadowBlur=p.kind==="transfer"?18:14;
    const alpha=prior?Math.max(.32,1-Math.max(0,blend-.5)*.9):.8;
    for(const [width,opacity] of [[p.kind==="transfer"?22:31,.10],[p.kind==="transfer"?9:13,.38],[3,.9]]){c.globalAlpha=alpha*opacity;c.strokeStyle=col;c.lineWidth=width;c.beginPath();pts.forEach(([x,y],i)=>i?c.lineTo(x,y):c.moveTo(x,y));c.stroke()}
    c.globalAlpha=alpha;c.fillStyle=col;for(const [x,y] of pts.slice(1)){c.beginPath();c.arc(x,y,p.kind==="transfer"?5:4,0,Math.PI*2);c.fill()}c.restore();
  }
  if(live&&!R.noFX){for(const v of f.choreography||[])drawChoreography(c,v,X,Y);if(f.motion?.kind==="dash"&&f.motion.aim?.length===2)drawChoreography(c,{...f.motion,age:.15,points:f.motion.aim,contacts:[]},X,Y);if(f.motion&&f.motion.kind!=="dash"){const u=f.units.find(x=>x.id==="T"),v=f.motion;if(u){const xx=X(u.x),yy=Y(u.y),stage=v.tier==="divine"?3:v.tier==="immortal"?2:1;c.save();c.globalAlpha=.24+.42*v.progress;c.strokeStyle=v.key.startsWith("ho")?"#8effce":v.key.startsWith("long")?"#86e5ff":"#ffd083";c.lineWidth=1.7;for(let i=0;i<stage;i++){c.beginPath();c.ellipse(xx,yy,22+i*9,8+i*3,0,-Math.PI/2+v.progress*2+i*.3,Math.PI*.7+v.progress*2+i*.3);c.stroke()}c.restore()}}}
  let visible=f.units.map(a=>{const old=prior?.units.find(u=>u.id===a.id),mix=old?blend:1;return{a,old,x:X(old?old.x+(a.x-old.x)*mix:a.x),y:Y(old?old.y+(a.y-old.y)*mix:a.y),hp:old&&!contact?old.health:a.health,shield:old&&!contact?old.shield:a.shield}}).sort((a,b)=>a.y-b.y);
  for(const z of visible){
    const {a,old,x,y,hp,shield}=z,dead=hp<=0,human=a.kind!=="enemy",enemyAttack=(f.paths||[]).some(p=>p.kind==="hit"&&Math.abs(p.points[0][0]-a.x)<.05&&Math.abs(p.points[0][1]-a.y)<.05),hit=old&&old.health>hp+1e-8;
    ellipse(x,y+1,human?26:34,human?9:12,"rgba(3,13,12,.42)");
    if(human){const pose=live?(a.pose==="walk"?"walk":a.pose==="attack"?"attack":a.pose==="cast"?"cast":"idle"):heroPose,key=(!live&&a.kind==="ally")?"ally":pose==="idle"?"h_idle_0":"h_"+pose+"_"+(live?(a.id==="T"&&f.motion&&pose!=="walk"?(f.motion.progress<.48?0:2):(Math.floor(f.t*7)%2?2:0)):contact?2:0),s=live?.29:a.kind==="ally"?.32:.36;
      c.save();if(live&&a.facing<0){c.translate(x,y);c.scale(-1,1);c.translate(-x,-y)}if(dead&&live)c.globalAlpha=.4;const recovery=live&&!f.motion&&a.pose==="idle"?f.choreography?.filter(v=>v.age<.28&&v.kind!=="dash").at(-1):null,motion=live&&a.id==="T"?motionSample(f.motion||recovery&&{...recovery,progress:.72+recovery.age}):[0,0,0];c.translate(x+motion[2],y);c.rotate(motion[0]*Math.PI/180);c.translate(-x,-y);if(!heroSprite(x,y,key,s,motion[1]))text(x,y-42,"Đang nạp AS54",12,"#e2e7d3","center");c.restore();
    }else{
      const action=dead?"die":live?(a.hit?"hit":a.pose==="attack"?"attack":a.pose==="run"?"run":"idle"):hit&&contact?"hit":enemyAttack?"attack":(moved(a,old)||phase==="approach"?"run":"idle"),key="m_"+action+"_"+(action==="die"?2:action==="idle"||action==="hit"?0:live?(Math.floor(f.t*8)%2?2:0):contact?2:0),img=loaded[key];
      if(img){c.save();const reaction=live?reactionSample(f,a):[0,0,0];c.translate(x+reaction[0]+(live&&a.hit&&!reaction[0]?Math.sin(f.t*70)*1.2:0),y+reaction[1]);c.rotate(reaction[2]*Math.PI/180);c.scale(live?(a.facing<0?-1:1):-1,1);const scale=live?.76:.91;c.drawImage(img,-M.foot[0]*scale,-M.foot[1]*scale,M.cell[0]*scale,M.cell[1]*scale);c.restore()}
      else text(x,y-36,"Đang nạp Thanh Lang",11,"#d1ddd0","center");
    }
    if(!dead){
     const barY=y-(live?(human?100:87):(human?123:103)),w=live?(human?80:65):(human?112:92);
     text(x,barY-15,human?idName(a.id):a.immune?"BOSS · miễn CC":a.role==="caster"?"Pháp sư "+a.id.slice(1):a.role==="runner"?"Linh Lang "+a.id.slice(1):idName(a.id),human?13:12,human?"#dff4df":"#f3d2bd","center");
 if(live&&!blind){const status=a.hard>0?(a.hardKind==="down"?"NGÃ":a.hardKind==="interrupt"?"NGẮT":"CHOÁNG")+" "+fmt(a.hard,1)+"s":a.casting>0?"THI PHÁP "+fmt(a.casting,1)+"s":a.slow?"CHẬM "+Math.round(a.slow*100)+"%":a.armor?"PHÁ GIÁP":a.ward?"KHÁNG CC ×1":"";if(status)text(x,barY+32,status,11,a.casting>0?"#ffe199":"#ffb6a1","center",700)}
     meter(x-w/2,barY,w,9,hp/a.max,human?"#79ce93":"#bd5b44");
     if(!blind)text(x,barY+18,fmt(hp,0)+" / "+fmt(a.max,0),11,"#f0e9da","center",500);
     if(shield>0){const s=shield/a.max;c.save();c.strokeStyle="#9df5dc";c.lineWidth=2.3;c.shadowColor="#69f4c4";c.shadowBlur=12;c.beginPath();if(live&&a.guardVisual){const sides=a.guardVisual==="citadel"?8:a.guardVisual==="armor"?6:5;for(let i=0;i<=sides;i++){const angle=-Math.PI/2+i*Math.PI*2/sides,px=x+Math.cos(angle)*46,py=y-56+Math.sin(angle)*63;i?c.lineTo(px,py):c.moveTo(px,py)}}else c.ellipse(x,y-56,46,63,0,0,Math.PI*2);c.stroke();c.restore();meter(x-w/2,barY+29,w,6,s,"#79e9d5");if(!blind)text(x,barY+45,"Khiên "+fmt(shield,0),12,"#b4ffe2","center")}
    }
    const l=(f.labels||[]).find(v=>v.id===a.id),debit=old?Math.max(0,old.health-hp):0;
    if(!live&&contact&&debit>0){text(x,Math.max(75,y-153-14*blend),"−"+fmt(debit,0),24,"#ffdc87","center",800);}
    else if(!live&&contact&&l&&l.type!=="damage"&&!f.huntPhase){const textLabel=String(l.text);if(!/^Rank /.test(textLabel))text(x,Math.max(75,y-153),textLabel,14,l.type==="bad"?"#ffb2a1":"#a7ffe0","center",700)}
    if(dead&&contact&&!live)text(x,y-25,"Hạ gục (mẫu)",12,"#d5dfc7","center");
  }
  if(live&&f.receiptTarget){const u=f.units.find(x=>x.id===f.receiptTarget);if(u){const x=X(u.x),y=Y(u.y)-62;c.save();c.strokeStyle="#98eeff";c.lineWidth=2;c.beginPath();c.ellipse(x,y,22,27,0,0,Math.PI*2);c.stroke();c.beginPath();c.ellipse(x,y+30,29,9,0,0,Math.PI*2);c.stroke();c.restore()}}
  if(live&&!blind&&!R.noFX){for(const [i,l] of (f.labels||[]).entries()){const u=f.units.find(x=>x.id===l.id),px=X(u?.x??l.x),py=Y(u?.y??l.y);c.save();c.globalAlpha=Math.max(.2,1-l.age*.8);text(px,Math.max(72,py-112-l.age*44-(i%3)*13),l.text,l.type==="damage"?22:14,l.type==="damage"?"#ffdc87":"#a7ffe0","center",800);c.restore()}}
  if(!blind){panel(16,16,465,58);text(32,33,live?"BÃI SĂN SỐNG  ·  THANH LANG":"BÃI SĂN  ·  THANH LANG",20,"#f4dfac");text(32,56,BR[m.branch]+"  /  "+m.direction+(live?"   •   AI sandbox":"   •   Diễn võ theo thiết kế"),13,"#c8e1d5");
  panel(W-327,16,311,58);text(W-311,33,live?("Quái sống "+f.alive+"/"+(f.totalEnemies||8)+"  ·  Hạ "+f.kills+"  ·  Hồi sinh "+f.respawns):"Lượt săn thử  ·  "+(m.design?"S-FINAL":"SOURCE"),14,"#f1ddb2");text(W-311,56,live?("Thời gian "+fmt(f.t,1)+"s  ·  HP "+fmt(f.heroHP,0)+"/"+fmt(f.heroMax,0)):"Săn thử "+fmt(f.t-R.frames[0].t,2)+"s   ·   "+f.title,13,"#d6e2d8");
  panel(16,H-90,W-32,74,"rgba(9,20,25,.92)");const selected=f.build?"BUILD "+f.build:(phase==="basicWind"||phase==="basicImpact")?"Thương Thức Khai Môn · đánh thường":m.name;
  text(32,H-69,selected,20,color,"left",700);
  const raw=m.raw,stats=m.rare?"Rare chỉ tham chiếu":!m.active?"Nội tại / thiên phú · không thi triển":raw.effect==="guard"?"Khiên gốc "+pct(raw.guard_capacity_ratio)+" MaxHP · "+fmt(raw.duration)+"s":raw.effect==="mobility"?"Tầm "+fmt(raw.range,4)+" · né tránh "+fmt(raw.duration)+"s":"Hệ số "+pct(raw.damage_ratio)+"  ·  "+m.cap+" mục tiêu  ·  tầm "+fmt(raw.range,4);
  text(32,H-40,stats+"   •   CD nguồn "+fmt(raw.cooldown,4)+"s",15,"#cbded4");
  text(W-32,H-70,live?("Skill: "+fmt(f.skillDamage,0)+" HP  ·  CD "+fmt(f.cd,1)+"s  ·  Hụt "+f.misses):"Skill: "+fmt(R.nominal||0,1)+" danh nghĩa",15,"#ead8b5","right");text(W-32,H-40,live?("Đòn thường "+fmt(f.basicDamage,0)+"  ·  Hỗ trợ "+fmt(f.otherDamage,0)+"  ·  Sandbox, DEF mẫu/không gear"):R.basicNominal>0&&["basicImpact","cooldown"].includes(phase)?"Đòn thường riêng: "+fmt(R.basicDebit,0)+" HP mẫu":"HP / sát thương giả định · không DEF, crit, gear",12,"#d4e0d8","right");
  if(f.ledger){const L=f.ledger;text(W/2,H-107,"Khiên: "+fmt(L.remaining,0)+" còn  •  "+fmt(L.absorbed,0)+" hấp thụ  •  "+L.transfers+"/1 chuyển",15,"#b8ffe2","center",700)}
  else if(phase==="followup"||phase==="followupMove"||phase==="basicWind"||phase==="basicImpact"){const commit=R.frames.find(x=>x.title==="Cam kết một action");const remaining=commit&&!m.wait?Math.max(0,m.cd-(f.t-commit.t)):null;const msg=remaining===null?"ĐANG HỒI CHIÊU — minh họa":("ĐANG HỒI CHIÊU  "+fmt(remaining,1)+"s  (world mẫu)");text(W/2,H-113,msg,16,"#ffe4a2","center",700);if(remaining!==null&&m.cd>0)meter(W/2-110,H-100,220,5,remaining/m.cd,"#dcb86f")}
  }
  if(Object.keys(loaded).filter(k=>loaded[k]).length<Object.keys(source).length)text(W-32,91,"Nạp asset "+Object.keys(loaded).filter(k=>loaded[k]).length+"/"+Object.keys(source).length,12,"#d4dcd4","right");
 }
 return{paint,dispose(){if(off){off();off=null}}};
}
return{contextualize,create,createLive,mechanicalProfile,profile,buildOrder:BUILD_ORDER,drawChoreography,motionSample,reactionSample,sourceCount:Object.keys(source).length};
})(window.TMBSpearHuntGround,window.TMBSpearHuntActors,window.TMBSpearHuntMonsters);
