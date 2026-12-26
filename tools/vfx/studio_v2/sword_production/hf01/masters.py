"""Issue 84, eight offline art passes for the Studio V2 sword stage.
Run with moderngl/glcontext, numpy, scipy, Pillow, EGL Mesa and ffmpeg.
Keeps the TEC01 camera plate and foley. Never runs a gameplay tick.
Usage: python -B masters.py /path/to/private/output
Sources: R16 motion pages, Hac Lang Vuong, Jian weapon, AT01/06/07, MIT
Maneki spark (see resource_library/r1/maneki), Jade Current and R04 terrain.
References by method: F19 multilayer blade (8ba31f69), R9.4 I01-I05
(36805ac8), FX08 R2 crest profile and timing. No private archive bytes,
retired character sheets or proprietary reference frames in this module.
All timings are illustrative for issue 84 and independent of combat authority.
"""

from pathlib import Path
import sys, io, base64, wave, subprocess, argparse
from math import sin, cos, pi, atan2, sqrt, exp, tau
import numpy as np
from PIL import Image, ImageDraw, ImageFont
import moderngl as gl

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
sys.path.insert(0, str(HERE.parent / "tec01"))
from export import stage
from reel import mix

W, H = 1280, 720
TITLES = [
    "Kiếm quang",
    "Linh kiếm",
    "Kiếm vũ",
    "Cự kiếm",
    "Kiếm trận",
    "Linh thể",
    "Linh lực",
    "Va chạm",
]
HIT = [1.46, 1.94, 1.22, 2.06, 2.08, 2.33, 2.20, 1.39]
DURATION = [3.1, 3.6, 4.3, 4.2, 4.4, 4.2, 4.1, 3.8]
CAST = [5, 15, 15, 8, 15, 15, 15, 4]
WHITE = (1.0, 1.0, 1.0)
ICE = (0.32, 0.82, 1.12)
GOLD = (1.15, 0.68, 0.22)
LIME = (0.49, 0.98, 0.63)
ROSE = (1.0, 0.25, 0.17)
VIOLET = (0.64, 0.41, 1.04)
TEAL = (0.14, 1.0, 0.87)


def sat(x):
    return max(0.0, min(1.0, x))


def S(x):
    x = sat(x)
    return x * x * (3 - 2 * x)


def gate(t, a, b, c, d):
    return S((t - a) / (b - a)) * S((d - t) / (d - c))


def R(i):
    return (sin(i * 78.233 + 13.97) * 43758.5453) % 1.0


def vec(a, r=1):
    return complex(cos(a), sin(a)) * r


def arg(p):
    return atan2(p.imag, p.real)


A = 389 + 428j
B = 857 + 454j
O = A + 43 - 72j
Q = B - 65j

c = gl.create_standalone_context(backend="egl")
c.enable(gl.BLEND)
c.blend_func = gl.ONE, gl.ONE_MINUS_SRC_ALPHA
prog = c.program(
    vertex_shader="""#version 330
in vec2 xy,tc; in vec4 color; out vec4 dye; out vec2 uv;
void main(){gl_Position=vec4(xy/vec2(640,360)-1.,0.,1.);uv=tc;dye=color;}
""",
    fragment_shader=(HERE / "energy.frag").read_text(),
)
for i, key in enumerate(("src", "jade", "silk")):
    prog[key] = i
vbo = c.buffer(reserve=4000000, dynamic=True)
vao = c.vertex_array(prog, [(vbo, "2f 2f 4f", "xy", "tc", "color")])
hdr = c.texture((W, H), 4, dtype="f2")
scene = c.framebuffer([hdr])
screen = c.simple_framebuffer((W, H), components=3)
finish = c.program(
    vertex_shader="""#version 330
out vec2 uv;void main(){vec2 p=vec2(gl_VertexID==1?2:0,gl_VertexID==2?2:0);gl_Position=vec4(p*2.-1.,0.,1.);uv=p;}
""",
    fragment_shader="""#version 330
uniform sampler2D image; uniform float fade; in vec2 uv; out vec4 frag;
void main(){
 vec3 a=textureLod(image,uv,0.).rgb;
 vec3 b=textureLod(image,uv,2.5).rgb;
 vec3 k=textureLod(image,uv,4.5).rgb;
 a+=.33*max(b-.52,0.)+.22*max(k-.28,0.);
 vec3 hot=max(a-.72,0.);
 a=min(a,vec3(.72))+.28*hot/(hot+.28);
 frag=vec4(a*fade,1.);
}""",
)
quad = c.vertex_array(finish, [])
tex = {}


def load(k, im, wrap=False):
    if not isinstance(im, Image.Image):
        im = Image.open(im)
    im = im.convert("RGBA")
    t = c.texture(im.size, 4, im.tobytes())
    t.repeat_x = t.repeat_y = wrap
    t.build_mipmaps()
    tex[k] = t


def draw(mode, k, data, kind=gl.TRIANGLE_STRIP, phase=0):
    if len(data) < 3:
        return
    data = np.ascontiguousarray(data, dtype="f4")
    vbo.write(data)
    prog["mode"] = mode
    prog["phase"] = phase
    tex[k].use(0)
    vao.render(kind, vertices=len(data))


def sprite(
    k, p, w, h, angle=0, gain=1, color=WHITE, mode=1, pivot=(0.5, 0.5), phase=0, flat=1
):
    if gain <= 0.001 or w == 0 or h == 0:
        return
    z = vec(angle)
    data = []
    for u, v in ((0, 0), (1, 0), (0, 1), (1, 1)):
        d = z * complex((u - pivot[0]) * w, (v - pivot[1]) * h)
        data.append((p.real + d.real, p.imag + d.imag * flat, u, v, *color, gain))
    draw(mode, k, data, phase=phase)


def light(p, r, col, gain, flat=1):
    sprite("dot", p, r * 2, r * 2 * flat, 0, gain, col, 2)


def ribbon(path, w, col, gain, phase=0, points=42, taper=0.7):
    if gain < 0.002:
        return
    pts = [path(i / points) for i in range(points + 1)]
    data = []
    for i, p in enumerate(pts):
        t = i / points
        d = pts[min(points, i + 1)] - pts[max(0, i - 1)]
        normal = 1j * d / max(abs(d), 0.001)
        for v in (0, 1):
            q = p + normal * (v - 0.5) * w * max(0.001, sin(pi * t)) ** taper
            data.append(
                (q.real, q.imag, t, v, *col, gain * min(1, t * 12, (1 - t) * 17))
            )
    draw(4, "dot", data, phase=phase)


def flecks(items):
    data = []
    for p, d, w, col, a in items:
        if a < 0.003:
            continue
        n = d * 1j * w / max(0.001, abs(d))
        for u, v in ((0, 0), (0, 1), (1, 1), (1, 1), (1, 0), (0, 0)):
            q = p + (u - 0.5) * d + (v - 0.5) * n
            data.append((q.real, q.imag, u, v, *col, a))
    draw(1, "spark", data, gl.TRIANGLES)


def blade(p, angle, length, f, clr, seed=0, wide=1):
    if f < 0.002:
        return
    z = vec(angle)
    sprite(
        "blade",
        p,
        length * 0.5 * wide,
        length,
        angle - pi / 2,
        f,
        clr,
        3,
        (0.502, 0.987),
        seed,
    )
    sprite(
        "ray",
        p - 0.40 * length * z,
        length * 0.86,
        length * 0.105 * wide,
        angle,
        f * 0.84,
        clr,
    )
    light(p - 0.71 * length * z, length * 0.085, clr, f * 0.55)


def prepare():
    bg = Image.open(io.BytesIO(base64.b64decode(stage().split(",")[1]))).resize((W, H))
    y, x = np.mgrid[:H, :W]
    v = np.clip(1.18 - ((x - 640) / 820) ** 2 - ((y - 365) / 645) ** 2, 0.31, 1.04)
    color = np.array(bg) * np.array([0.78, 1.0, 1.04]) * v[:, :, None] + np.array(
        [5, 10, 16]
    )
    load("bg", Image.fromarray(np.uint8(np.clip(color, 0, 255))))
    eye = Image.new("RGBA", (64, 64))
    ed = ImageDraw.Draw(eye)
    ed.ellipse((1, 1, 62, 62), "#fbe680")
    ed.ellipse((7, 7, 57, 57), "#651b0d")
    ed.ellipse((13, 11, 52, 54), "#170e10")
    ed.ellipse((32, 15, 43, 27), "white")
    load("eye", eye)
    load("dot", Image.new("RGBA", (2, 2), "white"))
    jade = ROOT / "source_art/vfx/jade_current/Texture"
    load("current", jade / "Current.png", True)
    load("silk", jade / "Silk.png", True)
    load(
        "spark", ROOT / "source_art/vfx/resource_library/r1/maneki/painterly_spark.png"
    )
    load(
        "blade",
        ROOT
        / "godot/labs/character_family/aschar_v9_batch1/assets/weapons/AS48_KIEMTU_JIAN_CANDIDATE.png",
    )
    for num, keys in [
        (
            1,
            {
                0: "breath",
                4: "cut",
                7: "ray",
                8: "pearl",
                9: "star",
                12: "tide",
                13: "mist",
                14: "cloud",
            },
        ),
        (
            6,
            {
                0: "flash",
                1: "spray",
                2: "strike",
                4: "slash",
                5: "crescent",
                8: "split",
                12: "shard",
                15: "chips",
            },
        ),
        (7, {0: "gold", 3: "spear", 6: "wave", 8: "fire", 13: "leaf"}),
    ]:
        a = Image.open(
            next(
                (
                    ROOT / "source_art/vfx/sword_bc01_art_production/modular_r2/masters"
                ).glob(f"AT{num:02}*png")
            )
        )
        for idx, key in keys.items():
            x = idx % 4
            y = idx // 4
            cell = a.crop(
                (
                    round(x * 313.5),
                    round(y * 313.5),
                    round((x + 1) * 313.5),
                    round((y + 1) * 313.5),
                )
            )
            data = np.array(cell)
            Y, X = np.mgrid[: cell.height, : cell.width]
            border = np.minimum.reduce((X, Y, cell.height - 1 - Y, cell.width - 1 - X))
            matte = (
                [58, 58, 39, 28][idx // 4]
                if num == 6
                else (42 if idx >= 12 else 13)
                if num == 1
                else 4
            )
            data[:, :, 3] = np.uint8(
                np.clip((data[:, :, 3].astype(float) - matte) / (255 - matte), 0, 1)
                * 255
                * np.clip((border - 4) / 26, 0, 1)
            )
            load(key, Image.fromarray(data))
    for n, count in ((4, 38), (5, 40), (8, 72), (15, 105), (1, 90)):
        page = Image.open(
            ROOT / f"tools/game-production/character-studio/r16/sheets/{n}.webp"
        )
        for i in range(count):
            x = i % 12 * 240
            y = i // 12 * 192
            load(
                (n, i),
                page.crop((x, y, x + 240, y + 192)).transpose(
                    Image.Transpose.FLIP_LEFT_RIGHT
                ),
            )
    for act, count in [("idle", 4), ("hit", 2)]:
        for n in range(count):
            im = Image.open(
                ROOT
                / f"source_art/monsters/r2_catalogue/frames/hac_lang_vuong/se/{act}/{n:02d}.png"
            ).transpose(Image.Transpose.FLIP_LEFT_RIGHT)
            im = im.crop((5, 18, 95, 99)) if act == "idle" else im.crop((8, 25, 93, 99))
            load((act, n), im)
    for i, title in enumerate(TITLES):
        im = Image.new("RGBA", (860, 192))
        d = ImageDraw.Draw(im)

        def ft(name, size):
            return ImageFont.truetype(
                "/usr/share/fonts/truetype/dejavu/DejaVu" + name + ".ttf", size
            )

        d.text(
            (12, 3),
            f"K I Ế M   T U     /     M 0 {i + 1}",
            font=ft("Sans-Bold", 23),
            fill="#e5be7c",
        )
        d.text(
            (9, 42),
            title,
            font=ft("Serif", 65),
            fill="#fff3da",
            stroke_width=2,
            stroke_fill="#152234",
        )
        load(i, im)
    tex["current"].use(1)
    tex["silk"].use(2)


# I01–I05 contact transfer. Feet, airburst, elevated pressure, spray and residue
# are on distinct envelopes; no extra hit is generated by a flying fragment.
def surface(p, u, r, col, power, seed):
    if not 0 < u < 1:
        return
    R0 = r * (1 - (1 - u) ** 2.7)
    fade = gate(u, 0, 0.06, 0.23, 1) * power
    light(p, r, col, 0.37 * (1 - u) ** 4 * power, 0.52)
    for j in range(2):
        band = []
        for i in range(145):
            a = i * tau / 144
            z = vec(a)
            q = i / 144
            wave = (
                sin(a * 9 + seed + u * 5)
                + 0.58 * cos(a * 17 - u * 6)
                + 0.22 * sin(33 * a + seed)
            )
            rr = R0 * (1 + 0.021 * wave) * (0.83 if j else 1)
            for v in (0, 1):
                height = j * v * (0.18 + 0.075 * wave) * r * sin(pi * u) ** 0.65
                d = rr * (0.68 + 0.42 * v if j == 0 else 0.96 + 0.11 * v)
                band.append(
                    (
                        p.real + z.real * d,
                        p.imag + z.imag * d * 0.52 - height,
                        q,
                        v,
                        *col,
                        fade * (0.76 - 0.21 * j),
                    )
                )
        draw(5, "dot", band, phase=seed + j)
    for i in range(11):
        a = 2.4 * i + seed
        l = r * (0.38 + 0.48 * R(i + 7))
        q = p + vec(a, R0 * (0.81 + 0.19 * R(i)))
        q = complex(q.real, p.imag + (q.imag - p.imag) * 0.52 - 19 * u)
        sprite("mist", q, l, l * 0.46, 0.2 * sin(i + u * 4), fade * 0.14, col)


def hit(p, u, col, scale=1, seed=0):
    if not 0 <= u < 1:
        return
    flash = exp(-u * 14) * scale
    light(p, 117 * scale, col, flash * 0.85)
    sprite("flash", p, 196 * scale, 169 * scale, seed, flash * 1.13)
    sprite("strike", p, 262 * scale, 135 * scale, 0.19 + seed * 0.2, flash * 1.1, col)
    dust = []
    for i in range(58):
        d = R(i + 54 + seed)
        a = i * 2.4 + seed
        t = sat(u / (0.26 + 0.73 * d))
        r = scale * (48 + 123 * R(i + 33))
        q = p + vec(a, r * (1 - (1 - t) ** 2))
        q += complex(25 * t, 77 * t * t - 62 * t) * scale
        tail = vec(a, scale * (5 + 37 * d) * (1 - t)) + complex(0, 7 * t * t) * scale
        dust.append(
            (
                q,
                tail,
                scale * (1 + 2.6 * d),
                WHITE if i % 5 == 0 else col,
                2 * (1 - t) ** 1.4,
            )
        )
    flecks(dust)


def charge(p, t, l, col, r=99):
    if not 0 < t < l + 0.15:
        return
    u = sat(t / l)
    a = gate(t, 0, 0.21, l - 0.07, l + 0.15)
    light(p, 94, col, a * (0.34 + u * 0.57))
    sprite("pearl", p, 38 + 36 * u, 38 + 36 * u, t * 2, a * 0.85, col)
    dust = []
    for i in range(49):
        phi = i * 2.4
        v = (t * (1 + 0.5 * R(i)) + R(i + 9)) % 1
        q = p + vec(phi + 0.72 * v, r * (1 - v) ** 1.3)
        dust.append(
            (q, (p - q) * 0.22, 1.3 + 2 * R(i + 12), col, a * sin(pi * v) * 1.6)
        )
    flecks(dust)


def flow(p, q, t, l, w, col, power=1):
    if not 0 < t < l + 0.42:
        return
    k = 1 - (1 - sat(t / l)) ** 1.65
    d = q - p
    size = w * (0.62 + 0.38 * sin(t * 11) ** 2)
    head = p + k * d
    alpha = power * gate(t, 0, 0.1, l, l + 0.42)
    rear = p + sat((t - 0.26) / l) ** 1.5 * d
    for i in range(3):

        def line(v):
            return (
                rear
                + (head - rear) * v
                + vec(
                    arg(d) + pi / 2,
                    sin(pi * v)
                    * size
                    * (0.12 + 0.19 * i)
                    * sin(5 * v - 13 * t + 2.1 * i),
                )
            )

        ribbon(line, size / (1 + 0.68 * i), col, alpha * (0.9 - i * 0.17), i * 0.3)
    light(head, size * 0.89, col, alpha * 0.7)
    sprite(
        "ray", head, size * 2, size * 0.88, arg(d) + 0.29, alpha, col, pivot=(0.83, 0.4)
    )


def cut(t):
    charge(O, t, 0.73, GOLD, 83)
    u = sat((t - 0.73) / 0.73)
    a = gate(t, 0.69, 0.95, 1.36, 1.68)
    if a:
        tip = O + (Q - O) * u**1.45

        def crescent(v):
            z = 2 * v - 1
            return tip + complex(-154 * z * z - 38 * z, 168 * z - 28 * z * z) * (
                0.30 + 0.78 * S(u * 2)
            )

        for i in range(4):
            ribbon(
                lambda v: crescent(v) - i * (11 + 13 * sin(6 * v + t * 7)) + i * 6j,
                74 - i * 14,
                [GOLD, WHITE, GOLD, ROSE][i],
                a * [1.1, 0.51, 0.38, 0.39][i],
                i * 0.73,
            )
        sprite("cut", tip - 62, 202, 58, 0.24, a * 0.45, GOLD)
        flecks(
            [
                (
                    crescent(R(i)) - R(i + 63) * 185,
                    complex(23 + 78 * R(i), -6),
                    R(i + 7) * 4 + 1,
                    GOLD,
                    a * R(i + 3) * 1.8,
                )
                for i in range(86)
            ]
        )
        light(tip, 124, GOLD, 0.36 * a)
    hit(Q, t - 1.46, GOLD, 1.28)
    q = t - 1.46
    if 0 < q < 0.82:
        sprite("split", Q, 214, 182, -0.23, (1 - q / 0.82) ** 2, GOLD)
        sprite("cut", Q, 314, 84, 0.02, exp(-q * 7), WHITE)


def spirit(t):
    charge(O, t, 0.84, TEAL)
    u = sat((t - 1.19) / 0.75)
    f = gate(t, 0.28, 0.92, 1.94, 2.18)
    if f:
        p = O + complex(152, -69 + 11 * sin(t * 5)) * (1 - u * u) + u * u * (Q - O)
        a = -1.02 * (1 - S((t - 0.36) / 0.76)) + 0.219
        z = vec(a)
        L = 84 + 187 * S((t - 0.33) / 0.55)
        for i in range(3):

            def thread(v):
                return (
                    p
                    - z * (L * v + u * 192 * v)
                    + 1j * z * (31 + 0.08 * L) * sin(v * 8 + t * 6 + i * 2.1) * v**0.55
                )

            ribbon(thread, 24 + i * 12, TEAL, 0.32 * f, i)
        light(p - z * L * 0.51, L * 0.73, TEAL, 0.35 * f, 0.51)
        blade(p, a, L, f, TEAL, 0, 1.36)
        sprite("star", p - z * 0.675 * L, 56, 56, t * 0.6, f * 0.55, WHITE)
        flecks(
            [
                (
                    p
                    - z * R(i) * L
                    + 1j * z * (R(15 + i) - 0.5) * 126 * sin(t * 3 + i),
                    z * 9,
                    2,
                    TEAL,
                    f * 0.9,
                )
                for i in range(50)
            ]
        )
    hit(Q, t - 1.94, TEAL, 1.11)
    surface(B, (t - 1.94) / 0.96, 151, TEAL, 0.64, 1)


def rain(t):
    charge(O, t, 0.69, ICE)
    a = gate(t, 0.67, 1.21, 2.85, 3.66)
    sprite("cloud", B, 414, 139, 0.02, a * 0.36, ICE)
    light(B, 183, ICE, 0.32 * a, 0.52)
    for i in range(36):
        wave = i // 9
        dt = t - 1.22 - 0.456 * wave - 0.174 * R(i + 73)
        if not -0.52 < dt < 0.72:
            continue
        end = B + vec(i * 2.4, 150 * sqrt(R(i + 6)))
        end = complex(end.real, B.imag + (end.imag - B.imag) * 0.52)
        angle = 0.99
        z = vec(angle)
        dur = 0.31 + 0.19 * R(i + 2)
        u = sat(1 + dt / dur)
        p = end - z * (1 - u**1.46) * (635 + R(i) * 110)
        l = 92 + 54 * R(i + 12) + (end.imag - B.imag) * 0.3
        f = gate(dt, -dur, -dur + 0.08, 0, 0.22)
        if f:
            tail = l * (2.24 + 1.36 * R(i + 31)) * sat(1 - dt * 3.7)
            ribbon(lambda v: p - z * tail * v, l * 0.29, ICE, 0.63 * f, i, 12, 0.55)
            sprite(
                "ray", p - z * tail * 0.52, tail, 0.22 * l, angle + 0.23, f * 0.69, ICE
            )
            if dt < 0:
                blade(p, angle, l, f, ICE, i, 1.04)
            if dt >= 0:
                sprite("spray", end - 24j, l, l * 0.82, 0.09, f, ICE)
                light(end, 46, ICE, f)
        if dt >= 0:
            flecks(
                [
                    (
                        end
                        + vec(-2.83 + R(i + j) * 2.36, (50 + 130 * R(j)) * dt * 2)
                        + 230j * dt * dt,
                        vec(-2.83 + R(i + j) * 2.36, 12),
                        1.7,
                        ICE,
                        sat(1 - dt * 2),
                    )
                    for j in range(9)
                ]
            )
    for i in range(4):
        surface(B, (t - 1.28 - 0.456 * i) / 0.82, 182, ICE, 0.41, i)
        hit(Q, t - 1.30 - 0.456 * i, ICE, 0.62, i)


def giant(t):
    u = sat((t - 1.54) / 0.52)
    p = B - 177j * (1 - u**2.6)
    a = gate(t, 0.32, 1.18, 2.38, 2.97)
    charge(O, t, 1.42, VIOLET)
    if a:
        light(p - 122j, 248, VIOLET, a * 0.45)
        for i in range(8):

            def trace(v):
                return p + complex(
                    (47 + 26 * R(i)) * sin(t * 3 + i * 2.4 + v * 5) * sqrt(v),
                    -v * (245 + 129 * u**2.6),
                )

            ribbon(trace, 24 + 18 * R(i), ICE if i % 2 else VIOLET, 0.53 * a, i * 0.84)
        blade(p, pi / 2, 257 + 137 * u**2.6, a, (0.72, 0.59, 1.07), 0.43, 1.44)
        sprite("star", p - (180 + 95 * u**2.6) * 1j, 197, 91, 0, a * 0.73, ICE)
        for i in range(9):
            y = (R(i) - t * 0.57) % 1
            sprite(
                "shard",
                p
                + complex(
                    (1 if i % 2 else -1) * (43 + 42 * R(i)), -y * (234 + 141 * u**2.6)
                ),
                56,
                23,
                -1.03,
                a * sin(pi * y),
                ICE,
            )
    hit(B - 14j, t - 2.06, VIOLET, 1.49)
    surface(B, (t - 2.06) / 1.34, 239, VIOLET, 1.1, 2)
    if 2.06 < t < 3.68:
        sprite("split", B, 423, 234, 0, gate(t, 2.06, 2.17, 2.58, 3.68), ICE, flat=0.52)
        for i in range(13):
            v = sat((t - 2.06) / (0.52 + R(i) * 0.53))
            sprite(
                "shard",
                B
                + complex(
                    276 * (R(i) - 0.5) * v, -4 * v * (1 - v) * (77 + 132 * R(i + 4))
                ),
                82,
                42,
                i + v * 5,
                (1 - v) * 1.4,
                ICE,
            )


def engrave():
    # Broken trigram seals, bracketed petals and interlocked sword points.
    im = Image.new("RGBA", (1440, 1440))
    d = ImageDraw.Draw(im)

    def pt(r, a):
        z = vec(a, r) + 720 + 720j
        return z.real, z.imag

    def stroke(p, w=3):
        d.line([pt(r, a) for r, a in p], "#ffe8aa", w, joint="curve")

    for i in range(8):
        a = pi * i / 4
        for side in (-1, 1):
            stroke(
                [
                    (90, a),
                    (196, a + side * 0.22),
                    (301, a + side * 0.18),
                    (420, a),
                    (348, a + 0.30 * side),
                    (285, a + 0.39 * side),
                ],
                5,
            )
            stroke(
                [
                    (151, a),
                    (201, a + side * 0.11),
                    (285, a + side * 0.09),
                    (366, a),
                    (182, a),
                ],
                4,
            )
            stroke(
                [
                    (462, a),
                    (533, a + side * 0.08),
                    (561, a + side * 0.054),
                    (526, a + side * 0.024),
                    (493, a),
                ],
                4,
            )
            for k in range(3):
                offset = 0.065 if (i >> k) & 1 else 0
                r = 536 + k * 29
                stroke(
                    [(r, a + 0.393 + side * offset), (r - 4, a + 0.393 + side * 0.176)],
                    13,
                )
            stroke(
                [
                    (618, a + side * 0.08),
                    (646, a + side * 0.13),
                    (652, a + side * 0.19),
                ],
                4,
            )
        for r in (80, 123, 404, 663):
            d.polygon(
                [pt(r - 19, a), pt(r, a + 0.024), pt(r + 19, a), pt(r, a - 0.024)],
                fill="#fffdeb",
            )
    load("seal", im)


def array(t, floor=False):
    a = gate(t, 0.28, 1.16, 2.51, 3.56)
    r = 226 * (0.31 + 0.69 * S((t - 0.24) / 0.68))
    turn = t * 0.41 + 1.1 * S((t - 1.3) / 0.87)
    if not floor:
        charge(O, t, 0.91, GOLD)
    if a and floor:
        light(B, r * 1.4, GOLD, a * 0.23, 0.52)
        sprite(
            "dot", B, r * 2.23, r * 2.23, -turn, a, GOLD, 6, phase=t * 0.4, flat=0.52
        )
        sprite("seal", B, r * 2.06, r * 2.06, turn, 1.33 * a, WHITE, flat=0.52)
    if floor:
        return
    if a:
        for i in range(8):
            angle = tau * i / 8 + turn
            z = vec(angle, r * 0.86)
            p = B + complex(z.real, z.imag * 0.52)
            f = gate(t, 0.47 + 0.068 * i, 1.07 + 0.068 * i, 2.32, 2.78)
            h = 69 + 58 * S((t - 1.34) / 0.58) + 19 * sin(t * 6 + i)
            if f:
                blade(p, pi / 2, h, f, GOLD, 0.125 * i)
                light(p, 42, GOLD, f * 0.6, 0.52)
                sprite("ray", p - h * 0.55j, h * 1.75, 29, 1.82, f * 0.39, GOLD)
                flow(p, Q, t - 1.68, 0.4, 29, GOLD, f * 0.48)
        if t > 2.08:
            v = sat((t - 2.08) / 0.96)
            sprite(
                "tide",
                B - 145j * v,
                352 * (1 - 0.76 * v),
                218 * v,
                0.06,
                (1 - v) * 1.2,
                GOLD,
            )
    hit(Q, t - 2.08, GOLD, 1)
    surface(B, t - 2.08, 235, GOLD, 0.58, 3)


def koi(t):
    # A swimming body swept along a time-delayed spine, not a deformed still.
    f = gate(t, 0.32, 0.76, 2.29, 2.72)
    charge(O, t, 0.79, GOLD)
    if f:

        def swim(t):
            u = max(0.0, (t - 0.30) / 2.03)
            return O + complex(
                (Q - O).real * u**1.69 - 58 * sin(tau * u),
                -107 * sin(pi * u) + 50 * sin(2 * tau * u) + u * (Q - O).imag,
            )

        s = (0.12 + 0.88 * S((t - 0.42) / 0.65)) * (1 - 0.38 * S((t - 2.07) / 0.4))
        tip = swim(min(t, 2.33))

        # Transport the heading down equal-length vertebrae, as in R9.4.
        # Sample the past continuously, including after the head reaches contact.
        def heading(age):
            now = min(2.33, max(0.32, age))
            return arg(swim(now) - swim(now - 0.035))

        z = vec(heading(t))
        bones = [tip]
        theta = heading(t)
        for bone in range(1, 65):
            u = bone / 64
            wish = heading(t - 0.32 * u) + 0.40 * u**1.32 * sin(8 * u - 10 * t)
            theta += max(-0.044, min(0.044, arg(vec(wish - theta))))
            bones.append(bones[-1] - vec(theta, 218 * s / 64))

        def spine(u):
            i = min(63, int(64 * sat(u)))
            return bones[i] + (bones[i + 1] - bones[i]) * (64 * u - i)

        def axis(u):
            return vec(arg(spine(u + 0.014) - spine(max(0.0, u - 0.014))))

        caudal = axis(0.9)

        def girth(u):
            return 44 * s * max(0.0, sin(pi * u**0.7)) ** 0.58 * (1 - 0.79 * u * u)

        light(spine(0.45), 190 * s, GOLD, 0.46 * f)
        for i in range(5):

            def wake(v):
                return (
                    spine(0.94)
                    + caudal * (207 * s * v)
                    - 1j
                    * caudal
                    * s
                    * (13 + 37 * v)
                    * sin(5 * v + 0.92 * i + 7 * t)
                    * v
                )

            ribbon(wake, 25 + 16 * R(i), GOLD if i % 2 else ROSE, 0.24 * f, i * 0.4)

        # Pleated caudal, dorsal and paired veil fins. Their root turns with the spine.
        def fin(at, side, l, w, off):
            root = spine(at)
            d = caudal if at > 0.8 else axis(at)
            for i in range(14):
                data = []
                for j in range(32):
                    u = j / 31
                    for v in (i / 14, (i + 1) / 14):
                        bend = sin(6 * u - 9 * t + off + v) * u * u
                        p = root + d * complex(
                            l * s * u * (1 - 0.51 * v + 0.07 * sin(9 * v + off)),
                            side
                            * s
                            * (
                                w * (v - 0.44) * sin(pi * u * 0.93)
                                + u * w * 0.79
                                + 19 * bend
                            ),
                        )
                        data.append(
                            (
                                p.real,
                                p.imag,
                                u,
                                v,
                                1.2,
                                0.32 + 0.58 * v,
                                0.12 + 0.31 * v,
                                f * (1 - u**3) * 0.70,
                            )
                        )
                draw(8, "dot", data)

        for k in (-1, 1):
            fin(0.89, k, 152, 71, k)
            fin(0.29, k, 98, 79, k * 2)
        fin(0.39, 1, 119, 31, 3.2)
        # Visible hemisphere. Ventral rim, vermilion saddle, gold dorsal scale rows.
        for i in range(32):
            data = []
            for j in range(56):
                u = j / 55
                d = axis(u)
                for v in (i / 32, (i + 1) / 32):
                    a = (v - 0.5) * pi
                    p = spine(u) + 1j * d * girth(u) * sin(a)
                    n = cos(a)
                    sh = 0.14 + 0.68 * n + 0.27 * sin(a)
                    spot = S(
                        (sin(u * 20 + v * 5 + sin(19 * v)) + cos(u * 9 - 7 * v) - 0.12)
                        * 3
                    )
                    rim = abs(sin(a)) ** 9
                    data.append(
                        (
                            p.real,
                            p.imag,
                            u,
                            v,
                            1.07 * sh + 0.53 * rim,
                            (0.90 - 0.58 * spot) * sh + 0.57 * rim,
                            (0.68 - 0.54 * spot) * sh + 0.36 * rim,
                            f,
                        )
                    )
            draw(7, "dot", data)
        for side in (-1, 1):
            eye = spine(0.116) + axis(0.116) * 1j * side * girth(0.116) * 0.70
            light(eye, 18 * s, GOLD, 0.83 * f)
            sprite("eye", eye, 12 * s, 10 * s, arg(z), f, WHITE, 0)

            ribbon(
                lambda v: tip
                - z * s * (78 * v - 28 * sin(v * pi))
                + 1j * z * side * s * (39 * sin(v * 2.36) + 13 * v * sin(9 * t)),
                3,
                WHITE,
                f,
            )
        flecks(
            [
                (
                    spine(R(i)) + (R(i + 5) - 0.5) * 145j,
                    vec(i + t * 3, 11),
                    4,
                    GOLD,
                    f * R(i + 11),
                )
                for i in range(98)
            ]
        )
    hit(Q, t - 2.33, GOLD, 1.24, 2)
    surface(B, (t - 2.33) / 1.18, 193, GOLD, 0.9, 4)
    u = t - 2.33
    if 0 < u < 1.36:
        for i in range(17):
            v = sat(u / (0.64 + 0.72 * R(i + 51)))
            p = Q + vec(i * 2.4, 206 * sqrt(v) * R(i + 30)) - v * 99j
            sprite("leaf", p, 66, 39, i + u * 7, (1 - v) ** 1.2, GOLD)


def gather(t):
    a = gate(t, 0.11, 0.77, 1.60, 1.92)
    center = O + complex(42, -28 - 12 * sin(2 * t))
    if a:
        for i in range(5):

            def path(u):
                r = (185 + 18 * cos(i)) * (1 - u) ** 1.3 + 15
                z = vec(i * tau / 5 + u * 3.97 + t * 2.4, r)
                return center + complex(z.real, z.imag * 0.65) + u * 11j

            ribbon(
                path,
                24 + 19 * sin(pi * sat(t / 1.6)),
                LIME if i % 2 else TEAL,
                a * 0.65,
                i,
            )
            v = (t * 0.94 + 0.23 * i) % 1
            sprite("leaf", path(v), 63, 44, arg(path(v + 0.01) - path(v)), a, LIME)
        sprite("wave", center, 219, 177, -2 * t, a * 0.38, LIME)
        light(center, 123, LIME, a * 0.61)
        sprite("pearl", center, 137, 137, t, a, TEAL)
    charge(center, t, 1.6, LIME, 176)
    flow(O + 42 - 25j, Q, t - 1.58, 0.62, 99, LIME, 1.21)
    hit(Q, t - 2.2, LIME, 1.14)
    u = t - 2.2
    if 0 < u < 1.43:
        for i in range(14):
            p = Q + vec(i * 2.4, 126 * sqrt(u) * R(i)) - 56j * u
            sprite(
                "breath", p, 86, 46, 2.4 * i + u, sat(1 - u * 0.77) ** 2 * 0.57, TEAL
            )


def impact(t):
    charge(O, t, 0.84, ROSE)
    flow(O, Q, t - 0.84, 0.55, 42, GOLD)
    u = t - 1.39
    if 0 < u < 2.2:
        v = sat(u / 2.2)
        for i in range(5):
            sprite(
                "split",
                B + vec(i * 2.4, 43),
                232 + 38 * i,
                159,
                i * 1.3,
                0.88 * gate(u, 0, 0.11, 0.21, 1.89),
                ROSE,
                flat=0.52,
            )
        for i in range(32):
            w = sat(u / (0.42 + 1.14 * R(i + 15)))
            z = vec(i * 2.4, (29 + 240 * R(i + 36)) * w**0.63)
            p = B + complex(z.real, z.imag * 0.52)
            h = (44 + 121 * R(i + 11)) * 4 * w * (1 - w)
            k = 1 - w**3
            sprite(
                "cloud",
                p - 1j * w * 31,
                104,
                75,
                i + 0.23 * w,
                k * 0.26,
                (1.02, 0.74, 0.51),
            )
            sprite("chips", p - h * 1j, 82, 71, i + 5 * w, k, GOLD)
            if w < 1:
                q = p - h * 1j
                size = (4 + 14 * R(i + 62)) * k**0.33
                az = 3 * w + 8 * i
                verts = []
                for j in range(5):
                    for corner in (-1, j, j + 1):
                        dz = (
                            0
                            if corner == -1
                            else vec(
                                az + tau * corner / 5,
                                size * (0.45 + 0.46 * R(i + corner % 5)),
                            )
                        )
                        color = (
                            (0.97, 0.57, 0.25)
                            if j == 1
                            else (0.42, 0.23, 0.16)
                            if j == 2
                            else (0.15, 0.09, 0.09)
                        )
                        verts.append(
                            (
                                q.real + dz.real,
                                q.imag + dz.imag * 0.8,
                                0,
                                0,
                                *color,
                                sat(k * 3),
                            )
                        )
                draw(0, "dot", verts, gl.TRIANGLES)
        light(B, 288, ROSE, 0.78 * exp(-3 * u), 0.52)
        sprite("fire", B - 100j * v, 246, 171, -0.18, exp(-3 * u), GOLD)
    surface(B, u / 1.21, 274, GOLD, 0.98, 2)
    surface(B, (u - 0.1) / 1.43, 222, ROSE, 0.65, 5)
    hit(Q, u, GOLD, 1.71, 3)
    if 0 < u < 0.9:
        for i in range(14):
            d = vec(i * 2.4, 115 + 119 * R(i + 19))
            d = complex(d.real, d.imag * 0.67)
            z = sat(u / (0.45 + 0.44 * R(i)))
            ribbon(
                lambda v: B
                + d * (z**0.39) * (0.46 + 0.54 * v)
                - 1j * (36 + 71 * R(i + 38)) * v * (1 - z),
                15 + 34 * R(i),
                GOLD,
                0.89 * (1 - z) ** 2,
                i,
                12,
            )
    hit(B, u, ROSE, 0.8, 1)


PASSES = [cut, spirit, rain, giant, array, koi, gather, impact]


def frame(m, t):
    scene.use()
    scene.clear()
    prog["clock"] = t
    sprite("bg", 640 + 360j, W, H, mode=0)
    # R16 registration as in r16_motion.gd; reflected column for positive facing.
    n = CAST[m]
    total = {4: 38, 5: 40, 8: 72, 15: 105}[n]
    release = [0.81, 1.1, 0.76, 1.63, 1.34, 1.06, 1.58, 0.84][m]
    span = release * 1.84 if n != 8 else release * 1.5
    idx = min(total - 1, int(t * total / span))
    key = (n, idx) if t < span else (1, int((t - span) * 30) % 90)
    p = A + complex(19 if n == 8 else 0, 0)

    for foot in [A, B]:
        sprite("mist", foot, 184, 59, 0, 0.68, (0.04, 0.05, 0.07), 0)
    sprite(key, p, 264, 211.2, 0, 1, (1.16, 1.12, 1.14), 0, (0.5, 160 / 192))
    if m == 4:
        array(t, True)
    # Directional pool of reflected light; only near the material's active anchor.
    pool = [GOLD, TEAL, ICE, VIOLET, GOLD, GOLD, LIME, ROSE][m]
    light(A + 32, 117, pool, 0.16 * gate(t, 0.13, 0.6, release, release + 0.34), 0.45)
    light(
        B,
        212,
        pool,
        0.20 * gate(t, HIT[m] - 0.29, HIT[m], HIT[m] + 0.13, HIT[m] + 0.58),
        0.45,
    )
    dt = t - HIT[m]
    if m == 2 and 0 < dt < 1.77:
        dt = dt % 0.456
    knock = sin(pi * sat(dt / 0.4)) * [15, 24, 8, 13, 7, 18, 19, 36][m]
    wolf = ("hit", int(dt > 0.15)) if 0 <= dt < 0.36 else ("idle", int(t * 6) % 4)
    wp = B + knock
    light(wp, 118, (0.20, 0.19, 0.31), 0.53, 0.56)
    w, h = tex[wolf].size
    flash = 1 + 0.72 * exp(-dt * 13) if dt >= 0 else 1
    sprite(
        wolf,
        wp,
        162,
        h * 162 / w,
        knock * 0.003,
        1,
        (flash, flash, flash),
        0,
        (0.5, 0.98),
    )
    PASSES[m](t)
    sprite(m, 38 + 29j, 430, 96, 0, 1, WHITE, 0, (0, 0))
    hdr.build_mipmaps(max_level=5)
    hdr.use(0)
    screen.use()
    finish["fade"] = gate(t, -0.01, 0.15, DURATION[m] - 0.24, DURATION[m])
    quad.render(vertices=3)
    return screen.read(components=3, alignment=1)


def audio(m, N):
    onset = HIT[m]
    events = [
        (0.07, "charge", 0.8),
        (onset - 0.51, "flight", 0.53),
        (onset, "impact", 0.65),
    ]
    if m == 2:
        events += [(onset + 0.456 * i - 0.36, "group", 0.44) for i in (1, 2, 3)] + [
            (onset + 0.456 * i, "impact", 0.42) for i in (1, 2, 3)
        ]
    if m in (3, 4, 5, 7):
        events.append((onset, "fracture", 0.83))
    if m in (1, 4, 5, 6):
        events.append((0.74, "sigil", 0.81))
    cues = [
        dict(
            kind=k,
            id="F15" if m == 2 else "F07" if m == 7 else "HF",
            start=a,
            life=l,
            a=dict(x=10 if a < onset else 18),
            b=dict(x=18),
        )
        for a, k, l in events
    ]
    return mix(dict(frames=[0, N], setup=("HF01", m), cues=cues))


def export(out, proof):
    out.mkdir(parents=True, exist_ok=True)
    prepare()
    engrave()
    if proof:
        for i, ts in enumerate(
            [
                [0.67, 1.18, 1.42, 1.54],
                [0.69, 1.29, 1.76, 2.08],
                [1.11, 1.43, 1.99, 2.64],
                [1.21, 1.97, 2.15, 2.48],
                [0.88, 1.63, 1.93, 2.27],
                [0.93, 1.62, 2.09, 2.45],
                [0.6, 1.31, 1.94, 2.26],
                [1.16, 1.46, 1.68, 2.06],
            ]
        ):
            for j, t in enumerate(ts):
                Image.frombytes("RGB", (W, H), frame(i, t)).save(
                    out / f"{i + 1}{j}.png"
                )
        return
    meta = [";FFMETADATA1"]
    total = 0
    with wave.open(str(out / "foley.wav"), "wb") as wf:
        wf.setparams((2, 2, 48000, 0, "NONE", "NONE"))
        for i, d in enumerate(DURATION):
            count = round(d * 60)
            meta += [
                "[CHAPTER]",
                "TIMEBASE=1/60",
                f"START={total}",
                f"END={total + count}",
                f"title=M0{i + 1} · {TITLES[i]}",
            ]
            total += count
            wf.writeframes(audio(i, count))
    (out / "chapters.txt").write_text("\n".join(meta) + "\n")
    cmd = [
        "ffmpeg",
        "-v",
        "error",
        "-y",
        "-f",
        "rawvideo",
        "-pixel_format",
        "rgb24",
        "-video_size",
        "1280x720",
        "-framerate",
        "60",
        "-i",
        "-",
        "-i",
        str(out / "foley.wav"),
        "-i",
        str(out / "chapters.txt"),
        "-map",
        "0:v",
        "-map",
        "1:a",
        "-map_chapters",
        "2",
        "-c:v",
        "libx264",
        "-threads",
        "3",
        "-preset",
        "veryfast",
        "-crf",
        "15",
        "-pix_fmt",
        "yuv420p",
        "-c:a",
        "aac",
        "-b:a",
        "192k",
        "-movflags",
        "+faststart",
        str(out / "HF01.mp4"),
    ]
    with subprocess.Popen(cmd, stdin=subprocess.PIPE) as enc:
        for i, d in enumerate(DURATION):
            for n in range(round(d * 60)):
                enc.stdin.write(frame(i, n / 60))
            print("M0" + str(i + 1), flush=True)
    if enc.returncode:
        raise RuntimeError("ffmpeg failed")


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("out", type=Path)
    p.add_argument("--proof", action="store_true")
    a = p.parse_args()
    export(a.out, a.proof)
