extends "road152.gd"

# Keep the same routes from the crypt, including the optional detour beyond
# the gate. Only opening150 prepares a profile. No direct mission events.
const Ring152=preload("res://saga/ring152.gd")
const FLANKS152:=["ring152_gate","ring152_wall"]
const KING152:="ring152_king"
var results152:=[]

func pending152(watch:int,expected:int)->bool:
	if not failed.is_empty():return false
	var stage:int=g.saga.witness.progress.get(608,0)
	return ok(stage==expected and awaiting152(watch) and g.page=="" and not g.siege.active and l.sites.has_all(FLANKS152+[KING152]),"formation remains open at %d, got %d"%[expected,stage])

# A player can put the surface order on hold for the lower circle. Test
# the switch while only one action is still due, then reload on that tab.
func switch152(watch:int,stage:int,last:String):
	if not failed.is_empty():return
	var point:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.saga_site()=="dungeon" and l._pos().distance_to(point)<.15 and not l.sites.has(KING152),"the optional circle points downstairs without moving the hero"):return
	await transfer152(watch,true)
	if not failed.is_empty():return
	if not ok(g.saga.tracing and l.saga_site()=="dungeon" and Ring152.stage(g.saga)==stage and not l.sites.has(KING152),"both the chosen tab and the order survive DR34"):return
	point=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not pending152(watch,stage):return
	ok(not g.saga.tracing and l.saga_site()==last and l._pos().distance_to(point)<.15,"switching back restores the remaining operation in place")

func formation152(watch:int):
	if not failed.is_empty():return
	var side:=1-watch
	var post:String=FLANKS152[side]
	var other:String=FLANKS152[1-side]
	var posts:=FLANKS152+[KING152]
	var money:int=g.town.data.silver
	if not ok(not l.sites.has(KING152) and not g.saga.witness.progress.has(608),"proximity alone does not start the formation"):return
	await station151("landmark")
	if not pending152(watch,1):return
	if not ok(l.saga_site()==other,"previous watch informs the first recommendation"):return
	var positions:=[]
	for key in posts:
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.42) and l.sites[key].node.is_visible_in_tree() and not l.nav.plan(l.data.start,p).is_empty(),"reachable post "+key):return
		for prev in positions:
			if not ok(p.distance_to(prev)>2.18,"separate posts"):return
		positions.append(p)
	await station151(KING152)
	if not pending152(watch,1):return
	# Change the plan before any work, then close and reopen the book.
	await station151(other)
	if not pending152(watch,3-side):return
	await station151(post)
	if not pending152(watch,2+side):return
	var spot:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_shelf","saga_pause"]:await press(cmd)
	if not ok(not g.saga.active and not l.sites.has(KING152) and not l.sites.has(other) and not l.sites.has(post),"shelving takes down the unfinished formation"):return
	for cmd in ["saga_play","saga_close"]:await press(cmd)
	if not pending152(watch,2+side):return
	if not ok(l._pos().distance_to(spot)<.15,"shelving and resuming keep the hero beside the chosen flank"):return
	await transfer152(watch,true)
	if not pending152(watch,2+side):return
	# Gate route builds the barricade first, wall route deploys first.
	var first:=KING152 if side else post
	var last:=post if side else KING152
	var stage:=2+side+(8 if side else 4)
	await station151(first)
	if not pending152(watch,stage):return
	await station151(first)
	if not pending152(watch,stage):return
	await station151(other)
	if not pending152(watch,stage):return
	await transfer152(watch,true)
	if not pending152(watch,stage):return
	if not ok(l.saga_site()==last and g.town.data.silver==money,"remaining order after DR34, no payment yet"):return
	await switch152(watch,stage,last)
	if not failed.is_empty():return
	for i in posts.size():
		if not ok(l.sites[posts[i]].pos.distance_to(positions[i])<.01,"unchanged post position after DR34"):return
	await station151(last)
	var outcome:=[2,"city",side]
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(608)==outcome and not g.saga.witness.progress.has(608),"defence decided in town without a lights board"):return
	spot=l._pos()
	var due:int=money+g.saga.silver(152)
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	if not ok(g.saga.current()==153 and g.saga.paid==153 and g.town.data.silver==due and l._pos().distance_to(spot)<.15,"one reward where the order was completed"):return
	if not ok(g.saga.echo(153).contains(Ring152.AFTER[side]),"chapter 153 remembers the defence"):return
	await venue("exit")
	if not ok(w.active and not l.active and w.pos().distance_to(w.center(2)+l.DOOR)<4.,"walk back through the gate"):return
	await road(w.center(2)+l.DOOR,"return to the formation","door2")
	if not ok(l.active and l.region==2 and l.kind=="city" and l.sites.has_all(posts) and g.saga.witness.history.get(608)==outcome and g.saga.witness.history.get(604)==[2,"city",watch],"both decisions survive the return"):return
	var shapes:=[]
	for key in posts:
		await station151(key)
		if not ok(g.notice==Ring152.AFTER[side] and g.page=="" and g.saga.paid==153 and g.town.data.silver==due and not g.saga.witness.progress.has(608),"persistent testimony without second payment at "+key):return
		shapes.append(hash(l.sites[key].node.mesh.get_faces()))
	results152.append(shapes)
	print("RING152 formation ",side," first ",first," last ",last," outcome ",outcome," shapes ",shapes)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await opening150(side)
		await crypt150(side)
		await journey151(side)
		await relief151(side)
		await journey152(1-side)
		await formation152(1-side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():ok(results152.size()==2 and results152[0][0]!=results152[1][0] and results152[0][1]!=results152[1][1] and results152[0][2]!=results152[1][2],"both flanks and scorpion depend on the chosen plan")
	print("RING152 ",count," checks ",length_m," m ",local_steps," local steps ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
