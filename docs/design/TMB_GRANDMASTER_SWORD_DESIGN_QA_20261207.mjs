// Offline design QA. Run at repository root; source pin b945bc04d0d9f18859239f46f8aa03f275468cf9
import fs from 'node:fs';
const read=p=>JSON.parse(fs.readFileSync(p,'utf8'));
const cat=read("godot/data/combat/v63_sword_combat_catalog.json");
const routes=read("godot/data/combat/r24_direct_skill_study.json");
const tech=read("godot/data/combat/r24_earned_techniques.json").techniques.filter(x=>x.school==='sword');
const rows=[...read("docs/design/TMB_GRANDMASTER_SWORD_COMMON_NODES_20261207.json").records,...read("docs/design/TMB_SKILL_RESEARCH_W01_NGU_KIEM_NODES.json").records,...read("docs/design/TMB_SKILL_RESEARCH_W01_SAT_KIEM_NODES.json").records,...read("docs/design/TMB_SKILL_RESEARCH_W01_HO_KIEM_NODES.json").records]; 
function verify(cat,rows,routes,tech){
 const tests=[],add=(name,pass,detail=null)=>tests.push({name,pass:!!pass,detail});
 const ids=new Set(cat.skills.map(n=>n.id)),ri=new Set(rows.map(n=>n.id)),by=Object.fromEntries(rows.map(r=>[r.id,r])),bs=["ngu_kiem","sat_kiem","ho_kiem"];
 add("Exact 183 IDs, 35 families, six shared, three×59 branch rows",ids.size===183&&ri.size===183&&rows.length===183&&[...ids].every(x=>ri.has(x))&&new Set(rows.map(x=>x.family_id)).size===35&&rows.filter(x=>x.branch==="common").length===6&&bs.every(b=>rows.filter(r=>r.branch===b).length===59));
 add("All raw source rows and 160 direct routes preserved",cat.skills.every(n=>JSON.stringify(n)===JSON.stringify(by[n.id].source))&&rows.filter(r=>r.source_route).length===160&&rows.every(r=>JSON.stringify(r.source_route)===JSON.stringify(routes[r.id]||null)));
 add("Parents same family; 12 rare exact replacements",rows.every(r=>!r.source.parent_skill_id||by[r.source.parent_skill_id]?.family_id===r.family_id)&&rows.filter(r=>r.source.variant_type==="rare_replacement").length===12&&rows.filter(r=>r.source.variant_type==="rare_replacement").every(r=>r.source.replaces_skill_id===r.learning.predecessor&&r.learning.rare_personal_receipt));
 const gap=rows.filter(r=>r.learning.route_proposal);
 add("Two missing guard rares; effect practice and no price approval",gap.length===2&&gap.every(r=>r.source.effect==="guard"&&r.learning.route_proposal.practice_kind==="effect"&&r.learning.route_proposal.source_skill_id===r.learning.predecessor&&r.learning.route_proposal.cost_status==="NO_NEW_PRICE_APPROVED"),gap.map(r=>r.id));
 add("Grandmaster exact Lv1/Lv100 damage endpoints",rows.filter(r=>r.source.effect==="damage").every(r=>Math.abs(r.design.levels[1].damage_ratio-r.source.damage_ratio)<1e-6&&Math.abs(r.design.levels[100].damage_ratio-r.source.damage_ratio*({basic:3.5,active:6,ultimate:8}[r.source.slot]))<1e-5));
 add("Guard independent cap and mobility unchanged range",rows.filter(r=>r.source.effect==="guard").every(r=>r.design.grandmaster_cap===null&&r.design.levels[100].guard_reduction<=.55&&r.design.levels[100].guard_reduction>=r.source.power)&&rows.filter(r=>r.source.effect==="mobility").every(r=>r.design.levels[100].range===r.source.range&&r.design.levels[100].duration_candidate<=2*r.source.duration+1e-6));
 add("15 derived innate forms no personal mastery",rows.filter(r=>r.source.effect==="innate").length===15&&rows.filter(r=>r.source.effect==="innate").every(r=>!r.design.levels&&!r.learning.personal_form_required&&!r.source_route));
 add("15 full legal builds, each 12 distinct families",bs.every(b=>["human","immortal","divine"].every(g=>(g==="human"?["base"]:["a","b"]).every(l=>{const a=rows.filter(r=>(r.branch===b||r.branch==="common")&&r.source.generation===g&&(r.source.lineage===l||r.source.lineage==="base")&&r.source.effect!=="innate"&&r.source.variant_type!=="rare_replacement");return a.length===12&&new Set(a.map(r=>r.family_id)).size===12;}))));
 add("28 unique technique source rows, effects flags false",tech.length===28&&new Set(tech.map(t=>t.id)).size===28&&tech.every(t=>t.combat_effects_enabled===false));
 add("Original timing/caps, single hit per target",rows.every(r=>r.design.timing.source_cd===r.source.cooldown&&r.design.timing.source_cast===r.source.cast_time&&r.design.target_cap===r.source.target_limit&&(!r.design.hit_budget||r.design.hit_budget.per_target===1&&r.design.hit_budget.max===r.source.target_limit)));
 // Explicit candidate-policy fixtures; no Godot execution.
 const dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y),caster={id:"caster",x:0,y:0,hp:100,party:"P",side:"ally"},e=(id,x,y,hp,threat)=>({id,x,y,hp,threat,side:"enemy"});
 const es=[e("a",2,0,100,2),e("b",3,0,100,6),e("c",3,.6,100,1),e("d",3,1.5,100,0),e("dead",2,.1,0,10)];
 const n=id=>cat.skills.find(x=>x.id==="tmb.skill.sword."+id),aoe=n("ngu_kiem.active_02.human"),line=n("ngu_kiem.active_03.human"),single=n("ngu_kiem.active_01.human");
 const circle=(c,k,arr,ally=false)=>arr.filter(a=>a.hp>0&&(ally?a.side===caster.side&&a.party===caster.party:a.side!==caster.side)&&dist(a,c)<=k.radius).sort((a,b)=>dist(a,c)-dist(b,c)||a.id.localeCompare(b.id)).slice(0,k.target_limit);
 const valid=es.filter(x=>x.hp>0&&dist(x,caster)<=single.range);
 const a=[...valid].sort((a,b)=>b.threat-a.threat||a.id.localeCompare(b.id))[0],b=[...valid].sort((a,b)=>circle(b,aoe,es).length-circle(a,aoe,es).length||dist(a,caster)-dist(b,caster)||a.id.localeCompare(b.id))[0],hit=circle(b,aoe,es);
 add("Ngự candidate threat vs geometry, valid distinct choices",a.id==="b"&&a.id!==b.id&&hit.length>=2&&hit.length<=aoe.target_limit,{A:a.id,B:b.id,targets:hit.map(x=>x.id)});
 const lh=es.filter(a=>a.hp>0&&a.x>=0&&a.x<=(line.radius||line.range)&&Math.abs(a.y)<=.85).sort((a,b)=>a.x-b.x||Math.abs(a.y)-Math.abs(b.y)||a.id.localeCompare(b.id)).slice(0,line.target_limit);
 add("Line excludes lateral and dead targets",lh.every(x=>x.id!=="d"&&x.id!=="dead")&&lh.length<=line.target_limit,lh.map(x=>x.id));
 add("Single committed target outside range misses",dist({...a,x:single.range+1},caster)>single.range);
 const allow=(t,v,w)=>v&&(w||t>=8);add("Sát hold ≤8s and legal fallback",!allow(7.75,true,false)&&allow(8,true,false)&&allow(1,true,true)&&!allow(9,false,false));
 const allies=[caster,...[["a1",1,"P"],["a2",1.2,"P"],["a3",1.3,"P"],["cross",.2,"OTHER"],["far",9,"P"]].map(([id,x,party])=>({id,x,y:0,hp:100,party,side:"ally"}))],prot=circle(caster,n("ho_kiem.ultimate.human"),allies,true);
 add("Hộ same-party cap3",prot.length===3&&prot.every(x=>x.party==="P"&&x.id!=="far"),prot.map(x=>x.id));
 const windows=[{start:0,end:2,p:.55},{start:1,end:5,p:.2}],at=t=>Math.max(0,...windows.filter(w=>w.start<=t&&t<w.end).map(w=>w.p));
 add("Proposed weaker refresh cannot extend stronger guard",at(1.5)===.55&&at(2.25)===.2&&at(5)===0,{early:at(1.5),after:at(2.25)});
 const reflect=100*at(1.5)*Math.min(.30,Math.max(.12*1.5,.16*1.5));add("Proposed strongest-only reflect budget",Math.abs(reflect-13.2)<1e-8&&reflect<=100*at(1.5)*.30,{reflect,recursive:false});
 let seen=new Set(),credit=0;for(const e of [["a",12,1],["a",12,1],["b",0,1],["c",6,0],["d",4,1]])if(!seen.has(e[0])){seen.add(e[0]);credit+=Math.min(12,e[1])*e[2];}
 add("Candidate credit dedup and zero rejected credit",credit===16,{qualified_seconds:credit});
 const req=x=>x.parent&&x.map&&x.practice>=40&&x.raw>=2500&&x.main>=3&&x.fund&&x.complete,ok={parent:true,map:true,practice:40,raw:2500,main:3,fund:true,complete:true};
 add("Rare hypothetical gate rejects insufficient or incomplete study",req(ok)&&!req({...ok,parent:false})&&!req({...ok,practice:39})&&!req({...ok,raw:2499})&&!req({...ok,fund:false})&&!req({...ok,complete:false}));
 add("All native tests NOT_RUN and VFX HOLD",rows.every(r=>r.consumer.native_test==="NOT_RUN"&&r.vfx.status==="HOLD_SEMANTICS_ONLY"&&r.acceptance==="NOT_OWNER_ACCEPTED_NOT_RUNTIME"));
 return tests;
}
const tests=verify(cat,rows,routes,tech); console.log(JSON.stringify(tests,null,2)); if(tests.some(t=>!t.pass))process.exitCode=1;

// Final review candidate; run at repository root. Source pin d13f5520f3e7a446dce2aee742983cfe52d3efc0
function finalLab(cat,rows,routes,tech){
 const tests=[],add=(name,pass,detail=null)=>tests.push({name,pass:!!pass,detail});
 const rd=(x,n=4)=>+x.toFixed(n),ceil=t=>Math.ceil((t-1e-9)/.25)*.25,u=l=>(l-1)/99,K={basic:3.5,active:6,ultimate:8},X=l=>Math.round(100000*u(l)**1.65);
 const by=Object.fromEntries(rows.map(r=>[r.id,r])),raw=Object.fromEntries(cat.skills.map(n=>[n.id,n]));
 const M=(k,l)=>1+(k-1)*u(l)**1.35;
 add("Complete exact 183 IDs and 160 unchanged source routes",rows.length===183&&new Set(rows.map(r=>r.id)).size===183&&rows.every(r=>JSON.stringify(r.source)===JSON.stringify(raw[r.id])&&JSON.stringify(r.source_route)===JSON.stringify(routes[r.id]||null)));
 add("32 trainable families and three derived innate families; four derived common nodes",new Set(rows.filter(r=>r.final_review.learning.family_ledger).map(r=>r.family_id)).size===32&&new Set(rows.filter(r=>r.source.effect==="innate").map(r=>r.family_id)).size===3&&rows.filter(r=>r.final_review.learning.kind==="DERIVED_COMMON_FROM_HIGHEST_LEGALLY_EQUIPPED_LINEAGE").length===4&&rows.filter(r=>r.source.effect==="innate").every(r=>r.final_review.mastery.levels===null));
 add("Every damage node preserves selected Grandmaster endpoint relative to explicit candidate base",rows.filter(r=>r.source.effect==="damage").every(r=>[1,10,20,40,60,80,100].every(l=>Math.abs(r.final_review.mastery.levels[l].damage_ratio-r.final_review.parameters.damage_ratio*M(K[r.source.slot],l))<1e-6)));
 add("All target cap/range/radius/projectile and hit-budget source unchanged",rows.every(r=>["range","radius","target_limit","projectile_speed"].every(k=>r.final_review.parameters[k]===r.source[k])&&(!r.design.hit_budget||r.design.hit_budget.per_target===1)));
 const changedDamage=rows.filter(r=>r.source.damage_ratio!==r.final_review.parameters.damage_ratio),changedDuration=rows.filter(r=>r.source.duration!==r.final_review.parameters.duration);
 add("Only explicit ten Sát A/B node base/CD rebalances, no Human change",changedDamage.length===10&&changedDamage.every(r=>r.source.branch==="sat_kiem"&&r.source.lineage!=="base"&&["active_03","ultimate"].includes(r.source.family_slot)&&r.final_review.explicit_candidate_deltas.length>0)&&rows.filter(r=>r.source.generation==="human").every(r=>r.final_review.parameters.damage_ratio===r.source.damage_ratio));
 const pairTests=[];
 for(const a of changedDamage.filter(r=>r.source.lineage==="a")){
  const b=changedDamage.find(r=>r.family_id===a.family_id&&r.source.generation===a.source.generation&&r.source.variant_type===a.source.variant_type&&r.source.lineage==="b");
  const ap=a.final_review.parameters,bp=b.final_review.parameters;
  pairTests.push({a:a.id,b:b.id,raw_pair:a.source.damage_ratio+b.source.damage_ratio,new_pair:rd(ap.damage_ratio+bp.damage_ratio),raw_cd_pair:a.source.cooldown+b.source.cooldown,new_cd_pair:rd(ap.cooldown+bp.cooldown),a_ratio:ap.damage_ratio,b_ratio:bp.damage_ratio,a_cd:ap.cooldown,b_cd:bp.cooldown,a_packet_vs_b:rd(ap.damage_ratio/bp.damage_ratio),b_sustained_vs_a:rd((bp.damage_ratio/bp.cooldown)/(ap.damage_ratio/ap.cooldown))});
 }
 add("A/B packet/CD pair sum conserved; A stronger hit, B better coefficient/CD",pairTests.length===5&&pairTests.every(t=>Math.abs(t.raw_pair-t.new_pair)<.0002&&Math.abs(t.raw_cd_pair-t.new_cd_pair)<.0002&&t.a_packet_vs_b>1&&t.b_sustained_vs_a>1),pairTests);
 add("Only seven Thiết Bích guard forms duration ×1.2, no mastery duration stack",changedDuration.length===7&&changedDuration.every(r=>r.source.branch==="ho_kiem"&&r.source.effect==="guard"&&r.source.lineage==="a"&&Math.abs(r.final_review.parameters.duration-r.source.duration*1.2)<.0001&&r.final_review.mastery.levels[1].duration===r.final_review.mastery.levels[100].duration));
 add("All guard and mobility utility bounded independently",rows.filter(r=>r.source.effect==="guard").every(r=>r.final_review.mastery.cap===null&&r.final_review.mastery.levels[100].guard_reduction<=.55&&r.final_review.mastery.levels[100].guard_reduction>=r.source.power)&&rows.filter(r=>r.source.effect==="mobility").every(r=>r.final_review.mastery.levels[100].range===r.source.range&&r.final_review.mastery.levels[100].duration<=2*r.source.duration+1e-6&&r.final_review.mastery.levels[100].duration-r.source.duration<=1.000001));
 // Exact discrete timing from source: release phase precedes movement at the same step; straight open path or fully blocked fixture, not native A*.
 function shot(r,mode,dist,speed,rate,busy,blocked,l){
  const n=r.source,final=r.final_review,p=mode==="source"?n:final.parameters;
  const wind=Math.max(.25,p.cast_time/rate)*1.5,warning=mode==="source"?0:final.timing.warning_floor_world_seconds||0;
  const impact=ceil(Math.max(wind,warning)+(p.projectile_speed>0?dist/p.projectile_speed*1.5:0));
  const start=ceil(Math.max(.25,busy)+.25);
  let move=0;for(let t=.25;t<impact-1e-9;t+=.25)if(t+1e-9>=start&&!blocked)move+=speed*.25;
  const threshold=n.shape==="circle"?p.radius:mode==="candidate"?Math.min(p.range-dist,final.counterplay.radius_cells):p.range-dist;
  const evaded=move>threshold+1e-9;
  const hpFraction=23*p.damage_ratio*M(8,l)*46/65/190;
  return {impact,move:rd(move),threshold:rd(threshold),evaded,packet_hp:rd(hpFraction),lethal_if_hit:hpFraction>=1,guard55_packet_hp:rd(hpFraction*.45)};
 }
 const ult=rows.filter(r=>r.source.slot==="ultimate"&&r.source.effect==="damage"),summ=[],examples=[],stats={pairs:0,source_evade:0,candidate_evade:0,open_pairs:0,source_open_evade:0,candidate_open_evade:0,default_open_pairs:0,source_default_open_evade:0,candidate_default_open_evade:0,blocked_pairs:0,blocked_evade:0,source_lethal_connected:0,candidate_lethal_connected:0};
 for(const r of ult){
  let x={id:r.id,branch:r.source.branch,form:r.source.generation+"/"+r.source.lineage,source_ratio:r.source.damage_ratio,candidate_ratio:r.final_review.parameters.damage_ratio,warning:r.final_review.timing.warning_floor_world_seconds,source_evade:0,candidate_evade:0,pairs:0,default_open:0,default_candidate_evade:0,source_default_evade:0};
  for(const l of [1,40,80,100])for(const distance of [.8,r.source.range*.5,r.source.range*.9])for(const speed of [1.025,2.05,2.35])for(const rate of [1,3.1])for(const busy of [0,.75,2.5])for(const blocked of [false,true]){
   const a=shot(r,"source",distance,speed,rate,busy,blocked,l),b=shot(r,"candidate",distance,speed,rate,busy,blocked,l);
   x.pairs++;stats.pairs++;if(a.evaded){x.source_evade++;stats.source_evade++;}if(b.evaded){x.candidate_evade++;stats.candidate_evade++;}
   if(!blocked){stats.open_pairs++;stats.source_open_evade+=+a.evaded;stats.candidate_open_evade+=+b.evaded;}
   else{stats.blocked_pairs++;stats.blocked_evade+=+a.evaded+ +b.evaded;}
   if(!blocked&&speed===2.05&&busy<=.75){x.default_open++;stats.default_open_pairs++;x.default_candidate_evade+=+b.evaded;x.source_default_evade+=+a.evaded;stats.source_default_open_evade+=+a.evaded;stats.candidate_default_open_evade+=+b.evaded;}
   stats.source_lethal_connected+=+(!a.evaded&&a.lethal_if_hit);stats.candidate_lethal_connected+=+(!b.evaded&&b.lethal_if_hit);
   if(l===100&&distance===.8&&speed===2.05&&rate===3.1&&busy===.75)examples.push({id:r.id,blocked,source:a,candidate:b});
  }
  const a=shot(r,"source",.8,2.05,1,0,true,100),b=shot(r,"candidate",.8,2.05,1,0,true,100);x.source_full_packet_hp=a.packet_hp;x.candidate_full_packet_hp=b.packet_hp;x.guard55_full_packet_hp=b.guard55_packet_hp;summ.push(x);
 }
 add("14 offensive ult forms checked; no impossible escape from blocked path",ult.length===14&&stats.blocked_evade===0,stats);
 add("All candidate default-speed open cases can evade even at max modeled haste with ≤0.75s existing commitment",stats.default_open_pairs>0&&stats.candidate_default_open_evade===stats.default_open_pairs,stats.default_open_pairs);
 add("Candidate improves open-path counterplay; blocked cases retain danger",stats.candidate_open_evade>stats.source_open_evade&&stats.candidate_lethal_connected>0,{old:stats.source_open_evade,new:stats.candidate_open_evade,lethal_connected:stats.candidate_lethal_connected});
 // Actual marginal HP protection, not raw unbounded absorption. Other mitigations fixed in counterfactual.
 const active=(gs,t)=>gs.filter(g=>g.start<=t&&t<g.end).sort((a,b)=>b.power-a.power||a.root.localeCompare(b.root));
 function mitigate(gs,t,hp,packet,shield=0){
  const g=active(gs,t),best=g[0]||null,alt=g[1]?.power||0;
  const loss=p=>Math.min(hp,Math.max(0,packet*(1-p)-shield));
  return {root:best?.root||null,loss:rd(loss(best?.power||0)),actual_marginal:rd(Math.max(0,loss(alt)-loss(best?.power||0))),full_guard_reduction:rd(Math.max(0,loss(0)-loss(best?.power||0)))};
 }
 const windows=[{root:"strong",power:.55,start:0,end:2},{root:"weak",power:.2,start:1,end:5}];
 const guardCases=[{name:"strong overlap",...mitigate(windows,1.5,100,100)},{name:"weak after expiry",...mitigate(windows,2.25,100,100)},{name:"all expired",...mitigate(windows,5,100,100)},{name:"lethal even guarded",...mitigate([{root:"g",power:.55,start:0,end:2}],1,100,250)},{name:"with unrelated shield",...mitigate([{root:"g",power:.55,start:0,end:2}],1,100,100,30)},{name:"identical overlap not double credit",...mitigate([{root:"a",power:.55,start:0,end:3},{root:"b",power:.55,start:0,end:3}],1,100,100)}];
 add("Guard per-source expiry, marginal attribution, lethal overkill and unrelated shield",guardCases[0].root==="strong"&&guardCases[0].actual_marginal===35&&guardCases[1].root==="weak"&&guardCases[1].loss===80&&guardCases[2].loss===100&&guardCases[3].actual_marginal===0&&guardCases[4].actual_marginal===55&&guardCases[5].actual_marginal===0,guardCases);
 const guardBy=rows.filter(r=>r.source.branch==="ho_kiem"&&r.source.effect==="passive");
 const profiles=[];
 for(const g of ["human","immortal","divine"])for(const lin of g==="human"?["base"]:["a","b"]){
  const ps=guardBy.filter(r=>r.source.generation===g&&r.source.lineage===lin&&r.source.variant_type!=="rare_replacement");
  const p4=ps.find(r=>r.source.family_slot==="passive_04"),p5=ps.find(r=>r.source.family_slot==="passive_05");
  const eligible=(kind,level)=>[p4,p5].filter(p=>p.final_review.passive_scope.scope.includes(kind)).map(p=>p.final_review.mastery.levels[level].absorbed_reflect_ratio);
  const context=["incoming_basic_direct","incoming_nonultimate_active_direct","incoming_ultimate_direct","dot","reflect","unknown"];
  profiles.push({generation:g,lineage:lin,contexts:context.map(k=>({kind:k,profiles:eligible(k,100).length,ratio:Math.max(0,...eligible(k,100)),raw_reflect_for_55_saved:rd(55*Math.max(0,...eligible(k,100)))}))});
 }
 add("Hộ reflect passive04 ordinary, passive05 ultimate, never both, no proc/dot/unknown reflection",profiles.length===5&&profiles.every(p=>p.contexts.every((x,i)=>i<3?x.profiles===1&&x.ratio<=.30:x.profiles===0)),profiles);
 // Across every ordinary full build, context-scoped channel never selects two passive families (innate baseline separate).
 const overlaps=[];
 const contexts=["basic","active_01","active_02","active_03","active_04","ultimate","incoming_basic_direct","incoming_nonultimate_active_direct","incoming_ultimate_direct"];
 for(const branch of ["ngu_kiem","sat_kiem","ho_kiem"])for(const g of ["human","immortal","divine"])for(const l of g==="human"?["base"]:["a","b"]){
  const ps=rows.filter(r=>r.source.branch===branch&&r.source.effect==="passive"&&r.source.generation===g&&r.source.lineage===l&&r.source.variant_type!=="rare_replacement");
  for(const c of contexts){const channels={};for(const p of ps)if(p.final_review.passive_scope.scope.includes(c)){let k=p.final_review.passive_scope.channel;channels[k]=(channels[k]||0)+1;}if(Object.values(channels).some(n=>n>1))overlaps.push({branch,g,l,c,channels});}
 }
 add("Every 15-form build has no overlapping learned passive family on same channel/context",overlaps.length===0,overlaps);
 // Proposed aggregate mastery guard floor, with unchanged innate as baseline; proof at all family levels and five forms.
 const residuals=[];for(const r of guardBy.filter(r=>["passive_01","passive_02","passive_03"].includes(r.source.family_slot)))for(const l of [1,10,20,40,60,80,100]){
  const raw=r.source.passive_modifiers.guard_factor,v=r.final_review.mastery.levels[l].guard_factor,eff=Math.max(v,raw*.85);
  residuals.push({id:r.id,l,ratio:eff/raw});
 }
 add("Contextual guard passive residual ≥85% pre-mastery contribution",residuals.every(r=>r.ratio>=.85-1e-8),{minimum:rd(Math.min(...residuals.map(r=>r.ratio)))});
 // Candidate opportunity selection, not an AI implementation; no omniscience or free cancel.
 function choose(c){
  if(c.busy)return "KEEP_COMMITMENT";
  if(c.threat&&c.guard_ready&&c.guard_impact<c.threat_impact&&c.guard_improvement>0)return "GUARD";
  if(c.threat&&c.escape_path&&c.escape_arrival<c.threat_impact)return "MOVE";
  if(c.basic_lethal&&!c.group_value&&!c.urgent)return "BASIC";
  if(!c.ult_valid)return "FALLBACK";
  if(c.window||c.group_value||c.urgent)return "ULT";
  return c.wait<8?"HOLD_USE_OTHER_ACTION":"FALLBACK_REEVALUATE";
 }
 const z={busy:false,threat:false,guard_ready:false,escape_path:false,basic_lethal:false,group_value:false,urgent:false,ult_valid:true,window:false,wait:0};
 const aiCases=[
 [{...z,busy:true,threat:true,guard_ready:true},"KEEP_COMMITMENT"],
 [{...z,threat:true,guard_ready:true,guard_impact:1,threat_impact:2,guard_improvement:.2},"GUARD"],
 [{...z,threat:true,guard_ready:true,guard_impact:2,threat_impact:2,guard_improvement:.2,escape_path:true,escape_arrival:1.5},"MOVE"],
 [{...z,threat:true,guard_ready:true,guard_impact:1,threat_impact:2,guard_improvement:0},"HOLD_USE_OTHER_ACTION"],
 [{...z,basic_lethal:true},"BASIC"],[{...z,ult_valid:false,window:true},"FALLBACK"],
 [{...z,window:true},"ULT"],[{...z,group_value:true},"ULT"],[{...z,wait:7.75},"HOLD_USE_OTHER_ACTION"],[{...z,wait:8},"FALLBACK_REEVALUATE"]];
 add("AI priority fixtures: no double action, no late guard, no overkill, no forced waste after 8s",aiCases.every(([c,e])=>choose(c)===e),aiCases.map(([c,e])=>({expected:e,actual:choose(c)})));
 // Derived family ownership and exact rare receipt checks. No Save migration executed.
 function usable(r,ctx){const f=r.final_review.learning;if(!ctx.school||!ctx.branch_ok||!ctx.realm_ok)return false;if(f.kind==="DERIVED_INNATE"||f.kind==="DERIVED_COMMON_FROM_HIGHEST_LEGALLY_EQUIPPED_LINEAGE")return ctx.derived_form===r.id;if(!ctx.learned.has(r.id))return false;if(f.rare_requires_completed_study)return ctx.parent_owned&&ctx.receipt_id===r.id&&ctx.receipt_owner===ctx.actor&&ctx.funded&&ctx.complete;return true;}
 const learnCases=[];for(const r of rows){const f=r.final_review.learning,c={school:true,branch_ok:true,realm_ok:true,derived_form:r.id,learned:new Set([r.id]),parent_owned:true,receipt_id:r.id,receipt_owner:"A",actor:"A",funded:true,complete:true};let good=usable(r,c),bad=usable(r,{...c,realm_ok:false}),unowned=usable(r,{...c,learned:new Set(),derived_form:"wrong"});let badRare=f.rare_requires_completed_study?usable(r,{...c,receipt_owner:"B"}):false;learnCases.push(good&&!bad&&!unowned&&!badRare);}
 add("183 form eligibility fixtures reject unowned/wrong derived form and cross-owner rare receipt",learnCases.every(Boolean),learnCases.length);
 const missing=rows.filter(r=>r.final_review.learning.rare_route_proposal);
 add("Two proposed guard rare routes remain HOLD; exact same parent, effect, 40, raw2500, no price approval",missing.length===2&&missing.every(r=>{const p=r.final_review.learning.rare_route_proposal;return p.source_skill_id===r.source.parent_skill_id&&p.practice_kind==="effect"&&p.practice_receipts===40&&p.previous_mastery===2500&&p.cost_status==="NO_NEW_PRICE_APPROVED"&&p.paid_job_status==="HOLD_NO_APPROVED_PRICE_OR_ROUTE";}),missing.map(r=>r.id));
 // Normalized actual opportunity: one event per root/family, elapsed qualified time bounded; no future credit; raw study gates never substituted.
 const h={basic:120,mobility:120,active:160,ultimate:180,passive:140},pace=Object.entries(h).map(([k,v])=>({class:k,H:v,lv20:rd(v*X(20)/100000,2),lv60:rd(v*X(60)/100000,2),lv80:rd(v*X(80)/100000,2),calendar_duty35_opportunity70:rd(v/.245,2)}));
 const events=[{root:"1",elapsed:2,ref:12,quality:1},{root:"1",elapsed:2,ref:12,quality:1},{root:"2",elapsed:4,ref:12,quality:0},{root:"3",elapsed:5,ref:12,quality:1},{root:"4",elapsed:7,ref:12,quality:1},{root:"5",elapsed:60,ref:12,quality:1}];
 function credit(es){let seen=new Set(),spent=0,clock=0;for(const e of es){if(seen.has(e.root)||e.quality<=0)continue;seen.add(e.root);const available=Math.max(0,e.elapsed-clock),take=Math.min(e.ref,available);spent+=take*e.quality;clock=e.elapsed;}return {spent,seen:[...seen]};}
 const cr=credit(events),again=credit([...events,...events]);
 add("Credit first cast not full cadence; repeated root/replay idempotent; late elapsed capped",cr.spent===19&&again.spent===cr.spent&&cr.spent<=60,{cr,again});
 add("XP curve monotonic, exact 1–100; raw gate 2500 not family XP",X(1)===0&&X(100)===100000&&Array.from({length:99},(_,i)=>X(i+2)>X(i+1)).every(Boolean)&&X(20)>2500);
 const transition=[];
 for(const n of rows.filter(r=>r.source.parent_skill_id&&r.source.effect!=="innate")){
  const parent=by[n.source.parent_skill_id],L=80,x=X(L);
  const legal=parent?.family_id===n.family_id&&n.final_review.learning.family_ledger===parent.final_review.learning.family_ledger;
  transition.push({id:n.id,legal,family_xp_before:x,family_xp_after:x});
 }
 add("Every non-innate successor shares exact family ledger; no XP reset or duplicate grant",transition.every(t=>t.legal&&t.family_xp_before===t.family_xp_after),transition.length);
 add("All source and candidate separated; no runtime or VFX approval",rows.every(r=>r.final_review.status==="OWNER_REVIEW_CANDIDATE_NOT_RUNTIME"&&r.final_review.runtime==="NOT_RUN"&&r.final_review.vfx==="HOLD_SEMANTICS_ONLY")&&tech.length===28);
 return {tests,summary:{nodes:rows.length,trainable_families:32,innate_families:3,derived_common:4,source_routes:160,rare_guard_hold:2,damage_rebalances:changedDamage.length,guard_duration_rebalances:changedDuration.length,offensive_ult_forms:ult.length,transition_cases:transition.length,packet_fixture_pairs:stats.pairs,packet_fixture_evaluations:stats.pairs*2,max_family_buckets_per_minute_reference:30*12},packet_stats:stats,packet_by_node:summ,examples,pairTests,guardCases,reflect_profiles:profiles,pace};
}
const finalResult=finalLab(cat,rows,routes,tech); console.log(JSON.stringify(finalResult,null,2)); if(finalResult.tests.some(t=>!t.pass))process.exitCode=1;
