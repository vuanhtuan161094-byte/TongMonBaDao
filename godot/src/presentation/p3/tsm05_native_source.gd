extends Node2D
## TSM05 source consumer for native 2.5D rendering. Review-only until the
## canonical spatial binding is complete. Never fall back to MAP01 art.
const SPACE = preload("res://src/presentation/p3/map01_imperial_space.gd")
const ENV = preload("res://src/presentation/uiux/imperial_ui02_environment.gd")
const ATMOSPHERE = preload("res://src/presentation/uiux/shaders/tsm05_atmosphere.gdshader")
const EXTERIOR = preload("res://src/presentation/uiux/shaders/tsm06_exterior.gdshader")
const SOURCE_ROOT := "res://art/map01/tsm05_native"
const SOURCE_SHA := "4fdf90f717686f1dc69b181955f12c4b4f622ed1740be68c1f21f8aab345a334"
const RIVER_SHA := "172354aa6ed6b689fec6f46a45fc5f5e625fb71cc28613135940925a016a34fb"
const FINAL_SHA := "3495e5c6b39578d3e83ddf09054a459ce4c26457e1bcafc55b40d6ef5729dfe2"
var _final_review := false
var _jx2_review := false
const JX2_MAP102_MANIFEST_SHA := "774ca7c38209ea6741bfc9916ec60787d2dde9c5cc564b7f41d0ef8a66c2bb75"
var _min_zoom := 0.085
var _atlas_rect := Rect2()
var _active_source_sha := SOURCE_SHA
var _river_review := false
var _review_pick: Dictionary={}
var _review_center := Vector2.ZERO
var _review_zoom := 0.085
var _review_drag := false
var space = SPACE.new()
var manifest: Dictionary = {}
var _source_root := SOURCE_ROOT
var _ground: Array[Dictionary] = []
var _features: Array[Dictionary] = []
var _cache: Dictionary = {}
var _origin := Vector2.ZERO
var _factor := 1.0
var _camera: Camera2D
var environment: Node2D
var _extent := Vector2(1280,720)
var _view := Rect2()
var _acc := 0.0
var _missing := 0
var _optical_material: ShaderMaterial
var _optical_receipt: Dictionary={}
var _exterior_material: ShaderMaterial
var _exterior_sprite: Sprite2D
var _exterior_rect := Rect2()
var _exterior_receipt: Dictionary={}
var source_ready := false
var source_error := "not_configured"

func _reject_source(reason: String) -> bool:
    source_error=reason
    print("TSM05_SOURCE_REJECT ",reason)
    return false
# Exterior visual routes only. Never used as canonical AStar or Save authority.
const APPROACH_PATH := "res://data/tsm05_public_approach_routes.json"
var _exterior_routes: Dictionary = {}
var _exterior_route_status := "HOLD_NOT_LOADED"
const GEOMETRY_SHA := "d43d757419e2f701f276467493243dcd72a301743ef5a4248acc457c10bb268a"
var _fixtures: Dictionary = {}
var _pick_masks: Dictionary = {}
var _binding_holds: Array = []

func _vec(raw: Array) -> Vector2:
    return Vector2(float(raw[0]),float(raw[1]))

func _rect(raw: Array) -> Rect2:
    return Rect2(Vector2(float(raw[0]),float(raw[1])),Vector2(float(raw[2]),float(raw[3])))

func _verify(row: Dictionary) -> bool:
    var name := str(row.get("file",""))
    if name.is_empty() or name!=name.get_file():
        return false
    var path := _source_root.path_join(name)
    if FileAccess.file_exists(path):
        return FileAccess.get_sha256(path)==str(row.get("sha256",""))
    return ResourceLoader.exists(path,"Texture2D")

func _entry(row: Dictionary) -> Dictionary:
    var r := row.duplicate(true)
    var rect := _rect(row["rect"])
    r["world_rect"]=Rect2((rect.position-_origin)*_factor,rect.size*_factor)
    return r

func configure(host: Control, source_root: String=SOURCE_ROOT, river_review: bool=false, final_review: bool=false) -> bool:
    source_ready=false
    source_error="configuring"
    _ground.clear()
    _features.clear()
    _cache.clear()
    _source_root=source_root
    _jx2_review=false
    _river_review=river_review
    _final_review=river_review and final_review
    _active_source_sha=FINAL_SHA if _final_review else (RIVER_SHA if river_review else SOURCE_SHA)
    var path := source_root.path_join("manifest.json")
    if not FileAccess.file_exists(path):
        return _reject_source("manifest_missing: "+path)
    var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
    if not parsed is Dictionary:
        return _reject_source("manifest_json_invalid")
    manifest=parsed
    if manifest.get("schema")!="tmb.map01.tsm05.native_candidate.v1" or manifest.get("source_sha256")!=_active_source_sha or manifest.get("activation")!="HOLD_CANONICAL_SPATIAL_BINDING" or manifest.get("status")!="EXPORTED_CANDIDATE_NOT_GAMEPLAY_ACTIVE":
        return _reject_source("manifest_schema_or_source_identity")
    if _river_review and manifest.get("review_scope")!=("G1_FINAL_BEAUTY_PRESENTATION_ONLY" if _final_review else "G1_RIVER_PRESENTATION_ONLY"):
        return _reject_source("river_scope_missing")
    var compounds: Array=manifest.get("compounds",[])
    var ground: Array=manifest.get("ground",[])
    var source_extent: Array=manifest.get("extent",[])
    # JSON numbers decode as floats; compare dimensions numerically, not Array identity.
    if compounds.size()!=13 or ground.is_empty() or source_extent.size()!=2 or float(source_extent[0])!=360.0 or float(source_extent[1])!=340.0:
        return _reject_source("inventory_or_extent: "+str([compounds.size(),ground.size(),source_extent]))
    var field: Dictionary=manifest["heightfield"]
    if not _verify(field):
        return _reject_source("heightfield_digest_or_file: "+str(field.get("file","")))
    var axes: Array=manifest["axes_px"]
    var shape: Array=field["shape"]
    _origin=_vec(manifest["origin_px"])
    _factor=float(manifest["pixel_to_world"])
    _atlas_rect=Rect2(-_origin*_factor,_vec(manifest["size"])*_factor)
    _min_zoom=maxf(host.size.x/_atlas_rect.size.x,host.size.y/_atlas_rect.size.y) if _final_review else 0.085
    if _final_review and manifest.get("render_mode")!="EXACT_BEAUTY_ATLAS_WITH_REGISTERED_PICK_MASKS":
        return _reject_source("final_beauty_atlas_missing")
    if not space.configure_grid(_vec(field["origin"]),Vector2i(int(shape[0]),int(shape[1])),float(field["step"]),FileAccess.get_file_as_bytes(source_root.path_join(str(field["file"]))).to_float32_array(),_vec(axes[0])*_factor,_vec(axes[1])*_factor,_vec(axes[2])*_factor):
        return _reject_source("heightfield_projection: "+str(space.status))
    var seen: Dictionary={}
    for row: Dictionary in ground:
        if not _verify(row):
            return _reject_source("ground_digest_or_file: "+str(row.get("file","")))
        _ground.append(_entry(row))
    for row: Dictionary in compounds:
        var key := str(row["key"])
        if seen.has(key) or not _verify(row):
            return _reject_source("compound_duplicate_or_digest: "+key)
        seen[key]=true
        var e := _entry(row)
        _features.append(e)
        var xyz: Array=row["xyz"]
        space.native_feature_rows[key]={"rect":e["world_rect"],"world":space.project_native(_vec(xyz),float(xyz[2]))}
    _features.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return float(a["depth"])<float(b["depth"]))
    space.roads=manifest.get("roads",[])
    space.water=manifest.get("water",[])
    space.bridges=manifest.get("bridges",[])
    for row: Dictionary in manifest.get("lanterns",[]):
        var xyz: Array=row["xyz"]
        space.imperial_fx_lanterns.append({"id":row["id"],"center":space.project_native(_vec(xyz),float(xyz[2]))})
    for row: Dictionary in manifest.get("blossoms",[]):
        var xyz: Array=row["xyz"]
        var center: Vector2=space.project_native(_vec(xyz),float(xyz[2]))
        var extent:=Vector2(float(row["radius"])*65.0,maxf(36.0,float(row["height"])*28.0))
        space.imperial_fx_blossoms.append({"id":row["id"],"rect":Rect2(center-extent*0.5,extent)})
    space.ready=true
    _load_exterior_routes()
    if not _load_measured_fixtures():
        return _reject_source("measured_fixture_index_missing_or_invalid")
    _extent=host.size
    _camera=Camera2D.new()
    _camera.enabled=false
    add_child(_camera)
    environment=ENV.new()
    environment.name="TSM05LivingWorld"
    host.add_child(environment)
    environment.call("configure",space)
    if _final_review:
        environment.hide() # locked daylight already baked; no overlay modifies beauty
    if FileAccess.file_exists(_source_root.path_join("atmosphere_manifest.json")) and not _load_atmosphere():
        return _reject_source("premium_atmosphere_source_invalid")
    if FileAccess.file_exists(_source_root.path_join("tsm06_exterior.json")) and not _load_exterior():
        return _reject_source("tsm06_exterior_invalid")
    source_ready=true
    source_error=""
    print("TSM05_SOURCE_READY ",_features.size()," compounds; ",_ground.size()," tiles")
    set_view(_atlas_rect.get_center() if _final_review else space.project_native(Vector2.ZERO,0.0),_min_zoom)
    return true

# Explicit private local research path. Reuses native draw/camera/input, not
# the TSM05 geometry or fixture authority. No packaged assets or Web activation.
func configure_jx2_review(host: Control, source_root: String) -> bool:
    source_ready=false
    if OS.has_feature("web") or not source_root.is_absolute_path() or source_root!=OS.get_environment("TMB_JX2_MAP_REVIEW_ROOT"):
        return _reject_source("jx2_local_review_only")
    _jx2_review=true
    _river_review=false
    _final_review=false
    _ground.clear()
    _features.clear()
    _cache.clear()
    _pick_masks.clear()
    _source_root=source_root
    var path:=source_root.path_join("manifest.json")
    if not FileAccess.file_exists(path) or FileAccess.get_sha256(path)!=JX2_MAP102_MANIFEST_SHA:
        return _reject_source("jx2_manifest_pin")
    var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
    if not parsed is Dictionary:
        return _reject_source("jx2_manifest_format")
    manifest=parsed
    if manifest.get("schema")!="tmb.jx2.map102.source_review.v1" or manifest.get("activation")!="HOLD_RESEARCH_ONLY" or not bool(manifest.get("review_only",false)):
        return _reject_source("jx2_review_scope")
    if int(manifest.get("map_id",0))!=102 or manifest.get("source_sha256")!="50fc43168410cd82695379ddb5d2466116939a07bd5349b98697acca574b2087":
        return _reject_source("jx2_source_identity")
    var tiles: Array=manifest.get("ground",[])
    var overlays: Array=manifest.get("overlays",[])
    var objects: Array=manifest.get("compounds",[])
    if tiles.size()!=1280 or overlays.size()!=111 or objects.size()!=174:
        return _reject_source("jx2_source_inventory")
    _origin=Vector2.ZERO
    _factor=1.0
    var verified: Dictionary={}
    var keys: Dictionary={}
    for rows: Array in [tiles,overlays,objects]:
        for row: Dictionary in rows:
            var name:=str(row.get("file",""))
            var key:=str(row.get("key",""))
            if name.is_empty() or name!=name.get_file() or key.is_empty() or keys.has(key):
                return _reject_source("jx2_source_record")
            keys[key]=true
            var digest:=str(row.get("sha256",""))
            if not verified.has(name):
                if not _verify(row):
                    return _reject_source("jx2_frame_digest: "+name)
                verified[name]=digest
            elif verified[name]!=digest:
                return _reject_source("jx2_frame_identity_conflict")
            var entry:=_entry(row)
            if rows==tiles:
                _ground.append(entry)
            else:
                _features.append(entry)
    if verified.size()!=295:
        return _reject_source("jx2_frame_inventory")
    # One-region guard around visible window; no claim of complete boundary
    # occlusion for objects from outside the selected twenty regions.
    _extent=host.size
    _atlas_rect=Rect2(512.0,512.0,1536.0,1024.0)
    _min_zoom=maxf(_extent.x/_atlas_rect.size.x,_extent.y/_atlas_rect.size.y)
    _active_source_sha=manifest["source_sha256"]
    _camera=Camera2D.new()
    _camera.enabled=false
    add_child(_camera)
    environment=Node2D.new()
    environment.name="JX2ReviewTransformOnly"
    host.add_child(environment)
    environment.hide()
    source_ready=true
    source_error=""
    set_view(Vector2(1280,1024),1.0)
    print("JX2_MAP102_SOURCE_READY ",_ground.size()," tiles; ",_features.size()," overlays/objects; ",verified.size()," frames")
    return true

# Project the actual road-rectangle graph onto the exported heightfield.
# Do not substitute this for collision-checked doors, stairs or work slots.
func _load_exterior_routes() -> void:
    _exterior_routes.clear()
    _exterior_route_status="HOLD_SOURCE_OR_HEIGHTFIELD"
    if not FileAccess.file_exists(APPROACH_PATH):
        return
    var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(APPROACH_PATH))
    if not parsed is Dictionary:
        return
    var doc: Dictionary=parsed
    if doc.get("schema")!="tmb.tsm05.public_approach_candidate.v1":
        return
    var final_revalidation := _final_review and _active_source_sha==FINAL_SHA
    if final_revalidation:
        # Original paths are evidence, not G1 route authority. Only reuse the
        # exact original path table against the exact locked G1 geometry.
        if doc.get("source_sha256")!=SOURCE_SHA or FileAccess.get_sha256(APPROACH_PATH)!="4a104ecc0cd38501a4b60a6965a14154676601fccb6ee8846092a6fd800844f4" or FileAccess.get_sha256(_source_root.path_join("manifest.json"))!="5e1c77cf4c47c639c4d4c0c6930532acccb1a9a8aa243a77067115515997e83e":
            return
    elif doc.get("source_sha256")!=_active_source_sha:
        return
    var routes: Dictionary=doc.get("routes",{})
    if routes.size()!=13:
        return
    var staged: Dictionary={}
    for feature: Dictionary in manifest["compounds"]:
        var key := str(feature["key"])
        var rec: Dictionary=routes.get(key,{})
        var xy: Array=rec.get("xy",[])
        if xy.size()<2:
            return
        if not _vec(xy.back()).is_equal_approx(_vec(feature["south_boundary"])):
            return
        var projected := PackedVector2Array()
        for i in range(xy.size()-1):
            var a := _vec(xy[i])
            var b := _vec(xy[i+1])
            if final_revalidation and not _g1_exterior_segment_valid(a,b):
                return
            var count := maxi(1,ceili(a.distance_to(b)))
            for j in range(count+1):
                var at := a.lerp(b,float(j)/float(count))
                var on_road := false
                for road: Dictionary in space.roads:
                    if _rect(road["rect"]).grow(0.001).has_point(at):
                        on_road=true
                        break
                var z: float=space.height_at(at)
                if not on_road or not is_finite(z):
                    return
                var point: Vector2=space.project_native(at,z)
                if projected.is_empty() or not projected[-1].is_equal_approx(point):
                    projected.append(point)
        staged[key]=projected
    if staged.size()==13:
        _exterior_routes=staged
        _exterior_route_status="G1_REVALIDATED_EXTERIOR_ONLY_PHYSICAL_BINDING_HOLD" if final_revalidation else "PROJECTED_EXTERIOR_ONLY_PHYSICAL_BINDING_HOLD"

# Exact continuous coverage of each axis-aligned road rectangle union.
# Reject water intersections; G1 has no verified bridge traversal.
func _g1_exterior_segment_valid(a: Vector2,b: Vector2) -> bool:
    var delta := b-a
    var spans: Array[Vector2]=[]
    for road: Dictionary in space.roads:
        var rect := _rect(road["rect"])
        var lo := 0.0
        var hi := 1.0
        for axis in range(2):
            if absf(delta[axis])<0.000001:
                if a[axis]<rect.position[axis]-0.000001 or a[axis]>rect.end[axis]+0.000001:
                    hi=-1.0
                    break
            else:
                var t0 := (rect.position[axis]-a[axis])/delta[axis]
                var t1 := (rect.end[axis]-a[axis])/delta[axis]
                lo=maxf(lo,minf(t0,t1))
                hi=minf(hi,maxf(t0,t1))
        if hi>=lo:
            spans.append(Vector2(lo,hi))
    spans.sort_custom(func(x: Vector2,y: Vector2) -> bool: return x.x<y.x)
    var covered := 0.0
    for span: Vector2 in spans:
        if span.x>covered+0.000001:
            return false
        covered=maxf(covered,span.y)
    if covered<1.0-0.000001:
        return false
    for water: Dictionary in space.water:
        var polygon := PackedVector2Array()
        for xy: Array in water["polygon"]:
            polygon.append(_vec(xy))
        if Geometry2D.is_point_in_polygon(a,polygon) or Geometry2D.is_point_in_polygon(b,polygon):
            return false
        for i in range(polygon.size()):
            if Geometry2D.segment_intersects_segment(a,b,polygon[i],polygon[(i+1)%polygon.size()])!=null:
                return false
    return true

# Read-only identity candidates. A unique facility record is not proof of
# spatial placement, and virtual destinations have no paid BuildingState.
func canonical_feature_identity_candidates(state: SimulationState) -> Dictionary:
    if not source_ready or not _final_review or state==null:
        return {}
    var type_by_feature := {"main_hall":BuildingSystem.TYPE_MAIN_HALL,"residence":BuildingSystem.TYPE_RESIDENCE,"mine":BuildingSystem.TYPE_MINE,"linh_forest":BuildingSystem.TYPE_LINH_FOREST,"alchemy_hall":BuildingSystem.TYPE_ALCHEMY_HALL,"forge":BuildingSystem.TYPE_R24_FORGE,"spirit_field":BuildingSystem.TYPE_SPIRIT_FIELD,"guidance":BuildingSystem.TYPE_GUIDANCE_PLATFORM,"ren_than_duong":BuildingSystem.TYPE_BODY_TRAINING}
    var result: Dictionary={}
    for feature: Dictionary in manifest["compounds"]:
        var key := str(feature["key"])
        var ids: Array[String]=[]
        if type_by_feature.has(key):
            for item: BuildingState in state.buildings.values():
                if item.building_type==type_by_feature[key]:
                    ids.append(str(item.id))
        ids.sort()
        var kind := "NO_BUILDING_STATE_TYPE" if not type_by_feature.has(key) else ("UNIQUE_TYPE_CANDIDATE" if ids.size()==1 else ("MULTIPLE_INSTANCE_HOLD" if ids.size()>1 else "NO_EXISTING_INSTANCE"))
        result[key]={"building_ids":ids,"status":kind,"spatial_binding_approved":false}
    return result

# Source-qualified contact paths are not canonical navmesh or paid slots.
# Never use them to advance the actor, allocate work or mutate the Save.
func g1_contact_path_candidates(key: String) -> Array[Dictionary]:
    var result: Array[Dictionary]=[]
    if not source_ready or not _final_review or _active_source_sha!=FINAL_SHA:
        return result
    var path:=_source_root.path_join("g1_spatial_candidates.json")
    if FileAccess.get_sha256(path)!="cc549928974ce63d6dddb7fe1e84c2492ce538d9175d51dba6c127ca74276e55":
        return result
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
    if not raw is Dictionary or raw.get("schema")!="tmb.g1.contact.candidates.v1" or raw.get("source_sha256")!=FINAL_SHA or raw.get("geometry_sha256")!=GEOMETRY_SHA or raw.get("manifest_sha256")!=FileAccess.get_sha256(_source_root.path_join("manifest.json")):
        return result
    var row: Dictionary=raw.get("sites",{}).get(key,{})
    if row.is_empty():
        return result
    for feature: Dictionary in manifest["compounds"]:
        if feature["key"]!=key:
            continue
        if row.get("source_site_sha256")!=feature["source_sha256"]:
            return []
        for rec: Dictionary in row.get("paths",[]):
            if rec.get("canonical_approved",true) or rec.get("original_status")!="AABB_CLEAR_CANDIDATE" or int(rec.get("blocked_samples",-1))!=0 or float(rec.get("max_step",1.0))>0.26:
                return []
            var xyz: Array=rec.get("route_xyz",[])
            if xyz.size()<2 or not _vec(xyz[0]).is_equal_approx(_vec(feature["south_boundary"])):
                return []
            var projected:=PackedVector2Array()
            for sample: Array in xyz:
                if sample.size()!=3 or not _vec(sample).is_finite() or not is_finite(float(sample[2])):
                    return []
                projected.append(space.project_native(_vec(sample),float(sample[2])))
            result.append({"source_object":str(rec["id"]),"path":projected,"xyz":xyz.duplicate(true),"status":"AABB_REVALIDATED_PHYSICAL_BINDING_HOLD","canonical_approved":false})
        return result
    return result

# Match an actual timed forestry job to its one existing facility. The
# transaction identifies a worker, not a particular tree, door or house.
func g1_forestry_job_candidate(state: SimulationState,worker_id: StringName) -> Dictionary:
    if state==null or not state.disciples.has(worker_id):
        return {}
    var actor: DiscipleState=state.disciples[worker_id]
    var ids: Array=canonical_feature_identity_candidates(state).get("linh_forest",{}).get("building_ids",[])
    if ids.size()!=1 or actor.worksite_building_id!=StringName(ids[0]):
        return {}
    var site: BuildingState=state.buildings.get(StringName(ids[0]))
    if site==null:
        return {}
    for job: Dictionary in BuildingSystem.new().resource_timer_jobs(site):
        if str(job.get("worker_id",""))==str(worker_id) and job.get("profession_id","")=="forestry":
            var paths:=g1_contact_path_candidates("linh_forest")
            if paths.is_empty():
                return {}
            return {"building_id":str(site.id),"worker_id":str(worker_id),"job_id":str(job["job_id"]),"path_candidates":paths,"selected_fixture":"","canonical_approved":false}
    return {}

func exterior_approach_candidate(key: String) -> PackedVector2Array:
    var path: PackedVector2Array=_exterior_routes.get(key,PackedVector2Array())
    return path.duplicate()

# Native fixture queries are a read-only bridge for existing gameplay
# consumers. A fixture center is NOT a door/contact point or paid slot.
func _load_measured_fixtures() -> bool:
    _fixtures.clear()
    var path := _source_root.path_join("measured_fixture_index.json")
    if not FileAccess.file_exists(path):
        return false
    var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
    if not parsed is Dictionary:
        return false
    var doc: Dictionary=parsed
    if doc.get("schema")!="tmb.tsm05.measured_fixture_index.v1" or doc.get("source_sha256")!=_active_source_sha or doc.get("geometry_sha256")!=GEOMETRY_SHA:
        return false
    var sites: Dictionary=doc.get("sites",{})
    if sites.size()!=13:
        return false
    var count := 0
    for feature: Dictionary in manifest["compounds"]:
        var key := str(feature["key"])
        var site: Dictionary=sites.get(key,{})
        if site.get("lock_sha256")!=feature["source_sha256"]:
            return false
        var items: Array[Dictionary]=[]
        for raw: Dictionary in site.get("fixtures",[]):
            var xyz: Array=raw.get("center_xyz",[])
            if xyz.size()!=3:
                return false
            var projected: Vector2=space.project_native(_vec(xyz),float(xyz[2]))
            if not projected.is_finite():
                return false
            var item := raw.duplicate(true)
            item["world"]=projected
            items.append(item)
        _fixtures[key]=items
        count+=items.size()
    if count!=231:
        return false
    _binding_holds=doc.get("holds",[])
    return true

func measured_fixtures(key: String, role: String="") -> Array[Dictionary]:
    var items: Array[Dictionary]=[]
    for row: Dictionary in _fixtures.get(key,[]):
        if role.is_empty() or role in row["roles"]:
            items.append(row.duplicate(true))
    return items

# Reuse actual raster alpha for compound hit testing, never rectangle-only
# picking across transparent sky. This returns source feature identity only;
# canonical building IDs and paid ownership remain with the existing ledger.
func source_feature_at_world(point: Vector2) -> Dictionary:
    for i in range(_features.size()-1,-1,-1):
        var row: Dictionary=_features[i]
        var rect: Rect2=row["world_rect"]
        if not rect.has_point(point):
            continue
        var key := str(row["key"])
        if not _pick_masks.has(key):
            var tex := _texture(row)
            if tex==null:
                continue
            var image := tex.get_image()
            if image==null or image.is_empty():
                continue
            if image.is_compressed() and image.decompress()!=OK:
                continue
            _pick_masks[key]=image
        var mask: Image=_pick_masks[key]
        var uv := (point-rect.position)/rect.size
        var pixel := Vector2i((uv*Vector2(mask.get_size())).clamp(Vector2.ZERO,Vector2(mask.get_size()-Vector2i.ONE)))
        if mask.get_pixelv(pixel).a>=0.2:
            return {"key":key,"source_sha256":row["source_sha256"],"world_rect":rect}
    return {}

func _load_atmosphere() -> bool:
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(_source_root.path_join("atmosphere_manifest.json")))
    if not raw is Dictionary:
        return false
    var doc: Dictionary=raw
    if doc.get("schema")!="tmb.tsm05.atmosphere.v1" or doc.get("source_sha256")!=_active_source_sha or doc.get("geometry_sha256")!=GEOMETRY_SHA:
        return false
    if FileAccess.get_sha256(_source_root.path_join("manifest.json"))!=doc.get("native_manifest_sha256"):
        return false
    if doc.get("corrected_compounds",[]).size()!=5:
        return false
    var files: Dictionary=doc.get("files",{})
    var textures: Dictionary={}
    for name: String in ["atmosphere_fields.png","atmosphere_reflection.png","atmosphere_noise.png","atmosphere_road.png","atmosphere_snow.png"]:
        var row := {"file":name,"sha256":files.get(name,"")}
        if not _verify(row):
            return false
        var tex:=_texture(row)
        if tex==null:
            return false
        textures[name]=tex
    var span:=_vec(manifest["size"])*_factor
    var origin: Vector2=-_origin*_factor
    _optical_material=ShaderMaterial.new()
    _optical_material.shader=ATMOSPHERE
    _optical_material.set_shader_parameter("fields",textures["atmosphere_fields.png"])
    _optical_material.set_shader_parameter("road_mask",textures["atmosphere_road.png"])
    _optical_material.set_shader_parameter("snow_mask",textures["atmosphere_snow.png"])
    _optical_material.set_shader_parameter("optical_noise",textures["atmosphere_noise.png"])
    _optical_material.set_shader_parameter("atlas_origin",origin)
    _optical_material.set_shader_parameter("atlas_span",span)
    _optical_material.set_shader_parameter("field_texel",Vector2.ONE/_vec(doc["size"]))
    material=_optical_material
    environment.call("enable_premium_atmosphere",textures["atmosphere_reflection.png"],textures["atmosphere_noise.png"],origin,span)
    _optical_receipt=doc
    return true

func _load_exterior() -> bool:
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(_source_root.path_join("tsm06_exterior.json")))
    if not raw is Dictionary or _optical_material==null:
        return false
    var doc: Dictionary=raw
    if doc.get("schema")!="tmb.tsm06.exterior.v1" or doc.get("source_sha256")!=_active_source_sha or bool(doc.get("full_map_rerender",true)):
        return false
    if FileAccess.get_sha256(_source_root.path_join("manifest.json"))!=doc.get("native_manifest_sha256") or not _verify(doc):
        return false
    var tex:=_texture(doc)
    if tex==null or Vector2(tex.get_size())!=_vec(doc["size"]):
        return false
    var row:=_entry(doc)
    _exterior_rect=row["world_rect"]
    if _exterior_rect.size.x<=0.0 or _exterior_rect.size.y<=0.0:
        return false
    _exterior_material=ShaderMaterial.new()
    _exterior_material.shader=EXTERIOR
    _exterior_material.set_shader_parameter("optical_noise",_optical_material.get_shader_parameter("optical_noise"))
    _exterior_material.set_shader_parameter("atlas_origin",-_origin*_factor)
    _exterior_material.set_shader_parameter("atlas_span",_vec(manifest["size"])*_factor)
    _exterior_material.set_shader_parameter("exterior_origin",_exterior_rect.position)
    _exterior_material.set_shader_parameter("exterior_span",_exterior_rect.size)
    _exterior_sprite=Sprite2D.new()
    _exterior_sprite.name="TSM06SourceExterior"
    _exterior_sprite.texture=tex
    _exterior_sprite.centered=false
    _exterior_sprite.position=_exterior_rect.position
    _exterior_sprite.scale=_exterior_rect.size/Vector2(tex.get_size())
    _exterior_sprite.show_behind_parent=true
    _exterior_sprite.material=_exterior_material
    add_child(_exterior_sprite)
    _exterior_receipt=doc
    _optical_material.set_shader_parameter("depth_enabled",1.0)
    return true

func _sync_atmosphere() -> void:
    if _optical_material==null:
        return
    var proof: Dictionary=environment.call("living_world_receipt")
    var weather: Dictionary=proof.get("weather",{})
    _optical_material.set_shader_parameter("effect_on",1.0 if bool(proof.get("effects_enabled",false)) else 0.0)
    for key: String in ["daylight","warmth","overcast","mist","rain","wind","sun_side"]:
        _optical_material.set_shader_parameter(key,float(weather.get(key,1.0 if key=="daylight" else 0.0)))
    _optical_material.set_shader_parameter("wetness",float(proof.get("wetness",0.0)))
    _optical_material.set_shader_parameter("snow_cover",float(proof.get("snow_cover",0.0)))
    _optical_material.set_shader_parameter("lightning",float(proof.get("lightning",0.0)))
    _optical_material.set_shader_parameter("lightning_side",float(proof.get("lightning_side",0.5)))
    _optical_material.set_shader_parameter("motion",0.0 if bool(proof.get("reduced_motion",false)) else 1.0)
    if _exterior_material!=null:
        for key: String in ["daylight","warmth","overcast","mist","rain","wind","sun_side","motion","effect_on","snow_cover","lightning","lightning_side"]:
            _exterior_material.set_shader_parameter(key,_optical_material.get_shader_parameter(key))
        _exterior_material.set_shader_parameter("camera_center",_camera.position)
        _optical_material.set_shader_parameter("camera_center",_camera.position)

func set_view(center: Vector2, zoom: float) -> void:
    if not source_ready:
        return
    if _final_review or _jx2_review:
        zoom=maxf(zoom,_min_zoom)
        var bound_margin:=_extent*0.5/zoom
        center=center.clamp(_atlas_rect.position+bound_margin,_atlas_rect.end-bound_margin)
    if _exterior_sprite!=null:
        zoom=maxf(zoom,maxf(_extent.x/_exterior_rect.size.x,_extent.y/_exterior_rect.size.y)*1.01)
        var margin:=_extent*0.5/zoom
        center=center.clamp(_exterior_rect.position+margin,_exterior_rect.end-margin)
    _review_center=center
    _review_zoom=zoom
    _camera.position=center
    _camera.zoom=Vector2.ONE*zoom
    var half:=_extent*0.5/zoom
    _view=Rect2(center-half,half*2.0)
    transform=Transform2D(0.0,Vector2.ONE*zoom,0.0,_extent*0.5-center*zoom)
    environment.transform=transform
    queue_redraw()

# Input is scoped to the explicitly selected isolated River source fixture.
# It never invokes the canonical construction, work or Save controllers.
func _input(event: InputEvent) -> void:
    if (not _river_review and not _jx2_review) or not source_ready:
        return
    if event is InputEventMouseButton:
        var mouse := event as InputEventMouseButton
        if mouse.button_index==MOUSE_BUTTON_MIDDLE:
            _review_drag=mouse.pressed
        elif mouse.pressed and mouse.button_index==MOUSE_BUTTON_LEFT:
            _review_pick=source_feature_at_world(to_local(mouse.position))
        elif mouse.pressed and mouse.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
            var multiplier := 1.15 if mouse.button_index==MOUSE_BUTTON_WHEEL_UP else 1.0/1.15
            set_view(_review_center,clampf(_review_zoom*multiplier,_min_zoom,1.6 if _jx2_review else 0.36))
    elif event is InputEventMouseMotion and _review_drag:
        var motion := event as InputEventMouseMotion
        set_view(_review_center-motion.relative/_review_zoom,_review_zoom)

func river_review_input_receipt() -> Dictionary:
    return {"picked":_review_pick,"center":_review_center,"zoom":_review_zoom,"review_only":_river_review or _jx2_review}

func focus_feature(key: String, zoom: float=0.32) -> bool:
    if not space.native_feature_rows.has(key):
        return false
    var row: Dictionary=space.native_feature_rows[key]
    var rect: Rect2=row["rect"]
    set_view(rect.get_center(),zoom)
    return true

func _texture(row: Dictionary) -> Texture2D:
    var name:=str(row["file"])
    if not _cache.has(name):
        var path := _source_root.path_join(name)
        var texture: Texture2D
        if ResourceLoader.exists(path,"Texture2D"):
            texture=load(path) as Texture2D
        elif FileAccess.file_exists(path):
            var image:=Image.load_from_file(path)
            if image!=null and not image.is_empty():
                texture=ImageTexture.create_from_image(image)
        if texture==null:
            _missing+=1
            return null
        _cache[name]=texture
    return _cache[name] as Texture2D

func _draw() -> void:
    if not source_ready:
        return
    var visible_files: Dictionary={}
    _missing=0
    if _exterior_sprite==null:
        draw_rect(_view,Color("233b31"))
    var draw_rows: Array=[_ground] if _final_review else [_ground,_features]
    for rows: Array in draw_rows:
        for row: Dictionary in rows:
            var rect: Rect2=row["world_rect"]
            if not rect.intersects(_view):
                continue
            var texture:=_texture(row)
            if texture==null:
                continue
            visible_files[str(row["file"])]=true
            draw_texture_rect(texture,rect,false)
    for key: String in _cache.keys():
        if not visible_files.has(key):
            _cache.erase(key)

func _process(delta: float) -> void:
    if not source_ready or not is_visible_in_tree() or _final_review or _jx2_review:
        return
    _acc+=delta
    if _acc>=0.125:
        environment.call("sync",_camera,_extent,_acc,true)
        _sync_atmosphere()
        _acc=0.0

func visual_receipt() -> Dictionary:
    if _jx2_review:
        return {"mode":"JX2_MAP102_PRIVATE_REVIEW","source_sha":_active_source_sha,"source_error":source_error,
                "ground_tiles":_ground.size(),"overlays_and_objects":_features.size(),"missing_visible":_missing,
                "canonical_gameplay_active":false,"activation":"HOLD_RESEARCH_ONLY","hold":manifest.get("hold",[]),
                "depth_candidate_only":true}
    var count := 0
    for rows: Array in _fixtures.values():
        count+=rows.size()
    return {"natural_world_depth":_exterior_receipt,"premium_atmosphere":_optical_receipt,"measured_fixture_count":count,"measured_housing_candidates":measured_fixtures("residence","housing_fixture").size(),
        "binding_holds":_binding_holds,"source_sha":_active_source_sha,"source_error":source_error,"compounds":_features.size(),"ground_tiles":_ground.size(),"missing_visible":_missing,
        "weather":environment.call("living_world_receipt"),"canonical_gameplay_active":false,"activation":manifest["activation"],
        "exterior_approach_count":_exterior_routes.size(),"exterior_route_status":_exterior_route_status,
        "hold":manifest["hold"]}
