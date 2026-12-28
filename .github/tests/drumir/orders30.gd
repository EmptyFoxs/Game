extends "requests10.gd"
const Transfer=preload("res://profiles/transfer.gd")

func touch(key:String):
	game.hud.queue_redraw()
	await process_frame
	await process_frame
	var h=game.hud
	verify(h.zones.has(key),"visible "+key)
	if not h.zones.has(key):return
	var box:Rect2=h.zones[key]
	verify(Rect2(Vector2.ZERO,h.size).encloses(box),"fits "+key)
	for k in h.zones:
		if k!=key:verify(not box.intersects(h.zones[k]),key+" clear of "+k)
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=1
		event.position=box.get_center()
		event.pressed=down
		h._input(event)

func select_order(i:int):
	await touch("pause")
	await touch("company23")
	await touch("company23_order"+str(i))
	await touch("company23_back")
	await touch("resume")

func begin(team:Array):
	game=load("res://world.tscn").instantiate()
	game.save_path="user://orders-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	await process_frame
	game.sound.set_enabled(false)
	game.set_process(false)
	game.set_physics_process(false)
	game.hud.touch=true
	game.draft.preset()
	game.draft.job=2
	game.command("enter")
	game.town.data.weapon=3
	game.town.data.armor=3
	game.town.data.bag=2
	game.town.data.xp=game.town.Growth.threshold(10)
	var t=game.trail
	t.index=15
	t.voyage.classic=true
	t.decisions[5]=1
	t.company.party=team.duplicate()
	t.begin()
	verify(t.kind=="ambush" and t.active,"real two-wave ambush")
	game.step(HZ)

func transfer():
	var t=game.trail
	var cfg:=ConfigFile.new()
	verify(cfg.load(game.save_path)==OK,"command committed immediately")
	var tr:=Transfer.new()
	var back=tr.decode(tr.encode(cfg))
	verify(back!=null,"DR28 accepts the order")
	if back==null:return
	var copy=t.company.get_script().new()
	copy.read_save(back)
	verify(copy.tactics.order==t.company.tactics.order and copy.party==t.company.party,"order and party persist")
	verify(copy.tactics.recovery==[0.,0.,0.,0.,0.],"battle wounds end when the scene is rebuilt")
	back.set_value("chronicle","orders30",true)
	copy.read_save(back)
	verify(copy.tactics.order==copy.tactics.AUTO,"invalid order defaults to normal aid")
	back.erase_section_key("chronicle","orders30")
	copy.read_save(back)
	verify(copy.tactics.order==copy.tactics.AUTO,"older saves preserve normal aid")

func defend():
	root.size=Vector2i(640,360)
	await begin([2,3])
	var t=game.trail
	var c=t.company
	var f:Dictionary=game.foes.front()
	var base:float=game.hp
	game.invulnerable=0.
	game.take_hit(32.,f,true)
	var damage:float=base-game.hp
	verify(damage>1.,"uncovered damage")
	game.hp=base
	game.invulnerable=0.
	await select_order(c.tactics.COVER)
	verify(c.tactics.order==1,"cover selected through pause")
	game.take_hit(32.,f,true)
	verify(game.hp>base-damage and game.hp<base,"partial damage with cover")
	verify(c.tactics.recovery[2]==2. and c.tactics.recovery[3]==0.,"priest treats smith's wound")
	verify(c.march.members[2].caption=="Ранен при защите" and c.march.members[3].caption=="Перевязал рану","two distinct responses")
	var saved:float=game.hp
	game.invulnerable=0.
	game.take_hit(32.,f,true)
	verify(game.hp==saved-damage,"wounded and tired allies cannot repeatedly screen strikes")
	game.panel("pause")
	c.tick(t,1.)
	verify(c.tactics.recovery[2]==2.,"pause does not advance healing")
	game.panel("")
	c.tick(t,2.1)
	verify(c.tactics.recovery[2]==0.,"wound expires")
	transfer()
	await discard()

func combined():
	root.size=Vector2i(2400,1080)
	await begin([2,4])
	var t=game.trail
	var c=t.company
	await select_order(c.tactics.COMBINE)
	transfer()
	walk_anchor=Vector2.INF
	blocked_for=0.
	var triggered:=false
	var start:Vector2=game.xz(game.hero.position)
	for frame in 6300:
		if game.page!="" or t.done:break
		drive(t)
		game.step(HZ)
		if c.tactics.cooldown>0.:triggered=true
		if frame%240==0:await process_frame
	verify(triggered,"combination triggered by real enemy behaviour")
	verify(t.done and t.second_party and game.hp>0 and start.distance_to(game.xz(game.hero.position))>5.,"cleared both waves and completed objective")
	await discard()

func alone():
	root.size=Vector2i(800,360)
	await begin([])
	await touch("pause")
	await touch("company23")
	await process_frame
	verify(not game.hud.zones.has("company23_order1"),"solo hero has no squad orders")
	game.command("company23_order1")
	verify(game.trail.company.tactics.order==0,"stale solo order ignored")
	await discard()

func discard():
	game.trail.set_area(false)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.queue_free()
	await process_frame

func start():
	job=2
	await defend()
	await combined()
	await alone()
	print("ORDERS30 ",checks," checks, ",errors," failures")
	quit(int(errors>0))
