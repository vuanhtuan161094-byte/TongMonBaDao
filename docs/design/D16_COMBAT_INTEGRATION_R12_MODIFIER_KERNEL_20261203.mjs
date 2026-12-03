// R4 offline conditional equipment event primitive, not game code.
export const CONDITIONS={
  "always": [],
  "eligible direct skill critical hit": [
    "owned",
    "directSkill",
    "critical"
  ],
  "target defense-down": [
    "targetDefenseDown"
  ],
  "target DEF >= attacker ATK or shield active": [
    "targetHardOrShield"
  ],
  "self HP <= 35%": [
    "selfLow35"
  ],
  "owned wind or mobility skill": [
    "owned",
    "windOrMobility"
  ],
  "within 3s of actual owned mobility skill displacement": [
    "owned",
    "recentDisplacement"
  ],
  "basic hit": [
    "basic",
    "hit"
  ],
  "elite or boss": [
    "eliteBoss"
  ],
  "elite or boss encounter": [
    "eliteBoss"
  ],
  "direct skill vs elite or boss": [
    "directSkill",
    "eliteBoss"
  ],
  "direct hit": [
    "direct",
    "hit"
  ],
  "direct premitigation packet >= 20% target max_hp": [
    "direct",
    "largePacket"
  ],
  "incoming resistible control": [
    "incoming",
    "resistible",
    "control"
  ],
  "incoming control or seal, only matching allowed tier": [
    "incoming",
    "controlOrSeal",
    "tierAllowed"
  ],
  "owned shield targets ally": [
    "owned",
    "shield",
    "ally"
  ],
  "owned group shield skill": [
    "owned",
    "shield",
    "group"
  ],
  "owned defensive sword skill": [
    "owned",
    "sword",
    "defensive"
  ],
  "owned counter sword action": [
    "owned",
    "sword",
    "counter"
  ],
  "owned guard/counter sword action": [
    "owned",
    "sword",
    "guardOrCounter"
  ],
  "target HP <=35%": [
    "targetLow35"
  ],
  "owned eligible recovery except lifesteal": [
    "owned",
    "recovery",
    "notLifesteal"
  ],
  "ally HP <=35%": [
    "ally",
    "targetLow35"
  ],
  "owned group support skill": [
    "owned",
    "group",
    "support"
  ],
  "five-element skill": [
    "fiveElement",
    "skill"
  ],
  "owned actual synergy": [
    "owned",
    "synergy"
  ],
  "owned skill actual counter matchup": [
    "owned",
    "skill",
    "counterMatchup"
  ],
  "water/ice": [
    "waterIce"
  ],
  "owned eligible slow/chill": [
    "owned",
    "slowChill",
    "tierAllowed"
  ],
  "water/ice vs chilled target": [
    "waterIce",
    "targetChilled"
  ],
  "lightning skill": [
    "lightning",
    "skill"
  ],
  "direct lightning skill": [
    "directSkill",
    "lightning"
  ],
  "eligible own DoT duration; no extra payout without genuine ticks": [
    "owned",
    "dotApply",
    "tierAllowed"
  ],
  "target has own active DoT": [
    "targetOwnDot"
  ],
  "owned eligible debuff": [
    "owned",
    "debuff",
    "tierAllowed"
  ],
  "target has own debuff": [
    "targetOwnDebuff"
  ],
  "matching element, each of ten keys": [
    "matchingElement"
  ],
  "elemental skill": [
    "elemental",
    "skill"
  ],
  "elemental skill with actual unfavorable matchup": [
    "elemental",
    "skill",
    "unfavorable"
  ],
  "direct skill": [
    "directSkill"
  ],
  "basic": [
    "basic"
  ],
  "matching owned weapon skill": [
    "owned",
    "weaponMatch",
    "skill"
  ],
  "matching authored element": [
    "matchingElement"
  ],
  "direct owned weapon skill vs target HP<=35%": [
    "directSkill",
    "owned",
    "weaponMatch",
    "targetLow35"
  ],
  "owned weapon skill vs elite/boss": [
    "owned",
    "weaponMatch",
    "skill",
    "eliteBoss"
  ],
  "incoming control reduction": [
    "incoming",
    "control"
  ],
  "owned cleanse magnitude not tier": [
    "owned",
    "cleanse"
  ],
  "owned cast skill": [
    "owned",
    "cast"
  ],
  "fire": [
    "fire"
  ],
  "ice": [
    "ice"
  ],
  "incoming boss debuff": [
    "incoming",
    "bossSource",
    "debuff"
  ],
  "incoming seal of eligible tier reduction": [
    "incoming",
    "seal",
    "tierAllowed"
  ],
  "owned cast skill vs elite": [
    "owned",
    "cast",
    "elite"
  ],
  "owned guard shield": [
    "owned",
    "guard",
    "shield"
  ],
  "actual healing": [
    "effectiveHeal"
  ],
  "metal": [
    "metal"
  ],
  "earth": [
    "earth"
  ],
  "self HP<=35%": [
    "selfLow35"
  ],
  "owned guard skill": [
    "owned",
    "guard"
  ],
  "wind skill": [
    "wind",
    "skill"
  ],
  "actual mobility skill": [
    "mobility",
    "displaced"
  ],
  "wind": [
    "wind"
  ],
  "lightning": [
    "lightning"
  ],
  "incoming slow reduction": [
    "incoming",
    "slowChill"
  ],
  "owned mobility skill": [
    "owned",
    "mobility"
  ],
  "after actual displacement 3s": [
    "recentDisplacement"
  ],
  "owned wind skill vs chilled target": [
    "owned",
    "wind",
    "skill",
    "targetChilled"
  ],
  "owned counter skill": [
    "owned",
    "counter",
    "skill"
  ],
  "owned shield skill": [
    "owned",
    "shield",
    "skill"
  ],
  "owned counter skill vs elite": [
    "owned",
    "counter",
    "skill",
    "elite"
  ],
  "direct hit while guarding": [
    "direct",
    "hit",
    "guarding"
  ],
  "owned guard at HP<=35%": [
    "owned",
    "guard",
    "selfLow35"
  ],
  "owned healing": [
    "owned",
    "effectiveHeal"
  ],
  "owned shield": [
    "owned",
    "shield"
  ],
  "owned hand skill": [
    "owned",
    "handSkill"
  ],
  "basic vs elite": [
    "basic",
    "elite"
  ],
  "ally HP<=35%": [
    "ally",
    "targetLow35"
  ],
  "water": [
    "water"
  ],
  "nether": [
    "nether"
  ],
  "self HP<=20%": [
    "selfLow20"
  ],
  "elite/boss direct hit": [
    "eliteBoss",
    "direct",
    "hit"
  ],
  "owned mobility": [
    "owned",
    "mobility"
  ],
  "after actual owned displacement 3s": [
    "owned",
    "recentDisplacement"
  ],
  "incoming slow": [
    "incoming",
    "slowChill"
  ],
  "direct hit after actual mobility skill 3s": [
    "direct",
    "hit",
    "recentDisplacement"
  ],
  "wood": [
    "wood"
  ],
  "yang": [
    "yang"
  ],
  "owned real synergy": [
    "owned",
    "synergy"
  ],
  "owned real counter matchup": [
    "owned",
    "counterMatchup"
  ],
  "owned DoT": [
    "owned",
    "dot"
  ],
  "owned debuff": [
    "owned",
    "debuff"
  ],
  "target HP<=35%": [
    "targetLow35"
  ],
  "owned tagged skill": [
    "owned",
    "tagMatch",
    "skill"
  ],
  "owned DoT vs elite": [
    "owned",
    "dot",
    "elite"
  ],
  "owned debuff vs elite": [
    "owned",
    "debuff",
    "elite"
  ],
  "one actual crop-cycle check": [
    "cropCycle"
  ],
  "forging": [
    "job:forging"
  ],
  "forging eligible complex active stage": [
    "job:forging",
    "complexStage"
  ],
  "one eligible forging job": [
    "job:forging",
    "eligibleJob"
  ],
  "alchemy": [
    "job:alchemy"
  ],
  "alchemy eligible complex active stage": [
    "job:alchemy",
    "complexStage"
  ],
  "one eligible alchemy job": [
    "job:alchemy",
    "eligibleJob"
  ],
  "herbalism": [
    "job:herbalism"
  ],
  "herbalism eligible complex active stage": [
    "job:herbalism",
    "complexStage"
  ],
  "one eligible herbalism job": [
    "job:herbalism",
    "eligibleJob"
  ],
  "mining": [
    "job:mining"
  ],
  "mining eligible complex active stage": [
    "job:mining",
    "complexStage"
  ],
  "one eligible mining job": [
    "job:mining",
    "eligibleJob"
  ],
  "talisman": [
    "job:talisman"
  ],
  "talisman eligible complex active stage": [
    "job:talisman",
    "complexStage"
  ],
  "one eligible talisman job": [
    "job:talisman",
    "eligibleJob"
  ],
  "formation": [
    "job:formation"
  ],
  "formation eligible complex active stage": [
    "job:formation",
    "complexStage"
  ],
  "one eligible formation job": [
    "job:formation",
    "eligibleJob"
  ]
};
export function conditionMatches(condition,event){
 const terms=CONDITIONS[condition];if(!terms)return false;
 return terms.every(k=>k.startsWith("job:")?event.kind==="profession"&&event.job===k.slice(4):event.flags?.[k]===true);
}
const generation=r=>r<=10?"human":r<=20?"immortal":"divine";
export function equipmentModifiers(catalogue,loadout,event){
 if(!event.valid||!event.settled||!event.root)return [];
 let slots=new Set(),pieces=[];
 for(let p of loadout){if(!p.owned||!p.equipped||!p.instanceId||slots.has(p.slot)||p.realm>p.ownerRealm)continue;slots.add(p.slot);pieces.push(p)}
 let mods=[];
 for(let set of catalogue.sets){
 if(set.role==="profession"&&event.kind!=="profession"||set.role==="combat"&&event.kind==="profession")continue;
 for(let gen of ["human","immortal","divine"]){
 const members=pieces.filter(p=>p.setId===set.id&&generation(p.realm)===gen&&p.realm>=set.minimum_realm&&p.realm<=set.maximum_realm&&set.pieces.some(x=>x.slot===p.slot));
 for(let t of set.threshold_routes){
 if(members.length<t.threshold||!conditionMatches(t.condition,event))continue;
 // Weakest of the participating strongest N same-generation valid pieces.
 const floor=members.map(p=>p.realm).sort((a,b)=>b-a)[t.threshold-1],scale=set.generation_scale[gen]*(1+.01*((floor-1)%10));
 mods.push({...t,value:t.value*scale,source:set.id,generation:gen});
 }
 }
 }
 for(let p of pieces)for(let roll of p.affixes||[]){
 const a=catalogue.affixes.find(x=>x.id===roll.id);
 if(!a||a.slot!==p.slot||p.grade<a.minimum_grade||roll.magnitude<a.min_magnitude||roll.magnitude>a.max_magnitude||!conditionMatches(a.condition,{...event,flags:{...event.flags,matchingElement:typeof roll.element==='string'&&(roll.element===event.element||event.elements?.includes(roll.element)===true),tagMatch:typeof roll.tag==='string'&&event.tags?.includes(roll.tag)===true}}))continue;
 if(a.model_route==="NON_COMBAT"&&event.kind!=="profession"||a.model_route!=="NON_COMBAT"&&event.kind==="profession")continue;
 mods.push({...a,value:roll.magnitude*a.sign,source:a.id});
 }
 return mods
}
export function applyChannelModifiers(base,mods){
 const out={...base};let adds={},rem={};
 for(let m of mods){
 if(!Object.hasOwn(base,m.channel))continue;
 if(m.unit==="remaining_damage_fraction")rem[m.channel]=(rem[m.channel]??1)*(1-m.value);
 else{let o=adds[m.channel]??={percent_add:0,percentage_points:0};o[m.unit]=(o[m.unit]||0)+m.value}
 }
 for(let [k,a] of Object.entries(adds))out[k]=base[k]*(1+a.percent_add)+a.percentage_points;
 // Stored source value is interpreted as reduction magnitude; compose remaining fractions.
 for(let [k,v] of Object.entries(rem))out[k]=1-(1-(out[k]??0))*v;
 return out
}
