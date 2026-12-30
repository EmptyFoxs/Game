extends "pact107.gd"

const Armor109=preload("res://saga/mirror109.gd")
const Assault=preload("res://saga/tuzik108.gd")
var outcomes:=[]

func examine109(side:int):
	await venue("castle")
	await inspect_vessel()
	await press("saga_sign_exchange")
	if not ok(not g.saga.ready() and Armor109.found(g.saga)==0,"arrival cannot resolve the exchange"):return
	await press("saga_close")
	await revisit(Armor109.SITES[side])
	if not ok(Armor109.found(g.saga)==1<<side and g.notice==Armor109.FINDINGS[side],"clue from the first physical object"):return
	await portable67()
	await revisit(Armor109.SITES[1-side])
	if not ok(Armor109.found(g.saga)==3 and g.notice==Armor109.FINDINGS[1-side],"other part gives a different clue"):return
	await take("memory-lun-mirror-castle-"+str(side))
	await inspect_vessel()
	await press("saga_sign_exchange")
	if not ok(g.saga.ready() and g.saga.encounter()[0]=="vow","Asmodeus offers both resolutions only after inspection"):return
	await press("saga_close")
	await venue("exit")

func forge109(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("forge")
	await inspect_vessel()
	await press("saga_sign_rings")
	await press("saga_sign_pad")
	if not ok(not g.saga.ready() and g.saga.witness.progress.get(Armor109.FORGE)==0,"rings require a single reference strike"):return
	await press("saga_sign_plate")
	await portable67()
	await inspect_vessel()
	await press("saga_sign_rings")
	if not ok(g.saga.witness.progress.get(Armor109.FORGE)==3,"second response recorded with sound muted"):return
	await take("memory-lun-mirror-forge-"+str(side))
	await press("saga_sign_pad" if side==0 else "saga_sign_frame")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Armor109.FORGE)==[30,"forge",side],"both workbench policies preserve their own result"):return
	# Choose a contrary journal account to ensure it cannot overwrite the piece.
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	await venue("exit")

func solve109(side:int):
	await road(w.center(30)+Vector2(6,11),"Mirror road")
	await road(w.center(30)+l.DOOR,"Mirror gate","door30")
	if side:await forge109(side)
	await examine109(side)
	if not side:await forge109(side)
	await menu_action("guide_saga")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==110 and g.saga.answers[109]==side and g.saga.echo(110)==Armor109.AFTER[side],"chosen exchange changes next chapter"):return
	await venue("castle")
	if not ok(l.sites.has(Armor109.SITES[side]) and not l.sites.has(Armor109.SITES[1-side]),"visible consequence at the castle"):return
	await revisit(Armor109.SITES[side])
	if not ok(g.notice==Armor109.AFTER[side],"castle consequence gives the correct testimony"):return
	await venue("exit")
	await venue("forge")
	await revisit("witness34")
	if not ok(g.notice==Armor109.FORGED[side] and g.saga.witness.history[Armor109.FORGE][2]==side,"forged piece survives an independent journal decision"):return
	outcomes.append(g.notice)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://mirror109_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 109:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=109
		g.saga.witness.history[Assault.KEY]=[30,"city",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		if not g.muted:await press("sound")
		w.enter(w.center(30)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await solve109(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(outcomes==Armor109.FORGED,"two lasting outcomes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("MIRROR109 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
