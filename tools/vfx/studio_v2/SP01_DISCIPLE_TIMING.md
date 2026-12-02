# SP01 — Disciple skill production / timing pilot
Owner scope: existing Studio V2, real skill-specific choreography, no global timing increase, no damage balancing, no rig/Cloud/merge. Base b14a6251eb14befdb898934361a63ac250194228. Retain world factor 1.5 and current catalogue until native comparison; no live PvE activation.

| Ngự Kiếm Human skill | Windup (world s) | Cooldown (world s) | Authoring intent |
|---|---:|---:|---|
| Phi Kiếm Truy Ảnh | 0.42 | 12 | single targeted flight |
| Kiếm Vũ Hồi Phong | 0.54 | 15 | area swirl, contact once per receipt group |
| Tứ Phương Phi Nhận | 0.66 | 16.5 | directional line, three-target cap |
| Kiếm Quang Hồi Chủ | 0.75 | 19.5 | single target, no invented return damage |
| Vạn Kiếm Quy Tông | 1.65 | 48 | heavier formation, circle three-target cap |

Existing KVHP source is timing control, not a new Spirit Pixel master or art approval. Factory candidate only: world pacing flag, manually tick-rounded deadline (not a full open-world simulation), actual MapBattle receipts; renderer reads receipt windup instead of canonical catalogue duration. Existing CI captures charge, flight midpoint, contact and fade at event-relative times; verifies 0.54 s windup and 15 s cooldown. No status, damage, target, catalogue or Save changes. Native render not yet reviewed; OWNER PENDING / PvE HOLD. Next: inspect artifact, independent RGBA Spirit Pixel master and source review, then candidate phase timing per skill before deciding if canonical timing change is warranted. Revert this commit to restore lab baseline. No new Studio.
