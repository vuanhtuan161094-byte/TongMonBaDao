// VFX Studio V2 • disposable TEC01 preview. No RNG or writes to combat entities.
const ink = (() => {
  const stage = new Image()
  stage.src = '@STAGE@'
  const sky = Object.fromEntries(
    Object.entries(/* sky */).map(([k, src]) => [k, Object.assign(new Image(), { src })]),
  )
  // Capture uses the same 50ms simulation ticks as interactive playback.
  window.swordPreview = {
    ready: Promise.all([stage, ...Object.values(sky)].map((im) => im.decode())).then(() => true),
    setup(id, realm = 2, level = 100, mode = 'normal', source = 'natural', map = 'boss') {
      $('tecAge').value = realm
      $('tecMastery').value = level
      $('tecScene').value = map
      selectFamily(id)
      $('indVariant').value = mode
      $('indSource').value = source
      reset()
      if (!legal(id) || (['rare', 'extreme'].includes(mode) && !chooseForm(id, mode)))
        throw Error(id + ' unavailable')
    },
    source(kind, key, frame = 0) {
      const { body, glow } = material(kind, key, frame)
      return [body, glow].map((x) => x.toDataURL().split(',')[1])
    },
    forms() {
      return (candidateForms[focusId] || []).filter((v) => formAvailable(focusId, v))
    },
    scan(n) {
      const seen = new Set(),
        rows = []
      for (let i = 0; i < n && !TEC01.reviewState().finished; i++) {
        step()
        for (const f of fx)
          if (f.id === focusId && !seen.has(f)) {
            seen.add(f)
            rows.push([+f.start.toFixed(2), f.kind, f.n || 0])
          }
      }
      return [rows, stats[focusId]]
    },
    anchors() {
      return { t, actors: actors.map((a) => project(a)), enemies: enemies.map((e) => project(e)) }
    },
    snapshot() {
      return {
        focusId,
        age,
        mastery,
        variant,
        sourceCase,
        scene,
        initial,
        t,
        stats,
        zoom: camZoom,
        camera: camCenter,
        fx: fx.filter((f) => f.id === focusId),
        actors: actors.map(pt),
        enemies: enemies.map(pt),
      }
    },
    frame(n, pass = 'both', raw = false) {
      layer = pass
      while (t + DT <= n / 60 + 1e-7 && !TEC01.reviewState().finished) step()
      camUpdate()
      const rendered = draw(n / 60)
      layer = 'both'
      if (!rendered) throw Error('Diagnostic view only: ' + focusId)
      if (raw) return cv
      if (pass !== 'both') return cv.toDataURL().split(',')[1]
      return cv.toDataURL('image/jpeg', 0.95).split(',')[1]
    },
  }
  const tau = Math.PI * 2,
    { sin, cos, atan2, hypot, abs } = Math
  const noise = (k) => {
    const n = sin(k * 62.195 + 9.763) * 20564.701
    return n - Math.floor(n)
  }
  const ease = (u) => 1 - (1 - clamp(u, 0, 1)) ** 3
  const mix = (a, b, u) => a.map((x, i) => x + (b[i] - x) * u)
  const move = ([x, y], dx, dy) => [x + dx, y + dy]
  const polar = (p, a, r, s = 1) => move(p, r * cos(a), r * sin(a) * s)
  const bearing = (p, q) => atan2(q[1] - p[1], q[0] - p[0])
  const len = (p, q) => hypot(q[0] - p[0], q[1] - p[1])
  const dye = {
    tide: ['#143667', '#228fdc', '#85ffff'],
    sun: ['#813418', '#ffa328', '#ffed97'],
    plum: ['#522670', '#b768ef', '#ffcdff'],
    ice: ['#15265b', '#5065eb', '#bde7ff'],
    cinnabar: ['#720c30', '#f63812', '#ffbb44'],
    jade: ['#00414b', '#00b18e', '#a1ffdb'],
    peony: ['#5d104e', '#ef3c76', '#ffe5b0'],
    moon: ['#173455', '#75b6c6', '#ffffe1'],
  }
  const dyes = {
    E: ['jade', 'tide', 'plum'],
    F01: 'sun',
    P02: 'cinnabar',
    F03: 'plum',
    P04: 'moon',
    F05: 'sun',
    F06: 'ice',
    F07: 'cinnabar',
    P07: 'peony',
    F08: 'tide',
    P09: 'plum',
    F10: 'jade',
    F11: 'sun',
    P12: 'moon',
    F13: 'ice',
    P14: 'jade',
    F15: 'tide',
    P16: 'sun',
    P18: 'plum',
    F20: 'moon',
    F21: 'plum',
    P22: 'ice',
    P24: 'jade',
    P26: 'peony',
    F27: 'cinnabar',
    P28: 'jade',
    F29: 'sun',
    P30: 'tide',
  }
  const pigment = (id) => (id === 'E' ? dyes.E[age] : dyes[id] || 'moon')
  const sheet = (w, h) => Object.assign(document.createElement('canvas'), { width: w, height: h })
  const gradient = (c, a, b, stops) => {
    const g = c.createLinearGradient(...a, ...b)
    stops.forEach((s, i) => g.addColorStop(i / (stops.length - 1), s))
    return g
  }
  // Hand-authored scalloped contour, folded blade ridges, cloud scrolls and
  // split vanes. Local coordinates: root (0,0), point (200,0). +x = forward.
  function cut(c, kind, [shade, color, rim], phase) {
    const wash = gradient(c, [0, -34], [0, 34], [rim, color, shade, rim, color, shade, rim])
    const gild = gradient(c, [0, -32], [0, 32], ['#ffe8a5', '#a64d22', '#fff7c1', '#c68338', '#fff6ba'])
    const fill = (path, paint, edge, width = 0.8) => {
      const shape = new Path2D(path)
      c.fillStyle = paint
      c.fill(shape)
      if (edge) {
        c.strokeStyle = edge
        c.lineWidth = width
        c.stroke(shape)
      }
    }
    const hair = (path, paint, w) => {
      c.strokeStyle = paint
      c.lineWidth = w
      c.stroke(new Path2D(path))
    }
    const mirror = (fn) => {
      fn()
      c.save()
      c.scale(1, -1)
      fn()
      c.restore()
    }
    if (kind === 'jian') {
      mirror(() => {
        fill('M-46 0 L-39 -5 Q-35 -6 -30 -3 L0 -4 L21 -13 L47 -10 Q162 -9 189 -4 L200 0Z', wash, rim)
        fill('M12 0 L36 -6 Q123 -7 182 -3 L200 0 L70 -2Z', shade)
        fill('M31 -10 Q155 -9 189 -4 L200 0 Q153 -7 32 -7Z', '#f7ffff')
        fill(
          'M-8 0 Q13 -17 6 -32 Q13 -30 19 -19 C29 -9 40 -20 48 -15 Q34 -14 33 -8 L59 -5 Q39 -1 29 -4 Q14 -12 5 0Z',
          gild,
          '#5b301a',
        )
        fill('M6 -3 Q19 -7 11 -24 Q20 -6 37 -13 Q27 -8 18 -8 L43 -4Z', shade, rim)
        hair('M40 -5 L61 -4 L72 -6 M57 -4 L69 -1 M76 -5 L124 -3', gild, 1.3)
        for (let i = 0; i < 6; i++) hair('M' + (-33 + i * 4) + ' -3 l3 3', gild, 1.8)
      })
      fill('M-6 0 L12 -9 L28 0 L12 9Z', gild)
      fill('M2 0 L12 -6 L20 0 L12 6Z', color, '#ffffd8')
      hair('M26 0 L194 0', '#ffffff', 1.5)
    } else if (kind === 'petal') {
      fill('M0 0 C55 -56 112 -61 152 -29 Q176 -10 200 0 Q146 -5 120 18 C82 47 31 23 0 0Z', wash, rim, 2)
      fill('M0 0 Q74 -58 145 -29 Q80 -46 0 0Z', rim)
      for (let i = 0; i < 9; i++) hair('M6 0 Q85 ' + (i * 12 - 69) + ' 173 -7', rim + '84', 1)
      fill('M6 0 Q79 3 179 -6 Q91 17 6 0Z', '#fff2cb')
    } else if (kind === 'plume') {
      fill('M0 0 C74 6 115 -54 200 -27 Q165 -24 157 -12 L166 -13 Q152 -6 110 4 L126 6 Q86 24 0 0Z', wash, rim)
      for (let i = 0; i < 25; i++) {
        const x = i * 6,
          y = -22 * (1 - cos((x / 175) * 3)) * 0.5
        hair('M' + x + ' ' + y + ' q20 0 46 ' + (-23 + noise(i) * 17), i % 4 ? rim + '9a' : '#fff2c0', 1.6)
        hair('M' + x + ' ' + y + ' q13 14 32 6', color, 1.1)
      }
      fill('M-6 1 Q52 1 108 -19 Q172 -35 200 -27 Q156 -30 119 -17 Q58 8 -6 1Z', '#fffbdb')
    } else if (kind === 'swallow') {
      fill(
        'M190 -4 Q165 -18 147 -7 Q106 -63 25 -53 Q78 -45 101 -9 L3 -31 L55 0 L0 37 Q65 15 109 11 Q64 58 34 65 Q131 56 154 9 L173 1Z',
        wash,
        rim,
        2,
      )
      hair('M37 -50 Q116 -35 129 -4 Q118 36 56 58 M174 -5 Q138 5 63 1', '#fffded', 3)
      for (let i = 0; i < 6; i++)
        hair(
          'M130 0 Q117 -24 ' + (46 + i * 8) + ' -51 M133 5 Q117 39 ' + (50 + i * 9) + ' 55',
          rim + '88',
          1.5,
        )
    } else {
      // Animated dry brush. Each strand has its own loss of pigment at the tail.
      const wave = (phase * tau) / 12,
        swell = kind === 'surge' ? 1 : 0.43
      const field = (u, k) => swell * (1 - u) * (10 * sin(7 * u + wave) + 6 * sin(15 * u - wave + k * 0.26))
      for (let i = 0; i < 138; i++) {
        const r = noise(i),
          h = (r - 0.5) * 60 * swell
        const offset = noise(i + 212) * 0.58 - 0.09
        c.beginPath()
        for (let j = 0; j <= 30; j++) {
          const u = offset + ((1 - offset) * j) / 30
          const y = field(u, i) + h * (1 - u * u) + sin(30 * u + i - wave) * 1.2
          if (!j || noise(i * 57 + j) < 0.16 - u * 0.26) c.moveTo(200 * u, y)
          else c.lineTo(200 * u, y)
        }
        c.strokeStyle = i % 13 === 0 ? rim + 'de' : i % 3 ? color + '5b' : shade + 'bd'
        c.lineWidth = 0.4 + noise(i + 30) * 2.4
        c.stroke()
      }
      for (let i = 0; i < 5; i++) {
        const b = (i - 2) * 5 * swell
        c.beginPath()
        for (let j = 0; j <= 100; j++) {
          const u = j / 100
          c.lineTo(u * 200, field(u, 4) + b * (1 - u) + sin(u * Math.PI) * (i === 2 ? 2.9 : 1))
        }
        for (let j = 100; j >= 0; j--) {
          const u = j / 100
          c.lineTo(u * 200, field(u, 4) + b * (1 - u) - sin(u * Math.PI) * 1.7)
        }
        c.fillStyle = i === 2 ? '#fffef4' : rim + 'a4'
        c.fill()
      }
    }
  }
  const cache = new Map()
  function material(kind, key, frame = 0) {
    const index = [kind, key, frame].join('/')
    if (cache.has(index)) return cache.get(index)
    const body = sheet(320, 192),
      light = sheet(320, 192),
      c = body.getContext('2d')
    c.translate(76, 96)
    cut(c, kind, dye[key], frame)
    const g = light.getContext('2d')
    g.drawImage(body, 0, 0)
    g.globalCompositeOperation = 'source-in'
    g.fillStyle = dye[key][1]
    g.fillRect(0, 0, 320, 192)
    g.globalCompositeOperation = 'lighter'
    g.drawImage(body, 0, 0)
    const glow = sheet(320, 192),
      z = glow.getContext('2d')
    for (const [blur, opacity] of [
      [11, 0.9],
      [4, 0.65],
    ]) {
      z.filter = 'blur(' + blur + 'px)'
      z.globalAlpha = opacity
      z.drawImage(light, 0, 0)
    }
    cache.set(index, { body, glow })
    return { body, glow }
  }
  let time = 0,
    zoom = 1,
    layer = 'both'
  function print(kind, key, p, angle, length, width = 1, opacity = 1, cycle = 0) {
    if (length <= 0 || opacity <= 0) return
    const moving = kind === 'surge' || kind === 'silk'
    const { body, glow } = material(kind, key, moving ? Math.floor((time * 23 + cycle) % 12) : 0)
    ctx.save()
    ctx.translate(...p)
    ctx.rotate(angle)
    ctx.scale(length / 200, (length * width) / 200)
    ctx.globalAlpha = clamp(opacity, 0, 1)
    if (layer !== 'light') ctx.drawImage(body, -76, -96)
    if (layer !== 'body') {
      ctx.globalCompositeOperation = 'lighter'
      ctx.globalAlpha *= moving ? 0.29 : kind === 'jian' ? 0.24 : 0.32
      ctx.drawImage(glow, -76, -96)
    }
    ctx.restore()
  }
  function light(p, key, r, opacity, aspect = 1) {
    if (layer === 'body' || opacity <= 0 || r <= 0) return
    ctx.save()
    ctx.translate(...p)
    ctx.scale(r, r * aspect)
    ctx.globalCompositeOperation = 'lighter'
    const g = ctx.createRadialGradient(0, 0, 0, 0, 0, 1)
    g.addColorStop(0, dye[key][2])
    g.addColorStop(0.22, dye[key][1] + 'c0')
    g.addColorStop(1, dye[key][0] + '00')
    ctx.fillStyle = g
    ctx.globalAlpha = clamp(opacity * 0.55, 0, 1)
    ctx.fillRect(-1, -1, 2, 2)
    ctx.restore()
  }
  function scatter(p, key, u, r, n, dir = 0, fan = tau) {
    if (u >= 1 || layer === 'light') return
    ctx.save()
    ctx.translate(...p)
    for (let i = 0; i < n; i++) {
      const a = dir + fan * (noise(i + 18) - 0.5),
        speed = 0.25 + 0.8 * noise(i * 3)
      const phase = clamp(u * (0.83 + noise(i + 6) * 0.85), 0, 1)
      const h = r * speed * ease(phase)
      ctx.save()
      ctx.translate(cos(a) * h, sin(a) * h * 0.8 + r * 0.36 * phase * phase)
      ctx.rotate(a + phase * phase)
      ctx.scale((1 - phase) * speed * zoom, (1 - phase) * zoom)
      ctx.fillStyle = i % 3 ? dye[key][2] : '#fffbee'
      ctx.globalAlpha = (1 - phase) ** 0.5
      ctx.fill(new Path2D('M-16 0Q0 -2 3 0Q0 2 -16 0'))
      ctx.restore()
    }
    ctx.restore()
  }
  function flower(p, k, u, size, n) {
    const open = ease(u * 1.8)
    for (let j = 0; j < n; j++) {
      const a = (j * tau) / n + u * 0.38
      print(
        'petal',
        j % 3 ? k : 'sun',
        move(p, 0, 4 * cos(a)),
        a,
        size * (0.28 + 0.72 * open) * (j % 2 ? 0.76 : 1),
        0.92,
        1 - u * u,
      )
    }
    light(p, k, size, 0.6 * (1 - u))
  }
  function bladeAt(tip, a, L, k, alpha = 1, width = 1) {
    print('jian', k, polar(tip, a, -L), a, L, width, alpha)
  }
  function stand(p, k, h, alpha = 1) {
    bladeAt(p, Math.PI / 2, h, k, alpha)
    light(p, k, h * 0.62, 0.42 * alpha, 0.32)
  }
  // The stock ledger already owns each blade's lifetime. Never animate an
  // extra launch on expiration, nor a contact for a merely reserved weapon.
  function stateArt(a, back) {
    const foot = project(a),
      p = move(foot, 0, -46 * zoom)
    const behind = (q) => q[1] < foot[1]
    if (back) {
      if (a.fire > t) phoenix(p, foot, a)
      if (a.guardUntil > t && a.guard > 0) {
        guardArt(p, 3 + age * 3)
      }
      if (a.soulUntil > t) {
        decree(move(p, 0, -42 + sin(time * 5) * 5), 1.57, 123 * zoom, 0.91, 'jade', 1.48)
        soulBloom(foot, zoom, time)
      }
      if (a.action === 'E' && a.free > t) {
        const u = (time - a.poseStart) / Math.max(0.01, (a.free - a.poseStart) * 0.4)
        if (u < 1) {
          const k = has(a, 'P12') ? 'moon' : pigment('E')
          light(p, k, 63 * zoom, u * 0.56)
          for (let j = 0; j < 6; j++) {
            const angle = j * 2.4 + u * 0.72
            print('silk', k, polar(p, angle, (1 - u) * 66 + 19), angle + Math.PI, 38, 1.2, u * 0.72, j)
          }
        }
      }
      if (a.domain?.expiry > t) {
        for (const n of a.domain.nodes)
          if (n.hp > 0 && !n.spent) {
            const q = project(n.p)
            palace(q, n)
          }
      }
      if (a.law > t && a.lawNodes) {
        for (const n of a.lawNodes)
          if (!n.used && n.hp > 0) {
            const b = (n.index * tau) / a.lawTotal
            const q = project(n.p || add(a.lawCenter, { x: cos(b), y: sin(b) }, 4.5))
            const L = zoom * (91 + 9 * sin(time * 2 + b))
            edict(q, b, L)
          }
      }
      for (const path of a.echoPaths || [])
        if (path.until > t) {
          const q = project(path.p),
            r = project(path.q)
          print('silk', 'jade', q, bearing(q, r), len(q, r), 0.25, 0.35)
        }
    }
    for (const s of a.stock) {
      if (!back && s.id === 'F15' && s.expiry > t) descend(s)
      if (!s.n || s.expiry <= t) continue
      for (const v of s.orbit || []) {
        if (v.ready > t) continue
        const b = v.angle + (v.ring ? -1 : 1) * 2.8 * (time - s.created)
        const q = project(add(a, { x: cos(b), y: sin(b) }, v.ring ? 3.6 : 1.8))
        if (behind(q) !== back) continue
        const dir = atan2((cos(b) - sin(b)) * 13, (-sin(b) - cos(b)) * 25) + (v.ring ? Math.PI : 0)
        const point = move(q, 0, -24 * zoom)
        wheel(foot, b, v.ring, point, dir)
      }
      for (const blade of s.plants || []) {
        const q = project(blade.p)
        if (behind(q) === back) {
          starSword(
            q,
            0.88 +
              0.065 * cos((tau * blade.i) / s.total) +
              ease((time - s.ready) * 4) * (0.46 + 0.08 * cos(blade.i)),
            (94+32*(1-ease((time-s.ready)*5))) * zoom,
            0.93,
            blade.i + time * 2,
          )
          light(q, 'tide', 26 * zoom, 0.58, 0.32)
        }
      }
    }
  }
  function echoArt(p, q, k, u) {
    const a = bearing(p, q),
      l = len(p, q)
    for (let i = -1; i <= 1; i++) {
      const h = i * (2 + 11 * u)
      print('silk', k, polar(p, a + tau / 4, h), a, l, 0.6, (1 - u) * 0.76, 2 + i)
    }
  }
  function strike(p, q, k, u, power) {
    const a = bearing(p, q),
      l = len(p, q)
    print('surge', k, p, a, l, Math.min(2, (109 * power) / l), 1 - u ** 0.72)
    print('silk', 'moon', mix(p, q, u * 0.55), a, l * (1 - u * 0.55), 0.45, 1 - u)
    for (let j = 0; j < 11; j++) {
      const source = mix(p, q, noise(j))
      const side = a + ((j % 2 ? 1 : -1) * tau) / 4
      const delta = noise(j + 10) * 46 * power * ease(u)
      print(
        'silk',
        k,
        polar(source, side, delta),
        a + 0.2 * sin(j + time * 6),
        16 + noise(j) * 45,
        0.45,
        1 - u,
      )
    }
  }
  function cleave(p, q, k, u) {
    if (layer === 'body') return
    const a = bearing(p, q),
      length = len(p, q)
    ctx.save()
    ctx.translate(...p)
    ctx.rotate(a)
    for (let j = 0; j < 3; j++) {
      const pts = []
      for (let i = 0; i <= 22; i++) {
        const y =
          sin((i / 22) * Math.PI) * (noise(i * 9 + j * 33 + Math.floor(u * 9)) * 2 - 1) * (6 + j * 6) * zoom
        pts.push([(length * i) / 22, y])
      }
      ctx.save()
      ctx.globalCompositeOperation = 'lighter'
      ctx.globalAlpha = 0.6 * (1 - u)
      ctx.beginPath()
      pts.forEach((b) => ctx.lineTo(...b))
      for (const [width, tint] of [
        [6, dye[k][1] + '36'],
        [2, dye[k][1]],
        [0.8, '#fffde8'],
      ]) {
        ctx.lineWidth = width
        ctx.strokeStyle = tint
        ctx.stroke()
      }
      ctx.restore()
    }
    ctx.restore()
  }
  /* artwork */
  /* galaxy */
  function discharge(f, ground = false) {
    const { id, kind, r } = f
    if (f.maskOnly || id === 'F19' || !id) return
    const u = clamp((time - f.start) / f.life, 0, 1),
      fade = 1 - u
    if (!fade) return
    const k = pigment(id),
      p = project(f.a),
      q = project(f.b)
    const height = (point) => (enemies.some((e) => e.r >= 0.9 && d(point, e) < 0.1) ? 78 : 44)
    const o = move(p, 0, -height(f.a) * zoom),
      z = move(q, 0, -height(f.b) * zoom)
    const a = bearing(o, z),
      L = len(o, z),
      s = zoom
    if (
      id === 'F15' &&
      kind === 'impact' &&
      fx.some((g) => g !== f && g.id === id && g.kind === 'impact' && g.start === f.start)
    ) {
      glint(o, -0.68, k, 27 * s, fade ** 4 * 0.8)
      scatter(o, k, u, 41 * s, 6, -1.48, 2.5)
      return
    }
    if (id === 'F15' && kind === 'area' && !ground) {
      deposit(sky.cloud, p, 0, 260 * s, 101 * s, fade * 0.54)
      return
    }
    if (id === 'F15' && (kind === 'flight' || kind === 'group')) return returnRain(f, o, z, u)
    if (id === 'F27' || id === 'F29') {
      if (kind === 'group') return storm(f, o, z, u, id === 'F29')
      if (kind === 'giant') {
        decree(p, 1.57, 179 * s, fade, k, 1.62)
        light(p, k, 94 * s, fade, 0.47)
        return
      }
      if (kind === 'area') {
        if (id === 'F27') return quake(p, u, 108)
        return verdict(p, k, u, r)
      }
    }
    if (id === 'F21' && kind === 'fracture') {
      // The broken ward loses its tassels at the node, with no target flash.
      for (let j = 0; j < 6; j++) {
        const b = j * 2.4
        const loc = polar(o, b, 53 * s * ease(u))
        local(move(loc, 0, 32 * s * u * u), b + u * 5, s, s, fade, () => {
          inkPath('M-12 -3 L7 -5 L1 3 L-4 12Z', j % 2 ? '#6c367e' : '#b375e8', '#ffdfaf', 1.6)
        })
      }
      light(o, k, 32 * s, fade * 0.54)
      return
    }
    if (id === 'F21' && kind === 'line') {
      const tip = mix(o, z, ease(u * 2))
      decree(tip, a, 56 * s, fade, k, 1.52)
      echoArt(o, z, k, u)
      return
    }
    if (id === 'F11') {
      if (kind === 'charge') return light(o, k, 76 * s, fade * 0.55)
      if (kind === 'area' || kind === 'giant') {
        if (
          kind === 'area' &&
          fx.some((x) => x.id === id && x.start === f.start && (x.kind === 'giant' || (x.mask && !f.mask)))
        )
          return
        const merge = chooseForm('F11', 'rare')
        const hero = actors.find((x) => x.action === id)
        const phase = hero ? Math.round((f.start - hero.poseStart - 0.5) / 0.25) : 0
        if (!slopes.has(f)) slopes.set(f, merge ? 0 : [0, -0.38, 0.38][phase] || 0)
        const angle = slopes.get(f)
        quake(p, u, Math.min(175, r * 58))
        mountain(move(p, 0, -26 * u ** 4), angle, s * (merge ? 1.5 : 1.15), (1 - u) ** 1.24, merge, 0)
        return
      }
    }
    if (id === 'F10') {
      if (kind === 'group') return cohort(o, z, u, f)
      if (kind === 'line') return
      if (kind === 'area') return verdict(p, k, u, r)
      if (kind === 'impact') return glint(o, time * 2, k, 31 * s, fade ** 4)
      if (kind === 'giant') return decree(p, 1.57, 180 * s, fade, k, 1.5)
    }
    if (id === 'F07') {
      if (kind === 'charge' || kind === 'area') return light(p, k, 117 * s, fade * 0.45, 0.45)
      if (kind === 'feather') {
        firePlume(o, a, L, s * fade * 0.83, 12 * sin(u * 5), time * 16, chooseForm('F07', 'extreme'))
        light(mix(o, z, u), k, 34 * s, fade * 0.58)
        return
      }
      if (kind === 'lotus') {
        for (let j = 0; j < 7; j++)
          firePlume(
            o,
            -2.82 + j * 0.42,
            (43 + 26 * sin(j * 0.54)) * s * ease(u * 5),
            s * fade,
            (j - 3) * 4,
            time * 10,
            true,
          )
        light(o, 'sun', 76 * s, fade)
        return
      }
    }
    if (id === 'F03') {
      if (kind === 'dash') return slip(o, z, a, u)
      if (kind === 'charge') return light(o, k, 68 * s, fade * 0.66)
      if (kind === 'line') {
        echoArt(o, z, k, u)
        glint(mix(o, z, u), a, k, 42 * s, fade)
        return
      }
    }
    if (id === 'E') {
      if (kind === 'line') return current(o, z, k, u, !!f.mask, f.r < 0.7)
      if (kind === 'flight')
        return current(mix(o, z, Math.max(0, u - 0.52)), mix(o, z, u), k, 0.08, true, false)
      if (kind === 'impact') return spray(o, k, u, f)
    }
    if (id === 'F20' && kind === 'area') return quake(p, u, 96)
    if (['F20', 'F06'].includes(id) && kind === 'impact') return glint(o, -0.84, k, 61 * s, fade ** 4)
    if (id === 'F06' && kind === 'fracture') {
      scatter(o, k, u, 79 * s, 16)
      return
    }
    if (id === 'F01' && kind === 'impact') return glint(o, -0.7, k, 44 * s, fade ** 4)
    if (kind === 'impact' && ['P18', 'P30'].includes(id)) return glint(o, -0.45, k, 36 * s, fade ** 3)
    if (kind === 'impact') {
      const size = (id === 'P07' ? 37 : 84) * s
      light(o, k, size, fade ** 3 * 0.96)
      light(o, 'moon', size * 1.35, fade ** 5, 0.065)
      scatter(o, k, u, size, 21)
      return
    }
    if (kind === 'charge') {
      if (id === 'P28') {
        light(p, 'jade', 90 * s, fade * 0.6, 0.53)
        return
      }
      if (id === 'F20' || id === 'F27') {
        for (let i = 0; i < 5; i++) print('plume', k, o, -2.8 + i * 0.48 + u * 0.28, 105 * s, 1, fade)
      }
      light(o, k, (25 + u * 59) * s, fade * 0.72)
      for (let i = 0; i < 8; i++) {
        const b = (i * tau) / 8 + u * 0.85
        print('silk', k, polar(o, b, 86 * s * fade + 9), b + Math.PI - 0.34, 48 * s * fade, 1, 0.75 * fade, i)
      }
      return
    }
    if (id === 'P22' && kind === 'flight') return thunder(o, z, u)
    if (id === 'P26' && kind === 'fracture') return breakSeal(o, u)
    if (id === 'P30' && kind === 'group') return confluence(o, z, u, f.n)
    if (id === 'F08' && kind === 'flight') return koi(o, z, u)
    if (kind === 'flight' && id === 'P12') return wanderer(o, z, u)
    if (kind === 'lotus' && id === 'P07') return lotusFire(o, u)
    if (kind === 'flight' && id === 'P04') {
      decree(mix(o, z, u), a, 57 * s, 0.96, 'moon', 1.4)
      light(mix(o, z, u), 'moon', 30 * s, 0.61)
      return
    }
    if (kind === 'flight') {
      const tip = mix(o, z, u),
        tail = mix(o, z, Math.max(0, u - 0.48))
      const l = Math.min(91 * s, L * 0.87)
      if (id === 'P07') {
        print('plume', k, tail, a, len(tail, tip), 1.2, 0.95)
      } else {
        print('silk', k, polar(tip, a, -l * 1.45), a, l * 1.27, 0.85, 0.74)
        bladeAt(tip, a, l, k, 1, 1.24)
      }
      light(tip, k, 30 * s, 0.6)
      return
    }
    if (kind === 'group') {
      // Cohorts are one visual packet. No per-sword hit or terminal burst.
      const n = f.n
      for (let i = 0; i < n; i++) {
        const y = i - (n - 1) / 2
        const dir = a + y * 0.085
        const source = polar(o, a + tau / 4, y * 6 * s)
        const tip = mix(source, z, 0.68 + 0.32 * ease(u))
        bladeAt(tip, dir, Math.min(L || 83, 73 * s) * (1 - 0.28 * noise(i)), i % 4 ? k : 'moon', fade)
      }
      return
    }
    if (kind === 'dash') {
      print('swallow', k, mix(o, z, ease(u) * 0.74), a, 92 * s, 1, fade)
      for (const side of [-1, 1])
        print('plume', k, z, a + Math.PI + side * (0.3 + u * 0.5), Math.max(46 * s, L), side, fade)
      scatter(z, k, u, 72 * s, 15, a + Math.PI, 1.6)
      return
    }
    if (kind === 'echo') {
      if (id === 'P18') {
        revenant(o, z, u)
      } else echoArt(o, z, k, u)
      return
    }
    if (kind === 'line') {
      if (id === 'P14') return backwash(o, z, u)
      if (id === 'F01') return giltScar(o, z, u)
      if (id === 'F06') return voidCut(o, z, u)
      if (id === 'F20') return horizon(o, z, u)
      if (id === 'P24') {
        decree(mix(o, z, ease(u * 2)), a, 62 * s, fade, 'jade', 1.17)
        return
      }
      if (id === 'F10' || id === 'F27' || id === 'P18' || id === 'F29') {
        print('silk', k, o, a, L, 0.28, 0.81 * fade)
        return
      }
      strike(o, z, k, u, id === 'F01' ? 1.1 : 0.62)
      return
    }
    if (kind === 'giant') {
      stand(p, k, 109 * s, fade)
      return
    }
    if (kind === 'blade' && id === 'F15') {
      glint(p, -1.26, k, 17 * s, fade * 0.45)
      return
    }
    if (kind === 'area') {
      if (id === 'F15') {
        frost(p, u, r)
      } else if (id === 'P30') {
        if (
          fx.some(
            (x) =>
              x.id === id && x.kind === 'area' && x.start === f.start && (x.r > f.r || (!f.mask && x.mask)),
          )
        )
          return
        decree(o, -0.72, 167 * s, fade, 'tide', 1.63)
        glint(o, 0.74, 'sun', 54 * s, fade ** 3)
        light(o, 'sun', 98 * s, fade * 0.5, 0.23)
      } else if (id === 'F07' || id === 'F05') {
        scatter(o, k, u, 109 * s, 36, -Math.PI / 2, 4.3)
      } else {
        ctx.save()
        ctx.translate(...p)
        ctx.scale(1, 0.52)
        const size = Math.max(27, r * 35.36) * camZoom
        if (id === 'F10' || id === 'F21') flower([0, 0], k, u, size, 8)
        else
          for (let j = 0; j < 18; j++) {
            const b = (j * tau) / 18 + 0.34 * u
            print(
              'plume',
              k,
              polar([0, 0], b, size * 0.25),
              b + 0.36,
              size * (0.45 + 0.3 * noise(j)) * ease(u * 4),
              1,
              fade,
            )
          }
        ctx.restore()
      }
      return
    }
    if (kind === 'lotus') {
      flower(o, k, u, 56 * s, id === 'P07' ? 7 : 5)
      return
    }
    if (kind === 'feather') {
      print('plume', k, o, a, L, 1.38, fade)
      return
    }
    if (kind === 'evasion') {
      for (const side of [-1, 1]) {
        const delta = side * ease(u) * 74 * s
        yan(move(o, delta, -u * 46), -1.57 + side * 1.17, u, side, 0.64 * s, fade)
        print('silk', 'ice', o, side > 0 ? -0.35 : -2.79, abs(delta), 2, fade * 0.75)
      }
      return
    }
    if (kind === 'status') {
      for (const side of [-1, 1])
        print('petal', 'plum', move(o, side * 21, 0), -1.57 + side * 0.45, 36 * s, side, 0.5 * fade)
      return
    }
    if (kind === 'fracture') {
      for (let i = 0; i < 5; i++) cleave(o, polar(o, (tau * i) / 5, (25 + noise(i) * 44) * s), k, u)
      return
    }
    if (kind === 'natal' || kind === 'sigil') {
      ctx.save()
      ctx.translate(...p)
      ctx.scale(1, 0.52)
      flower([0, 0], k, u, 72 * s, 9)
      ctx.restore()
      for (const side of [-1, 1]) print('plume', k, o, -Math.PI / 2 + side * 0.55, 86 * s, side, fade)
      return
    }
    if (kind === 'proc' || kind === 'script') {
      if (id === 'P02') return meridian(move(o, 0, -30 * s), u)
      if (id === 'P04') return foldingFan(move(o, 0, -32 * s), u)
      if (id === 'P16') return sutra(o, u)
      if (id === 'P26') {
        for (let j = 0; j < 4; j++)
          print('petal', 'peony', o, (j * tau) / 4 + 0.8 + u * 0.24, 70 * s * fade, 1.2, fade)
      } else if (id === 'P22') {
        for (let i = 0; i < 3; i++) print('plume', k, o, 2.7 + i * 0.4, 78 * s, 1, fade)
      } else if (id === 'P14') echoArt(move(o, -49, 0), move(o, 49, 0), k, u)
      else light(o, k, 61 * s, 0.55 * fade)
    }
  }
  const backdrop = sheet(1280, 720)
  let built = false
  function landscape() {
    if (!built) {
      const c = backdrop.getContext('2d')
      c.drawImage(stage, 0, 0, 1280, 720)
      c.fillStyle = '#05223755'
      c.fillRect(0, 0, 1280, 720)
      const fog = c.createRadialGradient(640, 350, 75, 640, 350, 706)
      fog.addColorStop(0, '#46778b19')
      fog.addColorStop(0.63, '#050b2155')
      fog.addColorStop(1, '#010717ef')
      c.fillStyle = fog
      c.fillRect(0, 0, 1280, 720)
      built = true
    }
    ctx.drawImage(backdrop, 0, 0)
  }
  function caption() {
    ctx.save()
    ctx.fillStyle = '#e6c184'
    ctx.font = '600 15px system-ui'
    ctx.fillText('TÔNG MÔN BÁ ĐẠO    /    KIẾM TU    /    ' + focusId, 54, 56)
    ctx.font = 'bold 36px serif'
    ctx.fillStyle = '#fff4dd'
    ctx.fillText(nm(focusId), 52, 104)
    ctx.font = '17px system-ui'
    ctx.fillStyle = '#bfdedc'
    ctx.fillText(
      ['Nhân', 'Tiên', 'Thần'][age] +
        '     ·     Thành thạo ' +
        mastery +
        '     ·     ' +
        $('indVariant').selectedOptions[0].textContent,
      54,
      137,
    )
    ctx.fillStyle = '#e6c184'
    ctx.font = '600 14px system-ui'
    ctx.fillText('VFX STUDIO   /   02', 54, 668)
    ctx.font = '15px system-ui'
    ctx.fillStyle = '#b7c9d2'
    ctx.fillText(
      (layer === 'solo'
        ? 'VFX riêng   ·   Zoom '
        : 'Bản duyệt   ·   TEC01   /   Nhân vật mô phỏng   ·   Zoom ') +
        camZoom +
        '×',
      229,
      668,
    )
    ctx.textAlign = 'right'
    ctx.fillText(
      sourceCase === 'natural' ? 'Nguồn tự nhiên' : $('indSource').selectedOptions[0].textContent,
      1224,
      668,
    )
    ctx.restore()
  }
  function draw(clock = t + (playing ? acc : 0)) {
    $('lockedHap').hidden = focusId !== 'F19' || !individual
    if ($('lockedHap').hidden && !$('hapClip').paused) $('hapClip').pause()
    // Preserve the diagnostic renderer and the locked F19 choreography.
    const diagnostics =
      !$('inkEnable').checked ||
      !stage.naturalWidth ||
      !individual ||
      focusId === 'F19' ||
      !closure ||
      !legal(focusId) ||
      wall ||
      ['camCoord', 'camMask', 'tecDebug', 'tecRanges'].some((k) => $(k).checked)
    const note = diagnostics ? ' · TEC01 gốc' : ' · Bản duyệt'
    if ($('inkNote').textContent !== note) $('inkNote').textContent = note
    if (diagnostics) return false
    time = clock
    zoom = camZoom / 1.65
    const people = [...actors, ...enemies, ...summons.filter((s) => s.until > t)]
      .filter(alive)
      .sort((a, b) => project(a)[1] - project(b)[1])
    if (layer === 'both') landscape()
    else if (layer === 'solo' || layer === 'paper') {
      ctx.fillStyle = layer === 'solo' ? '#0a1524' : '#cec2aa'
      ctx.fillRect(0, 0, 1280, 720)
    } else ctx.clearRect(0, 0, 1280, 720)
    for (const f of fx) if (f.id === 'F15' && f.kind === 'area') discharge(f, true)
    for (const a of actors.filter(alive)) stateArt(a, true)
    if (layer === 'both') for (const a of people) pose(a)
    for (const a of actors.filter(alive)) {
      if (a.action === 'F11' && a.free > t) mountainCast(a)
      if (a.fire > t) light(move(project(a), 0, -40 * zoom), 'cinnabar', 58 * zoom, 0.42)
      stateArt(a, false)
    }
    for (const e of enemies.filter(alive)) {
      const loc = project(e)
      for (const m of Object.values(e.markLedger || {}))
        if (m.expiry > t) {
          for (let i = 0; i < m.n; i++)
            print(
              'petal',
              'cinnabar',
              move(loc, (i - (m.n - 1) / 2) * 16, -104 * zoom),
              -1.57,
              27 * zoom,
              1.45,
              0.86,
            )
        }
      if (e.burn?.left > 0 && !fx.some((f) => f.id === 'P07' && f.kind === 'lotus' && d(e, f.a) < 0.3))
        flower(
          move(loc, 0, -29 * zoom),
          'peony',
          0.44 + 0.08 * sin(time * 6),
          31 * zoom,
          Math.min(7, e.burn.left),
        )
    }
    for (const g of summons.filter((s) => s.until > t && alive(s) && alive(s.owner))) {
      const q = move(project(g), 0, -32 * zoom)
      // The spirit persists independently of remaining sword rights.
      familiar(q)
      for (let j = 0; j < g.rights; j++) {
        const b = (tau * j) / g.rights + time
        bladeAt(polar(q, b, 52 * zoom, 0.58), b, 38 * zoom, 'moon', 1)
      }
    }
    for (const f of fx) discharge(f)
    if (layer === 'both' || layer === 'solo') caption()
    return true
  }
  $('inkGround').onchange = () => paint()
  $('inkEnable').onchange = () => paint()
  $('inkTake').onclick = () => {
    for (const id of ['camMask', 'camCoord', 'tecDebug', 'tecRanges', 'tecWall']) $(id).checked = false
    for (const id of ['tecFocus', 'closureMode', 'inkEnable', 'tecPressure', 'presentationMode'])
      $(id).checked = true
    $('tecSeed').value = $('tecSeed').defaultValue
    $('camZoom').value = '1.15'
    $('reviewParent').value = 'F11'
    const admitted = ['P02', 'P04', 'P09', 'P14', 'P22', 'P24', 'P26', 'P28', 'F06']
    window.swordPreview.setup(focusId, 2, 100, 'normal', admitted.includes(focusId) ? 'admitted' : 'natural')
    playing = true
    ui()
  }
  $('hapFile').onchange = async (e) => {
    const file = e.target.files[0],
      player = $('hapClip'),
      status = $('hapStatus')
    player.pause()
    if (player.src) URL.revokeObjectURL(player.src)
    player.removeAttribute('src')
    player.hidden = true
    if (!file) return
    if (!crypto.subtle) {
      status.textContent = 'Mở HTML độc lập để kiểm SHA-256.'
      return
    }
    const digest = await crypto.subtle.digest('SHA-256', await file.arrayBuffer())
    if (e.target.files[0] !== file) return
    const sha = Array.from(new Uint8Array(digest), (n) => n.toString(16).padStart(2, '0')).join('')
    if (sha !== '0c85d894f8f96caf2f61524ff4407d7a3959d15213857ed68fffe57628163dbb') {
      status.textContent = 'Không trùng SHA-256 của master F19.'
      return
    }
    status.textContent = 'F19 · Provisional LOCK · Đúng SHA-256'
    player.src = URL.createObjectURL(file)
    player.hidden = false
  }
  return {
    draw() {
      layer = $('inkGround').value
      try {
        return draw()
      } finally {
        layer = 'both'
      }
    },
  }
})()
