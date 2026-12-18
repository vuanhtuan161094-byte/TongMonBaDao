// Read-only evidence-based personal-wallet sensitivity. Not Godot.
function run(s){
const add=(a,b)=>a+b,sum=a=>a.reduce(add,0),keys=["healQ1","healQ2","tuviQ1","tuviQ2"];
const people=s.rows.map(row=>({...Object.fromEntries(s.cols.map((k,i)=>[k,row[i]])),...s.wallets.find(x=>x.id===row[0]),role:s.roles[row[0]],usedToday:s.today[row[0]]||0}));
const totalWallet=sum(people.map(x=>x.wallet));if(totalWallet!==70335||sum(people.map(x=>x.mintGross))!==88730||sum(people.map(x=>x.mintTax))!==26616||sum(people.map(x=>x.fundedNet))!==7812||sum(people.map(x=>x.legacyPaid))!==123||sum(people.map(x=>x.marketShare))!==5191||sum(people.map(x=>x.formationPaid))!==840||sum(people.map(x=>x.formationReceived))!==588||sum(people.flatMap(x=>keys.map(k=>x[k]*s.prices[k])))!==6587)throw Error("receipt projection mismatch");
const gini=a=>{a=[...a].sort((x,y)=>x-y);return sum(a.map((x,i)=>(2*(i+1)-a.length-1)*x))/(a.length*sum(a)||1)};
const observed=people.map(x=>({id:x.id,role:x.role,wallet:x.wallet,laborNet:x.laborNet,paidPills:sum(keys.map(k=>x[k])),pillLT:x.pill,paidPillToLabor:x.laborNet?x.pill/x.laborNet:null,identifiedIncome:x.laborNet+x.marketShare+x.buyback+x.exportPersonal+x.tripBounty+x.formationReceived,optionalBudget:x.budget,remainingDailyTuviCap:Math.max(0,20-x.usedToday)}));
function sim(days,incomeScale,supplyScale,demand,order,optional){
let treasury=s.treasury,stock={...s.stock},actors=people.map(x=>({...x,balance:x.wallet,paid:0,received:0,tuviWant:0,healWant:0,tuviServed:0,healServed:0,blockedCash:0,blockedStock:0,gearWant:0,gearBought:0,attuneWant:0,attuneBought:0,optionalCashBlocked:0,optionalStockBlocked:0,studyBought:0,formationTrips:0,spentToday:0})),issue=0,unfundedTransfers=0,studyTransfer=0,formationTransfer=0,gearTransfer=0,attuneTransfer=0,pillTransfer=0,gearStock=0,talismanStock=optional==="conditional_stock"?s.unownedTalisman:0;
let tick=(n,day,scale)=>Math.floor(n*day*scale/s.elapsed)-Math.floor(n*(day-1)*scale/s.elapsed);
let ordered=()=>[...actors].sort((a,b)=>order==="low_cash"?(a.balance-b.balance||a.id.localeCompare(b.id)):a.id.localeCompare(b.id));
let transfer=(a,cost,kind)=>{a.balance-=cost;treasury+=cost;a.paid+=cost;if(kind==="pill")pillTransfer+=cost;if(kind==="gear")gearTransfer+=cost;if(kind==="attune")attuneTransfer+=cost;if(kind==="study")studyTransfer+=cost};
let fund=(a,n)=>{let v=Math.min(treasury,n);treasury-=v;a.balance+=v;a.received+=v;unfundedTransfers+=n-v};
let budget=a=>Math.max(0,Math.min(a.balance-16,Math.floor((Math.max(0,a.balance-16)+a.spentToday)*.30)-a.spentToday,Math.floor(Math.max(0,a.balance-16)*.30)));
for(let d=1;d<=days;d++){
let gross=tick(s.marketGross,d,incomeScale),personalShare=0;issue+=gross;treasury+=gross;
for(let a of actors){
a.spentToday=0;
let m=tick(a.mintGross,d,incomeScale),tax=Math.min(m,tick(a.mintTax,d,incomeScale));issue+=m;treasury+=tax;a.balance+=m-tax;a.received+=m-tax;
let share=tick(a.marketShare,d,incomeScale);personalShare+=share;fund(a,share);
fund(a,tick(a.fundedNet+a.legacyPaid+a.buyback,d,incomeScale));
let ext=tick(a.exportPersonal+a.tripBounty,d,incomeScale);issue+=ext;a.balance+=ext;a.received+=ext;
}
for(let k of keys)stock[k]+=tick(s.produced[k],d,supplyScale);
if(optional==="conditional_stock"){gearStock+=1;if(d>1&&(d-1)%7===0)talismanStock+=1}
function buyPills(a,family,n){a[family+"Want"]+=n;for(let i=0;i<n;i++){let choices=[family+"Q1",family+"Q2"].filter(k=>stock[k]>0);if(!choices.length){a.blockedStock++;continue}let k=choices.find(k=>a.balance>=s.prices[k]);if(!k){a.blockedCash++;continue}stock[k]--;transfer(a,s.prices[k],"pill");a[family+"Served"]++}}
for(let a of ordered())buyPills(a,"heal",tick(a.healQ1+a.healQ2,d,1));
for(let a of ordered())buyPills(a,"tuvi",demand==="cap_stress"?20:Math.min(20,tick(a.tuviQ1+a.tuviQ2,d,1)));
for(let a of ordered()){
// One hypothetical gear target for each actor without an existing earned item; not an asserted compatible item.
if(!s.gearOwned.some(x=>x[0]===a.id)&&!a.gearBought){a.gearWant++;if(budget(a)<s.prices.gear)a.optionalCashBlocked++;else if(!gearStock)a.optionalStockBlocked++;else{gearStock--;transfer(a,s.prices.gear,"gear");a.spentToday+=s.prices.gear;a.gearBought++}}
// One hypothetical talisman target for each previously observed buyer who no longer owns one (0016).
if(a.attune>0&&!s.talismanOwned.includes(a.id)&&!a.attuneBought){a.attuneWant++;if(budget(a)<s.prices.attune)a.optionalCashBlocked++;else if(!talismanStock)a.optionalStockBlocked++;else{talismanStock--;transfer(a,s.prices.attune,"attune");a.spentToday+=s.prices.attune;a.attuneBought++}}
// Only observed study purchasers; a conditional repeat study once, not real prerequisites or D16 admission.
if(optional==="conditional_stock"&&a.study>0&&!a.studyBought&&a.balance>=16+s.prices.study){transfer(a,s.prices.study,"study");a.studyBought++}
}
// Formation service sensitivity: replay 120 LT paid service once per seven days by observed payer, to observed provider 0019/0020 alternately, only if cash budget.
if(optional==="conditional_stock"&&(d-1)%7===0){let a=actors.find(x=>x.id==="candidate_0016"),b=actors.find(x=>x.id===((Math.floor((d-1)/7)%2)?"candidate_0020":"candidate_0019"));if(budget(a)>=s.prices.formation){a.balance-=s.prices.formation;a.paid+=s.prices.formation;a.spentToday+=s.prices.formation;let tax=Math.floor(s.prices.formation*.3);treasury+=tax;b.balance+=s.prices.formation-tax;b.received+=s.prices.formation-tax;a.formationTrips++;formationTransfer+=s.prices.formation}}
}
let wallet=sum(actors.map(x=>x.balance));if(wallet+treasury!==totalWallet+s.treasury+issue||Math.min(...actors.map(x=>x.balance),treasury,...Object.values(stock))<0)throw Error("cash or stock mismatch");
return{days,incomeScale,supplyScale,demand,order,optional,treasury,wallet,combined:wallet+treasury,issue,gini:gini(actors.map(x=>x.balance)),unfundedTransfers,stock,gearStock,talismanStock,pillTransfer,gearTransfer,attuneTransfer,studyTransfer,formationTransfer,tuviWant:sum(actors.map(x=>x.tuviWant)),tuviServed:sum(actors.map(x=>x.tuviServed)),healWant:sum(actors.map(x=>x.healWant)),healServed:sum(actors.map(x=>x.healServed)),blockedCash:sum(actors.map(x=>x.blockedCash)),blockedStock:sum(actors.map(x=>x.blockedStock)),gearBought:sum(actors.map(x=>x.gearBought)),attuneBought:sum(actors.map(x=>x.attuneBought)),people:actors.map(x=>({id:x.id,role:x.role,wallet:x.balance,received:x.received,paid:x.paid,tuviWant:x.tuviWant,tuviServed:x.tuviServed,healWant:x.healWant,healServed:x.healServed,blockedCash:x.blockedCash,blockedStock:x.blockedStock,gearBought:x.gearBought,attuneBought:x.attuneBought,optionalCashBlocked:x.optionalCashBlocked,optionalStockBlocked:x.optionalStockBlocked,studyBought:x.studyBought,formationTrips:x.formationTrips}))}
}
const scenarios=[];for(let days of [1,7,30])for(let income of [0,.5,1])for(let supply of [0,.5,1])for(let demand of ["observed_rate","cap_stress"])for(let order of ["id","low_cash"])for(let optional of ["no_restock","conditional_stock"])scenarios.push(sim(days,income,supply,demand,order,optional));
let select=(d,i,su,dem,o,op)=>scenarios.find(x=>x.days===d&&x.incomeScale===i&&x.supplyScale===su&&x.demand===dem&&x.order===o&&x.optional===op);
return{observed,initial:{wallet:totalWallet,treasury:s.treasury,gini:gini(people.map(x=>x.wallet)),tuviCapRemainder:sum(observed.map(x=>x.remainingDailyTuviCap)),stock:s.stock,unallocatedHunt:s.observedUnallocatedHunt},scenarios,comparison:[select(7,1,1,"observed_rate","id","no_restock"),select(7,1,0,"cap_stress","id","no_restock"),select(7,1,.5,"cap_stress","id","no_restock"),select(7,1,1,"cap_stress","id","no_restock"),select(7,0,1,"cap_stress","low_cash","no_restock"),select(7,1,1,"observed_rate","id","conditional_stock"),select(30,1,1,"observed_rate","id","conditional_stock")]}
}
if(require.main===module){const fs=require('node:fs'),p=require('node:path');process.stdout.write(JSON.stringify(run(JSON.parse(fs.readFileSync(p.join(__dirname,'tmb_r1_r3_personal_economy_inputs.json'),'utf8'))),null,2)+'\n')}module.exports=run;
