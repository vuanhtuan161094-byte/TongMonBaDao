'use strict';
// Presentation-only: original Spear exact fixtures on existing PvE artwork. No engine/AI/VFX/Save authority.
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
  const W=1280,H=546,ox=235,oy=342,sx=111,sy=53,X=x=>ox+x*sx,Y=y=>oy-y*sy,color=m.branch==="ho_quan_thuong"?"#9cf5d3":m.branch==="long_thuong"?"#b8ecff":"#ffe1a1",moved=(a,b)=>b&&dist(a,b)>.03;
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
  if(m.rare||!m.active)heroPose="idle";
  function heroSprite(x,y,key,s){
    const b=loaded[key],socket=A.sockets[key];if(!b||!socket)return false;const base=socket.base,px=x-192*s,py=y-base*s;c.drawImage(b,px,py,384*s,384*s);
    const g=socket.main,weap=loaded.spear;if(g&&weap){const w=g.scale_multiplier*s;c.save();c.translate(px+g.body_grip_px[0]*s,py+g.body_grip_px[1]*s);c.rotate(g.rotation_deg*Math.PI/180);c.drawImage(weap,-A.weapon.grip[0]*w,-A.weapon.grip[1]*w,A.weapon.size[0]*w,A.weapon.size[1]*w);c.restore();for(const gr of [socket.main,socket.off]){if(gr?.hand_mask_rect_px?.length!==4)continue;const [mx,my,mw,mh]=gr.hand_mask_rect_px;c.drawImage(b,mx,my,mw,mh,px+mx*s,py+my*s,mw*s,mh*s)}}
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
  let visible=f.units.map(a=>{const old=prior?.units.find(u=>u.id===a.id),mix=old?blend:1;return{a,old,x:X(old?old.x+(a.x-old.x)*mix:a.x),y:Y(old?old.y+(a.y-old.y)*mix:a.y),hp:old&&!contact?old.health:a.health,shield:old&&!contact?old.shield:a.shield}}).sort((a,b)=>a.y-b.y);
  for(const z of visible){
    const {a,old,x,y,hp,shield}=z,dead=hp<=0,human=a.kind!=="enemy",enemyAttack=(f.paths||[]).some(p=>p.kind==="hit"&&Math.abs(p.points[0][0]-a.x)<.05&&Math.abs(p.points[0][1]-a.y)<.05),hit=old&&old.health>hp+1e-8;
    ellipse(x,y+1,human?26:34,human?9:12,"rgba(3,13,12,.42)");
    if(human){const key=a.kind==="ally"?"ally":heroPose==="idle"?"h_idle_0":"h_"+heroPose+"_"+(contact?2:0),s=a.kind==="ally"?.32:.36;
      if(!heroSprite(x,y,key,s))text(x,y-42,"Đang nạp AS54",12,"#e2e7d3","center");
    }else{
      const action=dead?"die":hit&&contact?"hit":enemyAttack?"attack":(moved(a,old)||phase==="approach"?"run":"idle"),key="m_"+action+"_"+(action==="die"?2:action==="idle"||action==="hit"?0:contact?2:0),img=loaded[key];
      if(img){c.save();c.translate(x,y);c.scale(-1,1);const scale=.91;c.drawImage(img,-M.foot[0]*scale,-M.foot[1]*scale,M.cell[0]*scale,M.cell[1]*scale);c.restore()}
      else text(x,y-36,"Đang nạp Thanh Lang",11,"#d1ddd0","center");
    }
    if(!dead){
     const barY=y-(human?123:103),w=human?112:92;
     text(x,barY-15,idName(a.id),human?13:12,human?"#dff4df":"#f3d2bd","center");
     meter(x-w/2,barY,w,9,hp/a.max,human?"#79ce93":"#bd5b44");
     text(x,barY+18,fmt(hp,0)+" / "+fmt(a.max,0),11,"#f0e9da","center",500);
     if(shield>0){const s=shield/a.max;c.save();c.strokeStyle="#9df5dc";c.lineWidth=2.3;c.shadowColor="#69f4c4";c.shadowBlur=12;c.beginPath();c.ellipse(x,y-56,46,63,0,0,Math.PI*2);c.stroke();c.restore();meter(x-w/2,barY+29,w,6,s,"#79e9d5");text(x,barY+45,"Khiên "+fmt(shield,0),12,"#b4ffe2","center")}
    }
    const l=(f.labels||[]).find(v=>v.id===a.id),debit=old?Math.max(0,old.health-hp):0;
    if(contact&&debit>0){text(x,Math.max(75,y-153-14*blend),"−"+fmt(debit,0),24,"#ffdc87","center",800);}
    else if(contact&&l&&l.type!=="damage"&&!f.huntPhase){const textLabel=String(l.text);if(!/^Rank /.test(textLabel))text(x,Math.max(75,y-153),textLabel,14,l.type==="bad"?"#ffb2a1":"#a7ffe0","center",700)}
    if(dead&&contact)text(x,y-25,"Hạ gục (mẫu)",12,"#d5dfc7","center");
  }
  panel(16,16,465,58);text(32,33,"BÃI SĂN  ·  THANH LANG",20,"#f4dfac");text(32,56,BR[m.branch]+"  /  "+m.direction+"   •   Diễn võ theo thiết kế",13,"#c8e1d5");
  panel(W-327,16,311,58);text(W-311,33,"Lượt săn thử  ·  "+(m.design?"S-FINAL":"SOURCE"),14,"#f1ddb2");text(W-311,56,"Săn thử "+fmt(f.t-R.frames[0].t,2)+"s   ·   "+f.title,13,"#d6e2d8");
  panel(16,H-90,W-32,74,"rgba(9,20,25,.92)");const selected=(phase==="basicWind"||phase==="basicImpact")?"Thương Thức Khai Môn · đánh thường":m.name;
  text(32,H-69,selected,20,color,"left",700);
  const raw=m.raw,stats=m.rare?"Rare chỉ tham chiếu":!m.active?"Nội tại / thiên phú · không thi triển":raw.effect==="guard"?"Khiên gốc "+pct(raw.guard_capacity_ratio)+" MaxHP · "+fmt(raw.duration)+"s":raw.effect==="mobility"?"Tầm "+fmt(raw.range,4)+" · né tránh "+fmt(raw.duration)+"s":"Hệ số "+pct(raw.damage_ratio)+"  ·  "+m.cap+" mục tiêu  ·  tầm "+fmt(raw.range,4);
  text(32,H-40,stats+"   •   CD nguồn "+fmt(raw.cooldown,4)+"s",15,"#cbded4");
  text(W-32,H-70,"Skill: "+fmt(R.nominal||0,1)+" danh nghĩa",15,"#ead8b5","right");text(W-32,H-40,R.basicNominal>0&&["basicImpact","cooldown"].includes(phase)?"Đòn thường riêng: "+fmt(R.basicDebit,0)+" HP mẫu":"HP / sát thương giả định · không DEF, crit, gear",12,"#d4e0d8","right");
  if(f.ledger){const L=f.ledger;text(W/2,H-107,"Khiên: "+fmt(L.remaining,0)+" còn  •  "+fmt(L.absorbed,0)+" hấp thụ  •  "+L.transfers+"/1 chuyển",15,"#b8ffe2","center",700)}
  else if(phase==="followup"||phase==="followupMove"||phase==="basicWind"||phase==="basicImpact"){const commit=R.frames.find(x=>x.title==="Cam kết một action");const remaining=commit&&!m.wait?Math.max(0,m.cd-(f.t-commit.t)):null;const msg=remaining===null?"ĐANG HỒI CHIÊU — minh họa":("ĐANG HỒI CHIÊU  "+fmt(remaining,1)+"s  (world mẫu)");text(W/2,H-113,msg,16,"#ffe4a2","center",700);if(remaining!==null&&m.cd>0)meter(W/2-110,H-100,220,5,remaining/m.cd,"#dcb86f")}
  if(Object.keys(loaded).filter(k=>loaded[k]).length<Object.keys(source).length)text(W-32,91,"Nạp asset "+Object.keys(loaded).filter(k=>loaded[k]).length+"/"+Object.keys(source).length,12,"#d4dcd4","right");
 }
 return{paint,dispose(){if(off){off();off=null}}};
}
return{contextualize,create,sourceCount:Object.keys(source).length};
})(window.TMBSpearHuntGround,window.TMBSpearHuntActors,window.TMBSpearHuntMonsters);
