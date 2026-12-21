extends SectIsometricWorldV1
## Runtime consumer for the owner-accepted R01–R30 landscape set.
## R02–R06 keep their locked native profile composition; R07–R30 consume
## the same authored Golden masses/landmarks used by the production renderer.
const LAYOUT_PATH := "res://art/pve_direct_map/realm30_production_layouts.json"
static var _layout_catalog_cache: Dictionary = {}
static var _layout_catalog_loaded := false

var _configured := false
var _composition_built := false
var _route_id := ""
var _realm := 0
var _layout_mode := ""
var _layout_sha256 := ""
var _layout_plan: Dictionary = {}
var _actual_placements: Array[Dictionary] = []

static func _layout_catalog() -> Dictionary:
    if _layout_catalog_loaded:
        return _layout_catalog_cache
    _layout_catalog_loaded = true
    if not FileAccess.file_exists(LAYOUT_PATH):
        return {}
    var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT_PATH))
    if parsed is Dictionary:
        _layout_catalog_cache = parsed
    return _layout_catalog_cache

func configure_route(route_id: String) -> Dictionary:
    var profile := SectIsometricWorldV1.pve_biome_profile_for_route(route_id)
    if profile.is_empty():
        return {"ok":false,"reason":"unknown_route","route_id":route_id}
    _realm = int(profile.get("realm",0))
    if _realm < 2 or _realm > 30 or route_id != "hunt_r%02d" % _realm:
        return {"ok":false,"reason":"route_realm_mismatch","route_id":route_id,"realm":_realm}
    configure_pve_landscape(_realm)
    if pve_realm_art_profile.is_empty():
        return {"ok":false,"reason":"missing_realm_art_profile","route_id":route_id}
    pve_realm_art_profile = pve_realm_art_profile.duplicate(true)
    _route_id = route_id
    _layout_mode = "profile_native"
    _layout_plan.clear()
    _layout_sha256 = ""
    if _realm >= 7:
        var catalog := _layout_catalog()
        var maps: Dictionary = catalog.get("maps",{})
        var key := "R%02d" % _realm
        var plan: Dictionary = maps.get(key,{})
        if plan.is_empty():
            return {"ok":false,"reason":"missing_golden_layout","map_id":key}
        if str(plan.get("route_id","")) != route_id or str(plan.get("map_id","")) != str(profile.get("map_id","")):
            return {"ok":false,"reason":"golden_layout_identity_mismatch","map_id":key}
        _layout_plan = plan.duplicate(true)
        pve_realm_art_profile["golden_masses"] = _layout_plan.get("golden_masses",[])
        pve_realm_art_profile["golden_landmarks"] = _layout_plan.get("golden_landmarks",[])
        pve_realm_art_profile["status"] = "realm30_art_production_candidate"
        _layout_mode = "golden_layout_v2"
        _layout_sha256 = FileAccess.get_sha256(LAYOUT_PATH)
        if _layout_sha256.is_empty():
            return {"ok":false,"reason":"golden_layout_sha256_unavailable","map_id":key}
    _configured = true
    _composition_built = false
    _actual_placements.clear()
    return runtime_receipt()

func runtime_receipt() -> Dictionary:
    var masses: Array = _layout_plan.get("golden_masses",pve_realm_art_profile.get("golden_masses",[]))
    var landmarks: Array = _layout_plan.get("golden_landmarks",pve_realm_art_profile.get("golden_landmarks",[]))
    return {
        "ok":_configured,
        "route_id":_route_id,
        "realm":_realm,
        "map_id":str(pve_realm_art_profile.get("map_id","R%02d" % _realm)),
        "map_name":str(pve_realm_art_profile.get("name","")),
        "layout_mode":_layout_mode,
        "layout_sha256":_layout_sha256,
        "planned_masses":masses.size(),
        "planned_landmarks":landmarks.size(),
        "placed_items":_actual_placements.size(),
        "owner_accepted_map_art":true,
        "simulation_mutated":false
    }

func _pve_realm_candidate_scenery() -> Array[Dictionary]:
    if _composition_built:
        return _actual_placements
    if _layout_mode == "golden_layout_v2":
        var resolved: Array = []
        var occupied: Dictionary = {}
        for raw: Array in pve_realm_art_profile.get("golden_landmarks",[]):
            if raw.size() < 4:
                continue
            var id := str(raw[0])
            var desired := Vector2i(int(raw[1]),int(raw[2]))
            var chosen := Vector2i(-1,-1)
            var best := INF
            for dy in range(-15,16):
                for dx in range(-15,16):
                    var cell := desired+Vector2i(dx,dy)
                    if not Rect2i(Vector2i(2,2),GRID-Vector2i(4,4)).has_point(cell) or occupied.has(cell):
                        continue
                    var point := Vector2(cell)
                    if _pve_golden_arena_clearance(point)<0.92:
                        continue
                    if _pve_visual_camp_distance(point)<12.0 or _pve_visual_trail_distance(point)<2.0:
                        continue
                    var score := point.distance_squared_to(Vector2(desired))
                    if score<best:
                        best=score
                        chosen=cell
            if chosen.x>=0:
                occupied[chosen]=true
                resolved.append([id,chosen.x,chosen.y,float(raw[3])])
        pve_realm_art_profile["golden_landmarks"] = resolved
        _actual_placements = _pve_golden_scenery()
    else:
        _actual_placements = super._pve_realm_candidate_scenery()
    _composition_built = true
    return _actual_placements
