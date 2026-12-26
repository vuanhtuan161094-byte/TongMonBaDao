// F15. The stock clock schedules only the approaching rain. Ground
// illumination and splinters require an actual area or blade cue.
function deposit(map, p, angle, w, h, opacity, add = false, anchor = 0.5) {
  if (opacity <= 0 || !map.naturalWidth || layer === (add ? 'body' : 'light')) return
  ctx.save()
  ctx.translate(...p)
  ctx.rotate(angle)
  ctx.globalAlpha = sat(opacity)
  if (add) ctx.globalCompositeOperation = 'lighter'
  ctx.drawImage(map, -anchor * w, -h * 0.5, w, h)
  ctx.restore()
}
function starSword(p, a, l, alpha, roll) {
  if (layer !== 'light' && sky.steel.naturalWidth) {
    ctx.save()
    ctx.translate(...p)
    ctx.rotate(a)
    const k = Math.round(3.5 + 3.5 * cos(roll))
    ctx.globalAlpha = sat(alpha)
    ctx.drawImage(
      sky.steel,
      512 * (k % 4),
      192 * Math.floor(k / 4),
      512,
      192,
      (-l * 486) / 512,
      (-l * 96) / 512,
      l,
      (l * 192) / 512,
    )
    ctx.restore()
  }
  const jewel = polar(p, a, -l * 0.75)
  light(jewel, 'tide', l * 0.28, alpha * 0.56)
  deposit(sky.stream, p, a, l, l * 0.14, alpha * 0.36, true, 1)
}
// F19 history technique, evaluated from the F15 clock so seeks are deterministic.
// Arc distance drives UV, never the frame index. Each strip follows the previous tip.
function wake(path, v, life, l, alpha, seed) {
  const t = Math.min(1, v),
    lo = Math.max(0, v - life)
  if (lo >= t || alpha <= 0) return
  const pts = [path(t)],
    dist = [0]
  for (let n = 1; n <= 16; n++) {
    const p = path(t - ((t - lo) * n) / 16),
      q = pts[n - 1]
    pts.push(p)
    dist.push(dist[n - 1] + Math.hypot(p[0] - q[0], p[1] - q[1]))
  }
  const span = dist[16]
  if (span < 2) return
  const fade = alpha * sat(span / (l * 1.5))
  for (let n = 1; n <= 16; n++) {
    const p = pts[n],
      q = pts[n - 1],
      a = bearing(p, q),
      len = dist[n] - dist[n - 1]
    const u = dist[n] / span,
      x = 768 * (1 - u),
      w = (768 * len) / span
    if (len < 0.01) continue
    ctx.save()
    ctx.translate(...p)
    ctx.rotate(a)
    const width = l * (0.4 + 0.36 * u) * (0.9 + 0.1 * cos(seed + u * 9 - time * 14))
    if (layer !== 'light') {
      ctx.globalAlpha = sat(fade * (0.38 + 0.42 * noise(seed + 9)))
      ctx.drawImage(sky.current, x, 0, w, 128, 0, -width / 2, len + 0.6, width)
    }
    if (layer !== 'body') {
      ctx.globalCompositeOperation = 'lighter'
      ctx.globalAlpha = sat(fade * (0.36 + 0.19 * cos(seed + u * 8 + time * 18)))
      ctx.drawImage(sky.current, x, 0, w, 128, 0, -width * 0.31, len + 0.6, width * 0.62)
      ctx.globalAlpha = sat(fade * 0.73 * (1 - u) ** 0.63)
      ctx.drawImage(sky.stream, 152, 0, 18, 192, 0, -width * 0.14, len + 0.45, width * 0.28)
    }
    ctx.restore()
  }
  for (let n = 0; n < 15; n++) {
    const d = noise(seed * 37 + n),
      z = (d + time * (0.66 + 0.19 * d)) % 1
    const k = 1 + Math.floor(z * 15),
      a = bearing(pts[k], pts[k - 1])
    const p = polar(
      mix(pts[k - 1], pts[k], z * 15 + 1 - k),
      a + 1.57,
      l * (noise(seed * 13 + n) - 0.5) * (0.28 + z * 0.78),
    )
    deposit(
      sky.stream,
      p,
      a,
      l * (0.11 + 0.7 * d),
      l * (0.028 + 0.11 * d),
      fade * sin(z * Math.PI) * 0.94,
      true,
    )
  }
}
function descend(stock) {
  const s = zoom,
    center = project(stock.origin)
  for (let wave = 0; wave < 4; wave++) {
    const dt = time - stock.ready - 0.55 * wave
    if (dt < -(wave ? 0.55 : 0.3) || dt > 0.325) continue
    const count = stock.total || (stock.inv ? 18 : age === 1 ? 6 : 12)
    for (let i = 0; i < count; i++) {
      const j = i + wave * 113,
        b = wave ? j * 2.39996 : (tau * i) / count
      const r = wave ? 3.92 * Math.sqrt((i + 0.5) / count) : mastery >= 50 ? 3.2 : 2
      const end = project(add(stock.origin, { x: cos(b), y: sin(b) }, r))
      const a = 0.88
      const depth = 0.94 + (end[1] - center[1]) * 0.0015
      const duration = wave ? 0.38 + 0.16 * noise(j + 6) : 0.26 + 0.04 * noise(j + 6)
      const v = (1 + dt / duration) ** (0.78 + 0.61 * noise(j + 17))
      if (dt < -duration) continue
      if (v <= 0) continue
      const l = s * depth * (115 + 49 * noise(j + 5))
      const path = (t) => {
        const h = (1 - t ** 1.38) * s * (570 + 245 * noise(j))
        return polar(end, a, -h)
      }
      const alpha = sat(v * 6) * (0.72 + 0.27 * noise(j + 41)),
        p = path(Math.min(1, v))
      wake(path, v, 0.79, l, alpha * sat(1 - Math.max(0, dt) / 0.325) ** 1.45, j)
      if (dt >= -1e-7) continue
      const dir = bearing(path(Math.max(0, v - 0.008)), p)
      starSword(p, dir, l, alpha, time * 9 + j)
      light(p, 'ice', l * 0.34, alpha * 0.8)
    }
  }
}
function frost(p, u, r) {
  const size = r * camZoom * 35.355
  pressure(p, u, size)
  // Ground cue only. Short sheets break away from the incoming direction.
  for (let i = 0; i < 13; i++) {
    const b = i * 2.4,
      v = sat(u * (1.25 + 0.64 * noise(i + 33)))
    const q = polar(p, b, size * (0.24 + 0.55 * noise(i + 17)), 0.52)
    const a = -1.57 + cos(b) * 1.17
    const l = zoom * (48 + 105 * noise(i + 14))
    print(
      'surge',
      i % 4 ? 'tide' : 'ice',
      polar(q, a, l * v * 0.52),
      a,
      l * (0.33 + 0.85 * ease(v)),
      0.5,
      (1 - v) ** 1.7 * 0.84,
      i,
    )
  }
  for (let i = 0; i < 17; i++) {
    const a = i * 2.4,
      span = size * (0.13 + 0.76 * noise(i + 81))
    const q = polar(p, a, span * (0.43 + 0.68 * ease(u)), 0.52)
    const w = size * (0.55 + 0.65 * noise(i + 7)) * (0.44 + 0.75 * ease(u * 2))
    const density = (1 - u) ** 1.2
    deposit(sky.cloud, q, sin(i) * 0.24 + 0.16 * u, w, w * 0.47, density * 0.24)
    deposit(
      sky.cloud,
      move(q, 0, -u * 35 * zoom),
      cos(i) * 0.15 - u * 0.18,
      w * 0.81,
      w * 0.43,
      density * 0.146,
      true,
    )
  }
  light(p, 'tide', size, 0.39 * (1 - u) ** 3, 0.51)
  for (let i = 0; i < 112; i++) {
    const b = i * 2.4,
      v = sat(u * (1 + noise(i) * 0.86)),
      h = (29 + noise(i + 9) * 65) * 4 * v * (1 - v)
    const q = move(polar(p, b, size * Math.sqrt(noise(i + 1)) * (0.67 + 0.42 * ease(v)), 0.52), 0, -h * zoom)
    const l = zoom * (7 + noise(i + 117) * 32)
    deposit(sky.stream, q, b + 1.4 * v, l, l * 0.45, (1 - v) * 0.94, true, 1)
    if (i % 8 === 0) glint(q, b, 'moon', l * 0.48, (1 - v) ** 2)
  }
}
function returnRain(f, o, z, u) {
  const lift = f.kind === 'group',
    count = lift ? f.n : 1
  for (let i = 0; i < count; i++) {
    const b = (tau * i) / count
    const start = lift ? project(add(f.a, { x: cos(b), y: sin(b) }, mastery >= 50 ? 3.2 : 2)) : project(f.a)
    const height = lift ? zoom * (135 + noise(i) * 182) : 0
    // The cue supplies the actual destination and lifetime. No new impacts.
    const path = (t) => {
      const h = sin(t * Math.PI)
      return move(mix(start, z, t * t * (3 - 2 * t)), 0, -height * h)
    }
    const tip = path(u),
      a = bearing(path(Math.max(0, u - 0.01)), path(Math.min(1, u + 0.01)))
    const alpha = sat((1 - u) * 5),
      l = (lift ? 99 : 78) * zoom
    wake(path, u, 0.43, l, alpha * (lift ? 0.65 : 1), i + 23)
    starSword(tip, a, l, alpha, time * 10 + i)
  }
}
// Only the real area cue owns the pressure front and the displaced earth.
function pressure(p, u, size) {
  const front = ease(u * 1.75),
    tail = (1 - u) ** 2
  for (let i = 0; i < 28; i++) {
    const b = i * 2.39996,
      d = noise(i + 76),
      r = size * (0.25 + front * (0.53 + 0.39 * d))
    const q = polar(p, b, r, 0.52)
    const a = atan2(0.52 * cos(b), -sin(b))
    deposit(sky.cloud, q, a, size * (0.29 + d * 0.51), size * (0.09 + 0.16 * d), tail * 0.55)
    deposit(sky.current, q, a, size * (0.56 + 0.54 * d), size * 0.25, tail * (0.12 + 0.51 * d), true)
    const v = sat(u * (1.09 + d * 0.86))
    const base = polar(p, b, size * (0.16 + v * (0.69 + d * 0.45)), 0.52)
    const h = (42 + 115 * noise(i + 147)) * zoom * 4 * v * (1 - v)
    const w = zoom * (7 + 18 * noise(i + 40))
    deposit(sky.chip, move(base, 0, -h), b + v * (4 + d * 7), w, w * (0.5 + d * 0.43), sat(5 * (1 - v)))
    deposit(sky.stream, move(base, 0, -h), b + v * 4, w * 1.6, w * 0.6, tail * 0.87, true)
  }
}
// A pressure jet travels back up the entry axis at the actual planted point.
function pierce(p, u, s) {
  const seed = Math.floor(p[0] + 7 * p[1])
  const f = (1 - u) ** 3 * (0.24 + 0.26 * noise(seed))
  light(p, 'ice', 76 * s, f, 0.46)
  for (let i = 0; i < 7; i++) {
    const d = noise(seed + i + 55),
      a = 0.88 + Math.PI + (d - 0.5) * 1.46
    const l = (53 + 104 * noise(seed + i + 8)) * s
    const q = polar(p, a, l * ease(u) * 0.68)
    deposit(sky.current, q, a, l * (0.47 + 0.53 * ease(u)), l * 0.37, f * 0.8, true, 0.14)
    deposit(sky.stream, q, a, l * 0.76, l * 0.19, f, true, 0.18)
  }
}
