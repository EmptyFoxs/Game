extends "dana82.gd"

const Clay=preload("res://saga/clay86.gd")
var outcomes86:=[]

static func move86(run,p:Vector2):
	if not run.failed.is_empty():return
	run.finger(true)
	for j in 95:
		var aim:Vector2=p-run.l._pos()
		if aim.length()<.12:break
		var point:Vector3=run.g.hero.position+Vector3(aim.x,0.,aim.y)
		run.drag.position=run.stick.position+run.g.camera.unproject_position(run.g.hero.position).direction_to(run.g.camera.unproject_position(point))*64.
		run.g.hud._input(run.drag)
		run.frame_inside()
	run.finger(false)
	for j in 3:run.frame_inside()
	run.ok(run.l._pos().distance_to(p)<.24,"reach the tool by stick "+str([p,run.l._pos()]))

static func work86(run,method:int,helped:bool):
	var key:String=Clay.SITES[method]
	await run.revisit(key)
	if not run.failed.is_empty():return
	if not run.ok(Clay.steps(run.g.saga,method)==int(helped),"the siege survivors prepared only their own tool"):return
	var p:Vector2=run.l.sites[key].pos
	move86(run,p)
	# A straight cut through the wheel or a loose lever cannot do the work.
	move86(run,p+Vector2.DOWN*.63)
	await run.press("nearby")
	if not run.ok(Clay.steps(run.g.saga,method)==int(helped),"no sample just for approaching"):return
	for n in range(int(helped),2):
		if method:
			move86(run,p+Vector2.UP*.65)
			move86(run,p+Vector2.DOWN*.65)
		else:
			move86(run,p)
			move86(run,p+Vector2.RIGHT*.71)
			for j in range(1,9):
				if Clay.steps(run.g.saga,method)>n:break
				move86(run,p+Vector2.RIGHT.rotated(j*PI/6.)*.71)
		if not run.ok(Clay.steps(run.g.saga,method)==n+1 and not run.g.saga.ready(),"half-turn or press "+str([n,method,run.l._pos(),run.g.notice])):return
		if not n:
			await run.portable67()
			if not run.ok(Clay.steps(run.g.saga,method)==1 and run.l.sites[key].pos.distance_to(p)<.02,"half-finished sample restored"):return
	if not helped:await run.take("memory-lun-clay-cap-"+str(1-method))
	await run.press("nearby")
	if not run.ok(Clay.prepared(run.g.saga)==method and run.l.saga_site()=="landmark","take the actual sample"):return
	await run.portable67()
	run.ok(Clay.prepared(run.g.saga)==method and not run.g.saga.ready(),"choice restored before a verdict")

static func route86(run,side:int):
	if not run.ok(run.l.region==10 and run.l.kind=="city" and run.l.sites.has_all(Clay.SITES),"both specimens exist outside dialogue"):return
	var a:Vector2=run.l.sites[Clay.SITES[0]].pos
	var b:Vector2=run.l.sites[Clay.SITES[1]].pos
	if not run.ok(a.distance_to(b)>3. and run.g.saga.witness.Rain85.outcome(run.g.saga)==side,"two different places and the right survivors"):return
	if side==0:await repair86(run,side)
	for i in [side,1-side]:
		var key:String=Clay.SITES[i]
		await run.revisit(key)
		if not run.ok(bool(Clay.ready(run.g.saga)&(1<<i)),"saw real sample "+key):return
		if i==side:await run.portable67()
	await run.venue("landmark")
	await run.press("guide_saga")
	await run.press("saga_plaza_mark")
	if not run.ok(not run.g.saga.ready() and run.g.saga.plaza.problem!="" and Clay.prepared(run.g.saga)==-1,"two visits alone cannot advance the objective"):return
	await run.press("saga_close")
	if run.g.page=="district":await run.press("guide_back")
	if not run.ok(run.l.saga_site()==Clay.SITES[side],"the crew suggests the easier tool"):return
	await work86(run,side,true)
	if not run.failed.is_empty():return
	var chosen:=1-side
	await work86(run,chosen,false)
	if not run.failed.is_empty():return
	await run.venue("landmark")
	await run.press("guide_saga")
	await run.press("saga_plaza_mark")
	if not run.ok(run.g.saga.ready() and run.g.saga.witness.history.get(Clay.KEY)==[10,"city",chosen],"proved the real material, overruling the crew"):return
	if side==1:
		await run.press("saga_close")
		if run.g.page=="district":await run.press("guide_back")
		await repair86(run,side)
		await run.menu_action("guide_saga")
	await run.press("saga_pick1")
	await run.press("saga_next")
	await run.press("saga_close")
	if run.g.page=="district":await run.press("guide_back")
	await run.portable67()
	await run.revisit(Clay.SITES[chosen])
	if not run.ok(not run.l.sites.has(Clay.SITES[side]) and run.g.notice==Clay.WORDS[chosen] and run.g.saga.echo(87)==Clay.WORDS[chosen],"distinct aftermath when returning"):return
	await run.take("memory-lun-clay-end-"+str(side))
	run.outcomes86.append(run.g.notice)
	await run.revisit(Clay.REPAIR)
	run.ok(run.g.notice==Clay.REPAIR_WORDS[side] and run.g.saga.traces.get(86)==side and run.g.saga.current()==87 and run.g.saga.paid==87,"independent guard choice survives the revisit")

static func repair86(run,side:int):
	if not run.failed.is_empty():return
	await run.menu_action("guide_saga")
	await run.press("saga_trace")
	await run.press("saga_close")
	await run.venue(Clay.REPAIR)
	await run.press("saga_plaza_clay_clear")
	if not run.ok(run.g.saga.ready() and Clay.trace_ready(run.g.saga),"a physically examined guard"):return
	await run.press("saga_watch" if side else "saga_care")
	if not run.ok(run.g.saga.witness.history.get(Clay.TRACE)==[10,"city",side],"independent repair record"):return
	await run.press("saga_close")

# In the standalone route, step to the side for a clear view of the tool.
# The station must still respond to the nearby action from this angle.
func take(label:String):
	if label.begins_with("memory-lun-clay-cap-") and failed.is_empty():
		var method:=1-int(label.right(1))
		var p:Vector2=l.sites[Clay.SITES[method]].pos
		move86(self,p+Vector2(1.21 if method else -1.23,.0))
	await super.take(label)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://clay86_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 86:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=86
		g.saga.witness.history[g.saga.witness.Rain85.KEY]=[10,"city",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(10)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(10)+Vector2(6,11),"Canyon exterior")
		await road(w.center(10)+l.DOOR,"Canyon gates","door10")
		filming=true
		await route86(self,side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if outcomes86.size()!=2 or outcomes86[0]==outcomes86[1]:failed.append("two consequences")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=4:failed.append("four frames")
	print("CLAY86 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
