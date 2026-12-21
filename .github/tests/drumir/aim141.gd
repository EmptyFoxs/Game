extends SceneTree
# Exercise the same input path as the Android HUD, including release,
# interruption and a second finger steering the hero.
var g
var h
var p
var checks:=0
var errors:=[]
var save_path:="user://pointer-%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors.append(label)
		push_error(label)

func render():
	h.queue_redraw()
	await process_frame
	await process_frame

func equip(id:int):
	g.build.job=(id%6)/2 if id<12 else ((id-12)%9)/3
	g.build.preset()
	p.fresh()
	g.quest_taken=true
	g.spawn_stage(1)
	g.panel("")
	g.hero.position=Vector3(0,0,10)
	g.mana=g.max_mana
	g.hp=g.max_hp
	g.gift=-1
	p.selected=id%2+2*(id/6) if id<12 else 0
	for ix in 10:
		if p.id_for(ix)==id:
			p.loadout[p.selected]=[ix,1 if ix==0 else 0]
			break
	for i in g.foes.size():
		var f=g.foes[i]
		f.node.position=g.hero.position+([Vector3.LEFT,Vector3.RIGHT*3.,Vector3.FORWARD*4.,Vector3.BACK*4.][i])
		f.hp=5000
		f.maximum=5000
	g.update_camera(1.)
	h.touch=true
	await render()
	check(p.skill_id(0)==id and h.zones.has("mastery0"),"equipped %d"%id)

func send(pos:Vector2,down:bool,canceled:=false):
	var event:=InputEventScreenTouch.new()
	event.index=3
	event.pressed=down
	event.position=pos
	event.canceled=canceled
	h._input(event)

func direction(v:Vector3)->Vector2:
	var pt:Vector3=g.hero.position
	return g.camera.unproject_position(pt).direction_to(g.camera.unproject_position(pt+v))*80.

func try_move(id:int):
	await equip(id)
	var start:Vector2=h.zones.mastery0.get_center()
	var end:=start+direction(Vector3.RIGHT)
	var cost:int=p.cost(0)
	g.state="idle"
	g.face=Vector2.LEFT
	send(start,true)
	h.drag(3,end)
	await render()
	check(h.sight.axis.dot(Vector2.RIGHT)>.99,"screen to world %d"%id)
	check(g.mana==g.max_mana and p.cd[0]==0. and g.effects.is_empty(),"preview is free %d"%id)
	send(end,false)
	check(g.face.dot(Vector2.RIGHT)>.99,"turn toward the chosen target %d"%id)
	var victim=g.foes[1]
	check(g.mana==g.max_mana-cost and p.cd[0]>0.,"one cost %d"%id)
	match id:
		2:
			var links:Array=g.effects.filter(func(e):return e.type=="lightning")
			check(links.size()==3 and links[0].target==victim.node and links[1].source==victim.node,"first hop only aimed")
		3:check(p.arts.mark.node==victim.node,"mark the chosen opponent")
		11:check(p.arts.poison.node==victim.node,"needle the chosen opponent")
		_:check(victim.hp<5000 and g.foes[0].hp==5000,"hit intended foe %d"%id)

func cancel_cases():
	await equip(15)
	var start:Vector2=h.zones.mastery0.get_center()
	var end:=start+direction(Vector3.RIGHT)
	send(start,true)
	h.drag(3,end)
	h.drag(3,start)
	await render()
	send(start,false)
	check(p.cd[0]==0. and g.mana==g.max_mana,"return to button cancels")
	send(start,true)
	send(end,false,true)
	check(p.cd[0]==0. and g.mana==g.max_mana,"OS cancellation")
	send(start,true)
	h.drag(3,end)
	g.panel("pause")
	g.panel("")
	send(end,false)
	check(p.cd[0]==0. and g.mana==g.max_mana,"pause cannot cast upon resume")
	await render()
	send(start,true)
	h.drag(3,end)
	g.foes[1].veiled=true
	await render()
	send(end,false)
	check(p.cd[0]==0. and g.mana==g.max_mana,"no snapping to a different bearing when target vanishes")
	g.foes[1].veiled=false
	g.foes[1].node.position=g.hero.position+Vector3.RIGHT*8.05
	send(start,true)
	send(end,false)
	check(p.cd[0]==0. and g.mana==g.max_mana,"range still applies")
	g.hero.position=Vector3(0,0,5.65)
	g.foes[1].node.position=Vector3(4.,0,6.26)
	check(p.arts.aim_targets(g,15,Vector2.RIGHT).is_empty(),"cannot aim through the bridge rail")

func multi():
	await equip(15)
	var start:Vector2=h.zones.mastery0.get_center()
	h.press(2,Vector2(160,560))
	h.drag(2,Vector2(229,584))
	send(start,true)
	h.drag(3,start+direction(Vector3.RIGHT))
	await render()
	check(h.stick_id==2 and g.move_dir.length()>.5 and h.sight.pointer==3,"aim while steering")
	send(start+direction(Vector3.RIGHT),false)
	check(h.stick_id==2 and g.foes[1].hp<5000,"cast keeps steering")
	h.lift(2)
	await equip(15)
	start=h.zones.mastery0.get_center()
	p.arts.conductors[g.foes[1].node.get_instance_id()]=true
	p.arts.charge_time=3.
	send(start,true)
	send(start+Vector2(3,5),false)
	check(g.foes[0].hp==5000 and g.foes[1].hp<5000,"tap keeps charged priority")
	await equip(26)
	start=h.zones.mastery0.get_center()
	p.arts.conductors[g.foes[0].node.get_instance_id()]=true
	p.arts.charge_time=3.
	send(start,true)
	send(start+direction(Vector3.RIGHT),false)
	check(g.foes[0].hp==5000 and p.arts.charged(g.foes[0]) and g.foes[1].hp<5000,"nova respects explicit aim over charge")
	await equip(29)
	g.foes[2].hp=300
	start=h.zones.mastery0.get_center()
	send(start,true)
	check(g.foes[2].hp<300 and h.sight.pointer==h.sight.NONE,"sentence still picks weakest on press")
	send(start,false)

func commitment():
	for state in ["block","dodge","run","attack"]:
		await equip(15)
		var start:Vector2=h.zones.mastery0.get_center()
		g.state=state
		g.face=Vector2.UP
		send(start,true)
		send(start+direction(Vector3.RIGHT),false)
		check(g.face==Vector2.UP and g.state==state and g.foes[1].hp<5000,"keep "+state+" direction")
	await equip(15)
	g.arena14.active=true
	var spot:Vector2=h.zones.mastery0.get_center()
	var before:int=g.arena14.spent
	send(spot,true)
	h.drag(3,spot+direction(Vector3.RIGHT))
	send(spot,false)
	check(g.arena14.spent==before and p.cd[0]==0.,"arena cancellation free")
	send(spot,true)
	send(spot+direction(Vector3.RIGHT),false)
	check(g.arena14.spent==before+p.cost(0) and g.foes[1].hp<5000,"arena counts one aimed cast")
	g.arena14.active=false

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=save_path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	h=g.hud
	p=g.paths
	await process_frame
	g.command("enter")
	g.town.data.xp=10000
	check(p.Arts.AIMED.size()==12,"twelve directional skills")
	for id in p.Arts.AIMED:await try_move(id)
	await cancel_cases()
	await multi()
	await commitment()
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	print("AIM141 ",checks," checks, ",errors.size()," failed")
	quit(0 if errors.is_empty() else 1)
