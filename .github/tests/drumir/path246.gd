extends "cross248.gd"

const Watch246=preload("res://saga/vow246.gd")

func go():
	await start_eight(246,path246)

func watch246(side:int):
	var room:String=Watch246.ROOMS[side]
	var key:String=Watch246.SITES[side]
	await venue("forge")
	await station151(Ruby246.SITES[0])
	if not ok(Ruby246.stage(g.saga)==1,"return the stone to Durin before looking for the watch"):return
	await venue("exit")
	var p:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(Watch246.live(g.saga) and g.saga.promise(246)==side and l.saga_site()==room and l._pos().distance_to(p)<.2,"the keeper chooses the room, never moves the player"):return
	await venue(Watch246.ROOMS[1-side])
	if not ok(not l.sites.has(Watch246.SITES[1-side]) and l.saga_site()=="exit" and not g.saga.ready(),"no second watch"):return
	await venue("exit")
	await venue(room)
	if not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.ready() and g.saga.instructions()==Watch246.hint(g.saga),"room entry alone is insufficient"):return
	await station151(key)
	if not ok(Watch246.stage(g.saga)==1+side*2,"consult the keeper "+str([l.nearest(),g.notice])):return
	await menu_action("guide_saga")
	for cmd in ["saga_fight","saga_close"]:await press(cmd)
	if not ok(not l.sites.has(key) and Ruby246.stage(g.saga)==1 and not g.saga.ready(),"return to the pending forge"):return
	await portable67()
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	if not ok(Watch246.stage(g.saga)==1+side*2 and not a.ready,"unfinished signals do not persist"):return
	steer180(a.pos)
	if side:
		for j in 240:
			if a.beat==1:break
			frame_inside()
	await press("nearby")
	if not ok(Watch246.stage(g.saga)==1+side*2 and not g.saga.ready(),"wrong beat or distance"):return
	if not side:steer180(a.pos+Vector2.RIGHT*.62)
	for j in 180:
		if a.ready:break
		frame_inside()
	if not ok(a.ready,"find the resonance "+str([l._pos(),a.pos,a.title])):return
	await view159("keeper246-"+str(side))
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(Watch246.stage(g.saga)==2+side*2 and not g.saga.ready(),"restore the pause or the visor"):return
	a=l.sites[key]
	steer180(a.pos+Vector2.RIGHT*(1.02 if side else 0.))
	for j in 100:
		if a.ready:break
		frame_inside()
	if not ok(a.ready,"let the voice be heard "+str([l._pos(),a.pos,a.title])):return
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and Watch246.result(g.saga)==side and g.saga.encounter()[0]=="read","no puzzle after the watch"):return

func path246(seed:int):
	var side:int=g.saga.promise(246)
	if not ok(side in [0,1],"the keeper from 239 is known"):return
	for trace in [bool(seed),not bool(seed)]:
		if trace:await bead246(1-side)
		else:await watch246(side)
		if not failed.is_empty():return
	var due:int=g.town.data.silver+g.saga.silver(246)
	await press("saga_pick0")
	if not ok(g.saga.encounter()[0]=="deed" and not g.saga.receipt,"do not decide for the player"):return
	await portable67()
	await menu_action("guide_saga")
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed","resume before selecting the recipient"):return
	for cmd in ["saga_pick"+str(side),"saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==247 and s.paid==247 and s.promise(253)==side and s.used_paths.get(246)==side and g.town.data.silver==due,"one reward and a new promise"):return
	if not ok(not s.witness.progress.has(984) and not s.witness.history.has(984) and s.echo(247).contains(Watch246.AFTER[side]) and s.echo(247).contains(Ruby246.SIGNS[1-side]),"retain the real answer and the bead"):return
	if l.kind=="dungeon":await march243("exit")
	else:await venue("exit")
	await venue(Watch246.ROOMS[side])
	await station151(Watch246.SITES[side])
	if not ok(g.notice==Watch246.AFTER[side] and g.town.data.silver==due and not s.ready(),"the watch remembers the whisper"):return
	await venue("exit")
	print("PATH246 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
