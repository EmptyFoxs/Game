extends "threshold34.gd"

# Prepare the completed first 21 entries only. From the cover onwards,
# both versions of 021 use touch, including the journey from Clear City.
const Bench=preload("res://saga/fittings34.gd")
var starts:=0
var views:=0
var side:=0
var test_echo:=[]
var signs:=[]

func take(label:String):
	if failed.is_empty():views+=1
	await super.take("chain-%d-"%side+label)

func init_book(i:int):
	save="user://fitting_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(key)
	if not failed.is_empty():return
	for j in i:g.saga.answers.append(side if g.saga.scene(j)[0]=="vow" else -1)
	g.saga.paid=i
	g.saga._prepare()
	await press("quarter")
	await press("guide_open")
	for page in 4:
		if g.hud.zones.has("guide_saga") or not g.hud.zones.has("guide_next"):break
		await press("guide_next")
	await press("guide_saga")
	await press("saga_play")
	await press("saga_trace")
	await press("saga_close")
	await venue("exit")
	await press("world_open")
	if not ok(w.active and g.saga.tracing and g.saga.current()==i,"track fragment"):return
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await road(Vector2(-88,-119),"north")
	await road(Egress.mouth(l,27,false),"bastion","depth27")
	if not failed.is_empty():return
	check_inside(27,false)
	ok(l.sites.has(Bench.PLACE) and l.saga_site()=="chest","chest lead")

func fitting(key:String):
	if not failed.is_empty():return
	if not ok(l.sites.has(key),"prop exists "+key):return
	print("CHAIN34 ",side," seek ",key," from ",l._pos()," to ",l.sites[key].pos," hp ",g.hp)
	for turn in 14:
		if not failed.is_empty():return
		engage()
		if not failed.is_empty():return
		await press("guide_open")
		for j in 4:
			if g.hud.zones.has("guide_walk:"+key) or not g.hud.zones.has("guide_next"):break
			await press("guide_next")
		await press("guide_walk:"+key)
		if not failed.is_empty():return
		for frame in 1800:
			if not failed.is_empty() or l.danger() or g.page!="" or l.trail.is_empty():break
			room_frame()
		if g.page=="saga" or (key==Bench.MARK and l.near(key) and not l.danger()):break
	if key==Bench.MARK:
		ok(g.page=="" and l.near(key) and g.notice==g.saga.fittings.echo(g.saga),"trace remains in the world")
	else:
		ok(g.page=="saga" and ((g.saga.fittings.where==key and g.saga.fittings.here(g.saga)) or (g.saga.ready() and g.saga.state==2)),"panel "+key+" "+g.notice)
	g.update_camera(1.)
	await process_frame

func hit16(cmd:String):
	if not failed.is_empty():return
	await process_frame
	var id:="saga_fit_"+cmd
	if not ok(g.hud.zones.has(id),"missing "+id+" "+str(g.hud.zones.keys())):return
	var r:Rect2=g.hud.zones[id]
	if not ok(r.size.y>=62.,"finger target "+cmd):return
	for k in g.hud.zones:
		if k!=id:ok(not r.intersects(g.hud.zones[k]),"collision "+id+" "+k)
	await press(id)

func reload16():
	if not failed.is_empty():return
	var before:Dictionary=g.saga.fittings.work.duplicate(true)
	var ledger:Dictionary=g.saga.fittings.archive.duplicate()
	var lead:bool=g.saga.tracing
	if g.page=="saga":await press("saga_close")
	await checkpoint(true)
	if not failed.is_empty():return
	ok(before==g.saga.fittings.work and ledger==g.saga.fittings.archive and lead==g.saga.tracing,"separate receipts")

func access16(trace:bool):
	if not failed.is_empty():return
	var key:="chest" if trace else "secret"
	var money:int=g.town.data.silver
	if side==0:
		await seek(key)
		if not failed.is_empty():return
		ok(l.done(key) and not g.saga.ready() and l.saga_site()==Bench.PLACE,"normal floor credit only")
		ok(g.town.data.silver>=money+(14 if trace else 0),"loot intact")
	else:
		await fitting(Bench.PASS)
		await hit16("wedge")
		if not ok(g.saga.fittings.notice!="","wedged too early"):return
		await hit16("left")
		await take("bypass-"+key)
		await hit16("wedge")
		if not ok(not l.done(key) and l.saga_site()==Bench.PLACE and not g.saga.ready() and not l.sites.has(Bench.PASS),"other approach"):return
		if not ok(l.hollows._portcullis.visible and l.nav.plan(l._pos(),l.sites.relic.pos).is_empty(),"grille kept shut"):return
	await fitting(Bench.PLACE)

func story(side16:int):
	side=side16
	await init_book(21)
	if not failed.is_empty():return
	await take("arrival")
	await access16(true)
	if not failed.is_empty():return
	await hit16("bite")
	if not ok(g.saga.fittings.notice!="" and not g.saga.ready(),"reject hot fang"):return
	await hit16("dust")
	await hit16("turn")
	await take("ash")
	await reload16()
	if not failed.is_empty():return
	if not ok(l.done("chest")==(not bool(side)) and l.saga_site()==Bench.PLACE,"chest after resume"):return
	await fitting(Bench.PLACE)
	if not failed.is_empty():return
	await hit16("turn")
	await hit16("turn")
	await hit16("bite")
	if not ok(g.saga.tracing and g.saga.ready() and g.saga.trace_count==1 and not g.saga.main_count,"trace only"):return
	await press("saga_watch" if side else "saga_care")
	if not ok(g.saga.decision==side and not g.saga.tracing and not g.saga.ready() and l.saga_site()=="secret","link to hound"):return
	await press("saga_close")
	await access16(false)
	if not failed.is_empty():return
	await hit16("pull")
	if not ok(g.saga.fittings.notice!="" and not g.saga.ready(),"let hound breathe"):return
	await hit16("offer")
	if side:
		await hit16("breathe")
		await hit16("ash")
	await take("hound")
	await reload16()
	if not failed.is_empty():return
	if not ok(l.done("secret")==(not bool(side)) and l.saga_site()==Bench.PLACE,"lever after resume"):return
	await take("cell")
	await fitting(Bench.PLACE)
	await hit16("breathe")
	await hit16("pull")
	if not ok(g.saga.ready() and not g.saga.receipt and g.saga.paid==21,"no automatic payout"):return
	await press("saga_pick3")
	await press("saga_pick2")
	await reload16()
	if not ok(l.sites.has(Bench.PLACE) and l.sites[Bench.PLACE].node.loose and g.saga.state==2,"hound waits in cage"):return
	await fitting(Bench.PLACE)
	await press("saga_pick0")
	await press("saga_pick1")
	if not ok(g.saga.receipt and g.saga.paid==22 and g.saga.traces.get(21)==side,"resolve once"):return
	await press("saga_next")
	await reload16()
	if not failed.is_empty():return
	ok(l.sites.has(Bench.MARK) and g.saga.current()==22 and g.saga.echo(22)!="","new chapter")
	test_echo.append(g.saga.echo(22))
	signs.append(hash(l.sites[Bench.MARK].node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	var money:int=g.town.data.silver
	await fitting(Bench.MARK)
	if not failed.is_empty():return
	await take("footprints")
	ok(g.saga.paid==22 and g.town.data.silver==money,"no repeated loot")
	await seek("exit")
	if not failed.is_empty():return
	check_outside(27)
	await press("world_use")
	if not failed.is_empty():return
	ok(l.active and l.sites.has(Bench.MARK) and l.done("secret")==(not bool(side)) and l.done("chest")==(not bool(side)) and not l.sites.has(Bench.PLACE),"back in the Bastion")
	await seek("exit")
	if failed.is_empty():check_outside(27)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	capture_dir=OS.get_environment("FROMGATE34_SHOTS")
	scene=load("res://world.tscn")
	for n in 2:
		await story(n)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(test_echo[0]!=test_echo[1] and signs[0]!=signs[1],"other memory and other tracks")
		ok(views==16 and exits.size()==4 and restored==8,"route coverage")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==views,"all shots")
	print("CHAIN34 ",count," checks, ",inside_m," m inside ",length_m," m outside, ",fights," attacks ",taps," taps ",restored," loads ",views," views ",snapshots," shots ",failed)
	quit(int(not failed.is_empty()))
