// Read-only calibration extension; retains original model and inputs.
function calibrate(s,o){
const {A,C}=s,M=Object.fromEntries(s.materials.map(x=>[x.id,x])),policies={hunt:[3,0,1,1,1,0],production:[0,2,2,2,0,0],craft:[1,1,1,1,1,1],balanced:[2,1,1,1,.5,.5]};
function sim(p,days,priority,tax,market,kills,q1,spend){
 let [h,ore,wood,field,alc,forge]=p,treasury=A.treasury,personal=0,mint=0,laborTax=0,sale=0,hunt=0,care=0,healSpend=0,unfunded=0,short=0,heal=0,swords=0,killCount=0,carry=0,stock={thanh_thiet:0,linh_moc:0,thanh_linh_thao:0,otherGrade:0},seed=A.seed;
 const rand=()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296};
 function labor(gross,cost=0){if(treasury<cost){unfunded++;return false}treasury-=cost;care+=cost;let n=gross*o.assumptions.laborTax+carry,t=Math.floor(n/100);carry=n%100;mint+=gross;laborTax+=t;treasury+=t;personal+=gross-t;return true}
 let brew=s.medicine.find(x=>x.realm===1&&x.family==="heal"),blade=s.swords[0].grade_variants[0];
 for(let day=0;day<days;day++){
 let daily=0,quota=market?6*A.quotaPerActor:0;
 for(let i=0;i<h;i++)for(let k=0;k<kills;k++){let u=rand(),id=u<C.weights.truc_thu?"truc_thu":u<C.weights.truc_thu+C.weights.thanh_lang?"thanh_lang":"hac_lang",gross=C.hunt[id]*(priority?C.mult:1);if(!priority)gross=Math.min(gross,Math.max(0,C.cap-daily));daily+=gross;let t=Math.floor(gross*tax/100);treasury+=t;personal+=gross-t;hunt+=gross;killCount++}
 for(let [n,id] of [[ore,"thanh_thiet"],[wood,"linh_moc"],[field,"thanh_linh_thao"]]){let m=M[id],b=Math.floor(A.minutes*n/m.cycle_minutes);if(m.regrow_minutes_per_batch)b=Math.min(b,m.capacity_batches+Math.floor(A.minutes/m.regrow_minutes_per_batch));for(let z=0;z<b;z++){if(!labor(m.standard_work,m.external_seed_or_care_cost_CT))break;if(id==="thanh_linh_thao"){let units=Math.round(m.units*q1);stock[id]+=units;stock.otherGrade+=m.units-units}else stock[id]+=m.units}}
 let need=2*h,n=Math.min(Math.floor(alc*A.minutes/brew.cycle_minutes),Math.max(0,Math.ceil((need-heal)/brew.output)));
 for(let i=0;i<n;i++){if(!Object.entries(brew.base_bom).every(([k,q])=>stock[k]>=q))break;labor(brew.standard_work);for(let [k,q] of Object.entries(brew.base_bom))stock[k]-=q;heal+=brew.output}
 let served=Math.min(heal,need);if(spend==="heal_only"){served=Math.min(served,Math.floor(personal/o.assumptions.healPrice));let paid=served*o.assumptions.healPrice;personal-=paid;treasury+=paid;healSpend+=paid}
 short+=need-served;heal-=served;
 if(forge*A.minutes>=blade.cycle_minutes&&Object.entries(blade.bom).every(([k,q])=>stock[k]>=q)){labor(blade.standard_work);for(let [k,q] of Object.entries(blade.bom))stock[k]-=q;swords++}
 for(let k of ["thanh_thiet","thanh_linh_thao","linh_moc","otherGrade"]){let reserve=k==="otherGrade"?0:(forge>0?(blade.bom[k]||0):0)+(alc>0?(brew.base_bom[k]||0):0),lots=Math.min(quota,Math.max(0,Math.floor((stock[k]-reserve)/100))),gross=lots*s.prices[k==="otherGrade"?"thanh_linh_thao":k],share=Math.floor(gross*A.share);stock[k]-=lots*100;quota-=lots;treasury+=gross-share;personal+=share;sale+=gross}
 }
 if(treasury+personal!==A.treasury+mint+sale+hunt-care)throw Error("cash invariant");
 return{treasury,personal,combined:treasury+personal,mint,laborTax,sale,hunt,care,healSpend,unfunded,unservedHeal:short,swords,killCount,stock,heal};
}
const scenarios=[];for(let [name,p] of Object.entries(policies))for(let days of [1,7,30])for(let priority of [false,true])for(let tax of [0,25,100])for(let market of [false,true])for(let kills of [6,12,24])for(let q1 of o.assumptions.gradeQ1Ratios)for(let spending of o.assumptions.spendingModes)scenarios.push({name,days,priority,tax,market,kills,q1,spending,...sim(p,days,priority,tax,market,kills,q1,spending)});
const base=scenarios.filter(x=>x.days===7&&!x.priority&&x.tax===25&&x.market&&x.kills===12&&x.q1===5/6&&x.spending==="heal_only");
const summary={};for(let name of Object.keys(policies)){let a=scenarios.filter(x=>x.name===name);summary[name]={n:a.length,unfunded:a.filter(x=>x.unfunded>0).length,missingHeal:a.filter(x=>x.unservedHeal>0).length,swordPositive:a.filter(x=>x.swords>0).length}}
const ext=o.funding.mint.gross+o.flows.market+o.flows.hunt+o.flows.origin+o.flows.personalExport-o.flows.npcBuy-o.flows.seed-o.flows.capital-o.flows.fees;
return{scenarios,base,summary,identifiedExternalNet:ext,closingMinusIdentified: o.closing.combined-ext,notes:"No initial LT opening assertion. 26 LT residual may be opening/unclassified; initial_total_money is not proven LT. Formation and personal transfers not double counted."}
}
if(require.main===module){const fs=require('node:fs'),p=require('node:path');const read=n=>JSON.parse(fs.readFileSync(p.join(__dirname,n),'utf8'));process.stdout.write(JSON.stringify(calibrate(read('tmb_r1_r3_quantitative_inputs.json'),read('tmb_r1_r3_calibration_observations.json')),null,2)+'\n')}module.exports=calibrate;
