extends "portico87.gd"

const Bell=preload("res://saga/bell88.gd")
var returned88:=[]
var patrols88:=[]

func attack88(side:int):
	var at:=Bell.approach(w,side)
	var home:Vector2=w.center(3)
	if not ok(w.region(at)==3 and at.distance_to(home)>24. and w.region(Bell.approach(w,1-side))==3,"two real world approaches"):return
	var group:String=w.packs._quest_key(at)
	var peak:=0
	var required:int=g.saga.needed()
	var before:Vector2=w.pos()
	g.emit_event("kill",3,"stalker")
	if not ok(not g.saga.ready() and g.saga.count==0 and w.pos()==before,"an unrelated encounter cannot advance the job"):return
	await road(at,"Bell hunt "+str(side))
	for i in 1360:
		if g.saga.ready() or not failed.is_empty():break
		var axis:=Vector2.ZERO
		var near:=INF
		var live:=0
		for f in g.foes:
			if f.dead or not f.has("pack") or f.pack.group!=group:continue
			live+=1
			var gap:Vector2=g.xz(f.node.position)-w.pos()
			if gap.length()<near:
				axis=gap
				near=gap.length()
		peak=maxi(peak,live)
		if near<8. and i%6==0 and g.state in ["idle","run"]:_attack(0,axis)
		if near<4.9 and g.powder_cd<=0.:_attack(5,axis)
		if near<7. and g.ghost==null and g.cooldown[3]<=0. and g.history.size()>2 and i%26==0:_attack(3,axis)
		recover()
		advance()
		if i%30==0:await process_frame
	if not ok(peak==required and g.saga.ready() and not g.saga.receipt,"the actual patrol is defeated "+str([peak,required,w.pos(),g.hp,w.packs._ambushes])):return
	for i in 35:advance()
	patrols88.append(at)


func temple88(side:int):
	await road(w.center(3)+Vector2(6,11),"Bell approach")
	await road(w.center(3)+l.DOOR,"Bell gates","door3")
	await venue("temple")
	if not ok(l.kind=="temple" and l.sites.has("witness34") and not g.saga.ready(),"temple entrance grants no credit"):return
	await venue("witness34")
	await press("saga_sign_cloth")
	if not ok(not g.saga.ready() and g.saga.witness.progress.get(Bell.KEY,0)==0,"identify vibration first"):return
	await press("saga_sign_watch")
	if not ok(g.saga.witness.notice==Bell.VISUAL[side],"silent cue recalls portico choice"):return
	await take("memory-lun-bell-setup-"+str(side))
	await portable67()
	await venue("witness34")
	if not ok(g.saga.witness.progress.get(Bell.KEY)==1,"observation restored"):return
	var fittings:=["saga_sign_cloth","saga_sign_rope"]
	await press(fittings[1-side])
	if not ok(not g.saga.ready(),"wrong channel leaves the bell vibrating"):return
	await press(fittings[side])
	if not ok(g.saga.ready() and g.saga.witness.history.get(Bell.KEY)==[3,"temple",side],"matching channel settles the bell"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await portable67()
	await revisit("witness34")
	if not ok(g.notice==Bell.REPORT[side] and l.sites.witness34.title==Bell.AFTER[side],"visible temple aftermath on revisit"):return
	returned88.append(g.notice)
	await take("memory-lun-bell-return-"+str(side))
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if not ok(g.saga.current()==89 and g.saga.traces.get(88)==side,"book continues after the fight and the temple"):return
	await portable67()
	await revisit("witness34")
	ok(g.notice==Bell.REPORT[side],"bell aftermath retained after advancing the book")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://bell88_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 88:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=88
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(3)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await attack88(side)
		await menu_action("guide_saga")
		await press("saga_trace")
		await press("saga_close")
		await temple88(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(patrols88.size()==2 and patrols88[0].distance_to(patrols88[1])>20.,"different patrol locations")
		ok(returned88.size()==2 and returned88[0]!=returned88[1],"two temple states")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four frames")
	print("BELL88 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
