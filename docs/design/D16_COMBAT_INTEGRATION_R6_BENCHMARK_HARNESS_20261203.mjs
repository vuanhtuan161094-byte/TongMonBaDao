// Offline reproducible R6 benchmark harness. All fixture IDs local only, no gameplay registry changes.
export function makeBench(model,db){
 const nodes=db.nodes,cat=db.equipment,by=new Map(nodes.map(s=>[s.id,s])),rare=id=>/\.rare(?:_passive)?\./.test(id),tier=r=>r<=10?"human":r<=20?"immortal":"divine",branches=[...new Set(nodes.filter(s=>s.branch).map(s=>s.school+"|"+s.branch))];
 const pool=new Map();for(let s of nodes){let k=s.school+"|"+s.tier;let a=pool.get(k)||[];a.push(s);pool.set(k,a);}
 const aBy=new Map(db.anchor.species.map(s=>[s.id,s])),encounters=[...db.anchor.species.map(s=>({...s,key:s.id,kind:"anchor"})),...db.boss.bosses.map(s=>({...s,key:s.id,kind:"named"})),...db.leaders.variants.map(s=>{let a=aBy.get(s.source_species_id);return {...a,...s,key:s.encounter_key,realm:s.source_realm,floor:s.source_floor,kind:"leader",skills:a.skills,phases:s.phase_thresholds,phaseModifier:s.skills.phase_modifier}}),{...aBy.get(db.boss.legacy_boss.species_id),...db.boss.legacy_boss,key:"legacy:"+db.boss.legacy_boss.species_id,kind:"legacy"}];
 function enemySkill(s,basic=false){
  let e=typeof s.effect==="object"?s.effect:null,fx=basic?"damage":e?.id||s.effect||"damage",shape=s.shape||"single_target";if(shape==="dash_single")shape="single_target";if(shape==="charge_line")shape="line";if(!["single_target","circle","line"].includes(shape))shape="circle";let power=e?.magnitude??s.power??0,dur=e?.duration_seconds??s.duration??0;
  return {id:s.id||"fixture.basic",school:"monster",slot:basic?"basic":"active",effect:fx,minimum_phase:s.minimum_phase||1,interruptible:s.interruptible===true,power,duration:dur,target_policy:s.target_policy,effective:{element:s.element||"physical",direct_ratio:s.damage_ratio||0,cast_seconds:s.cast_time??s.cast_seconds??0,cooldown_seconds:s.cooldown??s.cooldown_seconds??10,basic_interval_seconds:s.interval_seconds??1.7,shape,range:s.range||2.4,radius:s.radius||2.5,target_cap:s.target_limit||1,split_hits:1,heal_target_hp_ratio:fx==="heal"?power:0,guard_reduction:fx==="guard"?power:0,shield_target_hp_ratio:fx==="shield"?power:0,guard_duration_seconds:dur,poison_stacks_apply:fx==="poison"?(s.poison_stacks||1):0,poison_tick_ratio:fx==="poison"?power:0,poison_duration_seconds:dur,mark_factor:fx==="mark"?(e?1+power:power):1,mark_duration:dur,slow_factor:fx==="slow"?1-power:1,slow_duration:dur,cleanse_count:fx==="cleanse"?Math.max(1,Math.round(power)):0}};
 }
 function enemy(enc,d,id,x=0,y=0){
  let row=(enc.difficulties||enc.difficulty_stats||[]).find(x=>x.difficulty===d)||enc.stats;
  if(enc.kind==="leader")row=enc.difficulty_stats.find(x=>x.difficulty===d);
  const stats={...enc.stats,...row,resistances:enc.resistances},basic=enemySkill(enc.basic||{id:enc.key+":basic-reference",damage_ratio:1,range:2.4,interval_seconds:1.7},true);
  return model.makeActor({id,team:"B",realm:enc.realm,floor:enc.floor||1,stats,element:enc.element||null,x,y,role:enc.kind==="anchor"?(enc.tier==="elite"?"elite":enc.tier==="boss"?"boss":"enemy"):"boss",skills:[...(Array.isArray(enc.skills)?enc.skills:[]).map(s=>enemySkill(s)),basic],phaseThresholds:enc.phases||[],phaseModifier:enc.phaseModifier||null});
 }
 function selection(school,branch,realm,lin="a",mode="normal",forced=null){
  let t=tier(realm),stage=realm<25?1:realm<29?2:3,legal=(pool.get(school+"|"+t)||[]).filter(s=>(!s.branch||s.branch===branch)&&(!s.lineage||s.lineage==="base"||s.lineage===lin||s.lineage==="rare_"+lin)&&(!rare(s.id)||mode==="rare"&&realm>=29)&&(!s.effective.required_divine_stage||s.effective.required_divine_stage<=stage));if(mode==="rare"){let rep=new Set(legal.filter(s=>rare(s.id)).map(s=>s.replaces));legal=legal.filter(s=>!rep.has(s.id));}
  let p=legal.filter(s=>["active","ultimate"].includes(s.slot)&&s.branch===branch),basic=legal.find(s=>s.slot==="basic"),ult=p.find(s=>s.slot==="ultimate"),active=p.filter(s=>s.slot==="active").sort((a,b)=>a.id.localeCompare(b.id));let chosen=[...(ult?[ult]:[]),...active].slice(0,4);
  if(mode==="mobility"){let m=legal.find(s=>s.slot==="mobility");if(m)chosen=[m,...chosen.slice(0,3)];}
  if(forced){let n=by.get(forced);if(n&&["active","ultimate","mobility"].includes(n.slot))chosen=[n,...chosen.filter(x=>x.family_id!==n.family_id)].slice(0,4);}
  const pas=legal.filter(s=>["passive","innate"].includes(s.slot)&&s.branch===branch).slice(0,6);
  return [...chosen,...(basic?[basic]:[]),...pas];
 }
 function disciple(school,branch,realm,floor,lin,id,x,y,mode="normal",role="damage"){
  let skills=selection(school,branch,realm,lin,mode),element=skills.find(s=>["metal","wood","water","fire","earth"].includes(s.effective.element))?.effective.element||"metal",g=1.65**(realm-1)*1.03**(floor-1),kit=cat.kit_refs.find(x=>x.realm===realm)?.grade1||{},flat=Object.fromEntries(Object.entries(kit).map(([k,v])=>[k,v*(1.03**(floor-1))]));
  return model.makeActor({id,team:"A",realm,floor,x,y,skills,roots:{[element]:50},flat,role});
 }
 const testBasic={id:"fixture.local.basic",school:"fixture",slot:"basic",effect:"damage",effective:{element:"physical",direct_ratio:.1,basic_interval_seconds:1.5,shape:"single_target",range:9,radius:0,target_cap:1,split_hits:1}};
 function focusRun(s){
  let realm=s.tier==="human"?10:s.tier==="immortal"?20:30,lin=s.lineage?.endsWith("b")?"b":"a",g=1.65**(realm-1),mode=rare(s.id)?"rare":"normal",n=s.branch||branches.find(k=>k.startsWith(s.school+"|"))?.split("|")[1],other=selection(s.school,n,realm,lin,mode,s.id),skills=[s];if(s.slot==="passive"||s.slot==="innate")skills.push(...other.filter(x=>x.slot==="basic"||x.effect==="summon").slice(0,2));
  if(s.effect==="guard"&&db.p1.some(p=>p.b===s.id)){let z=other.find(x=>x.effect==="summon");if(z)skills.unshift(z);}
  let a=model.makeActor({id:"focus",team:"A",realm,x:0,y:0,stats:{max_hp:190*g,attack:23*g,defense:19*g},roots:{metal:50},skills}),ally=model.makeActor({id:"ally",team:"A",realm,x:.5,y:.5,stats:{max_hp:190*g,attack:23*g,defense:19*g},skills:[]});a.hp*=.55;ally.hp*=.4;
  const enemies=Array.from({length:3},(_,i)=>model.makeActor({id:"enemy"+i,team:"B",realm,x:1.2+i*.45,y:(i-1)*.4,stats:{max_hp:4000*g,attack:7*g,defense:19*g},skills:[testBasic]}));if(s.effect==="cleanse")ally.dots=[{owner:enemies[0],s:testBasic,root:"fixture:existing-poison",until:20,next:1,ratio:.05}];if(s.effect==="consume_poison")enemies[0].dots=[{owner:a,s:testBasic,root:"fixture:existing-poison",until:20,next:1,ratio:.05}];
  const r=model.runBattle({actors:[a,ally,...enemies],seed:123,dt:.25,limit:8,forceMobility:true,trace:true});
  const relevant=r.records.filter(x=>x.skill===s.id&&x.kind!=="cast_start"&&x.kind!=="commit");return {id:s.id,slot:s.slot,effect:s.effect,applied:r.used.includes(s.id),observed:[...new Set(relevant.map(x=>x.kind))],numericErrors:r.errors.length};
 }
 function runMatrix(options={}){
  let results=[],errors=[],coverage=new Set(),maxTargets=0,cases=0;const selectedEnc=options.encounters||encounters,lines=options.lines||["a"],selectedBranches=options.branches||branches;
  for(let k of selectedBranches){let [school,branch]=k.split("|");for(let d=1;d<=5;d++)for(let enc of selectedEnc)for(let lin of lines){let a=disciple(school,branch,enc.realm,enc.floor||1,lin,"a",-3,0),b=enemy(enc,d,"b");let r=model.runBattle({actors:[a,b],dt:options.dt||.5,limit:options.limit||180,seed:123456+d});cases++;if(r.errors.length)errors.push({school,branch,enc:enc.key,d,lin,errors:r.errors});for(let id of r.used)if(by.has(id))coverage.add(id);maxTargets=Math.max(maxTargets,r.targetMax);results.push({school,branch,encounter:enc.key,kind:enc.kind,difficulty:d,lineage:lin,result:r.winner==="A"?"WIN":r.winner==="B"?"DOWN":"TIMEOUT",seconds:r.seconds,dps:r.stats[0].damage/r.seconds,hps:r.stats[0].healing/r.seconds,remaining:r.stats[0].hp/r.stats[0].maxhp,moves:r.moves,events:r.events});}}
  return {cases,errors,coverage:[...coverage],maxTargets,results};
 }
 return {encounters,branches,selection,enemy,enemySkill,disciple,focusRun,runMatrix};
}
