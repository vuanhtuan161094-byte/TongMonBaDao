import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';

const DURATION = 6.0;
const CAPTURE_MODE = new URLSearchParams(location.search).has('capture');
const CAST_MODE = new URLSearchParams(location.search).has('skillcast');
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
  const frustumHeight = CAST_MODE ? 12.5 : (aspect >= 1.7 ? 7.8 : 13.0);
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


// Offline creature skill authoring only. Original R5 shader and GLB stay immutable.
// Head leads; each following joint walks backward along the SAME spatial arc,
// solving the chord length rather than stretching the skeleton or rotating a sprite.
const CAST_LENGTH = 4.8;
const CAST_STRANDS=20, CAST_STEPS=144;
const castRig = { names: ['Head','Neck4','Neck3','Neck2','Neck1','Chest','Spine5','Spine4','Spine3','Spine2','Spine1','Hips','Tail1','Tail2','Tail3','Tail4','Tail5','Tail6','Tail7'], rest:new Map(), effects:[], last:null };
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
  const pg=new THREE.BufferGeometry(), N=1700;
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
function castCurve(angle) {
  const a=THREE.MathUtils.degToRad(angle),d=new THREE.Vector3(Math.sin(a),0,Math.cos(a)),l=new THREE.Vector3(d.z,0,-d.x);
  // Prehistory winds around the caster. The head then climbs into a tall arch,
  // turns downward and strikes the forward target. The camera never orbits.
  const knots=[[-.8,-3.0,.22],[-2.35,-2.0,.35],[-2.30,-.15,.65],[-.7,1.0,.85],[1.2,.55,1.1],[1.95,-1.0,1.35],[.85,-2.2,1.65],[-1.0,-1.85,2.0],[-1.75,-.25,2.9],[-.9,1.9,4.9],[.35,3.85,5.8],[.8,5.7,4.25],[.15,7.45,.85],[.25,8.2,.5],[.9,9.05,1.4],[.8,10.5,1.1]];
  const pts=knots.map(([x,z,y])=>l.clone().multiplyScalar(x).addScaledVector(d,z-2.9).add(new THREE.Vector3(0,y-1.9,0)));
  const curve=new THREE.CatmullRomCurve3(pts,false,'centripetal');curve.arcLengthDivisions=1100;curve.updateArcLengths();
  return {curve,d,l,at:(x,z,y)=>l.clone().multiplyScalar(x).addScaledVector(d,z-2.9).add(new THREE.Vector3(0,y-1.9,0))};
}
function castFrame(forward,sideRef) {
  const f=forward.clone().normalize();
  let side=sideRef.clone().addScaledVector(f,-sideRef.dot(f));
  if(side.lengthSq()<1e-6)side=new THREE.Vector3(0,1,0).cross(f);
  side.normalize();
  const up=f.clone().cross(side).normalize();
  return new THREE.Quaternion().setFromRotationMatrix(new THREE.Matrix4().makeBasis(side,up,f));
}
function applySkillCast(time,angle) {
  const {curve,d,l,at}=castCurve(angle),len=curve.getLength();
  const pAt=s=>curve.getPointAt(sat(s/len));
  // A fast release after the gathering/arch; authored visual timing, no game damage events.
  const start=castRig.total+0.65;
  const headDistance=time<.65?THREE.MathUtils.lerp(start,start+1.0,smoothstep(0,.65,time)):
    time<1.65?THREE.MathUtils.lerp(start+1.0,len*.70,smoothstep(.65,1.65,time)):
    time<2.20?THREE.MathUtils.lerp(len*.70,len*.91,smoothstep(1.65,2.20,time)):
    THREE.MathUtils.lerp(len*.91,len*.998,smoothstep(2.20,3.9,time));
  const names=castRig.names,P=[pAt(headDistance)],dist=[headDistance];
  // Solve actual world chord lengths along the arc (not approximate spline parameter offsets).
  for(let i=1;i<names.length;i++){
    const length=castRig.lengths[i-1];let hi=dist[i-1],lo=Math.max(0,hi-length*2.7);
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
    const targetQ=castFrame(f,l).multiply(castFrame(restForward,new THREE.Vector3(1,0,0)).invert());
    b.position.copy(b.parent.worldToLocal(P[i].clone()));
    b.quaternion.copy(q.invert().multiply(targetQ));b.updateMatrixWorld(true);
  }
  const life=smoothstep(.03,.64,time)*(1-smoothstep(3.35,4.65,time));
  const surge=smoothstep(.35,1.15,time)*(1-smoothstep(3.35,4.8,time));
  scene.updateMatrixWorld(true);
  // Long-lived stream follows the actual curve, NOT copies of the creature.
  const sg=castRig.stream.geom, pos=sg.attributes.position.array, al=sg.attributes.aAlpha.array;
  for(let j=0;j<CAST_STRANDS;j++)for(let i=0;i<CAST_STEPS;i++){
    const u=i/(CAST_STEPS-1),arc=headDistance-u*(castRig.total+4.2),v=pAt(arc),f=curve.getTangentAt(sat(arc/len));
    const side=l.clone().addScaledVector(f,-l.dot(f)).normalize(),up=f.clone().cross(side).normalize();
    const phase=arc*(1.5+.045*j)-time*(4.0+.13*j)+j*2.39996;
    const rad=.16+(.24+.055*j)*Math.sin(Math.PI*u)+.028*j;
    v.addScaledVector(side,Math.cos(phase)*rad).addScaledVector(up,Math.sin(phase)*rad);
    const taper=Math.pow(Math.max(0,Math.sin(Math.PI*u)),.65);
    const wide=j===0||j===1;
    const width=(wide?.20:j%3===0?.075:.035)*(0.35+.65*taper);
    const alpha=(arc<0?0:1)*surge*taper*(.64+.32*Math.sin(phase*.55+2.0)**2)*(wide?.24:j%3===0?.9:.68);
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
    v.addScaledVector(l,Math.cos(phase)*(.35+age*1.26)).add(new THREE.Vector3(0,Math.sin(phase)*(.22+age*.94)-age*.36,0));
    pp.set([v.x,v.y,v.z],i*3);pa[i]=(arc<0?0:1)*surge*Math.pow(1-age,1.45)*(.32+.62*seed2);ps[i]=1.3+seed*4.7;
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
  const maxError=castRig.lengths.reduce((v,x,i)=>Math.max(v,Math.abs(boneMap.get(names[i]).getWorldPosition(new THREE.Vector3()).distanceTo(boneMap.get(names[i+1]).getWorldPosition(new THREE.Vector3()))-x)),0);
  castRig.last={time,head:P[0].toArray(),tail:P[P.length-1].toArray(),joints:P.map(p=>p.toArray()),maxSegmentError:maxError,life,headDistance};
  if(maxError>.002)throw Error('Cast segment length error '+maxError);
  return {life,d};
}
window.__SKILL_CAST_DIAGNOSTICS__=()=>castRig.last;

function setPass(value) {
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
  if(CAST_MODE) initCastRig();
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
    camera: { type: 'orthographic', azimuth: 45, elevation: 31.3, frustumHeightLandscape: 7.8, frustumHeightDirectional: 13.0, directionalFrame: [768, 512], fixed: true },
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
      const time = ((performance.now() - start) / 1000) % (CAST_MODE ? CAST_LENGTH : DURATION);
      renderAt(time, currentDirection, Math.max(1, window.innerWidth), Math.max(1, window.innerHeight), 'rgba');
      requestAnimationFrame(tick);
    };
    requestAnimationFrame(tick);
  }
}).catch(showError);
