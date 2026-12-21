extends SceneTree
var g
var e
var fx
var errors:=0
var checks:=0
var path:="user://elements_%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors+=1
		push_error(label)

func scene(id:=2):
	g.town.fresh()
	g.town.data.xp=3111
	g.build.job=(id%6)/2 if id<12 else ((id-12)%9)/3
	g.build.preset()
	g.quest_taken=true
	g.paths.fresh()
	g.spawn_stage(1)
	g.panel("")
	g.hero.position=Vector3(0,0,12)
	g.weapon_bonus=0.
	g.gift=-1
	g.mana=g.max_mana
	g.hp=g.max_hp
	g.hud.touch=true
	var marks:=[Vector3(0,0,-1.8),Vector3(-1.37,0,-2.4),Vector3(1.6,0,-2.54),Vector3(-.5,0,-3.7)]
	for i in g.foes.size():
		var f=g.foes[i]
		f.node.position=g.hero.position+marks[i]
		f.hp=1500
		f.maximum=1500
		f.active=true
		f.node.pose(.01,"idle",0.)
		g.aim(f.node,Vector2(marks[i].x,marks[i].z).normalized()*-1.)
	var p=g.paths
	p.selected=id%2+2*(id/6) if id<12 else 0
	for n in 10:
		if p.id_for(n)==id:p.loadout[p.selected]=[n,1 if n==0 else 0]
	check(p.skill_id(0)==id,"Equipped "+str(id))
	g.update_camera(1.)
	e.refill=0.
	e.flask=0
	e.props.pending=false

func render():
	g.hud.queue_redraw()
	await process_frame
	await process_frame

func snapshot(label:String):
	if OS.get_cmdline_user_args().is_empty():return
	await render()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]+"/"+label+".png")

func tap(id:String):
	await render()
	var h=g.hud
	check(h.zones.has(id),"UI "+id+" on "+g.page)
	if h.zones.has(id):
		h.press(2,h.zones[id].get_center())
		h.lift(2)

func codex():
	g.panel("atlas15")
	await tap("elem15")
	check(g.page=="elem15","Open codex")
	for i in 7:
		await tap("elem15_recipe_"+str(i))
		check(e.codex.pick==i,"Page %d"%i)
	for i in [0,2,1]:
		await tap("elem15_flask_"+str(i))
		check(e.flask==i,"Pick flask %d"%i)
	await snapshot("codex")
	var c:=ConfigFile.new()
	e.write(c)
	e.flask=2
	e.read_save(c)
	check(e.flask==1,"Flask save")
	c.set_value("elements","flask","wrong")
	e.read_save(c)
	check(e.flask==0,"Invalid flask rejected")
	await tap("elem15_back")
	check(g.page=="atlas15","Exit codex")

func paint():
	for quality in [0,2]:
		g.quality=quality
		fx._process(.016)
		var brush=fx.arcana
		check(brush.mesh.get_surface_count()==1 and not brush.drawing and brush.stroke_lane==0.,"Single finished ribbons surface")
		if brush.mesh.get_surface_count()!=1:continue
		var set=brush.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var valid:=true
		for v in set:
			if not v.is_finite():valid=false
		check(valid and set.size()>18,"Finite particles")

func elemental():
	scene(2)
	var p:=Vector2(0,9.33)
	e.spill("water",p,2.32)
	e.spill("water",p+Vector2.LEFT,2.32)
	g.history=[{"time":0.,"face":Vector2.UP,"duration":.55,"combo":0,"cast":true,"weak":false}]
	g.summon(Vector2.UP)
	check(g.ghost!=null and g.paths.cast(0),"Chain plus Echo")
	for i in 4:
		var expected:int=roundi(g.paths.power()*18.)
		if i in [0,1,3]:expected+=roundi(52.*g.paths.power())
		if i==0:expected+=roundi(22.*g.paths.power())
		check(g.foes[i].hp==1500-expected,"Water conducts exactly once, victim "+str(i))
	e.step(.17)
	paint()
	await snapshot("charge")
	scene(8)
	e.spill("water",p,2.32)
	check(g.paths.cast(0) and e.pools[0].kind=="ice","Cold transforms water")
	check(e.grip(p)<.2 and e.grip(p+Vector2.RIGHT*3.)==1.,"Traction is local")
	var f=g.foes[1]
	check(e.outgoing(f,100.,false)==100. and is_equal_approx(e.outgoing(f,100.,true),135.) and is_equal_approx(e.outgoing(f,100.,true),115.),"Shatter once, exposed armour")
	e.step(.26)
	paint()
	await snapshot("frost")
	e.ignite(p,1.4)
	check(e.pools[0].kind=="water" and e.grip(p)==1.,"Ice thaws with heat")
	f.stun=0.
	f.wind=.58
	e.ignite(p,1.4)
	check(e.pools.is_empty() and f.stun>=1.09 and f.wind==0.,"Steam interrupts windup")
	e.step(.22)
	paint()
	scene(16)
	e.spill("oil",p,2.3)
	check(g.paths.cast(0) and e.pools[0].kind=="burn","Ash ignites oil")
	var initial:int=g.foes[0].hp
	e.step(.29)
	paint()
	await snapshot("burn")
	for i in 225:e.step(1./60.)
	check(e.pools[0].kind=="ash" and g.foes[0].hp<=initial-48,"Eight fire pulses, then char")
	for i in 361:e.step(1./60.)
	check(e.pools.is_empty(),"Char expires")
	scene(11)
	check(g.paths.cast(0) and g.paths.arts.poison_steps==5,"Apply needle")
	g.powder_mark={"start":Vector2(0.,12.),"target":p,"dir":Vector2.UP,"time":.48}
	g.update_powder(.01)
	check(g.paths.arts.poison_steps==0 and g.paths.arts.poison.is_empty(),"Explosion spends poison")
	check(g.foes[0].hp<1400 and g.foes[2].hp<1400,"Poison blast area")
	e.step(.14)
	paint()
	await snapshot("poison")

func objects():
	scene()
	g.spawn_stage(2)
	e.step(.016)
	check(e.props.items.size()>=5,"Legacy battlefield has cover")
	var at:=Vector2(-1.44,-11.24)
	check(e.nearest_prop(at,.5)==at and e.bear_smash(at,.72),"Bear breaks nearest object")
	check(e.pools.size()==1 and e.pools[0].kind=="oil","Amber barrel contains oil")
	check(not e.bear_smash(at,.72),"No duplicate break")
	var gate:=Vector2(-3.22,-13.78)
	var fence:=Vector2(-5.35,-13.51)
	check(e.nearest_prop(gate,.3)==gate and e.nearest_prop(fence,.3)==fence,"Gate and palisade active")
	for n in 3:
		var blade:=PackedVector3Array([g.floor_pos(gate+Vector2.DOWN,1.),g.floor_pos(gate+Vector2.UP,1.)])
		g.hero.position=g.floor_pos(gate+Vector2.DOWN*1.12)
		var hit:Dictionary=g.start_hit()
		e.sweep(hit,blade,blade,0,false)
		e.sweep(hit,blade,blade,0,false)
		check(hit.victims.size()==1 and (e.nearest_prop(gate,.3)==null)==(n==2),"Only one hit per swing "+str(n))
	e.smash(fence,.4)
	check(e.nearest_prop(fence,.3)==null,"Crushed palisade")
	var p:=Vector2(3.21,-10.14)
	g.hero.position=g.floor_pos(p+Vector2.DOWN*1.2)
	g.move_unit(g.hero,Vector2.UP)
	check(g.xz(g.hero.position).distance_to(p)>.79,"Barrel blocks movement")
	var victim=g.foes[0]
	victim.node.position=g.floor_pos(p+Vector2.UP*1.4)
	check(e.bolt(p+Vector2.DOWN*1.2,p+Vector2.UP*2.,false,false,victim),"Cover catches bolt before body")
	check(e.pools.back().kind=="water","Bolt burst the water barrel")
	p=Vector2(-6.73,-15.18)
	check(e.arrow(p+Vector2.DOWN*1.6,p+Vector2.UP,.95) and e.nearest_prop(p,.4)==null,"Crate absorbs an arrow")
	e.step(1.2)
	check(e.props.chips.is_empty(),"No leaked splinters")
	g.spawn_stage(2)
	g.hero.position=Vector3(-1.77,0,-9.18)
	e.step(.016)
	g.update_camera(2.)
	await snapshot("objects")
	g.spawn_stage(3)
	check(e.props.items.is_empty() and e.pools.is_empty() and e.aura.sparks.is_empty(),"Changing encounter clears fields")
	scene()
	e.flask=1
	g.action(0,Vector2.UP)
	for n in 50:
		g.update_hero(1./60.)
		g.update_spells(1./60.)
	check(e.refill>19. and e.pools.size()==1,"Ordinary staff hit spills flask")
	e.flask=2
	e.bolt(Vector2.ZERO,Vector2.DOWN,false,false,g.foes[1])
	check(e.pools.size()==1,"Switch does not reset cooldown")

func limits():
	scene(0)
	e.flask=2
	g.foes[0].node.position=g.hero.position+Vector3.FORWARD*1.33
	g.action(0,Vector2.UP)
	for i in 43:g.update_hero(1./60.)
	check(e.pools.size()==1 and e.pools[0].kind=="oil","Sword hit spills one pool")
	scene()
	var source=g.foes[0]
	var hidden=g.foes[1]
	source.node.position=Vector3(2.75,0,5.9)
	hidden.node.position=Vector3(3.75,0,6.26)
	e.spill("water",g.xz(source.node.position),2.4)
	e.conduct([source],1.)
	check(hidden.hp==1500 and source.hp<1500,"Water cannot conduct through the bridge edge")
	for hz in [1,30,60,120]:
		scene()
		var target=g.foes[0]
		var center:Vector2=g.xz(target.node.position)
		e.spill("oil",center,1.)
		e.ignite(center,.55)
		var stop:float=g.impact_time
		var counter:float=g.counter_time
		for n in 4*hz:e.step(1./hz)
		check(e.pools[0].kind=="ash" and target.hp==1452,"Fixed burn pulses at %d Hz"%hz)
		check(g.impact_time==stop and g.counter_time==counter,"No extra hit stop from standing fire")
	scene(8)
	var hit=g.foes[0]
	var p:Vector2=g.xz(hit.node.position)
	e.spill("water",p,1.8)
	g.paths.on_bolt(hit,24.,false,false)
	check(e.pools[0].kind=="ice","Cryomancer converts a pool with a charged bolt")
	e.step(6.01)
	check(e.pools[0].kind=="water","Ice thaws after six seconds")
	g.locals.enter(0,"dungeon")
	e.step(.016)
	check(not e.props.items.is_empty(),"Placed dungeon supplies")
	for item in e.props.items:
		for site in g.locals.sites.values():
			check(site.pos.distance_to(item.p)>2.,"Keeps quest sites clear")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	e=g.elements
	for child in g.hud.get_parent().get_children():
		if child.get_script()==g.Fx:fx=child
	await codex()
	await elemental()
	await objects()
	limits()
	g.queue_free()
	await process_frame
	for file in [path,path+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("ELEMENTS15 ",checks," checks, ",errors," failures")
	quit(0 if errors==0 else 1)
