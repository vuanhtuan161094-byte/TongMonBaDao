class_name B3CareCombatV5Presenter
extends Node2D

const PVE_REALM30_RUNTIME_WORLD_SCRIPT := preload("res://src/presentation/p3/pve_realm30_runtime_world_v1.gd")
const APPROVED_REALM_ART := preload("res://src/presentation/p3/pve_approved_realm_art_v1.gd")
const APPROVED_FINITE_GEOMETRY := preload("res://src/presentation/p3/pve_approved_finite_geometry_v1.gd")
const BIOME_WORLD_CENTER := Vector2(95.5,95.5)
const BIOME_WORLD_CELLS_PER_ARENA_CELL := 1.2
const BIOME_INTRO_SECONDS := 1.55

# DV2-02D region-map VIEW ADAPTER. NEVER advances battle simulation.
# Draws actor coordinates/HP/boss warning zones from MapBattleV2 snapshot.
# Minimal visual fallback only; production sprites/art and map tiles are later assets.
const DISCIPLE_FILL := Color(0.24,0.62,0.47,1.0)
const ENEMY_FILL := Color(0.68,0.28,0.23,1.0)
const ELITE_FILL := Color(0.75,0.45,0.16,1.0)
const BOSS_FILL := Color(0.58,0.23,0.46,1.0)
const BORDER := Color(0.13,0.15,0.12,0.88)
const HP_BG := Color(0.16,0.20,0.18,0.86)
const HP_GOOD := Color(0.36,0.83,0.45,1.0)
const HP_ENEMY := Color(0.91,0.39,0.35,1.0)
const WARNING := Color(0.92,0.28,0.20,0.32)
const GRID_SIZE := Vector2(36.0,20.0)
const PVE_MONSTER_ANIMATION_ATLAS_SCRIPT := preload("res://src/presentation/p3/monster_animation_atlas_v1.gd")
# Owner-supplied Võ Lâm Idle HP strip; keep raw PNG and provenance in repo.
const JX_HP_STRIP: Texture2D = preload("res://assets/combat_v4/jx1_ui/bar_hp.png")
# Verified and already imported Source A environment art (not borrowed JX binary).
const FOREST_A: Texture2D = preload("res://art/source_a_env02a/env01_assets/vegetation/570036.png")
const FOREST_B: Texture2D = preload("res://art/source_a_env02a/env01_assets/vegetation/570041.png")
const FOREST_C: Texture2D = preload("res://art/source_a_env02a/env01_assets/vegetation/570073.png")
# Source-backed scenic bridge while the separately documented JX1 map file
# is absent from this checkout. Never use generated polygons as a fake map.
const SOURCE_A_FLOOR: Texture2D = preload("res://art/source_a_env02a/env01_assets/terrain/stone_variant.png")
# Retained as an empty compatibility marker for older focused tests. No
# Võ Lâm Idle backdrop is probed or loaded by the current combat renderer.
const JX_PRIVATE_BACKDROP := ""

var battle: MapBattleV2
var stage_rect := Rect2(Vector2(90.0,50.0),Vector2(1100.0,600.0))
var displayed_at: float = 0.0

# Opt-in source-backed V4 view for isolated pilot; normal map retains original circles.
var enable_source_vl_art: bool = false
var enable_source_a_combat_visuals: bool = false
var compact_source_a_actor_overlays: bool = false
var source_a_selected_actor_id: String = ""
var draw_pilot_ground: bool = false
# Finite R24 encounters keep their existing authoritative arena. A real,
# camera-synchronized biome renderer supplies the scenery beneath the existing
# combat presenter; it owns no battle actors, collision, rewards or Save.
var _biome_route_id := ""
var _biome_viewport: SubViewport
var _biome_world: SectIsometricWorldV1
var _biome_view_signature := Vector4(-1.0,-1.0,-1.0,-1.0)
var _biome_view_zoom := -1.0
var _biome_profile: Dictionary = {}
var _biome_runtime_receipt: Dictionary = {}
var _biome_map_id := ""
var _biome_map_name := ""
var _biome_realm := 0
var _biome_layout_mode := ""
var _biome_intro_active := false
var _biome_intro_elapsed := 0.0
var _biome_intro_factor := 1.0
var _biome_intro_encounter_id := ""
var _biome_spawn_positions: Dictionary = {"disciple": [], "monster": []}
var _biome_foreground_count := 0
var _approved_arrival_texture: Texture2D
var _pk_review_texture: Texture2D
var _pk_review_sha := ""
var _approved_arrival_row: Dictionary = {}
var _approved_finite = APPROVED_FINITE_GEOMETRY.new()

# Scoped visual candidate. The canonical arrival card and geometry remain exact.
func _load_pk_beauty_review(route_id: String) -> void:
    var folder := "res://art/pve_direct_map/pk_review/"
    var path := folder+"registry.json"
    if not FileAccess.file_exists(path):
        return
    var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
    if not parsed is Dictionary or parsed.get("schema")!="tmb.realm30.pk_beauty_review.v1" or not bool(parsed.get("review_only",false)):
        return
    var rows: Dictionary=parsed.get("maps",{})
    var rec: Dictionary=rows.get(route_id,{})
    if rec.get("source_png_sha256")!=_approved_arrival_row.get("png_sha256") or rec.get("geometry_sha256")!=_approved_finite.row.get("source_geometry_sha256") or rec.get("depth_sha256")!=_approved_finite.row.get("depth_sha256"):
        return
    var name:=str(rec.get("file",""))
    if name!=str(rec.get("id",""))+".png" or name!=name.get_file():
        return
    var png:=folder+name
    if not FileAccess.file_exists(png) or FileAccess.get_sha256(png)!=str(rec.get("sha256","")):
        return
    var tex:=load(png) as Texture2D
    if tex==null or tex.get_size()!=Vector2(1280,720):
        return
    _pk_review_texture=tex
    _pk_review_sha=str(rec["sha256"])

func _uses_approved_finite() -> bool:
    if jxqy2.active or _approved_arrival_texture==null or not _approved_finite.ready() or battle==null or battle.world_mode or _grid_size()!=Vector2(36,20):
        return false
    for actor in battle.actors.values():
        if str(actor.get("tier",""))=="boss":
            return false
    return true

func _approved_view() -> Transform2D:
    return _approved_finite.view(stage_rect,_camera_center,clampf(_camera_zoom,1.0,APPROVED_FINITE_GEOMETRY.CLOSE_ZOOM) if _camera_manual_zoom else APPROVED_FINITE_GEOMETRY.NORMAL_ZOOM)

func _actor_draw_zoom() -> float:
    # Transform source sprites exactly once along with the approved map.
    # Source pixel envelope is unchanged at every camera zoom.
    return _approved_view().x.x if _uses_approved_finite() else spectator_zoom()

func set_biome_region(route_id: String) -> void:
    if route_id==_biome_route_id:
        return
    if _biome_viewport!=null:
        _biome_viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
        remove_child(_biome_viewport)
        _biome_viewport.queue_free()
    _biome_viewport=null
    _biome_world=null
    _biome_route_id=""
    _biome_profile.clear()
    _approved_arrival_texture=null
    _pk_review_texture=null
    _pk_review_sha=""
    _approved_arrival_row.clear()
    _approved_finite=APPROVED_FINITE_GEOMETRY.new()
    _biome_runtime_receipt.clear()
    _biome_map_id=""
    _biome_map_name=""
    _biome_realm=0
    _biome_layout_mode=""
    _biome_spawn_positions={"disciple":[],"monster":[]}
    _biome_intro_encounter_id=""
    _biome_intro_active=false
    _biome_intro_factor=1.0
    _biome_view_signature=Vector4(-1.0,-1.0,-1.0,-1.0)
    _biome_view_zoom=-1.0
    if route_id.is_empty():
        queue_redraw()
        return
    var runtime_world = PVE_REALM30_RUNTIME_WORLD_SCRIPT.new()
    var configured: Dictionary = runtime_world.configure_route(route_id)
    if not bool(configured.get("ok",false)):
        push_warning("PVE REALM30 RUNTIME: route rejected "+route_id+" "+str(configured.get("reason","unknown")))
        queue_redraw()
        return
    _biome_route_id=route_id
    _approved_arrival_row=APPROVED_REALM_ART.entry_for_route(route_id)
    _approved_arrival_texture=APPROVED_REALM_ART.load_route(route_id)
    _approved_finite.configure(route_id,_approved_arrival_row)
    if OS.get_environment("TMB_PK_BEAUTY_REVIEW")=="1" and _approved_finite.ready():
        _load_pk_beauty_review(route_id)
    _biome_runtime_receipt=configured.duplicate(true)
    _biome_viewport=SubViewport.new()
    _biome_viewport.name="Realm30BattlefieldViewport"
    _biome_viewport.size=Vector2i(maxi(1,roundi(stage_rect.size.x)),maxi(1,roundi(stage_rect.size.y)))
    _biome_viewport.world_2d=World2D.new()
    _biome_viewport.gui_disable_input=true
    _biome_viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
    add_child(_biome_viewport)
    _biome_world=runtime_world as SectIsometricWorldV1
    _biome_world.name="Realm30BattlefieldWorld"
    _biome_profile=_biome_world.pve_realm_art_profile.duplicate(true)
    _biome_map_id=str(_biome_profile.get("map_id","R%02d" % int(_biome_profile.get("realm",0))))
    _biome_map_name=str(_biome_profile.get("name",""))
    _biome_realm=int(_biome_profile.get("realm",0))
    if not _approved_arrival_row.is_empty():
        _biome_map_id=str(_approved_arrival_row.get("id",_biome_map_id))
        _biome_map_name=str(_approved_arrival_row.get("name",_biome_map_name))
    _biome_layout_mode=str(configured.get("layout_mode","profile_native"))
    _biome_viewport.add_child(_biome_world)
    _biome_world.set_process(false)
    if battle != null:
        _capture_biome_spawn_positions(battle)
        _begin_biome_intro(battle.encounter_id,true)
    else:
        _begin_biome_intro("",true)
    _sync_biome_camera()
    queue_redraw()

func _sync_biome_camera() -> void:
    if _biome_viewport==null or _biome_world==null:
        return
    if _uses_approved_finite():
        _biome_viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
        _biome_view_zoom=-1.0
        return
    var pixels:=Vector2i(maxi(1,roundi(stage_rect.size.x)),maxi(1,roundi(stage_rect.size.y)))
    var grid:=_grid_size()
    var half:=grid*0.5*BIOME_WORLD_CELLS_PER_ARENA_CELL
    var center:=BIOME_WORLD_CENTER+(_camera_center-grid*0.5)*BIOME_WORLD_CELLS_PER_ARENA_CELL
    var corners: Array[Vector2]=[
        BIOME_WORLD_CENTER+Vector2(-half.x,-half.y),
        BIOME_WORLD_CENTER+Vector2(half.x,-half.y),
        BIOME_WORLD_CENTER+Vector2(-half.x,half.y),
        BIOME_WORLD_CENTER+half
    ]
    var minimum:=Vector2(INF,INF)
    var maximum:=Vector2(-INF,-INF)
    for cell in corners:
        var projected:=SectIsometricWorldV1.project(cell)
        minimum=Vector2(minf(minimum.x,projected.x),minf(minimum.y,projected.y))
        maximum=Vector2(maxf(maximum.x,projected.x),maxf(maximum.y,projected.y))
    var span:=maximum-minimum
    var fit_zoom:=minf((float(pixels.x)-32.0)/maxf(1.0,span.x),(float(pixels.y)-32.0)/maxf(1.0,span.y))*0.92
    var zoom:=clampf(fit_zoom*spectator_zoom()*_biome_intro_factor,0.25,1.65)
    var signature:=Vector4(center.x,center.y,float(pixels.x),float(pixels.y))
    if signature==_biome_view_signature and is_equal_approx(zoom,_biome_view_zoom):
        return
    _biome_view_signature=signature
    _biome_view_zoom=zoom
    _biome_viewport.size=pixels
    _biome_world.set_pve_camera(center,zoom)
    _biome_world.camera.force_update_scroll()
    _biome_world.queue_redraw()
    _biome_world._ensure_pve_static_draw_queue()
    _biome_viewport.render_target_update_mode=SubViewport.UPDATE_ONCE

func biome_draw_receipt() -> Dictionary:
    if _biome_world==null:
        return {}
    _biome_world._ensure_pve_static_draw_queue()
    var foreground_items := 0
    for entry in _biome_world.pve_static_draw_queue:
        if str(entry.get("kind","")) == "vegetation":
            foreground_items += 1
    var receipt:=_biome_world.pve_world_atlas_receipt()
    receipt["route_id"]=_biome_route_id
    receipt["realm"]=int(_biome_world.pve_realm_art_profile.get("realm",0))
    receipt["map_id"]=_biome_map_id
    receipt["map_name"]=_biome_map_name
    receipt["chapter"]=_biome_chapter_label()
    receipt["layout_mode"]=_biome_layout_mode
    receipt["camera_projection"]="isometric_map_world_v1"
    receipt["foreground_items"]=foreground_items
    receipt["tactical_minimap"]=true
    receipt["minimap_actor_count"]=battle.actors.size() if battle!=null else 0
    receipt["spawn_marker_count"]=_biome_spawn_positions.get("disciple",[]).size()+_biome_spawn_positions.get("monster",[]).size()
    receipt["ambient_style"]=_biome_atmosphere_style()
    receipt["camera_intro_active"]=_biome_intro_active
    receipt["runtime_integration"]=_biome_world.call("runtime_receipt")
    receipt["approved_scenic_arrival_loaded"]=_approved_arrival_texture!=null
    receipt["approved_scenic_arrival_png_sha256"]=str(_approved_arrival_row.get("png_sha256","")) if _approved_arrival_texture!=null else ""
    receipt["approved_scenic_art_is_physical_terrain"]=_uses_approved_finite()
    receipt["approved_finite_geometry_active"]=_uses_approved_finite()
    receipt["pk_beauty_review_sha256"]=_pk_review_sha if _uses_approved_finite() else ""
    receipt["legacy_atlas_surface_drawn"]=not _uses_approved_finite()
    if _uses_approved_finite():
        receipt["camera_projection"]="approved_blender_source_grid"
        receipt["visible_source_fraction"]=_approved_finite.visible_source_fraction(stage_rect,_approved_view())
        receipt["scene_framing"]="approved_full_plate" if _actor_draw_zoom()<=1.001 else "approved_plate_camera_crop"
        receipt["foreground_items"]=0
        receipt["source_geometry_sha256"]=_approved_finite.row.get("source_geometry_sha256","")
        receipt["actor_native_draw_scale"]=_actor_draw_zoom()
        receipt["camera_mode"]="overview" if _actor_draw_zoom()<=1.001 else ("close" if absf(_actor_draw_zoom()-APPROVED_FINITE_GEOMETRY.CLOSE_ZOOM)<0.01 else ("normal" if absf(_actor_draw_zoom()-APPROVED_FINITE_GEOMETRY.NORMAL_ZOOM)<0.01 else "manual"))
        receipt["approved_monster_species_missing"]=[]
        for actor in battle.actors.values():
            if str(actor.get("side",""))=="monster":
                var species_id:=str(actor.get("species_id",""))
                if not _monster_animation_atlas.has_species(species_id) and not receipt["approved_monster_species_missing"].has(species_id):
                    receipt["approved_monster_species_missing"].append(species_id)
        var missing_species: Array[String]=[]
        for actor in battle.actors.values():
            if str(actor.get("side",""))!="monster":
                continue
            var species_id:=str(actor.get("species_id",""))
            if not _monster_animation_atlas.has_species(species_id) and species_id not in ["thanh_lang","hac_lang","hac_lang_vuong"] and not missing_species.has(species_id):
                missing_species.append(species_id)
        receipt["missing_exact_monster_atlas_species"]=missing_species
        receipt["arena_binding"]=_approved_finite.row.get("arena",{}).duplicate(true)
        receipt["arena_binding"].erase("projected_vertices")
        receipt["collision_policy"]="existing finite rectangle, conservative source clearance; no new simulation rules"
    return receipt
var _source_atlas := CombatV5SourceAAtlas.new()
var _monster_animation_atlas = PVE_MONSTER_ANIMATION_ATLAS_SCRIPT.new()
var _jx_private_ground: Texture2D
var _jx_private_ground_checked := false
var _frame_clock: float = 0.0
var _event_cursor: int = 0
var _event_encounter_id := ""
var _last_authority_event_signatures: Array[String] = []
var _facing: Dictionary = {}
var _positions: Dictionary = {}
# PRES-01 view-only position samples: an explicit 250ms render delay.
# Every endpoint is a REAL authoritative position; never extrapolate movement.
var _view_prev: Dictionary = {}
var _view_next: Dictionary = {}
var _view_elapsed: float = MapBattleV2.STEP_SECONDS
var _last_move: Dictionary = {}
var _action_cues: Dictionary = {}
var _impact_cues: Dictionary = {}
var _effect_atlas := CombatV4EffectAtlas.new()
var _effect_cues: Array[Dictionary] = []
var _status_feedback: Dictionary = {} # only actual event feedback, not status authority
var _latest_s1_status_event: Dictionary = {}
# PRES-01 visual-only adaptive framing, opt-in for the 6v5 JX pilot.
# Does NOT move any fighter or affect V2 world coordinates / hit selection.
var enable_spectator_framing: bool = false
var _camera_center := GRID_SIZE*0.5
var _camera_zoom: float = 1.0
# Camera is presentation-only. Default FREE overview stays where the player
# panned. Following a single actor requires an explicit click/tap.
var _camera_follow_id: String = ""
var _camera_free: bool = true
var _camera_manual_zoom: bool = false

# The battle pilot can opt for JX1-like original-size overview without
# changing world positions or the generic zoomable spectator test view.
var spectator_zoom_ceiling: float = 2.10
# Hunting screen may offer a user-facing visual zoom multiplier; classic C4
# pilot remains 1.0 so its historical deterministic camera test is unchanged.
var spectator_zoom_multiplier: float = 1.0
const MIN_VIEW_ZOOM := 0.70
const MAX_VIEW_ZOOM := 2.25
# Cosmetic-only overdraw budget: dropping FX never drops damage/cast events.
const MAX_VISIBLE_SOURCE_FX := 12
# GP01 is strictly presentational: the authority emits final damage/crit/heal
# receipts. Never calculate hits or derive a dodge outcome from animations.
const MAX_VISIBLE_COMBAT_TEXT := 28
const COMBAT_TEXT_SECONDS := 0.80
var enable_combat_text: bool = true
var combat_text_detail: String = "standard" # minimal | standard | detailed
var _combat_text: Array[Dictionary] = []
# View-owned metadata does not enter MapBattleV2 actor/RNG/event snapshots.
# Required for monster realm data stripped by MapBattleV2.setup.
var _actor_view_metadata: Dictionary = {}
# R02 native review receipt only: successful actual draws, never simulation data.
var _r02_actor_art_draws: Dictionary = {}
var _r02_fx_draws: Dictionary = {}

func r02_combat_art_receipt() -> Dictionary:
    return {"actors":_r02_actor_art_draws.duplicate(true),"effects":_r02_fx_draws.duplicate(true)}
var jxqy2 := Jxqy2SourceSliceV1.new()

func configure_jxqy2_sources(root: String) -> Dictionary:
    return jxqy2.load_sources(root)

func _grid_size() -> Vector2:
    if battle != null and _battle_has_property(&"navigation_grid"):
        var navigation_grid: Dictionary = battle.get("navigation_grid")
        if not navigation_grid.is_empty() and battle.has_method("world_bounds"):
            var bounds: Rect2 = battle.call("world_bounds")
            return bounds.size
        if not navigation_grid.is_empty():
            return Vector2(float(navigation_grid.get("width",GRID_SIZE.x)),float(navigation_grid.get("height",GRID_SIZE.y)))
    # Current CARE PH0 MapBattleV2 exposes a fixed canonical arena instead of
    # the later V5 pilot's navigation_grid/world_bounds pair.
    return MapBattleV2.ARENA.size

func _battle_has_property(property_name: StringName) -> bool:
    if battle == null:
        return false
    for descriptor in battle.get_property_list():
        if StringName(descriptor.get("name","")) == property_name:
            return true
    return false

func _authority_event_signatures(events: Array) -> Array[String]:
    var signatures: Array[String] = []
    for event in events:
        signatures.append(str(event))
    return signatures

func _authority_event_overlap(previous: Array[String], current: Array[String]) -> int:
    var maximum := mini(previous.size(),current.size())
    for overlap in range(maximum,0,-1):
        var matches := true
        for offset in range(overlap):
            if previous[previous.size()-overlap+offset] != current[offset]:
                matches = false
                break
        if matches:
            return overlap
    return 0

# Format ONLY an already-settled amount. No damage computation occurs here.
func _combat_amount(amount: float) -> String:
    # Classic JX-style floating values are integer-only, including small hits.
    # The receipt's original float stays untouched in _combat_text["amount"].
    return str(int(roundf(amount)))

func _enqueue_combat_text(actor_id: String, amount: float, category: String,
        event_id: int) -> void:
    if not enable_source_vl_art or not enable_combat_text or battle == null:
        return
    if amount <= 0.0 or is_nan(amount) or is_inf(amount) or not battle.actors.has(actor_id):
        return
    if combat_text_detail == "minimal" and category not in ["crit","heal"]:
        return
    var label := _combat_amount(amount)
    if category == "crit":
        label = "CRIT " + label + "!"
    elif category == "heal":
        label = "+" + label
    elif category == "poison":
        label = "DOC " + label
    elif category == "burn_tick":
        label = "BỎNG " + label
    elif category == "lifesteal":
        label = "+" + label
    # The global V2 event index is a stable receipt; pilot_impact / skill_hit
    # are *not* separate damage events, so one damage commit has one popup.
    for item in _combat_text:
        if int(item.get("event_id",-1)) == event_id and str(item.get("category","")) == category:
            return
    if _combat_text.size() >= MAX_VISIBLE_COMBAT_TEXT:
        # Ordinary numbers cannot evict an entire screen of genuine
        # critical/healing receipts. The cap only limits DRAW feedback.
        var discard := -1
        for i in range(_combat_text.size()):
            if str(_combat_text[i].get("category","")) not in ["crit","heal","lifesteal"]:
                discard = i
                break
        if discard < 0:
            if category not in ["crit","heal","lifesteal"]:
                return
            discard = 0 # all important: retire the oldest one
        _combat_text.remove_at(discard)
    # Sample visible feet once at receipt ingestion: a moving actor does not
    # carry already-rendered damage numbers across the map. The logical
    # coordinate is reprojected if the presentation camera pans later.
    var receipt_foot: Vector2 = visual_position(
        actor_id,battle.actors[actor_id]["position"])
    _combat_text.append({
        "actor_id":actor_id, "amount":amount, "category":category,
        "label":label, "event_id":event_id,"started":_frame_clock,
        "world_origin":receipt_foot
    })

func _ingest_combat_feedback(event: Dictionary, event_id: int) -> void:
    var kind := str(event.get("type",""))
    if kind == "hit":
        var target := str(event.get("target",""))
        var damage := float(event.get("damage",0.0))
        var damage_kind := str(event.get("kind",""))
        var category := "burn_tick" if damage_kind == "dot" else (
            "crit" if bool(event.get("critical",false)) else "damage")
        _enqueue_combat_text(target,damage,
            category,event_id)
        var leech := float(event.get("lifesteal",0.0))
        if leech > 0.0:
            _enqueue_combat_text(str(event.get("attacker","")),leech,"lifesteal",event_id)
    elif kind in ["heal","pilot_hot_tick"]:
        _enqueue_combat_text(str(event.get("target","")),
            float(event.get("amount",0.0)),"heal",event_id)
    elif kind == "pilot_poison_tick":
        _enqueue_combat_text(str(event.get("target","")),
            float(event.get("damage",0.0)),"poison",event_id)

# Read real V2 status ownership at the current simulation timestamp.
# Labels disappear when the authoritative effect ends, even if rendering lags.
func active_combat_status_tags(actor: Dictionary) -> Array[String]:
    var tags: Array[String] = []
    var poison_count := 0
    var has_hot := false
    for entry in actor.get("pilot_effects",[]):
        var effect: Dictionary = entry
        if int(effect.get("ticks_left",0)) <= 0:
            continue
        if str(effect.get("kind","")) == "poison":
            poison_count += 1
        elif str(effect.get("kind","")) == "hot":
            has_hot = true
    if poison_count > 0:
        tags.append("DOC" + (str(poison_count) if poison_count > 1 else ""))
    if has_hot:
        tags.append("HOI")
    if battle != null:
        if battle.now < float(actor.get("pilot_guard_until",-1.0)) or battle.now < float(actor.get("guard_until",-1.0)):
            tags.append("THU")
        if battle.now < float(actor.get("pilot_def_until",-1.0)):
            tags.append("TRAN")
    for status_tag in active_s1_combat_status_tags(actor):
        var full_tag := str(status_tag)
        var short_tag := "YẾU" if full_tag.begins_with("SUY YẾU") else (
            "HỘ THỂ" if full_tag.begins_with("HỘ THỂ") else "BỎNG")
        if not tags.has(short_tag):
            tags.append(short_tag)
    return tags

# Combat V3-S1 status is read from the same MapBattleV2 actor and clock. This
# adapter formats live remaining duration and never advances or edits combat.
func active_s1_combat_status_tags(actor: Dictionary) -> Array[String]:
    var tags: Array[String] = []
    if battle == null:
        return tags
    var statuses: Dictionary = actor.get("status_effects",{})
    for row in [
        {"id":"burn","label":"BỎNG"},
        {"id":"weaken","label":"SUY YẾU"}
    ]:
        var status_id := str(row["id"])
        var effect: Dictionary = statuses.get(status_id,{})
        var remaining := float(effect.get("until",-1.0))-battle.now
        if not effect.is_empty() and remaining > 0.000001:
            tags.append("%s %.1fs" % [str(row["label"]),remaining])
    var guard_remaining := float(actor.get("learned_guard_until",-1.0))-battle.now
    if guard_remaining > 0.000001:
        tags.append("HỘ THỂ %.1fs" % guard_remaining)
    return tags

func s1_combat_status_summary(actor: Dictionary) -> String:
    return " · ".join(active_s1_combat_status_tags(actor))

func latest_s1_status_feedback() -> String:
    if _latest_s1_status_event.is_empty():
        return ""
    if _frame_clock-float(_latest_s1_status_event.get("started",-1.0)) > 2.5:
        return ""
    var status_labels := {"burn":"BỎNG","weaken":"SUY YẾU","guard":"HỘ THỂ"}
    var skill_labels := {
        "hoa_cau":"Hỏa Cầu",
        "han_suong_an":"Hàn Sương Ấn",
        "chan_son_quyen":"Chấn Sơn Quyền",
        "kim_cuong_ho_the":"Kim Cương Hộ Thể"
    }
    var status_id := str(_latest_s1_status_event.get("status",""))
    var skill_id := str(_latest_s1_status_event.get("skill_id",""))
    var skill_name := str(skill_labels.get(skill_id,""))
    var status_name := str(status_labels.get(status_id,status_id.to_upper()))
    if not skill_name.is_empty():
        return "S1: %s áp dụng %s" % [skill_name,status_name]
    return "S1: %s đã áp dụng" % status_name

func _combat_feedback_color(category: String) -> Color:
    match category:
        "crit":
            return Color(1.0,0.75,0.26,1.0)
        "heal","lifesteal":
            return Color(0.48,0.99,0.64,1.0)
        "poison":
            return Color(0.83,0.58,1.0,1.0)
        _:
            return Color(1.0,0.43,0.30,1.0)

func _queue_source_fx(kind: String, position: Vector2, actor_id: String = "") -> void:
    if _effect_cues.size() >= MAX_VISIBLE_SOURCE_FX:
        if kind == "sword_cast":
            return # prioritize resolved contacts over redundant cast overlays
        var discard := 0
        for i in range(_effect_cues.size()):
            if str(_effect_cues[i].get("kind","")) == "sword_cast":
                discard = i
                break
        _effect_cues.remove_at(discard)
    _effect_cues.append({"kind":kind,"at":position,"actor_id":actor_id,"started":_frame_clock})

func _process(delta: float) -> void:
    if enable_source_vl_art and battle != null and is_visible_in_tree():
        # Visual time follows elapsed frame time; never slow down VFX on sub-20-FPS devices.
        _frame_clock += maxf(0.0, delta)
        _view_elapsed = minf(MapBattleV2.STEP_SECONDS, _view_elapsed + maxf(0.0, delta))
        if enable_spectator_framing:
            _update_spectator_camera(delta)
        if _biome_intro_active:
            _biome_intro_elapsed += maxf(0.0,delta)
            var intro_t:=clampf(_biome_intro_elapsed/BIOME_INTRO_SECONDS,0.0,1.0)
            var eased:=1.0-pow(1.0-intro_t,3.0)
            _biome_intro_factor=lerpf(0.84,1.0,eased)
            if intro_t>=1.0:
                _biome_intro_active=false
                _biome_intro_factor=1.0
        _sync_biome_camera()
        for id in _status_feedback.keys():
            if _frame_clock > float(_status_feedback[id].get("until", 0.0)):
                _status_feedback.erase(id)
        for i in range(_effect_cues.size()-1,-1,-1):
            var cue: Dictionary = _effect_cues[i]
            if _frame_clock-float(cue["started"]) > _effect_atlas.duration(str(cue["kind"])):
                _effect_cues.remove_at(i)
        for i in range(_combat_text.size()-1,-1,-1):
            if _frame_clock-float(_combat_text[i]["started"]) > COMBAT_TEXT_SECONDS:
                _combat_text.remove_at(i)
        queue_redraw()

func _ingest_authority_events() -> void:
    if battle == null or not enable_source_vl_art:
        return
    # MapBattleV2 emits skill_hit BEFORE actual _deal_direct settlement.
    # Only a matching subsequent positive learned_skill hit may produce hit VFX.
    var announced_hits: Dictionary = {}
    if jxqy2.active:
        jxqy2._announced.clear()
    var last_sequence := _event_cursor
    var rows_to_ingest: Array[Dictionary] = []
    var current_signatures := _authority_event_signatures(battle.events)
    var has_sequence := _battle_has_property(&"event_sequence")
    if has_sequence:
        for index in range(battle.events.size()):
            var sequenced_event: Dictionary = battle.events[index]
            var event_id := int(sequenced_event.get("sequence",index+1))
            if event_id <= _event_cursor:
                continue
            rows_to_ingest.append({"event":sequenced_event,"event_id":event_id})
            last_sequence = maxi(last_sequence,event_id)
    else:
        var encounter_id := battle.encounter_id
        if _event_encounter_id != encounter_id:
            # A new world is a fresh view; do not replay its initial historical
            # event ring as though it happened on this frame.
            _event_encounter_id = encounter_id
            _event_cursor = 0
            _last_authority_event_signatures = current_signatures
            return
        var overlap := _authority_event_overlap(_last_authority_event_signatures,current_signatures)
        for index in range(overlap,current_signatures.size()):
            last_sequence += 1
            rows_to_ingest.append({"event":battle.events[index],"event_id":last_sequence})
    for row_to_ingest in rows_to_ingest:
        var event: Dictionary = row_to_ingest["event"]
        var event_id := int(row_to_ingest["event_id"])
        var kind := str(event.get("type", ""))
        if jxqy2.active:
            jxqy2.ingest(event,_frame_clock,battle)
        # Receipt values are final HP deltas from simulation, not FX amounts.
        _ingest_combat_feedback(event,event_id)
        var actor_id := str(event.get("actor_id", ""))
        if kind == "world_wave_spawned":
            for respawn_id in battle.actors:
                var respawned: Dictionary = battle.actors[respawn_id]
                if str(respawned.get("side","")) != "monster":
                    continue
                _action_cues.erase(str(respawn_id))
                _impact_cues.erase(str(respawn_id))
                _last_move.erase(str(respawn_id))
                _positions[str(respawn_id)] = respawned["position"]
                _view_prev[str(respawn_id)] = respawned["position"]
                _view_next[str(respawn_id)] = respawned["position"]
        elif kind == "move" and battle.actors.has(actor_id):
            var current: Vector2 = event.get("position", Vector2.ZERO)
            var previous: Vector2 = _positions.get(actor_id, current)
            var direction := current - previous
            if direction.length_squared() > 0.0001:
                _facing[actor_id] = direction.normalized()
            _positions[actor_id] = current
            _last_move[actor_id] = _frame_clock
        elif kind in ["hit", "skill_hit"]:
            var source := str(event.get("attacker", event.get("caster", "")))
            var target := str(event.get("target", ""))
            var contact_key := source + "|" + target
            if kind == "skill_hit" and str(event.get("skill_id","")) == "ngu_kiem_thuat":
                announced_hits[contact_key] = true
            elif kind == "hit" and str(event.get("kind","")) == "learned_skill":
                if bool(announced_hits.get(contact_key,false)) and float(event.get("damage",0.0)) > 0.0:
                    if battle.actors.has(target):
                        _queue_source_fx("sword_hit",point_on_map(battle.actors[target]["position"]),target)
                announced_hits.erase(contact_key)
            # skill_hit is an authoritative RELEASE notification, not a new attack.
            # Its following learned_skill hit is settlement only: no second swing.
            # Genuine basic attacks have no earlier wind-up event, so cue them here.
            var damage_kind := str(event.get("kind",""))
            if should_start_attack_on_hit(kind, damage_kind) and battle.actors.has(source):
                var existing: Dictionary = _action_cues.get(source,{})
                if (existing.is_empty()
                        or str(existing.get("action","")) != "attack"
                        or not is_equal_approx(float(existing.get("started",-1.0)),_frame_clock)):
                    # This legacy adapter receives ordinary strike cues at the
                    # settled hit receipt, so show the authored contact pose at
                    # that exact cue instead of pretending to know pre-windup.
                    _action_cues[source] = {"action":"attack", "started":_frame_clock,
                        "until":_frame_clock+0.45,"windup":0.0}
                if battle.actors.has(target):
                    var direction := (battle.actors[target]["position"] as Vector2) - (battle.actors[source]["position"] as Vector2)
                    if direction.length_squared() > 0.001:
                        _facing[source] = direction.normalized()
            if kind == "hit" and battle.actors.has(target):
                _impact_cues[target] = _frame_clock
                if float(battle.actors[target].get("hp",0.0)) > 0.0:
                    _action_cues[target] = {"action":"hit","started":_frame_clock,"until":_frame_clock+0.24}
        elif kind == "pilot_cast":
            # VFX is cued solely from an actual configured pilot cast.
            # #93 HoT source precast is verified; #15/#159 visuals remain
            # unmapped, never borrow another skill's animation.
            var source_id := str(event.get("caster",""))
            var target_id := str(event.get("target",""))
            if battle.actors.has(source_id):
                if str(event.get("pilot_id","")) == "jx_emei_93":
                    _queue_source_fx("jx_emei_93_precast",
                        point_on_map(battle.actors[source_id]["position"]),source_id)
                _action_cues[source_id] = {"action":"attack","started":_frame_clock,
                    "until":_frame_clock+0.45}
                if battle.actors.has(target_id):
                    var aim := (battle.actors[target_id]["position"] as Vector2) - (battle.actors[source_id]["position"] as Vector2)
                    if aim.length_squared() > 0.001:
                        _facing[source_id] = aim.normalized()
        elif kind in ["pilot_poison_applied", "pilot_hot_applied", "pilot_guard", "pilot_party_defense"]:
            # Short response to events that ACTUALLY occurred. No source FX is invented.
            var recipient := str(event.get("target", event.get("caster", "")))
            if battle.actors.has(recipient):
                _status_feedback[recipient] = {"kind":kind, "until":_frame_clock+0.85}
        elif kind == "status_applied":
            var status_id := str(event.get("status",""))
            if status_id in ["burn","weaken","guard"]:
                _latest_s1_status_event = {
                    "type":kind,"status":status_id,
                    "skill_id":str(event.get("skill_id","")),
                    "target":str(event.get("target","")),
                    "event_id":event_id,"started":_frame_clock
                }
        elif kind == "pilot_impact":
            var victim := str(event.get("target",""))
            if float(event.get("effective_damage",0.0)) > 0.0 and battle.actors.has(victim):
                var source_kind: String = str({
                    "jx_wudang_158":"jx_wudang_158_impact",
                    "jx_wudu_63":"jx_wudu_63_impact"
                }.get(str(event.get("pilot_id","")),""))
                if not str(source_kind).is_empty():
                    _queue_source_fx(str(source_kind),
                        point_on_map(battle.actors[victim]["position"]),victim)
                _impact_cues[victim] = _frame_clock
                if float(battle.actors[victim].get("hp",0.0)) > 0.0:
                    _action_cues[victim] = {"action":"hit","started":_frame_clock,
                        "until":_frame_clock+0.24}
            # Impact belongs to the receiver; it MUST NOT restart the caster's
            # attack clip after the authoritative cast has already launched.
        elif kind == "telegraph":
            # Real boss/elite wind-up: animate when the red AoE zone appears,
            # NOT when an area_slam hit resolves after the warning.
            var caster_id := str(event.get("caster",""))
            if battle.actors.has(caster_id):
                _action_cues[caster_id] = {"action":"attack","started":_frame_clock,
                    "until":_frame_clock+clampf(
                        float(event.get("release_at",battle.now+0.45))-battle.now,
                        0.15,1.2)}
                var caster_at: Vector2 = battle.actors[caster_id]["position"]
                var center: Vector2 = event.get("center",caster_at)
                var aim := center-caster_at
                if aim.length_squared() > 0.001:
                    _facing[caster_id] = aim.normalized()
        elif kind == "skill_cast":
            var caster_id := str(event.get("actor_id", ""))
            if battle.actors.has(caster_id):
                if str(event.get("skill_id","")) == "ngu_kiem_thuat":
                    _queue_source_fx("sword_cast",point_on_map(battle.actors[caster_id]["position"]),caster_id)
                var visual_duration := clampf(float(event.get("release_at",battle.now+0.45))-battle.now,0.15,1.0)
                var release_windup := maxf(0.0,float(event.get("windup_seconds",visual_duration)))
                var cast_action := "cast" if jxqy2.active and str(event.get("skill_id","")) == "ngu_kiem_thuat" else "attack"
                var monster_species := str(battle.actors[caster_id].get("species_id",""))
                if str(battle.actors[caster_id].get("side","")) == "monster" \
                        and _monster_animation_atlas.has_species(monster_species):
                    cast_action = "cast" # manifest selects an authored reusable clip or idle
                    visual_duration = release_windup+0.18
                _action_cues[caster_id] = {"action":cast_action,"started":_frame_clock,
                    "until":_frame_clock+visual_duration,"windup":release_windup}
        elif kind in ["heal","guard","cast"]:
            var caster_id := str(event.get("caster",event.get("actor_id","")))
            if battle.actors.has(caster_id):
                _action_cues[caster_id] = {"action":"attack","started":_frame_clock,"until":_frame_clock+0.35}
        elif kind == "downed" and battle.actors.has(actor_id):
            _action_cues[actor_id] = {"action":"die","started":_frame_clock,"until":INF}
    if has_sequence:
        _event_cursor = maxi(last_sequence,int(battle.get("event_sequence")))
    else:
        _event_cursor = last_sequence
        _event_encounter_id = battle.encounter_id
        _last_authority_event_signatures = current_signatures

# Only actual basic damage settlements start a swing without a separate cast event.
# Pilot and learned-skill impacts never restart the caster's already-started clip.
func should_start_attack_on_hit(event_type: String, damage_kind: String) -> bool:
    return event_type == "hit" and damage_kind in ["basic","basic_followup"]

func _actor_clip(actor_id: String, alive: bool) -> Dictionary:
    var cue: Dictionary = _action_cues.get(actor_id,{})
    if not alive:
        return {"name":"die","age":maxf(0.0,_frame_clock-float(cue.get("started",_frame_clock)))}
    var source_duration := 0.0
    if jxqy2.active and not cue.is_empty() and battle != null and battle.actors.has(actor_id):
        source_duration = jxqy2.action_duration(jxqy2.actor_key(battle.actors[actor_id]),str(cue.get("action","idle")))
    elif enable_source_a_combat_visuals and not cue.is_empty():
        var view_row: Dictionary = _actor_view_metadata.get(actor_id,{})
        var visual_key := str(view_row.get("source_a_visual_key",""))
        if not visual_key.is_empty() and _source_atlas.has_method("action_duration"):
            source_duration = float(_source_atlas.call("action_duration",visual_key,
                str(cue.get("action","idle"))))
    if not cue.is_empty() and (_frame_clock <= float(cue.get("until",-1.0)) or _frame_clock-float(cue.get("started",0.0)) < source_duration):
        return {"name":str(cue["action"]),"age":maxf(0.0,_frame_clock-float(cue.get("started",_frame_clock)))}
    if _frame_clock-float(_last_move.get(actor_id,-99.0)) <= MapBattleV2.STEP_SECONDS+0.001:
        return {"name":"run","age":_frame_clock}
    return {"name":"idle","age":_frame_clock}


func attach_session(session: MapBattleV2) -> void:
    battle = session
    _actor_view_metadata.clear()
    _r02_actor_art_draws.clear()
    _r02_fx_draws.clear()
    displayed_at = 0.0
    _frame_clock = 0.0
    _event_cursor = int(session.get("event_sequence")) if session != null and _battle_has_property(&"event_sequence") else 0
    _event_encounter_id = session.encounter_id if session != null else ""
    if session != null:
        _last_authority_event_signatures = _authority_event_signatures(session.events)
    else:
        _last_authority_event_signatures.clear()
    _positions.clear()
    _view_prev.clear()
    _view_next.clear()
    _view_elapsed = MapBattleV2.STEP_SECONDS
    _status_feedback.clear()
    _latest_s1_status_event.clear()
    _facing.clear()
    _last_move.clear()
    _action_cues.clear()
    _impact_cues.clear()
    _effect_cues.clear()
    jxqy2.casts.clear()
    jxqy2.impacts.clear()
    jxqy2._announced.clear()
    _combat_text.clear()
    _load_private_jx_ground()
    _camera_center = _grid_size()*0.5
    _camera_zoom = 1.0
    _camera_follow_id = ""
    _camera_free = true
    _camera_manual_zoom = false
    source_a_selected_actor_id = ""
    if session != null:
        for id in session.actors:
            _positions[str(id)] = session.actors[id]["position"]
            _view_prev[str(id)] = session.actors[id]["position"]
            _view_next[str(id)] = session.actors[id]["position"]
            _facing[str(id)] = Vector2.RIGHT if str(session.actors[id].get("side","")) == "disciple" else Vector2.LEFT
        # Begin at the actual battle encounter centroid, but do not
        # re-center on every movement / AI tick. A player drag persists.
        var goal: Dictionary = spectator_camera_goal()
        _camera_center = goal["center"]
        if jxqy2.active:
            for actor in session.actors.values():
                if str(actor.get("side","")) == "disciple" and float(actor["hp"]) > 0.0:
                    _camera_center = actor["position"]
                    break
            _camera_zoom = clampf(1.5*spectator_zoom_multiplier,MIN_VIEW_ZOOM,MAX_VIEW_ZOOM)
    if _biome_world != null and session != null:
        _capture_biome_spawn_positions(session)
        _begin_biome_intro(session.encounter_id)
    _sync_biome_camera()
    queue_redraw()

func refresh_from_authority() -> void:
    if battle != null:
        if enable_source_vl_art and battle.now != displayed_at:
            # A tick lands after the previous frame render; sample the last
            # visible position, then target only the new V2 snapshot endpoint.
            var sampled: Dictionary = {}
            for id in battle.actors:
                var key := str(id)
                var authoritative: Vector2 = battle.actors[id]["position"]
                sampled[key] = visual_position(key, authoritative)
            for id in battle.actors:
                var key := str(id)
                _view_prev[key] = sampled[key]
                _view_next[key] = battle.actors[id]["position"]
            _view_elapsed = 0.0
        displayed_at = battle.now
        _ingest_authority_events()
    queue_redraw()

# Public deterministic probe for focused view-only tests.
func visual_position(actor_id: String, authoritative: Vector2) -> Vector2:
    if not enable_source_vl_art:
        return authoritative
    var start: Vector2 = _view_prev.get(actor_id, authoritative)
    var finish: Vector2 = _view_next.get(actor_id, authoritative)
    var alpha := clampf(_view_elapsed/MapBattleV2.STEP_SECONDS, 0.0, 1.0)
    return start.lerp(finish, alpha)

# Frame the real living-actor bounds, not a cosmetic formation.
# Allow generous margins for original Source VL art/attack frames/AoE.
func spectator_camera_goal() -> Dictionary:
    if battle == null or not enable_spectator_framing:
        return {"center":_grid_size()*0.5,"zoom":1.0}
    var low := Vector2(INF,INF)
    var high := Vector2(-INF,-INF)
    var count := 0
    for id in battle.actors:
        var actor: Dictionary = battle.actors[id]
        if float(actor.get("hp",0.0)) <= 0.0:
            continue
        var at: Vector2 = visual_position(str(id),actor["position"])
        low = Vector2(minf(low.x,at.x),minf(low.y,at.y))
        high = Vector2(maxf(high.x,at.x),maxf(high.y,at.y))
        count += 1
    if count == 0:
        return {"center":_camera_center,"zoom":_camera_zoom}
    var width_pixels := (high.x-low.x)*stage_rect.size.x/_grid_size().x
    var height_pixels := (high.y-low.y)*stage_rect.size.y/_grid_size().y
    if jxqy2.active:
        var projected_low := Vector2(INF,INF)
        var projected_high := Vector2(-INF,-INF)
        for actor in battle.actors.values():
            if float(actor.get("hp",0.0)) <= 0.0:
                continue
            var projected := jxqy2.project(actor["position"])*Jxqy2SourceSliceV1.BASE_SCALE
            projected_low = projected_low.min(projected)
            projected_high = projected_high.max(projected)
        width_pixels = projected_high.x-projected_low.x
        height_pixels = projected_high.y-projected_low.y
    var width_zoom := stage_rect.size.x/maxf(width_pixels+230.0,1.0)
    var height_zoom := stage_rect.size.y/maxf(height_pixels+200.0,1.0)
    return {
        "center":(low+high)*0.5,
        "zoom":clampf(
            clampf(minf(width_zoom,height_zoom),MIN_VIEW_ZOOM if jxqy2.active else 1.0,maxf(1.0,spectator_zoom_ceiling))
            * spectator_zoom_multiplier,MIN_VIEW_ZOOM,MAX_VIEW_ZOOM)
    }

func _update_spectator_camera(delta: float) -> void:
    var goal: Dictionary = spectator_camera_goal()
    var blend := clampf(1.0-exp(-2.8*maxf(delta,0.0)),0.0,1.0)
    if not _camera_follow_id.is_empty() and battle != null and battle.actors.has(_camera_follow_id):
        var target: Dictionary = battle.actors[_camera_follow_id]
        _camera_center = _camera_center.lerp(
            visual_position(_camera_follow_id,target["position"]),blend)
    # No default actor tracking. Camera remains freely panned otherwise.
    # JXQY2 uses a stable readable default. Enemy spread must not shrink the
    # selected view or undo the player's zoom while the camera is free.
    if not _camera_manual_zoom:
        if _uses_approved_finite():
            _camera_zoom=APPROVED_FINITE_GEOMETRY.NORMAL_ZOOM
            return
        var zoom_goal := clampf(1.5*spectator_zoom_multiplier,MIN_VIEW_ZOOM,MAX_VIEW_ZOOM) if jxqy2.active else float(goal["zoom"])
        _camera_zoom = lerpf(_camera_zoom,zoom_goal,blend)

# Explicit focus can be toggled by clicking the same actor. Pan cancels focus.
func select_camera_actor(actor_id: String) -> bool:
    if battle == null or not battle.actors.has(actor_id):
        return false
    if _camera_follow_id == actor_id:
        _camera_follow_id = ""
        _camera_free = true
        return true
    _camera_follow_id = actor_id
    _camera_free = false
    return true

func clear_camera_follow() -> void:
    _camera_follow_id = ""
    _camera_free = true

func set_spectator_zoom(value: float) -> void:
    if is_nan(value) or is_inf(value):
        return
    _camera_manual_zoom = true
    _camera_zoom = clampf(value,MIN_VIEW_ZOOM,MAX_VIEW_ZOOM)
    _sync_biome_camera()
    queue_redraw()

func reset_spectator_camera() -> void:
    clear_camera_follow()
    var goal: Dictionary = spectator_camera_goal()
    _camera_center = goal["center"]
    _camera_zoom = APPROVED_FINITE_GEOMETRY.NORMAL_ZOOM if _uses_approved_finite() else clampf(float(goal["zoom"]),MIN_VIEW_ZOOM,MAX_VIEW_ZOOM)
    # Keep the reset view steady while the encounter continues moving.
    _camera_manual_zoom = true
    queue_redraw()

func set_visual_selected_actor(actor_id: String) -> void:
    if actor_id.is_empty() or (battle != null and battle.actors.has(actor_id)):
        source_a_selected_actor_id = actor_id
        queue_redraw()

func pan_camera_pixels(screen_delta: Vector2) -> void:
    if stage_rect.size.x <= 0.0 or stage_rect.size.y <= 0.0:
        return
    clear_camera_follow()
    if _uses_approved_finite() and not _camera_manual_zoom:
        _camera_zoom=APPROVED_FINITE_GEOMETRY.NORMAL_ZOOM
    _camera_manual_zoom = true
    var zoom := maxf(spectator_zoom(),0.01)
    if jxqy2.active:
        var before := jxqy2.project(_camera_center)
        _camera_center = jxqy2.unproject(before-screen_delta/(Jxqy2SourceSliceV1.BASE_SCALE*zoom)).clamp(Vector2.ZERO,_grid_size())
        queue_redraw()
        return
    if _biome_world != null:
        _camera_center=logical_from_map(stage_rect.get_center()-screen_delta).clamp(Vector2.ZERO,_grid_size())
        _sync_biome_camera()
        queue_redraw()
        return
    var logical_delta := Vector2(
        screen_delta.x * _grid_size().x / stage_rect.size.x,
        screen_delta.y * _grid_size().y / stage_rect.size.y
    ) / zoom
    # A finite world clamp prevents dragging forever outside the encounter,
    # but the viewport is NOT pinned to any disciple.
    _camera_center = (_camera_center - logical_delta).clamp(
        Vector2.ZERO,_grid_size())
    queue_redraw()

func current_camera_follow_id() -> String:
    return _camera_follow_id

func spectator_zoom() -> float:
    return _camera_zoom if enable_spectator_framing and enable_source_vl_art else 1.0

func point_on_map(logical_position: Vector2) -> Vector2:
    if jxqy2.active:
        return stage_rect.get_center()+(jxqy2.project(logical_position)-jxqy2.project(_camera_center))*Jxqy2SourceSliceV1.BASE_SCALE*spectator_zoom()
    if _uses_approved_finite():
        return _approved_view()*_approved_finite.project(logical_position)
    if _biome_world != null:
        var map_cell := BIOME_WORLD_CENTER+(logical_position-_grid_size()*0.5)*BIOME_WORLD_CELLS_PER_ARENA_CELL
        var camera: Camera2D = _biome_world.camera
        return stage_rect.get_center()+(SectIsometricWorldV1.project(map_cell)-camera.position)*camera.zoom.x
    var raw := stage_rect.position + Vector2(
        clampf(logical_position.x/_grid_size().x,0.0,1.0)*stage_rect.size.x,
        clampf(logical_position.y/_grid_size().y,0.0,1.0)*stage_rect.size.y
    )
    if not enable_spectator_framing or not enable_source_vl_art:
        return raw
    var camera_origin := stage_rect.position + Vector2(
        _camera_center.x/_grid_size().x*stage_rect.size.x,
        _camera_center.y/_grid_size().y*stage_rect.size.y
    )
    return stage_rect.get_center()+(raw-camera_origin)*_camera_zoom

func logical_from_map(map_position: Vector2) -> Vector2:
    if stage_rect.size.x <= 0.0 or stage_rect.size.y <= 0.0:
        return Vector2.ZERO
    if jxqy2.active:
        var pixel := jxqy2.project(_camera_center)+(map_position-stage_rect.get_center())/(Jxqy2SourceSliceV1.BASE_SCALE*maxf(0.01,spectator_zoom()))
        return jxqy2.unproject(pixel).clamp(Vector2.ZERO,_grid_size())
    if _uses_approved_finite():
        return _approved_finite.inverse(_approved_view().affine_inverse()*map_position)
    if _biome_world != null:
        var camera: Camera2D = _biome_world.camera
        var projected := camera.position+(map_position-stage_rect.get_center())/maxf(0.01,camera.zoom.x)
        var map_cell := SectIsometricWorldV1.inverse(projected)
        return (_grid_size()*0.5+(map_cell-BIOME_WORLD_CENTER)/BIOME_WORLD_CELLS_PER_ARENA_CELL).clamp(Vector2.ZERO,_grid_size())
    var raw := map_position
    if enable_spectator_framing and enable_source_vl_art:
        var camera_origin := stage_rect.position + Vector2(
            _camera_center.x/_grid_size().x*stage_rect.size.x,
            _camera_center.y/_grid_size().y*stage_rect.size.y
        )
        raw = camera_origin+(map_position-stage_rect.get_center())/maxf(0.01,_camera_zoom)
    var relative := (raw-stage_rect.position)/stage_rect.size
    return Vector2(
        clampf(relative.x*_grid_size().x,0.0,_grid_size().x),
        clampf(relative.y*_grid_size().y,0.0,_grid_size().y)
    )

func actor_at_map_point(map_position: Vector2, max_distance: float = 17.0) -> String:
    if battle == null:
        return ""
    var best := ""
    var nearest := pow(max_distance*spectator_zoom(),2.0)
    var ids: Array = battle.actors.keys()
    ids.sort()
    for id in ids:
        var actor: Dictionary = battle.actors[id]
        if float(actor.get("hp",0.0)) <= 0.0:
            continue
        var at := point_on_map(visual_position(str(id),actor["position"]))
        var dist := at.distance_squared_to(map_position)
        if dist < nearest:
            nearest = dist
            best = str(id)
    return best

# Only cast packets with the actual delayed AoE geometry produce red zones.
# Learned single-target casts contain target_id/skill_id but NO center/radius.
# Kept pure so the focused test checks the SAME data consumed by _draw().
func aoe_warning_geometry() -> Array[Dictionary]:
    var zones: Array[Dictionary] = []
    if battle == null:
        return zones
    for cast_value in battle.pending_casts:
        if not (cast_value is Dictionary):
            continue
        var cast: Dictionary = cast_value
        if cast.has("skill_id") or cast.has("target_id"):
            continue
        if not (cast.has("center") and cast.has("radius") and cast.has("caster") and
                cast.has("ready") and cast.has("maximum")):
            continue
        if not (cast["center"] is Vector2) or not (cast["radius"] is float or cast["radius"] is int):
            continue
        if not (cast["ready"] is float or cast["ready"] is int) or not (cast["maximum"] is int):
            continue
        var center: Vector2 = cast["center"]
        var radius := float(cast["radius"])
        var ready_at := float(cast["ready"])
        if is_nan(center.x) or is_inf(center.x) or is_nan(center.y) or is_inf(center.y):
            continue
        if center.x < 0.0 or center.x > _grid_size().x or center.y < 0.0 or center.y > _grid_size().y:
            continue
        if is_nan(radius) or is_inf(radius) or radius <= 0.0:
            continue
        if is_nan(ready_at) or is_inf(ready_at) or ready_at < battle.now:
            continue
        if int(cast["maximum"]) < 1 or int(cast["maximum"]) > MapBattleV2.MAX_TARGETS_AOE:
            continue
        var caster_id := str(cast["caster"])
        var caster: Dictionary = battle.actors.get(caster_id,{})
        if caster_id.is_empty() or caster.is_empty() or float(caster.get("hp",0.0)) <= 0.0:
            continue
        zones.append({"center":center,"radius":radius})
    return zones

# Source VL wolf sheets can specify an anchor BELOW the cropped texture
# (e.g. idle 53px high, source anchor y=67). Draw-time art alignment is
# independent of authoritative MapBattleV2 feet/hit coordinates.
func source_art_foot(art_key: String, action: String, facing: Vector2,
        age: float, art_scale: float, logical_foot: Vector2) -> Vector2:
    if art_key.is_empty() or not enable_source_vl_art:
        return logical_foot
    var frame: Dictionary = _source_atlas.frame_region(art_key,action,facing,age)
    if frame.is_empty():
        return logical_foot
    var anchor: Vector2 = frame["anchor"]
    var crop: Rect2 = frame["source"]
    var extra := maxf(0.0,anchor.y-crop.size.y)
    return logical_foot+Vector2(0.0,extra*art_scale*float(frame["scale"]))

# The bar must clear the DRAWN sprite's top edge, not a fixed guess.
# Render correction for below-crop anchors must also affect this UI offset.
func _hp_bar_y(art_key: String, action: String, facing: Vector2,
        age: float, art_scale: float, radius: float) -> float:
    var fallback := -radius-10.0
    if art_key.is_empty() or not enable_source_vl_art:
        return fallback
    var frame: Dictionary = _source_atlas.frame_region(art_key,action,facing,age)
    if frame.is_empty():
        return fallback
    var ratio := art_scale * float(frame["scale"])
    var crop: Rect2 = frame["source"]
    var sprite_top := -minf(float((frame["anchor"] as Vector2).y),
        crop.size.y)*ratio
    return minf(fallback,sprite_top-10.0)

# Moving a UI health bar is permitted; moving a character away from its
# authoritative path is NOT. Layout remains deterministic for a given frame.
func should_show_combat_actor_name(selected_actor: bool, boss_actor: bool) -> bool:
    if _uses_approved_finite():
        return selected_actor or boss_actor
    return not compact_source_a_actor_overlays or selected_actor or boss_actor

func overlay_candidate_offset(rect_size: Vector2, attempt: int) -> Vector2:
    # Enumerate a stable square spiral without allocating a per-frame offset array.
    if attempt <= 0:
        return Vector2.ZERO
    var step_x := maxf(rect_size.x+6.0,24.0)
    var step_y := maxf(rect_size.y+6.0,16.0)
    var remaining := attempt-1
    var ring := 1
    while remaining >= ring*8:
        remaining -= ring*8
        ring += 1
    var slot_width := ring*2+1
    var slot_height := ring*2
    var grid_x := 0
    var grid_y := 0
    if remaining < slot_width:
        grid_x = -ring+remaining
        grid_y = -ring
    else:
        remaining -= slot_width
        if remaining < slot_height:
            grid_x = ring
            grid_y = -ring+1+remaining
        else:
            remaining -= slot_height
            if remaining < slot_height:
                grid_x = ring-1-remaining
                grid_y = ring
            else:
                remaining -= slot_height
                grid_x = -ring
                grid_y = ring-1-remaining
    return Vector2(float(grid_x)*step_x,float(grid_y)*step_y)

func layout_hp_overlays(overlays: Array[Dictionary]) -> Array[Dictionary]:
    # Shared deterministic collision pass for HP, identity tags and status cues.
    # HP remains authoritative and visible; crowded optional tags are suppressed.
    var placed: Array[Dictionary] = []
    var answer: Array[Dictionary] = []
    answer.resize(overlays.size())
    var order: Array[Dictionary] = []
    for i in range(overlays.size()):
        var kind := str(overlays[i].get("kind","hp"))
        # HP is essential; selected/Boss names precede short status tags.
        var priority := 0 if kind == "hp" else (
            1 if kind == "name" else (2 if kind == "rank" else 3))
        order.append({"index":i,"priority":priority})
    order.sort_custom(func(a,b):
        if int(a["priority"]) != int(b["priority"]):
            return int(a["priority"]) < int(b["priority"])
        return int(a["index"]) < int(b["index"])
    )
    var bounds := stage_rect.grow(-4.0)
    for record in order:
        var index := int(record["index"])
        var entry: Dictionary = overlays[index].duplicate()
        var initial: Rect2 = entry["rect"]
        var found_placement := false
        var candidate := initial
        for attempt in range(128):
            candidate = initial
            candidate.position += overlay_candidate_offset(initial.size,attempt)
            candidate.position.x = clampf(candidate.position.x,bounds.position.x,
                bounds.end.x-candidate.size.x)
            candidate.position.y = clampf(candidate.position.y,bounds.position.y,
                bounds.end.y-candidate.size.y)
            var collided := false
            for other in placed:
                if candidate.grow(3.0).intersects((other["rect"] as Rect2).grow(3.0)):
                    collided = true
                    break
            if not collided:
                found_placement = true
                break
        if not found_placement and str(entry.get("kind","hp")) != "hp":
            entry["visible"] = false
            answer[index] = entry
            continue
        entry["rect"] = candidate
        entry["visible"] = true
        placed.append(entry)
        # Preserve caller/painter order while using priority for placement.
        answer[index] = entry
    return answer

func layout_combat_text_popups(popups: Array[Dictionary],
        reserved_overlays: Array[Dictionary]) -> Array[Dictionary]:
    # Damage labels keep their real text and event IDs; only their display boxes
    # move. Arrange stable receipt order around HP/name/status boxes.
    var placed_rects: Array[Rect2] = []
    for overlay in reserved_overlays:
        if not bool(overlay.get("visible",true)) or not overlay.has("rect"):
            continue
        placed_rects.append((overlay["rect"] as Rect2).grow(3.0))
    var answer: Array[Dictionary] = []
    answer.resize(popups.size())
    var order: Array[Dictionary] = []
    for i in range(popups.size()):
        order.append({
            "index":i,
            "event_id":int(popups[i].get("event_id",i)),
            "actor_id":str(popups[i].get("actor_id","")),
            "category":str(popups[i].get("category",""))
        })
    order.sort_custom(func(a,b):
        if int(a["event_id"]) != int(b["event_id"]):
            return int(a["event_id"]) < int(b["event_id"])
        if str(a["actor_id"]) != str(b["actor_id"]):
            return str(a["actor_id"]) < str(b["actor_id"])
        if str(a["category"]) != str(b["category"]):
            return str(a["category"]) < str(b["category"])
        return int(a["index"]) < int(b["index"])
    )
    var bounds := stage_rect.grow(-4.0)
    for record in order:
        var index := int(record["index"])
        var entry: Dictionary = popups[index].duplicate()
        var initial: Rect2 = entry["rect"]
        var candidate := initial
        var found_placement := false
        for attempt in range(256):
            candidate = initial
            candidate.position += overlay_candidate_offset(initial.size,attempt)
            candidate.position.x = clampf(candidate.position.x,bounds.position.x,
                bounds.end.x-candidate.size.x)
            candidate.position.y = clampf(candidate.position.y,bounds.position.y,
                bounds.end.y-candidate.size.y)
            var collided := false
            for other in placed_rects:
                if candidate.grow(3.0).intersects(other):
                    collided = true
                    break
            if not collided:
                found_placement = true
                break
        entry["visible"] = found_placement
        if found_placement:
            entry["rect"] = candidate
            placed_rects.append(candidate.grow(3.0))
        answer[index] = entry
    return answer

func _school_tag(actor: Dictionary) -> String:
    var loadout: Array = actor.get("pilot_loadout",[])
    if loadout.has("jx_shaolin_15"):
        return "TL"
    if loadout.has("jx_wudang_159") or loadout.has("jx_wudang_158"):
        return "VD"
    if loadout.has("jx_wudu_63"):
        return "ND"
    if loadout.has("jx_emei_93"):
        return "NM"
    var role := str(actor.get("role",""))
    return {"frontline":"CAN","ranged":"XA","healer":"HOI","mage":"PHAP"}.get(role,"DT")

# Attach provenance-rich display rows from the original encounter source,
# never from combat damage/stats or guessed monster HP. This bridge is not saved.
func set_actor_view_metadata(rows: Dictionary) -> void:
    _actor_view_metadata.clear()
    if battle == null:
        return
    for id in rows:
        var key := str(id)
        if not battle.actors.has(key) or not (rows[id] is Dictionary):
            continue
        var raw: Dictionary = rows[id]
        var entry: Dictionary = {}
        var realm := int(raw.get("realm_index",0))
        var floor_index := int(raw.get("floor_index",0))
        if DiscipleRealmProgressV2.valid_coordinates(realm,floor_index):
            entry["realm_index"] = realm
            entry["floor_index"] = floor_index
        var body_realm := int(raw.get("body_realm_index",0))
        var body_floor := int(raw.get("body_floor_index",0))
        if DiscipleRealmProgressV2.valid_coordinates(body_realm,body_floor):
            entry["body_realm_index"] = body_realm
            entry["body_floor_index"] = body_floor
        var authored := str(raw.get("display_name","")).strip_edges()
        if not authored.is_empty():
            entry["display_name"] = authored.substr(0,32)
        # Preserve validated canonical AS-CHAR visual identity supplied by
        # the existing disciple view producer. No school assignment or Save write.
        if str(battle.actors[key].get("side","")) == "disciple":
            var school := str(raw.get("aschar_school",""))
            var sex := str(raw.get("aschar_sex",""))
            if sex in ["male","female"] and AscharVisualIdentityV1.SCHOOL_IDS.has(school):
                entry["aschar_school"] = school
                entry["aschar_sex"] = sex
        if not entry.is_empty():
            var source_a_key := str(raw.get("source_a_visual_key", ""))
            if source_a_key.is_valid_identifier():
                entry["source_a_visual_key"] = source_a_key
            _actor_view_metadata[key] = entry

# Real recruit's V2 progression can be observed without cloning or writing it.
# No level is fabricated when a fixture/snapshot lacks its source metadata.
func _actor_realm_metadata(actor: Dictionary) -> Dictionary:
    var id := str(actor.get("id",""))
    var row: Dictionary = _actor_view_metadata.get(id,{})
    if row.has("realm_index") and row.has("floor_index"):
        return row
    var linked: Variant = actor.get("linked_disciple",null)
    if linked is DiscipleState and DiscipleRealmProgressV2.progression_ready(linked):
        var progress: Dictionary = linked.v2_realm_progress
        var cultivation: Dictionary = progress.get("cultivation",{})
        var body: Dictionary = progress.get("body",{})
        return {
            "realm_index":int(cultivation.get("realm",0)),
            "floor_index":int(cultivation.get("floor",0)),
            "body_realm_index":int(body.get("realm",0)),
            "body_floor_index":int(body.get("floor",0))
        }
    return {}

func combat_actor_rank_label(actor: Dictionary) -> String:
    var row := _actor_realm_metadata(actor)
    var realm := int(row.get("realm_index",0))
    var floor_index := int(row.get("floor_index",0))
    if not DiscipleRealmProgressV2.valid_coordinates(realm,floor_index):
        return ""
    var name := DiscipleRealmProgressV2.realm_name("cultivation",realm)
    var prefix := ""
    if str(actor.get("side","")) == "monster":
        match str(actor.get("tier","normal")):
            "boss":
                prefix = "BOSS · "
            "elite":
                prefix = "TINH ANH · "
    return prefix+name+" · Tầng "+str(floor_index)

func combat_actor_body_label(actor: Dictionary) -> String:
    var row := _actor_realm_metadata(actor)
    var realm := int(row.get("body_realm_index",0))
    var floor_index := int(row.get("body_floor_index",0))
    if not DiscipleRealmProgressV2.valid_coordinates(realm,floor_index):
        return ""
    return DiscipleRealmProgressV2.realm_name("body",realm)+" · Tầng "+str(floor_index)

# A visible label must originate in the actor or canonical monster catalogue.
# Never invent disciple names from render positions or overlay state.
func combat_actor_label(actor: Dictionary) -> String:
    var source: Dictionary = _actor_view_metadata.get(str(actor.get("id","")),{})
    var authored := str(source.get("display_name",
        actor.get("display_name",actor.get("name","")))).strip_edges()
    if authored.is_empty():
        var linked: Variant = actor.get("linked_disciple",null)
        if linked is DiscipleState:
            authored = str(linked.display_name).strip_edges()
    if _uses_approved_finite() and str(actor.get("side","")) == "monster":
        var exact_species := str(actor.get("species_id",""))
        if MonsterCatalogueV2.SPECIES.has(exact_species):
            return str(MonsterCatalogueV2.SPECIES[exact_species]["name"])
        if MonsterCatalogueV2.R24_ANCHORS.has(exact_species):
            return str(MonsterCatalogueV2.R24_ANCHORS[exact_species]["name"])
    if not authored.is_empty():
        return authored
    if str(actor.get("side","")) == "monster":
        var species_id := str(actor.get("species_id",""))
        if MonsterCatalogueV2.SPECIES.has(species_id):
            return str(MonsterCatalogueV2.SPECIES[species_id]["name"])
        return "Quái"
    return _actor_badge(actor)

# Stable per-actor badge ID; does not assign gameplay identity/role.
func _actor_badge(actor: Dictionary) -> String:
    var tag := _school_tag(actor)
    var actor_id := str(actor.get("id",""))
    var digits := actor_id.substr(maxi(0,actor_id.length()-2),2)
    if digits.is_valid_int():
        return tag + str(int(digits)+1)
    return tag

func _school_color(tag: String) -> Color:
    return {
        "TL":Color(0.96,0.68,0.32), "VD":Color(0.45,0.75,0.98),
        "ND":Color(0.72,0.60,0.98), "NM":Color(0.53,0.91,0.66),
        "CAN":Color(0.94,0.67,0.42), "XA":Color(0.49,0.83,0.88),
        "HOI":Color(0.47,0.91,0.66), "PHAP":Color(0.68,0.70,0.98)
    }.get(tag,Color(0.82,0.86,0.80))

# Attach source FX to the visible character position, not one simulation tick
# ahead of the interpolated sprite. No change to gameplay hit coordinates.
func source_fx_screen_position(cue: Dictionary) -> Vector2:
    var fallback: Vector2 = cue.get("at",Vector2.ZERO)
    var actor_id := str(cue.get("actor_id",""))
    if battle == null or actor_id.is_empty() or not battle.actors.has(actor_id):
        return fallback
    var real_position: Vector2 = battle.actors[actor_id]["position"]
    return point_on_map(visual_position(actor_id,real_position))

# The previous external backdrop probe is intentionally disabled. The real
# current map fallback uses the imported Source A environment assets below.
func _load_private_jx_ground() -> void:
    _jx_private_ground_checked = true

func _draw_private_jx_zone() -> void:
    if _jx_private_ground == null:
        return
    var whole: Vector2 = _jx_private_ground.get_size()
    var zoom := clampf(spectator_zoom(),0.70,2.25)
    # Each stage covers a portion of the larger native JX zone; panning
    # moves the backdrop and actors through the same camera coordinate.
    var visible_x := minf(whole.x,whole.x*0.50/zoom)
    var visible_y := minf(whole.y,visible_x*stage_rect.size.y/stage_rect.size.x)
    var source_units_per_x := whole.x*0.50/_grid_size().x
    var source_units_per_y := (whole.y*0.50)*(stage_rect.size.y/stage_rect.size.x)/_grid_size().y
    var centered := whole*0.5 + Vector2(
        (_camera_center.x-_grid_size().x*0.5)*source_units_per_x,
        (_camera_center.y-_grid_size().y*0.5)*source_units_per_y
    )
    var start := Vector2(
        clampf(centered.x-visible_x*0.5,0.0,whole.x-visible_x),
        clampf(centered.y-visible_y*0.5,0.0,whole.y-visible_y)
    )
    draw_texture_rect_region(_jx_private_ground,stage_rect,
        Rect2(start,Vector2(visible_x,visible_y)))

func _draw_source_a_forest_floor() -> void:
    # Use the wider Source A stone variant, at a lower repeat density. Draw it
    # in world coordinates so pan/zoom moves the floor and props with combat.
    draw_rect(stage_rect,Color(0.57,0.68,0.59,1.0))
    var zoom := spectator_zoom()
    var grid := _grid_size()
    var tile_pixels := SOURCE_A_FLOOR.get_size()*1.75
    var units_per_pixel := Vector2(grid.x/maxf(1.0,stage_rect.size.x),
        grid.y/maxf(1.0,stage_rect.size.y))
    var tile_world := tile_pixels*units_per_pixel
    var tile_screen := tile_pixels*zoom
    var row_step := tile_world.y*0.5
    var row_count := int(ceil(grid.y/maxf(1.0,row_step)))+2
    var column_count := int(ceil(grid.x/maxf(1.0,tile_world.x)))+2
    for row in range(-1,row_count):
        var row_offset := tile_world.x*0.5 if posmod(row,2)==1 else 0.0
        for column in range(-1,column_count):
            var world_at := Vector2(float(column)*tile_world.x+row_offset,
                float(row)*row_step)
            var tile_at := _source_a_floor_point(world_at)
            var tile_rect := Rect2(tile_at,tile_screen)
            if not stage_rect.grow(maxf(tile_screen.x,tile_screen.y)).intersects(tile_rect):
                continue
            draw_texture_rect(SOURCE_A_FLOOR,tile_rect,false,
                Color(0.98,1.0,0.98,0.38))
    # Camera-stable forest floor breaks up the repetitive flat battle
    # backdrop. The helper only draws; it cannot change MapBattleV2 positions,
    # collision, spawn density, skill targeting, loot or SaveService.
    B3CareHuntLandscapeV2.draw_hunt_floor(
        self,stage_rect,_grid_size(),Callable(self,"_source_a_floor_point"),zoom)
    # Sparse, verified Source A vegetation stays at fixed world points.
    var source_trees := [FOREST_A,FOREST_B,FOREST_C]
    var placements := [
        Vector2(0.02,0.12),Vector2(0.22,0.08),Vector2(0.74,0.09),Vector2(0.94,0.14),
        Vector2(0.02,0.68),Vector2(0.12,0.88),Vector2(0.84,0.87),Vector2(0.98,0.68),
        # Additional Source A trees frame the edges, NOT the central 6v5 fight.
        Vector2(0.04,0.40),Vector2(0.96,0.42),
        Vector2(0.39,0.05),Vector2(0.58,0.95)
    ]
    for index in range(placements.size()):
        var source: Texture2D = source_trees[index%source_trees.size()]
        var normalized: Vector2 = placements[index]
        var world_at := normalized*grid
        var at := point_on_map(world_at)
        var width := (76.0 if index%3!=0 else 97.0)*zoom
        var native_size := source.get_size()
        if native_size.x <= 0.0 or native_size.y <= 0.0:
            continue
        var height := minf(145.0,width*native_size.y/native_size.x)
        if stage_rect.grow(height).has_point(at):
            var tree_rect := Rect2(Vector2(at.x-width*0.5,at.y-height),
                Vector2(width,height))
            var overlaps_top_hud := tree_rect.intersects(Rect2(0.0,0.0,1190.0,48.0))
            var overlaps_selection_card := tree_rect.intersects(Rect2(16.0,48.0,360.0,100.0))
            if not overlaps_top_hud and not overlaps_selection_card:
                draw_texture_rect(source,tree_rect,false,Color(0.93,0.96,0.88,0.91))

func _source_a_floor_point(world_position: Vector2) -> Vector2:
    if _biome_world != null:
        return point_on_map(world_position)
    # Like point_on_map, without edge clamping so a tile crossing the world
    # boundary does not collapse onto the same screen pixel.
    var grid := _grid_size()
    var raw := stage_rect.position + Vector2(
        world_position.x/maxf(1.0,grid.x)*stage_rect.size.x,
        world_position.y/maxf(1.0,grid.y)*stage_rect.size.y
    )
    if not enable_spectator_framing or not enable_source_vl_art:
        return raw
    var camera_origin := stage_rect.position + Vector2(
        _camera_center.x/grid.x*stage_rect.size.x,
        _camera_center.y/grid.y*stage_rect.size.y
    )
    return stage_rect.get_center()+(raw-camera_origin)*_camera_zoom

func _draw_source_a_foot_shadow(at: Vector2, art_key: String, clip_name: String,
        facing: Vector2, age: float, art_scale: float, selected: bool) -> void:
    var frame: Dictionary = _source_atlas.frame_region(art_key,clip_name,facing,age)
    var width := 42.0*_actor_draw_zoom()
    if not frame.is_empty():
        var ratio := art_scale*float(frame.get("scale",1.0))
        var source: Rect2 = frame.get("source",Rect2())
        width = maxf(28.0,source.size.x*ratio*0.62)
    var height := maxf(9.0*_actor_draw_zoom(),width*0.25)
    var foot := at+Vector2(0.0,2.0*_actor_draw_zoom())
    draw_set_transform(foot,0.0,Vector2(width*0.5,height*0.5))
    draw_circle(Vector2.ZERO,1.0,Color(0.015,0.025,0.02,0.09))
    draw_circle(Vector2.ZERO,0.78,Color(0.015,0.025,0.02,0.08))
    draw_circle(Vector2.ZERO,0.55,Color(0.015,0.025,0.02,0.07))
    draw_circle(Vector2.ZERO,0.30,Color(0.015,0.025,0.02,0.055))
    if selected:
        draw_circle(Vector2.ZERO,1.24,Color(0.98,0.75,0.29,0.13))
        draw_arc(Vector2.ZERO,1.24,0.0,TAU,32,
            Color(1.0,0.80,0.36,0.88),0.055)
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)

func _draw() -> void:
    if battle == null:
        return
    var foreground: Array[Dictionary] = []
    var foreground_index := 0
    if jxqy2.active:
        var actor_feet: Array[Vector2] = []
        for actor in battle.actors.values():
            # A real lethal impact must remain readable during the death clip.
            actor_feet.append(point_on_map(visual_position(str(actor["id"]),actor["position"])))
        jxqy2.draw_map(self,0,point_on_map,spectator_zoom(),[],stage_rect,logical_from_map)
        for layer in [1,2]:
            foreground.append_array(jxqy2.map_commands(layer,point_on_map,spectator_zoom(),actor_feet,stage_rect,logical_from_map))
        foreground.sort_custom(func(a,b):
            if a["foot"].y != b["foot"].y:
                return a["foot"].y < b["foot"].y
            return int(a["layer"]) < int(b["layer"])
        )
    elif _uses_approved_finite():
        _approved_finite.draw_surface(self,stage_rect,_pk_review_texture if _pk_review_texture!=null else _approved_arrival_texture,_approved_view())
        _draw_biome_arena_boundary()
        _draw_biome_atmosphere()
    elif _biome_viewport!=null and _biome_world!=null:
        draw_texture_rect(_biome_viewport.get_texture(),stage_rect,false)
        _append_biome_foreground_commands(foreground)
        _draw_biome_arena_boundary()
        _draw_biome_atmosphere()
    elif draw_pilot_ground:
        _draw_source_a_forest_floor()
    # Telegraphs are projected onto the SAME world-space positions as actors.
    # Drawing them never changes target hit checks performed in MapBattleV2.
    var scale_x := stage_rect.size.x/_grid_size().x
    var scale_y := stage_rect.size.y/_grid_size().y
    for zone in aoe_warning_geometry():
        if _biome_world != null:
            var points:=PackedVector2Array()
            var center_logical:Vector2=zone["center"]
            var radius_logical:=float(zone["radius"])
            for point_index in range(48):
                var angle:=TAU*float(point_index)/48.0
                points.append(point_on_map(center_logical+Vector2(cos(angle),sin(angle))*radius_logical))
            draw_colored_polygon(points,WARNING)
            var outline:=points.duplicate()
            outline.append(points[0])
            draw_polyline(outline,Color(0.94,0.36,0.26,0.74),1.8,true)
        else:
            var center := point_on_map(zone["center"])
            var radius := Vector2(float(zone["radius"])*scale_x,float(zone["radius"])*scale_y)*spectator_zoom()
            # Slight top-down perspective: warning ellipse is a gameplay cue only.
            draw_set_transform(center,0.0,radius)
            draw_circle(Vector2.ZERO,1.0,WARNING)
            draw_arc(Vector2.ZERO,1.0,0.0,TAU,40,Color(0.94,0.36,0.26,0.74),0.08)
            draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
    preload("res://src/presentation/p3/pve_tactical_overlay_v1.gd").draw_packets(self,point_on_map,battle)
    # Art cues are observations of real V2 casts/hits; draw BELOW actor silhouettes and HP.
    if enable_source_vl_art and not jxqy2.active:
        for cue in _effect_cues:
            var source_kind := str(cue["kind"])
            var ratio := 0.42 if source_kind in [
                "sword_cast","jx_wudang_158_impact","jx_wudu_63_impact"
            ] else 0.66
            var effect_drawn := _effect_atlas.draw_effect(self,source_kind,source_fx_screen_position(cue),
                _frame_clock-float(cue["started"]),ratio*(_actor_draw_zoom() if _uses_approved_finite() else 1.0))
            if effect_drawn and _biome_route_id == "hunt_r02":
                _r02_fx_draws[source_kind] = int(_r02_fx_draws.get(source_kind,0))+1
    var ui_overlays: Array[Dictionary] = []
    var combat_text_overlays: Array[Dictionary] = []
    var arranged_hud_overlays: Array[Dictionary] = []
    var ids: Array = battle.actors.keys()
    # Isometric depth: far-away feet draw first; stable ID tie prevents flicker.
    # Presentation sort only, NEVER affects MapBattleV2 action/target order.
    if enable_source_vl_art:
        ids.sort_custom(func(a,b):
            var logical_a:Vector2=visual_position(str(a),battle.actors[a]["position"])
            var logical_b:Vector2=visual_position(str(b),battle.actors[b]["position"])
            var at_a:Vector2=point_on_map(logical_a) if _biome_world!=null else logical_a
            var at_b:Vector2=point_on_map(logical_b) if _biome_world!=null else logical_b
            # Depth uses actual projected screen Y; this is the same order as
            # the vegetation queue and never changes MapBattleV2 action order.
            if at_a.y != at_b.y:
                return at_a.y < at_b.y
            if at_a.x != at_b.x:
                return at_a.x < at_b.x
            return str(a) < str(b)
        )
    else:
        ids.sort()
    for id in ids:
        var actor: Dictionary = battle.actors[id]
        var at := point_on_map(visual_position(str(id),actor["position"]))
        while foreground_index < foreground.size() and foreground[foreground_index]["foot"].y <= at.y:
            var foreground_command:Dictionary=foreground[foreground_index]
            if str(foreground_command.get("kind",""))=="biome_vegetation":
                _draw_biome_static_item(foreground_command["data"])
            else:
                jxqy2.draw_map_command(self,foreground_command,_actor_draw_zoom())
            foreground_index += 1
        if (jxqy2.active or _uses_approved_finite()) and not stage_rect.grow(100.0).has_point(at):
            continue # Off-screen actors must not stack nameplates at the edge.
        var side := str(actor.get("side",""))
        var alive := float(actor["hp"]) > 0.0
        var tier := str(actor.get("tier","normal"))
        var fill := DISCIPLE_FILL if side == "disciple" else (
            BOSS_FILL if tier == "boss" else (ELITE_FILL if tier == "elite" else ENEMY_FILL)
        )
        if not alive:
            fill = Color(0.42,0.42,0.41,0.36)
        var radius := 10.0 if tier == "boss" else (7.5 if tier == "elite" else 6.0)
        var art_key := ""
        if side == "disciple":
            art_key = "hero"
        elif str(actor.get("species_id","")) in ["thanh_lang","hac_lang","hac_lang_vuong"]:
            art_key = "wolf"
        if enable_source_a_combat_visuals:
            var visual_row: Dictionary = _actor_view_metadata.get(str(id),{})
            var source_a_key := str(visual_row.get("source_a_visual_key",""))
            if not source_a_key.is_empty():
                art_key = source_a_key
        var art_used := false
        var hp_y := -radius-10.0
        var visual_row: Dictionary = _actor_view_metadata.get(str(id),{})
        if side == "disciple" and visual_row.has("aschar_school"):
            var authored_clip := _actor_clip(str(id),alive)
            var school := str(visual_row.get("aschar_school",""))
            var sex := str(visual_row.get("aschar_sex","male"))
            var action := str(authored_clip.get("name","idle"))
            var age := float(authored_clip.get("age",0.0))
            var facing: Vector2 = _facing.get(str(id),Vector2.RIGHT)
            var world_position: Vector2 = visual_position(str(id),actor["position"])
            var screen_facing := point_on_map(world_position+facing)-at
            if screen_facing.length_squared() < 0.001:
                screen_facing = facing
            var cue: Dictionary = _action_cues.get(str(id),{})
            art_used = PveASCharFrameRendererV1.draw_live_v3_actor(self,school,sex,
                action,at,screen_facing,age,0.22*_actor_draw_zoom(),cue)
            if art_used:
                # The pair's maximum measured upward extent is 203 source px.
                hp_y = -87.0*_actor_draw_zoom()
            else:
                art_used = PveASCharFrameRendererV1.draw_actor(self,school,sex,
                    action,at,facing,age,0.22*_actor_draw_zoom())
                if art_used:
                    hp_y = -72.0*_actor_draw_zoom()
        # Shared frame-by-frame monster atlas for the current live common
        # species. The presenter reads its existing action cue; combat position,
        # timing and damage remain owned by MapBattleV2.
        if not art_used and side == "monster":
            var species_id := str(actor.get("species_id",""))
            if _monster_animation_atlas.has_species(species_id):
                var clip := _actor_clip(str(id),alive)
                var world_position: Vector2 = visual_position(str(id),actor["position"])
                var logical_facing: Vector2 = _facing.get(str(id),Vector2.RIGHT)
                var screen_facing := point_on_map(world_position+logical_facing)-at
                var cue: Dictionary = _action_cues.get(str(id),{})
                var frame: Dictionary = _monster_animation_atlas.frame_region(
                    species_id,str(clip.get("name","idle")),screen_facing,
                    float(clip.get("age",0.0)),cue)
                if not frame.is_empty():
                    var source: Rect2 = frame["source"]
                    var anchor: Vector2 = frame["anchor"]
                    var frame_scale := float(frame["scale"])*_actor_draw_zoom()
                    var flip_h := bool(frame.get("flip_h",false))
                    var transform_scale := Vector2(-frame_scale if flip_h else frame_scale,frame_scale)
                    var tint := Color.WHITE
                    draw_set_transform(at,0.0,transform_scale)
                    draw_texture_rect_region(frame["texture"],
                        Rect2(Vector2(-anchor.x,-anchor.y),source.size),source,tint)
                    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
                    hp_y = -anchor.y*frame_scale-10.0
                    art_used = true
        if not art_used and jxqy2.active and (side != "disciple" or str(actor.get("visual_weapon_path","")) == "sword"):
            var clip := _actor_clip(str(id),alive)
            var world_position: Vector2 = visual_position(str(id),actor["position"])
            var facing: Vector2 = _facing.get(str(id),Vector2.RIGHT)
            var pixel_facing := jxqy2.project(world_position+facing)-jxqy2.project(world_position)
            hp_y = jxqy2.draw_actor(self,actor,clip,pixel_facing,at,_actor_draw_zoom())
            art_used = true
        elif not art_used and side != "disciple" and enable_source_vl_art and not jxqy2.active and not art_key.is_empty():
            var clip := _actor_clip(str(id),alive)
            var art_scale := (1.85 if tier == "boss" else (1.12 if art_key == "wolf" else 1.0))*_actor_draw_zoom()
            var source_a_selected := str(id) == source_a_selected_actor_id
            _draw_source_a_foot_shadow(at,art_key,str(clip["name"]),
                _facing.get(str(id),Vector2.RIGHT),float(clip["age"]),art_scale,
                source_a_selected)
            var art_foot := source_art_foot(art_key,str(clip["name"]),
                _facing.get(str(id),Vector2.RIGHT),float(clip["age"]),art_scale,at)
            art_used = _source_atlas.draw_actor(self,art_key,str(clip["name"]),art_foot,
                _facing.get(str(id),Vector2.RIGHT),float(clip["age"]),art_scale)
            if art_used:
                hp_y = _hp_bar_y(art_key,str(clip["name"]),_facing.get(str(id),Vector2.RIGHT),
                    float(clip["age"]),art_scale,radius)
        if _biome_route_id == "hunt_r02":
            var receipt_key := str(id)
            var draw_row: Dictionary = _r02_actor_art_draws.get(receipt_key,{})
            draw_row["side"] = side
            draw_row["species_id"] = str(actor.get("species_id",""))
            draw_row["aschar_school"] = str(visual_row.get("aschar_school",""))
            draw_row["aschar_sex"] = str(visual_row.get("aschar_sex",""))
            var draw_kind := "sprite_frames" if art_used else "fallback_frames"
            draw_row[draw_kind] = int(draw_row.get(draw_kind,0))+1
            _r02_actor_art_draws[receipt_key] = draw_row
        if not art_used:
            draw_circle(at+Vector2(0.0,2.0),(radius+2.0)*_actor_draw_zoom(),BORDER)
            draw_circle(at,radius*_actor_draw_zoom(),fill)
        if tier == "boss" and alive:
            draw_arc(at,maxf(15.0,radius+3.0)*_actor_draw_zoom(),
                0.0,TAU,24,Color(0.94,0.73,0.39,0.85),1.5)
        if enable_source_vl_art and alive:
            var selected_actor := str(id) == source_a_selected_actor_id
            var boss_actor := side == "monster" and tier == "boss"
            if should_show_combat_actor_name(selected_actor,boss_actor):
                # Classic JX nameplate reads above the HP meter; live monster
                # names come from MonsterCatalogueV2, not a cosmetic alias.
                var actor_name := combat_actor_label(actor)
                var name_width := clampf(float(actor_name.length())*9.0+16.0,72.0,180.0)
                var name_tint := _school_color(_school_tag(actor)) if side == "disciple" else (
                    Color(1.0,0.77,0.37) if tier == "boss" else Color(1.0,0.85,0.72))
                if selected_actor:
                    name_tint = Color(1.0,0.88,0.46)
                ui_overlays.append({
                    "kind":"name",
                    "rect":Rect2(at+Vector2(-name_width*0.5,hp_y-24.0),
                        Vector2(name_width,20.0)),
                    "text":actor_name,"fill":name_tint,"selected":selected_actor
                })
            var rank := combat_actor_rank_label(actor)
            if not _uses_approved_finite() and not compact_source_a_actor_overlays and not rank.is_empty() and not jxqy2.active:
                var rank_width := clampf(float(rank.length())*6.0+12.0,72.0,194.0)
                ui_overlays.append({
                    "kind":"rank",
                    "rect":Rect2(at+Vector2(-rank_width*0.5,hp_y-41.0),
                        Vector2(rank_width,14.0)),
                    "text":rank,"fill":Color(0.86,0.88,0.76)
                })
            # Statuses derive from currently active effects/guards, never a
            # guessed VFX duration. Keep no more than two tags visible in 6v5.
            var s1_tags := active_s1_combat_status_tags(actor)
            if (not _uses_approved_finite() and not compact_source_a_actor_overlays) or (not s1_tags.is_empty() and (not _uses_approved_finite() or selected_actor or boss_actor)):
                var tags := active_combat_status_tags(actor)
                for status_index in range(mini(tags.size(),2)):
                    ui_overlays.append({
                        "kind":"status","rect":Rect2(
                            at+Vector2(-24.0+float(status_index)*51.0,40.0),
                            Vector2(48.0,19.0)),
                        "text":tags[status_index],"fill":Color(0.95,0.94,0.70)
                    })

        var health := clampf(float(actor["hp"])/maxf(1.0,float(actor["max_hp"])),0.0,1.0)
        var bar_width := 60.0 if tier == "boss" else (48.0 if art_used else 22.0)
        var bar_height := 7.0 if tier == "boss" else (6.0 if art_used else 4.0)
        if jxqy2.active:
            bar_width = 94.0 if tier == "boss" else 76.0
            bar_height = 9.0
        var bar := Rect2(at+Vector2(-bar_width*0.5,hp_y),Vector2(bar_width,bar_height))
        if _uses_approved_finite() and stage_rect.size.x>=720.0 and stage_rect.size.y>=400.0:
            # Party and enemy HP are kept individually in screen-space roster.
            # Only selected/Boss has an anchored overhead label; never scatter
            # unrelated HP bars over the group or move authoritative feet.
            if alive and (str(id)==source_a_selected_actor_id or tier=="boss"):
                ui_overlays.append({"kind":"hp","rect":bar,"ratio":health,"monster":side=="monster","fill":HP_GOOD if side=="disciple" else HP_ENEMY})
        elif enable_source_vl_art and alive:
            # Bars are drawn after ALL sprites, preventing near-actor occlusion.
            ui_overlays.append({"kind":"hp","rect":bar,"ratio":health,
                "monster":side == "monster",
                "fill":HP_GOOD if side == "disciple" else HP_ENEMY})
        else:
            draw_rect(bar,HP_BG)
            draw_rect(Rect2(bar.position,Vector2(bar.size.x*health,bar.size.y)),
                HP_GOOD if side == "disciple" else HP_ENEMY)
        if enable_source_vl_art and not jxqy2.active and _impact_cues.has(str(id)):
            var passed := _frame_clock-float(_impact_cues[str(id)])
            if passed >= 0.0 and passed < 0.30:
                draw_arc(at,13.0+passed*35.0,0.0,TAU,24,
                    Color(1.0,0.80,0.40,0.88*(1.0-passed/0.30)),2.0)

    if jxqy2.active:
        var render_positions: Dictionary = {}
        for actor in battle.actors.values():
            var visible_position := visual_position(str(actor["id"]),actor["position"])
            render_positions[str(actor["id"])] = visible_position
        while foreground_index < foreground.size():
            jxqy2.draw_map_command(self,foreground[foreground_index],spectator_zoom())
            foreground_index += 1
        jxqy2.draw_effects(self,point_on_map,_frame_clock,battle,spectator_zoom(),render_positions)
        var skill_stage := jxqy2.observed_skill_stage(_frame_clock)
        if not skill_stage.is_empty():
            var badge := Rect2(stage_rect.position+Vector2(14,stage_rect.size.y-42),Vector2(390,30))
            draw_rect(badge,Color(0.025,0.055,0.09,0.94))
            draw_string(ThemeDB.fallback_font,badge.position+Vector2(10,21),skill_stage,HORIZONTAL_ALIGNMENT_LEFT,370,17,Color(1,0.89,0.55))
    elif _biome_world != null:
        while foreground_index < foreground.size():
            _draw_biome_static_item(foreground[foreground_index]["data"])
            foreground_index += 1
    if enable_source_vl_art:
        # Capture the transient receipt labels, then run them through the same
        # deterministic screen-space collision pass as the HUD boxes.
        if enable_combat_text:
            for popup in _combat_text:
                var age := _frame_clock-float(popup["started"])
                if age < 0.0 or age > COMBAT_TEXT_SECONDS:
                    continue
                var actor_id := str(popup["actor_id"])
                if not battle.actors.has(actor_id):
                    continue
                var target: Dictionary = battle.actors[actor_id]
                var origin: Vector2 = popup.get("world_origin",
                    visual_position(actor_id,target["position"]))
                var point := point_on_map(origin)
                # The receipt sequence chooses a stable starting lane only.
                # Collision layout may fan labels out without changing events.
                var lane := int(popup["event_id"]) % 7
                var position := point+Vector2(
                    float(lane-3)*58.0,-44.0-age*38.0)
                var category := str(popup["category"])
                var text_value := str(popup["label"])
                var size := (24 if category == "crit" else 20) if jxqy2.active else (16 if category == "crit" else 13)
                var width := minf(stage_rect.size.x-8.0,
                    maxf(52.0,float(text_value.length())*float(size)*0.67+10.0))
                position.x = clampf(position.x-width*0.5,
                    stage_rect.position.x,stage_rect.end.x-width)
                position.y = clampf(position.y,
                    stage_rect.position.y+2.0,stage_rect.end.y-float(size)-11.0)
                var fade := clampf((COMBAT_TEXT_SECONDS-age)/0.25,0.0,1.0)
                combat_text_overlays.append({
                    "kind":"damage_text",
                    "rect":Rect2(position,Vector2(width,float(size)+9.0)),
                    "event_id":int(popup["event_id"]),
                    "actor_id":actor_id,
                    "category":category,
                    "text":text_value,
                    "size":size,
                    "fade":fade
                })
        arranged_hud_overlays = layout_hp_overlays(ui_overlays)
        var arranged_text_overlays := layout_combat_text_popups(
            combat_text_overlays,arranged_hud_overlays)
        # Combat numbers remain beneath the readable HP/name/status HUD.
        for text_value in arranged_text_overlays:
            if not bool(text_value.get("visible",false)):
                continue
            var text_rect: Rect2 = text_value["rect"]
            var font_size := int(text_value["size"])
            var fade := float(text_value["fade"])
            var text_at := text_rect.position+Vector2(4.0,float(font_size)+2.0)
            var tint := _combat_feedback_color(str(text_value["category"]))
            tint.a = fade
            draw_string_outline(ThemeDB.fallback_font,text_at,
                str(text_value["text"]),HORIZONTAL_ALIGNMENT_CENTER,
                text_rect.size.x-8.0,font_size,2,
                Color(0.015,0.015,0.012,0.95*fade))
            draw_string(ThemeDB.fallback_font,text_at,
                str(text_value["text"]),HORIZONTAL_ALIGNMENT_CENTER,
                text_rect.size.x-8.0,font_size,tint)

        # LAST pass: front-row sprites and FX cannot hide role/HP labels.
        # Moving UI boxes is permitted; sprite feet / battle target positions stay exact.
        for overlay_value in arranged_hud_overlays:
            var overlay: Dictionary = overlay_value
            if not bool(overlay.get("visible",true)):
                continue
            var bounds: Rect2 = overlay["rect"]
            var kind := str(overlay.get("kind","hp"))
            if kind == "hp":
                draw_rect(bounds.grow(2.0),Color(0.015,0.025,0.035,0.95))
                draw_rect(bounds,HP_BG)
                var hp_ratio := clampf(float(overlay["ratio"]),0.0,1.0)
                if hp_ratio > 0.0 and bool(overlay.get("monster",false)) and JX_HP_STRIP != null:
                    # Source strip pixels, cropped by real authoritative HP.
                    draw_texture_rect_region(JX_HP_STRIP,
                        Rect2(bounds.position,Vector2(bounds.size.x*hp_ratio,bounds.size.y)),
                        Rect2(Vector2.ZERO,Vector2(float(JX_HP_STRIP.get_width())*hp_ratio,
                            float(JX_HP_STRIP.get_height()))))
                else:
                    draw_rect(Rect2(bounds.position,
                        Vector2(bounds.size.x*hp_ratio,bounds.size.y)),
                        overlay["fill"])
            else:
                if kind == "name" and bool(overlay.get("selected",false)):
                    draw_rect(bounds.grow(3.0),Color(1.0,0.73,0.25,0.96))
                    draw_rect(bounds,Color(0.035,0.055,0.045,0.98))
                if (jxqy2.active and kind == "name") or (kind != "name" and kind != "rank"):
                    draw_rect(bounds,Color(0.035,0.065,0.07,0.94))
                var text_size := 16 if jxqy2.active and kind == "name" else (11 if kind in ["name","rank"] else 12)
                var baseline := bounds.position+Vector2(2.0,
                    16.0 if jxqy2.active and kind == "name" else (12.0 if kind in ["name","rank"] else 14.5))
                draw_string_outline(ThemeDB.fallback_font,baseline,
                    str(overlay["text"]),HORIZONTAL_ALIGNMENT_CENTER,
                    bounds.size.x-4.0,text_size,2,Color(0.025,0.035,0.025,0.96))
                draw_string(ThemeDB.fallback_font,baseline,
                    str(overlay["text"]),HORIZONTAL_ALIGNMENT_CENTER,
                    bounds.size.x-4.0,text_size,overlay["fill"])
    if _biome_world != null:
        _draw_biome_hud()

func _capture_biome_spawn_positions(session: MapBattleV2) -> void:
    _biome_spawn_positions={"disciple":[],"monster":[]}
    if session==null:
        return
    for raw_actor in session.actors.values():
        var actor:Dictionary=raw_actor
        var side:=str(actor.get("side",""))
        if side in ["disciple","monster"]:
            (_biome_spawn_positions[side] as Array).append(actor.get("position",Vector2.ZERO))

func _begin_biome_intro(encounter_id: String, force: bool=false) -> void:
    if _biome_world==null:
        return
    if not force and encounter_id==_biome_intro_encounter_id:
        return
    _biome_intro_encounter_id=encounter_id
    _biome_intro_elapsed=0.0
    _biome_intro_factor=0.84
    _biome_intro_active=true
    _biome_view_zoom=-1.0

func _biome_chapter_label() -> String:
    if _biome_realm<=10:
        return "NHÂN GIỚI"
    if _biome_realm<=20:
        return "TIÊN GIỚI"
    return "THẦN GIỚI"

func _biome_chapter_color() -> Color:
    if _biome_realm<=10:
        return Color(0.60,0.79,0.55,1.0)
    if _biome_realm<=20:
        return Color(0.52,0.78,0.88,1.0)
    return Color(0.91,0.73,0.43,1.0)

func _biome_atmosphere_style() -> String:
    match _biome_realm:
        2,11,21:
            return "mist"
        3,15,26:
            return "water"
        4,24,27:
            return "dust"
        5,29:
            return "embers"
        6,10,19,25:
            return "ash"
        7:
            return "blood"
        8,13:
            return "wind"
        9,12,16,20,22,30:
            return "lantern"
        14:
            return "snow"
        17:
            return "storm"
        18:
            return "bone"
        23,28:
            return "astral"
    return "wind"

func _biome_atmosphere_color() -> Color:
    match _biome_atmosphere_style():
        "mist":
            return Color(0.70,0.85,0.88,0.20)
        "water":
            return Color(0.52,0.82,0.94,0.20)
        "dust":
            return Color(0.79,0.72,0.52,0.20)
        "embers":
            return Color(1.0,0.38,0.10,0.24)
        "ash":
            return Color(0.76,0.77,0.73,0.18)
        "blood":
            return Color(0.78,0.24,0.20,0.18)
        "wind":
            return Color(0.78,0.87,0.84,0.16)
        "lantern":
            return Color(1.0,0.78,0.42,0.20)
        "snow":
            return Color(0.80,0.92,1.0,0.26)
        "storm":
            return Color(0.58,0.72,1.0,0.20)
        "bone":
            return Color(0.83,0.81,0.70,0.18)
        "astral":
            return Color(0.70,0.61,1.0,0.20)
    return Color(0.78,0.87,0.84,0.16)

func _append_biome_foreground_commands(queue: Array[Dictionary]) -> void:
    if _biome_world==null:
        return
    _biome_world._ensure_pve_static_draw_queue()
    _biome_foreground_count=0
    var camera:Camera2D=_biome_world.camera
    var zoom:=camera.zoom.x
    for entry in _biome_world.pve_static_draw_queue:
        if str(entry.get("kind",""))!="vegetation":
            continue
        var item:Dictionary=entry["data"]
        var place:Vector2=item["world"]
        var foot:=stage_rect.get_center()+(place-camera.position)*zoom
        queue.append({"foot":foot,"kind":"biome_vegetation","data":item})
        _biome_foreground_count+=1
    queue.sort_custom(func(a:Dictionary,b:Dictionary)->bool:
        if not is_equal_approx(float(a["foot"].y),float(b["foot"].y)):
            return float(a["foot"].y)<float(b["foot"].y)
        return str(a["data"].get("direct_kind",""))<str(b["data"].get("direct_kind",""))
    )

func _draw_biome_static_item(item: Dictionary) -> void:
    if _biome_world==null:
        return
    var texture:Texture2D=item.get("texture") as Texture2D
    if texture==null:
        return
    var camera:Camera2D=_biome_world.camera
    var zoom:=camera.zoom.x
    var place:Vector2=item["world"]
    var scaled:=texture.get_size()*float(item.get("scale",1.0))
    var pivot:Vector2=item.get("direct_anchor",Vector2(0.5,0.94))
    var screen_place:=stage_rect.get_center()+(place-camera.position)*zoom
    var screen_scaled:=scaled*zoom
    var cell:Vector2i=item.get("cell",Vector2i.ZERO)
    var depth:=clampf(float(cell.x+cell.y)/float(SectIsometricWorldV1.GRID.x+SectIsometricWorldV1.GRID.y),0.0,1.0)
    var tint:=Color(0.84,0.92,0.96,1.0).lerp(Color(1.0,0.99,0.91,1.0),smoothstep(0.08,0.92,depth))
    if _biome_world._pve_is_golden():
        var grade:=Color.from_string(str(_biome_profile.get("grade","ffffff")),Color.WHITE)
        var art_id:=str(item.get("direct_kind",""))
        var hero:=false
        for raw in _biome_profile.get("golden_landmarks",[]):
            if raw is Array and raw.size()>=3 and str(raw[0])==art_id and Vector2i(int(raw[1]),int(raw[2]))==cell:
                hero=true
                break
        var muted:=Color.WHITE.lerp(grade,0.12 if hero else 0.32)
        tint=Color(tint.r*muted.r,tint.g*muted.g,tint.b*muted.b,tint.a)
    var mirror_h:=_biome_world.is_pve_open_field() and _biome_world._pve_uses_premium_cave() and bool(item.get("flip_h",false))
    if mirror_h:
        draw_set_transform(screen_place,0.0,Vector2(-1.0,1.0))
        draw_texture_rect(texture,Rect2(-screen_scaled*pivot,screen_scaled),false,tint)
        draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
    else:
        draw_texture_rect(texture,Rect2(screen_place-screen_scaled*pivot,screen_scaled),false,tint)

func _draw_biome_arena_boundary() -> void:
    if _biome_world==null:
        return
    var grid:=_grid_size()
    var points:=PackedVector2Array([
        point_on_map(Vector2.ZERO),
        point_on_map(Vector2(grid.x,0.0)),
        point_on_map(grid),
        point_on_map(Vector2(0.0,grid.y))
    ])
    draw_colored_polygon(points,Color(0.22,0.43,0.33,0.045))
    var outline:=points.duplicate()
    outline.append(points[0])
    draw_polyline(outline,Color(0.72,0.84,0.63,0.26),1.35,true)

func _draw_biome_atmosphere() -> void:
    if _biome_world==null or stage_rect.size.x<=0.0 or stage_rect.size.y<=0.0:
        return
    var style:=_biome_atmosphere_style()
    var color:=_biome_atmosphere_color()
    var count:=18 if style in ["snow","mist","lantern","astral"] else 13
    var realm_seed:=_biome_realm*104729
    if style=="mist":
        for band in range(3):
            var y:=stage_rect.position.y+stage_rect.size.y*(0.24+float(band)*0.27)+sin(_frame_clock*0.12+float(band))*10.0
            draw_rect(Rect2(stage_rect.position.x,y,stage_rect.size.x,14.0),Color(color.r,color.g,color.b,0.022))
    for i in range(count):
        var seed:=posmod(realm_seed+i*7919+int(i*i*1543),65521)
        var phase:=fposmod(float(seed)*0.000013+_frame_clock*(0.018+float(seed%7)*0.002),1.0)
        var cross:=fposmod(float(posmod(seed*17,65521))*0.000017+_frame_clock*(0.006+float(seed%5)*0.001),1.0)
        var point:=stage_rect.position+Vector2(phase*stage_rect.size.x,cross*stage_rect.size.y)
        var pulse:=0.55+0.45*sin(_frame_clock*1.7+float(seed)*0.013)
        var tint:=color
        tint.a*=0.28+0.52*pulse
        var radius:=0.8+float(seed%4)*0.30
        match style:
            "snow":
                draw_circle(point,radius+0.5,tint)
                draw_line(point+Vector2(-1.4,-1.4),point+Vector2(1.4,1.4),tint,0.8)
            "embers":
                draw_circle(point,radius,tint)
                draw_line(point,point+Vector2(-2.0,-4.0),tint,1.0)
            "wind":
                draw_line(point,point+Vector2(9.0,2.0),tint,0.9)
            "mist":
                draw_circle(point,2.4+radius,tint)
            "water":
                draw_circle(point,radius,tint)
                draw_line(point+Vector2(-2.0,0.0),point+Vector2(2.0,0.0),tint,0.8)
            "storm":
                draw_line(point,point+Vector2(2.0,-5.0),tint,1.1)
            "lantern","astral":
                draw_circle(point,radius,tint)
                draw_circle(point,radius+2.0,Color(tint.r,tint.g,tint.b,tint.a*0.22))
            "blood":
                draw_circle(point,radius,tint)
                draw_line(point,point+Vector2(0.0,3.0),tint,0.8)
            _:
                draw_circle(point,radius,tint)

func _draw_approved_encounter_roster(font: Font, accent: Color) -> void:
    if not _uses_approved_finite() or battle==null or stage_rect.size.x<720.0 or stage_rect.size.y<400.0:
        return
    # Read-only presentation. Stable ID order; separate labels and true HP from
    # dense silhouettes. Enemy list is not a replacement for monster sprites.
    var ids: Array=battle.actors.keys()
    ids.sort()
    for side in ["disciple","monster"]:
        var rows: Array[Dictionary]=[]
        for actor_id in ids:
            var actor: Dictionary=battle.actors[actor_id]
            if str(actor.get("side",""))==side:
                rows.append(actor)
        if rows.is_empty():
            continue
        var visible_count:=mini(rows.size(),6)
        var panel_w:=188.0
        var start:=stage_rect.position+Vector2(12.0,64.0) if side=="disciple" else Vector2(stage_rect.end.x-panel_w-12.0,stage_rect.position.y+12.0)
        var panel:=Rect2(start,Vector2(panel_w,24.0+visible_count*32.0+(16.0 if rows.size()>visible_count else 0.0)))
        draw_rect(panel,Color(0.018,0.032,0.035,0.88))
        draw_rect(panel,Color(accent.r,accent.g,accent.b,0.55),false,1.0)
        draw_string(font,start+Vector2(8,16),"ĐỘI HÌNH" if side=="disciple" else "ĐỐI THỦ",HORIZONTAL_ALIGNMENT_LEFT,panel_w-16,11,accent)
        for slot in range(visible_count):
            var actor:=rows[slot]
            var row_id:=str(actor.get("id",""))
            var y:=start.y+24.0+slot*32.0
            var health:=clampf(float(actor.get("hp",0.0))/maxf(1.0,float(actor.get("max_hp",1.0))),0.0,1.0)
            var selected:=row_id==source_a_selected_actor_id
            var row_rect:=Rect2(start.x+4.0,y,panel_w-8.0,30.0)
            if selected:
                draw_rect(row_rect,Color(0.32,0.29,0.15,0.62))
            var tint:=Color(0.91,0.94,0.87) if health>0.0 else Color(0.62,0.65,0.63)
            var actor_name:=combat_actor_label(actor)
            draw_string(font,Vector2(start.x+9.0,y+12.0),str(slot+1)+". "+actor_name,HORIZONTAL_ALIGNMENT_LEFT,panel_w-48.0,11,tint)
            var pct:="%d%%"%roundi(health*100.0)
            draw_string(font,Vector2(start.x+panel_w-42.0,y+12.0),pct,HORIZONTAL_ALIGNMENT_RIGHT,33.0,10,tint)
            var bar:=Rect2(start.x+9.0,y+17.0,panel_w-18.0,5.0)
            draw_rect(bar,HP_BG)
            draw_rect(Rect2(bar.position,Vector2(bar.size.x*health,bar.size.y)),HP_GOOD if side=="disciple" else HP_ENEMY)
        if rows.size()>visible_count:
            draw_string(font,start+Vector2(8,panel.size.y-5.0),"+%d mục khác"%(rows.size()-visible_count),HORIZONTAL_ALIGNMENT_LEFT,panel_w-16,10,accent)

func _draw_biome_hud() -> void:
    if _biome_world==null:
        return
    var font:Font=ThemeDB.fallback_font
    var accent:=_biome_chapter_color()
    var title_rect:=Rect2(stage_rect.position+Vector2(12.0,12.0),Vector2(236.0,44.0))
    draw_rect(title_rect,Color(0.018,0.038,0.040,0.88))
    draw_rect(title_rect,Color(accent.r,accent.g,accent.b,0.78),false,1.0)
    var title:="%s  %s" % [_biome_map_id,_biome_map_name]
    draw_string(font,title_rect.position+Vector2(9.0,17.0),title,HORIZONTAL_ALIGNMENT_LEFT,218.0,13,Color(0.96,0.94,0.84,1.0))
    draw_string(font,title_rect.position+Vector2(9.0,34.0),"%s  ·  CHIẾN TRƯỜNG" % _biome_chapter_label(),HORIZONTAL_ALIGNMENT_LEFT,218.0,10,accent)
    _draw_approved_encounter_roster(font,accent)
    var panel:=Rect2(stage_rect.end-Vector2(144.0,104.0),Vector2(132.0,92.0))
    draw_rect(panel,Color(0.014,0.027,0.031,0.86))
    draw_rect(panel,Color(accent.r,accent.g,accent.b,0.58),false,1.0)
    draw_string(font,panel.position+Vector2(7.0,13.0),"CHIẾN TRƯỜNG",HORIZONTAL_ALIGNMENT_LEFT,118.0,9,Color(0.88,0.91,0.84,0.96))
    var inner:=Rect2(panel.position+Vector2(7.0,20.0),panel.size-Vector2(14.0,27.0))
    draw_rect(inner,Color(0.10,0.16,0.14,0.62))
    draw_rect(inner,Color(0.65,0.72,0.59,0.32),false,1.0)
    var grid:=_grid_size()
    if battle!=null:
        for actor in battle.actors.values():
            var logical:Vector2=actor.get("position",Vector2.ZERO)
            var marker:=inner.position+Vector2(logical.x/grid.x*inner.size.x,logical.y/grid.y*inner.size.y)
            var side:=str(actor.get("side",""))
            var marker_color:=Color(0.42,0.86,0.95,0.95) if side=="disciple" else Color(1.0,0.43,0.30,0.95)
            if float(actor.get("hp",0.0))<=0.0:
                marker_color.a=0.35
            draw_circle(marker,2.2,marker_color)
    for side in ["disciple","monster"]:
        var spawn_rows:Array=_biome_spawn_positions.get(side,[])
        for spawn in spawn_rows:
            var logical:Vector2=spawn
            var marker:=inner.position+Vector2(logical.x/grid.x*inner.size.x,logical.y/grid.y*inner.size.y)
            var ring_color:=Color(0.50,0.89,0.96,0.72) if side=="disciple" else Color(1.0,0.62,0.39,0.72)
            draw_arc(marker,4.0,0.0,TAU,12,ring_color,0.8)
    var visible_size:=grid/maxf(0.55,spectator_zoom()*_biome_intro_factor)
    var visible_rect:=Rect2(
        inner.position+Vector2((_camera_center.x-visible_size.x*0.5)/grid.x*inner.size.x,(_camera_center.y-visible_size.y*0.5)/grid.y*inner.size.y),
        Vector2(visible_size.x/grid.x*inner.size.x,visible_size.y/grid.y*inner.size.y)
    )
    draw_rect(visible_rect,Color(0.98,0.88,0.58,0.72),false,0.8)
    if _biome_intro_active:
        var intro_t:=clampf(_biome_intro_elapsed/BIOME_INTRO_SECONDS,0.0,1.0)
        var alpha:=1.0-smoothstep(0.40,1.0,intro_t)
        if _approved_arrival_texture!=null:
            APPROVED_REALM_ART.draw_card(self,stage_rect,_approved_arrival_texture,_biome_map_name,"%s  ·  %s" % [_biome_chapter_label(),_biome_map_id],alpha,accent)
            return
        var intro_rect:=Rect2(stage_rect.get_center()+Vector2(-176.0,-72.0),Vector2(352.0,58.0))
        draw_rect(intro_rect,Color(0.012,0.026,0.030,0.88*alpha))
        draw_rect(intro_rect,Color(accent.r,accent.g,accent.b,0.82*alpha),false,1.2)
        draw_string(font,intro_rect.position+Vector2(0.0,24.0),_biome_map_name,HORIZONTAL_ALIGNMENT_CENTER,intro_rect.size.x,18,Color(0.98,0.94,0.82,alpha))
        draw_string(font,intro_rect.position+Vector2(0.0,43.0),"%s  ·  %s" % [_biome_chapter_label(),_biome_map_id],HORIZONTAL_ALIGNMENT_CENTER,intro_rect.size.x,10,Color(accent.r,accent.g,accent.b,alpha))
