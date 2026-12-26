const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const {chromium}=require('playwright-core');
const {PNG}=require('pngjs');
(async()=>{
 const out=process.argv[2];
 const single=process.argv[3];
 const url=single?require('node:url').pathToFileURL(single).href:'http://127.0.0.1:8765/';
 const browser=await chromium.launch({executablePath:process.env.CHROME_EXECUTABLE,headless:true,args:['--no-sandbox','--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage']});
 const context=await browser.newContext({viewport:{width:1280,height:720},deviceScaleFactor:1,acceptDownloads:true});
 const page=await context.newPage();
 const errors=[],external=[];
 page.on('pageerror',e=>errors.push(String(e)));
 page.on('console',m=>{if(/SCRIPT ERROR|Parse Error|Failed to load resource|UI_FACTORY approved font missing/i.test(m.text()))errors.push(m.text())});
 await context.route('**/*',async route=>{const u=route.request().url();if(u===url||(!single&&u.startsWith('http://127.0.0.1:8765/'))||u.startsWith('blob:')||u.startsWith('data:')) await route.continue();else{external.push(u);await route.abort();}});
 const ready=async()=>{await page.waitForFunction(()=>window.TMBFactoryState&&typeof window.TMBFactory==='function',{},{timeout:120000});await page.waitForTimeout(350)};
 const state=()=>page.evaluate(()=>{window.TMBFactory('state');return window.TMBFactoryState});
 const call=(...args)=>page.evaluate(args=>window.TMBFactory(...args),args);
 const layer=(s,id)=>s.layers.find(r=>r.id===id);
 // A bridge edit rebuilds the native node tree; wait until Container layout
 // is settled before sending an actual browser pointer event.
 const waitTabLayout=async(count)=>{
   await page.waitForFunction(count=>{
     window.TMBFactory('state');
     const s=window.TMBFactoryState;
     const row=s.layers.find(r=>r.id==='tabs');
     return row&&row.count===count&&s.tab_widths.length===count&&s.tab_widths.every(w=>w>30)&&(count!==3||s.tab_widths.every(w=>w>200));
   },count,{timeout:10000});
   await page.waitForTimeout(350);
 };
 const clickTab=async(index,count)=>{
   await waitTabLayout(count);
   const s=await state(),row=layer(s,'tabs');
   const cx=row.x+s.tab_widths.slice(0,index).reduce((sum,w)=>sum+w+8,0)+s.tab_widths[index]/2;
   const cy=row.y+row.h/2;
   const x=241+0.58*cx,y=123+0.58*cy;
   await page.mouse.move(x,y);
   await page.mouse.click(x,y,{delay:80});
   try{
     await page.waitForFunction(index=>{window.TMBFactory('state');return window.TMBFactoryState.tab_selected===index;},index,{timeout:5000});
   }catch(e){
     await page.screenshot({path:path.join(out,'tab_pointer_failure.png')});
     console.error('TAB_POINTER_FAILURE',JSON.stringify({index,count,x,y,state:await state()}));
     throw e;
   }
 };
 const click=async(x,y)=>{await page.mouse.click(x,y);await page.waitForTimeout(200)};
 const shot=async(name)=>{await page.waitForTimeout(400);const b=await page.screenshot({path:path.join(out,name)});const p=PNG.sync.read(b);assert.equal(p.width,1280);assert.equal(p.height,720);const colors=new Set();for(let y=0;y<720;y+=9)for(let x=0;x<1280;x+=9){const i=(y*1280+x)*4;colors.add(p.data.subarray(i,i+3).toString('hex'))}assert(colors.size>40,'blank render');};
 await page.goto(url,{waitUntil:'domcontentloaded'});await ready();
 let s=await state();assert.match(s.font,/NotoSans-Regular\.ttf$/);assert.match(s.display_font,/Charm-Bold\.ttf$/);
 assert.equal(layer(s,'tabs').count,3);
 await shot('01_factory_native_web.png');
 // Direct pointer input against actual Godot tool chrome and preview.
 await click(100,264);s=await state();assert(layer(s,'card'),'library click failed');
 await click(100,298);s=await state();assert(layer(s,'slot'),'library slot click failed');
 await click(100,127);assert.equal((await state()).selected,'frame');
 const t0=Date.now();await call('edit','alpha',0.72);await page.waitForFunction(()=>window.TMBFactoryState.layers.find(l=>l.id==='frame').alpha===0.72);
 const editLatency=Date.now()-t0;
 await call('edit','w',880);s=await state();assert.equal(layer(s,'frame').w,880);
 await click(315,34);assert.equal(layer(await state(),'frame').w,910);
 await click(397,34);assert.equal(layer(await state(),'frame').w,880);
 await click(620,34); // save B
 await click(549,34);assert.equal(layer(await state(),'frame').alpha,1);
 await click(690,34);assert.equal(layer(await state(),'frame').alpha,0.72);
 await call('select','tabs');await call('edit','count',5);await page.waitForTimeout(300);
 s=await state();assert.equal(layer(s,'tabs').count,5);assert.equal(s.tab_widths.length,5);
 await shot('02_factory_edit_native_web.png');
 await call('edit','count',7);await page.waitForTimeout(250);assert.equal((await state()).tab_widths.length,7);
 await call('edit','count',3);
 await clickTab(1,3);s=await state();assert.equal(s.tab_selected,1,'native preview pointer did not select tab');
 await click(777,34);assert.match((await state()).status,/Đã lưu/);
 const saved=await state();
 await page.reload({waitUntil:'domcontentloaded'});await ready();
 await click(852,34);
 s=await state();assert.deepEqual(s.layers,saved.layers);assert.deepEqual(s.slices,saved.slices);assert.equal(s.tab_selected,saved.tab_selected);
 await clickTab(2,3);s=await state();assert.equal(s.tab_selected,2,'native pointer failed after reload');
 await shot('03_factory_reloaded_native_web.png');
 const [download]=await Promise.all([page.waitForEvent('download',{timeout:15000}),page.mouse.click(1170,34)]);
 await download.saveAs(path.join(out,'native_export.zip'));
 s=await state();assert.match(s.status,/Đã xuất native/);
 assert.deepEqual(errors,[]);assert.deepEqual(external,[]);
 fs.writeFileSync(path.join(out,'factory-receipt.json'),JSON.stringify({scope:'isolated native Godot Web authoring; no game integration',browser:browser.version(),viewport:[1280,720],approved_fonts:[s.font,s.display_font],pointer_library:true,pointer_tabs_after_reload:true,undo_redo:true,ab:true,local_storage_roundtrip:true,tab_counts:[3,5,7],external_requests:external,errors,measured_bridge_edit_ms:editLatency,last_rebuild_cpu_ms:s.edit_ms,web_export:single?'single thread, file:// embedded offline':'single thread, localhost multi-file offline',single_html:!!single,production_efficiency_baseline:'not measured',owner_visual_accepted:false},null,2));
 await browser.close();
 console.log('UI_FACTORY_CHROMIUM_PASS');
})().catch(e=>{console.error(e);process.exit(1)});
