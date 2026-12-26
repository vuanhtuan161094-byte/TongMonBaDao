// Bounded upstream-capture extension, run from the exact extracted JX3D source.
// Original views are captured BEFORE modifying any upstream source. The
// temporary extraction-only hook uses the same renderer, source geometry,
// scene materials and camera. It is not a new viewer, game or renderer.
import { chromium } from 'playwright'
import { PNG } from 'pngjs'
import { mkdir, readFile, writeFile } from 'node:fs/promises'
import { join, resolve } from 'node:path'
import { createHash } from 'node:crypto'
import { gzipSync } from 'node:zlib'
import { spawn } from 'node:child_process'
const out=resolve(process.argv[2]), phase=process.argv[3]||'original'
const facility=phase==='academy'?process.env.TMB_DIRECT_FACILITY||'':''
if(facility&&!/^(alchemy_hall|forge|cultivation|spirit_field|linh_forest|mine|warehouse|formation_study)$/.test(facility))throw Error('Invalid facility '+facility)
await mkdir(out,{recursive:true})
const sha=b=>createHash('sha256').update(b).digest('hex')
const pin='3882274d58905ed8f01ed8d6dd57eb2c1db53c08'
const tree='0fa06433693d9f48f2ceb6b42c03202cecc9057f'
const sourceSha='315a5d41b0850ce3b1fa799bccf2661e93adc3cfac03a694d490ad50a07322b0'
const original=await readFile('src/main.ts','utf8')
const report={phase,source_commit:pin,source_tree:tree,source_archive_sha256:sourceSha,original_main_sha256:sha(original),original_package_lock_sha256:sha(await readFile('package-lock.json')),capture_scope:'INTERNAL_RESEARCH_ONLY_NOT_GAMEPLAY_OR_RELEASE',viewport:[1280,720],attempts:[],frames:[],errors:[]}
async function reportSave(){await writeFile(join(out,phase+'_receipt.json'),JSON.stringify(report,null,2))}
function checkedReplace(s,a,b){if(s.split(a).length!==2)throw Error('Upstream extraction anchor mismatch: '+a);return s.replace(a,b)}
if((phase==='transfer'||phase==='exact'||phase==='academy')){
  // Only the TEMPORARY extracted source copy is altered; exact source archive
  // remains intact. Capture root identities as the original generators run.
  let s=original
  if(phase==='exact'||phase==='academy')s="import { pass as tmbPass, vec4 as tmbVec4 } from 'three/tsl'\n"+s
  s=checkedReplace(s,"antialias:!low, forceWebGL:opts.has('webgl')","antialias:!low, alpha:true, forceWebGL:opts.has('webgl')")
  s=checkedReplace(s,"  ground(scene)\n","  const addedRoots=(before:Set<T.Object3D>)=>scene.children.filter(o=>!before.has(o))\n  const beforeGround=new Set(scene.children)\n  ground(scene)\n  const tmbGround=addedRoots(beforeGround)\n")
  s=checkedReplace(s,"  gate(scene)\n  architecture(scene)","  const beforeArchitecture=new Set(scene.children)\n  gate(scene)\n  architecture(scene)\n  const tmbArchitecture=addedRoots(beforeArchitecture)")
  s=checkedReplace(s,"  const idle=people(scene), wind=foliage(scene)","  const idle=people(scene)\n  const beforeFoliage=new Set(scene.children)\n  const wind=foliage(scene)\n  const tmbFoliage=addedRoots(beforeFoliage).filter(o=>o.name!=='Airborne leaves')")
  const hook=String.raw`
  // Source-only scratch instrumentation. Original renderer/camera retained.
  if(opts.has('tmb-harvest'))Object.assign(window,{tmbSourceCapture:{
    async prepare(){
      renderer.setAnimationLoop(null)
      const keep=new Set<T.Object3D>([sun,sun.target,sky,...tmbGround,...tmbArchitecture,...tmbFoliage])
      for(const o of scene.children)o.visible=keep.has(o)
      scene.updateMatrixWorld(true);camera.updateMatrixWorld(true)
      shadow.autoUpdate=true;shadow.needsUpdate=true
      pipeline.render()
      return {camera:{position:camera.position.toArray(),matrix:camera.matrixWorld.toArray(),projection:camera.projectionMatrix.toArray(),zoom:camera.zoom},backend:gpu?'WebGPU':'WebGL2',post:qualityPresets[tier].post&&gpu,groups:{ground:tmbGround.map(o=>o.name),compound:tmbArchitecture.map(o=>o.name),foliage:tmbFoliage.map(o=>o.name)},excluded:'Original people, animals, expansion and airborne particles excluded from central-only study; original overview captures retain them.'}
    },
    async layer(name:string){
      const selected=name==='ground'||name==='top'?tmbGround:name==='compound'?tmbArchitecture:tmbFoliage
      const keep=new Set<T.Object3D>([sun,sun.target,sky,...selected])
      for(const o of scene.children)o.visible=keep.has(o)
      scene.background=null
      renderer.setClearColor(0x000000,0)
      shadow.needsUpdate=true
      let view=camera
      if(name==='top'){
        // Orthographic 52x52 source-world ground crop, not a perspective
        // image pasted onto terrain or a new canonical parcel.
        const center=sun.target.position
        const tc=new T.OrthographicCamera(-26,26,26,-26,.1,2600)
        tc.position.set(center.x,1250,center.z);tc.up.set(0,0,-1)
        tc.lookAt(center.x,0,center.z);tc.updateMatrixWorld(true);tc.updateProjectionMatrix();view=tc
      }
      // Isolated alpha pass uses original geometry/material/shadows without
      // opaque post compositor. Full-source beauty separately retains GTAO.
      if(typeof renderer.renderAsync==='function')await renderer.renderAsync(scene,view)
      else renderer.render(scene,view)
    },
    catalogue(){
      const roots=[...tmbGround,...tmbArchitecture,...tmbFoliage]
      const meshes:unknown[]=[];const seen=new Set<T.Texture>();const textures:unknown[]=[]
      const add=(tex:T.Texture|undefined|null,label:string)=>{
        if(!tex||seen.has(tex)||textures.length>=40)return
        seen.add(tex)
        const image=tex.image
        if(!image||!image.width||!image.height||image.width>4096||image.height>4096)return
        try{
          const cv=document.createElement('canvas');cv.width=image.width;cv.height=image.height
          const ctx=cv.getContext('2d')!;ctx.drawImage(image,0,0)
          textures.push({label,width:cv.width,height:cv.height,sourceTextureName:tex.name,flipY:tex.flipY,colorSpace:tex.colorSpace,png:cv.toDataURL('image/png')})
        }catch{}
      }
      let gateGeometry:unknown=null
      for(const root of roots)root.traverse(o=>{
        if(!(o instanceof T.Mesh)||o instanceof T.SkinnedMesh)return
        const mats=Array.isArray(o.material)?o.material:[o.material]
        const count=o.geometry.attributes.position?.count||0
        meshes.push({root:root.name,name:o.name,vertices:count,index:o.geometry.index?.count||0,attributes:Object.keys(o.geometry.attributes),matrix:o.matrixWorld.toArray(),materials:mats.map(m=>({name:m.name,type:m.type,vertexColors:m.vertexColors,roughness:m.roughness,alphaTest:m.alphaTest}))})
        for(const m of mats){add(m.map,root.name+'/'+o.name+'/map');add(m.bumpMap,root.name+'/'+o.name+'/bump')}
        if(!gateGeometry&&o.name.startsWith('Paifang')&&count>0&&count<=500000){
          gateGeometry={name:o.name,matrix:o.matrixWorld.toArray(),geometry:o.geometry.toJSON(),source:'src/gate.ts and paifang-relief.ts; actual runtime BufferGeometry, not material/node graph parity'}
        }
      })
      return {meshes,textures,gateGeometry}
    }
  }})
`
  const exactHook=`
  if(opts.has('tmb-exact'))Object.assign(window,{tmbExact:{
    async depth(kind:string){
      const roots=kind==='ground'?tmbGround:kind==='architecture'?tmbArchitecture:[...tmbGround,...tmbArchitecture,...tmbFoliage]
      const keep=new Set<T.Object3D>([sun,sun.target,sky,...roots])
      for(const o of scene.children)o.visible=keep.has(o)
      scene.updateMatrixWorld(true);camera.updateMatrixWorld(true)
      // Actual depth attachment from the original scene/material/alpha-test,
      // including animated node position at the same still-frame time.
      // No override material, no hand-painted or inferred depth.
      shadow.autoUpdate=false;shadow.needsUpdate=false
      const sourcePass=tmbPass(scene,camera,{samples:0})
      const q=sourcePass.getTextureNode('depth').r.clamp(0,1).mul(65535).add(.5).floor()
      const hi=q.div(256).floor()
      const lo=q.sub(hi.mul(256))
      const encoded=new T.RenderPipeline(renderer,tmbVec4(hi.div(255),lo.div(255),173/255,1))
      encoded.outputColorTransform=false
      const target=new T.RenderTarget(1280,720,{type:T.UnsignedByteType,depthBuffer:false})
      renderer.setRenderTarget(target)
      try{
        encoded.render()
        const raw=await renderer.readRenderTargetPixelsAsync(target,0,0,1280,720)
        // WebGL readPixels starts at bottom left. Return top-left PNG bytes.
        const rgba=new Uint8Array(1280*720*4)
        for(let y=0;y<720;y++)rgba.set(raw.subarray((719-y)*1280*4,(720-y)*1280*4),y*1280*4)
        let binary=''
        for(let i=0;i<rgba.length;i+=8192)binary+=String.fromCharCode(...rgba.subarray(i,i+8192))
        return btoa(binary)
      }finally{
        renderer.setRenderTarget(null);target.dispose();encoded.dispose();sourcePass.dispose()
      }
    },
    async ortho(){
      const keep=new Set<T.Object3D>([sun,sun.target,sky,...tmbGround])
      for(const o of scene.children)o.visible=keep.has(o)
      const c=sun.target.position.clone()
      const spanZ=52,spanX=52*1280/720
      const tc=new T.OrthographicCamera(-spanX/2,spanX/2,spanZ/2,-spanZ/2,.1,2600)
      tc.position.set(c.x,1250,c.z);tc.up.set(0,0,-1);tc.lookAt(c.x,0,c.z)
      tc.updateMatrixWorld(true);tc.updateProjectionMatrix()
      scene.background=null;renderer.setClearColor(0x000000,0)
      shadow.autoUpdate=true;shadow.needsUpdate=true
      if(typeof renderer.renderAsync==='function')await renderer.renderAsync(scene,tc)
      else renderer.render(scene,tc)
      return {center:[c.x,c.z],bounds:[c.x-spanX/2,c.z-spanZ/2,c.x+spanX/2,c.z+spanZ/2],span:[spanX,spanZ],pixelsPerWorldUnit:[1280/spanX,720/spanZ],matrix:tc.matrixWorld.toArray(),projection:tc.projectionMatrix.toArray(),axis:'x increases right; z increases down; top-down source world units; not canonical TMB coordinates'}
    },
    camera(){
      return {matrix:camera.matrixWorld.toArray(),projection:camera.projectionMatrix.toArray(),near:camera.near,far:camera.far,coordinateSystem:camera.coordinateSystem,webgl:camera.coordinateSystem===T.WebGLCoordinateSystem,orthographic:camera.isOrthographicCamera}
    }
  }})
`
  if(phase==='academy'){
    s="import { buildAcademy } from './tmb_academy_composition'\nimport { setView as tmbSetView } from './space'\n"+s
    const first=s.indexOf("  const addedRoots="),last=s.indexOf("  await loading('Đang lên đèn…',89)",first)
    if(first<0||last<0)throw Error('Academy source construction anchors missing')
    s=s.slice(0,first)+`  const academy=buildAcademy(scene)
  const tmbGround=academy.ground,tmbArchitecture=academy.architecture,tmbFoliage=academy.foliage
  const idle=(_seconds:number)=>{},wind=academy.setTime
  camera.left=-39;camera.right=39;camera.top=39*720/1280;camera.bottom=-camera.top
  tmbSetView(camera,new T.Vector3(0,1.0,0),Math.PI/4,Math.PI/5)
  await loading('Đang dựng học viện…',67)
`+s.slice(last)
    s=checkedReplace(s,"  const residents=await buildVillageNpcs(scene,seed)\n  village.addLayer(residents)\n  weather.prepare()\n  village.wildlife.prepareFollow()","  weather.prepare()")
    const m0=s.indexOf("  const move=viewer("),m1=s.indexOf("  shadow.autoUpdate=false",m0)
    if(m0<0||m1<0)throw Error('Academy viewer anchor missing')
    s=s.slice(0,m0)+`  const move={step:(_dt:number)=>false}
  const metrics={weather:weather.options,backend:gpu?'WebGPU':'WebGL2',tier,shadowSize:shadow.mapSize.x}
`+s.slice(m1)
    s=checkedReplace(s,"    if(!paused||count===0)village.update(seconds)\n    if(inspection){inspection();inspection=undefined}\n","")
    s=checkedReplace(s,"        panel=controls(canvas,weather.options,move.action,()=>paused,()=>{refresh=true},quality)\n","")
    // The review is a fixed source camera, not a second viewer.
  }
  s=checkedReplace(s,"  shadow.autoUpdate=false\n",hook+((phase==='exact'||phase==='academy')?exactHook:'')+(phase==='academy'?`
  if(opts.has('tmb-exact'))Object.assign(window,{tmbAcademy:{
    layout:()=>({parcel:academy.parcel,scope:academy.scope,records:academy.records,trees:academy.treeCount}),
    async top(){
      const keep=new Set<T.Object3D>([sun,sun.target,sky,...tmbGround,...tmbArchitecture,...tmbFoliage])
      for(const o of scene.children)o.visible=keep.has(o)
      const tc=new T.OrthographicCamera(-39,39,39*720/1280,-39*720/1280,.1,2600)
      tc.position.set(0,1250,0);tc.up.set(0,0,-1);tc.lookAt(0,0,0);tc.updateMatrixWorld(true);tc.updateProjectionMatrix()
      shadow.autoUpdate=true;shadow.needsUpdate=true
      const topPipeline=compositor(renderer,scene,tc,false)
      topPipeline.render()
    }
  }})
`:'')+"\n  shadow.autoUpdate=false\n")
  if(facility){
    s=checkedReplace(s,"import { buildAcademy } from './tmb_academy_composition'","import { buildFacility } from './tmb_facility_composition'")
    s=checkedReplace(s,"const academy=buildAcademy(scene)","const academy=buildFacility(scene,"+JSON.stringify(facility)+")")
    s=checkedReplace(s,"camera.left=-39;camera.right=39;camera.top=39*720/1280;camera.bottom=-camera.top","camera.left=-academy.viewWidth/2;camera.right=academy.viewWidth/2;camera.top=academy.viewWidth/2*720/1280;camera.bottom=-camera.top")
    s=checkedReplace(s,"parcel:academy.parcel,scope:academy.scope,records:academy.records,trees:academy.treeCount","key:academy.key,parcel:academy.parcel,scope:academy.scope,records:academy.records,features:academy.features,trees:academy.treeCount")
    s=checkedReplace(s,"const tc=new T.OrthographicCamera(-39,39,39*720/1280,-39*720/1280,.1,2600)","const hw=academy.viewWidth/2;const tc=new T.OrthographicCamera(-hw,hw,hw*720/1280,-hw*720/1280,.1,2600)")
    s=checkedReplace(s,"const spanZ=52,spanX=52*1280/720","const spanZ=(academy.parcel[3]-academy.parcel[1])*1.12,spanX=spanZ*1280/720")
    report.facility=facility
  }
  await writeFile('src/main.ts',s)
  report.scratch_instrumented_main_sha256=sha(s)
  await writeFile(join(out,'scratch_capture_main.ts'),s)
}
const server=spawn(process.execPath,['node_modules/vite/bin/vite.js','--host','127.0.0.1','--port','5188'],{stdio:['ignore','inherit','inherit'],env:process.env,detached:true})
const url='http://127.0.0.1:5188/'
let browser
let failed=false
try{
  for(let i=0;i<90;i++){
    try{if((await fetch(url)).ok)break}catch{}
    if(i===89)throw Error('Pinned Vite server did not start')
    await new Promise(r=>setTimeout(r,1000))
  }
  browser=await chromium.launch({channel:'chrome',headless:true,args:['--enable-gpu','--ignore-gpu-blocklist','--enable-unsafe-swiftshader','--use-angle=swiftshader','--disable-dev-shm-usage']})
  report.chrome=browser.version();report.node=process.version
  const context=await browser.newContext({viewport:{width:1280,height:720},deviceScaleFactor:1,reducedMotion:'reduce'})
  let page
  const metrics=()=>page.evaluate(()=>{const m=window.metrics;return {backend:m.backend,tier:m.tier,shadowSize:m.shadowSize,frame:m.frame,drawCalls:m.drawCalls,triangles:m.triangles,width:m.width,height:m.height,x:m.x,z:m.z,yaw:m.yaw,zoom:m.zoom,paused:m.paused,time:m.time}})
  // Two recorded WebGPU device-loss attempts on the same software runner.
  // Test only the original WebGL2 High still-view path; no repeated GPU loss.
  for(const forceWebGL of [true]){
    page=await context.newPage()
    const err=[]
    page.on('pageerror',e=>err.push(String(e).slice(0,1500)))
    page.on('console',m=>{if(m.type()==='error')err.push(m.text().slice(0,1500))})
    try{
      const q=new URL(url);q.searchParams.set('quality','high');q.searchParams.set('still','') // original upstream one-frame mode
      if(forceWebGL)q.searchParams.set('webgl','')
      if((phase==='transfer'||phase==='exact'||phase==='academy'))q.searchParams.set('tmb-harvest','1')
      if(phase==='exact'||phase==='academy')q.searchParams.set('tmb-exact','1')
      await page.goto(q.href,{waitUntil:'domcontentloaded',timeout:120000})
      await page.waitForFunction(()=>window.metrics?.frame>=1&&!document.querySelector('#status'),null,{timeout:300000})
      const m=await metrics()
      if(m.backend!=='WebGL2'||m.tier!=='high'||m.shadowSize!==4096||!m.paused)throw Error('Source WebGL2 High still tier not applied: '+JSON.stringify(m))
      // Initialization metrics alone did not prove a visible frame in CI51886681124.
      // Probe original canvas pixels BEFORE accepting backend. Preserve failed
      // attempts separately; do not substitute the historical hero screenshot.
      await page.keyboard.press('H')
      let visible=false,lastProbe
      for(let attempt=0;attempt<2;attempt++){
        if(attempt&&phase!=='academy'){const before=await metrics();await page.keyboard.press('Home');await page.waitForFunction(n=>window.metrics?.frame>n,before.frame,{timeout:120000})}
        const bytes=await page.screenshot({type:'png',timeout:150000})
        const p=PNG.sync.read(bytes)
        let sum=0,squares=0
        for(let i=0;i<p.data.length;i+=4){
          const y=.2126*p.data[i]+.7152*p.data[i+1]+.0722*p.data[i+2]
          sum+=y;squares+=y*y
        }
        const n=p.width*p.height,mean=sum/n,sd=Math.sqrt(Math.max(0,squares/n-mean*mean))
        lastProbe={width:p.width,height:p.height,mean,sd,metrics:await metrics()}
        if(p.width===1280&&p.height===720&&sd>=8&&mean>=2){visible=true;break}
        await writeFile(join(out,'diagnostic_'+(forceWebGL?'forced_webgl':'auto')+'_blank_'+attempt+'.png'),bytes)
      }
      if(!visible)throw Error('No nonuniform original canvas on backend '+m.backend+': '+JSON.stringify(lastProbe))
      report.attempts.push({url:q.href,forceWebGL,metrics:m,visible_probe:lastProbe,errors:err.slice(0,30)})
      report.backend=m.backend
      report.post_GTAO=m.backend==='WebGPU'
      await reportSave()
      break
    }catch(e){
      report.attempts.push({forceWebGL,error:String(e),errors:err.slice(0,30)})
      await reportSave()
      // No second backend in this process. Avoid hanging page.close on a lost context.
      page=null
    }
  }
  if(!page)throw Error('Bounded original WebGL2 High still attempt failed; inspect receipt before changing runner or render approach')
  async function capture(name,alpha=false){
    const bytes=await page.screenshot({path:join(out,name+'.png'),type:'png',omitBackground:alpha,timeout:150000})
    const p=PNG.sync.read(bytes)
    let sum=0,squares=0,transparent=0,opaque=0
    for(let i=0;i<p.data.length;i+=4){
      const y=.2126*p.data[i]+.7152*p.data[i+1]+.0722*p.data[i+2]
      sum+=y;squares+=y*y
      if(p.data[i+3]<5)transparent++
      if(p.data[i+3]>250)opaque++
    }
    const n=p.width*p.height,mean=sum/n,sd=Math.sqrt(Math.max(0,squares/n-mean*mean))
    if(p.width!==1280||p.height!==720||sd<8||mean<2)throw Error('Invalid source image '+name+' mean='+mean+' sd='+sd)
    report.frames.push({name:name+'.png',sha256:sha(bytes),size:bytes.length,width:p.width,height:p.height,meanLuma:mean,lumaStdDev:sd,transparentPixels:transparent,opaquePixels:opaque,metrics:await metrics()})
    await reportSave()
    console.log('ACTUAL_JX3D_CAPTURE',name,report.backend,sd,sha(bytes))
  }
  if(phase==='original'){
    await capture('01_original_courtyard')
    const views=[['Digit1','02_paifang_relief'],['Digit2','03_hall_roof'],['Digit3','04_old_market_house'],['Digit4','05_thatch_and_foliage'],['Digit5','06_village_overview'],['Digit6','07_academy'],['Digit7','08_west_lane_masonry'],['Digit8','09_orchard_and_sheds'],['Digit9','10_stone_cottage'],['KeyT','11_training_court'],['KeyN','12_north_waterfront'],['KeyE','13_east_waterfront'],['KeyV','14_west_road']]
    for(const [key,name] of views){
      const before=await metrics()
      await page.keyboard.press(key)
      await page.waitForFunction(n=>window.metrics?.frame>n,before.frame,{timeout:120000})
      await capture(name)
    }
    report.status='ORIGINAL_SOURCE_CAPTURES_COMPLETE'
  }else if(phase==='exact'||phase==='academy'){
    report.static_study=await page.evaluate(()=>window.tmbSourceCapture.prepare())
    report.camera=await page.evaluate(()=>window.tmbExact.camera())
    if(phase==='academy'){report.layout=await page.evaluate(()=>window.tmbAcademy.layout());await capture('GOLDEN_EXACT_BEAUTY')}
    else await capture('REGISTRATION_BEAUTY')
    for(const kind of ['full','ground','architecture']){
      const raw=Buffer.from(await page.evaluate(kind=>window.tmbExact.depth(kind),kind),'base64')
      if(raw.length!==1280*720*4)throw Error('Invalid depth readback size')
      const png=new PNG({width:1280,height:720});raw.copy(png.data)
      const bytes=PNG.sync.write(png)
      await writeFile(join(out,'DEPTH_'+kind.toUpperCase()+'.png'),bytes)
      report.frames.push({name:'DEPTH_'+kind.toUpperCase()+'.png',sha256:sha(bytes),size:bytes.length,width:1280,height:720,encoding:'linear device depth uint16 big endian RG, B=173, A=255; actual source depth attachment'})
      await reportSave()
    }
    if(phase==='academy'){await page.evaluate(()=>window.tmbAcademy.top());await capture('02_TOP')}
    report.ortho=await page.evaluate(()=>window.tmbExact.ortho())
    await capture('FL02_CALIBRATED',true)
    report.status=phase==='academy'?'ACADEMY_DIRECT_SOURCE_CAPTURE_COMPLETE':'EXACT_SOURCE_DEPTH_CAPTURE_COMPLETE'
  }else{
    report.static_study=await page.evaluate(()=>window.tmbSourceCapture.prepare())
    await capture('01_central_static_beauty')
    const catalog=await page.evaluate(()=>window.tmbSourceCapture.catalogue())
    report.mesh_count=catalog.meshes.length
    await writeFile(join(out,'source_mesh_inventory.json'),JSON.stringify(catalog.meshes,null,2))
    if(catalog.gateGeometry){
      await writeFile(join(out,'source_paifang_geometry.json.gz'),gzipSync(JSON.stringify(catalog.gateGeometry)))
    }
    const texIndex=[],unique=new Map()
    await mkdir(join(out,'source_textures'),{recursive:true})
    for(const t of catalog.textures){
      const data=Buffer.from(t.png.split(',')[1],'base64'),hash=sha(data)
      const {png,...info}=t
      if(!unique.has(hash)){
        const f='texture_'+hash.slice(0,16)+'.png'
        unique.set(hash,f);await writeFile(join(out,'source_textures',f),data)
      }
      texIndex.push({...info,sha256:hash,file:'source_textures/'+unique.get(hash)})
    }
    await writeFile(join(out,'source_texture_index.json'),JSON.stringify(texIndex,null,2))
    report.source_texture_count=unique.size
    await page.evaluate(()=>{document.documentElement.style.background='transparent';document.body.style.background='transparent'})
    for(const [key,name] of [['ground','GROUND_RGBA'],['compound','COMPOUND_RGBA'],['foliage','FOREGROUND_RGBA'],['top','FL02_SOURCE_ORTHO']]){
      await page.evaluate(key=>window.tmbSourceCapture.layer(key),key)
      await capture(name,true)
      if(key==='compound'||key==='foliage'){
        const f=report.frames.at(-1)
        if(f.transparentPixels<1000||f.opaquePixels<1000)throw Error('True alpha extraction unavailable for '+name)
      }
    }
    report.status='SOURCE_LAYER_STUDY_COMPLETE'
    report.layer_limit='Central source roots only; actual RGBA passes without GTAO compositor; foliage is a batched source group, foreground/actor depth not proven. Compare with original full beauty before accepting.'
  }
  await reportSave()
}catch(e){
  failed=true;report.errors.push(e.stack||String(e));report.status='INCOMPLETE';await reportSave();throw e
}finally{
  // Terminate Vite directly, including its process group. The old npm
  // wrapper left the Vite child holding tee's pipe open for 49 minutes.
  try{process.kill(-server.pid,'SIGTERM')}catch{}
  let closed=true
  try{
    if(browser){let timer;try{closed=await Promise.race([browser.close().then(()=>true,()=>false),new Promise(resolve=>{timer=setTimeout(()=>resolve(false),8000)})])}finally{clearTimeout(timer)}}
    if(!closed){report.cleanup_warning='browser close timeout; original render status retained';await reportSave();console.warn(report.cleanup_warning)}
  }finally{
    try{process.kill(-server.pid,'SIGKILL')}catch{}
    if((phase==='transfer'||phase==='exact'||phase==='academy'))await writeFile('src/main.ts',original)
  }
  // Preserve the capture failure, never replace it with browser cleanup error.
  if(!closed)process.exit(failed?1:0)
}
