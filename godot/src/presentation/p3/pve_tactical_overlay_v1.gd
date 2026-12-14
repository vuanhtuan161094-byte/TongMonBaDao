extends RefCounted
const TACTIC = preload("res://src/simulation/combat/pve_tactical_v1.gd")

static func shape_points(row: Dictionary) -> PackedVector2Array:
    var result := PackedVector2Array()
    var center: Vector2 = row["center"]
    var origin: Vector2 = row["origin"]
    var direction: Vector2 = row["direction"]
    var extent := float(row["extent"])
    var shape := str(row["shape"])
    if shape in ["circle","self_circle"]:
        for i in range(40):
            result.append(center+Vector2.RIGHT.rotated(TAU*float(i)/40.0)*extent)
    elif shape=="line":
        var side := direction.orthogonal()*float(row["width"])*0.5
        result.append(origin+side)
        result.append(origin+direction*extent+side)
        result.append(origin+direction*extent-side)
        result.append(origin-side)
    elif shape=="cone":
        var angle := deg_to_rad(float(row["width"])*0.5)
        result.append(origin)
        for i in range(25):
            result.append(origin+direction.rotated(lerpf(-angle,angle,float(i)/24.0))*extent)
    return result

static func element_color(element: String) -> Color:
    match element:
        "fire": return Color("ff9564")
        "water","ice": return Color("7ed8ff")
        "wood","poison": return Color("8bea9c")
        "lightning","thunder": return Color("cfacff")
        "metal","earth": return Color("f7d28c")
        _: return Color("f1e9d2")

static func draw_packets(node: Node2D, project: Callable, battle) -> void:
    for row in TACTIC.packets(battle):
        var primary := bool(row["primary"])
        var shape := str(row["shape"])
        var element := element_color(str(row["element"]))
        var rim := Color(1.0,0.40,0.29,0.92 if primary else 0.28)
        var fill := Color(0.94,0.21,0.12,0.22 if primary else 0.065)
        var center: Vector2 = project.call(row["center"])
        var origin: Vector2 = project.call(row["origin"])
        var points := shape_points(row)
        if not points.is_empty():
            var screen := PackedVector2Array()
            for world_point in points:
                var pixel: Vector2 = project.call(world_point)
                if screen.is_empty() or screen[screen.size()-1].distance_squared_to(pixel)>0.01:
                    screen.append(pixel)
            if screen.size()>2 and screen[0].distance_squared_to(screen[screen.size()-1])<0.01:
                screen.remove_at(screen.size()-1)
            if screen.size()>2:
                if not Geometry2D.triangulate_polygon(screen).is_empty():
                    node.draw_colored_polygon(screen,fill)
                screen.append(screen[0])
                node.draw_polyline(screen,rim,2.0 if primary else 1.0,true)
        elif shape=="flight":
            if origin.distance_squared_to(center)>0.1:
                node.draw_line(origin,center,Color(element.r,element.g,element.b,0.25),1.5,true)
            node.draw_circle(origin,7.0,Color(element.r,element.g,element.b,0.24))
            node.draw_circle(origin,3.0,element)
        elif shape in ["single","dash_single","projectile"]:
            node.draw_arc(center,13.0,0.0,TAU,32,rim,2.0,true)
            node.draw_line(origin,center,Color(1.0,0.51,0.3,0.42),1.4,true)
        elif primary:
            node.draw_arc(center,18.0,0.0,TAU,32,Color(0.96,0.79,0.36,0.85),2.0,true)
        if not primary or shape=="flight":
            continue
        var at := center if shape in ["circle","self_circle","single","dash_single","projectile"] else origin
        var label := "%.1fs"%maxf(0.0,float(row["release_at"])-float(battle.now))
        if int(row["total"])>1:
            label += "  %d/%d"%[int(row["packet"]),int(row["total"])]
        var font := ThemeDB.fallback_font
        var width := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+14.0
        var rect := Rect2(at+Vector2(-width*0.5,-28.0),Vector2(width,20.0))
        node.draw_rect(rect,Color(0.07,0.09,0.085,0.93))
        node.draw_rect(rect,element,false,1.0)
        node.draw_string(font,rect.position+Vector2(7.0,14.0),label,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("fff1d9"))
        var required := int(row["break_required"])
        if required>0:
            var bar := Rect2(rect.position+Vector2(0.0,22.0),Vector2(width,4.0))
            node.draw_rect(bar,Color("343f3e"))
            node.draw_rect(Rect2(bar.position,Vector2(width*clampf(float(row["break_score"])/float(required),0.0,1.0),4.0)),Color("f1d28b"))
