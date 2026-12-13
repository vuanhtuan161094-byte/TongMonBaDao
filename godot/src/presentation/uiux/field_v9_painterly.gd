extends RefCounted
## V9 source-only art bindings. All crop identity and stage decisions are
## read from canonical plots. No production/seed/yield/quality rules here.
const ROOT := "res://art/map01/imperial_native/field_v9/painterly/"
const OLD := "res://art/uiux/field_living_v1/"
const STAGES := "res://art/uiux/field_growth_v2/"
# LD06: CI434 verified all 16 imported regions, registry/stage mappings,
# and six actual stage bindings. Enable the complete coherent life-cycle;
# preserve original V9 and SVG fallback, including explicit override 0.
const BOTANICAL_LIVE_KEYS := ["seed","nursery","grain_sprout","grain_leaf","lily_sprout","lily_leaf","shrub_sprout","shrub_leaf","root_sprout","root_leaf","tree_sprout","tree_leaf","tree_fruit","tree_regrow","tree_spent","grain_mature"]
const BOTANICAL_ATLAS := "res://art/uiux/field_growth_v3/field_botanical_v3.png"
const BOTANICAL_SHA256 := "ddf6c93481b24bb540efc02ce0f56ef0c28dc44295bea57c9ce40addd249789c"
const BOTANICAL_REGIONS := {"seed":[58,70,139,115],"nursery":[266,38,236,179],"grain_sprout":[561,24,157,208],"grain_leaf":[778,0,235,255],"lily_sprout":[47,315,161,138],"lily_leaf":[266,272,236,224],"shrub_sprout":[574,301,132,166],"shrub_leaf":[778,275,236,218],"root_sprout":[35,558,186,163],"root_leaf":[266,531,236,217],"tree_sprout":[554,540,172,200],"tree_leaf":[783,512,226,255],"tree_fruit":[10,776,236,239],"tree_regrow":[266,775,236,241],"tree_spent":[522,772,236,248],"grain_mature":[786,768,219,255]}
static var botanical_regions: Dictionary={}

static func botanical_candidate_enabled() -> bool:
    return OS.get_environment("TMB_FIELD_BOTANICAL_ART_CANDIDATE")!="0"

static func _botanical_key_enabled(key: String) -> bool:
    var override:=OS.get_environment("TMB_FIELD_BOTANICAL_ART_CANDIDATE")
    return override!="0" and (override=="1" or key in BOTANICAL_LIVE_KEYS)

static func botanical_key(crop: String,stage: String) -> String:
    if not SOURCES.has(crop) and crop not in GRAINS:
        return ""
    var key: String=""
    if stage in ["seed","nursery"]:
        key=stage
    elif stage in ["sprout","leaf"]:
        key=growth_family(crop)+"_"+stage
    elif is_tree(crop):
        key=str({"mature":"tree_fruit","regrow":"tree_regrow","spent":"tree_spent"}.get(stage,""))
    elif crop=="linh_coc" and stage=="mature":
        # Keep the distinct Ngoc Tuy grain identity and medicinal mature art.
        key="grain_mature"
    return key if _botanical_key_enabled(key) else ""

static func botanical_texture(key: String) -> Texture2D:
    if not _botanical_key_enabled(key) or not BOTANICAL_REGIONS.has(key):
        return null
    if not botanical_regions.has(key):
        var atlas:=get_texture(BOTANICAL_ATLAS)
        if atlas==null or atlas.get_size()!=Vector2(1024,1024):
            return null
        var coords: Array=BOTANICAL_REGIONS[key]
        var region:=AtlasTexture.new()
        region.atlas=atlas
        region.region=Rect2(float(coords[0]),float(coords[1]),float(coords[2]),float(coords[3]))
        region.filter_clip=true
        botanical_regions[key]=region
    return botanical_regions[key] as Texture2D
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
    var candidate:=botanical_texture(botanical_key(crop,stage))
    if candidate!=null:
        return candidate
    var path:=stage_path(crop,stage)
    if not path.is_empty():
        var tex:=get_texture(path)
        if tex!=null:
            return tex
    return texture_for(crop) if plant_stage(stage) else null

static func stage_source(crop: String,stage: String) -> String:
    var key:=botanical_key(crop,stage)
    if botanical_texture(key)!=null:
        return "growth_v3:"+key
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
    if phase=="v3_special_grow":
        if int(plot.get("v3_special",{}).get("count",0))>0:
            # A living mature tree in its next fruit interval is not ripe.
            return "regrow" if botanical_candidate_enabled() and is_tree(str(plot.get("crop_id",""))) else "mature"
        if botanical_candidate_enabled() and is_tree(str(plot.get("crop_id",""))):
            return "sprout" if fraction<0.34 else "leaf"
    return "sprout" if fraction<0.34 else ("leaf" if fraction<0.80 else "mature")

static func plant_stage(stage: String) -> bool:
    return stage in ["seed","nursery","sprout","leaf","mature","regrow","spent"]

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
        return Vector2i(2,2) if stage in ["mature","regrow","spent"] else Vector2i(2,1)
    if is_large_root(crop):
        return Vector2i(4,3) if stage in ["leaf","mature","spent"] else Vector2i(3,2)
    return Vector2i(5,4) if stage in ["leaf","mature"] else (Vector2i(4,3) if stage=="sprout" else Vector2i(3,3))

static func map_width(crop: String,stage: String) -> float:
    var width:=float({"seed":13,"nursery":17,"sprout":24,"leaf":34,"mature":43,"regrow":43,"spent":43}.get(stage,24))
    if botanical_texture(botanical_key(crop,stage))!=null:
        width=float({"seed":17,"nursery":24,"sprout":30,"leaf":39,"mature":43,"regrow":43,"spent":43}.get(stage,24))
        if is_tree(crop):
            width*=float({"seed":1.0,"nursery":1.0,"sprout":1.15,"leaf":1.6,"mature":1.9,"regrow":1.9,"spent":1.9}.get(stage,1.0))
        elif is_large_root(crop) and stage not in ["seed","nursery"]:
            width*=1.12
        return width
    if is_tree(crop):
        width*=1.9
    elif is_large_root(crop):
        width*=1.20
    return width

static func plant_rect(tex: Texture2D,base: Vector2,width: float) -> Rect2:
    var extent:=Vector2(width,width*tex.get_height()/maxf(1.0,tex.get_width()))
    return Rect2(base-Vector2(extent.x*0.5,extent.y*0.91),extent)
