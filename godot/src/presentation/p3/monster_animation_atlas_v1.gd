extends RefCounted

# Candidate frame-by-frame species artwork. This renderer consumes presentation
# data only; combat receipts continue to own all events and contact times.
const MANIFEST_PATHS := [
    "res://assets/monster_art/r1_calibration/atlas_manifest.json",
    "res://assets/monster_art/r2_catalogue/atlas_manifest.json"
]
var _species: Dictionary = {}

func _init() -> void:
    for manifest_path in MANIFEST_PATHS:
        if not FileAccess.file_exists(manifest_path):
            continue
        var parsed = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
        if not parsed is Dictionary:
            continue
        var texture := load(str(parsed.get("texture", ""))) as Texture2D
        if texture == null:
            continue
        for value in parsed.get("species", []):
            if value is Dictionary:
                var id := str(value.get("id", ""))
                if not id.is_empty():
                    var row: Dictionary = value.duplicate(true)
                    row["_texture"] = texture
                    _species[id] = row

func has_species(species_id: String) -> bool:
    return _species.has(species_id)

func has_cast_animation(species_id: String) -> bool:
    return has_species(species_id) and str(_species[species_id].get("cast_reuse_action", "idle")) != "idle"

func frame_region(species_id: String, action: String, screen_facing: Vector2,
        elapsed: float, cue: Dictionary) -> Dictionary:
    if not has_species(species_id):
        return {}
    var species: Dictionary = _species[species_id]
    var direction := "ne" if screen_facing.y < -0.001 else "se"
    var action_id := action
    # Cast reuses only the exact authored action recorded in the manifest.
    if action_id == "cast":
        action_id = str(species.get("cast_reuse_action", "idle"))
    var directions: Dictionary = species.get("directions", {})
    var direction_data: Dictionary = directions.get(direction, {})
    var clip: Dictionary = direction_data.get(action_id, {})
    var frames: Array = clip.get("frames", [])
    if frames.is_empty():
        return {}
    var index := 0
    var fps := maxf(1.0, float(clip.get("fps", 8.0)))
    if bool(clip.get("loop", false)):
        index = posmod(floori(maxf(0.0, elapsed) * fps), frames.size())
    elif action_id == "attack":
        var duration := maxf(0.001, float(cue.get("until", -1.0)) - float(cue.get("started", 0.0)))
        var windup := clampf(float(cue.get("windup", duration * 0.5)), 0.0, duration)
        var contact_frame := clampi(int(clip.get("contact_frame", 2)), 0, frames.size() - 1)
        if windup <= 0.001:
            index = contact_frame
        elif elapsed < windup:
            index = 0 if elapsed < windup * 0.48 else mini(1, frames.size() - 1)
        elif elapsed < windup + minf(0.10, maxf(0.0, duration - windup)):
            index = contact_frame
        else:
            index = mini(contact_frame + 1, frames.size() - 1)
    elif action_id == "hit":
        # Hit cels advance only after the receipt-driven reaction begins.
        index = mini(floori(maxf(0.0, elapsed) * fps), frames.size() - 1)
    else:
        # One-shot death keeps its final authored pose until the existing corpse
        # fade expires; no duplicate/interpolated frames are synthesized.
        index = mini(floori(maxf(0.0, elapsed) * fps), frames.size() - 1)
    var frame: Dictionary = frames[index]
    var rect_values: Array = frame.get("rect", [])
    var pivot_values: Array = frame.get("pivot", [64, 120])
    if rect_values.size() != 4 or pivot_values.size() != 2:
        return {}
    return {
        "texture": species["_texture"],
        "source": Rect2(float(rect_values[0]), float(rect_values[1]), float(rect_values[2]), float(rect_values[3])),
        "anchor": Vector2(float(pivot_values[0]), float(pivot_values[1])),
        "scale": float(species.get("display_scale", 1.0)),
        "frame": index,
        "direction": direction,
        "flip_h": screen_facing.x < 0.0
    }
