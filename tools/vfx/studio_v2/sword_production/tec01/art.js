// Each strand follows its own moving pressure field. Normals are in local
// screen space. Width, extinction and colour are independent along the arc.
const sat = (x) => clamp(x, 0, 1)
function local(p, a, x, y, alpha, draw) {
  if (layer === 'light' || alpha <= 0) return
  ctx.save()
  ctx.translate(...p)
  ctx.rotate(a)
  ctx.scale(x, y)
  ctx.globalAlpha *= sat(alpha)
  draw()
  ctx.restore()
}
function inkPath(path, paint, edge, w = 1) {
  const g = typeof path === 'string' ? new Path2D(path) : path
  if (paint) {
    ctx.fillStyle = paint
    ctx.fill(g)
  }
  if (edge) {
    ctx.lineWidth = w
    ctx.strokeStyle = edge
    ctx.stroke(g)
  }
}
function strand(l, r, center, width, paint, n = 30) {
  const contour = new Path2D(),
    other = []
  for (let i = 0; i <= n; i++) {
    const x = l + ((r - l) * i) / n,
      h = center(x),
      w = width(x, i / n)
    contour.lineTo(x, h - w)
    other.push([x, h + w])
  }
  for (let i = n; i >= 0; i--) contour.lineTo(...other[i])
  contour.closePath()
  inkPath(contour, paint)
}
function glint(p, a, k, w, fade) {
  local(p, a, w, w, fade, () => {
    inkPath('M-1 0 Q-.045 -.009 0 -.37 Q.021 -.013 .88 0 Q.021 .015 0 .42 Q-.024 .025 -1 0', '#fffce0')
  })
  light(p, k, w * 0.84, fade)
}
// Gold leaf at first contact. The delayed Water cue has bifurcating
// breakers, with negative space between the different streams.
function current(o, z, k, u, water, fork) {
  const L = len(o, z),
    a = bearing(o, z),
    v = 1 - u
  if (L < 1) return
  const phase = (water && age === 2 ? 10 : 6) * u + (fork ? 1.4 : 0),
    [dark, mid, ice] = dye[k]
  const h = (water ? (fork ? 0.83 : 1) : 0.78) * zoom
  const core = (x) =>
    sin(Math.PI * x) *
    ((water ? (age === 2 ? 12 * sin(9 * x - phase) : 8 * sin(5 * x - phase)) : 12 * cos(phase * 0.58)) +
      (fork ? -5 : 1))
  const crest = (x) => sin(Math.PI * x) ** 0.75 * sat((1 - x) * 5)
  local(o, a, L, h, v ** 1.35, () => {
    const wash = (...s) => gradient(ctx, [0, 0], [1, 0], s)
    for (const side of [-1, 1]) {
      const spread = water ? (age === 2 ? 16 : 10) : 6
      const y = (x) =>
        core(x) + side * crest(x) * (spread * (0.76 + 0.38 * cos(8 * x - phase + side)) + u * 17)
      const w = (x) => crest(x) * (3.5 + 3 * sin(x * 9 - phase + side) + 1.6 * cos(17 * x - phase))
      strand(0, 1, y, (x) => abs(w(x)) + crest(x) * 2, wash(mid + '00', dark + 'b0', mid + 'e8', dark, ice))
      strand(
        0,
        1,
        (x) => y(x) - side * w(x) * 0.8,
        (x) => crest(x) * 2,
        wash(mid + '00', mid, ice, '#fff7d8', ice),
      )
      for (let i = 0; i < 17; i++) {
        let t = noise(i + 46),
          b = (i + 1) / 18
        let left = (t + u * 0.56) % 1,
          right = Math.min(1, left + 0.06 + 0.39 * noise(i + 8))
        strand(
          left,
          right,
          (x) =>
            y(x) +
            side *
              crest(x) *
              (b * 15 - 6 + 3 * sin(18 * x - phase + b * 5) + sin(37 * x - phase * 2 + b)) *
              (1 + u),
          (x, f) => sin(f * Math.PI) * (0.32 + 1.41 * t),
          i % 3 ? ice + 'af' : '#fffdea',
          12,
        )
      }
      if (water) {
        const loc = 0.23 + u * 0.55
        for (let j = 0; j < 7; j++) {
          let at = loc + j * 0.027,
            base = y(at)
          local([at, base], 0, 1 / L, side, 1, () => {
            ctx.rotate(-0.6 + sin(j * 0.82 + phase) * 0.51)
            inkPath(
              'M-27 7 Q-9 7 -11 14 Q-8 11 -12 9 Q-5 13 -8 17 Q1 12 3 0 Q-8 6 -27 7',
              j % 2 ? ice + 'ba' : mid + '99',
            )
          })
        }
      }
    }
    strand(0, 1, core, (x) => crest(x) * (9 - 4 * x), wash(dark + '00', dark, mid, ice, mid))
    strand(0, 1, core, (x) => crest(x) * (4 - 2 * x), wash(ice + '00', ice, '#fff7d0', '#ffffff', ice))
    strand(
      0.1,
      1,
      (x) => core(x) + 2 * crest(x),
      (_, b) => sin(Math.PI * b) * 1.05,
      '#fff',
    )
    for (let i = 0; i < 28; i++) {
      let x = (noise(i + 78) + 0.45 * u) % 1
      let e = (i % 2 ? 1 : -1) * crest(x) * (10 + noise(i) * 27 + u * 14)
      local([x, core(x) + e], 0, 1 / L, 1, 0.88, () => {
        ctx.rotate(-e * 0.014)
        inkPath('M-7 0 Q2 -3 2 0 Q2 2 -7 0', i % 4 ? ice : '#fff3c3')
      })
    }
  })
  for (let i = 1; i < 7; i++)
    light(
      move(mix(o, z, i / 7), -sin(a) * core(i / 7) * h, cos(a) * core(i / 7) * h),
      k,
      36 * h,
      0.48 * v * v,
    )
}
function spray(o, k, u, f) {
  const parent = fx.find(
    (g) => g.id === f.id && g.kind === 'line' && g.start === f.start && d(g.b, f.a) < 0.02,
  )
  const a = parent ? bearing(move(project(parent.a), 0, -44 * zoom), o) : 0.4
  glint(o, a - 0.88, k, 52 * zoom * (1 - u), sat(1 - 3.6 * u))
  local(o, a, zoom, zoom, 1 - u, () => {
    for (let j = 0; j < 24; j++) {
      const b = (noise(j) - 0.5) * 3.9 + (j % 5 ? 0 : Math.PI),
        r = (10 + noise(j + 17) * 69) * ease(u)
      local([r * cos(b), r * sin(b) + 40 * u * u], b + 0.9 * u, 1 - u, 1 - u, 1, () => {
        inkPath('M-27 0 C-13 -1 4 -6 3 0 Q2 3 -27 0', j % 4 ? dye[k][2] : '#fff0b5')
      })
    }
  })
}
// Swallow in banking flight. Hand, elbow and tail streamers lag the breast.
function yan(p, a, u, roll, w, alpha) {
  const kick = sin(8.8 * u - 0.6),
    sweep = sin(8.8 * u - 1.8)
  local(p, a, w, w, alpha, () => {
    for (let sign of [-1, 1]) {
      local([-10, sign * 3], sign * (0.11 + kick * 0.14), 1, sign, 1, () => {
        inkPath(
          'M15 0 Q-4 4 -23 1 Q-44 1 -92 27 Q-55 2 -39 0 Q-67 3 -72 -2 Q-31 1 3 -10',
          gradient(ctx, [-87, 6], [5, 1], ['#6cd6ff00', '#9a71eb', '#321747', '#c7ebff']),
        )
        inkPath('M-10 -3 Q-44 1 -78 22 Q-58 8 -22 -4 M-31 3 Q-73 18 -98 16 Q-73 16 -32 0', '#faecff')
      })
    }
    for (const side of [-1, 1]) {
      const span = 0.75 + 0.28 * kick + side * 0.21 * roll
      local([8, side * 3], -side * (0.24 * kick + 0.25 * roll), 1, side * span, 1, () => {
        const g = gradient(ctx, [-52, 60], [20, 10], ['#fce5ff', '#d597ff', '#6137b1', '#1e285b', '#acebff'])
        local([-3, 24], -sweep * 0.36, 1, 1, 1, () => {
          inkPath(
            'M14 -4 Q9 26 -64 43 Q-42 33 -34 23 L-49 28 Q-23 13 -23 7 L-30 11 Q-19 -2 -16 -12Z',
            g,
            '#e5daff',
            1.4,
          )
          for (let j = 0; j < 5; j++)
            inkPath(
              'M8 -4 Q-7 20 ' + (-59 + 8 * j) + ' ' + (42 - 6 * j) + ' Q-4 14 8 -4',
              j % 2 ? '#6adcff' : '#f7dbff',
            )
        })
        inkPath('M-25 -4 Q-31 5 -26 17 L-30 13 Q-30 23 -17 28 Q-6 36 12 18 Q20 13 15 0Z', g)
        inkPath('M12 -4 Q29 26 -22 44 Q24 20 5 0 M-14 0 Q-33 13 -15 23 Q-27 14 -14 0', '#fff6ff')
        inkPath('M9 8 Q-2 31 -21 27 L-15 24 L-26 15 Q-8 27 9 8', '#bc9afa')
      })
    }
    inkPath(
      'M-52 -6 C-28 -3 -17 -17 8 -11 Q21 -18 26 -6 L39 -1 L24 2 Q19 9 11 8 Q-6 15 -34 1 L-58 10 L-30 -1Z',
      gradient(ctx, [0, -12], [0, 11], ['#aff6ff', '#6d4ed4', '#191d50', '#fff4eb']),
      '#d8efff',
      1.1,
    )
    inkPath('M-20 1 Q3 -3 12 2 Q-3 13 -20 1 M10 -6 L21 -4 Q14 0 10 -6', '#ffedf1')
  })
  light(p, 'plum', 64 * w, alpha * 0.56)
}
function slip(o, z, a, u) {
  const s = zoom,
    v = 1 - u,
    flap = sin(u * 6),
    L = len(o, z)
  const flight = ease(u * 1.48)
  const back = polar(o, a, -s * 65)
  for (let j = 0; j < 3; j++) {
    const h = clamp(flight - j * 0.32, 0, 1)
    local(mix(o, z, h), 0, s, s, 0.34 * v * (1 - 0.25 * j), () => {
      ctx.transform(1, 0, -cos(a) * 0.4, 1, 0, 0)
      inkPath(
        'M-3 -29 Q-12 -36 -9 -43 Q-5 -52 4 -49 Q14 -46 6 -30 L17 -14 L10 -4 L6 -11 Q9 6 26 29 L4 21 L-6 11 L-23 31 L-9 5 L-33 19 Q-17 -10 -18 -15 Z',
        gradient(ctx, [0, -47], [0, 29], ['#d5fffc', '#ae94ff', '#5137a733']),
        '#bea9ff',
      )
    })
  }
  local(back, a, 1, 1, v, () => {
    const end = L + 65 * s
    for (let sign of [-1, 1]) {
      const mid = (x) => sign * (0.03 + 0.16 * flap) * end * sin((Math.PI * x) / end)
      strand(
        0,
        end,
        mid,
        (x, t) => sin(Math.PI * t) * 5 * v,
        gradient(ctx, [0, 0], [end, 0], ['#43279400', '#1e144a', '#7649bf', '#9fffff']),
      )
      strand(
        0,
        end,
        (x) => mid(x) + sign * 3 * v,
        (x, t) => sin(Math.PI * t) * 1.35,
        '#efe8ff',
      )
    }
  })
  const bird = move(mix(o, z, flight), 0, -s * (17 + 29 * sin(Math.PI * u)))
  yan(bird, a - 0.34 * flap, u, sin(a), s * (0.88 + 0.16 * age), sat(v * 2))
  for (let i = 0; i < 4; i++) {
    const t = u * 4 + 0.8 * i
    const loc = move(o, cos(t) * 33 * s, (44 + sin(t) * 15 - 29 * u) * s)
    print('petal', i % 2 ? 'plum' : 'moon', loc, t + 1.4, 32 * s * v, 1, 0.76 * v)
  }
}
// The coverts roll over the primaries. The long outer feathers follow
// the wrist on the downstroke; embers shed from the trailing edge.
function firePlume(origin, angle, size, thick, bend, heat, pure) {
  local(origin, angle, size / 100, thick, 1, () => {
    const axis = (x) => bend * sin(x * 0.0314) + 0.0008 * x * x * sin(heat - x * 0.035)
    const gold = pure ? '#ffe681' : '#ff8826'
    const body = gradient(ctx, [0, 0], [100, 0], ['#631135', '#a41528', '#ee2920', gold, '#fff4ac'])
    const half = (x, t) => Math.pow(sin(Math.PI * t), 0.72) * (11 - 4 * t) * (1 + 0.11 * sin(x * 0.64))
    strand(0, 100, axis, half, body)
    strand(
      0,
      100,
      (x) => axis(x) - half(x, x / 100) * 0.71,
      (_, v) => 3 * sin(v * Math.PI),
      gradient(ctx, [0, 0], [99, 0], ['#ff5916', gold, '#fffdbc']),
    )
    for (let i = 0; i < 9; i++) {
      const x = 8 + i * 7
      strand(
        x,
        x + 18,
        (y) => axis(y) + 8 * sin((y - x) * 0.08),
        (_, v) => sin(v * 3.14) * 1.4,
        i % 3 ? '#820f29ac' : '#ffcc47',
        8,
      )
    }
    strand(
      0,
      100,
      axis,
      (_, v) => sin(Math.PI * v) * (1.5 + 0.8 * cos(heat - v * 6)),
      pure ? '#fffdf1' : '#fff79b',
    )
    const tail = 118 + 13 * sin(heat)
    strand(
      65,
      tail,
      (x) => axis(x) - 0.18 * (x - 65) + 4 * sin(x * 0.12 - heat),
      (_, v) => sin(Math.PI * v) * 2.6,
      gradient(ctx, [63, 0], [tail, 0], [gold, '#ff741a', '#fb204400']),
    )
  })
}
function phoenix(p, foot, a) {
  const ttl = [4, 5, 6][age],
    dt = time - a.fire + ttl
  const u = ease(dt * 2.5),
    dy = sin(4.8 * dt),
    spring = sin(4.8 * dt - 0.94),
    pure = a.fireMode === 'true'
  const fade = sat((a.fire - time) * 4),
    s = zoom * (a.fireMode === 'wide' ? 1.23 : 0.78 + 0.11 * age)
  const open = 0.42 + u * 0.58
  light(foot, 'cinnabar', 167 * s, 0.63 * fade, 0.35)
  for (let side of [-1, 1]) {
    local(p, 0, side * s * open, s, fade, () => {
      const elbow = [33, -31 - 13 * dy],
        wrist = [75 + 12 * dy, -41 - 23 * spring]
      const reach = move(wrist, 42 + 12 * spring, -45 - 27 * spring)
      for (let row = 0; row < 3; row++) {
        let count = [10, 7, 5][row]
        for (let i = count - 1; i >= 0; i--) {
          let v = i / (count - 1),
            inner = v > 0.55
          let start = inner ? mix(elbow, [6, -2], (v - 0.55) / 0.45) : mix(wrist, elbow, v / 0.55)
          let phase = dt * 5.1 - 1.7 + 2.6 * v - 0.28 * row
          let pt = mix(reach, [48, 49], v)
          pt = move(pt, 52 * sin(Math.PI * v) + 13 * cos(phase), 18 * cos(phase) - 23 * (1 - u))
          let l = len(start, pt) * (1 - 0.26 * row) * (1 + 0.12 * cos(i * 2.2 + row))
          firePlume(
            start,
            bearing(start, pt) - row * 0.24,
            l,
            1.36 - 0.23 * row,
            (16 - 35 * v) * (0.9 - 0.18 * row) + 5 * sin(phase),
            dt * 11 - 5 * v,
            pure,
          )
        }
      }
      for (let j = 0; j < 3; j++) {
        let m = (j + 1) / 3
        strand(
          0,
          119,
          (x) =>
            -x * (0.72 + 0.18 * dy) +
            sin(x * 0.065 + spring) * 6 +
            13 * m +
            (22 * sin(x * 0.05 + dt * 3) * x) / 120,
          (x, v) => sin(Math.PI * v) * (5 - 3 * v),
          gradient(ctx, [0, 0], [110, 0], ['#ff381c', '#ffc138', '#fff09d', '#ff710500']),
        )
      }
      for (let j = 0; j < 39; j++) {
        const f = (dt * 0.83 + noise(j)) % 1,
          x = 20 + noise(j + 19) * 137
        local(
          [x + 14 * sin(f * 5 + j), 15 - 76 * f - 77 * noise(j + 4)],
          -1.5 + 0.5 * sin(f * 8 + j),
          1 - f,
          1 - f,
          1,
          () => {
            inkPath('M-7 0 Q3 -4 5 0 Q1 3 -7 0', j % 2 ? '#ffd854' : '#ff581a')
          },
        )
      }
    })
    for (let i = 1; i < 5; i++)
      light(move(p, side * 32 * i * s * open, (-31 - 14 * dy - 8 * i) * s), 'cinnabar', 68 * s, 0.38 * fade)
  }
}
// Jade decree. Dovetail pommel, double fuller, and gilt cloud guard.
function decree(tip, angle, l, alpha, k, roll = 1) {
  const [dark, tone, rim] = dye[k]
  local(tip, angle, l / 150, (l / 150) * roll, alpha, () => {
    const along = (...cs) => gradient(ctx, [-155, 0], [0, 0], cs)
    const gilt = gradient(ctx, [0, -18], [0, 18], ['#fff5b9', '#a15024', '#ffe7a2', '#994b26', '#fffcd9'])
    inkPath(
      'M-112 -4 L-147 -4 Q-151 -10 -158 -6 L-163 0 L-158 6 Q-151 10 -147 4 L-112 4Z',
      gilt,
      '#301c25',
      2,
    )
    for (let j = 0; j < 4; j++) inkPath('M' + (-142 + 6 * j) + ' -4 l3 8', null, dark, 3)
    inkPath('M-112 0 L-99 -11 L-23 -6 L0 0 L-23 6 L-99 11 Z', along(tone, dark, rim, dark, tone), rim, 1.7)
    inkPath('M-110 0 L-99 -11 L-23 -6 L0 0Z', along(dark, rim, '#fffdeb', tone, '#fffddc'))
    inkPath('M-114 0 L-87 -4 L-13 0 L-87 4Z', dark)
    inkPath('M-110 0 L-86 -2 L-16 0 L-86 2Z', rim)
    for (let side of [-1, 1])
      local([0, 0], 0, 1, side, 1, () => {
        inkPath(
          'M-83 0 Q-103 6 -98 11 Q-108 12 -100 18 L-93 17 Q-107 27 -113 11 L-121 14 L-116 2 L-128 0Z',
          gilt,
          '#67312a',
          1.3,
        )
        inkPath('M-112 0 Q-109 17 -101 15 Q-107 14 -108 0 L-88 0 L-105 5', tone)
      })
    inkPath('M-116 0 L-109 -6 L-100 0 L-109 6Z', tone, rim, 2)
    const x = -93 + 80 * ((time * 2) % 1)
    inkPath('M' + x + ' -6 l-9 11 5 0 10 -11Z', '#fffbeeac')
  })
}
function cohort(o, z, u, f) {
  const normal = bearing(o, z) + tau / 4
  const n = f.n,
    stack = n > 3
  for (let i = 0; i < n; i++) {
    const tier = Math.floor(i / 3),
      side = (i % 3) - 1,
      spread = side * 21 + (tier - 1.5) * (stack ? 25 : 0)
    const src = polar(polar(o, normal, spread * zoom), normal - tau / 4, -tier * 32 * zoom)
    const speed = sat(u * (1.27 - 0.09 * tier) + 0.09 * (1 - abs(side)))
    const travel = tier === 0 && side === 0 ? 1 : 0.13 + 0.87 * speed * speed
    const tip = polar(mix(src, z, travel), normal, side * zoom * 13 * sin(speed * 3.14))
    const a = bearing(src, z) + side * 0.32 * (1 - speed) ** 2,
      s = zoom * (stack ? 0.8 : 1.1) * (1 + 0.07 * tier)
    const opacity = sat((1 - u) * 2.7) * (0.83 + 0.15 * sin(i + time * 7))
    const key = stack && tier % 2 ? 'moon' : 'jade'
    const l = s * (69 - abs(side) * 6)
    const root = polar(tip, a, -l)
    local(root, a, s, s, opacity, () => {
      strand(
        -76,
        8,
        (x) => (side * 8 * sin(x * 0.03 + u) * x) / 88,
        (_, v) => sin(v * 3.14) * 3,
        gradient(ctx, [-88, 0], [0, 0], ['#08635800', '#00cca55a', '#ffffb9']),
      )
    })
    decree(tip, a, l, opacity, key, 1.16 + 0.2 * sin(i + u * 5))
    light(root, key, 24 * s, 0.42 * opacity)
  }
}
function verdict(p, k, u, r) {
  const fade = 1 - u,
    reach = zoom * 87 * ease(4 * u)
  local(p, 0, 1, 0.52, fade, () => {
    for (let i = 0; i < 13; i++) {
      const a = (i * tau) / 13 + u * 0.3
      local([0, 0], a, reach / 87, reach / 87, 0.89, () => {
        inkPath(
          'M0 0 C15 11 46 -22 99 -8 Q76 -13 70 -23 Q70 -18 75 -15 C40 -21 18 6 0 0',
          gradient(ctx, [0, 0], [96, 0], ['#02394b00', '#80ffdd', '#d7ffd9', '#e2efaf00']),
        )
      })
    }
  })
  light(p, k, 129 * zoom, fade, 0.4)
  scatter(p, k, u, 112 * zoom, 26, -1.57, 2.8)
}
// Three ridges of the mountain. The bevels shear in opposition to a
// rotating inlay. Scrollwork and haze have independent depth and clocks.
function mountain(tip, angle, s, alpha, merge, descent) {
  const roll = 0.25 * sin(5 * time),
    k = merge ? 'moon' : 'sun'
  local(tip, angle, s, s, alpha, () => {
    const steel = gradient(
      ctx,
      [0, -230],
      [0, 0],
      ['#160e2a', '#e59034', '#791e0c', '#ffbe51', '#753c1d', '#ffc769', '#fff2aa'],
    )
    const gold = gradient(
      ctx,
      [-45, -204],
      [47, -200],
      ['#ffdf92', '#7d3521', '#fffacf', '#cd6e2a', '#773020', '#fff5b0', '#b25929'],
    )
    const hollow = gradient(ctx, [0, -166], [0, -7], ['#160f24', '#3a1b2c', '#914120', '#240e21', '#de7134'])
    inkPath('M-6 -208 L-7 -250 L-13 -258 L0 -274 L13 -258 L7 -250 L6 -208Z', gold, '#ffe7b7', 1.6)
    for (let j = 0; j < 6; j++) inkPath('M-7 ' + (-247 + j * 6) + ' l14 5', null, '#41162d', 3)
    for (let side of [-1, 1]) {
      local([0, 0], 0, side * (1 + roll * side), 1, 1, () => {
        inkPath(
          'M0 0 L17 -44 L21 -145 L27 -162 L21 -188 L0 -206 Z',
          side === 1 ? steel : gold,
          '#ffe6a0',
          1.8,
        )
        inkPath('M1 -6 L12 -56 L16 -158 L23 -166 L0 -193Z', side === 1 ? gold : steel)
        inkPath('M0 -34 L10 -83 L12 -149 L17 -163 L0 -179Z', hollow, '#fdc477')
        inkPath(
          'M0 -149 L35 -187 Q20 -183 64 -220 L38 -211 Q27 -191 15 -202 Q17 -218 36 -233 Q12 -225 0 -211Z',
          gold,
          '#ffe49d',
          1.6,
        )
        inkPath('M0 -167 Q29 -203 55 -214 Q33 -214 25 -202 Q29 -199 10 -198Z', '#5d2121')
        inkPath(
          'M7 -168 Q14 -190 31 -199 Q66 -224 51 -241 Q55 -224 27 -211 Q-4 -197 7 -168',
          steel,
          '#fff1a2',
          1.5,
        )
        inkPath(
          'M18 -163 Q48 -189 48 -165 C46 -145 23 -158 38 -170 Q29 -153 42 -162 Q50 -179 18 -155 L6 -137Z',
          gold,
        )
        inkPath('M0 -158 L20 -190 L0 -215Z', hollow, '#fff3b3', 2)
      })
    }
    inkPath('M0 -203 Q21 -185 0 -167 Q-21 -185 0 -203', merge ? '#73e1eb' : '#ffa435', '#fff5b8', 2)
    inkPath('M0 -200 Q-6 -183 0 -170 Q8 -182 0 -200 M0 -151 L2 -85 L0 -36 L-2 -85Z', '#ffffd9')
    for (let j = 0; j < 6; j++) {
      const ref = (time * 2 - j * 0.17) * tau
      local([0, -151 + j * 15], 0, 1, 1, 0.64 + 0.36 * sin(ref), () => {
        inkPath(
          j % 2 ? 'M-7 0 L-4 6 L4 -4 L6 1 M-5 -3 L5 5' : 'M-6 -4 L0 4 L6 -4 M-6 1 L0 8 L6 1',
          null,
          '#fff29c',
          2,
        )
      })
    }
    for (let j = 0; j < 19; j++) {
      const x = (noise(j + 9) - 0.5) * 84,
        y = -260 + ((noise(j) + time * 1.9) % 1) * 236
      local([x, y], 1.57, 1, 1, 0.7, () =>
        strand(
          -42 - 64 * descent,
          0,
          (v) => sin(v * 0.13 + j) * 2,
          (_, v) => sin(v * 3.14) * (1 + descent),
          '#ffef95',
        ),
      )
    }
  })
  const jewel = polar(tip, angle - 1.57, 185 * s)
  glint(jewel, angle, k, 41 * s, alpha)
  light(polar(tip, angle - 1.57, 119 * s), k, 62 * s, alpha * 0.51, 2.3)
}
const foothold = new WeakMap(),
  slopes = new WeakMap()
function mountainCast(a) {
  const dt = time - a.poseStart
  if (dt < 0 || dt > 1 || !targets(a).length) return
  if (foothold.get(a)?.at !== a.poseStart) foothold.set(a, { at: a.poseStart, pos: pt(targets(a)[0]) })
  const dest = foothold.get(a).pos
  const merge = chooseForm('F11', 'rare'),
    count = age === 2 && !merge ? 3 : 1
  for (let j = 0; j < count; j++) {
    const v = (dt - j * 0.25) / 0.5
    if (v <= 0 || v >= 1) continue
    const pos = merge ? dest : add(dest, { x: cos(j * 2.1), y: sin(j * 2.1) }, 0.3)
    const angle = [0, -0.38, 0.38][j]
    const s = zoom * (merge ? 1.5 : 1.15)
    const p = project(pos)
    const tip = polar(p, angle - 1.57, (154 - 28 * ease(v) - 126 * v ** 6) * zoom)
    mountain(tip, angle, s, ease(v * 1.6) * 0.86, merge, v ** 5)
    light(p, 'sun', 120 * zoom, v * 0.68, 0.28)
  }
}
function quake(p, u, reach) {
  const s = zoom,
    fade = 1 - u
  light(p, 'sun', 120 * s, fade, 0.38)
  local(p, 0, s, s * 0.52, fade, () => {
    for (let j = 0; j < 12; j++) {
      const a = j * 2.4,
        L = reach * (0.45 + 0.52 * noise(j + 14)) * ease(u * 6)
      local([0, 0], a, L / 100, 1, 1, () => {
        inkPath(
          'M0 -6 L19 -5 L35 1 L47 -7 L56 -8 L87 3 L99 2 L87 6 L55 -2 L34 9 L19 1 L0 5Z',
          '#21151c',
          '#a26034',
        )
        inkPath('M0 1 L20 -1 L35 5 L55 -5 L87 4 L56 -2 L34 7Z', '#ffdf86')
        inkPath('M42 2 l17 17 9 -2 18 9 -16 -6 -13 3Z', '#1c1221')
      })
    }
    for (let j = 0; j < 32; j++) {
      const a = (tau * j) / 32,
        L = reach * ease(2.2 * u) * (1 + 0.08 * sin(j * 19))
      local([cos(a) * L, sin(a) * L], a + 1.57, 1, fade, 0.68, () => {
        inkPath('M-32 9 Q-10 -7 5 0 Q18 -2 36 5 Q6 0 1 8 Q-14 3 -32 9', '#ffdf87')
      })
    }
  })
  for (let j = 0; j < 39; j++) {
    const a = j * 2.4,
      L = (0.2 + 0.89 * noise(j + 10)) * reach * s * ease(u * 1.9)
    const q = polar(p, a, L, 0.52)
    light(q, 'sun', s * 36, fade * 0.12)
    const h = (20 + 92 * noise(j * 7)) * sin(Math.PI * Math.min(1, u * 1.21))
    const scale = s * (0.28 + noise(j * 9) * 0.86)
    local(move(q, 0, -h * s), u * 6 + j, scale, scale, fade, () => {
      inkPath('M-7 -2 L1 -6 L8 1 L3 6 L-6 4Z', '#39222a', '#a6794e')
      inkPath('M-7 -2 L1 -6 L7 0 L-2 -1 L-5 4Z', '#ffd184')
    })
  }
}

// Sword scars are cut into the projected target plane; broken gilt
// ridges catch the light in sequence along each registered axis.
function giltScar(o, z, u) {
  const L = len(o, z),
    a = bearing(o, z),
    s = zoom,
    v = 1 - u
  if (L < 1) return
  local(o, a, L / 180, s, v, () => {
    const y = (x) => sin(x * 0.01745) * (8 - 17 * u)
    strand(
      0,
      180,
      y,
      (_, t) => sin(Math.PI * t) * 13 * v,
      gradient(ctx, [0, 0], [180, 0], ['#160f2800', '#391820', '#662511', '#221632', '#44132200']),
    )
    for (const sign of [-1, 1]) {
      for (let j = 0; j < 15; j++) {
        const start = j * 10,
          end = start + 16 + noise(j) * 14
        strand(
          start,
          end,
          (x) => y(x) + sign * (6 + 4 * sin(x / 27) + 19 * u * noise(j)),
          (_, t) => sin(Math.PI * t) * (j % 3 ? 1.2 : 3.1),
          j % 3 ? '#bf702b' : '#ffdf91',
        )
      }
      strand(
        0,
        180,
        (x) => y(x) + sign * 7 * sin(x * 0.01745),
        (_, t) => sin(Math.PI * t) * 1.9,
        '#ffda73',
      )
    }
    strand(0, 180, y, (_, t) => sin(Math.PI * t) * 2.7, '#fffee0')
  })
  glint(mix(o, z, ease(u * 1.6)), a + 1, kGold, 28 * s, v)
}
const kGold = 'sun'
function guardArt(p, n) {
  for (let i = 0; i < n; i++) {
    const v = i / (n - 1) - 0.5,
      a = -1.57 + v * 2.64 + 0.08 * sin(time * 3)
    const r = zoom * (127 - 47 * abs(v) + 5 * sin(time * 4 - i))
    const q = polar(p, a, r),
      root = polar(q, a, -r * 0.54)
    local(root, a, zoom, zoom, 0.8, () => {
      inkPath(
        'M-18 0 C11 -18 31 4 52 -25 C35 4 17 -5 11 0 Q34 10 45 21 Q21 9 -18 0',
        gradient(ctx, [-12, 0], [43, 0], ['#ba311000', '#fa742a', '#fbe4a300']),
      )
    })
    decree(q, a, r * 0.62, 0.97, 'sun', 1.42)
    light(root, 'sun', 30 * zoom, 0.42)
  }
}
function voidCut(p, q, u) {
  const L = len(p, q),
    s = zoom,
    a = bearing(p, q),
    h = 1 - u
  local(p, a, L / 200, s, h, () => {
    const y = (x) => sin(x * 0.015708) * (3 * sin(0.3 * x) + 1.6 * sin(0.65 * x))
    strand(0, 200, y, (_, t) => sin(t * Math.PI) * 13 * h, '#090c28')
    for (let i of [-1, 1]) {
      strand(
        0,
        200,
        (x) => y(x) + i * 11 * sin(x * 0.015708) * h,
        (_, t) => sin(t * Math.PI) * 2.5,
        i > 0 ? '#71faff' : '#ab86ff',
      )
      for (let j = 1; j < 12; j += 2) {
        const x = j * 15,
          f = noise(j + 21 * i)
        local([x, y(x) + i * (6 + u * 51 * f)], i * (u * 3 + j), f + 0.3, h, 1, () => {
          inkPath(
            'M-13 -2 L7 -5 L14 2 L0 6Z',
            gradient(ctx, [-10, -3], [11, 5], ['#dbe9ff', '#5957c1', '#170d37']),
            '#adbdff',
          )
        })
      }
    }
  })
  cleave(p, q, 'ice', u)
}
function koi(o, z, u) {
  const tip = mix(o, z, u),
    a = bearing(o, z),
    s = zoom
  const tail = polar(tip, a, -94 * s)
  local(tail, a, s, s, 1, () => {
    for (const side of [-1, 1]) {
      const drift = (x) => side * (19 + 12 * sin(x * 0.056 - u * 7 + side)) + sin(x * 0.06 - u * 14) * 8
      const g = gradient(ctx, [-107, 0], [62, 0], ['#093f8b00', '#2345a1', '#189ee7', '#adffdf'])
      strand(
        -116,
        58,
        (x) => drift(x) * (1 - x / 58) * 0.45,
        (_, t) => sin(Math.PI * t) * 11,
        g,
      )
      for (let i = 0; i < 6; i++)
        strand(
          -91 + i * 4,
          56,
          (x) => (drift(x) + side * (i * 4 - 8) + sin(0.1 * x + i) * 3) * (1 - x / 58) * 0.47,
          (_, t) => sin(Math.PI * t) * 0.93,
          i % 2 ? '#8eeaff' : '#edfaff88',
        )
    }
  })
  decree(tip, a, 92 * s, 1, 'tide', 1.5)
  light(tail, 'tide', 68 * s, 0.68)
}
// The wheel wake runs along the projected orbit, never the chord.
function wheel(p, b, ring, tip, dir) {
  const h = ring ? -1 : 1,
    k = ring ? 'ice' : 'moon'
  local(move(p, 0, -24 * zoom), 0, 1, 0.52, 0.76, () => {
    const r = (ring ? 3.6 : 1.8) * 35.355 * camZoom
    for (let j = 0; j < 3; j++) {
      const a = b + 0.7854,
        w = j * 2 + 1
      const curve = new Path2D()
      curve.arc(0, 0, r + w, a - h * (0.47 + 0.12 * j), a, h < 0)
      inkPath(curve, null, j === 1 ? dye[k][2] : dye[k][1] + '88', 1.7)
    }
  })
  decree(tip, dir + (ring ? 0 : 0.05), 51 * zoom, 0.96, k, 1.57)
  light(tip, k, 25 * zoom, 0.56)
}
function shower(p, u, r) {
  const s = zoom,
    v = 1 - u
  local(p, 0, s, s, v, () => {
    for (let j = 0; j < 27; j++) {
      const b = j * 2.4,
        rho = r * sqrtNoise(j) * 53,
        L = (0.3 + noise(j + 3)) * 116
      const q = [cos(b) * rho, sin(b) * rho * 0.52]
      local(q, -1.33, 1, 1, 0.81, () => {
        const y = (x) => 4 * sin(x * 0.046 + u * 8 + j)
        strand(
          0,
          L,
          y,
          (x, g) => sin(g * Math.PI) * 4.4,
          gradient(ctx, [0, 0], [L, 0], ['#d1ffff', '#369ee8', '#1157b100']),
        )
        strand(0, L * 0.9, y, (x, g) => sin(g * Math.PI) * 1.2, '#86fff8')
      })
      local(q, 0, 1, 0.52, v, () => {
        inkPath('M-22 7 Q0 0 12 1 Q5 -1 8 -12 Q2 -3 -2 -1 L-13 -19 L-3 0Z', '#a1edff')
      })
    }
  })
  light(p, 'tide', 170 * s, 0.45 * v, 0.52)
}
const sqrtNoise = (i) => Math.sqrt(noise(i))
function horizon(o, z, u) {
  const L = len(o, z),
    a = bearing(o, z),
    v = 1 - u
  local(o, a, 1, zoom, v, () => {
    for (let side of [1, -1]) {
      const field = (x) =>
        side * sin((Math.PI * x) / L) * (12 + 5 * sin(0.08 * x - 10 * u) + 4 * sin(0.16 * x + u * 4))
      const g = gradient(ctx, [0, 0], [L, 0], ['#450f2d00', '#782019', '#ffe06b', '#d04314', '#60212d00'])
      strand(0, L, field, (_, f) => sin(Math.PI * f) * 17, g, 115)
      for (let j = 0; j < 28; j++) {
        const x = L * noise(j + 2 + side * 81),
          w = noise(j + side) * 64 + 17
        local([x, field(x)], side * (1.16 + 0.4 * sin(x)), 1, 1, v, () => {
          const y = (r) => sin(r * 0.11 + u * 9 + j) * r * 0.17
          strand(
            0,
            w,
            y,
            (_, t) => sin(Math.PI * t) * (4 + 3 * cos(t * 14 + j)),
            gradient(ctx, [0, 0], [w, 0], ['#fff8d5', '#ffbd49', '#ff321900']),
          )
        })
      }
    }
    strand(
      0,
      L,
      (x) => sin(x * 0.4) * 2,
      (_, t) => sin(Math.PI * t) * (12 + 3 * sin(t * 87)),
      '#301233',
    )
    strand(
      0,
      L,
      () => 0,
      (_, t) => sin(Math.PI * t) * 4,
      '#ffdb89',
    )
    strand(
      0,
      L,
      () => 0,
      (_, t) => sin(Math.PI * t) * 1.7,
      '#fffce7',
    )
  })
  light(mix(o, z, 0.23), 'sun', 126 * zoom, v, 0.39)
}
// Palace wards hang from the nine nodes. Only unspent nodes are passed in.
function palace(q, n) {
  const s = zoom,
    b = sin(time * 3 + n.p.x)
  local(q, 0, s, s, 0.96, () => {
    const ink = gradient(ctx, [0, -83], [0, 0], ['#f4b2ff', '#613eaa', '#211044', '#c771d3'])
    inkPath(
      'M0 -89 C-4 -71 -14 -67 -25 -71 Q-24 -62 -15 -61 L-6 -40 L-12 -25 Q-2 -18 0 0 Q4 -20 12 -25 L6 -40 L15 -61 Q23 -62 25 -71 Q7 -67 0 -89',
      ink,
      '#ffd5f8',
      1.5,
    )
    inkPath('M-15 -65 Q0 -74 15 -65 L0 -20Z', '#1c0f46', '#e0bb91', 1.6)
    for (let side of [-1, 1])
      local([side * 19, -64], b * 0.18, side, 1, 1, () => {
        inkPath('M0 0 Q-3 12 2 16 L0 20 L4 30 L0 44 L-3 26Z', '#ffd998')
      })
    inkPath('M0 -68 L6 -58 L0 -45 L-6 -58Z', '#e6b9ff', '#ffffff', 1.3)
  })
  light(move(q, 0, -54 * s), 'plum', s * 31, 0.58 + 0.18 * b)
}
function edict(q, b, L) {
  const s = L / 99
  local(q, 0, s, s, 0.94, () => {
    const g = gradient(ctx, [-23, 0], [25, 0], ['#a73b22', '#fcd684', '#fff6c1', '#ad4217', '#fcc569'])
    inkPath(
      'M0 -144 L7 -116 L42 -92 L12 -90 L16 -32 L0 -7 L-16 -32 L-12 -90 L-42 -92 L-7 -116Z',
      '#6f231e',
      g,
      3,
    )
    inkPath('M0 -126 Q2 -95 47 -105 Q39 -84 8 -88 L0 -44 L-8 -88 Q-39 -84 -47 -105 Q-2 -95 0 -126', g)
    for (let j = 0; j < 3; j++)
      local([0, -77 + j * 18], 0, 1, 1, 0.64 + 0.36 * sin(time * 5 + b - j), () => {
        inkPath('M-8 -3 L5 -6 L0 2 L7 6 M1 -9 L-3 9 M-10 3 L8 -1', null, '#fff2be', 2.4)
      })
    for (let i of [-1, 1])
      local([i * 29, -93], 0.11 * sin(time * 4 + b), i, 1, 1, () => {
        inkPath('M-3 0 L0 48 L-6 63 L1 85 L8 62 L3 42 L5 0', g)
      })
  })
  light(q, 'sun', 82 * s, 0.61, 0.28)
  light(move(q, 0, -92 * s), 'sun', 42 * s, 0.49)
}
function storm(f, o, z, u, law) {
  const a = bearing(o, z),
    s = zoom,
    v = 1 - u
  const slam = fx.some((g) => g.kind === 'giant' && g.id === f.id && g.start === f.start)
  const split = fx.some((g) => g.kind === 'line' && g.id === f.id && g.start === f.start && g.r !== 1)
  for (let j = 0; j < f.n; j++) {
    const x = (j + 0.5) / f.n,
      b = x * tau + u * 2.9
    let start = law
      ? polar(o, b, s * (113 + 26 * sin(b * 3)), 0.58)
      : polar(o, a + 1.57, (x - 0.5) * s * (split ? 221 : 120))
    if (slam) start = move(z, s * (x - 0.5) * 206, -s * (137 + 52 * sin(x * Math.PI)))
    const r = mix(start, z, 0.28 + 0.72 * ease(u))
    const tip = j === Math.floor(f.n / 2) && !slam ? z : polar(r, b, s * (law ? 21 : 13) * v, 0.57)
    const dir = bearing(start, z),
      k = law ? 'sun' : j % 3 ? 'cinnabar' : 'sun'
    if (!law) firePlume(polar(tip, dir, -82 * s), dir, 65 * s, s * v * 0.51, sin(b) * 17, b, false)
    else print('silk', 'sun', polar(tip, dir, -86 * s), dir, 80 * s, 0.77, v)
    decree(tip, dir, (38 + 16 * sin(x * 3.14)) * s, v, k, 1.38)
  }
}

// No timers below grant an action. Mark, echo, counter and evasion are
// rendered only in response to the matching TEC01 cue or a live ledger.
function meridian(p, u) {
  const s = zoom,
    v = 1 - u
  local(p, 0, s, s, v, () => {
    for (let j = 0; j < 3; j++) {
      const a = (tau * j) / 3 + u * 0.81
      local([0, 0], a, 1, 1, 1, () => {
        const r = 65 - 49 * ease(u)
        const y = (x) => sin(x * 0.058) * 11
        strand(
          0,
          r,
          y,
          (_, t) => sin(Math.PI * t) * 5,
          gradient(ctx, [0, 0], [r, 0], ['#ffe89e', '#ff491e', '#66112b']),
        )
        for (let i = 0; i < 4; i++) {
          const x = r * (1 - i * 0.21)
          local([x, y(x)], cos(x * 0.058), 1, 1, 1, () => {
            inkPath('M-4 0 Q3 -8 15 -3 Q3 -4 -4 0 M-7 0 Q0 6 4 0 Q0 -5 -7 0', '#ffdb81')
          })
        }
      })
    }
  })
  glint(p, 1.2, 'cinnabar', s * 39, u * v * 3)
}
function foldingFan(p, u) {
  const s = zoom,
    v = 1 - u,
    open = ease(u * 4)
  local(p, -1.57, s, s, v, () => {
    for (let j = -5; j <= 5; j++)
      local([0, 0], j * 0.24 * open, 1, open, 1, () => {
        const g = gradient(ctx, [22, 0], [85, 0], ['#12283c', '#2b7783', '#fcf3c8', '#477a88'])
        inkPath('M12 0 L78 -11 Q92 0 79 11Z', g, '#ffdf99')
        inkPath('M23 0 Q43 -13 56 2 Q41 -6 30 1 Q66 6 82 -1 L80 2 Q73 5 24 2', '#fffbdd')
      })
  })
  light(move(p, 0, -47 * s), 'moon', 59 * s, 0.59 * v)
}
function lotusFire(o, u) {
  const s = zoom,
    v = 1 - u,
    b = ease(u * 4)
  local(o, 0, s, s, sat(v * 2.1), () => {
    for (let row = 0; row < 2; row++) {
      for (let i = -4; i <= 4; i++) {
        const a = i * 0.37 * b + sin(i + time * 5) * 0.11
        local([0, 6], a, 1 - row * 0.21, (1 - row * 0.36) * (0.8 + 0.17 * cos(i * 2 + time * 6)), 1, () => {
          const g = gradient(ctx, [0, 0], [0, -84], ['#ffeda1', '#ff6217', '#d71352', '#710948'])
          inkPath('M0 0 C-31 -28 -5 -46 1 -84 C3 -56 33 -37 0 0', g, '#ffd2a6', 1.6)
          inkPath('M0 -7 C-19 -31 -6 -41 0 -64 Q-12 -22 0 -7 Q11 -31 6 -44 Q17 -28 0 -7', '#ffbc66')
          inkPath('M0 -2 Q-9 -22 1 -41 Q7 -23 0 -2', '#fff6ae')
        })
      }
    }
  })
  light(o, 'peony', 68 * s, 0.72 * v)
}
function wanderer(o, z, u) {
  const tip = mix(o, z, u),
    a = bearing(o, z),
    s = zoom
  local(tip, a, s, s, 1, () => {
    for (let sign of [-1, 1]) {
      const y = (x) => sign * (18 + 7 * sin(x * 0.06 - time * 13)) * sin((x + 43) * 0.031 + sign * 0.32)
      const g = gradient(ctx, [-154, 0], [-35, 0], ['#44a58800', '#29c4ba', '#93ffeb', '#eee3aa'])
      strand(-154, -43, y, (_, t) => sin(Math.PI * t) * 6, g)
      strand(
        -137,
        -43,
        (x) => y(x) + sign * 5,
        (_, t) => sin(Math.PI * t) * 1.4,
        '#e7fff4',
      )
      local([-52, 0], 0, 1, sign, 1, () =>
        inkPath('M0 0 Q-25 8 -43 37 Q-35 14 -18 8 L-24 7 L-15 2Z', g, '#f2efd0'),
      )
    }
  })
  decree(tip, a, 76 * s, 1, 'moon', 1.22)
  light(tip, 'jade', 36 * s, 0.63)
}
function backwash(o, z, u) {
  const a = bearing(o, z),
    s = zoom,
    L = len(o, z)
  local(o, a, 1, s, 1 - u, () => {
    for (let side of [1, -1]) {
      const y = (x) => side * (6 + u * 34 + 5 * sin(x * 0.071 - time * 10))
      strand(
        -12,
        L + 7,
        y,
        (_, t) => sin(t * Math.PI) * 6,
        gradient(ctx, [-12, 0], [L + 7, 0], ['#48e8da00', '#337a9e', '#acffdc', '#18f3ff00']),
      )
      local([L * u, y(L * u)], 0, 1, side, 0.86, () => {
        inkPath('M-27 -4 C-6 -17 16 -4 5 8 Q-1 13 -5 5 Q3 10 1 4 Q-5 -4 -27 -4', '#c6fff4')
      })
    }
  })
  light(mix(o, z, u), 'jade', 34 * s, 0.46 * (1 - u))
}

function sutra(o, u) {
  const p = move(o, 0, -(56 + 24 * u) * zoom),
    v = 1 - u,
    w = ease(u * 4)
  local(p, 0, zoom, zoom, sat(v * 2), () => {
    for (const side of [-1, 1]) {
      local([0, 0], 0, side * w, 1, 1, () => {
        const g = gradient(ctx, [0, 0], [59, 0], ['#ce7d30', '#fff1af', '#fffad2', '#ffa23a', '#642626'])
        inkPath('M0 1 Q27 -11 59 -6 L59 -47 Q18 -56 0 -42Z', g, '#ffea92')
        inkPath('M55 -54 L61 -54 L61 1 L55 1Z', g, '#fff0ad')
        for (let i = 0; i < 4; i++)
          for (let j = 0; j < 3; j++) {
            local([10 + i * 11, -37 + j * 10 + 3 * cos(i)], 0, 1, 1, 0.71, () => {
              inkPath(
                (i + j) % 2 ? 'M-3 -2 L3 -3 L-3 2 L3 1 M0 -5 L1 4' : 'M-2 -4 L1 2 L3 -3 M-4 0 L4 2',
                null,
                '#84391f',
                1.6,
              )
            })
          }
        for (let j = 0; j < 4; j++) {
          const x = 8 + 13 * j
          local([x, -51], -1.12, sat(1 - u), 0.7, 1, () =>
            strand(
              0,
              47,
              (t) => sin(t * 0.13 + u * 8 + j) * 4,
              (_, f) => sin(f * 3.14) * 2,
              '#ffd777',
            ),
          )
        }
      })
    }
  })
  light(p, 'sun', 58 * zoom, v)
}
function revenant(o, z, u) {
  const a = bearing(o, z),
    s = zoom
  for (let i = 2; i >= 0; i--) {
    const v = ease(sat(u * 1.6 - 0.12 * i)),
      q = mix(o, z, v)
    const tip = polar(q, a + 1.57, i * 9 * s * (1 - u))
    decree(tip, a - 0.33 * i * (1 - u), 65 * s, (1 - u) * (1 - 0.32 * i), i ? 'plum' : 'moon', 1.22)
  }
  light(o, 'plum', 34 * s, 1 - u)
}
function thunder(o, z, u) {
  const tip = mix(o, z, u),
    a = bearing(o, z),
    s = zoom
  local(tip, a, s, s, 1, () => {
    for (let sign of [-1, 1])
      local([0, 0], 0, 1, sign, 1, () => {
        const g = gradient(ctx, [-100, 0], [0, 0], ['#3b48e900', '#6356fa', '#87e7ff', '#ffffff'])
        inkPath('M0 0 L-36 -18 L-33 -10 L-98 -27 L-72 -12 L-111 -17 L-54 -4 L-66 -12 L-20 -4 L-25 -11Z', g)
      })
  })
  cleave(o, tip, 'ice', u * 0.77)
  decree(tip, a, 89 * s, 1, 'ice', 1.36)
  light(tip, 'ice', 36 * s, 0.81)
}
function familiar(q) {
  const p = move(q, 0, -89 * zoom + 4 * sin(time * 3)),
    w = sin(time * 6)
  local(p, w * 0.09, zoom, zoom, 1, () => {
    for (let side of [-1, 1]) {
      local([0, 0], 0, side, 1, 1, () => {
        const g = gradient(ctx, [0, -41], [32, 19], ['#d5ffef', '#079582', '#0c4260', '#64e8dc'])
        local([8, -9], w * 0.44, 1, 1, 1, () => {
          inkPath(
            'M0 0 Q14 -30 43 -33 Q33 -23 29 -9 Q16 1 0 0 M7 3 Q28 -6 49 8 Q24 7 9 13Z',
            g,
            '#c1fff5',
            1.4,
          )
          inkPath('M5 -3 Q19 -16 31 -26 Q24 -14 5 -3', '#9ef8f4')
        })
        inkPath('M0 -29 Q12 -30 17 -43 L18 -18 Q30 -1 15 10 L0 24Z', g, '#caffe1')
        inkPath('M4 -10 Q12 -9 15 -15 Q13 4 4 -10 M0 -21 L6 -17 L0 -11Z', '#fff1ab')
        strand(
          0,
          48,
          (x) => x * 0.7 + 7 * sin(x * 0.12 - time * 6),
          (_, t) => sin(Math.PI * t) * 2,
          '#b3ffef',
        )
      })
    }
  })
  light(p, 'jade', 47 * zoom, 0.48)
}
function breakSeal(o, u) {
  local(o, 0, zoom, zoom, 1 - u, () => {
    for (let j = 0; j < 4; j++) {
      const a = 0.785 + j * 1.57,
        drift = 51 * ease(u)
      local(polar([0, 0], a, drift), a + u * 1.25, 1, 1, 1, () => {
        const g = gradient(ctx, [0, 0], [41, 0], ['#621044', '#d42852', '#7e0c33'])
        inkPath('M5 0 L15 -8 L17 -4 L38 -32 L39 34 L16 6 L14 10Z', g, '#ffb899', 1.8)
        inkPath('M35 -20 L35 23 M27 -11 L26 12 M21 5 L17 0 L29 -2 M30 6 L20 6', null, '#ffdc8e', 2.3)
      })
    }
  })
  scatter(o, 'peony', u, 87 * zoom, 19)
  light(o, 'peony', 54 * zoom, (1 - u) ** 2)
}
function soulBloom(p, s, u) {
  local(p, 0, s, s, 1, () => {
    for (let i = -5; i <= 5; i++) {
      const angle = i * 0.293 + 0.045 * sin(time * 3 + i)
      local([0, 0], angle, 1, 0.68 + 0.25 * cos(i * 2) + 0.12 * sin(i + u * 6), 0.95, () => {
        const g = gradient(ctx, [0, 0], [0, -88], ['#55dabb', '#034864', '#00a780', '#d3fff6'])
        inkPath('M0 0 Q-38 -24 0 -90 Q35 -23 0 0Z', g, '#abf4d1', 1.3)
        inkPath('M0 -85 Q-16 -26 1 -13 Q-11 -30 0 -85 Q8 -35 0 -21 Q14 -25 0 -85', '#e3ffca')
      })
    }
  })
  light(p, 'jade', 82 * s, 0.67, 0.52)
}
function confluence(o, z, u, n) {
  const t = sat((u * 0.65) / 0.2),
    s = zoom
  for (let j = 0; j < n; j++) {
    const b = (tau * j) / n + 2.2 * t
    const tip = polar(mix(o, z, t * t), b, s * 104 * (1 - t * t), 0.6)
    decree(tip, b + Math.PI, 69 * s, sat((1 - t) * 3), j % 2 ? 'sun' : 'ice', 1.4)
    light(tip, 'tide', 28 * s, (1 - t) * 0.8)
  }
}
