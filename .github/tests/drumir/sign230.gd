extends "power229.gd"

const Sign230=preload("res://saga/sign230.gd")

func mark230(key:String,path:Array):
	var a:Dictionary=l.sites[key]
	steer180(a.pos+path[-1])
	await press("nearby")
	if not ok(not a.ready and not g.saga.ready(),"last point alone cannot copy a letter"):return
	for point:Vector2 in path:
		steer180(a.pos+point)
	if not ok(a.ready and a.stroke==path.size() and l.nearest()==key,"complete strokes in order "+str([key,a.stroke,l._pos(),a.pos,g.notice])):return
	await view159("sign230-rub"+key)
	await press("nearby")

func slab230(side:int):
	var key:String=Sign230.SITES[0]
	if not ok(l.kind=="city" and l.saga_site()=="dungeon","walk to the inscription"):return
	await venue("dungeon")
	if not ok(Sign230.room(l) and l.sites.has(key) and not l.sites.has("witness34") and not g.saga.ready(),"slab on the first floor "+str(l.sites.keys())):return
	if not space185([key]):return
	await use130(key)
	if not ok(Sign230.stage(g.saga)==1 and not g.saga.ready(),"inspect the inscription before deciding"):return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Sign230.stage(g.saga)==1,"looking alone does not decide the fate of the stone"):return
	steer180(p+Vector2.RIGHT*(.53 if side else -.53))
	await press("nearby")
	if not ok(Sign230.stage(g.saga)==2+side,"take hook or paper "+str([l._pos(),l.nearest(),p,g.notice])):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Sign230.stage(g.saga)==2+side and l.saga_site()==key and not g.saga.ready(),"same tool on the slab after DR34"):return
	if side:await mark230(key,Sign230.RUB)
	else:
		var a:Dictionary=l.sites[key]
		for j in 110:frame_inside()
		await press("nearby")
		if not ok(not a.ready and is_zero_approx(a.age) and not g.saga.ready(),"rope slack beside the hook"):return
		var retreat:=Vector2.INF
		for j in 12:
			var spot:Vector2=a.pos+Vector2.RIGHT.rotated(TAU*j/12.)*2.57
			if l.valid(spot,.44) and l.clear_path(a.pos,spot,.43):
				retreat=spot
				break
		if not ok(retreat.is_finite(),"space to pull on the hook"):return
		steer180(retreat)
		for j in 110:frame_inside()
		if not ok(a.ready and a.tool.position.y>.96 and not g.saga.ready(),"pull the gate away then come back for the miner "+str([a.age,l._pos(),a.pos,retreat])):return
		await view159("sign230-open")
		await use130(key)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(920)==[12,"dungeon",side],"physical decision before report "+str([g.page,g.notice,l.nearest()])):return

func pencil230(clue:int):
	var keys:=Sign230.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and not g.saga.ready(),"select the pencil in place"):return
	if l.kind=="city":await venue("dungeon")
	if not failed.is_empty():return
	if not ok(Sign230.room(l) and l.sites.has(keys[1]) and not l.sites.has("fit34_work"),"pencil by the chest "+str(l.sites.keys())):return
	if not l.done("chest"):
		if not ok(l.saga_site()=="chest","ordinary chest first"):return
		await use130(keys[1])
		if not ok(not Sign230.stage(g.saga,921),"a sealed chest gives no pencil"):return
		await use130("chest")
	if not ok(l.done("chest") and not g.saga.ready() and l.saga_site()==keys[1],"no automatic answer after looting"):return
	await use130(keys[1])
	if not ok(Sign230.stage(g.saga,921)==1 and not g.saga.ready(),"carry the broken pencil"):return
	var prior:=Vein227.SITES.slice(2)+[Power229.SITES[0]]
	if g.saga.witness.history.has(914):
		for site in Tribute228.SITES.slice(0,3):
			if not ok(not l.sites.has(site),"envoy route leaves no tribute "+site):return
	else:prior.append_array(Tribute228.SITES.slice(0,3))
	if not ok(l.sites.has_all(prior),"both jobs coexist with the chosen mine sites "+str(l.sites.keys())):return
	if not space185(keys):return
	print("SIGN230 layout ",l.sites[keys[0]].pos," gate ",l.sites.secret.pos," / ",l.sites[keys[1]].pos," chest ",l.sites.chest.pos)
	await use130(keys[clue])
	await portable67()
	if not failed.is_empty():return
	if not ok(Sign230.stage(g.saga,921)==2+clue and l.saga_site()==keys[clue] and l.done("chest"),"same lead after DR34"):return
	if clue:await mark230(keys[1],Sign230.SIGN)
	else:
		var a:Dictionary=l.sites[keys[0]]
		steer180(a.pos)
		for j in 260:
			if a.age<.75:break
			frame_inside()
		await press("nearby")
		if not ok(not g.saga.ready() and not a.ready,"do not drop the pencil in the dark"):return
		for j in 160:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and a.tool.position.y>.4,"hand reaches through the gap"):return
		await view159("sign230-hand")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(921)==[12,"dungeon",clue],"pencil returned or signature completed "+str([g.page,g.notice,l.nearest()])):return
	here=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing and l._pos().distance_to(here)<.2,"independent support in the mine"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func sign230(side:int):
	await pair230(side,side)

func pair230(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==12 and Sign230.live(g.saga),"return to the mine from the streets "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await pencil230(clue)
		else:await slab230(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no second choice over the slab"):return
	var due:int=g.town.data.silver+g.saga.silver(230)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==231 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"earn a single reward beside the inscription"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==231 and s.answers[230]==side and s.promise(239)==side and s.traces.get(230)==1-clue and Sign230.result(s,920)==side and Sign230.result(s,921)==clue,"preserve Che's signature, the witness and the future route "+str([s.current(),s.answers[230],s.promise(239),s.traces.get(230)])):return
	if not ok(s.echo(231).contains(Sign230.AFTER[side]) and s.echo(231).contains(Sign230.SIGNS[clue]),"two separate consequences in journal"):return
	await venue("exit")
	await venue("dungeon")
	if not ok(l.done("chest") and Sign230.room(l) and l.sites.has_all(Sign230.SITES),"revisit open chest and both outcomes"):return
	for i in 2:
		var k:String=Sign230.SITES[i]
		await use130(k)
		var balance:int=g.town.data.silver
		await use130(k)
		if not ok(g.notice==(Sign230.AFTER[side] if not i else Sign230.SIGNS[clue]) and g.town.data.silver==balance and g.saga.paid==231,"no duplicated pencil or reward "+g.notice):return
		await view159("sign230-return"+str(i)+str(side))
	await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==12 and not g.saga.ready(),"continue to the crown above the mine"):return
	print("SIGN230 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
