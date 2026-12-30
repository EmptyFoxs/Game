extends "nest142.gd"

const Wax=preload("res://saga/wax149.gd")
var shapes149:=[]

func take(label:String):
	if label.begins_with("memory-lun-wax-"):await super.take(label)

# Restore the decoded bytes after shutdown so a save on quitting cannot mask
# missing puzzle fields in DR34.
func transfer_wax149():
	if not failed.is_empty():return
	var point:Vector2=l._pos()
	var work:Dictionary=g.saga.fittings.work.duplicate(true)
	var marks:Dictionary=g.saga.fittings.archive.duplicate()
	var story:Dictionary=g.saga.witness.history.duplicate(true)
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"physical profile"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(cfg)
	var copy=codec.decode(text)
	if not ok(text.begins_with("DR34.") and copy!=null,"portable wax"):return
	await retire()
	if not ok(copy.save(save)==OK,"write decoded profile"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(l.active and l.kind=="dungeon" and l.region==33 and l.level==0 and l._pos().distance_to(point)<.51,"back by the same grate"):return
	ok(work==g.saga.fittings.work and marks==g.saga.fittings.archive and story==g.saga.witness.history,"work, access and decisions after DR34")

func answer149(side:int):
	await press("saga_care" if side else "saga_watch")
	ok(g.saga.decision==1-side,"contrary testimony")

func steps149(side:int):
	await venue("dungeon")
	var f=g.saga.fittings
	if not ok(l.region==33 and l.kind=="dungeon" and l.saga_site()=="secret" and f.key(g.saga)==Wax.FIT,"follow the grate, still closed on entry"):return
	fight_inside()
	if side:
		await inside_walk(f.PASS)
		await press(F142+"left")
		await press(F142+"wedge")
	else:await approach77("secret")
	if not ok(l.done("secret")==(side==0) and not g.saga.ready() and l.saga_site()==f.PLACE,"neither passage solves the wax"):return
	await inside_walk(f.PLACE)
	await separate142(F142,5)
	await press(F142+"freeze149")
	await press(F142+"rise149")
	if not ok(not g.saga.ready() and f.notice!="" and f.bundle(g.saga)==[side*3,0,0],"cold wax cannot rise or leave an early mark"):return
	for cmd in ["warm149","warm149","rise149","warm149","warm149"]:await press(F142+cmd)
	if not ok(f.bundle(g.saga)==[side*3,0,1] and f.notice!="","overheating on the first step spills wax"):return
	for cmd in ["warm149","rise149"]:await press(F142+cmd)
	var model:=hash(l.sites[f.PLACE].node.mesh.get_faces())
	await transfer_wax149()
	f=g.saga.fittings
	await inside_walk(f.PLACE)
	if not ok(f.bundle(g.saga)==[side*3,1,1] and hash(l.sites[f.PLACE].node.mesh.get_faces())==model,"same wax, heat and detour after DR34"):return
	await take("memory-lun-wax-steps-"+str(side))
	await press(F142+"rise149")
	await press(F142+"pour149")
	if not ok(not g.saga.ready() and f.notice!="","solid wax cannot enter the gutter"):return
	for cmd in ["warm149","warm149","freeze149"]:await press(F142+cmd)
	if not ok(not g.saga.ready() and f.notice!="","liquid wax cannot hold a warning"):return
	if not side:
		for j in 2:await press(F142+"cool149")
	await press(F142+("pour149" if side else "freeze149"))
	if not ok(g.saga.ready() and g.saga.witness.history.get(Wax.RECORD)==[33,"dungeon",side] and f.archive.get(Wax.FIT)==side and not f.work.has(Wax.FIT),"physical mark and approach recorded before testimony"):return
	await answer149(side)
	await press("saga_close")
	if not ok(not g.saga.ready(),"the city case stays open"):return
	await inside_walk("exit")

func return149(side:int):
	if not failed.is_empty():return
	if not ok(l.region==33 and l.kind=="city","return to the city by the stairs"):return
	for site in ["pillar149_root","pillar149_roof"]:
		await use130(site)
		if site=="pillar149_roof":
			var target:int=g.saga.witness.Pillar.target(g.saga)
			if not ok(target==(4 if side else 2),"molten wax exposes the opposite notch"):return
			for j in target:await press(H142+"right149")
			await press(H142+"fix149")
	await use130("pillar149_root" if side else "pillar149_shadow")
	if not ok(g.saga.ready() and g.saga.witness.history.get(596)==[33,"city",1-side],"independent report on the square"):return
	var gold:int=g.town.data.silver+g.saga.silver(149)
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	if not ok(g.saga.paid==150 and g.saga.current()==150 and g.town.data.silver==gold,"one payment for chapter 149"):return
	await venue("dungeon")
	await transfer_wax149()
	var f=g.saga.fittings
	if not ok(l.sites.has(f.MARK) and g.saga.witness.history.get(Wax.RECORD)==[33,"dungeon",side],"recorded wax on returning to the grate"):return
	await approach77(f.MARK)
	if not ok(g.notice==Wax.MEMO[side] and g.saga.paid==150 and g.town.data.silver==gold,"wax rather than testimony on the step, no repeat payment"):return
	shapes149.append(hash(l.sites[f.MARK].node.mesh.get_faces()))
	await take("memory-lun-wax-return-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://wax149_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 149:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=149
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(33)+Vector2(7,13))
		var start:Vector2=w.pos()
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_trace","saga_close"]:await press(cmd)
		if not ok(start==w.pos() and w.travel_target==null and g.saga.tracing and l.saga_world_point()==w.center(33)+l.DEPTH,"journal leaves the hero outside"):break
		await road(w.center(33)+l.DOOR,"Jade gate","door33")
		await steps149(side)
		await return149(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():ok(shapes149.size()==2 and shapes149[0]!=shapes149[1],"solid mark and filled gutter have distinct geometry")
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("WAX149 ",count," checks ",length_m," m ",local_steps," interior steps ",reloads," DR34 ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
