extends "draw27.gd"

# No fixtures after opening 028. 000–027 and the previous two choices are
# supplied on the title side of the journey, before stepping out on the road.
const R=preload("res://saga/ribbon34.gd")
var memories28:=[]
var shapes28:=[]
var pictures28:=0
var bearer_m:=0.
var patrol_m:=0.

func picture28(label:String,side:int):
	if not failed.is_empty():return
	pictures28+=1
	await take("memory-ribbon-"+label+"-"+str(side))

func begin28(side:int):
	save="user://ribbon34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(key)
	for n in 28:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=28
	g.saga.witness.history[104]=[0,"temple",side]
	g.saga.field.choice[27]=side
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	await menu_action("guide_saga")
	await press("saga_play")
	if not ok(g.saga.current()==28 and not g.saga.ready() and g.saga.echo(28)!="","prior tournament"):return
	memories28.append(g.saga.echo(28))
	await hit("begin")
	if not ok(w.active and l.saga_site()=="door" and g.saga.field.target(g.saga)==w.center(31)+l.DOOR,"follow road"):return
	var origin:Vector2=w.pos()
	await menu_action("guide_saga")
	await hit("map")
	if not ok(g.page=="atlas" and w.atlas._point==w.center(31)+l.DOOR and w.travel_target==null and w.pos()==origin,"map shows the gate, independent of walking"):return
	await press("chart_back")
	await road(Vector2(-62,94),"western-field")
	await road(Vector2(-82,245),"south-road")
	await road(w.center(31)+Vector2(0,-18),"north-bank")
	await road(w.center(31)+l.DOOR,"last-hill","door31")
	if not failed.is_empty():return
	await chosen28(side)

# For the continuous 026–029 run. The same profile has entered the
# South Castle on foot, and chapter 028 is already on the tracker.
func continue28(side:int):
	await route27(side)
	if not failed.is_empty():return
	await menu_action("guide_saga")
	if not ok(g.saga.current()==28 and not g.saga.ready() and g.saga.echo(28)!="","prior tournament"):return
	memories28.append(g.saga.echo(28))
	await hit("begin")
	await chosen28(side)

func chosen28(side:int):
	if not ok(l.kind=="city" and l.region==31 and l.saga_site()=="castle" and l.visitor=="Стас","castle starts"):return
	await picture28("gates",side)
	await venue("castle")
	if not ok(l.saga_site()==R.FRAME and l.root.has_node(R.LADY) and not g.saga.ready(),"portrait hall"):return
	await picture28("easel",side)
	await venue(R.FRAME)
	await picture28("dialogue",side)
	await hit("copy" if side else "wave")
	if not ok(not g.saga.ready() and not l.sites.has(R.FRAME) and g.saga.paid==28,"no immediate credit"):return
	if side:await scribe28()
	else:await parade28()
	if not failed.is_empty():return
	await settle28(side)

func reload28():
	if not failed.is_empty():return
	var cfg:=ConfigFile.new()
	g.saga.field.ribbon.write(cfg)
	var silver:int=g.town.data.silver
	await reload_local()
	var after:=ConfigFile.new()
	g.saga.field.ribbon.write(after)
	ok(cfg.get_value("saga","ribbon34")==after.get_value("saga","ribbon34") and g.town.data.silver==silver,"load repeats no work")

func parade28():
	await venue("exit")
	if not ok(l.saga_site()==R.SIGNAL and l.root.has_node(R.GUIDE) and l.valid(R.SOUTH,.42),"street party"):return
	await picture28("standard",0)
	var row=g.saga.field.ribbon
	var previous:Vector2=row.bearer
	await menu_action("guide_walk:"+R.SIGNAL)
	for i in 660:
		var p:Vector2=l._pos()
		g.step(1./60.)
		local_steps+=1
		var advance:float=previous.distance_to(row.bearer)
		if not ok(advance<.061 and l.valid(row.bearer,.337) and l._pos().distance_to(p)<.5,"continuous escort"):return
		bearer_m+=advance
		previous=row.bearer
		if bearer_m>3.:break
	if not ok(bearer_m>3. and not row.ready_for_signal() and g.page=="","walk first stretch"):return
	await picture28("road",0)
	await reload28()
	row=g.saga.field.ribbon
	if not ok(row.bearer.distance_to(previous)<.001 and l.root.has_node(R.GUIDE),"usher saved"):return
	await menu_action("guide_walk:"+R.SIGNAL)
	for i in 1100:
		var p:Vector2=l._pos()
		g.step(1./60.)
		local_steps+=1
		var advance:float=previous.distance_to(row.bearer)
		if not ok(advance<.061 and l.valid(row.bearer,.337) and l._pos().distance_to(p)<.5,"no catch-up warp"):return
		bearer_m+=advance
		previous=row.bearer
		if l.near(R.SIGNAL) and row.ready_for_signal() and l.trail.is_empty():break
	if not ok(row.ready_for_signal() and bearer_m>12. and l.near(R.SIGNAL) and g.saga.paid==28,"procession arrived"):return
	await picture28("procession",0)
	if g.page=="":await venue(R.SIGNAL)
	await hit("blue")
	if not ok(not g.saga.receipt and g.saga.field.note!="","false signal"):return
	await picture28("error",0)
	await hit("red")

func scribe28():
	if not ok(l.saga_site()==R.PRESS and l.valid(l.sites[R.PRESS].pos,.41),"tablet"):return
	await picture28("tablet",1)
	await venue(R.PRESS)
	await hit("centre")
	if not ok(g.saga.field.ribbon.rub==0 and g.saga.field.note!="","no floating print"):return
	await hit("back")
	await hit("back")
	await hit("edge")
	await picture28("edges",1)
	await reload28()
	if not ok(g.saga.field.ribbon.rub==5 and l.saga_site()==R.PRESS,"wax preserved"):return
	await venue(R.PRESS)
	await hit("centre")
	await hit("peel")
	await venue("exit")
	if not ok(l.saga_site()=="guard1" and not g.saga.ready(),"real patrol"):return
	var old:Vector2=l.sites.guard1.pos
	# A patrol may still be taking its scheduled break on the square.
	for j in 360:
		g.step(1./60.)
		patrol_m=old.distance_to(l.sites.guard1.pos)
		if patrol_m>.8:break
	var shift:=false
	for member in g.residents.street.traffic.crowd:
		if member.key=="guard1":shift=member.on_shift and member.points.size()>=2
	if not ok(patrol_m>.7 or shift,"guard follows rota at "+str(g.watch.hour())):return
	await venue("guard1")
	await hit("one")
	if not ok(not g.saga.receipt and g.saga.field.note!="","look again"):return
	await picture28("guard",1)
	await hit("two")
	if not ok(l.saga_site()=="companion" and g.saga.accounts.evidence.has(28),"testimony carried"):return
	await reload28()
	await venue("companion")
	await picture28("stas",1)
	await hit("record")

func settle28(side:int):
	if not ok(g.saga.receipt and g.saga.answers[28]==side and g.saga.field.choice.get(28)==side and g.saga.paid==29 and not g.saga.traces.has(28),"one verdict and no invented clue"):return
	if not ok(l.sites.has(R.REMAINS) and not l.root.has_node(R.GUIDE) and not l.sites.has(R.SIGNAL),"changed street"):return
	await picture28("award",side)
	await reload28()
	if not ok(g.saga.receipt and g.saga.field.choice[28]==side and g.saga.field.choice[27]==side,"retained choices"):return
	await menu_action("guide_saga")
	await press("saga_next")
	if not ok(g.saga.current()==29 and g.saga.paid==29 and not g.saga.receipt,"next chapter"):return
	await picture28("next",side)
	await press("saga_close")
	await venue("castle")
	if not ok(not l.root.has_node(R.LADY) and not l.sites.has(R.FRAME) and not l.sites.has(R.PRESS),"no repeat"):return
	await venue("exit")
	await revisit(R.REMAINS)
	if not ok(g.notice==R.LORE[side] and not g.saga.ready(),"legacy"):return
	var prop:Mesh=l.root.get_node(R.REMAINS).mesh
	if not ok(prop.get_surface_count()==1 and prop.surface_get_array_index_len(0)<5400,"one batched prop"):return
	shapes28.append(hash(prop.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await picture28("remains",side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await begin28(side)
		if side and failed.is_empty():
			ok(shapes28.size()==2 and shapes28[0]!=shapes28[1] and memories28[0]!=memories28[1],"distinct routes")
			ok(pictures28==20 and indoor_loads==5 and length_m>820.,"covered both")
			if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==20,"all frames")
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("RIBBON34 ",count," checks, ",length_m," m outside, ",bearer_m," m escort, ",patrol_m," m patrol, ",local_steps," steps, ",taps," taps, ",indoor_loads," loads, ",pictures28," views ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
