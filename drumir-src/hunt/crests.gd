extends RefCounted

# One cached, vertex-painted mesh per headdress. Build in bind space and attach
# it to the animated skeleton, including the death, hit and lunge poses.
const BRASS := Color("e2bc6e")
const BONE := Color("edd597")
const HORN := Color("825639")
const IRON := Color("303947")
const ROOT := Color("563224")
const HIDE := {
	"scout":Color("fff0d6"), "guard":Color("c4d6ee"),
	"stalker":Color("8187a3"), "shaman":Color("dfd0a6")
}
var meshes := {}
var metal: StandardMaterial3D
var brush: SurfaceTool

func dress(actor, role: String, zone: int, color: Color) -> void:
	if role=="worker" or role=="archer": return
	var boss := role=="warden"
	var dye: Color = Color.WHITE.lerp(color,.48) if boss else HIDE[role]
	for part in actor._parts:
		for i in part.mesh.get_surface_count():
			var base = part.get_active_material(i)
			if base.resource_name=="HyenaHide":
				var tint = base.duplicate()
				tint.albedo_color=dye
				part.set_surface_override_material(i,tint)
	var key := role+str(zone) if boss else role
	if not meshes.has(key):
		if not metal:
			metal=StandardMaterial3D.new()
			metal.vertex_color_use_as_albedo=true
			metal.vertex_color_is_srgb=true
			metal.metallic=.24
			metal.roughness=.51
			metal.cull_mode=BaseMaterial3D.CULL_DISABLED
		brush=SurfaceTool.new()
		brush.begin(Mesh.PRIMITIVE_TRIANGLES)
		brush.set_material(metal)
		match role:
			"scout": _fan(Color("23a998"),-1)
			"guard": _plume()
			"stalker": _tusks()
			"shaman": _rack(Color("55dfbd"),false)
			"warden":
				if zone>=4: _rack(color,true,zone)
				else: _banner(zone,color)
		brush.index()
		meshes[key]=brush.commit()
		brush=null
	var rig: Skeleton3D = actor._rig
	var anchor := BoneAttachment3D.new()
	rig.add_child(anchor)
	anchor.bone_name="chest" if boss else "head"
	var piece := MeshInstance3D.new()
	piece.mesh=meshes[key]
	piece.transform=rig.get_bone_global_rest(anchor.bone_idx).affine_inverse()
	anchor.add_child(piece)

# Swept, tapered rings. A flattened cross-section doubles as a feather.
func _curve(path: Array, widths: Array, colors: Array, flat:=1.0, sides:=7) -> void:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var shades := PackedColorArray()
	var ref := Vector3.BACK
	for i in path.size():
		var p: Vector3 = path[i]
		var first := maxi(i-1,0)
		var last := mini(i+1,path.size()-1)
		var delta: Vector3 = path[last]-path[first]
		var axis := delta.normalized()
		if absf(axis.dot(ref))>.96: ref=Vector3.RIGHT
		var u := axis.cross(ref).normalized()
		ref=u.cross(axis).normalized()
		for j in sides:
			var a := TAU*j/sides
			var point := u*cos(a)+ref*sin(a)*flat
			var normal := u*cos(a)+ref*sin(a)/flat
			verts.append(p+point*widths[i])
			normals.append((normal-axis*(widths[last]-widths[first])/delta.length()).normalized())
			shades.append(colors[i])
	for i in range(1,path.size()):
		for j in sides:
			var a := (i-1)*sides+j
			var b := (i-1)*sides+(j+1)%sides
			for k in [a,a+sides,b,b,a+sides,b+sides]:
				brush.set_color(shades[k])
				brush.set_normal(normals[k])
				brush.add_vertex(verts[k])

func _fan(tint: Color, s: int) -> void:
	for i in 5:
		var root := Vector3(s*.138,1.91,.094-.025*i)
		var dest := root+Vector3(s*(.154+i*.052),.43-.066*i,-.192-i*.032)
		var center := root.lerp(dest,.48)+Vector3(s*.024,.043,.053)
		_curve([root,center,center.lerp(dest,.58),dest],
			[.018,.061,.036,.001],[ROOT,tint.darkened(.41),tint,BONE],.28,6)
		_curve([root,center,dest],[.008,.005,.001],[BRASS,BRASS,BONE])

func _plume() -> void:
	# A curved brass comb under a full red horsehair crest.
	_curve([Vector3(0,1.91,.214),Vector3(0,2.025,.148),Vector3(0,2.052,.005),Vector3(0,1.91,-.168)],
		[.032,.05,.058,.027],[IRON,BRASS,BRASS,IRON])
	for i in 14:
		var a := -.42+.144*i
		var root := Vector3(0,1.91,.094)+Vector3(0,cos(a),-sin(a))*.107
		var dest := root+Vector3(.026*sin(i*2.),cos(a),-sin(a))*(.298+.02*sin(i*7.))
		_curve([root,root.lerp(dest,.72),dest-Vector3(0,0,.076)],
			[.018,.061,.022],[Color("4e1519"),Color("c83121"),Color("fd9244")],.6,6)

func _tusks() -> void:
	for s in [-1,1]:
		_curve([Vector3(.12*s,1.914,.196),Vector3(.208*s,1.986,.212),
			Vector3(.303*s,2.091,.10),Vector3(.368*s,2.141,-.118),Vector3(.331*s,2.132,-.326)],
			[.057,.069,.056,.031,.001],[IRON,BRASS,IRON,Color("748aab"),BONE])
		_curve([Vector3(.174*s,1.761,.151),Vector3(.207*s,1.672,.243),Vector3(.211*s,1.631,.374)],
			[.035,.024,.002],[ROOT,BRASS,BONE])

func _rack(tint: Color, boss: bool, zone:=0) -> void:
	for s in [-1,1]:
		var start := Vector3(.195*s,1.53,-.147) if boss else Vector3(.121*s,1.92,.133)
		var mid := Vector3(.474*s,2.01,-.245) if boss else Vector3(.327*s,2.094,.056)
		var branches := 3
		if boss:
			mid+=Vector3((zone-6)*.036*s,(zone%2)*.123,.0)
			branches=zone-2
		var crown := mid+Vector3(.181*s,.158,-.074)
		var tip := crown+Vector3(-.031*s,.194,-.068)
		_curve([start,mid,crown,tip],[.047,.042,.026,.002],[ROOT,HORN,BONE,tint])
		for i in branches:
			var u := float(i)/(branches-1)
			var p := mid.lerp(crown,.9*u)
			var q := p+Vector3((-.093+.20*u)*s,.191+.094*u,.05+.096*u)
			if boss: q+=Vector3((u-.5)*s*.29,.14*sin(u*PI),.05)
			_curve([p,p.lerp(q,.55),q],[.035,.02,.002],[HORN,BONE,tint])
		_curve([crown,crown-Vector3.UP*.092,crown-Vector3.UP*.143,crown-Vector3.UP*.22],
			[.009,.007,.039,.001],[BRASS,BRASS,tint,tint.lightened(.75)],1.,5)

func _banner(zone: int, color: Color) -> void:
	for s in [-1,1]:
		var end := Vector3(s*(.45+zone*.036),2.21+.047*zone,-.33)
		_curve([Vector3(.19*s,1.4,-.14),end,end+Vector3(.054*s,.124,0.)],
			[.048,.033,.002],[ROOT,BRASS,BONE])
		for i in range(zone+2):
			var p := end-Vector3(.019*s,.061,.0)*i
			var q := p+Vector3(.235*s,-.056,-.124)
			_curve([p,q,q+Vector3(.06*s,-.13-.033*i,-.06)],
				[.023,.053,.001],[BRASS,color.darkened(.24) if i%2==0 else IRON,color],.38,6)
