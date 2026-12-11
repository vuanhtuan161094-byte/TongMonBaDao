class_name ResourceRegistry
extends RefCounted

const REALM_PHAM := &"pham"
const REALM_LUYEN_KHI := &"luyen_khi"
const REALM_TRUC_CO := &"truc_co"
const REALM_KIM_DAN := &"kim_dan"

const TAG_CONSTRUCTION_WOOD := &"construction_wood"
const TAG_CONSTRUCTION_MINERAL := &"construction_mineral"
const TAG_BUILDING_COMPONENT := &"building_component"
const TAG_HERB := &"herb"
const TAG_MONSTER_CORE := &"monster_core"
const TAG_TECHNIQUE_MATERIAL := &"technique_material"
const V63_ARCHIVE_CATALOGUE_PATH := "res://data/combat/v63_archive_catalog.json"

# V3 processed stock is a distinct, paid variant of these exact registered raw IDs.
const V3_REFINED_BASES := ["linh_moc","thanh_thiet","ore_r01_c2","forest_r01_wood2","ore_r02_c2","forest_r02_wood","forest_r02_wood2","huyen_thiet"]

static func v3_refined_base(resource_id: StringName) -> String:
    var id := str(resource_id)
    if not id.begins_with("refined:"):
        return ""
    var base := id.trim_prefix("refined:")
    return base if V3_REFINED_BASES.has(base) else ""

# Grades are mutually exclusive stock IDs inside the existing Warehouse.
# The original ID is Q1; no aggregate duplicate or extra inventory exists.
const V3_GRADED_CROPS := ["thanh_linh_thao","linh_coc","tu_van_thao"]
const V3_FIELD_TOOL_IDS := ["tool:herbalism:r1","tool:herbalism:r2","tool:herbalism:r3"]
# Source and consumer contract in the V3 adapter. Special resources never
# enter the legacy protected-gate or automatic ordinary seed catalogue.
const V3_SPECIAL_HERBS := {
    "ngoc_linh_thao":{"name":"Ngọc Linh Thảo","base":"thanh_linh_thao","realm":1,"type":"mutation"},
    "ngoc_tuy_linh_coc":{"name":"Ngọc Tủy Linh Cốc","base":"linh_coc","realm":1,"type":"mutation"},
    "tu_kim_linh_thao":{"name":"Tử Kim Linh Thảo","base":"tu_van_thao","realm":2,"type":"mutation"},
    "thanh_linh_qua":{"name":"Thanh Linh Quả","base":"thanh_linh_thao","realm":1,"type":"perennial"},
    "tu_van_linh_diep":{"name":"Tử Vân Linh Diệp","base":"tu_van_thao","realm":2,"type":"perennial"},
    "huyen_can":{"name":"Huyền Căn","base":"tu_van_thao","realm":3,"type":"perennial"}
}

static func v3_special_base(id: StringName) -> StringName:
    return StringName(V3_SPECIAL_HERBS.get(str(id),{}).get("base",""))

static func v3_graded_crop_base(id: String) -> bool:
    return V3_GRADED_CROPS.has(id) or str(V3_SPECIAL_HERBS.get(id,{}).get("type","")) == "perennial"


static func v3_field_tool_grade(id: StringName) -> int:
    return V3_FIELD_TOOL_IDS.find(str(id))+1


static func v3_crop_grade_id(base: StringName, grade: int) -> StringName:
    if not v3_graded_crop_base(str(base)) or grade < 1 or grade > 4:
        return &""
    return base if grade == 1 else StringName("grade:%s:q%d"%[str(base),grade])

static func v3_crop_grade(resource_id: StringName) -> int:
    var key := str(resource_id)
    if v3_graded_crop_base(key):
        return 1
    var parts := key.split(":")
    if parts.size() == 3 and parts[0] == "grade" and v3_graded_crop_base(parts[1]) and parts[2] in ["q2","q3","q4"]:
        return int(parts[2].substr(1))
    return 0

static func v3_crop_base(resource_id: StringName) -> StringName:
    var grade := v3_crop_grade(resource_id)
    return resource_id if grade == 1 else (StringName(str(resource_id).split(":")[1]) if grade > 1 else &"")

var _v63_definitions: Dictionary = {}

func _init() -> void:
    var file := FileAccess.open(V63_ARCHIVE_CATALOGUE_PATH,FileAccess.READ)
    if file == null:
        return
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if not (parsed is Dictionary) or not (parsed.get("warehouse_items",[]) is Array):
        return
    for item in parsed.warehouse_items:
        if not (item is Dictionary):
            continue
        var id := str(item.get("id",""))
        var kind := str(item.get("kind",""))
        if not id.begins_with("tmb.item.codex.") or not ["codex_manual","codex_fragment"].has(kind):
            continue
        _v63_definitions[id] = {
            "name":str(item.get("name",id)),
            "family":"v63_codex_"+kind,
            "realm_grade":str(item.get("realm_grade","pham")),
            "realm_rank":maxi(int(item.get("realm_rank",0)),0),
            "market_value":0,
            "tags":item.get("tags",[]).duplicate(true)
        }

const DEFINITIONS := {
    "linh_moc": {
        "name": "Linh Mộc",
        "family": "wood",
        "realm_grade": "pham",
        "realm_rank": 0,
        "market_value": 2,
        "tags": ["construction_wood", "crafting_wood"]
    },
    "thanh_thiet": {
        "name": "Thanh Thiết",
        "family": "mineral",
        "realm_grade": "luyen_khi",
        "realm_rank": 1,
        "market_value": 8,
        "tags": ["construction_mineral", "metal", "crafting_metal"]
    },
    # SX-07B: five EXISTING V5.5-D preserved material IDs, not generated V5.6-G placeholders.
    # G values are design reference only, not approved sell/buy prices.
    "ore_r01_c2":{
        "name":"Xích Đồng","family":"mineral","realm_grade":"pham",
        "realm_rank":1,"market_value":10,
        "value_status":"V56_G_PROPOSED_REFERENCE_NOT_TRADEABLE",
        "source_provenance":"V5.5-D_ID_PRESERVED","tags":["construction_mineral","metal","sx07b_source_mine"]
    },
    "forest_r01_wood2":{
        "name":"Thanh Trúc","family":"wood","realm_grade":"pham",
        "realm_rank":1,"market_value":3,
        "value_status":"V56_G_PROPOSED_REFERENCE_NOT_TRADEABLE",
        "source_provenance":"V5.5-D_ID_PRESERVED","tags":["crafting_wood","sx07b_source_forest"]
    },
    "ore_r02_c2":{
        "name":"Trúc Cốt Sa","family":"mineral","realm_grade":"truc_co",
        "realm_rank":2,"market_value":42,
        "value_status":"V56_G_PROPOSED_REFERENCE_NOT_TRADEABLE",
        "source_provenance":"V5.5-D_ID_PRESERVED","tags":["metal","sx07b_source_mine"]
    },
    "forest_r02_wood":{
        "name":"Thanh Trúc Mộc","family":"wood","realm_grade":"truc_co",
        "realm_rank":2,"market_value":8,
        "value_status":"V56_G_PROPOSED_REFERENCE_NOT_TRADEABLE",
        "source_provenance":"V5.5-D_ID_PRESERVED","tags":["crafting_wood","sx07b_source_forest"]
    },
    "forest_r02_wood2":{
        "name":"Lục Văn Sam","family":"wood","realm_grade":"truc_co",
        "realm_rank":2,"market_value":13,
        "value_status":"V56_G_PROPOSED_REFERENCE_NOT_TRADEABLE",
        "source_provenance":"V5.5-D_ID_PRESERVED","tags":["crafting_wood","sx07b_source_forest"]
    },
    "huyen_thiet": {
        "name": "Huyền Thiết",
        "family": "mineral",
        "realm_grade": "truc_co",
        "realm_rank": 2,
        "market_value": 34,
        "tags": ["construction_mineral", "metal", "technique_material"]
    },
    "tinh_lang_bi": {
        "name": "Tinh Lang Bì",
        "family": "beast_material",
        "realm_grade": "luyen_khi",
        "realm_rank": 1,
        "market_value": 10,
        "tags": ["beast_hide", "crafting_leather"]
    },
    "yeu_dan": {
        "name": "Yêu Đan",
        "family": "monster_core",
        "realm_grade": "luyen_khi",
        "realm_rank": 1,
        "market_value": 18,
        "tags": ["monster_core", "alchemy", "technique_material"]
    },
    "linh_tuy": {
        "name": "Linh Tủy",
        "family": "essence",
        "realm_grade": "luyen_khi",
        "realm_rank": 1,
        "market_value": 14,
        "tags": ["essence", "technique_material"]
    },
    "tam_mach_ban": {
        "name": "Tầm Mạch Bàn",
        "family": "building_component",
        "realm_grade": "luyen_khi",
        "realm_rank": 1,
        "market_value": 80,
        "tags": ["building_component", "mine_milestone"]
    },
    "thanh_linh_thao": {
        "name": "Thanh Linh Thảo",
        "family": "herb",
        "realm_grade": "luyen_khi",
        "realm_rank": 1,
        "market_value": 6,
        "tags": ["herb", "alchemy"]
    },
    "tu_khi_dan": {
        "name":"Tụ Khí Đan", "family":"pill", "realm_grade":"luyen_khi",
        "realm_rank":1, "market_value":0,
        "tags":["pill","cultivation","alchemy_product"]
    },
    "hoi_xuan_dan": {
        "name": "Hồi Xuân Đan",
        "family": "pill",
        "realm_grade": "luyen_khi",
        "realm_rank": 1,
        "market_value": 0,
        "tags": ["pill", "healing", "alchemy_product"]
    },
    "linh_coc": {
        "name": "Linh Cốc",
        "family": "crop",
        "realm_grade": "luyen_khi",
        "realm_rank": 1,
        "market_value": 4,
        "tags": ["spirit_grain", "food"]
    },
    "tu_van_thao": {
        "name": "Tử Vân Thảo",
        "family": "herb",
        "realm_grade": "truc_co",
        "realm_rank": 2,
        "market_value": 16,
        "tags": ["herb", "alchemy", "advanced_crop"]
    },
    "linh_tuyen_chi_tam_manh": {
        "name": "Mảnh Linh Tuyền Chi Tâm",
        "family": "building_fragment",
        "realm_grade": "luyen_khi",
        "realm_rank": 1,
        "market_value": 2,
        "tags": ["spirit_field_milestone_fragment"]
    },
    "linh_tuyen_chi_tam": {
        "name": "Linh Tuyền Chi Tâm",
        "family": "building_component",
        "realm_grade": "truc_co",
        "realm_rank": 2,
        "market_value": 120,
        "tags": ["building_component", "spirit_field_milestone"]
    },
    "huyet_linh_sam": {
        "name": "Huyết Linh Sâm",
        "family": "herb",
        "realm_grade": "nhan",
        "realm_rank": 7,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_main", "body_gate_c"]
    },
    "huyet_thu_tinh_huyet": {
        "name": "Huyết Thú Tinh Huyết",
        "family": "beast_material",
        "realm_grade": "nhan",
        "realm_rank": 7,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_aux", "body_gate_c"]
    },
    "kim_cot_thao": {
        "name": "Kim Cốt Thảo",
        "family": "herb",
        "realm_grade": "tien",
        "realm_rank": 11,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_main", "body_gate_d"]
    },
    "linh_thu_cot_ngoc": {
        "name": "Linh Thú Cốt Ngọc",
        "family": "beast_material",
        "realm_grade": "tien",
        "realm_rank": 11,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_aux", "body_gate_d"]
    },
    "tien_tuy_lien": {
        "name": "Tiên Tủy Liên",
        "family": "herb",
        "realm_grade": "tien",
        "realm_rank": 15,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_main", "body_gate_e"]
    },
    "tien_thu_chan_cot": {
        "name": "Tiên Thú Chân Cốt",
        "family": "beast_material",
        "realm_grade": "tien",
        "realm_rank": 15,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_aux", "body_gate_e"]
    },
    "bat_hoai_tuy_dich": {
        "name": "Bất Hoại Tủy Dịch",
        "family": "essence",
        "realm_grade": "tien",
        "realm_rank": 18,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_main", "body_gate_f"]
    },
    "dai_la_kim_cot": {
        "name": "Đại La Kim Cốt",
        "family": "beast_material",
        "realm_grade": "tien",
        "realm_rank": 18,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_aux", "body_gate_f"]
    },
    "than_mach_tinh": {
        "name": "Thần Mạch Tinh",
        "family": "mineral",
        "realm_grade": "than",
        "realm_rank": 21,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_main", "body_gate_g"]
    },
    "than_thu_cot": {
        "name": "Thần Thú Cốt",
        "family": "beast_material",
        "realm_grade": "than",
        "realm_rank": 21,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_aux", "body_gate_g"]
    },
    "hon_don_tuy_hoa": {
        "name": "Hỗn Độn Tủy Hoa",
        "family": "essence",
        "realm_grade": "than",
        "realm_rank": 26,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_main", "body_gate_h"]
    },
    "bat_diet_than_cot": {
        "name": "Bất Diệt Thần Cốt",
        "family": "beast_material",
        "realm_grade": "than",
        "realm_rank": 26,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_aux", "body_gate_h"]
    },
    "an_nhan_gioi": {
        "name": "Ấn Nhân Giới",
        "family": "body_gate_seal",
        "realm_grade": "nhan",
        "realm_rank": 10,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_seal", "body_gate_nhan"]
    },
    "an_tien_gioi": {
        "name": "Ấn Tiên Giới",
        "family": "body_gate_seal",
        "realm_grade": "tien",
        "realm_rank": 20,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_seal", "body_gate_tien"]
    },
    "an_than_gioi": {
        "name": "Ấn Thần Giới",
        "family": "body_gate_seal",
        "realm_grade": "than",
        "realm_rank": 29,
        "market_value": 0,
        "tags": ["body_gate_material", "body_gate_seal", "body_gate_than"]
    }
}

# These are existing D16 material identities, not a grant or a market quote.
const R24_MONSTER_MATERIALS := {"tmb.monster.material.r03.essence":{"name":"Tinh Hoa · Bích Thủy Đàm","family":"essence","realm_grade":"nhan","realm_rank":3,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r03.bone":{"name":"Yêu Cốt · Bích Thủy Đàm","family":"beast_material","realm_grade":"nhan","realm_rank":3,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r04.essence":{"name":"Tinh Hoa · Hắc Thạch Cổ Động","family":"essence","realm_grade":"nhan","realm_rank":4,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r04.bone":{"name":"Yêu Cốt · Hắc Thạch Cổ Động","family":"beast_material","realm_grade":"nhan","realm_rank":4,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r05.essence":{"name":"Tinh Hoa · Xích Diễm Cốc","family":"essence","realm_grade":"nhan","realm_rank":5,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r05.bone":{"name":"Yêu Cốt · Xích Diễm Cốc","family":"beast_material","realm_grade":"nhan","realm_rank":5,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r06.essence":{"name":"Tinh Hoa · U Minh Hoang Nguyên","family":"essence","realm_grade":"nhan","realm_rank":6,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r06.bone":{"name":"Yêu Cốt · U Minh Hoang Nguyên","family":"beast_material","realm_grade":"nhan","realm_rank":6,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r07.essence":{"name":"Tinh Hoa · Huyết Linh Uyên","family":"essence","realm_grade":"nhan","realm_rank":7,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r07.bone":{"name":"Yêu Cốt · Huyết Linh Uyên","family":"beast_material","realm_grade":"nhan","realm_rank":7,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r08.essence":{"name":"Tinh Hoa · Hư Phong Vực","family":"essence","realm_grade":"nhan","realm_rank":8,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r08.bone":{"name":"Yêu Cốt · Hư Phong Vực","family":"beast_material","realm_grade":"nhan","realm_rank":8,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r09.essence":{"name":"Tinh Hoa · Vạn Yêu Thành","family":"essence","realm_grade":"nhan","realm_rank":9,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r09.bone":{"name":"Yêu Cốt · Vạn Yêu Thành","family":"beast_material","realm_grade":"nhan","realm_rank":9,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r10.essence":{"name":"Tinh Hoa · Thiên Kiếp Hoang Địa","family":"essence","realm_grade":"nhan","realm_rank":10,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r10.bone":{"name":"Yêu Cốt · Thiên Kiếp Hoang Địa","family":"beast_material","realm_grade":"nhan","realm_rank":10,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r11.bone":{"name":"Yêu Cốt · Tiên Linh Sơn","family":"beast_material","realm_grade":"tien","realm_rank":11,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r12.essence":{"name":"Tinh Hoa · Địa Tiên Cổ Điện","family":"essence","realm_grade":"tien","realm_rank":12,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r12.bone":{"name":"Yêu Cốt · Địa Tiên Cổ Điện","family":"beast_material","realm_grade":"tien","realm_rank":12,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r13.essence":{"name":"Tinh Hoa · Thiên Vũ Đài","family":"essence","realm_grade":"tien","realm_rank":13,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r13.bone":{"name":"Yêu Cốt · Thiên Vũ Đài","family":"beast_material","realm_grade":"tien","realm_rank":13,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r14.essence":{"name":"Tinh Hoa · Huyền Băng Thiên Hồ","family":"essence","realm_grade":"tien","realm_rank":14,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r14.bone":{"name":"Yêu Cốt · Huyền Băng Thiên Hồ","family":"beast_material","realm_grade":"tien","realm_rank":14,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r15.essence":{"name":"Tinh Hoa · Tiên Tủy Hải","family":"essence","realm_grade":"tien","realm_rank":15,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r15.bone":{"name":"Yêu Cốt · Tiên Tủy Hải","family":"beast_material","realm_grade":"tien","realm_rank":15,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r16.essence":{"name":"Tinh Hoa · Kim Tiên Cấm Địa","family":"essence","realm_grade":"tien","realm_rank":16,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r16.bone":{"name":"Yêu Cốt · Kim Tiên Cấm Địa","family":"beast_material","realm_grade":"tien","realm_rank":16,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r17.essence":{"name":"Tinh Hoa · Thái Ất Lôi Trì","family":"essence","realm_grade":"tien","realm_rank":17,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r17.bone":{"name":"Yêu Cốt · Thái Ất Lôi Trì","family":"beast_material","realm_grade":"tien","realm_rank":17,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r18.bone":{"name":"Yêu Cốt · Đại La Cốt Hải","family":"beast_material","realm_grade":"tien","realm_rank":18,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r19.essence":{"name":"Tinh Hoa · Vạn Tiên Chiến Trường","family":"essence","realm_grade":"tien","realm_rank":19,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r19.bone":{"name":"Yêu Cốt · Vạn Tiên Chiến Trường","family":"beast_material","realm_grade":"tien","realm_rank":19,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r20.essence":{"name":"Tinh Hoa · Tiên Đế Di Cung","family":"essence","realm_grade":"tien","realm_rank":20,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r20.bone":{"name":"Yêu Cốt · Tiên Đế Di Cung","family":"beast_material","realm_grade":"tien","realm_rank":20,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r21.essence":{"name":"Tinh Hoa · Thần Mạch Sơn","family":"essence","realm_grade":"than","realm_rank":21,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r22.essence":{"name":"Tinh Hoa · Chân Thần Cổ Thành","family":"essence","realm_grade":"than","realm_rank":22,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r22.bone":{"name":"Yêu Cốt · Chân Thần Cổ Thành","family":"beast_material","realm_grade":"than","realm_rank":22,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r23.essence":{"name":"Tinh Hoa · Tinh Hà Thần Vực","family":"essence","realm_grade":"than","realm_rank":23,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r23.bone":{"name":"Yêu Cốt · Tinh Hà Thần Vực","family":"beast_material","realm_grade":"than","realm_rank":23,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r24.essence":{"name":"Tinh Hoa · Thiên Quân Cấm Uyên","family":"essence","realm_grade":"than","realm_rank":24,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r24.bone":{"name":"Yêu Cốt · Thiên Quân Cấm Uyên","family":"beast_material","realm_grade":"than","realm_rank":24,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r25.essence":{"name":"Tinh Hoa · Thần Vương Chiến Địa","family":"essence","realm_grade":"than","realm_rank":25,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r25.bone":{"name":"Yêu Cốt · Thần Vương Chiến Địa","family":"beast_material","realm_grade":"than","realm_rank":25,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r26.essence":{"name":"Tinh Hoa · Hỗn Nguyên Thần Hải","family":"essence","realm_grade":"than","realm_rank":26,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r26.bone":{"name":"Yêu Cốt · Hỗn Nguyên Thần Hải","family":"beast_material","realm_grade":"than","realm_rank":26,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r27.essence":{"name":"Tinh Hoa · Thần Đế Cổ Mộ","family":"essence","realm_grade":"than","realm_rank":27,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r27.bone":{"name":"Yêu Cốt · Thần Đế Cổ Mộ","family":"beast_material","realm_grade":"than","realm_rank":27,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r28.essence":{"name":"Tinh Hoa · Vô Tướng Thần Vực","family":"essence","realm_grade":"than","realm_rank":28,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r28.bone":{"name":"Yêu Cốt · Vô Tướng Thần Vực","family":"beast_material","realm_grade":"than","realm_rank":28,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r29.essence":{"name":"Tinh Hoa · Hỗn Độn Biên Hoang","family":"essence","realm_grade":"than","realm_rank":29,"market_value":0,"tags":["monster_material","r24_source"]},"tmb.monster.material.r29.bone":{"name":"Yêu Cốt · Hỗn Độn Biên Hoang","family":"beast_material","realm_grade":"than","realm_rank":29,"market_value":0,"tags":["monster_material","r24_source"]}}

const R24_ENHANCEMENT_RESOURCES := {"r24.enhance.crystal.1":{"name":"Phàm Giai Huyền Tinh","family":"enhancement_crystal","realm_grade":"nhan","realm_rank":1,"market_value":0,"tags":["r24_source","enhancement_material"]},"r24.enhance.ward.1":{"name":"Phàm Giai Hộ Luyện Phù","family":"enhancement_ward","realm_grade":"nhan","realm_rank":1,"market_value":0,"tags":["r24_source","enhancement_material"]},"r24.enhance.crystal.2":{"name":"Linh Giai Huyền Tinh","family":"enhancement_crystal","realm_grade":"nhan","realm_rank":7,"market_value":0,"tags":["r24_source","enhancement_material"]},"r24.enhance.ward.2":{"name":"Linh Giai Hộ Luyện Phù","family":"enhancement_ward","realm_grade":"nhan","realm_rank":7,"market_value":0,"tags":["r24_source","enhancement_material"]},"r24.enhance.crystal.3":{"name":"Huyền Giai Huyền Tinh","family":"enhancement_crystal","realm_grade":"tien","realm_rank":13,"market_value":0,"tags":["r24_source","enhancement_material"]},"r24.enhance.ward.3":{"name":"Huyền Giai Hộ Luyện Phù","family":"enhancement_ward","realm_grade":"tien","realm_rank":13,"market_value":0,"tags":["r24_source","enhancement_material"]},"r24.enhance.crystal.4":{"name":"Thiên Giai Huyền Tinh","family":"enhancement_crystal","realm_grade":"tien","realm_rank":19,"market_value":0,"tags":["r24_source","enhancement_material"]},"r24.enhance.ward.4":{"name":"Thiên Giai Hộ Luyện Phù","family":"enhancement_ward","realm_grade":"tien","realm_rank":19,"market_value":0,"tags":["r24_source","enhancement_material"]},"r24.enhance.crystal.5":{"name":"Thần Giai Huyền Tinh","family":"enhancement_crystal","realm_grade":"than","realm_rank":25,"market_value":0,"tags":["r24_source","enhancement_material"]},"r24.enhance.ward.5":{"name":"Thần Giai Hộ Luyện Phù","family":"enhancement_ward","realm_grade":"than","realm_rank":25,"market_value":0,"tags":["r24_source","enhancement_material"]}}

func has(resource_id: StringName) -> bool:
    return V3_SPECIAL_HERBS.has(str(resource_id)) or v3_field_tool_grade(resource_id) > 0 or v3_crop_grade(resource_id) > 1 or not v3_refined_base(resource_id).is_empty() or DEFINITIONS.has(str(resource_id)) or R24_ENHANCEMENT_RESOURCES.has(str(resource_id)) or R24_MONSTER_MATERIALS.has(str(resource_id)) or _v63_definitions.has(str(resource_id)) or not MedicineCatalogueV2.definition(resource_id).is_empty()

func definition(resource_id: StringName) -> Dictionary:
    var id := str(resource_id)
    var tool := v3_field_tool_grade(resource_id)
    if tool > 0:
        return {"name":"Linh Sừ R%d"%tool,"family":"v3_role_tool","realm_grade":"luyen_khi","realm_rank":tool,"market_value":0,"tags":["profession_tool","herbalism"],"source_provenance":"V3_PAID_FORGE"}
    var grade := v3_crop_grade(resource_id)
    if grade > 1:
        var crop_base := str(v3_crop_base(resource_id))
        var crop: Dictionary = definition(StringName(crop_base)).duplicate(true)
        crop["name"] = str(crop["name"])+" · Q%d"%grade
        crop["family"] = "v3_graded_herb"
        crop["tags"] = ["herb","v3_graded_crop"]
        crop["market_value"] = 0
        crop["base_id"] = crop_base
        crop["grade"] = grade
        return crop
    if V3_SPECIAL_HERBS.has(id):
        var spec: Dictionary = V3_SPECIAL_HERBS[id]
        return {"name":str(spec["name"]),"family":"v3_special_herb","realm_grade":"luyen_khi","realm_rank":int(spec["realm"]),"market_value":0,"tags":["herb","v3_special_crop"],"source_provenance":"V3_PAID_SPECIAL_FIELD"}
    var base := v3_refined_base(resource_id)
    if not base.is_empty():
        var raw: Dictionary = DEFINITIONS[base]
        return {"name":str(raw["name"])+" tinh luyện","family":"refined_"+str(raw["family"]),"realm_grade":str(raw["realm_grade"]),"realm_rank":int(raw["realm_rank"]),"market_value":0,"tags":["v3_refined","crafting_material"],"source_provenance":"V3_PAID_REFINEMENT"}
    if DEFINITIONS.has(id):
        return DEFINITIONS[id]
    if R24_ENHANCEMENT_RESOURCES.has(id):
        return R24_ENHANCEMENT_RESOURCES[id]
    if R24_MONSTER_MATERIALS.has(id):
        return R24_MONSTER_MATERIALS[id]
    if _v63_definitions.has(id):
        return _v63_definitions[id]
    return MedicineCatalogueV2.definition(resource_id)

func display_name(resource_id: StringName) -> String:
    return str(definition(resource_id).get("name", resource_id))

func family(resource_id: StringName) -> StringName:
    return StringName(definition(resource_id).get("family", ""))

func realm_grade(resource_id: StringName) -> StringName:
    return StringName(definition(resource_id).get("realm_grade", "pham"))

func realm_rank(resource_id: StringName) -> int:
    return maxi(int(definition(resource_id).get("realm_rank", 0)), 0)


func tags(resource_id: StringName) -> Array[StringName]:
    var result: Array[StringName] = []
    var raw = definition(resource_id).get("tags", [])
    if not (raw is Array):
        return result
    for item in raw:
        var tag := StringName(item)
        if tag != &"" and not result.has(tag):
            result.append(tag)
    result.sort_custom(func(a: StringName, b: StringName) -> bool: return str(a) < str(b))
    return result

func has_tag(resource_id: StringName, tag: StringName) -> bool:
    return tags(resource_id).has(tag)

func all_resource_ids() -> Array[StringName]:
    var result: Array[StringName] = []
    var ids: Array = DEFINITIONS.keys()
    ids.append_array(V3_FIELD_TOOL_IDS)
    ids.append_array(V3_SPECIAL_HERBS.keys())
    for special in V3_SPECIAL_HERBS:
        if v3_graded_crop_base(str(special)):
            for grade in range(2,5):
                ids.append(str(v3_crop_grade_id(StringName(special),grade)))
    for base in V3_REFINED_BASES:
        ids.append("refined:"+str(base))
    for crop in V3_GRADED_CROPS:
        for grade in range(2,5):
            ids.append(str(v3_crop_grade_id(StringName(crop),grade)))
    ids.append_array(R24_MONSTER_MATERIALS.keys())
    ids.append_array(R24_ENHANCEMENT_RESOURCES.keys())
    for id in _v63_definitions.keys():
        if not ids.has(id):
            ids.append(id)
    for pill_id in MedicineCatalogueV2.all_item_ids():
        if not ids.has(str(pill_id)):
            ids.append(str(pill_id))
    ids.sort()
    for raw_id in ids:
        result.append(StringName(raw_id))
    return result

func validate_definitions() -> Array[String]:
    var errors: Array[String] = MedicineCatalogueV2.validate_catalogue()
    for resource_id in all_resource_ids():
        var data := definition(resource_id)
        if str(data.get("name", "")) == "":
            errors.append("Resource %s has no display name." % resource_id)
        if str(data.get("family", "")) == "":
            errors.append("Resource %s has no family." % resource_id)
        if int(data.get("realm_rank", -1)) < 0:
            errors.append("Resource %s has invalid realm rank." % resource_id)
        if not (data.get("tags", []) is Array):
            errors.append("Resource %s has invalid tags." % resource_id)
    return errors
