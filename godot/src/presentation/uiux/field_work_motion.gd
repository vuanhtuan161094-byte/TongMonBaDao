extends RefCounted
## Presentation-only profile of the real paid job. The approved AT13 body
## cels and foot pivot remain unchanged. Props are new, decorative, discrete
## SVG cels; they never grant seed, output, water, Qi or work.
const PROPS_PATH := "res://art/uiux/field_growth_v2/work_props.svg"
static var _props_texture: Texture2D
# LD05 independent illustrated review asset. Default gameplay retains AT13;
# only the explicit native review may select these four new action rows.
const BODY_CANDIDATE_PATH := "res://art/map01/at13/03_linh_thuc/field_work_candidate_v1.png"
const BODY_ROWS := ["sow","harvest_leaf","harvest_root","harvest_fruit"]
const BODY_TIMINGS := {
    "sow":[220,190,360,350],
    "harvest_leaf":[210,300,280,370],
    "harvest_root":[240,330,320,400],
    "harvest_fruit":[260,360,300,350]
}
static var _body_candidate: Texture2D

static func body_candidate_enabled() -> bool:
    return OS.get_environment("TMB_FIELD_WORKER_ART_CANDIDATE")=="1"

static func body_candidate_texture(key: String) -> Texture2D:
    if not body_candidate_enabled() or key not in BODY_ROWS:
        return null
    if _body_candidate==null and ResourceLoader.exists(BODY_CANDIDATE_PATH,"Texture2D"):
        var tex:=load(BODY_CANDIDATE_PATH) as Texture2D
        if tex!=null and tex.get_size()==Vector2(1024,1024):
            _body_candidate=tex
    return _body_candidate

static func body_source(key: String) -> String:
    return "field_worker_candidate_v1:"+key if body_candidate_texture(key)!=null else "at13_work_original"

static func body_rect(key: String,frame: int) -> Rect2:
    return Rect2(Vector2(clampi(frame,0,3),BODY_ROWS.find(key))*256.0,Vector2.ONE*256.0)

const CELL := 64
const ROWS := ["sow","harvest_grain","harvest_leaf","harvest_root","harvest_fruit","nursery","survey","soil","qi_branch","rejuvenate"]
const TIMINGS := {
    "sow":[150,120,110,90,180,150,130,190],
    "harvest_grain":[170,140,100,100,160,170,150,160],
    "harvest_leaf":[180,140,120,100,160,150,150,160],
    "harvest_root":[180,160,130,100,190,200,160,170],
    "harvest_fruit":[190,140,140,110,170,170,160,190],
    "nursery":[180,140,170,140,170,180,160,200],
    "survey":[200,180,140,140,200,160,180,220],
    "soil":[140,130,110,90,150,140,120,180],
    "qi_branch":[210,170,150,150,200,190,160,220],
    "rejuvenate":[180,150,130,120,180,160,180,200]
}
# The canonical push smoke seeds script classes only, not imported SVGs.
# Pure job/profile/timing logic must compile without the decorative atlas.
# Only presentation requests this texture after editor import. Never cache
# a failed lookup, and never invoke a missing resource loader.
static func props_texture() -> Texture2D:
    if _props_texture==null and ResourceLoader.exists(PROPS_PATH,"Texture2D"):
        _props_texture=load(PROPS_PATH) as Texture2D
    return _props_texture

static func profile(plot: Dictionary) -> String:
    if str(plot.get("status",""))!="growing" or str(plot.get("economy_a_wage_job_id","")).is_empty():
        return ""
    var phase:=str(plot.get("r9_phase",""))
    var action:=str(plot.get("v3_special",{}).get("action","")) if phase=="v3_special_work" else phase
    match action:
        "plant": return "sow"
        "propagate","nursery": return "nursery"
        "survey": return "survey"
        "rejuvenate": return "rejuvenate"
        "v3_project": return "qi_branch" if bool(plot.get("v3_project",{}).get("branch",false)) else "soil"
        "harvest":
            var crop:=str(plot.get("crop_id",""))
            if crop=="thanh_linh_qua":
                return "harvest_fruit"
            if crop in ["linh_coc","ngoc_tuy_linh_coc"]:
                return "harvest_grain"
            if crop in ["huyet_linh_sam","kim_cot_thao","ngoc_linh_thao","huyen_can"]:
                return "harvest_root"
            return "harvest_leaf"
    return ""

static func duration_ms(key: String) -> float:
    var total:=0.0
    for n in TIMINGS.get(key,[]):
        total+=float(n)
    return total

static func frame_at(key: String,ms: float) -> int:
    var total:=duration_ms(key)
    if total<=0.0:
        return 0
    var t:=fposmod(ms,total)
    var frames: Array=TIMINGS[key]
    for i in range(frames.size()):
        t-=float(frames[i])
        if t<0.0:
            return i
    return 7

# Stable presentation phase per admitted job. A rebuilt UI card, a newly
# materialized map actor and the existing actor use the same phase. This
# clock does not advance a simulation tick or grant a production event.
static func frame_for_job(key: String,job_id: String,now_ms: int) -> int:
    if key.is_empty() or job_id.is_empty():
        return 0
    var ms:=float(now_ms+posmod(job_id.hash(),1000))
    if body_candidate_texture(key)!=null:
        var timings: Array=BODY_TIMINGS[key]
        var total:=0.0
        for duration in timings:
            total+=float(duration)
        var t:=fposmod(ms,total)
        for i in range(timings.size()):
            t-=float(timings[i])
            if t<0.0:
                return i
        return 3
    return frame_at(key,ms)

static func source_rect(key: String,frame: int) -> Rect2:
    return Rect2(Vector2(clampi(frame,0,7),ROWS.find(key))*CELL,Vector2.ONE*CELL)
