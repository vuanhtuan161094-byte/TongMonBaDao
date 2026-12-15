#!/usr/bin/env node
// Canonical game, real browser canvas and actual input, never a Lab.
const {chromium}=require('playwright-core');
const {PNG}=require('pngjs');
const fs=require('fs'),path=require('path'),crypto=require('crypto');
const masterPath='godot/art/map01/master/manifest.json';
const masterDigest=fs.existsSync(masterPath)?crypto.createHash('sha256').update(fs.readFileSync(masterPath)).digest('hex'):null;
const masterMarker=masterDigest?'MAP01 MASTER ACTIVE '+masterDigest+' textures=32':null;
const imperialPath='godot/art/map01/imperial/manifest.json';
const imperialDigest=fs.existsSync(imperialPath)?crypto.createHash('sha256').update(fs.readFileSync(imperialPath)).digest('hex'):null;
const imperialMarker=imperialDigest?'MAP01 IMPERIAL R1 ACTIVE 5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475 manifest='+imperialDigest:null;
const miningR61Path='godot/art/map01/imperial_native/mining_r61/manifest.json';
const miningR61Digest=fs.existsSync(miningR61Path)?crypto.createHash('sha256').update(fs.readFileSync(miningR61Path)).digest('hex'):null;
if(miningR61Digest&&miningR61Digest!=='27fce9af0b7e7b19d377bdc6185902097ca27a02c979aff0b9d1da04ddcca469')throw Error('CI450 locked mining manifest mismatch');
const miningR61Marker=miningR61Digest?'MAP01 CI450 MINE PRIMARY ACTIVE, 10 exact routes':null;
const fieldV9Path='godot/art/map01/imperial_native/field_v9/manifest.json';
const fieldV9Digest=fs.existsSync(fieldV9Path)?crypto.createHash('sha256').update(fs.readFileSync(fieldV9Path)).digest('hex'):null;
const fieldV9Marker=fieldV9Digest?'MAP01 FIELD V9 WEB PACK READY manifest='+fieldV9Digest+' textures=25':null;
const url=process.env.ONEGAME_WEB_URL,out=process.env.ONEGAME_BROWSER_PROOF;
const measurePerf=process.env.ONEGAME_PERF==='1';
const envR1=process.env.ONEGAME_ENV_R1==='1';
const vegR4=process.env.ONEGAME_VEG_R4==='1';
const artC1=process.env.ONEGAME_ART_C1==='1';
// The existing internal Imperial living build requires the actual native canvas.
const requireNative=measurePerf;
if(!url||!out||!process.env.CHROME_EXECUTABLE)throw Error('browser smoke config missing');
fs.mkdirSync(out,{recursive:true});
function stats(buf){
 const p=PNG.sync.read(buf),colors=new Set();let visible=0,n=0;
 for(let y=Math.floor(p.height*.15);y<p.height*.85;y+=5)for(let x=Math.floor(p.width*.15);x<p.width*.85;x+=5){
 const i=4*(y*p.width+x),r=p.data[i],g=p.data[i+1],b=p.data[i+2];n++;
 if(p.data[i+3]>180&&Math.max(r,g,b)>35)visible++;
 colors.add((r>>4)*256+(g>>4)*16+(b>>4));}
 return {width:p.width,height:p.height,colors:colors.size,visible:visible/n};
}
function delta(a,b){
 const p=PNG.sync.read(a),q=PNG.sync.read(b);
 if(p.width!==q.width||p.height!==q.height)throw Error('canvas resized');
 let diff=0,n=0;for(let y=Math.floor(p.height*.16);y<p.height*.83;y+=5)for(let x=Math.floor(p.width*.16);x<p.width*.84;x+=5){
 const i=4*(y*p.width+x);n++;if(Math.abs(p.data[i]-q.data[i])+Math.abs(p.data[i+1]-q.data[i+1])+Math.abs(p.data[i+2]-q.data[i+2])>48)diff++;}
 return diff/n;
}
// Real native marker palette from _at13_sync_visual and foot marker footprint.
// Detect only actual pixels; the subsequent physical pick must emit far=true.
function nativeActorMarkers(pixels){
 const {width:w,height:h,data:d}=pixels;
 const x0=144,x1=Math.min(1268,w-5),y0=216,y1=Math.min(620,h-5);
 const seen=new Uint8Array(w*h),found=[];
 const palette=new Set([0xe2d8bb,0xa8d38a,0xdfbd70,0xafd5e3,0xa4b0a5]);
 const core=p=>d[p*4+3]===255&&palette.has((d[p*4]<<16)|(d[p*4+1]<<8)|d[p*4+2]);
 const dark=p=>d[p*4]===35&&d[p*4+1]===49&&d[p*4+2]===40&&d[p*4+3]===255;
 for(let y=y0;y<y1;y++)for(let x=x0;x<x1;x++){
   const p=y*w+x;if(seen[p]||!core(p))continue;
   const stack=[p];seen[p]=1;let n=0,sx=0,sy=0,l=x,r=x,t=y,b=y;
   while(stack.length){const q=stack.pop(),qx=q%w,qy=Math.floor(q/w);n++;sx+=qx;sy+=qy;l=Math.min(l,qx);r=Math.max(r,qx);t=Math.min(t,qy);b=Math.max(b,qy);
     for(const [nx,ny] of [[qx-1,qy],[qx+1,qy],[qx,qy-1],[qx,qy+1]]){if(nx<x0||nx>=x1||ny<y0||ny>=y1)continue;const k=ny*w+nx;if(!seen[k]&&core(k)){seen[k]=1;stack.push(k);}}
   }
   if(n<12||n>40||r-l<3||r-l>7||b-t<3||b-t>7)continue;
   const cx=Math.round(sx/n),cy=Math.round(sy/n);let halo=0;
   for(let yy=cy-4;yy<=cy+4;yy++)for(let xx=cx-4;xx<=cx+4;xx++)if(dark(yy*w+xx))halo++;
   if(halo>=12)found.push({x:cx,y:cy,pixels:n,halo});
 }
 return found;
}
function stableNativeMarker(a,b){
 const first=nativeActorMarkers(a),second=nativeActorMarkers(b);
 return second.filter(m=>first.some(n=>Math.abs(m.x-n.x)<=1&&Math.abs(m.y-n.y)<=1)).sort((m,n)=>n.halo-m.halo||n.pixels-m.pixels||m.y-n.y||m.x-n.x)[0]||null;
}
function disciplePanelDelta(a,b){
 const p=PNG.sync.read(a),q=PNG.sync.read(b);
 let changed=0,n=0;
 for(let y=100;y<640;y+=5)for(let x=958;x<1256;x+=5){
   const i=4*(y*p.width+x);n++;
   if(Math.abs(p.data[i]-q.data[i])+Math.abs(p.data[i+1]-q.data[i+1])+Math.abs(p.data[i+2]-q.data[i+2])>48)changed++;
 }
 return changed/n;
}
(async()=>{
 let browser;
 const result={verdict:'PENDING',viewport:[1280,720],screens:[],faults:[],master_manifest_sha256:masterDigest,master_activations:0,imperial_manifest_sha256:imperialDigest,imperial_activations:0,native_draws:0,native_view_state:'unobserved',native_holds:[],native_picks:[],native_motion:[],native_arrivals:[],native_actor_lod:[],native_disciple_picks:[],mining_r61_manifest_sha256:miningR61Digest,mining_r61_activations:0,field_v9_manifest_sha256:fieldV9Digest,field_v9_pack_activations:0,native_closeups:[],native_follow_events:[],native_overview_actors:[],native_premium_registration:[],native_premium_frames:[],native_environment_draws:[],veg_r4_pack_activations:0,perf_by_zoom:{},perf_samples:[],limits:'Web bootstrap and visible navigation only; not full combat or human acceptance'};
 try{
 browser=await chromium.launch({executablePath:process.env.CHROME_EXECUTABLE,headless:true,args:['--no-sandbox','--disable-dev-shm-usage','--enable-webgl','--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader','--ignore-gpu-blocklist']});
 let page=await browser.newPage({viewport:{width:1280,height:720},deviceScaleFactor:1});
 page.on('pageerror',e=>result.faults.push(String(e)));
 const observeConsole=m=>{const t=m.text();if(t.startsWith('MAP01 VEG_R4 PACK ')){try{const v=JSON.parse(t.slice('MAP01 VEG_R4 PACK '.length));if(v.groups===20&&v.annex===7&&v.source_receipt_sha256==='2fc88c2b3168b1ace5f52a45e2939ce663a88941dbf37cd6c30aaf6cafdd85bb')result.veg_r4_pack_activations++;else result.faults.push('invalid VEG-R4 pack');}catch(e){result.faults.push('invalid VEG-R4 pack JSON');}}if(t.startsWith('MAP01 ENV_R1 DRAW ')){try{result.native_environment_draws.push(JSON.parse(t.slice('MAP01 ENV_R1 DRAW '.length)));}catch(e){result.faults.push('invalid environment receipt');}}if(measurePerf&&t.startsWith('SECT_RUNTIME_PERF ')){try{result.perf_samples.push(JSON.parse(t.slice('SECT_RUNTIME_PERF '.length)));}catch(e){result.faults.push('invalid runtime performance record');}}if(miningR61Marker&&t.includes(miningR61Marker))result.mining_r61_activations++;if(fieldV9Marker&&t.includes(fieldV9Marker))result.field_v9_pack_activations++;if(t.includes('MAP01 NATIVE WEB CLOSEUP zoom='))result.native_closeups.push(t);if(t.includes('MAP01 NATIVE FOLLOW '))result.native_follow_events.push(t);if(t.startsWith('MAP01 NATIVE PREMIUM REGISTRATION ')){try{result.native_premium_registration.push(JSON.parse(t.slice('MAP01 NATIVE PREMIUM REGISTRATION '.length)));}catch(e){result.faults.push('invalid native premium registration receipt');}}if(t.startsWith('MAP01 NATIVE OVERVIEW ACTORS ')){try{result.native_overview_actors.push(JSON.parse(t.slice('MAP01 NATIVE OVERVIEW ACTORS '.length)));}catch(e){result.faults.push('invalid native overview receipt');}}if(masterMarker&&t.includes(masterMarker))result.master_activations++;if(imperialMarker&&t.includes(imperialMarker))result.imperial_activations++;if(t.includes('MAP01 IMPERIAL NATIVE DRAWN ')){result.native_draws++;result.native_view_state='drawn';}if(t.includes('MAP01 IMPERIAL NATIVE VIEW HOLD ')){result.native_view_state='hold';result.native_holds.push(t);}if(t.includes('MAP01 IMPERIAL NATIVE PICK '))result.native_picks.push(t);if(t.includes('MAP01 IMPERIAL NATIVE WALK '))result.native_motion.push(t);if(t.includes('MAP01 IMPERIAL NATIVE ARRIVE '))result.native_arrivals.push(t);if(t.includes('MAP01 IMPERIAL NATIVE ACTOR LOD '))result.native_actor_lod.push(t);if(t.includes('MAP01 IMPERIAL NATIVE DISCIPLE PICK '))result.native_disciple_picks.push(t);if(/SCRIPT ERROR:|Compilation failed|Uncaught (RuntimeError|TypeError)|WebAssembly.*(failed|error)/i.test(t))result.faults.push(t);};
 page.on('console',observeConsole);
 page.on('response',r=>{if(r.status()>=400&&/\.(wasm|pck|js)(\?|$)/.test(r.url()))result.faults.push('HTTP '+r.status()+' '+r.url());});
 let canvas=page.locator('canvas').first();
 async function ready(name){
 await canvas.waitFor({state:'visible',timeout:90000});let shot;
 for(let i=0;i<60;i++){await page.waitForTimeout(1000);shot=await canvas.screenshot({timeout:30000});const s=stats(shot);if(s.width===1280&&s.height===720&&s.colors>=90&&s.visible>.75)break;}
 fs.writeFileSync(path.join(out,name+'.png'),shot);const s=stats(shot);result.screens.push({screen:name,...s});
 if(s.width!==1280||s.height!==720||s.colors<90||s.visible<=.75)throw Error('canvas blank/loading/wrong dimensions: '+name);
 return shot;
 }
 async function nav(before,x,name){
 await canvas.click({position:{x,y:681}});let shot;
 for(let i=0;i<8;i++){await page.waitForTimeout(350);shot=await canvas.screenshot();if(delta(before,shot)>.08)break;}
 fs.writeFileSync(path.join(out,name+'.png'),shot);const changed=delta(before,shot);result.screens.push({screen:name,...stats(shot),changed});
 if(changed<=.08)throw Error('no visible main content navigation: '+name);
 }
 async function measureZoom(target,name){
   const start=result.perf_samples.length;
   await canvas.focus();await page.keyboard.press('F8');
   const wall=await page.evaluate(()=>new Promise(resolve=>{
     const ds=[];let last=performance.now(),start=last;
     function step(t){ds.push(t-last);last=t;if(t-start>=6500){const s=ds.slice(1).sort((a,b)=>a-b);resolve({frames:s.length,mean_ms:s.reduce((a,v)=>a+v,0)/Math.max(1,s.length),p95_ms:s[Math.max(0,Math.ceil(s.length*.95)-1)],max_ms:s[s.length-1]});}else requestAnimationFrame(step);}
     requestAnimationFrame(step);
   }));
   const samples=result.perf_samples.slice(start).filter(s=>Math.abs(Number(s.native_actual_zoom??s.native_zoom)-target)<1e-5);
   fs.writeFileSync(path.join(out,name+'.png'),await canvas.screenshot());
   await page.keyboard.press('F8');
   if(!samples.length)throw Error('Actual Godot FPS sample missing at '+target);
   const last=samples.at(-1);
   result.perf_by_zoom[String(Math.round(target*100))]={godot:last,wall,sample_count:samples.length,scope:'Chromium SwiftShader; actual camera; not hardware GPU'};
   if(artC1){
     const lod=last.native_texture_lod;
     if(!lod||lod.art_c1_variants!==38||lod.art_c1_missing.length||lod.art_c1_base.length+lod.paths.length===0)throw Error('ART-C1 real draw missing at '+target+': '+JSON.stringify(lod));
   }
   const cache=last.native_texture_lod?.static_cache;
   if(vegR4&&cache){
     const baseGrace=cache.base_retained_bytes-cache.base_visible_bytes;
     if(baseGrace>cache.base_grace_budget||!cache.master?.lazy||cache.master.resident>cache.master.registered)
       throw Error('Native original texture grace cache violation at '+target+': '+JSON.stringify(cache));
   }
   if(vegR4){const lod=last.native_texture_lod;if(!lod||lod.veg_groups!==20||lod.cache_bytes>lod.budget||lod.reserve_bytes+lod.detail_cache_bytes>lod.budget||lod.missing.length)throw Error('VEG-R4 LOD budget/pack failure at '+target+': '+JSON.stringify(lod));}
 }
 await page.goto(url,{waitUntil:'domcontentloaded',timeout:90000});
 const main=await ready('00-main');
 if(requireNative&&(result.native_draws<1||result.native_view_state!=='drawn'))throw Error('Imperial native canvas not drawn at launch: '+JSON.stringify(result.native_holds));
 if(masterMarker&&result.master_activations<1)throw Error('MASTER not active on Web launch');
 if(imperialMarker&&result.imperial_activations<1)throw Error('IMPERIAL R1 modules not active on Web launch');
 if(miningR61Marker&&result.mining_r61_activations<1)throw Error('CI450 locked mining not active in actual exported PCK at launch');
 if(fieldV9Marker&&result.field_v9_pack_activations<1)throw Error('V9 resources not verified in the running exported PCK at launch');
 if(vegR4&&result.veg_r4_pack_activations<1)throw Error('CI399 VEG-R4 pack not registered in actual Web');
 // The functional camera/follow test must not age the live disciples
 // through four performance windows before trying to follow one.
 if(measurePerf&&!vegR4){
   await canvas.focus();
   await page.keyboard.press('F8');
   const wall=await page.evaluate(()=>new Promise(resolve=>{
     const ds=[];let last=performance.now(),start=last;
     function step(t){ds.push(t-last);last=t;if(t-start>=5000||ds.length>=300){const sorted=ds.slice(1).sort((a,b)=>a-b);resolve({frames:sorted.length,mean_ms:sorted.reduce((s,v)=>s+v,0)/Math.max(1,sorted.length),p95_ms:sorted[Math.max(0,Math.ceil(sorted.length*.95)-1)],max_ms:sorted[sorted.length-1]});}else requestAnimationFrame(step);}
     requestAnimationFrame(step);
   }));
   result.browser_raf_wall=wall;
   fs.writeFileSync(path.join(out,'00-perf-hud.png'),await canvas.screenshot());
   await page.keyboard.press('F8');
   if(result.perf_samples.length===0)throw Error('F8 actual Godot performance sampler missing');
   if(requireNative&&result.native_view_state!=='drawn')throw Error('Imperial native view lost during performance sampling: '+JSON.stringify(result.native_holds));
   result.perf_scope='Imperial native canvas, actual Godot process delta and Chromium SwiftShader wall rAF; NOT hardware GPU acceptance';
 }
 const imperialBeforeReload=result.imperial_activations;
 const nativeBeforeReload=result.native_draws;
 const masterBeforeReload=result.master_activations;
 const miningR61BeforeReload=result.mining_r61_activations;
 const fieldV9BeforeReload=result.field_v9_pack_activations;
 // Use the existing real map controls, not a lab or simulated transaction.
 let beforeNav=main;
 if(requireNative){
   // CI384 camera panel is at (18,295); Toan (reset) y=184+22.
   await canvas.click({position:{x:48,y:501}});
   await page.waitForTimeout(1000);
   const whole=await canvas.screenshot();
   fs.writeFileSync(path.join(out,'00-full-map.png'),whole);
   const changed=delta(main,whole);
   result.screens.push({screen:'00-full-map',...stats(whole),changed});
   if(changed<=.08||result.native_view_state!=='drawn')throw Error('Native full-map camera did not visibly respond');
   beforeNav=whole;
   if(fieldV9Marker){
     // Cận sits at y=282+22 within the same camera panel. Prove the
     // accepted native camera actually works in the exported game.
     const previous=result.native_closeups.length;
      // Godot's float32 zoom may log 1.20000004768372 for the exact 120% target.
      const reachedZoom=(start,target)=>result.native_closeups.slice(start).some(t=>{
        const match=t.match(/\bzoom=\s*(\S+)/);
        const zoom=match?Number(match[1]):NaN;
        return Number.isFinite(zoom)&&Math.abs(zoom-target)<=1e-6;
      });
     await canvas.click({position:{x:48,y:599}});
     let closeShot;
     for(let i=0;i<10;i++){
       await page.waitForTimeout(350);
       closeShot=await canvas.screenshot();
       if(reachedZoom(previous,1.2))break;
     }
     fs.writeFileSync(path.join(out,'00-web-closeup.png'),closeShot);
     const closeDelta=delta(whole,closeShot);
     result.screens.push({screen:'00-web-closeup',...stats(closeShot),changed:closeDelta});
     if(!reachedZoom(previous,1.2)||closeDelta<=.08)
       throw Error('V9 native close-up physical click did not reach 120% in Web');
     let priorShot=closeShot;
     for(const target of [1.8,2.4]){
       const start=result.native_closeups.length;
       await canvas.click({position:{x:48,y:325}});
       let shot;
       for(let i=0;i<10;i++){
         await page.waitForTimeout(350);
         shot=await canvas.screenshot();
         if(reachedZoom(start,target))break;
       }
       const name='00-web-closeup-'+Math.round(target*100);
       fs.writeFileSync(path.join(out,name+'.png'),shot);
       const changed=delta(priorShot,shot);
       result.screens.push({screen:name,...stats(shot),changed});
       if(!reachedZoom(start,target)||changed<=.02)throw Error('Native physical zoom failed: '+target);
       priorShot=shot;
     }
     const followStart=result.native_follow_events.length;
     const premiumStart=result.native_premium_registration.length;
     await canvas.click({position:{x:48,y:622}});
     await page.waitForTimeout(1000);
     const following=await canvas.screenshot();
     fs.writeFileSync(path.join(out,'00-web-follow.png'),following);
     result.screens.push({screen:'00-web-follow',...stats(following)});
     if(!result.native_follow_events.slice(followStart).some(t=>/START disciple=\s*\S+/.test(t)))throw Error('Native follow physical click did not select a visible disciple');
     const premium=result.native_premium_registration.slice(premiumStart).at(-1);
     if(!premium||!premium.surface_detail||premium.surface_policy!==(envR1?'R1_BAKED_ENVIRONMENT_R1':'R1_GRASS_STONE_WOOD_V2')||!premium.contact_shadow||Math.abs(premium.zoom-2.4)>1e-6)
       throw Error('Native premium close-view runtime registration missing: '+JSON.stringify(premium));
     if(envR1&&!vegR4&&!result.native_environment_draws.some(d=>Math.abs(d.zoom-2.4)<1e-6&&d.paths.some(p=>p.startsWith('ground_'))&&d.paths.some(p=>p.includes('hall')||p.startsWith('living/'))&&d.decoded_bytes<=d.budget))throw Error('No actual ground and feature ENV-R1 draw at 240%');
     if(measurePerf&&!vegR4){
       const start=result.perf_samples.length;
       await canvas.focus();await page.keyboard.press('F8');
       result.browser_raf_close_240=await page.evaluate(()=>new Promise(resolve=>{
         const ds=[];let last=performance.now(),start=last;
         function step(t){ds.push(t-last);last=t;if(t-start>=6500){const s=ds.slice(1).sort((a,b)=>a-b);resolve({frames:s.length,mean_ms:s.reduce((a,v)=>a+v,0)/Math.max(1,s.length),p95_ms:s[Math.max(0,Math.ceil(s.length*.95)-1)],max_ms:s[s.length-1]});}else requestAnimationFrame(step);}
         requestAnimationFrame(step);
       }));
       fs.writeFileSync(path.join(out,'00-perf-close-240.png'),await canvas.screenshot());
       await page.keyboard.press('F8');
       result.perf_close_240=result.perf_samples.slice(start).filter(s=>Math.abs(Number(s.native_zoom)-2.4)<1e-6);
       if(!result.perf_close_240.length)throw Error('240% Godot performance receipt missing');
       result.perf_close_scope='Actual 240% camera and follow; Chromium SwiftShader, not physical GPU acceptance';
     }
     if(premium.kind==='authored_sprite'){
       if(!premium.imported?.every(v=>v>0)||!premium.authored?.every(v=>v>0)||
          premium.foot_error_px>0.01||premium.grip_error_world_px>0.01||
          Math.abs(premium.authored_world_scale-55/338)>1e-6)
         throw Error('Native authored body/grip registration failed: '+JSON.stringify(premium));
     }else if(premium.kind!=='at13_actual_job'){
       throw Error('Unknown actual native premium body: '+JSON.stringify(premium));
     }
     // Preserve a short real animation/follow sequence, not a synthetic
     // preview. Timestamp every actual canvas raster; no frame interpolation.
     const motionDir=path.join(out,'premium-motion');
     fs.mkdirSync(motionDir,{recursive:true});
     const motionStart=Date.now();
     for(let index=0;index<12;index++){
       const shot=await canvas.screenshot();
       const file='frame_'+String(index).padStart(2,'0')+'.png';
       fs.writeFileSync(path.join(motionDir,file),shot);
       result.native_premium_frames.push({file,elapsed_ms:Date.now()-motionStart});
       if(index<11)await page.waitForTimeout(130);
     }
     await canvas.click({position:{x:48,y:501}});
     await page.waitForTimeout(1000);
     if(!result.native_follow_events.slice(followStart).some(t=>/STOP disciple=\s*\S+/.test(t)))throw Error('Overview did not release native follow');
     beforeNav=await canvas.screenshot();

   }
 }
 // Coordinates of the actual CI248 1280x720 bottom bar.
 await nav(beforeNav,470,'01-disciples');
 result.native_view_state='unobserved';
 await page.reload({waitUntil:'domcontentloaded',timeout:90000});
 const reload=await ready('02-reload');
 if(requireNative&&(result.native_draws<=nativeBeforeReload||result.native_view_state!=='drawn'))throw Error('Imperial native canvas not drawn after reload: '+JSON.stringify(result.native_holds));
 if(masterMarker&&result.master_activations<=masterBeforeReload)throw Error('MASTER not active after Web reload');
 if(imperialMarker&&result.imperial_activations<=imperialBeforeReload)throw Error('IMPERIAL R1 modules not active after Web reload');
 if(miningR61Marker&&result.mining_r61_activations<=miningR61BeforeReload)throw Error('CI450 locked mining not active after Web reload');
 if(fieldV9Marker&&result.field_v9_pack_activations<=fieldV9BeforeReload)throw Error('V9 resources not verified after Web reload');
 await nav(reload,650,'03-warehouse');
 if(requireNative){
   // CI292 proved Warehouse back preserves its local camera. Return to
   // the real Home button (core overview) before testing the Hall roof.
   await canvas.click({position:{x:1154,y:40}});
   await page.waitForTimeout(500);
   fs.writeFileSync(path.join(out,'04-native-warehouse-back.png'),await canvas.screenshot());
   await canvas.click({position:{x:297,y:681}});
   await page.waitForTimeout(1200);
   const back=await ready('04-native-back');
   // CI293 core 12%: verified Hall screen rect [812.11,220.38,73.68,60.84].
   await canvas.click({position:{x:846,y:237}});
   let picked;
   for(let i=0;i<8;i++){await page.waitForTimeout(350);picked=await canvas.screenshot();if(result.native_picks.some(t=>/destination=\s*main_hall\s+building_id=\s*\S+/.test(t))&&delta(back,picked)>.08)break;}
   fs.writeFileSync(path.join(out,'05-native-hall-pick.png'),picked);
   const changed=delta(back,picked);
   result.screens.push({screen:'05-native-hall-pick',...stats(picked),changed});
   if(changed<=.08||!result.native_picks.some(t=>/destination=\s*main_hall\s+building_id=\s*\S+/.test(t)))throw Error('Native Hall roof picking not proven: '+JSON.stringify(result.native_picks));
   // CI298/299: returning from the real Hall shifts the camera and
   // leaves its district dock open. Close the actual dock, then find
   // a stable, visible 7.4px marker by its cream core and dark halo.
   // CI531 screenshot 06b is still the Hall: old 52px back button
   // occupied x18..70. Click within both old and widened FG07 hitboxes.
   await canvas.click({position:{x:44,y:40}});
   let returned;
   for(let i=0;i<12;i++){
     await page.waitForTimeout(350);
     returned=await canvas.screenshot();
     if(delta(picked,returned)>.08)break;
   }
   fs.writeFileSync(path.join(out,'05b-native-hall-return.png'),returned);
   const hallReturnChanged=delta(picked,returned);
   result.screens.push({screen:'05b-native-hall-return',...stats(returned),changed:hallReturnChanged});
   if(hallReturnChanged<=.08)throw Error('Hall back button did not restore visible map; actor gate not reached');
   await canvas.click({position:{x:297,y:681}});
   await page.waitForTimeout(1200);
   await canvas.click({position:{x:1242,y:151}});
   await page.waitForTimeout(500);
   async function findFarMarker(targetCanvas,targetPage){
     let shot,marker=null;
     for(let i=0;i<4&&!marker;i++){
       const first=await targetCanvas.screenshot();
       await targetPage.waitForTimeout(350);
       shot=await targetCanvas.screenshot();
       marker=stableNativeMarker(PNG.sync.read(first),PNG.sync.read(shot));
     }
     return {shot,marker};
   }
   let pickCanvas=canvas,pickPage=page;
   let {shot:actorBefore,marker}=await findFarMarker(canvas,page);
   fs.writeFileSync(path.join(out,'06-native-disciple-before.png'),actorBefore);
   result.native_disciple_scope='post_hall';
   if(!marker){
     // CI389: the live state can advance after Hall/Warehouse, and all
     // disciples may be in legitimate non-map actions or under the roof.
     // Retry with the real full-map control; never waive a missing expected actor.
     const startOverview=result.native_overview_actors.length;
     await canvas.click({position:{x:48,y:501}});
     for(let i=0;i<10&&result.native_overview_actors.length===startOverview;i++)
       await page.waitForTimeout(350);
     ({shot:actorBefore,marker}=await findFarMarker(canvas,page));
     fs.writeFileSync(path.join(out,'06b-native-full-overview.png'),actorBefore);
     result.native_disciple_scope='post_hall_full_overview';
     if(!marker){
       const proof=result.native_overview_actors.slice(startOverview).at(-1);
       if(!proof||proof.eligible!==0||proof.candidates!==0||proof.visible!==0||proof.far!==0)
         throw Error('Expected native far actor missing after physical overview: '+JSON.stringify(proof));
       // Isolated new browser context, not a reset of the first context's Save.
       // Still require a real visible marker and physical far=true profile pick.
       result.native_disciple_unavailable_after_hall=proof;
       result.native_disciple_scope='fresh_isolated_after_zero_eligible';
       // CI466: the old software-rendered context continued drawing during
       // isolated boot and timed out the screenshot. Its evidence is already
       // saved; close it before opening the next QA context, not its Save.
       await page.context().close();
       pickPage=await browser.newPage({viewport:{width:1280,height:720},deviceScaleFactor:1});
       pickPage.on('console',observeConsole);
       pickPage.on('pageerror',e=>result.faults.push(String(e)));
       pickPage.on('response',r=>{if(r.status()>=400&&/\.(wasm|pck|js)(\?|$)/.test(r.url()))result.faults.push('HTTP '+r.status()+' '+r.url());});
       await pickPage.goto(url,{waitUntil:'domcontentloaded',timeout:90000});
       pickCanvas=pickPage.locator('canvas').first();
       await pickCanvas.waitFor({state:'visible',timeout:90000});
       for(let i=0;i<60;i++){
         await pickPage.waitForTimeout(1000);
         const readyShot=await pickCanvas.screenshot({timeout:30000}),s=stats(readyShot);
         if(s.width===1280&&s.height===720&&s.colors>=90&&s.visible>.75)break;
       }
       ({shot:actorBefore,marker}=await findFarMarker(pickCanvas,pickPage));
       fs.writeFileSync(path.join(out,'06c-native-isolated-disciple-before.png'),actorBefore);
     }
   }
   if(!marker)throw Error('No stable visible native disciple marker in actual canvas');
   result.native_disciple_click=marker;
   const startPicks=result.native_disciple_picks.length;
   await pickCanvas.click({position:{x:marker.x,y:marker.y}});
   let actorAfter,actorChanged=0,panelChanged=0;
   for(let i=0;i<8;i++){
     await pickPage.waitForTimeout(350);
     actorAfter=await pickCanvas.screenshot();
     actorChanged=delta(actorBefore,actorAfter);
     panelChanged=disciplePanelDelta(actorBefore,actorAfter);
     if(result.native_disciple_picks.slice(startPicks).some(t=>/disciple=\s*\S+\s+far=\s*true/.test(t))&&panelChanged>.12)break;
   }
   fs.writeFileSync(path.join(out,'07-native-disciple-pick.png'),actorAfter);
   result.screens.push({screen:'07-native-disciple-pick',...stats(actorAfter),changed:actorChanged,profile_panel_changed:panelChanged});
   if(!result.native_disciple_picks.slice(startPicks).some(t=>/disciple=\s*\S+\s+far=\s*true/.test(t))||panelChanged<=.12)throw Error('Native visible far disciple profile selection not proven: '+JSON.stringify(result.native_disciple_picks));
 }
 // CI400: all four FPS windows passed but the original selected disciple
 // legitimately left the visible map before the delayed Follow click.
 // Complete all functional input/Save reload/pick gates FIRST. Close their
 // QA contexts, then measure a fresh isolated instance of the SAME export.
 // Do not reset production Save, freeze simulation, inject camera state,
 // or run two game instances during the benchmark.
 if(vegR4){
   for(const context of browser.contexts())await context.close();
   page=await browser.newPage({viewport:{width:1280,height:720},deviceScaleFactor:1});
   page.on('console',observeConsole);
   page.on('pageerror',e=>result.faults.push(String(e)));
   page.on('response',r=>{if(r.status()>=400&&/\.(wasm|pck|js)(\?|$)/.test(r.url()))result.faults.push('HTTP '+r.status()+' '+r.url());});
   canvas=page.locator('canvas').first();
   const previousPack=result.veg_r4_pack_activations;
   const drawStart=result.native_environment_draws.length;
   const draw=()=>result.native_environment_draws.slice(drawStart).at(-1);
   const reachedZoom=(start,target)=>result.native_closeups.slice(start).some(t=>{
     const match=t.match(/\bzoom=\s*(\S+)/);
     return match&&Math.abs(Number(match[1])-target)<=1e-6;
   });
   result.native_perf_context='isolated sequential real Web; functional gates completed first';
   await page.goto(url,{waitUntil:'domcontentloaded',timeout:90000});
   const perfMain=await ready('08-perf-main');
   if(result.veg_r4_pack_activations<=previousPack||!draw())throw Error('CI399 vegetation not activated in independent performance context');
   if(measurePerf)await measureZoom(.12,'00-perf-12');
   await canvas.click({position:{x:48,y:501}});
   await page.waitForTimeout(1000);
   const perfWhole=await canvas.screenshot();
   fs.writeFileSync(path.join(out,'08-perf-overview.png'),perfWhole);
   if(delta(perfMain,perfWhole)<=.08)throw Error('Performance overview did not visibly respond');
   let zoomStart=result.native_closeups.length;
   await canvas.click({position:{x:48,y:599}});
   for(let i=0;i<20&&!reachedZoom(zoomStart,1.2);i++)await page.waitForTimeout(300);
   if(!reachedZoom(zoomStart,1.2))throw Error('Performance context did not reach physical 120%');
   if(measurePerf)await measureZoom(1.2,'00-perf-120');
   for(const target of [1.8,2.4]){
     zoomStart=result.native_closeups.length;
     await canvas.click({position:{x:48,y:325}});
     for(let i=0;i<20&&!reachedZoom(zoomStart,target);i++)await page.waitForTimeout(300);
     if(!reachedZoom(zoomStart,target))throw Error('Performance context did not reach physical '+target);
     if(measurePerf)await measureZoom(target,'00-perf-'+Math.round(target*100));
   }
   // The palace asset test is not the disciple test. At full-map zoom
   // the camera can be clamped because the world fits the viewport.
   // Zoom on the registered Hall's actual screen point, then recenter
   // it with bounded physical mouse drags once the camera can pan.
   await canvas.click({position:{x:48,y:501}});
   await page.waitForTimeout(1200);
   const palaceStart=result.native_environment_draws.length;
   const clamp=(v,lo,hi)=>Math.max(lo,Math.min(hi,v));
   const hallScreen=d=>({x:640+(d.hall_center[0]-d.center[0])*d.zoom,y:357+(d.hall_center[1]-d.center[1])*d.zoom});
   for(let i=0;i<64;i++){
     const d=draw();
     if(!d||!d.center||!d.hall_center)throw Error('Native camera registration missing for palace proof');
     const at=hallScreen(d),dx=at.x-640,dy=at.y-357;
     if(d.zoom>=.24&&(Math.abs(dx)>45||Math.abs(dy)>35)){
       await page.mouse.move(640,357);await page.mouse.down();
       await page.mouse.move(640-clamp(dx,-330,330),357-clamp(dy,-155,155),{steps:8});await page.mouse.up();
       await page.waitForTimeout(400);
       // Refresh actual settled camera after the drag, never assume movement.
       const fresh=draw();if(!fresh)throw Error('Palace pan receipt missing');
       if(Math.abs(fresh.zoom-2.4)<1e-6&&Math.hypot(...Object.values(hallScreen(fresh)).map((v,j)=>v-[640,357][j]))<70)break;
     }
     const fresh=draw(),aim=hallScreen(fresh);
     if(Math.abs(fresh.zoom-2.4)<1e-6){
       if(Math.abs(aim.x-640)<=45&&Math.abs(aim.y-357)<=35)break;
       continue;
     }
     await page.mouse.move(clamp(aim.x,150,955),clamp(aim.y,215,620));
     await page.mouse.wheel(0,-120);
     await page.waitForTimeout(330);
   }
   await page.waitForTimeout(1000);
   fs.writeFileSync(path.join(out,'00-web-palace-env-240.png'),await canvas.screenshot());
   const palace=draw();
   const palaceAim=palace&&hallScreen(palace);
   if(!palace||result.native_environment_draws.length<=palaceStart||Math.abs(palace.zoom-2.4)>=1e-6||Math.abs(palaceAim.x-640)>70||Math.abs(palaceAim.y-357)>70||!palace.paths.some(p=>p.startsWith('ground_'))||!palace.paths.some(p=>p==='main_hall_0.png'||p==='living/common_hall.png')||palace.cache_bytes>palace.budget||palace.missing.length)throw Error('No actual palace ground + hall ENV-R1 draw at 240%: '+JSON.stringify(palace));
   result.env_r1_palace_proof=palace;
   const allDraws=result.native_environment_draws.slice(drawStart).filter(d=>d.veg_groups===20);
   if(!allDraws.length||allDraws.some(d=>d.cache_bytes>d.budget||d.reserve_bytes+d.detail_cache_bytes>d.budget||d.missing.length))throw Error('VEG-R4 cache or missing texture failure');
   if(!allDraws.some(d=>d.zoom<.2&&d.veg_low.length>0&&d.veg_hd.length===0))throw Error('New low vegetation not actually submitted at overview');
   if(!allDraws.some(d=>d.zoom>=1.19&&d.veg_hd.length>0))throw Error('New HD vegetation not actually submitted in close view');
   const visible=new Set(allDraws.flatMap(d=>[...d.veg_low,...d.veg_hd]));
   result.veg_r4_actual_drawn_groups=[...visible].sort();
   if(visible.size!==20)throw Error('All twenty new core scenery chunks not actually drawn in full overview: '+visible.size);
   for(const zoom of ['12','120','180','240'])if(!result.perf_by_zoom[zoom])throw Error('Missing measured FPS at '+zoom+'%');
   result.ci392_overview_comparison={baseline_fps:12.1008704659084,current_fps:result.perf_by_zoom['12'].godot.fps,scope:'separate CI SwiftShader runs; not controlled A/B or hardware acceptance'};
   if(artC1){
     const baseline={'12':[18.4141945350416,647760606],'120':[18.0689683333674,477683278],'180':[17.8891820580475,402733462],'240':[18.0128985219773,402733462]};
     const observed=new Set(allDraws.flatMap(d=>[...(d.art_c1_base||[]),...d.paths]));
     result.art_c1_drawn_paths=[...observed].sort();
     if(allDraws.some(d=>d.art_c1_variants!==38||d.art_c1_missing?.length)||!result.art_c1_drawn_paths.some(p=>p.startsWith('ground_'))||!result.art_c1_drawn_paths.some(p=>p.startsWith('living/')))throw Error('ART-C1 registration/draw blocker');
     result.art_c1_perf_comparison={};
     const regressions=[];
     for(const [zoom,[fps,bytes]] of Object.entries(baseline)){
       const s=result.perf_by_zoom[zoom].godot;
       const row={baseline_fps:fps,fps:s.fps,ratio:s.fps/fps,baseline_texture_bytes:bytes,texture_bytes:s.render_texture_memory_bytes};
       result.art_c1_perf_comparison[zoom]=row;
       // Separate software CI runs vary; flag material regressions rather
       // than claiming exact hardware parity. Budget remains hard.
       if(row.ratio<.90||row.texture_bytes==null||row.texture_bytes>bytes+32*1024*1024)regressions.push(zoom);
     }
     if(regressions.length)throw Error('ART-C1 performance regression vs CI402 at '+regressions.join(', '));
   }
 }
 if(result.faults.length)throw Error(result.faults.join(' | '));
 result.verdict='ONEGAME_MAIN_BROWSER_SMOKE_PASS';console.log(result.verdict);
 }catch(e){result.verdict='FAIL';result.reason=String(e);console.error(e);process.exitCode=1;}
 finally{fs.writeFileSync(path.join(out,'result.json'),JSON.stringify(result,null,2));if(browser)await browser.close();}
})();
