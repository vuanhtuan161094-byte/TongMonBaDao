// Offline design submodel; run node D16_COMBAT_INTEGRATION_R10_DAILY_CASH_COMPONENT_REPLAY_20261203.mjs in docs/design
import fs from 'node:fs';
const names=["D16_COMBAT_INTEGRATION_R9_REUSE_CONTINUOUS_BUDGET_90_20261203.json","D16_COMBAT_INTEGRATION_R9_ORDER_SOURCE_RECONCILIATION_90_20261203.json","D16_COMBAT_INTEGRATION_R9_COMPONENT_ROUTE_COST_SENSITIVITY_90_20261203.json","D16_COMBAT_INTEGRATION_R9_CONTINUOUS_PROGRESSION_90_20261203.json","D16_COMBAT_INTEGRATION_R8_TASK_WAGE_BUDGET_90_20261203.json"];
function replay([budget,orders,components,capital,wages]){
 const ix=v=>new Map(v.rows.map(r=>[r.scenario+":"+r.realm,r])),oi=ix(orders),ci=ix(components),ki=ix(capital),wi=ix(wages),rows=[],tracks=[],daily={},cents=v=>Math.round(v*100),lt=v=>v/100;
 for(const mode of ["normal","pilot"])for(const scenario of ["ordinary","optimized","invested"]){
 let cash=0,day=0,next=60,receipts=0,spent=0,f=0,h=0,t=0,boughtF=0,boughtT=0,usedH=0,usedT=0,trace=[],errors=[],wait=0,opTotal=0,feeTotal=0,pcTotal=0,paused=0,prepTotal=0,progTotal=0,marketDays=0;
 const fp=cents(mode==="normal"?4:1200),tp=cents(mode==="normal"?160:40000),name=mode+":"+scenario;
 const debit=v=>{if(!Number.isSafeInteger(v)||v<0||cash<v)throw Error("unfunded debit");cash-=v;spent+=v};
 for(const b of budget.rows.filter(r=>r.scenario===scenario).sort((a,b)=>a.realm-b.realm)){
 const key=scenario+":"+b.realm,o=oi.get(key),c=ci.get(key),k=ki.get(key),w=wi.get(key);if(!o||!c||!k||!w)throw Error("missing row");
 const sd=day,sc=cash,sr=receipts,ss=spent,need=b.prep_days+b.progress_days,investment=cents(b.oneoff_lt),dailyCost=Math.ceil(cents(b.operating_cost_lt)/Math.max(1,b.charged_operating_days));
 let sf=0,st=0,sw=0,sp=0,so=0,sm=0,done=0,paid=false;
 while(done<need){
 if(day-sd>20000)throw Error("nontermination");
 let begin=cash,earned=0,tick=-1,op=0,bf=0,bt=0,conv=0,ch=0,ct=0,fee=0,prep=0,prog=0;
 if(next<(day+1)*1440){if(next<day*1440)throw Error("clock");tick=next;next+=1500;receipts++;earned=99800;cash+=earned}
 if(cash>=dailyCost){debit(dailyCost);op=dailyCost;opTotal+=op;so+=op;
 let quota=20;
 if(st<c.board_purchase_units&&cash>=tp){debit(tp);bt=1;t++;st++;boughtT++;quota--}
 bf=Math.min(c.fragment_purchase_units-sf,quota,Math.floor(cash/fp),20);
 if(bf>0){debit(bf*fp);f+=bf;sf+=bf;boughtF+=bf}
 conv=Math.floor(f/100);f-=100*conv;h+=conv;
 let pc=bf*fp+bt*tp;pcTotal+=pc;sm+=pc;if(bf+bt>0)marketDays++;
 if(!paid&&h>=c.heart_units&&t>=c.board_purchase_units&&cash>=investment){debit(investment);fee=investment;feeTotal+=fee;ch=c.heart_units;ct=c.board_purchase_units;h-=ch;t-=ct;usedH+=ch;usedT+=ct;paid=true}
 if(paid){if(done<b.prep_days){prep=1;prepTotal++}else{prog=1;progTotal++}done++}
 }else{sp++;paused++}
 if(!prep&&!prog){sw++;wait++}
 if(begin+earned-op-bf*fp-bt*tp-fee!==cash||cash<0||bf+bt>20||bt>1||f<0||h<0||t<0)errors.push(name+":"+day);
 trace.push([day,tick,begin,earned,op,bf,bt,conv,ch,ct,fee,prep,prog,cash]);day++;
 }
 const materialOrders=o.materialOrders.map(m=>{let s=m.site_reference;return {id:m.id,qty:m.qty,source:m.source_kind||"existing_paid_market_or_fragment_conversion",worker_minutes_reference:s?.worker_minutes&&s.demand?Math.ceil(m.qty*s.worker_minutes/s.demand):null,expected_directed_kills_reference:s?.expected_directed_kills&&s.demand?Math.ceil(m.qty*s.expected_directed_kills/s.demand):null,site_level:s?.facility_level??null,receipt:"NOT_SETTLED_IN_GAME"}});
 const persons=o.persons.map(p=>{let quoted=p.steps.filter(s=>s.study),sum=k=>quoted.reduce((n,s)=>n+(s.study[k]||0),0);return {school:p.school,steps:p.steps.length,unquoted_steps:p.steps.length-quoted.length,study_minutes:sum("active_minutes"),stones:sum("spirit_stones"),contribution:sum("contribution"),practice_requirement_sum:p.steps.reduce((n,s)=>n+(s.required_distinct_receipts||0),0),paid_minutes_at_15_lt_per_hour:sum("spirit_stones")*4,eligibility:"UNVERIFIED"}});
 rows.push({mode,scenario,realm:b.realm,start_day:sd,end_day:day,stage_days:day-sd,wait_days:sw,unfunded_operating_pause_days:sp,prep_days:b.prep_days,progress_days:b.progress_days,reference_completions:receipts-sr,opening_cash_lt:lt(sc),closing_cash_lt:lt(cash),operating_cost_lt:lt(so),component_cost_lt:lt(sm),investment_lt:b.oneoff_lt,conservation_error_lt:lt(sc+(receipts-sr)*99800-(spent-ss)-cash),capital_job_minutes:k.incremental_capital_jobs.reduce((n,j)=>n+j.minutes,0),gear_job_minutes:b.gear_orders.reduce((n,j)=>n+j.minutes,0),support_daily_minutes_reference:w.active_support_minutes,persons,materialOrders,retained_facilities:b.retained_facility_levels,gear_kit:b.kit_policy,ownership:"NOT_PROVEN"});
 }
 if(cash!==receipts*99800-spent||f!==boughtF-usedH*100||h!==0||t!==0||boughtT!==usedT)errors.push("track_conservation");
 tracks.push({mode,scenario,elapsed_days:day,wait_days:wait,prep_days:prepTotal,progress_days:progTotal,operating_pause_days:paused,reference_completions:receipts,component_purchase_days:marketDays,component_cost_lt:lt(pcTotal),operating_cost_lt:lt(opTotal),investment_lt:lt(feeTotal),closing_cash_lt:lt(cash),conservation_errors:errors.length,errors,owned_proven:0});
 daily[name]=trace;
 }
 return {rows,tracks,daily};
}
const out=replay(names.map(n=>JSON.parse(fs.readFileSync(new URL(n,import.meta.url),'utf8'))));
if(out.rows.length!==180||out.rows.some(r=>r.conservation_error_lt!==0)||out.tracks.some(t=>t.conservation_errors))throw Error('ledger validation failed');
console.log(JSON.stringify(out));
