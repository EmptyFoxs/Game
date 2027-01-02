extends "stamp90.gd"

const Mould=preload("res://saga/mould91.gd")
const Hands91=preload("clay86.gd")
var trays91:=[]

func temple91(side:int,method:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await venue("temple")
	if not ok(l.sites.has_all(Mould.SITES) and l.sites.witness34.pos==Mould.TABLE,"both vessels and worktop in the temple"):return
	var bench:=Mould.lane(g.saga)
	var supply:String=Mould.SITES[method]
	if side:
		await revisit(Mould.SITES[1-method])
		if not ok(Mould.method(g.saga)!=method and not g.saga.ready(),"supplies can be exchanged before the roll"):return
		await revisit(supply)
	await venue("witness34")
	await press("saga_sign_lift")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","no ready-made mould"):return
	await press("saga_sign_inspect")
	if not ok(g.saga.witness.notice==Mould.CUES[side],"different observed edge"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not side:
		if not ok(l.saga_site() in Mould.SITES,"guide recommends water or cloth"):return
		await revisit(supply)
	if not ok(Mould.method(g.saga)==method and l.saga_site()=="witness34","supplies chosen in person"):return
	await portable67()
	if not ok((Mould.state(g.saga)&7)==3 and Mould.method(g.saga)==method,"wetness and edge retained"):return
	await venue("witness34")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	var axis:=Vector2.DOWN if side else Vector2.RIGHT
	if method:axis=-axis
	if not ok(l.sites.witness34.marker.visible and l.valid(bench+axis*.86,.4) and l.valid(bench-axis*.86,.4),"accessible marked lane"):return
	Hands91.move86(self,bench+(Vector2.RIGHT if side else Vector2.DOWN)*.56)
	Hands91.move86(self,bench+axis*.86)
	Hands91.move86(self,bench-axis*.86)
	if not ok((Mould.state(g.saga)&Mould.DONE)==0 and not g.saga.ready(),"wrong direction rejected"):return
	Hands91.move86(self,bench)
	await take("memory-lun-mould-work-"+str(side))
	Hands91.move86(self,bench+axis*.86)
	if not ok(bool(Mould.state(g.saga)&Mould.DONE) and not g.saga.ready(),"rolled edge with stick, lift still required"):return
	await portable67()
	await venue("witness34")
	await press("saga_sign_lift")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Mould.KEY)==[18,"temple",method] and not l.sites.has(Mould.SITES[0]) and not l.sites.has(Mould.SITES[1]),"physical mould ready"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	await venue("exit")

func lesson91(side:int,method:=-1):
	if method<0:method=side
	await road(w.center(18)+Vector2(6,11),"First Temple road")
	await road(w.center(18)+l.DOOR,"First Temple gate","door18")
	if side:await temple91(side,method)
	if side:
		var source:String=g.saga.accounts.witness(91)
		await venue(source)
		await press("life_back")
	await venue("companion")
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready() and g.saga.accounts.told.get(91)==side,"heard Dimka at the temple city"):return
	if not side:
		await press("saga_close")
		if g.page=="district":await press("guide_back")
		await temple91(side,method)
		await menu_action("guide_saga")
	await press("saga_pick1")
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not ok(g.saga.current()==92 and g.saga.traces.get(91)==1-side,"the stonemason's chapter retains the decision"):return
	await venue("temple")
	await portable67()
	await revisit("witness34")
	if not ok(g.notice==Mould.GUIDE[method] and l.sites.witness34.title==Mould.AFTER[method] and g.saga.echo(92)==Mould.GUIDE[method],"retained mould "+str([g.notice,l.sites.witness34.title,g.saga.echo(92),g.saga.witness.history.get(Mould.KEY)])):return
	trays91.append(g.notice)
	await take("memory-lun-mould-return-"+str(side))

func old_rolls91():
	# Isolated compatibility data. Never rewrite the live profile mid-route.
	for hammer in 2:
		var saved:={"witness":{"Stamp90":Stamp,"history":{Stamp.HAMMER:[12,"forge",hammer]},"progress":{}}}
		for value in [3,7]:
			saved.witness.progress[Mould.KEY]=value
			ok((Mould.state(saved)&7)==value and Mould.method(saved)==hammer,"old roll preserves the hammer mark")
		for material in 2:
			saved.witness.progress[Mould.KEY]=7|Mould.CHOSEN|(Mould.CLOTH if material else 0)
			ok(Mould.method(saved)==material and Mould.pattern(saved)==hammer,"recorded method independent of hammer")
		saved.witness.progress[Mould.KEY]=255
		ok(Mould.state(saved)==0,"invalid work does not yield a free mould")

func go():
	old_rolls91()
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://mould91_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 91:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=91
		g.saga.witness.history[Stamp.HAMMER]=[12,"forge",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(18)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await lesson91(side,1-side if OS.get_environment("MOULD91_CROSS")=="1" else side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(trays91.size()==2 and trays91[0]!=trays91[1],"distinct temple forms")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("MOULD91 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
