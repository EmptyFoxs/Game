extends SceneTree
var g
var failures:=0
var checks:=0
func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("_go")
func _go():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://testfall_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	g.display16.adaptive=false
	g.quality=3
	g.display16.reset()
	g.tune_rendering()
	var w=g.wild
	var origin:=Vector2(-23.,-8.2)
	var tall=null
	var reduced=null
	for detail in [3,0,1,2,3]:
		g.quality=detail
		g.display16.reset()
		g.tune_rendering()
		w.enter(origin+Vector2(1.7,1.8).rotated(.41))
		var h=w.root.find_child("Hollow28",true,false)
		var water=w.root.find_child("Waterfall28",true,false)
		check(h and water and h.global_position==Vector3(-23.,0.,-8.2),"placed")
		check(water.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no shadow overdraw")
		check(h.material_override.get_shader_parameter("close_view")==bool(detail>=2),"level "+str(detail))
		var view=w.wander.grotto._view
		if detail>=2:
			if not tall:tall=h.mesh
			check(tall==h.mesh and tall!=reduced,"reused detailed")
		else:
			if not reduced:reduced=h.mesh
			check(reduced==h.mesh and tall!=reduced,"reused low")
		for i in 4:g.step(1./60.)
		check(h.material_override.get_shader_parameter("focus").distance_to(g.hero.position)<1.02,"focus on player")
		w.use()
		check(g.page=="wander28" and w.wander.scene==6,"bowls")
		check(not g.hero.visible,"hero hidden")
		check(h.material_override.get_shader_parameter("focus")==view.FAR,"focus during puzzle")
		w.climate._rain=.65
		view.tick(w,.0,false,false,2,3)
		check(h.material_override.get_shader_parameter("running"),"spout rain")
		check(h.material_override.get_shader_parameter("mechanism").is_equal_approx(Vector4(0.,0.,2./3.,.6)),"fill")
		for i in 53:view.tick(w,.016,true,false,0,4)
		check(water.material_override.get_shader_parameter("aperture")==1.,"open")
		check(h.material_override.get_shader_parameter("mechanism").is_equal_approx(Vector4(1.,0.,0.,0.)),"balance")
		view.tick(w,.9,true,true,0,4)
		check(h.material_override.get_shader_parameter("mechanism").is_equal_approx(Vector4(1.,1.,0.,0.)),"lid")
		g.command("wander28_back")
		g.hero.position=w.g.floor_pos(origin+Vector2(30.,4.))
		view.tick(w,.0,true,true,0,4)
		check(not h.material_override.get_shader_parameter("close_view"),"distance")
		w.stream(Vector2(368.,-192.),true)
		await process_frame
		await process_frame
		view.tick(w,0.,true,true)
		check(not is_instance_valid(h) and not is_instance_valid(water),"unloaded")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	print("FALLS28 ",checks," checks, failures ",failures)
	g.queue_free()
	await process_frame
	await process_frame
	quit(1 if failures>0 else 0)
