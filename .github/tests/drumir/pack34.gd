extends "roar34.gd"

# The short mode prepares book history and the arrival in the forest.
# PACK34_LONG=1 starts on foot from the campaign gate, using the same hero.
var full24:=OS.get_environment("PACK34_LONG")=="1"
var den24:=OS.get_environment("DEN34")=="1"
var pictures24:=0
var actions24:=[]
var aftermath24:=[]
var text24:=[]

func view24(label:String,side:int):
	if not failed.is_empty():return
	pictures24+=1
	await take("memory-pack-"+label+"-"+str(side))

func start24(side:int):
	save="user://pack34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(key)
	for n in 24:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=24
	g.saga.traces={23:side}
	g.saga.field.choice={23:side}
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	var c:Vector2=w.center(8)
	if full24:await press("world_open")
	else:w.enter(c+w.START)
	await menu_action("guide_saga")
	await press("saga_play")
	if not ok(g.saga.current()==24 and g.saga.needed()==2-side and g.saga.echo(24)!="","inherit sitting at the inn"):return
	await hit("begin")
	if not ok(g.saga.field.playing(g.saga) and l.saga_site()=="forest34","alternative opened"):return
	if full24:
		await road(Vector2(145,-9),"north")
		await road(Vector2(273,44),"hill")
		await road(Vector2(421,106),"south")
		await road(c+Vector2(-6,4),"wild")
	if not failed.is_empty():
		return
	for j in 3:
		var key:String=g.saga.field.id(24,j)
		if not ok(w.objs.has(key),"available "+key):return
		var pos:Vector2=w.objs[key].pos
		print("PACK34 site ",key," offset ",pos-c)
		if not ok(w.region(pos)==8 and w.cell(pos)==w.cell(c) and w.valid(pos,.56) and w.data.land(pos),"walkable "+key):return
	var camp:String=g.saga.field.id(24,0)
	if not ok(w.objs[camp].node.has_node("Cast_Клоп") and w.objs[camp].node.has_node("Cast_Таали") and not w.objs[g.saga.field.id(24,1)].node.visible,"camp actors before choice"):return
	await view24("approach",side)
	await mark(24,0)
	await view24("fire",side)
	await hit("cub" if side else "fire")
	if not ok(g.saga.field.pack.side==side and not g.saga.ready() and g.page=="","chose tactic"):return
	await view24("healer",side)

func visit24(site:String):
	if not failed.is_empty():return
	for run in 12:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:"+site)
		for frame in 1800:
			if l.danger() or g.page!="" or not failed.is_empty() or (l.target=="" and l.trail.is_empty()):break
			frame_inside()
		if g.page=="saga":break
	ok(l.near(site) and g.page=="saga" and g.saga.fittings.here(g.saga),"attended den "+site)

func buried24(side:int):
	if not failed.is_empty():return
	var c:Vector2=w.center(8)
	var pos:Vector2=w.pos()
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(g.saga.tracing and w.pos().distance_to(pos)<.45 and g.saga.field.pack.side==side,"choice survives leaving"):return
	await road(c+l.DEPTH,"wolves","depth8")
	if not failed.is_empty():return
	if not ok(l.kind=="dungeon" and l.region==8 and l.sites.has("fit34_work"),"real mouth"):return
	if side:
		await visit24("fit34_pass")
		await press("saga_fit_left")
		await press("saga_fit_wedge")
		if not ok(not l.done("secret") and not l.sites.has("fit34_pass"),"grille still down"):return
	else:
		await crossing_inside("secret")
		if not ok(l.done("secret"),"live lever"):return
	await visit24("fit34_work")
	await press("saga_fit_2")
	if not ok(not g.saga.ready() and g.saga.fittings.notice!="","bad rhythm"):return
	for n in 4:
		if n==2:
			await view24("reply",side)
			await reload_local()
			if not ok(g.saga.field.pack.side==side and g.saga.fittings.bundle(g.saga)[1]==2,"two beats"):return
			await visit24("fit34_work")
		await press("saga_fit_"+str([0,0,2,0][n]))
	if not ok(g.saga.ready() and g.saga.fittings.archive.get(49)==side,"different entrances"):return
	await press("saga_watch" if not side else "saga_care")
	await press("saga_close")
	await reload_local()
	if not ok(g.saga.decision==1-side and g.saga.field.pack.side==side and not g.saga.ready(),"den alone does not finish the pack"):return
	await crossing_inside("exit")
	if not ok(w.active and w.pos().distance_to(c+l.DEPTH)<2.6,"back by the mouth"):return
	await view24("return",side)

func reload24():
	if not failed.is_empty():return
	var cfg:=ConfigFile.new()
	g.saga.field.pack.write(cfg)
	if g.page=="saga":await press("saga_close")
	await relaunch()
	if not failed.is_empty():return
	var other:=ConfigFile.new()
	g.saga.field.pack.write(other)
	ok(cfg.get_value("saga","pack34")==other.get_value("saga","pack34"),"saved state")

func wolves24():
	if not failed.is_empty():return
	var pack=g.saga.field.pack
	var group:String=w.packs._quest_key(pack.point)
	var peak:=0
	for i in 1050:
		if pack.quiet or not failed.is_empty():break
		var dist:=INF
		var axis:=Vector2.ZERO
		var living:=0
		for f in g.foes:
			if f.dead or not f.has("pack") or f.pack.group!=group:continue
			if not ok(f.pack.role=="frost" and f.pack.story,"specific wolves"):return
			living+=1
			var d:Vector2=g.xz(f.node.position)-w.pos()
			if d.length()<dist:
				axis=d
				dist=d.length()
		if living>peak and living==2:await view24("attack",0)
		peak=maxi(peak,living)
		if dist<8.8 and i%6==0 and g.state in ["idle","run"]:
			_attack(0,axis)
			strikes+=1
		if dist<4.8 and g.powder_cd<=0:_attack(5,axis)
		if dist<7. and g.ghost==null and g.cooldown[3]<=0 and g.history.size()>2 and i%12==0:_attack(3,axis)
		recover()
		advance()
		if i%36==0:await process_frame
	if not ok(peak==2 and pack.quiet and not pack.pending(w) and not g.saga.receipt and strikes>0,"real pack "+str([peak,w.pos(),pack.point,g.hp])):return
	for n in 30:advance()

func stand24():
	if not failed.is_empty():return
	await mark(24,2)
	await hit("light")
	if not ok(not g.saga.field.pack.started and g.saga.field.note!="","no dry smoke"):return
	await hit("leaf")
	await view24("brazier",0)
	await reload24()
	if not ok(g.saga.field.pack.stage==1 and not g.saga.field.pack.started,"one armful"):return
	await press("world_use")
	await hit("leaf")
	await hit("light")
	if not ok(g.saga.field.pack.pending(w) and g.page=="" and not g.saga.receipt,"challenge pending"):return
	await reload24()
	if not ok(g.saga.field.pack.pending(w),"pending across scene reload"):return
	if full24:
		await menu_action("guide_saga")
		for key in ["saga_shelf","saga_pause","saga_close"]:await press(key)
		if not ok(not g.saga.active and g.saga.field.pack.pending(w),"shelved before fight"):return
	await wolves24()
	if full24 and failed.is_empty():
		if not ok(not g.saga.active and not g.saga.receipt and g.saga.paid==24,"no silent reward"):return
		await menu_action("guide_saga")
		await press("saga_play")
		await hit("resume")

func cub24():
	if not failed.is_empty():return
	await mark(24,1)
	await hit("cut")
	if not ok(g.saga.field.pack.stage==0 and g.saga.field.note!="","snare not yet safe"):return
	await hit("lift")
	await view24("lift",1)
	await reload24()
	if not ok(g.saga.field.pack.stage==1 and not g.saga.field.pack.released and w.objs[w.focus].node.has_node("Cub"),"saved cub"):return
	await press("world_use")
	await hit("prop")
	await hit("cut")
	if not ok(g.saga.field.pack.released and not w.objs[w.focus].node.has_node("Cub") and g.saga.field.pack.goal()==2,"open remnant"):return
	await mark(24,2)
	var root24:Node3D=w.objs[w.focus].node
	if not ok(root24.has_node("Cub") and root24.has_node("Mother") and root24.has_node("Sire"),"three living animals"):return
	await hit("lane1")
	if not ok(g.saga.field.pack.stage==0 and g.saga.field.note!="","wrong wind"):return
	await hit("lane2")
	await reload24()
	if not ok(g.saga.field.pack.stage==1 and g.saga.field.pack.released,"wind unchanged"):return
	await view24("den",1)
	await press("world_use")
	await hit("lane0")
	await hit("lane1")
	if not ok(g.saga.field.pack.quiet and not w.objs[w.focus].node.has_node("Mother") and not g.saga.receipt and not w.packs._ambushes.has(w.packs._quest_key(g.saga.field.pack.point)),"left alive"):return

func finish24(side:int):
	if not failed.is_empty():return
	if not ok(g.saga.field.pack.quiet and g.saga.field.pack.goal()==0 and g.saga.paid==24 and not g.saga.ready(),"must hand over letter"):return
	await view24("path",side)
	await reload24()
	await mark(24,0)
	if not failed.is_empty():return
	var prior:int=g.town.data.silver
	var here:Vector2=w.pos()
	await hit("letter")
	if not ok(g.saga.receipt and g.saga.paid==25 and g.saga.answers[24]==-1 and g.saga.field.choice[24]==side and (g.saga.traces.get(24)==1-side if den24 else not g.saga.traces.has(24)) and g.town.data.silver==prior+g.saga.silver(24) and here==w.pos(),"one reward, only earned evidence"):return
	await view24("receipt",side)
	await press("saga_next")
	if not ok(g.saga.current()==25 and g.saga.echo(25)!="" and not g.saga.receipt,"letter for 025"):return
	text24.append(g.saga.echo(25))
	await press("saga_close")
	await reload24()
	if not failed.is_empty():return
	var item:Dictionary=w.objs[g.saga.field.id(24,0)]
	if not ok(w.focus==item.key and item.title==g.saga.field.result(24)[0] and not item.node.has_node("Cast_Клоп"),"camp preserved"):return
	aftermath24.append(hash(item.node.get_node("Hearth").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await press("world_use")
	ok(g.page=="" and g.saga.paid==25 and g.town.data.silver==prior+g.saga.silver(24),"cannot repeat")
	await view24("after",side)
	actions24.append(strikes)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		if not failed.is_empty():break
		await start24(side)
		if den24:await buried24(side)
		if side:await cub24()
		else:await stand24()
		await finish24(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():
		ok(actions24[0]>0 and actions24[0]==actions24[1] and text24[0]!=text24[1] and aftermath24[0]!=aftermath24[1],"different paths and consequences")
		ok(pictures24==(20 if den24 else 16) and restored==8 and length_m>62.,"two routes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==pictures24,"sixteen frames")
	print("PACK34 ",count," checks ",restored," restarts ",length_m," m ",taps," taps ",strikes," attacks ",snapshots," frames, failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
