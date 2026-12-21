extends SceneTree
var g
var p
var errors:=[]
var checks:=0
var uid:="user://arena14-"+str(Time.get_ticks_usec())+".cfg"

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func test(ok:bool,label:String):
	checks+=1
	if not ok:
		errors.append(label)
		if errors.size()<8:push_error(label)

func setup():
	g=load("res://world.tscn").instantiate()
	g.save_path=uid
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	p=g.paths
	await process_frame

func tap(key:String):
	await process_frame
	await process_frame
	var zones:Dictionary=g.hud.zones
	test(zones.has(key),"missing "+key)
	if not zones.has(key):return
	for name in zones:
		test(Rect2(Vector2.ZERO,g.hud.size).encloses(zones[name]),"bounds "+name)
		for other in zones:
			if name<other:test(not zones[name].intersects(zones[other]),"overlap "+name+" "+other)
	var center:Vector2=zones[key].get_center()
	for down in [true,false]:
		var event=InputEventScreenTouch.new()
		event.index=0
		event.position=center
		event.pressed=down
		g.hud._input(event)

func run():
	await setup()
	g.command("enter")
	g.hud.touch=true
	await tap("adventure_open")
	await tap("folio_open")
	await tap("folio_pick_2")
	await tap("vet_open")
	test(g.page=="arena14","tournament opens")
	await tap("vet_skills")
	await tap("talent_path1")
	await tap("talent_back")
	g.town.data.xp=g.town.Growth.threshold(22)
	g.refresh_gear()
	g.hp=g.max_hp-39.
	g.mana=g.max_mana-32.
	g.potions=2
	g.crafting.buffs={"tea":55.}
	g.life.blessing=91.
	g.gift=2
	var previous:=[g.hp,g.mana,g.potions,g.gift,g.town.data.silver,g.town.data.xp,g.town.data.wins]
	var origin:Vector2=g.xz(g.hero.position)
	p.loadout[1]=[0,1]
	p.spare_moves[1]=[2,3]
	p.traits[1]=[0,1]
	p.spare_traits[1]=[2,4]
	await tap("vet_1")
	var a=g.arena14
	test(a.active and p.kit[1]==1 and p.loadout[1]==[2,3],"second loadout")
	test(g.life.blessing==0. and g.crafting.buffs.is_empty() and g.gift==-1 and g.potions==0,"buffs removed")
	var initial:=FileAccess.get_file_as_bytes(uid)
	var checksaved:=ConfigFile.new()
	checksaved.load(uid)
	test(checksaved.get_value("talents","k1")==0,"original kit in snapshot")
	var n:int=a.total
	g.command("bag_open")
	g.command("talents")
	g.command("belt_use")
	test(g.page=="" and a.active,"no external shortcuts")
	for i in 214:g.step(1./60.)
	test(a.veil>0. and a.shielded(g.foes[2]),"veil active")
	var old:float=g.foes[2].hp
	g.damage_foe(g.foes[2],100000.,Vector2.UP)
	test(g.foes[2].hp==old,"no damage under veil")
	g.hero.position=g.foes[2].node.position+Vector3.BACK
	await tap("vet_light")
	test(a.reveals==1 and a.veil==0. and g.foes[2].stun>0.,"light reveals")
	await tap("pause")
	var at:float=a.seconds
	g.step(.2)
	test(g.page=="pause" and a.seconds==at,"pause")
	g.save_game()
	test(initial==FileAccess.get_file_as_bytes(uid),"no overwriting world profile")
	await tap("resume")
	for f in g.foes:g.damage_foe(f,100000.,Vector2.UP)
	g.step(.016)
	test(not a.active and g.page=="arena14" and a.results[1].status=="Победа" and a.results[1].dealt==n,"victory")
	test(g.in_city and g.xz(g.hero.position).distance_to(origin)<.001,"home position")
	test(g.life.blessing==91. and g.crafting.buffs.get("tea",0.)==55.,"restored buffs")
	test(previous==[g.hp,g.mana,g.potions,g.gift,g.town.data.silver,g.town.data.xp,g.town.data.wins],"world state")
	test(p.kit[1]==0 and p.loadout[1]==[0,1] and p.traits[1]==[0,1] and not a.stale(1),"kit restored")
	await tap("vet_0")
	test(n==a.total and p.kit[1]==0 and g.hp==g.max_hp,"first loadout and equal health")
	g.foes[0].node.position=g.hero.position+Vector3.FORWARD
	await tap("mastery0")
	test(a.spent>0,"mana tracked")
	g.hp=0.
	g.step(.016)
	test(a.results[0].status=="Поражение" and g.hp==previous[0],"death safe")
	await tap("vet_back")
	test(g.page=="folio" and g.folio.index==2,"book entry retained")
	await tap("folio_go")
	var l=g.locals
	origin=l._pos()
	g.command("folio_open")
	await tap("vet_open")
	await tap("vet_1")
	await tap("pause")
	await tap("vet_stop")
	test(l.active and l.kind=="memory" and l.level==2 and l._pos().distance_to(origin)<.001,"return to exact place")
	test(g.page=="arena14" and a.results[1].status=="Уход","withdrawal")
	await tap("vet_1")
	test(a.active,"second challenge")
	g.hp=1.
	g.save_game()
	g.queue_free()
	await process_frame
	await setup()
	g.command("continue")
	l=g.locals
	test(l.active and l.kind=="memory" and l.level==2 and l._pos().distance_to(origin)<.001,"interrupted match returns to doorway")
	test(not g.arena14.active and g.hp>1 and p.kit[1]==0 and g.potions==2,"interrupted loadout not persisted")
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(uid))
	print("ARENA14 ",checks," checks, errors ",errors.slice(0,10))
	quit(0 if errors.is_empty() else 1)
