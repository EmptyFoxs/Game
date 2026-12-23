extends RefCounted

# Build a local full-resolution copy for the single player character. Keep the
# imported UV seams and skin weights, but blend split normals on curved folds.
# Deliberate hard creases, blade bevels and separate sockets stay hard.
static func refine(source:ArrayMesh) -> ArrayMesh:
	if source.get_blend_shape_count() > 0:
		return source
	var body := ArrayMesh.new()
	for i in source.get_surface_count():
		var key := source.surface_get_name(i)
		var arrays := source.surface_get_arrays(i)
		if arrays.is_empty():
			return source
		if key in ["Cloth", "Leather", "Plate", "Portrait"]:
			_soften(arrays, .44 if key=="Cloth" else .56)
		body.add_surface_from_arrays(source.surface_get_primitive_type(i), arrays)
		body.surface_set_name(i, key)
		body.surface_set_material(i, source.surface_get_material(i))
	body.shadow_mesh = source.shadow_mesh
	return body

static func _soften(arrays:Array, threshold:float):
	var points:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var bones:PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var tangents:PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
	var first := {}
	var joined := {}
	for i in points.size():
		var p := Vector3i((points[i]*20000.).round())
		var key := Vector4i(p.x,p.y,p.z,bones[i*4])
		if not first.has(key):
			first[key] = i
			continue
		var j:int = first[key]
		if normals[j].dot(normals[i]) < threshold:
			continue
		if not joined.has(j):
			joined[j] = [j]
		joined[j].append(i)
	for group:Array in joined.values():
		var n := Vector3.ZERO
		for i:int in group:
			n += normals[i]
		n = n.normalized()
		for i:int in group:
			normals[i] = n
			var offset := i*4
			var t := Vector3(tangents[offset], tangents[offset+1], tangents[offset+2])
			t = t.slide(n).normalized()
			tangents[offset] = t.x
			tangents[offset+1] = t.y
			tangents[offset+2] = t.z
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = tangents
