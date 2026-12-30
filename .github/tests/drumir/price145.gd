extends "reserve144.gd"

const Price=preload("res://saga/price145.gd")
const COPIES:=["saga_sign_gold145","saga_sign_goose145"]

func feathers145(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if side:
		await venue(g.saga.accounts.witness(Price.ID))
		await press("life_back")
	await venue("companion")
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready() and g.saga.accounts.told.get(Price.ID)==side,"independent testimony in town"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")

func play145(side:int):
	if not failed.is_empty():return
	await venue("exit")
	if side:await feathers145(side)
	await venue("castle")
	if not ok(l.sites.has_all(Price.SITES) and Price.live(g.saga) and not g.saga.ready(),"castle and two scribes, no automatic credit"):return
	await inspect_vessel()
	await press("saga_sign_confirm145")
	if not ok(Price.state(g.saga)==0 and not g.saga.ready(),"no payment without the receipts"):return
	await press("saga_close")
	await revisit(Price.SITES[side])
	if not ok(Price.state(g.saga)==1<<side and g.notice==Price.LINES[side],"first scribe and quill"):return
	await portable67()
	if not ok(l.saga_site()==Price.SITES[1-side],"other scribe after transfer"):return
	await revisit(Price.SITES[1-side])
	if not ok(Price.state(g.saga)==3 and l.saga_site()=="witness34" and g.notice==Price.LINES[1-side],"independent second receipt"):return
	await inspect_vessel()
	await press(COPIES[side])
	await press("saga_sign_confirm145")
	if not ok(not g.saga.ready() and not Price.signed(g.saga) and not g.saga.witness.notice.is_empty(),"the original from 144 cannot be crossed off"):return
	await press(COPIES[1-side])
	await portable67()
	if not ok(Price.state(g.saga)==(11 if not side else 7),"copy mark survives transfer"):return
	await inspect_vessel()
	await take("memory-lun-price-ledger-"+str(side))
	await press("saga_sign_confirm145")
	if not ok(g.saga.ready() and g.saga.encounter()[0]=="vow" and g.saga.current()==145,"a single payment still leaves both vows open"):return
	await press("saga_close")
	await venue("exit")
	if not side:await feathers145(side)
	await menu_action("guide_saga")
	var old:Vector2=l._pos()
	var money:int=g.town.data.silver
	var fee:int=g.saga.silver(145)
	# Oppose the original receipt to prove that it never dictates the vow.
	var chosen:=1-side
	await press("saga_pick"+str(chosen))
	await press("saga_next")
	await press("saga_close")
	if not ok(l._pos().distance_to(old)<.2 and g.saga.paid==146 and g.town.data.silver==money+fee,"one payment without moving"):return
	await portable67()
	if not ok(g.saga.current()==146 and Price.result(g.saga)==chosen and g.saga.echo(146)==Price.AFTER[chosen],"independent outcome in 146"):return
	if not ok(g.saga.witness.history.get(Reserve.RECORD)==[33,"dungeon",side] and not g.saga.witness.progress.has(Price.RECORD),"prior order retained, temporary ledger retired"):return
	await venue("castle")
	for key in Price.SITES:
		if not ok(l.sites.has(key) and l.sites[key].state==2+chosen,"the castle reflects the vow"):return
		await revisit(key)
		if not ok(g.notice==Price.AFTER[chosen],"changed castle after returning"):return
	await take("memory-lun-price-castle-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		await route144(side)
		await play145(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("PRICE145 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
