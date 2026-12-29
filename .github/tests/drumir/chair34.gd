extends "clasp34.gd"

# Only history 000..022 is prepared. After entering the quarter both journeys
# use the visible HUD and normal saves. Make the room choice independent from
# the outcome of Kirill's invitation. The second route first sets the book aside.
const Seat23=preload("res://saga/chair34.gd")
var frames23:=0
var tables23:=[]
var letters23:=[]
var memory23:=[]
var walks23:=0.

func view23(label:String,side:int):
	if not failed.is_empty():return
	frames23+=1
	await take("memory-chair-"+label+"-"+str(side))

func begin23(side:int):
	save="user://chair34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(key)
	for i in 23:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
	g.saga.paid=23
	g.saga.traces={17:side,22:0}
	g.saga.field.choice={17:side}
	g.saga._prepare()
	await press("quarter")
	await menu_action("guide_saga")
	await press("saga_play")
	await hit("begin")
	if not ok(l.kind=="city" and l.region==0 and l.saga_site()=="inn" and not g.saga.ready(),"next stop is the tavern"):return
	if side:
		await menu_action("guide_saga")
		await hit("battle")
		if not ok(not g.saga.field.playing(g.saga) and l.saga_site()=="companion","old route intact"):return
		await hit("begin")
	await venue("inn")

func stop23(key:String):
	if not failed.is_empty():return
	if not ok(l.saga_site()==key and l.sites.has(key) and l.root.has_node(key),"correct stop "+key):return
	var at:Vector2=l.sites[key].pos
	if not ok(l.valid(at,.42) and not l.nav.plan(l._pos(),at).is_empty() and l.root.get_node(key).mesh.get_surface_count()==1,"accessible mesh "+key):return
	await press("guide_open")
	var zone:="guide_walk:"+key+"@"
	if not ok(g.hud.zones.has(zone),"floor map marker "+zone):return
	for other in g.hud.zones:
		if zone!=other and other.ends_with("@") and not ok(not g.hud.zones[zone].intersects(g.hud.zones[other]),"separate "+zone+" "+other):return
	await press(zone)
	for i in 370:
		if g.page!="" or not failed.is_empty():break
		var from:Vector2=l._pos()
		g.step(1./60.)
		local_steps+=1
		var d:float=from.distance_to(l._pos())
		if not ok(d<.4 and l.kind in ["inn","house"],"walk to "+zone):return
		walks23+=d
	g.update_camera(1.)
	await process_frame
	ok(g.page=="saga" and l.near(key) and not g.saga.receipt,"meeting at "+zone)

func invitation23(side:int):
	if not failed.is_empty():return
	if not ok(l.kind=="inn" and l.root.has_node("Cast_Таали") and l.root.has_node("Cast_Клоп"),"both guests"):return
	await view23("inn",side)
	await stop23(Seat23.TABLE)
	await hit("key")
	if not ok(not g.saga.ready() and g.saga.field.chair.asked and g.page=="" and l.saga_site()=="exit","meeting is not a completed vow"):return
	await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()=="house","walk to house"):return
	await venue("house")
	await view23("desk",side)
	await stop23(Seat23.NOTE)
	await hit("read")
	if not ok(not g.saga.field.chair.matched and g.saga.field.note!="","wrong fold"):return
	await hit("slide")
	if side:await hit("turn")
	await view23("paper",side)
	if side:await pause_saga()
	else:await reload_local()
	var c=g.saga.field.chair
	if not ok(c.asked and c.slip==1 and c.turned==(side==1) and not c.matched,"partial fold preserved"):return
	await venue(Seat23.NOTE)
	await hit("slide")
	await hit("read")
	if not ok(c.matched and c.room==-1 and not g.saga.ready(),"signature only"):return
	await view23("signature",side)
	await hit("copy" if side==0 else "hold")
	if not ok(g.page=="" and c.room==1-side and l.saga_site()=="exit" and g.saga.paid==23,"letter without reward"):return
	letters23.append(hash(l.root.get_node(Seat23.NOTE).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await venue("exit")
	if not ok(l.saga_site()=="inn" and l.kind=="city","return to Taali"):return
	await venue("inn")

func answer23(side:int):
	if not failed.is_empty():return
	await stop23(Seat23.TABLE)
	await view23("offer",side)
	await hit("wait" if side else "send")
	await hit("change")
	await hit("send" if side else "wait")
	var c=g.saga.field.chair
	if not ok(c.room==1-side and c.plan==side,"letter and vow independent"):return
	await hit("pick1")
	if not ok(c.progress==0 and g.saga.field.note!="" and not g.saga.receipt,"miss without credit"):return
	await hit("pick0")
	await view23("partial",side)
	await reload_local()
	c=g.saga.field.chair
	if not ok(c.plan==side and c.progress==1 and c.room==1-side and g.saga.paid==23,"partial path saved"):return
	await venue(Seat23.TABLE)
	await hit("pick2" if side else "pick1")
	var coins:int=g.town.data.silver
	var hero:Vector2=l._pos()
	await hit("pick1" if side else "pick2")
	if not ok(g.saga.receipt and g.saga.answers.size()==24 and g.saga.paid==24 and g.saga.awarded,"receipt"):return
	if not ok(g.saga.answers[23]==side and g.saga.traces.get(23)==1-side and g.saga.field.choice.get(23)==side and l._pos()==hero,"two choices in place"):return
	var after:int=coins+g.saga.silver(23)
	if not ok(g.town.data.silver==after and not l.root.has_node("Cast_Таали") and not l.root.has_node("Cast_Клоп"),"one payment, guests departed"):return
	await view23("receipt",side)
	await reload_local()
	if not ok(g.saga.receipt and g.saga.paid==24 and g.saga.traces.get(23)==1-side and l.sites[Seat23.TABLE].title==Seat23.TITLES[side],"reloaded seat"):return
	tables23.append(hash(l.root.get_node(Seat23.TABLE).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await revisit(Seat23.TABLE)
	await view23("after",side)
	await menu_action("guide_saga")
	await press("saga_next")
	if not ok(g.saga.current()==24 and not g.saga.receipt and g.saga.echo(24)!="" and g.saga.needed()==(1 if side==0 else 2),"024 scouts and wolves"):return
	memory23.append(g.saga.echo(24))
	await press("saga_close")
	await venue("exit")
	await venue("house")
	await revisit(Seat23.NOTE)
	if not failed.is_empty():
		return
	ok(letters23[side]==hash(l.root.get_node(Seat23.NOTE).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]) and g.town.data.silver==after and g.saga.paid==24,"room keeps its own outcome")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		if not failed.is_empty():break
		await begin23(side)
		await invitation23(side)
		await answer23(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():
		ok(frames23==16 and indoor_loads==6 and walks23>5.,"both routes")
		ok(memory23[0]!=memory23[1] and tables23[0]!=tables23[1] and letters23[0]!=letters23[1],"different memories and physical outcomes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"sixteen frames")
	print("CHAIR34 ",count," checks ",indoor_loads," restarts ",local_steps," steps ",taps," taps ",snapshots," frames, failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
