extends SceneTree

# All 30 moves use real targets, collision, loadout commands and cooldowns.
# Keep world clocks stopped except for explicit advances in the four
# delayed cases, so this also exercises simultaneous orbit and trap effects.
var g
var p
var e
var errors:=[]
var checks:=0
var uid:="user://evolve-%d.cfg"%Time.get_ticks_usec()
var capture:=OS.get_environment("CAPTURE")
const BASE=100000

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,msg:String):
	checks+=1
	if ok:return
	if errors.size()<20:push_error(msg)
	errors.append(msg)

func redraw():
	g.hud.queue_redraw()
	await process_frame
	await process_frame

func tap(key:String):
	await redraw()
	var h=g.hud
	check(h.zones.has(key),"missing "+key)
	if not h.zones.has(key):return
	for k in h.zones:
		var box:Rect2=h.zones[k]
		check(Rect2(Vector2.ZERO,h.size).encloses(box),"clipped "+k)
		check(box.size.y>=60,"small "+k)
		for b in h.zones:
			if k<b:check(not box.intersects(h.zones[b]),k+" overlaps "+b)
	var center:Vector2=h.zones[key].get_center()
	for down in [true,false]:
		var ev:=InputEventScreenTouch.new()
		ev.index=0
		ev.pressed=down
		ev.position=center
		h._input(ev)

func menu():
	g.command("enter")
	g.build.job=1
	g.build.preset()
	p.selected=0
	g.command("heirs")
	g.command("evolve17")
	check(g.page=="evolve17" and paused,"open evolution book")
	await tap("evolve17:pick:2")
	g.command("evolve17:ink:2")
	check(e.seals.is_empty(),"no free evolutions on an old save")
	g.town.data.xp=g.town.Growth.threshold(20)
	g.trials17.cleared=1
	await tap("evolve17:ink:2")
	check(e.mode(2)==2,"fourth lightning hop")
	await tap("evolve17:pick:15")
	g.command("evolve17:ink:0")
	check(e.mode(15)==-1 and e.seals.size()==1,"one trial buys only one evolution")
	g.town.data.xp=g.town.Growth.threshold(80)
	g.trials17.cleared=4
	await tap("evolve17:ink:0")
	await tap("evolve17:pick:24")
	await tap("evolve17:ink:1")
	await tap("evolve17:pick:2")
	if not capture.is_empty():
		await redraw()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(capture+"/evolve.png")
	await tap("evolve17:remove")
	check(e.seals.size()==2 and e.mode(2)<0,"refund")
	await tap("evolve17:ink:1")
	await tap("evolve17:ink:2")
	check(e.seals.size()==3 and e.mode(2)==2 and e.mode(15)==0,"replace one seal")
	p.engage()
	g.command("evolve17:remove")
	g.command("evolve17:ink:0")
	check(e.mode(2)==2,"battle lock")
	p.reset_combat()
	var cfg:=ConfigFile.new()
	check(cfg.load(uid)==OK,"persistent profile")
	var transfer=g.profiles.transfer
	var imported=transfer.decode(transfer.encode(cfg))
	check(imported!=null,"mobile code roundtrip")
	e.fresh()
	if imported!=null:
		g.trials17.read_save(imported)
		e.read_save(imported)
		check(e.seals=={2:2,15:0,24:1},"restore seals")
	p._kit(1)
	check(e.mode(p.skill_id(0))==0,"second kit uses same move")
	p.selected=3
	check(p.id_for(7)==2 and e.mode(p.id_for(7))==2,"cross specialization")
	g.build.job=2
	e.read_save(cfg)
	check(e.seals.is_empty(),"other class ignores saves")
	g.build.job=1
	cfg.set_value("evolve17","seals",{0:1,2:"2",3:0,14:2,9:4,16:1,15:1,24:0,25:0,26:2})
	e.read_save(cfg)
	check(e.seals.size()==4 and e.mode(0)<0 and e.mode(2)<0 and e.mode(9)<0,"sanitize overfilled and foreign saves")
	e.read_save(ConfigFile.new())
	check(e.seals.is_empty(),"legacy save")
	await tap("heirs")
	check(g.page=="heirs","return to hub")
	g.panel("")

func mount_move(id:int):
	g.build.job=(id%6)/2 if id<12 else ((id-12)%9)/3
	g.build.preset()
	g.quest_taken=true
	p.fresh()
	p.selected=id%2+2*(id/6) if id<12 else 0
	g.spawn_stage(1)
	g.hero.position=Vector3.ZERO
	g.face=Vector2.UP
	g.update_camera(1.)
	g.weapon_bonus=0.
	g.gift=-1
	var moves:Array=e.ids()
	check(moves.size()==10 and moves.has(id),"pool "+str(id))
	p.loadout[p.selected][0]=moves.find(id)
	check(p.skill_id(0)==id,"equipped "+str(id))

func prepare(seal:int,id:int):
	e.fresh()
	g.reset_combat()
	g.elements.enter()
	g.dismiss()
	g.history.clear()
	g.effects.clear()
	g.floating.clear()
	g.cooldown.fill(1.)
	g.invulnerable=0.
	g.powder_cd=8.
	g.hp=g.max_hp*.6
	g.mana=g.max_mana-20.
	for i in g.foes.size():
		var f=g.foes[i]
		f.node.position=Vector3(0.,0.,1.05+i*.6)
		f.dead=false
		f.active=false
		f.stun=0.
		f.wind=0.
		f.shove=Vector2.ZERO
		# Keep posture procs independent of the damage comparison.
		f.pressure=0.
		f.breach=0.
		f.brace=1.
		f.hp=BASE
		f.maximum=BASE
		f.erase("rime_until")
	if seal>=0:e.seals[id]=seal

func effect(id:int,n:int)->float:
	prepare(n,id)
	var f=g.foes[0]
	check(p.cast(0) and p.cd[0]>0. and not p.cast(0),"one cast %d/%d"%[id,n])
	if id in [11,25,28]:
		# Pending effects must not inherit later choices.
		e.fresh()
		p.tick(.47)
	if n==e.BIND:
		var minimum:float={1:2.1,8:3.1,21:1.8,24:2.1,25:.35,27:1.22,28:1.9}.get(id,.7)
		check(f.stun+.00001>=minimum,"control %d = %.2f"%[id,f.stun])
	return BASE-f.hp

func changed(id:int):
	prepare(e.ALTER,id)
	var f=g.foes[0]
	var mana:float=g.mana
	var hp:float=g.hp
	if id==7:f.hp=BASE*.5
	if id==17:g.history.append({"time":0.,"face":g.face,"duration":.5,"combo":0,"cast":true,"weak":false,"grip":0})
	if id==18:f.stun=.8
	if id==27:f.kind="boss"
	if id==29:f.hp=1
	check(p.cast(0),"form cast "+str(id))
	var a=p.arts
	var second=g.foes[1]
	match id:
		0:check(g.counter_time==2.,"mirror counter")
		1:check(f.shove.length()>=7.9,"quake")
		2:check(a.conductors.size()==4 and g.foes[3].hp<BASE,"extra conductor")
		3:check(g.invulnerable==.8,"shade")
		4:check(g.mana==mana-p.cost(0)+9,"siphon")
		5:check(g.cooldown[2]==0.,"roll")
		6:check(is_equal_approx(g.hp,hp+g.max_hp*.24) and a.regen==0.,"instant oath")
		7:check(f.hp==BASE*.5-roundi(120.*p.power()),"execution threshold %s %s vs %s"%[f.hp,p.power(),BASE*.5-roundi(120.*p.power())])
		8:check(a.ward==1.5,"frozen armor")
		9:check(g.hp>hp and g.mana==g.max_mana,"conversion")
		10:check(g.powder_cd==3.,"fuse")
		11:
			p.tick(2.25)
			check(a.poison_steps==0 and f.hp==BASE-5*roundi(18.*p.power()),"five fast ticks %s %s %s vs %s"%[f.hp,p.power(),a.poison_steps,BASE-5*roundi(18.*p.power())])
		12:check(a.regen==3.,"renewal")
		13:check(g.counter_time==2.,"pull counter")
		14:check(g.mana==mana-p.cost(0)+16,"rally")
		15:check(second.hp==BASE-roundi(24.*p.power()) and g.foes[2].hp==BASE,"split star")
		16:check(not g.elements.pools.is_empty() and g.elements.pools[0].kind=="burn","oil")
		17:check(g.ghost!=null,"automatic summon")
		18:check(g.cooldown[2]==0.,"opening")
		19:check(a.regen==2.,"smoking")
		20:check(g.mana==mana-p.cost(0)+8,"dew")
		21:check(second.hp==BASE-roundi(18.*p.power()) and g.foes[2].hp==BASE,"ram splash")
		22:check(g.foes[3].hp<BASE,"sweep")
		23:check(is_equal_approx(g.hp,hp+g.max_hp*.1),"fortress")
		24:check(g.elements.grip(g.xz(f.node.position))<1.,"ice")
		25:
			p.tick(.47)
			check(a.orbit.is_empty() and g.foes[2].hp<BASE and g.foes[3].hp==BASE,"three-way volley")
		26:check(second.shove.y<0.,"implode")
		27:check(g.mana==mana,"boss refund")
		28:
			check(a.mine.radius==2.3,"sensor")
			p.tick(.47)
			check(a.mine.is_empty() and g.foes[3].hp<BASE,"wide blast")
		29:check(f.dead and g.cooldown[2]==0. and g.mana==mana-p.cost(0)+12,"last word")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=uid
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sound.set_enabled(false)
	p=g.paths
	e=g.evolve17
	await process_frame
	await menu()
	g.town.data.xp=g.town.Growth.threshold(100)
	g.trials17.cleared=5
	for id in 30:
		mount_move(id)
		var normal:=effect(id,-1)
		var force:=effect(id,e.FORCE)
		check(force>normal and (normal==0 or absf(force-normal*1.18)<2.),"power %d = %s vs %s"%[id,force,normal])
		effect(id,e.BIND)
		changed(id)
		if id%4==3:await process_frame
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(uid))
	print("EVOLVE17 30 moves x 3 choices, ",checks," checks, ",errors.size()," failed")
	quit(1 if errors.size()>0 else 0)
