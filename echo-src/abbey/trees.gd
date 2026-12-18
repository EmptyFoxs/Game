extends Node3D

# The whole grove is baked into one vertex-painted mesh, with a separate
# instanced mesh for the maple leaves that drift across the playable area.
const AUTUMN := [
	[Color("732415"), Color("de4720"), Color("ff9c27"), Color("ffcd5e")],
	[Color("823415"), Color("e78318"), Color("ffbd31"), Color("ffed8b")],
	[Color("571c2c"), Color("b72d29"), Color("ed5323"), Color("ff9e42")],
	[Color("292f24"), Color("556039"), Color("8c963b"), Color("c4b347")]
]
var random := RandomNumberGenerator.new()
var positions := PackedVector3Array()
var tints := PackedColorArray()
var normals := PackedVector3Array()
var falling: MultiMesh
var elapsed := 0.0

func _ready() -> void:
	random.seed = 13752
	# Backlit crowns on the west bank; the near bank stays low for the camera.
	for spec in [
		[-9.75, 8.4, 1.04, 1], [-9.44, 13.9, 0.88, 0],
		[-9.69, 18.9, 1.12, 2], [8.95, 7.08, 0.59, 0],
		[-11.4, -7.6, 1.05, 0], [-11.59, -13.55, 1.19, 1],
		[-11.7, -19.7, 0.79, 2], [10.95, -22.36, 0.85, 1],
		[11.69, -16.86, 0.56, 2], [-6.6, -23.65, 0.62, 0]
	]:
		_tree(Vector3(spec[0], 0, spec[1]), spec[2], spec[3])

	_border(9.0, 6.0, 20.0)
	_border(11.0, -24.0, -6.0)
	# Small eddies of leaves accumulate at the foot of the parapet.
	for side in [-1, 1]:
		for i in 7:
			var origin := Vector3(side * 3.0, 0.058, random.randf_range(-5.7, 5.7))
			_scatter(origin, 8, 0.37)
	_bake()
	_start_fall()

func _triangle(a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color, outward: Vector3) -> void:
	# Godot uses clockwise front faces.
	var n := (c - a).cross(b - a).normalized()
	positions.append(a)
	tints.append(ca)
	if n.dot(outward) < 0:
		n = -n
		positions.append(c)
		positions.append(b)
		tints.append(cc)
		tints.append(cb)
	else:
		positions.append(b)
		positions.append(c)
		tints.append(cb)
		tints.append(cc)
	normals.append(n)
	normals.append(n)
	normals.append(n)

func _radial(angle: float) -> Vector3:
	return Vector3(cos(angle), 0, sin(angle))

func _branch(a: Vector3, b: Vector3, r0: float, r1: float) -> void:
	var axis := (b - a).normalized()
	var tangent := axis.cross(Vector3.FORWARD)
	if tangent.length_squared() < 0.01:
		tangent = axis.cross(Vector3.RIGHT)
	tangent = tangent.normalized()
	var count := 7 if r0 > 0.17 else 5
	for i in count:
		var u := tangent.rotated(axis, TAU * i / count)
		var v := tangent.rotated(axis, TAU * (i + 1) / count)
		var col := Color("53322b").lerp(Color("916143"), random.randf_range(0.0, 0.67))
		var light := col.lightened(0.055)
		_triangle(a + u*r0, b + u*r1, a + v*r0, col, light, col, u + v)
		_triangle(b + u*r1, b + v*r1, a + v*r0, light, light, col, u + v)

func _tree(p: Vector3, scale_factor: float, palette: int) -> void:
	# Bent limbs branch from alternating heights, supporting irregular tiers
	# of foliage with visible gaps between them.
	var s := scale_factor
	var bend := _radial(random.randf()*TAU)
	var elbow := p + (Vector3.UP*1.63 + bend*0.29)*s
	var heart := elbow + (Vector3.UP*1.47 - bend*0.43)*s
	_branch(p - Vector3.UP*0.16, elbow, 0.43*s, 0.23*s)
	_branch(elbow, heart, 0.24*s, 0.14*s)
	for i in 6:
		var root := _radial(i*TAU/6.0 + random.randf()*0.34)
		_branch(p + Vector3.UP*0.64*s, p + root*0.96*s, 0.18*s, 0.035*s)
	var rotation_offset := random.randf()*TAU
	for i in 9:
		var ratio := float(i) / 9.0
		var arm := _radial(rotation_offset + i*2.4)
		var start := elbow.lerp(heart, ratio)
		var joint := start + (arm*(0.94 - ratio*0.42) + Vector3.UP*0.49)*s
		var tip := joint + (arm*(1.03 - ratio*0.6) + Vector3.UP*(0.65 + ratio*0.47))*s
		_branch(start, joint, 0.14*s, 0.085*s)
		_branch(joint, tip, 0.085*s, 0.026*s)
		_crown(tip, s*random.randf_range(1.03, 1.5), palette, ratio)
		var outer := tip + (arm.rotated(Vector3.UP, 1.1)*0.86 - Vector3.UP*0.26)*s
		_branch(joint, outer, 0.055*s, 0.018*s)
		_crown(outer, s*random.randf_range(0.63, 0.99), palette, ratio*0.75)
	_crown(heart + Vector3.UP*1.98*s, 1.38*s, palette, 1.0)

func _crown(p: Vector3, radius: float, palette: int, tier: float, bush := false) -> void:
	var colors: Array = AUTUMN[palette]
	var bottom: Color = colors[0].lerp(colors[1], tier*0.32)
	var mid: Color = colors[1].lerp(colors[2], tier*0.6 + random.randf_range(0.0, 0.19))
	var top: Color = colors[2].lerp(colors[3], tier*0.64)
	var offset := random.randf() * TAU
	var steps := 5 if bush else 7
	var base := p - Vector3.UP * radius * 0.49
	var peak := p + Vector3.UP * radius * 0.71
	var lower: Array[Vector3] = []
	var upper: Array[Vector3] = []
	for i in steps:
		var angle := offset + TAU*i/steps
		lower.append(p + (_radial(angle)*random.randf_range(0.76, 1.14) + Vector3.UP*random.randf_range(-0.27, 0.02))*radius)
		upper.append(p + (_radial(angle + 0.27)*random.randf_range(0.55, 0.94) + Vector3.UP*random.randf_range(0.19, 0.51))*radius)
	for i in steps:
		var j := (i + 1) % steps
		var tint := mid.lerp(top, random.randf_range(0.05, 0.73))
		var low := bottom.lerp(mid, random.randf_range(0.32, 0.85))
		var out := lower[i] - p
		_triangle(base, lower[i], lower[j], bottom, low, low, Vector3.DOWN)
		_triangle(lower[i], upper[i], lower[j], low, mid, low, out)
		_triangle(upper[i], upper[j], lower[j], tint, tint, low, out)
		_triangle(upper[i], peak, upper[j], tint, top, tint, Vector3.UP)
		if not bush:
			var end := lower[i].lerp(upper[i], random.randf())
			_leaf(end + out*0.15, offset + i, 0.15*radius, tint, true)
			_leaf(upper[i] + out*0.078, offset - i, 0.13*radius, top, true)

func _leaf(p: Vector3, angle: float, size: float, color: Color, raised: bool) -> void:
	var axis := _radial(angle)*size
	var cross_axis := _radial(angle + PI/2)*size*0.58
	if raised:
		cross_axis.y = size*0.56
	var shade := color.darkened(0.2)
	_triangle(p-axis, p+cross_axis, p+axis, shade, color, color, Vector3.UP)
	_triangle(p-axis, p-cross_axis, p+axis, shade, shade, color, Vector3.UP)

func _border(width: float, z0: float, z1: float) -> void:
	for edge in 4:
		var length := z1-z0 if edge < 2 else width*2
		for i in int(length/1.07):
			var u := (i + random.randf()) / int(length/1.07)
			var p := Vector3(0, 0.055, 0)
			var inward := Vector3.ZERO
			if edge < 2:
				p.x = -width if edge == 0 else width
				p.z = lerpf(z0, z1, u)
				inward = Vector3.RIGHT if edge == 0 else Vector3.LEFT
			else:
				p.z = z0 if edge == 2 else z1
				p.x = lerpf(-width, width, u)
				if absf(p.x) < 3.65:
					continue
				inward = Vector3.BACK if edge == 2 else Vector3.FORWARD
			if random.randf() < 0.56:
				var size := random.randf_range(0.27, 0.68)
				var center := p + Vector3.UP*size*0.4 - inward*0.08
				_crown(center, size, 3, random.randf(), true)
				_crown(center + _radial(random.randf()*TAU)*size*0.67, size*0.62, random.randi_range(0, 3), 0.5, true)
			for j in random.randi_range(2, 4):
				_grass(p + _radial(random.randf()*TAU)*0.27 + inward*random.randf_range(0, 0.49))
			if random.randf() < 0.48:
				_scatter(p + inward*random.randf_range(0.25, 1.23), random.randi_range(9, 21), 1.22)
	# A handful of leaves has blown farther into the square.
	for i in 26:
		var p := Vector3(random.randf_range(-width, width), 0.056, random.randf_range(z0, z1))
		_scatter(p, random.randi_range(2, 6), 0.62)

func _scatter(p: Vector3, count: int, radius: float) -> void:
	for i in count:
		var q := p + _radial(random.randf()*TAU)*random.randf_range(0, radius)
		q.y += random.randf()*0.01
		var shade: Color = AUTUMN[random.randi_range(0,2)][random.randi_range(1,2)]
		_leaf(q, random.randf()*TAU, random.randf_range(0.043, 0.107), shade, false)

func _grass(p: Vector3) -> void:
	var h := random.randf_range(0.14, 0.46)
	for i in 8:
		var angle := random.randf() * TAU
		var dir := _radial(angle)
		var base := p + dir*random.randf_range(0, 0.165)
		var side := _radial(angle+PI/2.0) * random.randf_range(0.018, 0.052)
		var tip := base + (Vector3.UP*random.randf_range(0.47, 1.08)+dir*random.randf_range(0.15,0.96))*h
		var top := Color("879344").lerp(Color("f6cd60"), random.randf())
		_triangle(base - side, base + side, tip, Color("354536"), Color("4d5833"), top, Vector3.UP)
		if i == 0 and random.randf() < 0.38:
			var flower := Color("ffe5a2") if random.randf() < 0.5 else Color("ffa31a")
			_leaf(tip, angle, 0.066, flower, true)
			_leaf(tip, angle+PI/2.0, 0.067, flower, true)

func _bake() -> void:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = positions
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = tints
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = 0.94
	var grove := MeshInstance3D.new()
	grove.name = "Осенняя роща"
	grove.mesh = mesh
	grove.material_override = material
	add_child(grove)
	positions.clear()
	normals.clear()
	tints.clear()

func _start_fall() -> void:
	var leaf := QuadMesh.new()
	leaf.size = Vector2(0.18, 0.105)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	leaf.material = material
	falling = MultiMesh.new()
	falling.transform_format = MultiMesh.TRANSFORM_3D
	falling.use_colors = true
	falling.mesh = leaf
	falling.instance_count = 45
	for i in falling.instance_count:
		falling.set_instance_color(i, AUTUMN[i%3][2])
	var node := MultiMeshInstance3D.new()
	node.multimesh = falling
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	_process(0.0)

func _process(delta: float) -> void:
	elapsed += delta
	for i in falling.instance_count:
		var t := elapsed + i*513.64
		var phase := fposmod(t*(0.093 + 0.011*(i%4)), 1.0)
		var x := -10.0 + fposmod(i*13.67, 16.0) + phase*4.0 + sin(t*1.91)*0.53
		var z := -23.7 + fposmod(i*27.45, 43.0) + cos(t*1.12)*0.65
		var y := (1.0-phase)*5.55 + 0.1
		var rot := Basis.from_euler(Vector3(t*1.23, t*2.25, t*1.63))
		falling.set_instance_transform(i, Transform3D(rot, Vector3(x, y, z)))
