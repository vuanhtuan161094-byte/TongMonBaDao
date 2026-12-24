# Dan Vien R11 — offline game-scale pilot lock (2026-12-24)

Status: PILOT_BASELINE_LOCKED_WITH_RESERVATIONS. Assistant visual acceptance under owner's conditional instruction to close if sufficient; not explicit owner visual approval, final commercial art, or Godot runtime acceptance.

## Exact source and evidence
- PR72 branch: integration/pve-p0-playable-ui-20261103.
- Render commit: 4b3880e8fb2b93439bed4f5f5cc14644360a4b97. CI 51507277054, job 159179930297, success. Earlier CI 51502427777 was skipped, never R11 evidence.
- Receipt revision: R11_GAME_SCALE_COMPOSITION. 5/5 actual Blender renders 1280x720, receipt hashes matched; matching master and beauty receipts.
- R09 parent master SHA256: 54d6cb8a79fb4d97a3ca6048d3fbbcfce0b55e0862f04bb273c82b0be0e054ec.
- R11 master (historical internal filename DAN_VIEN_R10_MASTER.blend; receipt identifies R11): dbad30c47cbc67fe00f41ea998e8d46c0a2a189ea2afd69cf16fbcac251ee4f1.
- FL02 artwork SHA256: c200fb169725d9d0436ceed7fe626f6918bb10b28abc632e817e417e78e2f549.

## Verified durable Drive backup
Folder Environment: 1WOGDg0gLKOZu8V3eufAmElIzK8K4Wr9k. Both archives uploaded as new files; Drive size, parent and SHA256 match exact downloaded CI archive bytes.
| Archive | CI artifact | Drive ID | Bytes | SHA256 |
|---|---|---|---:|---|
| TMB_DAN_VIEN_R11_PILOT_MASTER_20261224.zip | 17734769539 | 1utzioKSR6_MTfCo_h8mVzeuQGXgP3kT0 | 44720862 | cd6d24f674afcf220dc29a767f87c6a05c862b5ed71717045da7c13a2a4fd594 |
| TMB_DAN_VIEN_R11_BEAUTY_20261224.zip | 17736810224 | 1rInZ6pxzpjPmaQXaCI0XBBABltaHPsMS | 12775413 | 60a5b527dc79ef0ecd0b3120a6967f163ab12d4a0bb0bf0888230300859f9f2f |

## Reuse policy
- Preserve original 26 source libraries and R11 binary. Derive new variants as separate files. No R12 polish loop.
- Site 60x52 planning units, court 24x24, three-storey hall, 1 grand ding and 8 auxiliary furnaces, 6 herb beds, visible pharmacy props. No gameplay capacity change.
- Source EM01 capture + FL02 image mapping: 22416 former floor mesh faces hidden, 163 replacement quads. Not measured runtime FPS or total geometry reduction.
- Projection 45 deg azimuth, 31.332 deg elevation derived from HALF_W=25/HALF_H=13, offline framing; zoom/runtime parity not validated.
- Visual reservations: white garden bases remain rigid, roof palettes of source annex/workshop not fully unified, landscaping not commercial-final. Accept only as offline pilot; defer changes to actual map-scale composition, not isolated microdetail.
- No Godot integration, no gameplay, no merge main. Reuse the game-scale art direction, source-first, broad silhouette, floor artwork, readable landscaping, not all decorative geometry.
