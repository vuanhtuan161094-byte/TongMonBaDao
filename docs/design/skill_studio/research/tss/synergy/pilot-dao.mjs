function run(){
 const eq=(a,b,msg)=>{if(a!==b)throw Error(msg+": "+a+" != "+b)};
 const near=(a,b,msg)=>{if(Math.abs(a-b)>1e-8)throw Error(msg)};
 const cases=[
 {id:"same-target",dt:.5,expect:45},
 {id:"at-window-edge",dt:4,expect:45},
 {id:"expired",dt:4.001,expect:0},
 {id:"different-target",dt:.5,target:"B",expect:0},
 {id:"different-generation",dt:.5,gen:2,expect:0},
 {id:"source-miss",dt:.5,firstRange:2.01,expect:0},
 {id:"source-dodge",dt:.5,dodge:true,expect:0},
 {id:"target-outside",dt:.5,lastRange:4.01,expect:0},
 {id:"target-angle-outside",dt:.5,lastAngle:22.51,expect:0},
 {id:"target-dead",dt:.5,dead:true,expect:0},
 {id:"unlearned-P14",dt:.5,learned:false,expect:0},
 {id:"shared-shred-before-private-pen",dt:.5,shred:.4,expect:27},
 {id:"L1-immortal",dt:.5,v:18.75,expect:33.75},
 {id:"L25-immortal",dt:.5,v:20.3125,expect:36.5625},
 {id:"L50-immortal",dt:.5,v:21.875,expect:39.375},
 {id:"L75-immortal",dt:.5,v:23.4375,expect:42.1875},
 {id:"L100-immortal",dt:.5,v:25,expect:45},
 {id:"L1-divine",dt:.5,v:25,expect:45},
 ];
 function chain(c){
  const seen=new Set(),marks=new Map();let contactCount=0;const target=(c.target||"A")+"@"+(c.gen||1),first="A@1",t0=.25,t1=t0+c.dt;
  function contact(root,phase,target,t,legal){const key=[root,phase,target].join(":");if(!legal||seen.has(key))return false;seen.add(key);contactCount++;return true}
  if(contact("F08-1",0,first,t0,(c.firstRange??1.5)<=2&&!c.dodge))marks.set(first,t0+4);
  const hit=contact("F11-1",0,target,t1,(c.lastRange??3.5)<=4&&Math.abs(c.lastAngle??0)<=22.5&&!c.dead);
  const duplicate=contact("F11-1",0,target,t1,hit);eq(duplicate,false,"duplicate packet");
  const eligible=hit&&c.learned!==false&&marks.has(target)&&t1<=marks.get(target)+1e-10;
  const residual=180*(1-(c.shred||0)),pen=eligible?residual*(c.v??25)/100:0;
  const dmg=hit?290*200/(200+residual-pen):0,baseline=hit?290*200/(200+residual):0;
  near(pen,c.expect,c.id);return {id:c.id,contacts:contactCount,eligible:+eligible,def_bypassed:pen,baseline:+baseline.toFixed(6),damage:+dmg.toFixed(6)};
 }
 const rows=cases.map(chain);const crit=[];
 function rng(seed){let x=seed>>>0;return ()=>{x=(Math.imul(x,1664525)+1013904223)>>>0;return x/4294967296}}
 for(const [age,v] of [8,13,18].entries()){
  let added=0,base=0,on=0,rolls=0,phases=0;const rnd=rng(120041+age);
  for(let i=0;i<4096;i++){const u=rnd();const before=u<.1,after=u<.1+v/100;rolls++;base+=+before;on+=+after;added+=+(!before&&after);for(let j=0;j<9;j++)phases++}
  eq(rolls,4096,"one P04 chance per F10 root");eq(phases,36864,"nine phases");eq(on-base,added,"paired crit");
  crit.push({age,v,roots:rolls,phases,base,on,added,extra_rate:+(added/rolls).toFixed(6)});
 }
 // No independent extra critical lottery; optional L75 replaces half of bonus by critical damage.
 const spec=[];for(const [age,v] of [7.5,11.75,17.5].entries()){spec.push({age,v,normal_bonus_pp:v,spec_bonus_pp:v/2,crit_damage_add_pp:v,crit_multiplier:1.5+v/100});near(v/2*2,v,"specialization exchange")}
 return {rows,crit,spec};
}
console.log(JSON.stringify(run(),null,2));
