"""F15 winged jade jian. Reuse the SingleSword mesh baker with new geometry."""

from pathlib import Path
from importlib.util import spec_from_file_location, module_from_spec
from functools import lru_cache
import numpy as np
from PIL import Image

SOURCE = (
    Path(__file__).resolve().parents[5]
    / "source_art/vfx/sword_postreset_batch10/f10_single_sword_method/bake_mesh.py"
)


@lru_cache
def wings():
    spec = spec_from_file_location("single_sword", SOURCE)
    m = module_from_spec(spec)
    spec.loader.exec_module(m)
    m.V, m.F, m.M = [], [], []
    m.RINGS = [
        (153, 9, 6),
        (191, 24, 13),
        (230, 18, 10),
        (338, 15, 9),
        (424, 10, 5),
        (486, 0.1, 0.1),
    ]
    m.rings(m.RINGS, m.profile[::-1], "spirit_blade")
    m.rings(
        [(28, 0.1, 0.1), (48, 13, 9), (65, 7, 7), (137, 9, 7), (162, 14, 11)],
        m.circ,
        "jade_grip",
    )
    for x in [47, 68, 113, 133]:
        m.rings([(x - 4, 8, 8), (x, 12, 11), (x + 4, 8, 8)], m.circ, "bronze_seal")
    for sign in (-1, 1):
        for j in (0, 1):
            pts = [
                (x, sign * y, z)
                for x, y, z in [
                    (165, 0, 0),
                    (152, 18, 0),
                    (138, 34, 3),
                    (111 + j * 33, 46, 6),
                    (77 + j * 70, 55 + j * 16, 9),
                ]
            ]
            m.tube(
                pts,
                [(15, 12), (13, 9), (9, 6), (5, 4), (0.2, 0.2)],
                "jade_guard" if j == 0 else "bronze_seal",
            )
        m.tube(
            [(197, 0, sign * 12), (159, 0, sign * 16), (126, 0, sign * 11)],
            [(0.2, 0.2), (14, 8), (0.2, 0.2)],
            "spirit_gem",
        )
    m.V, m.F = np.asarray(m.V, float), np.asarray(m.F, int)
    sheet = Image.new("RGBA", (512 * 4, 192 * 2))
    for i, a in enumerate(range(0, 64, 8)):
        sheet.paste(m.render(a, 2), (512 * (i % 4), 192 * (i // 4)))
    return sheet


def current():
    # Folded sheets of water. UV runs from the evaporating tail to the hilt.
    y, x = np.mgrid[-1:1:128j, 0:1:768j]
    mass = np.zeros_like(x)
    for i in range(14):
        a = i * 2.39996
        v = (
            y / (1.12 - 0.94 * x)
            - 0.52 * np.sin(a + 3 * x + 0.35 * np.sin(x * 13 + a))
            - 0.055 * np.sin(x * 24 + 4 * a)
            - 0.022 * np.sin(x * 69 + a)
        )
        mass += (
            np.exp(-((v / (0.018 + 0.016 * (i % 5))) ** 2))
            * (0.54 + 0.46 * np.cos(16 * x + a + 0.66 * np.sin(x * 40 + a))) ** 2
        )
    v = 1 - np.exp(-mass * 1.55 - 0.25 * np.exp(-((y / 0.33) ** 2)))
    alpha = (
        v
        * np.minimum(1, 5 * x) ** 2
        * np.minimum(1, (1 - x) * 18)
        * np.minimum(1, 8 * (1 - abs(y)))
    )
    return Image.fromarray(
        np.uint8(
            np.dstack([0.16 + 0.84 * v**1.6, 0.37 + 0.63 * v, 0.87 + 0.13 * v, alpha])
            * 255
        )
    )
