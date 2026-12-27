extends "wander28.gd"

const Scenery=preload("res://wild/scenery.gd")
const Pier=preload("res://wander28/pier.gd")
const Deck=preload("res://wander28/pier_deck.gd")

func ribbon(section:Node3D)->Array:
	var edge:=section.get_node_or_null("Foreshore") as MeshInstance3D
	verify(edge!=null,"surf on the bank")
	if edge==null:return []
	verify(edge.material_override==w.sea.style,"one material for sea and shore")
	verify(edge.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no additional shadow pass")
	verify(edge.mesh.get_surface_count()==1,"a single foreshore batch")
	var data:=edge.mesh.surface_get_arrays(0)
	var uv:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
	var xyz:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var ids:PackedInt32Array=data[Mesh.ARRAY_INDEX]
	var samples:={}
	var valid:=true
	for vertex in ids:
		var weight:=uv[vertex].x
		valid=valid and weight>=0. and weight<=1. and uv[vertex].y<-.5
		valid=valid and xyz[vertex].y>w.sea.ocean.position.y and xyz[vertex].y<0.
		samples[weight]=true
	verify(valid and samples.size()>=3,"graded shoreline above deep water")
	return data

func shared_edges():
	# A round island centred exactly on a four-cell corner. Generate in
	# reverse order to exercise the survey halo independently on both axes.
	var tiles:={}
	var coast:=Scenery.new()
	coast.surf=w.sea.style
	coast.is_land=func(at:Vector2):return at.distance_to(Vector2(24,24))<12.
	for k in [Vector2i.ONE,Vector2i.DOWN,Vector2i.RIGHT,Vector2i.ZERO]:
		var section:=Node3D.new()
		coast._world=Vector2(k)*48.
		coast._survey()
		coast._tideline(section)
		var data:=ribbon(section)
		if not data.is_empty():tiles[k]=data[Mesh.ARRAY_TEX_UV]
		section.free()
	if tiles.size()!=4:return
	for i in 25:
		for n in 2:
			verify(tiles[Vector2i(0,n)][25*i+24]==tiles[Vector2i(1,n)][25*i],"west/east foam seam")
			verify(tiles[Vector2i(n,0)][600+i]==tiles[Vector2i(n,1)][i],"north/south foam seam")
	for dry in [false,true]:
		var empty:=Node3D.new()
		coast.is_land=func(_at:Vector2):return dry
		coast._survey()
		coast._tideline(empty)
		verify(empty.get_child_count()==0,"no surf batch off the coast")
		empty.free()

func run():
	path="user://surf28_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.display16.adaptive=false
	g.muted=true
	await press("world_open")
	w.enter(Pier.POS[0])
	await process_frame
	tick(4)
	var mat:ShaderMaterial=w.sea.style
	# Setting a material parameter alone does not verify that the shader
	# declares it. Ask Godot to parse its uniform list even on CI headless.
	var inputs:={}
	for u in mat.shader.get_shader_uniform_list():inputs[u.name]=u.type
	for key in ["surface_detail","pier_center","storm","sea_light","grain","to_boat"]:
		verify(inputs.has(key),"ocean shader input "+key)
	verify(w.sea.ocean.material_override==mat and mat.get_shader_parameter("grain")==w.scenery.grain(),"shared noise and light")
	var original:Node3D=w.chunks[w.cell(Pier.ORIGIN)].root
	var serial:=original.get_instance_id()
	ribbon(original)
	var here:Vector3=a.pier.deck._base.global_position
	var centre:=Vector2(here.x,here.z)
	verify(centre.is_equal_approx(Pier.ORIGIN+Vector2(Deck.OFFSET.x,Deck.OFFSET.z)),"deck reference frame")
	var axis=mat.get_shader_parameter("pier_center")
	verify(axis is Vector2 and axis.is_equal_approx(centre),"wake registration at actual deck")
	var wet:=0
	for x in [Deck.Timber.WEST,-1.07,1.07,Deck.Timber.EAST]:
		for z in [-.80,.80]:
			if not w.data.land(centre+Vector2(x,z)):wet+=1
	verify(wet==8,"water reaches all eight piles")
	shared_edges()
	var low:=1.
	var high:=0.
	for detail in 4:
		g.quality=detail
		for clock in [0.,31.,67.,117.,142.,167.]:
			w.travel_time=clock
			w.climate._forecast(.125,true)
			var storm:float=mat.get_shader_parameter("storm")
			low=minf(storm,low)
			high=maxf(storm,high)
			verify(mat.get_shader_parameter("surface_detail")==detail,"quality switch "+str(detail))
			verify(is_equal_approx(storm,w.climate._rain+.69*w.climate._snow),"roughness follows weather")
	verify(high-low>.05,"different sea conditions")
	w.enter(Vector2(-420,16))
	await process_frame
	tick(4)
	verify(w.sail() and not w.chunks.has(w.cell(Pier.ORIGIN)),"sail offshore")
	verify(w.sea.style==mat and mat.get_shader_parameter("pier_center")==axis,"current anchored to coast")
	w.enter(Pier.POS[0])
	await process_frame
	verify(not w.sail() and w.chunks[w.cell(Pier.ORIGIN)].root.get_instance_id()!=serial,"reloaded coast")
	ribbon(w.chunks[w.cell(Pier.ORIGIN)].root)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("SURF28 ",checks," checks, wet piles ",wet,", weather ",low,"..",high,", failures ",failures)
	quit(int(not failures.is_empty()))
