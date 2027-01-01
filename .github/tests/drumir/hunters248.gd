extends "gear247.gd"

const Hunters248=preload("res://saga/hunters248.gd")

func tool248(trace:bool,side:int):
	var k:=993 if trace else 992
	var key:String=Hunters248.SITES[int(trace)]
	if not space185([key]):return
	if trace:await use130(key)
	else:await station151(key)
	if not ok(Hunters248.stage(g.saga,k)==1 and not g.saga.ready(),"inspect "+key+" before choosing a tool "+str([g.notice,l.nearest()])):return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Hunters248.stage(g.saga,k)==1,"no accidental choice from centre"):return
	steer180(p+Vector2.RIGHT*(.59 if side else -.59))
	await press("nearby")
	if not ok(Hunters248.stage(g.saga,k)==2+side,"choose tool by hand "+str([l._pos(),p,g.notice,l.nearest()])):return
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	if not ok(l.saga_site()==key and l.sites.has(key) and p.distance_to(l.sites[key].pos)<.01 and feet.distance_to(l._pos())<.2,"restore station after transfer "+str([l.saga_site(),p,l._pos(),feet])):return
	ok(Hunters248.stage(g.saga,k)==2+side and not g.saga.ready() and l.sites[key].tool.visible,"restore the selected tool")

func shadows248(side:int):
	var key:String=Hunters248.SITES[0]
	if not ok(l.saga_site()==key and l.sites.has(key) and l.sites[key].pos.distance_to(l.sites.exit.pos)<=15.1,"both shadows await at the city gate "+str([l.saga_site(),l.sites.keys()])):return
	if not ok(l.sites[key].god.who=="Ратурас" and l.sites[key].bear.visible and l.sites[key].shades.size()==2,"protect Raturas and Gammi from two hunters"):return
	await tool248(false,side)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if side:
		steer180(p+Vector2.UP*.6)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"empty snare cannot defeat the hunters"):return
		steer180(p+Vector2.DOWN*.6)
		for j in 76:frame_inside()
		if not ok(absf(a.shades[0].position.x)<.28 and absf(a.shades[1].position.x)>.28 and not a.age,"one shadow does not arm the snare"):return
		for j in 95:
			if a.age>0.:break
			frame_inside()
		await press("nearby")
		if not ok(a.age>0. and not a.ready and not g.saga.ready(),"retreat before springing the snare"):return
		steer180(p+Vector2.UP*.6)
		if not ok(a.ready and a.tool.position.y>.4,"step out of the loop while both hunters are still inside"):return
	else:
		for hand in 2:
			a=l.sites[key]
			var x:=.61 if not hand else -.61
			steer180(p-Vector2.RIGHT*x)
			for j in 180:
				if a.age>1.34 and a.age<1.65:break
				frame_inside()
			await press("nearby")
			if not ok(not a.ready and Hunters248.stage(g.saga)==2+2*hand,"wrong angle does not catch the shadow"):return
			steer180(p+Vector2.RIGHT*x)
			for j in 200:
				if a.ready:break
				frame_inside()
			if not ok(a.ready and a.shades.size()==2-hand and a.shades[1-hand].position.y>.2,"reflect a leaping hunter "+str([l._pos(),a.title,a.age])):return
			if not hand:
				await press("nearby")
				await portable67()
				if not failed.is_empty():return
				if not ok(Hunters248.stage(g.saga)==4 and not g.saga.ready() and l.sites[key].shades.size()==1,"the captured hunter cannot return after DR34"):return
	await view159("hunters248-gate"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(992)==[35,"city",side] and l.sites[key].shades.is_empty(),"both hunters defeated "+str([g.page,g.notice,l.nearest()])):return
	if g.saga.decision<0:await press("saga_close")

func juice248(clue:int):
	var key:String=Hunters248.SITES[1]
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.saga_site()=="dungeon" and feet.distance_to(l._pos())<.2,"take the trail without teleporting"):return
	await venue("dungeon")
	if not ok(l.under_city and Hunters248.room(l)==993 and l.sites.has(key),"juice on the gear at the first grate"):return
	if not l.done("secret"):
		if not ok(l.saga_site()=="secret","the actual grate must be raised"):return
		await use130(key)
		if not ok(not Hunters248.stage(g.saga,993) and not g.saga.ready(),"gear behind closed grate"):return
		await use130("secret")
	if not ok(l.done("secret") and not g.saga.ready() and not g.saga.trace_count and l.saga_site()==key,"the grate alone cannot clean the gear"):return
	await tool248(true,clue)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if clue:
		steer180(p)
		await press("nearby")
		if not ok(Hunters248.stage(g.saga,993)==3,"no juice before the tooth reaches the rag"):return
		for j in 230:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and cos(a.wheel.rotation.z)<-.76,"catch the rotating drop at the bottom"):return
		await press("nearby")
		await portable67()
		if not failed.is_empty():return
		a=l.sites[key]
		steer180(p+Vector2.LEFT*.56)
		await press("nearby")
		if not ok(Hunters248.stage(g.saga,993)==5 and not a.ready,"no decoy without taking the hook"):return
		steer180(p+Vector2.UP*.56)
		steer180(p+Vector2.LEFT*.56)
		if not ok(a.ready and a.tool.position.x<-.29,"draw the scented rag away from the grate"):return
	else:
		for paw in 2:
			a=l.sites[key]
			steer180(p+Vector2.RIGHT*(.55 if paw else -.55))
			for j in 20:frame_inside()
			await press("nearby")
			if not ok(not a.ready and Hunters248.stage(g.saga,993)==2+2*paw,"a splash cannot wash off the trail"):return
			for j in 100:
				if a.ready:break
				frame_inside()
			if not ok(a.ready and a.tool.scale.y>.98,"rinse the paw fully "+str([a.age,p,l._pos()])):return
			if not paw:
				await press("nearby")
				await portable67()
				if not failed.is_empty():return
				if not ok(Hunters248.stage(g.saga,993)==4 and not g.saga.ready() and l.done("secret"),"second paw after transfer"):return
	await view159("hunters248-juice"+str(clue))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(993)==[35,"dungeon",clue],"the juice no longer leads to Gammi "+str([g.notice,g.page,l.nearest()])):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"support independent of the juice"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func pair248(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==35 and Hunters248.live(g.saga),"reach the city before the hunt"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await juice248(clue)
		else:await shadows248(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","both choices took place in the world"):return
	var due:int=g.town.data.silver+g.saga.silver(248)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==249 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"receive silver on the spot"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and s.current()==249 and s.answers[248]==-1 and s.traces.get(248)==1-clue and Hunters248.result(s,992)==side and Hunters248.result(s,993)==clue,"both outcomes survive the next chapter"):return
	if not ok(s.echo(249).contains(Hunters248.AFTER[side]) and s.echo(249).contains(Hunters248.SIGNS[clue]),"both outcomes carry into the next chapter"):return
	if l.kind=="city":await venue("dungeon")
	if not failed.is_empty():return
	var key:String=Hunters248.SITES[1]
	if not ok(not s.main_count and l.sites.has(key) and l.sites[key].title==["Чистые лапы","Приманка"][clue],"return to the same grate"):return
	await use130(key)
	var balance:int=g.town.data.silver
	await use130(key)
	if not ok(g.notice==Hunters248.SIGNS[clue] and s.paid==249 and g.town.data.silver==balance,"the gear is a keepsake "+g.notice):return
	await view159("hunters248-return-gear"+str(clue))
	await venue("exit")
	if not failed.is_empty():return
	key=Hunters248.SITES[0]
	balance=g.town.data.silver
	if not ok(l.sites.has(key) and l.sites[key].title==["Отражения","Когти"][side] and l.sites[key].shades.is_empty(),"no hunters on return"):return
	await station151(key)
	if not ok(g.notice==Hunters248.AFTER[side] and s.paid==249 and g.town.data.silver==balance and s.current()==249 and s.active and l.kind=="city" and l.region==35 and not w.travel_target,"return to the gate without duplicate payment "+g.notice):return
	await view159("hunters248-return-gate"+str(side))
	print("HUNTERS248 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
