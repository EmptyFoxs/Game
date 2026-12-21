extends SceneTree
var g
var l
var uid:="user://secrets_"+str(Time.get_ticks_usec())+".cfg"
var failed:=0
var count:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,msg:String):
	count+=1
	if ok:return
	failed+=1
	if failed<=15:push_error(msg)

func use(k:String):
	g.hero.position=g.floor_pos(l.sites[k].pos)
	g.command("nearby")

func resume():
	g.command("pause")
	g.command("title")
	g.load_profile()
	g.command("continue")
	check(l.active and l.annex,"lost chamber on resume")

func walk(k:String):
	g.command("guide_open")
	g.command("guide_walk:"+k)
	for step in 750:
		if l.target=="":break
		g.invulnerable-=.033333
		g.update_hero(.033333)
		l.tick(.033333)
	check(l.target=="","stuck walking to "+k)

func touch(k:String):
	await process_frame
	await process_frame
	var z:Dictionary=g.hud.zones
	check(z.has(k),"missing "+k)
	if not z.has(k):return
	for button in z:
		check(Rect2(Vector2.ZERO,g.hud.size).encloses(z[button]),"outside viewport "+button)
		for other in z:
			if button<other:check(not z[button].intersects(z[other]),"buttons overlap "+button+" "+other)
	var center:Vector2=z[k].get_center()
	for state in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=0
		event.position=center
		event.pressed=state
		g.hud._input(event)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=uid
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await process_frame
	g.command("enter")
	g.hud.touch=true
	l=g.locals
	l.enter(4,"dungeon")
	check(not l.usable("draft"),"available before chest")
	use("chest")
	check(l.usable("draft") and l.chamber.latch.visible,"draft invisible")
	check(not l.nav.plan(l._pos(),l.sites.draft.pos).is_empty(),"draft unreachable")
	walk("draft")
	check(l.annex and not l.chamber.clock and not l.vault,"entry")
	var fee:int=g.town.data.silver
	walk("lock")
	check(g.page=="district" and l.guide=="lockbox","open lock")
	await touch("cache_pick")
	check(l.guide=="picking","pick")
	l.chamber._pick(l,l.chamber.center(l)+.235)
	check(l.chamber.pins==0 and g.town.data.silver==fee,"failed pin")
	for pin in 3:l.chamber._pick(l,l.chamber.center(l))
	check(g.page=="" and l.chamber.cleared(l) and g.town.data.silver==fee+18,"pick loot")
	resume()
	check(l.chamber.cleared(l) and l.chamber.latch.rotation.x<-.5,"cache respawned")
	use("lock")
	check(g.page=="" and g.town.data.silver==fee+18,"dupe cache")
	walk("backdoor")
	check(not l.annex and l.done("chest") and not l.usable("draft") and not l.done("secret"),"exit with parent floor intact")
	for id in [0,1]:
		l.enter(id,"dungeon")
		use("chest2")
		use("draft")
		use("lock")
		g.gear.materials[5]=0
		if id==1:
			await touch("cache_scroll")
			check(g.page=="district" and not l.chamber.cleared(l),"insufficient essence")
			g.gear.materials[5]=1
		g.command("cache_scroll")
		check(l.chamber.cleared(l) and g.gear.materials[5]==0 and l.marks.has("klop/scroll"),"scroll")
		use("backdoor")
		check(l.done("chest2") and not l.done("chest") and not l.annex,"return")
		await process_frame
	l.enter_vault(4)
	use("chest")
	use("draft")
	use("lock")
	await touch("cache_force")
	for i in 3:await touch("cache_hit")
	check(g.alive_count()==2 and l.done("broken") and not l.done("cache_paid"),"guards")
	use("lock")
	check(not l.done("cache_paid"),"guards cannot be skipped")
	g.damage_foe(g.foes[0],1000000.,Vector2.UP)
	resume()
	check(g.alive_count()==1 and l.done("watch0"),"guard respawn")
	g.damage_foe(g.foes[0],1000000.,Vector2.UP)
	use("lock")
	check(l.done("cache_paid"),"loot after guards")
	use("backdoor")
	check(l.vault and l.done("chest") and not l.done("chest2") and l.objective()=="chest2","original order")
	l.enter_vault(20)
	use("chest")
	use("chest2")
	check(not l.usable("draft"),"premature trial")
	use("secret")
	check(l.usable("draft"),"trial unavailable")
	use("draft")
	check(l.annex and l.chamber.clock,"clock room")
	var stock:int=g.gear.materials[4]
	var pearls:int=g.gear.pearls
	use("heart")
	await touch("chronos_begin")
	check(l.chamber.beat==0 and l.usable("gem0") and not l.usable("gem1"),"first beat")
	var hp:float=g.hp
	g.invulnerable=0.
	g.hero.position=g.floor_pos(Vector2(-3,0))
	l.tick(1.35)
	check(g.hp<hp,"active spikes")
	use("gem0")
	check(l.done("gem0") and g.gear.materials[4]==stock+1,"first crystal")
	l.tick(2.7)
	check(l.chamber.beat==1,"second beat")
	resume()
	check(l.done("gem0") and l.chamber.beat==-1,"timer resume")
	use("heart")
	g.command("chronos_begin")
	check(not l.usable("gem0"),"duplicate crystal")
	for i in 241:l.tick(.05)
	check(l.chamber.beat==-1 and l.usable("heart"),"timeout")
	use("heart")
	g.command("chronos_begin")
	l.tick(4.01)
	g.command("vault_step")
	for i in 160:
		g.invulnerable-=.025
		g.update_hero(.025)
		l.tick(.025)
	check(l.done("gem1") and l.chamber.beat==2,"walk to next crystal")
	use("gem2")
	check(l.chamber.cleared(l) and l.chamber.beat==-1 and g.gear.materials[4]==stock+3 and g.gear.pearls==pearls+1,"final rewards")
	use("backdoor")
	check(not l.annex and l.vault and l.done("secret") and not l.done("relic") and not l.usable("draft"),"original quest")
	use("relic")
	check(l.done("relic"),"relic after trial")
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(uid))
	print("CHAMBERS ",count," checks, ",failed," failures")
	quit(0 if failed==0 else 1)
