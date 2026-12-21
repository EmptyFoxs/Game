extends SceneTree

# Route every move through its normal class loadout. The renderer must not
# change the selected target, hit points, mana, timers or the simulation RNG.
var g
var p
var fx
var checks:=0
var errors:=[]
var uid:="user://art-cues-%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,message:String):
	checks+=1
	if not ok:
		if errors.size()<6:push_error(message)
		errors.append(message)

func equip(id:int):
	g.build.job=(id%6)/2 if id<12 else ((id-12)%9)/3
	g.build.preset()
	g.quest_taken=true
	p.fresh()
	g.spawn_stage(1)
	g.panel("")
	g.hero.position=Vector3.ZERO
	g.mana=g.max_mana
	g.hp=g.max_hp
	for i in g.foes.size():
		var f=g.foes[i]
		f.node.position=Vector3(-.52 if i%2 else .49,0.,1.12+i*.89)
		f.hp=5000
		f.maximum=5000
	p.selected=id%2+2*(id/6) if id<12 else 0
	var slot:=-1
	for j in 10:
		if p.id_for(j)==id:slot=j
	check(slot>=0,"unknown slot %d"%id)
	p.loadout[p.selected]=[slot,1 if slot==0 else 0]
	g.update_camera(1.)
	check(p.skill_id(0)==id and p.cast(0),"cast %d"%id)

func snapshot()->Array:
	var state:=[g.hp,g.mana,p.cd.duplicate(),p.arts.poison_steps,g.effects.size()]
	for f in g.foes:state.append([f.hp,f.stun,f.node.position])
	return state

func inspect(id:int):
	var expected:="lightning" if id==2 else ("starlight" if id==15 else ("technique" if id>=21 else "signature"))
	var events:Array=g.effects.filter(func(e):return e.type==expected and e.get("id",id)==id)
	check(events.size()==(3 if id==2 else 1),"one signature %d"%id)
	if events.is_empty():return
	for quality in [0,2]:
		g.quality=quality
		for phase:float in [.055,.28,.55,.81]:
			for e in events:
				e.life=e.max*(1.-phase)
				if e.has("time"):e.time=e.max*phase
			var before:=snapshot()
			fx._process(.016)
			check(snapshot()==before,"simulation changed while painting %d"%id)
			check(not fx.arcana.drawing and fx.arcana.stroke_lane==0.,"batch not closed %d"%id)
			if phase==.28:check(fx.arcana.mesh.get_surface_count()==1,"missing shared surface %d"%id)
	# Streamed targets can disappear before the last visual frame.
	for e in events:
		if e.has("target"):e.target=null
		if e.has("source"):e.source=null
	fx._process(.016)
	g.panel("pause")
	fx._process(.016)
	check(fx.arcana.mesh.get_surface_count()==0,"pause should hide %d"%id)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=uid
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.command("enter")
	g.town.fresh()
	g.town.data.xp=g.town.Growth.threshold(22)
	p=g.paths
	for child in g.hud.get_parent().get_children():
		if child.get_script()==g.Fx:fx=child
	check(fx!=null,"combat renderer")
	if fx!=null:
		for id in 30:
			equip(id)
			inspect(id)
			if id%5==4:await process_frame
		for id in [25,28]:
			equip(id)
			p.tick(.47)
			fx._process(.016)
			check(fx.arcana.mesh.get_surface_count()==1,"delayed impact %d"%id)
		# No attack flash is left by the final tick. Only the status marker
		# may remain visible at this point, and only on a visible target.
		equip(11)
		p.tick(4.2)
		g.effects.clear()
		fx._process(.016)
		check(p.arts.poison_steps==1 and fx.arcana.mesh.get_surface_count()==1,"last poison bead")
		p.arts.poison.veiled=true
		fx._process(.016)
		check(fx.arcana.mesh.get_surface_count()==0,"hidden foe has no marker")
		p.arts.poison.veiled=false
		p.tick(.05)
		g.effects.clear()
		fx._process(.016)
		check(p.arts.poison_steps==0 and fx.arcana.mesh.get_surface_count()==0,"marker vanishes with poison")
		g.spawn_stage(1)
		fx._process(.016)
		check(g.effects.is_empty() and fx.arcana.mesh.get_surface_count()==0,"stage reset")
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(uid))
	print("VISUAL14 ",checks," checks, ",errors.size()," failed")
	quit(1 if errors.size()>0 else 0)
