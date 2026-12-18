// Independent research; no game runtime or Save writes.
function run(s){
const clamp=(v,a,b)=>Math.max(a,Math.min(b,v)),price=(v,q)=>Math.ceil(v*s.priceFactors[clamp(s.anchors[q-1],1,6)-1]),round=x=>Math.round(x*10000)/10000;
function evalBuild(b,t){
let g=Math.pow(1.65,t.realm-1)*Math.pow(1.03,t.floor-1),a={attack:23*g,defense:19*g,max_hp:190*g,crit_chance:.05,crit_damage:1.5,defense_penetration:0,attack_speed:0,damage_reduction:0},pct={attack:0,defense:0,max_hp:0};let effects=[];
for(let x of b.items)for(let [k,v] of Object.entries(x.stats))a[k]+=v*s.grades[x.q-1];
if(b.set){let rule=s.sets[b.set];for(let n of [2,3,4])if(b.count>=n)for(let e of rule.thresholds[n]||[]){let v=e.value*(1+.01*(t.realm-1));if(e.condition==="always"&&Object.hasOwn(pct,e.channel))pct[e.channel]+=v;else if(e.condition==="always"&&["crit_chance","crit_damage","defense_penetration","attack_speed"].includes(e.channel))a[e.channel]+=v;else effects.push({...e,value:v})}}
for(let k in pct)a[k]*=1+pct[k];
let ratio=1,critBonus=0,remain=1;
for(let e of effects){let ok=e.condition==="basic hit"||e.condition==="always"||e.condition==="elite or boss"&&t.tier!=="normal"||e.condition==="target DEF >= attacker ATK or shield active"&&t.stats.defense>=a.attack;if(ok){if(["all_damage","direct_damage","basic_attack_damage"].includes(e.channel))ratio+=e.value;if(e.channel==="crit_chance")critBonus+=e.value}if(e.channel==="damage_reduction"&&e.condition==="direct hit")remain*=1-e.value}
let p=clamp(a.crit_chance+critBonus-(t.stats.crit_resistance||0),0,1),d=a.attack*ratio*(2*a.attack/(2*a.attack+t.stats.defense*(1-a.defense_penetration)))*(1-(t.stats.damage_reduction||0))*(1+p*(a.crit_damage-1)),dps=d*(1+a.attack_speed)/1.6;
let ma=t.stats.attack,mp=clamp(t.stats.crit_chance||.05,0,1),incoming=ma*(2*ma/(2*ma+a.defense*(1-(t.stats.defense_penetration||0))))*(1+mp*((t.stats.crit_damage||1.5)-1))*remain/1.6;
return {dps,durability:a.max_hp/incoming,attack:a.attack,hp:a.max_hp,defense:a.defense}
}
let records=[],n=0,summary=[];
for(let r=1;r<=3;r++){
let slots=s.early.filter(x=>x.realm===r),w=slots.find(x=>x.slot==="weapon"),others=slots.filter(x=>x.slot!=="weapon"),builds=[];
for(let q of [0,1,2,3,4])for(let mask=0;mask<(1<<others.length);mask++){let items=others.filter((x,i)=>mask&(1<<i)).map(x=>({...x,q:1}));if(q)items.push({...w,q});builds.push({id:"ordinary:"+q+":"+mask,items,cost:items.reduce((a,x)=>a+price(x.value,x.q),0),set:null})}
for(let lineage of Object.keys(s.sets)){let pp=s.pieces.filter(x=>x.lineage===lineage&&x.generation==="human"&&slots.some(y=>y.id===x.base));if(pp.length!==4)continue;for(let mask=0;mask<16;mask++){let chosen=pp.filter((p,i)=>mask&(1<<i));if(chosen.length<2)continue;let items=chosen.map(p=>{let row=slots.find(x=>x.id===p.base);return {...row,id:p.id,value:Math.max(row.value,p.value),q:1}});let rest=slots.filter(x=>!items.some(y=>y.slot===x.slot));for(let m=0;m<(1<<rest.length);m++){let all=items.concat(rest.filter((x,i)=>m&(1<<i)).map(x=>({...x,q:1})));builds.push({id:lineage+":"+mask+":"+m,items:all,cost:all.reduce((a,x)=>a+price(x.value,1),0),set:lineage,count:chosen.length})}}}
for(let t of s.targets.filter(x=>x.realm===r)){let b0=evalBuild({items:[]},t);let vals=builds.map(b=>({b,e:evalBuild(b,t)}));n+=vals.length;
for(let budget of s.assumptions.budgets){let pool=vals.filter(x=>x.b.cost<=budget),best=(key)=>pool.reduce((a,x)=>x.e[key]>a.e[key]+1e-10||Math.abs(x.e[key]-a.e[key])<1e-10&&x.b.cost<a.b.cost?x:a);let format=x=>({id:x.b.id,cost:x.b.cost,items:x.b.items.map(y=>[y.id,y.q]),dps:round(x.e.dps/b0.dps),survival:round(x.e.durability/b0.durability)});let d=best("dps"),h=best("durability");records.push({target:t.id,realm:r,budget,attack:format(d),durability:format(h),same:d.b.id===h.b.id});}
}
}
const enhancement=[];let row=s.early.find(x=>x.id==="design.gear.r01.weapon");for(let q of [1,4])for(let packs of [1,4])for(let protectedMode of [false,true]){let de=[],df=[];for(let k=1;k<=25;k++){let p=Math.min(1,s.prob[k]*packs),down=k<15?0:k<20?.25:k<25?.40:.50,drop=k<15?0:k===25?2:1,prot=protectedMode&&drop>0&&p<1,d=prot?0:(1-p)*down,fee=Math.ceil(row.value*(.012+.0018*k+.00018*k*k)*(1+.05*(s.anchors[q-1]-1)))*packs;let unit=Math.ceil(row.value*(.012+.0018*k+.00018*k*k)*(1+.05*(s.anchors[q-1]-1)));if(prot)fee+=Math.ceil(unit*.25);let a=(1+d*de.slice(Math.max(0,de.length-drop)).reduce((a,b)=>a+b,0))/p,f=(fee+d*df.slice(Math.max(0,df.length-drop)).reduce((a,b)=>a+b,0))/p;de.push(a);df.push(f);if([5,10,15,20,25].includes(k))enhancement.push({q,packs,protected:protectedMode,level:k,mult:s.mult[k],attempts:round(de.reduce((a,b)=>a+b,0)),feeOnly:round(df.reduce((a,b)=>a+b,0))})}}
const affixChannels={};for(let x of s.affixes){let k=x.channel;(affixChannels[k]??=[]).push(x.id)}
let weapon=s.early.find(x=>x.id==="design.gear.r01.weapon"),prices=s.grades.map((factor,i)=>({q:i+1,factor,price:price(weapon.value,i+1),buyers:s.cash.filter(x=>x.budget>=price(weapon.value,i+1)).length}));
return{evaluations:n,comparisons:records,enhancement,prices,affixChannels,notes:"Direct-hit expected-value proxy only; no actual encounters, skills, RNG affix rolls, acquisition, world gates, rare Q5/6 builds, cooldown, travel, crit-dependent set bonus, health-state or guard triggers. Set comparison seven named lineages; same realm human, Q1 pieces, conditional basic-hit subset only. R1 reference stats, R2/3 native anchors. Survival = theoretical incoming damage duration, not win odds. Fee-only Markov uses discrete level transitions, omits materials, wage, XP remainder and access."}
}
if(require.main===module){const fs=require('node:fs'),p=require('node:path');process.stdout.write(JSON.stringify(run(JSON.parse(fs.readFileSync(p.join(__dirname,'tmb_r1_r3_build_utility_inputs.json'),'utf8'))),null,2)+'\n')}module.exports=run;
