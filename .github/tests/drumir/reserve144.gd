extends "jade143.gd"

const Reserve=preload("res://saga/reserve144.gd")
var reserve_shots:=false

# Pick the opposite route to the one taken at the bridge in 143.
# The seal must follow what the player does here, not the previous save.
func play144(side:int):
	if not failed.is_empty():return
	var origin:Vector2=l._pos()
	await menu_action("guide_saga")
	for key in ["saga_shelf","saga_pause","saga_play","saga_close"]:await press(key)
	if not ok(Reserve.live(g.saga) and Reserve.in_room(l) and l._pos().distance_to(origin)<.2,"resume the order at the same table"):return
	if not ok(l.sites.has_all(Reserve.SITES) and l.saga_site()==Reserve.SITES[1-side],"the bridge changes the suggested first stop"):return
	if not ok(g.saga.goal()[0]=="boss" and not g.saga.ready(),"ordinary dungeon entry cannot take the order"):return
	# Inject only the generic defeat notification. It must not bypass either route.
	var before_kill:int=g.saga.main_count
	g.saga.signal_event("boss",33,"dungeon")
	if not ok(not g.saga.ready() and g.saga.main_count==before_kill and not g.saga.witness.history.has(Reserve.RECORD),"a boss defeat cannot replace the physical order"):return
	var seal:String=Reserve.SITES[3]
	await use130(seal)
	if not ok(not g.saga.ready() and Reserve.stage(g.saga)==0,"a seal without a warrant is refused"):return
	await use130(Reserve.SITES[side])
	if not ok(not g.saga.ready() and Reserve.stage(g.saga)==(4 if side else 1),"first clue in hand"):return
	if reserve_shots:await take("memory-lun-reserve-"+("ledger" if side else "watch"))
	var stage_before:=Reserve.stage(g.saga)
	await portable67()
	if not ok(Reserve.stage(g.saga)==stage_before and l.saga_site()==Reserve.SITES[1-side],"the other clue is marked after DR34"):return
	await use130(Reserve.SITES[1-side])
	if not side:
		if not ok(l.saga_site()==Reserve.SITES[2],"the guard needs the dial"):return
		await use130(Reserve.SITES[2])
	if not ok(not g.saga.ready() and Reserve.stage(g.saga)==(5 if side else 3) and l.saga_site()==seal,"the order still needs the seal"):return
	await portable67()
	if not ok(l.saga_site()==seal and not g.saga.witness.history.has(Reserve.RECORD),"no premature reward after reload"):return
	await use130(seal)
	var record:=[33,"dungeon",side]
	if not ok(g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(Reserve.RECORD)==record,"physical choice of the reserve"):return
	if not ok(not g.saga.witness.progress.has(Reserve.RECORD),"the seal consumes partial progress"):return
	var coins:int=g.town.data.silver
	var fee:int=g.saga.silver(144)
	var pos:Vector2=l._pos()
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if not ok(l._pos().distance_to(pos)<.2 and g.saga.current()==145 and g.saga.paid==145 and g.town.data.silver==coins+fee,"one reward without moving the hero"):return
	await portable67()
	if not ok(g.saga.witness.history.get(Reserve.RECORD)==record and g.saga.witness.history.get(J.RECORD)==[33,"dungeon",1-side],"two independent records after restart"):return
	await revisit(seal)
	if not ok(l.sites[seal].state==6+side and g.notice==Reserve.OUT[side] and g.saga.echo(145)==Reserve.OUT[side] and not g.saga.ready(),"the seal and Orcus remember the same decision"):return
	if reserve_shots:await take("memory-lun-reserve-"+("signatures" if side else "bolt"))

func route144(side:int):
	save="user://reserve144_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for n in J.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=J.ID
	g.saga._prepare()
	g.saga.witness.history[Circuit.CORE]=[18,"dungeon",1-side]
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	w.enter(w.center(33)+Vector2(7,13))
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_close")
	await road(w.center(33)+l.DOOR,"Jade gate","door33")
	await play143(1-side)
	await play144(side)

func go():
	# Later missions reuse route144 without collecting these four frames.
	reserve_shots=true
	capture_dir=OS.get_environment("TALES34_SHOTS")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await route144(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("RESERVE144 ",count," checks ",length_m," m outdoors ",local_steps," interior steps ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
