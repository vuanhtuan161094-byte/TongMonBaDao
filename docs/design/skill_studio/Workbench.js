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
