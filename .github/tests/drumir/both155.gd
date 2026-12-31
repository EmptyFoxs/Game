extends "copper155.gd"
const Trap=preload("res://saga/snare155.gd")
func take(label:String):
	if label.begins_with("snare") or label=="Lost City":return
	await super.take(label)

func visit155(j:int,label:String):
	await road(w.center(3)+Trap.OFFSETS[j],label,Trap.SITES[j])

func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://both155_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 154:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.witness.history[600]=[20,"dungeon",side]
		g.saga.witness.history[612]=[2,"city",side]
		g.saga.paid=154
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(3)+Vector2(6,11))
		var entry:Vector2=w.pos()
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_close"]:await press(cmd)
		if not ok(w.pos()==entry and w.travel_target==null and Terrace.live(g.saga),"free start"):break
		var prefix:="terrace154-%d-"%side
		for j in [side,1-side,2+side,3-side]:
			await visit154(j,prefix+Terrace.SITES[j])
			if not failed.is_empty():break
		if not ok(g.saga.ready() and g.saga.witness.history.get(616)==[3,"city",side],"direction selects outcome"):break
		for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
		await visit154(2+side,prefix+"return")
		ok(g.notice==Terrace.AFTER[side] and g.saga.current()==155,"proof on return")
		if not failed.is_empty():break
		if not ok(Trap.live(g.saga),"still wants snare"):break
		var reason:="snare155-%d-"%side
		g.saga.signal_event("kill",3,"")
		if not ok(not g.saga.ready(),"kills give no credit"):break
		await visit155(2,reason+"locked")
		if not ok(not g.saga.ready(),"locked trap"):break
		if side==0:
			await visit155(1,reason+"winch")
			await press("watch_sneak")
			await visit155(0,reason+"silence")
			if not ok(Trap.stage(g.saga)==3,"quiet approach"):break
			await press("watch_sneak")
			await visit155(2,reason+"noise")
			if not ok(not g.saga.ready(),"noisy rescue refused"):break
			await press("watch_sneak")
		else:
			await visit155(0,reason+"call")
			await visit155(1,reason+"wrong_side")
			if not ok(Trap.stage(g.saga)==4,"south side cannot drop net"):break
			await road(w.center(3)+Trap.OFFSETS[1]+Vector2(0,-1.75),reason+"north",Trap.SITES[1])
			if not ok(Trap.stage(g.saga)==12,"north release"):break
		await visit155(2,reason+"release")
		if not ok(g.saga.ready() and g.saga.witness.history.get(620)==[3,"city",side],"outcome"):break
		if not ok(g.saga.encounter()[0]=="read","no ordeal"):break
		for cmd in ["saga_pick0","saga_pick"+str(side),"saga_next","saga_close"]:await press(cmd)
		await visit155(2,reason+"return")
		ok(g.notice==Trap.AFTER[side] and g.saga.current()==156 and g.saga.paid==156 and g.saga.deeds.get(155)==side,"proof on return")
		if not failed.is_empty():break
		if not ok(g.saga.witness.history.get(621)==[3,"city",1-side] and g.saga.witness.history.get(620)==[3,"city",side],"independent physical results"):break
		if not ok(g.saga.echo(156).contains(Trap.AFTER[side]) and g.saga.echo(156).contains(Coil.AFTER[1-side]),"both in 156"):break
		await road(w.center(3)+l.DOOR,"Lost City","door3")
		if not ok(l.sites.has_all(Coil.SITES),"revisit portico after signature"):break
		for k in Coil.SITES:
			await station151(k)
			if not ok(g.notice==Coil.AFTER[1-side] and g.saga.current()==156,"retained witness after signing"):break
		print("DOUBLE155 ",side," ",g.saga.echo(156)," ",g.saga.decision)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("BOTH155 ",count," checks ",length_m," m ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
