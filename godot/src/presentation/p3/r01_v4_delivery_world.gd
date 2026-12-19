extends RefCounted
## Exact CI589 art implementation moved from the isolated native capture.
## Existing canonical geometry, camp guards, actors and foot-sort are inherited.
## Runtime consumes pre-baked block textures, never calls bake_regions().
const RUNTIME_ROOT := "res://art/pve_direct_map/atlas/r01_v4_runtime/"
const TARGET := "c1ba2b06e4d449fe84f01095aaf8da2ea96f7d07"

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


# Ground-only comparison against exact CI588 composition. Native Godot
# raster bake reuses the PXT08 R2 material library, not a new Studio.
class GroundMaterialWorld extends SwordWorldLandscape:
    const REGION_PX := 384
    const GUTTER_PX := 4
    const BLOCK_REGIONS := 4
    const MATERIAL_FILES := {
        "meadow":"954d6678a7dc026991cd7dc9532cf079b4135babfe128d40e92bbf95cebe216e",
        "forest":"1637985770153c18918bddde58e9b923019c97f0ddb4c2e1c075bf5cb6cd2c3e",
        "trail":"5367bb526fdcdc4b06c62baba506f9b69ea6caa391e194387f96642466b8aaab",
        "pavers":"789f758b60cb5dc86fffb6de972d375c7d5daaa4a9978293ab53298cdefe32c0"
    }
    const BAKE_SHADER := """shader_type canvas_item;
render_mode unshaded;
uniform sampler2D meadow : filter_linear, repeat_disable;
uniform sampler2D forest : filter_linear, repeat_disable;
uniform sampler2D trail : filter_linear, repeat_disable;
uniform sampler2D pavers : filter_linear, repeat_disable;
uniform sampler2D geography : filter_linear, repeat_disable;
uniform vec2 block_origin;
uniform float block_span;
float hash(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise2(vec2 p){
 vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
vec3 tile(sampler2D tex,vec2 q,float idx){
 vec2 slot=vec2(mod(idx,2.0),floor(idx*.5));
 return texture(tex,(slot*264.0+vec2(4.0)+fract(q)*256.0)/528.0).rgb;
}
vec3 variants(sampler2D tex,vec2 p,float period){
 vec2 q=p/period;
 // Preserve source direction; independent phase and period. Dominant
 // samples with narrow changes rather than a broad four-way average.
 float n=noise2(p*.105+vec2(11.3,7.7));
 float m=noise2(p*.071+vec2(51.1,21.2));
 vec3 a=mix(tile(tex,q,0.0),tile(tex,q+vec2(.39,.67),1.0),smoothstep(.37,.63,n));
 vec3 b=mix(tile(tex,q*.93+vec2(.71,.23),2.0),tile(tex,q*1.07+vec2(.18,.81),3.0),smoothstep(.38,.62,n));
 return mix(a,b,smoothstep(.40,.60,m));
}
void fragment(){
 vec2 p=block_origin+UV*block_span;
 vec4 geo=texture(geography,((p+vec2(.5))*2.0+vec2(.5))/385.0);
 float d=geo.g*12.0;
 float macro=noise2(p*.047+vec2(3.1,8.7));
 float rough=(noise2(p*.95)-.5)*.78+(noise2(p*.28+vec2(2.3,1.9))-.5)*.64;
 float w=2.30+(macro-.5)*.85;
 // Distance to the union of existing routes: branches/junctions are one
 // continuous surface, without stacked strips or changes to navigation.
 float core=1.0-smoothstep(w*.66,w+.22,d+rough);
 float shoulder=(1.0-smoothstep(w+.10,w+1.65,d+rough))*(1.0-core);
 vec3 grass=variants(meadow,p,8.9);
 vec3 col=grass;
 float woods=clamp(geo.r*(.84+.25*macro),0.0,1.0);
 if(woods>.003) col=mix(col,variants(forest,p,9.6),woods);
 float worn=clamp(core+shoulder*.48+geo.a*.22*(1.0-woods),0.0,1.0);
 if(worn>.003){
  vec3 dirt=variants(trail,p,7.7);
  col=mix(col,dirt,worn);
 }
 if(geo.b>.003){
  vec3 stone=tile(pavers,p/7.8,0.0);
  col=mix(col,stone,geo.b*.91);
 }
 // Subtle large-scale tonal fields, no per-tile tint or global blur.
 col*=mix(vec3(.92,.97,.98),vec3(1.01,1.01,.97),macro);
 COLOR=vec4(clamp(col,0.0,1.0),1.0);
}"""
    var region_rasters: Dictionary={}
    var region_meshes: Dictionary={}
    var material_receipt: Dictionary={}
    var region_drawn: Dictionary={}

    func _region_mesh(chunk_id: Vector2i) -> ArrayMesh:
        if region_meshes.has(chunk_id):
            return region_meshes[chunk_id] as ArrayMesh
        var a:=Vector2(chunk_id*CHUNK)-Vector2(0.5,0.5)
        var b:=a+Vector2(CHUNK,CHUNK)
        var vertices:=PackedVector2Array([project(a),project(Vector2(b.x,a.y)),project(b),project(Vector2(a.x,b.y))])
        var u:=float(GUTTER_PX)/float(REGION_PX+2*GUTTER_PX)
        var uv:=PackedVector2Array([Vector2(u,u),Vector2(1.0-u,u),Vector2(1.0-u,1.0-u),Vector2(u,1.0-u)])
        var arrays: Array=[]
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX]=vertices
        arrays[Mesh.ARRAY_TEX_UV]=uv
        arrays[Mesh.ARRAY_INDEX]=PackedInt32Array([0,1,2,0,2,3])
        var mesh:=ArrayMesh.new()
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_2D_VERTICES)
        region_meshes[chunk_id]=mesh
        return mesh

    func bake_regions() -> bool:
        var started:=Time.get_ticks_msec()
        var folder:=ProjectSettings.globalize_path("res://../tools/art/pxt08_terrain_r2/assets").simplify_path()
        var mat:=ShaderMaterial.new()
        var shader:=Shader.new()
        shader.code=BAKE_SHADER
        mat.shader=shader
        for id in MATERIAL_FILES:
            var path:=folder.path_join(str(id)+"_variants.webp")
            if FileAccess.get_sha256(path)!=str(MATERIAL_FILES[id]):
                push_error("PXT08 exact source hash mismatch "+str(id))
                return false
            var image:=Image.load_from_file(path)
            if image==null or image.get_size()!=Vector2i(528,528):
                return false
            mat.set_shader_parameter(str(id),ImageTexture.create_from_image(image))
        # World-space masks sampled on the half-cell grid; no route rewrite.
        var geo:=Image.create_empty(385,385,false,Image.FORMAT_RGBA8)
        for y in range(385):
            for x in range(385):
                var p:=Vector2(x,y)*0.5-Vector2(0.5,0.5)
                var masks:=super._pve_atlas_ground_weights(p)
                var woodland:=clampf(masks[0]/0.79,0.0,1.0)
                var distance:=clampf(_pve_visual_trail_distance(p)/12.0,0.0,1.0)
                var court:=clampf(masks[4]/0.84,0.0,1.0)
                var clearing:=1.0-smoothstep(3.0,12.0,_pve_visual_camp_distance(p))
                geo.set_pixel(x,y,Color(woodland,distance,court,clearing))
        mat.set_shader_parameter("geography",ImageTexture.create_from_image(geo))
        var span_px:=REGION_PX*BLOCK_REGIONS+GUTTER_PX*2
        var pixels_per_cell:=float(REGION_PX)/float(CHUNK)
        var bake:=SubViewport.new()
        bake.size=Vector2i(span_px,span_px)
        bake.world_2d=World2D.new()
        bake.disable_3d=true
        bake.render_target_update_mode=SubViewport.UPDATE_DISABLED
        get_tree().root.add_child(bake)
        var patch:=ColorRect.new()
        patch.size=Vector2(bake.size)
        patch.material=mat
        bake.add_child(patch)
        var regions_x:=int(GRID.x/CHUNK)
        var regions_y:=int(GRID.y/CHUNK)
        for by in range(0,regions_y,BLOCK_REGIONS):
            for bx in range(0,regions_x,BLOCK_REGIONS):
                var origin:=Vector2(bx*CHUNK,by*CHUNK)-Vector2.ONE*(0.5+float(GUTTER_PX)/pixels_per_cell)
                mat.set_shader_parameter("block_origin",origin)
                mat.set_shader_parameter("block_span",float(span_px)/pixels_per_cell)
                bake.render_target_update_mode=SubViewport.UPDATE_ONCE
                await get_tree().process_frame
                await RenderingServer.frame_post_draw
                var img:=bake.get_texture().get_image()
                if img==null or img.get_size()!=bake.size:
                    bake.queue_free()
                    return false
                for ry in range(mini(BLOCK_REGIONS,regions_y-by)):
                    for rx in range(mini(BLOCK_REGIONS,regions_x-bx)):
                        var key:=Vector2i(bx+rx,by+ry)
                        var rect:=Rect2i(rx*REGION_PX,ry*REGION_PX,REGION_PX+2*GUTTER_PX,REGION_PX+2*GUTTER_PX)
                        var raster:=img.get_region(rect)
                        if raster==null or raster.is_empty():
                            bake.queue_free()
                            return false
                        region_rasters[key]=ImageTexture.create_from_image(raster)
        bake.queue_free()
        material_receipt={"source_hashes":MATERIAL_FILES,"regions":region_rasters.size(),"region_cells":CHUNK,"region_px":REGION_PX,"gutter_px":GUTTER_PX,"bake_ms":Time.get_ticks_msec()-started,"cache_mode":"full_review_resident_active_chunk_draw","transition":"world_space_union_distance_and_material_masks","outer_fringe":"CI588 fallback retained","production_lru":"not implemented"}
        print("R01_GROUND_FACTORY_BAKE ",JSON.stringify(material_receipt))
        queue_redraw()
        return region_rasters.size()==regions_x*regions_y

    func _draw_v4_material_precincts() -> void:
        if region_rasters.is_empty():
            super._draw_v4_material_precincts()
            return
        for chunk_id in active_chunks:
            if region_rasters.has(chunk_id):
                draw_mesh(_region_mesh(chunk_id),region_rasters[chunk_id])
                region_drawn[chunk_id]=true
        # Preserve exactly the inherited CI588 ground stamp placements.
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



# Existing CI589 ground factory remains the offline/native authoring authority.
# The live reader reuses its original prop/stamp/shadow code but never bakes.
class RuntimeWorld extends GroundMaterialWorld:
    const LIVE_ROOT := "res://art/pve_direct_map/atlas/r01_v4_runtime/"
    const MAX_BLOCKS := 4
    var delivery: Dictionary={}
    var overview_texture: Texture2D
    var delivery_blocks: Dictionary={}
    var delivery_meshes: Dictionary={}
    var delivery_drawn: Dictionary={}
    var delivery_peak_blocks:=0
    var delivery_overview_used:=false
    var delivery_missing:=false

    func _delivery_mesh(chunk_id: Vector2i, overview: bool) -> ArrayMesh:
        var cache_key:=Vector3i(chunk_id.x,chunk_id.y,1 if overview else 0)
        if delivery_meshes.has(cache_key):
            return delivery_meshes[cache_key] as ArrayMesh
        var a:=Vector2(chunk_id*CHUNK)-Vector2(0.5,0.5)
        var b:=a+Vector2(CHUNK,CHUNK)
        var vertices:=PackedVector2Array([project(a),project(Vector2(b.x,a.y)),project(b),project(Vector2(a.x,b.y))])
        var uv0:=Vector2(chunk_id)/12.0
        var uv1:=Vector2(chunk_id+Vector2i.ONE)/12.0
        if not overview:
            var slot:=Vector2i(posmod(chunk_id.x,4),posmod(chunk_id.y,4))
            uv0=Vector2(slot*392+Vector2i(4,4))/1568.0
            uv1=uv0+Vector2(384,384)/1568.0
        var arrays: Array=[]
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX]=vertices
        arrays[Mesh.ARRAY_TEX_UV]=PackedVector2Array([uv0,Vector2(uv1.x,uv0.y),uv1,Vector2(uv0.x,uv1.y)])
        arrays[Mesh.ARRAY_INDEX]=PackedInt32Array([0,1,2,0,2,3])
        var mesh:=ArrayMesh.new()
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_2D_VERTICES)
        delivery_meshes[cache_key]=mesh
        return mesh

    func _delivery_key(chunk_id: Vector2i) -> String:
        return "%d_%d"%[floori(float(chunk_id.x)/4.0),floori(float(chunk_id.y)/4.0)]

    func _draw_v4_material_precincts() -> void:
        if not pilot_ready or overview_texture==null:
            super._draw_v4_material_precincts()
            return
        var wanted: Dictionary={}
        for chunk_id: Vector2i in active_chunks:
            wanted[_delivery_key(chunk_id)]=true
        # Full-map zoom uses a pre-baked distant LOD; close range uses the
        # exact 392x392 region raster with gutters, packed 4x4 per texture.
        var distant:=wanted.size()>MAX_BLOCKS
        for key in delivery_blocks.keys():
            if distant or not wanted.has(key):
                delivery_blocks.erase(key)
        if not distant:
            for key in wanted:
                if delivery_blocks.has(key):
                    continue
                var row: Dictionary=delivery["blocks"].get(key,{})
                var tex: Texture2D=null
                if not row.is_empty():
                    tex=ResourceLoader.load(LIVE_ROOT+str(row["file"]),"Texture2D",ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
                if tex==null or tex.get_size()!=Vector2(1568,1568):
                    if not delivery_missing:
                        push_error("R01 delivery block unavailable "+str(key))
                    delivery_missing=true
                    distant=true
                    break
                delivery_blocks[key]=tex
            if distant:
                delivery_blocks.clear()
        delivery_peak_blocks=maxi(delivery_peak_blocks,delivery_blocks.size())
        delivery_overview_used=delivery_overview_used or distant
        for chunk_id: Vector2i in active_chunks:
            var page: Texture2D=overview_texture if distant else delivery_blocks.get(_delivery_key(chunk_id)) as Texture2D
            if page==null:
                continue
            draw_mesh(_delivery_mesh(chunk_id,distant),page)
            delivery_drawn[chunk_id]=true
        # Exact CI589 authored ground stamps, no changes to placements.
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

    func pve_world_atlas_receipt() -> Dictionary:
        var r:=super.pve_world_atlas_receipt()
        r["r01_delivery_active"]=pilot_ready and overview_texture!=null and not delivery_missing
        r["delivery_target"]=delivery.get("target","")
        r["runtime_manifest_sha256"]=FileAccess.get_sha256(LIVE_ROOT+"runtime_manifest.json")
        r["material_factory"]={"source_hashes":MATERIAL_FILES,"regions":144,"drawn_regions":delivery_drawn.size(),"region_cells":16,"region_px":384,"gutter_px":4,"cache_mode":"prebaked_4_block_limit_overview_lod","peak_blocks":delivery_peak_blocks,"overview_used":delivery_overview_used,"missing":delivery_missing,"startup_bake":false}
        r["composition_revision"]="CI589_exact_selected_placement_and_material"
        return r

static func make_live_world() -> SectIsometricWorldV1:
    var manifest_path:=RUNTIME_ROOT+"runtime_manifest.json"
    if not FileAccess.file_exists(manifest_path):
        # Honest fallback until native pre-bake bytes have been transported.
        print("R01_DELIVERY_LEGACY_FALLBACK: pre-baked pack not present")
        return SectIsometricWorldV1.new()
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
    var pm: Variant=JSON.parse_string(FileAccess.get_file_as_string(RUNTIME_ROOT+"pilot_manifest.json"))
    if not raw is Dictionary or not pm is Dictionary:
        push_error("R01 delivery invalid manifest")
        return SectIsometricWorldV1.new()
    var pack: Dictionary=raw
    var source: Dictionary=pm
    if str(pack.get("target",""))!=TARGET or (pack.get("blocks",{}) as Dictionary).size()!=9 or (source.get("props",[]) as Array).size()!=6:
        push_error("R01 delivery source target mismatch")
        return SectIsometricWorldV1.new()
    for key in pack["blocks"]:
        var row: Dictionary=pack["blocks"][key]
        if not ResourceLoader.exists(RUNTIME_ROOT+str(row["file"]),"Texture2D"):
            push_error("R01 delivery missing block "+str(key))
            return SectIsometricWorldV1.new()
    var overview:=load(RUNTIME_ROOT+"overview.webp") as Texture2D
    var land:=load(RUNTIME_ROOT+"R01_V4_ground.webp") as Texture2D
    if overview==null or overview.get_size()!=Vector2(1536,1536) or land==null or land.get_size()!=Vector2(3072,3072):
        push_error("R01 delivery overview or original material missing")
        return SectIsometricWorldV1.new()
    var textures: Dictionary={"ground":land}
    for entry in source["props"]:
        var row: Dictionary=entry
        var id:=str(row["id"])
        if not id in ["BT01","BT02","BT03","RK01","RK02","RK03"] or textures.has(id):
            push_error("R01 delivery invalid asset ID")
            return SectIsometricWorldV1.new()
        var tex:=load(RUNTIME_ROOT+"props/"+id+".png") as Texture2D
        var sz: Array=row["size"]
        if tex==null or tex.get_size()!=Vector2(float(sz[0]),float(sz[1])):
            push_error("R01 delivery original sprite missing "+id)
            return SectIsometricWorldV1.new()
        textures[id]=tex
    var world:=RuntimeWorld.new()
    world.manifest=source
    world.textures=textures
    world.delivery=pack
    world.overview_texture=overview
    return world
