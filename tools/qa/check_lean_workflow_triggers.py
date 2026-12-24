#!/usr/bin/env python3
"""Validate CI safety and canonical smoke; allow multiple scoped automatic workflows."""

from pathlib import Path
import re
import sys


ROOT = Path(__file__).resolve().parents[2]
WORKFLOWS = ROOT / ".github" / "workflows"
ALLOWED_EVENTS = {"push", "workflow_dispatch", "workflow_call"}


def workflow_events(path: Path) -> set[str]:
    lines = path.read_text(encoding="utf-8").splitlines()
    start = next((index for index, line in enumerate(lines) if re.match(r"^on\s*:", line)), None)
    if start is None:
        raise ValueError(f"{path.name}: missing top-level on: trigger block")

    header = lines[start].split(":", 1)[1].strip()
    if header.startswith("[") and header.endswith("]"):
        return {item.strip().strip("'\" ") for item in header[1:-1].split(",") if item.strip()}
    if header:
        return {header.strip("'\" ")}

    events: set[str] = set()
    for line in lines[start + 1 :]:
        if line and not line[0].isspace() and not line.lstrip().startswith("#"):
            break
        match = re.match(r"^  ([A-Za-z_][A-Za-z0-9_-]*)\s*:", line)
        if match:
            events.add(match.group(1))
    return events


def main() -> int:
    files = sorted(WORKFLOWS.glob("*.yml")) + sorted(WORKFLOWS.glob("*.yaml"))
    if not files:
        print("LEAN_CI FAIL: no workflow files found", file=sys.stderr)
        return 1

    event_map: dict[str, set[str]] = {}
    errors: list[str] = []
    for path in files:
        try:
            events = workflow_events(path)
        except ValueError as error:
            errors.append(str(error))
            continue
        event_map[path.name] = events
        unexpected = events - ALLOWED_EVENTS
        if unexpected:
            errors.append(f"{path.name}: unexpected automatic/event trigger(s): {', '.join(sorted(unexpected))}")
        if not events.intersection({"workflow_dispatch", "workflow_call"}):
            errors.append(f"{path.name}: deep/manual workflow must expose workflow_dispatch or workflow_call")

    push_workflows = sorted(name for name, events in event_map.items() if "push" in events)
    # Owner 2026-12-12 22:55 ICT: no project-wide automatic workflow count limit.
    # Canonical smoke remains mandatory; independent specialist CI may run concurrently.
    if "ci-smoke.yml" not in push_workflows:
        errors.append("ci-smoke.yml: canonical push smoke must remain enabled")

    smoke = WORKFLOWS / "ci-smoke.yml"
    smoke_text = smoke.read_text(encoding="utf-8") if smoke.exists() else ""
    if "integration/pve-p0-playable-ui-20261103" not in smoke_text:
        errors.append("ci-smoke.yml: push trigger must stay scoped to the deployment branch")
    if "cancel-in-progress: false" not in smoke_text:
        errors.append("ci-smoke.yml: running canonical Save smoke must not be canceled by another push")
    if "github.event_name == 'push' && !contains(github.event.head_commit.message, '[') && 'push' || github.run_id" not in smoke_text:
        errors.append("ci-smoke.yml: explicit tagged and manual acceptance runs must have isolated run groups; only routine untagged pushes coalesce")
    pages = WORKFLOWS / "wiki-player-pages.yml"
    pages_text = pages.read_text(encoding="utf-8") if pages.exists() else ""
    if "inputs.publish && 'pages-one-canonical-tongmonbadao' || format('pages-one-canonical-tongmonbadao-playtest-{0}', github.run_id)" not in pages_text or "cancel-in-progress: false" not in pages_text:
        errors.append("wiki-player-pages.yml: non-publishing playtests need exact-run groups; canonical public Pages release must remain serialized")
    manual_only = "if: ${{ github.event_name == 'workflow_dispatch' }}"
    if (
        "actions/cache@v4" not in smoke_text
        or "path: godot/.godot" not in smoke_text
        or "key: godot-import-${{ runner.os }}-4.8-" not in smoke_text
        or manual_only not in smoke_text
    ):
        errors.append("ci-smoke.yml: full import cache must stay Godot-version scoped and manual-only")
    if "4.8" not in smoke_text or "Strict project import and script scan" not in smoke_text:
        errors.append("ci-smoke.yml: pinned Godot strict project/script scan must remain available")
    if smoke_text.count(manual_only) != 2 or "strict_project_scan" in smoke_text:
        errors.append("ci-smoke.yml: manual strict scan and its cache must remain limited to manual acceptance runs")
    if "'godot/src/**'" not in smoke_text or "'godot/scenes/**'" not in smoke_text:
        errors.append("ci-smoke.yml: automatic smoke must stay scoped to product code and scenes")
    if "'!godot/tests/**'" not in smoke_text or "'!godot/outputs/**'" not in smoke_text:
        errors.append("ci-smoke.yml: automatic smoke must exclude standalone test and evidence changes")
    if "'godot/tests/presentation/eco07_virtual_gui_playtest_capture.gd'" not in smoke_text:
        errors.append("ci-smoke.yml: missing exact native visual acceptance push path")
    for art_input in ("imperial_review.py", "imperial_zones.py", "factory.py", "compose_living_world.py", "living_layout.json", "render_forge_interior.py", "package_forge_review.py", "prepare_native_masterplan.py", "render_native_masterplan.py", "imperial_technical_plan.json", "render_ci267_isometric.py", "prepare_imperial_art.py", "render_imperial_total_art.py", "redesign_vegetation_r1.py", "extend_vegetation_r3.py", "bake_map01_art_closure.py", "stage_mining_r61_and_verify_connection.py"):
        if f"'tools/art/original_world_factory/{art_input}'" not in smoke_text:
            errors.append(f"ci-smoke.yml: missing Imperial generator push path: {art_input}")
    if "'godot/labs/**'" in smoke_text:
        errors.append("ci-smoke.yml: experimental Labs must stay out of automatic smoke paths")
    if "Canonical save and warehouse smoke" not in smoke_text or "safe_02_warehouse_migration_test.gd" not in smoke_text:
        errors.append("ci-smoke.yml: canonical Save/Warehouse smoke must stay enabled")
    registry_verifier = ROOT / "tools/qa/verify_godot_48_registry.py"
    if (
        "Generate Godot 4.8 class registry by strict import for push smoke" not in smoke_text
        or "if: ${{ github.event_name == 'push' }}" not in smoke_text
        or not registry_verifier.is_file()
        or "python3 tools/qa/verify_godot_48_registry.py" not in smoke_text
        or "test -s godot/.godot/global_script_class_cache.cfg" not in smoke_text
    ):
        errors.append("ci-smoke.yml: push smoke must generate and verify a fresh Godot 4.8 class registry")

    if errors:
        print("LEAN_CI FAIL", file=sys.stderr)
        for error in errors:
            print(f"- {error}", file=sys.stderr)
        return 1

    print(
        f"LEAN_CI PASS workflows={len(files)} automatic={len(push_workflows)} "
        f"push_workflows={','.join(push_workflows)} "
        f"dispatch_or_call={len(event_map)}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
