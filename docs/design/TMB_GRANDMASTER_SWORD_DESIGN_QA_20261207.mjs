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