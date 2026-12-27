extends SceneTree

const Scenery=preload("res://wild/scenery.gd")
const Arcade=preload("res://biome28/arcade.gd")
const Trim=preload("res://craft24/trim.gd")
var checks:=0
var failures:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("_run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(label)

func validate(mesh:Mesh,label:String):
	check(mesh.get_surface_count()==1,label+" draw")
	var data:=mesh.surface_get_arrays(0)
	var xyz:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
	var uv:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
	var valid:=true
	for i in xyz.size():
		if not xyz[i].is_finite() or not normals[i].is_normalized() or not uv[i].is_finite():
			valid=false
			break
	check(valid,label+" finite vertices, normals and UV")
	if data[Mesh.ARRAY_INDEX]==null:
		check(xyz.size()%3==0,label+" unindexed faces")
		return
	var index:PackedInt32Array=data[Mesh.ARRAY_INDEX]
	if index.is_empty():return
	for i in index:
		if i<0 or i>=xyz.size():
			valid=false
			break
	check(valid and index.size()%3==0,label+" indices")

func forest():
	var land:=Scenery.new()
	var tile:=Node3D.new()
	var original:=land.build(4,72385,tile,false,[])
	var cache:={}
	var chunks:={0:{"root":tile}}
	for tier in [0,2,3,1,3,0]:
		land.quality=tier
		land.update_detail(chunks)
		for key:String in ["Brush","Meadow"]:
			var patch:MultiMeshInstance3D=tile.get_node(key)
			var model:=patch.multimesh.mesh
			validate(model,key)
			check(patch.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,key+" no extra shadows")
			var id:=key+str(tier if tier>=2 else 0)
			if id in cache:check(cache[id]==model,id+" cached")
			else:cache[id]=model
			if tier<2:
				check(not model.has_meta("detail24"),id+" original LOD")
			else:
				var count:int=model.surface_get_array_index_len(0)/3
				check(model.get_meta("far24")<count and count<=425,id+" LOD budget")
				check(model.get_meta("detail24")==tier,id+" tier changes")
		if tier<2:continue
		var second:=Node3D.new()
		check(original==land.build(4,72385,second,false,[]),"same collision map")
		for key:String in ["Brush","Meadow"]:
			check(tile.get_node(key).multimesh.mesh==second.get_node(key).multimesh.mesh,"shared "+key)
		second.free()
	land.quality=3
	land.update_detail(chunks)
	var birch:MultiMeshInstance3D=tile.get_node("Birch")
	check(birch.material_override.get_shader_parameter("birch28"),"paper bark")
	check(not tile.get_node("Spruce").material_override.get_shader_parameter("birch28"),"fir bark")
	validate(birch.multimesh.mesh,"birch")
	var mat:ShaderMaterial=tile.get_node("Brush").material_override
	land.passage28(Vector2(50,9),0.)
	land.passage28(Vector2(51,9),.033)
	var wake:Vector4=mat.get_shader_parameter("walker28")
	check(wake.x==51. and wake.z>50. and wake.z<51.,"recovering grass")
	for i in 45:land.passage28(Vector2(51,9),.033)
	wake=mat.get_shader_parameter("walker28")
	check(is_equal_approx(wake.z,51.),"recovered")
	land.passage28(Vector2(-600,-140),.05)
	check(mat.get_shader_parameter("walker28")==Vector4(-600,-140,-600,-140),"no phantom trails after load")
	land.weather28(2.)
	check(mat.get_shader_parameter("wet28")==1.,"storm clamp")
	var shadow:=Node3D.new()
	land.build(6,9296,shadow,false,[],15)
	validate(shadow.get_node("Field_willow").multimesh.mesh,"willow")
	check(shadow.get_node("Field_fir").material_override.get_shader_parameter("grove28"),"fir sways")
	check(shadow.get_node("Field_fir").material_override.get_shader_parameter("wet28")==1.,"streamed materials inherit rainfall")
	land.weather28(0.)
	check(shadow.get_node("Field_fir").material_override.get_shader_parameter("wet28")==0.,"recovered after rain")
	shadow.free()
	tile.free()

func gateway():
	for q in [2,3]:
		var old:=Trim.new().build("gate",null,q)
		var fresh:=Arcade.new().build("gate",null,q)
		validate(fresh,"east gate")
		var before:int=old.surface_get_array_index_len(0)/3
		var now:int=fresh.surface_get_array_index_len(0)/3
		check(now>before+2300 and now<32000,"gate geometry budget")
		var verts:PackedVector3Array=fresh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var floor_count:=0
		for i in range(old.surface_get_array_len(0),verts.size()):
			var p:=verts[i]
			if Vector2(p.x-14.03,p.z).length()<1.85 and p.y<.05:floor_count+=1
		check(floor_count>360,"boat mosaic by the entrance")
		print("GATE28 ",q," tiers ",before," -> ",now," triangles")

func _run():
	forest()
	gateway()
	print("BIOME28 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
