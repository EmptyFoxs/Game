extends "heart34.gd"
var transfers56:=0
var sheets56:=0
var kits56:=[]
var notes57:=[]
var bridge56:=false
const TACK:="wing56_saddles"

func still55(_label:String,_side:int):pass
func frame56(label:String,side:int):
	if not failed.is_empty():return
	sheets56+=1
	await take("memory-lun-wings-"+label+"-"+str(side))

func transfer56():
	if not failed.is_empty():return
	var p:Vector2=l._pos()
	var shape:=ConfigFile.new()
	g.saga.field.wing.write(shape)
	var prior:Array=[g.saga.field.choice.duplicate(),g.saga.traces.duplicate(),g.saga.deeds.duplicate(),g.saga.paid,g.saga.decision]
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"save in Dead Lands"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null and copy.save(save)==OK,"DR34 transfer"):return
	await retire()
	await launch()
	await press("continue")
	var after:=ConfigFile.new()
	g.saga.field.wing.write(after)
	if not ok(l.active and l.region==19 and l.kind=="city" and p.distance_to(l._pos())<.5 and g.muted,"same square and hero"):return
	if not ok(shape.get_value("saga","wing56")==after.get_value("saga","wing56") and prior==[g.saga.field.choice,g.saga.traces,g.saga.deeds,g.saga.paid,g.saga.decision],"flight and history preserved"):return
	transfers56+=1

func dust56(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_go")
	var origin:Vector2=l.saga_world_point()
	var group:String=w.packs._quest_key(origin)
	var total:int=g.saga.trace_needed()
	print("WING34 patrol ",origin," ",group)
	finger(true)
	var walking:=true
	var strikes56:=0
	for i in 1950:
		if not failed.is_empty():break
		if g.saga.ready() and not w.danger() and g.state=="idle":break
		var dist:=INF
		var axis:=Vector2.ZERO
		for foe in g.foes:
			if foe.dead or not foe.has("pack") or foe.pack.group!=group:continue
			var d:Vector2=g.xz(foe.node.position)-w.pos()
			if d.length()<dist:
				dist=d.length()
				axis=d
		if dist>=7.25:
			if not walking:
				walking=true
				finger(true)
			steer(bearing(w.pos()+axis if dist<INF else origin),true)
		elif walking and dist<=6.2:
			finger(false)
			walking=false
		if dist<8.4 and i%6==0 and g.state in ["idle","run"]:
			_attack(0,axis)
			strikes56+=1
		if dist<4.8 and g.powder_cd<=0:_attack(5,axis)
		if dist<7. and g.ghost==null and g.cooldown[3]<=0 and g.history.size()>2 and i%12==0:_attack(3,axis)
		recover()
		advance()
		if i%50==0:await process_frame
	if walking:finger(false)
	if not ok(g.saga.ready() and g.saga.tracing and g.saga.trace_count==total and strikes56>0 and not w.danger(),"actual patrol "+str([strikes56,total,g.saga.trace_count,w.pos(),origin])):return
	await menu_action("guide_saga")
	await press("saga_care" if side==0 else "saga_watch")
	if not ok(g.saga.decision==side and g.saga.field.wing.way==-1,"trace and side road"):return
	await hit("resume")


func start56(side:int):
	if bridge56:
		await route55(side)
		if not failed.is_empty():return
		await menu_action("guide_saga")
		await hit("begin")
		await inside_walk("exit")
	else:
		save="user://wing_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for i in 56:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
		g.saga.paid=56
		g.saga.field.choice[55]=side
		g.saga.deeds[55]=side
		g.saga.traces[55]=1-side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		if not g.muted:await press("sound")
		await menu_action("guide_saga")
		await press("saga_play")
		await hit("begin")
		for p in [Vector2(192,1),Vector2(382,-149),Vector2(570,-250),Vector2(683,-287),w.center(19)+Vector2(-16,10)]:await road(p,"ridge56")
	await dust56(side)
	await road(w.center(19)+l.DOOR,"vigil","door19")
	if not failed.is_empty():return
	if not ok(l.kind=="city" and l.visitor=="Лаит" and l.saga_site()==TACK and l.valid(l.sites[TACK].pos,.51),"seat on city plan"):return
	await venue(TACK)
	await frame56("saddle",side)
	await hit("net" if side==1 else "sound")
	if not ok(l.saga_site()=="companion" and g.saga.field.wing.way==side,"choose plan"):return
	await transfer56()
	await venue("companion")
	if not ok(l.siege_briefing(),"briefed by Lait"):return
	await frame56("briefing",side)
	await press("guide_siege")
	if bridge56 and not side:
		await press("pause")
		await press("home")
		await press("guide_retreat")
		await process_frame
		await process_frame
		if not ok(l.kind=="city" and not g.saga.field.wing.captured and g.saga.paid==56 and l.saga_site()=="companion","retreat did not award victory"):return
		await venue("companion")
		await press("guide_siege")

func defence56(side:int):
	if not failed.is_empty():return
	var battle=g.siege
	var crew=g.saga.field.wing
	if not ok(battle.active and battle.region==19 and battle.defending and battle.support.speaker=="Лаит" and crew.pins.size()==2-side,"primary siege, Lait and posts"):return
	var phases:={}
	var countered:=false
	var ram:=false
	var landed:=false
	var seen:=false
	var spent:=false
	var crew_hp:=0.
	var damaged:=false
	var metres:=0.
	var charge:Dictionary={}
	if not ok(crew.reach(g.saga)==(2.84 if bridge56 else 2.18) and crew.first(g.saga)==g.saga.deeds[55],"gear and escort"):return
	for i in 5500:
		if not failed.is_empty() or g.resolving or g.hp<=0:break
		if not phases.has(battle.phase):
			phases[battle.phase]=true
			print("WING34 phase ",battle.phase," gate ",battle.gate_hp," position ",l._pos()," hp ",g.hp," ticks ",i," stage ",crew.stage)
		var d:=INF
		var aim:=Vector2.ZERO
		for f in g.foes:
			if f.dead or not f.active:continue
			var axis:Vector2=g.xz(f.node.position)-l._pos()
			if axis.length()<d and l.clear_path(l._pos(),l._pos()+axis,.05):
				d=axis.length()
				aim=axis
		if not seen and crew.stage==1:
			seen=true
			await frame56("field",side)
		if side and crew.stage==1 and not battle.shots.is_empty() and battle.shots.back().enemy:charge=battle.shots.back()
		if side and crew.stage==2 and not charge.is_empty():
			if crew_hp<=0.:
				for guard in g.foes:
					if not guard.dead and guard.get("sapper",false):crew_hp+=guard.hp
			if not charge.enemy and charge.has("watchtower"):countered=true
			if countered and not battle.shots.has(charge) and not landed:
				landed=true
				var after:=0.
				for guard in g.foes:
					if not guard.dead and guard.get("sapper",false):after+=guard.hp
				damaged=after<crew_hp
		if not spent and ((side and countered) or (not side and crew.struck>0)):
			spent=true
			if not side and not ok(crew.flying.get_child_count()==2 and g.siege.captain.stun>0.,"wing bones and pressure on captain"):return
			await frame56("counter",side)
		if i%24==0:
			if crew.stage<2:
				if not side or crew.stage==0 or not crew._near(battle):
					await press("siege_wing56")
					if not failed.is_empty():break
					var plate:Rect2=g.hud.zones.get("siege_wing56",Rect2())
					for cmd in ["siege_engine","siege_support","siege_focus","siege_order","siege_reserve21","siege_tide","siege_ram"]:
						if g.hud.zones.has(cmd):ok(not g.hud.zones[cmd].intersects(plate),"button collision "+cmd)
			elif battle.phase==0 and battle.ram_wait<=0.:await press("siege_ram")
			elif (battle.phase==1 and d>5.) or (battle.phase==2 and not l.near("flag")):await press("siege_focus")
		if g.hp<g.max_hp*.66 and not battle.support.used:await press("siege_support")
		if d<6.5 and g.state in ["idle","run"] and i%6==0:_attack(0,aim)
		if d<4.7 and g.powder_cd<=0.:_attack(5,aim)
		if d<7. and g.ghost==null and g.cooldown[3]<=0 and g.history.size()>2 and i%23==0:_attack(3,aim)
		recover()
		var p:Vector2=l._pos()
		frame_inside()
		metres+=l._pos().distance_to(p)
		ram=ram or battle.ram_wait>0.
	if not ok(battle.won and g.hp>0. and phases.size()==3 and battle.kills>0 and battle.progress>=1. and ram,"siege "+str([phases,battle.won,battle.kills,battle.progress,g.hp,l._pos(),g.page,crew.stage])):return
	if not ok(seen and spent and metres>8. and ((landed and damaged) if side else crew.struck>0),"counterattack "+str([metres,countered,landed,crew.struck])):return
	await process_frame
	await process_frame
	print("WING34 siege kills ",battle.kills," marched ",metres," countered ",landed," dragon ",crew.struck)
	if not ok(l.kind=="city" and l.saga_site()==TACK and crew.captured and crew.helped and not g.saga.receipt and g.saga.paid==56,"square after siege"):return
	await transfer56()
	await venue(TACK)
	await frame56("launch",side)
	var amount:int=g.town.data.silver
	await hit("loose")
	if not ok(g.saga.receipt and g.saga.paid==57 and g.saga.traces.get(56)==side and g.saga.field.choice.get(56)==side and g.town.data.silver==amount+g.saga.silver(56),"flight receipt"):return
	await press("saga_next")
	await press("saga_close")
	await transfer56()
	await revisit(TACK)
	if not ok(g.saga.current()==57 and g.saga.goal()==["room",17,"castle"] and g.notice==g.saga.field.result(56)[1] and g.town.data.silver==amount+g.saga.silver(56),"return to saddle"):return
	notes57.append(g.saga.echo(57))
	kits56.append(hash(l.root.get_node(TACK).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await frame56("empty",side)

func route56(side:int):
	await start56(side)
	await defence56(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("WING34_SHOTS")
	bridge56=OS.get_environment("WING34_LONG")=="1"
	for side in 2:
		await route56(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		print("WING34 seats ",kits56," ",notes57)
		ok(sheets56==12 and transfers56==6 and kits56[0]!=kits56[1] and notes57[0]!=notes57[1],"two escapes and two escorts")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"twelve images")
	print("WING34 ",count," checks ",transfers56," transfers ",length_m," m ",taps," taps ",snapshots," shots ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
