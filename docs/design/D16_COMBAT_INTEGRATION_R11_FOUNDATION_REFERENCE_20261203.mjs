// Offline design only. Apply to authorized natural sources, never fixed grants. Caller owns one-event dedup, recruitment and eligibility.
export function foundation(values={}){
 const v=k=>Math.max(0,Number(values[k]??0));
 return {tuvi_natural_add:.0025*v("aptitude"),body_natural_add:.002*v("constitution"),mastery_natural_add:.0015*v("insight"),core_factor:1+.0005*v("potential"),mind_resistance:Math.min(.5,.001*v("mind_nature")),mind_cultivate_bonus:Math.min(.25,.0005*v("mind_nature")),luck_points:v("fortune"),social_points:v("charisma")};
}
export function statusChance(base,hit,resist,guaranteed=false){return guaranteed?1:Math.min(1,Math.max(0,base+hit-resist))}
export function naturalTuvi(base,values,action,other=0){let f=foundation(values);return base*(1+f.tuvi_natural_add+other)*(action==="CULTIVATE"?2*(1+f.mind_cultivate_bonus):1)}
export function naturalBody(base,values,eligible,other=0){return eligible?base*(1+foundation(values).body_natural_add+other):0}
export function naturalMastery(base,values,eligible,other=0){return eligible?base*(1+foundation(values).mastery_natural_add+other):0}
export function meaningfulLuck(roll,values,difficulty){let score=roll+foundation(values).luck_points-difficulty;return {score,tier:score>=9900?"grand":score>=9500?"very_rare":score>=8500?"rare":score>=6000?"good":"ordinary"}}
export function socialScore(roll,values,resistance){return roll+foundation(values).social_points-resistance}
