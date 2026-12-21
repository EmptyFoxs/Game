extends SceneTree
# Exercise the live skinned models, including the extra surface on stowed weapons.
const Actor=preload("res://actors/actor.gd")
const DT:=1./60.
var checks:=0
var failures:=0
var designs:={}
var hero:Actor

func _initialize():
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)

func model(label:String):
	var detail:=hero._detail
	check(detail.skin==hero._parts[0].skin and detail.mesh.get_surface_count()==1,label+" shared skin")
	var arrays:=detail.mesh.surface_get_arrays(0)
	var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var joints:PackedInt32Array=arrays[Mesh.ARRAY_BONES]
	var valid:=joints.size()==vertices.size()*4
	for i in vertices.size():
		valid=valid and vertices[i].is_finite() and joints[4*i]>=0 and joints[4*i]<detail.skin.get_bind_count()
	check(valid,label+" weights")
	var geometry=hash(vertices)
	check(not designs.has(geometry),label+" silhouette")
	designs[geometry]=label
	var faces:int=arrays[Mesh.ARRAY_INDEX].size()/3
	check(faces>100 and faces<(3000 if hero._job>=0 else 600),label+" triangle count "+str(faces))

func walk(speed:float,hz:int)->int:
	var contacts:=0
	for frame in hz*2:
		hero.position-=hero.basis.z*speed/hz
		hero.pose(1./hz,"run",0.)
		if hero.stepped:contacts+=1
	return contacts

func slope(p:Vector2)->float:
	return .21*p.x+.08*p.y

func test_motion(label:String):
	var slow:=walk(1.35,60)
	check(hero._walking and slow>2 and slow<7,label+" walking")
	var fast:=walk(4.45,60)
	check(hero._clip=="Running_A" and fast>slow and fast<10,label+" running")
	for frame in 13:
		hero.rotation.y+=.081
		hero.position-=hero.basis.z*4.45*DT
		hero.pose(DT,"run",0.)
	check(hero._turn>.45,label+" cornering")
	hero.pose(DT,"run",0.)
	check(hero._stop>0. and hero._state=="idle" and not hero.stepped,label+" blocked")
	hero.rotation.y=0.
	hero.ground_height=slope
	for frame in 36:hero.pose(DT,"idle",0.)
	check(hero._stop==0. and hero._gait_weight==0. and absf(hero._turn)<.005,label+" stopped")
	check(hero._slope.x<-.18 and hero._slope.y<-.06,label+" support plane")
	for leg in hero._legs:
		var ankle:=hero._rig.get_bone_global_pose(leg[2]).origin
		var expected:=.119+hero._slope.dot(Vector2(ankle.x,ankle.z))
		check(absf(expected-ankle.y)<.035,label+" planted ankle "+str(ankle.y-expected))
	hero.ground_height=Callable()
	hero.react_to_hit(true)
	hero.pose(DT,"hit",.06)
	check(hero._strength>.25,label+" heavy impact")
	for chain in 3:
		hero.pose(DT,"attack",.56,chain,hero._job==1)
		check(hero.cast_origin().is_finite() and hero.blade_points()[1].is_finite(),label+" weapon")
	for riding in [true,false]:
		hero.sit(DT,Transform3D.IDENTITY,riding,.1,.8)
		check(hero._rig.get_bone_pose_scale(hero._sword).x<.001 and not hero.stepped,label+" stowed")
		hero.pose(DT,"idle",0.)
		check(hero._rig.get_bone_pose_scale(hero._sword).x>.9,label+" restored")

func run():
	hero=Actor.new()
	root.add_child(hero)
	hero.setup("hero")
	for job in 3:
		for race in 3:
			var label:="%s/%d"%[Actor.PROFESSIONS[job],race]
			hero.outfit(race,job,0)
			model(label)
			var same:=hero._detail.mesh
			hero.outfit(race,job,2)
			check(hero._detail.mesh==same and hero._metalwork.get_shader_parameter("cloth")==Actor.CLOTH[2],label+" dye")
			test_motion(label)
	var counts:=[]
	for hz in [30,60,120]:
		hero.pose(0.,"idle",0.)
		counts.append(walk(4.45,hz))
	check(counts.max()-counts.min()<=1,"frame independent contacts")
	for kind in ["archer","boss","hermit","knight"]:
		hero.setup(kind)
		model(kind)
	hero.free()
	print("REGALIA %d checks, %d failures"%[checks,failures])
	quit(int(failures>0))
