extends RefCounted
## Presentation-only profile of the real paid job. The approved AT13 body
## cels and foot pivot remain unchanged. Props are new, decorative, discrete
## SVG cels; they never grant seed, output, water, Qi or work.
const PROPS_PATH := "res://art/uiux/field_growth_v2/work_props.svg"
static var _props_texture: Texture2D
# Ten independent occupational clips, 40 authored body cels, one facing.
# Preserve all approved AT13 originals. CI434 verified all ten paid native
# occupations; all are live by default, with explicit original fallback.
# No new simulation event or asset overwrite.
const BODY_ROOT := "res://art/map01/at13/03_linh_thuc/"
const BODY_ROWS := ["sow","harvest_leaf","harvest_root","harvest_fruit","harvest_grain","nursery","survey","soil","qi_branch","rejuvenate"]
const BODY_LIVE_ROWS := ["sow","harvest_leaf","harvest_root","harvest_fruit","harvest_grain","nursery","survey","soil","qi_branch","rejuvenate"]
const BODY_GROUPS := {
    "v1":["sow","harvest_leaf","harvest_root","harvest_fruit"],
    "v2a":["harvest_grain","nursery","survey"],
    "v2b":["soil","qi_branch","rejuvenate"]
}
const BODY_FILES := {
    "v1":"field_work_candidate_v1.png",
    "v2a":"field_work_candidate_v2a.png",
    "v2b":"field_work_candidate_v2b.png"
}
const BODY_SHA256 := {
    "v1":"125a1e8517a5ed0b49ee86766dd9021a1a1d9a62a9c8f445c21be834606fa3c0",
    "v2a":"06b444231d9db9965b75b91bea288ea1f8526aec7ae808573fb32ea992fb9733",
    "v2b":"89b4d4ee37625bdc0d21a7a4a60e14a792da1624f9535da7b1ffbaff3397b912"
}
const BODY_TIMINGS := {
    "sow":[220,190,360,350],
    "harvest_leaf":[210,300,280,370],
    "harvest_root":[240,330,320,400],
    "harvest_fruit":[260,360,300,350],
    "harvest_grain":[190,280,280,400],
    "nursery":[220,300,320,500],
    "survey":[280,320,350,470],
    "soil":[210,220,230,400],
    "qi_branch":[280,350,390,430],
    "rejuvenate":[260,330,350,360]
}
static var _body_candidates: Dictionary={}

static func body_candidate_enabled() -> bool:
    return OS.get_environment("TMB_FIELD_WORKER_ART_CANDIDATE")=="1"

static func body_atlas_id(key: String) -> String:
    for id in BODY_GROUPS:
        if key in BODY_GROUPS[id]:
            return str(id)
    return ""

static func body_candidate_texture(key: String) -> Texture2D:
    var review_override:=OS.get_environment("TMB_FIELD_WORKER_ART_CANDIDATE")
    if review_override=="0" or (review_override!="1" and key not in BODY_LIVE_ROWS):
        return null
    var id:=body_atlas_id(key)
    if id.is_empty():
        return null
    if not _body_candidates.has(id):
        var path:=BODY_ROOT+str(BODY_FILES[id])
        if not ResourceLoader.exists(path,"Texture2D"):
            return null
        var tex:=load(path) as Texture2D
        var expected:=Vector2(1024,256*BODY_GROUPS[id].size())
        if tex==null or tex.get_size()!=expected:
            return null
        _body_candidates[id]=tex
    return _body_candidates[id] as Texture2D

static func body_source(key: String) -> String:
    return "field_worker_candidate_"+body_atlas_id(key)+":"+key if body_candidate_texture(key)!=null else "at13_work_original"

static func body_rect(key: String,frame: int) -> Rect2:
    var id:=body_atlas_id(key)
    if id.is_empty():
        return Rect2()
    var row: int=BODY_GROUPS[id].find(key)
    return Rect2(Vector2(clampi(frame,0,3),row)*256.0,Vector2.ONE*256.0)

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
