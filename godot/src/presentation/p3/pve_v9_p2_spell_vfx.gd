extends RefCounted
const ATLASES := {
    "hoa_cau":preload("res://art/pve_v10/hoa_cau_16cel_ai_candidate.png"),
    "han_suong_an":preload("res://art/pve_v9/han_suong_an_12cel.svg")
}
const COLUMNS := {"hoa_cau":4,"han_suong_an":3}
const LIMIT := 32
var _encounter := ""
var _clock := 0.0
var _cues: Dictionary = {}

func reset() -> void:
    _encounter = ""
    _clock = 0.0
    _cues.clear()

func observe(events: Array[Dictionary],battle: MapBattleV2) -> void:
    if battle == null:
        reset()
        return
    if _encounter != battle.encounter_id:
        reset()
        _encounter = battle.encounter_id
        # A newly opened world can receive its first snapshot after combat
        # has already started. The shared event cursor intentionally treats
        # that first snapshot as a no-replay baseline, so recover only casts
        # that still exist in Combat V2's pending queue. Historical receipts
        # from a restored Save never start an old projectile.
        events = _active_pending_cast_events(battle) + events
    for event in events:
        var id := str(event.get("skill_id",""))
        var cast_id := str(event.get("cast_id",""))
        var caster := str(event.get("caster",""))
        var target := str(event.get("target",""))
        var kind := str(event.get("type",""))
        if not ATLASES.has(id) or cast_id.is_empty() or str(event.get("event_id","")).is_empty() or str(event.get("encounter_id","")) != _encounter:
            continue
        if not battle.actors.has(caster) or not battle.actors.has(target):
            continue
        var actor: Dictionary = battle.actors[caster]
        var victim: Dictionary = battle.actors[target]
        if str(actor.get("side","")) != "disciple" or str(victim.get("side","")) != "monster" or not actor.get("skill_loadout",[]).has(id):
            continue
        if kind == "skill_cast":
            if _cues.has(cast_id) or _cues.size() >= LIMIT:
                continue
            var deadline := maxf(0.05,float(event.get("release_at",battle.now))-float(event.get("time",battle.now)))
            _cues[cast_id] = {"cast_id":cast_id,"skill":id,"caster":caster,"target":target,"from":event.get("caster_position",actor.get("position",Vector2.ZERO)),"to":event.get("target_position",victim.get("position",Vector2.ZERO)),"started":_clock,"duration":deadline,"released":false,"released_at":-1.0,"hit":false,"contact_at":-1.0}
        elif _cues.has(cast_id):
            var cue: Dictionary = _cues[cast_id]
            if cue["skill"] != id or cue["caster"] != caster or cue["target"] != target:
                continue
            if kind == "skill_release" and not bool(cue["released"]):
                cue["released"] = true
                cue["released_at"] = _clock
            elif kind in ["skill_hit","v63_skill_hit"] and bool(cue["released"]) \
                    and not bool(cue["hit"]) and float(event.get("damage",0.0)) > 0.0:
                cue["hit"] = true
                cue["contact_at"] = _clock
                cue["to"] = event.get("target_position",victim.get("position",Vector2.ZERO))
            _cues[cast_id] = cue

func _active_pending_cast_events(battle: MapBattleV2) -> Array[Dictionary]:
    var pending_by_cast: Dictionary = {}
    for raw_cast in battle.pending_casts:
        if not (raw_cast is Dictionary):
            continue
        var pending: Dictionary = raw_cast
        var cast_id := str(pending.get("cast_id",""))
        if cast_id.is_empty() or not ATLASES.has(str(pending.get("skill_id",""))):
            continue
        if float(pending.get("ready",battle.now)) <= battle.now:
            continue
        pending_by_cast[cast_id] = pending
    var active_events: Array[Dictionary] = []
    for raw_event in battle.events:
        if not (raw_event is Dictionary):
            continue
        var event: Dictionary = raw_event
        var cast_id := str(event.get("cast_id",""))
        if str(event.get("type","")) != "skill_cast" or not pending_by_cast.has(cast_id):
            continue
        var pending: Dictionary = pending_by_cast[cast_id]
        if str(event.get("event_id","")) != cast_id+"/skill_cast" \
                or str(event.get("encounter_id","")) != battle.encounter_id \
                or str(event.get("skill_id","")) != str(pending.get("skill_id","")) \
                or str(event.get("caster","")) != str(pending.get("caster","")) \
                or str(event.get("target","")) != str(pending.get("target_id","")) \
                or float(event.get("release_at",battle.now)) <= battle.now:
            continue
        active_events.append(event)
    return active_events

func advance(delta: float) -> void:
    _clock += maxf(delta,0.0)
    for key in _cues.keys():
        var cue: Dictionary = _cues[key]
        var hit_faded := bool(cue["hit"]) and _clock-float(cue["contact_at"]) > 0.42
        var stale_released_miss := bool(cue["released"]) and not bool(cue["hit"]) \
            and _clock-float(cue["released_at"]) > 1.0
        var stale_windup := not bool(cue["released"]) \
            and _clock-float(cue["started"]) > float(cue["duration"])+1.0
        if hit_faded or stale_released_miss or stale_windup:
            _cues.erase(key)

func active_count() -> int:
    return _cues.size()

func render_cues(positions: Dictionary,projection: Callable,scale_amount: float = 1.0) -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    for value in _cues.values():
        var cue: Dictionary = value
        var origin: Vector2 = projection.call(positions.get(cue["caster"],cue["from"]))
        var destination: Vector2 = projection.call(cue["to"])
        origin += Vector2(0,-42)*scale_amount
        destination += Vector2(0,-42)*scale_amount
        var at := origin
        var angle := (destination-origin).angle()
        var phase := 0
        var q := 0.0
        var extent := 90.0*scale_amount
        if bool(cue["hit"]):
            var age := _clock-float(cue["contact_at"])
            phase = 2 if age < 0.21 else 3
            q = age/0.21 if phase == 2 else (age-0.21)/0.21
            at = destination
            angle = 0.0
            extent = 134.0*scale_amount
        elif bool(cue["released"]):
            var flight_age := _clock-float(cue["released_at"])
            if flight_age >= 0.18:
                continue
            phase = 1
            q = flight_age/0.18
            at = origin.lerp(destination,q)
            extent = 100.0*scale_amount
        else:
            var progress := clampf((_clock-float(cue["started"]))/float(cue["duration"]),0.0,1.0)
            q = progress
            angle = 0.0
        var atlas: Texture2D = ATLASES[cue["skill"]]
        var columns := int(COLUMNS.get(str(cue["skill"]),3))
        var col := clampi(int(q*float(columns)),0,columns-1)
        var frame_size := Vector2(float(atlas.get_width())/float(columns),float(atlas.get_height())/4.0)
        var size := Vector2.ONE*extent
        var region_position := Vector2(float(col)*frame_size.x,float(phase)*frame_size.y)
        var region := Rect2(region_position,frame_size)
        result.append({"cast_id":str(cue.get("cast_id","")),"texture":atlas,"region":region,
            "center":at,"size":size,"angle":angle,"alpha":1.0-q if phase == 3 else 1.0,
            "phase":phase})
    return result

func draw_on(canvas: CanvasItem,positions: Dictionary,projection: Callable,scale_amount: float = 1.0) -> void:
    for visual in render_cues(positions,projection,scale_amount):
        var atlas: Texture2D = visual["texture"]
        var center: Vector2 = visual["center"]
        var size: Vector2 = visual["size"]
        var region: Rect2 = visual["region"]
        var phase := int(visual["phase"])
        var angle := float(visual["angle"])
        if phase >= 2:
            canvas.draw_set_transform(Vector2.ZERO)
            canvas.draw_texture_rect_region(atlas,Rect2(center-size*0.5,size),region)
        else:
            canvas.draw_set_transform(center,angle)
            canvas.draw_texture_rect_region(atlas,Rect2(-size*0.5,size),region)
        canvas.draw_set_transform(Vector2.ZERO)
