'use strict';
window.TMBWorkbench=(function makeWorkbench(){
 const schema='tmb-skill-workbench-draft-v1',fields=['identity','trigger','producer','owned_state','admission','target_geometry','commit','payoff','cost','cap_stack_expiry','fallback','counterplay','attributes','passive_innate','realm_lineage','build_tradeoff','party_interactions','blockers'],evidenceFields=['source','consumer'],decisions=['PENDING','PREFER_A','PREFER_B','HOLD','REJECT_BOTH'],budget=12000;
 const assert=(x,m)=>{if(!x)throw Error(m)},sha=x=>typeof x==='string'&&/^[0-9a-f]{40}$/.test(x),str=(x,n=1500)=>typeof x==='string'&&x.length<=n,plain=x=>x!==null&&typeof x==='object'&&!Array.isArray(x),exact=(o,keys)=>plain(o)&&Object.keys(o).length===keys.length&&keys.every(k=>Object.hasOwn(o,k)),serialize=x=>JSON.stringify(x,null,2),emptyEvidence=()=>({file:'',commit:'',locator:''}),emptyOption=()=>({fields:Object.fromEntries(fields.map(k=>[k,''])),source:emptyEvidence(),consumer:emptyEvidence()}),normalize=x=>String(x??'').trim();
 function scope(I,B,s){
  assert(B&&I.branches[B.key]&&B.source_ref===I.source_ref,'Shard/index mismatch');
  const type=s.type,key=s.key;assert(['branch','family','id','direction','build'].includes(type)&&str(key,300),'Invalid scope');
  let r=null,d=null,b=null,f=null;
  if(type==='branch')assert(key===B.key,'Wrong branch');
  if(type==='id'){r=B.rows.find(x=>x[0]===key);assert(r,'Unknown exact node');f=r[2];if(['a','b'].includes(r[4]))d=B.design.directions.find(x=>x.key===B.key+'/'+r[4])||null}
  if(type==='family'){f=key;assert(B.rows.some(x=>x[2]===key),'Unknown family')}
  if(type==='direction'){d=B.design.directions.find(x=>x.key===key);assert(d,'Unknown exact direction')}
  if(type==='build'){for(const dir of B.design.directions){const x=dir.builds.find(y=>y.ref===key);if(x){d=dir;b=x;break}}assert(b,'Unknown exact build')}
  const file=r?I.catalogs[r[7]]:null;
  const refs=[B.pointers.latest_branch,B.pointers.quality,d?.pointer,b?.pointer,b?.inherited?.pointer].filter(Boolean).map(pointer=>({file:I.register,blob:I.source_blobs[I.register],pointer}));
  const note=f?B.design.profile?.family_notes.find(x=>x.id===f):null;if(note)refs.push({file:I.register,blob:I.source_blobs[I.register],pointer:note.pointer,role:'EARLIER_PROPOSAL_ONLY'});
  if(d?.signature)refs.push({file:I.handoff,blob:I.source_blobs[I.handoff],pointer:d.signature.selection_pointer,role:'FROZEN_SELECTION'});
  if(r)refs.push({file,blob:I.source_blobs[file],pointer:'/skills/'+r[8],role:'RAW_SOURCE'});
  const metrics=r?Object.fromEntries(B.source_fields.map((k,j)=>[k,B.source_rows[B.rows.indexOf(r)][j]])):null;
  const baseline={coverage:B.design.coverage,identity:B.design.latest?.identity||B.design.profile?.loop||null,loop:d?.decision||null,tradeoff:d?.tradeoff||null,build:b?{ref:b.ref,summary:b.summary}:null,source:metrics?{id:r[0],parent:r[5],tier:r[3],lineage:r[4],rare:r[6],metrics}:null,earlier_proposal:note?.proposal||null};
  return {scope:{branch:B.key,type,key},index_pin:I.source_ref,refs,baseline,locks:I.locks,held:I.held,alias_hold:!!r?.[9],rare_hold:!!r?.[6],label_hold:!!B.design.profile?.label_conflict};
 }
 function create(ctx){return {schema,mode:'LOCAL_DRAFT_ONLY',index_pin:ctx.index_pin,scope:{...ctx.scope},options:{A:emptyOption(),B:emptyOption()},decision:{choice:'PENDING',reason:''}}}
 function validate(d,ctx){
  assert(exact(d,['schema','mode','index_pin','scope','options','decision'])&&d.schema===schema&&d.mode==='LOCAL_DRAFT_ONLY'&&sha(d.index_pin),'Invalid draft schema');
  assert(exact(d.scope,['branch','type','key'])&&Object.keys(ctx.scope).every(k=>d.scope[k]===ctx.scope[k]),'Draft scope mismatch');
  assert(exact(d.options,['A','B']),'Expected two local alternatives');
  for(const o of Object.values(d.options)){assert(exact(o,['fields','source','consumer'])&&exact(o.fields,fields)&&fields.every(k=>str(o.fields[k])),'Invalid fields or field >1500 chars');for(const k of evidenceFields)assert(exact(o[k],['file','commit','locator'])&&str(o[k].file,300)&&str(o[k].commit,40)&&str(o[k].locator,300),'Invalid evidence locator')}
  assert(exact(d.decision,['choice','reason'])&&decisions.includes(d.decision.choice)&&str(d.decision.reason,1500),'Invalid local decision');
  assert(serialize(d).length<=64000,'Draft >64000 chars');return d;
 }
 function delta(d,ctx){validate(d,ctx);const base={identity:ctx.baseline.identity,counterplay:ctx.baseline.tradeoff,build_tradeoff:ctx.baseline.build?.summary};return fields.filter(k=>normalize(d.options.A.fields[k])||normalize(d.options.B.fields[k])).map(k=>({field:k,reference:base[k]??null,A:d.options.A.fields[k],B:d.options.B.fields[k],comparison:normalize(d.options.A.fields[k])===normalize(d.options.B.fields[k])?'SAME_TEXT':'DIFFERENT_TEXT'}))}
 function conflicts(d,ctx){
  validate(d,ctx);const issues=[],add=(code,severity,message)=>issues.push({code,severity,message});
  if(d.index_pin!==ctx.index_pin)add('STALE_PIN','BLOCK','Draft pin differs; export draft for recovery, recreate against current shard. No automatic rebase.');
  if(ctx.alias_hold)add('ALIAS_HOLD','HOLD','Exact ID/node_id conflict remains frozen.');
  if(ctx.rare_hold)add('RARE_HOLD','HOLD','Rare node remains gated.');
  if(ctx.label_hold)add('LABEL_HOLD','HOLD','Source/master branch label conflict remains unresolved.');
  for(const [letter,o] of Object.entries(d.options)){const active=Object.values(o.fields).some(x=>normalize(x));if(!active)continue;
   for(const k of ['identity','trigger','producer','owned_state','admission','payoff','cost','cap_stack_expiry','fallback','counterplay','realm_lineage'])if(!normalize(o.fields[k]))add(letter+'_MISSING_'+k,'REVIEW','Missing '+letter+' '+k+'; unknown, not inferred.');
   for(const k of evidenceFields){const e=o[k];if(!e.file.trim()||!sha(e.commit)||!e.locator.trim())add(letter+'_'+k.toUpperCase()+'_UNPINNED','REVIEW','Missing exact '+k+' file/40-char commit/pointer or symbol for '+letter+'.');else add(letter+'_'+k.toUpperCase()+'_UNVERIFIED','REVIEW','Locator supplied; actual source/consumer not verified in browser.')}
   const payload=Object.values(o.fields).join('\n');if(/(?:unlock\s+root|root\s+on|bật\s+root|merge\s+main|reset\s+save|cancel\s+ci|hủy\s+ci|runtime\s+write)/i.test(payload))add(letter+'_LOCK_TEXT','HOLD','Possible LOCK overlap; textual heuristic, human review required.');
  }
  const dif=delta(d,ctx);if(dif.length&&!dif.some(x=>x.comparison==='DIFFERENT_TEXT'))add('AB_IDENTICAL','REVIEW','No textual difference between supplied A/B fields.');
  if(d.decision.choice!=='PENDING'&&!d.decision.reason.trim())add('DECISION_REASON','REVIEW','Decision requires rationale.');
  if(['PREFER_A','PREFER_B'].includes(d.decision.choice)&&!Object.values(d.options[d.decision.choice.slice(-1)].fields).some(x=>normalize(x)))add('EMPTY_CHOICE','REVIEW','Preferred alternative has no draft fields.');
  add('FREEZE','HOLD','W01–W04 frozen; no selection becomes canonical and no runtime work is authorized.');
  return issues;
 }
 function packet(d,ctx){const issues=conflicts(d,ctx);assert(d.index_pin===ctx.index_pin,'Stale draft pin; packet blocked');const p={schema:'tmb-skill-workbench-packet-v1',mode:'FROZEN_DRAFT_REVIEW_ONLY',approval:'NOT_GRANTED',live_head:null,index_pin:ctx.index_pin,scope:ctx.scope,authority:{locks:ctx.locks,held:ctx.held,refs:ctx.refs},baseline:ctx.baseline,draft:d,delta:delta(d,ctx).map(({field,comparison})=>({field,comparison})),conflicts:issues,handoff:'Fetch live PR72 HEAD and verify exact source/consumer and locks before any owner-authorized reopening. No canonical edits or runtime activation.'};assert(serialize(p).length<=budget,'Packet >12000 characters; narrow or shorten draft, no truncation');return p}
 return {schema,fields,evidenceFields,decisions,budget,scope,create,validate,delta,conflicts,packet,serialize};
})();
window.renderTMBWorkbench=function renderWorkbench(v,{I,B,selected,selectedDirection,selectedBuild,family}){
 const W=window.TMBWorkbench,el=(tag,t)=>{const n=document.createElement(tag);if(t!==undefined)n.textContent=t;return n},button=(t,fn)=>{const b=el('button',t);b.type='button';b.onclick=fn;return b},box=(cls='box')=>{const n=el('div');n.className=cls;return n},sel=items=>{const n=el('select');for(const [k,t] of items){const o=el('option',t);o.value=k;n.append(o)}return n},pre=o=>el('pre',W.serialize(o)),field=(k,n)=>{const wrap=el('label',k);wrap.append(n);return wrap},note=el('p'),body=box(),scopeType=sel([['branch','Nhánh'],['family','Họ kỹ năng'],['id','Exact ID'],['direction','Hướng'],['build','Build']]),target=sel([]);
 const titles={identity:'Bản sắc',trigger:'Kích hoạt',producer:'Producer / receipt',owned_state:'Trạng thái sở hữu',admission:'Điều kiện',target_geometry:'Hình học mục tiêu',commit:'Thời điểm chốt',payoff:'Hiệu quả',cost:'Chi phí',cap_stack_expiry:'Trần / stack / hết hạn',fallback:'Fallback',counterplay:'Khắc chế',attributes:'Thuộc tính',passive_innate:'Nội tại / thiên phú',realm_lineage:'Tiến hóa / lineage',build_tradeoff:'Build / đánh đổi',party_interactions:'Tương tác đội',blockers:'Blocker'};
 let ctx,d,key,readError=false,dirty=false;
 v.append(el('h3','S03 · Workbench bản nháp'),el('p','DESIGN FREEZE · Chỉ lưu cục bộ, không thay đổi Atlas/register/runtime. A/B là hai phương án nháp, không phải hướng Tiên A/B. Chưa xác minh live HEAD.'),field('Loại hồ sơ',scopeType),field('Phạm vi chính xác',target),note,body);
 scopeType.value=selected?'id':selectedBuild?'build':selectedDirection?'direction':family?'family':'branch';
 const defaultTarget=selected?.[0]||selectedBuild||selectedDirection||family||B.key;
 function choices(){const t=scopeType.value;if(t==='branch')return [[B.key,B.name]];if(t==='id')return B.rows.map(r=>[r[0],r[1]+' · '+r[0]]);if(t==='family')return [...new Set(B.rows.map(r=>r[2]))].map(x=>[x,x]);if(t==='direction')return B.design.directions.map(x=>[x.key,x.role+' · '+x.key]);return B.design.directions.flatMap(x=>x.builds.map(y=>[y.ref,x.key+' · '+y.ref]))}
 function setChoices(preferred){target.replaceChildren();for(const [k,t] of choices()){const o=el('option',t);o.value=k;target.append(o)}if(choices().some(x=>x[0]===preferred))target.value=preferred;load()}
 function save(){try{W.validate(d,ctx);localStorage.setItem(key,W.serialize(d));dirty=false;note.textContent='Đã lưu bản nháp tại trình duyệt này · chưa có phê duyệt.';return true}catch(e){dirty=true;note.textContent='Chưa lưu: '+e.message+' — sao lưu JSON trước khi rời tab.';return false}}
 function load(){body.replaceChildren();readError=false;dirty=false;if(!target.value){note.textContent='Không có hồ sơ đúng loại; không tạo giả.';return}try{ctx=W.scope(I,B,{type:scopeType.value,key:target.value});key='tmb.skill.workbench.v1:'+JSON.stringify(ctx.scope);d=W.create(ctx);try{const raw=localStorage.getItem(key);if(raw)d=W.validate(JSON.parse(raw),ctx)}catch(e){readError=true;note.textContent='Không đọc được bản lưu: '+e.message+'; chưa ghi đè.'}if(!readError)note.textContent=d.index_pin===ctx.index_pin?'Pin nguồn '+ctx.index_pin.slice(0,8)+' · bản nháp cục bộ':'STALE PIN — chỉ xuất bản nháp để lưu, không tạo context packet.';draw()}catch(e){note.textContent=e.message}}
 function draw(){body.replaceChildren();const summary=el('details');summary.open=true;summary.append(el('summary','Hồ sơ nguồn cố định / baseline'),pre({scope:ctx.scope,pin:ctx.index_pin,baseline:ctx.baseline,refs:ctx.refs,locks:ctx.locks,held:ctx.held}));body.append(summary);const grid=box('grid2'),controls=[],report=box(),output=el('textarea');output.readOnly=true;output.placeholder='Context packet hoặc JSON bản nháp';const msg=el('p');
 const stale=d.index_pin!==ctx.index_pin,locked=stale||readError;
 for(const letter of ['A','B']){const p=box('box '+letter.toLowerCase()),o=d.options[letter];p.append(el('h3','Phương án '+letter));for(const k of W.fields){const n=el('textarea');n.value=o.fields[k];n.maxLength=1500;n.rows=2;n.style.minHeight='56px';n.disabled=locked;n.oninput=()=>{o.fields[k]=n.value;dirty=true;update()};p.append(field(titles[k],n));controls.push(n)}for(const k of W.evidenceFields){p.append(el('h4',k==='source'?'Source · locator':'Consumer · locator'));for(const [f,max] of [['file',300],['commit',40],['locator',300]]){const n=el('input');n.maxLength=max;n.value=o[k][f];n.disabled=locked;n.placeholder=f==='commit'?'Full commit SHA':f==='locator'?'JSON pointer / symbol / exact line':'Repo path';n.oninput=()=>{o[k][f]=n.value;dirty=true;update()};p.append(field(f,n))}}grid.append(p)}
 const choose=sel(W.decisions.map(x=>[x,x]));choose.value=d.decision.choice;choose.disabled=locked;choose.onchange=()=>{d.decision.choice=choose.value;dirty=true;update()};const reason=el('textarea');reason.maxLength=1500;reason.rows=2;reason.style.minHeight='56px';reason.value=d.decision.reason;reason.disabled=locked;reason.oninput=()=>{d.decision.reason=reason.value;dirty=true;update()};
 const saving=button('Lưu nháp',()=>{save();update()});saving.disabled=locked;
 const exportDraft=button('Xuất JSON nháp',()=>{output.value=W.serialize(d);output.focus();output.select();msg.textContent='Sao chép JSON để lưu hoặc chuyển thiết bị.'});
 const exportPacket=button('Tạo context packet',()=>{try{output.value=W.serialize(W.packet(d,ctx));msg.textContent=output.value.length+' ký tự · chưa cấp quyền';output.focus();output.select()}catch(e){output.value='';msg.textContent=e.message}});exportPacket.disabled=locked;
 const importText=el('textarea');importText.placeholder='Dán JSON bản nháp đúng phạm vi';const importBtn=button('Nhập nháp (thay bản cục bộ)',()=>{try{if(!confirm('Thay bản nháp cục bộ? Hãy xuất bản hiện tại trước.'))return;const next=W.validate(JSON.parse(importText.value),ctx);if(next.index_pin!==ctx.index_pin)throw Error('Pin khác; không tự rebase');d=next;readError=false;save();draw()}catch(e){msg.textContent=e.message}});
 const reset=button('Tạo lại nháp theo pin hiện tại',()=>{if(!confirm('Thay nháp cục bộ bằng bản trống? Hãy xuất nháp cũ trước.'))return;d=W.create(ctx);readError=false;save();draw()});
 body.append(grid,el('h3','Quyết định thiết kế cục bộ · NOT APPROVED'),field('Lựa chọn',choose),field('Lý do',reason),saving,exportDraft,exportPacket,reset,report,output,msg,field('Nhập bản nháp',importText),importBtn);
 function update(){report.replaceChildren(el('h3','Delta / xung đột'));try{const dif=W.delta(d,ctx),issues=W.conflicts(d,ctx);const table=el('table'),thead=el('tr');for(const t of ['Trường','Tham chiếu frozen (nếu có)','Nháp A','Nháp B','Delta'])thead.append(el('th',t));table.append(thead);for(const x of dif){const row=el('tr');for(const t of [titles[x.field],x.reference===null?'UNKNOWN':typeof x.reference==='string'?x.reference:JSON.stringify(x.reference),x.A||'—',x.B||'—',x.comparison])row.append(el('td',t));table.append(row)}report.append(dif.length?table:el('p','Chưa có thay đổi nháp.'),el('p','Kiểm tra cấu trúc / gợi ý từ khóa, không xác minh ngữ nghĩa hay consumer.'),...issues.map(x=>el('p',x.severity+' · '+x.code+' — '+x.message)));if(dirty)note.textContent='Có chỉnh sửa chưa lưu · bấm Lưu nháp hoặc xuất JSON.';output.value=''}catch(e){report.append(el('p',e.message));output.value=''}}
 update();
 }
 // Preserve edits before changing scope or leaving the existing Studio tab.
 let oldType=scopeType.value,oldTarget='';
 function guard(){if(!dirty)return true;if(save())return true;return confirm('Không lưu được. Rời hồ sơ và bỏ thay đổi chưa lưu?')}
 scopeType.onchange=()=>{if(!guard()){scopeType.value=oldType;return}oldType=scopeType.value;setChoices('');oldTarget=target.value};
 target.onchange=()=>{if(!guard()){target.value=oldTarget;return}load();oldTarget=target.value};
 // Autosave on input to avoid losing local work on Studio navigation, without touching the repo.
 body.addEventListener('input',e=>{if(dirty&&!readError&&d.index_pin===ctx.index_pin&&e.target!==body)save()});
 setChoices(defaultTarget);oldTarget=target.value;
};
