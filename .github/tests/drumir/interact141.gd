extends SceneTree

# Reproduce a tap on the rendered hatch in «Корни первоцвета». The old
# one-metre anchor missed even its centre at the closest camera setting.
var g
var l
var count:=0
var failures:=[]
var slot:="user://interact141_%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	count+=1
	if not ok:
		failures.append(label)
		push_error(label)

func stand(pos:Vector2):
	g.hero.position=g.floor_pos(pos)
	g.update_camera(1.)
	await process_frame
	await process_frame

func touch(pos:Vector2):
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.position=pos
		e.pressed=down
		g.hud._input(e)

func press(id:String):
	var z:Dictionary=g.hud.zones
	check(z.has(id),"missing "+id)
	if not z.has(id):return
	for key in z:
		if key!=id:check(not z[id].intersects(z[key]),id+" overlaps "+key)
	check(Rect2(Vector2.ZERO,g.hud.size).encloses(z[id]),"offscreen "+id)
	touch(z[id].get_center())

func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path=slot
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await process_frame
	g.command("enter")
	g.hud.touch=true
	l=g.locals
	l.enter_vault(4)
	await stand(l.sites.secret.pos)
	press("nearby")
	check(g.notice.contains("первую руну") and l.target=="chest" and not l.done("secret"),"locked lever guidance")
	l.stop()
	await stand(l.sites.chest.pos)
	press("nearby")
	check(g.notice.contains("серебра") and g.notice.contains("Сквозняк"),"hatch hid reward")
	var lid:MeshInstance3D=l.root.get_node("chest")
	var initial:Basis=lid.basis
	l.tick(.1)
	check(not lid.basis.is_equal_approx(initial),"moving lid")
	l.tick(.3)
	check(l.hollows._hinges.is_empty() and lid.basis.is_equal_approx(Basis.from_euler(Vector3(-1.85,.49,0))),"lid at rest")
	for width in [1280,1600]:
		root.size=Vector2i(width,720)
		for zoom in g.ZOOM:
			g.zoom_to=zoom
			await stand(l.sites.draft.pos)
			touch(g.camera.unproject_position(g.floor_pos(l.sites.draft.pos,.11)))
			check(l.annex and l.vault,"direct hatch tap at %d / %.2f"%[width,zoom])
			if not l.annex:continue
			await stand(l.sites.backdoor.pos)
			press("nearby")
			check(not l.annex and not l.done("chest2"),"detour preserves rune")
	g.zoom_to=1.
	await stand(l.sites.chest2.pos.lerp(l.sites.draft.pos,.46))
	check(l.nearest()=="chest2","next to second rune")
	press("walk:draft")
	check(l.annex and not l.done("chest2"),"separate hatch action")
	if l.annex:
		await stand(l.sites.lock.pos)
		press("nearby")
		g.command("cache_pick")
		var room=l.chamber
		for pin in 3:
			var shown:float=room.center(l)
			room.lock_epoch=Time.get_ticks_msec()-17000
			room.visible_hand=shown
			g.command("cache_hit")
			check(room.pins==pin+1,"pin "+str(pin))
			if pin<2:check(is_equal_approx(room.hand_start,shown),"hand jumps after "+str(pin))
		check(l.done("cache_paid") and g.page=="","one cache reward")
		l.tick(.36)
		check(l.hollows._hinges.is_empty(),"cache lid settled")
		await stand(l.sites.backdoor.pos)
		press("nearby")
	await stand(l.sites.chest2.pos)
	press("nearby")
	check(l.done("chest2") and not l.sealed("secret"),"second rune")
	await stand(l.sites.secret.pos)
	press("nearby")
	var lever:MeshInstance3D=l.root.get_node("Рычаг")
	l.tick(.115)
	check(absf(lever.rotation.z)<.01 and l.done("secret"),"lever half-turn")
	l.tick(.25)
	check(is_equal_approx(lever.rotation.z,.66) and l.hollows._hinges.is_empty(),"lever at rest")
	g.queue_free()
	await process_frame
	for f in [slot,slot+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	print("INTERACT141 ",count," checks, ",failures.size()," failures")
	quit(0 if failures.is_empty() else 1)
