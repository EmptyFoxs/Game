extends "ladder146.gd"

const Dial=preload("res://saga/prism147.gd")
const Bed=preload("res://saga/sprout147.gd")
var exhibited:=[]

func take(label:String):
	if label.begins_with("memory-lun-prism-"):await super.take(label)

func ray147(side:int,harvest:int):
	await venue("temple")
	await inspect_vessel()
	if not ok(l.kind=="temple" and l.region==33 and g.saga.tracing,"physical temple reached"):return
	await press("saga_sign_focus147")
	await press("saga_sign_east147")
	if not ok(g.saga.witness.progress.get(Dial.KEY)==5 and not g.saga.ready(),"lead blocks the ray"):return
	await press("saga_sign_north147" if side else "saga_sign_west147")
	await portable67()
	await inspect_vessel()
	if not ok(g.saga.witness.progress.get(Dial.KEY)==(1 if side else 4),"mirror kept its position after restore"):return
	await press("saga_sign_east147" if side else "saga_sign_south147")
	if not ok(not g.saga.ready() and g.saga.witness.progress.get(Dial.KEY)==(3 if side else 8),"deliberate confirmation"):return
	await press("saga_sign_focus147")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Dial.KEY)==[33,"temple",side],"physical focus retained"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	await venue("exit")
	await venue("exit")
	if not ok(w.active and g.saga.decision==1-side,"leave temple then town"):return
	# Each walk ends at a landmark. It must never perform its action.
	for i in 3:
		var at:Vector2=l.saga_world_point()
		var key:String=Bed.SITES[Bed.guide(g.saga)]
		await menu_action("guide_saga")
		await press("saga_go")
		if not ok(w.active and w.travel_target==at and w.auto_interact.is_empty(),"walk only"):return
		for j in 1200:
			if not failed.is_empty() or w.travel_target==null:break
			recover()
			var p:Vector2=w.pos()
			g.step(DELTA)
			g.update_camera(DELTA)
			var dist:float=p.distance_to(w.pos())
			length_m+=dist
			if not ok(dist<.45 and w.data.land(w.pos()) and not w.sail() and w.active and g.page=="" and g.hp>0.,"walk on foot"):return
			if j%48==0:await process_frame
		for j in 8:advance()
		if not ok(w.focus==key and not g.saga.ready(),"approach "+str([key,w.focus,w.pos(),at])):return
		await press("world_use")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Bed.KEY)==[33,"city",harvest],"independent garden outcome"):return
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await road(w.center(33)+l.DOOR,"jade gate","door33")
	await venue("temple")
	await portable67()
	await revisit("witness34")
	if not ok(g.notice==Dial.AFTER[side] and g.saga.echo(148)==Bed.AFTER[harvest]+" "+Dial.AFTER[side],"two memories after the vote and return"):return
	exhibited.append(hash(l.sites.witness34.node.mesh.get_faces()))
	await take("memory-lun-prism-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://prism147_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Bed.ID:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Bed.ID
		g.saga._prepare()
		g.saga.witness.history[g.saga.witness.Ladder.KEY]=[33,"city",side]
		g.saga.witness.history[g.saga.witness.Tackle.KEY]=[33,"city",1-side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(33)+Vector2(0,19))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_trace")
		await press("saga_close")
		await road(w.center(33)+l.DOOR,"approach","door33")
		await ray147(side,1-side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():ok(exhibited.size()==2 and exhibited[0]!=exhibited[1],"distinct temple exhibits")
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==2,"both exhibits")
	print("PRISM147 ",count," checks ",length_m," m ",reloads," DR34 ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
