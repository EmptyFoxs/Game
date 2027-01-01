extends "hound187.gd"

const Unicorn188=preload("res://saga/unicorn188.gd")

func hound187(side:int):
	await super.hound187(side)
	if failed.is_empty():await unicorn188(side)

func watch188(side:int):
	var keys:=Unicorn188.SITES
	if not space185(keys):return
	g.saga.signal_event("meet",25,g.saga.speaker())
	await station151(keys[2])
	if not ok(not g.saga.ready() and not Unicorn188.stage(g.saga),"talking is not a rescue"):return
	await station151(keys[side])
	await portable67()
	if not failed.is_empty():return
	if not ok(Unicorn188.stage(g.saga)==1+side*2 and not g.saga.ready(),"return to the fire or shield"):return
	if side:
		await station151(keys[2])
		var gate:Vector2=l.sites[keys[2]].pos
		await pull182(gate+Vector2(1.,1.1))
		if not ok(Unicorn188.stage(g.saga)==3,"wrong side of the shield"):return
		await pull182(gate+Vector2(-1.,1.1))
		for i in 72:frame_inside()
		if not ok(Unicorn188.stage(g.saga)==4,"hold at the left post "+str(l._pos()-gate)):return
		await view159("unicorn188-shield")
		await pull182(gate+Vector2(1.,1.1))
		if not ok(Unicorn188.stage(g.saga)==5,"walk through with shield "+str(l._pos()-gate)):return
	else:
		await station151(keys[0])
		if not ok(Unicorn188.stage(g.saga)==1,"cannot serve cold broth"):return
		for i in 200:
			if l.sites[keys[0]].lit:break
			frame_inside()
		await view159("unicorn188-broth")
		await station151(keys[0])
		if not ok(Unicorn188.stage(g.saga)==2 and not g.saga.ready(),"catch the boil"):return
	await station151(keys[2])
	ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(752)==[25,"city",side],"Anunakh at the gate "+str([g.page,g.notice]))

func oats188(j:int):
	await along169(Unicorn188.PLACES[j])
	if not failed.is_empty():return
	if not ok(w.focus==Unicorn188.STANDS[j] and w.travel_target==null,"stable focus "+str([w.focus,w.pos()])):return
	await press("world_use")

func herd188(side:int):
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(feet)<.2 and l.saga_site()=="exit","leave on foot"):return
	await venue("exit")
	if not failed.is_empty():return
	var points:=Unicorn188.PLACES
	for key in Unicorn188.STANDS:
		if not ok(w.objs.has(key),"missing field "+key):return
		var o:Dictionary=w.objs[key]
		if not ok(w.valid(o.pos,.45) and w.data.land(o.pos) and o.node.is_visible_in_tree(),"on dry ground "+key+" "+str([o.pos,w.center(25),w.valid(o.pos,.45),w.data.land(o.pos)])):return
	g.saga.signal_event("gather",25,"")
	if not ok(not g.saga.trace_count and not Unicorn188.stage(g.saga,753),"ordinary crops cannot guide horses"):return
	await road(points[0],"stable road")
	await oats188(1)
	if not ok(not Unicorn188.stage(g.saga,753),"foal won't follow without oats"):return
	if not side:await oats188(0)
	else:await along169(points[0])
	await oats188(1+side)
	if not failed.is_empty():return
	if side:
		await oats188(2)
		if not ok(not Unicorn188.stage(g.saga,753) and not g.saga.ready(),"can unbind and change course"):return
		await oats188(2)
	if not ok(Unicorn188.stage(g.saga,753)==2+side and not g.saga.ready(),"take the lead"):return
	await along169(points[1+side].lerp(points[0],.45))
	for i in 32:advance()
	await along169(points[1+side].lerp(points[0],.89))
	for i in 32:advance()
	if not ok(Unicorn188.stage(g.saga,753)==4+side and not g.saga.ready(),"walk past midpoint "+str([w.pos(),Unicorn188.stage(g.saga,753)])):return
	await transfer169()
	if not failed.is_empty():return
	if not ok(Unicorn188.stage(g.saga,753)==4+side and not g.saga.ready(),"keep the line after DR34"):return
	await along169(points[0])
	for i in 50:advance()
	await view159("unicorn188-field"+str(side))
	await oats188(0)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(753)==[25,"field",side],"herd at the manger "+str([g.page,g.notice])):return
	feet=w.pos()
	for cmd in ["saga_care" if side else "saga_watch","saga_close"]:await press(cmd)
	if not ok(not g.saga.tracing and g.saga.decision==1-side and w.pos().distance_to(feet)<.2,"support independent of lead"):return
	await transfer169()
	if not failed.is_empty():return
	await oats188(0)
	if not ok(g.notice==Unicorn188.SIGNS[side],"see horses on return "+g.notice):return
	for animal in w.objs[Unicorn188.STANDS[1+side]].horses:
		var at:Vector3=animal.global_position
		if not ok(Vector2(at.x,at.z).distance_to(points[0])<2. and absf(at.y-w.scenery.elevation(Vector2(at.x,at.z)))<.05,"horse on the ground at the manger"):return
	await road(w.center(25)+l.DOOR,"White Watch again","door25")

func unicorn188(side:int):
	if not ok(l.active and l.kind=="city" and l.region==25 and Unicorn188.live(g.saga),"start 188 at White Watch "+str([g.page,g.saga.current(),l.region,l.kind])):return
	var cash:int=g.town.data.silver
	for trace in [bool(side),not bool(side)]:
		if trace:await herd188(side)
		else:await watch188(side)
		if not failed.is_empty():return
	if g.page!="saga":await menu_action("guide_saga")
	if not ok(g.saga.ready() and g.saga.encounter()[0]=="read" and g.town.data.silver==cash,"no arena or early reward"):return
	var due:int=cash+g.saga.silver(188)
	var p:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==189 and g.town.data.silver==due and l._pos().distance_to(p)<.2,"single reward in town"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	await station151(Unicorn188.SITES[2])
	if not ok(g.notice==Unicorn188.AFTER[side] and g.saga.current()==189 and g.saga.answers[188]==side and g.saga.traces.get(188)==1-side and g.saga.witness.history.get(753)==[25,"field",side] and g.town.data.silver==due,"unchanged horse, vow and aid "+str([g.notice,g.saga.answers[188],g.saga.traces.get(188)])):return
	print("UNICORN188 ",side," ",taps," taps ",reloads," DR34 ",local_steps," local steps")
