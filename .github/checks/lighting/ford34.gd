extends SceneTree

# Hold a real shield contact, then capture the live preview and trail.
# No angle, shadow, colour or exposure override in any of the menu views.
func _initialize():run.call_deferred()

func run():
	var g=load("res://preview34/bridge.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sound.set_enabled(false)
	await process_frame
	g.command("fight34")
	g.hud.hide()
	var f=g.foes[0]
	var count:=0
	for i in 155:
		if f.wind>0. and f.wind<=f.duration*.42 and g.state=="idle":g.action(1,Vector2.UP)
		g.step(1./60.)
		if f.get("connected",false):
			count+=1
			if count==7:break
	if count!=7 or g.hp<g.max_hp:
		push_error("shield contact")
		quit(1)
		return
	g.update_camera(1.)
	await shot("parry")
	var at:Vector3=(g.hero.position+f.node.position)*.5+Vector3.UP*1.06
	g.camera.position=at+Vector3(3.89,2.69,3.32)
	g.camera.look_at(at)
	await shot("combat")
	at+=Vector3(-.93,0,1.17)
	g.camera.position=at+Vector3(4.21,2.61,3.79)
	g.camera.look_at(at)
	await shot("cover")
	g.hud.show()
	g.command("pause")
	for view in [1,5,2]:
		g.view34=view
		g.inspect34()
		await shot(g.ANGLE34[view])
	g.command("squad34")
	g.view34=6
	g.inspect34()
	await shot("bow")
	g.command("walk34")
	for j in 530:
		g.step(1./60.)
		g.update_camera(1./60.)
		if j in [49,201,391,529]:await shot("path"+str(j))
	g.queue_free()
	await process_frame
	print("FORD34 DONE")
	quit()
func shot(label:String):
	for j in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var path:=OS.get_environment("LENS34")+"/"+label+".webp"
	if root.get_texture().get_image().save_webp(path,false,.96)!=OK:
		push_error(path)
	print("Write ",path)
