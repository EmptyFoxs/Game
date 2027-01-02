extends "line268.gd"

const Cord269=preload("res://saga/cord269.gd")

func go():
	await start_eight(269,watch269)

func resume_cord(side:int,n:int,p:Vector2):
	var feet:Vector2=l._pos()
	var key:String=Cord269.SITES[side]
	await portable67()
	if not failed.is_empty():return
	if not ok(l.region==0 and l.kind==Cord269.ROOMS[side] and l.saga_site()==key and l.sites.has(key) and l._pos().distance_to(feet)<.2,"same witness and feet on reload"):return
	ok(l.sites[key].pos.distance_to(p)<.01 and g.saga.oath and Cord269.stage(g.saga)==n and Cord269.result(g.saga)==-1 and not g.saga.ready() and g.saga.paid==269,"keep only the completed part of the pledge")

func watch269(side:int):
	if not ok(l.kind=="city" and l.region==0 and g.saga.current()==269 and g.saga.promise(269)==side,"the first chapter controls the last promise"):return
	var key:String=Cord269.SITES[side]
	var room:String=Cord269.ROOMS[side]
	var wallet:int=g.town.data.silver
	await select260("saga_oath")
	if not ok(g.saga.oath and l.saga_site()==room,"keep the old promise in person"):return
	await venue(Cord269.ROOMS[1-side])
	if not ok(l.saga_site()=="exit" and not l.sites.has(key) and not g.saga.ready(),"the other witness cannot settle the promise"):return
	await venue("exit")
	await venue(room)
	if not failed.is_empty() or not space185([key]):return
	if not ok(not g.saga.ready() and l.saga_site()==key and not l.sites.has("window269_prism"),"no automatic credit on arrival"):return
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	await select260("saga_fight")
	if not ok(not l.sites.has(key) and not g.saga.ready(),"ordinary route stays independent"):return
	await select260("saga_oath")
	await resume_cord(side,1+2*side,p)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	if side:
		steer180(p+Vector2.RIGHT*.59)
		await press("nearby")
		if not ok(not a.ready and Cord269.stage(g.saga)==3,"the original is on the left"):return
		steer180(p+Vector2.LEFT*.59)
		for j in 140:
			if a.ready and absf(a.tool.position.y-1.13)<.04:break
			frame_inside()
	else:
		steer180(p+Cord269.CROSS.back())
		await press("nearby")
		if not ok(not a.ready and Cord269.stage(g.saga)==1,"the final eye alone cannot hold"):return
		for q in Cord269.CROSS:steer180(p+q)
	if not ok(a.ready,"thread four eyes or read in the moving light "+str([a.step,a.title,p,l._pos()])):return
	await press("nearby")
	await resume_cord(side,2+2*side,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p+Vector2.RIGHT*.58)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"do not seal mismatching copies"):return
		steer180(p+Vector2.DOWN*.59)
		for j in 100:
			if a.age<=.04:break
			frame_inside()
		steer180(p+Vector2.RIGHT*.58)
	else:
		steer180(p+Vector2.UP*.59)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"the loop is still loose"):return
		steer180(p+Vector2.DOWN*.59)
		for j in 61:frame_inside()
		steer180(p+Vector2.UP*.59)
	if not ok(a.ready,"raise the loop or seal the ledger "+str([a.step,a.age,a.title,p,l._pos()])):return
	await view159("cord269-before-"+str(side))
	await press("nearby")
	var s=g.saga
	if not ok(g.page=="saga" and s.ready() and s.oath and s.encounter()[0]=="read" and Cord269.result(s)==side and not s.witness.history.has(1076) and g.town.data.silver==wallet,"only the inherited route completed "+str([s.encounter()[0],g.page,g.notice])):return
	var due:int=wallet+s.silver(269)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(s.receipt and s.paid==270 and s.finished() and s.answers[269]==side and s.used_paths.get(269)==side and g.town.data.silver==due,"last payment and first choice"):return
	await press("saga_next")
	if not ok(s.view=="ending" and not s.active and not s.receipt and l._pos().distance_to(feet)<.2,"ending on site"):return
	for j in 3:await press("saga_postscript")
	if not ok(s.postscript==3 and not s.last_letter().is_empty(),"read the three replies to the first decision"):return
	await press("saga_close")
	await portable67()
	if not failed.is_empty():return
	s=g.saga
	if not ok(s.finished() and s.used_paths.get(269)==side and s.answers[269]==side and Cord269.result(s)==side and not s.witness.history.has(1076),"remember the old promise after the ending"):return
	await venue("exit")
	await venue(room)
	if not failed.is_empty() or not space185([key]):return
	await station151(key)
	if not ok(g.notice==Cord269.AFTER[side] and g.town.data.silver==due and s.paid==270 and not l.sites[key].has("tool"),"revisit without a second reward "+g.notice):return
	await view159("cord269-return-"+str(side))
	await venue("exit")
	if not ok(l.kind=="city" and not w.travel_target and l.sites.landmark.title==["Окно семьи","Карта переходов"][side],"the memorial follows the original promise "+l.sites.landmark.title):return
	print("CORD269 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
