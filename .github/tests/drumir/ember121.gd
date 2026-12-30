extends "clock120.gd"

const Ember=preload("res://saga/ember121.gd")

func cup121(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("temple")
	await inspect_vessel()
	var action:="saga_sign_preserve" if side==0 else "saga_sign_compare"
	await press(action)
	if not ok(not g.saga.ready(),"cup requires comparing both edges"):return
	await press("saga_sign_cold" if side==0 else "saga_sign_warm")
	await portable67()
	await inspect_vessel()
	await press("saga_sign_warm" if side==0 else "saga_sign_cold")
	await press(action)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Ember.CUP)==[Ember.REGION,"temple",side],"different samples recorded"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	await venue("exit")

func play121(side:int):
	await road(w.center(Ember.REGION)+l.DOOR,"First Temple gate","door18")
	if side:await cup121(side)
	if side:
		await venue(g.saga.accounts.witness(Ember.ID))
		await press("life_back")
	await venue("companion")
	if not ok(g.saga.accounts.line(g.saga).begins_with(Clock.LINES[side]),"Umka reacts to the temple carriage"):return
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready(),"Umka heard on the square"):return
	await press("saga_close")
	if not side:await cup121(side)
	await menu_action("guide_saga")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==122 and g.saga.echo(122)==Ember.AFTER[side]+" "+Ember.TRACE[side],"Grym remembers both choices"):return
	await venue("temple")
	await revisit("witness34")
	ok(g.notice==Ember.TRACE[side],"cup remembers physical sample, not conversation vote")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://ember121_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Ember.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Ember.ID
		g.saga._prepare()
		g.saga.witness.history[Clock.BELL]=[Clock.REGION,"temple",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Ember.REGION)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play121(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("EMBER121 ",count," checks ",length_m," m ",reloads," restarts ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
