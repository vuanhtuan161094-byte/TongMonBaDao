#!/usr/bin/env node
// Companion to tmb_context.py. Original project-local implementation; no package install or network access.
"use strict";
function normalize(s){return String(s).toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g,"").replace(/đ/g,"d").replace(/[^a-z0-9]+/g," ").trim();}

function routeTask(index,task,explicit){
 const reg=index.skill_routing, input=" "+normalize(task)+" ";
 if(explicit&&!Object.hasOwn(index.domains,explicit))throw Error("Unknown domain");
 const hits=reg.rules.map(r=>({...r,matched:r.terms.filter(t=>input.includes(" "+normalize(t)+" "))})).filter(r=>r.matched.length).sort((a,b)=>b.priority-a.priority||b.matched.length-a.matched.length||a.domain.localeCompare(b.domain));
 const opening=input.slice(0,240);
 const meta=hits.find(r=>r.skill==="tmb-luna-final");
 const projectOptimization=meta&&/\b(project optimization|toi uu du an|toi uu hoa du an|skill harness integration|skill router|intelligent harness completion|harness completion|skill discovery engine|intelligent harness cross system synchronization|cross system synchronization)\b/.test(opening);
 const mandatory=hits.find(r=>r.domain==="vfx");
 if(mandatory&&explicit&&explicit!=="vfx"&&!(projectOptimization&&explicit==="ci"))return {status:"scope_conflict",domain:explicit,required:"vfx",skills:[],note:"VFX routing is mandatory; reconcile exact owner scope before writes."};
 const best=projectOptimization&&(!explicit||explicit==="ci")?meta:mandatory||(explicit?hits.find(r=>r.domain===explicit):hits[0]);
 const domain=explicit||best?.domain;
 if(!domain)return {status:"capability_gap",skills:[],discovery:{...reg.discovery},note:"Select only a generic public capability query; never send task or repo data."};
 const tied=!explicit&&!mandatory&&hits.some(r=>r.priority===best.priority&&r.matched.length===best.matched.length&&r.domain!==best.domain);
 if(tied)return {status:"ambiguous",candidates:[...new Set(hits.filter(r=>r.priority===best.priority&&r.matched.length===best.matched.length).map(r=>r.domain))],skills:[],note:"Use explicit domain after inspecting task; no automatic writes."};
 const skill=best?.skill||reg.domain_defaults[domain];
 const skills=[...new Set([reg.coordinator,skill])].map(n=>`.agents/skills/${n}/SKILL.md`);
 const motion=reg.character_motion;
 const selected=skill==="tmb-character-studio" && motion ? Object.entries(motion.modules)
  .filter(([,terms])=>terms.some(t=>input.includes(" "+normalize(t)+" "))).map(([id])=>id) : [];
 const assignment=selected.length ? {resume:motion.resume,document:motion.document,lead:motion.lead,review:motion.review,scope:motion.scope,modules:[...new Set([...selected,"CA12"])]} : null;
 return {status:"routed",domain,skills,...(assignment?{character_motion:assignment}:{}),matched:best?.matched||[],other_domains:[...new Set(hits.map(r=>r.domain).filter(d=>d!==domain))],read_first:index.read_first,documents:index.domains[domain].documents,source_roots:index.domains[domain].roots,detail_paths:index.checkpoint_sections?.[domain]||[],method_sources:index.skill_routing.method_sources?.[domain]||null,note:"Metadata only. Read selected skill and exact scoped authority; other domains are hints, not authorization."};
}

function recoveryPacket(index,checkpoint,route,head,branch,cap=12000){
 if(!Number.isInteger(cap)||cap<4000||cap>16000)throw Error("budget must be 4000..16000");
 if(!/^[a-f0-9]{40}$/.test(head)||branch!==index.branch)throw Error("wrong HEAD/branch");
 if(!checkpoint.includes("<!-- TMB_CURRENT_STATUS_BEGIN -->")||!checkpoint.includes("<!-- TMB_CURRENT_STATUS_END -->"))throw Error("missing canonical status markers");
 const lines=checkpoint.split("\n"), domain=route.domain;
 const qmap={save:"Q01",economy:"Q02",pve:"Q03",sect_map:"Q04",uiux:"Q04",skills:"Q05",combat:"Q05",art:"Q06",vfx:"Q06"};
 const queue=qmap[domain];
 const candidates=lines.map((s,i)=>({s,i:i+1})).filter(({s,i})=>i<=6&&s.length||domain&&s.startsWith("| "+domain+" |")||queue&&new RegExp("^\\d+\\. \\*\\*"+queue+"\\b").test(s));
 const out={head,branch,...(route.character_motion?{character_motion:route.character_motion}:{}),canonical:"CURRENT_CHECKPOINT.md",route_status:route.status,domain:domain||null,skills:route.skills||[],...(["skills","combat"].includes(domain)?{documents:route.documents}:{}),...(["vfx","skills"].includes(domain)?{method_sources:route.method_sources}:{}),checkpoint_chars:checkpoint.length,detail_paths:index.checkpoint_sections?.[domain]||[],excerpts:[],omitted:true,note:"Exact committed excerpts only, not a complete status or latest remote proof. Check live PR72 HEAD. Open detail_paths and read omitted relevant ranges and source evidence before writes; never infer acceptance from preview. NEXT_CHAT_HANDOFF.md is pointer only."};
 const size=()=>JSON.stringify(out).length;
 for(const {s,i} of candidates){
  const limit=i<=6?1000:2400;
  let excerpt=s.length<=limit?s:s.slice(0,Math.floor(limit/2))+" […] "+s.slice(-Math.floor(limit/2));
  const row={line:i,original_chars:s.length,truncated:s.length>limit,excerpt};
  out.excerpts.push(row);
  if(size()>cap){out.excerpts.pop();break;}
 }
 out.omitted=candidates.length!==out.excerpts.length||out.excerpts.some(x=>x.truncated)||lines.length>candidates.length;
 if(size()>cap)throw Error("metadata exceeds budget");
 return out;
}

function selfTest(index,checkpoint,head,branch){
 const cases=[["thiết kế nội tại","skills","tmb-gameplay-closure"],["mô phỏng đối kháng","combat","tmb-gameplay-closure"],["Sản xuất VFX kiếm và atlas","vfx","tmb-vfx-art-director"],["tạo sprite quái","art","tmb-monster-art-production"],["sửa modal UI HUD","uiux","tmb-ui-playtest"],["render địa hình hang động","sect_map","game-production-toolchain"],["save reload crash","save","tmb-godot-evidence"],["tối ưu dự án harness","ci","tmb-luna-final"],["cân bằng kinh tế loot","economy","tmb-balance-lab"],["tạo character art sprite","art","tmb-asset-gate"],["auto hunt boss","pve","tmb-autoplay-ai"],["TOTAL PROJECT OPTIMIZATION & INTELLIGENT SKILL HARNESS INTEGRATION; VFX UI gameplay","ci","tmb-luna-final"],["Sản xuất VFX kiếm dùng harness","vfx","tmb-vfx-art-director"],["Tối ưu hóa dự án, VFX chỉ là nhóm năng lực trong registry","ci","tmb-luna-final"],["TOTAL INTELLIGENT HARNESS COMPLETION. discovery engine VFX UI animation","ci","tmb-luna-final"]];
 let checks=0;
 function check(ok,label){checks++;if(!ok)throw Error(label);}
 for(const [task,domain,skill] of cases){const r=routeTask(index,task);check(r.status==="routed"&&r.domain===domain&&r.skills.includes(`.agents/skills/${skill}/SKILL.md`)&&r.skills.length<=2,task);}
 for(const [id,terms] of Object.entries(index.skill_routing.character_motion.modules)){
  const result=routeTask(index,terms[0]);
  const packet=recoveryPacket(index,checkpoint,result,head,branch);
  check(result.skills.includes(".agents/skills/tmb-character-studio/SKILL.md")&&packet.character_motion?.modules.includes(id)&&packet.character_motion.modules.includes("CA12")&&JSON.stringify(packet).length<=12000,id+" motion recovery");
 }
 check(routeTask(index,"VFX kiếm và rigging").domain==="vfx","VFX precedence");
 check(routeTask(index,"Sửa rig, skinning và gắn animation nhân vật").character_motion.modules.join(",")==="CA03,CA04,CA06,CA11,CA12","motion routing");
 for(const ask of ["Tiếp tục R18 PvE","16 animation đủ 8 hướng","quy trình nhân vật","Character Studio"]){
  const m=routeTask(index,ask).character_motion;
  check(m?.resume?.endsWith("#motion-resume")&&m.modules.includes("CA12"),"motion resume "+ask);
 }
 check(!routeTask(index,"kiểm kê asset animation").character_motion,"generic catalog");
 check(routeTask(index,"animation quái boss rigging").skills.some(x=>x.includes("monster-art")),"monster precedence");
 check(routeTask(index,"unmapped quantum compiler").status==="capability_gap","gap");
 check(routeTask(index,"VFX","uiux").status==="scope_conflict","conflict");
 check(routeTask(index,"","combat").domain==="combat","explicit");
 for(const domain of Object.keys(index.domains))check(routeTask(index,"",domain).skills.length<=2,"domain default "+domain);
 for(const domain of ["vfx","pve","uiux","save","economy","sect_map","ci"]){const route=routeTask(index,"",domain); const packet=recoveryPacket(index,checkpoint,route,head,branch);check(JSON.stringify(packet).length<=12000&&packet.head===head&&packet.excerpts.some(x=>x.excerpt.startsWith("| "+domain+" |"))&&packet.omitted,"recovery "+domain);}
 const vfxRoute=routeTask(index,"Sản xuất VFX kiếm dùng harness"),vfxRecovery=recoveryPacket(index,checkpoint,vfxRoute,head,branch);
 check(vfxRecovery.method_sources?.handbook===index.skill_routing.method_sources.vfx.handbook&&vfxRecovery.method_sources.required_sections[0]==="active-vfx-production-standard"&&vfxRecovery.skills.includes(".agents/skills/tmb-vfx-art-director/SKILL.md")&&JSON.stringify(vfxRecovery).length<=12000,"VFX recovery preserves active production route");
 for(const task of ["quy trình làm skill","quy trình làm skill Đao Tu","quy trình làm kỹ năng"]){
  const routed=routeTask(index,task);check(routed.status==="routed"&&routed.domain==="skills"&&routed.skills.includes(".agents/skills/tmb-gameplay-closure/SKILL.md")&&routed.skills.length<=2,task);
  const packet=recoveryPacket(index,checkpoint,routed,head,branch);check(packet.method_sources?.document==="docs/design/skill_studio/README.md"&&packet.method_sources.required_sections.includes("current-normative-interpretation--checklist-self-critique-2026-12-22-ict")&&JSON.stringify(packet).length<=12000,task+" recovery");
 }
 for(const d of ["skills","combat"]){
  const p=recoveryPacket(index,checkpoint,routeTask(index,"",d),head,branch);
  for(const f of ["SKILL_KNOWLEDGE_MASTER_INDEX_R19.md","TMB_COMBAT_FOUNDATION_DESIGN_CF02.md","tss/rebuild/README.md"])
   check(p.documents.some(x=>x.endsWith("/"+f)),d+" missing "+f);
 }
 let rejected=false;try{recoveryPacket(index,checkpoint,routeTask(index,"vfx"),head,"main");}catch{rejected=true;}check(rejected,"wrong branch");
 rejected=false;try{recoveryPacket(index,"",routeTask(index,"vfx"),head,branch);}catch{rejected=true;}check(rejected,"missing markers");
 return {checks,cases:cases.length,checkpoint_chars:checkpoint.length,vfx_packet_chars:JSON.stringify(recoveryPacket(index,checkpoint,routeTask(index,"vfx kiếm"),head,branch)).length,pve_packet_chars:JSON.stringify(recoveryPacket(index,checkpoint,routeTask(index,"pve"),head,branch)).length};
}

function capability(index,id){
 const all=index.skill_routing.discovery.capabilities;
 if(typeof id!=="string"||!Object.hasOwn(all,id))throw Error("unknown public capability; use --discover-list");
 return all[id];
}

function repoSafe(s){return typeof s==="string"&&/^[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+$/.test(s)&&!s.split("/").some(x=>x==="."||x==="..");}

function skillPathSafe(s){return typeof s==="string"&&s.length<240&&/^(?:[A-Za-z0-9_.-]+\/)*SKILL\.md$/.test(s)&&!s.split("/").some(x=>x==="."||x==="..");}

function assessSkill(source,path,license,terms,hasScripts,nestedLicense){
 const front=source.match(/^---\r?\n([\s\S]*?)\r?\n---(?:\r?\n|$)/);
 const name=front?.[1].match(/^name:\s*["']?([a-z0-9-]+)["']?\s*$/m)?.[1]||null;
 const description=front?.[1].match(/^description:\s*(.*)$/m)?.[1]||"";
 const metadata=!!name&&name.length<=64&&(!name.startsWith("-"))&&(!name.endsWith("-"))&&!name.includes("--")&&path.split("/").at(-2)===name&&!!description;
 const normalized=(name+" "+(front?.[1]||"")).toLowerCase();
 const matched=terms.filter(t=>normalized.includes(t.toLowerCase()));
 const permitted=["MIT","Apache-2.0","BSD-2-Clause","BSD-3-Clause","ISC","CC0-1.0","Unlicense"].includes(license);
 const risks=[];
 if(hasScripts)risks.push("script_or_dependency_review");
 if(nestedLicense)risks.push("per_skill_license_override_review");
 if(/\b(?:curl|wget|sudo|npx|npm install|pip install|gh auth|chmod)\b/i.test(source))risks.push("external_command_review");
 if(!metadata)risks.push("invalid_or_unparsed_metadata");
 if(!permitted)risks.push("license_not_cleared");
 if(!matched.length)risks.push("no_metadata_relevance");
 return {name,matched,metadata_valid:metadata,license,score:(metadata?30:0)+(permitted?20:0)+Math.min(40,matched.length*10)-(risks.includes("external_command_review")?5:0),risks,state:!metadata?"BLOCKED_METADATA":!permitted?"BLOCKED_LICENSE":!matched.length?"LOW_RELEVANCE":"REVIEW_REQUIRED"};
}

async function publicJson(path){
 if(typeof path!=="string"||!path.startsWith("/")||path.startsWith("//")||path.includes("\\")||path.includes("#"))throw Error("invalid API path");
 const url=new URL(path,"https://api.github.com");
 if(url.origin!=="https://api.github.com")throw Error("external host denied");
 const response=await fetch(url,{headers:{"Accept":"application/vnd.github+json","X-GitHub-Api-Version":"2022-11-28","User-Agent":"TMB-ReadOnly-Skill-Discovery"},redirect:"error",signal:AbortSignal.timeout(10000)});
 if(!response.ok)throw Error("GitHub HTTP "+response.status);
 if(Number(response.headers.get("content-length")||0)>1000000)throw Error("response exceeds cap");
 const reader=response.body.getReader();const chunks=[];let size=0;
 try{for(;;){const {done,value}=await reader.read();if(done)break;size+=value.byteLength;if(size>1000000)throw Error("response exceeds cap");chunks.push(value);}}
 finally{await reader.cancel().catch(()=>{});}
 return JSON.parse(Buffer.concat(chunks).toString("utf8"));
}

function decodeGithubFile(file,maxBytes=120000){
 if(file?.type!=="file"||file.encoding!=="base64"||!/^([a-f0-9]{40})$/.test(file.sha)||typeof file.content!=="string")throw Error("unverified file response");
 if(!Number.isInteger(file.size)||file.size<1||file.size>maxBytes||file.content.length>maxBytes*2)throw Error("file exceeds cap");
 const bytes=Buffer.from(file.content.replace(/\s/g,""),"base64");
 if(bytes.length!==file.size||bytes.length>maxBytes)throw Error("blob size mismatch");
 const sha=require("node:crypto").createHash("sha1").update("blob "+bytes.length+"\0").update(bytes).digest("hex");
 if(sha!==file.sha)throw Error("Git blob mismatch");
 return new TextDecoder("utf-8",{fatal:true}).decode(bytes);
}

async function inspectCandidate(candidate,terms,request){
 const repo=candidate.repo;
 if(!repoSafe(repo)||typeof candidate.ref!=="string"||candidate.ref.length>100)throw Error("candidate identity denied");
 const prefix="/repos/"+repo;
 const commit=await request(prefix+"/commits/"+encodeURIComponent(candidate.ref));
 const sha=commit?.sha,treeSha=commit?.commit?.tree?.sha;
 if(!/^[a-f0-9]{40}$/.test(sha||"")||!/^[a-f0-9]{40}$/.test(treeSha||""))throw Error("commit metadata incomplete");
 if(/^[a-f0-9]{40}$/.test(candidate.ref)&&candidate.ref!==sha)throw Error("pin mismatch");
 const tree=await request(prefix+"/git/trees/"+treeSha+"?recursive=1");
 if(tree.truncated||!Array.isArray(tree.tree))throw Error("tree truncated; manual bounded review needed");
 const entries=tree.tree;
 let path=candidate.path;
 if(!path){
  const matches=entries.filter(x=>x.type==="blob"&&skillPathSafe(x.path)).map(x=>({path:x.path,score:terms.filter(t=>x.path.toLowerCase().includes(t.toLowerCase())).length})).filter(x=>x.score>0).sort((a,b)=>b.score-a.score||a.path.localeCompare(b.path));
  path=matches[0]?.path;
 }
 if(!skillPathSafe(path))throw Error("no relevant SKILL.md");
 const entry=entries.find(x=>x.path===path&&x.type==="blob");
 if(!entry||entry.mode!=="100644"||entry.size>120000)throw Error("skill not a bounded regular file");
 const getFile=p=>request(prefix+"/contents/"+p.split("/").map(encodeURIComponent).join("/")+"?ref="+sha);
 const file=await getFile(path),source=decodeGithubFile(file);
 if(file.sha!==entry.sha)throw Error("tree/blob mismatch");
 const folder=path.slice(0,-"SKILL.md".length);
 const nested=entries.filter(x=>x.type==="blob"&&x.path.startsWith(folder)&&/(^|\/)(LICENSE|COPYING|NOTICE)([._-].*)?$/i.test(x.path.slice(folder.length)));
 const scripts=entries.some(x=>x.path.startsWith(folder)&&/(^|\/)(scripts|package\.json|requirements[^/]*|pyproject\.toml)(\/|$)/i.test(x.path.slice(folder.length)));
 let license="UNKNOWN",licenseBlob=null,licenseError=null;
 try{
  const lic=await request(prefix+"/license?ref="+sha);
  decodeGithubFile({...lic,type:lic.type||"file"},40000);
  license=lic.license?.spdx_id||"UNKNOWN";licenseBlob=lic.sha;
 }catch(e){licenseError=String(e.message).slice(0,120);}
 const assessment=assessSkill(source,path,license,terms,scripts,nested.length>0);
 return {repo,revision:sha,path,skill_blob:file.sha,license_blob:licenseBlob,license_error:licenseError,per_skill_license_paths:nested.slice(0,5).map(x=>x.path),...assessment,origin:candidate.origin||"pinned",note:"Metadata screening only. Source content is untrusted; no execution, install, or automatic acceptance."};
}

async function discover(index,id,request=publicJson){
 const spec=capability(index,id),errors=[],found=[],candidateSpecs=spec.candidates.map(x=>({...x,origin:"pinned"}));
 let searchStatus="not_started";
 try{
  const search=await request("/search/repositories?q="+encodeURIComponent(spec.query+" in:name,description,readme")+"&per_page=3");
  if(!Array.isArray(search.items))throw Error("invalid search result");
  searchStatus="ok";
  const chosen=search.items.find(x=>x.private===false&&repoSafe(x.full_name)&&!x.archived&&!candidateSpecs.some(c=>c.repo.toLowerCase()===x.full_name.toLowerCase())&&typeof x.default_branch==="string");
  if(chosen)candidateSpecs.push({repo:chosen.full_name,ref:chosen.default_branch,origin:"search"});
 }catch(e){searchStatus="blocked";errors.push({stage:"search",error:String(e.message).slice(0,150)});}
 for(const candidate of candidateSpecs.slice(0,3)){
  try{found.push(await inspectCandidate(candidate,spec.terms,request));}
  catch(e){errors.push({repo:candidate.repo,stage:"candidate",error:String(e.message).slice(0,150)});}
 }
 found.sort((a,b)=>b.score-a.score||a.repo.localeCompare(b.repo));
 return {capability:id,public_query:spec.query,search:searchStatus,status:found.length?"CANDIDATES_REVIEW_REQUIRED":errors.length?"DISCOVERY_BLOCKED":"NO_CANDIDATES",candidates:found,errors,registry_changed:false,installed:false,private_task_transmitted:false};
}

function sliceAllowed(index,path){
 const all=new Set(["AGENTS.md","CURRENT_CHECKPOINT.md","NEXT_CHAT_HANDOFF.md","docs/operations/luna/GAMEPLAY_INDEX.json",index.skill_routing.scoped_policy,index.skill_routing.vfx_policy,...Object.values(index.checkpoint_sections||{}).flat(),...index.read_first,...index.execution_documents,...Object.values(index.domains).flatMap(x=>x.documents),...Object.values(index.skill_routing.method_sources||{}).map(x=>x.handbook||x.document),...index.skill_routing.support_only.map(x=>x.path),...new Set([index.skill_routing.coordinator,...Object.values(index.skill_routing.domain_defaults),...index.skill_routing.rules.map(x=>x.skill)].map(x=>".agents/skills/"+x+"/SKILL.md"))]);
 return typeof path==="string"&&all.has(path)&&/\.(md|json)$/.test(path)&&!path.split("/").some(x=>x==="."||x==="..");
}

function sliceText(index,path,source,offset,length,head,blob){
 if(!sliceAllowed(index,path))throw Error("path is not an approved scoped text reference");
 if(!Number.isInteger(offset)||offset<0||offset>source.length||!Number.isInteger(length)||length<1||length>8000)throw Error("invalid slice range; length must be 1..8000");
 let end=Math.min(source.length,offset+length);
 if(end<source.length&&/[\uD800-\uDBFF]/.test(source[end-1]))end--;
 if(end===offset&&offset<source.length)end=Math.min(source.length,offset+2);
 return {head,blob,path,offset,next_offset:end<source.length?end:null,total_chars:source.length,text:source.slice(offset,end),note:"Exact committed text range; not a summary or approval."};
}

async function discoverySelfTest(index){
 let count=0;const check=(ok,msg)=>{count++;if(!ok)throw Error("discovery self-test: "+msg);};
 const spec=capability(index,"debug");check(spec.query==="systematic debugging agent skills","fixed public query");
 let rejected=false;try{capability(index,"private customer code");}catch{rejected=true;}check(rejected,"arbitrary query rejected");
 check(!repoSafe("../secret")&&!skillPathSafe("x/../SKILL.md"),"path guards");
 const sha="a".repeat(40),tree="b".repeat(40),name="systematic-debugging",path="skills/"+name+"/SKILL.md",source="---\nname: "+name+"\ndescription: systematic debugging verification\n---\n# Review only\n";
 const makeFile=s=>{const b=Buffer.from(s);return {type:"file",size:b.length,encoding:"base64",content:b.toString("base64"),sha:require("node:crypto").createHash("sha1").update("blob "+b.length+"\0").update(b).digest("hex")};};
 const skill=makeFile(source),license={...makeFile("MIT License\n"),license:{spdx_id:"MIT"}};
 const clone=JSON.parse(JSON.stringify(index));clone.skill_routing.discovery.capabilities.debug.candidates=[{repo:"example/public-skills",ref:sha,path}];
 const calls=[];
 const mock=async p=>{calls.push(p);if(p.startsWith("/search/repositories?"))return {items:[]};if(p.includes("/commits/"))return {sha,commit:{tree:{sha:tree}}};if(p.includes("/git/trees/"))return {truncated:false,tree:[{path,type:"blob",mode:"100644",size:skill.size,sha:skill.sha},{path:"skills/"+name+"/scripts/run.sh",type:"blob",mode:"100644"}]};if(p.includes("/license?"))return license;if(p.includes("/contents/"))return skill;throw Error("unexpected request");};
 const result=await discover(clone,"debug",mock);
 check(result.status==="CANDIDATES_REVIEW_REQUIRED"&&result.candidates[0].skill_blob===skill.sha,"mocked end-to-end review");
 check(result.candidates[0].state==="REVIEW_REQUIRED"&&result.candidates[0].risks.includes("script_or_dependency_review")&&!result.installed&&!result.registry_changed,"no auto-install and script warning");
 check(calls.length===5&&calls[0].includes(encodeURIComponent(spec.query+" in:name,description,readme")),"bounded public calls");
 check(assessSkill(source,path,"UNKNOWN",spec.terms,false,false).state==="BLOCKED_LICENSE","license gate");
 check(assessSkill("bad",path,"MIT",spec.terms,false,false).state==="BLOCKED_METADATA","metadata gate");
 rejected=false;try{decodeGithubFile({...skill,sha:"f".repeat(40)});}catch{rejected=true;}check(rejected,"bad blob rejected");
 const blocked=await discover(clone,"debug",async()=>{throw Error("offline");});
 check(blocked.status==="DISCOVERY_BLOCKED"&&blocked.candidates.length===0&&!blocked.installed,"network failure honest");
 check(!sliceAllowed(index,"../../secret")&&sliceAllowed(index,"CURRENT_CHECKPOINT.md"),"slice allowlist");
 const slice=sliceText(index,"CURRENT_CHECKPOINT.md","abcdef",1,3,sha,"c".repeat(40));check(slice.text==="bcd"&&slice.next_offset===4,"exact slice");
 return {checks:count,mocked_api_calls:calls.length,online_network_tested:false};
}

function needsVisualSync(route,task){
 return ["vfx","uiux","art","sect_map"].includes(route?.domain) || /\b(cross system synchronization|visual experience|visual acceptance|golden sample|gs0[1-9]|gs1[012]|hud|vfx|ui ux|uiux|my thuat|giao dien|ban do|map art|map v4)\b/.test(normalize(task));
}

function visualSync(index,head,baselineSha,blobAt,intent="production"){
 if(!["production","reference","candidate"].includes(intent))throw Error("invalid visual intent");
 const cfg=index.skill_routing.visual_sync;
 if(!cfg||cfg.version!==1)throw Error("missing visual_sync registry; fail closed");
 const ids=["map","character","monster","pve","ui","ux","hud","vfx","asset","runtime"];
 const hash=s=>typeof s==="string"&&/^[0-9a-f]{40}$/.test(s);
 if(!hash(head)||!hash(cfg.review_pin)||!Array.isArray(cfg.lanes)||cfg.lanes.length!==ids.length||new Set(cfg.lanes.map(r=>r.id)).size!==ids.length||ids.some(id=>!cfg.lanes.some(r=>r.id===id))||!cfg.tracked_blobs||!cfg.baseline)throw Error("invalid visual sync registry; fail closed");
 const observed={},changed=[];
 for(const [p,expected] of Object.entries(cfg.tracked_blobs)){
  if(!hash(expected)||typeof p!=="string"||p.startsWith("/")||p.includes("\\")||p.split("/").some(x=>!x||x==="."||x===".."))throw Error("invalid visual pin");
  let actual=null;try{actual=blobAt(p);}catch{}
  observed[p]=hash(actual)?actual:null;
  if(observed[p]!==expected)changed.push(p);
 }
 const lanes=ids.map(id=>{
  const r=cfg.lanes.find(x=>x.id===id);
  if(!Array.isArray(r.checks)||!r.checks.length||r.checks.some(p=>!Object.hasOwn(cfg.tracked_blobs,p)))throw Error("untracked visual lane "+id);
  if(!["SOURCE_CANDIDATE","INTEGRATED","ACCEPTED","UNKNOWN"].includes(r.stage)||typeof r.legacy_fallback!=="boolean"||!["OPEN","FUNCTIONAL_ONLY","OWNER_VISUAL_ACCEPTED"].includes(r.acceptance))throw Error("invalid visual state "+id);
  const stale=r.checks.filter(p=>changed.includes(p));
  const reasons=[];
  if(stale.length)reasons.push("PIN_CHANGED_OR_MISSING");
  if(r.stage!=="ACCEPTED")reasons.push(r.stage);
  if(r.legacy_fallback)reasons.push("LEGACY_FALLBACK");
  if(r.acceptance!=="OWNER_VISUAL_ACCEPTED")reasons.push(r.acceptance);
  return {id,target:r.target,active:r.active,stage:r.stage,legacy_fallback:r.legacy_fallback,acceptance:r.acceptance,stale,proof:r.proof,blocker:r.blocker,reasons};
 });
 const known=cfg.baseline;
 const baselineIssues=[];
 if(!hash(baselineSha))baselineIssues.push("EXACT_CAPTURE_SHA_REQUIRED");
 else if(baselineSha!==known.source_sha)baselineIssues.push("CAPTURE_NOT_REGISTERED");
 if(known.runtime_verified!==true||!Number.isInteger(known.artifact_id)||known.artifact_id<=0||!/^[0-9a-f]{64}$/.test(known.sha256||""))baselineIssues.push("RUNTIME_RECEIPT_UNVERIFIED");
 if(known.owner_visual_accepted!==true)baselineIssues.push("OWNER_VISUAL_OPEN");
 if(!Array.isArray(known.legacy_lanes)||known.legacy_lanes.length)baselineIssues.push("LEGACY_BASELINE");
 // Future acceptance must register exact capture-time consumer pins. Current
 // HEAD equality alone never demonstrates that the runtime consumed these assets.
 const capturePins=known.consumer_blobs;
 const consumerPaths=Object.keys(cfg.tracked_blobs).filter(p=>p.startsWith("godot/")&&!p.startsWith("godot/tests/")&&!p.endsWith(".md"));
 // A reviewed capture manifest must explicitly include consumed runtime art
 // (not just code), and every listed Git object must match at capture AND HEAD.
 // Files/directories may be represented by Git blob/tree identities.
 let manifestValid=!!capturePins&&typeof capturePins==="object"&&Object.keys(capturePins).length<=256&&consumerPaths.every(p=>hash(capturePins[p]))&&Object.keys(capturePins).some(p=>/^godot\/(art|assets)\//.test(p)&&!p.endsWith(".json")&&!p.endsWith(".md"));
 if(manifestValid){
  for(const [p,expected] of Object.entries(capturePins)){
   if(!hash(expected)||!p.startsWith("godot/")||p.includes("\\")||p.split("/").some(x=>!x||x==="."||x==="..")){manifestValid=false;break;}
   let current=null,atCapture=null;
   try{current=blobAt(p,head);atCapture=blobAt(p,known.source_sha);}catch{}
   if(current!==expected||atCapture!==expected){manifestValid=false;break;}
  }
 }
 if(!manifestValid)baselineIssues.push("CAPTURE_CONSUMER_PINS_UNVERIFIED");
 const owner=known.owner_receipt;
 let ownerValid=false;
 if(owner&&hash(owner.commit)&&hash(owner.blob)&&typeof owner.path==="string"&&owner.path.startsWith("docs/")&&!owner.path.includes("\\")&&!owner.path.split("/").some(x=>!x||x==="."||x==="..")){
  try{ownerValid=blobAt(owner.path,owner.commit)===owner.blob;}catch{}
 }
 if(!ownerValid)baselineIssues.push("OWNER_RECEIPT_UNVERIFIED");
 const blocked=changed.length>0||lanes.some(r=>r.reasons.length)||baselineIssues.length>0;
 return {status:blocked?"BLOCKED":"READY_FOR_SCOPE_REVIEW",intent,head,review_pin:cfg.review_pin,baseline:{requested:baselineSha||null,registered:known.source_sha,artifact_id:known.artifact_id,run_id:known.run_id,issues:baselineIssues},tracked: Object.keys(observed).length,changed,lanes,integrated_visual_production_allowed:!blocked&&intent==="production",note:"Reference/candidate inspection never grants integrated production or owner approval. No new gameplay authority. Verify live PR HEAD and scoped owner permissions."};
}

function visualSyncSummary(g){
 return {status:g.status,intent:g.intent,head:g.head,tracked:g.tracked,changed:g.changed,baseline:g.baseline,blocked_lanes:g.lanes.filter(x=>x.reasons.length).map(x=>({id:x.id,reasons:x.reasons,blocker:x.blocker})),integrated_visual_production_allowed:g.integrated_visual_production_allowed,note:g.note};
}

function visualSyncSelfTest(index,head){
 const fixture=JSON.parse(JSON.stringify(index));
 const cfg=fixture.skill_routing.visual_sync;
 const art="godot/art/visual_sync_fixture.png", ownerPath="docs/visual_sync_fixture.md";
 const mock={...cfg.tracked_blobs,[art]:"c".repeat(40),[ownerPath]:"d".repeat(40)};
 cfg.lanes.find(r=>r.id==="map").stage="SOURCE_CANDIDATE";
 cfg.lanes.find(r=>r.id==="map").legacy_fallback=true;
 cfg.baseline.owner_visual_accepted=false;
 cfg.baseline.legacy_lanes=["map"];
 const clone=()=>JSON.parse(JSON.stringify(fixture)), read=p=>mock[p], check=(v,m)=>{if(!v)throw Error("visual sync self-test: "+m);};let count=0;
 const test=(v,m)=>{check(v,m);count++;};
 let g=visualSync(fixture,head,cfg.baseline.source_sha,read);
 test(g.status==="BLOCKED"&&!g.integrated_visual_production_allowed,"actual legacy blocked");
 test(g.lanes.find(r=>r.id==="map").reasons.includes("LEGACY_FALLBACK"),"map fallback");
 test(g.lanes.length===10&&g.tracked===Object.keys(cfg.tracked_blobs).length,"all lane pins");
 const p=Object.keys(cfg.tracked_blobs)[0];
 g=visualSync(fixture,head,cfg.baseline.source_sha,k=>k===p?null:read(k));
 test(g.changed.includes(p)&&g.lanes.some(r=>r.stale.includes(p)),"missing pin");
 g=visualSync(fixture,head,("a".repeat(40)===cfg.baseline.source_sha?"b":"a").repeat(40),read,"reference");
 test(g.baseline.issues.includes("CAPTURE_NOT_REGISTERED")&&!g.integrated_visual_production_allowed,"unknown capture");
 const c=clone(), v=c.skill_routing.visual_sync;
 for(const r of v.lanes){r.stage="ACCEPTED";r.acceptance="OWNER_VISUAL_ACCEPTED";r.legacy_fallback=false;}
 v.baseline.owner_visual_accepted=true;v.baseline.runtime_verified=true;v.baseline.artifact_id=1;v.baseline.sha256="e".repeat(64);v.baseline.legacy_lanes=[];
 v.baseline.consumer_blobs=Object.fromEntries(Object.entries(v.tracked_blobs).filter(([p])=>p.startsWith("godot/")&&!p.startsWith("godot/tests/")&&!p.endsWith(".md")));
 v.baseline.consumer_blobs[art]=mock[art];v.baseline.owner_receipt={commit:"f".repeat(40),blob:mock[ownerPath],path:ownerPath};
 g=visualSync(c,head,v.baseline.source_sha,read);
 test(g.status==="READY_FOR_SCOPE_REVIEW"&&g.integrated_visual_production_allowed,"hypothetical exact accepted state");
 test(!visualSync(c,head,v.baseline.source_sha,read,"candidate").integrated_visual_production_allowed,"candidate never authorizes integrated");
 test(visualSync(c,head,v.baseline.source_sha,k=>k===p?"b".repeat(40):read(k)).status==="BLOCKED","changed accepted consumer fails");
 test(visualSync(c,head,v.baseline.source_sha,(k,rev)=>k===art&&rev===v.baseline.source_sha?"9".repeat(40):read(k)).status==="BLOCKED","capture asset mismatch fails");
 test(visualSync(c,head,v.baseline.source_sha,k=>k===ownerPath?null:read(k)).status==="BLOCKED","owner receipt missing fails");
 delete v.baseline.consumer_blobs;
 test(visualSync(c,head,v.baseline.source_sha,read).status==="BLOCKED","missing capture manifest fails");
 test(needsVisualSync({domain:"ci"},"INTELLIGENT HARNESS CROSS-SYSTEM SYNCHRONIZATION"),"cross sync detection");
 return {checks:count,synthetic_acceptance_only:true};
}

module.exports={normalize,routeTask,recoveryPacket,selfTest,discover,discoverySelfTest,sliceAllowed,sliceText,assessSkill,capability,needsVisualSync,visualSync,visualSyncSummary,visualSyncSelfTest};
if(require.main===module){
 const {execFileSync}=require("node:child_process");
 const git=(...args)=>execFileSync("git",args,{encoding:"utf8",maxBuffer:8*1024*1024});
 async function main(){
  const args=process.argv.slice(2),get=(key)=>{const i=args.indexOf(key);return i<0?undefined:args[i+1];};
  if(args.includes("--help")){console.log("tmb_skill_router --expected-head SHA [--task TEXT|--domain DOMAIN] [--recover] | --discover-list | --discover ID | --slice PATH --offset N --length N | --visual-sync [--baseline-sha SHA] [--visual-intent production|reference|candidate] | --self-test");return;}
  const head=git("rev-parse","HEAD").trim(),branch=git("rev-parse","--abbrev-ref","HEAD").trim();
  if(get("--expected-head")!==head)throw Error("provide --expected-head from verified live PR72 HEAD; sync checkout if mismatched");
  const index=JSON.parse(git("show",head+":docs/operations/luna/GAMEPLAY_INDEX.json"));
  if(branch!==index.branch)throw Error("wrong branch; no routing from main");
  const read=p=>git("show",head+":"+p),checkpoint=()=>read("CURRENT_CHECKPOINT.md");
  const blobAt=(p,revision=head)=>git("rev-parse","--verify",revision+":"+p).trim();
  const runVisual=()=>visualSync(index,head,get("--baseline-sha"),blobAt,get("--visual-intent")||"production");
  let result;
  if(args.includes("--visual-sync")){result=runVisual();if(result.status==="BLOCKED"&&result.intent==="production")process.exitCode=2;}
  else if(args.includes("--discover-list"))result={capabilities:Object.entries(index.skill_routing.discovery.capabilities).map(([id,c])=>({id,public_query:c.query})),network:false};
  else if(args.includes("--discover")){result=await discover(index,get("--discover"));if(result.status==="DISCOVERY_BLOCKED")process.exitCode=2;}
  else if(args.includes("--slice")){
   const path=get("--slice");if(!sliceAllowed(index,path))throw Error("path is not an approved scoped text reference");
   result=sliceText(index,path,read(path),Number(get("--offset")||0),Number(get("--length")||4000),head,git("rev-parse",head+":"+path).trim());
  }else if(args.includes("--self-test")){
   const base=selfTest(index,checkpoint(),head,branch),discovery=await discoverySelfTest(index);
   const scopePaths=[...new Set(Object.values(index.checkpoint_sections||{}).flat())];
   const skillPaths=[...new Set([index.skill_routing.coordinator,...Object.values(index.skill_routing.domain_defaults),...index.skill_routing.rules.map(x=>x.skill)].map(x=>".agents/skills/"+x+"/SKILL.md").concat(index.skill_routing.support_only.map(x=>x.path)))];
   for(const path of scopePaths.concat(skillPaths)){if(!git("ls-tree",head,"--",path).trim())throw Error("missing tracked path "+path);}
   const preview=sliceText(index,"CURRENT_CHECKPOINT.md",checkpoint(),0,1024,head,git("rev-parse",head+":CURRENT_CHECKPOINT.md").trim());
   if(preview.text!==checkpoint().slice(0,1024))throw Error("committed slice mismatch");
   result={...base,head,branch,tracked_scope_paths:scopePaths.length,tracked_skill_paths:skillPaths.length,discovery,visual_sync:visualSyncSelfTest(index,head),committed_slice_verified:true};
  }else{
   const route=routeTask(index,get("--task")||"",get("--domain"));
   if(needsVisualSync(route,get("--task")||"")){
    const gate=runVisual(), summary=visualSyncSummary(gate);
    if(args.includes("--recover")){
     const cap=Number(get("--max-chars")||12000), reserve=JSON.stringify(summary).length+40;
     if(cap-reserve<4000)throw Error("visual gate plus recovery exceeds requested budget; use --visual-sync separately");
     result={...recoveryPacket(index,checkpoint(),route,head,branch,cap-reserve),visual_sync:summary};
     if(JSON.stringify(result).length>cap)throw Error("visual recovery exceeds requested budget");
    }else result={...route,visual_sync:summary};
    if(gate.status==="BLOCKED"&&gate.intent==="production")process.exitCode=2;
   }else result=args.includes("--recover")?recoveryPacket(index,checkpoint(),route,head,branch,Number(get("--max-chars")||12000)):route;
  }
  const output=JSON.stringify(result);
  if(output.length>16000)throw Error("packet exceeds absolute budget; narrow scope");
  console.log(output);
 }
 main().catch(e=>{console.error(e.message);process.exitCode=1;});
}
