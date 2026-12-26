import {mountLibrary} from './components.mjs'
let libraryRows,catalog
import {anchors,fromPilot,sample,source,checkImage,validate} from './tracks.mjs'
const $=id=>document.getElementById(id)
const nativeDefaults=()=>({
  layers:Object.fromEntries('charge body core filaments dissolve ribbon sparks halo'.split(' ').map(k=>[k,true])),
  scene:'mid',speed:1,count:1,zoom:5,factory:false,wire:false,bright:false,hit:true,lod:false,
  flow_speed:1.55,body_opacity:.94,edge_width:.045,taper:0,width:1,life:.182
})
const ranges={flow_speed:['UV / giây',-3,3,.05],body_opacity:['Độ đậm',0,1,.01],
  edge_width:['Mép',.01,.15,.005],taper:['Imperial · taper',-.35,.35,.01],
  width:['Rộng ribbon',.1,2,.05],life:['Dư ảnh (s)',.02,.21,.005]}
let cfg=nativeDefaults(), doc, idx=0, clock=0, running=false, bridge, events=[], sockets=[], data, pilot, sha
let originalAtlas
const images=new Map()
const tabs=['Timeline','Godot Web','Đối chiếu','Kiếm Tu']
const note=msg=>$('log').textContent=msg
const guard=fn=>async e=>{try{await fn(e)}catch(err){note('⚠ '+err.message)}}
const options=items=>items.map(t=>`<option>${t}</option>`).join('')
const buttons=(items,fn)=>items.map((s,i)=>`<button data-${fn}="${i}">${s}</button>`).join('')
const row=(id,title,values)=>`<label>${title}<select id="${id}">${options(values)}</select></label>`
const fetchJSON=url=>fetch(url).then(r=>{
  if(!r.ok)throw Error('Cần xuất Studio bằng export_sharp.py --studio và mở editor.html trong thư mục đã xuất.')
  return r.json()
})
function save(object,name){
  const a=document.createElement('a')
  a.href=URL.createObjectURL(new Blob([JSON.stringify(object,null,2)],{type:'application/json'}))
  a.download=name
  a.click()
  setTimeout(()=>URL.revokeObjectURL(a.href),2000)
}
$('studio').innerHTML=`
<header><b>TMB   /   VFX STUDIO   <span>V2</span></b><span id="build">Studio · Web 1280 × 720</span><span class="badge">LAB   ·   PvE HOLD</span></header>
<nav>${buttons(tabs,'tab')}</nav>
<div id="log">Đang mở nguồn…</div>
<div id="timeline" class="split">
<div><section>
<div class="line"><h2 id="title">Pilot</h2><small>Source · 25:13</small></div>
<canvas width="1280" height="720" id="sheet"></canvas>
<div class="bar"><button id="run">Phát</button><button id="reset">↺</button>
<button id="step">+1f</button><input type="range" id="position" step=".001" min="0"><output id="tc"></output>
<select id="rate">${options([1,.5,.25])}</select><button id="paper">Nền</button></div>
<div class="bar"><h3>TRACKS</h3><button id="copy">+ Lớp</button><button id="remove">Xóa lớp</button>
<button id="bind">Gắn sự kiện Factory</button></div>
<div id="list"></div></section>
<section><div class="bar"><button id="output">Xuất candidate</button><button id="round">Xuất pilot gốc</button>
<label>Mở candidate <input id="input" type="file" accept=".json"></label></div>
<details><summary>Thêm atlas / mask · nguồn chỉ đọc</summary>
<div class="controls">${row('role','Vai trò',['sprite','mask','flow'])}
<label>Nguồn<input id="origin"></label>
${['cols','rowsN','framesN'].map((k,i)=>`<label>${['Cột','Hàng','Số cel'][i]}<input type="number" id="${k}" value="1"></label>`).join('')}</div>
<input type="file" id="asset" accept="image/png,image/webp"></details>
<pre id="credit"></pre></section></div>
<section><h2>Thuộc tính lớp</h2><div class="controls" id="fields"></div>
<small>clock · charge · release · travel · contact · marker/…</small><label>Keyframe · thời gian / tỷ lệ / góc / opacity<textarea rows="4" id="curve"></textarea></label>
<label>Mốc xem thử · không tạo receipt<textarea id="markers" rows="2" placeholder=' [{"name":"A","at":0.1}] '></textarea></label><button id="restore">Đặt lại đường cong</button>
<pre id="sample"></pre></section></div>
<div id="native" hidden class="split">
<div><section><div id="viewport"><iframe id="web" title="Godot Web" allowfullscreen></iframe></div>
<div class="bar"><button id="go">Phát / Dừng</button><button id="again">Phát lại</button><button id="one">+1f</button>
<input id="scrub" type="range" min="0" max=".84" step=".001"><output id="seconds"></output>
<button id="fullscreen">1280 × 720 ↗</button></div>
<div id="stats"></div></section>
<section><h3>FACTORY   /   MAPBATTLE · BẢN GHI GỐC</h3>
<small>Chọn sự kiện để tua. Định vị tổng hợp, chỉ để kiểm tra. Không tính trúng đòn.</small>
<div id="trace" class="bar"></div><pre id="details"></pre></section></div>
<section><h2>Preview · Godot 2D</h2><div class="controls">
${row('fixture','Fixture',['Sharp Energy','Factory · KVHP','Components · V01–V18'])}
${row('scene','Vị trí',['near','mid','far','outside','moving','multi','miss'])}
${row('zoom','Camera',[1,5])}${row('speed','Tốc độ',[1,.5,.25])}
${row('count','Số FX',[0,1,6,30])}
${['wire','bright','hit','lod'].map((k,i)=>`<label><input type="checkbox" id="${k}"> ${['Wire / UV','Nền sáng','Chạm thử','LOD phụ'][i]}</label>`).join('')}</div>
<div id="library" hidden></div><div id="material"><h3>MIX   /   ADD</h3><div class="controls" id="switches"></div>
<h3>SHADER   /   MESH   /   RIBBON</h3>
${Object.keys(ranges).map(k=>`<label>${ranges[k][0]}   <output id="o${k}"></output>
<input type="range" id="${k}" min="${ranges[k][1]}" max="${ranges[k][2]}" step="${ranges[k][3]}"></label>`).join('')}
<div class="masks">${['shape','flow','erosion','halo','spark'].map(n=>`<img src="${n}.png" title="${n}" alt="${n}">`).join('')}</div></div>
<div class="bar"><button id="default">Khôi phục</button><button id="saveSettings">Xuất thông số</button></div>
<small id="boundary"></small></section></div>
<div id="qa" hidden></div>
<section id="swordReview" hidden>
<label>Bản duyệt Kiếm Tu · Chọn KiemTu.html đã xuất bằng sword_production/tec01/export.py
<input type="file" id="swordFile" accept=".html"></label>
<iframe title="Kiếm Tu · TEC01" id="swordFrame" sandbox="allow-scripts allow-downloads" allowfullscreen style="aspect-ratio: 4/3"></iframe>
</section>`
new ResizeObserver(()=>{$('web').style.transform='scale('+($('viewport').clientWidth/1280)+')'}).observe($('viewport'))
$('fullscreen').onclick=guard(()=>$('web').requestFullscreen())
$('swordFile').onchange=guard(async e=>{
  const file=e.target.files[0]
  if(!file)return
  const html=await file.text()
  if(!html.includes('id="inkEnable"'))throw Error('Cần bản xuất Kiếm Tu của VFX Studio V2')
  $('swordFrame').srcdoc=html
})
function tab(n){
  document.querySelectorAll('[data-tab]').forEach((b,i)=>b.classList.toggle('on',i===n))
  ;['timeline','native','qa','swordReview'].forEach((id,i)=>$(id).hidden=i!==n)
  if(n!==3 && $('swordFrame').hasAttribute('srcdoc')){
    $('swordFrame').removeAttribute('srcdoc')
    $('swordFile').value=''
  }
  if(n!==0){running=false;draw()}
  if(n!==1 && bridge)send({play:false})
  if(n!==2 && $('old'))$('old').pause()
  if(n===2 && doc)checklist()
}
document.querySelectorAll('[data-tab]').forEach((b,i)=>b.onclick=()=>tab(i))
tab(0)
const ctx=$('sheet').getContext('2d')
let paper=false
function cues(){
  const list=events.filter(e=>e.skill_id===doc.skill)
  return list.concat((doc.markers||[]).map(m=>({skill_id:doc.skill,visual_phase:'marker/'+m.name,at:m.at})),list.filter(e=>e.visual_phase==='release').map(e=>({...e,visual_phase:'travel',event_type:'travel'})))
}
function duration(){
  return Math.max(...doc.tracks.map(t=>t.end+Math.max(0,...cues().filter(e=>[e.visual_phase,e.event_type].includes(t.trigger)).map(e=>e.at))))
}
function draw(){
  if(!doc)return
  const len=duration(), layers=sample(doc,clock,cues())
  $('position').max=len
  $('position').value=clock
  $('tc').value=clock.toFixed(3)+' / '+len.toFixed(3)+' s'
  $('run').textContent=running?'Dừng':'Phát'
  ctx.fillStyle=paper?'#ded8c7':'#0b151f'
  ctx.fillRect(0,0,1280,720)
  const [tip,grip]=sockets[clock<.085||clock>=.62?0:clock<.2?1:clock<.366?2:3]||[[0,0],[0,0]]
  const slots={foot:[0,0],body_center:[0,-28],main_hand:grip,weapon_grip:grip,weapon_tip:tip}
  const targets=[...new Set(cues().filter(e=>e.visual_phase==='contact').map(e=>e.target_id))]
  for(const {t,frame,scale,rotation,alpha,cue} of layers){
    const a=doc.sources.find(s=>s.sha===t.source), im=images.get(a.sha)
    const i=Math.max(0,targets.indexOf(cue.target_id))
    const [x,y]=slots[t.anchor]||[Math.SQRT2*25*4+i*56,i*22-(t.anchor==='target_chest'?32:0)]
    const w=im.width/a.cols,h=im.height/a.rows,W=t.w*scale,H=W*h/w
    ctx.save()
    ctx.imageSmoothingEnabled=false
    ctx.translate(462+x+t.x,365+y+t.y)
    ctx.rotate(rotation*Math.PI/180)
    ctx.globalAlpha=alpha
    ctx.globalCompositeOperation={ADD:'lighter',MIX:'source-over',MULTIPLY:'multiply'}[t.blend]
    ctx.drawImage(im,frame%a.cols*w,Math.floor(frame/a.cols)*h,w,h,-W*t.px,-H*t.py,W,H)
    ctx.restore()
  }
  $('sample').textContent=layers.map(v=>v.t.name+' · cel '+v.frame+' · α '+v.alpha.toFixed(2)).join('\n')
}
function seek(x){running=false;clock=Math.min(duration(),Math.max(0,x));draw()}
function edit(){
  const t=doc.tracks[idx]
  $('title').textContent=doc.skill
  $('list').replaceChildren()
  doc.tracks.forEach((q,i)=>{
    const div=document.createElement('div')
    div.className='track'
    div.innerHTML='<input type="checkbox"><button></button>'
    const [box,b]=div.children
    box.checked=q.visible
    box.onchange=()=>{q.visible=box.checked;draw()}
    b.classList.toggle('active',i===idx)
    b.textContent=q.name+'   /   '+q.trigger+' · '+q.start.toFixed(2)+' – '+q.end.toFixed(2)+' s · '+q.blend
    const line=document.createElement('i')
    line.style.width=(q.end-q.start)*100/duration()+'%'
    line.style.marginLeft=q.start*100/duration()+'%'
    b.append(line)
    b.onclick=()=>{idx=i;edit()}
    $('list').append(div)
  })
  const controls={name:'Tên',trigger:'Mốc / event',source:'Texture',frames:'Cel',start:'Bắt đầu',end:'Kết thúc',fps:'FPS',velocity:'Vận tốc',mode:'Phát',anchor:'Neo',depth:'Độ sâu',blend:'Blend',w:'Rộng',angle:'Góc',x:'X',y:'Y',px:'Pivot X',py:'Pivot Y',ease:'Easing'}
  const selects={anchor:anchors,blend:['MIX','ADD','MULTIPLY'],mode:['once','loop','hold'],ease:['linear','in','out','smooth'],source:doc.sources.map(a=>a.sha)}
  function update(k,v){
    const copy=structuredClone(doc)
    copy.tracks[idx][k]=v
    doc=validate(copy)
    note('Đã cập nhật · chỉ dùng để xem thử')
    edit()
  }
  $('fields').replaceChildren()
  for(const [k,title] of Object.entries(controls)){
    const l=document.createElement('label')
    l.textContent=title
    const input=document.createElement(selects[k]?'select':'input')
    if(selects[k])selects[k].forEach((v,i)=>input.add(new Option(k==='source'?doc.sources[i].name:v,v)))
    else if(typeof t[k]==='number'){input.type='number';input.step='any'}
    input.value=t[k]
    input.id='edit-'+k
    input.onchange=guard(()=>update(k,k==='frames'?JSON.parse('['+input.value+']'):input.type==='number'?input.valueAsNumber:input.value))
    l.append(input)
    $('fields').append(l)
  }
  $('markers').value=JSON.stringify(doc.markers||[])
  $('markers').onchange=guard(()=>{
    doc=validate({...doc,markers:JSON.parse($('markers').value)})
    edit()
  })
  $('curve').value=JSON.stringify(t.keys)
  $('curve').onchange=guard(()=>update('keys',JSON.parse($('curve').value)))
  $('restore').onclick=()=>update('keys',[[0,1,0,1],[1,1,0,1]])
  $('credit').textContent=doc.sources.map(a=>a.origin+' · '+a.role+' · '+a.cols+' × '+a.rows+'\n'+a.sha).join('\n')
  draw()
}

async function attach(a,bytes){
  const bitmap=await createImageBitmap(new Blob([bytes]))
  checkImage(a,bitmap)
  images.set(a.sha,bitmap)
}
function bound(){
  const next=fromPilot(pilot,originalAtlas)
  next.sources=doc.sources.some(a=>a.sha===sha.atlas)?doc.sources:[originalAtlas,...doc.sources]
  for(const t of next.tracks){
    t.trigger={flight:'travel',fade:'contact'}[t.name]||t.name
    t.start=t.name==='fade'?.2:0
    t.end=t.start+t.frames.length/t.fps
  }
  return validate(next)
}
function bind(){
  if(doc.skill!==pilot.skill_id)throw Error('Binding KVHP chỉ dùng cho pilot KVHP')
  const next=bound()
  if(doc.markers)next.markers=doc.markers
  doc=next;idx=3;edit();seek(.69)
}
$('bind').onclick=guard(bind)
$('asset').onchange=guard(async e=>{
  const file=e.target.files[0], bytes=await file.arrayBuffer()
  const a=await source(bytes,file.name,$('role').value,+$('cols').value,+$('rowsN').value,+$('framesN').value,$('origin').value)
  const candidate=validate({...doc,sources:[...doc.sources,a]})
  await attach(a,bytes)
  doc=candidate
  edit()
})
$('copy').onclick=guard(()=>{
  const t=structuredClone(doc.tracks[idx])
  t.name+=' · 2'
  doc=validate({...doc,tracks:[...doc.tracks,t]})
  idx=doc.tracks.length-1;edit()
})
$('remove').onclick=()=>{if(doc.tracks.length>1){doc.tracks.splice(idx,1);idx=0;edit()}}
$('output').onclick=guard(()=>save(validate(doc),'tracks.json'))
$('round').onclick=()=>save(pilot,'pilot.json')
$('input').onchange=guard(async e=>{
  const next=validate(JSON.parse(await e.target.files[0].text()))
  for(const a of next.sources){
    if(!images.has(a.sha))throw Error('Nạp nguồn trước · '+a.name)
    checkImage(a,images.get(a.sha))
  }
  doc=next;idx=0;edit();seek(0)
})
$('paper').onclick=()=>{paper=!paper;draw()}
$('position').oninput=e=>seek(+e.target.value)
$('run').onclick=()=>{running=!running;draw()}
$('step').onclick=()=>seek(clock+1/doc.tracks[idx].fps)
$('reset').onclick=()=>seek(0)
let previous=0
function tick(ms){
  if(running && doc){clock=(clock+(ms-previous)*.001*Number($('rate').value))%duration();draw()}
  previous=ms
  requestAnimationFrame(tick)
}
requestAnimationFrame(tick)

function send(command){
  if(!bridge)return
  const pending=bridge.command?JSON.parse(bridge.command):{}
  bridge.command=JSON.stringify({...pending,...command})
}
function sync(){
  for(const name of ['scene','zoom','speed','count','wire','bright','hit','lod',...Object.keys(ranges)]){
    const key=typeof cfg[name]==='boolean'?'checked':'value'
    $(name)[key]=cfg[name]
    if(ranges[name])$('o'+name).value=cfg[name]
    $(name).oninput=()=>{
      cfg[name]=typeof cfg[name]==='number'?Number($(name)[key]):$(name)[key]
      if(name==='zoom'&&cfg.zoom===5)cfg.count=1
      if(cfg.count!==1)cfg.zoom=1
      sync()
    }
  }
  const composing=!!cfg.library
  $('fixture').selectedIndex=composing?2:+cfg.factory
  $('scrub').max=composing?2:.84
  $('library').hidden=!composing
  for(const key of ['count','wire','hit','lod'])$(key).closest('label').hidden=composing
  if(cfg.factory){$('zoom').value=1;$('count').value=1;$('hit').checked=false;$('lod').checked=false}
  $('scene').disabled=!cfg.factory&&!composing
  for(const n of ['zoom','hit','count','lod'])$(n).disabled=cfg.factory
  $('material').hidden=cfg.factory||composing
  $('switches').replaceChildren()
  for(const key of Object.keys(cfg.layers)){
    const l=document.createElement('label'), box=document.createElement('input')
    box.type='checkbox';box.id='layer-'+key;box.checked=cfg.layers[key]
    box.onchange=()=>{cfg.layers[key]=box.checked;sync()}
    l.append(box,' '+key)
    $('switches').append(l)
  }
  $('boundary').textContent=cfg.factory?'KVHP · camera 1× · aim 7 ô, vùng tròn R1,4 · thông số cũ, không tính va chạm.':'Sharp · contact 0,32 s tổng hợp · không phải combat. LOD giảm tia phụ và quầng.'
  if(composing)$('boundary').textContent='2 giây · contact theo bản ghi KVHP · miss / outside tắt cả nhánh · lớp con trễ theo lúc cha bắt đầu.'
  send({settings:cfg})
}
$('fixture').onchange=e=>{
  cfg.factory=e.target.selectedIndex===1
  if(e.target.selectedIndex===2){
    cfg.library=libraryRows();cfg.zoom=1;cfg.count=1;cfg.scene='mid'
  }else delete cfg.library
  sync();send({time:cfg.library ? .78 : .342,play:false})
}
$('default').onclick=()=>{cfg=nativeDefaults();sync()}
$('saveSettings').onclick=()=>save(cfg,'review-settings.json')
$('go').onclick=()=>send({play:!bridge?.running})
$('again').onclick=()=>send({time:0,play:true})
$('one').onclick=()=>send({time:(bridge?.time||0)+1/60,play:false})
$('scrub').oninput=e=>send({time:+e.target.value,play:false})
function connected(){
  bridge=$('web').contentWindow?.f01
  if(!bridge?.trace){
    if(performance.now()>60000)return note('Godot chưa kết nối được. Kiểm tra WebGL và tệp Web.')
    return setTimeout(connected,180)
  }
  sockets=JSON.parse(bridge.sockets)
  events=JSON.parse(bridge.trace)
  prepareComponents()
  sync()
  send({time:.342,play:false})
  for(const e of events){
    const b=document.createElement('button')
    b.textContent=e.visual_phase+' '+e.at.toFixed(2)
    b.title=e.event_id
    b.onclick=()=>{
      $('details').textContent=JSON.stringify(e,null,2)
      if(e.skill_id!==pilot.skill_id){
        $('details').textContent+=' · Chỉ đối chiếu bản ghi, không phát KVHP'
        send({play:false});return
      }
      delete cfg.library
      cfg.factory=true
      if(e.visual_phase==='contact')cfg.scene='multi'
      sync();send({time:e.at+.002,play:false})
    }
    $('trace').append(b)
  }
  draw()
  note('AS48 · 4 socket   /   Factory · '+events.length+' sự kiện đã định tuyến   /   Không ghi gameplay')
  setInterval(()=>{
    $('scrub').value=bridge.time
    $('seconds').value=bridge.time.toFixed(3)+' s'
    $('stats').textContent=`${bridge.nodes} nodes   ·   ${bridge.objects} objects   ·   ${bridge.draws} draws   ·   ribbon ${bridge.history}   ·   ${cfg.library?'FX '+bridge.live+' / '+bridge.poolSize+' · tracks '+bridge.tracks:cfg.factory?'contact '+bridge.contacts+' · neo '+bridge.foot:'Sharp / review'}`
  },150)
}
function review(sp){
  $('qa').innerHTML=`<div class="split"><section>
    <h2>Factory · nguồn và bản ghi 1280 × 720</h2>
    <video id="old" muted controls preload="auto"></video>
    <div class="bar" id="phases"></div>
    <canvas id="matched" width="1280" height="720"></canvas>
    <small id="basis"></small>
    <details><summary>Contact sheet · Factory / Imperial</summary>
    <img src="sword_batch1_contact_sheet_1280x720.png"><img src="imperial.jpg"></details>
    </section><section><h2>Style Bible · V01–V04</h2>
    <small>Timecode đã lưu · chưa xác nhận khả dụng video ngoài hoặc shader gốc.</small>
    <div id="refs"></div><h3>G3   /   ${sp.id}</h3>
    <p id="sourceGate"></p>
    <p>Sharp Energy · mẫu kỹ thuật đã bị bác về mỹ thuật. Imperial chỉ là nghiên cứu. Không dùng hai mẫu làm chuẩn duyệt.</p>
    <div id="checks"></div><p class="badge">Owner · PENDING    /    PvE HOLD</p>
    <button id="report">Xuất phiếu tự kiểm</button>
    </section></div>`
  const v=$('old')
  // Local static servers often lack Range support. Seek the original bytes in memory.
  fetch('sword_batch1_native_1280x720.mp4').then(response=>{
    if(!response.ok)throw Error('Video Factory không khả dụng')
    return response.blob()
  }).then(blob=>{v.src=URL.createObjectURL(blob)}).catch(err=>note(err.message))
  v.onerror=()=>note('Không phát được nguồn video Factory trong trình duyệt này.')
  for(const [name,e] of Object.entries(data.phases)){
    const b=document.createElement('button')
    b.textContent=name
    b.onclick=()=>{
      v.pause()
      if(v.readyState) v.currentTime=e.time_seconds
      else v.onloadedmetadata=()=>{v.currentTime=e.time_seconds}
      const original=doc, at=clock
      try{
        doc=bound()
        clock=e.time_seconds-data.start
        draw()
      $('matched').getContext('2d').drawImage($('sheet'),0,0)
      }finally{doc=original;clock=at;draw()}
      $('basis').textContent=e.basis+' · '+e.time_seconds+'s · cùng kích thước canvas, neo minh họa. Nguồn dùng mốc Factory.'
    }
    $('phases').append(b)
  }
  for(const [id,title,url,times] of data.videos){
    const d=document.createElement('details')
    const time=times.trim().match(/(\d+):(\d+)/)
    const link=document.createElement('a')
    link.href=url+'&t='+(Number(time[1])*60+Number(time[2]))
    link.target='_blank';link.rel='noopener';link.textContent=title
    const label=document.createElement('summary')
    label.textContent=id+' · '+times.trim().slice(0,35)+'…'
    d.append(label,link,document.createElement('br'),times)
    $('refs').append(d)
  }
  $('sourceGate').textContent=data.material.status+' · '+sp.sampling+' · '+sp.jobs.find(j=>j.skill_id===pilot.skill_id).state
  checklist()
}
function checklist(){
  $('checks').replaceChildren()
  const key='studio.G3.'+doc.skill+'.'+doc.sources.map(s=>s.sha).join('.')
  $('checks').append(document.createTextNode(doc.skill))
  const checks=JSON.parse(localStorage.getItem(key)||'{}')
  for(const item of ['G3 · Nguồn và alpha','G3.5 · Tụ lực','G3.5 · Đỉnh','G3.5 · Chạm','Ngữ nghĩa','Tương phản sáng/tối']){
    const l=document.createElement('label'),box=document.createElement('input')
    box.type='checkbox';box.checked=!!checks[item]
    box.onchange=()=>{checks[item]=box.checked;localStorage.setItem(key,JSON.stringify(checks))}
    l.append(box,' '+item);$('checks').append(l)
  }
  $('report').onclick=()=>save({skill:doc.skill,sources:doc.sources,sha,checks,owner:'PENDING',pve:'HOLD'},'G3.json')
}
guard(async()=>{
  ;[pilot,data,sha]=await Promise.all(['pilot.json','reference.json','build.json'].map(fetchJSON))
  $('build').textContent='Godot Web   /   '+sha.sha.slice(0,12)
  const bytes=await fetch('pilot.png').then(r=>r.arrayBuffer())
  const a=await source(bytes,'KVHP','sprite',4,6,24,data.material.source)
  if(a.sha!==sha.atlas)throw Error('SHA-256 · Atlas')
  await attach(a,bytes)
  originalAtlas=a
  doc=fromPilot(pilot,a)
  edit();seek(.19)
  review(await fetchJSON('sp01_a.json'))
  document.querySelector('#legacy a').href='index.html'
  $('web').src='index.html'
  catalog=await fetchJSON("components.json")
  connected()
})()
function prepareComponents(){
  libraryRows=mountLibrary(catalog,(rows,seek)=>{
    cfg.library=rows
    sync()
    if(seek)send({time:rows.length===1 ? .58 : .78,play:false})
  },save,events.find(e=>e.visual_phase==='contact'&&e.skill_id.includes('ngu_kiem.active_02'))?.at??0)
}
