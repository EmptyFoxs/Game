extends "frame180.gd"

const Durin181=preload("res://saga/durin181.gd")

func frame180(side:int):
	await super.frame180(side)
	if failed.is_empty():await durin181(side)

# Move along the rails using an actual drag. Repeating the action at the
# locked cart is insufficient, and the middle stop survives a new session.
func drive181(to:int):
	var c:Dictionary=l.sites[Durin181.SITES[0]]
	finger(true)
	var approach:=true
	for step in 260:
		if not failed.is_empty() or Durin181.stage(g.saga)>=to:break
		var offset:Vector2=l._pos()-c.pos
		if absf(offset.x)<.27 and offset.y>.58:approach=false
		var aim:Vector2=c.pos-l._pos()+Vector2.DOWN*(.86 if approach else -.52)
		var p:Vector3=g.hero.position+Vector3(aim.x,0.,aim.y)
		drag.position=stick.position+g.camera.unproject_position(g.hero.position).direction_to(g.camera.unproject_position(p))*67.
		g.hud._input(drag)
		frame_inside()
	finger(false)
	for j in 5:frame_inside()
	if not ok(Durin181.stage(g.saga)==to and l.near(c.key),"cart at notch "+str([to,Durin181.stage(g.saga),l._pos(),c.pos])):return

func forge181(side:int):
	var keys:=Durin181.SITES
	var start:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for action in ["saga_trace","saga_close"]:await press(action)
	if not ok(g.saga.tracing and l.saga_site()=="forge" and l._pos().distance_to(start)<.25,"open the optional clue in place"):return
	await venue("forge")
	if not ok(l.kind=="forge" and not g.saga.ready() and l.sites.has_all(keys.slice(2)),"entering the forge cannot duplicate the key"):return
	for k in keys.slice(2):
		for other in l.sites:
			if k!=other and not ok(l.sites[k].pos.distance_to(l.sites[other].pos)>1.85,"overlap "+str([k,other])):return
	await station151(keys[2+side])
	if not ok(Durin181.stage(g.saga,725)==1+side and not g.saga.ready(),"wax or first notch"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.near(keys[2+side]) and Durin181.stage(g.saga,725)==1+side,"matching key on reload"):return
	if side:
		await station151(keys[2])
		if not ok(not g.saga.ready() and Durin181.stage(g.saga,725)==2,"shallow tooth cannot open the lock"):return
		for j in range(2,Durin181.depth(g.saga)):await station151(keys[3])
		if not ok(l.saga_site()==keys[2],"check the new depth against the original"):return
	await view159("durin181-key-"+str(side))
	await station151(keys[3-side])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(725)==[22,"forge",side],"physical evidence "+g.notice):return
	var silver:int=g.town.data.silver
	start=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(start)<.25 and g.town.data.silver==silver,"no payment or transport"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func stores181(side:int):
	var keys:=Durin181.SITES
	if not ok(l.active and l.kind=="city" and l.saga_site()=="merchant1" and l.sites.has_all(keys.slice(0,2)),"reach the merchant on foot "+l.saga_site()):return
	await station151(keys[side])
	if not ok(not Durin181.stage(g.saga) and not g.saga.ready(),"no entry without keys"):return
	await station151("merchant1")
	if not ok(l.near("merchant1") and g.page=="" and Durin181.stage(g.saga)==1 and not g.saga.ready(),"the merchant gave out keys, not a reward "+g.notice):return
	var key:String=keys[side]
	await station151(key)
	await station151(key)
	var n:=5 if side else 2
	if not ok(not g.saga.ready() and Durin181.stage(g.saga)==n,"repeated taps cannot do the work "+str(Durin181.stage(g.saga))):return
	if not side:
		drive181(3)
		n=3
	if not failed.is_empty():return
	var point:Vector2=l.sites[key].pos
	await portable67()
	if not failed.is_empty():return
	if not ok(l.near(key) and l.sites[key].pos.distance_to(point)<.02 and Durin181.stage(g.saga)==n,"same work after saving "+str([point,l.sites[key].pos,l._pos()])):return
	if side:
		for j in 170:
			if l.sites[key].lit:break
			frame_inside()
		if not ok(l.sites[key].lit and l.sites[key].title=="Снять засов","counterweight aligned"):return
		await station151(key)
		if not ok(Durin181.stage(g.saga)==6 and not g.saga.ready(),"slide the bolt"):return
	else:
		drive181(4)
		if not ok(l.sites[key].pos.y<point.y-1.16,"cart reaches the pots"):return
	await view159("durin181-store-"+str(side))
	await station151(key)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(724)==[22,"city",side],"keys used "+str([g.notice,g.page,Durin181.stage(g.saga)])):return

func durin181(side:int):
	if not ok(l.active and l.kind=="city" and l.region==22 and Durin181.live(g.saga) and not g.saga.tracing,"Durin waits in Copper Bay"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await forge181(side)
		else:await stores181(side)
		if not failed.is_empty():return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read","no second chance to change the physical result"):return
	var due:int=g.town.data.silver+g.saga.silver(181)
	var point:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==182 and g.saga.answers[181]==side and g.town.data.silver==due and l._pos().distance_to(point)<.25,"one vow, one reward"):return
	for action in ["saga_next","saga_close"]:await press(action)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==182 and g.saga.traces.get(181)==1-side and g.saga.answers[181]==side,"separate vote on reload"):return
	if l.kind=="city":await venue("forge")
	await station151(Durin181.SITES[2+side])
	if not ok(g.notice==Durin181.SIGNS[side],"read the trace after returning "+g.notice):return
	await venue("exit")
	await station151(Durin181.SITES[side])
	if not ok(g.notice==Durin181.AFTER[side] and g.town.data.silver==due and not g.saga.ready(),"inspect the delivery on return "+g.notice):return
	await view159("durin181-return-"+str(side))
	print("DURIN181 ",side," ",taps," taps ",reloads," DR34 ",local_steps," local steps")
