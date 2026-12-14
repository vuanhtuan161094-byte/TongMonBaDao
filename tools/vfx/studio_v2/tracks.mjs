// Studio V2 source candidates only. A timeline cannot issue a receipt or an approval.
export const schema = 'tmb.studio.tracks.v2'
export const anchors = ['foot','weapon_grip','weapon_tip','body_center','target_chest','target_foot','main_hand']
const number = (x,l,h) => Number.isFinite(x) && x>=l && x<=h
const named = x => typeof x==='string' && x.trim() && x.length<=200
function require(ok,reason){ if(!ok) throw Error(reason) }

export function validate(p){
  require(p.schema===schema && p.pve==='HOLD' && p.owner==='PENDING' && named(p.skill),'Candidate schema')
  require(Array.isArray(p.sources) && p.sources.length && p.sources.length<=32,'Sources')
  if(p.markers!==undefined) require(Array.isArray(p.markers)&&p.markers.length<=128&&p.markers.every(m=>named(m.name)&&number(m.at,0,120)),'Markers')
  const ids = new Map()
  for(const a of p.sources){
    require(named(a.name) && named(a.origin) && /^[a-f0-9]{64}$/.test(a.sha) && !ids.has(a.sha),'Provenance / SHA')
    require(['sprite','mask','flow'].includes(a.role),'Role')
    for(const v of [a.cols,a.rows,a.count]) require(Number.isInteger(v)&&number(v,1,65536),'Grid')
    require(a.count<=a.cols*a.rows,'Frame count')
    ids.set(a.sha,a)
  }
  require(Array.isArray(p.tracks) && p.tracks.length && p.tracks.length<=128,'Tracks')
  for(const t of p.tracks){
    const src=ids.get(t.source)
    require(src && named(t.name) && typeof t.visible==='boolean' && named(t.trigger),'Layer')
    require(anchors.includes(t.anchor) && ['ADD','MIX','MULTIPLY'].includes(t.blend) && ['once','loop','hold'].includes(t.mode),'Mode')
    require(Array.isArray(t.frames) && t.frames.length && t.frames.every(f=>Number.isInteger(f)&&number(f,0,src.count-1)),'Cel')
    require(number(t.start,0,120) && number(t.end,0,120) && t.end>t.start && number(t.fps,.01,240),'Clock')
    for(const k of ['x','y','depth','angle']) require(number(t[k],-4096,4096),k)
    require(number(t.w,1,4096) && number(t.velocity,.01,16) && number(t.px,0,1)&&number(t.py,0,1),'Transform')
    require(['linear','in','out','smooth'].includes(t.ease),'Easing')
    require(Array.isArray(t.keys) && t.keys.length>=2 && t.keys.length<=64,'Keys')
    let last=-1
    for(const k of t.keys){
      require(Array.isArray(k)&& k.length===4 && number(k[0],0,1)&&k[0]>last&&number(k[1],0,16)&&number(k[2],-3600,3600)&&number(k[3],0,1),'[time, scale, rotation, opacity]')
      last=k[0]
    }
    require(t.keys[0][0]===0 && last===1,'Normalized keys')
  }
  return p
}

export function fromPilot(p,a){
  let clock=0
  const tracks=p.phases.map(q=>{
    const start=clock
    clock+=q.frames.length/q.fps
    return {name:q.id,trigger:'clock',source:a.sha,start,end:clock,frames:q.frames.slice(),fps:q.fps,
      w:q.width,anchor:q.anchor,depth:q.layer==='FRONT'?1:-1,visible:true,blend:'MIX',mode:'once',
      x:0,y:0,angle:0,px:.5,py:.5,velocity:1,ease:'linear',keys:[[0,1,0,1],[1,1,0,1]]}
  })
  return validate({schema,skill:p.skill_id,sources:[a],tracks,owner:'PENDING',pve:'HOLD'})
}

export function sample(p,clock,events=[]){
  const list=[]
  for(const t of p.tracks){
    if(!t.visible) continue
    const cues=t.trigger==='clock'?[{at:0}]:events.filter(e=>e.skill_id===p.skill &&
      (e.visual_phase===t.trigger||e.event_type===t.trigger))
    for(const cue of cues){
      const age=clock-(cue.at+t.start), span=t.end-t.start
      if(age<0 || age>=span) continue
      const index=Math.floor(age*t.fps*t.velocity+1e-8)
      if(index>=t.frames.length && t.mode==='once') continue
      const frame=t.frames[t.mode==='loop'?index%t.frames.length:Math.min(index,t.frames.length-1)]
      const u=age/span, j=t.keys.findIndex((k,i)=>i>0&&k[0]>=u)
      const a=t.keys[j-1], b=t.keys[j], x=(u-a[0])/(b[0]-a[0])
      const f={linear:x,in:x*x,out:x*(2-x),smooth:x*x*(3-2*x)}[t.ease]
      const mix=i=>a[i]+(b[i]-a[i])*f
      list.push({t,frame,cue,scale:mix(1),rotation:t.angle+mix(2),alpha:mix(3)})
    }
  }
  return list.sort((a,b)=>a.t.depth-b.t.depth)
}

export async function source(bytes,name,role,cols,rows,count,origin){
  const sha=Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',bytes)),v=>v.toString(16).padStart(2,'0')).join('')
  return {sha,name,role,cols,rows,count,origin}
}

export function checkImage(a,img){
  require(img.width%a.cols===0 && img.height%a.rows===0,'Grid / pixels')
  const canvas=document.createElement('canvas')
  canvas.width=img.width; canvas.height=img.height
  const c=canvas.getContext('2d',{willReadFrequently:true})
  c.drawImage(img,0,0)
  const w=img.width/a.cols,h=img.height/a.rows
  for(let i=0;i<a.count;i++){
    const rgba=c.getImageData(i%a.cols*w,Math.floor(i/a.cols)*h,w,h).data
    let min=255,max=0,lo=255,hi=0
    for(let j=3;j<rgba.length;j+=4){
      min=Math.min(min,rgba[j]);max=Math.max(max,rgba[j])
      lo=Math.min(lo,rgba[j-3]);hi=Math.max(hi,rgba[j-3])
    }
    require(max>0 && (a.role==='sprite'?min<255:(max>min||hi>lo)),a.name+' · alpha / signal · '+i)
  }
}
