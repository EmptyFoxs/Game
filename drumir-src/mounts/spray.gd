extends MultiMeshInstance3D

# All rings and droplets share a mesh and use the simulation clock. Once
# emitted, the water stays behind in world space even if the ship turns.
const CAP:=28
const LIFE:=.78
const WATER:=-.08
var material:=ShaderMaterial.new()
var clock:=0.
var previous:=PackedVector3Array()
var expiry:=PackedFloat32Array()
var run:=0.
var stamps:=0
var oars:=0
var coast
var retro:=false
var light:=Vector3.ONE

func set_water(data,quality:int,tint=null):
	coast=data
	if retro!=(quality==0):
		retro=quality==0
		material.set_shader_parameter("retro",retro)
	if tint is Vector3 and light!=tint:
		light=tint
		material.set_shader_parameter("sea_light",light)

func setup(parent:Node3D):
	name="Spray"
	parent.add_child(self)
	top_level=true
	global_transform=Transform3D.IDENTITY
	extra_cull_margin=2.
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var vertices:=PackedVector3Array()
	var uvs:=PackedVector2Array()
	for i in 7:
		for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,-1),Vector2(1,1),Vector2(-1,1)]:
			vertices.append(Vector3(corner.x,i*.1,corner.y))
			uvs.append(corner)
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=vertices
	data[Mesh.ARRAY_TEX_UV]=uvs
	var shape:=ArrayMesh.new()
	shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	material.shader=preload("res://mounts/spray.gdshader")
	material_override=material
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data=true
	multimesh.mesh=shape
	multimesh.instance_count=CAP
	expiry.resize(CAP)
	reset()

func reset():
	previous.clear()
	expiry.fill(0.)
	clock=0.
	run=0.
	stamps=0
	oars=0
	multimesh.visible_instance_count=0

# A ring grows to .74 m. The longest drop travels .79 m. Skip
# contacts within a circumscribed dry margin, including diagonal banks.
func _shed(at:Vector2,dir:Vector2,power:float,ring:float)->bool:
	if coast!=null:
		if coast.land(at):return false
		for i in 8:
			if coast.land(at+Vector2.from_angle(i*TAU/8.)*.94):return false
	var slot:=stamps%CAP
	var basis:=Basis(Vector3.UP,atan2(dir.x,dir.y))
	var mark:=Transform3D(basis,Vector3(at.x,WATER+.017,at.y))
	multimesh.set_instance_transform(slot,mark)
	multimesh.set_instance_custom_data(slot,Color(fposmod(clock,8.),power,fposmod(.618*stamps,1.),ring))
	expiry[slot]=clock+LIFE
	stamps+=1
	multimesh.visible_instance_count=mini(CAP,stamps)
	return true

func advance(g,vessel,dt:float,pos:Vector2,distance:float,forward:Vector2):
	if dt<=0.:
		reset()
		return
	clock+=dt
	var live:=false
	for i in multimesh.visible_instance_count:
		if expiry[i]<=0.:continue
		if expiry[i]>clock:live=true
		else:
			expiry[i]=0.
			multimesh.set_instance_custom_data(i,Color(0,0,0,0))
	if not live:multimesh.visible_instance_count=0
	var right:=Vector2(-forward.y,forward.x)
	# Intersect the actual path of each blade with the visible water
	# plane. Hull heave and banking can put one blade in first.
	for i in 2:
		var side:=1. if i else -1.
		var tip:Vector3=vessel.sweeps[i].global_transform*Vector3(1.19*side,0.,0.)
		if i>=previous.size():
			previous.append(tip)
			continue
		var prev:=previous[i]
		previous[i]=tip
		if vessel.force<.18 or (tip.y<WATER)==(prev.y<WATER):continue
		var contact:Vector2=g.xz(prev.lerp(tip,(WATER-prev.y)/(tip.y-prev.y)))
		if coast==null and g.wild.data.land(contact):continue
		var power:=clampf(absf(tip.y-prev.y)/dt*.32,.36,1.)
		if _shed(contact,right*side-forward*.52,power,1.):oars+=1
	# A fast bow sheds a pair of small fans per metre, with the larger
	# fan on the loaded side in a turn. Low-detail mode keeps oars only.
	if g.detail_quality()>0 and vessel.force>.5 and distance/dt>3.5:
		run+=distance
		if run>=1.05:
			run=fposmod(run,1.05)
			for side in [-1.,1.]:
				var bow:Vector2=pos+forward*vessel.LENGTH[vessel.hull]*.68+right*side*vessel.BEAM[vessel.hull]*.68
				if coast==null and g.wild.data.land(bow):continue
				var power:float=vessel.force*(.49+.15*vessel.steering*side)
				_shed(bow,right*side-forward*.72,power,.24)
	if multimesh.visible_instance_count>0:material.set_shader_parameter("clock",fposmod(clock,8.))
