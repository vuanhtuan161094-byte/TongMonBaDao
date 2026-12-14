const limits={
 delay:['Trễ (s)',0,1.99,.01],life:['Vòng đời (s)',.01,2,.01],scale:['Tỷ lệ',.05,5,.05],opacity:['Độ đậm',0,1,.01],
 z:['Lớp sâu',-4,4,1],count:['Số hạt',1,20,1],px:['Pivot X',0,1,.01],py:['Pivot Y',0,1,.01],
 x:['Gốc X',-640,640,1],y:['Gốc Y',-360,360,1],dx:['Đi ΔX',-1280,1280,1],dy:['Đi ΔY',-720,720,1],
 arc:['Độ cong',-400,400,1],radius:['Tỏa tròn',0,600,1],angle:['Góc °',-360,360,1],spin:['Xoay °',-720,720,1]}
export function emitter(id,patch={}){
 const defaults={
 V02:{spin:230},V03:{angle:-15},V05:{y:-35},V07:{py:.72},V08:{count:13,arc:70,spin:210,radius:265},
 V09:{dy:-65,y:45},V12:{x:-350,dx:700,arc:40},V14:{blend:'lens'},V15:{count:20,radius:240,tint:'#ffd489'},
 V17:{dy:-38},'V12-24':{x:-320,dx:640}}
 return {id,on:true,tint:'#ffffff',blend:'mix',trigger:'clock',parent:-1,delay:0,life:1.65,scale:1,opacity:1,
 z:0,count:1,px:.5,py:.5,x:0,y:0,dx:0,dy:0,arc:0,radius:170,angle:0,spin:0,...defaults[id],...patch}
}
export function showcase(){
 const hit={trigger:'contact',x:115}
 return [
 emitter('V02',{x:-246,life:.51,scale:.64,tint:'#ffe2a5'}),
 emitter('V12-24',{x:-246,dx:361,delay:.27,life:.37,arc:0,scale:.78}),
 emitter('V07',{...hit,life:1.36,z:-4,y:50}),
 emitter('V06',{...hit,life:.74,z:-2,y:46,scale:1.32,blend:'add',tint:'#ffbf78'}),
 emitter('V05',{...hit,life:.69,z:1,y:-23,scale:.87}),
 emitter('V08',{trigger:'parent',parent:4,delay:.04,x:115,z:2,life:.84,scale:.86}),
 emitter('V15',{trigger:'parent',parent:4,x:115,z:3,life:1.12,blend:'add',radius:305}),
 emitter('V08-25',{...hit,delay:.18,y:10,dy:-105,z:1,life:1.15})]
}
export function validateRows(rows,catalog){
 if(!Array.isArray(rows)||!rows.length||rows.length>24)throw Error('Cần 1–24 lớp')
 for(const [i,row] of rows.entries()){
   if(!Object.hasOwn(catalog,row.id)||typeof row.id!=='string'||typeof row.on!=='boolean'||typeof row.tint!=='string'||!/^#[a-f0-9]{6}$/i.test(row.tint)
    ||!['mix','add','lens'].includes(row.blend)||!['clock','parent','contact'].includes(row.trigger)
    ||!Number.isInteger(row.parent)||row.parent>=i||row.parent<(row.trigger==='parent'?0:-1))throw Error('Lớp không hợp lệ '+(i+1))
   for(const [key,[,lo,hi,step]] of Object.entries(limits)){
     const v=row[key]
     if(!Number.isFinite(v)||v<lo||v>hi||step===1&&!Number.isInteger(v))throw Error(key+' · '+lo+'…'+hi)
   }
 }
 return rows
}
export function mountLibrary(catalog,change,save,anchor){
 const $=id=>document.getElementById(id)
 let rows=showcase(),index=4
 $('library').innerHTML=`<h3>THƯ VIỆN   /   V01–V18</h3>
 <select id="part">${Object.entries(catalog).map(([k,v])=>`<option value="${k}">${k} · ${v.title}</option>`).join('')}</select>
 <div class="bar"><button id="solo">Xem riêng</button><button id="append">+ Lớp</button><button id="demo">Tổ hợp</button></div>
 <div id="strips"></div><div class="bar"><button id="mute"></button><button id="drop">Xóa lớp</button>
 <button id="writeMix">Lưu</button><button id="readMix">Mở</button><input type="file" accept=".json" id="mixFile" hidden></div>
 <small id="feedback"></small><div id="params" class="controls"></div><small id="sourceInfo"></small>`
 const emit=(seek=false)=>{validateRows(rows,catalog);change(rows,seek)}
 function render(){
   const row=rows[index], spec=catalog[row.id]
   $('mute').textContent=row.on?'Ẩn':'Hiện'
   $('append').disabled=rows.length===24
   $('drop').disabled=rows.length===1
   $('sourceInfo').textContent=spec.rights+' · '+spec.review
   $('sourceInfo').title=spec.source+' · '+spec.sha256
   const start=i=>rows[i].delay+(rows[i].trigger==='parent'?start(rows[i].parent):rows[i].trigger==='contact' ? anchor : 0)
   function strips(){
     $('strips').replaceChildren(...rows.map((r,i)=>{
       const b=document.createElement('button')
       b.textContent=(i+1)+'   '+r.id+' · '+catalog[r.id].title.split(' · ')[0]+'   '+(r.trigger==='parent'?'↳ '+(r.parent+1):r.trigger)
       b.classList.toggle('active',i===index)
       b.style.opacity=r.on?1:.45
       b.style.backgroundImage=`linear-gradient(90deg,transparent ${50*start(i)}%,#35756980 0 ${50*(start(i)+r.life)}%,transparent 0)`
       b.onclick=()=>{index=i;render()}
       return b
     }))
   }
   strips()
   const fields=$('params')
   fields.replaceChildren()
   function control(key,label,values){
     const l=document.createElement('label'),el=document.createElement(values?'select':'input')
     l.textContent=label
     if(values)for(const v of values)el.add(new Option(v,v))
     else if(key==='tint')el.type='color'
     else [el.type,el.min,el.max,el.step]=['number',...limits[key].slice(1)]
     el.id='fx-'+key
     el.value=row[key]
     el.onchange=()=>{
       if(!el.checkValidity()||el.value===''){el.value=row[key];return}
       row[key]=limits[key]?Number(el.value):el.value
       emit();strips()
     }
     l.append(el);fields.append(l)
   }
   control('tint','Màu')
   control('blend','Hòa trộn',['mix','add','lens'])
   control('trigger','Điểm bắt đầu',['clock','contact',...(index?['parent']:[])])
   if(index){
     const parent=document.createElement('select')
     for(let i=0;i<index;i++)parent.add(new Option('Cha '+(i+1)+' · '+rows[i].id,i))
     if(row.parent<0)row.parent=index-1
     parent.value=row.parent
     parent.onchange=()=>{row.parent=Number(parent.value);emit();strips()}
     fields.append(parent)
   }
   for(const [key,[label]] of Object.entries(limits))control(key,label)
 }
 function reset(next,i=0){rows=validateRows(next,catalog);index=i;render();emit(true)}
 $('solo').onclick=()=>reset([emitter($('part').value)])
 $('append').onclick=()=>reset([...rows,emitter($('part').value)],rows.length)
 $('demo').onclick=()=>reset(showcase(),4)
 $('mute').onclick=()=>{rows[index].on=!rows[index].on;render();emit()}
 $('drop').onclick=()=>{
   if(rows.some(r=>r.trigger==='parent'&&r.parent===index)){$('feedback').textContent='Chuyển lớp con sang cha khác trước khi xóa.';return}
   rows.splice(index,1)
   for(const r of rows)if(r.parent>=index)r.parent--
   reset(rows,Math.min(index,rows.length-1))
 }
 $('writeMix').onclick=()=>save({version:1,rows},'studio-components.json')
 $('readMix').onclick=()=>$('mixFile').click()
 $('mixFile').onchange=async e=>{
   try{
     const file=e.target.files[0]
     if(!file||file.size>65536)throw Error('Tối đa 64 KiB')
     const doc=JSON.parse(await file.text())
     if(doc.version!==1)throw Error('Sai phiên bản')
     reset(doc.rows);$('feedback').textContent='Đã mở tổ hợp'
   }catch(err){$('feedback').textContent=err.message}
   e.target.value=''
 }
 render()
 return ()=>rows
}
