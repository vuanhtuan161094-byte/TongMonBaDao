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
    if(reference){const project=P,key='idle_'+$('dir').value,painted=project.art_profile==='as48-painted-112-v1';const ref=painted?project.master_poses?.[key]:R4_PROJECT.clips[key]?.[0];if(ref?.images?.body){let im=await load(ref.images.body.src);if(g!==generation||P!==project)return;let c=$('editor'),x=ctx(c);x.save();x.globalAlpha=.28;x.drawImage(im,0,0,c.width,c.height);x.restore();}}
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
