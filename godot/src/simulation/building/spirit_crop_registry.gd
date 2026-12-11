class_name SpiritCropRegistry
extends RefCounted

const CROP_THANH_LINH_THAO := &"thanh_linh_thao"
const CROP_LINH_COC := &"linh_coc"
const CROP_TU_VAN_THAO := &"tu_van_thao"

const DEFINITIONS := {
    "thanh_linh_thao": {
        "name": "Thanh Linh Thảo",
        "output_resource_id": "thanh_linh_thao",
        "realm_grade": "luyen_khi",
        "realm_rank": 1,
        "required_field_level": 1,
        "plant_cost_spirit_stones": 4,
        "base_cycle_ticks": 12,
        "base_yield": 3,
        "base_work_xp": 10.0,
        "stock_target": 40,
        "affinity_elements": ["wood", "water"],
        "tags": ["herb", "alchemy"]
    },
    "linh_coc": {
        "name": "Linh Cốc",
        "output_resource_id": "linh_coc",
        "realm_grade": "luyen_khi",
        "realm_rank": 1,
        "required_field_level": 1,
        "plant_cost_spirit_stones": 3,
        "base_cycle_ticks": 10,
        "base_yield": 5,
        "base_work_xp": 8.0,
        "stock_target": 60,
        "affinity_elements": ["earth", "water"],
        "tags": ["spirit_grain", "food"]
    },
    "tu_van_thao": {
        "name": "Tử Vân Thảo",
        "output_resource_id": "tu_van_thao",
        "realm_grade": "truc_co",
        "realm_rank": 2,
        # BAL-04A: available at Field Lv10 after the actual Lv10
        # Linh Tuyen Chi Tam milestone; no grant, bypass, or free recipe.
        "required_field_level": 10,
        "plant_cost_spirit_stones": 14,
        "base_cycle_ticks": 24,
        "base_yield": 3,
        "base_work_xp": 16.0,
        "stock_target": 20,
        "affinity_elements": ["wood"],
        "tags": ["herb", "alchemy", "advanced_crop"]
    }
}

# R24: paid plot crops, using the existing seed-fee and harvest transaction.
const R24_ADVANCED_CROPS := {
    "huyet_linh_sam": {
        "name": "Huyết Linh Sâm",
        "output_resource_id": "huyet_linh_sam",
        "realm_grade": "nhan",
        "realm_rank": 7,
        "required_field_level": 25,
        "plant_cost_spirit_stones": 12,
        "base_cycle_ticks": 40,
        "base_yield": 4,
        "base_work_xp": 16,
        "stock_target": 8,
        "affinity_elements": [
            "wood"
        ],
        "tags": [
            "herb",
            "alchemy",
            "advanced_crop"
        ],
        "r24_only": true
    },
    "kim_cot_thao": {
        "name": "Kim Cốt Thảo",
        "output_resource_id": "kim_cot_thao",
        "realm_grade": "nhan",
        "realm_rank": 11,
        "required_field_level": 38,
        "plant_cost_spirit_stones": 20,
        "base_cycle_ticks": 52,
        "base_yield": 5,
        "base_work_xp": 16,
        "stock_target": 10,
        "affinity_elements": [
            "wood"
        ],
        "tags": [
            "herb",
            "alchemy",
            "advanced_crop"
        ],
        "r24_only": true
    },
    "tien_tuy_lien": {
        "name": "Tiên Tủy Liên",
        "output_resource_id": "tien_tuy_lien",
        "realm_grade": "tien",
        "realm_rank": 15,
        "required_field_level": 51,
        "plant_cost_spirit_stones": 32,
        "base_cycle_ticks": 64,
        "base_yield": 6,
        "base_work_xp": 16,
        "stock_target": 12,
        "affinity_elements": [
            "wood"
        ],
        "tags": [
            "herb",
            "alchemy",
            "advanced_crop"
        ],
        "r24_only": true
    }
}

func has(crop_id: StringName) -> bool:
    return DEFINITIONS.has(str(crop_id)) or R24_ADVANCED_CROPS.has(str(crop_id)) or ResourceRegistry.V3_SPECIAL_HERBS.has(str(crop_id))

func definition(crop_id: StringName) -> Dictionary:
    if ResourceRegistry.V3_SPECIAL_HERBS.has(str(crop_id)):
        var spec: Dictionary = ResourceRegistry.V3_SPECIAL_HERBS[str(crop_id)]
        var base: Dictionary = DEFINITIONS[str(spec["base"])].duplicate(true)
        base["name"] = str(spec["name"])
        base["output_resource_id"] = str(crop_id)
        base["realm_rank"] = int(spec["realm"])
        base["v3_special_only"] = true
        # Exact durations, gates and use are owned by the V3 adapter;
        # these rows only preserve real identity and plot save decoding.
        return base
    return DEFINITIONS.get(str(crop_id), R24_ADVANCED_CROPS.get(str(crop_id), {}))

func all_crop_ids() -> Array[StringName]:
    var result: Array[StringName] = []
    var ids: Array = DEFINITIONS.keys()
    ids.append_array(R24_ADVANCED_CROPS.keys())
    ids.sort()
    for raw_id in ids:
        result.append(StringName(raw_id))
    return result

func eligible_crop_ids(field_level: int) -> Array[StringName]:
    var result: Array[StringName] = []
    for crop_id in all_crop_ids():
        if int(definition(crop_id).get("required_field_level", 1)) <= field_level:
            result.append(crop_id)
    return result

func display_name(crop_id: StringName) -> String:
    return str(definition(crop_id).get("name", crop_id))

func output_resource_id(crop_id: StringName) -> StringName:
    return StringName(definition(crop_id).get("output_resource_id", crop_id))

func cost(crop_id: StringName) -> int:
    return maxi(int(definition(crop_id).get("plant_cost_spirit_stones", 0)), 0)

func base_cycle_ticks(crop_id: StringName) -> int:
    return maxi(int(definition(crop_id).get("base_cycle_ticks", 1)), 1)

func base_yield(crop_id: StringName) -> int:
    return maxi(int(definition(crop_id).get("base_yield", 1)), 1)

func base_work_xp(crop_id: StringName) -> float:
    return maxf(float(definition(crop_id).get("base_work_xp", 0.0)), 0.0)

func stock_target(crop_id: StringName) -> int:
    return maxi(int(definition(crop_id).get("stock_target", 1)), 1)

func affinity_elements(crop_id: StringName) -> Array[String]:
    var result: Array[String] = []
    var raw = definition(crop_id).get("affinity_elements", [])
    if raw is Array:
        for item in raw:
            result.append(str(item))
    result.sort()
    return result

func validate_definitions() -> Array[String]:
    var errors: Array[String] = []
    var resources := ResourceRegistry.new()
    for crop_id in all_crop_ids():
        var data := definition(crop_id)
        var output_id := output_resource_id(crop_id)
        if str(data.get("name", "")) == "":
            errors.append("Crop %s has no display name." % crop_id)
        if not resources.has(output_id):
            errors.append("Crop %s references unknown output resource %s." % [crop_id, output_id])
        if int(data.get("required_field_level", 0)) < 1:
            errors.append("Crop %s has invalid field-level requirement." % crop_id)
        if cost(crop_id) <= 0:
            errors.append("Crop %s has invalid Spirit Stone cost." % crop_id)
        if base_cycle_ticks(crop_id) <= 0 or base_yield(crop_id) <= 0:
            errors.append("Crop %s has invalid cycle/yield." % crop_id)
        if stock_target(crop_id) <= 0:
            errors.append("Crop %s has invalid stock target." % crop_id)
    return errors
