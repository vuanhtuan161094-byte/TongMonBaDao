"""F15 offline material bake. Authored cross-sections, optical depth and flow."""

import base64
import io
import json
import numpy as np
from PIL import Image
from scipy.ndimage import map_coordinates


def sat(x):
    return np.clip(x, 0, 1)


def rgba(rgb, opacity):
    return Image.fromarray(np.uint8(255 * sat(np.dstack((rgb, opacity)))))


def ramp(v, *colors):
    return (
        np.stack(
            [
                np.interp(v, np.linspace(0, 1, len(channel)), channel)
                for channel in zip(*colors)
            ],
            -1,
        )
        / 255
    )


def sword():
    y, x = np.mgrid[0:768, 0:256]
    x = (x - 127.5) / 0.77
    r = abs(x)
    width = np.interp(
        y,
        [0, 31, 52, 120, 131, 164, 211, 255, 316, 648, 705, 765],
        [0, 15, 7, 8, 16, 15, 36, 27, 24, 17, 15, 0],
    )
    b = r / (width + 0.001)
    # Five planes with a dark hollow, an offset reflection and a fine edge.
    n = np.interp(
        b,
        [0, 0.12, 0.26, 0.45, 0.69, 0.72, 0.96, 1],
        [0.94, 0.63, 0.12, 0.18, 0.62, 0.99, 0.4, 1],
    )
    light = (
        0.17 * np.sin(y * 0.029 + x * 0.055)
        + 0.11 * np.sin(0.067 * y - 0.083 * x)
        + 0.17 * np.sign(x)
    )
    ice = ramp(
        n + light,
        (9, 19, 61),
        (19, 71, 118),
        (52, 150, 175),
        (175, 245, 255),
        (255, 255, 255),
    )
    gold = ramp(
        0.52
        + 0.28 * np.cos(0.22 * r + 0.035 * y)
        + 0.19 * np.sin(0.15 * y)
        + 0.14 * np.sin(0.52 * x),
        (46, 21, 40),
        (150, 77, 33),
        (236, 168, 79),
        (255, 253, 187),
    )
    gild = (
        (y < 162)
        | ((abs(b - 0.68) < 0.045) & (y < 565))
        | ((abs(b - 0.37 - 0.18 * np.sin(y * 0.078)) < 0.045) & (y < 339))
    )
    body = r < width
    for j in range(3):
        t = (r - 9) / (125 - j * 24)
        mid = 184 + j * 13 + 14 * np.sin(t * 5) - t**3 * (68 - j * 38)
        wing = (t >= 0) & (t < 1) & (abs(y - mid) < (16 - j * 2) * (1 - t * t))
        body |= wing
        gild |= wing & (y - mid < 5)
    rgb = np.where(gild[..., None], gold, ice)
    gem = (r / 21) ** 1.3 + (abs(y - 186) / 34) ** 1.3
    rgb[gem < 1] = ramp(
        gem[gem < 1], (248, 255, 251), (62, 237, 246), (11, 48, 88), (255, 221, 133)
    )
    rgb[(r < 2) & (y > 219) & (y < 707)] = [0.88, 1, 1]
    return rgba(rgb, body.astype(float))


def field(mist):
    rng = np.random.default_rng(155 if mist else 187)
    lattice = rng.normal(size=(173, 173))
    y, x = np.mgrid[-1:1:192j, -1:1:320j]
    if not mist:
        x = (x + 1) / 2

    def fbm(a, b):
        return sum(
            0.58**i
            * map_coordinates(
                lattice, [b * 2**i + 47, a * 2**i + 32], order=1, mode="grid-wrap"
            )
            for i in range(6)
        )

    mass = 0
    for j in range(7):
        z = (j - 3) * 0.27
        if mist:
            f = fbm(x * 3 + z, y * 3 - z)
            g = fbm(4 * x + 0.51 * f, 4 * y + 0.38 * f + z)
            mass += sat(0.93 - x * x - y * y - z * z + 0.26 * g + 0.16 * f) * sat(
                3 * (1 - x * x - y * y)
            )
        else:
            a = 1 - x
            q = y / (0.024 + 0.49 * a) + 0.12 * fbm(5 * x, y * 2 + z)
            g = fbm(4 * x + z, 4 * q + z)
            mass += sat(0.97 - q * q - z * z + 0.38 * g) * x**1.8
    if mist:
        v = 1 - np.exp(-mass * 0.46)
        return rgba(ramp(v, (41, 74, 137), (114, 169, 202), (213, 247, 255)), v)
    v = 1 - np.exp(-mass * 0.73)
    return rgba(
        ramp(v, (77, 76, 195), (66, 171, 240), (157, 249, 253), (255, 255, 255)),
        v * sat((1 - x) * 85),
    )


def maps():
    from river import wings, current
    import os
    atlas = os.getenv("F15_ROLL_ATLAS")
    steel = Image.open(atlas).convert("RGBA") if atlas else wings()
    if steel.size != (2048, 384):
        raise ValueError("Expected 4x2 fixed-tip atlas")
    from PIL import ImageDraw
    chip = Image.new("RGBA", (64, 64))
    pen = ImageDraw.Draw(chip)
    pen.polygon([(4,39),(22,10),(48,15),(60,29),(33,57),(14,51)], "#202835")
    pen.polygon([(4,39),(22,10),(48,15),(31,34)], "#9ba9ae")
    pen.polygon([(31,34),(48,15),(60,29),(33,57)], "#52545a")
    pen.line([(4,39),(22,10),(48,15)], "#dafbff", 4)
    return dict(steel=steel, chip=chip, current=current(), cloud=field(True), stream=field(False))


def encoded():
    result = {}
    for key, im in maps().items():
        buf = io.BytesIO()
        im.save(buf, "PNG")
        result[key] = (
            "data:image/png;base64," + base64.b64encode(buf.getvalue()).decode()
        )
    return json.dumps(result)


if __name__ == "__main__":
    from pathlib import Path
    import sys

    for k, v in maps().items():
        v.save(Path(sys.argv[1]) / (k + ".png"))
