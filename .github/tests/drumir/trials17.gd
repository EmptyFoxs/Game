extends SceneTree

# Class exam smoke test. All five stages run in the actual Eastern Castle
# encounter. Drive the stick and class actions, with no forced hit or kill.
const Growth=preload("res://progression/growth.gd")
var g
var t
var a
var errors:=[]
var checks:=0
var uid:="user://trials17-%d.cfg"%Time.get_ticks_usec()
var shots:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors.append(label)
		if errors.size()<10:push_error(label)

func spawn():
	g=load("res://world.tscn").instantiate()
	g.save_path=uid
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sound.set_enabled(false)
	g.hud.touch=true
	t=g.trials17
	a=g.arena14
	await process_frame

func capture(label:String):
	if shots.is_empty() or DisplayServer.get_name()=="headless":return
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots+"/"+label+".png")

func tap(key:String):
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	var h=g.hud
	check(h.zones.has(key),"Tap target "+key)
	if not h.zones.has(key):return
	for name in h.zones:
		var box:Rect2=h.zones[name]
		check(Rect2(Vector2.ZERO,h.size).encloses(box),"bounds "+name)
		for other in h.zones:
			if name<other:check(not box.intersects(h.zones[other]),name+" overlaps "+other)
	var point:Vector2=h.zones[key].get_center()
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=0
		e.pressed=down
		e.position=point
		h._input(e)

func rank_up(level:int):
	g.town.data.xp=Growth.threshold(level)
	g.refresh_gear()

func move():
	var p:Vector2=g.xz(g.hero.position)
	if t.hazard.is_finite() and t.strike-a.seconds<.85:
		# A roll may be unavailable after crossing several runes. Stop
		# swinging early and walk out, respecting the edge of the arena.
		var out:Vector2=t.hazard.direction_to(p)
		if out.is_zero_approx() or a.CENTER.distance_to(t.hazard+out*(t.BLAST+.4))>a.RADIUS-g.body_radius(g.hero):
			out=t.hazard.direction_to(a.CENTER)
			if out.is_zero_approx():out=Vector2.RIGHT
		g.move_dir=out if p.distance_to(t.hazard)<t.BLAST+.35 else Vector2.ZERO
		if t.strike-a.seconds<.22 and p.distance_to(t.hazard)<=t.BLAST:g.action(2,out)
		return
	var pos:=Vector2.INF
	var distance:=INF
	for f in g.foes:
		if f.dead or f.veiled or a.shielded(f):continue
		var to:Vector2=g.xz(f.node.position)
		if to.distance_to(p)<distance:
			distance=to.distance_to(p)
			pos=to
	if a.veil>0.:
		var where:Vector2=g.xz(g.foes[2].node.position)
		if p.distance_to(where)<6.3:g.command("vet_light")
		elif t.needs_light() and t.opened==t.COUNT[t.running]:
			g.move_dir=p.direction_to(where)
			return
	if t.opened<t.COUNT[t.running]:
		var mark:Vector2=t.rune()
		g.move_dir=p.direction_to(mark)
		if g.build.job==2 and p.distance_to(mark)<2.2:g.action(2,g.move_dir)
		elif p.distance_to(mark)<.81:
			g.move_dir=Vector2.ZERO
			if g.build.job==0:g.action(1,Vector2.UP)
			elif g.build.job==1:g.action(0,p.direction_to(pos) if pos.is_finite() else Vector2.UP)
		return
	if distance==INF:
		g.move_dir=Vector2.ZERO
		return
	var axis:=p.direction_to(pos)
	g.move_dir=axis if distance>1.25 else Vector2.ZERO
	if distance<4. and not g.history.is_empty() and g.cooldown[3]<=0.:g.action(3,axis)
	if distance<4.:
		for i in 4:
			if g.paths.cd[i]<=0. and g.mana>=g.paths.cost(i):g.command("mastery"+str(i),axis)
	if distance<(6.3 if g.build.job==1 else 1.82):g.action(0,axis)
	if distance<2.5 and g.powder_cd<=0.:g.action(5,axis)

func fight():
	for frame in 3610:
		if not a.active:break
		if frame%4==0:move()
		g.step(1./60.)
	g.move_dir=Vector2.ZERO

func check_breath():
	# Arena matches have their own clock. Spend a real roll, then attack
	# across the end of the rest delay before taking a breath.
	var full:float=g.tempo.stamina
	g.action(2,Vector2.DOWN)
	var spent:float=g.tempo.stamina
	check(g.state=="dodge" and spent==full-g.tempo.COST[2],"roll spends stamina")
	for i in 18:g.step(1./60.)
	var rest:float=g.tempo.rest
	g.command("pause")
	g.step(.25)
	check(g.page=="pause" and g.tempo.rest==rest,"pause freezes stamina delay")
	g.command("resume")
	for i in 15:g.step(1./60.)
	check(g.tempo.rest>0. and g.tempo.stamina==spent,"no recovery during rest delay")
	g.action(0,Vector2.DOWN)
	var cd:float=g.cooldown[2]
	for i in 12:g.step(1./60.)
	check(g.state=="attack" and g.tempo.rest==0. and g.cooldown[2]<cd,"cooldowns tick through swing")
	check(g.tempo.stamina==spent,"no recovery during swing")
	for i in 42:g.step(1./60.)
	check(g.state=="idle" and g.tempo.stamina>spent and g.tempo.stamina<full,"stamina recovers gradually at rest")

func inspect():
	g.command("track16_open")
	await capture("trials-tracker")
	await tap("heirs")
	await capture("trials-hub")
	await tap("trials17")
	await capture("trials-locked")
	await tap("heirs")
	await tap("heirs_back")
	check(g.page=="tracker","return to journal")
	await tap("heirs")
	await tap("trials17")
	g.command("trials17:go")
	check(g.page=="trials17" and not a.active and t.won()==0,"entry locked")
	await tap("trials17:skills")
	await tap("talent_path1")
	await tap("talent_back")
	check(g.page=="trials17" and g.paths.active()>=0,"configure talents and return")
	rank_up(100)
	await tap("trials17:pick4")
	g.command("trials17:go")
	check(not a.active,"no skipped stages")
	await tap("trials17:pick0")
	await tap("trials17:go")
	check(a.active and a.trial and a.shielded(g.foes[2]),"real battle")
	await capture("trials-battle")
	var disk:=FileAccess.get_file_as_bytes(uid)
	await tap("pause")
	g.step(.2)
	check(a.seconds==0. and g.page=="pause","timer paused")
	g.save_game()
	check(FileAccess.get_file_as_bytes(uid)==disk,"profile protected")
	await tap("vet_stop")
	check(g.page=="trials17" and t.won()==0,"no reward for withdrawal")
	g.command("trials17:go")
	check_breath()
	a.seconds=a.LIMIT
	g.step(.02)
	check(not a.active and t.won()==0,"timeout")
	g.command("trials17:go")
	g.hp=0.
	g.step(.02)
	check(not a.active and t.won()==0 and g.hp>0.,"death returns safely")

func run():
	await spawn()
	g.command("enter")
	await inspect()
	for job in 3:
		g.build.job=job
		g.build.preset()
		var branches:Array=range(4) if OS.get_environment("ALL_TRIALS")=="1" else [job]
		for branch in branches:
			t.fresh()
			g.paths.fresh()
			g.paths.selected=branch
			g.paths.points[branch]=[5,5,5]
			var scores:=[]
			var initial:int=g.town.data.silver
			for i in 5:
				g.command("trials17:pick%d"%i)
				rank_up(t.level(i)-1)
				g.command("trials17:go")
				check(not a.active and t.won()==i,"level gate %d"%i)
				rank_up(t.level(i))
				g.hp=g.max_hp-9.
				g.mana=g.max_mana-12.
				g.potions=1
				var old:=[g.hp,g.mana,g.potions,g.town.data.xp,g.town.data.silver,g.paths.kit_name(),g.play_time]
				if job==1 and i==3:await capture("trials")
				g.command("trials17:go")
				check(a.active and t.running==i,"level permitted %d"%i)
				if not a.active:break
				fight()
				scores.append(snappedf(a.seconds,.01))
				check(t.won()==i+1 and t.opened==t.COUNT[i],"fight %s %d, seals %d, %s"%[g.paths.title(),i,t.opened,t.result])
				if t.won()!=i+1:break
				check(g.in_city and g.page=="trials17","returned to town")
				check(old==[g.hp,g.mana,g.potions,g.town.data.xp,g.town.data.silver-t.prize(i),g.paths.kit_name(),g.play_time],"returned hero and unique reward")
				if i>=3:check(a.reveals>=1,"torch used")
				await process_frame
			print("TRIALS17 ",g.paths.title()," ",scores," ",t.result)
			if t.won()==5:
				check(g.town.data.silver-initial==125 and t.objective().done,"five rewards")
				g.command("trials17:pick0")
				g.command("trials17:go")
				fight()
				check(t.result.begins_with("Новый") or t.result.begins_with("Победа"),"replay victory")
				check(g.town.data.silver-initial==125 and t.won()==5,"no repeated prize")
			await process_frame
	var stored:=ConfigFile.new()
	check(stored.load(uid)==OK,"save on disk")
	var copied=g.profiles.transfer.decode(g.profiles.transfer.encode(stored))
	check(copied!=null,"transfer codec")
	var best:Array=t.record.duplicate()
	t.read_save(ConfigFile.new())
	check(t.won()==0 and t.record.is_empty(),"0.16 migration")
	if copied!=null:
		t.read_save(copied)
		check(t.won()==5 and t.record==best,"evolution credits and times persisted")
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(uid))
	print("TRIALS17 checks ",checks," errors ",errors.slice(0,10))
	quit(0 if errors.is_empty() else 1)
