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
 const projectOptimization=meta&&/\b(project optimization|toi uu du an|toi uu hoa du an|skill harness integration|skill router)\b/.test(opening);
 const mandatory=hits.find(r=>r.domain==="vfx");
 if(mandatory&&explicit&&explicit!=="vfx"&&!(projectOptimization&&explicit==="ci"))return {status:"scope_conflict",domain:explicit,required:"vfx",skills:[],note:"VFX routing is mandatory; reconcile exact owner scope before writes."};
 const best=projectOptimization&&(!explicit||explicit==="ci")?meta:mandatory||(explicit?hits.find(r=>r.domain===explicit):hits[0]);
 const domain=explicit||best?.domain;
 if(!domain)return {status:"capability_gap",skills:[],discovery:{...reg.discovery},note:"Select only a generic public capability query; never send task or repo data."};
 const tied=!explicit&&!mandatory&&hits.some(r=>r.priority===best.priority&&r.matched.length===best.matched.length&&r.domain!==best.domain);
 if(tied)return {status:"ambiguous",candidates:[...new Set(hits.filter(r=>r.priority===best.priority&&r.matched.length===best.matched.length).map(r=>r.domain))],skills:[],note:"Use explicit domain after inspecting task; no automatic writes."};
 const skill=best?.skill||reg.domain_defaults[domain];
 const skills=[...new Set([reg.coordinator,skill])].map(n=>`.agents/skills/${n}/SKILL.md`);
 return {status:"routed",domain,skills,matched:best?.matched||[],other_domains:[...new Set(hits.map(r=>r.domain).filter(d=>d!==domain))],read_first:index.read_first,documents:index.domains[domain].documents,source_roots:index.domains[domain].roots,note:"Metadata only. Read selected skill and exact scoped authority; other domains are hints, not authorization."};
}

function recoveryPacket(index,checkpoint,route,head,branch,cap=12000){
 if(!Number.isInteger(cap)||cap<4000||cap>16000)throw Error("budget must be 4000..16000");
 if(!/^[a-f0-9]{40}$/.test(head)||branch!==index.branch)throw Error("wrong HEAD/branch");
 if(!checkpoint.includes("<!-- TMB_CURRENT_STATUS_BEGIN -->")||!checkpoint.includes("<!-- TMB_CURRENT_STATUS_END -->"))throw Error("missing canonical status markers");
 const lines=checkpoint.split("\n"), domain=route.domain;
 const qmap={save:"Q01",economy:"Q02",pve:"Q03",sect_map:"Q04",uiux:"Q04",skills:"Q05",combat:"Q05",art:"Q06",vfx:"Q06"};
 const queue=qmap[domain];
 const candidates=lines.map((s,i)=>({s,i:i+1})).filter(({s,i})=>i<=6&&s.length||domain&&s.startsWith("| "+domain+" |")||queue&&new RegExp("^\\d+\\. \\*\\*"+queue+"\\b").test(s));
 const out={head,branch,canonical:"CURRENT_CHECKPOINT.md",route_status:route.status,domain:domain||null,skills:route.skills||[],checkpoint_chars:checkpoint.length,detail_paths:index.checkpoint_sections?.[domain]||[],excerpts:[],omitted:true,note:"Exact committed excerpts only, not a complete status or latest remote proof. Check live PR72 HEAD. Open detail_paths and read omitted relevant ranges and source evidence before writes; never infer acceptance from preview. NEXT_CHAT_HANDOFF.md is pointer only."};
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
 const cases=[["Sản xuất VFX kiếm và atlas","vfx","tmb-vfx-art-director"],["tạo sprite quái","art","tmb-monster-art-production"],["sửa modal UI HUD","uiux","tmb-ui-playtest"],["render địa hình hang động","sect_map","game-production-toolchain"],["save reload crash","save","tmb-godot-evidence"],["tối ưu dự án harness","ci","tmb-luna-final"],["cân bằng kinh tế loot","economy","tmb-balance-lab"],["tạo character art sprite","art","tmb-asset-gate"],["auto hunt boss","pve","tmb-autoplay-ai"],["TOTAL PROJECT OPTIMIZATION & INTELLIGENT SKILL HARNESS INTEGRATION; VFX UI gameplay","ci","tmb-luna-final"],["Sản xuất VFX kiếm dùng harness","vfx","tmb-vfx-art-director"],["Tối ưu hóa dự án, VFX chỉ là nhóm năng lực trong registry","ci","tmb-luna-final"]];
 let checks=0;
 function check(ok,label){checks++;if(!ok)throw Error(label);}
 for(const [task,domain,skill] of cases){const r=routeTask(index,task);check(r.status==="routed"&&r.domain===domain&&r.skills.includes(`.agents/skills/${skill}/SKILL.md`)&&r.skills.length<=2,task);}
 check(routeTask(index,"unmapped quantum compiler").status==="capability_gap","gap");
 check(routeTask(index,"VFX","uiux").status==="scope_conflict","conflict");
 check(routeTask(index,"","combat").domain==="combat","explicit");
 for(const domain of Object.keys(index.domains))check(routeTask(index,"",domain).skills.length<=2,"domain default "+domain);
 for(const domain of ["vfx","pve","uiux","save","economy","sect_map","ci"]){const route=routeTask(index,"",domain); const packet=recoveryPacket(index,checkpoint,route,head,branch);check(JSON.stringify(packet).length<=12000&&packet.head===head&&packet.excerpts.some(x=>x.excerpt.startsWith("| "+domain+" |"))&&packet.omitted,"recovery "+domain);}
 let rejected=false;try{recoveryPacket(index,checkpoint,routeTask(index,"vfx"),head,"main");}catch{rejected=true;}check(rejected,"wrong branch");
 rejected=false;try{recoveryPacket(index,"",routeTask(index,"vfx"),head,branch);}catch{rejected=true;}check(rejected,"missing markers");
 return {checks,cases:cases.length,checkpoint_chars:checkpoint.length,vfx_packet_chars:JSON.stringify(recoveryPacket(index,checkpoint,routeTask(index,"vfx kiếm"),head,branch)).length,pve_packet_chars:JSON.stringify(recoveryPacket(index,checkpoint,routeTask(index,"pve"),head,branch)).length};
}
module.exports={normalize,routeTask,recoveryPacket,selfTest};
if(require.main===module){
 const {execFileSync}=require("node:child_process");
 const git=(...args)=>execFileSync("git",args,{encoding:"utf8",maxBuffer:8*1024*1024});
 try{
  const args=process.argv.slice(2), get=(key)=>{const i=args.indexOf(key);return i<0?undefined:args[i+1];};
  const head=git("rev-parse","HEAD").trim(),branch=git("rev-parse","--abbrev-ref","HEAD").trim();
  const index=JSON.parse(git("show",head+":docs/operations/luna/GAMEPLAY_INDEX.json"));
  if(branch!==index.branch)throw Error("wrong branch; no routing from main");
  if(get("--expected-head")!==head)throw Error("provide --expected-head from verified live PR72 HEAD; sync checkout if mismatched");
  const checkpoint=()=>git("show",head+":CURRENT_CHECKPOINT.md");
  const route=routeTask(index,get("--task")||"",get("--domain"));
  const result=args.includes("--self-test")?selfTest(index,checkpoint(),head,branch):args.includes("--recover")?recoveryPacket(index,checkpoint(),route,head,branch,Number(get("--max-chars")||12000)):route;
  const output=JSON.stringify(result);
  if(output.length>16000)throw Error("packet exceeds absolute budget; narrow scope");
  console.log(output);
 }catch(e){console.error(e.message);process.exitCode=1;}
}
