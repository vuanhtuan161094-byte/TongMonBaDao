extends SectIsometricWorldV1
## R05/R06 landscape-only assembly from the owner's exact Batch02/03 asset library.
## Only the explicit six-map review instantiates this subclass. No route, collision,
## population, reward, Save or R4+ permission is changed.
var six_pack: Dictionary={}
var six_realm:=0
var six_manifest_path:=""
var six_layout_checked:=0
var six_layout_rejected:=0
var six_loaded:=false

func configure_pve_landscape(art_review_realm: int = 1) -> void:
    super.configure_pve_landscape(art_review_realm)
    if not art_review_realm in [5,6]:
        return
    six_manifest_path=PVE_ATLAS_ROOT+"R%02d_six_map.json"%art_review_realm
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(six_manifest_path))
    if not raw is Dictionary:
        push_error("SIX MAP missing verified source pack")
        return
    var pack: Dictionary=raw
    if str(pack.get("schema",""))!="tmb.pve.six_map_batch.v1" or int(pack.get("realm",0))!=art_review_realm or (pack.get("entries",{}) as Dictionary).size()!=56 or (pack.get("pages",{}) as Dictionary).size()!=3:
        push_error("SIX MAP invalid source pack registry")
        return
    six_pack=pack
    six_realm=art_review_realm
    pve_realm_art_profile["ground"]="SIX_R%02d_BAKED"%six_realm
    pve_realm_art_profile["fringe"]=pve_realm_art_profile["ground"]
    pve_realm_art_profile["natural_baked_ground"]=true
    pve_realm_art_profile["natural_ground"]=six_pack["natural_ground"]
    pve_realm_art_profile["golden_art"]=true
    pve_realm_art_profile["status"]="six_map_source_candidate_native_pending"

func _pve_uses_natural_ground() -> bool:
    return six_realm in [5,6] or super._pve_uses_natural_ground()

func _prepare_pve_open_field_ground_art() -> void:
    super._prepare_pve_open_field_ground_art()
    if six_pack.is_empty():
        return
    if pve_world_atlas_entries.size()!=84:
        push_error("SIX MAP base atlas or continuous ground failed")
        return
    for page_id in six_pack["pages"]:
        var info: Dictionary=six_pack["pages"][page_id]
        var path:=PVE_ATLAS_ROOT+str(info["file"])
        if FileAccess.get_sha256(path)!=str(info["sha256"]):
            push_error("SIX MAP exact source page mismatch "+path)
            return
        var tex:=load(path) as Texture2D
        if tex==null or tex.get_size()!=Vector2(float(info["size"][0]),float(info["size"][1])) or pve_world_atlas_pages.has(page_id):
            push_error("SIX MAP invalid texture "+path)
            return
        pve_world_atlas_pages[page_id]=tex
    var ground: Dictionary=six_pack["natural_ground"]
    if FileAccess.get_sha256(PVE_ATLAS_ROOT+str(ground["file"]))!=str(ground["sha256"]):
        push_error("SIX MAP exact continuous material hash mismatch")
        return
    for id in six_pack["entries"]:
        if pve_world_atlas_entries.has(id):
            push_error("SIX MAP duplicate original asset ID "+str(id))
            return
        var entry: Dictionary=six_pack["entries"][id]
        var page: Texture2D=pve_world_atlas_pages.get(entry["page"]) as Texture2D
        var b: Array=entry["rect"]
        var rect:=Rect2(float(b[0]),float(b[1]),float(b[2]),float(b[3]))
        if page==null or not Rect2(Vector2.ZERO,page.get_size()).encloses(rect):
            push_error("SIX MAP invalid source region "+str(id))
            return
        var tex:=AtlasTexture.new()
        tex.atlas=page
        tex.region=rect
        tex.filter_clip=true
        pve_world_atlas_entries[id]=entry
        pve_world_atlas_textures[id]=tex
    six_loaded=true

func _pve_meadow_scenery() -> Array[Dictionary]:
    if six_realm==0:
        return super._pve_meadow_scenery()
    var result: Array[Dictionary]=[]
    var used: Dictionary={}
    if not six_loaded:
        return result
    six_layout_checked=0
    six_layout_rejected=0
    for raw in six_pack["placements"]:
        var row: Array=raw
        var id:=str(row[0])
        var cell:=Vector2i(int(row[1]),int(row[2]))
        var point:=Vector2(cell)
        six_layout_checked+=1
        if not Rect2i(Vector2i(2,2),GRID-Vector2i(4,4)).has_point(cell) or used.has(cell) or not pve_world_atlas_textures.has(id) or _pve_visual_camp_distance(point)<13.0 or _pve_visual_trail_distance(point)<4.2 or _pve_golden_arena_clearance(point)<0.92:
            six_layout_rejected+=1
            continue
        if six_realm==5 and _pve_biome_pool_alpha(point)>0.2:
            six_layout_rejected+=1
            continue
        used[cell]=true
        result.append({"id":id,"cell":cell,"height":float(row[3]),"scale":1.0})
    if six_layout_rejected>0:
        push_error("SIX MAP source layout violated existing presentation guard")
    return result

func pve_world_atlas_receipt() -> Dictionary:
    var receipt:=super.pve_world_atlas_receipt()
    if six_realm==0:
        return receipt
    var actual:=0
    for chunk in decoration_items_by_chunk.values():
        for row in chunk:
            if six_pack.get("entries",{}).has(str(row.get("direct_kind",""))):
                actual+=1
    receipt["six_map_candidate"]=six_loaded
    receipt["realm"]=six_realm
    receipt["source_zip_sha256"]=six_pack.get("source_zip_sha256","")
    receipt["source_manifest_sha256"]=FileAccess.get_sha256(six_manifest_path)
    receipt["ground_derivative"]="six_map_original_batch_material_bake"
    receipt["composition"]="authored_sparse_visual_layout"
    receipt["checked_placements"]=six_layout_checked
    receipt["rejected_placements"]=six_layout_rejected
    receipt["actual_placements"]=actual
    return receipt
