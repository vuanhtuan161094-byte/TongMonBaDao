// Studio V3 motion review extension. Append inside the existing Studio script.
// Reference and locks are editor-only; never enter composite() or the exported atlas.
(() => {
  const panel=document.createElement('div'); panel.className='section';
  panel.innerHTML='<h2>04 · Motion review V3</h2><div class="row"><button id="v3Ref">Overlay master</button><button id="v3Audit">Review clip</button></div><label><input type="checkbox" id="v3Lock" checked> Khóa vùng nhận diện</label><label>Pose <input id="v3Pose" style="width:140px"></label><div id="v3Report" class="status"></div>';
  document.querySelector('main').append(panel);
  let reference=false, generation=0;
  function reviewMeta(f){const m=f?.review??{};return {...m,identity_rects:Array.isArray(m.identity_rects)?m.identity_rects:[],pose:m.pose??'unreviewed'};}
  const originalEdit=$('editor').onpointerdown;
  $('editor').onpointerdown=async e=>{
    if($('v3Lock').checked && (tool==='pencil'||tool==='eraser')){
      const b=$('editor').getBoundingClientRect(),x=Math.floor((e.clientX-b.left)*P.size/b.width),y=Math.floor((e.clientY-b.top)*P.size/b.height);
      if(reviewMeta(frame()).identity_rects.some(r=>x>=r[0]&&y>=r[1]&&x<r[0]+r[2]&&y<r[1]+r[3])){say('Vùng nhận diện đã khóa');return;}
    }
    return originalEdit(e);
  };
  const oldRender=render;
  render=async function(){
    let g=++generation; await oldRender(); if(g!==generation)return;
    $('v3Pose').value=reviewMeta(frame()).pose;
    if(reference){const project=P,key='idle_'+$('dir').value,painted=paintedProfile(project);const ref=painted?project.master_poses?.[key]:R4_PROJECT.clips[key]?.[0];if(ref?.images?.body){let im=await load(ref.images.body.src);if(g!==generation||P!==project)return;let c=$('editor'),x=ctx(c);x.save();x.globalAlpha=.28;x.drawImage(im,0,0,c.width,c.height);x.restore();}}
  };
  $('v3Ref').onclick=()=>{reference=!reference;$('v3Ref').classList.toggle('active',reference);render();};
  $('v3Pose').onchange=()=>{let f=frame();if(f){pushUndo();f.review={...reviewMeta(f),pose:$('v3Pose').value};refresh();}};
  window.motionReview=async()=>{
    let out=[],prev=null,base=null;
    for(const [i,f] of clip().entries()){
      let cv=await composite(f),s=stats(cv),foot=f.sockets.foot??null;
      if(i===0)base=foot;
      let changed=0;if(prev)for(let p=0;p<s.data.length;p+=4){if(s.data[p]!==prev[p]||s.data[p+1]!==prev[p+1]||s.data[p+2]!==prev[p+2]||s.data[p+3]!==prev[p+3])changed++;}
      out.push({index:i,pose:reviewMeta(f).pose,duration_ms:f.ms,bbox:s.bbox,semi:s.semi,opaque:s.opaque,foot,root_drift:foot&&base?Math.abs(foot[0]-base[0])+Math.abs(foot[1]-base[1]):null,edge_touch:!s.bbox||s.bbox[0]<1||s.bbox[1]<1||s.bbox[2]>P.size-1||s.bbox[3]>P.size-1,changed_pixels:changed});prev=s.data;
    }
    $('v3Report').textContent=out.map(r=>`#${r.index+1} ${r.pose} · ${r.duration_ms}ms · alpha ${r.semi} · root ${r.root_drift} · diff ${r.changed_pixels}${r.edge_touch?' · EDGE':''}`).join('\n');
    return out;
  };
  $('v3Audit').onclick=guard(window.motionReview);if(P)refresh();
})();

// Existing V3 extension: isolated source review, never touches P, clips, atlas or approved profiles.
(() => {
  const panel=document.createElement('section');panel.className='section';
  panel.innerHTML='<h2>05 · 3D source review (candidate only)</h2><p>Read-only Three.js evidence · Not animation or an approved master.</p><input type="file" id="v3SourcePack" accept=".json,application/json"><select id="v3SourcePick"></select><select id="v3SourceHeight"><option value="512">Original</option><option>70</option><option>84</option><option>100</option><option>120</option></select><div id="v3SourceStatus" class="status"></div><canvas id="v3SourceCanvas" width="512" height="512" style="max-width:100%;background:#26312f"></canvas>';
  document.querySelector('main').append(panel);
  const el=id=>document.getElementById(id);
  let items=[],version=0;
  const status=msg=>el('v3SourceStatus').textContent=msg;
  async function show(){
    const i=items[Number(el('v3SourcePick').value)], cv=el('v3SourceCanvas');if(!i)return;
    const gen=++version,img=await createImageBitmap(i.blob);if(gen!==version){img.close();return;}
    const c=cv.getContext('2d');c.clearRect(0,0,512,512);c.imageSmoothingEnabled=true;c.imageSmoothingQuality='high';
    const s=Number(el('v3SourceHeight').value);
    if(s===512)c.drawImage(img,0,0);else{
      const tmp=document.createElement('canvas');tmp.width=tmp.height=512;const t=tmp.getContext('2d',{willReadFrequently:true});t.drawImage(img,0,0);
      const a=t.getImageData(0,0,512,512).data;let x0=512,y0=512,x1=0,y1=0;
      for(let y=0;y<512;y++)for(let x=0;x<512;x++)if(a[(y*512+x)*4+3]){x0=Math.min(x,x0);y0=Math.min(y,y0);x1=Math.max(x,x1);y1=Math.max(y,y1);}
      if(x0>x1)throw Error('empty silhouette');const h=y1-y0+1,w=x1-x0+1,sw=w*s/h;
      c.drawImage(img,x0,y0,w,h,(512-sw)/2,430-s,sw,s);
    }
    img.close();status('VERIFIED candidate only | '+i.file+' | '+i.view+' | '+i.preset+' | '+i.sha256.slice(0,12));
  }
  async function read(file){
    ++version;items=[];el('v3SourcePick').replaceChildren();el('v3SourceCanvas').getContext('2d').clearRect(0,0,512,512);
    if(!file||file.size>16000000)throw Error('Invalid pack size');
    const p=JSON.parse(await file.text());
    if(p.schema!=='tmb-character-source-review-v1'||p.master_approved!==false||p.runtime_activation!==false||!Array.isArray(p.items)||p.items.length<1||p.items.length>60)throw Error('Invalid candidate pack');
    const verified=[];
    for(const row of p.items){
      if(!/^[a-f0-9]{64}$/.test(row.sha256)||!/^[a-f0-9]{64}$/.test(row.source_sha256)||typeof row.file!=='string'||!row.file.endsWith('.png')||typeof row.png_b64!=='string')throw Error('Invalid candidate item');
      const bytes=Uint8Array.from(atob(row.png_b64),c=>c.charCodeAt(0));
      const digest=[...new Uint8Array(await crypto.subtle.digest('SHA-256',bytes))].map(x=>x.toString(16).padStart(2,'0')).join('');
      if(digest!==row.sha256||bytes[0]!==137||bytes[1]!==80)throw Error('PNG hash mismatch');
      const blob=new Blob([bytes],{type:'image/png'}),img=await createImageBitmap(blob);
      if(img.width!==512||img.height!==512){img.close();throw Error('Unexpected canvas');}img.close();verified.push({...row,blob});
    }
    items=verified;
    items.forEach((x,i)=>{const o=document.createElement('option');o.value=String(i);o.textContent=x.file;el('v3SourcePick').append(o);});
    await show();
  }
  el('v3SourcePack').onchange=()=>read(el('v3SourcePack').files[0]).catch(e=>status('REJECTED: '+e.message));
  el('v3SourcePick').onchange=()=>show().catch(e=>status('REJECTED: '+e.message));
  el('v3SourceHeight').onchange=()=>show().catch(e=>status('REJECTED: '+e.message));
})();
