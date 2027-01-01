extends "dia218.gd"

const Vow220=preload("res://saga/vow220.gd")

func provision220():
	var keys:=Vow220.SITES
	await venue("temple")
	if not ok(l.kind=="temple" and l.saga_site()==keys[1] and not g.saga.ready(),"entering the temple is not taking the bundle"):return
	if not space185([keys[1]]):return
	await station151(keys[1])
	await station151(keys[1])
	if not ok(Vow220.stage(g.saga)==1 and l.saga_site()=="exit" and not g.saga.ready(),"one bundle even on second visit"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.kind=="temple" and Vow220.stage(g.saga)==1 and not g.saga.ready(),"resume with the bundle in the temple"):return
	await venue("exit")
	if not ok(l.saga_site()==keys[0],"walk to camp from the temple"):return
	await station151(keys[0])
	if not failed.is_empty():return
	var camp:Dictionary=l.sites[keys[0]]
	# A guide may have approached from any side. Only a complete portion
	# at a distinct stand counts. Repeating the same bowl never pays.
	var served:=Vow220.stage(g.saga)-1
	if not ok(served in [0,1,2,4],"at most one serving on arrival"):return
	for i in [2,0,1]:
		if served&(1<<i):continue
		steer180(camp.pos+Vow220.PLACES[i])
		if not ok(camp.bowl==i and l.nearest()==keys[0],"beside bowl "+str([i,l._pos(),camp.pos,l.nearest()])):return
		await press("nearby")
		served|=1<<i
		if served==7:break
		steer180(camp.pos+Vow220.PLACES[i])
		await press("nearby")
		if not ok(not g.saga.ready() and Vow220.stage(g.saga)==1+served,"no repeat serving "+str([served,Vow220.stage(g.saga)])):return
		if served in [3,5,6]:
			await portable67()
			if not failed.is_empty():return
			if not ok(Vow220.stage(g.saga)==1+served and not g.saga.ready() and l.saga_site()==keys[0],"exact two occupied bowls survive DR34"):return
			camp=l.sites[keys[0]]
			await view159("vow220-bowls")

func letters220():
	var keys:=Vow220.SITES
	if not space185([keys[2]]):return
	await venue("temple")
	if not ok(l.kind=="temple" and not l.sites.has(keys[1]) and l.saga_site()=="exit" and not g.saga.ready(),"no bundle from the other promise"):return
	await venue("exit")
	await station151(keys[2])
	if not ok(Vow220.stage(g.saga)==8 and not g.saga.ready(),"consult the reversed list"):return
	var stone:Dictionary=l.sites[keys[2]]
	steer180(stone.pos+Vow220.ANGLES[1])
	await press("nearby")
	if not ok(not stone.aligned and Vow220.stage(g.saga)==8,"cannot read from the wrong angle"):return
	steer180(stone.pos+Vow220.ANGLES[0])
	if not ok(stone.aligned and l.nearest()==keys[2],"first letter in reflection "+str([stone.pos,l._pos(),l.nearest()])):return
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(Vow220.stage(g.saga)==9 and l.saga_site()==keys[2],"first letter survives DR34"):return
	stone=l.sites[keys[2]]
	steer180(stone.pos+Vow220.ANGLES[0])
	await press("nearby")
	if not ok(Vow220.stage(g.saga)==9 and not g.saga.ready(),"same letter twice is not a name"):return
	steer180(stone.pos+Vow220.ANGLES[1])
	if not ok(stone.aligned and stone.letter.visible and l.nearest()==keys[2],"second letter aligned"):return
	await view159("vow220-reflection")
	await press("nearby")
	if not ok(Vow220.stage(g.saga)==10 and l.saga_site()==keys[0] and not g.saga.ready(),"carry sign to camp"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Vow220.stage(g.saga)==10 and not g.saga.ready(),"sign survives DR34"):return
	await station151(keys[0])

func vow220(side:int):
	var keys:=Vow220.SITES
	var feet:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(220)
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(Vow220.live(g.saga) and g.saga.promise(220)==side and l._pos().distance_to(feet)<.2 and l.saga_site()==(keys[2] if side else "temple"),"recall the promise from 210 "+str([l.saga_site(),g.saga.promise(220)])):return
	if not space185([keys[0]]):return
	await station151(keys[0])
	if not ok(not Vow220.stage(g.saga) and not g.saga.ready(),"empty camp is not enough"):return
	if side:await letters220()
	else:await provision220()
	if not failed.is_empty():return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(882)==[8,"city",side] and not g.saga.witness.history.has(880),"only promise completed "+str([g.page,g.notice,g.saga.ready(),g.saga.encounter()])):return
	feet=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.used_paths.get(220)==side and g.saga.paid==221 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"record the actual promise and pay once"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	await venue("temple")
	if not ok(not l.sites.has(keys[1]),"no new bundle after delivery"):return
	await venue("exit")
	await station151(keys[0])
	if not ok(l.kind=="city" and l.region==8 and g.saga.current()==221 and not g.saga.ready() and g.town.data.silver==due and g.notice==Vow220.AFTER[side] and Vow220.result(g.saga)==side and g.saga.used_paths.get(220)==side and not l.sites.has(keys[2]),"meals or sign stay at camp "+g.notice):return
	steer180(l.sites[keys[0]].pos+Vector2(-1.1,1.42))
	await view159("vow220-after"+str(side))
	print("VOW220 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
