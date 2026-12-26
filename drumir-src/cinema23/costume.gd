extends RefCounted
## The town rigs have identical bind names. Replace only the closed hands
## holding the shield, spear or warrant. The loose helmet follows the wrists.
const Civilian=preload("res://folk/courier.glb")

static func free_hands(body,visor:bool):
	var worn:MeshInstance3D=body.find_child("Attire",true,false)
	body.sculpt24.person(worn,body._look24,0)
	body.sculpt24.clear()
	var civilian:=Civilian.instantiate()
	var donor:MeshInstance3D=civilian.find_child("Attire",true,false)
	var garment:=ArrayMesh.new()
	for src:MeshInstance3D in [worn,donor]:
		var replace:=[]
		for k in src.skin.get_bind_count():
			var name:=src.skin.get_bind_name(k)
			if name in [&"handL",&"handR"] or (visor and name==&"head"):replace.append(k)
		for i in src.mesh.get_surface_count():
			var data:=src.mesh.surface_get_arrays(i)
			var bones:PackedInt32Array=data[Mesh.ARRAY_BONES]
			var indices:PackedInt32Array=data[Mesh.ARRAY_INDEX]
			var chosen:=PackedInt32Array()
			for j in range(0,indices.size(),3):
				var extra:bool=bones[indices[j]*4] in replace
				if extra!=(src==donor):continue
				chosen.append(indices[j])
				chosen.append(indices[j+1])
				chosen.append(indices[j+2])
			if chosen.is_empty():continue
			data[Mesh.ARRAY_INDEX]=chosen
			garment.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
			var mat:=src.mesh.surface_get_material(i)
			if src==donor:
				mat=mat.duplicate()
				var fabric:StandardMaterial3D=worn.mesh.surface_get_material(i)
				mat.albedo_texture=fabric.albedo_texture
				mat.normal_enabled=true
				mat.normal_texture=fabric.normal_texture
				mat.normal_scale=fabric.normal_scale
			garment.surface_set_material(garment.get_surface_count()-1,mat)
	worn.mesh=garment
	civilian.free()
	body._look24=body.role+("_visor" if visor else "_free")
	body.refit_sculpt24()

static func socket(body,slot:int,offset:Vector3)->Vector3:
	var bone:int=body._bones[slot]
	var pose:Transform3D=body._rig.get_bone_global_pose(bone)
	return body.to_local(body._rig.to_global(pose*offset))

static func grip(body)->Vector3:
	var r:=socket(body,4,Vector3(-.015,-.241,.12))
	var l:=socket(body,6,Vector3(.015,-.241,.12))
	return body.to_global((r+l)*.5)
