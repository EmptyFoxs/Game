extends "claw34.gd"

# FANG34_LONG=1 takes both routes from the lift at 042. The default
# starts two new characters with a prior 043 history and no set position.
var pictures44:=0
var jaw44:=[]
var mill45:=[]
var seen46:=[]
var passes44:=0

func photo42(_label:String,_side:int):pass

func capture44(label:String,side:int):
	if not failed.is_empty():return
	pictures44+=1
	await take("memory-fangs-"+label+"-"+str(side))

func depart44(side:int):
	if OS.get_environment("FANG34_LONG")=="1":
		await road43(side)
		if not failed.is_empty():return
		if not g.muted:await press("sound")
		await menu_action("guide_saga")
		await hit("begin")
		return
	save="user://pass44_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for code in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(code)
	for n in 44:g.saga.answers.append(1-side if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=44
	g.saga.field.choice[43]=side
	g.saga.traces[43]=side
	g.saga.deeds[34]=side
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	if not g.muted:await press("sound")
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_oath")
	if not ok(g.saga.oath and not g.hud.zones.has("saga_field_begin") and g.saga.goal()[2]==("cellar" if side else "house"),"034 promise available"):return
	await press("saga_fight")
	await hit("begin")
	await road(Vector2(79,-58),"turn")
	await road(w.center(6)+Vector2(10,15),"mouth")

func restore44():
	if not failed.is_empty():return
	var cfg:=ConfigFile.new()
	g.saga.field.fang.write(cfg)
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"disk state"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(disk))
	if not ok(copy!=null and copy.get_value("saga","fang34")==cfg.get_value("saga","fang34"),"DR34 preserves field mechanism"):return
	await relaunch()
	if not failed.is_empty():return
	var next:=ConfigFile.new()
	g.saga.field.fang.write(next)
	ok(cfg.get_value("saga","fang34")==next.get_value("saga","fang34"),"jaw and crucible restored")

func signs44(side:int,i:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	var gate:=2 if i==44 else 11
	await road(w.center(gate)+l.DOOR,"walls","door"+str(gate))
	await venue("temple" if i==44 else "market")
	await venue(ITEM)
	if not ok(l.sites[ITEM].case_id==i*4+1 and g.page=="saga","secondary task at "+str(i)):return
	if i==44:
		await press("saga_sign_draw")
		await press("saga_sign_out")
	else:
		await press("saga_sign_sign")
		await press("saga_sign_0")
	if not ok(not g.saga.ready() and g.saga.witness.progress.get(i*4+1)==(1 if i==44 else 3),"wrong trace, no credit"):return
	await reload_local()
	await venue(ITEM)
	if i==44:
		for n in 1+side:await press("saga_sign_out")
		await capture44("temple",side)
		await press("saga_sign_draw")
	else:
		await press("saga_sign_warm")
		await press("saga_sign_sign")
		await capture44("wax",side)
		await press("saga_sign_"+str(2-side))
	if not ok(g.saga.ready() and g.saga.tracing and g.saga.paid==i and g.saga.witness.history.has(i*4+1),"trace not a reward"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await venue("exit")

func stamp44(i:int)->int:
	var q:Dictionary=w.objs[g.saga.field.id(i,0)]
	var mesh:Mesh=q.node.get_node("Gates").mesh
	ok(mesh.get_surface_count()==1 and q.node.is_visible_in_tree() and q.title==g.saga.field.result(i)[0],"one surface permanent "+str(i))
	return hash(mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])

func aim44(skill:int,axis:Vector2):
	finger(true)
	steer(w.pos()+axis*2.,true)
	_attack(skill,axis)
	for n in 7:advance()
	finger(false)

func jaws44(side:int):
	if not failed.is_empty():return
	if not ok(g.saga.current()==44 and g.saga.field.choice[43]==side and g.saga.field.playing(g.saga) and l.saga_site()=="forest34" and g.muted,"departure from 043"):return
	await road(Vector2(254,-136),"east")
	await road(w.center(2)+Vector2(-16,9),"tooth")
	await mark(44,0)
	if not failed.is_empty():return
	await capture44("zena",side)
	await hit("right" if side else "left")
	await signs44(side,44)
	if not ok(g.saga.field.fang.mode==side and g.saga.decision==side,"shadow kept route"):return
	await venue("exit")
	await mark(44,side+1)
	await hit("arm")
	await restore44()
	if not failed.is_empty():return
	var key:String=g.saga.field.id(44,side+1)
	var at44:Vector2=w.objs[key].pos
	if not ok(g.saga.field.fang.armed and w.travel_target==null,"armed without automatic motion"):return
	await step40(at44)
	await capture44("gate",side)
	if side:
		aim44(1,Vector2.LEFT)
		for n in 55:advance()
		if not ok(g.saga.field.fang.amount==0,"wrong side"):return
		aim44(1,Vector2.RIGHT)
		for n in 55:advance()
		if not ok(g.saga.field.fang.amount==1 and not g.saga.field.fang.finished,"first reflection"):return
		await restore44()
		aim44(1,Vector2.LEFT)
		for n in 40:advance()
	else:
		aim44(2,Vector2.RIGHT)
		for n in 75:advance()
		if not ok(not g.saga.field.fang.finished and w.pos().x>at44.x+2.,"wrong dodge"):return
		await step40(at44)
		aim44(2,Vector2.LEFT)
		for n in 30:advance()
	if not ok(g.saga.field.fang.finished and g.saga.paid==44,"physical gate "+str([g.state,g.face,g.saga.field.fang.amount,w.pos(),at44])):return
	await restore44()
	await mark(44,0)
	var old:Vector2=w.pos()
	var silver:int=g.town.data.silver
	await hit("open")
	if not ok(g.saga.encounter()[0]=="deed" and g.saga.field.choice.get(44)==side and g.saga.paid==44,"unpaid chick"):return
	await press("saga_close")
	await relaunch()
	if not ok(g.saga.field.choice.get(44)==side and g.saga.passed,"chick survives save"):return
	await menu_action("guide_saga")
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==45 and g.saga.deeds[44]==1-side and g.saga.traces[44]==side and g.town.data.silver==silver+g.saga.silver(44) and w.pos().distance_to(old)<.4,"chick independent of temple"):return
	await press("saga_next")
	await press("saga_close")
	await relaunch()
	jaw44.append(stamp44(44))
	await capture44("pass",side)
	await press("world_use")
	if not ok(g.town.data.silver==silver+g.saga.silver(44) and g.saga.current()==45 and g.notice==g.saga.field.result(44)[1],"no duplicate"):return
	await road(w.center(2)+l.DOOR,"imprint","door2")
	if not ok(l.sites.landmark.title==g.saga.field.result(44)[0],"gate carried to plaza"):return
	await venue("exit")

func melt45(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await hit("begin")
	await road(Vector2(282,-218),"pass")
	await road(w.center(11)+Vector2(12,10),"slope")
	await mark(45,0)
	if not failed.is_empty():return
	await hit("right" if side else "left")
	await mark(45,side+1)
	await hit("melt")
	if not ok(g.saga.field.note!="" and not g.saga.field.fang.finished,"no free melt"):return
	if side:
		await hit("fill")
		await hit("pour")
		await hit("empty")
	else:
		await hit("coal")
		await hit("ore")
	await capture44("silver",side)
	await hit("resume")
	await restore44()
	if not ok(g.saga.field.fang.amount==2 and g.saga.paid==45,"mid-production"):return
	await mark(45,side+1)
	if side:
		for key in ["pour","fill","pour"]:await hit(key)
	await hit("melt")
	if not ok(g.saga.field.fang.finished and l.saga_site()=="door" and g.saga.paid==45,"delivery by hand"):return
	await signs44(side,45)
	await venue("forge")
	if not ok(l.saga_site()==ITEM and l.sites[ITEM].case_id==180 and g.saga.field.fang.finished,"at workshop"):return
	await venue(ITEM)
	for j in 2+side:await press("saga_sign_bellows")
	await capture44("forge",side)
	await press("saga_sign_strike")
	if not ok(g.saga.ready() and g.saga.field.choice.get(45)==side,"forged, still uncredited"):return
	await reload_local()
	await menu_action("guide_saga")
	await press("saga_pick0")
	if not ok(g.saga.state==0 and g.saga.message!="","engraving rejected"):return
	for n in [1,3,0,2]:await press("saga_pick"+str(n))
	if not ok(g.saga.receipt and g.saga.paid==46 and g.saga.traces.get(45)==side and g.saga.witness.history[181][2]==side,"one ring"):return
	await press("saga_next")
	await press("saga_close")
	await reload_local()
	if not ok(g.saga.current()==46 and l.sites[ITEM].title==g.saga.field.result(45)[0],"workshop retains sign"):return
	await revisit(ITEM)
	seen46.append(g.saga.echo(46))
	await venue("exit")
	await venue("exit")
	mill45.append(stamp44(45))
	await capture44("trail",side)
	passes44+=1

func road45(side:int):
	await depart44(side)
	await jaws44(side)
	await melt45(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("FANG34_SHOTS")
	for side in 2:
		await road45(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		print("FANG34 results ",passes44," ",pictures44," ",seen46," ",jaw44," ",mill45)
		ok(passes44==2 and pictures44==16 and seen46[0]!=seen46[1] and jaw44[0]!=jaw44[1] and mill45[0]!=mill45[1],"two marks, two rings, two stories")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"sixteen pictures")
	print("FANG34 ",count," checks ",indoor_loads+restored," restores ",length_m," m ",taps," taps ",snapshots," shots ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
