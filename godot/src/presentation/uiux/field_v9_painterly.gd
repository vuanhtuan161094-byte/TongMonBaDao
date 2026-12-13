extends RefCounted
## V9 source-only art bindings. All crop identity and stage decisions are
## read from canonical plots. No production/seed/yield/quality rules here.
const ROOT := "res://art/map01/imperial_native/field_v9/painterly/"
const OLD := "res://art/uiux/field_living_v1/"
const STAGES := "res://art/uiux/field_growth_v2/"
const SOURCES := {
    "thanh_linh_thao":"azure_lily",
    "tu_van_thao":"violet_herb",
    "huyet_linh_sam":"blood_root",
    "kim_cot_thao":"golden_root",
    "tien_tuy_lien":"ruby_lily",
    "ngoc_linh_thao":"jade_root",
    "tu_kim_linh_thao":"violet_gold_herb",
    "thanh_linh_qua":"amber_tree",
    "tu_van_linh_diep":"violet_herb",
    "huyen_can":"lavender_root"
}
const GRAINS := ["linh_coc","ngoc_tuy_linh_coc"]
static var cached: Dictionary = {}
static var icons: Dictionary = {}

static func get_texture(path: String) -> Texture2D:
    if not cached.has(path):
        # Cache successful loads only. Optional source packs may be staged
        # before the scene starts; retain compatible fallback if absent.
        if not ResourceLoader.exists(path,"Texture2D"):
            return null
        cached[path]=load(path)
    return cached[path] as Texture2D

static func source(crop: String) -> String:
    var asset:=str(SOURCES.get(crop,""))
    return asset if not asset.is_empty() and get_texture(ROOT+asset+".png")!=null else ""

static func texture_for(crop: String) -> Texture2D:
    if crop.is_empty() or crop!=crop.get_file():
        return null
    var asset:=source(crop)
    return get_texture(ROOT+asset+".png") if not asset.is_empty() else get_texture(OLD+crop+".svg")

static func source_label(crop: String) -> String:
    var asset:=source(crop)
    if not asset.is_empty():
        return "v9:"+asset
    return "grain_svg:"+crop if crop in GRAINS else ("legacy:"+crop if texture_for(crop)!=null else "")

static func growth_family(crop: String) -> String:
    if crop in GRAINS:
        return "grain"
    if crop=="thanh_linh_qua":
        return "tree"
    if crop in ["tu_van_linh_diep","tu_van_thao","tu_kim_linh_thao"]:
        return "shrub"
    if crop in ["huyet_linh_sam","kim_cot_thao","ngoc_linh_thao","huyen_can"]:
        return "root"
    return "lily"

static func stage_path(crop: String,stage: String) -> String:
    if crop.is_empty() or (not SOURCES.has(crop) and crop not in GRAINS):
        return ""
    if stage in ["seed","nursery"]:
        return STAGES+stage+".svg"
    if stage in ["sprout","leaf"]:
        return STAGES+growth_family(crop)+"_"+stage+".svg"
    return ""

static func stage_texture(crop: String,stage: String) -> Texture2D:
    var path:=stage_path(crop,stage)
    if not path.is_empty():
        var tex:=get_texture(path)
        if tex!=null:
            return tex
    return texture_for(crop) if plant_stage(stage) else null

static func stage_source(crop: String,stage: String) -> String:
    var path:=stage_path(crop,stage)
    if not path.is_empty() and get_texture(path)!=null:
        return "growth_v2:"+path.get_file().get_basename()
    return source_label(crop) if plant_stage(stage) else ""

static func bed() -> Texture2D:
    return get_texture(ROOT+"bed.png")

static func hero() -> Texture2D:
    return get_texture(ROOT+"architecture.png")

static func icon_for(crop: String) -> Texture2D:
    var asset:=source(crop)
    if not asset.is_empty():
        return get_texture(ROOT+"icons/"+asset+".png")
    # Preserve recognizable cereal morphology; do not substitute a flower
    # for a grain crop. Keep existing SVG at icon scale.
    if crop not in GRAINS:
        return null
    if not icons.has(crop):
        var tex:=texture_for(crop)
        if tex==null:
            return null
        var img:=tex.get_image()
        if img==null or img.is_empty():
            return null
        if img.is_compressed() and img.decompress()!=OK:
            return null
        img.resize(32,32,Image.INTERPOLATE_LANCZOS)
        icons[crop]=ImageTexture.create_from_image(img)
    return icons[crop] as Texture2D

static func stage_for(plot: Dictionary, fraction: float) -> String:
    if str(plot.get("status",""))!="growing":
        return "empty"
    var phase:=str(plot.get("r9_phase",""))
    if phase=="v3_project":
        return "soil"
    if phase=="propagate":
        return "nursery"
    if phase=="v3_special_work":
        return str({"survey":"soil","nursery":"nursery","plant":"seed","harvest":"mature","rejuvenate":"spent"}.get(str(plot.get("v3_special",{}).get("action","")),"soil"))
    if phase=="plant":
        return "seed"
    if phase=="v3_special_spent":
        return "spent"
    if phase in ["ready","harvest","v3_special_ready"]:
        return "mature"
    # A perennial's subsequent fruit/leaf interval is not a new seedling.
    # Keep its mature silhouette until the paid rejuvenation completes.
    if phase=="v3_special_grow" and int(plot.get("v3_special",{}).get("count",0))>0:
        return "mature"
    return "sprout" if fraction<0.34 else ("leaf" if fraction<0.80 else "mature")

static func plant_stage(stage: String) -> bool:
    return stage in ["seed","nursery","sprout","leaf","mature","spent"]

static func tint(stage: String) -> Color:
    # Early stages use separate original vector silhouettes.
    match stage:
        "spent": return Color("b2a17d")
    return Color.WHITE

static func is_tree(crop: String) -> bool:
    return crop=="thanh_linh_qua"

static func is_large_root(crop: String) -> bool:
    return crop in ["huyet_linh_sam","kim_cot_thao","ngoc_linh_thao","huyen_can","tu_van_linh_diep"]

static func arrangement(crop: String, stage: String) -> Vector2i:
    if is_tree(crop):
        return Vector2i(2,2) if stage in ["mature","spent"] else Vector2i(2,1)
    if is_large_root(crop):
        return Vector2i(4,3) if stage in ["leaf","mature","spent"] else Vector2i(3,2)
    return Vector2i(5,4) if stage in ["leaf","mature"] else (Vector2i(4,3) if stage=="sprout" else Vector2i(3,3))

static func map_width(crop: String,stage: String) -> float:
    var width:=float({"seed":13,"nursery":17,"sprout":24,"leaf":34,"mature":43,"spent":43}.get(stage,24))
    if is_tree(crop):
        width*=1.9
    elif is_large_root(crop):
        width*=1.20
    return width

static func plant_rect(tex: Texture2D,base: Vector2,width: float) -> Rect2:
    var extent:=Vector2(width,width*tex.get_height()/maxf(1.0,tex.get_width()))
    return Rect2(base-Vector2(extent.x*0.5,extent.y*0.91),extent)
