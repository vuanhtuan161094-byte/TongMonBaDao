// Run actual existing Studio HTML plus its V3 extension on localhost.
import fs from 'node:fs/promises';
import http from 'node:http';
import {chromium} from 'playwright';
const [studio,extension,pack,out]=process.argv.slice(2);
let html=await fs.readFile(studio,'utf8'),js=await fs.readFile(extension,'utf8');
const idx=html.lastIndexOf('</script>');if(idx<0)throw Error('no studio script');
html=html.slice(0,idx)+'\n'+js+'\n'+html.slice(idx);
const server=http.createServer((q,r)=>{r.setHeader('Content-Type','text/html; charset=utf-8');r.end(html)});
await new Promise(r=>server.listen(0,'127.0.0.1',r));
const browser=await chromium.launch({headless:true});
try{
 const page=await browser.newPage({viewport:{width:1440,height:1000}});
 await page.goto('http://127.0.0.1:'+server.address().port);
 await page.waitForSelector('#v3SourcePack');
 await page.waitForFunction(()=>typeof P!=='undefined'&&P);
 const before=await page.evaluate(()=>JSON.stringify(P));
 await page.locator('#v3SourcePack').setInputFiles(pack);
 await page.waitForFunction(()=>document.querySelector('#v3SourceStatus').textContent.startsWith('VERIFIED'));
 await page.locator('#v3SourceHeight').selectOption('84');
 await page.waitForFunction(()=>{const a=document.querySelector('#v3SourceCanvas').getContext('2d').getImageData(0,0,512,512).data;let lo=512,hi=-1;for(let y=0;y<512;y++)for(let x=0;x<512;x++)if(a[(y*512+x)*4+3]){lo=Math.min(lo,y);hi=Math.max(hi,y);}return hi-lo+1>=82&&hi-lo+1<=86;});
 if(before!==await page.evaluate(()=>JSON.stringify(P)))throw Error('live project mutated');
 await page.locator('#v3SourceCanvas').screenshot({path:out+'/studio_source_84.png'});
 await fs.writeFile(out+'/studio_receipt.json',JSON.stringify({status:'SOURCE_REVIEW_PASS',project_unchanged:true,art_approved:false,runtime_activation:false},null,2));
}finally{await browser.close();server.close();}
