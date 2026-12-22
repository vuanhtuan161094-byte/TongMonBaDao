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
 await page.goto('http://127.0.0.1:5188/'+(process.argv[3]||'architecture-export.html'));
 await page.waitForFunction(()=>typeof window.exportMasters==='function',{},{timeout:120000});
 const receipt=await page.evaluate(()=>window.exportMasters());
 await page.waitForFunction(()=>true);
 // Download events may be dispatched after evaluate resolves.
 const expected=Number(process.argv[4]||3);
 for(let i=0;i<200 && downloads.length<expected;i++)await new Promise(r=>setTimeout(r,100));
 if(receipt.length!==expected||downloads.length!==expected)throw Error('Expected '+expected+' GLBs, got '+downloads.length);
 await Promise.all(downloads);
 for(const row of receipt){
   const buf=await fs.readFile(path.join(out,row.id+'.glb'));
   if(buf.toString('ascii',0,4)!=='glTF'||buf.length!==row.bytes)throw Error('Invalid GLB '+row.id);
   row.sha256=createHash('sha256').update(buf).digest('hex');
 }
 await fs.writeFile(path.join(out,'source_receipt.json'),JSON.stringify(receipt,null,2));
}finally{await browser.close()}
