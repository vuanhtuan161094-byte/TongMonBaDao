"""Local-space art for the five TEC01 families, baked with HF01 and its original EGL material.
Run python -B pigment.py with the HF01 dependencies and the sibling hf01 folder on PYTHONPATH.
No scene, captions, caster, target, damage or contact times are baked into the art.
"""

from math import cos, exp, pi, sin, sqrt, tau

import masters as h
import numpy as np
from masters import (
    GOLD,
    ICE,
    ROSE,
    TEAL,
    VIOLET,
    WHITE,
    R,
    S,
    blade,
    flecks,
    gate,
    light,
    ribbon,
    sprite,
    vec,
)
from PIL import Image

DIR = h.ROOT / "godot/labs/combat_lab/sword_q4/art"
C = 640 + 360j


def wings(u):
    # Primary quills unfold from two shoulders; coverts catch up at a different rate.
    for sign in (-1, 1):
        root = C + sign * 18 - 7j
        for k in range(11):
            v = k / 10
            t = u - 0.10 * v
            a = gate(t, 0, 0.22, 0.78, 0.90)
            open_ = S(t * 3.1)
            angle = sign * (
                -1.48 + 0.18 * open_ + v * 1.71 * open_ + 0.11 * sin(10 * t + 2 * v)
            )
            d = vec(angle) * sign

            def plume(w):
                return (
                    root
                    + sign * 55 * (1 - v)
                    - 42j * open_
                    + d * w * (158 - 71 * v) * (0.36 + 0.64 * open_)
                    - 1j * 42 * sin(w * pi) * sign**2
                )

            ribbon(plume, 22 + 12 * v, ROSE, 0.65 * a, k * 0.27)
            tip = plume(1)
            sprite(
                "fire",
                (tip + plume(0)) * 0.5,
                167 - 56 * v,
                41,
                angle + 0.34,
                a * 0.89,
                GOLD,
            )
            ribbon(lambda w: plume(w) - 4j, 6, GOLD, 0.91 * a, k * 0.2)
        sprite(
            "leaf",
            root + sign * 46 - 26j,
            125 * sign,
            101,
            -sign * u,
            0.79 * gate(u, 0.01, 0.32, 0.64, 0.97),
            GOLD,
        )
    light(C, 94, ROSE, 0.38 * sin(u * pi))
    flecks(
        [
            (
                C + complex((R(i) - 0.5) * 350, -178 * ((u + R(i + 54)) % 1)),
                vec(-1.1, 13 * R(i)),
                2,
                GOLD,
                sin(pi * u) * R(i),
            )
            for i in range(110)
        ]
    )


def feather(u):
    # The event endpoints define the fan. The quill is painted along +X.
    a = gate(u, 0, 0.13, 0.52, 1)
    w = 1 - (1 - u) ** 4

    def arc(v):
        return C - 152 + 304 * w * v - 46j * sin(pi * v) * (1 - u)

    ribbon(arc, 68, ROSE, a * 1.2, u)
    ribbon(lambda v: arc(v) + 10j * sin(v * 9), 18, GOLD, a, u + 0.6)
    for k in range(11):
        p = arc(0.18 + k * 0.069)
        sprite("leaf", p, 87, 49, -0.61 + u * 0.87, a * (0.53 + 0.38 * k / 10), GOLD)
    sprite("fire", arc(0.76), 143, 74, 0.39, a, WHITE)
    flecks(
        [
            (
                arc(R(i)) + 1j * (R(i + 98) - 0.5) * 163 * u,
                vec(0.2, 25 * R(i)),
                3,
                GOLD,
                a,
            )
            for i in range(45)
        ]
    )


def returning(u):
    # Five rippling spectral filaments around ONE solid jian; loops at 1/2 s.
    a = tau * u
    for i in range(5):

        def thread(v):
            return (
                C
                + 146
                - 336 * v
                + 1j * v * (22 * sin(6 * v + i * 1.25 + a) + (i - 2) * 16)
            )

        ribbon(thread, 30 - 2 * i, ICE if i % 2 else TEAL, 0.58, i * 0.3)
        sprite("wave", thread(0.61), 142, 51, 0.09, 0.32, ICE)
    light(C + 74, 127, TEAL, 0.23, 0.42)
    blade(C + 161, 0, 169, 1, ICE, 0.32, 1.25)
    flecks(
        [
            (
                C + 141 - 296 * R(i) + 1j * (R(99 + i) - 0.5) * 86,
                vec(0, 24 * R(22 + i)),
                2,
                TEAL,
                0.7 * (0.5 + 0.5 * cos(i + a)),
            )
            for i in range(40)
        ]
    )


def orbit(u, inner):
    # Opposed blade trains, short trailing wakes leave space between neighbouring tips.
    col = GOLD if inner else VIOLET
    blade(C + 38, 0, 69 if inner else 84, 1, col, u, 1.42)
    light(C - 12, 38, col, 0.28)
    ribbon(
        lambda v: C + 20 - 85 * v + 1j * sin(v * 2.4) * v * (19 if inner else -22),
        16,
        col,
        0.89,
        u,
    )
    sprite("star", C - 14, 29, 29, u * pi, 0.27, col)


def rift(u):
    # Black calligraphic cut with a torn gilt lip. Independent of the contact burst.
    a = gate(u, 0, 0.057, 0.27, 0.97)

    def cut(v):
        return (
            C
            - 405
            + 810 * v
            + 1j * (sin(v * 9) * 7 + 4 * sin(v * 23 + 1) * sin(pi * v))
        )

    for i in range(17):
        t = (i + 0.5) / 17
        sprite(
            "breath",
            cut(t),
            105,
            (82 + 30 * R(i)) * sin(pi * t) ** 0.48,
            0.22 * cos(i),
            a * 0.79,
            (0.022, 0.012, 0.059),
            0,
        )
    for side in [-1, 1]:
        for i in range(4):
            ribbon(
                lambda v: cut(v)
                + 1j
                * side
                * (
                    5
                    + sin(pi * v) * (16 + 14 * i) * (1 - u)
                    + 7 * cos(i + u * 13 + v * 14)
                ),
                19 + 14 * i,
                [GOLD, ROSE, VIOLET, ROSE][i],
                a * [0.91, 0.58, 0.29, 0.14][i],
                i,
            )
    for i in range(13):
        t = (i + 0.5) / 13
        sprite(
            "split",
            cut(t),
            112,
            (95 + 41 * R(i)) * sin(pi * t) ** 0.65,
            i * 4,
            a * 0.57,
            GOLD,
        )
    ribbon(cut, 29, GOLD, a * 0.87 * exp(-u * 2.1), u)
    ribbon(cut, 8, WHITE, 1.45 * exp(-u * 3.5), u)
    for side in [-1, 1]:
        for i in range(8):
            v = (i + 0.5) / 8
            p = cut(v) + side * 1j * (11 + 107 * R(i + 38) * u**0.61) * sin(pi * v)
            sprite(
                "shard",
                p,
                27 + 23 * R(i + 47),
                12,
                side * (0.25 + u + R(i + 15)),
                a * (1 - u) * 0.81,
                GOLD,
            )
    flecks(
        [
            (
                cut(R(i)) + 1j * (R(i + 125) - 0.5) * 226 * sqrt(u),
                vec((R(i + 125) - 0.5) * 3, 20 * R(i)),
                2.8,
                GOLD,
                a * R(i + 8),
            )
            for i in range(148)
        ]
    )


def rosette(u):
    a = tau * u
    sprite("seal", C, 494, 494, 0, 0.61, GOLD, flat=0.52)
    sprite("dot", C, 527, 527, 0, 0.72, TEAL, 6, phase=0, flat=0.52)
    for i in range(6):
        p = vec(tau * i / 6 + a, 222)
        sprite(
            "leaf",
            C + complex(p.real, 0.52 * p.imag),
            50,
            21,
            a + tau * i / 6,
            0.84,
            GOLD,
        )


def pulse(u):
    a = gate(u, 0, 0.1, 0.33, 1)
    for k in (-1, 1):
        ribbon(
            lambda v: C
            - 119
            + 238 * v
            + 1j * k * 23 * sin(4 * v + u * 7) * sin(pi * v),
            24,
            TEAL if k > 0 else GOLD,
            0.82 * a,
            k,
        )
    sprite("spear", C, 249, 42, 0.09, a * 0.82, WHITE)


def burst(u):
    h.hit(C, u * 1.1, GOLD, 1.04, 4)
    for i in range(12):
        d = vec(i * 2.4, 110 + 57 * R(i))
        sprite("shard", C + d * sqrt(u), 65, 24, 2.4 * i + u * 4, (1 - u) ** 2, WHITE)


def fold(u):
    h.surface(C, u, 216, GOLD, 1.1, 4)
    for i in range(9):
        z = vec(tau * i / 9, 188 * (1 - u))
        p = C + complex(z.real, z.imag * 0.52) - 1j * 94 * sin(u * pi)
        sprite("leaf", p, 118, 62, i * tau / 9 - u * 2, (1 - u) * 0.9, TEAL)


def seed(u):
    h.charge(C, u, 0.84, VIOLET, 85)
    sprite("star", C, 113, 153, u * 2, 0.73 * sin(u * pi), WHITE)


def ember(u):
    # Ground fan scorches and lifts on one confirmed feather event.
    for i in range(13):
        q = C + vec(i * 2.4, (41 + 56 * R(i)) * sqrt(u))
        q = C + complex((q - C).real, (q - C).imag * 0.52) - u * 103j
        sprite("fire", q, 79, 45, -1.14 + i * 0.04, 0.56 * (1 - u) ** 2, GOLD)
    h.surface(C, u, 116, ROSE, 0.84, 3)


def spray(u):
    for i in range(9):
        q = C + vec(2.4 * i, 121 * sqrt(u))
        sprite("mist", q, 107, 57, u + i, 0.18 * (1 - u), ICE)
    h.hit(C, u, ICE, 0.75, 1)


# Atlas cells are premultiplied. Excess RGB is emission. Zero alpha RGB
# carries no light, so preserve a one-byte alpha floor on emissive pixels.
BANK = {
    "mantle": (wings, 512, 400, 6, 5),
    "quill": (feather, 400, 192, 5, 4),
    "cinder": (ember, 352, 312, 5, 5),
    "river": (returning, 448, 224, 5, 3),
    "sol": (lambda u: orbit(u, True), 160, 96, 4, 4),
    "luna": (lambda u: orbit(u, False), 160, 96, 4, 4),
    "rift": (rift, 992, 256, 4, 8),
    "seal": (rosette, 560, 320, 6, 4),
    "pulse": (pulse, 288, 128, 4, 4),
    "fold": (fold, 656, 368, 5, 6),
    "burst": (burst, 416, 416, 5, 5),
    "seed": (seed, 272, 272, 5, 4),
    "spray": (spray, 352, 352, 5, 4),
}


def bake():
    DIR.mkdir(parents=True, exist_ok=True)
    h.prepare()
    h.engrave()
    for name, (paint, w, height, cols, rows) in BANK.items():
        sheet = Image.new("RGBA", (w * cols, height * rows))
        for i in range(cols * rows):
            u = (i + 0.5) / (cols * rows)
            h.scene.use()
            h.scene.clear()
            h.prog["clock"] = u
            paint(u)
            pixels = h.scene.read(
                viewport=(640 - w // 2, 360 - height // 2, w, height),
                components=4,
                dtype="f4",
            )
            data = np.frombuffer(pixels, "f4").reshape(height, w, 4)
            rgb = data[:, :, :3].copy()
            from scipy.ndimage import gaussian_filter

            bright = np.maximum(rgb[::4, ::4] - 0.47, 0)
            glow = gaussian_filter(bright, (2.7, 2.7, 0))
            rgb += (
                np.array(
                    Image.fromarray(np.uint8(np.clip(glow * 103, 0, 255))).resize(
                        (w, height)
                    )
                )
                / 255.0
            )
            hot = np.maximum(rgb - 0.72, 0)
            rgb = np.minimum(rgb, 0.72) + 0.28 * hot / (hot + 0.28)
            border = np.minimum.outer(
                np.minimum(np.arange(height), np.arange(height)[::-1]),
                np.minimum(np.arange(w), np.arange(w)[::-1]),
            )
            mask = np.minimum(1, border / 10.0)
            a = np.maximum(data[:, :, 3], (rgb.max(axis=2) > 0.003) / 255.0)
            im = Image.fromarray(
                np.uint8(
                    np.clip(np.dstack([rgb, a]) * mask[:, :, None] * 255 + 0.5, 0, 255)
                )
            )
            sheet.paste(im, (i % cols * w, i // cols * height))
        sheet.save(DIR / (name + ".webp"), lossless=True, method=3, exact=True)
        print(name, flush=True)


if __name__ == "__main__":
    bake()
