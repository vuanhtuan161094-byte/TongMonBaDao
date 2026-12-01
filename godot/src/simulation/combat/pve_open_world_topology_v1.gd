class_name PveOpenWorldTopologyV1
extends RefCounted

# Builds continuous, walkable monster regions from a pinned JXQY2 collision
# grid. Regions are spawn behavior zones over one map, never separate battles.
const CAMP_COUNT := 20
const SLOTS_PER_CAMP := 10
const SLOT_RING_RADIUS := 6.0
const OPEN_FIELD_MAP := "tmb_open_field_r6"
const OPEN_FIELD_SLOTS := 15

static func slots_for_navigation(navigation: Dictionary) -> int:
    return OPEN_FIELD_SLOTS if str(navigation.get("source_map","")) == OPEN_FIELD_MAP else SLOTS_PER_CAMP

static func build(navigation: Dictionary, spawn_hint: Vector2 = Vector2(7.0,40.0)) -> Dictionary:
    var width := int(navigation.get("width",0))
    var height := int(navigation.get("height",0))
    var blocked = navigation.get("blocked",null)
    if width < 8 or height < 8 or not (blocked is Array or blocked is PackedByteArray) or blocked.size() != width*height:
        return {"ok":false,"reason":"invalid_jx_navigation_grid"}
    var start := _nearest_walkable(navigation,Vector2i(floori(spawn_hint.x),floori(spawn_hint.y)))
    if start.x < 0:
        return {"ok":false,"reason":"no_walkable_jx_spawn"}
    var reachable := _reachable_cells(navigation,start)
    var per_camp := slots_for_navigation(navigation)
    if reachable.size() < CAMP_COUNT*per_camp+6:
        return {"ok":false,"reason":"jx_map_connected_walkable_area_too_small"}

    var raw_centres: Array[Vector2i] = []
    for row in range(4):
        for column in range(5):
            raw_centres.append(Vector2i(
                clampi(roundi((float(column)+0.5)*float(width)/5.0),0,width-1),
                clampi(roundi((float(row)+0.5)*float(height)/4.0),0,height-1)))
    var remaining := raw_centres.duplicate()
    var ordered_centres: Array[Vector2i] = []
    var cursor := Vector2(start)+Vector2(0.5,0.5)
    var used_centres: Dictionary = {}
    for _index in range(CAMP_COUNT):
        var chosen_raw := Vector2i(-1,-1)
        var chosen_cell := Vector2i(-1,-1)
        var best := INF
        for raw in remaining:
            var candidate := _nearest_reachable(reachable,raw,used_centres,width)
            if candidate.x < 0:
                continue
            var distance := cursor.distance_squared_to(Vector2(candidate)+Vector2(0.5,0.5))
            if distance < best:
                best = distance
                chosen_raw = raw
                chosen_cell = candidate
        if chosen_cell.x < 0:
            return {"ok":false,"reason":"jx_map_camp_regions_cannot_be_separated"}
        remaining.erase(chosen_raw)
        used_centres[chosen_cell.y*width+chosen_cell.x] = true
        ordered_centres.append(chosen_cell)
        cursor = Vector2(chosen_cell)+Vector2(0.5,0.5)

    var camp_positions: Array[Vector2] = []
    for cell in ordered_centres:
        camp_positions.append(Vector2(cell)+Vector2(0.5,0.5))
    var party_spawn_points: Array[Vector2] = []
    # Spawn the six real actors in visible walkable slots around the camp.
    # At presentation scale a sub-cell offset made their JX sprites overlap.
    # Keep the team close enough to engage nearby monsters while reserving
    # at least 1.8 world units between actor centers.
    var party_slot_offsets: Array[Vector2i] = [
        Vector2i(-2,-1),Vector2i(0,-1),Vector2i(2,-1),
        Vector2i(-2,1),Vector2i(0,1),Vector2i(2,1)
    ]
    var anchor_cell := Vector2i(floori(camp_positions[0].x),floori(camp_positions[0].y))
    if not _walkable(navigation,anchor_cell):
        return {"ok":false,"reason":"jx_map_party_anchor_not_walkable"}
    var party_cells: Array[Vector2i] = []
    for offset in party_slot_offsets:
        var desired_cell := anchor_cell+offset
        var selected_cell := _nearest_spaced_party_cell(reachable,desired_cell,anchor_cell,party_cells)
        if selected_cell.x < 0:
            return {"ok":false,"reason":"jx_map_has_too_few_nearby_party_spawn_cells"}
        party_cells.append(selected_cell)
        party_spawn_points.append(Vector2(selected_cell)+Vector2(0.5,0.5))
    var reserved_party_cells: Dictionary = {}
    for cell in party_cells:
        reserved_party_cells[cell.y*width+cell.x] = true
    var slot_positions: Dictionary = {}
    var used_slots: Dictionary = {}
    for camp_index in range(CAMP_COUNT):
        var center := camp_positions[camp_index]
        var candidates: Array[Vector2i] = []
        var open_field := per_camp == OPEN_FIELD_SLOTS
        for cell in reachable:
            if Vector2(cell).distance_squared_to(center) <= (144.0 if open_field else 49.0):
                candidates.append(cell)
        var slot_targets: Array[Vector2] = []
        if open_field:
            # Ten inner and five staggered outer spawns. No monster starts
            # in the centre of the player's six-person deployment.
            for ordinal in range(per_camp):
                var inner := ordinal < 10
                var angle := TAU*float(ordinal if inner else ordinal-10)/(10.0 if inner else 5.0)
                if not inner:
                    angle += PI/10.0
                slot_targets.append(center+Vector2.from_angle(angle)*(6.0 if inner else 10.0))
        else:
            slot_targets.append(center)
            for ring_index in range(SLOTS_PER_CAMP-1):
                var angle := TAU*float(ring_index)/float(SLOTS_PER_CAMP-1)
                slot_targets.append(center+Vector2(cos(angle),sin(angle))*SLOT_RING_RADIUS)
        for ordinal in range(per_camp):
            var excluded := reserved_party_cells if camp_index == 0 else {}
            var cell := _nearest_slot_cell(candidates,slot_targets[ordinal],used_slots,
                excluded,width)
            if cell.x < 0:
                return {"ok":false,"reason":"jx_map_region_has_too_few_nearby_spawn_cells","camp":PveMultiCampPopulationV1.camp_id(camp_index)}
            var key: int = cell.y*width+cell.x
            used_slots[key] = true
            slot_positions[PveMultiCampPopulationV1.slot_id(camp_index,ordinal)] = Vector2(cell)+Vector2(0.5,0.5)
    return {"ok":true,"bounds":Rect2(Vector2.ZERO,Vector2(width,height)),
        "navigation":navigation.duplicate(true),"camp_positions":camp_positions,
        "slot_positions":slot_positions,"party_spawn_points":party_spawn_points,
        "source_map":str(navigation.get("source_map","")),
        "source_blob_sha":str(navigation.get("source_blob_sha","")),
        "camp_count":CAMP_COUNT,"slots_per_camp":per_camp}

static func _walkable(navigation: Dictionary, cell: Vector2i) -> bool:
    var width := int(navigation["width"])
    var height := int(navigation["height"])
    if cell.x < 0 or cell.y < 0 or cell.x >= width or cell.y >= height:
        return false
    var blocked = navigation["blocked"]
    return int(blocked[cell.y*width+cell.x]) == 0

static func _nearest_walkable(navigation: Dictionary, origin: Vector2i) -> Vector2i:
    var width := int(navigation["width"])
    var height := int(navigation["height"])
    for radius in range(maxi(width,height)):
        for y in range(origin.y-radius,origin.y+radius+1):
            for x in range(origin.x-radius,origin.x+radius+1):
                if absi(x-origin.x) != radius and absi(y-origin.y) != radius:
                    continue
                var cell := Vector2i(x,y)
                if _walkable(navigation,cell):
                    return cell
    return Vector2i(-1,-1)

static func _reachable_cells(navigation: Dictionary, start: Vector2i) -> Array[Vector2i]:
    var width := int(navigation["width"])
    var queue: Array[Vector2i] = [start]
    var seen: Dictionary = {start.y*width+start.x:true}
    var result: Array[Vector2i] = []
    var head := 0
    var directions := [Vector2i(0,-1),Vector2i(-1,0),Vector2i(1,0),Vector2i(0,1)]
    while head < queue.size():
        var cell := queue[head]
        head += 1
        result.append(cell)
        for direction in directions:
            var next: Vector2i = cell+direction
            if not _walkable(navigation,next):
                continue
            var key := next.y*width+next.x
            if seen.has(key):
                continue
            seen[key] = true
            queue.append(next)
    return result

static func _nearest_reachable(cells: Array[Vector2i], target: Vector2i, excluded: Dictionary, width: int) -> Vector2i:
    var chosen := Vector2i(-1,-1)
    var best := INF
    for cell in cells:
        var key := cell.y*width+cell.x
        if excluded.has(key):
            continue
        var distance := Vector2(cell).distance_squared_to(Vector2(target))
        if distance < best:
            best = distance
            chosen = cell
    return chosen

static func _nearest_spaced_party_cell(reachable: Array, desired: Vector2i,
        anchor: Vector2i, assigned: Array[Vector2i]) -> Vector2i:
    var best_cell := Vector2i(-1,-1)
    var best_distance := INF
    var anchor_position := Vector2(anchor)
    var desired_position := Vector2(desired)
    for raw_cell in reachable:
        var candidate: Vector2i = raw_cell
        var candidate_position := Vector2(candidate)
        if candidate_position.distance_to(anchor_position) > 5.25:
            continue
        if candidate_position.distance_to(desired_position) > 3.25:
            continue
        var spaced := true
        for existing in assigned:
            if candidate.distance_squared_to(existing) < 3.24:
                spaced = false
                break
        if not spaced:
            continue
        var distance := candidate_position.distance_squared_to(desired_position)
        if distance < best_distance or (is_equal_approx(distance,best_distance)
                and candidate.y*100000+candidate.x < best_cell.y*100000+best_cell.x):
            best_cell = candidate
            best_distance = distance
    return best_cell

static func _nearest_slot_cell(candidates: Array[Vector2i], target: Vector2,
        excluded: Dictionary, reserved: Dictionary, width: int) -> Vector2i:
    var best_cell := Vector2i(-1,-1)
    var best_distance := INF
    for candidate in candidates:
        var key := candidate.y*width+candidate.x
        if excluded.has(key) or reserved.has(key):
            continue
        var distance := Vector2(candidate).distance_squared_to(target)
        if distance < best_distance or (is_equal_approx(distance,best_distance)
                and candidate.y*100000+candidate.x < best_cell.y*100000+best_cell.x):
            best_cell = candidate
            best_distance = distance
    return best_cell
