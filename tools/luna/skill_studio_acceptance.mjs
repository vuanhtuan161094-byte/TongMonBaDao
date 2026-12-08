// Focused S06 smoke: actual Studio modules + pinned shards; DOM/storage simulation, not Chromium.
import {readFileSync} from 'node:fs';
const root=new URL('../../docs/design/skill_studio/',import.meta.url);
const paths=["Studio.html","Workbench.js","WorkbenchIntelligence.js","WorkbenchUI.js","Workspace.js","WorkspaceUI.js","INDEX.json","branches/spear/pha_tran_thuong.json","branches/sword/ngu_kiem.json","SHARED.json"];
const files=Object.fromEntries(paths.map(p=>[p,readFileSync(new URL(p,root),'utf8')]));
const result=await (async function acceptance(files){
 class Node {constructor(tag){this.tagName=tag.toUpperCase();this.nodeType=1;this.children=[];this.dataset={};this.style={};this.attributes={};this.className='';this.value='';this._text='';this.open=false;this.hidden=false;this.disabled=false;this.checked=false;this.parentNode=null}
 get childNodes(){return this.children}get textContent(){return this._text+this.children.map(x=>x.textContent).join('')}set textContent(v){this._text=String(v??'');this.children=[]}
 append(...xs){for(let x of xs){if(!x||typeof x!=='object'){const n=new Node('#text');n.textContent=x;x=n}if(x.parentNode){const p=x.parentNode;p.children=p.children.filter(y=>y!==x)}x.parentNode=this;this.children.push(x);if(this.tagName==='SELECT'&&this.children.length===1)this.value=x.value}}
 replaceChildren(...xs){for(const x of this.children)x.parentNode=null;this.children=[];this._text='';if(this.tagName==='SELECT')this.value='';this.append(...xs)}
 remove(){if(this.parentNode)this.parentNode.children=this.parentNode.children.filter(x=>x!==this);this.parentNode=null}
 setAttribute(k,v){this.attributes[k]=String(v)}getAttribute(k){return this.attributes[k]??null}focus(){}select(){}click(){if(this.disabled)throw Error('disabled click');return this.onclick?.()}
 }
 class Storage{constructor(){this.m=new Map()}getItem(k){return this.m.get(k)??null}setItem(k,v){this.m.set(k,String(v))}key(i){return [...this.m.keys()][i]??null}get length(){return this.m.size}}
 const storage=new Storage(),downloads=[],reads=[],document={body:new Node('body'),createElement:t=>new Node(t),getElementById(id){return els.get(id)}},els=new Map(),html=files["Studio.html"];
 for(const m of html.matchAll(/<([a-zA-Z][a-zA-Z0-9]*)\b[^>]*\bid="([^"]+)"[^>]*>/g)){const n=new Node(m[1]);n.id=m[2];els.set(m[2],n);document.body.append(n)}
 const w={localStorage:storage,addEventListener(){},confirm:()=>true};
 const URL={createObjectURL(b){downloads.push(b.parts.join(''));return 'blob:fixture'},revokeObjectURL(){}},Blob=class{constructor(parts){this.parts=parts}};
 const fetch=async url=>{reads.push(url);return {ok:Object.hasOwn(files,url),status:404,json:async()=>JSON.parse(files[url])}};
 const code=html.split('<script>')[1].split('</script>')[0];
 const init=code.replace("json('INDEX.json').then(x=>","const ready=json('INDEX.json').then(x=>").replace("load($('branch').value)}).catch(e=>","return load($('branch').value)}).catch(e=>");
 const src=[...html.matchAll(/<script src="([^"]+)"><\/script>/g)].map(m=>files[m[1]]).join('\n')+'\n'+init+'\nreturn {ready,openStudioScope,render,getScope:()=>requestedScope,pending:tmbS04Pending,getBranch:()=>B?.key};';
 const app=new Function("window","document","fetch","URL","Blob","setTimeout","navigator",src)(w,document,fetch,URL,Blob,()=>{}, {clipboard:{writeText:async()=>{}}});
 await app.ready;
 const W=w.TMBWorkbench,E=w.TMBS04,X=w.TMBS05,I=JSON.parse(files["INDEX.json"]),B=JSON.parse(files["branches/spear/pha_tran_thuong.json"]),id="tmb.skill.spear.pha_tran_thuong.active_01.divine.a",id2="tmb.skill.spear.pha_tran_thuong.ultimate.divine.a",scope={branch:B.key,type:'id',key:id},c=W.scope(I,B,scope);
 let count=0,trace=[];const ok=(b,name)=>{if(!b)throw Error("FAIL "+name);count++;trace.push(name)};
 function find(n,p){if(p(n))return n;for(const x of n.children){const z=find(x,p);if(z)return z}return null}
 function all(n,p){return [...(p(n)?[n]:[]),...n.children.flatMap(x=>all(x,p))]}
 const view=()=>els.get('view'),get=id=>{const e=find(view(),n=>n.dataset.testid===id);if(!e)throw Error('Missing '+id+' '+view().textContent.slice(0,180));return e},click=async id=>{const e=get(id);if(e.disabled)throw Error('disabled '+id);return await e.onclick()},change=(id,val,event='oninput')=>{const e=get(id);e.value=val;e[event]()},journal=()=>JSON.parse(storage.getItem(E.key(c))),task=()=>JSON.parse(storage.getItem(X.taskKey(c))),tab=async label=>{const e=find(els.get('tabs'),n=>n.tagName==='BUTTON'&&n.textContent.includes(label));if(!e)throw Error('Missing main tab '+label);await e.onclick()};
 try{
 ok(app.getBranch()==='sword/ngu_kiem','bootstrap actual Studio + sword shard');
 await app.openStudioScope(scope,'workbench');ok(app.getBranch()===B.key&&get('scope-target').value===id,'open exact cross-branch ID');
 const s06=!!find(view(),n=>n.dataset.testid==='group-loop'),initialEditors=all(view(),n=>n.tagName==='TEXTAREA'&&/^[AB]-/.test(n.dataset.testid||'')).length;
 if(s06){let found=[];for(const k of ['loop','execution','limits','build']){await click('group-'+k);found.push(...all(view(),n=>n.tagName==='TEXTAREA'&&/^A-/.test(n.dataset.testid||'')).map(n=>n.dataset.testid.slice(2)))}ok(found.length===18&&new Set(found).size===18&&W.fields.every(k=>found.includes(k))&&initialEditors===10,'all 18 paired fields, only 10 editors initial');await click('group-loop')}
 change('A-identity','FIXTURE: review pinned lane; no canonical change');change('B-identity','FIXTURE: compare admission only');ok(journal().working.draft.options.A.fields.identity.includes('FIXTURE'),'draft A/B autosave');
 if(s06)await click('group-evidence');const row=B.rows.find(x=>x[0]===id),file=I.catalogs[row[7]];change('A-source-file',file);change('A-source-commit',I.source_ref);change('A-source-locator','/skills/'+row[8]);change('A-consumer-file','godot/runtime/fixture_not_verified.gd');change('A-consumer-commit',I.source_ref);change('A-consumer-locator','fixture_unverified');
 await click('tab-dependency');await click('A-add');change('A-claim-0-state','fixture.lane');change('A-claim-0-event','fixture.hit');change('A-claim-0-receipt','fixture.receipt');change('A-claim-0-channel','GEOMETRY_MARK','onchange');change('A-claim-0-max_uses','1');change('A-claim-0-expiry_seconds','2');await click('A-add');change('A-claim-1-node',id2,'onchange');change('A-claim-1-role','CONSUME','onchange');change('A-claim-1-state','fixture.lane');change('A-claim-1-event','fixture.hit');change('A-claim-1-receipt','fixture.consume');change('A-claim-1-channel','ARMOR_DOWN','onchange');await click('analyze');
 const an=E.analyze(I,B,c,journal().working);ok(an.issues.some(x=>x.code==='GEOMETRY_NOT_ARMOR_DOWN')&&an.relations.A.length===1,'dependency HOLD and declared edge');
 ok(an.locators.A[0].status==='MATCH_DERIVED_PIN_NOT_LIVE'&&an.locators.A[1].status==='SUPPLIED_UNVERIFIED','source vs consumer authority');
 if(s06){ok(all(view(),n=>n.className==='flow-edge').length===1,'declared dependency rendered as flow edge');change('issue-filter','HOLD','onchange');ok(view().textContent.includes('GEOMETRY_NOT_ARMOR_DOWN'),'HOLD filter preserves conflict')}
 await click('tab-history');change('decision-choice','HOLD','onchange');change('decision-reason','FIXTURE: consumer not verified; no approval');await click('record-decision');ok(journal().history[0].kind==='DECISION','decision recorded');await click('snapshot');ok(journal().history.length===2,'snapshot recorded');
 await click('tab-draft');if(s06)await click('group-loop');change('A-identity','FIXTURE: edited after snapshot');await click('tab-history');get('compare-left').value='1';await click('compare-version');await click('restore');ok(journal().history.length===4&&journal().working.draft.options.A.fields.identity.includes('review pinned lane')&&journal().history[2].working.draft.options.A.fields.identity.includes('edited'),'restore preserves before/after');
 if(s06)await click('open-ai');else await tab('Hồ sơ & AI');ok(get('ai-scope-target').value===id,'exact scope retained across main tabs');
 change('task-title','FIXTURE review lane authority');change('task-question','Which declared state can be read? Keep consumer unverified and all HOLD.');change('task-phase','READY_FOR_REVIEW','onchange');get('task-focus-picker').value=id2;await click('add-focus');await click('save-task');ok(task().phase==='READY_FOR_REVIEW','actual task saved');
 await click('make-plan');const plan=get('workspace-output').value;ok(plan.length>0&&JSON.parse(plan).route.source_ids.includes(id2),'read plan exact focus');
 await click('make-packet');const handoff=get('workspace-output').value,p=JSON.parse(handoff);ok(handoff.length<=12000&&p.approval==='NOT_GRANTED'&&p.decision.latest_recorded.choice==='HOLD','bounded handoff preserves decision');
 if(s06)ok(get('context-budget').textContent.includes(String(handoff.length)),'context meter real packet length');
 await click('workspace-tab-library');ok(view().textContent.includes('2 / 2 hồ sơ'),'library finds both records');await click('backup-all');const bk=JSON.parse(downloads.at(-1));ok(bk.records.length===2,'full backup real records');
 storage.setItem('fixture.game.save','never-touch');const dst=new Storage(),restored=[];for(const rec of bk.records){const prep=X.prepare(dst,rec,I,B);restored.push(X.restore(dst,prep))}ok(restored.every(x=>x==='RESTORE_EMPTY')&&dst.getItem(E.key(c))===storage.getItem(E.key(c))&&dst.getItem(X.taskKey(c))===storage.getItem(X.taskKey(c)),'actual empty-store restoration roundtrip');
 get('backup-paste').value=JSON.stringify(bk);await click('inspect-backup');await click('preview-restore');ok(!get('apply-restore').disabled&&view().textContent.includes('IDENTICAL_NOOP'),'UI restore preview identical');await click('apply-restore');ok(storage.getItem('fixture.game.save')==='never-touch','restore no game save change');
 await click('workspace-tab-task');ok(get('task-title').value===task().title,'task recovered after library');
 const utf8=s=>unescape(encodeURIComponent(s)).length;return {count,trace,plan_chars:plan.length,plan_bytes:utf8(plan),handoff_chars:handoff.length,handoff_bytes:utf8(handoff),backup_chars:JSON.stringify(bk).length,history:journal().history.length,read_files:reads,full_journal_chars:JSON.stringify(journal()).length,scope:id,fields:W.fields.length,initial_editors:initialEditors,restored};
 }catch(e){return {count,trace,error:e.message,view:view().textContent.slice(-1200),reads}}
})(files);
console.log(JSON.stringify(result,null,2));
if(result.error)process.exitCode=1;
