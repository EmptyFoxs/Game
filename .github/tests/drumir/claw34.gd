extends "manticore34.gd"

# The short path prepares 000–041 only. CLAW34_LONG starts with the
# manticore and timber barrier; neither path writes position or floor state.
var long42:=OS.get_environment("CLAW34_LONG")=="1"
var bare42:=OS.get_environment("CLAW34_BARE")=="1" and not long42
var photos42:=0
var styles42:=[]
var readings43:=[]
var effects:=0
var gears:=[]
var fangs:=[]

func shape42(key:String)->int:
	var mesh:Mesh=l.root.get_node(key).mesh
	ok(mesh.get_surface_count()==1 and l.sites[key].pos.distance_to(l._pos())<3.,"single surface in reach")
	return hash(mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])

func record40(_label:String,_side:int):pass

func photo42(label:String,side:int):
	if not failed.is_empty():return
	photos42+=1
	await take("memory-claw-"+label+str(side))

func voice42(who:String):
	if not failed.is_empty():return
	var actor=l.root.get_node_or_null("Claw34_cast")
	if not ok(actor!=null and actor.who==who,"present "+who):return
	ok(l.valid(g.xz(actor.position),.5),"safe place for "+who)

func ready42(side:int):
	if long42:
		await ready40(side)
		await lenses(side)
		await knots(side)
		return
	save="user://claw_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for i in 42:g.saga.answers.append(1-side if g.saga.scene(i)[0]=="vow" else -1)
	g.saga.paid=42
	if not bare42:
		g.saga.field.choice[41]=side
		g.saga.traces[41]=side
	g.saga._prepare()
	await press("world_open")
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await road(Vector2(-24,24),"edge")
	await road(Vector2(-24,-130),"turn")
	await road(Vector2(58,-146),"east")
	await road(w.center(6)+l.DOOR,"gate","door6")
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_close")

func fight42(key:String):
	if not failed.is_empty():return
	var room=l.root
	for n in 10:
		fight_inside()
		if not failed.is_empty() or room!=l.root:break
		await menu_action("guide_walk:"+key)
		for j in 1200:
			if room!=l.root or l.danger() or g.page!="" or (l.trail.is_empty() and l.target==""):break
			frame_inside()
		if room!=l.root:break
	ok(not l.active or room!=l.root,"stairs "+key)
	print("CLAW34 ",key," ",l._pos()," ",g.hp)

func checkpoint42():
	if not failed.is_empty():return
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"saved profile"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(cfg))
	var prior=cfg.get_value("saga","claw34")
	if not ok(copy!=null and copy.get_value("saga","claw34")==prior,"DR34 winch"):return
	await reload_local()
	if not failed.is_empty():return
	g.saga.field.claw.write(cfg)
	ok(cfg.get_value("saga","claw34")==prior,"same work after title")

func pin42(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await hit("begin")
	if not ok(g.saga.field.playing(g.saga) and l.saga_site()=="dungeon","042 start"):return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("forge")
	await venue(ITEM)
	if not ok(g.saga.witness.here(g.saga) and g.saga.witness.key(g.saga)==169,"axle in forge"):return
	await press("saga_sign_set")
	if not ok(g.saga.witness.notice!="" and not g.saga.ready(),"blocked bearing"):return
	await press("saga_sign_tap")
	await photo42("pin",side)
	await reload_local()
	if not ok(g.saga.witness.progress.get(169)==1,"saved bearing"):return
	await venue(ITEM)
	var gap:int=g.saga.field.claw._gap(g.saga)
	if not long42 and not ok(gap==(2 if bare42 else 1+2*side),"discarded seal or list"):return
	for j in range(1,gap):await press("saga_sign_tap")
	await press("saga_sign_set")
	if not ok(g.saga.ready() and g.saga.tracing,"axle installed"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	await venue("exit")
	await venue("exit")
	await road(w.center(6)+l.DEPTH,"stairs","depth6")

func hoist42(side:int):
	if not failed.is_empty():return
	if not ok(l.saga_site()=="claw34_shop" and l.root.has_node("claw34_shop") and not g.saga.ready(),"manual setup"):return
	await inside_walk("claw34_shop")
	voice42("Пуха")
	await photo42("boards",side)
	await hit("brace" if side==0 else "cable")
	if not ok(l.saga_site()=="claw34_lift" and g.saga.field.claw.load_bits==(0 if bare42 else 10) and not g.saga.ready(),"wood or pulley saves first ride"):return
	await inside_walk("claw34_lift")
	if bare42:await hit("ride1")
	await hit("ride3")
	await hit("ride0" if not side else "ride2")
	await hit("ride3")
	if not ok(g.saga.field.note!="" and g.saga.field.claw.load_bits==(14 if side else 11),"unsafe return held"):return
	await photo42("ride",side)
	await checkpoint42()
	await inside_walk("claw34_lift")
	for seat in [1,2 if not side else 0,3,1]:await hit("ride"+str(seat))
	if not ok(g.saga.field.claw.load_bits==15 and g.saga.paid==42,"all three across"):return
	await checkpoint42()
	await inside_walk("claw34_lift")
	if not ok(g.saga.field.claw.load_bits==15,"return to loaded cage"):return
	var money:int=g.town.data.silver
	await hit("send")
	if not ok(g.saga.receipt and g.saga.field.choice.get(42)==side and g.saga.traces.get(42)==side and g.saga.paid==43 and g.town.data.silver==money+g.saga.silver(42),"lift receipt plus side"):return
	await press("saga_next")
	styles42.append(g.saga.echo(43))
	await press("saga_close")
	await reload_local()
	await revisit("claw34_lift")
	gears.append(shape42("claw34_lift"))
	await photo42("dock",side)

func iron43(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await hit("begin")
	if not ok(l.saga_site()=="down","actual second floor"):return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await crossing_inside("secret")
	if not ok(l.sites.has("fit34_work") and not g.saga.ready(),"gate alone insufficient"):return
	await inside_walk("fit34_work")
	await press("saga_fit_focus")
	if not ok(not g.saga.ready(),"blurred reflection"):return
	await photo42("shard",side)
	for j in 3:await press("saga_fit_rotate")
	await press("saga_fit_focus")
	if not ok(g.saga.tracing and g.saga.ready(),"meteorite examined"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	await fight42("down")

func hunt43(side:int):
	if not failed.is_empty():return
	if not ok(l.level==1 and l.saga_site()=="claw34_brace" and not l.done("boss"),"prepare below"):return
	await inside_walk("claw34_brace")
	await hit("brace" if not side else "cable")
	await checkpoint42()
	if not ok(l.saga_site()=="boss" and g.saga.field.claw.mode==side,"plan saved"):return
	voice42("Бомба")
	await photo42("club",side)
	await crossing_inside("boss")
	if not failed.is_empty():return
	if g.saga.field.claw.issued:effects+=1
	if not ok(l.done("boss") and l.saga_site()=="claw34_fang" and not g.saga.ready(),"guardian alone insufficient"):return
	await inside_walk("claw34_fang")
	await hit("draw")
	if not ok(g.saga.field.note!="" and g.saga.paid==43,"bad angle retained"):return
	await hit("cut")
	voice42("Вжик")
	await photo42("cut",side)
	await checkpoint42()
	if not ok(l.done("boss") and l.saga_site()=="claw34_fang" and g.saga.field.claw.cut==1,"remain at lair"):return
	await inside_walk("claw34_fang")
	if side:await hit("cut")
	await hit("draw")
	if not ok(g.saga.ready() and g.saga.field.choice.get(43)==side and g.saga.paid==43,"trophy before report"):return
	await reload_local()
	if not ok(g.saga.ready() and g.saga.field.choice.get(43)==side and l.done("boss") and g.saga.paid==43,"pending trophy restored"):return
	await menu_action("guide_saga")
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.field.choice.get(43)==side and g.saga.traces.get(43)==side and g.saga.paid==44,"trophy and trace"):return
	await press("saga_next")
	await press("saga_close")
	await reload_local()
	await revisit("claw34_fang")
	readings43.append(l.sites.claw34_fang.title)
	fangs.append(shape42("claw34_fang"))
	await photo42("trophy",side)
	await fight42("exit")
	if not ok(l.active and l.level==0 and l.sites.has("claw34_lift"),"lift still there"):return
	await fight42("exit")
	ok(w.active and w.pos().distance_to(w.center(6)+l.DEPTH)<3. and g.saga.current()==44 and g.saga.field.choice.get(43)==side and g.saga.traces.get(43)==side,"at valley mouth with evidence")

func road43(side:int):
	await ready42(side)
	await pin42(side)
	await hoist42(side)
	await iron43(side)
	await hunt43(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	capture_dir=OS.get_environment("CLAW34_SHOTS")
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		if not failed.is_empty():break
		await road43(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():
		ok(styles42[0]!=styles42[1] and readings43[0]!=readings43[1] and photos42==16,"two livelihoods")
		ok(gears[0]!=gears[1] and fangs[0]!=fangs[1],"separate 3D outcomes")
		ok(effects==2,"two actual assists")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"sixteen frames")
	print("CLAW34 ",count," checks ",indoor_loads," restores ",length_m," m ",taps," taps ",underground," casts ",effects," assists ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
