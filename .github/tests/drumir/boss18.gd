extends SceneTree

# Exercise real rooms, wall rectangles, AI, the shared impact clock and HUD.
# Health thresholds are set in the geometry sweep. The three class duels
# below play from full health using movement and combat inputs only.
const Vault=preload("res://delves/vaults.gd")
const District=preload("res://journey/locations.gd")
var g
var l
var f:Dictionary
var d
var origin:Vector2
var checks:=0
var failed:=0
var rooms:=0
var schools:={}
var path:="user://boss18-%d.cfg"%Time.get_ticks_usec()
var shots:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if ok:return
	failed+=1
	if failed<15:push_error("%s (%d, vault=%s)"%[label,l.region,l.vault])

func capture(label:String):
	g.update_camera(1.)
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	var panel:=Rect2(g.hud.size.x*.5-213,97,426,47)
	check(g.hud.zones.has("guide_open"),"dungeon HUD visible")
	for id in g.hud.zones:
		check(not panel.intersects(g.hud.zones[id]),"warning occludes "+id)
	check(g.camera.is_position_in_frustum(g.floor_pos(d.refuge,.18)),"refuge visible")
	if not shots.is_empty() and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(shots+"/guardian-"+label+".png")

func room(i:int,vault:=false):
	l.enter(i,"dungeon",99,"",false,vault)
	# Isolate the boss from patrols, without awarding patrol loot.
	f={}
	for enemy in g.foes:
		if enemy.kind=="boss":f=enemy
		else:
			enemy.dead=true
			enemy.node.hide()
	check(not f.is_empty(),"boss spawn")
	d=l.hollows.guardian
	origin=g.xz(f.node.position)
	for axis in [Vector2.RIGHT,Vector2.DOWN,Vector2.UP,Vector2.LEFT]:
		var spawn:Vector2=origin+axis*2.54
		if not l.clear_path(origin,spawn,.345):continue
		g.hero.position=g.floor_pos(spawn)
		break
	g.grace=0.
	g.hp=g.max_hp
	g.move_dir=Vector2.ZERO
	check(l._pos().distance_to(origin)<3.,"arena setup")

func telegraph():
	for n in 180:
		if d.casting:return
		g.step(1./30.)
	check(false,"missing telegraph")

func geometry():
	var marks:PackedVector2Array=f.hunt.targets.duplicate()
	check(not marks.is_empty() and marks.size()<=6,"bounded sigil count")
	for mark in marks:check(l.clear_path(g.xz(f.node.position),mark,.08),"wall clips warning")
	check(d.refuge.is_finite() and l.clear_path(l._pos(),d.refuge,.345),"walkable escape")
	check(d._outside(d.refuge,f,.2),"safe guidance")
	check(f.wind-f.duration*.34>1.,"full reaction window")
	var before:float=g.hp
	for n in 63:
		if not d.casting:break
		var axis:Vector2=d.refuge-l._pos()
		g.move_dir=axis.normalized() if axis.length()>.15 else Vector2.ZERO
		g.step(1./30.)
		if f.hunt.targets!=marks:
			check(false,"retargeted a locked cast")
			break
	g.move_dir=Vector2.ZERO
	check(not d.casting and g.hp==before,"escape on foot")
	if not d.follow:check(f.get("breach",0.)>0.,"earned counter")

func sweep(i:int,vault:=false):
	room(i,vault)
	schools[d.school]=true
	rooms+=1
	check(d.phases==(2 if i<3 else 3),"introductory phase count")
	for phase in range(1,d.phases+1):
		f.hp=f.maximum*(1.-(phase-1.)/d.phases-.01)
		telegraph()
		if not d.casting:return
		check(d.phase==phase,"phase transition")
		check(d.follow==(phase==3),"chain confined to final phase")
		if not vault and i in [0,3,4,6,9] and phase==2:await capture(str(i))
		geometry()
		if phase==3:
			telegraph()
			if not d.casting:return
			check(not d.follow,"single follow-up")
			geometry()
		# Return to the centre of the arena for the next threshold.
		g.motion.stop()
		g.hero.position=g.floor_pos(origin+Vector2.RIGHT*1.75)
		if not l.valid(l._pos(),.345):g.hero.position=g.floor_pos(origin+Vector2.DOWN*1.75)
		check(g.motion.hit(f,100.,false)==135. and f.breach==0.,"single counter charge")
	await process_frame

func defense():
	room(3)
	f.hp=f.maximum*.23
	telegraph()
	var wind:float=f.wind
	g.command("pause")
	g._physics_process(.35)
	check(g.page=="pause" and f.wind==wind,"pause freezes warning")
	g.panel("")
	var hp:float=g.hp
	f.stun=.5
	for n in 62:g.step(1./30.)
	check(not d.follow and not d.casting and g.hp==hp,"stun cancels the whole chain")
	await process_frame
	room(3)
	telegraph()
	for n in 110:
		if f.wind-f.duration*.34<.1:break
		g.step(1./60.)
	hp=g.hp
	g.action(1,l._pos().direction_to(g.xz(f.node.position)))
	for n in 10:g.step(1./60.)
	check(f.stun>0. and g.hp==hp,"timed guard parries sigil")
	# Finish the guard animation before tearing down its shield trail.
	for n in 35:g.step(1./60.)
	await process_frame
	room(3)
	telegraph()
	for n in 110:
		if f.wind-f.duration*.34<.08:break
		g.step(1./60.)
	hp=g.hp
	g.action(2,Vector2.DOWN)
	for n in 10:g.step(1./60.)
	check(g.counter_time>0. and g.hp==hp,"timed roll through sigil")
	await process_frame
	room(3)
	telegraph()
	hp=g.hp
	for n in 100:g.step(1./60.)
	check(g.hp<hp,"remaining inside takes damage")
	await process_frame
	room(3)
	telegraph()
	hp=g.hp
	var point:Vector2=l._pos().lerp(g.xz(f.node.position),.5)
	l.nav.walls.append(Rect2(point-Vector2(.04,.04),Vector2(.08,.08)))
	for n in 100:g.step(1./60.)
	check(g.hp==hp,"wall intercepts a released sigil")
	await process_frame

func duel(job:int):
	g.build.job=job
	g.build.preset()
	g.refresh_gear()
	# The same starter guardian for all three classes, in independent runs.
	l.marks.clear()
	room(0)
	var silver:int=g.town.data.silver
	var sec:=0.
	for n in 3000:
		if f.dead or g.hp<=0.:break
		var to:Vector2=g.xz(f.node.position)-l._pos()
		if d.casting and not d._outside(l._pos(),f,.22):
			g.move_dir=l._pos().direction_to(d.refuge)
		else:
			g.move_dir=to.normalized() if to.length()>1.4 else Vector2.ZERO
			if to.length()<(5.6 if job==1 else 1.92):g.action(0,to.normalized())
			if f.wind>0. and f.style=="cleave" and f.wind/f.duration<.55:g.action(1,to.normalized())
			if f.wind>0. and f.style=="smash" and f.wind/f.duration<.42:g.action(2,to.normalized())
		g.step(1./60.)
		sec+=1./60.
	check(f.dead and l.done("boss") and g.hp>0.,"class %d victory"%job)
	print("BOSS18 class ",job," finished in ",snappedf(sec,.01),"s, HP ",g.hp)
	if not f.dead:return
	var reward:=[g.town.data.silver,g.town.data.xp]
	l.kill(f)
	check(g.town.data.silver>silver and reward==[g.town.data.silver,g.town.data.xp],"single payout")
	g.save_game()
	var disk:=ConfigFile.new()
	check(disk.load(path)==OK,"profile on disk")
	var stored=District.new()
	stored.setup(g)
	stored.read_save(disk)
	check(stored.done("boss"),"victory persisted")
	l.enter(0,"dungeon",99)
	check(l.done("boss") and not g.foes.any(func(e):return e.kind=="boss"),"no respawn on reload")
	await process_frame

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.hud.touch=true
	g.draft.preset()
	g.command("enter")
	l=g.locals
	for i in 36:
		await sweep(i)
		if Vault.rule(i) in [Vault.DUEL,Vault.WARDEN]:await sweep(i,true)
	check(schools.size()==5 and rooms==49,"regional coverage")
	await defense()
	for job in 3:await duel(job)
	g.queue_free()
	await process_frame
	for file in [path,path+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("BOSS18 ",rooms," arenas, ",checks," checks, ",failed," failures")
	quit(1 if failed else 0)
