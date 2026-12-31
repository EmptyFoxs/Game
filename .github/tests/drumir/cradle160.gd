extends "road160.gd"

# With CRADLE160_FULL=1 keep both long journeys from the sluice, including
# the two conversations at the rope. Otherwise seed only the approach and
# previous ledger and test four combinations through touch at the gate.
const Rig=preload("res://saga/cradle160.gd")

func home159(side:int,proof:String):
	await super.home159(side,proof)
	if failed.is_empty():await load160(side,false)

func go():
	if OS.get_environment("CRADLE160_FULL")=="1":
		await super.go()
		return
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for j in 4:
		var side:=j%2
		var assisted:=j>=2
		save="user://cradle160_%d_%d.cfg"%[j,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		var s=g.saga
		for n in 160:s.answers.append(side if s.scene(n)[0]=="vow" else -1)
		s.paid=160
		s._prepare()
		if assisted:s.witness.history[637]=[32,"dungeon",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(32)+Vector2(0,-3))
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_close"]:await press(cmd)
		await road(w.center(32)+l.DOOR,"city of Yavanna","door32")
		await load160(side,assisted)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("CRADLE160 ",count," checks ",taps," taps ",reloads," DR34 ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))

func checkpoint160():
	if not failed.is_empty():return
	var pos:Vector2=l._pos()
	var n:=Rig.stage(g.saga)
	var aim:String=l.saga_site()
	var cash:int=g.town.data.silver
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save by the rig"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(cfg))
	if not ok(copy!=null,"transfer at the winch"):return
	await retire()
	if not ok(copy.save(save)==OK,"write transferred profile"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(Rig.here(l) and l._pos().distance_to(pos)<.5 and l.sites.has_all(Rig.SITES),"same rig on reload"):return
	if not ok(Rig.live(g.saga) and Rig.stage(g.saga)==n and l.saga_site()==aim,"preserve progress and destination"):return
	ok(g.town.data.silver==cash and g.saga.paid==160 and not g.saga.ready(),"no premature reward")

func step160(i:int,n:int):
	if not failed.is_empty():return
	await station151(Rig.SITES[i])
	if not ok(Rig.stage(g.saga)==n and not g.saga.ready(),"step "+str([i,n,Rig.stage(g.saga),g.notice])):return

func load160(side:int,assisted:bool):
	if not failed.is_empty():return
	if not ok(Rig.here(l) and Rig.live(g.saga) and l.sites.has_all(Rig.SITES) and not g.saga.ready(),"city arrival without credit "+str(l.sites.keys())):return
	for key in Rig.SITES:
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.55) and not l.nav.plan(l.data.start,p).is_empty(),"reachable "+key):return
	var cash:int=g.town.data.silver
	if not side:
		await step160(3,1)
		await step160(0,1)
		var stop:=2 if assisted else 3
		for j in range(2,stop+1):await step160(3,j)
		await step160(3,stop+1)
		await step160(0,stop+1)
		await step160(3,0)
		await step160(3,1)
		await checkpoint160()
		for j in range(2,stop+1):await step160(3,j)
	else:
		await step160(0,5)
		if not assisted:
			await step160(2,0)
			await step160(0,5)
			await step160(1,6)
		await checkpoint160()
		await step160(2,7)
		if not ok(l.nearest()==Rig.SITES[2],"focus stays with porter instead of fence"):return
	if not ok(l.saga_site()==Rig.SITES[0],"return to brake"):return
	await view159("cradle-"+str(side)+"-"+str(assisted))
	await station151(Rig.SITES[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(640)==[32,"city",side] and not g.saga.witness.progress.has(640) and g.saga.encounter()[0]=="read","physical solution before payment"):return
	var at:Vector2=l._pos()
	var due:int=cash+g.saga.silver(160)
	await press("saga_pick0")
	if not ok(g.saga.encounter()[0]=="deed" and not g.saga.receipt,"remember Pashka before payment"):return
	for cmd in ["saga_pick"+str(1-side),"saga_next","saga_close"]:await press(cmd)
	if not ok(g.saga.current()==161 and g.saga.deeds.get(160)==1-side and l.active and l.kind=="city" and l._pos().distance_to(at)<.2 and g.town.data.silver==due,"no jump to 161"):return
	await venue("exit")
	await road(w.center(32)+l.DOOR,"return to Yavanna","door32")
	await station151(Rig.SITES[2])
	if not ok(g.notice==Rig.AFTER[side] and g.town.data.silver==due and g.saga.paid==161,"visible outcome when revisiting"):return
	print("CRADLE160 side ",side," assisted ",assisted," ",due," coins ",taps," taps ",reloads," DR34")
