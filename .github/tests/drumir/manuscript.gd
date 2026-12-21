extends SceneTree

# Book landmarks must not silently replace a functioning entrance or add
# invisible obstacles. Low masonry is confined to the existing foundations.
const Streets=preload("res://districts/streets.gd")
const Plans=preload("res://districts/plans.gd")
const Cities=[0,3,14,16,18,35]
var seen:={}
var checks:=0
var errors:=0
var peak:=0
var streets:=Streets.new()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("_test")

func check(condition:bool,description:String):
	checks+=1
	if not condition:
		errors+=1
		push_error(description)

func _inspect(region:int):
	var scene:=Node3D.new()
	root.add_child(scene)
	var city:=streets.city(scene,region)
	var label:="Region %d "%region
	check(scene.has_node("Monuments")==Cities.has(region),label+"selected square")
	check(scene.has_node("SkyWards")==(region==0),label+"protective shields")
	check(scene.has_node("PortalPulse")==(region==16),label+"teleportation wave")
	if region not in Cities or not scene.has_node("Monuments"):
		scene.free()
		return
	var node:MeshInstance3D=scene.get_node("Monuments")
	var m:=node.mesh
	var vertices:PackedVector3Array=m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var signature:=hash(vertices)
	check(not seen.has(signature),label+"unique geometry")
	seen[signature]=true
	check(node.material_override==scene.get_node("Landmark").material_override,label+"camera cutaway")
	check(m.get_surface_count()==1 and m.get_aabb().size.is_finite(),label+"single surface")
	check(m.get_aabb().end.y>3.5,label+"arrival silhouette")
	check(is_equal_approx(node.rotation.y,city.axis),label+"aligned with avenue")
	var faces:=int(m.surface_get_array_index_len(0)/3)
	if region in [0,16]:
		var effect:MeshInstance3D=scene.get_node("SkyWards" if region==0 else "PortalPulse")
		check(effect.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,label+"no transparent shadows")
		check(effect.material_override is ShaderMaterial,label+"animated effect")
		faces+=int(effect.mesh.surface_get_array_index_len(0)/3)
	peak=maxi(peak,faces)
	check(faces<10500,label+"plaza geometry budget")
	var half:float=Plans.PLANS[region][3]
	var overhang:=0.
	for v in vertices:
		if v.y<.154 or v.y>2.069:continue
		var q:=Vector2(absf(v.x),v.z)
		if maxf(q.x,absf(q.y))<1.231:continue
		var offset:=q-Vector2(half,-.6)
		overhang=maxf(overhang,maxf(absf(offset.x),absf(offset.y))-.985)
	check(overhang<.346,label+"low structures overhang piers by "+str(overhang))
	check(city.sites.size()==19,label+"original routes")
	scene.free()

func _test():
	for region in Plans.PLANS.size():_inspect(region)
	check(seen.size()==Cities.size(),"six distinct monument meshes")
	print("Manuscript: ",seen.size()," book squares, peak ",peak," added square triangles, ",checks," checks, ",errors," failures")
	quit(int(errors>0))
