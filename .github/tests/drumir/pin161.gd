extends "road161.gd"

# PIN161_FULL keeps each travelling hero. Quick mode checks with and without
# Makaria's rig and never grants the actual pin or quest from a fixture.
const Clasp161=preload("res://saga/pin161.gd")

func load160(side:int,assisted:bool):
	await super.load160(side,assisted)
	if failed.is_empty():await free_pin(side)

func go():
	if OS.get_environment("PIN161_FULL")=="1":
		await super.go()
		return
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for j in 4:
		var side:=j%2
		save="user://pin161_%d_%d.cfg"%[j,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 161:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=161
		g.saga.witness.history[600]=[20,"dungeon",g.saga.answers[150]]
		if j>=2:
			g.saga.witness.history[628]=[10,"dungeon",side]
			g.saga.witness.history[640]=[32,"city",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(10)+Vector2(0,-3))
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_close"]:await press(cmd)
		await road(w.center(10)+l.DEPTH,"Makaria's pin","depth10")
		if failed.is_empty():await free_pin(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("PIN161 ",count," checks ",taps," taps ",reloads," DR34 ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))

func touch_pin(i:int,n:int):
	if not failed.is_empty():return
	await use130(Clasp161.SITES[i])
	ok(Clasp161.stage(g.saga)==n and not g.saga.ready(),"tool %d expected %d got %d "%[i,n,Clasp161.stage(g.saga)]+g.notice)

func free_pin(side:int):
	var keys:=Clasp161.SITES
	if not ok(Clasp161.in_room(l) and Clasp161.live(g.saga) and l.sites.has_all(keys),"pin in kilns "+str(l.sites.keys())):return
	await touch_pin(0,0)
	if side:
		await touch_pin(2,4)
		await portable67()
		await touch_pin(0,5)
		await view159("pin-tongs-"+str(Clasp161.purchase(g.saga)))
		await touch_pin(1,6)
	else:
		await touch_pin(1,1)
		await portable67()
		if not Clasp161.full(g.saga):
			await touch_pin(0,2)
			await touch_pin(1,3)
		await touch_pin(0,7)
	if not failed.is_empty():return
	await view159("pin-loose-"+str(side))
	await use130(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(644)==[10,"dungeon",side] and g.saga.encounter()[0]=="read","repair before payment"):return
	var pos:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(161)
	for key in ["saga_pick0","saga_next","saga_close"]:await press(key)
	if not ok(g.saga.current()==162 and g.saga.paid==162 and l._pos().distance_to(pos)<.2 and g.town.data.silver==due,"one payment without relocation "+str([g.saga.current(),g.saga.paid,l._pos().distance_to(pos),g.town.data.silver,due])):return
	await portable67()
	await use130(keys[0])
	if not ok(g.notice==Clasp161.AFTER[side] and g.town.data.silver==due,"tool result after DR34"):return
	print("PIN161 path ",side," ",taps," taps ",reloads," DR34")
