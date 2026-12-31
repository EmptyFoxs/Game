extends SceneTree

# Combat fixtures are deterministic. Damage and late arrivals are injected
# here only. The separate road test walks through both preceding chapters.
var checks:=0
var failed:=[]
var g
var s
var b
var save:="user://benefit159_%d.cfg"%Time.get_ticks_usec()

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed.append(label)
		printerr("BENEFIT159 failure ",label)

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func fixture(vow:int,proof:Array,region:=32,defend:=true,story:=true):
	s.fresh()
	for i in 159:s.answers.append(vow if s.scene(i)[0]=="vow" else -1)
	s.active=story
	s.paid=159
	if not proof.is_empty():s.witness.history[633]=proof
	s._prepare()
	g.start_siege(region,defend)
	check(b.active and b.region==region and b.defending==defend,"siege loaded")
	b.reserve21=0
	g.hud.touch=true
	g.hud.queue_redraw()
	for i in 3:await process_frame

func reset():
	g.locals.enter(b.region,"city",0,"castle")
	await process_frame
	check(not b.active and b.squad.is_empty() and b.shots.is_empty(),"unload")

func buttons():
	var zones:Dictionary=g.hud.zones
	for key in ["siege_relief159","siege_splint159"]:
		if key=="siege_splint159" and b.para159.job!=0:
			check(not zones.has(key),"no medical order without splints")
			continue
		check(zones.has(key),"order "+key)
		if not zones.has(key):continue
		var rect:Rect2=zones[key]
		check(Rect2(Vector2.ZERO,g.hud.size).encloses(rect),"visible "+key)
		for other in zones:
			if other==key or (not other.begins_with("siege_") and other not in ["sound","pause"]):continue
			check(not rect.intersects(zones[other]),key+" covers "+other)

func relief(vow:int):
	var n:int=b.squad.size()
	var p=b.para159
	var gate:float=b.gate_hp
	g.command("siege_relief159")
	g.command("siege_relief159")
	check(p.called and b.squad.size()==n+(2 if vow==0 else 0),"only one delivery")
	check(b.gate_hp==gate and p.brace==(58. if vow==1 else 0.),"distinct gate reserve")
	if vow==0:
		for i in [n,n+1]:
			var pos:Vector2=b._pos(b.squad[i])
			check(g.locals.valid(pos,.35) and pos.distance_to(b.fort.flag)<3.1,"guards arrive near banner")
		b._gate_hit(11.)
		check(b.gate_hp==gate-11.,"armor gives no strut")
	else:
		check(p.timber.is_visible_in_tree(),"visible brace")
		b._gate_hit(19.)
		check(b.gate_hp==gate and p.brace==39.,"intercept first hit")
		b._gate_hit(44.)
		check(b.gate_hp==gate-5. and p.brace==0. and not p.timber.visible,"only remaining damage passes")
		b._gate_hit(12.)
		check(b.gate_hp==gate-17.,"ordinary gate after fracture")

func splints(vow:int,job:int):
	var p=b.para159
	g.command("siege_splint159")
	check(not p.treated,"no waste")
	var patient:Dictionary=b.squad[0]
	patient.hp=0 if vow==0 else patient.maximum*.5
	if vow==0:
		patient.dead=true
		patient.node.hide()
		patient.wind=.35
	var before:float=patient.hp
	g.command("siege_splint159")
	if job==0:
		check(p.treated and not patient.dead and patient.node.visible and patient.wind==0.,"wounded guard can fight")
		check(patient.hp==(ceilf(patient.maximum*.65) if vow==0 else patient.maximum),"splints restore one patient")
	else:
		check(not p.treated and patient.hp==before,"no treatment")
	patient.hp=1.
	g.command("siege_splint159")
	check(patient.hp==1.,"no repeat")

func barrage(job:int):
	var p=b.para159
	g.hero.position=g.floor_pos(g.locals.sites.engine.pos)
	g.command("siege_engine")
	check(b.shots.size()==1+int(job==1) and p.volleys==int(job==1),"double artillery only with the rangefinder")
	if job==1 and b.shots.size()==2:
		check(b.shots[0].target!=b.shots[1].target,"different aim")
		check(b.fort.machine.has_node("Дальномер Ауле"),"rangefinder mounted")
	g.command("siege_engine")
	check(b.shots.size()==1+int(job==1),"respect cooldown")
	var hp:=[]
	for enemy in g.foes:hp.append(enemy.hp)
	b._shots_tick(2.)
	var hit:=0
	for i in hp.size():hit+=int(g.foes[i].hp<hp[i])
	check(hit>=1+int(job==1),"physical impact")
	b.fire_wait=0.
	for i in g.foes.size():g.foes[i].dead=i!=0
	g.command("siege_engine")
	check(b.shots.size()==1 and p.volleys==int(job==1),"only one target remains")

func run():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	g=load("res://world.tscn").instantiate()
	g.save_path=save
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.command("new")
	g.draft.job=1
	g.command("enter")
	s=g.saga
	b=g.siege
	for vow in 2:
		for job in [-1,0,1]:
			await fixture(vow,[] if job<0 else [10,"forge",job])
			check(b.para159.vow==vow and b.para159.job==job,"independent choices")
			buttons()
			relief(vow)
			splints(vow,job)
			barrage(job)
			check(not b.support.used and not s.ready() and s.paid==159,"no automatic support, credit or payment")
			await reset()
	await fixture(1,[10,"forge",0])
	var lost:Dictionary=b.squad[0]
	lost.dead=true
	g.command("siege_tide")
	var bank:Vector2=b.tide.lane.get_center()
	bank.y=-2.3
	lost.node.position=g.floor_pos(bank)
	g.command("siege_tide_cast")
	check(b.tide.remain>0. and not g.locals.valid(bank,.35),"channel through fallen guard")
	g.command("siege_splint159")
	check(not lost.dead and g.locals.valid(b._pos(lost),.35),"medic sets the casualty back on dry ground")
	await reset()
	for proof in [[10,"inn",0],[32,"forge",1],[10,"forge",2]]:
		await fixture(0,proof)
		check(b.para159.job==-1,"reject invalid work")
		await reset()
	for mode in 3:
		await fixture(0,[10,"forge",0],31 if mode==0 else 32,mode!=1,mode!=2)
		var n:int=b.squad.size()
		g.command("siege_relief159")
		g.command("siege_splint159")
		check(not b.para159.called and not b.para159.treated and b.squad.size()==n and b.para159.job==-1,"wrong battle")
		check(not g.hud.zones.has("siege_relief159") and not g.hud.zones.has("siege_splint159"),"no wrong buttons")
		await reset()
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	print("BENEFIT159 ",checks," checks ",failed.size()," failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
