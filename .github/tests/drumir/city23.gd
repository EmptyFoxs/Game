extends SceneTree

var g
var town
var t
var fails:=0
var checks:=0
var before:=0
var count:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(valid,msg:String):
	checks+=1
	if valid:return
	fails+=1
	if fails<12:printerr("CITY23 ",t.index," ",msg)

func paths():
	check(town.can_stand(town.START,.42),"spawn")
	check(town.walkers.size()==4,"crowd routes")
	check(town.clear(Vector2(3.,0),Vector2(23.,0),.42),"east street")
	for key in town.SPOTS:
		var path:PackedVector2Array=town.path_between(town.START,town.SPOTS[key],true)
		check(path.size()>0,"path to "+key)
		if path.is_empty():continue
		check(path[-1].distance_to(town.SPOTS[key])<1.9,"approach "+key)
		for j in range(1,path.size()):
			check(town.clear(path[j-1],path[j],.345),"collision on path to "+key)
	for i in range(before,town.root.solids.size()):
		var spot:Rect2=town.root.solids[i]
		for j in i:check(not spot.intersects(town.root.solids[j]),"scenery overlap "+str(spot))
		check(not town.can_stand(spot.get_center(),.345),"solid "+str(spot))

func mesh(key:String):
	var obj=town.root.get_node_or_null(key)
	check(is_instance_valid(obj),"missing "+key)
	if obj==null:return 0
	check(obj.material_override==town.root.material,"native shader "+key)
	check(obj.mesh.get_surface_count()==1,"single draw "+key)
	var indices:int=obj.mesh.surface_get_array_index_len(0)
	check(indices>0 and indices<100000,"mesh budget "+key+" "+str(indices))
	var bounds:AABB=obj.get_aabb()
	if key.ends_with("Lights"):check(bounds.position.y>=2.,"headroom "+key)
	else:
		var footprint:=Rect2(Vector2(bounds.position.x+obj.position.x,bounds.position.z+obj.position.z),Vector2(bounds.size.x,bounds.size.z))
		var fits:=false
		for j in range(before,town.root.solids.size()):
			if town.root.solids[j].grow(.12).encloses(footprint):fits=true
		check(fits,"footprint of "+key+" "+str(footprint))
	count+=indices/3
	return indices

func capture(label:String,at:Vector2):
	var folder:=OS.get_environment("CAPTURE")
	if folder.is_empty() or DisplayServer.get_name()=="headless":return
	g.hero.position=g.floor_pos(at)
	town.root.set_focus(at)
	g.update_camera(1.)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder+"/city23_"+label+".png")

func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://city23-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	t=g.trail
	town=g.town
	await process_frame
	t.fresh()
	town.set_area(true)
	before=town.root.solids.size()
	check(town.root.get_meta("sights23").is_empty(),"new city")
	paths()
	t.decisions[0]=0
	town.set_area(true)
	check(not town.root.has_node("ShiftLights"),"no unclaimed changes")
	t.index=1
	town.set_area(true)
	mesh("ShiftLights")
	check(not town.root.has_node("SeizedWagon"),"no early cart")
	check(town.root.solids.size()==before,"lights overhead")
	var ticket=town.root
	town.set_area(true)
	check(town.root==ticket,"reentry idempotent")
	g.notice_time=1.
	town.CityReturns.observe(ticket,g,town.START)
	check(ticket.get_meta("sights23").size()==1,"quest notice protected")
	g.notice_time=0.
	town.CityReturns.observe(ticket,g,town.START)
	check(ticket.get_meta("sights23").is_empty() and g.notice_time>0.,"once per visit")
	var variants:=[]
	for outcome in 3:
		for i in 12:t.decisions[i]=outcome%2
		t.decisions[11]=int(outcome>0)
		t.decisions[10]=int(outcome==2)
		t.living.trial=1+outcome%2
		t.living.drainage=1+outcome%2
		t.living.oath=1
		t.index=12
		town.set_area(true)
		check(t.living.ending(t)==outcome,"fixture")
		paths()
		check(town.root.get_meta("sights23").size()==5,"five stops")
		for sight in town.root.get_meta("sights23"):
			var width:float=g.hud.BODY.get_string_size(sight[1],HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
			check(width<=451.,"caption too long "+sight[1])
		count=0
		for key in ["ShiftLights","FamilyLights","RestingHelmets","SeizedWagon"]:
			mesh(key)
		var n=mesh("GuardRelics")
		check(not n in variants,"different endings")
		variants.append(n)
		print("City variant ",outcome," tris=",count)
		check(town.root.solids.size()==before+3,"three footprints")
		await capture("watch"+str(outcome),Vector2(15,.5))
		if outcome==2:
			await capture("market",Vector2(11.,.85))
			await capture("forge",Vector2(-6,8))
			await capture("temple",Vector2(0,-5))
		await process_frame
	t.records[0]=t.snapshot()
	t.route=1
	t.index=36
	town.set_area(false)
	town.set_area(true)
	check(town.root.has_node("GuardRelics"),"retained on another campaign route")
	t.fresh()
	town.set_area(true)
	check(not town.root.has_node("GuardRelics") and town.root.solids.size()==before,"no profile leak")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	await process_frame
	print("CITY23 checks=",checks," failures=",fails)
	quit(int(fails>0))
