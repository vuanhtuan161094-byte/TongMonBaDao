// Read-only TMB capacity research. No game APIs or mutations.
const fs=require('node:fs'),path=require('node:path');
function simulate(I){
 const K=I.constants,M=Object.fromEntries(I.material.map(x=>[x.id,x])),med=Object.fromEntries(I.medicine.filter(x=>x.realm===1).map(x=>[x.family,x]));
 const map={linh_moc:"wood",thanh_thiet:"ore",thanh_linh_thao:"herb",linh_coc:"grain"},B=b=>Object.fromEntries(Object.entries(b).map(([k,v])=>[map[k],v])),hb=B(med.heal.base_bom),tb=B(med.tuvi.base_bom),gb=B(I.sword.bom),wb={wood:I.ward.inputs.linh_moc*100,ore:I.ward.inputs.thanh_thiet*100};
 const sk=Object.keys(I.obs.stock),raw=["wood","ore","herb","grain"],sum=a=>a.reduce((s,x)=>s+x,0),cl=x=>Math.max(0,x);
 function roles(n,p){let w=I.policies[p],a=w.map(x=>Math.floor(x*n/12)),order=w.map((x,i)=>[i,x*n/12-a[i]]).sort((a,b)=>b[1]-a[1]||a[0]-b[0]);for(let i=0;i<n-sum(a);){a[order[i][0]]++;i++;if(sum(a)===n)break} // corrected remainder below
 // Fill any remainder left by loop using same largest remainders without duplicate assignment.
 a=w.map(x=>Math.floor(x*n/12));const rem=n-sum(a);for(let i=0;i<rem;i++)a[order[i][0]]++;
 return Object.fromEntries(I.roles.map((r,i)=>[r,a[i]]))}
 const cols=["n","policy","plan","infra","H","demand","market","q1","cashEnvelope","sites","qi","roles","quota","dispatchCap","reqHeal","reqTuvi","missHeal","missTuvi","daysCovered","gearMade","gearNeed","wardMade","wardNeed","formationMade","formationNeed","formationSlotLaborUpper","careLT","wardGrossFeeLT","rawQ1Lots","otherGradeLots","exportsLots","quotaPressureDays","gearBacklogDays","fieldBatches","finalStock","made","used","sold","day1","day7","day30"];
 function one(n,p,plan,infra,H,pressure,market,q1=.8,cash=null){
  const a=roles(n,p),sites=infra==="single_L1"?1:Math.ceil(n/12),qi=infra==="scaled_qi16"?16:8;
  const s={...I.obs.stock},start={...s},made=Object.fromEntries(sk.map(k=>[k,0])),used={...made},sold={...made},d=I.demands[pressure],req={heal:0,tuvi:0},miss={heal:0,tuvi:0},carry={herb:0,grain:0};
  const quota=market==="closed"?0:Math.min(K.marketCap,K.marketPerActor*n),dispatchCap=market==="closed"?0:Math.min(quota,K.perSale*Math.min(H-1,a.logistics*H));
  const gearNeed=Math.ceil(.2*n),wardNeed=Math.ceil(.1*n),formationNeed=sites;
  let gear=0,ward=0,formationUpper=0,daysCovered=0,care=0,wCash=0,high=0,fieldBatches=0,exports=0,pressureDays=0,gearBacklog=0,left=cash===null?Infinity:cash,snap={};
  function add(k,x){s[k]+=x;made[k]+=x}
  function spend(b,num){for(const [k,v] of Object.entries(b)){s[k]-=v*num;used[k]+=v*num}}
  function cap(b,res={}){return Math.min(...Object.entries(b).map(([k,v])=>cl(Math.floor((s[k]-(res[k]||0))/v))))}
  function merge(a,b,n){for(const [k,v] of Object.entries(b))a[k]=(a[k]||0)+v*n}
  for(let day=1;day<=30;day++){
   const daily={};for(const k of ["heal","tuvi"]){daily[k]=Math.floor(day*n*d[k]+1e-8)-Math.floor((day-1)*n*d[k]+1e-8);req[k]+=daily[k]}
   const alc=Math.min(a.alchemy,sites*K.slots.alchemy)*H,hn=cl(Math.ceil((daily.heal+Math.min(K.targetMax,2*n)-s.heal)/med.heal.output)),tn=cl(Math.ceil((daily.tuvi+Math.min(K.targetMax,10*n)-s.tuvi)/med.tuvi.output)),hp=Math.min(hn,Math.floor(alc/2)),tp=Math.min(tn,Math.floor((alc-hp*2)/3));
   const reserve={},need={};merge(reserve,hb,Math.ceil(daily.heal/30));merge(reserve,tb,Math.ceil(daily.tuvi/20));merge(need,hb,hp);merge(need,tb,tp);
   // Only demand that fits worker and shared forge slots enters planned raw needs.
   const shop=sites*K.slots.forge*H,gp=Math.min(gearNeed-gear,Math.floor(a.forging*H/6),Math.floor(shop/6)),wp=Math.min(wardNeed-ward,Math.floor(a.talisman*H/10),Math.floor((shop-gp*6)/10),Math.floor(left/(K.wardGross+I.ward.fee_lt)));
   merge(need,gb,gp);merge(need,wb,wp);
   if(plan==="pull_reserve")merge(need,reserve,1);
   for(const [k,id,r] of [["ore","thanh_thiet","mining"],["wood","linh_moc","forestry"]]){
     const m=M[id],max=Math.min(Math.floor(Math.min(a[r],sites*2)*H/m.cycle_minutes),sites*(K.nodeInitialBatches+Math.floor(H/m.regrow_minutes_per_batch)));
     add(k,m.units*Math.min(max,plan==="push_capacity"?max:cl(Math.ceil(((need[k]||0)-s[k])/m.units))));
   }
   const fieldCap=Math.min(Math.floor(Math.min(a.herbalism,sites*K.slots.field)*H/K.fieldActive),sites*K.plots*Math.floor(H/3),Math.floor(qi*H/3),Math.floor(left/K.care));
   const wants=["herb","grain"].map(k=>cl(Math.ceil(((need[k]||0)-s[k])/(600*q1)))),plant=plan==="push_capacity"?fieldCap:Math.min(fieldCap,sum(wants));
   let hplant=plan==="push_capacity"?Math.ceil(plant/2):Math.min(wants[0],plant);
   if(plan!=="push_capacity"&&wants[0]&&wants[1]&&sum(wants)>plant)hplant=Math.floor(plant*wants[0]/sum(wants));
   for(const [k,batches] of [["herb",hplant],["grain",plant-hplant]]){const x=batches*6*q1+carry[k],lots=Math.floor(x+1e-8);carry[k]=x-lots;add(k,lots*100);high+=batches*600-lots*100}
   care+=plant*K.care;left-=plant*K.care;fieldBatches+=plant;
   const h=Math.min(hp,cap(hb)),t=Math.min(tn,Math.floor((alc-h*2)/3),cap(tb,{herb:(hb.herb||0)*h,wood:(hb.wood||0)*h}));spend(hb,h);add("heal",h*30);spend(tb,t);add("tuvi",t*20);
   let ok=true;for(const k of ["heal","tuvi"]){const x=Math.min(s[k],daily[k]);spend({[k]:1},x);miss[k]+=daily[k]-x;if(x<daily[k])ok=false}if(ok)daysCovered++;
   const ng=ok?Math.min(gp,cap(gb,reserve)):0;spend(gb,ng);gear+=ng;
   const nw=ok?Math.min(wardNeed-ward,Math.floor(a.talisman*H/10),Math.floor((shop-ng*6)/10),cap(wb,reserve),Math.floor(left/(K.wardGross+I.ward.fee_lt))):0;
   spend(wb,nw);ward+=nw;wCash+=nw*(K.wardGross+I.ward.fee_lt);left-=nw*(K.wardGross+I.ward.fee_lt);
   formationUpper+=Math.min(Math.floor(a.formation*H/K.formation.minutes),Math.floor((shop-ng*6-nw*10)/K.formation.minutes));
   if(gear<gearNeed)gearBacklog++;
   const surplus=Object.fromEntries(raw.map(k=>[k,cl(Math.floor((s[k]-Math.max(40,4*n)*100-(reserve[k]||0))/100))]));
   let available=sum(Object.values(surplus)),leftSale=dispatchCap;if(market!=="closed"&&available>dispatchCap)pressureDays++;
   for(const k of raw.slice().sort((a,b)=>surplus[b]-surplus[a])){const x=Math.min(leftSale,surplus[k]);leftSale-=x;s[k]-=100*x;sold[k]+=100*x;exports+=x}
   for(const k of sk)if(!Number.isInteger(s[k])||s[k]<0||s[k]!==start[k]+made[k]-used[k]-sold[k])throw Error("Stock conservation failed "+k);
   if(high<0||left<0||gear>gearNeed||ward>wardNeed)throw Error("capacity/funding invariant");
   if([1,7,30].includes(day))snap[day]=[miss.heal,miss.tuvi,s.heal,s.tuvi,sum(raw.map(k=>s[k]))/100,high/100,gear,ward,exports,care,wCash];
  }
  return [n,p,plan,infra,H,pressure,market,q1,cash,sites,qi,I.roles.map(k=>a[k]),quota,dispatchCap,req.heal,req.tuvi,miss.heal,miss.tuvi,daysCovered,gear,gearNeed,ward,wardNeed,0,formationNeed,formationUpper,care,wCash,sum(raw.map(k=>s[k]))/100,high/100,exports,pressureDays,gearBacklog,fieldBatches,sk.map(k=>s[k]),sk.map(k=>made[k]),sk.map(k=>used[k]),sk.map(k=>sold[k]),snap[1],snap[7],snap[30]];
 }
 const rows=[];for(const n of I.populations)for(const p of Object.keys(I.policies))for(const plan of I.plans)for(const infra of I.infra)for(const H of I.windows)for(const d of Object.keys(I.demands))for(const market of I.markets)rows.push(one(n,p,plan,infra,H,d,market));const mainCount=rows.length;
 for(const n of I.populations)for(const infra of I.infra)for(const cash of [null,I.obs.treasury,0])rows.push(one(n,"historical_mix","pull_reserve",infra,240,"observed_pressure","dispatch_only",.5,cash));
 const obj=row=>Object.fromEntries(cols.map((k,i)=>[k,row[i]])),main=rows.slice(0,mainCount).map(obj),stress=rows.slice(mainCount).map(obj),pct=x=>+(100*(1-(x.missHeal+x.missTuvi)/(x.reqHeal+x.reqTuvi))).toFixed(2);
 const brief=x=>({n:x.n,infra:x.infra,plan:x.plan,served:pct(x),missHeal:x.missHeal,missTuvi:x.missTuvi,gear:x.gearMade,gearNeed:x.gearNeed,ward:x.wardMade,wardNeed:x.wardNeed,care:x.careLT,wardFunding:x.wardGrossFeeLT,raw:x.rawQ1Lots,other:x.otherGradeLots,exports:x.exportsLots,coveredDays:x.daysCovered,req:x.reqHeal+x.reqTuvi,cash:x.cashEnvelope});
 const base=main.filter(x=>x.policy==="historical_mix"&&x.plan==="pull_reserve"&&x.H===240&&x.demand==="observed_pressure"&&x.market==="dispatch_only").map(brief);
 const paired=main.filter(x=>x.policy==="historical_mix"&&x.infra==="scaled_qi16"&&x.H===240&&x.demand==="observed_pressure"&&x.market==="dispatch_only").map(brief);
 const summary={mainCount,stressCount:rows.length-mainCount,daySteps:rows.length*30,mainAllMedicine:main.filter(x=>x.daysCovered===30).length,mainGearAll:main.filter(x=>x.gearMade===x.gearNeed).length,mainBoth:main.filter(x=>x.daysCovered===30&&x.gearMade===x.gearNeed).length,byPlan:I.plans.map(plan=>{const a=main.filter(x=>x.plan===plan);return {plan,n:a.length,medicineAll:a.filter(x=>x.daysCovered===30).length,gearAll:a.filter(x=>x.gearMade===x.gearNeed).length,both:a.filter(x=>x.daysCovered===30&&x.gearMade===x.gearNeed).length}}),base,paired,stress:stress.filter(x=>x.infra==="scaled_qi16").map(brief),market:I.populations.map(n=>[n,Math.min(4000,48*n),Math.min(4000,48*n)/n])};
 return {summary,columns:cols,stockOrder:sk,snapshotOrder:["missHealCum","missTuviCum","healStock","tuviStock","rawQ1Lots","otherGradeLots","swordsCum","wardsCum","exportsCum","careLTCum","wardGrossFeeLTCum"],rows}
}
const I=JSON.parse(fs.readFileSync(path.join(__dirname,'tmb_r1_r3_supply_demand_inputs.json'),'utf8'));const R=simulate(I);fs.writeFileSync(path.join(__dirname,'tmb_r1_r3_supply_demand_results.json'),JSON.stringify(R));console.log(JSON.stringify(R.summary,null,2));
