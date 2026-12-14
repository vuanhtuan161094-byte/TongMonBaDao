import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {fromPilot,sample,validate} from './tracks.mjs'
const read=name=>JSON.parse(readFileSync(new URL(name,import.meta.url)))
const original=read('pilot.json')
const p=fromPilot(original,{sha:'a'.repeat(64),name:'pilot',origin:'materials.json',role:'sprite',cols:4,rows:6,count:24})
assert.deepEqual(original,read('pilot.json'))
assert.deepEqual(p.tracks.flatMap(t=>t.frames),Array.from({length:24},(_,i)=>i))
p.sources[0].count=3
p.sources[0].rows=1
p.tracks=p.tracks.slice(0,2)
for(const t of p.tracks) Object.assign(t,{frames:[0,2,0,1],start:0,end:3,mode:'loop',trigger:'sustain',fps:4})
const events=[.25,.5].map(at=>({at,skill_id:p.skill,visual_phase:'sustain'}))
const run=t=>sample(p,t,events)
assert.equal(run(.2).length,0)
assert.equal(run(.55).length,4)
const before=structuredClone(run(1.9))
run(2.8);run(0)
assert.deepEqual(run(1.9),before)
p.tracks[1].visible=false
assert.equal(run(.6).length,2)
p.tracks[0].mode='hold'
assert.equal(run(2)[0].frame,1)
p.tracks[0].keys=[[0,1,0,0],[1,2,90,1]]
p.tracks[0].ease='in'
assert.equal(run(1.75)[0].alpha,.25)
assert.deepEqual(validate(JSON.parse(JSON.stringify(p))),p)
for(const bad of [{frames:[3]},{fps:NaN},{source:'bad'},{end:0},{mode:'spawn'},{keys:[[0,0,0,0]]}]){
  const q=structuredClone(p)
  Object.assign(q.tracks[0],bad)
  assert.throws(()=>validate(q))
}
console.log('Tracks OK · pilot, overlap, sustain, hold, loop, alpha, replay, round-trip, malformed inputs')
