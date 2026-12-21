import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';

const DURATION = 6.0;
const CAPTURE_MODE = new URLSearchParams(location.search).has('capture');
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

const postScene = new THREE.Scene();
const postCamera = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 2);
postCamera.position.z = 1;
const postMaterial = new THREE.ShaderMaterial({
  uniforms: {
    uBase: { value: baseTarget.texture },
    uEmission: { value: emissionTarget.texture },
    uResolution: { value: new THREE.Vector2(1280, 720) },
    uMode: { value: 0 }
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
      if (uMode > 0.5) {
        gl_FragColor = vec4(e0.rgb / max(e0.a, 0.001), e0.a);
      } else {
        float alpha = max(base.a, min(1.0, max(e0.a*0.82, bloomAlpha * 0.34)));
        vec3 color = (base.rgb + e0.rgb * 0.46 + bloom * 0.34) / max(alpha, 0.001);
        color = color / (vec3(1.0) + color * 0.12);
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
const spectralUniforms = [];
const ribbonSystems = [];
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
  const aspect = width / height;
  const frustumHeight = aspect >= 1.7 ? 7.8 : 11.2;
  camera.left = -frustumHeight * aspect * 0.5;
  camera.right = frustumHeight * aspect * 0.5;
  camera.top = frustumHeight * 0.5;
  camera.bottom = -frustumHeight * 0.5;
  camera.updateProjectionMatrix();
  postMaterial.uniforms.uResolution.value.set(width, height);
}

function makeSpectralMaterial(source) {
  // The source GLB remains immutable. A derived spirit surface deliberately changes coverage.
  const material = source.clone();
  material.transparent = true;
  material.depthWrite = false;
  material.side = THREE.FrontSide;
  material.alphaTest = 0;
  material.onBeforeCompile = (shader) => {
    shader.uniforms.uSpectralTime = { value: 0 };
    shader.uniforms.uSpiritAlpha = { value: spiritAlpha };
    shader.uniforms.uSpiritLife = { value: 1 };
    shader.uniforms.uEmissionPass = { value: 0 };
    spectralUniforms.push(shader.uniforms);
    shader.vertexShader = shader.vertexShader.replace(
      '#include <common>', '#include <common>\nvarying vec3 vSpiritRest;'
    ).replace('#include <begin_vertex>', '#include <begin_vertex>\nvSpiritRest = position;');
    shader.fragmentShader = shader.fragmentShader.replace(
      '#include <common>',
      '#include <common>\nuniform float uSpectralTime;\nuniform float uSpiritAlpha;\nuniform float uSpiritLife;\nuniform float uEmissionPass;\nvarying vec3 vSpiritRest;'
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
        'float life = uSpiritLife*dissolve;',
        'float textureDetail = clamp(dot(diffuseColor.rgb, vec3(0.2126,0.7152,0.0722)),0.0,1.0);',
        'float spiritCoverage = clamp((uSpiritAlpha*(0.42+0.58*textureDetail) + rim*0.45 + threads*0.16 + fine*0.095 + hairline*0.065)*life*diffuseColor.a,0.0,0.65);',
        'vec3 gold = vec3(1.0,0.62,0.19);',
        'vec3 pearl = vec3(1.0,0.89,0.57);',
        'vec3 spiritLight = gold*(0.025+rim*1.40+threads*1.30) + pearl*(fine*1.60+rim*rim*0.90+hairline*1.15);',
        'totalEmissiveRadiance = spiritLight + totalEmissiveRadiance*0.09;'
      ].join('\n')
    );
    shader.fragmentShader = shader.fragmentShader.replace(
      '#include <opaque_fragment>',
      [
        'vec3 spiritRGB = mix(totalEmissiveRadiance, outgoingLight, 0.10);',
        'if (uEmissionPass > 0.5) {',
        ' gl_FragColor = vec4(totalEmissiveRadiance, spiritCoverage * (0.10+0.90*max(rim,max(threads,max(fine,hairline)))));',
        '} else {',
        ' gl_FragColor = vec4(spiritRGB, spiritCoverage);',
        '}'
      ].join('\n')
    );
  };
  material.customProgramCacheKey = () => 'tmb-ethereal-dragon-r5';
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
  const dorsalReference = new THREE.Vector3(0, 1, 0).applyQuaternion(modelRoot.quaternion).normalize();

  for (let i = 0; i <= system.segments; i++) {
    const u = i / system.segments;
    const p = curve.getPointAt(u);
    const tangent = curve.getTangentAt(u).normalize();

    // Build a transported dorsal frame from the animated actor, not the camera.
    let dorsal = dorsalReference.clone().addScaledVector(tangent, -dorsalReference.dot(tangent));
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
    const alpha = taper * envelope * flowEnvelope * (system.name.includes('pearl') ? 0.90 : 0.42);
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
    alphas[i] = Math.pow(1 - age, 1.38) * envelope * 0.72;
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
    action.time = duration > 0 ? localTime % duration : 0;
    action.setEffectiveWeight(weights[name] || 0);
    action.enabled = true;
  }
  mixer.update(0);
}

function setPass(value) {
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
  const envelope = Math.max(0.06, smoothstep(0.0, 0.8, time) * (1 - smoothstep(4.9, 6.0, time)));
  for (const system of ribbonSystems) updateRibbon(system, time, envelope);
  updateParticles(time, castDirection, envelope);

  for (const uniforms of spectralUniforms) {
    if (uniforms.uSpectralTime) uniforms.uSpectralTime.value = time;
    if (uniforms.uSpiritAlpha) uniforms.uSpiritAlpha.value = spiritAlpha;
    if (uniforms.uSpiritLife) uniforms.uSpiritLife.value = Math.max(0.07, smoothstep(0.0, 0.8, time) * (1 - smoothstep(4.75, 6.0, time)));
  }

  setPass(0);
  renderer.setRenderTarget(baseTarget);
  renderer.clear(true, true, true);
  renderer.render(scene, camera);

  setPass(1);
  renderer.setRenderTarget(emissionTarget);
  renderer.clear(true, true, true);
  renderer.render(scene, camera);
  setPass(0);

  renderOutputPass(mode);
}

function renderOutputPass(mode) {
  renderer.setRenderTarget(null);
  postMaterial.uniforms.uMode.value = mode === 'emission' ? 1 : 0;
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
  modelScene = gltf.scene;
  const bounds = new THREE.Box3().setFromObject(modelScene);
  const center = bounds.getCenter(new THREE.Vector3());
  modelScene.position.sub(center);
  modelRoot = new THREE.Group();
  modelRoot.name = 'TMB Eastern Dragon — direction root';
  modelRoot.add(modelScene);
  modelRoot.scale.setScalar(1.22);
  scene.add(modelRoot);

  modelScene.traverse((object) => {
    if (object.isBone) boneMap.set(object.name, object);
    if (object.isMesh) {
      object.frustumCulled = false;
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

  pathCurve = makePath(currentDirection).curve;
  modelRoot.updateMatrixWorld(true);
  scene.updateMatrixWorld(true);
  setCameraSize(1280, 720);
  renderAt(0.08, currentDirection, 1280, 720, 'rgba');

  const gl = renderer.getContext();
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
    camera: { type: 'orthographic', azimuth: 45, elevation: 31.3, frustumHeightLandscape: 7.8, frustumHeightDirectional: 11.2, directionalFrame: [768, 512], fixed: true },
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
      const time = ((performance.now() - start) / 1000) % DURATION;
      renderAt(time, currentDirection, Math.max(1, window.innerWidth), Math.max(1, window.innerHeight), 'rgba');
      requestAnimationFrame(tick);
    };
    requestAnimationFrame(tick);
  }
}).catch(showError);
