extends "footing33.gd"
# Read the actual skinned ankles in the streamed world, including the
# free leg before it becomes planted. The flat ramp test cannot catch a
# boot crossing a triangle seam before the character's centre reaches it.
var g
var closest:=INF
var path:="user://slope33_%d.cfg"%Time.get_ticks_usec()

func hill(hz:int,area:int,start:Vector2):
	var dt:=1./hz
	var w=g.wild
	g.move_dir=Vector2.ZERO
	w.enter(w.center(area)+start)
	var h=g.hero
	var from:Vector3=h.position
	var tag:="%d Hz %s %s "%[hz,w.hub_name(area),start]
	for i in 5:g.step(dt)
	var previous:=[foot(h,0),foot(h,1)]
	var loaded:=[false,false]
	var stopped:=Vector3.INF
	var phase:=0.
	var contact:=0
	var braking:=0
	var turning:=0.
	var slide:=0.
	var deepest:=0.
	var resting:=0.
	var ankle_height:float=.119*h._rig.global_basis.y.length()
	for i in hz*2:
		var t:=i*dt
		g.move_dir=Vector2.UP.rotated(smoothstep(.35,.91,t))*.52 if i<hz else Vector2.ZERO
		g.step(dt)
		turning=maxf(turning,absf(h._corner_force))
		check(w.active and not w.sail() and g.page=="",tag+"walking on land")
		check(absf(h.position.y-w.scenery.elevation(w.pos()))<.001,tag+"terrain contact")
		if i>=hz and not h._taking_step:
			if not stopped.is_finite():
				stopped=h.position
				phase=h._stride_phase
			check(h.position==stopped and phase==h._stride_phase and not h.stepped,tag+"no extra stride")
		for side in 2:
			var p:=foot(h,side)
			var clearance:float=p.y-ankle_height-w.scenery.elevation(g.xz(p))
			if t>.2:deepest=minf(deepest,clearance)
			if t>1.6:resting=maxf(resting,absf(clearance))
			var planted:bool=h._planted[side] and h._gait_weight>.999
			if planted and loaded[side]:
				slide=maxf(slide,g.xz(p).distance_to(g.xz(previous[side])))
				contact+=1
			if i>=hz and h._settle.support==side and h._settle.progress<.46:
				slide=maxf(slide,g.xz(p).distance_to(g.xz(previous[side])))
				braking+=1
			previous[side]=p
			loaded[side]=planted
	check(turning>.1 and from.distance_to(h.position)>1.9,tag+"curved path")
	check(absf(from.y-h.position.y)>.33,tag+"real incline")
	check(contact>hz*.25 and braking>=2 and h._settle.support<0,tag+"transfer weight")
	check(slide<.002,tag+"planted drift "+str(slide))
	check(deepest>-.006 and resting<.006,tag+"gap "+str(Vector2(deepest,resting)))
	bottom=minf(bottom,deepest)
	worst=maxf(worst,slide)
	samples+=braking+contact

func passing(hz:int,diagonal:bool):
	var dt:=1./hz
	var dir:=Vector2(1.,-1.).normalized() if diagonal else Vector2(.6,-1.).normalized()
	g.town.last_position=g.town.START
	g.spawn_stage(0,true)
	g.panel("")
	check(g.town.walkers.size()==4,"starting town traffic")
	var walker:Dictionary=g.town.walkers[0]
	var npc=walker.node
	npc.set_process(false)
	npc._process(0.)
	var before:Vector3=npc.position
	var previous:=[foot(npc,0),foot(npc,1)]
	var loaded:=[false,false]
	var contacts:=0
	var brakes:=0
	var yielded:=false
	var gap:=INF
	var travel:=0.
	var slip:=0.
	var tag:="gate %d Hz %s "%[hz,dir]
	for i in hz*3:
		g.move_dir=dir if i<.98*hz else Vector2.ZERO
		g.step(dt)
		npc._process(dt)
		gap=minf(gap,g.hero.position.distance_to(npc.position))
		yielded=yielded or walker.back.is_finite()
		var distance:=before.distance_to(npc.position)
		check(npc._walk==(distance>.0001) and distance<=1.86*dt,tag+"match solved step")
		before=npc.position
		travel+=distance
		for side in 2:
			var p:=foot(npc,side)
			if npc._planted[side] and loaded[side]:
				slip=maxf(slip,g.xz(p).distance_to(g.xz(previous[side])))
				check(absf(p.y-.098*npc._rig.global_basis.y.length())<.005,tag+"heel on pavement")
				contacts+=1
			if npc._settle.support==side and npc._settle.progress<.46:brakes+=1
			previous[side]=p
			loaded[side]=npc._planted[side]
	check(yielded and travel>.35 and gap>.74 and gap<1.,tag+"clearance "+str(gap))
	check(contacts>hz*.6 and slip<.002,tag+"planted boot "+str(slip))
	if diagonal:check(npc._walk and travel>2.,tag+"resume route")
	else:check(brakes>0 and not npc._walk and npc._settle.support<0,tag+"stop for greeting")
	closest=minf(closest,gap)
	worst=maxf(worst,slip)
	samples+=contacts

func run():
	seed(33)
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	for hz in [30,60,120]:
		for diagonal in [true,false]:
			passing(hz,diagonal)
			g.spawn_stage(1)
			await process_frame
		# Frontier dune, canyon ascent and descent. The same stick arc
		# crosses several faces of the actual relief in each direction.
		hill(hz,7,Vector2(-37.,-5.))
		await process_frame
		hill(hz,10,Vector2(41.,-4.))
		await process_frame
		hill(hz,10,Vector2(41.,6.))
		await process_frame
	g.free()
	for suffix in ["",".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("SLOPE33 ",checks," checks, ",samples," contacts, drift ",worst," m, clearance ",bottom," m, gap ",closest," m, ",failures," failures")
	quit(int(failures>0))
