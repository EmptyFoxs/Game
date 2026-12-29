extends "below34.gd"

# Fresh hero. Change layouts only through the confirmation in the plan.
# The all-layout geometric audit below is independent from this touch run.
const Reprise=preload("res://delves/reprise34.gd")
const Nav=preload("res://journey/navigation.gd")
var audited:=0
var peaks:=[0,0,0,0]

func profiles():
	var r=l.chamber.reprise
	var here:Vector2=l._pos()
	var bodies:int=l.root.get_child_count()
	for quality in [0,1,2,3]:
		for shadow in 3:
			for key in ["pause","settings16"]:
				await button(key)
			if shadow==0:await button("quality")
			for key in ["shadows","settings16_back","resume"]:
				await button(key)
			frame()
			verify(g.sun.shadow_enabled==(shadow>0) and g.display16.effective_shadows()==shadow,"independent shadows")
			verify(r.tier==quality and r.base.visible and r.part.visible,"tool remains readable")
			verify(l.root.get_child_count()==bodies and here.distance_to(l._pos())<.1,"no extra objects or movement")
			var triangles:=0
			for part in [r.base,r.part,r.needle]:
				verify(not part.cast_shadow and part.mesh.get_surface_count()==1 and part.material_override==l.hollows._material,"single surface with indoor lighting")
				triangles+=part.mesh.surface_get_array_index_len(0)/3
			peaks[quality]=maxi(peaks[quality],triangles)
	await button("guide_open")
	var h=g.hud
	var zone:Rect2=h.zones["guide_walk:r34_start@"]
	for key in h.zones:
		if key.ends_with("@") and key!="guide_walk:r34_start@":verify(not h.zones[key].intersects(zone),"stand overlaps "+key)
	await button("guide_back")

func audit():
	var n:=Nav.new()
	for id in Plan.BOOK.size():
		for floor_id in Plan.BOOK[id][1].split("|").size():
			for layout in range(1,Plan.LAYOUTS+1):
				var data:Dictionary=Plan.new(id,floor_id,layout).result
				n.setup(data)
				n.walls.append(data.gate)
				var p:=Reprise.point(n,data)
				var start:Vector2=data.start
				verify(n.clear(start,p,.44) and start.distance_to(p)>2.3,"layout %d %d %d"%[id,floor_id,layout])
				for s in data.sites:verify(p.distance_to(s.pos)>2.6,"clear of stairs and props")
				for v in data.traps:verify(p.distance_to(v)>2.6,"clear of thorns")
				audited+=1
	print("REPRISE34 ",audited," layouts checked")

func disarm(which:int):
	var cut:=-1
	for i in 2440:
		if not failures.is_empty():return
		if l.danger():
			drive(Vector2.ZERO)
			fight()
		var r=l.chamber.reprise
		if r.pin>=0 and l.nearest()=="r34_pin" and l._pos().distance_to(l.sites.r34_pin.pos)<1.9:
			cut=r.pin
			break
		if i%5==0 or g.hud.stick_id!=3:
			var shortest:=INF
			var direction:=Vector2.ZERO
			for t in l.data.traps.size():
				if l.done("trap"+str(t)):continue
				var trail:PackedVector2Array=l.nav.plan(l._pos(),l.data.traps[t])
				if trail.is_empty():continue
				var d:float=l._pos().distance_to(trail[0])
				for j in range(1,trail.size()):d+=trail[j].distance_to(trail[j-1])
				if d<shortest:
					shortest=d
					direction=trail[0]-l._pos()
			drive(direction)
		frame()
	drive(Vector2.ZERO)
	verify(cut>=0,"find trap "+str(l._pos())+" "+str(l.data.traps))
	if not failures.is_empty():return
	await shot("reprise-2-pin-%d"%which)
	var hp:float=g.hp
	await button("nearby")
	verify(l.done("trap"+str(cut)) and l.done("r34_wedge"+str(which)) and not l.hollows._traps[cut].visible,"pinned trap "+str(cut))
	verify(g.hp==hp and l.chamber.reprise.stock==1-which and not l.usable("r34_pin"),"safe use")
	if not failures.is_empty():return
	await restore_room(0,0,false)
	verify(l.done("trap"+str(cut)) and l.chamber.reprise.stock==1-which and not l.hollows._traps[cut].visible,"remains safe")

func patrol():
	var patrols:int=g.alive_count()
	for attempt in 18:
		if not failures.is_empty():return
		fight()
		for i in 22:frame()
		if g.alive_count()==0:break
		verify(l.usable("r34_trail"),"compass points to living foe")
		await menu("guide_walk:r34_trail")
		for i in 1450:
			if l.danger() or l.trail.is_empty():break
			frame()
		fight()
		if attempt==0:
			verify(g.alive_count()<patrols,"intercepted")
			await restore_room(0,0,false)
	if not failures.is_empty():return
	verify(g.alive_count()==0 and not l.usable("r34_trail") and l.sites.chest.title.contains("+34"),"earned premium")
	await shot("reprise-3-clear")
	var coins:int=g.town.data.silver
	await visit("chest")
	await visit("chest2")
	verify(g.town.data.silver==coins+68,"both bonuses")

func route(mode:int):
	await menu("guide_replay")
	await button("guide_reset")
	if not failures.is_empty():return
	verify(l.data.mode==mode and l.data.layout==mode and not l.done("r34_start") and not l.done("secret"),"new floor")
	verify(l.chamber.reprise.tier==3 and l.chamber.reprise.base.mesh.get_surface_count()==1,"one surface")
	await profiles()
	if not failures.is_empty():return
	await shot("reprise-%d-entry"%mode)
	var crystals:int=g.gear.materials[4]
	await visit("r34_start")
	if not failures.is_empty():return
	verify(l.done("r34_start") and not l.usable("r34_start"),"one action")
	await shot("reprise-%d-action"%mode)
	if mode==1:
		var guard=l.chamber.reprise.target
		var start_pos:Vector2=l._pos()
		var from:Vector3=guard.node.position
		verify(guard.active and guard.veteran,"gong")
		for i in 640:
			if l.danger() or guard.node.position.distance_to(from)>3.5:break
			frame()
		verify(guard.node.position.distance_to(from)>2. and l._pos().distance_to(start_pos)<.5,"veteran answers gong without moving player")
		await restore_room(0,0,false)
		verify(l.done("mob0") or l.chamber.reprise.target.active,"gong after reload")
	else:await restore_room(0,0,false)
	if not failures.is_empty():return
	verify(l.data.layout==mode and l.done("r34_start"),"floor identity")
	if mode==2:
		await disarm(0)
		if failures.is_empty():await disarm(1)
	if mode==3:await patrol()
	else:
		await visit("chest")
		if mode==1:verify(l.done("mob0") and g.gear.materials[4]>=crystals+2,"veteran and crystals")
	if not failures.is_empty():return
	await pull()
	if not failures.is_empty():return
	await shot("reprise-%d-lever"%mode)
	var pearls:int=g.gear.pearls
	await visit("relic")
	if not failures.is_empty():return
	verify(g.gear.pearls==pearls+int(mode==2),"pearl")
	await restore_room(0,0,false)
	if not failures.is_empty():return
	verify(l.done("chest") and not l.usable("relic") and l.done("r34_start"),"saved floor")
	await visit("down")
	if not failures.is_empty():return
	verify(l.level==1 and not l.done("r34_start") and l.data.mode==mode,"next floor own state")
	await shot("reprise-%d-keeper"%mode)
	await visit("chest2")
	await pull()
	await visit("relic")
	if not failures.is_empty():return
	await restore_room(0,1,false)
	if not failures.is_empty():return
	verify(not l.done("r34_start") and l.done("relic") and not l.usable("chest2"),"skippable device")
	if not l.done("boss"):await visit("boss")
	if not failures.is_empty():return
	verify(l.done("boss"),"warden defeated")
	await shot("reprise-%d-cleared"%mode)
	await visit("exit")
	if not failures.is_empty():return
	verify(l.level==0 and l.done("r34_start") and l.done("chest") and l.done("secret") and l.done("relic"),"return to floor")
	print("REPRISE34 completed ",mode," level ",g.town.level()," hp ",g.hp," silver ",g.town.data.silver)

func run():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://reprise34_%d.cfg"%Time.get_ticks_usec()
	root.disable_3d=true
	await start()
	l=g.locals
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","quarter"]:
		await button(key)
	await visit("dungeon")
	if failures.is_empty():verify(l.chamber.reprise==null and not l.sites.has("r34_start"),"unchanged first descent")
	for mode in [1,2,3]:
		if failures.is_empty():await route(mode)
	if failures.is_empty():
		await visit("exit")
		verify(l.kind=="city" and l.near("dungeon"),"to street")
		audit()
		verify(audited==1020 and saves==12,"audit and save count")
	print("REPRISE34 peak extra triangles ",peaks)
	print("REPRISE34 ",checks," checks, ",steps," steps, ",casts," attacks, ",taps," taps, ",saves," restores, ",captured," frames, failures ",failures)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(int(not failures.is_empty()))
