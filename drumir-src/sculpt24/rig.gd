extends RefCounted
## Immutable surfaces are shared across all districts and cutscenes. Every
## frame is driven by the owner's existing Skeleton3D, including hit pauses.
const Builder=preload("res://sculpt24/person.gd")
const Foes28=preload("res://foe28/hyena.gd")
const FINISH=preload("res://sculpt24/fibre.gdshader")
static var meshes:={}
static var outfits:={}
static var fabric:={}
static var field_fabric:={}
var expression:=preload("res://folk/expression28.gd").new()
var detail:MeshInstance3D
var tier:=-1
var variant:=""
var source:MeshInstance3D
var original:ArrayMesh

func clear():
	if is_instance_valid(detail):detail.free()
	detail=null
	variant=""
	source=null
	original=null
	tier=-1

func _coat(garment:ArrayMesh,skin:Skin,kind:String)->ArrayMesh:
	# Retain the original sleeves, tools and UVs but entirely replace the old
	# angular head. Never edit a shared imported mesh or reorder a surface.
	if outfits.has(kind):return outfits[kind]
	var slot:=-1
	for i in skin.get_bind_count():
		if skin.get_bind_name(i)==&"head":slot=i
	if slot<0:return garment
	var out:=ArrayMesh.new()
	for i in garment.get_surface_count():
		var a:=garment.surface_get_arrays(i)
		var face:PackedInt32Array=a[Mesh.ARRAY_INDEX]
		var joints:PackedInt32Array=a[Mesh.ARRAY_BONES]
		var keep:=PackedInt32Array()
		for j in range(0,face.size(),3):
			if joints[4*face[j]]==slot:continue
			keep.append(face[j])
			keep.append(face[j+1])
			keep.append(face[j+2])
		if keep.is_empty():return garment
		a[Mesh.ARRAY_INDEX]=keep
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		out.surface_set_name(i,garment.surface_get_name(i))
		out.surface_set_material(i,garment.surface_get_material(i))
	outfits[kind]=out
	return out

func _wear(item:MeshInstance3D,level:int,key:String):
	if not is_instance_valid(detail):
		detail=MeshInstance3D.new()
		detail.name="Silhouette24"
		detail.skin=item.skin
		detail.skeleton=item.skeleton
		detail.transform=item.transform
		item.get_parent().add_child(detail)
	detail.mesh=meshes[key]
	detail.material_overlay=item.material_overlay
	var material:ShaderMaterial
	if fabric.has(level):material=fabric[level]
	else:
		material=ShaderMaterial.new()
		material.shader=FINISH
		material.set_shader_parameter("toolmarks33",preload("res://actors/tempered.png"))
		material.set_shader_parameter("precise",level==3)
		fabric[level]=material
	detail.material_override=material
	tier=level
	variant=key

func person(item:MeshInstance3D,kind:String,level:int):
	if not is_instance_valid(item):return
	if not is_instance_valid(source):
		source=item
		original=item.mesh
	if level<2:
		if is_instance_valid(detail):
			source.mesh=original
			clear()
		return
	var key:="folk/"+kind+str(level)
	if key==variant:return
	var portrait:=expression.equip(item,kind)
	if not meshes.has(key):
		var look:="mason" if kind.ends_with("_visor") else kind.trim_suffix("_free")
		meshes[key]=Builder.new().citizen(portrait,look,level==3,kind!=look)
	source.mesh=_coat(original,source.skin,kind)
	_wear(item,level,key)
	detail.skin=portrait
	if item.material_override:detail.material_override=item.material_override

func actor(a,level:int):
	if a._race<0 or not is_instance_valid(a._detail):return
	if a._loadout in ["knight","archer","boss"]:Foes28.refit28(a,level)
	if level<2:
		if is_instance_valid(detail):
			a._parts.erase(detail)
			clear()
		return
	var item:MeshInstance3D=a._parts[0]
	# Keep variation bounded and independent of actor race or spawn order.
	var style:int=clampi(int(a.get_meta(&"style34",0)),0,2) if a._loadout=="knight" else a._race
	var bare:bool=a._loadout=="hero" and a.get_meta(&"bare34",false)
	var guide:bool=a._loadout=="archer" and item.has_meta(&"guide34")
	var key:String=a._loadout+str(style)+"/"+str(level)+("/aren" if bare else "")
	if guide:key+="/guide"
	if key==variant:return
	if not meshes.has(key):
		var cutter=Foes28 if a._loadout in ["knight","archer","boss"] else Builder
		if a._job>=0:cutter=preload("res://tailor28/trim.gd")
		var pattern=cutter.new()
		if guide:pattern.guide34=true
		if bare:
			pattern=preload("res://forge34/guard.gd").new()
			pattern.bare34=true
		meshes[key]=pattern.knight(item.skin,a._loadout,style,level==3)
	_wear(item,level,key)
	if not detail in a._parts:a._parts.append(detail)
	if a._job>=0:
		detail.material_override=detail.material_override.duplicate()
		if a._loadout=="hero":detail.material_override.set_shader_parameter("field34",1)
		detail.material_override.set_shader_parameter("dye",a._garb.Cloth.albedo_color)
		detail.material_override.set_shader_parameter("plate",a._garb.Plate.albedo_color)
	elif a._loadout in ["knight","archer"]:
		# Shared by all three shield designs. Never tint the citizen material.
		var field_key:int=level*10+(2 if a._loadout=="knight" else 3)
		if not field_fabric.has(field_key):
			var hide:ShaderMaterial=detail.material_override.duplicate()
			hide.set_shader_parameter("field34",field_key%10)
			field_fabric[field_key]=hide
		detail.material_override=field_fabric[field_key]
	elif a._loadout=="hermit":
		detail.visibility_range_end=34. if level==3 else 28.
		detail.visibility_range_end_margin=2.
