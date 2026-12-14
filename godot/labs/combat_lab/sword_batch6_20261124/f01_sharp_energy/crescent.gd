extends RefCounted
## The first 72% traces the long cutting edge. The return folds tightly into the tip.
const STEPS := 96
const ROWS := 8

static func edge(u: float) -> Vector2:
	if u <= .72:
		return Vector2(15,-4).bezier_interpolate(Vector2(43,-8),Vector2(82,-18),Vector2(92,-34),u/.72)
	return Vector2(92,-34).bezier_interpolate(Vector2(98,-43),Vector2(80,-48),Vector2(63,-46),(u-.72)/.28)

static func point(u: float, v: float) -> Vector2:
	var normal := (edge(u+.0001)-edge(u-.0001)).normalized().orthogonal()
	# Limit inner radius where the curve hooks back to avoid a folded UV fan.
	var width := 19.0 - 13.4*smoothstep(.49,.725,u)+7.0*smoothstep(.80,1.,u)
	return edge(u) + normal * width * (.72-v)

static func motion(uv: Vector2, t: float) -> Vector2:
	# CPU twin of the vertex shader for wireframe and particle emission.
	var opened := smoothstep(0,.15,maxf(t,.04))
	var hilt := (1.-smoothstep(0.,.105,maxf(t,.04))) * (1.-uv.x)
	return Vector2(11.,-16.)*hilt + Vector2((opened-1.)*13.+3.*smoothstep(.13,.36,t),
		(1.-opened)*(7.-uv.y*3.)-6.*smoothstep(.12,.33,t))*uv.x

static func mesh() -> ArrayMesh:
	var vertices := PackedVector2Array()
	var uv := PackedVector2Array()
	var indices := PackedInt32Array()
	for i in STEPS+1:
		for j in ROWS+1:
			var st := Vector2(float(i)/STEPS,float(j)/ROWS)
			vertices.append(point(st.x,st.y))
			uv.append(st)
			if i > 0 and j > 0:
				var a := vertices.size()-1
				indices.append_array(PackedInt32Array([a-ROWS-2,a-ROWS-1,a,a-ROWS-2,a,a-1]))
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_TEX_UV] = uv
	data[Mesh.ARRAY_INDEX] = indices
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return result
