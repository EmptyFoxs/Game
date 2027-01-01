extends "import245.gd"

const Ruby246=preload("res://saga/ruby246.gd")

func choose246(trace:bool,side:int):
	var key:String=Ruby246.SITES[int(trace)]
	var k:=985 if trace else 984
	if not space185([key]):return
	if trace:await use130(key)
	else:await station151(key)
	if not ok(Ruby246.stage(g.saga,k)==1 and not g.saga.ready() and l.saga_site()==key,"inspect the bead or give back the stone "+str([g.notice,l.nearest()])):return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Ruby246.stage(g.saga,k)==1,"the middle selects neither method"):return
	steer180(p+Vector2.RIGHT*(.58 if side else -.58))
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	var n:=2 if not side else 4 if trace else 5
	if not ok(Ruby246.stage(g.saga,k)==n and not g.saga.ready() and l.saga_site()==key and g.saga.instructions()==Ruby246.hint(g.saga),"resume the chosen method "+str([k,n,l.saga_site(),g.saga.instructions()])):return
	ok(l.sites.has(key) and l.sites[key].tool.visible and l.sites[key].pos.distance_to(p)<.01,"the same tool at the same station")

func comb246(side:int):
	var key:String=Ruby246.SITES[0]
	if g.page=="saga":await press("saga_close")
	if not ok(l.saga_site()=="forge","follow Durin to the forge"):return
	await venue("forge")
	if not ok(l.kind=="forge" and l.sites.has(key) and l.sites[key].dwarf.who=="Дурин" and not g.saga.ready() and not g.saga.main_count,"entry does not reveal Gammi"):return
	await choose246(false,side)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if side:
		for pump in 2:
			steer180(p+Vector2.UP*.58)
			if not ok(a.count==1+2*pump and a.tool.scale.y>1.3,"fill the bellows "+str([a.count,l._pos(),p])):return
			steer180(p+Vector2.DOWN*.58)
			if not pump:
				await press("nearby")
				if not ok(a.count==2 and not a.ready and Ruby246.stage(g.saga)==5,"one stroke leaves the coals dark"):return
		if not ok(a.ready and a.tool.scale.y<.7,"two full strokes"):return
		await press("nearby")
		await portable67()
		if not failed.is_empty():return
		a=l.sites[key]
		steer180(p+Vector2.RIGHT*.58)
		await press("nearby")
		if not ok(Ruby246.stage(g.saga)==6 and not a.ready,"cover the lamp that casts the extra shadow"):return
		steer180(p+Vector2.LEFT*.58)
		if not ok(a.ready and a.tool.position.x<-.3,"outline the buckle on the wall"):return
	else:
		for j in 3:
			a=l.sites[key]
			steer180(p+Vector2.RIGHT*.57)
			await press("nearby")
			if not ok(Ruby246.stage(g.saga)==2+j and not a.ready,"no credit beyond the axis"):return
			steer180(p+Vector2.DOWN*(j-1)*.6)
			if j==2:
				await press("nearby")
				if not ok(not g.saga.ready() and not a.ready,"let the ruby settle"):return
				for tick in 55:frame_inside()
			if not ok(a.ready and absf(a.tool.scale.x-(3-j))<.36,"focus the light on pair "+str([j,a.title,p,l._pos(),a.tool.scale])):return
			if j<2:
				await press("nearby")
				if not j:
					await portable67()
					if not failed.is_empty():return
					if not ok(Ruby246.stage(g.saga)==3,"the first two teeth stay lit on import"):return
	await view159("ruby246-comb"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(984)==[35,"forge",side],"Gammi in the thorns "+str([g.notice,g.page,l.nearest()])):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func bead246(clue:int):
	var key:String=Ruby246.SITES[1]
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(feet)<.2 and not g.saga.ready(),"take the clue in place"):return
	if l.kind in ["castle","inn"]:
		if not ok(l.saga_site()=="exit","leave the watch on foot"):return
		await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()=="dungeon","go down through the city"):return
	await venue("dungeon")
	if not ok(Ruby246.room(l) and l.under_city and l.sites.has(key),"enter the real first floor "+str(l.sites.keys())):return
	if not l.done("chest"):
		if not ok(l.saga_site()=="chest","the chest comes first"):return
		await use130(key)
		if not ok(not Ruby246.stage(g.saga,985) and not g.saga.ready(),"no loose bead while the chest is locked"):return
		await use130("chest")
	if not ok(l.done("chest") and not g.saga.ready() and not g.saga.trace_count and l.saga_site()==key,"ordinary loot cannot answer Gammi "+str([g.notice,l.saga_site()])):return
	await choose246(true,clue)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if clue:
		steer180(p+Ruby246.MARKS[2])
		await press("nearby")
		if not ok(not a.ready and not a.count and not g.saga.ready(),"cannot guess the crossing"):return
		steer180(p+Ruby246.MARKS[1])
		steer180(p+Ruby246.MARKS[2])
		await press("nearby")
		if not ok(not a.ready and a.count==2 and not g.saga.ready(),"only one line of sight"):return
		steer180(p+Ruby246.MARKS[0])
		steer180(p+Ruby246.MARKS[2])
		if not ok(a.ready and a.count==3,"the two threads meet above the bead "+str([p,l._pos(),a.title])):return
	else:
		steer180(p)
		for j in 2:
			a=l.sites[key]
			await press("nearby")
			if not ok(not a.ready and Ruby246.stage(g.saga,985)==2+j,"wait for the pulse"):return
			for tick in 150:
				if a.ready:break
				frame_inside()
			if not ok(a.ready and a.tool.scale.x>1.08 and a.title==["Гам!","Ми!"][j],"call out one syllable "+str([a.title,a.age,l._pos(),p])):return
			if not j:
				await press("nearby")
				await portable67()
				if not failed.is_empty():return
				if not ok(Ruby246.stage(g.saga,985)==3 and l.done("chest"),"keep the first syllable and the open chest"):return
	await view159("ruby246-bead"+str(clue))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(985)==[35,"dungeon",clue],"receive an answer from the eighth bead"):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-clue,"support stays independent of the bead"):return
	if not g.saga.ready():
		await press("saga_close")
		await march243("exit")

func pair246(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==35 and Ruby246.live(g.saga),"start above the frozen guard"):return
	var keeper:int=g.saga.promise(246)
	for trace in [bool(side),not bool(side)]:
		if trace:await bead246(clue)
		else:await comb246(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no second puzzle at the desk"):return
	var due:int=g.town.data.silver+g.saga.silver(246)
	var p:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed" and g.town.data.silver<due,"choose who hears the whisper before payment"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==247 and g.town.data.silver==due and l._pos().distance_to(p)<.2,"one payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==247 and s.active and s.answers[246]==-1 and s.traces.get(246)==1-clue and s.deeds.get(246)==1-side and s.promise(246)==keeper,"the whisper and old watch survive"):return
	if not ok(Ruby246.result(s,984)==side and Ruby246.result(s,985)==clue and s.echo(247).contains(Ruby246.AFTER[side]) and s.echo(247).contains(Ruby246.SIGNS[clue]),"two leads for Avos"):return
	if l.kind=="dungeon":await march243("exit")
	else:await venue("exit")
	await venue("forge")
	await station151(Ruby246.SITES[0])
	if not ok(g.notice==Ruby246.AFTER[side] and l.sites[Ruby246.SITES[0]].title==["Гребень","Тень"][side] and g.town.data.silver==due,"revisit the comb or wall"):return
	await view159("ruby246-forge"+str(side))
	await venue("exit")
	await venue("dungeon")
	if not ok(Ruby246.room(l) and l.done("chest") and l.sites.has(Ruby246.SITES[1]),"the tray remains next to the open chest"):return
	await use130(Ruby246.SITES[1])
	var balance:int=g.town.data.silver
	await use130(Ruby246.SITES[1])
	if not ok(g.notice==Ruby246.SIGNS[clue] and l.sites[Ruby246.SITES[1]].title==["Лапа","Две нити"][clue] and g.town.data.silver==balance and not s.ready() and s.paid==247,"revisit the tray without new loot"):return
	await view159("ruby246-tray"+str(clue))
	await march243("exit")
	if not ok(l.kind=="city" and l.region==35 and not w.travel_target and s.current()==247 and s.active,"back in town before fitting Gammi"):return
	print("RUBY246 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
