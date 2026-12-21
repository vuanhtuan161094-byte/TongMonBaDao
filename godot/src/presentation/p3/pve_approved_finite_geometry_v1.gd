extends RefCounted
## Exact source geometry for a finite, dry clear arena; view-only transform.
## R01 continuous topology and all battle movement/collision authority unchanged.
const PATH := "res://art/pve_direct_map/approved_realm30_geometry/arena_registry.json"
const GRID := Vector2(36,20)
const WIDTH := 37
static var _registry: Dictionary = {}
var points: PackedVector2Array = PackedVector2Array()
var row: Dictionary = {}
var bounds := Rect2()

static func all_rows() -> Dictionary:
    if _registry.is_empty():
        if not FileAccess.file_exists(PATH):
            return {}
        var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
        if not (parsed is Dictionary) or str(parsed.get("schema",""))!="tmb.realm30.approved_finite_geometry.v1":
            return {}
        if int(parsed.get("geometry_run_id",0))!=50834250550 or str(parsed.get("geometry_head_sha",""))!="4902ff2f017e49a21da2219a85cf48c82dd568f4":
            return {}
        if int(parsed.get("art_run_id",0))!=50712581368:
            return {}
        _registry=parsed
    return _registry.get("maps",{})

func configure(route: String, art_row: Dictionary) -> bool:
    row.clear()
    points.clear()
    bounds=Rect2()
    if route=="thanh_truc_lam" or route=="hunt_r01":
        return false
    var r: Dictionary=all_rows().get(route,{})
    if str(r.get("route_id",""))!=route or str(r.get("activation",""))!="verified_finite_projection":
        return false
    if str(r.get("png_sha256",""))!=str(art_row.get("png_sha256","")) or str(r.get("png_sha256","")).length()!=64:
        return false
    var arena: Dictionary=r.get("arena",{})
    var raw: Array=arena.get("projected_vertices",[])
    # Godot JSON numbers are floats. Array equality against integer literals
    # rejects a valid JSON logical grid; validate each numeric dimension.
    var logical_grid: Array=arena.get("logical_grid",[])
    if logical_grid.size()!=2 or raw.size()!=37*21 or str(arena.get("status",""))!="finite_clear_projection":
        return false
    if float(logical_grid[0])!=GRID.x or float(logical_grid[1])!=GRID.y:
        return false
    for xy in raw:
        if not (xy is Array) or xy.size()!=2:
            points.clear()
            return false
        var p:=Vector2(float(xy[0]),float(xy[1]))
        if not p.is_finite() or not Rect2(0,0,1280,720).has_point(p):
            points.clear()
            return false
        if points.is_empty():
            bounds=Rect2(p,Vector2.ZERO)
        else:
            bounds=bounds.expand(p)
        points.append(p)
    row=r.duplicate(true)
    return true

func ready() -> bool:
    return points.size()==37*21 and bounds.has_area()

func project(p: Vector2) -> Vector2:
    var i:=clampi(floori(p.x),0,35)
    var j:=clampi(floori(p.y),0,19)
    var a:=points[j*WIDTH+i]
    var b:=points[j*WIDTH+i+1]
    var c:=points[(j+1)*WIDTH+i]
    var d:=points[(j+1)*WIDTH+i+1]
    # Extrapolate edge telegraphs instead of flattening AoE polygons.
    return a.lerp(b,p.x-float(i)).lerp(c.lerp(d,p.x-float(i)),p.y-float(j))

func inverse(pixel: Vector2) -> Vector2:
    var q:=GRID*0.5
    for iteration in range(8):
        var at:=project(q)
        var error:=pixel-at
        if error.length_squared()<0.00001:
            break
        var ex:=(project(q+Vector2(0.01,0))-at)/0.01
        var ey:=(project(q+Vector2(0,0.01))-at)/0.01
        var det:=ex.cross(ey)
        if absf(det)<0.0001:
            break
        q+=Vector2(error.cross(ey)/det,ex.cross(error)/det)
        q=q.clamp(Vector2(-40,-40),Vector2(76,60))
    return q.clamp(Vector2.ZERO,GRID)

func view(stage: Rect2, center: Vector2, zoom: float) -> Transform2D:
    # A single aspect-preserving transform for scene, actors, telegraphs and input.
    var fit:=minf(maxf(1.0,stage.size.x-76.0)/maxf(1.0,bounds.size.x),maxf(1.0,stage.size.y-126.0)/maxf(1.0,bounds.size.y))
    var s:=maxf(0.05,fit*maxf(0.05,zoom))
    var origin:=stage.get_center()-project(center)*s
    var pixels:=Vector2(1280,720)*s
    for i in range(2):
        if pixels[i]>=stage.size[i]:
            origin[i]=clampf(origin[i],stage.end[i]-pixels[i],stage.position[i])
        else:
            origin[i]=stage.position[i]+(stage.size[i]-pixels[i])*0.5
    return Transform2D(Vector2(s,0),Vector2(0,s),origin)

func draw_surface(canvas: CanvasItem, stage: Rect2, texture: Texture2D, transform: Transform2D) -> void:
    canvas.draw_rect(stage,Color("10191b"))
    var s:=transform.x.x
    var dest:=Rect2(transform.origin,Vector2(1280,720)*s).intersection(stage)
    if dest.has_area():
        canvas.draw_texture_rect_region(texture,dest,Rect2((dest.position-transform.origin)/s,dest.size/s))
