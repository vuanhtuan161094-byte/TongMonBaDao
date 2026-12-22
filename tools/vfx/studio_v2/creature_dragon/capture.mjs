import { chromium } from 'playwright';
import { createServer } from 'vite';
import { createHash } from 'node:crypto';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2);
function arg(name, fallback) {
  const index = args.indexOf(name);
  return index >= 0 && args[index + 1] ? args[index + 1] : fallback;
}
const out = path.resolve(arg('--out', '/tmp/tmb-creature-dragon'));
const modelPath = path.join(here, 'public', 'source', 'eastern-dragon.glb');
const expectedSha = '53eac75ba764ec6d8e61db9f98cb6d7220f7f580de69973ebc2b9f684584ea5b';
const duration = 6;
const videoFps = 30;
const sequenceFps = 12;
const sequenceFrames = duration * sequenceFps;
const directions = [0, 45, 90, 135, 180, 225, 270, 315];
const consoleErrors = [];
const pageErrors = [];

await fs.mkdir(out, { recursive: true });
await fs.access(modelPath);
const modelBytes = await fs.readFile(modelPath);
const sourceSha = createHash('sha256').update(modelBytes).digest('hex');
if (sourceSha !== expectedSha) throw new Error('Source GLB SHA-256 mismatch: ' + sourceSha);

const server = await createServer({
  root: here,
  configFile: false,
  logLevel: 'error',
  server: { host: '127.0.0.1', port: 4173, strictPort: true }
});
let browser;
try {
  await server.listen();
  const url = server.resolvedUrls.local[0];
  browser = await chromium.launch({
    headless: true,
    args: [
      '--no-sandbox',
      '--disable-dev-shm-usage',
      '--enable-webgl',
      '--ignore-gpu-blocklist',
      '--use-gl=angle',
      '--use-angle=swiftshader',
      '--disable-gpu-sandbox'
    ]
  });
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 }, deviceScaleFactor: 1 });
  page.on('console', (message) => {
    if (message.type() === 'error') consoleErrors.push(message.text());
  });
  page.on('pageerror', (error) => pageErrors.push(error.stack || error.message));
  const multi = args.includes('--multi-cast');
  const skillcast = multi || args.includes('--skill-cast');
  await page.goto(url + '?capture=1'+(multi?'&multicast=1':skillcast?'&skillcast=1':''), { waitUntil: 'networkidle', timeout: 120000 });
  await page.waitForFunction(() => window.__DRAGON_READY__ === true, null, { timeout: 120000 });
  const info = await page.evaluate(() => window.__DRAGON_INFO__);
  await page.evaluate(t => window.__renderAt(t, 135, 1280, 720, 'rgba'), skillcast?1.25:0.18);
  const diagnostics = await page.evaluate(() => window.__DRAGON_DIAGNOSTICS__());
  await fs.writeFile(path.join(out, 'preflight-diagnostics.json'), JSON.stringify(diagnostics, null, 2) + '\n');
  await fs.writeFile(path.join(out, 'browser-errors.json'), JSON.stringify({ consoleErrors, pageErrors }, null, 2) + '\n');
  await page.screenshot({ path: path.join(out, 'preflight-composite.png'), fullPage: false, omitBackground: false });
  await page.screenshot({ path: path.join(out, 'preflight-alpha.png'), fullPage: false, omitBackground: true });
  console.log('CREATURE_PREFLIGHT', JSON.stringify({ diagnostics, consoleErrors, pageErrors }));
  if (consoleErrors.length || pageErrors.length || diagnostics.base.alphaPixels === 0 || diagnostics.emission.alphaPixels === 0 || diagnostics.composite.alphaPixels === 0 || diagnostics.glError !== 0) {
    throw new Error('Creature WebGL preflight failed: ' + JSON.stringify({ diagnostics, consoleErrors, pageErrors }));
  }
  if (!info || info.bones !== 37) throw new Error('Expected 37 source bones; received ' + (info && info.bones));
  if (!info.clips || info.clips.length !== 5) throw new Error('Expected all five source animation clips');
  if (!info.renderer || !info.renderer.webgl2) throw new Error('WebGL2 is unavailable in the capture browser');

  if(skillcast) {
    // One actual moving cast and one RGBA/emission sequence, with no R5 re-render.
    const raw=path.join(out,'skill_rgba'), em=path.join(out,'skill_emission'), movie=path.join(out,'_cast_movie');
    for(const dir of [raw,em,movie])await fs.mkdir(dir,{recursive:true});
    await page.evaluate(()=>{document.documentElement.style.background='transparent';document.body.style.background='transparent';});
    const timeline=[];
    const castFps=24, count=multi?108:116;
    const reviewFps=multi?60:castFps, steps=count*reviewFps/castFps, motionSamples=[];
    // LCM(60,24)=120: sample the exact union of both clocks. No interpolation,
    // duplicated stage frames, shifted RGBA times or redundant common renders.
    const tickRate=multi?120:castFps, reviewTick=tickRate/reviewFps, exportTick=tickRate/castFps, ticks=count*exportTick;
    let sampledPoses=0, reviewFrames=0;
    const contactLayout=multi?await page.evaluate(()=>window.__MULTI_CONTACT_LAYOUT__(135)):null;
    if(multi){const target=contactLayout[0].contact;const dist=(a,b)=>Math.hypot(...a.map((x,i)=>x-b[i]));if(contactLayout.length!==18||new Set(contactLayout.map(x=>x.profile)).size!==6||new Set(contactLayout.map(x=>JSON.stringify(x.path))).size!==18||contactLayout.some(x=>dist(x.contact,target)>1e-6||dist(x.solvedHead,target)>.02))throw Error('Shared target / distinct curve contract failed');}
    let spatial=null;
    if(multi){
      const starts=contactLayout.map(x=>x.start),angles=contactLayout.map(x=>x.arrivalAzimuth).sort((a,b)=>a-b);
      const maxGap=Math.max(...angles.map((a,i)=>(angles[(i+1)%angles.length]-a+360)%360));
      spatial={maxArrivalAzimuthGapDeg:maxGap,arrivalViews:[...new Set(contactLayout.map(x=>x.arrivalView.kind))],tiers:[...new Set(contactLayout.map(x=>x.tier))],spawnWindowSec:Math.max(...starts)-Math.min(...starts),arrivalViewDotRange:[Math.min(...contactLayout.map(x=>x.arrivalView.dot)),Math.max(...contactLayout.map(x=>x.arrivalView.dot))]};
      await fs.writeFile(path.join(out,'spatial-layout.json'),JSON.stringify({spatial,contactLayout},null,2));
      if(maxGap>45||spatial.arrivalViews.length<4||spatial.tiers.length!==3||spatial.spawnWindowSec>.60)throw Error('360-degree spatial contract failed: '+JSON.stringify(spatial));
    }
    for(let tick=0;tick<ticks;tick++){
      const isReview=tick%reviewTick===0,isExport=tick%exportTick===0;
      if(!isReview&&!isExport)continue;
      const t=tick/tickRate, exportFrame=tick/exportTick;
      await page.evaluate(t=>window.__renderAt(t,135,1280,720,'rgba'),t);
      sampledPoses++;
      if(isExport){
        const stem=String(exportFrame).padStart(4,'0')+'.png';
        await page.screenshot({path:path.join(raw,stem),omitBackground:true,animations:'disabled'});
        if(exportFrame%2===0){
          await page.evaluate(()=>window.__DRAGON_OUTPUT_PASS__('emission'));
          await page.screenshot({path:path.join(em,String(exportFrame/2).padStart(4,'0')+'.png'),omitBackground:true,animations:'disabled'});
        }
        if(exportFrame%6===0)timeline.push(await page.evaluate(m=>m?{...window.__MULTI_DIAGNOSTICS__(),bounds:window.__DRAGON_BOUNDS__()}:window.__SKILL_CAST_DIAGNOSTICS__(),multi));
      }
      if(multi&&isReview){
        motionSamples.push({t,actors:await page.evaluate(()=>window.__MOTION_SAMPLE__())});
        await page.evaluate(()=>window.__DRAGON_OUTPUT_PASS__('stage'));
        await page.screenshot({path:path.join(movie,String(tick/reviewTick).padStart(4,'0')+'.png'),omitBackground:false,animations:'disabled'});
        reviewFrames++;
      }
    }
    let motion=null;
    if(multi){
      const prior=new Map(),angles=[],velocities=[],accels=[];let reversals=0,maxError=0,worstRotation=null;
      for(const frame of motionSamples)for(const a of frame.actors){
        maxError=Math.max(maxError,a.error);
        const old=prior.get(a.id),dt=old?frame.t-old.t:0;
        if(old&&dt>0&&dt<.025){
          const speed=Math.hypot(...a.head.map((x,i)=>x-old.a.head[i]))/dt;
          if(a.life>.35&&old.a.life>.35){
            velocities.push(speed);
            if(old.speed!=null)accels.push(Math.abs(speed-old.speed)/dt);
            if(a.distance<old.a.distance-1e-5)reversals++;
            for(let j=0;j<a.rotations.length;j++){
              const dot=Math.abs(a.rotations[j].reduce((sum,x,k)=>sum+x*old.a.rotations[j][k],0));
              const deg=2*Math.acos(Math.min(1,dot))*180/Math.PI;
              angles.push(deg);
              if(!worstRotation||deg>worstRotation.degrees)worstRotation={degrees:deg,actor:a.id,joint:j,time:frame.t};
            }
          }
          prior.set(a.id,{a,t:frame.t,speed});
        }else prior.set(a.id,{a,t:frame.t});
      }
      const p95=xs=>xs.length?xs.slice().sort((a,b)=>a-b)[Math.floor((xs.length-1)*.95)]:null;
      motion={reviewFps,renderedFrames:reviewFrames,sampledPoses,arcReversals:reversals,maxSegmentError:maxError,headSpeedP95:p95(velocities),headAccelerationP95:p95(accels),boneRotationStepDegP95:p95(angles),boneRotationStepDegMax:angles.reduce((a,b)=>Math.max(a,b),0),worstRotation,status:'diagnostics only; actual motion visual review required'};
      await fs.writeFile(path.join(out,'motion-diagnostics.json'),JSON.stringify(motion,null,2)+'\n');
      if(reviewFrames!==steps||reversals||maxError>.002||!angles.length||angles.some(x=>!Number.isFinite(x))||motion.boneRotationStepDegMax>27)throw Error('Motion continuity diagnostics failed: '+JSON.stringify(motion));
    }
    if(multi){
      const peak=timeline.reduce((a,b)=>b.heads.filter(h=>h.life>.5).length>a.heads.filter(h=>h.life>.5).length?b:a,timeline[0]);
      const strong=peak.heads.filter(h=>h.life>.5);
      const pairDistances=[];
      for(let i=0;i<strong.length;i++)for(let j=i+1;j<strong.length;j++)pairDistances.push(Math.hypot(strong[i].headScreen[0]-strong[j].headScreen[0],strong[i].headScreen[1]-strong[j].headScreen[1]));
      spatial.peakConcurrentStrong=strong.length;
      spatial.peakViewKinds=[...new Set(strong.map(h=>h.view.kind))];
      spatial.peakHeadMinDistancePx=Math.min(...pairDistances);
      spatial.peakHeadPairsUnder24px=pairDistances.filter(d=>d<24).length;
      spatial.activeJointBounds=timeline.filter(t=>t.heads.some(h=>h.life>.5)).map(t=>t.heads.filter(h=>h.life>.5).map(h=>h.jointScreenBounds));
      spatial.silhouetteStatus='projected joints and sampled alpha bounds are diagnostics, not visual approval';
      spatial.actorScales=[...new Set(contactLayout.map(x=>x.actorScale))];
      spatial.sampledActiveMargins=timeline.filter(t=>t.heads.some(h=>h.life>.5)).map(t=>({base:t.bounds.base.margin,emission:t.bounds.emission.margin}));
      await fs.writeFile(path.join(out,'spatial-layout.json'),JSON.stringify({spatial,contactLayout},null,2));
      if(strong.length<16||spatial.peakViewKinds.length<3)throw Error('Concurrent spatial cast contract failed: '+JSON.stringify(spatial));
    }
    // Review movie is a composite of the freshly rendered skill RGBA on a neutral
    // game-scale plate. No old movie, no reference pixels and no fake creature trails.
    if(multi)execFileSync('ffmpeg',['-y','-v','error','-framerate',String(reviewFps),'-i',path.join(movie,'%04d.png'),'-c:v','libx264','-preset','fast','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',path.join(out,'giang_long_skill_1280x720.mp4')],{stdio:'inherit'});
    else execFileSync('ffmpeg',['-y','-v','error','-f','lavfi','-i','color=c=0x26352f:s=1280x720:r=24:d='+((count/castFps).toFixed(4)),'-framerate','24','-i',path.join(raw,'%04d.png'),'-filter_complex','[0:v][1:v]overlay=shortest=1,format=yuv420p','-c:v','libx264','-preset','fast','-crf','18','-movflags','+faststart',path.join(out,'giang_long_skill_1280x720.mp4')],{stdio:'inherit'});
    if(multi){
      const probe=JSON.parse(execFileSync('ffprobe',['-v','error','-select_streams','v:0','-count_frames','-show_entries','stream=width,height,r_frame_rate,nb_read_frames','-of','json',path.join(out,'giang_long_skill_1280x720.mp4')],{encoding:'utf8'})).streams[0];
      if(probe.width!==1280||probe.height!==720||probe.r_frame_rate!=='60/1'||Number(probe.nb_read_frames)!==steps)throw Error('Actual 60 FPS review video contract failed: '+JSON.stringify(probe));
      motion.encodedVideo=probe;
      await fs.writeFile(path.join(out,'motion-diagnostics.json'),JSON.stringify(motion,null,2)+'\n');
    }
    const manifest={status:'RENDERED_SKILL_CAST_PENDING_ART_REVIEW',master:{run:50763802117,artifact:17421681782,sourceSha,alpha:.14,material:'R5 unchanged',castRevision:multi?'R9.2 continuous exact-length temporal follow-through / C2 head clock / 60fps direct WebGL review':'R2 gold energy composition'},direction:135,dragonInstances:multi?18:1,duration:count/castFps,rgba:{fps:24,frames:count,width:1280,height:720},emission:{fps:12,frames:Math.ceil(count/2),width:1280,height:720},timeline,contactLayout,spatial,motion,optics:multi?{anatomicalMask:info.opticalMask,emissionBuffer:'RGBA16F',bloomScales:[2,4,8,16],reviewStage:'separate 3D stone lookdev stage, moving point lights, direct WebGL output; no approved Godot map or native occlusion acceptance',alphaExports:'isolated RGBA and resolved emission, stage excluded'}:null,renderer:info.renderer,browserErrors:consoleErrors,pageErrors,gameplayChanges:false,ownerVisualApproval:false};
    if(consoleErrors.length||pageErrors.length||timeline.some(x=>!x||(multi?x.heads.some(h=>h.maxSegmentError>.002):x.maxSegmentError>.002)))throw Error('Skill cast diagnostics failed');
    await fs.writeFile(path.join(out,'skill-cast-manifest.json'),JSON.stringify(manifest,null,2)+'\n');
    await fs.rm(movie,{recursive:true,force:true});
  } else if (args.includes('--alpha-audition')) {
    const samples = [];
    // Identical actor, timing and camera. The textured stage makes transmission visible.
    await page.evaluate(() => {
      document.documentElement.style.background = '#111c1b';
      document.body.style.background = 'repeating-linear-gradient(135deg,rgba(190,205,170,.13) 0px,rgba(190,205,170,.13) 1px,transparent 1px,transparent 40px),radial-gradient(ellipse at 48% 50%,#5a6044,#263b36 60%,#111c1b)';
    });
    for (const alpha of [0.08, 0.14, 0.20]) {
      const tag = 'alpha-' + Math.round(alpha*100).toString().padStart(2,'0');
      await page.evaluate(a=>window.__SET_SPIRIT_ALPHA__(a), alpha);
      const dir = path.join(out, tag);
      await fs.mkdir(dir,{recursive:true});
      for(let i=0;i<48;i++){
        const time=i/8;
        await page.evaluate(t=>window.__renderAt(t,135,1280,720,'rgba'),time);
        await page.screenshot({path:path.join(dir,String(i).padStart(3,'0')+'.png'),animations:'disabled'});
      }
      execFileSync('ffmpeg',['-y','-v','error','-framerate','8','-i',path.join(dir,'%03d.png'),'-c:v','libx264','-crf','18','-pix_fmt','yuv420p',path.join(out,tag+'.mp4')]);
      for (const [i,t] of [[0,1.25],[1,2.5],[2,4.0],[3,5.5]]) {
        await page.evaluate(t=>window.__renderAt(t,135,1280,720,'rgba'),t);
        await page.screenshot({path:path.join(out,tag+'-stage-'+i+'.png')});
      }
      await page.evaluate(()=>{document.documentElement.style.background='transparent';document.body.style.background='transparent';window.__renderAt(2.5,135,1280,720,'rgba');});
      await page.screenshot({path:path.join(out,tag+'-raw.png'),omitBackground:true});
      const diag = await page.evaluate(()=>window.__DRAGON_DIAGNOSTICS__());
      samples.push({alpha,diag,preview:tag+'.mp4'});
      await page.evaluate(()=>{document.documentElement.style.background='#111c1b';document.body.style.background='repeating-linear-gradient(135deg,rgba(190,205,170,.13) 0px,rgba(190,205,170,.13) 1px,transparent 1px,transparent 40px),radial-gradient(ellipse at 48% 50%,#5a6044,#263b36 60%,#111c1b)';});
      await fs.rm(dir,{recursive:true,force:true});
    }
    await fs.writeFile(path.join(out,'alpha-audition.json'),JSON.stringify({status:'ALPHA_AUDITION_PENDING_VISUAL',sourceSha,samples,consoleErrors,pageErrors,owner_accepted:false},null,2));
    if(consoleErrors.length||pageErrors.length||samples.some(x=>x.diag.glError!==0||!x.diag.base.alphaPixels))throw Error('Alpha audition render failure');
  } else {
  const videoPath = path.join(out, 'eastern_dragon_spectral_1280x720.mp4');
  const reuseVideo = arg('--reuse-video', '');
  let reusedVideoSha = null;
  if (reuseVideo) {
    const bytes = await fs.readFile(reuseVideo);
    reusedVideoSha = createHash('sha256').update(bytes).digest('hex');
    if (reusedVideoSha !== '37c26645d58b74f635b24f9fb92e9cd9991bd1e161e9ba8d2ebc95a8d3836b0c') throw Error('R5 cinematic checksum mismatch');
    await fs.writeFile(videoPath, bytes);
  } else {
  const videoDir = path.join(out, '_video_frames');
  await fs.mkdir(videoDir, { recursive: true });
  await page.setViewportSize({ width: 1280, height: 720 });
  await page.evaluate(() => {
    document.documentElement.style.background = '#060a14';
    document.body.style.background = 'radial-gradient(ellipse at 51% 47%, rgba(255,183,92,.18) 0%, rgba(255,183,92,.055) 22%, transparent 48%), radial-gradient(ellipse at 50% 58%, rgba(56,166,177,.12) 0%, transparent 56%), radial-gradient(ellipse at 17% 18%, rgba(75,115,157,.12) 0%, transparent 34%), radial-gradient(ellipse at 84% 82%, rgba(145,83,42,.09) 0%, transparent 36%), linear-gradient(135deg,#101b2b 0%,#07101c 48%,#030711 100%)';
  });
  for (let i = 0; i < duration * videoFps; i++) {
    const t = i / videoFps;
    await page.evaluate(({ time }) => window.__renderAt(time, 135, 1280, 720, 'rgba'), { time: t });
    await page.screenshot({
      path: path.join(videoDir, String(i).padStart(4, '0') + '.png'),
      fullPage: false,
      omitBackground: false,
      animations: 'disabled'
    });
  }
  execFileSync('ffmpeg', [
    '-y', '-hide_banner', '-loglevel', 'error',
    '-framerate', String(videoFps),
    '-i', path.join(videoDir, '%04d.png'),
    '-c:v', 'libx264', '-preset', 'medium', '-crf', '18',
    '-pix_fmt', 'yuv420p', '-movflags', '+faststart',
    videoPath
  ], { stdio: 'inherit' });
  await fs.rm(videoDir, { recursive: true, force: true });
  }

  await page.setViewportSize({ width: 768, height: 512 });
  await page.evaluate(() => {
    document.documentElement.style.background = 'transparent';
    document.body.style.background = 'transparent';
  });

  // Directional fit gate: sample beginning, hero midpoint and final settle for every
  // world-space heading. The camera remains fixed; the actor must fit without cropping.
  const directionalBounds = [];
  for (const angle of directions) {
    for (const time of [0.18, 1.25, 3.0, 4.5, 5.82]) {
      await page.evaluate(({ time, angle }) => window.__renderAt(time, angle, 768, 512, 'rgba'), { time, angle });
      const bounds = await page.evaluate(() => window.__DRAGON_BOUNDS__());
      const active = time >= 0.8 && time <= 4.75;
      directionalBounds.push({ direction: angle, time, phase: active ? 'active' : 'transition', ...bounds });
      const cropped = [bounds.base,bounds.emission].some(b=>!b.empty && b.margin < 3);
      const missing = active && (bounds.base.empty || bounds.emission.empty);
      if (cropped || missing) {
        const failure = { direction: angle, time, bounds };
        await fs.writeFile(path.join(out, 'direction-fit-failure.json'), JSON.stringify(failure, null, 2) + '\n');
        await page.screenshot({ path: path.join(out, 'direction-fit-failure.png'), fullPage: false, omitBackground: false });
        throw new Error('Directional base/emission silhouette is empty or cropped: ' + JSON.stringify(failure));
      }
    }
  }

  for (const angle of directions) {
    const b=directionalBounds.filter(x=>x.direction===angle);
    const peak=b.find(x=>x.time===3.0), end=b.find(x=>x.time===5.82);
    if (end.base.alphaPixels >= peak.base.alphaPixels*0.25 || end.emission.alphaPixels >= peak.emission.alphaPixels*0.25) throw Error('Dissolution failed at '+angle);
  }

  for (const angle of directions) {
    const tag = 'd' + String(angle).padStart(3, '0');
    const rgbaDir = path.join(out, 'rgba', tag);
    const emissionDir = path.join(out, 'emission', tag);
    await fs.mkdir(rgbaDir, { recursive: true });
    await fs.mkdir(emissionDir, { recursive: true });
    for (let frame = 0; frame < sequenceFrames; frame++) {
      const time = frame / sequenceFps;
      const stem = String(frame).padStart(3, '0') + '.png';
      await page.evaluate(({ time, angle }) => window.__renderAt(time, angle, 768, 512, 'rgba'), { time, angle });
      await page.screenshot({
        path: path.join(rgbaDir, stem),
        fullPage: false,
        omitBackground: true,
        animations: 'disabled'
      });
      await page.evaluate(() => window.__DRAGON_OUTPUT_PASS__('emission'));
      await page.screenshot({
        path: path.join(emissionDir, stem),
        fullPage: false,
        omitBackground: true,
        animations: 'disabled'
      });
    }
  }

  const probe = execFileSync('ffprobe', [
    '-v', 'error', '-select_streams', 'v:0',
    '-show_entries', 'stream=width,height,r_frame_rate,duration',
    '-of', 'json', videoPath
  ], { encoding: 'utf8' });
  const videoInfo = JSON.parse(probe).streams[0];
  if (videoInfo.width !== 1280 || videoInfo.height !== 720) throw new Error('Video dimensions are not 1280x720');
  await fs.writeFile(path.join(out, 'browser-errors.json'), JSON.stringify({ consoleErrors, pageErrors }, null, 2) + '\n');
  if (consoleErrors.length || pageErrors.length) throw new Error('Browser errors occurred during rendering: ' + JSON.stringify({ consoleErrors, pageErrors }));

  const manifest = {
    status: 'THREEJS_RENDERED_PENDING_VISUAL_REVIEW',
    source: {
      title: 'Eastern Dragon',
      author: 'vinish.dev',
      url: 'https://vinish.dev/free-3d-models/dragons',
      license: 'CC BY 4.0',
      license_url: 'https://creativecommons.org/licenses/by/4.0/',
      sha256: sourceSha,
      bytes: modelBytes.length
    },
    authoring: {
      engine: 'Three.js 0.170.0',
      renderer: 'WebGLRenderer / WebGL2',
      renderer_info: info.renderer,
      camera: info.camera,
      skeleton_bones: info.bones,
      bone_chains: info.boneChains,
      material_slots: info.materialSlots,
      embedded_images: info.embeddedImages,
      animation_clips: info.clips,
      ribbons: info.ribbons,
      world_space_directions_degrees: directions,
      camera_rotates_between_directions: false,
      selected_spirit_base_alpha: 0.14,
      audition_reference_run: 50751244782,
      directional_silhouette_bounds: directionalBounds
    },
    outputs: {
      video: { file: path.basename(videoPath), width: videoInfo.width, height: videoInfo.height, fps: videoInfo.r_frame_rate, duration: Number(videoInfo.duration), direction_degrees: 135, reused_source_run: reuseVideo ? 50753570297 : null, reused_sha256: reusedVideoSha },
      rgba: { directory: 'rgba/', width: 768, height: 512, fps: sequenceFps, frames_per_direction: sequenceFrames, directions: directions.length, total_frames: sequenceFrames * directions.length, format: 'PNG RGBA' },
      emission: { directory: 'emission/', width: 768, height: 512, fps: sequenceFps, frames_per_direction: sequenceFrames, directions: directions.length, total_frames: sequenceFrames * directions.length, format: 'PNG RGBA emission mask' }
    },
    acceptance: {
      threejs_render: 'PASS',
      source_sha: 'PASS',
      webgl2: 'PASS',
      video_dimensions: 'PASS',
      browser_errors: 'NONE',
      godot_native: 'PENDING',
      web_game_integration: 'PENDING',
      owner_visual_approval: 'PENDING',
      gameplay_or_save_changes: false
    }
  };
  await fs.writeFile(path.join(out, 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n');
  await fs.writeFile(path.join(out, 'browser-errors.json'), JSON.stringify({ consoleErrors, pageErrors }, null, 2) + '\n');
  console.log(JSON.stringify({ status: manifest.status, video: videoInfo, directions: directions.length, framesPerDirection: sequenceFrames, sourceSha, renderer: info.renderer }, null, 2));
  }
} catch (error) {
  await fs.writeFile(path.join(out, 'browser-errors.json'), JSON.stringify({ consoleErrors, pageErrors }, null, 2) + '\n');
  await fs.writeFile(path.join(out, 'capture-error.txt'), (error.stack || error.message || String(error)) + '\n');
  throw error;
} finally {
  if (browser) await browser.close();
  await server.close();
}
