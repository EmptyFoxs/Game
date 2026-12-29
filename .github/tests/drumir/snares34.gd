extends "threshold34.gd"

# A continuous touch route, including the two distinct stonework arches.
# There are no level, kill, equipment, location or quest state fixtures.
const Keeper=preload("res://delves/guardian.gd")
var passed:=[]
var captures15:=0


func bearing(destination:Vector2)->Vector2:
	# Paired arches are only 4.3 m apart. Walk the open gap without
	# following the outdoor planner's one-metre round-off past it.
	if w.pos().distance_to(destination)<6. and w.clear(w.pos(),destination,.43):return destination
	return super.bearing(destination)

func take(label:String):
	if failed.is_empty():captures15+=1
	await super.take(label)

func walk_to_plate():
	var start:=local_steps
	var hand:=false
	var chosen:=-1
	for i in 2650:
		if not failed.is_empty():return
		if l.danger():
			if hand:
				finger(false)
				hand=false
			engage()
			continue
		var panel=l.chamber.snares
		if panel.index>=0 and l._pos().distance_to(l.data.traps[panel.index])<2.65:break
		if i%5==0 or not hand:
			var shortest:=INF
			var aim:=Vector2.ZERO
			for j in l.data.traps.size():
				if l.done("trap"+str(j)):continue
				var path:PackedVector2Array=l.nav.plan(l._pos(),l.data.traps[j])
				if path.is_empty():continue
				var cost:float=l._pos().distance_to(path[0])
				for k in range(1,path.size()):cost+=path[k].distance_to(path[k-1])
				if cost>=shortest:continue
				aim=path[0]
				shortest=cost
				chosen=j
			if not ok(chosen>=0 and is_finite(shortest),"reachable live plate"):return
			if not hand:
				finger(true)
				hand=true
			g.update_camera(1.)
			steer(aim,shortest<3.35)
		room_frame()
	if hand:finger(false)
	for i in 21:room_frame()
	print("SNARES34 approach ",l.region,"/",l.level," ",l._pos()," trap ",chosen," ",l.chamber.snares.index," steps ",local_steps-start)
	ok(l.chamber.snares.index>=0 and not l.danger(),"stopped beside plate")

func verify_controls(prefix:String):
	for cmd in g.hud.zones:
		if not cmd.begins_with(prefix):continue
		var r:Rect2=g.hud.zones[cmd]
		ok(Rect2(Vector2.ZERO,g.hud.size).encloses(r) and r.size.y>=55.,"safe control "+cmd)
		for other in g.hud.zones:
			if other!=cmd:ok(not r.intersects(g.hud.zones[other]),"overlap "+cmd+" "+other)

func touch(cmd:String):
	await press(cmd)
	if failed.is_empty() and g.page=="district":verify_controls("catch34_")

func guide_to_plate():
	if not failed.is_empty():return
	await press("guide_open")
	for j in 3:
		if g.hud.zones.has("guide_snare34"):break
		await press("guide_next")
	await press("guide_snare34")
	if not ok(g.page=="" and l.chamber.snares.guiding,"guided approach"):return
	for i in 1350:
		if l.danger() or l.trail.is_empty():break
		room_frame()
	for i in 16:room_frame()
	ok(not l.danger() and l.trail.is_empty() and l.chamber.snares.index>=0,"brake before plate")

func tap_model(i:int):
	g.update_camera(1.)
	await process_frame
	var pos:Vector2=g.camera.unproject_position(g.floor_pos(l.data.traps[i],.29))
	if not ok(Rect2(Vector2.ZERO,g.hud.size).has_point(pos),"mechanism on screen"):return
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=2
		event.pressed=down
		event.position=pos
		g.hud._input(event)
	taps+=1
	await process_frame
	verify_controls("catch34_")

func disarm():
	if not failed.is_empty():return
	if l.region in [4,5,10]:await guide_to_plate()
	else:walk_to_plate()
	if not failed.is_empty():return
	var panel=l.chamber.snares
	var i:int=panel.index
	var school:int=panel.school
	var key:="snare34_"+str(i)
	var here:Vector2=l._pos()
	var hp:float=g.hp
	if l.region==0:
		for tier in [0,1,2,3]:
			for command in ["pause","settings16","quality","settings16_back","resume"]:await press(command)
			room_frame()
			var art:Mesh=l.hollows._retro_spikes if tier==0 else l.hollows._tines[tier]
			ok(l.hollows._traps[i].mesh==art and panel.mesh.visible==(tier!=0) and g.sun.shadow_enabled,"profile "+str(tier))
	await take("teeth-"+str(school))
	await process_frame
	verify_controls("snare34_")
	if not ok(g.hud.zones.has(key) and panel.mesh.is_visible_in_tree() and not panel.mesh.cast_shadow,"visible catch "+str(g.hud.zones.keys())):return
	if school==Keeper.ECHO:await tap_model(i)
	else:await touch(key)
	if not ok(g.page=="district" and l.guide=="snare34","close examination"):return
	var steps15:=[]
	match school:
		Keeper.STONE:steps15=[panel.flip(),panel.flip(),panel.flip()]
		Keeper.FORGE:steps15=[[1,2],[0,1,2],[0,2]][panel.salt()]
		Keeper.BRIAR:
			await touch("catch34_"+str(panel.root_id(1)))
			ok(panel.state==0 and panel.hint!="","snares tighten")
			steps15=[panel.root_id(0),panel.root_id(1),panel.root_id(2)]
		Keeper.TIDE:steps15=[0,1,2,1,0,1]
		Keeper.ECHO:
			await touch("catch34_"+str(panel.echo_id(0)))
			ok(panel.state==0 and panel.hint!="","reverse refused")
			for j in 4:steps15.append(panel.echo_id(3-j))
	if not failed.is_empty():return
	if steps15.size()>1:
		await touch("catch34_"+str(steps15[0]))
		await touch("catch34_reset")
		if not ok(panel.state==0 and not l.done("trap"+str(i)),"reset local puzzle"):return
		await touch("catch34_"+str(steps15.pop_front()))
		var saved:int=panel.state
		await touch("guide_back")
		if not ok(saved>0 and not l.done("trap"+str(i)) and l._pos()==here,"back without harm"):return
		await checkpoint(true)
		if not failed.is_empty():return
		for j in 2:room_frame()
		panel=l.chamber.snares
		await touch(key)
		if not ok(panel.state==saved and l.guide=="snare34","partial setting restored"):return
	await take("catch-"+str(school))
	for n in steps15:await touch("catch34_"+str(n))
	if not failed.is_empty():return
	if not ok(g.page=="" and l.done("trap"+str(i)) and l.done("cleared"+str(i)) and not l.hollows._traps[i].visible and absf(hp-g.hp)<1.,"safe disarm "+str(school)):return
	await press("guide_open")
	if l.region==0:await take("plan-cleared")
	await press("guide_back")
	await checkpoint(true)
	if not failed.is_empty():return
	ok(l.done("trap"+str(i)) and not l.hollows._traps[i].visible and l.chamber.snares.index<0,"removed after return")
	ok(l.nav.plan(l._pos(),l.sites.relic.pos).is_empty(),"gate intact")
	passed.append(school)
	print("SNARES34 passed ",school," ",l.data.title," timing ",local_steps)

func district15(id:int,vault15:bool):
	if not failed.is_empty():return
	var key:=("vault" if vault15 else "depth")+str(id)
	await road(Egress.mouth(l,id,vault15),"approach-"+key,key)
	if not failed.is_empty():return
	check_inside(id,vault15)
	await disarm()
	if not failed.is_empty():return
	await seek("exit")
	if not failed.is_empty():return
	check_outside(id)

func contact15(id:int,rolling:bool):
	if not failed.is_empty():return
	var name:="vault"+str(id)
	await road(Egress.mouth(l,id,true),"approach-"+name,name)
	if not failed.is_empty():return
	check_inside(id,true)
	await guide_to_plate()
	if not failed.is_empty():return
	var panel=l.chamber.snares
	var i:int=panel.index
	var to:Vector2=l.data.traps[i]
	await touch("snare34_"+str(i))
	await touch("catch34_"+str(panel.root_id(0) if id==4 else panel.echo_id(3)))
	if not ok(panel.state!=0,"armed after partial"):return
	await touch("guide_back")
	for j in 160:room_frame()
	var hp:float=g.hp
	finger(true)
	g.update_camera(1.)
	steer(to,false)
	var rolled:=false
	for j in 80:
		if l.done("trap"+str(i)):break
		if rolling and not rolled and l._pos().distance_to(to)<2.08:
			strike(2,to-l._pos())
			rolled=true
		room_frame()
	finger(false)
	print("SNARES34 contact ",id," ",rolling," ",g.state," hp ",hp," -> ",g.hp," ",g.notice)
	if not ok(l.done("trap"+str(i)) and not l.done("cleared"+str(i)) and not l.hollows._traps[i].visible,"physical trigger"):return
	if not ok((g.hp==hp and g.state=="dodge") if rolling else g.hp<hp,"roll & contact damage"):return
	for j in 5:ok(not l.done("teeth%d_%d"%[i,j]),"retired state")
	await take("roll" if rolling else "hit")
	for j in 34:room_frame()
	await checkpoint(true)
	await seek("exit")
	if not failed.is_empty():return
	check_outside(id)

func run():
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","world_open"]:await press(key)
	if not ok(w.active and w.pos().distance_to(w.START)<.5,"world start"):return
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await district15(0,true)
	await road(Vector2(-88,45),"west")
	await district15(4,false)
	await contact15(4,true)
	await road(Vector2(1,-70),"pass")
	await district15(6,false)
	await contact15(6,false)
	await road(Vector2(452,-123),"trees")
	await district15(5,false)
	await road(Vector2(598,186),"road")
	await district15(10,true)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	save="user://snares_%d.cfg"%Time.get_ticks_usec()
	scene=load("res://world.tscn")
	await launch()
	await run()
	if failed.is_empty():
		ok(passed==[3,2,4,0,1] and cave_count==7 and exits.size()==7,"all schools")
		ok(captures15==24,"views")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==captures15,"captures")
	print("SNARES34 ",count," checks, ",length_m,"m outside, ",inside_m,"m inside, ",taps," taps, ",restored," reloads, ",passed," captures ",snapshots," failed ",failed)
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	quit(int(not failed.is_empty()))
