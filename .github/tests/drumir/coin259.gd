extends "cross258.gd"

const Coin259=preload("res://saga/coin259.gd")

func survey259(side:int):
	var key:String=Coin259.SITES[1]
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if side:
		steer180(p+Vector2.LEFT*.56)
		steer180(p+Vector2.UP*.56)
		await press("nearby")
		if not ok(not a.ready and not a.step and a.tool.position.x<-.5,"magnet loses the broken tooth away from the groove"):return
		for i in 6:
			steer180(p+Vector2.RIGHT*(-.56+.224*i))
			for j in 7:frame_inside()
		if not ok(a.ready and a.tool.position.x>.36,"recover the tooth from the groove "+str([l._pos(),p,a.tool.position])):return
	else:
		steer180(p+Vector2.DOWN*.56)
		for j in 97:frame_inside()
		await press("nearby")
		if not ok(not a.ready and Coin259.stage(g.saga,1037)==2,"wax drips off if too hot"):return
		for j in 130:
			if a.ready:break
			frame_inside()
		if not ok(a.ready,"catch the next drop of wax"):return
	await view159("coin259-slot"+str(side))
	await press("nearby")
	await reload259(1,4+side,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p+Vector2.DOWN*.56)
		for j in 70:frame_inside()
		await press("nearby")
		if not ok(not a.ready and a.tool.position.y<.21 and Coin259.stage(g.saga,1037)==5,"read the extracted tooth separately"):return
		steer180(p)
	else:
		steer180(p)
		steer180(p+Vector2.UP*.56)
		for j in 27:frame_inside()
		await press("nearby")
		if not ok(not a.ready and a.age>.35 and Coin259.stage(g.saga,1037)==4,"the soft impression would deform"):return
		for j in 65:frame_inside()
	if not ok(a.ready,"hold the impression or collect the fragment"):return
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and Coin259.result(g.saga,1037)==side,"the slot holds a second latch "+str([g.page,g.notice])):return
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and not g.saga.tracing,"independent order to Durin"):return
	if not g.saga.ready():await press("saga_close")

func gate259(side:int):
	var key:String=Coin259.SITES[0]
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if side:
		steer180(p+Vector2.LEFT*.56)
		await press("nearby")
		if not ok(not a.ready and a.step==1,"the coin needs to reach the latch"):return
		steer180(p)
		steer180(p+Vector2.UP*.56)
	else:
		steer180(p+Vector2.UP*.56)
		for i in 3:
			for way in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:steer180(p+way*.56)
			if i==1:
				await press("nearby")
				if not ok(not a.ready and a.turns==2 and Coin259.stage(g.saga)==2,"two turns leave Avos behind"):return
	if not ok(a.ready,"configure the passage "+str([a.step,a.title,p,l._pos()])):return
	await press("nearby")
	await reload259(0,4+side,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p+Vector2.RIGHT*.56)
		for j in 80:frame_inside()
		await press("nearby")
		if not ok(a.step>0 and not a.ready and Coin259.stage(g.saga)==5,"not all five have crossed"):return
		steer180(p+Vector2.LEFT*.56)
		for j in 60:frame_inside()
		if not ok(not a.step,"spring closes the unsecured door"):return
		steer180(p+Vector2.RIGHT*.56)
		for j in 150:frame_inside()
	else:
		steer180(p)
		for i in 3:
			for j in 175:
				if a.ready:break
				frame_inside()
			if not ok(a.ready and a.step==2*i,"wait for the next opening"):return
			if i<2:
				await press("nearby")
				await press("nearby")
				if not ok(a.step==2*i+2 and not a.ready and not g.saga.ready(),"two places per swing"):return
	if not ok(a.ready and a.tokens[3].position.z<.0,"bring all companions safely across"):return
	await view159("coin259-pass"+str(side))
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and Coin259.result(g.saga,1036)==side,"Avos is the last to cross "+str([g.page,g.notice,g.saga.goal()])):return

func reload259(i:int,n:int,p:Vector2):
	var feet:Vector2=l._pos()
	var key:String=Coin259.SITES[i]
	await portable67()
	if not failed.is_empty():return
	if not ok(l.kind=="dungeon" and not l.level and l.sites.has(key) and l.saga_site()==key and Coin259.stage(g.saga,1036+i)==n and not g.saga.ready(),"recover the same job "+str([key,n,l.saga_site()])):return
	ok(p.distance_to(l.sites[key].pos)<.01 and feet.distance_to(l._pos())<.2 and not l.sites[key].ready,"restore the work, not the gesture")

func choose259(trace:bool,side:int):
	var i:=int(trace)
	var key:String=Coin259.SITES[i]
	if trace:
		if g.page!="saga":await menu_action("guide_saga")
		var feet:Vector2=l._pos()
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(g.saga.tracing and feet.distance_to(l._pos())<.2,"choose the other slot without moving"):return
	if l.kind=="city":
		if not ok(l.saga_site()=="dungeon","walk down to the first floor"):return
		await venue("dungeon")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.under_city and not l.level and l.kind=="dungeon" and not g.saga.ready() and not l.sites.has("fit34_work"),"entering the passage alone is insufficient"):return
	if trace and not l.done("secret"):
		await use130(key)
		if not ok(l.saga_site()=="secret" and not Coin259.stage(g.saga,1037) and not g.saga.ready(),"raise the grille first"):return
		await use130("secret")
	if not ok(l.saga_site()==key and not g.saga.ready(),"the lever alone cannot settle the matter "+str([l.saga_site(),g.notice])):return
	await use130(key)
	if not ok(Coin259.stage(g.saga,1036+i)==1,"inspect "+key):return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Coin259.stage(g.saga,1036+i)==1,"no default side"):return
	steer180(p+Vector2.RIGHT*(.56 if side else -.56))
	await press("nearby")
	await reload259(i,2+side,p)
	if not failed.is_empty():return
	if trace:await survey259(side)
	else:await gate259(side)

func pair259(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==0 and Coin259.live(g.saga),"start at the Bright City"):return
	for trace in [bool(side),not bool(side)]:
		await choose259(trace,clue if trace else side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","both paths end at the threshold"):return
	var due:int=g.town.data.silver+g.saga.silver(259)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==260 and g.town.data.silver==due,"pay once without the old arithmetic panel"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==260 and s.paid==260 and s.traces.get(259)==1-clue and g.town.data.silver==due and l._pos().distance_to(feet)<.2 and not w.travel_target,"one payment, stay underground "+str([s.current(),s.paid,s.traces.get(259)])):return
	if not ok(s.echo(260).contains(Coin259.AFTER[side]) and s.echo(260).contains(Coin259.SIGNS[clue]),"keep both physical results"):return
	await venue("exit")
	await venue("dungeon")
	if not failed.is_empty() or not space185(Coin259.SITES):return
	for i in 2:
		await use130(Coin259.SITES[i])
		if not ok(g.notice==(Coin259.SIGNS[clue] if i else Coin259.AFTER[side]) and g.town.data.silver==due and not s.ready(),"no second payment "+g.notice):return
	await view159("coin259-return-"+str(side))
	await venue("exit")
	if not ok(l.kind=="city" and l.region==0 and not w.travel_target,"back to the Bright City on foot"):return
	print("COIN259 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
