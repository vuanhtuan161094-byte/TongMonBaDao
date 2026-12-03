# ONE GAME — Functional consolidation R3 (2026-12-04)

## Scope
Inherited R2 6dad23bd and live starting HEAD 8dd3ab3ffde7679adbba56ca951ec255e4c50a40 (R24 R3.10A talisman progression). Preserve concurrent gameplay changes, no Core/EXP, runtime, save, asset activation, main changes, new branch, merge, deletion, rig or Codex Cloud.

Reused the 16 R2 manifests to identify all 101 selective-review candidates. No new repository-wide ancestry scan. This is targeted functional recovery, not closure of 101 branches. Two source branches have compatible partial imports; old Character Studio MVP explicitly excluded from import because its README declares rig-based preview. Old rig/3D experiments, stale V6.3 and obsolete governance are not activated. Other candidate deltas require actual HEAD comparison.

## Functional imports
| Commit | Files / effect |
|---|---|
| 83a175c7 | tools/qa/pve_play01_evidence_audit.py: read-only legacy/schema2 JSONL evidence audit, frame p95/p99/1% low and spike reporting, always PLAYABLE_UNVERIFIED |
| eb0d6ee7 | tools/qa/test_pve_play01_evidence_audit.py: four original focused tests |
| e7ad9ac1 | tools/jx_vfx_godot_library/tools/catalog_core.py: frame metadata normalization, source geometry/direction/timing evidence; rejects zero-size rects, count mismatch, malformed timing/dimensions |
| de3e55a2 | tools/jx_vfx_godot_library/catalog/library.schema.json: original portable library schema |
| 159ad589 | tools/jx_vfx_godot_library/tests/test_catalog_core_r3.py: eight focused metadata tests |
| 2d278315 | tools/jx_vfx_godot_library/tools/normalize_catalog.py: new read-only metadata conversion CLI, duplicate ID/hash/basename checks, exclusive output file creation |

PvE tool source: qa/pve-play01-independent-evidence-audit-20261026; original blob hashes verified identical for both recovered files. Its original thresholds are historical diagnostic assumptions, not new owner gates. Current producer compatibility and runtime evidence not established.

VFX source: tooling/jx-vfx-godot-library-v1-20261030. Original catalog_core blob c3ae439d52a989c61d0b2f84eca5fdd5196097e9 adapted to 7f124b4171686a4c21ffb3cb36e64b871a3aee7a. Schema exact original. No source asset payload, rig, Godot player/gallery/exporter or production VFX registration imported. Metadata CLI report is not the complete library_index schema, and does not imply animation playback, texture hashes checked against actual files, or licensing/owner approval.

## Verification
- All six committed file contents verified against intended bytes via GitHub read-back.
- Local isolated Python QA: reproduced catalog_core.py and test_catalog_core_r3.py with Git blob hashes matching committed files (7f124b4171686a4c21ffb3cb36e64b871a3aee7a and 2611269356ead248b4b31ee9098ca619a9175967). Command: python -m unittest discover -s /tmp/tmb-r3/tests -v. **8/8 PASS**. This is focused metadata QA, not Godot or Web acceptance.
- PvE tests and new CLI end-to-end: NOT RUN. No PR workflow runs returned for pre-report HEAD 2d278315. No game build, native runtime screenshot, or owner visual PASS asserted.

## Usage
From repository root:
```sh
python tools/jx_vfx_godot_library/tools/normalize_catalog.py SOURCE_INDEX.json --out NEW_REPORT.json
python -m unittest discover -s tools/jx_vfx_godot_library/tests -v
python tools/qa/pve_play01_evidence_audit.py SESSION.jsonl
python -m unittest discover -s tools/qa -p test_pve_play01_evidence_audit.py
```
Source index must contain vfx_records or be a record array. Use only authorized local sources. Output is an offline candidate report, no asset copies or game changes. Rollback by reverting six scoped commits in reverse order after checking dependencies.

## Remaining
Functional closure PARTIAL: two source branches partially recovered, one old rig plugin excluded, 98 other candidates not resolved at file-content level. No claim that these three branches are safe to delete. The overall branch count remains unchanged. Next prioritize real missing asset/tool consumers and compatible PvE tests; do not bulk merge or rewrite current game.