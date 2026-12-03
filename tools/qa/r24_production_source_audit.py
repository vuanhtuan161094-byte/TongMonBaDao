"""R24 source-candidate audit; derived from historical SX-GATE-01.
Read-only static inspection, not proof of earned acquisition or gameplay.
No legacy balance thresholds; no changes to source, resources, or saves.
"""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

def braced(text: str, begin: int) -> str:
    """Return a full {...} block; ignore braces inside strings and comments."""
    pos = text.find("{", begin)
    if pos < 0:
        raise ValueError("opening brace not found")
    start = pos
    depth, quoted, escaped, comment = 0, False, False, False
    for i in range(pos, len(text)):
        c = text[i]
        if comment:
            if c == "\n":
                comment = False
            continue
        if quoted:
            if escaped:
                escaped = False
            elif c == "\\":
                escaped = True
            elif c == '"':
                quoted = False
            continue
        if c == '#':
            comment = True
        elif c == '"':
            quoted = True
        elif c == '{':
            depth += 1
        elif c == '}':
            depth -= 1
            if depth == 0:
                return text[start:i + 1]
    raise ValueError("unterminated dictionary")


def uncomment(text: str) -> str:
    """Ignore GDScript # comments without deleting # inside quoted strings."""
    output: list[str] = []
    for line in text.splitlines():
        quoted, escaped = False, False
        for i, char in enumerate(line):
            if quoted:
                if escaped:
                    escaped = False
                elif char == "\\":
                    escaped = True
                elif char == '"':
                    quoted = False
            elif char == '"':
                quoted = True
            elif char == '#':
                line = line[:i]
                break
        output.append(line)
    return "\n".join(output)


def const_map(text: str, name: str) -> str:
    found = re.search(r"(?m)^const\s+" + re.escape(name) + r"\s*:=\s*\{", text)
    if not found:
        raise ValueError("missing const dictionary " + name)
    return braced(text, found.start())



def top_keys(block):
    # The registry uses four-space indentation for top-level resource entries.
    return set(re.findall(r'(?m)^    "([^"]+)"\s*:\s*\{', uncomment(block)))


def const_array(text, name):
    match = re.search(r"(?m)^const\s+" + re.escape(name) + r"\s*:=\s*\[([^]]*)\]", uncomment(text))
    return sorted(set(int(n) for n in re.findall(r"\b\d+\b", match.group(1)))) if match else []


def audit(root):
    root = Path(root)
    sim = root / "godot/src/simulation"
    building = (sim / "building/building_system.gd").read_text(encoding="utf-8-sig")
    resources = (sim / "resource/resource_registry.gd").read_text(encoding="utf-8-sig")
    crop = (sim / "building/spirit_crop_registry.gd").read_text(encoding="utf-8-sig")
    alchemy = (sim / "building/alchemy_recipe_registry.gd").read_text(encoding="utf-8-sig")
    medicine = (sim / "building/medicine_catalogue_v2.gd").read_text(encoding="utf-8-sig")
    known = top_keys(const_map(resources, "DEFINITIONS"))
    if not known:
        raise ValueError("literal resource registry yielded no entries")
    sources = {}
    def mark(item, route):
        sources.setdefault(item, set()).add(route)
    for name, route in (("MINE_ORE_OPTIONS", "mine option"), ("FOREST_MATERIAL_OPTIONS", "forest option")):
        block = uncomment(const_map(building, name))
        for item in top_keys(block):
            mark(item, route)
    for text, table, route in ((crop, "DEFINITIONS", "crop"), (crop, "R24_ADVANCED_CROPS", "R24 crop"),
                               (alchemy, "DEFINITIONS", "alchemy recipe")):
        block = uncomment(const_map(text, table))
        for item in re.findall(r'"output_resource_id"\s*:\s*"([^"]+)"', block):
            mark(item, route)
    for name in ("AUTHORED_RECIPE_REALMS", "AUTHORED_BODY_REALMS", "AUTHORED_BREAK_REALMS"):
        if not const_array(medicine, name):
            raise ValueError("missing or empty medicine realm list: " + name)
    authored = {family: const_array(medicine, name) for family, name in (
        ("heal", "AUTHORED_RECIPE_REALMS"), ("tuvi", "AUTHORED_RECIPE_REALMS"),
        ("body", "AUTHORED_BODY_REALMS"), ("break", "AUTHORED_BREAK_REALMS"))}
    return {
        "status": "STATIC_CANDIDATES_ONLY",
        "literal_resource_count": len(known),
        "candidate_sources": {k: sorted(v) for k, v in sorted(sources.items())},
        "candidates_not_in_literal_registry": sorted(set(sources) - known),
        "medicine_authored_realms": authored,
        "medicine_missing_realm_metadata": {
            family: sorted(set(range(1, 30 if family == "break" else 31)) - set(realms))
            for family, realms in authored.items()
        },
        "limitations": ["Dynamic registry and recipe consumers not evaluated",
                        "No proof of prerequisites, actual payout, ownership, throughput or craftability",
                        "No legacy numerical thresholds or resource grant"]
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path.cwd())
    args = parser.parse_args()
    try:
        print(json.dumps(audit(args.root), indent=2, ensure_ascii=False))
        return 0
    except (OSError, ValueError, TypeError) as error:
        print(json.dumps({"status": "AUDIT_ERROR", "error": str(error)}, ensure_ascii=False))
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
