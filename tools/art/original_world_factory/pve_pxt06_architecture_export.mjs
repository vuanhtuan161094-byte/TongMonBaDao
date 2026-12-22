import { chromium } from 'playwright';
import fs from 'node:fs/promises';
import path from 'node:path';
import {createHash} from 'node:crypto';
const out=path.resolve(process.argv[2]);
await fs.mkdir(out,{recursive:true});
const browser=await chromium.launch({headless:true,args:['--no-sandbox']});
try{
 const page=await browser.newPage({acceptDownloads:true});
 page.on('pageerror',e=>console.error('PAGE ERROR',e.message));
 const downloads=[];
 page.on('download',d=>downloads.push(d.saveAs(path.join(out,d.suggestedFilename()))));
 const environment=process.argv[3]==='environment-export.html';
 const expected=Number(process.argv[4]||3);
 const offsets=new Map(),completed=new Map();
 if(environment){
   const valid=id=>typeof id==='string'&&/^EM(0[1-9]|1[0-2])$/.test(id);
   await page.exposeFunction('writeMasterChunk',async(id,offset,encoded)=>{
     if(!valid(id)||completed.has(id)||offset!==(offsets.get(id)||0)||typeof encoded!=='string'||encoded.length>350000)throw Error('Invalid transfer '+id+' '+offset);
     const bytes=Buffer.from(encoded,'base64');
     if(!bytes.length||bytes.length>262144)throw Error('Invalid chunk length '+id);
     const target=path.join(out,id+'.glb.part');
     if(offset===0)await fs.writeFile(target,bytes,{flag:'wx'});else await fs.appendFile(target,bytes);
     offsets.set(id,offset+bytes.length);
   });
   await page.exposeFunction('finishMaster',async row=>{
     const id=row.id;
     if(!valid(id)||completed.has(id)||offsets.get(id)!==row.bytes)throw Error('Incomplete master '+id);
     const partial=path.join(out,id+'.glb.part'),buf=await fs.readFile(partial);
     if(buf.length!==row.bytes||buf.toString('ascii',0,4)!=='glTF'||buf.readUInt32LE(4)!==2||buf.readUInt32LE(8)!==buf.length)throw Error('Invalid GLB '+id);
     row.sha256=createHash('sha256').update(buf).digest('hex');
     await fs.rename(partial,path.join(out,id+'.glb'));
     completed.set(id,row);
     await fs.writeFile(path.join(out,'source_receipt.partial.json'),JSON.stringify([...completed.values()],null,2));
     console.log('Saved '+id+' '+buf.length+' bytes '+row.sha256);
   });
 }
 await page.goto('http://127.0.0.1:5188/'+(process.argv[3]||'architecture-export.html'));
 await page.waitForFunction(()=>typeof window.exportMasters==='function',{},{timeout:120000});
 const receipt=await page.evaluate(()=>window.exportMasters());
 if(environment){
   if(receipt.length!==expected||completed.size!==expected||receipt.some(r=>!completed.has(r.id)))throw Error('Expected '+expected+' acknowledged GLBs, got '+completed.size);
 }else{
   for(let i=0;i<200 && downloads.length<expected;i++)await new Promise(r=>setTimeout(r,100));
   if(receipt.length!==expected||downloads.length!==expected)throw Error('Expected '+expected+' GLBs, got '+downloads.length);
   await Promise.all(downloads);
 }
 for(const row of receipt){
   const buf=await fs.readFile(path.join(out,row.id+'.glb'));
   if(buf.toString('ascii',0,4)!=='glTF'||buf.length!==row.bytes)throw Error('Invalid GLB '+row.id);
   row.sha256=createHash('sha256').update(buf).digest('hex');
 }
 await fs.writeFile(path.join(out,'source_receipt.json'),JSON.stringify(receipt,null,2));
 if(environment)await fs.unlink(path.join(out,'source_receipt.partial.json'));
}finally{await browser.close()}
