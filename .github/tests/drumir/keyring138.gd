extends "quiver137.gd"

const Keys=preload("res://saga/keyring138.gd")

func hear138(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if side:
		await venue(g.saga.accounts.witness(Keys.ID))
		await press("life_back")
	await venue("companion")
	var msg:String=g.saga.accounts.line(g.saga)
	if not ok(msg.begins_with(Keys.boy(g.saga)) and msg.ends_with(g.saga.accounts.TEXT[138][1+side]),"testimony includes the actual shot and evidence"):return
	var lines=g.locals.display._lines(msg,g.hud.BODY,1006,22)
	if not ok(lines.size()*22*1.35<=139,"testimony fits on phone"):return
	await press("talk34_read" if side else "talk34_private")
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")

func rack138(side:int):
	await venue("inn")
	if not ok(not g.saga.ready() and l.sites.has("witness34"),"arrival does not count"):return
	await inspect_vessel()
	var k:="saga_sign_"
	var solve:=k+("swap138" if side else "hide138")
	await press(solve)
	if not ok(not g.saga.ready() and not g.saga.witness.notice.is_empty(),"no premature exchange"):return
	if side:
		await press(k+"stamp138")
		if not ok(not g.saga.witness.notice.is_empty(),"cold wax cracks"):return
		await press(k+"heat138")
	else:await press(k+"left138")
	await portable67()
	await inspect_vessel()
	if not ok(g.saga.witness.progress.get(Keys.KEY)==(20 if side else 2),"restored wax or lever position"):return
	if side:await press(k+"stamp138")
	else:
		await press(k+"left138")
		await press(k+"right138")
	await press(solve)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Keys.KEY)==[18,"inn",side],"physical key choice"):return
	await press("saga_close")
	await venue("exit")

func shift138(side:int):
	await road(w.center(18)+l.DOOR,"First Temple","door18")
	if side:await hear138(side)
	await rack138(side)
	if not side:await hear138(side)
	await menu_action("guide_saga")
	await press("saga_pick"+str(1-side))
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==139 and g.saga.answers[138]==1-side and g.saga.echo(139)==Keys.AFTER[side],"key independent of last vote"):return
	await venue("inn")
	await revisit("witness34")
	ok(g.notice==Keys.AFTER[side],"physical key after return")
	await venue("exit")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://keyring138_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Keys.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Keys.ID
		g.saga._prepare()
		g.saga.witness.history[Silk.RECORD]=[18,"city",side]
		g.saga.witness.history[Silk.TRACE]=[18,"dungeon",1-side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(18)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await shift138(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("KEYRING138 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
