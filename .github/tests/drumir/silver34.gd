extends "witness34.gd"
var sea:=0
func advance():
	var start:Vector2=w.pos()
	g.step(DELTA)
	g.update_camera(DELTA)
	frames+=1
	var distance:float=start.distance_to(w.pos())
	length_m+=distance
	worst=maxf(worst,distance)
	if w.sail():sea+=1
	ok(g.hp>0. and w.active and g.page=="" and distance<.55,"uninterrupted walk")
	ok(w.sail()!=w.data.land(w.pos()) and w.travel_target==null,"on correct surface")


var scenes:=0
var supplies:=[]
var badges:=[]
var flags:=[]
var cases:=[]
var opened:=0

# Open sea chunks have an ocean, not a second terrain tile.
func seam(a:Vector2i,b:Vector2i):
	if a==b:return
	if not ok(w.chunks.has(a) and w.chunks.has(b) and (a-b).length()<1.5,"streamed path"):return
	if a.x!=b.x and a.y!=b.y:
		var c:=Vector2i(a.x,b.y)
		seam(a,c)
		seam(c,b)
	elif w.chunks[a].root.has_node("Soil") and w.chunks[b].root.has_node("Soil"):super.seam(a,b)
	else:ok(w.sea.ocean.is_visible_in_tree(),"ocean visible")

func shot(name:String,side:int):
	scenes+=1
	await take("memory-silver-"+name+str(side))

func start38(side:int):
	save="user://silver34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for j in 38:g.saga.answers.append(side if g.saga.scene(j)[0]=="vow" else -1)
	g.saga.paid=38
	g.saga.field.choice[37]=side
	g.saga.traces[37]=side
	g.saga._prepare()
	await press("world_open")
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await menu_action("guide_saga")
	await press("saga_play")
	await hit("begin")
	await road(Vector2(-24,24),"edge")
	await road(Vector2(-24,-130),"turn")
	await road(Vector2(-122,-165),"headland")
	await road(w.center(16)+l.DOOR,"gate","door16")

func trail38(i:int,side:int):
	var room:="forge" if i==38 else "inn"
	var id:=i*4+1
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue(room)
	if not ok(l.sites.has(ITEM) and l.sites[ITEM].case_id==id and not g.saga.ready(),"physical evidence "+room):return
	await venue(ITEM)
	if not ok(g.saga.witness.here(g.saga) and not g.saga.ready() and l.sites[ITEM].node.mesh.get_surface_count()==1,"no automatic trace"):return
	await press("saga_sign_pour" if i==38 else "saga_sign_lay")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","invalid first move rejected"):return
	await press("saga_sign_sift" if i==38 else "saga_sign_name")
	await press("saga_sign_"+(("0" if side==0 else "1") if i==38 else "rev"))
	var prev:int=g.saga.witness.progress[id]
	await shot(room,side)
	await reload_local()
	if not ok(g.saga.witness.progress.get(id)==prev,"trace restarted "+room):return
	await venue(ITEM)
	if i==38:
		await press("saga_sign_"+("3" if side==0 else "2"))
		await press("saga_sign_pour")
	else:
		if side==0:await press("saga_sign_rev")
		else:
			for j in 4:await press("saga_sign_fwd")
		await press("saga_sign_lay")
	if not ok(g.saga.ready() and g.saga.tracing,"work completed at site"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	await venue("exit")

func hearing(i:int,side:int):
	if not ok(l.saga_site()=="companion" and l.visitor==g.saga.speaker(),"Thror or Zena present"):return
	if side==1:
		await venue("companion")
		await press("talk34_ask")
		for j in 970:
			if g.page!="":break
			var before:Vector2=l._pos()
			g.step(1./60.)
			local_steps+=1
			if not ok(before.distance_to(l._pos())<.5,"footsteps to witness"):return
		if not ok(g.page=="life" and g.saga.accounts.evidence.has(i),"real witness "+str(i)):return
		await press("life_back")
	await venue("companion")
	await shot("witness"+str(i),side)
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.accounts.told.get(i)==side and not g.saga.ready() and g.saga.field.playing(g.saga),"no credit for hearing alone"):return
	await hit("resume")
	await reload_local()
	ok(g.saga.accounts.told.get(i)==side and l.saga_site()=="exit","testimony survives restart")

func before_work(i:int,side:int):
	if not failed.is_empty():return
	if side==0:await trail38(i,side)
	if not failed.is_empty():return
	await hearing(i,side)
	if not failed.is_empty():return
	if side==1:await trail38(i,side)
	if not failed.is_empty():return
	if not ok(g.saga.decision==side and not g.saga.ready(),"different orders"):return
	await venue("exit")
	await mark(i,0)

func verify_port():
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"source for DR34"):return
	var codec=g.profiles.transfer
	var copied=codec.decode(codec.encode(cfg))
	if not ok(copied!=null and copied.get_value("saga","silver34")==cfg.get_value("saga","silver34"),"restored DR34"):return
	opened+=1

func frame38(side:int):
	await before_work(38,side)
	if not failed.is_empty():return
	await hit("joint" if side else "silver")
	await hit("seal")
	if not ok(g.saga.field.note!="" and not g.saga.ready(),"misplaced support"):return
	# Aura gives pins 0,2,4. A turned carrier mark (0,2,3) leaves 1,4,5.
	await hit("1" if side else "0")
	await hit("resume")
	await relaunch()
	verify_port()
	if not ok(g.saga.field.silver.plan==side and g.saga.field.silver.pins==1<<side,"pins retained"):return
	await press("world_use")
	for n in ([4,5] if side else [2,4]):await hit(str(n))
	await shot("support",side)
	await hit("seal")
	if not ok(g.saga.ready() and g.saga.field.choice.get(38)==side and not g.saga.receipt,"still need order"):return
	for n in [3,1,2,0]:await press("saga_pick"+str(n))
	if not ok(g.saga.receipt and g.saga.paid==39 and g.saga.traces.get(38)==side,"order with trace"):return
	await press("saga_next")
	if not ok(g.saga.echo(39)!="" and g.saga.current()==39,"promise reaches Zena"):return
	await press("saga_close")
	await road(w.center(16)+l.DOOR,"forge legacy","door16")
	await venue("forge")
	if not ok(l.sites[ITEM].result==side,"hammer or vial"):return
	cases.append(l.sites[ITEM].title)
	await revisit(ITEM)
	await shot("smith",side)
	await venue("exit")
	await venue("exit")
	await menu_action("guide_saga")
	await hit("begin")
	await road(Vector2(-204,-173),"reeds")
	await road(Vector2(-298,-120),"coast")
	await road(Vector2(-471,-69),"water")
	await road(Vector2(-520,32),"estuary")
	await road(w.center(14)+l.DOOR,"gate","door14")

func frame39(side:int):
	await before_work(39,side)
	if not failed.is_empty():return
	await hit("line" if side else "carrier")
	if not ok(g.page=="" and l.saga_world_point()==w.objs[g.saga.field.id(39,side+1)].pos,"crew came to second post"):return
	await mark(39,side+1)
	await hit("hold" if side else "lift")
	if not ok(not g.saga.ready() and g.saga.field.note!="","wrong arrangement"):return
	await hit("up" if side else "left")
	await hit("resume")
	await relaunch()
	verify_port()
	if not ok(g.saga.field.silver.plan==side and (g.saga.field.silver.knots if side else g.saga.field.silver.pins)==(3 if side else 1),"rigging retained"):return
	await press("world_use")
	if side:
		await hit("up")
		await hit("down")
	else:
		await hit("right")
		await hit("right")
	await shot("crew",side)
	await hit("hold" if side else "lift")
	if not ok(g.saga.ready() and g.saga.field.choice.get(39)==side and not g.saga.receipt,"vow stays independent"):return
	var pay:int=g.town.data.silver
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==40 and g.saga.traces.get(39)==side and g.town.data.silver==pay+g.saga.silver(39),"one regular award"):return
	await press("saga_next")
	await press("saga_close")
	await road(w.center(14)+l.DOOR,"inn legacy","door14")
	await venue("inn")
	if not ok(l.sites[ITEM].result==side,"family or ransom"):return
	badges.append(l.sites[ITEM].title)
	await revisit(ITEM)
	await shot("inn-legacy",side)
	await venue("exit")
	await venue("exit")

func after40(side:int):
	if not failed.is_empty():return
	await road(Vector2(-520,32),"back")
	await road(Vector2(-471,-69),"water")
	await road(Vector2(-298,-120),"coast")
	await road(Vector2(-204,-173),"reeds")
	await road(Vector2(-122,-165),"headland")
	await road(Vector2(-24,-130),"turn")
	await road(Vector2(58,-146),"east")
	await road(w.center(6)+Vector2(10,15),"end")
	if not failed.is_empty():return
	var id:="star40_pack"
	if not ok(g.saga.current()==40 and g.saga.answers[39]==1-side and w.objs.has(id) and w.objs[id].node.visible,"camp after sea"):return
	var cargo:int=g.gear.materials[3+side]
	if not ok(g.saga.field.choice.get(39)==side and g.saga.accounts.told.get(38)==side and g.saga.accounts.told.get(39)==side,"testimonies and field jobs intact"):return
	var at:Vector2=w.objs[id].pos
	var model:MeshInstance3D=w.objs[id].node.get_node("FieldCase")
	if not ok(model.mesh.get_surface_count()==1 and w.valid(at,.65),"safe one-surface camp"):return
	supplies.append(hash(model.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	flags.append(g.saga.echo(40))
	await road(at,"camp",id)
	if not ok(g.saga.field.silver.packed and g.gear.materials[3+side]==cargo+2-side and not g.saga.ready(),"cargo without kill credit"):return
	await relaunch()
	await shot("camp",side)
	await press("world_use")
	if not ok(g.saga.field.silver.packed and g.gear.materials[3+side]==cargo+2-side,"no double supplies"):return
	await menu_action("guide_saga")
	await press("saga_shelf")
	await press("saga_history")
	if not ok(g.saga.diary==39 and g.saga.field.result(39)[1]!="","Zena in diary"):return
	await shot("accord",side)
	await press("saga_prev")
	if not ok(g.saga.diary==38 and g.saga.field.result(38)[1]!="","Thror in diary"):return
	await press("saga_close")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("SILVER34_SHOTS")
	for side in 2:
		if not failed.is_empty():break
		await start38(side)
		await frame38(side)
		await frame39(side)
		await after40(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():
		ok(supplies[0]!=supplies[1] and badges[0]!=badges[1] and cases[0]!=cases[1] and flags[0]!=flags[1] and opened==4 and sea>100.,"distinct camps, records and chambers")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==20,"twenty frames")
	print("SILVER34 ",count," checks ",restored+indoor_loads," restarts ",local_steps," steps ",length_m," m ",sea," sea frames ",taps," taps ",snapshots," frames, ",opened," DR34, failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
