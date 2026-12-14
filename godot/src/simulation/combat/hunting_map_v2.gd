class_name HuntingMapV2
extends RefCounted

const PVF = preload("res://src/simulation/combat/pve_foundation_v1.gd")

# Each existing map has FIVE selectable PvE grades; this is not a global
# Evil Hunter Tycoon-style difficulty switch. Monster and reward numbers PILOT.
# Encounter-level rare tier odds, NOT a global exclusion of Elite/Boss.
# ALL five levels can contain either type. These percentages are PILOT.
# Boss on L1/L2 displaces optional Elite to avoid unavoidable double-spikes.
const LEVELS := {
    1:{"name":"Ngoại Vi","hp":0.75,"attack":0.82,"defense":0.88,"yield":1.00,"rare":0.00,"count":3,"elite_chance":0.06,"boss_chance":0.01,"min_elites":0},
    2:{"name":"Thâm Nhập","hp":1.00,"attack":1.00,"defense":1.00,"yield":1.35,"rare":0.03,"count":4,"elite_chance":0.14,"boss_chance":0.03,"min_elites":0},
    3:{"name":"Hung Địa","hp":1.40,"attack":1.18,"defense":1.12,"yield":1.80,"rare":0.08,"count":5,"elite_chance":0.30,"boss_chance":0.08,"min_elites":1},
    4:{"name":"Hiểm Địa","hp":1.95,"attack":1.40,"defense":1.27,"yield":2.50,"rare":0.16,"count":6,"elite_chance":0.65,"boss_chance":0.16,"min_elites":1},
    5:{"name":"Tuyệt Địa","hp":2.70,"attack":1.65,"defense":1.45,"yield":3.50,"rare":0.26,"count":7,"elite_chance":0.00,"boss_chance":1.00,"min_elites":2}
}
# F3 A/B source PILOT; numeric payouts are not final locked balance.
const LINH_TUY_GUARANTEE_WINS := 4
const REGION_CONTENT := {
    "thanh_truc_lam":{
        "name":"Thanh Trúc Lâm","realm":1,"floor":1,
        "normal":{"truc_thu":0.65,"thanh_lang":0.30,"hac_lang":0.05},
        "elite":"nham_giap_thu","boss":"hac_lang_vuong",
        "resources":{"linh_moc":3,"thanh_thiet":1,"thanh_linh_thao":1},
        "rare":"linh_tuy"
    },
    "bach_thach_khe":{
        "name":"Bạch Thạch Khê","realm":1,"floor":3,
        "normal":{"truc_thu":0.25,"thanh_lang":0.60,"hac_lang":0.15},
        "elite":"huyet_lang_dau_dan","boss":"hac_lang_vuong",
        "resources":{"thanh_thiet":2,"tinh_lang_bi":2,"tu_van_thao":2},
        "rare":"huyen_thiet"
    },
    "hac_phong_coc":{
        "name":"Hắc Phong Cốc","realm":1,"floor":6,
        "normal":{"truc_thu":0.10,"thanh_lang":0.45,"hac_lang":0.45},
        "elite":"huyet_lang_dau_dan","boss":"hac_lang_vuong",
        "resources":{"tinh_lang_bi":2,"yeu_dan":2},
        "rare":"huyen_thiet"
    }
}

# The new D16 regions use the existing instanced combat owner, not the
# legacy autonomous region AI or the continuous Thanh Truc Lam topology.
const R24_REGIONS := {"hunt_r02":{"name":"Linh Vụ Sơn","realm":2,"normal":["thiet_boi_hung","bich_thuy_xa"],"commissionLT":520,"drops":[]},"hunt_r03":{"name":"Bích Thủy Đàm","realm":3,"normal":["xich_diem_bao"],"commissionLT":950,"drops":[{"species":"xich_diem_bao","id":"tmb.monster.material.r03.essence","chance":0.1,"qty":1},{"species":"xich_diem_bao","id":"tmb.monster.material.r03.bone","chance":0.35,"qty":1}]},"hunt_r04":{"name":"Hắc Thạch Cổ Động","realm":4,"normal":["bich_nhan_toan_nghe"],"commissionLT":1040,"drops":[{"species":"bich_nhan_toan_nghe","id":"tmb.monster.material.r04.essence","chance":0.1,"qty":1},{"species":"bich_nhan_toan_nghe","id":"tmb.monster.material.r04.bone","chance":0.35,"qty":1}]},"hunt_r05":{"name":"Xích Diễm Cốc","realm":5,"normal":["bach_ho_tran_vuc"],"commissionLT":1150,"drops":[{"species":"bach_ho_tran_vuc","id":"tmb.monster.material.r05.essence","chance":0.1,"qty":1},{"species":"bach_ho_tran_vuc","id":"tmb.monster.material.r05.bone","chance":0.35,"qty":1}]},"hunt_r06":{"name":"U Minh Hoang Nguyên","realm":6,"normal":["cot_giap_ma_tuong"],"commissionLT":1270,"drops":[{"species":"cot_giap_ma_tuong","id":"tmb.monster.material.r06.essence","chance":0.1,"qty":1},{"species":"cot_giap_ma_tuong","id":"tmb.monster.material.r06.bone","chance":0.35,"qty":1}]},"hunt_r07":{"name":"Huyết Linh Uyên","realm":7,"normal":["anh_duc_ma_sat","vo_dau_quy_tuong"],"commissionLT":1300,"drops":[{"species":"vo_dau_quy_tuong","id":"tmb.monster.material.r07.essence","chance":0.35,"qty":1},{"species":"anh_duc_ma_sat","id":"tmb.monster.material.r07.bone","chance":0.35,"qty":1}]},"hunt_r08":{"name":"Hư Phong Vực","realm":8,"normal":["hac_lan_ngu_yeu"],"commissionLT":1790,"drops":[{"species":"hac_lan_ngu_yeu","id":"tmb.monster.material.r08.essence","chance":0.1,"qty":1},{"species":"hac_lan_ngu_yeu","id":"tmb.monster.material.r08.bone","chance":0.35,"qty":1}]},"hunt_r09":{"name":"Vạn Yêu Thành","realm":9,"normal":["kim_vu_ung"],"commissionLT":1970,"drops":[{"species":"kim_vu_ung","id":"tmb.monster.material.r09.essence","chance":0.1,"qty":1},{"species":"kim_vu_ung","id":"tmb.monster.material.r09.bone","chance":0.35,"qty":1}]},"hunt_r10":{"name":"Thiên Kiếp Hoang Địa","realm":10,"normal":["bach_cot_cuu_anh"],"commissionLT":2720,"drops":[{"species":"bach_cot_cuu_anh","id":"tmb.monster.material.r10.essence","chance":0.1,"qty":1},{"species":"bach_cot_cuu_anh","id":"tmb.monster.material.r10.bone","chance":0.35,"qty":1}]},"hunt_r11":{"name":"Tiên Linh Sơn","realm":11,"normal":["u_minh_mieu"],"commissionLT":2930,"drops":[{"species":"u_minh_mieu","id":"linh_thu_cot_ngoc","chance":0.15,"qty":1},{"species":"u_minh_mieu","id":"tmb.monster.material.r11.bone","chance":0.35,"qty":1}]},"hunt_r12":{"name":"Địa Tiên Cổ Điện","realm":12,"normal":["liet_hoa_su"],"commissionLT":3850,"drops":[{"species":"liet_hoa_su","id":"tmb.monster.material.r12.essence","chance":0.1,"qty":1},{"species":"liet_hoa_su","id":"tmb.monster.material.r12.bone","chance":0.35,"qty":1}]},"hunt_r13":{"name":"Thiên Vũ Đài","realm":13,"normal":["hac_vu_yeu_tuong"],"commissionLT":5230,"drops":[{"species":"hac_vu_yeu_tuong","id":"tmb.monster.material.r13.essence","chance":0.15,"qty":1},{"species":"hac_vu_yeu_tuong","id":"tmb.monster.material.r13.bone","chance":0.35,"qty":1}]},"hunt_r14":{"name":"Huyền Băng Thiên Hồ","realm":14,"normal":["bach_cot_yeu_nhan"],"commissionLT":7010,"drops":[{"species":"bach_cot_yeu_nhan","id":"tmb.monster.material.r14.essence","chance":0.15,"qty":1},{"species":"bach_cot_yeu_nhan","id":"tmb.monster.material.r14.bone","chance":0.35,"qty":1}]},"hunt_r15":{"name":"Tiên Tủy Hải","realm":15,"normal":["hac_giac_yeu_vien","quy_hoa_phap_su"],"commissionLT":9250,"drops":[{"species":"quy_hoa_phap_su","id":"tmb.monster.material.r15.essence","chance":0.35,"qty":1},{"species":"hac_giac_yeu_vien","id":"tmb.monster.material.r15.bone","chance":0.35,"qty":1}]},"hunt_r16":{"name":"Kim Tiên Cấm Địa","realm":16,"normal":["dia_nguc_ma_soai"],"commissionLT":12230,"drops":[{"species":"dia_nguc_ma_soai","id":"tmb.monster.material.r16.essence","chance":0.15,"qty":1},{"species":"dia_nguc_ma_soai","id":"tmb.monster.material.r16.bone","chance":0.35,"qty":1}]},"hunt_r17":{"name":"Thái Ất Lôi Trì","realm":17,"normal":["bang_phach_giao"],"commissionLT":15990,"drops":[{"species":"bang_phach_giao","id":"tmb.monster.material.r17.essence","chance":0.15,"qty":1},{"species":"bang_phach_giao","id":"tmb.monster.material.r17.bone","chance":0.35,"qty":1}]},"hunt_r18":{"name":"Đại La Cốt Hải","realm":18,"normal":["huyen_uyen_ma_quan"],"commissionLT":20800,"drops":[{"species":"huyen_uyen_ma_quan","id":"dai_la_kim_cot","chance":0.15,"qty":1},{"species":"huyen_uyen_ma_quan","id":"tmb.monster.material.r18.bone","chance":0.35,"qty":1}]},"hunt_r19":{"name":"Vạn Tiên Chiến Trường","realm":19,"normal":["bat_tu_huyet_ma"],"commissionLT":26960,"drops":[{"species":"bat_tu_huyet_ma","id":"tmb.monster.material.r19.essence","chance":0.15,"qty":1},{"species":"bat_tu_huyet_ma","id":"tmb.monster.material.r19.bone","chance":0.35,"qty":1}]},"hunt_r20":{"name":"Tiên Đế Di Cung","realm":20,"normal":["cuu_thien_phuong_hoang"],"commissionLT":34830,"drops":[{"species":"cuu_thien_phuong_hoang","id":"tmb.monster.material.r20.essence","chance":0.15,"qty":1},{"species":"cuu_thien_phuong_hoang","id":"tmb.monster.material.r20.bone","chance":0.35,"qty":1}]},"hunt_r21":{"name":"Thần Mạch Sơn","realm":21,"normal":["huyet_nguyet_quy_vuong"],"commissionLT":47420,"drops":[{"species":"huyet_nguyet_quy_vuong","id":"tmb.monster.material.r21.essence","chance":0.35,"qty":1},{"species":"huyet_nguyet_quy_vuong","id":"than_thu_cot","chance":0.15,"qty":1}]},"hunt_r22":{"name":"Chân Thần Cổ Thành","realm":22,"normal":["hu_khong_thien_chu"],"commissionLT":60480,"drops":[{"species":"hu_khong_thien_chu","id":"tmb.monster.material.r22.essence","chance":0.15,"qty":1},{"species":"hu_khong_thien_chu","id":"tmb.monster.material.r22.bone","chance":0.35,"qty":1}]},"hunt_r23":{"name":"Tinh Hà Thần Vực","realm":23,"normal":["hu_khong_linh_mieu"],"commissionLT":77140,"drops":[{"species":"hu_khong_linh_mieu","id":"tmb.monster.material.r23.essence","chance":0.15,"qty":1},{"species":"hu_khong_linh_mieu","id":"tmb.monster.material.r23.bone","chance":0.35,"qty":1}]},"hunt_r24":{"name":"Thiên Quân Cấm Uyên","realm":24,"normal":["hon_don_hung_thu"],"commissionLT":98370,"drops":[{"species":"hon_don_hung_thu","id":"tmb.monster.material.r24.essence","chance":0.15,"qty":1},{"species":"hon_don_hung_thu","id":"tmb.monster.material.r24.bone","chance":0.35,"qty":1}]},"hunt_r25":{"name":"Thần Vương Chiến Địa","realm":25,"normal":["cuu_u_yeu_ton"],"commissionLT":125420,"drops":[{"species":"cuu_u_yeu_ton","id":"tmb.monster.material.r25.essence","chance":0.15,"qty":1},{"species":"cuu_u_yeu_ton","id":"tmb.monster.material.r25.bone","chance":0.35,"qty":1}]},"hunt_r26":{"name":"Hỗn Nguyên Thần Hải","realm":26,"normal":["hu_khong_yeu_lien","cuu_u_huyet_hat"],"commissionLT":159840,"drops":[{"species":"hu_khong_yeu_lien","id":"tmb.monster.material.r26.essence","chance":0.35,"qty":1},{"species":"cuu_u_huyet_hat","id":"tmb.monster.material.r26.bone","chance":0.35,"qty":1}]},"hunt_r27":{"name":"Thần Đế Cổ Mộ","realm":27,"normal":["diet_gioi_ma_su"],"commissionLT":203690,"drops":[{"species":"diet_gioi_ma_su","id":"tmb.monster.material.r27.essence","chance":0.15,"qty":1},{"species":"diet_gioi_ma_su","id":"tmb.monster.material.r27.bone","chance":0.35,"qty":1}]},"hunt_r28":{"name":"Vô Tướng Thần Vực","realm":28,"normal":["hon_nguyen_lan_thu"],"commissionLT":259500,"drops":[{"species":"hon_nguyen_lan_thu","id":"tmb.monster.material.r28.essence","chance":0.15,"qty":1},{"species":"hon_nguyen_lan_thu","id":"tmb.monster.material.r28.bone","chance":0.35,"qty":1}]},"hunt_r29":{"name":"Hỗn Độn Biên Hoang","realm":29,"normal":["vo_tuong_yeu_long"],"commissionLT":370520,"drops":[{"species":"vo_tuong_yeu_long","id":"tmb.monster.material.r29.essence","chance":0.15,"qty":1},{"species":"vo_tuong_yeu_long","id":"tmb.monster.material.r29.bone","chance":0.35,"qty":1}]},"hunt_r30":{"name":"Sáng Thế Thiên Khuyết","realm":30,"normal":["vo_tuong_yeu_long"],"commissionLT":420790,"drops":[{"species":"vo_tuong_yeu_long","id":"tmb.monster.material.r29.essence","chance":0.15,"qty":1},{"species":"vo_tuong_yeu_long","id":"tmb.monster.material.r29.bone","chance":0.35,"qty":1}]}}

static func valid_choice(region_id: String, level: int) -> bool:
    return (REGION_CONTENT.has(region_id) or R24_REGIONS.has(region_id)) and LEVELS.has(level)

static func choose_level(state: SimulationState, region_id: String, level: int) -> Dictionary:
    if not state.sect.p3_7_resources_enabled or not valid_choice(region_id,level) or (not state.regions.has(StringName(region_id)) and not R24_REGIONS.has(region_id)):
        return {"ok":false,"reason":"region_or_level_not_available"}
    state.sect.v2_pve_selected_levels[region_id] = level
    state.sect.v2_pve_enabled = true
    return {"ok":true,"region_id":region_id,"level":level}

static func selected_level(state: SimulationState, region_id: String) -> int:
    return int(state.sect.v2_pve_selected_levels.get(region_id,1))

static func overview(region_id: String) -> Dictionary:
    if R24_REGIONS.has(region_id):
        return _r24_overview(region_id)
    if not REGION_CONTENT.has(region_id):
        return {"ok":false,"reason":"unknown_map"}
    var data: Dictionary = REGION_CONTENT[region_id]
    var levels: Array = []
    for i in range(1,6):
        var level: Dictionary = LEVELS[i]
        levels.append({
            "level":i,"name":str(level["name"]),"monster_count":int(level["count"]),
            "monster_hp_factor":float(level["hp"]),
            "monster_attack_factor":float(level["attack"]),
            "monster_defense_factor":float(level["defense"]),
            "resource_yield_factor":float(level["yield"]),
            "rare_drop_chance":float(level["rare"]),
            "elite_encounter_chance":1.0 if int(level["min_elites"]) > 0 else float(level["elite_chance"]),
            "boss_encounter_chance":float(level["boss_chance"]),
            "min_elite_monsters":int(level["min_elites"])
        })
    return {"ok":true,"region_id":region_id,"name":str(data["name"]),"levels":levels,
        "normal_resources":data["resources"].duplicate(true),"rare_resource":data["rare"]}

# Read-only description of the real finite region, derived from the same
# normal anchors and drop rows consumed by _spawn_r24 / _r24_preview_drops.
# Do not reuse R1 encounter yield or imply that the R24 material is guaranteed.
static func _r24_overview(region_id: String) -> Dictionary:
    var data: Dictionary = R24_REGIONS[region_id]
    var region_realm := int(data["realm"])
    var species_rows: Array = []
    var levels: Array = []
    var mismatched_species: Array[String] = []
    var leader := local_leader(region_id)
    for raw_species in data["normal"]:
        var species_id := str(raw_species)
        var anchor: Dictionary = MonsterCatalogueV2.R24_ANCHORS.get(species_id,{})
        if anchor.is_empty() or str(anchor.get("tier","")) != "normal" or anchor.get("difficulties",[]).size() != 5:
            return {"ok":false,"reason":"invalid_r24_overview_anchor","species_id":species_id}
        var source_realm := int(anchor["realm"])
        if source_realm != region_realm:
            mismatched_species.append(species_id)
        species_rows.append({"species_id":species_id,"name":str(anchor["name"]),
            "race_id":str(anchor["race_id"]),"element":str(anchor["element"]),
            "tier":"normal","realm":source_realm,"floor":int(anchor["floor"]),
            "ordinary_equipment_realm":source_realm})
    for level_index in range(1,6):
        var level: Dictionary = LEVELS[level_index]
        var stats: Dictionary = {}
        for species in species_rows:
            var species_id := str(species["species_id"])
            var anchor: Dictionary = MonsterCatalogueV2.R24_ANCHORS[species_id]
            var difficulty: Dictionary = anchor["difficulties"][level_index-1]
            stats[species_id] = {"max_hp":float(difficulty["max_hp"]),
                "attack":float(difficulty["attack"]),"defense":float(difficulty["defense"])}
        levels.append({"level":level_index,"name":str(level["name"]),
            "monster_count":int(level["count"]),"normal_stats":stats,
            "resource_yield_factor":1.0,"rare_drop_chance":0.0,
            "elite_encounter_chance":0.0,"min_elite_monsters":0,
            "boss_encounter_chance":float(level["boss_chance"]) if not leader.is_empty() else 0.0,
            "boss_chance_requires_local_leader_gate":not leader.is_empty()})
    var material_drops: Array = data["drops"].duplicate(true)
    var registry := ResourceRegistry.new()
    for drop in material_drops:
        if not data["normal"].has(str(drop.get("species",""))) or not registry.has(StringName(str(drop.get("id","")))) or not is_finite(float(drop.get("chance",-1.0))) or float(drop.get("chance",-1.0)) < 0.0 or float(drop.get("chance",-1.0)) > 1.0 or int(drop.get("qty",0)) <= 0:
            return {"ok":false,"reason":"invalid_r24_overview_drop","drop":drop}
    return {"ok":true,"region_id":region_id,"name":str(data["name"]),
        "realm":region_realm,"levels":levels,"normal_species":species_rows,
        "normal_resources":{},"rare_resource":"","material_drops":material_drops,
        "material_source_status":"NO_AUTHORED_ROWS" if material_drops.is_empty() else "CONFIGURED",
        "settlement_mode":"finite_win","material_roll_scope":"per_spawned_species_on_victory",
        "ordinary_equipment_drop_chance":float(R24EarnedGear.LOOT_CHANCES[0]),
        "equipment_requires_r24_gate_and_budget":true,
        "local_leader_id":str(leader.get("id","")),
        "source_realm_mismatch_species":mismatched_species}

# Ordinary loot source lookup is a read-only projection, not a second loot
# authority. Keep legacy finite clear and live P0 HP0 routes distinct.
# Does not include boss-specific manuals/blueprints, guaranteed body supplies
# or other non-ordinary reward paths.
static func ordinary_material_sources(item_id: String) -> Array:
    var result: Array = []
    if item_id.is_empty() or not ResourceRegistry.new().has(StringName(item_id)):
        return result
    for raw_species in PvePerKillRewardV1.DROP_TABLES:
        for drop in PvePerKillRewardV1.DROP_TABLES[raw_species]:
            if str(drop["id"]) == item_id:
                result.append({"region_id":"thanh_truc_lam","species_id":str(raw_species),
                    "mode":"HP0","chance":float(drop["chance"]),"qty":int(drop["amount"])})
    for raw_region in REGION_CONTENT:
        var legacy: Dictionary = REGION_CONTENT[raw_region]
        if legacy["resources"].has(item_id):
            var quantities: Array = []
            for level in range(1,6):
                quantities.append(maxi(1,int(round(float(legacy["resources"][item_id])*float(LEVELS[level]["yield"])))))
            result.append({"region_id":str(raw_region),"mode":"legacy_finite_win",
                "chance":1.0,"qty_by_level":quantities})
        if str(legacy["rare"]) == item_id:
            var chances: Array = []
            for level in range(1,6):
                chances.append(float(LEVELS[level]["rare"]))
            result.append({"region_id":str(raw_region),"mode":"legacy_finite_win",
                "chance_by_level":chances,"qty":1})
    for raw_region in R24_REGIONS:
        for drop in R24_REGIONS[raw_region]["drops"]:
            if str(drop["id"]) == item_id:
                result.append({"region_id":str(raw_region),"species_id":str(drop["species"]),
                    "mode":"finite_win","chance":float(drop["chance"]),"qty":int(drop["qty"])})
    return result

static func spawn(region_id: String, level: int, encounter_id: String, seed: int, local_leaders: bool = false) -> Dictionary:
    if not valid_choice(region_id,level) or encounter_id.is_empty():
        return {"ok":false,"reason":"unknown_region_level_or_encounter"}
    if R24_REGIONS.has(region_id):
        return _spawn_r24(region_id,level,encounter_id,seed,local_leaders)
    var content: Dictionary = REGION_CONTENT[region_id]
    var spec: Dictionary = LEVELS[level]
    var rng := GameRng.new(seed)
    var monsters: Array = []
    var total: int = int(spec["count"])
    # Rare boss/elite roll is made ONCE per encounter, not per frame or target.
    # A level-one boss is rare but is NOT forbidden. It occupies one monster
    # slot in the group; it does not silently spawn an extra 41st actor.
    var include_boss := rng.chance(float(spec["boss_chance"]))
    var elite_count := int(spec["min_elites"])
    if rng.chance(float(spec["elite_chance"])):
        elite_count += 1
    if level <= 2 and include_boss:
        elite_count = 0
    for i in range(total):
        var species_id := str(rng.weighted_pick(content["normal"]))
        if include_boss and i == 0:
            species_id = str(content["boss"])
        elif elite_count > 0 and i == 1:
            species_id = str(content["elite"])
        elif elite_count > 1 and i == 3:
            species_id = str(content["elite"])
        var instance := MonsterCatalogueV2.create_actor(
            species_id,int(content["realm"]),int(content["floor"]),
            "%s/mob_%02d" % [encounter_id,i]
        )
        if not bool(instance.get("ok",false)):
            return instance
        instance["id"] = "mob_%02d" % i
        instance["position"] = Vector2(23.0+float(i%3)*0.8,8.0+float(i/3)*0.9)
        instance["region_id"] = region_id
        instance["difficulty_level"] = level
        var stats: Dictionary = instance["stats"]
        for channel in ["max_hp","attack","defense"]:
            stats[channel] = float(stats[channel])*float(spec["hp" if channel == "max_hp" else channel])
        instance["hp"] = float(stats["max_hp"])
        monsters.append(instance)
    return {"ok":true,"encounter_id":encounter_id,"region_id":region_id,"level":level,
        "monsters":monsters,"reward_seed":seed,"resource_factor":float(spec["yield"]),
        "rare_chance":float(spec["rare"]),
        "has_boss":include_boss,"elite_count":elite_count}

# R3.13 instanced leader adapter: authored difficulty stats, no EXP formula changes.
static var _local_leaders: Dictionary = {}

static func local_leader(region_id: String) -> Dictionary:
    if _local_leaders.is_empty():
        var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/r24_local_leaders.json"))
        if parsed is Dictionary:
            _local_leaders = parsed
    return _local_leaders.get(region_id,{})

# D16 local leader lifecycle candidate: human/immortal/divine bands
# 120/180/240 simulation minutes before the owner's fourfold reduction.
static func local_leader_cooldown_ticks(region_id: String) -> int:
    var row := local_leader(region_id)
    if row.is_empty():
        return 0
    var realm := int(row["realm"])
    var original := 120 if realm <= 10 else (180 if realm <= 20 else 240)
    return maxi(1,ceili(float(original)/float(V63HumanSkillCombatSystem.R24_BOSS_COOLDOWN_DIVISOR)))

static func local_leader_available(state: SimulationState, region_id: String) -> bool:
    var leader := local_leader(region_id)
    if leader.is_empty():
        return false
    var id := str(leader["id"])
    var cooldown := local_leader_cooldown_ticks(region_id)
    for receipt in state.sect.v2_pve_settlement_receipts.values():
        if receipt is Dictionary and str(receipt.get("r24_local_leader_id","")) == id and state.tick < int(receipt.get("settled_tick",0))+cooldown:
            return false
    for saved in state.sect.v2_pve_active_runs.values():
        if not saved is Dictionary or str(saved.get("region_id","")) != region_id:
            continue
        if str(saved.get("r24_local_leader_id","")) == id:
            return false
        # Legacy snapshots only saved the enable flag and deterministic seed.
        if int(saved.get("r24_local_leader_version",0)) == 1 and str(saved.get("v63_boss_id","")).is_empty():
            var level := int(saved.get("difficulty",0))
            if LEVELS.has(level):
                var rng := GameRng.new(int(saved.get("reward_seed",0))+9137)
                if rng.chance(float(LEVELS[level]["boss_chance"])):
                    return false
    return true

static func _create_local_leader(row: Dictionary, level: int, encounter_id: String) -> Dictionary:
    var core := CombatStatsV2.derive(1,1,1,1,0.0)
    if not bool(core.get("ok",false)):
        return core
    var stats: Dictionary = core["stats"].duplicate(true)
    stats.merge(row["stats"],true)
    var difficulty: Dictionary = row["difficulties"][level-1]
    for channel in ["max_hp","attack","defense"]:
        stats[channel] = float(difficulty[channel])
    return {"ok":true,"encounter_id":encounter_id,"species_id":str(row["species_id"]),
        "name":str(row["name"]),"race_id":str(row["race_id"]),"tier":"boss",
        "element":str(row["element"]),"realm_index":int(row["realm"]),
        "floor_index":int(row["floor"]),"behavior_ready":false,"loot_ready":false,
        "hp":float(stats["max_hp"]),"stats":stats,
        "resistances":row["resistances"].duplicate(true),"v2_hit_ids":{}}

static func _spawn_r24(region_id: String, level: int, encounter_id: String, seed: int, local_leaders: bool = false) -> Dictionary:
    var row: Dictionary = R24_REGIONS[region_id]
    var rng := GameRng.new(seed)
    var monsters: Array = []
    var normals: Array = row["normal"]
    for i in range(int(LEVELS[level]["count"])):
        # Cycle the authored source species first, then choose deterministically.
        var species := str(normals[i] if i < normals.size() else normals[rng.randi_range(0,normals.size()-1)])
        var actor := MonsterCatalogueV2.create_r24_actor(species,level,"%s/mob_%02d" % [encounter_id,i])
        if not bool(actor.get("ok",false)):
            return actor
        actor["id"] = "mob_%02d" % i
        actor["position"] = Vector2(23.0+float(i%3)*0.8,8.0+float(i/3)*0.9)
        actor["region_id"] = region_id
        actor["difficulty_level"] = level
        monsters.append(actor)
    var leader: Dictionary = local_leader(region_id) if local_leaders else {}
    var leader_rng := GameRng.new(seed+9137)
    var include_leader := not leader.is_empty() and leader_rng.chance(float(LEVELS[level]["boss_chance"]))
    var result := {"ok":true,"encounter_id":encounter_id,"region_id":region_id,"level":level,
        "monsters":monsters,"reward_seed":seed,"resource_factor":1.0,"rare_chance":0.0,
        "has_boss":include_leader,"elite_count":0}
    if local_leaders:
        result["r24_local_leader_version"] = 1
    if include_leader:
        var original: Dictionary = monsters[0]
        var boss := _create_local_leader(leader,level,str(original["encounter_id"]))
        if not bool(boss.get("ok",false)):
            return boss
        for field in ["id","position","region_id","difficulty_level"]:
            boss[field] = original[field]
        boss["r24_local_leader_id"] = str(leader["id"])
        monsters[0] = boss
        result["r24_local_leader_id"] = str(leader["id"])
    return result

static func _r24_preview_drops(spawn_data: Dictionary) -> Dictionary:
    var row: Dictionary = R24_REGIONS.get(str(spawn_data.get("region_id","")),{})
    var result: Dictionary = {}
    var rng := GameRng.new(int(spawn_data.get("reward_seed",0))+7331)
    for actor in spawn_data.get("monsters",[]):
        for drop in row.get("drops",[]):
            if str(actor.get("species_id","")) == str(drop["species"]) and rng.chance(float(drop["chance"])):
                var id := str(drop["id"])
                result[id] = int(result.get(id,0))+int(drop["qty"])
    return result

# One sect-wide daily ledger: the first claim at the highest verified
# eligible tier pins the day. Existing daily pins and tranche prices remain.
# Called only after claim_reward validates the win and commits its claim flag.
static func _r24_settle_commission(state: SimulationState, region: String) -> int:
    if not state.sect.economy_a_enabled or not R24_REGIONS.has(region):
        return 0
    var day := int(state.tick/EconomySystem.V2_DAY_TICKS)
    var key := "r24-region-day:%d" % day
    var prior: Dictionary = state.sect.economy_a_receipts.get(key,{})
    var row: Dictionary = R24_REGIONS[region]
    var tier := int(row["realm"])
    if prior.is_empty():
        # The current successful claim is already verified here, while its
        # terminal receipt's reward_claimed field is finalized by the caller
        # afterward. Historical regions need both durable claim authorities.
        var highest := tier
        var economy := EconomySystem.new()
        for verified_region in R24_REGIONS:
            var verified_tier := int(R24_REGIONS[verified_region]["realm"])
            if verified_tier > highest and economy.r10_verified_region(state,str(verified_region)):
                highest = verified_tier
        if tier != highest:
            return 0 # Lower-tier farming neither pays nor pins this day.
    if int(prior.get("realm",tier)) != tier:
        return 0
    var count := clampi(int(prior.get("wins",0)),0,3)
    if count >= 3:
        return 0
    var cap := int(row["commissionLT"])
    var amount := int((count+1)*cap/3)-int(count*cap/3)
    if amount <= 0 or state.sect.spirit_stones > EconomySystem.V2_MAX_STONES-amount:
        return 0
    state.sect.spirit_stones += amount
    var daily := {"kind":"r24_region_day","day":day,
        "tick":state.tick,"realm":tier,"wins":count+1,"gross":int(prior.get("gross",0))+amount}
    # Preserve previously settled personal shares; old daily caps are intact.
    if prior.has("merchant_distributed"):
        daily["merchant_distributed"] = int(prior["merchant_distributed"])
        daily["merchant_sect_net"] = int(daily["gross"])-int(daily["merchant_distributed"])
    state.sect.economy_a_receipts[key] = daily
    state.sect.economy_a_event_count += 1
    return amount

# Preview is completely pure: showing the drop panel does NOT grant items.
# The reward contract uses only registered P3.7 materials and resolves once
# for a victorious, genuinely finished MapBattleV2 encounter.
static func preview_reward(spawn_data: Dictionary) -> Dictionary:
    if not bool(spawn_data.get("ok",false)):
        return {}
    var id := str(spawn_data.get("region_id",""))
    var level := int(spawn_data.get("level",0))
    if not valid_choice(id,level):
        return {}
    if R24_REGIONS.has(id):
        return _r24_preview_drops(spawn_data)
    var content: Dictionary = REGION_CONTENT[id]
    var factor := float(LEVELS[level]["yield"])
    var result: Dictionary = {}
    var ids: Array = content["resources"].keys()
    ids.sort()
    for item_id in ids:
        var quantity := maxi(1,int(round(float(content["resources"][item_id])*factor)))
        result[str(item_id)] = quantity
    var rng := GameRng.new(int(spawn_data["reward_seed"])+7331)
    var rare_id := str(content["rare"])
    if rng.chance(float(LEVELS[level]["rare"])):
        result[rare_id] = int(result.get(rare_id,0))+1
    return result

# This source contract is derived from actual authored regions, never caller flags.
static func early_body_sources_ready(state: SimulationState, source_realm: int) -> bool:
    if state == null or not state.sect.p3_7_resources_enabled or source_realm < 1 or source_realm > 6:
        return false
    for location in ["thanh_truc_lam","bach_thach_khe","hac_phong_coc"]:
        if not state.regions.has(StringName(location)):
            return false
    var first: Dictionary = REGION_CONTENT["thanh_truc_lam"]
    var second: Dictionary = REGION_CONTENT["bach_thach_khe"]
    var third: Dictionary = REGION_CONTENT["hac_phong_coc"]
    var registry := ResourceRegistry.new()
    return (
        registry.has(&"thanh_linh_thao") and registry.has(&"tinh_lang_bi") and
        registry.has(&"tu_van_thao") and registry.has(&"linh_tuy") and
        int(first["resources"].get("thanh_linh_thao",0)) > 0 and
        int(second["resources"].get("tu_van_thao",0)) > 0 and
        int(second["resources"].get("tinh_lang_bi",0)) > 0 and
        int(third["resources"].get("tinh_lang_bi",0)) > 0 and
        str(first["rare"]) == "linh_tuy" and LINH_TUY_GUARANTEE_WINS > 0
    )

# This is a PURE estimate of guaranteed EXTRA loot if the encounter is won.
static func preview_body_guarantee(state: SimulationState, spawn_data: Dictionary) -> Dictionary:
    if state == null or str(spawn_data.get("region_id","")) != "thanh_truc_lam":
        return {}
    var old_wins := clampi(int(state.sect.v2_body_material_progress.get(
        "linh_tuy_thanh_truc_wins",0)),0,LINH_TUY_GUARANTEE_WINS-1)
    if old_wins+1 >= LINH_TUY_GUARANTEE_WINS:
        return {"linh_tuy":1}
    return {}

# Only ordinary, canonical finite regional victories with a committed
# terminal roster qualify for personal trade. Boss/Elite, named leaders,
# summons, codex and guaranteed gate materials remain on their old path.
static func _merchant_ordinary_members(state: SimulationState, spawn_data: Dictionary, battle: MapBattleV2) -> Array[String]:
    var result: Array[String] = []
    if not EconomySystem.new().live_business_enabled(state) or not R24_REGIONS.has(str(spawn_data.get("region_id",""))) or bool(spawn_data.get("has_boss",false)) or not str(spawn_data.get("v63_boss_id","")).is_empty() or not str(spawn_data.get("r24_local_leader_id","")).is_empty():
        return result
    var terminal: Dictionary = state.sect.v2_pve_settlement_receipts.get(battle.encounter_id,{})
    if str(terminal.get("outcome","")) != "win" or str(terminal.get("region_id","")) != str(spawn_data.get("region_id","")) or not str(terminal.get("v63_boss_id","")).is_empty() or not str(terminal.get("r24_local_leader_id","")).is_empty():
        return result
    for actor in battle.actors.values():
        if str(actor.get("side","")) == "monster" and (str(actor.get("tier","")) != "normal" or bool(actor.get("v63_summon_no_reward",false)) or not str(actor.get("v63_boss_id","")).is_empty()):
            return result
    var members: Dictionary = terminal.get("members",{})
    for raw_id in members:
        var id := str(raw_id)
        var disciple: DiscipleState = state.disciples.get(StringName(id))
        if disciple != null and DiscipleRealmProgressV2.progression_ready(disciple) and str(battle.actors.get(id,{}).get("side","")) == "disciple":
            result.append(id)
    result.sort()
    return result

# Pure allocation of already-rolled ordinary merchandise. Leave any
# untradeable / full personal stack in the original canonical Warehouse.
static func merchant_regional_goods_plan(state: SimulationState, members: Array[String], items: Dictionary) -> Dictionary:
    var personal: Dictionary = {}
    var common := items.duplicate(true)
    if members.is_empty():
        return {"personal":personal,"warehouse":common}
    var keys: Array = items.keys()
    keys.sort()
    var cursor := 0
    for raw_id in keys:
        var resource := str(raw_id)
        if not EconomySystem.R24_SALE_PRICES.has(resource):
            continue
        var amount := maxi(0,int(items[raw_id]))
        for offset in range(members.size()):
            var index := (cursor+offset)%members.size()
            var id := members[index]
            var actor: DiscipleState = state.disciples.get(StringName(id))
            if actor == null:
                continue
            var share := int(amount/members.size())+(1 if offset < amount%members.size() else 0)
            var owned: Dictionary = personal.get(id,{})
            var room := maxi(0,WarehouseSystem.MAX_SAFE_STACK-int(actor.merchant_goods.get(resource,0)))
            var allocated := mini(room,share)
            if allocated > 0:
                owned[resource] = allocated
                personal[id] = owned
                common[raw_id] = int(common[raw_id])-allocated
        cursor = (cursor+amount)%members.size()
        if int(common[raw_id]) == 0:
            common.erase(raw_id)
    return {"personal":personal,"warehouse":common}

# Only single finite ordinary R1 encounters: the legacy multicamp and
# any actual elite/Boss encounter keep their existing settlement paths.
# Derive the roster from the admitted seed rather than caller reward flags.
static func _ordinary_r1_victory_roster(state: SimulationState,spawn_data: Dictionary,battle: MapBattleV2) -> Dictionary:
    var actual_count := 0
    for actor in battle.actors.values():
        if str(actor.get("side","")) != "monster":
            continue
        if str(actor.get("tier","")) != "normal" or not str(actor.get("v63_boss_id","")).is_empty() or bool(actor.get("v63_summon_no_reward",false)):
            return {"ok":true,"ordinary":false}
        actual_count += 1
    var encounter := str(spawn_data.get("encounter_id",""))
    var region := str(spawn_data.get("region_id",""))
    var level := int(spawn_data.get("level",0))
    var seed := int(spawn_data.get("reward_seed",0))
    if not str(spawn_data.get("v63_boss_id","")).is_empty() or int(spawn_data.get("r24_named_boss_rank_version",0)) != 0:
        return {"ok":false,"reason":"ordinary_r1_unexpected_boss_identity"}
    var admitted: Dictionary = state.sect.v2_pve_active_runs.get(encounter,{})
    if not admitted.is_empty():
        if str(admitted.get("mode","encounter")) != "encounter":
            return {"ok":true,"ordinary":false}
        if str(admitted.get("region_id","")) != region or int(admitted.get("difficulty",0)) != level or int(admitted.get("reward_seed",0)) != seed:
            return {"ok":false,"reason":"ordinary_r1_admitted_source_mismatch"}
    var canonical := spawn(region,level,encounter,seed)
    if not bool(canonical.get("ok",false)) or bool(canonical.get("has_boss",false)) or int(canonical.get("elite_count",0)) != 0 or canonical.get("monsters",[]).size() != actual_count:
        return {"ok":false,"reason":"ordinary_r1_victory_roster_mismatch"}
    for mob in canonical["monsters"]:
        var actual: Dictionary = battle.actors.get(str(mob["id"]),{})
        if str(actual.get("side","")) != "monster" or str(actual.get("tier","")) != "normal" or str(actual.get("species_id","")) != str(mob["species_id"]) or not is_finite(float(actual.get("hp",1.0))) or float(actual.get("hp",1.0)) != 0.0 or not PVF.matches_source(actual,mob,int(spawn_data.get("reward_seed",0))):
            return {"ok":false,"reason":"ordinary_r1_victory_roster_mismatch"}
    return {"ok":true,"ordinary":true,"spawn_data":canonical}

static func claim_reward(state: SimulationState, spawn_data: Dictionary, battle: MapBattleV2,
        preview_overrides: Dictionary = {}) -> Dictionary:
    if not state.sect.p3_7_resources_enabled or battle == null or battle.active:
        return {"ok":false,"reason":"not_final_or_warehouse_disabled"}
    # Continuous world rewards belong exclusively to the HP0 per-life ledger.
    # Enforce the boundary here as well as at HuntingPveRunV2.claim().
    if battle.world_mode:
        return {"ok":false,"reason":"open_world_per_monster_loot_pending"}
    if battle.outcome != "win" or not bool(spawn_data.get("ok",false)):
        return {"ok":false,"reason":"not_victorious"}
    var encounter_id := str(spawn_data.get("encounter_id",""))
    if encounter_id.is_empty() or encounter_id != battle.encounter_id:
        return {"ok":false,"reason":"wrong_encounter"}
    if state.sect.v2_pve_reward_claims.has(encounter_id):
        return {"ok":false,"reason":"duplicate_claim"}
    var region := str(spawn_data.get("region_id",""))
    if REGION_CONTENT.has(region) and not battle.continuous_mode:
        var ordinary_check := _ordinary_r1_victory_roster(state,spawn_data,battle)
        if not bool(ordinary_check.get("ok",false)):
            return ordinary_check
        if bool(ordinary_check.get("ordinary",false)):
            spawn_data = ordinary_check["spawn_data"]
    var loot_identity := encounter_id
    if int(spawn_data.get("r24_named_boss_rank_version",0)) == 1:
        var terminal: Dictionary = state.sect.v2_pve_settlement_receipts.get(encounter_id,{})
        loot_identity = str(terminal.get("r24_boss_life_id",spawn_data.get("r24_boss_life_id",encounter_id)))
        if loot_identity.is_empty():
            return {"ok":false,"reason":"missing_boss_life_identity"}
    if R24_REGIONS.has(region) or int(spawn_data.get("r24_named_boss_rank_version",0)) == 1:
        # Rebuild the exact spawned roster from the saved seed. Confirm every
        # authored actor really reached HP0, including ID and species.
        var canonical := spawn(region,int(spawn_data.get("level",0)),encounter_id,int(spawn_data.get("reward_seed",0)),int(spawn_data.get("r24_local_leader_version",0)) == 1)
        if not bool(canonical.get("ok",false)):
            return canonical
        var named_boss := str(spawn_data.get("v63_boss_id",""))
        if not named_boss.is_empty():
            var installed := V63HumanSkillCombatSystem.install_boss_spawn(canonical,named_boss,int(spawn_data.get("v63_boss_scale_version",0)) == 1,int(spawn_data.get("r24_named_boss_rank_version",0)) == 1)
            if not bool(installed.get("ok",false)):
                return installed
            canonical = installed["spawn_data"]
        var expected: Array = canonical["monsters"]
        for mob in expected:
            var actual: Dictionary = battle.actors.get(str(mob["id"]),{})
            if str(actual.get("side","")) != "monster" or str(actual.get("species_id","")) != str(mob["species_id"]) or not is_finite(float(actual.get("hp",1.0))) or float(actual.get("hp",1.0)) != 0.0 or bool(actual.get("v63_summon_no_reward",false)):
                return {"ok":false,"reason":"r24_victory_roster_mismatch"}
            if str(actual.get("tier","")) != str(mob["tier"]) or not PVF.matches_source(actual,mob,int(spawn_data.get("reward_seed",0))) or str(actual.get("r24_local_leader_id","")) != str(mob.get("r24_local_leader_id","")) or str(actual.get("v63_boss_id","")) != str(mob.get("v63_boss_id","")):
                return {"ok":false,"reason":"r24_leader_roster_mismatch"}
        spawn_data = canonical
    var gear_plan: Dictionary = {"ok":true,"gear":{}}
    if R24EarnedGear.enabled(state):
        var loot_roster := spawn(region,int(spawn_data.get("level",0)),encounter_id,int(spawn_data.get("reward_seed",0)),int(spawn_data.get("r24_local_leader_version",0)) == 1)
        var boss_id := str(spawn_data.get("v63_boss_id",""))
        if bool(loot_roster.get("ok",false)) and not boss_id.is_empty():
            var installed_loot := V63HumanSkillCombatSystem.install_boss_spawn(loot_roster,boss_id,int(spawn_data.get("v63_boss_scale_version",0)) == 1,int(spawn_data.get("r24_named_boss_rank_version",0)) == 1)
            loot_roster = installed_loot.get("spawn_data",{}) if bool(installed_loot.get("ok",false)) else {}
        var verified := bool(loot_roster.get("ok",false))
        var mobs: Array = loot_roster.get("monsters",[])
        if mobs.is_empty():
            verified = false
        for mob in mobs:
            var actual: Dictionary = battle.actors.get(str(mob["id"]),{})
            if str(actual.get("side","")) != "monster" or str(actual.get("species_id","")) != str(mob["species_id"]) or str(actual.get("tier","")) != str(mob["tier"]) or not is_finite(float(actual.get("hp",1.0))) or float(actual.get("hp",1.0)) != 0.0 or bool(actual.get("v63_summon_no_reward",false)) or str(actual.get("r24_local_leader_id","")) != str(mob.get("r24_local_leader_id","")) or str(actual.get("v63_boss_id","")) != str(mob.get("v63_boss_id","")) or not PVF.matches_source(actual,mob,int(spawn_data.get("reward_seed",0))):
                verified = false
                break
        if verified:
            gear_plan = R24EarnedGear.plan_equipment_loot(state,region,mobs,"finite:"+loot_identity)
            if not bool(gear_plan.get("ok",false)):
                return gear_plan
    var items := preview_reward(spawn_data)
    var merchant_members := _merchant_ordinary_members(state,spawn_data,battle)
    var personal_plan := merchant_regional_goods_plan(state,merchant_members,items)
    var warehouse_items: Dictionary = personal_plan["warehouse"]
    var personal_items: Dictionary = personal_plan["personal"]
    # The R24 roster above is canonical. Realm one uses its existing
    # finite legacy spawn but must independently verify the whole roster.
    # No extra award for continuous-world, repeated claim, or summons.
    if R24EarnedGear.enabled(state):
        var supply := enhancement_boss_supply(spawn_data,battle)
        for id in supply:
            items[id] = int(items.get(id,0))+int(supply[id])
            warehouse_items[id] = int(warehouse_items.get(id,0))+int(supply[id])
    var guaranteed := preview_body_guarantee(state,spawn_data)
    for item_id in guaranteed.keys():
        items[item_id] = int(items.get(item_id,0))+int(guaranteed[item_id])
        warehouse_items[item_id] = int(warehouse_items.get(item_id,0))+int(guaranteed[item_id])
    var codex_items := V63SectArchiveSystem.boss_victory_manual(state,spawn_data,battle,preview_overrides)
    for item_id in codex_items:
        items[item_id] = int(items.get(item_id,0))+int(codex_items[item_id])
        warehouse_items[item_id] = int(warehouse_items.get(item_id,0))+int(codex_items[item_id])
    var registry := ResourceRegistry.new()
    var warehouse := WarehouseSystem.new()
    # Preflight ALL items before mutation: all-or-nothing, no partial payout.
    for item_id in items.keys():
        if not registry.has(StringName(item_id)) or int(items[item_id]) <= 0:
            return {"ok":false,"reason":"unregistered_resource"}
    for item_id in warehouse_items:
        var count := int(warehouse_items[item_id])
        if count > warehouse.MAX_SAFE_STACK - warehouse.quantity(state,StringName(item_id)):
            return {"ok":false,"reason":"warehouse_overflow"}
    var ids: Array = warehouse_items.keys()
    ids.sort()
    var old_items := state.sect.warehouse_resources.duplicate(true)
    var old_events := state.sect.warehouse_event_count
    for item_id in ids:
        if not warehouse.add(state,StringName(item_id),int(warehouse_items[item_id])):
            state.sect.warehouse_resources = old_items
            state.sect.warehouse_event_count = old_events
            return {"ok":false,"reason":"warehouse_commit_failed"}
    if not codex_items.is_empty():
        var receipt := V63SectArchiveSystem.record_victory_codex_receipt(state,encounter_id,codex_items,preview_overrides)
        if not bool(receipt.get("ok",false)):
            state.sect.warehouse_resources = old_items
            state.sect.warehouse_event_count = old_events
            return {"ok":false,"reason":"boss_codex_receipt_failed","detail":receipt}
    # Counter advances only after the entire real victorious warehouse claim.
    if str(spawn_data.get("region_id","")) == "thanh_truc_lam":
        var progress := clampi(int(state.sect.v2_body_material_progress.get(
            "linh_tuy_thanh_truc_wins",0)),0,LINH_TUY_GUARANTEE_WINS-1)
        state.sect.v2_body_material_progress["linh_tuy_thanh_truc_wins"] = (
            (progress+1) % LINH_TUY_GUARANTEE_WINS
        )
    # No extra drop is minted; the same claim flag protects all allocations.
    for id in personal_items:
        var owner: DiscipleState = state.disciples[StringName(id)]
        for resource in personal_items[id]:
            owner.merchant_goods[resource] = int(owner.merchant_goods.get(resource,0))+int(personal_items[id][resource])
    var gear_ids := R24EarnedGear.deliver_equipment_loot(state,gear_plan)
    state.sect.v2_pve_reward_claims[encounter_id] = true
    var commission := _r24_settle_commission(state,region)
    var regional_shares := EconomySystem.new().merchant_share_regional_commission(state,merchant_members,commission)
    var rare_blueprint := R24EarnedGear.record_boss_blueprint(state,spawn_data,battle)
    return {"ok":true,"encounter_id":encounter_id,"region_id":spawn_data["region_id"],
        "level":spawn_data["level"],"items":items,"equipment_ids":gear_ids,"regional_commission_lt":commission,"r24_rare_blueprint":rare_blueprint,
        "personal_items":personal_items,"warehouse_items":warehouse_items,"regional_commission_shares":regional_shares}

static func enhancement_boss_supply(spawn_data: Dictionary, battle: MapBattleV2) -> Dictionary:
    if battle == null or battle.active or battle.world_mode or battle.outcome != "win" or str(spawn_data.get("encounter_id","")) != battle.encounter_id:
        return {}
    var region := str(spawn_data.get("region_id",""))
    var level := int(spawn_data.get("level",0))
    var roster := spawn_data
    var realm := 0
    if R24_REGIONS.has(region):
        # Caller claim_reward has already reconstructed and checked this roster.
        realm = int(R24_REGIONS[region]["realm"])
    elif REGION_CONTENT.has(region):
        realm = 1
        if int(spawn_data.get("r24_named_boss_rank_version",0)) != 1:
            roster = spawn(region,level,battle.encounter_id,int(spawn_data.get("reward_seed",0)))
        if not bool(roster.get("ok",false)):
            return {}
    else:
        return {}
    var has_boss := false
    for mob in roster.get("monsters",[]):
        var real: Dictionary = battle.actors.get(str(mob.get("id","")),{})
        if str(real.get("side","")) != "monster" or str(real.get("species_id","")) != str(mob.get("species_id","")) or float(real.get("hp",1.0)) > 0.0 or str(real.get("tier","")) != str(mob.get("tier","")):
            return {}
        if str(mob.get("tier","")) == "boss":
            if not is_equal_approx(float(real.get("max_hp",0.0)),float(mob.get("stats",{}).get("max_hp",-1.0))):
                return {}
            has_boss = true
    return R24EarnedGear.EnhancementV2.boss_supply(realm,level) if has_boss else {}

# PVF01 reads the exact existing finite constructor. No admission, settlement,
# source spawn or real battle caller is changed. local_leaders is preview-only.
static func preview_foundation(region_id: String, level: int, encounter_id: String, seed: int, local_leaders: bool = false) -> Dictionary:
    var source := spawn(region_id,level,encounter_id,seed,local_leaders)
    if not bool(source.get("ok",false)):
        return source
    var framework = preload("res://src/simulation/combat/pve_foundation_v1.gd")
    var registry: Dictionary = framework.load_registry()
    if registry.is_empty():
        return {"ok":false,"reason":"missing_pve_foundation_registry"}
    var previews: Array = []
    for actor in source["monsters"]:
        var result: Dictionary = framework.preview_individual(registry,actor,seed,0)
        if not bool(result.get("ok",false)):
            return result
        previews.append(result)
    return {"ok":true,"preview_only":true,"region_id":region_id,"difficulty":level,"source_has_boss":bool(source.get("has_boss",false)),"individuals":previews}
