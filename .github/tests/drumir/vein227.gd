extends "ore226.gd"

const Vein227=preload("res://saga/vein227.gd")

func air227(clue:int):
	var keys:=Vein227.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and not g.saga.ready(),"switch to the grille without moving"):return
	if l.kind=="city":await venue("dungeon")
	if not ok(Vein227.room(l) and l.sites.has(keys[3]) and not l.sites.has("fit34_work"),"vent on the first floor "+str(l.sites.keys())):return
	if not l.done("secret"):
		if not ok(l.saga_site()=="secret","the secret opens first"):return
		await use130(keys[3])
		if not ok(not Vein227.stage(g.saga,909),"no air through a closed grille"):return
		await use130("secret")
	if not ok(l.done("secret") and not g.saga.ready() and l.saga_site()==keys[3],"the grille cannot rescue the miner"):return
	await use130(keys[3])
	if not ok(Vein227.stage(g.saga,909)==1,"locate the tapping sound"):return
	var p:Vector2=l.sites[keys[3]].pos
	steer180(p+Vector2.LEFT*(.52 if clue else 0.))
	await press("nearby")
	if not ok(Vein227.stage(g.saga,909)==2+clue,"take the feather or raise the gate "+str([l.nearest(),p,l._pos(),g.notice])):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.done("secret") and Vein227.stage(g.saga,909)==2+clue and l.saga_site()==keys[0 if clue else 3],"return to the unfinished search"):return
	if clue:
		await use130(keys[1])
		if not ok(Vein227.stage(g.saga,909)==3,"no direction without the first reading"):return
		await use130(keys[0])
		if not ok(Vein227.stage(g.saga,909)==4 and l.saga_site()==keys[1],"follow the feather to the scree"):return
		await view159("vein227-feather")
		# The temporary wind markers are removed on arrival.
		var scree:Vector2=l.sites[keys[1]].pos
		for attempt in 10:
			fight_inside()
			if not failed.is_empty():return
			await menu_action("guide_walk:"+keys[1])
			for j in 1200:
				if g.page!="" or l.danger() or (l.trail.is_empty() and l.target==""):break
				frame_inside()
			if not l.danger():break
		if not ok(l._pos().distance_to(scree)<2.18,"release the feather at the actual scree"):return
	else:
		var vent:Dictionary=l.sites[keys[3]]
		steer180(p+Vector2.DOWN*.5)
		for j in 40:frame_inside()
		await press("nearby")
		if not ok(not vent.ready and vent.age>.25 and not g.saga.ready(),"a short push cannot lock the valve"):return
		steer180(p+Vector2.UP*.55)
		for j in 65:frame_inside()
		if not ok(vent.age==0.,"unattended gate falls back"):return
		steer180(p+Vector2.DOWN*.5)
		for j in 115:frame_inside()
		if not ok(vent.ready and vent.tool.position.y>.7,"gate stays open on the pedal"):return
		await view159("vein227-vent")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(909)==[12,"dungeon",clue],"give air or find another way "+g.notice):return
	here=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-clue and l._pos().distance_to(here)<.2,"support independent of method"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func samples227(side:int):
	var keys:=Vein227.SITES
	if not ok(l.kind=="city" and l.saga_site()=="dungeon","reach the real shaft "+l.saga_site()):return
	await venue("dungeon")
	if not ok(Vein227.room(l) and l.sites.has_all(keys.slice(0,3)) and not l.sites.has("witness34") and not g.saga.ready(),"two mineral deposits and sieve "+str(l.sites.keys())):return
	await use130(keys[2])
	if not ok(not Vein227.stage(g.saga),"empty sieve"):return
	await use130(keys[side])
	await use130(keys[side])
	if not ok(Vein227.stage(g.saga)==side+1 and not g.saga.ready(),"the same rock cannot yield both samples"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.saga_site()==keys[1-side] and Vein227.stage(g.saga)==side+1 and not g.saga.main_count,"reload one mineral source"):return
	await use130(keys[1-side])
	if not ok(Vein227.stage(g.saga)==3 and l.saga_site()==keys[2],"two different samples in either order"):return
	await use130(keys[2])
	if not failed.is_empty():return
	var item:Dictionary=l.sites[keys[2]]
	var p:Vector2=item.pos
	steer180(p+Vector2.UP*(.52 if side else -.52))
	if Vein227.stage(g.saga)!=4+side:await press("nearby")
	if not ok(Vein227.stage(g.saga)==4+side,"choose prospecting or preservation "+str([l._pos(),p,g.notice])):return
	await portable67()
	if not failed.is_empty():return
	item=l.sites[keys[2]]
	if not ok(l.saga_site()==keys[2] and Vein227.stage(g.saga)==4+side,"restart at the sieve"):return
	if side:
		steer180(p+Vector2.UP*.51)
		for j in 230:
			if item.tool.position.x>.43:break
			frame_inside()
		await press("nearby")
		if not ok(not g.saga.ready() and Vein227.stage(g.saga)==5,"one loose clip cannot seal the case"):return
		for j in 230:
			if item.ready:break
			frame_inside()
		if not ok(item.ready and item.tool.position.x<.11,"both clips together"):return
		await view159("vein227-cores")
	else:
		steer180(p+Vector2.LEFT*.5)
		for j in 60:frame_inside()
		await press("nearby")
		if not ok(item.strokes==1 and not g.saga.ready(),"standing still at one handle is not washing ore"):return
		steer180(p+Vector2.RIGHT*.5)
		steer180(p+Vector2.LEFT*.5)
		if not ok(item.ready and item.strokes==3,"three alternating strokes "+str([l._pos(),p,item.strokes])):return
		await view159("vein227-sieve")
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(908)==[12,"dungeon",side],"ore or intact cores "+str([g.page,l.nearest(),g.notice])):return

func vein227(side:int):
	await pair227(side,side)

func pair227(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==12 and Vein227.live(g.saga),"start above the mine "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await air227(clue)
		else:await samples227(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","physical solutions before the report"):return
	var due:int=g.town.data.silver+g.saga.silver(227)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==228 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"exactly one payment in the mine"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==228 and g.saga.answers[227]==-1 and g.saga.traces.get(227)==1-clue and Vein227.result(g.saga,908)==side and Vein227.result(g.saga,909)==clue,"both choices survive DR34"):return
	if not ok(g.saga.echo(228).contains(Vein227.AFTER[side]) and g.saga.echo(228).contains(Vein227.SIGNS[clue]),"the journal keeps both results"):return
	await venue("exit")
	await venue("dungeon")
	if not ok(l.done("secret") and Vein227.room(l) and not l.sites.has(Vein227.SITES[0]) and not l.sites.has(Vein227.SITES[1]),"no second grille or duplicate ore"):return
	for i in [2,3]:
		var key:String=Vein227.SITES[i]
		await use130(key)
		var balance:int=g.town.data.silver
		await use130(key)
		if not ok(g.notice==(Vein227.AFTER[side] if i==2 else Vein227.SIGNS[clue]) and g.town.data.silver==balance and g.saga.paid==228,"no second payment "+g.notice):return
		await view159("vein227-return"+str(i)+str(side))
	await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==12 and not g.saga.ready(),"leave the mine on foot"):return
	print("VEIN227 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
