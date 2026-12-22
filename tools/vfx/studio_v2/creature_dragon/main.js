import * as THREE from 'three';
import { clone as cloneSkeleton } from 'three/addons/utils/SkeletonUtils.js';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';

const DURATION = 6.0;
const CAPTURE_MODE = new URLSearchParams(location.search).has('capture');
const MULTI = new URLSearchParams(location.search).has('multicast');
const CAST_MODE = MULTI || new URLSearchParams(location.search).has('skillcast');
const MULTI_DURATION = 4.50;
const MULTI_ACTOR_SECONDS = 3.65;
let activeActor=null, activePass=0;
const actors=[];
const canvas = document.querySelector('#stage');
const statusEl = document.querySelector('#status');
const clipSelect = document.querySelector('#clip-select');
const directionSelect = document.querySelector('#direction-select');

const renderer = new THREE.WebGLRenderer({
  canvas,
  alpha: true,
  antialias: true,
  preserveDrawingBuffer: true,
  powerPreference: 'high-performance'
});
renderer.setPixelRatio(1);
renderer.setSize(1280, 720, false);
renderer.outputColorSpace = THREE.SRGBColorSpace;
renderer.toneMapping = THREE.NoToneMapping;
renderer.setClearColor(0x000000, 0);

const scene = new THREE.Scene();
scene.background = null;

const camera = new THREE.OrthographicCamera(-8, 8, 4.5, -4.5, 0.1, 120);
const CAMERA_AZIMUTH = THREE.MathUtils.degToRad(45);
const CAMERA_ELEVATION = THREE.MathUtils.degToRad(31.3);
const CAMERA_DISTANCE = 28;
camera.position.set(
  Math.sin(CAMERA_AZIMUTH) * Math.cos(CAMERA_ELEVATION) * CAMERA_DISTANCE,
  Math.sin(CAMERA_ELEVATION) * CAMERA_DISTANCE,
  Math.cos(CAMERA_AZIMUTH) * Math.cos(CAMERA_ELEVATION) * CAMERA_DISTANCE
);
camera.lookAt(0, 0, 0);
if(MULTI){
  const offset=new THREE.Vector3(4.0,1.7,0).applyQuaternion(camera.quaternion);
  camera.position.add(offset);
}
camera.updateMatrixWorld(true);

const pmrem = new THREE.PMREMGenerator(renderer);
scene.environment = pmrem.fromScene(new RoomEnvironment(), 0.04).texture;
pmrem.dispose();

scene.add(new THREE.HemisphereLight(0xffe7c0, 0x121a2a, 1.25));

const keyLight = new THREE.DirectionalLight(0xffd49a, 3.1);
keyLight.position.set(-7, 11, 8);
scene.add(keyLight);

const fillLight = new THREE.DirectionalLight(0x8ca9c8, 1.35);
fillLight.position.set(8, 4, -7);
scene.add(fillLight);

const rimLight = new THREE.PointLight(0xffa63c, 18, 28, 2);
rimLight.position.set(-4, 5, -5);
scene.add(rimLight);

const baseTarget = new THREE.WebGLRenderTarget(1280, 720, {
  format: THREE.RGBAFormat,
  type: THREE.UnsignedByteType,
  depthBuffer: true,
  stencilBuffer: false,
  minFilter: THREE.LinearFilter,
  magFilter: THREE.LinearFilter
});
const emissionTarget = new THREE.WebGLRenderTarget(1280, 720, {
  format: THREE.RGBAFormat,
  type: THREE.UnsignedByteType,
  depthBuffer: true,
  stencilBuffer: false,
  minFilter: THREE.LinearFilter,
  magFilter: THREE.LinearFilter
});


// R8.3: HDR only in the multicast authoring branch. Preserve original R5 targets,
// and resolve radiance into the existing byte emission target for PNG/gate compatibility.
const hdrEmission = MULTI ? new THREE.WebGLRenderTarget(1280,720,{type:THREE.HalfFloatType,depthBuffer:true,minFilter:THREE.LinearFilter,magFilter:THREE.LinearFilter}) : null;
const bloomPyramid = MULTI ? [2,4,8,16].map(n=>new THREE.WebGLRenderTarget(1280/n,720/n,{type:THREE.HalfFloatType,depthBuffer:false,minFilter:THREE.LinearFilter,magFilter:THREE.LinearFilter})) : [];
const opticalScene = new THREE.Scene();
const opticalCamera = new THREE.OrthographicCamera(-1,1,1,-1,0,2);
opticalCamera.position.z=1;
const opticalMaterial = new THREE.ShaderMaterial({
  uniforms:{uInput:{value:null},uTexel:{value:new THREE.Vector2()},uResolve:{value:0}},
  vertexShader:'varying vec2 vUv;void main(){vUv=uv;gl_Position=vec4(position.xy,0.,1.);}',
  fragmentShader:'varying vec2 vUv;uniform sampler2D uInput;uniform vec2 uTexel;uniform float uResolve;void main(){vec4 q=texture2D(uInput,vUv);if(uResolve>.5){float p=max(q.r,max(q.g,q.b));gl_FragColor=vec4(q.rgb/(1.+max(0.,p-1.)),clamp(q.a,0.,1.));return;}vec4 b=q*4.;for(int i=-1;i<=1;i++){for(int j=-1;j<=1;j++){if(i!=0||j!=0){float w=(i==0||j==0)?2.:1.;b+=texture2D(uInput,vUv+vec2(float(i),float(j))*uTexel*1.6)*w;}}}gl_FragColor=b/16.;}',
  depthTest:false,depthWrite:false,blending:THREE.NoBlending,toneMapped:false
});
opticalScene.add(new THREE.Mesh(new THREE.PlaneGeometry(2,2),opticalMaterial));
function resolveOptical(){
  if(!MULTI)return;
  const u=opticalMaterial.uniforms;
  u.uInput.value=hdrEmission.texture;u.uResolve.value=1;
  renderer.setRenderTarget(emissionTarget);renderer.clear();renderer.render(opticalScene,opticalCamera);
  u.uResolve.value=0;
  let src=hdrEmission;
  for(const dst of bloomPyramid){
    u.uInput.value=src.texture;u.uTexel.value.set(1/src.width,1/src.height);
    renderer.setRenderTarget(dst);renderer.clear();renderer.render(opticalScene,opticalCamera);src=dst;
  }
}
// Real 3D neutral stone lookdev stage, not the game's approved map. Isolated from
// transparent VFX exports. Four moving point lights and a contact light illuminate
// the stage through MeshStandardMaterial rather than painting light over a movie.
const stageTarget=MULTI?new THREE.WebGLRenderTarget(1280,720,{depthBuffer:true}):null;
const stageScene=new THREE.Scene(),stageLights=[];
let stageImpact=null,stageCharge=null,sharedImpact=null;
if(MULTI){
  stageScene.background=new THREE.Color(0x172420);
  stageScene.add(new THREE.HemisphereLight(0xb6c6db,0x302921,1.18));
  const moon=new THREE.DirectionalLight(0xc2d6ef,1.22);moon.position.set(-9,14,7);stageScene.add(moon);
  const tile=document.createElement('canvas');tile.width=512;tile.height=512;
  const ctx=tile.getContext('2d');ctx.fillStyle='#454d45';ctx.fillRect(0,0,512,512);
  let seed=193;const rng=()=>{seed=(1664525*seed+1013904223)>>>0;return seed/4294967296;};
  for(let y=0;y<4;y++)for(let x=0;x<4;x++){
    const n=61+Math.floor(rng()*16);ctx.fillStyle='rgb('+n+','+(n+6)+','+(n+2)+')';
    ctx.fillRect(x*128+2,y*128+2,124,124);
    ctx.strokeStyle='rgba(180,174,145,.15)';ctx.strokeRect(x*128+4,y*128+4,120,120);
  }
  for(let i=0;i<11000;i++){const x=rng()*512,y=rng()*512;ctx.fillStyle=rng()>.5?'rgba(197,190,159,.09)':'rgba(12,17,14,.09)';ctx.fillRect(x,y,1+rng()*3,1+rng()*2);}
  const texture=new THREE.CanvasTexture(tile);texture.colorSpace=THREE.SRGBColorSpace;texture.wrapS=texture.wrapT=THREE.RepeatWrapping;texture.repeat.set(21,21);texture.anisotropy=4;
  const floor=new THREE.Mesh(new THREE.PlaneGeometry(84,84),new THREE.MeshStandardMaterial({map:texture,roughness:.86,metalness:.02}));
  floor.rotation.x=-Math.PI/2;floor.position.y=-1.91;stageScene.add(floor);
  const stone=new THREE.MeshStandardMaterial({color:0x434c45,roughness:.94});
  for(let i=0;i<12;i++){
    const phi=i*Math.PI/6,block=new THREE.Mesh(new THREE.BoxGeometry(2.1,.43,1.45),stone);
    block.position.set(Math.cos(phi)*15,-1.69,Math.sin(phi)*15);block.rotation.y=-phi;stageScene.add(block);
  }
  for(let i=0;i<4;i++){const light=new THREE.PointLight(0xffa43e,0,9,2);stageScene.add(light);stageLights.push(light);}
  stageImpact=new THREE.PointLight(0xffb44a,0,20,2);stageCharge=new THREE.PointLight(0xffa141,0,9,2);stageScene.add(stageImpact,stageCharge);
}
function updateOpticalStage(time){
  if(!MULTI)return;
  const active=actors.filter(a=>a.root.visible&&a.rig.last&&a.life>.02);
  for(let i=0;i<stageLights.length;i++){
    const subset=active.filter(a=>a.id%4===i),light=stageLights[i];
    light.intensity=0;if(!subset.length)continue;
    const center=new THREE.Vector3();let weight=0;
    for(const a of subset){center.addScaledVector(new THREE.Vector3(...a.rig.last.head),a.life);weight+=a.life;}
    center.divideScalar(Math.max(.01,weight));light.position.copy(center);light.position.y=Math.max(-.95,center.y);
    light.intensity=Math.min(43,weight*8.5);
  }
  const a=actors[0],contact=a?.curveCache?.result?.contact;
  if(contact){
    stageImpact.position.copy(contact);stageImpact.position.y=-.65;
    const beat=impactBeat(time);
    stageImpact.position.y=-.40+.55*beat.pulse;
    stageImpact.intensity=28*beat.feed*(1-smoothstep(-.05,.09,beat.age))+142*beat.pulse+48*beat.residue;
    const origin=a.curveCache.result.at(0,0,.7);stageCharge.position.copy(origin);
    stageCharge.intensity=45*smoothstep(0,.22,time)*(1-smoothstep(.9,1.6,time));
  }
}

const postScene = new THREE.Scene();
const postCamera = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 2);
postCamera.position.z = 1;
const postMaterial = new THREE.ShaderMaterial({
  uniforms: {
    uBase: { value: baseTarget.texture },
    uEmission: { value: emissionTarget.texture },
    uResolution: { value: new THREE.Vector2(1280, 720) },
    uMode: { value: 0 },
    uMultiFinish: { value: MULTI ? 1 : 0 },
    uHDR:{value:hdrEmission?.texture??emissionTarget.texture},
    uBloomMid:{value:bloomPyramid[1]?.texture??emissionTarget.texture},
    uBloomWide:{value:bloomPyramid[3]?.texture??emissionTarget.texture},
    uStage:{value:stageTarget?.texture??baseTarget.texture}
  },
  vertexShader: `
    varying vec2 vUv;
    void main() {
      vUv = uv;
      gl_Position = vec4(position.xy, 0.0, 1.0);
    }
  `,
  fragmentShader: `
    uniform sampler2D uBase;
    uniform sampler2D uEmission;
    uniform vec2 uResolution;
    uniform float uMode;
    uniform float uMultiFinish;
    uniform sampler2D uHDR,uBloomMid,uBloomWide,uStage;
    varying vec2 vUv;
    void main() {
      vec2 px = 1.0 / uResolution;
      vec4 base = texture2D(uBase, vUv);
      vec4 e0 = texture2D(uEmission, vUv);
      vec4 e1 = texture2D(uEmission, vUv + vec2(px.x * 1.5, 0.0));
      vec4 e2 = texture2D(uEmission, vUv - vec2(px.x * 1.5, 0.0));
      vec4 e3 = texture2D(uEmission, vUv + vec2(0.0, px.y * 1.5));
      vec4 e4 = texture2D(uEmission, vUv - vec2(0.0, px.y * 1.5));
      vec4 e5 = texture2D(uEmission, vUv + vec2(px.x * 4.0, px.y * 2.0));
      vec4 e6 = texture2D(uEmission, vUv - vec2(px.x * 4.0, px.y * 2.0));
      vec4 e7 = texture2D(uEmission, vUv + vec2(px.x * 8.0, -px.y * 5.0));
      vec4 e8 = texture2D(uEmission, vUv - vec2(px.x * 8.0, -px.y * 5.0));
      vec3 bloom = e0.rgb * 0.28
        + (e1.rgb + e2.rgb + e3.rgb + e4.rgb) * 0.11
        + (e5.rgb + e6.rgb) * 0.075
        + (e7.rgb + e8.rgb) * 0.045;
      float bloomAlpha = max(e0.a, max(max(e1.a,e2.a), max(max(e3.a,e4.a), max(max(e5.a,e6.a), max(e7.a,e8.a)))));
      if (uMode > 0.5 && uMode < 1.5) {
        vec3 emission = e0.rgb / max(e0.a, 0.001);
        if(uMultiFinish > .5) emission *= vec3(1.0,.89,.61);
        gl_FragColor = vec4(emission, e0.a);
      } else {
        float alpha = max(base.a, min(1.0, max(e0.a*0.82, bloomAlpha * 0.34)));
        vec3 color = (base.rgb + e0.rgb * 0.46 + bloom * 0.34) / max(alpha, 0.001);
        color = color / (vec3(1.0) + color * 0.12);
        if(uMultiFinish > .5) {
          // Preserve R5 spectral coverage; warm ONLY the multi-cast output, with
          // soft shoulder rather than an opaque white additive plate.
          vec4 hot=texture2D(uHDR,vUv),mid=texture2D(uBloomMid,vUv),wide=texture2D(uBloomWide,vUv);
          // Keep the hot anatomical edge, but attenuate diffuse halo where
          // many translucent bodies overlap. Preserve the mid/wide HDR pyramid.
          float crowd=smoothstep(.42,.91,base.a);
          vec3 radiance=base.rgb*1.08+hot.rgb*.23+bloom*.045+mid.rgb*mix(.19,.055,crowd)+wide.rgb*mix(.17,.032,crowd);
          alpha=clamp(max(base.a,max(hot.a*.61,bloomAlpha*.10))+mid.a*.045+wide.a*.035,0.,.95);
          color=radiance/max(alpha,.001);
          float peak=max(color.r,max(color.g,color.b));
          color*=mix(vec3(1.,.89,.76),vec3(1.,.98,.90),smoothstep(.55,2.6,peak));
          peak=max(color.r,max(color.g,color.b));
          color/=1.+1.12*max(0.,peak-1.);
          if(uMode>1.5){color=mix(texture2D(uStage,vUv).rgb,color,alpha);alpha=1.;}
        }
        gl_FragColor = vec4(color, alpha);
      }
      #include <colorspace_fragment>
    }
  `,
  transparent: true,
  depthWrite: false,
  toneMapped: false
});
postScene.add(new THREE.Mesh(new THREE.PlaneGeometry(2, 2), postMaterial));

let spiritAlpha = 0.14;
window.__SET_SPIRIT_ALPHA__ = (alpha) => { if (![0.08, 0.14, 0.20].includes(alpha)) throw Error('Unknown audition alpha'); spiritAlpha = alpha; };
let spectralUniforms = [];
let ribbonSystems = [];
let particleSystem = null;
let modelRoot = null;
let modelScene = null;
let mixer = null;
let actions = {};
let clipsByName = {};
let boneMap = new Map();
let chains = {};
let pathCurve = null;
let currentDirection = 45;
let currentClip = 'cinematic';
let lastSize = '';
let rendererInfo = {};

function smoothstep(a, b, x) {
  const t = THREE.MathUtils.clamp((x - a) / (b - a), 0, 1);
  return t * t * (3 - 2 * t);
}

function setCameraSize(width, height) {
  const key = width + 'x' + height;
  if (lastSize === key && renderer.domElement.width === width && renderer.domElement.height === height) return;
  lastSize = key;
  renderer.setSize(width, height, false);
  baseTarget.setSize(width, height);
  emissionTarget.setSize(width, height);
  if(MULTI){hdrEmission.setSize(width,height);stageTarget.setSize(width,height);bloomPyramid.forEach((target,i)=>target.setSize(Math.ceil(width/2**(i+1)),Math.ceil(height/2**(i+1))));}
  const aspect = width / height;
  const frustumHeight = MULTI ? 23.0 : CAST_MODE ? 12.5 : (aspect >= 1.7 ? 7.8 : 13.0);
  camera.left = -frustumHeight * aspect * 0.5;
  camera.right = frustumHeight * aspect * 0.5;
  camera.top = frustumHeight * 0.5;
  camera.bottom = -frustumHeight * 0.5;
  camera.updateProjectionMatrix();
  postMaterial.uniforms.uResolution.value.set(width, height);
}


// R8.4: anatomy-aware optical focus from the original skin weights.
// The GLB on disk, bone positions, animation, and curve solver remain immutable.
const opticalMaskGeometries = new WeakSet();
const opticalMaskStats = {geometries:0, vertices:0, headVertices:0, neckVertices:0};
function attachOpticalFocus(mesh){
  if(!MULTI||!mesh.isSkinnedMesh)return;
  const g=mesh.geometry;
  if(opticalMaskGeometries.has(g))return;
  const si=g.getAttribute('skinIndex'),sw=g.getAttribute('skinWeight');
  if(!si||!sw)throw Error('Optical focus requires source skin weights');
  const boneFocus=mesh.skeleton.bones.map(b=>{
    for(let node=b;node&&node.isBone;node=node.parent){
      if(node.name==='Head')return 1;
      if(node.name==='Neck4')return .38;
      if(node.name==='Neck3')return .10;
      // Other chains must not inherit neck focus from the torso.
      if(node.name==='Neck2'||node.name==='Chest'||node.name==='Hips')break;
    }
    return 0;
  });
  const values=new Float32Array(si.count), tailValues=new Float32Array(si.count);
  const tailWeights=mesh.skeleton.bones.map(b=>{for(let n=b;n&&n.isBone;n=n.parent){const match=/^Tail(\d+)$/.exec(n.name);if(match)return Math.min(1,Number(match[1])/7);}return 0;});
  const getters=['getX','getY','getZ','getW'];
  for(let i=0;i<si.count;i++){
    let focus=0,tail=0;
    for(const key of getters){const index=si[key](i),weight=sw[key](i);focus+=(boneFocus[index]??0)*weight;tail+=(tailWeights[index]??0)*weight;}
    tailValues[i]=THREE.MathUtils.clamp(tail,0,1);
    values[i]=THREE.MathUtils.clamp(focus,0,1);
    if(values[i]>.65)opticalMaskStats.headVertices++;
    else if(values[i]>.04)opticalMaskStats.neckVertices++;
  }
  g.setAttribute('aOpticalFocus',new THREE.BufferAttribute(values,1));
  g.setAttribute('aOpticalTail',new THREE.BufferAttribute(tailValues,1));
  opticalMaskStats.geometries++;opticalMaskStats.vertices+=values.length;
  opticalMaskGeometries.add(g);
}

function makeSpectralMaterial(source) {
  // The source GLB remains immutable. A derived spirit surface deliberately changes coverage.
  const material = source.clone();
  material.transparent = true;
  material.depthWrite = false;
  material.side = THREE.FrontSide;
  material.alphaTest = 0;
  const ownUniforms=spectralUniforms, ownActor=activeActor;
  material.onBeforeCompile = (shader) => {
    shader.uniforms.uSpectralTime = { value: ownActor?.time ?? 0 };
    shader.uniforms.uSpiritAlpha = { value: spiritAlpha };
    shader.uniforms.uSpiritLife = { value: ownActor?.life ?? 1 };
    if(MULTI)shader.uniforms.uOpticalTier={value:ownActor?.tier??0};
    shader.uniforms.uEmissionPass = { value: activePass };
    ownUniforms.push(shader.uniforms);
    shader.vertexShader = shader.vertexShader.replace(
      '#include <common>', '#include <common>\nvarying vec3 vSpiritRest;'+(MULTI?'\nattribute float aOpticalFocus; attribute float aOpticalTail; varying float vOpticalFocus; varying float vOpticalTail;':'')
    ).replace('#include <begin_vertex>', '#include <begin_vertex>\nvSpiritRest = position;'+(MULTI?'\nvOpticalFocus=aOpticalFocus;vOpticalTail=aOpticalTail;':''));
    shader.fragmentShader = shader.fragmentShader.replace(
      '#include <common>',
      '#include <common>\nuniform float uSpectralTime;\nuniform float uSpiritAlpha;\nuniform float uSpiritLife;\nuniform float uEmissionPass;\nvarying vec3 vSpiritRest;'+(MULTI?'\nvarying float vOpticalFocus; varying float vOpticalTail; uniform float uOpticalTier;':'')
    );
    shader.fragmentShader = shader.fragmentShader.replace(
      '#include <emissivemap_fragment>',
      [
        '#include <emissivemap_fragment>',
        'float face = clamp(dot(normalize(normal), normalize(vViewPosition)), 0.0, 1.0);',
        'float rim = pow(1.0-face, 4.2);',
        'vec3 p = vSpiritRest;',
        'float phase = p.z*1.65 - uSpectralTime*4.0;',
        'float warp = sin(p.x*8.0+p.y*6.0+phase*0.38)*0.55 + sin(p.y*13.0-p.z*3.5)*0.24;',
        'float threads = pow(0.5+0.5*sin(p.x*12.0+p.y*9.0+phase+warp), 12.0);',
        'float fine = pow(0.5+0.5*sin(p.z*2.8+p.x*15.0-p.y*12.0-uSpectralTime*5.2+warp), 23.0);',
        'float hairline = pow(0.5+0.5*sin(p.z*4.2-p.x*24.0+p.y*21.0-uSpectralTime*6.5+warp*2.1), 32.0);',
        'float breakup = 0.5+0.5*sin(p.z*3.2+p.x*4.1+p.y*5.2+sin(p.z*9.0)*0.8);',
        'float dissolve = smoothstep(0.0,0.28,uSpiritLife-breakup*0.72);',
        MULTI?'float life = uSpiritLife*mix(1.,dissolve,1.-smoothstep(.12,.82,uSpiritLife));':'float life = uSpiritLife*dissolve;',
        'float textureDetail = clamp(dot(diffuseColor.rgb, vec3(0.2126,0.7152,0.0722)),0.0,1.0);',
        'float spiritCoverage = clamp((uSpiritAlpha*(0.42+0.58*textureDetail) + rim*0.45 + threads*0.16 + fine*0.095 + hairline*0.065)*life*diffuseColor.a,0.0,0.65);',
        'vec3 gold = vec3(1.0,0.62,0.19);',
        'vec3 pearl = vec3(1.0,0.89,0.57);',
        'vec3 spiritLight = gold*(0.025+rim*1.40+threads*1.30) + pearl*(fine*1.60+rim*rim*0.90+hairline*1.15);',
        ...(MULTI ? [
          'float energyCloud=smoothstep(.12,.88,.50+.26*sin(p.z*2.6+p.x*2.-uSpectralTime*2.1+warp*.65)+.18*sin(p.y*3.4-p.z*1.7+uSpectralTime*1.65));',
          'float flame=smoothstep(.28,.90,.5+.29*sin(p.z*5.8-p.y*2.2-uSpectralTime*3.1+sin(p.x*4.+phase)*1.1)+.13*sin(p.x*7.+p.y*4.+phase));',
          'float focus=smoothstep(.08,.83,vOpticalFocus);',
          'float tail=smoothstep(.12,.98,vOpticalTail);',
          'float softRim=pow(1.-face,2.5);',
          'float formLight=.24+.76*max(0.,dot(normalize(normal),normalize(vec3(-.48,.72,.50))));',
          'float energyVeil=(.32+.68*energyCloud)*(.52+.48*textureDetail);',
          'float bodyFade=mix(1.,.35,tail);',
          'float tier=clamp(uOpticalTier*.5,0.,1.);',
          'float aperture=smoothstep(.28,.78,energyCloud)*(.55+.45*flame);',
          'spiritCoverage=clamp((uSpiritAlpha*(.42+.58*textureDetail)+softRim*.085+energyVeil*.19+flame*.035+focus*(.24+.13*rim))*bodyFade*life*diffuseColor.a*mix(1.,.86,tier),0.,.68);',
          'vec3 amber=mix(vec3(1.,.24,.028),vec3(.81,.39,.095),tier)*(energyVeil*.50+flame*.27)*(.42+.58*formLight);',
          'vec3 warm=mix(vec3(1.,.63,.16),vec3(1.,.77,.37),tier)*(softRim*.56+aperture*.35)*(.55+.45*formLight);',
          'vec3 crown=vec3(1.,.93,.69)*(rim*(.22+focus*1.35)+fine*(.035+focus*.25)+threads*.035+focus*(.31+.68*textureDetail)*formLight);',
          'spiritLight=(amber+warm+crown)*mix(1.,.68,tail);'
        ] : []),
        'totalEmissiveRadiance = spiritLight + totalEmissiveRadiance*0.09;'
      ].join('\n')
    );
    shader.fragmentShader = shader.fragmentShader.replace(
      '#include <opaque_fragment>',
      [
        MULTI?'vec3 spiritRGB = mix(totalEmissiveRadiance, outgoingLight*vec3(1.,.74,.36), .22+.11*focus);':'vec3 spiritRGB = mix(totalEmissiveRadiance, outgoingLight, 0.10);',
        'if (uEmissionPass > 0.5) {',
        MULTI ? ' gl_FragColor = vec4(totalEmissiveRadiance, spiritCoverage * (.17+.38*max(softRim,max(energyCloud,flame))+.39*focus));' : ' gl_FragColor = vec4(totalEmissiveRadiance, spiritCoverage * (0.10+0.90*max(rim,max(threads,max(fine,hairline)))));',
        '} else {',
        ' gl_FragColor = vec4(spiritRGB, spiritCoverage);',
        '}'
      ].join('\n')
    );
  };
  material.customProgramCacheKey = () => MULTI ? 'tmb-ethereal-dragon-r84-anatomical-focus' : 'tmb-ethereal-dragon-r5';
  material.needsUpdate = true;
  return material;
}

function createRibbon(name, boneNames, width, color, opacity, additive, surfaceOffset = 0.22, phaseLag = 0, waveAmplitude = 0.018, lateralOffset = 0) {
  const segments = 64;
  const vertexCount = (segments + 1) * 2;
  const positions = new Float32Array(vertexCount * 3);
  const alphas = new Float32Array(vertexCount);
  const uvs = new Float32Array(vertexCount * 2);
  const indices = [];
  for (let i = 0; i <= segments; i++) {
    const u = i / segments;
    const k = i * 2;
    uvs[k * 2] = u; uvs[k * 2 + 1] = 0;
    uvs[(k + 1) * 2] = u; uvs[(k + 1) * 2 + 1] = 1;
    alphas[k] = 0; alphas[k + 1] = 0;
    if (i < segments) {
      const a = k, b = k + 1, c = k + 2, d = k + 3;
      indices.push(a, b, c, b, d, c);
    }
  }
  const geometry = new THREE.BufferGeometry();
  geometry.setAttribute('position', new THREE.BufferAttribute(positions, 3).setUsage(THREE.DynamicDrawUsage));
  geometry.setAttribute('aAlpha', new THREE.BufferAttribute(alphas, 1).setUsage(THREE.DynamicDrawUsage));
  geometry.setAttribute('uv', new THREE.BufferAttribute(uvs, 2));
  geometry.setIndex(indices);
  const material = new THREE.ShaderMaterial({
    uniforms: {
      uTime: { value: 0 },
      uEmissionPass: { value: 0 },
      uColor: { value: new THREE.Color(color) },
      uOpacity: { value: opacity }
    },
    vertexShader: `
      attribute float aAlpha;
      varying vec2 vUv;
      varying float vAlpha;
      void main() {
        vUv = uv;
        vAlpha = aAlpha;
        gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
      }
    `,
    fragmentShader: `
      uniform float uTime;
      uniform float uEmissionPass;
      uniform vec3 uColor;
      uniform float uOpacity;
      varying vec2 vUv;
      varying float vAlpha;
      void main() {
        float edge = pow(max(0.0, 1.0 - abs(vUv.y * 2.0 - 1.0)), 1.25);
        float flow = 0.82 + 0.18 * sin(vUv.x * 25.0 - uTime * 6.2);
        float alpha = clamp(vAlpha * edge * flow * uOpacity, 0.0, 0.92);
        vec3 color = uColor * (0.95 + 0.15 * sin(vUv.x * 13.0 - uTime * 2.6));
        if (uEmissionPass > 0.5) gl_FragColor = vec4(color * 1.55, alpha);
        else gl_FragColor = vec4(color, alpha);
      }
    `,
    transparent: true,
    depthWrite: false,
    depthTest: true,
    side: THREE.DoubleSide,
    blending: additive ? THREE.AdditiveBlending : THREE.NormalBlending,
    toneMapped: false
  });
  const mesh = new THREE.Mesh(geometry, material);
  mesh.name = name;
  mesh.frustumCulled = false;
  scene.add(mesh);
  const system = { name, boneNames, width, segments, geometry, material, mesh, surfaceOffset, phaseLag, waveAmplitude, lateralOffset };
  ribbonSystems.push(system);
  return system;
}

function updateRibbon(system, time, envelope) {
  const bones = system.boneNames.map((name) => boneMap.get(name)).filter(Boolean);
  if (bones.length < 2 || !modelRoot) return;
  const points = bones.map((bone) => bone.getWorldPosition(new THREE.Vector3()));
  const curve = new THREE.CatmullRomCurve3(points, false, 'centripetal', 0.5);
  curve.updateArcLengths();

  const positions = system.geometry.attributes.position.array;
  const alphas = system.geometry.attributes.aAlpha.array;
  const dorsalReference = new THREE.Vector3(0, 1, 0).applyQuaternion(MULTI?bones[0].getWorldQuaternion(new THREE.Quaternion()):modelRoot.quaternion).normalize();
  const ribbonSideAt=MULTI?transportedSides(curve,dorsalReference,64):null;
  const ribbonLength=MULTI?curve.getLength():0;

  for (let i = 0; i <= system.segments; i++) {
    const u = i / system.segments;
    const p = curve.getPointAt(u);
    const tangent = curve.getTangentAt(u).normalize();

    // Build a transported dorsal frame from the animated actor, not the camera.
    let dorsal = MULTI?ribbonSideAt(u*ribbonLength):dorsalReference.clone().addScaledVector(tangent, -dorsalReference.dot(tangent));
    if (dorsal.lengthSq() < 0.0001) {
      dorsal = camera.up.clone().addScaledVector(tangent, -camera.up.dot(tangent));
    }
    dorsal.normalize();
    const lateral = tangent.clone().cross(dorsal).normalize();
    dorsal = lateral.clone().cross(tangent).normalize();

    const phase = time * 2.55 - u * 7.4 + system.phaseLag;
    const travellingWave = Math.sin(phase);
    const taper = Math.pow(Math.max(0.001, Math.sin(Math.PI * u)), 0.68);
    const pulse = 0.88 + 0.12 * Math.sin(phase * 0.82);
    const surfaceLift = system.surfaceOffset + travellingWave * system.waveAmplitude;
    p.addScaledVector(dorsal, surfaceLift);
    p.addScaledVector(lateral, system.lateralOffset * (0.72 + 0.28 * Math.sin(Math.PI*u)));

    const halfWidth = system.width * (0.06 + 0.94 * taper) * pulse;
    const left = p.clone().addScaledVector(lateral, halfWidth);
    const right = p.clone().addScaledVector(lateral, -halfWidth);
    const k = i * 2;
    positions[k * 3] = left.x; positions[k * 3 + 1] = left.y; positions[k * 3 + 2] = left.z;
    positions[(k + 1) * 3] = right.x; positions[(k + 1) * 3 + 1] = right.y; positions[(k + 1) * 3 + 2] = right.z;

    const flowEnvelope = 0.84 + 0.16 * (0.5 + 0.5 * travellingWave);
    const alpha = taper * envelope * flowEnvelope * (system.name.includes('pearl') ? (MULTI?.29:.90) : (MULTI ? 0.40 : 0.42));
    alphas[k] = alpha;
    alphas[k + 1] = alpha;
  }

  system.geometry.attributes.position.needsUpdate = true;
  system.geometry.attributes.aAlpha.needsUpdate = true;
  system.geometry.computeBoundingSphere();
  system.material.uniforms.uTime.value = time + system.phaseLag;
}


function createParticles() {
  const count = 176;
  const positions = new Float32Array(count * 3);
  const sizes = new Float32Array(count);
  const alphas = new Float32Array(count);
  const colors = new Float32Array(count * 3);
  const seeds = [];
  const anchors = [];
  const palette = [new THREE.Color(0xffd58a), new THREE.Color(0xffc56c), new THREE.Color(0xfff4d6)];
  for (let i = 0; i < count; i++) {
    const seed = (i * 0.61803398875) % 1;
    seeds.push(seed);
    anchors.push(i % (chains.spine.length + chains.neck.length + chains.tail.length));
    const c = palette[i % palette.length];
    colors[i * 3] = c.r; colors[i * 3 + 1] = c.g; colors[i * 3 + 2] = c.b;
    sizes[i] = 3.2 + (i % 5) * 1.1;
    alphas[i] = 0;
  }
  const geometry = new THREE.BufferGeometry();
  geometry.setAttribute('position', new THREE.BufferAttribute(positions, 3).setUsage(THREE.DynamicDrawUsage));
  geometry.setAttribute('aSize', new THREE.BufferAttribute(sizes, 1));
  geometry.setAttribute('aAlpha', new THREE.BufferAttribute(alphas, 1).setUsage(THREE.DynamicDrawUsage));
  geometry.setAttribute('aColor', new THREE.BufferAttribute(colors, 3));
  const material = new THREE.ShaderMaterial({
    uniforms: { uEmissionPass: { value: 0 } },
    vertexShader: `
      attribute float aSize;
      attribute float aAlpha;
      attribute vec3 aColor;
      varying float vAlpha;
      varying vec3 vColor;
      void main() {
        vAlpha = aAlpha;
        vColor = aColor;
        vec4 mv = modelViewMatrix * vec4(position, 1.0);
        gl_PointSize = aSize;
        gl_Position = projectionMatrix * mv;
      }
    `,
    fragmentShader: `
      uniform float uEmissionPass;
      varying float vAlpha;
      varying vec3 vColor;
      void main() {
        vec2 p = (gl_PointCoord - 0.5) * 2.0;
        float d = dot(p, p);
        float glow = exp(-d * 4.8);
        float alpha = glow * vAlpha;
        if (uEmissionPass > 0.5) gl_FragColor = vec4(vColor * 1.65, alpha);
        else gl_FragColor = vec4(vColor * 0.82, alpha * 0.72);
      }
    `,
    transparent: true,
    depthWrite: false,
    depthTest: true,
    blending: THREE.AdditiveBlending,
    toneMapped: false
  });
  const points = new THREE.Points(geometry, material);
  points.frustumCulled = false;
  scene.add(points);
  particleSystem = { geometry, material, points, seeds, anchors };
}

function updateParticles(time, direction, envelope) {
  if (!particleSystem || !modelRoot) return;
  const allBones = [...chains.spine, ...chains.neck, ...chains.tail];
  const positions = particleSystem.geometry.attributes.position.array;
  const alphas = particleSystem.geometry.attributes.aAlpha.array;
  const dir = direction.clone().normalize();
  const lateral = new THREE.Vector3(dir.z, 0, -dir.x);
  const dorsal = new THREE.Vector3(0, 1, 0).applyQuaternion(modelRoot.quaternion).normalize();

  for (let i = 0; i < particleSystem.seeds.length; i++) {
    const bone = allBones[particleSystem.anchors[i]];
    const base = bone.getWorldPosition(new THREE.Vector3()).addScaledVector(dorsal, 0.28);
    const seed = particleSystem.seeds[i];
    const age = (time * 0.88 + seed * 0.97) % 1;
    const drift = age * (0.12 + (i % 4) * 0.02);
    const side = Math.sin(seed * 31.0 + time * 2.55) * (0.04 + age * 0.08);
    const lift = age * (0.08 + (i % 3) * 0.025);
    const p = base.clone().addScaledVector(dir, -drift).addScaledVector(lateral, side);
    p.y += lift + Math.sin(seed * 17.0 + time * 3.0) * 0.055;
    const k = i * 3;
    positions[k] = p.x; positions[k + 1] = p.y; positions[k + 2] = p.z;
    alphas[i] = Math.pow(1 - age, 1.38) * envelope * 0.72 * (MULTI?smoothstep(0,.10,age):1);
  }
  particleSystem.geometry.attributes.position.needsUpdate = true;
  particleSystem.geometry.attributes.aAlpha.needsUpdate = true;
}


function makePath(angleDegrees) {
  const a = THREE.MathUtils.degToRad(angleDegrees);
  const direction = new THREE.Vector3(Math.sin(a), 0, Math.cos(a)).normalize();
  const lateral = new THREE.Vector3(direction.z, 0, -direction.x);
  // A compact five-point S-curve gives the creature a living trajectory while
  // keeping the full silhouette inside the fixed isometric capture frame.
  const points = [
    direction.clone().multiplyScalar(-0.10).addScaledVector(lateral, -0.012).add(new THREE.Vector3(0, -0.01, 0)),
    direction.clone().multiplyScalar(-0.05).addScaledVector(lateral, 0.008).add(new THREE.Vector3(0, 0.010, 0)),
    direction.clone().multiplyScalar(0.00).addScaledVector(lateral, 0.018).add(new THREE.Vector3(0, 0.035, 0)),
    direction.clone().multiplyScalar(0.05).addScaledVector(lateral, 0.008).add(new THREE.Vector3(0, 0.010, 0)),
    direction.clone().multiplyScalar(0.10).addScaledVector(lateral, -0.012).add(new THREE.Vector3(0, -0.01, 0))
  ];
  return { curve: new THREE.CatmullRomCurve3(points, false, 'centripetal', 0.5), direction, lateral };
}


function animationWeights(time) {
  if (currentClip !== 'cinematic') {
    const result = { Idle: 0, Walk: 0, Fly: 0, Roar: 0, Attack: 0 };
    result[currentClip] = 1;
    return result;
  }
  const w = { Idle: 0, Walk: 0, Fly: 0, Roar: 0, Attack: 0 };
  const blend = (from, to, x) => {
    w[from] = 1 - x;
    w[to] = x;
  };
  if (time < 0.30) w.Idle = 1;
  else if (time < 0.68) blend('Idle', 'Roar', smoothstep(0.30, 0.68, time));
  else if (time < 1.12) w.Roar = 1;
  else if (time < 1.56) blend('Roar', 'Fly', smoothstep(1.12, 1.56, time));
  else if (time < 2.92) w.Fly = 1;
  else if (time < 3.10) blend('Fly', 'Attack', smoothstep(2.92, 3.10, time));
  else if (time < 3.32) w.Attack = 1;
  else if (time < 3.56) blend('Attack', 'Fly', smoothstep(3.32, 3.56, time));
  else if (time < 4.96) w.Fly = 1;
  else if (time < 5.30) blend('Fly', 'Roar', smoothstep(4.96, 5.30, time));
  else if (time < 5.64) w.Roar = 1;
  else blend('Roar', 'Idle', smoothstep(5.64, 6.0, time));
  return w;
}

function updateAnimation(time) {
  if (!mixer) return;
  const weights = animationWeights(time);
  for (const [name, action] of Object.entries(actions)) {
    const clip = clipsByName[name];
    const duration = clip ? clip.duration : 1;
    let localTime = time;
    if (currentClip === 'cinematic') {
      if (name === 'Fly') localTime = Math.max(0, time - 1.48);
      else if (name === 'Attack') localTime = Math.max(0, time - 2.98);
      else if (name === 'Roar') localTime = time < 1.5 ? Math.max(0, time - 0.35) : Math.max(0, time - 4.65);
    }
    if(MULTI&&currentClip==='cinematic'){
      // A continuous source-time clock: never wrap non-looping roar/attack.
      if(name==='Fly')localTime=Math.max(0,time-1.12);
      if(name==='Roar')localTime=Math.max(0,time-.30);
      if(name==='Attack')localTime=Math.max(0,time-2.92);
      action.time=duration>0?Math.min(duration-.00001,Math.max(0,localTime)):0;
    }else action.time = duration > 0 ? localTime % duration : 0;
    action.setEffectiveWeight(weights[name] || 0);
    action.enabled = true;
  }
  mixer.update(0);
}


// Offline creature skill authoring only. Original R5 shader and GLB stay immutable.
// Head leads; each following joint walks backward along the SAME spatial arc,
// solving the chord length rather than stretching the skeleton or rotating a sprite.
const CAST_LENGTH = 4.8;
const CAST_STRANDS=MULTI?6:20, CAST_STEPS=MULTI?88:144;
let castRig = { names: ['Head','Neck4','Neck3','Neck2','Neck1','Chest','Spine5','Spine4','Spine3','Spine2','Spine1','Hips','Tail1','Tail2','Tail3','Tail4','Tail5','Tail6','Tail7'], rest:new Map(), effects:[], last:null };
const sat = x => Math.max(0,Math.min(1,x));
function initCastRig() {
  for (const [name,bone] of boneMap) castRig.rest.set(name,{position:bone.position.clone(),rotation:bone.quaternion.clone(),scale:bone.scale.clone()});
  const names=castRig.names;
  castRig.lengths=names.slice(1).map((n,i)=>{
    const a=boneMap.get(names[i]),b=boneMap.get(n);
    if(!a||!b)throw Error('Missing cast bone '+n);
    return a.getWorldPosition(new THREE.Vector3()).distanceTo(b.getWorldPosition(new THREE.Vector3()));
  });
  if(castRig.lengths.some(v=>!Number.isFinite(v)||v<0.05))throw Error('Invalid source segment lengths');
  castRig.total=castRig.lengths.reduce((a,b)=>a+b,0);
  // One separate ground plate, additive filament stream and free-flight particle wake.
  const geom=new THREE.BufferGeometry();
  const count=CAST_STRANDS*CAST_STEPS*2;
  geom.setAttribute('position',new THREE.BufferAttribute(new Float32Array(count*3),3).setUsage(THREE.DynamicDrawUsage));
  geom.setAttribute('aAlpha',new THREE.BufferAttribute(new Float32Array(count),1).setUsage(THREE.DynamicDrawUsage));
  geom.setAttribute('aEdge',new THREE.BufferAttribute(new Float32Array(count),1));
  const ind=[];
  for(let j=0;j<CAST_STRANDS;j++)for(let i=0;i<CAST_STEPS;i++){
    const k=(j*CAST_STEPS+i)*2; geom.attributes.aEdge.array[k]=-1;geom.attributes.aEdge.array[k+1]=1;
    if(i<CAST_STEPS-1)ind.push(k,k+1,k+2,k+1,k+3,k+2);
  }
  geom.setIndex(ind);
  const mat=new THREE.ShaderMaterial({uniforms:{uEmissionPass:{value:0}},vertexShader:'attribute float aAlpha; attribute float aEdge; varying float vA; varying float vE; void main(){vA=aAlpha;vE=aEdge;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',fragmentShader:'varying float vA; varying float vE; uniform float uEmissionPass; void main(){float core=pow(max(0.,1.-abs(vE)),1.8);vec3 gold=mix(vec3(1.,.30,.018),vec3(1.,.82,.39),core);gl_FragColor=vec4(gold*(uEmissionPass>.5?1.55:1.25),vA*core);}',transparent:true,depthWrite:false,side:THREE.DoubleSide,blending:THREE.AdditiveBlending,toneMapped:false});
  const mesh=new THREE.Mesh(geom,mat);mesh.frustumCulled=false;scene.add(mesh);castRig.stream={geom,mat};
  const pg=new THREE.BufferGeometry(), N=MULTI?460:1700;
  for(const [name,size] of [['position',3],['aAlpha',1],['aSize',1]])pg.setAttribute(name,new THREE.BufferAttribute(new Float32Array(N*size),size).setUsage(THREE.DynamicDrawUsage));
  const pm=new THREE.ShaderMaterial({uniforms:{uEmissionPass:{value:0}},vertexShader:'attribute float aAlpha;attribute float aSize;varying float vA;void main(){vA=aAlpha;gl_PointSize=aSize;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',fragmentShader:'varying float vA;uniform float uEmissionPass;void main(){vec2 p=gl_PointCoord*2.-1.;float r=dot(p,p);float a=exp(-r*3.)*max(0.,1.-r);gl_FragColor=vec4(mix(vec3(1.,.42,.045),vec3(1.,.90,.55),exp(-r*9.))*(uEmissionPass>.5?1.7:1.15),vA*a);}',transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,toneMapped:false});
  const pp=new THREE.Points(pg,pm);pp.frustumCulled=false;scene.add(pp);castRig.sparks={geom:pg,mat:pm,N};
  const groundMat=new THREE.ShaderMaterial({uniforms:{uAge:{value:0},uStrength:{value:0},uEmissionPass:{value:0}},vertexShader:'varying vec2 vUv;void main(){vUv=uv;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',fragmentShader:'varying vec2 vUv;uniform float uAge;uniform float uStrength;uniform float uEmissionPass;void main(){vec2 p=(vUv-.5)*2.;float r=length(p);float theta=atan(p.y,p.x);float ring=exp(-pow((r-(.12+.74*uAge))/.027,2.));float pool=exp(-r*r*5.);float arcs=.35+.65*pow(.5+.5*sin(theta*13.+uAge*4.),3.);float flame=exp(-pow((r-(.26+.38*uAge))/.15,2.))*(.4+.6*pow(.5+.5*sin(theta*17.+uAge*9.+r*24.),3.));float a=(.68*ring*arcs+.43*pool+.32*flame)*uStrength*max(0.,1.-r);gl_FragColor=vec4(vec3(1.,.58,.12)*(uEmissionPass>.5?1.7:1.1),a);}',transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,toneMapped:false,side:THREE.DoubleSide});
  for(let i=0;i<2;i++){const mat2=groundMat.clone(),plate=new THREE.Mesh(new THREE.PlaneGeometry(i?6.5:5.2,i?6.5:5.2),mat2);plate.rotation.x=-Math.PI/2;scene.add(plate);castRig.effects.push({mesh:plate,mat:mat2});}
  const haloMat=new THREE.ShaderMaterial({uniforms:{uStrength:{value:0},uTime:{value:0},uEmissionPass:{value:0}},vertexShader:'varying vec2 vUv;void main(){vUv=uv;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',fragmentShader:'varying vec2 vUv;uniform float uStrength;uniform float uTime;uniform float uEmissionPass;void main(){vec2 p=(vUv-.5)*2.;float r=dot(p,p);float wisps=.62+.38*sin(p.x*14.+p.y*5.-uTime*5.+sin(p.y*13.)*1.5);float a=exp(-r*4.)*max(0.,1.-r)*wisps*uStrength;gl_FragColor=vec4(vec3(1.,.43,.07)*(uEmissionPass>.5?1.55:1.),a);}',transparent:true,depthWrite:false,toneMapped:false,side:THREE.DoubleSide});
  castRig.halos=[];
  for(let i=0;i<4;i++){const hm=haloMat.clone(),mesh=new THREE.Mesh(new THREE.PlaneGeometry(i===0?4.8:3.0,i===0?6.0:3.6),hm);mesh.frustumCulled=false;scene.add(mesh);castRig.halos.push({mesh,mat:hm});}
  castRig.passMats=[mat,pm,...castRig.effects.map(e=>e.mat),...castRig.halos.map(e=>e.mat)];
  // New effect layers use additive radiance with independently accumulated coverage.
  // This avoids losing bright thin lines when exporting transparent PNGs.
  for(const fx of castRig.passMats){fx.blending=THREE.CustomBlending;fx.blendEquation=THREE.AddEquation;fx.blendSrc=THREE.SrcAlphaFactor;fx.blendDst=THREE.OneFactor;fx.blendEquationAlpha=THREE.AddEquation;fx.blendSrcAlpha=THREE.OneFactor;fx.blendDstAlpha=THREE.OneMinusSrcAlphaFactor;}
}
// Six authored spatial approach shapes. Each is a separate sequence of actual
// 3-D knots, NOT a yaw variant of the same arch. Coordinates are side, forward, height.
// The R1 prehistory and exact-length chain solver remain unchanged.
// One simultaneous spatial composition, not three forward-facing waves.
// All 18 independent skeletons are solved along their own world-space path.
const DRAGON_APPROACHES = [
  {name:'high circling descent', bend:38, rise:1.0},
  {name:'low outward sweep', bend:-48, rise:.22},
  {name:'rising oblique', bend:24, rise:.78},
  {name:'reverse hook', bend:-62, rise:.48},
  {name:'crossing arc', bend:58, rise:.66},
  {name:'flowing S', bend:-28, rise:.40}
];
// Organic open coils in actor-local planes. No shared target-centered prehistory.
// The last knot joins the accepted incoming lane; the first seven define the
// visible body at release, not copies of a common circumference.
const OPEN_COILS = [
  [[3.2,-3.8,-1.6],[3.8,-2.0,-.2],[3.1,.4,1.4],[1.8,2.8,2.0],[.2,3.7,1.0],[-1.1,2.5,-.5],[-.8,.8,-.8],[0,0,0]],
  [[3.9,3.3,.1],[3.5,.6,.45],[2.7,-2.6,.15],[1.6,-3.8,.2],[.4,-2.7,.65],[-.9,-.9,.5],[-.8,.35,.18],[0,0,0]],
  [[2.3,-2.9,-3.0],[3.5,-1.9,-2.1],[3.8,-.3,.3],[2.8,1.3,2.1],[1.0,2.5,2.0],[-.8,1.8,.8],[-.75,.45,-.15],[0,0,0]],
  [[3.4,3.8,.7],[3.9,1.7,1.5],[2.7,-.7,1.2],[.9,-3.0,.1],[-.9,-3.2,-.6],[-1.5,-1.5,.25],[-.65,.25,.55],[0,0,0]],
  [[3.7,-3.3,-.5],[4.1,-.5,.8],[2.9,2.5,1.6],[1.2,3.5,.9],[-.6,2.2,-.8],[-1.3,.1,-1.3],[-.65,-.7,-.25],[0,0,0]],
  [[3.9,2.8,-.4],[3.0,4.0,.5],[1.2,3.3,1.3],[.3,.9,1.05],[-.9,-1.8,.1],[-.65,-2.9,-.5],[-.4,-1.25,-.15],[0,0,0]]
];
function castCurve(angle) {
  const cached=MULTI&&activeActor?.curveCache;
  if(cached&&cached.angle===angle&&cached.baseAngle===activeActor.baseAngle)return cached.result;
  const a=THREE.MathUtils.degToRad(angle),d=new THREE.Vector3(Math.sin(a),0,Math.cos(a)),l=new THREE.Vector3(d.z,0,-d.x);
  const knots=[[-.8,-3.0,.22],[-2.35,-2.0,.35],[-2.30,-.15,.65],[-.7,1.0,.85],[1.2,.55,1.1],[1.95,-1.0,1.35],[.85,-2.2,1.65],[-1.0,-1.85,2.0],[-1.75,-.25,2.9],[-.9,1.9,4.9],[.35,3.85,5.8],[.8,5.7,4.25],[.15,7.45,.85],[.25,8.2,.5],[.9,9.05,1.4],[.8,10.5,1.1]];
  let origin=new THREE.Vector3(0,-1.9,0).addScaledVector(d,-2.9);
  let pts=knots.map(([x,z,y])=>origin.clone().addScaledVector(l,x).addScaledVector(d,z).add(new THREE.Vector3(0,y,0)));
  let baseForward=d,baseSide=l;
  if(MULTI && activeActor){
    const actor=activeActor,base=THREE.MathUtils.degToRad(actor.baseAngle);
    baseForward=new THREE.Vector3(Math.sin(base),0,Math.cos(base));baseSide=new THREE.Vector3(baseForward.z,0,-baseForward.x);
    origin=new THREE.Vector3(0,-1.9,0).addScaledVector(baseForward,-2.9);
    const target=origin.clone().addScaledVector(baseForward,7.45).add(new THREE.Vector3(0,.85,0));
    const p=DRAGON_APPROACHES[actor.profile],tier=actor.tier,turn=actor.mirror;
    const radius=7.15+tier*1.03+.30*Math.sin(actor.id*2.39996);
    const level=[1.35,3.80,6.25][tier];
    const viewHorizontal=new THREE.Vector3(0,0,1).applyQuaternion(camera.quaternion);viewHorizontal.y=0;viewHorizontal.normalize();
    const inward=d.clone().negate();
    const shallowArrival=inward.dot(viewHorizontal)>.58;
    const landingHeight=shallowArrival?.10+.05*tier:Math.max(.34,level*.25);
    // Keep incoming radial headings and elevation tiers; locally author the
    // trailing body as asymmetric open S/hook/vertical curves instead of a
    // common ring around the target. Smaller secondary actors give negative space.
    const ring=(r,delta,y)=>{const phi=THREE.MathUtils.degToRad(angle+delta);return target.clone().add(new THREE.Vector3(Math.sin(phi)*r,y,Math.cos(phi)*r));};
    const launch=ring(radius*.88,turn*25,level+.22);
    const shape=OPEN_COILS[actor.profile];
    const w=1+.10*Math.sin(actor.id*2.39996), lateral=turn*(.92+.12*(actor.id%3));
    const tilt=[.24,-.16,.42,-.34,.12,-.26][actor.profile]+.10*Math.sin(actor.id);
    const pre=shape.map(([out,across,lift],i)=>{
      const x=across*lateral*w, y=lift*(.75+.10*tier);
      const q=launch.clone().addScaledVector(d,out*w).addScaledVector(l,x*Math.cos(tilt)-y*Math.sin(tilt));
      q.y+=x*Math.sin(tilt)+y*Math.cos(tilt);
      // All visible body stays above the review floor. Keep the original join exact.
      q.y=Math.max(-1.65,q.y);
      return i===7?launch.clone():q;
    });
    pts=[
      ...pre,
      ring(radius*.76,p.bend,level+p.rise*.95),
      ring(radius*.57,p.bend*.62,level+p.rise*.55),
      ring(radius*.40,p.bend*.22,shallowArrival?level*.36+.12:level*.66+.25),
      ring(radius*.23,0,landingHeight),
      target.clone(),
      ring(-.70,0,shallowArrival?-.025:-.12),
      ring(-1.30,turn*12,.15),
      ring(-2.0,turn*22,.55)
    ];
  }
  const curve=new THREE.CatmullRomCurve3(pts,false,'centripetal');curve.arcLengthDivisions=1100;curve.updateArcLengths();
  const lengths=curve.getLengths(1100);
  const result={curve,d:MULTI?d.clone().negate():d,l,contact:pts[12].clone(),hitDistance:lengths[880],startDistance:lengths[513],at:(x,z,y)=>origin.clone().addScaledVector(baseSide,x).addScaledVector(baseForward,z).add(new THREE.Vector3(0,y,0))};
  if(MULTI&&activeActor)activeActor.curveCache={angle,baseAngle:activeActor.baseAngle,result};
  return result;
}
function castFrame(forward,sideRef) {
  const f=forward.clone().normalize();
  let side=sideRef.clone().addScaledVector(f,-sideRef.dot(f));
  if(side.lengthSq()<1e-6)side=new THREE.Vector3(0,1,0).cross(f);
  side.normalize();
  const up=f.clone().cross(side).normalize();
  return new THREE.Quaternion().setFromRotationMatrix(new THREE.Matrix4().makeBasis(side,up,f));
}

// R9.1 / owner R8.5: C2 monotone quintic arc clock.
// At each knot both adjoining curves have identical velocity and zero
// acceleration. Ordered Bezier controls guarantee forward-only arc motion.
function motionClock(times,values){
  const slopes=times.slice(1).map((x,i)=>(values[i+1]-values[i])/(x-times[i]));
  if(slopes.some(x=>!(x>0)))throw Error('Non-monotone cast arc clock');
  const v=[0];
  for(let i=1;i<times.length-1;i++){
    const h0=times[i]-times[i-1],h1=times[i+1]-times[i];
    const w0=2*h1+h0,w1=h1+2*h0;
    const harmonic=(w0+w1)/(w0/slopes[i-1]+w1/slopes[i]);
    v.push(Math.min(harmonic,1.25*Math.min(slopes[i-1],slopes[i])));
  }
  v.push(0);
  const segments=slopes.map((_,i)=>{
    const h=times[i+1]-times[i],a=values[i],b=values[i+1],x=h*v[i]/5,y=h*v[i+1]/5;
    const points=[a,a+x,a+2*x,b-2*y,b-y,b];
    if(points.some((p,j)=>j>0&&p<points[j-1]-1e-9))throw Error('Quintic arc control order');
    return points;
  });
  return t=>{
    if(t<=times[0])return values[0];if(t>=times.at(-1))return values.at(-1);
    const i=times.findIndex(x=>x>t)-1,u=(t-times[i])/(times[i+1]-times[i]),w=1-u;
    const p=segments[i];
    return p[0]*w**5+5*p[1]*w**4*u+10*p[2]*w**3*u**2+10*p[3]*w**2*u**3+5*p[4]*w*u**4+p[5]*u**5;
  };
}
// Parallel-transport frame along the actual static 3D arc. No fixed-side
// singularity when a dragon turns vertical or crosses its reference axis.
function transportedSides(curve,reference,n=640){
  const sides=[],len=curve.getLength();
  let prev=curve.getTangentAt(0).normalize();
  let side=reference.clone().addScaledVector(prev,-reference.dot(prev));
  if(side.lengthSq()<1e-6)side=new THREE.Vector3(0,1,0).cross(prev);
  side.normalize();sides.push(side.clone());
  const q=new THREE.Quaternion();
  for(let i=1;i<=n;i++){
    const tangent=curve.getTangentAt(i/n).normalize();
    side.applyQuaternion(q.setFromUnitVectors(prev,tangent));
    side.addScaledVector(tangent,-side.dot(tangent)).normalize();
    sides.push(side.clone());prev=tangent;
  }
  return distance=>{const x=sat(distance/len)*n,i=Math.min(n-1,Math.floor(x));return sides[i].clone().lerp(sides[i+1],x-i).normalize();};
}
// R9.2: continuous, seekable follow-through. The head follows the exact
// existing arc/contact clock. Body links have fixed arc lag and exact length,
// not a root search on a potentially self-intersecting curve. A small
// look-ahead compensates angular damping on hairpins. Bake only rotations,
// in memory once per actor, independently of render/export sample order.
function makeFollowThrough(pathData,lengths){
  const {curve,clock,sideAt}=pathData,len=curve.getLength();
  const pAt=s=>curve.getPointAt(sat(s/len));
  const n=Math.ceil(len*32),spatial=[];
  let prev=null,side=null;
  for(let i=0;i<=n;i++){
    const s=i*len/n,f=pAt(s+.55).sub(pAt(s-.55));
    if(f.lengthSq()<1e-8)f.copy(curve.getTangentAt(sat(s/len)));
    f.normalize();
    if(!prev)side=sideAt(s);
    else side.applyQuaternion(new THREE.Quaternion().setFromUnitVectors(prev,f));
    const q=castFrame(f,side);
    side=new THREE.Vector3(1,0,0).applyQuaternion(q);
    spatial.push(q);prev=f;
  }
  const frameAt=s=>{
    const x=sat(s/len)*n,i=Math.min(n-1,Math.floor(x));
    return spatial[i].clone().slerp(spatial[i+1],x-i);
  };
  const centers=[];let offset=0;
  for(const length of lengths){centers.push(offset+length*.5);offset+=length;}
  const rate=240,steps=Math.ceil(3.25*rate),table=[],response=1-Math.exp(-1/(rate*.018));
  const maxStep=THREE.MathUtils.degToRad(1100)/rate;
  for(let k=0;k<=steps;k++){
    const time=Math.min(3.25,k/rate),head=clock(Math.min(3.25,time+.065));
    const wanted=centers.map(lag=>frameAt(head-lag));
    const last=table[k-1];
    const row=last?wanted.map((q,j)=>{
      const before=last[j],angle=before.angleTo(q);
      return before.clone().rotateTowards(q,Math.min(maxStep,angle*response));
    }):wanted;
    table.push(row);
  }
  return time=>{
    const x=Math.min(steps,Math.max(0,time*rate)),i=Math.min(steps-1,Math.floor(x));
    return table[i].map((q,j)=>q.clone().slerp(table[i+1][j],x-i));
  };
}

function applySkillCast(time,angle) {
  const pathData=castCurve(angle),{curve,d,l,at,contact,hitDistance,startDistance}=pathData,len=curve.getLength();
  const pAt=s=>curve.getPointAt(sat(s/len));
  // A fast release after the gathering/arch; authored visual timing, no game damage events.
  const start=MULTI?Math.max(castRig.total+2.4,startDistance):castRig.total+0.65;
  let headDistance=time<.65?THREE.MathUtils.lerp(start,start+1.0,smoothstep(0,.65,time)):
    time<1.65?THREE.MathUtils.lerp(start+1.0,len*.70,smoothstep(.65,1.65,time)):
    time<2.20?THREE.MathUtils.lerp(len*.70,len*.91,smoothstep(1.65,2.20,time)):
    THREE.MathUtils.lerp(len*.91,len*.998,smoothstep(2.20,3.9,time));
  if(MULTI){
    const phase=Math.sin(activeActor.id*2.39996323);
    const release=[1.56,1.80,1.42,1.72,1.62,1.49][activeActor.profile]+.035*phase;
    const gather=[.58,.42,.76,.46,.65,.55][activeActor.profile]-.028*phase;
    const approach=Math.max(start+.7,hitDistance-[3.2,3.8,2.8,3.5,3.0,3.4][activeActor.profile]);
    if(approach>=hitDistance||start+1>=hitDistance)throw Error('Spatial approach has insufficient travel length');
    if(!pathData.clock){
      const mid=Math.max(start+1.08,approach);
      if(mid>=hitDistance)throw Error('R9 insufficient monotone approach distance');
      pathData.clock=motionClock([0,gather,release,2.20,3.25],[start,start+1,mid,hitDistance,Math.min(len*.998,hitDistance+1.45)]);
      pathData.sideAt=transportedSides(curve,l);
      pathData.followThrough=makeFollowThrough(pathData,castRig.lengths);
    }
    headDistance=pathData.clock(time);
  }
  const names=castRig.names,P=[pAt(headDistance)],dist=[headDistance];
  const bodyFrames=MULTI?pathData.followThrough(time):null;
  // Single cast retains the original chord solver. Multi cast preserves exact
  // link lengths by integrating a continuous direction field from the head.
  for(let i=1;i<names.length;i++){
    const length=castRig.lengths[i-1];
    if(MULTI){
      const f=new THREE.Vector3(0,0,1).applyQuaternion(bodyFrames[i-1]);
      dist.push(dist[i-1]-length);P.push(P[i-1].clone().addScaledVector(f,-length));continue;
    }
    let hi=dist[i-1],lo=Math.max(0,hi-length*2.7);
    while(lo>0&&pAt(lo).distanceTo(P[i-1])<length)lo=Math.max(0,lo-length);
    if(pAt(lo).distanceTo(P[i-1])<length-1e-4)throw Error('Cast prehistory too short for '+names[i]);
    for(let k=0;k<19;k++){const mid=(lo+hi)*.5;if(pAt(mid).distanceTo(P[i-1])>length)lo=mid;else hi=mid;}
    dist.push((lo+hi)*.5);P.push(pAt(dist[i]));
  }
  // Only source secondary limbs/jaw motion remains. The body chain is solved afresh.
  updateAnimation(Math.min(3.25,Math.max(.0,time)));
  for(const n of ['Root',...names]){
    const b=boneMap.get(n),rest=castRig.rest.get(n);b.position.copy(rest.position);b.quaternion.copy(rest.rotation);b.scale.copy(rest.scale);
  }
  modelRoot.position.set(0,0,0);modelRoot.rotation.set(0,angle*Math.PI/180,0);
  modelRoot.updateMatrixWorld(true);
  const iH=names.indexOf('Hips');
  // Parent-before-child traversal; preserve lengths exactly and retain secondary limbs.
  const order=[iH,...Array.from({length:iH},(_,i)=>iH-i-1),...Array.from({length:names.length-iH-1},(_,i)=>iH+i+1)];
  for(const i of order){
    const b=boneMap.get(names[i]),q=b.parent.getWorldQuaternion(new THREE.Quaternion());
    const f=i===0?P[0].clone().sub(P[1]):i===names.length-1?P[i-1].clone().sub(P[i]):P[i-1].clone().sub(P[i+1]);
    // Rest bone frames have identity rotation. Use the preserved rest-child axis
    // when possible to avoid shearing the original anatomical offsets.
    let restForward=new THREE.Vector3(0,0,1);
    if(i>0&&i<=iH)restForward=castRig.rest.get(names[i-1]).position.clone().normalize();
    else if(i>=iH&&i<names.length-1)restForward=castRig.rest.get(names[i+1]).position.clone().negate().normalize();
    // Match the actual outgoing child link rather than a central chord that
    // can cancel on a hairpin. Head uses first neck link; final tail uses last.
    const link=i===0?0:i<=iH?i-1:Math.min(i,names.length-2);
    const frame=MULTI?bodyFrames[link].clone():castFrame(f,l);
    const targetQ=frame.multiply(castFrame(restForward,new THREE.Vector3(1,0,0)).invert());
    b.position.copy(b.parent.worldToLocal(P[i].clone()));
    b.quaternion.copy(q.invert().multiply(targetQ));b.updateMatrixWorld(true);
  }
  const life=MULTI?smoothstep(.03,.58,time)*(1-smoothstep(2.30,3.35,time)):smoothstep(.03,.64,time)*(1-smoothstep(3.35,4.65,time));
  const surge=MULTI?smoothstep(.2,.92,time)*(1-smoothstep(2.40,4.0,time)):smoothstep(.35,1.15,time)*(1-smoothstep(3.35,4.8,time));
  if(MULTI)modelRoot.updateMatrixWorld(true);else scene.updateMatrixWorld(true);
  // Long-lived stream follows the actual curve, NOT copies of the creature.
  const sg=castRig.stream.geom, pos=sg.attributes.position.array, al=sg.attributes.aAlpha.array;
  for(let j=0;j<CAST_STRANDS;j++)for(let i=0;i<CAST_STEPS;i++){
    const u=i/(CAST_STEPS-1),arc=headDistance-u*(castRig.total+4.2),v=pAt(arc),f=curve.getTangentAt(sat(arc/len));
    const side=MULTI?pathData.sideAt(arc):l.clone().addScaledVector(f,-l.dot(f)).normalize(),up=f.clone().cross(side).normalize();
    const phase=arc*(MULTI?.18+.028*j:1.5+.045*j)-time*(4.0+.13*j)+j*2.39996;
    const rad=MULTI?(.12+.25*Math.sin(Math.PI*u)+.018*j):(.16+(.24+.055*j)*Math.sin(Math.PI*u)+.028*j);
    v.addScaledVector(side,Math.cos(phase)*rad).addScaledVector(up,Math.sin(phase)*rad);
    const taper=Math.pow(Math.max(0,Math.sin(Math.PI*u)),.65);
    const wide=j===0||j===1;
    const width=(MULTI?(wide?.32:.031):(wide?.20:j%3===0?.075:.035))*(0.35+.65*taper);
    const alpha=(arc<0?0:1)*surge*taper*(.64+.32*Math.sin(phase*.55+2.0)**2)*(MULTI?(wide?.087:.047):(wide?.24:j%3===0?.9:.68));
    // Free-flight energy stream is view-facing around its actual world-space spline, never a sprite of the dragon.
    const cross=f.clone().cross(camera.position.clone().sub(v).normalize()).normalize();
    for(let k=0;k<2;k++){let n=(j*CAST_STEPS+i)*2+k;const p=v.clone().addScaledVector(cross,(k===0?-1:1)*width);pos.set([p.x,p.y,p.z],n*3);al[n]=alpha;}
  }
  sg.attributes.position.needsUpdate=true;sg.attributes.aAlpha.needsUpdate=true;
  const {geom:pg,N}=castRig.sparks,pp=pg.attributes.position.array,pa=pg.attributes.aAlpha.array,ps=pg.attributes.aSize.array;
  for(let i=0;i<N;i++){
    const seed=(i*.61803398875)%1,seed2=(i*.41421356237)%1,age=(time*(.65+seed2*.4)+seed)%1;
    const u=(i%211)/210,arc=headDistance-u*(castRig.total+4.2)-age*1.4;
    const v=pAt(arc),phase=seed*41+age*2.2;
    const dust=MULTI&&i%3===0;
    v.addScaledVector(l,Math.cos(phase)*(.35+age*(dust?3.1:1.26))).addScaledVector(d,Math.sin(phase*.73)*age*(dust?2.1:.25)).add(new THREE.Vector3(0,Math.sin(phase)*(.22+age*(dust?1.8:.94))-age*.36,0));
    pp.set([v.x,v.y,v.z],i*3);pa[i]=(arc<0?0:1)*surge*Math.pow(1-age,1.45)*(.32+.62*seed2)*(dust?.42:1)*(MULTI?smoothstep(0,.12,age):1);ps[i]=dust?1.0+seed*2.6:1.3+seed*4.7;
  }
  for(const k of ['position','aAlpha','aSize'])pg.attributes[k].needsUpdate=true;
  const charge=castRig.effects[0],impact=castRig.effects[1];
  charge.mesh.position.copy(at(0,0,.03));charge.mat.uniforms.uAge.value=sat(time/.95);charge.mat.uniforms.uStrength.value=smoothstep(0,.18,time)*(1-smoothstep(1.15,2.1,time));
  impact.mesh.position.copy(at(0,7.45,.04));impact.mat.uniforms.uAge.value=sat((time-1.96)/1.15);impact.mat.uniforms.uStrength.value=smoothstep(1.96,2.17,time)*(1-smoothstep(2.64,4.35,time));
  for(let i=0;i<castRig.halos.length;i++){
    const h=castRig.halos[i];
    h.mesh.position.copy(i===0?at(0,0,1.4):i===3?at(0,7.45,.55):pAt(headDistance-(i-1)*castRig.total*.52));
    h.mesh.quaternion.copy(camera.quaternion);h.mat.uniforms.uTime.value=time;
    h.mat.uniforms.uStrength.value=i===0?.48*smoothstep(0,.22,time)*(1-smoothstep(1.25,2.35,time)):i===3?.65*smoothstep(1.96,2.16,time)*(1-smoothstep(2.25,3.25,time)):.20*surge;
  }
  if(MULTI && activeActor){
    const hit=contact.clone();hit.y=-1.84;
    impact.mesh.position.copy(hit);impact.mat.uniforms.uStrength.value=(activeActor.id%6===5?.38:0)*smoothstep(2.20,2.32,time)*(1-smoothstep(2.6,4.1,time));
    impact.mat.uniforms.uStrength.value=0; // unified impact owns contact glow
    impact.mat.uniforms.uAge.value=sat((time-2.20)/1.45);
    charge.mat.uniforms.uStrength.value*=activeActor.id===0?1:0;
    castRig.halos[0].mat.uniforms.uStrength.value*=.16;
    // Soft localized optical volumes around actual head/body joints, depth sorted.
    castRig.halos[1].mesh.scale.set(1.15,1.35,1);
    castRig.halos[1].mesh.position.copy(P[0]);
    castRig.halos[1].mat.uniforms.uStrength.value*=.33;
    castRig.halos[2].mesh.scale.set(1.65,1.45,1);
    castRig.halos[2].mesh.position.copy(P[Math.floor(P.length*.48)]);
    castRig.halos[2].mat.uniforms.uStrength.value*=.16;
    castRig.halos[3].mesh.position.copy(hit).add(new THREE.Vector3(0,.45,0));
    castRig.halos[3].mat.uniforms.uStrength.value=0; // shared impact, not eighteen flashes
  }
  const maxError=castRig.lengths.reduce((v,x,i)=>Math.max(v,Math.abs(boneMap.get(names[i]).getWorldPosition(new THREE.Vector3()).distanceTo(boneMap.get(names[i+1]).getWorldPosition(new THREE.Vector3()))-x)),0);
  castRig.last={time,head:P[0].toArray(),tail:P[P.length-1].toArray(),joints:P.map(p=>p.toArray()),maxSegmentError:maxError,life,headDistance,...(MULTI?{rotations:names.map(n=>boneMap.get(n).getWorldQuaternion(new THREE.Quaternion()).toArray())}:{})};
  if(maxError>.002)throw Error('Cast segment length error '+maxError);
  return {life,d};
}
window.__SKILL_CAST_DIAGNOSTICS__=()=>castRig.last;
window.__MOTION_SAMPLE__=()=>actors.filter(a=>a.root.visible&&a.rig.last).map(a=>({id:a.id,life:a.life,distance:a.rig.last.headDistance,head:a.rig.last.head,rotations:a.rig.last.rotations,error:a.rig.last.maxSegmentError}));


/* R9.4 — one shared presentation-only impact. Contact timestamps are
   inherited from all 18 head clocks; final arrival drives the main transient.
   No change to dragon motion, source skin/material, combat or damage. */
function impactBeat(time){
  const contacts=actors.map(a=>a.start+2.20*MULTI_ACTOR_SECONDS/4.8);
  const first=Math.min(...contacts),last=Math.max(...contacts),age=time-last;
  const feed=contacts.reduce((s,t)=>s+smoothstep(0,.075,time-t),0)/contacts.length;
  const t=Math.max(0,age);
  const pulse=age<0?0:smoothstep(0,.025,t)*Math.exp(-t*11);
  const residue=age<0?0:smoothstep(0,.10,t)*Math.exp(-t*2.65);
  return {age,feed,pulse,residue,first,last};
}
function makeFractureMask(){
  const canvas=document.createElement('canvas');canvas.width=canvas.height=768;
  const ctx=canvas.getContext('2d');ctx.fillStyle='#000';ctx.fillRect(0,0,768,768);
  let seed=9274;const rand=()=>{seed=(1664525*seed+1013904223)>>>0;return seed/4294967296;};
  const lines=[];
  for(let j=0;j<11;j++){
    const base=j*Math.PI*2/11+(rand()-.5)*.38,len=190+rand()*155;
    let a=base,rad=7,pts=[[384+Math.cos(a)*rad,384+Math.sin(a)*rad]];
    for(let k=1;k<=8;k++){
      rad=7+len*k/8;a=base+(rand()-.5)*(.12+.18*k/8);
      pts.push([384+Math.cos(a)*rad,384+Math.sin(a)*rad]);
      if(k>1&&k<7&&rand()>.30){
        const side=rand()>.5?1:-1,branch=[pts.at(-1)],ba=a+side*(.35+rand()*.6);
        for(let h=1;h<=3;h++){const q=branch.at(-1),d=13+rand()*23;branch.push([q[0]+Math.cos(ba+(rand()-.5)*.48)*d,q[1]+Math.sin(ba+(rand()-.5)*.48)*d]);}
        lines.push({pts:branch,w:1.4+rand()*1.6});
      }
    }
    lines.push({pts,w:3.2+rand()*3.6});
  }
  function stroke(line,color,width){ctx.beginPath();line.pts.forEach((p,i)=>i?ctx.lineTo(...p):ctx.moveTo(...p));ctx.strokeStyle=color;ctx.lineWidth=width;ctx.lineCap='round';ctx.lineJoin='bevel';ctx.stroke();}
  for(const l of lines)stroke(l,'#ff0000',l.w+3.4);
  for(const l of lines)stroke(l,'#00ff00',Math.max(.7,l.w*.38));
  const tex=new THREE.CanvasTexture(canvas);tex.minFilter=THREE.LinearFilter;tex.magFilter=THREE.LinearFilter;return tex;
}
function contactFX(){
  const fx={mats:[],objects:[]};
  const quadVS='varying vec2 vUv;void main(){vUv=uv;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}';
  const pre='varying vec2 vUv;uniform float uAge,uFeed,uPulse,uResidue,uEmissionPass;void main(){float t=uAge;vec2 p=vUv*2.-1.;float r=length(p);float a=atan(p.y,p.x);if(r>1.)discard;';
  function add(geometry,fragment,blend,vertex=quadVS,extra={}){
    const mat=new THREE.ShaderMaterial({uniforms:{uAge:{value:-1},uFeed:{value:0},uPulse:{value:0},uResidue:{value:0},uEmissionPass:{value:0},...extra},vertexShader:vertex,fragmentShader:fragment,transparent:true,depthWrite:false,side:THREE.DoubleSide,blending:blend,toneMapped:false});
    if(blend===THREE.AdditiveBlending){mat.blending=THREE.CustomBlending;mat.blendSrc=THREE.SrcAlphaFactor;mat.blendDst=THREE.OneFactor;mat.blendSrcAlpha=THREE.OneFactor;mat.blendDstAlpha=THREE.OneMinusSrcAlphaFactor;}
    const mesh=new THREE.Mesh(geometry,mat);mesh.frustumCulled=false;mesh.visible=false;scene.add(mesh);fx.mats.push(mat);fx.objects.push(mesh);return {mat,mesh};
  }
  function plate(size,fragment,blend,ground=true,extra={}){
    const o=add(new THREE.PlaneGeometry(size,size),fragment,blend,quadVS,extra);if(ground)o.mesh.rotation.x=-Math.PI/2;return o;
  }
  // I01: compact bright core, inward compression during staggered arrivals,
  // decisive short transient at final arrival, no persistent giant white plate.
  fx.core=plate(5.4,pre+'float before=1.-smoothstep(-.035,.055,t);float s=.13+.20*(1.-uFeed);float gather=exp(-r*r/(s*s))*uFeed*.58*before;float k=max(t,0.);float b=exp(-r*r/(.055+.19*exp(-k*8.)));float rays=pow(abs(cos(a*5.+r*2.3)),36.)*exp(-r*4.5);float shell=exp(-pow((r-(.08+k*2.4))/.052,2.))*uPulse;float alpha=gather+uPulse*(b*.95+rays*.34)+shell*.20;gl_FragColor=vec4(mix(vec3(1.25,.33,.035),vec3(2.5,1.88,.95),b),min(.95,alpha));}',THREE.AdditiveBlending,false);
  // I02: ground pressure footprint plus an actual raised curved annular
  // mesh. Cross-section rises and rolls outward; no camera-facing ring.
  fx.ground=plate(19,pre+'if(t<0.)discard;float k=clamp(t/1.05,0.,1.);float R=.04+.88*(1.-pow(1.-k,2.4));float d=r-R-.012*sin(a*9.+k*6.)-.009*sin(a*17.-k*7.);float crest=exp(-pow(d/.015,2.));float wake=exp(-pow((d+.049)/.064,2.));float life=smoothstep(0.,.028,t)*pow(1.-k,1.3);float n=.68+.32*sin(a*11.+r*22.);gl_FragColor=vec4(mix(vec3(.83,.26,.035),vec3(1.65,1.02,.38),crest),life*(crest*.80+wake*.30)*n);}',THREE.AdditiveBlending);
  const shellVS='varying vec2 vUv;uniform float uAge;void main(){vUv=uv;float k=clamp(uAge/1.20,0.,1.);float a=uv.x*6.2831853;float v=uv.y;float R=.3+8.8*(1.-pow(1.-k,2.3));float h=(.22+2.0*sin(k*3.14159)*pow(1.-k,.65));float rad=R-.60*sin(v*3.14159)+.16*sin(a*7.+v*4.+k*7.)+.10*sin(a*13.-k*8.);vec3 p=vec3(cos(a)*rad,h*v+.10*sin(a*5.+k*5.)*v,sin(a)*rad);gl_Position=projectionMatrix*modelViewMatrix*vec4(p,1.);}';
  const shellPre='varying vec2 vUv;uniform float uAge,uEmissionPass;void main(){float t=uAge;if(t<0.||t>1.2)discard;float k=clamp(t/1.2,0.,1.);float a=vUv.x*6.2831853;float v=vUv.y;float life=smoothstep(0.,.045,t)*pow(1.-k,1.5);float n=.52+.48*sin(a*12.+v*17.-k*9.);float fade=smoothstep(0.,.13,v)*(1.-smoothstep(.78,1.,v));';
  fx.crest=add(new THREE.PlaneGeometry(1,1,112,12),shellPre+'float band=exp(-pow((v-.70-.07*sin(a*9.+k*6.))/.11,2.));float veil=fade*(.24+.48*n);gl_FragColor=vec4(mix(vec3(.68,.21,.05),vec3(1.72,1.12,.47),band),(band*.48+veil*.22)*life);}',THREE.AdditiveBlending,shellVS);
  fx.airDust=add(new THREE.PlaneGeometry(1,1,96,10),shellPre+'if(uEmissionPass>.5)discard;float cloud=smoothstep(.12,.74,n*.66+.34*sin(a*19.-v*11.+k*7.));gl_FragColor=vec4(mix(vec3(.095,.082,.068),vec3(.39,.26,.13),v),fade*cloud*life*.40);}',THREE.NormalBlending,shellVS);
  // I03: localized floor spill and a traveling illuminated shoulder;
  // stage point light is driven by the same absolute arrival clock.
  fx.spill=plate(15,pre+'float k=max(t,0.);float feed=uFeed*(1.-smoothstep(-.06,.10,t));float pool=exp(-r*r/(.065+.16*(1.-exp(-k*8.))));float R=.08+.74*(1.-exp(-k*4.));float wave=exp(-pow((r-R)/.11,2.))*uResidue;float a0=pool*(feed*.20+uPulse*.70+uResidue*.23)+wave*.21;gl_FragColor=vec4(vec3(1.2,.46,.075),a0);}',THREE.AdditiveBlending);
  // I04: authored deterministic branching fracture mask, revealed radially.
  // Dark stone gaps stay in coverage; hot inner fissures feed emission.
  fx.fracture=plate(10.2,'varying vec2 vUv;uniform float uAge,uEmissionPass;uniform sampler2D uCracks;void main(){float t=uAge;if(t<0.)discard;float r=length(vUv*2.-1.);vec3 m=texture2D(uCracks,vUv).rgb;float front=.045+.96*(1.-exp(-t*9.));float reveal=1.-smoothstep(front-.05,front+.02,r);float heat=exp(-t*2.2)*smoothstep(0.,.035,t);float life=1.-smoothstep(1.45,2.12,t);float glow=m.g*heat;float dark=(m.r+m.g)*.84;if(uEmissionPass>.5){gl_FragColor=vec4(1.45,.46,.07,glow*reveal*life);return;}gl_FragColor=vec4(mix(vec3(.055,.032,.019),vec3(1.25,.39,.06),glow),max(dark*.78,glow)*reveal*life);}',THREE.NormalBlending,true,{uCracks:{value:makeFractureMask()}});
  // I05: independently expanding ground dust and persistent warm residue.
  fx.dust=plate(22,pre+'if(t<0.||uEmissionPass>.5)discard;float k=clamp(t/2.1,0.,1.);float R=.08+.79*(1.-pow(1.-k,2.));float n=.5+.26*sin(p.x*24.+sin(p.y*15.+t*1.6)*2.3)+.17*sin(a*13.+r*35.-t*3.);float d=r-R-.028*sin(a*8.+t*2.);float f=exp(-pow(d/(.09+.13*k),2.))*smoothstep(.13,.78,n);float edge=exp(-pow((d-.025)/.05,2.));float life=smoothstep(.025,.18,t)*pow(1.-k,1.2);gl_FragColor=vec4(mix(vec3(.09,.083,.072),vec3(.43,.30,.17),edge*.6+uResidue*.25),f*life*.66);}',THREE.NormalBlending);
  const N=224,g=new THREE.BufferGeometry(),count=N*12;
  for(const [key,n] of [['position',3],['aAlpha',1],['aColor',3]])g.setAttribute(key,new THREE.BufferAttribute(new Float32Array(count*n),n).setUsage(THREE.DynamicDrawUsage));
  const o=add(g,'varying float vA;varying vec3 vC;uniform float uEmissionPass;void main(){if(uEmissionPass>.5&&vC.r<.5)discard;gl_FragColor=vec4(vC,vA);}',THREE.NormalBlending,'attribute float aAlpha;attribute vec3 aColor;varying float vA;varying vec3 vC;void main(){vA=aAlpha;vC=aColor;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}');
  fx.debris={...o,g,N};return fx;
}
function updateSharedImpact(time,hit){
  const fx=sharedImpact;if(!fx)return;
  const b=impactBeat(time),t=b.age,active=time>=b.first&&t<2.15;
  for(const mesh of fx.objects)mesh.visible=active;
  if(!active)return;
  for(const mat of fx.mats){mat.uniforms.uAge.value=t;mat.uniforms.uFeed.value=b.feed;mat.uniforms.uPulse.value=b.pulse;mat.uniforms.uResidue.value=b.residue;}
  for(const [name,y] of [['core',.48],['ground',.034],['crest',.02],['airDust',.019],['spill',.012],['fracture',.018],['dust',.043]]){
    fx[name].mesh.position.copy(hit);fx[name].mesh.position.y+=y;
  }
  fx.core.mesh.quaternion.copy(camera.quaternion);
  const {g,N,mesh}=fx.debris;mesh.visible=t>=0&&t<2.12;if(!mesh.visible)return;
  const pos=g.attributes.position.array,alpha=g.attributes.aAlpha.array,col=g.attributes.aColor.array;
  const corners=[new THREE.Vector3(1,.15,-.6),new THREE.Vector3(-.7,.36,-.7),new THREE.Vector3(.15,-.5,1),new THREE.Vector3(.1,.86,.2)];
  const faces=[0,1,2,0,3,1,1,3,2,2,3,0];
  for(let i=0;i<N;i++){
    const r1=(i*.61803398875+.193)%1,r2=(i*.41421356237+.217)%1,r3=(i*.754877666+.337)%1;
    const theta=r1*Math.PI*2,chip=i>=128&&i<180,ember=i>=180;
    const delay=ember?.20+.60*r2:chip?.02+.11*r3:.01+.085*r2;
    const age=t-delay,life=chip?1.75+r3*.31:ember?1.05+.60*r3:.36+.72*r2;
    const speed=chip?2.1+4.1*r2:ember?.65+1.7*r2:3.7+7.2*r2,vy=chip?2.8+3.8*r3:ember?1.1+1.7*r3:2.4+6.2*r3,grav=chip?11.5:ember?1.9:8.8;
    const aa=Math.max(0,age),land=2*vy/grav,flight=chip?Math.min(aa,land):aa;
    const travel=speed*(1.-Math.exp(-flight*(chip?1.1:1.55)))/(chip?1.1:1.55);
    const p=hit.clone().add(new THREE.Vector3(Math.cos(theta)*travel,.075+Math.max(0,vy*flight-.5*grav*flight*flight),Math.sin(theta)*travel));
    const visible=age>=0&&age<life&&(chip||aa<=land);
    let points,colors;
    if(chip){
      const size=.055+.18*r3*r3,q=new THREE.Quaternion().setFromAxisAngle(new THREE.Vector3(.3+r2,.7,.4+r1).normalize(),theta+Math.min(aa,land)*(4.+9.*r2));
      points=faces.map(j=>corners[j].clone().multiplyScalar(size).applyQuaternion(q).add(p));
      colors=faces.map((j,k)=>{const v=[.30,.23,.17,.38][Math.floor(k/3)]*(.72+.28*r2);return [v,v*.75,v*.52];});
    }else{
      const v=new THREE.Vector3(Math.cos(theta)*speed*Math.exp(-aa*1.55),vy-grav*aa,Math.sin(theta)*speed*Math.exp(-aa*1.55)).normalize();
      const side=v.clone().cross(camera.position.clone().sub(p).normalize()).normalize().multiplyScalar(ember?.018+.023*r3:.014+.026*r3);
      const tail=p.clone().addScaledVector(v,ember?-.09-.16*r2:-.15-.49*r2);
      const pts=[p.clone().add(side),p.clone().sub(side),tail.clone().add(side),p.clone().sub(side),tail.clone().sub(side),tail.clone().add(side)];
      points=[...pts,...Array(6).fill(pts[5])];colors=points.map(()=>ember?[.85,.33,.075]:[1.35,.58+.4*r2,.13+.47*r3]);
    }
    for(let j=0;j<12;j++){const k=i*12+j;pos.set(points[j].toArray(),k*3);col.set(colors[j],k*3);
      alpha[k]=visible?Math.pow(1-age/life,chip?.7:1.35)*(chip?.94:ember?.64:.95)*(chip||j===0||j===1||j===3?1:j<6?.26:0):0;}
  }
  for(const key of ['position','aAlpha','aColor'])g.attributes[key].needsUpdate=true;
}
function selectActor(a){
  activeActor=a; modelRoot=a.root;modelScene=a.modelScene;boneMap=a.boneMap;chains=a.chains;mixer=a.mixer;actions=a.actions;clipsByName=a.clipsByName;
  ribbonSystems=a.ribbons;particleSystem=a.particle;castRig=a.rig;spectralUniforms=a.uniforms;
}
function updateMulti(time,angle){
  for(const a of actors){
    const local=(time-a.start)*4.8/MULTI_ACTOR_SECONDS,visible=local>=0&&local<4.8;
    for(const o of a.objects)o.visible=visible;
    if(!visible)continue;
    selectActor(a);a.baseAngle=angle;
    const pose=applySkillCast(local,angle+a.heading);a.time=local;a.life=pose.life;
    for(const sys of ribbonSystems)updateRibbon(sys,local,pose.life);
    updateParticles(local,pose.d,pose.life);
    for(const u of spectralUniforms){u.uSpectralTime.value=local+.11*Math.sin(a.id*2.39996323);u.uSpiritLife.value=pose.life;u.uSpiritAlpha.value=spiritAlpha;}
  }
  selectActor(actors[0]);
  const contact=actors[0].curveCache?.result?.contact;
  if(contact&&sharedImpact){const hit=contact.clone();hit.y=-1.84;updateSharedImpact(time,hit);}
}
function castView(forward) {
  const towardCamera=new THREE.Vector3(0,0,1).applyQuaternion(camera.quaternion);
  const dot=forward.clone().normalize().dot(towardCamera);
  return {dot,kind:dot>=.65?'front':dot<=-.65?'rear':Math.abs(dot)<=.30?'side':'three-quarter'};
}
function projectCastPoint(p){
  const v=new THREE.Vector3(...p).project(camera);
  return [(v.x+1)*640,(1-v.y)*360,v.z];
}
window.__MULTI_CONTACT_LAYOUT__=(angle=135)=>{
  const old=activeActor;
  const layout=actors.map(a=>{
    activeActor=a;a.baseAngle=angle;
    const {curve,contact,hitDistance,startDistance}=castCurve(angle+a.heading),u=hitDistance/curve.getLength();
    const tangent=curve.getTangentAt(u).normalize();
    return {id:a.id,profile:DRAGON_APPROACHES[a.profile].name,tier:a.tier,heading:a.heading,actorScale:a.root.scale.x,start:a.start,hitTime:a.start+2.20*MULTI_ACTOR_SECONDS/4.8,contact:contact.toArray(),solvedHead:curve.getPointAt(u).toArray(),arrivalAzimuth:(THREE.MathUtils.radToDeg(Math.atan2(tangent.x,tangent.z))+360)%360,arrivalView:castView(tangent),startHead:curve.getPointAt(startDistance/curve.getLength()).toArray(),path:curve.getPoints(45).map(v=>v.toArray())};
  });
  activeActor=old;return layout;
};
window.__MULTI_DIAGNOSTICS__=()=>{
  const heads=actors.filter(a=>a.root.visible&&a.rig.last).map(a=>{
    const h=a.rig.last,f=new THREE.Vector3(...h.joints[0]).sub(new THREE.Vector3(...h.joints[1]));
    const points=h.joints.map(projectCastPoint),xs=points.map(p=>p[0]),ys=points.map(p=>p[1]);
    return {id:a.id,heading:a.heading,tier:a.tier,start:a.start,...h,view:castView(f),headScreen:points[0],jointScreenBounds:[Math.min(...xs),Math.min(...ys),Math.max(...xs),Math.max(...ys)]};
  });
  return {count:actors.length,visible:heads.length,heads};
};

function setPass(value) {
  activePass=value;
  if(MULTI){for(const a of actors){for(const u of a.uniforms)u.uEmissionPass.value=value;for(const r of a.ribbons)r.material.uniforms.uEmissionPass.value=value;a.particle.material.uniforms.uEmissionPass.value=value;for(const mat of a.rig.passMats)mat.uniforms.uEmissionPass.value=value;}if(sharedImpact)for(const mat of sharedImpact.mats)mat.uniforms.uEmissionPass.value=value;return;}
  if(CAST_MODE && castRig.passMats) for(const mat of castRig.passMats) mat.uniforms.uEmissionPass.value=value;
  for (const uniforms of spectralUniforms) {
    if (uniforms.uEmissionPass) uniforms.uEmissionPass.value = value;
  }
  for (const system of ribbonSystems) system.material.uniforms.uEmissionPass.value = value;
  if (particleSystem) particleSystem.material.uniforms.uEmissionPass.value = value;
}

function renderAt(time, angleDegrees, width, height, mode) {
  if (!modelRoot || !pathCurve) return;
  setCameraSize(width, height);
  currentDirection = angleDegrees;
  const path = makePath(angleDegrees);
  pathCurve = path.curve;
  if(MULTI){updateMulti(time,angleDegrees);}else{
  let castPose=null;
  if(CAST_MODE) castPose=applySkillCast(time,angleDegrees);
  else {
  updateAnimation(time);
  const progress = smoothstep(0.025, 0.975, THREE.MathUtils.clamp(time / DURATION, 0, 1));
  const position = pathCurve.getPointAt(progress);
  const castAngle = THREE.MathUtils.degToRad(angleDegrees);
  const castDirection = new THREE.Vector3(Math.sin(castAngle), 0, Math.cos(castAngle)).normalize();
  modelRoot.position.copy(position);
  modelRoot.position.y += Math.sin(time * 1.85) * 0.13;
  modelRoot.rotation.set(
    Math.sin(time * 0.72) * 0.024,
    castAngle,
    Math.sin(time * 1.08) * 0.060
  );
  modelRoot.updateMatrixWorld(true);
  scene.updateMatrixWorld(true);
  }
  const castDirection=path.direction;
  const envelope = castPose ? castPose.life : Math.max(0.06, smoothstep(0.0, 0.8, time) * (1 - smoothstep(4.9, 6.0, time)));
  for (const system of ribbonSystems) updateRibbon(system, time, envelope);
  updateParticles(time, castDirection, envelope);

  for (const uniforms of spectralUniforms) {
    if (uniforms.uSpectralTime) uniforms.uSpectralTime.value = time;
    if (uniforms.uSpiritAlpha) uniforms.uSpiritAlpha.value = spiritAlpha;
    if (uniforms.uSpiritLife) uniforms.uSpiritLife.value = castPose ? castPose.life : Math.max(0.07, smoothstep(0.0, 0.8, time) * (1 - smoothstep(4.75, 6.0, time)));
  }

  }
  setPass(0);
  renderer.setRenderTarget(baseTarget);
  renderer.clear(true, true, true);
  renderer.render(scene, camera);

  setPass(1);
  renderer.setRenderTarget(MULTI?hdrEmission:emissionTarget);
  renderer.clear(true, true, true);
  renderer.render(scene, camera);
  if(MULTI){resolveOptical();updateOpticalStage(time);}
  setPass(0);

  renderOutputPass(mode);
}

function renderOutputPass(mode) {
  if(MULTI&&mode==='stage'){
    renderer.setRenderTarget(stageTarget);renderer.clear();renderer.render(stageScene,camera);
  }
  renderer.setRenderTarget(null);
  postMaterial.uniforms.uMode.value = mode === 'emission' ? 1 : (MULTI&&mode==='stage'?2:0);
  renderer.clear(true, true, true);
  renderer.render(postScene, postCamera);
}
window.__DRAGON_OUTPUT_PASS__ = renderOutputPass;

window.__DRAGON_BOUNDS__ = () => {
  const width = renderer.domElement.width;
  const height = renderer.domElement.height;
  const measure = (target) => {
    const pixels = new Uint8Array(width * height * 4);
    renderer.readRenderTargetPixels(target, 0, 0, width, height, pixels);
    let left = width, top = height, right = -1, bottom = -1, alphaPixels = 0;
    for (let y = 0; y < height; y++) {
      for (let x = 0; x < width; x++) {
        if (pixels[(y * width + x) * 4 + 3] > 8) {
          alphaPixels++;
          if (x < left) left = x;
          if (x > right) right = x;
          if (y < top) top = y;
          if (y > bottom) bottom = y;
        }
      }
    }
    if (right < left || bottom < top) return { empty: true, alphaPixels: 0, margin: 0 };
    return { empty: false, left, top, right, bottom, width: right - left + 1, height: bottom - top + 1, alphaPixels, margin: Math.min(left, top, width - 1 - right, height - 1 - bottom) };
  };
  return { base: measure(baseTarget), emission: measure(emissionTarget) };
};

window.__DRAGON_DIAGNOSTICS__ = () => {
  const width = renderer.domElement.width;
  const height = renderer.domElement.height;
  const scan = (data) => {
    let alphaPixels = 0;
    let colorPixels = 0;
    let maxAlpha = 0;
    for (let i = 0; i < data.length; i += 4) {
      const a = data[i + 3];
      if (a > 0) alphaPixels++;
      if (data[i] > 2 || data[i + 1] > 2 || data[i + 2] > 2) colorPixels++;
      if (a > maxAlpha) maxAlpha = a;
    }
    return { alphaPixels, colorPixels, maxAlpha, totalPixels: data.length / 4 };
  };
  const basePixels = new Uint8Array(width * height * 4);
  const emissionPixels = new Uint8Array(width * height * 4);
  renderer.readRenderTargetPixels(baseTarget, 0, 0, width, height, basePixels);
  renderer.readRenderTargetPixels(emissionTarget, 0, 0, width, height, emissionPixels);
  const probe = document.createElement('canvas');
  probe.width = width;
  probe.height = height;
  const context = probe.getContext('2d', { willReadFrequently: true });
  context.drawImage(renderer.domElement, 0, 0);
  const canvasPixels = context.getImageData(0, 0, width, height).data;
  const gl = renderer.getContext();
  return {
    base: scan(basePixels),
    emission: scan(emissionPixels),
    composite: scan(canvasPixels),
    glError: gl.getError(),
    draw: { calls: renderer.info.render.calls, triangles: renderer.info.render.triangles },
    canvas: { width, height, alpha: renderer.getContextAttributes().alpha }
  };
};

window.__renderAt = (time, angle, width, height, mode = 'rgba') => {
  renderAt(time, angle, width, height, mode);
  return true;
};

function showError(error) {
  console.error(error);
  if (statusEl) statusEl.textContent = 'Load/render error: ' + (error && error.message ? error.message : String(error));
}

async function loadDragon() {
  const loader = new GLTFLoader();
  const gltf = await new Promise((resolve, reject) => {
    loader.load('/source/eastern-dragon.glb', resolve, undefined, reject);
  });
  const template=MULTI?cloneSkeleton(gltf.scene):null;
  const makeActor=(source)=>{
  modelScene = source;
  const bounds = new THREE.Box3().setFromObject(modelScene);
  const center = bounds.getCenter(new THREE.Vector3());
  modelScene.position.sub(center);
  modelRoot = new THREE.Group();
  modelRoot.name = 'TMB Eastern Dragon — direction root';
  modelRoot.add(modelScene);
  modelRoot.scale.setScalar(MULTI?(activeActor.id%3===0?1.04:activeActor.id%3===1?.78:.88):1.22);
  scene.add(modelRoot);

  modelScene.traverse((object) => {
    if (object.isBone) boneMap.set(object.name, object);
    if (object.isMesh) {
      object.frustumCulled = false;
      if(MULTI)attachOpticalFocus(object);
      if (Array.isArray(object.material)) object.material = object.material.map(makeSpectralMaterial);
      else object.material = makeSpectralMaterial(object.material);
    }
  });

  const requiredChains = {
    spine: ['Spine1', 'Spine2', 'Spine3', 'Spine4', 'Spine5'],
    neck: ['Neck1', 'Neck2', 'Neck3', 'Neck4'],
    tail: ['Tail1', 'Tail2', 'Tail3', 'Tail4', 'Tail5', 'Tail6', 'Tail7']
  };
  chains = {};
  for (const [key, names] of Object.entries(requiredChains)) {
    chains[key] = names.map((name) => boneMap.get(name)).filter(Boolean);
    if (chains[key].length !== names.length) throw new Error('Missing required ' + key + ' bone chain: ' + names.join(', '));
  }

  mixer = new THREE.AnimationMixer(modelScene);
  clipsByName = Object.fromEntries(gltf.animations.map((clip) => [clip.name, clip]));
  for (const clip of gltf.animations) {
    const action = mixer.clipAction(clip);
    action.setLoop(THREE.LoopRepeat, Infinity);
    action.play();
    actions[clip.name] = action;
  }
  for (const required of ['Idle', 'Walk', 'Fly', 'Roar', 'Attack']) {
    if (!clipsByName[required]) throw new Error('Missing source animation clip: ' + required);
  }

  createRibbon('Spine body flow', requiredChains.spine, 0.215, 0xc77a22, 0.76, false, 0.46, 0.00, 0.030);
  createRibbon('Spine pearl core', requiredChains.spine, 0.046, 0xffedb4, 1.0, true, 0.49, -0.62, 0.014);
  createRibbon('Neck body flow', requiredChains.neck, 0.165, 0xd38a31, 0.72, false, 0.36, -0.22, 0.024);
  createRibbon('Neck pearl core', requiredChains.neck, 0.038, 0xfff3d0, 1.0, true, 0.39, -0.82, 0.012);
  createRibbon('Tail body wake', requiredChains.tail, 0.175, 0xb96c20, 0.70, false, 0.34, -0.48, 0.028);
  createRibbon('Tail pearl wake', requiredChains.tail, 0.040, 0xffe4a0, 1.0, true, 0.37, -1.08, 0.013);
  // Fine paired strands follow the same animated chains; no new master geometry.
  for (const [key,offset,lift] of [['spine',0.13,0.43],['neck',0.085,0.34],['tail',0.08,0.32]]) {
    createRibbon(key+' pearl filament L', requiredChains[key], 0.020, 0xffd58a, 0.90, true, lift, -0.35, 0.016, offset);
    createRibbon(key+' pearl filament R', requiredChains[key], 0.017, 0xfff0ba, 0.86, true, lift+0.015, -1.30, 0.020, -offset);
  }
  createParticles();


  return requiredChains;
  };
  let requiredChains;
  if(MULTI){
    const names=castRig.names.slice();
    for(let i=0;i<18;i++){
      const before=new Set(scene.children),lane=i%6,wave=Math.floor(i/6);
      const profile=[0,1,2,3,4,5][(lane+wave*2)%6];
      const a={id:i,profile,tier:i%3,start:.04+i*.026+((i*7)%5)*.008,heading:((i*7)%18)*20,mirror:i%2?1:-1,baseAngle:135,time:0,life:0};
      activeActor=a;boneMap=new Map();chains={};actions={};spectralUniforms=[];ribbonSystems=[];particleSystem=null;castRig={names:names.slice(),rest:new Map(),effects:[],last:null};
      requiredChains=makeActor(cloneSkeleton(template));modelRoot.updateMatrixWorld(true);initCastRig();
      Object.assign(a,{root:modelRoot,modelScene,boneMap,chains,mixer,actions,clipsByName,ribbons:ribbonSystems,particle:particleSystem,rig:castRig,uniforms:spectralUniforms,objects:scene.children.filter(o=>!before.has(o))});
      actors.push(a);
    }
    sharedImpact=contactFX();
    selectActor(actors[0]);
  }else requiredChains=makeActor(gltf.scene);

  if(MULTI&&(!opticalMaskStats.vertices||!opticalMaskStats.headVertices))throw Error('Source Head skin-weight optical mask is empty');
  pathCurve = makePath(currentDirection).curve;
  modelRoot.updateMatrixWorld(true);
  scene.updateMatrixWorld(true);
  if(CAST_MODE&&!MULTI) initCastRig();
  setCameraSize(1280, 720);
  renderAt(0.08, currentDirection, 1280, 720, 'rgba');

  const gl = renderer.getContext();
  if(MULTI&&!gl.getExtension('EXT_color_buffer_float'))throw Error('R8.3 HDR render target requires EXT_color_buffer_float');
  const debug = gl.getExtension('WEBGL_debug_renderer_info');
  rendererInfo = {
    webgl2: renderer.capabilities.isWebGL2,
    renderer: debug ? gl.getParameter(debug.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER),
    vendor: debug ? gl.getParameter(debug.UNMASKED_VENDOR_WEBGL) : gl.getParameter(gl.VENDOR)
  };
  window.__DRAGON_INFO__ = {
    model: 'Eastern Dragon',
    meshCount: 1,
    materialSlots: 8,
    embeddedImages: 9,
    bones: boneMap.size,
    boneChains: { spine: requiredChains.spine, neck: requiredChains.neck, tail: requiredChains.tail },
    clips: gltf.animations.map((clip) => ({ name: clip.name, duration: Number(clip.duration.toFixed(3)), tracks: clip.tracks.length })),
    renderer: rendererInfo,
    camera: { type: 'orthographic', azimuth: 45, elevation: 31.3, frustumHeightLandscape: 7.8, frustumHeightDirectional: 13.0, directionalFrame: [768, 512], fixed: true },
    opticalMask:MULTI?{...opticalMaskStats}:null,
    modelScale: 1.22,
    spectralTreatment: 'ethereal R5 base alpha 0.14; longitudinal gold/pearl threads, paired bone-driven filaments, localized additive radiance, timed dissolution; immutable GLB',
    ribbonAttachment: 'animated dorsal frame sampled from Spine1-5, Neck1-4 and Tail1-7; camera-independent surface offsets with phase-lagged flow',
    particleCount: 176,
    directions: [0, 45, 90, 135, 180, 225, 270, 315],
    ribbons: ribbonSystems.map((r) => r.name)
  };
  window.__DRAGON_READY__ = true;
  if (statusEl) statusEl.textContent = 'Ready · ' + boneMap.size + ' bones · five source clips · WebGL' + (rendererInfo.webgl2 ? '2' : '1');
}

if (clipSelect) clipSelect.addEventListener('change', () => { currentClip = clipSelect.value; });
if (directionSelect) directionSelect.addEventListener('change', () => { currentDirection = Number(directionSelect.value); });

if (CAPTURE_MODE) document.body.classList.add('capture-mode');

loadDragon().then(() => {
  if (!CAPTURE_MODE) {
    const start = performance.now();
    const tick = () => {
      const time = ((performance.now() - start) / 1000) % (MULTI ? MULTI_DURATION : CAST_MODE ? CAST_LENGTH : DURATION);
      renderAt(time, currentDirection, Math.max(1, window.innerWidth), Math.max(1, window.innerHeight), 'rgba');
      requestAnimationFrame(tick);
    };
    requestAnimationFrame(tick);
  }
}).catch(showError);
