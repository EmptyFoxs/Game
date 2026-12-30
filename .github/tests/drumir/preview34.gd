extends SceneTree
var failed:=false

func _initialize():
	run.call_deferred()

func check(ok:bool,what:String):
	if ok:return
	failed=true
	push_error(what)

func run():
	var g=load("res://preview34/bridge.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sound.set_enabled(false)
	await process_frame
	check(g.page=="bridge34" and g.hero._job==0 and g.foes.size()==1 and g.foes[0].kind=="knight","duel entry")
	check(g.crossing_label.ends_with(str(ProjectSettings.get_setting("application/config/version")).get_slice("-",1).to_upper()),"HUD matches build")
	var center:Vector3=g.camera.position
	for i in range(1,7):
		g.command("look34")
		check(is_equal_approx(g.camera.fov,44. if i==3 else 32.),"lens for %d"%i)
		check(g.view34==i%6 and g.page=="bridge34","rotate views")
		check(g.camera.position.is_finite() and ((g.camera.position.distance_to(center)>.5)==(i<6)),"inspect view and restore")
	g.command("squad34")
	check(g.foes.size()==4 and g.foes.back().kind=="archer","squad")
	for i in 6:g.command("look34")
	check(g.view34==6 and g.view_title34()=="Лучник","bow view")
	g.command("squad34")
	check(g.foes.size()==3 and g.foes.all(func(f):return f.kind=="knight"),"melee formation")
	g.command("squad34")
	for i in 3:
		g.command("shadow34")
		check(g.sun.shadow_enabled==(i!=0),"shadow level")
	for i in 4:
		g.command("layers%d"%i)
		check(not g.parts34[i],"layer off")
		g.command("layers%d"%i)
		check(g.parts34[i],"layer on")
	for i in 3:g.command("look34")
	for i in 4:
		g.command("grade34")
		check(g.view_title34()==("Мельница" if g.detail_quality()>=2 else "Берег"),"river view name")
		check(g.detail_quality()==(6-i)%4,"quality %d"%i)
	g.command("sky34")
	check(g.bridge28._rain>.98,"rain")
	g.command("sky34")
	check(g.bridge28._light>.99 or g.sun.light_energy<.6,"night")
	g.command("sky34")
	check(g.bridge28._rain<.01,"day")
	g.command("fight34")
	check(is_equal_approx(g.camera.fov,32.),"restore lens before fight")
	check(g.view34==0 and g.camera.position.distance_to(center)<.5,"combat framing")
	var f=g.foes[0]
	var hit:=false
	for i in 180:
		if f.wind>0. and f.wind<=f.duration*.42 and g.state=="idle":g.action(1,Vector2.UP)
		g.step(1./60.)
		for e in g.effects:
			if e.type=="clash34":hit=true
		if hit:break
	check(hit and g.hp==g.max_hp,"real shield contact")
	g.command("pause")
	await process_frame
	check(g.page=="bridge34" and g.foes.size()==1 and g.hp==g.max_hp,"clean replay")
	g.command("fight34")
	g.hp=0.
	for i in 85:
		if g.page=="":g.step(1./60.)
	check(g.page=="bridge34" and g.hp==g.max_hp,"defeat")
	g.command("fight34")
	g.foes[0].dead=true
	for i in 80:
		if g.page=="":g.step(1./60.)
	check(g.page=="bridge34" and g.result34=="Мост удержан" and g.stage==1,"victory")
	g.queue_free()
	await process_frame
	print("PREVIEW34 ", "FAIL" if failed else "PASS")
	quit(int(failed))
