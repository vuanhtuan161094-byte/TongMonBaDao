#!/usr/bin/env python3
"""Build compact direction/time contact sheets from actual Three.js PNG output."""
from pathlib import Path
from PIL import Image, ImageEnhance
import argparse

parser = argparse.ArgumentParser()
parser.add_argument("--root", required=True, help="Creature output directory")
args = parser.parse_args()
root = Path(args.root)
directions = [0, 45, 90, 135, 180, 225, 270, 315]
frames = [0, 12, 24, 36, 48, 60, 71]
tile = 176

for channel, background, name in [
    ("rgba", (8, 13, 24, 255), "rgba_direction_contact_sheet.png"),
    ("emission", (0, 0, 0, 255), "emission_direction_contact_sheet.png"),
]:
    sheet = Image.new("RGBA", (len(directions) * tile, len(frames) * tile), background)
    for row, frame in enumerate(frames):
        for col, direction in enumerate(directions):
            path = root / channel / ("d%03d" % direction) / ("%03d.png" % frame)
            if not path.is_file():
                raise SystemExit("Missing frame: " + str(path))
            image = Image.open(path).convert("RGBA")
            if channel == "emission":
                # Display-only exposure lift for review; raw emission PNGs remain untouched.
                image = ImageEnhance.Brightness(image.convert("RGB")).enhance(1.8).convert("RGBA")
            image.thumbnail((tile, tile), Image.Resampling.LANCZOS)
            cell = Image.new("RGBA", (tile, tile), background)
            cell.alpha_composite(image, ((tile - image.width) // 2, (tile - image.height) // 2))
            sheet.alpha_composite(cell, (col * tile, row * tile))
    sheet.convert("RGB").save(root / name, quality=94)

print("CONTACT_SHEETS_PASS")
