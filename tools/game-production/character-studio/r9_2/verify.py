"""Regression assertions for the rejected R8 diagnostic, never production acceptance."""
import csv
import json
from pathlib import Path

def data(stem):
    return json.loads(Path(stem + ".json").read_text())

src = data("source")
assert src["version"] == 7400 and src["models"] == {"Mesh": 324}
assert not any(src["markers"].values())
assert src["curves"] == 144 and src["all_keys_zero"]
assert src["gltf"] == dict(meshes=324, skins=0, joints=0, weights=0, samplers=27, zero=True)
mesh = data("compare")["meshes"]["DrawCall_0979"]
assert max(mesh["max_fit_to_raw_mm"], mesh["max_raw_to_fit_mm"]) < 0.001
with open("joints.csv", encoding="utf-8-sig") as f:
    rows = {row["bone"]: row for row in csv.DictReader(f)}
assert len(rows) == 50
for side, other, cap, arm in [("R","L",148,233), ("L","R",120,205)]:
    s = data("shoulder")[side]
    assert s["cap_still"] == s["cap_count"] == cap
    assert s["arm_moving"] == s["arm_count"] == arm
    assert s["max_opp_mm"] < 0.1
    assert data("sections")["upper_arm." + side]["crossings"] == 0
    for joint in ["upper_arm","forearm","hand","thigh","shin","foot","toe"]:
        row = rows[joint + "." + side]
        assert int(row[other + "_arm"]) == int(row[other + "_leg"]) == 0
assert len(data("cloth")) == 80
assert max(data("cloth"), key=lambda x:x["max_mm"])["frame"] == 80
assert 364 < data("cloth")[-1]["max_mm"] < 365
print("Reproduced the shoulder failure and archived cloth dependence.")
