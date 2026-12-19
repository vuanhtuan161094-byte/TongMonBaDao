extends SceneTree
# Isolated native R01 review, external assets; no production references.
class PilotWorld extends SectIsometricWorldV1:
    var manifest: Dictionary={}
    var textures: Dictionary={}
    var pilot_ready:=false
    const FOOT_ANCHORS := {"BT01":[0.4797,0.9789],"BT02":[0.4460,0.9754],"BT03":[0.2331,0.9779],"RK01":[0.5177,0.9756],"RK02":[0.6259,0.9583],"RK03":[0.4457,0.9457]}
    func _pve_uses_natural_ground() -> bool:
        return pilot_ready
    func _prepare_pve_open_field_ground_art() -> void:
        super._prepare_pve_open_field_ground_art()
        if pve_world_atlas_entries.size()!=43:
            push_error("Missing original atlas")
            return
        var land: Texture2D=textures["ground"]
        pve_open_field_ground_texture=land
        pve_world_atlas_pages["v4_ground"]=land
        pve_world_atlas_entries["V4_GROUND"]={"page":"v4_ground","rect":[0,0,3072,3072]}
        for raw in manifest["props"]:
            var row: Dictionary=raw
            var id:=str(row["id"])
            var tex: Texture2D=textures[id]
            var size:=tex.get_size()
            pve_world_atlas_pages["v4_"+id]=tex
            pve_world_atlas_entries[id]={"page":"v4_"+id,"rect":[0,0,int(size.x),int(size.y)],"anchor":FOOT_ANCHORS[id],"visible_height":float(row["visible_height"])}
            pve_world_atlas_textures[id]=tex
        pve_realm_art_profile={"realm":1,"ground":"V4_GROUND","fringe":"V4_GROUND","ground_layers":["G04","G01","G02","G06","G03","G07"],"natural_ground":manifest["ground"]}
        pilot_ready=true
    # Terrain only: retain the immutable continuous V4 page and layer the
    # canonical raster materials in selected geographic precincts, not globally.
    const TERRAIN_PRECINCTS := [
        Vector4(39,43,15,10),Vector4(13,12,10,8),Vector4(40,12,13,9),
        Vector4(121,11,12,8),Vector4(151,47,12,10),Vector4(12,149,11,13),
        Vector4(118,104,11,9),Vector4(150,145,13,9),Vector4(176,150,11,9),
        Vector4(60,88,12,8)
    ]
    func _pve_atlas_ground_weights(point: Vector2) -> PackedFloat32Array:
        if not pilot_ready:
            return super._pve_atlas_ground_weights(point)
        var key:=Vector2i(roundi(point.x*2.0),roundi(point.y*2.0))
        if pve_world_atlas_mask_cache.has(key):
            return pve_world_atlas_mask_cache[key]
        var irregular:=0.22*sin(point.x*0.23+point.y*0.17)+0.12*cos(point.y*0.27-point.x*0.19)
        var grove:=0.0
        for zone: Vector4 in TERRAIN_PRECINCTS:
            var local: Vector2=(point-Vector2(zone.x,zone.y))/Vector2(zone.z,zone.w)
            grove=maxf(grove,1.0-smoothstep(0.48,1.16,local.length()+irregular))
        var d:=_pve_visual_trail_distance(point)
        var width:=2.15+0.42*sin(point.x*0.12+point.y*0.09)+0.28*cos(point.y*0.15-point.x*0.05)
        var route:=1.0-smoothstep(width*0.45,width+0.45,d)
        var shoulder: float=(1.0-smoothstep(width+0.20,width+2.1,d+irregular))*(1.0-route)
        var off_road:=smoothstep(2.4,5.8,d)
        var camp:=smoothstep(8.0,15.0,_pve_visual_camp_distance(point))
        var edge:=minf(minf(point.x+0.5,191.5-point.x),minf(point.y+0.5,191.5-point.y))
        var interior:=smoothstep(0.0,6.0,edge)
        var broad:=0.5+0.5*sin(point.x*0.043+1.45*sin(point.y*0.052))
        var court:=0.0
        for pavilion: Vector2 in [Vector2(111,69),Vector2(148,153)]:
            var p:=point-pavilion
            court=maxf(court,1.0-smoothstep(2.1,4.2,maxf(absf(p.x),absf(p.y))))
        var weights:=PackedFloat32Array([
            grove*off_road*camp*interior*0.65,
            route*interior*0.69,
            (1.0-grove)*off_road*camp*interior*smoothstep(0.42,0.90,broad)*0.28,
            shoulder*interior*(0.32+0.21*smoothstep(-0.20,0.25,irregular)),
            court*interior*0.48,
            grove*(1.0-grove)*off_road*camp*interior*0.27
        ])
        pve_world_atlas_mask_cache[key]=weights
        return weights

    func _draw_v4_material_precincts() -> void:
        # Reuse exact atlas UVs and cached canonical material meshes. The
        # separate ground atlas is mandatory: V4_GROUND uses another page.
        var page: Texture2D=pve_world_atlas_pages["ground"]
        for layer in [2,0,5,3,1,4]:
            for chunk_id in active_chunks:
                var mesh:=_pve_painterly_edge_mesh(chunk_id,layer)
                if mesh.get_surface_count()>0:
                    draw_mesh(mesh,page)
                    pve_world_atlas_used[_pve_layer_ground_id(layer)]=true

    # Same canonical foot-depth queue and actor-occlusion logic. Only the
    # isolated review gets silhouette-projected shadows and tighter root contact.
    func _draw_pve_ground_atmosphere() -> void:
        if not pilot_ready:
            super._draw_pve_ground_atmosphere()
            return
        _draw_v4_material_precincts()
        if pve_ambient_mask==null or camera==null:
            return
        for chunk in active_chunks:
            for item in decoration_items_by_chunk.get(chunk,[]):
                var at: Vector2=item["world"]
                if not _visible_world(at):
                    continue
                var tex: Texture2D=item["texture"]
                var extent:=tex.get_size()*float(item["scale"])
                var pivot: Vector2=item.get("direct_anchor",Vector2(0.5,0.94))
                var id:=str(item["direct_kind"])
                var solid:=id.begins_with("RK") or id.begins_with("A")
                # Shadow is a projected raster alpha silhouette, not a painted-on
                # tree copy or a generic blob. Top-left light -> down-right.
                for offset in [Vector2.ZERO,Vector2(2.0,0.0),Vector2(-2.0,0.0),Vector2(0.0,1.5),Vector2(0.0,-1.5),Vector2(3.0,1.5),Vector2(-3.0,-1.5)]:
                    draw_set_transform_matrix(Transform2D(Vector2(0.82,0.09),Vector2(-0.36,-0.20),at+offset))
                    draw_texture_rect(tex,Rect2(-extent*pivot,extent),false,Color(0.0,0.0,0.0,0.033))
                draw_set_transform(Vector2.ZERO)
                var contact_width:=clampf(extent.x*(0.72 if solid else 0.43),22.0,180.0)
                var contact_extent:=Vector2(contact_width,contact_width*0.30)
                draw_texture_rect(pve_ambient_mask,Rect2(at-contact_extent*0.5,contact_extent),false,Color(0.06,0.10,0.07,0.46))
                var inner:=contact_extent*Vector2(0.64,0.65)
                draw_texture_rect(pve_ambient_mask,Rect2(at-inner*0.5,inner),false,Color(0.05,0.08,0.05,0.24))

    func _pve_meadow_scenery() -> Array[Dictionary]:
        var result: Array[Dictionary]=[]
        var occupied: Dictionary={}
        if not pilot_ready:
            return result
        # Hand-selected asymmetrical precincts, not repeated two-tree pairs.
        var layout: Array=[["A01",111,69,260],["A01",148,153,260],["BT01",12,8,265],["BT02",8,10,170],["BT03",35,14,212],["BT01",39,12,276],["BT02",77,9,188],["RK02",8,47,106],["BT01",39,47,288],["BT02",35,49,158],["RK01",43,43,196],["RK03",44,47,72],["BT03",47,45,214],["BT02",49,42,165],["RK02",34,42,126],["RK01",118,9,230],["RK02",114,11,132],["BT03",148,10,235],["RK01",186,43,196],["BT01",151,48,272],["BT02",8,148,171],["BT03",35,189,202],["BT01",114,101,275],["RK01",151,143,201],["RK02",147,145,134],["BT03",179,148,239],["BT02",154,186,158],["BT01",62,87,246],["BT02",41,111,189]]
        # CI584: all 29 authored placements passed clearance, but isolated
        # props left large empty zones. Consolidate into uneven precincts.
        # Keep original positions as fallback if a candidate crosses a buffer.
        var regroup: Dictionary={
            Vector2i(77,9):[43,10,208],
            Vector2i(8,47):[16,13,132],
            Vector2i(148,10):[121,12,268],
            Vector2i(186,43):[155,44,248],
            Vector2i(35,189):[12,151,249],
            Vector2i(154,186):[174,149,192],
            Vector2i(62,87):[57,88,290],
            Vector2i(41,111):[65,88,205],
            Vector2i(114,101):[118,103,324],
            Vector2i(151,48):[151,48,325],
            Vector2i(39,12):[39,12,326],
            Vector2i(8,148):[8,148,206]
        }
        for raw in layout:
            var row: Array=raw
            var id:=str(row[0])
            var at:=Vector2i(int(row[1]),int(row[2]))
            var height:=float(row[3])
            if regroup.has(at):
                var proposed: Array=regroup[at]
                var target:=Vector2i(int(proposed[0]),int(proposed[1]))
                if Rect2i(Vector2i(2,2),GRID-Vector2i(4,4)).has_point(target) and not occupied.has(target) and _pve_visual_camp_distance(Vector2(target))>=13.0 and _pve_visual_trail_distance(Vector2(target))>=4.2:
                    at=target
                    height=float(proposed[2])
            if not Rect2i(Vector2i(2,2),GRID-Vector2i(4,4)).has_point(at) or occupied.has(at) or not pve_world_atlas_textures.has(id):
                push_error("Invalid V4 placement "+str(row))
                return []
            if id!="A01" and (_pve_visual_camp_distance(Vector2(at))<13.0 or _pve_visual_trail_distance(Vector2(at))<4.2):
                print("R01_V4_CLEARANCE_SKIPPED ",row)
                continue
            occupied[at]=true
            result.append({"id":id,"cell":at,"height":height,"scale":1.0})
        # Low foreground and rear canopy silhouettes around existing masses.
        # Keep clearings and trail buffers; no automatic scatter or collision.
        var infill: Array=[
            ["BT03",32,37,245],["BT01",35,40,312],["BT02",38,44,196],
            ["RK02",41,45,109],["RK03",46,48,68],
            ["BT03",16,9,232],["RK03",13,15,82],
            ["BT02",124,13,205],["RK02",152,46,125],
            ["BT01",15,154,286],["RK03",119,106,82],
            ["BT02",145,141,185],["BT01",177,151,294]
        ]
        var added:=0
        for raw in infill:
            var row: Array=raw
            var id:=str(row[0])
            var at:=Vector2i(int(row[1]),int(row[2]))
            if occupied.has(at) or not Rect2i(Vector2i(2,2),GRID-Vector2i(4,4)).has_point(at):
                continue
            if _pve_visual_camp_distance(Vector2(at))<13.0 or _pve_visual_trail_distance(Vector2(at))<4.2:
                continue
            if not pve_world_atlas_textures.has(id):
                push_error("Missing infill source "+id)
                return []
            occupied[at]=true
            result.append({"id":id,"cell":at,"height":float(row[3]),"scale":1.0})
            added+=1
        print("R01_V4_MATERIAL_INFILL_COUNT ",added)
        print("R01_V4_PLACEMENT_COUNT ",result.size())
        return result

# Original implementation inspired by the documented JX1 separation of
# base ground tiles, ordered ground covers and elevated world objects.
# No external code, sprites or binary format are imported.
class JxGroundWorld extends PilotWorld:
    # Authored connected woodland belts in existing visual world coordinates.
    # [ax,ay,bx,by,radius_a,radius_b] ; no navigation/obstacle changes.
    const WOODLAND_BELTS := [
        [7,10,44,13,7,11],[29,34,51,48,8,12],
        [112,9,132,15,10,6],[147,41,159,51,10,8],
        [5,142,22,158,8,12],[108,98,125,108,8,10],
        [143,140,183,152,10,7],[55,85,68,91,6,9]
    ]
    # Low, independent atlas covers, placed like map-editor stamps rather
    # than random scatter. [id, cell_x, cell_y, width, opacity].
    const GROUND_STAMPS := [
        ["D02",34,40,105,0.64],["D03",38,45,94,0.70],
        ["D04",45,47,72,0.62],["D01",48,41,86,0.62],
        ["D03",13,13,96,0.65],["D02",42,14,106,0.62],
        ["D04",119,12,91,0.64],["D03",155,47,92,0.67],
        ["D02",13,151,110,0.66],["D01",120,105,83,0.62],
        ["D03",150,143,100,0.68],["D04",177,150,83,0.62]
    ]

    func _prepare_pve_open_field_ground_art() -> void:
        super._prepare_pve_open_field_ground_art()
        if not pilot_ready:
            return
        # Repeating source tile rather than a stretched 3072px whole-world page.
        # Base and all covers resolve to the exact canonical ground atlas.
        pve_open_field_ground_texture=pve_world_atlas_pages["ground"]
        pve_realm_art_profile["ground"]="G02"
        pve_realm_art_profile["fringe"]="G02"
        pve_realm_art_profile["ground_layers"]=["G04","G01","G05","G06","G03","G07"]

    func _pve_material_uvs(id: String, cell: Vector2i) -> PackedVector2Array:
        if not pilot_ready or id!="G02":
            return super._pve_material_uvs(id,cell)
        # One 512px original material across 16 cells, consistent phase on
        # every region boundary. Existing per-chunk mesh cache is preserved.
        var period:=16
        var uv0:=Vector2(posmod(cell.x,period),posmod(cell.y,period))/float(period)
        var step:=1.0/float(period)
        return PackedVector2Array([uv0,uv0+Vector2(step,0),uv0+Vector2(step,step),uv0+Vector2(0,step)])

    func _pve_atlas_ground_weights(point: Vector2) -> PackedFloat32Array:
        if not pilot_ready:
            return super._pve_atlas_ground_weights(point)
        var key:=Vector2i(roundi(point.x*2.0),roundi(point.y*2.0))
        if pve_world_atlas_mask_cache.has(key):
            return pve_world_atlas_mask_cache[key]
        # Authored belt envelopes, not an evenly scattered field of ellipses.
        var woodland:=0.0
        var irregular:=0.22*sin(point.x*0.23+point.y*0.17)+0.13*cos(point.y*0.28-point.x*0.16)
        for raw in WOODLAND_BELTS:
            var a:=Vector2(raw[0],raw[1])
            var b:=Vector2(raw[2],raw[3])
            var ab:=b-a
            var t:=clampf((point-a).dot(ab)/maxf(ab.length_squared(),1.0),0.0,1.0)
            var width:=lerpf(float(raw[4]),float(raw[5]),t)
            var relative:=point.distance_to(a+ab*t)/width
            woodland=maxf(woodland,1.0-smoothstep(0.48,1.18,relative+irregular))
        var d:=_pve_visual_trail_distance(point)
        var width:=2.1+0.48*sin(point.x*0.14+point.y*0.10)+0.25*cos(point.y*0.21-point.x*0.12)
        var route:=1.0-smoothstep(width*0.58,width+0.48,d+irregular*0.42)
        var shoulder: float=(1.0-smoothstep(width*0.83,width+2.0,d+irregular))*(1.0-route)
        var clearance:=smoothstep(8.0,15.0,_pve_visual_camp_distance(point))*smoothstep(2.6,5.7,d)
        var edge:=minf(minf(point.x+0.5,191.5-point.x),minf(point.y+0.5,191.5-point.y))
        var interior:=smoothstep(0.0,5.0,edge)
        var broad:=0.5+0.5*sin(point.x*0.049+1.5*sin(point.y*0.061))
        var court:=0.0
        for pavilion: Vector2 in [Vector2(111,69),Vector2(148,153)]:
            var p:=point-pavilion
            court=maxf(court,1.0-smoothstep(2.2,4.5,maxf(absf(p.x),absf(p.y))))
        var weights:=PackedFloat32Array([
            woodland*clearance*interior*0.79,
            route*interior*0.92,
            (1.0-woodland)*clearance*interior*smoothstep(0.32,0.83,broad)*0.51,
            shoulder*interior*0.74,
            court*interior*0.84,
            woodland*(1.0-woodland)*clearance*interior*0.38
        ])
        pve_world_atlas_mask_cache[key]=weights
        return weights

    func _draw_v4_material_precincts() -> void:
        # Ordered ground-only covers first, then selected original alpha
        # sprites. All remain below the inherited cast/contact/actor passes.
        super._draw_v4_material_precincts()
        for raw in GROUND_STAMPS:
            var id:=str(raw[0])
            var cell:=Vector2(float(raw[1]),float(raw[2]))
            if _pve_visual_trail_distance(cell)<3.0 or _pve_visual_camp_distance(cell)<8.0:
                continue
            var at:=project(cell)
            if not _visible_world(at) or not pve_world_atlas_textures.has(id):
                continue
            var tex: Texture2D=pve_world_atlas_textures[id]
            var extent:=tex.get_size()*(float(raw[3])/maxf(1.0,tex.get_width()))
            draw_texture_rect(tex,Rect2(at-extent*0.5,extent),false,Color(1,1,1,float(raw[4])))
            pve_world_atlas_used[id]=true


# Isolated SwordWorld visual-reference candidate; original TMB art only.
class SwordWorldLandscape extends JxGroundWorld:
    func _prepare_pve_open_field_ground_art() -> void:
        super._prepare_pve_open_field_ground_art()
        if not pilot_ready:
            return
        var page: Texture2D=pve_world_atlas_pages["ground"]
        var img:=page.get_image()
        if img==null or img.is_empty():
            return
        if img.is_compressed() and img.decompress()!=OK:
            return
        img.convert(Image.FORMAT_RGBA8)
        img.adjust_bcs(0.96,0.92,0.78)
        var graded:=ImageTexture.create_from_image(img)
        pve_world_atlas_pages["ground"]=graded
        pve_open_field_ground_texture=graded

    func _pve_atlas_ground_weights(point: Vector2) -> PackedFloat32Array:
        var weights: PackedFloat32Array=super._pve_atlas_ground_weights(point)
        if not pilot_ready:
            return weights
        weights=weights.duplicate()
        var band:=0.5+0.5*sin(point.x*0.071+1.3*cos(point.y*0.063))
        weights[2]=clampf(weights[2]*(0.80+0.48*band),0.0,0.65)
        weights[3]*=0.86
        return weights

    func _pve_meadow_scenery() -> Array[Dictionary]:
        var result: Array[Dictionary]=super._pve_meadow_scenery()
        if not pilot_ready:
            return result
        var occupied: Dictionary={}
        for row in result:
            occupied[row["cell"]]=true
        # Explicit rear crowns, intermediate bamboo, low forest edge and stone.
        var rows: Array=[["BT01",28,35,350],["BT03",31,36,292],["BT02",30,39,203],["BT01",34,34,325],["BT03",37,36,285],["BT02",36,38,205],["BT01",40,37,322],["BT03",43,38,281],["BT02",45,40,185],["R03",43,42,128],["RK02",47,43,136],["RK03",48,46,74],["L05",33,42,72],["L03",36,45,56],["L05",40,48,66],["L03",45,49,58],["R04",49,48,83],["BT01",9,12,323],["BT03",13,10,278],["BT02",18,11,206],["L03",15,14,65],["RK03",20,15,82],["BT01",33,10,310],["BT03",37,9,288],["BT02",45,11,211],["BT03",48,13,258],["L05",46,15,75],["BT01",115,8,340],["BT02",119,10,212],["BT03",127,11,279],["RK02",130,13,120],["L05",126,15,68],["BT01",147,44,340],["BT03",154,43,289],["BT02",158,46,207],["R03",156,50,130],["L03",151,51,61],["BT01",9,145,338],["BT03",12,146,284],["BT02",16,149,220],["BT03",19,153,283],["L05",18,156,70],["BT01",111,99,332],["BT03",116,99,276],["BT02",121,101,194],["R03",123,104,123],["L05",122,108,72],["BT01",145,139,334],["BT03",148,140,280],["BT02",152,141,199],["RK03",153,146,82],["L03",149,148,58],["BT01",170,144,344],["BT03",174,146,280],["BT02",180,146,194],["BT03",183,150,259],["L05",178,154,72],["BT01",54,86,330],["BT03",59,85,280],["BT02",63,89,196],["RK03",66,91,75],["L03",61,92,61]]
        var added:=0
        for raw in rows:
            var id:=str(raw[0])
            var at:=Vector2i(int(raw[1]),int(raw[2]))
            if occupied.has(at) or not Rect2i(Vector2i(2,2),GRID-Vector2i(4,4)).has_point(at):
                continue
            if _pve_visual_camp_distance(Vector2(at))<13.0 or _pve_visual_trail_distance(Vector2(at))<4.2:
                continue
            if not pve_world_atlas_textures.has(id):
                push_error("Missing woodland edge source "+id)
                continue
            occupied[at]=true
            result.append({"id":id,"cell":at,"height":float(raw[3]),"scale":1.0})
            added+=1
        print("R01_SWORDWORLD_AUTHORED_INFILL_COUNT ",added)
        print("R01_SWORDWORLD_TOTAL_PLACEMENTS ",result.size())
        return result


func _init() -> void:
    call_deferred("_run")

func _texture(path: String, digest: String, size: Vector2i) -> Texture2D:
    if not FileAccess.file_exists(path) or FileAccess.get_sha256(path)!=digest:
        push_error("Asset hash mismatch: "+path)
        return null
    var img:=Image.load_from_file(path)
    if img==null or img.is_empty() or img.get_size()!=size:
        push_error("Invalid asset: "+path)
        return null
    return ImageTexture.create_from_image(img)

func _run() -> void:
    var args:=OS.get_cmdline_user_args()
    if DisplayServer.get_name()=="headless" or args.size()!=2:
        push_error("GUI required: -- <absolute-pilot-dir> <absolute-output-dir>")
        quit(1)
        return
    var input:=str(args[0])
    var out:=str(args[1])
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(input.path_join("pilot_manifest.json")))
    if not raw is Dictionary or raw.get("status","")!="OFFLINE_ASSET_PILOT_ONLY":
        push_error("Invalid external manifest")
        quit(1)
        return
    var manifest: Dictionary=raw
    var ground: Dictionary=manifest["ground"]
    var textures: Dictionary={"ground":_texture(input.path_join("R01_V4_ground.webp"),str(ground["sha256"]),Vector2i(3072,3072))}
    if textures["ground"]==null:
        quit(1)
        return
    for entry in manifest["props"]:
        var row: Dictionary=entry
        var id:=str(row["id"])
        if not id in ["BT01","BT02","BT03","RK01","RK02","RK03"] or textures.has(id):
            quit(1)
            return
        var size: Array=row["size"]
        textures[id]=_texture(input.path_join("props/"+id+".png"),str(row["sha256"]),Vector2i(int(size[0]),int(size[1])))
        if textures[id]==null:
            quit(1)
            return
    if textures.size()!=7:
        quit(1)
        return
    DirAccess.make_dir_recursive_absolute(out)
    var receipts: Dictionary={}
    for mode in ["before","pilot"]:
        var vp:=SubViewport.new()
        vp.size=Vector2i(1280,720)
        vp.world_2d=World2D.new()
        vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
        root.add_child(vp)
        var world: SectIsometricWorldV1
        var pilot: PilotWorld=SwordWorldLandscape.new() if mode=="pilot" else JxGroundWorld.new()
        pilot.manifest=manifest
        pilot.textures=textures
        world=pilot
        world.configure_pve_landscape(1)
        vp.add_child(world)
        world.set_process(false)
        for view in [["full",Vector2(95.5,95.5),0.115],["detail",Vector2(43,48),0.55],["grove",Vector2(37,43),0.75]]:
            if view[0]=="full":
                world.camera.position=SectIsometricWorldV1.project(view[1])
                world.camera.zoom=Vector2.ONE*float(view[2])
            else:
                world.set_pve_camera(view[1],float(view[2]))
            world.camera.force_update_scroll()
            world.call("_update_chunks")
            world.queue_redraw()
            for frame in range(3):
                await process_frame
                await RenderingServer.frame_post_draw
            var img:=vp.get_texture().get_image()
            if img==null or img.get_size()!=Vector2i(1280,720) or img.save_png(out.path_join("R01_"+mode+"_"+str(view[0])+".png"))!=OK:
                quit(1)
                return
        var receipt:=world.pve_world_atlas_receipt()
        receipt["ground_derivative"]="original_periodic_ground_nodes_review_grade_candidate" if mode=="pilot" else "original_periodic_ground_nodes_and_ordered_covers"
        receipt["material_layers"]=["G04","G01","G05","G06","G03","G07"]
        receipt["shadow_method"]="shorter_weighted_projected_alpha_and_root_contact"
        receipt["composition_revision"]="swordworld_woodland_edges_candidate" if mode=="pilot" else "CI586_JX_ground_baseline"
        receipt["depth_method"]="canonical_foot_sort"
        var drawn: Array=receipt["drawn_ids"]
        var expected: Array=["G02","G01","G04","BT02","RK01"]
        for id in expected:
            if not drawn.has(id):
                push_error("Actual ground source consumption missing: "+str(id))
                quit(1)
                return
        receipts[mode]=receipt
        vp.queue_free()
        await process_frame
    var file:=FileAccess.open(out.path_join("R01_V4_native_receipt.json"),FileAccess.WRITE)
    if file==null:
        quit(1)
        return
    file.store_string(JSON.stringify({"status":"NATIVE_CAPTURE_ONLY_VISUAL_PENDING","ground_sha256":ground["sha256"],"receipts":receipts},"  "))
    file.close()
    print("R01_V4_NATIVE_CAPTURE_COMPLETE_VISUAL_PENDING")
    quit(0)
