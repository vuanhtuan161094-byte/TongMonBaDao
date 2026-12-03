// Standalone offline design test; baseline summon-only model retained by Git SHA 918db4ab256c809242b63cb1d93a8b75d6d8eda2.
import {makeR10} from './D16_COMBAT_INTEGRATION_R10_EVENT_MODEL_20261203.mjs';
function verify(old,next){
 const near=(a,b)=>Math.abs(a-b)<=1e-8*Math.max(1,Math.abs(b)),G=(r,f)=>1.65**(r-1)*1.03**(f-1),errors=[],anchors=[],make=(m,r,f,br,bf,p=0,flat={})=>m.makeActor({id:"core-test",team:"A",realm:r,floor:f,bodyRealm:br,bodyFloor:bf,potential:p,flat});
 const known=[[1,1,1,1,0,190,23,19],[1,10,1,10,0,247.91,30.01,24.79],[2,1,1,1,0,255,36,26.80],[5,1,5,1,0,1408.28,170.48,140.83],[5,10,5,10,0,1837.49,222.43,183.75],[10,10,10,10,0,22472.12,2720.31,2247.21],[11,1,11,1,0,28417.97,3440.07,2841.80],[20,10,20,10,0,3361116.48,406872,336111.65],[21,1,21,1,0,4250426.25,514525.28,425042.63],[30,10,30,10,0,502716344.62,60855136.45,50271634.46],[5,1,1,1,0,831.20,151.24,95.94],[1,1,5,1,0,767.08,42.24,63.88],[5,1,5,1,1000,2112.42,255.71,211.24]];
 for(const [r,f,br,bf,p,h,a,d] of known){let x=make(next,r,f,br,bf,p);let vals=[x.maxhp,x.atk,x.def];let ok=vals.every((v,i)=>Math.abs(v-[h,a,d][i])<=.02);anchors.push({tuvi:[r,f],body:[br,bf],potential:p,expected:[h,a,d],actual:vals.map(v=>+v.toFixed(2)),ok});if(!ok)errors.push("anchor:"+[r,f,br,bf,p])}
 let cases=0,same=0;for(let i=0;i<300;i++)for(let j=0;j<300;j++){let r=1+Math.floor(i/10),f=1+i%10,br=1+Math.floor(j/10),bf=1+j%10,p=1000,x=make(next,r,f,br,bf,p,{max_hp:100,attack:100,defense:100}),g=G(r,f),b=G(br,bf);if(!near(x.maxhp,(100*g+90*b)*1.5+100)||!near(x.atk,(20*g+3*b)*1.5+100)||!near(x.def,(12*g+7*b)*1.5+100))errors.push("grid:"+i+":"+j);cases++;if(i===j){let y=make(old,r,f,br,bf,p,{max_hp:100,attack:100,defense:100});if(!near(x.maxhp,y.maxhp)||!near(x.atk,y.atk)||!near(x.def,y.def))errors.push("same:"+i);same++}}
 return {cases,same,anchors,errors};
}
const next=makeR10({sets:[],affixes:[]},[]);
// Mathematical baseline for synchronized Realm+Body formula, no gear percent/root bonuses.
const old={makeActor:({realm,floor,potential,flat})=>{let g=1.65**(realm-1)*1.03**(floor-1)*(1+.0005*potential);return {maxhp:190*g+(flat.max_hp||0),atk:23*g+(flat.attack||0),def:19*g+(flat.defense||0)}}};
const out=verify(old,next);if(out.errors.length)throw Error(JSON.stringify(out.errors));console.log(JSON.stringify(out));
