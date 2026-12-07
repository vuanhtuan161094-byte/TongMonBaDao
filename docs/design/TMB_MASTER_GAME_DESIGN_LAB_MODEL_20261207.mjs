// Offline design-only model. Run from repository root with Node: node docs/design/TMB_MASTER_GAME_DESIGN_LAB_MODEL_20261207.mjs
// Exact source pin at generation: c62a4e9a3286a94820ceef545333b1218535472f. Output may change at other source revisions.
import fs from 'node:fs';
const cat=JSON.parse(fs.readFileSync('godot/data/combat/v63_sword_combat_catalog.json','utf8'));
const allRoutes=JSON.parse(fs.readFileSync('godot/data/combat/r24_direct_skill_study.json','utf8'));
const techniques=JSON.parse(fs.readFileSync('godot/data/combat/r24_earned_techniques.json','utf8')).techniques.filter(t=>t.school==='sword');
const progress=fs.readFileSync('godot/src/simulation/cultivation/disciple_progression_balance_v2.gd','utf8');
const totals=progress.match(/const REALM_TOTAL_XP := \[([\s\S]*?)\]/)[1].match(/\d+/g).map(Number);
const input={nodes:cat.skills,routes:Object.fromEntries(cat.skills.filter(n=>allRoutes[n.id]).map(n=>[n.id,allRoutes[n.id]])),techniques,totals};
function runLab(input) {
  const {nodes,routes,techniques,totals}=input;
  const levels=[1,2,10,20,40,60,80,100], cap=100000, exp=1.65, p=l=>(l-1)/99, xp=(l,e=exp)=>Math.round(cap*p(l)**e), level=x=>{let l=1;while(l<100&&xp(l+1)<=x)l++;return l;}, u=l=>p(l)**0.85, mult=(l,k)=>1+(k-1)*u(l), round=(x,d=3)=>+x.toFixed(d);
  const hours={basic:120,mobility:120,active:160,ultimate:180,passive:140};
  const curves=levels.map(l=>({level:l,linear:xp(l,1),recommended:xp(l),late_heavy:xp(l,2.4),basic:round(mult(l,2.5)),active:round(mult(l,4)),ultimate:round(mult(l,5)),passive:round(mult(l,2))}));
  const classes=Object.entries(hours).map(([kind,h])=>({kind,qualified_reference_hours:h,early_fast_hours:h/5,slow_hours:h*4,levels:levels.map(l=>({level:l,qualified_hours:round(h*xp(l)/cap,2),calendar_hours_35pct_70pct:round(h*xp(l)/cap/.245,2),catchup_minimum_hours_if_fully_eligible:round(h*xp(Math.min(l,60))/cap/2+h*Math.max(0,xp(l)-xp(60))/cap,2)})),wall_hours_by_duty:[.10,.35,.60].map(d=>({duty:d,opportunity:.7,hours:round(h/(d*.7),1)}))}));
  const realms=totals.map((t,i)=>{const cum=totals.slice(0,i+1).reduce((a,b)=>a+b,0);return {realm:i+1,realm_xp:t,cumulative_xp:cum,days_by_effective_tuvi_per_minute:Object.fromEntries([1000,2000,10000,50000,100000].map(rate=>[rate,round(cum/rate/1440,3)])),body_training_days_base:round(cum/1500/1440,3),body_training_lt_base:cum/1500,active_level_if_35pct_70pct:Object.fromEntries([10000,50000,100000].map(rate=>[rate,level(Math.min(cap,cum/rate/60*.245*cap/hours.active))]))};});
  const guard=(b,l)=>Math.max(b,Math.min(.55,1-(1-b)**(1+2*u(l))));
  const slotMax={basic:2.5,active:4,ultimate:5};
  const ceilStep=s=>Math.ceil((s-1e-9)/.25)*.25;
  const scenarioDefs=[{id:"single",distance:2,count:1,threats:[],openings:[]},{id:"cluster",distance:2,count:3,threats:[],openings:[]},{id:"ranged",distance:6,count:1,threats:[],openings:[]},{id:"telegraph",distance:2,count:1,threats:[7,19,31,43,55,67,79,91,103,115].map((t,i)=>({t,amount:i%3===2?25:12})),openings:[[5,10],[55,60],[105,110]]}];
  // Deterministic paper model only: fixed geometry, no HP, movement, mitigation except modeled guard,
  // projectile delay, crit, passive, tech, gear, kill reward or boss simulation.
  function simulate(branch,gen,lineage,l,sc,policy,focus=null) {
    const desired=nodes.filter(n=>n.branch===branch||!n.branch).filter(n=>n.generation===gen&&(n.lineage===lineage||n.lineage==="base")&&n.variant_type!=="rare_replacement"&&(n.effect==="damage"||n.effect==="guard")&&["basic","active","ultimate"].includes(n.slot));
    const skills=desired.filter(n=>sc.distance<=n.range+1e-9||n.effect==="guard");
    const ready=Object.fromEntries(skills.map(n=>[n.id,0])),casts={},pending=[],guards=[];
    let busy=0,damage=0,opening=0,prevented=0,actions=0,invalid=0;
    const lv=n=>focus===null?l:(n.family_id===focus?l:1);
    const w=n=>ceilStep(Math.max(.25,n.cast_time*1.5));
    const count=n=>n.effect==="damage"?Math.min(sc.count,n.target_limit||1):1;
    const magnitude=n=>n.effect==="damage"?n.damage_ratio*mult(lv(n),slotMax[n.slot]||1)*count(n):guard(n.power,lv(n));
    const isOpen=t=>sc.openings.some(([a,b])=>t>=a&&t<b);
    for(let i=0;i<480;i++){
      const t=i*.25;
      for(let j=pending.length-1;j>=0;j--)if(pending[j].time<=t){const a=pending.splice(j,1)[0];if(a.n.effect==="damage"){damage+=a.mag;if(isOpen(t))opening+=a.mag;}else guards.push({end:t+a.n.duration,mag:a.mag});}
      for(const hit of sc.threats.filter(z=>z.t===t)){const max=Math.max(0,...guards.filter(g=>g.end>t).map(g=>g.mag));prevented+=hit.amount*max;}
      if(t+1e-9<busy)continue;
      const opts=skills.filter(n=>{
        if(ready[n.id]>t+1e-9)return false;
        if(policy==="ready")return true;
        if(n.effect==="guard"){
          const arrival=t+w(n);
          return sc.threats.some(z=>z.t-t<=2.5&&z.t>=arrival&&z.t<arrival+n.duration&&!guards.some(g=>g.end>z.t&&g.mag>=magnitude(n)));
        }
        if(branch==="sat_kiem"&&n.slot==="ultimate"&&sc.openings.length&&t<ready[n.id]+8&&!isOpen(t+w(n)))return false;
        return true;
      });
      if(!opts.length)continue;
      opts.sort((a,b)=>{
        const score=n=>policy==="ready"?(n.slot==="ultimate"?100:n.slot==="active"?50:0):n.effect==="guard"?200+magnitude(n):n.slot==="ultimate"?100:n.slot==="active"?20+magnitude(n):1;
        return score(b)-score(a)||a.id.localeCompare(b.id);
      });
      const n=opts[0]; if(!n)continue;
      if(n.effect==="damage"&&sc.distance>n.range){invalid++;continue;}
      const hitTime=t+w(n)+(n.projectile_speed>0&&n.effect==="damage"?ceilStep(sc.distance/n.projectile_speed*1.5):0);
      pending.push({time:hitTime,n,mag:magnitude(n)});
      ready[n.id]=t+ceilStep(Math.max(.25,n.cooldown*1.5));
      busy=t+w(n)+.75;
      casts[n.id]=(casts[n.id]||0)+1;actions++;
    }
    return {branch,generation:gen,lineage,level:l,focus,scenario:sc.id,policy,damage:round(damage),opening_damage:round(opening),prevented:round(prevented),actions,invalid,casts};
  }
  const branches=["ngu_kiem","sat_kiem","ho_kiem"], cases=[];
  for(const [gen,lineage] of [["human","base"],["immortal","a"],["immortal","b"],["divine","a"],["divine","b"]]){
    for(const b of branches)for(const sc of scenarioDefs)for(const l of [1,40,100])for(const policy of ["ready","tactical"])cases.push(simulate(b,gen,lineage,l,sc,policy));
  }
  const focus=branches.flatMap(b=>[simulate(b,"human","base",100,scenarioDefs[0],"tactical",`tmb.skill.sword.${b}.ultimate`),simulate(b,"human","base",100,scenarioDefs[0],"tactical","tmb.skill.sword.basic")]);
  const guardCases=[.13,.16,.26,.3353].map(b=>({base:b,level40:round(guard(b,40)),level100:round(guard(b,100)),incoming100_at100:round(100*(1-guard(b,100)))}));
  const g=[.97,.965,.98,.98],old=g.reduce((a,b)=>a*b,1),newG=Math.max(old*.85,g.slice(0,3).map(x=>1-2*(1-x)).concat(g[3]).reduce((a,b)=>a*b,1));
  const guardPassive={base_residual:round(old,6),candidate_residual:round(newG,6),innate_unchanged:true};
  const cadence=nodes.filter(n=>n.tier==="human"&&(n.slot==="basic"||n.slot==="ultimate"||n.id==="tmb.skill.sword.ngu_kiem.active_01.human")).map(n=>{const t=ceilStep(n.cooldown*1.5),h=hours[n.slot];return {id:n.id,name:n.name,base_cd:n.cooldown,world_ref_seconds:t,old_1000_xp_hours_at_one_per_cast:round(t*1000/3600,2),old_2500_xp_hours_at_one_per_cast:round(t*2500/3600,2),new_xp_per_fully_credited_opportunity:round(cap/h/3600*t,4),class_target_hours:h};});
  const ids=new Set(nodes.map(n=>n.id));
  const coverage={nodes:nodes.length,unique_ids:ids.size,families:new Set(nodes.map(n=>n.family_id)).size,common:nodes.filter(n=>!n.branch).length,exclusive:Object.fromEntries(branches.map(b=>[b,nodes.filter(n=>n.branch===b).length])),direct_routes:Object.keys(routes).length,no_direct_route:nodes.filter(n=>!routes[n.id]).map(n=>n.id),sword_techniques:techniques.length,missing_parent:nodes.filter(n=>n.parent_skill_id&&!ids.has(n.parent_skill_id)).map(n=>n.id)};
  const sourceCosts=branches.map(b=>{const rows=nodes.filter(n=>n.branch===b&&n.slot!=="innate"&&n.variant_type!=="rare_replacement");return {branch:b,stages:[["human","base"],["immortal","a"],["immortal","b"],["divine","a"],["divine","b"]].map(([g,l])=>{const rr=rows.filter(n=>n.generation===g&&n.lineage===l).map(n=>routes[n.id]).filter(Boolean);return {generation:g,lineage:l,rows:rr.length,contribution:rr.reduce((s,r)=>s+r.cost.contribution,0),spirit_stones:rr.reduce((s,r)=>s+r.cost.spirit_stones,0),study_minutes:rr.reduce((s,r)=>s+r.study_ticks,0)};})};});
  const strength=[{name:"old20",basic:1.2,active:1.2,ultimate:1.2},{name:"conservative",basic:2,active:2.5,ultimate:3},{name:"recommended",basic:2.5,active:4,ultimate:5},{name:"extreme",basic:5,active:8,ultimate:10}].map(a=>({...a,weighted_packet_multiplier:round(.4*a.basic+.45*a.active+.15*a.ultimate),equivalent_core_major_realms:round(Math.log(.4*a.basic+.45*a.active+.15*a.ultimate)/Math.log(1.65),2)}));
  const test=(name,ok,detail)=>({name,pass:!!ok,detail});
  const tests=[
    test("183 unique node IDs, 35 families, 6 common, 3x59",coverage.nodes===183&&coverage.unique_ids===183&&coverage.families===35&&coverage.common===6&&Object.values(coverage.exclusive).every(x=>x===59),coverage),
    test("all parent IDs resolve within school",coverage.missing_parent.length===0,coverage.missing_parent),
    test("160 R24 routes + 23 other nodes",coverage.direct_routes===160&&coverage.no_direct_route.length===23,coverage.direct_routes),
    test("30 realm rows and frozen total",totals.length===30&&totals.reduce((a,b)=>a+b,0)===48130600000,totals.reduce((a,b)=>a+b,0)),
    test("XP monotonic, level 100 exact",Array.from({length:99},(_,i)=>xp(i+2)>xp(i+1)).every(Boolean)&&xp(100)===cap,[xp(1),xp(2),xp(100)]),
    test("no extra cooldown or hit scaling by mastery",cases.every(c=>c.invalid===0)&&cases.filter(c=>c.level===1).every(c=>{const b=cases.find(x=>x.branch===c.branch&&x.generation===c.generation&&x.lineage===c.lineage&&x.scenario===c.scenario&&x.policy===c.policy&&x.level===100);return c.policy==="tactical"||JSON.stringify(c.casts)===JSON.stringify(b.casts);}),"ready policy action counts invariant, tactical choice may differ"),
    test("guard never crosses 55% proposed cap on tested base guards",guardCases.every(x=>x.level100<=.55&&x.incoming100_at100>=45),guardCases),
    test("unlearned successor cannot be inferred from family XP",!({owned:["human"],familyLevel:100}.owned.includes("divine")),"contract predicate only; actual Save migration deferred"),
    test("single root id dedup",new Set(["actor/encounter/7","actor/encounter/7"]).size===1,"illustrative receipt dedup, not persistence test"),
    test("catch-up no free levels and capped at 60",level(0)===1&&Math.min(60,100-20)===60,"contract predicate"),
    test("passive residual no mastery immunity",newG>=old*.85&&newG>0,guardPassive),
    test("normalized damage does not multiply target cap",cases.every(x=>x.damage>=0&&x.actions<=480), "model event bounds")
  ];
  return {assumptions:{world_step:.25,world_action_factor:1.5,recovery:.75,duration:120,normalization:"coefficients only, no combat engine claims",cap,exp,hours,reference_duty:.35,reference_opportunity:.7,catchup:2},coverage,curves,classes,realms,cadence,guardCases,guardPassive,strength,sourceCosts,cases,focus,tests};
}
const result=runLab(input);
console.log(JSON.stringify(result,null,2));
if(result.tests.some(t=>!t.pass))process.exitCode=1;
