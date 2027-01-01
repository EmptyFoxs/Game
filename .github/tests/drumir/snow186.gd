extends "cross186.gd"

const Snow186=preload("res://saga/snow186.gd")

func refuge185(side:int):
	await super.refuge185(side)
	if failed.is_empty():await snow186(side)

func hearth186(side:int):
	var keys:=Snow186.SITES
	var spot:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and not g.saga.ready() and l._pos().distance_to(spot)<.25 and l.saga_site()=="house","enter the house on foot "+l.saga_site()):return
	await venue("house")
	if not ok(l.kind=="house" and not g.saga.ready() and not l.sites.has("fit34_work"),"house does not thaw itself"):return
	if not space185(keys):return
	await station151(keys[2])
	if not ok(not Snow186.stage(g.saga,745),"need a warm hand or a jar"):return
	await station151(keys[side])
	await portable67()
	if not failed.is_empty():return
	if not ok(l.near(keys[side]) and Snow186.stage(g.saga,745)==1+2*side and l.saga_site()==keys[2],"same tool and threshold after DR34"):return
	if side:
		await station151(keys[2])
		if not ok(Snow186.stage(g.saga,745)==4 and not g.saga.ready(),"jar must be sealed on the sill"):return
		await view159("snow186-jar")
		await station151(keys[1])
	else:
		steer180(Snow186.BENCHES[2]+Vector2(.68,0))
		if not ok(l.nearest()==keys[2],"reachable right side "+str([l.nearest(),l._pos()])):return
		await press("nearby")
		if not ok(Snow186.stage(g.saga,745)==1,"right hand too soon"):return
		steer180(Snow186.BENCHES[2]-Vector2(.68,0))
		await press("nearby")
		await press("nearby")
		if not ok(Snow186.stage(g.saga,745)==2,"need both hands on the threshold "+str([l._pos(),g.notice])):return
		await view159("snow186-mittens")
		steer180(Snow186.BENCHES[2]+Vector2(.68,0))
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(745)==[25,"house",side],"threshold result "+g.notice):return
	spot=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(spot)<.2,"independent testimony in place"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func hand186(j:int,warm:=false):
	if not failed.is_empty():return
	await along169(Snow186.PLACES[j])
	if not ok(w.focus==Snow186.STANDS[j],"focus on the snow "+str([w.focus,w.pos()])):return
	if warm:
		for i in 120:
			if w.objs[w.focus].heat>=1.:break
			advance()
		if not ok(w.objs[w.focus].heat>=1.,"warm clay before lifting"):return
	await press("world_use")

func trail186(side:int):
	await venue("exit")
	if not ok(w.active and w.objs.has_all(Snow186.STANDS) and w.travel_target==null and not g.saga.main_count,"exit to snow"):return
	await along169(w.center(25)+Vector2(15,0))
	await along169(Snow186.PLACES[2])
	for key in Snow186.STANDS:
		var item:Dictionary=w.objs[key]
		if not ok(w.valid(item.pos,.45) and w.data.land(item.pos) and item.node.is_visible_in_tree(),"open snow "+key+" "+str([item.pos,w.center(25),w.valid(item.pos,.45),w.data.land(item.pos),item.node.is_visible_in_tree()])):return
	g.saga.signal_event("gather",25,"")
	if not ok(not g.saga.main_count and not Snow186.stage(g.saga),"ordinary gathering cannot make a cast"):return
	if side:
		await hand186(2)
		if not ok(Snow186.stage(g.saga)==4,"pick up leash"):return
		await hand186(1)
	else:
		await hand186(0)
		if not ok(not Snow186.stage(g.saga),"cold print does not lift"):return
		await hand186(0,true)
	await press("world_use")
	var n:=6 if side else 1
	if not ok(Snow186.stage(g.saga)==n and not g.saga.ready(),"sample once "+str([Snow186.stage(g.saga),g.notice])):return
	await transfer169()
	if not failed.is_empty():return
	if not ok(Snow186.stage(g.saga)==n and l.saga_world_point()==Snow186.PLACES[1-side],"resume from first print "+str([Snow186.stage(g.saga),l.saga_world_point()])):return
	if not ok(l.saga_site()=="gather","tracker still points to the snow "+l.saga_site()):return
	await along169(Snow186.PLACES[side]+Vector2(0,1.63))
	await view159("snow186-track"+str(side))
	if side:
		await along169(Snow186.PLACES[2])
		if not ok(Snow186.stage(g.saga)==6 and Snow186.help_side(g.saga)==1,"jar preserves scent on a detour"):return
	await hand186(1-side,not side)
	if not side:
		if not ok(Snow186.stage(g.saga)==3 and not g.saga.ready(),"take both imprints to Umka"):return
		await hand186(2)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(744)==[25,"field",side],"two prints "+g.notice):return
	if not side:
		await press("saga_close")
		await along169(w.center(25)+Vector2(15,0))
		await road(w.center(25)+l.DOOR,"White Watch threshold","door25")

func snow186(side:int):
	if not ok(l.active and l.region==25 and l.kind=="city" and Snow186.live(g.saga),"begin at White Watch"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await hearth186(side)
		else:await trail186(side)
		if not failed.is_empty():return
	if not ok(g.page=="saga" and g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","both clues ready"):return
	var due:int=g.town.data.silver+g.saga.silver(186)
	var feet:Vector3=g.hero.position
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==187 and g.town.data.silver==due and g.hero.position.distance_to(feet)<.18,"clay identified in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	if l.active:
		await venue("exit")
		await venue("exit")
	await transfer169()
	if not failed.is_empty():return
	if not ok(g.saga.witness.history.get(744)==[25,"field",side] and Snow186.help_side(g.saga)==side and g.saga.traces.get(186)==1-side,"both snow results in DR34"):return
	await along169(w.center(25)+Vector2(15,0))
	await hand186(2)
	if not ok(g.notice==Snow186.AFTER[side],"revisit Umka "+g.notice):return
	await along169(Snow186.PLACES[2]+Vector2(0,1.75))
	await view159("snow186-umka"+str(side))
	await along169(w.center(25)+Vector2(15,0))
	await road(w.center(25)+l.DOOR,"White Watch again","door25")
	await venue("house")
	await station151(Snow186.SITES[2])
	if not ok(g.notice==Snow186.SIGNS[side] and g.town.data.silver==due,"threshold remembered "+g.notice):return
	await venue("exit")
	if not ok(g.saga.current()==187 and g.saga.active and not g.saga.ready() and l.active and l.kind=="city" and l.region==25,"continue in White Watch"):return
	print("SNOW186 ",side," ",taps," taps ",reloads," DR34 ",snappedf(length_m,.01)," m")
