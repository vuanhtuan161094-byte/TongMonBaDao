// Isolated technical renderer probe; not an editor, master or runtime actor.
import fs from 'node:fs/promises';
import path from 'node:path';
import http from 'node:http';
import crypto from 'node:crypto';
import {chromium} from 'playwright';
const [modelsArg,outArg,mode='baseline'] = process.argv.slice(2);
if(!['baseline','lookdev','reconstruction','modular'].includes(mode))throw Error('unknown probe mode');
const models=path.resolve(modelsArg), out=path.resolve(outArg), deps=path.resolve('node_modules');
await fs.mkdir(out,{recursive:true});
const candidates=mode==='modular' ? [{id:'MMR01_assembled',file:'MMR01_assembled.glb',sha256:JSON.parse(await fs.readFile(path.join(models,'modular_receipt.json'),'utf8')).assembled_sha256,bytes:(await fs.stat(path.join(models,'MMR01_assembled.glb'))).size}] : mode==='reconstruction' ? JSON.parse(await fs.readFile(path.join(models,'reconstruction_receipt.json'),'utf8')).variants.map(v=>({id:v.id,file:v.id+'.glb',sha256:v.sha256,bytes:v.bytes,expected:{meshes:1,materials:1,textures:3,skins:0,animations:0},triangles:19122})) : mode==='lookdev' ? [
  {id:'male_static_costume',file:'male_costume.glb',sha256:'e25dde86b8f9f0821a8f4122c3f0e2b20610e2b8bc894856a96dc0d49ecc5ea4',bytes:1637924,expected:{meshes:1,materials:1,textures:3,skins:0,animations:0},triangles:19122},
  {id:'ancient_warrior',file:'ancient_warrior.glb',bytes:2249308,expected:{meshes:1,materials:1,textures:3,skins:0,animations:0},triangles:19664,provenance:'https://mint.gg/free-3d-models/ancient-chinese-warrior',role:'static AI-generated armor material control, not artist master'}
] : [
  {id:'male_technical',file:'male_base.vrm',blob:'46e8c583ce5df3b8ee167141b59ba3ad583a2687',bytes:18481892},
  {id:'male_static_costume',file:'male_costume.glb',sha256:'e25dde86b8f9f0821a8f4122c3f0e2b20610e2b8bc894856a96dc0d49ecc5ea4',bytes:1637924}
];
for(const c of candidates){
  const b=await fs.readFile(path.join(models,c.file));
  if(b.length!==c.bytes||b.toString('ascii',0,4)!=='glTF'||b.readUInt32LE(4)!==2||b.readUInt32LE(8)!==b.length)throw Error('Invalid pinned source '+c.id);
  c.source_sha256=crypto.createHash('sha256').update(b).digest('hex');
  if(c.sha256&&c.sha256!==c.source_sha256)throw Error('source SHA mismatch');
  if(c.blob&&crypto.createHash('sha1').update(Buffer.from('blob '+b.length+'\0')).update(b).digest('hex')!==c.blob)throw Error('source Git blob mismatch');
  const j=JSON.parse(b.toString('utf8',20,20+b.readUInt32LE(12)));
  if([...(j.buffers||[]),...(j.images||[])].some(x=>x.uri&&!x.uri.startsWith('data:')))throw Error('external asset URI');
  c.source_counts=Object.fromEntries(['meshes','materials','textures','skins','animations'].map(k=>[k,(j[k]||[]).length]));
  if(c.expected)for(const [k,v] of Object.entries(c.expected))if(c.source_counts[k]!==v)throw Error('publisher count mismatch '+c.id+' '+k);
  if(c.triangles){let t=0;for(const m of j.meshes)for(const p of m.primitives){if((p.mode??4)!==4)throw Error('not triangles');t+=j.accessors[p.indices??p.attributes.POSITION].count/3;}if(t!==c.triangles)throw Error('triangle count mismatch');}
}
const html='<!doctype html><meta charset="utf-8"><style>body{margin:0;background:transparent}canvas{display:block}</style><script type="importmap">{"imports":{"three":"/node_modules/three/build/three.module.js"}}</script><script type="module" src="/probe.js"></script>';
const browserCode="\nimport * as THREE from 'three';\nimport {GLTFLoader} from '/node_modules/three/examples/jsm/loaders/GLTFLoader.js';\nconst r=new THREE.WebGLRenderer({alpha:true,antialias:true,preserveDrawingBuffer:true});\nr.setSize(512,512);r.setPixelRatio(1);r.setClearColor(0,0);r.outputColorSpace=THREE.SRGBColorSpace;r.toneMapping=THREE.ACESFilmicToneMapping;r.toneMappingExposure=1.15;\ndocument.body.appendChild(r.domElement);\nwindow.renderCandidate=async(file,azimuth,elevation,preset='baseline')=>{\n  const gltf=await new GLTFLoader().loadAsync('/models/'+file);\n  const s=new THREE.Scene(), group=new THREE.Group();s.add(group);group.add(gltf.scene);\n  s.updateMatrixWorld(true);\n  const box=new THREE.Box3().setFromObject(gltf.scene,true);\n  const size=box.getSize(new THREE.Vector3()),center=box.getCenter(new THREE.Vector3());\n  if(box.isEmpty()||!Number.isFinite(size.y)||size.y<=0)throw Error('invalid bounds');\n  gltf.scene.position.sub(center);group.scale.setScalar(1/size.y);s.updateMatrixWorld(true);\n  let meshes=0,skinned=0,materials=new Set();\n  gltf.scene.traverse(o=>{if(o.isMesh){meshes++;if(o.isSkinnedMesh)skinned++;for(const m of Array.isArray(o.material)?o.material:[o.material])materials.add(m);}});\n  const sculpt=preset==='sculpted';\n  r.toneMappingExposure=sculpt?0.88:1.15;\n  s.add(new THREE.HemisphereLight(0xe4edf5,0x544e40,sculpt?0.85:2));\n  for(const [xyz,col,power] of (sculpt?[[[2,3,4],0xffebd4,3.2],[[-3,1,2],0xbcd9ff,0.85],[[0,3,-4],0xe0ffff,3.0]]:[[[2,3,4],0xffebd4,3],[[-3,1,2],0xbcd9ff,1.4],[[0,3,-4],0xe0ffff,2.2]])){\n    const l=new THREE.DirectionalLight(col,power);l.position.set(...xyz);s.add(l);\n  }\n  const a=azimuth*Math.PI/180,e=elevation*Math.PI/180,cam=new THREE.OrthographicCamera(-.75,.75,.75,-.75,.01,100);\n  cam.position.set(3*Math.sin(a)*Math.cos(e),3*Math.sin(e),3*Math.cos(a)*Math.cos(e));cam.lookAt(0,0,0);\n  if(sculpt)gltf.scene.traverse(o=>{if(o.isMesh)for(const m of Array.isArray(o.material)?o.material:[o.material]){if(m.isMeshStandardMaterial){m.roughness=Math.max(.68,m.roughness);m.metalness=Math.min(.25,m.metalness);}}});\n  if(['assembled','exploded','hidden','reassembled'].includes(preset)){\n    const left=gltf.scene.getObjectByName('boot_L'),right=gltf.scene.getObjectByName('boot_R'),body=gltf.scene.getObjectByName('body_robe_hair_sword_fused');\n    if(!left||!right||!body)throw Error('missing separate nodes');\n    if(preset==='exploded'||preset==='hidden'){\n      left.position.x+=.35;right.position.x-=.35;left.position.y-=.10;right.position.y-=.10;\n      if(preset==='hidden'){left.visible=false;right.visible=false;}\n    }\n    if(preset==='reassembled'){\n      const lp=left.position.clone(),rp=right.position.clone();\n      left.position.x+=.35;right.position.x-=.35;left.visible=false;right.visible=false;\n      left.position.copy(lp);right.position.copy(rp);left.visible=true;right.visible=true;\n    }\n  }\n  r.render(s,cam);const pixels=new Uint8Array(512*512*4);const gl=r.getContext();gl.readPixels(0,0,512,512,gl.RGBA,gl.UNSIGNED_BYTE,pixels);\n  let foreground=0,transparent=0;for(let i=3;i<pixels.length;i+=4){if(pixels[i]>0)foreground++;else transparent++;}\n  if(!foreground||!transparent||gl.getError()!==gl.NO_ERROR)throw Error('invalid RGBA render');\n  return {png:r.domElement.toDataURL('image/png').split(',')[1],meshes,skinned,materials:materials.size,animations:gltf.animations.length,foreground,transparent,three_revision:THREE.REVISION,renderer:gl.getParameter(gl.RENDERER)};\n};\nwindow.ready=true;\n";

const server=http.createServer(async(req,res)=>{
  try{
    const u=new URL(req.url,'http://localhost'),p=u.pathname;
    if(p==='/'){res.setHeader('Content-Type','text/html');return res.end(html);}
    if(p==='/probe.js'){res.setHeader('Content-Type','text/javascript');return res.end(browserCode);}
    const base=p.startsWith('/node_modules/')?deps:p.startsWith('/models/')?models:null;
    if(!base){res.statusCode=404;return res.end();}
    const rel=decodeURIComponent(p.split('/').slice(2).join('/')), f=path.resolve(base,rel);
    if(!f.startsWith(base+path.sep)){res.statusCode=403;return res.end();}
    res.setHeader('Content-Type',f.endsWith('.js')?'text/javascript':'application/octet-stream');res.end(await fs.readFile(f));
  }catch(err){res.statusCode=404;res.end(String(err));}
});
await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
let browser;
try{
  browser=await chromium.launch({headless:true,args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});
  const page=await browser.newPage({viewport:{width:512,height:512}});
  const errors=[];page.on('pageerror',e=>errors.push(String(e)));
  await page.goto('http://127.0.0.1:'+server.address().port+'/');await page.waitForFunction(()=>window.ready===true);
  for(const c of candidates){
    c.renders=[];
    const views=mode==='modular'?[['assembled',45,31.3,'assembled'],['exploded',45,31.3,'exploded'],['hidden',45,31.3,'hidden'],['reassembled',45,31.3,'reassembled']]:(mode==='lookdev'||mode==='reconstruction')?[['game_baseline',45,31.3,'baseline'],['game_sculpted',45,31.3,'sculpted'],['front_sculpted',0,0,'sculpted']]:[['front',c.id==='male_technical'?180:0,0,'baseline'],['game',c.id==='male_technical'?225:45,31.3,'baseline'],['reverse',c.id==='male_technical'?0:180,0,'baseline']];
    for(const [view,az,e,preset] of views){
      const result=await page.evaluate(([f,a,e,p])=>window.renderCandidate(f,a,e,p),[c.file,az,e,preset]);
      const png=Buffer.from(result.png,'base64');delete result.png;
      const name=c.id+'_'+view+'.png';await fs.writeFile(path.join(out,name),png);
      c.renders.push({...result,view,azimuth:az,elevation:e,preset,file:name,sha256:crypto.createHash('sha256').update(png).digest('hex')});
    }
  }
  if(mode==='modular'){const rr=candidates[0].renders; if(rr[0].sha256!==rr[3].sha256||rr[0].sha256===rr[1].sha256||rr[0].sha256===rr[2].sha256)throw Error('module swap/restore failed');}
  if(errors.length)throw Error(errors.join('\n'));
  await fs.writeFile(path.join(out,'receipt.json'),JSON.stringify({status:'RENDERED_PENDING_VISUAL',scope:mode==='modular'?'independent boot nodes, synthetic interface only; no modular hair or weapon claim':mode==='reconstruction'?'static derived geometry and texture; fused, no modular or rig claim':mode==='lookdev'?'static same-camera lighting/material audition; no modular assembly or rig claim':'technical renderer comparison only; standard glTF fallback, not VRM MToon equivalence; no new character creation',master_approved:false,runtime_activation:false,candidates},null,2));
}finally{await browser?.close();server.close();}
