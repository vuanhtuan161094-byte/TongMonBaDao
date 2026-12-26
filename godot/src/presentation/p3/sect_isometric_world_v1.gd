class_name SectIsometricWorldV1
extends Node2D

const JX_DIRECT_PREVIEW = preload("res://src/presentation/p3/jx_direct_preview_v1.gd")

# Actual main-scene 2.5D world surface: ENV-02A world geometry, not economy.
# No persistence, construction, Hall levels, unlocked-region grants or new clock.
# Artwork is opt-in ONLY after independently verified game-repo import.
const GRID := Vector2i(192,192)
const CHUNK := 16
const STARTER := Rect2i(72,72,48,48)
const HALF_W := 25.0
const HALF_H := 13.0
const R2_GROUND: Texture2D = preload("res://art/onegame_world_r2/pve_forest_ground_candidate.png")
# Owner-selected neutral stone clearing; open-field PvE only.
const PVE_STONE_CLEARING: Texture2D = preload("res://art/onegame_world_r2/pve_stone_clearing.webp")
# Direct PvE map: existing PXT08 art, no new procedural studio or navigation.
# Four permanent world-art atlas pages. Original raster master and provenance
# are retained in atlas.json; no loose scenery sprites are loaded for R6.
const PVE_ATLAS_ROOT := "res://art/pve_direct_map/atlas/"
const PVE_ATLAS_GROUND: Texture2D = preload("res://art/pve_direct_map/atlas/ground.webp")
const PVE_ATLAS_LOW: Texture2D = preload("res://art/pve_direct_map/atlas/low_vegetation.png")
const PVE_ATLAS_TREES: Texture2D = preload("res://art/pve_direct_map/atlas/trees.png")
const PVE_ATLAS_ROCKS: Texture2D = preload("res://art/pve_direct_map/atlas/rock_landmark.png")
const PVE_ATLAS_LAYER_IDS := ["G02","G03","G05","G04","G07","G06"]
# R2.1: CI547 showed overly sparse interior groves and angular paths. Rounded route corners and added localized interior vegetation masses.
# R2 acceptance requires [pve-video] [pve-atlas] [web-playtest] on a source-changing push; smoke alone is not visual proof.
# Presentation only: neither trail geometry nor scenery is a navigation authority.
const PVE_VISUAL_TRAILS := [
    [Vector2(0,84),Vector2(11.7,80.9),Vector2(17.9,76.9),Vector2(28,66),Vector2(42,61.3),Vector2(49.7,61.1),Vector2(59.3,63.9),Vector2(66.7,67.9),Vector2(80,78),Vector2(95,72),Vector2(107.5,69.7),Vector2(114.7,71.9),Vector2(128,82),Vector2(146,78),Vector2(160,66.3),Vector2(167.5,63.9),Vector2(176.5,66.1),Vector2(182.4,69),Vector2(191,76)],
    [Vector2(28,66),Vector2(21.8,55.1),Vector2(20.9,48.3),Vector2(23.1,38.7),Vector2(22.5,32.4),Vector2(18.5,25.6),Vector2(19.9,21.9),Vector2(27.1,19.1),Vector2(34,19.5),Vector2(44,23.5),Vector2(50.6,24.8),Vector2(60,24)],
    [Vector2(80,78),Vector2(73,62.4),Vector2(73,54.7),Vector2(78,46.3),Vector2(82.6,40.6),Vector2(89.4,34.4),Vector2(92.9,30.2),Vector2(96,24)],
    [Vector2(128,82),Vector2(121,65.6),Vector2(121.2,57),Vector2(126.8,47),Vector2(130.1,38.8),Vector2(132.9,28.2),Vector2(137.1,22.9),Vector2(144.9,20.1),Vector2(152.2,21.4),Vector2(162.8,27.6),Vector2(168.3,28.7),Vector2(173,24)],
    [Vector2(28,66),Vector2(31.1,83.9),Vector2(29.1,93.2),Vector2(21.9,103.8),Vector2(19,110.6),Vector2(19,117.4),Vector2(22.1,122.2),Vector2(29.9,127.8),Vector2(37.8,127.6),Vector2(50.2,121.4),Vector2(57.4,122.5),Vector2(63.6,131.5),Vector2(63.4,139),Vector2(56.6,149),Vector2(54.9,156.3),Vector2(57.1,164.7),Vector2(53.6,169.3),Vector2(42.4,172.7),Vector2(33.8,172.7),Vector2(19,168)],
    [Vector2(95,72),Vector2(99.7,89.2),Vector2(98.8,97.7),Vector2(93.2,107.3),Vector2(92.1,113),Vector2(94.9,118),Vector2(98.9,123.7),Vector2(109,137),Vector2(101.2,149.5),Vector2(98.3,156.3),Vector2(96,168)],
    [Vector2(146,78),Vector2(154.6,93.6),Vector2(160.5,102.8),Vector2(169.5,115.2),Vector2(170.4,122.6),Vector2(161,132),Vector2(150.9,148.4),Vector2(144.9,156.3),Vector2(137.1,164.7),Vector2(138.4,169.8),Vector2(149.6,174.2),Vector2(158.2,174.2),Vector2(173,168)],
    [Vector2(109,137),Vector2(123,128.4),Vector2(128.5,124.7),Vector2(132.5,121.3),Vector2(137.1,121.8),Vector2(144.9,126.2),Vector2(150.9,128.9),Vector2(161,132)]
]
const PVE_VISUAL_PAVILIONS := [Vector2i(111,69),Vector2i(148,153)]
# Authored grove/ridge/meadow/blossom masses. Each row: centre, radii,
# local rotation, sample count, region palette. No regular placement lattice.
const PVE_R2_MASSES := [
    [Vector2(12,8),Vector2(12,7),0.2,9,0],
    [Vector2(39,12),Vector2(13,9),-0.6,10,0],
    [Vector2(77,9),Vector2(14,8),0.1,8,0],
    [Vector2(8,47),Vector2(8,17),-0.4,10,0],
    [Vector2(39,47),Vector2(15,13),0.4,11,0],
    [Vector2(73,47),Vector2(13,15),0.6,8,0],
    [Vector2(118,9),Vector2(12,8),-0.2,8,1],
    [Vector2(152,8),Vector2(14,7),0.2,9,1],
    [Vector2(186,43),Vector2(7,15),0.1,9,1],
    [Vector2(151,48),Vector2(16,14),0.7,11,1],
    [Vector2(8,148),Vector2(7,16),0.1,7,2],
    [Vector2(39,147),Vector2(13,10),-0.6,6,2],
    [Vector2(39,187),Vector2(17,5),0.1,7,2],
    [Vector2(114,101),Vector2(10,10),-0.3,8,3],
    [Vector2(151,143),Vector2(12,10),0.6,8,3],
    [Vector2(183,146),Vector2(8,15),0.5,9,3],
    [Vector2(154,186),Vector2(15,5),-0.1,9,3],
    [Vector2(186,183),Vector2(5,8),0.4,6,3],
    [Vector2(62,87),Vector2(14,8),-0.4,8,0],
    [Vector2(41,111),Vector2(12,8),0.3,6,2]
]
const PVE_STONE_TILE_CELLS := 8
const PVE_STONE_DETAILS: Texture2D = preload("res://art/onegame_world_r2/pve_weathered_stone_details.svg")
const PVE_STREAM_WATER: Texture2D = preload("res://art/onegame_world_r2/pve_stream_water_candidate.png")
const PVE_STREAM_HALF_WIDTH := 2.9 # navigation cells
const PVE_STREAM_TEXTURE_PERIOD := 150.0
const MAP01_MEADOW: Texture2D = preload("res://art/onegame_world_r2/map01_meadow.svg")
const ART09_MAP01 = preload("res://src/presentation/p3/art09_map01_source.gd")
const MASTER_ART = preload("res://src/presentation/p3/map01_master_art.gd")
const IMPERIAL_SPACE = preload("res://src/presentation/p3/map01_imperial_space.gd")
const MAP01_PAVING: Texture2D = preload("res://art/onegame_world_r2/map01_paving.svg")
const SECT_FLAGSTONE: Texture2D = preload("res://art/onegame_world_r2/map01_sect_flagstone.svg")
# Original visual candidates for existing navigable landmarks; no new buildings.
# Reuse actual raster illustrations from the coherent original VIS08 family.
# These are provisional visual roles, not newly authored or approved masters.
# The practice court uses actual stone terrain artwork, not a fake house.
const MAP01_LANDMARKS := {
    "cultivation":preload("res://art/tmb_original_buildings_v5/hall_original_1x.png"),
    "ren_than_duong":preload("res://art/source_a_env02a/env01_assets/terrain/stone_runes.png"),
    "medicine":preload("res://art/tmb_original_buildings_v5/residence_original_1x.png"),
    "gate":preload("res://art/tmb_original_buildings_v5/guidance_original_1x.png")
}
const MAP01_LANDMARK_SIZES := {
    "cultivation":Vector2(228,153),"ren_than_duong":Vector2(166,86),
    "medicine":Vector2(192,149),"gate":Vector2(166,185)
}
const R2_PRODUCER_APRON: Texture2D = preload("res://art/onegame_world_r2/producer_apron.svg")
const R2_BRIDGE: Texture2D = preload("res://art/onegame_world_r2/stone_bridge.svg")
const R2_COURT: Texture2D = preload("res://art/onegame_world_r2/jade_court.svg")
# Original scenic art only: these are not resource nodes, buildings or nav cells.
const R3_SCENERY := {
    "pine":preload("res://art/onegame_world_r2/pine_rock_grove.svg"),
    "garden":preload("res://art/onegame_world_r2/terraced_garden.svg"),
    "stockyard":preload("res://art/onegame_world_r2/producer_stockyard.svg")
}
const R3_SCENERY_CELLS := [
    {"cell":Vector2i(101,78),"art":"pine","scale":0.86},
    {"cell":Vector2i(109,82),"art":"pine","scale":0.88},
    {"cell":Vector2i(115,87),"art":"pine","scale":0.95},
    {"cell":Vector2i(114,96),"art":"stockyard","scale":0.75},
    {"cell":Vector2i(106,103),"art":"stockyard","scale":0.70},
    {"cell":Vector2i(100,105),"art":"garden","scale":0.82},
    {"cell":Vector2i(96,83),"art":"garden","scale":0.84},
    {"cell":Vector2i(79,79),"art":"pine","scale":0.92},
    {"cell":Vector2i(74,81),"art":"pine","scale":0.95},
    {"cell":Vector2i(76,110),"art":"garden","scale":0.85},
    {"cell":Vector2i(81,114),"art":"pine","scale":0.88},
    {"cell":Vector2i(116,105),"art":"pine","scale":0.92},
    {"cell":Vector2i(74,85),"art":"pine","scale":0.92},
    {"cell":Vector2i(77,75),"art":"pine","scale":0.9},
    {"cell":Vector2i(83,74),"art":"pine","scale":0.91},
    {"cell":Vector2i(97,75),"art":"pine","scale":0.92},
    {"cell":Vector2i(112,79),"art":"pine","scale":0.9},
    {"cell":Vector2i(117,82),"art":"pine","scale":0.94},
    {"cell":Vector2i(118,92),"art":"pine","scale":0.88},
    {"cell":Vector2i(118,100),"art":"pine","scale":0.9},
    {"cell":Vector2i(73,114),"art":"pine","scale":0.91},
    {"cell":Vector2i(79,118),"art":"pine","scale":0.9},
    {"cell":Vector2i(85,118),"art":"pine","scale":0.9}
]
const R2_PRODUCERS := {
    "mine":preload("res://art/onegame_world_r2/mine_compact.svg"),
    "linh_forest":preload("res://art/onegame_world_r2/forest_compact.svg"),
    "spirit_field":preload("res://art/onegame_world_r2/field_compact.svg")
}
const R2_FORMATION = preload("res://src/presentation/p3/pve_formation_atlas_v1.gd")
const R2_FACTORY = preload("res://src/presentation/p3/pve_factory_sprite_v1.gd")
const VIEW_SIZE := Vector2(1280,570)
const MAP_SCREEN_OFFSET := Vector2(0,72)
const LEGACY_ANCHOR := Vector2(768,354)
const CENTER_CELL := Vector2(90,92)
const NEW_GAME_FOCUS_CELL := Vector2(94,94)
const APPROVED_FOCUS_CELL := Vector2(96.2,94.8)
# Option B is a presentation-only layout seed in the existing 48x48 starter.
# The model's route origin is the reserved gate point; no actor spawn or
# SimulationState field is changed by this map-only coordinate.
const TYPE_ANCHORS := SectResidenceSiteV1.LEGACY_MAP_ANCHORS
# A deliberate New Game composition: the Hall is the hub, Residence sits to
# the west, Guidance to the south, and Warehouse/Forge form the east work wing.
# This is a versioned visual layout; old saves retain their original anchors.
const TYPE_ANCHORS_NEW_GAME := SectResidenceSiteV1.NEW_GAME_MAP_ANCHORS
const PRODUCER_TYPES := {
    "main_hall":"main_hall",
    "mine":"mine",
    "linh_forest":"linh_forest",
    "spirit_field":"spirit_field",
    "alchemy_hall":"alchemy_hall",
    "residence":"residence"
}
# Deterministic QA display slots for canonical endgame instances. These are
# presentation-only because P3.2 has no persisted per-building placement yet.
# Each row is spaced for touch picking and remains within the 192x192 world.
const PRODUCER_DISTRICTS := {
    "mine":{"origin":Vector2i(16,18),"columns":6,"column_step":6,"row_step":6},
    "linh_forest":{"origin":Vector2i(16,126),"columns":6,"column_step":6,"row_step":6},
    "spirit_field":{"origin":Vector2i(130,72),"columns":8,"column_step":5,"row_step":7},
    "alchemy_hall":{"origin":Vector2i(120,12),"columns":6,"column_step":6,"row_step":6},
    # Deterministic temporary village annex sites; not editable placement.
    "residence":{"origin":Vector2i(86,108),"columns":6,"column_step":6,"row_step":6}
}
const HOUSE_TEXTURES := {
    "main_hall":"pv01_assets/main_hall/510052.png",
    "residence":"pv01_assets/residence/510076.png",
    "guidance":"pv01_assets/guidance/510111.png",
    "warehouse":"pv01_assets/warehouse/510102.png",
    "forge":"pv01_assets/forge/520081.png"
}
# Target rectangles retain each source sprite's measured aspect ratio.
const HOUSE_SIZES := {
    "main_hall":Vector2(300,201),
    "residence":Vector2(174,135.03),
    "guidance":Vector2(182,202.54),
    "warehouse":Vector2(162,138),
    "forge":Vector2(205,164)
}
# Original map-specific worksite vignettes, explicitly NOT Source A,
# NOT approved replacements for the historical missing building art.
# Runtime references are kept separate from the MAP25 SHA-gated inventory.
const MAP_D2_CANDIDATE_SITES := {
    "mine":"res://art/map_d2_candidate/mine_worksite_v1.svg",
    "linh_forest":"res://art/map_d2_candidate/linh_forest_worksite_v1.svg",
    "spirit_field":"res://art/map_d2_candidate/spirit_field_worksite_v1.svg"
}
const REIMAGINED_REVIEW_ONLY_SITES := {
    "alchemy_hall":"res://art/reimagined_source_a_v1/alchemy_hall_3q_v1.svg"
}
const V3_ART = preload("res://src/presentation/uiux/sect_building_art_variant_v3.gd")
const VIS07_APPROVED = preload("res://src/presentation/p3/tmb_approved_building_art_v4.gd")
const VIS08_ORIGINAL_BUILDINGS = preload("res://src/presentation/p3/tmb_original_building_art_v5.gd")
const VIS09_HANDPAINT = preload("res://src/presentation/p3/tmb_handpaint_building_art_v6.gd")
const VIS10_B_DRAFT = preload("res://src/presentation/p3/tmb_rotation_b_candidate_v1.gd")
const VIS11_AB = preload("res://src/presentation/p3/tmb_building_art_ab_v7.gd")
const MAP_D2_SITE_SIZE := {
    "mine":Vector2(166,121),
    "linh_forest":Vector2(166,121),
    "spirit_field":Vector2(166,121)
}
# PV01 renders sprite artwork at the CENTER of each actual static
# footprint (not at the map-model origin cell). This is presentation only.
const HOUSE_FOOTPRINT_CENTERS := {
    "main_hall":Vector2(3.0,2.0),
    "warehouse":Vector2(1.0,0.5),
    "forge":Vector2(1.0,1.0)
}
# DD-09.2: Destination = OUTSIDE the door, not inside the building sprite.
# Entrance offsets are one ground tile beyond the known footprint.
# No roads/entrance graph are needed to accept construction: characters move
# directly to this exterior interaction cell in the sect-only presentation.
# PvE's independent navigation and terrain collision remain unchanged.
const EXTERIOR_DOOR_OFFSETS := {
    "main_hall":Vector2i(3,-1),
    "warehouse":Vector2i(1,-1),
    "forge":Vector2i(1,-1),
    "residence":Vector2i(1,-1),
    "mine":Vector2i(1,3),
    "linh_forest":Vector2i(0,2),
    "spirit_field":Vector2i(0,2),
    "alchemy_hall":Vector2i(1,3),
    "cultivation":Vector2i(0,2),
    "ren_than_duong":Vector2i(0,2),
    "medicine":Vector2i(0,2),
    "guidance":Vector2i(0,2)
}
const ROAD_TEXTURES := {
    "cross":"stone_cross.png",
    "junction":"stone_junction.png",
    "axis_a":"stone_axis_a.png",
    "axis_b":"stone_axis_b.png",
    "branch":"stone_branch.png",
    "scatter":"stone_scatter.png"
}
# Curated, SHA-gated ENV01 props kept off buildings, roads, marker hitboxes,
# and the paved hub. 570183 remains intentionally unused: its semantics are
# not needed to communicate the three districts.
const DECOR_LAYOUT := [
    {"id":"570036","cell":Vector2i(74,92),"scale":0.42},
    {"id":"570037","cell":Vector2i(74,99),"scale":0.44},
    {"id":"570038","cell":Vector2i(76,106),"scale":0.40},
    {"id":"570171","cell":Vector2i(79,108),"scale":0.40},
    {"id":"570172","cell":Vector2i(77,112),"scale":0.40},
    {"id":"570173","cell":Vector2i(73,105),"scale":0.39},
    {"id":"570181","cell":Vector2i(75,103),"scale":0.47},
    {"id":"570182","cell":Vector2i(81,111),"scale":0.46},
    {"id":"570041","cell":Vector2i(75,89),"scale":0.50},
    {"id":"570042","cell":Vector2i(90,78),"scale":0.43},
    {"id":"570043","cell":Vector2i(94,80),"scale":0.47},
    {"id":"570073","cell":Vector2i(111,88),"scale":0.32},
    {"id":"570144","cell":Vector2i(104,100),"scale":0.38},
    {"id":"570399","cell":Vector2i(109,96),"scale":0.43},
    {"id":"570185","cell":Vector2i(99,108),"scale":0.39},
    {"id":"570186","cell":Vector2i(106,110),"scale":0.34},
    {"id":"570187","cell":Vector2i(112,102),"scale":0.38},
    {"id":"570397","cell":Vector2i(103,113),"scale":0.30}
]

# SPAWN_CELL is only the seed used by this presentation preview model.  It is
# aligned to the reserved gate point to produce the requested visual spine.
const SPAWN_CELL := Vector2i(96,102)
const PVE_SPAWN_CELL := Vector2i(95,72)
const ROADS_JUNCTION := Vector2i(89,96)
const COURTYARD_RECT := Rect2i(85,93,8,6)
const COURTYARD_RUNE_CELLS := [Vector2i(89,95),Vector2i(89,97)]
const PRODUCTION_APRON_RECT := Rect2i(94,92,5,6)
const MAP01_PRODUCTION_PLAZA := preload("res://art/onegame_world_r2/map01_production_plaza.svg")
const PVE_JX_VFX_ADAPTER_SCRIPT := preload("res://src/presentation/p3/pve_jx_sword_vfx_adapter_v1.gd")
const A3_SWORD_VFX = preload("res://src/presentation/p3/pve_a3_sword_vfx.gd")
const V8_BLADE_VFX = preload("res://src/presentation/p3/pve_v8_blade_vfx.gd")
const V9_P2_SPELL_VFX = preload("res://src/presentation/p3/pve_v9_p2_spell_vfx.gd")

# Signs are presentation wayfinding, not constructed buildings, loot nodes or
# fake facilities. Coordinates follow the fixed V2 masterplan in SectResidenceSiteV1.
const MASTERPLAN_DISTRICT_SIGNS := [
    {"label":"ĐẠI ĐIỆN","detail":"Điều hành tông môn","cell":Vector2i(86,94),"tone":Color("dfb96f")},
    {"label":"NỘI VIỆN","detail":"Đệ tử · Y quán","cell":Vector2i(79,103),"tone":Color("9bc8a1")},
    {"label":"KHU TU LUYỆN","detail":"Tu vi · Rèn thân","cell":Vector2i(101,83),"tone":Color("86d6d8")},
    {"label":"KHU CHẾ TẠO","detail":"Kho · Luyện khí · Luyện đan","cell":Vector2i(90,108),"tone":Color("e2ad78")},
    {"label":"KHU TÀI NGUYÊN","detail":"Linh điền · Linh lâm · Mỏ","cell":Vector2i(108,94),"tone":Color("b6cf9b")},
    {"label":"SĂN YÊU · XUẤT CHINH","detail":"Cổng ra thế giới","cell":Vector2i(99,105),"tone":Color("e49c88")}
]
const PRODUCER_ROUTE_APPROACH := {
    "mine":Vector2i(0,1),
    "linh_forest":Vector2i(1,0),
    "spirit_field":Vector2i(-1,0)
}

var camera: Camera2D
var surface: Node2D
var display_instances: Array[Dictionary] = []
var selected_visual_site_id := ""
var tiles: Dictionary = {}
var active_chunks: Array[Vector2i] = []
# PERF-WEB-01: keep static sect draw commands while camera moves within the
# pre-existing 170x175 world-visibility buffer. Camera2D still pans every
# frame, and picking uses the exact camera transform; only expensive reauthoring
# of ground/roads/depth-sorted decorations/buildings is rate-limited.
# PvE is deliberately excluded: its VFX and battle state redraw independently.
const SECT_REDRAW_WORLD_DISTANCE := 56.0
const SECT_REDRAW_ZOOM_DELTA := 0.025
var sect_draw_view_initialized := false
var sect_draw_view_position := Vector2.ZERO
var sect_draw_view_zoom := 1.0
# Chunk-local immutable ArrayMesh, cached in memory; purely visual, no save data.
var ground_chunk_meshes: Dictionary = {}
# PVO02: second, cached painterly ground material; R6 visual layer only.
var pve_painterly_edge_meshes: Dictionary = {}
var sect_paving_meshes: Dictionary = {}
# Cached only for the V4 MASTER presentation, never part of road authority.
var master_road_meshes: Dictionary = {}
# View overlays are static once road topology and verified art are loaded.
# Build them once rather than rescanning all 16x16 cells on every draw.
var terrain_overlays_by_chunk: Dictionary = {}
var road_overlays_by_chunk: Dictionary = {}
var draw_revision := 0
var fallback_art_count := 0
var lab_geometry: SectIsoMapModelV1
var map_layout_version := 0
var placement_preview: Dictionary = {}
var masterplan_plots_visible := false
var preview_roads: Dictionary = {}
var static_preview_roads: Dictionary = {}
var residence_layout_signature := ""
var residence_road_signature := ""
var preview_routes: Dictionary = {}
var lab_routes_ready := false
var source_art: SectMap25SourceArt
var master_art := MASTER_ART.new()
var imperial_space := IMPERIAL_SPACE.new()
var imperial_spatial_audit: Dictionary = {}
var imperial_spatial_origins: Array[Dictionary] = []
var imperial_living_bindings: Dictionary = {}
var field_v9 := preload("res://src/presentation/p3/map01_field_v9.gd").new()
var imperial_native_textures: Dictionary = {}
# A bounded grace cache for original native textures, separate from VEG-R4.
# Never evict current draw resources; keep up to 32 MiB of older resources.
const NATIVE_BASE_GRACE_BYTES := 32*1024*1024
var _native_base_epoch := 0
var _native_base_touched: Dictionary = {}
var _native_base_sizes: Dictionary = {}
var _native_base_visible_bytes := 0
var _native_base_retained_bytes := 0
var _native_base_evictions := 0
var _native_base_loads := 0
var _native_static_draw_count := 0
const ENV_R1_ROOT := "res://art/map01/imperial_native/"
const ENV_R1_BUDGET := 112 * 1024 * 1024
var _env_r1_checked := false
var _env_r1_variants: Dictionary = {}
var _env_r1_textures: Dictionary = {}
var _env_r1_used: Dictionary = {}
var _env_r1_bytes := 0
var _env_r1_active := false
var _env_r1_last_receipt := ""
var _veg_r4_variants: Dictionary = {}
var _art_c1_base: Dictionary = {}
var _art_c1_used: Dictionary = {}
var _art_c1_missing: Array[String] = []
var _env_variant_directory := "environment_r1/"
var _veg_r4_annex: Dictionary = {}
var _veg_r4_low_textures: Dictionary = {}
var _veg_r4_annex_textures: Dictionary = {}
var _veg_r4_reserved_bytes := 0
var _veg_r4_low_loaded_bytes := 0
var _veg_r4_annex_loaded_bytes := 0
var _veg_r4_used: Dictionary = {}
var _veg_r4_failures: Array[String] = []
var _detail_selected: Dictionary = {}
var _detail_sizes: Dictionary = {}
var _detail_loaded_bytes := 0
var _native_lod_receipt: Dictionary = {}
const VEG_R4_RECEIPT_SHA := "2fc88c2b3168b1ace5f52a45e2939ce663a88941dbf37cd6c30aaf6cafdd85bb"
const NATIVE_PREMIUM_SHADER = preload("res://art/onegame_world_r2/native_premium_surface.gdshader")
const NATIVE_PREMIUM_GRASS = preload("res://art/onegame_world_r2/native_detail_grass.svg")
const NATIVE_PREMIUM_STONE = preload("res://art/onegame_world_r2/native_detail_stone.svg")
const NATIVE_PREMIUM_WOOD = preload("res://art/onegame_world_r2/native_detail_wood.svg")
const NATIVE_PREMIUM_SURFACE_POLICY := "R1_GRASS_STONE_WOOD_V2"
var _native_premium_surface: ShaderMaterial
const IMPERIAL_NATIVE_MIN_ZOOM := 0.025
const IMPERIAL_NATIVE_MAX_ZOOM := 2.40
var imperial_native_active := false
var imperial_native_draw_logged := false
var imperial_native_input_rows: Array[Dictionary] = []
var imperial_native_repeat_overridden := false
var imperial_native_repeat_before := CanvasItem.TEXTURE_REPEAT_PARENT_NODE
var imperial_native_rows: Array[Dictionary] = []
var imperial_native_draw_rows: Array[Dictionary] = []
# Evidence of the actual texture submitted by the native draw pass, not the UI toggle.
var forge_b2_last_drawn_layer: String = ""
# Actual native draw command, independent of the logical roof toggle.
var field_v9_last_drawn_layer: String = ""
var imperial_native_pick_masks: Dictionary = {}
var imperial_annex_road: ArrayMesh
var imperial_annex_signature := ""
var imperial_native_last_reason := "source_absent"
var master_activation_logged := false
var render_art: Dictionary = {}
# Experimental visual-only artwork is separate from source_art.status().
var candidate_site_art: Dictionary = {}
# VIS-10: transient rotation preview only. No persisted building direction
# exists in BuildingState; default remains approved A for all 5 houses + mine.
var vis10_b_preview_enabled := false
var vis10_preview_directions: Dictionary = {}
# VIS-07 original Mine asset state, used by bounded 1x LOD (no per-frame loads).
var vis07_mine_owner_art_loaded := false
# Presentation-only; never persisted or used as production authority.
var variant_v3_textures: Dictionary = {}
var variant_v3_running_ids: Dictionary = {}
var decoration_items_by_chunk: Dictionary = {}
# Visual-only suppression of decorative plants under real House footprints.
var house_reserved_tiles: Dictionary = {}
var pve_static_draw_queue: Array[Dictionary] = []
var pve_detailed_site_ids: Dictionary = {}
var pve_static_queue_dirty := true
var pve_static_queue_camera_position := Vector2.ZERO
var pve_static_queue_zoom := 0.0
var pve_static_queue_chunks: Array[Vector2i] = []
var pve_static_queue_selected_site := ""
var pve_static_queue_has_view := false
var art_loaded_count := 0
var art_source_status: Dictionary = {}
var pve_landscape := false
var pve_path_cells: Dictionary = {}
var pve_obstacle_cells: Dictionary = {}
var pve_navigation: Dictionary = {}
var pve_topology: Dictionary = {}
var pve_battle: MapBattleV2
var pve_view_rows: Dictionary = {}
var pve_render_positions: Dictionary = {}
var pve_target_positions: Dictionary = {}
var pve_actor_actions: Dictionary = {}
# Transient rendering direction: maintain facing after movement or a cast/hit.
var pve_actor_facings: Dictionary = {}
# Presentation only: consume the same fresh receipt stream as the existing VFX.
var pve_damage_feedback: Array[Dictionary] = []
const PVE_FEEDBACK_LIMIT := 96
const PVE_FEEDBACK_LIFETIME := 0.95
const PVE_CORPSE_SECONDS := 1.15
var pve_ground_texture: Texture2D
var pve_open_field_ground_texture: Texture2D
var pve_world_atlas_pages: Dictionary = {}
var pve_world_atlas_entries: Dictionary = {}
var pve_world_atlas_textures: Dictionary = {}
var pve_world_atlas_used: Dictionary = {}
var pve_world_atlas_decals: Dictionary = {}
var pve_world_atlas_mask_cache: Dictionary = {}
var pve_ambient_mask: Texture2D
# Non-live art review profile; the R01 production path remains the default.
var pve_realm_art_profile: Dictionary = {}
static var pve_golden_quiet_ground_cache: Texture2D
var pve_polish_fringe_mesh: ArrayMesh
const PVE_POLISH_FRINGE := 9
var pve_daylight: CanvasModulate
var pve_weather: Dictionary = {}
var pve_dust: Array[Dictionary] = []
var pve_dust_last: Dictionary = {}
var pve_damage_font: Font
const PVE_BASIC_CONTACT := preload("res://art/pve_v7/basic_contact_6cel.svg")
const PVE_BASIC_CONTACT_SECONDS := 0.24
# Contact atlas cels are 128px; at 28 projected pixels they read as a short
# torso-sized accent at the native hunt camera instead of covering the actors.
const PVE_BASIC_CONTACT_SIZE := 28.0
const PVE_SCHOOL_CONTACT := {
    "spear":preload("res://art/pve_v8/spear_contact_6cel.svg"),
    "bow":preload("res://art/pve_v8/bow_contact_6cel.svg"),
    "palm":preload("res://art/pve_v8/palm_contact_6cel.svg"),
    "dual_blade":preload("res://art/pve_v8/dual_blade_contact_6cel.svg")
}
var pve_clock := 0.0
var r18_player = preload("res://src/presentation/p3/r18_motion.gd").new()
var dasheng_visual = preload("res://src/presentation/p3/dasheng_boss_visual_v1.gd").new()
var dasheng_visual_enabled := false
func enable_private_dasheng_visual(directory: String) -> bool:
    dasheng_visual_enabled = dasheng_visual.prepare(directory)
    return dasheng_visual_enabled

var r18_ids: Dictionary = {}
func enable_r18_visuals(directory: String, ids: Array) -> void:
    r18_player = preload("res://src/presentation/p3/r18_motion.gd").new()
    r18_player.pack = directory
    r18_player.links = OS.get_environment("TMB_R18_LINKS")
    r18_ids.clear()
    for actor_id in ids:
        r18_ids[str(actor_id)] = true

var _pve_last_visual_encounter_id := ""
var pve_source_atlas := CombatV5SourceAAtlas.new()
const PVE_MONSTER_ANIMATION_ATLAS_SCRIPT := preload("res://src/presentation/p3/monster_animation_atlas_v1.gd")
var pve_monster_animation_atlas = PVE_MONSTER_ANIMATION_ATLAS_SCRIPT.new()
var pve_jx_sword_vfx = PVE_JX_VFX_ADAPTER_SCRIPT.new()
var pve_a3_sword_vfx = A3_SWORD_VFX.new()
var pve_r2_formation = R2_FORMATION.new()
var pve_r2_factory = R2_FACTORY.new()
var pve_v8_blade_vfx = V8_BLADE_VFX.new()
var pve_v9_p2_spell_vfx = V9_P2_SPELL_VFX.new()
var pve_selected_actor_ids: Array[String] = []
var pve_mini_texture: Texture2D
var pve_camera_initialized := false
var pve_performance_logging_enabled := false
var pve_vfx_advance_count := 0
var pve_vfx_advance_usec_total := 0
var pve_vfx_advance_usec_max := 0
const PVE_TREE_ASSETS := ["570036","570037","570038"]
const PVE_BAMBOO_ASSETS := ["570041","570042","570043"]
const PVE_ROCK_ASSETS := ["570073"]
const PVE_RARE_AUTUMN_ASSETS := ["570171","570172","570173"]
const PVE_RARE_BLOSSOM_ASSETS := ["570181","570182","570185","570186","570187"]
const PVE_FOREST_ASSETS := PVE_TREE_ASSETS + PVE_BAMBOO_ASSETS + PVE_ROCK_ASSETS + PVE_RARE_AUTUMN_ASSETS + PVE_RARE_BLOSSOM_ASSETS
const PVE_BRIDGE_ROWS := [32,92,150]


func configure_map_layout_version(version: int) -> void:
    # This must be called before add_child(), because _ready() seeds its road
    # presentation from the same layout version as the canonical save marker.
    map_layout_version = version if version in [2,3,4] else 0

func anchors_for_layout(version: int = -1) -> Dictionary:
    var resolved := map_layout_version if version < 0 else version
    return SectResidenceSiteV1.map_anchors(resolved)

func anchor_for(destination: StringName, version: int = -1) -> Vector2i:
    return Vector2i(anchors_for_layout(version).get(str(destination),Vector2i(90,92)))

func set_placement_preview(preview: Dictionary) -> void:
    placement_preview = preview.duplicate(true)
    queue_redraw()

func set_masterplan_plots_visible(enabled: bool) -> void:
    masterplan_plots_visible = enabled
    queue_redraw()

func clear_placement_preview() -> void:
    placement_preview.clear()
    queue_redraw()

func _ready() -> void:
    pve_performance_logging_enabled = OS.get_environment("TMB_PVE_PERF_LOG") == "1"
    camera = Camera2D.new()
    camera.name = "SectIsoCamera2D"
    camera.enabled = true
    camera.position = project(CENTER_CELL)
    camera.zoom = Vector2.ONE
    add_child(camera)
    surface = Node2D.new()
    surface.name = "SectIsoChunkWorld"
    surface.z_index = -8
    add_child(surface)
    set_process(false)
    # An actual Node2D world with Camera2D lives only inside its own SubViewport.
    # The parent Control HUD is intentionally outside this camera transform.
    if pve_landscape:
        _seed_pve_landscape()
    else:
        _seed_env02a_geometry()
    static_preview_roads = preview_roads.duplicate(true)
    _load_verified_source_art()
    _update_chunks()
    set_process(pve_landscape)

static func pve_biome_profile_for_route(route_id: String) -> Dictionary:
    # Presentation lookup ONLY. Never create a gameplay route or unlock a map.
    if not HuntingMapV2.R24_REGIONS.has(route_id):
        return {}
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://art/pve_direct_map/realm_landscape_profiles.json"))
    if raw is Dictionary:
        for row: Dictionary in raw.get("profiles",[]):
            if str(row.get("route_id",""))==route_id and int(row.get("realm",0))==int(HuntingMapV2.R24_REGIONS[route_id]["realm"]):
                return row.duplicate(true)
    return {}

func configure_pve_landscape(art_review_realm: int = 1) -> void:
    # R01 remains the original live open-world renderer. R02-R30 use the
    # same art renderer for batch review and finite R24 encounter views.
    pve_landscape = true
    if art_review_realm <= 1:
        return
    pve_realm_art_profile=pve_biome_profile_for_route("hunt_r%02d"%art_review_realm)

func _seed_pve_landscape() -> void:
    lab_geometry = SectIsoMapModelV1.new(GRID,PVE_SPAWN_CELL)
    _prepare_pve_ground_art()
    _prepare_pve_open_field_ground_art()
    # One tiny atmospheric alpha mask, shared by shadow and sun patches.
    # It is not a replacement for authored vegetation or skill source art.
    var mask := Image.create(64,64,false,Image.FORMAT_RGBA8)
    for y in range(64):
        for x in range(64):
            var distance := (Vector2(x,y)-Vector2(31.5,31.5)).length()/31.5
            mask.set_pixel(x,y,Color(1.0,1.0,1.0,1.0-smoothstep(0.1,1.0,distance)))
    pve_ambient_mask = ImageTexture.create_from_image(mask)
    pve_daylight = CanvasModulate.new()
    pve_daylight.name = "PveAmbientLight"
    pve_daylight.color = Color.WHITE
    add_child(pve_daylight)
    var number_font := FontVariation.new()
    number_font.base_font = ThemeDB.fallback_font
    number_font.variation_embolden = 0.9
    number_font.variation_transform = Transform2D(Vector2(1,0),Vector2(-0.12,1),Vector2.ZERO)
    pve_damage_font = number_font
    apply_pve_navigation(pve_open_field_navigation_grid(),false)
    lab_routes_ready = true

# Keep the original master unchanged; regrade the live landscape once.
func _prepare_pve_ground_art() -> void:
    var source := R2_GROUND.get_image()
    if source == null or source.is_empty():
        pve_ground_texture = R2_GROUND
        return
    if source.is_compressed() and source.decompress() != OK:
        pve_ground_texture = R2_GROUND
        return
    source.convert(Image.FORMAT_RGBA8)
    source.resize(512,512,Image.INTERPOLATE_LANCZOS)
    source.adjust_bcs(1.04,0.82,0.76)
    for y in range(source.get_height()):
        for x in range(source.get_width()):
            var c := source.get_pixel(x,y)
            var earth := Color(0.45,0.55,0.34).lerp(Color(0.83,0.83,0.65),c.get_luminance())
            source.set_pixel(x,y,c.lerp(earth,0.36))
    pve_ground_texture = ImageTexture.create_from_image(source)

# PVO01: quieter existing ground artwork, with original texture as fallback.
# This is a view-only derivative, not a new map or navigation authority.
func _prepare_pve_open_field_ground_art() -> void:
    pve_open_field_ground_texture=PVE_ATLAS_GROUND
    pve_world_atlas_pages={"ground":PVE_ATLAS_GROUND,"low_vegetation":PVE_ATLAS_LOW,"trees":PVE_ATLAS_TREES,"rock_landmark":PVE_ATLAS_ROCKS}
    var biome:=not pve_realm_art_profile.is_empty()
    var registry: String="biome_atlas.json" if biome else "atlas.json"
    var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PVE_ATLAS_ROOT+registry))
    if not raw is Dictionary:
        push_error("PVE WORLD ATLAS missing registry")
        return
    var entries: Dictionary = raw.get("entries",{})
    var pages: Dictionary = raw.get("pages",{})
    if entries.size()!=(83 if biome else 43) or pages.size()!=(5 if biome else 4):
        push_error("PVE WORLD ATLAS invalid page or region count")
        return
    if biome:
        pve_world_atlas_pages.clear()
        for page_id in pages:
            var info: Dictionary=pages[page_id]
            var texture:=load(PVE_ATLAS_ROOT+str(info["file"])) as Texture2D
            if texture==null or texture.get_size()!=Vector2(float(info["size"][0]),float(info["size"][1])):
                push_error("PVE BIOME invalid texture "+str(page_id))
                return
            pve_world_atlas_pages[str(page_id)]=texture
        pve_open_field_ground_texture=pve_world_atlas_pages.get("biome_ground") as Texture2D
        if _pve_uses_natural_ground():
            var natural: Dictionary=pve_realm_art_profile["natural_ground"]
            var path:=PVE_ATLAS_ROOT+str(natural["file"])
            var texture:=load(path) as Texture2D
            if texture==null or texture.get_size()!=Vector2(3072,3072):
                push_error("Natural terrain page missing or invalid")
                return
            # Separate texture page, original 83 regions and all other realms unchanged.
            pve_open_field_ground_texture=texture
            var natural_page_id: String="r04_natural_shared" if _pve_uses_natural_cave() else ("r03_natural_shared" if _pve_uses_natural_basin() else "r02_natural")
            pve_world_atlas_pages[natural_page_id]=texture
            entries=entries.duplicate(true)
            entries[_pve_base_ground_id()]={"page":natural_page_id,"rect":[0,0,3072,3072]}
        elif _pve_is_golden():
            pve_open_field_ground_texture=_pve_quiet_ground_page(pve_open_field_ground_texture,entries)
            pve_world_atlas_pages["biome_ground"]=pve_open_field_ground_texture
    if _pve_uses_premium_cave():
        # Additive realm-specific atlas. The original 126 registry entries stay intact.
        var premium: Variant=JSON.parse_string(FileAccess.get_file_as_string(PVE_ATLAS_ROOT+str(pve_realm_art_profile["premium_atlas"])))
        if not premium is Dictionary or (premium.get("entries",{}) as Dictionary).size()!=73 or (premium.get("pages",{}) as Dictionary).size()!=4:
            push_error("R04 premium atlas invalid")
            return
        entries=entries.duplicate(true)
        for premium_page_id in premium["pages"]:
            var page_info: Dictionary=premium["pages"][premium_page_id]
            var premium_texture:=load(PVE_ATLAS_ROOT+str(page_info["file"])) as Texture2D
            if pve_world_atlas_pages.has(premium_page_id) or premium_texture==null or premium_texture.get_size()!=Vector2(float(page_info["size"][0]),float(page_info["size"][1])):
                push_error("R04 premium page invalid "+str(premium_page_id))
                return
            pve_world_atlas_pages[premium_page_id]=premium_texture
        for premium_id in premium["entries"]:
            if entries.has(premium_id):
                push_error("R04 duplicate atlas region "+str(premium_id))
                return
            entries[premium_id]=premium["entries"][premium_id]
    for id in entries:
        var row: Dictionary=entries[id]
        var page: Texture2D=pve_world_atlas_pages.get(str(row["page"])) as Texture2D
        var bounds: Array=row["rect"]
        var rect:=Rect2(Vector2(float(bounds[0]),float(bounds[1])),Vector2(float(bounds[2]),float(bounds[3])))
        if page==null or not Rect2(Vector2.ZERO,page.get_size()).encloses(rect):
            push_error("PVE WORLD ATLAS invalid rect "+str(id))
            return
        var tex:=AtlasTexture.new()
        tex.atlas=page
        tex.region=rect
        tex.filter_clip=true
        pve_world_atlas_textures[str(id)]=tex
    pve_world_atlas_entries=entries
    print("PVE_WORLD_ATLAS_READY pages=",pve_world_atlas_pages.size()," regions=",entries.size())

func _pve_uses_natural_ground() -> bool:
    return int(pve_realm_art_profile.get("realm",0)) in [2,3,4] and bool(pve_realm_art_profile.get("natural_baked_ground",false))

func _pve_uses_natural_basin() -> bool:
    return int(pve_realm_art_profile.get("realm",0))==3 and _pve_uses_natural_ground()

func _pve_uses_natural_cave() -> bool:
    return int(pve_realm_art_profile.get("realm",0))==4 and _pve_uses_natural_ground()

func _pve_uses_premium_cave() -> bool:
    return _pve_uses_natural_cave() and not str(pve_realm_art_profile.get("premium_atlas", "")).is_empty()

func _pve_is_golden() -> bool:
    return bool(pve_realm_art_profile.get("golden_art",false))

# Retain the verified source page and UV registry. Derive a cached view-only
# page with reduced spatial frequency and contrast, independently per tile.
# No source pixels are overwritten and R01 never enters this branch.
static func _pve_quiet_ground_page(source: Texture2D, entries: Dictionary) -> Texture2D:
    if pve_golden_quiet_ground_cache!=null:
        return pve_golden_quiet_ground_cache
    var image:=source.get_image()
    if image==null or image.is_empty():
        return source
    if image.is_compressed() and image.decompress()!=OK:
        return source
    image.convert(Image.FORMAT_RGBA8)
    for raw_id in entries:
        var id:=str(raw_id)
        var row: Dictionary=entries[id]
        if str(row["page"])!="biome_ground":
            continue
        var box: Array=row["rect"]
        var rect:=Rect2i(int(box[0]),int(box[1]),int(box[2]),int(box[3]))
        var tile:=image.get_region(rect)
        var hazard:=id in ["BG_lava","BG_deep_water","BG_shallow_water","BG_ice"]
        var divisor:=3 if hazard else 6
        tile.resize(maxi(16,rect.size.x/divisor),maxi(16,rect.size.y/divisor),Image.INTERPOLATE_LANCZOS)
        tile.resize(rect.size.x,rect.size.y,Image.INTERPOLATE_CUBIC)
        var brightness:=0.86 if id in ["BG_ash","BG_basalt","BG_obsidian"] else 1.0
        tile.adjust_bcs(brightness,0.78 if hazard else 0.54,0.82 if hazard else 0.66)
        image.blit_rect(tile,Rect2i(Vector2i.ZERO,rect.size),rect.position)
        # Replicate processed edges into the existing four-pixel gutter.
        for side in range(4):
            var left:=tile.get_region(Rect2i(0,0,1,rect.size.y))
            var right:=tile.get_region(Rect2i(rect.size.x-1,0,1,rect.size.y))
            image.blit_rect(left,Rect2i(0,0,1,rect.size.y),rect.position-Vector2i(side+1,0))
            image.blit_rect(right,Rect2i(0,0,1,rect.size.y),rect.position+Vector2i(rect.size.x+side,0))
            var top:=tile.get_region(Rect2i(0,0,rect.size.x,1))
            var bottom:=tile.get_region(Rect2i(0,rect.size.y-1,rect.size.x,1))
            image.blit_rect(top,Rect2i(0,0,rect.size.x,1),rect.position-Vector2i(0,side+1))
            image.blit_rect(bottom,Rect2i(0,0,rect.size.x,1),rect.position+Vector2i(0,rect.size.y+side))
    pve_golden_quiet_ground_cache=ImageTexture.create_from_image(image)
    return pve_golden_quiet_ground_cache

func _pve_base_ground_id() -> String:
    return str(pve_realm_art_profile.get("ground","G01"))

func _pve_layer_ground_id(layer: int) -> String:
    if pve_realm_art_profile.is_empty():
        return str(PVE_ATLAS_LAYER_IDS[layer])
    return str(pve_realm_art_profile["ground_layers"][layer])

func _pve_fringe_ground_id() -> String:
    return str(pve_realm_art_profile.get("fringe","G04"))

func _pve_material_uvs(id: String, cell: Vector2i) -> PackedVector2Array:
    if _pve_uses_natural_ground() and id==_pve_base_ground_id():
        # The entire authored 224-cell material domain includes fringe.
        # Shared cell vertices use identical world UVs, no tile wrapping.
        var uv0:=(Vector2(cell)+Vector2(16.0,16.0))/224.0
        var step_uv:=1.0/224.0
        return PackedVector2Array([uv0,uv0+Vector2(step_uv,0),uv0+Vector2(step_uv,step_uv),uv0+Vector2(0,step_uv)])
    if pve_realm_art_profile.is_empty():
        return master_meadow_uvs(cell)
    # Each periodic material has its own stable repeat scale and phase.
    # Do not rotate authored isometric raster art or sample outside its rect.
    var seed: int=posmod(id.hash(),997)
    var period:=8+seed%5
    if id=="BG_city_paving" or id=="BG_wet_paving" or id=="BG_divine_paving":
        period=8
    var uv0:=Vector2(posmod(cell.x+seed,period),posmod(cell.y+int(seed/7),period))/float(period)
    var step_uv:=1.0/float(period)
    return PackedVector2Array([uv0,uv0+Vector2(step_uv,0),uv0+Vector2(step_uv,step_uv),uv0+Vector2(0,step_uv)])

func _pve_atlas_uvs(id: String, coordinates: PackedVector2Array) -> PackedVector2Array:
    if not pve_world_atlas_entries.has(id):
        return coordinates
    var entry: Dictionary=pve_world_atlas_entries[id]
    var bounds: Array=entry["rect"]
    var page: Texture2D=pve_world_atlas_pages[str(entry["page"])]
    var origin:=Vector2(float(bounds[0]),float(bounds[1]))
    var extent:=Vector2(float(bounds[2]),float(bounds[3]))
    var result:=PackedVector2Array()
    for uv in coordinates:
        result.append((origin+uv*extent)/page.get_size())
    return result

func pve_world_atlas_receipt() -> Dictionary:
    var receipt: Dictionary={"pages":pve_world_atlas_pages.size(),"regions":pve_world_atlas_entries.size(),"drawn_ids":pve_world_atlas_used.keys()}
    if _pve_uses_natural_ground():
        receipt["ground_derivative"]="PXT08_R3_shared_land_cave_rock_layers" if _pve_uses_natural_cave() else ("PXT08_R3_shared_land_AT03_basin_layers" if _pve_uses_natural_basin() else "PXT08_R3_AT07_AT08_offline_world_bake")
        if _pve_uses_premium_cave():
            receipt["ground_derivative"]="R04_premium_v3_baked_chamber_lighting"
        receipt["natural_page_sha256"]=str(pve_realm_art_profile["natural_ground"]["sha256"])
        receipt["composition"]="authored_golden_masses"
        return receipt
    if _pve_is_golden():
        receipt["ground_derivative"]="quiet_cached_native_image" if pve_golden_quiet_ground_cache!=null else "source_fallback"
        receipt["composition"]="authored_golden_masses"
    return receipt

static func pve_stream_center_x(y: float) -> float:
    return 97.0+sin(y*0.052)*17.0+sin(y*0.117)*5.0

static func pve_bridge_at(cell: Vector2i) -> bool:
    for bridge_y in PVE_BRIDGE_ROWS:
        var center_x := roundi(pve_stream_center_x(float(bridge_y)))
        if absi(cell.y-bridge_y) <= 1 and absi(cell.x-center_x) <= 3:
            return true
    return false

static func pve_forest_layout() -> Array[Dictionary]:
    var rows: Array[Dictionary] = []
    var clearings: Array[Vector2i] = [PVE_SPAWN_CELL]
    for row in range(4):
        for column in range(5):
            clearings.append(Vector2i(roundi((float(column)+0.5)*float(GRID.x)/5.0),roundi((float(row)+0.5)*float(GRID.y)/4.0)))
    var asset_index := 0
    for y in range(4,188,5):
        for x in range(4,188,5):
            var cell := Vector2i(x,y)
            if absf(float(x)-pve_stream_center_x(float(y))) < 8.0:
                continue
            var clear := false
            for clearing in clearings:
                if Vector2(cell-clearing).length_squared() < 49.0:
                    clear = true
                    break
            if clear:
                continue
            var hash_value := posmod(x*1103515245+y*12345+20261026,2147483647)
            if hash_value%100 >= 42:
                continue
            var roll := hash_value%100
            var palette: Array = PVE_TREE_ASSETS
            if roll >= 48 and roll < 82:
                palette = PVE_BAMBOO_ASSETS
            elif roll >= 82 and roll < 94:
                palette = PVE_ROCK_ASSETS
            elif roll >= 94 and roll < 98:
                palette = PVE_RARE_AUTUMN_ASSETS
            elif roll >= 98:
                palette = PVE_RARE_BLOSSOM_ASSETS
            var selected_asset := str(palette[posmod(asset_index+hash_value,palette.size())])
            rows.append({"id":selected_asset,"cell":cell,"scale":0.53 if hash_value%3 == 0 else (0.45 if hash_value%3 == 1 else 0.38)})
            asset_index += 1
    return rows

# The legacy Source A topology stays addressable for existing in-progress
# saves and pinned evidence. New hunts explicitly use the flat R6 profile.
static func pve_open_field_navigation_grid() -> Dictionary:
    var blocked := PackedByteArray()
    blocked.resize(GRID.x*GRID.y)
    var identity := "tmb-open-field-r6|%s|%s|20x15|all-walkable" % [str(GRID),str(PVE_SPAWN_CELL)]
    return {"width":GRID.x,"height":GRID.y,"blocked":blocked,
        "source_blob_sha":identity.sha1_text(),"source_map":PveOpenWorldTopologyV1.OPEN_FIELD_MAP}

func is_pve_open_field() -> bool:
    return str(pve_navigation.get("source_map","")) == PveOpenWorldTopologyV1.OPEN_FIELD_MAP

func apply_pve_navigation(navigation: Dictionary,rebuild: bool = true) -> void:
    if str(pve_navigation.get("source_blob_sha","")) == str(navigation.get("source_blob_sha","")) and not pve_navigation.is_empty():
        return
    pve_navigation = navigation.duplicate(true)
    pve_navigation["blocked"] = PackedByteArray(navigation.get("blocked",[]))
    pve_obstacle_cells.clear()
    pve_path_cells.clear()
    preview_roads.clear()
    pve_topology.clear()
    var blocked: PackedByteArray = pve_navigation["blocked"]
    for y in range(GRID.y):
        for x in range(GRID.x):
            if int(blocked[y*GRID.x+x]) != 0:
                pve_obstacle_cells[Vector2i(x,y)] = true
    if not is_pve_open_field():
        var astar := _pve_astar()
        var start := PVE_SPAWN_CELL
        for row in range(4):
            for column in range(5):
                var center := Vector2i(roundi((float(column)+0.5)*float(GRID.x)/5.0),roundi((float(row)+0.5)*float(GRID.y)/4.0))
                var target := PveOpenWorldTopologyV1._nearest_walkable(pve_navigation,center)
                if target.x < 0:
                    continue
                for cell in astar.get_id_path(start,target):
                    pve_path_cells[cell] = true
                start = target
    preview_roads = pve_path_cells.duplicate(true)
    pve_mini_texture = _pve_minimap_texture(pve_navigation,pve_path_cells)
    ground_chunk_meshes.clear()
    pve_painterly_edge_meshes.clear()
    if rebuild:
        _cache_static_overlays()
        _update_chunks()
        queue_redraw()

static func pve_navigation_grid() -> Dictionary:
    var blocked := PackedByteArray()
    blocked.resize(GRID.x*GRID.y)
    for cell in _pve_obstacles():
        if cell.x >= 0 and cell.y >= 0 and cell.x < GRID.x and cell.y < GRID.y:
            blocked[cell.y*GRID.x+cell.x] = 1
    var identity := "sect-isometric-env02a-pve-v1|%s|%s|%s" % [str(GRID),str(PVE_SPAWN_CELL),str(PVE_BRIDGE_ROWS)]
    for row in pve_forest_layout():
        identity += "|%s:%s" % [str(row["id"]),str(row["cell"])]
    return {"width":GRID.x,"height":GRID.y,"blocked":blocked,"source_blob_sha":identity.sha1_text(),"source_map":"sect_isometric_source_a_pve_v1"}

static func _pve_obstacles() -> Dictionary:
    var result: Dictionary = {}
    for y in range(GRID.y):
        var center_x := pve_stream_center_x(float(y))
        for x in range(maxi(0,floori(center_x)-2),mini(GRID.x,ceili(center_x)+3)):
            var cell := Vector2i(x,y)
            if not pve_bridge_at(cell):
                result[cell] = true
    for row in pve_forest_layout():
        var cell: Vector2i = row["cell"]
        for oy in range(-1,2):
            for ox in range(-1,2):
                var blocked_cell := cell+Vector2i(ox,oy)
                if blocked_cell.x >= 0 and blocked_cell.y >= 0 and blocked_cell.x < GRID.x and blocked_cell.y < GRID.y and not pve_bridge_at(blocked_cell):
                    result[blocked_cell] = true
    return result

func _pve_astar() -> AStarGrid2D:
    var nav := AStarGrid2D.new()
    nav.region = Rect2i(Vector2i.ZERO,GRID)
    nav.cell_size = Vector2.ONE
    nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
    nav.update()
    for cell in pve_obstacle_cells:
        nav.set_point_solid(cell,true)
    return nav

static func _pve_minimap_texture(navigation: Dictionary,path_cells: Dictionary = {}) -> Texture2D:
    var image := Image.create(GRID.x,GRID.y,false,Image.FORMAT_RGBA8)
    var blocked: PackedByteArray = navigation["blocked"]
    for y in range(GRID.y):
        for x in range(GRID.x):
            var cell := Vector2i(x,y)
            var color := Color("54794f") if int(blocked[y*GRID.x+x]) == 0 else Color("334b39")
            if str(navigation.get("source_map","")) == PveOpenWorldTopologyV1.OPEN_FIELD_MAP:
                var at := Vector2(cell)
                var grass := pve_painterly_edge_alpha(at)
                var region := _pve_visual_region(at)
                var forest: Color = [Color("456246"),Color("586748"),Color("78935d"),Color("596d4b")][region]
                color=Color("aa9771").lerp(forest,grass)
                if _pve_direct_path_alpha(at)>0.35:
                    color=Color("92947d")
            else:
                if absf(float(x)-pve_stream_center_x(float(y))) <= 2.5:
                    color = Color("538786")
                if pve_bridge_at(cell):
                    color = Color("a18e64")
                elif path_cells.has(cell):
                    color = Color("9b8b5e")
            image.set_pixel(x,y,color)
    return ImageTexture.create_from_image(image)

# Reuse the ENV02A lab's exact AStarGrid2D/doorway geometry. This model
# owns ONLY procedural visual roads in the SubViewport, never player layout
# or paid construction. It is rebuilt from static content, never saved.
func _seed_env02a_geometry() -> void:
    var spawn := SectResidenceSiteV1.gate_for_layout(map_layout_version)
    var junction := SectResidenceSiteV1.junction_for_layout(map_layout_version)
    lab_geometry = SectIsoMapModelV1.new(GRID,spawn)
    var anchors := anchors_for_layout()
    for kind in ["main_hall","warehouse","forge"]:
        var origin: Vector2i = anchors[kind]
        var placement := lab_geometry.place(kind,kind,origin)
        if not bool(placement.get("ok",false)):
            lab_routes_ready = false
            push_warning("ISO_ENV02A_PREVIEW_SEED "+kind+" "+str(placement.get("reason","")))
            return
    lab_routes_ready = true
    var hall := lab_geometry.get_building("main_hall")
    var store := lab_geometry.get_building("warehouse")
    var forge := lab_geometry.get_building("forge")
    var hdoor: Vector2i = lab_geometry.doorway("main_hall",hall["origin"],0)
    var sdoor: Vector2i = lab_geometry.doorway("warehouse",store["origin"],0)
    var fdoor: Vector2i = lab_geometry.doorway("forge",forge["origin"],0)
    var segments := [
        {"id":"gate_to_courtyard","from":spawn,"to":junction},
        {"id":"courtyard_to_main_hall","from":junction,"to":hdoor},
        {"id":"courtyard_to_warehouse","from":junction,"to":sdoor},
        {"id":"courtyard_to_forge","from":junction,"to":fdoor},
        {"id":"courtyard_to_mine","from":junction,"to":anchors["mine"]+PRODUCER_ROUTE_APPROACH["mine"]},
        {"id":"courtyard_to_linh_forest","from":junction,"to":anchors["linh_forest"]+PRODUCER_ROUTE_APPROACH["linh_forest"]},
        {"id":"courtyard_to_spirit_field","from":junction,"to":anchors["spirit_field"]+PRODUCER_ROUTE_APPROACH["spirit_field"]},
        {"id":"courtyard_to_residence","from":junction,"to":anchors["residence"]},
        {"id":"courtyard_to_cultivation","from":junction,"to":anchors["cultivation"]}
    ]
    # The previous seed rebuilt a full 192x192 AStarGrid2D for each of
    # nine road routes, then three more times to recheck the doorways.
    # Keep ONE presentation-only navigation grid and update weights as each
    # road becomes available. This is equivalent to rebuilding from roads,
    # but avoids 11 redundant rebuilds and duplicate geometry traversal.
    var route_navigation: AStarGrid2D = lab_geometry._navigation()
    if map_layout_version >= 2:
        for kind in ["ren_than_duong","medicine","guidance","alchemy_hall"]:
            segments.append({"id":"courtyard_to_"+kind,"from":junction,"to":anchors[kind]+Vector2i(0,2)})
    for segment in segments:
        if not _record_preview_route(str(segment["id"]),segment["from"],segment["to"],route_navigation):
            lab_routes_ready = false
            push_warning("ISO_ENV02A_PREVIEW_ROUTE_FAILED %s %s -> %s" % [str(segment["id"]),str(segment["from"]),str(segment["to"])])
    for kind in ["main_hall","warehouse","forge"]:
        var placed: Dictionary = lab_geometry.get_building(kind)
        var door: Vector2i = lab_geometry.doorway(kind,placed["origin"],0)
        if route_navigation.is_point_solid(spawn) or route_navigation.is_point_solid(door) or route_navigation.get_id_path(spawn,door).is_empty():
            lab_routes_ready = false
    queue_redraw()

func _record_preview_route(route_id: String, from_cell: Vector2i, to_cell: Vector2i, shared_navigation: AStarGrid2D = null) -> bool:
    var bounds := SectResidenceSiteV1.construction_bounds(map_layout_version)
    if not bounds.has_point(from_cell) or not bounds.has_point(to_cell):
        return false
    # Optional argument retains the old independent route probe contract.
    var navigation: AStarGrid2D = shared_navigation if shared_navigation != null else lab_geometry._navigation()
    var route: Array[Vector2i] = navigation.get_id_path(from_cell,to_cell)
    if route.is_empty():
        return false
    for cell in route:
        if not bounds.has_point(cell) or lab_geometry.occupied(cell):
            return false
    preview_routes[route_id] = route.duplicate()
    for cell in route:
        preview_roads[cell] = true
        if cell not in lab_geometry.roads and lab_geometry.toggle_road(cell):
            # Apply same scale as SectIsoMapModelV1._navigation(), so shared
            # route searches make identical path choices to full rebuilds.
            navigation.set_point_weight_scale(cell,0.7)
    return true

# Exact-SHA gated, individually optional Source A images. Fail-closed:
# no texture is drawn just because a file happens to have the correct name.
func _master_required() -> bool:
    return not pve_landscape and map_layout_version >= SectResidenceSiteV1.ISOMETRIC_LAYOUT

func _master_active() -> bool:
    return _master_required() and master_art.ready

func _load_master_perimeter() -> void:
    # Preserve existing V4 accent cells, including the gate opening.
    var aliases := {"rock":"rock_cluster","bamboo":"bamboo","peach":"peach","pond":"pond"}
    for tile: Vector2i in ART09_MAP01.ACCENTS:
        var kind := str(aliases[ART09_MAP01.ACCENTS[tile]])
        var row := master_art.entry_for_decor(kind)
        var tex := row["texture"] as Texture2D
        var chunk := Vector2i(tile.x/CHUNK,tile.y/CHUNK)
        if not decoration_items_by_chunk.has(chunk):
            decoration_items_by_chunk[chunk] = []
        (decoration_items_by_chunk[chunk] as Array).append({
            "world":project(Vector2(tile)),"texture":tex,
            "scale":minf(0.5,minf(120.0/tex.get_width(),115.0/tex.get_height())),
            "cell":tile,"anchor":row["anchor"]
        })

# Native source preparation belongs to the same MAP01 renderer. Never
# switch coordinates or draw layers before canonical binding is verified.
func prepare_imperial_space(source_root: String = IMPERIAL_SPACE.ROOT) -> bool:
    if pve_landscape:
        return false
    return imperial_space.load_source(source_root)

# The real MAP01 scene updates the exact same native job binding index
# from its existing AT13 resolver. No scene duplicates, fabricated actors
# or native activation while canonical placement is unresolved.
func update_imperial_living_bindings(state: SimulationState, jobs: Dictionary) -> void:
    if pve_landscape or not imperial_space.living_source_ready:
        return
    imperial_living_bindings = imperial_space.bind_live_jobs(state,jobs).duplicate(true)
    if imperial_native_active and field_v9.active:
        if field_v9.update(state,jobs,imperial_space):
            queue_redraw()
        # Preserve annexes and all non-Field jobs; old primary Field anchors
        # cannot survive after their physical source has been replaced.
        for key in imperial_living_bindings.keys():
            var previous: Dictionary=imperial_living_bindings[key]
            if str(previous.get("building_id",""))==field_v9.field_id and str(previous.get("profession",""))=="herbalism":
                imperial_living_bindings.erase(key)
        for key in field_v9.actors:
            var actor: Dictionary=field_v9.actors[key]
            if not bool(actor.get("visual_only",false)):
                imperial_living_bindings[key]=actor
        art_source_status["field_v9"]="active_candidate"
    art_source_status["imperial_living_candidates"] = imperial_living_bindings.size()
    art_source_status["imperial_living_holds"] = imperial_space.living_holds.duplicate()

# One native ground draw consumer on the production renderer, not a scene
# or a second map. Call only as part of the eventual native activation pass.
# Keep the current V4 draw intact until its replacement is physically bound.
# Golden production sect R1 — presentation candidate only. No new land,
# building, navigation, simulation, source-manifest or Save authority.
const GOLDEN_SECT_FLOOR_PATH := "res://art/map01/golden_sect/FL02_plaza_overlay.png"
const GOLDEN_SECT_FLOOR_SHA := "995bfc420a30ab62f236d488f63953cc135a026fc81ec5b83882643fb7f6bee5"
var golden_sect_floor_enabled := false
var golden_sect_floor_draw_count := 0
var golden_sect_floor_texture: Texture2D
var golden_sect_floor_quad := PackedVector2Array()

func enable_golden_sect_floor_candidate() -> bool:
    if pve_landscape or not imperial_native_active or not imperial_space.ready or not imperial_space.living_source_ready:
        print("GOLDEN_SECT_FLOOR_REJECT native_or_living_not_ready")
        return false
    # Opt-in only; raw source must be the exact owner-approved derivative.
    if not FileAccess.file_exists(GOLDEN_SECT_FLOOR_PATH):
        print("GOLDEN_SECT_FLOOR_REJECT exact_overlay_missing")
        return false
    if FileAccess.get_sha256(GOLDEN_SECT_FLOOR_PATH)!=GOLDEN_SECT_FLOOR_SHA:
        print("GOLDEN_SECT_FLOOR_REJECT overlay_digest_mismatch")
        return false
    # JSON.parse_string decodes numbers as floats. Compare the four numeric
    # coordinates explicitly, without changing source geometry or accepting
    # strings, rounded values, or a different plaza.
    var source_ok := false
    for row: Dictionary in imperial_space.roads:
        if str(row.get("id",""))!="hall_plaza":
            continue
        var raw: Variant = row.get("rect",[])
        if not raw is Array or raw.size()!=4:
            break
        var numeric := true
        for value: Variant in raw:
            if typeof(value)!=TYPE_INT and typeof(value)!=TYPE_FLOAT:
                numeric=false
                break
        if numeric:
            source_ok=float(raw[0])==88.0 and float(raw[1])==34.0 and float(raw[2])==36.0 and float(raw[3])==10.0
        break
    if not source_ok:
        print("GOLDEN_SECT_FLOOR_REJECT hall_plaza_registration")
        return false
    var im := Image.load_from_file(GOLDEN_SECT_FLOOR_PATH)
    if im==null or im.is_empty() or im.get_size()!=Vector2i(1024,1024):
        print("GOLDEN_SECT_FLOOR_REJECT invalid_overlay_image")
        return false
    golden_sect_floor_texture=ImageTexture.create_from_image(im)
    # Existing CI282 medallion bounds x103..109/y36..42 at z1.535;
    # eight-cell art quad remains inside the existing hall plaza.
    golden_sect_floor_quad.clear()
    for point: Vector2 in [Vector2(102,35),Vector2(110,35),Vector2(110,43),Vector2(102,43)]:
        golden_sect_floor_quad.append(imperial_space.project_native(point,1.535))
    golden_sect_floor_enabled=true
    queue_redraw()
    return true

func _draw_golden_sect_floor(view: Rect2) -> void:
    if not golden_sect_floor_enabled or golden_sect_floor_texture==null or golden_sect_floor_quad.size()!=4:
        return
    var box := Rect2(golden_sect_floor_quad[0],Vector2.ZERO)
    for point: Vector2 in golden_sect_floor_quad:
        box=box.expand(point)
    if not box.intersects(view):
        return
    draw_polygon(golden_sect_floor_quad,PackedColorArray([Color.WHITE]),PackedVector2Array([Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]),golden_sect_floor_texture)
    golden_sect_floor_draw_count+=1

func draw_imperial_native_ground(view: Rect2) -> bool:
    if pve_landscape or not imperial_space.ready or not imperial_space.residence_extension_ready or not master_art.ready:
        return false
    var meadow := master_art.material_texture("meadow")
    if meadow == null:
        return false
    # Texture repeat is a CanvasItem state, not a per-draw snapshot. Keep it
    # enabled throughout the native view so world-space meadow UVs repeat.
    if not imperial_native_repeat_overridden:
        imperial_native_repeat_before = texture_repeat
        imperial_native_repeat_overridden = true
    texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
    for row: Dictionary in imperial_space.visible_residence_terrain(view):
        draw_mesh(row["mesh"] as ArrayMesh,null)
    for row: Dictionary in imperial_space.visible_layer_tiles("ground",view):
        var path := str(row["path"])
        var texture := _env_r1_texture(path)
        if texture == null:
            return false
        draw_texture_rect(texture,row["rect"],false)
    return true

func _load_verified_source_art() -> void:
    imperial_native_input_rows.clear()
    source_art = SectMap25SourceArt.new()
    render_art.clear()
    candidate_site_art.clear()
    vis07_mine_owner_art_loaded = false
    variant_v3_textures.clear()
    decoration_items_by_chunk.clear()
    master_road_meshes.clear()
    if _master_required():
        if master_art.load_all(true):
            _load_master_perimeter()
            terrain_overlays_by_chunk.clear()
            road_overlays_by_chunk.clear()
            art_source_status = {"master_ready":true,"accepted_count":32,"source":MASTER_ART.MASTER_SHA,"manifest_sha256":MASTER_ART.MANIFEST_SHA}
            art_loaded_count = 32
            if not master_activation_logged:
                master_activation_logged = true
                print("MAP01 MASTER ACTIVE "+MASTER_ART.MANIFEST_SHA+" textures=32")
                if master_art.imperial_active:
                    print("MAP01 IMPERIAL R1 ACTIVE "+MASTER_ART.IMPERIAL_SHA+" manifest="+master_art.imperial_manifest_sha256)
            art_source_status["imperial_active"] = master_art.imperial_active
            art_source_status["imperial_manifest_sha256"] = master_art.imperial_manifest_sha256
            if FileAccess.file_exists(IMPERIAL_SPACE.ROOT.path_join("manifest.json")):
                if prepare_imperial_space():
                    imperial_space.load_living_source(IMPERIAL_SPACE.ROOT.path_join("living"))
            art_source_status["imperial_native_space"] = imperial_space.status
            fallback_art_count = 0
            pve_static_queue_dirty = true
            queue_redraw()
            return
        # V4 is now committed with the entire required pack. Never quietly
        # resurrect the rejected art on this production layout.
        art_source_status = {"master_ready":false,"error":master_art.status}
        art_loaded_count = 0
        push_error("MAP01 MASTER REQUIRED: "+master_art.status)
        queue_redraw()
        return
    # V3 is additive; if any PNG is absent the canonical worksite fallback stays visible.
    for path_v3 in V3_ART.all_paths():
        if not ResourceLoader.exists(path_v3, "Texture2D"):
            continue
        var tex_v3 := ResourceLoader.load(path_v3) as Texture2D
        if tex_v3 != null and tex_v3.get_width() > 0 and tex_v3.get_height() > 0:
            variant_v3_textures[path_v3] = tex_v3
    # Godot-imported candidate SVGs may be unavailable; fall back to the
    # original honest marker. Never add them to verified MAP25 art status.
    for kind in MAP_D2_CANDIDATE_SITES:
        var candidate_path := str(MAP_D2_CANDIDATE_SITES[kind])
        # Avoid a noisy invalid resource lookup when a candidate SVG was not
        # included/imported in a partial checkout or export. Source A assets
        # remain separately SHA-gated and their original paths are unchanged.
        if not ResourceLoader.exists(candidate_path,"Texture2D"):
            continue
        var candidate := ResourceLoader.load(candidate_path) as Texture2D
        if candidate != null:
            candidate_site_art[kind] = candidate
    # VIS-11: six independent native A/B pairs, exactly extracted from
    # the owner's selected art sheet. Legacy assets are rollback only.
    var new_mine := VIS11_AB.texture_for(&"mine",&"A")
    if new_mine != null:
        candidate_site_art["mine"] = new_mine
        vis07_mine_owner_art_loaded = true
    else:
        var handpaint_mine := VIS09_HANDPAINT.texture_for(&"mine")
        if handpaint_mine != null:
            candidate_site_art["mine"] = handpaint_mine
            vis07_mine_owner_art_loaded = true
    for house in HOUSE_TEXTURES:
        var key := str(HOUSE_TEXTURES[house])
        var asset: Texture2D = VIS11_AB.texture_for(StringName(house),&"A")
        if asset == null:
            asset = VIS08_ORIGINAL_BUILDINGS.texture_for(StringName(house))
        if asset != null:
            render_art[key] = asset
    for key in ["stone_courtyard","stone_variant","stone_border","stone_runes"]:
        var rel := "env01_assets/terrain/%s.png" % key
        var terrain := source_art.texture_for(rel)
        if terrain != null:
            render_art[rel] = terrain
    for key in ROAD_TEXTURES:
        var rel := "env01_assets/roads/%s" % str(ROAD_TEXTURES[key])
        var paving := source_art.texture_for(rel)
        if paving != null:
            render_art[rel] = paving
    var occupied: Dictionary = {}
    for landmark in ["main_hall","warehouse","forge"]:
        if lab_geometry != null:
            var placed: Dictionary = lab_geometry.get_building(landmark)
            if not placed.is_empty():
                for tile in lab_geometry.cells_for(landmark,placed["origin"],0):
                    occupied[tile] = true
    # PvE uses an unobstructed visual field; saved collision is retained below.
    var placement_rows: Array = _pve_meadow_scenery() if pve_landscape else []
    for item in placement_rows:
        var tile: Vector2i = item["cell"]
        if pve_landscape:
            if preview_roads.has(tile):
                continue
        else:
            if not STARTER.has_point(tile) or occupied.has(tile) or preview_roads.has(tile):
                continue
            var marker_clear := true
            for raw_anchor in anchors_for_layout().values():
                if (tile-Vector2i(raw_anchor)).length_squared() <= 9:
                    marker_clear = false
                    break
            if not marker_clear or COURTYARD_RECT.has_point(tile):
                continue
        var art_id := str(item["id"])
        # Existing brightly colored crystal and floating spire sprites
        # belong to combat scenery, not the everyday sect production yard.
        if not pve_landscape and art_id in ["570073","570144","570399","570397"]:
            art_id = str(PVE_TREE_ASSETS[posmod(tile.x+tile.y,PVE_TREE_ASSETS.size())])
        var rel := "env01_assets/vegetation/%s.png" % art_id
        var vegetation: Texture2D=null
        var direct_anchor:=Vector2(0.5,0.94)
        var atlas_height:=0.0
        if pve_landscape and is_pve_open_field():
            vegetation=pve_world_atlas_textures.get(art_id) as Texture2D
            if vegetation!=null:
                var entry: Dictionary=pve_world_atlas_entries[art_id]
                var pivot: Array=entry["anchor"]
                direct_anchor=Vector2(float(pivot[0]),float(pivot[1]))
                atlas_height=float(entry["visible_height"])
                rel="pve_atlas/"+art_id
        else:
            vegetation=source_art.texture_for(rel)
        if pve_landscape and not is_pve_open_field():
            # The topology's density roll was also used as a species roll,
            # making every accepted prop a normal tree. Keep the exact saved
            # obstacle grid and choose a separate display-only species.
            var species_roll := posmod(tile.x*7919+tile.y*104729+tile.x*tile.y*31,100)
            var species: Array = PVE_TREE_ASSETS
            if species_roll >= 47 and species_roll < 74:
                species = PVE_BAMBOO_ASSETS
            elif species_roll >= 74 and species_roll < 86:
                species = PVE_ROCK_ASSETS
            elif species_roll >= 86 and species_roll < 94:
                species = PVE_RARE_AUTUMN_ASSETS
            elif species_roll >= 94:
                species = PVE_RARE_BLOSSOM_ASSETS
            var alternative := "env01_assets/vegetation/%s.png" % str(species[posmod(tile.x*31+tile.y*17,species.size())])
            var alternative_texture := source_art.texture_for(alternative)
            if alternative_texture != null:
                vegetation = alternative_texture
                rel = alternative
        if vegetation != null:
            render_art[rel] = vegetation
            var chunk := Vector2i(tile.x/CHUNK,tile.y/CHUNK)
            if not decoration_items_by_chunk.has(chunk):
                decoration_items_by_chunk[chunk] = []
            (decoration_items_by_chunk[chunk] as Array).append({
                "world":project(Vector2(tile)+(Vector2(0.5,0.5) if pve_landscape else Vector2.ZERO)),
                "texture":vegetation,
                "scale":float(item.get("height",64.0))/maxf(1.0,atlas_height if atlas_height>0.0 else float(vegetation.get_height())) if pve_landscape else minf(0.35,float(item["scale"])*0.82),
                "direct_anchor":direct_anchor,
                "atlas_visible_height":atlas_height,
                "direct_kind":art_id,
                "flip_h":bool(item.get("flip_h",false)),
                "cell":tile
            })
    if not pve_landscape:
        # MAP01: restrained perimeter landscaping. Keep the view open,
        # with no forest belt or vegetation over construction plots.
        var angled := map_layout_version >= SectResidenceSiteV1.ISOMETRIC_LAYOUT
        var forest_bounds := SectResidenceSiteV1.construction_bounds(map_layout_version).grow(20) if angled else STARTER.grow(32)
        var stride := 2
        # Curated exterior positions: 16 main accents, not a procedural forest.
        var landscape_sites: Array[Vector2i] = []
        if angled:
            landscape_sites.assign([
                Vector2i(64,60),Vector2i(65,76),Vector2i(65,94),Vector2i(64,108),
                Vector2i(132,61),Vector2i(131,72),Vector2i(132,101),Vector2i(130,112),
                Vector2i(77,50),Vector2i(92,51),Vector2i(108,50),Vector2i(121,51),
                Vector2i(74,118),Vector2i(88,117),Vector2i(103,118),Vector2i(119,117)
            ])
        else:
            for y in range(forest_bounds.position.y,forest_bounds.end.y,stride):
                for x in range(forest_bounds.position.x,forest_bounds.end.x,stride):
                    landscape_sites.append(Vector2i(x,y))
        for tile in landscape_sites:
            var x := tile.x
            var y := tile.y
            if not Rect2i(Vector2i.ZERO,GRID).has_point(tile):
                continue
            var distance := sect_estate_distance(project(Vector2(tile)),map_layout_version)
            if distance < 48.0 or distance > 420.0:
                continue
            var tree_point := project(Vector2(tile))
            var gate_point := project(Vector2(SectResidenceSiteV1.gate_for_layout(map_layout_version)))
            if map_layout_version >= SectResidenceSiteV1.ISOMETRIC_LAYOUT:
                if tile.x >= 123 and absi(tile.y-86) <= 4:
                    continue
            elif map_layout_version >= SectResidenceSiteV1.APPROVED_LAYOUT and tree_point.y > SECT_ESTATE_MID_Y+SECT_ESTATE_HALF_HEIGHT-25.0 and absf(tree_point.x-gate_point.x) < 145.0:
                continue
            if not angled and posmod(x*17+y*31+x*y,7) == 0:
                continue
            var species: Array = PVE_TREE_ASSETS
            if angled:
                # A few small rocks and bamboo accents among the trees.
                var selector := posmod(x*17+y*31+x*y,11)
                if selector < 2:
                    species = PVE_ROCK_ASSETS
                elif selector < 4:
                    species = PVE_BAMBOO_ASSETS
                elif selector == 4:
                    species = PVE_RARE_BLOSSOM_ASSETS
            # Only replace the existing accepted perimeter slots, outside the estate.
            # Imported art remains presentation-only; no new collision or route.
            if angled and ART09_MAP01.ACCENTS.has(tile):
                var art09_kind := str(ART09_MAP01.ACCENTS[tile])
                var art09_texture := ART09_MAP01.texture_for(art09_kind)
                if art09_texture != null:
                    var art09_chunk := Vector2i(tile.x/CHUNK,tile.y/CHUNK)
                    if not decoration_items_by_chunk.has(art09_chunk):
                        decoration_items_by_chunk[art09_chunk] = []
                    var art09_scale := ART09_MAP01.fit_scale(art09_kind,Vector2(150,130))
                    (decoration_items_by_chunk[art09_chunk] as Array).append({
                        "world":tree_point,"texture":art09_texture,
                        "scale":art09_scale,"cell":tile,
                        "anchor":ART09_MAP01.anchor_for(art09_kind)
                    })
                    continue
            var tree_id := str(species[posmod(x*7+y*11,species.size())])
            var rel := "env01_assets/vegetation/%s.png" % tree_id
            var tree := source_art.texture_for(rel)
            if tree == null:
                continue
            render_art[rel] = tree
            var chunk := Vector2i(tile.x/CHUNK,tile.y/CHUNK)
            if not decoration_items_by_chunk.has(chunk):
                decoration_items_by_chunk[chunk] = []
            var jitter := Vector2(float(posmod(x*13+y*7,5)-2)*0.33,float(posmod(x*11+y*3,5)-2)*0.33)
            var extent_scale := 0.32+float(posmod(x*3+y*5,9))*0.035
            if angled:
                jitter *= 1.35
                extent_scale = 0.35+float(posmod(x*3+y*5,5))*0.03
                if distance < 100.0:
                    extent_scale *= 0.78
            (decoration_items_by_chunk[chunk] as Array).append({
                "world":project(Vector2(tile)+jitter),"texture":tree,
                "scale":extent_scale,"cell":tile
            })
    _cache_static_overlays()
    pve_static_queue_dirty = true
    art_source_status = source_art.status()
    art_loaded_count = int(art_source_status.get("accepted_count",0))
    # The user is not shown an invented Source A completion status.
    fallback_art_count = HOUSE_TEXTURES.size()-_verified_house_art_count()
    queue_redraw()

# Deterministic, presentation-only scattering; the R6 navigation identity,
# spawn positions and collision remain byte-for-byte unchanged.
# Four regional scenery treatments, with uneven borders.
static func _pve_visual_region(cell: Vector2) -> int:
    return (1 if cell.x>96.0+9.0*sin(cell.y*0.045) else 0)+(2 if cell.y>96.0+7.0*cos(cell.x*0.052) else 0)

static func _pve_visual_camp_center(cell: Vector2) -> Vector2:
    var column := clampi(floori(cell.x*5.0/float(GRID.x)),0,4)
    var row := clampi(floori(cell.y*4.0/float(GRID.y)),0,3)
    return Vector2(roundi((float(column)+0.5)*GRID.x/5.0),roundi((float(row)+0.5)*GRID.y/4.0))

static func _pve_visual_camp_distance(cell: Vector2) -> float:
    return minf(cell.distance_to(_pve_visual_camp_center(cell)),cell.distance_to(Vector2(PVE_SPAWN_CELL)))

static func _pve_visual_trail_distance(cell: Vector2) -> float:
    var best := 12.0
    for route_index in range(PVE_VISUAL_TRAILS.size()):
        var route: Array = PVE_VISUAL_TRAILS[route_index]
        # Normalized clearance: main trail wider, side paths narrow and natural.
        var width_factor := 1.0 if route_index==0 else 0.62
        for i in range(1,route.size()):
            var a: Vector2 = route[i-1]
            var b: Vector2 = route[i]
            if cell.x<minf(a.x,b.x)-best or cell.x>maxf(a.x,b.x)+best or cell.y<minf(a.y,b.y)-best or cell.y>maxf(a.y,b.y)+best:
                continue
            best=minf(best,cell.distance_to(Geometry2D.get_closest_point_to_segment(cell,a,b))/width_factor)
    return best

static func _pve_visual_low_prop_safe(cell: Vector2) -> bool:
    var centre := _pve_visual_camp_center(cell)
    if _pve_visual_camp_distance(cell)<7.5:
        return false
    for ordinal in range(15):
        var inner := ordinal<10
        var angle := TAU*float(ordinal if inner else ordinal-10)/(10.0 if inner else 5.0)
        if not inner:
            angle+=PI/10.0
        if cell.distance_to(centre+Vector2.from_angle(angle)*(6.0 if inner else 10.0))<2.4:
            return false
    return true

func _pve_meadow_scenery() -> Array[Dictionary]:
    var result: Array[Dictionary]=[]
    if not is_pve_open_field():
        return result
    if not pve_realm_art_profile.is_empty():
        return _pve_realm_candidate_scenery()
    var occupied: Dictionary={}
    var palettes: Array=[
        ["T01","T02","T03","T01","T02","T06"],
        ["R08","R05","R06","R03","R02","T01","T05"],
        ["T02","R01","R04","R02","T03"],
        ["T01","T03","T04","T02","T05","R07","R08"]]
    var under: Array=["L01","L03","L05","L07"]
    var landmarks: Array=[
        ["A01",Vector2i(111,69),260.0],
        ["A01",Vector2i(148,153),260.0],
        ["A02",Vector2i(108,63),112.0],
        ["A03",Vector2i(116,74),88.0],
        ["A03",Vector2i(145,148),88.0],
        ["A04",Vector2i(45,39),140.0],
        ["A05",Vector2i(149,39),245.0]]
    # Reserve the existing named landmarks before adding nearby foliage.
    for row: Array in landmarks:
        var cell: Vector2i=row[1]
        if row[0]=="A01" or _pve_visual_camp_distance(Vector2(cell))>=12.8:
            occupied[cell]=true
            result.append({"id":row[0],"cell":cell,"height":row[2],"scale":1.0})
    # Compose each regional mass independently, using a deterministic spiral
    # with irregular angular/radial offsets instead of jittered square rows.
    for mass_index in range(PVE_R2_MASSES.size()):
        var mass: Array=PVE_R2_MASSES[mass_index]
        var center: Vector2=mass[0]
        var radii: Vector2=mass[1]
        var rotation: float=mass[2]
        var count: int=mass[3]
        var region: int=mass[4]
        var palette: Array=palettes[region]
        for i in range(count):
            var seed:=posmod((mass_index+1)*7919+(i+1)*104729+(mass_index+3)*(i+11)*1543,65521)
            var angle:=float(i)*2.399963+float(mass_index)*0.83+float(seed%19)*0.025
            var radius:=sqrt((float(i)+0.5)/float(count))*(0.88+float(seed%17)*0.015)
            var offset: Vector2=(Vector2.from_angle(angle)*radii*radius).rotated(rotation)
            var at:=center+offset
            var cell:=Vector2i(roundi(at.x),roundi(at.y))
            if not Rect2i(Vector2i(2,2),GRID-Vector2i(4,4)).has_point(cell) or occupied.has(cell):
                continue
            at=Vector2(cell)
            var near_landmark:=false
            for row: Array in landmarks:
                if at.distance_to(Vector2(row[1]))<5.5:
                    near_landmark=true
                    break
            if near_landmark or _pve_visual_trail_distance(at)<3.1:
                continue
            var low:=i%6==5 or region==2 and i%3==2
            if low:
                if not _pve_visual_low_prop_safe(at):
                    continue
            elif _pve_visual_camp_distance(at)<13.0:
                continue
            var id:=str(under[(seed+i)%under.size()] if low else palette[(seed+i)%palette.size()])
            var height:=235.0+float(seed%85)
            if id.begins_with("R"):
                height=110.0+float(seed%80)
                if id in ["R05","R06","R08"]:
                    height=185.0+float(seed%105)
            elif low or id.begins_with("L"):
                height=55.0+float(seed%48)
            if id in ["T06","T07"]:
                height+=20.0
            # Broad silhouette clearance around a camp is more important than
            # filling every gap; avoid tight stacks of large sprite anchors.
            var close:=false
            if not low:
                for dy in range(-1,2):
                    for dx in range(-1,2):
                        if occupied.has(cell+Vector2i(dx,dy)):
                            close=true
            if close:
                continue
            occupied[cell]=true
            result.append({"id":id,"cell":cell,"height":height,"scale":1.0})
    # Clean & Sharp V3: no repeating decorative ring around combat camps.
    # Quiet ground and protected clearances remain unchanged.
    return result

# Repeatable R01-derived atlas composition. Layout families change the
# actual silhouette distribution, not only color. No geometry becomes collision.
# The four golden samples have authored masses and landmarks. No mirrored
# generic pattern or random landmark selection. A wide central screen-space
# clearing remains quiet at the finite encounter camera; existing camp/trail
# buffers are also retained for the eventual continuous map.
func _pve_golden_arena_clearance(point: Vector2) -> float:
    var at:=project(point-Vector2(95.5,95.5))
    return maxf(absf(at.x)/780.0,absf(at.y)/400.0)

func _pve_golden_scenery() -> Array[Dictionary]:
    var result: Array[Dictionary]=[]
    var occupied: Dictionary={}
    var landmarks: Array[Vector2i]=[]
    var realm:=int(pve_realm_art_profile["realm"])
    for raw in pve_realm_art_profile["golden_landmarks"]:
        var row: Array=raw
        var id:=str(row[0])
        var at:=Vector2i(int(row[1]),int(row[2]))
        if _pve_golden_arena_clearance(Vector2(at))<0.92 or occupied.has(at):
            continue
        if _pve_visual_camp_distance(Vector2(at))<12.0 or _pve_visual_trail_distance(Vector2(at))<2.0:
            continue
        var pool_alpha:=_pve_biome_pool_alpha(Vector2(at))
        var aquatic_landmark:=_pve_uses_natural_basin() and id in ["BP_lotus","BP_reed"]
        if aquatic_landmark and pool_alpha<0.04:
            continue
        if id!="BP_waterfall" and not aquatic_landmark and pool_alpha>0.25:
            continue
        occupied[at]=true
        landmarks.append(at)
        result.append({"id":id,"cell":at,"height":float(row[3]),"scale":1.0,"flip_h":_pve_uses_premium_cave() and row.size()>4 and bool(row[4])})
    var index:=0
    for raw in pve_realm_art_profile["golden_masses"]:
        var row: Array=raw
        var center:=Vector2(float(row[0]),float(row[1]))
        var radii:=Vector2(float(row[2]),float(row[3]))
        var count:=int(row[4])
        var tall_id:=str(row[5])
        var low_id:=str(row[6])
        for i in range(count):
            var seed:=posmod(realm*7919+index*104729+i*1543,65521)
            var theta:=float(i)*2.399963+float(index)*0.63
            var delta:=Vector2.from_angle(theta)*radii*sqrt((float(i)+0.5)/float(count))
            var at:=Vector2i((center+delta).round())
            var point:=Vector2(at)
            var small:=i%3==0
            if not Rect2i(Vector2i(2,2),GRID-Vector2i(4,4)).has_point(at) or occupied.has(at):
                continue
            if _pve_golden_arena_clearance(point)<(0.87 if small else 1.15) or _pve_visual_trail_distance(point)<3.1:
                continue
            if small and not _pve_visual_low_prop_safe(point):
                continue
            if not small and _pve_visual_camp_distance(point)<13.0:
                continue
            var near:=false
            for landmark in landmarks:
                if point.distance_to(Vector2(landmark))<(4.0 if small else 9.0):
                    near=true
                    break
            if near:
                continue
            var id:=low_id if small else tall_id
            var water:=_pve_biome_pool_alpha(point)
            if water>0.30 and not id in ["BP_reed","BP_lotus","BP_water_rock","BP_shore_ledge","BP_lava_rock"]:
                continue
            if id in ["BP_reed","BP_lotus","BP_lava_rock"] and water<0.04:
                continue
            var height:=float(30+seed%29) if small else float(row[7])*(0.78+float(seed%37)/100.0)
            occupied[at]=true
            result.append({"id":id,"cell":at,"height":height,"scale":1.0})
        index+=1
    return result

func _pve_realm_candidate_scenery() -> Array[Dictionary]:
    if _pve_is_golden():
        return _pve_golden_scenery()
    var result: Array[Dictionary]=[]
    var occupied: Dictionary={}
    var realm:=int(pve_realm_art_profile["realm"])
    var pattern:=str(pve_realm_art_profile["pattern"])
    var tall: Array=pve_realm_art_profile["tall"]
    var low: Array=pve_realm_art_profile["low"]
    var landmarks: Array=pve_realm_art_profile["landmarks"]
    var anchors: Array[Vector2]=[]
    match pattern:
        "mountain":
            anchors.assign([Vector2(8,20),Vector2(34,10),Vector2(74,9),Vector2(112,10),Vector2(153,9),Vector2(184,31),Vector2(40,50),Vector2(79,51),Vector2(119,53),Vector2(158,50),Vector2(10,96),Vector2(44,96),Vector2(79,99),Vector2(152,98),Vector2(185,94),Vector2(40,145),Vector2(115,146),Vector2(186,151),Vector2(78,185),Vector2(151,185)])
        "basin":
            anchors.assign([Vector2(10,12),Vector2(45,10),Vector2(80,10),Vector2(114,9),Vector2(155,11),Vector2(184,30),Vector2(9,49),Vector2(10,97),Vector2(9,143),Vector2(35,185),Vector2(74,185),Vector2(112,185),Vector2(150,184),Vector2(185,145),Vector2(185,94),Vector2(185,50),Vector2(46,50),Vector2(148,144)])
        "ravine":
            anchors.assign([Vector2(9,15),Vector2(37,12),Vector2(77,9),Vector2(8,48),Vector2(39,49),Vector2(78,48),Vector2(12,94),Vector2(43,96),Vector2(79,95),Vector2(112,96),Vector2(151,96),Vector2(183,98),Vector2(113,145),Vector2(152,144),Vector2(186,143),Vector2(114,184),Vector2(153,185),Vector2(185,183)])
        "court":
            anchors.assign([Vector2(10,11),Vector2(78,9),Vector2(151,10),Vector2(185,29),Vector2(9,49),Vector2(40,48),Vector2(78,49),Vector2(115,48),Vector2(151,49),Vector2(185,49),Vector2(10,144),Vector2(40,144),Vector2(78,144),Vector2(115,144),Vector2(151,144),Vector2(185,144),Vector2(40,184),Vector2(115,184),Vector2(185,182)])
        "wind":
            anchors.assign([Vector2(8,30),Vector2(40,10),Vector2(79,12),Vector2(113,9),Vector2(153,48),Vector2(184,49),Vector2(9,96),Vector2(39,96),Vector2(79,96),Vector2(115,98),Vector2(151,97),Vector2(184,96),Vector2(10,145),Vector2(78,184),Vector2(114,145),Vector2(151,184),Vector2(185,145)])
        _:
            anchors.assign([Vector2(12,11),Vector2(77,11),Vector2(151,12),Vector2(40,48),Vector2(115,48),Vector2(185,48),Vector2(10,96),Vector2(78,96),Vector2(151,96),Vector2(40,145),Vector2(115,145),Vector2(185,145),Vector2(40,184),Vector2(114,184),Vector2(185,184)])
    # City frontage: gate and flanking straight walls share the same isometric
    # axis and uniform art scale. Only choose sites with safe buffers along
    # the entire visible row; these are presentation ruins, never collision.
    var frontage_cells: Array[Vector2i]=[]
    if bool(pve_realm_art_profile.get("city_frontage",false)):
        var fronts: Array[Vector2i]=[Vector2i(5,48),Vector2i(5,130),Vector2i(185,48),Vector2i(185,130),Vector2i(48,5),Vector2i(130,5),Vector2i(48,185),Vector2i(130,185)]
        for n in range(fronts.size()):
            var gate_cell: Vector2i=fronts[(n+realm)%fronts.size()]
            var axis_cell:=Vector2i(0,1) if gate_cell.x<10 or gate_cell.x>180 else Vector2i(1,0)
            var safe_front:=true
            for step in range(-10,11):
                var tile:=gate_cell+axis_cell*step
                if not Rect2i(Vector2i(2,2),GRID-Vector2i(4,4)).has_point(tile) or _pve_visual_camp_distance(Vector2(tile))<14.0 or _pve_visual_trail_distance(Vector2(tile))<3.1:
                    safe_front=false
                    break
            if not safe_front:
                continue
            var gate_id: String="BP_city_gate_se" if axis_cell.y==1 else "BP_city_gate_sw"
            var wall_id: String="BP_wall_ne_sw" if axis_cell.y==1 else "BP_wall_nw_se"
            for step in [-9,0,9]:
                var tile:=gate_cell+axis_cell*int(step)
                occupied[tile]=true
                frontage_cells.append(tile)
                result.append({"id":gate_id if step==0 else wall_id,"cell":tile,"height":330.0 if step==0 else 298.5,"scale":1.0})
            break
    # Curated landmark pockets. Test the actual mirrored cell, not the old
    # unmirrored anchor, and keep scenery from hiding the landmark silhouette.
    var landmark_cells: Array[Vector2i]=[]
    landmark_cells.assign(frontage_cells)
    var sites: Array[Vector2i]=[Vector2i(39,48),Vector2i(113,96),Vector2i(151,145),Vector2i(78,184),Vector2i(10,49),Vector2i(185,96),Vector2i(96,10)]
    for j in range(landmarks.size()):
        if not frontage_cells.is_empty() and str(landmarks[j]).begins_with("BP_city_gate_"):
            continue
        for n in range(sites.size()):
            var at: Vector2i=sites[(j+n)%sites.size()]
            if realm%2==1:
                at.x=GRID.x-1-at.x
            if realm%3==0:
                at.y=GRID.y-1-at.y
            if occupied.has(at) or _pve_visual_camp_distance(Vector2(at))<16.0 or _pve_visual_trail_distance(Vector2(at))<4.0 or _pve_biome_pool_alpha(Vector2(at))>0.15:
                continue
            var too_close:=false
            for existing in landmark_cells:
                if Vector2(existing).distance_to(Vector2(at))<11.0:
                    too_close=true
                    break
            if too_close:
                continue
            var id:=str(landmarks[j])
            var h:=330.0 if id.contains("gate") or id.contains("temple") or id.contains("pavilion") else 205.0
            occupied[at]=true
            landmark_cells.append(at)
            result.append({"id":id,"cell":at,"height":h,"scale":1.0})
            break
    # Waterfalls are unique shoreline accents, not randomly scattered trees.
    if bool(pve_realm_art_profile.get("waterfall_at_shore",false)):
        var pool: Array=pve_realm_art_profile["hazard_pool"]
        var shore_center:=Vector2(float(pool[0]),float(pool[1]))
        var shore_size:=Vector2(float(pool[2]),float(pool[3]))
        for n in range(24):
            var at:=Vector2i((shore_center+Vector2.from_angle(TAU*float(n)/24.0)*shore_size*0.75).round())
            if not Rect2i(Vector2i(2,2),GRID-Vector2i(4,4)).has_point(at) or occupied.has(at) or _pve_visual_camp_distance(Vector2(at))<16.0 or _pve_biome_pool_alpha(Vector2(at))<0.45:
                continue
            occupied[at]=true
            landmark_cells.append(at)
            result.append({"id":"BP_waterfall","cell":at,"height":260.0,"scale":1.0})
            break
    # Ruins retain authored diagonal directions, but no unverified modular
    # sockets: two separated wall fragments flank one landmark pocket.
    if bool(pve_realm_art_profile.get("architecture_ruins",false)) and not landmark_cells.is_empty() and frontage_cells.is_empty():
        var centre: Vector2i=landmark_cells[0]
        var offsets: Array[Vector2i]=[Vector2i(-5,3),Vector2i(4,-5)]
        for j in range(offsets.size()):
            var at: Vector2i=centre+offsets[j]
            if not Rect2i(Vector2i(2,2),GRID-Vector2i(4,4)).has_point(at) or occupied.has(at) or _pve_visual_camp_distance(Vector2(at))<14.0 or _pve_visual_trail_distance(Vector2(at))<3.1:
                continue
            occupied[at]=true
            var id: String=["BP_wall_ne_sw","BP_wall_nw_se"][j]
            result.append({"id":id,"cell":at,"height":155.0,"scale":1.0})
    for k in range(anchors.size()):
        var center: Vector2=anchors[k]
        if realm%2==1:
            center.x=float(GRID.x-1)-center.x
        if realm%3==0:
            center.y=float(GRID.y-1)-center.y
        var phase:=posmod(realm*7919+k*1543,997)
        center+=Vector2(float(phase%7-3),float(int(phase/7)%7-3))
        var count:=27+phase%29 if pattern in ["mountain","ravine"] else 20+phase%25
        if pattern=="waste":
            count=15+phase%20
        var radii:=Vector2(12.0+float(phase%15),7.0+float(phase%13))
        if pattern=="wind":
            radii=Vector2(17.0,5.5)
        for i in range(count):
            var seed:=posmod(realm*7919+k*104729+i*1543,65521)
            var theta:=float(i)*2.399963+float(phase)*0.031
            var radius:=sqrt((float(i)+0.5)/float(count))
            var delta: Vector2=(Vector2.from_angle(theta)*radii*radius).rotated(float(phase%17)*0.16)
            var at:=Vector2i((center+delta).round())
            if not Rect2i(Vector2i(2,2),GRID-Vector2i(4,4)).has_point(at) or occupied.has(at) or _pve_visual_trail_distance(Vector2(at))<3.1:
                continue
            var small:=i%5<2
            if small:
                if not _pve_visual_low_prop_safe(Vector2(at)):
                    continue
            elif _pve_visual_camp_distance(Vector2(at))<13.0:
                continue
            var near:=false
            for q: Vector2i in landmark_cells:
                if Vector2(at).distance_to(Vector2(q))<10.0:
                    near=true
            if near:
                continue
            var palette: Array=low if small else tall
            var id:=str(palette[seed%palette.size()])
            var water:=_pve_biome_pool_alpha(Vector2(at))
            if water>0.34 and not id in ["BP_lotus","BP_reed","BP_coral","BP_water_rock","BP_shore_ledge","BP_ice_cluster","BP_glacier","BP_lava_rock"]:
                continue
            if id in ["BP_lotus","BP_reed","BP_coral"] and water<0.20:
                continue
            var height:=42.0+float(seed%65) if small else 195.0+float(seed%150)
            if not small and (id.contains("wall_") or id.contains("rock") or id.contains("cluster")):
                height=100.0+float(seed%50)
            occupied[at]=true
            result.append({"id":id,"cell":at,"height":height,"scale":1.0})
    return result

# Weathering belongs to the ground material, not to raised props or collision.
# World-cell seeded, jittered strata: stable during camera movement and across chunks.
func _draw_pve_stone_details() -> void:
    for chunk_id in active_chunks:
        var origin: Vector2i = chunk_id*CHUNK
        for dy in range(0,CHUNK,4):
            for dx in range(0,CHUNK,4):
                var cell := origin+Vector2i(dx,dy)
                var seed := posmod(cell.x*7919+cell.y*104729+cell.x*cell.y*1543,65521)
                var roll := posmod(seed*seed+seed*3137+19,65521)
                if roll%100 >= 38:
                    continue
                # Wide irregular offsets break the repeated diagonal rows.
                var jitter := Vector2(0.45+float(seed%101)/100.0*3.10,0.45+float(roll%103)/102.0*3.10)
                var sample := Vector2(cell)+jitter
                if sample.x >= GRID.x or sample.y >= GRID.y:
                    continue
                var at := project(sample)
                if not _visible_world(at):
                    continue
                var variant := posmod(int(seed/101)+int(roll/103),6)
                var scale_factor := 0.68+float(posmod(seed+roll,73))/100.0
                var extent := Vector2(104.0,52.0)*scale_factor
                var alpha := 0.25+float(posmod(seed,15))/100.0
                # Fine cracks and mineral/moss traces dominate; broad patches stay subdued.
                if variant >= 3:
                    extent *= 0.82
                    alpha *= 0.86
                var region := Rect2(float(variant)*160.0,0,160,80)
                draw_texture_rect_region(PVE_STONE_DETAILS,Rect2(at-extent*0.5,extent),region,Color(1,1,1,alpha))

# Ground decals are independent regions of the ground page, beneath actors.
# Sparse deterministic placement is cached per visible chunk.
func _draw_pve_atlas_decals(target:CanvasItem) -> void:
    # The new source contains tiles and props, not legacy bamboo decals.
    # Biome ground detail is delivered by the authored material layers.
    if pve_world_atlas_entries.is_empty() or not pve_realm_art_profile.is_empty():
        return
    for chunk: Vector2i in active_chunks:
        if not pve_world_atlas_decals.has(chunk):
            var decals: Array[Dictionary]=[]
            var origin:=chunk*CHUNK
            for dy in range(1,CHUNK,3):
                for dx in range(1,CHUNK,3):
                    var cell:=origin+Vector2i(dx,dy)
                    if not Rect2i(Vector2i.ZERO,GRID).has_point(cell):
                        continue
                    var seed:=posmod(cell.x*7919+cell.y*104729+cell.x*cell.y*1543,997)
                    if seed%100>=56:
                        continue
                    var at:=Vector2(cell)+Vector2(float(seed%17)/17.0,float(seed%11)/11.0)
                    var grass:=pve_painterly_edge_alpha(at)
                    var id: String=["D01","D02","D03","D04"][seed%4]
                    if grass>0.65 and seed%2==0:
                        id="D03"
                    elif grass<0.25 and seed%2==0:
                        id="D04"
                    var tex: Texture2D=pve_world_atlas_textures[id]
                    var width:=64.0+float(seed%76)
                    var extent:=tex.get_size()*(width/maxf(1.0,tex.get_width()))
                    var pos:=project(at)
                    decals.append({"id":id,"texture":tex,"rect":Rect2(pos-extent*0.5,extent)})
            pve_world_atlas_decals[chunk]=decals
        for row: Dictionary in pve_world_atlas_decals[chunk]:
            var rect: Rect2=row["rect"]
            if _visible_world(rect.get_center()):
                var tex: Texture2D=row["texture"]
                target.draw_texture_rect(tex,rect,false,Color(1,1,1,0.78))
                pve_world_atlas_used[str(row["id"])]=true

# P04: cached noninteractive forest-floor fringe outside the original 192x192
# playable grid. Uses G04 of the existing atlas, never a new terrain/spawn cell.
# Vertex alpha fades naturally to the existing background; no screen vignette.
func _pve_polish_fringe() -> ArrayMesh:
    if pve_polish_fringe_mesh != null:
        return pve_polish_fringe_mesh
    var vertices:=PackedVector2Array()
    var colors:=PackedColorArray()
    var uvs:=PackedVector2Array()
    var indices:=PackedInt32Array()
    var corners: Array[Vector2]=[Vector2(-0.5,-0.5),Vector2(0.5,-0.5),Vector2(0.5,0.5),Vector2(-0.5,0.5)]
    for y in range(-PVE_POLISH_FRINGE,GRID.y+PVE_POLISH_FRINGE):
        for x in range(-PVE_POLISH_FRINGE,GRID.x+PVE_POLISH_FRINGE):
            var cell:=Vector2i(x,y)
            if Rect2i(Vector2i.ZERO,GRID).has_point(cell):
                continue
            var base:=vertices.size()
            for corner in corners:
                var at:=Vector2(cell)+corner
                var outside:=maxf(maxf(-0.5-at.x,at.x-(float(GRID.x)-0.5)),maxf(-0.5-at.y,at.y-(float(GRID.y)-0.5)))
                var fringe:=1.1*sin(at.x*0.27+at.y*0.19)+0.7*cos(at.y*0.36-at.x*0.21)
                var alpha:=1.0-smoothstep(0.5,float(PVE_POLISH_FRINGE)-0.8,maxf(0.0,outside+fringe))
                var depth:=clampf((at.x+at.y)/float(GRID.x+GRID.y),0.0,1.0)
                var tint:=Color(0.64,0.75,0.70).lerp(Color(0.79,0.84,0.68),depth)
                if _pve_uses_natural_ground():
                    # Match the white interior modulation at the shared edge.
                    # Introduce irregular fade only outside that edge.
                    tint=Color(0.53,0.64,0.72) if _pve_uses_natural_cave() and not _pve_uses_premium_cave() else Color.WHITE
                    var fade_distance:=maxf(0.0,outside+fringe*smoothstep(0.0,4.0,outside))
                    alpha=1.0-smoothstep(0.5,float(PVE_POLISH_FRINGE)-0.8,fade_distance)
                elif not pve_realm_art_profile.is_empty():
                    tint=Color(0.83,0.87,0.89).lerp(Color(0.98,0.98,0.94),depth)
                vertices.append(project(at))
                colors.append(Color(tint.r,tint.g,tint.b,alpha))
            uvs.append_array(_pve_atlas_uvs(_pve_fringe_ground_id(),_pve_material_uvs(_pve_fringe_ground_id(),cell)))
            indices.append_array(PackedInt32Array([base,base+1,base+2,base,base+2,base+3]))
    var arrays: Array=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=vertices
    arrays[Mesh.ARRAY_COLOR]=colors
    arrays[Mesh.ARRAY_TEX_UV]=uvs
    arrays[Mesh.ARRAY_INDEX]=indices
    pve_polish_fringe_mesh=ArrayMesh.new()
    pve_polish_fringe_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_2D_VERTICES)
    return pve_polish_fringe_mesh

# Fixed world-space light direction, consistent with atlas single-view art.
# Contact and canopy layers are ground-only: actors and telegraphs stay clear.
func _draw_pve_ground_atmosphere() -> void:
    if not is_pve_open_field() or pve_ambient_mask == null or camera == null:
        return
    var sun:=clampf(float(pve_weather.get("sun",1.0)),0.0,1.0)
    var shadow_strength:=lerpf(0.72,1.0,sun)
    for chunk in active_chunks:
        for item in decoration_items_by_chunk.get(chunk,[]):
            var at: Vector2=item["world"]
            if not _visible_world(at):
                continue
            var tex: Texture2D=item["texture"]
            var scale_factor:=float(item["scale"])
            var height:=float(item.get("atlas_visible_height",0.0))*scale_factor
            if height<=0.0:
                height=float(tex.get_height())*scale_factor
            var width:=float(tex.get_width())*scale_factor
            var id:=str(item.get("direct_kind",""))
            var low:=height<100.0
            var solid:=id.begins_with("R") or id.begins_with("A")
            if _pve_is_golden():
                solid=id.contains("rock") or id.contains("cliff") or id.contains("wall") or id.contains("gate") or id.contains("tower") or id.contains("temple")
            var contact_width:=clampf(width*(0.48 if solid else 0.30),18.0,110.0)
            var contact:=Vector2(contact_width,clampf(contact_width*0.38,8.0,36.0))
            if not low:
                var cast_extent:=Vector2(clampf(width*0.86,36.0,245.0),clampf(height*0.33,18.0,110.0))
                var cast_center:=at+Vector2(height*0.23,height*0.08)
                draw_texture_rect(pve_ambient_mask,Rect2(cast_center-cast_extent*0.5,cast_extent),false,Color(0.13,0.19,0.14,0.24*shadow_strength))
            draw_texture_rect(pve_ambient_mask,Rect2(at-contact*0.5,contact),false,Color(0.09,0.13,0.10,(0.18 if low else 0.39)*shadow_strength))
        # Quiet, fixed broad light patches: no swimming light tied to camera.
        var seed:=posmod(chunk.x*7919+chunk.y*104729,997)
        var at:=project(Vector2(chunk*CHUNK)+Vector2(float(seed%CHUNK),float(int(seed/CHUNK)%CHUNK)))
        if _visible_world(at):
            var extent:=Vector2(350.0+float(seed%110),140.0+float(seed%45))
            draw_texture_rect(pve_ambient_mask,Rect2(at-extent*0.5,extent),false,Color(1.0,0.95,0.78,0.075*sun))

# Visual-only local weather. Use the existing authoritative hunt clock so
# reloads recover the same atmospheric phase, without new Save fields.
static func pve_weather_at(seconds: float) -> Dictionary:
    var t := fposmod(maxf(0.0,seconds),240.0)
    var mist := smoothstep(45.0,62.0,t)*(1.0-smoothstep(95.0,120.0,t))
    var rain := smoothstep(108.0,130.0,t)*(1.0-smoothstep(166.0,192.0,t))
    var sun := 0.5+0.5*cos(TAU*fposmod(seconds,1200.0)/1200.0)
    var light := Color(0.72,0.81,0.99).lerp(Color(1.0,0.99,0.94),smoothstep(0.10,0.65,sun))
    light = light.lerp(Color(0.81,0.90,0.94),rain*0.33)
    var label := "Mưa nhẹ" if rain > 0.3 else ("Sương nhẹ" if mist > 0.3 else "Gió nhẹ")
    label += " · Đêm" if sun < 0.30 else (" · Hoàng hôn" if sun < 0.60 else " · Sáng")
    return {"mist":mist,"rain":rain,"sun":sun,"light":light,"label":label}

func pve_weather_label() -> String:
    return str(pve_weather.get("label","Gió nhẹ · Sáng"))

func _draw_pve_weather_ground() -> void:
    if not is_pve_open_field() or pve_ambient_mask == null or camera == null:
        return
    var mist := float(pve_weather.get("mist",0.0))
    if mist > 0.01:
        var count := 0
        for chunk in active_chunks:
            var seed := posmod(chunk.x*7919+chunk.y*104729,997)
            var at := project(Vector2(chunk*CHUNK)+Vector2(8,8))+Vector2(sin(pve_clock*0.18+seed)*95.0,cos(pve_clock*0.09+seed)*38.0)
            if not _visible_world(at):
                continue
            var extent := Vector2(440.0,155.0)
            draw_texture_rect(pve_ambient_mask,Rect2(at-extent*0.5,extent),false,Color(0.78,0.82,0.82,mist*0.08))
            count += 1
            if count >= 20:
                break
    for puff in pve_dust:
        var age := maxf(0.0,pve_clock-float(puff["started"]))
        var at: Vector2 = puff["position"]
        var extent := Vector2(14.0,7.0)*(1.0+age*2.0)
        draw_texture_rect(pve_ambient_mask,Rect2(at-extent*0.5,extent),false,Color(0.78,0.72,0.51,0.22*(1.0-clampf(age/0.42,0.0,1.0))))

func _draw_pve_rain() -> void:
    if not is_pve_open_field() or camera == null:
        return
    var rain := float(pve_weather.get("rain",0.0))
    if rain < 0.01:
        return
    var half := _view_size()*0.5/maxf(camera.zoom.x,0.01)
    var area := half*2.0+Vector2(80,80)
    var start := camera.position-half-Vector2(40,40)
    # Bounded screen-density rain, below damage numbers/nameplates.
    for i in range(64):
        var seed := i*7919
        var at := start+Vector2(fposmod(float(seed)+pve_clock*42.0,area.x),fposmod(float(seed%1879)+pve_clock*225.0,area.y))
        draw_line(at,at+Vector2(-3.0,-12.0),Color(0.76,0.88,0.96,0.35*rain),0.8,true)
 
func _draw_pve_breeze() -> void:
    if not is_pve_open_field() or camera == null:
        return
    for chunk in active_chunks:
        for i in range(5):
            var seed := posmod(chunk.x*7919+chunk.y*104729+i*1717,997)
            var drift := fposmod(pve_clock*(3.5+float(seed%5))+float(seed),float(CHUNK*HALF_W))
            var anchor := project(Vector2(chunk*CHUNK)+Vector2(float(seed%CHUNK),float((seed/CHUNK)%CHUNK)))
            var at := anchor+Vector2(drift-CHUNK*HALF_W*0.5,-12.0+sin(pve_clock*0.9+seed)*11.0)
            if not _visible_world(at):
                continue
            var angle := sin(pve_clock*1.4+seed)*0.75+0.3
            var axis := Vector2.from_angle(angle)*3.1
            var normal := axis.orthogonal()*0.38
            draw_colored_polygon(PackedVector2Array([at-axis,at+normal,at+axis,at-normal]),Color(0.62,0.68,0.43,0.18))
 
func _verified_house_art_count() -> int:
    if _master_active():
        return HOUSE_TEXTURES.size()
    var loaded := 0
    for value in HOUSE_TEXTURES.values():
        if render_art.has(str(value)):
            loaded += 1
    return loaded

func _road_key(cell: Vector2i) -> String:
    var neighbors := 0
    var n := preview_roads.has(cell+Vector2i(0,-1))
    var s := preview_roads.has(cell+Vector2i(0,1))
    var e := preview_roads.has(cell+Vector2i(1,0))
    var w := preview_roads.has(cell+Vector2i(-1,0))
    for on in [n,s,e,w]:
        if on:
            neighbors += 1
    if neighbors == 4:
        return "cross"
    if neighbors == 3:
        return "junction"
    if neighbors == 2:
        if e and w:
            return "axis_a"
        if n and s:
            return "axis_b"
        # MAP25 has no verified corner tile; its scatter stone is the neutral
        # transition for an L-turn, so we do not pretend a crossroad exists.
        return "scatter"
    if neighbors == 1:
        return "branch"
    return "scatter"

func _terrain_texture_key(cell: Vector2i) -> String:
    if pve_landscape:
        if not is_pve_open_field() and pve_bridge_at(cell):
            return "env01_assets/terrain/stone_variant.png"
        # Existing blocked cells are softly distinguished in the ground tone.
        return ""
    if not STARTER.has_point(cell):
        return ""
    if COURTYARD_RECT.has_point(cell):
        if cell in COURTYARD_RUNE_CELLS:
            return "env01_assets/terrain/stone_runes.png"
        if cell.x == COURTYARD_RECT.position.x or cell.y == COURTYARD_RECT.position.y or cell.x == COURTYARD_RECT.end.x-1 or cell.y == COURTYARD_RECT.end.y-1:
            return "env01_assets/terrain/stone_border.png"
        return "env01_assets/terrain/stone_courtyard.png"
    if PRODUCTION_APRON_RECT.has_point(cell):
        return "env01_assets/terrain/stone_variant.png"
    return ""

static func project(cell: Vector2) -> Vector2:
    return Vector2((cell.x-cell.y)*HALF_W,(cell.x+cell.y)*HALF_H)

static func inverse(world: Vector2) -> Vector2:
    var u := world.x/HALF_W
    var v := world.y/HALF_H
    return Vector2((u+v)*0.5,(v-u)*0.5)

static func visual_anchor(destination: StringName, cell: Vector2i) -> Vector2:
    # The three verified PV01 houses must agree with footprint door geometry.
    # For all other destinations the existing V1 anchor remains authoritative.
    return Vector2(cell)+HOUSE_FOOTPRINT_CENTERS.get(str(destination),Vector2.ZERO)

static func exterior_door_cell(destination: StringName, instance_index: int = 1,
        saved_origin: Vector2i = SectResidenceSiteV1.UNSELECTED,
        layout_version: int = 0) -> Vector2i:
    var origin := saved_origin if saved_origin != SectResidenceSiteV1.UNSELECTED else producer_cell(destination,instance_index,layout_version)
    # The courtyard/gate are open ground, not enterable building interiors.
    return origin + EXTERIOR_DOOR_OFFSETS.get(str(destination), Vector2i.ZERO)

static func virtual_legacy_point(destination: StringName, building_id: StringName = &"",
        saved_origin: Vector2i = SectResidenceSiteV1.UNSELECTED,
        layout_version: int = 0) -> Vector2:
    var sequence := 1
    if building_id != &"":
        sequence = maxi(int(str(building_id).get_slice("_",str(building_id).get_slice_count("_")-1)),1)
    # Actual House coordinates are canonical BuildingState fields, not a
    # second world placement ledger. Display art/picking use same site.
    var entrance := exterior_door_cell(destination,sequence,saved_origin,layout_version)
    return LEGACY_ANCHOR+project(Vector2(entrance))-project(CENTER_CELL)

static func producer_cell(destination: StringName, instance_index: int,
        layout_version: int = 0) -> Vector2i:
    var key := str(destination)
    var anchors: Dictionary = SectResidenceSiteV1.map_anchors(layout_version)
    var anchor: Vector2i = anchors.get(key,Vector2i(90,92))
    if instance_index <= 1 or not PRODUCER_DISTRICTS.has(key):
        return anchor
    if layout_version >= SectResidenceSiteV1.APPROVED_LAYOUT and key in ["mine","linh_forest","spirit_field","alchemy_hall"]:
        # All live expanded producers use the same reserved production wing.
        # Slot rows remain separate from fixed landmarks; IDs never change.
        var slot_index := instance_index-2
        if layout_version >= SectResidenceSiteV1.ISOMETRIC_LAYOUT:
            match key:
                "spirit_field":
                    return Vector2i(96+2*(slot_index%13),76+2*int(slot_index/13))
                "linh_forest":
                    return Vector2i(94+2*(slot_index%15),69+2*int(slot_index/15))
                "mine":
                    return Vector2i(94+2*(slot_index%15),59+2*int(slot_index/15))
                "alchemy_hall":
                    return Vector2i(82+2*(slot_index%5),60+2*int(slot_index/5))
        var uv := Vector2.ZERO
        if key == "alchemy_hall":
            uv = Vector2(0.575+float(slot_index%10)*0.041,0.08+float(slot_index/10)*0.053)
        else:
            var band: int = ["spirit_field","linh_forest","mine"].find(key)
            uv = Vector2(0.55+float(band)*0.15+0.023+float(slot_index%4)*0.034,0.56+float(slot_index/4)*0.043)
        var point := SectResidenceSiteV1.estate_point(uv)
        var raw := inverse(point)
        return Vector2i(roundi(raw.x),roundi(raw.y))
    var district: Dictionary = PRODUCER_DISTRICTS[key]
    var slot := instance_index - 2
    var columns := int(district["columns"])
    var column := slot % columns
    var row := int(slot / columns)
    var origin: Vector2i = district["origin"]
    return origin+Vector2i(column*int(district["column_step"]),row*int(district["row_step"]))

func refresh_from_state(state: SimulationState) -> void:
    if state == null:
        return
    map_layout_version = state.sect.world_layout_version
    variant_v3_running_ids.clear()
    # Read-only view of committed jobs; no writes, no mocked resource production.
    for raw_site_v3 in state.buildings.values():
        if not (raw_site_v3 is BuildingState):
            continue
        var site_v3: BuildingState = raw_site_v3
        if not V3_ART.supported(site_v3.building_type):
            continue
        if V3_ART.is_canonical_working(site_v3,state.tick):
            variant_v3_running_ids[str(site_v3.id)] = true
    house_reserved_tiles.clear()
    var native_houses: Array[Dictionary] = []
    # Draw a paid construction site/House cleanly: decorative trees cannot
    # stand on the roof, footprint, or its exterior door interaction cell.
    for record in state.buildings.values():
        if not (record is BuildingState) or record.building_type != BuildingSystem.TYPE_RESIDENCE:
            continue
        var origin := SectResidenceSiteV1.origin_of(record)
        if imperial_space.ready and not pve_landscape:
            native_houses.append({"id":str(record.id),"origin":Vector2(origin),"instance_index":record.instance_index})
        var footprint := Rect2i(origin,SectResidenceSiteV1.HOUSE_FOOTPRINT)
        for yy in range(footprint.position.y,footprint.end.y):
            for xx in range(footprint.position.x,footprint.end.x):
                house_reserved_tiles[Vector2i(xx,yy)] = true
        house_reserved_tiles[SectResidenceSiteV1.doorway(origin)] = true
    if imperial_space.ready and not pve_landscape and (native_houses != imperial_spatial_origins or (imperial_space.residence_chart_ready and not imperial_spatial_audit.has("residence_chart"))):
        imperial_spatial_origins = native_houses
        imperial_spatial_audit = imperial_space.audit_translation(native_houses)
        if imperial_space.residence_chart_ready:
            imperial_spatial_audit["residence_chart"] = imperial_space.audit_residence_chart(state,native_houses)
        art_source_status["imperial_native_binding"] = imperial_spatial_audit
    _refresh_residence_road_paths(state)
    var rows: Array[Dictionary] = []
    # One indexed pass over canonical buildings. Prior implementation scanned
    # the full state.buildings collection once for EACH producer destination.
    # 30 Mine + 30 Forest + 40 Field should not multiply lookup work.
    var producer_buckets: Dictionary = {}
    for raw_dest in PRODUCER_TYPES.keys():
        producer_buckets[str(PRODUCER_TYPES[raw_dest])] = []
    for raw_id in state.buildings.keys():
        var building: BuildingState = state.buildings[raw_id]
        var key := str(building.building_type)
        if producer_buckets.has(key):
            (producer_buckets[key] as Array).append(building)
    for key in producer_buckets.keys():
        (producer_buckets[key] as Array).sort_custom(
            func(a: BuildingState,b: BuildingState) -> bool:
                return str(a.id)<str(b.id))
    var anchors := anchors_for_layout(map_layout_version)
    for raw_dest in TYPE_ANCHORS.keys():
        var dest := StringName(raw_dest)
        if PRODUCER_TYPES.has(str(dest)):
            # Only actual canonical instances; exact old ordering preserved.
            var matching: Array = producer_buckets.get(str(PRODUCER_TYPES[str(dest)]),[])
            # Old P0/P3.7 fixture saves still draw their existing generic
            # Residence landmark; new live saves draw actual house IDs.
            if matching.is_empty() and dest in [SectMapPresentation.DEST_RESIDENCE, SectMapPresentation.DEST_MAIN_HALL]:
                rows.append(_row(dest,&"","Đệ Tử Xá" if dest == SectMapPresentation.DEST_RESIDENCE else "Đại Điện",1,false,SectResidenceSiteV1.UNSELECTED,map_layout_version))
            for building in matching:
                var live_label := str(building.display_name)
                if building.building_type == BuildingSystem.TYPE_RESIDENCE \
                        and building.status == BuildingSystem.STATUS_CONSTRUCTING:
                    live_label += " · đang xây"
                var owned_site: Vector2i = SectResidenceSiteV1.UNSELECTED
                if building.building_type == BuildingSystem.TYPE_RESIDENCE:
                    owned_site = SectResidenceSiteV1.origin_of(building)
                rows.append(_row(dest,building.id,live_label,building.instance_index,true,owned_site,map_layout_version))
        else:
            # A visual landmark/destination is NOT a BuildingState.
            rows.append(_row(dest,&"",str(dest).replace("_"," ").capitalize(),1,false,SectResidenceSiteV1.UNSELECTED,map_layout_version))
    rows.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
        var pa: Vector2 = a["world"]
        var pb: Vector2 = b["world"]
        return pa.y < pb.y)
    display_instances = rows
    var native_revision_before := draw_revision
    _refresh_native_view(state,rows)
    fallback_art_count = 0 if _master_active() else maxi(0,rows.size()-_verified_house_art_count())
    pve_static_queue_dirty = true
    if not imperial_native_active or draw_revision != native_revision_before:
        queue_redraw()

func _refresh_residence_road_paths(state: SimulationState) -> void:
    if pve_landscape or static_preview_roads.is_empty():
        return
    var houses := SectResidenceSystemV1.all_houses(state)
    var layout_parts: PackedStringArray = []
    for house in houses:
        layout_parts.append("%s:%d,%d" % [str(house.id),
            SectResidenceSiteV1.origin_of(house).x,SectResidenceSiteV1.origin_of(house).y])
    var layout_key := "|".join(layout_parts)
    if layout_key == residence_layout_signature:
        return
    residence_layout_signature = layout_key
    var roads := static_preview_roads.duplicate(true)
    var signature_rows: Array[String] = []
    for house in houses:
        var origin := SectResidenceSiteV1.origin_of(house)
        var path := SectResidenceSiteV1.path_to_door(state,origin,str(house.id))
        if path.is_empty():
            continue
        var path_parts: PackedStringArray = []
        for cell in path:
            roads[cell] = true
            path_parts.append("%d,%d" % [cell.x,cell.y])
        signature_rows.append("%s:%s:%s" % [str(house.id),str(origin),";".join(path_parts)])
    signature_rows.sort()
    var next_signature := "|".join(signature_rows)
    if next_signature == residence_road_signature:
        return
    residence_road_signature = next_signature
    if roads == preview_roads:
        return
    preview_roads = roads
    # Player construction/relocation is infrequent. Rebuild cached ground and
    # Source A road/vegetation overlays only when a doorway route really moves.
    ground_chunk_meshes.clear()
    pve_painterly_edge_meshes.clear()
    sect_paving_meshes.clear()
    _load_verified_source_art()

func _row(dest: StringName, instance_id: StringName, text_label: String, index: int,
        managed: bool, saved_origin: Vector2i = SectResidenceSiteV1.UNSELECTED,
        layout_version: int = 0) -> Dictionary:
    var cell: Vector2i = producer_cell(dest,index,layout_version) if managed else anchor_for(dest,layout_version)
    if saved_origin != SectResidenceSiteV1.UNSELECTED:
        cell = saved_origin
    return {
        "destination":dest,
        "building_id":instance_id,
        "world":project(visual_anchor(dest,cell)),
        "cell":cell,
        "managed":managed,
        "instance_index":index,
        "label":text_label,
        # Stable, display-only isometric camera view. No persisted rotation exists.
        "view_direction":"B" if managed and index % 2 == 0 else "A"
    }

## VIS-10 editor/preview API. Never modifies BuildingState or SaveService.
## Candidates B intentionally require explicit preview; they are not owner
## visually approved and are not assumed to be camera-exact to A.
func set_visual_rotation_preview(building_id: StringName, direction: StringName) -> bool:
    var id := str(building_id)
    var view := str(direction).to_upper()
    if id.is_empty() or view not in ["A","B"]:
        return false
    var found := false
    for item in display_instances:
        if str(item.get("building_id","")) == id:
            found = true
            break
    if not found:
        return false
    vis10_preview_directions[id] = view
    vis10_b_preview_enabled = true
    pve_static_queue_dirty = true
    queue_redraw()
    return true

func clear_visual_rotation_preview() -> void:
    vis10_preview_directions.clear()
    vis10_b_preview_enabled = false
    pve_static_queue_dirty = true
    queue_redraw()

func set_selected_visual_site(id: StringName) -> void:
    var next_id := str(id)
    if selected_visual_site_id == next_id:
        return
    selected_visual_site_id = next_id
    pve_static_queue_dirty = true
    queue_redraw()


func set_legacy_transform(zoom: float, legacy_position: Vector2) -> bool:
    if camera == null:
        return false
    var z := clampf(zoom,IMPERIAL_NATIVE_MIN_ZOOM,IMPERIAL_NATIVE_MAX_ZOOM) if imperial_native_active else SectMapCamera.clamp_zoom(zoom)
    # Both the real actor Control overlay and native world share projection.
    var legacy_center := MAP_SCREEN_OFFSET+VIEW_SIZE*0.5
    var next_position := (legacy_center-legacy_position)/z if imperial_native_active else project(CENTER_CELL)-(
        legacy_position+LEGACY_ANCHOR*z-legacy_center
    )/z
    # Called every main-scene frame. A static camera does not need to
    # recalculate visible chunks or re-render thousands of ground tiles.
    var settled := _native_lod_settled_zoom(z)
    if is_equal_approx(camera.zoom.x,z) and camera.position.is_equal_approx(next_position) and (not settled or absf(camera.zoom.x-z)<0.000001):
        return false
    camera.zoom = Vector2.ONE*z
    camera.position = next_position
    _sync_native_premium_surface()
    _update_chunks()
    return true

func _native_lod_settled_zoom(z: float) -> bool:
    return absf(z-0.12)<0.000001 or absf(z-1.2)<0.000001 or absf(z-1.8)<0.000001 or absf(z-2.4)<0.000001

func native_premium_surface_active() -> bool:
    return _native_premium_surface!=null and material==_native_premium_surface

func native_premium_surface_policy() -> String:
    if _env_r1_active:
        return "R1_BAKED_ENVIRONMENT_R1"
    if not native_premium_surface_active():
        return "OFF"
    return NATIVE_PREMIUM_SURFACE_POLICY

func _sync_native_premium_surface() -> void:
    if not _env_r1_checked:
        _env_r1_checked=true
        var manifest_path := ENV_R1_ROOT+"environment_r1/manifest.json"
        if FileAccess.file_exists(manifest_path):
            var receipt: Variant = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
            if receipt is Dictionary and receipt.get("schema","")=="tmb.map01.environment_r1.candidate.v1" and receipt.get("source_unchanged",false) and receipt.get("source_blend_sha256","")=="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475":
                _env_r1_variants=receipt.get("variants",{})
        var closure_path := ENV_R1_ROOT+"environment_closure/manifest.json"
        if FileAccess.file_exists(closure_path):
            var closure: Variant=JSON.parse_string(FileAccess.get_file_as_string(closure_path))
            if closure is Dictionary and closure.get("schema","")=="tmb.map01.art_closure.candidate.v1" and closure.get("source_unchanged",false) and closure.get("source_blend_sha256","")=="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475" and int(closure.get("placements",0))==825 and int(closure.get("baked_count",0))==38:
                var variants: Dictionary=closure.get("variants",{})
                if variants.size()==38 and closure.get("empty_tiles",[]).size()==17 and not variants.has("spirit_field_0.png") and not variants.has("living/common_agroforestry.png"):
                    _art_c1_base=variants
                    _env_r1_variants=variants
                    _env_variant_directory="environment_closure/"
                    print("MAP01 ART_C1 PACK "+JSON.stringify({"variants":variants.size(),"empty_tiles":17,"placements":825}))
        var veg_path := ENV_R1_ROOT+"vegetation_r4/manifest.json"
        if FileAccess.file_exists(veg_path):
            var veg: Variant=JSON.parse_string(FileAccess.get_file_as_string(veg_path))
            if veg is Dictionary and veg.get("schema","")=="tmb.map01.vegetation_r4.runtime.v1" and veg.get("source_receipt_sha256","")==VEG_R4_RECEIPT_SHA and int(veg.get("placements",0))==825 and int(veg.get("budget",0))==ENV_R1_BUDGET and bool(veg.get("source_unchanged",false)):
                var rows: Dictionary=veg.get("variants",{})
                var annex: Dictionary=veg.get("annex",{})
                var reserve:=int(veg.get("reserved_bytes",0))
                if rows.size()==20 and annex.size()==7 and reserve>0 and reserve<25*1024*1024:
                    _veg_r4_variants=rows
                    _veg_r4_annex=annex
                    _veg_r4_reserved_bytes=reserve
                    print("MAP01 VEG_R4 PACK "+JSON.stringify({"groups":rows.size(),"annex":annex.size(),"reserve":reserve,"source_receipt_sha256":VEG_R4_RECEIPT_SHA}))
    var active := imperial_native_active and not pve_landscape and camera!=null and camera.zoom.x>=1.8-0.000001 and not _env_r1_variants.is_empty()
    if active!=_env_r1_active:
        _env_r1_active=active
        queue_redraw()
    if not imperial_native_active or pve_landscape:
        _env_r1_textures.clear()
        _detail_sizes.clear()
        _detail_selected.clear()
        _detail_loaded_bytes=0
        _veg_r4_low_textures.clear()
        _veg_r4_annex_textures.clear()
        _veg_r4_low_loaded_bytes=0
        _veg_r4_annex_loaded_bytes=0
        _env_r1_last_receipt=""
    # Verified source candidate is shaded offline; do not stack classifier.
    if active or not _art_c1_base.is_empty() or not imperial_native_active or pve_landscape or camera==null or camera.zoom.x<=0.72:
        if native_premium_surface_active():
            material=null
        return
    if material!=null and not native_premium_surface_active():
        return
    if _native_premium_surface==null:
        _native_premium_surface=ShaderMaterial.new()
        _native_premium_surface.shader=NATIVE_PREMIUM_SHADER
        _native_premium_surface.set_shader_parameter("grass_detail",NATIVE_PREMIUM_GRASS)
        _native_premium_surface.set_shader_parameter("stone_detail",NATIVE_PREMIUM_STONE)
        _native_premium_surface.set_shader_parameter("wood_detail",NATIVE_PREMIUM_WOOD)
    _native_premium_surface.set_shader_parameter("close_strength",smoothstep(0.72,2.40,camera.zoom.x))
    if material!=_native_premium_surface:
        material=_native_premium_surface

func set_pve_camera(center_cell: Vector2, requested_zoom: float = 0.55) -> void:
    if camera == null:
        return
    camera.position = project(center_cell)
    camera.zoom = Vector2.ONE*clampf(requested_zoom,0.25,1.65)
    _update_chunks()

func pve_screen_to_cell(screen_point: Vector2, viewport_size: Vector2) -> Vector2:
    if camera == null:
        return Vector2.ZERO
    return inverse(camera.position+(screen_point-viewport_size*0.5)/camera.zoom.x)

func set_pve_snapshot(snapshot: MapBattleV2, view_rows: Dictionary,
        selected_actor_ids: Array[String], camp_positions: Array = []) -> void:
    pve_battle = snapshot
    pve_view_rows = view_rows.duplicate(true)
    pve_selected_actor_ids = selected_actor_ids.duplicate()
    if snapshot == null:
        _pve_last_visual_encounter_id = ""
        pve_dust.clear()
        pve_dust_last.clear()
        pve_weather.clear()
        if pve_daylight != null:
            pve_daylight.color = Color.WHITE
        pve_target_positions.clear()
        pve_render_positions.clear()
        pve_actor_actions.clear()
        pve_actor_facings.clear()
        pve_jx_sword_vfx.observe_snapshot(null)
        pve_a3_sword_vfx.reset()
        pve_v8_blade_vfx.reset()
        pve_v9_p2_spell_vfx.reset()
        pve_r2_formation.reset()
        pve_r2_factory.reset()
        pve_damage_feedback.clear()
        queue_redraw()
        return
    if _pve_last_visual_encounter_id != snapshot.encounter_id:
        # Actor IDs can be reused across PvE runs. Do not interpolate or
        # continue a one-shot animation from the previous encounter.
        _pve_last_visual_encounter_id = snapshot.encounter_id
        # Private desktop art review. An explicit actor ID and external pack are both required.
        if OS.has_feature("pc") and r18_ids.is_empty():
            var review_id:=OS.get_environment("TMB_R18_ACTOR")
            var directory:=OS.get_environment("TMB_R18_PACK")
            if not review_id.is_empty() and directory.is_absolute_path() and FileAccess.file_exists(directory.path_join("r18_armed.json")):
                enable_r18_visuals(directory,[review_id])
        pve_dust.clear()
        pve_dust_last.clear()
        pve_damage_feedback.clear()
        pve_target_positions.clear()
        pve_render_positions.clear()
        pve_actor_actions.clear()
        pve_actor_facings.clear()
    var new_visual_events := pve_jx_sword_vfx.observe_snapshot(snapshot)
    # A real enabled school actor is sufficient for its receipt-bound art.
    # Never enable combat/learning gates from presentation; explicit test
    # preview settings remain supported for isolated review.
    var sword_visual := bool(ProjectSettings.get_setting(A3_SWORD_VFX.PREVIEW_SETTING,false))
    var blade_visual := bool(ProjectSettings.get_setting(V8_BLADE_VFX.PREVIEW_SETTING,false))
    for raw_actor in snapshot.actors.values():
        if not (raw_actor is Dictionary) or not bool(raw_actor.get("v63_combat_enabled",false)):
            continue
        sword_visual = sword_visual or bool(raw_actor.get("v63_sword_combat_enabled",false))
        blade_visual = blade_visual or bool(raw_actor.get("v63_blade_combat_enabled",false))
    pve_a3_sword_vfx.observe(new_visual_events,snapshot,sword_visual)
    pve_v8_blade_vfx.observe(new_visual_events,snapshot,blade_visual)
    pve_v9_p2_spell_vfx.observe(new_visual_events,snapshot)
    pve_r2_formation.observe(new_visual_events,snapshot)
    pve_r2_factory.observe(new_visual_events,snapshot)
    var present: Dictionary = {}
    for raw_id in snapshot.actors:
        var id := str(raw_id)
        var actor: Dictionary = snapshot.actors[raw_id]
        present[id] = true
        var position: Vector2 = actor.get("position",Vector2.ZERO)
        pve_target_positions[id] = position
        if not pve_render_positions.has(id):
            pve_render_positions[id] = position
        if not pve_actor_actions.has(id):
            pve_actor_actions[id] = {"action":"idle","started":pve_clock,"until":-1.0}
        if float(actor.get("hp",0.0)) <= 0.0:
            # HUD snapshots arrive about four times a second. Resetting
            # `started` on every one pins a dead Source A rig to its first
            # frames forever; only enter the death action once.
            if str(pve_actor_actions[id].get("action","")) != "die":
                pve_actor_actions[id] = {"action":"die","started":pve_clock,"until":INF}
        elif str(pve_actor_actions[id].get("action","")) == "die":
            pve_actor_actions[id] = {"action":"idle","started":pve_clock,"until":-1.0}
    for id in pve_render_positions.keys().duplicate():
        if not present.has(str(id)):
            pve_render_positions.erase(id)
            pve_target_positions.erase(id)
            pve_actor_actions.erase(id)
            pve_actor_facings.erase(id)
    _apply_pve_actor_events(new_visual_events,snapshot)
    _ingest_pve_damage_feedback(new_visual_events,snapshot)
    if not pve_camera_initialized and camera != null:
        for raw_id in snapshot.actors:
            var actor: Dictionary = snapshot.actors[raw_id]
            if str(actor.get("side","")) == "disciple":
                set_pve_camera(Vector2(actor.get("position",Vector2.ZERO)),1.15)
                pve_camera_initialized = true
                break
    queue_redraw()

func pve_minimap_texture() -> Texture2D:
    return pve_mini_texture

func consume_vfx_advance_metrics() -> Dictionary:
    var event_metrics: Dictionary = pve_jx_sword_vfx.consume_event_observation_metrics()
    var result := {
        "count":pve_vfx_advance_count,
        "total_usec":pve_vfx_advance_usec_total,
        "max_usec":pve_vfx_advance_usec_max,
        "event_rows_examined":int(event_metrics.get("rows_examined",0))
    }
    pve_vfx_advance_count = 0
    pve_vfx_advance_usec_total = 0
    pve_vfx_advance_usec_max = 0
    return result

func _process(delta: float) -> void:
    if not pve_landscape or pve_battle == null:
        return
    pve_clock += maxf(0.0,delta)
    if is_pve_open_field():
        pve_weather = pve_weather_at(pve_battle.now)
        if pve_daylight != null:
            pve_daylight.color = pve_weather["light"]
    elif pve_daylight != null:
        pve_daylight.color = Color.WHITE
    for i in range(pve_dust.size()-1,-1,-1):
        if pve_clock-float(pve_dust[i]["started"]) >= 0.42:
            pve_dust.remove_at(i)
    for index in range(pve_damage_feedback.size()-1,-1,-1):
        if pve_clock-float(pve_damage_feedback[index]["started"]) >= PVE_FEEDBACK_LIFETIME:
            pve_damage_feedback.remove_at(index)
    var vfx_advance_started_usec := Time.get_ticks_usec() if pve_performance_logging_enabled else 0
    pve_jx_sword_vfx.advance(delta)
    pve_a3_sword_vfx.advance(delta)
    pve_v8_blade_vfx.advance(delta)
    pve_v9_p2_spell_vfx.advance(delta)
    pve_r2_formation.advance(delta)
    pve_r2_factory.advance(delta)
    if pve_performance_logging_enabled:
        var vfx_advance_elapsed_usec := Time.get_ticks_usec()-vfx_advance_started_usec
        pve_vfx_advance_count += 1
        pve_vfx_advance_usec_total += vfx_advance_elapsed_usec
        pve_vfx_advance_usec_max = maxi(pve_vfx_advance_usec_max,vfx_advance_elapsed_usec)
    for raw_id in pve_render_positions.keys():
        var id := str(raw_id)
        if pve_target_positions.has(id):
            var actor: Dictionary = pve_battle.actors.get(id,{})
            var current: Vector2 = pve_render_positions[id]
            var destination: Vector2 = pve_target_positions[id]
            var visual_action := str((pve_actor_actions.get(id,{}) as Dictionary).get("action","idle"))
            if visual_action in ["idle","run"] and destination.distance_squared_to(current) > 0.001:
                pve_actor_facings[id] = destination-current
            var next := current.move_toward(destination,maxf(0.1,float(actor.get("move_speed",3.0)))*delta)
            pve_render_positions[id] = next
            if is_pve_open_field() and float(actor.get("hp",0.0)) > 0.0 and current.distance_to(next) > 0.018 and float(pve_weather.get("rain",0.0)) < 0.3:
                if pve_clock-float(pve_dust_last.get(id,-1.0)) >= 0.18 and _visible_world(project(current)):
                    pve_dust_last[id] = pve_clock
                    if pve_dust.size() >= 64:
                        pve_dust.pop_front()
                    pve_dust.append({"position":project(current),"started":pve_clock})
    for raw_id in pve_actor_actions.keys():
        var id := str(raw_id)
        var actor: Dictionary = pve_battle.actors.get(id,{})
        var cue: Dictionary = pve_actor_actions[id]
        if float(actor.get("hp",0.0)) <= 0.0:
            cue["action"] = "die"
            cue["until"] = INF
        elif pve_clock > float(cue.get("until",-1.0)) and str(cue.get("action","")) in ["attack","cast","hit","run"]:
            var moving := (pve_render_positions.get(id,Vector2.ZERO) as Vector2).distance_to(
                pve_target_positions.get(id,Vector2.ZERO)) > 0.035
            var next_action := "run" if moving else "idle"
            if str(cue.get("action","")) != next_action:
                cue["started"] = pve_clock
            cue["action"] = next_action
            cue["until"] = pve_clock+0.2 if moving else -1.0
        pve_actor_actions[id] = cue
    queue_redraw()


# VFX08 presentation-only animation tempo, derived from the same stats
# authority as MapBattleV2. Never changes the actual attack/cast clocks.
func _pve_visual_action_seconds(actor: Dictionary, skill_id: String = "") -> float:
    var stats: Dictionary = V63HumanSkillCombatSystem.effective_attack_stats(
        actor, actor.get("stats", {}))
    if not skill_id.is_empty():
        var definition: Dictionary = CombatSkillSystem.SKILLS.get(skill_id,{})
        if definition.is_empty():
            definition = V63HumanSkillCombatSystem.skill_definition(skill_id)
        var cast_seconds := float(definition.get("cast_time",0.35))
        # Same authoritative windup as the runtime, quantized to its step.
        var seconds := maxf(MapBattleV2.STEP_SECONDS,cast_seconds/maxf(0.1,1.0+float(stats.get("cast_speed",0.0))))
        if pve_battle != null and pve_battle.world_mode:
            seconds = float(MapBattleV2.world_skill_timing(definition,stats)["windup"])
        return ceilf(seconds/MapBattleV2.STEP_SECONDS-0.000001)*MapBattleV2.STEP_SECONDS
    var timing := MapBattleV2.world_basic_timing(actor)
    return float(timing["windup"])+float(timing["recovery"])

func _apply_pve_actor_events(events: Array[Dictionary],snapshot: MapBattleV2) -> void:
    for event in events:
        var kind := str(event.get("type",""))
        var source_id := str(event.get("actor_id",event.get("attacker",event.get("caster",""))))
        var target_id := str(event.get("target",event.get("target_id","")))
        if snapshot.actors.has(source_id) and snapshot.actors.has(target_id) and kind in ["skill_cast","hit","skill_hit","basic_hit","basic_windup"]:
            var to_target: Vector2 = Vector2(snapshot.actors[target_id].get("position",Vector2.ZERO))-Vector2(snapshot.actors[source_id].get("position",Vector2.ZERO))
            if to_target.length_squared() > 0.001:
                pve_actor_facings[source_id] = to_target
        if kind == "move" and snapshot.actors.has(source_id):
            var current_cue: Dictionary = pve_actor_actions.get(source_id,{})
            if str(current_cue.get("action","idle")) in ["idle","run"] or pve_clock >= float(current_cue.get("until",-1.0)):
                if str(current_cue.get("action","")) != "run":
                    pve_actor_actions[source_id] = {"action":"run","started":pve_clock,"until":pve_clock+0.3}
                else:
                    current_cue["until"] = pve_clock+0.3
                    pve_actor_actions[source_id] = current_cue
        elif kind == "telegraph" and dasheng_visual_enabled and snapshot.actors.has(source_id) and str((pve_view_rows.get(source_id,{}) as Dictionary).get("boss_visual_key",""))=="dasheng":
            var cast_age := maxf(0.0,snapshot.now-float(event.get("time",snapshot.now)))
            var windup := maxf(0.05,float(event.get("release_at",snapshot.now))-float(event.get("time",snapshot.now)))
            if cast_age < windup:
                pve_actor_actions[source_id] = {"action":"cast","started":pve_clock-cast_age,"until":pve_clock+windup-cast_age,"windup":windup}
        elif kind == "basic_windup" and snapshot.actors.has(source_id):
            var windup := float(event.get("windup_seconds",0.25))
            var duration := float(event.get("animation_seconds",0.5))
            pve_actor_actions[source_id] = {"action":"attack","started":pve_clock,
                "until":pve_clock+duration,"windup":windup,
                "impact_at":float(event.get("impact_at",-1.0))}
        elif kind == "basic_cancel" and snapshot.actors.has(source_id):
            var cue: Dictionary = pve_actor_actions.get(source_id,{})
            if str(cue.get("action","")) == "attack":
                pve_actor_actions[source_id] = {"action":"idle","started":pve_clock,"until":-1.0}
        elif kind == "skill_cast" and snapshot.actors.has(source_id):
            var skill_id := str(event.get("skill_id", ""))
            var windup := maxf(0.05,float(event.get("windup_seconds",_pve_visual_action_seconds(snapshot.actors[source_id],skill_id))))
            var cast_age := maxf(0.0,snapshot.now-float(event.get("time",snapshot.now)))
            # Preserve charge pose and short follow-through, without replaying
            # an expired cast when several combat receipts arrive together.
            var cast_window := windup+0.25*(MapBattleV2.WORLD_COMBAT_TIME_FACTOR if snapshot.world_mode else 1.0)
            if cast_age < cast_window:
                pve_actor_actions[source_id] = {"action":"cast","started":pve_clock-cast_age,
                    "until":pve_clock+cast_window-cast_age,"windup":windup,
                    "cast_id":str(event.get("cast_id",""))}
        elif kind == "skill_release" and snapshot.actors.has(source_id):
            var current_cast: Dictionary = pve_actor_actions.get(source_id,{})
            var cast_id := str(event.get("cast_id",""))
            if str(current_cast.get("action","")) == "cast" and not cast_id.is_empty() and str(current_cast.get("cast_id","")) == cast_id:
                # A projectile hitting later must not restart its caster pose.
                current_cast["until"] = minf(float(current_cast["until"]),pve_clock+0.25*(MapBattleV2.WORLD_COMBAT_TIME_FACTOR if snapshot.world_mode else 1.0))
                pve_actor_actions[source_id] = current_cast
        elif kind == "hit":
            if str(event.get("kind","")) == "basic" and snapshot.actors.has(source_id):
                var attack_window := _pve_visual_action_seconds(snapshot.actors[source_id])
                var existing: Dictionary = pve_actor_actions.get(source_id,{})
                # If both receipts arrive in one snapshot, start on contact,
                # not a fresh swing after the actual HP has already changed.
                var elapsed_windup := clampf(float(event.get("basic_impact_at",0.0))-float(event.get("basic_windup_at",0.0)),0.0,attack_window)
                if event.has("basic_windup_at"):
                    pve_actor_actions[source_id] = {"action":"attack","started":pve_clock-elapsed_windup,
                        "until":pve_clock+maxf(0.18,attack_window-elapsed_windup),"windup":elapsed_windup}
                elif str(existing.get("action","")) != "attack":
                    pve_actor_actions[source_id] = {"action":"attack","started":pve_clock,"until":pve_clock+attack_window,"windup":0.0}
            # An actual positive hit may play a short reaction, without
            # interrupting the victim's own cast or attack animation.
            if float(event.get("damage",0.0)) > 0.0 and snapshot.actors.has(target_id):
                var victim: Dictionary = snapshot.actors[target_id]
                var victim_cue: Dictionary = pve_actor_actions.get(target_id,{})
                var victim_busy := str(victim_cue.get("action","idle")) in ["attack","cast"] and pve_clock < float(victim_cue.get("until",-1.0))
                if float(victim.get("hp",0.0)) > 0.0 and not victim_busy and str(event.get("kind","")) not in ["dot","v63_poison"]:
                    pve_actor_actions[target_id] = {"action":"hit","started":pve_clock,"until":pve_clock+0.28}
        elif kind == "status_applied" and snapshot.actors.has(target_id) and \
                str(event.get("status","")) in ["stun","freeze","knockback","knock_up","stagger"]:
            pve_actor_actions[target_id] = {"action":"hit","started":pve_clock,"until":pve_clock+0.30}
        elif kind == "downed" and snapshot.actors.has(str(event.get("actor_id",""))):
            var downed_id := str(event.get("actor_id",""))
            pve_actor_actions[downed_id] = {"action":"die","started":pve_clock,"until":INF}

func _view_size() -> Vector2:
    if pve_landscape and is_inside_tree():
        var viewport := get_viewport()
        if viewport != null:
            return viewport.get_visible_rect().size
    return VIEW_SIZE


func _update_chunks() -> void:
    if camera == null:
        return
    if imperial_native_active:
        var settled := _native_lod_settled_zoom(camera.zoom.x) and absf(camera.zoom.x-sect_draw_view_zoom)>=0.000001
        var changed := not sect_draw_view_initialized or camera.position.distance_squared_to(sect_draw_view_position)>=SECT_REDRAW_WORLD_DISTANCE*SECT_REDRAW_WORLD_DISTANCE or absf(camera.zoom.x-sect_draw_view_zoom)>=SECT_REDRAW_ZOOM_DELTA or settled
        if changed:
            sect_draw_view_initialized = true
            sect_draw_view_position = camera.position
            sect_draw_view_zoom = camera.zoom.x
            draw_revision += 1
            queue_redraw()
        return
    var half_view := _view_size()*0.5/camera.zoom.x
    var low := Vector2i(99999,99999)
    var high := Vector2i(-99999,-99999)
    for d in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
        var c := inverse(camera.position+Vector2(half_view.x*d.x,half_view.y*d.y))
        low = low.min(Vector2i(floori(c.x),floori(c.y)))
        high = high.max(Vector2i(ceili(c.x),ceili(c.y)))
    low = (low-Vector2i(3,3)).max(Vector2i.ZERO)
    high = (high+Vector2i(3,3)).min(GRID-Vector2i.ONE)
    var chunks: Array[Vector2i] = []
    for cx in range(clampi(floori(float(low.x)/CHUNK),0,11),clampi(floori(float(high.x)/CHUNK),0,11)+1):
        for cy in range(clampi(floori(float(low.y)/CHUNK),0,11),clampi(floori(float(high.y)/CHUNK),0,11)+1):
            chunks.append(Vector2i(cx,cy))
    var chunks_changed := chunks != active_chunks
    if not pve_landscape:
        # _draw() culls static sect decorations with a 170px/175px buffer.
        # Reusing CanvasItem commands over short camera travel is safe within
        # that cushion; chunk transitions and significant zoom redraw at once.
        var sect_view_changed := not sect_draw_view_initialized
        if sect_draw_view_initialized:
            sect_view_changed = camera.position.distance_squared_to(
                sect_draw_view_position) >= SECT_REDRAW_WORLD_DISTANCE * SECT_REDRAW_WORLD_DISTANCE
            sect_view_changed = sect_view_changed or absf(
                camera.zoom.x-sect_draw_view_zoom) >= SECT_REDRAW_ZOOM_DELTA
        if not chunks_changed and not sect_view_changed:
            return
        if chunks_changed:
            active_chunks = chunks
        sect_draw_view_initialized = true
        sect_draw_view_position = camera.position
        sect_draw_view_zoom = camera.zoom.x
        draw_revision += 1
        queue_redraw()
        return
    # Battle world retains exact per-frame camera-dependent culling/VFX.
    var camera_changed := not pve_static_queue_has_view or not pve_static_queue_camera_position.is_equal_approx(camera.position) or not is_equal_approx(pve_static_queue_zoom,camera.zoom.x)
    if not chunks_changed and not camera_changed and not pve_static_queue_dirty:
        return
    if chunks_changed:
        active_chunks = chunks
    pve_static_queue_dirty = true
    draw_revision += 1
    queue_redraw()

func screen_to_world(screen: Vector2) -> Vector2:
    if camera == null:
        return Vector2.ZERO
    var local_view := screen if pve_landscape else screen-MAP_SCREEN_OFFSET
    return camera.position+(local_view-_view_size()*0.5)/camera.zoom.x

func pick_at_screen(screen: Vector2) -> Dictionary:
    var world := screen_to_world(screen)
    if imperial_native_active:
        return native_pick_world(world)
    # Closest-frontmost manually authored 2.5D silhouette, not the saved
    # placement geometry. Selection dispatches canonical building instance id.
    var result: Dictionary = {}
    var best_distance := INF
    for item in display_instances:
        var place: Vector2 = item["world"]
        var offset := world-place
        # Match the smaller marker silhouette at wide zoom. The canonical
        # building ID/pick row always exists even when only an icon is drawn.
        var radius := SectEndgameVisualBudgetV1.pick_radius(
            camera.zoom.x,bool(item["managed"]))
        var roof_bias := 36.0 if not bool(item["managed"]) or camera.zoom.x >= SectEndgameVisualBudgetV1.COMPACT_SITE_ZOOM else 5.0
        if not pve_landscape and map_layout_version >= SectResidenceSiteV1.APPROVED_LAYOUT:
            var art_scale := _map01_art_scale(str(item["destination"]),str(item["building_id"]))
            if art_scale > 1.0:
                radius = Vector2(maxf(radius.x,42.0*art_scale),maxf(radius.y,49.0*art_scale))
                roof_bias = 36.0
        var normalized := Vector2(offset.x/radius.x,(offset.y+roof_bias)/radius.y)
        var distance := normalized.length()
        if distance <= 1.0 and distance < best_distance:
            best_distance = distance
            result = item.duplicate(true)
    return result

# Each static 16x16 chunk is one 2D colored triangle mesh instead of 256
# separate CanvasItem polygons. The viewport still redraws on camera motion,
# but its draw command count no longer grows by one per ground tile.
# Road paint is composited into its tile's vertex color; road sprites, paths,
# Source A buildings and vegetation stay in the existing overlay/depth pass.
# Terrain and road art are immutable within the current view instance.
# Build source-SHA-gated textures, colors and projected rectangles once on
# startup, never during user camera pan/zoom/production progress repaint.
func _cache_static_overlays() -> void:
    terrain_overlays_by_chunk.clear()
    road_overlays_by_chunk.clear()
    var overlay_rect := Rect2i(Vector2i.ZERO,GRID) if pve_landscape else SectResidenceSiteV1.construction_bounds(map_layout_version)
    for iy in range(overlay_rect.position.y,overlay_rect.end.y):
        for ix in range(overlay_rect.position.x,overlay_rect.end.x):
            var cell := Vector2i(ix,iy)
            var chunk := Vector2i(ix/CHUNK,iy/CHUNK)
            var center := project(Vector2(cell))
            var terrain_key := _terrain_texture_key(cell)
            if not terrain_key.is_empty() and render_art.has(terrain_key):
                var tint := Color(0.96,0.98,0.94,0.48)
                if terrain_key.ends_with("stone_border.png"):
                    tint = Color(0.92,0.96,0.93,0.52)
                elif terrain_key.ends_with("stone_runes.png"):
                    tint = Color(0.94,0.97,1.0,0.58)
                elif terrain_key.ends_with("stone_variant.png"):
                    tint = Color(0.92,0.95,0.91,0.36)
                if not terrain_overlays_by_chunk.has(chunk):
                    terrain_overlays_by_chunk[chunk] = []
                (terrain_overlays_by_chunk[chunk] as Array).append({
                    "texture":render_art[terrain_key],
                    "rect":Rect2(center-Vector2(HALF_W,HALF_H),Vector2(HALF_W*2.0,HALF_H*2.0)),
                    "tint":tint
                })
            if not _is_road(cell):
                continue
            var road_key := "env01_assets/roads/%s" % str(ROAD_TEXTURES[_road_key(cell)])
            if not render_art.has(road_key):
                continue
            if not road_overlays_by_chunk.has(chunk):
                road_overlays_by_chunk[chunk] = []
            (road_overlays_by_chunk[chunk] as Array).append({
                "center":center,
                "texture":render_art[road_key],
                "rect":Rect2(center-Vector2(HALF_W*1.1,HALF_H*1.15),
                    Vector2(HALF_W*2.2,HALF_H*2.3)),
                "shoulder":PackedVector2Array([
                    center+Vector2(0,-HALF_H*1.42),
                    center+Vector2(HALF_W*1.33,0),
                    center+Vector2(0,HALF_H*1.42),
                    center+Vector2(-HALF_W*1.33,0)
                ]),
                "shoulder_color":SectMapD2Landscape.road_shoulder_color(cell)
            })


# PVE presentation only: mute busy forest details and reveal warm travel lanes.
# Preserve the source texture, collision cells and source map identity.
func _pve_ground_tone(cell: Vector2i) -> Color:
    if _pve_uses_natural_cave():
        # Constant cool cave ambient matches fringe; rock material retains
        # authored detail, not the rejected quiet/blurred ground derivative.
        return Color.WHITE if _pve_uses_premium_cave() else Color(0.53,0.64,0.72)
    if _pve_uses_natural_ground():
        # Preserve the baked color hierarchy; no grayscale wash or per-tile modulation.
        return Color.WHITE
    var x := float(cell.x)
    var y := float(cell.y)
    var variation := clampf(0.50+0.27*sin(x*0.19+sin(y*0.14)*1.6)+0.18*cos(y*0.27+x*0.08),0.0,1.0)
    var tone := Color(0.79,0.87,0.73).lerp(Color(1.0,0.98,0.85),variation)
    if is_pve_open_field():
        # Ground-only material variation. No new colliders, trees, roads or
        # props; low-frequency meadow and dry-earth patches retain readability.
        var patch := 0.50+0.30*sin(x*0.27+y*0.09)+0.19*cos(y*0.31-x*0.10)
        var depth:=clampf((x+y)/float(GRID.x+GRID.y),0.0,1.0)
        var depth_tint:=Color(0.86,0.93,0.95).lerp(Color(1.0,0.99,0.90),smoothstep(0.08,0.92,depth))
        var ground_tint:=Color(0.91,0.95,0.92).lerp(Color(0.99,1.0,0.97),clampf(patch,0.0,1.0))
        if not pve_realm_art_profile.is_empty():
            var grade:=Color.from_string(str(pve_realm_art_profile.get("grade","ffffff")),Color.WHITE)
            if _pve_is_golden():
                var macro:=0.5+0.5*sin(x*0.032+sin(y*0.041)*1.4)
                var quiet_tint:=Color(0.91,0.92,0.90).lerp(Color(1.0,1.0,0.98),macro)
                return quiet_tint*Color.WHITE.lerp(grade,0.19)
            return ground_tint*depth_tint*Color.WHITE.lerp(grade,0.22)
        return ground_tint*depth_tint
    var path_weight := 0.0
    var blocked_weight := 0.0
    for dy in range(-1,2):
        for dx in range(-1,2):
            var near := cell+Vector2i(dx,dy)
            var weight := maxf(0.0,1.0-Vector2(dx,dy).length()/1.8)
            if pve_path_cells.has(near):
                path_weight = maxf(path_weight,weight)
            if pve_obstacle_cells.has(near) and absf(float(near.x)-pve_stream_center_x(float(near.y))) > 4.0:
                blocked_weight = maxf(blocked_weight,weight)
    tone = tone.lerp(Color(0.79,0.78,0.65),blocked_weight*0.44)
    return tone.lerp(Color(1.0,0.89,0.68),path_weight*0.68)


func _sect_ground_tone(cell: Vector2i) -> Color:
    if not _master_active():
        return SectMapD2Landscape.ground_color(cell,STARTER,preview_roads,map_layout_version)
    # World T4 meadow palette; smooth broad variation, not a new map model.
    var drift := 0.035*sin(float(cell.x)*0.31+float(cell.y)*0.13)+0.025*cos(float(cell.x-cell.y)*0.19)
    return Color(139.0/255.0+drift,164.0/255.0+drift,126.0/255.0+drift,1.0)

# The MASTER material was baked with periodic boundaries. Use cell-global
# phases instead of normalizing the projected bounding rectangle per chunk.
# All interior edges agree; wrap edges meet at the periodic 0/1 texels.
const MASTER_MEADOW_PERIOD := 8
static func master_meadow_uvs(cell: Vector2i) -> PackedVector2Array:
    var uv0 := Vector2(posmod(cell.x,MASTER_MEADOW_PERIOD),posmod(cell.y,MASTER_MEADOW_PERIOD))/float(MASTER_MEADOW_PERIOD)
    var step_uv := 1.0/float(MASTER_MEADOW_PERIOD)
    return PackedVector2Array([uv0,uv0+Vector2(step_uv,0),uv0+Vector2(step_uv,step_uv),uv0+Vector2(0,step_uv)])

func _ground_mesh_for_chunk(chunk_id: Vector2i) -> ArrayMesh:
    if ground_chunk_meshes.has(chunk_id):
        return ground_chunk_meshes[chunk_id] as ArrayMesh
    var vertices := PackedVector2Array()
    var colors := PackedColorArray()
    var uvs := PackedVector2Array()
    var indices := PackedInt32Array()
    var origin := chunk_id*CHUNK
    var texture_center := project(Vector2(origin)+Vector2(CHUNK-1,CHUNK-1)*0.5)
    for iy in range(origin.y,mini(origin.y+CHUNK,GRID.y)):
        for ix in range(origin.x,mini(origin.x+CHUNK,GRID.x)):
            var cell := Vector2i(ix,iy)
            var center := project(Vector2(cell))
            # Slow coherent terrain variation and district palettes replace
            # the old repeated checkerboard; this remains VIEW ONLY.
            # PVE uses its hand-painted forest-ground candidate directly;
            # route and river readability come from their separate overlays.
            var tone := _pve_ground_tone(cell) if pve_landscape else _sect_ground_tone(cell)
            var base := vertices.size()
            vertices.append_array(PackedVector2Array([
                center+Vector2(0,-HALF_H),center+Vector2(HALF_W,0),
                center+Vector2(0,HALF_H),center+Vector2(-HALF_W,0)
            ]))
            if _master_active():
                uvs.append_array(master_meadow_uvs(cell))
            elif pve_landscape and is_pve_open_field():
                # Bound every UV to the repeating eight-cell material domain.
                # Shared edges sample the same texels; no dependency on a
                # mutable CanvasItem repeat state, no clamping to edge color.
                var uv0 := Vector2(posmod(ix,PVE_STONE_TILE_CELLS),posmod(iy,PVE_STONE_TILE_CELLS))/float(PVE_STONE_TILE_CELLS)
                var step_uv := 1.0/float(PVE_STONE_TILE_CELLS)
                var base_uvs:=PackedVector2Array([uv0,uv0+Vector2(step_uv,0),uv0+Vector2(step_uv,step_uv),uv0+Vector2(0,step_uv)])
                if not pve_realm_art_profile.is_empty():
                    base_uvs=_pve_material_uvs(_pve_base_ground_id(),cell)
                uvs.append_array(_pve_atlas_uvs(_pve_base_ground_id(),base_uvs))
            else:
                for corner in [Vector2(0,-HALF_H),Vector2(HALF_W,0),Vector2(0,HALF_H),Vector2(-HALF_W,0)]:
                    var point: Vector2 = center+corner-texture_center
                    uvs.append(Vector2(point.x/(CHUNK*HALF_W*2.0)+0.5,point.y/(CHUNK*HALF_H*2.0)+0.5))
            # Interpolate adjacent non-road material at corners to soften the
            # visible tile grid without changing routes or collision.
            if pve_landscape:
                # Shared corner sampling gives continuous clearings and soft path shoulders.
                for direction in [Vector2i(-1,-1),Vector2i(1,-1),Vector2i(1,1),Vector2i(-1,1)]:
                    var d: Vector2i = direction
                    colors.append((tone+_pve_ground_tone(cell+Vector2i(d.x,0))
                        +_pve_ground_tone(cell+Vector2i(0,d.y))+_pve_ground_tone(cell+d))*0.25)
            else:
                # A shared diamond corner has four identical cell samples
                # regardless of which tile owns it. Remove diagonal seams.
                for direction in [Vector2i(-1,-1),Vector2i(1,-1),Vector2i(1,1),Vector2i(-1,1)]:
                    var d: Vector2i = direction
                    var sum := tone
                    for offset in [Vector2i(d.x,0),Vector2i(0,d.y),d]:
                        var near_cell: Vector2i = cell+offset
                        sum += _sect_ground_tone(near_cell)
                    colors.append(sum*0.25)
            indices.append_array(PackedInt32Array([
                base,base+1,base+2,base,base+2,base+3
            ]))
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_COLOR] = colors
    arrays[Mesh.ARRAY_TEX_UV] = uvs
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(
        Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_2D_VERTICES
    )
    ground_chunk_meshes[chunk_id] = mesh
    return mesh

# PVO02. Feather the existing original hand-painted forest-floor material
# into the open R6 stone field. The same 20 large VISUAL clearings used by
# _pve_meadow_scenery are retained. Neither these weights nor the vertices
# are navigation, camp, spawn, or collision authority.
static func pve_painterly_edge_alpha(cell: Vector2) -> float:
    var centre := _pve_visual_camp_center(cell)
    var region := _pve_visual_region(cell)
    var radii: Array[Vector2] = [Vector2(10.5,8.5),Vector2(11.0,7.5),Vector2(8.0,9.0),Vector2(9.5,11.0)]
    var angle := float(posmod(roundi(centre.x)*7+roundi(centre.y)*11,11))*0.285
    var local := (cell-centre).rotated(angle)/radii[region]
    # Low-frequency asymmetric feathering, not identical dirt circles.
    var fringe := 0.23*sin(cell.x*0.22+cell.y*0.16)+0.17*cos(cell.y*0.27-cell.x*0.18)
    var clearing := lerpf(0.34,1.0,smoothstep(0.38,1.65,local.length()+fringe))
    if region==2:
        clearing=lerpf(0.60,1.0,clearing)
    var path_fringe:=0.35*sin(cell.x*0.32+cell.y*0.41)+0.20*cos(cell.y*0.21-cell.x*0.17)
    return clearing*smoothstep(0.85,3.15,_pve_visual_trail_distance(cell)+path_fringe)

# Paving is reserved for landmark courts; travel paths remain natural dirt.
static func _pve_direct_path_alpha(cell: Vector2) -> float:
    var near := INF
    for landmark: Vector2i in PVE_VISUAL_PAVILIONS:
        near=minf(near,cell.distance_to(Vector2(landmark)))
    return 0.70*(1.0-smoothstep(2.8,6.5,near))

# Reuse one ground-mask sample per half-grid vertex across the existing
# cached draw layers. All materials share the same actual atlas page.
func _pve_biome_pool_alpha(point: Vector2) -> float:
    var raw: Array=pve_realm_art_profile.get("hazard_pool",[])
    if raw.size()!=4:
        return 0.0
    var center:=Vector2(float(raw[0]),float(raw[1]))
    var radii:=Vector2(float(raw[2]),float(raw[3]))
    var d: float=((point-center)/radii).length()
    d+=0.10*sin(point.x*0.17+point.y*0.08)+0.07*cos(point.y*0.18-point.x*0.09)
    var safe:=smoothstep(12.0,19.0,_pve_visual_camp_distance(point))*smoothstep(3.1,7.0,_pve_visual_trail_distance(point))
    return clampf((1.0-smoothstep(0.75,1.13,d))*safe,0.0,1.0)

func _pve_golden_ground_weights(point: Vector2) -> PackedFloat32Array:
    var realm:=int(pve_realm_art_profile["realm"])
    var arena:=smoothstep(0.80,1.42,_pve_golden_arena_clearance(point))
    var camp:=smoothstep(8.0,17.0,_pve_visual_camp_distance(point))
    var trail:=1.0-smoothstep(1.2,4.2,_pve_visual_trail_distance(point)+0.20*sin(point.x*0.15))
    var large_patch:=smoothstep(0.35,0.85,0.5+0.5*sin(point.x*0.037+1.3*sin(point.y*0.039)))
    var cover:=arena*camp*(1.0-trail*0.8)
    var pool:=_pve_biome_pool_alpha(point)*arena
    var weights:=PackedFloat32Array([0.0,trail*0.48,0.0,0.0,0.0,0.0])
    if realm==2:
        weights[0]=large_patch*cover*0.52
        weights[2]=(1.0-large_patch)*cover*0.16
        weights[3]=cover*0.09
    elif realm==3 and _pve_uses_natural_basin():
        # The continuous land page already owns routes and clearings. Only
        # authored wet-bank, shallow and deep-water layers are needed here.
        weights[4]=smoothstep(0.015,0.15,pool)*(1.0-smoothstep(0.24,0.55,pool))*0.78
        weights[0]=smoothstep(0.06,0.72,pool)
        weights[2]=smoothstep(0.54,0.94,pool)*0.90
        weights[1]=0.0
    elif realm==3:
        weights[0]=pool
        weights[2]=smoothstep(0.50,0.92,pool)*0.94
        weights[3]=large_patch*cover*(1.0-pool)*0.30
        weights[4]=smoothstep(0.03,0.20,pool)*(1.0-smoothstep(0.22,0.50,pool))*0.53
        weights[1]*=1.0-pool
    elif realm==4 and _pve_uses_natural_cave():
        # Continuous low-frequency rock precincts. Preserve the baked route
        # and fade the secondary layers before the matched terrain fringe.
        var edge:=minf(minf(point.x+0.5,191.5-point.x),minf(point.y+0.5,191.5-point.y))
        var interior:=smoothstep(0.0,8.0,edge)
        var away:=1.0-smoothstep(0.12,0.85,trail)*0.82
        var seam:=0.5+0.5*sin(point.x*0.067+1.1*cos(point.y*0.052))
        weights[0]=interior*away*0.88
        weights[3]=interior*away*smoothstep(0.38,0.86,seam)*0.62
        weights[2]=interior*away*smoothstep(0.50,0.88,large_patch)*arena*0.68
        weights[1]=interior*trail*0.42
    elif realm==5:
        weights[0]=pool
        weights[2]=smoothstep(0.54,0.94,pool)*0.85
        weights[3]=large_patch*cover*(1.0-pool)*0.34
        weights[4]=(1.0-large_patch)*cover*(1.0-pool)*0.18
        weights[1]*=1.0-pool
    else:
        # One broad urban precinct rather than a paving medallion at every camp.
        var precinct:=1.0-smoothstep(0.58,1.10,maxf(absf(point.x-95.5)/45.0,absf(point.y-95.5)/32.0))
        weights[0]=precinct*0.48
        weights[1]=maxf(weights[1],precinct*0.18)
        weights[2]=(1.0-precinct)*large_patch*cover*0.24
        weights[3]=(1.0-precinct)*(1.0-large_patch)*cover*0.25
        weights[4]=(1.0-precinct)*cover*0.12
    return weights

func _pve_atlas_ground_weights(point: Vector2) -> PackedFloat32Array:
    var key:=Vector2i(roundi(point.x*2.0),roundi(point.y*2.0))
    if pve_world_atlas_mask_cache.has(key):
        return pve_world_atlas_mask_cache[key]
    var grass:=pve_painterly_edge_alpha(point)
    var paving:=_pve_direct_path_alpha(point)
    var woodland:=0.5+0.5*sin(point.x*0.075+sin(point.y*0.11)*1.6)*cos(point.y*0.087)
    var north:=1.0-smoothstep(81.0,107.0,point.y)
    var east:=smoothstep(85.0,112.0,point.x)
    var forest:=clampf(north*0.65+east*(1.0-north)*0.62,0.0,1.0)
    if not pve_realm_art_profile.is_empty():
        grass*=float(pve_realm_art_profile.get("cover",1.0))
        paving=maxf(paving,grass*float(pve_realm_art_profile.get("paving",0.0)))
    var weights:=PackedFloat32Array([grass,paving,grass*forest*0.57,grass*forest*smoothstep(0.36,0.83,woodland)*0.84,grass*forest*(1.0-woodland)*0.52,grass*(1.0-grass)*0.85])
    if _pve_is_golden():
        weights=_pve_golden_ground_weights(point)
        pve_world_atlas_mask_cache[key]=weights
        return weights
    if not pve_realm_art_profile.is_empty():
        var realm:=float(pve_realm_art_profile["realm"])
        var pattern:=str(pve_realm_art_profile["pattern"])
        var axis:=point.rotated(realm*0.71)
        var major:=0.5+0.5*sin(axis.x*0.041+1.4*sin(axis.y*0.047))
        var minor:=0.5+0.5*cos(axis.y*0.069+0.8*sin(axis.x*0.064))
        var patch:=smoothstep(0.22,0.82,major)
        var detail:=smoothstep(0.37,0.87,minor)
        var camp:=1.0-smoothstep(8.0,15.0,_pve_visual_camp_distance(point))
        var trail:=1.0-smoothstep(1.0,3.5,_pve_visual_trail_distance(point)+0.30*sin(point.x*0.31+point.y*0.22))
        var cover:=float(pve_realm_art_profile.get("cover",0.5))
        var ground_cover:=lerpf(0.42,0.90,cover)*(1.0-camp*0.60)*(1.0-trail*0.80)
        var paved:=trail*(0.62 if pattern in ["mountain","basin","court"] else 0.38)
        # Courts are separate material precincts, not medallions over every trail.
        var court:=0.0
        if pattern=="court":
            var local:=point-_pve_visual_camp_center(point)
            var rectangular:=maxf(absf(local.x)/12.0,absf(local.y)/9.0)
            court=(1.0-smoothstep(0.70,1.10,rectangular))*smoothstep(0.24,0.80,major)
            paved=maxf(paved,court*0.68)
        weights=PackedFloat32Array([patch*ground_cover,paved,(1.0-patch)*detail*ground_cover,detail*patch*ground_cover*0.66,(1.0-detail)*ground_cover*0.53,court*0.70 if pattern=="court" else ground_cover*0.20*minor])
        var hazard_kind:=str(pve_realm_art_profile.get("biome_hazard","none"))
        if hazard_kind!="none":
            var pool:=_pve_biome_pool_alpha(point)
            var shoreline:=smoothstep(0.015,0.17,pool)*(1.0-smoothstep(0.26,0.52,pool))
            weights[0]=pool
            weights[2]=smoothstep(0.48,0.92,pool)*0.95
            weights[3]*=1.0-pool
            weights[4]=maxf(weights[4]*(1.0-pool),shoreline*0.70)
            weights[5]*=1.0-pool
            weights[1]*=1.0-pool
    pve_world_atlas_mask_cache[key]=weights
    return weights

func _pve_painterly_edge_mesh(chunk_id: Vector2i,layer: int=0) -> ArrayMesh:
    var key:=Vector3i(chunk_id.x,chunk_id.y,layer)
    var path_layer:=layer==1
    if pve_painterly_edge_meshes.has(key):
        return pve_painterly_edge_meshes[key] as ArrayMesh
    var mesh := ArrayMesh.new()
    var vertices := PackedVector2Array()
    var colors := PackedColorArray()
    var uvs := PackedVector2Array()
    var indices := PackedInt32Array()
    var origin := chunk_id*CHUNK
    var corners: Array[Vector2] = [Vector2(-0.5,-0.5),Vector2(0.5,-0.5),
        Vector2(0.5,0.5),Vector2(-0.5,0.5)]
    for iy in range(origin.y,mini(origin.y+CHUNK,GRID.y)):
        for ix in range(origin.x,mini(origin.x+CHUNK,GRID.x)):
            var cell := Vector2i(ix,iy)
            var weights := PackedFloat32Array()
            var maximum := 0.0
            for corner in corners:
                var weight: float=_pve_atlas_ground_weights(Vector2(cell)+corner)[layer]
                weights.append(weight)
                maximum = maxf(maximum,weight)
            if maximum <= 0.001:
                continue
            var base := vertices.size()
            for i in range(4):
                vertices.append(project(Vector2(cell)+corners[i]))
                var region := _pve_visual_region(Vector2(cell)+corners[i])
                var tint: Color = [Color(0.82,0.91,0.81),Color(0.86,0.90,0.83),Color(0.94,0.96,0.87),Color(0.89,0.93,0.86)][region]
                if not pve_realm_art_profile.is_empty():
                    tint=Color.WHITE
                var point:=Vector2(cell)+corners[i]
                var depth:=clampf((point.x+point.y)/float(GRID.x+GRID.y),0.0,1.0)
                var grade:=Color(0.88,0.95,0.98).lerp(Color(1.0,0.99,0.91),smoothstep(0.08,0.92,depth))
                colors.append(Color(tint.r*grade.r,tint.g*grade.g,tint.b*grade.b,weights[i]) if not path_layer else Color(grade.r,grade.g,grade.b,weights[i]))
            # Original authored tile has periodic boundaries. Use the
            # existing cell-global material UVs, not a screenshot backdrop.
            uvs.append_array(_pve_atlas_uvs(_pve_layer_ground_id(layer),_pve_material_uvs(_pve_layer_ground_id(layer),cell)))
            indices.append_array(PackedInt32Array([base,base+1,base+2,base,base+2,base+3]))
    if not vertices.is_empty():
        var arrays := []
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX] = vertices
        arrays[Mesh.ARRAY_COLOR] = colors
        arrays[Mesh.ARRAY_TEX_UV] = uvs
        arrays[Mesh.ARRAY_INDEX] = indices
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_2D_VERTICES)
    pve_painterly_edge_meshes[key] = mesh
    return mesh

# Presentation boundary only. The saved 48x48 buildable grid remains intact.
# Horizontal top/bottom, gently sloping sides, full coverage of all saved lots.
const SECT_ESTATE_MID_Y := SectResidenceSiteV1.ESTATE_CENTER.y
const SECT_ESTATE_MID_X := SectResidenceSiteV1.ESTATE_CENTER.x
const SECT_ESTATE_HALF_WIDTH := SectResidenceSiteV1.ESTATE_HALF_WIDTH
const SECT_ESTATE_HALF_HEIGHT := SectResidenceSiteV1.ESTATE_HALF_HEIGHT
const SECT_ESTATE_SHEAR := SectResidenceSiteV1.ESTATE_SHEAR

static func sect_paving_cell(cell: Vector2i,version: int = 0) -> bool:
    if version >= SectResidenceSiteV1.ISOMETRIC_LAYOUT:
        return SectResidenceSiteV1.construction_bounds(version).has_point(cell)
    return STARTER.has_point(cell)

static func sect_estate_distance(point: Vector2,version: int = SectResidenceSiteV1.APPROVED_LAYOUT) -> float:
    if version >= SectResidenceSiteV1.ISOMETRIC_LAYOUT:
        var uv := SectResidenceSiteV1.estate_uv(point,version)
        return maxf(absf(uv.x-0.5)-0.5,absf(uv.y-0.5)-0.5)*1350.0
    var dy := point.y-SECT_ESTATE_MID_Y
    var dx := point.x-SECT_ESTATE_MID_X-dy*SECT_ESTATE_SHEAR
    return maxf(absf(dx)-SECT_ESTATE_HALF_WIDTH,absf(dy)-SECT_ESTATE_HALF_HEIGHT)

# Clip each isometric stone to the straight perimeter, rather than rounding
# the outline to whole diamonds. UVs are calculated from its original tile.
static func _clip_estate_plane(poly: PackedVector2Array,normal: Vector2,limit: float) -> PackedVector2Array:
    var result := PackedVector2Array()
    if poly.is_empty():
        return result
    var previous := poly[poly.size()-1]
    var prev_dist := normal.dot(previous)-limit
    for current in poly:
        var dist := normal.dot(current)-limit
        if (dist <= 0.0) != (prev_dist <= 0.0):
            result.append(previous.lerp(current,prev_dist/(prev_dist-dist)))
        if dist <= 0.0:
            result.append(current)
        previous = current
        prev_dist = dist
    return result

static func _clip_estate_tile(poly: PackedVector2Array,version: int = SectResidenceSiteV1.APPROVED_LAYOUT) -> PackedVector2Array:
    if version >= SectResidenceSiteV1.ISOMETRIC_LAYOUT:
        # x/y cell half-planes, exactly aligned to 25:13 terrain projection.
        var nx := Vector2(1.0/50.0,1.0/26.0)
        var ny := Vector2(-1.0/50.0,1.0/26.0)
        poly = _clip_estate_plane(poly,nx,126.0)
        poly = _clip_estate_plane(poly,-nx,-70.0)
        poly = _clip_estate_plane(poly,ny,112.0)
        return _clip_estate_plane(poly,-ny,-56.0)
    poly = _clip_estate_plane(poly,Vector2(0,1),SECT_ESTATE_MID_Y+SECT_ESTATE_HALF_HEIGHT)
    poly = _clip_estate_plane(poly,Vector2(0,-1),-SECT_ESTATE_MID_Y+SECT_ESTATE_HALF_HEIGHT)
    poly = _clip_estate_plane(poly,Vector2(1,-SECT_ESTATE_SHEAR),SECT_ESTATE_HALF_WIDTH+SECT_ESTATE_MID_X-SECT_ESTATE_SHEAR*SECT_ESTATE_MID_Y)
    return _clip_estate_plane(poly,Vector2(-1,SECT_ESTATE_SHEAR),SECT_ESTATE_HALF_WIDTH-SECT_ESTATE_MID_X+SECT_ESTATE_SHEAR*SECT_ESTATE_MID_Y)

func _sect_paving_mesh(chunk_id: Vector2i) -> ArrayMesh:
    if sect_paving_meshes.has(chunk_id):
        return sect_paving_meshes[chunk_id] as ArrayMesh
    var vertices := PackedVector2Array()
    var colors := PackedColorArray()
    var uvs := PackedVector2Array()
    var indices := PackedInt32Array()
    var origin := chunk_id*CHUNK
    for y in range(origin.y,mini(origin.y+CHUNK,GRID.y)):
        for x in range(origin.x,mini(origin.x+CHUNK,GRID.x)):
            var cell := Vector2i(x,y)
            var center := project(Vector2(cell))
            if sect_estate_distance(center,map_layout_version) > 40.0:
                continue
            var points := PackedVector2Array([
                center+Vector2(0,-HALF_H),center+Vector2(HALF_W,0),
                center+Vector2(0,HALF_H),center+Vector2(-HALF_W,0)
            ])
            if sect_estate_distance(center,map_layout_version) > -40.0:
                points = _clip_estate_tile(points,map_layout_version)
            if points.size() < 3:
                continue
            var base := vertices.size()
            var tint := 0.96+float(posmod(x*17+y*23+x*y,7))*0.005
            var tone := Color(tint,tint,tint,1.0)
            if map_layout_version >= SectResidenceSiteV1.APPROVED_LAYOUT:
                match SectResidenceSiteV1.estate_zone(center,map_layout_version):
                    "residence": tone *= Color(0.97,0.99,0.97)
                    "production": tone *= Color(1.0,0.98,0.94)
                    "hall": tone *= Color(1.0,1.0,0.97)
                    "cultivation": tone *= Color(0.96,0.99,1.0)
                    "court": tone *= Color(0.99,0.99,0.98)
            for point in points:
                vertices.append(point)
                uvs.append(Vector2(0.5+(point.x-center.x)/(2.0*HALF_W),0.5+(point.y-center.y)/(2.0*HALF_H)))
                colors.append(tone)
            for index in range(1,points.size()-1):
                indices.append_array(PackedInt32Array([base,base+index,base+index+1]))
    var mesh := ArrayMesh.new()
    if not vertices.is_empty():
        var arrays := []
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX] = vertices
        arrays[Mesh.ARRAY_COLOR] = colors
        arrays[Mesh.ARRAY_TEX_UV] = uvs
        arrays[Mesh.ARRAY_INDEX] = indices
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_2D_VERTICES)
    sect_paving_meshes[chunk_id] = mesh
    return mesh

# Architectural low wall, not a new collision boundary. Stone base and
# continuous dark jade roof, with repeated masonry joints and posts.
func _draw_wall_span(a: Vector2,b: Vector2) -> void:
    var span := b-a
    var length := span.length()
    if length < 1.0:
        return
    var n := Vector2(0,-22)
    draw_colored_polygon(PackedVector2Array([a,b,b+n,a+n]),Color("878579"))
    draw_line(a,b,Color("6c6b60"),3.0,true)
    draw_line(a+n,b+n,Color("d0c6ac"),3.0,true)
    draw_line(a+n+Vector2(0,-4),b+n+Vector2(0,-4),Color("3c5752"),9.0,true)
    draw_line(a+n+Vector2(0,-8),b+n+Vector2(0,-8),Color("63796d"),2.0,true)
    var count := maxi(1,ceili(length/100.0))
    for index in range(count+1):
        var foot := a.lerp(b,float(index)/float(count))
        draw_rect(Rect2(foot+Vector2(-5,-27),Vector2(10,28)),Color("9a9583"))
        draw_rect(Rect2(foot+Vector2(-7,-30),Vector2(14,5)),Color("485e54"))

func _draw_sect_estate_border() -> void:
    if map_layout_version >= SectResidenceSiteV1.ISOMETRIC_LAYOUT:
        var tl := _map01_estate_point(Vector2(0,0))
        var tr := _map01_estate_point(Vector2(1,0))
        var br := _map01_estate_point(Vector2(1,1))
        var bl := _map01_estate_point(Vector2(0,1))
        _draw_wall_span(tl,tr)
        _draw_wall_span(tr,br)
        _draw_wall_span(tl,bl)
        # Opening along actual x-axis forward approach (constant grid Y).
        _draw_wall_span(bl,_map01_estate_point(Vector2(0.39,1)))
        _draw_wall_span(_map01_estate_point(Vector2(0.54,1)),br)
        return
    var top := SECT_ESTATE_MID_Y-SECT_ESTATE_HALF_HEIGHT
    var bottom := SECT_ESTATE_MID_Y+SECT_ESTATE_HALF_HEIGHT
    var offset := SECT_ESTATE_HALF_HEIGHT*SECT_ESTATE_SHEAR
    var w := SECT_ESTATE_HALF_WIDTH
    var tl := Vector2(SECT_ESTATE_MID_X-w-offset,top)
    var tr := Vector2(SECT_ESTATE_MID_X+w-offset,top)
    var br := Vector2(SECT_ESTATE_MID_X+w+offset,bottom)
    var bl := Vector2(SECT_ESTATE_MID_X-w+offset,bottom)
    _draw_wall_span(tl,tr)
    _draw_wall_span(tl,bl)
    _draw_wall_span(tr,br)
    # The southern wall has a clear ceremonial opening aligned with the gate.
    var gate_x := project(Vector2(SectResidenceSiteV1.gate_for_layout(map_layout_version))).x
    _draw_wall_span(bl,Vector2(gate_x-110,bottom))
    _draw_wall_span(Vector2(gate_x+110,bottom),br)

# Architectural inlays mark the two future expansion wings without
# drawing empty construction slots in everyday play.
# Courtyard composition: architecture, paved commons and reserved wings.
# Static cached ground texture stays separate from real instance depth queue.
# All decoration is flat and traversable, so no build capacity is consumed.
func _map01_estate_point(uv: Vector2) -> Vector2:
    return SectResidenceSiteV1.estate_point(uv,map_layout_version)

func _map01_ground_quad(uv_a: Vector2,uv_b: Vector2,tint: Color) -> void:
    var points := PackedVector2Array([
        _map01_estate_point(uv_a),
        _map01_estate_point(Vector2(uv_b.x,uv_a.y)),
        _map01_estate_point(uv_b),
        _map01_estate_point(Vector2(uv_a.x,uv_b.y))])
    draw_colored_polygon(points,tint)

func _map01_court_frame(a: Vector2,b: Vector2,tone: Color) -> void:
    _map01_ground_quad(a,b,tone)
    var outline := PackedVector2Array([
        _map01_estate_point(a),
        _map01_estate_point(Vector2(b.x,a.y)),
        _map01_estate_point(b),
        _map01_estate_point(Vector2(a.x,b.y)),
        _map01_estate_point(a)])
    draw_polyline(outline,Color(0.47,0.48,0.42,0.48),5.0,true)
    var inset := Vector2(0.006,0.012)
    var inside_a := a+inset
    var inside_b := b-inset
    var inner := PackedVector2Array([
        _map01_estate_point(inside_a),
        _map01_estate_point(Vector2(inside_b.x,inside_a.y)),
        _map01_estate_point(inside_b),
        _map01_estate_point(Vector2(inside_a.x,inside_b.y)),
        _map01_estate_point(inside_a)])
    draw_polyline(inner,Color(0.92,0.87,0.72,0.72),3.0,true)

func _draw_approved_district_inlays() -> void:
    # Broad finished courtyards and a common transverse promenade rather than
    # one uniform slab. The rectangles designate whole district courts,
    # not empty building slots or fabricated production.
    _map01_court_frame(Vector2(0.024,0.05),Vector2(0.283,0.43),Color(0.75,0.79,0.71,0.22))
    _map01_court_frame(Vector2(0.024,0.51),Vector2(0.283,0.94),Color(0.69,0.76,0.69,0.23))
    _map01_court_frame(Vector2(0.316,0.045),Vector2(0.535,0.35),Color(0.91,0.81,0.64,0.29))
    _map01_court_frame(Vector2(0.316,0.40),Vector2(0.535,0.69),Color(0.69,0.78,0.75,0.28))
    _map01_court_frame(Vector2(0.568,0.05),Vector2(0.976,0.43),Color(0.86,0.78,0.62,0.26))
    _map01_court_frame(Vector2(0.568,0.51),Vector2(0.976,0.94),Color(0.80,0.74,0.59,0.24))
    _map01_ground_quad(Vector2(0.024,0.443),Vector2(0.976,0.494),Color(0.91,0.85,0.73,0.54))
    # Use SHA-checked original road/terrain art already in the game. Keep
    # all underlying surfaces paved and retain actual route endpoints.
    for chunk_id in active_chunks:
        for row in road_overlays_by_chunk.get(chunk_id,[]):
            var center: Vector2 = row["center"]
            if sect_estate_distance(center,map_layout_version) > -20.0:
                continue
            draw_texture_rect(row["texture"],row["rect"],false,Color(0.95,0.94,0.87,0.60))
    # Stone detailing at court corners using existing game texture.
    var marker: Texture2D = render_art.get("env01_assets/terrain/stone_runes.png") as Texture2D
    if marker != null:
        for uv in [Vector2(0.04,0.07),Vector2(0.266,0.07),Vector2(0.04,0.92),Vector2(0.266,0.92),
                Vector2(0.588,0.07),Vector2(0.957,0.07),Vector2(0.588,0.92),Vector2(0.957,0.92)]:
            var point := _map01_estate_point(Vector2(uv))
            draw_texture_rect(marker,Rect2(point-Vector2(30,16),Vector2(60,32)),false,Color(0.95,0.94,0.87,0.75))

func _draw_map01_platform(p: Vector2,extent: Vector2,tone: Color) -> void:
    # Inlaid stone directly below an actual landmark, not a separate shadow.
    var r := extent*0.5
    var corners := PackedVector2Array([p+Vector2(-r.x,-r.y),p+Vector2(r.x,-r.y),
        p+Vector2(r.x+12,r.y),p+Vector2(-r.x+12,r.y)])
    draw_colored_polygon(corners,tone)
    corners.append(corners[0])
    draw_polyline(corners,Color("b7a98c"),2.0,true)

func _draw_sect_civic_axis() -> void:
    if map_layout_version < 2:
        return
    var hall := project(visual_anchor(&"main_hall",anchor_for(&"main_hall")))
    var gate := project(Vector2(SectResidenceSiteV1.gate_for_layout(map_layout_version)))
    if map_layout_version >= SectResidenceSiteV1.ISOMETRIC_LAYOUT:
        # The path follows the same 26-27 degree axis as the stairs/roofs.
        # All four corners are projected grid coordinates, never screen rectangles.
        # Use the same stone texture inside and outside the boundary. Each
        # diamond is projected in the same coordinate space as the building
        # foundations; never leave a plain screen-space strip beyond the gate.
        for x in range(83,137):
            for y in range(84,89):
                var point := project(Vector2(x,y))
                var corners := PackedVector2Array([
                    point+Vector2(0,-HALF_H),point+Vector2(HALF_W,0),
                    point+Vector2(0,HALF_H),point+Vector2(-HALF_W,0)])
                if x >= 126:
                    draw_colored_polygon(corners,Color("b0ab96"))
                    draw_texture_rect(SECT_FLAGSTONE,Rect2(point-Vector2(HALF_W,HALF_H),Vector2(HALF_W*2,HALF_H*2)),false)
                else:
                    draw_colored_polygon(corners,Color(0.87,0.83,0.71,0.24))
        for y in [83.5,88.5]:
            var edge_a := project(Vector2(83,float(y)))
            var edge_b := project(Vector2(136,float(y)))
            draw_line(edge_a,edge_b,Color("a69a80"),3.0,true)
            draw_line(edge_a+Vector2(0,3),edge_b+Vector2(0,3),Color("ded1b5"),1.5,true)
        var court := project(Vector2(SectResidenceSiteV1.junction_for_layout(map_layout_version)))
        var extent := Vector2(250,130)
        draw_texture_rect(R2_COURT,Rect2(court-extent*0.5,extent),false)
        return
    var center_x := (hall.x+gate.x)*0.5
    var top := hall.y+42.0
    var bottom := gate.y-32.0
    if bottom <= top:
        return
    # Distinct ceremonial stone path, warm border and an engraved jade court.
    draw_rect(Rect2(center_x-73,top,146,bottom-top),Color(0.78,0.75,0.66,0.42))
    for side in [-1.0,1.0]:
        var x: float = center_x+float(side)*73.0
        draw_line(Vector2(x,top),Vector2(x,bottom),Color("a99b7e"),3.0,true)
        draw_line(Vector2(x+float(side)*5.0,top),Vector2(x+float(side)*5.0,bottom),Color("d5c5a3"),2.0,true)
    var court := project(Vector2(ROADS_JUNCTION))
    var court_size := Vector2(230,120)
    draw_texture_rect(R2_COURT,Rect2(court-court_size*0.5,court_size),false,Color(1.0,1.0,1.0,0.83))
    if map_layout_version >= SectResidenceSiteV1.APPROVED_LAYOUT:
        _draw_map01_platform(hall+Vector2(0,5),Vector2(305,92),Color(0.73,0.70,0.62,0.45))
        _draw_map01_platform(gate+Vector2(0,4),Vector2(215,70),Color(0.73,0.70,0.62,0.45))
        # Connect the real gate to the opening through the exterior woodland.
        var edge := SECT_ESTATE_MID_Y+SECT_ESTATE_HALF_HEIGHT
        var walk_top := gate.y+6.0
        draw_rect(Rect2(gate.x-76,walk_top,152,edge+150.0-walk_top),Color("b7ae97"))
        for side in [-1.0,1.0]:
            var edge_x: float = gate.x+float(side)*76.0
            draw_line(Vector2(edge_x,walk_top),Vector2(edge_x,edge+150.0),Color("8f8c7c"),3.0,true)

# Small diegetic district labels, on the real isometric surface. They never
# intercept a tap, block the verified artwork, or affect the AStar road graph.
func _draw_masterplan_lots() -> void:
    if not masterplan_plots_visible or map_layout_version < 2 or pve_landscape:
        return
    var font := ThemeDB.fallback_font
    var lots := SectResidenceSiteV1.annex_sites(map_layout_version)
    for index in range(lots.size()):
        var origin: Vector2i = lots[index]
        if origin == Vector2i(placement_preview.get("site",SectResidenceSiteV1.UNSELECTED)):
            continue
        var occupied := false
        for y in range(SectResidenceSiteV1.HOUSE_FOOTPRINT.y):
            for x in range(SectResidenceSiteV1.HOUSE_FOOTPRINT.x):
                occupied = occupied or house_reserved_tiles.has(origin+Vector2i(x,y))
        if occupied:
            continue
        var center := project(Vector2(origin)+Vector2(1,1))
        if not _visible_world(center):
            continue
        var points := PackedVector2Array([center+Vector2(0,-HALF_H*3),center+Vector2(HALF_W*3,0),center+Vector2(0,HALF_H*3),center+Vector2(-HALF_W*3,0)])
        draw_colored_polygon(points,Color(0.85,0.72,0.39,0.12))
        var closed := points.duplicate()
        closed.append(points[0])
        draw_polyline(closed,Color(0.96,0.81,0.52,0.78),2.0,true)
        if font != null:
            draw_string(font,center+Vector2(-30,4),"LÔ %02d" % (index+1),HORIZONTAL_ALIGNMENT_CENTER,60,12,Color(1.0,0.91,0.68))

func _draw_masterplan_district_signs() -> void:
    if map_layout_version < 2 or pve_landscape or masterplan_plots_visible:
        return
    var font := ThemeDB.fallback_font
    if font == null:
        return
    # Small, legible wayfinding plaques in open ground. Their screen size
    # stays stable as the camera zooms; they never consume pointer events.
    # At overview show restrained section titles only; close-up uses
    # architecture and the existing district navigation. No floating cards.
    if map_layout_version >= SectResidenceSiteV1.APPROVED_LAYOUT:
        if camera.zoom.x > 0.62:
            return
        var titles := [
            ["ĐỆ TỬ XÁ",Vector2(0.13,0.24)],
            ["ĐẠI ĐIỆN",Vector2(0.425,0.075)],
            ["SẢN XUẤT",Vector2(0.775,0.075)],
            ["TU LUYỆN",Vector2(0.425,0.47)],
            ["SƠN MÔN",Vector2(0.425,0.94)]]
        if map_layout_version >= SectResidenceSiteV1.ISOMETRIC_LAYOUT:
            # Titles are placed in the unbuilt commons instead of over roofs.
            titles = [
                ["ĐỆ TỬ XÁ",Vector2(0.14,0.65)],
                ["ĐẠI ĐIỆN",Vector2(0.39,0.24)],
                ["SẢN XUẤT",Vector2(0.89,0.40)],
                ["TU LUYỆN",Vector2(0.39,0.62)],
                ["SƠN MÔN",Vector2(0.47,0.89)]]
        for row in titles:
            var at := _map01_estate_point(Vector2(row[1]))
            var title := str(row[0])
            var width := font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
            draw_set_transform(at,0.0,Vector2.ONE/maxf(camera.zoom.x,0.25))
            draw_string_outline(font,Vector2(-width*0.5,0),title,HORIZONTAL_ALIGNMENT_LEFT,-1,14,3,Color(0.88,0.84,0.75,0.9))
            draw_string(font,Vector2(-width*0.5,0),title,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("3d4c42"))
            draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
        return

# Connect real four-neighbor road cells through bevelled paving strips.
# Every polygon is contained in its original tile, so the visual surface
# does not acquire land or change road/door/path/collision semantics.
const MASTER_ROAD_HALF_WIDTH := 0.36
const MASTER_ROAD_NEIGHBORS := [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]

static func master_road_local_polygon(mask: int) -> PackedVector2Array:
    var r := MASTER_ROAD_HALF_WIDTH
    var points := PackedVector2Array([Vector2(-r,-r),Vector2(r,-r),Vector2(r,r),Vector2(-r,r)])
    if (mask & 1) != 0:
        points.append_array(PackedVector2Array([Vector2(0.5,-r),Vector2(0.5,r)]))
    if (mask & 2) != 0:
        points.append_array(PackedVector2Array([Vector2(-0.5,-r),Vector2(-0.5,r)]))
    if (mask & 4) != 0:
        points.append_array(PackedVector2Array([Vector2(-r,0.5),Vector2(r,0.5)]))
    if (mask & 8) != 0:
        points.append_array(PackedVector2Array([Vector2(-r,-0.5),Vector2(r,-0.5)]))
    var hull := Geometry2D.convex_hull(points)
    if hull.size() > 1 and hull[0] == hull[hull.size()-1]:
        hull.remove_at(hull.size()-1)
    return hull

func _master_road_mesh(chunk_id: Vector2i) -> ArrayMesh:
    if master_road_meshes.has(chunk_id):
        return master_road_meshes[chunk_id] as ArrayMesh
    var vertices := PackedVector2Array()
    var colors := PackedColorArray()
    var uvs := PackedVector2Array()
    var indices := PackedInt32Array()
    var origin := chunk_id*CHUNK
    for iy in range(origin.y,mini(origin.y+CHUNK,GRID.y)):
        for ix in range(origin.x,mini(origin.x+CHUNK,GRID.x)):
            var cell := Vector2i(ix,iy)
            if not preview_roads.has(cell):
                continue
            var mask := 0
            for side in range(MASTER_ROAD_NEIGHBORS.size()):
                if preview_roads.has(cell+MASTER_ROAD_NEIGHBORS[side]):
                    mask |= 1 << side
            var poly := master_road_local_polygon(mask)
            var center := project(Vector2(cell))
            var base := vertices.size()
            for local_point in poly:
                var offset := project(local_point)
                vertices.append(center+offset)
                uvs.append(Vector2(0.5+offset.x/(2.0*HALF_W),0.5+offset.y/(2.0*HALF_H)))
                colors.append(Color.WHITE)
            for i in range(1,poly.size()-1):
                indices.append_array(PackedInt32Array([base,base+i,base+i+1]))
    var mesh := ArrayMesh.new()
    if not vertices.is_empty():
        var arrays := []
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX] = vertices
        arrays[Mesh.ARRAY_COLOR] = colors
        arrays[Mesh.ARRAY_TEX_UV] = uvs
        arrays[Mesh.ARRAY_INDEX] = indices
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_2D_VERTICES)
    master_road_meshes[chunk_id] = mesh
    return mesh

func _draw_master_roads() -> void:
    var paving := master_art.material_texture("paving")
    for chunk_id: Vector2i in active_chunks:
        var mesh := _master_road_mesh(chunk_id)
        if mesh.get_surface_count() > 0:
            draw_mesh(mesh,paving)

var r18_ground:SubViewport
var r18_transform:Transform2D
var r18_ground_ready:=false
# Explicit fixed-camera review only. Moving the camera returns to the live base.
func r18_cache_fixed_ground() -> void:
    if r18_ids.is_empty() or not pve_landscape or not is_pve_open_field() or r18_ground!=null: return
    r18_transform=get_global_transform_with_canvas()
    r18_ground=SubViewport.new()
    r18_ground.size=Vector2i(_view_size())
    r18_ground.render_target_update_mode=SubViewport.UPDATE_ONCE
    add_child(r18_ground)
    r18_ground.canvas_transform=r18_transform
    var ground:=Node2D.new()
    ground.draw.connect(_paint_world_base.bind(ground))
    r18_ground.add_child(ground)
    await RenderingServer.frame_post_draw
    r18_ground_ready=true
    queue_redraw()

func _paint_world_base(target:CanvasItem) -> void:
    # Ground layer first: cached meshes remain valid for all camera positions.
    # Visibility still uses the original active_chunks and the existing camera.
    var stone_field := pve_landscape and is_pve_open_field()
    if stone_field and pve_world_atlas_entries.has(_pve_fringe_ground_id()):
        target.draw_mesh(_pve_polish_fringe(),pve_open_field_ground_texture)
        if not pve_realm_art_profile.is_empty():
            pve_world_atlas_used[_pve_fringe_ground_id()]=true
    for chunk_id in active_chunks:
        var ground := (pve_open_field_ground_texture if pve_open_field_ground_texture != null else PVE_STONE_CLEARING) if stone_field else (pve_ground_texture if pve_landscape and pve_ground_texture != null else (R2_GROUND if pve_landscape else MAP01_MEADOW))
        if _master_active():
            ground = master_art.material_texture("meadow")
        target.draw_mesh(_ground_mesh_for_chunk(chunk_id),ground)
    if stone_field:
        # All seven ground materials are regions of the same atlas texture.
        pve_world_atlas_used[_pve_base_ground_id()]=true
        # R02 terrain contains the route, shoulders and vegetation materials
        # already. Skip the old six texture overlays to preserve sharpness.
        if _pve_uses_natural_basin():
            # Separate original biome texture page; do not sample atlas UVs
            # against the 3072px land page. Bank below water, deep above shallow.
            var water_page: Texture2D=pve_world_atlas_pages["biome_ground"]
            for layer in [4,0,2]:
                for chunk_id in active_chunks:
                    var basin_mesh:=_pve_painterly_edge_mesh(chunk_id,layer)
                    if basin_mesh.get_surface_count()>0:
                        pve_world_atlas_used[_pve_layer_ground_id(layer)]=true
                        target.draw_mesh(basin_mesh,water_page)
        elif _pve_uses_natural_cave() and not _pve_uses_premium_cave():
            var cave_page: Texture2D=pve_world_atlas_pages["biome_ground"]
            for layer in [0,3,2,1]:
                for chunk_id in active_chunks:
                    var cave_mesh:=_pve_painterly_edge_mesh(chunk_id,layer)
                    if cave_mesh.get_surface_count()>0:
                        pve_world_atlas_used[_pve_layer_ground_id(layer)]=true
                        target.draw_mesh(cave_mesh,cave_page)
        elif not _pve_uses_natural_ground():
            for chunk_id in active_chunks:
                for layer in [0,2,3,4,5,1]:
                    var mesh:=_pve_painterly_edge_mesh(chunk_id,layer)
                    if mesh.get_surface_count()>0:
                        pve_world_atlas_used[_pve_layer_ground_id(layer)]=true
                        target.draw_mesh(mesh,pve_open_field_ground_texture)
            _draw_pve_atlas_decals(target)

func _draw() -> void:
    if imperial_native_active:
        _draw_native_view()
        return
    if imperial_native_repeat_overridden:
        texture_repeat = imperial_native_repeat_before
        imperial_native_repeat_overridden = false
    if _master_required() and not master_art.ready:
        # Fail closed rather than draw the retired V4 compatibility art.
        var font := ThemeDB.fallback_font
        if font != null and camera != null:
            var at := camera.position
            draw_rect(Rect2(at-Vector2(300,40),Vector2(600,80)),Color("17342f"))
            draw_string(font,at-Vector2(290,-4),"MAP01 MASTER: "+master_art.status,HORIZONTAL_ALIGNMENT_CENTER,580,18,Color("e7c879"))
        return
    if r18_ground_ready and is_instance_valid(r18_ground) and get_global_transform_with_canvas()==r18_transform and Vector2(r18_ground.size)==_view_size() and pve_landscape and is_pve_open_field():
        var inv:=r18_transform.affine_inverse()
        draw_texture_rect(r18_ground.get_texture(),Rect2(inv*Vector2.ZERO,inv*_view_size()-inv*Vector2.ZERO),false)
    else:
        _paint_world_base(self)
    if _master_active():
        _draw_master_roads()
        _draw_sect_estate_border()
    elif not pve_landscape:
        # Unified paved estate. Roads are still used by the simulation and
        # construction checks, but are no longer painted as separate strips.
        for chunk_id in active_chunks:
            var paving := _sect_paving_mesh(chunk_id)
            if paving.get_surface_count() > 0:
                draw_mesh(paving,SECT_FLAGSTONE)
        _draw_sect_estate_border()
        if map_layout_version >= SectResidenceSiteV1.APPROVED_LAYOUT:
            _draw_approved_district_inlays()
        _draw_sect_civic_axis()
    else:
        if not is_pve_open_field():
            _draw_pve_stream()
        for chunk_id in active_chunks:
            for row in terrain_overlays_by_chunk.get(chunk_id,[]):
                draw_texture_rect(row["texture"],row["rect"],false,row["tint"])
        for chunk_id in active_chunks:
            for row in road_overlays_by_chunk.get(chunk_id,[]):
                draw_colored_polygon(row["shoulder"],row["shoulder_color"])
                draw_texture_rect(row["texture"],row["rect"],false,Color(0.96,0.95,0.88,0.96))
    if pve_landscape:
        _draw_pve_ground_atmosphere()
        _draw_pve_weather_ground()
        _draw_pve_monster_warnings()
        _draw_pve_actor_depth_merge()
        _draw_pve_breeze()
        pve_a3_sword_vfx.draw_on(self,pve_render_positions,Callable(self,"_a3_project"),1.0)
        pve_v8_blade_vfx.draw_on(self,pve_render_positions,Callable(self,"_a3_project"),1.0)
        pve_r2_formation.draw_on(self,pve_render_positions,Callable(self,"_a3_project"))
        pve_r2_factory.draw_on(self,pve_render_positions,Callable(self,"_a3_project"))
        _draw_pve_rain()
        _draw_pve_damage_feedback()
        _draw_pve_nameplates()
        return
    _draw_masterplan_lots()
    # District navigation already names each area. Avoid duplicate labels
    # obscuring the roof silhouettes; the building captions are sufficient.
    # Sort all decorations with building art by actual projected ground depth.
    # One draw surface and one depth queue prevent large roofs from showing
    # behind trees which should occlude them.
    var queue: Array[Dictionary] = []
    for item in display_instances:
        if _visible_world(item["world"]):
            queue.append({"y":(item["world"] as Vector2).y,"kind":"building","data":item})
    for chunk_id in active_chunks:
        for item in decoration_items_by_chunk.get(chunk_id,[]):
            if not pve_landscape and house_reserved_tiles.has(item["cell"]):
                continue
            if _visible_world(item["world"]):
                queue.append({"y":(item["world"] as Vector2).y,"kind":"vegetation","data":item})
    if pve_landscape and pve_battle != null:
        for raw_id in pve_battle.actors:
            var id := str(raw_id)
            var actor: Dictionary = pve_battle.actors[raw_id]
            var cell: Vector2 = pve_render_positions.get(id,actor.get("position",Vector2.ZERO))
            var foot := project(cell)
            if _visible_world(foot):
                queue.append({"y":foot.y,"kind":"pve_actor","data":{"id":id,"actor":actor,"cell":cell}})
    # Preserve all canonical picking rows while limiting oversized temporary
    # SVG roofs to the focused worksite plus the nearest four view candidates.
    var site_candidates: Array[Dictionary] = []
    for entry in queue:
        if str(entry["kind"]) != "building":
            continue
        var item: Dictionary = entry["data"]
        if bool(item["managed"]) and MAP_D2_CANDIDATE_SITES.has(str(item["destination"])):
            site_candidates.append({
                "id":str(item["building_id"]),
                "center_distance":(item["world"] as Vector2).distance_squared_to(camera.position)
            })
    var detailed := SectEndgameVisualBudgetV1.choose_detailed_producers(
        site_candidates,camera.zoom.x,selected_visual_site_id)
    queue.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
        return float(a["y"]) < float(b["y"])
    )
    for entry in queue:
        var item: Dictionary = entry["data"]
        if str(entry["kind"]) == "pve_actor":
            _draw_pve_actor(item)
            continue
        var place: Vector2 = item["world"]
        if str(entry["kind"]) == "vegetation":
            var tex: Texture2D = item["texture"]
            var scaled := tex.get_size()*float(item["scale"])
            # Remove disconnected miniature polygon shadows; retain sprite bases.
            var visual_anchor_px := Vector2(item.get("anchor",Vector2(tex.get_width()*0.5,tex.get_height()-4.0/float(item["scale"]))))*float(item["scale"])
            draw_texture_rect(tex,Rect2(place-visual_anchor_px,scaled),false)
        else:
            _draw_building(place,str(item["destination"]),bool(item["managed"]),
                detailed.has(str(item["building_id"])),
                str(item["building_id"]),str(item.get("view_direction","A")))
    _draw_masterplan_district_signs()
    _draw_placement_preview()

func _ensure_pve_static_draw_queue() -> void:
    var camera_changed := not pve_static_queue_has_view or not pve_static_queue_camera_position.is_equal_approx(camera.position) or not is_equal_approx(pve_static_queue_zoom,camera.zoom.x)
    var chunks_changed := pve_static_queue_chunks != active_chunks
    var selection_changed := pve_static_queue_selected_site != selected_visual_site_id
    if not pve_static_queue_dirty and not camera_changed and not chunks_changed and not selection_changed:
        return
    var queue: Array[Dictionary] = []
    for item in display_instances:
        if _visible_world(item["world"]):
            queue.append({"y":(item["world"] as Vector2).y,"kind":"building","data":item})
    for chunk_id in active_chunks:
        for item in decoration_items_by_chunk.get(chunk_id,[]):
            if not pve_landscape and house_reserved_tiles.has(item["cell"]):
                continue
            if _visible_world(item["world"]):
                queue.append({"y":(item["world"] as Vector2).y,"kind":"vegetation","data":item})
    queue.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
        return float(a["y"]) < float(b["y"])
    )
    var site_candidates: Array[Dictionary] = []
    for entry in queue:
        if str(entry["kind"]) != "building":
            continue
        var item: Dictionary = entry["data"]
        if bool(item["managed"]) and MAP_D2_CANDIDATE_SITES.has(str(item["destination"])):
            site_candidates.append({
                "id":str(item["building_id"]),
                "center_distance":(item["world"] as Vector2).distance_squared_to(camera.position)
            })
    pve_static_draw_queue = queue
    pve_detailed_site_ids = SectEndgameVisualBudgetV1.choose_detailed_producers(
        site_candidates,camera.zoom.x,selected_visual_site_id)
    pve_static_queue_camera_position = camera.position
    pve_static_queue_zoom = camera.zoom.x
    pve_static_queue_chunks = active_chunks.duplicate()
    pve_static_queue_selected_site = selected_visual_site_id
    pve_static_queue_has_view = true
    pve_static_queue_dirty = false


func _draw_pve_actor_depth_merge() -> void:
    var actors: Array[Dictionary] = []
    if pve_battle != null:
        for raw_id in pve_battle.actors:
            var id := str(raw_id)
            var actor: Dictionary = pve_battle.actors[raw_id]
            var cell: Vector2 = pve_render_positions.get(id,actor.get("position",Vector2.ZERO))
            var foot := project(cell)
            if str(actor.get("side","")) == "monster" and float(actor.get("hp",0.0)) <= 0.0:
                var death: Dictionary = pve_actor_actions.get(id,{})
                if pve_clock-float(death.get("started",pve_clock)) >= PVE_CORPSE_SECONDS:
                    continue
            if _visible_world(foot):
                actors.append({"y":foot.y,"data":{"id":id,"actor":actor,"cell":cell}})
    actors.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
        var aa: Dictionary = a["data"]["actor"]
        var bb: Dictionary = b["data"]["actor"]
        var alive_a := float(aa.get("hp",0.0)) > 0.0
        var alive_b := float(bb.get("hp",0.0)) > 0.0
        if alive_a != alive_b:
            return not alive_a
        if not is_equal_approx(float(a["y"]),float(b["y"])):
            return float(a["y"]) < float(b["y"])
        return str(a["data"]["id"]) < str(b["data"]["id"]))
    # Merge the actual scenery and actor foot positions. Foreground plants
    # fade when they would cover a hunter; older saved map stays unchanged.
    var scenery: Array[Dictionary] = []
    if is_pve_open_field():
        _ensure_pve_static_draw_queue()
        scenery = pve_static_draw_queue
    var cursor := 0
    for entry in actors:
        while cursor < scenery.size() and float(scenery[cursor]["y"]) <= float(entry["y"]):
            _draw_pve_static_item(scenery[cursor])
            cursor += 1
        _draw_pve_actor(entry["data"])
    while cursor < scenery.size():
        _draw_pve_static_item(scenery[cursor])
        cursor += 1

func _draw_pve_static_item(entry: Dictionary) -> void:
    var item: Dictionary = entry["data"]
    if str(entry["kind"]) == "vegetation":
        var tex: Texture2D = item["texture"]
        var scaled := tex.get_size()*float(item["scale"])
        var place: Vector2 = item["world"]
        var pivot: Vector2=item.get("direct_anchor",Vector2(0.5,0.94))
        var art_rect := Rect2(place-scaled*pivot,scaled) if is_pve_open_field() else Rect2(place-Vector2(scaled.x*0.5,scaled.y-4.0),scaled)
        var opacity := 1.0
        var mirror_h:=is_pve_open_field() and _pve_uses_premium_cave() and bool(item.get("flip_h",false))
        if is_pve_open_field():
            # Single authored orientation for every organic atlas sprite.
            pve_world_atlas_used[str(item.get("direct_kind",""))]=true
            draw_set_transform(place,0.0,Vector2(-1.0,1.0) if mirror_h else Vector2.ONE)
            art_rect.position -= place
        var world_art_rect:=Rect2(art_rect.position+(place if is_pve_open_field() else Vector2.ZERO),art_rect.size)
        if mirror_h:
            world_art_rect.position.x=place.x-art_rect.position.x-art_rect.size.x
        # Fade only foreground props that would obscure a living combatant.
        # Picking and collision stay at the original authoritative foot point.
        if pve_battle != null:
            for raw_id in pve_battle.actors:
                var actor: Dictionary = pve_battle.actors[raw_id]
                if float(actor.get("hp",0.0)) <= 0.0:
                    continue
                var actor_foot := project(pve_render_positions.get(str(raw_id),actor.get("position",Vector2.ZERO)))
                if actor_foot.y <= place.y and world_art_rect.intersects(Rect2(actor_foot-Vector2(22,80),Vector2(44,82))):
                    opacity = 0.24
                    break
        var tint:=Color(1,1,1,opacity)
        if is_pve_open_field():
            var cell: Vector2i=item.get("cell",Vector2i.ZERO)
            var depth:=clampf(float(cell.x+cell.y)/float(GRID.x+GRID.y),0.0,1.0)
            tint=Color(0.84,0.92,0.96,opacity).lerp(Color(1.0,0.99,0.91,opacity),smoothstep(0.08,0.92,depth))
        if _pve_is_golden():
            var grade:=Color.from_string(str(pve_realm_art_profile.get("grade","ffffff")),Color.WHITE)
            var art_id:=str(item.get("direct_kind",""))
            var hero:=false
            for raw in pve_realm_art_profile.get("golden_landmarks",[]):
                if str(raw[0])==art_id and Vector2i(int(raw[1]),int(raw[2]))==Vector2i(item["cell"]):
                    hero=true
                    break
            var muted:=Color.WHITE.lerp(grade,0.12 if hero else 0.32)
            tint=Color(tint.r*muted.r,tint.g*muted.g,tint.b*muted.b,tint.a)
        draw_texture_rect(tex,art_rect,false,tint)
        draw_set_transform(Vector2.ZERO)
    else:
        var place: Vector2 = item["world"]
        _draw_building(place,str(item["destination"]),bool(item["managed"]),
            pve_detailed_site_ids.has(str(item["building_id"])),
            str(item["building_id"]),str(item.get("view_direction","A")))


# Water follows actual navigation-space river width, with soft banks.
func _draw_pve_stream() -> void:
    var previous_repeat := texture_repeat
    texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
    var distance := 0.0
    for y in range(0,GRID.y-1,2):
        var y0 := float(y)
        var y1 := float(mini(y+2,GRID.y-1))
        var x0 := pve_stream_center_x(y0)
        var x1 := pve_stream_center_x(y1)
        var next_distance := distance+project(Vector2(x0,y0)).distance_to(project(Vector2(x1,y1)))
        for bank_value in [-1.0,1.0]:
            var bank := float(bank_value)
            var inner0 := project(Vector2(x0+bank*(PVE_STREAM_HALF_WIDTH-0.35),y0))
            var inner1 := project(Vector2(x1+bank*(PVE_STREAM_HALF_WIDTH-0.35),y1))
            var outer0 := project(Vector2(x0+bank*(PVE_STREAM_HALF_WIDTH+0.70),y0))
            var outer1 := project(Vector2(x1+bank*(PVE_STREAM_HALF_WIDTH+0.70),y1))
            draw_polygon(PackedVector2Array([inner0,inner1,outer1,outer0]),
                PackedColorArray([Color(0.30,0.46,0.37,0.94),Color(0.30,0.46,0.37,0.94),
                    Color(0.65,0.70,0.52,0.0),Color(0.65,0.70,0.52,0.0)]))
        var flow := fposmod(pve_clock*0.045,1.0)
        var u0 := distance/PVE_STREAM_TEXTURE_PERIOD-flow
        var u1 := next_distance/PVE_STREAM_TEXTURE_PERIOD-flow
        var left0 := project(Vector2(x0-PVE_STREAM_HALF_WIDTH,y0))
        var left1 := project(Vector2(x1-PVE_STREAM_HALF_WIDTH,y1))
        var right0 := project(Vector2(x0+PVE_STREAM_HALF_WIDTH,y0))
        var right1 := project(Vector2(x1+PVE_STREAM_HALF_WIDTH,y1))
        var bands := [Color(0.83,1.00,0.94),Color(0.69,0.86,0.86),Color(0.61,0.76,0.80),Color(0.69,0.86,0.86),Color(0.83,1.00,0.94)]
        for band in range(4):
            var a := float(band)/4.0
            var z := float(band+1)/4.0
            draw_polygon(PackedVector2Array([left0.lerp(right0,a),left1.lerp(right1,a),
                left1.lerp(right1,z),left0.lerp(right0,z)]),
                PackedColorArray([bands[band],bands[band],bands[band+1],bands[band+1]]),
                PackedVector2Array([Vector2(u0,a),Vector2(u1,a),Vector2(u1,z),Vector2(u0,z)]),
                PVE_STREAM_WATER)
        distance = next_distance
    texture_repeat = previous_repeat

# Show only actual pending monster AoE, not decorative danger circles.
func _draw_pve_monster_warnings() -> void:
    if pve_battle == null or not pve_battle.active:
        return
    for cast_value in pve_battle.pending_casts:
        if not (cast_value is Dictionary):
            continue
        var cast: Dictionary = cast_value
        var caster: Dictionary = pve_battle.actors.get(str(cast.get("caster","")),{})
        if str(caster.get("side","")) != "monster" or float(caster.get("hp",0.0)) <= 0.0:
            continue
        if not cast.has("center") or not cast.has("radius") or float(cast.get("ready",0.0)) <= pve_battle.now:
            continue
        var center: Vector2 = cast["center"]
        var radius := float(cast["radius"])
        if radius <= 0.0 or not _visible_world(project(center)):
            continue
        var points := PackedVector2Array()
        for index in range(48):
            var angle := TAU*float(index)/48.0
            points.append(project(center+Vector2(cos(angle),sin(angle))*radius))
        draw_colored_polygon(points,Color(0.9,0.23,0.12,0.18))
        points.append(points[0])
        draw_polyline(points,Color(1.0,0.56,0.30,0.9),2.0/maxf(camera.zoom.x,0.01),true)


func selected_actor_ring_radius_screen(actor_id: String) -> float:
    if camera == null or pve_battle == null or not pve_selected_actor_ids.has(actor_id):
        return 0.0
    var actor: Dictionary = pve_battle.actors.get(actor_id,{})
    if actor.is_empty() or str(actor.get("side","")) != "disciple" or float(actor.get("hp",0.0)) <= 0.0:
        return 0.0
    var own_cell: Vector2 = pve_render_positions.get(actor_id,actor.get("position",Vector2.ZERO))
    var own_point := project(own_cell)
    var nearest_screen_distance := INF
    for other_value in pve_selected_actor_ids:
        var other_id := str(other_value)
        if other_id == actor_id:
            continue
        var other: Dictionary = pve_battle.actors.get(other_id,{})
        if other.is_empty() or str(other.get("side","")) != "disciple" or float(other.get("hp",0.0)) <= 0.0:
            continue
        var other_cell: Vector2 = pve_render_positions.get(other_id,other.get("position",Vector2.ZERO))
        nearest_screen_distance = minf(nearest_screen_distance,own_point.distance_to(project(other_cell))*camera.zoom.x)
    if is_inf(nearest_screen_distance):
        return 11.0
    # Reserve 4 px between ring edges plus 1.5 px stroke. Since the radius is
    # in screen pixels, crowding never makes selection circles touch at zoom.
    return clampf((nearest_screen_distance-5.5)*0.5,0.0,11.0)

func pve_actor_draw_scale() -> float:
    if camera == null:
        return 0.0
    # Zoom the world around the actors, but cap the Source A sprite's screen
    # footprint at the normal-zoom size. Otherwise zoom 1.35 enlarges the art
    # over neighboring combatants even though their authoritative foot points
    # and selection rings remain separated.
    return minf(camera.zoom.x*0.82,0.82)

# Use actual projected distances, not arbitrary sprite offsets. Crowd scaling
# is bounded and never moves collision, target, damage or VFX coordinates.
func _pve_crowd_scale(id: String, foot: Vector2) -> float:
    if pve_battle == null:
        return 1.0
    var nearest := INF
    for raw_id in pve_battle.actors:
        if str(raw_id) == id:
            continue
        var other: Dictionary = pve_battle.actors[raw_id]
        if float(other.get("hp",0.0)) <= 0.0:
            continue
        var other_foot := project(pve_render_positions.get(str(raw_id),other.get("position",Vector2.ZERO)))
        nearest = minf(nearest,foot.distance_to(other_foot))
    return clampf(nearest/43.0,0.74,1.0)

func _a3_project(cell: Vector2) -> Vector2:
    return project(cell)

func _draw_pve_actor(data: Dictionary) -> void:
    var id := str(data.get("id",""))
    var actor: Dictionary = data.get("actor",{})
    var cell: Vector2 = data.get("cell",Vector2.ZERO)
    var foot := project(cell)
    var side := str(actor.get("side",""))
    var tier := str(actor.get("tier","normal"))
    var alive := float(actor.get("hp",0.0)) > 0.0
    var visual: Dictionary = pve_actor_actions.get(id,{"action":"idle","started":pve_clock})
    var action := "die" if not alive else str(visual.get("action","idle"))
    if alive and pve_clock > float(visual.get("until",-1.0)):
        action = "run" if (pve_target_positions.get(id,cell) as Vector2).distance_to(cell) > 0.035 else "idle"
    # AS-CHAR has a real cast clip; the legacy JX comparison must not hide it.
    if action == "cast" and side == "disciple" and pve_jx_sword_vfx.comparison_style == "jx1" and not (pve_view_rows.get(id,{}) as Dictionary).has("aschar_school"):
        action = "idle"
    var facing: Vector2 = pve_actor_facings.get(id,
        Vector2.RIGHT if side == "disciple" else Vector2.LEFT)
    if action in ["idle","run"] and pve_target_positions.has(id) and pve_render_positions.has(id):
        var movement: Vector2 = (pve_target_positions[id] as Vector2)-(pve_render_positions[id] as Vector2)
        if movement.length_squared() > 0.001:
            facing = movement
    if facing.length_squared() < 0.001:
        facing = Vector2.RIGHT if side == "disciple" else Vector2.LEFT
    var row: Dictionary = pve_view_rows.get(id,{})
    var age := maxf(0.0,pve_clock-float(visual.get("started",pve_clock)))
    var species_id := str(actor.get("species_id",""))
    # Real PvE now prioritizes the saved 12-school/24-sex AS-CHAR identity.
    # This is a visual adapter only; all battle events still come from MapBattleV2.
    var crowd_scale := _pve_crowd_scale(id,foot) if alive else 1.0
    # Grounded oval shadow makes the foot position legible even on detailed grass.
    if alive:
        draw_set_transform(foot,0.0,Vector2(1.0,0.42))
        var shadow_radius := 14.0 if side == "disciple" else (13.0 if species_id == "truc_thu" else 19.0)
        for layer in range(3):
            draw_circle(Vector2.ZERO,shadow_radius*(1.0-float(layer)*0.17),Color(0.035,0.045,0.025,0.08))
        draw_set_transform(Vector2.ZERO)
    var drawn := false
    if dasheng_visual_enabled and side=="monster" and tier=="boss" and str(row.get("boss_visual_key",""))=="dasheng":
        drawn = dasheng_visual.paint(self,action,foot,age,visual,camera.zoom.x if camera != null else 1.0,300.0)
    if not drawn and side == "disciple" and row.has("aschar_school"):
        var school := str(row.get("aschar_school",""))
        var sex := str(row.get("aschar_sex","male"))
        var screen_facing := project(facing)
        # PVO03: exact owner-supplied side-view pair, then preserved V3.
        # Real action, facing, clock and crowd scale remain authoritative.
        # No added gameplay events or duplicate legacy weapon attachment.
        if is_pve_open_field():
            var side_facing := Vector2.RIGHT if screen_facing.x >= 0.0 else Vector2.LEFT
            if r18_ids.has(id) and pve_battle != null:
                drawn = r18_player.paint(self,id,action,foot,screen_facing,age,crowd_scale,visual,pve_clock,pve_battle.encounter_id)
            if not drawn:
                drawn = preload("res://src/presentation/p3/r17_motion.gd").paint(self,id,action,foot,screen_facing,age,crowd_scale,visual)
            if not drawn:
                drawn = preload("res://src/presentation/p3/r16_motion.gd").paint(self,id,action,foot,screen_facing,age,crowd_scale,visual)
            if not drawn:
                drawn = JX_DIRECT_PREVIEW.draw_actor(self,id,sex,action,foot,screen_facing,age,crowd_scale,visual)
            if not drawn:
                drawn = PveASCharFrameRendererV1.draw_pvo03_actor(self,school,sex,
                    action,foot,side_facing,age,0.19*crowd_scale,visual)
            if not drawn:
                drawn = PveASCharFrameRendererV1.draw_live_v3_actor(self,school,sex,
                    action,foot,side_facing,age,0.19*crowd_scale,visual)
        if not drawn:
            drawn = PveASCharFrameRendererV1.draw_actor(self,school,sex,
                action,foot,screen_facing,age,0.155*crowd_scale,maxf(0.0,float(visual.get("until",pve_clock))-float(visual.get("started",pve_clock))))
    # Source-painted frame-by-frame assets replace the shared wolf tint proxy
    # for these three live species. Art does not create or move combat events.
    if not drawn and side == "monster":
        var monster_frame: Dictionary = pve_monster_animation_atlas.frame_region(
            species_id,action,project(facing),age,visual)
        if not monster_frame.is_empty():
            var source: Rect2 = monster_frame["source"]
            var anchor: Vector2 = monster_frame["anchor"]
            var scale_factor := float(monster_frame["scale"])*crowd_scale
            if not r18_ids.is_empty(): scale_factor *= 1.36
            var flip_h := bool(monster_frame.get("flip_h",false))
            var transform_scale := Vector2(-scale_factor if flip_h else scale_factor,scale_factor)
            var tint := Color.WHITE
            if not alive:
                tint.a = 1.0-smoothstep(0.65,PVE_CORPSE_SECONDS,age)
            draw_set_transform(foot,0.0,transform_scale)
            draw_texture_rect_region(monster_frame["texture"],
                Rect2(Vector2(-anchor.x,-anchor.y),source.size),source,tint)
            draw_set_transform(Vector2.ZERO)
            drawn = true
    # Source A remains available for other monsters/Bosses, never for disciples.
    if not drawn and side != "disciple":
        var actor_key := str(row.get("source_a_visual_key",""))
        drawn = not actor_key.is_empty() and pve_source_atlas.has_actor(actor_key)
        if drawn:
            drawn = pve_source_atlas.draw_actor(self,actor_key,action,foot,facing,
                age,pve_actor_draw_scale()*(1.35 if tier == "boss" else (1.18 if tier == "elite" else 1.12))*(1.0 if tier == "boss" else crowd_scale))
    if not drawn:
        var shade := Color("73d6ad") if side == "disciple" else Color("dc9370")
        draw_colored_polygon(PackedVector2Array([foot+Vector2(0,-10),foot+Vector2(8,0),foot+Vector2(0,7),foot+Vector2(-8,0)]),shade)
    # Different, compact ground cues: white/amber attacks, cyan cast,
    # red impact ring only on the actual receipt-driven reaction.
    if alive and action in ["attack","cast","hit"]:
        if action == "cast":
            draw_arc(foot,15.0,0.0,TAU,28,Color(0.53,0.84,0.91,0.40),1.2,true)
    if side == "disciple" and pve_selected_actor_ids.has(id):
        var ring_radius_screen := selected_actor_ring_radius_screen(id)
        if ring_radius_screen > 0.0:
            draw_arc(foot,ring_radius_screen/camera.zoom.x,0.0,TAU,20,
                Color("ffe08a"),1.5/camera.zoom.x,true)
    # Persistent guard/poison cues are driven only by the live actor status.
    # Keep distant ordinary mobs uncluttered; approved spell sprites still
    # own the cast/release/contact phases.
    if alive and (camera.zoom.x >= 0.55 or pve_selected_actor_ids.has(id) or tier == "boss"):
        var statuses: Dictionary = actor.get("status_effects",{})
        var poisoned := false
        for stack in statuses.get("v63_poison",[]):
            if stack is Dictionary and float(stack.get("expires_at",0.0)) > pve_battle.now:
                poisoned = true
                break
        if poisoned:
            draw_arc(foot+Vector2(0,3),15.0,0.0,TAU,24,Color(0.66,0.87,0.30,0.75),1.6,true)
        if float(actor.get("learned_guard_until",-1.0)) > pve_battle.now:
            draw_arc(foot+Vector2(0,3),20.0,0.0,TAU,24,Color(0.43,0.83,0.98,0.78),1.6,true)


# One label per real authoritative hit/heal, never per derived skill_hit/pilot_impact.
func _ingest_pve_damage_feedback(events: Array[Dictionary], snapshot: MapBattleV2) -> void:
    # One real receipt = one number; no summing or duplicate derived hits.
    for event in events:
        var kind := str(event.get("type",""))
        if kind not in ["hit","heal","pilot_hot_tick","pilot_poison_tick"]:
            continue
        var target := str(event.get("target",""))
        if not snapshot.actors.has(target):
            continue
        var healing := kind in ["heal","pilot_hot_tick"]
        var amount := float(event.get("amount",0.0)) if healing else float(event.get("damage",0.0))
        if amount <= 0.0 or not is_finite(amount):
            continue
        var critical := not healing and bool(event.get("critical",false))
        var incoming := str(snapshot.actors[target].get("side","")) == "disciple"
        var tint := Color("a6f879") if healing else (Color("ff6554") if incoming else (Color("ffae35") if critical else Color("ffe58a")))
        var label := ("+" if healing else ("−" if incoming else ""))+("%.0f" % amount if amount >= 1.0 else "%.1f" % amount)
        var origin: Vector2 = pve_render_positions.get(target,snapshot.actors[target].get("position",Vector2.ZERO))
        var attacker := str(event.get("attacker",""))
        var basic_contact := kind == "hit" and str(event.get("kind","")) in ["basic","basic_followup"] and snapshot.actors.has(attacker)
        var angle := 0.0
        var school := ""
        if basic_contact:
            if str(snapshot.actors[attacker].get("side","")) == "disciple":
                school = str((pve_view_rows.get(attacker,{}) as Dictionary).get("aschar_school",""))
            var from: Vector2 = pve_render_positions.get(attacker,snapshot.actors[attacker].get("position",Vector2.ZERO))
            var heading := project(origin)-project(from)
            if heading.length_squared() > 0.001:
                angle = heading.angle() if school in PVE_SCHOOL_CONTACT else heading.angle()+PI*0.25
        var lane := 0
        for item in pve_damage_feedback:
            if str(item.get("target","")) == target:
                lane += 1
        if pve_damage_feedback.size() >= PVE_FEEDBACK_LIMIT:
            pve_damage_feedback.pop_front()
        pve_damage_feedback.append({"target":target,"origin":origin,"started":pve_clock,
            "label":label,"amount":amount,"critical":critical,"healing":healing,
            "color":tint,"lane":lane%7,"basic_contact":basic_contact,"angle":angle,"contact_school":school,
            "receipt_id":str(event.get("event_id",""))})


func _draw_pve_damage_feedback() -> void:
    var font: Font = pve_damage_font if pve_damage_font != null else ThemeDB.fallback_font
    if font == null or camera == null:
        return
    var zoom := maxf(camera.zoom.x,0.01)
    var contacts: Dictionary = {}
    for index in range(pve_damage_feedback.size()-1,-1,-1):
        var item: Dictionary = pve_damage_feedback[index]
        var elapsed := pve_clock-float(item["started"])
        var target := str(item["target"])
        var foot := project(item["origin"])
        if not _visible_world(foot):
            continue
        if bool(item["basic_contact"]) and elapsed < PVE_BASIC_CONTACT_SECONDS and not contacts.has(target):
            contacts[target] = true
            var frame := clampi(int(elapsed/PVE_BASIC_CONTACT_SECONDS*6.0),0,5)
            var region := Rect2(Vector2(frame%3,floori(float(frame)/3.0))*128.0,Vector2(128,128))
            var extent := Vector2.ONE*PVE_BASIC_CONTACT_SIZE*0.72
            draw_set_transform(foot+Vector2(0,-22),float(item["angle"]))
            var atlas: Texture2D = PVE_SCHOOL_CONTACT.get(str(item["contact_school"]),PVE_BASIC_CONTACT)
            draw_texture_rect_region(atlas,Rect2(-extent*0.5,extent),region)
            draw_set_transform(Vector2.ZERO)
    # World anchors, fixed screen font sizes, pop / rise / fade.
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE/zoom)
    for item in pve_damage_feedback:
        var foot := project(item["origin"])
        if not _visible_world(foot):
            continue
        var elapsed := pve_clock-float(item["started"])
        var age := clampf(elapsed/PVE_FEEDBACK_LIFETIME,0.0,1.0)
        var opacity := minf(1.0,elapsed*30.0+0.25)*(1.0-smoothstep(0.58,1.0,age))
        if opacity <= 0.03:
            continue
        var critical := bool(item["critical"])
        var pop := sin(clampf(elapsed/0.18,0.0,1.0)*PI)*0.24 if critical else sin(clampf(elapsed/0.13,0.0,1.0)*PI)*0.10
        var font_size := roundi((30.0 if critical else 23.0)*(1.0+pop))
        var label := str(item["label"])
        var width := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
        var lane := int(item["lane"])
        var side := -1.0 if lane%2 == 1 else 1.0
        var lane_x := side*ceilf(float(lane)/2.0)*23.0 if lane > 0 else 0.0
        var rise := maxf(63.0,48.0*zoom)+age*55.0+floorf(float(lane)/3.0)*19.0
        var at := foot*zoom+Vector2(lane_x+side*age*10.0-width*0.5,-rise)
        var color: Color = item["color"]
        color.a = opacity
        draw_string_outline(font,at+Vector2(0,2),label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,5,Color(0.12,0.08,0.04,opacity*0.55))
        draw_string_outline(font,at,label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,3,Color(0.10,0.08,0.035,opacity))
        draw_string(font,at,label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,color)
    draw_set_transform(Vector2.ZERO)


# Give scarce nameplate screen space to selected, boss and endangered actors.
func _pve_nameplate_priority(id: String) -> int:
    if pve_selected_actor_ids.has(id):
        return 4
    var actor: Dictionary = pve_battle.actors.get(id,{})
    if str(actor.get("tier","")) == "boss":
        return 3
    if str(actor.get("side","")) == "disciple" and float(actor.get("hp",0.0))/maxf(1.0,float(actor.get("max_hp",1.0))) < 0.30:
        return 2
    return 1

func _draw_pve_nameplates() -> void:
    if pve_battle == null or camera == null:
        return
    var font := ThemeDB.fallback_font
    var zoom := maxf(camera.zoom.x,0.01)
    var ids: Array = pve_battle.actors.keys()
    ids.sort_custom(func(a: Variant,b: Variant) -> bool:
        if not is_pve_open_field():
            return int(pve_selected_actor_ids.has(str(a))) > int(pve_selected_actor_ids.has(str(b)))
        var pa := _pve_nameplate_priority(str(a))
        var pb := _pve_nameplate_priority(str(b))
        if pa != pb:
            return pa > pb
        return str(a) < str(b))
    var occupied: Array[Rect2] = []
    for raw_id in ids:
        var id := str(raw_id)
        var actor: Dictionary = pve_battle.actors[id]
        var hp := float(actor.get("hp",0.0))
        if hp <= 0.0:
            continue
        var ally := str(actor.get("side","")) == "disciple"
        var tier := str(actor.get("tier","normal"))
        var selected := pve_selected_actor_ids.has(id)
        var ratio := clampf(hp/maxf(1.0,float(actor.get("max_hp",1.0))),0.0,1.0)
        # Healthy unengaged ordinary mobs need no permanent floating bar.
        if not ally and not selected and tier not in ["boss","elite"] and ratio >= 0.999:
            continue
        var foot := project(pve_render_positions.get(id,actor.get("position",Vector2.ZERO)))
        if not _visible_world(foot):
            continue
        var width := 44.0 if tier == "boss" else (34.0 if ally else 28.0)
        var height := 3.0 if tier != "boss" else 6.0
        var offset := 55.0 if ally else (94.0 if tier == "boss" else (44.0 if str(actor.get("species_id","")) == "truc_thu" else 60.0))
        if is_pve_open_field():
            height = 7.0 if tier == "boss" else 4.0
            if ally:
                var identity: Dictionary = pve_view_rows.get(id,{})
                var art_id: int = PveASCharFrameRendererV1.BRIDGE.actor_id(str(identity.get("aschar_school","")),str(identity.get("aschar_sex","male")))
                if art_id in [48,49]:
                    offset = 76.0
        if ally and has_meta(&"r16_bar") and id == OS.get_environment("TMB_R16_ACTOR"):
            offset = float(get_meta(&"r16_bar"))
        if ally and not OS.get_environment("TMB_R17_PACK").is_empty():
            offset = float(preload("res://src/presentation/p3/r17_motion.gd").bars.get(id,offset))
        if ally and r18_ids.has(id) and r18_player.states.has(id):
            offset = float(r18_player.states[id].offset)
        var at := foot*zoom+Vector2(-width*0.5,-offset*zoom)
        var show_name := selected and pve_selected_actor_ids.size() == 1 and font != null
        var bounds := Rect2(at-Vector2(2,15 if show_name else 2),Vector2(width+4,17.0+height if show_name else height+4.0))
        var name := str((pve_view_rows.get(id,{}) as Dictionary).get("display_name",id))
        if show_name:
            var text_width := font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x
            bounds = bounds.merge(Rect2(at+Vector2((width-text_width)*0.5,-15),Vector2(text_width,14)))
        var overlaps := false
        for used in occupied:
            if used.intersects(bounds):
                overlaps = true
                break
        if overlaps:
            continue
        occupied.append(bounds)
        draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE/zoom)
        draw_rect(Rect2(at-Vector2(1,1),Vector2(width+2,height+2)),Color("182021"))
        draw_rect(Rect2(at,Vector2(width,height)),Color("433e3a"))
        var health_tone := Color("8ed66d") if ally else Color("e87558")
        if ally and ratio < 0.30:
            health_tone = Color("e4a65d")
        draw_rect(Rect2(at,Vector2(width*ratio,height)),health_tone)
        if tier == "boss":
            draw_rect(Rect2(at-Vector2(1,1),Vector2(width+2,height+2)),Color("d6b16a"),false,1.0)
        if show_name:
            var text_width := font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x
            var baseline := at+Vector2((width-text_width)*0.5,-4)
            draw_string_outline(font,baseline,name,HORIZONTAL_ALIGNMENT_LEFT,-1,11,2,Color("182021"))
            draw_string(font,baseline,name,HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("f7eed9"))
        draw_set_transform(Vector2.ZERO)

func _visible_world(point: Vector2) -> bool:
    if camera == null:
        return false
    var half := _view_size()*0.5/camera.zoom.x+Vector2(170,175)
    var delta := (point-camera.position).abs()
    return delta.x <= half.x and delta.y <= half.y

func _is_road(cell: Vector2i) -> bool:
    # Rebuildable read-only ENV-02A map-model route projection.
    var in_world := cell.x >= 0 and cell.y >= 0 and cell.x < GRID.x and cell.y < GRID.y
    if pve_landscape:
        return in_world and not is_pve_open_field() and pve_bridge_at(cell) and preview_roads.has(cell)
    return SectResidenceSiteV1.construction_bounds(map_layout_version).has_point(cell) and preview_roads.has(cell)

func _draw_placement_preview() -> void:
    if placement_preview.is_empty():
        return
    var origin: Vector2i = placement_preview.get("site",SectResidenceSiteV1.UNSELECTED)
    if origin == SectResidenceSiteV1.UNSELECTED:
        return
    var valid := bool(placement_preview.get("ok",false))
    var fill := Color(0.24,0.86,0.57,0.30) if valid else Color(0.96,0.24,0.22,0.30)
    var stroke := Color(0.39,1.0,0.69,0.92) if valid else Color(1.0,0.39,0.29,0.95)
    if imperial_native_active:
        var binding := imperial_space.residence_binding(origin,1)
        if not bool(binding.get("visual_coverage",false)):
            return
        var a := imperial_space.residence_native_cell(Vector2(origin))
        var b := imperial_space.residence_native_cell(Vector2(origin+SectResidenceSiteV1.HOUSE_FOOTPRINT))
        var z := imperial_space.residence_extension_z
        var outline := PackedVector2Array([imperial_space.project_native(a,z),imperial_space.project_native(Vector2(b.x,a.y),z),imperial_space.project_native(b,z),imperial_space.project_native(Vector2(a.x,b.y),z)])
        draw_colored_polygon(outline,fill)
        var closed := outline.duplicate()
        closed.append(outline[0])
        draw_polyline(closed,stroke,2.0,true)
        var tex := _native_texture(str(binding["sprite_path"]))
        if tex != null:
            draw_texture_rect(tex,binding["sprite_rect"],false,Color(1,1,1,.55))
        return
    for y in range(SectResidenceSiteV1.HOUSE_FOOTPRINT.y):
        for x in range(SectResidenceSiteV1.HOUSE_FOOTPRINT.x):
            var center := project(Vector2(origin+Vector2i(x,y)))
            var tile := PackedVector2Array([
                center+Vector2(0,-HALF_H),center+Vector2(HALF_W,0),
                center+Vector2(0,HALF_H),center+Vector2(-HALF_W,0)
            ])
            draw_colored_polygon(tile,fill)
            draw_polyline(PackedVector2Array([tile[0],tile[1],tile[2],tile[3],tile[0]]),stroke,2.0,true)
    var door: Vector2i = SectResidenceSiteV1.doorway(origin)
    var door_center := project(Vector2(door))
    draw_circle(door_center,8.0,Color(0.25,0.80,1.0,0.95))
    draw_circle(door_center,3.0,Color(0.94,0.98,0.91,1.0))
    if _master_active():
        var master_tint := Color(0.75,1.0,0.82,0.50) if valid else Color(1.0,0.65,0.60,0.46)
        master_art.draw_site(self,project(Vector2(origin)),"residence","A",master_tint)
        return
    var art_key := str(HOUSE_TEXTURES["residence"])
    if render_art.has(art_key):
        var texture: Texture2D = render_art[art_key]
        var target: Vector2 = HOUSE_SIZES["residence"]
        var anchor := project(Vector2(origin))
        var tint := Color(0.75,1.0,0.82,0.50) if valid else Color(1.0,0.65,0.60,0.46)
        draw_texture_rect(texture,Rect2(anchor+Vector2(0,-target.y*0.28)-target*0.5,target),false,tint)

func _draw_compact_producer(p: Vector2,kind: String,overview: bool) -> void:
    # Clean compact symbols replace oversized repeated unapproved SVG roofs
    # at wide zoom. NOT a replacement Source A building master.
    # Camera projection and canonical selection/identity remain unchanged.
    var tint := Color(0.51,0.48,0.42)
    var detail := Color(0.85,0.78,0.60)
    match kind:
        "mine":
            tint = Color(0.37,0.44,0.46)
            detail = Color(0.82,0.80,0.65)
        "linh_forest":
            tint = Color(0.30,0.49,0.38)
            detail = Color(0.72,0.83,0.59)
        "spirit_field":
            tint = Color(0.46,0.55,0.36)
            detail = Color(0.91,0.84,0.53)
    # At working zoom use the authored site vignette rather than a flat icon.
    # Far-overview remains bounded by the original lightweight LOD.
    if R2_PRODUCERS.has(kind):
        var miniature: Texture2D = R2_PRODUCERS[kind]
        var extent := Vector2(72.0,54.0) if overview else Vector2(108.0,81.0)
        draw_texture_rect(miniature,Rect2(p-Vector2(extent.x*0.5,extent.y*0.78),extent),false)
        return
    var rx := 15.0 if overview else 20.0
    var ry := 8.0 if overview else 11.0
    var ring := PackedVector2Array([
        p+Vector2(0,-ry),p+Vector2(rx,0),
        p+Vector2(0,ry),p+Vector2(-rx,0)
    ])
    draw_colored_polygon(ring,tint)
    draw_polyline(PackedVector2Array([ring[0],ring[1],ring[2],ring[3],ring[0]]),detail,1.5,true)
    if kind == "mine":
        draw_line(p+Vector2(-7,2),p+Vector2(-1,-5),detail,2.0,true)
        draw_line(p+Vector2(-1,-5),p+Vector2(8,3),detail,2.0,true)
    elif kind == "linh_forest":
        draw_colored_polygon(PackedVector2Array([
            p+Vector2(-7,3),p+Vector2(-2,-6),p+Vector2(3,3)
        ]),detail)
        draw_line(p+Vector2(5,4),p+Vector2(5,-3),detail,2.0,true)
    else:
        for dx in [-7.0,0.0,7.0]:
            draw_line(p+Vector2(dx,3),p+Vector2(dx+2,-4),detail,1.5,true)


func _map01_art_scale(kind: String,building_id: String = "") -> float:
    if pve_landscape or map_layout_version < SectResidenceSiteV1.APPROVED_LAYOUT:
        return 1.0
    if kind == "main_hall":
        return 1.60
    if kind == "gate":
        return 1.37
    if kind in ["cultivation","ren_than_duong","medicine"]:
        return 1.22
    if kind == "residence":
        return 1.33 if building_id.ends_with("_001") else 1.08
    if kind in ["guidance","warehouse","forge"]:
        return 1.28
    return 1.18 if building_id.ends_with("_001") else 1.0

func _draw_building(p: Vector2,kind: String, managed: bool, allow_detail: bool = true,
        building_id: String = "", view_direction: String = "A") -> void:
    var chosen_view := view_direction
    if vis10_b_preview_enabled and vis10_preview_directions.has(building_id):
        chosen_view = str(vis10_preview_directions[building_id])
    if _master_active():
        var master_view := "B" if chosen_view == "B" and kind != "gate" else "A"
        if not master_art.draw_site(self,p,kind,master_view):
            push_error("MAP01 MASTER missing live site: "+kind)
        return
    # Always keep all 100 actual producers in display_instances, but do NOT
    # paint 100 huge candidate buildings in a far overview. This is view LOD,
    # not reducing valid BuildingState instances or workers.
    if managed and (MAP_D2_CANDIDATE_SITES.has(kind) or V3_ART.supported(StringName(kind))):
        if map_layout_version >= SectResidenceSiteV1.APPROVED_LAYOUT and not pve_landscape and not building_id.ends_with("_001") and building_id != selected_visual_site_id:
            _draw_compact_producer(p,kind,true)
            return
        var level := SectEndgameVisualBudgetV1.site_level(camera.zoom.x)
        # Show authentic new architecture for each primary site and selected
        # instance even at normal zoom; distant extra sites keep cheap LOD.
        var v3_showcase := V3_ART.supported(StringName(kind)) and (
            (building_id.ends_with("_001") and (not pve_landscape or camera.zoom.x >= 0.65))
            or (not building_id.is_empty() and building_id == selected_visual_site_id))
        # One genuine Owner-approved Mine landmark remains visible at default
        # map zoom; other 99 possible sites retain cheap LOD unless selected.
        var owner_mine_showcase := kind == "mine" and vis07_mine_owner_art_loaded and (
            (building_id.ends_with("_001") and (not pve_landscape or camera.zoom.x >= 0.65))
            or (not building_id.is_empty() and building_id == selected_visual_site_id))
        var primary_worksite := building_id.ends_with("_001") and (not pve_landscape or camera.zoom.x >= 0.65) and candidate_site_art.has(kind)
        if (level < 2 or not allow_detail) and not v3_showcase and not owner_mine_showcase and not primary_worksite:
            _draw_compact_producer(p,kind,level == 0)
            return
    # Approved new architecture never overwrites the SHA-checked Source A originals.
    # Each sprite is a separate image: two real views, two real working states.
    if managed and V3_ART.supported(StringName(kind)):
        var is_working_v3 := bool(variant_v3_running_ids.get(building_id,false))
        var selected_v3 := V3_ART.sprite_path(StringName(kind),StringName(chosen_view),is_working_v3)
        var image_v3 := variant_v3_textures.get(selected_v3) as Texture2D
        if image_v3 == null and is_working_v3:
            selected_v3 = V3_ART.sprite_path(StringName(kind),StringName(chosen_view),false)
            image_v3 = variant_v3_textures.get(selected_v3) as Texture2D
        if image_v3 != null:
            var target_v3 := V3_ART.display_size(StringName(kind))*_map01_art_scale(kind,building_id)
            draw_texture_rect(image_v3,
                Rect2(p + Vector2(0,-target_v3.y*0.28)-target_v3*0.5,target_v3),false)
            return
    if HOUSE_TEXTURES.has(kind):
        var key := str(HOUSE_TEXTURES[kind])
        if render_art.has(key):
            var image: Texture2D = render_art[key]
            # Real A/B art (not horizontal flip), selected only for this
            # visual instance. Gameplay/footprints remain unchanged.
            var new_house := VIS11_AB.texture_for(StringName(kind),StringName(chosen_view))
            if new_house != null:
                image = new_house
            var target: Vector2 = HOUSE_SIZES[kind]*_map01_art_scale(kind,building_id)
            var offset := Vector2(0.0,-target.y*0.28)
            draw_texture_rect(image,Rect2(p+offset-target*0.5,target),false)
            return
    # New authored WORKSITE VIGNETTES, not approved building art; picking
    # and workload ownership remain the same canonical BuildingState row.
    # If the optional svg import fails, the existing explicit fallback shows.
    if managed and candidate_site_art.has(kind):
        var vignette: Texture2D = candidate_site_art[kind]
        if kind == "mine":
            var new_mine_view := VIS11_AB.texture_for(&"mine",StringName(chosen_view))
            if new_mine_view != null:
                vignette = new_mine_view
        var size: Vector2 = MAP_D2_SITE_SIZE[kind]*_map01_art_scale(kind,building_id)
        draw_texture_rect(vignette,
            Rect2(p-Vector2(size.x*0.5,size.y*0.79),size),false)
        var candidate_font := ThemeDB.fallback_font
        if candidate_font != null:
            var label_text := "MỎ" if kind == "mine" else ("LINH LÂM" if kind == "linh_forest" else "LINH ĐIỀN")
            var width := candidate_font.get_string_size(label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
            var anchor := p+Vector2(-width*0.5,23)
            draw_string_outline(candidate_font,anchor,label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,12,2,Color(0.16,0.25,0.20))
            draw_string(candidate_font,anchor,label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color(0.94,0.90,0.76))
        return
    # Native four-direction ART09 library: select the actual R1 gate span
    # across the east-west civic access and the R0 herbal gallery. Preserve
    # canonical landmark positions, labels, selection and collision.
    if not pve_landscape and map_layout_version >= SectResidenceSiteV1.ISOMETRIC_LAYOUT and kind in ["gate","medicine"]:
        var art09_texture := ART09_MAP01.texture_for(kind)
        if art09_texture != null:
            var maximum := Vector2(MAP01_LANDMARK_SIZES[kind])*_map01_art_scale(kind,building_id)
            var art09_scale := ART09_MAP01.fit_scale(kind,maximum)
            draw_texture_rect(art09_texture,Rect2(p-ART09_MAP01.anchor_for(kind)*art09_scale,art09_texture.get_size()*art09_scale),false)
            var art09_font := ThemeDB.fallback_font
            if art09_font != null and camera.zoom.x > 0.62:
                var art09_label := "CỔNG TÔNG MÔN" if kind == "gate" else "Y QUÁN"
                var art09_width := art09_font.get_string_size(art09_label,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
                var art09_baseline := p+Vector2(-art09_width*0.5,24)
                draw_string_outline(art09_font,art09_baseline,art09_label,HORIZONTAL_ALIGNMENT_LEFT,-1,13,3,Color(0.08,0.15,0.12,0.94))
                draw_string(art09_font,art09_baseline,art09_label,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("f6e8b8"))
            return
    if not pve_landscape and MAP01_LANDMARKS.has(kind):
        var art: Texture2D = MAP01_LANDMARKS[kind]
        var size: Vector2 = MAP01_LANDMARK_SIZES[kind]*_map01_art_scale(kind,building_id)
        if kind == "ren_than_duong":
            # Open training court: actual pavement texture in a small tiled
            # yard, readable as a functional outdoor landmark at overview.
            var tile_size := Vector2(86.0,45.0)
            for iy in range(-1,2):
                for ix in range(-1,2):
                    var center := p+Vector2(float(ix-iy)*43.0,float(ix+iy)*22.5)
                    draw_texture_rect(art,Rect2(center-tile_size*0.5,tile_size),false)
        else:
            draw_texture_rect(art,Rect2(p-Vector2(size.x*0.5,size.y*0.79),size),false)
        var captions := {"cultivation":"TU LUYỆN","ren_than_duong":"RÈN THÂN","medicine":"Y QUÁN","gate":"CỔNG TÔNG MÔN"}
        var caption := str(captions[kind])
        var font := ThemeDB.fallback_font
        if font != null and (kind == "ren_than_duong" or map_layout_version < SectResidenceSiteV1.APPROVED_LAYOUT or camera.zoom.x > 0.62):
            var width := font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
            var baseline := p+Vector2(-width*0.5,24)
            draw_string_outline(font,baseline,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,13,3,Color(0.08,0.15,0.12,0.94))
            draw_string(font,baseline,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("f6e8b8"))
        return
    # MAP25 visual-only fallback: a flat ground footprint, never a fake
    # 3D building. Actual producer rows retain BuildingState.id and tap hitbox.
    # Non-producer landmarks are navigation labels, not constructed buildings.
    var ground := Color(0.53,0.49,0.38)
    var mark := Color(0.78,0.71,0.54)
    var label := kind.replace("_"," ").to_upper()
    match kind:
        "mine":
            ground = Color(0.40,0.43,0.44)
            mark = Color(0.88,0.77,0.50)
            label = "MỎ"
        "linh_forest":
            ground = Color(0.25,0.43,0.32)
            mark = Color(0.75,0.88,0.56)
            label = "LINH LÂM"
        "spirit_field":
            ground = Color(0.43,0.53,0.30)
            mark = Color(0.92,0.84,0.52)
            label = "LINH ĐIỀN"
        "residence":
            label = "CƯ XÁ"
        "cultivation":
            label = "TU LUYỆN"
        "ren_than_duong":
            label = "RÈN THÂN"
        "medicine":
            label = "Y QUÁN"
        "alchemy_hall":
            label = "LUYỆN ĐAN"
        "guidance":
            label = "DẪN TIÊN"
        "gate":
            label = "CỔNG"
    var footprint := PackedVector2Array([
        p+Vector2(0,-18),p+Vector2(37,0),
        p+Vector2(0,18),p+Vector2(-37,0)
    ])
    draw_colored_polygon(footprint,ground)
    draw_polyline(PackedVector2Array([
        footprint[0],footprint[1],footprint[2],footprint[3],footprint[0]
    ]),mark,2.0,true)
    draw_circle(p,5.0,mark)
    if managed:
        draw_circle(p+Vector2(28,1),4.0,Color(0.99,0.78,0.28))
    var font: Font = ThemeDB.fallback_font
    if font != null:
        var font_size := 12
        var label_width := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
        var at := p+Vector2(-label_width*0.5,35)
        draw_string_outline(font,at,label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,2,Color(0.10,0.15,0.11))
        draw_string(font,at,label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color(1,0.98,0.88))

func draw_ellipse_shadow(p: Vector2) -> void:
    draw_colored_polygon(PackedVector2Array([
        p+Vector2(-70,1),p+Vector2(-32,-10),p+Vector2(35,-10),
        p+Vector2(75,1),p+Vector2(30,13),p+Vector2(-35,13)
    ]),Color(0.12,0.20,0.16,0.32))

# Production MAP01 activation. All normal transactions still use the old
# canonical row IDs and logical coordinates. The source is staged only by
# the existing internal living build; absence or unsupported layouts retain
# the current renderer, not an invented set of native producer instances.
func _refresh_native_view(state: SimulationState, rows: Array[Dictionary]) -> void:
    var previous := imperial_native_active
    var previous_v9:=field_v9.active
    var previous_v9_id:=field_v9.field_id
    field_v9.prepare(state,rows)
    var v9_unchanged:=previous_v9==field_v9.active and previous_v9_id==field_v9.field_id
    # Static native art is independent of jobs and simulation clocks; unchanged
    # canonical placement rows reuse the exact existing registered draw data.
    if previous and not pve_landscape and map_layout_version==SectResidenceSiteV1.ISOMETRIC_LAYOUT and imperial_space.native_visual_ready and imperial_space.residence_extension_ready and rows==imperial_native_input_rows and v9_unchanged:
        return
    imperial_native_input_rows.clear()
    imperial_native_active = false
    _sync_native_premium_surface()
    imperial_native_rows.clear()
    imperial_native_draw_rows.clear()
    var reason := ""
    if pve_landscape or map_layout_version!=SectResidenceSiteV1.ISOMETRIC_LAYOUT or not imperial_space.native_visual_ready:
        reason = "native_source_or_layout_unavailable"
    elif not imperial_space.residence_extension_ready:
        reason = "native_annex_unavailable"
    if reason.is_empty() and not imperial_space.configure_producer_annex(rows):
        reason = "expanded_producer_native_placement_unbound"
    if not reason.is_empty():
        if not pve_landscape and imperial_space.ready and (previous or reason != imperial_native_last_reason):
            print("MAP01 IMPERIAL NATIVE VIEW HOLD reason=",reason)
        imperial_native_last_reason = reason
        art_source_status["imperial_native_view"] = reason
        if previous:
            imperial_native_draw_logged = false
            sect_draw_view_initialized = false
            queue_redraw()
        return
    var draw_rows: Array[Dictionary] = []
    var logistics_depth := NAN
    var warehouse_draw: Dictionary = {}
    for art: Dictionary in imperial_space.native_static_rows:
        var draw_art := art.duplicate()
        if field_v9.active:
            if str(art["feature"])=="common_agroforestry":
                draw_art=field_v9.layer("residual",art)
            elif str(art["feature"])=="spirit_field":
                draw_art=field_v9.layer("closed",art)
                # Shared paved court must precede the replacement garden.
                var common_depth:=float(art["depth"])
                for other: Dictionary in imperial_space.native_static_rows:
                    if str(other["feature"])=="common_agroforestry":
                        common_depth=float(other["depth"])
                        break
                draw_art["draw_depth"]=maxf(float(art["depth"]),common_depth+0.05)
        draw_rows.append(draw_art)
        if str(draw_art["feature"]) == "common_logistics":
            logistics_depth = float(draw_art["depth"])
        elif str(draw_art["feature"]) == "warehouse":
            warehouse_draw = draw_art
    # CI297 actual close view and exact PNG composite: the residual
    # logistics group contains an opaque floor which covers the main
    # warehouse roof. Move ONLY its visual draw depth after that group.
    # Gap 0.05 avoids is_equal_approx at depth 148; next source layer is
    # at depth 155. Keep canonical origins and picking depth unchanged.
    if not warehouse_draw.is_empty() and is_finite(logistics_depth):
        warehouse_draw["draw_depth"] = maxf(float(warehouse_draw["depth"]),logistics_depth+0.05)
    var annex_scenery := imperial_space.native_annex_scenery_rows()
    draw_rows.append_array(annex_scenery)
    art_source_status["imperial_annex_scenery_count"]=annex_scenery.size()
    var used_features: Dictionary = {}
    for raw: Dictionary in rows:
        var key := str(raw["destination"])
        var row := raw.duplicate(true)
        var art: Dictionary = {}
        if key=="residence":
            if not bool(raw["managed"]):
                # Legacy empty-residence landmark is not a paid BuildingState.
                # Native construction remains accessible through XAY DUNG; no phantom lodge.
                continue
            var binding := imperial_space.residence_binding(raw["cell"],int(raw["instance_index"]))
            if not bool(binding.get("visual_coverage",false)) or not binding.has("sprite_rect"):
                reason="native_house_uncovered"
                break
            var xy: Vector2 = binding["native_xy"]
            var door: Vector2 = binding["mapped_door_xy"]
            art = {"path":binding["sprite_path"],"rect":binding["sprite_rect"],"kind":"feature",
                "feature":"residence","depth":xy.x+xy.y,
                "world":imperial_space.project_native(xy,float(binding["native_z"]))}
            row["native_door"] = imperial_space.project_native(door,imperial_space.residence_display_height(door))
            draw_rows.append(art)
        elif int(raw.get("instance_index",1))>1:
            var producer: Dictionary = imperial_space.producer_annex_bindings.get(str(raw["building_id"]),{})
            if producer.is_empty():
                reason="expanded_producer_native_placement_unbound"
                break
            art=producer["art"]
            row["native_door"]=producer["world"]
            row["native_route_status"]=producer["status"]
            draw_rows.append(art)
        else:
            art = imperial_space.mining_r61_feature if key=="mine" and imperial_space.mining_r61_active else imperial_space.native_feature_rows.get(key,{})
            if art.is_empty() or used_features.has(key):
                reason="native_feature_unbound:"+key
                break
            used_features[key]=true
            if field_v9.active and key=="spirit_field" and str(raw["building_id"])==field_v9.field_id:
                art=field_v9.layer("closed",art)
                row["field_v9"]=true
            row["native_door"] = imperial_space.native_approach_world(key)
        row["world"]=art["world"]
        row["native_rect"]=art["rect"]
        row["native_path"]=art["path"]
        row["native_depth"]=art["depth"]
        if not (row["native_door"] as Vector2).is_finite():
            reason="native_staging_unbound:"+key
            break
        imperial_native_rows.append(row)
    if not reason.is_empty():
        imperial_native_rows.clear()
        if previous or reason != imperial_native_last_reason:
            print("MAP01 IMPERIAL NATIVE VIEW HOLD reason=",reason)
        imperial_native_last_reason=reason
        art_source_status["imperial_native_view"]=reason
        if previous:
            imperial_native_draw_logged=false
            sect_draw_view_initialized=false
            queue_redraw()
        return
    if imperial_space.forge_b2.active:
        var forge_draw: Dictionary={}
        var common_depth: float=-INF
        for art: Dictionary in draw_rows:
            if str(art["feature"])=="forge":
                forge_draw=art
            elif str(art["feature"])=="common_manufacturing":
                common_depth=float(art["depth"])
        if not forge_draw.is_empty() and is_finite(common_depth):
            forge_draw["draw_depth"]=maxf(float(forge_draw["depth"]),common_depth+.05)
    draw_rows.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
        var da := float(a.get("draw_depth",a["depth"]))
        var db := float(b.get("draw_depth",b["depth"]))
        if is_equal_approx(da,db):
            return str(a["path"])<str(b["path"])
        return da<db)
    imperial_native_rows.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return float(a["native_depth"])<float(b["native_depth"]))
    imperial_native_draw_rows=draw_rows
    imperial_native_input_rows=rows.duplicate(true)
    draw_revision += 1
    imperial_native_active=true
    _sync_native_premium_surface()
    imperial_native_last_reason="native_visual_active_route_holds_retained"
    art_source_status["imperial_native_view"]=imperial_native_last_reason
    art_source_status["imperial_native_producer_bindings"]=imperial_space.producer_annex_bindings.size()
    _refresh_native_annex_road(state)
    if not previous:
        imperial_native_draw_logged=false
        sect_draw_view_initialized=false
        print("MAP01 IMPERIAL NATIVE VIEW ACTIVE rows=",imperial_native_rows.size()," source_groups=",imperial_native_draw_rows.size()," route_clear=",imperial_space.native_route_paths.size(),"/",imperial_space.native_route_rows.size(),"; internal visual activation, not release acceptance")

func _native_texture(path: String) -> Texture2D:
    var rel:=_native_lod_rel(path)
    var candidate:=_art_c1_base.has(rel)
    var source:=ENV_R1_ROOT+"environment_closure/"+str(_art_c1_base[rel]["base_file"]) if candidate else path
    # Separate cache keys ensure prior canonical loads cannot mask a staged
    # candidate. Same registered dimensions; preserve every draw region.
    if not imperial_native_textures.has(source):
        var tex:=ResourceLoader.load(source,"Texture2D") as Texture2D if ResourceLoader.exists(source,"Texture2D") else null
        if candidate:
            var expected: Array=_art_c1_base[rel]["base_size"]
            if tex==null or tex.get_width()!=int(expected[0]) or tex.get_height()!=int(expected[1]):
                _art_c1_missing.append(rel)
                return null
        imperial_native_textures[source]=tex
        if tex!=null:
            _native_base_sizes[source]=tex.get_width()*tex.get_height()*4
            _native_base_loads+=1
    _native_base_touched[source]=_native_base_epoch
    if candidate:
        _art_c1_used[rel]=true
    return imperial_native_textures[source] as Texture2D

func _trim_native_base_cache() -> void:
    _native_base_visible_bytes=0
    _native_base_retained_bytes=0
    var grace:=0
    var inactive: Array[Dictionary]=[]
    for key in imperial_native_textures:
        var bytes:=int(_native_base_sizes.get(key,0))
        _native_base_retained_bytes+=bytes
        var epoch:=int(_native_base_touched.get(key,-1))
        if epoch==_native_base_epoch:
            _native_base_visible_bytes+=bytes
        else:
            inactive.append({"path":str(key),"epoch":epoch,"bytes":bytes})
            grace+=bytes
    inactive.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
        if int(a["epoch"])==int(b["epoch"]):
            return str(a["path"])<str(b["path"])
        return int(a["epoch"])<int(b["epoch"]))
    for row: Dictionary in inactive:
        if grace<=NATIVE_BASE_GRACE_BYTES:
            break
        var path:=str(row["path"])
        var bytes:=int(row["bytes"])
        imperial_native_textures.erase(path)
        _native_base_sizes.erase(path)
        _native_base_touched.erase(path)
        grace-=bytes
        _native_base_retained_bytes-=bytes
        _native_base_evictions+=1

func native_static_cache_stats() -> Dictionary:
    return {"static_draws":_native_static_draw_count,"base_visible_bytes":_native_base_visible_bytes,
        "base_retained_bytes":_native_base_retained_bytes,"base_grace_budget":NATIVE_BASE_GRACE_BYTES,
        "base_entries":imperial_native_textures.size(),"base_loads":_native_base_loads,"base_evictions":_native_base_evictions,
        "master":master_art.resident_texture_stats()}

# Whole-image close-view LOD. Logical rectangles, pick masks, route
# anchors, facility icons and fixed source regions retain canonical data.
func _native_lod_rel(path: String) -> String:
    return path.trim_prefix(ENV_R1_ROOT) if path.begins_with(ENV_R1_ROOT) else ""

func _native_lod_rect(raw: Array) -> Rect2:
    return Rect2(float(raw[0]),float(raw[1]),float(raw[2]),float(raw[3]))

func _native_lod_candidate(candidates: Dictionary,key: String,bytes: int,rect: Rect2,priority: int) -> void:
    var distance:=rect.get_center().distance_squared_to(camera.position)
    if not candidates.has(key) or distance<float(candidates[key]["distance"]):
        candidates[key]={"key":key,"bytes":bytes,"distance":distance,"priority":priority}

# One shared bounded cache for NEW vegetation HD and environment HD.
# Reserve all low and annex textures up front, even if not loaded yet.
# Existing canonical building/terrain/actor caches are outside this budget.
func _prepare_native_detail(view: Rect2) -> void:
    _detail_selected.clear()
    var candidates: Dictionary={}
    if _env_r1_active:
        for layer: String in ["ground","bridge_occluders"]:
            for row: Dictionary in imperial_space.visible_layer_tiles(layer,view):
                var rel:=_native_lod_rel(str(row["path"]))
                if _env_r1_variants.has(rel):
                    var size: Array=_env_r1_variants[rel]["size"]
                    _native_lod_candidate(candidates,"env:"+rel,int(size[0])*int(size[1])*4,row["rect"],0 if layer=="ground" else 2)
    for art: Dictionary in imperial_native_draw_rows:
        if bool(art.get("field_v9",false)) or str(art.get("feature",""))=="annex_scenery":
            continue
        var rel:=_native_lod_rel(str(art["path"]))
        var rect: Rect2=art.get("draw_rect",art["rect"])
        if _veg_r4_variants.has(rel):
            var crop:=_native_lod_rect(_veg_r4_variants[rel]["crop"])
            rect=Rect2((art["rect"] as Rect2).position+crop.position,crop.size)
            if camera.zoom.x>=1.19 and rect.intersects(view):
                _native_lod_candidate(candidates,"veg:"+rel,int(_veg_r4_variants[rel]["hd"]["bytes"]),rect,1)
        elif _env_r1_active and _env_r1_variants.has(rel) and rect.intersects(view):
            var size: Array=_env_r1_variants[rel]["size"]
            var priority:=0 if rel in ["main_hall_0.png","living/common_hall.png"] else 2
            _native_lod_candidate(candidates,"env:"+rel,int(size[0])*int(size[1])*4,rect,priority)
    var ordered: Array=candidates.values()
    ordered.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
        if int(a["priority"])!=int(b["priority"]):
            return int(a["priority"])<int(b["priority"])
        if is_equal_approx(float(a["distance"]),float(b["distance"])):
            return str(a["key"])<str(b["key"])
        return float(a["distance"])<float(b["distance"]))
    var reserved:=_veg_r4_reserved_bytes
    for row: Dictionary in ordered:
        var bytes:=int(row["bytes"])
        if bytes>0 and reserved+bytes<=ENV_R1_BUDGET:
            _detail_selected[str(row["key"])]=bytes
            reserved+=bytes
    # Evict before acquiring new detail. The previous CanvasItem draw may
    # keep a transient GPU reference; this is retained-resource accounting,
    # not a guarantee of driver VRAM peak.
    for key in _env_r1_textures.keys():
        if not _detail_selected.has(key):
            _env_r1_textures.erase(key)
            _detail_loaded_bytes-=int(_detail_sizes.get(key,0))
            _detail_sizes.erase(key)
    _detail_loaded_bytes=maxi(0,_detail_loaded_bytes)

func _native_detail_texture(key: String,path: String,size: Array) -> Texture2D:
    if not _detail_selected.has(key) or size.size()!=2:
        return null
    var bytes:=int(size[0])*int(size[1])*4
    if bytes!=int(_detail_selected[key]):
        return null
    if not _env_r1_textures.has(key):
        if _veg_r4_reserved_bytes+_detail_loaded_bytes+bytes>ENV_R1_BUDGET:
            return null
        var tex := ResourceLoader.load(path,"Texture2D",ResourceLoader.CACHE_MODE_IGNORE) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
        if tex==null or tex.get_width()!=int(size[0]) or tex.get_height()!=int(size[1]):
            return null
        _env_r1_textures[key]=tex
        _detail_sizes[key]=bytes
        _detail_loaded_bytes+=bytes
    return _env_r1_textures[key] as Texture2D

func _env_r1_texture(path: String) -> Texture2D:
    var rel:=_native_lod_rel(path)
    if not _env_r1_active or not _env_r1_variants.has(rel):
        return _native_texture(path)
    var row: Dictionary=_env_r1_variants[rel]
    var size: Array=row["size"]
    var tex:=_native_detail_texture("env:"+rel,ENV_R1_ROOT+_env_variant_directory+rel,size)
    if tex==null:
        return _native_texture(path)
    if not _env_r1_used.has(rel):
        _env_r1_used[rel]=true
        _env_r1_bytes+=int(size[0])*int(size[1])*4
    return tex

func _veg_r4_low_texture(rel: String,row: Dictionary) -> Texture2D:
    if not _veg_r4_low_textures.has(rel):
        var size: Array=row["size"]
        var path:=ENV_R1_ROOT+str(row["file"])
        var bytes:=int(row["bytes"])
        if _veg_r4_low_loaded_bytes+_veg_r4_annex_loaded_bytes+bytes>_veg_r4_reserved_bytes:
            return null
        var tex:=ResourceLoader.load(path,"Texture2D",ResourceLoader.CACHE_MODE_IGNORE) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
        if tex==null or tex.get_width()!=int(size[0]) or tex.get_height()!=int(size[1]):
            return null
        _veg_r4_low_textures[rel]=tex
        _veg_r4_low_loaded_bytes+=bytes
    return _veg_r4_low_textures[rel] as Texture2D

func _veg_r4_annex_texture(ident: String) -> Texture2D:
    if not _veg_r4_annex.has(ident):
        return null
    if not _veg_r4_annex_textures.has(ident):
        var row: Dictionary=_veg_r4_annex[ident]
        var path:=ENV_R1_ROOT+str(row["file"])
        var size: Array=row["size"]
        var bytes:=int(row["bytes"])
        if _veg_r4_low_loaded_bytes+_veg_r4_annex_loaded_bytes+bytes>_veg_r4_reserved_bytes:
            return null
        var tex:=ResourceLoader.load(path,"Texture2D",ResourceLoader.CACHE_MODE_IGNORE) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
        if tex==null or tex.get_width()!=int(size[0]) or tex.get_height()!=int(size[1]):
            return null
        _veg_r4_annex_textures[ident]=tex
        _veg_r4_annex_loaded_bytes+=bytes
    return _veg_r4_annex_textures[ident] as Texture2D

# 0 = not a new vegetation row; 1 = handled but culled;
# 2 = actually drawn; -1 = missing sidecar, never count as new art.
func _draw_veg_r4(art: Dictionary,view: Rect2) -> int:
    if _veg_r4_variants.is_empty():
        return 0
    var rel:=_native_lod_rel(str(art["path"]))
    if str(art.get("feature",""))=="annex_scenery":
        var dest: Rect2=art.get("draw_rect",art["rect"])
        if not dest.intersects(view):
            return 1
        var ident:=str(art.get("annex_source_id",""))
        var tex:=_veg_r4_annex_texture(ident)
        if tex==null:
            _veg_r4_failures.append("annex:"+ident)
            return -1
        draw_texture_rect(tex,dest,false)
        return 2
    if not _veg_r4_variants.has(rel):
        return 0
    var row: Dictionary=_veg_r4_variants[rel]
    var crop:=_native_lod_rect(row["crop"])
    var dest:=Rect2((art["rect"] as Rect2).position+crop.position,crop.size)
    if not dest.intersects(view):
        return 1
    var hd: Dictionary=row["hd"]
    var tex:=_native_detail_texture("veg:"+rel,ENV_R1_ROOT+str(hd["file"]),hd["size"])
    var level:="hd"
    if tex==null:
        tex=_veg_r4_low_texture(rel,row["low"])
        level="low"
    if tex==null:
        _veg_r4_failures.append(rel)
        return -1
    draw_texture_rect(tex,dest,false)
    _veg_r4_used[rel]=level
    return 2

func native_texture_lod_receipt() -> Dictionary:
    return _native_lod_receipt.duplicate(true)

func native_facility_texture(kind: String, id: String = "") -> Texture2D:
    for row: Dictionary in imperial_native_rows:
        if str(row["destination"])==kind and (id.is_empty() or str(row["building_id"])==id):
            return _native_texture(str(row["native_path"]))
    return null

func native_destination_world(destination: StringName, id: StringName = &"") -> Vector2:
    for row: Dictionary in imperial_native_rows:
        if row["destination"]==destination and (id==&"" or row["building_id"]==id):
            return Vector2(row["native_door"])
    var point := imperial_space.native_approach_world(str(destination))
    return point if point.is_finite() else imperial_space.native_approach_world("main_hall")

func native_pick_world(point: Vector2) -> Dictionary:
    for i in range(imperial_native_rows.size()-1,-1,-1):
        var row: Dictionary=imperial_native_rows[i]
        var rect: Rect2=row["native_rect"]
        var forge_open: bool=imperial_space.forge_b2.active and imperial_space.forge_b2.roof_open and str(row.get("destination",""))=="forge"
        if forge_open:
            rect=imperial_space.forge_b2.art["open"]["rect"]
        if not rect.has_point(point):
            continue
        var path := field_v9.field_path() if field_v9.active and bool(row.get("field_v9",false)) else str(row["native_path"])
        if forge_open:
            path=str(imperial_space.forge_b2.art["open"]["path"])
        if not imperial_native_pick_masks.has(path):
            var tex := _native_texture(path)
            if tex==null:
                continue
            var image := tex.get_image()
            if image==null or image.is_empty():
                continue
            if image.is_compressed() and image.decompress()!=OK:
                continue
            image.resize(128,128,Image.INTERPOLATE_BILINEAR)
            imperial_native_pick_masks[path]=image
        var mask: Image=imperial_native_pick_masks[path]
        var uv := (point-rect.position)/rect.size
        var pixel := Vector2i((uv*128.0).clamp(Vector2.ZERO,Vector2(127,127)))
        if mask.get_pixelv(pixel).a>=0.20:
            return row.duplicate(true)
    return {}

# Existing paid house routes are the authority. Transform the final connected
# portion of each canonical gate-to-door path onto the flat parcel, and link
# the entry via a perimeter corridor OUTSIDE every legal house-safe rectangle.
# No new build gate, path ownership, expense or simulation distance.
func _refresh_native_annex_road(state: SimulationState) -> void:
    var parts: PackedStringArray=[]
    var houses := SectResidenceSystemV1.all_houses(state)
    for house in houses:
        parts.append(str(house.id)+":"+str(SectResidenceSiteV1.origin_of(house)))
    var signature := "|".join(parts)
    if signature==imperial_annex_signature and imperial_annex_road!=null:
        return
    imperial_annex_signature=signature
    var pad: Rect2=imperial_space.residence_extension_pad
    var ring := pad.grow(1.0)
    var road_y := 152.5
    var seam_x: float=imperial_space.grid_origin.x
    var tiles: Dictionary={}
    var polylines: Array[PackedVector2Array]=[]
    polylines.append(PackedVector2Array([ring.end,Vector2(ring.end.x,road_y),Vector2(seam_x,road_y)]))
    for house in houses:
        var origin := SectResidenceSiteV1.origin_of(house)
        var cells := SectResidenceSiteV1.path_to_door(state,origin,str(house.id))
        var tail := PackedVector2Array()
        var outside := Vector2.INF
        for cell: Vector2i in cells:
            var xy := imperial_space.residence_native_cell(Vector2(cell))
            if pad.has_point(xy):
                tail.append(xy)
            else:
                tail.clear()
                outside=xy
        if tail.is_empty():
            continue
        var start: Vector2=tail[0]
        var entry := start
        if outside.is_finite() and outside.x<pad.position.x:
            entry.x=ring.position.x
        elif outside.is_finite() and outside.x>=pad.end.x:
            entry.x=ring.end.x
        elif outside.is_finite() and outside.y<pad.position.y:
            entry.y=ring.position.y
        else:
            entry.y=ring.end.y
        var link := PackedVector2Array([ring.end])
        if is_equal_approx(entry.y,ring.end.y):
            link.append(entry)
        elif is_equal_approx(entry.x,ring.end.x):
            link.append(entry)
        elif is_equal_approx(entry.x,ring.position.x):
            link.append(Vector2(ring.position.x,ring.end.y))
            link.append(entry)
        else:
            link.append(Vector2(ring.end.x,ring.position.y))
            link.append(entry)
        link.append_array(tail)
        polylines.append(link)
    for path: PackedVector2Array in polylines:
        for i in range(path.size()-1):
            var start: Vector2=path[i]
            var end: Vector2=path[i+1]
            var n := maxi(1,ceili(start.distance_to(end)/.8))
            for j in range(n+1):
                var xy := start.lerp(end,float(j)/float(n))
                var z := imperial_space.residence_display_height(xy)
                if is_finite(z):
                    tiles[Vector2i(roundi(xy.x*2),roundi(xy.y*2))]=imperial_space.project_native(xy,z+.02)
    # On original R1, use ONLY actual sampled clear seam points, not an
    # invented straight shortcut across source geometry.
    var seam_record: Dictionary=imperial_space.native_route_rows.get("annex:south_cross",{})
    if seam_record.get("status")=="EVALUATED_SAMPLED_CLEAR":
        var samples: Array=seam_record["samples_xyz"]
        for i in range(0,samples.size(),8):
            var xyz: Array=samples[i]
            var xy:=Vector2(float(xyz[0]),float(xyz[1]))
            tiles[Vector2i(roundi(xy.x*2),roundi(xy.y*2))]=imperial_space.project_native(xy,float(xyz[2])+.02)
    var vertices:=PackedVector2Array()
    var uv:=PackedVector2Array()
    var indices:=PackedInt32Array()
    for point: Vector2 in tiles.values():
        var i:=vertices.size()
        vertices.append_array(PackedVector2Array([point+Vector2(-25,-13),point+Vector2(25,-13),point+Vector2(25,13),point+Vector2(-25,13)]))
        uv.append_array(PackedVector2Array([Vector2.ZERO,Vector2(1,0),Vector2.ONE,Vector2(0,1)]))
        indices.append_array(PackedInt32Array([i,i+1,i+2,i,i+2,i+3]))
    imperial_annex_road=ArrayMesh.new()
    if not vertices.is_empty():
        var arrays: Array=[]
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX]=vertices
        arrays[Mesh.ARRAY_TEX_UV]=uv
        arrays[Mesh.ARRAY_INDEX]=indices
        imperial_annex_road.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)

func _draw_native_view() -> void:
    if camera==null:
        return
    forge_b2_last_drawn_layer=""
    field_v9_last_drawn_layer=""
    _native_base_epoch+=1
    _native_static_draw_count+=1
    _env_r1_used.clear()
    _env_r1_bytes=0
    _veg_r4_used.clear()
    _veg_r4_failures.clear()
    _art_c1_used.clear()
    _art_c1_missing.clear()
    var actual_half:=_view_size()*.5/camera.zoom.x
    var half := actual_half+Vector2(220,220)
    var view := Rect2(camera.position-half,half*2.0)
    # Select expensive details only for the actual camera plus a small
    # prefetch margin. The wider canonical draw cull stays unchanged.
    _prepare_native_detail(Rect2(camera.position-actual_half,actual_half*2.0).grow(48.0))
    # The approved alpha terrain has a real edge. Use a quiet UI matte for
    # outside-world pixels instead of the engine default gray; no fake land.
    draw_rect(view,Color("233b31"))
    if not draw_imperial_native_ground(view):
        return
    _draw_golden_sect_floor(view)
    if imperial_annex_road!=null and imperial_annex_road.get_surface_count()>0:
        draw_mesh(imperial_annex_road,master_art.material_texture("paving"))
    var visible_art := 0
    var missing_art := 0
    for original_art: Dictionary in imperial_native_draw_rows:
        var forge_open: bool=imperial_space.forge_b2.active and imperial_space.forge_b2.roof_open and str(original_art.get("feature",""))=="forge"
        var art: Dictionary=imperial_space.forge_b2.layer(original_art,camera.zoom.x>=1.8) if forge_open else original_art
        var veg:=_draw_veg_r4(art,view)
        if veg!=0:
            if veg==2:
                visible_art+=1
            elif veg<0:
                missing_art+=1
            continue
        var rect: Rect2=art.get("draw_rect",art["rect"])
        if not rect.intersects(view):
            continue
        var v9:=field_v9.active and bool(art.get("field_v9",false))
        var path := field_v9.field_path() if v9 else str(art["path"])
        var tex := _native_texture(path) if v9 or forge_open else _env_r1_texture(path)
        if tex!=null:
            if art.has("draw_region"):
                var source_region: Rect2=art["draw_region"]
                var rel:=_native_lod_rel(path)
                if _env_r1_used.has(rel):
                    var scale:=float(_env_r1_variants[rel]["scale"])
                    source_region=Rect2(source_region.position*scale,source_region.size*scale)
                draw_texture_rect_region(tex,rect,source_region,Color.WHITE,false,true)
            else:
                draw_texture_rect(tex,rect,false)
            if imperial_space.forge_b2.active and str(original_art.get("feature",""))=="forge":
                forge_b2_last_drawn_layer="open" if forge_open else "closed"
            if v9:
                field_v9_last_drawn_layer="open" if field_v9.roof_open else "closed"
                for plant: Dictionary in field_v9.plants:
                    if (plant["rect"] as Rect2).intersects(view):
                        draw_texture_rect(plant["texture"],plant["rect"],false,plant["tint"])
            visible_art+=1
        else:
            missing_art+=1
    for tile: Dictionary in imperial_space.visible_layer_tiles("bridge_occluders",view):
        var tex := _env_r1_texture(str(tile["path"]))
        if tex!=null:
            draw_texture_rect(tex,tile["rect"],false)
        else:
            missing_art+=1
    _draw_placement_preview()
    _trim_native_base_cache()
    var used := _env_r1_used.keys()
    used.sort()
    var vegetation_low: Array[String]=[]
    var vegetation_hd: Array[String]=[]
    for key in _veg_r4_used:
        if _veg_r4_used[key]=="hd":
            vegetation_hd.append(str(key))
        else:
            vegetation_low.append(str(key))
    vegetation_low.sort()
    vegetation_hd.sort()
    var hall_center:=Vector2.ZERO
    if imperial_space.native_feature_rows.has("main_hall"):
        hall_center=(imperial_space.native_feature_rows["main_hall"]["rect"] as Rect2).get_center()
    var art_base:=_art_c1_used.keys()
    art_base.sort()
    _native_lod_receipt={"art_c1_variants":_art_c1_base.size(),"art_c1_base":art_base,"art_c1_missing":_art_c1_missing.duplicate(),"zoom":camera.zoom.x,"center":[camera.position.x,camera.position.y],
        "hall_center":[hall_center.x,hall_center.y],"paths":used,"decoded_bytes":_env_r1_bytes,
        "veg_groups":_veg_r4_variants.size(),"veg_low":vegetation_low,"veg_hd":vegetation_hd,
        "missing":_veg_r4_failures.duplicate(),"detail_cache_bytes":_detail_loaded_bytes,
        "low_loaded_bytes":_veg_r4_low_loaded_bytes,"annex_loaded_bytes":_veg_r4_annex_loaded_bytes,
        "reserve_bytes":_veg_r4_reserved_bytes,"cache_bytes":_detail_loaded_bytes+_veg_r4_low_loaded_bytes+_veg_r4_annex_loaded_bytes,
        "budget":ENV_R1_BUDGET,"static_cache":native_static_cache_stats()}
    if _env_r1_active or not _veg_r4_variants.is_empty():
        var signature:=JSON.stringify(_native_lod_receipt)
        if signature!=_env_r1_last_receipt:
            _env_r1_last_receipt=signature
            print("MAP01 ENV_R1 DRAW "+signature)
    # Distinguish actual native CanvasItem draw from source-pack registration.
    if not imperial_native_draw_logged and visible_art>0 and missing_art==0:
        imperial_native_draw_logged=true
        print("MAP01 IMPERIAL NATIVE DRAWN visible_art=",visible_art," route_records=",imperial_space.native_route_rows.size())

# Nearest position along the already evaluated polyline. Never replace a
# verified curved route with an unverified straight tween.
static func native_route_coordinate(path: PackedVector2Array,point: Vector2) -> float:
    var best := INF
    var at := -1.0
    for i in range(path.size()-1):
        var a: Vector2=path[i]
        var b: Vector2=path[i+1]
        var delta:=b-a
        var t:=clampf((point-a).dot(delta)/maxf(delta.length_squared(),.000001),0.0,1.0)
        var d:=point.distance_squared_to(a+delta*t)
        if d<best:
            best=d
            at=float(i)+t
    return at if best<=16.0 else -1.0
