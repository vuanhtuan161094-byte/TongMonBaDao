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
  await page.goto(url + '?capture=1', { waitUntil: 'networkidle', timeout: 120000 });
  await page.waitForFunction(() => window.__DRAGON_READY__ === true, null, { timeout: 120000 });
  const info = await page.evaluate(() => window.__DRAGON_INFO__);
  await page.evaluate(() => window.__renderAt(0.18, 45, 1280, 720, 'rgba'));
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

  const videoDir = path.join(out, '_video_frames');
  await fs.mkdir(videoDir, { recursive: true });
  await page.setViewportSize({ width: 1280, height: 720 });
  await page.evaluate(() => {
    document.documentElement.style.background = '#060a14';
    document.body.style.background = 'radial-gradient(ellipse at 51% 47%, rgba(255,183,92,.18) 0%, rgba(255,183,92,.055) 22%, transparent 48%), radial-gradient(ellipse at 50% 58%, rgba(56,166,177,.12) 0%, transparent 56%), radial-gradient(ellipse at 17% 18%, rgba(75,115,157,.12) 0%, transparent 34%), radial-gradient(ellipse at 84% 82%, rgba(145,83,42,.09) 0%, transparent 36%), linear-gradient(135deg,#101b2b 0%,#07101c 48%,#030711 100%)';
  });
  for (let i = 0; i < duration * videoFps; i++) {
    const t = i / videoFps;
    await page.evaluate(({ time }) => window.__renderAt(time, 45, 1280, 720, 'rgba'), { time: t });
    await page.screenshot({
      path: path.join(videoDir, String(i).padStart(4, '0') + '.png'),
      fullPage: false,
      omitBackground: false,
      animations: 'disabled'
    });
  }
  const videoPath = path.join(out, 'eastern_dragon_spectral_1280x720.mp4');
  execFileSync('ffmpeg', [
    '-y', '-hide_banner', '-loglevel', 'error',
    '-framerate', String(videoFps),
    '-i', path.join(videoDir, '%04d.png'),
    '-c:v', 'libx264', '-preset', 'medium', '-crf', '18',
    '-pix_fmt', 'yuv420p', '-movflags', '+faststart',
    videoPath
  ], { stdio: 'inherit' });
  await fs.rm(videoDir, { recursive: true, force: true });

  await page.setViewportSize({ width: 512, height: 512 });
  await page.evaluate(() => {
    document.documentElement.style.background = 'transparent';
    document.body.style.background = 'transparent';
  });

  // Directional fit gate: sample beginning, hero midpoint and final settle for every
  // world-space heading. The camera remains fixed; the actor must fit without cropping.
  const directionalBounds = [];
  for (const angle of directions) {
    for (const time of [0.18, 3.0, 5.82]) {
      await page.evaluate(({ time, angle }) => window.__renderAt(time, angle, 512, 512, 'rgba'), { time, angle });
      const bounds = await page.evaluate(() => {
        const source = document.querySelector('#stage');
        const probe = document.createElement('canvas');
        probe.width = source.width;
        probe.height = source.height;
        const context = probe.getContext('2d', { willReadFrequently: true });
        context.drawImage(source, 0, 0);
        const pixels = context.getImageData(0, 0, source.width, source.height).data;
        let left = source.width, top = source.height, right = -1, bottom = -1, alphaPixels = 0;
        for (let y = 0; y < source.height; y++) {
          for (let x = 0; x < source.width; x++) {
            if (pixels[(y * source.width + x) * 4 + 3] > 8) {
              alphaPixels++;
              if (x < left) left = x;
              if (x > right) right = x;
              if (y < top) top = y;
              if (y > bottom) bottom = y;
            }
          }
        }
        if (right < left || bottom < top) return { empty: true, alphaPixels: 0, margin: 0 };
        return {
          left, top, right, bottom,
          width: right - left + 1,
          height: bottom - top + 1,
          alphaPixels,
          margin: Math.min(left, top, source.width - 1 - right, source.height - 1 - bottom)
        };
      });
      directionalBounds.push({ direction: angle, time, ...bounds });
      if (bounds.empty || bounds.margin < 3) {
        throw new Error('Directional silhouette is empty or cropped: ' + JSON.stringify({ direction: angle, time, bounds }));
      }
    }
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
      await page.evaluate(({ time, angle }) => window.__renderAt(time, angle, 512, 512, 'rgba'), { time, angle });
      await page.screenshot({
        path: path.join(rgbaDir, stem),
        fullPage: false,
        omitBackground: true,
        animations: 'disabled'
      });
      await page.evaluate(({ time, angle }) => window.__renderAt(time, angle, 512, 512, 'emission'), { time, angle });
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
      directional_silhouette_bounds: directionalBounds
    },
    outputs: {
      video: { file: path.basename(videoPath), width: videoInfo.width, height: videoInfo.height, fps: videoInfo.r_frame_rate, duration: Number(videoInfo.duration) },
      rgba: { directory: 'rgba/', width: 512, height: 512, fps: sequenceFps, frames_per_direction: sequenceFrames, directions: directions.length, total_frames: sequenceFrames * directions.length, format: 'PNG RGBA' },
      emission: { directory: 'emission/', width: 512, height: 512, fps: sequenceFps, frames_per_direction: sequenceFrames, directions: directions.length, total_frames: sequenceFrames * directions.length, format: 'PNG RGBA emission mask' }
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
} catch (error) {
  await fs.writeFile(path.join(out, 'browser-errors.json'), JSON.stringify({ consoleErrors, pageErrors }, null, 2) + '\n');
  await fs.writeFile(path.join(out, 'capture-error.txt'), (error.stack || error.message || String(error)) + '\n');
  throw error;
} finally {
  if (browser) await browser.close();
  await server.close();
}
