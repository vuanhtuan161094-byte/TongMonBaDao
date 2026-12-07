# TÔNG MÔN BÁ ĐẠO — ONE GAME / WEB
Game quản lý tông môn, đệ tử, sản xuất, tu luyện và chiến đấu PvE. Một game, một SaveService, một tuyến tích hợp. Godot 4.7.2 official, landscape 1280×720.

**[BẮT ĐẦU TẠI CURRENT_CHECKPOINT](CURRENT_CHECKPOINT.md#tmb-current-status)** — trạng thái hiện hành, bằng chứng, blocker và thứ tự hoàn thiện duy nhất. [Master](docs/GAME_SYSTEM_ARCHITECTURE.md) · [Decision Register](docs/decisions/README.md) · [Dependency index](docs/operations/luna/GAMEPLAY_INDEX.json) · [START](docs/operations/luna/START.md). Không dùng số lượng test, asset, nhánh hoặc tài liệu để suy ra đã phát hành.

| Mục | Nguồn |
|---|---|
| Sản phẩm mới nhất | [Draft PR #72](https://github.com/vuanhtuan161094-byte/TongMonBaDao/pull/72) / `integration/pve-p0-playable-ui-20261103` — fetch live HEAD |
| Cửa vào / điều phối | [Issue #56](https://github.com/vuanhtuan161094-byte/TongMonBaDao/issues/56) |
| Chạy game | `godot/project.godot` → `res://scenes/p3/p3_2_landscape_sect.tscn` |
| Bản Web | preset Web trong `godot/export_presets.cfg`; dùng pipeline hiện có, quyền phân phối và exact-head acceptance bắt buộc |
| Handoff | [NEXT_CHAT_HANDOFF](NEXT_CHAT_HANDOFF.md) → [AGENTS](AGENTS.md) → [START](docs/operations/luna/START.md) |
| Art source | [Master Asset Catalogue](docs/asset-catalogue/20261206/README.md), [World art standard](docs/WORLD_ART_PRODUCTION_STANDARD.md) |

`main` và các nhánh RC/lab/Windows cũ không phải bản sản phẩm mới nhất. Không reset Save, không chạy launcher/sync cũ tùy tiện, không merge main. No EXP/Core/Boss changes, VFX HOLD. Historical instructions preserved in [prior README](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/81e5b6603e67a8ec89db34136737c2bc67663a3d/README.md) and Git history. Web only; no release-ready claim until the canonical product gate passes.
