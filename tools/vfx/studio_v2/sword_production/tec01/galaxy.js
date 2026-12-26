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
    ctx.rotate(a - Math.PI / 2)
    const width = l * (0.34 + 0.074 * cos(roll))
    ctx.globalAlpha = sat(alpha)
    ctx.drawImage(sky.steel, -width / 2, -l, width, l)
    ctx.restore()
  }
  const jewel = polar(p, a, -l * 0.75)
  light(jewel, 'tide', l * 0.28, alpha * 0.56)
  deposit(sky.stream, p, a, l, l * 0.14, alpha * 0.36, true, 1)
}
function meteor(p, a, l, alpha, i) {
  const k = i % 4 ? 'tide' : 'ice'
  const length = l * (2.35 + 0.87 * cos(i * 6 + time * 9))
  deposit(sky.stream, p, a, length, l * 1.17, alpha * 0.62, false, 1)
  deposit(sky.stream, p, a, length * 0.91, l * 0.69, alpha * 0.49, true, 1)
  starSword(p, a, l, alpha, time * 11 + i)
  for (let j = 0; j < 3; j++) {
    const t = (noise(29 * i + j) + time * 2.1) % 1
    const q = polar(polar(p, a, -t * length), a + 1.57, (noise(i + j) - 0.5) * l * 0.34 * t)
    deposit(sky.stream, q, a + 0.025 * sin(i + j), l * 0.55, l * 0.09, alpha * (1 - t), true, 1)
  }
  light(p, k, l * 0.31, alpha * 0.67)
}
function descend(stock) {
  const s = zoom,
    center = project(stock.origin)
  for (let wave = 0; wave < 4; wave++) {
    const dt = time - stock.ready - 0.55 * wave
    if (dt < -0.54 || dt > 0.16) continue
    // SMD01 §17. Four waves of 6/12/18, never extra paid contacts.
    const count = stock.total || (stock.inv ? 18 : age === 1 ? 6 : 12)
    for (let i = 0; i < count; i++) {
      const j = i + wave * 113,
        b = wave === 0 ? (tau * i) / count : j * 2.39996
      const r = wave === 0 ? (mastery >= 50 ? 3.2 : 2) : 3.92 * Math.sqrt((i + 0.5) / count)
      const end = project(add(stock.origin, { x: cos(b), y: sin(b) }, r))
      const a = 0.88 + 0.065 * cos(b) + 0.1 * sin(wave * 2)
      const depth = 0.89 + (end[1] - center[1]) * 0.0015
      const duration = 0.25 + (wave ? 0.25 : 0.05) * noise(j + 6)
      const progress = 1 + (dt - (wave && i % 3 ? 0.083 * noise(j + 11) : 0)) / duration
      if (progress <= 0) continue
      const v = sat(progress)
      const h = (1 - v ** 1.86) * s * (470 + 145 * noise(j))
      const q = polar(end, a, -h)
      const alpha =
        sat(progress * 4) *
        sat(1 - Math.max(0, dt - (wave && i % 3 ? 0.083 * noise(j + 11) : 0)) * 13) *
        (0.69 + 0.29 * noise(j + 41))
      if (!wave && dt >= 0) continue
      meteor(q, a, s * depth * (76 + 47 * noise(j + 5)), alpha, j)
    }
  }
}
function frost(p, u, r) {
  const size = r * camZoom * 35.355
  for (let i = 0; i < 17; i++) {
    const a = i * 2.4,
      span = size * (0.13 + 0.76 * noise(i + 81))
    const q = polar(p, a, span * (0.43 + 0.68 * ease(u)), 0.52)
    const w = size * (0.55 + 0.65 * noise(i + 7)) * (0.44 + 0.75 * ease(u * 2))
    const density = (1 - u) ** 1.2
    deposit(sky.cloud, q, sin(i) * 0.24 + 0.16 * u, w, w * 0.47, density * 0.41)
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
  const a = bearing(o, z)
  if (f.kind === 'flight') {
    const v = mix(project(f.a), z, u)
    meteor(move(v, 0, -sin(u * Math.PI) * 26 * zoom), a - 0.42 * cos(u * Math.PI), 87 * zoom, 1, f.start)
  } else {
    for (let i = 0; i < f.n; i++) {
      const b = (tau * i) / f.n
      const start = project(add(f.a, { x: cos(b), y: sin(b) }, mastery >= 50 ? 3.2 : 2))
      const tip = mix(start, z, ease(u))
      const height = zoom * (85 + noise(i) * 136)
      const angle = atan2(
        3 * (1 - u) ** 2 * (z[1] - start[1]) - Math.PI * height * cos(Math.PI * u),
        3 * (1 - u) ** 2 * (z[0] - start[0]),
      )
      meteor(move(tip, 0, -sin(u * Math.PI) * height), angle, 81 * zoom, 1 - u ** 2, i)
    }
  }
}
