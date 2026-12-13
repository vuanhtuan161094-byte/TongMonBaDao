extends RefCounted
## KK03: one presentation clock for the existing eight authored mining cels.
## Job identity provides phase offset, not a production event or extra reward.
const QUALITY = preload("res://src/presentation/uiux/sect_quality_visual_v1.gd")
const TIMINGS := [160,155,170,120,100,150,175,230]
const CELL := 256.0
const PIVOT := Vector2(128,236)

static func frame_for_job(job_id: String, now_ms: int) -> int:
    if not QUALITY.effects_enabled or QUALITY.reduced_motion:
        return 0
    var total:=0
    for duration in TIMINGS:
        total+=int(duration)
    var cursor:=posmod(now_ms+posmod(hash(job_id),total),total)
    for i in range(TIMINGS.size()):
        if cursor<int(TIMINGS[i]):
            return i
        cursor-=int(TIMINGS[i])
    return 0

static func source_rect(frame: int) -> Rect2:
    return Rect2(Vector2(posmod(frame,4),floori(float(frame)/4.0))*CELL,Vector2.ONE*CELL)

static func amount_text(job: Dictionary) -> String:
    if int(job.get("v3_output_units",0))>0:
        var scale:=maxi(1,WarehouseSystem.v3_unit_scale(StringName(job.get("resource_id",""))))
        var units:=float(job["v3_output_units"])/float(scale)
        return str(int(units)) if is_equal_approx(units,floorf(units)) else "%.2f"%units
    return str(maxi(0,int(job.get("output_quantity",0))))
