extends "passage79.gd"

const Parcel=preload("res://saga/parcel79.gd")
var parcel_reports:=[]
var jug_reports:=[]

func play79(side:int):
	await road(w.center(16)+Vector2(6.,11.),"First City road")
	await road(w.center(16)+l.DOOR,"First City gate","door16")
	if not ok(l.region==16 and l.kind=="city" and g.saga.current()==79,"walk into the First City"):return
	if side:await house79(side)
	await venue("market")
	if not ok(l.sites.has_all(Parcel.STALLS) and l.sites.witness34.case_id==Parcel.KEY and l.sites.witness34.node.has_node("Cast_Анунах"),"Anunakh near a separate parcel and stalls"):return
	var bread:Vector2=l.sites[Parcel.STALLS[0]].pos
	var milk:Vector2=l.sites[Parcel.STALLS[1]].pos
	var bench:Vector2=l.sites.witness34.pos
	if not ok(bread.distance_to(milk)>4. and minf(bench.distance_to(bread),bench.distance_to(milk))>2.2,"three distinct destinations"):return
	await venue("witness34")
	await press("saga_sign_wrap")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","packing an empty parcel is rejected"):return
	await press("saga_close")
	await revisit(Parcel.STALLS[side])
	if not ok(Parcel.phase(g.saga)==1<<side and not g.saga.ready(),"one genuine pickup"):return
	await transfer_arha()
	if not ok(l.sites[Parcel.STALLS[side]].served and Parcel.phase(g.saga)==1<<side,"the first stall remains served"):return
	await revisit(Parcel.STALLS[side])
	if not ok(Parcel.phase(g.saga)==1<<side,"repeat pickup has no credit"):return
	await revisit(Parcel.STALLS[1-side])
	await venue("witness34")
	if not ok(Parcel.phase(g.saga)==3 and Parcel.side(g.saga)==side,"materials from the old route affect how Anunakh packs"):return
	await take("memory-lun-parcel-market-"+str(side))
	await press("saga_sign_wrap")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Parcel.KEY)==[16,"market",side],"packing recorded"):return
	if side==0:
		await press("saga_close")
		await venue("exit")
		await house79(side)
		await menu_action("guide_saga")
	if not ok(g.saga.ready() and g.saga.decision==side,"market and household jobs complete"):return
	await press("saga_pick1")
	if not ok(g.saga.receipt and g.saga.paid==80,"receipt is final"):return
	await press("saga_next")
	await press("saga_close")
	await transfer_arha()
	if l.kind=="city":await venue("market")
	await revisit("witness34")
	if not ok(g.notice==Parcel.REPORT[side] and g.saga.traces.get(79)==side and g.saga.echo(80)==Parcel.REPORT[side],"the market retains the parcel and next route remembers"):return
	await venue("exit")
	await venue("house")
	await revisit("witness34")
	if not ok(g.notice==Parcel.JUG_REPORT[side],"the family table preserves the choice"):return
	await take("memory-lun-parcel-house-"+str(side))
	parcel_reports.append(g.saga.echo(80))
	jug_reports.append(g.notice)

func house79(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("house")
	await venue("witness34")
	await press("saga_sign_crest")
	await press("saga_sign_handle")
	if not ok(not g.saga.ready(),"check the other side of the handle"):return
	await press("saga_sign_turn")
	await transfer_arha()
	await venue("witness34")
	if not ok(g.saga.witness.progress.get(Parcel.JUG)==1,"jug turn survived"):return
	await press("saga_sign_handle")
	if not ok(g.saga.ready(),"Dana's mark distinguished from maker's mark"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	await venue("exit")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://parcel79_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 79:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=79
		g.saga.witness.history[g.saga.witness.Clutch78.KEY]=[13,"dungeon",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(16)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play79(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if parcel_reports.size()!=2 or parcel_reports[0]==parcel_reports[1] or jug_reports[0]==jug_reports[1]:failed.append("two distinct returns")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=4:failed.append("four rendered frames")
	print("PARCEL79 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
